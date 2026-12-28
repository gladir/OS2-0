{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: CALAGRIC - Calendrier agricole (dossier Technologie) :
                dates de semis, de germination et de maturite de vingt
                cultures potageres, fiche de chaque culture (hauteur,
                espacement des graines et des rangs, profondeur, sol,
                ensoleillement), dans une fenetre de Presentation
                Manager a l'allure d'OS/2 Warp 3, ou en ligne de commande
                (CALAGRIC legume [jour] [mois] [annee]). Portage de
                CALAGRIC.PAS du depot AlimBase de l'auteur (Turbo Pascal
                7, Free Pascal), adapte a Presentation Manager.
}

{ Calendrier agricole d'OS2-Zero
  ==============================

  Origine
  -------
  CALAGRIC.PAS du depot AlimBase (gladir/AlimBase, 2023) : programme en
  mode texte qui affiche, pour un legume, le calendrier du mois avec les
  jours ou semer, ou attendre la germination et ou recolter. Sa ligne de
  commande est gardee telle quelle ; la fenetre de Presentation Manager
  est nouvelle.

  Ligne de commande (conservee)
  -----------------------------
    CALAGRIC legume [jour] [mois] [annee]
    CALAGRIC /?          (aussi --help, -h, /h, /H, /AIDE)
    CALAGRIC /LISTE      liste des cultures et de leurs mesures
    CALAGRIC /PM [legume [jour] [mois] [annee]]
                         ouvre la fenetre sur ce legume et cette date
    CALAGRIC             (sans parametre) : la fenetre de PM

  Avec un legume, le programme ecrit sur la console (WriteLn) la fiche de
  la culture puis le calendrier de chaque mois, du mois du semis au mois
  de la maturite, au format de l'original : colonnes de 9 caracteres
  (Dimanche ... Samedi), une ligne de numeros de jours puis une ligne de
  marques (Semer, Germin., Maturite) par semaine. Le nom se compare sans
  tenir compte des majuscules ni des accents (Mais = Mais trema, celeri =
  Celeri) ; un nom de plusieurs mots s'ecrit tel quel (CALAGRIC Petits
  pois 5 4 2027) ou entre guillemets ; un debut de nom qui ne designe
  qu'une culture suffit (CALAGRIC carot). Le jour, le mois et l'annee
  absents sont ceux d'aujourd'hui (DosGetDateTime). Legume inconnu ou
  date impossible : message, liste des cultures et code de retour 1.

  Corrections par rapport a l'original d'AlimBase
  -----------------------------------------------
  - le mois de depart n'etait jamais montre : le titre etait celui du
    mois courant mais la grille celle du mois suivant, affichee deux fois
    (PutCalendar appele deux fois apres Inc(CurrMonth)) ; chaque mois est
    maintenant montre une fois, du semis a la maturite ;
  - la maturite n'etait visible que si elle tombait dans ces deux mois :
    tous les mois necessaires sont affiches (jusqu'a cinq pour la
    citrouille, 120 jours) ;
  - un legume inconnu laissait l'indice a -1 (lecture hors du tableau) :
    il est signale ;
  - Mais : hauteur 2 a 2,5 "cm" (des metres) : 200 a 250 cm ;
  - les marques de la derniere semaine du mois (incomplete) n'etaient pas
    ecrites ;
  - sans jour, le semis tombait le 1er du mois suivant : c'est maintenant
    aujourd'hui ; un jour, un mois ou une annee invalide est refuse ;
  - les jours se comptent depuis le semis (jour 0) : germination 8 a 10
    jours apres le semis, maturite 90 jours apres (l'original comptait le
    jour du semis comme le premier) ;
  - sans parametre, au lieu de "Parametre requis", la fenetre s'ouvre.

  Fenetre (Presentation Manager)
  ------------------------------
  Fenetre standard a bordure de dialogue (titre, menu systeme, reduction,
  liste des fenetres), zone client de 620 x 410 points : elle tient dans
  un ecran de 640 x 480 et reste lisible en 16 couleurs (fond gris de
  Warp 3, police 8 x 16).
    - barre de boutons : Mois et Saison (vue), Semis... (date de semis),
      < et > (mois precedent ou suivant) autour du titre de la periode ;
    - a gauche, la liste des 20 cultures (liste de PM) et la fiche de la
      culture choisie (hauteur, graines, rangs, profondeur, sol, soleil,
      germination, maturite) ;
    - a droite, la vue Mois (grille de 7 x 6 cases de 56 x 43 points, le
      numero du jour et la marque Semis, Germ. ou Recolte) ou la vue
      Saison (six petits mois a partir du mois affiche) ; le semis en
      vert fonce, la germination en jaune, la croissance soulignee de
      vert, la maturite (recolte) en rouge, aujourd'hui encadre de bleu ;
      un clic sur un jour y place le semis ;
    - la legende des couleurs, la frise du cycle (du semis a la maturite,
      a l'echelle) et la ligne d'etat (dates du semis, de la germination
      et de la maturite).
  Menus : Fichier (Exporter en texte..., Quitter), Culture (culture
  precedente ou suivante, liste, Date de semis..., Semer aujourd'hui,
  semis plus tot ou plus tard d'un jour ou d'une semaine), Affichage
  (Mois, Saison, mois precedent ou suivant, aller au semis ou a la
  maturite), Aide (index, clavier et souris, ligne de commande, A
  propos). Fichier -> Exporter en texte ecrit (C:\CALAGRIC.TXT par
  defaut) le meme texte que la ligne de commande. La culture et la vue
  sont retenues dans OS2.INI (application OS2CALAGRIC).

  Dessin : appels GPI directs (WinFillRect, GpiLine, WinDrawText) dans la
  procedure de la fenetre, une centaine de cases au plus ; aucune boucle
  longue dans la boucle des messages. Aucun calcul en virgule flottante :
  les mesures sont en centiemes de centimetre, les dates en jours
  juliens. }

Program CalAgric;

{$R-,S-,I-}

Const
  WM_COMMAND = $0020; WM_PAINT = $0023; WM_CLOSE = $0029; WM_QUIT = $002A;
  WM_CONTROL = $0030; WM_MOUSEMOVE = $0070; WM_BUTTON1DOWN = $0071; WM_BUTTON1UP = $0072;
  WM_BUTTON1DBLCLK = $0073; WM_CHAR = $007A;
  FCF_TITLEBAR = 1; FCF_SYSMENU = 2; FCF_MINBUTTON = $10; FCF_DLGBORDER = $200; FCF_TASKLIST = $800;
  HWND_DESKTOP = 1; HWND_TOP = 3;
  SV_CXSCREEN = 20; SV_CYSCREEN = 21;
  SWP_SIZE = 1; SWP_MOVE = 2; SWP_ZORDER = 4; SWP_SHOW = 8; SWP_ACTIVATE = $80;
  MIS_TEXT = 1; MIS_SEPARATOR = 4; MIS_SUBMENU = $10;
  MIA_CHECKED = $2000;
  MM_SETITEMATTR = $0192;
  MB_OK = 0; MB_INFORMATION = $30; MB_WARNING = $20; MB_MOVEABLE = $4000;
  KC_CHAR = 1; KC_VIRTUALKEY = 2; KC_CTRL = $10; KC_ALT = $20; KC_KEYUP = $40;
  VK_NEWLINE = $08; VK_ESC = $0F;
  VK_PAGEUP = $11; VK_PAGEDOWN = $12; VK_END = $13; VK_HOME = $14; VK_LEFT = $15; VK_UP = $16;
  VK_RIGHT = $17; VK_DOWN = $18; VK_ENTER = $1E;
  VK_F1 = $20; VK_F3 = $22;
  CLR_WHITE = -2; CLR_BLACK = -1; CLR_BLUE = 1; CLR_RED = 2; CLR_GREEN = 4; CLR_YELLOW = 6;
  CLR_DARKGRAY = 8; CLR_DARKBLUE = 9; CLR_DARKRED = 10; CLR_DARKGREEN = 12; CLR_DARKCYAN = 13;
  CLR_BROWN = 14; CLR_PALEGRAY = 15; CLR_PINK = 3; CLR_DARKPINK = 11;
  DT_LEFT = 0; DT_CENTER = $100; DT_RIGHT = $200; DT_VCENTER = $400;
  WC_BUTTON = $FFFF0003; WC_STATIC = $FFFF0005; WC_ENTRYFIELD = $FFFF0006; WC_LISTBOX = $FFFF0007;
  WS_VISIBLE = $80000000; WS_TABSTOP = $00020000;
  BS_PUSHBUTTON = 0; BS_DEFAULT = $0400;
  SS_TEXT = 1;
  ES_AUTOSCROLL = 4; ES_MARGIN = 8;
  EM_SETSEL = $0142; EM_SETTEXTLIMIT = $0143;
  EN_CHANGE = 4;
  LM_INSERTITEM = $0161; LM_SETTOPINDEX = $0162; LM_SELECTITEM = $0164; LM_QUERYSELECTION = $0165;
  LN_SELECT = 1; LN_ENTER = 5;
  ID_OK = 1; ID_CANCEL = 2;

  { menus }
  cmFile = 100; cmExport = 101; cmQuit = 102;
  cmCult = 110; cmPrevC = 111; cmNextC = 112; cmList = 113; cmDate = 114; cmToday = 115;
  cmEarly = 116; cmLate = 117; cmEarlyW = 118; cmLateW = 119;
  cmView = 120; cmMonth = 121; cmSeason = 122; cmPrevM = 123; cmNextM = 124; cmGoSem = 125;
  cmGoMat = 126;
  cmHelpM = 130; cmHelp = 131; cmKeys = 132; cmCmdLine = 133; cmAbout = 134;
  IdList = 200;

  { vues }
  vMonth = 0; vSeason = 1;

  { geometrie de la zone client (origine en haut a gauche, Y vers le bas) }
  CW0 = 620; CH0 = 410;
  NavY1 = 4; NavY2 = 27; NavH = 31;
  LX1 = 6; LX2 = 214;            { colonne de gauche }
  LsY = 54; LsH = 132;           { liste des cultures }
  FY1 = 210; FY2 = 378;          { fiche }
  GX = 222;                      { vue Mois : 7 colonnes de 56 points }
  GCW = 56; GHY = 36; GHH = 18; GRY = 56; GRH = 43;
  MX0 = 222; MiniW = 128; MH = 136; MGap = 4; MY0 = 36; MCW = 18; MRH = 17;
  LgY = 320;                     { legende }
  FrY1 = 342; FrY2 = 354;        { frise du cycle }
  SY1 = 384; SY2 = 406;          { ligne d'etat }
  NNav = 5;
  TitX1 = 254; TitX2 = 582;

  { phases d'un jour }
  pNone = 0; pSemis = 1; pGerm = 2; pGrow = 3; pMat = 4;

  { sols (bits) }
  sFertile = 1; sLight = 2; sLoose = 4; sMoist = 8; sNeutral = 16; sRich = 32;
  sDrain = 64; sFertil = 128; sWorked = 256;
  { ensoleillement (bits) }
  uPart = 1; uFull = 2;

  NCult = 20;
  IniApp = 'OS2CALAGRIC';
  DefExport = 'C:\CALAGRIC.TXT';
  WM_DRAWITEM = $0037; LS_OWNERDRAW = 2;
  { icones 14 x 14 des cultures dans la liste (demande 339), dans l'ordre
    de la table Cult, rangees du haut vers le bas. Lettres : . vide,
    g vert, G vert fonce, r rouge, R rouge fonce, o brun, O orange
    (brun et rouge en damier : il n'y a pas d'orange dans les 16
    couleurs du VGA), y jaune, w blanc, l gris, p rose, P magenta }
  IcoN = 14;
  CultIco : Array[0..NCult * IcoN - 1] Of String[IcoN] = (
    '....g...G.....',  { Betteraves }
    '...gg..GG.....',
    '...gGg.Gg.....',
    '....gGGg......',
    '.....GG.......',
    '....PPPPP.....',
    '...PPpPPPP....',
    '..PPpPPPPPP...',
    '..PPPPPPPPP...',
    '..PPPPPPPPP...',
    '...PPPPPPP....',
    '....PPPPP.....',
    '......PP......',
    '......P.......',
    '.....g.G......',  { Carottes }
    '....gG.Gg.....',
    '....gGgGg.....',
    '.....GGG......',
    '....OOOOO.....',
    '....OROOO.....',
    '....OOOOO.....',
    '.....OOOO.....',
    '.....OOrO.....',
    '.....OOO......',
    '......OO......',
    '......OO......',
    '......O.......',
    '......O.......',
    '...g..g..g....',  { Celeri }
    '..ggg.gg.gg...',
    '...gg.gg.g....',
    '....g..g.g....',
    '....gg.g.g....',
    '....gg.ggg....',
    '....gGgggG....',
    '....gGgggG....',
    '....gGgGgG....',
    '....gGgGgG....',
    '....gGgGgG....',
    '....gGgGgG....',
    '....GGGGGG....',
    '.....ollo.....',
    '..............',  { Chou }
    '.....GGGG.....',
    '...GGggggGG...',
    '..GgggGGgggG..',
    '..GggGggGggG..',
    '.GggGgggGggG..',
    '.GgGgggggGgG..',
    '.GgGgggggGgG..',
    '.GggGgggGggG..',
    '..GggGGGggG...',
    '..GGggggggG...',
    '...GGGggGG....',
    '.....GGGG.....',
    '..............',
    '....llllll....',  { Chou-fleurs }
    '...lwwwwwwl...',
    '..lwwlwwlwwl..',
    '.lwlwwwwwwlwl.',
    '.lwwwwlwwwwwl.',
    '.GwwlwwwwlwwG.',
    '.GGwwwwwwwwGG.',
    '..GGGwwwwGGG..',
    '.GgGGGGGGGGgG.',
    '..GgGgGGgGgG..',
    '...GgGggGgG...',
    '....GGggGG....',
    '......gg......',
    '..............',
    '....G.G.G.....',  { Chou frise }
    '...GgGgGgG....',
    '..GgGgGgGgG...',
    '.GgGgGgGgGgG..',
    '..GgGgGgGgG...',
    '.GgGgGgGgGgG..',
    '..GgGgGgGgG...',
    '...GgGgGgG....',
    '....GgGgG.....',
    '.....GgG......',
    '......g.......',
    '......g.......',
    '.....ggg......',
    '..............',
    '......GG......',  { Citrouille }
    '.......G......',
    '....g..G......',
    '...gOOOOOOO...',
    '..OOOOOOOOOOO.',
    '.OOoOOOOoOOOO.',
    '.OOoOOOOoOOOO.',
    '.OOoOOOOoOOOO.',
    '.OOoOOOOoOOOO.',
    '.OOoOOOOoOOOO.',
    '..OoOOOOoOOO..',
    '...OOOOOOOO...',
    '..............',
    '..............',
    '..............',  { Concombres }
    '..............',
    '...........gG.',
    '.........GGGG.',
    '.......GGgGGG.',
    '......GgGGGG..',
    '.....GGGGgG...',
    '....GGgGGG....',
    '...GGGGgG.....',
    '..GgGGGG......',
    '.GGGgGG.......',
    '.GGGGG........',
    '..GG..........',
    '..............',
    '.......G......',  { Courges }
    '......GG......',
    '......yy......',
    '.....yyyy.....',
    '.....yyyy.....',
    '.....yoyy.....',
    '.....yyyy.....',
    '....yyyyyy....',
    '...yyyyyyyy...',
    '...yyoyyyyy...',
    '...yyyyyyyy...',
    '...yyyyyyyy...',
    '....yyyyyy....',
    '.....yyyy.....',
    '..............',  { Courgettes }
    '..............',
    '............y.',
    '..........GGy.',
    '........GGgGG.',
    '......GGgGGG..',
    '.....GgGGGg...',
    '....GGGgGG....',
    '...GgGGGG.....',
    '..GGGGgG......',
    '..GgGGG.......',
    '..GGGG........',
    '...GG.........',
    '..............',
    '..............',  { Epinard }
    '......GG......',
    '.....GggG.....',
    '....GgggggG...',
    '.GG.GggGggG...',
    'GggGGgggGgG...',
    'GgggGGggggG...',
    'GggggGgGggG...',
    '.GgggGgGgG....',
    '..GgggGgG.....',
    '...GGgGGG.....',
    '......g.......',
    '......g.......',
    '..............',
    '..............',  { Haricots }
    '..g...........',
    '...g..........',
    '...gg.........',
    '...ggg........',
    '....ggg.......',
    '....gGgg......',
    '.....gggg.....',
    '......gGgg....',
    '.......gggg...',
    '........gggg..',
    '.........ggg..',
    '...........g..',
    '..............',
    '..............',  { Laitue }
    '......gg......',
    '....gggggg....',
    '...gggGgggg...',
    '..ggGgggGggg..',
    '..gggGggGggg..',
    '.ggGgggggGggg.',
    '.gGgggggggGgg.',
    '.ggggggggggggg',
    '..gGgggggggGg.',
    '..ggggggggggg.',
    '...ggggggggg..',
    '....GGGGGG....',
    '..............',
    '..............',  { Laitue Simpson }
    '...y.y..y.y...',
    '..ygyyggyygy..',
    '.yggygggggygy.',
    '..gggygygggg..',
    '.ygggggggggy..',
    '..ggggygggggy.',
    '.yggggggggggg.',
    '..gggggygggg..',
    '...ggggggggg..',
    '....gggggg....',
    '.....GGGG.....',
    '......GG......',
    '..............',
    '......g.......',  { Mais }
    '.....gG.......',
    '....gGyy......',
    '....gyyyy.....',
    '...gGyoyy.....',
    '...gGyyyyG....',
    '...gGyyoyG....',
    '...gGyyyyG....',
    '...gGyoyyG....',
    '....gGyyyG....',
    '....gGyyGg....',
    '.....gGGg.....',
    '......Gg......',
    '......G.......',
    '..............',  { Petits pois }
    '..............',
    '.............G',
    '...........gG.',
    '.........gggG.',
    '.......gggggg.',
    '....gggGGgGGg.',
    '..ggGGgGGgGGg.',
    '.gGGgGGgGGgg..',
    '.gGGgGGgGGg...',
    '.gggggggggg...',
    '..ggggggg.....',
    '..............',
    '..............',
    '.....G........',  { Piments }
    '.....GG.......',
    '......Gg......',
    '.....rrrr.....',
    '....rrrrrr....',
    '....rwrrrr....',
    '....rrrrrR....',
    '.....rrrrR....',
    '.....rrrR.....',
    '......rrR.....',
    '......rR......',
    '.......R......',
    '.......R......',
    '..............',
    '....g...g.....',  { Radis }
    '...ggg.gg.....',
    '....gggg......',
    '.....gg.......',
    '.....GG.......',
    '....rrrrr.....',
    '...rrrrrrr....',
    '...rwrrrrr....',
    '...rrrrrrr....',
    '...lrrrrrl....',
    '....lwwwl.....',
    '.....lwl......',
    '......l.......',
    '......l.......',
    '..............',  { Tomate }
    '......G.......',
    '....GGgGG.....',
    '...rrGgGrrr...',
    '..rrrrGrrrrr..',
    '.rrwwrrrrrrrr.',
    '.rrwrrrrrrrrr.',
    '.rrrrrrrrrrrr.',
    '.rrrrrrrrrrrR.',
    '.rrrrrrrrrrrR.',
    '..rrrrrrrrRR..',
    '...rrrrrrRR...',
    '.....RRRR.....',
    '..............',
    '......G.......',  { Tomate cerise }
    '......G.......',
    '.....G.G......',
    '....G...G.....',
    '...G.....G....',
    '..rrr...rrr...',
    '.rwrrr.rwrrr..',
    '.rrrrr.rrrrr..',
    '.rrrrR.rrrrR..',
    '..rrR...rrR...',
    '.....G........',
    '....rrr.......',
    '...rwrrr......',
    '...rrrrR......'
  );

Type
  PByte = ^Byte;
  PLong = ^LongInt;
  { une culture : hauteur en centimetres ; espacements et profondeur en
    centiemes de centimetre ; jours apres le semis }
  TCulture = Record
    Nm : String[16];
    HMin, HMax : LongInt;
    SdMin, SdMax : LongInt;
    RwMin, RwMax : LongInt;
    DpMin, DpMax : LongInt;
    Mat : LongInt;
    Soil, Sun : LongInt;
    GMin, GMax : LongInt;
  End;

Const
  { table de CALAGRIC.PAS d'AlimBase (memes valeurs, Mais corrige) }
  Cult : Array[0..NCult - 1] Of TCulture = (
    (Nm:'Betteraves'; HMin:30; HMax:38; SdMin:500; SdMax:1000; RwMin:3000; RwMax:4500;
     DpMin:120; DpMax:120; Mat:63; Soil:sDrain; Sun:uFull; GMin:8; GMax:10),
    (Nm:'Carottes'; HMin:45; HMax:55; SdMin:500; SdMax:700; RwMin:3000; RwMax:3500;
     DpMin:50; DpMax:150; Mat:90; Soil:sLoose; Sun:uFull; GMin:8; GMax:10),
    (Nm:'C'#130'leri'; HMin:22; HMax:25; SdMin:2000; SdMax:2500; RwMin:6000; RwMax:6000;
     DpMin:60; DpMax:120; Mat:90; Soil:sRich + sDrain; Sun:uFull; GMin:7; GMax:21),
    (Nm:'Chou'; HMin:45; HMax:45; SdMin:4500; SdMax:6000; RwMin:6000; RwMax:9000;
     DpMin:120; DpMax:120; Mat:100; Soil:sFertile + sNeutral; Sun:uFull; GMin:7; GMax:10),
    (Nm:'Chou-fleurs'; HMin:60; HMax:72; SdMin:4500; SdMax:4500; RwMin:6000; RwMax:6000;
     DpMin:60; DpMax:60; Mat:70; Soil:sDrain; Sun:uFull; GMin:8; GMax:10),
    (Nm:'Chou fris'#130; HMin:30; HMax:45; SdMin:1500; SdMax:3000; RwMin:3000; RwMax:4500;
     DpMin:125; DpMax:125; Mat:55; Soil:sDrain; Sun:uFull; GMin:5; GMax:8),
    (Nm:'Citrouille'; HMin:200; HMax:200; SdMin:4500; SdMax:4500; RwMin:12200; RwMax:18300;
     DpMin:250; DpMax:250; Mat:120; Soil:sRich + sDrain; Sun:uFull; GMin:7; GMax:10),
    (Nm:'Concombres'; HMin:30; HMax:45; SdMin:4500; SdMax:6000; RwMin:24000; RwMax:24000;
     DpMin:130; DpMax:130; Mat:60; Soil:sDrain; Sun:uFull; GMin:8; GMax:10),
    (Nm:'Courges'; HMin:30; HMax:30; SdMin:4500; SdMax:6000; RwMin:20000; RwMax:20000;
     DpMin:250; DpMax:250; Mat:75; Soil:sDrain; Sun:uFull; GMin:7; GMax:10),
    (Nm:'Courgettes'; HMin:30; HMax:60; SdMin:4500; SdMax:6000; RwMin:9000; RwMax:12000;
     DpMin:200; DpMax:200; Mat:50; Soil:sDrain; Sun:uFull; GMin:7; GMax:10),
    (Nm:#144'pinard'; HMin:20; HMax:20; SdMin:1500; SdMax:1500; RwMin:3000; RwMax:4500;
     DpMin:250; DpMax:400; Mat:42; Soil:sLight + sDrain; Sun:uPart + uFull; GMin:5; GMax:9),
    (Nm:'Haricots'; HMin:45; HMax:45; SdMin:1000; SdMax:1500; RwMin:3000; RwMax:4500;
     DpMin:250; DpMax:250; Mat:51; Soil:sDrain; Sun:uFull; GMin:8; GMax:10),
    (Nm:'Laitue'; HMin:30; HMax:30; SdMin:1500; SdMax:1500; RwMin:3000; RwMax:4500;
     DpMin:30; DpMax:30; Mat:72; Soil:sDrain; Sun:uFull; GMin:7; GMax:10),
    (Nm:'Laitue Simpson'; HMin:15; HMax:18; SdMin:1000; SdMax:1500; RwMin:3000; RwMax:4500;
     DpMin:0; DpMax:50; Mat:45; Soil:sDrain; Sun:uFull + uPart; GMin:7; GMax:14),
    (Nm:'Ma'#139's'; HMin:200; HMax:250; SdMin:750; SdMax:750; RwMin:6000; RwMax:9000;
     DpMin:200; DpMax:500; Mat:63; Soil:sFertil; Sun:uFull; GMin:7; GMax:10),
    (Nm:'Petits pois'; HMin:200; HMax:200; SdMin:250; SdMax:250; RwMin:4500; RwMax:6000;
     DpMin:250; DpMax:250; Mat:70; Soil:sDrain; Sun:uFull; GMin:15; GMax:15),
    (Nm:'Piments'; HMin:50; HMax:60; SdMin:3000; SdMax:4500; RwMin:5000; RwMax:6000;
     DpMin:50; DpMax:100; Mat:75; Soil:sDrain; Sun:uFull + uPart; GMin:7; GMax:21),
    (Nm:'Radis'; HMin:15; HMax:20; SdMin:500; SdMax:1000; RwMin:3000; RwMax:3000;
     DpMin:120; DpMax:120; Mat:27; Soil:sWorked + sMoist; Sun:uFull; GMin:5; GMax:7),
    (Nm:'Tomate'; HMin:90; HMax:120; SdMin:6000; SdMax:6000; RwMin:9000; RwMax:12000;
     DpMin:50; DpMax:50; Mat:95; Soil:sDrain; Sun:uFull; GMin:5; GMax:10),
    (Nm:'Tomate cerise'; HMin:150; HMax:200; SdMin:6000; SdMax:6000; RwMin:9000; RwMax:9000;
     DpMin:60; DpMax:120; Mat:80; Soil:sDrain; Sun:uFull; GMin:7; GMax:10)
  );

  MonthN : Array[1..12] Of String[9] = ('janvier', 'f'#130'vrier', 'mars', 'avril', 'mai', 'juin',
    'juillet', 'ao'#150't', 'septembre', 'octobre', 'novembre', 'd'#130'cembre');
  MonthA : Array[1..12] Of String[6] = ('janv.', 'f'#130'vr.', 'mars', 'avr.', 'mai', 'juin',
    'juil.', 'ao'#150't', 'sept.', 'oct.', 'nov.', 'd'#130'c.');
  DayN : Array[0..6] Of String[8] = ('dimanche', 'lundi', 'mardi', 'mercredi', 'jeudi', 'vendredi',
    'samedi');
  DayA : Array[0..6] Of String[3] = ('Dim', 'Lun', 'Mar', 'Mer', 'Jeu', 'Ven', 'Sam');
  DayI : Array[0..6] Of String[1] = ('D', 'L', 'M', 'M', 'J', 'V', 'S');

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
Function WinCalcFrameRect(H, P, FClient : LongInt) : LongInt; External 'PMWIN';
Function WinMessageBox(HPar, HOwn, PText, PCap, Id, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinPostMsg(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinSendMsg(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinCreateMenu(HPar, P : LongInt) : LongInt; External 'PMWIN';
Function WinQuerySysValue(HD, Ix : LongInt) : LongInt; External 'PMWIN';
Function WinSetFocus(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinSetActiveWindow(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinSetCapture(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinAlarm(HD, Typ : LongInt) : LongInt; External 'PMWIN';
Function WinEnableWindow(H, En : LongInt) : LongInt; External 'PMWIN';
Function WinSetWindowText(H, P : LongInt) : LongInt; External 'PMWIN';
Function WinQueryWindowText(H, Cch, P : LongInt) : LongInt; External 'PMWIN';
Function WinSetPresParam(H, Id, Cb, P : LongInt) : LongInt; External 'PMWIN';
Function GpiSetColor(Hps, C : LongInt) : LongInt; External 'PMGPI';
Function GpiMove(Hps, P : LongInt) : LongInt; External 'PMGPI';
Function GpiLine(Hps, P : LongInt) : LongInt; External 'PMGPI';
Function PrfQueryProfileString(H, A, K, Df, B, M : LongInt) : LongInt; External 'PMMERGE';
Function PrfWriteProfileString(H, A, K, D : LongInt) : LongInt; External 'PMMERGE';
Function DosGetDateTime(P : LongInt) : LongInt; External 'DOSCALLS';
Function DosOpen(PName, PHf, PAct, Cb, Attr, Fl, Mode, PEa : LongInt) : LongInt; External 'DOSCALLS';
Function DosWrite(H, B, Cb, PA : LongInt) : LongInt; External 'DOSCALLS';
Function DosClose(H : LongInt) : LongInt; External 'DOSCALLS';

Var
  Hab, Hmq, Frame, Client, MenuHw, ListHw, Dummy : LongInt;
  NameZ, NameZ2, NameZ3, TxtBuf : Array[0..511] Of Byte;
  HelpBuf : Array[0..2047] Of Byte;
  HelpLen : LongInt;
  MenuT : Array[0..4095] Of Byte;
  MenuLen : LongInt;
  CliW, CliH, FrDW, FrDH : LongInt;
  { etat }
  Cur, SemJ, TodayJ, View, ViewY, ViewM : LongInt;
  Pressed, Hot : LongInt;          { bouton de la barre enfonce }
  ListFill : Boolean;              { remplissage de la liste en cours }
  ExportName : String;
  { sortie du texte : console ou tampon du fichier }
  ToFile : Boolean;
  IoBuf : Array[0..65535] Of Byte;
  IoLen : LongInt;

{ ------------------------------------------------------- utilitaires }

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
  If A <> 0 Then
  Begin
    C := RdB(A);
    While (C <> 0) And (Length(S) < 250) Do
    Begin
      S := S + Chr(C);
      Inc(A);
      C := RdB(A);
    End;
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

Function Z3(S : String) : LongInt;
Begin
  PutZ(LongInt(@NameZ3), S);
  Z3 := LongInt(@NameZ3);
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

Function MinI(A, B : LongInt) : LongInt;
Begin
  If A < B Then MinI := A Else MinI := B;
End;

Function MaxI(A, B : LongInt) : LongInt;
Begin
  If A > B Then MaxI := A Else MaxI := B;
End;

Function UpStr(S : String) : String;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do
    If (S[K] >= 'a') And (S[K] <= 'z') Then S[K] := Chr(Ord(S[K]) - 32);
  UpStr := S;
End;

{ majuscules sans accents (page de codes 850, et quelques lettres de la
  page 1252 qu'une console pourrait envoyer) ; '_' vaut une espace }
Function Fold(S : String) : String;
Var K, C : LongInt;
Begin
  For K := 1 To Length(S) Do
  Begin
    C := Ord(S[K]);
    Case C Of
      130, 136, 137, 138, 144, 232, 233, 234, 235 : C := 69;   { e }
      131, 132, 133, 134, 160, 142, 143, 224, 226 : C := 65;   { a }
      135, 128, 231 : C := 67;                                 { c }
      139, 140, 141, 161, 238, 239 : C := 73;                  { i }
      147, 148, 149, 162, 153, 244 : C := 79;                  { o }
      129, 150, 151, 163, 154, 249, 251 : C := 85;             { u }
      95 : C := 32;
    End;
    If (C >= 97) And (C <= 122) Then C := C - 32;
    S[K] := Chr(C);
  End;
  Fold := S;
End;

Function Trim(S : String) : String;
Begin
  While (Length(S) > 0) And (S[1] = ' ') Do Delete(S, 1, 1);
  While (Length(S) > 0) And (S[Length(S)] = ' ') Do Delete(S, Length(S), 1);
  Trim := S;
End;

Function RTrim(S : String) : String;
Begin
  While (Length(S) > 0) And (S[Length(S)] = ' ') Do Delete(S, Length(S), 1);
  RTrim := S;
End;

Function IStr(V : LongInt) : String;
Var S : String; Neg : Boolean;
Begin
  Neg := V < 0;
  If Neg Then V := -V;
  S := '';
  Repeat
    S := Chr(48 + V Mod 10) + S;
    V := V Div 10;
  Until V = 0;
  If Neg Then S := '-' + S;
  IStr := S;
End;

Function Pad0(V, N : LongInt) : String;
Var S : String;
Begin
  S := IStr(V);
  While Length(S) < N Do S := '0' + S;
  Pad0 := S;
End;

Function PadR(S : String; N : LongInt) : String;
Begin
  While Length(S) < N Do S := S + ' ';
  PadR := S;
End;

Function PadL(S : String; N : LongInt) : String;
Begin
  While Length(S) < N Do S := ' ' + S;
  PadL := S;
End;

Function Spaces(N : LongInt) : String;
Begin
  Spaces := PadR('', N);
End;

{ entier positif ; Ok faux si ce n'est pas un nombre }
Function UVal(S : String; Var Ok : Boolean) : LongInt;
Var K, V : LongInt;
Begin
  S := Trim(S);
  Ok := False; UVal := 0;
  If (Length(S) = 0) Or (Length(S) > 6) Then Exit;
  V := 0;
  For K := 1 To Length(S) Do
  Begin
    If (S[K] < '0') Or (S[K] > '9') Then Exit;
    V := V * 10 + Ord(S[K]) - 48;
  End;
  UVal := V;
  Ok := True;
End;

Function IsNum(S : String) : Boolean;
Var Ok : Boolean;
Begin
  Dummy := UVal(S, Ok);
  IsNum := Ok;
End;

Function Cap(S : String) : String;
Begin
  If (Length(S) > 0) And (S[1] >= 'a') And (S[1] <= 'z') Then S[1] := Chr(Ord(S[1]) - 32);
  Cap := S;
End;

{ ------------------------------------------------- calcul des dates }

Function IsLeap(Y : LongInt) : Boolean;
Begin
  IsLeap := ((Y Mod 4 = 0) And (Y Mod 100 <> 0)) Or (Y Mod 400 = 0);
End;

Function MonthDays(Y, M : LongInt) : LongInt;
Begin
  Case M Of
    2 : If IsLeap(Y) Then MonthDays := 29 Else MonthDays := 28;
    4, 6, 9, 11 : MonthDays := 30;
  Else
    MonthDays := 31;
  End;
End;

Function ValidDate(Y, M, D : LongInt) : Boolean;
Begin
  ValidDate := (Y >= 1) And (Y <= 9999) And (M >= 1) And (M <= 12) And (D >= 1) And (D <= MonthDays(Y, M));
End;

{ numero de jour julien d'une date du calendrier gregorien }
Function ToJdn(Y, M, D : LongInt) : LongInt;
Var A, YY, MM : LongInt;
Begin
  A := (14 - M) Div 12;
  YY := Y + 4800 - A;
  MM := M + 12 * A - 3;
  ToJdn := D + (153 * MM + 2) Div 5 + 365 * YY + YY Div 4 - YY Div 100 + YY Div 400 - 32045;
End;

Procedure FromJdn(J : LongInt; Var Y, M, D : LongInt);
Var A, B, C, DD, E, MM : LongInt;
Begin
  A := J + 32044;
  B := (4 * A + 3) Div 146097;
  C := A - (146097 * B) Div 4;
  DD := (4 * C + 3) Div 1461;
  E := C - (1461 * DD) Div 4;
  MM := (5 * E + 2) Div 153;
  D := E - (153 * MM + 2) Div 5 + 1;
  M := MM + 3 - 12 * (MM Div 10);
  Y := 100 * B + DD - 4800 + MM Div 10;
End;

Const
  JMin = 1721426;                  { 1er janvier de l'an 1 }
  JMax = 5373119;                  { 31 decembre 9999 }

{ 0 dimanche ... 6 samedi }
Function WeekDay(J : LongInt) : LongInt;
Begin
  WeekDay := (J + 1) Mod 7;
End;

Function YearOf(J : LongInt) : LongInt;
Var Y, M, D : LongInt;
Begin
  FromJdn(J, Y, M, D);
  YearOf := Y;
End;

Function MonthOf(J : LongInt) : LongInt;
Var Y, M, D : LongInt;
Begin
  FromJdn(J, Y, M, D);
  MonthOf := M;
End;

Function DayOf(J : LongInt) : LongInt;
Var Y, M, D : LongInt;
Begin
  FromJdn(J, Y, M, D);
  DayOf := D;
End;

Function DayNum(D : LongInt) : String;
Begin
  If D = 1 Then DayNum := '1er' Else DayNum := IStr(D);
End;

{ "lundi 5 avril 2027" }
Function LongDate(J : LongInt) : String;
Var Y, M, D : LongInt;
Begin
  FromJdn(J, Y, M, D);
  LongDate := DayN[WeekDay(J)] + ' ' + DayNum(D) + ' ' + MonthN[M] + ' ' + IStr(Y);
End;

{ "5 avr." }
Function TinyDate(J : LongInt) : String;
Var Y, M, D : LongInt;
Begin
  FromJdn(J, Y, M, D);
  TinyDate := DayNum(D) + ' ' + MonthA[M];
End;

{ "05/04/2027" }
Function ShortDate(J : LongInt) : String;
Var Y, M, D : LongInt;
Begin
  FromJdn(J, Y, M, D);
  ShortDate := Pad0(D, 2) + '/' + Pad0(M, 2) + '/' + Pad0(Y, 4);
End;

{ "du 13 au 15 avril 2027", "du 30 avril au 2 mai 2027", "le 20 avril 2027" }
Function SpanText(J1, J2 : LongInt) : String;
Var Y1, M1, D1, Y2, M2, D2 : LongInt;
Begin
  FromJdn(J1, Y1, M1, D1);
  FromJdn(J2, Y2, M2, D2);
  If J1 = J2 Then SpanText := 'le ' + LongDate(J1)
  Else If (Y1 = Y2) And (M1 = M2) Then
    SpanText := 'du ' + DayNum(D1) + ' au ' + DayNum(D2) + ' ' + MonthN[M2] + ' ' + IStr(Y2)
  Else If Y1 = Y2 Then
    SpanText := 'du ' + DayNum(D1) + ' ' + MonthN[M1] + ' au ' + DayNum(D2) + ' ' + MonthN[M2] + ' ' + IStr(Y2)
  Else
    SpanText := 'du ' + DayNum(D1) + ' ' + MonthN[M1] + ' ' + IStr(Y1) + ' au ' + DayNum(D2) + ' ' + MonthN[M2] +
                ' ' + IStr(Y2);
End;

Function GetToday : LongInt;
Var T : Array[0..15] Of Byte; Y : LongInt;
Begin
  FillChar(T, SizeOf(T), 0);
  Dummy := DosGetDateTime(LongInt(@T));
  Y := T[6] + T[7] * 256;
  If ValidDate(Y, T[5], T[4]) Then GetToday := ToJdn(Y, T[5], T[4])
  Else GetToday := ToJdn(2026, 1, 1);
End;

{ ------------------------------------------------------- les cultures }

{ culture par son nom : egalite sans majuscules ni accents, sinon debut
  du nom (au moins 3 lettres) qui ne designe qu'une culture ; -1 sinon }
Function FindCulture(S : String) : LongInt;
Var K, R, N : LongInt; F : String;
Begin
  F := Trim(Fold(S));
  R := -1;
  For K := 0 To NCult - 1 Do
    If Fold(Cult[K].Nm) = F Then R := K;
  If (R < 0) And (Length(F) >= 3) Then
  Begin
    N := 0;
    For K := 0 To NCult - 1 Do
      If Copy(Fold(Cult[K].Nm), 1, Length(F)) = F Then
      Begin
        Inc(N);
        R := K;
      End;
    If N <> 1 Then R := -1;
  End;
  FindCulture := R;
End;

{ centiemes -> "1,25", "0,5", "30" }
Function Dim(V : LongInt) : String;
Var S : String; F : LongInt;
Begin
  S := IStr(V Div 100);
  F := V Mod 100;
  If F <> 0 Then
  Begin
    If F Mod 10 = 0 Then S := S + ',' + IStr(F Div 10)
    Else S := S + ',' + Pad0(F, 2);
  End;
  Dim := S;
End;

Function Range(A, B : LongInt; U : String) : String;
Begin
  If A = B Then Range := Dim(A) + ' ' + U
  Else Range := Dim(A) + ' '#133' ' + Dim(B) + ' ' + U;
End;

Function HeightText(C : LongInt) : String;
Begin
  HeightText := Range(Cult[C].HMin * 100, Cult[C].HMax * 100, 'cm');
End;

Function SoilText(C : LongInt) : String;
Var S : String; B : LongInt;

  Procedure Add(Bit : LongInt; T : String);
  Begin
    If (B And Bit) <> 0 Then
    Begin
      If S <> '' Then S := S + ', ';
      S := S + T;
    End;
  End;

Begin
  S := ''; B := Cult[C].Soil;
  Add(sFertile, 'fertile');
  Add(sLight, 'l'#130'ger');
  Add(sLoose, 'meuble');
  Add(sMoist, 'humide');
  Add(sNeutral, 'neutre');
  Add(sRich, 'riche');
  Add(sDrain, 'bien drain'#130);
  Add(sFertil, 'bien fertilis'#130);
  Add(sWorked, 'bien travaill'#130);
  SoilText := S;
End;

Function SunText(C : LongInt) : String;
Begin
  Case Cult[C].Sun Of
    uPart : SunText := 'mi-ombre';
    uFull : SunText := 'plein soleil';
  Else
    SunText := 'plein soleil ou mi-ombre';
  End;
End;

Function GermText(C : LongInt) : String;
Begin
  If Cult[C].GMin = Cult[C].GMax Then GermText := IStr(Cult[C].GMin) + ' jours'
  Else GermText := IStr(Cult[C].GMin) + ' '#133' ' + IStr(Cult[C].GMax) + ' jours';
End;

{ phase du jour J pour la culture C semee le jour S (jour 0) }
Function PhaseOf(C, S, J : LongInt) : LongInt;
Var D : LongInt;
Begin
  D := J - S;
  If D = 0 Then PhaseOf := pSemis
  Else If (D >= Cult[C].GMin) And (D <= Cult[C].GMax) Then PhaseOf := pGerm
  Else If D = Cult[C].Mat Then PhaseOf := pMat
  Else If (D > 0) And (D < Cult[C].Mat) Then PhaseOf := pGrow
  Else PhaseOf := pNone;
End;

{ ------------------------------------- calendrier en texte (commande) }

Procedure Out(S : String);
Var K : LongInt;
Begin
  If Not ToFile Then
  Begin
    WriteLn(S);
    Exit;
  End;
  For K := 1 To Length(S) Do
    If IoLen < SizeOf(IoBuf) - 2 Then
    Begin
      IoBuf[IoLen] := Ord(S[K]);
      Inc(IoLen);
    End;
  If IoLen < SizeOf(IoBuf) - 2 Then
  Begin
    IoBuf[IoLen] := 13; IoBuf[IoLen + 1] := 10; IoLen := IoLen + 2;
  End;
End;

{ un mois au format de l'original : colonnes de 9 caracteres, une ligne
  de numeros et une ligne de marques par semaine }
Procedure TextMonth(C, S, Y, M : LongInt);
Var D, I, N, J : LongInt; L1, L2, T : String;
Begin
  Out(Cap(MonthN[M]) + ' ' + IStr(Y));
  Out('');
  Out('Dimanche Lundi    Mardi    Mercredi Jeudi    Vendredi Samedi');
  J := ToJdn(Y, M, 1);
  D := WeekDay(J);
  N := MonthDays(Y, M);
  L1 := Spaces(9 * D); L2 := L1;
  For I := 1 To N Do
  Begin
    L1 := L1 + PadL(IStr(I), 2) + Spaces(7);
    Case PhaseOf(C, S, J + I - 1) Of
      pSemis : T := 'Semer';
      pGerm : T := 'Germin.';
      pMat : T := 'Maturit'#130;
    Else
      T := '';
    End;
    L2 := L2 + PadR(T, 9);
    If ((D + I) Mod 7 = 0) Or (I = N) Then
    Begin
      Out(RTrim(L1));
      Out(RTrim(L2));
      L1 := ''; L2 := '';
    End;
  End;
  Out('');
End;

Procedure TextCalendar(C, S : LongInt);
Var J, Y, M, Y2, M2, K : LongInt; T : String;
Begin
  T := 'Calendrier agricole : ' + Cult[C].Nm;
  Out(T);
  T := '';
  For K := 1 To Length('Calendrier agricole : ' + Cult[C].Nm) Do T := T + '=';
  Out(T);
  Out('');
  Out('Semis                  : ' + LongDate(S));
  Out('Germination            : ' + SpanText(S + Cult[C].GMin, S + Cult[C].GMax) + ' (' + GermText(C) + ')');
  Out('Maturit'#130' (r'#130'colte)     : ' + LongDate(S + Cult[C].Mat) + ' (' + IStr(Cult[C].Mat) +
      ' jours apr'#138's le semis)');
  Out('Hauteur                : ' + HeightText(C));
  Out('Espacement des graines : ' + Range(Cult[C].SdMin, Cult[C].SdMax, 'cm'));
  Out('Espacement des rangs   : ' + Range(Cult[C].RwMin, Cult[C].RwMax, 'cm'));
  Out('Profondeur du semis    : ' + Range(Cult[C].DpMin, Cult[C].DpMax, 'cm'));
  Out('Sol                    : ' + SoilText(C));
  Out('Ensoleillement         : ' + SunText(C));
  Out('');
  FromJdn(S, Y, M, K);
  FromJdn(S + Cult[C].Mat, Y2, M2, K);
  J := 0;
  While ((Y < Y2) Or ((Y = Y2) And (M <= M2))) And (J < 12) Do
  Begin
    TextMonth(C, S, Y, M);
    Inc(M);
    If M > 12 Then
    Begin
      M := 1;
      Inc(Y);
    End;
    Inc(J);
  End;
End;

Procedure ListCultures;
Var K : LongInt; G : String;
Begin
  WriteLn('Cultures du Calendrier agricole (CALAGRIC legume [jour] [mois] [annee]) :');
  WriteLn;
  WriteLn('Culture        Hauteur      Graines    Rangs        Profondeur   Germ.  Matur.');
  WriteLn('-------------- ------------ ---------- ------------ ------------ ------ ------');
  For K := 0 To NCult - 1 Do
  Begin
    If Cult[K].GMin = Cult[K].GMax Then G := IStr(Cult[K].GMin) + ' j'
    Else G := IStr(Cult[K].GMin) + '-' + IStr(Cult[K].GMax) + ' j';
    WriteLn(PadR(Cult[K].Nm, 15) + PadR(HeightText(K), 13) + PadR(Range(Cult[K].SdMin, Cult[K].SdMax, 'cm'), 11) +
            PadR(Range(Cult[K].RwMin, Cult[K].RwMax, 'cm'), 13) + PadR(Range(Cult[K].DpMin, Cult[K].DpMax, 'cm'), 13) +
            PadR(G, 7) + IStr(Cult[K].Mat) + ' j');
  End;
  WriteLn;
  WriteLn('Hauteur de la plante ; espacement des graines et des rangs ; profondeur du');
  WriteLn('semis ; jours apr'#138's le semis jusqu'#39#133' la germination et '#133' la maturit'#130'.');
End;

Procedure KnownList;
Var K : LongInt; S : String;
Begin
  WriteLn('Cultures connues :');
  S := ' ';
  For K := 0 To NCult - 1 Do
  Begin
    If Length(S) + Length(Cult[K].Nm) + 2 > 76 Then
    Begin
      WriteLn(S);
      S := ' ';
    End;
    S := S + ' ' + Cult[K].Nm;
    If K < NCult - 1 Then S := S + ',';
  End;
  WriteLn(S);
End;

Procedure Help;
Begin
  WriteLn('CALAGRIC : Cette commande permet d''afficher un calendrier agricole.');
  WriteLn;
  WriteLn('Syntaxe : CALAGRIC legume [jour] [mois] [annee]');
  WriteLn('          CALAGRIC /LISTE');
  WriteLn('          CALAGRIC [/PM [legume [jour] [mois] [annee]]]');
  WriteLn;
  WriteLn(' legume   Ce param'#138'tre permet d''indiquer le nom du l'#130'gume');
  WriteLn(' jour     Ce param'#138'tre permet d''indiquer le jour du mois');
  WriteLn(' mois     Ce param'#138'tre permet d''indiquer le num'#130'ro du mois');
  WriteLn(' annee    Ce param'#138'tre permet d''indiquer l''ann'#130'e');
  WriteLn(' /LISTE   Ce param'#138'tre permet d''afficher la liste des cultures');
  WriteLn(' /PM      Ce param'#138'tre permet d''ouvrir la fen'#136'tre (Presentation Manager)');
  WriteLn;
  WriteLn('Sans param'#138'tre, la fen'#136'tre du Calendrier agricole s''ouvre. Le jour, le mois');
  WriteLn('et l''ann'#130'e absents sont ceux d''aujourd''hui. Un nom de plusieurs mots s'''#130'crit');
  WriteLn('tel quel (CALAGRIC Petits pois 5 4 2027) ou entre guillemets ; le d'#130'but du');
  WriteLn('nom suffit (CALAGRIC carot) et les accents sont facultatifs (CALAGRIC Mais).');
  WriteLn('Le calendrier va du mois du semis au mois de la maturit'#130' (r'#130'colte).');
End;

{ ------------------------------------------- lecture des parametres }

Var
  ArgN : LongInt;
  Args : Array[1..16] Of String;
  ArgErr : String;

{ legume et date dans Args[A..ArgN] : Cur et SemJ ; faux et ArgErr si
  c'est impossible }
Function ParseCulture(A : LongInt) : Boolean;
Var K, N, Ci, Nn, Y, M, D, V : LongInt; S : String; Ok, AllNum : Boolean;
Begin
  ParseCulture := False;
  ArgErr := '';
  Ci := -1; Nn := 0;
  N := MinI(4, ArgN - A + 1);
  While (N >= 1) And (Ci < 0) Do
  Begin
    { les parametres qui suivent le nom doivent etre des nombres }
    AllNum := ArgN - (A + N - 1) <= 3;
    For K := A + N To ArgN Do
      If Not IsNum(Args[K]) Then AllNum := False;
    If AllNum Then
    Begin
      S := '';
      For K := A To A + N - 1 Do
      Begin
        If S <> '' Then S := S + ' ';
        S := S + Args[K];
      End;
      Ci := FindCulture(S);
      If Ci >= 0 Then Nn := N;
    End;
    Dec(N);
  End;
  If Ci < 0 Then
  Begin
    ArgErr := 'l'#130'gume inconnu "' + Args[A] + '"';
    Exit;
  End;
  FromJdn(GetToday, Y, M, D);
  K := A + Nn;
  If K <= ArgN Then
  Begin
    V := UVal(Args[K], Ok);
    If Not Ok Or (V < 1) Or (V > 31) Then
    Begin
      ArgErr := 'jour invalide "' + Args[K] + '"';
      Exit;
    End;
    D := V;
  End;
  If K + 1 <= ArgN Then
  Begin
    V := UVal(Args[K + 1], Ok);
    If Not Ok Or (V < 1) Or (V > 12) Then
    Begin
      ArgErr := 'mois invalide "' + Args[K + 1] + '" (1 '#133' 12)';
      Exit;
    End;
    M := V;
  End;
  If K + 2 <= ArgN Then
  Begin
    V := UVal(Args[K + 2], Ok);
    If Not Ok Or (V < 1) Or (V > 9998) Then
    Begin
      ArgErr := 'ann'#130'e invalide "' + Args[K + 2] + '" (1 '#133' 9998)';
      Exit;
    End;
    Y := V;
  End;
  If D > MonthDays(Y, M) Then
  Begin
    ArgErr := 'jour invalide : ' + MonthN[M] + ' ' + IStr(Y) + ' a ' + IStr(MonthDays(Y, M)) + ' jours';
    Exit;
  End;
  Cur := Ci;
  SemJ := ToJdn(Y, M, D);
  ParseCulture := True;
End;

{ ------------------------------------------------- dessin (fenetre) }

Procedure Beep;
Begin
  If Client <> 0 Then Dummy := WinAlarm(HWND_DESKTOP, 2);
End;

Procedure Redraw;
Begin
  If Client <> 0 Then Dummy := WinInvalidateRect(Client, 0, 0);
End;

{ couleur d'une lettre de CultIco au point (X, Y) de l'icone }
Function IcoClr(Ch : Char; X, Y : LongInt) : LongInt;
Begin
  Case Ch Of
    'g' : IcoClr := CLR_GREEN;
    'G' : IcoClr := CLR_DARKGREEN;
    'r' : IcoClr := CLR_RED;
    'R' : IcoClr := CLR_DARKRED;
    'o' : IcoClr := CLR_BROWN;
    'O' : If ((X + Y) And 1) = 0 Then IcoClr := CLR_BROWN Else IcoClr := CLR_RED;
    'y' : IcoClr := CLR_YELLOW;
    'w' : IcoClr := CLR_WHITE;
    'l' : IcoClr := CLR_PALEGRAY;
    'p' : IcoClr := CLR_PINK;
    'P' : IcoClr := CLR_DARKPINK;
  Else
    IcoClr := -99;
  End;
End;

{ icone de la culture C, coin inferieur gauche (X, Y) en coordonnees de
  PM (Y vers le haut, comme le rclItem de WM_DRAWITEM) : une ligne GPI
  par suite de points de meme couleur }
Procedure DrawCultIco(Hps, X, Y, C : LongInt);
Var R, Col, Run, Cur, Cl, Yy : LongInt; S : String[IcoN]; P : Array[0..1] Of LongInt;
Begin
  If (C < 0) Or (C >= NCult) Then Exit;
  For R := 0 To IcoN - 1 Do
  Begin
    S := CultIco[C * IcoN + R];
    Yy := Y + IcoN - 1 - R;
    Cur := -99; Run := 0;
    For Col := 0 To IcoN Do
    Begin
      If Col < IcoN Then Cl := IcoClr(S[Col + 1], Col, R) Else Cl := -99;
      If Cl <> Cur Then
      Begin
        If Cur <> -99 Then
        Begin
          Dummy := GpiSetColor(Hps, Cur);
          P[0] := X + Run; P[1] := Yy;
          Dummy := GpiMove(Hps, LongInt(@P));
          P[0] := X + Col - 1;
          Dummy := GpiLine(Hps, LongInt(@P));
        End;
        Cur := Cl; Run := Col;
      End;
    End;
  End;
End;

Procedure GLine(Hps, X1, Y1, X2, Y2, C : LongInt);
Var P : Array[0..1] Of LongInt;
Begin
  Dummy := GpiSetColor(Hps, C);
  P[0] := X1; P[1] := CliH - 1 - Y1;
  Dummy := GpiMove(Hps, LongInt(@P));
  P[0] := X2; P[1] := CliH - 1 - Y2;
  Dummy := GpiLine(Hps, LongInt(@P));
End;

{ rectangle plein : X1..X2-1, Y1..Y2-1 (Y vers le bas) }
Procedure Fill(Hps, X1, Y1, X2, Y2, C : LongInt);
Var Rc : Array[0..3] Of LongInt;
Begin
  If (X2 <= X1) Or (Y2 <= Y1) Then Exit;
  Rc[0] := X1; Rc[1] := CliH - Y2; Rc[2] := X2; Rc[3] := CliH - Y1;
  Dummy := WinFillRect(Hps, LongInt(@Rc), C);
End;

{ cadre d'un pixel : haut et gauche Lt, bas et droite Dk (bornes incluses) }
Procedure Bevel(Hps, X1, Y1, X2, Y2, Lt, Dk : LongInt);
Begin
  GLine(Hps, X1, Y2, X1, Y1, Lt); GLine(Hps, X1, Y1, X2, Y1, Lt);
  GLine(Hps, X1 + 1, Y2, X2, Y2, Dk); GLine(Hps, X2, Y2, X2, Y1 + 1, Dk);
End;

Procedure Frame1(Hps, X1, Y1, X2, Y2, C : LongInt);
Begin
  Bevel(Hps, X1, Y1, X2, Y2, C, C);
End;

{ champ en creux de PM }
Procedure Sunken(Hps, X1, Y1, X2, Y2 : LongInt);
Begin
  Bevel(Hps, X1, Y1, X2, Y2, CLR_DARKGRAY, CLR_WHITE);
  Bevel(Hps, X1 + 1, Y1 + 1, X2 - 1, Y2 - 1, CLR_BLACK, CLR_PALEGRAY);
End;

Procedure DrawText(Hps, X1, Y1, X2, Y2 : LongInt; S : String; Fg, Bg, Fl : LongInt);
Var Rc : Array[0..3] Of LongInt;
Begin
  If S = '' Then Exit;
  PutZ(LongInt(@TxtBuf), S);
  Rc[0] := X1; Rc[1] := CliH - Y2; Rc[2] := X2; Rc[3] := CliH - Y1;
  Dummy := WinDrawText(Hps, Length(S), LongInt(@TxtBuf), LongInt(@Rc), Fg, Bg, Fl);
End;

{ texte d'une ligne de 16 points a partir de (X, Y), N caracteres au plus }
Procedure TextAt(Hps, X, Y : LongInt; S : String; N, Fg, Bg : LongInt);
Begin
  If Length(S) > N Then S := Copy(S, 1, N);
  DrawText(Hps, X, Y, X + Length(S) * 8, Y + 16, S, Fg, Bg, DT_LEFT);
End;

{ couleurs d'une phase : fond et texte }
Procedure PhaseColors(P : LongInt; Var Bg, Fg : LongInt);
Begin
  Case P Of
    pSemis : Begin Bg := CLR_DARKGREEN; Fg := CLR_WHITE; End;
    pGerm : Begin Bg := CLR_YELLOW; Fg := CLR_BLACK; End;
    pMat : Begin Bg := CLR_RED; Fg := CLR_WHITE; End;
  Else
    Begin Bg := CLR_WHITE; Fg := CLR_BLACK; End;
  End;
End;

{ --- barre des boutons }

Const
  NavX : Array[0..NNav - 1] Of LongInt = (6, 70, 142, 222, 586);
  NavW : Array[0..NNav - 1] Of LongInt = (60, 68, 72, 28, 28);
  NavCmd : Array[0..NNav - 1] Of LongInt = (cmMonth, cmSeason, cmDate, cmPrevM, cmNextM);

Function NavText(I : LongInt) : String;
Begin
  Case I Of
    0 : NavText := 'Mois';
    1 : NavText := 'Saison';
    2 : NavText := 'Semis...';
    3 : NavText := '<';
  Else
    NavText := '>';
  End;
End;

Function NavOn(I : LongInt) : Boolean;
Begin
  NavOn := ((I = 0) And (View = vMonth)) Or ((I = 1) And (View = vSeason));
End;

Procedure DrawNavBtn(Hps, I : LongInt);
Var Dn : Boolean; X1, Y1, X2, Y2, D, Fg : LongInt;
Begin
  Dn := ((Pressed = I) And (Hot = I)) Or NavOn(I);
  X1 := NavX[I]; Y1 := NavY1; X2 := NavX[I] + NavW[I] - 1; Y2 := NavY2;
  Fill(Hps, X1, Y1, X2 + 1, Y2 + 1, CLR_PALEGRAY);
  If Dn Then
  Begin
    Bevel(Hps, X1, Y1, X2, Y2, CLR_BLACK, CLR_WHITE);
    Bevel(Hps, X1 + 1, Y1 + 1, X2 - 1, Y2 - 1, CLR_DARKGRAY, CLR_PALEGRAY);
  End
  Else
  Begin
    Bevel(Hps, X1, Y1, X2, Y2, CLR_WHITE, CLR_BLACK);
    Bevel(Hps, X1 + 1, Y1 + 1, X2 - 1, Y2 - 1, CLR_PALEGRAY, CLR_DARKGRAY);
  End;
  D := Ord(Dn);
  If NavOn(I) Then Fg := CLR_DARKBLUE Else Fg := CLR_BLACK;
  DrawText(Hps, X1 + 2 + D, Y1 + 2 + D, X2 - 1 + D, Y2 - 1 + D, NavText(I), Fg, CLR_PALEGRAY,
           DT_CENTER Or DT_VCENTER);
End;

Procedure AddMonth(Var Y, M : LongInt; N : LongInt);
Var T : LongInt;
Begin
  T := Y * 12 + (M - 1) + N;
  If T < 12 Then T := 12;
  If T > 9999 * 12 + 11 Then T := 9999 * 12 + 11;
  Y := T Div 12;
  M := T Mod 12 + 1;
End;

Function PeriodTitle : String;
Var Y2, M2 : LongInt;
Begin
  If View = vSeason Then
  Begin
    Y2 := ViewY; M2 := ViewM;
    AddMonth(Y2, M2, 5);
    If Y2 = ViewY Then
      PeriodTitle := Cap(MonthN[ViewM]) + ' '#133' ' + MonthN[M2] + ' ' + IStr(Y2)
    Else
      PeriodTitle := Cap(MonthN[ViewM]) + ' ' + IStr(ViewY) + ' '#133' ' + MonthN[M2] + ' ' + IStr(Y2);
  End
  Else PeriodTitle := Cap(MonthN[ViewM]) + ' ' + IStr(ViewY);
End;

Procedure PaintNav(Hps : LongInt);
Var I : LongInt;
Begin
  For I := 0 To NNav - 1 Do DrawNavBtn(Hps, I);
  Fill(Hps, TitX1 + 2, NavY1 + 2, TitX2 - 1, NavY2 - 1, CLR_WHITE);
  Sunken(Hps, TitX1, NavY1, TitX2, NavY2);
  DrawText(Hps, TitX1 + 2, NavY1 + 2, TitX2 - 2, NavY2 - 1, PeriodTitle, CLR_DARKBLUE, CLR_WHITE,
           DT_CENTER Or DT_VCENTER);
  GLine(Hps, 0, NavH, CliW - 1, NavH, CLR_DARKGRAY);
  GLine(Hps, 0, NavH + 1, CliW - 1, NavH + 1, CLR_WHITE);
End;

Function HitNav(X, Y : LongInt) : LongInt;
Var I, R : LongInt;
Begin
  R := -1;
  If (Y >= NavY1) And (Y <= NavY2) Then
    For I := 0 To NNav - 1 Do
      If (X >= NavX[I]) And (X < NavX[I] + NavW[I]) Then R := I;
  HitNav := R;
End;

{ --- colonne de gauche : titre de la liste et fiche }

Var
  FiL, FiV : Array[0..15] Of String[40];
  FiN : LongInt;

{ une ligne de la fiche ; la valeur est coupee aux espaces (13
  caracteres par ligne) }
Procedure FiAdd(L, V : String);
Var P, Q : LongInt; S : String;
Begin
  While (V <> '') And (FiN < 16) Do
  Begin
    If Length(V) <= 13 Then
    Begin
      S := V; V := '';
    End
    Else
    Begin
      P := 0;
      For Q := 1 To 14 Do
        If V[Q] = ' ' Then P := Q;
      If P = 0 Then P := 14;
      S := RTrim(Copy(V, 1, P - 1));
      V := Trim(Copy(V, P + 1, 255));
    End;
    FiL[FiN] := L; FiV[FiN] := S;
    Inc(FiN);
    L := '';
  End;
End;

Procedure BuildFiche;
Begin
  FiN := 0;
  FiAdd('Hauteur', HeightText(Cur));
  FiAdd('Graines', Range(Cult[Cur].SdMin, Cult[Cur].SdMax, 'cm'));
  FiAdd('Rangs', Range(Cult[Cur].RwMin, Cult[Cur].RwMax, 'cm'));
  FiAdd('Profondeur', Range(Cult[Cur].DpMin, Cult[Cur].DpMax, 'cm'));
  FiAdd('Sol', SoilText(Cur));
  FiAdd('Soleil', SunText(Cur));
  FiAdd('Germination', GermText(Cur));
  FiAdd('Maturit'#130, IStr(Cult[Cur].Mat) + ' jours');
End;

Procedure PaintLeft(Hps : LongInt);
Var K, Y : LongInt;
Begin
  DrawText(Hps, LX1, 36, LX2, 52, 'Culture (' + IStr(NCult) + ')', CLR_DARKBLUE, CLR_PALEGRAY, DT_LEFT Or DT_VCENTER);
  DrawText(Hps, LX1, FY1 - 18, LX2, FY1 - 2, 'Fiche : ' + Cult[Cur].Nm, CLR_DARKBLUE, CLR_PALEGRAY,
           DT_LEFT Or DT_VCENTER);
  Fill(Hps, LX1 + 2, FY1 + 2, LX2 - 1, FY2 - 1, CLR_WHITE);
  Sunken(Hps, LX1, FY1, LX2, FY2);
  BuildFiche;
  Y := FY1 + 5;
  For K := 0 To FiN - 1 Do
  Begin
    TextAt(Hps, LX1 + 6, Y, FiL[K], 12, CLR_DARKGRAY, CLR_WHITE);
    TextAt(Hps, LX1 + 98, Y, FiV[K], 13, CLR_BLACK, CLR_WHITE);
    Y := Y + 16;
  End;
End;

{ --- vue Mois }

Function CellJ(Y, M, R, C : LongInt) : LongInt;
Var J1 : LongInt;
Begin
  J1 := ToJdn(Y, M, 1);
  CellJ := J1 - WeekDay(J1) + R * 7 + C;
End;

Procedure PaintMonth(Hps : LongInt);
Var R, C, J, X, Y, P, Bg, Fg, Nf : LongInt; InM : Boolean; T : String;
Begin
  For C := 0 To 6 Do
  Begin
    X := GX + C * GCW;
    Fill(Hps, X, GHY, X + GCW, GHY + GHH, CLR_PALEGRAY);
    Bevel(Hps, X, GHY, X + GCW - 1, GHY + GHH - 1, CLR_WHITE, CLR_DARKGRAY);
    If C = 0 Then Fg := CLR_DARKRED Else Fg := CLR_BLACK;
    DrawText(Hps, X, GHY + 1, X + GCW, GHY + GHH - 1, DayA[C], Fg, CLR_PALEGRAY, DT_CENTER Or DT_VCENTER);
  End;
  For R := 0 To 5 Do
    For C := 0 To 6 Do
    Begin
      J := CellJ(ViewY, ViewM, R, C);
      X := GX + C * GCW; Y := GRY + R * GRH;
      InM := (J >= JMin) And (J <= JMax) And (MonthOf(J) = ViewM);
      If InM Then
      Begin
        P := PhaseOf(Cur, SemJ, J);
        PhaseColors(P, Bg, Fg);
        If (C = 0) And (P <> pSemis) And (P <> pMat) And (P <> pGerm) Then Nf := CLR_DARKRED Else Nf := Fg;
      End
      Else
      Begin
        P := pNone; Bg := CLR_PALEGRAY; Fg := CLR_DARKGRAY; Nf := CLR_DARKGRAY;
      End;
      Fill(Hps, X, Y, X + GCW, Y + GRH, Bg);
      Frame1(Hps, X, Y, X + GCW - 1, Y + GRH - 1, CLR_DARKGRAY);
      If (J >= JMin) And (J <= JMax) Then
        DrawText(Hps, X + 4, Y + 2, X + 30, Y + 18, IStr(DayOf(J)), Nf, Bg, DT_LEFT);
      If P = pGrow Then Fill(Hps, X + 3, Y + GRH - 6, X + GCW - 3, Y + GRH - 3, CLR_GREEN);
      Case P Of
        pSemis : T := 'Semis';
        pGerm : T := 'Germ.';
        pMat : T := 'R'#130'colte';
      Else
        T := '';
      End;
      If T <> '' Then DrawText(Hps, X, Y + 21, X + GCW, Y + 37, T, Fg, Bg, DT_CENTER);
      If InM And (J = TodayJ) Then
      Begin
        Frame1(Hps, X + 1, Y + 1, X + GCW - 2, Y + GRH - 2, CLR_BLUE);
        Frame1(Hps, X + 2, Y + 2, X + GCW - 3, Y + GRH - 3, CLR_BLUE);
      End;
    End;
End;

Function HitMonth(X, Y : LongInt) : LongInt;
Var R, C : LongInt;
Begin
  HitMonth := -1;
  If (X < GX) Or (X >= GX + 7 * GCW) Or (Y < GRY) Or (Y >= GRY + 6 * GRH) Then Exit;
  C := (X - GX) Div GCW; R := (Y - GRY) Div GRH;
  HitMonth := CellJ(ViewY, ViewM, R, C);
End;

{ --- vue Saison : six petits mois }

Procedure MiniOrigin(K : LongInt; Var X, Y : LongInt);
Begin
  X := MX0 + (K Mod 3) * (MiniW + MGap);
  Y := MY0 + (K Div 3) * (MH + MGap);
End;

Procedure PaintSeason(Hps : LongInt);
Var K, Yy, Mm, X0, Y0, R, C, J, X, Y, P, Bg, Fg : LongInt;
Begin
  For K := 0 To 5 Do
  Begin
    Yy := ViewY; Mm := ViewM;
    AddMonth(Yy, Mm, K);
    MiniOrigin(K, X0, Y0);
    Fill(Hps, X0, Y0, X0 + MiniW, Y0 + 16, CLR_PALEGRAY);
    Bevel(Hps, X0, Y0, X0 + MiniW - 1, Y0 + 15, CLR_WHITE, CLR_DARKGRAY);
    DrawText(Hps, X0, Y0, X0 + MiniW, Y0 + 16, Cap(MonthN[Mm]) + ' ' + IStr(Yy), CLR_DARKBLUE, CLR_PALEGRAY,
             DT_CENTER Or DT_VCENTER);
    Fill(Hps, X0, Y0 + 16, X0 + MiniW, Y0 + MH, CLR_WHITE);
    Frame1(Hps, X0, Y0 + 16, X0 + MiniW - 1, Y0 + MH - 1, CLR_DARKGRAY);
    For C := 0 To 6 Do
    Begin
      If C = 0 Then Fg := CLR_DARKRED Else Fg := CLR_DARKGRAY;
      DrawText(Hps, X0 + 1 + C * MCW, Y0 + 17, X0 + 1 + (C + 1) * MCW, Y0 + 31, DayI[C], Fg, CLR_WHITE,
               DT_CENTER Or DT_VCENTER);
    End;
    GLine(Hps, X0 + 3, Y0 + 31, X0 + MiniW - 4, Y0 + 31, CLR_PALEGRAY);
    { separations gris clair entre les colonnes : les numeros de deux
      chiffres ne se touchent pas }
    For C := 1 To 6 Do
      GLine(Hps, X0 + C * MCW, Y0 + 33, X0 + C * MCW, Y0 + 32 + 6 * MRH - 2, CLR_PALEGRAY);
    For R := 0 To 5 Do
      For C := 0 To 6 Do
      Begin
        J := CellJ(Yy, Mm, R, C);
        If (J >= JMin) And (J <= JMax) And (MonthOf(J) = Mm) Then
        Begin
          X := X0 + 1 + C * MCW; Y := Y0 + 32 + R * MRH;
          P := PhaseOf(Cur, SemJ, J);
          PhaseColors(P, Bg, Fg);
          If (C = 0) And (Bg = CLR_WHITE) Then Fg := CLR_DARKRED;
          If Bg <> CLR_WHITE Then Fill(Hps, X, Y, X + MCW - 1, Y + MRH - 1, Bg);
          DrawText(Hps, X, Y, X + MCW - 1, Y + MRH - 2, IStr(DayOf(J)), Fg, Bg, DT_RIGHT Or DT_VCENTER);
          If P = pGrow Then GLine(Hps, X + 2, Y + MRH - 2, X + MCW - 3, Y + MRH - 2, CLR_GREEN);
          If J = TodayJ Then Frame1(Hps, X, Y, X + MCW - 2, Y + MRH - 2, CLR_BLUE);
        End;
      End;
  End;
End;

Function HitSeason(X, Y : LongInt) : LongInt;
Var K, X0, Y0, R, C, Yy, Mm, J : LongInt;
Begin
  HitSeason := -1;
  For K := 0 To 5 Do
  Begin
    MiniOrigin(K, X0, Y0);
    If (X >= X0 + 1) And (X < X0 + 1 + 7 * MCW) And (Y >= Y0 + 32) And (Y < Y0 + 32 + 6 * MRH) Then
    Begin
      Yy := ViewY; Mm := ViewM;
      AddMonth(Yy, Mm, K);
      C := (X - X0 - 1) Div MCW; R := (Y - Y0 - 32) Div MRH;
      J := CellJ(Yy, Mm, R, C);
      If MonthOf(J) = Mm Then HitSeason := J;
    End;
  End;
End;

{ --- legende, frise du cycle et ligne d'etat }

Procedure LegendItem(Hps : LongInt; Var X : LongInt; Bg : LongInt; S : String; Grow : Boolean);
Begin
  Fill(Hps, X, LgY + 3, X + 12, LgY + 15, CLR_WHITE);
  If Grow Then Fill(Hps, X + 1, LgY + 11, X + 11, LgY + 14, CLR_GREEN)
  Else Fill(Hps, X, LgY + 3, X + 12, LgY + 15, Bg);
  Frame1(Hps, X, LgY + 3, X + 11, LgY + 14, CLR_BLACK);
  DrawText(Hps, X + 16, LgY, X + 16 + Length(S) * 8, LgY + 18, S, CLR_BLACK, CLR_PALEGRAY, DT_LEFT Or DT_VCENTER);
  X := X + 16 + Length(S) * 8 + 14;
End;

Procedure PaintLegend(Hps : LongInt);
Var X : LongInt;
Begin
  X := GX;
  LegendItem(Hps, X, CLR_DARKGREEN, 'Semis', False);
  LegendItem(Hps, X, CLR_YELLOW, 'Germination', False);
  LegendItem(Hps, X, CLR_WHITE, 'Croissance', True);
  LegendItem(Hps, X, CLR_RED, 'R'#130'colte', False);
End;

Procedure PaintFrise(Hps : LongInt);
Var W, Xs, X1, X2, Xm, Mat : LongInt; S : String;
Begin
  Mat := Cult[Cur].Mat;
  Xs := GX + 2; W := 7 * GCW - 4;
  Fill(Hps, GX, FrY1, GX + 7 * GCW, FrY2 + 1, CLR_WHITE);
  { croissance, puis germination, semis et maturite par-dessus }
  Fill(Hps, Xs, FrY1 + 4, Xs + W, FrY2 - 3, CLR_GREEN);
  X1 := Xs + (W * Cult[Cur].GMin) Div Mat;
  X2 := Xs + (W * (Cult[Cur].GMax + 1)) Div Mat;
  Fill(Hps, X1, FrY1 + 2, MaxI(X2, X1 + 2), FrY2 - 1, CLR_YELLOW);
  Fill(Hps, Xs, FrY1 + 2, Xs + 4, FrY2 - 1, CLR_DARKGREEN);
  Fill(Hps, Xs + W - 4, FrY1 + 2, Xs + W, FrY2 - 1, CLR_RED);
  { jours d'aujourd'hui s'il tombe dans le cycle }
  If (TodayJ >= SemJ) And (TodayJ <= SemJ + Mat) Then
  Begin
    Xm := Xs + (W * (TodayJ - SemJ)) Div Mat;
    GLine(Hps, Xm, FrY1, Xm, FrY2, CLR_BLUE);
  End;
  Sunken(Hps, GX, FrY1 - 2, GX + 7 * GCW - 1, FrY2 + 2);
  S := 'Semis ' + TinyDate(SemJ);
  DrawText(Hps, GX, FrY2 + 4, GX + 180, FrY2 + 20, S, CLR_DARKGREEN, CLR_PALEGRAY, DT_LEFT);
  S := IStr(Mat) + ' jours';
  DrawText(Hps, GX + 140, FrY2 + 4, GX + 7 * GCW - 140, FrY2 + 20, S, CLR_BLACK, CLR_PALEGRAY, DT_CENTER);
  S := 'R'#130'colte ' + TinyDate(SemJ + Mat);
  DrawText(Hps, GX + 7 * GCW - 180, FrY2 + 4, GX + 7 * GCW, FrY2 + 20, S, CLR_RED, CLR_PALEGRAY, DT_RIGHT);
End;

Procedure PaintStatus(Hps : LongInt);
Var S : String;
Begin
  Fill(Hps, 2, SY1, CliW - 2, SY2 + 1, CLR_PALEGRAY);
  Sunken(Hps, 4, SY1, CliW - 5, SY2);
  S := 'Semis ' + ShortDate(SemJ) + '  Germination ' + Copy(ShortDate(SemJ + Cult[Cur].GMin), 1, 5);
  If Cult[Cur].GMax <> Cult[Cur].GMin Then S := S + '-' + Copy(ShortDate(SemJ + Cult[Cur].GMax), 1, 5);
  S := S + '  R'#130'colte (maturit'#130') ' + ShortDate(SemJ + Cult[Cur].Mat);
  DrawText(Hps, 10, SY1 + 3, CliW - 10, SY2 - 2, S, CLR_BLACK, CLR_PALEGRAY, DT_LEFT Or DT_VCENTER);
End;

Procedure Paint(H : LongInt);
Var Hps : LongInt;
Begin
  Hps := WinBeginPaint(H, 0, 0);
  { fond gris, sans passer sur la liste des cultures }
  Fill(Hps, 0, 0, CliW, LsY, CLR_PALEGRAY);
  Fill(Hps, 0, LsY, LX1, LsY + LsH, CLR_PALEGRAY);
  Fill(Hps, LX2, LsY, CliW, LsY + LsH, CLR_PALEGRAY);
  Fill(Hps, 0, LsY + LsH, CliW, CliH, CLR_PALEGRAY);
  PaintNav(Hps);
  PaintLeft(Hps);
  If View = vSeason Then PaintSeason(Hps) Else PaintMonth(Hps);
  PaintLegend(Hps);
  PaintFrise(Hps);
  PaintStatus(Hps);
  Dummy := WinEndPaint(Hps);
End;

{ redessin de la barre des boutons seulement }
Procedure RedrawNav;
Var Rc : Array[0..3] Of LongInt;
Begin
  If Client = 0 Then Exit;
  Rc[0] := 0; Rc[1] := CliH - NavH; Rc[2] := CliW; Rc[3] := CliH;
  Dummy := WinInvalidateRect(Client, LongInt(@Rc), 0);
End;

{ ------------------------------------------------------------- menus }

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

Procedure MSep;
Begin
  MItem(MIS_SEPARATOR, 0, 0, '');
End;

Function Chk(B : Boolean) : LongInt;
Begin
  If B Then Chk := MIA_CHECKED Else Chk := 0;
End;

{ barre de menus : Fichier, Culture, Affichage, Aide }
Procedure BuildMenu;
Var H0, H1 : LongInt;
Begin
  MenuLen := 0;
  H0 := MenuOpen;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, cmFile, '~Fichier');
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, cmExport, '~Exporter en texte...'#9'Ctrl+E');
  MSep;
  MItem(MIS_TEXT, 0, cmQuit, '~Quitter'#9'F3');
  MenuClose(H1, 3);
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, cmCult, '~Culture');
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, cmPrevC, 'Culture ~pr'#130'c'#130'dente'#9'Ctrl+Haut');
  MItem(MIS_TEXT, 0, cmNextC, 'Culture ~suivante'#9'Ctrl+Bas');
  MItem(MIS_TEXT, 0, cmList, '~Liste des cultures'#9'Ctrl+L');
  MSep;
  MItem(MIS_TEXT, 0, cmDate, '~Date de semis...'#9'Ctrl+D');
  MItem(MIS_TEXT, 0, cmToday, 'Semer ~aujourd''hui'#9'T');
  MSep;
  MItem(MIS_TEXT, 0, cmEarly, 'Semis un ~jour plus t'#147't'#9'Gauche');
  MItem(MIS_TEXT, 0, cmLate, 'Semis un jour plus ~tard'#9'Droite');
  MItem(MIS_TEXT, 0, cmEarlyW, 'Semis une se~maine plus t'#147't'#9'Haut');
  MItem(MIS_TEXT, 0, cmLateW, 'Semis une semaine plus ta~rd'#9'Bas');
  MenuClose(H1, 11);
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, cmView, '~Affichage');
  H1 := MenuOpen;
  MItem(MIS_TEXT, Chk(View = vMonth), cmMonth, '~Mois'#9'M');
  MItem(MIS_TEXT, Chk(View = vSeason), cmSeason, '~Saison (six mois)'#9'S');
  MSep;
  MItem(MIS_TEXT, 0, cmPrevM, 'Mois ~pr'#130'c'#130'dent'#9'Pg.Pr'#130'c');
  MItem(MIS_TEXT, 0, cmNextM, 'Mois s~uivant'#9'Pg.Suiv');
  MSep;
  MItem(MIS_TEXT, 0, cmGoSem, 'Aller au s~emis'#9'Origine');
  MItem(MIS_TEXT, 0, cmGoMat, 'Aller '#133' la ~maturit'#130#9'Fin');
  MenuClose(H1, 8);
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, cmHelpM, 'A~ide');
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, cmHelp, '~Index de l''aide'#9'F1');
  MItem(MIS_TEXT, 0, cmKeys, '~Clavier et souris');
  MItem(MIS_TEXT, 0, cmCmdLine, '~Ligne de commande');
  MSep;
  MItem(MIS_TEXT, 0, cmAbout, '~A propos du Calendrier agricole...');
  MenuClose(H1, 5);
  MenuClose(H0, 4);
  MenuHw := WinCreateMenu(Frame, LongInt(@MenuT));
End;

Procedure SetChk(Id : LongInt; On : Boolean);
Begin
  If MenuHw = 0 Then Exit;
  If On Then Dummy := WinSendMsg(MenuHw, MM_SETITEMATTR, Id Or $10000, MIA_CHECKED Or (MIA_CHECKED Shl 16))
  Else Dummy := WinSendMsg(MenuHw, MM_SETITEMATTR, Id Or $10000, MIA_CHECKED);
End;

Procedure SetMarks;
Begin
  SetChk(cmMonth, View = vMonth); SetChk(cmSeason, View = vSeason);
End;

Procedure MsgBox(Title, Text : String; Warn : Boolean);
Var Fl : LongInt;
Begin
  If Warn Then Fl := MB_OK Or MB_WARNING Or MB_MOVEABLE Else Fl := MB_OK Or MB_INFORMATION Or MB_MOVEABLE;
  Dummy := WinMessageBox(HWND_DESKTOP, Frame, Z(Text), Z2(Title), 0, Fl);
End;

{ --------------------------------------------- configuration (OS2.INI) }

Function CfgInt(K : String; Df, Lo, Hi : LongInt) : LongInt;
Var B : Array[0..63] Of Byte; V : LongInt; Ok : Boolean;
Begin
  B[0] := 0;
  Dummy := PrfQueryProfileString(-1, Z(IniApp), Z2(K), 0, LongInt(@B), 60);
  V := UVal(GetZ(LongInt(@B)), Ok);
  If (Not Ok) Or (V < Lo) Or (V > Hi) Then V := Df;
  CfgInt := V;
End;

Procedure CfgPut(K, V : String);
Begin
  Dummy := PrfWriteProfileString(-1, Z(IniApp), Z2(K), Z3(V));
End;

Procedure SaveCfg;
Begin
  CfgPut('Culture', IStr(Cur));
  CfgPut('View', IStr(View));
End;

{ ------------------------------------------------- boites de dialogue }

{ Boites a l'OS/2 (comme celles du Calendrier) : cadre a bordure de
  dialogue, zone cliente grise, controles de PM ; la fenetre principale
  est desactivee tant qu'une boite est ouverte. Genre (DlgKind) : 1 date
  de semis, 2 exporter en texte, 3 A propos. }

Var
  DlgFr, DlgCl, DlgEnd, DlgKind, DlgW, DlgH, DlgJ : LongInt;
  DlgReg, DlgFill : Boolean;
  RsX, RsY, RsW, RsH, RsN : LongInt;
  RsTx : Array[0..7] Of String[64];
  RsC : Array[0..7] Of LongInt;
  DtN : LongInt;
  DtX, DtY, DtC : Array[0..11] Of LongInt;
  DtS : Array[0..11] Of String[64];
  EdD, EdM, EdY, EdF : LongInt;

Procedure DlgCmd(Id : LongInt); Forward;
Procedure DlgCtl(Id, Code : LongInt); Forward;

{ icone du Calendrier agricole (32 x 32, coin haut gauche X, Y) : page
  de calendrier aux anneaux, pousse verte dans la terre }
Procedure DlgIcon(Ps, X, Y : LongInt);
Var Rc : Array[0..3] Of LongInt; P : Array[0..1] Of LongInt; K : LongInt;

  Procedure Bar(X1, Y1, X2, Y2, C : LongInt);
  Begin
    Rc[0] := X + X1; Rc[1] := DlgH - 1 - (Y + Y2); Rc[2] := X + X2 + 1; Rc[3] := DlgH - (Y + Y1);
    Dummy := WinFillRect(Ps, LongInt(@Rc), C);
  End;

  Procedure Ln(X1, Y1, X2, Y2, C : LongInt);
  Begin
    Dummy := GpiSetColor(Ps, C);
    P[0] := X + X1; P[1] := DlgH - 1 - (Y + Y1);
    Dummy := GpiMove(Ps, LongInt(@P));
    P[0] := X + X2; P[1] := DlgH - 1 - (Y + Y2);
    Dummy := GpiLine(Ps, LongInt(@P));
  End;

Begin
  Bar(2, 4, 25, 27, CLR_BLACK);
  Bar(3, 5, 24, 26, CLR_WHITE);
  Bar(3, 5, 24, 9, CLR_RED);
  Ln(8, 1, 8, 7, CLR_DARKGRAY); Ln(19, 1, 19, 7, CLR_DARKGRAY);
  For K := 0 To 2 Do Ln(5, 13 + K * 4, 22, 13 + K * 4, CLR_PALEGRAY);
  For K := 0 To 3 Do Ln(7 + K * 4, 11, 7 + K * 4, 24, CLR_PALEGRAY);
  Bar(12, 27, 31, 30, CLR_BROWN);
  Ln(22, 15, 22, 27, CLR_DARKGREEN); Ln(23, 15, 23, 27, CLR_DARKGREEN);
  Bar(16, 16, 21, 19, CLR_GREEN); Bar(18, 15, 20, 20, CLR_GREEN);
  Bar(24, 12, 29, 15, CLR_GREEN); Bar(25, 11, 27, 16, CLR_GREEN);
End;

Procedure DlgPaint(Ps : LongInt);
Var K : LongInt; Rc : Array[0..3] Of LongInt;

  Procedure Bar(X1, Y1, X2, Y2, C : LongInt);
  Begin
    If (X2 < X1) Or (Y2 < Y1) Then Exit;
    Rc[0] := X1; Rc[1] := DlgH - 1 - Y2; Rc[2] := X2 + 1; Rc[3] := DlgH - Y1;
    Dummy := WinFillRect(Ps, LongInt(@Rc), C);
  End;

  Procedure Txt(X, Y : LongInt; S : String; Fg, Bg : LongInt);
  Begin
    If S = '' Then Exit;
    PutZ(LongInt(@TxtBuf), S);
    Rc[0] := X; Rc[1] := DlgH - Y - 16; Rc[2] := X + Length(S) * 8; Rc[3] := DlgH - Y;
    Dummy := WinDrawText(Ps, Length(S), LongInt(@TxtBuf), LongInt(@Rc), Fg, Bg, 0);
  End;

Begin
  For K := 0 To DtN - 1 Do Txt(DtX[K], DtY[K], DtS[K], DtC[K], CLR_PALEGRAY);
  If DlgKind = 3 Then DlgIcon(Ps, 16, 16);
  If RsH > 0 Then
  Begin
    Bar(RsX, RsY, RsX + RsW - 1, RsY, CLR_DARKGRAY); Bar(RsX, RsY, RsX, RsY + RsH - 1, CLR_DARKGRAY);
    Bar(RsX, RsY + RsH - 1, RsX + RsW - 1, RsY + RsH - 1, CLR_WHITE);
    Bar(RsX + RsW - 1, RsY, RsX + RsW - 1, RsY + RsH - 1, CLR_WHITE);
    Bar(RsX + 1, RsY + 1, RsX + RsW - 2, RsY + 1, CLR_BLACK); Bar(RsX + 1, RsY + 1, RsX + 1, RsY + RsH - 2, CLR_BLACK);
    Bar(RsX + 2, RsY + 2, RsX + RsW - 3, RsY + RsH - 3, CLR_WHITE);
    For K := 0 To RsN - 1 Do
      If RsY + 4 + (K + 1) * 16 <= RsY + RsH - 2 Then
        Txt(RsX + 6, RsY + 4 + K * 16, Copy(RsTx[K], 1, (RsW - 12) Div 8), RsC[K], CLR_WHITE);
  End;
End;

Function DlgProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Ps, Fl, Vk : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  DlgProc := 0;
  Case Msg Of
    WM_PAINT :
      Begin
        Ps := WinBeginPaint(H, 0, 0);
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        Dummy := WinFillRect(Ps, LongInt(@Rc), CLR_PALEGRAY);
        DlgPaint(Ps);
        Dummy := WinEndPaint(Ps);
      End;
    WM_COMMAND : DlgCmd(Lo16(Mp1));
    WM_CONTROL : If Not DlgFill Then DlgCtl(Lo16(Mp1), Hi16(Mp1));
    WM_CHAR :
      Begin
        Fl := Lo16(Mp1); Vk := Hi16(Mp2);
        DlgProc := 1;
        If ((Fl And KC_KEYUP) = 0) And ((Fl And KC_VIRTUALKEY) <> 0) And ((Vk = VK_ENTER) Or (Vk = VK_NEWLINE)) Then
          DlgCmd(ID_OK)
        Else If ((Fl And KC_KEYUP) = 0) And ((Fl And KC_VIRTUALKEY) <> 0) And (Vk = VK_ESC) Then
          DlgEnd := ID_CANCEL
        Else DlgProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
      End;
    WM_CLOSE : DlgEnd := ID_CANCEL;
  Else
    DlgProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

Function DlgOpen(Title : String; W, H : LongInt) : Boolean;
Var Fl, X, Y : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  If Not DlgReg Then
  Begin
    Dummy := WinRegisterClass(Hab, Z('OS2CalAgricDlg'), LongInt(@DlgProc), 0, 0);
    DlgReg := True;
  End;
  DlgW := W; DlgH := H;
  RsN := 0; RsH := 0; DtN := 0; DlgJ := -1;
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_DLGBORDER;
  DlgCl := 0;
  DlgFill := True;
  DlgFr := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('OS2CalAgricDlg'), Z2(Title), 0, 0, 0,
                              LongInt(@DlgCl));
  DlgOpen := DlgFr <> 0;
  If DlgFr = 0 Then Exit;
  Rc[0] := 0; Rc[1] := 0; Rc[2] := W; Rc[3] := H;
  Dummy := WinCalcFrameRect(DlgFr, LongInt(@Rc), 0);
  W := Rc[2] - Rc[0]; H := Rc[3] - Rc[1];
  X := MaxI(0, (WinQuerySysValue(HWND_DESKTOP, SV_CXSCREEN) - W) Div 2);
  Y := MaxI(0, (WinQuerySysValue(HWND_DESKTOP, SV_CYSCREEN) - H) Div 2);
  Dummy := WinSetWindowPos(DlgFr, HWND_TOP, X, Y, W, H, SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE);
End;

Procedure GrayBack(H : LongInt);
Var C : LongInt;
Begin
  C := CLR_PALEGRAY;
  Dummy := WinSetPresParam(H, 4, 4, LongInt(@C));
End;

Function DCtl(Cls, Txt : LongInt; Style, X, Y, W, H, Id : LongInt) : LongInt;
Var R : LongInt;
Begin
  R := WinCreateWindow(DlgCl, Cls, Txt, WS_VISIBLE Or Style, X, DlgH - Y - H, W, H, DlgCl, HWND_TOP, Id, 0, 0);
  If (Cls = WC_BUTTON) Or (Cls = WC_STATIC) Then GrayBack(R);
  DCtl := R;
End;

Procedure DLabel(S : String; X, Y, W : LongInt);
Begin
  Dummy := DCtl(WC_STATIC, Z(S), SS_TEXT Or DT_VCENTER, X, Y, W, 20, 0);
End;

Function DEdit(X, Y, W, Id, Lim : LongInt) : LongInt;
Var R : LongInt;
Begin
  R := DCtl(WC_ENTRYFIELD, Z(''), WS_TABSTOP Or ES_AUTOSCROLL Or ES_MARGIN, X, Y, W, 20, Id);
  Dummy := WinSendMsg(R, EM_SETTEXTLIMIT, Lim, 0);
  DEdit := R;
End;

Function DBtn(T : String; Style, X, Y, W, Id : LongInt) : LongInt;
Begin
  DBtn := DCtl(WC_BUTTON, Z(T), WS_TABSTOP Or Style, X, Y, W, 26, Id);
End;

{ texte fixe dessine dans la boite }
Procedure DText(X, Y : LongInt; S : String; C : LongInt);
Begin
  If DtN >= 12 Then Exit;
  DtX[DtN] := X; DtY[DtN] := Y; DtS[DtN] := S; DtC[DtN] := C;
  Inc(DtN);
End;

Procedure SetText(H : LongInt; S : String);
Begin
  Dummy := WinSetWindowText(H, Z(S));
End;

Function CtlText(H : LongInt) : String;
Var N : LongInt; B : Array[0..299] Of Byte; S : String;
Begin
  FillChar(B, SizeOf(B), 0);
  N := WinQueryWindowText(H, 256, LongInt(@B));
  S := '';
  While (Length(S) < N) And (Length(S) < 255) And (B[Length(S)] <> 0) Do S := S + Chr(B[Length(S)]);
  CtlText := S;
End;

Procedure RsAdd(S : String; C : LongInt);
Begin
  If RsN >= 8 Then Exit;
  RsTx[RsN] := S; RsC[RsN] := C;
  Inc(RsN);
End;

Procedure DlgRefresh;
Begin
  If DlgCl <> 0 Then Dummy := WinInvalidateRect(DlgCl, 0, 0);
End;

Function DlgRun(Foc : LongInt) : LongInt;
Var Qm : Array[0..7] Of LongInt;
Begin
  DlgFill := False;
  Dummy := WinEnableWindow(Frame, 0);
  Dummy := WinSetActiveWindow(HWND_DESKTOP, DlgFr);
  If Foc <> 0 Then
  Begin
    Dummy := WinSetFocus(HWND_DESKTOP, Foc);
    Dummy := WinSendMsg(Foc, EM_SETSEL, $7FFF0000, 0);
  End;
  DlgEnd := 0;
  While DlgEnd = 0 Do
    If WinGetMsg(Hab, LongInt(@Qm), 0, 0, 0) = 0 Then
    Begin
      DlgEnd := ID_CANCEL;
      Dummy := WinPostMsg(0, WM_QUIT, 0, 0);
    End
    Else Dummy := WinDispatchMsg(Hab, LongInt(@Qm));
  DlgRun := DlgEnd;
End;

Procedure DlgClose;
Begin
  { la fenetre principale est reactivee avant la destruction de la boite
    (sinon PM la rend active sans redessiner son titre) }
  Dummy := WinEnableWindow(Frame, 1);
  Dummy := WinSetActiveWindow(HWND_DESKTOP, Frame);
  If DlgFr <> 0 Then Dummy := WinDestroyWindow(DlgFr);
  DlgFr := 0; DlgCl := 0; DlgKind := 0;
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
  Dummy := WinInvalidateRect(Frame, 0, 0);
End;

{ --- 1. date de semis }

Procedure D1Update;
Var D, M, Y : LongInt; OkD, OkM, OkY : Boolean;
Begin
  RsN := 0;
  DlgJ := -1;
  D := UVal(CtlText(EdD), OkD);
  M := UVal(CtlText(EdM), OkM);
  Y := UVal(CtlText(EdY), OkY);
  If Not OkY Or (Y < 1) Or (Y > 9998) Then RsAdd('Ann'#130'e invalide (de 1 '#133' 9998).', CLR_RED)
  Else If Not OkM Or (M < 1) Or (M > 12) Then RsAdd('Mois invalide (de 1 '#133' 12).', CLR_RED)
  Else If Not OkD Or (D < 1) Or (D > MonthDays(Y, M)) Then
    RsAdd('Jour invalide : ' + MonthN[M] + ' ' + IStr(Y) + ' a ' + IStr(MonthDays(Y, M)) + ' jours.', CLR_RED)
  Else
  Begin
    DlgJ := ToJdn(Y, M, D);
    RsAdd('Semis de ' + Cult[Cur].Nm + ' le ' + LongDate(DlgJ), CLR_DARKGREEN);
    RsAdd('Germination ' + SpanText(DlgJ + Cult[Cur].GMin, DlgJ + Cult[Cur].GMax), CLR_BLACK);
    RsAdd('R'#130'colte (maturit'#130') le ' + LongDate(DlgJ + Cult[Cur].Mat), CLR_RED);
  End;
  DlgRefresh;
End;

Procedure PutDate(J : LongInt);
Var Y, M, D : LongInt;
Begin
  FromJdn(J, Y, M, D);
  SetText(EdD, IStr(D)); SetText(EdM, IStr(M)); SetText(EdY, IStr(Y));
End;

Procedure GoSemis; Forward;

Procedure DateDialog;
Var W, H : LongInt;
Begin
  W := 448; H := 196;
  DlgKind := 1;
  If Not DlgOpen('Date de semis - ' + Cult[Cur].Nm, W, H) Then Exit;
  DLabel('Jour', 12, 10, 48);
  DLabel('Mois', 68, 10, 48);
  DLabel('Ann'#130'e', 124, 10, 64);
  EdD := DEdit(12, 32, 48, 10, 2);
  EdM := DEdit(68, 32, 48, 11, 2);
  EdY := DEdit(124, 32, 64, 12, 4);
  DText(204, 34, '(mois : 1 '#133' 12)', CLR_DARKGRAY);
  RsX := 12; RsY := 64; RsW := W - 24; RsH := 62;
  Dummy := DBtn('OK', BS_PUSHBUTTON Or BS_DEFAULT, 12, H - 38, 96, ID_OK);
  Dummy := DBtn('Au~jourd''hui', BS_PUSHBUTTON, 116, H - 38, 112, 30);
  Dummy := DBtn('Annuler', BS_PUSHBUTTON, W - 108, H - 38, 96, ID_CANCEL);
  PutDate(SemJ);
  D1Update;
  If DlgRun(EdD) = ID_OK Then
    If DlgJ >= 0 Then
    Begin
      SemJ := DlgJ;
      GoSemis;
    End;
  DlgClose;
  Redraw;
End;

{ --- 2. exporter en texte }

Function WriteFile(Name : String) : Boolean;
Var H, Act, K : LongInt;
Begin
  WriteFile := False;
  H := 0; Act := 0;
  If DosOpen(Z(Name), LongInt(@H), LongInt(@Act), IoLen, 0, $12, $41, 0) <> 0 Then Exit;
  K := 0;
  If DosWrite(H, LongInt(@IoBuf), IoLen, LongInt(@K)) = 0 Then WriteFile := K = IoLen;
  Dummy := DosClose(H);
End;

Procedure ExportDialog;
Var W, H : LongInt; S : String;
Begin
  W := 456; H := 176;
  DlgKind := 2;
  If Not DlgOpen('Exporter en texte', W, H) Then Exit;
  DText(12, 10, 'Calendrier de ' + Cult[Cur].Nm + ' (semis le ' + ShortDate(SemJ) + ') :', CLR_BLACK);
  DText(12, 28, 'fiche et mois du semis '#133' la maturit'#130', comme la', CLR_DARKGRAY);
  DText(12, 44, 'commande CALAGRIC (fichier texte, page de codes 850).', CLR_DARKGRAY);
  DLabel('Fichier :', 12, 72, 80);
  EdF := DEdit(96, 72, W - 108, 10, 120);
  SetText(EdF, ExportName);
  Dummy := DBtn('~Exporter', BS_PUSHBUTTON Or BS_DEFAULT, 12, H - 38, 104, ID_OK);
  Dummy := DBtn('Annuler', BS_PUSHBUTTON, W - 108, H - 38, 96, ID_CANCEL);
  If DlgRun(EdF) = ID_OK Then
  Begin
    S := UpStr(Trim(CtlText(EdF)));
    DlgClose;
    If S = '' Then Exit;
    ExportName := S;
    ToFile := True; IoLen := 0;
    TextCalendar(Cur, SemJ);
    ToFile := False;
    If WriteFile(S) Then
      MsgBox('Exporter en texte', 'Le calendrier de ' + Cult[Cur].Nm + ' a '#130't'#130' '#130'crit dans ' + S + ' (' +
             IStr(IoLen) + ' octets).', False)
    Else MsgBox('Exporter en texte', 'Impossible d'''#130'crire le fichier ' + S + '.', True);
  End
  Else DlgClose;
End;

{ --- 3. A propos }

Procedure AboutDialog;
Var W, H : LongInt;
Begin
  W := 400; H := 210;
  DlgKind := 3;
  If Not DlgOpen('A propos du Calendrier agricole', W, H) Then Exit;
  DText(64, 16, 'Calendrier agricole', CLR_DARKBLUE);
  DText(64, 34, 'OS2-Zero (Presentation Manager)', CLR_BLACK);
  DText(64, 62, 'Semis, germination et maturit'#130' de', CLR_BLACK);
  DText(64, 78, IStr(NCult) + ' cultures potag'#138'res, fiche de chaque', CLR_BLACK);
  DText(64, 94, 'culture et commande CALAGRIC.', CLR_BLACK);
  DText(64, 120, 'D''apr'#138's CALAGRIC.PAS (AlimBase).', CLR_DARKGRAY);
  DText(64, 136, 'Copyright Gladir.com 2026', CLR_DARKGRAY);
  Dummy := DBtn('OK', BS_PUSHBUTTON Or BS_DEFAULT, (W - 96) Div 2, H - 38, 96, ID_OK);
  Dummy := DlgRun(0);
  DlgClose;
End;

Procedure DlgCmd(Id : LongInt);
Begin
  If Id = ID_CANCEL Then
  Begin
    DlgEnd := ID_CANCEL;
    Exit;
  End;
  Case DlgKind Of
    1 :
      If Id = 30 Then
      Begin
        PutDate(TodayJ);
        D1Update;
      End
      Else If Id = ID_OK Then
      Begin
        If DlgJ >= 0 Then DlgEnd := ID_OK Else Beep;
      End;
    2, 3 : If Id = ID_OK Then DlgEnd := ID_OK;
  End;
End;

Procedure DlgCtl(Id, Code : LongInt);
Begin
  If (DlgKind = 1) And (Code = EN_CHANGE) Then D1Update;
End;

{ ------------------------------------------------------------- aide }

Procedure HReset;
Begin
  HelpLen := 0; HelpBuf[0] := 0;
End;

Procedure HAdd(S : String);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do
    If HelpLen < 2040 Then
    Begin
      HelpBuf[HelpLen] := Ord(S[K]);
      Inc(HelpLen);
    End;
  HelpBuf[HelpLen] := 0;
End;

Procedure HShow(Title : String);
Begin
  Dummy := WinMessageBox(HWND_DESKTOP, Frame, LongInt(@HelpBuf), Z2(Title), 0, MB_OK Or MB_INFORMATION Or MB_MOVEABLE);
End;

Procedure ShowHelp;
Begin
  HReset;
  HAdd('Le Calendrier agricole donne, pour une culture potag'#138're et une date de semis, les jours de ');
  HAdd('germination et le jour de la maturit'#130' (r'#130'colte).'#10#10);
  HAdd('Choisissez la culture dans la liste de gauche : sa fiche (hauteur, espacement des graines et des ');
  HAdd('rangs, profondeur du semis, sol, ensoleillement) s''affiche dessous. Cliquez sur un jour du ');
  HAdd('calendrier pour y placer le semis, ou Culture -> Date de semis.'#10#10);
  HAdd('Couleurs : semis en vert fonc'#130', germination en jaune, croissance soulign'#130'e de vert, ');
  HAdd('maturit'#130' en rouge, aujourd''hui encadr'#130' de bleu. La frise montre le cycle entier.'#10#10);
  HAdd('Affichage : Mois (un mois en grand) ou Saison (six mois). Fichier -> Exporter en texte '#130'crit ');
  HAdd('le calendrier comme la commande CALAGRIC.');
  HShow('Aide du Calendrier agricole');
End;

Procedure ShowKeys;
Begin
  HReset;
  HAdd('Gauche, Droite : semis un jour plus t'#147't ou plus tard.'#10);
  HAdd('Haut, Bas : semis une semaine plus t'#147't ou plus tard.'#10);
  HAdd('Ctrl+Haut, Ctrl+Bas : culture pr'#130'c'#130'dente ou suivante.'#10);
  HAdd('Pg.Pr'#130'c, Pg.Suiv : mois pr'#130'c'#130'dent ou suivant.'#10);
  HAdd('Origine : mois du semis.   Fin : mois de la maturit'#130'.'#10);
  HAdd('T : semer aujourd''hui.   M, S : vues Mois et Saison.'#10);
  HAdd('Ctrl+D : date de semis.   Ctrl+L : liste des cultures.'#10);
  HAdd('Ctrl+E : exporter en texte.   F1 : aide.   F3 : quitter.'#10#10);
  HAdd('Souris : clic sur un jour pour y placer le semis ; boutons Mois et Saison, Semis... (date), ');
  HAdd('< et > (mois pr'#130'c'#130'dent ou suivant).');
  HShow('Clavier et souris');
End;

Procedure ShowCmdLine;
Begin
  HReset;
  HAdd('CALAGRIC legume [jour] [mois] [annee]'#10);
  HAdd('CALAGRIC /LISTE   CALAGRIC /?'#10);
  HAdd('CALAGRIC [/PM [legume [jour] [mois] [annee]]]'#10#10);
  HAdd('Dans une invite de commandes, CALAGRIC suivi d''un l'#130'gume '#130'crit la fiche de la culture ');
  HAdd('et le calendrier de chaque mois, du semis '#133' la maturit'#130' (Semer, Germin., Maturit'#130'). ');
  HAdd('Le jour, le mois et l''ann'#130'e absents sont ceux d''aujourd''hui. Exemple : CALAGRIC Carottes ');
  HAdd('5 4 2027.'#10#10);
  HAdd('/LISTE : tableau des cultures. /PM : ouvre cette fen'#136'tre sur le l'#130'gume et la date ');
  HAdd('donn'#130's. Sans param'#138'tre, la fen'#136'tre s''ouvre.');
  HShow('Ligne de commande');
End;

{ ------------------------------------------------- commandes principales }

Procedure UpdateTitle;
Begin
  If Frame <> 0 Then Dummy := WinSetWindowText(Frame, Z('Calendrier agricole - ' + Cult[Cur].Nm));
End;

{ la ligne de la liste rendue visible (8 lignes de 16 points) }
Procedure ListShow;
Var Top : LongInt;
Begin
  If ListHw = 0 Then Exit;
  Top := MaxI(0, MinI(Cur - 3, NCult - (LsH - 4) Div 16));
  ListFill := True;
  Dummy := WinSendMsg(ListHw, LM_SETTOPINDEX, Top, 0);
  Dummy := WinSendMsg(ListHw, LM_SELECTITEM, Cur, 1);
  ListFill := False;
End;

Procedure SetCulture(C : LongInt);
Begin
  If (C < 0) Or (C >= NCult) Then
  Begin
    Beep;
    Exit;
  End;
  Cur := C;
  SaveCfg;
  UpdateTitle;
  Redraw;
End;

{ le mois affiche contient le semis (vue Mois) ou la saison commence au
  mois du semis }
Procedure GoSemis;
Begin
  ViewY := YearOf(SemJ); ViewM := MonthOf(SemJ);
End;

Procedure SetSemis(J : LongInt);
Var Y, M, E : LongInt;
Begin
  If (J < JMin) Or (J + 200 > JMax) Then
  Begin
    Beep;
    Exit;
  End;
  SemJ := J;
  { le semis reste visible : sinon la vue se deplace }
  Y := YearOf(J); M := MonthOf(J);
  If View = vSeason Then E := 5 Else E := 0;
  If (Y * 12 + M < ViewY * 12 + ViewM) Or (Y * 12 + M > ViewY * 12 + ViewM + E) Then GoSemis;
  Redraw;
End;

Procedure SetView(V : LongInt);
Begin
  View := V;
  SetMarks;
  SaveCfg;
  Redraw;
End;

Procedure StepMonth(N : LongInt);
Begin
  AddMonth(ViewY, ViewM, N);
  Redraw;
End;

Procedure Command(Id : LongInt);
Var J : LongInt;
Begin
  Case Id Of
    cmExport : ExportDialog;
    cmQuit : Dummy := WinPostMsg(Client, WM_CLOSE, 0, 0);
    cmPrevC :
      Begin
        SetCulture(Cur - 1);
        ListShow;
      End;
    cmNextC :
      Begin
        SetCulture(Cur + 1);
        ListShow;
      End;
    cmList : If ListHw <> 0 Then Dummy := WinSetFocus(HWND_DESKTOP, ListHw);
    cmDate : DateDialog;
    cmToday : SetSemis(TodayJ);
    cmEarly : SetSemis(SemJ - 1);
    cmLate : SetSemis(SemJ + 1);
    cmEarlyW : SetSemis(SemJ - 7);
    cmLateW : SetSemis(SemJ + 7);
    cmMonth : SetView(vMonth);
    cmSeason : SetView(vSeason);
    cmPrevM : StepMonth(-1);
    cmNextM : StepMonth(1);
    cmGoSem :
      Begin
        GoSemis;
        Redraw;
      End;
    cmGoMat :
      Begin
        J := SemJ + Cult[Cur].Mat;
        ViewY := YearOf(J); ViewM := MonthOf(J);
        If View = vSeason Then AddMonth(ViewY, ViewM, -5);
        If (View = vSeason) And (ViewY * 12 + ViewM < YearOf(SemJ) * 12 + MonthOf(SemJ)) Then GoSemis;
        Redraw;
      End;
    cmHelp : ShowHelp;
    cmKeys : ShowKeys;
    cmCmdLine : ShowCmdLine;
    cmAbout : AboutDialog;
  End;
End;

Function HitDay(X, Y : LongInt) : LongInt;
Begin
  If View = vSeason Then HitDay := HitSeason(X, Y) Else HitDay := HitMonth(X, Y);
End;

Function DoChar(Mp1, Mp2 : LongInt) : Boolean;
Var Fl, Vk, Ch : LongInt; R : Boolean;
Begin
  DoChar := False;
  Fl := Lo16(Mp1); Ch := Lo16(Mp2); Vk := Hi16(Mp2);
  If (Fl And KC_KEYUP) <> 0 Then Exit;
  If (Fl And KC_VIRTUALKEY) <> 0 Then
  Begin
    R := True;
    Case Vk Of
      VK_LEFT : Command(cmEarly);
      VK_RIGHT : Command(cmLate);
      VK_UP : If (Fl And KC_CTRL) <> 0 Then Command(cmPrevC) Else Command(cmEarlyW);
      VK_DOWN : If (Fl And KC_CTRL) <> 0 Then Command(cmNextC) Else Command(cmLateW);
      VK_PAGEUP : Command(cmPrevM);
      VK_PAGEDOWN : Command(cmNextM);
      VK_HOME : Command(cmGoSem);
      VK_END : Command(cmGoMat);
      VK_F1 : Command(cmHelp);
      VK_F3 : Command(cmQuit);
      VK_ESC : ;
    Else
      R := False;
    End;
    If R Then
    Begin
      DoChar := True;
      Exit;
    End;
  End;
  If (Fl And KC_ALT) <> 0 Then Exit;
  R := True;
  If (Fl And KC_CTRL) <> 0 Then
  Begin
    If (Ch >= 97) And (Ch <= 122) Then Ch := Ch - 96
    Else If (Ch >= 65) And (Ch <= 90) Then Ch := Ch - 64;
    Case Ch Of
      4 : Command(cmDate);
      5 : Command(cmExport);
      12 : Command(cmList);
    Else
      R := False;
    End;
    DoChar := R;
    Exit;
  End;
  If (Fl And KC_CHAR) = 0 Then Exit;
  Case Ch Of
    77, 109 : Command(cmMonth);
    83, 115 : Command(cmSeason);
    84, 116 : Command(cmToday);
    43 : Command(cmNextM);
    45 : Command(cmPrevM);
  Else
    R := False;
  End;
  DoChar := R;
End;

Function ClientProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var I, X, Y, J : LongInt;
Begin
  ClientProc := 0;
  Case Msg Of
    WM_PAINT : Paint(H);
    WM_BUTTON1DOWN, WM_BUTTON1DBLCLK :
    Begin
      Dummy := WinSetFocus(HWND_DESKTOP, H);
      X := S16(Mp1); Y := CliH - 1 - S16(Mp1 Shr 16);
      I := HitNav(X, Y);
      If I >= 0 Then
      Begin
        Pressed := I; Hot := I;
        Dummy := WinSetCapture(HWND_DESKTOP, H);
        RedrawNav;
      End
      Else
      Begin
        J := HitDay(X, Y);
        If (J >= JMin) And (J <= JMax) Then SetSemis(J);
      End;
      ClientProc := 1;
    End;
    WM_MOUSEMOVE :
    Begin
      If Pressed >= 0 Then
      Begin
        X := S16(Mp1); Y := CliH - 1 - S16(Mp1 Shr 16);
        I := HitNav(X, Y);
        If I <> Hot Then
        Begin
          Hot := I;
          RedrawNav;
        End;
      End;
      ClientProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
    End;
    WM_BUTTON1UP :
    Begin
      If Pressed >= 0 Then
      Begin
        X := S16(Mp1); Y := CliH - 1 - S16(Mp1 Shr 16);
        I := Pressed;
        Pressed := -1; Hot := -1;
        Dummy := WinSetCapture(HWND_DESKTOP, 0);
        RedrawNav;
        If HitNav(X, Y) = I Then Command(NavCmd[I]);
      End;
      ClientProc := 1;
    End;
    WM_CHAR :
      If DoChar(Mp1, Mp2) Then ClientProc := 1
      Else ClientProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
    WM_CONTROL :
      If (Lo16(Mp1) = IdList) And ((Hi16(Mp1) = LN_SELECT) Or (Hi16(Mp1) = LN_ENTER)) And Not ListFill Then
      Begin
        I := WinSendMsg(ListHw, LM_QUERYSELECTION, -1, 0);
        If (I >= 0) And (I < NCult) And (I <> Cur) Then SetCulture(I);
        If Hi16(Mp1) = LN_ENTER Then Dummy := WinSetFocus(HWND_DESKTOP, H);
      End;
    WM_DRAWITEM :
      { article de la liste des cultures (OWNERITEM : hps en +4, rclItem
        en +24, idItem en +40) : l'icone, puis rclItem.xLeft avance ;
        FALSE : PMWIN ecrit le nom apres l'icone }
      If Lo16(Mp1) = IdList Then
      Begin
        X := PLong(Mp2 + 24)^; Y := PLong(Mp2 + 28)^;
        DrawCultIco(PLong(Mp2 + 4)^, X + 3, Y + 1, PLong(Mp2 + 40)^);
        PLong(Mp2 + 24)^ := X + 20;
      End;
    WM_COMMAND : Command(Lo16(Mp1));
    WM_CLOSE :
    Begin
      SaveCfg;
      Dummy := WinPostMsg(H, WM_QUIT, 0, 0);
    End;
  Else
    ClientProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

{ ------------------------------------------------------- programme }

Procedure RunWindow(Given : Boolean);
Var Fl, Sw, Sh, Fw, Fh, X, Y, K : LongInt;
    Rc, Rf : Array[0..3] Of LongInt;
    Qmsg : Array[0..7] Of LongInt;
Begin
  Hab := WinInitialize(0);
  Hmq := WinCreateMsgQueue(Hab, 0);
  If Not Given Then Cur := CfgInt('Culture', 1, 0, NCult - 1);
  View := CfgInt('View', vMonth, 0, 1);
  GoSemis;
  Dummy := WinRegisterClass(Hab, Z('OS2CALAGRIC'), LongInt(@ClientProc), 0, 0);
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_MINBUTTON Or FCF_DLGBORDER Or FCF_TASKLIST;
  Client := 0;
  Frame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('OS2CALAGRIC'),
                              Z2('Calendrier agricole - ' + Cult[Cur].Nm), 0, 0, 0, LongInt(@Client));
  If Frame = 0 Then
  Begin
    { pas de Presentation Manager : le calendrier sur la console }
    TextCalendar(Cur, SemJ);
    Halt(1);
  End;
  BuildMenu;
  { taille du cadre : zone client CliW x CliH + bordures, titre et menus }
  Dummy := WinSetWindowPos(Frame, 0, 0, 0, CliW + 40, CliH + 80, SWP_SIZE);
  Dummy := WinQueryWindowRect(Frame, LongInt(@Rf));
  Dummy := WinQueryWindowRect(Client, LongInt(@Rc));
  FrDW := (Rf[2] - Rf[0]) - (Rc[2] - Rc[0]);
  FrDH := (Rf[3] - Rf[1]) - (Rc[3] - Rc[1]);
  Fw := CliW + FrDW;
  Fh := CliH + FrDH;
  Sw := WinQuerySysValue(HWND_DESKTOP, SV_CXSCREEN); Sh := WinQuerySysValue(HWND_DESKTOP, SV_CYSCREEN);
  X := (Sw - Fw) Div 2; If X < 0 Then X := 0;
  Y := (Sh - Fh) Div 2; If Y < 0 Then Y := 0;
  { liste des cultures (controle de PM, fils de la zone client) ; dessinee
    par le proprietaire : icone de la culture devant son nom (WM_DRAWITEM) }
  ListHw := WinCreateWindow(Client, WC_LISTBOX, 0, WS_VISIBLE Or WS_TABSTOP Or LS_OWNERDRAW, LX1, CliH - LsY - LsH, LX2 - LX1 + 1,
                            LsH, Client, HWND_TOP, IdList, 0, 0);
  ListFill := True;
  For K := 0 To NCult - 1 Do Dummy := WinSendMsg(ListHw, LM_INSERTITEM, -1, Z(Cult[K].Nm));
  ListFill := False;
  ListShow;
  Dummy := WinSetWindowPos(Frame, HWND_TOP, X, Y, Fw, Fh,
                           SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE);
  Dummy := WinSetActiveWindow(HWND_DESKTOP, Frame);
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
  While WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) <> 0 Do Dummy := WinDispatchMsg(Hab, LongInt(@Qmsg));
  Dummy := WinDestroyWindow(Frame);
End;

Var
  K, First : LongInt;
  S, U : String;
  WantPm, WantList : Boolean;

BEGIN
  Client := 0; Frame := 0; MenuHw := 0; ListHw := 0;
  CliW := CW0; CliH := CH0;
  Pressed := -1; Hot := -1;
  ToFile := False; IoLen := 0; ListFill := False;
  DlgReg := False; DlgFr := 0; DlgCl := 0; DlgKind := 0;
  ExportName := DefExport;
  View := vMonth;
  TodayJ := GetToday;
  SemJ := TodayJ;
  Cur := 1;
  { parametres : options d'abord (/PM), puis le legume et la date }
  ArgN := 0; WantPm := False; WantList := False; First := 0;
  For K := 1 To ParamCount Do
  Begin
    S := ParamStr(K);
    U := UpStr(S);
    If (U = '/?') Or (U = '--HELP') Or (U = '-H') Or (U = '/H') Or (U = '/AIDE') Or (U = '-?') Then
    Begin
      Help;
      Halt(0);
    End
    Else If U = '/PM' Then WantPm := True
    Else If (U = '/LISTE') Or (U = '/L') Then WantList := True
    Else If (Length(U) > 1) And ((U[1] = '/') Or ((U[1] = '-') And Not IsNum(Copy(U, 2, 255)))) Then
    Begin
      WriteLn('CALAGRIC : option inconnue "' + S + '" (CALAGRIC /? pour l''aide).');
      Halt(1);
    End
    Else If ArgN < 16 Then
    Begin
      Inc(ArgN);
      Args[ArgN] := S;
    End;
  End;
  If WantList Then
  Begin
    ListCultures;
    Halt(0);
  End;
  If ArgN > 0 Then
  Begin
    If Not ParseCulture(1) Then
    Begin
      WriteLn('CALAGRIC : ' + ArgErr + '.');
      If Copy(ArgErr, 1, 6) = 'l'#130'gume' Then KnownList;
      WriteLn('Syntaxe : CALAGRIC legume [jour] [mois] [annee]  (CALAGRIC /? pour l''aide)');
      Halt(1);
    End;
    If Not WantPm Then
    Begin
      TextCalendar(Cur, SemJ);
      Halt(0);
    End;
  End;
  RunWindow(ArgN > 0);
END.
