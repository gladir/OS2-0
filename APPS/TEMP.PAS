{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: TEMP - Statistiques de temperature : temperatures
                mensuelles (moyennes, minimums, maximums) de 249 pays et
                territoires, graphiques en colonnes, tableaux,
                comparaisons, classements et conversions (dossier Science).
}

{ Statistiques de temperature est une application Presentation Manager
  d'OS2-Zero construite sur TEMP.PAS du depot METEOPOLIS de l'auteur
  (https://www.gladir.com/meteopolis), une commande qui affichait les
  temperatures mensuelles d'un pays ou d'une capitale a l'ecran, en SQL
  ou en XML. Le menu Outils reprend les conversions de CONVERS.PAS du
  meme depot.

  Donnees : les 249 pays et territoires de TEMP.PAS (nom, capitale,
  latitude et longitude en degres et minutes, superficie en km2, 12
  temperatures moyennes, 12 minimums et 12 maximums mensuels). La
  moyenne est celle de la capitale (comme l'indiquait l'original). Les
  tables ont ete produites par un petit generateur hote (hors du depot)
  qui relit TEMP.PAS : les noms sont gardes en page de code 850 (comme
  dans l'original), les temperatures en dixiemes de degre Celsius
  (entiers : aucun calcul en virgule flottante pour l'affichage), les
  positions en minutes d'arc (sud et ouest negatifs). Les valeurs sont
  celles de la source, sans retouche : pour certains mois, la moyenne
  de la capitale sort de l'intervalle minimum - maximum du pays.

  Fenetre principale (632 x 428 points, tient en 640 x 480) : barre
  d'outils en haut, liste des pays a gauche (avec une zone de recherche :
  les lettres tapees filtrent la liste, sans tenir compte des accents ni
  de la casse), vue a droite, barre d'etat en bas. Tout est dessine dans
  une image 8 bits en memoire (palette des 16 couleurs du VGA, police
  8 x 16 du VGA obtenue par VioGetFont, donc avec les accents) recopiee
  par GpiDrawBits dans WM_PAINT. Vues :
    - Moyennes mensuelles : graphique en colonnes des 12 moyennes,
      colonnes colorees selon la temperature, trait pointille de la
      moyenne annuelle, valeurs au-dessus des colonnes ;
    - Minimums, moyennes et maximums : colonnes groupees par mois
      (bleu, vert, rouge), legende ;
    - Tableau mensuel : minimum, moyenne, maximum, ecart et ecart a la
      moyenne annuelle de chaque mois, ligne de l'annee ;
    - Comparaison : jusqu'a quatre pays, colonnes groupees par mois
      (moyennes, minimums ou maximums), legende avec la moyenne annuelle ;
    - Classement : les 249 pays tries selon la moyenne annuelle, le mois
      le plus chaud, le mois le plus froid, l'amplitude, le maximum ou le
      minimum absolu (barres horizontales, defilement, ordre inverse) ;
    - Monde : carte des capitales (projection equirectangulaire,
      couleur selon la moyenne annuelle, clic : choisir le pays) et
      histogramme de la repartition des moyennes annuelles par tranches
      de 5 degres.
  En tete des vues d'un pays : nom, capitale, coordonnees, superficie,
  moyenne annuelle, mois le plus chaud et le plus froid, amplitude. Le
  survol d'une colonne montre ses valeurs dans la barre d'etat. Unites :
  degres Celsius, Fahrenheit ou kelvins (axes et valeurs convertis).

  Menus : Fichier (exporter le pays ou tous les pays en texte, CSV,
  SQL, XML ou HTML dans une boite Enregistrer sous ; Quitter), Edition
  (copier la fiche ou le tableau, rechercher un pays, pays precedent et
  suivant), Affichage (vues, unites, valeurs, quadrillage, moyenne
  annuelle), Analyse (fiche du pays, comparer des pays, criteres de
  classement, statistiques mondiales), Outils (conversion de
  temperatures entre Celsius, Fahrenheit, Kelvin, Rankine, Reaumur,
  Newton, Delisle et Romer, d'apres CONVERS.PAS ; table de conversion ;
  formules) et Aide. Bouton 2 : menu surgissant de la vue. Les boites
  de dialogue sont des fenetres de PM construites en memoire, modales.

  Ligne de commande (celle de TEMP.PAS est conservee) :
    TEMP                         ouvre la fenetre (Canada)
    TEMP pays|capitale           ouvre la fenetre sur ce pays
    TEMP pays|capitale /SQL      sortie SQL (INSERT INTO), sans fenetre
    TEMP pays|capitale /XML      sortie XML, sans fenetre
    TEMP pays|capitale /TEXTE    sortie texte de l'original, sans fenetre
    TEMP /LISTE                  liste des pays et des capitales
    TEMP /CONV:valeur,unite      conversions de CONVERS.PAS (C F K R RE N DE RO)
    TEMP ... /F ou /K            unite de la fenetre (Fahrenheit, kelvins)
    TEMP ... /TABLEAU /MMX /COMPARER /CLASSEMENT /MONDE : vue de depart
    TEMP /TEST                   essais automatiques, resultat sur COM1
    TEMP /?                      aide
  Un nom de pays de plusieurs mots s'ecrit entre guillemets ou avec des
  soulignes (ex. TEMP Costa_Rica). Comme l'original, ANTARTIQUE est
  accepte pour ANTARCTIQUE (avec un avertissement).
}

Program Temp;

{$R-,S-,I-}

Type
  TBytes = Array[0..$3FFFFFFF] Of Byte;
  PBytes = ^TBytes;

Const
  PROG_NAME = 'Statistiques de temp'#130'rature';
  PROG_VER = '1.00';

  { zone client de la fenetre principale }
  CW = 632; CH = 428;
  BARH = 28;                 { barre d'outils }
  STH = 22;                  { barre d'etat }
  VTOP = BARH;               { haut des vues }
  VBOT = CH - STH;           { bas des vues (exclu) }
  LSTW = 184;                { liste des pays }
  SBW = 16;                  { barre de defilement }
  ROWH = 16;
  VX = LSTW + 4;             { gauche de la vue }
  SRCH = 26;                 { zone de recherche au-dessus de la liste }
  HDRH = 70;                 { en-tete du pays }

  { couleurs (palette VGA) }
  cNoir = 0; cBleu = 1; cVert = 2; cCyan = 3; cRouge = 4; cMagenta = 5; cBrun = 6; cGris = 7;
  cGrisF = 8; cBleuC = 9; cVertC = 10; cCyanC = 11; cRougeC = 12; cMagentaC = 13; cJaune = 14;
  cBlanc = 15;

  { vues }
  V_AVG = 1; V_MMX = 2; V_TAB = 3; V_CMP = 4; V_RANK = 5; V_WORLD = 6;
  { unites }
  U_C = 0; U_F = 1; U_K = 2;
  { criteres de classement }
  RK_MEAN = 0; RK_HOT = 1; RK_COLD = 2; RK_AMPL = 3; RK_ABSMAX = 4; RK_ABSMIN = 5;
  { formats d'exportation }
  FMT_TXT = 1; FMT_CSV = 2; FMT_SQL = 3; FMT_XML = 4; FMT_HTM = 5;
  { echelles de conversion (Outils) }
  NSC = 8;

  { commandes }
  CM_EXPONE = 101; CM_EXPALL = 102; CM_QUIT = 109;
  CM_COPY = 201; CM_COPYTAB = 202; CM_FIND = 203; CM_PREV = 204; CM_NEXT = 205;
  CM_VIEW = 300;             { + vue (1..6) }
  CM_UNIT = 310;             { + unite (0..2) }
  CM_VALUES = 320; CM_GRID = 321; CM_MEANLN = 322;
  CM_SHEET = 401; CM_CMPDLG = 402; CM_RANK = 410;  { + critere (0..5) }
  CM_RANKDESC = 420; CM_WSTATS = 421;
  CM_CMPAVG = 430; CM_CMPMIN = 431; CM_CMPMAX = 432;
  CM_CONV = 501; CM_CONVTAB = 502; CM_FORMULA = 503;
  CM_HELP = 601; CM_KEYS = 602; CM_CMDLINE = 603; CM_SOURCES = 604; CM_ABOUT = 605;

  { Presentation Manager }
  WM_CREATE = $0001; WM_SIZE = $0007; WM_COMMAND = $0020; WM_PAINT = $0023; WM_TIMER = $0024;
  WM_CLOSE = $0029; WM_QUIT = $002A; WM_CONTROL = $0030; WM_VSCROLL = $0031;
  WM_INITMENU = $0033; WM_MENUEND = $0035; WM_MOUSEMOVE = $0070; WM_BUTTON1DOWN = $0071;
  WM_BUTTON1UP = $0072; WM_BUTTON1DBLCLK = $0073; WM_BUTTON2DOWN = $0074; WM_CHAR = $007A;
  WM_USER = $1000;
  FCF_TITLEBAR = 1; FCF_SYSMENU = 2; FCF_MINBUTTON = $10; FCF_DLGBORDER = $100; FCF_TASKLIST = $800;
  HWND_DESKTOP = 1; HWND_TOP = 3;
  SWP_SIZE = 1; SWP_MOVE = 2; SWP_ZORDER = 4; SWP_SHOW = 8; SWP_ACTIVATE = $80;
  MIS_TEXT = 1; MIS_SEPARATOR = 4; MIS_SUBMENU = $10;
  MIA_CHECKED = $2000; MIA_DISABLED = $4000;
  MM_SETITEMATTR = $0192;
  MB_OK = 0; MB_YESNO = 4; MB_ICONQUESTION = $10; MB_ICONEXCLAMATION = $20; MB_INFORMATION = $30;
  MB_MOVEABLE = $4000; MBID_YES = 6;
  KC_CHAR = 1; KC_VIRTUALKEY = 2; KC_SHIFT = 8; KC_CTRL = $10; KC_ALT = $20; KC_KEYUP = $40;
  VK_BACKSPACE = 5; VK_TAB = 6; VK_BACKTAB = 7; VK_NEWLINE = 8; VK_ESC = $0F; VK_SPACE = $10;
  VK_PAGEUP = $11; VK_PAGEDOWN = $12; VK_END = $13; VK_HOME = $14; VK_LEFT = $15; VK_UP = $16;
  VK_RIGHT = $17; VK_DOWN = $18; VK_DELETE = $1B; VK_ENTER = $1E; VK_F1 = $20;
  SB_LINEUP = 1; SB_LINEDOWN = 2; SB_PAGEUP = 3; SB_PAGEDOWN = 4;
  WC_BUTTON = $FFFF0003; WC_COMBOBOX = $FFFF0002; WC_STATIC = $FFFF0005; WC_ENTRYFIELD = $FFFF0006;
  WC_LISTBOX = $FFFF0007;
  WS_VISIBLE = $80000000; WS_TABSTOP = $00020000; WS_GROUP = $00010000;
  BS_PUSHBUTTON = 0; BS_AUTOCHECKBOX = 2; BS_DEFAULT = $0400; CBS_DROPDOWNLIST = 4;
  SS_TEXT = 1; ES_AUTOSCROLL = 4; ES_MARGIN = 8;
  EM_SETTEXTLIMIT = $0143; EM_SETSEL = $0142;
  EN_CHANGE = 4;
  LM_INSERTITEM = $0161; LM_SELECTITEM = $0164; LM_QUERYSELECTION = $0165; LM_DELETEALL = $016E;
  LN_SELECT = 1; LN_ENTER = 5;
  BM_QUERYCHECK = $0124; BM_SETCHECK = $0125;
  CLR_PMWHITE = -2; CLR_PMBLACK = -1; CLR_DARKBLUE = 9; CLR_DARKGRAY = 8; CLR_PALEGRAY = 15;
  ID_POK = 1; ID_PCANCEL = 2;
  PmChW = 8; PmChH = 16;

  { pliage (sans accents, majuscules) de la page 850, de 128 a 165 }
  FoldHi : String[38] = 'CUEAAAACEEEIIIAAEAAOOOUUYOU'#155#156#157'x'#159'AIOUNN';

  { mois }
  MoisN : Array[0..11] Of String[9] = ('janvier', 'f'#130'vrier', 'mars', 'avril', 'mai', 'juin',
    'juillet', 'ao'#150't', 'septembre', 'octobre', 'novembre', 'd'#130'cembre');
  MoisC : Array[0..11] Of String[4] = ('Jan', 'F'#130'v', 'Mar', 'Avr', 'Mai', 'Jui',
    'Jul', 'Ao'#150, 'Sep', 'Oct', 'Nov', 'D'#130'c');
  { noms anglais (balises XML de l'original) et francais sans accents (SQL) }
  MoisE : Array[0..11] Of String[9] = ('January', 'February', 'March', 'April', 'May', 'June',
    'July', 'August', 'September', 'October', 'November', 'December');
  MoisS : Array[0..11] Of String[9] = ('Janvier', 'Fevrier', 'Mars', 'Avril', 'Mai', 'Juin',
    'Juillet', 'Aout', 'Septembre', 'Octobre', 'Novembre', 'Decembre');

  UnitS : Array[0..2] Of String[3] = (#248'C', #248'F', 'K');

  { echelles de temperature (Outils) }
  ScN : Array[0..NSC - 1] Of String[10] = ('Celsius', 'Fahrenheit', 'Kelvin', 'Rankine',
    'R'#130'aumur', 'Newton', 'Delisle', 'Romer');
  ScU : Array[0..NSC - 1] Of String[4] = (#248'C', #248'F', 'K', #248'Ra', #248'R'#130, #248'N', #248'De', #248'Ro');
  ScKey : Array[0..NSC - 1] Of String[10] = ('C', 'F', 'K', 'R', 'RE', 'N', 'DE', 'RO');

  RankN : Array[0..5] Of String[24] = ('Moyenne annuelle', 'Mois le plus chaud', 'Mois le plus froid',
    'Amplitude annuelle', 'Maximum absolu', 'Minimum absolu');

{ ==================================================================== }
{ Donnees : TEMP.PAS du depot METEOPOLIS                               }
{ ==================================================================== }

{ --- debut des donnees generees (outil hote, ne pas modifier a la main) --- }

Const
  NPAYS = 249;

  { nom du pays, capitale (page de code 850) }
  PNom : Array[0..NPAYS - 1] Of String[40] = (
    'Afghanistan',
    'Afrique du sud',
    'Albanie',
    'Algerie',
    'Allemagne',
    'Andorre',
    'Angola',
    'Anguilla',
    'Antarctique',
    'Antigua et Barbuda',
    'Arabie saoudite',
    'Argentine',
    'Armenie',
    'Aruba',
    'Australie',
    'Autriche',
    'Azerbaidjan',
    'Bahamas',
    'Bahrein',
    'Bangladesh',
    'Barbade',
    'Belgique',
    'Belize',
    'Benin',
    'Bermudes',
    'Bhutan',
    'Bielorussie',
    'Bolivie',
    'Bonaire',
    'Bosnie-Herzegovine',
    'Botswana',
    'Bresil',
    'Brunei Darussalam',
    'Bulgarie',
    'Burkina Faso',
    'Burundi',
    'Cambodge',
    'Cameroun',
    'Canada',
    'Cap-Vert',
    'Centrafrique',
    'Chili',
    'Chine',
    'Chypre',
    'Colombie',
    'Comores',
    'Congo-Brazzaville',
    'Coree du Nord',
    'Coree du Sud',
    'Costa Rica',
    'Cote d''Ivoire',
    'Croatie',
    'Cuba',
    'Curacao',
    'Danemark',
    'Djibouti',
    'Dominique',
    'Egypte',
    'Emirats arabes unis',
    'Equateur',
    'Erythree',
    'Espagne',
    'Estonie',
    'Etats-Unis',
    'Ethiopie',
    'Fidji',
    'Finlande',
    'France',
    'Gabon',
    'Gambie',
    'Georgie',
    'Georgie du Sud',
    'Ghana',
    'Gibraltar',
    'Grece',
    'Grenade',
    'Groenland',
    'Guadeloupe',
    'Guam',
    'Guatemala',
    'Guernesey',
    'Guinee',
    'Guinee equatoriale',
    'Guinee-Bissau',
    'Guyana',
    'Guyane',
    'Haiti',
    'Honduras',
    'Hong Kong',
    'Hongrie',
    'Ile Bouvet',
    'Ile Christmas',
    'Ile de Man',
    'Ile Heard',
    'Ile Norfolk',
    'Iles Aland',
    'Iles Caimans',
    'Iles Cocos',
    'Iles Cook',
    'Iles Feroe',
    'Iles Malouines',
    'Iles Mariannes du Nord',
    'Iles Marshall',
    'Iles mineures',
    'Iles Salomon',
    'Iles Turques-et-Caiques',
    'Iles Vierges',
    'Iles Vierges des Etats-Unis',
    'Inde',
    'Indonesie',
    'Irak',
    'Iran',
    'Irlande',
    'Islande',
    'Israel',
    'Italie',
    'Jamaique',
    'Japon',
    'Jersey',
    'Jordanie',
    'Kazakhstan',
    'Kenya',
    'Kirghizistan',
    'Kiribati',
    'Kosovo',
    'Koweit',
    'Laos',
    'Lesotho',
    'Lettonie',
    'Liban',
    'Liberia',
    'Libye',
    'Liechtenstein',
    'Lituanie',
    'Luxembourg',
    'Macao',
    'Macedoine',
    'Madagascar',
    'Malaisie',
    'Malawi',
    'Maldives',
    'Mali',
    'Malte',
    'Maroc',
    'Martinique',
    'Maurice',
    'Mauritanie',
    'Mayotte',
    'Mexique',
    'Micronesie',
    'Moldavie',
    'Monaco',
    'Mongolie',
    'Montenegro',
    'Montserrat',
    'Mozambique',
    'Myanmar',
    'Namibie',
    'Nauru',
    'Nepal',
    'Nicaragua',
    'Niger',
    'Nigeria',
    'Nioue',
    'Norvege',
    'Nouvelle-Caledonie',
    'Nouvelle-Zelande',
    'Oman',
    'Ouganda',
    'Ouzbekistan',
    'Pakistan',
    'Palaos',
    'Panama',
    'Papouasie-Nouvelle Guinee',
    'Paraguay',
    'Pays-Bas',
    'Perou',
    'Philippines',
    'Pitcairn',
    'Pologne',
    'Polynesie Francaise',
    'Porto Rico',
    'Portugal',
    'Qatar',
    'Republique democratique du congo',
    'Republique Dominicaine',
    'Republique Togolaise',
    'Reunion',
    'Roumanie',
    'Royaume-Uni',
    'Russie',
    'Rwanda',
    'Sahara Occidental',
    'Saint-Barthelemy',
    'Saint-Christophe-et-Nieves',
    'Saint-Marin',
    'Saint-Martin',
    'Saint-Pierre et Miquelon',
    'Saint-Vincent-et-les Grenadines',
    'Sainte-Helene',
    'Sainte-Lucie',
    'Salvador',
    'Samoa',
    'Samoa americaines',
    'Sao Tome-et-Principe',
    'Senegal',
    'Serbie',
    'Seychelles',
    'Sierra Leone',
    'Singapour',
    'Slovaquie',
    'Slovenie',
    'Somalie',
    'Soudan',
    'Sri Lanka',
    'Sud-Soudan',
    'Suede',
    'Suisse',
    'Surinam',
    'Svalbard et Ile Jan Mayen',
    'Swaziland',
    'Syrie',
    'Tadjikistan',
    'Taiwan',
    'Tanzanie',
    'Tchad',
    'Tchequie',
    'Terres australes francaises',
    'Territoire britannique de l''ocean Indien',
    'Territoire palestinien',
    'Thailande',
    'Timor Oriental',
    'Tokelau',
    'Tonga',
    'Trinidad et Tobago',
    'Tunisie',
    'Turkmenistan',
    'Turquie',
    'Tuvalu',
    'Ukraine',
    'Uruguay',
    'Vanuatu',
    'Vatican',
    'Venezuela',
    'Vietnam',
    'Wallis-et-Futuna',
    'Yemen',
    'Zambie',
    'Zimbabwe');
  PCap : Array[0..NPAYS - 1] Of String[30] = (
    'Kaboul',
    'Pretoria',
    'Tirana',
    'Alger',
    'Berlin',
    'Andorre-la-Vieille',
    'Luanda',
    'The Valley',
    '',
    'Saint John''s',
    'Riyad',
    'Buenos Aires',
    'Erevan',
    'Oranjestad',
    'Canberra',
    'Vienne',
    'Bakou',
    'Nassau',
    'Manama',
    'Dacca',
    'Bridgetown',
    'Bruxelles',
    'Belmopan',
    'Porto Novo',
    'Hamilton',
    'Thimphou',
    'Minsk',
    'Sucre',
    'Kralendijk',
    'Sarajevo',
    'Gaborone',
    'Brasilia',
    'Bandar Seri Begawan',
    'Sofia',
    'Ouagadougou',
    'Bujumbura',
    'Phnom Penh',
    'Yaound'#130,
    'Ottawa',
    'Praia',
    'Bangui',
    'Santiago du Chili',
    'P'#130'kin',
    'Nicosie',
    'Bogot'#160,
    'Moroni',
    'Brazzaville',
    'Pyongyang',
    'S'#130'oul',
    'San Jos'#130,
    'Yamoussoukro',
    'Zagreb',
    'La Havane',
    'Willemstad',
    'Copenhague',
    'Djibouti',
    'Roseau',
    'Le Caire',
    'Abu Dhabi',
    'Quito',
    'Asmara',
    'Madrid',
    'Tallinn',
    'Washington',
    'Addis-Abeba',
    'Suva',
    'Helsinki',
    'Paris',
    'Libreville',
    'Banjul',
    'Tbilissi',
    'Grytviken',
    'Accra',
    'Gibraltar',
    'Ath'#138'nes',
    'Saint-Georges',
    'Nuuk',
    'Basse-Terre',
    'Hag'#134't'#164'a',
    'Guatemala',
    'Saint-Pierre-Port',
    'Conakry',
    'Malabo',
    'Bissau',
    'Georgetown',
    'Cayenne',
    'Port-au-Prince',
    'Tegucigalpa',
    'Hong Kong',
    'Budapest',
    '',
    'Flying Fish Cove',
    'Douglas',
    '',
    'Kingston',
    'Mariehamn',
    'George Town',
    'West Island',
    'Avarua',
    'T'#162'rshavn',
    'Port Stanley',
    'Saipan',
    'Majuro',
    '',
    'Honiara',
    'Cockburn Town',
    'Road Town',
    'Charlotte Amalie',
    'New Delhi',
    'Jakarta',
    'Bagdad',
    'T'#130'h'#130'ran',
    'Dublin',
    'Reykjav'#161'k',
    'J'#130'rusalem',
    'Rome',
    'Kingston',
    'Tokyo',
    'Saint Helier',
    'Amman',
    'Astana',
    'Nairobi',
    'Bichkek',
    'Tarawa-Sud',
    'Pristina',
    'Kowe'#139't',
    'Vientiane',
    'Maseru',
    'Riga',
    'Beyrouth',
    'Monrovia',
    'Tripoli',
    'Vaduz',
    'Vilnius',
    'Luxembourg',
    'Macao',
    'Skopje',
    'Antananarivo',
    'Kuala Lumpur',
    'Lilongwe',
    'Mal'#130,
    'Bamako',
    'La Valette',
    'Rabat',
    'Fort-de-France',
    'Port-Louis',
    'Nouakchott',
    'Mamoudzou',
    'Mexico',
    'Palikir',
    'Chisinau',
    'Monaco',
    'Oulan-Bator',
    'Podgorica',
    'Plymouth',
    'Maputo',
    'Nay Pyi Taw',
    'Windhoek',
    'Yaren',
    'Katmandou',
    'Managua',
    'Niamey',
    'Abuja',
    'Alofi',
    'Oslo',
    'Noum'#130'a',
    'Wellington',
    'Mascate',
    'Kampala',
    'Tachkent',
    'Islamabad',
    'Melekeok - Palau State Capital',
    'Panam'#160,
    'Port Moresby',
    'Asunci'#162'n',
    'Amsterdam',
    'Lima',
    'Manille',
    'Adamstown',
    'Varsovie',
    'Papeete',
    'San Juan',
    'Lisbonne',
    'Doha',
    'Kinshasa',
    'Santo Domingo',
    'Lom'#130,
    'Saint-Denis',
    'Bucarest',
    'Londres',
    'Moscou',
    'Kigali',
    'La'#131'youne',
    'Gustavia',
    'Basseterre',
    'Saint-Marin',
    'Philipsburg',
    'Saint-Pierre',
    'Kingstown',
    'Jamestown',
    'Castries',
    'San Salvador',
    'Apia',
    'Pago Pago',
    'Sao Tom'#130,
    'Dakar',
    'Belgrade',
    'Victoria',
    'Freetown',
    'Singapour',
    'Bratislava',
    'Ljubljana',
    'Mogadiscio',
    'Khartoum',
    'Colombo',
    'Djouba',
    'Stockholm',
    'Berne',
    'Paramaribo',
    'Longyearbyen',
    'Mbabane',
    'Damas',
    'Douchanb'#130,
    'Taipei',
    'Dodoma',
    'Ndjamena',
    'Prague',
    'Port-aux-Fran'#135'ais',
    '',
    '',
    'Bangkok',
    'Dili',
    '',
    'Nuku''alofa',
    'Port-d''Espagne',
    'Tunis',
    'Achgabat',
    'Ankara',
    'Funafuti',
    'Kiev',
    'Montevideo',
    'Port-Vila',
    'Vatican City',
    'Caracas',
    'Hano'#139,
    'Mata-Utu',
    'Sanaa',
    'Lusaka',
    'Harare');
  { latitude et longitude en minutes d'arc (sud et ouest negatifs) }
  PLat : Array[0..NPAYS - 1] Of SmallInt = (
    2035, -1708, 2469, 1681, 3069, 2552, -672, 1093, -4515, 1041, 1433, -2305,
    2403, 751, -1611, 2861, 2408, 1493, 1562, 1421, 791, 3029, 1031, 559,
    1939, 1650, 3222, -977, 729, 2633, -1340, -854, 271, 2563, 734, -203,
    752, 441, 3743, 960, 396, -2202, 2080, 2110, 274, -712, -39, 2420,
    2154, 577, 452, 2669, 1291, 732, 3369, 708, 925, 1601, 1461, -106,
    910, 2393, 3515, 2217, 548, -994, 3897, 2773, -49, 806, 2539, -3403,
    477, 2167, 2296, 729, 4302, 971, 806, 946, 2974, 596, 98, 708,
    291, 237, 1143, 884, 1341, 2829, -3265, -629, 3254, -3183, -1741, 3611,
    1170, -728, -959, 3713, -3108, 1020, 606, 834, -553, 1260, 1080, 1082,
    1267, -151, 1993, 1945, 3205, 3897, 1885, 2512, 1086, 2093, 2953, 1876,
    2891, 10, 2472, -201, 2553, 1758, 1092, -1777, 3412, 2032, 387, 1580,
    2829, 3310, 2988, 1332, 2496, -1126, 246, -794, 192, 1054, 2156, 1907,
    878, -925, 1260, -769, 1417, 333, 2818, 2624, 2811, 2562, 1004, -1120,
    1149, -1377, -31, 1703, 772, 1056, 545, -1143, 3874, -1267, -2460, 1291,
    81, 2482, 1826, 338, 505, -389, -1407, 3127, -550, 772, -1469, 3115,
    -1066, 1093, 2373, 1519, -242, 1124, 517, -1266, 2756, 3277, 3691, -116,
    1453, 1074, 1035, 2636, 1082, 2817, 778, -717, 834, 827, -824, -762,
    51, 869, 2652, -421, 507, 81, 2919, 2768, 309, 927, 472, 471,
    3731, 2808, 235, 4799, -1591, 2088, 2331, 1416, -382, 926, 2988, -2625,
    381, 1912, 782, -527, -538, -1110, 641, 2033, 2338, 2337, -493, 2902,
    -1951, -999, 2514, 384, 958, -825, 915, -789, -1140);
  PLon : Array[0..NPAYS - 1] Of SmallInt = (
    4060, 1480, 1210, 99, 627, 95, 1072, -3784, 0, -3707, 2704, -3815,
    2706, -4197, 7996, 800, 2854, -4602, 3033, 5421, -3572, 268, -5310, 138,
    -3886, 5426, 1678, -3812, -4098, 1060, 1480, -3191, 6882, 1529, -93, 1795,
    6299, 740, -5809, -1440, 1256, -4416, 6249, 2006, -4457, 2632, 895, 7649,
    7664, -5055, -332, 987, -4772, -4136, 697, 2555, -3681, 1814, 3238, -4687,
    2387, -149, 1501, -5750, 2429, 10761, 1564, 132, 695, -918, 2602, -1927,
    -61, -321, 1428, -3701, -2530, -3676, 8687, -5413, -145, -677, 620, -910,
    -3535, -3184, -4382, -5175, 6848, 1170, 204, 6337, -273, 4393, 10077, 1209,
    -4834, 5812, -9552, -415, -3571, 8700, 10123, -322, 9674, -4260, -3840, -3888,
    4967, 7080, 2621, 3220, -494, -1141, 2104, 753, -4636, 8062, -128, 2227,
    4014, 2274, 4486, -10219, 1253, 2849, 6233, 1694, 1476, 2152, -565, 1036,
    573, 1434, 367, 6812, 1305, 2811, 6567, 2057, 4389, -239, 862, -424,
    -3661, 3600, -656, 2709, -6154, 9011, 1702, 445, 6230, 1164, -3731, 2131,
    5800, 1109, 10015, 5047, -5112, 484, 520, -10191, 1071, 9950, 10320, 3351,
    1938, 3873, 4161, 7975, -4806, 8904, -3507, 317, -4500, 7305, -7593, 1148,
    -8634, -3995, -470, 3071, 1305, -4209, 49, 3331, 1498, -205, 6306, 1792,
    -773, -3769, -3762, 747, -3784, -3380, -3677, -601, -3658, -5334, -10326, -10215,
    418, -866, 1254, 3074, -707, 6229, 1182, 898, 2771, 1813, 4846, 1802,
    1058, 493, -3361, 1529, 1887, 2343, 4275, 7246, 2093, 1124, 928, 3833,
    4312, 2093, 6089, 7540, -10311, -10487, -3673, 573, 3573, 2115, 10677, 1870,
    -3345, 10092, 747, -3994, 6348, -10630, 2911, 1671, 1748);
  { superficie en km2 }
  PSup : Array[0..NPAYS - 1] Of LongInt = (
    647500, 1219912, 28748, 2381740, 357021, 468, 1246700, 102, 14000000, 443,
    1960582, 2766890, 29800, 193, 7686850, 83858, 86600, 13940, 665, 144000,
    431, 30510, 22966, 112620, 53, 47000, 207600, 1098580, 322, 51129,
    600370, 8511965, 5770, 110910, 274200, 27830, 181040, 475440, 9984670, 4033,
    622984, 756950, 9596960, 9250, 1138910, 2170, 342000, 120540, 98480, 51100,
    322460, 56542, 110860, 444, 43094, 23000, 754, 1001450, 82880, 283560,
    121320, 504782, 45226, 9629091, 1127127, 18270, 337030, 643801, 267667, 11300,
    69700, 3903, 239460, 7, 131940, 344, 2166086, 1780, 549, 108890,
    78, 245857, 28051, 36120, 214970, 91000, 27750, 112090, 1092, 93030,
    49, 135, 572, 412, 34, 26, 262, 14, 240, 1399,
    12173, 477, 181, 40, 28450, 430, 153, 352, 3287590, 1919440,
    437072, 1648000, 70280, 103000, 20770, 301230, 10991, 377835, 116, 92300,
    2717300, 582650, 198500, 811, 10908, 17820, 236800, 30355, 64589, 10400,
    111370, 1759540, 160, 65200, 2586, 254, 25333, 587040, 329750, 118480,
    300, 1240000, 316, 446550, 1100, 2040, 1030700, 374, 1972550, 702,
    33843, 2, 1565000, 14026, 102, 801590, 678500, 825418, 21, 140800,
    129494, 1267000, 923768, 260, 324220, 19060, 268680, 212460, 236040, 447400,
    803940, 458, 78200, 462840, 406750, 41526, 1285220, 300000, 47, 312685,
    4167, 9104, 92391, 11437, 2345410, 48730, 56785, 2517, 237500, 244820,
    17125191, 26338, 266000, 21, 261, 61, 53, 242, 389, 410,
    616, 21040, 2944, 199, 1001, 196190, 88361, 455, 71740, 692,
    48845, 20273, 637657, 1861484, 65610, 644329, 449964, 41290, 163270, 62049,
    17363, 185180, 143100, 35980, 945087, 1284000, 78866, 7829, 60, 5970,
    514000, 15007, 10, 748, 5128, 163610, 488100, 780580, 26, 603700,
    176220, 12200, 1, 912050, 329560, 274, 527970, 752614, 390580);
  { temperatures en dixiemes de degre Celsius : 12 moyennes, 12 minimums,
    12 maximums (janvier a decembre) }
  PTmp : Array[0..NPAYS - 1, 0..35] Of SmallInt = (
    ({ Afghanistan }
     -45, -20, 20, 95, 130, 165, 180, 175, 135, 85, 30, -20,
     -40, -20, 30, 80, 120, 170, 200, 190, 150, 80, 20, -20,
     70, 80, 140, 210, 270, 320, 340, 330, 300, 230, 150, 110),
    ({ Afrique du sud }
     240, 239, 222, 193, 160, 132, 128, 159, 200, 220, 228, 232,
     180, 180, 160, 130, 80, 50, 50, 80, 120, 150, 160, 170,
     300, 300, 280, 260, 240, 210, 210, 240, 280, 290, 300, 300),
    ({ Albanie }
     71, 83, 113, 146, 187, 230, 253, 255, 216, 171, 126, 86,
     20, 30, 60, 90, 130, 170, 190, 180, 150, 110, 70, 30,
     120, 140, 170, 200, 250, 290, 320, 330, 280, 230, 180, 140),
    ({ Algerie }
     112, 114, 135, 154, 187, 225, 257, 266, 238, 203, 155, 124,
     50, 50, 70, 90, 120, 160, 190, 200, 180, 140, 100, 70,
     170, 170, 200, 220, 250, 290, 320, 330, 300, 270, 210, 180),
    ({ Allemagne }
     5, 15, 47, 96, 139, 173, 195, 192, 148, 97, 48, 16,
     -20, -20, 0, 40, 80, 120, 140, 140, 100, 60, 20, -10,
     30, 50, 90, 150, 200, 230, 250, 250, 200, 140, 80, 40),
    ({ Andorre }
     25, 30, 70, 90, 115, 165, 190, 180, 160, 110, 60, 25,
     -10, -10, 20, 40, 60, 100, 120, 120, 100, 60, 20, -10,
     60, 70, 120, 140, 170, 230, 260, 240, 220, 160, 100, 60),
    ({ Angola }
     273, 277, 281, 277, 266, 236, 218, 219, 233, 253, 265, 268,
     240, 250, 250, 250, 240, 210, 190, 190, 200, 230, 240, 240,
     300, 310, 310, 310, 290, 270, 250, 250, 260, 280, 290, 300),
    ({ Anguilla }
     260, 259, 262, 269, 278, 287, 288, 291, 290, 285, 276, 266,
     230, 230, 230, 240, 250, 260, 260, 260, 260, 260, 250, 240,
     290, 290, 290, 300, 300, 310, 310, 320, 320, 310, 300, 290),
    ({ Antarctique }
     -278, -405, -532, -570, -576, -586, -593, -590, -580, -514, -382, -277,
     -300, -430, -570, -610, -620, -630, -630, -630, -620, -540, -400, -290,
     -260, -380, -500, -530, -540, -540, -550, -550, -540, -480, -360, -260),
    ({ Antigua et Barbuda }
     254, 253, 257, 264, 272, 279, 280, 283, 281, 277, 269, 260,
     220, 220, 230, 230, 240, 250, 250, 250, 250, 240, 240, 230,
     280, 280, 290, 300, 300, 310, 310, 310, 310, 310, 300, 290),
    ({ Arabie saoudite }
     140, 167, 208, 263, 317, 344, 356, 354, 323, 272, 204, 156,
     70, 100, 140, 190, 240, 260, 270, 270, 240, 190, 130, 90,
     210, 240, 280, 340, 390, 430, 440, 440, 410, 360, 270, 220),
    ({ Argentine }
     250, 240, 224, 186, 154, 124, 113, 137, 152, 180, 210, 238,
     200, 190, 180, 140, 110, 80, 70, 90, 110, 140, 160, 190,
     300, 290, 270, 230, 190, 160, 150, 180, 200, 220, 260, 290),
    ({ Armenie }
     -24, 3, 61, 131, 174, 223, 264, 258, 209, 139, 66, 6,
     -80, -50, 10, 60, 110, 150, 190, 190, 130, 70, 0, -50,
     20, 60, 140, 200, 250, 310, 340, 340, 290, 220, 130, 40),
    ({ Aruba }
     276, 277, 282, 290, 294, 297, 296, 302, 302, 296, 288, 280,
     250, 250, 250, 260, 270, 270, 270, 270, 270, 270, 260, 250,
     300, 310, 310, 320, 320, 320, 320, 330, 330, 320, 320, 310),
    ({ Australie }
     214, 208, 179, 136, 100, 72, 62, 75, 104, 134, 165, 193,
     140, 140, 110, 70, 30, 20, 0, 10, 40, 70, 100, 120,
     290, 280, 250, 210, 170, 130, 120, 140, 170, 200, 230, 260),
    ({ Autriche }
     2, 18, 58, 109, 152, 190, 211, 208, 160, 105, 55, 10,
     -30, -20, 10, 50, 100, 140, 150, 150, 110, 60, 20, -20,
     30, 60, 110, 160, 210, 250, 270, 260, 210, 150, 90, 40),
    ({ Azerbaidjan }
     48, 51, 78, 119, 186, 237, 266, 266, 224, 166, 108, 68,
     20, 20, 40, 80, 140, 190, 220, 220, 180, 130, 80, 40,
     80, 80, 110, 160, 230, 290, 310, 320, 270, 200, 140, 100),
    ({ Bahamas }
     225, 228, 234, 250, 265, 282, 290, 291, 286, 273, 250, 235,
     180, 190, 190, 210, 220, 240, 250, 250, 250, 240, 210, 200,
     270, 270, 280, 290, 300, 320, 330, 330, 320, 310, 290, 270),
    ({ Bahrein }
     177, 188, 218, 265, 316, 343, 356, 356, 356, 302, 248, 199,
     150, 160, 180, 230, 270, 300, 320, 320, 300, 270, 220, 170,
     210, 220, 250, 310, 360, 390, 400, 390, 380, 340, 280, 230),
    ({ Bangladesh }
     196, 232, 271, 292, 293, 297, 295, 296, 294, 284, 254, 212,
     150, 180, 220, 250, 260, 270, 270, 270, 270, 250, 210, 170,
     250, 280, 320, 340, 330, 320, 320, 320, 320, 310, 290, 260),
    ({ Barbade }
     262, 261, 266, 272, 278, 280, 279, 278, 279, 278, 274, 268,
     230, 230, 230, 240, 250, 250, 250, 250, 250, 250, 240, 240,
     290, 290, 300, 300, 310, 310, 310, 310, 310, 310, 300, 300),
    ({ Belgique }
     37, 42, 70, 100, 134, 163, 185, 183, 152, 114, 72, 43,
     10, 10, 30, 50, 80, 110, 130, 130, 110, 80, 40, 20,
     60, 70, 110, 150, 180, 210, 240, 230, 200, 150, 100, 70),
    ({ Belize }
     230, 235, 250, 265, 280, 275, 270, 270, 270, 260, 244, 235,
     180, 180, 190, 200, 220, 230, 220, 220, 220, 210, 200, 190,
     280, 290, 310, 330, 340, 320, 320, 320, 320, 310, 290, 280),
    ({ Benin }
     280, 292, 294, 291, 284, 271, 264, 261, 266, 273, 284, 285,
     240, 260, 270, 260, 250, 240, 240, 240, 240, 250, 250, 250,
     320, 320, 320, 320, 310, 300, 290, 280, 290, 300, 320, 320),
    ({ Bermudes }
     184, 181, 181, 198, 220, 249, 271, 275, 267, 245, 217, 196,
     160, 150, 150, 170, 190, 220, 240, 250, 240, 220, 190, 170,
     210, 210, 210, 230, 250, 270, 300, 300, 290, 270, 240, 240),
    ({ Bhutan }
     45, 75, 100, 135, 180, 195, 200, 205, 190, 160, 115, 70,
     -30, 10, 40, 70, 130, 150, 150, 160, 150, 100, 50, -10,
     120, 140, 160, 200, 230, 240, 250, 250, 230, 220, 180, 150),
    ({ Bielorussie }
     -43, -37, 8, 79, 137, 171, 195, 186, 131, 68, 14, -27,
     -60, -60, -30, 30, 80, 120, 150, 140, 90, 40, -10, -50,
     -20, -10, 40, 130, 190, 220, 240, 240, 170, 100, 30, -10),
    ({ Bolivie }
     156, 153, 152, 149, 136, 129, 125, 136, 148, 160, 162, 163,
     110, 110, 100, 90, 70, 50, 50, 60, 80, 100, 100, 110,
     210, 200, 200, 210, 210, 200, 200, 210, 220, 220, 220, 220),
    ({ Bonaire }
     275, 275, 279, 287, 293, 295, 294, 300, 302, 298, 289, 280,
     250, 250, 250, 260, 270, 270, 270, 270, 280, 270, 260, 260,
     300, 300, 310, 310, 320, 320, 320, 330, 330, 320, 320, 310),
    ({ Bosnie-Herzegovine }
     -5, 20, 55, 95, 145, 170, 195, 195, 160, 115, 60, 5,
     -40, -20, 10, 40, 90, 110, 130, 130, 100, 60, 20, -30,
     30, 60, 100, 150, 200, 230, 260, 260, 220, 170, 100, 40),
    ({ Botswana }
     260, 258, 241, 207, 168, 139, 135, 168, 214, 243, 251, 257,
     200, 190, 180, 130, 80, 50, 40, 70, 120, 160, 180, 190,
     320, 320, 310, 280, 260, 230, 230, 260, 300, 320, 320, 320),
    ({ Bresil }
     235, 235, 234, 239, 212, 198, 195, 210, 233, 243, 236, 235,
     190, 180, 180, 180, 150, 130, 120, 130, 160, 180, 190, 190,
     280, 290, 280, 280, 270, 270, 270, 290, 300, 300, 290, 280),
    ({ Brunei Darussalam }
     270, 270, 280, 280, 280, 280, 270, 270, 270, 270, 270, 270,
     240, 240, 250, 250, 250, 240, 240, 240, 240, 240, 240, 240,
     300, 300, 310, 320, 320, 320, 320, 320, 320, 310, 310, 310),
    ({ Bulgarie }
     -8, 17, 61, 109, 155, 193, 215, 217, 172, 119, 60, 7,
     -60, -40, 0, 40, 90, 130, 140, 140, 100, 50, 10, -40,
     40, 70, 120, 170, 220, 260, 290, 290, 240, 180, 110, 50),
    ({ Burkina Faso }
     254, 283, 319, 337, 326, 302, 280, 270, 279, 299, 286, 261,
     180, 200, 250, 270, 270, 250, 230, 230, 230, 240, 210, 180,
     330, 360, 390, 400, 380, 350, 330, 310, 330, 360, 370, 340),
    ({ Burundi }
     240, 255, 240, 245, 245, 240, 230, 235, 250, 245, 240, 240,
     190, 190, 190, 200, 190, 180, 170, 170, 190, 190, 190, 190,
     290, 300, 290, 290, 300, 300, 290, 300, 310, 300, 290, 290),
    ({ Cambodge }
     270, 280, 295, 300, 295, 295, 290, 290, 280, 275, 265, 260,
     220, 230, 240, 250, 250, 250, 250, 250, 240, 240, 230, 220,
     320, 330, 350, 350, 340, 340, 330, 330, 320, 310, 300, 300),
    ({ Cameroun }
     248, 258, 257, 252, 249, 239, 233, 232, 237, 241, 245, 244,
     200, 210, 210, 200, 200, 200, 200, 200, 200, 200, 200, 200,
     300, 310, 300, 300, 290, 270, 260, 260, 270, 280, 290, 290),
    ({ Canada }
     -98, -83, -23, 61, 136, 187, 212, 200, 156, 87, 18, -52,
     -140, -130, -70, 10, 80, 130, 160, 140, 100, 40, -20, -90,
     -50, -30, 30, 110, 200, 240, 270, 260, 210, 130, 60, -10),
    ({ Cap-Vert }
     216, 214, 220, 218, 229, 236, 250, 262, 268, 261, 250, 234,
     190, 200, 200, 190, 210, 220, 230, 240, 240, 240, 220, 210,
     260, 270, 280, 280, 290, 300, 300, 300, 310, 310, 300, 280),
    ({ Centrafrique }
     262, 280, 285, 278, 273, 265, 258, 258, 263, 263, 266, 262,
     180, 210, 230, 220, 220, 220, 210, 210, 210, 210, 210, 190,
     340, 350, 340, 330, 320, 310, 300, 300, 310, 310, 320, 330),
    ({ Chili }
     219, 214, 198, 161, 127, 101, 94, 108, 132, 157, 184, 205,
     130, 120, 110, 80, 50, 30, 30, 40, 60, 80, 100, 120,
     310, 300, 290, 250, 200, 170, 160, 180, 210, 240, 270, 290),
    ({ Chine }
     -33, 1, 67, 143, 203, 249, 269, 258, 208, 132, 45, -16,
     -90, -60, 0, 80, 140, 190, 220, 210, 150, 70, -10, -70,
     20, 60, 130, 210, 270, 310, 320, 310, 270, 190, 100, 40),
    ({ Chypre }
     105, 113, 139, 173, 225, 269, 299, 297, 265, 221, 169, 124,
     50, 60, 80, 100, 150, 200, 230, 230, 200, 160, 110, 70,
     160, 170, 200, 240, 300, 340, 370, 370, 330, 280, 230, 180),
    ({ Colombie }
     135, 141, 144, 147, 147, 142, 138, 138, 137, 141, 142, 138,
     70, 80, 90, 100, 100, 90, 90, 90, 80, 80, 90, 80,
     200, 200, 200, 200, 200, 190, 190, 190, 200, 200, 200, 200),
    ({ Comores }
     278, 279, 281, 279, 271, 258, 250, 248, 254, 266, 280, 281,
     240, 240, 240, 240, 230, 220, 210, 200, 210, 230, 240, 240,
     310, 310, 320, 320, 310, 300, 290, 290, 300, 310, 320, 320),
    ({ Congo-Brazzaville }
     267, 271, 276, 277, 269, 246, 236, 245, 262, 266, 266, 265,
     220, 230, 230, 230, 220, 200, 190, 200, 210, 220, 220, 220,
     310, 320, 320, 330, 310, 290, 280, 290, 310, 310, 310, 310),
    ({ Coree du Nord }
     -56, -20, 39, 116, 174, 220, 248, 252, 201, 130, 49, -24,
     -100, -70, -10, 60, 120, 170, 210, 210, 150, 80, 0, -70,
     -10, 30, 90, 180, 230, 270, 290, 290, 250, 180, 100, 20),
    ({ Coree du Sud }
     -21, 6, 61, 126, 183, 229, 255, 263, 216, 150, 72, 0,
     -60, -40, 10, 70, 130, 180, 220, 230, 170, 100, 30, -40,
     20, 50, 110, 180, 240, 280, 290, 300, 260, 200, 120, 40),
    ({ Costa Rica }
     190, 190, 205, 215, 220, 215, 215, 210, 210, 205, 205, 190,
     140, 140, 150, 170, 170, 170, 170, 160, 160, 160, 160, 140,
     240, 240, 260, 260, 270, 260, 250, 260, 260, 250, 250, 240),
    ({ Cote d'Ivoire }
     265, 287, 289, 284, 280, 268, 260, 257, 266, 268, 268, 259,
     180, 210, 230, 230, 230, 220, 220, 210, 220, 220, 210, 190,
     350, 360, 350, 340, 330, 320, 300, 300, 310, 320, 330, 330),
    ({ Croatie }
     14, 34, 76, 124, 167, 206, 221, 220, 171, 123, 72, 22,
     -20, -10, 20, 70, 110, 150, 160, 160, 120, 80, 40, -10,
     50, 80, 130, 180, 220, 260, 280, 280, 220, 170, 110, 50),
    ({ Cuba }
     230, 232, 238, 254, 265, 276, 280, 284, 280, 268, 248, 234,
     190, 190, 190, 210, 220, 240, 240, 240, 240, 230, 210, 200,
     270, 280, 280, 300, 310, 320, 320, 320, 320, 300, 290, 270),
    ({ Curacao }
     272, 274, 278, 285, 291, 294, 292, 298, 299, 293, 285, 277,
     240, 240, 250, 260, 260, 260, 260, 270, 270, 260, 260, 250,
     300, 300, 310, 310, 320, 320, 320, 330, 330, 320, 310, 300),
    ({ Danemark }
     13, 13, 33, 74, 118, 153, 179, 177, 141, 95, 55, 26,
     -10, -10, 0, 30, 70, 110, 130, 140, 100, 70, 30, 0,
     40, 40, 70, 120, 160, 200, 220, 220, 180, 120, 80, 50),
    ({ Djibouti }
     255, 260, 270, 285, 310, 340, 365, 360, 330, 295, 270, 255,
     220, 230, 240, 250, 270, 290, 310, 310, 290, 260, 230, 220,
     290, 290, 300, 320, 350, 390, 420, 410, 370, 330, 310, 290),
    ({ Dominique }
     258, 257, 261, 270, 279, 283, 282, 283, 281, 280, 274, 264,
     220, 210, 220, 230, 240, 240, 240, 240, 240, 240, 230, 220,
     300, 300, 310, 310, 320, 320, 320, 320, 320, 320, 320, 310),
    ({ Egypte }
     144, 157, 184, 218, 257, 284, 294, 296, 280, 249, 202, 160,
     100, 110, 130, 160, 190, 220, 240, 240, 230, 200, 150, 110,
     190, 210, 240, 280, 320, 350, 350, 350, 330, 300, 250, 210),
    ({ Emirats arabes unis }
     192, 208, 237, 281, 321, 342, 361, 369, 342, 302, 253, 212,
     140, 150, 180, 210, 250, 270, 300, 300, 280, 240, 200, 160,
     240, 260, 300, 350, 390, 410, 420, 430, 410, 370, 310, 260),
    ({ Equateur }
     146, 146, 146, 146, 146, 145, 144, 147, 148, 147, 144, 144,
     100, 100, 100, 100, 100, 100, 90, 90, 90, 90, 100, 100,
     190, 190, 190, 190, 190, 190, 200, 200, 200, 200, 190, 190),
    ({ Erythree }
     145, 155, 170, 175, 180, 180, 165, 165, 160, 155, 150, 140,
     60, 70, 90, 100, 110, 110, 110, 110, 90, 90, 80, 60,
     230, 240, 250, 250, 250, 250, 220, 220, 230, 220, 220, 220),
    ({ Espagne }
     63, 76, 108, 132, 174, 228, 260, 258, 214, 158, 100, 70,
     20, 30, 50, 70, 110, 160, 190, 190, 150, 100, 50, 30,
     110, 130, 160, 190, 240, 300, 330, 330, 280, 210, 150, 110),
    ({ Estonie }
     -31, -36, -5, 51, 103, 145, 177, 166, 122, 66, 20, -10,
     -60, -60, -40, 10, 50, 100, 130, 120, 80, 40, 0, -30,
     -10, -10, 30, 90, 150, 190, 220, 210, 160, 90, 40, 10),
    ({ Etats-Unis }
     30, 45, 86, 146, 196, 246, 272, 264, 225, 160, 100, 54,
     -10, 0, 40, 90, 140, 200, 220, 220, 180, 110, 50, 10,
     70, 90, 140, 200, 250, 300, 320, 310, 270, 210, 150, 90),
    ({ Ethiopie }
     163, 175, 186, 188, 186, 175, 164, 162, 165, 166, 161, 155,
     90, 100, 120, 130, 130, 120, 120, 120, 120, 100, 90, 80,
     240, 250, 250, 250, 250, 230, 210, 200, 210, 230, 230, 230),
    ({ Fidji }
     265, 265, 265, 250, 240, 230, 230, 230, 230, 240, 245, 255,
     230, 230, 230, 220, 210, 200, 200, 200, 200, 210, 210, 220,
     300, 300, 300, 280, 270, 260, 260, 260, 260, 270, 280, 290),
    ({ Finlande }
     -38, -43, -10, 45, 104, 149, 180, 167, 120, 62, 18, -13,
     -60, -70, -40, 0, 60, 100, 140, 120, 80, 30, 0, -40,
     -10, -20, 20, 90, 150, 190, 220, 210, 160, 90, 40, 10),
    ({ France }
     46, 52, 83, 113, 149, 182, 205, 205, 165, 124, 79, 52,
     20, 20, 40, 60, 100, 130, 150, 140, 110, 80, 50, 20,
     80, 90, 130, 170, 200, 240, 260, 260, 220, 170, 110, 80),
    ({ Gabon }
     271, 275, 275, 273, 272, 261, 251, 253, 260, 263, 264, 268,
     240, 240, 240, 240, 240, 240, 230, 230, 240, 240, 230, 240,
     300, 310, 310, 310, 300, 290, 280, 280, 290, 290, 290, 300),
    ({ Gambie }
     250, 262, 268, 266, 270, 282, 276, 272, 273, 282, 272, 256,
     170, 180, 190, 200, 210, 240, 240, 230, 230, 230, 210, 180,
     330, 340, 350, 340, 330, 330, 320, 310, 310, 330, 340, 330),
    ({ Georgie }
     29, 38, 79, 136, 178, 223, 255, 252, 209, 151, 89, 49,
     -10, 0, 30, 80, 120, 160, 200, 200, 150, 100, 50, 10,
     70, 80, 130, 190, 230, 280, 310, 310, 260, 200, 130, 80),
    ({ Georgie du Sud }
     55, 65, 55, 35, 15, 0, 0, 5, 15, 25, 35, 45,
     30, 40, 30, 10, -10, -20, -20, -20, -10, 0, 10, 20,
     80, 90, 80, 60, 40, 20, 20, 30, 40, 50, 60, 70),
    ({ Ghana }
     286, 291, 293, 290, 283, 270, 261, 257, 267, 274, 283, 286,
     250, 260, 260, 260, 250, 240, 240, 230, 240, 240, 250, 250,
     320, 330, 330, 330, 320, 300, 290, 280, 300, 310, 320, 320),
    ({ Gibraltar }
     137, 140, 155, 169, 193, 220, 242, 247, 228, 199, 166, 146,
     110, 110, 130, 140, 160, 180, 200, 210, 200, 170, 140, 120,
     160, 170, 180, 200, 230, 260, 280, 280, 260, 230, 190, 170),
    ({ Grece }
     99, 104, 126, 159, 205, 254, 283, 285, 244, 199, 153, 116,
     70, 70, 90, 120, 160, 210, 230, 240, 200, 160, 120, 80,
     130, 140, 160, 200, 250, 300, 330, 330, 290, 240, 190, 150),
    ({ Grenade }
     265, 265, 269, 276, 281, 279, 277, 279, 283, 280, 276, 270,
     230, 230, 240, 250, 250, 250, 250, 250, 250, 250, 240, 240,
     300, 300, 300, 310, 310, 310, 310, 310, 320, 310, 310, 300),
    ({ Groenland }
     -75, -80, -80, -35, 5, 40, 70, 65, 35, -10, -35, -65,
     -100, -110, -110, -60, -20, 10, 40, 40, 10, -30, -60, -90,
     -50, -50, -50, -10, 30, 70, 100, 90, 60, 10, -10, -40),
    ({ Guadeloupe }
     250, 250, 250, 260, 270, 280, 280, 280, 280, 270, 270, 250,
     210, 210, 210, 220, 240, 240, 240, 240, 240, 230, 220, 210,
     290, 290, 300, 300, 310, 320, 320, 320, 320, 310, 310, 300),
    ({ Guam }
     268, 267, 272, 279, 283, 284, 279, 275, 275, 276, 279, 276,
     240, 240, 240, 250, 250, 250, 250, 250, 250, 250, 250, 250,
     300, 300, 300, 310, 310, 310, 310, 310, 310, 310, 300, 300),
    ({ Guatemala }
     180, 190, 205, 215, 215, 205, 205, 205, 200, 195, 185, 180,
     120, 130, 140, 150, 160, 160, 160, 160, 160, 150, 140, 130,
     240, 250, 270, 280, 270, 250, 250, 250, 240, 240, 230, 230),
    ({ Guernesey }
     69, 65, 78, 92, 121, 145, 166, 170, 155, 130, 100, 78,
     50, 46, 56, 66, 92, 115, 136, 141, 129, 108, 81, 60,
     87, 84, 100, 118, 149, 175, 195, 198, 180, 151, 118, 95),
    ({ Guinee }
     273, 278, 284, 287, 285, 273, 262, 260, 265, 271, 280, 279,
     230, 240, 250, 250, 250, 240, 240, 240, 240, 240, 250, 240,
     0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
    ({ Guinee equatoriale }
     271, 278, 278, 274, 270, 262, 256, 255, 257, 259, 265, 269,
     230, 240, 240, 240, 230, 230, 230, 230, 230, 230, 230, 230,
     310, 320, 310, 310, 300, 290, 280, 280, 280, 290, 300, 310),
    ({ Guinee-Bissau }
     258, 272, 284, 288, 288, 288, 276, 270, 276, 286, 283, 262,
     190, 200, 210, 220, 230, 250, 240, 240, 240, 250, 240, 200,
     330, 350, 350, 350, 340, 330, 310, 300, 310, 320, 330, 320),
    ({ Guyana }
     266, 266, 271, 273, 272, 271, 272, 278, 281, 283, 273, 270,
     230, 240, 240, 240, 240, 240, 230, 240, 240, 240, 240, 240,
     300, 300, 300, 310, 310, 310, 310, 320, 320, 320, 310, 300),
    ({ Guyane }
     264, 264, 268, 269, 268, 268, 268, 272, 274, 274, 272, 267,
     230, 240, 240, 240, 240, 230, 220, 220, 220, 220, 230, 230,
     290, 290, 300, 300, 300, 300, 310, 320, 320, 320, 320, 300),
    ({ Haiti }
     272, 269, 268, 275, 279, 292, 300, 294, 290, 284, 275, 268,
     230, 220, 220, 230, 230, 240, 250, 240, 240, 240, 230, 220,
     310, 320, 320, 320, 330, 340, 350, 350, 340, 330, 320, 320),
    ({ Honduras }
     200, 210, 230, 235, 240, 235, 230, 235, 235, 225, 210, 200,
     140, 150, 160, 170, 180, 180, 180, 180, 180, 180, 160, 150,
     260, 270, 300, 300, 300, 290, 280, 290, 290, 270, 260, 250),
    ({ Hong Kong }
     170, 170, 190, 230, 260, 280, 290, 290, 280, 260, 220, 180,
     150, 150, 170, 210, 240, 260, 270, 270, 260, 240, 200, 160,
     190, 190, 210, 250, 280, 300, 310, 310, 300, 280, 240, 200),
    ({ Hongrie }
     -6, 12, 56, 111, 157, 195, 214, 213, 162, 107, 54, 3,
     -40, -30, 0, 50, 100, 140, 150, 150, 100, 50, 20, -30,
     30, 60, 110, 170, 220, 260, 280, 280, 220, 160, 90, 30),
    ({ Ile Bouvet }
     21, 25, 19, 12, -3, -23, -33, -32, -29, -13, 0, 15,
     0, 2, -1, -6, -22, -40, -52, -54, -52, -35, -21, -8,
     42, 48, 48, 38, 16, -5, -13, -8, -6, 10, 21, 38),
    ({ Ile Christmas }
     255, 255, 255, 255, 260, 250, 245, 240, 240, 250, 250, 255,
     230, 230, 230, 230, 240, 230, 230, 220, 220, 230, 230, 230,
     280, 280, 280, 280, 280, 270, 260, 260, 260, 270, 270, 280),
    ({ Ile de Man }
     90, 80, 80, 90, 110, 130, 150, 160, 160, 140, 120, 100,
     30, 30, 30, 50, 70, 90, 110, 120, 110, 80, 60, 40,
     70, 70, 80, 100, 130, 140, 170, 170, 150, 120, 100, 80),
    ({ Ile Heard }
     46, 48, 49, 40, 29, 8, 7, 1, 0, 12, 19, 36,
     30, 31, 28, 19, 7, -6, -11, -14, -11, -2, 7, 21,
     64, 65, 63, 53, 37, 23, 22, 22, 22, 33, 41, 54),
    ({ Ile Norfolk }
     220, 225, 215, 200, 180, 170, 155, 155, 160, 175, 190, 205,
     190, 200, 190, 180, 160, 150, 130, 130, 130, 150, 160, 180,
     250, 250, 240, 220, 200, 190, 180, 180, 190, 200, 220, 230),
    ({ Iles Aland }
     -20, -30, -10, 30, 90, 130, 170, 160, 110, 70, 30, 0,
     -50, -60, -40, 0, 40, 80, 120, 110, 70, 40, 0, -30,
     0, 0, 20, 70, 130, 170, 200, 190, 140, 90, 50, 20),
    ({ Iles Caimans }
     256, 258, 261, 273, 280, 288, 291, 291, 289, 282, 272, 264,
     230, 230, 230, 240, 250, 260, 260, 260, 260, 250, 240, 230,
     290, 290, 290, 300, 310, 320, 320, 320, 320, 310, 300, 290),
    ({ Iles Cocos }
     265, 275, 275, 270, 265, 260, 250, 250, 255, 255, 260, 265,
     240, 250, 250, 250, 250, 240, 230, 230, 230, 230, 240, 240,
     290, 300, 300, 290, 280, 280, 270, 270, 280, 280, 280, 290),
    ({ Iles Cook }
     255, 260, 260, 250, 240, 230, 220, 220, 225, 230, 240, 250,
     230, 230, 230, 220, 210, 200, 190, 190, 190, 200, 210, 220,
     280, 290, 290, 280, 270, 260, 250, 250, 260, 260, 270, 280),
    ({ Iles Feroe }
     38, 34, 38, 52, 72, 91, 109, 111, 96, 74, 53, 42,
     20, 10, 20, 30, 50, 70, 90, 90, 80, 50, 30, 20,
     60, 60, 60, 70, 90, 110, 130, 130, 120, 90, 70, 60),
    ({ Iles Malouines }
     114, 109, 98, 73, 49, 28, 24, 33, 46, 68, 87, 100,
     70, 60, 60, 40, 20, 0, 0, 0, 10, 20, 40, 50,
     160, 160, 140, 110, 80, 50, 50, 60, 80, 110, 140, 150),
    ({ Iles Mariannes du Nord }
     260, 255, 265, 275, 275, 285, 275, 275, 275, 275, 275, 270,
     240, 230, 240, 250, 250, 260, 250, 250, 250, 250, 250, 250,
     280, 280, 290, 300, 300, 310, 300, 300, 300, 300, 300, 290),
    ({ Iles Marshall }
     275, 275, 275, 275, 275, 275, 275, 275, 275, 275, 275, 275,
     250, 250, 250, 250, 250, 250, 250, 250, 250, 250, 250, 250,
     300, 300, 300, 300, 300, 300, 300, 300, 300, 300, 300, 300),
    ({ Iles mineures }
     280, 280, 280, 280, 280, 290, 290, 290, 290, 290, 290, 280,
     280, 270, 270, 280, 280, 280, 280, 280, 280, 280, 280, 280,
     280, 280, 280, 280, 290, 290, 290, 290, 290, 290, 290, 280),
    ({ Iles Salomon }
     265, 265, 260, 260, 260, 255, 255, 255, 255, 260, 260, 260,
     230, 230, 220, 220, 220, 210, 210, 210, 210, 220, 220, 220,
     300, 300, 300, 300, 300, 300, 300, 300, 300, 300, 300, 300),
    ({ Iles Turques-et-Caiques }
     235, 235, 240, 250, 260, 270, 280, 280, 275, 270, 255, 240,
     200, 200, 200, 210, 220, 230, 240, 240, 230, 230, 220, 210,
     270, 270, 280, 290, 300, 310, 320, 320, 320, 310, 290, 270),
    ({ Iles Vierges }
     264, 264, 264, 275, 280, 291, 294, 295, 294, 289, 278, 269,
     240, 240, 240, 250, 260, 270, 270, 270, 270, 270, 260, 250,
     290, 290, 290, 300, 300, 310, 320, 320, 310, 310, 300, 290),
    ({ Iles Vierges des Etats-Unis }
     260, 261, 262, 270, 280, 290, 292, 292, 291, 285, 276, 267,
     230, 230, 230, 240, 250, 260, 260, 260, 260, 260, 250, 240,
     290, 290, 290, 300, 310, 320, 320, 320, 320, 310, 300, 300),
    ({ Inde }
     141, 177, 231, 291, 328, 333, 316, 305, 296, 262, 206, 156,
     80, 110, 160, 210, 260, 280, 270, 270, 250, 190, 130, 80,
     200, 250, 300, 370, 400, 390, 360, 340, 340, 330, 280, 230),
    ({ Indonesie }
     274, 270, 278, 282, 284, 280, 277, 278, 284, 284, 283, 279,
     240, 240, 240, 240, 240, 240, 230, 230, 240, 240, 240, 240,
     310, 300, 320, 320, 330, 320, 320, 330, 330, 330, 320, 320),
    ({ Irak }
     109, 133, 178, 233, 293, 338, 366, 360, 323, 257, 174, 123,
     50, 70, 110, 160, 220, 250, 280, 270, 230, 180, 110, 60,
     170, 200, 250, 310, 370, 420, 450, 450, 410, 340, 240, 180),
    ({ Iran }
     49, 70, 117, 173, 228, 282, 310, 302, 261, 197, 117, 67,
     10, 30, 70, 120, 170, 220, 250, 250, 210, 150, 80, 30,
     90, 110, 160, 220, 280, 340, 370, 360, 320, 250, 160, 100),
    ({ Irlande }
     53, 54, 64, 81, 107, 134, 152, 150, 130, 102, 73, 56,
     20, 20, 30, 40, 60, 90, 110, 110, 90, 70, 40, 30,
     80, 90, 100, 120, 150, 180, 190, 190, 170, 140, 100, 90),
    ({ Islande }
     6, 5, 12, 39, 69, 101, 120, 114, 88, 50, 22, 8,
     -20, -20, -20, 10, 40, 70, 90, 90, 60, 20, -10, -20,
     30, 30, 40, 70, 100, 130, 150, 140, 120, 80, 50, 40),
    ({ Israel }
     94, 100, 127, 170, 206, 230, 245, 248, 235, 210, 159, 115,
     70, 70, 90, 120, 160, 180, 200, 200, 190, 170, 120, 90,
     120, 130, 160, 220, 260, 280, 290, 300, 280, 250, 190, 140),
    ({ Italie }
     77, 84, 109, 138, 179, 224, 252, 256, 213, 173, 127, 87,
     40, 40, 60, 90, 130, 170, 190, 200, 160, 130, 90, 50,
     120, 130, 160, 190, 230, 280, 310, 310, 270, 220, 170, 130),
    ({ Jamaique }
     269, 268, 270, 278, 284, 292, 295, 294, 292, 287, 282, 274,
     230, 230, 230, 240, 250, 260, 260, 260, 250, 250, 240, 230,
     0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
    ({ Japon }
     61, 67, 97, 147, 194, 226, 266, 279, 242, 187, 133, 84,
     20, 30, 50, 100, 150, 190, 230, 240, 210, 150, 100, 50,
     100, 110, 140, 190, 230, 260, 300, 310, 280, 220, 170, 120),
    ({ Jersey }
     67, 65, 80, 100, 126, 152, 171, 175, 159, 131, 99, 75,
     50, 40, 50, 70, 90, 120, 140, 140, 130, 110, 80, 50,
     90, 90, 110, 130, 160, 190, 200, 210, 190, 160, 120, 100),
    ({ Jordanie }
     86, 96, 128, 171, 218, 248, 268, 267, 248, 214, 152, 104,
     40, 50, 80, 110, 150, 180, 210, 210, 190, 150, 100, 60,
     130, 140, 180, 230, 280, 310, 330, 330, 310, 270, 200, 150),
    ({ Kazakhstan }
     -141, -138, -70, 56, 140, 195, 209, 190, 127, 51, -52, -120,
     -180, -180, -120, 0, 80, 130, 150, 130, 70, 0, -90, -160,
     -100, -90, -20, 110, 200, 260, 270, 250, 190, 100, -10, -80),
    ({ Kenya }
     204, 212, 215, 207, 197, 184, 175, 180, 193, 206, 201, 201,
     140, 140, 150, 150, 150, 130, 120, 120, 130, 140, 150, 150,
     270, 280, 280, 260, 250, 240, 230, 240, 260, 270, 250, 260),
    ({ Kirghizistan }
     -19, -1, 58, 124, 174, 223, 248, 236, 184, 114, 54, 0,
     -70, -50, 0, 60, 110, 160, 180, 160, 110, 50, 0, -50,
     30, 50, 110, 180, 240, 290, 320, 310, 260, 180, 110, 50),
    ({ Kiribati }
     280, 280, 280, 280, 280, 280, 280, 280, 280, 280, 280, 280,
     250, 250, 250, 250, 250, 250, 250, 250, 250, 250, 250, 250,
     310, 310, 310, 310, 310, 310, 310, 310, 310, 310, 310, 310),
    ({ Kosovo }
     10, 30, 70, 120, 160, 200, 220, 230, 180, 120, 80, 20,
     -30, -20, 20, 50, 100, 130, 150, 150, 110, 60, 20, -20,
     50, 80, 120, 180, 230, 270, 300, 310, 250, 190, 130, 60),
    ({ Koweit }
     140, 159, 204, 267, 332, 372, 387, 382, 350, 290, 212, 159,
     80, 100, 140, 200, 250, 290, 310, 300, 260, 220, 140, 100,
     200, 220, 270, 340, 410, 460, 470, 470, 440, 370, 280, 220),
    ({ Laos }
     220, 245, 275, 290, 290, 285, 280, 280, 275, 270, 245, 225,
     160, 190, 220, 240, 250, 250, 250, 250, 240, 230, 190, 170,
     280, 300, 330, 340, 330, 320, 310, 310, 310, 310, 300, 280),
    ({ Lesotho }
     215, 205, 180, 145, 110, 85, 85, 105, 145, 165, 185, 200,
     150, 140, 120, 80, 40, 10, 10, 20, 60, 90, 110, 130,
     280, 270, 240, 210, 180, 160, 160, 190, 230, 240, 260, 270),
    ({ Lettonie }
     -30, -25, 7, 65, 116, 156, 184, 174, 129, 73, 27, -9,
     -60, -50, -30, 10, 60, 100, 130, 120, 80, 40, 0, -30,
     0, 0, 50, 120, 170, 210, 240, 230, 180, 110, 50, 10),
    ({ Liban }
     145, 149, 166, 193, 225, 253, 276, 283, 272, 246, 203, 164,
     110, 110, 130, 150, 190, 220, 240, 250, 240, 210, 170, 130,
     180, 180, 200, 230, 260, 290, 310, 310, 300, 280, 240, 200),
    ({ Liberia }
     265, 270, 275, 280, 270, 255, 250, 245, 250, 255, 265, 265,
     230, 230, 240, 250, 240, 230, 230, 230, 230, 230, 230, 230,
     300, 310, 310, 310, 300, 280, 270, 260, 270, 280, 300, 300),
    ({ Libye }
     125, 130, 161, 195, 235, 270, 286, 294, 276, 241, 183, 138,
     70, 70, 100, 130, 160, 200, 210, 220, 210, 180, 120, 80,
     180, 190, 230, 260, 310, 340, 360, 360, 340, 300, 240, 190),
    ({ Liechtenstein }
     8, 21, 65, 100, 146, 172, 192, 188, 151, 111, 53, 18,
     -30, -20, 20, 50, 90, 120, 140, 140, 100, 70, 20, -10,
     40, 60, 110, 150, 200, 220, 240, 240, 200, 160, 90, 50),
    ({ Lituanie }
     -38, -30, 8, 76, 130, 164, 187, 179, 130, 71, 19, -22,
     -60, -60, -30, 30, 80, 110, 140, 130, 80, 40, 0, -40,
     -20, 0, 40, 130, 180, 220, 240, 230, 170, 100, 40, 0),
    ({ Luxembourg }
     14, 23, 59, 97, 135, 168, 189, 186, 146, 100, 53, 23,
     -10, -10, 20, 50, 90, 120, 140, 140, 100, 70, 30, 0,
     40, 50, 100, 140, 180, 220, 240, 230, 190, 130, 80, 50),
    ({ Macao }
     154, 160, 186, 224, 260, 280, 289, 288, 278, 254, 212, 170,
     120, 140, 160, 200, 240, 260, 260, 260, 250, 230, 180, 140,
     180, 180, 210, 250, 280, 300, 320, 320, 300, 280, 240, 200),
    ({ Macedoine }
     4, 30, 78, 122, 172, 212, 236, 236, 190, 135, 66, 17,
     -40, -20, 20, 50, 100, 140, 160, 160, 120, 70, 20, -20,
     40, 80, 140, 190, 240, 290, 310, 320, 260, 200, 120, 50),
    ({ Madagascar }
     222, 223, 219, 208, 187, 162, 152, 160, 177, 203, 217, 224,
     170, 170, 170, 150, 130, 100, 90, 100, 110, 130, 150, 170,
     270, 270, 270, 260, 250, 220, 210, 220, 250, 270, 280, 280),
    ({ Malaisie }
     275, 280, 280, 285, 285, 285, 275, 275, 275, 275, 275, 275,
     230, 230, 230, 240, 240, 240, 230, 230, 230, 230, 230, 230,
     320, 330, 330, 330, 330, 330, 320, 320, 320, 320, 320, 320),
    ({ Malawi }
     215, 215, 210, 195, 175, 150, 145, 160, 190, 220, 230, 220,
     170, 170, 160, 130, 100, 70, 60, 70, 110, 140, 160, 170,
     260, 260, 260, 260, 250, 230, 230, 250, 270, 300, 300, 270),
    ({ Maldives }
     275, 280, 285, 290, 285, 280, 275, 275, 275, 275, 275, 275,
     250, 250, 260, 260, 260, 260, 250, 250, 250, 250, 250, 250,
     300, 310, 310, 320, 310, 300, 300, 300, 300, 300, 300, 300),
    ({ Mali }
     248, 279, 300, 324, 317, 292, 269, 262, 268, 280, 267, 250,
     170, 200, 230, 250, 250, 230, 220, 220, 220, 210, 180, 170,
     330, 360, 380, 390, 380, 350, 320, 310, 320, 350, 180, 170),
    ({ Malte }
     128, 125, 140, 161, 198, 238, 266, 272, 246, 216, 176, 144,
     100, 90, 110, 120, 160, 190, 220, 230, 210, 180, 150, 120,
     160, 160, 170, 200, 240, 290, 320, 320, 280, 250, 210, 170),
    ({ Maroc }
     121, 127, 147, 159, 184, 206, 225, 230, 216, 195, 157, 136,
     70, 70, 90, 110, 130, 160, 180, 180, 170, 140, 100, 80,
     170, 180, 200, 210, 240, 260, 270, 280, 270, 250, 210, 190),
    ({ Martinique }
     256, 256, 260, 268, 276, 280, 280, 280, 279, 276, 270, 263,
     220, 220, 220, 230, 240, 250, 250, 250, 240, 240, 240, 230,
     290, 290, 300, 300, 310, 310, 310, 310, 320, 310, 300, 300),
    ({ Maurice }
     275, 280, 280, 270, 265, 250, 240, 235, 235, 240, 250, 265,
     220, 220, 210, 210, 210, 180, 170, 180, 180, 190, 200, 210,
     290, 280, 280, 270, 260, 240, 230, 230, 230, 240, 260, 280),
    ({ Mauritanie }
     222, 238, 253, 263, 274, 283, 280, 292, 304, 302, 270, 234,
     150, 160, 180, 190, 200, 220, 240, 250, 260, 240, 200, 160,
     290, 310, 330, 340, 340, 340, 320, 330, 350, 370, 340, 300),
    ({ Mayotte }
     279, 278, 281, 282, 274, 261, 250, 246, 252, 266, 275, 278,
     250, 250, 250, 250, 250, 230, 220, 210, 220, 230, 250, 250,
     310, 310, 310, 310, 300, 290, 280, 280, 290, 300, 300, 310),
    ({ Mexique }
     141, 159, 176, 195, 199, 195, 186, 186, 182, 171, 155, 144,
     70, 80, 100, 120, 130, 140, 130, 130, 130, 110, 90, 70,
     220, 240, 260, 270, 250, 240, 240, 240, 230, 230, 220, 220),
    ({ Micronesie }
     265, 270, 265, 265, 265, 260, 265, 265, 265, 265, 265, 265,
     230, 240, 230, 230, 230, 220, 220, 220, 220, 220, 220, 230,
     300, 300, 300, 300, 300, 300, 310, 310, 310, 310, 310, 300),
    ({ Moldavie }
     -17, -5, 41, 108, 168, 202, 224, 220, 168, 110, 44, -4,
     -40, -40, 0, 60, 120, 150, 170, 170, 120, 70, 20, -30,
     10, 30, 80, 160, 220, 250, 280, 270, 220, 150, 70, 20),
    ({ Monaco }
     102, 102, 120, 138, 175, 209, 238, 242, 211, 179, 138, 112,
     50, 60, 80, 100, 140, 180, 200, 200, 170, 130, 90, 60,
     140, 140, 160, 170, 210, 250, 280, 280, 250, 210, 170, 140),
    ({ Mongolie }
     -246, -203, -85, 22, 89, 158, 185, 158, 89, 6, -132, -215,
     -330, -300, -170, -60, 0, 80, 110, 80, 0, -70, -210, -290,
     -160, -110, 0, 110, 170, 230, 260, 230, 170, 80, -50, -140),
    ({ Montenegro }
     57, 71, 106, 146, 193, 239, 269, 272, 218, 166, 115, 70,
     10, 20, 60, 90, 140, 180, 210, 210, 160, 120, 70, 30,
     100, 120, 160, 200, 250, 300, 330, 330, 270, 220, 160, 110),
    ({ Montserrat }
     252, 251, 255, 263, 272, 279, 280, 281, 279, 275, 267, 257,
     220, 210, 220, 230, 240, 250, 310, 250, 240, 240, 230, 220,
     290, 290, 290, 300, 310, 310, 310, 320, 310, 310, 300, 290),
    ({ Mozambique }
     269, 271, 264, 245, 223, 205, 197, 211, 226, 236, 250, 264,
     230, 230, 220, 200, 170, 140, 140, 150, 170, 190, 210, 220,
     310, 310, 310, 290, 280, 270, 260, 270, 280, 280, 290, 310),
    ({ Myanmar }
     230, 250, 290, 320, 310, 290, 290, 280, 290, 290, 270, 240,
     160, 170, 210, 250, 260, 260, 250, 250, 250, 240, 220, 180,
     320, 350, 380, 390, 370, 340, 330, 330, 340, 350, 340, 320),
    ({ Namibie }
     247, 240, 229, 206, 180, 154, 150, 176, 216, 238, 243, 251,
     170, 170, 160, 130, 110, 80, 70, 100, 130, 160, 160, 170,
     320, 310, 300, 280, 260, 230, 230, 260, 300, 320, 320, 330),
    ({ Nauru }
     270, 270, 270, 270, 275, 275, 270, 270, 270, 280, 280, 270,
     240, 240, 240, 240, 250, 250, 240, 240, 240, 250, 250, 240,
     300, 300, 300, 300, 300, 300, 300, 300, 300, 310, 310, 300),
    ({ Nepal }
     108, 130, 168, 200, 222, 241, 243, 244, 233, 201, 157, 120,
     20, 40, 80, 120, 160, 190, 200, 200, 180, 130, 80, 40,
     190, 210, 250, 280, 290, 290, 280, 290, 280, 270, 240, 200),
    ({ Nicaragua }
     265, 270, 280, 290, 295, 275, 270, 270, 265, 265, 260, 260,
     210, 210, 220, 230, 240, 230, 230, 230, 220, 220, 210, 210,
     320, 330, 340, 350, 350, 320, 310, 310, 310, 310, 310, 310),
    ({ Niger }
     247, 279, 319, 348, 347, 323, 297, 280, 298, 316, 291, 258,
     170, 200, 240, 280, 290, 270, 250, 240, 250, 250, 210, 180,
     320, 360, 390, 420, 410, 380, 350, 330, 350, 380, 370, 340),
    ({ Nigeria }
     275, 315, 305, 305, 265, 245, 255, 235, 240, 265, 250, 255,
     200, 260, 240, 250, 200, 180, 220, 180, 180, 210, 160, 160,
     350, 370, 370, 360, 330, 310, 290, 290, 300, 320, 340, 350),
    ({ Nioue }
     255, 265, 260, 250, 240, 235, 225, 225, 235, 235, 245, 255,
     230, 240, 240, 230, 220, 210, 200, 200, 210, 210, 220, 230,
     280, 290, 280, 270, 260, 260, 250, 250, 260, 260, 270, 280),
    ({ Norvege }
     -23, -18, 16, 65, 117, 156, 180, 169, 125, 67, 22, -14,
     -50, -50, -20, 20, 70, 110, 130, 130, 90, 40, 0, -40,
     0, 10, 50, 110, 170, 200, 230, 210, 160, 100, 40, 10),
    ({ Nouvelle-Caledonie }
     260, 260, 260, 245, 230, 215, 200, 200, 210, 225, 240, 255,
     230, 230, 230, 220, 200, 190, 170, 170, 180, 190, 210, 220,
     290, 290, 290, 270, 260, 240, 230, 230, 240, 260, 270, 290),
    ({ Nouvelle-Zelande }
     180, 180, 170, 145, 125, 105, 95, 100, 120, 130, 145, 170,
     150, 150, 140, 120, 100, 80, 70, 70, 90, 100, 100, 140,
     210, 210, 200, 170, 150, 130, 120, 130, 150, 160, 180, 200),
    ({ Oman }
     210, 220, 250, 295, 345, 350, 340, 320, 315, 295, 255, 225,
     170, 180, 200, 240, 290, 300, 300, 280, 270, 240, 210, 180,
     250, 260, 290, 340, 390, 400, 370, 360, 350, 350, 300, 270),
    ({ Ouganda }
     235, 235, 235, 230, 225, 225, 220, 220, 225, 225, 225, 230,
     180, 180, 180, 180, 180, 180, 170, 170, 170, 170, 180, 180,
     290, 290, 290, 280, 270, 270, 270, 270, 280, 280, 270, 280),
    ({ Ouzbekistan }
     27, 47, 100, 159, 206, 258, 276, 264, 212, 148, 95, 44,
     -20, 0, 50, 100, 140, 180, 200, 180, 130, 80, 40, 0,
     70, 90, 150, 220, 280, 330, 360, 350, 290, 220, 150, 90),
    ({ Pakistan }
     108, 135, 183, 236, 286, 311, 299, 289, 275, 231, 171, 125,
     40, 70, 120, 160, 210, 240, 250, 240, 220, 160, 90, 50,
     180, 200, 250, 310, 360, 380, 350, 340, 330, 300, 250, 200),
    ({ Palaos }
     270, 270, 270, 280, 270, 270, 270, 270, 280, 280, 270, 270,
     250, 250, 250, 250, 250, 250, 250, 250, 250, 250, 250, 250,
     290, 300, 300, 300, 310, 300, 300, 300, 300, 300, 300, 300),
    ({ Panama }
     270, 275, 275, 280, 275, 270, 270, 270, 265, 260, 265, 265,
     230, 230, 230, 240, 240, 240, 240, 240, 230, 230, 230, 230,
     310, 320, 320, 320, 310, 300, 300, 300, 300, 290, 300, 300),
    ({ Papouasie-Nouvelle Guinee }
     270, 265, 265, 265, 260, 260, 250, 255, 260, 265, 270, 275,
     230, 220, 220, 220, 220, 220, 210, 210, 220, 220, 220, 230,
     310, 310, 310, 310, 300, 300, 290, 300, 300, 310, 320, 320),
    ({ Paraguay }
     288, 281, 269, 244, 204, 193, 187, 209, 228, 253, 261, 278,
     230, 220, 210, 190, 150, 140, 130, 140, 160, 190, 200, 220,
     350, 340, 330, 300, 260, 250, 250, 270, 290, 310, 320, 340),
    ({ Pays-Bas }
     37, 40, 64, 97, 132, 158, 180, 178, 151, 112, 72, 44,
     10, 10, 30, 50, 90, 110, 130, 130, 110, 80, 40, 20,
     60, 70, 100, 140, 180, 200, 230, 220, 190, 150, 100, 70),
    ({ Perou }
     234, 243, 238, 218, 199, 185, 177, 172, 175, 182, 197, 215,
     200, 210, 200, 190, 170, 160, 160, 150, 150, 160, 170, 190,
     270, 280, 270, 250, 230, 210, 200, 150, 150, 160, 170, 190),
    ({ Philippines }
     270, 275, 285, 300, 300, 290, 285, 285, 285, 285, 280, 270,
     240, 240, 250, 260, 270, 260, 260, 260, 260, 260, 250, 240,
     300, 310, 320, 340, 330, 320, 310, 310, 310, 310, 310, 300),
    ({ Pitcairn }
     250, 255, 250, 235, 225, 210, 200, 200, 205, 210, 225, 240,
     220, 230, 220, 210, 200, 190, 180, 180, 180, 180, 190, 210,
     280, 280, 280, 260, 250, 230, 220, 220, 230, 240, 260, 270),
    ({ Pologne }
     -15, -3, 34, 93, 143, 178, 198, 192, 143, 90, 39, -1,
     -40, -30, -10, 40, 90, 120, 140, 140, 100, 50, 10, -20,
     10, 30, 70, 150, 200, 230, 250, 250, 190, 130, 60, -20),
    ({ Polynesie Francaise }
     276, 277, 280, 276, 268, 258, 253, 252, 256, 262, 268, 272,
     240, 240, 240, 240, 230, 220, 220, 220, 220, 230, 230, 240,
     310, 310, 320, 310, 300, 300, 290, 290, 290, 300, 300, 300),
    ({ Porto Rico }
     253, 255, 258, 267, 276, 284, 284, 286, 286, 281, 270, 260,
     220, 220, 220, 230, 240, 250, 250, 250, 250, 250, 240, 230,
     280, 290, 290, 300, 310, 320, 320, 320, 320, 310, 300, 290),
    ({ Portugal }
     118, 127, 148, 162, 185, 213, 231, 236, 220, 190, 149, 124,
     90, 90, 110, 120, 140, 170, 180, 190, 180, 150, 120, 100,
     150, 160, 190, 200, 230, 260, 280, 280, 260, 230, 180, 150),
    ({ Qatar }
     185, 197, 229, 279, 334, 361, 370, 364, 343, 309, 256, 208,
     150, 150, 180, 230, 280, 300, 320, 310, 290, 260, 220, 170,
     230, 240, 280, 330, 390, 420, 420, 410, 390, 360, 300, 250),
    ({ Republique democratique du congo }
     267, 271, 276, 277, 269, 246, 236, 245, 262, 266, 266, 265,
     220, 230, 230, 230, 220, 200, 190, 200, 210, 220, 220, 220,
     310, 320, 320, 330, 310, 290, 280, 290, 310, 310, 310, 310),
    ({ Republique Dominicaine }
     249, 249, 252, 260, 267, 275, 278, 280, 278, 274, 264, 255,
     200, 190, 200, 210, 220, 230, 230, 230, 230, 230, 220, 210,
     300, 300, 310, 310, 310, 320, 330, 330, 330, 320, 310, 310),
    ({ Republique Togolaise }
     282, 294, 296, 293, 285, 272, 264, 260, 268, 276, 286, 287,
     240, 260, 260, 260, 250, 240, 240, 230, 240, 240, 250, 240,
     330, 330, 330, 330, 320, 300, 290, 290, 300, 310, 320, 330),
    ({ Reunion }
     269, 271, 266, 258, 242, 226, 218, 218, 224, 229, 241, 253,
     240, 240, 230, 220, 210, 190, 180, 180, 190, 190, 200, 210,
     300, 300, 300, 290, 280, 260, 250, 250, 260, 270, 280, 300),
    ({ Roumanie }
     -10, 14, 62, 116, 168, 210, 230, 228, 178, 118, 60, 5,
     -50, -40, 0, 50, 100, 140, 160, 150, 110, 60, 20, -30,
     30, 60, 120, 180, 240, 280, 300, 300, 250, 180, 110, 40),
    ({ Royaume-Uni }
     56, 59, 80, 106, 138, 168, 190, 187, 159, 122, 84, 60,
     30, 30, 40, 60, 90, 120, 140, 140, 120, 90, 50, 30,
     80, 90, 120, 150, 180, 220, 240, 230, 200, 160, 110, 90),
    ({ Russie }
     -73, -68, -17, 61, 128, 165, 191, 171, 115, 51, -14, -54,
     -100, -100, -50, 20, 80, 110, 140, 120, 70, 20, -30, -80,
     -50, -40, 20, 110, 180, 220, 240, 220, 160, 80, 10, -30),
    ({ Rwanda }
     224, 224, 221, 215, 216, 215, 218, 225, 226, 220, 214, 218,
     170, 170, 160, 170, 170, 160, 160, 170, 170, 160, 160, 160,
     280, 280, 280, 270, 260, 270, 280, 280, 290, 280, 270, 270),
    ({ Sahara Occidental }
     173, 181, 197, 202, 213, 229, 247, 258, 251, 237, 209, 186,
     120, 130, 140, 150, 170, 180, 200, 210, 200, 190, 160, 140,
     220, 230, 250, 250, 260, 280, 290, 310, 300, 290, 260, 240),
    ({ Saint-Barthelemy }
     258, 256, 261, 268, 278, 284, 284, 288, 288, 283, 272, 262,
     230, 230, 230, 240, 250, 260, 260, 260, 260, 250, 250, 240,
     280, 280, 290, 300, 310, 310, 310, 320, 320, 310, 300, 290),
    ({ Saint-Christophe-et-Nieves }
     257, 256, 259, 265, 273, 281, 282, 284, 282, 278, 272, 263,
     230, 220, 230, 230, 240, 250, 250, 250, 250, 250, 240, 230,
     290, 290, 290, 300, 300, 310, 310, 310, 310, 310, 300, 290),
    ({ Saint-Marin }
     90, 100, 130, 170, 210, 250, 290, 290, 240, 190, 150, 100,
     50, 50, 80, 100, 140, 180, 210, 210, 180, 140, 100, 60,
     90, 100, 130, 170, 210, 250, 290, 290, 240, 190, 150, 100),
    ({ Saint-Martin }
     260, 260, 260, 270, 280, 290, 290, 290, 290, 290, 280, 270,
     230, 230, 230, 240, 250, 260, 260, 260, 260, 260, 250, 240,
     290, 290, 290, 300, 300, 310, 310, 320, 320, 310, 300, 290),
    ({ Saint-Pierre et Miquelon }
     -26, -32, -14, 20, 56, 96, 141, 162, 135, 89, 46, 4,
     -50, -60, -40, 0, 30, 70, 120, 140, 110, 70, 20, -20,
     0, -10, 10, 40, 80, 120, 170, 190, 160, 110, 70, 30),
    ({ Saint-Vincent-et-les Grenadines }
     267, 267, 270, 275, 275, 282, 282, 284, 285, 284, 280, 273,
     240, 240, 240, 250, 260, 260, 260, 260, 260, 260, 250, 250,
     290, 290, 300, 300, 310, 310, 310, 310, 310, 310, 310, 300),
    ({ Sainte-Helene }
     210, 220, 220, 220, 210, 200, 190, 180, 180, 180, 180, 190,
     200, 210, 220, 210, 200, 190, 180, 180, 170, 170, 180, 190,
     210, 220, 230, 220, 210, 200, 190, 180, 180, 180, 190, 200),
    ({ Sainte-Lucie }
     260, 261, 265, 272, 280, 281, 280, 282, 282, 279, 274, 266,
     230, 230, 230, 240, 250, 250, 250, 250, 250, 240, 240, 230,
     290, 290, 300, 300, 310, 310, 310, 310, 320, 310, 310, 300),
    ({ Salvador }
     230, 235, 250, 255, 255, 250, 245, 245, 240, 240, 235, 235,
     160, 170, 180, 190, 200, 200, 190, 190, 190, 190, 180, 170,
     0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
    ({ Samoa }
     270, 270, 270, 270, 270, 265, 260, 260, 260, 270, 270, 270,
     240, 240, 240, 240, 240, 240, 230, 230, 230, 240, 240, 240,
     300, 300, 300, 300, 300, 290, 290, 290, 290, 300, 300, 300),
    ({ Samoa americaines }
     280, 280, 280, 280, 275, 270, 270, 270, 275, 275, 275, 280,
     250, 250, 250, 250, 250, 250, 250, 250, 250, 250, 250, 250,
     310, 310, 310, 310, 300, 290, 290, 290, 300, 300, 300, 310),
    ({ Sao Tome-et-Principe }
     259, 262, 264, 264, 260, 247, 238, 241, 250, 252, 255, 256,
     220, 220, 230, 230, 230, 210, 200, 200, 210, 220, 220, 220,
     290, 300, 300, 300, 290, 280, 270, 280, 290, 290, 290, 290),
    ({ Senegal }
     225, 220, 220, 222, 235, 262, 276, 279, 280, 283, 269, 246,
     190, 180, 180, 190, 210, 230, 250, 250, 250, 250, 230, 210,
     260, 260, 260, 250, 260, 290, 300, 310, 310, 310, 300, 280),
    ({ Serbie }
     10, 30, 75, 126, 173, 210, 228, 230, 182, 130, 76, 22,
     -30, -10, 20, 70, 120, 150, 170, 170, 120, 80, 30, -10,
     50, 70, 130, 180, 230, 270, 290, 290, 240, 180, 120, 60),
    ({ Seychelles }
     273, 280, 284, 287, 284, 274, 265, 266, 271, 275, 275, 276,
     250, 250, 250, 260, 260, 250, 240, 240, 250, 250, 250, 250,
     300, 310, 310, 320, 310, 300, 290, 290, 290, 300, 300, 300),
    ({ Sierra Leone }
     270, 270, 275, 280, 275, 270, 260, 255, 260, 265, 270, 270,
     240, 240, 240, 250, 240, 240, 230, 230, 230, 230, 240, 240,
     300, 300, 310, 310, 310, 300, 290, 280, 290, 300, 300, 300),
    ({ Singapour }
     265, 275, 275, 280, 285, 280, 275, 275, 275, 275, 275, 265,
     230, 240, 240, 240, 250, 250, 240, 240, 240, 240, 240, 230,
     300, 310, 310, 320, 320, 310, 310, 310, 310, 310, 300, 310),
    ({ Slovaquie }
     0, 19, 62, 115, 159, 198, 218, 215, 165, 109, 56, 10,
     -30, -20, 20, 60, 100, 140, 160, 160, 110, 60, 20, -20,
     30, 60, 110, 170, 220, 250, 280, 270, 220, 150, 90, 40),
    ({ Slovenie }
     12, 29, 73, 117, 162, 201, 219, 217, 167, 120, 68, 16,
     -20, -10, 20, 60, 110, 140, 160, 160, 120, 80, 40, -10,
     40, 70, 120, 170, 220, 260, 280, 280, 220, 160, 100, 40),
    ({ Somalie }
     265, 265, 280, 290, 280, 270, 260, 260, 260, 270, 275, 275,
     0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
     0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
    ({ Soudan }
     236, 263, 294, 329, 352, 352, 331, 313, 329, 330, 290, 251,
     160, 190, 220, 250, 280, 290, 270, 260, 270, 270, 220, 180,
     310, 340, 370, 400, 420, 420, 390, 370, 390, 390, 360, 320),
    ({ Sri Lanka }
     275, 280, 289, 293, 295, 292, 289, 287, 283, 281, 277, 275,
     230, 240, 250, 250, 260, 260, 260, 260, 250, 250, 240, 240,
     320, 320, 330, 330, 330, 320, 310, 310, 310, 310, 310, 310),
    ({ Sud-Soudan }
     284, 298, 306, 294, 280, 272, 261, 263, 271, 276, 278, 280,
     -50, -50, -30, 10, 50, 100, 130, 120, 80, 40, 0, -30,
     10, 10, 50, 110, 160, 200, 230, 220, 170, 100, 50, 20),
    ({ Suede }
     -18, -19, 10, 58, 108, 152, 182, 172, 125, 70, 29, -2,
     -50, -50, -30, 10, 50, 100, 130, 120, 80, 40, 0, -30,
     10, 10, 50, 110, 160, 200, 230, 220, 170, 100, 50, 20),
    ({ Suisse }
     6, 17, 55, 89, 132, 169, 189, 186, 143, 100, 47, 12,
     -30, -30, 0, 30, 70, 110, 130, 130, 90, 60, 10, -20,
     40, 60, 110, 150, 190, 230, 250, 250, 200, 140, 80, 40),
    ({ Surinam }
     265, 266, 269, 272, 274, 273, 274, 280, 285, 285, 281, 272,
     220, 220, 220, 230, 230, 230, 230, 230, 230, 230, 230, 230,
     310, 310, 310, 310, 310, 310, 320, 330, 340, 340, 330, 320),
    ({ Svalbard et Ile Jan Mayen }
     -61, -72, -86, -53, -11, 24, 50, 52, 33, -8, -43, -63,
     -83, -95, -110, -87, -38, 6, 36, 37, 16, -25, -65, -85,
     -50, -59, -72, -41, -4, 28, 54, 58, 40, 0, -32, -50),
    ({ Swaziland }
     200, 200, 185, 170, 145, 120, 125, 140, 165, 170, 180, 190,
     150, 150, 130, 110, 80, 50, 50, 70, 100, 110, 130, 140,
     250, 250, 240, 230, 210, 190, 200, 210, 230, 230, 230, 240),
    ({ Syrie }
     65, 80, 115, 160, 205, 240, 270, 265, 230, 185, 120, 75,
     0, 10, 40, 70, 110, 140, 170, 170, 130, 90, 40, 10,
     130, 150, 190, 250, 300, 340, 370, 360, 330, 280, 200, 140),
    ({ Tadjikistan }
     30, 40, 95, 160, 200, 250, 270, 250, 205, 150, 100, 55,
     -20, -10, 40, 100, 130, 170, 180, 160, 110, 70, 30, 0,
     80, 90, 150, 220, 270, 330, 360, 340, 300, 230, 170, 110),
    ({ Taiwan }
     162, 166, 187, 222, 255, 280, 300, 297, 277, 248, 216, 180,
     140, 140, 160, 200, 230, 250, 270, 260, 250, 230, 200, 160,
     180, 190, 210, 250, 280, 310, 330, 330, 300, 270, 240, 200),
    ({ Tanzanie }
     246, 246, 244, 237, 226, 214, 206, 215, 228, 243, 254, 251,
     190, 190, 190, 190, 170, 150, 150, 150, 160, 180, 190, 200,
     300, 300, 300, 290, 280, 270, 270, 280, 290, 310, 320, 310),
    ({ Tchad }
     237, 271, 312, 340, 338, 318, 288, 271, 285, 300, 280, 246,
     150, 180, 230, 260, 270, 260, 240, 230, 230, 230, 190, 150,
     330, 360, 400, 420, 410, 380, 340, 320, 340, 370, 370, 340),
    ({ Tchequie }
     -10, 3, 41, 89, 131, 165, 187, 185, 139, 88, 37, 2,
     -40, -30, 0, 30, 70, 110, 130, 130, 90, 50, 10, -20,
     20, 40, 80, 150, 190, 220, 240, 240, 190, 130, 70, 30),
    ({ Terres australes francaises }
     82, 84, 76, 61, 41, 27, 23, 23, 28, 40, 55, 72,
     45, 47, 40, 29, 11, 0, -5, -5, -3, 7, 19, 35,
     119, 122, 111, 94, 71, 54, 51, 52, 58, 74, 91, 109),
    ({ Territoire britannique de l'ocean Indien }
     280, 280, 290, 290, 280, 280, 270, 270, 270, 280, 280, 280,
     270, 280, 280, 280, 280, 270, 270, 260, 270, 270, 270, 280,
     280, 280, 290, 290, 280, 280, 270, 270, 270, 280, 280, 280),
    ({ Territoire palestinien }
     70, 80, 110, 150, 190, 210, 230, 230, 210, 180, 130, 90,
     40, 40, 60, 90, 120, 150, 170, 180, 160, 130, 90, 50,
     110, 120, 160, 210, 250, 270, 290, 290, 270, 240, 180, 130),
    ({ Thailande }
     273, 288, 302, 312, 307, 301, 297, 296, 292, 289, 283, 271,
     220, 240, 250, 260, 260, 260, 260, 260, 250, 250, 240, 220,
     320, 340, 350, 360, 350, 340, 340, 330, 330, 330, 330, 320),
    ({ Timor Oriental }
     280, 280, 280, 290, 280, 280, 270, 280, 280, 290, 290, 290,
     250, 250, 250, 240, 240, 230, 230, 230, 230, 240, 250, 250,
     290, 290, 300, 300, 300, 290, 280, 290, 300, 320, 320, 300),
    ({ Tokelau }
     270, 270, 270, 270, 270, 270, 270, 270, 270, 270, 270, 270,
     240, 240, 240, 240, 240, 240, 240, 240, 240, 240, 240, 240,
     270, 270, 270, 270, 270, 270, 270, 270, 270, 270, 270, 270),
    ({ Tonga }
     260, 270, 270, 255, 255, 235, 215, 215, 220, 230, 245, 260,
     230, 240, 240, 220, 200, 200, 180, 180, 190, 200, 210, 230,
     290, 300, 300, 290, 270, 260, 250, 250, 250, 260, 280, 290),
    ({ Trinidad et Tobago }
     265, 267, 272, 281, 285, 280, 280, 283, 286, 284, 278, 270,
     220, 220, 220, 230, 240, 240, 240, 240, 240, 240, 230, 220,
     310, 320, 320, 330, 330, 320, 320, 330, 330, 330, 320, 320),
    ({ Tunisie }
     122, 124, 146, 171, 209, 251, 280, 286, 256, 219, 171, 134,
     80, 80, 100, 120, 150, 190, 220, 230, 210, 170, 130, 90,
     160, 170, 190, 220, 260, 310, 340, 350, 310, 270, 220, 180),
    ({ Turkmenistan }
     41, 61, 110, 178, 234, 288, 310, 294, 239, 172, 110, 58,
     0, 10, 60, 120, 170, 220, 240, 220, 160, 100, 50, 10,
     41, 61, 110, 178, 234, 288, 310, 294, 239, 172, 110, 58),
    ({ Turquie }
     5, 21, 61, 106, 157, 200, 235, 237, 188, 133, 64, 22,
     -40, -30, 0, 40, 90, 130, 160, 160, 110, 60, 0, -20,
     50, 70, 120, 170, 230, 270, 310, 310, 270, 210, 130, 70),
    ({ Tuvalu }
     280, 280, 280, 280, 280, 280, 280, 280, 280, 280, 280, 280,
     250, 250, 250, 250, 250, 250, 250, 250, 250, 250, 250, 250,
     310, 310, 310, 310, 310, 310, 310, 310, 310, 310, 310, 310),
    ({ Ukraine }
     -31, -22, 28, 102, 160, 196, 216, 208, 153, 90, 28, -17,
     -50, -50, -10, 60, 110, 150, 170, 160, 110, 50, 0, -40,
     -10, 10, 60, 150, 210, 240, 260, 260, 200, 130, 50, 0),
    ({ Uruguay }
     233, 227, 210, 178, 143, 115, 106, 123, 138, 164, 191, 217,
     180, 180, 170, 140, 100, 70, 70, 80, 90, 120, 140, 170,
     280, 270, 250, 220, 180, 150, 150, 170, 180, 210, 240, 270),
    ({ Vanuatu }
     260, 265, 255, 250, 235, 220, 215, 210, 215, 225, 240, 250,
     230, 230, 230, 230, 230, 230, 220, 220, 220, 220, 230, 230,
     300, 300, 300, 290, 280, 280, 270, 270, 270, 280, 280, 290),
    ({ Vatican }
     80, 80, 160, 140, 180, 220, 250, 250, 210, 170, 120, 80,
     30, 30, 60, 80, 120, 160, 190, 190, 150, 120, 70, 40,
     120, 140, 160, 190, 240, 280, 310, 320, 270, 230, 170, 130),
    ({ Venezuela }
     216, 226, 235, 247, 252, 244, 240, 239, 241, 242, 237, 225,
     160, 170, 180, 190, 200, 200, 200, 200, 200, 200, 190, 180,
     270, 280, 290, 300, 300, 290, 280, 280, 290, 290, 280, 270),
    ({ Vietnam }
     175, 186, 209, 250, 282, 301, 302, 296, 287, 262, 228, 192,
     150, 160, 190, 220, 250, 270, 270, 260, 260, 230, 200, 160,
     200, 210, 230, 280, 320, 330, 330, 330, 320, 290, 260, 220),
    ({ Wallis-et-Futuna }
     280, 280, 280, 280, 270, 270, 270, 270, 270, 270, 270, 280,
     260, 260, 260, 260, 260, 260, 250, 250, 250, 250, 250, 260,
     300, 300, 300, 300, 300, 290, 290, 290, 290, 300, 300, 300),
    ({ Yemen }
     160, 175, 195, 200, 220, 235, 240, 230, 220, 180, 160, 155,
     100, 120, 150, 160, 180, 190, 200, 190, 180, 130, 100, 100,
     220, 230, 240, 240, 260, 280, 280, 270, 260, 230, 220, 210),
    ({ Zambie }
     231, 231, 227, 210, 188, 170, 166, 192, 229, 249, 249, 236,
     180, 180, 170, 150, 110, 90, 80, 110, 150, 170, 190, 180,
     280, 280, 280, 270, 260, 250, 250, 280, 310, 320, 310, 290),
    ({ Zimbabwe }
     218, 217, 212, 194, 170, 148, 145, 168, 200, 220, 224, 218,
     170, 160, 160, 130, 100, 80, 80, 90, 120, 150, 160, 170,
     270, 270, 270, 250, 240, 220, 210, 240, 280, 290, 280, 270));

{ --- fin des donnees generees --- }

Var
  { etat de la fenetre }
  Cur : LongInt;               { pays courant (0..NPAYS-1) }
  View : LongInt;              { V_* }
  UnitM : LongInt;             { U_* }
  ShowVals, ShowGrid, ShowMean : Boolean;
  { liste des pays (filtree par la recherche) }
  Filter : String[30];
  FIdx : Array[0..NPAYS - 1] Of Integer;
  FN, LTop : LongInt;
  { comparaison }
  CmpN, CmpKind : LongInt;     { CmpKind : 0 moyennes, 1 minimums, 2 maximums }
  CmpIdx : Array[0..3] Of LongInt;
  { classement }
  RankCrit, RankTop : LongInt;
  RankDesc : Boolean;          { True : du plus grand au plus petit }
  RankIdx : Array[0..NPAYS - 1] Of Integer;
  RankVal : Array[0..NPAYS - 1] Of LongInt;
  RankOk : Boolean;
  { survol }
  HovM, HovS : LongInt;        { mois et serie survoles (-1 : aucun) }

  { image en memoire et surface de dessin courante }
  Fb : Array[0..CW * CH - 1] Of Byte;
  Bmi : Array[0..16 + 256 * 4 - 1] Of Byte;
  SP : PBytes;
  SW, SH : LongInt;
  Font : Array[0..4095] Of Byte;
  FontH : LongInt;
  ClX1, ClY1, ClX2, ClY2 : LongInt;   { decoupage du dessin (X2, Y2 exclus) }

  { Presentation Manager }
  OsHab, OsHmq, OsFrame, OsClient, OsMenu, Dummy : LongInt;
  NameZ, NameZ2 : Array[0..1023] Of Byte;
  TxtBuf : Array[0..2047] Of Byte;
  MenuT : Array[0..8191] Of Byte;
  MenuLen : LongInt;
  Qmsg : Array[0..7] Of LongInt;
  InDlg, MenuUp, PopH, Capt, CaptOff : LongInt;
  StatMsg : String;
  Pressed : LongInt;           { bouton de la barre d'outils enfonce (-1 : aucun) }

  { essais }
  TestMode : Boolean;
  TstOk, TTot : LongInt;

  { presse-papiers et exportation }
  ClipB : Array[0..32767] Of Byte;
  ClipN : LongInt;
  ClipCut : Boolean;
  ExpF : Text;
  ExpMode : LongInt;           { 0 presse-papiers, 1 fichier, 2 console }
  ExpOk : Boolean;

  { barre d'outils }
  TbN : LongInt;
  TbX1, TbX2, TbCmd : Array[0..15] Of LongInt;
  TbLab : Array[0..15] Of String[12];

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
Function WinSetFocus(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinSetCapture(HD, H : LongInt) : LongInt; External 'PMWIN';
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

{ division entiere arrondie (moitie : loin de zero) }
Function DivR(A, B : LongInt) : LongInt;
Begin
  If B < 0 Then
  Begin
    A := -A; B := -B;
  End;
  If A >= 0 Then DivR := (A + B Div 2) Div B Else DivR := -((-A + B Div 2) Div B);
End;

{ dixiemes ecrits avec une decimale ; Sep : ',' (affichage) ou '.' (SQL, XML) }
Function DecS(Dix : LongInt; Sep : Char) : String;
Var S : String; Neg : Boolean;
Begin
  Neg := Dix < 0;
  If Neg Then Dix := -Dix;
  S := IStr(Dix Div 10) + Sep + IStr(Dix Mod 10);
  If Neg Then S := '-' + S;
  DecS := S;
End;

Function Dec1(Dix : LongInt) : String;
Begin
  Dec1 := DecS(Dix, ',');
End;

{ entier avec des espaces entre les milliers }
Function Thou(N : LongInt) : String;
Var S, R : String; K, C : LongInt;
Begin
  S := IStr(Abs(N)); R := ''; C := 0;
  For K := Length(S) DownTo 1 Do
  Begin
    If (C > 0) And (C Mod 3 = 0) Then R := ' ' + R;
    R := S[K] + R;
    Inc(C);
  End;
  If N < 0 Then R := '-' + R;
  Thou := R;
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

Function UpStr(S : String) : String;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do S[K] := UpCase(S[K]);
  UpStr := S;
End;

{ majuscules sans accents (page 850), souligne et tiret lus comme espace }
Function Fold(S : String) : String;
Var K, C : LongInt;
Begin
  For K := 1 To Length(S) Do
  Begin
    C := Ord(S[K]);
    If (C >= 128) And (C <= 165) Then S[K] := FoldHi[C - 127]
    Else If (S[K] = '_') Or (S[K] = '-') Then S[K] := ' '
    Else S[K] := UpCase(S[K]);
  End;
  Fold := S;
End;

{ texte sans accents (sorties SQL et en-tetes de fichiers) }
Function Plain(S : String) : String;
Var K, C : LongInt;
Begin
  For K := 1 To Length(S) Do
  Begin
    C := Ord(S[K]);
    If (C >= 128) And (C <= 165) Then
    Begin
      If (S[K] = #130) Or (S[K] = #138) Or (S[K] = #136) Or (S[K] = #137) Then S[K] := 'e'
      Else If (S[K] = #133) Or (S[K] = #131) Or (S[K] = #132) Or (S[K] = #134) Or (S[K] = #160) Then S[K] := 'a'
      Else If (S[K] = #135) Then S[K] := 'c'
      Else If (S[K] = #139) Or (S[K] = #140) Or (S[K] = #161) Then S[K] := 'i'
      Else If (S[K] = #147) Or (S[K] = #148) Or (S[K] = #162) Then S[K] := 'o'
      Else If (S[K] = #129) Or (S[K] = #150) Or (S[K] = #151) Or (S[K] = #163) Then S[K] := 'u'
      Else If S[K] = #164 Then S[K] := 'n'
      Else S[K] := FoldHi[C - 127];
    End
    Else If C > 165 Then S[K] := '?';
  End;
  Plain := S;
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

{ ==================================================================== }
{ Temperatures : statistiques (dixiemes de degre Celsius)               }
{ ==================================================================== }

Function TAvg(I, M : LongInt) : LongInt;
Begin
  TAvg := PTmp[I, M];
End;

Function TMin(I, M : LongInt) : LongInt;
Begin
  TMin := PTmp[I, 12 + M];
End;

Function TMax(I, M : LongInt) : LongInt;
Begin
  TMax := PTmp[I, 24 + M];
End;

{ valeur de la serie K (0 moyenne, 1 minimum, 2 maximum) }
Function TSer(I, K, M : LongInt) : LongInt;
Begin
  TSer := PTmp[I, K * 12 + M];
End;

Function AnnMean(I : LongInt) : LongInt;
Var M, S : LongInt;
Begin
  S := 0;
  For M := 0 To 11 Do S := S + TAvg(I, M);
  AnnMean := DivR(S, 12);
End;

{ moyenne annuelle d'une serie }
Function SerMean(I, K : LongInt) : LongInt;
Var M, S : LongInt;
Begin
  S := 0;
  For M := 0 To 11 Do S := S + TSer(I, K, M);
  SerMean := DivR(S, 12);
End;

Function HotMonth(I : LongInt) : LongInt;
Var M, B : LongInt;
Begin
  B := 0;
  For M := 1 To 11 Do If TAvg(I, M) > TAvg(I, B) Then B := M;
  HotMonth := B;
End;

Function ColdMonth(I : LongInt) : LongInt;
Var M, B : LongInt;
Begin
  B := 0;
  For M := 1 To 11 Do If TAvg(I, M) < TAvg(I, B) Then B := M;
  ColdMonth := B;
End;

Function Ampl(I : LongInt) : LongInt;
Begin
  Ampl := TAvg(I, HotMonth(I)) - TAvg(I, ColdMonth(I));
End;

Function AbsMaxM(I : LongInt) : LongInt;
Var M, B : LongInt;
Begin
  B := 0;
  For M := 1 To 11 Do If TMax(I, M) > TMax(I, B) Then B := M;
  AbsMaxM := B;
End;

Function AbsMinM(I : LongInt) : LongInt;
Var M, B : LongInt;
Begin
  B := 0;
  For M := 1 To 11 Do If TMin(I, M) < TMin(I, B) Then B := M;
  AbsMinM := B;
End;

{ saison S (0 hiver, 1 printemps, 2 ete, 3 automne) de l'hemisphere nord :
  decembre-fevrier, mars-mai, juin-aout, septembre-novembre }
Function Season(I, S : LongInt) : LongInt;
Var A : LongInt;
Begin
  A := S * 3 - 1;
  If A < 0 Then A := 11;
  Season := DivR(TAvg(I, A) + TAvg(I, (A + 1) Mod 12) + TAvg(I, (A + 2) Mod 12), 3);
End;

{ regime thermique (classes thermiques de Koppen, sans les precipitations) }
Function Regime(I : LongInt) : String;
Var C, H : LongInt;
Begin
  C := TAvg(I, ColdMonth(I)); H := TAvg(I, HotMonth(I));
  If H < 0 Then Regime := 'Polaire (glaciaire)'
  Else If H < 100 Then Regime := 'Polaire (toundra)'
  Else If C >= 180 Then Regime := 'Tropical'
  Else If C > -30 Then Regime := 'Temp'#130'r'#130
  Else Regime := 'Continental';
End;

{ --- unites d'affichage --- }

{ temperature (dixiemes de degre Celsius) en dixiemes de l'unite choisie }
Function Cv(T : LongInt) : LongInt;
Begin
  Case UnitM Of
    U_F : Cv := DivR(T * 9, 5) + 320;
    U_K : Cv := T + 2732;
  Else Cv := T;
  End;
End;

{ ecart de temperature (dixiemes) dans l'unite choisie }
Function CvD(D : LongInt) : LongInt;
Begin
  If UnitM = U_F Then CvD := DivR(D * 9, 5) Else CvD := D;
End;

{ retour en dixiemes de degre Celsius }
Function CvBack(V : LongInt) : LongInt;
Begin
  Case UnitM Of
    U_F : CvBack := DivR((V - 320) * 5, 9);
    U_K : CvBack := V - 2732;
  Else CvBack := V;
  End;
End;

Function US : String;
Begin
  US := UnitS[UnitM];
End;

{ temperature ecrite avec l'unite : "12,5 °C" }
Function FT(T : LongInt) : String;
Begin
  FT := Dec1(Cv(T)) + ' ' + US;
End;

{ ecart ecrit avec l'unite }
Function FD(D : LongInt) : String;
Begin
  FD := Dec1(CvD(D)) + ' ' + US;
End;

{ ecart signe : "+1,5" }
Function FDS(D : LongInt) : String;
Begin
  If D > 0 Then FDS := '+' + Dec1(CvD(D)) Else FDS := Dec1(CvD(D));
End;

{ position en degres et minutes : "45"248"25' N" }
Function Coord(V : LongInt; P, N : Char) : String;
Var C : Char; A : LongInt;
Begin
  If V < 0 Then C := N Else C := P;
  A := Abs(V);
  Coord := IStr(A Div 60) + #248 + PadL(IStr(A Mod 60), 2) + ''' ' + C;
End;

Function LatS(I : LongInt) : String;
Begin
  LatS := Coord(PLat[I], 'N', 'S');
End;

Function LonS(I : LongInt) : String;
Begin
  LonS := Coord(PLon[I], 'E', 'O');
End;

{ couleur d'une temperature (dixiemes de degre Celsius) }
Function TColor(T : LongInt) : LongInt;
Begin
  If T < -100 Then TColor := cBleu
  Else If T < 0 Then TColor := cBleuC
  Else If T < 100 Then TColor := cCyanC
  Else If T < 180 Then TColor := cVertC
  Else If T < 240 Then TColor := cJaune
  Else If T < 280 Then TColor := cRougeC
  Else TColor := cRouge;
End;

{ --- recherche d'un pays --- }

{ indice du pays dont le nom (ou la capitale si Cap) vaut S, sans tenir
  compte des accents ni de la casse ; -1 si aucun }
Function FindExact(S : String; Cap : Boolean) : LongInt;
Var K : LongInt;
Begin
  FindExact := -1;
  S := Fold(TrimS(S));
  If S = '' Then Exit;
  For K := 0 To NPAYS - 1 Do
  Begin
    If (Not Cap) And (Fold(PNom[K]) = S) Then
    Begin
      FindExact := K;
      Exit;
    End;
    If Cap And (Fold(PCap[K]) = S) Then
    Begin
      FindExact := K;
      Exit;
    End;
  End;
End;

{ pays, puis capitale, puis debut unique du nom ; ByCap : trouve par la
  capitale }
Function FindCountry(S : String; Var ByCap : Boolean) : LongInt;
Var K, N, R : LongInt; F : String;
Begin
  ByCap := False;
  R := FindExact(S, False);
  If R < 0 Then
  Begin
    R := FindExact(S, True);
    If R >= 0 Then ByCap := True;
  End;
  If R < 0 Then
  Begin
    F := Fold(TrimS(S)); N := 0;
    If F <> '' Then
      For K := 0 To NPAYS - 1 Do
        If Copy(Fold(PNom[K]), 1, Length(F)) = F Then
        Begin
          Inc(N);
          R := K;
        End;
    If N <> 1 Then R := -1;
  End;
  FindCountry := R;
End;

{ liste filtree : pays dont le nom ou la capitale contient Filter }
Procedure BuildFilter;
Var K : LongInt; F : String;
Begin
  F := Fold(Filter);
  FN := 0;
  For K := 0 To NPAYS - 1 Do
    If (F = '') Or (Pos(F, Fold(PNom[K])) > 0) Or (Pos(F, Fold(PCap[K])) > 0) Then
    Begin
      FIdx[FN] := K;
      Inc(FN);
    End;
End;

{ position du pays courant dans la liste filtree (-1 : absent) }
Function FPos : LongInt;
Var K : LongInt;
Begin
  FPos := -1;
  For K := 0 To FN - 1 Do If FIdx[K] = Cur Then
  Begin
    FPos := K;
    Exit;
  End;
End;

{ --- classement --- }

Function RankValue(I, Crit : LongInt) : LongInt;
Begin
  Case Crit Of
    RK_HOT : RankValue := TAvg(I, HotMonth(I));
    RK_COLD : RankValue := TAvg(I, ColdMonth(I));
    RK_AMPL : RankValue := Ampl(I);
    RK_ABSMAX : RankValue := TMax(I, AbsMaxM(I));
    RK_ABSMIN : RankValue := TMin(I, AbsMinM(I));
  Else RankValue := AnnMean(I);
  End;
End;

{ tri par insertion (stable : a valeur egale, ordre alphabetique) }
Procedure BuildRank;
Var I, J, V, X : LongInt; Swap : Boolean;
Begin
  For I := 0 To NPAYS - 1 Do
  Begin
    RankIdx[I] := I;
    RankVal[I] := RankValue(I, RankCrit);
  End;
  For I := 1 To NPAYS - 1 Do
  Begin
    X := RankIdx[I]; V := RankVal[I]; J := I - 1;
    While J >= 0 Do
    Begin
      If RankDesc Then Swap := RankVal[J] < V Else Swap := RankVal[J] > V;
      If Not Swap Then Break;
      RankIdx[J + 1] := RankIdx[J]; RankVal[J + 1] := RankVal[J];
      Dec(J);
    End;
    RankIdx[J + 1] := X; RankVal[J + 1] := V;
  End;
  RankOk := True;
End;

{ rang (1..NPAYS) du pays I }
Function RankOf(I : LongInt) : LongInt;
Var K : LongInt;
Begin
  If Not RankOk Then BuildRank;
  RankOf := 0;
  For K := 0 To NPAYS - 1 Do If RankIdx[K] = I Then
  Begin
    RankOf := K + 1;
    Exit;
  End;
End;

{ ==================================================================== }
{ Conversions de temperature (Outils, d'apres CONVERS.PAS)               }
{ ==================================================================== }
{ CONVERS.PAS passait par des fonctions composees (avec 273,16 pour le   }
{ kelvin et 491,69 pour le Rankine, et certaines compositions fausses).  }
{ Ici tout passe par le degre Celsius avec les definitions exactes :     }
{ K = C + 273,15 ; F = C x 9/5 + 32 ; Ra = (C + 273,15) x 9/5 ;          }
{ Re = C x 4/5 ; N = C x 33/100 ; De = (100 - C) x 3/2 ;                }
{ Ro = C x 21/40 + 7,5.                                                  }

Function ToC(V : Double; Sc : LongInt) : Double;
Begin
  Case Sc Of
    1 : ToC := (V - 32.0) * 5.0 / 9.0;
    2 : ToC := V - 273.15;
    3 : ToC := V * 5.0 / 9.0 - 273.15;
    4 : ToC := V * 1.25;
    5 : ToC := V * 100.0 / 33.0;
    6 : ToC := 100.0 - V * 2.0 / 3.0;
    7 : ToC := (V - 7.5) * 40.0 / 21.0;
  Else ToC := V;
  End;
End;

Function FromC(C : Double; Sc : LongInt) : Double;
Begin
  Case Sc Of
    1 : FromC := C * 9.0 / 5.0 + 32.0;
    2 : FromC := C + 273.15;
    3 : FromC := (C + 273.15) * 9.0 / 5.0;
    4 : FromC := C * 0.8;
    5 : FromC := C * 0.33;
    6 : FromC := (100.0 - C) * 1.5;
    7 : FromC := C * 21.0 / 40.0 + 7.5;
  Else FromC := C;
  End;
End;

Function ConvT(V : Double; Src, Dst : LongInt) : Double;
Begin
  ConvT := FromC(ToC(V, Src), Dst);
End;

{ nombre reel ecrit avec D decimales (sans zeros inutiles si Trim) ;
  Sep : separateur decimal }
Function RStr(V : Double; D : LongInt; Trim : Boolean; Sep : Char) : String;
Var S : String; K : LongInt;
Begin
  If V > 1.0E9 Then V := 1.0E9;
  If V < -1.0E9 Then V := -1.0E9;
  Str(V : 0 : D, S);
  If Trim And (Pos('.', S) > 0) Then
  Begin
    While (Length(S) > 0) And (S[Length(S)] = '0') Do Delete(S, Length(S), 1);
    If (Length(S) > 0) And (S[Length(S)] = '.') Then Delete(S, Length(S), 1);
  End;
  If (S = '-0') Then S := '0';
  K := Pos('.', S);
  If K > 0 Then S[K] := Sep;
  RStr := S;
End;

{ lecture d'un nombre (virgule ou point) ; False si invalide ou demesure }
Function ParseReal(S : String; Var V : Double) : Boolean;
Var K, E : LongInt;
Begin
  ParseReal := False;
  V := 0.0;
  S := TrimS(S);
  If (S = '') Or (Length(S) > 14) Then Exit;
  For K := 1 To Length(S) Do
  Begin
    If S[K] = ',' Then S[K] := '.';
    If Not (S[K] In ['0'..'9', '.', '-', '+']) Then Exit;
  End;
  Val(S, V, E);
  If E <> 0 Then Exit;
  If (V > 1.0E7) Or (V < -1.0E7) Then Exit;
  ParseReal := True;
End;

{ echelle d'apres son nom ou son symbole (-1 : inconnue) }
Function ScaleOf(S : String) : LongInt;
Var K : LongInt;
Begin
  ScaleOf := -1;
  S := Fold(TrimS(S));
  If (Length(S) > 0) And (S[1] = #248) Then S := Copy(S, 2, 20);
  If S = 'CELCIUS' Then S := 'CELSIUS';   { orthographe de CONVERS.PAS }
  For K := 0 To NSC - 1 Do
    If (S = ScKey[K]) Or (S = Fold(ScN[K])) Then ScaleOf := K;
  If S = 'RA' Then ScaleOf := 3;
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

Procedure SetClip(X1, Y1, X2, Y2 : LongInt);
Begin
  ClX1 := MaxI(X1, 0); ClY1 := MaxI(Y1, 0);
  ClX2 := MinI(X2, SW); ClY2 := MinI(Y2, SH);
End;

Procedure SurfSet(P : Pointer; W, H : LongInt);
Begin
  SP := P; SW := W; SH := H;
  SetClip(0, 0, W, H);
End;

{ rectangle plein, X2 et Y2 exclus }
Procedure Fill(X1, Y1, X2, Y2, C : LongInt);
Var Y : LongInt;
Begin
  If X1 < ClX1 Then X1 := ClX1;
  If Y1 < ClY1 Then Y1 := ClY1;
  If X2 > ClX2 Then X2 := ClX2;
  If Y2 > ClY2 Then Y2 := ClY2;
  If (X2 <= X1) Or (Y2 <= Y1) Then Exit;
  For Y := Y1 To Y2 - 1 Do FillChar(SP^[(SH - 1 - Y) * SW + X1], X2 - X1, C);
End;

Procedure Pix(X, Y, C : LongInt);
Begin
  If (X >= ClX1) And (Y >= ClY1) And (X < ClX2) And (Y < ClY2) Then SP^[(SH - 1 - Y) * SW + X] := C;
End;

Procedure HLine(X1, X2, Y, C : LongInt);
Begin
  Fill(X1, Y, X2 + 1, Y + 1, C);
End;

Procedure VLine(X, Y1, Y2, C : LongInt);
Begin
  Fill(X, Y1, X + 1, Y2 + 1, C);
End;

{ trait horizontal pointille (un point sur trois) }
Procedure HDots(X1, X2, Y, C : LongInt);
Var X : LongInt;
Begin
  X := X1;
  While X <= X2 Do
  Begin
    Pix(X, Y, C);
    X := X + 3;
  End;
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

{ zone blanche en creux (champ, liste) }
Procedure Sunken(X1, Y1, X2, Y2, Bg : LongInt);
Begin
  Fill(X1, Y1, X2 + 1, Y2 + 1, Bg);
  Bevel(X1, Y1, X2, Y2, cGrisF, cBlanc);
  Bevel(X1 + 1, Y1 + 1, X2 - 1, Y2 - 1, cNoir, cGris);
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
  For Y := MaxI(Y1, ClY1) To MinI(Y2, ClY2) - 1 Do
    For X := MaxI(X1, ClX1) To MinI(X2, ClX2) - 1 Do
      If ((X + Y) And 3) = 0 Then SP^[(SH - 1 - Y) * SW + X] := C;
End;

{ disque plein de rayon R }
Procedure Disc(Cx, Cy, R, C : LongInt);
Var Dy, Dx : LongInt;
Begin
  For Dy := -R To R Do
  Begin
    Dx := 0;
    While (Dx + 1) * (Dx + 1) + Dy * Dy <= R * R + R Do Inc(Dx);
    HLine(Cx - Dx, Cx + Dx, Cy + Dy, C);
  End;
End;

{ un caractere ; Y : haut de la cellule de 16 points }
Procedure Glyph(X, Y, Ch, C : LongInt);
Var R, B, Bits, Py, Top : LongInt;
Begin
  If FontH = 0 Then Exit;
  Top := Y + (16 - FontH) Div 2;
  For R := 0 To FontH - 1 Do
  Begin
    Py := Top + R;
    If (Py >= ClY1) And (Py < ClY2) Then
    Begin
      Bits := Font[Ch * FontH + R];
      If Bits <> 0 Then
        For B := 0 To 7 Do
          If ((Bits And ($80 Shr B)) <> 0) And (X + B >= ClX1) And (X + B < ClX2) Then
            SP^[(SH - 1 - Py) * SW + X + B] := C;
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

Procedure ArrowLeft(X, Y, C : LongInt);
Var I : LongInt;
Begin
  For I := 0 To 3 Do VLine(X + 3 - I, Y + I, Y + 6 - I, C);
End;

Procedure ArrowRight(X, Y, C : LongInt);
Var I : LongInt;
Begin
  For I := 0 To 3 Do VLine(X + I, Y + I, Y + 6 - I, C);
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

{ graduation d'un axe en dixiemes : pas "rond" (1, 2, 5 x 10^n degres en
  dixiemes) pour au plus N intervalles entre Lo et Hi }
Function AxisStep(Lo, Hi, N : LongInt) : LongInt;
Var S : LongInt;
Begin
  S := 10;
  While True Do
  Begin
    If (Hi - Lo) <= S * N Then Break;
    If (Hi - Lo) <= S * 2 * N Then Begin S := S * 2; Break; End;
    If (Hi - Lo) <= S * 5 * N Then Begin S := S * 5; Break; End;
    S := S * 10;
  End;
  AxisStep := S;
End;

{ multiple de S inferieur ou egal (FloorTo) ou superieur ou egal (CeilTo) }
Function FloorTo(V, S : LongInt) : LongInt;
Begin
  If V >= 0 Then FloorTo := (V Div S) * S Else FloorTo := -(((-V) + S - 1) Div S) * S;
End;

Function CeilTo(V, S : LongInt) : LongInt;
Begin
  CeilTo := -FloorTo(-V, S);
End;

{ ==================================================================== }
{ Fenetre principale : barre d'outils, liste des pays, barre d'etat      }
{ ==================================================================== }

Const
  { liste des pays }
  LBX1 = 4; LBX2 = LSTW - 4;
  LY1 = VTOP + SRCH + 4;
  LY2 = VBOT - 6;
  LSBX = LSTW - 6 - SBW;
  { zone des vues }
  VX1 = VX; VX2 = CW - 4;
  VY1 = VTOP + 4; VY2 = VBOT - 4;
  { graphique des vues d'un pays }
  GY1 = VTOP + 4 + HDRH + 6;
  { carte du monde }
  MPX = VX + 4; MPY = VTOP + 26; MPW = 432; MPH = 216;
  { histogramme du monde }
  HBIN0 = -500; HBINW = 50; HNB = 17;

Var
  { geometrie du dernier graphique (survol) }
  ChPL, ChPR, ChPT, ChPB, ChBW, ChNS, ChAlo, ChAhi : LongInt;
  { series du graphique : valeurs affichees (dixiemes, unite choisie),
    valeurs en Celsius (couleurs), couleur fixe (-1 : selon la temperature) }
  GV, GT : Array[0..3, 0..11] Of LongInt;
  GCol : Array[0..3] Of LongInt;
  GMean : LongInt;             { moyenne tracee (dixiemes, unite choisie) }
  GHasMean : Boolean;
  { classement : lignes montrees }
  RkY0, RkRows : LongInt;
  { histogramme du monde }
  HCnt : Array[0..HNB - 1] Of LongInt;
  HY1, HY2 : LongInt;

Procedure TbAdd(S : String; Cmd, W : LongInt);
Var X : LongInt;
Begin
  If TbN = 0 Then X := 4 Else X := TbX2[TbN - 1] + 3;
  If (Cmd = CM_UNIT) Or (Cmd = CM_PREV) Then X := X + 8;
  TbLab[TbN] := S; TbCmd[TbN] := Cmd;
  TbX1[TbN] := X; TbX2[TbN] := X + W - 1;
  Inc(TbN);
End;

Procedure InitToolbar;
Begin
  TbN := 0;
  TbAdd('Moyennes', CM_VIEW + V_AVG, 78);
  TbAdd('Min-Max', CM_VIEW + V_MMX, 68);
  TbAdd('Tableau', CM_VIEW + V_TAB, 68);
  TbAdd('Comparer', CM_VIEW + V_CMP, 76);
  TbAdd('Classement', CM_VIEW + V_RANK, 92);
  TbAdd('Monde', CM_VIEW + V_WORLD, 54);
  TbAdd(#248'C', CM_UNIT + U_C, 32);
  TbAdd(#248'F', CM_UNIT + U_F, 32);
  TbAdd('K', CM_UNIT + U_K, 32);
  TbAdd('', CM_PREV, 24);
  TbAdd('', CM_NEXT, 24);
End;

Function TbActive(K : LongInt) : Boolean;
Var C : LongInt;
Begin
  C := TbCmd[K];
  If (C > CM_VIEW) And (C <= CM_VIEW + 6) Then TbActive := View = C - CM_VIEW
  Else If (C >= CM_UNIT) And (C <= CM_UNIT + 2) Then TbActive := UnitM = C - CM_UNIT
  Else TbActive := False;
End;

Procedure DrawToolbar;
Var K : LongInt; D : Boolean;
Begin
  Fill(0, 0, CW, BARH, cGris);
  HLine(0, CW - 1, 0, cBlanc);
  HLine(0, CW - 1, BARH - 1, cGrisF);
  For K := 0 To TbN - 1 Do
  Begin
    D := TbActive(K) Or (Pressed = K);
    Button(TbX1[K], 3, TbX2[K], BARH - 5, TbLab[K], D, True);
    If TbCmd[K] = CM_PREV Then ArrowLeft(TbX1[K] + 10 + Ord(D), 10 + Ord(D), cNoir);
    If TbCmd[K] = CM_NEXT Then ArrowRight(TbX1[K] + 11 + Ord(D), 10 + Ord(D), cNoir);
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

{ lignes visibles de la liste }
Function LRows : LongInt;
Begin
  LRows := (LY2 - LY1) Div ROWH;
End;

{ premiere ligne : bornes, et pays courant visible si Show }
Procedure FixTop(Show : Boolean);
Var P, N : LongInt;
Begin
  N := LRows;
  If Show Then
  Begin
    P := FPos;
    If P >= 0 Then
    Begin
      If P < LTop Then LTop := P;
      If P >= LTop + N Then LTop := P - N + 1;
    End;
  End;
  If LTop > FN - N Then LTop := FN - N;
  If LTop < 0 Then LTop := 0;
End;

Procedure DrawList;
Var K, I, Y, N : LongInt; S : String;
Begin
  Fill(0, BARH, LSTW, VBOT, cGris);
  { zone de recherche }
  Sunken(LBX1, VTOP + 4, LBX2, VTOP + 23, cBlanc);
  If Filter = '' Then Text(LBX1 + 6, VTOP + 6, 'Rechercher un pays', cGrisF)
  Else
  Begin
    S := Filter;
    If Length(S) > 19 Then S := Copy(S, Length(S) - 18, 19);
    Text(LBX1 + 6, VTOP + 6, S, cNoir);
    VLine(LBX1 + 6 + Length(S) * 8, VTOP + 7, VTOP + 20, cNoir);
  End;
  { liste }
  Sunken(LBX1, LY1 - 2, LBX2, LY2 + 1, cBlanc);
  N := LRows;
  SetClip(LBX1 + 2, LY1, LSBX, LY2);
  For K := 0 To N - 1 Do
  Begin
    I := LTop + K;
    If I >= FN Then Break;
    Y := LY1 + K * ROWH;
    If FIdx[I] = Cur Then
    Begin
      Fill(LBX1 + 2, Y, LSBX, Y + ROWH, cBleu);
      TextC(LBX1 + 6, Y, LSBX - LBX1 - 8, PNom[FIdx[I]], cBlanc);
    End
    Else TextC(LBX1 + 6, Y, LSBX - LBX1 - 8, PNom[FIdx[I]], cNoir);
  End;
  If FN = 0 Then Text(LBX1 + 8, LY1 + 4, '(aucun pays)', cGrisF);
  SetClip(0, 0, SW, SH);
  SbDraw(LSBX, LY1, LY2, LTop, MaxI(0, FN - N), N);
End;

Procedure DrawStatus;
Var S : String;
Begin
  Fill(0, VBOT, CW, CH, cGris);
  HLine(0, CW - 1, VBOT, cBlanc);
  Sunken(3, VBOT + 3, CW - 214, CH - 3, cGris);
  Sunken(CW - 210, VBOT + 3, CW - 4, CH - 3, cGris);
  SetClip(6, VBOT + 3, CW - 216, CH - 3);
  Text(8, VBOT + 4, StatMsg, cNoir);
  SetClip(0, 0, SW, SH);
  If Filter <> '' Then S := IStr(FN) + ' pays sur ' + IStr(NPAYS) Else S := IStr(NPAYS) + ' pays';
  S := S + ' - ' + UnitS[UnitM];
  TextR(CW - 206, VBOT + 4, 196, S, cNoir);
End;

{ en-tete d'une vue de pays }
Procedure DrawHeader;
Var X, Y, H, C, W : LongInt; S : String;
Begin
  Sunken(VX1, VY1, VX2, VY1 + HDRH - 1, cBlanc);
  X := VX1 + 8; Y := VY1 + 4;
  SetClip(VX1 + 2, VY1 + 2, VX2 - 1, VY1 + HDRH - 2);
  S := 'Capitale : ' + PCap[Cur];
  If (VX2 - 8 - X) - Length(S) * 8 - 16 < 176 Then S := PCap[Cur];
  W := (VX2 - 8 - X) - Length(S) * 8 - 16;
  TextB(X, Y, Clip(PNom[Cur], W), cBleu);
  TextR(X + W + 16, Y, Length(S) * 8, S, cNoir);
  S := 'Lat. ' + LatS(Cur) + '   Long. ' + LonS(Cur) + '   ' + Thou(PSup[Cur]) + ' km'#253;
  Text(X, Y + 16, S, cGrisF);
  Text(X, Y + 32, 'Moyenne annuelle : ' + FT(AnnMean(Cur)), cNoir);
  TextR(X + 220, Y + 32, VX2 - X - 228, Regime(Cur), cVert);
  H := HotMonth(Cur); C := ColdMonth(Cur);
  Text(X, Y + 48, 'Chaud : ' + MoisN[H] + ' ' + Dec1(Cv(TAvg(Cur, H))), cRouge);
  Text(X + 26 * 8, Y + 48, 'Froid : ' + MoisN[C] + ' ' + Dec1(Cv(TAvg(Cur, C))) + ' ' + US, cBleu);
  SetClip(0, 0, SW, SH);
End;

{ ==================================================================== }
{ Graphique en colonnes (GV, GT, GCol ; NS series)                       }
{ ==================================================================== }

Function ChY(V : LongInt) : LongInt;
Begin
  If ChAhi = ChAlo Then ChY := ChPB
  Else ChY := ChPB - ((V - ChAlo) * (ChPB - ChPT)) Div (ChAhi - ChAlo);
End;

{ etiquette d'un axe (dixiemes) : entiere si le pas est en degres entiers }
Function AxLab(V, Step : LongInt) : String;
Begin
  If Step Mod 10 = 0 Then AxLab := IStr(V Div 10) Else AxLab := Dec1(V);
End;

{ cadre et colonnes ; BotX : place gardee sous les mois (legendes) }
Procedure ColChart(X1, Y1, X2, Y2 : LongInt; Title : String; NS, BotX : LongInt);
Var Lo, Hi, Step, V, S, M, Bx, Cw, X, Yb, Yv, B, C, Y : LongInt; Lab : String;
Begin
  Sunken(X1, Y1, X2, Y2, cBlanc);
  SetClip(X1 + 2, Y1 + 2, X2 - 1, Y2 - 1);
  TextB(X1 + 8, Y1 + 4, Title, cNoir);
  ChNS := NS;
  ChPL := X1 + 48; ChPR := X2 - 10;
  ChPT := Y1 + 44; ChPB := Y2 - 24 - BotX;
  ChBW := (ChPR - ChPL) Div 12;
  ChPR := ChPL + ChBW * 12;
  { bornes de l'axe }
  Lo := GV[0, 0]; Hi := Lo;
  For S := 0 To NS - 1 Do
    For M := 0 To 11 Do
    Begin
      Lo := MinI(Lo, GV[S, M]); Hi := MaxI(Hi, GV[S, M]);
    End;
  If UnitM <> U_K Then
  Begin
    Lo := MinI(Lo, 0); Hi := MaxI(Hi, 0);
  End;
  If Hi - Lo < 20 Then
  Begin
    Hi := Hi + 10; Lo := Lo - 10;
  End;
  Step := AxisStep(Lo, Hi, 6);
  ChAlo := FloorTo(Lo, Step); ChAhi := CeilTo(Hi, Step);
  { place pour l'etiquette sous une colonne negative qui touche le bas }
  If (Lo < 0) And (NS = 1) And ShowVals And (ChAhi > ChAlo) Then
    If ((Lo - ChAlo) * (ChPB - ChPT)) Div (ChAhi - ChAlo) < 18 Then ChAlo := ChAlo - Step;
  { quadrillage et graduations }
  V := ChAlo;
  While V <= ChAhi Do
  Begin
    Y := ChY(V);
    If ShowGrid And (V <> ChAlo) Then HDots(ChPL + 1, ChPR, Y, cGris);
    HLine(ChPL - 4, ChPL, Y, cNoir);
    Lab := AxLab(V, Step);
    TextR(X1 + 2, Y - 8, ChPL - X1 - 8, Lab, cNoir);
    V := V + Step;
  End;
  Text(X1 + 6, ChPT - 21, US, cGrisF);
  VLine(ChPL, ChPT - 4, ChPB, cNoir);
  { ligne de base : 0 (ou le bas de l'axe en kelvins) }
  B := 0;
  If B < ChAlo Then B := ChAlo;
  If B > ChAhi Then B := ChAhi;
  Yb := ChY(B);
  { colonnes }
  Cw := (ChBW - 6) Div NS;
  If Cw < 3 Then Cw := 3;
  For M := 0 To 11 Do
  Begin
    Bx := ChPL + M * ChBW + (ChBW - Cw * NS) Div 2;
    If (HovM = M) Then Fill(ChPL + M * ChBW + 1, ChPT - 4, ChPL + (M + 1) * ChBW, ChPB, cGris);
    For S := 0 To NS - 1 Do
    Begin
      X := Bx + S * Cw;
      Yv := ChY(GV[S, M]);
      If GCol[S] < 0 Then C := TColor(GT[S, M]) Else C := GCol[S];
      If Yv <= Yb Then
      Begin
        Fill(X, Yv, X + Cw - 1, Yb, C);
        Frame(X, Yv, X + Cw - 2, Yb, cNoir);
        If Cw >= 8 Then VLine(X + 1, Yv + 1, Yb - 1, cBlanc);
      End
      Else
      Begin
        Fill(X, Yb, X + Cw - 1, Yv + 1, C);
        Frame(X, Yb, X + Cw - 2, Yv, cNoir);
        If Cw >= 8 Then VLine(X + 1, Yb + 1, Yv - 1, cBlanc);
      End;
      If ShowVals And ((NS = 1) Or (Cw >= 24)) Then
      Begin
        Lab := IStr(DivR(GV[S, M], 10));
        If GV[S, M] >= B Then TextM(X - 8, Yv - 16, Cw + 15, Lab, cNoir)
        Else TextM(X - 8, Yv + 1, Cw + 15, Lab, cNoir);
      End;
    End;
    TextM(ChPL + M * ChBW, ChPB + 4, ChBW, MoisC[M], cNoir);
  End;
  HLine(ChPL, ChPR, Yb, cNoir);
  { moyenne annuelle }
  If ShowMean And GHasMean Then
  Begin
    Y := ChY(GMean);
    X := ChPL;
    While X < ChPR Do
    Begin
      HLine(X, MinI(X + 5, ChPR), Y, cRouge);
      X := X + 9;
    End;
    { legende sur la ligne du titre (sans cacher les valeurs des colonnes),
      sinon au bout de la ligne }
    Lab := 'Moyenne ' + Dec1(GMean);
    X := X2 - 8 - Length(Lab) * 8;
    If X - 20 > X1 + 12 + Length(Title) * 8 Then
    Begin
      HLine(X - 18, X - 13, Y1 + 12, cRouge);
      HLine(X - 9, X - 4, Y1 + 12, cRouge);
      Text(X, Y1 + 4, Lab, cRouge);
    End
    Else
    Begin
      Fill(ChPR - Length(Lab) * 8 - 6, Y - 16, ChPR - 1, Y - 1, cBlanc);
      Text(ChPR - Length(Lab) * 8 - 3, Y - 16, Lab, cRouge);
    End;
  End;
  SetClip(0, 0, SW, SH);
End;

{ petit carre de legende + texte }
Procedure LegItem(X, Y, C : LongInt; S : String; Tc : LongInt);
Begin
  Fill(X, Y + 4, X + 10, Y + 14, C);
  Frame(X, Y + 4, X + 9, Y + 13, cNoir);
  Text(X + 14, Y, S, Tc);
End;

{ echelle des couleurs (seuils dans l'unite choisie) }
Procedure ColorScale(X, Y : LongInt);
Const Th : Array[0..5] Of LongInt = (-100, 0, 100, 180, 240, 280);
Var K : LongInt; S : String;
Begin
  For K := 0 To 6 Do
  Begin
    If K = 0 Then S := '<' + IStr(DivR(Cv(Th[0]), 10))
    Else If K = 6 Then S := '>' + IStr(DivR(Cv(Th[5]), 10))
    Else S := IStr(DivR(Cv(Th[K - 1]), 10));
    If K = 0 Then LegItem(X, Y, TColor(-200), S, cNoir)
    Else If K = 6 Then LegItem(X, Y, TColor(300), S, cNoir)
    Else LegItem(X, Y, TColor(Th[K - 1]), S, cNoir);
    X := X + 14 + Length(S) * 8 + 8;
  End;
End;

{ ==================================================================== }
{ Vues                                                                  }
{ ==================================================================== }

Procedure ViewAvg;
Var M : LongInt;
Begin
  DrawHeader;
  For M := 0 To 11 Do
  Begin
    GV[0, M] := Cv(TAvg(Cur, M)); GT[0, M] := TAvg(Cur, M);
  End;
  GCol[0] := -1;
  GMean := Cv(AnnMean(Cur)); GHasMean := True;
  ColChart(VX1, GY1, VX2, VY2, 'Temp'#130'ratures moyennes mensuelles (' + US + ')', 1, 18);
  ColorScale(ChPL - 30, ChPB + 22);
End;

Procedure ViewMmx;
Var M, S, X : LongInt;
Begin
  DrawHeader;
  For S := 0 To 2 Do
    For M := 0 To 11 Do
    Begin
      GV[S, M] := Cv(TSer(Cur, (S + 1) Mod 3, M));
      GT[S, M] := TSer(Cur, (S + 1) Mod 3, M);
    End;
  GCol[0] := cBleuC; GCol[1] := cVertC; GCol[2] := cRougeC;
  GHasMean := False;
  ColChart(VX1, GY1, VX2, VY2, 'Minimums, moyennes et maximums (' + US + ')', 3, 18);
  X := ChPL;
  LegItem(X, ChPB + 22, cBleuC, 'Minimum', cNoir);
  LegItem(X + 110, ChPB + 22, cVertC, 'Moyenne', cNoir);
  LegItem(X + 220, ChPB + 22, cRougeC, 'Maximum', cNoir);
End;

Procedure ViewTable;
Const CX : Array[0..5] Of LongInt = (0, 80, 148, 216, 284, 352);
Var X, Y, M, K, H, C, V, Tw : LongInt; S : String;

  Procedure Cell(Col, Yc : LongInt; S : String; Cl : LongInt; Bold : Boolean);
  Begin
    If Col = 0 Then
    Begin
      If Bold Then TextB(X + 4, Yc, S, Cl) Else Text(X + 4, Yc, S, Cl);
    End
    Else If Bold Then
    Begin
      TextR(X + CX[Col] - 6, Yc, 64, S, Cl);
      TextR(X + CX[Col] - 5, Yc, 64, S, Cl);
    End
    Else TextR(X + CX[Col] - 6, Yc, 64, S, Cl);
  End;

Begin
  DrawHeader;
  Sunken(VX1, GY1, VX2, VY2, cBlanc);
  SetClip(VX1 + 2, GY1 + 2, VX2 - 1, VY2 - 1);
  X := VX1 + 6; Y := GY1 + 4; Tw := VX2 - VX1 - 12;
  { en-tete }
  Fill(X - 2, Y, X + Tw, Y + 17, cGris);
  Bevel(X - 2, Y, X + Tw - 1, Y + 16, cBlanc, cGrisF);
  Cell(0, Y + 1, 'Mois', cNoir, True);
  Cell(1, Y + 1, 'Minimum', cNoir, True);
  Cell(2, Y + 1, 'Moyenne', cNoir, True);
  Cell(3, Y + 1, 'Maximum', cNoir, True);
  Cell(4, Y + 1, #144'cart', cNoir, True);
  Cell(5, Y + 1, 'vs ann.', cNoir, True);
  H := HotMonth(Cur); C := ColdMonth(Cur);
  Y := Y + 18;
  For M := 0 To 11 Do
  Begin
    If HovM = M Then Fill(X - 2, Y, X + Tw, Y + ROWH, cGris)
    Else If Odd(M) Then Hatch(X - 2, Y, X + Tw, Y + ROWH, cGris);
    Cell(0, Y, MoisN[M], cNoir, False);
    Cell(1, Y, Dec1(Cv(TMin(Cur, M))), cBleu, False);
    If M = H Then K := cRouge Else If M = C Then K := cBleu Else K := cNoir;
    Cell(2, Y, Dec1(Cv(TAvg(Cur, M))), K, (M = H) Or (M = C));
    Cell(3, Y, Dec1(Cv(TMax(Cur, M))), cRouge, False);
    Cell(4, Y, Dec1(CvD(TMax(Cur, M) - TMin(Cur, M))), cNoir, False);
    Cell(5, Y, FDS(TAvg(Cur, M) - AnnMean(Cur)), cGrisF, False);
    Y := Y + ROWH;
  End;
  HLine(X - 2, X + Tw - 1, Y + 1, cNoir);
  Y := Y + 3;
  Cell(0, Y, 'Ann'#130'e', cNoir, True);
  Cell(1, Y, Dec1(Cv(TMin(Cur, AbsMinM(Cur)))), cBleu, True);
  Cell(2, Y, Dec1(Cv(AnnMean(Cur))), cNoir, True);
  Cell(3, Y, Dec1(Cv(TMax(Cur, AbsMaxM(Cur)))), cRouge, True);
  Cell(4, Y, Dec1(CvD(TMax(Cur, AbsMaxM(Cur)) - TMin(Cur, AbsMinM(Cur)))), cNoir, True);
  Cell(5, Y, '(' + US + ')', cGrisF, False);
  { saisons }
  Y := Y + 20;
  If PLat[Cur] < 0 Then S := 'Saisons (h'#130'misph'#138're sud, hiver = juin-ao'#150't)'
  Else S := 'Saisons (h'#130'misph'#138're nord, hiver = d'#130'c.-f'#130'v.)';
  TextB(X + 4, Y, S, cBleu);
  Y := Y + 17;
  For K := 0 To 3 Do
  Begin
    V := K;
    If PLat[Cur] < 0 Then V := (K + 2) Mod 4;
    Case V Of
      0 : S := 'Hiver';
      1 : S := 'Printemps';
      2 : S := #144't'#130;
    Else S := 'Automne';
    End;
    Text(X + 4 + K * 104, Y, S, cNoir);
    TextB(X + 4 + K * 104, Y + 16, FT(Season(Cur, K)), TColor(Season(Cur, K)) And 7);
  End;
  SetClip(0, 0, SW, SH);
End;

Function CmpColor(K : LongInt) : LongInt;
Begin
  Case K Of
    0 : CmpColor := cBleu;
    1 : CmpColor := cRouge;
    2 : CmpColor := cVert;
  Else CmpColor := cMagenta;
  End;
End;

Function CmpTitle : String;
Begin
  Case CmpKind Of
    1 : CmpTitle := 'Comparaison des minimums (' + US + ')';
    2 : CmpTitle := 'Comparaison des maximums (' + US + ')';
  Else CmpTitle := 'Comparaison des moyennes (' + US + ')';
  End;
End;

Procedure ViewCmp;
Var S, M, X, Y : LongInt;
Begin
  If CmpN = 0 Then
  Begin
    CmpN := 1; CmpIdx[0] := Cur;
  End;
  For S := 0 To CmpN - 1 Do
  Begin
    For M := 0 To 11 Do
    Begin
      GT[S, M] := TSer(CmpIdx[S], CmpKind, M);
      GV[S, M] := Cv(GT[S, M]);
    End;
    GCol[S] := CmpColor(S);
  End;
  GHasMean := False;
  ColChart(VX1, VY1, VX2, VY2, CmpTitle, CmpN, 40);
  SetClip(VX1 + 2, VY1 + 2, VX2 - 1, VY2 - 1);
  For S := 0 To CmpN - 1 Do
  Begin
    X := ChPL - 30 + (S Mod 2) * 206;
    Y := ChPB + 24 + (S Div 2) * 18;
    LegItem(X, Y, CmpColor(S), Clip(PNom[CmpIdx[S]], 120) + ' (' + Dec1(Cv(SerMean(CmpIdx[S], CmpKind))) + ')', cNoir);
  End;
  SetClip(0, 0, SW, SH);
End;

{ classement : premiere ligne pour que le pays courant soit visible }
Procedure RankShow;
Var R : LongInt;
Begin
  If Not RankOk Then BuildRank;
  R := RankOf(Cur) - 1;
  If R < RankTop Then RankTop := R;
  If (RkRows > 0) And (R >= RankTop + RkRows) Then RankTop := R - RkRows + 1;
  If RankTop > NPAYS - RkRows Then RankTop := NPAYS - RkRows;
  If RankTop < 0 Then RankTop := 0;
End;

Function RankTitle : String;
Var S : String;
Begin
  S := RankN[RankCrit];
  If RankDesc Then S := S + ', d'#130'croissant' Else S := S + ', croissant';
  RankTitle := 'Classement : ' + S;
End;

Procedure ViewRank;
Var K, I, Y, X, V, Vmin, Vmax, Bw, Bx, L, C : LongInt;
Begin
  If Not RankOk Then BuildRank;
  Sunken(VX1, VY1, VX2, VY2, cBlanc);
  SetClip(VX1 + 2, VY1 + 2, VX2 - 1, VY2 - 1);
  X := VX1 + 6;
  TextB(X, VY1 + 4, RankTitle + ' (' + US + ')', cNoir);
  Y := VY1 + 24;
  Fill(X - 2, Y, VX2 - SBW - 3, Y + 18, cGris);
  Bevel(X - 2, Y, VX2 - SBW - 4, Y + 17, cBlanc, cGrisF);
  Text(X + 2, Y + 1, 'Rang', cNoir);
  Text(X + 46, Y + 1, 'Pays', cNoir);
  TextR(X + 220, Y + 1, 66, 'Valeur', cNoir);
  RkY0 := Y + 20;
  RkRows := (VY2 - 2 - RkY0) Div ROWH;
  If RankTop > NPAYS - RkRows Then RankTop := NPAYS - RkRows;
  If RankTop < 0 Then RankTop := 0;
  Vmin := RankVal[0]; Vmax := Vmin;
  For K := 0 To NPAYS - 1 Do
  Begin
    Vmin := MinI(Vmin, RankVal[K]); Vmax := MaxI(Vmax, RankVal[K]);
  End;
  If Vmax = Vmin Then Vmax := Vmin + 1;
  Bx := X + 296; Bw := VX2 - SBW - 8 - Bx;
  For K := 0 To RkRows - 1 Do
  Begin
    I := RankTop + K;
    If I >= NPAYS Then Break;
    Y := RkY0 + K * ROWH;
    V := RankVal[I];
    If RankIdx[I] = Cur Then
    Begin
      Fill(X - 2, Y, VX2 - SBW - 3, Y + ROWH, cBleu);
      C := cBlanc;
    End
    Else C := cNoir;
    TextR(X - 2, Y, 32, IStr(I + 1), C);
    TextC(X + 46, Y, 170, PNom[RankIdx[I]], C);
    If RankCrit = RK_AMPL Then TextR(X + 220, Y, 66, Dec1(CvD(V)), C)
    Else TextR(X + 220, Y, 66, Dec1(Cv(V)), C);
    L := ((V - Vmin) * Bw) Div (Vmax - Vmin);
    If L < 2 Then L := 2;
    If RankCrit = RK_AMPL Then C := cMagentaC Else C := TColor(V);
    Fill(Bx, Y + 3, Bx + L, Y + 13, C);
    Frame(Bx, Y + 3, Bx + L - 1, Y + 12, cNoir);
  End;
  SetClip(0, 0, SW, SH);
  SbDraw(VX2 - SBW - 1, RkY0, RkY0 + RkRows * ROWH, RankTop, MaxI(0, NPAYS - RkRows), RkRows);
End;

{ position d'un pays sur la carte }
Procedure MapXY(I : LongInt; Var X, Y : LongInt);
Begin
  X := MPX + ((PLon[I] + 10800) * MPW) Div 21600;
  Y := MPY + ((5400 - PLat[I]) * MPH) Div 10800;
End;

{ tranche de l'histogramme d'une moyenne (dixiemes de degre Celsius) }
Function HBin(T : LongInt) : LongInt;
Var B : LongInt;
Begin
  B := FloorTo(T - HBIN0, HBINW) Div HBINW;
  If B < 0 Then B := 0;
  If B >= HNB Then B := HNB - 1;
  HBin := B;
End;

Procedure ViewWorld;
Var K, X, Y, L, Hm, Bw, Bx, Lab : LongInt; S : String;
Begin
  Sunken(VX1, VY1, VX2, VY2, cBlanc);
  SetClip(VX1 + 2, VY1 + 2, VX2 - 1, VY2 - 1);
  TextB(VX1 + 8, VY1 + 4, 'Moyennes annuelles dans le monde (' + US + ')', cNoir);
  { fond et quadrillage (30 degres) }
  Fill(MPX, MPY, MPX + MPW, MPY + MPH, cBlanc);
  Frame(MPX - 1, MPY - 1, MPX + MPW, MPY + MPH, cGrisF);
  For K := 1 To 11 Do
  Begin
    X := MPX + (K * MPW) Div 12;
    Y := MPY;
    While Y < MPY + MPH Do
    Begin
      Pix(X, Y, cGris);
      Y := Y + 3;
    End;
  End;
  For K := 1 To 5 Do HDots(MPX, MPX + MPW - 1, MPY + (K * MPH) Div 6, cGris);
  HLine(MPX, MPX + MPW - 1, MPY + MPH Div 2, cGrisF);
  HDots(MPX, MPX + MPW - 1, MPY + ((5400 - 1406) * MPH) Div 10800, cRougeC);
  HDots(MPX, MPX + MPW - 1, MPY + ((5400 + 1406) * MPH) Div 10800, cRougeC);
  { pays }
  For K := 0 To NPAYS - 1 Do
    If K <> Cur Then
    Begin
      MapXY(K, X, Y);
      Fill(X - 2, Y - 2, X + 3, Y + 3, TColor(AnnMean(K)));
      Frame(X - 3, Y - 3, X + 3, Y + 3, cNoir);
    End;
  MapXY(Cur, X, Y);
  Fill(X - 4, Y - 4, X + 5, Y + 5, TColor(AnnMean(Cur)));
  Frame(X - 5, Y - 5, X + 5, Y + 5, cNoir);
  Frame(X - 6, Y - 6, X + 6, Y + 6, cBlanc);
  Frame(X - 7, Y - 7, X + 7, Y + 7, cNoir);
  S := PNom[Cur] + ' ' + Dec1(Cv(AnnMean(Cur)));
  If X + 10 + Length(S) * 8 > MPX + MPW Then L := X - 10 - Length(S) * 8 Else L := X + 10;
  If Y - 20 < MPY Then Y := Y + 12 Else Y := Y - 20;
  Fill(L - 2, Y, L + Length(S) * 8 + 2, Y + 16, cJaune);
  Frame(L - 2, Y, L + Length(S) * 8 + 2, Y + 16, cNoir);
  Text(L, Y, S, cNoir);
  { histogramme }
  For K := 0 To HNB - 1 Do HCnt[K] := 0;
  For K := 0 To NPAYS - 1 Do Inc(HCnt[HBin(AnnMean(K))]);
  Hm := 1;
  For K := 0 To HNB - 1 Do Hm := MaxI(Hm, HCnt[K]);
  Y := MPY + MPH + 6;
  ColorScale(VX1 + 8, Y);
  TextR(VX2 - 140, Y, 132, 'Tranches de 5 '#248'C', cGrisF);
  HY1 := Y + 30; HY2 := VY2 - 22;
  Bw := MPW Div HNB;
  For K := 0 To HNB - 1 Do
  Begin
    Bx := MPX + K * Bw;
    L := (HCnt[K] * (HY2 - HY1)) Div Hm;
    If (HovS = 9) And (HovM = K) Then Fill(Bx, HY1 - 14, Bx + Bw, HY2, cGris);
    If HCnt[K] > 0 Then
    Begin
      Fill(Bx + 2, HY2 - L, Bx + Bw - 2, HY2, TColor(HBIN0 + K * HBINW + HBINW Div 2));
      Frame(Bx + 2, HY2 - L, Bx + Bw - 3, HY2, cNoir);
      TextM(Bx - 4, HY2 - L - 16, Bw + 8, IStr(HCnt[K]), cNoir);
    End;
    If Not Odd(K) Then
    Begin
      Lab := DivR(Cv(HBIN0 + K * HBINW), 10);
      L := Bx - Length(IStr(Lab)) * 4;
      If L < VX1 + 3 Then L := VX1 + 3;
      Text(L, HY2 + 2, IStr(Lab), cGrisF);
      VLine(Bx, HY2, HY2 + 2, cNoir);
    End;
  End;
  HLine(MPX, MPX + Bw * HNB, HY2, cNoir);
  SetClip(0, 0, SW, SH);
End;

Procedure RenderAll;
Begin
  SurfSet(@Fb, CW, CH);
  Fill(0, 0, CW, CH, cGris);
  DrawToolbar;
  DrawList;
  Case View Of
    V_MMX : ViewMmx;
    V_TAB : ViewTable;
    V_CMP : ViewCmp;
    V_RANK : ViewRank;
    V_WORLD : ViewWorld;
  Else ViewAvg;
  End;
  DrawStatus;
End;

Procedure Redraw;
Begin
  If OsClient <> 0 Then Dummy := WinInvalidateRect(OsClient, 0, 0);
End;

{ ==================================================================== }
{ Boites de dialogue                                                    }
{ ==================================================================== }
{ Les boites sont des fenetres cadres de PM (bordure de dialogue) dont   }
{ la zone client est une classe du programme ; la fenetre principale    }
{ est desactivee pendant la boite et les messages sont distribues par   }
{ une boucle WinGetMsg (PmModal).                                       }

Var
  PmLevel : LongInt;
  PmEnd : Array[0..7] Of LongInt;   { 0 : ouverte, 1 : OK, 2 : annulee, 3.. : autre }
  PmTopFr : LongInt;
  Fb2 : Array[0..616 * 400 - 1] Of Byte;   { image des boites }
  Bmi2 : Array[0..16 + 256 * 4 - 1] Of Byte;

Procedure DlgEnter;
Begin
  Inc(InDlg);
End;

Procedure DlgLeave;
Begin
  If InDlg > 0 Then Dec(InDlg);
  Redraw;
End;

Function PmBox(Title, Txt : String; Fl : LongInt) : LongInt;
Var Own : LongInt;
Begin
  If TestMode Or (OsClient = 0) Then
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

{ recopie de l'image Fb2 (W x H) au point X, Y (depuis le haut) d'une zone
  client de hauteur Hh }
Procedure BlitAt(Hps, W, H, X, Y, Hh : LongInt);
Var P : Array[0..7] Of LongInt;
Begin
  InitBmi(W, H, LongInt(@Bmi2));
  P[0] := X; P[1] := Hh - Y - H; P[2] := X + W; P[3] := Hh - Y;
  P[4] := 0; P[5] := 0; P[6] := W; P[7] := H;
  Dummy := GpiDrawBits(Hps, LongInt(@Fb2), LongInt(@Bmi2), 4, LongInt(@P), $CC, 0);
End;

{ --------------------------------------------------------------------- }
{ Formulaire : libelles, champs, cases, listes deroulantes              }
{ --------------------------------------------------------------------- }

Const
  FM_MAX = 16;
  FK_LABEL = 0; FK_EDIT = 1; FK_CHECK = 2; FK_COMBO = 3; FK_SECT = 4;
  LS_PAYS = 1;                 { liste des pays precedee de "(aucun)" }
  LS_PAYS1 = 2;                { liste des pays }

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

Procedure FmComboSrc(Lab : String; Src, Sel : LongInt);
Begin
  FmAdd(FK_COMBO, Lab, '');
  FmSrc[FmN - 1] := Src;
  FmSel[FmN - 1] := Sel;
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
  Fr := PmOpenBox('TEMPFORM', Title, FmW, Hh, Cl);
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
          If FmSrc[K] = LS_PAYS Then
          Begin
            Dummy := WinSendMsg(FmHw[K], LM_INSERTITEM, $FFFF, OsZ('(aucun)'));
            For P := 0 To NPAYS - 1 Do Dummy := WinSendMsg(FmHw[K], LM_INSERTITEM, $FFFF, OsZ(PNom[P]));
          End
          Else If FmSrc[K] = LS_PAYS1 Then
          Begin
            For P := 0 To NPAYS - 1 Do Dummy := WinSendMsg(FmHw[K], LM_INSERTITEM, $FFFF, OsZ(PNom[P]));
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
{ Boite de texte (fiches, aide, A propos)                               }
{ --------------------------------------------------------------------- }

Var
  TdL : Array[0..25] Of String[76];
  TdN, TdW, TdH : LongInt;
  TdIcon : Boolean;

{ icone de l'application : thermometre devant des colonnes, agrandie deux
  fois ; X, Y : coin haut gauche }
Procedure DrawIcon(X, Y : LongInt);

  Procedure B2(X1, Y1, X2, Y2, C : LongInt);
  Begin
    { coordonnees de l'icone de 32 x 32 (Y vers le haut) }
    Fill(X + X1 * 2, Y + (31 - Y2) * 2, X + X2 * 2 + 2, Y + (31 - Y1) * 2 + 2, C);
  End;

Begin
  { colonnes }
  B2(12, 3, 16, 14, cNoir); B2(13, 4, 15, 13, cBleuC);
  B2(18, 3, 22, 21, cNoir); B2(19, 4, 21, 20, cJaune);
  B2(24, 3, 28, 26, cNoir); B2(25, 4, 27, 25, cRouge);
  B2(10, 2, 30, 2, cNoir);
  { thermometre }
  B2(4, 10, 8, 29, cNoir);
  B2(5, 11, 7, 28, cBlanc);
  B2(5, 11, 7, 20, cRouge);
  B2(2, 2, 10, 10, cNoir);
  B2(3, 3, 9, 9, cRouge);
  B2(4, 7, 5, 8, cRougeC);
  B2(8, 14, 9, 14, cNoir); B2(8, 18, 9, 18, cNoir); B2(8, 22, 9, 22, cNoir); B2(8, 26, 9, 26, cNoir);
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
    Else If (Length(TdL[K]) > 0) And (TdL[K][1] = '!') Then TextB(X, Y, Copy(TdL[K], 2, 80), cNoir)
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
        BlitAt(Hps, TdW, TdH, 0, 0, Rc[3]);
        Dummy := WinEndPaint(Hps);
      End;
    WM_COMMAND :
      If (Lo16(Mp1) = ID_POK) Or (Lo16(Mp1) = ID_PCANCEL) Then PmDone(1)
      Else If Lo16(Mp1) = 3 Then PmDone(3);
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
  If TdN > 25 Then Exit;
  TdL[TdN] := S;
  Inc(TdN);
End;

{ boite de texte ; Extra : libelle d'un second bouton (resultat 3) }
Function TdShow2(Title, Extra : String) : LongInt;
Var K, L, Fr, Cl, Bt, W, H, R : LongInt;
Begin
  TdShow2 := 0;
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
  R := 0;
  DlgEnter;
  Fr := PmOpenBox('TEMPTEXT', Title, W, H, Cl);
  If Fr <> 0 Then
  Begin
    If Extra <> '' Then
    Begin
      Bt := MkButton(Cl, 'OK', W Div 2 - 120, 10, 96, ID_POK, True);
      Dummy := MkButton(Cl, Extra, W Div 2 - 12, 10, 132, 3, False);
    End
    Else Bt := MkButton(Cl, 'OK', (W - 96) Div 2, 10, 96, ID_POK, True);
    R := PmModal(Fr, Bt);
  End;
  DlgLeave;
  TdShow2 := R;
End;

Procedure TdShow(Title : String);
Begin
  Dummy := TdShow2(Title, '');
End;

{ --------------------------------------------------------------------- }
{ Sortie : fichier, presse-papiers ou console                           }
{ --------------------------------------------------------------------- }

Const
  Cp850Uni : Array[128..175] Of Word = (
    $00C7, $00FC, $00E9, $00E2, $00E4, $00E0, $00E5, $00E7, $00EA, $00EB, $00E8, $00EF,
    $00EE, $00EC, $00C4, $00C5, $00C9, $00E6, $00C6, $00F4, $00F6, $00F2, $00FB, $00F9,
    $00FF, $00D6, $00DC, $00F8, $00A3, $00D8, $00D7, $0192, $00E1, $00ED, $00F3, $00FA,
    $00F1, $00D1, $00AA, $00BA, $00BF, $00AE, $00AC, $00BD, $00BC, $00A1, $00AB, $00BB);

Var
  TdLine : String;             { ligne en cours (sortie vers la boite de texte) }

Procedure OutS(S : String);
Var K : LongInt;
Begin
  If ExpMode = 3 Then TdLine := Copy(TdLine + S, 1, 76)
  Else If ExpMode = 1 Then
  Begin
    Write(ExpF, S);
    If IOResult <> 0 Then ExpOk := False;
  End
  Else If ExpMode = 2 Then Write(S)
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
  Else If ExpMode = 2 Then WriteLn
  Else If ExpMode = 3 Then
  Begin
    TdAdd(TdLine);
    TdLine := '';
  End
  Else OutS(#13#10);
End;

Procedure OutLn(S : String);
Begin
  OutS(S);
  OutNL;
End;

{ texte HTML ou XML : caracteres speciaux et accents en entites numeriques }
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
    Else If Ord(C) = 248 Then R := R + '&#176;'
    Else If Ord(C) = 253 Then R := R + '&#178;'
    Else If Ord(C) > 175 Then R := R + '?'
    Else R := R + C;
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

Function SqlEsc(S : String) : String;
Var K : LongInt; R : String;
Begin
  R := '''';
  S := Plain(S);
  For K := 1 To Length(S) Do
  Begin
    If S[K] = '''' Then R := R + '''''' Else R := R + S[K];
  End;
  SqlEsc := R + '''';
End;

{ dixiemes avec un point (SQL, XML : comme le :1:1 de l'original) }
Function DotS(T : LongInt) : String;
Begin
  DotS := DecS(T, '.');
End;

{ degres Fahrenheit avec un point (rapport texte de l'original) }
Function DotF(T : LongInt) : String;
Begin
  DotF := DecS(DivR(T * 9, 5) + 320, '.');
End;

{ --- rapport texte de l'original (TEMP pays) --- }

Procedure WriteOrigText(I : LongInt);
Const Ttl : Array[0..2] Of String[8] = ('moyenne', 'minimum', 'maximum');
Var K, M : LongInt;
Begin
  For K := 0 To 2 Do
  Begin
    OutLn('Temperature ' + Ttl[K] + ' du ' + PNom[I]);
    OutNL;
    OutLn('Mois         Temperature');
    OutLn('-----------  ------------------------------------');
    For M := 0 To 11 Do
      OutLn(PadR(MoisS[M], 10) + ': ' + DotS(TSer(I, K, M)) + ' celcius, ' + DotF(TSer(I, K, M)) + ' fahrenheit');
    OutNL;
  End;
  OutLn('NB: Temperature moyenne base a partir de la capitale');
End;

{ --- SQL et XML de l'original --- }

Const
  SerSql : Array[0..2] Of String[3] = ('Avg', 'Min', 'Max');

Procedure WriteOrigSql(I : LongInt; ByCap, WithName : Boolean);
Var K, M : LongInt; S : String;
Begin
  If ByCap Then S := 'INSERT INTO TemperatureCity (' Else S := 'INSERT INTO TemperatureCountry (';
  If WithName Then S := S + 'Pays,Capitale,';
  OutS(S);
  For K := 0 To 2 Do
    For M := 0 To 11 Do
    Begin
      S := SerSql[K] + MoisS[M];
      If (K < 2) Or (M < 11) Then S := S + ',';
      OutS(S);
    End;
  OutS(') VALUES (');
  If WithName Then OutS(SqlEsc(PNom[I]) + ',' + SqlEsc(PCap[I]) + ',');
  For K := 0 To 2 Do
    For M := 0 To 11 Do
    Begin
      S := DotS(TSer(I, K, M));
      If (K < 2) Or (M < 11) Then S := S + ',';
      OutS(S);
    End;
  OutLn(');');
End;

{ (l'original oubliait la barre oblique des balises de novembre) }
Procedure WriteOrigXml(I : LongInt; Ind : String);
Var K, M : LongInt; T : String;
Begin
  OutLn(Ind + '<Temperature>');
  For K := 0 To 2 Do
    For M := 0 To 11 Do
    Begin
      T := SerSql[K] + MoisE[M];
      OutLn(Ind + '<' + T + '>' + DotS(TSer(I, K, M)) + '</' + T + '>');
    End;
  OutLn(Ind + '</Temperature>');
End;

{ --- exportation d'un pays --- }

Procedure WriteCountry(I, Fmt : LongInt);
Var M, K : LongInt; S : String;
Begin
  Case Fmt Of
    FMT_CSV :
      Begin
        OutLn('Pays;Capitale;Mois;Moyenne (C);Minimum (C);Maximum (C);Ecart (C)');
        For M := 0 To 11 Do
          OutLn(CsvEsc(PNom[I]) + ';' + CsvEsc(PCap[I]) + ';' + CsvEsc(MoisN[M]) + ';' +
                Dec1(TAvg(I, M)) + ';' + Dec1(TMin(I, M)) + ';' + Dec1(TMax(I, M)) + ';' + Dec1(TMax(I, M) - TMin(I, M)));
        OutLn(CsvEsc(PNom[I]) + ';' + CsvEsc(PCap[I]) + ';"Ann'#130'e";' + Dec1(AnnMean(I)) + ';' +
              Dec1(TMin(I, AbsMinM(I))) + ';' + Dec1(TMax(I, AbsMaxM(I))) + ';' + Dec1(Ampl(I)));
      End;
    FMT_SQL :
      Begin
        OutLn('-- Temperatures de ' + Plain(PNom[I]) + ' (' + Plain(PCap[I]) + '), degres Celsius');
        WriteOrigSql(I, False, False);
      End;
    FMT_XML :
      Begin
        OutLn('<?xml version="1.0" encoding="ISO-8859-1"?>');
        OutLn('<Pays nom="' + HtmlEsc(PNom[I]) + '" capitale="' + HtmlEsc(PCap[I]) + '" unite="C">');
        WriteOrigXml(I, '  ');
        OutLn('</Pays>');
      End;
    FMT_HTM :
      Begin
        OutLn('<!DOCTYPE html>');
        OutLn('<html><head><meta charset="ISO-8859-1"><title>' + HtmlEsc('Temp'#130'ratures - ' + PNom[I]) + '</title></head><body>');
        OutLn('<h1>' + HtmlEsc(PNom[I]) + '</h1>');
        OutLn('<p>' + HtmlEsc('Capitale : ' + PCap[I] + ' ; latitude ' + LatS(I) + ', longitude ' + LonS(I) +
              ' ; superficie ' + Thou(PSup[I]) + ' km'#253) + '</p>');
        OutLn('<table border="1" cellpadding="3"><tr><th>Mois</th><th>Minimum</th><th>Moyenne</th><th>Maximum</th></tr>');
        For M := 0 To 11 Do
          OutLn('<tr><td>' + HtmlEsc(MoisN[M]) + '</td><td>' + Dec1(TMin(I, M)) + '</td><td>' + Dec1(TAvg(I, M)) +
                '</td><td>' + Dec1(TMax(I, M)) + '</td></tr>');
        OutLn('<tr><th>' + HtmlEsc('Ann'#130'e') + '</th><th>' + Dec1(TMin(I, AbsMinM(I))) + '</th><th>' + Dec1(AnnMean(I)) +
              '</th><th>' + Dec1(TMax(I, AbsMaxM(I))) + '</th></tr></table>');
        OutLn('<p>' + HtmlEsc('Degr'#130's Celsius. La moyenne est celle de la capitale (donn'#130'es de TEMP.PAS, METEOPOLIS).') + '</p>');
        OutLn('</body></html>');
      End;
  Else
    Begin
      OutLn(PNom[I] + ' - capitale : ' + PCap[I]);
      OutLn('Latitude ' + LatS(I) + ', longitude ' + LonS(I) + ', superficie ' + Thou(PSup[I]) + ' km'#253);
      OutLn('Moyenne annuelle : ' + FT(AnnMean(I)) + ', amplitude : ' + FD(Ampl(I)) + ', r'#130'gime : ' + Regime(I));
      OutNL;
      OutLn(PadR('Mois', 12) + PadL('Minimum', 10) + PadL('Moyenne', 10) + PadL('Maximum', 10) + PadL(#144'cart', 10));
      OutLn('----------------------------------------------------');
      For M := 0 To 11 Do
        OutLn(PadR(MoisN[M], 12) + PadL(Dec1(Cv(TMin(I, M))), 10) + PadL(Dec1(Cv(TAvg(I, M))), 10) +
              PadL(Dec1(Cv(TMax(I, M))), 10) + PadL(Dec1(CvD(TMax(I, M) - TMin(I, M))), 10));
      OutLn(PadR('Ann'#130'e', 12) + PadL(Dec1(Cv(TMin(I, AbsMinM(I)))), 10) + PadL(Dec1(Cv(AnnMean(I))), 10) +
            PadL(Dec1(Cv(TMax(I, AbsMaxM(I)))), 10));
      OutLn('(' + US + ')');
    End;
  End;
End;

{ --- exportation de tous les pays --- }

Procedure WriteAll(Fmt : LongInt);
Var I, M, K : LongInt; S : String;
Begin
  Case Fmt Of
    FMT_CSV :
      Begin
        S := 'Pays;Capitale;Latitude;Longitude;Superficie';
        For K := 0 To 2 Do
          For M := 0 To 11 Do S := S + ';' + SerSql[K] + MoisS[M];
        OutLn(S + ';MoyenneAnnuelle');
        For I := 0 To NPAYS - 1 Do
        Begin
          OutS(CsvEsc(PNom[I]) + ';' + CsvEsc(PCap[I]) + ';' + DecS(PLat[I] * 10 Div 6, ',') + ';' +
               DecS(PLon[I] * 10 Div 6, ',') + ';' + IStr(PSup[I]));
          { (latitude et longitude en degres, avec une decimale) }
          S := '';
          For K := 0 To 35 Do S := S + ';' + Dec1(PTmp[I, K]);
          OutLn(S + ';' + Dec1(AnnMean(I)));
        End;
      End;
    FMT_SQL :
      Begin
        OutLn('-- Temperatures mensuelles de ' + IStr(NPAYS) + ' pays (degres Celsius)');
        OutS('CREATE TABLE TemperatureCountry (Pays VARCHAR(40), Capitale VARCHAR(30)');
        For K := 0 To 2 Do
          For M := 0 To 11 Do OutS(', ' + SerSql[K] + MoisS[M] + ' DECIMAL(4,1)');
        OutLn(');');
        For I := 0 To NPAYS - 1 Do WriteOrigSql(I, False, True);
      End;
    FMT_XML :
      Begin
        OutLn('<?xml version="1.0" encoding="ISO-8859-1"?>');
        OutLn('<Temperatures unite="C">');
        For I := 0 To NPAYS - 1 Do
        Begin
          OutLn('  <Pays nom="' + HtmlEsc(PNom[I]) + '" capitale="' + HtmlEsc(PCap[I]) + '">');
          WriteOrigXml(I, '    ');
          OutLn('  </Pays>');
        End;
        OutLn('</Temperatures>');
      End;
    FMT_HTM :
      Begin
        OutLn('<!DOCTYPE html>');
        OutLn('<html><head><meta charset="ISO-8859-1"><title>' + HtmlEsc('Temp'#130'ratures moyennes') + '</title></head><body>');
        OutLn('<h1>' + HtmlEsc('Temp'#130'ratures moyennes mensuelles (' + #248 + 'C)') + '</h1>');
        S := '<table border="1" cellpadding="2"><tr><th>Pays</th><th>Capitale</th>';
        For M := 0 To 11 Do S := S + '<th>' + HtmlEsc(MoisC[M]) + '</th>';
        OutLn(S + '<th>' + HtmlEsc('Ann'#130'e') + '</th></tr>');
        For I := 0 To NPAYS - 1 Do
        Begin
          OutS('<tr><td>' + HtmlEsc(PNom[I]) + '</td><td>' + HtmlEsc(PCap[I]) + '</td>');
          S := '';
          For M := 0 To 11 Do S := S + '<td>' + Dec1(TAvg(I, M)) + '</td>';
          OutLn(S + '<th>' + Dec1(AnnMean(I)) + '</th></tr>');
        End;
        OutLn('</table></body></html>');
      End;
  Else
    Begin
      OutLn('Temp'#130'ratures de ' + IStr(NPAYS) + ' pays (' + US + ')');
      OutNL;
      OutLn(PadR('Pays', 32) + PadR('Capitale', 20) + PadL('Moyenne', 9) + PadL('Chaud', 8) + PadL('Froid', 8) + PadL('Ampl.', 8));
      For I := 0 To NPAYS - 1 Do
        OutLn(PadR(PNom[I], 32) + PadR(PCap[I], 20) + PadL(Dec1(Cv(AnnMean(I))), 9) +
              PadL(Dec1(Cv(TAvg(I, HotMonth(I)))), 8) + PadL(Dec1(Cv(TAvg(I, ColdMonth(I)))), 8) + PadL(Dec1(CvD(Ampl(I))), 8));
    End;
  End;
End;

{ --- classement --- }

{ valeur du rang K (dixiemes, unite choisie) }
Function RankTen(K : LongInt) : LongInt;
Begin
  If RankCrit = RK_AMPL Then RankTen := CvD(RankVal[K]) Else RankTen := Cv(RankVal[K]);
End;

Function RankStr(K : LongInt) : String;
Begin
  RankStr := Dec1(RankTen(K));
End;

Procedure WriteRank(Fmt : LongInt);
Var K : LongInt;
Begin
  If Not RankOk Then BuildRank;
  Case Fmt Of
    FMT_CSV :
      Begin
        OutLn('Rang;Pays;Capitale;' + CsvEsc(RankN[RankCrit] + ' (' + Plain(US) + ')'));
        For K := 0 To NPAYS - 1 Do
          OutLn(IStr(K + 1) + ';' + CsvEsc(PNom[RankIdx[K]]) + ';' + CsvEsc(PCap[RankIdx[K]]) + ';' + RankStr(K));
      End;
    FMT_SQL :
      Begin
        OutLn('-- ' + Plain(RankTitle));
        For K := 0 To NPAYS - 1 Do
          OutLn('INSERT INTO TemperatureRank (Rang,Pays,Valeur) VALUES (' + IStr(K + 1) + ',' +
                SqlEsc(PNom[RankIdx[K]]) + ',' + DecS(RankTen(K), '.') + ');');
      End;
    FMT_XML :
      Begin
        OutLn('<?xml version="1.0" encoding="ISO-8859-1"?>');
        OutLn('<Classement critere="' + HtmlEsc(RankN[RankCrit]) + '" unite="' + HtmlEsc(US) + '">');
        For K := 0 To NPAYS - 1 Do
          OutLn('  <Pays rang="' + IStr(K + 1) + '" nom="' + HtmlEsc(PNom[RankIdx[K]]) + '">' +
                DecS(RankTen(K), '.') + '</Pays>');
        OutLn('</Classement>');
      End;
    FMT_HTM :
      Begin
        OutLn('<!DOCTYPE html>');
        OutLn('<html><head><meta charset="ISO-8859-1"><title>' + HtmlEsc(RankTitle) + '</title></head><body>');
        OutLn('<h1>' + HtmlEsc(RankTitle + ' (' + US + ')') + '</h1>');
        OutLn('<table border="1" cellpadding="2"><tr><th>Rang</th><th>Pays</th><th>Capitale</th><th>Valeur</th></tr>');
        For K := 0 To NPAYS - 1 Do
          OutLn('<tr><td>' + IStr(K + 1) + '</td><td>' + HtmlEsc(PNom[RankIdx[K]]) + '</td><td>' +
                HtmlEsc(PCap[RankIdx[K]]) + '</td><td>' + RankStr(K) + '</td></tr>');
        OutLn('</table></body></html>');
      End;
  Else
    Begin
      OutLn(RankTitle + ' (' + US + ')');
      OutNL;
      For K := 0 To NPAYS - 1 Do
        OutLn(PadL(IStr(K + 1), 4) + '  ' + PadR(PNom[RankIdx[K]], 34) + PadL(RankStr(K), 8));
    End;
  End;
End;

{ --- comparaison (texte) --- }

Procedure WriteCmp(Fmt : LongInt);
Var K, M : LongInt; S : String;
Begin
  If Fmt = FMT_CSV Then
  Begin
    S := 'Mois';
    For K := 0 To CmpN - 1 Do S := S + ';' + CsvEsc(PNom[CmpIdx[K]]);
    OutLn(S);
    For M := 0 To 11 Do
    Begin
      S := CsvEsc(MoisN[M]);
      For K := 0 To CmpN - 1 Do S := S + ';' + Dec1(Cv(TSer(CmpIdx[K], CmpKind, M)));
      OutLn(S);
    End;
    Exit;
  End;
  OutLn(CmpTitle);
  OutNL;
  S := PadR('Mois', 11);
  For K := 0 To CmpN - 1 Do S := S + PadL(Copy(PNom[CmpIdx[K]], 1, 15), 16);
  OutLn(S);
  For M := 0 To 11 Do
  Begin
    S := PadR(MoisN[M], 11);
    For K := 0 To CmpN - 1 Do S := S + PadL(Dec1(Cv(TSer(CmpIdx[K], CmpKind, M))), 16);
    OutLn(S);
  End;
  S := PadR('Ann'#130'e', 11);
  For K := 0 To CmpN - 1 Do S := S + PadL(Dec1(Cv(SerMean(CmpIdx[K], CmpKind))), 16);
  OutLn(S);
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
  StatMsg := 'Copi'#130' dans le presse-papiers : ' + What + ' (' + IStr(ClipN) + ' caract'#138'res)';
  If ClipCut Then StatMsg := StatMsg + ', tronqu'#130;
End;

{ statistiques mondiales (texte) }
Procedure WriteWorld;
Var K, S, Hot, Cold, Amx, Amn, Mx, Mn, Nn, Ns, Sn, Ss, A, Hi, Lo : LongInt;
Begin
  S := 0; Hot := 0; Cold := 0; Amx := 0; Amn := 0; Mx := 0; Mn := 0;
  Nn := 0; Ns := 0; Sn := 0; Ss := 0; Hi := 0; Lo := 0;
  For K := 0 To NPAYS - 1 Do
  Begin
    A := AnnMean(K);
    S := S + A;
    If A > AnnMean(Hot) Then Hot := K;
    If A < AnnMean(Cold) Then Cold := K;
    If Ampl(K) > Ampl(Amx) Then Amx := K;
    If Ampl(K) < Ampl(Amn) Then Amn := K;
    If TMax(K, AbsMaxM(K)) > TMax(Mx, AbsMaxM(Mx)) Then Mx := K;
    If TMin(K, AbsMinM(K)) < TMin(Mn, AbsMinM(Mn)) Then Mn := K;
    If PLat[K] >= 0 Then
    Begin
      Inc(Nn); Sn := Sn + A;
    End
    Else
    Begin
      Inc(Ns); Ss := Ss + A;
    End;
    If A >= 250 Then Inc(Hi);
    If A < 0 Then Inc(Lo);
  End;
  OutLn('Statistiques des ' + IStr(NPAYS) + ' pays et territoires (' + US + ')');
  OutNL;
  OutLn('Moyenne des moyennes annuelles : ' + FT(DivR(S, NPAYS)));
  If Nn > 0 Then OutLn('  h'#130'misph'#138're nord (' + IStr(Nn) + ' pays) : ' + FT(DivR(Sn, Nn)));
  If Ns > 0 Then OutLn('  h'#130'misph'#138're sud (' + IStr(Ns) + ' pays) : ' + FT(DivR(Ss, Ns)));
  OutLn('Plus chaud (moyenne annuelle) : ' + PNom[Hot] + ', ' + FT(AnnMean(Hot)));
  OutLn('Plus froid (moyenne annuelle) : ' + PNom[Cold] + ', ' + FT(AnnMean(Cold)));
  OutLn('Plus grande amplitude : ' + PNom[Amx] + ', ' + FD(Ampl(Amx)));
  OutLn('Plus petite amplitude : ' + PNom[Amn] + ', ' + FD(Ampl(Amn)));
  OutLn('Maximum le plus haut : ' + PNom[Mx] + ' en ' + MoisN[AbsMaxM(Mx)] + ', ' + FT(TMax(Mx, AbsMaxM(Mx))));
  OutLn('Minimum le plus bas : ' + PNom[Mn] + ' en ' + MoisN[AbsMinM(Mn)] + ', ' + FT(TMin(Mn, AbsMinM(Mn))));
  OutLn('Moyenne annuelle de 25 ' + #248 + 'C et plus : ' + IStr(Hi) + ' pays');
  OutLn('Moyenne annuelle sous 0 ' + #248 + 'C : ' + IStr(Lo) + ' pays');
End;

{ vue courante en texte (Fmt : FMT_TXT ou FMT_CSV) }
Procedure WriteView(Fmt : LongInt);
Begin
  Case View Of
    V_CMP : WriteCmp(Fmt);
    V_RANK : WriteRank(Fmt);
    V_WORLD : WriteWorld;
  Else WriteCountry(Cur, Fmt);
  End;
End;

Procedure CopyView;
Begin
  ClipBegin;
  WriteView(FMT_TXT);
  ClipEnd('vue');
End;

Procedure CopyCsv;
Begin
  ClipBegin;
  WriteView(FMT_CSV);
  ClipEnd('tableau CSV');
End;

{ --------------------------------------------------------------------- }
{ Boite Enregistrer sous (repertoires, fichiers, type)                  }
{ --------------------------------------------------------------------- }

Const
  SD_MAXENT = 200;
  ID_SEF = 31; ID_SPATH = 32; ID_SDIRS = 33; ID_SFILES = 34; ID_STYPE = 35;
  NFMT = 5;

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
    FMT_SQL : FmtExt := 'SQL';
    FMT_XML : FmtExt := 'XML';
    FMT_HTM : FmtExt := 'HTM';
  Else FmtExt := 'TXT';
  End;
End;

Function FmtName(F : LongInt) : String;
Begin
  Case F Of
    FMT_CSV : FmtName := 'CSV, s'#130'parateur ; (*.CSV)';
    FMT_SQL : FmtName := 'SQL, INSERT INTO (*.SQL)';
    FMT_XML : FmtName := 'XML (*.XML)';
    FMT_HTM : FmtName := 'HTML (*.HTM)';
  Else FmtName := 'Texte (*.TXT)';
  End;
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
          If (I >= 0) And (I < NFMT) And (I + 1 <> SdFmt) Then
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
  Fr := PmOpenBox('TEMPSAVE', Title, W, H, SdCl);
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
  For K := 1 To NFMT Do Dummy := WinSendMsg(SdCb, LM_INSERTITEM, $FFFF, OsZ(FmtName(K)));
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

{ nom propose (8.3) : pays sans accents ni espaces }
Function DefName(What : LongInt) : String;
Var S, R : String; K : LongInt;
Begin
  Case What Of
    1 : R := 'TEMPPAYS';
    2 : R := 'CLASSEMT';
  Else
    Begin
      S := Plain(PNom[Cur]); R := '';
      For K := 1 To Length(S) Do
        If (Length(R) < 8) And (UpCase(S[K]) In ['A'..'Z', '0'..'9']) Then R := R + UpCase(S[K]);
      If R = '' Then R := 'PAYS';
    End;
  End;
  DefName := R;
End;

{ ecriture dans le fichier FN (What : 0 pays, 1 tous, 2 classement) }
Function ExportFile(FN : String; Fmt, What : LongInt) : Boolean;
Begin
  ExportFile := False;
  Assign(ExpF, FN);
  Rewrite(ExpF);
  If IOResult <> 0 Then Exit;
  ExpMode := 1; ExpOk := True;
  Case What Of
    1 : WriteAll(Fmt);
    2 : WriteRank(Fmt);
  Else WriteCountry(Cur, Fmt);
  End;
  Close(ExpF);
  If IOResult <> 0 Then ExpOk := False;
  ExpMode := 0;
  ExportFile := ExpOk;
End;

Var
  LastFmt : LongInt;

Procedure DoExport(What : LongInt);
Var FN, T : String; Fmt : LongInt;
Begin
  Fmt := LastFmt;
  FN := DefName(What) + '.' + FmtExt(Fmt);
  Case What Of
    1 : T := 'Exporter tous les pays';
    2 : T := 'Exporter le classement';
  Else T := 'Exporter : ' + PNom[Cur];
  End;
  If Not SaveDialog(T, FN, Fmt) Then Exit;
  LastFmt := Fmt;
  If ExportFile(FN, Fmt, What) Then StatMsg := 'Enregistr'#130' : ' + FN
  Else Dummy := PmBox(PROG_NAME, 'Impossible d'''#130'crire le fichier ' + FN + '.', MB_OK Or MB_ICONEXCLAMATION);
End;

{ --------------------------------------------------------------------- }
{ Outils : conversion de temperatures                                   }
{ --------------------------------------------------------------------- }

Const
  ID_CVAL = 41; ID_CSCALE = 42; ID_CCOPY = 43; ID_CTABLE = 44;
  CVW = 440; CVH = 330;
  CRX = 12; CRY = 76; CRW = 416; CRH = 196;

Var
  CvCl, CvEf, CvCb, CvSrc : LongInt;
  CvTxt : String[40];
  CvVal : Double;
  CvOk : Boolean;

Procedure ConvRead;
Var K : LongInt;
Begin
  CvTxt := CtlText(CvEf);
  K := WinSendMsg(CvCb, LM_QUERYSELECTION, -1, 0);
  If (K >= 0) And (K < NSC) Then CvSrc := K;
  CvOk := ParseReal(CvTxt, CvVal);
End;

{ resultats de la conversion dans Fb2 }
Procedure ConvRender;
Var K, Y : LongInt; C : Double;
Begin
  SurfSet(@Fb2, CRW, CRH);
  Fill(0, 0, CRW, CRH, cGris);
  Sunken(0, 0, CRW - 1, CRH - 1, cBlanc);
  If Not CvOk Then
  Begin
    Text(12, 10, 'Entrez une valeur num'#130'rique (ex. 37,5).', cRouge);
    Exit;
  End;
  C := ToC(CvVal, CvSrc);
  Y := 8;
  For K := 0 To NSC - 1 Do
  Begin
    If K = CvSrc Then
    Begin
      Fill(3, Y - 1, CRW - 3, Y + 17, cBleu);
      TextB(12, Y, ScN[K], cBlanc);
      TextR(150, Y, 160, RStr(FromC(C, K), 3, True, ','), cBlanc);
      Text(320, Y, ScU[K], cBlanc);
    End
    Else
    Begin
      Text(12, Y, ScN[K], cNoir);
      TextR(150, Y, 160, RStr(FromC(C, K), 3, True, ','), cNoir);
      Text(320, Y, ScU[K], cGrisF);
    End;
    Y := Y + 19;
  End;
  Y := Y + 6;
  If C < -273.15 Then Text(12, Y, 'Attention : sous le z'#130'ro absolu (-273,15 '#248'C).', cRouge)
  Else If C <= -273.149 Then Text(12, Y, 'Z'#130'ro absolu.', cBleu)
  Else
  Begin
    { repere : place de la valeur parmi les temperatures du monde }
    If Abs(C - 100.0) < 0.0005 Then Text(12, Y, 'Point d'''#130'bullition de l''eau (au niveau de la mer).', cRouge)
    Else If C > 100.0 Then Text(12, Y, 'Au-dessus de l''eau bouillante (100 '#248'C).', cRouge)
    Else If Abs(C - 37.0) < 0.0005 Then Text(12, Y, 'Temp'#130'rature normale du corps humain.', cRouge)
    Else If C > 37.0 Then Text(12, Y, 'Au-dessus de la temp'#130'rature du corps (37 '#248'C).', cRouge)
    Else If C > 0.0005 Then Text(12, Y, 'Entre le gel et la temp'#130'rature du corps.', cVert)
    Else If C > -0.0005 Then Text(12, Y, 'Point de cong'#130'lation de l''eau.', cBleu)
    Else If Abs(C + 40.0) < 0.0005 Then Text(12, Y, #248'C et '#248'F se rejoignent : -40 '#248' dans les deux.', cBleu)
    Else Text(12, Y, 'Au-dessous du point de cong'#130'lation de l''eau.', cBleu);
  End;
End;

Procedure ConvInval;
Var Rc : Array[0..3] Of LongInt;
Begin
  Rc[0] := CRX; Rc[2] := CRX + CRW;
  Rc[3] := CVH - CRY; Rc[1] := Rc[3] - CRH;
  Dummy := WinInvalidateRect(CvCl, LongInt(@Rc), 0);
End;

Procedure ConvCopy;
Var K : LongInt; C : Double;
Begin
  If Not CvOk Then Exit;
  ClipBegin;
  C := ToC(CvVal, CvSrc);
  OutLn('Conversion de ' + RStr(CvVal, 3, True, ',') + ' ' + ScU[CvSrc] + ' (' + ScN[CvSrc] + ')');
  For K := 0 To NSC - 1 Do
    OutLn(PadR(ScN[K], 12) + PadL(RStr(FromC(C, K), 3, True, ','), 14) + ' ' + ScU[K]);
  ClipEnd('conversion');
End;

Function CvProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Hps, K : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  CvProc := 0;
  Case Msg Of
    WM_PAINT :
      Begin
        Hps := WinBeginPaint(H, 0, 0);
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_PALEGRAY);
        PmText(Hps, Rc[3], 14, 14, 'Valeur :', CLR_PMBLACK, CLR_PALEGRAY);
        PmText(Hps, Rc[3], 14, 46, #144'chelle :', CLR_PMBLACK, CLR_PALEGRAY);
        ConvRender;
        BlitAt(Hps, CRW, CRH, CRX, CRY, Rc[3]);
        Dummy := WinEndPaint(Hps);
      End;
    WM_CONTROL :
      If (Lo16(Mp1) = ID_CVAL) Or (Lo16(Mp1) = ID_CSCALE) Then
      Begin
        ConvRead;
        ConvInval;
      End;
    WM_COMMAND :
      Begin
        K := Lo16(Mp1);
        If K = ID_CCOPY Then
        Begin
          ConvRead;
          ConvCopy;
        End
        Else If K = ID_CTABLE Then PmDone(3)
        Else If (K = ID_POK) Or (K = ID_PCANCEL) Then PmDone(1);
      End;
    WM_CHAR :
      Begin
        K := VKey(Mp1, Mp2);
        If (K = VK_ENTER) Or (K = VK_NEWLINE) Then
        Begin
          ConvRead;
          ConvInval;
          CvProc := 1;
        End
        Else CvProc := PmDlgKey(H, Msg, Mp1, Mp2);
      End;
    WM_CLOSE : PmDone(1);
  Else
    CvProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

Procedure ConvTable;
Forward;

Procedure ConvDialog;
Var Fr, K, R : LongInt;
Begin
  If OsClient = 0 Then Exit;
  DlgEnter;
  Fr := PmOpenBox('TEMPCONV', 'Conversion de temp'#130'ratures', CVW, CVH, CvCl);
  If Fr = 0 Then
  Begin
    DlgLeave;
    Exit;
  End;
  CvEf := WinCreateWindow(CvCl, WC_ENTRYFIELD, OsZ(CvTxt), WS_VISIBLE Or WS_TABSTOP Or ES_AUTOSCROLL Or ES_MARGIN,
                          110, CVH - 36, 150, 20, CvCl, HWND_TOP, ID_CVAL, 0, 0);
  Dummy := WinSendMsg(CvEf, EM_SETTEXTLIMIT, 14, 0);
  Dummy := WinSendMsg(CvEf, EM_SETSEL, Length(CvTxt) Shl 16, 0);
  CvCb := WinCreateWindow(CvCl, WC_COMBOBOX, 0, WS_VISIBLE Or WS_TABSTOP Or CBS_DROPDOWNLIST,
                          110, CVH - 68, 200, 22, CvCl, HWND_TOP, ID_CSCALE, 0, 0);
  For K := 0 To NSC - 1 Do Dummy := WinSendMsg(CvCb, LM_INSERTITEM, $FFFF, OsZ(ScN[K] + ' (' + ScU[K] + ')'));
  Dummy := WinSendMsg(CvCb, LM_SELECTITEM, CvSrc, 1);
  Dummy := MkButton(CvCl, 'Copier', 12, 12, 100, ID_CCOPY, False);
  Dummy := MkButton(CvCl, 'Table...', 120, 12, 100, ID_CTABLE, False);
  Dummy := MkButton(CvCl, 'Fermer', CVW - 112, 12, 100, ID_POK, True);
  CvOk := ParseReal(CvTxt, CvVal);
  R := PmModal(Fr, CvEf);
  DlgLeave;
  If R = 3 Then ConvTable;
End;

{ table de conversion de -40 a 100 degres Celsius }
Procedure ConvTable;
Var K, T : LongInt; S : String;
Begin
  TdClear;
  TdAdd('#Table de conversion des temp'#130'ratures');
  S := '';
  For K := 0 To NSC - 1 Do S := S + PadL(ScU[K], 8);
  TdAdd('!' + S);
  T := -40;
  While T <= 100 Do
  Begin
    S := '';
    For K := 0 To NSC - 1 Do
      If (K = 2) Or (K = 3) Then S := S + PadL(RStr(FromC(T, K), 2, False, ','), 8)
      Else S := S + PadL(RStr(FromC(T, K), 1, False, ','), 8);
    TdAdd(S);
    T := T + 10;
  End;
  S := '';
  For K := 0 To NSC - 1 Do S := S + PadL(RStr(FromC(-273.15, K), 2, False, ','), 8);
  TdAdd(S);
  TdAdd('~(derni'#138're ligne : z'#130'ro absolu ; -40 '#248'C = -40 '#248'F)');
  Dummy := TdShow2('Table de conversion', '');
End;

Procedure ShowFormulas;
Begin
  TdClear;
  TdAdd('#Formules de conversion (C : degr'#130's Celsius)');
  TdAdd('Fahrenheit   F  = C x 9/5 + 32          C = (F - 32) x 5/9');
  TdAdd('Kelvin       K  = C + 273,15            C = K - 273,15');
  TdAdd('Rankine      Ra = (C + 273,15) x 9/5    C = Ra x 5/9 - 273,15');
  TdAdd('R'#130'aumur      R'#130' = C x 4/5               C = R'#130' x 5/4');
  TdAdd('Newton       N  = C x 33/100            C = N x 100/33');
  TdAdd('Delisle      De = (100 - C) x 3/2       C = 100 - De x 2/3');
  TdAdd('Romer        Ro = C x 21/40 + 7,5       C = (Ro - 7,5) x 40/21');
  TdAdd('');
  TdAdd('~Points fixes : l''eau g'#138'le '#133' 0 '#248'C (273,15 K, 32 '#248'F) et bout '#133' 100 '#248'C');
  TdAdd('~(373,15 K, 212 '#248'F) ; le z'#130'ro absolu est 0 K = -273,15 '#248'C = -459,67 '#248'F.');
  TdAdd('~CONVERS.PAS (METEOPOLIS) prenait 273,16 et 491,69 : les valeurs');
  TdAdd('~exactes sont 273,15 et 491,67.');
  TdShow('Formules');
End;

{ ==================================================================== }
{ Fiches et boites d'information                                        }
{ ==================================================================== }

{ sortie dirigee vers la boite de texte (ExpMode 3) }
Procedure TdBegin;
Begin
  TdClear;
  ExpMode := 3; TdLine := '';
End;

Procedure TdEnd;
Begin
  If TdLine <> '' Then TdAdd(TdLine);
  ExpMode := 0;
End;

{ rang de la moyenne annuelle (1 : la plus chaude) }
Function MeanRank(I : LongInt) : LongInt;
Var K, N, A : LongInt;
Begin
  N := 1; A := AnnMean(I);
  For K := 0 To NPAYS - 1 Do If AnnMean(K) > A Then Inc(N);
  MeanRank := N;
End;

Procedure WriteSheet(I : LongInt);
Var M : LongInt; S : String;
Begin
  OutLn(PNom[I]);
  OutLn('Capitale : ' + PCap[I]);
  OutLn('Position : ' + LatS(I) + ', ' + LonS(I) + ' ; superficie : ' + Thou(PSup[I]) + ' km'#253);
  If PLat[I] < 0 Then S := 'sud' Else S := 'nord';
  OutLn('H'#130'misph'#138're : ' + S + '   R'#130'gime thermique : ' + Regime(I));
  OutNL;
  OutLn(PadR('Mois', 12) + PadL('Minimum', 9) + PadL('Moyenne', 9) + PadL('Maximum', 9) + PadL(#144'cart', 8));
  For M := 0 To 11 Do
    OutLn(PadR(MoisN[M], 12) + PadL(Dec1(Cv(TMin(I, M))), 9) + PadL(Dec1(Cv(TAvg(I, M))), 9) +
          PadL(Dec1(Cv(TMax(I, M))), 9) + PadL(Dec1(CvD(TMax(I, M) - TMin(I, M))), 8));
  OutLn('Moyenne annuelle : ' + FT(AnnMean(I)) + ' (rang ' + IStr(MeanRank(I)) + ' sur ' + IStr(NPAYS) + ')');
  OutLn('Mois le plus chaud : ' + MoisN[HotMonth(I)] + ' (' + FT(TAvg(I, HotMonth(I))) + ')');
  OutLn('Mois le plus froid : ' + MoisN[ColdMonth(I)] + ' (' + FT(TAvg(I, ColdMonth(I))) + ')');
  OutLn('Amplitude annuelle : ' + FD(Ampl(I)));
End;

Procedure ShowSheet;
Begin
  TdBegin;
  WriteSheet(Cur);
  TdEnd;
  TdL[0] := '#' + TdL[0];
  TdL[5] := '!' + TdL[5];
  TdAdd('~La moyenne est celle de la capitale (donn'#130'es de METEOPOLIS).');
  If TdShow2('Fiche du pays', 'Copier la fiche') = 3 Then
  Begin
    ClipBegin;
    WriteSheet(Cur);
    ClipEnd('fiche de ' + PNom[Cur]);
  End;
End;

Procedure ShowWorld;
Begin
  TdBegin;
  WriteWorld;
  TdEnd;
  TdL[0] := '#' + TdL[0];
  If TdShow2('Statistiques mondiales', 'Copier') = 3 Then
  Begin
    ClipBegin;
    WriteWorld;
    ClipEnd('statistiques mondiales');
  End;
End;

{ pays d'une tranche de l'histogramme }
Procedure ShowBin(B : LongInt);
Var K, N, T : LongInt; S : String;
Begin
  TdClear;
  T := HBIN0 + B * HBINW;
  If B = 0 Then S := 'moins de ' + FT(T + HBINW)
  Else If B = HNB - 1 Then S := FT(T) + ' et plus'
  Else S := 'de ' + FT(T) + ' '#133' ' + FT(T + HBINW);
  TdAdd('#Moyenne annuelle ' + S);
  N := 0;
  For K := 0 To NPAYS - 1 Do
    If HBin(AnnMean(K)) = B Then
    Begin
      Inc(N);
      If N <= 22 Then TdAdd(PadR(PNom[K], 36) + PadL(Dec1(Cv(AnnMean(K))), 7));
    End;
  If N > 22 Then TdAdd('~... et ' + IStr(N - 22) + ' autres (voir Classement)');
  TdAdd('~' + IStr(N) + ' pays');
  TdShow('R'#130'partition');
End;

Procedure ShowHelp;
Begin
  TdClear;
  TdAdd('#Statistiques de temp'#130'rature');
  TdAdd('Choisissez un pays dans la liste de gauche (clic, fl'#138'ches, Pg.Pr'#130'c.,');
  TdAdd('Pg.Suiv.) ; tapez des lettres pour filtrer la liste par le nom du pays');
  TdAdd('ou de la capitale (Ret.Arr. efface une lettre, '#144'chap la recherche).');
  TdAdd('');
  TdAdd('!Vues (barre d''outils, menu Affichage, F2 '#133' F7)');
  TdAdd('Moyennes : colonnes des moyennes mensuelles, color'#130'es selon la');
  TdAdd('  temp'#130'rature, avec la moyenne annuelle en pointill'#130' rouge.');
  TdAdd('Min-Max : minimums, moyennes et maximums de chaque mois.');
  TdAdd('Tableau : valeurs mensuelles, '#130'carts, saisons.');
  TdAdd('Comparer : jusqu'''#133' quatre pays (Analyse -> Comparer des pays).');
  TdAdd('Classement : les 249 pays selon un crit'#138're (menu Analyse).');
  TdAdd('Monde : carte des pays et r'#130'partition des moyennes annuelles.');
  TdAdd('');
  TdAdd('Le survol d''une colonne affiche ses valeurs dans la barre d'''#130'tat.');
  TdAdd('Entr'#130'e ou double-clic : fiche du pays. Bouton 2 : menu contextuel.');
  TdAdd('Unit'#130's : '#248'C, '#248'F ou K (barre d''outils, menu Affichage).');
  TdAdd('Outils -> Conversion : Celsius, Fahrenheit, Kelvin, Rankine, R'#130'aumur,');
  TdAdd('  Newton, Delisle et R'#148'mer.');
  TdShow('Aide');
End;

Procedure ShowKeys;
Begin
  TdClear;
  TdAdd('#Touches');
  TdAdd('Haut, Bas            pays pr'#130'c'#130'dent, suivant');
  TdAdd('Pg.Pr'#130'c., Pg.Suiv.    page de la liste');
  TdAdd('D'#130'but, Fin           premier, dernier pays');
  TdAdd('Lettres              rechercher (filtre de la liste)');
  TdAdd('Ret.Arr., '#144'chap      effacer une lettre, la recherche');
  TdAdd('Gauche, Droite       vue pr'#130'c'#130'dente, suivante');
  TdAdd('F2 '#133' F7              Moyennes, Min-Max, Tableau, Comparer,');
  TdAdd('                     Classement, Monde');
  TdAdd('Entr'#130'e               fiche du pays');
  TdAdd('Ctrl+C               copier la vue');
  TdAdd('Ctrl+F               rechercher un pays');
  TdAdd('Ctrl+T               conversion de temp'#130'ratures');
  TdAdd('F1                   aide');
  TdShow('Touches');
End;

Procedure ShowCmdLine;
Begin
  TdClear;
  TdAdd('#Ligne de commande');
  TdAdd('TEMP                      ouvre la fen'#136'tre');
  TdAdd('TEMP pays|capitale        ouvre la fen'#136'tre sur ce pays');
  TdAdd('TEMP pays /SQL            INSERT INTO TemperatureCountry (...)');
  TdAdd('TEMP capitale /SQL        INSERT INTO TemperatureCity (...)');
  TdAdd('TEMP pays /XML            <Temperature>...</Temperature>');
  TdAdd('TEMP pays /TEXTE          tableaux en Celsius et Fahrenheit');
  TdAdd('TEMP /LISTE               liste des pays et des capitales');
  TdAdd('TEMP /CONV:valeur,unit'#130'   conversions (C F K R RE N DE RO)');
  TdAdd('TEMP /CONV source TO destination mesure   (syntaxe de CONVERS)');
  TdAdd('TEMP ... /F ou /K         unit'#130' de la fen'#136'tre');
  TdAdd('TEMP ... /TABLEAU /MMX /COMPARER /CLASSEMENT /MONDE : vue');
  TdAdd('TEMP /TEST                essais automatiques (COM1)');
  TdAdd('TEMP /?                   aide');
  TdAdd('');
  TdAdd('~Les sorties /SQL, /XML et /TEXTE sont celles de TEMP.PAS');
  TdAdd('~(METEOPOLIS) ; un nom de plusieurs mots s'''#130'crit entre guillemets');
  TdAdd('~ou avec des soulign'#130's (TEMP Costa_Rica).');
  TdShow('Ligne de commande');
End;

Procedure ShowSources;
Begin
  TdClear;
  TdAdd('#Sources des donn'#130'es');
  TdAdd('Les temp'#130'ratures viennent de TEMP.PAS du d'#130'p'#147't METEOPOLIS');
  TdAdd('de Sylvain Maltais (www.gladir.com/meteopolis) : 249 pays et');
  TdAdd('territoires, 12 moyennes, 12 minimums et 12 maximums mensuels');
  TdAdd('en degr'#130's Celsius, avec la capitale, la position et la');
  TdAdd('superficie.');
  TdAdd('');
  TdAdd('La moyenne mensuelle est celle de la capitale ; les minimums');
  TdAdd('et maximums sont ceux du pays. Pour quelques mois, la moyenne');
  TdAdd('de la capitale sort donc de l''intervalle minimum - maximum.');
  TdAdd('La position est celle du centre du pays (carte du Monde).');
  TdAdd('');
  TdAdd('Les conversions reprennent CONVERS.PAS du m'#136'me d'#130'p'#147't, avec');
  TdAdd('les constantes exactes (273,15 et 491,67).');
  TdShow('Sources');
End;

Procedure ShowAbout;
Begin
  TdClear;
  TdIcon := True;
  TdAdd('#' + PROG_NAME + ' ' + PROG_VER);
  TdAdd('pour OS2-Zero');
  TdAdd('');
  TdAdd('D'#130'riv'#130' de TEMP.PAS et CONVERS.PAS du d'#130'p'#147't METEOPOLIS.');
  TdAdd('Temp'#130'ratures mensuelles de ' + IStr(NPAYS) + ' pays et territoires.');
  TdAdd('');
  TdAdd('~Sylvain Maltais - www.gladir.com/os2-0');
  TdShow(#133' propos de Statistiques de temp'#130'rature');
End;

{ ==================================================================== }
{ Actions                                                               }
{ ==================================================================== }

Procedure SetCur(K : LongInt);
Begin
  If (K < 0) Or (K >= NPAYS) Then Exit;
  Cur := K;
  If FPos < 0 Then
  Begin
    Filter := '';
    BuildFilter;
  End;
  FixTop(True);
  If View = V_RANK Then RankShow;
  HovM := -1; HovS := -1;
  StatMsg := PNom[Cur] + ' - ' + PCap[Cur];
  Redraw;
End;

Procedure MoveSel(D : LongInt);
Var P : LongInt;
Begin
  If View = V_RANK Then
  Begin
    P := RankOf(Cur) - 1 + D;
    If P < 0 Then P := 0;
    If P > NPAYS - 1 Then P := NPAYS - 1;
    SetCur(RankIdx[P]);
    Exit;
  End;
  If FN = 0 Then Exit;
  P := FPos;
  If P < 0 Then P := 0 Else P := P + D;
  If P < 0 Then P := 0;
  If P > FN - 1 Then P := FN - 1;
  SetCur(FIdx[P]);
End;

Procedure SetView(V : LongInt);
Begin
  If (V < 1) Or (V > 6) Then Exit;
  View := V;
  HovM := -1; HovS := -1;
  If V = V_RANK Then RankShow;
  If V = V_CMP Then
  Begin
    If CmpN = 0 Then
    Begin
      CmpN := 1; CmpIdx[0] := Cur;
    End;
  End;
  StatMsg := '';
  Redraw;
End;

{ recherche tapee dans la liste }
Procedure FilterChanged;
Begin
  BuildFilter;
  LTop := 0;
  If (FN > 0) And (FPos < 0) Then Cur := FIdx[0];
  FixTop(True);
  If View = V_RANK Then RankShow;
  If FN = 0 Then StatMsg := 'Aucun pays ne contient "' + Filter + '"'
  Else StatMsg := IStr(FN) + ' pays : ' + PNom[Cur];
  Redraw;
End;

Procedure CmpAdd(I : LongInt);
Var K : LongInt;
Begin
  For K := 0 To CmpN - 1 Do
    If CmpIdx[K] = I Then
    Begin
      StatMsg := PNom[I] + ' est d'#130'j'#133' dans la comparaison';
      Exit;
    End;
  If CmpN >= 4 Then
  Begin
    For K := 0 To 2 Do CmpIdx[K] := CmpIdx[K + 1];
    CmpN := 3;
  End;
  CmpIdx[CmpN] := I;
  Inc(CmpN);
  StatMsg := PNom[I] + ' ajout'#130' '#133' la comparaison (' + IStr(CmpN) + ' pays)';
End;

{ boite Comparer des pays : quatre zones de saisie (nom, capitale ou debut
  du nom, comme la recherche) ; quatre listes de 249 pays depasseraient le
  reservoir d'elements de liste partage de PMWIN }
Procedure CmpDialog;
Var K, J, N, V : LongInt; Dup, ByCap, Ok : Boolean; Nm : Array[1..4] Of String[40];
    Ix : Array[0..3] Of LongInt;
    S : String;
Begin
  For K := 1 To 4 Do
  Begin
    Nm[K] := '';
    If K <= CmpN Then Nm[K] := PNom[CmpIdx[K - 1]];
  End;
  If CmpN = 0 Then Nm[1] := PNom[Cur];
  Repeat
    FmReset(440);
    FmSect('Pays '#133' comparer');
    For K := 1 To 4 Do FmEdit('Pays ' + IStr(K) + ' :', Nm[K]);
    FmLabel('Nom, capitale ou d'#130'but du nom ; vide : aucun.');
    FmSect('Valeurs');
    FmCombo('S'#130'rie :', 'Moyennes|Minimums|Maximums', CmpKind);
    If Not FmRun('Comparer des pays', 'Comparer') Then Exit;
    For K := 1 To 4 Do Nm[K] := Copy(TrimS(FmVal[K]), 1, 40);
    If (FmSel[7] >= 0) And (FmSel[7] <= 2) Then CmpKind := FmSel[7];
    N := 0; Ok := True;
    For K := 1 To 4 Do
      If Ok And (Nm[K] <> '') Then
      Begin
        V := FindCountry(Nm[K], ByCap);
        If V < 0 Then
        Begin
          S := 'Pays introuvable ou ambigu : ' + Nm[K] + '.';
          Dummy := PmBox('Comparer des pays', S, MB_OK Or MB_ICONEXCLAMATION);
          Ok := False;
        End
        Else
        Begin
          Nm[K] := PNom[V];
          Dup := False;
          For J := 0 To N - 1 Do If Ix[J] = V Then Dup := True;
          If Not Dup Then
          Begin
            Ix[N] := V;
            Inc(N);
          End;
        End;
      End;
    If Ok And (N = 0) Then
    Begin
      Dummy := PmBox('Comparer des pays', 'Choisissez au moins un pays.', MB_OK Or MB_INFORMATION);
      Ok := False;
    End;
  Until Ok;
  For K := 0 To N - 1 Do CmpIdx[K] := Ix[K];
  CmpN := N;
  SetView(V_CMP);
End;

Var
  LastFind : String[40];

Procedure FindDialog;
Var K, R : LongInt; ByCap : Boolean; F : String;
Begin
  FmReset(420);
  FmLabel('Nom du pays ou de la capitale (accents facultatifs) :');
  FmEdit('Rechercher :', LastFind);
  If Not FmRun('Rechercher un pays', 'Rechercher') Then Exit;
  LastFind := TrimS(FmVal[1]);
  If LastFind = '' Then Exit;
  R := FindCountry(LastFind, ByCap);
  If R < 0 Then
  Begin
    F := Fold(LastFind);
    For K := NPAYS - 1 DownTo 0 Do
      If (Pos(F, Fold(PNom[K])) > 0) Or (Pos(F, Fold(PCap[K])) > 0) Then R := K;
  End;
  If R < 0 Then
  Begin
    Dummy := PmBox('Rechercher un pays', 'Aucun pays ni capitale ne correspond '#133' "' + LastFind + '".',
                   MB_OK Or MB_INFORMATION);
    Exit;
  End;
  Filter := '';
  BuildFilter;
  SetCur(R);
  If ByCap Then StatMsg := PCap[R] + ' est la capitale de ' + PNom[R];
End;

{ ==================================================================== }
{ Menus                                                                 }
{ ==================================================================== }

Const
  CM_EXPRANK = 103; CM_CLRFIND = 206; CM_CMPADD = 433;
  MN_FILE = 2001; MN_EDIT = 2002; MN_VIEW = 2003; MN_ANAL = 2004; MN_TOOLS = 2005; MN_HELP = 2006;
  MN_SEP = 2100;

Var
  MnSepId : LongInt;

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
Var H0, H1 : LongInt;
Begin
  MenuLen := 0; MnSepId := MN_SEP;
  H0 := MnOpen;
  MnItem(MIS_TEXT Or MIS_SUBMENU, 0, MN_FILE, '~Fichier');
  H1 := MnOpen;
  MnText(CM_EXPONE, '~Exporter le pays...');
  MnText(CM_EXPALL, 'Exporter ~tous les pays...');
  MnText(CM_EXPRANK, 'Exporter le ~classement...');
  MnSep;
  MnText(CM_QUIT, '~Quitter'#9'Alt+F4');
  MnClose(H1, 5);
  MnItem(MIS_TEXT Or MIS_SUBMENU, 0, MN_EDIT, #144'~dition');
  H1 := MnOpen;
  MnText(CM_COPY, '~Copier la vue'#9'Ctrl+C');
  MnText(CM_COPYTAB, 'Copier en C~SV');
  MnSep;
  MnText(CM_FIND, '~Rechercher un pays...'#9'Ctrl+F');
  MnText(CM_CLRFIND, '~Effacer la recherche'#9#144'chap');
  MnSep;
  MnText(CM_PREV, 'Pays ~pr'#130'c'#130'dent'#9'Haut');
  MnText(CM_NEXT, 'Pays ~suivant'#9'Bas');
  MnClose(H1, 8);
  MnItem(MIS_TEXT Or MIS_SUBMENU, 0, MN_VIEW, '~Affichage');
  H1 := MnOpen;
  MnText(CM_VIEW + V_AVG, '~Moyennes mensuelles'#9'F2');
  MnText(CM_VIEW + V_MMX, 'Mi~nimums et maximums'#9'F3');
  MnText(CM_VIEW + V_TAB, '~Tableau mensuel'#9'F4');
  MnText(CM_VIEW + V_CMP, 'C~omparaison'#9'F5');
  MnText(CM_VIEW + V_RANK, '~Classement'#9'F6');
  MnText(CM_VIEW + V_WORLD, 'Mo~nde'#9'F7');
  MnSep;
  MnText(CM_UNIT + U_C, 'Degr'#130's ~Celsius');
  MnText(CM_UNIT + U_F, 'Degr'#130's ~Fahrenheit');
  MnText(CM_UNIT + U_K, '~Kelvins');
  MnSep;
  MnText(CM_VALUES, '~Valeurs sur les colonnes');
  MnText(CM_GRID, '~Quadrillage');
  MnText(CM_MEANLN, '~Ligne de la moyenne annuelle');
  MnClose(H1, 14);
  MnItem(MIS_TEXT Or MIS_SUBMENU, 0, MN_ANAL, 'A~nalyse');
  H1 := MnOpen;
  MnText(CM_SHEET, '~Fiche du pays...'#9'Entr'#130'e');
  MnSep;
  MnText(CM_CMPDLG, 'Co~mparer des pays...');
  MnText(CM_CMPADD, '~Ajouter le pays '#133' la comparaison');
  MnText(CM_CMPAVG, 'Comparer les m~oyennes');
  MnText(CM_CMPMIN, 'Comparer les m~inimums');
  MnText(CM_CMPMAX, 'Comparer les ma~ximums');
  MnSep;
  MnText(CM_RANK + RK_MEAN, 'Classement : moyenne ~annuelle');
  MnText(CM_RANK + RK_HOT, 'Classement : mois le plus ~chaud');
  MnText(CM_RANK + RK_COLD, 'Classement : mois le plus ~froid');
  MnText(CM_RANK + RK_AMPL, 'Classement : ~amplitude');
  MnText(CM_RANK + RK_ABSMAX, 'Classement : maximum a~bsolu');
  MnText(CM_RANK + RK_ABSMIN, 'Classement : minimum abso~lu');
  MnText(CM_RANKDESC, 'Ordre ~d'#130'croissant');
  MnSep;
  MnText(CM_WSTATS, '~Statistiques mondiales...');
  MnClose(H1, 17);
  MnItem(MIS_TEXT Or MIS_SUBMENU, 0, MN_TOOLS, '~Outils');
  H1 := MnOpen;
  MnText(CM_CONV, '~Conversion de temp'#130'ratures...'#9'Ctrl+T');
  MnText(CM_CONVTAB, '~Table de conversion...');
  MnText(CM_FORMULA, '~Formules de conversion...');
  MnClose(H1, 3);
  MnItem(MIS_TEXT Or MIS_SUBMENU, 0, MN_HELP, 'Ai~de');
  H1 := MnOpen;
  MnText(CM_HELP, '~Aide'#9'F1');
  MnText(CM_KEYS, '~Touches');
  MnText(CM_CMDLINE, '~Ligne de commande');
  MnText(CM_SOURCES, '~Sources des donn'#130'es');
  MnSep;
  MnText(CM_ABOUT, #133' ~propos de Statistiques de temp'#130'rature...');
  MnClose(H1, 6);
  MnClose(H0, 6);
  OsMenu := WinCreateMenu(OsFrame, LongInt(@MenuT));
End;

Procedure MnAttr(Id, Attr : LongInt; On : Boolean);
Var V : LongInt;
Begin
  If OsMenu = 0 Then Exit;
  If On Then V := Attr Else V := 0;
  Dummy := WinSendMsg(OsMenu, MM_SETITEMATTR, Id Or $10000, Attr Or (V Shl 16));
End;

Function InCmp(I : LongInt) : Boolean;
Var K : LongInt;
Begin
  InCmp := False;
  For K := 0 To CmpN - 1 Do If CmpIdx[K] = I Then InCmp := True;
End;

{ coches et choix grises, a l'ouverture des menus }
Procedure MenuInit;
Var K : LongInt;
Begin
  If OsMenu = 0 Then Exit;
  For K := 1 To 6 Do MnAttr(CM_VIEW + K, MIA_CHECKED, View = K);
  For K := 0 To 2 Do MnAttr(CM_UNIT + K, MIA_CHECKED, UnitM = K);
  MnAttr(CM_VALUES, MIA_CHECKED, ShowVals);
  MnAttr(CM_GRID, MIA_CHECKED, ShowGrid);
  MnAttr(CM_MEANLN, MIA_CHECKED, ShowMean);
  For K := 0 To 2 Do MnAttr(CM_CMPAVG + K, MIA_CHECKED, (View = V_CMP) And (CmpKind = K));
  For K := 0 To 5 Do MnAttr(CM_RANK + K, MIA_CHECKED, (View = V_RANK) And (RankCrit = K));
  MnAttr(CM_RANKDESC, MIA_CHECKED, RankDesc);
  MnAttr(CM_CLRFIND, MIA_DISABLED, Filter = '');
  MnAttr(CM_CMPADD, MIA_DISABLED, InCmp(Cur));
  MnAttr(CM_COPYTAB, MIA_DISABLED, View = V_WORLD);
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

Procedure PopupMenu(X, Y : LongInt; InList : Boolean);
Var H0, N : LongInt;
Begin
  MenuLen := 0; MnSepId := MN_SEP;
  H0 := MnOpen;
  N := 0;
  MnText(CM_SHEET, '~Fiche du pays...'); Inc(N);
  MnText(CM_COPY, '~Copier la vue'); Inc(N);
  MnText(CM_EXPONE, '~Exporter le pays...'); Inc(N);
  MnSep; Inc(N);
  If InCmp(Cur) Then MnItem(MIS_TEXT, MIA_DISABLED, CM_CMPADD, '~Ajouter '#133' la comparaison')
  Else MnText(CM_CMPADD, '~Ajouter '#133' la comparaison');
  Inc(N);
  MnText(CM_CMPDLG, 'Co~mparer des pays...'); Inc(N);
  If Not InList Then
  Begin
    MnSep; Inc(N);
    MnText(CM_VIEW + V_AVG, '~Moyennes mensuelles'); Inc(N);
    MnText(CM_VIEW + V_MMX, 'Mi~nimums et maximums'); Inc(N);
    MnText(CM_VIEW + V_TAB, '~Tableau mensuel'); Inc(N);
    MnSep; Inc(N);
    If ShowVals Then MnItem(MIS_TEXT, MIA_CHECKED, CM_VALUES, '~Valeurs sur les colonnes')
    Else MnText(CM_VALUES, '~Valeurs sur les colonnes');
    Inc(N);
  End;
  MnSep; Inc(N);
  MnText(CM_CONV, 'Con~version de temp'#130'ratures...'); Inc(N);
  MnClose(H0, N);
  PopupAt(X, Y);
End;

{ ==================================================================== }
{ Commandes                                                             }
{ ==================================================================== }

Procedure Command(Id : LongInt);
Begin
  Case Id Of
    CM_EXPONE : DoExport(0);
    CM_EXPALL : DoExport(1);
    CM_EXPRANK : DoExport(2);
    CM_QUIT : Dummy := WinPostMsg(OsClient, WM_CLOSE, 0, 0);
    CM_COPY : CopyView;
    CM_COPYTAB : CopyCsv;
    CM_FIND : FindDialog;
    CM_CLRFIND :
      Begin
        Filter := '';
        FilterChanged;
      End;
    CM_PREV : MoveSel(-1);
    CM_NEXT : MoveSel(1);
    CM_VIEW + 1..CM_VIEW + 6 : SetView(Id - CM_VIEW);
    CM_UNIT..CM_UNIT + 2 :
      Begin
        UnitM := Id - CM_UNIT;
        StatMsg := 'Unit'#130' : ' + UnitS[UnitM];
      End;
    CM_VALUES : ShowVals := Not ShowVals;
    CM_GRID : ShowGrid := Not ShowGrid;
    CM_MEANLN : ShowMean := Not ShowMean;
    CM_SHEET : ShowSheet;
    CM_CMPDLG : CmpDialog;
    CM_CMPADD :
      Begin
        CmpAdd(Cur);
        If View <> V_CMP Then SetView(V_CMP);
      End;
    CM_CMPAVG..CM_CMPMAX :
      Begin
        CmpKind := Id - CM_CMPAVG;
        SetView(V_CMP);
      End;
    CM_RANK..CM_RANK + 5 :
      Begin
        RankCrit := Id - CM_RANK;
        RankOk := False;
        SetView(V_RANK);
      End;
    CM_RANKDESC :
      Begin
        RankDesc := Not RankDesc;
        RankOk := False;
        If View = V_RANK Then RankShow;
      End;
    CM_WSTATS : ShowWorld;
    CM_CONV : ConvDialog;
    CM_CONVTAB : ConvTable;
    CM_FORMULA : ShowFormulas;
    CM_HELP : ShowHelp;
    CM_KEYS : ShowKeys;
    CM_CMDLINE : ShowCmdLine;
    CM_SOURCES : ShowSources;
    CM_ABOUT : ShowAbout;
  End;
  Redraw;
End;

{ ==================================================================== }
{ Clavier et souris                                                     }
{ ==================================================================== }

Function KeyMain(Mp1, Mp2 : LongInt) : Boolean;
Var Fl, Vk, Ch : LongInt; C : Char;
Begin
  KeyMain := True;
  Fl := Lo16(Mp1);
  If (Fl And KC_KEYUP) <> 0 Then
  Begin
    KeyMain := False;
    Exit;
  End;
  Ch := Lo16(Mp2) And 255;
  If ((Fl And KC_CTRL) <> 0) And ((Fl And KC_CHAR) <> 0) Or (((Fl And KC_CTRL) <> 0) And (Ch > 0) And (Ch < 32)) Then
  Begin
    If (Ch > 0) And (Ch < 32) Then Ch := Ch + 64;
    C := UpCase(Chr(Ch));
    If C = 'C' Then Command(CM_COPY)
    Else If C = 'F' Then Command(CM_FIND)
    Else If C = 'T' Then Command(CM_CONV)
    Else KeyMain := False;
    Exit;
  End;
  Vk := 0;
  If (Fl And KC_VIRTUALKEY) <> 0 Then Vk := Hi16(Mp2);
  Case Vk Of
    VK_UP : MoveSel(-1);
    VK_DOWN : MoveSel(1);
    VK_PAGEUP : MoveSel(-LRows);
    VK_PAGEDOWN : MoveSel(LRows);
    VK_HOME : MoveSel(-10000);
    VK_END : MoveSel(10000);
    VK_LEFT : If View > 1 Then SetView(View - 1) Else SetView(6);
    VK_RIGHT : If View < 6 Then SetView(View + 1) Else SetView(1);
    VK_BACKSPACE :
      If Filter <> '' Then
      Begin
        Filter := Copy(Filter, 1, Length(Filter) - 1);
        FilterChanged;
      End;
    VK_ESC :
      If Filter <> '' Then
      Begin
        Filter := '';
        FilterChanged;
      End;
    VK_ENTER, VK_NEWLINE : Command(CM_SHEET);
    VK_F1 : Command(CM_HELP);
    $21..$26 : SetView(Vk - $20);
  Else
    Begin
      If ((Fl And KC_CHAR) <> 0) And ((Fl And KC_ALT) = 0) And (Ch >= 32) And (Ch <> 127) Then
      Begin
        If (Ch = 32) And (Filter = '') Then Exit;
        If Length(Filter) < 30 Then
        Begin
          Filter := Filter + Chr(Ch);
          FilterChanged;
        End;
      End
      Else KeyMain := False;
    End;
  End;
End;

{ pays le plus proche du point X, Y de la carte (-1 : aucun a moins de 7
  points) }
Function MapHit(X, Y : LongInt) : LongInt;
Var K, Px, Py, D, Best, Bd : LongInt;
Begin
  Best := -1; Bd := 50;
  For K := 0 To NPAYS - 1 Do
  Begin
    MapXY(K, Px, Py);
    D := (Px - X) * (Px - X) + (Py - Y) * (Py - Y);
    If D < Bd Then
    Begin
      Bd := D; Best := K;
    End;
  End;
  MapHit := Best;
End;

Function HistHit(X, Y : LongInt) : LongInt;
Var B : LongInt;
Begin
  HistHit := -1;
  If (Y < HY1 - 14) Or (Y > HY2 + 16) Or (X < MPX) Then Exit;
  B := (X - MPX) Div (MPW Div HNB);
  If (B >= 0) And (B < HNB) Then HistHit := B;
End;

{ ligne du tableau mensuel sous Y (-1 : aucune) }
Function TabRow(Y : LongInt) : LongInt;
Var Y0, M : LongInt;
Begin
  TabRow := -1;
  Y0 := GY1 + 4 + 20;
  If Y < Y0 Then Exit;
  M := (Y - Y0) Div ROWH;
  If M <= 11 Then TabRow := M;
End;

{ mois du graphique sous X, Y (-1 : aucun) }
Function ChartMonth(X, Y : LongInt) : LongInt;
Begin
  ChartMonth := -1;
  If (ChBW <= 0) Or (X < ChPL) Or (X >= ChPR) Or (Y < ChPT - 4) Or (Y > ChPB + 20) Then Exit;
  ChartMonth := (X - ChPL) Div ChBW;
End;

Function CapM(M : LongInt) : String;
Var S : String;
Begin
  S := MoisN[M];
  S[1] := UpCase(S[1]);
  CapM := S;
End;

{ texte de la barre d'etat pour le mois M }
Function MonthInfo(M : LongInt) : String;
Var S : String; K : LongInt;
Begin
  If View = V_CMP Then
  Begin
    S := CapM(M) + ' :';
    For K := 0 To CmpN - 1 Do
      S := S + ' ' + Copy(PNom[CmpIdx[K]], 1, 12) + ' ' + Dec1(Cv(TSer(CmpIdx[K], CmpKind, M)));
    MonthInfo := S;
  End
  Else
    MonthInfo := CapM(M) + ' : moyenne ' + Dec1(Cv(TAvg(Cur, M))) + ', min. ' + Dec1(Cv(TMin(Cur, M))) +
                 ', max. ' + Dec1(Cv(TMax(Cur, M))) + ' ' + US;
End;

Procedure ScrollList(D : LongInt);
Begin
  If View = V_RANK Then RankTop := RankTop + D Else LTop := LTop + D;
  FixTop(False);
  Redraw;
End;

Procedure MouseDown(X, Y : LongInt; Dbl : Boolean);
Var K, Off, H : LongInt;
Begin
  { barre d'outils }
  K := TbHit(X, Y);
  If K >= 0 Then
  Begin
    Command(TbCmd[K]);
    Exit;
  End;
  { liste des pays }
  If (X < LSTW) And (Y >= LY1) And (Y < LY2) Then
  Begin
    If X >= LSBX Then
    Begin
      H := SbHit(Y, LY1, LY2, LTop, MaxI(0, FN - LRows), LRows, Off);
      Case H Of
        1 : LTop := LTop - 1;
        2 : LTop := LTop + 1;
        3 : LTop := LTop - LRows;
        4 : LTop := LTop + LRows;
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
    K := LTop + (Y - LY1) Div ROWH;
    If (K >= 0) And (K < FN) Then
    Begin
      SetCur(FIdx[K]);
      If Dbl Then Command(CM_SHEET);
    End;
    Exit;
  End;
  If (X < VX1) Or (Y < VY1) Or (Y >= VY2) Then Exit;
  Case View Of
    V_RANK :
      If (RkRows > 0) And (Y >= RkY0) Then
      Begin
        If X >= VX2 - SBW - 1 Then
        Begin
          H := SbHit(Y, RkY0, RkY0 + RkRows * ROWH, RankTop, MaxI(0, NPAYS - RkRows), RkRows, Off);
          Case H Of
            1 : RankTop := RankTop - 1;
            2 : RankTop := RankTop + 1;
            3 : RankTop := RankTop - RkRows;
            4 : RankTop := RankTop + RkRows;
            5 :
              Begin
                Capt := 2; CaptOff := Off;
                Dummy := WinSetCapture(HWND_DESKTOP, OsClient);
              End;
          End;
          If RankTop > NPAYS - RkRows Then RankTop := NPAYS - RkRows;
          If RankTop < 0 Then RankTop := 0;
          Redraw;
          Exit;
        End;
        K := RankTop + (Y - RkY0) Div ROWH;
        If (K >= 0) And (K < NPAYS) Then
        Begin
          SetCur(RankIdx[K]);
          If Dbl Then SetView(V_AVG);
        End;
      End;
    V_WORLD :
      Begin
        K := MapHit(X, Y);
        If K >= 0 Then
        Begin
          SetCur(K);
          If Dbl Then SetView(V_AVG);
          Exit;
        End;
        K := HistHit(X, Y);
        If K >= 0 Then ShowBin(K);
      End;
    V_AVG, V_MMX, V_CMP :
      Begin
        K := ChartMonth(X, Y);
        If K >= 0 Then
        Begin
          HovM := K;
          StatMsg := MonthInfo(K);
          Redraw;
        End;
      End;
  End;
End;

Procedure MouseMove(X, Y : LongInt);
Var K, S, Old, OldS : LongInt;
Begin
  If Capt = 1 Then
  Begin
    K := SbTrack(Y, LY1, LY2, MaxI(0, FN - LRows), LRows, CaptOff);
    If K <> LTop Then
    Begin
      LTop := K;
      Redraw;
    End;
    Exit;
  End;
  If Capt = 2 Then
  Begin
    K := SbTrack(Y, RkY0, RkY0 + RkRows * ROWH, MaxI(0, NPAYS - RkRows), RkRows, CaptOff);
    If K <> RankTop Then
    Begin
      RankTop := K;
      Redraw;
    End;
    Exit;
  End;
  Old := HovM; OldS := HovS;
  K := -1; S := -1;
  If (X >= VX1) And (Y >= VY1) And (Y < VY2) Then
    Case View Of
      V_AVG, V_MMX, V_CMP : K := ChartMonth(X, Y);
      V_TAB : K := TabRow(Y);
      V_WORLD :
        Begin
          K := MapHit(X, Y);
          If K >= 0 Then
          Begin
            S := 8;
            If (Old <> K) Or (OldS <> 8) Then
              StatMsg := PNom[K] + ' (' + PCap[K] + ') : ' + FT(AnnMean(K));
          End
          Else
          Begin
            K := HistHit(X, Y);
            If K >= 0 Then
            Begin
              S := 9;
              StatMsg := IStr(HCnt[K]) + ' pays dans cette tranche (clic : liste)';
            End;
          End;
        End;
    End;
  If (K = Old) And (S = OldS) Then Exit;
  HovM := K; HovS := S;
  If (View <> V_WORLD) And (K >= 0) Then StatMsg := MonthInfo(K)
  Else If K < 0 Then StatMsg := '';
  Redraw;
End;

Function ClientProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Hps, X, Y : LongInt; P : Array[0..7] Of LongInt;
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
    WM_CHAR :
      If (InDlg = 0) And KeyMain(Mp1, Mp2) Then ClientProc := 1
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
        If MenuUp = 0 Then MouseMove(SLo(Mp1), CH - 1 - SHi(Mp1));
        ClientProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
      End;
    WM_BUTTON2DOWN :
      Begin
        Dummy := WinSetFocus(HWND_DESKTOP, H);
        X := SLo(Mp1); Y := CH - 1 - SHi(Mp1);
        If (X < LSTW) And (Y >= LY1) And (Y < LY2) And (X < LSBX) Then
        Begin
          If LTop + (Y - LY1) Div ROWH < FN Then SetCur(FIdx[LTop + (Y - LY1) Div ROWH]);
          PopupMenu(X, Y, True);
        End
        Else If (X >= VX1) And (Y >= VY1) Then
        Begin
          If (View = V_RANK) And (Y >= RkY0) And (X < VX2 - SBW - 1) And (RankTop + (Y - RkY0) Div ROWH < NPAYS) Then
            SetCur(RankIdx[RankTop + (Y - RkY0) Div ROWH]);
          If (View = V_WORLD) And (MapHit(X, Y) >= 0) Then SetCur(MapHit(X, Y));
          PopupMenu(X, Y, False);
        End;
        ClientProc := 1;
      End;
    WM_VSCROLL :
      Case Hi16(Mp2) Of
        SB_LINEUP : ScrollList(-3);
        SB_LINEDOWN : ScrollList(3);
        SB_PAGEUP : ScrollList(-10);
        SB_PAGEDOWN : ScrollList(10);
      End;
    WM_CLOSE : Dummy := WinPostMsg(H, WM_QUIT, 0, 0);
  Else
    ClientProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

{ ==================================================================== }
{ Ligne de commande (sorties de TEMP.PAS et de CONVERS.PAS)             }
{ ==================================================================== }

Const
  OUT_NONE = 0; OUT_TEXT = 1; OUT_SQL = 2; OUT_XML = 3;

Var
  ArgN : LongInt;
  Args : Array[1..32] Of String[80];
  ArgUsed : Array[1..32] Of Boolean;

Procedure Usage;
Begin
  WriteLn('TEMP : Cette commande permet de retourner la temperature ',
          'moyenne d''un pays par mois');
  WriteLn('       (Statistiques de temperature pour OS2-Zero : sans option de sortie,');
  WriteLn('       la fenetre de Presentation Manager s''ouvre sur le pays).');
  WriteLn;
  WriteLn('Syntaxe : TEMP [pays] [/SQL|/XML|/TEXTE]');
  WriteLn('          TEMP [capitale] [/SQL|/XML|/TEXTE]');
  WriteLn('          TEMP /LISTE');
  WriteLn('          TEMP /CONV:valeur,unite[,destination]');
  WriteLn('          TEMP /CONV source TO destination mesure');
  WriteLn;
  WriteLn(' pays      Le nom d''un pays (les accents et la casse sont facultatifs ;');
  WriteLn('           un nom de plusieurs mots entre guillemets ou avec des _)');
  WriteLn(' capitale  Le nom d''une capitale d''un pays');
  WriteLn(' /SQL      Sortir les donnees en format SQL');
  WriteLn(' /XML      Sortir les donnees en format XML');
  WriteLn(' /TEXTE    Sortir les tableaux en Celsius et en Fahrenheit');
  WriteLn(' /LISTE    Lister les pays et leur capitale');
  WriteLn(' /CONV     Convertir une temperature (C, F, K, R, RE, N, DE, RO ou');
  WriteLn('           CELSIUS, FAHRENHEIT, KELVIN, RANKINE, REAUMUR, NEWTON,');
  WriteLn('           DELISLE, ROMER), d''apres CONVERS.PAS');
  WriteLn(' /C /F /K  Unite de la fenetre');
  WriteLn(' /MOYENNES /MMX /TABLEAU /COMPARER /CLASSEMENT /MONDE');
  WriteLn('           Vue de depart de la fenetre');
  WriteLn(' /TEST     Essais automatiques (resultat sur COM1)');
End;

{ argument K..J joints par des espaces }
Function ArgJoin(K, J : LongInt) : String;
Var S : String; I : LongInt;
Begin
  S := Args[K];
  For I := K + 1 To J Do S := S + ' ' + Args[I];
  ArgJoin := S;
End;

{ pays d'un nom donne en ligne de commande (nom, puis capitale) ; Warn :
  avertissement de l'original pour ANTARTIQUE }
Function CliFind(S : String; Var ByCap : Boolean; Var Warn : Boolean) : LongInt;
Var R : LongInt;
Begin
  ByCap := False; Warn := False;
  If Fold(S) = 'ANTARTIQUE' Then
  Begin
    S := 'ANTARCTIQUE';
    Warn := True;
  End;
  R := FindExact(S, False);
  If R < 0 Then
  Begin
    R := FindExact(S, True);
    If R >= 0 Then ByCap := True;
  End;
  CliFind := R;
End;

{ /CONV:valeur,unite[,destination] : Src, Dst (-1 : toutes) }
Function ParseConv(S : String; Var V : Double; Var Src, Dst : LongInt) : Boolean;
Var T : Array[0..7] Of String[20]; N, K, Last : LongInt; Num : String;
Begin
  ParseConv := False;
  N := 0; T[0] := '';
  For K := 1 To Length(S) Do
    If (S[K] = ',') Or (S[K] = ';') Then
    Begin
      If N < 7 Then Inc(N);
      T[N] := '';
    End
    Else T[N] := T[N] + S[K];
  Inc(N);
  Src := -1; Dst := -1;
  Last := N - 1;
  If Last < 1 Then Exit;
  If (Last >= 2) And (ScaleOf(T[Last]) >= 0) And (ScaleOf(T[Last - 1]) >= 0) Then
  Begin
    Dst := ScaleOf(T[Last]);
    Src := ScaleOf(T[Last - 1]);
    Last := Last - 2;
  End
  Else
  Begin
    Src := ScaleOf(T[Last]);
    Last := Last - 1;
  End;
  If (Src < 0) Or (Last < 0) Or (Last > 1) Then Exit;
  Num := T[0];
  If Last = 1 Then Num := Num + '.' + T[1];
  ParseConv := ParseReal(Num, V);
End;

Procedure CliConv(V : Double; Src, Dst : LongInt);
Var K : LongInt; C : Double;
Begin
  C := ToC(V, Src);
  If Dst >= 0 Then
  Begin
    WriteLn(RStr(FromC(C, Dst), 3, False, '.'));
    Exit;
  End;
  WriteLn(RStr(V, 3, True, ',') + ' ' + ScU[Src] + ' (' + ScN[Src] + ') =');
  For K := 0 To NSC - 1 Do
    WriteLn('  ' + PadR(ScN[K], 12) + PadL(RStr(FromC(C, K), 3, True, ','), 14) + ' ' + ScU[K]);
  If C < -273.15 Then WriteLn('Attention : sous le zero absolu.');
End;

{ ==================================================================== }
{ Essais (/TEST) : resultat sur COM1                                    }
{ ==================================================================== }
{ Les valeurs attendues (E_*) ont ete calculees a part, par un outil     }
{ hote qui relit TEMP.PAS de METEOPOLIS.                                 }

Const
  E_BAD = 90;                  { mois ou la moyenne sort de [min, max] }
  E_CANMEAN = 67;              { moyenne annuelle du Canada (dixiemes) }
  E_HOT = 'Soudan';             { pays le plus chaud (moyenne annuelle) }
  E_COLD = 'Antarctique';
  E_SQLLEN = 581; E_SQLHASH = 610551; { ligne SQL de l'original (Canada) }
  E_XMLLEN = 1081; E_XMLHASH = 983932; { bloc XML (Canada) }
  E_FBO = 15;                 { pays dont le nom ou la capitale contient "bo" }

Procedure Check(Name : String; Ok : Boolean; Info : String);
Begin
  Inc(TTot);
  If Ok Then
  Begin
    Inc(TstOk);
    Log('TEMP : ' + Name + ' : ok (' + Copy(Info, 1, 160) + ')');
  End
  Else Log('TEMP : ' + Name + ' : ECHEC (' + Copy(Info, 1, 160) + ')');
End;

Function Near(A, B : Double) : Boolean;
Begin
  Near := Abs(A - B) < 0.0001;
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

{ empreinte du presse-papiers : (h x 31 + octet) mod 1000003 }
Function ClipHash : LongInt;
Var K, H : LongInt;
Begin
  H := 0;
  For K := 0 To ClipN - 1 Do H := (H * 31 + ClipB[K]) Mod 1000003;
  ClipHash := H;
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
Var K, M, N, I, Sz, Ln, V, Src, Dst : LongInt; Ok, B, W : Boolean; S : String; D : Double;
Begin
  TstOk := 0; TTot := 0;
  Log('TEMP : essais de ' + PROG_NAME + ' ' + PROG_VER);

  { 1 : donnees }
  N := 0;
  For K := 0 To NPAYS - 1 Do
    For M := 0 To 11 Do
      If (TAvg(K, M) < TMin(K, M)) Or (TAvg(K, M) > TMax(K, M)) Then Inc(N);
  I := FindExact('Canada', False);
  Ok := (NPAYS = 249) And (N = E_BAD) And (I >= 0) And (AnnMean(I) = E_CANMEAN);
  Check('TEST01 donnees', Ok, IStr(NPAYS) + ' pays, ' + IStr(N) + ' moyennes hors intervalle, Canada ' + Dec1(AnnMean(I)));

  { 2 : recherche (accents, casse, capitale, souligne, debut unique) }
  Ok := (FindCountry('canada', B) = I) And Not B;
  K := FindCountry('ottawa', B);
  Ok := Ok And (K = I) And B;
  K := FindCountry('YAOUNDE', B);
  Ok := Ok And (K >= 0) And B And (PNom[K] = 'Cameroun');
  K := FindCountry('costa_rica', B);
  Ok := Ok And (K >= 0) And (PNom[K] = 'Costa Rica');
  K := FindCountry('zimb', B);
  Ok := Ok And (K = NPAYS - 1);
  Ok := Ok And (FindCountry('zzzz', B) < 0) And (FindCountry('a', B) < 0);
  K := CliFind('Antartique', B, W);
  Ok := Ok And W And (K >= 0) And (PNom[K] = 'Antarctique');
  Check('TEST02 recherche', Ok, 'Canada, Ottawa, Yaounde, Costa_Rica, zimb, Antartique');

  { 3 : filtre de la liste }
  Filter := 'bo'; BuildFilter;
  Ok := FN = E_FBO;
  For K := 0 To FN - 1 Do
    If (Pos('BO', Fold(PNom[FIdx[K]])) = 0) And (Pos('BO', Fold(PCap[FIdx[K]])) = 0) Then Ok := False;
  S := IStr(FN);
  Filter := ''; BuildFilter;
  Ok := Ok And (FN = NPAYS);
  Check('TEST03 filtre', Ok, S + ' pays contiennent "bo"');

  { 4 : statistiques }
  Ok := (HotMonth(I) = 6) And (ColdMonth(I) = 0) And (Ampl(I) = TAvg(I, 6) - TAvg(I, 0));
  Ok := Ok And (Season(I, 2) > Season(I, 0)) And (Regime(I) = 'Continental');
  K := FindExact('Antarctique', False);
  Ok := Ok And (Regime(K) = 'Polaire (glaciaire)');
  K := FindExact('Singapour', False);
  Ok := Ok And (K >= 0) And (Regime(K) = 'Tropical');
  V := 0;
  For K := 0 To NPAYS - 1 Do If (MeanRank(K) < 1) Or (MeanRank(K) > NPAYS) Then V := 1;
  Ok := Ok And (V = 0);
  Check('TEST04 statistiques', Ok, 'Canada : juillet ' + Dec1(TAvg(I, 6)) + ', janvier ' + Dec1(TAvg(I, 0)));

  { 5 : unites }
  UnitM := U_F;
  Ok := (Cv(100) = 500) And (Cv(-400) = -400) And (CvD(100) = 180) And (CvBack(500) = 100);
  UnitM := U_K;
  Ok := Ok And (Cv(0) = 2732) And (CvD(55) = 55) And (FT(0) = '273,2 K');
  UnitM := U_C;
  Ok := Ok And (FT(-55) = '-5,5 '#248'C') And (Thou(17125191) = '17 125 191') And (LatS(I) = Coord(PLat[I], 'N', 'S'));
  Check('TEST05 unites', Ok, '10 C = 50 F, 0 C = 273,2 K, -5,5 C');

  { 6 : conversions (CONVERS.PAS) }
  Ok := Near(ConvT(100, 0, 1), 212) And Near(ConvT(0, 0, 2), 273.15) And Near(ConvT(-40, 0, 1), -40);
  Ok := Ok And Near(ConvT(212, 1, 0), 100) And Near(ConvT(373.15, 2, 0), 100) And Near(ConvT(671.67, 3, 0), 100);
  Ok := Ok And Near(ConvT(80, 4, 0), 100) And Near(ConvT(33, 5, 0), 100) And Near(ConvT(0, 6, 0), 100);
  Ok := Ok And Near(ConvT(60, 7, 0), 100) And Near(ConvT(0, 2, 1), -459.67);
  For K := 0 To NSC - 1 Do
    For M := 0 To NSC - 1 Do
      If Not Near(ConvT(ConvT(37.5, K, M), M, K), 37.5) Then Ok := False;
  Ok := Ok And ParseConv('37,5,C', D, Src, Dst) And Near(D, 37.5) And (Src = 0) And (Dst = -1);
  Ok := Ok And ParseConv('100,celsius,F', D, Src, Dst) And Near(D, 100) And (Src = 0) And (Dst = 1);
  Ok := Ok And ParseConv('-459.67;Fahrenheit;K', D, Src, Dst) And Near(FromC(ToC(D, Src), Dst), 0);
  Ok := Ok And Not ParseConv('abc,C', D, Src, Dst) And Not ParseConv('12', D, Src, Dst);
  Ok := Ok And (ScaleOf('celcius') = 0) And (ScaleOf('reaumur') = 4) And (ScaleOf(#248'F') = 1);
  Ok := Ok And (RStr(273.15, 3, True, ',') = '273,15') And (RStr(-40, 1, False, '.') = '-40.0');
  Check('TEST06 conversions', Ok, '8 echelles, aller-retour, analyse de /CONV');

  { 7 : classement }
  RankCrit := RK_MEAN; RankDesc := True; BuildRank;
  Ok := (PNom[RankIdx[0]] = E_HOT) And (PNom[RankIdx[NPAYS - 1]] = E_COLD);
  For K := 1 To NPAYS - 1 Do If RankVal[K] > RankVal[K - 1] Then Ok := False;
  Ok := Ok And (RankOf(RankIdx[10]) = 11);
  RankDesc := False; BuildRank;
  Ok := Ok And (PNom[RankIdx[0]] = E_COLD);
  For K := 0 To 5 Do
  Begin
    RankCrit := K; BuildRank;
    For M := 1 To NPAYS - 1 Do If RankVal[M] < RankVal[M - 1] Then Ok := False;
  End;
  RankCrit := RK_MEAN; RankDesc := True; BuildRank;
  Check('TEST07 classement', Ok, E_HOT + ' ... ' + E_COLD);

  { 8 : rendu de toutes les vues }
  Ok := True; S := '';
  Cur := I; CmpN := 3; CmpIdx[0] := I; CmpIdx[1] := 0; CmpIdx[2] := NPAYS - 1;
  For K := 1 To 6 Do
    For M := 0 To 2 Do
    Begin
      View := K; UnitM := M; RkRows := 20;
      If K = V_RANK Then RankShow;
      RenderAll;
      N := FbColors;
      If N < 5 Then
      Begin
        Ok := False;
        S := S + ' vue ' + IStr(K) + '/' + IStr(M) + ' : ' + IStr(N);
      End;
    End;
  UnitM := U_C; View := V_AVG;
  N := 0;
  For K := 0 To HNB - 1 Do N := N + HCnt[K];
  Ok := Ok And (N = NPAYS);
  Check('TEST08 rendu des vues', Ok, '6 vues x 3 unites, histogramme ' + IStr(N) + S);

  { 9 : sorties de l'original (SQL et XML) }
  ClipBegin; WriteOrigSql(I, False, False);
  Ok := (ClipN = E_SQLLEN) And (ClipHash = E_SQLHASH);
  S := 'SQL ' + IStr(ClipN) + '/' + IStr(ClipHash);
  ClipBegin; WriteOrigXml(I, '');
  Ok := Ok And (ClipN = E_XMLLEN) And (ClipHash = E_XMLHASH);
  S := S + ', XML ' + IStr(ClipN) + '/' + IStr(ClipHash);
  ClipBegin; WriteOrigText(I);
  Ok := Ok And (ClipN > 1500);
  Check('TEST09 sorties SQL, XML et texte', Ok, S);

  { 10 : exportation dans des fichiers }
  Ok := True; S := '';
  For K := 1 To NFMT Do
  Begin
    Ok := Ok And ExportFile('C:\TEMPTST.' + FmtExt(K), K, 0);
    Ln := FileLines('C:\TEMPTST.' + FmtExt(K), Sz);
    S := S + FmtExt(K) + ' ' + IStr(Ln) + ' ';
    Case K Of
      FMT_CSV : Ok := Ok And (Ln = 14);
      FMT_SQL : Ok := Ok And (Ln = 2);
      FMT_XML : Ok := Ok And (Ln = 41);
    Else Ok := Ok And (Ln > 12);
    End;
    Ok := Ok And ExportFile('C:\TEMPTST.' + FmtExt(K), K, 1);
    Ln := FileLines('C:\TEMPTST.' + FmtExt(K), Sz);
    S := S + IStr(Ln) + ', ';
    Case K Of
      FMT_CSV : Ok := Ok And (Ln = NPAYS + 1);
      FMT_SQL : Ok := Ok And (Ln = NPAYS + 2);
      FMT_XML : Ok := Ok And (Ln = NPAYS * 40 + 3);
      FMT_HTM : Ok := Ok And (Ln = NPAYS + 5);
    Else Ok := Ok And (Ln = NPAYS + 3);
    End;
    Ok := Ok And ExportFile('C:\TEMPTST.' + FmtExt(K), K, 2);
    Ln := FileLines('C:\TEMPTST.' + FmtExt(K), Sz);
    Ok := Ok And (Ln >= NPAYS);
    Assign(ExpF, 'C:\TEMPTST.' + FmtExt(K)); Erase(ExpF); If IOResult <> 0 Then;
  End;
  Check('TEST10 exportation', Ok, S);

  { 11 : presse-papiers, fiche, statistiques mondiales }
  ClipBegin; CopyView; N := ClipN;
  ClipBegin; WriteWorld; M := ClipN;
  TdBegin; WriteSheet(I); TdEnd;
  Ok := (N > 400) And (M > 400) And (TdN = 22) And (Pos('Canada', TdL[0]) = 1);
  View := V_CMP; ClipBegin; CopyView; Ok := Ok And (ClipN > 300);
  View := V_RANK; ClipBegin; CopyView; Ok := Ok And (ClipN > 249 * 40);
  View := V_AVG;
  Check('TEST11 copier et fiches', Ok, IStr(N) + ' et ' + IStr(M) + ' car., fiche ' + IStr(TdN) + ' lignes');

  { 12 : navigation }
  Filter := ''; BuildFilter;
  Cur := 0; MoveSel(1); Ok := Cur = 1;
  MoveSel(-5); Ok := Ok And (Cur = 0);
  MoveSel(10000); Ok := Ok And (Cur = NPAYS - 1);
  Filter := 'cana'; FilterChanged; Ok := Ok And (FN >= 1) And (Pos('CANA', Fold(PNom[Cur]) + Fold(PCap[Cur])) > 0);
  Filter := ''; FilterChanged;
  View := V_RANK; RkRows := 20; SetCur(I); Ok := Ok And (RankTop <= RankOf(I) - 1) And (RankOf(I) - 1 < RankTop + 20);
  MoveSel(1); Ok := Ok And (RankOf(Cur) = RankOf(I) + 1);
  View := V_AVG;
  CmpN := 0; CmpAdd(0); CmpAdd(1); CmpAdd(1); CmpAdd(2); CmpAdd(3); CmpAdd(4);
  Ok := Ok And (CmpN = 4) And (CmpIdx[0] = 1) And (CmpIdx[3] = 4);
  Check('TEST12 navigation', Ok, 'liste, filtre, classement, comparaison');

  Log('TEMP : ' + IStr(TstOk) + '/' + IStr(TTot) + ' essais reussis');
End;

{ ==================================================================== }
{ Programme principal                                                   }
{ ==================================================================== }

Var
  Fl, Fw, Fh, ScrW, ScrH, X, Y, K, J, R, OutMode, Found : LongInt;
  Rc : Array[0..3] Of LongInt;
  A : String;
  WantHelp, WantList, ByCap, Warn, Warned, ConvDone : Boolean;
  CvV : Double;
  CvS, CvD2 : LongInt;
  FoundIdx : Array[0..3] Of LongInt;

Begin
  Cur := 0; View := V_AVG; UnitM := U_C;
  ShowVals := True; ShowGrid := True; ShowMean := True;
  Filter := ''; LTop := 0;
  CmpN := 0; CmpKind := 0;
  RankCrit := RK_MEAN; RankTop := 0; RankDesc := True; RankOk := False; RkRows := 20; RkY0 := 0;
  HovM := -1; HovS := -1; ChBW := 0;
  OsHab := 0; OsHmq := 0; OsFrame := 0; OsClient := 0; OsMenu := 0;
  InDlg := 0; MenuUp := 0; PopH := 0; Capt := 0; Pressed := -1;
  PmLevel := 0; PmTopFr := 0; StatMsg := ''; ExpMode := 0; TdN := 0; TdLine := '';
  SdDir := ''; LastFmt := FMT_TXT; LastFind := '';
  CvTxt := '100'; CvSrc := 0; CvOk := True; CvVal := 100.0;
  TestMode := False; WantHelp := False; WantList := False; ConvDone := False;
  OutMode := OUT_NONE;
  InitToolbar;
  BuildFilter;
  K := FindExact('Canada', False);
  If K >= 0 Then Cur := K;

  { arguments }
  ArgN := 0;
  For K := 1 To ParamCount Do
    If ArgN < 32 Then
    Begin
      Inc(ArgN);
      Args[ArgN] := ParamStr(K);
      ArgUsed[ArgN] := False;
    End;
  K := 1;
  While K <= ArgN Do
  Begin
    A := UpStr(Args[K]);
    If (A = '/?') Or (A = '-?') Or (A = '/H') Or (A = '-H') Or (A = '--HELP') Or (A = '/AIDE') Then WantHelp := True
    Else If A = '/TEST' Then TestMode := True
    Else If A = '/SQL' Then OutMode := OUT_SQL
    Else If A = '/XML' Then OutMode := OUT_XML
    Else If (A = '/TEXTE') Or (A = '/TEXT') Then OutMode := OUT_TEXT
    Else If A = '/LISTE' Then WantList := True
    Else If A = '/C' Then UnitM := U_C
    Else If A = '/F' Then UnitM := U_F
    Else If A = '/K' Then UnitM := U_K
    Else If A = '/MOYENNES' Then View := V_AVG
    Else If A = '/MMX' Then View := V_MMX
    Else If A = '/TABLEAU' Then View := V_TAB
    Else If A = '/COMPARER' Then View := V_CMP
    Else If A = '/CLASSEMENT' Then View := V_RANK
    Else If A = '/MONDE' Then View := V_WORLD
    Else If Copy(A, 1, 6) = '/CONV:' Then
    Begin
      If ParseConv(Copy(Args[K], 7, 80), CvV, CvS, CvD2) Then CliConv(CvV, CvS, CvD2)
      Else WriteLn('Conversion invalide : ', Args[K], ' (ex. /CONV:37,5,C ou /CONV:100,C,F)');
      ConvDone := True;
    End
    Else If A = '/CONV' Then
    Begin
      { syntaxe de CONVERS.PAS : source TO destination mesure }
      ConvDone := True;
      If (K + 4 <= ArgN) And (UpStr(Args[K + 2]) = 'TO') Then
      Begin
        CvS := ScaleOf(Args[K + 1]); CvD2 := ScaleOf(Args[K + 3]);
        If CvS < 0 Then WriteLn('Source non reconnu')
        Else If CvD2 < 0 Then WriteLn('Destination non reconnu')
        Else If Not ParseReal(Args[K + 4], CvV) Then WriteLn('Valeur invalide')
        Else CliConv(CvV, CvS, CvD2);
        K := K + 4;
      End
      Else WriteLn('Syntaxe : TEMP /CONV source TO destination mesure');
    End
    Else If (A <> '') And (A[1] = '/') Then WriteLn('Option inconnue : ', Args[K])
    Else ArgUsed[K] := True;
    Inc(K);
  End;

  InitFont;
  InitBmi(CW, CH, LongInt(@Bmi));

  If TestMode Then
  Begin
    RunTests;
    Halt(0);
  End;
  If WantHelp Then
  Begin
    Usage;
    Halt(0);
  End;
  If WantList Then
  Begin
    For K := 0 To NPAYS - 1 Do WriteLn(PadR(PNom[K], 42) + PCap[K]);
    Halt(0);
  End;

  { noms de pays ou de capitales : plusieurs mots joints si besoin }
  Found := 0; Warned := False;
  K := 1;
  While K <= ArgN Do
  Begin
    If Not ArgUsed[K] Then
    Begin
      Inc(K);
      Continue;
    End;
    R := -1;
    J := K;
    While (J + 1 <= ArgN) And ArgUsed[J + 1] Do Inc(J);
    While J >= K Do
    Begin
      R := CliFind(ArgJoin(K, J), ByCap, Warn);
      If R >= 0 Then Break;
      Dec(J);
    End;
    If R < 0 Then
    Begin
      If OutMode = OUT_NONE Then
      Begin
        { fenetre : debut unique du nom accepte }
        R := FindCountry(Args[K], ByCap);
        J := K;
      End;
      If R < 0 Then
      Begin
        WriteLn('Pays ou capitale introuvable : ', Args[K]);
        Inc(K);
        Continue;
      End;
    End;
    If Warn And Not Warned Then
    Begin
      WriteLn('Attention ! Antarctique r'#130'clame la lettre C entre R et T.');
      Warned := True;
    End;
    ExpMode := 2;
    Case OutMode Of
      OUT_SQL : WriteOrigSql(R, ByCap, False);
      OUT_XML : WriteOrigXml(R, '');
      OUT_TEXT : WriteOrigText(R);
    End;
    ExpMode := 0;
    If Found < 4 Then FoundIdx[Found] := R;
    Inc(Found);
    K := J + 1;
  End;
  If (OutMode <> OUT_NONE) Or ConvDone Then Halt(0);
  If Found > 0 Then Cur := FoundIdx[0];
  If Found > 1 Then
  Begin
    CmpN := MinI(Found, 4);
    For K := 0 To CmpN - 1 Do CmpIdx[K] := FoundIdx[K];
    If View = V_AVG Then View := V_CMP;
  End;

  OsHab := WinInitialize(0);
  OsHmq := WinCreateMsgQueue(OsHab, 64);
  Dummy := WinRegisterClass(OsHab, OsZ('TEMPSTAT'), LongInt(@ClientProc), 0, 0);
  Dummy := WinRegisterClass(OsHab, OsZ('TEMPFORM'), LongInt(@FmProc), 0, 0);
  Dummy := WinRegisterClass(OsHab, OsZ('TEMPTEXT'), LongInt(@TdProc), 0, 0);
  Dummy := WinRegisterClass(OsHab, OsZ('TEMPSAVE'), LongInt(@SdProc), 0, 0);
  Dummy := WinRegisterClass(OsHab, OsZ('TEMPCONV'), LongInt(@CvProc), 0, 0);
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_MINBUTTON Or FCF_TASKLIST Or FCF_DLGBORDER;
  OsFrame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), OsZ('TEMPSTAT'),
    OsZ2(PROG_NAME), 0, 0, 0, LongInt(@OsClient));
  BuildMenuBar;
  MenuInit;
  FixTop(True);
  If View = V_RANK Then RankShow;
  StatMsg := PNom[Cur] + ' - ' + PCap[Cur];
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
  While WinGetMsg(OsHab, LongInt(@Qmsg), 0, 0, 0) <> 0 Do
    Dummy := WinDispatchMsg(OsHab, LongInt(@Qmsg));
  Dummy := WinDestroyWindow(OsFrame);
End.
