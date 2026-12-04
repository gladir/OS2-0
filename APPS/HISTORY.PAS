{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: HISTORY - Histoire, logiciel de reference historique :
                dictionnaire des dates, notions de base, annexes,
                recherches, graphiques et tableaux (dossier Science).
}

{ Histoire est une application Presentation Manager d'OS2-Zero qui
  reprend la section Science > Histoire du site de l'auteur :

    https://www.gladir.com/SCIENCE/HISTOIRE/index.htm
    https://www.gladir.com/SCIENCE/HISTOIRE/dictionnaire-des-dates.htm

  Contenu (texte integral, mis en constantes dans ce source) :
    - Les bases : les 11 pages du menu du site (Introduction, L'etude des
      faits et evenements historiques, Les sources historiques, La
      chronologie et periodisation, Les structures et organisations
      sociales, Les causes et consequences, Les changements et
      continuites, Les interactions culturelles et echanges, L'histoire
      comparee et globale, Les methodes et rigueur scientifique,
      L'utilite et les applications) ;
    - Annexes : le Dictionnaire des dates (390 evenements de 1460 a
      2020 : date, emplacement, description), Les meilleurs amiraux de
      tous les temps (21) et la Reference des vice-rois (150).
  Les textes sont ceux du site, convertis en page de code 850 ; les
  majuscules accentuees absentes de la police 8 x 16 du VGA (A grave, A
  circonflexe, A aigu, O aigu) et le a tilde sont remplaces par la lettre
  sans accent. Les donnees sont produites par un petit generateur hote
  (hors du depot) qui decoupe chaque texte aux mots en morceaux de 74
  caracteres au plus, precedes d'une etiquette : T titre, S sous-titre,
  P paragraphe, A puce, B puce de second niveau, N note, D description,
  + suite du morceau precedent. Le programme recompose les morceaux et
  remet le texte en forme a la largeur de la fenetre. Les dates sont
  aussi gardees en annees de debut et de fin (entiers) pour les calculs ;
  chaque emplacement d'origine (ex. "Paris, France", "Angleterre/Ecosse")
  est rattache a un pays ou une zone (France, Royaume-Uni...), et parfois
  a un second (ex. "Japon, Etats-Unis"), puis chaque pays a une des huit
  grandes regions (Europe occidentale, Europe centrale et orientale,
  Europe (ensemble), Amerique du Nord, Amerique latine et Caraibes, Asie
  et Oceanie, Moyen-Orient et Afrique, Monde, oceans et espace) pour les
  filtres, les recherches et les graphiques ; l'emplacement d'origine est
  toujours celui qui est affiche. Les vice-rois sont regroupes par pays
  (le texte avant la precision entre parentheses).

  Fenetre principale (632 x 428 points, tient en 640 x 480) : barre
  d'outils en haut, vue au centre, barre d'etat en bas. Tout est dessine
  dans une image 8 bits en memoire (palette des 16 couleurs du VGA, texte
  avec la police 8 x 16 du VGA obtenue par VioGetFont) recopiee par
  GpiDrawBits dans WM_PAINT. Chaque vue ouverte (au plus 12) est gardee
  avec son etat (position, selection, tri, filtres, zoom) ; le menu
  Fenetre les enumere et passe de l'une a l'autre (F6, Maj+F6), le
  titre de la fenetre suit la vue (ex. "Histoire - Dictionnaire des
  dates"). Sortes de vues :
    - Tableau (Dictionnaire des dates, amiraux, vice-rois) : colonnes a
      en-tetes cliquables (tri croissant puis decroissant, fleche dans
      l'en-tete), barre de defilement, selection au clavier (fleches,
      Pg prec, Pg suiv, Debut, Fin, chiffres : aller a une annee) et a
      la souris, apercu du texte complet de la ligne choisie sous le
      tableau, filtres par siecle et par region ou pays (listes de la
      barre d'outils), double clic ou Entree : boite Details ;
    - Lecture (pages Les bases, pages d'aide) : titres, sous-titres,
      paragraphes justifies au point pres, puces a deux niveaux, liens
      de l'introduction vers les pages, recherche dans la page (mots
      trouves surlignes en jaune), pages precedente et suivante ;
    - Graphique : histogramme par siecle, demi-siecle, quart de siecle
      ou decennie (barres simples ou empilees par region), comparaison
      de regions ou de pays (barres groupees par siecle ou demi-siecle),
      repartition en secteurs (regions ou dix premiers pays), frise
      chronologique a couloirs par region (zoom, defilement, choix d'un
      evenement, defilement automatique a la minuterie), diagrammes de
      Gantt des mandats des vice-rois et des vies des amiraux, courbe
      cumulative (ensemble et par region) ; axes gradues, legendes ;
    - Tableau statistique : progression dans le temps (siecle,
      demi-siecle, quart de siecle, decennie : evenements, cumul, part,
      part cumulee, variation, barre), tableau croise region x siecle,
      statistiques generales, decennies les plus riches, annees a
      plusieurs evenements, duree des mandats par pays, longevite des
      amiraux, comparaison de deux periodes ou de deux regions.

  Menus : Fichier (exporter la vue en texte, CSV ou HTML vers un fichier
  choisi dans une boite Enregistrer sous ; Quitter), Edition (Copier,
  Copier tout, Rechercher, Rechercher le suivant, Details, Effacer les
  filtres), Les bases, Annexes, Recherche (par mot-cle avec options, par
  periode, par lieu ou region, avancee, Que s'est-il passe en..., deux
  periodes, deux regions, personnage), Graphiques, Tableaux, Fenetre et
  Aide. Les recherches ouvrent une boite de resultats (liste, nombre de
  resultats, Details, Filtrer le tableau, Copier, Exporter). Les
  comparaisons sans accents ni casse passent par une table de pliage de
  la page 850. Les boites de dialogue sont des fenetres de PM construites
  en memoire (champs, cases, listes deroulantes, boutons), modales :
  pendant qu'une boite est ouverte, la minuterie de la frise est arretee.

  Ligne de commande :
    HISTORY            ouvre le Dictionnaire des dates
    HISTORY /TEST      essais automatiques, resultat sur COM1
    HISTORY /?         aide
}

Program History;

{$R-,S-,I-}

Type
  TBytes = Array[0..$3FFFFFFF] Of Byte;
  PBytes = ^TBytes;

Const
  PROG_NAME = 'Histoire';
  PROG_VER = '1.00';

  { zone client de la fenetre principale }
  CW = 632; CH = 428;
  BARH = 28;                 { barre d'outils }
  STH = 22;                  { barre d'etat }
  VTOP = BARH;               { haut de la vue }
  VBOT = CH - STH;           { bas de la vue (exclu) }
  SBW = 16;                  { barre de defilement }
  ROWH = 16;                 { hauteur d'une ligne de tableau }
  HEADH = 20;                { hauteur de l'en-tete d'un tableau }
  PREVH = 84;                { apercu sous le tableau }

  { couleurs (palette VGA) }
  cNoir = 0; cBleu = 1; cVert = 2; cCyan = 3; cRouge = 4; cMagenta = 5; cBrun = 6; cGris = 7;
  cGrisF = 8; cBleuC = 9; cVertC = 10; cCyanC = 11; cRougeC = 12; cMagentaC = 13; cJaune = 14;
  cBlanc = 15;

  { sortes de vues }
  VK_TABLE = 1; VK_PAGE = 2; VK_CHART = 3; VK_GRID = 4;
  { jeux de donnees }
  DS_DATES = 1; DS_ADM = 2; DS_VR = 3;
  { graphiques }
  CH_HIST = 1; CH_CMP = 2; CH_PIE = 3; CH_FRISE = 4; CH_GVR = 5; CH_GADM = 6; CH_CUM = 7;
  { tableaux statistiques }
  GR_PROG = 1; GR_CROSS = 2; GR_SUM = 3; GR_RICH = 4; GR_MULTI = 5; GR_MAND = 6; GR_LONG = 7;
  GR_CMPP = 8; GR_CMPR = 9;
  { pages d'aide (apres les 11 pages Les bases) }
  HP_INDEX = 11; HP_USE = 12; HP_KEYS = 13; HP_SRC = 14;

  MAXV = 12;                 { vues ouvertes }
  MAXROWS = 600;
  MAXRES = 900;              { resultats d'une recherche }
  MAXLY = 700;               { lignes d'une page mise en forme }
  MAXGR = 400;               { lignes d'un tableau statistique }
  MAXGC = 10;                { colonnes d'un tableau statistique }

  { commandes }
  CM_EXPTXT = 101; CM_EXPCSV = 102; CM_EXPHTM = 103; CM_QUIT = 109;
  CM_COPY = 201; CM_COPYALL = 202; CM_FIND = 203; CM_FINDNEXT = 204; CM_DETAILS = 205;
  CM_CLRFLT = 206;
  CM_PAGE = 300;             { + numero de page }
  CM_DATES = 401; CM_ADM = 402; CM_VR = 403;
  CM_SKEY = 501; CM_SPER = 502; CM_SLOC = 503; CM_SADV = 504; CM_SYEAR = 505;
  CM_SCMPP = 506; CM_SCMPR = 507; CM_SPERS = 508;
  CM_GCENT = 601; CM_GDEC = 602; CM_GCMP = 603; CM_GPIE = 604; CM_GFRISE = 605;
  CM_GGVR = 606; CM_GGADM = 607; CM_GCUM = 608;
  CM_TPROG = 701; CM_TCROSS = 702; CM_TSUM = 703; CM_TRICH = 704; CM_TMULTI = 705;
  CM_TMAND = 706; CM_TLONG = 707;
  CM_WNEXT = 801; CM_WPREV = 802; CM_WCLOSE = 803; CM_WCLOSEALL = 804; CM_WIN = 810;
  CM_HINDEX = 901; CM_HUSE = 902; CM_HKEYS = 903; CM_HSRC = 904; CM_ABOUT = 905;
  { barre d'outils et menus surgissants }
  CM_FCENT = 1000;           { + siecle (0 : tous) }
  CM_FREG = 1100;            { + region ou groupe (0 : tous) }
  CM_PGOTO = 1200;           { + page }
  CM_UNIT = 1300;            { + 0..3 : siecle, 50 ans, 25 ans, 10 ans }
  CM_ZOOMIN = 1401; CM_ZOOMOUT = 1402; CM_FRLEFT = 1403; CM_FRRIGHT = 1404; CM_FRALL = 1405;
  CM_FRPLAY = 1406; CM_STACK = 1407; CM_PIEMODE = 1408; CM_CMPSER = 1409; CM_PGPREV = 1410;
  CM_PGNEXT = 1411; CM_CUMREG = 1412; CM_GSORT = 1420; CM_PGTOC = 1430; CM_DDFILT = 1431;
  CM_DDCENT = 1432; CM_DDREG = 1433; CM_YEARHERE = 1434; CM_CMPCHART = 1435;
  CM_UNITDD = 1436;

  { Presentation Manager }
  WM_CREATE = $0001; WM_SIZE = $0007; WM_COMMAND = $0020; WM_PAINT = $0023; WM_TIMER = $0024;
  WM_CLOSE = $0029; WM_QUIT = $002A; WM_CONTROL = $0030; WM_VSCROLL = $0031;
  WM_INITMENU = $0033; WM_MENUEND = $0035; WM_MOUSEMOVE = $0070; WM_BUTTON1DOWN = $0071;
  WM_BUTTON1UP = $0072; WM_BUTTON1DBLCLK = $0073; WM_BUTTON2DOWN = $0074; WM_CHAR = $007A;
  WM_ERASEBACKGROUND = $004F; WM_USER = $1000;
  FCF_TITLEBAR = 1; FCF_SYSMENU = 2; FCF_MINBUTTON = $10; FCF_DLGBORDER = $100; FCF_TASKLIST = $800;
  HWND_DESKTOP = 1; HWND_TOP = 3;
  SWP_SIZE = 1; SWP_MOVE = 2; SWP_ZORDER = 4; SWP_SHOW = 8; SWP_ACTIVATE = $80;
  MIS_TEXT = 1; MIS_SEPARATOR = 4; MIS_SUBMENU = $10;
  MIA_CHECKED = $2000; MIA_DISABLED = $4000;
  MM_INSERTITEM = $0180; MM_DELETEITEM = $0181; MM_QUERYITEM = $0182; MM_SETITEMATTR = $0192;
  MB_OK = 0; MB_YESNO = 4; MB_ICONQUESTION = $10; MB_ICONEXCLAMATION = $20; MB_INFORMATION = $30;
  MB_MOVEABLE = $4000; MBID_YES = 6;
  KC_CHAR = 1; KC_VIRTUALKEY = 2; KC_SHIFT = 8; KC_CTRL = $10; KC_ALT = $20; KC_KEYUP = $40;
  VK_BACKSPACE = 5; VK_TAB = 6; VK_NEWLINE = 8; VK_ESC = $0F; VK_SPACE = $10; VK_PAGEUP = $11;
  VK_PAGEDOWN = $12; VK_END = $13; VK_HOME = $14; VK_LEFT = $15; VK_UP = $16; VK_RIGHT = $17;
  VK_DOWN = $18; VK_DELETE = $1B; VK_ENTER = $1E; VK_F1 = $20;
  SB_LINEUP = 1; SB_LINEDOWN = 2; SB_PAGEUP = 3; SB_PAGEDOWN = 4; SB_SLIDERTRACK = 5;
  SB_SLIDERPOSITION = 6;
  WC_BUTTON = $FFFF0003; WC_COMBOBOX = $FFFF0002; WC_STATIC = $FFFF0005; WC_ENTRYFIELD = $FFFF0006;
  WC_LISTBOX = $FFFF0007;
  WS_VISIBLE = $80000000; WS_TABSTOP = $00020000; WS_GROUP = $00010000;
  BS_PUSHBUTTON = 0; BS_AUTOCHECKBOX = 2; BS_DEFAULT = $0400; CBS_DROPDOWNLIST = 4;
  SS_TEXT = 1; ES_AUTOSCROLL = 4; ES_MARGIN = 8;
  EM_SETTEXTLIMIT = $0143; EM_SETSEL = $0142;
  LM_INSERTITEM = $0161; LM_SELECTITEM = $0164; LM_QUERYSELECTION = $0165; LM_DELETEALL = $016E;
  LN_SELECT = 1; LN_ENTER = 5; BN_CLICKED = 1;
  BM_QUERYCHECK = $0124; BM_SETCHECK = $0125;
  CLR_PMWHITE = -2; CLR_PMBLACK = -1; CLR_DARKBLUE = 9; CLR_DARKGRAY = 8; CLR_PALEGRAY = 15;
  CLR_WHITE = 15;
  ID_POK = 1; ID_PCANCEL = 2;
  PmChW = 8; PmChH = 16;
  TIMER_MS = 700;

  { pliage (sans accents, majuscules) de la page 850, de 128 a 165 }
  FoldHi : String[38] = 'CUEAAAACEEEIIIAAEAAOOOUUYOU'#155#156#157'x'#159'AIOUNN';

{ ==================================================================== }
{ Donnees : texte du site gladir.com (Science > Histoire) et aide        }
{ ==================================================================== }

{ --- debut des donnees generees (outil hote, ne pas modifier a la main) --- }

Const
  { pages : 11 pages Les bases (gladir.com) puis les pages daide }
  NPAGES = 15; NBASES = 11;
  NTX = 2544;
  ND = 390; NLOC = 131; NCTRY = 52; NREG = 8; NADM = 21; NVR = 150; NVG = 11;

  { premier morceau de texte de chaque page (et fin) }
  PgFirst : Array[0..NPAGES] Of Integer = (
    0, 91, 183, 282, 389, 507, 627, 770, 906, 1032, 1156, 1281, 1304, 1373, 1394, 1418);

  { titres des pages pour les menus }
  PgMenu : Array[0..NBASES - 1] Of String[48] = (
    'Introduction',
    'L'''#130'tude des faits et '#130'v'#130'nements historiques',
    'Les sources historiques',
    'La chronologie et p'#130'riodisation',
    'Les structures et organisations sociales',
    'Les causes et cons'#130'quences',
    'Les changements et continuit'#130's',
    'Les interactions culturelles et '#130'changes',
    'L''histoire compar'#130'e et globale',
    'Les m'#130'thodes et rigueur scientifique',
    'L''utilit'#130' et les applications');

  { texte : 1er caractere = etiquette (T titre, S sous-titre, P paragraphe,
    A puce, B puce de 2e niveau, N note, D description, + suite du morceau
    precedent, separee par une espace) }
  TX : Array[0..NTX - 1] Of String[75] = (
    'TIntroduction',
    'PL''histoire est la discipline acad'#130'mique '#130'tudiant les '#130'v'#130'nements pass'#130's,',
    '+les soci'#130't'#130's humaines, leurs '#130'volutions et les transformations au fil du',
    '+temps. Elle cherche '#133' comprendre comment les civilisations se sont',
    '+d'#130'velopp'#130'es, comment les cultures ont interagi et comment les soci'#130't'#130's ont',
    '+'#130'volu'#130' '#133' travers les si'#138'cles. L''histoire ne se limite pas aux faits et',
    '+'#130'v'#130'nements isol'#130's, mais s''int'#130'resse aussi aux causes profondes, aux',
    '+cons'#130'quences et aux contextes sociaux, '#130'conomiques, politiques et',
    '+culturels dans lesquels ces '#130'v'#130'nements se sont produits.',
    'PL''histoire repose sur l'''#130'tude des sources primaires, comme les archives,',
    '+les documents '#130'crits, les objets, les inscriptions et les t'#130'moignages,',
    '+ainsi que sur les sources secondaires, '#130'tant les analyses et',
    '+interpr'#130'tations des historiens. Ces sources permettent aux historiens de',
    '+reconstruire et d''interpr'#130'ter les '#130'v'#130'nements du pass'#130'. L''histoire est une',
    '+science sociale qui fait appel '#133' des m'#130'thodologies rigoureuses, et elle',
    '+utilise des outils comme l''analyse critique des sources, la chronologie,',
    '+l''interpr'#130'tation des faits et la comparaison entre diff'#130'rentes p'#130'riodes ou',
    '+soci'#130't'#130's.',
    'PL''histoire peut '#136'tre abord'#130'e de diff'#130'rentes mani'#138'res et '#133' travers',
    '+diff'#130'rentes '#130'chelles. L''histoire politique se concentre sur les',
    '+gouvernements, les institutions, les guerres et les relations',
    '+internationales. L''histoire '#130'conomique examine les syst'#138'mes de production,',
    '+les '#130'changes, les crises '#130'conomiques et les changements dans les modes de',
    '+vie. L''histoire sociale analyse les structures sociales, les classes, les',
    '+in'#130'galit'#130's et les modes de vie des populations. L''histoire culturelle',
    '+'#130'tudie l'''#130'volution des arts, des id'#130'es, des croyances, des religions, des',
    '+coutumes et des technologies. Enfin, l''histoire des mentalit'#130's explore',
    '+l'''#130'volution des perceptions et des valeurs des individus au cours du',
    '+temps.',
    'PL''histoire peut aussi '#136'tre une source d''enseignement et de r'#130'flexion sur',
    '+le pr'#130'sent. Elle permet de comprendre les racines des conflits, des',
    '+id'#130'ologies, des mouvements sociaux ou des progr'#138's technologiques. Elle',
    '+offre un cadre pour r'#130'fl'#130'chir '#133' la mani'#138're dont le pass'#130' influence encore',
    '+les soci'#130't'#130's contemporaines et comment certaines erreurs ou r'#130'ussites du',
    '+pass'#130' peuvent '#130'clairer les d'#130'cisions actuelles. Ainsi, l''histoire joue un',
    '+r'#147'le fondamental dans la construction de l''identit'#130' collective et',
    '+individuelle, en offrant des rep'#138'res et des le'#135'ons pour le futur.',
    'PEn somme, l''histoire est la discipline nous permettant de comprendre d''o'#151,
    '+nous venons, comment les soci'#130't'#130's humaines ont '#130'volu'#130' et comment les',
    '+'#130'v'#130'nements pass'#130's continuent de fa'#135'onner notre monde actuel. Elle est',
    '+essentielle pour transmettre une m'#130'moire collective, comprendre les',
    '+dynamiques sociales et politiques, et donner du sens aux d'#130'fis que nous',
    '+affrontons aujourd''hui.',
    'PVoici les id'#130'es clefs de l''histoire :',
    'AL'''#130'tude des faits et '#130'v'#130'nements historiques : L''histoire analyse les',
    '+'#130'v'#130'nements pass'#130's : guerres, r'#130'volutions, inventions, migrations,',
    '+d'#130'couvertes. L''objectif est de comprendre ce qui s''est produit, comment et',
    '+pourquoi, en s''appuyant sur des sources fiables comme les documents',
    '+'#130'crits, objets, t'#130'moignages et archives.',
    'ALes sources historiques : La discipline repose sur l''exploitation critique',
    '+des sources :',
    'B'#130'crites (archives, lettres, textes officiels),',
    'Bmat'#130'rielles (objets, b'#131'timents, monuments),',
    'Bvisuelles (peintures, photographies),',
    'Borales (t'#130'moignages, traditions).',
    'PL''analyse de ces sources permet de reconstituer le pass'#130' avec rigueur.',
    'ALa chronologie et p'#130'riodisation : L''histoire organise les '#130'v'#130'nements selon',
    '+une chronologie pr'#130'cise et des p'#130'riodes historiques : Antiquit'#130', Moyen',
    '+Age, '#144'poque moderne, '#144'poque contemporaine. Cela permet de comprendre',
    '+l'''#130'volution des soci'#130't'#130's dans le temps et d'''#130'tablir des causes et effets.',
    'ALes structures et organisations sociales : L''histoire '#130'tudie les',
    '+structures politiques, '#130'conomiques, religieuses et sociales organisant les',
    '+soci'#130't'#130's. Cela inclut les '#144'tats, empires, classes sociales, institutions',
    '+et syst'#138'mes juridiques, ainsi que leur influence sur les populations.',
    'ALes causes et cons'#130'quences : Un aspect central est la recherche des causes',
    '+et cons'#130'quences des '#130'v'#130'nements : causes '#130'conomiques, politiques, sociales,',
    '+culturelles ou environnementales. L''objectif est de comprendre les',
    '+m'#130'canismes qui transforment les soci'#130't'#130's et leurs interactions complexes.',
    'ALes changements et continuit'#130's : L''histoire analyse '#133' la fois les',
    '+transformations majeures (r'#130'volutions, innovations technologiques,',
    '+migrations) et les '#130'l'#130'ments de continuit'#130' (traditions, institutions',
    '+durables, cultures). Cette approche permet d'''#130'valuer la dynamique',
    '+historique d''une soci'#130't'#130'.',
    'ALes interactions culturelles et '#130'changes : L''histoire examine les contacts',
    '+entre civilisations : commerce, guerre, colonisation, '#130'changes',
    '+scientifiques et culturels. Ces interactions expliquent la diffusion des',
    '+id'#130'es, des technologies et des pratiques sociales '#133' travers le monde.',
    'AL''histoire compar'#130'e et globale : L''histoire scientifique compare',
    '+diff'#130'rents lieux, '#130'poques et soci'#130't'#130's pour identifier des r'#130'gularit'#130's ou',
    '+des divergences. Cela inclut l''histoire mondiale, r'#130'gionale et comparative',
    '+afin de comprendre les dynamiques universelles et locales.',
    'ALes m'#130'thodes et rigueur scientifique : L''histoire repose sur une m'#130'thode',
    '+scientifique rigoureuse : critique des sources, recoupements, analyses',
    '+chronologiques et contextuelles, interpr'#130'tation des donn'#130'es. L''objectif',
    '+est de produire un r'#130'cit objectif et argument'#130' du pass'#130'.',
    'AL''utilit'#130' et les applications : L''histoire permet de comprendre le pr'#130'sent',
    '+et anticiper le futur en analysant les mod'#138'les sociaux, '#130'conomiques et',
    '+politiques. Elle '#130'claire les d'#130'cisions politiques, la m'#130'moire collective,',
    '+l'''#130'ducation et la culture, tout en contribuant '#133' la pr'#130'servation du',
    '+patrimoine.',
    'NDerni'#138're mise '#133' jour : Vendredi, le 7 f'#130'vrier 2025',
    'TL'''#130'tude des faits et '#130'v'#130'nements historiques',
    'PL''histoire est la discipline scientifique '#130'tudiant les faits, '#130'v'#130'nements',
    '+et processus du pass'#130' afin de comprendre le pr'#130'sent et anticiper les',
    '+tendances futures. Elle ne se limite pas '#133' la simple narration',
    '+d'''#130'v'#130'nements, mais cherche '#133' analyser les causes, les cons'#130'quences et les',
    '+interrelations entre les ph'#130'nom'#138'nes historiques. L''objectif de l''histoire',
    '+est de reconstruire le pass'#130' de mani'#138're critique et rigoureuse, en',
    '+s''appuyant sur des sources fiables et en d'#130'veloppant une compr'#130'hension',
    '+globale des soci'#130't'#130's et des cultures au fil du temps.',
    'SLes sources de l''histoire',
    'PPour '#130'tudier les faits historiques, les historiens s''appuient sur des',
    '+sources vari'#130'es : '#130'crites, orales, iconographiques, mat'#130'rielles ou',
    '+arch'#130'ologiques. Les documents '#130'crits incluent les archives, lettres,',
    '+journaux, trait'#130's et textes officiels. Les sources orales et les',
    '+traditions permettent de compl'#130'ter les r'#130'cits '#130'crits, notamment pour les',
    '+soci'#130't'#130's sans '#130'criture. L''arch'#130'ologie et les vestiges mat'#130'riels',
    '+fournissent des preuves tangibles des pratiques sociales, '#130'conomiques et',
    '+culturelles. L''analyse critique de ces sources est essentielle pour',
    '+reconstruire les '#130'v'#130'nements de mani'#138're fiable.',
    'SM'#130'thodes d''analyse historique',
    'PL'''#130'tude historique repose sur des m'#130'thodes rigoureuses pour garantir la',
    '+pr'#130'cision et l''objectivit'#130'. Les historiens examinent la provenance,',
    '+l''authenticit'#130' et la cr'#130'dibilit'#130' des sources. Ils comparent les',
    '+t'#130'moignages et les documents pour identifier les biais et reconstituer les',
    '+faits. L''interpr'#130'tation repose sur le contexte social, politique,',
    '+'#130'conomique et culturel, ce qui permet de comprendre les motivations et les',
    '+cons'#130'quences des actions pass'#130'es. Ces m'#130'thodes garantissent que l''histoire',
    '+reste une science critique et non une simple compilation d''anecdotes.',
    'SChronologie et contextualisation',
    'PLa chronologie est un outil fondamental pour '#130'tudier les '#130'v'#130'nements',
    '+historiques. Elle permet d''organiser les faits dans le temps et de',
    '+comprendre les encha'#140'nements logiques et causaux. La contextualisation des',
    '+'#130'v'#130'nements, c''est-'#133'-dire leur mise en relation avec les conditions',
    '+politiques, '#130'conomiques, sociales et culturelles de l'''#130'poque, est',
    '+'#130'galement cruciale. Sans contexte, les faits restent isol'#130's et leur',
    '+signification peut '#136'tre mal interpr'#130't'#130'e. La chronologie et la',
    '+contextualisation aident '#133' percevoir les dynamiques historiques globales',
    '+et les changements progressifs.',
    'S'#144'tude des '#130'v'#130'nements politiques et sociaux',
    'PL''analyse des '#130'v'#130'nements politiques et sociaux constitue une part',
    '+essentielle de l''histoire. Les r'#130'volutions, guerres, trait'#130's et mouvements',
    '+sociaux sont '#130'tudi'#130's pour comprendre leurs causes profondes et leurs',
    '+impacts sur les populations. Les historiens examinent les d'#130'cisions des',
    '+dirigeants, les r'#130'actions populaires, ainsi que les transformations',
    '+institutionnelles et culturelles. Cette '#130'tude permet de saisir les',
    '+m'#130'canismes de pouvoir, les luttes sociales et les '#130'volutions des',
    '+structures politiques '#133' travers le temps.',
    'S'#144'tude des '#130'v'#130'nements '#130'conomiques et culturels',
    'PAu-del'#133' de la politique, l''histoire s''int'#130'resse aux faits '#130'conomiques et',
    '+culturels. L'''#130'volution des '#130'changes, des industries, des syst'#138'mes',
    '+mon'#130'taires et des pratiques agricoles influence profond'#130'ment la vie des',
    '+soci'#130't'#130's. De m'#136'me, les arts, la litt'#130'rature, la religion et les traditions',
    '+culturelles refl'#138'tent et fa'#135'onnent l''identit'#130' des peuples. L'''#130'tude',
    '+combin'#130'e des dimensions '#130'conomiques et culturelles permet de comprendre',
    '+les interactions entre mat'#130'rialit'#130' et repr'#130'sentation, entre besoins',
    '+mat'#130'riels et valeurs symboliques.',
    'SLes grands '#130'v'#130'nements et transformations historiques',
    'PL''histoire met en lumi'#138're les grands '#130'v'#130'nements qui ont fa'#135'onn'#130,
    '+l''humanit'#130', tels que les r'#130'volutions industrielles, les colonisations, les',
    '+guerres mondiales ou les mouvements d''ind'#130'pendance. L''analyse de ces',
    '+transformations montre comment elles ont modifi'#130' les structures sociales,',
    '+politiques et '#130'conomiques, et comment elles ont influenc'#130' les trajectoires',
    '+individuelles et collectives. Comprendre ces moments cl'#130's permet de',
    '+percevoir les continuit'#130's et ruptures dans le d'#130'veloppement des soci'#130't'#130's.',
    'SHistoire compar'#130'e et approche globale',
    'PL''histoire compar'#130'e consiste '#133' examiner des '#130'v'#130'nements similaires dans',
    '+diff'#130'rents contextes pour identifier des tendances communes et des',
    '+sp'#130'cificit'#130's locales. Cette approche globale permet de d'#130'passer une vision',
    '+strictement nationale et de comprendre les interactions entre',
    '+civilisations, comme le commerce, la diplomatie ou les migrations.',
    '+L''histoire comparative favorise '#130'galement une compr'#130'hension critique des',
    '+influences r'#130'ciproques et des '#130'changes culturels '#133' l'''#130'chelle mondiale.',
    'SHistoire et m'#130'moire collective',
    'PL'''#130'tude des faits historiques contribue '#133' la construction de la m'#130'moire',
    '+collective des soci'#130't'#130's. Elle permet aux populations de se situer dans le',
    '+temps, de valoriser leurs h'#130'ritages culturels et de tirer des le'#135'ons du',
    '+pass'#130'. L''histoire nourrit les identit'#130's nationales et r'#130'gionales, tout en',
    '+favorisant le dialogue et la compr'#130'hension entre cultures. Cependant,',
    '+cette m'#130'moire est souvent influenc'#130'e par des biais, des omissions ou des',
    '+r'#130'interpr'#130'tations, ce qui renforce la n'#130'cessit'#130' d''une d'#130'marche',
    '+scientifique rigoureuse.',
    'SPerspectives et enjeux de l''histoire contemporaine',
    'PL''histoire continue d'''#130'voluer avec les nouvelles m'#130'thodes, technologies et',
    '+approches interdisciplinaires. L''usage des bases de donn'#130'es, de la',
    '+cartographie num'#130'rique et de l''analyse statistique permet de traiter des',
    '+volumes importants de sources et d'''#130'tudier des tendances '#133' long terme. Les',
    '+enjeux contemporains incluent la r'#130#130'valuation des r'#130'cits historiques, la',
    '+prise en compte des voix marginalis'#130'es et la compr'#130'hension des',
    '+transformations rapides des soci'#130't'#130's actuelles. L''histoire, en tant que',
    '+science, reste indispensable pour analyser, interpr'#130'ter et apprendre du',
    '+pass'#130' afin d'''#130'clairer le pr'#130'sent et guider l''avenir.',
    'NDerni'#138're mise '#133' jour : Vendredi, le 7 f'#130'vrier 2025',
    'TLes sources historiques',
    'PLes sources historiques sont l''ensemble des traces laiss'#130'es par le pass'#130,
    '+permettant aux historiens de reconstituer les '#130'v'#130'nements, les pratiques',
    '+sociales, politiques et culturelles. Elles peuvent '#136'tre '#130'crites, orales,',
    '+mat'#130'rielles ou iconographiques, et chaque type apporte un '#130'clairage',
    '+particulier sur les soci'#130't'#130's '#130'tudi'#130'es. La compr'#130'hension des sources',
    '+historiques n'#130'cessite de les analyser avec rigueur, en v'#130'rifiant leur',
    '+authenticit'#130', leur fiabilit'#130' et leur contexte. Elles constituent le',
    '+fondement de toute d'#130'marche historique scientifique, permettant de',
    '+transformer des vestiges ou t'#130'moignages en connaissances argument'#130'es sur',
    '+le pass'#130'.',
    'SSources '#130'crites',
    'PLes sources '#130'crites sont parmi les plus utilis'#130'es en histoire. Elles',
    '+incluent des documents officiels, des lettres, des journaux, des',
    '+chroniques, des trait'#130's ou des actes administratifs. Ces sources',
    '+permettent de comprendre les d'#130'cisions politiques, les relations sociales',
    '+et '#130'conomiques ainsi que la pens'#130'e des individus et des institutions.',
    '+L''analyse critique des textes '#130'crits repose sur l'''#130'tude de l''auteur, de la',
    '+date, du lieu et de l''objectif de r'#130'daction. Ces '#130'l'#130'ments permettent de',
    '+situer le document dans son contexte et de l''interpr'#130'ter correctement,',
    '+'#130'vitant les lectures anachroniques ou biais'#130'es.',
    'SSources orales',
    'PLes sources orales regroupent les t'#130'moignages, r'#130'cits, traditions et',
    '+l'#130'gendes transmis de g'#130'n'#130'ration en g'#130'n'#130'ration. Elles sont particuli'#138'rement',
    '+pr'#130'cieuses pour l'''#130'tude des soci'#130't'#130's sans '#130'criture ou pour compl'#130'ter les',
    '+documents '#130'crits. Les historiens recueillent ces informations par des',
    '+entretiens, des enregistrements ou l''analyse de r'#130'cits collect'#130's. L''examen',
    '+critique des sources orales n'#130'cessite d'''#130'valuer la m'#130'moire, la',
    '+subjectivit'#130' et l''influence du contexte social sur le r'#130'cit, tout en',
    '+reconnaissant leur valeur pour comprendre la perception et l''exp'#130'rience',
    '+v'#130'cue par les populations.',
    'SSources mat'#130'rielles et arch'#130'ologiques',
    'PLes sources mat'#130'rielles incluent les objets, outils, b'#131'timents, monuments',
    '+et vestiges arch'#130'ologiques. Elles fournissent des preuves tangibles de',
    '+l''organisation sociale, des techniques, des croyances et des modes de vie',
    '+pass'#130's. L''arch'#130'ologie permet d''analyser la stratification des sites, les',
    '+artefacts et les restes humains pour reconstituer les soci'#130't'#130's anciennes.',
    '+Ces sources n'#130'cessitent une expertise m'#130'thodologique pour dater,',
    '+contextualiser et interpr'#130'ter les objets, en compl'#130'ment des sources',
    '+'#130'crites ou orales, afin de former une image compl'#138'te et coh'#130'rente du',
    '+pass'#130'.',
    'SSources iconographiques et visuelles',
    'PLes sources iconographiques regroupent les images, peintures, gravures,',
    '+photographies et cartes. Elles permettent d''observer des aspects visuels',
    '+du pass'#130', comme les v'#136'tements, les pratiques culturelles, l''architecture',
    '+et les paysages. L''analyse de ces sources implique de comprendre les',
    '+intentions de l''auteur, le symbolisme des repr'#130'sentations et la mani'#138're',
    '+dont elles refl'#138'tent ou d'#130'forment la r'#130'alit'#130'. Ces sources sont',
    '+particuli'#138'rement utiles pour '#130'tudier l''histoire de l''art, la propagande,',
    '+la communication et l'''#130'volution des repr'#130'sentations sociales '#133' travers le',
    '+temps.',
    'SCritique et authenticit'#130' des sources',
    'PL''un des d'#130'fis majeurs pour l''historien est d'''#130'valuer l''authenticit'#130' et la',
    '+fiabilit'#130' des sources. Cela implique de v'#130'rifier la provenance, la date,',
    '+l''auteur et les conditions de production du document ou de l''objet. La',
    '+critique des sources permet de d'#130'tecter les biais, les falsifications ou',
    '+les omissions, garantissant que l''interpr'#130'tation historique repose sur des',
    '+donn'#130'es cr'#130'dibles. Une source ne peut '#136'tre accept'#130'e telle quelle : elle',
    '+doit '#136'tre confront'#130'e '#133' d''autres preuves et analys'#130'e dans son contexte pour',
    '+produire un r'#130'cit scientifique du pass'#130'.',
    'SSources primaires et secondaires',
    'PLes sources primaires sont celles produites directement '#133' l'''#130'poque',
    '+'#130'tudi'#130'e, comme les lettres, journaux, inscriptions ou objets',
    '+arch'#130'ologiques. Les sources secondaires, quant '#133' elles, sont des analyses,',
    '+synth'#138'ses ou interpr'#130'tations r'#130'alis'#130'es par des historiens ult'#130'rieurs. Les',
    '+sources primaires permettent d''acc'#130'der directement aux faits, tandis que',
    '+les sources secondaires offrent un cadre interpr'#130'tatif et une r'#130'flexion',
    '+critique. Une '#130'tude historique rigoureuse combine ces deux types de',
    '+sources pour enrichir la compr'#130'hension et '#130'viter les erreurs',
    '+d''interpr'#130'tation.',
    'SMultidisciplinarit'#130' et sources compl'#130'mentaires',
    'PL'''#130'tude des sources historiques b'#130'n'#130'ficie d''approches multidisciplinaires,',
    '+incluant l''arch'#130'ologie, l''anthropologie, la g'#130'ographie et la sociologie.',
    '+Chaque discipline apporte des m'#130'thodes et des perspectives pour mieux',
    '+interpr'#130'ter les sources. Par exemple, la datation au carbone 14 ou',
    '+l''analyse chimique d''artefacts compl'#138'te les informations issues des',
    '+textes. Cette approche int'#130'grative permet de croiser les preuves,',
    '+d''augmenter la fiabilit'#130' des interpr'#130'tations et de produire une histoire',
    '+plus compl'#138'te et nuanc'#130'e des soci'#130't'#130's et '#130'v'#130'nements pass'#130's.',
    'SLes enjeux '#130'thiques dans l''utilisation des sources',
    'PLa manipulation et la publication des sources historiques impliquent des',
    '+consid'#130'rations '#130'thiques. Il est n'#130'cessaire de respecter la propri'#130't'#130,
    '+intellectuelle, les droits des descendants et la sensibilit'#130' culturelle,',
    '+surtout pour les sources orales et mat'#130'rielles. La pr'#130'sentation des faits',
    '+doit '#130'viter les distorsions ou les interpr'#130'tations partisanes. L'''#130'thique',
    '+historique garantit que la connaissance produite contribue '#133' la',
    '+compr'#130'hension collective sans nuire aux communaut'#130's concern'#130'es, en',
    '+maintenant l''int'#130'grit'#130' scientifique et morale de la discipline.',
    'SPerspectives et importance des sources pour l''histoire',
    'PLes sources historiques sont au cour de la recherche et de l''enseignement',
    '+de l''histoire. Elles permettent de reconstruire le pass'#130', de comprendre',
    '+les dynamiques sociales et politiques et d'''#130'clairer les enjeux',
    '+contemporains. L''acc'#138's croissant aux archives num'#130'riques, aux bases de',
    '+donn'#130'es et aux collections en ligne offre de nouvelles possibilit'#130's',
    '+d''analyse. Comprendre et utiliser ces sources avec rigueur scientifique',
    '+reste indispensable pour produire une histoire fiable, critique et',
    '+enrichissante, capable de guider les soci'#130't'#130's dans la r'#130'flexion sur leur',
    '+identit'#130' et leur m'#130'moire collective.',
    'NDerni'#138're mise '#133' jour : Vendredi, le 7 f'#130'vrier 2025',
    'TLa chronologie et p'#130'riodisation',
    'SComprendre la chronologie en histoire',
    'PLa chronologie est l''outil fondamental permettant d''organiser les',
    '+'#130'v'#130'nements du pass'#130' dans l''ordre o'#151' ils se sont produits. Elle fournit un',
    '+cadre temporel indispensable pour relier les faits, identifier leurs',
    '+causes et saisir leurs cons'#130'quences. Sans chronologie, l''histoire ne',
    '+serait qu''un ensemble de fragments sans coh'#130'rence, incapables de produire',
    '+un r'#130'cit intelligible. La datation des '#130'v'#130'nements repose sur l'''#130'tude de',
    '+documents, l''arch'#130'ologie, la numismatique ou encore les sources',
    '+scientifiques comme la dendrochronologie. La chronologie n''est pas qu''une',
    '+simple ligne du temps : elle repr'#130'sente aussi une architecture',
    '+intellectuelle qui permet de structurer la pens'#130'e historique et',
    '+d''interpr'#130'ter les trajectoires humaines.',
    'SLa construction du temps historique',
    'PLe temps historique n''est pas identique au temps physique mesur'#130' par les',
    '+horloges ou le calendrier. Il s''agit d''un temps interpr'#130't'#130', construit '#133,
    '+partir des '#130'v'#130'nements significatifs et des dynamiques sociales. Certains',
    '+'#130'v'#130'nements durent quelques heures, comme une bataille, tandis que d''autres',
    '+couvrent des si'#138'cles, comme la formation d''une civilisation. L''historien',
    '+doit donc articuler des '#130'chelles de temps diff'#130'rentes : le temps court des',
    '+'#130'v'#130'nements, le temps moyen des structures '#130'conomiques et politiques, et le',
    '+temps long des transformations culturelles. Cette multi-temporalit'#130' donne',
    '+au temps historique une profondeur permettant de comprendre la continuit'#130,
    '+et la rupture.',
    'SLes syst'#138'mes de datation et leur '#130'volution',
    'PLes soci'#130't'#130's ont d'#130'velopp'#130' divers syst'#138'mes pour mesurer le temps et dater',
    '+leur histoire. Certains reposent sur des r'#138'gnes politiques, comme les',
    '+'#174'ann'#130'es du roi'#175' dans l'''#144'gypte antique ou l'''#130'poque Heian au Japon. D''autres',
    '+utilisent des rep'#138'res religieux, comme l'''#138're chr'#130'tienne, l''h'#130'gire dans',
    '+l''islam ou la '#138're bouddhiste. La modernit'#130' a progressivement fait '#130'merger',
    '+le calendrier gr'#130'gorien, devenu un standard international, m'#136'me s''il n''est',
    '+pas universel dans la vie culturelle. Chaque syst'#138'me de datation porte une',
    '+vision du monde, une hi'#130'rarchie symbolique et une mani'#138're particuli'#138're',
    '+d''organiser la m'#130'moire collective.',
    'SLa p'#130'riodisation : diviser le pass'#130,
    'PLa p'#130'riodisation consiste '#133' d'#130'couper le temps historique en segments dot'#130's',
    '+de caract'#130'ristiques sp'#130'cifiques. Elle permet de simplifier la complexit'#130,
    '+du pass'#130' en identifiant des phases homog'#138'nes, comme l''Antiquit'#130', le Moyen',
    '+Age ou l'''#130'poque moderne. Ce d'#130'coupage aide '#133' structurer l''enseignement, la',
    '+recherche et la transmission publique de l''histoire. Mais il ne s''agit pas',
    '+d''une r'#130'alit'#130' objective : les p'#130'riodes sont construites a posteriori, par',
    '+des historiens, selon des crit'#138'res politiques, culturels, '#130'conomiques ou',
    '+technologiques. La p'#130'riodisation est donc un outil intellectuel, et non',
    '+une simple description neutre du pass'#130'.',
    'SLes ruptures historiques',
    'PL''une des cl'#130's de la p'#130'riodisation est la notion de rupture : un moment o'#151,
    '+un changement profond bouleverse les structures '#130'tablies. L''invention de',
    '+l'''#130'criture, la chute de l''Empire romain d''Occident, la R'#130'volution',
    '+fran'#135'aise ou la Premi'#138're Guerre mondiale sont utilis'#130's comme marqueurs',
    '+dans de nombreux syst'#138'mes historiques. Mais ces ruptures ne sont jamais',
    '+abruptes pour toutes les r'#130'gions du monde. Par exemple, ce que l''Europe',
    '+appelle le '#174' Moyen Age '#175' n''a aucun sens au Japon ou dans les empires',
    '+africains m'#130'di'#130'vaux. L''historien '#130'tudie donc non seulement quand la',
    '+rupture se produit, mais pour qui et dans quelles conditions.',
    'SLes continuit'#130's et longues dur'#130'es',
    'PA c'#147't'#130' des ruptures, l''historien examine les continuit'#130's, souvent',
    '+invisibles dans un r'#130'cit centr'#130' sur les '#130'v'#130'nements spectaculaires. La',
    '+longue dur'#130'e, concept popularis'#130' par l'''#130'cole des Annales, permet',
    '+d''observer les structures profondes : organisation agraire, religions,',
    '+mentalit'#130's ou dynamiques '#130'conomiques. Ces ph'#130'nom'#138'nes '#130'voluent lentement et',
    '+fa'#135'onnent les soci'#130't'#130's plus durablement que les changements politiques',
    '+ponctuels. Par exemple, la christianisation de l''Europe dura mille ans et',
    '+transforma les syst'#138'mes symboliques autant que les l'#130'gislations. La longue',
    '+dur'#130'e compl'#138'te la vision '#130'v'#130'nementielle et rend la chronologie plus riche',
    '+et plurielle.',
    'SP'#130'riodisation occidentale et eurocentrisme',
    'PLa p'#130'riodisation la plus connue - Antiquit'#130', Moyen Age, Temps modernes et',
    '+'#144'poque contemporaine - refl'#138'te d''abord l''histoire europ'#130'enne. Elle repose',
    '+sur des rep'#138'res culturels propres '#133' l''Occident chr'#130'tien et ne s''applique',
    '+pas naturellement aux civilisations asiatiques, africaines ou',
    '+pr'#130'colombiennes. L''imposition universelle de ce mod'#138'le a longtemps',
    '+invisibilis'#130' d''autres dynamiques historiques : p'#130'riodes de splendeur',
    '+scientifique du monde islamique, cycles de centralisation imp'#130'riale en',
    '+Chine ou syst'#138'mes politiques mayas. La science historique contemporaine',
    '+cherche '#133' d'#130'passer cet eurocentrisme en adoptant des p'#130'riodisations',
    '+multiculturelles ou r'#130'gionales.',
    'SLes enjeux de la p'#130'riodisation',
    'PLa mani'#138're dont une soci'#130't'#130' d'#130'coupe son pass'#130' influence son identit'#130', sa',
    '+m'#130'moire et ses projets politiques. '#144'tablir le d'#130'but d''une p'#130'riode peut',
    '+'#136'tre un geste symbolique : consid'#130'rer 1789 comme '#174' d'#130'but de la modernit'#130' '#175,
    '+revient '#133' exalter une rupture d'#130'mocratique fondatrice. A l''inverse,',
    '+insister sur la continuit'#130' peut servir '#133' l'#130'gitimer une tradition ou un',
    '+pouvoir. Les r'#130'gimes totalitaires manipulent souvent la p'#130'riodisation pour',
    '+cr'#130'er un r'#130'cit h'#130'ro'#139'que ou effacer des '#130'pisodes g'#136'nants. Ainsi, la',
    '+p'#130'riodisation n''est jamais neutre : elle refl'#138'te des valeurs, des tensions',
    '+et des choix historiographiques.',
    'SLa chronologie face aux d'#130'couvertes arch'#130'ologiques',
    'PLes avanc'#130'es scientifiques peuvent bouleverser la chronologie admise. Une',
    '+inscription d'#130'chiffr'#130'e, un fossile dat'#130' par isotopes ou une cit'#130' retrouv'#130'e',
    '+peut d'#130'placer les rep'#138'res temporels d''une civilisation enti'#138're. Par',
    '+exemple, la d'#130'couverte de G'#148'bekli Tepe a remis en question l''id'#130'e selon',
    '+laquelle l''agriculture pr'#130'c'#130'dait la religion monumentale. Ces nouvelles',
    '+donn'#130'es obligent les historiens '#133' ajuster leurs cadres temporels, montrant',
    '+que la chronologie historique n''est pas fig'#130'e. Elle se construit et se',
    '+r'#130#130'value en permanence, au contact de nouvelles sources et m'#130'thodes.',
    'SVers une chronologie globale et connect'#130'e',
    'PL''histoire contemporaine vise '#133' d'#130'passer les chronologies isol'#130'es en',
    '+faveur de r'#130'cits interconnect'#130's. On ne peut plus analyser l''Europe moderne',
    '+sans consid'#130'rer l''Empire ottoman, l''Inde moghole ou les '#130'changes',
    '+atlantiques. Les sciences quantitatives, la cartographie num'#130'rique et les',
    '+bases de donn'#130'es mondiales permettent aujourd''hui de comparer des',
    '+dynamiques '#133' grande '#130'chelle. Cette approche globale enrichit la',
    '+compr'#130'hension des p'#130'riodes historiques en r'#130'v'#130'lant des synchronies',
    '+inattendues ou des influences '#133' distance. La chronologie devient ainsi une',
    '+structure dynamique, ouverte, capable de relier les soci'#130't'#130's humaines '#133,
    '+travers l''espace et le temps.',
    'NDerni'#138're mise '#133' jour : Vendredi, le 7 f'#130'vrier 2025',
    'TLes structures et organisations sociales',
    'PLes structures sociales d'#130'signent les arrangements durables organisant les',
    '+relations entre les individus dans une soci'#130't'#130'. Elles englobent la',
    '+hi'#130'rarchie, la distribution des r'#147'les, les rapports d''autorit'#130' et les',
    '+syst'#138'mes d''appartenance. Dans l''histoire, ces structures ne sont pas',
    '+fig'#130'es : elles '#130'voluent selon les changements technologiques, culturels et',
    '+politiques. Une soci'#130't'#130' esclavagiste, par exemple, fonctionne sur des',
    '+principes radicalement diff'#130'rents d''une soci'#130't'#130' d'#130'mocratique',
    '+contemporaine. '#144'tudier les structures sociales permet ainsi de comprendre',
    '+comment les populations se sont organis'#130'es pour produire, '#130'changer et',
    '+vivre ensemble. L''histoire devient alors un laboratoire de formes sociales',
    '+successives et d''exp'#130'rimentations humaines.',
    'SLes soci'#130't'#130's tribales et l''organisation communautaire',
    'PLes premi'#138'res formes d''organisation humaine reposaient sur des communaut'#130's',
    '+de petite taille, souvent nomades ou semi-nomades. Les groupes tribaux',
    '+fonctionnaient selon des liens de parent'#130', la coop'#130'ration '#130'conomique et la',
    '+transmission orale des savoirs. Le pouvoir y '#130'tait souvent diffus, partag'#130,
    '+entre anciens, chamans, leaders charismatiques et assembl'#130'es. Dans ces',
    '+soci'#130't'#130's, la r'#130'partition des ressources d'#130'pendait du clan ou de la famille',
    '+'#130'largie, et les conflits se r'#130'solvaient par des alliances ou des rituels.',
    '+L''absence d'''#144'tat centralis'#130' ne signifiait pas l''absence d''ordre social,',
    '+mais une forme d''organisation bas'#130'e sur la tradition et l'''#130'quilibre entre',
    '+groupes.',
    'SL'''#144'tat antique et les structures hi'#130'rarchiques',
    'PAvec l''apparition des premi'#138'res cit'#130's-'#144'tats, comme '#133' Sumer, en '#144'gypte ou',
    '+en Chine, les soci'#130't'#130's devinrent plus complexes et hi'#130'rarchis'#130'es. La',
    '+centralisation du pouvoir autour d''un souverain ou d''une '#130'lite permit',
    '+d''organiser la collecte des ressources, l''arm'#130'e et la religion. Les',
    '+classes sociales devinrent clairement identifiables : nobles, pr'#136'tres,',
    '+artisans, paysans et esclaves. Ce mod'#138'le reposait sur une forte',
    '+stratification, justifi'#130'e par la religion ou la tradition divine du',
    '+pouvoir. Les temples et palais ne symbolisaient pas seulement la puissance',
    '+mat'#130'rielle, mais aussi l''ordre social impos'#130' par les '#130'lites dirigeantes.',
    '+La structure sociale antique renfor'#135'ait la stabilit'#130' mais limitait la',
    '+mobilit'#130' individuelle.',
    'SLes soci'#130't'#130's f'#130'odales et la relation de d'#130'pendance',
    'PAu Moyen Age europ'#130'en, le syst'#138'me f'#130'odal introduisit une organisation',
    '+sociale bas'#130'e sur la vassalit'#130' et la propri'#130't'#130' fonci'#138're. Les seigneurs',
    '+accordaient des terres '#133' leurs vassaux en '#130'change de protection et de',
    '+services militaires. Les paysans, majoritairement serfs, travaillaient la',
    '+terre en '#130'change de s'#130'curit'#130' et de droits d''usage. Cette structuration',
    '+cr'#130'ait un r'#130'seau d''obligations verticales, o'#151' la loyaut'#130' primait sur',
    '+l'''#130'galit'#130'. L'''#144'glise influen'#135'ait '#130'galement la soci'#130't'#130' en d'#130'finissant les',
    '+normes morales et en gouvernant une large part de la vie quotidienne. La',
    '+mobilit'#130' sociale y '#130'tait presque inexistante, renfor'#135'ant les fronti'#138'res',
    '+entre les classes.',
    'SLes soci'#130't'#130's urbaines et marchandes',
    'PAvec l''essor du commerce, particuli'#138'rement entre le XIe et le XVIe si'#138'cle,',
    '+de nouvelles organisations '#130'merg'#138'rent. Les villes se transform'#138'rent en',
    '+centres d''activit'#130' '#130'conomique et politique, favorisant la mont'#130'e d''une',
    '+bourgeoisie marchande. Les guildes et corporations r'#130'gulaient les m'#130'tiers,',
    '+contr'#147'laient la formation des artisans et limitaient la concurrence. Cette',
    '+structure sociale reposait moins sur la naissance que sur la richesse, les',
    '+comp'#130'tences et les r'#130'seaux commerciaux. Les cit'#130's marchandes comme Venise',
    '+ou Bruges montr'#138'rent qu''une organisation sociale pouvait s''appuyer sur le',
    '+commerce plut'#147't que sur la noblesse fonci'#138're. L''urbanisation introduisit',
    '+aussi de nouvelles tensions, notamment entre nobles, marchands et classes',
    '+laborieuses.',
    'SLes soci'#130't'#130's industrielles et la classe ouvri'#138're',
    'PLa r'#130'volution industrielle bouleversa profond'#130'ment les structures sociales',
    '+'#133' partir du XVIIIe si'#138'cle. L''usine rempla'#135'a l''atelier, et la relation de',
    '+d'#130'pendance f'#130'odale laissa place au contrat salarial. Une bourgeoisie',
    '+capitaliste '#130'mergea, accumulant le pouvoir '#130'conomique gr'#131'ce '#133,
    '+l''investissement et '#133' la production m'#130'canis'#130'e. Face '#133' elle, une classe',
    '+ouvri'#138're se forma, travaillant dans des conditions souvent p'#130'nibles, sans',
    '+droits sociaux. Cette dualit'#130' engendra conflits, syndicats, mouvements',
    '+ouvriers et th'#130'ories politiques comme le marxisme. Les structures sociales',
    '+modernes naquirent ainsi d''un affrontement entre capital et travail,',
    '+influen'#135'ant radicalement l''histoire contemporaine.',
    'SLes bureaucraties modernes et les administrations publiques',
    'PL''essor de l'''#144'tat moderne entra'#140'na une rationalisation des organisations',
    '+sociales. Les administrations centralis'#130'es, les syst'#138'mes '#130'ducatifs, les',
    '+corps militaires et les services civils devinrent des piliers de la',
    '+gouvernance. Cette bureaucratisation repose sur la hi'#130'rarchie, la',
    '+sp'#130'cialisation des t'#131'ches et l''impersonnalit'#130'. Elle garantit une forme de',
    '+stabilit'#130', mais peut aussi engendrer rigidit'#130' et exclusion. L'''#130'cole, par',
    '+exemple, socialise les individus selon les valeurs reconnues par l'''#144'tat,',
    '+participant '#133' la reproduction des structures sociales. L'''#144'tat-providence,',
    '+apparu au XXe si'#138'cle, r'#130'organisa les relations entre citoyens et',
    '+institutions en redistribuant la richesse et en garantissant des droits',
    '+sociaux.',
    'SLes mod'#138'les communautaires et coop'#130'ratifs',
    'PA c'#147't'#130' des structures dominantes, l''histoire regorge d''exp'#130'riences',
    '+alternatives o'#151' la solidarit'#130' prime sur la hi'#130'rarchie. Les coop'#130'ratives',
    '+ouvri'#138'res, les kolkhozes sovi'#130'tiques ou les communaut'#130's utopistes du XIXe',
    '+si'#138'cle tent'#138'rent de r'#130'inventer l''organisation sociale. Leur principe',
    '+repose sur la propri'#130't'#130' collective, la gestion participative et la',
    '+r'#130'duction des in'#130'galit'#130's. Certaines de ces organisations r'#130'ussirent',
    '+ponctuellement, d''autres '#130'chou'#138'rent faute de ressources ou en raison',
    '+d''oppositions politiques. Elles montrent n'#130'anmoins que la structure',
    '+sociale n''est pas un destin fig'#130', mais un espace de cr'#130'ativit'#130' humaine.',
    '+L''histoire sociale devient alors un catalogue d''exp'#130'riences',
    '+institutionnelles, plus ou moins durables.',
    'SLes structures familiales et leurs transformations',
    'PLa famille constitue un '#130'l'#130'ment fondamental des organisations sociales.',
    '+Son r'#147'le varie selon les soci'#130't'#130's : cellule nucl'#130'aire en Occident, famille',
    '+'#130'largie dans de nombreuses cultures africaines ou asiatiques. L''histoire',
    '+montre que la famille n''est pas un invariant, mais un syst'#138'me adaptable '#133,
    '+l'''#130'conomie, aux lois et aux normes culturelles. Par exemple,',
    '+l''industrialisation r'#130'duisit le r'#147'le de la famille dans la transmission',
    '+professionnelle, au profit de l'''#130'cole et de l''entreprise. Les',
    '+transformations du travail f'#130'minin, la contraception ou l''individualisme',
    '+lib'#130'ral modifi'#138'rent profond'#130'ment les mod'#138'les familiaux au XXe si'#138'cle. Les',
    '+structures sociales se r'#130'organisent ainsi autour de nouvelles formes de',
    '+parent'#130' et de filiation.',
    'SVers des organisations sociales globalis'#130'es',
    'PAujourd''hui, la mondialisation interconnecte les soci'#130't'#130's et remet en',
    '+question les structures sociales traditionnelles. Les r'#130'seaux num'#130'riques',
    '+cr'#130'ent des communaut'#130's virtuelles, des mouvements transnationaux et de',
    '+nouvelles hi'#130'rarchies d''influence. Les organisations internationales, ONG',
    '+et multinationales repr'#130'sentent des acteurs sociaux qui d'#130'passent les',
    '+'#144'tats. Les soci'#130't'#130's contemporaines combinent ainsi des structures',
    '+anciennes - classes, institutions - et des formes nouvelles - plateformes,',
    '+r'#130'seaux, groupes identitaires. L''historien analyse ces transformations',
    '+pour comprendre comment le pouvoir, la culture et l'''#130'conomie redessinent',
    '+l''organisation humaine. L''histoire n'''#130'tudie plus seulement les royaumes ou',
    '+les empires, mais aussi la soci'#130't'#130' mondiale en devenir.',
    'NDerni'#138're mise '#133' jour : Vendredi, le 7 f'#130'vrier 2025',
    'TLes causes et cons'#130'quences',
    'PL''histoire, en tant que discipline, ne se limite pas '#133' la description',
    '+d'''#130'v'#130'nements, mais cherche '#133' comprendre les relations de cause '#133' effet qui',
    '+les relient. Un '#130'v'#130'nement n''est jamais isol'#130' : il na'#140't d''un ensemble de',
    '+conditions '#130'conomiques, sociales, culturelles et politiques. Les',
    '+historiens analysent ces facteurs en croisant les sources, en identifiant',
    '+les motivations des acteurs et en '#130'valuant les contraintes structurelles.',
    '+Cette d'#130'marche permet d'''#130'viter une vision simpliste, o'#151' une cause unique',
    '+expliquerait un ph'#130'nom'#138'ne complexe. La causalit'#130' historique implique',
    '+souvent des cha'#140'nes d'''#130'v'#130'nements '#133' long terme, avec des effets directs et',
    '+indirects. Comprendre les causes et cons'#130'quences aide donc '#133' d'#130'coder la',
    '+logique des soci'#130't'#130's humaines et leurs dynamiques de transformation.',
    'SLes causes '#130'conomiques : moteurs silencieux du changement',
    'PDe nombreuses transformations historiques ont des origines '#130'conomiques,',
    '+parfois invisibles pour leurs contemporains. Les syst'#138'mes de production,',
    '+la distribution des richesses et les innovations technologiques modifient',
    '+la mani'#138're dont les soci'#130't'#130's fonctionnent. La r'#130'volution industrielle, par',
    '+exemple, fut catalys'#130'e par l''am'#130'lioration des machines et la disponibilit'#130,
    '+de capitaux, entra'#140'nant la migration vers les villes et l''essor d''une',
    '+nouvelle classe ouvri'#138're. Les crises '#130'conomiques, comme celle de 1929, ont',
    '+'#130'galement des effets profonds, provoquant ch'#147'mage, instabilit'#130' politique',
    '+et radicalisation des soci'#130't'#130's. Les causes '#130'conomiques agissent rarement',
    '+seules, mais elles fa'#135'onnent les conditions mat'#130'rielles qui rendent',
    '+possible ou impossible certaines '#130'volutions historiques.',
    'SLes causes politiques : conflits et d'#130'cisions',
    'PLes structures politiques et les d'#130'cisions des gouvernements jouent un',
    '+r'#147'le d'#130'terminant dans l'''#130'volution historique. Les r'#130'volutions, les guerres',
    '+ou les r'#130'formes institutionnelles sont souvent d'#130'clench'#130'es par des',
    '+injustices per'#135'ues, des rivalit'#130's de pouvoir ou des crises de l'#130'gitimit'#130'.',
    '+La R'#130'volution fran'#135'aise '#130'clata en raison de tensions fiscales, de',
    '+l''in'#130'galit'#130' sociale et d''un sentiment g'#130'n'#130'ralis'#130' d''injustice. Les',
    '+dirigeants, par leurs choix, peuvent att'#130'nuer ou amplifier ces tensions :',
    '+une mauvaise gestion, une r'#130'forme mal adapt'#130'e ou une politique autoritaire',
    '+peuvent pr'#130'cipiter un conflit. Les causes politiques d'#130'montrent ainsi que',
    '+les d'#130'cisions humaines, individuelles ou collectives, fa'#135'onnent',
    '+directement le destin des soci'#130't'#130's.',
    'SLes causes sociales et culturelles',
    'PL''histoire est aussi guid'#130'e par les croyances, les mentalit'#130's et les',
    '+valeurs partag'#130'es. Les mouvements sociaux, tels que l''abolitionnisme ou le',
    '+f'#130'minisme, trouvent leurs racines dans des transformations des',
    '+sensibilit'#130's collectives. Parfois, les id'#130'es religieuses ou philosophiques',
    '+bouleversent l''ordre '#130'tabli : la R'#130'forme protestante en Europe d'#130'coule',
    '+autant d''un contexte th'#130'ologique que d''un besoin de r'#130'organiser l''autorit'#130,
    '+politique et spirituelle. Les normes culturelles influencent la fa'#135'on dont',
    '+les soci'#130't'#130's per'#135'oivent la justice, la guerre ou l''innovation. Ces causes',
    '+montrent que les changements historiques ne sont pas seulement mat'#130'riels,',
    '+mais reposent aussi sur l'''#130'nergie symbolique et id'#130'ologique des peuples.',
    'SLes cons'#130'quences imm'#130'diates : impacts visibles et rapides',
    'PLorsqu''un '#130'v'#130'nement historique se produit, ses cons'#130'quences imm'#130'diates',
    '+peuvent '#136'tre spectaculaires et brutales. Une r'#130'volution renverse un',
    '+gouvernement, une invasion modifie des fronti'#138'res, une pand'#130'mie entra'#140'ne',
    '+des pertes humaines massives. Les populations r'#130'agissent souvent dans',
    '+l''urgence : mouvements de migration, effondrement '#130'conomique,',
    '+r'#130'organisation du pouvoir ou apparition de nouveaux groupes influents. Ces',
    '+cons'#130'quences directes sont g'#130'n'#130'ralement faciles '#133' identifier et',
    '+constituent le cour du r'#130'cit historique classique. Toutefois, leur',
    '+importance ne peut '#136'tre comprise qu''en lien avec les transformations plus',
    '+lentes et profondes qu''elles d'#130'clenchent. L''histoire montre que l''impact',
    '+imm'#130'diat n''est souvent que le premier chapitre d''un processus de longue',
    '+dur'#130'e.',
    'SLes cons'#130'quences structurelles : transformations durables',
    'PCertaines cons'#130'quences historiques ne se manifestent qu''apr'#138's plusieurs',
    '+d'#130'cennies. Par exemple, l''industrialisation ne s''est pas seulement',
    '+traduite par un changement technique, mais aussi par la cr'#130'ation d''un',
    '+nouveau mod'#138'le social, urbain et politique. Les guerres mondiales ont',
    '+conduit '#133' la d'#130'colonisation, '#133' l''apparition d''institutions internationales',
    '+et '#133' une reconfiguration compl'#138'te des rapports de force mondiaux. La',
    '+modernisation agricole, dans certains pays, a provoqu'#130' un exode rural',
    '+massif et une recomposition de la famille. Ces cons'#130'quences structurelles',
    '+modifient profond'#130'ment l''organisation des soci'#130't'#130's, souvent de mani'#138're',
    '+irr'#130'versible. Elles montrent que l''histoire est un mouvement accumulatif,',
    '+o'#151' les effets se construisent avec le temps.',
    'SLes cons'#130'quences inattendues et paradoxales',
    'PUne caract'#130'ristique fascinante des processus historiques est la pr'#130'sence',
    '+de cons'#130'quences impr'#130'vues. Les acteurs historiques agissent souvent avec',
    '+des objectifs pr'#130'cis, mais leurs d'#130'cisions engendrent parfois des effets',
    '+oppos'#130's. La colonisation, con'#135'ue pour exploiter des ressources, a favoris'#130,
    '+paradoxalement l'''#130'mergence de nationalismes puissants conduisant '#133,
    '+l''ind'#130'pendance. L''invention de l''imprimerie, destin'#130'e au d'#130'part '#133' diffuser',
    '+des textes religieux, a produit une d'#130'mocratisation du savoir qui a',
    '+affaibli l''autorit'#130' de l'''#144'glise. Ces paradoxes rappellent que l''histoire',
    '+'#130'chappe au contr'#147'le total de ceux qui la font. Les cons'#130'quences',
    '+inattendues obligent l''historien '#133' adopter une analyse prudente,',
    '+multifactorielle et ouverte.',
    'SLa causalit'#130' multiple et l''interaction des facteurs',
    'PRarement un '#130'v'#130'nement historique a une cause unique. La recherche moderne',
    '+insiste sur l''interd'#130'pendance des dimensions '#130'conomiques, politiques,',
    '+sociales, culturelles et g'#130'ographiques. Par exemple, l''effondrement de',
    '+l''Empire romain ne peut '#136'tre attribu'#130' seulement aux invasions barbares :',
    '+il r'#130'sulte aussi de crises fiscales, de corruption administrative,',
    '+d''instabilit'#130' militaire et de transformations culturelles. De m'#136'me, les',
    '+r'#130'volutions modernes sont souvent d'#130'clench'#130'es par un ensemble de',
    '+frustrations sociales cumul'#130'es plut'#147't que par un fait isol'#130'. La causalit'#130,
    '+historique ressemble '#133' une toile d''interactions, o'#151' chaque fil renforce ou',
    '+affaiblit l''ensemble. Cette vision nuance les interpr'#130'tations simplistes',
    '+et enrichit la compr'#130'hension des soci'#130't'#130's humaines.',
    'SLe r'#147'le des individus et des groupes',
    'PLes causes historiques peuvent '#136'tre influenc'#130'es par des personnalit'#130's',
    '+exceptionnelles, mais aussi par des mouvements collectifs. Un chef',
    '+militaire ou un dirigeant politique peut acc'#130'l'#130'rer un processus d'#130'j'#133' en',
    '+marche, mais il ne l''invente pas ex nihilo. Les grandes r'#130'formes sont',
    '+souvent le fruit d''alliances sociales, de mobilisations populaires ou de',
    '+revendications locales. L''histoire sociale, par exemple, montre comment',
    '+les travailleurs, les esclaves ou les minorit'#130's ont contribu'#130' '#133,
    '+transformer les institutions. Les causes humaines sont donc '#133' la fois',
    '+individuelles et collectives, combinant initiatives personnelles et forces',
    '+structurelles. Les cons'#130'quences, quant '#133' elles, touchent souvent des',
    '+populations enti'#138'res bien au-del'#133' des intentions initiales.',
    'SApprendre du pass'#130' pour anticiper l''avenir',
    'PL'''#130'tude des causes et cons'#130'quences historiques ne sert pas uniquement '#133,
    '+comprendre le pass'#130' : elle '#130'claire le pr'#130'sent et aide '#133' anticiper le',
    '+futur. Les soci'#130't'#130's analysent leurs erreurs, leurs crises et leurs',
    '+r'#130'ussites pour orienter leurs politiques et leurs institutions. Comprendre',
    '+pourquoi une soci'#130't'#130' s''effondre peut pr'#130'venir la r'#130'p'#130'tition d''erreurs',
    '+similaires, comme l''instabilit'#130' '#130'conomique ou la fragmentation sociale.',
    '+L''histoire ne donne pas de certitudes, mais elle offre des mod'#138'les, des',
    '+tendances et des enseignements. En cultivant cette vision analytique,',
    '+l'''#136'tre humain d'#130'veloppe un sens critique et une conscience temporelle qui',
    '+lui permettent de mieux naviguer dans les transformations de son '#130'poque.',
    'NDerni'#138're mise '#133' jour : Vendredi, le 7 f'#130'vrier 2025',
    'TLes changements et continuit'#130's',
    'SComprendre le concept de changement historique',
    'PL'''#130'tude des changements historiques vise '#133' rendre visible la',
    '+transformation des soci'#130't'#130's au fil du temps. Ce concept permet de saisir',
    '+comment les institutions, les mentalit'#130's, les technologies ou les',
    '+structures sociales se modifient. Les historiens identifient des mutations',
    '+lentes, parfois invisibles '#133' l'''#130'chelle d''une vie humaine, et d''autres',
    '+brusques, d'#130'clench'#130'es par des crises, des r'#130'volutions ou des innovations',
    '+majeures. Le changement peut '#136'tre progressif, lorsqu''une '#130'volution',
    '+accumulative produit un nouvel '#130'tat social, ou radical lorsqu''un '#130'v'#130'nement',
    '+rompt avec le pass'#130'. L''objectif scientifique est de d'#130'terminer les forces',
    '+responsables de ces transformations : '#130'conomiques, politiques,',
    '+culturelles, d'#130'mographiques ou naturelles. Comprendre le changement',
    '+implique aussi de saisir comment il est ressenti, interpr'#130't'#130', accept'#130' ou',
    '+rejet'#130' par les individus concern'#130's. C''est une cl'#130' essentielle pour',
    '+analyser la dynamique des civilisations.',
    'SLa continuit'#130' : ce qui persiste malgr'#130' le temps',
    'PFace au changement, la continuit'#130' repr'#130'sente les '#130'l'#130'ments qui demeurent',
    '+stables '#133' travers l''histoire. Ces '#130'l'#130'ments peuvent '#136'tre des traditions,',
    '+des institutions, des structures de pouvoir ou des formes de pens'#130'e. La',
    '+continuit'#130' ne signifie pas l''immobilisme, mais plut'#147't la capacit'#130' d''un',
    '+syst'#138'me '#133' absorber les transformations sans perdre sa structure',
    '+fondamentale. Par exemple, certaines pratiques religieuses perdurent',
    '+pendant des si'#138'cles malgr'#130' de grandes modifications politiques ou',
    '+technologiques. Les historiens s''int'#130'ressent '#133' ces invariants car ils',
    '+permettent de comprendre comment les soci'#130't'#130's maintiennent leur coh'#130'sion',
    '+et leur identit'#130'. La continuit'#130' peut '#130'galement '#136'tre une strat'#130'gie de',
    '+conservation, car les '#130'lites ou les communaut'#130's cherchent '#133' pr'#130'server ce',
    '+qui est per'#135'u comme avantageux ou sacr'#130'. Ainsi, elle constitue la toile de',
    '+fond sur laquelle les changements s''inscrivent.',
    'SLes cycles historiques : alternance entre ruptures et stabilit'#130,
    'PL''analyse des cycles historiques met en '#130'vidence la succession de phases',
    '+d''expansion et de d'#130'clin, de r'#130'formes et de durcissements, de prosp'#130'rit'#130,
    '+et de crise. Dans l''histoire '#130'conomique, on observe souvent des p'#130'riodes',
    '+d''essor suivies de ralentissement ou de r'#130'cession. Dans le domaine',
    '+politique, les r'#130'gimes alternent entre autoritarisme et ouverture',
    '+d'#130'mocratique. Ces cycles ne sont pas m'#130'caniques, mais ils permettent de',
    '+structurer l''interpr'#130'tation des ph'#130'nom'#138'nes. Les historiens utilisent',
    '+'#130'galement des concepts comme les '#174' longs dur'#130'es '#175' de Fernand Braudel, qui',
    '+analysent les structures profondes et lentes de la soci'#130't'#130'. Les cycles ne',
    '+signifient pas r'#130'p'#130'tition identique, mais r'#130'currence de tensions',
    '+fondamentales : s'#130'curit'#130' vs libert'#130', tradition vs innovation,',
    '+centralisation vs fragmentation. Ces dynamiques fa'#135'onnent l''histoire sur',
    '+des p'#130'riodes '#130'tendues.',
    'SLes moteurs du changement : innovations et d'#130'couvertes',
    'PLes innovations technologiques constituent un moteur majeur de',
    '+transformation historique. L''invention de l'''#130'criture a modifi'#130,
    '+l''organisation administrative et culturelle des civilisations anciennes.',
    '+La cr'#130'ation de l''imprimerie a boulevers'#130' la diffusion des id'#130'es,',
    '+favorisant la R'#130'forme et les Lumi'#138'res. Plus r'#130'cemment, l''informatique et',
    '+Internet ont remodel'#130' les relations '#130'conomiques, sociales et',
    '+g'#130'opolitiques. Les d'#130'couvertes m'#130'dicales, comme la vaccination, ont',
    '+transform'#130' les structures d'#130'mographiques et la gestion des populations.',
    '+Les historiens analysent comment la technologie redistribue le pouvoir,',
    '+modifie les rapports entre citoyens et '#144'tat, et influence les formes de',
    '+production. Une innovation n''agit cependant pas de mani'#138're uniforme : elle',
    '+peut provoquer des r'#130'sistances, des conflits ou des r'#130'organisations',
    '+impr'#130'vues. Elle constitue une rupture qui se combine avec des continuit'#130's',
    '+h'#130'rit'#130'es.',
    'SLes crises comme acc'#130'l'#130'rateurs de transformation',
    'PLes crises - guerres, famines, pand'#130'mies, effondrements politiques -',
    '+agissent souvent comme catalyseurs du changement. Elles r'#130'v'#138'lent les',
    '+faiblesses d''un syst'#138'me et poussent les soci'#130't'#130's '#133' se r'#130'organiser. Par',
    '+exemple, la grande peste du XIVe si'#138'cle a boulevers'#130' les structures',
    '+'#130'conomiques en Europe, favorisant l''augmentation des salaires et la',
    '+r'#130'vision des hi'#130'rarchies sociales. Les guerres mondiales du XX? si'#138'cle ont',
    '+acc'#130'l'#130'r'#130' la modernisation industrielle, la cr'#130'ation d''organismes',
    '+internationaux et la reconnaissance des droits sociaux. Les crises ne',
    '+cr'#130'ent pas toujours des ruptures imm'#130'diates, mais leur effet cumulatif',
    '+peut transformer durablement les institutions et les mentalit'#130's. Elles',
    '+constituent un moment d''instabilit'#130' qui met en tension changement et',
    '+continuit'#130'. Les historiens '#130'tudient donc les crises comme des fen'#136'tres',
    '+temporelles r'#130'v'#130'latrices de forces profondes.',
    'SLes r'#130'sistances au changement',
    'PToute transformation historique g'#130'n'#138're des r'#130'sistances. Les acteurs',
    '+sociaux, qu''il s''agisse de groupes politiques, de corporations',
    '+professionnelles ou de communaut'#130's religieuses, cherchent '#133' prot'#130'ger leurs',
    '+int'#130'r'#136'ts. Ainsi, la R'#130'volution industrielle a provoqu'#130' des mouvements de',
    '+protestation, allant du luddisme (destruction de machines) aux r'#130'voltes',
    '+ouvri'#138'res. Le conservatisme politique ou culturel peut '#130'galement retarder',
    '+ou limiter la port'#130'e des mutations sociales. Les r'#130'sistances r'#130'v'#138'lent que',
    '+l''histoire n''est pas une progression lin'#130'aire : elle est une n'#130'gociation',
    '+permanente entre tendances oppos'#130'es. Comprendre ces r'#130'sistances est',
    '+crucial pour '#130'tudier les continuit'#130's, car elles expliquent pourquoi',
    '+certaines structures survivent malgr'#130' des forces de changement. Les',
    '+historiens analysent les strat'#130'gies discursives, institutionnelles et',
    '+symboliques mobilis'#130'es par les d'#130'fenseurs du statu quo.',
    'SLa lenteur du changement culturel',
    'PLe changement culturel diff'#138're du changement politique ou technologique',
    '+par sa temporalit'#130' plus '#130'tendue. Les valeurs, les croyances, les syst'#138'mes',
    '+'#130'ducatifs et les repr'#130'sentations collectives '#130'voluent rarement du jour au',
    '+lendemain. Par exemple, la s'#130'cularisation en Europe s''est produite sur',
    '+plusieurs si'#138'cles, depuis la Renaissance jusqu'''#133' l'''#130'poque contemporaine.',
    '+Les normes li'#130'es au genre, au travail ou '#133' la famille montrent une',
    '+persistance '#130'tonnante, m'#136'me en face de bouleversements '#130'conomiques',
    '+majeurs. Les historiens observent comment les mentalit'#130's se transforment '#133,
    '+travers l''art, la litt'#130'rature, l'''#130'ducation ou les pratiques quotidiennes.',
    '+La continuit'#130' culturelle peut donc masquer des mutations profondes,',
    '+progressives et insensibles '#133' court terme. Cette lenteur explique pourquoi',
    '+certaines r'#130'volutions politiques '#130'chouent '#133' modifier durablement les',
    '+comportements sociaux.',
    'SLe r'#147'le des structures '#130'conomiques',
    'PLes structures '#130'conomiques imposent des contraintes et des opportunit'#130's',
    '+qui influencent la dynamique historique. Un syst'#138'me agricole peut perdurer',
    '+pendant des si'#138'cles tant que les ressources demeurent disponibles, mais',
    '+s''effondrer lorsque la d'#130'mographie ou le climat change. Le passage du',
    '+f'#130'odalisme au capitalisme illustre comment un mode de production peut se',
    '+transformer progressivement, en red'#130'finissant les relations sociales et',
    '+politiques. Les continuit'#130's '#130'conomiques servent souvent de squelette aux',
    '+soci'#130't'#130's, car elles d'#130'terminent les circuits de richesse et les rapports',
    '+de d'#130'pendance. Cependant, les bouleversements - crises financi'#138'res,',
    '+innovations industrielles, mondialisation - peuvent acc'#130'l'#130'rer la mutation',
    '+des structures. Les historiens analysent l'''#130'conomie comme un terrain de',
    '+tensions entre stabilisation et rupture, o'#151' le changement est souvent',
    '+pragmatique plut'#147't qu''id'#130'ologique.',
    'SLes continuit'#130's institutionnelles',
    'PLes institutions - '#144'tat, '#144'glise, syst'#138'mes juridiques - constituent des',
    '+axes de stabilit'#130' dans l''histoire. Elles encadrent la vie sociale,',
    '+imposent des normes et fa'#135'onnent l''identit'#130' collective. M'#136'me lorsqu''elles',
    '+subissent des r'#130'formes, elles pr'#130'servent souvent leurs fonctions',
    '+centrales. Par exemple, la monarchie absolue a '#130'volu'#130' vers la monarchie',
    '+constitutionnelle ou la r'#130'publique, mais l''id'#130'e d''autorit'#130' politique',
    '+centralis'#130'e persiste. Les institutions se maintiennent car elles',
    '+produisent une l'#130'gitimit'#130' : elles sont per'#135'ues comme n'#130'cessaires,',
    '+naturelles ou protectrices. Les historiens '#130'tudient les m'#130'canismes de',
    '+reproduction institutionnelle, comme la bureaucratie, la m'#130'moire',
    '+collective ou les traditions juridiques. La continuit'#130' institutionnelle',
    '+n''exclut pas le changement, mais celui-ci s''inscrit alors dans un cadre',
    '+contr'#147'l'#130' et gradu'#130'.',
    'SR'#130'flexion m'#130'thodologique : articuler changement et continuit'#130,
    'PDans la pratique scientifique, l''historien ne s'#130'pare pas le changement de',
    '+la continuit'#130' : il observe leur interaction. Une soci'#130't'#130' change toujours '#133,
    '+partir de ce qu''elle est, et non dans un vide abstrait. Les',
    '+transformations sont filtr'#130'es par des structures qui persistent et par les',
    '+repr'#130'sentations h'#130'rit'#130'es. C''est pourquoi l'''#130'tude historique exige une',
    '+m'#130'thode comparative, un regard sur la longue dur'#130'e et l''analyse des',
    '+contextes. La relation entre rupture et inertie d'#130'pend des acteurs, des',
    '+institutions, des ressources et des id'#130'es disponibles. Articuler ces deux',
    '+notions permet de comprendre les transitions plut'#147't que de les r'#130'duire '#133,
    '+des '#130'v'#130'nements isol'#130's. L''historien devient alors un analyste des',
    '+trajectoires collectives, capable de d'#130'crire comment les soci'#130't'#130's se',
    '+r'#130'inventent en s''appuyant sur leur pass'#130'.',
    'NDerni'#138're mise '#133' jour : Vendredi, le 7 f'#130'vrier 2025',
    'TLes interactions culturelles et '#130'changes',
    'PL''histoire ne se limite pas '#133' l'''#130'tude des soci'#130't'#130's isol'#130'es, mais aussi aux',
    '+relations multiples qu''elles tissent entre elles. Les interactions',
    '+culturelles d'#130'signent les influences r'#130'ciproques entre peuples,',
    '+civilisations, traditions et syst'#138'mes de pens'#130'e. Elles peuvent provenir de',
    '+migrations, de conqu'#136'tes, de commerce ou de simples contacts',
    '+diplomatiques. A travers ces '#130'changes, les soci'#130't'#130's adoptent, modifient ou',
    '+rejettent des '#130'l'#130'ments provenant d''autres cultures. Les historiens',
    '+analysent ces processus afin de comprendre comment les identit'#130's',
    '+collectives '#130'voluent. L''interaction culturelle n''est jamais un processus',
    '+neutre : elle transforme '#133' la fois les acteurs recevant et ceux qui',
    '+transmettent. Elle constitue l''un des moteurs fondamentaux de l''histoire',
    '+humaine.',
    'SLe r'#147'le des routes commerciales dans les '#130'changes culturels',
    'PLes routes commerciales ont '#130't'#130' des vecteurs majeurs d'''#130'changes culturels.',
    '+L''exemple le plus connu est la route de la soie, qui reliait la Chine,',
    '+l''Asie centrale, le Moyen-Orient et l''Europe. Les marchands ne se',
    '+contentaient pas de transporter des produits physiques : ils v'#130'hiculent',
    '+id'#130'es, technologies, croyances et modes de vie. Les tissus, les '#130'pices ou',
    '+les m'#130'taux pr'#130'cieux devenaient ainsi les supports d''un dialogue',
    '+intercivilisationnel. Les interactions commerciales favorisent',
    '+l''hybridation culturelle : l''architecture, la cuisine, l''artisanat ou la',
    '+religion se m'#130'langent et se transforment. Les centres urbains situ'#130's aux',
    '+carrefours commerciaux sont souvent des lieux de cosmopolitisme, o'#151,
    '+diverses communaut'#130's cohabitent. Les historiens voient dans ces r'#130'seaux',
    '+marchands une force structurante de la mondialisation avant l'''#130'poque',
    '+moderne.',
    'SColonisation et diffusion culturelle',
    'PLa colonisation repr'#130'sente une forme particuli'#138're d''interaction',
    '+culturelle, marqu'#130'e par l''asym'#130'trie et la contrainte. Les puissances',
    '+coloniales imposaient leur langue, leur religion et leur organisation',
    '+politique aux peuples soumis. Cependant, la domination n''a jamais emp'#136'ch'#130,
    '+les '#130'changes r'#130'ciproques : les colonis'#130's ont '#130'galement influenc'#130' les',
    '+colonisateurs. La culture m'#130'tisse des Am'#130'riques illustre ce ph'#130'nom'#138'ne,',
    '+m'#130'lange entre traditions autochtones, h'#130'ritages africains et apports',
    '+europ'#130'ens. Les colonisations ont '#130'galement servi de tremplins '#133' la',
    '+diffusion de technologies, de plantes, de pratiques agricoles et de modes',
    '+de consommation. Les historiens '#130'tudient ces circulations non seulement en',
    '+termes de violence ou de domination, mais aussi en termes de',
    '+r'#130'appropriation culturelle. Les colonies ont ainsi produit des identit'#130's',
    '+in'#130'dites.',
    'SLes diasporas comme vecteurs d'''#130'changes',
    'PLes diasporas jouent un r'#147'le fondamental dans la transmission culturelle.',
    '+Migrant souvent pour des raisons '#130'conomiques, politiques ou religieuses,',
    '+elles emportent avec elles leurs traditions culinaires, linguistiques,',
    '+artistiques ou religieuses. La diaspora juive, par exemple, a fa'#135'onn'#130,
    '+l''histoire m'#130'diterran'#130'enne par ses r'#130'seaux marchands et intellectuels. De',
    '+m'#136'me, les diasporas italiennes, irlandaises ou chinoises ont transform'#130,
    '+les identit'#130's nationales dans les pays d''accueil, comme aux '#144'tats-Unis ou',
    '+en Am'#130'rique latine. Les historiens s''int'#130'ressent '#133' la mani'#138're dont les',
    '+communaut'#130's diasporiques maintiennent leurs coutumes tout en s''adaptant',
    '+aux soci'#130't'#130's r'#130'ceptrices. Leur existence montre que la culture est un',
    '+patrimoine mobile, capable de se r'#130'inventer '#133' travers le d'#130'placement',
    '+humain. Elles cr'#130'ent ainsi des zones d'''#130'changes durables entre les',
    '+continents.',
    'SLes '#130'changes religieux et leurs transformations',
    'PLes religions constituent l''un des vecteurs majeurs d''interaction',
    '+culturelle. Les missionnaires, les p'#138'lerinages et les r'#130'seaux spirituels',
    '+favorisent la circulation des croyances et des pratiques. Le bouddhisme,',
    '+diffus'#130' depuis l''Inde vers la Chine, la Cor'#130'e et le Japon, s''est',
    '+transform'#130' '#133' chaque '#130'tape, int'#130'grant des '#130'l'#130'ments locaux. Le christianisme',
    '+a connu des processus similaires, passant du monde m'#130'diterran'#130'en '#133,
    '+l''Europe du Nord, puis aux Am'#130'riques et '#133' l''Afrique. Les historiens',
    '+observent que les religions ne se propagent pas de mani'#138're uniforme :',
    '+elles s''adaptent aux langues, aux structures sociales ou aux rituels',
    '+r'#130'gionaux. L''interaction religieuse g'#130'n'#138're parfois des tensions, mais',
    '+aussi des formes syncr'#130'tiques '#130'tonnantes, comme le vodou ha'#139'tien ou le',
    '+santer'#161'a cubain. La spiritualit'#130' devient alors un espace de rencontre',
    '+culturelle.',
    'SL''art comme langage interculturel',
    'PL''art est l''un des domaines o'#151' l''interaction culturelle se manifeste le',
    '+plus profond'#130'ment. Les styles artistiques s''enrichissent par l''emprunt,',
    '+l''imitation ou la fusion de traditions diff'#130'rentes. L''art islamique, par',
    '+exemple, combine des influences persanes, byzantines et arabes, donnant',
    '+naissance '#133' un langage visuel unique. Les musiciens, peintres ou artisans',
    '+adoptent des motifs '#130'trangers pour cr'#130'er de nouvelles formes, parfois',
    '+r'#130'volutionnaires dans leur soci'#130't'#130' d''origine. L''art voyage aussi par le',
    '+biais des '#130'changes diplomatiques, des cadeaux de cour ou des collections',
    '+priv'#130'es. Les historiens analysent ces flux esth'#130'tiques pour comprendre',
    '+comment les soci'#130't'#130's expriment et transforment leur vision du monde.',
    '+L''interaction artistique illustre la cr'#130'ativit'#130' humaine comme r'#130'ponse '#133' la',
    '+diversit'#130' culturelle.',
    'SLes langues et leur contact historique',
    'PLe contact entre langues est un champ d'''#130'tude essentiel pour comprendre',
    '+les interactions culturelles. Les emprunts lexicaux t'#130'moignent de la',
    '+circulation des id'#130'es et des objets. Par exemple, le fran'#135'ais m'#130'di'#130'val a',
    '+int'#130'gr'#130' des mots arabes '#133' travers les '#130'changes commerciaux et',
    '+scientifiques, comme '#174' alg'#138'bre '#175' ou '#174' z'#130'ro '#175'. Les langues peuvent',
    '+'#130'galement se m'#130'langer, donnant naissance '#133' des cr'#130'oles ou pidgins, comme',
    '+ceux issus des soci'#130't'#130's coloniales ou maritimes. Les conqu'#136'tes, comme',
    '+celle de l''Empire romain, diffusent une langue dominante qui remod'#138'le les',
    '+pratiques administratives et sociales. Les historiens travaillent souvent',
    '+avec les linguistes pour reconstituer les trajectoires culturelles par la',
    '+comparaison des vocabulaires. Le multilinguisme devient alors une trace',
    '+concr'#138'te de l''histoire des '#130'changes.',
    'SLa circulation des connaissances scientifiques',
    'PLes interactions culturelles jouent un r'#147'le majeur dans l'''#130'volution des',
    '+savoirs. Les textes philosophiques grecs ont '#130't'#130' conserv'#130's, traduits et',
    '+comment'#130's par les savants arabes, puis r'#130'introduits en Europe au Moyen',
    '+Age. Les math'#130'matiques indiennes, comme la num'#130'ration d'#130'cimale, ont '#130't'#130,
    '+diffus'#130'es par des '#130'changes commerciaux et intellectuels. La diffusion',
    '+scientifique ne se produit pas seulement dans les centres imp'#130'riaux : elle',
    '+circule entre monast'#138'res, universit'#130's, caravans'#130'rails ou ports lointains.',
    '+Les historiens examinent comment chaque soci'#130't'#130' r'#130'interpr'#138'te les savoirs',
    '+re'#135'us selon ses besoins et sa tradition intellectuelle. La science',
    '+appara'#140't alors comme une organisation collective, traversant les',
    '+fronti'#138'res et enrichie de multiples contributions. Le progr'#138's scientifique',
    '+est donc intrins'#138'quement interculturel.',
    'SLes rapports de pouvoir dans les '#130'changes',
    'PLes interactions culturelles ne sont pas toujours '#130'quilibr'#130'es. Certains',
    '+'#130'changes se d'#130'roulent dans un contexte de domination '#130'conomique, militaire',
    '+ou politique. Une culture dominante peut imposer ses normes, ses',
    '+repr'#130'sentations et ses institutions, comme l''a fait l''Europe coloniale ou',
    '+les empires imp'#130'riaux anciens. Cependant, m'#136'me dans ces situations',
    '+asym'#130'triques, les cultures subalternes exercent une influence subtile.',
    '+Elles r'#130'sistent, adaptent ou d'#130'tournent les mod'#138'les impos'#130's pour pr'#130'server',
    '+leur identit'#130'. Les historiens '#130'tudient ces n'#130'gociations afin de comprendre',
    '+comment les soci'#130't'#130's produisent du sens dans un cadre de contrainte.',
    '+L'''#130'change culturel, loin d'''#136'tre harmonieux, devient alors un champ de',
    '+tensions, de strat'#130'gies et de cr'#130'ativit'#130'. Il r'#130'v'#138'le les rapports de force',
    '+inscrits dans l''histoire.',
    'SMondialisation contemporaine et hybridations culturelles',
    'PAujourd''hui, les interactions culturelles atteignent une intensit'#130' sans',
    '+pr'#130'c'#130'dent gr'#131'ce aux technologies, aux migrations et aux r'#130'seaux',
    '+'#130'conomiques. Les '#130'changes ne se limitent plus aux '#130'lites : ils impliquent',
    '+les masses via Internet, les m'#130'dias et la mobilit'#130' internationale. Les',
    '+historiens observent la naissance de nouvelles hybridations, comme la',
    '+musique fusion, les cuisines internationales ou les esth'#130'tiques',
    '+globalis'#130'es. Cette mondialisation culturelle n''efface pas les identit'#130's',
    '+locales, mais les red'#130'finit dans un dialogue permanent. Les conflits',
    '+identitaires contemporains t'#130'moignent aussi de la difficult'#130' d''int'#130'grer',
    '+ces influences multiples. L'''#130'tude historique des '#130'changes actuels permet',
    '+d'''#130'valuer leurs continuit'#130's avec les interactions pass'#130'es et d''en',
    '+anticiper les cons'#130'quences. Les cultures ne cessent de s''inventer '#133,
    '+travers la rencontre.',
    'NDerni'#138're mise '#133' jour : Vendredi, le 7 f'#130'vrier 2025',
    'TL''histoire compar'#130'e et globale',
    'PL''histoire compar'#130'e et globale est une approche d'#130'passant l'''#130'tude des',
    '+soci'#130't'#130's isol'#130'es pour comprendre les dynamiques transnationales et',
    '+interr'#130'gionales. Elle consiste '#133' mettre en parall'#138'le des '#130'v'#130'nements, des',
    '+structures ou des processus '#133' diff'#130'rentes '#130'chelles et '#133' travers le temps.',
    '+Cette d'#130'marche permet de rep'#130'rer des similitudes et des divergences entre',
    '+civilisations, d''identifier des mod'#138'les et des tendances r'#130'currentes. Elle',
    '+favorise une vision plus compl'#138'te de l''histoire humaine en '#130'vitant',
    '+l''eurocentrisme ou l''isolement national. L''histoire globale interroge',
    '+'#130'galement les circulations de populations, d''id'#130'es, de technologies et de',
    '+biens. Cette perspective offre un cadre scientifique pour comprendre',
    '+l''interd'#130'pendance des soci'#130't'#130's et la mani'#138're dont elles s''influencent',
    '+mutuellement. Les historiens y trouvent un moyen de replacer les',
    '+ph'#130'nom'#138'nes locaux dans un contexte universel.',
    'SM'#130'thodologie de l''histoire compar'#130'e',
    'PLa m'#130'thode comparative repose sur l''identification de variables communes',
    '+et de crit'#138'res pertinents pour l''analyse. Il peut s''agir de syst'#138'mes',
    '+politiques, de structures '#130'conomiques, de pratiques religieuses ou de',
    '+dynamiques sociales. L''objectif est de comprendre comment des soci'#130't'#130's',
    '+semblables r'#130'agissent '#133' des conditions similaires ou diff'#130'rentes. Cette',
    '+approche n'#130'cessite une documentation pr'#130'cise et rigoureuse pour '#130'viter les',
    '+conclusions h'#131'tives ou les g'#130'n'#130'ralisations abusives. Les historiens',
    '+utilisent souvent des '#130'tudes de cas, des chronologies synchrones et des',
    '+analyses statistiques pour mettre en '#130'vidence des patterns. La comparaison',
    '+n''implique pas une hi'#130'rarchisation, mais la recherche de relations et',
    '+d''influences r'#130'ciproques. Elle permet d''explorer les facteurs universels',
    '+et les particularit'#130's culturelles dans le d'#130'veloppement humain.',
    'SL''histoire globale et la circulation des id'#130'es',
    'PL''histoire globale '#130'tudie les flux et les interactions '#133' l'''#130'chelle',
    '+mondiale. Les '#130'changes intellectuels, scientifiques et philosophiques ont',
    '+fa'#135'onn'#130' les soci'#130't'#130's '#133' travers les continents. Par exemple, les textes',
    '+arabes m'#130'di'#130'vaux ont transmis des savoirs grecs et indiens vers l''Europe,',
    '+influen'#135'ant la Renaissance. Les voyages, les explorations et les',
    '+migrations contribuent '#133' ces transferts culturels et techniques.',
    '+L''histoire globale s''int'#130'resse '#130'galement '#133' la mani'#138're dont les id'#130'es sont',
    '+adapt'#130'es, transform'#130'es ou contest'#130'es dans de nouveaux contextes. Elle',
    '+montre que les innovations ne sont jamais strictement locales, mais',
    '+souvent le r'#130'sultat d''un dialogue interculturel. Cette approche r'#130'v'#138'le',
    '+ainsi la complexit'#130' et l''interconnexion de l''histoire humaine.',
    'SL''interaction entre soci'#130't'#130's et civilisations',
    'PLes soci'#130't'#130's humaines ne se d'#130'veloppent pas dans l''isolement. L''histoire',
    '+compar'#130'e analyse les contacts entre civilisations '#133' travers le commerce,',
    '+la guerre, la diplomatie et les migrations. Ces interactions peuvent',
    '+provoquer des transferts culturels, '#130'conomiques et technologiques',
    '+significatifs. Par exemple, l''expansion de l''Empire mongol a facilit'#130' des',
    '+'#130'changes entre l''Asie et l''Europe, entra'#140'nant une circulation acc'#130'l'#130'r'#130'e',
    '+des marchandises et des connaissances. Les historiens observent '#130'galement',
    '+comment les soci'#130't'#130's adaptent ou r'#130'sistent '#133' ces influences ext'#130'rieures.',
    '+La compr'#130'hension de ces interactions est essentielle pour saisir les',
    '+dynamiques de changement et de continuit'#130' dans l''histoire globale. Elle',
    '+permet de r'#130'v'#130'ler les interd'#130'pendances souvent invisibles dans les r'#130'cits',
    '+nationaux.',
    'SApproche synchronique et diachronique',
    'PL''histoire compar'#130'e et globale combine deux temporalit'#130's : la synchronie',
    '+et la diachronie. La synchronie permet de comparer des soci'#130't'#130's',
    '+contemporaines sur une p'#130'riode donn'#130'e, afin de mettre en lumi'#138're des',
    '+diff'#130'rences et similitudes structurelles. La diachronie analyse',
    '+l'''#130'volution de ces soci'#130't'#130's dans le temps, montrant l''impact des',
    '+transformations '#133' long terme. Cette double approche '#130'claire les m'#130'canismes',
    '+de convergence et de divergence entre les civilisations. Elle permet',
    '+'#130'galement de rep'#130'rer des cycles, des ruptures ou des innovations qui se',
    '+propagent '#133' travers les espaces. Les historiens utilisent ainsi des',
    '+cartes, des chronologies parall'#138'les et des bases de donn'#130'es pour croiser',
    '+les informations. Cette m'#130'thodologie enrichit la compr'#130'hension des',
    '+dynamiques historiques '#133' grande '#130'chelle.',
    'SLes '#130'changes '#130'conomiques et commerciaux',
    'PL''histoire globale examine l'''#130'conomie au-del'#133' des fronti'#138'res locales et',
    '+nationales. Les routes commerciales, les r'#130'seaux maritimes et les '#130'changes',
    '+de mati'#138'res premi'#138'res et de biens manufactur'#130's relient les soci'#130't'#130's. Par',
    '+exemple, la route de la soie ou le commerce triangulaire ont eu des effets',
    '+durables sur la d'#130'mographie, la culture et la politique des r'#130'gions',
    '+concern'#130'es. L''histoire compar'#130'e analyse '#130'galement les structures',
    '+'#130'conomiques de mani'#138're transnationale, identifiant les mod'#138'les de',
    '+production et de distribution. Elle montre comment les innovations',
    '+technologiques ou financi'#138'res se diffusent et modifient les rapports de',
    '+pouvoir. Cette perspective met en '#130'vidence les interd'#130'pendances',
    '+'#130'conomiques qui fa'#135'onnent les trajectoires sociales et politiques.',
    'SLes migrations et mouvements de population',
    'PLes migrations constituent un vecteur essentiel de l''histoire globale.',
    '+Elles favorisent la diffusion des langues, des croyances, des techniques',
    '+et des pratiques culturelles. Les mouvements de population peuvent '#136'tre',
    '+volontaires, li'#130's au commerce ou '#133' la recherche de terres, ou forc'#130's,',
    '+comme lors des colonisations et de l''esclavage. L''histoire compar'#130'e '#130'tudie',
    '+l''impact de ces flux sur les soci'#130't'#130's d''origine et d''accueil. Elle met en',
    '+lumi'#138're les transformations d'#130'mographiques et culturelles induites par les',
    '+migrations. Ces mouvements contribuent '#130'galement '#133' la cr'#130'ation de',
    '+communaut'#130's diasporiques et '#133' l''hybridation culturelle. Ainsi, l''histoire',
    '+globale permet de comprendre comment la mobilit'#130' humaine fa'#135'onne la',
    '+diversit'#130' et l''unit'#130' de l''exp'#130'rience humaine.',
    'SLes influences politiques et imp'#130'riales',
    'PL''expansion des empires et la diplomatie internationale ont fortement',
    '+structur'#130' les '#130'changes culturels et '#130'conomiques. Les conqu'#136'tes facilitent',
    '+la diffusion des institutions, des lois et des pratiques administratives.',
    '+Par exemple, l''Empire romain a impos'#130' son syst'#138'me juridique et ses',
    '+infrastructures, tout en int'#130'grant des cultures locales. L''histoire',
    '+compar'#130'e observe '#130'galement les '#130'changes d''id'#130'es politiques entre soci'#130't'#130's',
    '+'#130'loign'#130'es, comme l''influence de la R'#130'volution fran'#135'aise sur l''Europe et',
    '+les Am'#130'riques. Les interactions imp'#130'riales sont donc complexes :',
    '+domination, adaptation et r'#130'sistance coexistent. Cette approche r'#130'v'#138'le les',
    '+dynamiques globales qui transcendent les fronti'#138'res et mod'#138'lent',
    '+durablement les soci'#130't'#130's.',
    'SL''histoire culturelle et sociale globale',
    'PL''histoire globale ne se limite pas aux '#130'changes mat'#130'riels ou politiques.',
    '+Elle inclut les circulations culturelles, les migrations intellectuelles',
    '+et les transformations sociales. Les pratiques religieuses, artistiques et',
    '+scientifiques se diffusent et s''adaptent '#133' diff'#130'rents contextes.',
    '+L''histoire compar'#130'e examine '#130'galement les structures sociales, les',
    '+hi'#130'rarchies et les normes, r'#130'v'#130'lant comment elles '#130'voluent en interaction',
    '+avec d''autres soci'#130't'#130's. Cette perspective met en lumi'#138're les influences',
    '+mutuelles et les hybridations culturelles. Elle permet de comprendre',
    '+l''histoire comme un processus collectif et interd'#130'pendant, plut'#147't que',
    '+comme une succession d'''#130'v'#130'nements isol'#130's. La globalisation historique',
    '+r'#130'v'#138'le ainsi la complexit'#130' et la richesse des trajectoires humaines.',
    'SUne approche critique et prospective',
    'PL''histoire compar'#130'e et globale incite '#133' une lecture critique des r'#130'cits',
    '+nationaux et eurocentriques. Elle encourage l''analyse des flux, des',
    '+influences et des interd'#130'pendances, tout en respectant la sp'#130'cificit'#130' des',
    '+soci'#130't'#130's. Cette approche ouvre '#130'galement des perspectives prospectives, en',
    '+permettant de comprendre les dynamiques '#133' long terme et d''anticiper les',
    '+cons'#130'quences des interactions contemporaines. Les historiens cherchent '#133,
    '+identifier des mod'#138'les de d'#130'veloppement, des facteurs de convergence ou de',
    '+divergence, et des m'#130'canismes de r'#130'silience sociale. L''histoire globale',
    '+constitue ainsi un outil scientifique indispensable pour '#130'tudier',
    '+l''humanit'#130' dans son ensemble, r'#130'v'#130'lant la mani'#138're dont les soci'#130't'#130's se',
    '+connectent et se transforment '#133' travers le temps et l''espace.',
    'NDerni'#138're mise '#133' jour : Vendredi, le 7 f'#130'vrier 2025',
    'TLes m'#130'thodes et rigueur scientifique',
    'PLa rigueur scientifique en histoire consiste '#133' appliquer des m'#130'thodes',
    '+syst'#130'matiques et critiques pour analyser les faits et '#130'v'#130'nements pass'#130's.',
    '+Elle implique la v'#130'rification des sources, la contextualisation des',
    '+informations et la formulation de conclusions argument'#130'es. Les historiens',
    '+ne se contentent pas de narrer des '#130'v'#130'nements, ils cherchent '#133' comprendre',
    '+les causes, les cons'#130'quences et les m'#130'canismes sous-jacents. La rigueur',
    '+scientifique exige '#130'galement l''objectivit'#130', tout en reconnaissant que',
    '+l''interpr'#130'tation est in'#130'vitable. Chaque hypoth'#138'se doit '#136'tre fond'#130'e sur des',
    '+preuves v'#130'rifiables et des raisonnements logiques. Cette discipline repose',
    '+sur une m'#130'thodologie pr'#130'cise, garantissant la cr'#130'dibilit'#130' des recherches',
    '+et la coh'#130'rence des analyses. Elle permet de distinguer les faits',
    '+historiquement attest'#130's des l'#130'gendes ou des croyances.',
    'SLa collecte et l'''#130'valuation des sources',
    'PLa base de toute recherche historique est la collecte minutieuse des',
    '+sources. Celles-ci peuvent '#136'tre '#130'crites, orales, iconographiques ou',
    '+mat'#130'rielles. Les historiens doivent '#130'valuer la fiabilit'#130' de chaque',
    '+document en consid'#130'rant son auteur, sa date, son contexte de production et',
    '+ses '#130'ventuels biais. L''analyse critique des sources permet d'''#130'viter les',
    '+erreurs d''interpr'#130'tation ou les g'#130'n'#130'ralisations abusives. La rigueur',
    '+scientifique consiste '#133' confronter diff'#130'rentes sources pour v'#130'rifier la',
    '+coh'#130'rence des informations. Par exemple, les archives administratives, les',
    '+journaux et les t'#130'moignages d'''#130'poque peuvent '#136'tre crois'#130's pour',
    '+reconstituer un '#130'v'#130'nement. Ce processus demande patience et discernement',
    '+afin de construire un r'#130'cit historique fiable. Il constitue le fondement',
    '+de toute recherche s'#130'rieuse en histoire.',
    'SM'#130'thodes quantitatives et qualitatives',
    'PLes historiens utilisent '#133' la fois des m'#130'thodes qualitatives et',
    '+quantitatives pour analyser le pass'#130'. Les approches qualitatives se',
    '+concentrent sur l''interpr'#130'tation des textes, des discours et des documents',
    '+culturels. Les m'#130'thodes quantitatives, comme les recensements, les',
    '+statistiques d'#130'mographiques ou '#130'conomiques, permettent de mesurer des',
    '+ph'#130'nom'#138'nes et de d'#130'gager des tendances. La combinaison des deux approches',
    '+enrichit l''analyse, en offrant '#133' la fois profondeur et objectivit'#130'. Elle',
    '+permet '#130'galement de comparer des soci'#130't'#130's, des p'#130'riodes ou des r'#130'gions.',
    '+Les historiens modernes int'#138'grent souvent des outils num'#130'riques pour',
    '+traiter de grandes bases de donn'#130'es. La rigueur scientifique exige que',
    '+chaque m'#130'thode soit appliqu'#130'e avec pr'#130'cision et que ses limites soient',
    '+clairement reconnues.',
    'SLa critique externe et interne',
    'PLa critique scientifique des sources comprend deux '#130'tapes principales :',
    '+l''analyse externe et interne. La critique externe vise '#133' v'#130'rifier',
    '+l''authenticit'#130' des documents : leur origine, leur datation et leur',
    '+int'#130'grit'#130'. La critique interne consiste '#133' examiner le contenu pour',
    '+d'#130'tecter les contradictions, les biais ou les omissions. Ces deux niveaux',
    '+d''analyse permettent d'''#130'valuer la fiabilit'#130' des informations et de',
    '+hi'#130'rarchiser les sources. Ils aident '#130'galement '#133' identifier les intentions',
    '+de l''auteur et le contexte de r'#130'daction. Cette approche critique est',
    '+essentielle pour '#130'viter les interpr'#130'tations h'#131'tives ou partiales. Elle',
    '+constitue un pilier de la rigueur scientifique et garantit que l''histoire',
    '+produite repose sur des preuves solides.',
    'SLa contextualisation historique',
    'PLa rigueur scientifique implique une contextualisation pr'#130'cise des faits',
    '+'#130'tudi'#130's. Chaque '#130'v'#130'nement doit '#136'tre replac'#130' dans son environnement social,',
    '+'#130'conomique, politique et culturel. Comprendre les conditions dans',
    '+lesquelles les acteurs ont agi permet d''interpr'#130'ter correctement leurs',
    '+d'#130'cisions et leurs actions. La contextualisation '#130'vite les anachronismes',
    '+et les jugements h'#131'tifs bas'#130's sur des normes contemporaines. Elle permet',
    '+aussi de saisir les interactions complexes entre diff'#130'rentes soci'#130't'#130's et',
    '+'#130'poques. Les historiens analysent donc les structures de pouvoir, les',
    '+mentalit'#130's, les croyances et les contraintes mat'#130'rielles pour construire',
    '+un r'#130'cit fid'#138'le. Ce travail minutieux assure la coh'#130'rence et la',
    '+cr'#130'dibilit'#130' de l''analyse historique.',
    'SL''interdisciplinarit'#130' en histoire',
    'PLes historiens modernes utilisent des approches interdisciplinaires pour',
    '+enrichir leur recherche. L''arch'#130'ologie, la sociologie, l'''#130'conomie, la',
    '+g'#130'ographie ou m'#136'me la biologie permettent d''apporter des '#130'clairages',
    '+compl'#130'mentaires. Par exemple, les analyses pal'#130'oenvironnementales peuvent',
    '+expliquer des migrations ou des crises agricoles. L''histoire '#130'conomique et',
    '+sociale '#130'claire les structures de production et les in'#130'galit'#130's. Cette',
    '+interdisciplinarit'#130' renforce la rigueur scientifique en offrant des',
    '+preuves suppl'#130'mentaires et en confrontant les interpr'#130'tations. Elle permet',
    '+'#130'galement de d'#130'passer les limites des sources traditionnelles. La',
    '+collaboration entre disciplines est ainsi un moyen de produire une',
    '+histoire plus compl'#138'te et plus fiable.',
    'SLes hypoth'#138'ses et la v'#130'rifiabilit'#130,
    'PLa rigueur scientifique repose sur la formulation d''hypoth'#138'ses',
    '+v'#130'rifiables. Une hypoth'#138'se en histoire doit pouvoir '#136'tre confront'#130'e aux',
    '+sources et test'#130'e par des arguments solides. Les historiens doivent',
    '+pr'#130'senter les preuves qui soutiennent leurs conclusions et expliquer leur',
    '+raisonnement. Cette approche permet de distinguer les interpr'#130'tations',
    '+plausibles des suppositions non fond'#130'es. La transparence m'#130'thodologique',
    '+est essentielle pour que d''autres chercheurs puissent reproduire l''analyse',
    '+ou la critiquer. La v'#130'rifiabilit'#130' assure la cr'#130'dibilit'#130' des travaux et',
    '+renforce la confiance dans les r'#130'sultats. L''histoire devient ainsi une',
    '+discipline scientifique o'#151' l''argumentation et la preuve sont',
    '+indissociables.',
    'SLes d'#130'bats et la r'#130'vision historique',
    'PLa rigueur scientifique ne signifie pas uniformit'#130' des opinions. Au',
    '+contraire, l''histoire est un champ de d'#130'bats et de discussions critiques.',
    '+Les nouvelles sources ou m'#130'thodes peuvent amener '#133' r'#130'viser des',
    '+interpr'#130'tations '#130'tablies. Les historiens comparent les arguments, '#130'valuent',
    '+les preuves et proposent des r'#130'interpr'#130'tations. La confrontation des',
    '+points de vue permet de raffiner la compr'#130'hension des ph'#130'nom'#138'nes',
    '+historiques. La r'#130'vision permanente des connaissances est une',
    '+caract'#130'ristique essentielle de la discipline. Elle illustre la capacit'#130' de',
    '+l''histoire scientifique '#133' s''auto-corriger et '#133' '#130'voluer en fonction de',
    '+nouvelles donn'#130'es ou perspectives. Cette dynamique assure que le savoir',
    '+historique reste vivant et rigoureux.',
    'SL''importance de la transparence et de la documentation',
    'PLa rigueur scientifique implique une documentation pr'#130'cise et une',
    '+transparence totale des sources et m'#130'thodes utilis'#130'es. Chaque affirmation',
    '+doit '#136'tre accompagn'#130'e de r'#130'f'#130'rences fiables et accessibles. Les notes de',
    '+bas de page, bibliographies et archives consult'#130'es sont des '#130'l'#130'ments',
    '+indispensables pour v'#130'rifier le travail. Cette transparence permet aux',
    '+pairs de critiquer, compl'#130'ter ou confirmer les recherches. Elle constitue',
    '+'#130'galement une garantie contre la falsification ou les erreurs',
    '+involontaires. Les historiens doivent expliciter leurs choix',
    '+m'#130'thodologiques, leurs crit'#138'res de s'#130'lection et les limites de leur '#130'tude.',
    '+La rigueur se manifeste donc autant dans la d'#130'marche que dans le r'#130'sultat',
    '+final.',
    'SL''histoire comme discipline scientifique',
    'PL''histoire appliqu'#130'e avec rigueur scientifique se rapproche des sciences',
    '+sociales et humaines dans son exigence de preuve, d''argumentation et de',
    '+m'#130'thode. Elle cherche '#133' expliquer plut'#147't qu'''#133' juger, '#133' comprendre plut'#147't',
    '+qu'''#133' simplement raconter. Les historiens utilisent des m'#130'thodes critiques,',
    '+interdisciplinaires et transparentes pour produire des connaissances',
    '+fiables. Cette approche garantit que l''histoire est une science fond'#130'e sur',
    '+des preuves et des analyses syst'#130'matiques. Elle permet '#130'galement d'''#130'viter',
    '+les distorsions id'#130'ologiques ou nationales. En combinant m'#130'thodologie,',
    '+critique des sources et contextualisation, l''histoire scientifique offre',
    '+une compr'#130'hension approfondie et nuanc'#130'e du pass'#130', essentielle pour',
    '+l''enseignement, la recherche et la r'#130'flexion sur le pr'#130'sent.',
    'NDerni'#138're mise '#133' jour : Vendredi, le 7 f'#130'vrier 2025',
    'TL''utilit'#130' et les applications',
    'SComprendre le pass'#130' pour '#130'clairer le pr'#130'sent',
    'PL'''#130'tude de l''histoire permet de comprendre les racines et les causes des',
    '+ph'#130'nom'#138'nes contemporains. En analysant les d'#130'cisions politiques, les',
    '+conflits ou les transformations sociales pass'#130'es, les historiens offrent',
    '+des rep'#138'res pour interpr'#130'ter les '#130'v'#130'nements actuels. Cela permet aux',
    '+citoyens, d'#130'cideurs et chercheurs de mieux situer les enjeux pr'#130'sents dans',
    '+leur contexte historique. L''histoire sert ainsi de guide pour '#130'viter les',
    '+erreurs r'#130'p'#130'titives et anticiper certaines '#130'volutions. Elle '#130'claire',
    '+'#130'galement les continuit'#130's et ruptures dans les soci'#130't'#130's. Son utilit'#130' ne se',
    '+limite pas '#133' la connaissance, mais s'''#130'tend '#133' la compr'#130'hension critique du',
    '+monde actuel. Cette capacit'#130' '#133' tirer des enseignements du pass'#130' est l''une',
    '+des applications fondamentales de l''histoire.',
    'S'#144'ducation et transmission des savoirs',
    'PL''histoire constitue un outil majeur d'''#130'ducation et de transmission',
    '+culturelle. Elle permet aux g'#130'n'#130'rations actuelles de conna'#140'tre l''origine',
    '+de leurs institutions, traditions et valeurs. Les programmes scolaires,',
    '+mus'#130'es et m'#130'dias '#130'ducatifs utilisent les connaissances historiques pour',
    '+former la m'#130'moire collective et favoriser le sens critique. La discipline',
    '+incite '#133' d'#130'velopper des comp'#130'tences analytiques, la capacit'#130' '#133' interpr'#130'ter',
    '+des sources et '#133' argumenter sur des faits. Elle contribue '#130'galement '#133' la',
    '+compr'#130'hension interculturelle, en montrant la diversit'#130' et les',
    '+interactions entre soci'#130't'#130's. L''histoire appliqu'#130'e dans l'''#130'ducation a donc',
    '+un r'#147'le social et civique important. Elle forme des citoyens inform'#130's,',
    '+capables de relier pass'#130' et pr'#130'sent de mani'#138're r'#130'fl'#130'chie.',
    'SApplication en politique et diplomatie',
    'PLa connaissance historique est essentielle pour les d'#130'cisions politiques',
    '+et diplomatiques. Les gouvernements et organisations internationales',
    '+s''appuient sur l''histoire pour comprendre les conflits, n'#130'gocier des',
    '+trait'#130's ou g'#130'rer les relations internationales. Par exemple, l'''#130'tude des',
    '+alliances et des guerres pass'#130'es peut aider '#133' anticiper des tensions',
    '+contemporaines. L''histoire fournit des perspectives sur la formation des',
    '+'#144'tats, les mouvements sociaux et les identit'#130's nationales. Elle permet',
    '+d'''#130'valuer les cons'#130'quences '#133' long terme des politiques publiques. Cette',
    '+application montre que l''histoire n''est pas seulement th'#130'orique, mais',
    '+qu''elle contribue concr'#138'tement '#133' la gouvernance et '#133' la r'#130'solution',
    '+pacifique des probl'#138'mes mondiaux. Elle offre un cadre pour des d'#130'cisions',
    '+'#130'clair'#130'es et strat'#130'giques.',
    'SApplication en droit et justice',
    'PL''histoire joue un r'#147'le important dans le domaine juridique et judiciaire.',
    '+Elle permet de comprendre l'''#130'volution des lois, des institutions et des',
    '+droits humains. Les historiens contribuent '#133' la r'#130'solution de litiges li'#130's',
    '+'#133' des contextes historiques, comme les revendications fonci'#138'res, les',
    '+restitutions culturelles ou les r'#130'parations. L''analyse des pr'#130'c'#130'dents',
    '+historiques '#130'claire '#130'galement la l'#130'gislation contemporaine et',
    '+l'''#130'laboration de politiques publiques. La rigueur scientifique de',
    '+l''histoire garantit que ces applications reposent sur des preuves fiables.',
    '+Ainsi, les connaissances historiques sont indispensables pour garantir',
    '+justice et '#130'quit'#130', en tenant compte des continuit'#130's et des transformations',
    '+sociales. L''histoire devient alors un outil concret pour la soci'#130't'#130' et le',
    '+droit.',
    'SConservation et valorisation du patrimoine',
    'PL''histoire est au cour de la conservation et de la valorisation du',
    '+patrimoine mat'#130'riel et immat'#130'riel. Mus'#130'es, sites arch'#130'ologiques, monuments',
    '+et archives n'#130'cessitent des recherches historiques pr'#130'cises pour '#136'tre',
    '+prot'#130'g'#130's et interpr'#130't'#130's. Cette discipline guide les restaurations, les',
    '+fouilles et la mise en valeur des biens culturels. Elle permet aussi de',
    '+sensibiliser le public '#133' l''importance de la m'#130'moire collective.',
    '+L''application pratique de l''histoire dans ce domaine contribue au tourisme',
    '+culturel et au d'#130'veloppement local. Elle favorise '#130'galement le dialogue',
    '+entre g'#130'n'#130'rations et la transmission des savoirs. La valorisation du',
    '+patrimoine historique est donc une manifestation concr'#138'te de l''utilit'#130' de',
    '+la discipline.',
    'SL''histoire et la m'#130'moire collective',
    'PL''histoire aide '#133' construire et '#133' entretenir la m'#130'moire collective d''une',
    '+soci'#130't'#130'. Elle permet de comm'#130'morer des '#130'v'#130'nements, de comprendre les',
    '+traumatismes pass'#130's et de renforcer le sentiment d''identit'#130'. Les',
    '+c'#130'r'#130'monies, mus'#130'es et publications historiques s''appuient sur des',
    '+recherches rigoureuses pour transmettre des r'#130'cits coh'#130'rents et',
    '+v'#130'rifiables. Cette m'#130'moire partag'#130'e joue un r'#147'le social important en',
    '+consolidant la coh'#130'sion et en encourageant la r'#130'flexion sur les choix',
    '+collectifs. L''histoire appliqu'#130'e '#133' la m'#130'moire collective contribue '#133' la',
    '+pr'#130'vention des conflits et '#133' la compr'#130'hension interculturelle. Elle montre',
    '+que le savoir historique n''est pas seulement acad'#130'mique, mais qu''il a un',
    '+impact concret sur la vie sociale et culturelle.',
    'SApplication dans la recherche scientifique et interdisciplinaire',
    'PL''histoire collabore avec d''autres disciplines scientifiques pour enrichir',
    '+la compr'#130'hension du pass'#130'. L''arch'#130'ologie, la pal'#130'ontologie, la',
    '+climatologie et la sociologie utilisent les m'#130'thodes historiques pour',
    '+interpr'#130'ter leurs donn'#130'es. Par exemple, l'''#130'tude des changements',
    '+climatiques pass'#130's repose sur des archives '#130'crites et des relev'#130's',
    '+historiques pour compl'#130'ter les analyses scientifiques. Cette',
    '+interdisciplinarit'#130' augmente la rigueur et la pr'#130'cision des recherches.',
    '+Elle permet '#130'galement de d'#130'velopper de nouvelles m'#130'thodes et d''approfondir',
    '+les connaissances sur des ph'#130'nom'#138'nes complexes. Ainsi, l''histoire',
    '+contribue directement '#133' la production scientifique et '#133' l''expansion du',
    '+savoir. Elle est un outil pr'#130'cieux pour comprendre la plan'#138'te et les',
    '+soci'#130't'#130's humaines.',
    'SUtilit'#130' pour le d'#130'veloppement culturel et artistique',
    'PL''histoire influence la cr'#130'ation artistique et culturelle en fournissant',
    '+des sources d''inspiration. Les '#130'crivains, cin'#130'astes, plasticiens et',
    '+musiciens s''appuient sur des '#130'v'#130'nements, des personnages et des contextes',
    '+historiques pour leurs ouvres. Elle permet de reconstituer fid'#138'lement des',
    '+'#130'poques pass'#130'es ou d''explorer des th'#138'mes universels comme la guerre, la',
    '+migration ou la r'#130'volution. L''histoire appliqu'#130'e dans la culture enrichit',
    '+la cr'#130'ativit'#130' et favorise la r'#130'flexion critique du public. Elle offre',
    '+'#130'galement des outils pour comprendre les r'#130'f'#130'rences historiques dans la',
    '+litt'#130'rature, le cin'#130'ma ou les arts visuels. Ainsi, l''histoire contribue '#133,
    '+la fois '#133' la connaissance et '#133' la sensibilit'#130' artistique.',
    'SApplication dans l'''#130'conomie et le d'#130'veloppement',
    'PLes analyses historiques sont utiles pour l'''#130'conomie et la planification',
    '+du d'#130'veloppement. L'''#130'tude des cycles '#130'conomiques, des crises pass'#130'es et',
    '+des migrations de population informe les d'#130'cisions contemporaines. Les',
    '+historiens collaborent avec les '#130'conomistes pour comprendre l''impact des',
    '+innovations, des '#130'changes commerciaux et des politiques sur le long terme.',
    '+Ces connaissances permettent d''anticiper les cons'#130'quences possibles des',
    '+choix actuels. L''histoire appliqu'#130'e '#133' l'''#130'conomie offre '#130'galement des',
    '+perspectives sur le d'#130'veloppement durable et l''exploitation des',
    '+ressources. Elle permet de relier pass'#130', pr'#130'sent et futur pour '#130'clairer',
    '+les strat'#130'gies '#130'conomiques. L''utilit'#130' pratique de l''histoire dans ce',
    '+domaine est donc significative.',
    'SUne discipline au service de la soci'#130't'#130,
    'PL''histoire, par ses m'#130'thodes et ses applications, est un outil',
    '+indispensable pour la soci'#130't'#130'. Elle '#130'claire les choix politiques, sociaux',
    '+et culturels, tout en contribuant '#133' la m'#130'moire collective et '#133,
    '+l'''#130'ducation. Sa capacit'#130' '#133' contextualiser les '#130'v'#130'nements, '#133' analyser les',
    '+causes et '#133' anticiper les cons'#130'quences la rend essentielle pour comprendre',
    '+le monde contemporain. Les applications sont multiples : gouvernance,',
    '+justice, conservation du patrimoine, recherche scientifique, culture,',
    '+'#130'conomie et '#130'ducation. L''histoire appliqu'#130'e d'#130'montre que la connaissance',
    '+du pass'#130' n''est pas un exercice abstrait, mais un moyen concret de guider',
    '+les soci'#130't'#130's et d''am'#130'liorer la compr'#130'hension des relations humaines et des',
    '+dynamiques sociales. Elle confirme que la science historique est au',
    '+service de l''humanit'#130'.',
    'NDerni'#138're mise '#133' jour : Vendredi, le 7 f'#130'vrier 2025',
    'TIndex de l''aide',
    'PHistoire r'#130'unit le contenu de la section Science > Histoire du site',
    '+gladir.com : les onze pages de lecture '#174' Les bases '#175' et trois annexes (le',
    '+Dictionnaire des dates, Les meilleurs amiraux de tous les temps et la',
    '+R'#130'f'#130'rence des vice-rois). Il y ajoute des recherches, des graphiques et',
    '+des tableaux statistiques calcul'#130's sur ces donn'#130'es.',
    'SPages de l''aide',
    'AUtilisation : la fen'#136'tre principale, les tableaux, les filtres, les',
    '+recherches, les graphiques, les tableaux statistiques et l''exportation.',
    'ATouches : les raccourcis du clavier et de la souris.',
    'ASources : l''origine des textes et des donn'#130'es, et la fa'#135'on dont les lieux',
    '+sont regroup'#130's.',
    'SPour commencer',
    'ALe menu Annexes ouvre le Dictionnaire des dates (la vue de d'#130'part), la',
    '+liste des amiraux ou celle des vice-rois.',
    'ALe menu Les bases ouvre les pages de lecture. Dans l''introduction, un',
    '+titre soulign'#130' en bleu ouvre la page correspondante.',
    'ALe menu Recherche trouve des '#130'v'#130'nements par mot-cl'#130', par p'#130'riode, par lieu',
    '+ou par personnage, et r'#130'pond '#133' la question '#174' Que s''est-il pass'#130' en... ? '#175'.',
    'ALes menus Graphiques et Tableaux montrent la r'#130'partition des '#130'v'#130'nements',
    '+dans le temps et dans l''espace.',
    'ALe menu Fen'#136'tre passe d''une vue ouverte '#133' l''autre ; douze vues au plus',
    '+restent ouvertes (la plus ancienne est ferm'#130'e au besoin).',
    'TUtilisation',
    'SLa fen'#136'tre principale',
    'PEn haut, une barre d''outils propre '#133' la vue ; au milieu, la vue (tableau,',
    '+page, graphique ou tableau statistique) ; en bas, la barre d'''#130'tat : '#133,
    '+gauche le filtre, le tri ou la position, '#133' droite le nombre de lignes',
    '+montr'#130'es et le total.',
    'SLes tableaux des annexes',
    'AUn clic sur un en-t'#136'te de colonne trie le tableau ; un second clic inverse',
    '+l''ordre (fl'#138'che bleue dans l''en-t'#136'te).',
    'ALes listes Si'#138'cle et R'#130'gion (ou Pays) de la barre d''outils filtrent le',
    '+tableau ; le bouton Effacer retire les filtres.',
    'ASous le tableau, l''aper'#135'u montre le d'#130'but de la description de la ligne',
    '+choisie. Un double clic ou Entr'#130'e ouvre la bo'#140'te D'#130'tails : boutons',
    '+Pr'#130'c'#130'dent et Suivant, Copier, et '#174' Que s''est-il pass'#130'... '#175' pour l''ann'#130'e de',
    '+l'''#130'v'#130'nement.',
    'AQuatre chiffres tap'#130's au clavier choisissent la ligne de l''ann'#130'e la plus',
    '+proche.',
    'SLes recherches',
    'ALes r'#130'sultats sont group'#130's par source : dictionnaire, amiraux, vice-rois,',
    '+pages. D'#130'tails ouvre la fiche (ou la page, '#133' l''endroit trouv'#130'), Filtrer le',
    '+tableau limite le Dictionnaire des dates aux dates trouv'#130'es, Copier et',
    '+Exporter reprennent la liste.',
    'ASans l''option '#174' Respecter la casse et les accents '#175', r'#130'volution,',
    '+Revolution et REVOLUTION sont '#130'quivalents ; '#174' Mots entiers '#175' ne retient',
    '+pas '#174' guerres '#175' pour '#174' guerre '#175'.',
    'AUne p'#130'riode retient les '#130'v'#130'nements par leur ann'#130'e de d'#130'but, les vice-rois',
    '+dont le mandat la chevauche et les amiraux vivants pendant cette p'#130'riode.',
    'A'#144'dition > Rechercher (Ctrl+F) cherche dans la vue courante seulement ; F3',
    '+passe '#133' la ligne suivante qui contient le texte.',
    'SLes graphiques',
    'AHistogramme : par si'#138'cle, demi-si'#138'cle, quart de si'#138'cle ou d'#130'cennie ; '#174,
    '+Empiler par r'#130'gion '#175' colore chaque barre par r'#130'gion. Un double clic sur',
    '+une barre liste ses '#130'v'#130'nements.',
    'AComparaison : jusqu'''#133' quatre s'#130'ries (r'#130'gions ou pays) choisies par le',
    '+bouton S'#130'ries ; barres group'#130'es par si'#138'cle ou par demi-si'#138'cle.',
    'ASecteurs : part des r'#130'gions ou des dix pays les plus pr'#130'sents.',
    'AFrise chronologique : un couloir par r'#130'gion. Zoom +, Zoom -, les fl'#138'ches',
    '+de la barre d''outils et D'#130'filer (d'#130'filement automatique) d'#130'placent la',
    '+fen'#136'tre de temps ; un clic choisit un '#130'v'#130'nement, un double clic ouvre ses',
    '+d'#130'tails.',
    'AGantt : une barre par mandat de vice-roi ou par vie d''amiral, tri'#130'es par',
    '+d'#130'but, par pays ou par nom ; une vie connue seulement au si'#138'cle pr'#138's est',
    '+hachur'#130'e.',
    'ACourbe cumulative : nombre d'''#130'v'#130'nements depuis 1460, pour l''ensemble ou',
    '+par r'#130'gion.',
    'SLes tableaux statistiques',
    'PProgression (nombre, cumul, part et variation par p'#130'riode), tableau crois'#130,
    '+r'#130'gion x si'#138'cle, statistiques g'#130'n'#130'rales, p'#130'riodes les plus riches, ann'#130'es',
    '+'#133' plusieurs '#130'v'#130'nements, dur'#130'e des mandats par pays et long'#130'vit'#130' des',
    '+amiraux. Un double clic sur une ligne liste les '#130'v'#130'nements de la p'#130'riode',
    '+ou de la r'#130'gion de cette ligne.',
    'SR'#130'gions et noms abr'#130'g'#130's',
    'AEurope occ. : Europe occidentale ; Europe c./or. : Europe centrale et',
    '+orientale ; Europe : '#130'v'#130'nements qui touchent l''Europe enti'#138're.',
    'AAm. du Nord : Am'#130'rique du Nord ; Am. latine : Am'#130'rique latine et Cara'#139'bes',
    '+; Asie-Oc'#130'anie : Asie et Oc'#130'anie.',
    'AM.-Orient/Afr. : Moyen-Orient et Afrique ; Monde : monde, oc'#130'ans et',
    '+espace.',
    'PChaque emplacement du dictionnaire est rattach'#130' '#133' un pays (ou une zone) et',
    '+'#133' une r'#130'gion ; l''emplacement d''origine est toujours affich'#130' tel qu''il est',
    '+'#130'crit. Un emplacement qui nomme deux pays (par exemple '#174' Angleterre /',
    '+France '#175') compte pour les deux dans les filtres, les recherches par lieu',
    '+et les comparaisons ; les secteurs, le tableau crois'#130' et la frise ne',
    '+retiennent que le premier.',
    'SExportation',
    'PFichier > Exporter enregistre la vue courante en texte, en CSV (s'#130'parateur',
    '+point-virgule) ou en HTML ; pour un graphique, ce sont ses donn'#130'es qui',
    '+sont enregistr'#130'es. La bo'#140'te Enregistrer sous permet de changer de',
    '+r'#130'pertoire et de type de fichier.',
    'TTouches',
    'SFen'#136'tre principale',
    'AF1 : index de l''aide.',
    'ACtrl+F : rechercher dans la vue ; F3 : rechercher le suivant.',
    'ACtrl+C : copier la fiche choisie, la ligne du tableau ou le texte visible',
    '+de la page.',
    'AEntr'#130'e ou double clic : d'#130'tails de la ligne choisie.',
    'AFl'#138'ches, Pg.pr'#130'c., Pg.suiv., D'#130'but et Fin : changer de ligne ou faire',
    '+d'#130'filer la page.',
    'AQuatre chiffres : aller '#133' une ann'#130'e (tableaux, frise et Gantt).',
    'AF6 et Maj+F6 : vue suivante et vue pr'#130'c'#130'dente ; Ctrl+F4 : fermer la vue.',
    'AFrise : fl'#138'ches ('#130'v'#130'nement pr'#130'c'#130'dent ou suivant), + et - (zoom), Espace',
    '+(d'#130'filer).',
    'ABouton droit de la souris : menu contextuel (d'#130'tails, copier, filtrer, que',
    '+s''est-il pass'#130').',
    'AMolette ou barre de d'#130'filement : faire d'#130'filer la vue.',
    'AAlt+F4 : quitter Histoire.',
    'SBo'#140'tes de dialogue',
    'AEntr'#130'e : bouton par d'#130'faut ; '#144'chap : fermer la bo'#140'te.',
    'AD'#130'tails : fl'#138'ches gauche et droite pour la fiche pr'#130'c'#130'dente ou suivante.',
    'AR'#130'sultats : fl'#138'ches et pages pour choisir, Entr'#130'e pour les d'#130'tails.',
    'TSources',
    'PLes textes de Histoire sont ceux de la section Science > Histoire du site',
    '+gladir.com (Sylvain Maltais), repris en entier, sans r'#130'sum'#130' :',
    'ALes bases : https://www.gladir.com/SCIENCE/HISTOIRE/index.htm et les onze',
    '+pages qui en partent.',
    'ADictionnaire des dates :',
    '+https://www.gladir.com/SCIENCE/HISTOIRE/dictionnaire-des-dates.htm',
    'ALes meilleurs amiraux de tous les temps :',
    '+https://www.gladir.com/SCIENCE/HISTOIRE/les-meilleurs-amiraux-de-tous-les-temps.htm',
    'AR'#130'f'#130'rence des vice-rois :',
    '+https://www.gladir.com/SCIENCE/HISTOIRE/reference-des-vice-rois.htm',
    'SDonn'#130'es calcul'#130'es',
    'ALes ann'#130'es des dates, des vies et des mandats sont lues dans le texte ; un',
    '+intervalle (par exemple 1837-1838) garde ses deux bornes, une date connue',
    '+au si'#138'cle pr'#138's est marqu'#130'e '#174' n.d. '#175' dans les calculs de dur'#130'e.',
    'ALes pays et les r'#130'gions sont d'#130'duits de l''emplacement ; ce regroupement',
    '+sert aux filtres, aux recherches par lieu, aux graphiques et aux tableaux,',
    '+sans changer le texte.',
    'ALes quelques lettres accentu'#130'es absentes de la police de Presentation',
    '+Manager (certaines majuscules accentu'#130'es, par exemple) sont '#130'crites sans',
    '+accent.',
    'SOS2-Zero',
    'PHistoire fait partie du dossier Science du bureau d''OS2-Zero :',
    '+https://www.gladir.com/os2-0',
    'DMort du duc d''York '#133' la bataille de Wakefield pendant la guerre des',
    '+Deux-Roses.',
    'D'#144'douard IV devient roi d''Angleterre apr'#138's la bataille de Towton.',
    'DVlad III l''Empaleur m'#138'ne une campagne contre l''Empire ottoman.',
    'DFondation de la biblioth'#138'que Laurentienne par Laurent de M'#130'dicis.',
    'DD'#130'but de la guerre d''Onin, qui marque le d'#130'but de l'''#130'poque Sengoku.',
    'DMariage d''Isabelle de Castille et Ferdinand d''Aragon, pr'#130'lude '#133,
    '+l''unification de l''Espagne.',
    'DBatailles de Barnet et de Tewkesbury, '#144'douard IV consolide son pouvoir.',
    'DIsabelle Ire devient reine de Castille.',
    'DBataille de Morat : les Conf'#130'd'#130'r'#130's suisses battent Charles le T'#130'm'#130'raire.',
    'DMort de Charles le T'#130'm'#130'raire '#133' la bataille de Nancy, fin de l'''#144'tat',
    '+bourguignon.',
    'DConjuration des Pazzi contre les M'#130'dicis, '#130'chec de l''attentat contre',
    '+Laurent le Magnifique.',
    'DLes Rois Catholiques, Isabelle de Castille et Ferdinand d''Aragon, unissent',
    '+les royaumes d''Espagne apr'#138's leur mariage.',
    'DLes Portugais '#130'tablissent des comptoirs commerciaux en Afrique de l''Ouest,',
    '+renfor'#135'ant leur emprise sur la traite des esclaves.',
    'DChristophe Colomb atteint l''Am'#130'rique lors de son voyage financ'#130' par',
    '+Isabelle et Ferdinand, marquant le d'#130'but de la colonisation des Am'#130'riques.',
    'DLes Rois Catholiques conquiert le dernier royaume musulman d''Espagne, le',
    '+royaume de Grenade, mettant fin '#133' la Reconquista.',
    'DChristophe Colomb retourne en Espagne apr'#138's son premier voyage, rapportant',
    '+la d'#130'couverte des "Nouvelles Indes".',
    'DLe trait'#130' de Tordesillas est sign'#130' entre le Portugal et l''Espagne,',
    '+divisant le monde en deux zones d''influence coloniale.',
    'DJean Cabot (Giovanni Caboto), explorateur v'#130'nitien au service de',
    '+l''Angleterre, atteint les c'#147'tes de l''Am'#130'rique du Nord, probablement',
    '+Terre-Neuve ou le Labrador.',
    'DVasco da Gama atteint l''Inde par la mer, ouvrant la route maritime entre',
    '+l''Europe et l''Asie, renfor'#135'ant les liens commerciaux.',
    'DVasco da Gama atteint Calicut (Inde) et '#130'tablit les bases du commerce',
    '+portugais en Asie.',
    'DAmerigo Vespucci publie ses premiers r'#130'cits sur les "Nouvelles Terres",',
    '+donnant son nom au continent am'#130'ricain.',
    'DPedro Alvares Cabral arrive au Br'#130'sil, d'#130'couvrant ainsi la r'#130'gion pour le',
    '+Portugal.',
    'DVasco da Gama inaugure la route maritime vers l''Inde, consolidant le',
    '+commerce entre l''Europe et l''Asie.',
    'DLa construction de la basilique Saint-Pierre commence '#133' Rome sous le pape',
    '+Jules II.',
    'DLe port de Goa est captur'#130' par les Portugais, faisant de la ville un',
    '+centre important du commerce portugais en Asie.',
    'DJuan Ponce de Le'#162'n explore la Floride, cherchant la mythique fontaine de',
    '+jouvence.',
    'DLes premi'#138'res traductions des oeuvres de l''astronome Copernic commencent '#133,
    '+circuler en Europe, amor'#135'ant une r'#130'volution scientifique.',
    'DMartin Luther publie ses 95 th'#138'ses, d'#130'fiant l'''#144'glise catholique et',
    '+d'#130'butant la R'#130'forme protestante.',
    'DHern'#160'n Cort'#130's d'#130'barque en Mexique et entame la conqu'#136'te de l''Empire',
    '+azt'#138'que.',
    'DL'#130'onard de Vinci meurt en France, marquant la fin d''une '#138're de grandes',
    '+d'#130'couvertes artistiques et scientifiques.',
    'DCharles Quint est '#130'lu empereur du Saint-Empire romain germanique,',
    '+consolidant son pouvoir en Europe.',
    'DFerdinand Magellan part en exp'#130'dition pour contourner le globe, bien qu''il',
    '+ne survive pas pour en achever le voyage.',
    'DMartin Luther est excommuni'#130' par le pape et d'#130'fie l'''#144'glise catholique',
    '+romaine, d'#130'butant la R'#130'forme protestante.',
    'DFerdinand Magellan ach'#138've le premier voyage de circumnavigation du globe',
    '+(bien que Magellan meure avant de pouvoir le terminer).',
    'DFran'#135'ois Ier lance la campagne militaire contre l''Empire de Charles Quint',
    '+dans le cadre des guerres d''Italie.',
    'DLa bataille de Pavie : Fran'#135'ois Ier de France est captur'#130' par les troupes',
    '+de Charles Quint, marquant une d'#130'faite majeure pour la France.',
    'DBabar, le fondateur de l''Empire moghol, remporte la bataille de Panipat,',
    '+marquant le d'#130'but de l''Empire moghol en Inde.',
    'DLe sac de Rome par les troupes imp'#130'riales de Charles Quint, mettant fin au',
    '+r'#147'le politique de Rome en tant que capitale de l''Italie.',
    'DLe trait'#130' de Cambrai (ou paix des Dames) met fin aux guerres entre',
    '+Fran'#135'ois Ier et Charles Quint, avec un accord sur les possessions',
    '+territoriales en Italie.',
    'DCharles Quint est couronn'#130' empereur du Saint-Empire romain germanique,',
    '+consolidant son pouvoir sur l''Europe centrale et m'#130'ridionale.',
    'DHenry VIII fonde l'''#144'glise d''Angleterre, un acte cl'#130' dans le schisme entre',
    '+l''Angleterre et l'''#144'glise catholique romaine.',
    'DFrancisco Pizarro capture Atahualpa, l''empereur inca, marquant le d'#130'but de',
    '+la chute de l''Empire inca sous l''influence espagnole.',
    'DHenri VIII se marie secr'#138'tement avec Anne Boleyn apr'#138's que le pape Cl'#130'ment',
    '+VII refuse d''annuler son mariage avec Catherine d''Aragon. Cela marque le',
    '+d'#130'but de la rupture entre l''Angleterre et Rome.',
    'DLe Parlement d''Angleterre adopte l''Acte de Supr'#130'matie, qui d'#130'clare Henri',
    '+VIII comme le seul chef supr'#136'me de l'''#144'glise d''Angleterre, s'#130'parant ainsi',
    '+l''Angleterre du pape et de l'''#144'glise catholique romaine.',
    'DJacques Cartier explore le fleuve Saint-Laurent et revendique la r'#130'gion',
    '+pour la France.',
    'DLa formation de la Compagnie de J'#130'sus par Ignace de Loyola en Espagne,',
    '+marquant un moment clef dans la Contre-R'#130'forme catholique.',
    'DHenri VIII fait ex'#130'cuter Anne Boleyn, sa seconde '#130'pouse, et '#130'pouse Jane',
    '+Seymour.',
    'DConcordat de Bologne entre Fran'#135'ois Ier et le pape, r'#130'affirmant',
    '+l''influence papale tout en permettant au roi de France de contr'#147'ler les',
    '+nominations d'''#130'v'#136'ques.',
    'DTrait'#130' de Nuremberg entre l''empereur Charles Quint et les princes',
    '+protestants du Saint-Empire romain germanique.',
    'DJacques Cartier d'#130'couvre le fleuve Saint-Laurent et marque un tournant',
    '+majeur dans l''exploration de la Nouvelle-France.',
    'DHenri VIII fonde le Church of England, s'#130'parant l''Angleterre de l'''#144'glise',
    '+catholique romaine apr'#138's le refus du pape d''annuler son mariage avec',
    '+Catherine d''Aragon.',
    'DAndr'#130' V'#130'sale, m'#130'decin belge, publie son ouvrage "De humani corporis',
    '+fabrica", marquant une avanc'#130'e majeure dans l''anatomie moderne.',
    'DConcile de Trente : L'''#144'glise catholique romaine amorce la Contre-R'#130'forme',
    '+pour r'#130'pondre '#133' la R'#130'forme protestante men'#130'e par Martin Luther.',
    'DIvan IV, surnomm'#130' Ivan le Terrible, devient tsar de Russie et amorce une',
    '+p'#130'riode de centralisation autoritaire du pouvoir.',
    'DLes Portugais '#130'tablissent leur premi'#138're colonie en Asie, en particulier '#133,
    '+Goa, consolidant leur domination commerciale dans l''oc'#130'an Indien.',
    'DLe d'#130'bat de Valladolid a lieu, opposant les partisans de la domination',
    '+espagnole sur les peuples indig'#138'nes d''Am'#130'rique et ceux qui d'#130'fendent les',
    '+droits des peuples autochtones.',
    'DLa paix d''Augsbourg est sign'#130'e entre l''empereur Charles V et les princes',
    '+protestants du Saint-Empire romain germanique, autorisant la coexistence',
    '+du catholicisme et du luth'#130'ranisme dans l''Empire.',
    'DAbdication de Charles V : L''empereur abdique et divise son empire, donnant',
    '+l''Espagne '#133' son fils Philippe II et le Saint-Empire '#133' son fr'#138're Ferdinand',
    '+I.',
    'DMarie I'#138're d''Angleterre, apr'#138's avoir mari'#130' Philippe II d''Espagne, meurt et',
    '+est remplac'#130'e par '#144'lisabeth I'#138're, qui r'#130'tablit l''anglicanisme.',
    'DTrait'#130' de Cateau-Cambr'#130'sis : La paix est sign'#130'e entre la France et',
    '+l''Espagne, mettant fin '#133' des d'#130'cennies de conflits entre les deux',
    '+puissances.',
    'DLe massacre de Wassy, d'#130'but des guerres de religion entre catholiques et',
    '+protestants en France.',
    'DCharles IX adopte le calendrier gr'#130'gorien en France pour fixer le d'#130'but de',
    '+l''ann'#130'e au 1er janvier.',
    'DPedro Men'#130'ndez de Avil'#130's fonde la ville de Saint Augustine en Floride, la',
    '+plus ancienne colonie europ'#130'enne en Am'#130'rique du Nord.',
    'DD'#130'but des r'#130'voltes des gueux, r'#130'bellion contre les autorit'#130's espagnoles,',
    '+d'#130'clenchant la guerre de Quatre-Vingts Ans.',
    'DL''Inquisition espagnole atteint son apog'#130'e, avec des pers'#130'cutions contre',
    '+les protestants, juifs et autres minorit'#130's en Espagne et dans ses',
    '+territoires.',
    'DD'#130'but de la guerre de Quatre-Vingts Ans : Le soul'#138'vement des provinces des',
    '+Pays-Bas contre la domination espagnole.',
    'DLa bataille de L'#130'pante : La flotte chr'#130'tienne de la Sainte Ligue '#130'crase la',
    '+flotte ottomane, marquant un tournant dans la lutte pour la domination de',
    '+la M'#130'diterran'#130'e.',
    'DL''Inquisition espagnole intensifie ses efforts pour combattre les',
    '+mouvements protestants, notamment en Angleterre et dans les territoires',
    '+espagnols.',
    'DLe massacre de la Saint-Barth'#130'lemy : Des milliers de protestants huguenots',
    '+sont tu'#130's '#133' Paris et dans toute la France, un '#130'v'#130'nement majeur des guerres',
    '+de religion.',
    'DLes raids contre l''Espagne : L''Angleterre m'#138'ne des raids navals contre les',
    '+colonies espagnoles, intensifiant les tensions entre les deux royaumes.',
    'DLes '#144'tats g'#130'n'#130'raux des Pays-Bas rejettent l''autorit'#130' de Philippe II',
    '+d''Espagne, marquant l''extension de la r'#130'bellion dans les provinces du',
    '+nord.',
    'DLes Ottomans prennent Tunis, renfor'#135'ant leur domination en Afrique du Nord',
    '+et consolidant leur influence m'#130'diterran'#130'enne.',
    'DD'#130'but des tensions entre le Portugal et l''Espagne, avec des dissensions',
    '+concernant la politique coloniale et les rapports entre les deux royaumes',
    '+ib'#130'riques.',
    'DL''Union d''Utrecht : Un pacte entre les provinces du nord des Pays-Bas',
    '+formant une alliance contre la domination espagnole, marquant le d'#130'but de',
    '+la s'#130'cession.',
    'DPhilippe II d''Espagne revendique la couronne du Portugal, d'#130'but de l''union',
    '+ib'#130'rique entre l''Espagne et le Portugal.',
    'DGr'#130'goire XIII introduit le calendrier gr'#130'gorien, qui remplace le',
    '+calendrier julien et r'#130'tablit l''ann'#130'e solaire.',
    'DLa guerre anglo-espagnole : Elizabeth I d'#130'clare la guerre '#133' l''Espagne,',
    '+marqu'#130'e par les raids contre les possessions espagnoles.',
    'DMary Stuart, reine d'''#144'cosse, est ex'#130'cut'#130'e pour son r'#147'le dans les complots',
    '+contre Elizabeth I, d'#130'clenchant des tensions en Grande-Bretagne.',
    'DLa bataille de la mer du Nord : L''Armada espagnole pr'#130'pare son invasion de',
    '+l''Angleterre, mais l''invasion '#130'choue.',
    'DLa fameuse flotte espagnole de l'''#174'Invincible Armada'#175' est frapp'#130'e par de',
    '+violentes temp'#136'tes et un ouragan, causant la quasi destruction des navires',
    '+et des hommes.',
    'DL''Invincible Armada espagnole est d'#130'fait par la flotte anglaise, marquant',
    '+un tournant d'#130'cisif dans la guerre entre l''Angleterre et l''Espagne.',
    'DHenri IV fait sa conversion au catholicisme apr'#138's une s'#130'rie de guerres',
    '+civiles, d'#130'clarant "Paris vaut bien une messe".',
    'DLa bataille de Djerba entre les forces ottomanes et les Espagnols, l''une',
    '+des batailles navales majeures de l'''#130'poque.',
    'DWilliam Shakespeare commence '#133' r'#130'diger ses pi'#138'ces majeures, comme "Hamlet"',
    '+et "Romeo et Juliette".',
    'DHenri IV entre dans Paris, mettant fin '#133' la guerre de religion et',
    '+consolidant son pouvoir apr'#138's sa conversion au catholicisme.',
    'DLes premi'#138'res relations diplomatiques entre le Japon et l''Espagne',
    '+commencent, marqu'#130'es par l''arriv'#130'e de missionnaires et marchands.',
    'DLa guerre de religion en France continue entre catholiques et protestants,',
    '+mais Henri IV commence '#133' asseoir sa domination.',
    'DL'''#144'dit de Nantes est sign'#130' par Henri IV, accordant la libert'#130' de culte aux',
    '+protestants et mettant fin '#133' la guerre de religion.',
    'DLa fin des guerres contre les Turcs dans les Balkans, marquant la',
    '+stabilit'#130' en Europe centrale apr'#138's plusieurs si'#138'cles de conflits.',
    'DLa Compagnie des Indes orientales est fond'#130'e par les N'#130'erlandais pour',
    '+dominer le commerce en Asie.',
    'DL''Acte de la Compagnie des Indes orientales anglaises est cr'#130#130', marquant',
    '+l''expansion commerciale anglaise en Asie.',
    'D'#144'lisabeth I meurt, marquant la fin de la dynastie Tudor. Elle est',
    '+remplac'#130'e par Jacques I, d'#130'butant la dynastie des Stuart.',
    'DL''attentat de la poudre ou la conspiration des poudres '#130'choue, une',
    '+tentative de faire exploser le Parlement et de tuer le roi Jacques I.',
    'DFondation de Jamestown, la premi'#138're colonie anglaise permanente en',
    '+Am'#130'rique du Nord, dans ce qui deviendra la Virginie.',
    'DFondation de Qu'#130'bec par Samuel de Champlain, marquant le d'#130'but de la',
    '+colonisation fran'#135'aise en Am'#130'rique du Nord.',
    'DGalil'#130'e utilise son t'#130'lescope pour observer le ciel, marquant le d'#130'but de',
    '+l''astronomie moderne.',
    'DLouis XIII monte sur le tr'#147'ne de France apr'#138's la mort de son p'#138're Henri',
    '+IV.',
    'DLe Tsar Basile IV est renvers'#130' et tu'#130' pendant la p'#130'riode de troubles en',
    '+Russie, marquant la fin du temps des troubles.',
    'DLa guerre de Trente Ans commence avec des tensions croissantes entre',
    '+catholiques et protestants en Europe.',
    'DFondation de la mission de Sainte-Marie, marqu'#130'e par la rencontre des',
    '+missionnaires fran'#135'ais et des peuples autochtones, comme les Hurons.',
    'DGalil'#130'e est condamn'#130' par l'''#144'glise catholique pour ses id'#130'es',
    '+h'#130'liocentriques, marquant une censure importante pour ses d'#130'couvertes.',
    'DLe d'#130'but de la guerre de Trente Ans, un conflit majeur en Europe, opposant',
    '+les forces catholiques et protestantes.',
    'DPremiers esclaves africains arrivent '#133' Jamestown, marquant le d'#130'but du',
    '+syst'#138'me esclavagiste en Am'#130'rique du Nord.',
    'DLes P'#138'lerins arrivent '#133' Plymouth : Un groupe de Puritains anglais, les',
    '+P'#138'lerins du Mayflower, '#130'tablissent la colonie de Plymouth, en',
    '+Nouvelle-Angleterre, marquant l''un des premiers '#130'tablissements anglais',
    '+permanents en Am'#130'rique du Nord.',
    'DLa Compagnie n'#130'erlandaise des Indes occidentales est fond'#130'e : Cette',
    '+compagnie est cr'#130#130'e pour d'#130'velopper le commerce avec les colonies des',
    '+Am'#130'riques, notamment pour exploiter les ressources des Cara'#139'bes et de',
    '+l''Am'#130'rique du Sud.',
    'DCharles Ier monte sur le tr'#147'ne : A la mort de son p'#138're, Jacques Ier,',
    '+Charles Ier devient roi d''Angleterre. Son r'#138'gne sera marqu'#130' par des',
    '+conflits avec le Parlement et une politique autoritaire.',
    'DD'#130'but de la guerre de Trente Ans (phase espagnole) : La guerre',
    '+s''intensifie en Europe, notamment entre l''Espagne et les Provinces-Unies',
    '+(Pays-Bas), l''Espagne cherchant '#133' r'#130'tablir son autorit'#130' dans les',
    '+territoires hollandais.',
    'DCr'#130'ation de la Compagnie des Cent-Associ'#130's, visant '#133' '#130'tablir un commerce',
    '+florissant et '#133' renforcer la colonie en Nouvelle-France.',
    'DLa guerre des '#130'v'#136'ques en '#144'cosse : Le roi Charles Ier tente d''imposer une',
    '+liturgie anglicane en '#144'cosse, ce qui provoque une r'#130'bellion '#130'cossaise et',
    '+une guerre civile contre le gouvernement royal.',
    'DSi'#138'ge de La Rochelle : Louis XIII et le cardinal Richelieu m'#138'nent un si'#138'ge',
    '+contre la ville protestante de La Rochelle, marquant une victoire d'#130'cisive',
    '+pour le pouvoir royal et la fin de l''ind'#130'pendance politique des',
    '+protestants en France.',
    'DL'''#130'dit de Gr'#131'ce de Al'#138's : Cet '#130'dit met fin aux guerres de religion en',
    '+France en accordant la paix aux protestants, mais en les emp'#136'chant d''avoir',
    '+des places fortes, renfor'#135'ant ainsi l''autorit'#130' du roi.',
    'DMarie de M'#130'dicis est '#130'vinc'#130'e du pouvoir : Marie de M'#130'dicis, r'#130'gente du',
    '+royaume de France pendant la minorit'#130' de son fils Louis XIII, est',
    '+renvers'#130'e apr'#138's un conflit avec son fils et le cardinal Richelieu.',
    'DConqu'#136'te de Bagdad : L''Empire ottoman prend la ville de Bagdad, mettant',
    '+fin '#133' l''ind'#130'pendance de la r'#130'gion et consolidant son contr'#147'le sur l''Irak.',
    'DLa bataille de L'#129'tzen : Le g'#130'n'#130'ral Gustave II Adolphe de Su'#138'de remporte',
    '+une victoire d'#130'cisive contre les forces imp'#130'riales de l''Empire romain',
    '+germanique pendant la guerre de Trente Ans, mais le roi su'#130'dois est tu'#130,
    '+dans la bataille.',
    'DGalil'#130'e d'#130'fend sa th'#130'orie h'#130'liocentrique : Galil'#130'e est convoqu'#130' par',
    '+l''Inquisition romaine et condamn'#130' pour h'#130'r'#130'sie pour avoir soutenu la',
    '+th'#130'orie h'#130'liocentrique de Copernic, affirmant que la Terre tourne autour',
    '+du Soleil.',
    'DFondation de Trois-Rivi'#138'res, une autre '#130'tape clef dans la colonisation',
    '+fran'#135'aise et le d'#130'veloppement de la Nouvelle-France.',
    'DLe roi Louis XIII et le cardinal Richelieu choisissent le m'#130'ridien de',
    '+l'''#140'le de Fer ('#140'les Canaries) comme r'#130'f'#130'rence pour les cartes fran'#135'aises.',
    'DD'#130'but des guerres de religion en France : La guerre entre les protestants',
    '+et catholiques se poursuit, et Richelieu fait face '#133' des tensions',
    '+religieuses et politiques croissantes.',
    'DLa France entre en guerre contre l''Espagne : Le royaume de France, sous le',
    '+r'#138'gne de Louis XIII et son ministre le cardinal Richelieu, d'#130'clare la',
    '+guerre '#133' l''Espagne, marquant un point tournant dans la guerre de Trente',
    '+Ans.',
    'DLa peste noire frappe l''Europe : Une nouvelle '#130'pid'#130'mie de peste noire',
    '+d'#130'vaste l''Europe, tuant des milliers de personnes et provoquant une crise',
    '+sanitaire majeure.',
    'DLes '#130'meutes de l'''#144'glise '#130'cossaise : Le roi Charles Ier impose des r'#130'formes',
    '+religieuses controvers'#130'es en '#144'cosse, ce qui entra'#140'ne une r'#130'bellion et un',
    '+affrontement entre les '#144'cossais et l''arm'#130'e royale.',
    'DPremi'#138're guerre des '#130'v'#136'ques : Les tensions entre les '#144'cossais et',
    '+l''Angleterre culminent en une guerre commen'#135'ant par une r'#130'volte en '#144'cosse',
    '+contre les tentatives du roi Charles Ier d''imposer l''anglicanisme en',
    '+'#144'cosse.',
    'DLa R'#130'volution anglaise commence : Charles Ier d''Angleterre convoque le',
    '+Parlement long pour financer la guerre en '#144'cosse, mais ce dernier se',
    '+r'#130'volte contre l''absolutisme royal, marquant le d'#130'but de la guerre civile',
    '+anglaise.',
    'DR'#130'bellion irlandaise de 1641 : Un soul'#138'vement contre la domination',
    '+anglaise '#130'clate en Irlande, marquant le d'#130'but des conflits entre',
    '+catholiques irlandais et protestants anglais et '#130'cossais.',
    'DFondation de Montr'#130'al par Paul Chomedey de Maisonneuve, principalement',
    '+comme une mission religieuse et un poste de traite.',
    'DD'#130'but de la guerre civile anglaise : La guerre '#130'clate entre les partisans',
    '+du roi Charles Ier (les Cavaliers) et ceux du Parlement (les',
    '+Ronds-de-cuir), d'#130'clench'#130'e par des conflits sur le pouvoir politique et',
    '+religieux.',
    'DLouis XIV devient roi de France : A la mort de son p'#138're, Louis XIII, son',
    '+fils Louis XIV, '#131'g'#130' de 5 ans, devient roi de France sous la r'#130'gence de sa',
    '+m'#138're Anne d''Autriche et de son ministre Cardinal Mazarin.',
    'DConqu'#136'te de la Chine par les Mandchous : L''Empire mandchou envahit la',
    '+Chine et fonde la dynastie Qing, rempla'#135'ant la dynastie Ming, marquant un',
    '+tournant majeur dans l''histoire de la Chine.',
    'DBataille de Naseby : Une victoire d'#130'cisive des troupes parlementaires',
    '+dirig'#130'es par Oliver Cromwell contre l''arm'#130'e royale du roi Charles Ier,',
    '+marquant un tournant d'#130'cisif dans la guerre civile anglaise.',
    'DFin de la guerre civile anglaise : Charles Ier se rend aux forces',
    '+parlementaires, mettant fin '#133' la guerre civile anglaise. Cela marque le',
    '+d'#130'but d''une p'#130'riode d''instabilit'#130' politique.',
    'DPrisonnier du roi Charles Ier : Charles Ier est emprisonn'#130' par les',
    '+parlementaires, et la question de son r'#147'le dans le gouvernement devient un',
    '+point de discorde.',
    'DDeuxi'#138'me guerre civile anglaise : La guerre reprend entre les partisans du',
    '+roi Charles Ier et les parlementaires apr'#138's une tentative de r'#130'tablir son',
    '+autorit'#130'. La guerre se termine par la victoire des parlementaires.',
    'DEx'#130'cution de Charles Ier : Charles Ier est ex'#130'cut'#130' '#133' Whitehall '#133' Londres',
    '+par les parlementaires, marquant la fin de la monarchie anglaise et le',
    '+d'#130'but du Commonwealth sous la direction d''Oliver Cromwell.',
    'DBataille de Dunbar : Les forces parlementaires de Cromwell battent l''arm'#130'e',
    '+'#130'cossaise royaliste, consolidant ainsi le contr'#147'le de l''Angleterre sur',
    '+l'''#144'cosse.',
    'DBataille de Worcester : La d'#130'faite de l''arm'#130'e royaliste '#130'cossaise met fin',
    '+aux ambitions du roi Charles II de reprendre le tr'#147'ne, et il fuit en',
    '+France apr'#138's cette d'#130'faite d'#130'cisive.',
    'DGuerre anglo-n'#130'erlandaise : Le d'#130'but de la guerre entre l''Angleterre et',
    '+les Provinces-Unies (Pays-Bas) pour la domination des mers et du commerce',
    '+maritime.',
    'DCromwell devient Lord Protecteur : Apr'#138's la dissolution du Parlement,',
    '+Oliver Cromwell se d'#130'clare Lord Protecteur de l''Angleterre, marquant le',
    '+d'#130'but du Commonwealth sous une forme de gouvernement r'#130'publicain.',
    'DPax Hispanica : Un trait'#130' de paix est sign'#130' entre l''Espagne et les',
    '+Provinces-Unies apr'#138's plusieurs ann'#130'es de guerre, consolidant la position',
    '+des Pays-Bas et affaiblissant l''Espagne.',
    'DConqu'#136'te de la Jama'#139'que : L''Angleterre prend possession de la Jama'#139'que',
    '+apr'#138's une invasion r'#130'ussie, marquant le d'#130'but de la colonisation anglaise',
    '+de l'''#140'le.',
    'DFin de la r'#130'gence de Mazarin : La r'#130'gence de Cardinal Mazarin prend fin',
    '+apr'#138's sa mort, et Louis XIV prend enfin le contr'#147'le de la France.',
    'DCromwell re'#135'oit l''offre de la couronne : Oliver Cromwell re'#135'oit une',
    '+proposition pour devenir roi d''Angleterre, mais il refuse, pr'#130'f'#130'rant',
    '+maintenir la r'#130'publique.',
    'DMort de Cromwell : Oliver Cromwell meurt, et son fils Richard Cromwell',
    '+devient Lord Protecteur, mais il n''arrive pas '#133' maintenir le pouvoir, ce',
    '+qui m'#138'ne '#133' la restauration de la monarchie.',
    'DRestauration du Parlement : Apr'#138's une p'#130'riode d''instabilit'#130' et de luttes',
    '+pour le pouvoir, le Parlement est restaur'#130', et la monarchie est en route',
    '+pour son r'#130'tablissement avec le retour de Charles II.',
    'DAdam Dollard des Ormeaux et une petite troupe de Canadiens se battent',
    '+courageusement lors de la bataille de Long Sault contre les Iroquois, dans',
    '+un acte h'#130'ro'#139'que symbolisant la r'#130'sistance fran'#135'aise en Nouvelle-France.',
    'DRestauration de la monarchie anglaise : Apr'#138's la guerre civile et la',
    '+p'#130'riode du Commonwealth sous Oliver Cromwell, Charles II est restaur'#130' sur',
    '+le tr'#147'ne d''Angleterre, marquant la fin de l'''#138're r'#130'publicaine.',
    'DLouis XIV commence son r'#138'gne personnel apr'#138's la mort de son ministre, le',
    '+cardinal Mazarin, consolidant son pouvoir absolu et commen'#135'ant la',
    '+construction de Versailles.',
    'DLa Compagnie des Indes orientales re'#135'oit la charte royale, '#130'tablissant un',
    '+contr'#147'le colonial anglais sur les terres en Asie.',
    'DLouis XIV cr'#130'e le gouvernement royal en Nouvelle-France, transformant la',
    '+colonie en un royaume sous l''autorit'#130' directe du roi de France.',
    'DColonie de la Nouvelle-France : Jean-Baptiste Colbert cr'#130'e la Compagnie',
    '+des Indes occidentales, facilitant la colonisation de la Nouvelle-France',
    '+et la croissance du commerce.',
    'DLa grande peste de Londres fait de nombreuses victimes, tuant pr'#138's de 100',
    '+000 personnes et plongeant la ville dans une grande crise sanitaire.',
    'DLe Grand Incendie de Londres d'#130'truit une grande partie de la ville, y',
    '+compris 87 '#130'glises, 13 000 maisons, mais il ouvre la voie '#133' une nouvelle',
    '+reconstruction de la capitale anglaise.',
    'DFondation de l''Observatoire de Paris, qui deviendra la r'#130'f'#130'rence pour le',
    '+m'#130'ridien de Paris.',
    'DLa guerre de D'#130'volution entre la France et l''Espagne : Louis XIV',
    '+revendique les Pays-Bas espagnols, mais la guerre se termine par la paix',
    '+de Aix-la-Chapelle, et la France obtient quelques territoires.',
    'DTrait'#130' d''Aix-la-Chapelle : Le trait'#130' met fin '#133' la guerre de D'#130'volution',
    '+entre la France et l''Espagne, c'#130'dant certaines r'#130'gions aux Fran'#135'ais,',
    '+notamment La Franche-Comt'#130'.',
    'DCr'#130'ation de la Compagnie de la Baie d''Hudson, une entreprise anglaise qui',
    '+rivalisera avec la Nouvelle-France dans le commerce des fourrures.',
    'DLe Trait'#130' de Douvres entre Charles II d''Angleterre et Louis XIV de France,',
    '+o'#151' Charles II accepte de soutenir la France contre les N'#130'erlandais en',
    '+'#130'change d''une aide militaire et financi'#138're.',
    'DGuerre franco-n'#130'erlandaise : Louis XIV attaque les Provinces-Unies',
    '+(Pays-Bas) avec l''aide de l''Angleterre, mais les N'#130'erlandais r'#130'sistent, en',
    '+grande partie gr'#131'ce '#133' leur syst'#138'me de digues et '#133' la strat'#130'gie de',
    '+Guillaume III d''Orange.',
    'DLe "Code Louis" : Louis XIV met en place une s'#130'rie de r'#130'formes',
    '+l'#130'gislatives connues sous le nom de Code Louis, un ensemble de lois visant',
    '+'#133' renforcer l''autorit'#130' royale.',
    'DLe trait'#130' de Nim'#138'gue : Il met fin '#133' la guerre franco-n'#130'erlandaise,',
    '+consolidant les gains territoriaux de la France, notamment en Flandre.',
    'DLa guerre franco-su'#130'doise d'#130'bute lorsque la France entre en guerre contre',
    '+la Su'#138'de. Cela fait partie des efforts de Louis XIV pour dominer l''Europe',
    '+du Nord.',
    'DLa r'#130'volte de Becknell : Les colons portugais r'#130'priment la r'#130'bellion des',
    '+esclaves dans la r'#130'gion de Bahia (Br'#130'sil).',
    'DMariage de Marie de Mod'#138'ne avec Jacques II, futur roi d''Angleterre,',
    '+consolidant ainsi la relation entre l''Angleterre et l''Espagne.',
    'DTrait'#130' de Nim'#138'gue : Ce trait'#130' met fin '#133' plusieurs conflits en Europe,',
    '+notamment la guerre entre la France et les Provinces-Unies, et la guerre',
    '+franco-su'#130'doise, consolidant l''influence de la France.',
    'DLe habeas corpus : Le Parlement anglais adopte une loi fondamentale',
    '+appel'#130'e Habeas Corpus Act, qui prot'#138'ge la libert'#130' individuelle et limite',
    '+les pouvoirs arbitraires du roi et de l'''#144'tat.',
    'DLe Roi Soleil Louis XIV fait construire le Palais de Versailles,',
    '+consolidant sa position de monarque absolu et symbolisant le pouvoir de la',
    '+monarchie fran'#135'aise.',
    'DLe si'#138'ge de Vienne par les Ottomans est lev'#130' par les forces europ'#130'ennes',
    '+men'#130'es par le prince Eug'#138'ne de Savoie, marquant la fin de l''expansion',
    '+ottomane en Europe centrale.',
    'DR'#130'vocation de l'''#144'dit de Nantes par Louis XIV, mettant fin '#133' la tol'#130'rance',
    '+religieuse pour les protestants et entra'#140'nant des pers'#130'cutions massives',
    '+contre les Huguenots.',
    'DLes Ottomans d'#130'truisent le Parth'#130'non '#133' Ath'#138'nes lors d''un bombardement',
    '+pendant la guerre contre la R'#130'publique de Venise.',
    'DLe Glorious Revolution : Guillaume d''Orange d'#130'barque en Angleterre,',
    '+chassant Jacques II et prenant le tr'#147'ne. Cette r'#130'volution '#130'tablit le',
    '+r'#130'gime parlementaire en Angleterre.',
    'DBill of Rights adopt'#130'e, limitant les pouvoirs du monarque et '#130'tablissant',
    '+les principes d''un gouvernement constitutionnel, solidifiant le r'#147'le du',
    '+parlement.',
    'DGuerres de la Ligue d''Augsbourg et le d'#130'but des guerres coloniales',
    '+franco-anglaises en Am'#130'rique du Nord, incluant des raids et des attaques',
    '+contre les colonies anglaises.',
    'DLa bataille de Boyne se d'#130'roule, o'#151' Guillaume III d''Orange d'#130'fait Jacques',
    '+II d''Angleterre, consolidant la domination protestante en Irlande.',
    'DFrontenac d'#130'fend Qu'#130'bec contre l''attaque de William Phips, un commandant',
    '+anglais, pendant le si'#138'ge de Qu'#130'bec. La victoire fran'#135'aise est un moment',
    '+clef de la r'#130'sistance face aux forces britanniques.',
    'DLa r'#130'volte des Camisards '#130'clate dans le sud de la France en r'#130'ponse '#133' la',
    '+r'#130'pression violente des protestants par Louis XIV.',
    'DCr'#130'ation de la Banque d''Angleterre, marquant un tournant dans le syst'#138'me',
    '+bancaire mondial et contribuant '#133' l''essor '#130'conomique du Royaume-Uni.',
    'DLe Trait'#130' de Ryswick met fin '#133' la guerre de la Ligue d''Augsbourg entre la',
    '+France et ses adversaires europ'#130'ens. Il r'#130'tablit les fronti'#138'res de',
    '+l''ancienne situation pr'#130'-guerre.',
    'DPierre le Grand inaugure sa premi'#138're grande r'#130'forme, en se rendant '#133,
    '+Amsterdam pour apprendre la construction navale, marquant le d'#130'but de la',
    '+modernisation de la Russie.',
    'DLe Trait'#130' de Karlowitz met fin '#133' la guerre austro-turque, red'#130'finissant',
    '+les fronti'#138'res en Europe centrale et marquant la fin de l''expansion',
    '+ottomane en Europe.',
    'DLe d'#130'but de la Grande Guerre du Nord, qui oppose principalement la Su'#138'de',
    '+et une coalition comprenant la Russie, la Pologne et le Danemark, marquant',
    '+le d'#130'clin de la puissance su'#130'doise en Europe du Nord.',
    'DLa loi d'''#130'tablissement (Act of Settlement) est adopt'#130'e, interdisant les',
    '+catholiques d''ascensionner au tr'#147'ne d''Angleterre et affirmant la',
    '+succession protestante.',
    'DTrait'#130' de paix de Montr'#130'al, sign'#130' entre la France et les nations',
    '+am'#130'rindiennes, mettant fin aux conflits et assurant la stabilit'#130' pour les',
    '+Fran'#135'ais.',
    'DPierre le Grand fonde la ville de Saint-P'#130'tersbourg, qui deviendra la',
    '+capitale de la Russie.',
    'DLa bataille de Blenheim a lieu, o'#151' les forces alli'#130'es, dirig'#130'es par le duc',
    '+de Marlborough et le prince Eug'#138'ne de Savoie, remportent une victoire',
    '+d'#130'cisive contre l''arm'#130'e fran'#135'aise, marquant un tournant dans la Guerre de',
    '+Succession d''Espagne.',
    'DL''Acte d''Union est adopt'#130', unifiant le Royaume de Grande-Bretagne et le',
    '+Royaume d'''#144'cosse pour former le Royaume-Uni de Grande-Bretagne.',
    'DTrait'#130' d''Utrecht, o'#151' la France c'#138'de plusieurs territoires, dont',
    '+Terre-Neuve, '#133' la Grande-Bretagne, r'#130'duisant l'''#130'tendue de la',
    '+Nouvelle-France.',
    'DGeorges Ier devient roi d''Angleterre, marquant le d'#130'but de la dynastie des',
    '+Hanovre.',
    'DLa R'#130'volte des Camisards '#130'clate dans le sud de la France, un soul'#138'vement',
    '+protestant contre la r'#130'pression religieuse des Huguenots sous Louis XIV.',
    'DLa mort de Louis XIV met fin '#133' son r'#138'gne de 72 ans, le plus long de',
    '+l''histoire de France, et marque le d'#130'but du r'#138'gne de son',
    '+arri'#138're-petit-fils, Louis XV.',
    'DPierre le Grand impose de grandes r'#130'formes militaires et administratives',
    '+en Russie, visant '#133' moderniser le pays et en faire une grande puissance',
    '+europ'#130'enne.',
    'DPremi'#138're utilisation du m'#130'ridien de Paris comme r'#130'f'#130'rence officielle pour',
    '+les cartes fran'#135'aises.',
    'DCrise du syst'#138'me de Law : effondrement du syst'#138'me '#130'conomique bas'#130' sur la',
    '+Banque g'#130'n'#130'rale et la Compagnie des Indes, provoquant une panique',
    '+financi'#138're.',
    'DGrande peste de Marseille : derni'#138're grande '#130'pid'#130'mie de peste en France,',
    '+causant environ 100 000 morts en Provence.',
    'DFin de la Grande guerre du Nord (1700-1721) : la Su'#138'de perd son statut de',
    '+grande puissance face '#133' la Russie de Pierre le Grand.',
    'DD'#130'but du r'#138'gne de l''empereur Yongzheng de la dynastie Qing (jusqu''en',
    '+1735), poursuivant la consolidation du pouvoir central.',
    'DMort de Pierre le Grand, laissant le tr'#147'ne '#133' sa femme Catherine Ire de',
    '+Russie.',
    'DMort du roi George Ier, son fils George II lui succ'#138'de sur le tr'#147'ne',
    '+britannique.',
    'DNaissance de Louis XV, qui r'#138'gnera jusqu''en 1774 et marquera le d'#130'but du',
    '+d'#130'clin de la monarchie fran'#135'aise.',
    'DD'#130'but de la Guerre de Succession de Pologne (1733-1738) entre la France et',
    '+l''Autriche pour le tr'#147'ne polonais.',
    'DD'#130'but du r'#138'gne de l''empereur Qianlong, qui poursuivra l''expansion',
    '+territoriale de la Chine.',
    'DPublication du Trait'#130' des trois imposteurs, un texte philosophique',
    '+remettant en question les religions monoth'#130'istes.',
    'DD'#130'but de la guerre de l''oreille de Jenkins, conflit naval entre la',
    '+Grande-Bretagne et l''Espagne dans les Cara'#139'bes.',
    'DGuerre de Succession d''Autriche, o'#151' la Nouvelle-France participe aux',
    '+luttes europ'#130'ennes, notamment en Am'#130'rique du Nord.',
    'DD'#130'but de la guerre de Succession d''Autriche apr'#138's la mont'#130'e sur le tr'#147'ne',
    '+de Marie-Th'#130'r'#138'se d''Autriche, contest'#130'e par plusieurs puissances',
    '+europ'#130'ennes.',
    'DD'#130'but des exp'#130'ditions russes en Alaska, marquant les premi'#138'res',
    '+explorations europ'#130'ennes de la r'#130'gion.',
    'DD'#130'but de la guerre de la Conqu'#136'te, entre la France et la Grande-Bretagne,',
    '+qui marquera les derni'#138'res grandes batailles avant la chute de la',
    '+Nouvelle-France.',
    'DPrise de Louisbourg par les Britanniques, un fort strat'#130'gique contr'#147'lant',
    '+l''acc'#138's au fleuve Saint-Laurent.',
    'DTrait'#130' d''Aix-la-Chapelle, mettant fin '#133' la guerre de Succession d''Autriche',
    '+et restituant Louisbourg '#133' la France.',
    'DPublication du premier volume de l''Encyclop'#130'die dirig'#130'e par Diderot et',
    '+d''Alembert, ouvre majeure des Lumi'#138'res.',
    'DD'#130'but de la guerre de la Conqu'#136'te (ou guerre de Sept Ans en Am'#130'rique)',
    '+entre Fran'#135'ais et Britanniques pour le contr'#147'le des territoires',
    '+nord-am'#130'ricains.',
    'DD'#130'but du Grand D'#130'rangement, la d'#130'portation massive des Acadiens par les',
    '+Britanniques.',
    'DD'#130'but de la guerre de Sept Ans, un conflit mondial opposant la France, la',
    '+Grande-Bretagne, la Prusse, l''Autriche et d''autres nations.',
    'DBataille des Plaines d''Abraham '#133' Qu'#130'bec, o'#151' les forces britanniques',
    '+battent les Fran'#135'ais, marquant le d'#130'but de la fin pour la Nouvelle-France.',
    'DCapitulation de Montr'#130'al : Fin de la Nouvelle-France, les Britanniques',
    '+prennent officiellement le contr'#147'le du territoire.',
    'DTrait'#130' de Paris, la France c'#138'de la Nouvelle-France '#133' la Grande-Bretagne,',
    '+marquant la fin de la domination fran'#135'aise en Am'#130'rique du Nord.',
    'DStamp Act (Loi du Timbre) impos'#130' par le Royaume-Uni, provoquant un fort',
    '+m'#130'contentement des colons am'#130'ricains.',
    'DD'#130'but du premier voyage du capitaine James Cook, une exp'#130'dition',
    '+d''exploration et de cartographie.',
    'DJames Cook atteint la c'#147'te est de l''Australie et la revendique pour la',
    '+Grande-Bretagne.',
    'DBoston Tea Party : Les colons am'#130'ricains protestent contre les taxes',
    '+britanniques en jetant des cargaisons de th'#130' dans le port.',
    'DPremier Congr'#138's continental, r'#130'unissant les repr'#130'sentants des colonies',
    '+am'#130'ricaines pour organiser la r'#130'sistance contre la Grande-Bretagne.',
    'DActe de Qu'#130'bec, permettant la reconnaissance du catholicisme et de la',
    '+langue fran'#135'aise dans la province britannique du Qu'#130'bec.',
    'DD'#130'but de la Guerre d''ind'#130'pendance am'#130'ricaine apr'#138's les premi'#138'res batailles',
    '+contre les Britanniques.',
    'DD'#130'claration d''ind'#130'pendance des '#144'tats-Unis, sign'#130'e le 4 juillet, proclamant',
    '+la s'#130'paration des treize colonies d''avec la Grande-Bretagne.',
    'DLa France entre en guerre aux c'#147't'#130's des insurg'#130's am'#130'ricains, reconnaissant',
    '+officiellement l''ind'#130'pendance des '#144'tats-Unis.',
    'DArriv'#130'e des troupes fran'#135'aises command'#130'es par Rochambeau pour soutenir la',
    '+guerre d''ind'#130'pendance am'#130'ricaine.',
    'DBataille de Yorktown : Victoire d'#130'cisive des forces am'#130'ricaines et',
    '+fran'#135'aises contre les Britanniques, marquant la fin effective de la guerre',
    '+d''ind'#130'pendance des '#144'tats-Unis.',
    'DTrait'#130' de Paris : Fin officielle de la guerre d''ind'#130'pendance am'#130'ricaine,',
    '+la Grande-Bretagne reconna'#140't l''ind'#130'pendance des '#144'tats-Unis.',
    'DAdoption de la Constitution des '#144'tats-Unis, '#130'tablissant un gouvernement',
    '+f'#130'd'#130'ral fort et les bases du syst'#138'me politique am'#130'ricain.',
    'DD'#130'but de la R'#130'volution fran'#135'aise avec la convocation des '#144'tats g'#130'n'#130'raux,',
    '+suivie de la prise de la Bastille le 14 juillet.',
    'DFondation de Washington D.C. par le Residence Act, choisissant cette ville',
    '+comme future capitale f'#130'd'#130'rale des '#144'tats-Unis.',
    'DAdoption de la Constitution fran'#135'aise, instaurant une monarchie',
    '+constitutionnelle, mais les tensions politiques restent vives.',
    'DR'#130'volution ha'#139'tienne : D'#130'but des r'#130'voltes d''esclaves men'#130'es par Toussaint',
    '+Louverture, premi'#138're '#130'tape vers l''ind'#130'pendance d''Ha'#139'ti.',
    'DProclamation de la R'#130'publique fran'#135'aise apr'#138's la chute de la monarchie.',
    '+D'#130'but des guerres r'#130'volutionnaires contre les monarchies europ'#130'ennes.',
    'DEx'#130'cution de Louis XVI et d'#130'but de la Terreur, p'#130'riode de r'#130'pression',
    '+politique men'#130'e par le gouvernement r'#130'volutionnaire.',
    'DChute de Robespierre et fin de la Terreur, marquant une transition vers un',
    '+r'#130'gime plus mod'#130'r'#130'.',
    'DCampagne d''Italie de Napol'#130'on Bonaparte, marquant son ascension comme',
    '+strat'#138'ge militaire de premier plan.',
    'DCoup d'''#144'tat du 18 Brumaire : Napol'#130'on Bonaparte prend le pouvoir et met',
    '+fin au Directoire, '#130'tablissant le Consulat.',
    'DLe gouvernement f'#130'd'#130'ral am'#130'ricain s''installe '#133' Washington D.C., marquant',
    '+son r'#147'le officiel de capitale des '#144'tats-Unis.',
    'DInvention de la pile '#130'lectrique par Alessandro Volta, premi'#138're source',
    '+d'''#130'nergie '#130'lectrique continue.',
    'DNapol'#130'on Bonaparte installe le Consulat, consolidant son pouvoir avant de',
    '+devenir empereur.',
    'DNapol'#130'on Bonaparte se couronne empereur des Fran'#135'ais lors d''une c'#130'r'#130'monie',
    '+'#133' Notre-Dame de Paris.',
    'DInvasion de la Russie par Napol'#130'on, une campagne militaire qui se soldera',
    '+par un d'#130'sastre pour l''arm'#130'e fran'#135'aise.',
    'DAbdication de Napol'#130'on Bonaparte, apr'#138's la d'#130'faite militaire, et son exil',
    '+sur l'''#140'le d''Elbe.',
    'D'#144'ruption du volcan Tambora, une des plus puissantes '#130'ruptions volcaniques',
    '+de l''histoire, qui entra'#140'nera '#174'L'''#130't'#130' sans soleil'#175' en 1816.',
    'DL'''#130't'#130' sans soleil, caus'#130' par l'''#130'ruption du Tambora, entra'#140'nant des',
    '+temp'#130'ratures extr'#136'mement basses et des mauvaises r'#130'coltes.',
    'DD'#130'but du mouvement des pionniers vers l''Ouest avec l''expansion vers la',
    '+r'#130'gion du Midwest.',
    'DCession de la Floride par l''Espagne aux '#144'tats-Unis, via le trait'#130,
    '+Adams-On'#161's.',
    'DPremi'#138're exp'#130'dition confirm'#130'e au p'#147'le Sud, men'#130'e par Edward Bransfield,',
    '+marquant un pas important dans l''exploration polaire.',
    'DDoctrine Monroe, d'#130'clarant que toute intervention europ'#130'enne dans les',
    '+affaires am'#130'ricaines serait per'#135'ue comme une agression.',
    'DR'#130'volution de Juillet en France, entra'#140'nant l''abdication de Charles X et',
    '+l''instauration de la monarchie de Juillet sous Louis-Philippe.',
    'DAccession de la Reine Victoria au tr'#147'ne, marquant le d'#130'but de l'''#138're',
    '+victorienne, une p'#130'riode de grand d'#130'veloppement industriel et social.',
    'DR'#130'bellions des Patriotes au Bas-Canada (Qu'#130'bec), mouvement de r'#130'sistance',
    '+contre les autorit'#130's britanniques pour plus de droits politiques.',
    'DGrande Famine en Irlande, caus'#130'e par la maladie de la pomme de terre,',
    '+menant '#133' une grave crise alimentaire et '#133' une '#130'migration massive.',
    'DD'#130'but de la guerre am'#130'ricano-mexicaine apr'#138's des diff'#130'rends territoriaux,',
    '+notamment concernant le Texas.',
    'DR'#130'volution de 1848 en France, aboutissant '#133' l''abdication de Louis-Philippe',
    '+et la proclamation de la Deuxi'#138'me R'#130'publique.',
    'DVagues de r'#130'volutions de 1848, avec des soul'#138'vements dans toute l''Europe,',
    '+appelant '#133' des r'#130'formes politiques et sociales.',
    'DAdoption de la Loi sur les esclaves fugitifs, augmentant les tensions sur',
    '+la question de l''esclavage aux '#144'tats-Unis, et pr'#130'cipitant la guerre',
    '+civile.',
    'DOuverture du Japon aux '#130'changes commerciaux avec les '#144'tats-Unis, apr'#138's',
    '+l''arriv'#130'e de la flotte de Matthew Perry, mettant fin '#133' la politique de',
    '+fermeture.',
    'DR'#130'volte des Cipayes en Inde, un soul'#138'vement contre la domination',
    '+britannique, qui sera r'#130'prim'#130', mais marquera le d'#130'but de la r'#130'sistance '#133,
    '+l''Empire britannique.',
    'DD'#130'but de la guerre civile am'#130'ricaine entre l''Union et les '#144'tats',
    '+conf'#130'd'#130'r'#130's, principalement '#133' cause des tensions sur l''esclavage.',
    'DProclamation d'''#130'mancipation par Abraham Lincoln, d'#130'clarant l''abolition de',
    '+l''esclavage dans les '#144'tats du Sud.',
    'DFin de la guerre civile am'#130'ricaine avec la d'#130'faite de la Conf'#130'd'#130'ration et',
    '+l''abolition de l''esclavage, suivie de la Reconstruction du Sud.',
    'DCompromis austro-hongrois, '#130'tablissant la double monarchie',
    '+d''Autriche-Hongrie, unifi'#130'e sous le r'#138'gne de Fran'#135'ois-Joseph.',
    'DConf'#130'd'#130'ration du Canada, cr'#130'ation du Dominion du Canada avec le Qu'#130'bec',
    '+comme l''une de ses provinces fondatrices.',
    'DUnification de l''Italie, avec la prise de Rome et la d'#130'claration de',
    '+l''Italie comme un '#144'tat unifi'#130' sous le roi Victor-Emmanuel II.',
    'DProclamation de l''Empire Allemand '#133' Versailles apr'#138's la guerre',
    '+franco-prussienne, sous l''empereur Guillaume Ier.',
    'DR'#130'formes de Tanzimat dans l''Empire ottoman, visant '#133' moderniser le syst'#138'me',
    '+administratif et juridique sous le sultan Abd'#129'laziz.',
    'DGuerre anglo-zouloue en Afrique, marqu'#130'e par la victoire initiale des',
    '+Zoulous, avant l''intervention britannique d'#130'cisive.',
    'DAssassinat du pr'#130'sident James A. Garfield, bless'#130' par balle et d'#130'c'#130'd'#130,
    '+apr'#138's des complications m'#130'dicales.',
    'DCr'#130'ation de la Triple Alliance, pacte militaire entre l''Allemagne,',
    '+l''Autriche-Hongrie et l''Italie.',
    'D'#144'ruption du Krakatoa, provoquant un tsunami et des changements climatiques',
    '+mondiaux.',
    'DLors de la Conf'#130'rence internationale du m'#130'ridien, le m'#130'ridien de Greenwich',
    '+est adopt'#130' comme m'#130'ridien d''origine universel par 22 nations sur 25. La',
    '+France refuse et continue d''utiliser le m'#130'ridien de Paris.',
    'DFondation du Congr'#138's national indien, futur moteur du mouvement pour',
    '+l''ind'#130'pendance de l''Inde.',
    'DMassacre de Haymarket '#133' Chicago, '#130'v'#130'nement marquant pour le mouvement',
    '+ouvrier et l''origine du 1er mai comme f'#136'te du travail.',
    'DAbolition de l''esclavage au Br'#130'sil, dernier pays des Am'#130'riques '#133' le faire,',
    '+par la "Loi d''Or".',
    'DInauguration de la tour Eiffel, embl'#138'me de Paris construite pour',
    '+l''Exposition universelle.',
    'DMassacre de Wounded Knee, dernier grand affrontement entre l''arm'#130'e',
    '+am'#130'ricaine et les Sioux Lakota.',
    'DFondation du mouvement scout par Robert Baden-Powell, qui inspirera les',
    '+'#130'claireurs du XXe si'#138'cle.',
    'DPremi'#138're reconnaissance du droit de vote des femmes, une avanc'#130'e majeure',
    '+pour les droits civiques.',
    'DAffaire Dreyfus, scandale judiciaire et politique autour d''un officier',
    '+juif faussement accus'#130' d''espionnage.',
    'DPremiers Jeux olympiques modernes '#133' Ath'#138'nes, sous l''impulsion de Pierre de',
    '+Coubertin.',
    'DNikola Tesla d'#130'pose un brevet pour la transmission sans fil d'''#130'nergie, un',
    '+concept r'#130'volutionnaire.',
    'DGuerre hispano-am'#130'ricaine, qui m'#138'ne '#133' l''ind'#130'pendance de Cuba et '#133,
    '+l''expansion coloniale des '#144'tats-Unis.',
    'DD'#130'but de la Seconde Guerre des Boers, conflit entre les Britanniques et',
    '+les Afrikaners pour le contr'#147'le de l''Afrique du Sud.',
    'DLes Boxers se soul'#138'vent contre les puissances imp'#130'rialistes.',
    'DFormulation de la th'#130'orie des quanta par Max Planck, marquant le d'#130'but de',
    '+la physique quantique.',
    'DMort de la Reine Victoria, remplac'#130'e par '#144'douard VII.',
    'DLes fr'#138'res Wright r'#130'alisent leur premier vol motoris'#130'.',
    'DGuerre russo-japonaise, avec une victoire d'#130'cisive du Japon.',
    'DAlbert Einstein publie la th'#130'orie de la relativit'#130' restreinte,',
    '+introduisant l'''#130'quation E = mc2.',
    'DR'#130'volution de 1905, marqu'#130'e par des gr'#138'ves et des r'#130'voltes populaires.',
    'DGrand schisme entre l'''#144'glise catholique et l'''#144'glise orthodoxe.',
    'DL''Automobile devient accessible avec la production de masse de la Ford',
    '+Model T.',
    'DLa R'#130'volution chinoise renverse la dynastie Qing.',
    'DLe Titanic coule apr'#138's avoir heurt'#130' un iceberg, tuant plus de 1 500',
    '+personnes.',
    'DD'#130'but de la Premi'#138're Guerre mondiale apr'#138's l''assassinat de l''archiduc',
    '+Fran'#135'ois-Ferdinand '#133' Sarajevo.',
    'DD'#130'but du g'#130'nocide des Arm'#130'niens.',
    'DAlbert Einstein publie la relativit'#130' g'#130'n'#130'rale, qui r'#130'volutionne notre',
    '+compr'#130'hension de la gravit'#130'.',
    'DLa R'#130'volution d''Octobre am'#138'ne les Bolcheviks au pouvoir.',
    'DFin de la Premi'#138're Guerre mondiale, Armistice sign'#130' le 11 novembre.',
    'DPand'#130'mie de grippe espagnole, infectant environ un tiers de la population',
    '+mondiale.',
    'DLe Trait'#130' de Versailles met fin '#133' la guerre. La Soci'#130't'#130' des Nations est',
    '+cr'#130#130'e. L''utilisation g'#130'n'#130'ralis'#130'e du passeport se r'#130'pand apr'#138's la guerre,',
    '+avec des contr'#147'les plus stricts des d'#130'placements internationaux.',
    'DPremier signal radio transatlantique re'#135'u, une avanc'#130'e dans la',
    '+communication sans fil.',
    'DApr'#138's des d'#130'cennies de lutte pour les droits civiques, en particulier',
    '+l''extension du droit de vote, le 19e amendement est ratifi'#130', permettant',
    '+aux femmes am'#130'ricaines de voter pour la premi'#138're fois lors des '#130'lections',
    '+nationales de 1920.',
    'DD'#130'but de la politique de NEP (Nouvelle Politique '#144'conomique) de L'#130'nine en',
    '+URSS.',
    'DStaline prend progressivement le pouvoir en URSS apr'#138's la mort de L'#130'nine.',
    'DCoup de Munich men'#130' par Hitler. Tentative '#130'chou'#130'e de renverser le',
    '+gouvernement.',
    'DMort de L'#130'nine, d'#130'but de la lutte pour la succession entre Staline et',
    '+Trotski.',
    'DLongue Marche des troupes communistes chinoises sous la direction de Mao',
    '+Zedong.',
    'DKrach boursier du 29 octobre, marquant le d'#130'but de la Grande D'#130'pression.',
    'DSalt March de Gandhi, un acte de d'#130'sob'#130'issance civile contre la taxe sur',
    '+le sel impos'#130'e par les Britanniques.',
    'DHitler devient chancelier de l''Allemagne, d'#130'but de l''ascension du r'#130'gime',
    '+nazi.',
    'DD'#130'but de la guerre civile espagnole, opposant les r'#130'publicains aux',
    '+nationalistes de Franco.',
    'DInvasion japonaise de la Chine, marqu'#130'e par le massacre de Nankin.',
    'DAnnexion de l''Autriche par l''Allemagne nazie (Anschluss).',
    'DInvasion de la Pologne par l''Allemagne nazie, d'#130'clenchant la Seconde',
    '+Guerre mondiale.',
    'DBataille de France : Invasion par les forces allemandes et chute rapide de',
    '+la France.',
    'DAttaque de Pearl Harbor par le Japon, entra'#140'nant l''entr'#130'e en guerre des',
    '+'#144'tats-Unis dans la Seconde Guerre mondiale.',
    'DBataille de Midway : Victoire strat'#130'gique des '#144'tats-Unis contre le Japon,',
    '+un tournant majeur dans la guerre du Pacifique.',
    'DD'#130'barquement de Normandie (D-Day), les alli'#130's lancent l''invasion de',
    '+l''Europe occup'#130'e par les nazis.',
    'DFin de la Seconde Guerre mondiale avec la capitulation de l''Allemagne en',
    '+mai et du Japon en septembre apr'#138's les bombardements atomiques d''Hiroshima',
    '+et Nagasaki.',
    'DInd'#130'pendance de l''Inde vis-'#133'-vis du Royaume-Uni, dirig'#130'e par Jawaharlal',
    '+Nehru et le Mahatma Gandhi.',
    'DCr'#130'ation de l'''#144'tat d''Isra'#137'l et d'#130'but du conflit isra'#130'lo-arabe.',
    'DGuerre de Cor'#130'e commence, opposant le Nord communiste soutenu par la Chine',
    '+et l''URSS, et le Sud soutenu par les '#144'tats-Unis et les Nations unies.',
    'DStaline meurt, fin de son r'#138'gne autoritaire en Union sovi'#130'tique, et d'#130'but',
    '+de la Guerre froide entre l''URSS et les '#144'tats-Unis.',
    'DBataille de Dien Bien Phu met fin '#133' la domination coloniale fran'#135'aise en',
    '+Indochine et aboutit '#133' la cr'#130'ation du Vietnam divis'#130'.',
    'DCr'#130'ation du Pacte de Varsovie en r'#130'ponse '#133' l''OTAN, consolidant l''alliance',
    '+militaire des pays communistes sous l''URSS.',
    'DCrise de Suez, l'''#144'gypte nationalise le canal de Suez, entra'#140'nant une',
    '+intervention militaire de la France, du Royaume-Uni et d''Isra'#137'l.',
    'DTrait'#130' de Rome, cr'#130'ation de la Communaut'#130' '#130'conomique europ'#130'enne (CEE),',
    '+'#130'tape importante dans l''int'#130'gration '#130'conomique europ'#130'enne.',
    'DR'#130'volution cubaine, Fidel Castro prend le pouvoir apr'#138's avoir renvers'#130' le',
    '+dictateur Fulgencio Batista.',
    'DInd'#130'pendance de nombreux pays africains, marqu'#130'e par l'''#130'mancipation de',
    '+pays comme le Congo et le S'#130'n'#130'gal de la domination coloniale europ'#130'enne.',
    'DR'#130'volution tranquille, p'#130'riode de r'#130'formes sociales et '#130'conomiques au',
    '+Qu'#130'bec, marqu'#130'e par une prise de contr'#147'le par le gouvernement provincial',
    '+sur l'''#130'ducation et la sant'#130'.',
    'DConstruction du mur de Berlin, s'#130'parant Berlin en deux, un symbole de la',
    '+division de l''Europe pendant la Guerre froide.',
    'DAssassinat de John F. Kennedy, pr'#130'sident des '#144'tats-Unis, marquant un',
    '+tournant dans l''histoire am'#130'ricaine et mondiale.',
    'DEscalade de l''implication am'#130'ricaine dans la guerre du Vietnam apr'#138's',
    '+l''incident du Golfe du Tonkin.',
    'DD'#130'but de l''engagement militaire massif des '#144'tats-Unis dans la guerre du',
    '+Vietnam, avec l''envoi de troupes de combat.',
    'DGuerre des Six Jours, Isra'#137'l remporte une victoire d'#130'cisive contre les',
    '+'#144'tats arabes, occupent J'#130'rusalem-Est, la Cisjordanie et Gaza.',
    'DPremi'#138're marche sur la Lune par les astronautes am'#130'ricains Neil Armstrong',
    '+et Buzz Aldrin lors de la mission Apollo 11.',
    'DCrise d''Octobre 1970, les membres du Front de lib'#130'ration du Qu'#130'bec (FLQ)',
    '+kidnappent des fonctionnaires canadiens, menant '#133' l''instauration de la loi',
    '+sur les mesures de guerre.',
    'DPremier voyage de Nixon en Chine, marquant un changement majeur dans les',
    '+relations diplomatiques entre les '#144'tats-Unis et la Chine.',
    'DCoup d'''#144'tat au Chili, renversement du pr'#130'sident Salvador Allende, et d'#130'but',
    '+de la dictature militaire de Pinochet.',
    'DD'#130'mission de Richard Nixon suite au scandale du Watergate, le premier',
    '+pr'#130'sident am'#130'ricain '#133' d'#130'missionner en cours de mandat.',
    'DFin de la guerre du Vietnam, avec la chute de Sa'#139'gon et la r'#130'unification',
    '+du pays sous un r'#130'gime communiste.',
    'DCr'#130'ation d''Apple Inc., fondation par Steve Jobs, Steve Wozniak et Ronald',
    '+Wayne, marquant le d'#130'but d''une r'#130'volution technologique dans le domaine de',
    '+l''informatique personnelle.',
    'DMort de Mao Zedong, marquant la fin d''une '#138're de r'#130'gimes autoritaires en',
    '+Chine et le d'#130'but des r'#130'formes '#130'conomiques.',
    'D'#144'lection du Parti Qu'#130'b'#130'cois, un parti souverainiste dirig'#130' par Ren'#130,
    '+L'#130'vesque, marquant un tournant dans les aspirations politiques du Qu'#130'bec.',
    'DR'#130'volution iranienne qui renverse le Shah d''Iran et installe un r'#130'gime',
    '+islamique sous Ayatollah Khomeini.',
    'DGr'#138've de Gdansk en Pologne, d'#130'but du mouvement Solidarit'#130', qui contestera',
    '+le r'#130'gime communiste en Pologne.',
    'DR'#130'f'#130'rendum sur la souverainet'#130'-association, o'#151' le peuple du Qu'#130'bec vote',
    '+contre l''ind'#130'pendance du Qu'#130'bec (60% contre 40%).',
    'DCrise '#130'conomique mondiale, marqu'#130'e par la r'#130'cession, l''inflation et la',
    '+mont'#130'e du ch'#147'mage dans de nombreux pays, notamment en raison des chocs',
    '+p'#130'troliers et de la stagflation.',
    'DPremi'#138're mission de la navette spatiale avec Columbia, marquant une',
    '+nouvelle '#138're pour l''exploration spatiale.',
    'DLancement de l''IBM PC, marquant le d'#130'but de l'''#138're des ordinateurs',
    '+personnels compatibles et l''impact de l''informatique dans les foyers et',
    '+entreprises.',
    'DRapport de la Loi constitutionnelle de 1982, o'#151' le Qu'#130'bec refuse de signer',
    '+la nouvelle constitution du Canada, mais cette loi met en place la Charte',
    '+canadienne des droits et libert'#130's.',
    'DLancement du Macintosh par Apple, r'#130'volutionnant l''informatique',
    '+personnelle avec une interface graphique conviviale.',
    'DLancement de Super Mario Bros. par Nintendo, un jeu embl'#130'matique qui a',
    '+d'#130'fini le genre des jeux vid'#130'o de plateforme et est devenu un symbole de',
    '+l''industrie vid'#130'oludique.',
    'DMikhail Gorbatchev devient le dirigeant de l''Union Sovi'#130'tique,',
    '+introduisant des r'#130'formes comme glasnost (ouverture) et perestro'#139'ka',
    '+(restructuration).',
    'DSignature du trait'#130' INF (Intermediate-Range Nuclear Forces) entre les',
    '+'#144'tats-Unis et l''Union Sovi'#130'tique pour '#130'liminer des missiles '#133' port'#130'e',
    '+interm'#130'diaire.',
    'DChute du mur de Berlin, mettant fin '#133' la division de l''Allemagne et',
    '+marquant la fin de la guerre froide.',
    'DR'#130'unification de l''Allemagne, l''Allemagne de l''Ouest et l''Allemagne de',
    '+l''Est se r'#130'unissent pour former une seule nation apr'#138's la fin de la guerre',
    '+froide.',
    'DDissolution de l''Union Sovi'#130'tique, marquant la fin de la guerre froide et',
    '+la naissance de 15 r'#130'publiques ind'#130'pendantes.',
    'DSortie de l''Atari STylus, une tablette graphique tactile con'#135'ue pour',
    '+fonctionner avec les ordinateurs Atari ST, marquant l''une des premi'#138'res',
    '+incursions dans les tablettes interactives.',
    'DTrait'#130' de Maastricht, cr'#130'ant l''Union europ'#130'enne et marquant un pas',
    '+important vers l''int'#130'gration europ'#130'enne.',
    'DAccords d''Oslo, processus de paix entre Isra'#137'l et l''Organisation de',
    '+lib'#130'ration de la Palestine (OLP), en vue d''une r'#130'solution du conflit',
    '+isra'#130'lo-palestinien.',
    'DG'#130'nocide au Rwanda, des centaines de milliers de personnes, principalement',
    '+des Tutsis, sont tu'#130'es par les Hutus.',
    'DLancement de Windows 95 par Microsoft, un '#130'v'#130'nement marquant dans',
    '+l'''#130'volution des syst'#138'mes d''exploitation et l''usage grandissant des',
    '+ordinateurs personnels.',
    'DR'#130'f'#130'rendum sur la souverainet'#130' du Qu'#130'bec, o'#151' la majorit'#130' des Qu'#130'b'#130'cois',
    '+(50,58%) choisit de rester dans le Canada, avec un '#130'cart serr'#130'.',
    'DRetour de Hong Kong '#133' la Chine, apr'#138's 156 ans de domination britannique,',
    '+mettant fin '#133' l'''#138're coloniale.',
    'DD'#130'faite de Garry Kasparov contre Deep Blue : premi'#138're fois qu''un champion',
    '+du monde d'''#130'checs est battu par un ordinateur dans un match en plusieurs',
    '+parties. Deep Blue, d'#130'velopp'#130' par IBM, marque un tournant dans l''IA.',
    'DLancement du moteur de recherche Google, qui allait r'#130'volutionner la',
    '+mani'#138're dont le monde acc'#138'de '#133' l''information en ligne.',
    'DIntroduction de l''Euro comme monnaie unique dans 11 pays de l''Union',
    '+europ'#130'enne, marquant un tournant '#130'conomique en Europe.',
    'DBug de l''an 2000 (Y2K) : crainte d''un dysfonctionnement informatique',
    '+mondial li'#130' au passage '#133' l''an 2000, finalement sans cons'#130'quences majeures.',
    'DAttentats du 11 septembre : attaques terroristes contre le World Trade',
    '+Center et le Pentagone, men'#130'es par Al-Qa'#139'da. D'#130'clenchement de la "guerre',
    '+contre le terrorisme".',
    'DIntroduction de l''Euro en circulation : adoption officielle des billets et',
    '+pi'#138'ces en euro dans 12 pays de l''Union europ'#130'enne.',
    'DInvasion de l''Irak par une coalition men'#130'e par les '#144'tats-Unis, visant '#133,
    '+renverser Saddam Hussein sous pr'#130'texte de possession d''armes de',
    '+destruction massive.',
    'DTsunami en Asie du Sud-Est : s'#130'isme sous-marin de magnitude 9,1 causant un',
    '+tsunami d'#130'vastateur et environ 230 000 morts.',
    'DProtocole de Kyoto entre en vigueur, engageant les pays signataires '#133,
    '+r'#130'duire leurs '#130'missions de gaz '#133' effet de serre.',
    'DProgr'#138's en nanotechnologie : avancements significatifs dans l''application',
    '+des nanomat'#130'riaux en m'#130'decine, '#130'lectronique et science des mat'#130'riaux.',
    'DLancement du premier iPhone par Apple, r'#130'volutionnant l''industrie des',
    '+t'#130'l'#130'phones intelligents.',
    'DCrise '#130'conomique mondiale : crise financi'#138're due '#133' l''effondrement des',
    '+subprimes aux '#144'tats-Unis, entra'#140'nant une r'#130'cession mondiale.',
    'DBarack Obama devient pr'#130'sident des '#144'tats-Unis, premier pr'#130'sident',
    '+afro-am'#130'ricain de l''histoire du pays.',
    'DS'#130'isme en Ha'#139'ti de magnitude 7, causant plus de 200 000 morts et une',
    '+catastrophe humanitaire.',
    'DPrintemps arabe : vague de r'#130'voltes populaires contre les r'#130'gimes',
    '+autoritaires en Tunisie, '#144'gypte, Libye, Syrie,...',
    'DMort d''Oussama Ben Laden, chef d''Al-Qa'#139'da, tu'#130' lors d''un raid am'#130'ricain.',
    'DD'#130'couverte du boson de Higgs, confirm'#130'e par le CERN, une avanc'#130'e majeure',
    '+en physique des particules.',
    'DD'#130'mission du pape Beno'#140't XVI, une premi'#138're depuis plus de 600 ans, et',
    '+'#130'lection du pape Fran'#135'ois.',
    'DAnnexion de la Crim'#130'e par la Russie, entra'#140'nant des tensions',
    '+internationales et des sanctions contre la Russie.',
    'DAttentats de Paris : attaques terroristes contre Charlie Hebdo en janvier,',
    '+et attentats du 13 novembre, causant 130 morts.',
    'DR'#130'f'#130'rendum du Brexit, o'#151' le Royaume-Uni vote pour quitter l''Union',
    '+europ'#130'enne.',
    'DDonald Trump devient pr'#130'sident des '#144'tats-Unis apr'#138's une '#130'lection marqu'#130'e',
    '+par des controverses.',
    'DMouvement Fridays for Future, men'#130' par Greta Thunberg, pour la',
    '+sensibilisation au changement climatique.',
    'DPand'#130'mie de COVID-19, entra'#140'nant des confinements mondiaux et une crise',
    '+sanitaire et '#130'conomique sans pr'#130'c'#130'dent.',
    'DArchitecte de la puissance navale allemande avant la Premi'#138're Guerre',
    '+mondiale. Bien que plus administrateur que tacticien, sa vision',
    '+strat'#130'gique a eu un impact majeur sur la marine mondiale.',
    'DAmiral britannique de la Seconde Guerre mondiale, il a command'#130' les forces',
    '+alli'#130'es en M'#130'diterran'#130'e, remportant des victoires '#133' Tarente et Matapan.',
    'DCommandant en chef de la flotte am'#130'ricaine du Pacifique pendant la Seconde',
    '+Guerre mondiale, Nimitz a orchestr'#130' des victoires d'#130'cisives contre le',
    '+Japon, notamment '#133' Midway et dans la campagne des Mariannes. Son sens de',
    '+la logistique et de la strat'#130'gie globale fut exceptionnel.',
    'DAmiral n'#130'erlandais, fils d''un autre grand amiral, il a men'#130' de nombreuses',
    '+campagnes contre l''Angleterre et la France avec succ'#138's et audace.',
    'DAmiral de l''Union pendant la guerre de S'#130'cession, c'#130'l'#138'bre pour sa phrase',
    '+'#174'Damn the torpedoes, full speed ahead!'#175' '#133' Mobile Bay. Il a fait preuve',
    '+d''audace et de commandement efficace en situations critiques.',
    'DAmiral portugais renomm'#130' pour ses campagnes en Asie et sa strat'#130'gie dans',
    '+l''oc'#130'an Indien, consolidant l''influence portugaise.',
    'DCorsaire allemand de la Premi'#138're Guerre mondiale, c'#130'l'#138'bre pour ses',
    '+campagnes de guerre de commerce avec un minimum de pertes humaines.',
    'DCorsaire et amiral anglais, il a particip'#130' '#133' la d'#130'faite de l''Armada',
    '+espagnole et a r'#130'alis'#130' le premier tour du monde anglais. Drake combinait',
    '+navigation audacieuse, audace strat'#130'gique et tactiques de gu'#130'rilla navale.',
    'DAmiral am'#130'ricain, vainqueur de la bataille de Manille (1898) pendant la',
    '+guerre hispano-am'#130'ricaine, d'#130'montrant efficacit'#130' et innovation dans les',
    '+op'#130'rations navales.',
    'DAmiral de la Kriegsmarine r'#130'put'#130' pour ses talents tactiques dans des',
    '+op'#130'rations limit'#130'es pendant la Seconde Guerre mondiale.',
    'DAmiral britannique embl'#130'matique, Nelson a assur'#130' la supr'#130'matie navale de',
    '+l''Angleterre gr'#131'ce '#133' sa victoire '#133' Trafalgar (1805). Connu pour son audace',
    '+tactique et sa capacit'#130' '#133' inspirer ses hommes, il est consid'#130'r'#130' comme un',
    '+g'#130'nie du commandement naval.',
    'DAmiral japonais ayant planifi'#130' l''attaque de Pearl Harbor. Il a '#130't'#130' un',
    '+pionnier de l''aviation navale et a su comprendre l''importance des',
    '+porte-avions bien avant beaucoup d''autres nations.',
    'DCorsaire et amiral fran'#135'ais, c'#130'l'#138'bre pour sa d'#130'fense de Dunkerque et ses',
    '+victoires sur la flotte hollandaise, symbole du courage maritime fran'#135'ais.',
    'DCommandant de la Grand Fleet britannique '#133' la bataille du Jutland (1916).',
    '+Bien que jug'#130' conservateur, il a assur'#130' la sup'#130'riorit'#130' maritime',
    '+britannique et la s'#130'curit'#130' des routes commerciales.',
    'DAmiral fran'#135'ais et fils l'#130'gitim'#130' de Louis XIV, il a command'#130' la flotte',
    '+fran'#135'aise avec succ'#138's pendant la guerre de Succession d''Espagne et la',
    '+guerre de Quadruple-Alliance. Son leadership et son organisation de la',
    '+marine fran'#135'aise ont renforc'#130' sa r'#130'putation de strat'#138'ge maritime.',
    'DAmiral n'#130'erlandais l'#130'gendaire, c'#130'l'#138'bre pour ses victoires contre les',
    '+flottes anglaises et fran'#135'aises lors des Guerres anglo-n'#130'erlandaises. De',
    '+Ruyter '#130'tait un tacticien brillant, r'#130'put'#130' pour sa capacit'#130' '#133' maintenir la',
    '+coh'#130'sion et la discipline de ses '#130'quipages.',
    'DAmiral fran'#135'ais ayant combattu les Britanniques en Inde et dans l''oc'#130'an',
    '+Indien avec brio. Consid'#130'r'#130' comme l''un des plus grands tacticiens navals',
    '+fran'#135'ais du XVIIIe si'#138'cle.',
    'DAmiral am'#130'ricain, victorieux '#133' Midway et dans la mer des Philippines.',
    '+R'#130'put'#130' pour son calme et son efficacit'#130' sous pression, il a '#130't'#130' crucial',
    '+pour inverser le cours de la guerre dans le Pacifique.',
    'DAmiral sovi'#130'tique ayant modernis'#130' la marine et particip'#130' '#133' la Seconde',
    '+Guerre mondiale, combinant tactiques conventionnelles et strat'#130'gie de',
    '+flotte moderne.',
    'DAmiral britannique devenu h'#130'ros des guerres d''ind'#130'pendance sud-am'#130'ricaines',
    '+et grecques, connu pour sa guerre de course audacieuse et sa ma'#140'trise',
    '+tactique.',
    'DAmiral cor'#130'en ayant d'#130'fendu son pays contre les invasions japonaises gr'#131'ce',
    '+'#133' l''ing'#130'niosit'#130' des '#174' tortues navales '#175'. Sa discipline et ses tactiques',
    '+innovantes face '#133' des forces sup'#130'rieures en nombre font de lui un mod'#138'le',
    '+de commandement naval.',
    'DGouvernance, r'#130'formes administratives et militaires.',
    'DGouvernance administrative et militaire.',
    'DGouvernance et r'#130'organisation administrative.',
    'DAdministration militaire et civile des territoires.',
    'DAdministration prolong'#130'e, expansion et consolidation des territoires.',
    'DVice-roi et archev'#136'que, administration de l''Aragon.',
    'DVice-roi du Br'#130'sil, r'#130'formes administratives et '#130'conomiques.',
    'DGouvernance et r'#130'organisation des troupes dans la r'#130'gion.',
    'DR'#130'formes administratives et gestion de la colonie.',
    'DPremier vice-roi de la Nouvelle-Espagne, il a instaur'#130' l''administration',
    '+coloniale, renforc'#130' la justice, encourag'#130' l'''#130'ducation et l'''#130'vang'#130'lisation,',
    '+et pos'#130' les bases de la domination espagnole au Mexique.',
    'DGouvernance politique et '#130'conomique de la vice-royaut'#130'.',
    'DScientifique et administrateur, il a introduit des r'#130'formes '#130'conomiques et',
    '+militaires et renforc'#130' l''influence espagnole.',
    'DMandat bref, administration religieuse et civile.',
    'D22 mandat, mourut en fonction.',
    'DInt'#130'rim, administration religieuse et civile.',
    'DAdministration religieuse et civile de l''Aragon.',
    'DVice-roi charg'#130' de l''administration coloniale et de la d'#130'fense locale.',
    'DAdministration politique et militaire avant les mouvements',
    '+ind'#130'pendantistes.',
    'DMandat court, maintien de l''ordre et administration locale.',
    'DAdministration et contr'#147'le militaire des colonies.',
    'DVice-roi du Br'#130'sil, r'#130'organisation administrative.',
    'DGouverneur repr'#130'sentant le pouvoir colonial britannique, il a supervis'#130,
    '+des r'#130'formes administratives et militaires dans la r'#130'gion de Madras.',
    'DVice-roi avec r'#147'le militaire et politique.',
    'DGouvernance avec r'#147'le religieux et politique.',
    'DPremier mandat, fonctions civiles et militaires.',
    'DDeuxi'#138'me mandat, consolidation du pouvoir.',
    'DDernier vice-roi avant les mouvements d''ind'#130'pendance, tensions',
    '+croissantes.',
    'DVice-roi lors des mouvements pr'#130'-ind'#130'pendance en Argentine, il a essay'#130' de',
    '+contenir les soul'#138'vements et de maintenir la domination espagnole.',
    'DGouvernance de l''Aragon, administration et d'#130'fense.',
    'DVice-roi et d'#130'fense militaire du territoire.',
    'DVice-roi charg'#130' de l''administration pendant la guerre d''ind'#130'pendance.',
    'DVice-roi avec r'#147'le militaire et civil.',
    'DVice-roi avec r'#147'le militaire et politique.',
    'DVice-roi avec r'#147'le politique et militaire.',
    'DTr'#138's court mandat comme vice-roi, r'#147'le surtout symbolique.',
    'DCommandant et administrateur, connu pour ses r'#130'formes administratives et',
    '+son r'#147'le dans la diplomatie europ'#130'enne.',
    'DVice-roi avec fonctions militaires et politiques.',
    'DAdministration coloniale et militaire en Aragon.',
    'DInt'#130'rim, fonctions administratives et militaires.',
    'DMandat court, fonctions administratives.',
    'DVice-roi connu pour ses r'#130'formes fiscales et pour avoir encourag'#130' la',
    '+construction d''infrastructures dans la colonie.',
    'DAdministration civile et d'#130'fense territoriale.',
    'DGouvernance politique et militaire des colonies.',
    'DAdministration militaire et politique, maintien de l''ordre.',
    'DVice-roi avec r'#147'le politique et militaire.',
    'DAdministration et maintien de l''ordre.',
    'DGouvernance politique et militaire.',
    'DMandat tr'#138's court, administration temporaire.',
    'DGouvernance et d'#130'fense du territoire.',
    'DMandat en Uruguay et r'#130'gion du R'#161'o de la Plata, confront'#130' aux r'#130'voltes',
    '+locales.',
    'DMandat court, gestion de crise et maintien de l''ordre.',
    'DAdministration et r'#130'pression des r'#130'voltes locales.',
    'DVice-roi, r'#147'le militaire et civil.',
    'DVice-roi ayant tent'#130' de r'#130'former les institutions locales et de maintenir',
    '+l''ordre face aux troubles sociaux et aux r'#130'voltes indig'#138'nes.',
    'DGouvernance prolong'#130'e et stabilisation des colonies fran'#135'aises.',
    'DR'#130'formateur et administrateur, il a am'#130'lior'#130' la d'#130'fense et l''organisation',
    '+'#130'conomique des territoires sous sa vice-royaut'#130'.',
    'DAdministration, r'#130'formes militaires et maintien de l''ordre.',
    'DAdministration et consolidation du pouvoir royal.',
    'DGouvernance et maintien de la stabilit'#130'.',
    'DLongue vice-royaut'#130', consolidation et d'#130'fense des colonies.',
    'DPhilippines espagnoles Vice-roi et administrateur des Philippines, il a',
    '+supervis'#130' les r'#130'formes politiques et le d'#130'veloppement '#130'conomique de',
    '+l''archipel.',
    'DLongue vice-royaut'#130', modernisation et consolidation des territoires.',
    'DDernier vice-roi avant la r'#130'volution, gestion de crise et maintien de',
    '+l''ordre.',
    'DMandat int'#130'rimaire, maintien des fonctions ex'#130'cutives.',
    'DVice-roi, r'#130'formes et organisation militaire.',
    'DVice-roi et commandant, maintien de l''ordre et d'#130'veloppement militaire.',
    'DGouvernance de la colonie fran'#135'aise, consolidation du pouvoir.',
    'DAdministration et organisation des colonies fran'#135'aises.',
    'DVice-roi et commandant militaire, r'#147'le de consolidation territoriale.',
    'DGouvernance religieuse et administrative de l''Aragon.',
    'DMandat bref, administration coloniale et militaire.',
    'DGouvernance, organisation administrative et politique.',
    'DVice-roi prolong'#130', consolidation militaire et administrative.',
    'DVice-roi et colonisateur en Acadie, d'#130'veloppement des '#130'tablissements.',
    'DMandat court, gestion administrative et militaire.',
    'DVice-roi et commandant militaire, maintien de la stabilit'#130' locale.',
    'DDeuxi'#138'me mandat, consolidation militaire et civile.',
    'DGouvernance militaire et politique, r'#130'formes locales.',
    'DAdministration prolong'#130'e, consolidation militaire et civile.',
    'DD'#130'fense contre les Britanniques, popularit'#130' parmi la population locale.',
    'DAdministration et maintien de l''ordre.',
    'DAdministration eccl'#130'siastique et civile.',
    'DVice-roi et administrateur colonial fran'#135'ais en Am'#130'rique.',
    'DAdministration coloniale et renforcement militaire.',
    'DGouvernance prolong'#130'e, stabilit'#130' politique et d'#130'fense.',
    'DVice-roi du Br'#130'sil, gestion politique et militaire.',
    'DAdministration, r'#130'organisation militaire et politique.',
    'DAdministration et maintien de l''ordre colonial.',
    'DVice-roi du Br'#130'sil, modernisation des structures coloniales.',
    'DConsolidation politique et '#130'conomique.',
    'DGouvernance politique et '#130'conomique de la vice-royaut'#130'.',
    'DAdministration religieuse et politique.',
    'DVice-roi ayant am'#130'lior'#130' l''administration, consolid'#130' les d'#130'fenses et',
    '+encourag'#130' l''exploitation mini'#138're et agricole de la colonie.',
    'DGouvernance et maintien de l''ordre en Aragon.',
    'DDernier vice-roi, chute de la vice-royaut'#130' avec l''ind'#130'pendance.',
    'DVice-roi en fin de p'#130'riode coloniale, confront'#130' aux insurg'#130's.',
    'DMandat bref, maintien de l''ordre et supervision politique.',
    'DResponsable judiciaire et administratif de l''Aragon.',
    'DAdministration politique et militaire.',
    'DR'#130'formes administratives et fiscales, consolidation du territoire.',
    'DIl a r'#130'form'#130' l''administration, d'#130'velopp'#130' les infrastructures et encourag'#130,
    '+le peuplement et l''agriculture dans cette vice-royaut'#130'.',
    'DInt'#130'rim, gestion administrative du territoire.',
    'DAdministration et contr'#147'le des territoires caucasiens.',
    'DDernier vice-roi de l''Inde, il a supervis'#130' l''ind'#130'pendance de l''Inde et du',
    '+Pakistan, g'#130'rant la transition politique et les tensions communautaires.',
    'DVice-roi avec r'#147'le de gouvernance et de d'#130'fense.',
    'DDernier vice-roi de cette p'#130'riode, administration et d'#130'fense des',
    '+territoires coloniaux.',
    'DVice-roi des possessions fran'#135'aises en Am'#130'rique, il a administr'#130' et',
    '+renforc'#130' l''organisation coloniale fran'#135'aise.',
    'DDeuxi'#138'me vice-roi, c'#130'l'#138'bre pour sa politique de protection des populations',
    '+indig'#138'nes et pour avoir stabilis'#130' la colonie apr'#138's les r'#130'voltes.',
    'DGouvernance, r'#130'formes fiscales et maintien de la s'#130'curit'#130'.',
    'DAdministration prolong'#130'e, d'#130'veloppement '#130'conomique et militaire.',
    'DAdministration et gestion militaire des colonies.',
    'DAdministration et d'#130'veloppement '#130'conomique.',
    'DVice-roi r'#130'formateur, il a modernis'#130' les infrastructures, encourag'#130,
    '+l''agriculture et renforc'#130' les fortifications coloniales.',
    'DVice-roi charg'#130' de modernisation et d'#130'fense territoriale.',
    'DAdministration et maintien de l''ordre au Br'#130'sil',
    'DGouvernance et modernisation de l''administration coloniale.',
    'DVice-roi pendant les premi'#138'res guerres d''ind'#130'pendance, il a tent'#130' de',
    '+maintenir l''autorit'#130' espagnole face aux mouvements r'#130'volutionnaires.',
    'DVice-roi avec fonctions politiques et militaires.',
    'DSuppl'#130'ant de la vice-royaut'#130', administration int'#130'rimaire.',
    'DVice-roi influent, d'#130'veloppement infrastructure et renforcement militaire.',
    'DVice-roi, fonctions civiles et militaires.',
    'DGestion coloniale et maintien de la s'#130'curit'#130' locale.',
    'DAdministration politique et '#130'conomique, renforcement des infrastructures.',
    'DAdministration et maintien de l''ordre pendant p'#130'riode de tensions.',
    'DVice-roi, gestion des r'#130'formes locales et contr'#147'le militaire.',
    'DExpansion militaire et politique dans le Caucase.',
    'DGouverneur et vice-roi, administration et consolidation des territoires',
    '+caucasiens.',
    'DGouvernance politique et '#130'conomique du Br'#130'sil.',
    'DVice-roi militaire, il a dirig'#130' la d'#130'fense des territoires espagnols',
    '+contre les invasions britanniques et les mouvements ind'#130'pendantistes.',
    'DPremier vice-roi du R'#161'o de la Plata, administration et d'#130'fense de la',
    '+r'#130'gion contre les Britanniques et Portugais.',
    'DAdministration locale et militaire.',
    'DVice-roi avec r'#147'le militaire et administratif.',
    'DR'#130'organisation administrative et d'#130'fense militaire.',
    'DVice-roi, r'#130'formes locales et maintien de l''ordre.',
    'DR'#130'formes fiscales et organisation militaire.',
    'DMandat tr'#138's court, fonctions administratives.',
    'DMandat bref, maintien de l''ordre et r'#130'formes locales.',
    'DVice-roi charg'#130' de repr'#130'senter le roi dans les affaires politiques et',
    '+administratives.',
    'DMandat tr'#138's bref comme vice-roi apr'#138's la signature de l''Union de 1814.',
    '+Vice-roi int'#130'rimaire, administration temporaire et supervision politique.',
    'DMandat int'#130'rimaire pour repr'#130'senter le roi, supervision civile et',
    '+militaire. Administration temporaire, maintien de l''ordre et fonctions',
    '+ex'#130'cutives royales.',
    'DVice-roi lors de l''invasion britannique, pr'#130'paration militaire et',
    '+r'#130'sistance.',
    'DR'#130'formes '#130'conomiques et militaires, consolidation du pouvoir espagnol.',
    'DAdministration civile et maintien de la s'#130'curit'#130'.',
    'DVice-roi r'#130'formateur, il a modernis'#130' les structures administratives et',
    '+militaires du P'#130'rou, renfor'#135'ant le contr'#147'le espagnol.',
    'DAdministration eccl'#130'siastique et politique.',
    'DAdministration et maintien de l''ordre au Br'#130'sil.',
    'DConsolidation de l''administration coloniale et militaire.',
    'DContinuit'#130' de l''administration des colonies fran'#135'aises. Longue',
    '+vice-royaut'#130', modernisation et stabilit'#130' coloniale.',
    'DPremier gouverneur g'#130'n'#130'ral et vice-roi de facto du Bengale, il a introduit',
    '+des r'#130'formes administratives, fiscales et judiciaires.',
    'DMandat int'#130'rimaire, fonctions administratives temporaires.');

  { grandes regions : nom, nom court, couleur (palette VGA) }
  RgN : Array[1..NREG] Of String[30] = (
    'Europe occidentale',
    'Europe centrale et orientale',
    'Europe (ensemble)',
    'Am'#130'rique du Nord',
    'Am'#130'rique latine et Cara'#139'bes',
    'Asie et Oc'#130'anie',
    'Moyen-Orient et Afrique',
    'Monde, oc'#130'ans et espace');
  RgS : Array[1..NREG] Of String[15] = (
    'Europe occ.',
    'Europe c./or.',
    'Europe',
    'Am. du Nord',
    'Am. latine',
    'Asie-Oc'#130'anie',
    'M.-Orient/Afr.',
    'Monde');
  RgCol : Array[1..NREG] Of Byte = (1, 4, 5, 2, 6, 3, 12, 8);

  { pays ou zones (regroupement des emplacements) et leur region }
  CtN : Array[1..NCTRY] Of String[24] = (
    'France',
    'Royaume-Uni',
    'Irlande',
    'Espagne',
    'Portugal',
    'Italie',
    'Pays-Bas',
    'Suisse',
    'Vatican',
    'Allemagne',
    'Autriche',
    'Pologne',
    'Russie et URSS',
    'Roumanie',
    'Gr'#138'ce',
    'Ukraine',
    'Europe',
    #144'tats-Unis',
    'Canada',
    'Am'#130'rique du Nord',
    'Mexique',
    'Am'#130'rique centrale',
    'Cuba',
    'Ha'#139'ti',
    'Jama'#139'que',
    'Br'#130'sil',
    'P'#130'rou',
    'Chili',
    'Chine',
    'Japon',
    'Inde',
    'Indon'#130'sie',
    'Vietnam',
    'Cor'#130'e',
    'Pakistan',
    'Australie',
    'Nouvelle-Z'#130'lande',
    'Asie',
    'Empire ottoman',
    #144'gypte',
    'Isra'#137'l',
    'Palestine',
    'Iran',
    'Irak',
    'Afrique du Sud',
    'Rwanda',
    'Afrique',
    'Moyen-Orient',
    'Monde',
    'Oc'#130'ans',
    'Antarctique',
    'Espace');
  CtR : Array[1..NCTRY] Of Byte = (
    1, 1, 1, 1, 1, 1, 1, 1, 1, 2, 2, 2, 2, 2, 2, 2, 3, 4, 4, 4, 5, 5, 5, 5, 5, 5, 5, 5, 6, 6, 6, 6,
    6, 6, 6, 6, 6, 6, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 8, 8, 8, 8);

  { emplacements dorigine : nom, pays principal, second pays (0 : aucun) }
  LocN : Array[1..NLOC] Of String[40] = (
    'Angleterre',
    'Valachie (Roumanie)',
    'Italie',
    'Japon',
    'Espagne',
    'Castille (Espagne)',
    'Suisse',
    'France, Bourgogne',
    'Florence (Italie)',
    'Afrique',
    'Europe',
    'C'#147'te Est de l''Am'#130'rique du Nord',
    'Inde',
    'Portugal',
    'Br'#130'sil',
    'Am'#130'rique centrale',
    'Allemagne',
    'Mexique',
    'France / Italie',
    'Inca / P'#130'rou',
    'Nouvelle-France (Qu'#130'bec)',
    'France',
    'Russie',
    'Portugal / Asie',
    'Espagne / Saint-Empire romain germanique',
    'Angleterre / France',
    'Espagne / Am'#130'rique',
    'Pays-Bas',
    'Empire Ottoman / M'#130'diterran'#130'e',
    'Angleterre / Espagne',
    'Empire Ottoman / Afrique du Nord',
    'C'#147'tes d'''#144'cosse et d''Irlande',
    'Angleterre / Mer du Nord',
    'Empire Romain',
    'Inde (Goa)',
    'Virginie (Jamestown)',
    'Nouvelle-France (Ontario)',
    'Virginie, '#144'tats-Unis',
    'Plymouth, Nouvelle-Angleterre',
    'Empire Ottoman',
    'Rome, Italie',
    'Nouvelle-France (Trois-Rivi'#138'res)',
    'Angleterre/'#144'cosse',
    'Irlande',
    'Nouvelle-France (Montr'#130'al)',
    'Chine',
    'Jama'#139'que',
    'Paris, France',
    'Nouvelle-France (Hudson Bay)',
    'Empire Ottoman (Vienne)',
    'Empire Ottoman (Gr'#138'ce)',
    'France (Les C'#130'vennes)',
    'Europe (Royaume de France, Espagne)',
    'Russie (Moscou)',
    'Europe (Trait'#130' de Karlowitz)',
    'Europe (Pologne, Russie)',
    'Europe (Bataille de Blenheim)',
    'Royaume-Uni',
    'Marseille, France',
    'Grande-Bretagne - Espagne',
    'Prusse - Autriche',
    'Am'#130'rique du Nord',
    'Nouvelle-France',
    'Aix-la-Chapelle, Allemagne',
    'Nouvelle-France (Acadie)',
    'Europe et colonies',
    'Nouvelle-France (Canada)',
    'Colonies britanniques en Am'#130'rique',
    'Oc'#130'an Pacifique',
    'Australie',
    'Boston, '#144'tats-Unis',
    'Philadelphie, '#144'tats-Unis',
    'Qu'#130'bec',
    'Lexington et Concord, '#144'tats-Unis',
    'France - '#144'tats-Unis',
    'Yorktown, '#144'tats-Unis',
    #144'tats-Unis',
    'Saint-Domingue (Ha'#139'ti)',
    'Washington D.C., '#144'tats-Unis',
    'Indon'#130'sie',
    'Monde entier',
    'Antarctique',
    'Am'#130'rique ('#144'tats-Unis)',
    'Europe enti'#138're',
    'Autriche-Hongrie',
    'Canada',
    'Empire ottoman',
    'Washington, '#144'tats-Unis',
    'Nouvelle-Z'#130'lande',
    'Gr'#138'ce',
    'Espagne/'#144'tats-Unis',
    'Afrique du Sud',
    'Kitty Hawk, Caroline du Nord',
    'Russie, Japon',
    'Atlantique Nord',
    'Europe, monde',
    'Union sovi'#130'tique',
    'Espagne, monde',
    'Allemagne, Europe',
    'Japon, '#144'tats-Unis',
    'Pacifique',
    'Allemagne, Japon',
    'Isra'#137'l',
    'Cor'#130'e',
    'Union sovi'#130'tique, '#144'tats-Unis',
    'Indochine',
    #144'gypte',
    'Cuba',
    #144'tats-Unis, Vietnam',
    'Vietnam',
    'Moyen-Orient',
    'Lune',
    'Chine, '#144'tats-Unis',
    'Chili',
    'Iran',
    'Pologne',
    'Monde',
    'Union Sovi'#130'tique',
    #144'tats-Unis, Russie',
    'Union Sovi'#130'tique, '#144'tats-Unis',
    'Isra'#137'l, Palestine',
    'Rwanda',
    'Internet',
    #144'tats-Unis, Monde',
    'Irak, '#144'tats-Unis',
    'Indon'#130'sie, Oc'#130'an Indien',
    'Ha'#139'ti',
    'Moyen-Orient, Afrique du Nord',
    'Pakistan',
    'Vatican',
    'Ukraine, Russie');
  LocC1 : Array[1..NLOC] Of Byte = (
    2, 14, 6, 30, 4, 4, 8, 1, 6, 47, 17, 20, 31, 5, 26, 22, 10, 21, 1, 27, 19, 1, 13, 5, 4, 2, 4,
    7, 39, 2, 39, 2, 2, 11, 31, 18, 19, 18, 18, 39, 6, 19, 2, 3, 19, 29, 25, 1, 19, 39, 39, 1, 1,
    13, 17, 12, 10, 2, 1, 2, 10, 20, 19, 10, 19, 17, 19, 18, 50, 36, 18, 18, 19, 18, 1, 18, 18, 24,
    18, 32, 49, 51, 18, 17, 11, 19, 39, 18, 37, 15, 4, 45, 18, 13, 50, 17, 13, 4, 10, 30, 50, 10,
    41, 34, 13, 33, 40, 23, 18, 33, 48, 52, 29, 28, 43, 12, 49, 13, 18, 13, 41, 46, 49, 18, 44, 32,
    24, 48, 35, 9, 16);
  LocC2 : Array[1..NLOC] Of Byte = (
    0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 6, 0, 0, 0, 0, 38, 10, 1, 20, 0, 0, 4,
    47, 3, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 11, 15, 0, 4, 0, 0, 13, 0, 0, 0, 4,
    11, 0, 0, 0, 0, 49, 0, 0, 0, 0, 0, 0, 0, 0, 18, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
    18, 0, 0, 30, 0, 49, 0, 49, 17, 18, 0, 30, 0, 0, 18, 0, 0, 0, 33, 0, 0, 0, 18, 0, 0, 0, 0, 0,
    13, 18, 42, 0, 0, 49, 18, 50, 0, 47, 0, 0, 13);

  { Dictionnaire des dates (ordre du site) : date affichee, annees de
    debut et de fin, emplacement, premier morceau de la description }
  DDat : Array[1..ND] Of String[9] = (
    '1460', '1461', '1462', '1464', '1467', '1469', '1471', '1474', '1476', '1477', '1478', '1480',
    '1482', '1492', '1492', '1493', '1494', '1497', '1497', '1498', '1499', '1500', '1503', '1506',
    '1510', '1513', '1514', '1517', '1519', '1519', '1519', '1519', '1521', '1522', '1524', '1525',
    '1526', '1527', '1529', '1530', '1531', '1532', '1533', '1534', '1534', '1535', '1536', '1537',
    '1538', '1539', '1540', '1543', '1545', '1547', '1549', '1550', '1555', '1556', '1558', '1559',
    '1562', '1564', '1565', '1566', '1567', '1568', '1570', '1571', '1572', '1573', '1576', '1577',
    '1578', '1579', '1581', '1582', '1585', '1586', '1587', '1588', '1588', '1590', '1591', '1592',
    '1594', '1596', '1597', '1598', '1599', '1600', '1600', '1603', '1605', '1607', '1608', '1609',
    '1610', '1611', '1615', '1615', '1616', '1618', '1619', '1620', '1621', '1625', '1625', '1627',
    '1627', '1628', '1629', '1630', '1631', '1632', '1633', '1634', '1634', '1634', '1635', '1636',
    '1637', '1639', '1640', '1641', '1642', '1642', '1643', '1644', '1645', '1646', '1647', '1648',
    '1649', '1650', '1651', '1652', '1653', '1654', '1655', '1656', '1657', '1658', '1659', '1660',
    '1660', '1661', '1662', '1663', '1664', '1665', '1666', '1667', '1667', '1668', '1670', '1670',
    '1672', '1673', '1674', '1675', '1676', '1677', '1678', '1679', '1682', '1683', '1685', '1687',
    '1688', '1689', '1689', '1690', '1690', '1692', '1694', '1697', '1698', '1699', '1700', '1701',
    '1701', '1703', '1704', '1707', '1713', '1714', '1715', '1715', '1716', '1718', '1720', '1720',
    '1721', '1722', '1725', '1727', '1729', '1733', '1735', '1738', '1739', '1739', '1740', '1741',
    '1744', '1745', '1748', '1751', '1754', '1755', '1756', '1759', '1760', '1763', '1765', '1768',
    '1770', '1773', '1774', '1774', '1775', '1776', '1778', '1780', '1781', '1783', '1787', '1789',
    '1790', '1791', '1791', '1792', '1793', '1794', '1796', '1799', '1800', '1800', '1803', '1804',
    '1812', '1814', '1815', '1816', '1817', '1819', '1820', '1823', '1830', '1837', '1837-1838',
    '1845', '1846', '1848', '1848', '1850', '1853', '1857', '1861', '1863', '1865', '1867', '1867',
    '1870', '1871', '1876', '1879', '1881', '1882', '1883', '1884', '1885', '1886', '1888', '1889',
    '1890', '1891', '1893', '1894', '1896', '1897', '1898', '1899', '1900', '1900', '1901', '1903',
    '1904-1905', '1905', '1905', '1907', '1908', '1911', '1912', '1914', '1915', '1915', '1917',
    '1918', '1918', '1919', '1920', '1920', '1921', '1922', '1923', '1924', '1927', '1929', '1930',
    '1933', '1936', '1937', '1938', '1939', '1940', '1941', '1942', '1944', '1945', '1947', '1948',
    '1950', '1953', '1954', '1955', '1956', '1957', '1959', '1960', '1960', '1961', '1963', '1964',
    '1965', '1967', '1969', '1970', '1971', '1973', '1974', '1975', '1976', '1976', '1976', '1979',
    '1980', '1980', '1980', '1981', '1981', '1982', '1984', '1985', '1985', '1987', '1989', '1990',
    '1991', '1991', '1992', '1993', '1994', '1995', '1995', '1997', '1997', '1998', '1999', '2000',
    '2001', '2002', '2003', '2004', '2005', '2006', '2007', '2008', '2009', '2010', '2011', '2011',
    '2012', '2013', '2014', '2015', '2016', '2017', '2019', '2020');
  DY1 : Array[1..ND] Of Integer = (
    1460, 1461, 1462, 1464, 1467, 1469, 1471, 1474, 1476, 1477, 1478, 1480, 1482, 1492, 1492, 1493,
    1494, 1497, 1497, 1498, 1499, 1500, 1503, 1506, 1510, 1513, 1514, 1517, 1519, 1519, 1519, 1519,
    1521, 1522, 1524, 1525, 1526, 1527, 1529, 1530, 1531, 1532, 1533, 1534, 1534, 1535, 1536, 1537,
    1538, 1539, 1540, 1543, 1545, 1547, 1549, 1550, 1555, 1556, 1558, 1559, 1562, 1564, 1565, 1566,
    1567, 1568, 1570, 1571, 1572, 1573, 1576, 1577, 1578, 1579, 1581, 1582, 1585, 1586, 1587, 1588,
    1588, 1590, 1591, 1592, 1594, 1596, 1597, 1598, 1599, 1600, 1600, 1603, 1605, 1607, 1608, 1609,
    1610, 1611, 1615, 1615, 1616, 1618, 1619, 1620, 1621, 1625, 1625, 1627, 1627, 1628, 1629, 1630,
    1631, 1632, 1633, 1634, 1634, 1634, 1635, 1636, 1637, 1639, 1640, 1641, 1642, 1642, 1643, 1644,
    1645, 1646, 1647, 1648, 1649, 1650, 1651, 1652, 1653, 1654, 1655, 1656, 1657, 1658, 1659, 1660,
    1660, 1661, 1662, 1663, 1664, 1665, 1666, 1667, 1667, 1668, 1670, 1670, 1672, 1673, 1674, 1675,
    1676, 1677, 1678, 1679, 1682, 1683, 1685, 1687, 1688, 1689, 1689, 1690, 1690, 1692, 1694, 1697,
    1698, 1699, 1700, 1701, 1701, 1703, 1704, 1707, 1713, 1714, 1715, 1715, 1716, 1718, 1720, 1720,
    1721, 1722, 1725, 1727, 1729, 1733, 1735, 1738, 1739, 1739, 1740, 1741, 1744, 1745, 1748, 1751,
    1754, 1755, 1756, 1759, 1760, 1763, 1765, 1768, 1770, 1773, 1774, 1774, 1775, 1776, 1778, 1780,
    1781, 1783, 1787, 1789, 1790, 1791, 1791, 1792, 1793, 1794, 1796, 1799, 1800, 1800, 1803, 1804,
    1812, 1814, 1815, 1816, 1817, 1819, 1820, 1823, 1830, 1837, 1837, 1845, 1846, 1848, 1848, 1850,
    1853, 1857, 1861, 1863, 1865, 1867, 1867, 1870, 1871, 1876, 1879, 1881, 1882, 1883, 1884, 1885,
    1886, 1888, 1889, 1890, 1891, 1893, 1894, 1896, 1897, 1898, 1899, 1900, 1900, 1901, 1903, 1904,
    1905, 1905, 1907, 1908, 1911, 1912, 1914, 1915, 1915, 1917, 1918, 1918, 1919, 1920, 1920, 1921,
    1922, 1923, 1924, 1927, 1929, 1930, 1933, 1936, 1937, 1938, 1939, 1940, 1941, 1942, 1944, 1945,
    1947, 1948, 1950, 1953, 1954, 1955, 1956, 1957, 1959, 1960, 1960, 1961, 1963, 1964, 1965, 1967,
    1969, 1970, 1971, 1973, 1974, 1975, 1976, 1976, 1976, 1979, 1980, 1980, 1980, 1981, 1981, 1982,
    1984, 1985, 1985, 1987, 1989, 1990, 1991, 1991, 1992, 1993, 1994, 1995, 1995, 1997, 1997, 1998,
    1999, 2000, 2001, 2002, 2003, 2004, 2005, 2006, 2007, 2008, 2009, 2010, 2011, 2011, 2012, 2013,
    2014, 2015, 2016, 2017, 2019, 2020);
  DY2 : Array[1..ND] Of Integer = (
    1460, 1461, 1462, 1464, 1467, 1469, 1471, 1474, 1476, 1477, 1478, 1480, 1482, 1492, 1492, 1493,
    1494, 1497, 1497, 1498, 1499, 1500, 1503, 1506, 1510, 1513, 1514, 1517, 1519, 1519, 1519, 1519,
    1521, 1522, 1524, 1525, 1526, 1527, 1529, 1530, 1531, 1532, 1533, 1534, 1534, 1535, 1536, 1537,
    1538, 1539, 1540, 1543, 1545, 1547, 1549, 1550, 1555, 1556, 1558, 1559, 1562, 1564, 1565, 1566,
    1567, 1568, 1570, 1571, 1572, 1573, 1576, 1577, 1578, 1579, 1581, 1582, 1585, 1586, 1587, 1588,
    1588, 1590, 1591, 1592, 1594, 1596, 1597, 1598, 1599, 1600, 1600, 1603, 1605, 1607, 1608, 1609,
    1610, 1611, 1615, 1615, 1616, 1618, 1619, 1620, 1621, 1625, 1625, 1627, 1627, 1628, 1629, 1630,
    1631, 1632, 1633, 1634, 1634, 1634, 1635, 1636, 1637, 1639, 1640, 1641, 1642, 1642, 1643, 1644,
    1645, 1646, 1647, 1648, 1649, 1650, 1651, 1652, 1653, 1654, 1655, 1656, 1657, 1658, 1659, 1660,
    1660, 1661, 1662, 1663, 1664, 1665, 1666, 1667, 1667, 1668, 1670, 1670, 1672, 1673, 1674, 1675,
    1676, 1677, 1678, 1679, 1682, 1683, 1685, 1687, 1688, 1689, 1689, 1690, 1690, 1692, 1694, 1697,
    1698, 1699, 1700, 1701, 1701, 1703, 1704, 1707, 1713, 1714, 1715, 1715, 1716, 1718, 1720, 1720,
    1721, 1722, 1725, 1727, 1729, 1733, 1735, 1738, 1739, 1739, 1740, 1741, 1744, 1745, 1748, 1751,
    1754, 1755, 1756, 1759, 1760, 1763, 1765, 1768, 1770, 1773, 1774, 1774, 1775, 1776, 1778, 1780,
    1781, 1783, 1787, 1789, 1790, 1791, 1791, 1792, 1793, 1794, 1796, 1799, 1800, 1800, 1803, 1804,
    1812, 1814, 1815, 1816, 1817, 1819, 1820, 1823, 1830, 1837, 1838, 1845, 1846, 1848, 1848, 1850,
    1853, 1857, 1861, 1863, 1865, 1867, 1867, 1870, 1871, 1876, 1879, 1881, 1882, 1883, 1884, 1885,
    1886, 1888, 1889, 1890, 1891, 1893, 1894, 1896, 1897, 1898, 1899, 1900, 1900, 1901, 1903, 1905,
    1905, 1905, 1907, 1908, 1911, 1912, 1914, 1915, 1915, 1917, 1918, 1918, 1919, 1920, 1920, 1921,
    1922, 1923, 1924, 1927, 1929, 1930, 1933, 1936, 1937, 1938, 1939, 1940, 1941, 1942, 1944, 1945,
    1947, 1948, 1950, 1953, 1954, 1955, 1956, 1957, 1959, 1960, 1960, 1961, 1963, 1964, 1965, 1967,
    1969, 1970, 1971, 1973, 1974, 1975, 1976, 1976, 1976, 1979, 1980, 1980, 1980, 1981, 1981, 1982,
    1984, 1985, 1985, 1987, 1989, 1990, 1991, 1991, 1992, 1993, 1994, 1995, 1995, 1997, 1997, 1998,
    1999, 2000, 2001, 2002, 2003, 2004, 2005, 2006, 2007, 2008, 2009, 2010, 2011, 2011, 2012, 2013,
    2014, 2015, 2016, 2017, 2019, 2020);
  DLoc : Array[1..ND] Of Byte = (
    1, 1, 2, 3, 4, 5, 1, 6, 7, 8, 9, 5, 10, 5, 5, 5, 11, 12, 13, 14, 3, 15, 13, 3, 13, 16, 11, 17,
    18, 11, 11, 11, 17, 5, 19, 11, 13, 3, 11, 11, 1, 20, 1, 1, 21, 11, 1, 11, 11, 22, 1, 11, 11,
    23, 24, 11, 11, 25, 26, 11, 22, 22, 27, 28, 11, 28, 29, 30, 22, 30, 28, 31, 14, 28, 14, 11, 30,
    1, 5, 32, 33, 22, 31, 1, 22, 4, 22, 22, 34, 35, 1, 1, 1, 36, 21, 11, 22, 23, 11, 37, 11, 11,
    38, 39, 28, 1, 5, 21, 1, 22, 22, 22, 40, 1, 41, 42, 22, 11, 22, 11, 1, 43, 1, 44, 45, 1, 22,
    46, 1, 1, 1, 1, 1, 43, 43, 11, 1, 11, 47, 22, 1, 1, 1, 21, 1, 22, 1, 21, 22, 1, 1, 48, 22, 11,
    49, 1, 11, 22, 22, 22, 15, 1, 22, 1, 22, 50, 22, 51, 1, 1, 21, 44, 21, 52, 1, 53, 54, 55, 56,
    1, 45, 23, 57, 58, 21, 1, 22, 22, 23, 48, 22, 59, 11, 46, 23, 1, 22, 11, 46, 22, 60, 21, 61,
    62, 21, 63, 64, 22, 62, 65, 66, 21, 67, 21, 68, 69, 70, 71, 72, 73, 74, 72, 75, 62, 76, 48, 72,
    22, 77, 22, 78, 22, 22, 22, 3, 22, 79, 11, 22, 22, 23, 22, 80, 81, 77, 77, 82, 83, 22, 58, 73,
    44, 77, 22, 84, 77, 4, 13, 77, 77, 77, 85, 86, 3, 17, 87, 10, 77, 17, 80, 88, 13, 77, 15, 22,
    77, 22, 89, 22, 90, 77, 91, 92, 46, 17, 58, 93, 94, 7, 23, 11, 77, 46, 95, 11, 87, 17, 23, 11,
    81, 96, 77, 77, 23, 97, 17, 97, 46, 77, 13, 17, 98, 46, 99, 96, 11, 100, 101, 22, 102, 13, 103,
    104, 105, 106, 11, 107, 11, 108, 10, 73, 17, 77, 109, 110, 111, 112, 86, 113, 114, 77, 110, 77,
    46, 73, 115, 116, 73, 117, 77, 77, 86, 77, 4, 118, 119, 17, 17, 120, 77, 11, 121, 122, 123, 73,
    58, 77, 124, 11, 77, 77, 117, 125, 126, 117, 117, 77, 117, 77, 127, 128, 129, 77, 130, 131, 22,
    58, 77, 117, 117);
  DTx : Array[1..ND] Of Integer = (
    1418, 1420, 1421, 1422, 1423, 1424, 1426, 1427, 1428, 1429, 1431, 1433, 1435, 1437, 1439, 1441,
    1443, 1445, 1448, 1450, 1452, 1454, 1456, 1458, 1460, 1462, 1464, 1466, 1468, 1470, 1472, 1474,
    1476, 1478, 1480, 1482, 1484, 1486, 1488, 1491, 1493, 1495, 1497, 1500, 1503, 1505, 1507, 1509,
    1512, 1514, 1516, 1519, 1521, 1523, 1525, 1527, 1530, 1533, 1536, 1538, 1541, 1543, 1545, 1547,
    1549, 1552, 1554, 1557, 1560, 1563, 1565, 1568, 1570, 1573, 1576, 1578, 1580, 1582, 1584, 1586,
    1589, 1591, 1593, 1595, 1597, 1599, 1601, 1603, 1605, 1607, 1609, 1611, 1613, 1615, 1617, 1619,
    1621, 1623, 1625, 1627, 1629, 1631, 1633, 1635, 1639, 1643, 1646, 1650, 1652, 1655, 1659, 1662,
    1665, 1667, 1671, 1675, 1677, 1679, 1682, 1686, 1689, 1692, 1696, 1700, 1703, 1705, 1709, 1712,
    1715, 1718, 1721, 1724, 1727, 1730, 1733, 1736, 1739, 1742, 1745, 1748, 1750, 1753, 1756, 1759,
    1762, 1765, 1768, 1770, 1772, 1775, 1777, 1780, 1782, 1785, 1788, 1790, 1793, 1797, 1800, 1802,
    1805, 1807, 1809, 1812, 1815, 1818, 1821, 1824, 1826, 1829, 1832, 1835, 1837, 1840, 1842, 1844,
    1847, 1850, 1853, 1856, 1859, 1862, 1864, 1868, 1870, 1873, 1875, 1877, 1880, 1883, 1885, 1888,
    1890, 1892, 1894, 1896, 1898, 1900, 1902, 1904, 1906, 1908, 1910, 1913, 1915, 1918, 1920, 1922,
    1924, 1927, 1929, 1931, 1933, 1935, 1937, 1939, 1941, 1943, 1945, 1947, 1949, 1951, 1953, 1955,
    1957, 1960, 1962, 1964, 1966, 1968, 1970, 1972, 1974, 1976, 1978, 1980, 1982, 1984, 1986, 1988,
    1990, 1992, 1994, 1996, 1998, 2000, 2002, 2004, 2006, 2008, 2010, 2012, 2014, 2016, 2018, 2020,
    2023, 2026, 2029, 2031, 2033, 2035, 2037, 2039, 2041, 2043, 2045, 2047, 2049, 2051, 2053, 2056,
    2058, 2060, 2062, 2064, 2066, 2068, 2070, 2072, 2074, 2076, 2078, 2080, 2081, 2083, 2084, 2085,
    2086, 2088, 2089, 2090, 2092, 2093, 2095, 2097, 2098, 2100, 2101, 2102, 2104, 2107, 2109, 2113,
    2115, 2116, 2118, 2120, 2122, 2123, 2125, 2127, 2129, 2130, 2131, 2133, 2135, 2137, 2139, 2141,
    2144, 2146, 2147, 2149, 2151, 2153, 2155, 2157, 2159, 2161, 2163, 2166, 2168, 2170, 2172, 2174,
    2176, 2178, 2181, 2183, 2185, 2187, 2189, 2192, 2194, 2196, 2198, 2200, 2202, 2205, 2207, 2210,
    2213, 2215, 2218, 2221, 2224, 2226, 2229, 2231, 2234, 2236, 2239, 2241, 2244, 2246, 2248, 2251,
    2253, 2255, 2257, 2260, 2262, 2265, 2267, 2269, 2271, 2273, 2275, 2277, 2279, 2281, 2282, 2284,
    2286, 2288, 2290, 2292, 2294, 2296);

  { Les meilleurs amiraux de tous les temps }
  AName : Array[1..NADM] Of String[48] = (
    'Alfred von Tirpitz',
    'Andrew Cunningham',
    'Chester W. Nimitz',
    'Cornelis Tromp',
    'David Farragut',
    'Fabio Bonifacio de Gama',
    'F'#130'lix von Luckner',
    'Francis Drake',
    'George Dewey',
    'Heinz Lindemann',
    'Horatio Nelson',
    'Isoroku Yamamoto',
    'Jean Bart',
    'John Jellicoe',
    'Louis-Alexandre de Bourbon, comte de Toulouse',
    'Michiel de Ruyter',
    'Pierre Andr'#130' de Suffren',
    'Raymond Spruance',
    'Semyon Gorshkov',
    'Thomas Cochrane',
    'Yi Sun-sin');
  ADat : Array[1..NADM] Of String[14] = (
    '1849-1930',
    '1883-1963',
    '1885-1966',
    '1629-1691',
    '1801-1870',
    'XVIIe si'#138'cle',
    '1881-1966',
    '1540-1596',
    '1837-1917',
    '1881-1950',
    '1758-1805',
    '1884-1943',
    '1650-1702',
    '1859-1935',
    '1678-1737',
    '1607-1676',
    '1729-1788',
    '1886-1969',
    '1910-1988',
    '1775-1860',
    '1545-1598');
  APays : Array[1..NADM] Of String[32] = (
    'Allemagne',
    'Royaume-Uni',
    #144'tats-Unis',
    'Pays-Bas',
    #144'tats-Unis',
    'Portugal',
    'Allemagne',
    'Royaume-Uni',
    #144'tats-Unis',
    'Allemagne',
    'Royaume-Uni',
    'Japon',
    'France',
    'Royaume-Uni',
    'France',
    'Pays-Bas',
    'France',
    #144'tats-Unis',
    'URSS',
    'Royaume-Uni/Chili/Br'#130'sil/Gr'#138'ce',
    'Cor'#130'e');
  AY1 : Array[1..NADM] Of Integer = (
    1849, 1883, 1885, 1629, 1801, 1601, 1881, 1540, 1837, 1881, 1758, 1884, 1650, 1859, 1678, 1607,
    1729, 1886, 1910, 1775, 1545);
  AY2 : Array[1..NADM] Of Integer = (
    1930, 1963, 1966, 1691, 1870, 1700, 1966, 1596, 1917, 1950, 1805, 1943, 1702, 1935, 1737, 1676,
    1788, 1969, 1988, 1860, 1598);
  { 0 : dates exactes, 1 : siecle seulement (approximatif) }
  AApx : Array[1..NADM] Of Byte = (
    0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0);
  ACt : Array[1..NADM] Of Byte = (
    10, 2, 18, 7, 18, 5, 10, 2, 18, 10, 2, 30, 1, 2, 1, 7, 1, 18, 13, 2, 34);
  ATx : Array[1..NADM] Of Integer = (
    2298, 2301, 2303, 2307, 2309, 2312, 2314, 2316, 2319, 2322, 2324, 2328, 2331, 2333, 2336, 2340,
    2344, 2347, 2350, 2353, 2356);

  { Reference des vice-rois (ordre du site) ; groupe : pays sans la
    precision entre parentheses }
  VName : Array[1..NVR] Of String[80] = (
    'Alexandre Bariatinsky',
    'Alexandre Dondoukov-Korsakov',
    'Alexandre Tormassov',
    'Alexandre von Neidgart',
    'Alexis Iermolov',
    'Alphonse d''Aragon, archev'#136'que de Saragosse',
    'Andr'#130' de Melo e Castro, comte das Galveias',
    'Anton Bogdanovitch de Balmen',
    'Antonio Caballero y G'#162'ngora',
    'Antonio de Mendoza',
    'Antonio de Olaguer y Feli'#163,
    'Antonio de Ulloa',
    'Antonio Enr'#161'quez de Porres, '#130'v'#136'que de Malaga',
    'Antonio Enr'#161'quez de Porres, '#130'v'#136'que de Malaga',
    'Antonio Ib'#160#164'ez de la Riva Herrera, archev'#136'que de Saragosse',
    'Antonio Ib'#160#164'ez de la Riva Herrera, archev'#136'que de Saragosse',
    'Antonio Ignacio de la Pedrosa y Guerrero',
    'Antonio Jos'#130' Amar y Borb'#162'n',
    'Ant'#147'nio de Almeida Soares Portugal, marquis do Lavradio',
    'Ant'#147'nio Rolim de Moura Tavares, comte de Azambuja',
    'Ant'#147'nio Alvares da Cunha, comte da Cunha',
    'Archibald Campbell',
    'Artal de Arag'#162'n, comte de S'#160'stago',
    'Ascanio Colonna, cardinal',
    'Baltasar Cobos y Luna, comte de Castro',
    'Baltasar Cobos y Luna, comte de Castro',
    'Baltasar Hidalgo de Cisneros',
    'Baltasar Hidalgo de Cisneros',
    'Beltr'#160'n II de la Cueva y Toledo, IIIe duc d''Alburquerque',
    'Beltr'#160'n III de la Cueva y Castilla, VIe duc d''Alburquerque',
    'Benito P'#130'rez Brito',
    'Bernardino Fern'#160'ndez de Velasco y Tovar, duc de Fr'#161'as',
    'Carlos Antonio Spinelli, prince de Cariati',
    'Carlos de Arag'#162'n y Borja, duc de Villahermosa',
    'Charles de Bourbon, comte de Soissons',
    'Charles Joseph de Ligne',
    'Diego Carrillo de Mendoza y Pimentel, marquis de Gelves',
    'Diego Hurtado de Mendoza y de la Cerda, prince de Melito et duc de Francavilla',
    'Domingo Iudice, duc de Inverazzo',
    'Enrique Enr'#161'quez Pimentel, marquis de T'#160'vara',
    'Fernando de Alencastre',
    'Fernando de Borja y de Arag'#162'n',
    'Fernando Jos'#130' de Portugal e Castro, marquis de Aguiar',
    'Filippo Paulucci',
    'Francesco Maria Carafa, duc de Nocera',
    'Francisco de Melo, marquis de Villanueva',
    'Francisco Fern'#160'ndez de Castro y Andrade, comte de Lemos',
    'Francisco Gil de Taboada',
    'Francisco Idi'#160'quez Butr'#162'n, duc de Ciudad Real',
    'Francisco Javier de El'#161'o',
    'Francisco Javier Venegas',
    'Francisco Montalvo y Ambulodi',
    'Francisco Pignatelli, duc de Montele'#162'n',
    'Francisco Xavier Venegas',
    'Fran'#135'ois-Christophe duc de Damville',
    'Gabriel de Avil'#130's',
    'Gabriel de Avil'#130's y del Fierro',
    'Gast'#162'n de Moncada, marquis de Aytona',
    'Girolamo Carafa, marquis de Montenegro',
    'Godefroi, comte d''Estrades',
    'Gonz'#160'lez D'#160'vila',
    'Grand-duc Michel Nikola'#139'evitch',
    'Grand-duc Nicolas Nikola'#139'evitch',
    'Grigol Orbeliani (par int'#130'rim)',
    'Grigori Sergue'#139'evitch Golitsyne',
    'Grigori Vladimirovitch von Rozen',
    'Henri de Bourbon, prince de Cond'#130,
    'Henri de L'#130'vis, duc de Ventadour',
    'Henri II, duc de Montmorency',
    'Hernando de Arag'#162'n, archev'#136'que de Saragosse',
    'H'#130'ctor de Pignatelli Arag'#162'n, duc de Montele'#162'n',
    'Ievgueni Golovine',
    'Illarion Vorontsov-Dachkov',
    'Isaac de Razilly',
    'Isaac Pas, marquis de Feuqui'#138'res',
    'Ivan Goudovitch',
    'Ivan Goudovitch',
    'Ivan Paskevitch',
    'Ivan Petrovitch Saltykov',
    'Jacques de Liniers',
    'Jaime Fern'#160'ndez de H'#161'jar, comte de Salinas',
    'Jaime Jimeno de Lobera, '#130'v'#136'que de Teruel',
    'Jean de Poutrincourt',
    'Jean II d''Estr'#130'es',
    'Joaqu'#161'n del Pino',
    'Jorge de Mascarenhas, marquis de Montalvao',
    'Jorge de Villalonga',
    'Jos'#130' Alfonso Pizarro',
    'Jos'#130' Lu'#161's de Castro, comte de Resende',
    'Jos'#130' Manuel de Ezpeleta',
    'Jos'#130' Sol'#161's Folch de Cardona',
    'Juan Cebri'#160'n Pedro, archev'#136'que de Saragosse',
    'Juan de Acu'#164'a',
    'Juan de Gurrea',
    'Juan de la Cruz Mourge'#162'n',
    'Juan de S'#160'mano',
    'Juan de Torrezar D'#161'az Pimienta',
    'Juan II de Lanuza, Justicia Mayor de Arag'#162'n',
    'Juan Jos'#130' d''Autriche',
    'Juan Jos'#130' de V'#130'rtiz y Salcedo',
    'Juan Jos'#130' de V'#130'rtiz y Salcedo',
    'Juan Manuel Fern'#160'ndez Pacheco Cabrera, duc de Escalona',
    'Karl von Knorring',
    'Lord Mountbatten',
    'Lorenzo Onofre Colonna',
    'Louis Charles C'#130'sar Le Tellier, duc d''Estr'#130'e',
    'Louis de Bourbon, comte de Vermandois',
    'Luis de Velasco',
    'Lu'#161's de Almeida Silva Mascarenhas, marquis do Lavradio et comte de Avintes',
    'Lu'#161's de Vasconcelos e Sousa, comte de Figueir'#162,
    'Lu'#161's Pedro Peregrino de Carvalho e Ata'#161'de, comte de Atouguia',
    'Manuel Antonio Fl'#162'rez',
    'Manuel de Amat y Juniet',
    'Manuel Guirior',
    'Marcos de Noronha e Brito, comte dos Arcos',
    'Marcos Jos'#130' de Noronha e Brito, comte dos Arcos',
    'Mariano Osorio',
    'Marqu'#130's de Camarasa',
    'Mar'#130'chal Pons de Lausi'#138're Th'#130'mines (suppl'#130'ant)',
    'Mikhail Vorontsov',
    'Niccol'#149' Ludovisi, prince de Piombino',
    'Nicol'#160's Antonio de Arredondo',
    'Nicol'#160's del Campo',
    'Nikola'#139' Mouraviov-Amourski',
    'Nikola'#139' Rtichtchev',
    'Paul Tsitsianov',
    'Pavel Potemkine',
    'Pedro Ant'#147'nio de Noronha, marquis de Angeja',
    'Pedro de Ceballos',
    'Pedro de Cevallos',
    'Pedro Fajardo y Pimentel, marquis de los V'#130'lez',
    'Pedro Mart'#161'nez de Luna, comte de Morata',
    'Pedro Melo de Portugal',
    'Pedro Mendinueta y M'#163'zquiz',
    'Pedro Mess'#161'a de la Cerda',
    'Pedro Pablo Jim'#130'nez de Urrea, comte de Aranda',
    'Piotr Tekeli',
    'Prince h'#130'ritier Charles',
    'Prince h'#130'ritier Karl Johan',
    'Prince h'#130'ritier Oscar',
    'Rafael de Sobremonte',
    'Sebasti'#160'n de Eslava',
    'Sergue'#139' Cheremetiev',
    'Teodoro de Croix',
    'Teodoro Trivulcio, cardinal',
    'Vasco de Mascarenhas, comte de Obidos',
    'Vasco Fernandes C'#130'sar de Meneses, comte de Sabugosa',
    'Victor Marie, comte d''Estr'#130'e',
    'Warren Hastings',
    'Yakov Malama');
  VDat : Array[1..NVR] Of String[10] = (
    '1856-1862', '1882-1890', '1809-1811', '1842-1844', '1816-1827', '1517-1520', '1735-1749',
    '1788-1790', '1782-1789', '1495-1552', '1797-1799', '1716-1795', '1641-1641', '1645-1648',
    '1693-1693', '1702', '1718-1719', '1803-1810', '1760-1760', '1767-1769', '1763-1767',
    '1739-1791', '1575-1588', '1602-1604', '1692-1693', '1693-1699', '1809-1810', '1745-1829',
    '1535-1539', '1599-1602', '1812-1813', '1644-1645', '1688-1691', '-', '1612-1612', '1735-1814',
    '1610-1621', '1554-1564', '1693-1693', '1641-1641', '1662-1729', '1621-1632', '1801-1806',
    '1811-1812', '1639-1641', '1647-1649', '1649-1652', '1789-1789', '1664-1667', '1811-1811',
    '1810-1810', '1813-1818', '1654-1657', '1754-1838', '1644-1660', '1746-1810', '1799-1801',
    '1604-1610', '1632-1635', '1662-1686', '1870-1950', '1862-1882', '1916-1917', '1862-1862',
    '1896-1904', '1831-1838', '1612-1620', '1625-1627', '1620-1624', '1566-1575', '1667-1668',
    '1838-1842', '1904-1916', '1632-1636', '1660-1661', '1790-1798', '1806-1809', '1827-1831',
    '1788-1796', '1807-1809', '1681-1687', '1590-1593', '1605-1612', '1687-1707', '1801-1804',
    '1640-1641', '1719-1724', '1749-1753', '1790-1801', '1789-1797', '1753-1761', '1657-1658',
    '1658-1734', '1593-1599', '1819-1821', '1818-1819', '1782-1782', '1520-1535', '1669-1678',
    '1778-1784', '1719-1799', '1693-1693', '1801-1802', '1900-1979', '1678-1681', '1737-1763',
    '1678-1737', '1511-1564', '1769-1778', '1778-1790', '1749-1754', '1776-1781', '1707-1782',
    '1772-1776', '1806-1808', '1755-1760', '1777-1819', '1699-1702', '1616-1619', '1844-1854',
    '1658-1664', '1789-1795', '1784-1789', '1854-1856', '1812-1816', '1802-1806', '1785-1787',
    '1714-1718', '1768-1811', '1777-1778', '1635-1638', '1539-1554', '1795-1797', '1797-1803',
    '1761-1772', '1668-1668', '1787-1788', '1856-1884', '1814-1816', '1824-1833', '1804-1807',
    '1740-1749', '1890-1896', '1730-1792', '1642-1644', '1663-1667', '1720-1735', '1707-1737',
    '1732-1818', '1904-1904');
  VPays : Array[1..NVR] Of String[28] = (
    'Russie',
    'Russie',
    'Russie',
    'Russie',
    'Russie',
    'Espagne',
    'Portugal',
    'Russie',
    'Nouvelle-Grenade (Espagne)',
    'Nouvelle-Espagne',
    'Espagne',
    'P'#130'rou',
    'Espagne',
    'Espagne',
    'Espagne',
    'Espagne',
    'Nouvelle-Grenade (Espagne)',
    'Nouvelle-Grenade (Espagne)',
    'Portugal',
    'Portugal',
    'Portugal',
    'Inde britannique (Madras)',
    'Espagne',
    'Espagne',
    'Espagne',
    'Espagne',
    'Espagne',
    'R'#161'o de la Plata',
    'Espagne',
    'Espagne',
    'Nouvelle-Grenade (Espagne)',
    'Espagne',
    'Espagne',
    'Espagne',
    'France',
    'Pays-Bas autrichiens',
    'Espagne',
    'Espagne',
    'Espagne',
    'Espagne',
    'Nouvelle-Espagne',
    'Espagne',
    'Portugal',
    'Russie',
    'Espagne',
    'Espagne',
    'Espagne',
    'Nouvelle-Grenade (Espagne)',
    'Espagne',
    'Espagne',
    'Nouvelle-Grenade (Espagne)',
    'Nouvelle-Grenade (Espagne)',
    'Espagne',
    'Nouvelle-Espagne',
    'France',
    'R'#161'o de la Plata',
    'Espagne',
    'Espagne',
    'Espagne',
    'France',
    'France',
    'Russie',
    'Russie',
    'Russie',
    'Russie',
    'Russie',
    'France',
    'France',
    'France',
    'Espagne',
    'Espagne',
    'Russie',
    'Russie',
    'France',
    'France',
    'Russie',
    'Russie',
    'Russie',
    'Russie',
    'Espagne',
    'Espagne',
    'Espagne',
    'France',
    'France',
    'Espagne',
    'Portugal',
    'Nouvelle-Grenade (Espagne)',
    'Nouvelle-Grenade (Espagne)',
    'Portugal',
    'Nouvelle-Grenade (Espagne)',
    'Nouvelle-Grenade (Espagne)',
    'Espagne',
    'Nouvelle-Espagne',
    'Espagne',
    'Nouvelle-Grenade (Espagne)',
    'Nouvelle-Grenade (Espagne)',
    'Nouvelle-Grenade (Espagne)',
    'Espagne',
    'Espagne',
    'Espagne',
    'R'#161'o de la Plata',
    'Espagne',
    'Russie',
    'Inde britannique',
    'Espagne',
    'France',
    'France',
    'Nouvelle-Espagne',
    'Portugal',
    'Portugal',
    'Portugal',
    'Nouvelle-Grenade (Espagne)',
    'P'#130'rou',
    'Nouvelle-Grenade (Espagne)',
    'Portugal',
    'Portugal',
    'P'#130'rou',
    'Espagne',
    'France',
    'Russie',
    'Espagne',
    'Espagne',
    'Espagne',
    'Russie',
    'Russie',
    'Russie',
    'Russie',
    'Portugal',
    'R'#161'o de la Plata',
    'Espagne',
    'Espagne',
    'Espagne',
    'Espagne',
    'Nouvelle-Grenade (Espagne)',
    'Nouvelle-Grenade (Espagne)',
    'Espagne',
    'Russie',
    'Norv'#138'ge/Su'#138'de',
    'Norv'#138'ge/Su'#138'de',
    'Norv'#138'ge/Su'#138'de',
    'Espagne',
    'Nouvelle-Grenade (Espagne)',
    'Russie',
    'P'#130'rou',
    'Espagne',
    'Portugal',
    'Portugal',
    'France',
    'Inde britannique (Bengale)',
    'Russie');
  VY1 : Array[1..NVR] Of Integer = (
    1856, 1882, 1809, 1842, 1816, 1517, 1735, 1788, 1782, 1495, 1797, 1716, 1641, 1645, 1693, 1702,
    1718, 1803, 1760, 1767, 1763, 1739, 1575, 1602, 1692, 1693, 1809, 1745, 1535, 1599, 1812, 1644,
    1688, 0, 1612, 1735, 1610, 1554, 1693, 1641, 1662, 1621, 1801, 1811, 1639, 1647, 1649, 1789,
    1664, 1811, 1810, 1813, 1654, 1754, 1644, 1746, 1799, 1604, 1632, 1662, 1870, 1862, 1916, 1862,
    1896, 1831, 1612, 1625, 1620, 1566, 1667, 1838, 1904, 1632, 1660, 1790, 1806, 1827, 1788, 1807,
    1681, 1590, 1605, 1687, 1801, 1640, 1719, 1749, 1790, 1789, 1753, 1657, 1658, 1593, 1819, 1818,
    1782, 1520, 1669, 1778, 1719, 1693, 1801, 1900, 1678, 1737, 1678, 1511, 1769, 1778, 1749, 1776,
    1707, 1772, 1806, 1755, 1777, 1699, 1616, 1844, 1658, 1789, 1784, 1854, 1812, 1802, 1785, 1714,
    1768, 1777, 1635, 1539, 1795, 1797, 1761, 1668, 1787, 1856, 1814, 1824, 1804, 1740, 1890, 1730,
    1642, 1663, 1720, 1707, 1732, 1904);
  VY2 : Array[1..NVR] Of Integer = (
    1862, 1890, 1811, 1844, 1827, 1520, 1749, 1790, 1789, 1552, 1799, 1795, 1641, 1648, 1693, 1702,
    1719, 1810, 1760, 1769, 1767, 1791, 1588, 1604, 1693, 1699, 1810, 1829, 1539, 1602, 1813, 1645,
    1691, 0, 1612, 1814, 1621, 1564, 1693, 1641, 1729, 1632, 1806, 1812, 1641, 1649, 1652, 1789,
    1667, 1811, 1810, 1818, 1657, 1838, 1660, 1810, 1801, 1610, 1635, 1686, 1950, 1882, 1917, 1862,
    1904, 1838, 1620, 1627, 1624, 1575, 1668, 1842, 1916, 1636, 1661, 1798, 1809, 1831, 1796, 1809,
    1687, 1593, 1612, 1707, 1804, 1641, 1724, 1753, 1801, 1797, 1761, 1658, 1734, 1599, 1821, 1819,
    1782, 1535, 1678, 1784, 1799, 1693, 1802, 1979, 1681, 1763, 1737, 1564, 1778, 1790, 1754, 1781,
    1782, 1776, 1808, 1760, 1819, 1702, 1619, 1854, 1664, 1795, 1789, 1856, 1816, 1806, 1787, 1718,
    1811, 1778, 1638, 1554, 1797, 1803, 1772, 1668, 1788, 1884, 1816, 1833, 1807, 1749, 1896, 1792,
    1644, 1667, 1735, 1737, 1818, 1904);
  VGrp : Array[1..NVR] Of Byte = (
    1, 1, 1, 1, 1, 2, 3, 1, 4, 5, 2, 6, 2, 2, 2, 2, 4, 4, 3, 3, 3, 7, 2, 2, 2, 2, 2, 8, 2, 2, 4, 2,
    2, 2, 9, 10, 2, 2, 2, 2, 5, 2, 3, 1, 2, 2, 2, 4, 2, 2, 4, 4, 2, 5, 9, 8, 2, 2, 2, 9, 9, 1, 1,
    1, 1, 1, 9, 9, 9, 2, 2, 1, 1, 9, 9, 1, 1, 1, 1, 2, 2, 2, 9, 9, 2, 3, 4, 4, 3, 4, 4, 2, 5, 2, 4,
    4, 4, 2, 2, 2, 8, 2, 1, 7, 2, 9, 9, 5, 3, 3, 3, 4, 6, 4, 3, 3, 6, 2, 9, 1, 2, 2, 2, 1, 1, 1, 1,
    3, 8, 2, 2, 2, 2, 4, 4, 2, 1, 11, 11, 11, 2, 4, 1, 6, 2, 3, 3, 9, 7, 1);
  VTx : Array[1..NVR] Of Integer = (
    2360, 2361, 2362, 2363, 2364, 2365, 2366, 2367, 2368, 2369, 2372, 2373, 2375, 2376, 2377, 2378,
    2379, 2380, 2382, 2383, 2384, 2385, 2387, 2388, 2389, 2390, 2391, 2393, 2395, 2396, 2397, 2398,
    2399, 2400, 2401, 2402, 2404, 2405, 2406, 2407, 2408, 2410, 2411, 2412, 2413, 2414, 2415, 2416,
    2417, 2418, 2420, 2421, 2422, 2423, 2425, 2426, 2428, 2429, 2430, 2431, 2432, 2435, 2436, 2438,
    2439, 2440, 2441, 2442, 2443, 2444, 2445, 2446, 2447, 2448, 2449, 2450, 2451, 2452, 2453, 2454,
    2455, 2456, 2457, 2458, 2459, 2460, 2461, 2462, 2463, 2464, 2465, 2466, 2467, 2469, 2470, 2471,
    2472, 2473, 2474, 2475, 2476, 2478, 2479, 2480, 2482, 2483, 2485, 2487, 2489, 2490, 2491, 2492,
    2493, 2495, 2496, 2497, 2498, 2500, 2501, 2502, 2503, 2504, 2505, 2506, 2507, 2508, 2509, 2511,
    2512, 2514, 2516, 2517, 2518, 2519, 2520, 2521, 2522, 2523, 2525, 2527, 2530, 2532, 2533, 2534,
    2536, 2537, 2538, 2539, 2541, 2543);
  VgN : Array[1..NVG] Of String[24] = (
    'Russie',
    'Espagne',
    'Portugal',
    'Nouvelle-Grenade',
    'Nouvelle-Espagne',
    'P'#130'rou',
    'Inde britannique',
    'R'#161'o de la Plata',
    'France',
    'Pays-Bas autrichiens',
    'Norv'#138'ge/Su'#138'de');

{ --- fin des donnees generees --- }

{ ==================================================================== }
{ Types et variables                                                    }
{ ==================================================================== }

Type
  TView = Record
    Kind, Par : LongInt;       { sorte de vue et jeu, page, graphique ou tableau }
    Top, Sel : LongInt;        { premiere ligne montree, ligne choisie }
    SortCol, SortDir : LongInt; { tri : colonne (0..3), 1 croissant, -1 decroissant }
    FCent, FReg : LongInt;     { filtres : siecle (0 tous), region ou groupe (0 tous) }
    MaskOn : Boolean;          { filtre par les resultats d'une recherche }
    MaskName : String[40];
    UnitK : LongInt;           { unite : 0 siecle, 1 50 ans, 2 25 ans, 3 decennie }
    Opt : LongInt;             { option propre a la vue }
    FrY0, FrSpan : LongInt;    { frise : premiere annee et nombre d'annees montrees }
    Find : String[60];         { recherche dans la page }
  End;

Var
  { vues ouvertes }
  Vw : Array[1..MAXV] Of TView;
  NVw, CurV : LongInt;
  { lignes du tableau courant (indices dans le jeu de donnees) }
  Rows : Array[0..MAXROWS - 1] Of Integer;
  NRows, RowsDs : LongInt;
  MaskD : Array[1..ND] Of Boolean;
  MaskA : Array[1..NADM] Of Boolean;
  MaskV : Array[1..NVR] Of Boolean;
  { comparaison : series (1..8 region, 101.. pays, 0 aucune) }
  CmpSer : Array[1..4] Of LongInt;

  { image en memoire et surface de dessin courante }
  Fb : Array[0..CW * CH - 1] Of Byte;
  Bmi : Array[0..16 + 256 * 4 - 1] Of Byte;
  SP : PBytes;
  SW, SH : LongInt;
  Font : Array[0..4095] Of Byte;
  FontH : LongInt;
  FoldT : Array[0..255] Of Char;

  { Presentation Manager }
  OsHab, OsHmq, OsFrame, OsClient, OsMenu, Dummy : LongInt;
  NameZ, NameZ2 : Array[0..1023] Of Byte;
  TxtBuf : Array[0..1023] Of Byte;
  MenuT : Array[0..8191] Of Byte;
  MenuLen : LongInt;
  Qmsg : Array[0..7] Of LongInt;
  InDlg, MenuUp, TimerOn : LongInt;
  PopH : LongInt;              { menu surgissant en cours }
  CurTitle : String;
  StatMsg : String;
  Capt : LongInt;              { 1 : glisser le curseur de la barre de defilement }
  CaptOff : LongInt;
  FrPlay : Boolean;            { frise : defilement automatique }
  TypeYear : String[4];        { chiffres tapes : aller a une annee }
  TypeTick : LongInt;

  { essais }
  TestMode : Boolean;
  TOk, TTot : LongInt;

  { derniere recherche (Edition -> Rechercher) }
  FindKey : String[60];
  FindCase, FindWord : Boolean;

  { presse-papiers et exportation }
  ClipB : Array[0..32767] Of Byte;
  ClipN : LongInt;
  ClipCut : Boolean;
  ExpF : Text;
  ExpMode : LongInt;           { 0 presse-papiers, 1 fichier }
  ExpOk : Boolean;

  { page mise en forme }
  LyN, LyPage, LyWidth : LongInt;
  LyKind : Array[0..MAXLY - 1] Of Byte;    { 0 texte, 1 titre, 2 sous-titre, 3 puce, 4 puce 2, 5 note, 6 vide }
  LyX : Array[0..MAXLY - 1] Of Integer;    { retrait }
  LyJust : Array[0..MAXLY - 1] Of Boolean;
  LyBul : Array[0..MAXLY - 1] Of Byte;     { 1 : la ligne porte la puce }
  LyLink : Array[0..MAXLY - 1] Of Byte;    { lien vers la page (1..11), 0 aucun }
  LyLinkN : Array[0..MAXLY - 1] Of Byte;   { nombre de caracteres du lien }
  LyS : Array[0..MAXLY - 1] Of String[96];
  LyHits : LongInt;

  { tableau statistique }
  GN, GC, GBarCol, GBarMax : LongInt;
  GHead : Array[0..MAXGC - 1] Of String[24];
  GW : Array[0..MAXGC - 1] Of LongInt;      { largeur en caracteres }
  GAl : Array[0..MAXGC - 1] Of Byte;        { 0 gauche, 1 droite }
  GRow : Array[0..MAXGR - 1] Of String;     { cellules separees par '|' }
  GSty : Array[0..MAXGR - 1] Of Byte;       { 0 normal, 1 total (gras), 2 section }
  GVal : Array[0..MAXGR - 1] Of LongInt;    { valeur de la barre }
  GTitle : String[80];
  GNote : String[120];

  { resultats de recherche }
  RsN : LongInt;
  RsKind : Array[0..MAXRES - 1] Of Byte;    { 0 section, 1 date, 2 amiral, 3 vice-roi, 4 page, 5 rien }
  RsIdx : Array[0..MAXRES - 1] Of Integer;
  RsAux : Array[0..MAXRES - 1] Of Integer;  { page : ligne trouvee }
  RsHead : Array[0..15] Of String[80];      { textes des sections }
  RsNH : LongInt;
  RsTitle : String[80];
  RsCount : LongInt;                        { resultats (hors sections) }

  { barre d'outils }
  TbN : LongInt;
  TbX1, TbX2, TbCmd, TbKind : Array[0..15] Of LongInt;   { kind : 0 bouton, 1 liste, 2 etiquette, 3 bascule }
  TbOn : Array[0..15] Of Boolean;
  TbLab : Array[0..15] Of String[40];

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
Function WinQueryWindowRect(H, P : LongInt) : LongInt; External 'PMWIN';
Function WinQueryWindowText(H, Cch, P : LongInt) : LongInt; External 'PMWIN';
Function WinSetWindowText(H, P : LongInt) : LongInt; External 'PMWIN';
Function WinSetWindowPos(H, HB, X, Y, Cx, Cy, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinMessageBox(HPar, HOwn, PText, PCap, Id, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinPostMsg(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinSendMsg(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinCreateMenu(HPar, P : LongInt) : LongInt; External 'PMWIN';
Function WinPopupMenu(HPar, HOwn, HMenu, X, Y, Id, Fs : LongInt) : LongInt; External 'PMWIN';
Function WinQuerySysValue(HD, Ix : LongInt) : LongInt; External 'PMWIN';
Function WinStartTimer(Hab, H, Id, Dt : LongInt) : LongInt; External 'PMWIN';
Function WinStopTimer(Hab, H, Id : LongInt) : LongInt; External 'PMWIN';
Function WinSetFocus(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinSetCapture(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinQueryActiveWindow(HD : LongInt) : LongInt; External 'PMWIN';
Function WinSetActiveWindow(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinEnableWindow(H, En : LongInt) : LongInt; External 'PMWIN';
Function WinCalcFrameRect(H, P, FClient : LongInt) : LongInt; External 'PMWIN';
Function WinInvalidateRect(H, P, Incl : LongInt) : LongInt; External 'PMWIN';
Function WinSetPresParam(H, Id, Cb, P : LongInt) : LongInt; External 'PMWIN' Name 'WINSETPRESPARAM';
Function WinOpenClipbrd(Hab : LongInt) : LongInt; External 'PMWIN';
Function WinEmptyClipbrd(Hab : LongInt) : LongInt; External 'PMWIN';
Function WinSetClipbrdData(Hab, Data, Fmt, Info : LongInt) : LongInt; External 'PMWIN';
Function WinCloseClipbrd(Hab : LongInt) : LongInt; External 'PMWIN';
Function GpiDrawBits(Hps, PBits, Pbmi, N, P, Rop, Fl : LongInt) : LongInt; External 'PMGPI';
Function VioGetFont(PInfo, H : LongInt) : LongInt; External 'VIOCALLS' Name 'VioGetFont';
Function KTicks : LongInt; External 'DOSCALLS' Name 'GetTickCount';

{ ==================================================================== }
{ Outils                                                                }
{ ==================================================================== }

Procedure WrB(A, V : LongInt);
Type PByte1 = ^Byte;
Var Q : PByte1;
Begin
  Q := Pointer(A);
  Q^ := V;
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

Procedure PutZ(A : LongInt; S : String);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do WrB(A + K - 1, Ord(S[K]));
  WrB(A + Length(S), 0);
End;

Function OsZ(S : String) : LongInt;
Begin
  PutZ(LongInt(@NameZ), S);
  OsZ := LongInt(@NameZ);
End;

Function OsZ2(S : String) : LongInt;
Begin
  PutZ(LongInt(@NameZ2), S);
  OsZ2 := LongInt(@NameZ2);
End;

Function Lo16(V : LongInt) : LongInt;
Begin
  Lo16 := V And $FFFF;
End;

Function Hi16(V : LongInt) : LongInt;
Begin
  Hi16 := (V Shr 16) And $FFFF;
End;

{ moities signees d'un parametre de message (coordonnees de la souris) }
Function SLo(V : LongInt) : LongInt;
Begin
  V := V And $FFFF;
  If V > 32767 Then V := V - 65536;
  SLo := V;
End;

Function SHi(V : LongInt) : LongInt;
Begin
  V := (V Shr 16) And $FFFF;
  If V > 32767 Then V := V - 65536;
  SHi := V;
End;

Function IStr(N : LongInt) : String;
Var S : String;
Begin
  Str(N, S);
  IStr := S;
End;

Function MinI(A, B : LongInt) : LongInt;
Begin
  If A < B Then MinI := A Else MinI := B;
End;

Function MaxI(A, B : LongInt) : LongInt;
Begin
  If A > B Then MaxI := A Else MaxI := B;
End;

{ nombre avec une decimale (dixiemes entiers : pas de virgule flottante) }
Function Dec1(Dix : LongInt) : String;
Var S : String; Neg : Boolean;
Begin
  Neg := Dix < 0;
  If Neg Then Dix := -Dix;
  S := IStr(Dix Div 10) + ',' + IStr(Dix Mod 10);
  If Neg Then S := '-' + S;
  Dec1 := S;
End;

{ pourcentage A / B en dixiemes, arrondi }
Function Pct10(A, B : LongInt) : LongInt;
Begin
  If B <= 0 Then Pct10 := 0 Else Pct10 := (A * 1000 + B Div 2) Div B;
End;

Function PadR(S : String; N : LongInt) : String;
Begin
  If Length(S) > N Then S := Copy(S, 1, N);
  While Length(S) < N Do S := S + ' ';
  PadR := S;
End;

Function PadL(S : String; N : LongInt) : String;
Begin
  While Length(S) < N Do S := ' ' + S;
  PadL := S;
End;

Function TrimS(S : String) : String;
Var I, J : LongInt;
Begin
  I := 1; J := Length(S);
  While (I <= J) And (S[I] = ' ') Do Inc(I);
  While (J >= I) And (S[J] = ' ') Do Dec(J);
  If J < I Then TrimS := '' Else TrimS := Copy(S, I, J - I + 1);
End;

{ entier positif ecrit en chiffres (False sinon ou s'il est demesure) }
Function ParseInt(S : String; Var V : LongInt) : Boolean;
Var K : LongInt; Neg : Boolean;
Begin
  ParseInt := False;
  S := TrimS(S);
  V := 0;
  If S = '' Then Exit;
  Neg := False;
  If S[1] = '-' Then
  Begin
    Neg := True;
    S := Copy(S, 2, 255);
  End;
  If (S = '') Or (Length(S) > 6) Then Exit;
  For K := 1 To Length(S) Do
  Begin
    If (S[K] < '0') Or (S[K] > '9') Then Exit;
    V := V * 10 + Ord(S[K]) - 48;
  End;
  If Neg Then V := -V;
  ParseInt := True;
End;

{ journal du mode /TEST : port serie COM1 }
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

{ chiffres romains (1..39) }
Function Roman(N : LongInt) : String;
Const U : Array[0..9] Of String[4] = ('', 'I', 'II', 'III', 'IV', 'V', 'VI', 'VII', 'VIII', 'IX');
Var S : String;
Begin
  S := '';
  While N >= 10 Do
  Begin
    S := S + 'X';
    Dec(N, 10);
  End;
  Roman := S + U[N];
End;

{ siecle d'une annee (an 1 a 100 : Ier siecle) }
Function CentOf(Y : LongInt) : LongInt;
Begin
  If Y <= 0 Then CentOf := 0 Else CentOf := (Y - 1) Div 100 + 1;
End;

Function CentShort(C : LongInt) : String;
Begin
  If C = 1 Then CentShort := 'Ier' Else CentShort := Roman(C) + 'e';
End;

Function CentName(C : LongInt) : String;
Begin
  CentName := CentShort(C) + ' si'#138'cle';
End;

Procedure InitFold;
Var K : LongInt;
Begin
  For K := 0 To 255 Do FoldT[K] := UpCase(Chr(K));
  For K := 128 To 165 Do FoldT[K] := FoldHi[K - 127];
End;

{ texte sans accents en majuscules }
Function Fold(S : String) : String;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do S[K] := FoldT[Ord(S[K])];
  Fold := S;
End;

Function IsAlnum(C : Char) : Boolean;
Begin
  C := FoldT[Ord(C)];
  IsAlnum := ((C >= 'A') And (C <= 'Z')) Or ((C >= '0') And (C <= '9'));
End;

{ recherche de Key dans S : casse et accents respectes ou non, mots
  entiers ou non ; Key doit deja etre plie si Exact est faux }
Function Match(S, Key : String; Exact, Whole : Boolean) : Boolean;
Var P, Q : LongInt; T : String;
Begin
  Match := False;
  If Key = '' Then Exit;
  If Exact Then T := S Else T := Fold(S);
  Q := 0;
  Repeat
    P := Pos(Key, Copy(T, Q + 1, 255));
    If P = 0 Then Exit;
    P := P + Q;
    If Not Whole Then
    Begin
      Match := True;
      Exit;
    End;
    If ((P = 1) Or Not IsAlnum(T[P - 1])) And
       ((P + Length(Key) > Length(T)) Or Not IsAlnum(T[P + Length(Key)])) Then
    Begin
      Match := True;
      Exit;
    End;
    Q := P;
  Until Q >= Length(T);
End;

{ ==================================================================== }
{ Acces aux donnees                                                     }
{ ==================================================================== }

Function TxTag(I : LongInt) : Char;
Var S : String[75];
Begin
  S := TX[I];
  If S = '' Then TxTag := ' ' Else TxTag := S[1];
End;

Function TxStr(I : LongInt) : String;
Var S : String[75];
Begin
  S := TX[I];
  TxStr := Copy(S, 2, 80);
End;

{ dernier morceau (exclu) d'un bloc qui commence en I }
Function TxEnd(I : LongInt) : LongInt;
Begin
  Inc(I);
  While (I < NTX) And (TxTag(I) = '+') Do Inc(I);
  TxEnd := I;
End;

{ debut d'un bloc (au plus 255 caracteres, '...' s'il est plus long) }
Function TxHead(I, MaxL : LongInt) : String;
Var S, T : String; E : LongInt;
Begin
  E := TxEnd(I);
  S := TxStr(I);
  Inc(I);
  While (I < E) And (Length(S) < MaxL) Do
  Begin
    T := TxStr(I);
    If Length(S) + 1 + Length(T) > 250 Then T := Copy(T, 1, 249 - Length(S));
    S := S + ' ' + T;
    Inc(I);
  End;
  If (Length(S) > MaxL) Or (I < E) Then
  Begin
    S := Copy(S, 1, MaxL - 3);
    While (Length(S) > 0) And (S[Length(S)] = ' ') Do Delete(S, Length(S), 1);
    S := S + '...';
  End;
  TxHead := S;
End;

{ recherche dans un bloc de morceaux (fenetre glissante entre deux
  morceaux pour trouver un mot coupe par le decoupage) }
Function TxMatch(I : LongInt; Key : String; Exact, Whole : Boolean) : Boolean;
Var E : LongInt; Prev, Cur : String;
Begin
  TxMatch := True;
  E := TxEnd(I);
  Prev := '';
  While I < E Do
  Begin
    Cur := TxStr(I);
    If Prev <> '' Then
    Begin
      If Match(Copy(Prev, MaxI(1, Length(Prev) - 70), 80) + ' ' + Cur, Key, Exact, Whole) Then Exit;
    End
    Else If Match(Cur, Key, Exact, Whole) Then Exit;
    Prev := Cur;
    Inc(I);
  End;
  TxMatch := False;
End;

{ pays principal, second pays et region d'un evenement }
Function DCt1(I : LongInt) : LongInt;
Begin
  DCt1 := LocC1[DLoc[I]];
End;

Function DCt2(I : LongInt) : LongInt;
Begin
  DCt2 := LocC2[DLoc[I]];
End;

Function DReg(I : LongInt) : LongInt;
Begin
  DReg := CtR[LocC1[DLoc[I]]];
End;

{ l'evenement touche-t-il la serie V (1..8 region, 101.. pays) ? }
Function DInSer(I, V : LongInt) : Boolean;
Var A, B : LongInt;
Begin
  A := DCt1(I); B := DCt2(I);
  If V <= 0 Then DInSer := False
  Else If V <= NREG Then DInSer := (CtR[A] = V) Or ((B > 0) And (CtR[B] = V))
  Else DInSer := (A = V - 100) Or (B = V - 100);
End;

Function SerName(V : LongInt) : String;
Begin
  If (V >= 1) And (V <= NREG) Then SerName := RgN[V]
  Else If (V > 100) And (V <= 100 + NCTRY) Then SerName := CtN[V - 100]
  Else SerName := '(aucune)';
End;

{ annees d'un enregistrement (0 : inconnues) }
Function RecY1(Ds, I : LongInt) : LongInt;
Begin
  Case Ds Of
    DS_DATES : RecY1 := DY1[I];
    DS_ADM : RecY1 := AY1[I];
  Else RecY1 := VY1[I];
  End;
End;

Function RecY2(Ds, I : LongInt) : LongInt;
Begin
  Case Ds Of
    DS_DATES : RecY2 := DY2[I];
    DS_ADM : RecY2 := AY2[I];
  Else RecY2 := VY2[I];
  End;
End;

Function RecTx(Ds, I : LongInt) : LongInt;
Begin
  Case Ds Of
    DS_DATES : RecTx := DTx[I];
    DS_ADM : RecTx := ATx[I];
  Else RecTx := VTx[I];
  End;
End;

Function DsCount(Ds : LongInt) : LongInt;
Begin
  Case Ds Of
    DS_DATES : DsCount := ND;
    DS_ADM : DsCount := NADM;
  Else DsCount := NVR;
  End;
End;

Function DsName(Ds : LongInt) : String;
Begin
  Case Ds Of
    DS_DATES : DsName := 'Dictionnaire des dates';
    DS_ADM : DsName := 'Les meilleurs amiraux de tous les temps';
  Else DsName := 'R'#130'f'#130'rence des vice-rois';
  End;
End;

{ groupe (filtre et couleurs) : region pour les dates, pays pour les
  amiraux, pays du vice-roi }
Function RecGrp(Ds, I : LongInt) : LongInt;
Begin
  Case Ds Of
    DS_DATES : RecGrp := DReg(I);
    DS_ADM : RecGrp := ACt[I];
  Else RecGrp := VGrp[I];
  End;
End;

Function GrpName(Ds, G : LongInt) : String;
Begin
  If G <= 0 Then GrpName := ''
  Else Case Ds Of
    DS_DATES : GrpName := RgN[G];
    DS_ADM : GrpName := CtN[G];
  Else GrpName := VgN[G];
  End;
End;

{ couleur d'un groupe de vice-rois ou d'un pays }
Function GrpColor(K : LongInt) : LongInt;
Const Pal : Array[0..10] Of Byte = (1, 4, 2, 5, 6, 3, 12, 9, 8, 13, 10);
Begin
  GrpColor := Pal[(K - 1) Mod 11];
End;

{ un enregistrement chevauche-t-il les annees A..B ? }
Function RecOverlap(Ds, I, A, B : LongInt) : Boolean;
Var Y1, Y2 : LongInt;
Begin
  Y1 := RecY1(Ds, I); Y2 := RecY2(Ds, I);
  RecOverlap := (Y1 > 0) And (Y1 <= B) And (Y2 >= A);
End;

{ nombre d'evenements du dictionnaire dans A..B (annee de debut) }
Function CountDates(A, B : LongInt) : LongInt;
Var I, N : LongInt;
Begin
  N := 0;
  For I := 1 To ND Do
    If (DY1[I] >= A) And (DY1[I] <= B) Then Inc(N);
  CountDates := N;
End;

{ ==================================================================== }
{ Dessin dans une image en memoire (Y vers le bas)                      }
{ ==================================================================== }

Procedure InitBmi(W, H : LongInt; P : LongInt);
Const
  Pal : Array[0..15] Of LongInt = (
    $000000, $0000AA, $00AA00, $00AAAA, $AA0000, $AA00AA, $AA5500, $AAAAAA,
    $555555, $5555FF, $55FF55, $55FFFF, $FF5555, $FF55FF, $FFFF55, $FFFFFF);
Var I, A : LongInt;
Begin
  FillChar(Pointer(P)^, 16 + 256 * 4, 0);
  WrL(P, 16);
  WrL(P + 4, W);
  WrL(P + 8, H);
  WrW(P + 12, 1);
  WrW(P + 14, 8);
  For I := 0 To 15 Do
  Begin
    A := P + 16 + I * 4;
    WrB(A, Pal[I] And 255);
    WrB(A + 1, (Pal[I] Shr 8) And 255);
    WrB(A + 2, (Pal[I] Shr 16) And 255);
  End;
End;

{ police 8 x 16 du VGA (VIOCALLS) }
Procedure InitFont;
Var K : LongInt; Inf : Array[0..15] Of Byte; P : PBytes;
Begin
  FontH := 0;
  FillChar(Font, SizeOf(Font), 0);
  For K := 0 To 15 Do Inf[K] := 0;
  Inf[0] := 14; Inf[2] := 1;
  If VioGetFont(LongInt(@Inf), 0) <> 0 Then
  Begin
    Inf[2] := 0;
    If VioGetFont(LongInt(@Inf), 0) <> 0 Then Exit;
  End;
  P := Pointer(Inf[8] Or (Inf[9] Shl 8) Or (Inf[10] Shl 16) Or (Inf[11] Shl 24));
  K := Inf[6] Or (Inf[7] Shl 8);
  If (P = Nil) Or (K < 8) Or (K > 16) Then Exit;
  Move(P^[0], Font, 256 * K);
  FontH := K;
End;

Procedure SurfSet(P : Pointer; W, H : LongInt);
Begin
  SP := P; SW := W; SH := H;
End;

{ rectangle plein, X2 et Y2 exclus }
Procedure Fill(X1, Y1, X2, Y2, C : LongInt);
Var Y : LongInt;
Begin
  If X1 < 0 Then X1 := 0;
  If Y1 < 0 Then Y1 := 0;
  If X2 > SW Then X2 := SW;
  If Y2 > SH Then Y2 := SH;
  If (X2 <= X1) Or (Y2 <= Y1) Then Exit;
  For Y := Y1 To Y2 - 1 Do FillChar(SP^[(SH - 1 - Y) * SW + X1], X2 - X1, C);
End;

Procedure Pix(X, Y, C : LongInt);
Begin
  If (X >= 0) And (Y >= 0) And (X < SW) And (Y < SH) Then SP^[(SH - 1 - Y) * SW + X] := C;
End;

Procedure HLine(X1, X2, Y, C : LongInt);
Begin
  Fill(X1, Y, X2 + 1, Y + 1, C);
End;

Procedure VLine(X, Y1, Y2, C : LongInt);
Begin
  Fill(X, Y1, X + 1, Y2 + 1, C);
End;

Procedure Frame(X1, Y1, X2, Y2, C : LongInt);
Begin
  HLine(X1, X2, Y1, C); HLine(X1, X2, Y2, C);
  VLine(X1, Y1, Y2, C); VLine(X2, Y1, Y2, C);
End;

{ relief : Lt en haut et a gauche, Dk en bas et a droite (bords inclus) }
Procedure Bevel(X1, Y1, X2, Y2, Lt, Dk : LongInt);
Begin
  HLine(X1, X2, Y1, Lt); VLine(X1, Y1, Y2, Lt);
  HLine(X1, X2, Y2, Dk); VLine(X2, Y1, Y2, Dk);
End;

{ trait de Bresenham ; Pat : motif de 16 bits ($FFFF plein) }
Procedure Line(X1, Y1, X2, Y2, C, Pat : LongInt);
Var Dx, Dy, Sx, Sy, E, E2, N : LongInt;
Begin
  Dx := Abs(X2 - X1); Dy := -Abs(Y2 - Y1);
  If X1 < X2 Then Sx := 1 Else Sx := -1;
  If Y1 < Y2 Then Sy := 1 Else Sy := -1;
  E := Dx + Dy; N := 0;
  While True Do
  Begin
    If ((Pat Shr (N And 15)) And 1) <> 0 Then Pix(X1, Y1, C);
    Inc(N);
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

{ rectangle hachure (diagonales) }
Procedure Hatch(X1, Y1, X2, Y2, C : LongInt);
Var X, Y : LongInt;
Begin
  For Y := MaxI(Y1, 0) To MinI(Y2, SH) - 1 Do
    For X := MaxI(X1, 0) To MinI(X2, SW) - 1 Do
      If ((X + Y) And 3) = 0 Then SP^[(SH - 1 - Y) * SW + X] := C;
End;

{ un caractere ; Y : haut de la cellule de 16 points }
Procedure Glyph(X, Y, Ch, C : LongInt);
Var R, B, Bits, Py, Top, A : LongInt;
Begin
  If FontH = 0 Then Exit;
  If (X < 0) Or (X + 8 > SW) Then Exit;
  Top := Y + (16 - FontH) Div 2;
  For R := 0 To FontH - 1 Do
  Begin
    Py := Top + R;
    If (Py >= 0) And (Py < SH) Then
    Begin
      Bits := Font[Ch * FontH + R];
      If Bits <> 0 Then
      Begin
        A := (SH - 1 - Py) * SW + X;
        For B := 0 To 7 Do
          If (Bits And ($80 Shr B)) <> 0 Then SP^[A + B] := C;
      End;
    End;
  End;
End;

Procedure Text(X, Y : LongInt; S : String; C : LongInt);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do Glyph(X + (K - 1) * 8, Y, Ord(S[K]), C);
End;

{ gras : deux passes decalees d'un point }
Procedure TextB(X, Y : LongInt; S : String; C : LongInt);
Begin
  Text(X, Y, S, C);
  Text(X + 1, Y, S, C);
End;

{ texte limite a W points (coupe avec '...') }
Function Clip(S : String; W : LongInt) : String;
Var N : LongInt;
Begin
  N := W Div 8;
  If N < 0 Then N := 0;
  If Length(S) > N Then
  Begin
    If N > 3 Then S := Copy(S, 1, N - 3) + '...' Else S := Copy(S, 1, N);
  End;
  Clip := S;
End;

Procedure TextC(X, Y, W : LongInt; S : String; C : LongInt);
Begin
  Text(X, Y, Clip(S, W), C);
End;

{ aligne a droite dans X..X+W }
Procedure TextR(X, Y, W : LongInt; S : String; C : LongInt);
Begin
  S := Clip(S, W);
  Text(X + W - Length(S) * 8, Y, S, C);
End;

{ centre dans X..X+W }
Procedure TextM(X, Y, W : LongInt; S : String; C : LongInt);
Begin
  S := Clip(S, W);
  Text(X + (W - Length(S) * 8) Div 2, Y, S, C);
End;

{ bouton en relief (Down : enfonce) }
Procedure Button(X1, Y1, X2, Y2 : LongInt; S : String; Down, Enabled : Boolean);
Var C, D : LongInt;
Begin
  Fill(X1, Y1, X2 + 1, Y2 + 1, cGris);
  Frame(X1, Y1, X2, Y2, cNoir);
  If Down Then Bevel(X1 + 1, Y1 + 1, X2 - 1, Y2 - 1, cGrisF, cBlanc)
  Else Bevel(X1 + 1, Y1 + 1, X2 - 1, Y2 - 1, cBlanc, cGrisF);
  If Enabled Then C := cNoir Else C := cGrisF;
  If Down Then D := 1 Else D := 0;
  TextM(X1 + D, Y1 + (Y2 - Y1 - 15) Div 2 + D, X2 - X1, S, C);
End;

{ petite fleche (glyphes 30 a 31 du VGA : triangles) }
Procedure ArrowDown(X, Y, C : LongInt);
Var I : LongInt;
Begin
  For I := 0 To 3 Do HLine(X + I, X + 6 - I, Y + I, C);
End;

Procedure ArrowUp(X, Y, C : LongInt);
Var I : LongInt;
Begin
  For I := 0 To 3 Do HLine(X + I, X + 6 - I, Y + 3 - I, C);
End;

{ barre de defilement verticale dessinee (X, Y1..Y2) : Pos dans 0..Max,
  Page lignes montrees }
Procedure SbDraw(X, Y1, Y2, Pos, Max, Page : LongInt);
Var L, T, Ts : LongInt;
Begin
  Fill(X, Y1, X + SBW, Y2, cGris);
  Hatch(X, Y1 + SBW, X + SBW, Y2 - SBW, cBlanc);
  Button(X, Y1, X + SBW - 1, Y1 + SBW - 1, '', False, True);
  ArrowUp(X + 5, Y1 + 6, cNoir);
  Button(X, Y2 - SBW, X + SBW - 1, Y2 - 1, '', False, True);
  ArrowDown(X + 5, Y2 - SBW + 6, cNoir);
  L := Y2 - Y1 - 2 * SBW;
  If (Max <= 0) Or (L < 8) Then Exit;
  Ts := (L * Page) Div (Max + Page);
  If Ts < 12 Then Ts := 12;
  If Ts > L Then Ts := L;
  T := Y1 + SBW + ((L - Ts) * Pos) Div Max;
  Button(X, T, X + SBW - 1, T + Ts - 1, '', False, True);
End;

{ partie touchee de la barre : 1 haut, 2 bas, 3 page haut, 4 page bas,
  5 curseur (Off : decalage dans le curseur) }
Function SbHit(Y, Y1, Y2, Pos, Max, Page : LongInt; Var Off : LongInt) : LongInt;
Var L, T, Ts : LongInt;
Begin
  SbHit := 0; Off := 0;
  If (Y < Y1) Or (Y >= Y2) Then Exit;
  If Y < Y1 + SBW Then Begin SbHit := 1; Exit; End;
  If Y >= Y2 - SBW Then Begin SbHit := 2; Exit; End;
  L := Y2 - Y1 - 2 * SBW;
  If (Max <= 0) Or (L < 8) Then Exit;
  Ts := (L * Page) Div (Max + Page);
  If Ts < 12 Then Ts := 12;
  If Ts > L Then Ts := L;
  T := Y1 + SBW + ((L - Ts) * Pos) Div Max;
  If Y < T Then SbHit := 3
  Else If Y >= T + Ts Then SbHit := 4
  Else
  Begin
    SbHit := 5;
    Off := Y - T;
  End;
End;

{ position d'apres le curseur glisse jusqu'a Y }
Function SbTrack(Y, Y1, Y2, Max, Page, Off : LongInt) : LongInt;
Var L, Ts, P : LongInt;
Begin
  L := Y2 - Y1 - 2 * SBW;
  SbTrack := 0;
  If (Max <= 0) Or (L < 8) Then Exit;
  Ts := (L * Page) Div (Max + Page);
  If Ts < 12 Then Ts := 12;
  If Ts > L Then Ts := L;
  If L - Ts <= 0 Then Exit;
  P := ((Y - Off - Y1 - SBW) * Max + (L - Ts) Div 2) Div (L - Ts);
  SbTrack := MaxI(0, MinI(P, Max));
End;

{ pas de graduation "rond" pour une valeur maximale (au plus 8 traits) }
Function NiceStep(Max : LongInt) : LongInt;
Var S : LongInt;
Begin
  S := 1;
  While True Do
  Begin
    If Max Div S <= 8 Then Break;
    If Max Div (S * 2) <= 8 Then Begin S := S * 2; Break; End;
    If Max Div (S * 5) <= 8 Then Begin S := S * 5; Break; End;
    S := S * 10;
  End;
  NiceStep := S;
End;

{ angle de (Dx, Dy) en dixiemes de degre (0..3599, 0 vers le haut, sens
  horaire ; Dy compte vers le bas) }
Function Angle10(Dx, Dy : LongInt) : LongInt;
Var A : Double; R : LongInt;
Begin
  If (Dx = 0) And (Dy = 0) Then
  Begin
    Angle10 := 0;
    Exit;
  End;
  If Dx = 0 Then
  Begin
    If Dy < 0 Then Angle10 := 0 Else Angle10 := 1800;
    Exit;
  End;
  A := ArcTan(Abs(Dy) / Abs(Dx)) * 1800.0 / Pi;   { 0..900 }
  R := Round(A);
  If (Dx > 0) And (Dy <= 0) Then Angle10 := 900 - R
  Else If (Dx > 0) And (Dy > 0) Then Angle10 := 900 + R
  Else If (Dx < 0) And (Dy > 0) Then Angle10 := 2700 - R
  Else Angle10 := (2700 + R) Mod 3600;
End;

{ ==================================================================== }
{ Vues, lignes des tableaux, tri et filtres                             }
{ ==================================================================== }

Var
  SortKey : Array[0..MAXROWS - 1] Of String[40];
  { comparaisons : periodes A et B, series A et B }
  CpA1, CpA2, CpB1, CpB2, CrA, CrB : LongInt;

Const
  UnitYears : Array[0..3] Of LongInt = (100, 50, 25, 10);
  UnitName : Array[0..3] Of String[16] = ('Si'#138'cle', 'Demi-si'#138'cle', 'Quart de si'#138'cle', 'D'#130'cennie');
  YMIN = 1460; YMAX = 2020;    { bornes du Dictionnaire des dates }

Function NCols(Ds : LongInt) : LongInt;
Begin
  If Ds = DS_DATES Then NCols := 3 Else NCols := 4;
End;

{ largeur des colonnes (points) ; la derniere prend le reste }
Function ColW(Ds, C : LongInt) : LongInt;
Const
  WD : Array[0..2] Of LongInt = (88, 200, 0);
  WA : Array[0..3] Of LongInt = (200, 104, 136, 0);
  WV : Array[0..3] Of LongInt = (256, 88, 168, 0);
Var W, K : LongInt;
Begin
  If C = NCols(Ds) - 1 Then
  Begin
    W := CW - SBW - 2;
    For K := 0 To C - 1 Do W := W - ColW(Ds, K);
    ColW := W;
  End
  Else If Ds = DS_DATES Then ColW := WD[C]
  Else If Ds = DS_ADM Then ColW := WA[C]
  Else ColW := WV[C];
End;

Function ColHead(Ds, C : LongInt) : String;
Begin
  ColHead := '';
  If Ds = DS_DATES Then
    Case C Of
      0 : ColHead := 'Date';
      1 : ColHead := 'Emplacement';
      2 : ColHead := 'Description';
    End
  Else
    Case C Of
      0 : ColHead := 'Nom';
      1 : If Ds = DS_ADM Then ColHead := 'Vie' Else ColHead := 'Mandat';
      2 : ColHead := 'Pays';
      3 : ColHead := 'Description';
    End;
End;

Function Cell(Ds, I, C : LongInt) : String;
Begin
  Cell := '';
  Case Ds Of
    DS_DATES :
      Case C Of
        0 : Cell := DDat[I];
        1 : Cell := LocN[DLoc[I]];
        2 : Cell := TxHead(DTx[I], 250);
      End;
    DS_ADM :
      Case C Of
        0 : Cell := AName[I];
        1 : Cell := ADat[I];
        2 : Cell := APays[I];
        3 : Cell := TxHead(ATx[I], 250);
      End;
    DS_VR :
      Case C Of
        0 : Cell := VName[I];
        1 : Cell := VDat[I];
        2 : Cell := VPays[I];
        3 : Cell := TxHead(VTx[I], 250);
      End;
  End;
End;

{ dates affichees d'un enregistrement }
Function RecDates(Ds, I : LongInt) : String;
Begin
  Case Ds Of
    DS_DATES : RecDates := DDat[I];
    DS_ADM : RecDates := ADat[I];
  Else RecDates := VDat[I];
  End;
End;

Procedure ViewInit(Var V : TView; K, P : LongInt);
Begin
  V.Kind := K; V.Par := P;
  V.Top := 0; V.Sel := 0;
  V.SortCol := 0; V.SortDir := 1;
  V.FCent := 0; V.FReg := 0;
  V.MaskOn := False; V.MaskName := '';
  V.UnitK := 0; V.Opt := 0;
  V.FrY0 := YMIN - 10; V.FrSpan := 580;
  V.Find := '';
  If (K = VK_CHART) And (P = CH_HIST) Then V.UnitK := 0;
  If (K = VK_CHART) And (P = CH_FRISE) Then V.Sel := 1;
End;

Function ViewTitle(I : LongInt) : String;
Var S : String;
Begin
  S := '';
  Case Vw[I].Kind Of
    VK_TABLE : S := DsName(Vw[I].Par);
    VK_PAGE : S := TxStr(PgFirst[Vw[I].Par]);
    VK_CHART :
      Case Vw[I].Par Of
        CH_HIST :
          Case Vw[I].UnitK Of
            0 : S := #144'v'#130'nements par si'#138'cle';
            1 : S := #144'v'#130'nements par demi-si'#138'cle';
            2 : S := #144'v'#130'nements par quart de si'#138'cle';
          Else S := #144'v'#130'nements par d'#130'cennie';
          End;
        CH_CMP : S := 'Comparaison de r'#130'gions ou de pays';
        CH_PIE : If Vw[I].Opt = 0 Then S := 'R'#130'partition par r'#130'gion' Else S := 'R'#130'partition par pays';
        CH_FRISE : S := 'Frise chronologique';
        CH_GVR : S := 'Gantt des mandats des vice-rois';
        CH_GADM : S := 'Gantt des vies des amiraux';
        CH_CUM : S := 'Courbe cumulative';
      End;
    VK_GRID :
      Case Vw[I].Par Of
        GR_PROG : S := 'Progression dans le temps';
        GR_CROSS : S := 'Tableau crois'#130' r'#130'gion x si'#138'cle';
        GR_SUM : S := 'Statistiques g'#130'n'#130'rales';
        GR_RICH : S := 'P'#130'riodes les plus riches';
        GR_MULTI : S := 'Ann'#130'es '#133' plusieurs '#130'v'#130'nements';
        GR_MAND : S := 'Dur'#130'e des mandats par pays';
        GR_LONG : S := 'Long'#130'vit'#130' des amiraux';
        GR_CMPP : S := 'Comparaison de deux p'#130'riodes';
        GR_CMPR : S := 'Comparaison de deux r'#130'gions ou pays';
      End;
  End;
  ViewTitle := S;
End;

{ cle de tri d'un enregistrement (unique : l'indice termine la cle) }
Function SortKeyOf(Ds, I, C : LongInt) : String;
Var S : String; Y1, Y2 : LongInt;
Begin
  If ((Ds = DS_DATES) And (C = 0)) Or ((Ds <> DS_DATES) And (C = 1)) Then
  Begin
    Y1 := RecY1(Ds, I); Y2 := RecY2(Ds, I);
    If Y1 <= 0 Then Begin Y1 := 9999; Y2 := 9999; End;
    S := PadL(IStr(Y1), 4) + PadL(IStr(Y2), 4);
  End
  Else S := Copy(Fold(Cell(Ds, I, C)), 1, 34);
  SortKeyOf := S + PadL(IStr(I), 4);
End;

{ tri de Shell des lignes selon les cles (Dir : 1 croissant, -1 decroissant) }
Procedure SortRows(Dir : LongInt);
Var Gap, I, J, T : LongInt; K : String[40];
Begin
  Gap := NRows Div 2;
  While Gap > 0 Do
  Begin
    For I := Gap To NRows - 1 Do
    Begin
      K := SortKey[I]; T := Rows[I];
      J := I;
      While (J >= Gap) And (((Dir > 0) And (SortKey[J - Gap] > K)) Or ((Dir < 0) And (SortKey[J - Gap] < K))) Do
      Begin
        SortKey[J] := SortKey[J - Gap]; Rows[J] := Rows[J - Gap];
        J := J - Gap;
      End;
      SortKey[J] := K; Rows[J] := T;
    End;
    Gap := Gap Div 2;
  End;
End;

{ l'enregistrement passe-t-il les filtres de la vue ? }
Function RowPass(Var V : TView; I : LongInt) : Boolean;
Var Ds : LongInt;
Begin
  Ds := V.Par;
  RowPass := False;
  If (V.FCent > 0) And (CentOf(RecY1(Ds, I)) <> V.FCent) Then Exit;
  If V.FReg > 0 Then
  Begin
    If Ds = DS_DATES Then
    Begin
      If Not DInSer(I, V.FReg) Then Exit;
    End
    Else If RecGrp(Ds, I) <> V.FReg Then Exit;
  End;
  If V.MaskOn Then
    Case Ds Of
      DS_DATES : If Not MaskD[I] Then Exit;
      DS_ADM : If Not MaskA[I] Then Exit;
      DS_VR : If Not MaskV[I] Then Exit;
    End;
  RowPass := True;
End;

{ lignes du tableau de la vue V (filtres puis tri) }
Procedure BuildRows(Var V : TView);
Var I, Ds : LongInt;
Begin
  Ds := V.Par;
  NRows := 0; RowsDs := Ds;
  For I := 1 To DsCount(Ds) Do
    If RowPass(V, I) And (NRows < MAXROWS) Then
    Begin
      Rows[NRows] := I;
      SortKey[NRows] := SortKeyOf(Ds, I, V.SortCol);
      Inc(NRows);
    End;
  SortRows(V.SortDir);
  If V.Sel >= NRows Then V.Sel := NRows - 1;
  If V.Sel < 0 Then V.Sel := 0;
End;

{ texte des filtres actifs ('' : aucun) }
Function FilterText(Var V : TView) : String;
Var S : String;
Begin
  S := '';
  If V.FCent > 0 Then S := CentName(V.FCent);
  If V.FReg > 0 Then
  Begin
    If S <> '' Then S := S + ' ; ';
    S := S + GrpName(V.Par, V.FReg);
  End;
  If V.MaskOn Then
  Begin
    If S <> '' Then S := S + ' ; ';
    S := S + V.MaskName;
  End;
  FilterText := S;
End;

{ siecles presents dans un jeu (premier et dernier) }
Procedure DsCents(Ds : LongInt; Var C1, C2 : LongInt);
Var I, C : LongInt;
Begin
  C1 := 99; C2 := 0;
  For I := 1 To DsCount(Ds) Do
  Begin
    C := CentOf(RecY1(Ds, I));
    If C > 0 Then
    Begin
      If C < C1 Then C1 := C;
      If C > C2 Then C2 := C;
    End;
  End;
End;

Function DsGroups(Ds : LongInt) : LongInt;
Begin
  Case Ds Of
    DS_DATES : DsGroups := NREG;
    DS_ADM : DsGroups := NCTRY;
  Else DsGroups := NVG;
  End;
End;

{ nombre d'enregistrements d'un siecle ou d'un groupe }
Function CountCent(Ds, C : LongInt) : LongInt;
Var I, N : LongInt;
Begin
  N := 0;
  For I := 1 To DsCount(Ds) Do If CentOf(RecY1(Ds, I)) = C Then Inc(N);
  CountCent := N;
End;

Function CountGrp(Ds, G : LongInt) : LongInt;
Var I, N : LongInt;
Begin
  N := 0;
  For I := 1 To DsCount(Ds) Do
    If Ds = DS_DATES Then
    Begin
      If DInSer(I, G) Then Inc(N);
    End
    Else If RecGrp(Ds, I) = G Then Inc(N);
  CountGrp := N;
End;

{ ==================================================================== }
{ Unites de temps (siecle, 50 ans, 25 ans, decennie)                    }
{ ==================================================================== }

Function BinOf(Y, U : LongInt) : LongInt;
Begin
  If U = 0 Then BinOf := CentOf(Y) Else BinOf := Y Div UnitYears[U];
End;

Procedure BinYears(B, U : LongInt; Var A, Z : LongInt);
Begin
  If U = 0 Then
  Begin
    A := (B - 1) * 100 + 1; Z := B * 100;
  End
  Else
  Begin
    A := B * UnitYears[U]; Z := A + UnitYears[U] - 1;
  End;
End;

Function BinLabel(B, U : LongInt) : String;
Var A, Z : LongInt;
Begin
  If U = 0 Then BinLabel := CentShort(B)
  Else
  Begin
    BinYears(B, U, A, Z);
    BinLabel := IStr(A);
  End;
End;

Function BinLong(B, U : LongInt) : String;
Var A, Z : LongInt;
Begin
  BinYears(B, U, A, Z);
  If U = 0 Then BinLong := CentName(B) + ' (' + IStr(A) + '-' + IStr(Z) + ')'
  Else BinLong := IStr(A) + '-' + IStr(Z);
End;

{ ==================================================================== }
{ Mise en forme d'une page (lignes de LyS)                              }
{ ==================================================================== }

Var
  LyCurX, LyCurKind, LyCurBul : LongInt;
  LyFirstLine : Boolean;
  LyLinkPg, LyLinkLen, LyCurBlk : LongInt;
  LyBlk : Array[0..MAXLY - 1] Of Integer;    { bloc d'origine de la ligne }

Procedure LyEmit(S : String; Just : Boolean);
Begin
  If LyN >= MAXLY Then Exit;
  LyS[LyN] := S;
  LyKind[LyN] := LyCurKind;
  LyX[LyN] := LyCurX;
  LyBlk[LyN] := LyCurBlk;
  LyJust[LyN] := Just;
  If LyFirstLine Then LyBul[LyN] := LyCurBul Else LyBul[LyN] := 0;
  LyLink[LyN] := 0; LyLinkN[LyN] := 0;
  If LyFirstLine And (LyLinkPg > 0) Then
  Begin
    LyLink[LyN] := LyLinkPg;
    LyLinkN[LyN] := MinI(LyLinkLen, Length(S));
  End;
  LyFirstLine := False;
  Inc(LyN);
End;

Procedure LyBlank;
Begin
  If (LyN > 0) And (LyKind[LyN - 1] <> 6) And (LyN < MAXLY) Then
  Begin
    LyS[LyN] := ''; LyKind[LyN] := 6; LyX[LyN] := 0; LyJust[LyN] := False;
    LyBul[LyN] := 0; LyLink[LyN] := 0; LyLinkN[LyN] := 0; LyBlk[LyN] := LyCurBlk;
    Inc(LyN);
  End;
End;

{ bloc qui commence en I : mots repartis sur des lignes de W caracteres }
Procedure LyBlock(I, W : LongInt; Just : Boolean);
Var E, K, P : LongInt; S, Wd, Line : String;
Begin
  E := TxEnd(I);
  Line := '';
  LyFirstLine := True;
  For K := I To E - 1 Do
  Begin
    S := TxStr(K) + ' ';
    While S <> '' Do
    Begin
      P := Pos(' ', S);
      Wd := Copy(S, 1, P - 1);
      Delete(S, 1, P);
      If Wd = '' Then Continue;
      While Length(Wd) > W Do
      Begin
        If Line <> '' Then LyEmit(Line, Just);
        LyEmit(Copy(Wd, 1, W), False);
        Delete(Wd, 1, W);
        Line := '';
      End;
      If Line = '' Then Line := Wd
      Else If Length(Line) + 1 + Length(Wd) <= W Then Line := Line + ' ' + Wd
      Else
      Begin
        LyEmit(Line, Just);
        Line := Wd;
      End;
    End;
  End;
  If (Line <> '') Or LyFirstLine Then LyEmit(Line, False);
End;

{ lien de l'introduction : "Titre d'une page : ..." }
Procedure LyFindLink(I : LongInt);
Var S, T : String; K, P : LongInt;
Begin
  LyLinkPg := 0; LyLinkLen := 0;
  S := TxStr(I);
  P := Pos(' : ', S);
  If P = 0 Then Exit;
  T := Copy(S, 1, P - 1);
  For K := 0 To NBASES - 1 Do
    If (T = PgMenu[K]) And (K <> LyPage) Then
    Begin
      LyLinkPg := K + 1;
      LyLinkLen := P - 1;
    End;
End;

Procedure LayoutPage(Pg, WidthPx : LongInt);
Var I, W, E : LongInt; Tg, NextTg : Char;
Begin
  LyN := 0; LyPage := Pg; LyWidth := WidthPx;
  W := WidthPx Div 8;
  I := PgFirst[Pg];
  E := PgFirst[Pg + 1];
  While I < E Do
  Begin
    Tg := TxTag(I);
    LyCurBlk := I;
    LyCurBul := 0; LyLinkPg := 0; LyLinkLen := 0;
    Case Tg Of
      'T' :
        Begin
          LyCurKind := 1; LyCurX := 0;
          LyBlock(I, W, False);
          LyBlank;
        End;
      'S' :
        Begin
          LyBlank;
          LyCurKind := 2; LyCurX := 0;
          LyBlock(I, W, False);
        End;
      'A' :
        Begin
          LyCurKind := 3; LyCurX := 24; LyCurBul := 1;
          LyFindLink(I);
          LyBlock(I, W - 3, True);
        End;
      'B' :
        Begin
          LyCurKind := 4; LyCurX := 48; LyCurBul := 2;
          LyBlock(I, W - 6, True);
        End;
      'N' :
        Begin
          LyBlank;
          LyCurKind := 5; LyCurX := 0;
          LyBlock(I, W, False);
        End;
    Else
      Begin
        LyCurKind := 0; LyCurX := 0;
        LyBlock(I, W, True);
      End;
    End;
    I := TxEnd(I);
    If I < E Then NextTg := TxTag(I) Else NextTg := ' ';
    If ((Tg = 'A') Or (Tg = 'B')) And ((NextTg = 'A') Or (NextTg = 'B')) Then
    Else If (Tg = 'P') Or (Tg = 'A') Or (Tg = 'B') Then LyBlank;
  End;
  { pas de ligne vide finale }
  While (LyN > 0) And (LyKind[LyN - 1] = 6) Do Dec(LyN);
End;

{ lignes qui contiennent la recherche Key (pliee) }
Function LyHas(K : LongInt; Key : String) : Boolean;
Begin
  LyHas := (Key <> '') And (Pos(Key, Fold(LyS[K])) > 0);
End;

Function LyCountHits(Key : String) : LongInt;
Var K, N, P, Q : LongInt; S : String;
Begin
  N := 0;
  If Key <> '' Then
    For K := 0 To LyN - 1 Do
    Begin
      S := Fold(LyS[K]);
      Q := 0;
      Repeat
        P := Pos(Key, Copy(S, Q + 1, 255));
        If P > 0 Then
        Begin
          Inc(N);
          Q := Q + P + Length(Key) - 1;
        End;
      Until P = 0;
    End;
  LyCountHits := N;
End;

{ texte complet d'une page (pour les recherches) : ligne trouvee }
Function PageFind(Pg : LongInt; Key : String; Exact, Whole : Boolean; Var Blk : LongInt) : Boolean;
Var I, E : LongInt;
Begin
  PageFind := False;
  I := PgFirst[Pg]; E := PgFirst[Pg + 1];
  While I < E Do
  Begin
    If TxMatch(I, Key, Exact, Whole) Then
    Begin
      Blk := I;
      PageFind := True;
      Exit;
    End;
    I := TxEnd(I);
  End;
End;

{ ==================================================================== }
{ Tableaux statistiques                                                 }
{ ==================================================================== }

Procedure GReset(Title : String);
Begin
  GN := 0; GC := 0; GBarCol := -1; GBarMax := 0;
  GTitle := Title; GNote := '';
End;

Procedure GCol(H : String; W, Al : LongInt);
Begin
  If GC >= MAXGC Then Exit;
  GHead[GC] := H; GW[GC] := W; GAl[GC] := Al;
  Inc(GC);
End;

Procedure GAdd(S : String; Sty, Val : LongInt);
Begin
  If GN >= MAXGR Then Exit;
  GRow[GN] := S; GSty[GN] := Sty; GVal[GN] := Val;
  If (Sty = 0) And (Val > GBarMax) Then GBarMax := Val;
  Inc(GN);
End;

{ cellule C de la ligne R }
Function GCell(R, C : LongInt) : String;
Var S : String; K, P : LongInt;
Begin
  S := GRow[R];
  For K := 1 To C Do
  Begin
    P := Pos('|', S);
    If P = 0 Then
    Begin
      GCell := '';
      Exit;
    End;
    Delete(S, 1, P);
  End;
  P := Pos('|', S);
  If P > 0 Then S := Copy(S, 1, P - 1);
  GCell := S;
End;

{ variation par rapport a la periode precedente }
Function VarText(N, Prev : LongInt; First : Boolean) : String;
Var D : LongInt; S : String;
Begin
  If First Then
  Begin
    VarText := '-';
    Exit;
  End;
  D := N - Prev;
  If D = 0 Then S := '='
  Else If D > 0 Then S := '+' + IStr(D)
  Else S := IStr(D);
  If (Prev > 0) And (D <> 0) Then
  Begin
    If D > 0 Then S := S + ' (+' + Dec1(Pct10(D, Prev)) + ' %)'
    Else S := S + ' (-' + Dec1(Pct10(-D, Prev)) + ' %)';
  End
  Else If (Prev = 0) And (N > 0) Then S := S + ' (nouv.)';
  VarText := S;
End;

{ tableau de progression dans le temps (unite U) }
Procedure GridProg(U : LongInt);
Var B, B1, B2, N, Cum, Prev, A, Z : LongInt; First : Boolean; Lb : String;
Begin
  GReset('Progression des '#130'v'#130'nements du Dictionnaire des dates par ' + UnitName[U]);
  If U = 3 Then GTitle := 'Progression des '#130'v'#130'nements du Dictionnaire des dates par d'#130'cennie';
  { un siecle s'ecrit sans ses annees (XVIe siecle) pour laisser la place aux barres }
  If U = 0 Then GCol('Si'#138'cle', 14, 0) Else GCol('P'#130'riode', 14, 0);
  GCol('Nombre', 6, 1);
  GCol('Cumul', 5, 1);
  GCol('Part', 7, 1);
  GCol('Cumul %', 7, 1);
  GCol('Variation', 14, 1);
  GCol(#144'volution', 0, 0);
  GBarCol := 6;
  B1 := BinOf(YMIN, U); B2 := BinOf(YMAX, U);
  Cum := 0; Prev := 0; First := True;
  For B := B1 To B2 Do
  Begin
    BinYears(B, U, A, Z);
    N := CountDates(A, Z);
    Cum := Cum + N;
    If U = 0 Then Lb := CentName(B) Else Lb := BinLong(B, U);
    GAdd(Lb + '|' + IStr(N) + '|' + IStr(Cum) + '|' + Dec1(Pct10(N, ND)) + ' %|' +
         Dec1(Pct10(Cum, ND)) + ' %|' + VarText(N, Prev, First) + '|', 0, N);
    Prev := N; First := False;
  End;
  GAdd('Total|' + IStr(Cum) + '|' + IStr(Cum) + '|100,0 %|100,0 %||', 1, 0);
  GNote := 'Variation : '#130'cart avec la p'#130'riode pr'#130'c'#130'dente (ann'#130'e de d'#130'but).';
End;

{ tableau croise region x siecle (region principale) }
Procedure GridCross;
Var R, C, I, N, T, C1, C2 : LongInt; S : String; Tot : Array[0..30] Of LongInt;
Begin
  GReset('R'#130'partition des '#130'v'#130'nements par r'#130'gion et par si'#138'cle');
  C1 := CentOf(YMIN); C2 := CentOf(YMAX);
  GCol('R'#130'gion', 15, 0);
  For C := C1 To C2 Do GCol(CentShort(C), 6, 1);
  GCol('Total', 6, 1);
  GCol('Part', 7, 1);
  For C := 0 To 30 Do Tot[C] := 0;
  For R := 1 To NREG Do
  Begin
    S := RgS[R] + '|';
    T := 0;
    For C := C1 To C2 Do
    Begin
      N := 0;
      For I := 1 To ND Do If (DReg(I) = R) And (CentOf(DY1[I]) = C) Then Inc(N);
      If N = 0 Then S := S + '.|' Else S := S + IStr(N) + '|';
      T := T + N;
      Tot[C - C1] := Tot[C - C1] + N;
    End;
    GAdd(S + IStr(T) + '|' + Dec1(Pct10(T, ND)) + ' %', 0, T);
  End;
  S := 'Total|';
  T := 0;
  For C := C1 To C2 Do
  Begin
    S := S + IStr(Tot[C - C1]) + '|';
    T := T + Tot[C - C1];
  End;
  GAdd(S + IStr(T) + '|100,0 %', 1, 0);
  GNote := 'R'#130'gion principale de l''emplacement (noms abr'#130'g'#130's : voir Aide -> Utilisation).';
End;

{ longevite d'un amiral (-1 : dates approximatives) }
Function AdmAge(I : LongInt) : LongInt;
Begin
  If AApx[I] <> 0 Then AdmAge := -1 Else AdmAge := AY2[I] - AY1[I];
End;

{ duree d'un mandat (-1 : inconnu) }
Function VrDur(I : LongInt) : LongInt;
Begin
  If VY1[I] <= 0 Then VrDur := -1 Else VrDur := VY2[I] - VY1[I];
End;

Procedure GridSum;
Var I, K, N, M, Best, BestN, S1, S2, W, E : LongInt; Cnt : Array[1..NLOC] Of LongInt;
    Seen : Array[1..NCTRY] Of Boolean; Nm : String;
Begin
  GReset('Statistiques g'#130'n'#130'rales');
  GCol('Indicateur', 36, 0);
  GCol('Valeur', 0, 0);
  GAdd('Dictionnaire des dates', 2, 0);
  GAdd(#144'v'#130'nements|' + IStr(ND), 0, 0);
  GAdd('P'#130'riode couverte|' + IStr(DY1[1]) + ' '#133' ' + IStr(DY2[ND]) + ' (' + IStr(DY2[ND] - DY1[1] + 1) + ' ans)', 0, 0);
  GAdd('Emplacements distincts|' + IStr(NLOC), 0, 0);
  For K := 1 To NCTRY Do Seen[K] := False;
  For I := 1 To ND Do
  Begin
    Seen[DCt1(I)] := True;
    If DCt2(I) > 0 Then Seen[DCt2(I)] := True;
  End;
  N := 0;
  For K := 1 To NCTRY Do If Seen[K] Then Inc(N);
  GAdd('Pays ou zones touch'#130's|' + IStr(N), 0, 0);
  S1 := CentOf(YMIN); S2 := CentOf(YMAX);
  GAdd('Moyenne par si'#138'cle|' + Dec1((ND * 10 + (S2 - S1 + 1) Div 2) Div (S2 - S1 + 1)) + ' '#130'v'#130'nements', 0, 0);
  M := BinOf(YMAX, 3) - BinOf(YMIN, 3) + 1;
  GAdd('Moyenne par d'#130'cennie|' + Dec1((ND * 10 + M Div 2) Div M) + ' '#130'v'#130'nements', 0, 0);
  Best := 0; BestN := -1;
  For K := S1 To S2 Do
  Begin
    N := CountCent(DS_DATES, K);
    If N > BestN Then Begin BestN := N; Best := K; End;
  End;
  GAdd('Si'#138'cle le plus riche|' + CentName(Best) + ' (' + IStr(BestN) + ')', 0, 0);
  Best := 0; BestN := -1;
  For K := BinOf(YMIN, 3) To BinOf(YMAX, 3) Do
  Begin
    N := CountDates(K * 10, K * 10 + 9);
    If N > BestN Then Begin BestN := N; Best := K; End;
  End;
  GAdd('D'#130'cennie la plus riche|' + IStr(Best * 10) + '-' + IStr(Best * 10 + 9) + ' (' + IStr(BestN) + ')', 0, 0);
  Best := 0; BestN := -1; M := 0; K := 1;
  While K <= ND Do
  Begin
    N := 1;
    While (K + N <= ND) And (DY1[K + N] = DY1[K]) Do Inc(N);
    If N > BestN Then Begin BestN := N; Best := DY1[K]; End;
    If N > 1 Then Inc(M);
    K := K + N;
  End;
  GAdd('Ann'#130'e la plus riche|' + IStr(Best) + ' (' + IStr(BestN) + ' '#130'v'#130'nements)', 0, 0);
  GAdd('Ann'#130'es '#133' plusieurs '#130'v'#130'nements|' + IStr(M), 0, 0);
  For K := 1 To NLOC Do Cnt[K] := 0;
  For I := 1 To ND Do Inc(Cnt[DLoc[I]]);
  Best := 1;
  For K := 2 To NLOC Do If Cnt[K] > Cnt[Best] Then Best := K;
  GAdd('Emplacement le plus fr'#130'quent|' + LocN[Best] + ' (' + IStr(Cnt[Best]) + ')', 0, 0);
  Best := 1; BestN := -1;
  For K := 1 To NREG Do
  Begin
    N := 0;
    For I := 1 To ND Do If DReg(I) = K Then Inc(N);
    If N > BestN Then Begin BestN := N; Best := K; End;
  End;
  GAdd('R'#130'gion la plus repr'#130'sent'#130'e|' + RgN[Best] + ' (' + IStr(BestN) + ')', 0, 0);
  { amiraux }
  GAdd('Les meilleurs amiraux de tous les temps', 2, 0);
  GAdd('Amiraux|' + IStr(NADM), 0, 0);
  For K := 1 To NCTRY Do Seen[K] := False;
  For I := 1 To NADM Do Seen[ACt[I]] := True;
  N := 0;
  For K := 1 To NCTRY Do If Seen[K] Then Inc(N);
  GAdd('Pays repr'#130'sent'#130's|' + IStr(N), 0, 0);
  N := 0; M := 0; Best := 0;
  For I := 1 To NADM Do
    If AdmAge(I) >= 0 Then
    Begin
      Inc(N); M := M + AdmAge(I);
      If (Best = 0) Or (AdmAge(I) > AdmAge(Best)) Then Best := I;
    End;
  If N > 0 Then
  Begin
    GAdd('Long'#130'vit'#130' moyenne|' + Dec1((M * 10 + N Div 2) Div N) + ' ans (' + IStr(N) + ' amiraux dat'#130's)', 0, 0);
    GAdd('Le plus '#131'g'#130' au d'#130'c'#138's|' + AName[Best] + ' (' + IStr(AdmAge(Best)) + ' ans)', 0, 0);
  End;
  Best := 0;
  For I := 1 To NADM Do
    If (AApx[I] = 0) And ((Best = 0) Or (AY1[I] < AY1[Best])) Then Best := I;
  If Best > 0 Then GAdd('Naissance la plus ancienne|' + AName[Best] + ' (' + IStr(AY1[Best]) + ')', 0, 0);
  { vice-rois }
  GAdd('R'#130'f'#130'rence des vice-rois', 2, 0);
  N := 0;
  For I := 1 To NVR Do
  Begin
    K := 1;
    While (K < I) And (VName[K] <> VName[I]) Do Inc(K);
    If K = I Then Inc(N);
  End;
  GAdd('Mandats|' + IStr(NVR) + ' (' + IStr(N) + ' personnes)', 0, 0);
  GAdd('Pays (groupes)|' + IStr(NVG), 0, 0);
  N := 0; M := 0; Best := 0; S1 := 9999; S2 := 0;
  For I := 1 To NVR Do
    If VrDur(I) >= 0 Then
    Begin
      Inc(N); M := M + VrDur(I);
      If (Best = 0) Or (VrDur(I) > VrDur(Best)) Then Best := I;
      If VY1[I] < S1 Then S1 := VY1[I];
      If VY2[I] > S2 Then S2 := VY2[I];
    End;
  If N > 0 Then
  Begin
    GAdd('Dur'#130'e moyenne d''un mandat|' + Dec1((M * 10 + N Div 2) Div N) + ' ans (' + IStr(N) + ' mandats dat'#130's)', 0, 0);
    GAdd('Mandat le plus long|' + Copy(VName[Best], 1, 26) + ' (' + IStr(VrDur(Best)) + ' ans)', 0, 0);
    GAdd('Ann'#130'es couvertes|' + IStr(S1) + ' '#133' ' + IStr(S2), 0, 0);
  End;
  { pages }
  GAdd('Les bases', 2, 0);
  N := 0; M := 0; W := 0;
  For I := PgFirst[0] To PgFirst[NBASES] - 1 Do
  Begin
    Nm := TxStr(I);
    Case TxTag(I) Of
      'S' : Inc(N);
      'P', 'A', 'B' : Inc(M);
    End;
    If Nm <> '' Then
    Begin
      Inc(W);
      For E := 1 To Length(Nm) Do If Nm[E] = ' ' Then Inc(W);
    End;
  End;
  GAdd('Pages|' + IStr(NBASES), 0, 0);
  GAdd('Sous-titres|' + IStr(N), 0, 0);
  GAdd('Paragraphes et puces|' + IStr(M), 0, 0);
  GAdd('Mots (environ)|' + IStr(W), 0, 0);
End;

{ classement des periodes les plus riches }
Procedure GridRichPart(U, Top : LongInt);
Var B, B1, B2, K, J, N, A, Z, Rank, I : LongInt; Cnt, Idx : Array[0..80] Of LongInt; Ex : String;
Begin
  B1 := BinOf(YMIN, U); B2 := BinOf(YMAX, U);
  N := 0;
  For B := B1 To B2 Do
  Begin
    BinYears(B, U, A, Z);
    Cnt[N] := CountDates(A, Z); Idx[N] := B;
    Inc(N);
  End;
  { tri decroissant (stable : ordre chronologique a egalite) }
  For K := 1 To N - 1 Do
  Begin
    A := Cnt[K]; Z := Idx[K];
    J := K - 1;
    While (J >= 0) And (Cnt[J] < A) Do
    Begin
      Cnt[J + 1] := Cnt[J]; Idx[J + 1] := Idx[J];
      Dec(J);
    End;
    Cnt[J + 1] := A; Idx[J + 1] := Z;
  End;
  Rank := 0;
  For K := 0 To MinI(Top, N) - 1 Do
  Begin
    If (K = 0) Or (Cnt[K] <> Cnt[K - 1]) Then Rank := K + 1;
    BinYears(Idx[K], U, A, Z);
    Ex := '';
    For I := ND DownTo 1 Do If (DY1[I] >= A) And (DY1[I] <= Z) Then Ex := DDat[I] + ' ' + TxHead(DTx[I], 60);
    GAdd(IStr(Rank) + '|' + BinLong(Idx[K], U) + '|' + IStr(Cnt[K]) + '|' + Dec1(Pct10(Cnt[K], ND)) + ' %|' + Ex, 0, Cnt[K]);
  End;
End;

Procedure GridRich;
Begin
  GReset('P'#130'riodes les plus riches en '#130'v'#130'nements');
  GCol('Rang', 4, 1);
  GCol('P'#130'riode', 25, 0);
  GCol('Nombre', 6, 1);
  GCol('Part', 7, 1);
  GCol('Premier '#130'v'#130'nement', 0, 0);
  GAdd('Si'#138'cles', 2, 0);
  GridRichPart(0, 10);
  GAdd('Demi-si'#138'cles (les 6 premiers)', 2, 0);
  GridRichPart(1, 6);
  GAdd('D'#130'cennies (les 15 premi'#138'res)', 2, 0);
  GridRichPart(3, 15);
End;

Procedure GridMulti;
Var K, N, J, Y : LongInt; S : String;
Begin
  GReset('Ann'#130'es '#133' plusieurs '#130'v'#130'nements');
  GCol('Ann'#130'e', 6, 1);
  GCol('Nombre', 6, 1);
  GCol('Emplacements', 0, 0);
  K := 1;
  While K <= ND Do
  Begin
    N := 1;
    While (K + N <= ND) And (DY1[K + N] = DY1[K]) Do Inc(N);
    If N > 1 Then
    Begin
      Y := DY1[K];
      S := '';
      For J := K To K + N - 1 Do
      Begin
        If S <> '' Then S := S + ' ; ';
        S := S + LocN[DLoc[J]];
        If Length(S) > 200 Then S := Copy(S, 1, 200);
      End;
      GAdd(IStr(Y) + '|' + IStr(N) + '|' + S, 0, N);
    End;
    K := K + N;
  End;
  GNote := IStr(GN) + ' ann'#130'es ont plusieurs '#130'v'#130'nements (ann'#130'e de d'#130'but).';
End;

Procedure GridMand;
Var G, I, N, D, Sum, Mn, Mx, F, L, Tn, Td, Ts : LongInt; Ord1 : Array[1..NVG] Of LongInt;
    Cnt : Array[1..NVG] Of LongInt; K, J, T : LongInt;
Begin
  GReset('Dur'#130'e des mandats des vice-rois par pays');
  GCol('Pays', 20, 0);
  GCol('Mandats', 7, 1);
  GCol('Dat'#130's', 5, 1);
  GCol('Moyenne', 8, 1);
  GCol('Minimum', 8, 1);
  GCol('Maximum', 8, 1);
  GCol('Ann'#130'es', 9, 0);
  For G := 1 To NVG Do
  Begin
    Ord1[G] := G; Cnt[G] := 0;
    For I := 1 To NVR Do If VGrp[I] = G Then Inc(Cnt[G]);
  End;
  For K := 2 To NVG Do
  Begin
    T := Ord1[K]; J := K - 1;
    While (J >= 1) And (Cnt[Ord1[J]] < Cnt[T]) Do
    Begin
      Ord1[J + 1] := Ord1[J];
      Dec(J);
    End;
    Ord1[J + 1] := T;
  End;
  Tn := 0; Td := 0; Ts := 0;
  For K := 1 To NVG Do
  Begin
    G := Ord1[K];
    N := 0; D := 0; Sum := 0; Mn := 9999; Mx := -1; F := 9999; L := 0;
    For I := 1 To NVR Do
      If VGrp[I] = G Then
      Begin
        Inc(N);
        If VrDur(I) >= 0 Then
        Begin
          Inc(D); Sum := Sum + VrDur(I);
          If VrDur(I) < Mn Then Mn := VrDur(I);
          If VrDur(I) > Mx Then Mx := VrDur(I);
          If VY1[I] < F Then F := VY1[I];
          If VY2[I] > L Then L := VY2[I];
        End;
      End;
    Tn := Tn + N; Td := Td + D; Ts := Ts + Sum;
    If D > 0 Then
      GAdd(VgN[G] + '|' + IStr(N) + '|' + IStr(D) + '|' + Dec1((Sum * 10 + D Div 2) Div D) + ' ans|' +
           IStr(Mn) + ' ans|' + IStr(Mx) + ' ans|' + IStr(F) + '-' + IStr(L), 0, (Sum * 10) Div D)
    Else GAdd(VgN[G] + '|' + IStr(N) + '|0|-|-|-|-', 0, 0);
  End;
  If Td > 0 Then GAdd('Ensemble|' + IStr(Tn) + '|' + IStr(Td) + '|' + Dec1((Ts * 10 + Td Div 2) Div Td) + ' ans|||', 1, 0);
  GNote := 'Dur'#130'e = fin - d'#130'but (dates de la source) ; 0 : moins d''un an.';
End;

Procedure GridLong;
Var I, K, J, T, N, Sum, Rank : LongInt; Ord1 : Array[1..NADM] Of LongInt;
Begin
  GReset('Long'#130'vit'#130' des meilleurs amiraux');
  GCol('Rang', 4, 1);
  GCol('Amiral', 27, 0);
  GCol('Naissance', 9, 1);
  GCol('Mort', 5, 1);
  GCol('Age', 4, 1);
  GCol('Pays', 0, 0);
  For I := 1 To NADM Do Ord1[I] := I;
  For K := 2 To NADM Do
  Begin
    T := Ord1[K]; J := K - 1;
    While (J >= 1) And (AdmAge(Ord1[J]) < AdmAge(T)) Do
    Begin
      Ord1[J + 1] := Ord1[J];
      Dec(J);
    End;
    Ord1[J + 1] := T;
  End;
  N := 0; Sum := 0; Rank := 0;
  For K := 1 To NADM Do
  Begin
    I := Ord1[K];
    If AdmAge(I) >= 0 Then
    Begin
      If (K = 1) Or (AdmAge(I) <> AdmAge(Ord1[K - 1])) Then Rank := K;
      Inc(N); Sum := Sum + AdmAge(I);
      GAdd(IStr(Rank) + '|' + AName[I] + '|' + IStr(AY1[I]) + '|' + IStr(AY2[I]) + '|' + IStr(AdmAge(I)) + '|' + APays[I], 0, AdmAge(I));
    End
    Else GAdd('-|' + AName[I] + '|' + ADat[I] + '||n.d.|' + APays[I], 0, 0);
  End;
  If N > 0 Then GAdd('|Moyenne (' + IStr(N) + ' amiraux)|||' + Dec1((Sum * 10 + N Div 2) Div N) + '|', 1, 0);
  GNote := 'Age = ann'#130'e de mort - ann'#130'e de naissance ; n.d. : connues au si'#138'cle pr'#138's.';
End;

{ emplacement le plus frequent d'une periode }
Function TopLoc(A, B : LongInt) : String;
Var Cnt : Array[1..NLOC] Of LongInt; I, K, Best : LongInt;
Begin
  For K := 1 To NLOC Do Cnt[K] := 0;
  For I := 1 To ND Do If (DY1[I] >= A) And (DY1[I] <= B) Then Inc(Cnt[DLoc[I]]);
  Best := 1;
  For K := 2 To NLOC Do If Cnt[K] > Cnt[Best] Then Best := K;
  If Cnt[Best] = 0 Then TopLoc := '-' Else TopLoc := LocN[Best] + ' (' + IStr(Cnt[Best]) + ')';
End;

Function CountRecs(Ds, A, B : LongInt) : LongInt;
Var I, N : LongInt;
Begin
  N := 0;
  For I := 1 To DsCount(Ds) Do If RecOverlap(Ds, I, A, B) Then Inc(N);
  CountRecs := N;
End;

Function DiffText(A, B : LongInt) : String;
Begin
  If B - A > 0 Then DiffText := '+' + IStr(B - A) Else DiffText := IStr(B - A);
End;

{ comparaison de deux periodes [CpA1..CpA2] et [CpB1..CpB2] }
Procedure GridCmpP;
Var NA, NB, R, I, X, Y, LA, LB : LongInt; S : String;
Begin
  GReset('P'#130'riode A : ' + IStr(CpA1) + '-' + IStr(CpA2) + '   P'#130'riode B : ' + IStr(CpB1) + '-' + IStr(CpB2));
  GCol('Indicateur', 28, 0);
  GCol('P'#130'riode A', 14, 1);
  GCol('P'#130'riode B', 14, 1);
  GCol(#144'cart (B-A)', 0, 1);
  LA := CpA2 - CpA1 + 1; LB := CpB2 - CpB1 + 1;
  NA := CountDates(CpA1, CpA2); NB := CountDates(CpB1, CpB2);
  GAdd('Ann'#130'es|' + IStr(CpA1) + '-' + IStr(CpA2) + '|' + IStr(CpB1) + '-' + IStr(CpB2) + '|', 0, 0);
  GAdd('Dur'#130'e (ans)|' + IStr(LA) + '|' + IStr(LB) + '|' + DiffText(LA, LB), 0, 0);
  GAdd(#144'v'#130'nements|' + IStr(NA) + '|' + IStr(NB) + '|' + DiffText(NA, NB), 1, 0);
  GAdd('Par d'#130'cennie|' + Dec1((NA * 100 + LA Div 2) Div LA) + '|' + Dec1((NB * 100 + LB Div 2) Div LB) + '|', 0, 0);
  GAdd('Part du dictionnaire|' + Dec1(Pct10(NA, ND)) + ' %|' + Dec1(Pct10(NB, ND)) + ' %|', 0, 0);
  GAdd(#144'v'#130'nements par r'#130'gion', 2, 0);
  For R := 1 To NREG Do
  Begin
    X := 0; Y := 0;
    For I := 1 To ND Do
      If DReg(I) = R Then
      Begin
        If (DY1[I] >= CpA1) And (DY1[I] <= CpA2) Then Inc(X);
        If (DY1[I] >= CpB1) And (DY1[I] <= CpB2) Then Inc(Y);
      End;
    GAdd(RgN[R] + '|' + IStr(X) + '|' + IStr(Y) + '|' + DiffText(X, Y), 0, 0);
  End;
  GAdd('Annexes', 2, 0);
  X := CountRecs(DS_VR, CpA1, CpA2); Y := CountRecs(DS_VR, CpB1, CpB2);
  GAdd('Vice-rois en fonction|' + IStr(X) + '|' + IStr(Y) + '|' + DiffText(X, Y), 0, 0);
  X := CountRecs(DS_ADM, CpA1, CpA2); Y := CountRecs(DS_ADM, CpB1, CpB2);
  GAdd('Amiraux vivants|' + IStr(X) + '|' + IStr(Y) + '|' + DiffText(X, Y), 0, 0);
  GAdd('Rep'#138'res', 2, 0);
  S := 'Emplacement le plus fr'#130'quent';
  GAdd(S + ' (A)|' + TopLoc(CpA1, CpA2) + '||', 0, 0);
  GAdd(S + ' (B)||' + TopLoc(CpB1, CpB2) + '|', 0, 0);
End;

{ comparaison de deux regions ou pays par siecle }
Procedure GridCmpR;
Var C, C1, C2, I, X, Y, TX1, TY1 : LongInt;
Begin
  GReset('A : ' + SerName(CrA) + '   B : ' + SerName(CrB));
  GCol('Si'#138'cle', 24, 0);
  GCol('A', 6, 1);
  GCol('B', 6, 1);
  GCol(#144'cart', 6, 1);
  GCol('Part A', 8, 1);
  GCol('Part B', 0, 1);
  C1 := CentOf(YMIN); C2 := CentOf(YMAX);
  TX1 := 0; TY1 := 0;
  For I := 1 To ND Do
  Begin
    If DInSer(I, CrA) Then Inc(TX1);
    If DInSer(I, CrB) Then Inc(TY1);
  End;
  For C := C1 To C2 Do
  Begin
    X := 0; Y := 0;
    For I := 1 To ND Do
      If CentOf(DY1[I]) = C Then
      Begin
        If DInSer(I, CrA) Then Inc(X);
        If DInSer(I, CrB) Then Inc(Y);
      End;
    GAdd(CentName(C) + '|' + IStr(X) + '|' + IStr(Y) + '|' + DiffText(X, Y) + '|' +
         Dec1(Pct10(X, TX1)) + ' %|' + Dec1(Pct10(Y, TY1)) + ' %', 0, 0);
  End;
  GAdd('Total|' + IStr(TX1) + '|' + IStr(TY1) + '|' + DiffText(TX1, TY1) + '|100,0 %|100,0 %', 1, 0);
  GNote := 'Un '#130'v'#130'nement de deux pays compte pour chacun ; part : du total de la s'#130'rie.';
End;

Procedure GridBuild(Id, U : LongInt);
Begin
  Case Id Of
    GR_PROG : GridProg(U);
    GR_CROSS : GridCross;
    GR_SUM : GridSum;
    GR_RICH : GridRich;
    GR_MULTI : GridMulti;
    GR_MAND : GridMand;
    GR_LONG : GridLong;
    GR_CMPP : GridCmpP;
    GR_CMPR : GridCmpR;
  End;
End;

{ ==================================================================== }
{ Recherches (resultats dans Rs*)                                       }
{ ==================================================================== }

Procedure RsClear(Title : String);
Begin
  RsN := 0; RsNH := 0; RsCount := 0; RsTitle := Title;
End;

Procedure RsAdd(K, I, A : LongInt);
Begin
  If RsN >= MAXRES Then Exit;
  RsKind[RsN] := K; RsIdx[RsN] := I; RsAux[RsN] := A;
  If (K >= 1) And (K <= 4) Then Inc(RsCount);
  Inc(RsN);
End;

Procedure RsSection(S : String);
Begin
  If RsNH > 15 Then Exit;
  RsHead[RsNH] := S;
  RsAdd(0, RsNH, 0);
  Inc(RsNH);
End;

{ derniere section : nombre de lignes depuis la section (texte mis a jour) }
Procedure RsCloseSection(Start : LongInt);
Begin
  If (RsN > 0) And (RsN = Start) Then RsAdd(5, 0, 0);
End;

{ Fields : 1 date, 2 emplacement, 4 description, 8 noms et pays ;
  Src : 1 dates, 2 amiraux, 4 vice-rois, 8 pages }
Function DateMatch(I : LongInt; Key : String; Exact, Whole : Boolean; Fields : LongInt) : Boolean;
Begin
  DateMatch := (((Fields And 1) <> 0) And Match(DDat[I], Key, Exact, Whole)) Or
               (((Fields And 2) <> 0) And (Match(LocN[DLoc[I]], Key, Exact, Whole) Or
                 Match(CtN[DCt1(I)], Key, Exact, Whole))) Or
               (((Fields And 4) <> 0) And TxMatch(DTx[I], Key, Exact, Whole));
End;

Function AdmMatch(I : LongInt; Key : String; Exact, Whole : Boolean; Fields : LongInt) : Boolean;
Begin
  AdmMatch := (((Fields And 1) <> 0) And Match(ADat[I], Key, Exact, Whole)) Or
              (((Fields And 10) <> 0) And (Match(AName[I], Key, Exact, Whole) Or Match(APays[I], Key, Exact, Whole))) Or
              (((Fields And 4) <> 0) And TxMatch(ATx[I], Key, Exact, Whole));
End;

Function VrMatch(I : LongInt; Key : String; Exact, Whole : Boolean; Fields : LongInt) : Boolean;
Begin
  VrMatch := (((Fields And 1) <> 0) And Match(VDat[I], Key, Exact, Whole)) Or
             (((Fields And 10) <> 0) And (Match(VName[I], Key, Exact, Whole) Or Match(VPays[I], Key, Exact, Whole))) Or
             (((Fields And 4) <> 0) And TxMatch(VTx[I], Key, Exact, Whole));
End;

Function KeyPrep(Key : String; Exact : Boolean) : String;
Begin
  Key := TrimS(Key);
  If Exact Then KeyPrep := Key Else KeyPrep := Fold(Key);
End;

Procedure SearchKeyword(Key : String; Exact, Whole : Boolean; Fields, Src : LongInt);
Var I, S0, Pg : LongInt; K : String;
Begin
  K := KeyPrep(Key, Exact);
  RsClear('Mot-cl'#130' : ' + Key);
  If K = '' Then Exit;
  If (Src And 1) <> 0 Then
  Begin
    RsSection('Dictionnaire des dates');
    S0 := RsN;
    For I := 1 To ND Do If DateMatch(I, K, Exact, Whole, Fields) Then RsAdd(1, I, 0);
    RsCloseSection(S0);
  End;
  If (Src And 2) <> 0 Then
  Begin
    RsSection('Les meilleurs amiraux de tous les temps');
    S0 := RsN;
    For I := 1 To NADM Do If AdmMatch(I, K, Exact, Whole, Fields) Then RsAdd(2, I, 0);
    RsCloseSection(S0);
  End;
  If (Src And 4) <> 0 Then
  Begin
    RsSection('R'#130'f'#130'rence des vice-rois');
    S0 := RsN;
    For I := 1 To NVR Do If VrMatch(I, K, Exact, Whole, Fields) Then RsAdd(3, I, 0);
    RsCloseSection(S0);
  End;
  If (Src And 8) <> 0 Then
  Begin
    RsSection('Les bases (pages)');
    S0 := RsN;
    For Pg := 0 To NBASES - 1 Do
    Begin
      I := PgFirst[Pg];
      While I < PgFirst[Pg + 1] Do
      Begin
        If TxMatch(I, K, Exact, Whole) Then RsAdd(4, Pg, I);
        I := TxEnd(I);
      End;
    End;
    RsCloseSection(S0);
  End;
End;

{ periode A..B : evenements (annee de debut), mandats et vies qui la
  chevauchent }
Procedure SearchPeriod(A, B, Src : LongInt; Title : String);
Var I, S0 : LongInt;
Begin
  RsClear(Title);
  If (Src And 1) <> 0 Then
  Begin
    RsSection('Dictionnaire des dates (' + IStr(A) + '-' + IStr(B) + ')');
    S0 := RsN;
    For I := 1 To ND Do If (DY1[I] >= A) And (DY1[I] <= B) Then RsAdd(1, I, 0);
    RsCloseSection(S0);
  End;
  If (Src And 4) <> 0 Then
  Begin
    RsSection('Vice-rois en fonction');
    S0 := RsN;
    For I := 1 To NVR Do If RecOverlap(DS_VR, I, A, B) Then RsAdd(3, I, 0);
    RsCloseSection(S0);
  End;
  If (Src And 2) <> 0 Then
  Begin
    RsSection('Amiraux vivants');
    S0 := RsN;
    For I := 1 To NADM Do If RecOverlap(DS_ADM, I, A, B) Then RsAdd(2, I, 0);
    RsCloseSection(S0);
  End;
End;

{ lieu : texte de l'emplacement, region (0 toutes), pays (0 tous) }
Function PlaceOk(I : LongInt; K : String; Reg, Ct : LongInt) : Boolean;
Begin
  PlaceOk := False;
  If (K <> '') And Not (Match(LocN[DLoc[I]], K, False, False) Or Match(CtN[DCt1(I)], K, False, False) Or
     ((DCt2(I) > 0) And Match(CtN[DCt2(I)], K, False, False))) Then Exit;
  If (Reg > 0) And Not DInSer(I, Reg) Then Exit;
  If (Ct > 0) And Not DInSer(I, 100 + Ct) Then Exit;
  PlaceOk := True;
End;

Procedure SearchPlace(Txt : String; Reg, Ct : LongInt);
Var I, S0 : LongInt; K, T : String;
Begin
  K := Fold(TrimS(Txt));
  T := 'Lieu';
  If K <> '' Then T := T + ' : ' + TrimS(Txt);
  If Reg > 0 Then T := T + ' ; ' + RgN[Reg];
  If Ct > 0 Then T := T + ' ; ' + CtN[Ct];
  RsClear(T);
  RsSection('Dictionnaire des dates');
  S0 := RsN;
  For I := 1 To ND Do If PlaceOk(I, K, Reg, Ct) Then RsAdd(1, I, 0);
  RsCloseSection(S0);
  If (Ct > 0) Or (K <> '') Then
  Begin
    RsSection('Amiraux de ce pays');
    S0 := RsN;
    For I := 1 To NADM Do
      If ((Ct > 0) And (ACt[I] = Ct)) Or ((Ct = 0) And Match(APays[I], K, False, False)) Then RsAdd(2, I, 0);
    RsCloseSection(S0);
  End;
End;

{ recherche avancee : tous les criteres donnes doivent etre remplis }
Procedure SearchAdvanced(Key : String; Exact, Whole : Boolean; A, B : LongInt; Place : String; Reg, Ct, Src : LongInt);
Var I, S0 : LongInt; K, P : String;
Begin
  K := KeyPrep(Key, Exact);
  P := Fold(TrimS(Place));
  RsClear('Recherche avanc'#130'e');
  If (Src And 1) <> 0 Then
  Begin
    RsSection('Dictionnaire des dates');
    S0 := RsN;
    For I := 1 To ND Do
      If ((K = '') Or DateMatch(I, K, Exact, Whole, 7)) And (DY1[I] >= A) And (DY1[I] <= B) And
         (((P = '') And (Reg = 0) And (Ct = 0)) Or PlaceOk(I, P, Reg, Ct)) Then RsAdd(1, I, 0);
    RsCloseSection(S0);
  End;
  If (Src And 2) <> 0 Then
  Begin
    RsSection('Les meilleurs amiraux de tous les temps');
    S0 := RsN;
    For I := 1 To NADM Do
      If ((K = '') Or AdmMatch(I, K, Exact, Whole, 15)) And RecOverlap(DS_ADM, I, A, B) And
         ((Ct = 0) Or (ACt[I] = Ct)) And ((Reg = 0) Or (CtR[ACt[I]] = Reg)) And
         ((P = '') Or Match(APays[I], P, False, False)) Then RsAdd(2, I, 0);
    RsCloseSection(S0);
  End;
  If (Src And 4) <> 0 Then
  Begin
    RsSection('R'#130'f'#130'rence des vice-rois');
    S0 := RsN;
    For I := 1 To NVR Do
      If ((K = '') Or VrMatch(I, K, Exact, Whole, 15)) And RecOverlap(DS_VR, I, A, B) And
         (Ct = 0) And (Reg = 0) And ((P = '') Or Match(VPays[I], P, False, False)) Then RsAdd(3, I, 0);
    RsCloseSection(S0);
  End;
End;

{ que s'est-il passe en Y (D : ecart pour les annees proches) }
Procedure SearchYear(Y, D : LongInt);
Var I, S0, N : LongInt;
Begin
  RsClear('Que s''est-il pass'#130' en ' + IStr(Y) + ' ?');
  N := 0;
  For I := 1 To ND Do If (DY1[I] <= Y) And (DY2[I] >= Y) Then Inc(N);
  RsSection(#144'v'#130'nements de l''ann'#130'e ' + IStr(Y) + ' (' + IStr(N) + ')');
  S0 := RsN;
  For I := 1 To ND Do If (DY1[I] <= Y) And (DY2[I] >= Y) Then RsAdd(1, I, 0);
  RsCloseSection(S0);
  If D > 0 Then
  Begin
    N := 0;
    For I := 1 To ND Do
      If (DY1[I] >= Y - D) And (DY1[I] <= Y + D) And Not ((DY1[I] <= Y) And (DY2[I] >= Y)) Then Inc(N);
    RsSection('Ann'#130'es proches (' + IStr(Y - D) + ' '#133' ' + IStr(Y + D) + ', ' + IStr(N) + ')');
    S0 := RsN;
    For I := 1 To ND Do
      If (DY1[I] >= Y - D) And (DY1[I] <= Y + D) And Not ((DY1[I] <= Y) And (DY2[I] >= Y)) Then RsAdd(1, I, 0);
    RsCloseSection(S0);
  End;
  N := CountRecs(DS_VR, Y, Y);
  RsSection('Vice-rois en fonction en ' + IStr(Y) + ' (' + IStr(N) + ')');
  S0 := RsN;
  For I := 1 To NVR Do If RecOverlap(DS_VR, I, Y, Y) Then RsAdd(3, I, 0);
  RsCloseSection(S0);
  N := CountRecs(DS_ADM, Y, Y);
  RsSection('Amiraux vivants en ' + IStr(Y) + ' (' + IStr(N) + ')');
  S0 := RsN;
  For I := 1 To NADM Do If RecOverlap(DS_ADM, I, Y, Y) Then RsAdd(2, I, 0);
  RsCloseSection(S0);
End;

{ personnage : nom (sans accents ni casse) dans les annexes ; Desc :
  aussi dans les descriptions du dictionnaire }
Procedure SearchPerson(Name : String; InAdm, InVr, InDesc : Boolean);
Var I, S0 : LongInt; K : String;
Begin
  K := Fold(TrimS(Name));
  RsClear('Personnage : ' + TrimS(Name));
  If K = '' Then Exit;
  If InAdm Then
  Begin
    RsSection('Amiraux');
    S0 := RsN;
    For I := 1 To NADM Do If Match(AName[I], K, False, False) Then RsAdd(2, I, 0);
    RsCloseSection(S0);
  End;
  If InVr Then
  Begin
    RsSection('Vice-rois');
    S0 := RsN;
    For I := 1 To NVR Do If Match(VName[I], K, False, False) Then RsAdd(3, I, 0);
    RsCloseSection(S0);
  End;
  If InDesc Then
  Begin
    RsSection('Cit'#130' dans le Dictionnaire des dates');
    S0 := RsN;
    For I := 1 To ND Do If TxMatch(DTx[I], K, False, False) Then RsAdd(1, I, 0);
    RsCloseSection(S0);
  End;
End;

{ cellules d'un resultat (colonnes Date, Lieu ou pays, Texte) }
Function RsCell(R, C : LongInt) : String;
Var I : LongInt;
Begin
  RsCell := '';
  I := RsIdx[R];
  Case RsKind[R] Of
    0 : If C = 0 Then RsCell := RsHead[I];
    1 : Case C Of
          0 : RsCell := DDat[I];
          1 : RsCell := LocN[DLoc[I]];
          2 : RsCell := TxHead(DTx[I], 250);
        End;
    2 : Case C Of
          0 : RsCell := ADat[I];
          1 : RsCell := APays[I];
          2 : RsCell := AName[I] + ' - ' + TxHead(ATx[I], 180);
        End;
    3 : Case C Of
          0 : RsCell := VDat[I];
          1 : RsCell := VPays[I];
          2 : RsCell := VName[I] + ' - ' + TxHead(VTx[I], 160);
        End;
    4 : Case C Of
          0 : RsCell := 'Page ' + IStr(I + 1);
          1 : RsCell := PgMenu[I];
          2 : RsCell := TxHead(RsAux[R], 250);
        End;
    5 : If C = 0 Then RsCell := '(aucun r'#130'sultat)';
  End;
End;

{ ==================================================================== }
{ Rendu de la fenetre principale                                        }
{ ==================================================================== }

Var
  WrS : Array[0..15] Of String[100];   { lignes d'un texte replie }
  WrN : LongInt;

{ bloc de texte I replie a W caracteres, au plus MaxL lignes ('...' si
  le texte continue) }
Procedure WrapBlock(I, W, MaxL : LongInt);
Var E, K, P : LongInt; S, Wd, Line : String; Over : Boolean;
Begin
  WrN := 0; Over := False;
  E := TxEnd(I);
  Line := '';
  For K := I To E - 1 Do
  Begin
    S := TxStr(K) + ' ';
    While S <> '' Do
    Begin
      P := Pos(' ', S);
      Wd := Copy(S, 1, P - 1);
      Delete(S, 1, P);
      If Wd = '' Then Continue;
      If Line = '' Then Line := Wd
      Else If Length(Line) + 1 + Length(Wd) <= W Then Line := Line + ' ' + Wd
      Else
      Begin
        If WrN < MaxL Then
        Begin
          WrS[WrN] := Line;
          Inc(WrN);
        End
        Else Over := True;
        Line := Wd;
      End;
    End;
  End;
  If Line <> '' Then
  Begin
    If WrN < MaxL Then
    Begin
      WrS[WrN] := Line;
      Inc(WrN);
    End
    Else Over := True;
  End;
  If Over And (WrN > 0) Then
  Begin
    Line := WrS[WrN - 1];
    If Length(Line) > W - 4 Then Line := Copy(Line, 1, W - 4);
    WrS[WrN - 1] := Line + ' ...';
  End;
End;

Function CurDs : LongInt;
Begin
  If Vw[CurV].Kind = VK_TABLE Then CurDs := Vw[CurV].Par Else CurDs := 0;
End;

{ lignes visibles des vues }
Function TblVis : LongInt;
Begin
  TblVis := (VBOT - PREVH - VTOP - HEADH - 2) Div ROWH;
End;

Function PageVis : LongInt;
Begin
  PageVis := (VBOT - VTOP - 8) Div 16;
End;

Function GridVis : LongInt;
Begin
  GridVis := (VBOT - VTOP - 24 - HEADH - 22) Div ROWH;
End;

{ --- barre d'outils --- }

Function UnitShort(K : LongInt) : String;
Begin
  Case K Of
    0 : UnitShort := 'Si'#138'cle';
    1 : UnitShort := '50 ans';
    2 : UnitShort := '25 ans';
  Else UnitShort := 'D'#130'cennie';
  End;
End;

Function UnitW(K : LongInt) : LongInt;
Begin
  UnitW := Length(UnitShort(K)) * 8 + 24;
End;

Procedure TbAdd(W, Cmd, Kind : LongInt; Lab : String; On : Boolean);
Var X : LongInt;
Begin
  If TbN > 15 Then Exit;
  If TbN = 0 Then X := 4 Else X := TbX2[TbN - 1] + 5;
  TbX1[TbN] := X; TbX2[TbN] := X + W - 1;
  TbCmd[TbN] := Cmd; TbKind[TbN] := Kind; TbLab[TbN] := Lab; TbOn[TbN] := On;
  Inc(TbN);
End;

Procedure TbBuild;
Var V : TView; S : String; K : LongInt;
Begin
  TbN := 0;
  V := Vw[CurV];
  Case V.Kind Of
    VK_TABLE :
      Begin
        { un siecle choisi s'ecrit seul (XVIIIe siecle) pour tenir dans le bouton }
        If V.FCent = 0 Then S := 'Si'#138'cle : Tous' Else S := CentName(V.FCent);
        TbAdd(144, CM_DDCENT, 1, S, False);
        If V.FReg = 0 Then
        Begin
          If V.Par = DS_DATES Then S := 'Toutes' Else S := 'Tous';
        End
        Else If V.Par = DS_DATES Then S := RgS[V.FReg]
        Else S := GrpName(V.Par, V.FReg);
        If V.Par = DS_DATES Then S := 'R'#130'gion : ' + S Else S := 'Pays : ' + S;
        TbAdd(216, CM_DDREG, 1, S, False);
        TbAdd(80, CM_CLRFLT, 0, 'Effacer', False);
        TbAdd(80, CM_DETAILS, 0, 'D'#130'tails', False);
        TbAdd(84, CM_SKEY, 0, 'Chercher', False);
      End;
    VK_PAGE :
      Begin
        TbAdd(104, CM_PGPREV, 0, #17' Pr'#130'c'#130'dente', False);
        TbAdd(96, CM_PGNEXT, 0, 'Suivante '#16, False);
        TbAdd(96, CM_PGTOC, 1, 'Sommaire', False);
        TbAdd(112, CM_FIND, 0, 'Rechercher...', False);
      End;
    VK_CHART :
      Case V.Par Of
        CH_HIST :
          Begin
            For K := 0 To 3 Do TbAdd(UnitW(K), CM_UNIT + K, 3, UnitShort(K), V.UnitK = K);
            TbAdd(160, CM_STACK, 3, 'Empiler par r'#130'gion', V.Opt <> 0);
          End;
        CH_CMP :
          Begin
            TbAdd(88, CM_CMPSER, 0, 'S'#130'ries...', False);
            For K := 0 To 1 Do TbAdd(UnitW(K), CM_UNIT + K, 3, UnitShort(K), V.UnitK = K);
          End;
        CH_PIE :
          Begin
            TbAdd(80, CM_PIEMODE, 3, 'R'#130'gions', V.Opt = 0);
            TbAdd(80, CM_PIEMODE + 100, 3, 'Pays', V.Opt = 1);
          End;
        CH_FRISE :
          Begin
            TbAdd(72, CM_ZOOMIN, 0, 'Zoom +', V.FrSpan > 10);
            TbAdd(72, CM_ZOOMOUT, 0, 'Zoom -', False);
            TbAdd(40, CM_FRLEFT, 0, #17#17, False);
            TbAdd(40, CM_FRRIGHT, 0, #16#16, False);
            TbAdd(56, CM_FRALL, 0, 'Tout', False);
            TbAdd(80, CM_FRPLAY, 3, 'D'#130'filer', FrPlay);
          End;
        CH_GVR, CH_GADM :
          Begin
            If V.Par = CH_GVR Then S := 'Par d'#130'but' Else S := 'Par naissance';
            TbAdd(Length(S) * 8 + 24, CM_GSORT, 3, S, V.Opt = 0);
            TbAdd(88, CM_GSORT + 1, 3, 'Par pays', V.Opt = 1);
            TbAdd(88, CM_GSORT + 2, 3, 'Par nom', V.Opt = 2);
          End;
        CH_CUM :
          Begin
            TbAdd(88, CM_CUMREG, 3, 'Ensemble', V.Opt = 0);
            TbAdd(104, CM_CUMREG + 100, 3, 'Par r'#130'gion', V.Opt = 1);
          End;
      End;
    VK_GRID :
      Begin
        If V.Par = GR_PROG Then
          For K := 0 To 3 Do TbAdd(UnitW(K), CM_UNIT + K, 3, UnitShort(K), V.UnitK = K);
        If V.Par = GR_CMPR Then TbAdd(96, CM_CMPCHART, 0, 'Graphique', False);
        TbAdd(96, CM_COPYALL, 0, 'Copier tout', False);
        TbAdd(96, CM_EXPTXT, 0, 'Exporter...', False);
      End;
  End;
End;

Procedure DrawToolbar;
Var K : LongInt;
Begin
  Fill(0, 0, CW, BARH, cGris);
  HLine(0, CW - 1, BARH - 2, cGrisF);
  HLine(0, CW - 1, BARH - 1, cNoir);
  For K := 0 To TbN - 1 Do
  Begin
    If TbKind[K] = 1 Then
    Begin
      Button(TbX1[K], 3, TbX2[K], BARH - 5, '', False, True);
      TextC(TbX1[K] + 6, 4, TbX2[K] - TbX1[K] - 24, TbLab[K], cNoir);
      VLine(TbX2[K] - 16, 5, BARH - 7, cGrisF);
      VLine(TbX2[K] - 15, 5, BARH - 7, cBlanc);
      ArrowDown(TbX2[K] - 11, 11, cNoir);
    End
    Else Button(TbX1[K], 3, TbX2[K], BARH - 5, TbLab[K], TbOn[K], True);
  End;
End;

Function TbHit(X, Y : LongInt) : LongInt;
Var K : LongInt;
Begin
  TbHit := -1;
  If (Y < 3) Or (Y > BARH - 5) Then Exit;
  For K := 0 To TbN - 1 Do
    If (X >= TbX1[K]) And (X <= TbX2[K]) Then TbHit := K;
End;

{ --- barre d'etat --- }

Procedure StatusTexts(Var S1, S2 : String);
Var V : TView; N, A, Z : LongInt;
Begin
  V := Vw[CurV];
  S1 := StatMsg; S2 := '';
  Case V.Kind Of
    VK_TABLE :
      Begin
        S2 := IStr(NRows) + ' affich'#130'es / ' + IStr(DsCount(V.Par));
        If S1 = '' Then
        Begin
          If FilterText(V) = '' Then S1 := 'Aucun filtre ; tri : ' + ColHead(V.Par, V.SortCol)
          Else S1 := 'Filtre : ' + FilterText(V);
          If FilterText(V) = '' Then
          Begin
            If V.SortDir > 0 Then S1 := S1 + ' (croissant)' Else S1 := S1 + ' (d'#130'croissant)';
          End;
        End;
      End;
    VK_PAGE :
      Begin
        If V.Par < NBASES Then S2 := 'Page ' + IStr(V.Par + 1) + ' / ' + IStr(NBASES)
        Else S2 := 'Aide';
        N := PageVis;
        A := V.Top + 1; Z := MinI(V.Top + N, LyN);
        If S1 = '' Then
        Begin
          S1 := 'Lignes ' + IStr(A) + '-' + IStr(Z) + ' / ' + IStr(LyN);
          If V.Find <> '' Then S1 := S1 + ' ; "' + V.Find + '" : ' + IStr(LyHits) + ' fois';
        End;
      End;
    VK_GRID :
      Begin
        S2 := IStr(GN) + ' lignes';
        If S1 = '' Then S1 := GTitle;
      End;
    VK_CHART :
      Begin
        If S1 = '' Then S1 := ViewTitle(CurV);
        S2 := IStr(ND) + ' '#130'v'#130'nements';
        If V.Par = CH_GVR Then S2 := IStr(NVR) + ' mandats';
        If V.Par = CH_GADM Then S2 := IStr(NADM) + ' amiraux';
      End;
  End;
End;

Procedure DrawStatus;
Var S1, S2 : String;
Begin
  StatusTexts(S1, S2);
  Fill(0, VBOT, CW, CH, cGris);
  HLine(0, CW - 1, VBOT, cBlanc);
  Fill(3, VBOT + 3, 452, CH - 2, cGris);
  Bevel(2, VBOT + 3, 452, CH - 3, cGrisF, cBlanc);
  TextC(8, VBOT + 4, 440, S1, cNoir);
  Bevel(456, VBOT + 3, CW - 3, CH - 3, cGrisF, cBlanc);
  TextC(462, VBOT + 4, CW - 470, S2, cNoir);
End;

{ --- tableau (dates, amiraux, vice-rois) --- }

Function ColX(Ds, C : LongInt) : LongInt;
Var K, X : LongInt;
Begin
  X := 1;
  For K := 0 To C - 1 Do X := X + ColW(Ds, K);
  ColX := X;
End;

Procedure DrawTable;
Var V : TView; Ds, C, K, R, X, Y, W, Fg, Bg, NV, TB, I, Ln : LongInt; S : String;
Begin
  V := Vw[CurV];
  Ds := V.Par;
  NV := TblVis;
  TB := VBOT - PREVH;
  Fill(0, VTOP, CW, TB, cBlanc);
  { en-tetes }
  For C := 0 To NCols(Ds) - 1 Do
  Begin
    X := ColX(Ds, C); W := ColW(Ds, C);
    Fill(X, VTOP + 1, X + W, VTOP + HEADH, cGris);
    Bevel(X, VTOP + 1, X + W - 1, VTOP + HEADH - 1, cBlanc, cGrisF);
    S := ColHead(Ds, C);
    TextC(X + 5, VTOP + 3, W - 24, S, cNoir);
    Text(X + 6, VTOP + 3, Clip(S, W - 24), cNoir);
    If C = V.SortCol Then
    Begin
      If V.SortDir > 0 Then ArrowUp(X + W - 14, VTOP + 8, cBleu) Else ArrowDown(X + W - 14, VTOP + 8, cBleu);
    End;
  End;
  { lignes }
  For R := 0 To NV - 1 Do
  Begin
    K := V.Top + R;
    If K >= NRows Then Break;
    I := Rows[K];
    Y := VTOP + HEADH + 1 + R * ROWH;
    If K = V.Sel Then
    Begin
      Fg := cBlanc; Bg := cBleu;
      Fill(1, Y, CW - SBW - 1, Y + ROWH, Bg);
    End
    Else Fg := cNoir;
    For C := 0 To NCols(Ds) - 1 Do
    Begin
      X := ColX(Ds, C); W := ColW(Ds, C);
      TextC(X + 4, Y, W - 8, Cell(Ds, I, C), Fg);
    End;
  End;
  { traits des colonnes }
  For C := 1 To NCols(Ds) - 1 Do
    VLine(ColX(Ds, C) - 1, VTOP + HEADH, TB - 1, cGris);
  If NRows = 0 Then TextM(0, VTOP + HEADH + 40, CW - SBW, 'Aucune entr'#130'e ne correspond aux filtres.', cGrisF);
  Frame(0, VTOP, CW - 1, TB - 1, cGrisF);
  SbDraw(CW - SBW - 1, VTOP + 1, TB - 1, V.Top, MaxI(0, NRows - NV), NV);
  { apercu de la ligne choisie }
  Fill(0, TB, CW, VBOT, cGris);
  HLine(0, CW - 1, TB, cBlanc);
  Fill(5, TB + 3, CW - 5, VBOT - 2, cBlanc);
  Bevel(4, TB + 2, CW - 5, VBOT - 2, cGrisF, cBlanc);
  If (NRows > 0) And (V.Sel >= 0) And (V.Sel < NRows) Then
  Begin
    I := Rows[V.Sel];
    Case Ds Of
      DS_DATES :
        Begin
          S := DDat[I] + ' - ' + LocN[DLoc[I]] + ' - ' + RgN[DReg(I)] + ' - ' + CentName(CentOf(DY1[I]));
          { nom abrege de la region si la ligne est trop longue }
          If Length(S) > (CW - 20) Div 8 Then
            S := DDat[I] + ' - ' + LocN[DLoc[I]] + ' - ' + RgS[DReg(I)] + ' - ' + CentName(CentOf(DY1[I]));
        End;
      DS_ADM : S := AName[I] + ' (' + ADat[I] + ') - ' + APays[I];
    Else
      Begin
        S := VName[I] + ' - ' + VPays[I];
        If Length(S) > 60 Then S := Copy(S, 1, 60);
        If VY1[I] > 0 Then S := S + ' - mandat ' + VDat[I];
      End;
    End;
    TextB(10, TB + 4, Clip(S, CW - 24), cBleu);
    WrapBlock(RecTx(Ds, I), (CW - 24) Div 8, 4);
    For Ln := 0 To WrN - 1 Do Text(10, TB + 20 + Ln * 16, WrS[Ln], cNoir);
  End;
End;

{ ligne du tableau sous Y (-1 aucune) }
Function TblRowAt(Y : LongInt) : LongInt;
Var R : LongInt;
Begin
  TblRowAt := -1;
  If (Y < VTOP + HEADH + 1) Or (Y >= VTOP + HEADH + 1 + TblVis * ROWH) Then Exit;
  R := Vw[CurV].Top + (Y - VTOP - HEADH - 1) Div ROWH;
  If R < NRows Then TblRowAt := R;
End;

{ --- lecture d'une page --- }

Procedure DrawPageLine(K, Y : LongInt; Key : String);
Var S, F : String; X0, Avail, Extra, Gaps, G, X, J, P, Q, C : LongInt;
    Xs : Array[0..100] Of Integer; Hit : Array[0..100] Of Boolean;
Begin
  S := LyS[K];
  X0 := 16 + LyX[K];
  { puces }
  If LyBul[K] = 1 Then Fill(X0 - 14, Y + 6, X0 - 9, Y + 11, cNoir);
  If LyBul[K] = 2 Then HLine(X0 - 15, X0 - 9, Y + 8, cNoir);
  If S = '' Then Exit;
  Avail := LyWidth - LyX[K];
  Extra := 0; Gaps := 0;
  If LyJust[K] And (K + 1 < LyN) And (LyKind[K + 1] = LyKind[K]) And (LyBul[K + 1] = 0) And (LyS[K + 1] <> '') Then
  Begin
    Extra := Avail - Length(S) * 8;
    For J := 1 To Length(S) Do If S[J] = ' ' Then Inc(Gaps);
    If (Extra < 0) Or (Extra > Avail Div 3) Then Extra := 0;
  End;
  { positions des caracteres }
  X := X0; G := 0;
  For J := 1 To Length(S) Do
  Begin
    Xs[J] := X;
    X := X + 8;
    If (S[J] = ' ') And (Gaps > 0) Then
    Begin
      Inc(G);
      X := X + (Extra * G) Div Gaps - (Extra * (G - 1)) Div Gaps;
    End;
    Hit[J] := False;
  End;
  Xs[Length(S) + 1] := X;
  { mots trouves }
  If Key <> '' Then
  Begin
    F := Fold(S);
    Q := 0;
    Repeat
      P := Pos(Key, Copy(F, Q + 1, 255));
      If P > 0 Then
      Begin
        P := P + Q;
        For J := P To P + Length(Key) - 1 Do Hit[J] := True;
        Q := P + Length(Key) - 1;
      End;
    Until (P = 0) Or (Q >= Length(F));
    For J := 1 To Length(S) Do If Hit[J] Then Fill(Xs[J], Y, Xs[J + 1], Y + 16, cJaune);
  End;
  For J := 1 To Length(S) Do
  Begin
    C := cNoir;
    Case LyKind[K] Of
      1, 2 : C := cBleu;
      5 : C := cGrisF;
    End;
    If J <= LyLinkN[K] Then C := cBleu;
    Glyph(Xs[J], Y, Ord(S[J]), C);
    If (LyKind[K] = 1) Or (LyKind[K] = 2) Then Glyph(Xs[J] + 1, Y, Ord(S[J]), C);
    If J <= LyLinkN[K] Then
    Begin
      Glyph(Xs[J] + 1, Y, Ord(S[J]), C);
      If S[J] <> ' ' Then HLine(Xs[J], Xs[J + 1] - 1, Y + 14, cBleu) Else HLine(Xs[J], Xs[J + 1] - 1, Y + 14, cBleu);
    End;
  End;
  If LyKind[K] = 1 Then HLine(X0, X0 + LyWidth - 1, Y + 16, cBleu);
End;

Procedure DrawPage;
Var V : TView; K, NV, Y : LongInt; Key : String;
Begin
  V := Vw[CurV];
  If (LyPage <> V.Par) Or (LyN = 0) Then LayoutPage(V.Par, CW - SBW - 40);
  NV := PageVis;
  Fill(0, VTOP, CW, VBOT, cBlanc);
  Key := Fold(V.Find);
  For K := 0 To NV - 1 Do
  Begin
    If V.Top + K >= LyN Then Break;
    Y := VTOP + 4 + K * 16;
    DrawPageLine(V.Top + K, Y, Key);
  End;
  Frame(0, VTOP, CW - 1, VBOT - 1, cGrisF);
  SbDraw(CW - SBW - 1, VTOP + 1, VBOT - 1, V.Top, MaxI(0, LyN - NV), NV);
End;

{ lien sous le point (X, Y) : page 1..11 ou 0 }
Function PageLinkAt(X, Y : LongInt) : LongInt;
Var K, X0 : LongInt;
Begin
  PageLinkAt := 0;
  If Y < VTOP + 4 Then Exit;
  K := Vw[CurV].Top + (Y - VTOP - 4) Div 16;
  If (K < 0) Or (K >= LyN) Then Exit;
  X0 := 16 + LyX[K];
  If (LyLink[K] > 0) And (X >= X0) And (X < X0 + LyLinkN[K] * 8 + 16) Then PageLinkAt := LyLink[K];
End;

{ --- tableau statistique --- }

Function GColX(C : LongInt) : LongInt;
Var K, X : LongInt;
Begin
  X := 1;
  For K := 0 To C - 1 Do X := X + GW[K] * 8 + 12;
  GColX := X;
End;

Function GColW(C : LongInt) : LongInt;
Begin
  If (GW[C] = 0) Or (C = GC - 1) Then GColW := CW - SBW - 2 - GColX(C)
  Else GColW := GW[C] * 8 + 12;
End;

Procedure DrawGrid;
Var V : TView; C, K, R, X, Y, W, Fg, NV, TB, BW : LongInt; S : String;
Begin
  V := Vw[CurV];
  NV := GridVis;
  Fill(0, VTOP, CW, VBOT, cBlanc);
  TextB(8, VTOP + 4, Clip(GTitle, CW - 24), cBleu);
  Y := VTOP + 24;
  TB := Y + HEADH + NV * ROWH + 1;
  For C := 0 To GC - 1 Do
  Begin
    X := GColX(C); W := GColW(C);
    Fill(X, Y, X + W, Y + HEADH - 1, cGris);
    Bevel(X, Y, X + W - 1, Y + HEADH - 1, cBlanc, cGrisF);
    If GAl[C] = 1 Then TextR(X + 4, Y + 2, W - 10, GHead[C], cNoir)
    Else TextC(X + 6, Y + 2, W - 10, GHead[C], cNoir);
  End;
  For R := 0 To NV - 1 Do
  Begin
    K := V.Top + R;
    If K >= GN Then Break;
    Y := VTOP + 24 + HEADH + R * ROWH;
    Fg := cNoir;
    If GSty[K] = 2 Then
    Begin
      Fill(1, Y, CW - SBW - 1, Y + ROWH, cGris);
      TextB(8, Y, Clip(GCell(K, 0), CW - 40), cBleu);
      If K = V.Sel Then Frame(1, Y, CW - SBW - 2, Y + ROWH - 1, cBleu);
      Continue;
    End;
    If K = V.Sel Then
    Begin
      Fill(1, Y, CW - SBW - 1, Y + ROWH, cBleu);
      Fg := cBlanc;
    End;
    If GSty[K] = 1 Then HLine(1, CW - SBW - 2, Y, cGrisF);
    For C := 0 To GC - 1 Do
    Begin
      X := GColX(C); W := GColW(C);
      If (C = GBarCol) And (GBarMax > 0) And (GSty[K] = 0) Then
      Begin
        BW := ((W - 12) * GVal[K]) Div GBarMax;
        If BW > 0 Then
        Begin
          Fill(X + 4, Y + 3, X + 4 + BW, Y + 13, cBleuC);
          Frame(X + 4, Y + 3, X + 4 + BW, Y + 12, cBleu);
        End;
        Continue;
      End;
      S := GCell(K, C);
      If GAl[C] = 1 Then
      Begin
        TextR(X + 4, Y, W - 10, S, Fg);
        If GSty[K] = 1 Then TextR(X + 5, Y, W - 10, S, Fg);
      End
      Else
      Begin
        TextC(X + 6, Y, W - 10, S, Fg);
        If GSty[K] = 1 Then TextC(X + 7, Y, W - 10, S, Fg);
      End;
    End;
  End;
  Frame(0, VTOP + 24, CW - 1, TB, cGrisF);
  SbDraw(CW - SBW - 1, VTOP + 25, TB, V.Top, MaxI(0, GN - NV), NV);
  If GNote <> '' Then TextC(8, TB + 3, CW - 16, GNote, cGrisF);
End;

Function GridRowAt(Y : LongInt) : LongInt;
Var R : LongInt;
Begin
  GridRowAt := -1;
  R := Y - (VTOP + 24 + HEADH);
  If (R < 0) Or (R >= GridVis * ROWH) Then Exit;
  R := Vw[CurV].Top + R Div ROWH;
  If R < GN Then GridRowAt := R;
End;

{ ==================================================================== }
{ Graphiques                                                            }
{ ==================================================================== }

Const
  SerCol : Array[1..4] Of Byte = (1, 4, 2, 6);
  PieCol : Array[0..9] Of Byte = (1, 4, 2, 5, 6, 3, 12, 9, 13, 8);
  FrSpans : Array[0..6] Of LongInt = (580, 300, 150, 80, 40, 20, 10);

Var
  FrX1, FrX2, FrY : Array[1..ND] Of Integer;    { marques de la frise }
  FrVis : Array[1..ND] Of Boolean;
  GtOrd : Array[1..NVR] Of Integer;            { ordre du diagramme de Gantt }
  NGt : LongInt;

{ axe vertical gradue : traits pointilles et valeurs (Top : valeur du haut) }
Procedure AxisY(X1, Y1, X2, Y2, Top, Step : LongInt);
Var V, Y : LongInt;
Begin
  V := 0;
  While V <= Top Do
  Begin
    Y := Y2 - ((Y2 - Y1) * V) Div MaxI(1, Top);
    If V > 0 Then Line(X1 + 1, Y, X2, Y, cGris, $3333);
    HLine(X1 - 4, X1, Y, cNoir);
    TextR(X1 - 48, Y - 8, 42, IStr(V), cNoir);
    V := V + Step;
  End;
  VLine(X1, Y1, Y2, cNoir);
  HLine(X1, X2, Y2, cNoir);
End;

Function TopOf(Max, Step : LongInt) : LongInt;
Begin
  If Max <= 0 Then Max := 1;
  TopOf := ((Max + Step - 1) Div Step) * Step;
End;

Procedure ChartTitle(S : String);
Begin
  TextB(10, VTOP + 6, Clip(S, CW - 20), cBleu);
End;

Procedure LegendBox(X, Y, C : LongInt; S : String; W : LongInt);
Begin
  Fill(X, Y + 3, X + 11, Y + 13, C);
  Frame(X, Y + 3, X + 11, Y + 13, cNoir);
  TextC(X + 16, Y, W - 16, S, cNoir);
End;

{ --- histogramme (simple ou empile par region) --- }
Procedure DrawHist(Var V : TView);
Var B1, B2, NB, B, R, I, Mx, St, Tp, X1, X2, Y1, Y2, Slot, BW, X, Y, H, Acc, Every, LW : LongInt;
    Cnt : Array[0..80] Of LongInt; RC : Array[0..80, 1..NREG] Of Integer; S : String;
Begin
  ChartTitle(ViewTitle(CurV) + ' (Dictionnaire des dates)');
  B1 := BinOf(YMIN, V.UnitK); B2 := BinOf(YMAX, V.UnitK);
  NB := B2 - B1 + 1;
  For B := 0 To NB - 1 Do
  Begin
    Cnt[B] := 0;
    For R := 1 To NREG Do RC[B, R] := 0;
  End;
  For I := 1 To ND Do
  Begin
    B := BinOf(DY1[I], V.UnitK) - B1;
    If (B >= 0) And (B < NB) Then
    Begin
      Inc(Cnt[B]);
      Inc(RC[B, DReg(I)]);
    End;
  End;
  Mx := 0;
  For B := 0 To NB - 1 Do If Cnt[B] > Mx Then Mx := Cnt[B];
  St := NiceStep(Mx); Tp := TopOf(Mx, St);
  X1 := 56; Y1 := VTOP + 44; Y2 := VBOT - 40;
  If V.Opt <> 0 Then X2 := CW - 180 Else X2 := CW - 16;
  Text(X1 - 44, Y1 - 22, #144'v'#130'nements', cNoir);
  AxisY(X1, Y1, X2, Y2, Tp, St);
  Slot := (X2 - X1 - 4) Div NB;
  BW := (Slot * 3) Div 4;
  If BW > 48 Then BW := 48;
  If BW < 2 Then BW := MaxI(1, Slot - 1);
  LW := 0;
  For B := 0 To NB - 1 Do LW := MaxI(LW, Length(BinLabel(B + B1, V.UnitK)) * 8);
  Every := 1;
  While Every * Slot < LW + 6 Do Inc(Every);
  For B := 0 To NB - 1 Do
  Begin
    X := X1 + 3 + B * Slot + (Slot - BW) Div 2;
    If V.Opt <> 0 Then
    Begin
      Acc := 0;
      For R := 1 To NREG Do
        If RC[B, R] > 0 Then
        Begin
          Y := Y2 - ((Y2 - Y1) * (Acc + RC[B, R])) Div Tp;
          H := Y2 - ((Y2 - Y1) * Acc) Div Tp;
          Fill(X, Y, X + BW, H, RgCol[R]);
          Acc := Acc + RC[B, R];
        End;
    End;
    If Cnt[B] > 0 Then
    Begin
      Y := Y2 - ((Y2 - Y1) * Cnt[B]) Div Tp;
      If V.Opt = 0 Then Fill(X, Y, X + BW, Y2, cBleuC);
      Frame(X, Y, X + BW - 1, Y2, cNoir);
      S := IStr(Cnt[B]);
      If Slot >= Length(S) * 8 + 2 Then TextM(X1 + 3 + B * Slot, Y - 17, Slot, S, cNoir);
    End;
    If (B Mod Every) = 0 Then
    Begin
      HLine(X + BW Div 2, X + BW Div 2, Y2 + 1, cNoir);
      VLine(X + BW Div 2, Y2, Y2 + 3, cNoir);
      S := BinLabel(B + B1, V.UnitK);
      Text(X + BW Div 2 - Length(S) * 4, Y2 + 5, S, cNoir);
    End;
  End;
  S := UnitName[V.UnitK] + ' (ann'#130'e de d'#130'but des '#130'v'#130'nements)';
  TextM(X1, Y2 + 21, X2 - X1, S, cGrisF);
  If V.Opt <> 0 Then
  Begin
    Text(CW - 170, Y1 - 22, 'R'#130'gions', cNoir);
    For R := 1 To NREG Do LegendBox(CW - 170, Y1 + (R - 1) * 20, RgCol[R], RgN[R], 166);
    TextC(CW - 170, Y1 + NREG * 20 + 8, 166, '(r'#130'gion principale)', cGrisF);
  End;
End;

{ --- comparaison de series --- }
Procedure DrawCmp(Var V : TView);
Var B1, B2, NB, B, S, I, NS, Mx, St, Tp, X1, X2, Y1, Y2, Slot, BW, X, Y, U, LW, Every : LongInt;
    Cnt : Array[0..20, 1..4] Of Integer; Tot : Array[1..4] Of LongInt; Ser : Array[1..4] Of LongInt; T, LS : String;
Begin
  U := V.UnitK;
  If U > 1 Then U := 0;
  ChartTitle('Comparaison par ' + UnitName[U] + ' (Dictionnaire des dates)');
  NS := 0;
  For S := 1 To 4 Do
    If CmpSer[S] > 0 Then
    Begin
      Inc(NS);
      Ser[NS] := CmpSer[S];
    End;
  If NS = 0 Then
  Begin
    TextM(0, VTOP + 120, CW, 'Aucune s'#130'rie : choisissez-les avec le bouton S'#130'ries...', cGrisF);
    Exit;
  End;
  B1 := BinOf(YMIN, U); B2 := BinOf(YMAX, U);
  NB := B2 - B1 + 1;
  For S := 1 To NS Do Tot[S] := 0;
  For B := 0 To NB - 1 Do For S := 1 To 4 Do Cnt[B, S] := 0;
  For I := 1 To ND Do
  Begin
    B := BinOf(DY1[I], U) - B1;
    If (B >= 0) And (B < NB) Then
      For S := 1 To NS Do
        If DInSer(I, Ser[S]) Then
        Begin
          Inc(Cnt[B, S]);
          Inc(Tot[S]);
        End;
  End;
  Mx := 0;
  For B := 0 To NB - 1 Do For S := 1 To NS Do If Cnt[B, S] > Mx Then Mx := Cnt[B, S];
  St := NiceStep(Mx); Tp := TopOf(Mx, St);
  X1 := 56; X2 := CW - 16; Y1 := VTOP + 44 + ((NS + 1) Div 2) * 18; Y2 := VBOT - 40;
  { legende en haut }
  For S := 1 To NS Do
  Begin
    { nom abrege de la region si le nom complet et le total ne tiennent pas }
    LS := SerName(Ser[S]) + ' (' + IStr(Tot[S]) + ')';
    If (Length(LS) > 32) And (Ser[S] >= 1) And (Ser[S] <= NREG) Then
      LS := RgS[Ser[S]] + ' (' + IStr(Tot[S]) + ')';
    LegendBox(X1 + ((S - 1) Mod 2) * 280, VTOP + 28 + ((S - 1) Div 2) * 18, SerCol[S], LS, 276);
  End;
  Text(X1 - 44, Y1 - 20, #144'v'#130'nements', cNoir);
  AxisY(X1, Y1, X2, Y2, Tp, St);
  Slot := (X2 - X1 - 4) Div NB;
  BW := (Slot - 8) Div NS;
  If BW > 40 Then BW := 40;
  If BW < 2 Then BW := 2;
  LW := 0;
  For B := 0 To NB - 1 Do LW := MaxI(LW, Length(BinLabel(B + B1, U)) * 8);
  Every := 1;
  While Every * Slot < LW + 6 Do Inc(Every);
  For B := 0 To NB - 1 Do
  Begin
    X := X1 + 3 + B * Slot + (Slot - BW * NS) Div 2;
    For S := 1 To NS Do
    Begin
      If Cnt[B, S] > 0 Then
      Begin
        Y := Y2 - ((Y2 - Y1) * Cnt[B, S]) Div Tp;
        Fill(X, Y, X + BW - 1, Y2, SerCol[S]);
        Frame(X, Y, X + BW - 2, Y2, cNoir);
        T := IStr(Cnt[B, S]);
        If BW >= Length(T) * 8 Then TextM(X - 4, Y - 16, BW + 8, T, cNoir);
      End;
      X := X + BW;
    End;
    If (B Mod Every) = 0 Then
    Begin
      T := BinLabel(B + B1, U);
      TextM(X1 + 3 + B * Slot, Y2 + 5, Slot * Every, T, cNoir);
    End;
  End;
  TextM(X1, Y2 + 21, X2 - X1, 'Un '#130'v'#130'nement qui touche deux pays compte pour chacun.', cGrisF);
End;

{ --- secteurs --- }
Procedure DrawPie(Var V : TView);
Var N, K, I, J, T, Cx, Cy, R, R2, Dx, Dy, D2, A, Sx, Sy, C, Tot, Lx, Ly : LongInt;
    Cnt, Col, Ang, Idx : Array[0..NCTRY] Of LongInt; Nm : Array[0..10] Of String[30];
    Ang0 : Array[0..10] Of LongInt; Rad : Double; S : String;
Begin
  If V.Opt = 0 Then ChartTitle('R'#130'partition des '#130'v'#130'nements par r'#130'gion')
  Else ChartTitle('R'#130'partition des '#130'v'#130'nements par pays (dix premiers)');
  N := 0;
  If V.Opt = 0 Then
  Begin
    For K := 1 To NREG Do
    Begin
      Cnt[N] := 0;
      For I := 1 To ND Do If DReg(I) = K Then Inc(Cnt[N]);
      Nm[N] := RgS[K]; Col[N] := RgCol[K];
      Inc(N);
    End;
  End
  Else
  Begin
    For K := 1 To NCTRY Do
    Begin
      Idx[K - 1] := K; Cnt[K - 1] := 0;
      For I := 1 To ND Do If DCt1(I) = K Then Inc(Cnt[K - 1]);
    End;
    { tri decroissant }
    For K := 1 To NCTRY - 1 Do
    Begin
      T := Cnt[K]; A := Idx[K]; J := K - 1;
      While (J >= 0) And (Cnt[J] < T) Do
      Begin
        Cnt[J + 1] := Cnt[J]; Idx[J + 1] := Idx[J];
        Dec(J);
      End;
      Cnt[J + 1] := T; Idx[J + 1] := A;
    End;
    T := 0;
    For K := 9 To NCTRY - 1 Do T := T + Cnt[K];
    For K := 0 To 8 Do
    Begin
      Nm[K] := CtN[Idx[K]]; Col[K] := PieCol[K];
    End;
    Cnt[9] := T; Nm[9] := 'Autres pays'; Col[9] := PieCol[9];
    N := 10;
  End;
  Tot := 0;
  For K := 0 To N - 1 Do Tot := Tot + Cnt[K];
  A := 0; T := 0;
  For K := 0 To N - 1 Do
  Begin
    Ang0[K] := (T * 3600) Div MaxI(1, Tot);
    T := T + Cnt[K];
    Ang[K] := (T * 3600) Div MaxI(1, Tot);
  End;
  Cx := 180; Cy := VTOP + 196; R := 150; R2 := R * R;
  For Dy := -R To R Do
  Begin
    For Dx := -R To R Do
    Begin
      D2 := Dx * Dx + Dy * Dy;
      If D2 <= R2 Then
      Begin
        If D2 > (R - 1) * (R - 1) Then C := cNoir
        Else
        Begin
          A := Angle10(Dx, Dy);
          K := 0;
          While (K < N - 1) And (A >= Ang[K]) Do Inc(K);
          C := Col[K];
        End;
        SP^[(SH - 1 - (Cy + Dy)) * SW + Cx + Dx] := C;
      End;
    End;
  End;
  { traits entre les secteurs et pourcentages }
  For K := 0 To N - 1 Do
  Begin
    If Cnt[K] = 0 Then Continue;
    Rad := Ang0[K] * Pi / 1800.0;
    If Cnt[K] < Tot Then
      Line(Cx, Cy, Cx + Round(Sin(Rad) * R), Cy - Round(Cos(Rad) * R), cNoir, $FFFF);
    If Ang[K] - Ang0[K] >= 160 Then
    Begin
      Rad := ((Ang0[K] + Ang[K]) Div 2) * Pi / 1800.0;
      Sx := Cx + Round(Sin(Rad) * R * 0.66); Sy := Cy - Round(Cos(Rad) * R * 0.66);
      S := Dec1(Pct10(Cnt[K], Tot)) + '%';
      If (Col[K] >= 9) And (Col[K] <= 14) Then C := cNoir Else C := cBlanc;
      Text(Sx - Length(S) * 4, Sy - 8, S, C);
      Text(Sx - Length(S) * 4 + 1, Sy - 8, S, C);
    End;
  End;
  { legende }
  Lx := 360; Ly := VTOP + 40;
  TextB(Lx, Ly, 'L'#130'gende', cNoir);
  TextR(Lx + 150, Ly, 48, 'Nombre', cNoir);
  TextR(Lx + 204, Ly, 56, 'Part', cNoir);
  For K := 0 To N - 1 Do
  Begin
    Ly := VTOP + 64 + K * 22;
    LegendBox(Lx, Ly, Col[K], Nm[K], 152);
    TextR(Lx + 150, Ly, 48, IStr(Cnt[K]), cNoir);
    TextR(Lx + 204, Ly, 56, Dec1(Pct10(Cnt[K], Tot)) + ' %', cGrisF);
  End;
  Ly := VTOP + 64 + N * 22 + 6;
  HLine(Lx, Lx + 266, Ly, cGrisF);
  Text(Lx, Ly + 4, 'Total', cNoir);
  TextR(Lx + 150, Ly + 4, 48, IStr(Tot), cNoir);
  TextC(Lx, Ly + 26, CW - Lx - 8, 'Premier pays de chaque lieu.', cGrisF);
End;

{ --- frise chronologique --- }
Const
  FRL = 130;            { largeur des noms des couloirs }

Function FrPlotX2 : LongInt;
Begin
  FrPlotX2 := CW - 10;
End;

Function FrXOf(Var V : TView; Y : LongInt) : LongInt;
Begin
  FrXOf := FRL + ((Y - V.FrY0) * (FrPlotX2 - FRL)) Div MaxI(1, V.FrSpan);
End;

Procedure FrClamp(Var V : TView);
Begin
  If V.FrY0 + V.FrSpan > YMAX + 10 Then V.FrY0 := YMAX + 10 - V.FrSpan;
  If V.FrY0 < YMIN - 10 Then V.FrY0 := YMIN - 10;
End;

{ l'evenement choisi est-il montre ? sinon centrer la frise sur lui }
Procedure FrShowSel(Var V : TView);
Begin
  If (V.Sel < 1) Or (V.Sel > ND) Then V.Sel := 1;
  If (DY1[V.Sel] < V.FrY0 + V.FrSpan Div 20) Or (DY1[V.Sel] > V.FrY0 + V.FrSpan - V.FrSpan Div 20) Then
    V.FrY0 := DY1[V.Sel] - V.FrSpan Div 2;
  FrClamp(V);
End;

Procedure DrawFrise(Var V : TView);
Var LaneH, Y0, Y1, R, I, X, XE, Lv, St, Y, Ty, K : LongInt;
    LastX : Array[1..NREG, 0..2] Of LongInt; S : String;
Begin
  ChartTitle('Frise chronologique : ' + IStr(V.FrY0) + ' '#133' ' + IStr(V.FrY0 + V.FrSpan) +
             ' (' + IStr(V.FrSpan) + ' ans montr'#130's)');
  Y0 := VTOP + 48; Y1 := VBOT - 74;
  LaneH := (Y1 - Y0) Div NREG;
  { graduations }
  St := 1;
  While (St * (FrPlotX2 - FRL)) Div MaxI(1, V.FrSpan) < 56 Do
  Begin
    If St = 1 Then St := 2 Else If St = 2 Then St := 5 Else If St = 5 Then St := 10
    Else If St = 10 Then St := 20 Else If St = 20 Then St := 25 Else If St = 25 Then St := 50
    Else St := St * 2;
  End;
  Fill(FRL, Y0, FrPlotX2 + 1, Y0 + LaneH * NREG, cBlanc);
  For R := 1 To NREG Do
  Begin
    Y := Y0 + (R - 1) * LaneH;
    If (R Mod 2) = 0 Then Hatch(FRL, Y, FrPlotX2 + 1, Y + LaneH, cGris);
    Fill(4, Y + 1, FRL - 4, Y + LaneH - 1, cGris);
    Fill(4, Y + LaneH Div 2 - 6, 10, Y + LaneH Div 2 + 4, RgCol[R]);
    TextC(14, Y + LaneH Div 2 - 8, FRL - 18, RgS[R], cNoir);
    HLine(FRL, FrPlotX2, Y, cGris);
  End;
  Frame(FRL, Y0, FrPlotX2, Y0 + LaneH * NREG, cGrisF);
  Ty := ((V.FrY0 + St - 1) Div St) * St;
  While Ty <= V.FrY0 + V.FrSpan Do
  Begin
    X := FrXOf(V, Ty);
    Line(X, Y0 + 1, X, Y0 + LaneH * NREG - 1, cGrisF, $1111);
    VLine(X, Y0 - 5, Y0, cNoir);
    S := IStr(Ty);
    If X + Length(S) * 4 <= CW - 2 Then Text(X - Length(S) * 4, Y0 - 22, S, cNoir)
    Else Text(CW - 2 - Length(S) * 8, Y0 - 22, S, cNoir);
    Ty := Ty + St;
  End;
  HLine(FRL, FrPlotX2, Y0 - 1, cNoir);
  { evenements }
  For R := 1 To NREG Do For Lv := 0 To 2 Do LastX[R, Lv] := -100;
  For I := 1 To ND Do
  Begin
    FrVis[I] := False;
    If (DY2[I] < V.FrY0) Or (DY1[I] > V.FrY0 + V.FrSpan) Then Continue;
    R := DReg(I);
    X := FrXOf(V, DY1[I]);
    XE := FrXOf(V, DY2[I] + 1) - 1;
    If XE < X + 5 Then XE := X + 5;
    Lv := 0;
    While (Lv < 2) And (LastX[R, Lv] > X - 2) Do Inc(Lv);
    LastX[R, Lv] := XE;
    Y := Y0 + (R - 1) * LaneH + 4 + Lv * ((LaneH - 8) Div 3);
    FrX1[I] := X; FrX2[I] := XE; FrY[I] := Y; FrVis[I] := True;
    Fill(MaxI(X, FRL), Y, MinI(XE, FrPlotX2), Y + 8, RgCol[R]);
    Frame(MaxI(X, FRL), Y, MinI(XE, FrPlotX2), Y + 8, cNoir);
  End;
  { evenement choisi }
  I := V.Sel;
  If (I >= 1) And (I <= ND) And FrVis[I] Then
  Begin
    Line(FrX1[I] + 2, Y0, FrX1[I] + 2, Y0 + LaneH * NREG, cRouge, $3333);
    Fill(FrX1[I] - 2, FrY[I] - 2, FrX2[I] + 3, FrY[I] + 11, cNoir);
    Fill(FrX1[I] - 1, FrY[I] - 1, FrX2[I] + 2, FrY[I] + 10, cJaune);
  End;
  { description de l'evenement choisi }
  Y := VBOT - 70;
  Fill(4, Y, CW - 4, VBOT - 4, cBlanc);
  Bevel(3, Y - 1, CW - 4, VBOT - 4, cGrisF, cBlanc);
  If (I >= 1) And (I <= ND) Then
  Begin
    TextB(10, Y + 2, Clip(DDat[I] + ' - ' + LocN[DLoc[I]] + ' (' + RgN[DReg(I)] + ')', CW - 30), cBleu);
    WrapBlock(DTx[I], (CW - 24) Div 8, 3);
    For K := 0 To WrN - 1 Do Text(10, Y + 18 + K * 16, WrS[K], cNoir);
  End;
End;

{ evenement de la frise sous le point (0 : aucun) }
Function FrHit(X, Y : LongInt) : LongInt;
Var I, Best, D, BD : LongInt;
Begin
  Best := 0; BD := 9999;
  For I := 1 To ND Do
    If FrVis[I] And (Y >= FrY[I] - 3) And (Y <= FrY[I] + 11) Then
    Begin
      If (X >= FrX1[I] - 3) And (X <= FrX2[I] + 3) Then D := 0
      Else D := MinI(Abs(X - FrX1[I]), Abs(X - FrX2[I]));
      If (D < BD) And (D <= 6) Then
      Begin
        BD := D; Best := I;
      End;
    End;
  FrHit := Best;
End;

{ --- diagrammes de Gantt --- }

Function GtDs(Var V : TView) : LongInt;
Begin
  If V.Par = CH_GVR Then GtDs := DS_VR Else GtDs := DS_ADM;
End;

{ ordre des lignes : 0 debut, 1 pays, 2 nom }
Procedure GtOrder(Var V : TView);
Var Ds, I, K, J, T : LongInt; Key : Array[1..NVR] Of String[40];
Begin
  Ds := GtDs(V);
  NGt := DsCount(Ds);
  For I := 1 To NGt Do
  Begin
    GtOrd[I] := I;
    Case V.Opt Of
      0 : Key[I] := SortKeyOf(Ds, I, 1);
      1 : If Ds = DS_VR Then Key[I] := PadL(IStr(VGrp[I]), 3) + SortKeyOf(Ds, I, 1)
          Else Key[I] := Copy(Fold(CtN[ACt[I]]), 1, 16) + SortKeyOf(Ds, I, 1);
    Else Key[I] := SortKeyOf(Ds, I, 0);
    End;
  End;
  For K := 2 To NGt Do
  Begin
    T := GtOrd[K]; J := K - 1;
    While (J >= 1) And (Key[GtOrd[J]] > Key[T]) Do
    Begin
      GtOrd[J + 1] := GtOrd[J];
      Dec(J);
    End;
    GtOrd[J + 1] := T;
  End;
End;

Function GtVis : LongInt;
Begin
  { place laissee en bas pour trois lignes de legende }
  GtVis := (VBOT - 62 - (VTOP + 46)) Div 16;
End;

Procedure GtRange(Ds : LongInt; Var A, B : LongInt);
Var I : LongInt;
Begin
  A := 9999; B := 0;
  For I := 1 To DsCount(Ds) Do
    If RecY1(Ds, I) > 0 Then
    Begin
      If RecY1(Ds, I) < A Then A := RecY1(Ds, I);
      If RecY2(Ds, I) > B Then B := RecY2(Ds, I);
    End;
  A := (A Div 10) * 10; B := ((B + 9) Div 10) * 10;
End;

Procedure DrawGantt(Var V : TView);
Var Ds, A, B, X0, X1, Y0, NV, R, K, I, Y, Xa, Xb, C, St, Ty, X, LX, LY : LongInt; S : String;
Begin
  Ds := GtDs(V);
  GtOrder(V);
  GtRange(Ds, A, B);
  If Ds = DS_VR Then ChartTitle('Mandats des vice-rois (' + IStr(A) + '-' + IStr(B) + ')')
  Else ChartTitle('Vies des meilleurs amiraux (' + IStr(A) + '-' + IStr(B) + ')');
  X0 := 214; X1 := CW - SBW - 8; Y0 := VTOP + 46;
  NV := GtVis;
  St := 50;
  If (B - A) <= 250 Then St := 25;
  Fill(X0, Y0, X1 + 1, Y0 + NV * 16, cBlanc);
  Ty := ((A + St - 1) Div St) * St;
  While Ty <= B Do
  Begin
    X := X0 + ((Ty - A) * (X1 - X0)) Div (B - A);
    Line(X, Y0, X, Y0 + NV * 16 - 1, cGris, $3333);
    VLine(X, Y0 - 4, Y0, cNoir);
    S := IStr(Ty);
    Text(X - 16, Y0 - 20, S, cNoir);
    Ty := Ty + St;
  End;
  For R := 0 To NV - 1 Do
  Begin
    K := V.Top + R + 1;
    If K > NGt Then Break;
    I := GtOrd[K];
    Y := Y0 + R * 16;
    If Ds = DS_VR Then
    Begin
      S := VName[I];
      C := GrpColor(VGrp[I]);
    End
    Else
    Begin
      S := AName[I];
      C := GrpColor(ACt[I]);
    End;
    If K - 1 = V.Sel Then
    Begin
      Fill(2, Y, X0 - 2, Y + 16, cBleu);
      TextC(6, Y, X0 - 10, S, cBlanc);
      Fill(X0 + 1, Y, X1, Y + 16, cJaune);
    End
    Else TextC(6, Y, X0 - 10, S, cNoir);
    If RecY1(Ds, I) > 0 Then
    Begin
      Xa := X0 + ((RecY1(Ds, I) - A) * (X1 - X0)) Div (B - A);
      Xb := X0 + ((RecY2(Ds, I) + 1 - A) * (X1 - X0)) Div (B - A);
      If Xb < Xa + 3 Then Xb := Xa + 3;
      If (Ds = DS_ADM) And (AApx[I] <> 0) Then
      Begin
        Fill(Xa, Y + 3, Xb, Y + 13, cBlanc);
        Hatch(Xa, Y + 3, Xb, Y + 13, C);
      End
      Else Fill(Xa, Y + 3, Xb, Y + 13, C);
      Frame(Xa, Y + 3, Xb - 1, Y + 12, cNoir);
      S := RecDates(Ds, I);
      If Xb + 4 + Length(S) * 8 < X1 Then Text(Xb + 4, Y, S, cGrisF)
      Else If Xa - 4 - Length(S) * 8 > X0 Then Text(Xa - 4 - Length(S) * 8, Y, S, cGrisF);
    End
    Else Text(X0 + 6, Y, 'dates inconnues', cGrisF);
  End;
  Frame(X0, Y0, X1, Y0 + NV * 16, cGrisF);
  SbDraw(CW - SBW - 2, Y0, Y0 + NV * 16 + 1, V.Top, MaxI(0, NGt - NV), NV);
  { legende des couleurs }
  LX := 6; LY := VBOT - 58;
  If Ds = DS_VR Then
  Begin
    For K := 1 To NVG Do
    Begin
      If LX + 152 > CW Then
      Begin
        LX := 6; LY := LY + 18;
      End;
      LegendBox(LX, LY, GrpColor(K), VgN[K], 152);
      LX := LX + 156;
    End;
  End
  Else
  Begin
    For K := 1 To NCTRY Do
      If CountGrp(DS_ADM, K) > 0 Then
      Begin
        If LX + 152 > CW Then
        Begin
          LX := 6; LY := LY + 18;
        End;
        LegendBox(LX, LY, GrpColor(K), CtN[K], 152);
        LX := LX + 156;
      End;
  End;
End;

Function GtRowAt(Y : LongInt) : LongInt;
Var R : LongInt;
Begin
  GtRowAt := -1;
  R := Y - (VTOP + 46);
  If (R < 0) Or (R >= GtVis * 16) Then Exit;
  R := Vw[CurV].Top + R Div 16;
  If R < NGt Then GtRowAt := R;
End;

{ --- courbe cumulative --- }
Procedure DrawCum(Var V : TView);
Var X1, X2, Y1, Y2, Tp, St, R, I, N, Px, Py, Lx, Ly, C, Yr : LongInt; S : String;
Begin
  ChartTitle('Nombre cumul'#130' d'''#130'v'#130'nements depuis ' + IStr(YMIN));
  X1 := 56; Y1 := VTOP + 44; Y2 := VBOT - 40;
  If V.Opt = 0 Then X2 := CW - 16 Else X2 := CW - 184;
  Tp := TopOf(ND, NiceStep(ND)); St := NiceStep(ND);
  If V.Opt <> 0 Then
  Begin
    N := 0;
    For R := 1 To NREG Do
    Begin
      C := 0;
      For I := 1 To ND Do If DReg(I) = R Then Inc(C);
      If C > N Then N := C;
    End;
    St := NiceStep(N); Tp := TopOf(N, St);
  End;
  Text(X1 - 44, Y1 - 22, #144'v'#130'nements', cNoir);
  AxisY(X1, Y1, X2, Y2, Tp, St);
  Yr := ((YMIN + 49) Div 50) * 50;
  While Yr <= YMAX Do
  Begin
    Px := X1 + ((Yr - YMIN) * (X2 - X1)) Div (YMAX - YMIN);
    VLine(Px, Y2, Y2 + 4, cNoir);
    Line(Px, Y1, Px, Y2, cGris, $3333);
    S := IStr(Yr);
    If (Yr Mod 100) = 0 Then Text(Px - 16, Y2 + 6, S, cNoir);
    Yr := Yr + 50;
  End;
  TextM(X1, Y2 + 22, X2 - X1, 'Ann'#130'e (ann'#130'e de d'#130'but des '#130'v'#130'nements)', cGrisF);
  For R := 0 To NREG Do
  Begin
    If (V.Opt = 0) And (R > 0) Then Break;
    If (V.Opt <> 0) And (R = 0) Then Continue;
    If R = 0 Then C := cBleu Else C := RgCol[R];
    N := 0; Px := X1; Py := Y2;
    For I := 1 To ND Do
      If (R = 0) Or (DReg(I) = R) Then
      Begin
        Inc(N);
        Lx := X1 + ((DY1[I] - YMIN) * (X2 - X1)) Div (YMAX - YMIN);
        Ly := Y2 - ((Y2 - Y1) * N) Div Tp;
        { marche d'escalier }
        Line(Px, Py, Lx, Py, C, $FFFF);
        Line(Lx, Py, Lx, Ly, C, $FFFF);
        If R = 0 Then
        Begin
          Line(Px, Py - 1, Lx, Py - 1, C, $FFFF);
          Line(Lx + 1, Py, Lx + 1, Ly, C, $FFFF);
        End;
        Px := Lx; Py := Ly;
      End;
    Line(Px, Py, X2, Py, C, $FFFF);
    If R > 0 Then
    Begin
      LegendBox(CW - 176, Y1 + (R - 1) * 20, C, RgN[R] + ' (' + IStr(N) + ')', 172);
    End
    Else TextR(X2 - 200, Py - 18, 196, 'Total : ' + IStr(N), cBleu);
  End;
End;

Procedure DrawChart;
Begin
  Fill(0, VTOP, CW, VBOT, cBlanc);
  Case Vw[CurV].Par Of
    CH_HIST : DrawHist(Vw[CurV]);
    CH_CMP : DrawCmp(Vw[CurV]);
    CH_PIE : DrawPie(Vw[CurV]);
    CH_FRISE : DrawFrise(Vw[CurV]);
    CH_GVR, CH_GADM : DrawGantt(Vw[CurV]);
    CH_CUM : DrawCum(Vw[CurV]);
  End;
  Frame(0, VTOP, CW - 1, VBOT - 1, cGrisF);
End;

{ image complete de la fenetre principale }
Procedure RenderAll;
Begin
  SurfSet(@Fb, CW, CH);
  TbBuild;
  DrawToolbar;
  Case Vw[CurV].Kind Of
    VK_TABLE : DrawTable;
    VK_PAGE : DrawPage;
    VK_CHART : DrawChart;
    VK_GRID : DrawGrid;
  End;
  DrawStatus;
End;

{ ==================================================================== }
{ Boites de dialogue                                                    }
{ ==================================================================== }
{ Les boites sont des fenetres cadres de PM (bordure de dialogue) dont   }
{ la zone client est une classe du programme ; la fenetre principale    }
{ est desactivee pendant la boite et les messages sont distribues par   }
{ une boucle WinGetMsg (PmModal). La minuterie de la frise est arretee   }
{ pendant toute boite (DlgEnter / DlgLeave).                            }

Var
  PmLevel : LongInt;
  PmEnd : Array[0..7] Of LongInt;   { 0 : ouverte, 1 : OK, 2 : annulee, 3.. : autre }
  PmTopFr : LongInt;
  Fb2 : Array[0..616 * 336 - 1] Of Byte;   { image des boites }
  Bmi2 : Array[0..16 + 256 * 4 - 1] Of Byte;

Procedure TimerSync;
Begin
  If OsClient = 0 Then Exit;
  If (InDlg = 0) And FrPlay And (Vw[CurV].Kind = VK_CHART) And (Vw[CurV].Par = CH_FRISE) Then
  Begin
    If TimerOn = 0 Then
    Begin
      Dummy := WinStartTimer(OsHab, OsClient, 1, TIMER_MS);
      TimerOn := 1;
    End;
  End
  Else If TimerOn <> 0 Then
  Begin
    Dummy := WinStopTimer(OsHab, OsClient, 1);
    TimerOn := 0;
  End;
End;

Procedure DlgEnter;
Begin
  Inc(InDlg);
  TimerSync;
End;

Procedure DlgLeave;
Begin
  If InDlg > 0 Then Dec(InDlg);
  TimerSync;
  If OsClient <> 0 Then Dummy := WinInvalidateRect(OsClient, 0, 0);
End;

Function PmBox(Title, Txt : String; Fl : LongInt) : LongInt;
Var Own : LongInt;
Begin
  If TestMode Then
  Begin
    PmBox := 0;
    Exit;
  End;
  DlgEnter;
  PutZ(LongInt(@TxtBuf), Txt);
  If PmTopFr <> 0 Then Own := PmTopFr Else Own := OsFrame;
  PmBox := WinMessageBox(HWND_DESKTOP, Own, LongInt(@TxtBuf), OsZ2(Title), 0, Fl Or MB_MOVEABLE);
  DlgLeave;
End;

{ texte d'une ligne dans une zone client de hauteur Hh (Y depuis le haut) }
Procedure PmText(Hps, Hh, X, Y : LongInt; S : String; Fg, Bg : LongInt);
Var Rc : Array[0..3] Of LongInt;
Begin
  If S = '' Then Exit;
  PutZ(LongInt(@TxtBuf), S);
  Rc[0] := X; Rc[1] := Hh - Y - PmChH; Rc[2] := X + Length(S) * PmChW; Rc[3] := Hh - Y;
  Dummy := WinDrawText(Hps, Length(S), LongInt(@TxtBuf), LongInt(@Rc), Fg, Bg, 0);
End;

{ cadre de boite de zone client W x H, centre sur l'ecran }
Function PmOpenBox(Cls, Title : String; W, H : LongInt; Var Cl : LongInt) : LongInt;
Var Fl, Fr, Sw, Sh, X, Y : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_DLGBORDER;
  Cl := 0;
  Fr := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), OsZ(Cls), OsZ2(Title), 0, 0, 0, LongInt(@Cl));
  If Fr <> 0 Then
  Begin
    Rc[0] := 0; Rc[1] := 0; Rc[2] := W; Rc[3] := H;
    Dummy := WinCalcFrameRect(Fr, LongInt(@Rc), 0);
    W := Rc[2] - Rc[0]; H := Rc[3] - Rc[1];
    Sw := WinQuerySysValue(HWND_DESKTOP, 20); Sh := WinQuerySysValue(HWND_DESKTOP, 21);
    X := (Sw - W) Div 2; Y := (Sh - H) Div 2;
    If X < 0 Then X := 0;
    If Y < 0 Then Y := 0;
    Dummy := WinSetWindowPos(Fr, HWND_TOP, X, Y, W, H,
      SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE);
    Dummy := WinSetActiveWindow(HWND_DESKTOP, Fr);
  End;
  PmOpenBox := Fr;
End;

{ boucle modale : la boite Fr recoit la saisie jusqu'a PmEnd[niveau] }
Function PmModal(Fr, Focus : LongInt) : LongInt;
Var Prev, Lv : LongInt;
Begin
  If PmTopFr = 0 Then PmTopFr := OsFrame;
  Prev := PmTopFr;
  Inc(PmLevel); Lv := PmLevel;
  PmEnd[Lv] := 0;
  Dummy := WinSetCapture(HWND_DESKTOP, 0);
  Dummy := WinEnableWindow(Prev, 0);
  PmTopFr := Fr;
  If Focus <> 0 Then Dummy := WinSetFocus(HWND_DESKTOP, Focus);
  While PmEnd[Lv] = 0 Do
  Begin
    If WinGetMsg(OsHab, LongInt(@Qmsg), 0, 0, 0) = 0 Then
    Begin
      PmEnd[Lv] := 2;
      Dummy := WinPostMsg(OsClient, WM_CLOSE, 0, 0);
    End
    Else Dummy := WinDispatchMsg(OsHab, LongInt(@Qmsg));
  End;
  PmModal := PmEnd[Lv];
  Dec(PmLevel);
  Dummy := WinEnableWindow(Prev, 1);
  PmTopFr := Prev;
  Dummy := WinSetActiveWindow(HWND_DESKTOP, Prev);
  If Prev = OsFrame Then Dummy := WinSetFocus(HWND_DESKTOP, OsClient);
  Dummy := WinDestroyWindow(Fr);
End;

Procedure PmDone(V : LongInt);
Begin
  If PmLevel > 0 Then PmEnd[PmLevel] := V;
End;

Function IsKeyDown(Mp1 : LongInt) : Boolean;
Begin
  IsKeyDown := (Lo16(Mp1) And KC_KEYUP) = 0;
End;

Function VKey(Mp1, Mp2 : LongInt) : LongInt;
Begin
  If ((Lo16(Mp1) And KC_VIRTUALKEY) <> 0) And IsKeyDown(Mp1) Then VKey := Hi16(Mp2) Else VKey := 0;
End;

{ Entree et Echap remontes par les controles de la boite }
Function PmDlgKey(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Vk : LongInt;
Begin
  Vk := VKey(Mp1, Mp2);
  PmDlgKey := 1;
  If (Vk = VK_ENTER) Or (Vk = VK_NEWLINE) Then PmDone(1)
  Else If Vk = VK_ESC Then PmDone(2)
  Else PmDlgKey := WinDefWindowProc(H, Msg, Mp1, Mp2);
End;

Function CtlText(H : LongInt) : String;
Var Buf : Array[0..259] Of Byte; N, K : LongInt; S : String;
Begin
  N := WinQueryWindowText(H, 250, LongInt(@Buf));
  S := ''; K := 0;
  While (K < N) And (K < 250) And (Buf[K] <> 0) Do
  Begin
    S := S + Chr(Buf[K]);
    Inc(K);
  End;
  CtlText := S;
End;

Function MkButton(Cl : LongInt; S : String; X, Y, W, Id : LongInt; Def : Boolean) : LongInt;
Var St : LongInt;
Begin
  St := WS_VISIBLE Or WS_TABSTOP Or BS_PUSHBUTTON;
  If Def Then St := St Or BS_DEFAULT;
  MkButton := WinCreateWindow(Cl, WC_BUTTON, OsZ(S), St, X, Y, W, 26, Cl, HWND_TOP, Id, 0, 0);
End;

{ recopie de l'image Fb2 (W x H) en haut de la zone client de hauteur Hh }
Procedure BlitFb2(Hps, W, H, Hh : LongInt);
Var P : Array[0..7] Of LongInt;
Begin
  InitBmi(W, H, LongInt(@Bmi2));
  P[0] := 0; P[1] := Hh - H; P[2] := W; P[3] := Hh;
  P[4] := 0; P[5] := 0; P[6] := W; P[7] := H;
  Dummy := GpiDrawBits(Hps, LongInt(@Fb2), LongInt(@Bmi2), 4, LongInt(@P), $CC, 0);
End;

{ --------------------------------------------------------------------- }
{ Formulaire : libelles, champs, cases, listes deroulantes              }
{ --------------------------------------------------------------------- }

Const
  FM_MAX = 16;
  FK_LABEL = 0; FK_EDIT = 1; FK_CHECK = 2; FK_COMBO = 3; FK_SECT = 4;

Var
  FmN, FmW, FmLabW : LongInt;
  FmKind : Array[0..FM_MAX - 1] Of Byte;
  FmLab : Array[0..FM_MAX - 1] Of String[72];
  FmVal : Array[0..FM_MAX - 1] Of String[80];
  FmItems : Array[0..FM_MAX - 1] Of String;
  FmSel : Array[0..FM_MAX - 1] Of LongInt;
  FmHw : Array[0..FM_MAX - 1] Of LongInt;
  FmChk : Array[0..FM_MAX - 1] Of Boolean;
  FmSrc : Array[0..FM_MAX - 1] Of Byte;

{ listes des combos : 1 siecles, 2 regions, 3 pays, 4 series (avec
  "(aucune)"), 5 series ; valeurs : siecle, region, pays, serie (1..8
  region, 101.. pays) }
Const
  LS_CENT = 1; LS_REG = 2; LS_CTRY = 3; LS_SER0 = 4; LS_SER = 5;

Function SrcCount(Src : LongInt) : LongInt;
Begin
  Case Src Of
    LS_CENT : SrcCount := CentOf(YMAX) - CentOf(YMIN) + 2;
    LS_REG : SrcCount := NREG + 1;
    LS_CTRY : SrcCount := NCTRY + 1;
    LS_SER0 : SrcCount := NREG + NCTRY + 1;
  Else SrcCount := NREG + NCTRY;
  End;
End;

Function SrcValue(Src, K : LongInt) : LongInt;
Begin
  If Src = LS_SER Then Inc(K);
  If K <= 0 Then SrcValue := 0
  Else Case Src Of
    LS_CENT : SrcValue := CentOf(YMIN) + K - 1;
    LS_REG, LS_CTRY : SrcValue := K;
  Else If K <= NREG Then SrcValue := K Else SrcValue := 100 + K - NREG;
  End;
End;

Function SrcItem(Src, K : LongInt) : String;
Var V : LongInt;
Begin
  V := SrcValue(Src, K);
  If V = 0 Then
  Begin
    Case Src Of
      LS_CENT, LS_CTRY : SrcItem := '(tous)';
      LS_REG : SrcItem := '(toutes)';
    Else SrcItem := '(aucune)';
    End;
  End
  Else Case Src Of
    LS_CENT : SrcItem := CentName(V);
    LS_REG : SrcItem := RgN[V];
    LS_CTRY : SrcItem := CtN[V];
  Else If V <= NREG Then SrcItem := 'R'#130'gion : ' + RgN[V] Else SrcItem := CtN[V - 100];
  End;
End;

Function SrcIndex(Src, V : LongInt) : LongInt;
Var K : LongInt;
Begin
  SrcIndex := 0;
  For K := 0 To SrcCount(Src) - 1 Do If SrcValue(Src, K) = V Then SrcIndex := K;
End;

Procedure FmReset(W : LongInt);
Begin
  FmN := 0; FmW := W;
End;

Procedure FmAdd(K : LongInt; Lab, Val : String);
Begin
  If FmN >= FM_MAX Then Exit;
  FmKind[FmN] := K; FmLab[FmN] := Lab; FmVal[FmN] := Val;
  FmItems[FmN] := ''; FmSel[FmN] := 0; FmChk[FmN] := False; FmHw[FmN] := 0; FmSrc[FmN] := 0;
  Inc(FmN);
End;

Procedure FmLabel(S : String);
Begin
  FmAdd(FK_LABEL, S, '');
End;

Procedure FmSect(S : String);
Begin
  FmAdd(FK_SECT, S, '');
End;

Procedure FmEdit(Lab, Val : String);
Begin
  FmAdd(FK_EDIT, Lab, Val);
End;

Procedure FmCheck(Lab : String; On : Boolean);
Begin
  FmAdd(FK_CHECK, Lab, '');
  FmChk[FmN - 1] := On;
End;

Procedure FmCombo(Lab, Items : String; Sel : LongInt);
Begin
  FmAdd(FK_COMBO, Lab, '');
  FmItems[FmN - 1] := Items;
  FmSel[FmN - 1] := Sel;
End;

{ liste d'une source (LS_*) ; Val : valeur choisie }
Procedure FmComboSrc(Lab : String; Src, Val : LongInt);
Begin
  FmAdd(FK_COMBO, Lab, '');
  FmSrc[FmN - 1] := Src;
  FmSel[FmN - 1] := SrcIndex(Src, Val);
End;

{ valeur choisie d'une liste a source }
Function FmValue(K : LongInt) : LongInt;
Begin
  If FmSel[K] < 0 Then FmValue := 0 Else FmValue := SrcValue(FmSrc[K], FmSel[K]);
End;

Function FmRowY(K : LongInt) : LongInt;
Var J, Y : LongInt;
Begin
  Y := 10;
  For J := 0 To K - 1 Do
    If FmKind[J] = FK_SECT Then Y := Y + 26 Else Y := Y + 28;
  If FmKind[K] = FK_SECT Then Y := Y + 2;
  FmRowY := Y;
End;

Function FmHeight : LongInt;
Begin
  FmHeight := FmRowY(FmN - 1) + 28 + 50;
End;

Function FmProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Hps, K, Hh : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  FmProc := 0;
  Case Msg Of
    WM_PAINT :
      Begin
        Hps := WinBeginPaint(H, 0, 0);
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        Hh := Rc[3];
        Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_PALEGRAY);
        For K := 0 To FmN - 1 Do
          Case FmKind[K] Of
            FK_LABEL : PmText(Hps, Hh, 14, FmRowY(K) + 4, FmLab[K], CLR_PMBLACK, CLR_PALEGRAY);
            FK_SECT :
              Begin
                PmText(Hps, Hh, 10, FmRowY(K), FmLab[K], CLR_DARKBLUE, CLR_PALEGRAY);
                Rc[0] := 10 + Length(FmLab[K]) * 8 + 8; Rc[2] := FmW - 10;
                Rc[1] := Hh - FmRowY(K) - 9; Rc[3] := Rc[1] + 1;
                If Rc[2] > Rc[0] Then Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_DARKGRAY);
                Rc[1] := Rc[1] - 1; Rc[3] := Rc[1] + 1;
                If Rc[2] > Rc[0] Then Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_PMWHITE);
              End;
            FK_EDIT, FK_COMBO : PmText(Hps, Hh, 14, FmRowY(K) + 4, FmLab[K], CLR_PMBLACK, CLR_PALEGRAY);
          End;
        Dummy := WinEndPaint(Hps);
      End;
    WM_COMMAND :
      If Lo16(Mp1) = ID_POK Then
      Begin
        For K := 0 To FmN - 1 Do
          Case FmKind[K] Of
            FK_EDIT : FmVal[K] := CtlText(FmHw[K]);
            FK_CHECK : FmChk[K] := WinSendMsg(FmHw[K], BM_QUERYCHECK, 0, 0) <> 0;
            FK_COMBO : FmSel[K] := WinSendMsg(FmHw[K], LM_QUERYSELECTION, -1, 0);
          End;
        PmDone(1);
      End
      Else If Lo16(Mp1) = ID_PCANCEL Then PmDone(2);
    WM_CHAR :
      Begin
        K := VKey(Mp1, Mp2);
        If (K = VK_ENTER) Or (K = VK_NEWLINE) Then
        Begin
          Dummy := WinPostMsg(H, WM_COMMAND, ID_POK, 0);
          FmProc := 1;
        End
        Else FmProc := PmDlgKey(H, Msg, Mp1, Mp2);
      End;
    WM_CLOSE : PmDone(2);
  Else
    FmProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

{ boite du formulaire ; True si OK }
Function FmRun(Title, OkLab : String) : Boolean;
Var Fr, Cl, K, Y, Hh, X, W, A, St, P, First : LongInt; S, It : String;
Begin
  FmRun := False;
  If (OsClient = 0) Or (FmN = 0) Then Exit;
  FmLabW := 0;
  For K := 0 To FmN - 1 Do
    If (FmKind[K] = FK_EDIT) Or (FmKind[K] = FK_COMBO) Then FmLabW := MaxI(FmLabW, Length(FmLab[K]) * 8);
  Hh := FmHeight;
  DlgEnter;
  Fr := PmOpenBox('HISTFORM', Title, FmW, Hh, Cl);
  If Fr = 0 Then
  Begin
    DlgLeave;
    Exit;
  End;
  First := 0;
  For K := 0 To FmN - 1 Do
  Begin
    Y := Hh - FmRowY(K) - 24;
    X := 22 + FmLabW;
    W := FmW - X - 14;
    Case FmKind[K] Of
      FK_EDIT :
        Begin
          FmHw[K] := WinCreateWindow(Cl, WC_ENTRYFIELD, OsZ(FmVal[K]), WS_VISIBLE Or WS_TABSTOP Or ES_AUTOSCROLL Or ES_MARGIN,
                                     X, Y + 2, W, 20, Cl, HWND_TOP, 10 + K, 0, 0);
          Dummy := WinSendMsg(FmHw[K], EM_SETTEXTLIMIT, 60, 0);
          Dummy := WinSendMsg(FmHw[K], EM_SETSEL, Length(FmVal[K]) Shl 16, 0);
          If First = 0 Then First := FmHw[K];
        End;
      FK_CHECK :
        Begin
          FmHw[K] := WinCreateWindow(Cl, WC_BUTTON, OsZ(FmLab[K]), WS_VISIBLE Or WS_TABSTOP Or BS_AUTOCHECKBOX,
                                     14, Y, FmW - 28, 22, Cl, HWND_TOP, 10 + K, 0, 0);
          A := CLR_PALEGRAY;
          Dummy := WinSetPresParam(FmHw[K], 4, 4, LongInt(@A));
          If FmChk[K] Then Dummy := WinSendMsg(FmHw[K], BM_SETCHECK, 1, 0);
          If First = 0 Then First := FmHw[K];
        End;
      FK_COMBO :
        Begin
          FmHw[K] := WinCreateWindow(Cl, WC_COMBOBOX, 0, WS_VISIBLE Or WS_TABSTOP Or CBS_DROPDOWNLIST,
                                     X, Y, W, 22, Cl, HWND_TOP, 10 + K, 0, 0);
          If FmSrc[K] > 0 Then
          Begin
            For P := 0 To SrcCount(FmSrc[K]) - 1 Do
              Dummy := WinSendMsg(FmHw[K], LM_INSERTITEM, $FFFF, OsZ(Copy(SrcItem(FmSrc[K], P), 1, 60)));
          End
          Else
          Begin
            S := FmItems[K] + '|';
            St := 1;
            For P := 1 To Length(S) Do
              If S[P] = '|' Then
              Begin
                It := Copy(S, St, P - St);
                Dummy := WinSendMsg(FmHw[K], LM_INSERTITEM, $FFFF, OsZ(It));
                St := P + 1;
              End;
          End;
          Dummy := WinSendMsg(FmHw[K], LM_SELECTITEM, FmSel[K], 1);
          If First = 0 Then First := FmHw[K];
        End;
    End;
  End;
  Dummy := MkButton(Cl, OkLab, FmW - 236, 10, 112, ID_POK, True);
  Dummy := MkButton(Cl, 'Annuler', FmW - 116, 10, 104, ID_PCANCEL, False);
  If First = 0 Then First := Cl;
  K := PmModal(Fr, First);
  DlgLeave;
  FmRun := K = 1;
End;

{ --------------------------------------------------------------------- }
{ Boite de texte (A propos)                                             }
{ --------------------------------------------------------------------- }

Var
  TdL : Array[0..23] Of String[76];
  TdN, TdW, TdH : LongInt;
  TdIcon : Boolean;

{ icone de l'application : livre ouvert devant un sablier (comme sur le
  bureau), agrandie deux fois ; X, Y : coin haut gauche }
Procedure DrawIcon(X, Y : LongInt);
Var K : LongInt;

  Procedure B2(X1, Y1, X2, Y2, C : LongInt);
  Begin
    { coordonnees de l'icone de 32 x 32 (Y vers le haut) }
    Fill(X + X1 * 2, Y + (31 - Y2) * 2, X + X2 * 2 + 2, Y + (31 - Y1) * 2 + 2, C);
  End;

  Procedure L2(X1, Y1, X2, Y2, C : LongInt);
  Begin
    Line(X + X1 * 2, Y + (31 - Y1) * 2, X + X2 * 2, Y + (31 - Y2) * 2, C, $FFFF);
    Line(X + X1 * 2 + 1, Y + (31 - Y1) * 2, X + X2 * 2 + 1, Y + (31 - Y2) * 2, C, $FFFF);
  End;

Begin
  B2(20, 27, 29, 29, cBrun);
  B2(20, 13, 29, 15, cBrun);
  For K := 0 To 5 Do L2(21 + K Div 2, 26 - K, 28 - K Div 2, 26 - K, cJaune);
  For K := 0 To 4 Do L2(22 + K Div 2, 16 + K, 27 - K Div 2, 16 + K, cJaune);
  L2(21, 26, 24, 21, cGrisF);
  L2(28, 26, 25, 21, cGrisF);
  L2(24, 21, 21, 16, cGrisF);
  L2(25, 21, 28, 16, cGrisF);
  B2(1, 2, 15, 18, cNoir);
  B2(15, 2, 29, 18, cNoir);
  B2(2, 3, 14, 17, cBlanc);
  B2(16, 3, 28, 17, cBlanc);
  L2(15, 1, 15, 18, cBrun);
  For K := 0 To 3 Do
  Begin
    L2(4, 14 - K * 3, 13, 14 - K * 3, cGrisF);
    L2(17, 14 - K * 3, 26, 14 - K * 3, cGrisF);
  End;
  L2(4, 14, 8, 14, cRouge);
End;

Procedure TdRender;
Var K, X, Y : LongInt;
Begin
  SurfSet(@Fb2, TdW, TdH);
  Fill(0, 0, TdW, TdH, cGris);
  X := 16;
  If TdIcon Then
  Begin
    Fill(14, 14, 82, 82, cBlanc);
    Bevel(13, 13, 82, 82, cGrisF, cBlanc);
    DrawIcon(16, 16);
    X := 100;
  End;
  For K := 0 To TdN - 1 Do
  Begin
    Y := 14 + K * 16;
    If (Length(TdL[K]) > 0) And (TdL[K][1] = '#') Then TextB(X, Y, Copy(TdL[K], 2, 80), cBleu)
    Else If (Length(TdL[K]) > 0) And (TdL[K][1] = '~') Then Text(X, Y, Copy(TdL[K], 2, 80), cGrisF)
    Else Text(X, Y, TdL[K], cNoir);
  End;
End;

Function TdProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Hps : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  TdProc := 0;
  Case Msg Of
    WM_PAINT :
      Begin
        Hps := WinBeginPaint(H, 0, 0);
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_PALEGRAY);
        TdRender;
        BlitFb2(Hps, TdW, TdH, Rc[3]);
        Dummy := WinEndPaint(Hps);
      End;
    WM_COMMAND :
      If (Lo16(Mp1) = ID_POK) Or (Lo16(Mp1) = ID_PCANCEL) Then PmDone(1);
    WM_CHAR : TdProc := PmDlgKey(H, Msg, Mp1, Mp2);
    WM_CLOSE : PmDone(2);
  Else
    TdProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

Procedure TdClear;
Begin
  TdN := 0; TdIcon := False;
End;

Procedure TdAdd(S : String);
Begin
  If TdN > 23 Then Exit;
  TdL[TdN] := S;
  Inc(TdN);
End;

Procedure TdShow(Title : String);
Var K, L, Fr, Cl, Bt, W, H : LongInt;
Begin
  If OsClient = 0 Then Exit;
  L := Length(Title) + 6;
  For K := 0 To TdN - 1 Do If Length(TdL[K]) > L Then L := Length(TdL[K]);
  W := L * 8 + 40;
  If TdIcon Then W := W + 84;
  If W < 320 Then W := 320;
  If W > 616 Then W := 616;
  W := (W + 3) And Not 3;
  TdW := W;
  TdH := TdN * 16 + 28;
  If TdIcon And (TdH < 96) Then TdH := 96;
  H := TdH + 44;
  DlgEnter;
  Fr := PmOpenBox('HISTTEXT', Title, W, H, Cl);
  If Fr <> 0 Then
  Begin
    Bt := MkButton(Cl, 'OK', (W - 96) Div 2, 10, 96, ID_POK, True);
    Dummy := PmModal(Fr, Bt);
  End;
  DlgLeave;
End;

{ --------------------------------------------------------------------- }
{ Sortie : fichier ou presse-papiers (texte, CSV, HTML)                 }
{ --------------------------------------------------------------------- }

Const
  Cp850Uni : Array[128..175] Of Word = (
    $00C7, $00FC, $00E9, $00E2, $00E4, $00E0, $00E5, $00E7, $00EA, $00EB, $00E8, $00EF,
    $00EE, $00EC, $00C4, $00C5, $00C9, $00E6, $00C6, $00F4, $00F6, $00F2, $00FB, $00F9,
    $00FF, $00D6, $00DC, $00F8, $00A3, $00D8, $00D7, $0192, $00E1, $00ED, $00F3, $00FA,
    $00F1, $00D1, $00AA, $00BA, $00BF, $00AE, $00AC, $00BD, $00BC, $00A1, $00AB, $00BB);
  FMT_TXT = 1; FMT_CSV = 2; FMT_HTM = 3;

Procedure OutS(S : String);
Var K : LongInt;
Begin
  If ExpMode = 1 Then
  Begin
    Write(ExpF, S);
    If IOResult <> 0 Then ExpOk := False;
  End
  Else
    For K := 1 To Length(S) Do
      If ClipN < SizeOf(ClipB) - 2 Then
      Begin
        ClipB[ClipN] := Ord(S[K]);
        Inc(ClipN);
      End
      Else ClipCut := True;
End;

Procedure OutNL;
Begin
  If ExpMode = 1 Then
  Begin
    WriteLn(ExpF);
    If IOResult <> 0 Then ExpOk := False;
  End
  Else OutS(#13#10);
End;

Procedure OutLn(S : String);
Begin
  OutS(S);
  OutNL;
End;

{ texte HTML : caracteres speciaux et accents en entites numeriques }
Function HtmlEsc(S : String) : String;
Var K : LongInt; R : String; C : Char;
Begin
  R := '';
  For K := 1 To Length(S) Do
  Begin
    C := S[K];
    If C = '<' Then R := R + '&lt;'
    Else If C = '>' Then R := R + '&gt;'
    Else If C = '&' Then R := R + '&amp;'
    Else If C = '"' Then R := R + '&quot;'
    Else If (Ord(C) >= 128) And (Ord(C) <= 175) Then R := R + '&#' + IStr(Cp850Uni[Ord(C)]) + ';'
    Else If Ord(C) > 175 Then R := R + '?'
    Else R := R + C;
    If Length(R) > 240 Then
    Begin
      OutS(R);
      R := '';
    End;
  End;
  HtmlEsc := R;
End;

Function CsvEsc(S : String) : String;
Var K : LongInt; R : String;
Begin
  R := '"';
  For K := 1 To Length(S) Do
  Begin
    If S[K] = '"' Then R := R + '""' Else R := R + S[K];
  End;
  CsvEsc := R + '"';
End;

{ bloc de texte complet (tous ses morceaux) dans le format F }
Procedure OutBlock(I, F : LongInt);
Var E, K : LongInt; S : String;
Begin
  E := TxEnd(I);
  If F = FMT_CSV Then OutS('"');
  For K := I To E - 1 Do
  Begin
    S := TxStr(K);
    If K > I Then OutS(' ');
    If F = FMT_HTM Then OutS(HtmlEsc(S))
    Else If F = FMT_CSV Then OutS(Copy(CsvEsc(S), 2, Length(CsvEsc(S)) - 2))
    Else OutS(S);
  End;
  If F = FMT_CSV Then OutS('"');
End;

{ une ligne d'un tableau : cellules C (Desc : indice du bloc de la
  derniere colonne, 0 si la cellule suffit) }
Var
  OCell : Array[0..MAXGC - 1] Of String;
  OWid : Array[0..MAXGC - 1] Of LongInt;
  ON1 : LongInt;

Procedure OutRow(F, Desc : LongInt; Head : Boolean);
Var C : LongInt;
Begin
  Case F Of
    FMT_TXT :
      Begin
        For C := 0 To ON1 - 1 Do
        Begin
          If (C = ON1 - 1) And (Desc > 0) Then OutBlock(Desc, F)
          Else If C = ON1 - 1 Then OutS(OCell[C])
          Else OutS(PadR(OCell[C], OWid[C]) + '  ');
        End;
        OutNL;
      End;
    FMT_CSV :
      Begin
        For C := 0 To ON1 - 1 Do
        Begin
          If C > 0 Then OutS(';');
          If (C = ON1 - 1) And (Desc > 0) Then OutBlock(Desc, F) Else OutS(CsvEsc(OCell[C]));
        End;
        OutNL;
      End;
    FMT_HTM :
      Begin
        OutS('<tr>');
        For C := 0 To ON1 - 1 Do
        Begin
          If Head Then OutS('<th>') Else OutS('<td>');
          If (C = ON1 - 1) And (Desc > 0) Then OutBlock(Desc, F) Else OutS(HtmlEsc(OCell[C]));
          If Head Then OutS('</th>') Else OutS('</td>');
        End;
        OutLn('</tr>');
      End;
  End;
End;

{ souligne du titre en texte }
Procedure OutUnder(F : LongInt; Title : String);
Var S : String; K : LongInt;
Begin
  If F <> FMT_TXT Then Exit;
  S := '';
  For K := 1 To MinI(Length(Title), 78) Do S := S + '=';
  OutLn(S);
End;

Procedure OutBegin(F : LongInt; Title : String);
Begin
  Case F Of
    FMT_TXT :
      Begin
        OutLn(Title);
        OutUnder(F, Title);
      End;
    FMT_HTM :
      Begin
        OutLn('<!DOCTYPE html>');
        OutLn('<html lang="fr"><head><meta charset="utf-8">');
        OutS('<title>'); OutS(HtmlEsc(Title)); OutLn('</title>');
        OutLn('<style>body{font-family:sans-serif}table{border-collapse:collapse}td,th{border:1px solid #888;padding:2px 6px;vertical-align:top}th{background:#ccc}</style>');
        OutLn('</head><body>');
        OutS('<h1>'); OutS(HtmlEsc(Title)); OutLn('</h1>');
      End;
  End;
End;

Procedure OutEnd(F : LongInt);
Begin
  Case F Of
    FMT_TXT :
      Begin
        OutNL;
        OutLn('Source : https://www.gladir.com/SCIENCE/HISTOIRE/ (Histoire pour OS2-Zero)');
      End;
    FMT_HTM :
      Begin
        OutLn('<p><small>Source : <a href="https://www.gladir.com/SCIENCE/HISTOIRE/index.htm">gladir.com, Science &gt; Histoire</a> (Histoire pour OS2-Zero)</small></p>');
        OutLn('</body></html>');
      End;
  End;
End;

{ --------------------------------------------------------------------- }
{ Resultats de recherche (liste dessinee, sections, Details)            }
{ --------------------------------------------------------------------- }

Const
  RSW = 616; RSH = 332; RSLT = 44; RSNV = 17;

Type
  TRsSave = Record
    N, NH, Count, Top, Sel : LongInt;
    Kind : Array[0..MAXRES - 1] Of Byte;
    Idx, Aux : Array[0..MAXRES - 1] Of Integer;
    Head : Array[0..15] Of String[80];
    Title : String[80];
  End;

Var
  RsTop, RsSel, RsDepth : LongInt;
  RsCl, RsFr, RsCapt, RsCaptOff : LongInt;
  RsStk : Array[0..2] Of TRsSave;
  RsFiltered : Boolean;     { Filtrer le tableau demande }

Procedure RsPush;
Var K : LongInt;
Begin
  If RsDepth > 2 Then Exit;
  With RsStk[RsDepth] Do
  Begin
    N := RsN; NH := RsNH; Count := RsCount; Top := RsTop; Sel := RsSel; Title := RsTitle;
    For K := 0 To RsN - 1 Do
    Begin
      Kind[K] := RsKind[K]; Idx[K] := RsIdx[K]; Aux[K] := RsAux[K];
    End;
    For K := 0 To 15 Do Head[K] := RsHead[K];
  End;
End;

Procedure RsPop;
Var K : LongInt;
Begin
  If RsDepth > 2 Then Exit;
  With RsStk[RsDepth] Do
  Begin
    RsN := N; RsNH := NH; RsCount := Count; RsTop := Top; RsSel := Sel; RsTitle := Title;
    For K := 0 To RsN - 1 Do
    Begin
      RsKind[K] := Kind[K]; RsIdx[K] := Idx[K]; RsAux[K] := Aux[K];
    End;
    For K := 0 To 15 Do RsHead[K] := Head[K];
  End;
End;

Procedure RsRender;
Var R, K, Y, Fg, C, X, W : LongInt; S : String;
Const RX : Array[0..2] Of LongInt = (1, 89, 265);
Begin
  SurfSet(@Fb2, RSW, RSH);
  Fill(0, 0, RSW, RSH, cGris);
  TextB(8, 4, Clip(RsTitle, RSW - 200), cBleu);
  If RsCount = 1 Then S := '1 r'#130'sultat' Else S := IStr(RsCount) + ' r'#130'sultats';
  TextR(RSW - 180, 4, 172, S, cNoir);
  Fill(0, 24, RSW, RSLT + RSNV * 16 + 1, cBlanc);
  For C := 0 To 2 Do
  Begin
    X := RX[C];
    If C = 2 Then W := RSW - SBW - 1 - X Else W := RX[C + 1] - X;
    Fill(X, 24, X + W, RSLT - 1, cGris);
    Bevel(X, 24, X + W - 1, RSLT - 1, cBlanc, cGrisF);
    Case C Of
      0 : S := 'Date';
      1 : S := 'Lieu ou pays';
    Else S := 'Description';
    End;
    TextB(X + 5, 26, S, cNoir);
  End;
  For R := 0 To RSNV - 1 Do
  Begin
    K := RsTop + R;
    If K >= RsN Then Break;
    Y := RSLT + R * 16;
    Fg := cNoir;
    If RsKind[K] = 0 Then
    Begin
      Fill(1, Y, RSW - SBW - 1, Y + 16, cGris);
      HLine(1, RSW - SBW - 2, Y + 15, cGrisF);
      TextB(6, Y, Clip(RsHead[RsIdx[K]], RSW - 40), cBleu);
      If K = RsSel Then Frame(1, Y, RSW - SBW - 2, Y + 15, cBleu);
      Continue;
    End;
    If RsKind[K] = 5 Then
    Begin
      Text(RX[1] + 4, Y, RsCell(K, 0), cGrisF);
      Continue;
    End;
    If K = RsSel Then
    Begin
      Fill(1, Y, RSW - SBW - 1, Y + 16, cBleu);
      Fg := cBlanc;
    End;
    For C := 0 To 2 Do
    Begin
      X := RX[C];
      If C = 2 Then W := RSW - SBW - 1 - X Else W := RX[C + 1] - X;
      TextC(X + 4, Y, W - 8, RsCell(K, C), Fg);
    End;
  End;
  If RsN = 0 Then TextM(0, RSLT + 40, RSW - SBW, '(aucun r'#130'sultat)', cGrisF);
  Frame(0, 24, RSW - 1, RSLT + RSNV * 16 + 1, cGrisF);
  SbDraw(RSW - SBW - 1, 25, RSLT + RSNV * 16 + 1, RsTop, MaxI(0, RsN - RSNV), RSNV);
End;

Procedure RsInval;
Begin
  If RsCl <> 0 Then Dummy := WinInvalidateRect(RsCl, 0, 0);
End;

Procedure RsEnsure;
Begin
  If RsSel < 0 Then RsSel := 0;
  If RsSel >= RsN Then RsSel := RsN - 1;
  If RsSel < RsTop Then RsTop := RsSel;
  If RsSel >= RsTop + RSNV Then RsTop := RsSel - RSNV + 1;
  If RsTop > RsN - RSNV Then RsTop := RsN - RSNV;
  If RsTop < 0 Then RsTop := 0;
End;

{ ligne suivante qui est un resultat (Dir : 1 ou -1) }
Procedure RsMove(Dir, Count : LongInt);
Var K, N : LongInt;
Begin
  K := RsSel; N := 0;
  While N < Count Do
  Begin
    K := K + Dir;
    If (K < 0) Or (K >= RsN) Then Break;
    If (RsKind[K] >= 1) And (RsKind[K] <= 4) Then
    Begin
      RsSel := K;
      Inc(N);
    End
    Else If Count > 1 Then Inc(N);
  End;
  RsEnsure;
  RsInval;
End;

Procedure DetailsFromResults; Forward;

Function RsProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Hps, X, Y, K, Hh, P : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  RsProc := 0;
  Dummy := WinQueryWindowRect(H, LongInt(@Rc));
  Hh := Rc[3];
  Case Msg Of
    WM_PAINT :
      Begin
        Hps := WinBeginPaint(H, 0, 0);
        Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_PALEGRAY);
        RsRender;
        BlitFb2(Hps, RSW, RSH, Hh);
        Dummy := WinEndPaint(Hps);
      End;
    WM_BUTTON1DOWN, WM_BUTTON1DBLCLK :
      Begin
        Dummy := WinSetFocus(HWND_DESKTOP, H);
        X := SLo(Mp1); Y := Hh - 1 - SHi(Mp1);
        If (X >= RSW - SBW - 1) And (Y >= 25) And (Y < RSLT + RSNV * 16 + 1) Then
        Begin
          K := SbHit(Y, 25, RSLT + RSNV * 16 + 1, RsTop, MaxI(0, RsN - RSNV), RSNV, P);
          Case K Of
            1 : Dec(RsTop);
            2 : Inc(RsTop);
            3 : RsTop := RsTop - RSNV;
            4 : RsTop := RsTop + RSNV;
            5 : Begin RsCapt := 1; RsCaptOff := P; Dummy := WinSetCapture(HWND_DESKTOP, H); End;
          End;
          If RsTop > RsN - RSNV Then RsTop := RsN - RSNV;
          If RsTop < 0 Then RsTop := 0;
          RsInval;
        End
        Else If (Y >= RSLT) And (Y < RSLT + RSNV * 16) Then
        Begin
          K := RsTop + (Y - RSLT) Div 16;
          If (K < RsN) And (RsKind[K] >= 1) And (RsKind[K] <= 4) Then
          Begin
            RsSel := K;
            RsInval;
            If Msg = WM_BUTTON1DBLCLK Then DetailsFromResults;
          End;
        End;
        RsProc := 1;
      End;
    WM_MOUSEMOVE :
      Begin
        If RsCapt <> 0 Then
        Begin
          Y := Hh - 1 - SHi(Mp1);
          K := SbTrack(Y, 25, RSLT + RSNV * 16 + 1, MaxI(0, RsN - RSNV), RSNV, RsCaptOff);
          If K <> RsTop Then
          Begin
            RsTop := K;
            RsInval;
          End;
        End;
        RsProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
      End;
    WM_BUTTON1UP :
      Begin
        If RsCapt <> 0 Then
        Begin
          RsCapt := 0;
          Dummy := WinSetCapture(HWND_DESKTOP, 0);
        End;
        RsProc := 1;
      End;
    WM_VSCROLL :
      Begin
        Case Hi16(Mp2) Of
          SB_LINEUP : RsTop := RsTop - 3;
          SB_LINEDOWN : RsTop := RsTop + 3;
          SB_PAGEUP : RsTop := RsTop - RSNV;
          SB_PAGEDOWN : RsTop := RsTop + RSNV;
        End;
        If RsTop > RsN - RSNV Then RsTop := RsN - RSNV;
        If RsTop < 0 Then RsTop := 0;
        RsInval;
      End;
    WM_COMMAND :
      Begin
        K := Lo16(Mp1);
        If K = ID_PCANCEL Then PmDone(2)
        Else If K = 11 Then DetailsFromResults
        Else If K = 12 Then
        Begin
          RsFiltered := True;
          PmDone(1);
        End
        Else If K = 13 Then PmDone(3)
        Else If K = 14 Then PmDone(4);
      End;
    WM_CHAR :
      Begin
        K := VKey(Mp1, Mp2);
        RsProc := 1;
        Case K Of
          VK_UP : RsMove(-1, 1);
          VK_DOWN : RsMove(1, 1);
          VK_PAGEUP : RsMove(-1, RSNV - 1);
          VK_PAGEDOWN : RsMove(1, RSNV - 1);
          VK_HOME : Begin RsSel := 0; RsMove(1, 1); End;
          VK_END : Begin RsSel := RsN - 1; RsMove(-1, 0); RsEnsure; RsInval; End;
          VK_ENTER, VK_NEWLINE : DetailsFromResults;
          VK_ESC : PmDone(2);
        Else RsProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
        End;
      End;
    WM_CLOSE : PmDone(2);
  Else
    RsProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

Procedure CopyResults; Forward;
Procedure ExportResults; Forward;

{ boite des resultats : 0 fermee, 1 "Filtrer le tableau", 5 ouvrir la
  page du resultat choisi (RsSel) }
Function RsShow : LongInt;
Var Fr, Cl, R, K, Hh, SvCl, SvFr, B : LongInt; HasDates : Boolean;
Begin
  RsShow := 0;
  If OsClient = 0 Then Exit;
  Inc(RsDepth);
  SvCl := RsCl; SvFr := RsFr;
  RsTop := 0; RsSel := -1; RsCapt := 0;
  RsMove(1, 1);
  If RsSel < 0 Then RsSel := 0;
  RsTop := 0;
  RsEnsure;
  HasDates := False;
  For K := 0 To RsN - 1 Do If RsKind[K] = 1 Then HasDates := True;
  Hh := RSH + 48;
  R := 2;
  DlgEnter;
  Repeat
    Fr := PmOpenBox('HISTRES', 'R'#130'sultats de la recherche', RSW, Hh, Cl);
    If Fr = 0 Then Break;
    RsCl := Cl; RsFr := Fr;
    RsFiltered := False;
    Dummy := MkButton(Cl, 'D'#130'tails', 8, 10, 96, 11, False);
    B := MkButton(Cl, 'Filtrer le tableau', 112, 10, 160, 12, False);
    If (Not HasDates) Or (RsDepth > 1) Then Dummy := WinEnableWindow(B, 0);
    Dummy := MkButton(Cl, 'Copier', 280, 10, 96, 13, False);
    Dummy := MkButton(Cl, 'Exporter...', 384, 10, 112, 14, False);
    B := MkButton(Cl, 'Fermer', RSW - 108, 10, 100, ID_PCANCEL, True);
    R := PmModal(Fr, Cl);
    RsCl := SvCl; RsFr := SvFr;
    If R = 3 Then CopyResults;
    If R = 4 Then ExportResults;
  Until (R <> 3) And (R <> 4);
  DlgLeave;
  Dec(RsDepth);
  If (R = 1) And RsFiltered Then RsShow := 1
  Else If R = 5 Then RsShow := 5;
End;

{ --------------------------------------------------------------------- }
{ Details d'un evenement, d'un amiral ou d'un vice-roi                  }
{ --------------------------------------------------------------------- }

Const
  DTW = 568; DTH = 316;

Var
  DtDs, DtPos, DtN : LongInt;
  DtList : Array[0..MAXRES - 1] Of Integer;
  DtCl : LongInt;

Procedure DtField(Y : LongInt; Lab, Val : String);
Begin
  Text(14, Y, Lab, cGrisF);
  TextC(150, Y, DTW - 164, Val, cNoir);
End;

{ evenement precede ou suivi (ordre chronologique du dictionnaire) }
Function DtNeighbor(I : LongInt) : String;
Begin
  If (I < 1) Or (I > ND) Then DtNeighbor := '(aucun)'
  Else DtNeighbor := DDat[I] + ' ' + LocN[DLoc[I]] + ' : ' + TxHead(DTx[I], 120);
End;

{ vice-roi precedent ou suivant du meme pays (par annee de debut) }
Function VrNext(I, Dir : LongInt) : LongInt;
Var K, Best : LongInt;
Begin
  Best := 0;
  For K := 1 To NVR Do
    If (K <> I) And (VGrp[K] = VGrp[I]) And (VY1[K] > 0) And (VY1[I] > 0) Then
    Begin
      If (Dir > 0) And ((VY1[K] > VY1[I]) Or ((VY1[K] = VY1[I]) And (K > I))) Then
      Begin
        If (Best = 0) Or (VY1[K] < VY1[Best]) Then Best := K;
      End
      Else If (Dir < 0) And ((VY1[K] < VY1[I]) Or ((VY1[K] = VY1[I]) And (K < I))) Then
      Begin
        If (Best = 0) Or (VY1[K] > VY1[Best]) Then Best := K;
      End;
    End;
  VrNext := Best;
End;

Procedure DtRender;
Var I, Y, K, N, M, Ds, Yr : LongInt; S : String;
Begin
  SurfSet(@Fb2, DTW, DTH);
  Fill(0, 0, DTW, DTH, cGris);
  Ds := DtDs;
  I := DtList[DtPos];
  Case Ds Of
    DS_DATES :
      Begin
        TextB(14, 8, Clip(DDat[I] + ' - ' + LocN[DLoc[I]], DTW - 28), cBleu);
        S := DDat[I];
        If DY2[I] > DY1[I] Then S := S + ' (de ' + IStr(DY1[I]) + ' '#133' ' + IStr(DY2[I]) + ')';
        DtField(32, 'Date :', S);
        DtField(48, 'Emplacement :', LocN[DLoc[I]]);
        S := CtN[DCt1(I)];
        If DCt2(I) > 0 Then S := S + ', ' + CtN[DCt2(I)];
        DtField(64, 'Pays ou zone :', S);
        DtField(80, 'R'#130'gion :', RgN[DReg(I)]);
        DtField(96, 'Si'#138'cle :', CentName(CentOf(DY1[I])));
      End;
    DS_ADM :
      Begin
        TextB(14, 8, Clip('Amiral : ' + AName[I], DTW - 28), cBleu);
        DtField(32, 'Dates (vie) :', ADat[I]);
        If AApx[I] = 0 Then DtField(48, 'Long'#130'vit'#130' :', IStr(AY2[I] - AY1[I]) + ' ans')
        Else DtField(48, 'Long'#130'vit'#130' :', 'inconnue (dates au si'#138'cle pr'#138's)');
        DtField(64, 'Pays :', APays[I]);
        DtField(80, 'R'#130'gion :', RgN[CtR[ACt[I]]]);
        N := 0; S := '';
        For K := 1 To NADM Do
          If (K <> I) And (AApx[K] = 0) And (AApx[I] = 0) And (AY1[K] <= AY2[I]) And (AY2[K] >= AY1[I]) Then
          Begin
            Inc(N);
            If Length(S) < 60 Then
            Begin
              If S <> '' Then S := S + ', ';
              S := S + AName[K];
            End;
          End;
        If N = 0 Then S := '(aucun)'
        Else S := IStr(N) + ' : ' + S;
        DtField(96, 'Contemporains :', S);
      End;
    DS_VR :
      Begin
        TextB(14, 8, Clip('Vice-roi : ' + VName[I], DTW - 28), cBleu);
        S := VDat[I];
        If VY1[I] > 0 Then S := S + ' (' + IStr(VrDur(I)) + ' ans)' Else S := S + ' (dates inconnues)';
        DtField(32, 'Mandat :', S);
        DtField(48, 'Pays :', VPays[I]);
        K := VrNext(I, -1);
        If K > 0 Then DtField(64, 'Pr'#130'd'#130'cesseur :', VName[K] + ' (' + VDat[K] + ')')
        Else DtField(64, 'Pr'#130'd'#130'cesseur :', '(aucun dans la liste)');
        K := VrNext(I, 1);
        If K > 0 Then DtField(80, 'Successeur :', VName[K] + ' (' + VDat[K] + ')')
        Else DtField(80, 'Successeur :', '(aucun dans la liste)');
        N := 0;
        For K := 1 To NVR Do If (K <> I) And (VName[K] = VName[I]) Then Inc(N);
        If N = 0 Then DtField(96, 'Autres mandats :', '(aucun)')
        Else DtField(96, 'Autres mandats :', IStr(N) + ' dans la liste');
      End;
  End;
  HLine(14, DTW - 14, 26, cGrisF);
  HLine(14, DTW - 14, 27, cBlanc);
  Text(14, 116, 'Description :', cGrisF);
  Fill(14, 134, DTW - 14, 134 + 5 * 16 + 6, cBlanc);
  Bevel(13, 133, DTW - 14, 134 + 5 * 16 + 6, cGrisF, cBlanc);
  WrapBlock(RecTx(Ds, I), (DTW - 40) Div 8, 5);
  For K := 0 To WrN - 1 Do Text(20, 137 + K * 16, WrS[K], cNoir);
  Y := 230;
  If Ds = DS_DATES Then
  Begin
    DtField(Y, 'Avant :', DtNeighbor(I - 1));
    DtField(Y + 16, 'Apr'#138's :', DtNeighbor(I + 1));
    Yr := DY1[I];
    N := 0;
    For K := 1 To ND Do If (K <> I) And (DY1[K] = Yr) Then Inc(N);
    S := IStr(N) + ' autre(s) date(s), ' + IStr(CountRecs(DS_VR, Yr, Yr)) + ' vice-roi(s), ' +
         IStr(CountRecs(DS_ADM, Yr, Yr)) + ' amiral(aux)';
    DtField(Y + 32, 'En ' + IStr(Yr) + ' :', S);
  End
  Else
  Begin
    If RecY1(Ds, I) > 0 Then
    Begin
      N := CountDates(RecY1(Ds, I), RecY2(Ds, I));
      DtField(Y, 'Dictionnaire :', IStr(N) + ' '#130'v'#130'nement(s) de ' + IStr(RecY1(Ds, I)) + ' '#133' ' + IStr(RecY2(Ds, I)));
    End
    Else DtField(Y, 'Dictionnaire :', '(p'#130'riode inconnue)');
    If Ds = DS_ADM Then M := DS_ADM Else M := DS_VR;
    DtField(Y + 16, 'Groupe :', GrpName(M, RecGrp(M, I)) + ' (' + IStr(CountGrp(M, RecGrp(M, I))) + ' dans la liste)');
  End;
  S := DsName(Ds) + ' : fiche ' + IStr(DtPos + 1) + ' sur ' + IStr(DtN);
  Text(14, DTH - 20, Clip(S, DTW - 28), cGrisF);
End;

Procedure CopyRecord(Ds, I : LongInt); Forward;
Procedure DtEvents;  Forward;

Function DtProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Hps, K : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  DtProc := 0;
  Case Msg Of
    WM_PAINT :
      Begin
        Hps := WinBeginPaint(H, 0, 0);
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_PALEGRAY);
        DtRender;
        BlitFb2(Hps, DTW, DTH, Rc[3]);
        Dummy := WinEndPaint(Hps);
      End;
    WM_COMMAND :
      Begin
        K := Lo16(Mp1);
        Case K Of
          21 : If DtPos > 0 Then Begin Dec(DtPos); Dummy := WinInvalidateRect(H, 0, 0); End;
          22 : If DtPos < DtN - 1 Then Begin Inc(DtPos); Dummy := WinInvalidateRect(H, 0, 0); End;
          23 : CopyRecord(DtDs, DtList[DtPos]);
          24 : DtEvents;
          ID_POK, ID_PCANCEL : PmDone(1);
        End;
      End;
    WM_CHAR :
      Begin
        K := VKey(Mp1, Mp2);
        If (K = VK_LEFT) Or (K = VK_UP) Or (K = VK_PAGEUP) Then
        Begin
          Dummy := WinSendMsg(H, WM_COMMAND, 21, 0);
          DtProc := 1;
        End
        Else If (K = VK_RIGHT) Or (K = VK_DOWN) Or (K = VK_PAGEDOWN) Then
        Begin
          Dummy := WinSendMsg(H, WM_COMMAND, 22, 0);
          DtProc := 1;
        End
        Else DtProc := PmDlgKey(H, Msg, Mp1, Mp2);
      End;
    WM_CLOSE : PmDone(2);
  Else
    DtProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

{ boite Details : L (N entrees) est la liste parcourue par Precedent et
  Suivant, P la fiche montree }
Procedure DtShowList(Ds : LongInt; Var L : Array Of Integer; N, P : LongInt);
Var Fr, Cl, K, SvDs, SvPos, SvN, SvCl, B, Hh : LongInt; Sv : Array[0..MAXRES - 1] Of Integer; T : String;
Begin
  If (OsClient = 0) Or (N <= 0) Then Exit;
  SvDs := DtDs; SvPos := DtPos; SvN := DtN; SvCl := DtCl;
  For K := 0 To DtN - 1 Do Sv[K] := DtList[K];
  DtDs := Ds; DtN := MinI(N, MAXRES);
  For K := 0 To DtN - 1 Do DtList[K] := L[K];
  DtPos := MaxI(0, MinI(P, DtN - 1));
  Case Ds Of
    DS_DATES : T := 'D'#130'tails de l'''#130'v'#130'nement';
    DS_ADM : T := 'D'#130'tails de l''amiral';
  Else T := 'D'#130'tails du vice-roi';
  End;
  Hh := DTH + 46;
  DlgEnter;
  Fr := PmOpenBox('HISTDET', T, DTW, Hh, Cl);
  If Fr <> 0 Then
  Begin
    DtCl := Cl;
    Dummy := MkButton(Cl, '< Pr'#130'c'#130'dent', 6, 10, 104, 21, False);
    Dummy := MkButton(Cl, 'Suivant >', 114, 10, 96, 22, False);
    Dummy := MkButton(Cl, 'Copier', 214, 10, 80, 23, False);
    If Ds = DS_DATES Then T := 'Que s''est-il pass'#130'...' Else T := #144'v'#130'nements...';
    B := MkButton(Cl, T, 298, 10, 176, 24, False);
    If RsDepth >= 2 Then Dummy := WinEnableWindow(B, 0);
    B := MkButton(Cl, 'Fermer', DTW - 88, 10, 82, ID_POK, True);
    Dummy := PmModal(Fr, B);
  End;
  DlgLeave;
  DtDs := SvDs; DtPos := SvPos; DtN := SvN; DtCl := SvCl;
  For K := 0 To DtN - 1 Do DtList[K] := Sv[K];
End;

Procedure DtShowOne(Ds, I : LongInt);
Var L : Array[0..0] Of Integer;
Begin
  L[0] := I;
  DtShowList(Ds, L, 1, 0);
End;

{ Details depuis la boite des resultats : liste des resultats du meme
  genre }
Procedure DetailsFromResults;
Var K, N, P, Kd : LongInt; L : Array[0..MAXRES - 1] Of Integer;
Begin
  If (RsSel < 0) Or (RsSel >= RsN) Then Exit;
  Kd := RsKind[RsSel];
  If (Kd < 1) Or (Kd > 4) Then Exit;
  If Kd = 4 Then
  Begin
    { page : ouverte dans la fenetre principale a la fin }
    PmDone(5);
    Exit;
  End;
  N := 0; P := 0;
  For K := 0 To RsN - 1 Do
    If RsKind[K] = Kd Then
    Begin
      If K = RsSel Then P := N;
      L[N] := RsIdx[K];
      Inc(N);
    End;
  DtShowList(Kd, L, N, P);
End;

{ --------------------------------------------------------------------- }
{ Ecriture des vues (texte, CSV, HTML) : fichier ou presse-papiers      }
{ --------------------------------------------------------------------- }

Procedure OutDash(N : LongInt);
Var S : String; K : LongInt;
Begin
  S := '';
  For K := 1 To MinI(N, 200) Do S := S + '-';
  OutLn(S);
End;

Procedure OutPara(F : LongInt; S : String);
Begin
  Case F Of
    FMT_TXT : OutLn(S);
    FMT_HTM :
      Begin
        OutS('<p>');
        OutS(HtmlEsc(S));
        OutLn('</p>');
      End;
  End;
End;

{ largeurs des colonnes en texte (caracteres) }
Procedure SetWid(Ds : LongInt);
Begin
  Case Ds Of
    DS_DATES : Begin OWid[0] := 10; OWid[1] := 30; End;
    DS_ADM : Begin OWid[0] := 36; OWid[1] := 12; OWid[2] := 22; End;
  Else Begin OWid[0] := 44; OWid[1] := 10; OWid[2] := 24; End;
  End;
End;

{ fiche complete d'un enregistrement (texte) }
Procedure WriteRecord(Ds, I : LongInt);
Begin
  Case Ds Of
    DS_DATES :
      Begin
        OutLn('Date : ' + DDat[I]);
        OutLn('Emplacement : ' + LocN[DLoc[I]]);
        OutLn('R'#130'gion : ' + RgN[DReg(I)]);
        OutLn('Si'#138'cle : ' + CentName(CentOf(DY1[I])));
      End;
    DS_ADM :
      Begin
        OutLn('Amiral : ' + AName[I]);
        OutLn('Dates : ' + ADat[I]);
        OutLn('Pays : ' + APays[I]);
      End;
  Else
    Begin
      OutLn('Vice-roi : ' + VName[I]);
      OutLn('Mandat : ' + VDat[I]);
      OutLn('Pays : ' + VPays[I]);
    End;
  End;
  OutS('Description : ');
  OutBlock(RecTx(Ds, I), FMT_TXT);
  OutNL;
End;

{ tableau de la vue courante (lignes filtrees et triees) }
Procedure WriteTable(F : LongInt);
Var Ds, K, C, I, W : LongInt; S : String;
Begin
  Ds := Vw[CurV].Par;
  OutBegin(F, 'Histoire - ' + DsName(Ds));
  S := FilterText(Vw[CurV]);
  If S <> '' Then S := 'Filtre : ' + S Else S := 'Toutes les entr'#130'es';
  S := S + ' (' + IStr(NRows) + ' sur ' + IStr(DsCount(Ds)) + ')';
  If F = FMT_TXT Then
  Begin
    OutLn(S);
    OutNL;
  End
  Else If F = FMT_HTM Then
  Begin
    OutPara(F, S);
    OutLn('<table>');
  End;
  ON1 := NCols(Ds);
  SetWid(Ds);
  For C := 0 To ON1 - 1 Do OCell[C] := ColHead(Ds, C);
  OutRow(F, 0, True);
  If F = FMT_TXT Then
  Begin
    W := 12;
    For C := 0 To ON1 - 2 Do W := W + OWid[C] + 2;
    OutDash(W);
  End;
  For K := 0 To NRows - 1 Do
  Begin
    I := Rows[K];
    For C := 0 To ON1 - 2 Do OCell[C] := Cell(Ds, I, C);
    OutRow(F, RecTx(Ds, I), False);
  End;
  If F = FMT_HTM Then OutLn('</table>');
  OutEnd(F);
End;

{ tableau statistique (G*) ; Only : -1 tout, sinon une seule ligne }
Procedure WriteGrid(F, Only : LongInt);
Var Map : Array[0..MAXGC - 1] Of LongInt; C, N, R, W : LongInt;
Begin
  N := 0;
  For C := 0 To GC - 1 Do
    If C <> GBarCol Then
    Begin
      Map[N] := C;
      Inc(N);
    End;
  ON1 := N;
  W := 0;
  For C := 0 To N - 1 Do
  Begin
    OCell[C] := GHead[Map[C]];
    If GW[Map[C]] > 0 Then OWid[C] := GW[Map[C]] Else OWid[C] := 24;
    W := W + OWid[C] + 2;
  End;
  If Only < 0 Then OutBegin(F, 'Histoire - ' + GTitle);
  If F = FMT_HTM Then OutLn('<table>');
  OutRow(F, 0, True);
  If F = FMT_TXT Then OutDash(W);
  For R := 0 To GN - 1 Do
    If (Only < 0) Or (R = Only) Then
    Begin
      If GSty[R] = 2 Then
      Begin
        Case F Of
          FMT_TXT :
            Begin
              If Only < 0 Then OutNL;
              OutLn('[' + GCell(R, 0) + ']');
            End;
          FMT_CSV : OutLn(CsvEsc(GCell(R, 0)));
          FMT_HTM :
            Begin
              OutS('<tr><th colspan="' + IStr(N) + '">');
              OutS(HtmlEsc(GCell(R, 0)));
              OutLn('</th></tr>');
            End;
        End;
      End
      Else
      Begin
        For C := 0 To N - 1 Do OCell[C] := GCell(R, Map[C]);
        OutRow(F, 0, False);
      End;
    End;
  If F = FMT_HTM Then OutLn('</table>');
  If (Only < 0) And (GNote <> '') And (F <> FMT_CSV) Then
  Begin
    If F = FMT_TXT Then OutNL;
    OutPara(F, GNote);
  End;
  If Only < 0 Then OutEnd(F);
End;

{ page des bases ou de l'aide }
Procedure WritePage(F, Pg : LongInt);
Var K, I, E, J : LongInt; Tg : Char; InList : Boolean; S : String;
Begin
  OutBegin(F, 'Histoire - ' + TxStr(PgFirst[Pg]));
  If F = FMT_TXT Then
  Begin
    { texte replie a 76 colonnes, comme a l'ecran }
    LayoutPage(Pg, 76 * 8);
    For K := 0 To LyN - 1 Do
    Begin
      S := '';
      For J := 1 To LyX[K] Div 8 Do S := S + ' ';
      If LyBul[K] = 1 Then S := Copy(S, 1, Length(S) - 2) + '- '
      Else If LyBul[K] = 2 Then S := Copy(S, 1, Length(S) - 2) + '* ';
      OutLn(S + LyS[K]);
      If (LyKind[K] = 2) And ((K + 1 >= LyN) Or (LyKind[K + 1] <> 2)) Then OutDash(Length(LyS[K]));
    End;
    LyN := 0;
    If Vw[CurV].Kind = VK_PAGE Then LayoutPage(Vw[CurV].Par, CW - SBW - 40);
  End
  Else
  Begin
    If F = FMT_CSV Then OutLn('"Type";"Texte"');
    I := PgFirst[Pg]; E := PgFirst[Pg + 1];
    InList := False;
    While I < E Do
    Begin
      Tg := TxTag(I);
      If F = FMT_CSV Then
      Begin
        Case Tg Of
          'T' : S := 'Titre';
          'S' : S := 'Sous-titre';
          'A' : S := 'Puce';
          'B' : S := 'Puce 2';
          'N' : S := 'Note';
        Else S := 'Paragraphe';
        End;
        OutS(CsvEsc(S) + ';');
        OutBlock(I, F);
        OutNL;
      End
      Else
      Begin
        If ((Tg = 'A') Or (Tg = 'B')) And Not InList Then
        Begin
          OutLn('<ul>');
          InList := True;
        End
        Else If (Tg <> 'A') And (Tg <> 'B') And InList Then
        Begin
          OutLn('</ul>');
          InList := False;
        End;
        Case Tg Of
          'T' : OutS('<h2>');
          'S' : OutS('<h3>');
          'A' : OutS('<li>');
          'B' : OutS('<li style="margin-left:2em">');
          'N' : OutS('<p><small>');
        Else OutS('<p>');
        End;
        OutBlock(I, F);
        Case Tg Of
          'T' : OutLn('</h2>');
          'S' : OutLn('</h3>');
          'A', 'B' : OutLn('</li>');
          'N' : OutLn('</small></p>');
        Else OutLn('</p>');
        End;
      End;
      I := TxEnd(I);
    End;
    If InList Then OutLn('</ul>');
  End;
  OutEnd(F);
End;

{ donnees du graphique courant dans le tableau G* }
Procedure ChartGrid;
Var U, B, B1, B2, R, I, N, A, Z, K, S, NS, Cum, T, Mx : LongInt; Ln : String; Ds : LongInt;
    Cnt : Array[0..NCTRY] Of LongInt; Ser : Array[1..4] Of LongInt; Used : Array[0..NCTRY] Of Boolean;
Begin
  U := Vw[CurV].UnitK;
  Case Vw[CurV].Par Of
    CH_HIST :
      Begin
        GReset(ViewTitle(CurV) + ' (Dictionnaire des dates)');
        GCol('P'#130'riode', 24, 0);
        GCol(#144'v'#130'nements', 10, 1);
        If Vw[CurV].Opt <> 0 Then For R := 1 To NREG Do GCol(RgS[R], 13, 1);
        B1 := BinOf(YMIN, U); B2 := BinOf(YMAX, U);
        For B := B1 To B2 Do
        Begin
          BinYears(B, U, A, Z);
          N := CountDates(A, Z);
          Ln := BinLong(B, U) + '|' + IStr(N);
          If Vw[CurV].Opt <> 0 Then
            For R := 1 To NREG Do
            Begin
              K := 0;
              For I := 1 To ND Do If (DReg(I) = R) And (DY1[I] >= A) And (DY1[I] <= Z) Then Inc(K);
              Ln := Ln + '|' + IStr(K);
            End;
          GAdd(Ln, 0, N);
        End;
        GAdd('Total|' + IStr(ND), 1, 0);
      End;
    CH_CMP :
      Begin
        If U > 1 Then U := 0;
        GReset('Comparaison par ' + UnitName[U] + ' (Dictionnaire des dates)');
        GCol('P'#130'riode', 24, 0);
        NS := 0;
        For S := 1 To 4 Do
          If CmpSer[S] > 0 Then
          Begin
            Inc(NS);
            Ser[NS] := CmpSer[S];
            GCol(Copy(SerName(CmpSer[S]), 1, 24), 14, 1);
          End;
        B1 := BinOf(YMIN, U); B2 := BinOf(YMAX, U);
        For B := B1 To B2 Do
        Begin
          BinYears(B, U, A, Z);
          Ln := BinLong(B, U);
          For S := 1 To NS Do
          Begin
            K := 0;
            For I := 1 To ND Do If (DY1[I] >= A) And (DY1[I] <= Z) And DInSer(I, Ser[S]) Then Inc(K);
            Ln := Ln + '|' + IStr(K);
          End;
          GAdd(Ln, 0, 0);
        End;
      End;
    CH_PIE :
      Begin
        For K := 0 To NCTRY Do
        Begin
          Cnt[K] := 0;
          Used[K] := False;
        End;
        If Vw[CurV].Opt = 0 Then
        Begin
          GReset('R'#130'partition des '#130'v'#130'nements par r'#130'gion');
          GCol('R'#130'gion', 30, 0);
          For I := 1 To ND Do Inc(Cnt[DReg(I)]);
          N := NREG;
        End
        Else
        Begin
          GReset('R'#130'partition des '#130'v'#130'nements par pays');
          GCol('Pays ou zone', 30, 0);
          For I := 1 To ND Do Inc(Cnt[DCt1(I)]);
          N := NCTRY;
        End;
        GCol('Nombre', 8, 1);
        GCol('Part', 0, 1);
        { ordre decroissant }
        Repeat
          Mx := -1; T := 0;
          For K := 1 To N Do
            If (Not Used[K]) And (Cnt[K] > Mx) Then
            Begin
              Mx := Cnt[K];
              T := K;
            End;
          If (T > 0) And (Mx > 0) Then
          Begin
            Used[T] := True;
            If Vw[CurV].Opt = 0 Then Ln := RgN[T] Else Ln := CtN[T];
            GAdd(Ln + '|' + IStr(Mx) + '|' + Dec1(Pct10(Mx, ND)) + ' %', 0, Mx);
          End;
        Until (T = 0) Or (Mx <= 0);
        GAdd('Total|' + IStr(ND) + '|100,0 %', 1, 0);
      End;
    CH_FRISE :
      Begin
        A := Vw[CurV].FrY0; Z := A + Vw[CurV].FrSpan;
        GReset('Frise chronologique : ' + IStr(A) + ' '#133' ' + IStr(Z));
        GCol('Date', 10, 0);
        GCol('Emplacement', 30, 0);
        GCol('R'#130'gion', 14, 0);
        GCol('Description', 0, 0);
        For I := 1 To ND Do
          If (DY2[I] >= A) And (DY1[I] <= Z) Then
            GAdd(DDat[I] + '|' + LocN[DLoc[I]] + '|' + RgS[DReg(I)] + '|' + TxHead(DTx[I], 160), 0, 0);
      End;
    CH_GVR, CH_GADM :
      Begin
        GtOrder(Vw[CurV]);
        Ds := GtDs(Vw[CurV]);
        If Ds = DS_VR Then GReset('Mandats des vice-rois') Else GReset('Vies des meilleurs amiraux');
        GCol('Nom', 40, 0);
        If Ds = DS_VR Then GCol('Mandat', 12, 0) Else GCol('Dates', 14, 0);
        GCol('Pays', 26, 0);
        GCol('Dur'#130'e (ans)', 0, 1);
        For K := 1 To NGt Do
        Begin
          I := GtOrd[K];
          If RecY1(Ds, I) > 0 Then
          Begin
            If (Ds = DS_ADM) And (AApx[I] <> 0) Then Ln := 'n.d.' Else Ln := IStr(RecY2(Ds, I) - RecY1(Ds, I));
          End
          Else Ln := 'n.d.';
          If Ds = DS_VR Then GAdd(Copy(VName[I], 1, 120) + '|' + VDat[I] + '|' + VPays[I] + '|' + Ln, 0, 0)
          Else GAdd(AName[I] + '|' + ADat[I] + '|' + APays[I] + '|' + Ln, 0, 0);
        End;
      End;
    CH_CUM :
      Begin
        GReset('Courbe cumulative des '#130'v'#130'nements (par d'#130'cennie)');
        GCol('D'#130'cennie', 12, 0);
        GCol(#144'v'#130'nements', 10, 1);
        GCol('Cumul', 8, 1);
        GCol('Part cumul'#130'e', 0, 1);
        Cum := 0;
        For B := YMIN Div 10 To YMAX Div 10 Do
        Begin
          N := CountDates(B * 10, B * 10 + 9);
          Cum := Cum + N;
          GAdd(IStr(B * 10) + '-' + IStr(B * 10 + 9) + '|' + IStr(N) + '|' + IStr(Cum) + '|' + Dec1(Pct10(Cum, ND)) + ' %', 0, 0);
        End;
      End;
  End;
End;

{ resultats de la derniere recherche }
Procedure WriteResults(F : LongInt);
Var K, I, Desc : LongInt;
Begin
  OutBegin(F, 'Histoire - ' + RsTitle);
  OutPara(F, IStr(RsCount) + ' r'#130'sultat(s)');
  If F = FMT_HTM Then OutLn('<table>');
  ON1 := 3;
  OWid[0] := 12; OWid[1] := 32;
  OCell[0] := 'Date'; OCell[1] := 'Lieu, pays ou nom'; OCell[2] := 'Description';
  OutRow(F, 0, True);
  If F = FMT_TXT Then OutDash(60);
  For K := 0 To RsN - 1 Do
  Begin
    I := RsIdx[K];
    Case RsKind[K] Of
      0 :
        Case F Of
          FMT_TXT :
            Begin
              OutNL;
              OutLn('[' + RsHead[I] + ']');
            End;
          FMT_CSV : OutLn(CsvEsc(RsHead[I]));
          FMT_HTM :
            Begin
              OutS('<tr><th colspan="3">');
              OutS(HtmlEsc(RsHead[I]));
              OutLn('</th></tr>');
            End;
        End;
      5 :
        Begin
          OCell[0] := ''; OCell[1] := '(aucun r'#130'sultat)'; OCell[2] := '';
          OutRow(F, 0, False);
        End;
      1..4 :
        Begin
          OCell[0] := RsCell(K, 0);
          Case RsKind[K] Of
            1 : Begin OCell[1] := LocN[DLoc[I]]; Desc := DTx[I]; End;
            2 : Begin OCell[1] := AName[I] + ' (' + APays[I] + ')'; Desc := ATx[I]; End;
            3 : Begin OCell[1] := Copy(VName[I], 1, 120) + ' (' + VPays[I] + ')'; Desc := VTx[I]; End;
          Else Begin OCell[1] := PgMenu[I]; Desc := RsAux[K]; End;
          End;
          OutRow(F, Desc, False);
        End;
    End;
  End;
  If F = FMT_HTM Then OutLn('</table>');
  OutEnd(F);
End;

Procedure WriteView(F : LongInt);
Begin
  Case Vw[CurV].Kind Of
    VK_TABLE : WriteTable(F);
    VK_PAGE : WritePage(F, Vw[CurV].Par);
    VK_GRID : WriteGrid(F, -1);
    VK_CHART :
      Begin
        ChartGrid;
        WriteGrid(F, -1);
      End;
  End;
End;

{ --------------------------------------------------------------------- }
{ Presse-papiers                                                        }
{ --------------------------------------------------------------------- }

Procedure ClipBegin;
Begin
  ClipN := 0; ClipCut := False; ExpMode := 0;
End;

Procedure ClipEnd(What : String);
Begin
  ClipB[ClipN] := 0;
  If (OsHab <> 0) And (Not TestMode) Then
    If WinOpenClipbrd(OsHab) <> 0 Then
    Begin
      Dummy := WinEmptyClipbrd(OsHab);
      Dummy := WinSetClipbrdData(OsHab, LongInt(@ClipB), 1, $400);
      Dummy := WinCloseClipbrd(OsHab);
    End;
  StatMsg := 'Presse-papiers : ' + What + ' (' + IStr(ClipN) + ' caract'#138'res)';
  If ClipCut Then StatMsg := StatMsg + ', tronqu'#130' '#133' 32 Ko';
End;

Procedure CopyRecord(Ds, I : LongInt);
Begin
  ClipBegin;
  WriteRecord(Ds, I);
  ClipEnd('Fiche');
End;

Procedure CopyResults;
Begin
  ClipBegin;
  WriteResults(FMT_TXT);
  ClipEnd('R'#130'sultats');
End;

{ --------------------------------------------------------------------- }
{ Boite Enregistrer sous (repertoires, fichiers, type)                  }
{ --------------------------------------------------------------------- }

Const
  SD_MAXENT = 200;
  ID_SEF = 31; ID_SPATH = 32; ID_SDIRS = 33; ID_SFILES = 34; ID_STYPE = 35;

Var
  SdCl, SdEf, SdLbD, SdLbF, SdPath, SdCb, SdFmt : LongInt;
  SdDir, SdRes : String;
  SdNDirs, SdNFiles : LongInt;
  SdDirs, SdFiles : Array[0..SD_MAXENT - 1] Of String[13];
  SdSizes : Array[0..SD_MAXENT - 1] Of LongInt;

Function FmtExt(F : LongInt) : String;
Begin
  Case F Of
    FMT_CSV : FmtExt := 'CSV';
    FMT_HTM : FmtExt := 'HTM';
  Else FmtExt := 'TXT';
  End;
End;

Function UpStr(S : String) : String;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do S[K] := UpCase(S[K]);
  UpStr := S;
End;

{ extension d'un nom ('' : aucune) }
Function ExtOf(N : String) : String;
Var K : LongInt;
Begin
  ExtOf := '';
  For K := Length(N) DownTo 1 Do
  Begin
    If N[K] = '\' Then Exit;
    If N[K] = '.' Then
    Begin
      ExtOf := UpStr(Copy(N, K + 1, 8));
      Exit;
    End;
  End;
End;

Procedure SdSort;
Var I, J, Ts : LongInt; T : String[13];
Begin
  For I := 1 To SdNDirs - 1 Do
  Begin
    T := SdDirs[I]; J := I - 1;
    While (J >= 0) And (UpStr(SdDirs[J]) > UpStr(T)) Do
    Begin
      SdDirs[J + 1] := SdDirs[J];
      Dec(J);
    End;
    SdDirs[J + 1] := T;
  End;
  For I := 1 To SdNFiles - 1 Do
  Begin
    T := SdFiles[I]; Ts := SdSizes[I]; J := I - 1;
    While (J >= 0) And (UpStr(SdFiles[J]) > UpStr(T)) Do
    Begin
      SdFiles[J + 1] := SdFiles[J]; SdSizes[J + 1] := SdSizes[J];
      Dec(J);
    End;
    SdFiles[J + 1] := T; SdSizes[J + 1] := Ts;
  End;
End;

Procedure SdFill;
Var SR : SearchRec; N, S, Z : String; K : LongInt;
Begin
  SdNDirs := 0; SdNFiles := 0;
  FindFirst(SdDir + '*.*', AnyFile, SR);
  While DosError = 0 Do
  Begin
    N := SR.Name;
    If (N <> '.') And (N <> '..') And (N <> '') And (Length(N) <= 13) Then
    Begin
      If (SR.Attr And Directory) <> 0 Then
      Begin
        If SdNDirs < SD_MAXENT Then
        Begin
          SdDirs[SdNDirs] := N;
          Inc(SdNDirs);
        End;
      End
      Else If ((SR.Attr And VolumeID) = 0) And (ExtOf(N) = FmtExt(SdFmt)) And (SdNFiles < SD_MAXENT) Then
      Begin
        SdFiles[SdNFiles] := N; SdSizes[SdNFiles] := SR.Size;
        Inc(SdNFiles);
      End;
    End;
    FindNext(SR);
  End;
  SdSort;
  Dummy := WinSendMsg(SdLbD, LM_DELETEALL, 0, 0);
  Dummy := WinSendMsg(SdLbF, LM_DELETEALL, 0, 0);
  If Length(SdDir) > 3 Then Dummy := WinSendMsg(SdLbD, LM_INSERTITEM, -1, OsZ('[..]'));
  For K := 0 To SdNDirs - 1 Do Dummy := WinSendMsg(SdLbD, LM_INSERTITEM, -1, OsZ('[' + SdDirs[K] + ']'));
  For K := 0 To SdNFiles - 1 Do
  Begin
    S := PadR(SdFiles[K], 13);
    Str(SdSizes[K] : 8, Z);
    Dummy := WinSendMsg(SdLbF, LM_INSERTITEM, -1, OsZ(S + Z));
  End;
  Dummy := WinSetWindowText(SdPath, OsZ(SdDir + '*.' + FmtExt(SdFmt)));
End;

Procedure SdEnter(D : String);
Var K : LongInt;
Begin
  If D = '..' Then
  Begin
    K := Length(SdDir) - 1;
    While (K > 0) And (SdDir[K] <> '\') Do Dec(K);
    If K > 0 Then SdDir := Copy(SdDir, 1, K);
  End
  Else SdDir := SdDir + D + '\';
  SdFill;
End;

{ nom du champ : extension remplacee par celle du type choisi }
Procedure SdSetExt;
Var S : String; K : LongInt;
Begin
  S := TrimS(CtlText(SdEf));
  If S = '' Then Exit;
  K := Length(S);
  While (K > 0) And (S[K] <> '.') And (S[K] <> '\') Do Dec(K);
  If (K > 0) And (S[K] = '.') Then S := Copy(S, 1, K - 1);
  S := S + '.' + FmtExt(SdFmt);
  Dummy := WinSetWindowText(SdEf, OsZ(S));
End;

{ choix du nom S : True si la boite est finie (SdRes : nom complet) }
Function SdChoose(S : String) : Boolean;
Var SR : SearchRec; K : LongInt;
Begin
  SdChoose := False;
  S := TrimS(S);
  If S = '' Then Exit;
  If (S[1] = '[') And (S[Length(S)] = ']') Then
  Begin
    SdEnter(Copy(S, 2, Length(S) - 2));
    Exit;
  End;
  For K := 1 To Length(S) Do If S[K] = '/' Then S[K] := '\';
  If (Length(S) = 2) And (S[2] = ':') Then S := S + '\';
  If (Pos(':', S) = 0) And (S[1] <> '\') Then S := SdDir + S
  Else If S[1] = '\' Then S := Copy(SdDir, 1, 2) + S;
  If S[Length(S)] = '\' Then
  Begin
    SdDir := S;
    SdFill;
    Exit;
  End;
  FindFirst(S, Directory, SR);
  If (DosError = 0) And ((SR.Attr And Directory) <> 0) Then
  Begin
    SdDir := S + '\';
    SdFill;
    Exit;
  End;
  If ExtOf(S) = '' Then S := S + '.' + FmtExt(SdFmt);
  { fichier existant : confirmation }
  FindFirst(S, AnyFile, SR);
  If DosError = 0 Then
    If PmBox('Enregistrer sous', 'Le fichier ' + S + ' existe d'#130'j'#133'.'#13'Le remplacer ?',
             MB_YESNO Or MB_ICONQUESTION) <> MBID_YES Then Exit;
  SdRes := S;
  SdChoose := True;
End;

Function SdProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Hps, I : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  SdProc := 0;
  Case Msg Of
    WM_PAINT :
      Begin
        Hps := WinBeginPaint(H, 0, 0);
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_PALEGRAY);
        PmText(Hps, Rc[3], 10, 8, 'Nom du fichier :', CLR_PMBLACK, CLR_PALEGRAY);
        PmText(Hps, Rc[3], 10, 60, 'Type :', CLR_PMBLACK, CLR_PALEGRAY);
        PmText(Hps, Rc[3], 10, 90, 'R'#130'pertoire :', CLR_PMBLACK, CLR_PALEGRAY);
        PmText(Hps, Rc[3], 10, 114, 'R'#130'pertoires', CLR_PMBLACK, CLR_PALEGRAY);
        PmText(Hps, Rc[3], 200, 114, 'Fichiers', CLR_PMBLACK, CLR_PALEGRAY);
        Dummy := WinEndPaint(Hps);
      End;
    WM_CONTROL :
      Begin
        If Lo16(Mp1) = ID_SDIRS Then
        Begin
          I := WinSendMsg(SdLbD, LM_QUERYSELECTION, -1, 0);
          If (Hi16(Mp1) = LN_ENTER) And (I >= 0) Then
          Begin
            If Length(SdDir) > 3 Then
            Begin
              If I = 0 Then SdEnter('..')
              Else If I - 1 < SdNDirs Then SdEnter(SdDirs[I - 1]);
            End
            Else If I < SdNDirs Then SdEnter(SdDirs[I]);
          End;
        End
        Else If Lo16(Mp1) = ID_SFILES Then
        Begin
          I := WinSendMsg(SdLbF, LM_QUERYSELECTION, -1, 0);
          If (I >= 0) And (I < SdNFiles) Then
          Begin
            If Hi16(Mp1) = LN_ENTER Then
            Begin
              If SdChoose(SdFiles[I]) Then PmDone(1);
            End
            Else If Hi16(Mp1) = LN_SELECT Then Dummy := WinSetWindowText(SdEf, OsZ(SdFiles[I]));
          End;
        End
        Else If Lo16(Mp1) = ID_STYPE Then
        Begin
          I := WinSendMsg(SdCb, LM_QUERYSELECTION, -1, 0);
          If (I >= 0) And (I <= 2) And (I + 1 <> SdFmt) Then
          Begin
            SdFmt := I + 1;
            SdSetExt;
            SdFill;
          End;
        End;
      End;
    WM_COMMAND :
      If Lo16(Mp1) = ID_POK Then
      Begin
        If SdChoose(CtlText(SdEf)) Then PmDone(1);
      End
      Else If Lo16(Mp1) = ID_PCANCEL Then PmDone(2);
    WM_CHAR :
      Begin
        I := VKey(Mp1, Mp2);
        If (I = VK_ENTER) Or (I = VK_NEWLINE) Then
        Begin
          If SdChoose(CtlText(SdEf)) Then PmDone(1);
          SdProc := 1;
        End
        Else SdProc := PmDlgKey(H, Msg, Mp1, Mp2);
      End;
    WM_CLOSE : PmDone(2);
  Else
    SdProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

{ boite Enregistrer sous : FN (nom propose puis choisi), Fmt (type) }
Function SaveDialog(Title : String; Var FN : String; Var Fmt : LongInt) : Boolean;
Var W, H, K, R, Fr : LongInt;
Begin
  SaveDialog := False;
  If OsClient = 0 Then Exit;
  If SdDir = '' Then
  Begin
    GetDir(0, SdDir);
    If (SdDir = '') Or (SdDir[Length(SdDir)] <> '\') Then SdDir := SdDir + '\';
  End;
  SdFmt := Fmt;
  W := 464; H := 340;
  DlgEnter;
  Fr := PmOpenBox('HISTSAVE', Title, W, H, SdCl);
  If Fr = 0 Then
  Begin
    DlgLeave;
    Exit;
  End;
  SdEf := WinCreateWindow(SdCl, WC_ENTRYFIELD, OsZ(FN), WS_VISIBLE Or WS_TABSTOP Or ES_AUTOSCROLL Or ES_MARGIN,
                          10, H - 50, W - 20, 20, SdCl, HWND_TOP, ID_SEF, 0, 0);
  Dummy := WinSendMsg(SdEf, EM_SETTEXTLIMIT, 200, 0);
  SdCb := WinCreateWindow(SdCl, WC_COMBOBOX, 0, WS_VISIBLE Or WS_TABSTOP Or CBS_DROPDOWNLIST,
                          70, H - 80, 260, 22, SdCl, HWND_TOP, ID_STYPE, 0, 0);
  Dummy := WinSendMsg(SdCb, LM_INSERTITEM, $FFFF, OsZ('Texte (*.TXT)'));
  Dummy := WinSendMsg(SdCb, LM_INSERTITEM, $FFFF, OsZ('CSV, s'#130'parateur ; (*.CSV)'));
  Dummy := WinSendMsg(SdCb, LM_INSERTITEM, $FFFF, OsZ('HTML (*.HTM)'));
  Dummy := WinSendMsg(SdCb, LM_SELECTITEM, Fmt - 1, 1);
  SdPath := WinCreateWindow(SdCl, WC_STATIC, 0, WS_VISIBLE Or SS_TEXT,
                            110, H - 106, W - 120, 16, SdCl, HWND_TOP, ID_SPATH, 0, 0);
  K := CLR_PALEGRAY;
  Dummy := WinSetPresParam(SdPath, 4, 4, LongInt(@K));
  SdLbD := WinCreateWindow(SdCl, WC_LISTBOX, 0, WS_VISIBLE Or WS_TABSTOP,
                           10, 44, 180, H - 44 - 132, SdCl, HWND_TOP, ID_SDIRS, 0, 0);
  SdLbF := WinCreateWindow(SdCl, WC_LISTBOX, 0, WS_VISIBLE Or WS_TABSTOP,
                           200, 44, W - 210, H - 44 - 132, SdCl, HWND_TOP, ID_SFILES, 0, 0);
  Dummy := MkButton(SdCl, 'Enregistrer', W - 228, 8, 112, ID_POK, True);
  Dummy := MkButton(SdCl, 'Annuler', W - 108, 8, 98, ID_PCANCEL, False);
  SdFill;
  Dummy := WinSendMsg(SdEf, EM_SETSEL, Length(FN) Shl 16, 0);
  SdRes := '';
  R := PmModal(Fr, SdEf);
  DlgLeave;
  If (R = 1) And (SdRes <> '') Then
  Begin
    FN := SdRes;
    Fmt := SdFmt;
    SaveDialog := True;
  End;
End;

{ nom propose (8.3) pour la vue courante ou les resultats }
Function DefName(What : LongInt) : String;
Var S : String;
Begin
  S := 'HISTOIRE';
  If What = 1 Then S := 'RESULTAT'
  Else
    Case Vw[CurV].Kind Of
      VK_TABLE :
        Case Vw[CurV].Par Of
          DS_DATES : S := 'DATES';
          DS_ADM : S := 'AMIRAUX';
        Else S := 'VICEROIS';
        End;
      VK_PAGE :
        If Vw[CurV].Par < NBASES Then S := 'BASES' + PadL(IStr(Vw[CurV].Par + 1), 2)
        Else S := 'AIDE';
      VK_GRID : S := 'TABLEAU' + IStr(Vw[CurV].Par);
      VK_CHART : S := 'GRAPHE' + IStr(Vw[CurV].Par);
    End;
  DefName := S;
End;

{ ecriture dans le fichier FN ; True si tout est ecrit }
Function ExportFile(FN : String; Fmt, What : LongInt) : Boolean;
Begin
  ExportFile := False;
  Assign(ExpF, FN);
  Rewrite(ExpF);
  If IOResult <> 0 Then Exit;
  ExpMode := 1; ExpOk := True;
  If What = 1 Then WriteResults(Fmt) Else WriteView(Fmt);
  Close(ExpF);
  If IOResult <> 0 Then ExpOk := False;
  ExpMode := 0;
  ExportFile := ExpOk;
End;

{ Fichier -> Exporter (What : 0 vue courante, 1 resultats) }
Procedure DoExport(Fmt, What : LongInt);
Var FN : String;
Begin
  FN := DefName(What) + '.' + FmtExt(Fmt);
  If Not SaveDialog('Enregistrer sous', FN, Fmt) Then Exit;
  If ExportFile(FN, Fmt, What) Then StatMsg := 'Enregistr'#130' : ' + FN
  Else Dummy := PmBox('Histoire', 'Impossible d'''#130'crire le fichier ' + FN + '.', MB_OK Or MB_ICONEXCLAMATION);
End;

Procedure ExportResults;
Begin
  DoExport(FMT_TXT, 1);
End;

{ ==================================================================== }
{ Vues ouvertes (menu Fenetre), menus                                   }
{ ==================================================================== }

Const
  MN_FILE = 2001; MN_EDIT = 2002; MN_BASES = 2003; MN_ANNEX = 2004; MN_SEARCH = 2005;
  MN_CHART = 2006; MN_GRID = 2007; MN_WIN = 2008; MN_HELP = 2009;
  MN_SEP = 2100;

Var
  LastKey, LastPlace, LastPers, LastA, LastB, LastDec : String[60];
  LastFields, LastSrc, LastCent, LastReg, LastCtry, LastPSrc, LastNear : LongInt;
  LastCase, LastWhole : Boolean;
  LastYear : LongInt;

Procedure Redraw;
Begin
  If OsClient <> 0 Then Dummy := WinInvalidateRect(OsClient, 0, 0);
End;

Procedure SetTitle;
Begin
  CurTitle := 'Histoire - ' + ViewTitle(CurV);
  If OsFrame <> 0 Then Dummy := WinSetWindowText(OsFrame, OsZ(CurTitle));
End;

{ barre de defilement de la vue courante : position, bornes, maximum et
  lignes par page ; False si la vue n'en a pas }
Function SbGeom(Var X, Y1, Y2, Mx, Pg : LongInt) : Boolean;
Begin
  SbGeom := True;
  X := CW - SBW - 1;
  Case Vw[CurV].Kind Of
    VK_TABLE :
      Begin
        Y1 := VTOP + 1; Y2 := VBOT - PREVH - 1; Pg := TblVis; Mx := NRows - Pg;
      End;
    VK_PAGE :
      Begin
        Y1 := VTOP + 1; Y2 := VBOT - 1; Pg := PageVis; Mx := LyN - Pg;
      End;
    VK_GRID :
      Begin
        Y1 := VTOP + 25; Pg := GridVis; Y2 := VTOP + 24 + HEADH + Pg * ROWH + 1; Mx := GN - Pg;
      End;
  Else
    If (Vw[CurV].Par = CH_GVR) Or (Vw[CurV].Par = CH_GADM) Then
    Begin
      X := CW - SBW - 2;
      Y1 := VTOP + 46; Pg := GtVis; Y2 := Y1 + Pg * 16 + 1; Mx := NGt - Pg;
    End
    Else SbGeom := False;
  End;
  If Mx < 0 Then Mx := 0;
End;

{ nombre de lignes de la vue (choix) }
Function ViewRows : LongInt;
Begin
  Case Vw[CurV].Kind Of
    VK_TABLE : ViewRows := NRows;
    VK_PAGE : ViewRows := LyN;
    VK_GRID : ViewRows := GN;
  Else
    If (Vw[CurV].Par = CH_GVR) Or (Vw[CurV].Par = CH_GADM) Then ViewRows := NGt Else ViewRows := 0;
  End;
End;

{ premiere ligne et ligne choisie dans leurs bornes ; la ligne choisie
  reste visible si Follow }
Procedure FixTop(Follow : Boolean);
Var X, Y1, Y2, Mx, Pg, N : LongInt;
Begin
  If Not SbGeom(X, Y1, Y2, Mx, Pg) Then Exit;
  N := ViewRows;
  With Vw[CurV] Do
  Begin
    If Kind <> VK_PAGE Then
    Begin
      If Sel >= N Then Sel := N - 1;
      If Sel < 0 Then Sel := 0;
      If Follow Then
      Begin
        If Sel < Top Then Top := Sel;
        If Sel >= Top + Pg Then Top := Sel - Pg + 1;
      End;
    End;
    If Top > Mx Then Top := Mx;
    If Top < 0 Then Top := 0;
  End;
End;

{ articles du menu Fenetre : une ligne par vue }
Procedure WinListRefresh;
Var H, K, A : LongInt; It : Array[0..3] Of LongInt; S : String;
Begin
  If OsMenu = 0 Then Exit;
  For K := 0 To 3 Do It[K] := 0;
  If WinSendMsg(OsMenu, MM_QUERYITEM, MN_WIN Or (1 Shl 16), LongInt(@It[0])) = 0 Then Exit;
  H := It[2];
  If H = 0 Then Exit;
  For K := 1 To MAXV Do Dummy := WinSendMsg(H, MM_DELETEITEM, CM_WIN + K, 0);
  For K := 1 To NVw Do
  Begin
    If K < 10 Then S := '~' + IStr(K) + ' ' Else S := IStr(K) + ' ';
    S := S + Copy(ViewTitle(K), 1, 52);
    If K = CurV Then A := MIA_CHECKED Else A := 0;
    It[0] := $FFFF Or (MIS_TEXT Shl 16);
    It[1] := A Or ((CM_WIN + K) Shl 16);
    It[2] := 0; It[3] := 0;
    Dummy := WinSendMsg(H, MM_INSERTITEM, LongInt(@It[0]), OsZ(S));
  End;
End;

{ donnees de la vue courante recalculees, titre, menu Fenetre }
Procedure ViewActivate;
Begin
  If (CurV < 1) Or (CurV > NVw) Then CurV := 1;
  Case Vw[CurV].Kind Of
    VK_TABLE : BuildRows(Vw[CurV]);
    VK_PAGE :
      Begin
        LayoutPage(Vw[CurV].Par, CW - SBW - 40);
        LyHits := LyCountHits(Fold(Vw[CurV].Find));
      End;
    VK_GRID : GridBuild(Vw[CurV].Par, Vw[CurV].UnitK);
    VK_CHART :
      If (Vw[CurV].Par = CH_GVR) Or (Vw[CurV].Par = CH_GADM) Then GtOrder(Vw[CurV])
      Else If Vw[CurV].Par = CH_FRISE Then FrClamp(Vw[CurV]);
  End;
  FixTop(True);
  StatMsg := '';
  TypeYear := '';
  SetTitle;
  WinListRefresh;
  TimerSync;
  Redraw;
End;

Function ViewFind(Kind, Par : LongInt) : LongInt;
Var K : LongInt;
Begin
  ViewFind := 0;
  For K := NVw DownTo 1 Do If (Vw[K].Kind = Kind) And (Vw[K].Par = Par) Then ViewFind := K;
End;

Procedure ViewDrop(I : LongInt);
Var K : LongInt;
Begin
  If (I < 1) Or (I > NVw) Or (NVw <= 1) Then Exit;
  For K := I To NVw - 1 Do Vw[K] := Vw[K + 1];
  Dec(NVw);
  If CurV > I Then Dec(CurV)
  Else If CurV = I Then CurV := MinI(I, NVw);
End;

{ vue (Kind, Par) : celle qui est ouverte ou une nouvelle ; elle devient
  la vue courante (l'appelant la regle puis appelle ViewActivate) }
Function ViewOpen(Kind, Par : LongInt) : LongInt;
Var K : LongInt;
Begin
  K := ViewFind(Kind, Par);
  If K = 0 Then
  Begin
    If NVw >= MAXV Then
    Begin
      { la plus ancienne vue, sauf la courante }
      If CurV = 1 Then ViewDrop(2) Else ViewDrop(1);
    End;
    Inc(NVw);
    ViewInit(Vw[NVw], Kind, Par);
    K := NVw;
  End;
  CurV := K;
  ViewOpen := K;
End;

Procedure ViewShow(Kind, Par : LongInt);
Begin
  Dummy := ViewOpen(Kind, Par);
  ViewActivate;
End;

{ page Pg, ouverte sur le bloc Blk (0 : debut), mot Key mis en evidence }
Procedure OpenPageAt(Pg, Blk : LongInt; Key : String);
Var K, V : LongInt;
Begin
  If (Pg < 0) Or (Pg >= NPAGES) Then Exit;
  V := ViewOpen(VK_PAGE, Pg);
  Vw[V].Find := Copy(Key, 1, 60);
  Vw[V].Top := 0;
  LayoutPage(Pg, CW - SBW - 40);
  If Blk > 0 Then
    For K := LyN - 1 DownTo 0 Do
      If LyBlk[K] = Blk Then Vw[V].Top := MaxI(0, K - 1);
  ViewActivate;
End;

{ "Filtrer le tableau" : le Dictionnaire ne montre que les dates trouvees }
Procedure ApplyMask;
Var K, V : LongInt;
Begin
  For K := 1 To ND Do MaskD[K] := False;
  For K := 0 To RsN - 1 Do If RsKind[K] = 1 Then MaskD[RsIdx[K]] := True;
  V := ViewOpen(VK_TABLE, DS_DATES);
  Vw[V].MaskOn := True;
  Vw[V].MaskName := Copy(RsTitle, 1, 40);
  Vw[V].FCent := 0; Vw[V].FReg := 0;
  Vw[V].Top := 0; Vw[V].Sel := 0;
  ViewActivate;
End;

{ boite des resultats puis suite choisie ; Key : mot a mettre en
  evidence dans une page }
Procedure ShowResults(Key : String);
Var R : LongInt;
Begin
  If TestMode Or (OsClient = 0) Then Exit;
  R := RsShow;
  If R = 1 Then ApplyMask
  Else If (R = 5) And (RsSel >= 0) And (RsSel < RsN) And (RsKind[RsSel] = 4) Then
    OpenPageAt(RsIdx[RsSel], RsAux[RsSel], Key);
  Redraw;
End;

{ Details -> Que s'est-il passe / Evenements : recherche imbriquee }
Procedure DtEvents;
Var I, Ds, R : LongInt;
Begin
  If RsDepth >= 2 Then Exit;
  I := DtList[DtPos]; Ds := DtDs;
  If (Ds <> DS_DATES) And (RecY1(Ds, I) <= 0) Then
  Begin
    Dummy := PmBox('Histoire', 'Les dates de cette fiche sont inconnues.', MB_OK Or MB_INFORMATION);
    Exit;
  End;
  RsPush;
  Case Ds Of
    DS_DATES : SearchYear(DY1[I], 2);
    DS_ADM : SearchPeriod(AY1[I], AY2[I], 7, 'Pendant la vie de ' + AName[I]);
  Else SearchPeriod(VY1[I], VY2[I], 7, 'Pendant le mandat de ' + Copy(VName[I], 1, 50));
  End;
  R := RsShow;
  If R = 1 Then ApplyMask;
  RsPop;
End;

{ ==================================================================== }
{ Menus                                                                 }
{ ==================================================================== }

Procedure MnB(V : LongInt);
Begin
  MenuT[MenuLen] := V And 255;
  Inc(MenuLen);
End;

Procedure MnW(V : LongInt);
Begin
  MnB(V And 255);
  MnB((V Shr 8) And 255);
End;

Function MnOpen : LongInt;
Begin
  MnOpen := MenuLen;
  MnW(0); MnW(0); MnW(0);
End;

Procedure MnClose(H, Count : LongInt);
Begin
  WrW(LongInt(@MenuT) + H, MenuLen - H);
  WrW(LongInt(@MenuT) + H + 4, Count);
End;

Var
  MnSepId : LongInt;

Procedure MnItem(Style, Attr, Id : LongInt; S : String);
Var K : LongInt;
Begin
  If (Style And MIS_SEPARATOR) <> 0 Then
  Begin
    Inc(MnSepId);
    Id := MnSepId;
  End;
  MnW(Style); MnW(Attr); MnW(Id);
  If (Style And MIS_SEPARATOR) = 0 Then
  Begin
    For K := 1 To Length(S) Do MnB(Ord(S[K]));
    MnB(0);
  End;
End;

Procedure MnText(Id : LongInt; S : String);
Begin
  MnItem(MIS_TEXT, 0, Id, S);
End;

Procedure MnSep;
Begin
  MnItem(MIS_SEPARATOR, 0, 0, '');
End;

Procedure BuildMenuBar;
Var H0, H1, K : LongInt; S : String;
Begin
  MenuLen := 0; MnSepId := MN_SEP;
  H0 := MnOpen;
  MnItem(MIS_TEXT Or MIS_SUBMENU, 0, MN_FILE, '~Fichier');
  H1 := MnOpen;
  MnText(CM_EXPTXT, '~Exporter la vue en texte...');
  MnText(CM_EXPCSV, 'Exporter la vue en ~CSV...');
  MnText(CM_EXPHTM, 'Exporter la vue en ~HTML...');
  MnSep;
  MnText(CM_QUIT, '~Quitter'#9'Alt+F4');
  MnClose(H1, 5);
  MnItem(MIS_TEXT Or MIS_SUBMENU, 0, MN_EDIT, #144'~dition');
  H1 := MnOpen;
  MnText(CM_COPY, '~Copier'#9'Ctrl+C');
  MnText(CM_COPYALL, 'Copier ~tout');
  MnSep;
  MnText(CM_FIND, '~Rechercher...'#9'Ctrl+F');
  MnText(CM_FINDNEXT, 'Rechercher le ~suivant'#9'F3');
  MnSep;
  MnText(CM_DETAILS, '~D'#130'tails...'#9'Entr'#130'e');
  MnText(CM_CLRFLT, '~Effacer les filtres');
  MnClose(H1, 8);
  MnItem(MIS_TEXT Or MIS_SUBMENU, 0, MN_BASES, '~Les bases');
  H1 := MnOpen;
  For K := 0 To NBASES - 1 Do
  Begin
    If K < 9 Then S := '~' + IStr(K + 1) + ' ' + PgMenu[K]
    Else If K = 9 Then S := '1~0 ' + PgMenu[K]
    Else S := IStr(K + 1) + ' ' + PgMenu[K];
    MnText(CM_PAGE + K, Copy(S, 1, 60));
  End;
  MnClose(H1, NBASES);
  MnItem(MIS_TEXT Or MIS_SUBMENU, 0, MN_ANNEX, 'Anne~xes');
  H1 := MnOpen;
  MnText(CM_DATES, '~Dictionnaire des dates');
  MnText(CM_ADM, 'Les meilleurs ~amiraux de tous les temps');
  MnText(CM_VR, 'R'#130'f'#130'rence des ~vice-rois');
  MnClose(H1, 3);
  MnItem(MIS_TEXT Or MIS_SUBMENU, 0, MN_SEARCH, '~Recherche');
  H1 := MnOpen;
  MnText(CM_SKEY, 'Par ~mot-cl'#130'...');
  MnText(CM_SPER, 'Par ~p'#130'riode...');
  MnText(CM_SLOC, 'Par ~lieu ou r'#130'gion...');
  MnText(CM_SADV, 'Recherche ~avanc'#130'e...');
  MnSep;
  MnText(CM_SYEAR, '~Que s''est-il pass'#130' en...');
  MnSep;
  MnText(CM_SCMPP, '~Comparer deux p'#130'riodes...');
  MnText(CM_SCMPR, 'Comparer deux ~r'#130'gions ou pays...');
  MnSep;
  MnText(CM_SPERS, 'P~ersonnage...');
  MnClose(H1, 11);
  MnItem(MIS_TEXT Or MIS_SUBMENU, 0, MN_CHART, '~Graphiques');
  H1 := MnOpen;
  MnText(CM_GCENT, '~Histogramme par si'#138'cle');
  MnText(CM_GDEC, 'Histogramme par ~d'#130'cennie');
  MnText(CM_GCMP, '~Comparaison de r'#130'gions ou de pays');
  MnText(CM_GPIE, '~Secteurs par r'#130'gion');
  MnSep;
  MnText(CM_GFRISE, '~Frise chronologique');
  MnText(CM_GGVR, '~Gantt des mandats des vice-rois');
  MnText(CM_GGADM, 'Gantt des vies des ~amiraux');
  MnSep;
  MnText(CM_GCUM, 'Courbe c~umulative');
  MnClose(H1, 10);
  MnItem(MIS_TEXT Or MIS_SUBMENU, 0, MN_GRID, '~Tableaux');
  H1 := MnOpen;
  MnText(CM_TPROG, '~Progression dans le temps');
  MnText(CM_TCROSS, 'Tableau ~crois'#130' r'#130'gion x si'#138'cle');
  MnSep;
  MnText(CM_TSUM, '~Statistiques g'#130'n'#130'rales');
  MnText(CM_TRICH, 'P'#130'riodes les plus ~riches');
  MnText(CM_TMULTI, '~Ann'#130'es '#133' plusieurs '#130'v'#130'nements');
  MnText(CM_TMAND, '~Dur'#130'e des mandats par pays');
  MnText(CM_TLONG, '~Long'#130'vit'#130' des amiraux');
  MnClose(H1, 8);
  MnItem(MIS_TEXT Or MIS_SUBMENU, 0, MN_WIN, 'Fe~n'#136'tre');
  H1 := MnOpen;
  MnText(CM_WNEXT, '~Suivante'#9'F6');
  MnText(CM_WPREV, '~Pr'#130'c'#130'dente'#9'Maj+F6');
  MnText(CM_WCLOSE, '~Fermer'#9'Ctrl+F4');
  MnText(CM_WCLOSEALL, 'Fermer ~toutes');
  MnSep;
  MnClose(H1, 5);
  MnItem(MIS_TEXT Or MIS_SUBMENU, 0, MN_HELP, '~Aide');
  H1 := MnOpen;
  MnText(CM_HINDEX, '~Index de l''aide'#9'F1');
  MnText(CM_HUSE, '~Utilisation');
  MnText(CM_HKEYS, '~Touches');
  MnText(CM_HSRC, '~Sources');
  MnSep;
  MnText(CM_ABOUT, '~A propos de Histoire...');
  MnClose(H1, 6);
  MnClose(H0, 9);
  OsMenu := WinCreateMenu(OsFrame, LongInt(@MenuT));
End;

Procedure MnAttr(Id, Attr : LongInt; On : Boolean);
Var V : LongInt;
Begin
  If OsMenu = 0 Then Exit;
  If On Then V := Attr Else V := 0;
  Dummy := WinSendMsg(OsMenu, MM_SETITEMATTR, Id Or $10000, Attr Or (V Shl 16));
End;

Function IsGantt : Boolean;
Begin
  IsGantt := (Vw[CurV].Kind = VK_CHART) And ((Vw[CurV].Par = CH_GVR) Or (Vw[CurV].Par = CH_GADM));
End;

Function IsFrise : Boolean;
Begin
  IsFrise := (Vw[CurV].Kind = VK_CHART) And (Vw[CurV].Par = CH_FRISE);
End;

{ coches et choix grises, a l'ouverture des menus }
Procedure MenuInit;
Var K, Kd, P : LongInt; HasDet : Boolean;
Begin
  If OsMenu = 0 Then Exit;
  Kd := Vw[CurV].Kind; P := Vw[CurV].Par;
  HasDet := ((Kd = VK_TABLE) And (NRows > 0)) Or IsFrise Or IsGantt Or ((Kd = VK_GRID) And (GN > 0));
  MnAttr(CM_DETAILS, MIA_DISABLED, Not HasDet);
  MnAttr(CM_CLRFLT, MIA_DISABLED, (Kd <> VK_TABLE) Or (FilterText(Vw[CurV]) = ''));
  MnAttr(CM_FINDNEXT, MIA_DISABLED, FindKey = '');
  MnAttr(CM_FIND, MIA_DISABLED, (Kd = VK_CHART) And Not (IsFrise Or IsGantt));
  MnAttr(CM_COPY, MIA_DISABLED, (Kd = VK_TABLE) And (NRows = 0));
  MnAttr(CM_WCLOSE, MIA_DISABLED, NVw <= 1);
  MnAttr(CM_WCLOSEALL, MIA_DISABLED, NVw <= 1);
  MnAttr(CM_WNEXT, MIA_DISABLED, NVw <= 1);
  MnAttr(CM_WPREV, MIA_DISABLED, NVw <= 1);
  For K := 0 To NBASES - 1 Do MnAttr(CM_PAGE + K, MIA_CHECKED, (Kd = VK_PAGE) And (P = K));
  MnAttr(CM_DATES, MIA_CHECKED, (Kd = VK_TABLE) And (P = DS_DATES));
  MnAttr(CM_ADM, MIA_CHECKED, (Kd = VK_TABLE) And (P = DS_ADM));
  MnAttr(CM_VR, MIA_CHECKED, (Kd = VK_TABLE) And (P = DS_VR));
  MnAttr(CM_GCENT, MIA_CHECKED, (Kd = VK_CHART) And (P = CH_HIST) And (Vw[CurV].UnitK = 0));
  MnAttr(CM_GDEC, MIA_CHECKED, (Kd = VK_CHART) And (P = CH_HIST) And (Vw[CurV].UnitK = 3));
  MnAttr(CM_GCMP, MIA_CHECKED, (Kd = VK_CHART) And (P = CH_CMP));
  MnAttr(CM_GPIE, MIA_CHECKED, (Kd = VK_CHART) And (P = CH_PIE));
  MnAttr(CM_GFRISE, MIA_CHECKED, (Kd = VK_CHART) And (P = CH_FRISE));
  MnAttr(CM_GGVR, MIA_CHECKED, (Kd = VK_CHART) And (P = CH_GVR));
  MnAttr(CM_GGADM, MIA_CHECKED, (Kd = VK_CHART) And (P = CH_GADM));
  MnAttr(CM_GCUM, MIA_CHECKED, (Kd = VK_CHART) And (P = CH_CUM));
  For K := 0 To 6 Do MnAttr(CM_TPROG + K, MIA_CHECKED, (Kd = VK_GRID) And (P = GR_PROG + K));
  MnAttr(CM_HINDEX, MIA_CHECKED, (Kd = VK_PAGE) And (P = HP_INDEX));
  MnAttr(CM_HUSE, MIA_CHECKED, (Kd = VK_PAGE) And (P = HP_USE));
  MnAttr(CM_HKEYS, MIA_CHECKED, (Kd = VK_PAGE) And (P = HP_KEYS));
  MnAttr(CM_HSRC, MIA_CHECKED, (Kd = VK_PAGE) And (P = HP_SRC));
End;

{ menu surgissant (gabarit MenuT) au point X, Y de la zone client (Y vers
  le bas) }
Procedure PopupAt(X, Y : LongInt);
Begin
  If OsClient = 0 Then Exit;
  If PopH <> 0 Then Dummy := WinDestroyWindow(PopH);
  PopH := WinCreateMenu(HWND_DESKTOP, LongInt(@MenuT));
  If PopH <> 0 Then Dummy := WinPopupMenu(OsClient, OsClient, PopH, X, CH - 1 - Y, 0, 0);
End;

{ listes deroulantes de la barre d'outils }
Procedure DropList(Cmd, X : LongInt);
Var H0, N, K, C1, C2, Ds, A : LongInt; S : String;
Begin
  MenuLen := 0; MnSepId := MN_SEP;
  H0 := MnOpen;
  N := 0;
  Ds := Vw[CurV].Par;
  Case Cmd Of
    CM_DDCENT :
      Begin
        If Vw[CurV].FCent = 0 Then A := MIA_CHECKED Else A := 0;
        MnItem(MIS_TEXT, A, CM_FCENT, '(tous les si'#138'cles)');
        Inc(N);
        DsCents(Ds, C1, C2);
        For K := C1 To C2 Do
        Begin
          If Vw[CurV].FCent = K Then A := MIA_CHECKED Else A := 0;
          MnItem(MIS_TEXT, A, CM_FCENT + K, CentName(K) + ' (' + IStr(CountCent(Ds, K)) + ')');
          Inc(N);
        End;
      End;
    CM_DDREG :
      Begin
        If Vw[CurV].FReg = 0 Then A := MIA_CHECKED Else A := 0;
        If Ds = DS_DATES Then S := '(toutes les r'#130'gions)' Else S := '(tous les pays)';
        MnItem(MIS_TEXT, A, CM_FREG, S);
        Inc(N);
        For K := 1 To DsGroups(Ds) Do
          If CountGrp(Ds, K) > 0 Then
          Begin
            If Vw[CurV].FReg = K Then A := MIA_CHECKED Else A := 0;
            MnItem(MIS_TEXT, A, CM_FREG + K, Copy(GrpName(Ds, K), 1, 40) + ' (' + IStr(CountGrp(Ds, K)) + ')');
            Inc(N);
          End;
      End;
    CM_PGTOC :
      For K := 0 To NBASES - 1 Do
      Begin
        If (Vw[CurV].Kind = VK_PAGE) And (Vw[CurV].Par = K) Then A := MIA_CHECKED Else A := 0;
        MnItem(MIS_TEXT, A, CM_PGOTO + K, Copy(IStr(K + 1) + '. ' + PgMenu[K], 1, 60));
        Inc(N);
      End;
  End;
  MnClose(H0, N);
  PopupAt(X, BARH - 4);
End;

{ annee de la ligne choisie (0 : aucune) }
Function SelYear : LongInt;
Var V : LongInt;
Begin
  SelYear := 0;
  V := CurV;
  Case Vw[V].Kind Of
    VK_TABLE : If (NRows > 0) And (Vw[V].Sel < NRows) Then SelYear := RecY1(Vw[V].Par, Rows[Vw[V].Sel]);
    VK_CHART :
      If IsFrise Then
      Begin
        If (Vw[V].Sel >= 1) And (Vw[V].Sel <= ND) Then SelYear := DY1[Vw[V].Sel];
      End
      Else If IsGantt And (Vw[V].Sel < NGt) Then SelYear := RecY1(GtDs(Vw[V]), GtOrd[Vw[V].Sel + 1]);
  End;
End;

{ menu contextuel (bouton droit) }
Procedure ContextMenu(X, Y : LongInt);
Var H0, N, Ds, I, Yr : LongInt;
Begin
  MenuLen := 0; MnSepId := MN_SEP;
  H0 := MnOpen;
  N := 0;
  Yr := SelYear;
  Case Vw[CurV].Kind Of
    VK_TABLE :
      Begin
        Ds := Vw[CurV].Par;
        MnText(CM_DETAILS, '~D'#130'tails...'); Inc(N);
        MnText(CM_COPY, '~Copier la fiche'); Inc(N);
        MnSep; Inc(N);
        If Yr > 0 Then
        Begin
          MnText(CM_YEARHERE, '~Que s''est-il pass'#130' en ' + IStr(Yr) + ' ?'); Inc(N);
          MnText(CM_DDFILT, 'Filtrer : ' + CentName(CentOf(Yr))); Inc(N);
        End;
        If (NRows > 0) And (Vw[CurV].Sel < NRows) Then
        Begin
          I := Rows[Vw[CurV].Sel];
          MnText(CM_FREG + RecGrp(Ds, I), Copy('Filtrer : ' + GrpName(Ds, RecGrp(Ds, I)), 1, 60)); Inc(N);
        End;
        MnText(CM_CLRFLT, '~Effacer les filtres'); Inc(N);
      End;
    VK_PAGE :
      Begin
        MnText(CM_COPY, '~Copier les lignes visibles'); Inc(N);
        MnText(CM_COPYALL, 'Copier ~toute la page'); Inc(N);
        MnSep; Inc(N);
        MnText(CM_FIND, '~Rechercher...'); Inc(N);
        MnText(CM_PGPREV, 'Page ~pr'#130'c'#130'dente'); Inc(N);
        MnText(CM_PGNEXT, 'Page ~suivante'); Inc(N);
      End;
    VK_GRID :
      Begin
        MnText(CM_DETAILS, #144'~v'#130'nements de cette ligne...'); Inc(N);
        MnText(CM_COPY, '~Copier la ligne'); Inc(N);
        MnText(CM_COPYALL, 'Copier ~tout le tableau'); Inc(N);
        MnText(CM_EXPTXT, '~Exporter...'); Inc(N);
      End;
  Else
    Begin
      If IsFrise Or IsGantt Then
      Begin
        MnText(CM_DETAILS, '~D'#130'tails...'); Inc(N);
        MnText(CM_COPY, '~Copier la fiche'); Inc(N);
        If Yr > 0 Then
        Begin
          MnText(CM_YEARHERE, '~Que s''est-il pass'#130' en ' + IStr(Yr) + ' ?'); Inc(N);
        End;
        MnSep; Inc(N);
      End;
      MnText(CM_COPYALL, 'Copier les ~donn'#130'es du graphique'); Inc(N);
      MnText(CM_EXPTXT, '~Exporter les donn'#130'es...'); Inc(N);
    End;
  End;
  MnClose(H0, N);
  PopupAt(X, Y);
End;

{ ==================================================================== }
{ Boites de recherche                                                   }
{ ==================================================================== }

Const
  FieldMask : Array[0..4] Of Byte = (15, 1, 2, 4, 8);
  SrcMask : Array[0..5] Of Byte = (15, 1, 2, 4, 6, 8);
  PSrcMask : Array[0..2] Of Byte = (7, 1, 6);
  AdvMask : Array[0..3] Of Byte = (7, 1, 2, 4);
  NearYears : Array[0..4] Of Byte = (0, 1, 2, 5, 10);

Procedure Warn(S : String);
Begin
  Dummy := PmBox('Histoire', S, MB_OK Or MB_ICONEXCLAMATION);
End;

{ annee d'un champ : vide -> Def ; False si le texte n'est pas une annee }
Function YearField(S : String; Def : LongInt; Var V : LongInt) : Boolean;
Begin
  S := TrimS(S);
  YearField := True;
  If S = '' Then V := Def
  Else If Not ParseInt(S, V) Or (V < 1) Or (V > 2100) Then YearField := False;
End;

Procedure DlgKeyword;
Begin
  FmReset(456);
  FmEdit('Mot-cl'#130' :', LastKey);
  FmCombo('Champs :', 'Tous les champs|Date|Emplacement ou pays|Description|Noms et pays (annexes)', LastFields);
  FmCombo('Chercher dans :', 'Tout|Dictionnaire des dates|Amiraux|Vice-rois|Annexes (amiraux et vice-rois)|Les bases (pages)', LastSrc);
  FmSect('Options');
  FmCheck('Respecter la casse et les accents', LastCase);
  FmCheck('Mots entiers seulement', LastWhole);
  If Not FmRun('Recherche par mot-cl'#130, 'Rechercher') Then Exit;
  LastKey := FmVal[0]; LastFields := MaxI(0, FmSel[1]); LastSrc := MaxI(0, FmSel[2]);
  LastCase := FmChk[4]; LastWhole := FmChk[5];
  If TrimS(LastKey) = '' Then
  Begin
    Warn('Tapez le mot ou l''expression '#133' chercher.');
    Exit;
  End;
  SearchKeyword(LastKey, LastCase, LastWhole, FieldMask[LastFields], SrcMask[LastSrc]);
  ShowResults(TrimS(LastKey));
End;

Procedure DlgPeriod;
Var A, B, C, D : LongInt; T : String;
Begin
  FmReset(456);
  FmSect('Intervalle d''ann'#130'es');
  FmEdit('De l''ann'#130'e :', LastA);
  FmEdit('Jusqu'''#133' l''ann'#130'e :', LastB);
  FmSect('ou un si'#138'cle, ou une d'#130'cennie');
  FmComboSrc('Si'#138'cle :', LS_CENT, LastCent);
  FmEdit('D'#130'cennie (ex. 1780) :', LastDec);
  FmCombo('Chercher dans :', 'Dictionnaire et annexes|Dictionnaire des dates|Annexes (vice-rois et amiraux)', LastPSrc);
  If Not FmRun('Recherche par p'#130'riode', 'Rechercher') Then Exit;
  LastA := FmVal[1]; LastB := FmVal[2]; LastCent := FmValue(4); LastDec := FmVal[5];
  LastPSrc := MaxI(0, FmSel[6]);
  If TrimS(LastDec) <> '' Then
  Begin
    If Not YearField(LastDec, 0, D) Then
    Begin
      Warn('La d'#130'cennie doit '#136'tre une ann'#130'e (ex. 1780).');
      Exit;
    End;
    A := (D Div 10) * 10; B := A + 9;
    T := 'D'#130'cennie ' + IStr(A) + '-' + IStr(B);
  End
  Else If LastCent > 0 Then
  Begin
    C := LastCent;
    A := (C - 1) * 100 + 1; B := C * 100;
    T := CentName(C) + ' (' + IStr(A) + '-' + IStr(B) + ')';
  End
  Else
  Begin
    If (Not YearField(LastA, YMIN, A)) Or (Not YearField(LastB, YMAX, B)) Then
    Begin
      Warn('Les ann'#130'es doivent '#136'tre des nombres de 1 '#133' 2100.');
      Exit;
    End;
    If A > B Then
    Begin
      Warn('L''ann'#130'e de d'#130'but doit pr'#130'c'#130'der l''ann'#130'e de fin.');
      Exit;
    End;
    T := 'P'#130'riode ' + IStr(A) + '-' + IStr(B);
  End;
  SearchPeriod(A, B, PSrcMask[LastPSrc], T);
  ShowResults('');
End;

Procedure DlgPlace;
Begin
  FmReset(456);
  FmEdit('Emplacement ou pays :', LastPlace);
  FmComboSrc('R'#130'gion :', LS_REG, LastReg);
  FmComboSrc('Pays ou zone :', LS_CTRY, LastCtry);
  FmLabel('Les crit'#138'res donn'#130's doivent tous '#136'tre remplis.');
  If Not FmRun('Recherche par lieu', 'Rechercher') Then Exit;
  LastPlace := FmVal[0]; LastReg := FmValue(1); LastCtry := FmValue(2);
  If (TrimS(LastPlace) = '') And (LastReg = 0) And (LastCtry = 0) Then
  Begin
    Warn('Donnez un emplacement, une r'#130'gion ou un pays.');
    Exit;
  End;
  SearchPlace(LastPlace, LastReg, LastCtry);
  ShowResults('');
End;

Procedure DlgAdvanced;
Var A, B, S : LongInt;
Begin
  FmReset(480);
  FmEdit('Mot-cl'#130' :', LastKey);
  FmEdit('De l''ann'#130'e :', LastA);
  FmEdit('Jusqu'''#133' l''ann'#130'e :', LastB);
  FmEdit('Lieu ou pays :', LastPlace);
  FmComboSrc('R'#130'gion :', LS_REG, LastReg);
  FmComboSrc('Pays ou zone :', LS_CTRY, LastCtry);
  FmCombo('Chercher dans :', 'Dictionnaire et annexes|Dictionnaire des dates|Amiraux|Vice-rois', 0);
  FmCheck('Respecter la casse et les accents', LastCase);
  FmCheck('Mots entiers seulement', LastWhole);
  If Not FmRun('Recherche avanc'#130'e', 'Rechercher') Then Exit;
  LastKey := FmVal[0]; LastA := FmVal[1]; LastB := FmVal[2]; LastPlace := FmVal[3];
  LastReg := FmValue(4); LastCtry := FmValue(5); S := MaxI(0, FmSel[6]);
  LastCase := FmChk[7]; LastWhole := FmChk[8];
  If (Not YearField(LastA, 1, A)) Or (Not YearField(LastB, 2100, B)) Or (A > B) Then
  Begin
    Warn('P'#130'riode incorrecte : ann'#130'es de 1 '#133' 2100, la premi'#138're avant la seconde.');
    Exit;
  End;
  If (TrimS(LastKey) = '') And (TrimS(LastPlace) = '') And (LastReg = 0) And (LastCtry = 0) And
     (TrimS(LastA) = '') And (TrimS(LastB) = '') Then
  Begin
    Warn('Donnez au moins un crit'#138're.');
    Exit;
  End;
  SearchAdvanced(LastKey, LastCase, LastWhole, A, B, LastPlace, LastReg, LastCtry, AdvMask[S]);
  ShowResults(TrimS(LastKey));
End;

Procedure DlgYear;
Var Y : LongInt;
Begin
  Y := SelYear;
  If Y <= 0 Then Y := LastYear;
  FmReset(456);
  FmEdit('Ann'#130'e :', IStr(Y));
  FmCombo('Ann'#130'es proches :', 'aucune|'#241' 1 an|'#241' 2 ans|'#241' 5 ans|'#241' 10 ans', LastNear);
  FmLabel(#144'v'#130'nements de l''ann'#130'e et des ann'#130'es proches,');
  FmLabel('vice-rois en fonction et amiraux vivants.');
  If Not FmRun('Que s''est-il pass'#130' en...', 'Chercher') Then Exit;
  LastNear := MaxI(0, FmSel[1]);
  If (Not YearField(FmVal[0], 0, Y)) Or (Y = 0) Then
  Begin
    Warn('Tapez une ann'#130'e de 1 '#133' 2100.');
    Exit;
  End;
  LastYear := Y;
  SearchYear(Y, NearYears[LastNear]);
  ShowResults('');
End;

Procedure DlgCmpPeriods;
Var A1, A2, B1, B2 : LongInt;
Begin
  FmReset(400);
  FmSect('P'#130'riode A');
  FmEdit('De l''ann'#130'e :', IStr(CpA1));
  FmEdit('Jusqu'''#133' l''ann'#130'e :', IStr(CpA2));
  FmSect('P'#130'riode B');
  FmEdit('De l''ann'#130'e :', IStr(CpB1));
  FmEdit('Jusqu'''#133' l''ann'#130'e :', IStr(CpB2));
  If Not FmRun('Comparer deux p'#130'riodes', 'Comparer') Then Exit;
  If (Not YearField(FmVal[1], 0, A1)) Or (Not YearField(FmVal[2], 0, A2)) Or
     (Not YearField(FmVal[4], 0, B1)) Or (Not YearField(FmVal[5], 0, B2)) Or
     (A1 = 0) Or (A2 = 0) Or (B1 = 0) Or (B2 = 0) Or (A1 > A2) Or (B1 > B2) Then
  Begin
    Warn('Chaque p'#130'riode demande deux ann'#130'es de 1 '#133' 2100, la premi'#138're avant la seconde.');
    Exit;
  End;
  CpA1 := A1; CpA2 := A2; CpB1 := B1; CpB2 := B2;
  ViewShow(VK_GRID, GR_CMPP);
End;

Procedure DlgCmpRegions;
Var A, B : LongInt; Chart : Boolean;
Begin
  FmReset(480);
  FmComboSrc('S'#130'rie A :', LS_SER, CrA);
  FmComboSrc('S'#130'rie B :', LS_SER, CrB);
  FmCheck('Ouvrir aussi le graphique de comparaison', True);
  FmLabel('Une s'#130'rie est une r'#130'gion ou un pays.');
  If Not FmRun('Comparer deux r'#130'gions ou pays', 'Comparer') Then Exit;
  A := FmValue(0); B := FmValue(1); Chart := FmChk[2];
  If (A = 0) Or (B = 0) Or (A = B) Then
  Begin
    Warn('Choisissez deux s'#130'ries diff'#130'rentes.');
    Exit;
  End;
  CrA := A; CrB := B;
  ViewShow(VK_GRID, GR_CMPR);
  If Chart Then
  Begin
    CmpSer[1] := CrA; CmpSer[2] := CrB; CmpSer[3] := 0; CmpSer[4] := 0;
    ViewShow(VK_CHART, CH_CMP);
  End;
End;

Procedure DlgPerson;
Begin
  FmReset(480);
  FmEdit('Nom :', LastPers);
  FmSect('Chercher dans');
  FmCheck('Les meilleurs amiraux de tous les temps', True);
  FmCheck('La r'#130'f'#130'rence des vice-rois', True);
  FmCheck('Les descriptions du Dictionnaire des dates', True);
  If Not FmRun('Recherche d''un personnage', 'Rechercher') Then Exit;
  LastPers := FmVal[0];
  If TrimS(LastPers) = '' Then
  Begin
    Warn('Tapez le nom (ou une partie du nom) du personnage.');
    Exit;
  End;
  SearchPerson(LastPers, FmChk[2], FmChk[3], FmChk[4]);
  ShowResults('');
End;

{ series du graphique de comparaison }
Procedure DlgSeries;
Var K, N : LongInt;
Begin
  FmReset(480);
  For K := 1 To 4 Do FmComboSrc('S'#130'rie ' + IStr(K) + ' :', LS_SER0, CmpSer[K]);
  FmLabel('Une s'#130'rie est une r'#130'gion ou un pays ; (aucune) la retire.');
  If Not FmRun('S'#130'ries du graphique', 'OK') Then Exit;
  N := 0;
  For K := 1 To 4 Do
  Begin
    CmpSer[K] := FmValue(K - 1);
    If CmpSer[K] > 0 Then Inc(N);
  End;
  If N = 0 Then CmpSer[1] := 1;
  Redraw;
End;

{ ==================================================================== }
{ Edition -> Rechercher (dans la vue courante)                          }
{ ==================================================================== }

Function RowMatches(Ds, I : LongInt; Key : String) : Boolean;
Var C : LongInt;
Begin
  RowMatches := True;
  For C := 0 To NCols(Ds) - 2 Do
    If Match(Cell(Ds, I, C), Key, FindCase, FindWord) Then Exit;
  RowMatches := TxMatch(RecTx(Ds, I), Key, FindCase, FindWord);
End;

{ Next : a partir de la ligne qui suit la ligne choisie }
Function DoFind(Next : Boolean) : Boolean;
Var K, N, St, R, I, Ds : LongInt; Key : String; Found : Boolean;
Begin
  DoFind := False;
  Key := KeyPrep(FindKey, FindCase);
  If Key = '' Then Exit;
  Found := False;
  With Vw[CurV] Do
  Begin
    Case Kind Of
      VK_TABLE :
        Begin
          Ds := Par; N := NRows; St := Sel;
          If Next Then Inc(St);
          For K := 0 To N - 1 Do
          Begin
            R := (St + K) Mod N;
            If RowMatches(Ds, Rows[R], Key) Then
            Begin
              Sel := R; Found := True;
              Break;
            End;
          End;
        End;
      VK_PAGE :
        Begin
          Find := Copy(FindKey, 1, 60);
          LyHits := LyCountHits(Fold(FindKey));
          N := LyN; St := Top;
          If Next Then Inc(St);
          For K := 0 To N - 1 Do
          Begin
            R := (St + K) Mod N;
            If Match(LyS[R], Key, FindCase, FindWord) Then
            Begin
              Top := MaxI(0, R - 2); Found := True;
              Break;
            End;
          End;
        End;
      VK_GRID :
        Begin
          N := GN; St := Sel;
          If Next Then Inc(St);
          For K := 0 To N - 1 Do
          Begin
            R := (St + K) Mod N;
            If Match(GRow[R], Key, FindCase, FindWord) Then
            Begin
              Sel := R; Found := True;
              Break;
            End;
          End;
        End;
      VK_CHART :
        If Par = CH_FRISE Then
        Begin
          St := Sel;
          If Next Then Inc(St);
          For K := 0 To ND - 1 Do
          Begin
            I := ((St - 1 + K) Mod ND) + 1;
            If RowMatches(DS_DATES, I, Key) Then
            Begin
              Sel := I; Found := True;
              Break;
            End;
          End;
          If Found Then FrShowSel(Vw[CurV]);
        End
        Else If (Par = CH_GVR) Or (Par = CH_GADM) Then
        Begin
          Ds := GtDs(Vw[CurV]);
          St := Sel;
          If Next Then Inc(St);
          For K := 0 To NGt - 1 Do
          Begin
            R := (St + K) Mod NGt;
            If RowMatches(Ds, GtOrd[R + 1], Key) Then
            Begin
              Sel := R; Found := True;
              Break;
            End;
          End;
        End;
    End;
  End;
  FixTop(True);
  If Found Then StatMsg := 'Trouv'#130' : "' + FindKey + '"'
  Else StatMsg := '"' + FindKey + '" introuvable dans cette vue';
  DoFind := Found;
  Redraw;
End;

Procedure DlgFind;
Begin
  FmReset(456);
  FmEdit('Rechercher :', FindKey);
  FmCheck('Respecter la casse et les accents', FindCase);
  FmCheck('Mots entiers seulement', FindWord);
  FmLabel(Copy('Dans : ' + ViewTitle(CurV), 1, 52));
  If Not FmRun('Rechercher', 'Rechercher') Then Exit;
  FindKey := Copy(TrimS(FmVal[0]), 1, 60);
  FindCase := FmChk[1]; FindWord := FmChk[2];
  If FindKey = '' Then
  Begin
    If Vw[CurV].Kind = VK_PAGE Then
    Begin
      Vw[CurV].Find := '';
      LyHits := 0;
      Redraw;
    End;
    Exit;
  End;
  If Not DoFind(False) Then Warn('"' + FindKey + '" est introuvable dans cette vue.');
End;

{ ==================================================================== }
{ Commandes                                                             }
{ ==================================================================== }

{ annees citees dans un texte (deux nombres de 4 chiffres au plus) }
Function YearsIn(S : String; Var A, B : LongInt) : Boolean;
Var K, N, V, Cnt : LongInt;
Begin
  A := 0; B := 0; Cnt := 0;
  K := 1;
  While (K <= Length(S)) And (Cnt < 2) Do
  Begin
    If (S[K] >= '0') And (S[K] <= '9') Then
    Begin
      V := 0; N := 0;
      While (K <= Length(S)) And (S[K] >= '0') And (S[K] <= '9') Do
      Begin
        If N < 6 Then V := V * 10 + Ord(S[K]) - 48;
        Inc(N); Inc(K);
      End;
      If N = 4 Then
      Begin
        Inc(Cnt);
        If Cnt = 1 Then A := V Else B := V;
      End;
    End
    Else Inc(K);
  End;
  If (Cnt = 1) Or (B < A) Then B := A;
  YearsIn := Cnt > 0;
End;

{ evenements d'une ligne d'un tableau statistique }
Procedure GridRowEvents(R : LongInt);
Var A, B, C, K, P : LongInt; S : String;
Begin
  If (R < 0) Or (R >= GN) Or (GSty[R] = 2) Then Exit;
  P := Vw[CurV].Par;
  S := GCell(R, 0);
  Case P Of
    GR_CROSS :
      Begin
        For K := 1 To NREG Do
          If S = RgS[K] Then
          Begin
            SearchPlace('', K, 0);
            ShowResults('');
            Exit;
          End;
      End;
    GR_MAND :
      Begin
        For K := 1 To NVG Do
          If S = VgN[K] Then
          Begin
            Dummy := ViewOpen(VK_TABLE, DS_VR);
            Vw[CurV].FReg := K; Vw[CurV].FCent := 0; Vw[CurV].Top := 0; Vw[CurV].Sel := 0;
            ViewActivate;
            Exit;
          End;
      End;
    GR_LONG :
      Begin
        S := GCell(R, 1);
        For K := 1 To NADM Do
          If S = AName[K] Then
          Begin
            DtShowOne(DS_ADM, K);
            Exit;
          End;
      End;
    GR_MULTI :
      If YearsIn(S, A, B) Then
      Begin
        SearchYear(A, 0);
        ShowResults('');
        Exit;
      End;
    GR_RICH :
      If YearsIn(GCell(R, 1), A, B) Then
      Begin
        SearchPeriod(A, B, 7, 'P'#130'riode ' + IStr(A) + '-' + IStr(B));
        ShowResults('');
        Exit;
      End;
  End;
  If YearsIn(S, A, B) Then
  Begin
    SearchPeriod(A, B, 7, 'P'#130'riode ' + IStr(A) + '-' + IStr(B));
    ShowResults('');
    Exit;
  End;
  For C := CentOf(YMIN) To CentOf(YMAX) Do
    If S = CentName(C) Then
    Begin
      SearchPeriod((C - 1) * 100 + 1, C * 100, 7, CentName(C));
      ShowResults('');
      Exit;
    End;
  StatMsg := 'Cette ligne ne correspond pas '#133' une p'#130'riode.';
  Redraw;
End;

Procedure DoDetails;
Var K : LongInt; L : Array[0..MAXRES - 1] Of Integer;
Begin
  With Vw[CurV] Do
    Case Kind Of
      VK_TABLE : If NRows > 0 Then DtShowList(Par, Rows, NRows, Sel);
      VK_GRID : GridRowEvents(Sel);
      VK_CHART :
        If Par = CH_FRISE Then
        Begin
          For K := 0 To ND - 1 Do L[K] := K + 1;
          DtShowList(DS_DATES, L, ND, Sel - 1);
        End
        Else If ((Par = CH_GVR) Or (Par = CH_GADM)) And (NGt > 0) Then
        Begin
          For K := 0 To NGt - 1 Do L[K] := GtOrd[K + 1];
          DtShowList(GtDs(Vw[CurV]), L, NGt, Sel);
        End;
    End;
End;

Procedure DoCopy;
Var K, J : LongInt; S : String;
Begin
  With Vw[CurV] Do
    Case Kind Of
      VK_TABLE : If NRows > 0 Then CopyRecord(Par, Rows[Sel]);
      VK_PAGE :
        Begin
          ClipBegin;
          For K := Top To MinI(Top + PageVis, LyN) - 1 Do
          Begin
            S := '';
            For J := 1 To LyX[K] Div 8 Do S := S + ' ';
            If LyBul[K] <> 0 Then S := Copy(S, 1, Length(S) - 2) + '- ';
            OutLn(S + LyS[K]);
          End;
          ClipEnd('Texte');
        End;
      VK_GRID :
        If GN > 0 Then
        Begin
          ClipBegin;
          WriteGrid(FMT_TXT, Sel);
          ClipEnd('Ligne');
        End;
      VK_CHART :
        If (Par = CH_FRISE) And (Sel >= 1) And (Sel <= ND) Then CopyRecord(DS_DATES, Sel)
        Else If ((Par = CH_GVR) Or (Par = CH_GADM)) And (Sel < NGt) Then CopyRecord(GtDs(Vw[CurV]), GtOrd[Sel + 1])
        Else
        Begin
          ClipBegin;
          WriteView(FMT_TXT);
          ClipEnd('Donn'#130'es');
        End;
    End;
  Redraw;
End;

Procedure DoCopyAll;
Begin
  ClipBegin;
  WriteView(FMT_TXT);
  Case Vw[CurV].Kind Of
    VK_TABLE : ClipEnd('Tableau');
    VK_PAGE : ClipEnd('Page');
    VK_GRID : ClipEnd('Tableau');
  Else ClipEnd('Donn'#130'es du graphique');
  End;
  Redraw;
End;

Procedure OpenPage(Pg : LongInt);
Var K : LongInt;
Begin
  K := ViewFind(VK_PAGE, Pg);
  If K > 0 Then
  Begin
    CurV := K;
    ViewActivate;
  End
  Else OpenPageAt(Pg, 0, '');
End;

Procedure SetUnit(U : LongInt);
Begin
  With Vw[CurV] Do
  Begin
    If (Kind = VK_CHART) And (Par = CH_CMP) And (U > 1) Then Exit;
    UnitK := U;
  End;
  ViewActivate;
End;

{ frise : zoom autour du centre (Dir : 1 plus pres, -1 plus loin) }
Procedure FrZoom(Dir : LongInt);
Var K, J, C : LongInt;
Begin
  With Vw[CurV] Do
  Begin
    J := 0;
    For K := 0 To 6 Do If FrSpans[K] >= FrSpan Then J := K;
    J := J + Dir;
    If (J < 0) Or (J > 6) Then Exit;
    C := FrY0 + FrSpan Div 2;
    If (Sel >= 1) And (Sel <= ND) And (DY1[Sel] >= FrY0) And (DY1[Sel] <= FrY0 + FrSpan) Then C := DY1[Sel];
    FrSpan := FrSpans[J];
    FrY0 := C - FrSpan Div 2;
  End;
  FrClamp(Vw[CurV]);
  Redraw;
End;

Procedure ShowAbout;
Begin
  TdClear;
  TdIcon := True;
  TdAdd('#Histoire ' + PROG_VER);
  TdAdd('Dossier Science d''OS2-Zero');
  TdAdd('');
  TdAdd('Dictionnaire des dates : ' + IStr(ND) + ' '#130'v'#130'nements (' + IStr(DY1[1]) + '-' + IStr(DY2[ND]) + ')');
  TdAdd('Les meilleurs amiraux de tous les temps : ' + IStr(NADM) + ' fiches');
  TdAdd('R'#130'f'#130'rence des vice-rois : ' + IStr(NVR) + ' mandats');
  TdAdd('Les bases : ' + IStr(NBASES) + ' pages de lecture');
  TdAdd('');
  TdAdd('Texte : gladir.com, Science > Histoire');
  TdAdd('~https://www.gladir.com/SCIENCE/HISTOIRE/');
  TdAdd('');
  TdAdd('Sylvain Maltais (support@gladir.com), 2026');
  TdAdd('~https://www.gladir.com/os2-0');
  TdShow('A propos de Histoire');
End;

Procedure Command(Cm : LongInt);
Var V, K, I : LongInt;
Begin
  V := CurV;
  If (Cm >= CM_PAGE) And (Cm < CM_PAGE + NBASES) Then OpenPage(Cm - CM_PAGE)
  Else If (Cm > CM_WIN) And (Cm <= CM_WIN + NVw) Then
  Begin
    CurV := Cm - CM_WIN;
    ViewActivate;
  End
  Else If (Cm >= CM_FCENT) And (Cm < CM_FCENT + 100) Then
  Begin
    If Vw[V].Kind = VK_TABLE Then
    Begin
      Vw[V].FCent := Cm - CM_FCENT; Vw[V].Top := 0; Vw[V].Sel := 0;
      ViewActivate;
    End;
  End
  Else If (Cm >= CM_FREG) And (Cm < CM_FREG + 100) Then
  Begin
    If Vw[V].Kind = VK_TABLE Then
    Begin
      Vw[V].FReg := Cm - CM_FREG; Vw[V].Top := 0; Vw[V].Sel := 0;
      ViewActivate;
    End;
  End
  Else If (Cm >= CM_PGOTO) And (Cm < CM_PGOTO + NPAGES) Then OpenPage(Cm - CM_PGOTO)
  Else If (Cm >= CM_UNIT) And (Cm <= CM_UNIT + 3) Then SetUnit(Cm - CM_UNIT)
  Else If (Cm >= CM_GSORT) And (Cm <= CM_GSORT + 2) Then
  Begin
    Vw[V].Opt := Cm - CM_GSORT; Vw[V].Top := 0; Vw[V].Sel := 0;
    ViewActivate;
  End
  Else
    Case Cm Of
      CM_EXPTXT : DoExport(FMT_TXT, 0);
      CM_EXPCSV : DoExport(FMT_CSV, 0);
      CM_EXPHTM : DoExport(FMT_HTM, 0);
      CM_QUIT : If OsClient <> 0 Then Dummy := WinPostMsg(OsClient, WM_CLOSE, 0, 0);
      CM_COPY : DoCopy;
      CM_COPYALL : DoCopyAll;
      CM_FIND : DlgFind;
      CM_FINDNEXT : If FindKey = '' Then DlgFind Else If DoFind(True) Then ;
      CM_DETAILS : DoDetails;
      CM_CLRFLT :
        If Vw[V].Kind = VK_TABLE Then
        Begin
          Vw[V].FCent := 0; Vw[V].FReg := 0; Vw[V].MaskOn := False; Vw[V].MaskName := '';
          ViewActivate;
        End;
      CM_DATES : ViewShow(VK_TABLE, DS_DATES);
      CM_ADM : ViewShow(VK_TABLE, DS_ADM);
      CM_VR : ViewShow(VK_TABLE, DS_VR);
      CM_SKEY : DlgKeyword;
      CM_SPER : DlgPeriod;
      CM_SLOC : DlgPlace;
      CM_SADV : DlgAdvanced;
      CM_SYEAR : DlgYear;
      CM_SCMPP : DlgCmpPeriods;
      CM_SCMPR : DlgCmpRegions;
      CM_SPERS : DlgPerson;
      CM_GCENT, CM_GDEC :
        Begin
          K := ViewOpen(VK_CHART, CH_HIST);
          If Cm = CM_GCENT Then Vw[K].UnitK := 0 Else Vw[K].UnitK := 3;
          ViewActivate;
        End;
      CM_GCMP : ViewShow(VK_CHART, CH_CMP);
      CM_GPIE : ViewShow(VK_CHART, CH_PIE);
      CM_GFRISE : ViewShow(VK_CHART, CH_FRISE);
      CM_GGVR : ViewShow(VK_CHART, CH_GVR);
      CM_GGADM : ViewShow(VK_CHART, CH_GADM);
      CM_GCUM : ViewShow(VK_CHART, CH_CUM);
      CM_TPROG..CM_TLONG : ViewShow(VK_GRID, GR_PROG + Cm - CM_TPROG);
      CM_WNEXT :
        If NVw > 1 Then
        Begin
          CurV := (CurV Mod NVw) + 1;
          ViewActivate;
        End;
      CM_WPREV :
        If NVw > 1 Then
        Begin
          CurV := CurV - 1;
          If CurV < 1 Then CurV := NVw;
          ViewActivate;
        End;
      CM_WCLOSE :
        If NVw > 1 Then
        Begin
          ViewDrop(CurV);
          ViewActivate;
        End;
      CM_WCLOSEALL :
        If NVw > 1 Then
        Begin
          K := ViewFind(VK_TABLE, DS_DATES);
          If K > 0 Then Vw[1] := Vw[K] Else ViewInit(Vw[1], VK_TABLE, DS_DATES);
          NVw := 1; CurV := 1;
          ViewActivate;
        End;
      CM_HINDEX : OpenPage(HP_INDEX);
      CM_HUSE : OpenPage(HP_USE);
      CM_HKEYS : OpenPage(HP_KEYS);
      CM_HSRC : OpenPage(HP_SRC);
      CM_ABOUT : ShowAbout;
      CM_ZOOMIN : FrZoom(1);
      CM_ZOOMOUT : FrZoom(-1);
      CM_FRLEFT, CM_FRRIGHT :
        Begin
          K := MaxI(1, Vw[V].FrSpan Div 2);
          If Cm = CM_FRLEFT Then K := -K;
          Vw[V].FrY0 := Vw[V].FrY0 + K;
          FrClamp(Vw[V]);
          Redraw;
        End;
      CM_FRALL :
        Begin
          Vw[V].FrSpan := FrSpans[0]; Vw[V].FrY0 := YMIN - 10;
          FrClamp(Vw[V]);
          Redraw;
        End;
      CM_FRPLAY :
        Begin
          FrPlay := Not FrPlay;
          If FrPlay And (Vw[V].FrY0 + Vw[V].FrSpan >= YMAX + 10) Then Vw[V].FrY0 := YMIN - 10;
          TimerSync;
          Redraw;
        End;
      CM_STACK :
        Begin
          If Vw[V].Opt = 0 Then Vw[V].Opt := 1 Else Vw[V].Opt := 0;
          Redraw;
        End;
      CM_PIEMODE, CM_PIEMODE + 100 :
        Begin
          If Cm = CM_PIEMODE Then Vw[V].Opt := 0 Else Vw[V].Opt := 1;
          ViewActivate;
        End;
      CM_CUMREG, CM_CUMREG + 100 :
        Begin
          If Cm = CM_CUMREG Then Vw[V].Opt := 0 Else Vw[V].Opt := 1;
          Redraw;
        End;
      CM_CMPSER : DlgSeries;
      CM_CMPCHART :
        Begin
          CmpSer[1] := CrA; CmpSer[2] := CrB; CmpSer[3] := 0; CmpSer[4] := 0;
          ViewShow(VK_CHART, CH_CMP);
        End;
      CM_PGPREV, CM_PGNEXT :
        If Vw[V].Kind = VK_PAGE Then
        Begin
          K := Vw[V].Par;
          If K >= NBASES Then K := 0
          Else If Cm = CM_PGPREV Then
          Begin
            If K > 0 Then Dec(K) Else Exit;
          End
          Else If K < NBASES - 1 Then Inc(K) Else Exit;
          I := ViewFind(VK_PAGE, K);
          If I > 0 Then CurV := I
          Else
          Begin
            Vw[V].Par := K; Vw[V].Top := 0; Vw[V].Find := '';
          End;
          ViewActivate;
        End;
      CM_DDCENT, CM_DDREG, CM_PGTOC : ;
      CM_DDFILT :
        If (Vw[V].Kind = VK_TABLE) And (NRows > 0) Then
        Begin
          Vw[V].FCent := CentOf(RecY1(Vw[V].Par, Rows[Vw[V].Sel]));
          Vw[V].Top := 0; Vw[V].Sel := 0;
          ViewActivate;
        End;
      CM_YEARHERE :
        Begin
          K := SelYear;
          If K > 0 Then
          Begin
            LastYear := K;
            SearchYear(K, 2);
            ShowResults('');
          End;
        End;
    End;
  If OsMenu <> 0 Then MenuInit;
End;

{ ==================================================================== }
{ Fenetre principale : souris, clavier, minuterie                       }
{ ==================================================================== }

{ tri du tableau par la colonne C (la ligne choisie reste choisie) }
Procedure SortBy(C : LongInt);
Var I, K : LongInt;
Begin
  With Vw[CurV] Do
  Begin
    I := -1;
    If (NRows > 0) And (Sel < NRows) Then I := Rows[Sel];
    If SortCol = C Then SortDir := -SortDir
    Else
    Begin
      SortCol := C; SortDir := 1;
    End;
    BuildRows(Vw[CurV]);
    For K := 0 To NRows - 1 Do If Rows[K] = I Then Sel := K;
  End;
  FixTop(True);
  StatMsg := '';
  Redraw;
End;

{ periode de la barre sous X (histogramme et comparaison) }
Function BarPeriod(X : LongInt; Var A, Z : LongInt) : Boolean;
Var U, X1, X2, B1, B2, NB, Slot, B : LongInt;
Begin
  BarPeriod := False;
  U := Vw[CurV].UnitK;
  X1 := 56; X2 := CW - 16;
  If Vw[CurV].Par = CH_CMP Then
  Begin
    If U > 1 Then U := 0;
  End
  Else If Vw[CurV].Opt <> 0 Then X2 := CW - 180;
  B1 := BinOf(YMIN, U); B2 := BinOf(YMAX, U);
  NB := B2 - B1 + 1;
  Slot := (X2 - X1 - 4) Div NB;
  If Slot <= 0 Then Exit;
  If X < X1 + 3 Then Exit;
  B := (X - X1 - 3) Div Slot;
  If (B < 0) Or (B >= NB) Then Exit;
  BinYears(B + B1, U, A, Z);
  BarPeriod := True;
End;

Procedure MouseDown(X, Y : LongInt; Dbl : Boolean);
Var K, Sx, Y1, Y2, Mx, Pg, Off, C, A, Z : LongInt;
Begin
  If Y < BARH Then
  Begin
    K := TbHit(X, Y);
    If K >= 0 Then
    Begin
      If TbKind[K] = 1 Then DropList(TbCmd[K], TbX1[K]) Else Command(TbCmd[K]);
    End;
    Exit;
  End;
  If Y >= VBOT Then Exit;
  If SbGeom(Sx, Y1, Y2, Mx, Pg) And (X >= Sx) And (X <= Sx + SBW) And (Y >= Y1) And (Y < Y2) Then
  Begin
    K := SbHit(Y, Y1, Y2, Vw[CurV].Top, Mx, Pg, Off);
    With Vw[CurV] Do
      Case K Of
        1 : Dec(Top);
        2 : Inc(Top);
        3 : Top := Top - Pg;
        4 : Top := Top + Pg;
        5 :
          Begin
            Capt := 1; CaptOff := Off;
            Dummy := WinSetCapture(HWND_DESKTOP, OsClient);
          End;
      End;
    FixTop(False);
    Redraw;
    Exit;
  End;
  With Vw[CurV] Do
    Case Kind Of
      VK_TABLE :
        If (Y > VTOP) And (Y < VTOP + HEADH) Then
        Begin
          For C := 0 To NCols(Par) - 1 Do
            If (X >= ColX(Par, C)) And (X < ColX(Par, C) + ColW(Par, C)) Then
            Begin
              SortBy(C);
              Exit;
            End;
        End
        Else
        Begin
          K := TblRowAt(Y);
          If K >= 0 Then
          Begin
            Sel := K;
            StatMsg := '';
            Redraw;
            If Dbl Then DoDetails;
          End;
        End;
      VK_PAGE :
        Begin
          K := PageLinkAt(X, Y);
          If K > 0 Then OpenPage(K - 1);
        End;
      VK_GRID :
        Begin
          K := GridRowAt(Y);
          If K >= 0 Then
          Begin
            Sel := K;
            Redraw;
            If Dbl Then DoDetails;
          End;
        End;
      VK_CHART :
        Case Par Of
          CH_FRISE :
            Begin
              K := FrHit(X, Y);
              If K > 0 Then
              Begin
                Sel := K;
                Redraw;
                If Dbl Then DoDetails;
              End;
            End;
          CH_GVR, CH_GADM :
            Begin
              K := GtRowAt(Y);
              If K >= 0 Then
              Begin
                Sel := K;
                Redraw;
                If Dbl Then DoDetails;
              End;
            End;
          CH_HIST, CH_CMP :
            If Dbl And BarPeriod(X, A, Z) Then
            Begin
              SearchPeriod(A, Z, 1, 'P'#130'riode ' + IStr(A) + '-' + IStr(Z));
              ShowResults('');
            End;
        End;
    End;
End;

{ choix sous le pointeur avant le menu contextuel }
Procedure RightDown(X, Y : LongInt);
Var K : LongInt;
Begin
  If (Y < VTOP) Or (Y >= VBOT) Then Exit;
  With Vw[CurV] Do
    Case Kind Of
      VK_TABLE :
        Begin
          K := TblRowAt(Y);
          If K >= 0 Then Sel := K;
        End;
      VK_GRID :
        Begin
          K := GridRowAt(Y);
          If K >= 0 Then Sel := K;
        End;
      VK_CHART :
        If Par = CH_FRISE Then
        Begin
          K := FrHit(X, Y);
          If K > 0 Then Sel := K;
        End
        Else If (Par = CH_GVR) Or (Par = CH_GADM) Then
        Begin
          K := GtRowAt(Y);
          If K >= 0 Then Sel := K;
        End;
    End;
  Redraw;
  ContextMenu(X, Y);
End;

{ chiffres tapes : aller a l'annee }
Procedure JumpYear(Y : LongInt);
Var K, Best, D, BD, Ds : LongInt;
Begin
  With Vw[CurV] Do
    Case Kind Of
      VK_TABLE :
        Begin
          Ds := Par; Best := -1; BD := 99999;
          For K := 0 To NRows - 1 Do
            If RecY1(Ds, Rows[K]) > 0 Then
            Begin
              D := Abs(RecY1(Ds, Rows[K]) - Y);
              If D < BD Then
              Begin
                BD := D; Best := K;
              End;
            End;
          If Best >= 0 Then Sel := Best;
          FixTop(True);
        End;
      VK_CHART :
        If Par = CH_FRISE Then
        Begin
          Best := ND;
          For K := ND DownTo 1 Do If DY1[K] >= Y Then Best := K;
          Sel := Best;
          FrShowSel(Vw[CurV]);
        End
        Else If (Par = CH_GVR) Or (Par = CH_GADM) Then
        Begin
          Best := -1; BD := 99999;
          For K := 0 To NGt - 1 Do
            If RecY1(GtDs(Vw[CurV]), GtOrd[K + 1]) > 0 Then
            Begin
              D := Abs(RecY1(GtDs(Vw[CurV]), GtOrd[K + 1]) - Y);
              If D < BD Then
              Begin
                BD := D; Best := K;
              End;
            End;
          If Best >= 0 Then Sel := Best;
          FixTop(True);
        End;
    End;
End;

{ fleches et pages ; False si la vue ne s'en sert pas }
Function NavKey(Vk : LongInt) : Boolean;
Var Pg, X, Y1, Y2, Mx, D : LongInt;
Begin
  NavKey := True;
  If IsFrise Then
  Begin
    With Vw[CurV] Do
    Begin
      Case Vk Of
        VK_LEFT, VK_UP : Dec(Sel);
        VK_RIGHT, VK_DOWN : Inc(Sel);
        VK_PAGEUP : Sel := Sel - 10;
        VK_PAGEDOWN : Sel := Sel + 10;
        VK_HOME : Sel := 1;
        VK_END : Sel := ND;
      End;
      If Sel < 1 Then Sel := 1;
      If Sel > ND Then Sel := ND;
    End;
    FrShowSel(Vw[CurV]);
    StatMsg := '';
    Redraw;
    Exit;
  End;
  If (Vk = VK_LEFT) Or (Vk = VK_RIGHT) Or Not SbGeom(X, Y1, Y2, Mx, Pg) Then
  Begin
    NavKey := False;
    Exit;
  End;
  Case Vk Of
    VK_UP : D := -1;
    VK_DOWN : D := 1;
    VK_PAGEUP : D := -(Pg - 1);
    VK_PAGEDOWN : D := Pg - 1;
    VK_HOME : D := -100000;
  Else D := 100000;
  End;
  With Vw[CurV] Do
    If Kind = VK_PAGE Then Top := Top + D
    Else Sel := Sel + D;
  FixTop(True);
  StatMsg := '';
  Redraw;
End;

Function KeyMain(Mp1, Mp2 : LongInt) : Boolean;
Var Fl, Ch, Vk : LongInt;
Begin
  KeyMain := True;
  Fl := Lo16(Mp1); Ch := Lo16(Mp2) And 255; Vk := Hi16(Mp2);
  If (Fl And KC_KEYUP) <> 0 Then
  Begin
    KeyMain := False;
    Exit;
  End;
  If (Fl And KC_ALT) <> 0 Then
  Begin
    If ((Fl And KC_VIRTUALKEY) <> 0) And (Vk = VK_F1 + 3) Then Command(CM_QUIT)
    Else KeyMain := False;
    Exit;
  End;
  If (Fl And KC_CTRL) <> 0 Then
  Begin
    If (Ch = 6) Or (Ch = Ord('f')) Or (Ch = Ord('F')) Then Command(CM_FIND)
    Else If (Ch = 3) Or (Ch = Ord('c')) Or (Ch = Ord('C')) Then Command(CM_COPY)
    Else If ((Fl And KC_VIRTUALKEY) <> 0) And (Vk = VK_F1 + 3) Then Command(CM_WCLOSE)
    Else If ((Fl And KC_VIRTUALKEY) <> 0) And (Vk = VK_F1 + 5) Then Command(CM_WNEXT)
    Else KeyMain := False;
    Exit;
  End;
  If (Fl And KC_VIRTUALKEY) <> 0 Then
  Begin
    Case Vk Of
      VK_F1 : Begin Command(CM_HINDEX); Exit; End;
      VK_F1 + 2 : Begin Command(CM_FINDNEXT); Exit; End;
      VK_F1 + 5 :
        Begin
          If (Fl And KC_SHIFT) <> 0 Then Command(CM_WPREV) Else Command(CM_WNEXT);
          Exit;
        End;
      VK_UP, VK_DOWN, VK_PAGEUP, VK_PAGEDOWN, VK_HOME, VK_END, VK_LEFT, VK_RIGHT :
        Begin
          KeyMain := NavKey(Vk);
          Exit;
        End;
      VK_ENTER, VK_NEWLINE :
        Begin
          If Vw[CurV].Kind <> VK_PAGE Then Command(CM_DETAILS);
          Exit;
        End;
      VK_SPACE :
        If IsFrise Then
        Begin
          Command(CM_FRPLAY);
          Exit;
        End;
    End;
  End;
  If (Ch >= Ord('0')) And (Ch <= Ord('9')) And ((Fl And KC_CHAR) <> 0) Then
  Begin
    If (TypeYear = '') Or (KTicks - TypeTick > 2000) Then TypeYear := '';
    If Length(TypeYear) >= 4 Then TypeYear := '';
    TypeYear := TypeYear + Chr(Ch);
    TypeTick := KTicks;
    StatMsg := 'Aller '#133' l''ann'#130'e : ' + TypeYear;
    If Length(TypeYear) = 4 Then
    Begin
      JumpYear(Ord(TypeYear[1]) * 1000 + Ord(TypeYear[2]) * 100 + Ord(TypeYear[3]) * 10 + Ord(TypeYear[4]) - 53328);
      TypeYear := '';
    End;
    Redraw;
    Exit;
  End;
  If IsFrise And ((Ch = Ord('+')) Or (Ch = Ord('-'))) Then
  Begin
    If Ch = Ord('+') Then FrZoom(1) Else FrZoom(-1);
    Exit;
  End;
  KeyMain := False;
End;

Procedure FriseTick;
Begin
  If (MenuUp <> 0) Or (InDlg > 0) Or Not IsFrise Then Exit;
  With Vw[CurV] Do
  Begin
    FrY0 := FrY0 + MaxI(1, FrSpan Div 25);
    If FrY0 + FrSpan >= YMAX + 10 Then
    Begin
      FrClamp(Vw[CurV]);
      FrPlay := False;
      TimerSync;
    End;
  End;
  Redraw;
End;

Function ClientProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Hps, X, Y, K, Sx, Y1, Y2, Mx, Pg : LongInt; P : Array[0..7] Of LongInt;
Begin
  ClientProc := 0;
  Case Msg Of
    WM_PAINT :
      Begin
        Hps := WinBeginPaint(H, 0, 0);
        RenderAll;
        P[0] := 0; P[1] := 0; P[2] := CW; P[3] := CH;
        P[4] := 0; P[5] := 0; P[6] := CW; P[7] := CH;
        Dummy := GpiDrawBits(Hps, LongInt(@Fb), LongInt(@Bmi), 4, LongInt(@P), $CC, 0);
        Dummy := WinEndPaint(Hps);
      End;
    WM_TIMER : If Lo16(Mp1) = 1 Then FriseTick;
    WM_CHAR :
      If KeyMain(Mp1, Mp2) Then ClientProc := 1
      Else ClientProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
    WM_COMMAND : Command(Lo16(Mp1));
    WM_INITMENU :
      Begin
        MenuUp := 1;
        MenuInit;
      End;
    WM_MENUEND : MenuUp := 0;
    WM_BUTTON1DOWN, WM_BUTTON1DBLCLK :
      Begin
        Dummy := WinSetFocus(HWND_DESKTOP, H);
        X := SLo(Mp1); Y := CH - 1 - SHi(Mp1);
        MouseDown(X, Y, Msg = WM_BUTTON1DBLCLK);
        ClientProc := 1;
      End;
    WM_BUTTON1UP :
      Begin
        If Capt <> 0 Then
        Begin
          Capt := 0;
          Dummy := WinSetCapture(HWND_DESKTOP, 0);
        End;
        ClientProc := 1;
      End;
    WM_MOUSEMOVE :
      Begin
        If (Capt <> 0) And SbGeom(Sx, Y1, Y2, Mx, Pg) Then
        Begin
          Y := CH - 1 - SHi(Mp1);
          K := SbTrack(Y, Y1, Y2, Mx, Pg, CaptOff);
          If K <> Vw[CurV].Top Then
          Begin
            Vw[CurV].Top := K;
            FixTop(False);
            Redraw;
          End;
        End;
        ClientProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
      End;
    WM_BUTTON2DOWN :
      Begin
        Dummy := WinSetFocus(HWND_DESKTOP, H);
        X := SLo(Mp1); Y := CH - 1 - SHi(Mp1);
        RightDown(X, Y);
        ClientProc := 1;
      End;
    WM_VSCROLL :
      Begin
        K := 0;
        Case Hi16(Mp2) Of
          SB_LINEUP : K := -3;
          SB_LINEDOWN : K := 3;
          SB_PAGEUP : K := -10;
          SB_PAGEDOWN : K := 10;
        End;
        If IsFrise Then
        Begin
          With Vw[CurV] Do FrY0 := FrY0 + (K * FrSpan) Div 30;
          FrClamp(Vw[CurV]);
        End
        Else Vw[CurV].Top := Vw[CurV].Top + K;
        FixTop(False);
        Redraw;
      End;
    WM_CLOSE : Dummy := WinPostMsg(H, WM_QUIT, 0, 0);
  Else
    ClientProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

{ valeurs attendues des essais (calculees a part par un outil hote qui
  relit les tables ci-dessus et refait les recherches) }
Const
  E_NLOC = 131;
  E_FIRSTY = 1460;
  E_LASTY = 2020;
  E_MAXY1 = 2020;
  E_C18 = 59;
  E_R1 = 148;
  E_R4 = 88;
  E_C20R4 = 27;
  E_GUERRE = '88/12/3/13';
  E_PARIS = 11;
  E_GUERRE2 = '21/7/1/1';
  E_REVOL = '14/8';
  E_PER = '9/25/2';
  E_FRANCE = 1;
  E_PLFRA = '57/3';
  E_PLQUE = '18/0';
  E_Y1789 = '1/4/19/2';
  E_NELSON = '1/0/0';
  E_ADV = '5/0/0';
  E_NCENT = 7;
  E_MANDAVG = '13,5 ans';
  E_AGEAVG = '69,2';
  E_N18 = 58;
  E_N19 = 47;
  E_MULTI = 40;
  E_LINKS = 10;

{ ==================================================================== }
{ Essais (/TEST) : resultat sur COM1                                    }
{ ==================================================================== }
{ Les valeurs attendues (E_*) ont ete calculees a part, par un outil     }
{ hote qui relit les donnees du site et refait les recherches.          }

Procedure Check(Name : String; Ok : Boolean; Info : String);
Begin
  Inc(TTot);
  If Ok Then
  Begin
    Inc(TOk);
    Log('HISTORY : ' + Name + ' : ok (' + Copy(Info, 1, 160) + ')');
  End
  Else Log('HISTORY : ' + Name + ' : ECHEC (' + Copy(Info, 1, 160) + ')');
End;

{ nombres de resultats par section (texte "a/b/c...") }
Function RsSecCounts : String;
Var K, N : LongInt; S : String;
Begin
  S := ''; N := -1;
  For K := 0 To RsN - 1 Do
    If RsKind[K] = 0 Then
    Begin
      If N >= 0 Then S := S + IStr(N) + '/';
      N := 0;
    End
    Else If (RsKind[K] >= 1) And (RsKind[K] <= 4) And (N >= 0) Then Inc(N);
  If N >= 0 Then S := S + IStr(N);
  RsSecCounts := S;
End;

Function TblSorted(Ds, C, Dir : LongInt) : Boolean;
Var K : LongInt; A, B : String;
Begin
  TblSorted := True;
  For K := 1 To NRows - 1 Do
  Begin
    A := SortKeyOf(Ds, Rows[K - 1], C); B := SortKeyOf(Ds, Rows[K], C);
    If ((Dir > 0) And (A > B)) Or ((Dir < 0) And (A < B)) Then TblSorted := False;
  End;
End;

{ couleurs differentes dans l'image de la fenetre principale }
Function FbColors : LongInt;
Var Seen : Array[0..255] Of Boolean; K, N : LongInt;
Begin
  For K := 0 To 255 Do Seen[K] := False;
  N := 0;
  For K := 0 To CW * CH - 1 Do
    If Not Seen[Fb[K]] Then
    Begin
      Seen[Fb[K]] := True;
      Inc(N);
    End;
  FbColors := N;
End;

{ nombre de lignes d'un fichier texte (-1 : illisible) }
Function FileLines(FN : String; Var Size : LongInt) : LongInt;
Var F : Text; S : String; N : LongInt;
Begin
  FileLines := -1; Size := 0;
  Assign(F, FN);
  Reset(F);
  If IOResult <> 0 Then Exit;
  N := 0;
  While Not Eof(F) Do
  Begin
    ReadLn(F, S);
    Size := Size + Length(S) + 2;
    Inc(N);
  End;
  Close(F);
  If IOResult <> 0 Then;
  FileLines := N;
End;

Procedure RunTests;
Var K, I, N, M, A, B, V, Sz, Lines, Ys : LongInt; Ok : Boolean; S : String;
Begin
  TOk := 0; TTot := 0;
  Log('HISTORY : essais de Histoire ' + PROG_VER + ' (dossier Science d''OS2-Zero)');

  { 1 : donnees }
  Check('TEST1 donnees', (ND = 390) And (NADM = 21) And (NVR = 150) And (NBASES = 11) And (NPAGES = 15) And (NLOC = E_NLOC),
        IStr(ND) + ' dates, ' + IStr(NADM) + ' amiraux, ' + IStr(NVR) + ' vice-rois, ' + IStr(NBASES) + ' pages, ' +
        IStr(NPAGES - NBASES) + ' pages d''aide, ' + IStr(NLOC) + ' emplacements');

  { 2 : ordre chronologique et bornes du dictionnaire }
  Ok := True;
  For K := 1 To ND Do
  Begin
    If (DY1[K] < YMIN) Or (DY2[K] > YMAX) Or (DY2[K] < DY1[K]) Then Ok := False;
    If (K > 1) And (DY1[K] < DY1[K - 1]) Then Ok := False;
  End;
  Check('TEST2 chronologie', Ok And (DY1[1] = E_FIRSTY) And (DY2[ND] = E_LASTY), IStr(DY1[1]) + '..' + IStr(DY2[ND]));

  { 3 : tris }
  ViewInit(Vw[1], VK_TABLE, DS_DATES); NVw := 1; CurV := 1;
  Vw[1].SortCol := 1; Vw[1].SortDir := 1;
  BuildRows(Vw[1]);
  Ok := (NRows = ND) And TblSorted(DS_DATES, 1, 1);
  Vw[1].SortCol := 0; Vw[1].SortDir := -1;
  BuildRows(Vw[1]);
  Ok := Ok And TblSorted(DS_DATES, 0, -1) And (DY1[Rows[0]] = E_MAXY1) And (DY1[Rows[ND - 1]] = YMIN);
  ViewInit(Vw[1], VK_TABLE, DS_ADM); Vw[1].SortCol := 0;
  BuildRows(Vw[1]);
  Ok := Ok And (NRows = NADM) And TblSorted(DS_ADM, 0, 1);
  ViewInit(Vw[1], VK_TABLE, DS_VR); Vw[1].SortCol := 1;
  BuildRows(Vw[1]);
  Ok := Ok And (NRows = NVR) And TblSorted(DS_VR, 1, 1) And (VY1[Rows[NVR - 1]] = 0);
  Vw[1].SortCol := 2; Vw[1].SortDir := -1;
  BuildRows(Vw[1]);
  Ok := Ok And TblSorted(DS_VR, 2, -1);
  Check('TEST3 tris', Ok, 'emplacement, date decroissante, nom, mandat, pays');

  { 4 : filtres }
  ViewInit(Vw[1], VK_TABLE, DS_DATES);
  Vw[1].FCent := 18;
  BuildRows(Vw[1]);
  N := NRows;
  Vw[1].FCent := 0; Vw[1].FReg := 1;
  BuildRows(Vw[1]);
  M := NRows;
  Vw[1].FCent := 20; Vw[1].FReg := 4;
  BuildRows(Vw[1]);
  Check('TEST4 filtres', (N = E_C18) And (M = E_R1) And (NRows = E_C20R4),
        'XVIIIe siecle ' + IStr(N) + ', Europe occ. ' + IStr(M) + ', XXe et Am. du Nord ' + IStr(NRows));

  { 5 : recherche par mot-cle }
  SearchKeyword('guerre', False, False, 15, 15);
  S := RsSecCounts;
  Check('TEST5 mot-cle guerre', S = E_GUERRE, S);
  SearchKeyword('Paris', False, True, 15, 1);
  Check('TEST6 mot entier Paris', RsCount = E_PARIS, IStr(RsCount));
  SearchKeyword('Guerre', True, False, 15, 15);
  S := RsSecCounts;
  Check('TEST7 casse respectee Guerre', S = E_GUERRE2, S);
  SearchKeyword('revolution', False, True, 4, 9);
  S := RsSecCounts;
  Check('TEST8 sans accents revolution', S = E_REVOL, S);

  { 9 : periode, lieu, annee, personnage, avancee }
  SearchPeriod(1789, 1799, 7, 'P');
  S := RsSecCounts;
  Check('TEST9 periode 1789-1799', S = E_PER, S);
  SearchPlace('', 0, E_FRANCE);
  S := RsSecCounts;
  Check('TEST10 lieu France', S = E_PLFRA, S);
  SearchPlace('quebec', 0, 0);
  S := RsSecCounts;
  Check('TEST11 lieu Quebec (sans accent)', S = E_PLQUE, S);
  SearchYear(1789, 2);
  S := RsSecCounts;
  Check('TEST12 que s''est-il passe en 1789', S = E_Y1789, S);
  SearchPerson('Nelson', True, True, True);
  S := RsSecCounts;
  Check('TEST13 personnage Nelson', S = E_NELSON, S);
  SearchAdvanced('bataille', False, False, 1700, 1799, '', 0, 0, 7);
  S := RsSecCounts;
  Check('TEST14 avancee bataille 1700-1799', S = E_ADV, S);

  { 15 : tableaux }
  GridProg(0);
  Ok := (GN = E_NCENT + 1) And (GCell(GN - 1, 2) = IStr(ND));
  GridProg(3);
  Ok := Ok And (GN = (YMAX Div 10) - (YMIN Div 10) + 2) And (GCell(GN - 1, 1) = IStr(ND));
  GridCross;
  N := 0;
  For K := 0 To NREG - 1 Do
  Begin
    ParseInt(GCell(K, CentOf(YMAX) - CentOf(YMIN) + 2), V);
    N := N + V;
  End;
  Ok := Ok And (N = ND) And (GCell(NREG, CentOf(YMAX) - CentOf(YMIN) + 2) = IStr(ND));
  Check('TEST15 progression et tableau croise', Ok, 'cumul ' + IStr(ND) + ', croise ' + IStr(N));
  GridMand;
  Ok := (GN = NVG + 1) And (GCell(GN - 1, 1) = IStr(NVR)) And (GCell(GN - 1, 3) = E_MANDAVG);
  GridLong;
  Ok := Ok And (GN = NADM + 1) And (GCell(GN - 1, 4) = E_AGEAVG);
  Check('TEST16 mandats et longevite', Ok, 'moyennes ' + GCell(GN - 1, 4) + ' ans (amiraux)');
  CpA1 := 1700; CpA2 := 1799; CpB1 := 1800; CpB2 := 1899;
  GridCmpP;
  Ok := (GCell(2, 1) = IStr(E_N18)) And (GCell(2, 2) = IStr(E_N19));
  CrA := 1; CrB := 4;
  GridCmpR;
  Ok := Ok And (GCell(GN - 1, 1) = IStr(E_R1)) And (GCell(GN - 1, 2) = IStr(E_R4));
  Check('TEST17 comparaisons', Ok, IStr(E_N18) + ' / ' + IStr(E_N19) + ' ; ' + GCell(GN - 1, 1) + ' / ' + GCell(GN - 1, 2));
  GridSum; Ok := GN > 20;
  GridRich; Ok := Ok And (GN > 20);
  GridMulti; Ok := Ok And (GN = E_MULTI);
  Check('TEST18 statistiques', Ok, IStr(E_MULTI) + ' annees a plusieurs evenements');

  { 19 : bornes }
  Ok := (Not ParseInt('', V)) And (Not ParseInt('abc', V)) And (Not ParseInt('12a', V)) And ParseInt(' 1789 ', V) And (V = 1789);
  Ok := Ok And (CentOf(0) = 0) And (CentOf(1) = 1) And (CentOf(100) = 1) And (CentOf(101) = 2) And (CentOf(2000) = 20);
  SearchYear(0, 0); Ok := Ok And (RsCount = 0);
  SearchYear(9999, 5); Ok := Ok And (RsCount = 0);
  SearchKeyword('', False, False, 15, 15); Ok := Ok And (RsN = 0);
  SearchKeyword('   ', False, False, 15, 15); Ok := Ok And (RsN = 0);
  SearchPeriod(2050, 2100, 7, 'P'); Ok := Ok And (RsCount = 0);
  Ok := Ok And Match('VICE-ROI', 'ROI', False, True) And Not Match('ROIS', 'ROI', False, True);
  Ok := Ok And Match('L''ETE', 'ETE', False, True) And Not Match('Guerre', 'guerre', True, False);
  Ok := Ok And (Fold('d'#130'j'#133' '#135'a') = 'DEJA CA');
  N := 0;
  For K := 1 To NADM Do N := MaxI(N, Length(TxHead(ATx[K], 250)));
  Ok := Ok And (N <= 250);
  Ok := Ok And YearsIn('XVe si'#138'cle (1401-1500)', A, B) And (A = 1401) And (B = 1500);
  Ok := Ok And Not YearsIn('Total', A, B);
  Check('TEST19 bornes et cas limites', Ok, 'annees 0 et 9999, mot vide, texte de ' + IStr(N) + ' car.');

  { 20 : mise en forme des pages }
  Ok := True; M := 0; N := 0;
  For K := 0 To NPAGES - 1 Do
  Begin
    LayoutPage(K, CW - SBW - 40);
    If (LyN < 3) Or (LyN >= MAXLY) Then Ok := False;
    For I := 0 To LyN - 1 Do
    Begin
      If LyX[I] Div 8 + Length(LyS[I]) > (CW - SBW - 40) Div 8 Then Ok := False;
      If (K = 0) And (LyLink[I] > 0) Then Inc(N);
    End;
    M := M + LyN;
  End;
  Ok := Ok And (N = E_LINKS);
  LayoutPage(4, CW - SBW - 40);
  Ok := Ok And (LyCountHits(Fold('sociales')) > 0);
  Check('TEST20 pages', Ok, IStr(M) + ' lignes, ' + IStr(N) + ' liens dans l''introduction');

  { 21 : rendu de toutes les vues dans l'image en memoire }
  Ok := True;
  NVw := 0; CurV := 1;
  For K := 1 To 3 Do
  Begin
    Dummy := ViewOpen(VK_TABLE, K);
    ViewActivate;
    RenderAll;
    If FbColors < 4 Then Ok := False;
  End;
  For K := CH_HIST To CH_CUM Do
  Begin
    Dummy := ViewOpen(VK_CHART, K);
    Vw[CurV].Opt := 1;
    ViewActivate;
    RenderAll;
    If FbColors < 5 Then Ok := False;
  End;
  N := NVw;
  For K := GR_PROG To GR_CMPR Do
  Begin
    Dummy := ViewOpen(VK_GRID, K);
    ViewActivate;
    RenderAll;
    If FbColors < 4 Then Ok := False;
  End;
  Ok := Ok And (NVw = MAXV) And (N = 10);
  OpenPageAt(3, 0, 'sources');
  RenderAll;
  If FbColors < 4 Then Ok := False;
  Check('TEST21 rendu des vues', Ok, IStr(NVw) + ' vues ouvertes');

  { 22 : donnees des graphiques }
  Dummy := ViewOpen(VK_CHART, CH_PIE); Vw[CurV].Opt := 1; ViewActivate;
  ChartGrid;
  N := 0;
  For K := 0 To GN - 2 Do Begin ParseInt(GCell(K, 1), V); N := N + V; End;
  Dummy := ViewOpen(VK_CHART, CH_CUM); ViewActivate;
  ChartGrid;
  Ok := (N = ND) And (GCell(GN - 1, 2) = IStr(ND));
  Dummy := ViewOpen(VK_CHART, CH_HIST); Vw[CurV].UnitK := 3; ViewActivate;
  ChartGrid;
  Ok := Ok And (GCell(GN - 1, 1) = IStr(ND));
  Dummy := ViewOpen(VK_CHART, CH_FRISE); ViewActivate;
  Vw[CurV].FrSpan := 10; Vw[CurV].Sel := ND;
  FrShowSel(Vw[CurV]);
  Ok := Ok And (Vw[CurV].FrY0 + Vw[CurV].FrSpan <= YMAX + 10) And (Vw[CurV].FrY0 <= DY1[ND]);
  Vw[CurV].Sel := 1;
  FrShowSel(Vw[CurV]);
  Ok := Ok And (Vw[CurV].FrY0 >= YMIN - 10);
  Check('TEST22 donnees des graphiques', Ok, 'secteurs ' + IStr(N) + ', cumul ' + IStr(ND));

  { 23 : exportation dans des fichiers }
  Dummy := ViewOpen(VK_TABLE, DS_DATES); ViewActivate;
  Ok := ExportFile('C:\HISTTST.CSV', FMT_CSV, 0);
  Lines := FileLines('C:\HISTTST.CSV', Sz);
  Ok := Ok And (Lines = ND + 1);
  S := IStr(Lines) + ' lignes CSV';
  Dummy := ViewOpen(VK_GRID, GR_CROSS); ViewActivate;
  Ok := Ok And ExportFile('C:\HISTTST.HTM', FMT_HTM, 0);
  Lines := FileLines('C:\HISTTST.HTM', Sz);
  Ok := Ok And (Lines > 15) And (Sz > 1000);
  S := S + ', ' + IStr(Sz) + ' octets HTML';
  OpenPageAt(0, 0, '');
  Ok := Ok And ExportFile('C:\HISTTST.TXT', FMT_TXT, 0);
  Lines := FileLines('C:\HISTTST.TXT', Sz);
  Ok := Ok And (Lines > 20);
  S := S + ', ' + IStr(Lines) + ' lignes de texte';
  SearchYear(1789, 0);
  Ok := Ok And ExportFile('C:\HISTTST.TXT', FMT_TXT, 1);
  Ys := FileLines('C:\HISTTST.TXT', Sz);
  Ok := Ok And (Ys > RsCount);
  Assign(ExpF, 'C:\HISTTST.CSV'); Erase(ExpF); If IOResult <> 0 Then;
  Assign(ExpF, 'C:\HISTTST.HTM'); Erase(ExpF); If IOResult <> 0 Then;
  Assign(ExpF, 'C:\HISTTST.TXT'); Erase(ExpF); If IOResult <> 0 Then;
  Check('TEST23 exportation', Ok, S);

  { 24 : presse-papiers (texte prepare) }
  ClipBegin; WriteRecord(DS_DATES, 1); N := ClipN;
  ClipBegin; WriteRecord(DS_VR, 1); M := ClipN;
  Dummy := ViewOpen(VK_TABLE, DS_DATES); ViewActivate;
  ClipBegin; WriteView(FMT_TXT); ClipEnd('Essai');
  Check('TEST24 presse-papiers', (N > 40) And (M > 40) And ClipCut And (ClipN >= SizeOf(ClipB) - 2),
        IStr(N) + ' et ' + IStr(M) + ' car., tableau complet tronque a 32 Ko');

  { 25 : recherche dans la vue et fenetres }
  FindKey := 'lexington'; FindCase := False; FindWord := True;
  Ok := DoFind(False) And (Pos('Lexington', LocN[DLoc[Rows[Vw[CurV].Sel]]]) > 0);
  FindKey := 'zzzqqq';
  Ok := Ok And Not DoFind(False);
  K := NVw;
  Command(CM_WCLOSE);
  Ok := Ok And (NVw = K - 1);
  Command(CM_WCLOSEALL);
  Ok := Ok And (NVw = 1) And (Vw[1].Kind = VK_TABLE) And (Vw[1].Par = DS_DATES);
  Check('TEST25 rechercher et fenetres', Ok, 'Lexington, fermer, fermer toutes');

  Log('HISTORY : ' + IStr(TOk) + '/' + IStr(TTot) + ' essais reussis');
End;

{ ==================================================================== }
{ Programme principal                                                   }
{ ==================================================================== }

Var
  Fl, Fw, Fh, ScrW, ScrH, X, Y, K : LongInt;
  Rc : Array[0..3] Of LongInt;
  Arg : String;
  WantHelp : Boolean;

Begin
  InitFold;
  TestMode := False; WantHelp := False;
  For K := 1 To ParamCount Do
  Begin
    Arg := UpStr(ParamStr(K));
    If Arg = '/TEST' Then TestMode := True
    Else If (Arg = '/?') Or (Arg = '-?') Or (Arg = '/H') Then WantHelp := True;
  End;
  OsHab := 0; OsHmq := 0; OsFrame := 0; OsClient := 0; OsMenu := 0;
  InDlg := 0; MenuUp := 0; TimerOn := 0; PopH := 0; Capt := 0; FrPlay := False;
  PmLevel := 0; PmTopFr := 0; RsDepth := 0; RsCl := 0; DtCl := 0; DtN := 0;
  StatMsg := ''; TypeYear := ''; TypeTick := 0; FindKey := ''; FindCase := False; FindWord := False;
  LastKey := ''; LastPlace := ''; LastPers := ''; LastA := ''; LastB := ''; LastDec := '';
  LastFields := 0; LastSrc := 0; LastCent := 0; LastReg := 0; LastCtry := 0; LastPSrc := 0; LastNear := 2;
  LastCase := False; LastWhole := False; LastYear := 1789;
  SdDir := '';
  CmpSer[1] := 1; CmpSer[2] := 2; CmpSer[3] := 4; CmpSer[4] := 0;
  CpA1 := 1700; CpA2 := 1799; CpB1 := 1800; CpB2 := 1899;
  CrA := 1; CrB := 4;
  LyN := 0; LyPage := -1; GN := 0; NRows := 0; NGt := 0; RsN := 0;
  For K := 1 To ND Do MaskD[K] := False;
  NVw := 1; CurV := 1;
  ViewInit(Vw[1], VK_TABLE, DS_DATES);
  InitFont;
  InitBmi(CW, CH, LongInt(@Bmi));

  If TestMode Then
  Begin
    RunTests;
    Halt(0);
  End;

  OsHab := WinInitialize(0);
  OsHmq := WinCreateMsgQueue(OsHab, 64);
  Dummy := WinRegisterClass(OsHab, OsZ('HISTORY'), LongInt(@ClientProc), 0, 0);
  Dummy := WinRegisterClass(OsHab, OsZ('HISTFORM'), LongInt(@FmProc), 0, 0);
  Dummy := WinRegisterClass(OsHab, OsZ('HISTTEXT'), LongInt(@TdProc), 0, 0);
  Dummy := WinRegisterClass(OsHab, OsZ('HISTRES'), LongInt(@RsProc), 0, 0);
  Dummy := WinRegisterClass(OsHab, OsZ('HISTDET'), LongInt(@DtProc), 0, 0);
  Dummy := WinRegisterClass(OsHab, OsZ('HISTSAVE'), LongInt(@SdProc), 0, 0);
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_MINBUTTON Or FCF_TASKLIST Or FCF_DLGBORDER;
  OsFrame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), OsZ('HISTORY'),
    OsZ2('Histoire'), 0, 0, 0, LongInt(@OsClient));
  BuildMenuBar;
  ViewActivate;
  MenuInit;
  Rc[0] := 0; Rc[1] := 0; Rc[2] := CW; Rc[3] := CH;
  Dummy := WinCalcFrameRect(OsFrame, LongInt(@Rc), 0);
  Fw := Rc[2] - Rc[0]; Fh := Rc[3] - Rc[1];
  ScrW := WinQuerySysValue(HWND_DESKTOP, 20); ScrH := WinQuerySysValue(HWND_DESKTOP, 21);
  X := (ScrW - Fw) Div 2; Y := (ScrH - Fh) Div 2;
  If X < 0 Then X := 0;
  If Y < 0 Then Y := ScrH - Fh;
  Dummy := WinSetWindowPos(OsFrame, HWND_TOP, X, Y, Fw, Fh,
    SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE);
  Dummy := WinSetFocus(HWND_DESKTOP, OsClient);
  If WantHelp Then
    Dummy := PmBox('Histoire', 'HISTORY : ouvre le Dictionnaire des dates.'#13 +
                   'HISTORY /TEST : essais automatiques, r'#130'sultat sur COM1.', MB_OK Or MB_INFORMATION);
  While WinGetMsg(OsHab, LongInt(@Qmsg), 0, 0, 0) <> 0 Do
    Dummy := WinDispatchMsg(OsHab, LongInt(@Qmsg));
  If TimerOn <> 0 Then Dummy := WinStopTimer(OsHab, OsClient, 1);
  Dummy := WinDestroyWindow(OsFrame);
End.
