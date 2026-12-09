{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @version: 1.00
  @website(https://www.gladir.com/avionix)
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: FLIGHT - Flight, simulateur de vol en mode graphique (vue
                3D, instruments, relief, villes, aeroports, nuages, vent,
                meteo, pilote automatique, ...) pour le Presentation
                Manager d'OS2-Zero (dossier Loisirs).

  Ligne de commande :
    FLIGHT [/NOSOUND]
    FLIGHT /TEST          essais automatiques (resultat sur COM1)
    FLIGHT /?             aide

  Langues des textes du simulateur : variable d'environnement LANGUAGE
  (aucune = francais, EN, GR, SP, IT, ALB ou SQ, PT ou PRT, SE ou SWE,
  DK ou DAN, JP ou JPN), comme la version DOS.

  Fonctionnement (inchange) :
    Le monde est un carre de terrain avec quatre aeroports (pistes,
    batiments, balisage, ILS), des montagnes, des lacs, des villes et un
    champ de nuages periodique. L'avion est decrit par une fiche .FLT
    (masse, surface alaire, motorisation, polaire, vitesses limites,
    gouvernes, train, volets, flotteurs...) : la physique integre les
    forces (portance, trainee, poussee, poids, sol, effet de sol, vent,
    turbulence) en sous-pas de 25 ms ; decrochage, survitesse, facteur
    de charge, atterrissage (taux de chute note), ecrasement (relief,
    batiment, eau, train rentre, queue, ailes). La vue 3D (cockpit,
    exterieure, tour de controle ou carte) projette des polygones tries
    du plus loin au plus proche, decoupes au cadre de la vue ; l'avion
    est dessine a partir du modele OpenVSP (.VSP) de meme nom (fuselage,
    ailes, empennages, nacelles, helices), sinon par une silhouette
    simple. La meteo (ensoleille, nuageux, pluie, orage, tornade ou
    aleatoire) change le ciel, la brume, les nuages, la pluie, les
    eclairs et les rafales. Le tableau de bord (anemometre, horizon
    artificiel, altimetre, compas, variometre, jauges, voyants) n'est
    redessine que pour les instruments qui ont change.

  Touches (comme la version DOS) :
    fleches : manche (haut = piquer, bas = cabrer) ; Z / X : palonnier ;
    + / - et Pg.prec. / Pg.suiv. : gaz ; Origine / Fin : plein gaz /
    ralenti ; F / D : volets ; G : train ; B : freins ; Espace : centrer
    les commandes ; V : vue ; M : carte ; [ / ] : zoom de la carte ;
    Tab : aeroport de destination ; A : pilote automatique (fleches =
    cap / altitude, + / - = vitesse) ; S : stabilisateur ; N : jour /
    nuit ; P : pause ; R : recommencer ; H, ? et F1 : aide ; Echap :
    boite Pause (reprendre, decollage automatique, menu principal,
    quitter). Ecran d'accueil : fleches, Entree, Espace ou clic.

  Portage vers OS2-Zero de FLIGHT.PAS du depot AVIONIX (Turbo Pascal 7,
  Free Pascal : unites Graph (BGI 640 x 480, 16 couleurs), Crt et Dos ;
  menus, liste des avions et aide dessines par le programme, boucles de
  lecture du clavier). Tout le simulateur est conserve tel quel : fiches
  .FLT, physique, pilote automatique, decollage automatique, meteo,
  monde, moteur 3D, modeles OpenVSP, instruments, carte, langues (le
  chemin Turbo Pascal de la version DOS : 16 couleurs, modeles de 3 600
  sommets ; les options -maxscreen, -maxcolors, -gpu et -nogpu, propres
  a Free Pascal et a Windows, sont retirees). Pour OS/2 :
    - fenetre de Presentation Manager de 640 x 480 (ou moins : la vue 3D
      raccourcit pour que la fenetre tienne dans un ecran de 640 x 480,
      comme le fait la version DOS avec -maxscreen) ; dessin dans une
      image en memoire (couche Graph ecrite ici, police 8 x 8 du BGI)
      recopiee par GpiDrawBits, seulement les bandes modifiees ;
    - barre de menus d'OS/2 avec mnemoniques, coches et choix grises :
      Vol (Decoller, Recommencer, Pause, Decollage automatique, Pilote
      automatique, Menu principal, Quitter), Avion (Choisir l'avion,
      Fiche technique), Commandes (gaz, train, volets, freins, centrer),
      Options (Aeroport, Depart, Heure, Vent, Meteo, Niveau de detail,
      Stabilisateur, Alarme sonore), Affichage (Cockpit, Vue exterieure,
      Tour de controle, Carte, zoom, aeroport de destination), Aide
      (Touches, A propos) ;
    - l'ecran d'accueil est le menu principal de la version DOS, dessine
      de la meme facon (fleches, Entree, Espace, ou clic de la souris) ;
    - boites de dialogue grises d'OS/2 : Choix de l'avion (liste de PM
      des fiches, apercu 3D tournant du modele, fiche technique ; boutons
      Choisir, Voler, Annuler), Pause (Echap : Reprendre le vol,
      Decollage automatique, Menu principal, Quitter), Touches, Fiche
      technique, A propos ;
    - le vol avance a la minuterie de PM (WM_TIMER, 40 ms, une image par
      tic, physique en sous-pas de 25 ms comme la version DOS) au lieu
      d'une boucle avec Delay ; il se fige quand un menu ou une boite est
      ouvert ou que la fenetre n'est pas active ;
    - l'alarme de decrochage (Sound(880) de la version DOS) est un son
      fabrique par le programme et joue par MDM.DLL (alarme de PM sans
      carte son) ;
    - les fiches .FLT sont dans C:\FLIGHT (trois noms raccourcis en 8.3 :
      ALBATROS, BLERIO11, HURRICAN) et les modeles 3D sont les .VSP de
      C:\OPENVSP (OpenVSP, dossier Technologie) ;
    - manette de jeu USB (GAMEPAD.DLL, chargee si elle est la, comme
      dans les jeux du dossier Jeux) : stick gauche = manche, stick
      droit et LB/RB = palonnier, stick droit haut/bas = volets,
      gachettes = gaz, A freins, B pilote automatique, X train, Y vue,
      Affichage carte, Menu pause ; vibrations a l'ecrasement, au
      toucher des roues et au decrochage ; menu Options -> Manette de
      jeu et Vibrations de la manette (voir "Manette de jeu" plus bas) ;
    - un mode /TEST verifie les fiches, les modeles, le roulage, le
      decollage automatique, le dessin des quatre vues, du tableau de
      bord et de l'ecran d'accueil, et la correspondance de la manette
      (etat fabrique), sans ouvrir de fenetre.
}
Program Flight;

{$R-,S-,I-}

Const
 PROG_TITLE  = 'Flight 1.00 - Avionix';

 SCR_W       = 640;           { largeur de l'ecran }
 VIEW_H      = 336;           { hauteur de la vue 3D }
 FOC0        = 520.0;         { focale de base, en pixels }
 NEAR_Z      = 1.0;           { plan de coupe proche }
 G0          = 9.80665;       { gravite }
 KT          = 1.943844;      { m/s -> noeuds }
 FT          = 3.28084;       { metres -> pieds }
 NMILE       = 1852.0;        { metres dans un mille nautique }

 NB_AIRPORT  = 4;
 NB_PLANE    = 4;           { avions integres (si C:\FLIGHT absent) }
 SLOT_CUR    = 4;           { emplacement de l'avion charge }
 MAX_AC      = 240;
 MAX_MTN     = 10;
 MAX_BLD     = 128;
 MAX_CLD     = 80;
 CLOUD_CELL  = 60000.0;       { periode du champ de nuages, m }
 MAX_LAKE    = 3;
 MAX_STAR    = 60;
 MAX_OBJ     = 260;

 { Types d'objets 3D tries }
 OBJ_MTN     = 1;
 OBJ_BLD     = 2;
 OBJ_CLD     = 3;
 OBJ_PLANE   = 4;
 OBJ_TORN    = 5;

 { Conditions meteorologiques }
 WX_SUN      = 0;
 WX_CLOUD    = 1;
 WX_RAIN     = 2;
 WX_STORM    = 3;
 WX_TORN     = 4;
 WX_RAND     = 5;

 { Vues }
 VIEW_COCKPIT = 0;
 VIEW_CHASE   = 1;
 VIEW_TOWER   = 2;
 VIEW_MAP     = 3;

Const
 M_SUB = 1;
 M_AIRCRAFT = 2;
 M_AIRPORT = 3;
 M_START = 4;
 M_TIME = 5;
 M_WIND = 6;
 M_DETAIL = 7;
 M_ASSIST = 8;
 M_FLY = 9;
 M_QUIT = 10;
 M_HELP = 11;
 M_NAVHINT = 12;
 M_ST_RUNWAY = 13;
 M_ST_FINAL = 14;
 M_ST_CRUISE = 15;
 M_DAY = 16;
 M_NIGHT = 17;
 M_CALM = 18;
 M_LIGHT = 19;
 M_STRONG = 20;
 M_ON = 21;
 M_OFF = 22;
 M_LOW = 23;
 M_MED = 24;
 M_HIGH = 25;
 L_SPEED = 26;
 L_ALT = 27;
 L_HDG = 28;
 L_VS = 29;
 L_THR = 30;
 L_FUEL = 31;
 L_GEAR = 32;
 L_FLAPS = 33;
 L_BRAKE = 34;
 L_AP = 35;
 L_STAB = 36;
 L_DEST = 37;
 L_DIST = 38;
 V_COCKPIT = 39;
 V_CHASE = 40;
 V_TOWER = 41;
 V_MAP = 42;
 W_STALL = 43;
 W_PULLUP = 44;
 W_GEAR = 45;
 W_OVERSPD = 46;
 W_OVERG = 47;
 W_NOFUEL = 48;
 W_PARK = 49;
 W_PAUSE = 50;
 W_TAIL = 51;
 W_APON = 52;
 W_APOFF = 53;
 C_TITLE = 54;
 C_TERRAIN = 55;
 C_BUILDING = 56;
 C_WATER = 57;
 C_HARD = 58;
 C_WING = 59;
 C_NOSE = 60;
 C_OVERG = 61;
 C_OVERSPD = 62;
 C_BELLY = 63;
 C_AGAIN = 64;
 T_TD = 65;
 T_EXCEL = 66;
 T_GOOD = 67;
 T_FIRM = 68;
 T_HARD = 69;
 T_OFF = 70;
 T_ONRWY = 71;
 T_STOP = 72;
 H_TITLE = 73;
 H_1 = 74;
 H_2 = 75;
 H_3 = 76;
 H_4 = 77;
 H_5 = 78;
 H_6 = 79;
 H_7 = 80;
 H_8 = 81;
 H_9 = 82;
 H_ANY = 83;
 P_RESUME = 84;
 P_MENU = 85;
 L_AB = 86;
 L_STAM = 87;
 L_TOW = 88;
 W_TOWREL = 89;
 T_WATER = 90;
 C_HULL = 91;
 K_P = 92;
 K_T = 93;
 K_J = 94;
 K_A = 95;
 K_R = 96;
 K_U = 97;
 K_G = 98;
 K_H = 99;
 K_C = 100;
 D_ENG = 101;
 D_VMAX = 102;
 D_MASS = 103;
 D_SPAN = 104;
 D_LEN = 105;
 D_YEAR = 106;
 D_SELHINT = 107;
 M_ACLIST = 108;
 M_WEATHER = 109;
 M_WX_SUN = 110;
 M_WX_CLOUD = 111;
 M_WX_RAIN = 112;
 M_WX_STORM = 113;
 M_WX_TORN = 114;
 M_WX_RAND = 115;
 W_TORNADO = 116;
 W_WXCHG = 117;
 C_TORNADO = 118;
 P_TAKEOFF = 119;
 W_TOAUTO = 120;
 W_TOMAN = 121;
 W_TONO = 122;
 NB_MSG = 122;

Const
 Msgs : Array[1..NB_MSG] Of Array[0..9] Of String[58] = (
  ('Simulateur de vol',
   'Flight simulator',
   'Flugsimulator',
   'Simulador de vuelo',
   'Simulatore di volo',
   'Simulator fluturimi',
   'Simulador de voo',
   'Flygsimulator',
   'Flysimulator',
   'Furaito shimyureta'),
  ('Avion',
   'Aircraft',
   'Flugzeug',
   'Avi~3n',
   'Aereo',
   'Avioni',
   'Aviao',
   'Flygplan',
   'Fly',
   'Hikouki'),
  ('A~eroport',
   'Airport',
   'Flughafen',
   'Aeropuerto',
   'Aeroporto',
   'Aeroporti',
   'Aeroporto',
   'Flygplats',
   'Lufthavn',
   'Kuukou'),
  ('D~epart',
   'Start',
   'Start',
   'Inicio',
   'Partenza',
   'Nisja',
   'Partida',
   'Start',
   'Start',
   'Shuppatsu'),
  ('Heure',
   'Time of day',
   'Tageszeit',
   'Hora',
   'Ora',
   'Ora',
   'Hora',
   'Tid p~w dygnet',
   'Tidspunkt',
   'Jikoku'),
  ('Vent',
   'Wind',
   'Wind',
   'Viento',
   'Vento',
   'Era',
   'Vento',
   'Vind',
   'Vind',
   'Kaze'),
  ('D~etail du d~ecor',
   'Scenery detail',
   'Szenerie',
   'Detalle',
   'Dettaglio',
   'Detaji i peizazhit',
   'Detalhe do cen~1rio',
   'Landskapsdetalj',
   'Landskabsdetalje',
   'Fuukei no shousai'),
  ('Stabilisateur',
   'Stabilizer',
   'Stabilisator',
   'Estabilizador',
   'Stabilizzatore',
   'Stabilizuesi',
   'Estabilizador',
   'Stabilisator',
   'Stabilisator',
   'Antei souchi'),
  ('Commencer le vol',
   'Start flying',
   'Flug beginnen',
   'Empezar a volar',
   'Inizia il volo',
   'Fillo fluturimin',
   'Iniciar o voo',
   'B~Orja flyga',
   'Begynd at flyve',
   'Hikou kaishi'),
  ('Quitter',
   'Quit',
   'Beenden',
   'Salir',
   'Esci',
   'Dil',
   'Sair',
   'Avsluta',
   'Afslut',
   'Shuuryou'),
  ('F1 : aide',
   'F1 : help',
   'F1 : Hilfe',
   'F1 : ayuda',
   'F1 : aiuto',
   'F1 : ndihm~k',
   'F1 : ajuda',
   'F1 : hj~Alp',
   'F1 : hj~ylp',
   'F1 : herupu'),
  ('Haut/Bas : choisir  G/D : changer  Entr~ee : voler',
   'Up/Down : select  L/R : change  Enter : fly',
   'Auf/Ab : w~Ahlen  L/R : ~Andern  Enter : fliegen',
   'Arriba/Abajo : elegir  I/D : cambiar  Intro : volar',
   'Su/Gi~v : scegli  Sx/Dx : cambia  Invio : vola',
   'Lart/Posht~k : zgjidh  M/D : ndrysho  Enter : fluturo',
   'Cima/Baixo : escolher  E/D : mudar  Enter : voar',
   'Upp/Ner : v~Alj  V/H : ~Andra  Enter : flyg',
   'Op/Ned : v~ylg  V/H : skift  Enter : flyv',
   'Ue/Shita : erabu  Hidari/Migi : kaeru  Enter : hikou'),
  ('Sur la piste',
   'On the runway',
   'Auf der Piste',
   'En la pista',
   'In pista',
   'N~k pist~k',
   'Na pista',
   'P~w banan',
   'P~w banen',
   'Kassouro-jou'),
  ('Approche finale',
   'Final approach',
   'Endanflug',
   'Aproximaci~3n final',
   'Avvicinamento finale',
   'Qasja p~krfundimtare',
   'Aproxima~cao final',
   'Slutinflygning',
   'Slutindflyvning',
   'Saishuu shinnyuu'),
  ('En croisi~gre',
   'Cruising',
   'Reiseflug',
   'En crucero',
   'In crociera',
   'N~k lart~ksi udh~ktimi',
   'Em cruzeiro',
   'Marschflygning',
   'Rejseflyvning',
   'Junkou-chuu'),
  ('Jour',
   'Day',
   'Tag',
   'D~2a',
   'Giorno',
   'Dit~k',
   'Dia',
   'Dag',
   'Dag',
   'Hiru'),
  ('Nuit',
   'Night',
   'Nacht',
   'Noche',
   'Notte',
   'Nat~k',
   'Noite',
   'Natt',
   'Nat',
   'Yoru'),
  ('Calme',
   'Calm',
   'Windstill',
   'Calma',
   'Calmo',
   'Qet~k',
   'Calmo',
   'Lugnt',
   'Stille',
   'Kaze nashi'),
  ('L~eger',
   'Light',
   'Leicht',
   'Ligero',
   'Leggero',
   'I leht~k',
   'Fraco',
   'Svag',
   'Svag',
   'Yowai'),
  ('Fort',
   'Strong',
   'Stark',
   'Fuerte',
   'Forte',
   'I fort~k',
   'Forte',
   'Kraftig',
   'Kraftig',
   'Tsuyoi'),
  ('Oui',
   'On',
   'Ein',
   'S~2',
   'S~I',
   'Po',
   'Sim',
   'Ja',
   'Ja',
   'ON'),
  ('Non',
   'Off',
   'Aus',
   'No',
   'No',
   'Jo',
   'Nao',
   'Nej',
   'Nej',
   'OFF'),
  ('Bas',
   'Low',
   'Niedrig',
   'Bajo',
   'Basso',
   'I ul~kt',
   'Baixo',
   'L~wg',
   'Lav',
   'Hikui'),
  ('Moyen',
   'Medium',
   'Mittel',
   'Medio',
   'Medio',
   'Mesatar',
   'M~edio',
   'Medel',
   'Middel',
   'Futsuu'),
  ('~Elev~e',
   'High',
   'Hoch',
   'Alto',
   'Alto',
   'I lart~k',
   'Alto',
   'H~Og',
   'H~zj',
   'Takai'),
  ('VITESSE',
   'AIRSPEED',
   'FAHRT',
   'VELOC.',
   'VELOC.',
   'SHPEJT.',
   'VELOC.',
   'FART',
   'FART',
   'SOKUDO'),
  ('ALTITUDE',
   'ALTITUDE',
   'H~PHE',
   'ALTITUD',
   'QUOTA',
   'LARTES.',
   'ALTITUD',
   'H~PJD',
   'H~ZJDE',
   'KOUDO'),
  ('CAP',
   'HEADING',
   'KURS',
   'RUMBO',
   'ROTTA',
   'DREJT.',
   'RUMO',
   'KURS',
   'KURS',
   'HOUI'),
  ('V.VERT',
   'V/S',
   'STEIGEN',
   'V.VERT',
   'V.VERT',
   'SHK.VER',
   'V.VERT',
   'STIG',
   'STIG',
   'SHOUKOU'),
  ('GAZ',
   'THR',
   'SCHUB',
   'GAS',
   'GAS',
   'GAZI',
   'ACEL.',
   'GAS',
   'GAS',
   'SURO'),
  ('CARB',
   'FUEL',
   'KRAFT',
   'COMB',
   'CARB',
   'KARB.',
   'COMB.',
   'BR~QN',
   'BR~YN',
   'NENR'),
  ('TRAIN',
   'GEAR',
   'FAHRW',
   'TREN',
   'CARR.',
   'SHASI',
   'TREM',
   'LANDST',
   'STEL',
   'SHARIN'),
  ('VOLETS',
   'FLAPS',
   'KLAPP',
   'FLAPS',
   'FLAP',
   'FLAPS',
   'FLAPS',
   'KLAFF',
   'KLAP',
   'FURAPPU'),
  ('FREINS',
   'BRAKES',
   'BREMS',
   'FRENOS',
   'FRENI',
   'FRENAT',
   'TRAVOES',
   'BROMS',
   'BREMS',
   'BUREIKI'),
  ('PA',
   'AP',
   'AP',
   'PA',
   'AP',
   'PA',
   'PA',
   'AP',
   'AP',
   'AP'),
  ('STAB',
   'STAB',
   'STAB',
   'ESTAB',
   'STAB',
   'STAB',
   'ESTAB',
   'STAB',
   'STAB',
   'ANTEI'),
  ('DEST',
   'DEST',
   'ZIEL',
   'DEST',
   'DEST',
   'QELL.',
   'DEST',
   'M~WL',
   'M~WL',
   'MOKU'),
  ('DIST',
   'DIST',
   'DIST',
   'DIST',
   'DIST',
   'DIST',
   'DIST',
   'AVST',
   'DIST',
   'KYORI'),
  ('Cockpit',
   'Cockpit',
   'Cockpit',
   'Cabina',
   'Cabina',
   'Kabina',
   'Cockpit',
   'Cockpit',
   'Cockpit',
   'Kokkupitto'),
  ('Externe',
   'Chase',
   'Extern',
   'Externa',
   'Esterna',
   'Jasht~k',
   'Externa',
   'Extern',
   'Udvendig',
   'Gaibu'),
  ('Tour',
   'Tower',
   'Turm',
   'Torre',
   'Torre',
   'Kulla',
   'Torre',
   'Torn',
   'T~wrn',
   'Kanseitou'),
  ('Carte',
   'Map',
   'Karte',
   'Mapa',
   'Mappa',
   'Harta',
   'Mapa',
   'Karta',
   'Kort',
   'Chizu'),
  ('D~ECROCHAGE !',
   'STALL !',
   '~DBERZIEHEN !',
   '~!P~ERDIDA !',
   'STALLO !',
   'HUMBJE NGRITJEJE !',
   'PERDA DE SUSTENTA~CAO !',
   '~PVERDRAGNING !',
   'OVERTR~YK !',
   'SHISSOKU !'),
  ('TERRAIN ! CABREZ !',
   'TERRAIN ! PULL UP !',
   'GEL~QNDE ! HOCHZIEHEN !',
   '~!TERRENO ! ~!ARRIBA !',
   'TERRENO ! TIRA SU !',
   'TEREN ! TERHIQNI LART !',
   'TERRENO ! SUBA !',
   'MARKEN ! DRA UPP !',
   'TERR~YN ! TR~YK OP !',
   'CHIKEI ! HIKIAGERO !'),
  ('SORTEZ LE TRAIN !',
   'GEAR DOWN !',
   'FAHRWERK AUSFAHREN !',
   '~!SAQUE EL TREN !',
   'ESTRAI IL CARRELLO !',
   'ZGJATNI SHASINE !',
   'BAIXE O TREM !',
   'F~QLL UT LANDST~QLLET !',
   'F~YLD STELLET NED !',
   'SHARIN WO DASE !'),
  ('SURVITESSE !',
   'OVERSPEED !',
   'ZU SCHNELL !',
   '~!EXCESO DE VELOCIDAD !',
   'VELOCIT~a ECCESSIVA !',
   'SHPEJTESI E LARTE !',
   'EXCESSO DE VELOCIDADE !',
   'F~PR H~PG FART !',
   'FOR H~ZJ FART !',
   'SOKUDO KAJOU !'),
  ('FACTEUR DE CHARGE !',
   'OVER-G !',
   'ZU VIELE G !',
   '~!EXCESO DE G !',
   'TROPPI G !',
   'TEPRI G !',
   'EXCESSO DE G !',
   'F~PR M~WNGA G !',
   'FOR MANGE G !',
   'G KAJOU !'),
  ('PLUS DE CARBURANT !',
   'OUT OF FUEL !',
   'KRAFTSTOFF LEER !',
   '~!SIN COMBUSTIBLE !',
   'CARBURANTE ESAURITO !',
   'MBAROI KARBURANTI !',
   'SEM COMBUST~2VEL !',
   'BR~QNSLET SLUT !',
   'INGEN BR~YNDSTOF !',
   'NENRYOU GIRE !'),
  ('Frein de parc : rel~bchez avec B',
   'Parking brake : release with B',
   'Feststellbremse : l~Osen mit B',
   'Freno de estacionamiento : B',
   'Freno di stazionamento : B',
   'Frena parkimi : l~kshoje me B',
   'Travao de mao : soltar com B',
   'Parkeringsbroms : sl~App med B',
   'Parkeringsbremse : slip med B',
   'Paakingu bureiki : B de kaijo'),
  ('PAUSE',
   'PAUSE',
   'PAUSE',
   'PAUSA',
   'PAUSA',
   'PUSHIM',
   'PAUSA',
   'PAUS',
   'PAUSE',
   'ICHIJI TEISHI'),
  ('QUEUE AU SOL !',
   'TAIL STRIKE !',
   'HECKKONTAKT !',
   '~!GOLPE DE COLA !',
   'COLPO DI CODA !',
   'BISHTI NE TOKE !',
   'CAUDA NO CHAO !',
   'SVANSTR~QFF !',
   'HALEKONTAKT !',
   'BIBU SESSHOKU !'),
  ('PILOTE AUTO ACTIV~E',
   'AUTOPILOT ON',
   'AUTOPILOT EIN',
   'PILOTO AUTOMATICO',
   'PILOTA AUTOMATICO',
   'PILOTI AUTOMATIK NDEZUR',
   'PILOTO AUTOMATICO LIG.',
   'AUTOPILOT P~W',
   'AUTOPILOT TIL',
   'JIDOU SOUJUU ON'),
  ('PILOTE AUTO COUP~E',
   'AUTOPILOT OFF',
   'AUTOPILOT AUS',
   'PILOTO AUT. APAGADO',
   'PILOTA AUT. SPENTO',
   'PILOTI AUTOMATIK FIKUR',
   'PILOTO AUTOMATICO DESL.',
   'AUTOPILOT AV',
   'AUTOPILOT FRA',
   'JIDOU SOUJUU OFF'),
  ('ACCIDENT !',
   'CRASH !',
   'ABSTURZ !',
   '~!ACCIDENTE !',
   'INCIDENTE !',
   'AKSIDENT !',
   'ACIDENTE !',
   'HAVERI !',
   'HAVARI !',
   'JIKO !'),
  ('Collision avec le relief',
   'You hit the terrain',
   'Aufprall auf das Gel~Ande',
   'Colisi~3n con el terreno',
   'Impatto col terreno',
   'P~krplasje me terrenin',
   'Colisao com o terreno',
   'Du fl~Og in i marken',
   'Du ramte terr~ynet',
   'Chikei ni shoutotsu'),
  ('Collision avec un b~btiment',
   'You hit a building',
   'Kollision mit einem Geb~Aude',
   'Colisi~3n con un edificio',
   'Collisione con un edificio',
   'P~krplasje me nj~k nd~krtes~k',
   'Colisao com um edif~2cio',
   'Du fl~Og in i en byggnad',
   'Du ramte en bygning',
   'Tatemono ni shoutotsu'),
  ('Chute dans l''eau',
   'You crashed into the water',
   'Absturz ins Wasser',
   'Ca~2da al agua',
   'Caduta in acqua',
   'R~knie n~k uj~k',
   'Queda na ~1gua',
   'Du st~Ortade i vattnet',
   'Du styrtede i vandet',
   'Mizu ni tsuiraku'),
  ('Atterrissage trop brutal',
   'Landing too hard',
   'Zu harte Landung',
   'Aterrizaje muy duro',
   'Atterraggio troppo duro',
   'Ulje shum~k e fort~k',
   'Aterragem demasiado dura',
   'F~Or h~wrd landning',
   'For h~wrd landing',
   'Chakuriku ga tsuyosugi'),
  ('Une aile a touch~e le sol',
   'A wing hit the ground',
   'Die Tragfl~Ache ber~Uhrte den Boden',
   'Un ala toc~3 el suelo',
   'Un''ala ha toccato il suolo',
   'Nj~k krah preku tok~kn',
   'Uma asa tocou o solo',
   'En vinge nuddade marken',
   'En vinge r~zrte jorden',
   'Shuuyoku ga jimen ni fureta'),
  ('Le nez a touch~e le sol',
   'The nose hit the ground',
   'Die Nase ber~Uhrte den Boden',
   'El morro toc~3 el suelo',
   'Il muso ha toccato il suolo',
   'Hunda preku tok~kn',
   'O nariz tocou o solo',
   'Nosen nuddade marken',
   'N~ysen r~zrte jorden',
   'Kishu ga jimen ni fureta'),
  ('Structure rompue (facteur de charge)',
   'Airframe broke up (G)',
   'Zelle zerbrochen (G-Kr~Afte)',
   'Estructura rota (G)',
   'Struttura spezzata (G)',
   'Struktura u thye (G)',
   'Estrutura partida (G)',
   'Skrovet brast (G)',
   'Skroget br~zd sammen (G)',
   'Kitai hason (G)'),
  ('Structure rompue (vitesse)',
   'Airframe broke up (speed)',
   'Zelle zerbrochen (Geschwindigkeit)',
   'Estructura rota (velocidad)',
   'Struttura spezzata (velocit~a)',
   'Struktura u thye (shpejt~ksia)',
   'Estrutura partida (velocidade)',
   'Skrovet brast (fart)',
   'Skroget br~zd sammen (fart)',
   'Kitai hason (sokudo)'),
  ('Train rentr~e : atterrissage sur le ventre',
   'Gear up : belly landing',
   'Fahrwerk oben : Bauchlandung',
   'Sin tren : aterrizaje de panza',
   'Senza carrello : atterraggio di pancia',
   'Shasi brenda : ulje n~k bark',
   'Sem trem : aterragem de barriga',
   'Utan landst~All : buklandning',
   'Uden stel : maveland.',
   'Sharin nashi : dotai chakuriku'),
  ('R : recommencer   ESC : menu',
   'R : restart   ESC : menu',
   'R : neu starten   ESC : Men~U',
   'R : reiniciar   ESC : men~4',
   'R : riprova   ESC : menu',
   'R : rifillo   ESC : menu',
   'R : reiniciar   ESC : menu',
   'R : b~Orja om   ESC : meny',
   'R : forfra   ESC : menu',
   'R : yarinaoshi   ESC : menyuu'),
  ('Pose',
   'Touchdown',
   'Aufsetzen',
   'Toma de contacto',
   'Contatto',
   'Prekja',
   'Toque',
   'Landning',
   'Landing',
   'Setchi'),
  ('Excellent',
   'Excellent',
   'Ausgezeichnet',
   'Excelente',
   'Eccellente',
   'Shk~klqyer',
   'Excelente',
   'Utm~Arkt',
   'Fremragende',
   'Saikou'),
  ('Bon',
   'Good',
   'Gut',
   'Bien',
   'Buono',
   'Mir~k',
   'Bom',
   'Bra',
   'God',
   'Yoi'),
  ('Ferme',
   'Firm',
   'Hart',
   'Firme',
   'Deciso',
   'Fort~k',
   'Firme',
   'Fast',
   'Fast',
   'Katai'),
  ('Brutal',
   'Hard',
   'Sehr hart',
   'Duro',
   'Duro',
   'Shum~k fort~k',
   'Duro',
   'H~wrd',
   'H~wrd',
   'Hageshii'),
  ('hors piste',
   'off runway',
   'neben der Piste',
   'fuera de pista',
   'fuori pista',
   'jasht~k pist~ks',
   'fora da pista',
   'utanf~Or banan',
   'uden for banen',
   'kassouro-gai'),
  ('sur la piste',
   'on runway',
   'auf der Piste',
   'en pista',
   'in pista',
   'n~k pist~k',
   'na pista',
   'p~w banan',
   'p~w banen',
   'kassouro-jou'),
  ('Avion immobilis~e',
   'Aircraft stopped',
   'Flugzeug steht',
   'Avi~3n detenido',
   'Aereo fermo',
   'Avioni u ndal',
   'Aviao parado',
   'Flygplanet st~wr stilla',
   'Flyet holder stille',
   'Teishi shimashita'),
  ('Commandes',
   'Controls',
   'Steuerung',
   'Controles',
   'Comandi',
   'Komandat',
   'Comandos',
   'Kontroller',
   'Styring',
   'Soujuu houhou'),
  ('Fl~gches : manche (haut = piquer, bas = cabrer)',
   'Arrows : stick (up = nose down, down = nose up)',
   'Pfeile : Steuer (oben = dr~Ucken, unten = ziehen)',
   'Flechas : palanca (arriba = picar, abajo = cabrar)',
   'Frecce : barra (su = picchiare, gi~v = cabrare)',
   'Shigjetat : timon (lart = zbrit, posht~k = ngre)',
   'Setas : manche (cima = picar, baixo = cabrar)',
   'Piltangenter : spak (upp = ner, ner = upp)',
   'Piletaster : pind (op = ned, ned = op)',
   'Yajirushi : soujuukan (ue = sagaru, shita = agaru)'),
  ('Z / X : palonnier gauche / droit',
   'Z / X : rudder left / right',
   'Z / X : Seitenruder links / rechts',
   'Z / X : tim~3n izquierda / derecha',
   'Z / X : timone sinistra / destra',
   'Z / X : timoni majtas / djathtas',
   'Z / X : leme esquerda / direita',
   'Z / X : roder v~Anster / h~Oger',
   'Z / X : ror venstre / h~zjre',
   'Z / X : rudaa hidari / migi'),
  ('+ / - PgUp / PgDn : gaz   Home / End : max / ralenti',
   '+ / - PgUp / PgDn : throttle   Home / End : max / idle',
   '+ / - PgUp / PgDn : Schub   Pos1 / Ende : max / Leerlauf',
   '+ / - PgUp / PgDn : gas   Inicio / Fin : m~1x / ralent~2',
   '+ / - PgUp / PgDn : gas   Home / Fine : max / minimo',
   '+ / - PgUp / PgDn : gazi   Home / End : max / minimum',
   '+ / - PgUp / PgDn : acel.   Home / End : m~1x / m~2n',
   '+ / - PgUp / PgDn : gas   Home / End : max / tomg~wng',
   '+ / - PgUp / PgDn : gas   Home / End : max / tomgang',
   '+ / - PgUp / PgDn : surottoru   Home / End : max / min'),
  ('F / D : volets sortis / rentr~es',
   'F / D : flaps down / up',
   'F / D : Klappen aus / ein',
   'F / D : flaps abajo / arriba',
   'F / D : flap fuori / dentro',
   'F / D : flaps jasht~k / brenda',
   'F / D : flaps abaixo / acima',
   'F / D : klaffar ut / in',
   'F / D : klapper ud / ind',
   'F / D : furappu dasu / shimau'),
  ('G : train   B : freins   Espace : centrer les commandes',
   'G : gear   B : brakes   Space : center the controls',
   'G : Fahrwerk   B : Bremsen   Leertaste : zentrieren',
   'G : tren   B : frenos   Espacio : centrar mandos',
   'G : carrello   B : freni   Spazio : centra i comandi',
   'G : shasia   B : frenat   Space : qendro komandat',
   'G : trem   B : travoes   Espa~co : centrar comandos',
   'G : landst~All   B : broms   Mellanslag : centrera',
   'G : stel   B : bremser   Mellemrum : centrer',
   'G : sharin   B : bureiki   Space : chuuou ni modosu'),
  ('V : vue   M : carte   TAB : a~eroport de destination',
   'V : view   M : map   TAB : destination airport',
   'V : Ansicht   M : Karte   TAB : Zielflughafen',
   'V : vista   M : mapa   TAB : aeropuerto de destino',
   'V : vista   M : mappa   TAB : aeroporto di destinazione',
   'V : pamja   M : harta   TAB : aeroporti i destinacionit',
   'V : vista   M : mapa   TAB : aeroporto de destino',
   'V : vy   M : karta   TAB : destinationsflygplats',
   'V : visning   M : kort   TAB : destinationslufthavn',
   'V : shiten   M : chizu   TAB : mokuteki kuukou'),
  ('A : pilote auto (fl~gches = cap / altitude)',
   'A : autopilot (arrows = heading / altitude)',
   'A : Autopilot (Pfeile = Kurs / H~Ohe)',
   'A : piloto autom~1tico (flechas = rumbo / altitud)',
   'A : pilota automatico (frecce = rotta / quota)',
   'A : piloti automatik (shigjetat = drejtim / lart~ksi)',
   'A : piloto autom~1tico (setas = rumo / altitude)',
   'A : autopilot (piltangenter = kurs / h~Ojd)',
   'A : autopilot (piletaster = kurs / h~zjde)',
   'A : jidou soujuu (yajirushi = houi / koudo)'),
  ('S : stabilisateur   N : jour / nuit   P : pause',
   'S : stabilizer   N : day / night   P : pause',
   'S : Stabilisator   N : Tag / Nacht   P : Pause',
   'S : estabilizador   N : d~2a / noche   P : pausa',
   'S : stabilizzatore   N : giorno / notte   P : pausa',
   'S : stabilizues   N : dit~k / nat~k   P : pushim',
   'S : estabilizador   N : dia / noite   P : pausa',
   'S : stabilisator   N : dag / natt   P : paus',
   'S : stabilisator   N : dag / nat   P : pause',
   'S : antei souchi   N : hiru / yoru   P : teishi'),
  ('ESC : menu',
   'ESC : menu',
   'ESC : Men~U',
   'ESC : men~4',
   'ESC : menu',
   'ESC : menu',
   'ESC : menu',
   'ESC : meny',
   'ESC : menu',
   'ESC : menyuu'),
  ('Appuyez sur une touche',
   'Press any key',
   'Beliebige Taste dr~Ucken',
   'Pulse una tecla',
   'Premi un tasto',
   'Shtyp nj~k tast',
   'Prima uma tecla',
   'Tryck p~w valfri tangent',
   'Tryk p~w en tast',
   'Kii wo oshite kudasai'),
  ('Reprendre le vol',
   'Resume flight',
   'Flug fortsetzen',
   'Reanudar el vuelo',
   'Riprendi il volo',
   'Vazhdo fluturimin',
   'Retomar o voo',
   'Forts~Att flyga',
   'Forts~yt flyvningen',
   'Hikou saikai'),
  ('Menu principal',
   'Main menu',
   'Hauptmen~U',
   'Men~4 principal',
   'Menu principale',
   'Menuja kryesore',
   'Menu principal',
   'Huvudmeny',
   'Hovedmenu',
   'Mein menyuu'),
  ('PC',
   'A/B',
   'NB',
   'PC',
   'PC',
   'PS',
   'PC',
   'EB',
   'EB',
   'AB'),
  ('ENDU',
   'STAM',
   'AUSD',
   'ENDU',
   'ENDU',
   'QEND',
   'RESIST',
   'UTH~WLL',
   'UDHOLD',
   'TAIKYU'),
  ('REMORQ',
   'TOW',
   'SCHLEP',
   'REMOLQ',
   'TRAINO',
   'TERHEQ',
   'REBOQUE',
   'SL~QP',
   'SL~YB',
   'KENIN'),
  ('REMORQUEUR LARGU~E',
   'TOW RELEASED',
   'SCHLEPP GEL~PST',
   'REMOLCADOR SUELTO',
   'TRAINO RILASCIATO',
   'TERHEQESI U LESHUA',
   'REBOQUE SOLTO',
   'SL~QPET SL~QPPT',
   'SL~YB UDL~ZST',
   'KENIN KAIJO'),
  ('sur l''eau',
   'on water',
   'auf dem Wasser',
   'en el agua',
   'sull''acqua',
   'n~k uj~k',
   'na ~1gua',
   'p~w vattnet',
   'p~w vandet',
   'mizu-jou'),
  ('Hydravion sur terre : glissade sur la coque',
   'Flying boat on land : sliding on the hull',
   'Flugboot an Land : Rutschen auf dem Rumpf',
   'Hidroavi~3n en tierra : deslizando sobre el casco',
   'Idrovolante a terra : scivola sullo scafo',
   'Hidroavion n~k tok~k : rr~kshqet mbi trup',
   'Hidroaviao em terra : desliza no casco',
   'Sj~Oflygplan p~w land : glider p~w skrovet',
   'Vandfly p~w land : glider p~w skroget',
   'Suijouki ga rikujou : sentai de suberu'),
  ('Moteur ~a pistons',
   'Piston engine',
   'Kolbenmotor',
   'Motor de pistones',
   'Motore a pistoni',
   'Motor me pistona',
   'Motor a pistoes',
   'Kolvmotor',
   'Stempelmotor',
   'Piston enjin'),
  ('Turbopropulseur',
   'Turboprop',
   'Turboprop',
   'Turboh~elice',
   'Turboelica',
   'Turboprop',
   'Turbo-h~elice',
   'Turboprop',
   'Turboprop',
   'Tabopuropu'),
  ('R~eacteur',
   'Jet engine',
   'Strahltriebwerk',
   'Reactor',
   'Reattore',
   'Reaktor',
   'Reator',
   'Jetmotor',
   'Jetmotor',
   'Jetto enjin'),
  ('R~eacteur ~a postcombustion',
   'Afterburning jet',
   'Triebwerk mit Nachbrenner',
   'Reactor con poscombusti~3n',
   'Reattore con postbruciatore',
   'Reaktor me pas-djeg~ks',
   'Reator com p~3s-combustao',
   'Jetmotor med efterbr~Annare',
   'Jetmotor med efterbr~ynder',
   'Afutaabana tsuki jetto'),
  ('Moteur-fus~ee',
   'Rocket engine',
   'Raketenantrieb',
   'Motor cohete',
   'Motore a razzo',
   'Motor raket~k',
   'Motor de foguete',
   'Raketmotor',
   'Raketmotor',
   'Roketto enjin'),
  ('Pulsor~eacteur',
   'Pulsejet',
   'Pulsstrahltriebwerk',
   'Pulsorreactor',
   'Pulsoreattore',
   'Pulsoreaktor',
   'Pulsorreator',
   'Pulsjet',
   'Pulsjet',
   'Parusujetto'),
  ('Planeur',
   'Glider',
   'Segelflugzeug',
   'Planeador',
   'Aliante',
   'Rr~kshqit~ks',
   'Planador',
   'Segelflygplan',
   'Sv~yvefly',
   'Guraida'),
  ('Propulsion humaine',
   'Human powered',
   'Muskelkraft',
   'Propulsi~3n humana',
   'Propulsione umana',
   'Fuqi njer~kzore',
   'Propulsao humana',
   'Muskelkraft',
   'Menneskekraft',
   'Jinryoku'),
  ('H~elicopt~gre',
   'Helicopter',
   'Hubschrauber',
   'Helic~3ptero',
   'Elicottero',
   'Helikopter',
   'Helic~3ptero',
   'Helikopter',
   'Helikopter',
   'Herikoputa'),
  ('Moteurs',
   'Engines',
   'Triebwerke',
   'Motores',
   'Motori',
   'Motor~kt',
   'Motores',
   'Motorer',
   'Motorer',
   'Enjin'),
  ('Vitesse max.',
   'Max speed',
   'H~Ochstgeschw.',
   'Veloc. m~1x.',
   'Veloc. max.',
   'Shpejt. maks.',
   'Veloc. m~1x.',
   'Maxfart',
   'Maks. fart',
   'Saikou sokudo'),
  ('Masse max.',
   'Max weight',
   'Max. Gewicht',
   'Masa m~1x.',
   'Massa max.',
   'Pesha maks.',
   'Peso m~1x.',
   'Maxvikt',
   'Maks. v~ygt',
   'Saidai juuryou'),
  ('Envergure',
   'Wingspan',
   'Spannweite',
   'Envergadura',
   'Apertura',
   'Hap~ksira e krah~kve',
   'Envergadura',
   'Vingbredd',
   'Vingefang',
   'Shuuyoku choukei'),
  ('Longueur',
   'Length',
   'L~Ange',
   'Longitud',
   'Lunghezza',
   'Gjat~ksia',
   'Comprimento',
   'L~Angd',
   'L~yngde',
   'Zenchou'),
  ('Ann~ee',
   'Year',
   'Jahr',
   'A~no',
   'Anno',
   'Viti',
   'Ano',
   '~Wr',
   '~Wr',
   'Nen'),
  ('Haut/Bas/PgUp/PgDn : choisir  Entr~ee : OK  Esc : sortir',
   'Up/Down/PgUp/PgDn : select  Enter : OK  Esc : cancel',
   'Auf/Ab/BildAuf/Ab : w~Ahlen  Enter : OK  Esc : Abbruch',
   'Flechas/ReP~1g/AvP~1g : elegir  Intro : OK  Esc : salir',
   'Su/Gi~v/PgSu/PgGi~v : scegli  Invio : OK  Esc : annulla',
   'Lart/Posht~k/PgUp/PgDn : zgjidh  Enter : OK  Esc : dil',
   'Cima/Baixo/PgUp/PgDn : escolher  Enter : OK  Esc : sair',
   'Upp/Ner/PgUp/PgDn : v~Alj  Enter : OK  Esc : avbryt',
   'Op/Ned/PgUp/PgDn : v~ylg  Enter : OK  Esc : afbryd',
   'Ue/Shita/PgUp/PgDn : erabu  Enter : OK  Esc : modoru'),
  ('Entr~ee : liste des avions',
   'Enter : aircraft list',
   'Enter : Flugzeugliste',
   'Intro : lista de aviones',
   'Invio : elenco aerei',
   'Enter : lista e avion~kve',
   'Enter : lista de avioes',
   'Enter : lista ~Over flygplan',
   'Enter : liste over fly',
   'Enter : hikouki ichiran'),
  ('M~et~eo',
   'Weather',
   'Wetter',
   'Tiempo',
   'Meteo',
   'Moti',
   'Tempo',
   'V~Ader',
   'Vejr',
   'Tenki'),
  ('Ensoleill~e',
   'Sunny',
   'Sonnig',
   'Soleado',
   'Soleggiato',
   'Me diell',
   'Ensolarado',
   'Soligt',
   'Solskin',
   'Hare'),
  ('Nuageux',
   'Cloudy',
   'Bew~Olkt',
   'Nublado',
   'Nuvoloso',
   'Me re',
   'Nublado',
   'Molnigt',
   'Overskyet',
   'Kumori'),
  ('Pluie',
   'Rain',
   'Regen',
   'Lluvia',
   'Pioggia',
   'Shi',
   'Chuva',
   'Regn',
   'Regn',
   'Ame'),
  ('Orage',
   'Thunderstorm',
   'Gewitter',
   'Tormenta',
   'Temporale',
   'Stuhi',
   'Tempestade',
   '~Wskv~Ader',
   'Tordenvejr',
   'Raiu'),
  ('Tornade',
   'Tornado',
   'Tornado',
   'Tornado',
   'Tornado',
   'Tornado',
   'Tornado',
   'Tornado',
   'Tornado',
   'Tatsumaki'),
  ('Al~eatoire',
   'Random',
   'Zufall',
   'Aleatorio',
   'Casuale',
   'Rast~ksor',
   'Aleat~3rio',
   'Slumpm~Assigt',
   'Tilf~yldigt',
   'Ranmuda'),
  ('TORNADE ! ~EVITEZ LA ZONE',
   'TORNADO ! AVOID THE AREA',
   'TORNADO ! ZONE MEIDEN',
   '~!TORNADO ! EVITE LA ZONA',
   'TORNADO ! EVITARE LA ZONA',
   'TORNADO ! SHMANGNI ZONEN',
   'TORNADO ! EVITE A ZONA',
   'TORNADO ! UNDVIK OMR~WDET',
   'TORNADO ! UNDG~W OMR~WDET',
   'TATSUMAKI ! KONO KUIKI WO SAKERO'),
  ('M~et~eo',
   'Weather',
   'Wetter',
   'Tiempo',
   'Meteo',
   'Moti',
   'Tempo',
   'V~Ader',
   'Vejr',
   'Tenki'),
  ('D~etruit par la tornade',
   'Destroyed by the tornado',
   'Vom Tornado zerst~Ort',
   'Destruido por el tornado',
   'Distrutto dal tornado',
   'U shkat~krrua nga tornadoja',
   'Destru~2do pelo tornado',
   'F~Orst~Ord av tornadon',
   '~Zdelagt af tornadoen',
   'Tatsumaki de hakai sareta'),
  ('D~ecollage automatique',
   'Automatic takeoff',
   'Automatischer Start',
   'Despegue autom~1tico',
   'Decollo automatico',
   'Ngritje automatike',
   'Descolagem autom~1tica',
   'Automatisk start',
   'Automatisk start',
   'Jidou ririku'),
  ('PILOTE AUTO : DECOLLAGE',
   'AUTOPILOT : TAKEOFF',
   'AUTOPILOT : START',
   'PILOTO AUT. : DESPEGUE',
   'PILOTA AUT. : DECOLLO',
   'PILOTI AUT. : NGRITJE',
   'PILOTO AUT. : DESCOLAGEM',
   'AUTOPILOT : START',
   'AUTOPILOT : START',
   'JIDOU SOUJUU : RIRIKU'),
  ('PILOTAGE MANUEL',
   'MANUAL CONTROL',
   'MANUELLE STEUERUNG',
   'CONTROL MANUAL',
   'CONTROLLO MANUALE',
   'KONTROLL MANUAL',
   'CONTROLO MANUAL',
   'MANUELL STYRNING',
   'MANUEL STYRING',
   'MANYUARU SOUJUU'),
  ('D~ecollage auto : avion au sol requis',
   'Auto takeoff : aircraft must be on the ground',
   'Autostart : Flugzeug muss am Boden sein',
   'Despegue auto : avi~3n en tierra requerido',
   'Decollo auto : aereo a terra richiesto',
   'Ngritje aut. : avioni duhet t~k jet~k n~k tok~k',
   'Descolagem auto : aviao tem de estar no solo',
   'Autostart : planet m~wste st~w p~w marken',
   'Autostart : flyet skal v~yre p~w jorden',
   'Jidou ririku : jimen ni iru toki nomi')
 );

Type
 TVec = Record
  X, Y, Z : Real;
 End;

 TPt2 = Record
  X, Y : Real;
 End;

 TPoly3 = Array[0..15] Of TVec;
 TPoly2 = Array[0..39] Of TPt2;

 TCam = Record
  P, F, R, U : TVec;       { position et axes (avant, droite, haut) }
  Foc        : Real;
  CX, CY     : Real;
 End;

 TSpec = Record
  Name      : String[40];
  Id        : String[10];
  Desc      : String[110];
  Cat       : Char;      { P T J A R U G H C (voir LoadSpecFile) }
  NEng      : Integer;   { nombre de moteurs }
  Year      : Integer;
  MTow      : Real;      { masse maximale, kg }
  VMaxKmh   : Real;
  Jet       : Boolean;
  Retract   : Boolean;
  HasFlaps  : Boolean;
  Float     : Boolean;   { hydravion ou ecranoplan }
  Amph      : Boolean;   { amphibie }
  Ab        : Boolean;   { post-combustion }
  Tow       : Boolean;   { planeur remorque }
  Delta     : Boolean;
  HighWing  : Boolean;
  Wings     : Integer;
  Sweep     : Real;      { fleche, degres }
  Empty     : Real;      { masse a vide + charge utile, kg }
  FuelCap   : Real;      { capacite en carburant, kg }
  FuelFrac  : Real;      { fraction de carburant au depart }
  FuelFlow  : Real;      { debit maximal, kg/s }
  S         : Real;      { surface alaire, m2 }
  CD0, K    : Real;      { trainee parasite et induite }
  CLa       : Real;      { pente de portance, par radian }
  Alpha0    : Real;      { incidence de portance nulle }
  NegK      : Real;      { rapport CLmax negatif / positif }
  CLmax     : Real;
  CLmaxF    : Real;      { CLmax volets sortis }
  CDFlap    : Real;
  CDGear    : Real;
  McritW    : Real;      { Mach critique (trainee d'onde) }
  WaveK     : Real;      { amplitude de la trainee d'onde }
  GroundFx  : Real;      { effet de sol }
  CritAlt   : Real;      { altitude de rapidite du moteur, m }
  Pwr       : Real;      { puissance de l'helice, W }
  Tstat     : Real;      { poussee statique, N }
  SpoolT    : Real;      { temps de reponse du moteur, s }
  MachK     : Real;      { perte de poussee avec le Mach }
  Boost     : Real;      { poussee d'aide au lancement, N }
  BoostV    : Real;      { vitesse de fin de l'aide, m/s }
  PMax      : Real;      { taux de roulis maximal, rad/s }
  Kq, Ks    : Real;      { gain de profondeur, stabilite }
  Kw, Krud  : Real;      { girouette, gouverne de direction }
  AlphaTrim : Real;
  Vref      : Real;      { vitesse de reference des gouvernes }
  NLim      : Real;      { facteur de charge limite }
  CrashVS   : Real;      { vitesse verticale d'impact maximale }
  MaxBank   : Real;      { inclinaison maximale au sol }
  TailAng   : Real;      { angle de garde au sol }
  BrakeMu   : Real;
  GearH     : Real;      { hauteur CG - roues }
  BellyH    : Real;      { hauteur CG - ventre (train rentre) }
  EyeF, EyeU: Real;      { position des yeux du pilote }
  Vne       : Real;      { vitesse limite, m/s }
  VsMax     : Real;      { vitesse verticale max du pilote auto }
  VDial     : Integer;   { echelle de l'anemometre, noeuds }
  VSScale   : Integer;   { echelle du variometre, ft/min }
  Len, Span : Real;      { dimensions du modele 3D }
  Col1, Col2: Integer;
 End;

 TAirport = Record
  Name  : String[22];
  Code  : String[4];
  X, Y  : Real;
  AxisX : Boolean;         { piste orientee Est-Ouest }
  Len   : Real;
  Wid   : Real;
 End;

 TMtn = Record
  X, Y, R, H : Real;
 End;

 TBld = Record
  X, Y, W, D : Real;       { centre et dimensions }
  Z0, H      : Real;       { base et hauteur }
  Col, Roof  : Integer;
 End;

 TCld = Record
  X, Y, Z, R : Real;
 End;

 TLake = Record
  X, Y, RX, RY : Real;
 End;

 TFlt = Record
  P, V       : TVec;       { position et vitesse sol }
  F, R, U    : TVec;       { axes de l'avion }
  Elev, Ail  : Real;
  Rud, Thr   : Real;
  Spool      : Real;       { regime moteur }
  Flaps      : Integer;
  GearPos    : Real;
  GearDn     : Boolean;
  Brakes     : Boolean;
  Fuel       : Real;
  OnGround   : Boolean;
  Air        : Boolean;    { a deja decolle }
  Crashed    : Boolean;
  Belly      : Boolean;
  CrashMsg   : Integer;
  CrashT     : Real;
  AP         : Boolean;
  APHdg      : Real;
  APAlt      : Real;
  APSpd      : Real;
  Assist     : Boolean;
  Alpha      : Real;
  Beta       : Real;
  GLoad      : Real;
  Mach       : Real;
  IAS        : Real;
  Stalled    : Boolean;
  Spec       : Integer;
  FlightT    : Real;
  TowDone    : Boolean;
  ATO        : Integer;    { decollage auto : 0 non, 1 roulage, 2 rotation,
                             3 montee }
  ATOHdg     : Real;       { cap de la piste, degres }
  ATOAlt     : Real;       { altitude a atteindre }
  ATOT       : Real;       { duree du decollage }
  ATOW       : Real;       { delai de rentree des volets }
  ATOEnd     : Real;       { duree du message "pilotage manuel" }
 End;

Var
 { Langue : 0=FR 1=EN 2=GR 3=SP 4=IT 5=ALB 6=PT 7=SE 8=DK 9=JP }
 Lang       : Integer;

 Specs      : Array[0..NB_PLANE] Of TSpec;   { +1 : avion charge }

 { Liste des avions : fiches .FLT du repertoire C:\FLIGHT }
 AcFile     : Array[0..MAX_AC-1] Of String[12];
 NAc        : Integer;
 AcDir      : String;
 VspDir     : String;
 Aps        : Array[0..NB_AIRPORT-1] Of TAirport;
 Mtns       : Array[0..MAX_MTN-1] Of TMtn;
 Blds       : Array[0..MAX_BLD-1] Of TBld;
 NBld       : Integer;
 Clds       : Array[0..MAX_CLD-1] Of TCld;
 Lakes      : Array[0..MAX_LAKE-1] Of TLake;
 Stars      : Array[0..MAX_STAR-1] Of TVec;

 Fl         : TFlt;
 Cam        : TCam;
 Wind       : TVec;
 Sun        : TVec;

 { Options du menu }
 OptPlane   : Integer;
 OptAirport : Integer;
 OptStart   : Integer;
 OptNight   : Integer;
 OptWind    : Integer;
 OptDetail  : Integer;
 OptAssist  : Integer;
 OptWeather : Integer;      { 0 a 4 : condition, 5 : aleatoire }

 ViewMode   : Integer;
 Night      : Boolean;
 Paused     : Boolean;
 DestAp     : Integer;
 MapZoom    : Real;
 InCloud    : Boolean;

 { Meteo : valeurs courantes (melangees en douceur vers la cible) }
 Wx         : Integer;      { condition en cours }
 WxCover    : Real;         { couverture nuageuse 0..1 }
 WxCeil     : Real;         { coefficient d'altitude des nuages }
 WxRain     : Real;         { intensite de la pluie 0..1 }
 WxDark     : Real;         { noirceur du ciel et des nuages 0..1 }
 WxVis      : Real;         { visibilite, m }
 WxTurb     : Real;         { turbulence de base }
 WxWindMin  : Real;         { vent minimal impose, m/s }
 WxTime     : Real;         { duree depuis le dernier changement }
 WxNext     : Real;         { duree avant le prochain changement }
 Turb       : Real;         { turbulence appliquee a l'avion }
 WindBase   : TVec;
 FlashT     : Real;         { duree restante de l'eclair }
 LightT     : Real;         { delai avant le prochain eclair }
 Bolt       : Array[0..8] Of TVec;
 TorOn      : Boolean;
 TorX, TorY : Real;
 TorVX, TorVY : Real;
 TorDist    : Real;         { distance a la tornade, m }

 FrameNo    : LongInt;

 { Message affiche a l'ecran }
 MsgText    : String;
 MsgTime    : Real;
 MsgColor   : Integer;

 { Clipping de l'affichage }
 VX1, VY1, VX2, VY2 : Integer;
 ClipA, ClipB       : TPoly2;

 { Liste d'objets a trier }
 ObjKind    : Array[0..MAX_OBJ-1] Of Byte;
 ObjIdx     : Array[0..MAX_OBJ-1] Of Integer;
 ObjDist    : Array[0..MAX_OBJ-1] Of Real;
 NObj       : Integer;

 { Cache des instruments }
 InstKey    : Array[0..15] Of LongInt;

 { Etat du son }
 SoundOn    : Boolean;
 TouchedDown: Boolean;
 StopShown  : Boolean;

Const
 { Les 16 couleurs de base ; 5 et 13 sont des gris pour l'ombrage }
 UiPal : Array[0..15,0..2] Of Byte = (
  (0,0,0),(0,0,170),(0,170,0),(0,170,170),
  (170,0,0),(212,212,212),(170,85,0),(170,170,170),
  (85,85,85),(85,85,255),(85,255,85),(85,255,255),
  (255,85,85),(128,128,128),(255,255,85),(255,255,255));

Var
 TrueMode   : Boolean;     { couleurs directes : jamais (16 couleurs) }
 UiRGB      : Array[0..15] Of LongInt;

 { Taille reelle de l'image et de la vue 3D ; ecran virtuel 640x480 }
 ScrW, ScrH : Integer;
 ViewW      : Integer;
 ViewH      : Integer;
 VOX, VOY   : Integer;     { origine du repere virtuel }

{ ================================================================== }
{ OS2-Zero : PRESENTATION MANAGER, GRAPH ET CRT EMULES                }
{ ================================================================== }
{ La version DOS dessine avec l'unite Graph du BGI (640 x 480, 16     }
{ couleurs) et lit le clavier dans ses propres boucles (menus, vol).  }
{ Ici :                                                               }
{  - le dessin va dans une image en memoire (un octet par point,      }
{    lignes de bas en haut, palette UiPal de la version DOS) montree  }
{    dans la zone client par GpiDrawBits ; seules les bandes          }
{    modifiees (vue 3D, instruments qui ont change) sont recopiees ;  }
{  - les routines de Graph utilisees par le simulateur (SetViewPort,  }
{    Line, Rectangle, Bar, FillPoly, FillEllipse, Circle, PutPixel,   }
{    GetPixel, OutTextXY agrandi par SetTextStyle, trait tirete) sont }
{    ecrites ici ; elles dessinent dans l'image courante (CvA), ce    }
{    qui sert aussi a l'apercu tournant de la boite Choix de l'avion ;}
{  - les touches (WM_CHAR) sont traduites en codes du BIOS et mises   }
{    dans une file lue par KeyPressed et ReadKey, comme sous DOS.     }

Const
 { couleurs et styles du BGI }
 Black = 0; Blue = 1; Green = 2; Cyan = 3; Red = 4; Magenta = 5; Brown = 6;
 LightGray = 7; DarkGray = 8; LightBlue = 9; LightGreen = 10; LightCyan = 11;
 LightRed = 12; LightMagenta = 13; Yellow = 14; White = 15;
 EmptyFill = 0; SolidFill = 1;
 SolidLn = 0; DashedLn = 3; NormWidth = 1; ThickWidth = 3;
 DefaultFont = 0; HorizDir = 0;

 { image principale : 640 x 480 au plus (la hauteur suit l'ecran) }
 FB_W = 640; FB_HMAX = 480;
 { apercu tournant de la boite Choix de l'avion }
 PV_W = 232; PV_H = 160;

Type
 PointType = Record
  X, Y : Integer;
 End;
 TFbBytes = Array[0..FB_W * FB_HMAX - 1] Of Byte;
 PFbBytes = ^TFbBytes;

{ police 8 x 8 (256 caracteres, page de codes 437) : police du BGI }
Const
  Font8 : Array[0..2047] Of Byte = (
    $00,$00,$00,$00,$00,$00,$00,$00,$7E,$81,$A5,$81,$BD,$99,$81,$7E,
    $7E,$FF,$DB,$FF,$C3,$E7,$FF,$7E,$6C,$FE,$FE,$FE,$7C,$38,$10,$00,
    $10,$38,$7C,$FE,$7C,$38,$10,$00,$38,$7C,$38,$FE,$FE,$7C,$38,$7C,
    $10,$10,$38,$7C,$FE,$7C,$38,$7C,$00,$00,$18,$3C,$3C,$18,$00,$00,
    $FF,$FF,$E7,$C3,$C3,$E7,$FF,$FF,$00,$3C,$66,$42,$42,$66,$3C,$00,
    $FF,$C3,$99,$BD,$BD,$99,$C3,$FF,$0F,$07,$0F,$7D,$CC,$CC,$CC,$78,
    $3C,$66,$66,$66,$3C,$18,$7E,$18,$3F,$33,$3F,$30,$30,$70,$F0,$E0,
    $7F,$63,$7F,$63,$63,$67,$E6,$C0,$99,$5A,$3C,$E7,$E7,$3C,$5A,$99,
    $80,$E0,$F8,$FE,$F8,$E0,$80,$00,$02,$0E,$3E,$FE,$3E,$0E,$02,$00,
    $18,$3C,$7E,$18,$18,$7E,$3C,$18,$66,$66,$66,$66,$66,$00,$66,$00,
    $7F,$DB,$DB,$7B,$1B,$1B,$1B,$00,$3E,$63,$38,$6C,$6C,$38,$CC,$78,
    $00,$00,$00,$00,$7E,$7E,$7E,$00,$18,$3C,$7E,$18,$7E,$3C,$18,$FF,
    $18,$3C,$7E,$18,$18,$18,$18,$00,$18,$18,$18,$18,$7E,$3C,$18,$00,
    $00,$18,$0C,$FE,$0C,$18,$00,$00,$00,$30,$60,$FE,$60,$30,$00,$00,
    $00,$00,$C0,$C0,$C0,$FE,$00,$00,$00,$24,$66,$FF,$66,$24,$00,$00,
    $00,$18,$3C,$7E,$FF,$FF,$00,$00,$00,$FF,$FF,$7E,$3C,$18,$00,$00,
    $00,$00,$00,$00,$00,$00,$00,$00,$30,$78,$78,$78,$30,$00,$30,$00,
    $6C,$6C,$6C,$00,$00,$00,$00,$00,$6C,$6C,$FE,$6C,$FE,$6C,$6C,$00,
    $30,$7C,$C0,$78,$0C,$F8,$30,$00,$00,$C6,$CC,$18,$30,$66,$C6,$00,
    $38,$6C,$38,$76,$DC,$CC,$76,$00,$60,$60,$C0,$00,$00,$00,$00,$00,
    $18,$30,$60,$60,$60,$30,$18,$00,$60,$30,$18,$18,$18,$30,$60,$00,
    $00,$66,$3C,$FF,$3C,$66,$00,$00,$00,$30,$30,$FC,$30,$30,$00,$00,
    $00,$00,$00,$00,$00,$30,$30,$60,$00,$00,$00,$FC,$00,$00,$00,$00,
    $00,$00,$00,$00,$00,$30,$30,$00,$06,$0C,$18,$30,$60,$C0,$80,$00,
    $7C,$C6,$C6,$C6,$C6,$C6,$7C,$00,$30,$70,$30,$30,$30,$30,$FC,$00,
    $78,$CC,$0C,$38,$60,$CC,$FC,$00,$78,$CC,$0C,$38,$0C,$CC,$78,$00,
    $1C,$3C,$6C,$CC,$FE,$0C,$1E,$00,$FC,$C0,$F8,$0C,$0C,$CC,$78,$00,
    $38,$60,$C0,$F8,$CC,$CC,$78,$00,$FC,$CC,$0C,$18,$30,$30,$30,$00,
    $78,$CC,$CC,$78,$CC,$CC,$78,$00,$78,$CC,$CC,$7C,$0C,$18,$70,$00,
    $00,$30,$30,$00,$00,$30,$30,$00,$00,$30,$30,$00,$00,$30,$30,$60,
    $18,$30,$60,$C0,$60,$30,$18,$00,$00,$00,$FC,$00,$00,$FC,$00,$00,
    $60,$30,$18,$0C,$18,$30,$60,$00,$78,$CC,$0C,$18,$30,$00,$30,$00,
    $7C,$C6,$DE,$DE,$DE,$C0,$78,$00,$38,$6C,$C6,$C6,$FE,$C6,$C6,$00,
    $FC,$C6,$C6,$FC,$C6,$C6,$FC,$00,$7C,$C6,$C6,$C0,$C0,$C6,$7C,$00,
    $F8,$CC,$C6,$C6,$C6,$CC,$F8,$00,$FE,$C0,$C0,$FC,$C0,$C0,$FE,$00,
    $FE,$C0,$C0,$FC,$C0,$C0,$C0,$00,$7C,$C6,$C0,$CE,$C6,$C6,$7E,$00,
    $C6,$C6,$C6,$FE,$C6,$C6,$C6,$00,$78,$30,$30,$30,$30,$30,$78,$00,
    $1E,$06,$06,$06,$C6,$C6,$7C,$00,$C6,$CC,$D8,$F0,$D8,$CC,$C6,$00,
    $C0,$C0,$C0,$C0,$C0,$C0,$FE,$00,$C6,$EE,$FE,$D6,$C6,$C6,$C6,$00,
    $C6,$E6,$F6,$DE,$CE,$C6,$C6,$00,$7C,$C6,$C6,$C6,$C6,$C6,$7C,$00,
    $FC,$C6,$C6,$FC,$C0,$C0,$C0,$00,$7C,$C6,$C6,$C6,$C6,$C6,$7C,$06,
    $FC,$C6,$C6,$FC,$C6,$C6,$C6,$00,$78,$CC,$60,$30,$18,$CC,$78,$00,
    $FC,$30,$30,$30,$30,$30,$30,$00,$C6,$C6,$C6,$C6,$C6,$C6,$7C,$00,
    $C6,$C6,$C6,$C6,$C6,$6C,$38,$00,$C6,$C6,$C6,$D6,$FE,$EE,$C6,$00,
    $C6,$C6,$6C,$38,$6C,$C6,$C6,$00,$C3,$C3,$66,$3C,$18,$18,$18,$00,
    $FE,$0C,$18,$30,$60,$C0,$FE,$00,$3C,$30,$30,$30,$30,$30,$3C,$00,
    $C0,$60,$30,$18,$0C,$06,$03,$00,$3C,$0C,$0C,$0C,$0C,$0C,$3C,$00,
    $00,$38,$6C,$C6,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$FF,
    $30,$30,$18,$00,$00,$00,$00,$00,$00,$00,$7C,$06,$7E,$C6,$7E,$00,
    $C0,$C0,$FC,$C6,$C6,$E6,$DC,$00,$00,$00,$7C,$C6,$C0,$C0,$7E,$00,
    $06,$06,$7E,$C6,$C6,$CE,$76,$00,$00,$00,$7C,$C6,$FE,$C0,$7E,$00,
    $1E,$30,$7C,$30,$30,$30,$30,$00,$00,$00,$7E,$C6,$CE,$76,$06,$7C,
    $C0,$C0,$FC,$C6,$C6,$C6,$C6,$00,$18,$00,$38,$18,$18,$18,$3C,$00,
    $18,$00,$38,$18,$18,$18,$18,$F0,$C0,$C0,$CC,$D8,$F0,$D8,$CC,$00,
    $38,$18,$18,$18,$18,$18,$3C,$00,$00,$00,$CC,$FE,$D6,$C6,$C6,$00,
    $00,$00,$FC,$C6,$C6,$C6,$C6,$00,$00,$00,$7C,$C6,$C6,$C6,$7C,$00,
    $00,$00,$FC,$C6,$C6,$E6,$DC,$C0,$00,$00,$7E,$C6,$C6,$CE,$76,$06,
    $00,$00,$6E,$70,$60,$60,$60,$00,$00,$00,$7C,$C0,$7C,$06,$FC,$00,
    $30,$30,$7C,$30,$30,$30,$1C,$00,$00,$00,$C6,$C6,$C6,$C6,$7E,$00,
    $00,$00,$C6,$C6,$C6,$6C,$38,$00,$00,$00,$C6,$C6,$D6,$FE,$6C,$00,
    $00,$00,$C6,$6C,$38,$6C,$C6,$00,$00,$00,$C6,$C6,$CE,$76,$06,$7C,
    $00,$00,$FC,$18,$30,$60,$FC,$00,$1C,$30,$30,$E0,$30,$30,$1C,$00,
    $18,$18,$18,$00,$18,$18,$18,$00,$E0,$30,$30,$1C,$30,$30,$E0,$00,
    $76,$DC,$00,$00,$00,$00,$00,$00,$00,$10,$38,$6C,$C6,$C6,$FE,$00,
    $78,$CC,$C0,$CC,$78,$18,$0C,$78,$00,$CC,$00,$CC,$CC,$CC,$7E,$00,
    $1C,$00,$78,$CC,$FC,$C0,$78,$00,$7E,$C3,$3C,$06,$3E,$66,$3F,$00,
    $CC,$00,$78,$0C,$7C,$CC,$7E,$00,$E0,$00,$78,$0C,$7C,$CC,$7E,$00,
    $30,$30,$78,$0C,$7C,$CC,$7E,$00,$00,$00,$78,$C0,$C0,$78,$0C,$38,
    $7E,$C3,$3C,$66,$7E,$60,$3C,$00,$CC,$00,$78,$CC,$FC,$C0,$78,$00,
    $E0,$00,$78,$CC,$FC,$C0,$78,$00,$CC,$00,$70,$30,$30,$30,$78,$00,
    $7C,$C6,$38,$18,$18,$18,$3C,$00,$E0,$00,$70,$30,$30,$30,$78,$00,
    $C6,$38,$6C,$C6,$FE,$C6,$C6,$00,$30,$30,$00,$78,$CC,$FC,$CC,$00,
    $1C,$00,$FC,$60,$78,$60,$FC,$00,$00,$00,$7F,$0C,$7F,$CC,$7F,$00,
    $3E,$6C,$CC,$FE,$CC,$CC,$CE,$00,$78,$CC,$00,$78,$CC,$CC,$78,$00,
    $00,$CC,$00,$78,$CC,$CC,$78,$00,$00,$E0,$00,$78,$CC,$CC,$78,$00,
    $78,$CC,$00,$CC,$CC,$CC,$7E,$00,$00,$E0,$00,$CC,$CC,$CC,$7E,$00,
    $00,$CC,$00,$CC,$CC,$7C,$0C,$F8,$C3,$18,$3C,$66,$66,$3C,$18,$00,
    $CC,$00,$CC,$CC,$CC,$CC,$78,$00,$18,$18,$7E,$C0,$C0,$7E,$18,$18,
    $38,$6C,$64,$F0,$60,$E6,$FC,$00,$CC,$CC,$78,$FC,$30,$FC,$30,$30,
    $F8,$CC,$CC,$FA,$C6,$CF,$C6,$C7,$0E,$1B,$18,$3C,$18,$18,$D8,$70,
    $1C,$00,$78,$0C,$7C,$CC,$7E,$00,$38,$00,$70,$30,$30,$30,$78,$00,
    $00,$1C,$00,$78,$CC,$CC,$78,$00,$00,$1C,$00,$CC,$CC,$CC,$7E,$00,
    $00,$F8,$00,$F8,$CC,$CC,$CC,$00,$FC,$00,$CC,$EC,$FC,$DC,$CC,$00,
    $3C,$6C,$6C,$3E,$00,$7E,$00,$00,$38,$6C,$6C,$38,$00,$7C,$00,$00,
    $30,$00,$30,$60,$C0,$CC,$78,$00,$00,$00,$00,$FC,$C0,$C0,$00,$00,
    $00,$00,$00,$FC,$0C,$0C,$00,$00,$C3,$C6,$CC,$DE,$33,$66,$CC,$0F,
    $C3,$C6,$CC,$DB,$37,$6F,$CF,$03,$18,$18,$00,$18,$18,$18,$18,$00,
    $00,$33,$66,$CC,$66,$33,$00,$00,$00,$CC,$66,$33,$66,$CC,$00,$00,
    $22,$88,$22,$88,$22,$88,$22,$88,$55,$AA,$55,$AA,$55,$AA,$55,$AA,
    $DB,$77,$DB,$EE,$DB,$77,$DB,$EE,$18,$18,$18,$18,$18,$18,$18,$18,
    $18,$18,$18,$18,$F8,$18,$18,$18,$18,$18,$F8,$18,$F8,$18,$18,$18,
    $36,$36,$36,$36,$F6,$36,$36,$36,$00,$00,$00,$00,$FE,$36,$36,$36,
    $00,$00,$F8,$18,$F8,$18,$18,$18,$36,$36,$F6,$06,$F6,$36,$36,$36,
    $36,$36,$36,$36,$36,$36,$36,$36,$00,$00,$FE,$06,$F6,$36,$36,$36,
    $36,$36,$F6,$06,$FE,$00,$00,$00,$36,$36,$36,$36,$FE,$00,$00,$00,
    $18,$18,$F8,$18,$F8,$00,$00,$00,$00,$00,$00,$00,$F8,$18,$18,$18,
    $18,$18,$18,$18,$1F,$00,$00,$00,$18,$18,$18,$18,$FF,$00,$00,$00,
    $00,$00,$00,$00,$FF,$18,$18,$18,$18,$18,$18,$18,$1F,$18,$18,$18,
    $00,$00,$00,$00,$FF,$00,$00,$00,$18,$18,$18,$18,$FF,$18,$18,$18,
    $18,$18,$1F,$18,$1F,$18,$18,$18,$36,$36,$36,$36,$37,$36,$36,$36,
    $36,$36,$37,$30,$3F,$00,$00,$00,$00,$00,$3F,$30,$37,$36,$36,$36,
    $36,$36,$F7,$00,$FF,$00,$00,$00,$00,$00,$FF,$00,$F7,$36,$36,$36,
    $36,$36,$37,$30,$37,$36,$36,$36,$00,$00,$FF,$00,$FF,$00,$00,$00,
    $36,$36,$F7,$00,$F7,$36,$36,$36,$18,$18,$FF,$00,$FF,$00,$00,$00,
    $36,$36,$36,$36,$FF,$00,$00,$00,$00,$00,$FF,$00,$FF,$18,$18,$18,
    $00,$00,$00,$00,$FF,$36,$36,$36,$36,$36,$36,$36,$3F,$00,$00,$00,
    $18,$18,$1F,$18,$1F,$00,$00,$00,$00,$00,$1F,$18,$1F,$18,$18,$18,
    $00,$00,$00,$00,$3F,$36,$36,$36,$36,$36,$36,$36,$FF,$36,$36,$36,
    $18,$18,$FF,$18,$FF,$18,$18,$18,$18,$18,$18,$18,$F8,$00,$00,$00,
    $00,$00,$00,$00,$1F,$18,$18,$18,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,
    $00,$00,$00,$00,$FF,$FF,$FF,$FF,$F0,$F0,$F0,$F0,$F0,$F0,$F0,$F0,
    $0F,$0F,$0F,$0F,$0F,$0F,$0F,$0F,$FF,$FF,$FF,$FF,$00,$00,$00,$00,
    $00,$00,$76,$DC,$C8,$DC,$76,$00,$00,$78,$CC,$F8,$CC,$F8,$C0,$C0,
    $00,$FC,$CC,$C0,$C0,$C0,$C0,$00,$00,$FE,$6C,$6C,$6C,$6C,$6C,$00,
    $FC,$CC,$60,$30,$60,$CC,$FC,$00,$00,$00,$7E,$D8,$D8,$D8,$70,$00,
    $00,$66,$66,$66,$66,$7C,$60,$C0,$00,$76,$DC,$18,$18,$18,$18,$00,
    $FC,$30,$78,$CC,$CC,$78,$30,$FC,$38,$6C,$C6,$FE,$C6,$6C,$38,$00,
    $38,$6C,$C6,$C6,$6C,$6C,$EE,$00,$1C,$30,$18,$7C,$CC,$CC,$78,$00,
    $00,$00,$7E,$DB,$DB,$7E,$00,$00,$06,$0C,$7E,$DB,$DB,$7E,$60,$C0,
    $38,$60,$C0,$F8,$C0,$60,$38,$00,$78,$CC,$CC,$CC,$CC,$CC,$CC,$00,
    $00,$FC,$00,$FC,$00,$FC,$00,$00,$30,$30,$FC,$30,$30,$00,$FC,$00,
    $60,$30,$18,$30,$60,$00,$FC,$00,$18,$30,$60,$30,$18,$00,$FC,$00,
    $0E,$1B,$1B,$18,$18,$18,$18,$18,$18,$18,$18,$18,$18,$D8,$D8,$70,
    $30,$30,$00,$FC,$00,$30,$30,$00,$00,$76,$DC,$00,$76,$DC,$00,$00,
    $38,$6C,$6C,$38,$00,$00,$00,$00,$00,$00,$00,$18,$18,$00,$00,$00,
    $00,$00,$00,$00,$18,$00,$00,$00,$0F,$0C,$0C,$0C,$EC,$6C,$3C,$1C,
    $78,$6C,$6C,$6C,$6C,$00,$00,$00,$70,$18,$30,$60,$78,$00,$00,$00,
    $00,$00,$3C,$3C,$3C,$3C,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00);

Var
 Fb    : TFbBytes;                           { image de la fenetre }
 FbPv  : Array[0..PV_W * PV_H - 1] Of Byte;  { image de l'apercu }
 Cv    : PFbBytes;                           { image ou l'on dessine }
 CvMain : Boolean;                           { image principale ? }
 CvW, CvH : LongInt;
 GColor, GFillColor, GFillStyle, GLinePat, GThick, GTextSz : LongInt;
 GVX, GVY : LongInt;                         { origine de SetViewPort }
 ClipX1, ClipY1, ClipX2, ClipY2 : LongInt;   { decoupe (image) }
 { bandes modifiees de l'image principale (0 : vue 3D, 1 : tableau de
   bord), a recopier dans la fenetre }
 DirtyY1, DirtyY2, DirtyX1, DirtyX2 : Array[0..1] Of LongInt;
 SplitY : LongInt;                           { limite des deux bandes }

{ dessiner dans l'image I (0 : fenetre, 1 : apercu) }
Procedure UseCanvas(I : LongInt);
Begin
 If I = 0 Then
 Begin
  Cv := @Fb; CvW := FB_W; CvH := ScrH; CvMain := True;
 End
 Else
 Begin
  Cv := @FbPv; CvW := PV_W; CvH := PV_H; CvMain := False;
 End;
 GVX := 0; GVY := 0;
 ClipX1 := 0; ClipY1 := 0; ClipX2 := CvW - 1; ClipY2 := CvH - 1;
End;

Procedure DirtyReset;
Var K : LongInt;
Begin
 For K := 0 To 1 Do
 Begin
  DirtyY1[K] := -1; DirtyY2[K] := -1; DirtyX1[K] := 0; DirtyX2[K] := -1;
 End;
End;

Procedure DirtyBand(K, X1, Y1, X2, Y2 : LongInt);
Begin
 If (X2 < X1) Or (Y2 < Y1) Then Exit;
 If DirtyY1[K] < 0 Then
 Begin
  DirtyX1[K] := X1; DirtyX2[K] := X2; DirtyY1[K] := Y1; DirtyY2[K] := Y2;
 End
 Else
 Begin
  If X1 < DirtyX1[K] Then DirtyX1[K] := X1;
  If X2 > DirtyX2[K] Then DirtyX2[K] := X2;
  If Y1 < DirtyY1[K] Then DirtyY1[K] := Y1;
  If Y2 > DirtyY2[K] Then DirtyY2[K] := Y2;
 End;
End;

{ zone (coordonnees de l'image) modifiee par un dessin }
Procedure GTouch(X1, Y1, X2, Y2 : LongInt);
Begin
 If Not CvMain Then Exit;
 If X1 < ClipX1 Then X1 := ClipX1;
 If Y1 < ClipY1 Then Y1 := ClipY1;
 If X2 > ClipX2 Then X2 := ClipX2;
 If Y2 > ClipY2 Then Y2 := ClipY2;
 If (X2 < X1) Or (Y2 < Y1) Then Exit;
 If Y1 < SplitY Then
 Begin
  If Y2 < SplitY Then DirtyBand(0, X1, Y1, X2, Y2)
  Else
  Begin
   DirtyBand(0, X1, Y1, X2, SplitY - 1);
   DirtyBand(1, X1, SplitY, X2, Y2);
  End;
 End
 Else DirtyBand(1, X1, Y1, X2, Y2);
End;

{ --- points et lignes horizontales (coordonnees de l'image) --- }

Procedure Plot(X, Y, C : LongInt);
Begin
 If (X < ClipX1) Or (Y < ClipY1) Or (X > ClipX2) Or (Y > ClipY2) Then Exit;
 Cv^[(CvH - 1 - Y) * CvW + X] := C;
End;

Procedure HSpan(X1, X2, Y, C : LongInt);
Begin
 If (Y < ClipY1) Or (Y > ClipY2) Then Exit;
 If X1 < ClipX1 Then X1 := ClipX1;
 If X2 > ClipX2 Then X2 := ClipX2;
 If X2 < X1 Then Exit;
 FillChar(Cv^[(CvH - 1 - Y) * CvW + X1], X2 - X1 + 1, C);
End;

{ --- Graph : etat --- }

Procedure SetColor(C : LongInt);
Begin
 GColor := C And 255;
End;

Procedure SetFillStyle(Pat : Word; C : LongInt);
Begin
 GFillStyle := Pat;
 GFillColor := C And 255;
End;

Procedure SetLineStyle(Style : Integer; Pattern : Word; Thick : Integer);
Begin
 If Style = DashedLn Then GLinePat := $F8F8 Else GLinePat := $FFFF;
 If Thick >= 3 Then GThick := 3 Else GThick := 1;
End;

Procedure SetTextStyle(Font, Dir, Size : Integer);
Begin
 If Size < 1 Then Size := 1;
 If Size > 10 Then Size := 10;
 GTextSz := Size;
End;

{ fenetre de dessin : origine (X1, Y1), decoupe a la fenetre et a
  l'image }
Procedure SetViewPort(X1, Y1, X2, Y2 : Integer; Clip : Boolean);
Begin
 GVX := X1; GVY := Y1;
 ClipX1 := X1; ClipY1 := Y1; ClipX2 := X2; ClipY2 := Y2;
 If ClipX1 < 0 Then ClipX1 := 0;
 If ClipY1 < 0 Then ClipY1 := 0;
 If ClipX2 > CvW - 1 Then ClipX2 := CvW - 1;
 If ClipY2 > CvH - 1 Then ClipY2 := CvH - 1;
End;

{ --- Graph : traits --- }

Procedure LineThin(X1, Y1, X2, Y2 : LongInt);
Var Dx, Dy, Sx, Sy, E, E2, N : LongInt;
Begin
 { trait entierement hors de la decoupe }
 If ((X1 < ClipX1) And (X2 < ClipX1)) Or ((X1 > ClipX2) And (X2 > ClipX2)) Or
    ((Y1 < ClipY1) And (Y2 < ClipY1)) Or ((Y1 > ClipY2) And (Y2 > ClipY2)) Then Exit;
 If (Y1 = Y2) And (GLinePat = $FFFF) Then
 Begin
  If X1 < X2 Then HSpan(X1, X2, Y1, GColor) Else HSpan(X2, X1, Y1, GColor);
  Exit;
 End;
 Dx := Abs(X2 - X1); Dy := -Abs(Y2 - Y1);
 { trait demesure (coordonnees hors de l'ecran) : abandonne }
 If (Dx > 20000) Or (Dy < -20000) Then Exit;
 If X1 < X2 Then Sx := 1 Else Sx := -1;
 If Y1 < Y2 Then Sy := 1 Else Sy := -1;
 E := Dx + Dy; N := 0;
 While True Do
 Begin
  If (GLinePat And ($8000 Shr (N And 15))) <> 0 Then Plot(X1, Y1, GColor);
  Inc(N);
  If (X1 = X2) And (Y1 = Y2) Then Exit;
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

Function Min2(A, B : LongInt) : LongInt;
Begin
 If A < B Then Min2 := A Else Min2 := B;
End;

Function Max2(A, B : LongInt) : LongInt;
Begin
 If A > B Then Max2 := A Else Max2 := B;
End;

Procedure Line(X1, Y1, X2, Y2 : Integer);
Var A1, B1, A2, B2 : LongInt;
Begin
 A1 := X1 + GVX; B1 := Y1 + GVY; A2 := X2 + GVX; B2 := Y2 + GVY;
 GTouch(Min2(A1, A2) - 1, Min2(B1, B2) - 1, Max2(A1, A2) + 1, Max2(B1, B2) + 1);
 If GThick = 3 Then
 Begin
  If Abs(A2 - A1) >= Abs(B2 - B1) Then
  Begin
   LineThin(A1, B1 - 1, A2, B2 - 1); LineThin(A1, B1, A2, B2); LineThin(A1, B1 + 1, A2, B2 + 1);
  End
  Else
  Begin
   LineThin(A1 - 1, B1, A2 - 1, B2); LineThin(A1, B1, A2, B2); LineThin(A1 + 1, B1, A2 + 1, B2);
  End;
 End
 Else LineThin(A1, B1, A2, B2);
End;

Procedure Rectangle(X1, Y1, X2, Y2 : Integer);
Begin
 Line(X1, Y1, X2, Y1); Line(X2, Y1, X2, Y2);
 Line(X2, Y2, X1, Y2); Line(X1, Y2, X1, Y1);
End;

Procedure Bar(X1, Y1, X2, Y2 : Integer);
Var A1, B1, A2, B2, Y, T : LongInt;
Begin
 A1 := X1 + GVX; B1 := Y1 + GVY; A2 := X2 + GVX; B2 := Y2 + GVY;
 If A1 > A2 Then Begin T := A1; A1 := A2; A2 := T; End;
 If B1 > B2 Then Begin T := B1; B1 := B2; B2 := T; End;
 If B1 < ClipY1 Then B1 := ClipY1;
 If B2 > ClipY2 Then B2 := ClipY2;
 GTouch(A1, B1, A2, B2);
 If GFillStyle = EmptyFill Then Exit;
 For Y := B1 To B2 Do HSpan(A1, A2, Y, GFillColor);
End;

Procedure PutPixel(X, Y : Integer; C : LongInt);
Begin
 GTouch(X + GVX, Y + GVY, X + GVX, Y + GVY);
 Plot(X + GVX, Y + GVY, C And 255);
End;

Function GetPixel(X, Y : Integer) : LongInt;
Begin
 X := X + GVX; Y := Y + GVY;
 If (X < 0) Or (Y < 0) Or (X >= CvW) Or (Y >= CvH) Then GetPixel := 0
 Else GetPixel := Cv^[(CvH - 1 - Y) * CvW + X];
End;

{ polygone plein (regle pair-impair), puis son contour dans la couleur
  du trait, comme FillPoly du BGI }
Procedure FillPoly(N : Integer; Var Pts);
Type TPts = Array[0..511] Of PointType;
Var
 P : ^TPts;
 I, J, Y, Y1, Y2, K, Cnt, T, Xa, Ya, Xb, Yb, X1, X2 : LongInt;
 Xs : Array[0..63] Of LongInt;
Begin
 P := @Pts;
 If (N < 2) Or (N > 512) Then Exit;
 Y1 := P^[0].Y; Y2 := P^[0].Y; X1 := P^[0].X; X2 := P^[0].X;
 For I := 1 To N - 1 Do
 Begin
  If P^[I].Y < Y1 Then Y1 := P^[I].Y;
  If P^[I].Y > Y2 Then Y2 := P^[I].Y;
  If P^[I].X < X1 Then X1 := P^[I].X;
  If P^[I].X > X2 Then X2 := P^[I].X;
 End;
 GTouch(X1 + GVX - 1, Y1 + GVY - 1, X2 + GVX + 1, Y2 + GVY + 1);
 { seulement les lignes visibles }
 If Y1 < ClipY1 - GVY Then Y1 := ClipY1 - GVY;
 If Y2 > ClipY2 - GVY Then Y2 := ClipY2 - GVY;
 If GFillStyle <> EmptyFill Then
  For Y := Y1 To Y2 Do
  Begin
   Cnt := 0;
   For I := 0 To N - 1 Do
   Begin
    J := I + 1;
    If J >= N Then J := 0;
    Xa := P^[I].X; Ya := P^[I].Y; Xb := P^[J].X; Yb := P^[J].Y;
    If ((Ya <= Y) And (Yb > Y)) Or ((Yb <= Y) And (Ya > Y)) Then
     If Cnt < 64 Then
     Begin
      Xs[Cnt] := Xa + ((Y - Ya) * (Xb - Xa)) Div (Yb - Ya);
      Inc(Cnt);
     End;
   End;
   For I := 1 To Cnt - 1 Do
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
   While I + 1 < Cnt Do
   Begin
    HSpan(Xs[I] + GVX, Xs[I + 1] + GVX, Y + GVY, GFillColor);
    I := I + 2;
   End;
  End;
 For I := 0 To N - 1 Do
 Begin
  J := I + 1;
  If J >= N Then J := 0;
  Line(P^[I].X, P^[I].Y, P^[J].X, P^[J].Y);
 End;
End;

{ ellipse (contour) : points du quart symetrique }
Procedure EllipseLine(X, Y, XR, YR : LongInt);
Var K, Steps, Px, Py, Qx, Qy : LongInt; T : Double;
Begin
 If (XR <= 0) And (YR <= 0) Then
 Begin
  Plot(X, Y, GColor);
  Exit;
 End;
 Steps := (XR + YR) * 2 + 8;
 If Steps > 720 Then Steps := 720;
 Px := X + XR; Py := Y;
 For K := 1 To Steps Do
 Begin
  T := 2.0 * Pi * K / Steps;
  Qx := X + Round(XR * Cos(T)); Qy := Y - Round(YR * Sin(T));
  If (Qx <> Px) Or (Qy <> Py) Then
  Begin
   LineThin(Px, Py, Qx, Qy);
   Px := Qx; Py := Qy;
  End;
 End;
End;

Procedure Circle(X, Y : Integer; Radius : Word);
Var A, B : LongInt;
Begin
 A := X + GVX; B := Y + GVY;
 GTouch(A - Radius - 1, B - Radius - 1, A + Radius + 1, B + Radius + 1);
 EllipseLine(A, B, Radius, Radius);
End;

Procedure FillEllipse(X, Y : Integer; XR, YR : Word);
Var A, B, Dy, W, Y1, Y2 : LongInt; T : Double;
Begin
 A := X + GVX; B := Y + GVY;
 If (XR > 4000) Or (YR > 4000) Then Exit;
 GTouch(A - XR - 1, B - YR - 1, A + XR + 1, B + YR + 1);
 Y1 := -YR; Y2 := YR;
 If B + Y1 < ClipY1 Then Y1 := ClipY1 - B;
 If B + Y2 > ClipY2 Then Y2 := ClipY2 - B;
 For Dy := Y1 To Y2 Do
 Begin
  If YR = 0 Then W := XR
  Else
  Begin
   T := 1 - (Dy * Dy) / (YR * 1.0 * YR);
   If T < 0 Then T := 0;
   W := Round(XR * Sqrt(T));
  End;
  HSpan(A - W, A + W, B + Dy, GFillColor);
 End;
 EllipseLine(A, B, XR, YR);
End;

{ texte : police 8 x 8 agrandie GTextSz fois, fond transparent }
Procedure OutTextXY(X, Y : Integer; S : String);
Var I, R, K, B, C, Sz, W, Cx, R0, A, Bb : LongInt; Hat : Boolean;
Begin
 If S = '' Then Exit;
 Sz := GTextSz;
 A := X + GVX; Bb := Y + GVY;
 W := Length(S) * 8 * Sz;
 GTouch(A, Bb - Sz, A + W - 1, Bb + 8 * Sz - 1);
 For I := 1 To Length(S) Do
 Begin
  C := Ord(S[I]);
  { a, e, i, o, u circonflexes : dans la police 8 x 8, l'accent colle a
    la lettre ; on dessine la lettre de base puis l'accent au-dessus }
  Hat := True;
  Case C Of
   131 : C := Ord('a');
   136 : C := Ord('e');
   140 : C := Ord('i');
   147 : C := Ord('o');
   150 : C := Ord('u');
  Else Hat := False;
  End;
  If Hat Then R0 := 2 Else R0 := 0;
  Cx := A + (I - 1) * 8 * Sz;
  If (Cx + 8 * Sz >= ClipX1) And (Cx <= ClipX2) Then
  Begin
   For R := R0 To 7 Do
   Begin
    B := Font8[C * 8 + R];
    If B <> 0 Then
     For K := 0 To 7 Do
      If (B And ($80 Shr K)) <> 0 Then
      Begin
       If Sz = 1 Then Plot(Cx + K, Bb + R, GColor)
       Else For W := 0 To Sz - 1 Do
        HSpan(Cx + K * Sz, Cx + (K + 1) * Sz - 1, Bb + R * Sz + W, GColor);
      End;
   End;
   If Hat Then
    For W := 0 To Sz - 1 Do
    Begin
     HSpan(Cx + 3 * Sz, Cx + 5 * Sz - 1, Bb - Sz + W, GColor);
     HSpan(Cx + 2 * Sz, Cx + 3 * Sz - 1, Bb + W, GColor);
     HSpan(Cx + 5 * Sz, Cx + 6 * Sz - 1, Bb + W, GColor);
    End;
  End;
 End;
End;

{ --- Crt emule : file des touches (codes du BIOS : caractere, ou 0
  suivi du code de balayage) --- }

Var
 KeyQ : Array[0..127] Of LongInt;
 KeyH, KeyT, PendScan : LongInt;

Procedure KeyPush(K : LongInt);
Var N : LongInt;
Begin
 N := (KeyT + 1) And 127;
 If N = KeyH Then Exit;
 KeyQ[KeyT] := K;
 KeyT := N;
End;

Procedure KeyFlush;
Begin
 KeyH := 0; KeyT := 0; PendScan := -1;
End;

Function KeyPressed : Boolean;
Begin
 KeyPressed := (PendScan >= 0) Or (KeyH <> KeyT);
End;

Function ReadKey : Char;
Var K : LongInt;
Begin
 ReadKey := #0;
 If PendScan >= 0 Then
 Begin
  ReadKey := Chr(PendScan);
  PendScan := -1;
  Exit;
 End;
 If KeyH = KeyT Then Exit;
 K := KeyQ[KeyH];
 KeyH := (KeyH + 1) And 127;
 If K >= 256 Then
 Begin
  PendScan := K - 256;
  ReadKey := #0;
 End
 Else ReadKey := Chr(K);
End;
{ --- Presentation Manager --- }

Const
 WM_CREATE = $0001; WM_SIZE = $0007; WM_COMMAND = $0020; WM_CONTROL = $0030;
 WM_PAINT = $0023; WM_TIMER = $0024; WM_CLOSE = $0029; WM_QUIT = $002A;
 WM_INITMENU = $0033; WM_MENUEND = $0035;
 WM_BUTTON1DOWN = $0071; WM_BUTTON1DBLCLK = $0073; WM_CHAR = $007A; WM_USER = $1000;
 FCF_TITLEBAR = 1; FCF_SYSMENU = 2; FCF_MINBUTTON = $10; FCF_DLGBORDER = $100;
 FCF_TASKLIST = $800;
 HWND_DESKTOP = 1; HWND_TOP = 3;
 SWP_SIZE = 1; SWP_MOVE = 2; SWP_ZORDER = 4; SWP_SHOW = 8; SWP_ACTIVATE = $80;
 MIS_TEXT = 1; MIS_SEPARATOR = 4; MIS_SUBMENU = $10;
 MIA_CHECKED = $2000; MIA_DISABLED = $4000; MM_SETITEMATTR = $0192;
 MB_OK = 0; MB_YESNO = 4; MB_ICONQUESTION = $10; MB_ICONEXCLAMATION = $20;
 MB_INFORMATION = $30; MB_MOVEABLE = $4000; MBID_YES = 6;
 KC_CHAR = 1; KC_VIRTUALKEY = 2; KC_SHIFT = 8; KC_CTRL = $10; KC_ALT = $20; KC_KEYUP = $40;
 VK_BACKSPACE = $05; VK_TAB = $06; VK_BACKTAB = $07; VK_NEWLINE = $08;
 VK_ESC = $0F; VK_SPACE = $10; VK_PAGEUP = $11; VK_PAGEDOWN = $12; VK_END = $13; VK_HOME = $14;
 VK_LEFT = $15; VK_UP = $16; VK_RIGHT = $17; VK_DOWN = $18; VK_INSERT = $1A;
 VK_DELETE = $1B; VK_ENTER = $1E; VK_F1 = $20;
 WC_BUTTON = $FFFF0003; WC_STATIC = $FFFF0005; WC_LISTBOX = $FFFF0007;
 WS_VISIBLE = $80000000; WS_TABSTOP = $00020000; WS_GROUP = $00010000;
 BS_PUSHBUTTON = 0; BS_DEFAULT = $0400;
 LM_INSERTITEM = $0161; LM_SELECTITEM = $0164; LM_QUERYSELECTION = $0165;
 LM_SETTOPINDEX = $0168; LM_DELETEALL = $016E;
 LN_SELECT = 1; LN_ENTER = 5;
 CLR_PMWHITE = -2; CLR_PMBLACK = -1; CLR_DARKBLUE = 9; CLR_DARKGRAY = 8;
 CLR_PALEGRAY = 15; CLR_DARKRED = 10;
 ID_POK = 1; ID_PCANCEL = 2;
 PmChW = 8; PmChH = 16;
 TIMER_MS = 40;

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
Function WinSetWindowText(H, P : LongInt) : LongInt; External 'PMWIN';
Function WinSetWindowPos(H, HB, X, Y, Cx, Cy, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinMessageBox(HPar, HOwn, PText, PCap, Id, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinPostMsg(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinSendMsg(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinCreateMenu(HPar, P : LongInt) : LongInt; External 'PMWIN';
Function WinQuerySysValue(HD, Ix : LongInt) : LongInt; External 'PMWIN';
Function WinStartTimer(Hab, H, Id, Dt : LongInt) : LongInt; External 'PMWIN';
Function WinStopTimer(Hab, H, Id : LongInt) : LongInt; External 'PMWIN';
Function WinSetFocus(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinSetCapture(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinQueryCapture(HD : LongInt) : LongInt; External 'PMWIN';
Function WinQueryActiveWindow(HD : LongInt) : LongInt; External 'PMWIN';
Function WinSetActiveWindow(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinEnableWindow(H, En : LongInt) : LongInt; External 'PMWIN';
Function WinCalcFrameRect(H, P, FClient : LongInt) : LongInt; External 'PMWIN';
Function WinInvalidateRect(H, P, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinGetPS(H : LongInt) : LongInt; External 'PMWIN';
Function WinReleasePS(Hps : LongInt) : LongInt; External 'PMWIN';
Function WinAlarm(HD, Style : LongInt) : LongInt; External 'PMWIN';
Function GpiDrawBits(Hps, PBits, Pbmi, N, P, Rop, Fl : LongInt) : LongInt; External 'PMGPI';
Function DosLoadModule(PObj, CbObj, PName, PHmod : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryProcAddr(H, Ord, PName, PPfn : LongInt) : LongInt; External 'DOSCALLS';
Function KTicks : LongInt; External 'DOSCALLS' Name 'GetTickCount';

Var
 OsHab, OsHmq, OsFrame, OsClient, OsMenu, Dummy : LongInt;
 InDlg, MenuUp, MenuStale, Pending, TimerOn : LongInt;
 Bmi : Array[0..16 + 256 * 4 - 1] Of Byte;   { BITMAPINFO2 et palette }
 NameZ, NameZ2 : Array[0..1023] Of Byte;
 TxtBuf : Array[0..1023] Of Byte;
 MenuT : Array[0..8191] Of Byte;
 MenuLen : LongInt;
 Qmsg : Array[0..7] Of LongInt;
 CurTitle : String;
 FailBuf : Array[0..63] Of Byte;
 TestMode : Boolean;

{ --- utilitaires --- }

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

Function S16(V : LongInt) : LongInt;
Begin
 V := V And $FFFF;
 If V >= $8000 Then V := V - $10000;
 S16 := V;
End;

{ journal des essais (/TEST) : port serie COM1 }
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

{ en-tete de l'image (BITMAPINFO2) et palette : les 16 couleurs de la
  version DOS (UiPal : 5 et 13 sont des gris pour l'ombrage) }
Procedure InitBmi(W, H : LongInt);
Var I, A : LongInt;
Begin
 FillChar(Bmi, SizeOf(Bmi), 0);
 WrL(LongInt(@Bmi), 16);
 WrL(LongInt(@Bmi) + 4, W);
 WrL(LongInt(@Bmi) + 8, H);
 WrW(LongInt(@Bmi) + 12, 1);
 WrW(LongInt(@Bmi) + 14, 8);
 For I := 0 To 15 Do
 Begin
  A := LongInt(@Bmi) + 16 + I * 4;
  WrB(A, UiPal[I, 2]);
  WrB(A + 1, UiPal[I, 1]);
  WrB(A + 2, UiPal[I, 0]);
 End;
End;

{ recopie d'une bande de l'image (Y1..Y2, coordonnees de l'image, du
  haut) dans la zone client }
Procedure BlitRows(Hps, X1, Y1, X2, Y2 : LongInt);
Var P : Array[0..7] Of LongInt;
Begin
 If X1 < 0 Then X1 := 0;
 If Y1 < 0 Then Y1 := 0;
 If X2 > FB_W - 1 Then X2 := FB_W - 1;
 If Y2 > ScrH - 1 Then Y2 := ScrH - 1;
 If (X2 < X1) Or (Y2 < Y1) Then Exit;
 WrL(LongInt(@Bmi) + 4, FB_W);
 WrL(LongInt(@Bmi) + 8, ScrH);
 P[0] := X1; P[1] := ScrH - 1 - Y2; P[2] := X2 + 1; P[3] := ScrH - Y1;
 P[4] := X1; P[5] := ScrH - 1 - Y2; P[6] := X2 + 1; P[7] := ScrH - Y1;
 Dummy := GpiDrawBits(Hps, LongInt(@Fb), LongInt(@Bmi), 4, LongInt(@P), $CC, 0);
End;

{ la fenetre peut-elle etre dessinee hors de WM_PAINT ? PM ne decoupe pas
  le dessin autour des menus et des boites qui la recouvrent : rien n'est
  montre quand un menu ou une boite est ouvert ou que la fenetre n'est
  pas active (tout est remontre ensuite) }
Function CanShow : Boolean;
Var Cap : LongInt;
Begin
 CanShow := False;
 If (OsClient = 0) Or TestMode Then Exit;
 If InDlg > 0 Then Exit;
 Cap := WinQueryCapture(HWND_DESKTOP);
 If MenuUp <> 0 Then
 Begin
  If Cap = 0 Then
  Begin
   Inc(MenuStale);
   If MenuStale > 5 Then MenuUp := 0;
  End
  Else MenuStale := 0;
  If MenuUp <> 0 Then Exit;
 End;
 If (Cap <> 0) And (Cap <> OsClient) Then Exit;
 If WinQueryActiveWindow(HWND_DESKTOP) <> OsFrame Then Exit;
 CanShow := True;
End;

{ montrer ce qui a change dans l'image (tout si Pending) }
Procedure ShowFrame;
Var Hps, K : LongInt;
Begin
 If Not CanShow Then
 Begin
  Pending := 1;
  DirtyReset;
  Exit;
 End;
 Hps := WinGetPS(OsClient);
 If Hps = 0 Then Exit;
 If Pending <> 0 Then BlitRows(Hps, 0, 0, FB_W - 1, ScrH - 1)
 Else
  For K := 0 To 1 Do
   If DirtyY1[K] >= 0 Then BlitRows(Hps, DirtyX1[K], DirtyY1[K], DirtyX2[K], DirtyY2[K]);
 Pending := 0;
 DirtyReset;
 Dummy := WinReleasePS(Hps);
End;

Procedure SetTitle(S : String);
Begin
 If (S = CurTitle) Or (OsFrame = 0) Then Exit;
 CurTitle := S;
 Dummy := WinSetWindowText(OsFrame, OsZ(S));
End;

{ --- boites de dialogue d'OS/2 ---
  De vraies fenetres de PM (fond gris, controles de PM) : pendant une
  boite, la fenetre principale est desactivee, la minuterie est
  suspendue (le vol est fige comme pendant les menus de la version DOS)
  et les messages sont distribues par une boucle WinGetMsg. }

Var
 PmLevel : LongInt;
 PmEnd : Array[0..7] Of LongInt;   { 0 : ouverte, sinon resultat }
 PmTopFr : LongInt;

Procedure DlgEnter;
Begin
 Inc(InDlg);
 If (TimerOn <> 0) And (OsClient <> 0) Then
 Begin
  Dummy := WinStopTimer(OsHab, OsClient, 1);
  TimerOn := 0;
 End;
End;

Procedure DlgLeave;
Begin
 If InDlg > 0 Then Dec(InDlg);
 If (InDlg = 0) And (TimerOn = 0) And (OsClient <> 0) Then
 Begin
  Dummy := WinStartTimer(OsHab, OsClient, 1, TIMER_MS);
  TimerOn := 1;
 End;
 Pending := 1;
End;

Function PmBox(Title, Txt : String; Fl : LongInt) : LongInt;
Begin
 DlgEnter;
 PutZ(LongInt(@TxtBuf), Txt);
 PmBox := WinMessageBox(HWND_DESKTOP, OsFrame, LongInt(@TxtBuf), OsZ2(Title), 0, Fl Or MB_MOVEABLE);
 DlgLeave;
End;

{ texte d'une ligne dans une zone de dessin (Y compte depuis le haut) }
Procedure PmText(Hps, Hh, X, Y : LongInt; S : String; Fg, Bg : LongInt);
Var Rc : Array[0..3] Of LongInt;
Begin
 If S = '' Then Exit;
 PutZ(LongInt(@TxtBuf), S);
 Rc[0] := X; Rc[1] := Hh - Y - PmChH; Rc[2] := X + Length(S) * PmChW; Rc[3] := Hh - Y;
 Dummy := WinDrawText(Hps, Length(S), LongInt(@TxtBuf), LongInt(@Rc), Fg, Bg, 0);
End;

{ cadre de boite de dialogue de zone client W x H, centre sur l'ecran }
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

{ Entree et Echap remontes par les controles de la boite }
Function PmDlgKey(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Fl, Vk : LongInt;
Begin
 Fl := Lo16(Mp1); Vk := Hi16(Mp2);
 PmDlgKey := 1;
 If ((Fl And KC_KEYUP) = 0) And ((Fl And KC_VIRTUALKEY) <> 0) And
    ((Vk = VK_ENTER) Or (Vk = VK_NEWLINE)) Then PmDone(1)
 Else If ((Fl And KC_KEYUP) = 0) And ((Fl And KC_VIRTUALKEY) <> 0) And (Vk = VK_ESC) Then PmDone(2)
 Else PmDlgKey := WinDefWindowProc(H, Msg, Mp1, Mp2);
End;

{ --- boite de texte (Touches, Fiche technique, A propos) --- }
{ une ligne qui commence par '#' est un titre (bleu fonce) }

Var
 TdL : Array[0..27] Of String[90];
 TdN : LongInt;
 TdClsDone : Boolean;

Function TdProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Hps, K : LongInt; Rc : Array[0..3] Of LongInt;
Begin
 TdProc := 0;
 Case Msg Of
  WM_PAINT :
   Begin
    Hps := WinBeginPaint(H, 0, 0);
    Dummy := WinQueryWindowRect(H, LongInt(@Rc));
    Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_PALEGRAY);
    For K := 0 To TdN - 1 Do
     If (Length(TdL[K]) > 0) And (TdL[K][1] = '#') Then
      PmText(Hps, Rc[3], 16, 12 + K * PmChH, Copy(TdL[K], 2, 89), CLR_DARKBLUE, CLR_PALEGRAY)
     Else
      PmText(Hps, Rc[3], 16, 12 + K * PmChH, TdL[K], CLR_PMBLACK, CLR_PALEGRAY);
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
 TdN := 0;
End;

Procedure TdAdd(S : String);
Begin
 If TdN > 27 Then Exit;
 TdL[TdN] := S;
 Inc(TdN);
End;

Procedure TdShow(Title : String);
Var W, H, K, L, Fr, Cl, Bt : LongInt;
Begin
 If OsClient = 0 Then Exit;
 If Not TdClsDone Then
 Begin
  TdClsDone := True;
  Dummy := WinRegisterClass(OsHab, OsZ('FLIGHTTX'), LongInt(@TdProc), 0, 0);
 End;
 L := Length(Title) + 6;
 For K := 0 To TdN - 1 Do If Length(TdL[K]) > L Then L := Length(TdL[K]);
 W := L * PmChW + 32;
 If W < 320 Then W := 320;
 If W > 620 Then W := 620;
 H := TdN * PmChH + 24 + 44;
 DlgEnter;
 Fr := PmOpenBox('FLIGHTTX', Title, W, H, Cl);
 If Fr <> 0 Then
 Begin
  Bt := WinCreateWindow(Cl, WC_BUTTON, OsZ('OK'), WS_VISIBLE Or WS_TABSTOP Or BS_PUSHBUTTON Or BS_DEFAULT,
    (W - 88) Div 2, 10, 88, 26, Cl, HWND_TOP, ID_POK, 0, 0);
  Dummy := PmModal(Fr, Bt);
 End;
 DlgLeave;
End;

{ touche de PM (WM_CHAR) -> code de la version DOS : caractere = Ord,
  touche etendue = 256 + code de balayage du BIOS ; -1 : touche laissee
  a PM (Alt + lettre pour les menus, F10...) }
Function KeyCode(Mp1, Mp2 : LongInt) : LongInt;
Var Fl, Ch, Vk, K : LongInt;
Begin
 KeyCode := -1;
 Fl := Lo16(Mp1); Ch := Lo16(Mp2) And 255; Vk := Hi16(Mp2);
 If (Fl And KC_KEYUP) <> 0 Then Exit;
 If (Fl And KC_ALT) <> 0 Then Exit;
 K := -1;
 If (Fl And KC_VIRTUALKEY) <> 0 Then
 Begin
  Case Vk Of
   VK_ESC : K := 27;
   VK_NEWLINE, VK_ENTER : K := 13;
   VK_BACKSPACE : K := 8;
   VK_TAB : K := 9;
   VK_SPACE : K := 32;
   VK_UP : K := 256 + 72;
   VK_DOWN : K := 256 + 80;
   VK_LEFT : K := 256 + 75;
   VK_RIGHT : K := 256 + 77;
   VK_HOME : K := 256 + 71;
   VK_END : K := 256 + 79;
   VK_PAGEUP : K := 256 + 73;
   VK_PAGEDOWN : K := 256 + 81;
   VK_F1 : K := 256 + 59;
  End;
 End;
 If (K < 0) And ((Fl And KC_CHAR) <> 0) And (Ch > 0) And ((Fl And KC_CTRL) = 0) Then K := Ch;
 KeyCode := K;
End;

{ --- son : MDM.DLL chargee a la demande (alarme de decrochage, comme le
  Sound(880) de la version DOS) --- }

Const
 SND_RATE = 11025;
 HORN_LEN = 2200;                            { 0,2 seconde }

Var
 MdmFn : LongInt;
 HornBuf : Array[0..HORN_LEN - 1] Of Byte;
 SoundEnabled : Boolean;

Procedure MdmInit;
Var H, I, V : LongInt;
Begin
 MdmFn := 0; H := 0;
 { 880 Hz : onde carree adoucie, enveloppe aux extremites }
 For I := 0 To HORN_LEN - 1 Do
 Begin
  If ((I * 880 * 2) Div SND_RATE) Mod 2 = 0 Then V := 40 Else V := -40;
  If I < 200 Then V := V * I Div 200;
  If I > HORN_LEN - 200 Then V := V * (HORN_LEN - I) Div 200;
  HornBuf[I] := 128 + V;
 End;
 If DosLoadModule(LongInt(@FailBuf), 64, OsZ('MDM'), LongInt(@H)) <> 0 Then Exit;
 If DosQueryProcAddr(H, 0, OsZ('MDMPLAY'), LongInt(@MdmFn)) <> 0 Then MdmFn := 0;
End;

{ appel de MDMPLAY par son adresse (DLL chargee a la demande) }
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

{ Sound / NoSound de Crt : un coup de klaxon de decrochage a chaque
  Sound (la version DOS alterne Sound et NoSound toutes les 4 images) }
Procedure Sound(Hz : Word);
Begin
 If Not SoundEnabled Then Exit;
 If MdmFn <> 0 Then Dummy := MdmPlay(LongInt(@HornBuf), HORN_LEN, SND_RATE, 8, 1)
 Else Dummy := WinAlarm(HWND_DESKTOP, 0);
End;

Procedure NoSound;
Begin
End;
{ Fenetre graphique relative a l'origine virtuelle }
Procedure SetVV(X1,Y1,X2,Y2:Integer);
Begin
 SetViewPort(VOX+X1,VOY+Y1,VOX+X2,VOY+Y2,True);
End;

{ Ecran virtuel 640x480 centre : menus, aide, liste des avions }
Procedure CtxMenu;
Begin
 VOX:=(ScrW-640)div 2;
 VOY:=(ScrH-480)div 2;
 SetVV(0,0,639,479);
End;

{ Tableau de bord : colle en bas de l'ecran, centre }
Procedure CtxPanel;
Begin
 VOX:=(ScrW-640)div 2;
 VOY:=ScrH-480;
 SetVV(0,0,639,479);
End;

{ Messages superposes a la vue 3D }
Procedure CtxOverlay;
Begin
 VOX:=(ScrW-640)div 2;
 VOY:=0;
 If ViewH<480 Then SetVV(0,0,639,ViewH-1) Else SetVV(0,0,639,479);
End;

Procedure ClearScreenAll;
Begin
 SetViewPort(0,0,ScrW-1,ScrH-1,True);
 SetFillStyle(SolidFill,Black);
 Bar(0,0,ScrW-1,ScrH-1);
End;

{ ------------------------------------------------------------------ }
{ Utilitaires                                                        }
{ ------------------------------------------------------------------ }

Function IntStr(N:LongInt):String;
Var
 S:String;
Begin
 Str(N,S);
 IntStr:=S;
End;

Function RealStr(R:Real;D:Integer):String;
Var
 S:String;
Begin
 Str(R:0:D,S);
 RealStr:=S;
End;

Function PadL(S:String;W:Integer):String;
Begin
 While Length(S)<W do S:=' '+S;
 PadL:=S;
End;

Function PadZ(N:LongInt;W:Integer):String;
Var
 S:String;
Begin
 Str(N,S);
 While Length(S)<W do S:='0'+S;
 PadZ:=S;
End;

Function UpStr(S:String):String;
Var
 I:Integer;
Begin
 For I:=1 to Length(S) do S[I]:=UpCase(S[I]);
 UpStr:=S;
End;

Function MinR(A,B:Real):Real;
Begin
 If A<B Then MinR:=A Else MinR:=B;
End;

Function MaxR(A,B:Real):Real;
Begin
 If A>B Then MaxR:=A Else MaxR:=B;
End;

Function Clamp(X,A,B:Real):Real;
Begin
 If X<A Then Clamp:=A Else If X>B Then Clamp:=B Else Clamp:=X;
End;

Function Sgn(X:Real):Real;
Begin
 If X<0.0 Then Sgn:=-1.0 Else Sgn:=1.0;
End;

Function ArcSin(X:Real):Real;
Begin
 If X>=1.0 Then ArcSin:=Pi/2.0 Else
 If X<=-1.0 Then ArcSin:=-Pi/2.0
            Else ArcSin:=ArcTan(X/Sqrt(1.0-X*X));
End;

Function ATan2(Y,X:Real):Real;
Begin
 If X>0.0 Then ATan2:=ArcTan(Y/X) Else
 If X<0.0 Then Begin
  If Y>=0.0 Then ATan2:=ArcTan(Y/X)+Pi
            Else ATan2:=ArcTan(Y/X)-Pi;
 End
  Else Begin
   If Y>0.0 Then ATan2:=Pi/2.0 Else
   If Y<0.0 Then ATan2:=-Pi/2.0
            Else ATan2:=0.0;
  End;
End;

Function Tan(X:Real):Real;
Begin
 Tan:=Sin(X)/Cos(X);
End;

Function WrapPi(A:Real):Real;
Begin
 While A>Pi do A:=A-2.0*Pi;
 While A<-Pi do A:=A+2.0*Pi;
 WrapPi:=A;
End;

Function RandR:Real;
Begin
 RandR:=Random(10000)/10000.0;
End;

Function NowSec:Real;
Var
 H,M,S,S100:Word;
Begin
 GetTime(H,M,S,S100);
 NowSec:=H*3600.0+M*60.0+S+S100/100.0;
End;

{ Densite de l'air (atmosphere standard) }
Function Density(H:Real):Real;
Begin
 If H<0.0 Then H:=0.0;
 If H>20000.0 Then H:=20000.0;
 Density:=1.225*Exp(4.2559*Ln(1.0-2.25577E-5*H));
End;

Function SoundSpeed(H:Real):Real;
Var
 T:Real;
Begin
 If H<0.0 Then H:=0.0;
 If H>11000.0 Then H:=11000.0;
 T:=288.15-0.0065*H;
 SoundSpeed:=340.29*Sqrt(T/288.15);
End;

Function DarkOf(C:Integer):Integer;
Begin
 Case C of
  15:DarkOf:=7;   7:DarkOf:=8;    14:DarkOf:=6;   6:DarkOf:=8;
  12:DarkOf:=4;   4:DarkOf:=8;    11:DarkOf:=3;   3:DarkOf:=1;
  10:DarkOf:=2;   2:DarkOf:=8;    9:DarkOf:=1;    8:DarkOf:=0;
  13:DarkOf:=5;   5:DarkOf:=8;    1:DarkOf:=0;
  Else DarkOf:=0;
 End;
End;

{ ------------------------------------------------------------------ }
{ Traduction                                                         }
{ ------------------------------------------------------------------ }


{ Decode les accents ecrits '~x' en caracteres CP437 }
Function Accent(C:Char):Char;
Begin
 Case C of
  'e':Accent:=#130;  'g':Accent:=#138;  'h':Accent:=#136;
  'a':Accent:=#133;  'b':Accent:=#131;  'c':Accent:=#135;
  'o':Accent:=#147;  'i':Accent:=#140;  'j':Accent:=#139;
  'u':Accent:=#150;  'v':Accent:=#151;  'k':Accent:=#137;
  'E':Accent:=#144;  'U':Accent:=#129;  'O':Accent:=#148;
  'A':Accent:=#132;  'S':Accent:=#225;  'n':Accent:=#164;
  '1':Accent:=#160;  '2':Accent:=#161;  '3':Accent:=#162;
  '4':Accent:=#163;  '?':Accent:=#168;  '!':Accent:=#173;
  'D':Accent:=#154;  'P':Accent:=#153;  'Q':Accent:=#142;
  'd':Accent:=#248;  'I':Accent:=#141;
  'w':Accent:=#134;  'W':Accent:=#143;  'y':Accent:=#145;
  'Y':Accent:=#146;  'z':Accent:=#155;  'Z':Accent:=#157;
  'C':Accent:=#128;
  Else Accent:=C;
 End;
End;

Function Tr(Id:Integer):String;
Var
 S,R:String;
 I:Integer;
Begin
 S:=Msgs[Id][Lang];
 R:='';
 I:=1;
 While I<=Length(S) do Begin
  If(S[I]='~')and(I<Length(S))Then Begin
   Inc(I);
   R:=R+Accent(S[I]);
  End
   Else
  R:=R+S[I];
  Inc(I);
 End;
 Tr:=R;
End;

Procedure DetectLanguage;
Var
 S,L:String;
 I:Integer;
Begin
 S:=UpStr(GetEnv('LANGUAGE'));
 L:='';
 I:=1;
 While(I<=Length(S))and(S[I]>='A')and(S[I]<='Z')do Begin
  L:=L+S[I];
  Inc(I);
 End;
 Lang:=0;
 If(L='EN')or(L='ENG')Then Lang:=1 Else
 If(L='GR')or(L='DE')or(L='GER')Then Lang:=2 Else
 If(L='SP')or(L='ES')or(L='SPA')Then Lang:=3 Else
 If(L='IT')or(L='ITA')Then Lang:=4 Else
 If(L='ALB')or(L='SQ')or(L='SQI')Then Lang:=5 Else
 If(L='PT')or(L='PRT')or(L='POR')Then Lang:=6 Else
 If(L='SE')or(L='SV')or(L='SWE')Then Lang:=7 Else
 If(L='DK')or(L='DA')or(L='DAN')Then Lang:=8 Else
 If(L='JP')or(L='JA')or(L='JPN')Then Lang:=9;
End;

{ ------------------------------------------------------------------ }
{ Mathematiques vectorielles                                         }
{ ------------------------------------------------------------------ }

Function Dot(Const A,B:TVec):Real;
Begin
 Dot:=A.X*B.X+A.Y*B.Y+A.Z*B.Z;
End;

Procedure VSet(Var A:TVec;X,Y,Z:Real);
Begin
 A.X:=X; A.Y:=Y; A.Z:=Z;
End;

Procedure VNormalize(Var A:TVec);
Var
 L:Real;
Begin
 L:=Sqrt(A.X*A.X+A.Y*A.Y+A.Z*A.Z);
 If L>1E-9 Then Begin
  A.X:=A.X/L; A.Y:=A.Y/L; A.Z:=A.Z/L;
 End;
End;

Procedure VCross(Const A,B:TVec;Var C:TVec);
Var
 T:TVec;
Begin
 T.X:=A.Y*B.Z-A.Z*B.Y;
 T.Y:=A.Z*B.X-A.X*B.Z;
 T.Z:=A.X*B.Y-A.Y*B.X;
 C:=T;
End;

Procedure Orthonormalize(Var F,R,U:TVec);
Var
 D:Real;
Begin
 VNormalize(F);
 D:=Dot(R,F);
 R.X:=R.X-D*F.X; R.Y:=R.Y-D*F.Y; R.Z:=R.Z-D*F.Z;
 VNormalize(R);
 VCross(R,F,U);
End;

{ Axes de l'avion a partir du cap, de l'assiette et de l'inclinaison }
Procedure EulerToAxes(Psi,Th,Ph:Real;Var F,R,U:TVec);
Var
 SP,CP,ST,CT,SR,CR:Real;
 R0,U0:TVec;
Begin
 SP:=Sin(Psi); CP:=Cos(Psi);
 ST:=Sin(Th);  CT:=Cos(Th);
 SR:=Sin(Ph);  CR:=Cos(Ph);
 F.X:=SP*CT; F.Y:=CP*CT; F.Z:=ST;
 R0.X:=CP; R0.Y:=-SP; R0.Z:=0.0;
 VCross(R0,F,U0);
 R.X:=R0.X*CR-U0.X*SR;
 R.Y:=R0.Y*CR-U0.Y*SR;
 R.Z:=R0.Z*CR-U0.Z*SR;
 U.X:=U0.X*CR+R0.X*SR;
 U.Y:=U0.Y*CR+R0.Y*SR;
 U.Z:=U0.Z*CR+R0.Z*SR;
End;

Procedure AxesToEuler(Const F,R,U:TVec;Var Psi,Th,Ph:Real);
Begin
 Psi:=ATan2(F.X,F.Y);
 Th:=ArcSin(F.Z);
 Ph:=ATan2(-R.Z,U.Z);
End;

{ Cap en degres (0..359) }
Function HeadingDeg(Const F:TVec):Real;
Var
 H:Real;
Begin
 H:=ATan2(F.X,F.Y)*180.0/Pi;
 If H<0.0 Then H:=H+360.0;
 HeadingDeg:=H;
End;

{ ------------------------------------------------------------------ }
{ Description des avions                                             }
{ ------------------------------------------------------------------ }

Procedure InitSpecs;
Begin
 FillChar(Specs,SizeOf(Specs),0);

 With Specs[0] Do Begin
  Name:='Cessna 172 Skyhawk';
  Id:='C172'; Cat:='P'; NEng:=1; Wings:=1; HighWing:=True; Year:=1956;
  MTow:=1100.0; VMaxKmh:=226.0; WaveK:=0.5; GroundFx:=0.12; VSScale:=2000;
  Desc:='Avion de tourisme quadriplace (modele integre)';
  Jet:=False; Retract:=False; HasFlaps:=True;
  Empty:=830.0; FuelCap:=130.0; FuelFrac:=1.0; FuelFlow:=0.0075;
  S:=16.2; CD0:=0.031; K:=0.055; CLa:=4.8; Alpha0:=-0.05; NegK:=0.7;
  CLmax:=1.55; CLmaxF:=2.1; CDFlap:=0.05; CDGear:=0.0; McritW:=0.6;
  Pwr:=110000.0; Tstat:=2400.0; SpoolT:=0.6; MachK:=0.0;
  PMax:=0.8; Kq:=0.55; Ks:=2.2; Kw:=1.6; Krud:=0.35;
  AlphaTrim:=0.05; Vref:=35.0;
  NLim:=3.8; CrashVS:=5.0; MaxBank:=0.35; TailAng:=0.22; BrakeMu:=0.45;
  GearH:=1.1; EyeF:=0.3; EyeU:=0.8;
  Vne:=84.0; VsMax:=4.0; VDial:=200;
  Len:=8.3; Span:=11.0; Col1:=White; Col2:=Red;
 End;

 With Specs[1] Do Begin
  Name:='Pitts Special S-2B';
  Id:='S2B'; Cat:='P'; NEng:=1; Wings:=2; Year:=1983;
  MTow:=615.0; VMaxKmh:=250.0; WaveK:=0.5; GroundFx:=0.12; VSScale:=2000;
  Desc:='Biplan acrobatique (modele integre)';
  Jet:=False; Retract:=False; HasFlaps:=False;
  Empty:=560.0; FuelCap:=55.0; FuelFrac:=1.0; FuelFlow:=0.011;
  S:=11.5; CD0:=0.045; K:=0.075; CLa:=4.3; Alpha0:=0.0; NegK:=1.0;
  CLmax:=1.5; CLmaxF:=1.5; CDFlap:=0.0; CDGear:=0.0; McritW:=0.6;
  Pwr:=150000.0; Tstat:=3300.0; SpoolT:=0.4; MachK:=0.0;
  PMax:=3.5; Kq:=1.0; Ks:=3.0; Kw:=2.0; Krud:=0.5;
  AlphaTrim:=0.06; Vref:=40.0;
  NLim:=6.0; CrashVS:=4.5; MaxBank:=0.3; TailAng:=0.25; BrakeMu:=0.4;
  GearH:=1.0; EyeF:=0.2; EyeU:=0.8;
  Vne:=90.0; VsMax:=6.0; VDial:=220;
  Len:=6.1; Span:=6.1; Col1:=Yellow; Col2:=Red;
 End;

 With Specs[2] Do Begin
  Name:='Learjet 45';
  Id:='LJ45'; Cat:='J'; NEng:=2; Wings:=1; Sweep:=13.0; Year:=1998;
  MTow:=9300.0; VMaxKmh:=860.0; WaveK:=0.5; GroundFx:=0.12; VSScale:=2000;
  Desc:='Avion d''affaires a reaction (modele integre)';
  Jet:=True; Retract:=True; HasFlaps:=True;
  Empty:=6500.0; FuelCap:=2400.0; FuelFrac:=0.7; FuelFlow:=0.6;
  S:=29.1; CD0:=0.022; K:=0.05; CLa:=4.8; Alpha0:=-0.04; NegK:=0.6;
  CLmax:=1.5; CLmaxF:=2.2; CDFlap:=0.05; CDGear:=0.02; McritW:=0.77;
  Pwr:=0.0; Tstat:=30000.0; SpoolT:=2.0; MachK:=0.55;
  PMax:=0.8; Kq:=0.5; Ks:=2.0; Kw:=1.2; Krud:=0.3;
  AlphaTrim:=0.05; Vref:=60.0;
  NLim:=3.2; CrashVS:=4.0; MaxBank:=0.3; TailAng:=0.2; BrakeMu:=0.5;
  GearH:=1.7; EyeF:=5.0; EyeU:=0.9;
  Vne:=157.0; VsMax:=12.0; VDial:=400;
  Len:=17.7; Span:=14.5; Col1:=White; Col2:=Blue;
 End;

 With Specs[3] Do Begin
  Name:='Boeing 737-800';
  Id:='B738'; Cat:='J'; NEng:=2; Wings:=1; Sweep:=25.0; Year:=1998;
  MTow:=79000.0; VMaxKmh:=870.0; WaveK:=0.5; GroundFx:=0.12; VSScale:=2000;
  Desc:='Avion de ligne bireacteur (modele integre)';
  Jet:=True; Retract:=True; HasFlaps:=True;
  Empty:=52000.0; FuelCap:=20000.0; FuelFrac:=0.5; FuelFlow:=1.4;
  S:=125.0; CD0:=0.024; K:=0.04; CLa:=5.2; Alpha0:=-0.04; NegK:=0.6;
  CLmax:=1.6; CLmaxF:=2.5; CDFlap:=0.07; CDGear:=0.025; McritW:=0.78;
  Pwr:=0.0; Tstat:=240000.0; SpoolT:=3.0; MachK:=0.55;
  PMax:=0.35; Kq:=0.35; Ks:=1.6; Kw:=1.0; Krud:=0.15;
  AlphaTrim:=0.05; Vref:=80.0;
  NLim:=2.5; CrashVS:=3.8; MaxBank:=0.2; TailAng:=0.18; BrakeMu:=0.5;
  GearH:=3.4; EyeF:=14.0; EyeU:=1.2;
  Vne:=180.0; VsMax:=13.0; VDial:=400;
  Len:=39.5; Span:=35.8; Col1:=White; Col2:=LightBlue;
 End;
End;

{ ------------------------------------------------------------------ }
{ Fiches d'avions : C:\FLIGHT\*.FLT                                 }
{ ------------------------------------------------------------------ }

Function ValR(Const S:String):Real;
Var
 R:Real;
 E:Integer;
Begin
 Val(S,R,E);
 If E<>0 Then R:=0.0;
 ValR:=R;
End;

{ Affecte une cle NOM=VALEUR d'une fiche a la description de l'avion }
Procedure ApplyKey(Var Sp:TSpec;Const K,V:String);
Var
 R:Real;
 N:Integer;
Begin
 R:=ValR(V);
 N:=Round(R);
 If K='NAME' Then Sp.Name:=Copy(V,1,40) Else
 If K='DESC' Then Sp.Desc:=Copy(V,1,110) Else
 If K='MODEL' Then Sp.Id:=Copy(V,1,10) Else
 If K='CAT' Then Begin If V<>'' Then Sp.Cat:=V[1]; End Else
 If K='ENGINES' Then Sp.NEng:=N Else
 If K='YEAR' Then Sp.Year:=N Else
 If K='MTOW' Then Sp.MTow:=R Else
 If K='VMAXKMH' Then Sp.VMaxKmh:=R Else
 If K='RETRACT' Then Sp.Retract:=(N<>0) Else
 If K='FLAPS' Then Sp.HasFlaps:=(N<>0) Else
 If K='FLOAT' Then Sp.Float:=(N<>0) Else
 If K='AMPH' Then Sp.Amph:=(N<>0) Else
 If K='WINGS' Then Sp.Wings:=N Else
 If K='SWEEP' Then Sp.Sweep:=R Else
 If K='DELTA' Then Sp.Delta:=(N<>0) Else
 If K='HIGHWING' Then Sp.HighWing:=(N<>0) Else
 If K='LEN' Then Sp.Len:=R Else
 If K='SPAN' Then Sp.Span:=R Else
 If K='S' Then Sp.S:=R Else
 If K='EMPTY' Then Sp.Empty:=R Else
 If K='FUELCAP' Then Sp.FuelCap:=R Else
 If K='FUELFRAC' Then Sp.FuelFrac:=R Else
 If K='FUELFLOW' Then Sp.FuelFlow:=R Else
 If K='CD0' Then Sp.CD0:=R Else
 If K='K' Then Sp.K:=R Else
 If K='CLA' Then Sp.CLa:=R Else
 If K='ALPHA0' Then Sp.Alpha0:=R Else
 If K='NEGK' Then Sp.NegK:=R Else
 If K='CLMAX' Then Sp.CLmax:=R Else
 If K='CLMAXF' Then Sp.CLmaxF:=R Else
 If K='CDFLAP' Then Sp.CDFlap:=R Else
 If K='CDGEAR' Then Sp.CDGear:=R Else
 If K='MCRIT' Then Sp.McritW:=R Else
 If K='WAVEK' Then Sp.WaveK:=R Else
 If K='GEFX' Then Sp.GroundFx:=R Else
 If K='PWR' Then Sp.Pwr:=R Else
 If K='TSTAT' Then Sp.Tstat:=R Else
 If K='SPOOLT' Then Sp.SpoolT:=R Else
 If K='MACHK' Then Sp.MachK:=R Else
 If K='AB' Then Sp.Ab:=(N<>0) Else
 If K='CRITALT' Then Sp.CritAlt:=R Else
 If K='BOOST' Then Sp.Boost:=R Else
 If K='BOOSTV' Then Sp.BoostV:=R Else
 If K='TOW' Then Sp.Tow:=(N<>0) Else
 If K='PMAX' Then Sp.PMax:=R Else
 If K='KQ' Then Sp.Kq:=R Else
 If K='KS' Then Sp.Ks:=R Else
 If K='KW' Then Sp.Kw:=R Else
 If K='KRUD' Then Sp.Krud:=R Else
 If K='ATRIM' Then Sp.AlphaTrim:=R Else
 If K='VREF' Then Sp.Vref:=R Else
 If K='NLIM' Then Sp.NLim:=R Else
 If K='CRASHVS' Then Sp.CrashVS:=R Else
 If K='MAXBANK' Then Sp.MaxBank:=R Else
 If K='TAILANG' Then Sp.TailAng:=R Else
 If K='BRAKEMU' Then Sp.BrakeMu:=R Else
 If K='GEARH' Then Sp.GearH:=R Else
 If K='EYEF' Then Sp.EyeF:=R Else
 If K='EYEU' Then Sp.EyeU:=R Else
 If K='VNE' Then Sp.Vne:=R Else
 If K='VSMAX' Then Sp.VsMax:=R Else
 If K='VDIAL' Then Sp.VDial:=N Else
 If K='VSSCALE' Then Sp.VSScale:=N Else
 If K='COL1' Then Sp.Col1:=N Else
 If K='COL2' Then Sp.Col2:=N;
End;

{ Lit une fiche .FLT ; retourne False si le fichier est introuvable }
Function LoadSpecFile(Const Id:String;Var Sp:TSpec):Boolean;
Var
 T:Text;
 L,K,V:String;
 P:Integer;
Begin
 LoadSpecFile:=False;
 FillChar(Sp,SizeOf(Sp),0);
 Sp.Id:=Id;
 Sp.Cat:='P';
 Sp.Wings:=1;
 Sp.NEng:=1;
 Sp.WaveK:=0.5;
 Sp.VSScale:=2000;
 Assign(T,AcDir+Id+'.FLT');
 {$I-}
 Reset(T);
 {$I+}
 If IOResult<>0 Then Exit;
 While Not Eof(T) do Begin
  ReadLn(T,L);
  P:=Pos('=',L);
  If(P>1)and(L[1]<>'#')Then Begin
   K:=Copy(L,1,P-1);
   V:=Copy(L,P+1,Length(L)-P);
   While(Length(V)>0)and(V[Length(V)]<=' ')do Dec(V[0]);
   ApplyKey(Sp,K,V);
  End;
 End;
 Close(T);
 Sp.Jet:=Sp.Cat in['J','A','R','U'];
 If Sp.SpoolT<0.1 Then Sp.SpoolT:=0.5;
 If Sp.S<1.0 Then Sp.S:=1.0;
 If Sp.Vref<1.0 Then Sp.Vref:=1.0;
 LoadSpecFile:=True;
End;

Procedure SortAc(N:Integer);
Var
 I,J:Integer;
 T:String[12];
Begin
 For I:=1 to N-1 do Begin
  T:=AcFile[I];
  J:=I-1;
  While(J>=0)and(AcFile[J]>T)do Begin
   AcFile[J+1]:=AcFile[J];
   Dec(J);
  End;
  AcFile[J+1]:=T;
 End;
End;

{ Cherche les fiches dans un repertoire ; retourne le nombre trouve }
Function ScanDir(Const Dir:String):Integer;
Var
 SR:SearchRec;
 N,P:Integer;
 S:String;
Begin
 N:=0;
 FindFirst(Dir+'*.FLT',AnyFile,SR);
 While(DosError=0)and(N<MAX_AC)do Begin
  S:=SR.Name;
  P:=Pos('.',S);
  If P>1 Then Begin
   AcFile[N]:=UpStr(Copy(S,1,P-1));
   Inc(N);
  End;
  FindNext(SR);
 End;
 ScanDir:=N;
End;

{ Construit la liste des avions : C:\FLIGHT (OS2-Zero), sinon avions
  integres ; les modeles 3D sont les .VSP de C:\OPENVSP }
Procedure ScanAircraft;
Var
 D:DirStr;
 Nm:NameStr;
 Ex:ExtStr;
 Base,Drv:String;
 I,N:Integer;
Begin
 FSplit(ParamStr(0),D,Nm,Ex);
 Drv:=ParamStr(0);
 If(Length(Drv)>=2)and(Drv[2]=':')Then Drv:=Copy(Drv,1,2) Else Drv:='C:';
 N:=0;
 For I:=0 to 2 do Begin
  Case I of
   0:Base:=Drv+'\FLIGHT\';
   1:Base:=D+'FLIGHT\';
   Else Base:='FLIGHT\';
  End;
  If N=0 Then Begin
   N:=ScanDir(Base);
   If N>0 Then AcDir:=Base;
  End;
 End;
 If N=0 Then Begin
  For I:=0 to NB_PLANE-1 do AcFile[I]:='*'+Chr(48+I);
  N:=NB_PLANE;
  AcDir:='';
  VspDir:='';
 End
  Else Begin
   SortAc(N);
   VspDir:=Drv+'\OPENVSP\';
  End;
 NAc:=N;
End;

{ Charge l'avion numero I de la liste dans l'emplacement SLOT_CUR }
Procedure LoadAircraft(I:Integer);
Begin
 If(I<0)or(I>=NAc)Then I:=0;
 If AcFile[I][1]='*' Then Specs[SLOT_CUR]:=Specs[Ord(AcFile[I][2])-48]
 Else If Not LoadSpecFile(AcFile[I],Specs[SLOT_CUR])Then
  Specs[SLOT_CUR]:=Specs[0];
End;

{ ------------------------------------------------------------------ }
{ Le monde : aeroports, relief, villes, lacs, nuages                 }
{ ------------------------------------------------------------------ }

Procedure SetAirport(I:Integer;Const N,C:String;PX,PY:Real;AxX:Boolean;
                     PLen,PWid:Real);
Begin
 Aps[I].Name:=N; Aps[I].Code:=C; Aps[I].X:=PX; Aps[I].Y:=PY;
 Aps[I].AxisX:=AxX; Aps[I].Len:=PLen; Aps[I].Wid:=PWid;
End;

Procedure AddBld(PX,PY,PW,PD,PZ0,PH:Real;PCol,PRoof:Integer);
Begin
 If NBld>=MAX_BLD Then Exit;
 Blds[NBld].X:=PX; Blds[NBld].Y:=PY;
 Blds[NBld].W:=PW; Blds[NBld].D:=PD;
 Blds[NBld].Z0:=PZ0; Blds[NBld].H:=PH;
 Blds[NBld].Col:=PCol; Blds[NBld].Roof:=PRoof;
 Inc(NBld);
End;

{ Ajoute un batiment dans le repere de la piste (A=long, B=lateral) }
Procedure AddBldLocal(I:Integer;A,B,WA,WB,Z0,H:Real;Col,Roof:Integer);
Begin
 If Aps[I].AxisX Then
  AddBld(Aps[I].X+A,Aps[I].Y+B,WA,WB,Z0,H,Col,Roof)
 Else
  AddBld(Aps[I].X+B,Aps[I].Y+A,WB,WA,Z0,H,Col,Roof);
End;

{ Coordonnees locales par rapport au centre de la piste }
Procedure AirportLocal(I:Integer;X,Y:Real;Var A,B:Real);
Begin
 If Aps[I].AxisX Then Begin
  A:=X-Aps[I].X; B:=Y-Aps[I].Y;
 End
  Else
 Begin
  A:=Y-Aps[I].Y; B:=X-Aps[I].X;
 End;
End;

{ Seuil de piste : E=0 premiere extremite, E=1 seconde extremite }
Procedure RunwayEnd(I,E:Integer;Var RX,RY,Hdg:Real);
Var
 HL:Real;
Begin
 HL:=Aps[I].Len/2.0;
 If Aps[I].AxisX Then Begin
  RY:=Aps[I].Y;
  If E=0 Then Begin RX:=Aps[I].X-HL; Hdg:=90.0; End
         Else Begin RX:=Aps[I].X+HL; Hdg:=270.0; End;
 End
  Else
 Begin
  RX:=Aps[I].X;
  If E=0 Then Begin RY:=Aps[I].Y-HL; Hdg:=0.0; End
         Else Begin RY:=Aps[I].Y+HL; Hdg:=180.0; End;
 End;
End;

{ Surface en dur (piste, bretelles et aire de stationnement) ? }
Function OnPaved(X,Y:Real):Boolean;
Var
 I:Integer;
 A,B:Real;
Begin
 OnPaved:=False;
 For I:=0 to NB_AIRPORT-1 do Begin
  AirportLocal(I,X,Y,A,B);
  If(Abs(A)<=Aps[I].Len/2.0+60.0)and(Abs(B)<=Aps[I].Wid/2.0+4.0)Then
   OnPaved:=True;
  If(Abs(A)<=300.0)and(B>=50.0)and(B<=160.0)Then OnPaved:=True;
  If(Abs(A-120.0)<=12.0)and(B>=0.0)and(B<=160.0)Then OnPaved:=True;
 End;
End;

{ Sur la piste proprement dite ? }
Function OnRunway(X,Y:Real;Var Ap:Integer):Boolean;
Var
 I:Integer;
 A,B:Real;
Begin
 OnRunway:=False;
 Ap:=-1;
 For I:=0 to NB_AIRPORT-1 do Begin
  AirportLocal(I,X,Y,A,B);
  If(Abs(A)<=Aps[I].Len/2.0)and(Abs(B)<=Aps[I].Wid/2.0)Then Begin
   OnRunway:=True;
   Ap:=I;
  End;
 End;
End;

Function TerrainH(X,Y:Real):Real;
Var
 I:Integer;
 D,H,Best:Real;
Begin
 Best:=0.0;
 For I:=0 to MAX_MTN-1 do Begin
  D:=Sqrt(Sqr(X-Mtns[I].X)+Sqr(Y-Mtns[I].Y));
  If D<Mtns[I].R Then Begin
   H:=Mtns[I].H*(1.0-D/Mtns[I].R);
   If H>Best Then Best:=H;
  End;
 End;
 TerrainH:=Best;
End;

Function InLake(X,Y:Real):Boolean;
Var
 I:Integer;
Begin
 InLake:=False;
 For I:=0 to MAX_LAKE-1 do
  If Sqr((X-Lakes[I].X)/Lakes[I].RX)+Sqr((Y-Lakes[I].Y)/Lakes[I].RY)<1.0 Then
   InLake:=True;
End;

Procedure SetMtn(I:Integer;X,Y,R,H:Real);
Begin
 Mtns[I].X:=X; Mtns[I].Y:=Y; Mtns[I].R:=R; Mtns[I].H:=H;
End;

Procedure SetLake(I:Integer;X,Y,RX,RY:Real);
Begin
 Lakes[I].X:=X; Lakes[I].Y:=Y; Lakes[I].RX:=RX; Lakes[I].RY:=RY;
End;

Procedure AddTown(CX,CY,Rad:Real;Count:Integer;MaxH:Real);
Var
 I:Integer;
 A,D,X,Y,H,W,Dp:Real;
 C,R:Integer;
Begin
 For I:=1 to Count do Begin
  A:=RandR*2.0*Pi;
  D:=RandR*Rad;
  X:=CX+Cos(A)*D;
  Y:=CY+Sin(A)*D;
  H:=MaxH*(1.0-D/Rad)*(0.3+RandR*0.7)+8.0;
  W:=18.0+RandR*40.0;
  Dp:=18.0+RandR*40.0;
  Case Random(6) of
   0:C:=LightGray;
   1:C:=White;
   2:C:=Brown;
   3:C:=LightRed;
   4:C:=Cyan;
  Else C:=DarkGray;
  End;
  If Random(2)=0 Then R:=DarkGray Else R:=LightGray;
  AddBld(X,Y,W,Dp,0.0,H,C,R);
 End;
End;

Procedure InitAirportBuildings;
Var
 I:Integer;
Begin
 For I:=0 to NB_AIRPORT-1 do Begin
  { terminal }
  AddBldLocal(I,0.0,150.0,170.0,36.0,0.0,14.0,LightGray,DarkGray);
  { tour de controle : fut puis cabine }
  AddBldLocal(I,120.0,175.0,12.0,12.0,0.0,34.0,White,LightGray);
  AddBldLocal(I,120.0,175.0,20.0,20.0,34.0,7.0,Cyan,DarkGray);
  { hangars }
  AddBldLocal(I,-220.0,150.0,80.0,50.0,0.0,16.0,Brown,LightGray);
  If I<2 Then
   AddBldLocal(I,-130.0,150.0,60.0,45.0,0.0,14.0,LightRed,DarkGray);
 End;
End;

Procedure InitWorld;
Var
 I:Integer;
 A,E:Real;
Begin
 RandSeed:=4242;
 SetAirport(0,'Gladir Intl','GLAD',0.0,0.0,True,4000.0,45.0);
 SetAirport(1,'Mont-Blanc','MBLC',30000.0,40000.0,False,3200.0,45.0);
 SetAirport(2,'Port-Neuf','PNEF',-40000.0,25000.0,True,1800.0,30.0);
 SetAirport(3,'Val-Vert','VVRT',15000.0,-45000.0,False,1200.0,25.0);

 SetMtn(0,-20000.0,-30000.0,9000.0,2600.0);
 SetMtn(1,50000.0,10000.0,8000.0,2200.0);
 SetMtn(2,-60000.0,-20000.0,12000.0,3200.0);
 SetMtn(3,25000.0,5000.0,5000.0,1700.0);
 SetMtn(4,-30000.0,60000.0,7000.0,2000.0);
 SetMtn(5,60000.0,-40000.0,10000.0,2800.0);
 SetMtn(6,-10000.0,55000.0,6000.0,1800.0);
 SetMtn(7,45000.0,70000.0,7000.0,2100.0);
 SetMtn(8,-70000.0,50000.0,9000.0,2500.0);
 SetMtn(9,5000.0,-60000.0,8000.0,2300.0);

 SetLake(0,13000.0,9000.0,6500.0,2500.0);
 SetLake(1,-30000.0,5000.0,5000.0,3000.0);
 SetLake(2,40000.0,-20000.0,6000.0,3500.0);

 NBld:=0;
 InitAirportBuildings;
 AddTown(7000.0,4000.0,1500.0,26,90.0);
 AddTown(27000.0,36000.0,1200.0,12,30.0);
 AddTown(-38000.0,30000.0,1000.0,10,25.0);
 AddTown(17000.0,-41000.0,900.0,8,20.0);
 AddTown(-15000.0,-12000.0,2500.0,18,35.0);
 AddTown(55000.0,25000.0,1500.0,12,25.0);

 For I:=0 to MAX_CLD-1 do Begin
  Clds[I].X:=RandR*CLOUD_CELL;
  Clds[I].Y:=RandR*CLOUD_CELL;
  Clds[I].Z:=1600.0+RandR*1000.0;
  Clds[I].R:=500.0+RandR*900.0;
 End;

 For I:=0 to MAX_STAR-1 do Begin
  A:=RandR*2.0*Pi;
  E:=0.05+RandR*1.2;
  Stars[I].X:=Cos(E)*Sin(A);
  Stars[I].Y:=Cos(E)*Cos(A);
  Stars[I].Z:=Sin(E);
 End;

 VSet(Sun,0.55,-0.45,0.70);
 VNormalize(Sun);
 Randomize;
End;

{ ------------------------------------------------------------------ }
{ Modele 3D reel : geometrie des fichiers C:\OPENVSP\*.VSP          }
{ (ailes a profil NACA, fuselages en super-ellipses, nacelles,       }
{ helices, roues) transformee en maillage ombre                      }
{ ------------------------------------------------------------------ }

Const
 MM_GEOM = 16;
 MM_SECT = 4;
 MM_STAT = 9;
 MM_VERT = 3600;
 MM_QUAD = 4200;
 MM_BV   = 1200;
 MM_INST = 24;
 MM_NOZ  = 10;
 MM_RNV  = 48;
 TWOPI   = 6.28318530717959;
 DEGR    = 0.0174532925199433;

Type
 TMGeom = Record
  Kind     : Byte;       { 0 aile, 1 fuselage, 2 pod, 3 helice, 4 conduit }
  Name     : String[20];
  Sym      : Boolean;
  X, Y, Z  : Real;
  RX, RY, RZ : Real;
  RootChord, SweepLoc, NSect, Incid : Real;
  Thick, Camber, CamPos : Real;
  SSpan, STip, SSweep, SDih, STwist, SThick, SCamb : Array[1..MM_SECT] Of Real;
  Len, Diam, NStat : Real;
  StPos, StW, StH, StZ, StE : Array[1..MM_STAT] Of Real;
  NoseF, TailF, TailR : Real;
  NBlade, HubD, Pitch, ChordMax, ThkRoot, ThkTip, SpinL : Real;
 End;
 TMGeomArr = Array[0..MM_GEOM-1] Of TMGeom;
 PMGeomArr = ^TMGeomArr;

 TMVert = Record
  X, Y, Z : LongInt;     { millimetres, repere de l'avion }
 End;
 TMVertArr = Array[0..MM_VERT-1] Of TMVert;
 PMVertArr = ^TMVertArr;

 TMQuad = Record
  A, B, C, D : Word;
  G, F       : Byte;     { geometrie ; type : 0 normal, 3 double face,
                           5 disque d'helice, 6 pale, 7 ogive }
  NX, NY, NZ : ShortInt;
 End;
 TMQuadArr = Array[0..MM_QUAD-1] Of TMQuad;
 PMQuadArr = ^TMQuadArr;

 TMIntArr  = Array[0..MM_VERT-1] Of Integer;
 PMIntArr  = ^TMIntArr;
 TMLongArr = Array[0..MM_QUAD-1] Of LongInt;
 PMLongArr = ^TMLongArr;
 TMWordArr = Array[0..MM_QUAD-1] Of Word;
 PMWordArr = ^TMWordArr;
 TMZArr    = Array[0..MM_VERT-1] Of LongInt;
 PMZArr    = ^TMZArr;

 TMRing = Record
  C, X0, Y0, Z0, Tw, Th, Cm, A, B, D, E, F : Real;
 End;

TMMat = Array[0..2,0..2] Of Real;

 TMNorm = Record
  X, Y, Z : Integer;      { somme des normales des faces voisines }
 End;
 TMNormArr = Array[0..MM_VERT-1] Of TMNorm;
 PMNormArr = ^TMNormArr;
 TMByteArr = Array[0..MM_VERT-1] Of Byte;
 PMByteArr = ^TMByteArr;

 { Axe d'une helice (repere de l'avion, millimetres) }
 TMInst = Record
  CX, CY, CZ, AX, AY, AZ : Real;
 End;

 { Tuyere : position de sortie, direction de l'echappement, rayon }
 TMNoz = Record
  X, Y, Z, DX, DY, DZ, R : Real;
 End;

Var
 MGeom   : PMGeomArr;
 MNG     : Integer;
 MV      : PMVertArr;
 MQ      : PMQuadArr;
 MNV, MNQ : Integer;
 MSX, MSY : PMIntArr;
 MSZ     : PMZArr;
 MOrd    : PMWordArr;
 MKey    : PMLongArr;
 MCq     : PMLongArr;         { couleur calculee de chaque face }
 MGR     : Array[0..MM_GEOM-1] Of TMMat;
 MGT     : Array[0..MM_GEOM-1,0..2] Of Real;
 MGear   : Array[0..MM_GEOM-1] Of Boolean;
 MCol    : Array[0..MM_GEOM-1] Of Byte;
 MBox    : Array[0..MM_GEOM-1,0..5] Of LongInt;
 MRes    : Integer;
 MXcg, MZcg : Real;
 MReady  : Boolean;
 MCol2   : Integer;
 MRing   : TMRing;
 MVA     : PMVertArr;         { sommets animes (pales en rotation) }
 MVN     : PMNormArr;         { normales lissees par sommet }
 MVB     : PMByteArr;         { sommet de pale : instance d'helice + 1 }
 MInst   : Array[0..MM_INST-1] Of TMInst;
 MNInst  : Integer;
 MNoz    : Array[0..MM_NOZ-1] Of TMNoz;
 MNNoz   : Integer;
 MBVIdx  : Array[0..MM_BV-1] Of Word;
 MNBV    : Integer;
 MPhase  : Real;
 MLtL, MLtR, MLtT : TMVert;   { feux : bouts d'ailes et derive }
 MCurInst : Integer;
 MMinZ, MBellyZ, MMinX, MMaxX, MMaxY : LongInt;

{ ----- utilitaires ----- }

Function MPow(X,Y:Real):Real;
Begin
 If X<1E-9 Then MPow:=0.0 Else MPow:=Exp(Y*Ln(X));
End;

Function MSgn(X:Real):Real;
Begin
 If X<0.0 Then MSgn:=-1.0 Else MSgn:=1.0;
End;

Function MMax(A,B:Real):Real;
Begin
 If A>B Then MMax:=A Else MMax:=B;
End;

Function MMin(A,B:Real):Real;
Begin
 If A<B Then MMin:=A Else MMin:=B;
End;

Procedure MdlInit;
Begin
 If MGeom<>Nil Then Exit;
 New(MGeom);
 New(MV);
 New(MQ);
 New(MSX);
 New(MSY);
 New(MSZ);
 New(MOrd);
 New(MKey);
 New(MCq);
 New(MVA);
 New(MVN);
 New(MVB);
 MNG:=0; MNV:=0; MNQ:=0;
 MReady:=False;
End;

{ ----- lecture du fichier .VSP ----- }

Procedure MApplyKey(Var G:TMGeom;Const Key:String;V:Real);
Var
 B:String;
 I,Code,P:Integer;
Begin
 P:=Length(Key);
 While(P>0)and(Key[P]>='0')and(Key[P]<='9')do Dec(P);
 B:=Copy(Key,1,P);
 If P<Length(Key)Then Val(Copy(Key,P+1,3),I,Code) Else I:=0;
 If I=0 Then Begin
  If B='SYM' Then G.Sym:=(V>0.5) Else
  If B='X' Then G.X:=V Else
  If B='Y' Then G.Y:=V Else
  If B='Z' Then G.Z:=V Else
  If B='RX' Then G.RX:=V Else
  If B='RY' Then G.RY:=V Else
  If B='RZ' Then G.RZ:=V Else
  If B='RCHORD' Then G.RootChord:=V Else
  If B='SWLOC' Then G.SweepLoc:=V Else
  If B='NSECT' Then G.NSect:=V Else
  If B='INCID' Then G.Incid:=V Else
  If B='THICK' Then G.Thick:=V Else
  If B='CAMBER' Then G.Camber:=V Else
  If B='CAMPOS' Then G.CamPos:=V Else
  If B='LEN' Then G.Len:=V Else
  If B='NSTAT' Then G.NStat:=V Else
  If B='DIAM' Then G.Diam:=V Else
  If B='NOSEF' Then G.NoseF:=V Else
  If B='TAILF' Then G.TailF:=V Else
  If B='TAILR' Then G.TailR:=V Else
  If B='HUBD' Then G.HubD:=V Else
  If B='NBLADE' Then G.NBlade:=V Else
  If B='PITCH' Then G.Pitch:=V Else
  If B='CHMAX' Then G.ChordMax:=V Else
  If B='SPINL' Then G.SpinL:=V Else
  If B='THKR' Then G.ThkRoot:=V Else
  If B='THKT' Then G.ThkTip:=V;
 End
  Else
 Begin
  If I<=MM_SECT Then Begin
   If B='SPAN' Then G.SSpan[I]:=V Else
   If B='TIP' Then G.STip[I]:=V Else
   If B='SWEEP' Then G.SSweep[I]:=V Else
   If B='DIH' Then G.SDih[I]:=V Else
   If B='TWIST' Then G.STwist[I]:=V Else
   If B='THK' Then G.SThick[I]:=V Else
   If B='CAM' Then G.SCamb[I]:=V;
  End;
  If I<=MM_STAT Then Begin
   If B='POS' Then G.StPos[I]:=V Else
   If B='W' Then G.StW[I]:=V Else
   If B='H' Then G.StH[I]:=V Else
   If B='Z' Then G.StZ[I]:=V Else
   If B='E' Then G.StE[I]:=V;
  End;
 End;
End;

Procedure MInitGeom(Var G:TMGeom;K:Byte;Const Nm:String);
Var
 I:Integer;
Begin
 FillChar(G,SizeOf(G),0);
 G.Kind:=K;
 G.Name:=Nm;
 G.CamPos:=0.4;
 G.SweepLoc:=0.25;
 G.NSect:=1;
 G.NStat:=2;
 G.NBlade:=2;
 G.TailR:=0.1;
 For I:=1 to MM_STAT do Begin
  G.StPos[I]:=1.0; G.StE[I]:=2.2;
 End;
End;

Function MdlLoad(Const FN:String):Boolean;
Var
 T:Text;
 L,W,Key:String;
 Cur,P,Code,K,N:Integer;
 V:Real;
Begin
 MdlLoad:=False;
 MdlInit;
 MNG:=0;
 Assign(T,FN);
 {$I-}
 Reset(T);
 {$I+}
 If IOResult<>0 Then Exit;
 Cur:=-1;
 While Not Eof(T) do Begin
  ReadLn(T,L);
  While(Length(L)>0)and(L[Length(L)]<=' ')do Dec(L[0]);
  If(L='')or(L[1]='#')Then Continue;
  P:=Pos('=',L);
  If(P>0)and(Cur>=0)Then Begin
   Key:=Copy(L,1,P-1);
   Val(Copy(L,P+1,30),V,Code);
   If Code=0 Then MApplyKey(MGeom^[Cur],Key,V);
   Continue;
  End;
  P:=Pos(' ',L);
  If P=0 Then W:=L Else W:=Copy(L,1,P-1);
  If W='GEOM' Then Begin
   Cur:=-1;
   L:=Copy(L,P+1,255);
   P:=Pos(' ',L);
   Val(Copy(L,1,P-1),K,Code);
   L:=Copy(L,P+1,255);
   P:=Pos(' ',L);
   If(Code=0)and(K>=0)and(K<=4)and(MNG<MM_GEOM)Then Begin
    MInitGeom(MGeom^[MNG],K,Copy(L,P+1,20));
    Cur:=MNG;
    Inc(MNG);
   End;
  End
   Else
  If W='END' Then Cur:=-1;
 End;
 Close(T);
 For N:=0 to MNG-1 do With MGeom^[N] do Begin
  If NSect<1.0 Then NSect:=1.0;
  If NSect>MM_SECT Then NSect:=MM_SECT;
  If NStat<2.0 Then NStat:=2.0;
  If NStat>MM_STAT Then NStat:=MM_STAT;
  If NBlade<2.0 Then NBlade:=2.0;
  If NBlade>8.0 Then NBlade:=8.0;
 End;
 MdlLoad:=(MNG>0);
End;

{ ----- profils et sections ----- }

Procedure MNaca(T,M,P,X:Real;Upper:Boolean;Var XO,ZO:Real);
Var
 Yt,Yc,Dy,Th,S,C:Real;
Begin
 If X<0.0 Then X:=0.0;
 If X>1.0 Then X:=1.0;
 If P<0.05 Then P:=0.05;
 If P>0.95 Then P:=0.95;
 Yt:=5.0*T*(0.2969*Sqrt(X)-0.126*X-0.3516*X*X+0.2843*X*X*X-0.1036*X*X*X*X);
 If M<0.0001 Then Begin
  Yc:=0.0; Dy:=0.0;
 End
  Else
 If X<P Then Begin
  Yc:=M/(P*P)*(2.0*P*X-X*X);
  Dy:=2.0*M/(P*P)*(P-X);
 End
  Else Begin
   Yc:=M/Sqr(1.0-P)*((1.0-2.0*P)+2.0*P*X-X*X);
   Dy:=2.0*M/Sqr(1.0-P)*(P-X);
  End;
 Th:=ArcTan(Dy);
 S:=Sin(Th); C:=Cos(Th);
 If Upper Then Begin
  XO:=X-Yt*S; ZO:=Yc+Yt*C;
 End
  Else Begin
   XO:=X+Yt*S; ZO:=Yc-Yt*C;
  End;
End;

Function MStPos(Var G:TMGeom;N,K:Integer):Real;
Begin
 If K<=1 Then MStPos:=0.0 Else
 If K>=N Then MStPos:=1.0
         Else MStPos:=G.StPos[K];
End;

{ Interpolation d'Hermite monotone entre les stations }
Function MHerm(Var G:TMGeom;Var V:Array Of Real;N:Integer;T:Real):Real;
Var
 K:Integer;
 P0,P1,D,U,M0,M1,Dl:Real;
Begin
 If N<2 Then Begin MHerm:=V[0]; Exit; End;
 K:=1;
 While(K<N-1)and(T>MStPos(G,N,K+1))do Inc(K);
 P0:=MStPos(G,N,K);
 P1:=MStPos(G,N,K+1);
 D:=P1-P0;
 If D<1E-4 Then Begin MHerm:=V[K-1]; Exit; End;
 U:=(T-P0)/D;
 If U<0.0 Then U:=0.0;
 If U>1.0 Then U:=1.0;
 Dl:=(V[K]-V[K-1])/D;
 If K>1 Then
  M0:=(V[K]-V[K-2])/MMax(MStPos(G,N,K+1)-MStPos(G,N,K-1),1E-4)
 Else M0:=Dl;
 If K+1<N Then
  M1:=(V[K+1]-V[K-1])/MMax(MStPos(G,N,K+2)-MStPos(G,N,K),1E-4)
 Else M1:=Dl;
 If Dl=0.0 Then Begin M0:=0.0; M1:=0.0; End
  Else Begin
   If M0*Dl<0.0 Then M0:=0.0;
   If M1*Dl<0.0 Then M1:=0.0;
   If Abs(M0)>3.0*Abs(Dl)Then M0:=3.0*Dl;
   If Abs(M1)>3.0*Abs(Dl)Then M1:=3.0*Dl;
  End;
 MHerm:=(2.0*U*U*U-3.0*U*U+1.0)*V[K-1]+(U*U*U-2.0*U*U+U)*D*M0+
        (-2.0*U*U*U+3.0*U*U)*V[K]+(U*U*U-U*U)*D*M1;
End;

{ ----- transformations ----- }

Procedure MMatMul(Var A,B,C:TMMat);
Var
 I,J,K:Integer;
 T:TMMat;
 S:Real;
Begin
 For I:=0 to 2 do
  For J:=0 to 2 do Begin
   S:=0.0;
   For K:=0 to 2 do S:=S+A[I,K]*B[K,J];
   T[I,J]:=S;
  End;
 C:=T;
End;

Procedure MLocalRot(Var G:TMGeom;Var R:TMMat);
Var
 Rx,Ry,Rz,T:TMMat;
 A,B,C:Real;
 I,J:Integer;
Begin
 A:=G.RX*DEGR; B:=G.RY*DEGR; C:=G.RZ*DEGR;
 For I:=0 to 2 do
  For J:=0 to 2 do Begin
   Rx[I,J]:=0.0; Ry[I,J]:=0.0; Rz[I,J]:=0.0;
  End;
 Rx[0,0]:=1.0; Rx[1,1]:=Cos(A); Rx[1,2]:=-Sin(A);
 Rx[2,1]:=Sin(A); Rx[2,2]:=Cos(A);
 Ry[1,1]:=1.0; Ry[0,0]:=Cos(B); Ry[0,2]:=Sin(B);
 Ry[2,0]:=-Sin(B); Ry[2,2]:=Cos(B);
 Rz[2,2]:=1.0; Rz[0,0]:=Cos(C); Rz[0,1]:=-Sin(C);
 Rz[1,0]:=Sin(C); Rz[1,1]:=Cos(C);
 MMatMul(Rz,Ry,T);
 MMatMul(T,Rx,R);
End;

{ Point local -> repere de l'avion (avant, droite, haut), en metres }
Procedure MToBody(G:Integer;Mirror:Boolean;X,Y,Z:Real;Var BX,BY,BZ:Real);
Var
 WX,WY,WZ:Real;
Begin
 WX:=MGR[G][0,0]*X+MGR[G][0,1]*Y+MGR[G][0,2]*Z+MGT[G,0];
 WY:=MGR[G][1,0]*X+MGR[G][1,1]*Y+MGR[G][1,2]*Z+MGT[G,1];
 WZ:=MGR[G][2,0]*X+MGR[G][2,1]*Y+MGR[G][2,2]*Z+MGT[G,2];
 If Mirror Then WY:=-WY;
 BX:=MXcg-WX;
 BY:=WY;
 BZ:=WZ-MZcg;
End;

{ ----- resolution du maillage ----- }

Function MWingSub:Integer;
Begin
 Case MRes of 0:MWingSub:=2; 1:MWingSub:=3;
  2:MWingSub:=4; Else MWingSub:=6; End;
End;

Function MWingNV:Integer;
Begin
 Case MRes of 0:MWingNV:=12; 1:MWingNV:=16;
  2:MWingNV:=24; Else MWingNV:=32; End;
End;

Function MRevNU:Integer;
Begin
 Case MRes of 0:MRevNU:=12; 1:MRevNU:=18; 2:MRevNU:=28; Else MRevNU:=40; End;
End;

Function MRevNV:Integer;
Begin
 Case MRes of 0:MRevNV:=8; 1:MRevNV:=12; 2:MRevNV:=16; Else MRevNV:=24; End;
End;

Function MBladeNU:Integer;
Begin
 Case MRes of 0:MBladeNU:=4; 1:MBladeNU:=6;
  2:MBladeNU:=8; Else MBladeNU:=12; End;
End;

Function MSmallNU:Integer;
Begin
 Case MRes of 0:MSmallNU:=6; 1:MSmallNU:=8;
  2:MSmallNU:=12; Else MSmallNU:=16; End;
End;

Function MDuctNU:Integer;
Begin
 Case MRes of 0:MDuctNU:=10; 1:MDuctNU:=14;
  2:MDuctNU:=20; Else MDuctNU:=28; End;
End;

Function MHasSpin(Var G:TMGeom):Boolean;
Begin
 MHasSpin:=(G.HubD>0.01)and(G.SpinL>0.01);
End;

Function MBaseParts(Var G:TMGeom):Integer;
Begin
 Case G.Kind of
  0,1,2,4:MBaseParts:=1;
  3:Begin
     MBaseParts:=Round(G.NBlade);
     If MHasSpin(G)Then MBaseParts:=Round(G.NBlade)+1;
    End;
  Else MBaseParts:=0;
 End;
End;

Function MParts(Var G:TMGeom):Integer;
Begin
 If G.Sym Then MParts:=MBaseParts(G)*2 Else MParts:=MBaseParts(G);
End;

Procedure MPartDims(Var G:TMGeom;BP:Integer;Var NU,NVv:Integer;
                    Var Caps:Boolean);
Begin
 Caps:=True;
 Case G.Kind of
  0:Begin NU:=Round(G.NSect)*MWingSub+1; NVv:=MWingNV; End;
  1,2:Begin NU:=MRevNU; NVv:=MRevNV; End;
  3:Begin
     If BP<Round(G.NBlade)Then Begin
      NU:=MBladeNU; NVv:=MWingNV div 2+4;
     End
      Else Begin NU:=MSmallNU; NVv:=MRevNV; End;
    End;
  4:Begin NU:=MDuctNU+1; NVv:=MWingNV; Caps:=False; End;
  Else Begin NU:=0; NVv:=0; End;
 End;
 If Odd(NVv)Then Inc(NVv);
 If NVv>MM_RNV Then NVv:=MM_RNV;
End;

{ Section I d'une partie : remplit MRing }
Procedure MPrepRing(Var G:TMGeom;BP,I,NU:Integer);
Var
 S,Q,K,NS,NSb,NB:Integer;
 X0,Y0,Z0,C0,C1,Tw0,Th0,Cm0,T,Sp:Real;
 Rr,R0,Rho,Sh,Rh:Real;
 W,H,Z,E,Tt:Real;
Begin
 FillChar(MRing,SizeOf(MRing),0);
 Case G.Kind of
  0:Begin
     NS:=Round(G.NSect);
     NSb:=MWingSub;
     If I>=NS*NSb Then Begin S:=NS; K:=NSb; End
                  Else Begin S:=I div NSb+1; K:=I mod NSb; End;
     X0:=0.0; Y0:=0.0; Z0:=0.0; C0:=G.RootChord;
     Tw0:=G.Incid; Th0:=G.Thick; Cm0:=G.Camber;
     For Q:=1 to S-1 do Begin
      Sp:=G.SSpan[Q];
      X0:=X0+Sp*Tan(G.SSweep[Q]*DEGR)+G.SweepLoc*(C0-G.STip[Q]);
      Y0:=Y0+Sp;
      Z0:=Z0+Sp*Tan(G.SDih[Q]*DEGR);
      C0:=G.STip[Q];
      Tw0:=G.Incid+G.STwist[Q];
      Th0:=G.SThick[Q];
      Cm0:=G.SCamb[Q];
     End;
     T:=K/NSb;
     Sp:=G.SSpan[S];
     C1:=G.STip[S];
     MRing.C:=C0+(C1-C0)*T;
     MRing.X0:=X0+T*Sp*Tan(G.SSweep[S]*DEGR)+G.SweepLoc*(C0-MRing.C);
     MRing.Y0:=Y0+T*Sp;
     MRing.Z0:=Z0+T*Sp*Tan(G.SDih[S]*DEGR);
     MRing.Tw:=(Tw0+(G.Incid+G.STwist[S]-Tw0)*T)*DEGR;
     MRing.Th:=(Th0+(G.SThick[S]-Th0)*T)/100.0;
     MRing.Cm:=(Cm0+(G.SCamb[S]-Cm0)*T)/100.0;
    End;
  1:Begin
     Tt:=(1.0-Cos(Pi*I/(NU-1)))/2.0;
     W:=MHerm(G,G.StW,Round(G.NStat),Tt);
     H:=MHerm(G,G.StH,Round(G.NStat),Tt);
     Z:=MHerm(G,G.StZ,Round(G.NStat),Tt);
     E:=MHerm(G,G.StE,Round(G.NStat),Tt);
     If W<0.0 Then W:=0.0;
     If H<0.0 Then H:=0.0;
     If E<1.2 Then E:=1.2;
     If E>10.0 Then E:=10.0;
     MRing.A:=W/2.0; MRing.D:=H/2.0; MRing.B:=G.Len*Tt;
     MRing.F:=Z; MRing.E:=E;
    End;
  2:Begin
     Tt:=(1.0-Cos(Pi*I/(NU-1)))/2.0;
     Rr:=G.Diam/2.0;
     Sp:=Tt*G.Len;
     W:=MMin(G.NoseF,0.95);
     H:=MMin(G.TailF,1.0-W);
     If H<0.02 Then H:=0.02;
     E:=W*G.Len;
     Z:=H*G.Len;
     If Sp<E Then Rr:=Rr*Sqrt(MMax(0.0,1.0-Sqr(1.0-Sp/E))) Else
     If Sp>G.Len-Z Then Begin
      T:=(Sp-(G.Len-Z))/Z;
      Rr:=Rr*(G.TailR+(1.0-G.TailR)*Sqrt(MMax(0.0,1.0-T*T)));
     End;
     MRing.A:=Rr; MRing.B:=Sp;
    End;
  3:Begin
     NB:=Round(G.NBlade);
     If BP<NB Then Begin
      Rr:=G.Diam/2.0;
      R0:=MMax(G.HubD/2.0*0.9,0.04*Rr);
      Rho:=I/(NU-1);
      MRing.Y0:=R0+(Rr-R0)*Rho;
      Sh:=Sqrt(MMax(0.0,1.0-Sqr((Rho-0.45)/0.55)));
      MRing.C:=G.ChordMax*MMax(0.05,Sh);
      MRing.Tw:=ArcTan(G.Pitch/(TWOPI*MRing.Y0));
      MRing.Th:=(G.ThkRoot+(G.ThkTip-G.ThkRoot)*Rho)/100.0;
      MRing.Cm:=G.Camber/100.0;
      MRing.A:=BP*TWOPI/NB;
     End
      Else Begin
       Rh:=G.HubD/2.0;
       Tt:=(1.0-Cos(Pi*I/(NU-1)))/2.0;
       MRing.A:=Rh*Sqrt(MMax(0.0,1.0-Sqr(1.0-Tt)));
       MRing.B:=-G.SpinL*(1.0-Tt);
      End;
    End;
  4:Begin
     Tt:=TWOPI*I/(NU-1);
     MRing.A:=Cos(Tt); MRing.B:=Sin(Tt);
    End;
 End;
End;

{ Point J de la section courante, coordonnees locales }
Procedure MRingPoint(Var G:TMGeom;BP,J,NVv:Integer;Var X,Y,Z:Real);
Var
 Beta,Xa,Xo,Za,Px,Pz,Cb,Sb,Ph,Cc,Sc,U,V,Zt,Xax:Real;
 Upper:Boolean;
Begin
 X:=0.0; Y:=0.0; Z:=0.0;
 Case G.Kind of
  0,3,4:Begin
     If(G.Kind=3)and(BP>=Round(G.NBlade))Then Begin
      Beta:=TWOPI*J/NVv;
      X:=MRing.B; Y:=MRing.A*Cos(Beta); Z:=MRing.A*Sin(Beta);
      Exit;
     End;
     Beta:=TWOPI*J/NVv;
     Xa:=(1.0+Cos(Beta))/2.0;
     Upper:=J<=NVv div 2;
     If G.Kind=4 Then
      MNaca(G.Thick/100.0,G.Camber/100.0,G.CamPos,Xa,Upper,Xo,Za)
     Else
      MNaca(MRing.Th,MRing.Cm,G.CamPos,Xa,Upper,Xo,Za);
     If G.Kind=0 Then Begin
      Px:=(Xo-0.25)*MRing.C; Pz:=Za*MRing.C;
      Cb:=Cos(MRing.Tw); Sb:=Sin(MRing.Tw);
      X:=MRing.X0+0.25*MRing.C+Px*Cb+Pz*Sb;
      Y:=MRing.Y0;
      Z:=MRing.Z0-Px*Sb+Pz*Cb;
     End
      Else
     If G.Kind=3 Then Begin
      U:=(Xo-0.25)*MRing.C; V:=Za*MRing.C;
      Cb:=Cos(MRing.Tw); Sb:=Sin(MRing.Tw);
      Zt:=U*Cb+V*Sb;
      Xax:=-U*Sb+V*Cb;
      Ph:=MRing.A; Cc:=Cos(Ph); Sc:=Sin(Ph);
      X:=Xax;
      Y:=MRing.Y0*Cc-Zt*Sc;
      Z:=MRing.Y0*Sc+Zt*Cc;
     End
      Else Begin
       X:=Xo*G.Len;
       U:=G.Diam/2.0+Za*G.Len;
       Y:=U*MRing.A; Z:=U*MRing.B;
      End;
    End;
  1:Begin
     Beta:=TWOPI*J/NVv;
     Cc:=Cos(Beta); Sc:=Sin(Beta);
     X:=MRing.B;
     Y:=MRing.A*MSgn(Cc)*MPow(Abs(Cc),2.0/MRing.E);
     Z:=MRing.F+MRing.D*MSgn(Sc)*MPow(Abs(Sc),2.0/MRing.E);
    End;
  2:Begin
     Beta:=TWOPI*J/NVv;
     X:=MRing.B; Y:=MRing.A*Cos(Beta); Z:=MRing.A*Sin(Beta);
    End;
 End;
End;

{ ----- construction du maillage ----- }

Procedure MCount(Var Vn,Qn:Integer);
Var
 G,P,NU,NVv:Integer;
 Caps:Boolean;
Begin
 Vn:=0; Qn:=0;
 For G:=0 to MNG-1 do
  For P:=0 to MParts(MGeom^[G])-1 do Begin
   MPartDims(MGeom^[G],P mod MBaseParts(MGeom^[G]),NU,NVv,Caps);
   Vn:=Vn+NU*NVv;
   Qn:=Qn+(NU-1)*NVv;
   If Caps Then Begin Vn:=Vn+2; Qn:=Qn+2*NVv; End;
   If MGeom^[G].Kind=3 Then Begin Vn:=Vn+9; Qn:=Qn+8; End;
  End;
End;

{ Ajoute un quadrilatere ; la normale est orientee vers l'exterieur par
  rapport au point de reference (RX,RY,RZ) en millimetres }
Procedure MAddQuad(A,B,C,D,G,F:Integer;Orient:Boolean;RX,RY,RZ:Real);
Var
 Ax,Ay,Az,Bx,By,Bz,Nx,Ny,Nz,L,Cx,Cy,Cz:Real;
Begin
 If MNQ>=MM_QUAD Then Exit;
 MQ^[MNQ].A:=A; MQ^[MNQ].B:=B; MQ^[MNQ].C:=C; MQ^[MNQ].D:=D;
 MQ^[MNQ].G:=G; MQ^[MNQ].F:=F;
 Ax:=(MV^[C].X-MV^[A].X)/1000.0;
 Ay:=(MV^[C].Y-MV^[A].Y)/1000.0;
 Az:=(MV^[C].Z-MV^[A].Z)/1000.0;
 Bx:=(MV^[D].X-MV^[B].X)/1000.0;
 By:=(MV^[D].Y-MV^[B].Y)/1000.0;
 Bz:=(MV^[D].Z-MV^[B].Z)/1000.0;
 Nx:=Ay*Bz-Az*By;
 Ny:=Az*Bx-Ax*Bz;
 Nz:=Ax*By-Ay*Bx;
 Cx:=(MV^[A].X+MV^[B].X+MV^[C].X)/3.0-RX;
 Cy:=(MV^[A].Y+MV^[B].Y+MV^[C].Y)/3.0-RY;
 Cz:=(MV^[A].Z+MV^[B].Z+MV^[C].Z)/3.0-RZ;
 If Orient and(Nx*Cx+Ny*Cy+Nz*Cz<0.0)Then Begin
  Nx:=-Nx; Ny:=-Ny; Nz:=-Nz;
 End;
 L:=Sqrt(Nx*Nx+Ny*Ny+Nz*Nz);
 If L<1E-9 Then Begin
  MQ^[MNQ].NX:=0; MQ^[MNQ].NY:=0; MQ^[MNQ].NZ:=127;
 End
  Else Begin
   MQ^[MNQ].NX:=Round(Nx/L*127.0);
   MQ^[MNQ].NY:=Round(Ny/L*127.0);
   MQ^[MNQ].NZ:=Round(Nz/L*127.0);
  End;
 Inc(MNQ);
End;

Procedure MAddPart(GI,P:Integer);
Var
 BP,NBase,NU,NVv,I,J,Base,J1,CV,K,Fl,Fb:Integer;
 Caps,Mir:Boolean;
 X,Y,Z,Sx,Sy,Sz:Real;
 Cen:Array[0..63] Of TVec;
 R1,R2,R3,Rx,Ry,Rz:Real;
 Ax,Ay,Az,Bx,By,Bz,Cx,Cy,Cz:Real;
 Q0,V0,Inst:Integer;
 Rr:Real;
Begin
 NBase:=MBaseParts(MGeom^[GI]);
 If NBase=0 Then Exit;
 BP:=P mod NBase;
 Mir:=P>=NBase;
 MPartDims(MGeom^[GI],BP,NU,NVv,Caps);
 If(MNV+NU*NVv+11>MM_VERT)or(MNQ+(NU-1)*NVv+2*NVv+8>MM_QUAD)Then Exit;
 If NU>64 Then Exit;
 Base:=MNV;
 V0:=MNV;
 For I:=0 to NU-1 do Begin
  MPrepRing(MGeom^[GI],BP,I,NU);
  Sx:=0.0; Sy:=0.0; Sz:=0.0;
  For J:=0 to NVv-1 do Begin
   MRingPoint(MGeom^[GI],BP,J,NVv,X,Y,Z);
   MToBody(GI,Mir,X,Y,Z,R1,R2,R3);
   MV^[MNV].X:=Round(R1*1000.0);
   MV^[MNV].Y:=Round(R2*1000.0);
   MV^[MNV].Z:=Round(R3*1000.0);
   Sx:=Sx+MV^[MNV].X; Sy:=Sy+MV^[MNV].Y; Sz:=Sz+MV^[MNV].Z;
   Inc(MNV);
  End;
  Cen[I].X:=Sx/NVv; Cen[I].Y:=Sy/NVv; Cen[I].Z:=Sz/NVv;
 End;
 Fb:=0;
 Q0:=MNQ;
 { helice : instance (centre et axe) partagee par les pales }
 If(MGeom^[GI].Kind=3)and(BP=0)and(MNInst<MM_INST)Then Begin
  MToBody(GI,Mir,0.0,0.0,0.0,R1,R2,R3);
  MInst[MNInst].CX:=R1*1000.0; MInst[MNInst].CY:=R2*1000.0;
  MInst[MNInst].CZ:=R3*1000.0;
  MToBody(GI,Mir,1.0,0.0,0.0,Cx,Cy,Cz);
  Ax:=Cx-R1; Ay:=Cy-R2; Az:=Cz-R3;
  Rr:=Sqrt(Ax*Ax+Ay*Ay+Az*Az);
  If Rr<1E-6 Then Rr:=1.0;
  MInst[MNInst].AX:=Ax/Rr; MInst[MNInst].AY:=Ay/Rr;
  MInst[MNInst].AZ:=Az/Rr;
  MCurInst:=MNInst;
  Inc(MNInst);
 End;
 If MGeom^[GI].Kind=4 Then Fb:=3;
 If(MGeom^[GI].Kind=3)and(BP<Round(MGeom^[GI].NBlade))Then Fb:=6;
 If(MGeom^[GI].Kind=3)and(BP>=Round(MGeom^[GI].NBlade))Then Fb:=7;
 For I:=0 to NU-2 do Begin
  Rx:=(Cen[I].X+Cen[I+1].X)/2.0;
  Ry:=(Cen[I].Y+Cen[I+1].Y)/2.0;
  Rz:=(Cen[I].Z+Cen[I+1].Z)/2.0;
  For J:=0 to NVv-1 do Begin
   J1:=(J+1)mod NVv;
   MAddQuad(Base+I*NVv+J,Base+I*NVv+J1,Base+(I+1)*NVv+J1,
            Base+(I+1)*NVv+J,GI,Fb,False,Rx,Ry,Rz);
  End;
 End;
 If(MGeom^[GI].Kind=3)and(BP<Round(MGeom^[GI].NBlade))and(MNInst>0)Then
  For I:=V0 to MNV-1 do
   If MNBV<MM_BV Then Begin
    MBVIdx[MNBV]:=I;
    MVB^[I]:=MCurInst+1;
    Inc(MNBV);
   End;
 { tuyere : on garde la sortie et la direction du jet }
 If(Copy(MGeom^[GI].Name,1,6)='Tuyere')and(MGeom^[GI].Kind=2)and
   (MNNoz<MM_NOZ)and(NU>=3)Then Begin
  MNoz[MNNoz].X:=Cen[NU-1].X; MNoz[MNNoz].Y:=Cen[NU-1].Y;
  MNoz[MNNoz].Z:=Cen[NU-1].Z;
  Ax:=Cen[NU-1].X-Cen[NU-2].X;
  Ay:=Cen[NU-1].Y-Cen[NU-2].Y;
  Az:=Cen[NU-1].Z-Cen[NU-2].Z;
  Rr:=Sqrt(Ax*Ax+Ay*Ay+Az*Az);
  If Rr<1E-6 Then Rr:=1.0;
  MNoz[MNNoz].DX:=Ax/Rr; MNoz[MNNoz].DY:=Ay/Rr; MNoz[MNNoz].DZ:=Az/Rr;
  MNoz[MNNoz].R:=Sqrt(Sqr(MV^[Base+(NU-1)*NVv].X-Cen[NU-1].X)+
                      Sqr(MV^[Base+(NU-1)*NVv].Y-Cen[NU-1].Y)+
                      Sqr(MV^[Base+(NU-1)*NVv].Z-Cen[NU-1].Z));
  Inc(MNNoz);
 End;
 { orientation de la surface : la somme c.n est positive si les
   normales sont vers l'exterieur (theoreme de la divergence) }
 If Fb<>3 Then Begin
  Sx:=0.0;
  For K:=Q0 to MNQ-1 do Begin
   Ax:=(MV^[MQ^[K].C].X-MV^[MQ^[K].A].X)/1000.0;
   Ay:=(MV^[MQ^[K].C].Y-MV^[MQ^[K].A].Y)/1000.0;
   Az:=(MV^[MQ^[K].C].Z-MV^[MQ^[K].A].Z)/1000.0;
   Bx:=(MV^[MQ^[K].D].X-MV^[MQ^[K].B].X)/1000.0;
   By:=(MV^[MQ^[K].D].Y-MV^[MQ^[K].B].Y)/1000.0;
   Bz:=(MV^[MQ^[K].D].Z-MV^[MQ^[K].B].Z)/1000.0;
   Cx:=((MV^[MQ^[K].A].X+MV^[MQ^[K].C].X)/2.0-Cen[0].X)/1000.0;
   Cy:=((MV^[MQ^[K].A].Y+MV^[MQ^[K].C].Y)/2.0-Cen[0].Y)/1000.0;
   Cz:=((MV^[MQ^[K].A].Z+MV^[MQ^[K].C].Z)/2.0-Cen[0].Z)/1000.0;
   Sx:=Sx+Cx*(Ay*Bz-Az*By)+Cy*(Az*Bx-Ax*Bz)+Cz*(Ax*By-Ay*Bx);
  End;
  If Sx<0.0 Then
   For K:=Q0 to MNQ-1 do Begin
    MQ^[K].NX:=-MQ^[K].NX; MQ^[K].NY:=-MQ^[K].NY; MQ^[K].NZ:=-MQ^[K].NZ;
   End;
 End;
 If Caps Then
  For K:=0 to 1 do Begin
   If K=0 Then I:=0 Else I:=NU-1;
   Sx:=0.0; Sy:=0.0; Sz:=0.0;
   For J:=0 to NVv-1 do Begin
    Sx:=Sx+MV^[Base+I*NVv+J].X;
    Sy:=Sy+MV^[Base+I*NVv+J].Y;
    Sz:=Sz+MV^[Base+I*NVv+J].Z;
   End;
   CV:=MNV;
   MV^[MNV].X:=Round(Sx/NVv); MV^[MNV].Y:=Round(Sy/NVv);
   MV^[MNV].Z:=Round(Sz/NVv);
   Inc(MNV);
   If K=0 Then Begin Rx:=Cen[1].X; Ry:=Cen[1].Y; Rz:=Cen[1].Z; End
          Else Begin Rx:=Cen[NU-2].X; Ry:=Cen[NU-2].Y; Rz:=Cen[NU-2].Z; End;
   For J:=0 to NVv-1 do Begin
    J1:=(J+1)mod NVv;
    MAddQuad(CV,Base+I*NVv+J,Base+I*NVv+J1,CV,GI,Fb,True,Rx,Ry,Rz);
   End;
  End;
 { disque d'helice : 8 secteurs autour du moyeu }
 If(MGeom^[GI].Kind=3)and(BP=0)Then Begin
  CV:=MNV;
  MToBody(GI,Mir,0.0,0.0,0.0,R1,R2,R3);
  MV^[MNV].X:=Round(R1*1000.0); MV^[MNV].Y:=Round(R2*1000.0);
  MV^[MNV].Z:=Round(R3*1000.0);
  Inc(MNV);
  For K:=0 to 7 do Begin
   X:=0.0;
   Y:=MGeom^[GI].Diam/2.0*Cos(K*TWOPI/8.0);
   Z:=MGeom^[GI].Diam/2.0*Sin(K*TWOPI/8.0);
   MToBody(GI,Mir,X,Y,Z,R1,R2,R3);
   MV^[MNV].X:=Round(R1*1000.0); MV^[MNV].Y:=Round(R2*1000.0);
   MV^[MNV].Z:=Round(R3*1000.0);
   Inc(MNV);
  End;
  For K:=0 to 7 do
   MAddQuad(CV,CV+1+K,CV+1+((K+1)mod 8),CV,GI,5,False,
            MV^[CV].X-1000.0,MV^[CV].Y,MV^[CV].Z);
 End;
End;

{ Couleur de base d'une geometrie d'apres son nom }
Function MBaseColor(Const Nm:String;K:Integer;C1,C2:Integer):Integer;
Begin
 If(Copy(Nm,1,5)='Verri')or(Copy(Nm,1,4)='Nez_')or(Copy(Nm,1,5)='Canop')Then
  MBaseColor:=LightCyan
 Else If(Copy(Nm,1,4)='Roue')or(Copy(Nm,1,4)='Roul')or(Copy(Nm,1,4)='Jamb')or
   (Copy(Nm,1,5)='Train')or(Copy(Nm,1,5)='Patin')Then MBaseColor:=DarkGray
 Else If(Copy(Nm,1,6)='Carena')or(Copy(Nm,1,6)='Radiat')Then
  MBaseColor:=LightGray
 Else If(Copy(Nm,1,6)='Moteur')or(Copy(Nm,1,6)='Nacell')or
   (Copy(Nm,1,5)='Capot')Then MBaseColor:=LightGray
 Else If(Copy(Nm,1,6)='Tuyere')or(Copy(Nm,1,6)='Entree')or
   (Copy(Nm,1,5)='React')Then MBaseColor:=DarkGray
 Else If K=3 Then MBaseColor:=DarkGray
 Else If Copy(Nm,1,6)='Derive' Then MBaseColor:=C2
 Else MBaseColor:=C1;
End;

Function MIsGear(Const Nm:String):Boolean;
Begin
 MIsGear:=(Copy(Nm,1,4)='Roue')or(Copy(Nm,1,4)='Roul')or
          (Copy(Nm,1,4)='Jamb')or(Copy(Nm,1,5)='Train')or
          (Copy(Nm,1,5)='Patin')or(Copy(Nm,1,6)='Carena');
End;

{ Construit le maillage ; C1 et C2 : couleurs de l'avion ;
  Hi : niveau de detail 0..2 }
Procedure MdlBuild(Hi,C1,C2:Integer;Var Sp:TSpec);
Var
 G,P,I,Vn,Qn,K,Best:Integer;
 Mx,Zc,Xc,Z:Real;
 Mi,Best2:Integer;
Begin
 MRes:=Hi;
 If MRes>3 Then MRes:=3;
 MCol2:=C2;
 { reference : quart de corde de l'aile principale }
 Best:=-1; Mx:=0.0;
 For G:=0 to MNG-1 do
  If MGeom^[G].Kind=0 Then
   If MGeom^[G].RootChord*MGeom^[G].SSpan[1]>Mx Then Begin
    Mx:=MGeom^[G].RootChord*MGeom^[G].SSpan[1];
    Best:=G;
   End;
 Best2:=Best;
 If Best>=0 Then
  MXcg:=MGeom^[Best].X+0.3*MGeom^[Best].RootChord+
        0.25*MGeom^[Best].SSpan[1]*Tan(MGeom^[Best].SSweep[1]*DEGR)
 Else MXcg:=MGeom^[0].X+MGeom^[0].Len*0.4;
 MZcg:=0.0;
 For G:=0 to MNG-1 do Begin
  MLocalRot(MGeom^[G],MGR[G]);
  MGT[G,0]:=MGeom^[G].X; MGT[G,1]:=MGeom^[G].Y; MGT[G,2]:=MGeom^[G].Z;
  MGear[G]:=MIsGear(MGeom^[G].Name);
  MCol[G]:=MBaseColor(MGeom^[G].Name,MGeom^[G].Kind,C1,C2);
 End;
 MCount(Vn,Qn);
 While((Vn>MM_VERT-8)or(Qn>MM_QUAD-8))and(MRes>0)do Begin
  Dec(MRes);
  MCount(Vn,Qn);
 End;
 MNV:=0; MNQ:=0; MNInst:=0; MNNoz:=0; MNBV:=0; MCurInst:=0;
 FillChar(MVB^,SizeOf(MVB^),0);
 For G:=0 to MNG-1 do
  For P:=0 to MParts(MGeom^[G])-1 do MAddPart(G,P);
 { normales lissees : somme des normales des faces autour de chaque sommet }
 FillChar(MVN^,SizeOf(MVN^),0);
 For I:=0 to MNQ-1 do
  If MQ^[I].F<>5 Then
   For K:=0 to 3 do Begin
    Case K of
     0:Mi:=MQ^[I].A;
     1:Mi:=MQ^[I].B;
     2:Mi:=MQ^[I].C;
     Else Mi:=MQ^[I].D;
    End;
    If(K<3)or(MQ^[I].D<>MQ^[I].A)Then Begin
     MVN^[Mi].X:=MVN^[Mi].X+MQ^[I].NX;
     MVN^[Mi].Y:=MVN^[Mi].Y+MQ^[I].NY;
     MVN^[Mi].Z:=MVN^[Mi].Z+MQ^[I].NZ;
    End;
   End;
 { dimensions, boites englobantes par geometrie }
 For G:=0 to MNG-1 do Begin
  MBox[G,0]:=2000000000; MBox[G,1]:=-2000000000;
  MBox[G,2]:=2000000000; MBox[G,3]:=-2000000000;
  MBox[G,4]:=2000000000; MBox[G,5]:=-2000000000;
 End;
 MMinZ:=0; MBellyZ:=0; MMinX:=2000000000; MMaxX:=-2000000000; MMaxY:=0;
 For I:=0 to MNQ-1 do Begin
  G:=MQ^[I].G;
  For K:=0 to 3 do Begin
   Case K of
    0:Mi:=MQ^[I].A;
    1:Mi:=MQ^[I].B;
    2:Mi:=MQ^[I].C;
    Else Mi:=MQ^[I].D;
   End;
   If MV^[Mi].X<MBox[G,0]Then MBox[G,0]:=MV^[Mi].X;
   If MV^[Mi].X>MBox[G,1]Then MBox[G,1]:=MV^[Mi].X;
   If MV^[Mi].Y<MBox[G,2]Then MBox[G,2]:=MV^[Mi].Y;
   If MV^[Mi].Y>MBox[G,3]Then MBox[G,3]:=MV^[Mi].Y;
   If MV^[Mi].Z<MBox[G,4]Then MBox[G,4]:=MV^[Mi].Z;
   If MV^[Mi].Z>MBox[G,5]Then MBox[G,5]:=MV^[Mi].Z;
   If MV^[Mi].Z<MMinZ Then MMinZ:=MV^[Mi].Z;
   If(Not MGear[G])and(MV^[Mi].Z<MBellyZ)Then MBellyZ:=MV^[Mi].Z;
   If MV^[Mi].X<MMinX Then MMinX:=MV^[Mi].X;
   If MV^[Mi].X>MMaxX Then MMaxX:=MV^[Mi].X;
   If Abs(MV^[Mi].Y)>MMaxY Then MMaxY:=Abs(MV^[Mi].Y);
  End;
 End;
 { dimensions et position de l'oeil de l'avion }
 If MMaxX>MMinX Then Sp.Len:=(MMaxX-MMinX)/1000.0;
 If MMaxY>0 Then Sp.Span:=2.0*MMaxY/1000.0;
 If MMinZ<-300 Then Sp.GearH:=-MMinZ/1000.0;
 If MBellyZ<-100 Then Sp.BellyH:=-MBellyZ/1000.0 Else Sp.BellyH:=0.0;
 Best:=-1; Xc:=-1E30;
 For G:=0 to MNG-1 do
  If(Copy(MGeom^[G].Name,1,5)='Verri')and(MBox[G,1]>MBox[G,0])Then
   If MBox[G,1]>Xc Then Begin Xc:=MBox[G,1]; Best:=G; End;
 If Best>=0 Then Begin
  Sp.EyeF:=(MBox[Best,0]+0.3*(MBox[Best,1]-MBox[Best,0]))/1000.0;
  Sp.EyeU:=(MBox[Best,4]+0.6*(MBox[Best,5]-MBox[Best,4]))/1000.0;
 End;
 { feux de navigation : bouts de l'aile principale et sommet de la derive }
 MLtL.X:=0; MLtL.Y:=0; MLtL.Z:=0; MLtR:=MLtL; MLtT:=MLtL;
 Mx:=0.0; Zc:=0.0;
 For I:=0 to MNQ-1 do Begin
  G:=MQ^[I].G;
  For K:=0 to 3 do Begin
   Case K of
    0:Mi:=MQ^[I].A;
    1:Mi:=MQ^[I].B;
    2:Mi:=MQ^[I].C;
    Else Mi:=MQ^[I].D;
   End;
   If G=Best2 Then Begin
    If MV^[Mi].Y<MLtL.Y Then MLtL:=MV^[Mi];
    If MV^[Mi].Y>MLtR.Y Then MLtR:=MV^[Mi];
   End;
   If(Copy(MGeom^[G].Name,1,6)='Derive')and(MV^[Mi].Z>Zc)Then Begin
    Zc:=MV^[Mi].Z; MLtT:=MV^[Mi];
   End;
  End;
 End;
 MReady:=(MNQ>0);
End;

{ Charge et construit le modele d'un avion ; retourne True si reussi }
Function ModelPrepare(Var Sp:TSpec):Boolean;
Begin
 MReady:=False;
 ModelPrepare:=False;
 If VspDir='' Then Exit;
 If Not MdlLoad(VspDir+Sp.Id+'.VSP')Then Exit;
 If TrueMode Then MdlBuild(OptDetail,Sp.Col1,Sp.Col2,Sp)
 Else MdlBuild(OptDetail-1,Sp.Col1,Sp.Col2,Sp);
 ModelPrepare:=MReady;
End;

{ ------------------------------------------------------------------ }
{ Messages a l'ecran                                                 }
{ ------------------------------------------------------------------ }

Procedure SetMsg(Const S:String;Col:Integer;Secs:Real);
Begin
 MsgText:=S;
 MsgColor:=Col;
 MsgTime:=Secs;
End;

{ ------------------------------------------------------------------ }
{ Aerodynamique et moteur                                            }
{ ------------------------------------------------------------------ }

{ Coefficients de portance et de trainee, avec decrochage }
Procedure Aero(Const Sp:TSpec;Alpha,FlapF,GearF,Mach:Real;
               Var CL,CD:Real;Var Stall:Boolean;Var StallWarn:Boolean);
Var
 A,Cmax,Cneg,Cf,Lin,Ex,Cs,Sn,Blend,AsPos:Real;
Begin
 Cmax:=Sp.CLmax+(Sp.CLmaxF-Sp.CLmax)*FlapF;
 Cneg:=-Cmax*Sp.NegK;
 Cf:=0.8*(Sp.CLmaxF-Sp.CLmax)*FlapF;
 A:=WrapPi(Alpha-Sp.Alpha0);
 Lin:=Sp.CLa*A+Cf;
 AsPos:=(Cmax-Cf)/Sp.CLa;
 Stall:=False;
 StallWarn:=(A>0.85*AsPos)and(A<Pi/2.0);
 Blend:=0.0;
 If Lin>Cmax Then Begin
  Ex:=(Lin-Cmax)/Sp.CLa;
  Cs:=Cmax*(1.0-3.5*Ex);
  If Cs<0.55*Cmax Then Cs:=0.55*Cmax;
  If A>0.6 Then Begin
   Sn:=1.1*Sin(2.0*A);
   If Sn<Cs Then Cs:=Sn;
  End;
  CL:=Cs;
  Stall:=True;
  Blend:=Clamp(Ex*6.0,0.0,1.0);
 End
  Else
 If Lin<Cneg Then Begin
  Ex:=(Cneg-Lin)/Sp.CLa;
  Cs:=Cneg*(1.0-3.5*Ex);
  If Cs>0.55*Cneg Then Cs:=0.55*Cneg;
  If A<-0.6 Then Begin
   Sn:=1.1*Sin(2.0*A);
   If Sn>Cs Then Cs:=Sn;
  End;
  CL:=Cs;
  Stall:=True;
  Blend:=Clamp(Ex*6.0,0.0,1.0);
 End
  Else
 CL:=Lin;
 CD:=Sp.CD0+Sp.K*CL*CL+Sp.CDFlap*FlapF+Sp.CDGear*GearF;
 If Mach>Sp.McritW Then Begin
  If Mach<1.05 Then
   CD:=CD+Sp.WaveK*Sqr(Clamp((Mach-Sp.McritW)/(1.05-Sp.McritW),0.0,1.0))
  Else
   CD:=CD+Sp.WaveK*(1.0-0.6*Clamp((Mach-1.05)/0.8,0.0,1.0));
 End;
 CD:=CD+Blend*1.3*Sqr(Sin(A));
End;

Function ThrustFun(Const Sp:TSpec;Spool,V,Rho,Mach:Real):Real;
Var
 Sig,SigC,T,Pa,Core,ABf:Real;
Begin
 Sig:=Rho/1.225;
 SigC:=1.0;
 If Sp.CritAlt>0.0 Then SigC:=Density(Sp.CritAlt)/1.225;
 Case Sp.Cat of
  'J','A','U':Begin
     If Sp.Ab Then Begin
      ABf:=Clamp((Spool-0.85)/0.15,0.0,1.0);
      Core:=MinR(Spool,0.85)/0.85;
      T:=Sp.Tstat*(0.62*(0.03+0.97*Core)+0.38*ABf);
     End
      Else T:=Sp.Tstat*(0.03+0.97*Spool);
     T:=T*Exp(0.7*Ln(Sig))*Clamp(1.0-Sp.MachK*Mach,0.2,1.8);
    End;
  'R','G':T:=Sp.Tstat*Spool;
  'C':T:=Sp.Tstat*Spool*Exp(0.8*Ln(Sig));
  Else Begin
     Pa:=Sp.Pwr*Spool*MinR(1.0,Sig/SigC);
     T:=MinR(Sp.Tstat*Spool*MinR(1.0,Sig/SigC),0.8*Pa/MaxR(V,1.0));
     T:=T-0.08*Sp.Tstat*(1.0-Spool)*MinR(V/50.0,1.0);
    End;
 End;
 If(Sp.Boost>0.0)and(Spool>0.9)and(V<Sp.BoostV)Then T:=T+Sp.Boost;
 ThrustFun:=T;
End;

Procedure DoCrash(Var F:TFlt;Id:Integer);
Begin
 If F.Crashed Then Exit;
 F.Crashed:=True;
 F.CrashMsg:=Id;
 F.CrashT:=0.0;
 VSet(F.V,0.0,0.0,0.0);
 F.AP:=False;
End;

Procedure RotateZ(Var A:TVec;C,S:Real);
Var
 X,Y:Real;
Begin
 X:=A.X; Y:=A.Y;
 A.X:=X*C+Y*S;
 A.Y:=-X*S+Y*C;
End;

{ Compte rendu de la pose }
Procedure TouchdownReport(Sink:Real;Const Sp:TSpec;OnWater:Boolean);
Var
 Fpm:LongInt;
 Rate,Loc:String;
 Col,Ap:Integer;
Begin
 TouchedDown:=True;
 Fpm:=Round(Sink*FT*60.0);
 If Sink<1.0 Then Begin Rate:=Tr(T_EXCEL); Col:=LightGreen; End Else
 If Sink<2.0 Then Begin Rate:=Tr(T_GOOD);  Col:=LightGreen; End Else
 If Sink<Sp.CrashVS*0.7 Then Begin Rate:=Tr(T_FIRM); Col:=Yellow; End
 Else Begin Rate:=Tr(T_HARD); Col:=LightRed; End;
 If OnWater Then Loc:=Tr(T_WATER) Else
 If OnRunway(Fl.P.X,Fl.P.Y,Ap) Then Loc:=Tr(T_ONRWY) Else Loc:=Tr(T_OFF);
 SetMsg(Tr(T_TD)+' : '+IntStr(Fpm)+' ft/min - '+Rate+' ('+Loc+')',
        Col,7.0);
End;

{ Un pas de simulation physique }
Procedure StepPhysics(Var F:TFlt;Dt:Real);
Var
 Sp:TSpec;
 M,Rho,V,Q,Al,Be,CL,CD,Lm,Dm,Ym,Tm,FlapF,GearF,Ce,Ce2,Tgt:Real;
 Vf,Vr,Vu,Tmp,Tur,TCeil:Real;
 Va,Vh,Ll,Acc,OldF,OldR,OldU,Td:TVec;
 Ps,Th,Rl,Pr,Qr,Yr,Gam:Real;
 Stall,SWarn:Boolean;
 Hgt,TerH,Heff,Mu,Nf,Hs,Sp2,Sink,Yg,Fx,Fy,Fn:Real;
 ABf,Idle,Gf,AGL:Real;
 Wat:Boolean;
 I:Integer;
Begin
 If F.Crashed Then Exit;
 Sp:=Specs[F.Spec];
 TerH:=TerrainH(F.P.X,F.P.Y);

 { train d'atterrissage }
 If Sp.Retract Then Begin
  If F.GearDn Then F.GearPos:=MinR(1.0,F.GearPos+0.25*Dt)
              Else F.GearPos:=MaxR(0.0,F.GearPos-0.25*Dt);
 End
  Else
 F.GearPos:=1.0;

 { remorquage des planeurs : largage a 600 m }
 If Sp.Tow and(F.Thr>0.0)and(F.P.Z-TerH>600.0)Then Begin
  F.Thr:=0.0;
  F.TowDone:=True;
  SetMsg(Tr(W_TOWREL),LightCyan,4.0);
 End;

 { moteur et carburant }
 Tgt:=F.Thr;
 If F.Fuel<=0.0 Then Tgt:=0.0;
 F.Spool:=F.Spool+(Tgt-F.Spool)*MinR(1.0,Dt/Sp.SpoolT);
 ABf:=0.0;
 If Sp.Ab Then ABf:=Clamp((F.Spool-0.85)/0.15,0.0,1.0);
 If Sp.Cat in['R','H','G']Then Idle:=0.0 Else Idle:=0.08;
 If(F.Fuel>0.0)and(Sp.FuelFlow>0.0)Then Begin
  F.Fuel:=F.Fuel-Sp.FuelFlow*(Idle+(1.0-Idle)*F.Spool)*(1.0+1.4*ABf)*Dt;
  If F.Fuel<0.0 Then F.Fuel:=0.0;
 End;

 M:=Sp.Empty+F.Fuel;
 Rho:=Density(F.P.Z);

 { vitesse par rapport a l'air }
 Va.X:=F.V.X-Wind.X; Va.Y:=F.V.Y-Wind.Y; Va.Z:=F.V.Z-Wind.Z;
 V:=Sqrt(Va.X*Va.X+Va.Y*Va.Y+Va.Z*Va.Z);
 If V<0.5 Then V:=0.5;
 Vh.X:=Va.X/V; Vh.Y:=Va.Y/V; Vh.Z:=Va.Z/V;
 If V<1.0 Then VSet(Vh,F.F.X,F.F.Y,F.F.Z);
 Vf:=Dot(Va,F.F); Vr:=Dot(Va,F.R); Vu:=Dot(Va,F.U);
 If V<1.0 Then Begin Vf:=1.0; Vr:=0.0; Vu:=0.0; End;
 Al:=ATan2(-Vu,Vf);
 Be:=ATan2(Vr,Sqrt(Vf*Vf+Vu*Vu));
 F.Mach:=V/SoundSpeed(F.P.Z);
 F.IAS:=V*Sqrt(Rho/1.225);
 Q:=0.5*Rho*V*V;
 FlapF:=0.0;
 If Sp.HasFlaps Then FlapF:=F.Flaps/3.0;
 GearF:=0.0;
 If Sp.Retract Then GearF:=F.GearPos;
 Aero(Sp,Al,FlapF,GearF,F.Mach,CL,CD,Stall,SWarn);
 CD:=CD*(1.0+0.03*WxRain);
 { effet de sol }
 AGL:=F.P.Z-TerH-Sp.GearH;
 Gf:=Clamp(1.0-AGL/Sp.Span,0.0,1.0)*Sp.GroundFx;
 CL:=CL*(1.0+Gf);
 CD:=CD*(1.0-0.5*Gf);
 F.Alpha:=Al; F.Beta:=Be;
 F.Stalled:=(Stall or SWarn)and(Sp.Cat<>'C');
 Lm:=Q*Sp.S*CL;
 Dm:=Q*Sp.S*CD;
 Ym:=-Q*Sp.S*0.6*Be;

 { direction de la portance }
 Tmp:=Dot(F.U,Vh);
 Ll.X:=F.U.X-Tmp*Vh.X; Ll.Y:=F.U.Y-Tmp*Vh.Y; Ll.Z:=F.U.Z-Tmp*Vh.Z;
 If Sqrt(Dot(Ll,Ll))>0.05 Then VNormalize(Ll)
                          Else Ll:=F.U;

 Tm:=ThrustFun(Sp,F.Spool,V,Rho,F.Mach);

 If Sp.Cat='C' Then Td:=F.U Else Td:=F.F;
 Acc.X:=(Lm*Ll.X-Dm*Vh.X+Ym*F.R.X+Tm*Td.X)/M;
 Acc.Y:=(Lm*Ll.Y-Dm*Vh.Y+Ym*F.R.Y+Tm*Td.Y)/M;
 Acc.Z:=(Lm*Ll.Z-Dm*Vh.Z+Ym*F.R.Z+Tm*Td.Z)/M-G0;
 F.GLoad:=(Lm*Dot(Ll,F.U)-Dm*Dot(Vh,F.U)+Tm*Dot(Td,F.U))/(M*G0);

 { turbulence (vent et meteo) }
 If Turb>0.0 Then Begin
  Tur:=Turb;
  If Turb>2.0 Then TCeil:=9000.0 Else TCeil:=3000.0;
  If F.P.Z<TCeil Then Begin
   Acc.X:=Acc.X+(RandR-0.5)*Tur;
   Acc.Y:=Acc.Y+(RandR-0.5)*Tur;
   Acc.Z:=Acc.Z+(RandR-0.5)*Tur*1.5;
  End;
 End;

 { vitesses de rotation }
 Ce:=Clamp(V*V/(Sp.Vref*Sp.Vref),0.02,1.2);
 Ce2:=Clamp(V*V/(Sp.Vref*Sp.Vref),0.05,1.0);
 Gam:=ArcSin(Clamp(Vh.Z,-1.0,1.0));
 Qr:=(Sp.Kq*F.Elev+Sp.Ks*(Sp.AlphaTrim-Al-0.12*Gam))*Ce;
 AxesToEuler(F.F,F.R,F.U,Ps,Th,Rl);
 Pr:=Sp.PMax*F.Ail*Ce-0.5*Be*Ce2;
 If F.Assist and(Abs(F.Ail)<0.05)and(Abs(Rl)<1.3)Then
  Pr:=Pr-0.35*Sin(Rl)*Ce2;
 Yr:=Sp.Krud*F.Rud*Ce+Sp.Kw*Be*Ce2;
 If Sp.Cat='C' Then Begin
  { helicoptere : pas de stabilite aerodynamique }
  Qr:=Sp.Kq*F.Elev;
  Pr:=Sp.PMax*F.Ail;
  Yr:=Sp.Krud*F.Rud+Sp.Kw*Be;
  If F.Assist Then Begin
   If Abs(F.Elev)<0.05 Then Qr:=Qr-1.2*Sin(Th);
   If Abs(F.Ail)<0.05 Then Pr:=Pr-1.2*Sin(Rl);
  End;
 End;
 If F.OnGround Then Qr:=Qr-0.8*Th;

 OldF:=F.F; OldR:=F.R; OldU:=F.U;
 F.F.X:=OldF.X+(Qr*OldU.X+Yr*OldR.X)*Dt;
 F.F.Y:=OldF.Y+(Qr*OldU.Y+Yr*OldR.Y)*Dt;
 F.F.Z:=OldF.Z+(Qr*OldU.Z+Yr*OldR.Z)*Dt;
 F.R.X:=OldR.X+(-Pr*OldU.X-Yr*OldF.X)*Dt;
 F.R.Y:=OldR.Y+(-Pr*OldU.Y-Yr*OldF.Y)*Dt;
 F.R.Z:=OldR.Z+(-Pr*OldU.Z-Yr*OldF.Z)*Dt;
 Orthonormalize(F.F,F.R,F.U);

 { integration }
 F.V.X:=F.V.X+Acc.X*Dt;
 F.V.Y:=F.V.Y+Acc.Y*Dt;
 F.V.Z:=F.V.Z+Acc.Z*Dt;
 F.P.X:=F.P.X+F.V.X*Dt;
 F.P.Y:=F.P.Y+F.V.Y*Dt;
 F.P.Z:=F.P.Z+F.V.Z*Dt;

 { contact avec le sol }
 TerH:=TerrainH(F.P.X,F.P.Y);
 If Sp.Retract and(F.GearPos<0.85)Then Begin
  If Sp.BellyH>0.0 Then Heff:=Sp.BellyH Else Heff:=0.4*Sp.GearH;
 End
  Else Heff:=Sp.GearH;
 Hgt:=F.P.Z-Heff-TerH;
 If Hgt>1.5 Then F.Air:=True;
 If Hgt<=0.001 Then Begin
  If F.Air Then Begin
   F.Air:=False;
   Sink:=-F.V.Z;
   AxesToEuler(F.F,F.R,F.U,Ps,Th,Rl);
   Wat:=InLake(F.P.X,F.P.Y);
   If TerH>4.0 Then DoCrash(F,C_TERRAIN) Else
   If Wat and(Not Sp.Float)Then DoCrash(F,C_WATER) Else
   If Sink>Sp.CrashVS*1.5 Then DoCrash(F,C_HARD) Else
   If Abs(Rl)>Sp.MaxBank Then DoCrash(F,C_WING) Else
   If Th<-0.15 Then DoCrash(F,C_NOSE) Else
   If Sp.Retract and(F.GearPos<0.85)Then Begin
    If Sink>2.5 Then DoCrash(F,C_HARD) Else Begin
     F.Belly:=True;
     SetMsg(Tr(C_BELLY),LightRed,8.0);
    End;
   End
    Else
   If Sp.Float and(Not Wat)and(Not Sp.Amph)Then Begin
    F.Belly:=True;
    SetMsg(Tr(C_HULL),LightRed,8.0);
   End
    Else
   TouchdownReport(Sink,Sp,Wat);
  End;
  If Not F.Crashed Then Begin
   F.OnGround:=True;
   F.P.Z:=TerH+Heff;
   If F.V.Z<0.0 Then F.V.Z:=0.0;
   Wat:=InLake(F.P.X,F.P.Y);

   { assiette : roulis nul, tangage entre 0 et la garde au sol }
   AxesToEuler(F.F,F.R,F.U,Ps,Th,Rl);
   If Th<0.0 Then Th:=0.0;
   If Th>Sp.TailAng Then Begin
    Th:=Sp.TailAng;
    If MsgTime<=0.0 Then SetMsg(Tr(W_TAIL),LightRed,2.0);
   End;
   EulerToAxes(Ps,Th,0.0,F.F,F.R,F.U);

   { direction par la roue avant }
   Hs:=Sqrt(F.V.X*F.V.X+F.V.Y*F.V.Y);
   If Not F.Belly Then Begin
    Yg:=F.Rud*0.5*MinR(1.0,Hs/8.0)/(1.0+Sqr(Hs/45.0));
    RotateZ(F.F,Cos(Yg*Dt),Sin(Yg*Dt));
    RotateZ(F.R,Cos(Yg*Dt),Sin(Yg*Dt));
    RotateZ(F.U,Cos(Yg*Dt),Sin(Yg*Dt));
   End;
   Fx:=F.F.X; Fy:=F.F.Y;
   Fn:=Sqrt(Fx*Fx+Fy*Fy);
   If Fn>0.01 Then Begin
    Fx:=Fx/Fn; Fy:=Fy/Fn;
    Sp2:=F.V.X*Fx+F.V.Y*Fy;
    If Sp2<0.0 Then Sp2:=0.0;
    If Wat and Sp.Float Then Mu:=0.03+0.0003*Hs Else
    If F.Belly Then Mu:=0.45 Else
    If OnPaved(F.P.X,F.P.Y)Then Mu:=0.02+0.025*WxRain
                           Else Mu:=0.07+0.04*WxRain;
    If Sp.Cat='C' Then Mu:=0.15;
    If F.Brakes and(Not F.Belly)and(Not Wat)Then
     Mu:=Mu+Sp.BrakeMu*(1.0-0.55*WxRain);
    Nf:=Clamp(1.0-Lm*Ll.Z/(M*G0),0.0,1.0);
    Sp2:=Sp2-Mu*Nf*G0*Dt;
    If Sp2<0.0 Then Sp2:=0.0;
    F.V.X:=Sp2*Fx;
    F.V.Y:=Sp2*Fy;
   End;
  End;
 End
  Else
 If Hgt>0.3 Then F.OnGround:=False;

 { collision avec les batiments }
 If Not F.Crashed Then
  For I:=0 to NBld-1 do
   If(Abs(F.P.X-Blds[I].X)<Blds[I].W/2.0+3.0)and
     (Abs(F.P.Y-Blds[I].Y)<Blds[I].D/2.0+3.0)and
     (F.P.Z-Heff<Blds[I].Z0+Blds[I].H)and
     (F.P.Z+2.0>Blds[I].Z0)Then DoCrash(F,C_BUILDING);

 { rupture de la structure }
 If Not F.Crashed Then Begin
  If(F.GLoad>Sp.NLim*1.7)or(F.GLoad<-Sp.NLim*0.8)Then DoCrash(F,C_OVERG)
  Else
  If(F.IAS>Sp.Vne*1.4)or((F.Mach>Sp.McritW+0.25)and(Sp.WaveK>0.3))Then
   DoCrash(F,C_OVERSPD);
 End;
 F.FlightT:=F.FlightT+Dt;
End;

{ ------------------------------------------------------------------ }
{ Pilote automatique                                                 }
{ ------------------------------------------------------------------ }

Procedure UpdateAutopilot(Var F:TFlt;Dt:Real);
Var
 Sp:TSpec;
 Ph,Th,Ps,Err,BankCmd,Pd,Ce,V,Vt,Gam,GamD,VsDes,Q,Rho,M,FlapF,Cf,
 CLreq,AlphaReq,ElevFF,Cmax,Vs1,Vmin:Real;
Begin
 Sp:=Specs[F.Spec];
 If F.OnGround or F.Crashed or(Sp.Cat='C')Then Begin
  F.AP:=False;
  Exit;
 End;
 AxesToEuler(F.F,F.R,F.U,Ps,Th,Ph);
 V:=Sqrt(Sqr(F.V.X-Wind.X)+Sqr(F.V.Y-Wind.Y)+Sqr(F.V.Z-Wind.Z));
 If V<10.0 Then V:=10.0;
 Vt:=Sqrt(F.V.X*F.V.X+F.V.Y*F.V.Y+F.V.Z*F.V.Z);
 If Vt<10.0 Then Vt:=10.0;
 Ce:=Clamp(V*V/(Sp.Vref*Sp.Vref),0.02,1.2);

 { cap : inclinaison commandee puis ailerons }
 Err:=WrapPi(F.APHdg*Pi/180.0-Ps);
 BankCmd:=Clamp(Err*1.1,-0.45,0.45);
 Pd:=1.2*(BankCmd-Ph);
 F.Ail:=Clamp(Pd/(Sp.PMax*Ce),-1.0,1.0);
 F.Rud:=0.0;

 { altitude : vitesse verticale puis profondeur }
 M:=Sp.Empty+F.Fuel;
 Rho:=Density(F.P.Z);
 Q:=0.5*Rho*V*V;
 FlapF:=0.0;
 If Sp.HasFlaps Then FlapF:=F.Flaps/3.0;
 Cmax:=Sp.CLmax+(Sp.CLmaxF-Sp.CLmax)*FlapF;
 Vs1:=Sqrt(2.0*M*G0/(1.225*Sp.S*Cmax));
 Vmin:=1.25*Vs1;
 VsDes:=Clamp(0.12*(F.APAlt-F.P.Z),-Sp.VsMax,Sp.VsMax);
 If(V<Vmin)and(VsDes>0.0)Then VsDes:=0.0;
 Gam:=ArcSin(F.V.Z/Vt);
 GamD:=ArcSin(Clamp(VsDes/Vt,-0.5,0.5));
 Cf:=0.8*(Sp.CLmaxF-Sp.CLmax)*FlapF;
 CLreq:=M*G0*Cos(Gam)/(Q*Sp.S*MaxR(0.3,Cos(Ph)));
 CLreq:=Clamp(CLreq,-0.5,Cmax*0.85);
 AlphaReq:=(CLreq-Cf)/Sp.CLa+Sp.Alpha0;
 ElevFF:=(AlphaReq-Sp.AlphaTrim)*Sp.Ks/Sp.Kq;
 If Not Sp.Tow Then F.Elev:=Clamp(ElevFF+5.0*(GamD-Gam),-1.0,1.0);

 { vitesse : automanette }
 If Not Sp.Tow Then Begin
  F.Thr:=Clamp(F.Thr+0.01*(F.APSpd-V)*Dt,0.0,1.0);
 End;
End;
{ ------------------------------------------------------------------ }
{ Meteo : ensoleille, nuageux, pluie, orage, tornade, aleatoire      }
{ ------------------------------------------------------------------ }

Const
 { valeurs cibles de chaque condition (soleil, nuageux, pluie, orage, tornade) }
 T_COVER : Array[0..4] Of Real = (0.0,1.0,1.0,1.0,0.85);
 T_CEIL  : Array[0..4] Of Real = (1.0,0.55,0.33,0.38,0.40);
 T_RAIN  : Array[0..4] Of Real = (0.0,0.0,0.6,1.0,0.35);
 T_DARK  : Array[0..4] Of Real = (0.0,0.18,0.5,1.0,0.9);
 T_VIS   : Array[0..4] Of Real = (40000.0,18000.0,7000.0,4000.0,6000.0);
 T_TURB  : Array[0..4] Of Real = (0.0,0.5,1.0,3.2,3.0);
 T_WIND  : Array[0..4] Of Real = (0.0,4.0,7.0,14.0,12.0);

{ Intensite de l'orage (0 a 1) d'apres la noirceur du ciel }
Function StormK:Real;
Begin
 StormK:=Clamp((WxDark-0.4)/0.6,0.0,1.0);
End;

{ Fraction de ciel nuageux (0 a 1) }
Function CloudyK:Real;
Begin
 CloudyK:=Clamp(WxCover,0.0,1.0);
End;

{ Nombre de nuages affiches }
Function CloudCount:Integer;
Begin
 CloudCount:=Round(8.0+(MAX_CLD-8)*CloudyK);
End;

{ Position d'un nuage : le champ se repete tous les CLOUD_CELL metres
  autour de l'avion ; l'altitude et la taille suivent la meteo }
Procedure CloudPos(I:Integer;Const PP:TVec;Var X,Y,Z,R:Real);
Begin
 X:=Clds[I].X+CLOUD_CELL*Round((PP.X-Clds[I].X)/CLOUD_CELL);
 Y:=Clds[I].Y+CLOUD_CELL*Round((PP.Y-Clds[I].Y)/CLOUD_CELL);
 Z:=MaxR(350.0,Clds[I].Z*WxCeil);
 R:=Clds[I].R*(1.0+0.8*CloudyK);
End;

Procedure SpawnTornado(RX,RY:Real);
Var
 A:Real;
Begin
 A:=RandR*2.0*Pi;
 TorX:=RX+Cos(A)*7500.0;
 TorY:=RY+Sin(A)*7500.0;
 A:=RandR*2.0*Pi;
 TorVX:=Cos(A)*7.0;
 TorVY:=Sin(A)*7.0;
 TorOn:=True;
End;

{ Fixe la condition meteo ; Instant : les valeurs courantes sautent a la cible }
Procedure SetWeather(RX,RY:Real;K:Integer;Instant:Boolean);
Begin
 Wx:=K;
 If K=WX_TORN Then SpawnTornado(RX,RY) Else TorOn:=False;
 If Instant Then Begin
  WxCover:=T_COVER[K]; WxCeil:=T_CEIL[K]; WxRain:=T_RAIN[K];
  WxDark:=T_DARK[K]; WxVis:=T_VIS[K]; WxTurb:=T_TURB[K];
  WxWindMin:=T_WIND[K];
 End;
End;

{ Vent de base : reglage du menu, releve au minimum impose par la meteo }
Procedure ComputeWindBase;
Var
 S,D:Real;
Begin
 Case OptWind of
  1:Begin S:=8.0/KT;  D:=250.0; End;
  2:Begin S:=20.0/KT; D:=300.0; End;
  Else Begin S:=0.0; D:=270.0; End;
 End;
 If WxWindMin>S Then S:=WxWindMin;
 VSet(WindBase,-Sin(D*Pi/180.0)*S,-Cos(D*Pi/180.0)*S,0.0);
End;

{ Preparation de la meteo au debut du vol }
Procedure InitWeather(RX,RY:Real);
Var
 K:Integer;
Begin
 K:=OptWeather;
 If K>=WX_RAND Then K:=Random(5);
 TorOn:=False;
 SetWeather(RX,RY,K,True);
 WxTime:=0.0;
 WxNext:=150.0+Random(150);
 FlashT:=0.0;
 LightT:=3.0+Random(5);
 TorDist:=1E9;
 Turb:=0.0;
 ComputeWindBase;
 Wind:=WindBase;
End;

{ Nouvel eclair : un trait de la base des nuages au sol }
Procedure NewBolt(Const P:TVec);
Var
 A,D,X,Y,Top:Real;
 K:Integer;
Begin
 A:=RandR*2.0*Pi;
 D:=2500.0+RandR*4500.0;
 X:=P.X+Cos(A)*D;
 Y:=P.Y+Sin(A)*D;
 Top:=MaxR(450.0,1900.0*WxCeil);
 For K:=0 to 8 do Begin
  VSet(Bolt[K],X+(RandR-0.5)*260.0*Ord(K>0)*Ord(K<8),
       Y+(RandR-0.5)*260.0*Ord(K>0)*Ord(K<8),Top*(1.0-K/8.0));
 End;
End;

{ Mise a jour de la meteo et de ses effets sur l'avion (Dt en secondes) }
Procedure UpdateWeather(Var F:TFlt;Dt:Real);
Var
 K,I:Integer;
 Bl,Gust,Wz,Win,WM,SK,Dx,Dy,D,Sd,Pull,Tang,Up,Z,T:Real;
Begin
 T:=F.FlightT;
 WxTime:=WxTime+Dt;
 { fondu vers la condition cible }
 Bl:=MinR(1.0,Dt*0.12);
 WxCover:=WxCover+(T_COVER[Wx]-WxCover)*Bl;
 WxCeil:=WxCeil+(T_CEIL[Wx]-WxCeil)*Bl;
 WxRain:=WxRain+(T_RAIN[Wx]-WxRain)*Bl;
 WxDark:=WxDark+(T_DARK[Wx]-WxDark)*Bl;
 WxVis:=WxVis+(T_VIS[Wx]-WxVis)*Bl;
 WxTurb:=WxTurb+(T_TURB[Wx]-WxTurb)*Bl;
 WxWindMin:=WxWindMin+(T_WIND[Wx]-WxWindMin)*Bl;
 { changement de meteo en vol (mode aleatoire) }
 If(OptWeather>=WX_RAND)and(WxTime>WxNext)Then Begin
  K:=Random(4);
  If K>=Wx Then Inc(K);
  SetWeather(F.P.X,F.P.Y,K,False);
  WxTime:=0.0;
  WxNext:=150.0+Random(180);
  SetMsg(Tr(W_WXCHG)+' : '+Tr(M_WX_SUN+K),Yellow,5.0);
 End;
 ComputeWindBase;
 SK:=StormK;
 { rafales et courants verticaux }
 Gust:=1.0+(0.15*WxRain+0.5*SK)*Sin(T*0.9)*Sin(T*0.37+1.3);
 Wind.X:=WindBase.X*Gust;
 Wind.Y:=WindBase.Y*Gust;
 Wz:=0.0;
 If SK>0.05 Then Begin
  Win:=Clamp((F.P.Z-150.0)/400.0,0.0,1.0)*Clamp((7000.0-F.P.Z)/800.0,0.0,1.0);
  Wz:=11.0*SK*Sin(F.P.X/1900.0+T*0.23)*Cos(F.P.Y/2400.0-T*0.17)*Win;
 End;
 Wind.Z:=Wz;
 { turbulence }
 WM:=Sqrt(WindBase.X*WindBase.X+WindBase.Y*WindBase.Y);
 Turb:=0.0;
 If WM>0.1 Then Turb:=0.6;
 If WM>7.0 Then Turb:=1.6;
 If WxTurb>Turb Then Turb:=WxTurb;
 { eclairs }
 If FlashT>0.0 Then FlashT:=FlashT-Dt;
 If SK>0.45 Then Begin
  LightT:=LightT-Dt;
  If LightT<=0.0 Then Begin
   FlashT:=0.3;
   LightT:=1.5+RandR*6.0/SK;
   NewBolt(F.P);
  End;
 End;
 { tornade }
 TorDist:=1E9;
 If TorOn Then Begin
  Sd:=Sqrt(TorVX*TorVX+TorVY*TorVY);
  D:=ArcTan(TorVY/(TorVX+1E-6));
  If TorVX<0.0 Then D:=D+Pi;
  D:=D+(RandR-0.5)*0.12*Dt;
  TorVX:=Cos(D)*Sd;
  TorVY:=Sin(D)*Sd;
  TorX:=TorX+TorVX*Dt;
  TorY:=TorY+TorVY*Dt;
  Dx:=F.P.X-TorX;
  Dy:=F.P.Y-TorY;
  D:=Sqrt(Dx*Dx+Dy*Dy);
  If D>45000.0 Then SpawnTornado(F.P.X,F.P.Y)
  Else Begin
   TorDist:=D;
   Z:=F.P.Z;
   If(D<2500.0)and(Z<3000.0)and(Not F.Crashed)Then Begin
    Sd:=Sqr(1.0-D/2500.0);
    Win:=Clamp((2800.0-Z)/700.0,0.0,1.0);
    Pull:=30.0*Sd*Win;
    Tang:=45.0*Sd*Win;
    Up:=28.0*Sd*Win;
    If D<1.0 Then D:=1.0;
    F.V.X:=F.V.X+(-Dx/D*Pull-Dy/D*Tang)*Dt;
    F.V.Y:=F.V.Y+(-Dy/D*Pull+Dx/D*Tang)*Dt;
    F.V.Z:=F.V.Z+Up*Dt;
    If(D<150.0)and(Z<2400.0)Then DoCrash(F,C_TORNADO);
   End;
  End;
 End;
End;
{ ------------------------------------------------------------------ }
{ Preparation du vol                                                 }
{ ------------------------------------------------------------------ }

{ Regle manette et profondeur pour un vol stabilise (vitesse V, pente Gam) }
Procedure TrimFlight(Var F:TFlt;V:Real;Var Gam:Real);
Var
 Sp:TSpec;
 M,Rho,Q,CL,CD,Al,Cf,FlapF,GearF,Treq,Mach,S0,S1,Sm:Real;
 Stall,SW:Boolean;
 I:Integer;
Begin
 Sp:=Specs[F.Spec];
 M:=Sp.Empty+F.Fuel;
 Rho:=Density(F.P.Z);
 Q:=0.5*Rho*V*V;
 Mach:=V/SoundSpeed(F.P.Z);
 FlapF:=0.0;
 If Sp.HasFlaps Then FlapF:=F.Flaps/3.0;
 GearF:=0.0;
 If Sp.Retract Then GearF:=F.GearPos;
 CL:=M*G0*Cos(Gam)/(Q*Sp.S);
 Cf:=0.8*(Sp.CLmaxF-Sp.CLmax)*FlapF;
 Al:=(CL-Cf)/Sp.CLa+Sp.Alpha0;
 Aero(Sp,Al,FlapF,GearF,Mach,CL,CD,Stall,SW);
 If Sp.Tow Then Begin
  { planeur : vol plane, la pente est imposee par la finesse }
  Gam:=-ArcTan(CD/CL);
  CL:=M*G0*Cos(Gam)/(Q*Sp.S);
  Al:=(CL-Cf)/Sp.CLa+Sp.Alpha0;
  Aero(Sp,Al,FlapF,GearF,Mach,CL,CD,Stall,SW);
 End;
 Treq:=Q*Sp.S*CD+M*G0*Sin(Gam);
 S0:=0.0; S1:=1.0;
 For I:=1 to 24 do Begin
  Sm:=(S0+S1)/2.0;
  If ThrustFun(Sp,Sm,V,Rho,Mach)<Treq Then S0:=Sm Else S1:=Sm;
 End;
 F.Thr:=(S0+S1)/2.0;
 If Sp.Tow Then F.Thr:=0.0;
 F.Spool:=F.Thr;
 F.Elev:=Clamp((Al-Sp.AlphaTrim+0.12*Gam)*Sp.Ks/Sp.Kq,-1.0,1.0);
 F.Alpha:=Al;
End;

Procedure SetupFlight(Var F:TFlt);
Var
 Sp:TSpec;
 X,Y,Hdg,Psi,Dist,Spd,Gam,Cr:Real;
 Ap:Integer;
Begin
 FillChar(F,SizeOf(F),0);
 LoadAircraft(OptPlane);
 ModelPrepare(Specs[SLOT_CUR]);
 F.Spec:=SLOT_CUR;
 Sp:=Specs[F.Spec];
 F.Fuel:=Sp.FuelCap*Sp.FuelFrac;
 F.Assist:=(OptAssist=1);
 F.GearDn:=True;
 F.GearPos:=1.0;
 Night:=(OptNight=1);

 { meteo et vent (la tornade apparait a 7,5 km de l'aeroport) }
 Ap:=OptAirport;
 InitWeather(Aps[Ap].X,Aps[Ap].Y);
 DestAp:=(Ap+1)mod NB_AIRPORT;
 RunwayEnd(Ap,0,X,Y,Hdg);
 Psi:=Hdg*Pi/180.0;

 Spd:=0.0;
 If(Sp.Cat='C')and(OptStart>0)Then Begin
  { helicoptere : vol stationnaire au-dessus de l'aeroport }
  If OptStart=1 Then Dist:=60.0 Else Dist:=400.0;
  VSet(F.P,X+Sin(Psi)*200.0,Y+Cos(Psi)*200.0,Dist);
  EulerToAxes(Psi,0.0,0.0,F.F,F.R,F.U);
  F.Thr:=Clamp((Sp.Empty+F.Fuel)*G0/(Sp.Tstat*Exp(0.8*Ln(Density(Dist)/1.225))),
               0.0,1.0);
  F.Spool:=F.Thr;
  F.Air:=True;
  F.GearDn:=True;
 End
  Else
 Case OptStart of
  0:Begin
     If Sp.Float and(Not Sp.Amph)Then Begin
      { depart sur l'eau, au bord ouest du premier lac }
      X:=Lakes[0].X-Lakes[0].RX*0.8;
      Y:=Lakes[0].Y;
      Psi:=Pi/2.0;
      VSet(F.P,X,Y,Sp.GearH);
     End
      Else
     VSet(F.P,X+Sin(Psi)*80.0,Y+Cos(Psi)*80.0,Sp.GearH);
     EulerToAxes(Psi,0.0,0.0,F.F,F.R,F.U);
     F.Brakes:=True;
     F.OnGround:=True;
     SetMsg(Tr(W_PARK),Yellow,6.0);
    End;
  1:Begin
     Dist:=9000.0;
     Gam:=-3.0*Pi/180.0;
     If Sp.Retract Then Begin
      F.GearDn:=False; F.GearPos:=0.0;
     End;
     If Sp.HasFlaps Then F.Flaps:=2;
     Spd:=1.35*Sqrt(2.0*(Sp.Empty+F.Fuel)*G0/
          (1.225*Sp.S*(Sp.CLmax+(Sp.CLmaxF-Sp.CLmax)*F.Flaps/3.0)));
     VSet(F.P,X-Sin(Psi)*Dist,Y-Cos(Psi)*Dist,Dist*Tan(3.0*Pi/180.0)+20.0);
     TrimFlight(F,Spd,Gam);
     EulerToAxes(Psi,Gam+F.Alpha,0.0,F.F,F.R,F.U);
     VSet(F.V,Sin(Psi)*Cos(Gam)*Spd,Cos(Psi)*Cos(Gam)*Spd,Sin(Gam)*Spd);
     F.V.X:=F.V.X+Wind.X; F.V.Y:=F.V.Y+Wind.Y;
     F.Air:=True;
    End;
  Else Begin
     VSet(F.P,X+Sin(Psi)*100.0,Y+Cos(Psi)*100.0,1500.0);
     Spd:=MinR(0.62*Sp.Vne,0.85*Sp.McritW*SoundSpeed(1500.0));
     Cr:=Sqrt(2.0*(Sp.Empty+F.Fuel)*G0/(1.225*Sp.S*Sp.CLmax));
     Spd:=MaxR(Spd,1.4*Cr);
     If Sp.Retract Then Begin
      F.GearDn:=False; F.GearPos:=0.0;
     End;
     Gam:=0.0;
     TrimFlight(F,Spd,Gam);
     EulerToAxes(Psi,Gam+F.Alpha,0.0,F.F,F.R,F.U);
     VSet(F.V,Sin(Psi)*Cos(Gam)*Spd,Cos(Psi)*Cos(Gam)*Spd,Sin(Gam)*Spd);
     F.V.X:=F.V.X+Wind.X; F.V.Y:=F.V.Y+Wind.Y;
     F.Air:=True;
    End;
 End;
 F.APSpd:=Spd;
 F.APAlt:=F.P.Z;
 F.APHdg:=Hdg;
 ViewMode:=VIEW_COCKPIT;
 Paused:=False;
 TouchedDown:=False;
 StopShown:=False;
End;

{ ------------------------------------------------------------------ }
{ Decollage automatique                                              }
{ ------------------------------------------------------------------ }

Const
 ATO_OFF   = 0;
 ATO_ROLL  = 1;
 ATO_ROT   = 2;
 ATO_CLIMB = 3;
 ATO_AGL   = 250.0;     { hauteur de fin du decollage, m }
 ATO_HELI  = 45.0;
 ATO_HUMAN = 8.0;

{ Vitesse de decrochage avec les volets et la masse courants }
Function StallSpeed(Const F:TFlt;Const Sp:TSpec):Real;
Var
 FlapF,Cmax:Real;
Begin
 FlapF:=0.0;
 If Sp.HasFlaps Then FlapF:=F.Flaps/3.0;
 Cmax:=Sp.CLmax+(Sp.CLmaxF-Sp.CLmax)*FlapF;
 StallSpeed:=Sqrt(2.0*(Sp.Empty+F.Fuel)*G0/(1.225*Sp.S*Cmax));
End;

{ Fin du decollage automatique : le pilote reprend les commandes. Quand
  le decollage est mene a son terme (Trim), l'avion est d'abord regle en
  vol stabilise (manette et profondeur) pour ne pas lui laisser une
  assiette de montee brutale }
Procedure EndAutoTakeoff(Var F:TFlt;Trim:Boolean);
Var
 Sp:TSpec;
 Va:TVec;
 V,Gam,Thr0:Real;
Begin
 If F.ATO=ATO_OFF Then Exit;
 Sp:=Specs[F.Spec];
 If Trim and(Sp.Cat<>'C')and(Not F.OnGround)Then Begin
  Va.X:=F.V.X-Wind.X; Va.Y:=F.V.Y-Wind.Y; Va.Z:=F.V.Z-Wind.Z;
  V:=Sqrt(Va.X*Va.X+Va.Y*Va.Y+Va.Z*Va.Z);
  Thr0:=F.Thr;
  Gam:=0.03;
  TrimFlight(F,V,Gam);
  { le planeur reste remorque jusqu'au largage }
  If Sp.Tow Then Begin F.Thr:=Thr0; F.Spool:=Thr0; End;
 End;
 F.ATO:=ATO_OFF;
 F.AP:=False;
 F.ATOEnd:=7.0;
 SetMsg(Tr(W_TOMAN),LightGreen,5.0);
End;

{ Demarre le decollage automatique (avion au sol seulement) }
Procedure StartAutoTakeoff(Var F:TFlt);
Var
 Sp:TSpec;
Begin
 Sp:=Specs[F.Spec];
 If F.Crashed or(Not F.OnGround)or(F.ATO<>ATO_OFF)Then Begin
  If F.ATO=ATO_OFF Then SetMsg(Tr(W_TONO),Yellow,4.0);
  Exit;
 End;
 F.ATO:=ATO_ROLL;
 F.ATOHdg:=HeadingDeg(F.F);
 F.ATOAlt:=TerrainH(F.P.X,F.P.Y)+ATO_AGL;
 If Sp.Cat='C' Then F.ATOAlt:=TerrainH(F.P.X,F.P.Y)+ATO_HELI;
 { propulsion humaine : quelques metres au-dessus du sol suffisent }
 If Sp.Cat='H' Then F.ATOAlt:=TerrainH(F.P.X,F.P.Y)+ATO_HUMAN;
 F.ATOT:=0.0;
 F.ATOW:=0.0;
 F.ATOEnd:=0.0;
 F.Brakes:=False;
 F.Elev:=0.0; F.Ail:=0.0; F.Rud:=0.0;
 SetMsg(Tr(W_TOAUTO),LightCyan,4.0);
End;

{ Un pas du decollage automatique : roulage, rotation a Vr, puis le pilote
  automatique tient le cap et monte jusqu'a la hauteur de fin }
Procedure UpdateAutoTakeoff(Var F:TFlt;Dt:Real);
Var
 Sp:TSpec;
 Ps,Th,Ph,V,Vt,Ce,Vs,Vr,Qd,ThT,Hgt,Gam,Thov,Vzd:Real;
Begin
 If F.ATO=ATO_OFF Then Exit;
 Sp:=Specs[F.Spec];
 If F.Crashed Then Begin F.ATO:=ATO_OFF; Exit; End;
 F.ATOT:=F.ATOT+Dt;
 If(F.Fuel<=0.0)or(F.ATOT>420.0)Then Begin
  EndAutoTakeoff(F,False);
  Exit;
 End;
 AxesToEuler(F.F,F.R,F.U,Ps,Th,Ph);
 Hgt:=F.P.Z-TerrainH(F.P.X,F.P.Y)-Sp.GearH;
 F.Brakes:=False;

 { helicoptere : montee verticale puis vol stationnaire }
 If Sp.Cat='C' Then Begin
  Thov:=Clamp((Sp.Empty+F.Fuel)*G0/(Sp.Tstat*
         Exp(0.8*Ln(Density(F.P.Z)/1.225))),0.0,1.0);
  Vzd:=Clamp(0.25*(F.ATOAlt-F.P.Z),-1.0,3.0);
  F.Thr:=Clamp(Thov+0.12*(Vzd-F.V.Z),0.0,1.0);
  F.Rud:=Clamp(2.0*WrapPi(F.ATOHdg*Pi/180.0-Ps),-1.0,1.0);
  If F.P.Z>=F.ATOAlt-2.0 Then Begin
   F.Thr:=Thov;
   EndAutoTakeoff(F,True);
  End;
  Exit;
 End;

 V:=F.IAS;
 Vt:=Sqrt(F.V.X*F.V.X+F.V.Y*F.V.Y+F.V.Z*F.V.Z);
 If Vt<1.0 Then Vt:=1.0;
 Vs:=StallSpeed(F,Sp);
 Vr:=1.18*Vs;
 Ce:=Clamp(V*V/(Sp.Vref*Sp.Vref),0.02,1.2);

 Case F.ATO of
  ATO_ROLL,ATO_ROT:Begin
   F.Thr:=1.0;
   If Sp.HasFlaps and(F.Flaps<1)Then F.Flaps:=1;
   If(F.ATO=ATO_ROLL)and(V>=Vr)Then F.ATO:=ATO_ROT;
   ThT:=0.0;
   If F.ATO=ATO_ROT Then ThT:=MinR(0.15,0.85*Sp.TailAng);
   Gam:=ArcSin(Clamp(F.V.Z/Vt,-1.0,1.0));
   { assiette visee : on inverse l'equation de tangage de StepPhysics }
   Qd:=1.6*(ThT-Th);
   If F.OnGround Then Qd:=Qd+0.8*Th;
   F.Elev:=Clamp((Qd/Ce-Sp.Ks*(Sp.AlphaTrim-F.Alpha-0.12*Gam))/Sp.Kq,
                 -1.0,1.0);
   If F.OnGround Then Begin
    F.Rud:=Clamp(2.5*WrapPi(F.ATOHdg*Pi/180.0-Ps),-1.0,1.0);
    F.Ail:=0.0;
   End
    Else Begin
     F.Rud:=0.0;
     F.Ail:=Clamp(-2.0*Ph/(Sp.PMax*Ce),-1.0,1.0);
    End;
   If(F.ATO=ATO_ROT)and(Not F.OnGround)and(Hgt>3.0)Then Begin
    { en l'air : le pilote automatique prend la montee en charge }
    F.ATO:=ATO_CLIMB;
    F.AP:=True;
    F.APHdg:=F.ATOHdg;
    F.APAlt:=F.ATOAlt;
    F.APSpd:=MaxR(1.4*Vs,Vt);
   End;
  End;
  ATO_CLIMB:Begin
   If F.OnGround Then Begin
    F.ATO:=ATO_ROT;
    F.AP:=False;
   End
    Else Begin
     If Sp.Retract and F.GearDn and(Hgt>12.0)and(F.V.Z>1.0)Then
      F.GearDn:=False;
     If(Hgt>80.0)and(F.Flaps>0)Then Begin
      F.ATOW:=F.ATOW-Dt;
      If F.ATOW<=0.0 Then Begin
       Dec(F.Flaps);
       F.ATOW:=1.5;
      End;
     End;
     If Sp.Cat='H' Then Begin
      { propulsion humaine : quelques secondes en vol suffisent }
      F.ATOW:=F.ATOW+Dt;
      If(F.ATOW>6.0)or(F.P.Z>=F.ATOAlt-1.0)Then EndAutoTakeoff(F,True);
     End
      Else
     If F.P.Z>=F.ATOAlt-10.0 Then EndAutoTakeoff(F,True);
    End;
  End;
 End;
End;


{ ------------------------------------------------------------------ }
{ Meteo : couleurs du ciel, brume                                    }
{ ------------------------------------------------------------------ }

Function Mix(A,B,T:Real):Real;
Begin
 Mix:=A+(B-A)*T;
End;

{ Couleur du ciel (zenith) et de l'horizon, en RGB, selon la meteo }
Procedure WxSkyRGB(Var TR,TG,TB,HR,HG,HB:Real);
Var
 Cl,Dk:Real;
Begin
 Cl:=Clamp(WxCover*0.85+WxRain*0.4,0.0,1.0);
 Dk:=Clamp(WxDark,0.0,1.0);
 TR:=Mix(Mix(50.0,120.0,Cl),38.0,Dk);
 TG:=Mix(Mix(110.0,128.0,Cl),42.0,Dk);
 TB:=Mix(Mix(225.0,142.0,Cl),54.0,Dk);
 HR:=Mix(Mix(175.0,192.0,Cl),96.0,Dk);
 HG:=Mix(Mix(215.0,196.0,Cl),100.0,Dk);
 HB:=Mix(Mix(245.0,202.0,Cl),110.0,Dk);
End;

{ Couleur du ciel dans les modes a 16 couleurs }
Function WxSkyIdx:Integer;
Begin
 If WxDark>0.55 Then WxSkyIdx:=DarkGray Else
 If WxCover>0.5 Then WxSkyIdx:=LightGray
                Else WxSkyIdx:=LightCyan;
End;

Function WxFogIdx:Integer;
Begin
 If WxDark>0.55 Then WxFogIdx:=DarkGray Else WxFogIdx:=LightGray;
End;

{ Fraction de brume (0 a 1) pour un objet situe a la distance D }
Function FogAmount(D:Real):Real;
Var
 F:Real;
Begin
 F:=(D/WxVis-0.35)/0.65;
 If F<0.0 Then F:=0.0;
 If F>1.0 Then F:=1.0;
 FogAmount:=F*F;
End;

{ Couleur d'un objet eloigne : fondue dans la brume }
Function WxFogCol(Col:LongInt;D:Real):LongInt;
Var
 F,TR,TG,TB,HR,HG,HB:Real;
 R,G,B:LongInt;
 V:LongInt;
Begin
 F:=FogAmount(D);
 If(F<=0.01)or Night Then Begin WxFogCol:=Col; Exit; End;
 If F>0.55 Then WxFogCol:=WxFogIdx Else WxFogCol:=Col;
End;

{ Decoupage d'un polygone par le demi-plan A*x+B*y+C >= 0 }
Function ClipHalf(Var Src:TPoly2;N:Integer;Var Dst:TPoly2;A,B,C:Real):Integer;
Var
 I,J,M:Integer;
 Sv,Ev,T:Real;
Begin
 M:=0;
 For I:=0 to N-1 do Begin
  J:=(I+N-1)mod N;
  Sv:=A*Src[J].X+B*Src[J].Y+C;
  Ev:=A*Src[I].X+B*Src[I].Y+C;
  If(Sv>=0.0)<>(Ev>=0.0)Then Begin
   T:=Sv/(Sv-Ev);
   Dst[M].X:=Src[J].X+T*(Src[I].X-Src[J].X);
   Dst[M].Y:=Src[J].Y+T*(Src[I].Y-Src[J].Y);
   Inc(M);
  End;
  If Ev>=0.0 Then Begin
   Dst[M]:=Src[I];
   Inc(M);
  End;
 End;
 ClipHalf:=M;
End;

{ Remplit la bande de l'ecran situee entre les distances Lo et Hi
  (en pixels) de l'horizon : G = Ag*sx+Bg*sy+Cg, G<=0 cote sol.
  Sol = True : bande sous l'horizon ; sinon au-dessus. }
Procedure HazeBand(Ag,Bg,Cg,Gm,Lo,Hi:Real;Ground:Boolean;Col:LongInt);
Var
 P1,P2:TPoly2;
 N,I:Integer;
 Pts:Array[0..39] Of PointType;
Begin
 P1[0].X:=VX1; P1[0].Y:=VY1;
 P1[1].X:=VX2; P1[1].Y:=VY1;
 P1[2].X:=VX2; P1[2].Y:=VY2;
 P1[3].X:=VX1; P1[3].Y:=VY2;
 N:=4;
 If Ground Then Begin
  { -Hi*Gm <= G <= -Lo*Gm }
  N:=ClipHalf(P1,N,P2,Ag,Bg,Cg+Hi*Gm);
  If N<3 Then Exit;
  N:=ClipHalf(P2,N,P1,-Ag,-Bg,-Cg-Lo*Gm);
 End
  Else Begin
   { Lo*Gm <= G <= Hi*Gm }
   N:=ClipHalf(P1,N,P2,Ag,Bg,Cg-Lo*Gm);
   If N<3 Then Exit;
   N:=ClipHalf(P2,N,P1,-Ag,-Bg,-Cg+Hi*Gm);
  End;
 If N<3 Then Exit;
 For I:=0 to N-1 do Begin
  Pts[I].X:=Round(P1[I].X);
  Pts[I].Y:=Round(P1[I].Y);
 End;
 SetFillStyle(SolidFill,Col);
 SetColor(Col);
 FillPoly(N,Pts);
End;

{ Brume a l'horizon : plus epaisse quand la visibilite baisse }
Procedure DrawHaze(Ag,Bg,Cg:Real);
Var
 Gm,Hpx,TR,TG,TB,HR,HG,HB,T:Real;
 K,Nb:Integer;
 Col:LongInt;
Begin
 If Night or(WxVis>32000.0)Then Exit;
 Gm:=Sqrt(Ag*Ag+Bg*Bg);
 If Gm<1E-9 Then Exit;
 Hpx:=(14.0+(1.0-WxVis/40000.0)*75.0)*ViewW/640.0;
 WxSkyRGB(TR,TG,TB,HR,HG,HB);
 Nb:=1;
 For K:=Nb-1 downto 0 do Begin
  T:=(K+0.5)/Nb;
  Begin
   HazeBand(Ag,Bg,Cg,Gm,0.0,Hpx*0.45,True,WxFogIdx);
   HazeBand(Ag,Bg,Cg,Gm,0.0,Hpx*0.3,False,WxFogIdx);
  End;
 End;
End;
{ ------------------------------------------------------------------ }
{ Moteur 3D : projection, decoupage, polygones                      }
{ ------------------------------------------------------------------ }

Procedure ToCam(Const C:TCam;Const P:TVec;Var Q:TVec);
Var
 DX,DY,DZ:Real;
Begin
 DX:=P.X-C.P.X; DY:=P.Y-C.P.Y; DZ:=P.Z-C.P.Z;
 Q.X:=DX*C.R.X+DY*C.R.Y+DZ*C.R.Z;
 Q.Y:=DX*C.U.X+DY*C.U.Y+DZ*C.U.Z;
 Q.Z:=DX*C.F.X+DY*C.F.Y+DZ*C.F.Z;
End;

{ Projette un point ; retourne False s'il est derriere la camera }
Function Proj(Const C:TCam;Const P:TVec;Var SX,SY,Z:Real):Boolean;
Var
 Q:TVec;
Begin
 ToCam(C,P,Q);
 Z:=Q.Z;
 If Q.Z<NEAR_Z Then Proj:=False
 Else Begin
  SX:=C.CX+C.Foc*Q.X/Q.Z;
  SY:=C.CY-C.Foc*Q.Y/Q.Z;
  Proj:=True;
 End;
End;

{ Decoupage de Sutherland-Hodgman contre un cote du rectangle }
Function ClipSide(Var Src:TPoly2;N:Integer;Var Dst:TPoly2;Side:Integer;
                  Lim:Real):Integer;
Var
 I,M,J:Integer;
 Sc,Ec,T:Real;
 SIn,EIn:Boolean;
Begin
 M:=0;
 For I:=0 to N-1 do Begin
  J:=(I+N-1)mod N;
  If Side<2 Then Begin Sc:=Src[J].X; Ec:=Src[I].X; End
            Else Begin Sc:=Src[J].Y; Ec:=Src[I].Y; End;
  If Odd(Side)Then Begin SIn:=Sc<=Lim; EIn:=Ec<=Lim; End
              Else Begin SIn:=Sc>=Lim; EIn:=Ec>=Lim; End;
  If EIn<>SIn Then Begin
   T:=(Lim-Sc)/(Ec-Sc);
   Dst[M].X:=Src[J].X+T*(Src[I].X-Src[J].X);
   Dst[M].Y:=Src[J].Y+T*(Src[I].Y-Src[J].Y);
   Inc(M);
  End;
  If EIn Then Begin
   Dst[M]:=Src[I];
   Inc(M);
  End;
 End;
 ClipSide:=M;
End;

{ Remplit le polygone de l'ecran contenu dans ClipA[0..N-1] }
Procedure FillScreenPoly(N:Integer;Fill,Line:LongInt);
Var
 I:Integer;
 Pts:Array[0..39] Of PointType;
Begin
 N:=ClipSide(ClipA,N,ClipB,0,VX1);
 If N<3 Then Exit;
 N:=ClipSide(ClipB,N,ClipA,1,VX2);
 If N<3 Then Exit;
 N:=ClipSide(ClipA,N,ClipB,2,VY1);
 If N<3 Then Exit;
 N:=ClipSide(ClipB,N,ClipA,3,VY2);
 If N<3 Then Exit;
 For I:=0 to N-1 do Begin
  Pts[I].X:=Round(ClipA[I].X);
  Pts[I].Y:=Round(ClipA[I].Y);
 End;
 SetFillStyle(SolidFill,Fill);
 If Line>=0 Then SetColor(Line) Else SetColor(Fill);
 FillPoly(N,Pts);
End;

{ Polygone 3D plein, decoupe par le plan proche et par l'ecran }
Procedure DrawPoly3D(Const C:TCam;Var Pts:TPoly3;N:Integer;
                     Fill,Line:LongInt);
Var
 Cv,Cw:Array[0..31] Of TVec;
 I,M,J:Integer;
 T:Real;
 SIn,EIn:Boolean;
Begin
 For I:=0 to N-1 do ToCam(C,Pts[I],Cv[I]);
 M:=0;
 For I:=0 to N-1 do Begin
  J:=(I+N-1)mod N;
  SIn:=Cv[J].Z>=NEAR_Z;
  EIn:=Cv[I].Z>=NEAR_Z;
  If SIn<>EIn Then Begin
   T:=(NEAR_Z-Cv[J].Z)/(Cv[I].Z-Cv[J].Z);
   Cw[M].X:=Cv[J].X+T*(Cv[I].X-Cv[J].X);
   Cw[M].Y:=Cv[J].Y+T*(Cv[I].Y-Cv[J].Y);
   Cw[M].Z:=NEAR_Z;
   Inc(M);
  End;
  If EIn Then Begin
   Cw[M]:=Cv[I];
   Inc(M);
  End;
 End;
 If M<3 Then Exit;
 For I:=0 to M-1 do Begin
  ClipA[I].X:=C.CX+C.Foc*Cw[I].X/Cw[I].Z;
  ClipA[I].Y:=C.CY-C.Foc*Cw[I].Y/Cw[I].Z;
 End;
 FillScreenPoly(M,Fill,Line);
End;

Function ClipT(P,Q:Real;Var T0,T1:Real):Boolean;
Var
 R:Real;
Begin
 ClipT:=True;
 If P=0.0 Then Begin
  If Q<0.0 Then ClipT:=False;
 End
  Else
 Begin
  R:=Q/P;
  If P<0.0 Then Begin
   If R>T1 Then ClipT:=False Else If R>T0 Then T0:=R;
  End
   Else
  Begin
   If R<T0 Then ClipT:=False Else If R<T1 Then T1:=R;
  End;
 End;
End;

{ Segment 3D }
Procedure DrawLine3D(Const C:TCam;Const A,B:TVec;Col:Integer);
Var
 QA,QB:TVec;
 T,X1,Y1,X2,Y2,DX,DY,T0,T1:Real;
Begin
 ToCam(C,A,QA);
 ToCam(C,B,QB);
 If(QA.Z<NEAR_Z)and(QB.Z<NEAR_Z)Then Exit;
 If QA.Z<NEAR_Z Then Begin
  T:=(NEAR_Z-QA.Z)/(QB.Z-QA.Z);
  QA.X:=QA.X+T*(QB.X-QA.X); QA.Y:=QA.Y+T*(QB.Y-QA.Y); QA.Z:=NEAR_Z;
 End
  Else
 If QB.Z<NEAR_Z Then Begin
  T:=(NEAR_Z-QB.Z)/(QA.Z-QB.Z);
  QB.X:=QB.X+T*(QA.X-QB.X); QB.Y:=QB.Y+T*(QA.Y-QB.Y); QB.Z:=NEAR_Z;
 End;
 X1:=C.CX+C.Foc*QA.X/QA.Z; Y1:=C.CY-C.Foc*QA.Y/QA.Z;
 X2:=C.CX+C.Foc*QB.X/QB.Z; Y2:=C.CY-C.Foc*QB.Y/QB.Z;
 DX:=X2-X1; DY:=Y2-Y1;
 T0:=0.0; T1:=1.0;
 If ClipT(-DX,X1-VX1,T0,T1)and ClipT(DX,VX2-X1,T0,T1)and
    ClipT(-DY,Y1-VY1,T0,T1)and ClipT(DY,VY2-Y1,T0,T1)Then Begin
  SetColor(Col);
  Line(Round(X1+T0*DX),Round(Y1+T0*DY),Round(X1+T1*DX),Round(Y1+T1*DY));
 End;
End;

{ Point lumineux (feu de piste) }
Procedure DrawLight3D(Const C:TCam;Const P:TVec;Col:Integer;Size:Real);
Var
 SX,SY,Z:Real;
 R:Integer;
Begin
 If Not Proj(C,P,SX,SY,Z)Then Exit;
 If(SX<VX1+2)or(SX>VX2-2)or(SY<VY1+2)or(SY>VY2-2)Then Exit;
 R:=Round(Size*C.Foc/Z);
 If R>6 Then R:=6;
 If R<1 Then Begin
  PutPixel(Round(SX),Round(SY),Col);
  PutPixel(Round(SX)+1,Round(SY),Col);
  PutPixel(Round(SX),Round(SY)+1,Col);
  PutPixel(Round(SX)+1,Round(SY)+1,Col);
 End
  Else Begin
  SetColor(Col);
  SetFillStyle(SolidFill,Col);
  FillEllipse(Round(SX),Round(SY),R,R);
 End;
End;

{ Quadrilatere au sol }
Procedure GroundQuad(Const C:TCam;X1,Y1,X2,Y2,X3,Y3,X4,Y4,Z:Real;
                     Col,Line:Integer);
Var
 P:TPoly3;
Begin
 VSet(P[0],X1,Y1,Z); VSet(P[1],X2,Y2,Z);
 VSet(P[2],X3,Y3,Z); VSet(P[3],X4,Y4,Z);
 DrawPoly3D(C,P,4,Col,Line);
End;

{ Coordonnees locales de piste -> monde }
Procedure LocalToWorld(I:Integer;A,B,Z:Real;Var P:TVec);
Begin
 If Aps[I].AxisX Then VSet(P,Aps[I].X+A,Aps[I].Y+B,Z)
                 Else VSet(P,Aps[I].X+B,Aps[I].Y+A,Z);
End;

{ Rectangle [A1,A2]x[B1,B2] dans le repere de la piste }
Procedure LQuad(Const C:TCam;I:Integer;A1,B1,A2,B2:Real;Col:Integer);
Var
 P:TPoly3;
Begin
 LocalToWorld(I,A1,B1,0.1,P[0]);
 LocalToWorld(I,A2,B1,0.1,P[1]);
 LocalToWorld(I,A2,B2,0.1,P[2]);
 LocalToWorld(I,A1,B2,0.1,P[3]);
 DrawPoly3D(C,P,4,Col,-1);
End;

{ ------------------------------------------------------------------ }
{ Ciel, sol, champs, lacs                                            }
{ ------------------------------------------------------------------ }

Procedure DrawSky(Const C:TCam);
Var
 A,B,C0,G0v,G1v:Real;
 I,J,M:Integer;
 Q:TVec;
 SX,SY,Z:Real;
 V:TVec;
 SkyCol,GndCol:Integer;
 Y0:Integer;
 T,TR,TG,TB,HR,HG,HB:Real;
Begin
 If Night Then Begin SkyCol:=Black; GndCol:=Black; End
          Else Begin SkyCol:=WxSkyIdx; GndCol:=Green; End;
 { eclair : le ciel s'illumine }
 If(FlashT>0.0)and(Not Odd(Trunc(FlashT*30.0)div 2))Then SkyCol:=White;
 SetFillStyle(SolidFill,SkyCol);
 Bar(VX1,VY1,VX2,VY2);

 { le sol est le demi-plan ou  A*sx + B*sy + C0 < 0 }
 A:=C.R.Z/C.Foc;
 B:=-C.U.Z/C.Foc;
 C0:=-C.CX*C.R.Z/C.Foc+C.CY*C.U.Z/C.Foc+C.F.Z;
 ClipB[0].X:=VX1; ClipB[0].Y:=VY1;
 ClipB[1].X:=VX2; ClipB[1].Y:=VY1;
 ClipB[2].X:=VX2; ClipB[2].Y:=VY2;
 ClipB[3].X:=VX1; ClipB[3].Y:=VY2;
 M:=0;
 For I:=0 to 3 do Begin
  J:=(I+3)mod 4;
  G0v:=A*ClipB[J].X+B*ClipB[J].Y+C0;
  G1v:=A*ClipB[I].X+B*ClipB[I].Y+C0;
  If(G0v<=0.0)<>(G1v<=0.0)Then Begin
   Z:=G0v/(G0v-G1v);
   ClipA[M].X:=ClipB[J].X+Z*(ClipB[I].X-ClipB[J].X);
   ClipA[M].Y:=ClipB[J].Y+Z*(ClipB[I].Y-ClipB[J].Y);
   Inc(M);
  End;
  If G1v<=0.0 Then Begin
   ClipA[M]:=ClipB[I];
   Inc(M);
  End;
 End;
 If M>=3 Then FillScreenPoly(M,GndCol,-1);

 If Night Then Begin
  For I:=0 to MAX_STAR-1 do Begin
   VSet(V,C.P.X+Stars[I].X*1000.0,C.P.Y+Stars[I].Y*1000.0,
        C.P.Z+Stars[I].Z*1000.0);
   If Proj(C,V,SX,SY,Z)Then
    If(SX>=VX1)and(SX<=VX2)and(SY>=VY1)and(SY<=VY2)Then
     If A*SX+B*SY+C0>0.0 Then PutPixel(Round(SX),Round(SY),White);
  End;
 End
  Else
 Begin
  VSet(V,C.P.X+Sun.X*50000.0,C.P.Y+Sun.Y*50000.0,C.P.Z+Sun.Z*50000.0);
  If Proj(C,V,SX,SY,Z)Then
   If(SX>VX1-20)and(SX<VX2+20)and(SY>VY1-20)and(SY<VY2+20)Then Begin
    SetFillStyle(SolidFill,Yellow);
    SetColor(Yellow);
    FillEllipse(Round(SX),Round(SY),12,12);
   End;
 End;
End;

{ Un point est-il proche d'un aeroport ? }
Function NearAirport(X,Y,Margin:Real):Boolean;
Var
 I:Integer;
Begin
 NearAirport:=False;
 For I:=0 to NB_AIRPORT-1 do
  If(Abs(X-Aps[I].X)<Aps[I].Len/2.0+Margin+300.0)and
    (Abs(Y-Aps[I].Y)<Aps[I].Len/2.0+Margin+300.0)Then NearAirport:=True;
End;

{ Champs : damier de grandes parcelles }
Procedure DrawFields(Const C:TCam);
Var
 CS,R,CXc,CYc,H:Real;
 IX,IY,AX,AY,N,Hs:LongInt;
 Q,V:TVec;
 Col:Integer;
 Lim:Real;
Begin
 If Night or(OptDetail<2)Then Exit;
 If OptDetail=2 Then Begin CS:=1200.0; R:=9000.0; End
                Else Begin CS:=800.0;  R:=8000.0; End;
 If C.P.Z>2500.0 Then Begin CS:=CS*2.0; R:=R*2.0; End;
 If R>WxVis Then R:=WxVis;
 AX:=Trunc(C.P.X/CS);
 AY:=Trunc(C.P.Y/CS);
 N:=Trunc(R/CS)+1;
 For IX:=AX-N to AX+N do
  For IY:=AY-N to AY+N do Begin
   Hs:=Abs(IX*7+IY*13+IX*IY*3)mod 12;
   If Hs<5 Then Continue;
   If Hs<9 Then Col:=LightGreen Else If Hs<11 Then Col:=Brown
                                                Else Col:=Yellow;
   CXc:=(IX+0.5)*CS; CYc:=(IY+0.5)*CS;
   If Sqr(CXc-C.P.X)+Sqr(CYc-C.P.Y)>R*R Then Continue;
   If NearAirport(CXc,CYc,CS)Then Continue;
   VSet(V,CXc,CYc,0.0);
   ToCam(C,V,Q);
   If Q.Z<-CS Then Continue;
   Lim:=0.7*Q.Z+CS*1.5;
   If Abs(Q.X)>Lim Then Continue;
   GroundQuad(C,IX*CS,IY*CS,(IX+1)*CS,IY*CS,(IX+1)*CS,(IY+1)*CS,
              IX*CS,(IY+1)*CS,0.0,Col,-1);
  End;
End;

Procedure DrawLakes(Const C:TCam);
Var
 I,K:Integer;
 P:TPoly3;
 A,D:Real;
 Col:Integer;
Begin
 If Night Then Col:=Blue Else Col:=Blue;
 For I:=0 to MAX_LAKE-1 do Begin
  D:=Sqrt(Sqr(Lakes[I].X-C.P.X)+Sqr(Lakes[I].Y-C.P.Y));
  If D>Lakes[I].RX+MinR(60000.0,WxVis*1.3)Then Continue;
  For K:=0 to 13 do Begin
   A:=K*2.0*Pi/14.0;
   VSet(P[K],Lakes[I].X+Cos(A)*Lakes[I].RX*(1.0+0.12*Sin(3.0*A)),
        Lakes[I].Y+Sin(A)*Lakes[I].RY*(1.0+0.12*Cos(2.0*A)),0.05);
  End;
  DrawPoly3D(C,P,14,WxFogCol(Col,D),-1);
 End;
End;

{ ------------------------------------------------------------------ }
{ Aeroports                                                          }
{ ------------------------------------------------------------------ }

Procedure DrawAirport(Const C:TCam;I:Integer);
Var
 D,L,W,T,HL:Real;
 K:Integer;
 P:TVec;
 Near,Mid:Boolean;
 Gr:Integer;
Begin
 D:=Sqrt(Sqr(Aps[I].X-C.P.X)+Sqr(Aps[I].Y-C.P.Y));
 If D>MinR(90000.0,WxVis*1.3+Aps[I].Len)Then Exit;
 L:=Aps[I].Len; W:=Aps[I].Wid; HL:=L/2.0;
 Near:=(D<L/2.0+7000.0);
 Mid:=(D<L/2.0+16000.0);

 { aire de stationnement et bretelles }
 If Mid Then Begin
  LQuad(C,I,-300.0,50.0,300.0,160.0,LightGray);
  LQuad(C,I,108.0,W/2.0-1.0,132.0,52.0,LightGray);
  LQuad(C,I,-HL*0.6-12.0,W/2.0-1.0,-HL*0.6+12.0,52.0,LightGray);
 End;
 { piste }
 LQuad(C,I,-HL,-W/2.0,HL,W/2.0,DarkGray);

 If Mid Then Begin
  { lignes de rive }
  LQuad(C,I,-HL+3.0,-W/2.0+0.6,HL-3.0,-W/2.0+1.5,White);
  LQuad(C,I,-HL+3.0,W/2.0-1.5,HL-3.0,W/2.0-0.6,White);
  { seuils }
  For K:=-3 to 3 do
   If K<>0 Then Begin
    T:=K*(W/9.0);
    LQuad(C,I,-HL+6.0,T-1.0,-HL+36.0,T+1.0,White);
    LQuad(C,I,HL-36.0,T-1.0,HL-6.0,T+1.0,White);
   End;
 End;
 If Near Then Begin
  { axe de piste en tirets }
  T:=-HL+60.0;
  While T<HL-90.0 do Begin
   LQuad(C,I,T,-0.5,T+30.0,0.5,White);
   T:=T+60.0;
  End;
  { point de vise }
  LQuad(C,I,-HL+300.0,W/6.0,-HL+345.0,W/6.0+3.0,White);
  LQuad(C,I,-HL+300.0,-W/6.0-3.0,-HL+345.0,-W/6.0,White);
  LQuad(C,I,HL-345.0,W/6.0,HL-300.0,W/6.0+3.0,White);
  LQuad(C,I,HL-345.0,-W/6.0-3.0,HL-300.0,-W/6.0,White);
 End;

 { feux de nuit }
 If Night and(D<30000.0)Then Begin
  T:=-HL;
  While T<=HL do Begin
   If T<-HL+100.0 Then Gr:=LightGreen Else
   If T>HL-100.0 Then Gr:=LightRed Else Gr:=White;
   LocalToWorld(I,T,-W/2.0-1.0,1.0,P);
   DrawLight3D(C,P,Gr,0.6);
   LocalToWorld(I,T,W/2.0+1.0,1.0,P);
   DrawLight3D(C,P,Gr,0.6);
   LocalToWorld(I,T,0.0,1.0,P);
   DrawLight3D(C,P,White,0.5);
   T:=T+60.0;
  End;
  { rampes d'approche }
  For K:=1 to 20 do Begin
   LocalToWorld(I,-HL-K*30.0,0.0,1.0,P);
   DrawLight3D(C,P,White,0.7);
   LocalToWorld(I,HL+K*30.0,0.0,1.0,P);
   DrawLight3D(C,P,White,0.7);
   If K mod 5=0 Then Begin
    LocalToWorld(I,-HL-K*30.0,6.0,1.0,P); DrawLight3D(C,P,White,0.7);
    LocalToWorld(I,-HL-K*30.0,-6.0,1.0,P); DrawLight3D(C,P,White,0.7);
    LocalToWorld(I,HL+K*30.0,6.0,1.0,P); DrawLight3D(C,P,White,0.7);
    LocalToWorld(I,HL+K*30.0,-6.0,1.0,P); DrawLight3D(C,P,White,0.7);
   End;
  End;
  LocalToWorld(I,120.0,175.0,48.0,P);
  If Odd(FrameNo div 8)Then DrawLight3D(C,P,LightRed,1.5);
 End;
End;

{ ------------------------------------------------------------------ }
{ Meteo : tornade, eclairs, pluie                                    }
{ ------------------------------------------------------------------ }

{ Entonnoir de la tornade : tranches empilees, de la base au nuage }
Procedure DrawTornado(Const C:TCam);
Const
 NL = 14;
Var
 K,I:Integer;
 Hmax,H0,H1,R0,R1,Z0,Z1,W0,W1,SX0,SY0,SX1,SY1,Ph,T0,T1,G:Real;
 P0,P1:TVec;
 Pts:Array[0..3] Of PointType;
 Col:LongInt;
 Ok0,Ok1:Boolean;
 Th:Real;
 DX,DY,DR:Real;
Begin
 If Not TorOn Then Exit;
 Th:=TerrainH(TorX,TorY);
 Hmax:=MaxR(500.0,1900.0*WxCeil*0.9);
 Ph:=FrameNo*0.05;
 { poussiere au sol }
 VSet(P0,TorX,TorY,Th+15.0);
 If Proj(C,P0,SX0,SY0,Z0)Then Begin
  W0:=160.0*C.Foc/Z0;
  If W0>3000.0 Then W0:=3000.0;
  SetFillStyle(SolidFill,Brown);
  SetColor(Brown);
  FillEllipse(Round(SX0),Round(SY0),Round(W0),Round(W0*0.3)+1);
 End;
 For K:=0 to NL-1 do Begin
  H0:=K/NL*Hmax; H1:=(K+1)/NL*Hmax;
  T0:=H0/Hmax; T1:=H1/Hmax;
  R0:=22.0+360.0*Exp(2.2*Ln(MaxR(T0,0.001)));
  R1:=22.0+360.0*Exp(2.2*Ln(MaxR(T1,0.001)));
  VSet(P0,TorX+90.0*Exp(1.4*Ln(MaxR(T0,0.001)))*Cos(Ph+H0*0.004),
          TorY+90.0*Exp(1.4*Ln(MaxR(T0,0.001)))*Sin(Ph+H0*0.004),Th+H0);
  VSet(P1,TorX+90.0*Exp(1.4*Ln(MaxR(T1,0.001)))*Cos(Ph+H1*0.004),
          TorY+90.0*Exp(1.4*Ln(MaxR(T1,0.001)))*Sin(Ph+H1*0.004),Th+H1);
  Ok0:=Proj(C,P0,SX0,SY0,Z0);
  Ok1:=Proj(C,P1,SX1,SY1,Z1);
  If Ok0 and Ok1 Then Begin
   W0:=R0*C.Foc/Z0; W1:=R1*C.Foc/Z1;
   If W0>6000.0 Then W0:=6000.0;
   If W1>6000.0 Then W1:=6000.0;
   Pts[0].X:=Round(SX0-W0); Pts[0].Y:=Round(SY0);
   Pts[1].X:=Round(SX0+W0); Pts[1].Y:=Round(SY0);
   Pts[2].X:=Round(SX1+W1); Pts[2].Y:=Round(SY1);
   Pts[3].X:=Round(SX1-W1); Pts[3].Y:=Round(SY1);
   If((K+FrameNo div 3)and 1)=0 Then G:=0.0 Else G:=1.0;
   Begin
    If G>0.5 Then Col:=LightGray Else Col:=DarkGray;
    If(T0<0.15)and(G<0.5)Then Col:=Brown;
   End;
   SetFillStyle(SolidFill,Col);
   SetColor(Col);
   FillPoly(4,Pts);
  End;
 End;
 { masse nuageuse sombre au sommet }
 VSet(P0,TorX,TorY,Th+Hmax+60.0);
 If Proj(C,P0,SX0,SY0,Z0)Then Begin
  W0:=700.0*C.Foc/Z0;
  If W0>6000.0 Then W0:=6000.0;
  Col:=DarkGray;
  SetFillStyle(SolidFill,Col);
  SetColor(Col);
  FillEllipse(Round(SX0),Round(SY0),Round(W0),Round(W0*0.32)+1);
 End;
 { debris projetes autour de la base }
 For I:=1 to 22 do Begin
  DR:=40.0+RandR*260.0;
  DX:=Cos(RandR*6.2832)*DR;
  DY:=Sin(RandR*6.2832)*DR;
  VSet(P0,TorX+DX,TorY+DY,Th+RandR*260.0);
  If Proj(C,P0,SX0,SY0,Z0)Then Begin
   W0:=2.0+4.0*C.Foc/Z0*2.5;
   If W0>14.0 Then W0:=14.0;
   If I mod 3=0 Then Col:=Brown Else Col:=DarkGray;
   SetFillStyle(SolidFill,Col);
   Bar(Round(SX0),Round(SY0),Round(SX0+W0),Round(SY0+W0*0.5));
  End;
 End;
 SetFillStyle(SolidFill,White);
End;

{ Eclair, pluie : superposes a la vue 3D }
Procedure DrawWeatherFX(Const C:TCam);
Var
 K,N,X,Y,L,Sl:Integer;
 A,B:TVec;
 RC:LongInt;
Begin
 { eclair }
 If(FlashT>0.0)and(Not Odd(Trunc(FlashT*30.0)div 2))Then
  For K:=0 to 7 do Begin
   A:=Bolt[K]; B:=Bolt[K+1];
   DrawLine3D(C,A,B,White);
   A.X:=A.X+6.0; B.X:=B.X+6.0;
   DrawLine3D(C,A,B,Yellow);
  End;
 { pluie : traits obliques qui defilent }
 If WxRain>0.03 Then Begin
  N:=Round(WxRain*(70.0+ViewW/5.0));
  RC:=LightGray;
  If Night Then Begin
   RC:=DarkGray;
  End;
  SetColor(RC);
  For K:=1 to N do Begin
   X:=Random(ViewW);
   Y:=Random(ViewH);
   L:=8+Random(12);
   Sl:=2+Random(3);
   Line(X,Y,X-Sl,Y+L);
  End;
 End;
End;
{ ------------------------------------------------------------------ }
{ Affichage du modele : ombrage, helices, flammes, feux                }
{ ------------------------------------------------------------------ }

Function MShade(Base,Lvl:Integer):Integer;
Begin
 Case Base of
  15:Case Lvl of 0:MShade:=15; 1:MShade:=5; 2:MShade:=7; 3:MShade:=13;
      Else MShade:=8; End;
  7:Case Lvl of 0:MShade:=5; 1:MShade:=7; 2:MShade:=7; 3:MShade:=13;
      Else MShade:=8; End;
  8:Case Lvl of 0:MShade:=7; 1:MShade:=13; 2:MShade:=8; 3:MShade:=8;
      Else MShade:=0; End;
  12:Case Lvl of 0:MShade:=12; 1:MShade:=12; 2:MShade:=4; 3:MShade:=4;
      Else MShade:=0; End;
  4:Case Lvl of 0:MShade:=12; 1:MShade:=4; 2:MShade:=4; 3:MShade:=4;
      Else MShade:=0; End;
  9:Case Lvl of 0:MShade:=9; 1:MShade:=9; 2:MShade:=1; 3:MShade:=1;
      Else MShade:=0; End;
  1:Case Lvl of 0:MShade:=9; 1:MShade:=1; 2:MShade:=1; 3:MShade:=1;
      Else MShade:=0; End;
  14:Case Lvl of 0:MShade:=14; 1:MShade:=14; 2:MShade:=6; 3:MShade:=6;
      Else MShade:=6; End;
  6:Case Lvl of 0:MShade:=6; 1:MShade:=6; 2:MShade:=6; 3:MShade:=8;
      Else MShade:=8; End;
  10:Case Lvl of 0:MShade:=10; 1:MShade:=10; 2:MShade:=2; 3:MShade:=2;
      Else MShade:=0; End;
  2:Case Lvl of 0:MShade:=10; 1:MShade:=2; 2:MShade:=2; 3:MShade:=2;
      Else MShade:=0; End;
  11:Case Lvl of 0:MShade:=11; 1:MShade:=11; 2:MShade:=3; 3:MShade:=3;
      Else MShade:=1; End;
  3:Case Lvl of 0:MShade:=11; 1:MShade:=3; 2:MShade:=3; 3:MShade:=1;
      Else MShade:=1; End;
  Else Case Lvl of 0:MShade:=Base; 1:MShade:=Base; 2:MShade:=DarkOf(Base);
      Else MShade:=0; End;
 End;
End;


{ Tri decroissant des quadrilateres visibles }
Procedure MSortQuads(N:Integer);
Var
 Gap,I,J:Integer;
 T:Word;
 Sw:Boolean;
Begin
 Gap:=N;
 Sw:=True;
 While(Gap>1)or Sw do Begin
  Gap:=(Gap*10)div 13;
  If Gap<1 Then Gap:=1;
  Sw:=False;
  For I:=0 to N-1-Gap do Begin
   J:=I+Gap;
   If MKey^[MOrd^[I]]<MKey^[MOrd^[J]]Then Begin
    T:=MOrd^[I]; MOrd^[I]:=MOrd^[J]; MOrd^[J]:=T;
    Sw:=True;
   End;
  End;
 End;
End;

{ Rotation d'un point autour de l'axe d'une helice (formule de Rodrigues) }
Procedure MRotAxis(Inst:Integer;Cs,Sn:Real;Var X,Y,Z:Real);
Var
 Ax,Ay,Az,D,Cx,Cy,Cz:Real;
Begin
 Ax:=MInst[Inst].AX; Ay:=MInst[Inst].AY; Az:=MInst[Inst].AZ;
 D:=Ax*X+Ay*Y+Az*Z;
 Cx:=Ay*Z-Az*Y; Cy:=Az*X-Ax*Z; Cz:=Ax*Y-Ay*X;
 X:=X*Cs+Cx*Sn+Ax*D*(1.0-Cs);
 Y:=Y*Cs+Cy*Sn+Ay*D*(1.0-Cs);
 Z:=Z*Cs+Cz*Sn+Az*D*(1.0-Cs);
End;

{ Flammes de postcombustion ou de fusee derriere les tuyeres }
Procedure MFlames(Const C:TCam;Const P,F,R,U:TVec;Level:Real;IsNight:Boolean);
Var
 I:Integer;
 Bx,By,Bz,Dx,Dy,Dz,Rm,L,Fl:Real;
 A,B:TVec;
 SAx,SAy,SBx,SBy,Za,Zb,Ex,Ey,El,Wd:Real;
 Pts:Array[0..2] Of PointType;
 K:Integer;
 Cols:Array[0..2] Of LongInt;
Begin
 If Level<0.02 Then Exit;
 Begin
  Cols[0]:=LightRed; Cols[1]:=Yellow; Cols[2]:=White;
 End;
 For I:=0 to MNNoz-1 do Begin
  Bx:=MNoz[I].X*0.001; By:=MNoz[I].Y*0.001; Bz:=MNoz[I].Z*0.001;
  Dx:=MNoz[I].DX; Dy:=MNoz[I].DY; Dz:=MNoz[I].DZ;
  Rm:=MNoz[I].R*0.001;
  Fl:=0.88+0.24*RandR;
  L:=Rm*(3.0+8.0*Level)*Fl;
  A.X:=P.X+F.X*Bx+R.X*By+U.X*Bz;
  A.Y:=P.Y+F.Y*Bx+R.Y*By+U.Y*Bz;
  A.Z:=P.Z+F.Z*Bx+R.Z*By+U.Z*Bz;
  B.X:=A.X+(F.X*Dx+R.X*Dy+U.X*Dz)*L;
  B.Y:=A.Y+(F.Y*Dx+R.Y*Dy+U.Y*Dz)*L;
  B.Z:=A.Z+(F.Z*Dx+R.Z*Dy+U.Z*Dz)*L;
  If Proj(C,A,SAx,SAy,Za)and Proj(C,B,SBx,SBy,Zb)Then Begin
   Ex:=SBx-SAx; Ey:=SBy-SAy;
   El:=Sqrt(Ex*Ex+Ey*Ey);
   If El>0.5 Then Begin
    Wd:=Rm*C.Foc/Za;
    If Wd<1.0 Then Wd:=1.0;
    Ex:=Ex/El; Ey:=Ey/El;
    For K:=0 to 2 do Begin
     Pts[0].X:=Round(SAx-Ey*Wd*(1.05-0.3*K));
     Pts[0].Y:=Round(SAy+Ex*Wd*(1.05-0.3*K));
     Pts[1].X:=Round(SAx+Ey*Wd*(1.05-0.3*K));
     Pts[1].Y:=Round(SAy-Ex*Wd*(1.05-0.3*K));
     Pts[2].X:=Round(SAx+Ex*El*(1.0-0.28*K));
     Pts[2].Y:=Round(SAy+Ey*El*(1.0-0.28*K));
     SetFillStyle(SolidFill,Cols[K]);
     SetColor(Cols[K]);
     FillPoly(3,Pts);
    End;
   End;
  End;
 End;
End;

{ Dessine le maillage de l'avion (position P, axes F,R,U) vu de la camera C.
  Flame : intensite de la flamme (0 a 1) ; Spool : regime du moteur. }
Procedure MdlDraw(Const C:TCam;Const P,F,R,U:TVec;GearPos,Spool,Flame:Real;
                  Retract,IsNight:Boolean);
Var
 Dx,Dy,Dz,Cbx,Cby,Cbz,Crx,Cry,Crz,Cux,Cuy,Cuz,Cfx,Cfy,Cfz:Real;
 Sbx,Sby,Sbz,Ubx,Uby,Ubz,Vx,Vy,Vz,Zc,Sx,Sy,Qx,Qy,Qz,Nl,Foc:Real;
 Nx,Ny,Nz,Nn,Cs,Sn,Vl:Real;
 I,K,N,Lv,Fq:Integer;
 Col:LongInt;
 A,B,Cc,D:Word;
 Spin,GearUp,FlameBack:Boolean;
 Pts:Array[0..3] Of PointType;
 Mnx,Mxx,Mny,Mxy:Integer;
 Q,W:TVec;
Begin
 If Not MReady Then Exit;
 Foc:=C.Foc;
 Dx:=C.P.X-P.X; Dy:=C.P.Y-P.Y; Dz:=C.P.Z-P.Z;
 Cbx:=Dx*F.X+Dy*F.Y+Dz*F.Z;
 Cby:=Dx*R.X+Dy*R.Y+Dz*R.Z;
 Cbz:=Dx*U.X+Dy*U.Y+Dz*U.Z;
 Crx:=C.R.X*F.X+C.R.Y*F.Y+C.R.Z*F.Z;
 Cry:=C.R.X*R.X+C.R.Y*R.Y+C.R.Z*R.Z;
 Crz:=C.R.X*U.X+C.R.Y*U.Y+C.R.Z*U.Z;
 Cux:=C.U.X*F.X+C.U.Y*F.Y+C.U.Z*F.Z;
 Cuy:=C.U.X*R.X+C.U.Y*R.Y+C.U.Z*R.Z;
 Cuz:=C.U.X*U.X+C.U.Y*U.Y+C.U.Z*U.Z;
 Cfx:=C.F.X*F.X+C.F.Y*F.Y+C.F.Z*F.Z;
 Cfy:=C.F.X*R.X+C.F.Y*R.Y+C.F.Z*R.Z;
 Cfz:=C.F.X*U.X+C.F.Y*U.Y+C.F.Z*U.Z;
 Sbx:=Sun.X*F.X+Sun.Y*F.Y+Sun.Z*F.Z;
 Sby:=Sun.X*R.X+Sun.Y*R.Y+Sun.Z*R.Z;
 Sbz:=Sun.X*U.X+Sun.Y*U.Y+Sun.Z*U.Z;
 Ubx:=F.Z; Uby:=R.Z; Ubz:=U.Z;
 Spin:=Spool>0.3;
 GearUp:=Retract and(GearPos<0.5);

 { helices : les pales tournent autour de leur axe }
 If Spool>0.02 Then Begin
  MPhase:=MPhase+0.25+Spool*2.1;
  If MPhase>6.2831853 Then MPhase:=MPhase-6.2831853;
 End;
 Cs:=Cos(MPhase); Sn:=Sin(MPhase);
 Move(MV^,MVA^,MNV*SizeOf(TMVert));
 For I:=0 to MNBV-1 do Begin
  K:=MBVIdx[I];
  Nx:=MV^[K].X-MInst[MVB^[K]-1].CX;
  Ny:=MV^[K].Y-MInst[MVB^[K]-1].CY;
  Nz:=MV^[K].Z-MInst[MVB^[K]-1].CZ;
  MRotAxis(MVB^[K]-1,Cs,Sn,Nx,Ny,Nz);
  MVA^[K].X:=Round(MInst[MVB^[K]-1].CX+Nx);
  MVA^[K].Y:=Round(MInst[MVB^[K]-1].CY+Ny);
  MVA^[K].Z:=Round(MInst[MVB^[K]-1].CZ+Nz);
 End;

 { flammes : derriere l'avion elles passent devant, sinon derriere }
 FlameBack:=False;
 If(Flame>0.02)and(MNNoz>0)Then Begin
  FlameBack:=Cbx<MNoz[0].X*0.001;
  If Not FlameBack Then MFlames(C,P,F,R,U,Flame,IsNight);
 End;

 { projection de tous les sommets }
 For I:=0 to MNV-1 do Begin
  Vx:=MVA^[I].X*0.001-Cbx;
  Vy:=MVA^[I].Y*0.001-Cby;
  Vz:=MVA^[I].Z*0.001-Cbz;
  Zc:=Vx*Cfx+Vy*Cfy+Vz*Cfz;
  If Zc<NEAR_Z Then Begin
   MSZ^[I]:=-1;
   MSX^[I]:=0; MSY^[I]:=0;
  End
   Else Begin
    Qx:=Vx*Crx+Vy*Cry+Vz*Crz;
    Qy:=Vx*Cux+Vy*Cuy+Vz*Cuz;
    Sx:=C.CX+Foc*Qx/Zc;
    Sy:=C.CY-Foc*Qy/Zc;
    If Sx>30000.0 Then Sx:=30000.0;
    If Sx<-30000.0 Then Sx:=-30000.0;
    If Sy>30000.0 Then Sy:=30000.0;
    If Sy<-30000.0 Then Sy:=-30000.0;
    MSX^[I]:=Round(Sx); MSY^[I]:=Round(Sy);
    MSZ^[I]:=Round(Zc*100.0);
   End;
 End;

 { quadrilateres visibles : culling, eclairage, profondeur }
 N:=0;
 For I:=0 to MNQ-1 do Begin
  K:=MQ^[I].G;
  If MGear[K]and GearUp Then Continue;
  Fq:=MQ^[I].F;
  If(Fq=6)and Spin and TrueMode Then Continue;
  If(Fq=5)and(Not Spin)Then Continue;
  A:=MQ^[I].A; B:=MQ^[I].B; Cc:=MQ^[I].C; D:=MQ^[I].D;
  If(MSZ^[A]<0)or(MSZ^[B]<0)or(MSZ^[Cc]<0)or(MSZ^[D]<0)Then Continue;
  Mnx:=MSX^[A]; Mxx:=Mnx; Mny:=MSY^[A]; Mxy:=Mny;
  If MSX^[B]<Mnx Then Mnx:=MSX^[B]; If MSX^[B]>Mxx Then Mxx:=MSX^[B];
  If MSX^[Cc]<Mnx Then Mnx:=MSX^[Cc]; If MSX^[Cc]>Mxx Then Mxx:=MSX^[Cc];
  If MSY^[B]<Mny Then Mny:=MSY^[B]; If MSY^[B]>Mxy Then Mxy:=MSY^[B];
  If MSY^[Cc]<Mny Then Mny:=MSY^[Cc]; If MSY^[Cc]>Mxy Then Mxy:=MSY^[Cc];
  If(Mxx<VX1)or(Mnx>VX2)or(Mxy<VY1)or(Mny>VY2)Then Continue;
  { normale de la face (les pales tournent avec leur axe) }
  Nx:=MQ^[I].NX; Ny:=MQ^[I].NY; Nz:=MQ^[I].NZ;
  If(Fq=6)and(MVB^[A]>0)Then MRotAxis(MVB^[A]-1,Cs,Sn,Nx,Ny,Nz);
  Qx:=(MVA^[A].X+MVA^[Cc].X)*0.0005-Cbx;
  Qy:=(MVA^[A].Y+MVA^[Cc].Y)*0.0005-Cby;
  Qz:=(MVA^[A].Z+MVA^[Cc].Z)*0.0005-Cbz;
  If(Fq<>3)and(Fq<>5)Then
   If Nx*Qx+Ny*Qy+Nz*Qz>=0.0 Then Continue;
  Col:=MCol[K];
  If Fq=7 Then Col:=MCol2;
  Begin
   Nl:=(MQ^[I].NX*Sbx+MQ^[I].NY*Sby+MQ^[I].NZ*Sbz)/127.0;
   If Fq=6 Then Nl:=(Nx*Sbx+Ny*Sby+Nz*Sbz)/127.0;
   If Nl>0.6 Then Lv:=0 Else If Nl>0.25 Then Lv:=1 Else
   If Nl>-0.1 Then Lv:=2 Else If Nl>-0.45 Then Lv:=3 Else Lv:=4;
   If IsNight Then Begin
    Inc(Lv,2);
    If Lv>4 Then Lv:=4;
   End;
   Col:=MShade(Col,Lv);
  End;
  MCq^[I]:=Col;
  MOrd^[N]:=I;
  MKey^[I]:=MSZ^[A]+MSZ^[B]+MSZ^[Cc]+MSZ^[D];
  { la verriere est posee sur le fuselage : on la dessine apres lui }
  If MCol[K]=LightCyan Then MKey^[I]:=MKey^[I]-90;
  Inc(N);
 End;
 MSortQuads(N);

 { dessin, du plus lointain au plus proche (processeur graphique si
   disponible : lissage materiel, sinon remplissage logiciel) }
 For K:=0 to N-1 do Begin
  I:=MOrd^[K];
  A:=MQ^[I].A; B:=MQ^[I].B; Cc:=MQ^[I].C; D:=MQ^[I].D;
  Pts[0].X:=MSX^[A]; Pts[0].Y:=MSY^[A];
  Pts[1].X:=MSX^[B]; Pts[1].Y:=MSY^[B];
  Pts[2].X:=MSX^[Cc]; Pts[2].Y:=MSY^[Cc];
  Pts[3].X:=MSX^[D]; Pts[3].Y:=MSY^[D];
  If MQ^[I].F=5 Then Begin
   Begin
    { disque d'helice en rotation : couronne }
    SetColor(DarkGray);
    Line(Pts[1].X,Pts[1].Y,Pts[2].X,Pts[2].Y);
   End;
  End
   Else Begin
    Begin
     SetFillStyle(SolidFill,MCq^[I]);
     SetColor(MCq^[I]);
     If(A=D)Then FillPoly(3,Pts) Else FillPoly(4,Pts);
    End;
   End;
 End;
 SetFillStyle(SolidFill,White);

 If FlameBack Then MFlames(C,P,F,R,U,Flame,IsNight);

 { feux de navigation de nuit }
 If IsNight Then Begin
  Q.X:=MLtL.X*0.001; Q.Y:=MLtL.Y*0.001; Q.Z:=MLtL.Z*0.001;
  W.X:=P.X+F.X*Q.X+R.X*Q.Y+U.X*Q.Z;
  W.Y:=P.Y+F.Y*Q.X+R.Y*Q.Y+U.Y*Q.Z;
  W.Z:=P.Z+F.Z*Q.X+R.Z*Q.Y+U.Z*Q.Z;
  DrawLight3D(C,W,LightRed,0.25);
  Q.X:=MLtR.X*0.001; Q.Y:=MLtR.Y*0.001; Q.Z:=MLtR.Z*0.001;
  W.X:=P.X+F.X*Q.X+R.X*Q.Y+U.X*Q.Z;
  W.Y:=P.Y+F.Y*Q.X+R.Y*Q.Y+U.Y*Q.Z;
  W.Z:=P.Z+F.Z*Q.X+R.Z*Q.Y+U.Z*Q.Z;
  DrawLight3D(C,W,LightGreen,0.25);
  If FrameNo mod 24<4 Then Begin
   Q.X:=MLtT.X*0.001; Q.Y:=MLtT.Y*0.001; Q.Z:=MLtT.Z*0.001+0.15;
   W.X:=P.X+F.X*Q.X+R.X*Q.Y+U.X*Q.Z;
   W.Y:=P.Y+F.Y*Q.X+R.Y*Q.Y+U.Y*Q.Z;
   W.Z:=P.Z+F.Z*Q.X+R.Z*Q.Y+U.Z*Q.Z;
   DrawLight3D(C,W,White,0.35);
  End;
 End;
End;

{ ------------------------------------------------------------------ }
{ Relief, batiments, nuages                                         }
{ ------------------------------------------------------------------ }

Procedure DrawMountain(Const C:TCam;I:Integer);
Const
 NSEG = 10;
Var
 K:Integer;
 A0,A1,Am,R,H,NX,NY,NZ,NL,S:Real;
 MX,MY:Real;
 Ap,FC:TVec;
 P:TPoly3;
 CL,CU,CC,OL:LongInt;
 DM:Real;
Begin
 DM:=Sqrt(Sqr(Mtns[I].X-C.P.X)+Sqr(Mtns[I].Y-C.P.Y));
 MX:=Mtns[I].X; MY:=Mtns[I].Y; R:=Mtns[I].R; H:=Mtns[I].H;
 VSet(Ap,MX,MY,H);
 For K:=0 to NSEG-1 do Begin
  A0:=K*2.0*Pi/NSEG;
  A1:=(K+1)*2.0*Pi/NSEG;
  Am:=(A0+A1)/2.0;
  NX:=H*Cos(Am); NY:=H*Sin(Am); NZ:=R;
  NL:=Sqrt(NX*NX+NY*NY+NZ*NZ);
  NX:=NX/NL; NY:=NY/NL; NZ:=NZ/NL;
  VSet(FC,MX+0.8*R*Cos(Am),MY+0.8*R*Sin(Am),0.2*H);
  If(C.P.X-FC.X)*NX+(C.P.Y-FC.Y)*NY+(C.P.Z-FC.Z)*NZ<=0.0 Then Continue;
  S:=NX*Sun.X+NY*Sun.Y+NZ*Sun.Z;
  If Night Then Begin
   CL:=Black; CU:=Black; CC:=Black; OL:=DarkGray;
  End
   Else
  Begin
   OL:=-1;
   If S>0.45 Then Begin CL:=Brown; CU:=LightGray; CC:=White; End Else
   If S>0.1  Then Begin CL:=Green; CU:=Brown;     CC:=LightGray; End
            Else Begin CL:=DarkGray; CU:=DarkGray; CC:=LightGray; End;
   If H<1900.0 Then CC:=CU;
   CL:=WxFogCol(CL,DM); CU:=WxFogCol(CU,DM); CC:=WxFogCol(CC,DM);
  End;
  { pente basse }
  VSet(P[0],MX+R*Cos(A0),MY+R*Sin(A0),0.0);
  VSet(P[1],MX+R*Cos(A1),MY+R*Sin(A1),0.0);
  VSet(P[2],MX+0.62*R*Cos(A1),MY+0.62*R*Sin(A1),0.38*H);
  VSet(P[3],MX+0.62*R*Cos(A0),MY+0.62*R*Sin(A0),0.38*H);
  DrawPoly3D(C,P,4,CL,OL);
  { pente haute }
  VSet(P[0],MX+0.62*R*Cos(A0),MY+0.62*R*Sin(A0),0.38*H);
  VSet(P[1],MX+0.62*R*Cos(A1),MY+0.62*R*Sin(A1),0.38*H);
  VSet(P[2],MX+0.2*R*Cos(A1),MY+0.2*R*Sin(A1),0.8*H);
  VSet(P[3],MX+0.2*R*Cos(A0),MY+0.2*R*Sin(A0),0.8*H);
  DrawPoly3D(C,P,4,CU,OL);
  { sommet }
  VSet(P[0],MX+0.2*R*Cos(A0),MY+0.2*R*Sin(A0),0.8*H);
  VSet(P[1],MX+0.2*R*Cos(A1),MY+0.2*R*Sin(A1),0.8*H);
  P[2]:=Ap;
  DrawPoly3D(C,P,3,CC,OL);
 End;
End;

Procedure DrawBuilding(Const C:TCam;I:Integer);
Var
 X0,X1,Y0,Y1,ZB,ZT,D:Real;
 P:TPoly3;
 Col,Roof,Lit,Shade,OL:LongInt;
 K,J:Integer;
 Q:TVec;
 L:TVec;
Begin
 D:=Sqrt(Sqr(C.P.X-Blds[I].X)+Sqr(C.P.Y-Blds[I].Y));
 X0:=Blds[I].X-Blds[I].W/2.0; X1:=Blds[I].X+Blds[I].W/2.0;
 Y0:=Blds[I].Y-Blds[I].D/2.0; Y1:=Blds[I].Y+Blds[I].D/2.0;
 ZB:=Blds[I].Z0; ZT:=Blds[I].Z0+Blds[I].H;
 Col:=Blds[I].Col; Roof:=Blds[I].Roof;
 If Night Then Begin
  Lit:=Black; Shade:=Black; Roof:=DarkGray; OL:=DarkGray;
 End
  Else
 Begin
  Lit:=Col; Shade:=DarkOf(Col); OL:=DarkOf(Shade);
  Lit:=WxFogCol(Lit,D); Shade:=WxFogCol(Shade,D);
  Roof:=WxFogCol(Roof,D); OL:=WxFogCol(OL,D);
 End;
 { cote +X (eclaire) }
 If C.P.X>X1 Then Begin
  VSet(P[0],X1,Y0,ZB); VSet(P[1],X1,Y1,ZB);
  VSet(P[2],X1,Y1,ZT); VSet(P[3],X1,Y0,ZT);
  DrawPoly3D(C,P,4,Lit,OL);
 End;
 { cote -X (ombre) }
 If C.P.X<X0 Then Begin
  VSet(P[0],X0,Y0,ZB); VSet(P[1],X0,Y1,ZB);
  VSet(P[2],X0,Y1,ZT); VSet(P[3],X0,Y0,ZT);
  DrawPoly3D(C,P,4,Shade,OL);
 End;
 { cote -Y (eclaire) }
 If C.P.Y<Y0 Then Begin
  VSet(P[0],X0,Y0,ZB); VSet(P[1],X1,Y0,ZB);
  VSet(P[2],X1,Y0,ZT); VSet(P[3],X0,Y0,ZT);
  DrawPoly3D(C,P,4,Lit,OL);
 End;
 { cote +Y (ombre) }
 If C.P.Y>Y1 Then Begin
  VSet(P[0],X0,Y1,ZB); VSet(P[1],X1,Y1,ZB);
  VSet(P[2],X1,Y1,ZT); VSet(P[3],X0,Y1,ZT);
  DrawPoly3D(C,P,4,Shade,OL);
 End;
 { toit }
 If C.P.Z>ZT Then Begin
  VSet(P[0],X0,Y0,ZT); VSet(P[1],X1,Y0,ZT);
  VSet(P[2],X1,Y1,ZT); VSet(P[3],X0,Y1,ZT);
  DrawPoly3D(C,P,4,Roof,OL);
 End;
 { fenetres et feux la nuit }
 If Night Then Begin
  D:=Sqrt(Sqr(C.P.X-Blds[I].X)+Sqr(C.P.Y-Blds[I].Y));
  If D<7000.0 Then Begin
   For K:=1 to Trunc(Blds[I].H/7.0) do
    For J:=0 to 2 do Begin
     If((I*5+K*3+J)mod 3)=0 Then Continue;
     If C.P.X>X1 Then
      VSet(L,X1+0.2,Y0+(J+0.5)*(Y1-Y0)/3.0,ZB+K*6.0-2.0)
     Else
      VSet(L,X0+(J+0.5)*(X1-X0)/3.0,Y0-0.2,ZB+K*6.0-2.0);
     DrawLight3D(C,L,Yellow,0.5);
    End;
   If Blds[I].H>30.0 Then Begin
    VSet(L,Blds[I].X,Blds[I].Y,ZT+3.0);
    DrawLight3D(C,L,LightRed,1.0);
   End;
  End;
 End;
End;

Procedure DrawCloud(Const C:TCam;I:Integer);
Var
 K:Integer;
 V:TVec;
 SX,SY,Z,R,CX,CY,CZ,CR,D:Real;
 RR,XR:Integer;
 Cb,Ct:LongInt;
Begin
 CloudPos(I,C.P,CX,CY,CZ,CR);
 D:=Sqrt(Sqr(CX-C.P.X)+Sqr(CY-C.P.Y)+Sqr(CZ-C.P.Z));
 If Night Then Begin Cb:=DarkGray; Ct:=DarkGray; End
 Else If WxDark>0.6 Then Begin Cb:=DarkGray; Ct:=DarkGray; End
 Else If WxDark>0.25 Then Begin Cb:=DarkGray; Ct:=LightGray; End
 Else Begin Cb:=LightGray; Ct:=White; End;
 Cb:=WxFogCol(Cb,D); Ct:=WxFogCol(Ct,D);
 For K:=0 to 4 do Begin
  VSet(V,CX+C.R.X*(K-2)*CR*0.5,CY+C.R.Y*(K-2)*CR*0.5,
         CZ+(K mod 2)*CR*0.15-Abs(K-2)*CR*0.04);
  If Proj(C,V,SX,SY,Z)Then Begin
   R:=CR*0.62*C.Foc/Z;
   If R>2000.0 Then R:=2000.0;
   XR:=Round(R);
   RR:=Round(R*0.45);
   If XR<1 Then Continue;
   SetFillStyle(SolidFill,Cb); SetColor(Cb);
   FillEllipse(Round(SX),Round(SY+R*0.12),XR,RR);
   SetFillStyle(SolidFill,Ct); SetColor(Ct);
   FillEllipse(Round(SX),Round(SY-R*0.05),Round(R*0.9),Round(R*0.4));
  End;
 End;
End;

{ ------------------------------------------------------------------ }
{ Modele 3D de l'avion                                               }
{ ------------------------------------------------------------------ }

Type
 TMPoly = Record
  N    : Integer;
  P    : Array[0..3] Of TVec;
  Col  : Integer;
  Line : Integer;
  Key  : Real;
 End;

Var
 MP  : Array[0..79] Of TMPoly;
 MPN : Integer;
 MPO : Array[0..79] Of Integer;
 MBase : TFlt;

Procedure LocW(Lx,Ly,Lz:Real;Var W:TVec);
Begin
 W.X:=MBase.P.X+MBase.F.X*Lx+MBase.R.X*Ly+MBase.U.X*Lz;
 W.Y:=MBase.P.Y+MBase.F.Y*Lx+MBase.R.Y*Ly+MBase.U.Y*Lz;
 W.Z:=MBase.P.Z+MBase.F.Z*Lx+MBase.R.Z*Ly+MBase.U.Z*Lz;
End;

Procedure AddQ(X1,Y1,Z1,X2,Y2,Z2,X3,Y3,Z3,X4,Y4,Z4:Real;Col,Line:Integer);
Begin
 If MPN>=80 Then Exit;
 MP[MPN].N:=4;
 LocW(X1,Y1,Z1,MP[MPN].P[0]);
 LocW(X2,Y2,Z2,MP[MPN].P[1]);
 LocW(X3,Y3,Z3,MP[MPN].P[2]);
 LocW(X4,Y4,Z4,MP[MPN].P[3]);
 MP[MPN].Col:=Col; MP[MPN].Line:=Line;
 Inc(MPN);
End;

Procedure AddT(X1,Y1,Z1,X2,Y2,Z2,X3,Y3,Z3:Real;Col,Line:Integer);
Begin
 If MPN>=80 Then Exit;
 MP[MPN].N:=3;
 LocW(X1,Y1,Z1,MP[MPN].P[0]);
 LocW(X2,Y2,Z2,MP[MPN].P[1]);
 LocW(X3,Y3,Z3,MP[MPN].P[2]);
 MP[MPN].Col:=Col; MP[MPN].Line:=Line;
 Inc(MPN);
End;

{ Boite orientee (moteurs) : 4 faces laterales }
Procedure AddEngine(CX,CY,CZ,L,Rd:Real;Col:Integer);
Begin
 AddQ(CX+L,CY-Rd,CZ+Rd, CX+L,CY+Rd,CZ+Rd, CX-L,CY+Rd,CZ+Rd,
      CX-L,CY-Rd,CZ+Rd,Col,DarkGray);
 AddQ(CX+L,CY-Rd,CZ-Rd, CX+L,CY+Rd,CZ-Rd, CX-L,CY+Rd,CZ-Rd,
      CX-L,CY-Rd,CZ-Rd,DarkOf(Col),DarkGray);
 AddQ(CX+L,CY+Rd,CZ-Rd, CX+L,CY+Rd,CZ+Rd, CX-L,CY+Rd,CZ+Rd,
      CX-L,CY+Rd,CZ-Rd,Col,DarkGray);
 AddQ(CX+L,CY-Rd,CZ-Rd, CX+L,CY-Rd,CZ+Rd, CX-L,CY-Rd,CZ+Rd,
      CX-L,CY-Rd,CZ-Rd,Col,DarkGray);
 AddQ(CX+L,CY-Rd,CZ-Rd, CX+L,CY+Rd,CZ-Rd, CX+L,CY+Rd,CZ+Rd,
      CX+L,CY-Rd,CZ+Rd,Black,DarkGray);
End;

{ Helice : deux pales tournantes dans le plan Y-Z }
Procedure AddProp(CX,CY,CZ,Rad:Real);
Var
 Ang:Real;
Begin
 If MBase.Spool>0.1 Then Ang:=FrameNo*0.9 Else Ang:=0.6;
 AddQ(CX,CY+Sin(Ang)*Rad,CZ+Cos(Ang)*Rad,
      CX,CY+Sin(Ang)*Rad*0.9+0.1*Rad,CZ+Cos(Ang)*Rad*0.9,
      CX,CY-Sin(Ang)*Rad,CZ-Cos(Ang)*Rad,
      CX,CY-Sin(Ang)*Rad*0.9-0.1*Rad,CZ-Cos(Ang)*Rad*0.9,DarkGray,-1);
End;

{ Construit les polygones de l'avion a partir de sa fiche }
Procedure BuildPlane(Var F:TFlt);
Var
 Sp:TSpec;
 L,Sx,Rf,Sw,Zw,Ts,HF,Cm,Cr,Ct,Xle,Yk,Xk,Hl,Rd,Ang:Real;
 WC,K,N,Pairs:Integer;
Begin
 Sp:=Specs[F.Spec];
 MBase:=F;
 MPN:=0;
 L:=Sp.Len;
 Sx:=Sp.Span/2.0;
 { rayon du fuselage }
 Case Sp.Cat of
  'C':Rf:=L*0.12;
  'A','R','U':Rf:=L*0.05;
  'J':If(Sp.NEng>=2)and(Sp.MTow>20000.0)Then Rf:=L*0.075 Else Rf:=L*0.06;
  'G','H':Rf:=L*0.06;
  Else If Sp.NEng=1 Then Rf:=L*0.09 Else Rf:=L*0.07;
 End;
 WC:=DarkOf(Sp.Col1);
 If WC=Black Then WC:=DarkGray;

 { fuselage }
 AddT(0.5*L,0,0, 0.28*L,0,Rf, 0.28*L,Rf,0, Sp.Col2,-1);
 AddT(0.5*L,0,0, 0.28*L,Rf,0, 0.28*L,0,-Rf, Sp.Col2,-1);
 AddT(0.5*L,0,0, 0.28*L,0,-Rf, 0.28*L,-Rf,0, Sp.Col2,-1);
 AddT(0.5*L,0,0, 0.28*L,-Rf,0, 0.28*L,0,Rf, Sp.Col2,-1);
 AddQ(0.28*L,0,Rf, 0.28*L,Rf,0, -0.3*L,0.55*Rf,0.02*L,
      -0.3*L,0,0.55*Rf+0.02*L, Sp.Col1,-1);
 AddQ(0.28*L,Rf,0, 0.28*L,0,-Rf, -0.3*L,0,-0.55*Rf+0.02*L,
      -0.3*L,0.55*Rf,0.02*L, Sp.Col1,-1);
 AddQ(0.28*L,0,-Rf, 0.28*L,-Rf,0, -0.3*L,-0.55*Rf,0.02*L,
      -0.3*L,0,-0.55*Rf+0.02*L, DarkOf(Sp.Col1),-1);
 AddQ(0.28*L,-Rf,0, 0.28*L,0,Rf, -0.3*L,0,0.55*Rf+0.02*L,
      -0.3*L,-0.55*Rf,0.02*L, Sp.Col1,-1);
 AddT(-0.3*L,0,0.55*Rf+0.02*L, -0.3*L,0.55*Rf,0.02*L, -0.5*L,0,0.04*L,
      Sp.Col1,-1);
 AddT(-0.3*L,0.55*Rf,0.02*L, -0.3*L,0,-0.55*Rf+0.02*L, -0.5*L,0,0.04*L,
      Sp.Col1,-1);
 AddT(-0.3*L,0,-0.55*Rf+0.02*L, -0.3*L,-0.55*Rf,0.02*L, -0.5*L,0,0.04*L,
      DarkOf(Sp.Col1),-1);
 AddT(-0.3*L,-0.55*Rf,0.02*L, -0.3*L,0,0.55*Rf+0.02*L, -0.5*L,0,0.04*L,
      Sp.Col1,-1);

 { ailes : surface, fleche et position tirees de la fiche }
 If Sp.Cat<>'C' Then Begin
  Cm:=Sp.S/Sp.Span;
  If Sp.Delta Then Begin
   Cr:=MinR(0.65*L,1.9*Cm); Ct:=0.1*Cm;
  End
   Else Begin
    Cr:=MinR(0.4*L,1.6*Cm); Ct:=0.4*Cm;
   End;
  Sw:=Sx*Tan(Sp.Sweep*Pi/180.0)+(Cr-Ct)/4.0;
  If Sw>0.35*L Then Sw:=0.35*L;
  If Sp.Delta Then Xle:=-0.45*L+Cr Else
  If Sp.Cat in['A','R','U']Then Xle:=0.02*L+Cr*0.3 Else
  If Sp.Sweep>20.0 Then Xle:=0.12*L Else Xle:=0.16*L;
  If Sp.HighWing or Sp.Float Then Zw:=0.7*Rf Else
  If(Sp.Cat='J')and(Sp.MTow>20000.0)Then Zw:=-0.5*Rf Else Zw:=-0.15*Rf;
  If Sp.Wings>=2 Then Zw:=-0.4*Rf;
  If Sx<0.9*Rf Then Sx:=0.9*Rf;
  AddQ(Xle,0.8*Rf,Zw, Xle-Sw,Sx,Zw+0.03*Sx, Xle-Sw-Ct,Sx,Zw+0.03*Sx,
       Xle-Cr,0.8*Rf,Zw, WC,DarkGray);
  AddQ(Xle,-0.8*Rf,Zw, Xle-Sw,-Sx,Zw+0.03*Sx, Xle-Sw-Ct,-Sx,Zw+0.03*Sx,
       Xle-Cr,-0.8*Rf,Zw, WC,DarkGray);
  If Sp.Wings>=2 Then Begin
   AddQ(Xle,0.8*Rf,Rf*1.1, Xle,Sx*0.9,Rf*1.1, Xle-Cr,Sx*0.9,Rf*1.1,
        Xle-Cr,0.8*Rf,Rf*1.1, WC,DarkGray);
   AddQ(Xle,-0.8*Rf,Rf*1.1, Xle,-Sx*0.9,Rf*1.1, Xle-Cr,-Sx*0.9,Rf*1.1,
        Xle-Cr,-0.8*Rf,Rf*1.1, WC,DarkGray);
  End;
 End;

 { empennage }
 If Sp.Cat in['C','A','J','R','U']Then HF:=L*0.15 Else HF:=L*0.14;
 If Not Sp.Delta Then Begin
  Ts:=MaxR(Sx*0.35,Sp.Span*0.12);
  If Sp.Cat='C' Then Ts:=Rf*0.7;
  AddQ(-0.38*L,0.3*Rf,0.03*L, -0.42*L,Ts,0.03*L, -0.48*L,Ts,0.03*L,
       -0.48*L,0.3*Rf,0.03*L, WC,DarkGray);
  AddQ(-0.38*L,-0.3*Rf,0.03*L, -0.42*L,-Ts,0.03*L, -0.48*L,-Ts,0.03*L,
       -0.48*L,-0.3*Rf,0.03*L, WC,DarkGray);
 End;
 AddQ(-0.33*L,0,0.5*Rf, -0.48*L,0,0.5*Rf, -0.5*L,0,HF, -0.44*L,0,HF,
      Sp.Col2,DarkGray);

 { moteurs }
 N:=Sp.NEng;
 If N>6 Then N:=6;
 If Sp.Cat='C' Then Begin
  { rotor principal }
  If F.Spool>0.1 Then Ang:=FrameNo*0.7 Else Ang:=0.4;
  AddQ(Cos(Ang)*Sx,Sin(Ang)*Sx,Rf*1.4,
       Cos(Ang)*Sx-0.04*Sx*Sin(Ang),Sin(Ang)*Sx+0.04*Sx*Cos(Ang),Rf*1.4,
       -Cos(Ang)*Sx+0.04*Sx*Sin(Ang),-Sin(Ang)*Sx-0.04*Sx*Cos(Ang),Rf*1.4,
       -Cos(Ang)*Sx,-Sin(Ang)*Sx,Rf*1.4,DarkGray,-1);
 End
  Else
 If Sp.Cat in['P','T','H']Then Begin
  If(N=1)or Odd(N)Then AddProp(0.52*L,0,0,Rf*1.7);
  Pairs:=N div 2;
  If Sp.Cat='H' Then Pairs:=0;
  Hl:=0.045*L; Rd:=0.022*L;
  If Rd<0.25 Then Rd:=0.25;
  If Hl<0.5 Then Hl:=0.5;
  For K:=0 to Pairs-1 do Begin
   Yk:=Sx*(0.22+0.2*K);
   Xk:=Xle-Sw*Yk/Sx+0.02*L;
   AddEngine(Xk,Yk,Zw-0.1*Rf,Hl,Rd,WC);
   AddEngine(Xk,-Yk,Zw-0.1*Rf,Hl,Rd,WC);
   AddProp(Xk+Hl+0.01*L,Yk,Zw-0.1*Rf,Rd*2.2);
   AddProp(Xk+Hl+0.01*L,-Yk,Zw-0.1*Rf,Rd*2.2);
  End;
 End
  Else
 If(Sp.Cat='J')and(N>=2)and(Sp.MTow>20000.0)Then Begin
  Hl:=0.045*L; Rd:=0.022*L;
  For K:=0 to (N div 2)-1 do Begin
   Yk:=Sx*(0.28+0.18*K);
   Xk:=Xle-Sw*Yk/Sx+0.02*L;
   AddEngine(Xk,Yk,Zw-1.6*Rd,Hl,Rd,WC);
   AddEngine(Xk,-Yk,Zw-1.6*Rd,Hl,Rd,WC);
  End;
 End;

 { flotteurs ou coque }
 If Sp.Float Then Begin
  If Sp.MTow<8000.0 Then Begin
   AddEngine(0.0,0.28*Sx,Zw-Rf*1.4,0.28*L,0.04*L,LightGray);
   AddEngine(0.0,-0.28*Sx,Zw-Rf*1.4,0.28*L,0.04*L,LightGray);
  End
   Else Begin
    AddEngine(0.05*L,0.92*Sx,Zw-0.02*L,0.05*L,0.015*L,LightGray);
    AddEngine(0.05*L,-0.92*Sx,Zw-0.02*L,0.05*L,0.015*L,LightGray);
   End;
 End;
End;

Procedure SortAndDrawModel(Const C:TCam);
Var
 I,J,T:Integer;
 Q:TVec;
 K:Integer;
 Pts:TPoly3;
 Sum:Real;
Begin
 For I:=0 to MPN-1 do Begin
  Sum:=0.0;
  For K:=0 to MP[I].N-1 do Begin
   ToCam(C,MP[I].P[K],Q);
   Sum:=Sum+Q.Z;
  End;
  MP[I].Key:=Sum/MP[I].N;
  MPO[I]:=I;
 End;
 For I:=1 to MPN-1 do Begin
  T:=MPO[I];
  J:=I-1;
  While(J>=0)and(MP[MPO[J]].Key<MP[T].Key)do Begin
   MPO[J+1]:=MPO[J];
   Dec(J);
  End;
  MPO[J+1]:=T;
 End;
 For I:=0 to MPN-1 do Begin
  T:=MPO[I];
  For K:=0 to MP[T].N-1 do Pts[K]:=MP[T].P[K];
  DrawPoly3D(C,Pts,MP[T].N,MP[T].Col,MP[T].Line);
 End;
End;

Procedure DrawPlane(Const C:TCam;Var F:TFlt);
Var
 Sp:TSpec;
 A,B,P:TVec;
 K:Integer;
 Sh:TPoly3;
 Ang,Fx,Fy,Fn,Ex,Ey,Hh,Fm,Th:Real;
 ShCol:LongInt;
Begin
 Sp:=Specs[F.Spec];
 { ombre au sol : decalee selon le soleil, orientee dans le sens de l'avion }
 Th:=TerrainH(F.P.X,F.P.Y);
 Hh:=MaxR(0.0,F.P.Z-Th-Sp.GearH);
 If Hh>3000.0 Then Hh:=3000.0;
 Fx:=F.F.X; Fy:=F.F.Y;
 Fn:=Sqrt(Fx*Fx+Fy*Fy);
 If Fn<0.2 Then Begin Fx:=0.0; Fy:=1.0; Fn:=1.0; End;
 Fx:=Fx/Fn; Fy:=Fy/Fn;
 For K:=0 to 15 do Begin
  Ang:=K*2.0*Pi/16.0;
  Ex:=Cos(Ang)*Sp.Len*0.45;
  Ey:=Sin(Ang)*Sp.Span*0.5;
  VSet(Sh[K],F.P.X-Sun.X/Sun.Z*Hh+Fx*Ex+Fy*Ey,
       F.P.Y-Sun.Y/Sun.Z*Hh+Fy*Ex-Fx*Ey,Th+0.2);
 End;
 If(Not Night)and(Not InLake(F.P.X,F.P.Y))Then Begin
  ShCol:=DarkGray;
  DrawPoly3D(C,Sh,16,ShCol,-1);
 End;
 Fm:=0.0;
 If Sp.Ab Then Fm:=Clamp((F.Spool-0.85)/0.15,0.0,1.0) Else
 If Sp.Cat='R' Then Fm:=Clamp(F.Spool,0.0,1.0);
 If MReady Then
  MdlDraw(C,F.P,F.F,F.R,F.U,F.GearPos,F.Spool,Fm,Sp.Retract,Night)
 Else Begin
  BuildPlane(F);
  SortAndDrawModel(C);
 End;
 { train d'atterrissage }
 If(Not MReady)and(F.GearPos>0.5)and((Not Sp.Float)or Sp.Amph)Then Begin
  LocW(0.05*Sp.Len,0.2*Sp.Span/2.0,-Sp.GearH*0.2,A);
  LocW(0.05*Sp.Len,0.2*Sp.Span/2.0,-Sp.GearH,B);
  DrawLine3D(C,A,B,Black);
  LocW(0.05*Sp.Len,-0.2*Sp.Span/2.0,-Sp.GearH*0.2,A);
  LocW(0.05*Sp.Len,-0.2*Sp.Span/2.0,-Sp.GearH,B);
  DrawLine3D(C,A,B,Black);
  LocW(0.3*Sp.Len,0,-Sp.GearH*0.2,A);
  LocW(0.3*Sp.Len,0,-Sp.GearH,B);
  DrawLine3D(C,A,B,Black);
 End;
End;

{ ------------------------------------------------------------------ }
{ Camera et scene                                                    }
{ ------------------------------------------------------------------ }

Procedure LookAt(Var C:TCam;Const Tgt:TVec);
Var
 Z:TVec;
Begin
 C.F.X:=Tgt.X-C.P.X; C.F.Y:=Tgt.Y-C.P.Y; C.F.Z:=Tgt.Z-C.P.Z;
 VNormalize(C.F);
 VSet(Z,0.0,0.0,1.0);
 VCross(C.F,Z,C.R);
 If Sqrt(Dot(C.R,C.R))<0.01 Then VSet(C.R,1.0,0.0,0.0);
 VNormalize(C.R);
 VCross(C.R,C.F,C.U);
End;

Function NearestAirport(Const P:TVec):Integer;
Var
 I,Best:Integer;
 D,BD:Real;
Begin
 Best:=0; BD:=1E30;
 For I:=0 to NB_AIRPORT-1 do Begin
  D:=Sqr(Aps[I].X-P.X)+Sqr(Aps[I].Y-P.Y);
  If D<BD Then Begin BD:=D; Best:=I; End;
 End;
 NearestAirport:=Best;
End;

Procedure BuildCamera(Var C:TCam;Var F:TFlt);
Var
 Sp:TSpec;
 Tw:TVec;
 D,Dist:Real;
 Ap:Integer;
Begin
 Sp:=Specs[F.Spec];
 C.Foc:=FOC0*ViewW/640.0;
 C.CX:=ViewW/2.0;
 C.CY:=ViewH/2.0;
 Case ViewMode of
  VIEW_CHASE:Begin
     Dist:=Sp.Len*2.0+5.0;
     C.P.X:=F.P.X-F.F.X*Dist;
     C.P.Y:=F.P.Y-F.F.Y*Dist;
     C.P.Z:=F.P.Z-F.F.Z*Dist+Dist*0.3;
     LookAt(C,F.P);
    End;
  VIEW_TOWER:Begin
     Ap:=NearestAirport(F.P);
     LocalToWorld(Ap,120.0,175.0,43.0,Tw);
     C.P:=Tw;
     D:=Sqrt(Sqr(F.P.X-Tw.X)+Sqr(F.P.Y-Tw.Y)+Sqr(F.P.Z-Tw.Z));
     If D>60000.0 Then Begin
      Dist:=Sp.Len*2.0+5.0;
      C.P.X:=F.P.X-F.F.X*Dist;
      C.P.Y:=F.P.Y-F.F.Y*Dist;
      C.P.Z:=F.P.Z-F.F.Z*Dist+Dist*0.3;
     End
      Else
     C.Foc:=FOC0*ViewW/640.0*Clamp(D/(Sp.Len*8.0),1.0,14.0);
     LookAt(C,F.P);
    End;
  Else Begin
     C.P.X:=F.P.X+F.F.X*Sp.EyeF+F.U.X*Sp.EyeU;
     C.P.Y:=F.P.Y+F.F.Y*Sp.EyeF+F.U.Y*Sp.EyeU;
     C.P.Z:=F.P.Z+F.F.Z*Sp.EyeF+F.U.Z*Sp.EyeU;
     C.F:=F.F; C.R:=F.R; C.U:=F.U;
    End;
 End;
End;

{ Ajoute un objet a la liste a trier }
Procedure AddObj(Kind,Idx:Integer;Dist:Real);
Begin
 If NObj>=MAX_OBJ Then Exit;
 ObjKind[NObj]:=Kind;
 ObjIdx[NObj]:=Idx;
 ObjDist[NObj]:=Dist;
 Inc(NObj);
End;

Procedure SortObjects;
Var
 I,J,K,Ix:Integer;
 Kd:Byte;
 D:Real;
Begin
 For I:=1 to NObj-1 do Begin
  Kd:=ObjKind[I]; Ix:=ObjIdx[I]; D:=ObjDist[I];
  J:=I-1;
  While(J>=0)and(ObjDist[J]<D)do Begin
   ObjKind[J+1]:=ObjKind[J];
   ObjIdx[J+1]:=ObjIdx[J];
   ObjDist[J+1]:=ObjDist[J];
   Dec(J);
  End;
  ObjKind[J+1]:=Kd; ObjIdx[J+1]:=Ix; ObjDist[J+1]:=D;
 End;
End;

Procedure CollectObjects(Const C:TCam;Var F:TFlt);
Var
 I:Integer;
 Q,V:TVec;
 D,Cr:Real;
Begin
 NObj:=0;
 InCloud:=False;
 For I:=0 to MAX_MTN-1 do Begin
  VSet(V,Mtns[I].X,Mtns[I].Y,0.0);
  ToCam(C,V,Q);
  D:=Sqrt(Q.X*Q.X+Q.Y*Q.Y+Q.Z*Q.Z);
  If(D<120000.0)and(D-Mtns[I].R<WxVis*1.5)and(Q.Z+Mtns[I].R>0.0)Then
   AddObj(OBJ_MTN,I,MaxR(0.0,D-0.7*Mtns[I].R));
 End;
 For I:=0 to NBld-1 do Begin
  VSet(V,Blds[I].X,Blds[I].Y,Blds[I].Z0+Blds[I].H/2.0);
  ToCam(C,V,Q);
  D:=Sqrt(Q.X*Q.X+Q.Y*Q.Y+Q.Z*Q.Z);
  If(D<MinR(18000.0,WxVis*1.2))and(Q.Z>-Blds[I].W-Blds[I].D)Then
   AddObj(OBJ_BLD,I,D);
 End;
 For I:=0 to CloudCount-1 do Begin
  CloudPos(I,C.P,V.X,V.Y,V.Z,Cr);
  ToCam(C,V,Q);
  D:=Sqrt(Q.X*Q.X+Q.Y*Q.Y+Q.Z*Q.Z);
  If D<Cr*0.8 Then InCloud:=True;
  If(D<MinR(45000.0,WxVis*2.0+Cr))and(Q.Z>-Cr)Then AddObj(OBJ_CLD,I,D);
 End;
 If TorOn Then Begin
  D:=Sqrt(Sqr(TorX-C.P.X)+Sqr(TorY-C.P.Y));
  If D<MinR(40000.0,WxVis*2.2)Then AddObj(OBJ_TORN,0,D);
 End;
 If ViewMode<>VIEW_COCKPIT Then Begin
  D:=Sqrt(Sqr(F.P.X-C.P.X)+Sqr(F.P.Y-C.P.Y)+Sqr(F.P.Z-C.P.Z));
  AddObj(OBJ_PLANE,0,D);
 End;
 SortObjects;
End;

{ Cadre du cockpit : tableau de bord }
Procedure DrawCockpitFrame;
Var
 P:Array[0..3] Of PointType;
 HW:Integer;
Begin
 HW:=ViewW div 2;
 P[0].X:=0;           P[0].Y:=ViewH-22;
 P[1].X:=HW-ViewW div 5; P[1].Y:=ViewH-30;
 P[2].X:=HW+ViewW div 5; P[2].Y:=ViewH-30;
 P[3].X:=ViewW-1;     P[3].Y:=ViewH-22;
 SetFillStyle(SolidFill,DarkGray);
 SetColor(Black);
 Bar(0,ViewH-21,ViewW-1,ViewH-1);
 FillPoly(4,P);
 SetColor(White);
 Line(HW,ViewH-44,HW,ViewH-34);
 Line(HW-10,ViewH-39,HW+10,ViewH-39);
End;

Procedure RenderScene(Var C:TCam;Var F:TFlt);
Var
 I,K:Integer;
Begin
 SetViewPort(0,0,ViewW-1,ViewH-1,True);
 VX1:=0; VY1:=0; VX2:=ViewW-1; VY2:=ViewH-1;
 DrawSky(C);
 DrawFields(C);
 DrawLakes(C);
 For I:=0 to NB_AIRPORT-1 do DrawAirport(C,I);
 DrawHaze(C.R.Z/C.Foc,-C.U.Z/C.Foc,
          -C.CX*C.R.Z/C.Foc+C.CY*C.U.Z/C.Foc+C.F.Z);
 CollectObjects(C,F);
 For K:=0 to NObj-1 do
  Case ObjKind[K] of
   OBJ_MTN:DrawMountain(C,ObjIdx[K]);
   OBJ_BLD:DrawBuilding(C,ObjIdx[K]);
   OBJ_CLD:DrawCloud(C,ObjIdx[K]);
   OBJ_PLANE:DrawPlane(C,F);
   OBJ_TORN:DrawTornado(C);
  End;
 DrawWeatherFX(C);
 If InCloud and(ViewMode=VIEW_COCKPIT)Then Begin
  If Night or(WxDark>0.5)Then SetFillStyle(SolidFill,DarkGray)
                         Else SetFillStyle(SolidFill,LightGray);
  Bar(0,0,ViewW-1,ViewH-1);
  DrawWeatherFX(C);
 End;
 If ViewMode=VIEW_COCKPIT Then DrawCockpitFrame;
End;

{ ------------------------------------------------------------------ }
{ Navigation                                                         }
{ ------------------------------------------------------------------ }

{ Distance, relevement et guidage ILS vers l'aeroport Ap }
Procedure ComputeNav(Var F:TFlt;Ap:Integer;Var Dist,Brg,LocDev,GsDev:Real;
                     Var Ils:Boolean);
Var
 DX,DY,A,B,S,AT,DD,Roff,DAim:Real;
Begin
 DX:=Aps[Ap].X-F.P.X;
 DY:=Aps[Ap].Y-F.P.Y;
 Dist:=Sqrt(DX*DX+DY*DY);
 Brg:=ATan2(DX,DY)*180.0/Pi;
 If Brg<0.0 Then Brg:=Brg+360.0;
 AirportLocal(Ap,F.P.X,F.P.Y,A,B);
 If A<0.0 Then S:=1.0 Else S:=-1.0;
 AT:=-S*Aps[Ap].Len/2.0;
 DD:=(AT-A)*S;
 If Aps[Ap].AxisX Then Roff:=-S*B Else Roff:=S*B;
 Ils:=False;
 LocDev:=0.0;
 GsDev:=0.0;
 If(DD>200.0)and(DD<30000.0)and(Abs(Roff)<DD*0.25)Then Begin
  Ils:=True;
  DAim:=DD+300.0;
  LocDev:=ArcTan(Roff/DD)*180.0/Pi;
  GsDev:=ArcTan(MaxR(F.P.Z,1.0)/DAim)*180.0/Pi-3.0;
 End;
End;

{ Avertissement le plus important (0 = aucun) }
Function CurrentWarning(Var F:TFlt):Integer;
Var
 Sp:TSpec;
 H1,H2,AGL:Real;
Begin
 CurrentWarning:=0;
 If F.Crashed Then Exit;
 Sp:=Specs[F.Spec];
 AGL:=F.P.Z-TerrainH(F.P.X,F.P.Y);
 If F.Fuel<=0.0 Then CurrentWarning:=W_NOFUEL;
 If(F.IAS>Sp.Vne)or((F.Mach>Sp.McritW+0.07)and(Sp.WaveK>0.3))Then
  CurrentWarning:=W_OVERSPD;
 If(F.GLoad>Sp.NLim)or(F.GLoad<-Sp.NLim*0.5)Then CurrentWarning:=W_OVERG;
 If TorDist<6000.0 Then CurrentWarning:=W_TORNADO;
 If Sp.Retract and(Not F.GearDn)and(AGL<250.0)and(F.V.Z<-1.0)and
    (F.Thr<0.4)and(Not F.OnGround)Then CurrentWarning:=W_GEAR;
 If Not F.OnGround Then Begin
  H1:=TerrainH(F.P.X+F.V.X*6.0,F.P.Y+F.V.Y*6.0);
  H2:=TerrainH(F.P.X+F.V.X*3.0,F.P.Y+F.V.Y*3.0);
  If((H1>60.0)and(F.P.Z+F.V.Z*6.0<H1+40.0))or
    ((H2>60.0)and(F.P.Z+F.V.Z*3.0<H2+30.0))or
    ((AGL<150.0)and(F.V.Z<-9.0))Then CurrentWarning:=W_PULLUP;
  If F.Stalled Then CurrentWarning:=W_STALL;
 End;
End;

{ ------------------------------------------------------------------ }
{ Instruments                                                        }
{ ------------------------------------------------------------------ }

Const
 PNL_Y  = 336;
 CY_I   = 392;       { centre vertical des cadrans }
 R_I    = 46;

Var
 LastTxt : Array[0..3] Of String;

Function InstChanged(Idx:Integer;Key:LongInt):Boolean;
Begin
 If InstKey[Idx]<>Key Then Begin
  InstKey[Idx]:=Key;
  InstChanged:=True;
 End
  Else InstChanged:=False;
End;

Procedure InvalidatePanel;
Var
 I:Integer;
Begin
 For I:=0 to 15 do InstKey[I]:=-99999;
 For I:=0 to 3 do LastTxt[I]:='';
End;

Procedure DrawPanelBackground;
Begin
 SetViewPort(0,0,ScrW-1,ScrH-1,True);
 SetFillStyle(SolidFill,Black);
 Bar(0,ViewH,ScrW-1,ScrH-1);
 CtxPanel;
 SetFillStyle(SolidFill,Black);
 Bar(0,PNL_Y,SCR_W-1,479);
 SetColor(LightGray);
 Line(0,PNL_Y,SCR_W-1,PNL_Y);
 SetColor(DarkGray);
 Line(0,PNL_Y+1,SCR_W-1,PNL_Y+1);
 InvalidatePanel;
End;

Procedure PutText(X,Y:Integer;Const S:String;Col:Integer);
Begin
 SetColor(Col);
 OutTextXY(X,Y,S);
End;

Procedure PutTextC(CX,Y:Integer;Const S:String;Col:Integer);
Begin
 SetColor(Col);
 OutTextXY(CX-Length(S)*4,Y,S);
End;

{ Position sur un cadran : angle en degres depuis midi, sens horaire }
Procedure DialPt(CX,CY:Integer;Ang,Rad:Real;Var X,Y:Integer);
Begin
 X:=CX+Round(Rad*Sin(Ang*Pi/180.0));
 Y:=CY-Round(Rad*Cos(Ang*Pi/180.0));
End;

Procedure Needle(CX,CY:Integer;Ang,R1,R2:Real;Col:Integer);
Var
 X1,Y1,X2,Y2:Integer;
Begin
 DialPt(CX,CY,Ang,R1,X1,Y1);
 DialPt(CX,CY,Ang,R2,X2,Y2);
 SetColor(Col);
 Line(X1,Y1,X2,Y2);
End;

Procedure DialFace(CX:Integer);
Begin
 SetFillStyle(SolidFill,Black);
 Bar(CX-R_I-3,CY_I-R_I-3,CX+R_I+3,CY_I+R_I+3);
 SetColor(LightGray);
 Circle(CX,CY_I,R_I);
 SetColor(DarkGray);
 Circle(CX,CY_I,R_I+1);
End;

{ Arc colore sur un cadran (angles de cadran) }
Procedure DialArc(CX:Integer;A1,A2:Real;Col:Integer);
Var
 A:Real;
Begin
 A:=A1;
 While A<=A2 do Begin
  Needle(CX,CY_I,A,R_I-2,R_I-4,Col);
  A:=A+3.0;
 End;
End;

Function SpdAng(Kn:Real;Max:Integer):Real;
Begin
 SpdAng:=-135.0+270.0*Clamp(Kn/Max,0.0,1.05);
End;

{ Anemometre }
Procedure DrawASI(Var F:TFlt);
Var
 Sp:TSpec;
 CX,K,N:Integer;
 Spd,Vs1,Vs0,M:Real;
 S:String;
 X,Y:Integer;
Begin
 CX:=56;
 Sp:=Specs[F.Spec];
 Spd:=F.IAS*KT;
 If Not InstChanged(0,Round(Spd*2.0)+OptNight*100000)Then Exit;
 DialFace(CX);
 M:=Sp.Empty+F.Fuel;
 Vs1:=Sqrt(2.0*M*G0/(1.225*Sp.S*Sp.CLmax))*KT;
 Vs0:=Sqrt(2.0*M*G0/(1.225*Sp.S*Sp.CLmaxF))*KT;
 DialArc(CX,SpdAng(Vs1,Sp.VDial),SpdAng(Sp.Vne*KT*0.8,Sp.VDial),LightGreen);
 DialArc(CX,SpdAng(Sp.Vne*KT*0.8,Sp.VDial),SpdAng(Sp.Vne*KT,Sp.VDial),Yellow);
 If Sp.HasFlaps Then
  DialArc(CX,SpdAng(Vs0,Sp.VDial),SpdAng(Vs0*1.7,Sp.VDial),White);
 Needle(CX,CY_I,SpdAng(Sp.Vne*KT,Sp.VDial),R_I,R_I-8,LightRed);
 N:=Sp.VDial div 10;
 For K:=0 to 10 do Begin
  If K mod 2=0 Then Begin
   Needle(CX,CY_I,SpdAng(K*N,Sp.VDial),R_I-5,R_I-9,White);
   If Sp.VDial>=1000 Then Str(Round(K*N/100.0),S) Else Str(K*N,S);
   DialPt(CX,CY_I,SpdAng(K*N,Sp.VDial),R_I-17,X,Y);
   PutTextC(X,Y-4,S,White);
  End
   Else Needle(CX,CY_I,SpdAng(K*N,Sp.VDial),R_I-5,R_I-7,LightGray);
 End;
 Str(Round(Spd),S);
 PutTextC(CX,CY_I+14,S,LightCyan);
 If Sp.VDial>=1000 Then PutTextC(CX,CY_I+25,'kt x100',LightGray)
                  Else PutTextC(CX,CY_I+25,'kt',LightGray);
 Needle(CX,CY_I,SpdAng(Spd,Sp.VDial),0,R_I-7,White);
 SetFillStyle(SolidFill,LightGray);
 Bar(CX-1,CY_I-1,CX+1,CY_I+1);
End;

{ Horizon artificiel }
Procedure DrawAH(Var F:TFlt);
Const
 AX = 108;
 AY = 342;
 AS_ = 100;
Var
 Ps,Th,Ph,SR,CR,Dpx:Real;
 CXl,CYl,I,X1,Y1,X2,Y2:Integer;
 Pts:Array[0..3] Of PointType;
 HX,HY,DX,DY,NX,NY,Pp:Real;
 K:Integer;
Begin
 AxesToEuler(F.F,F.R,F.U,Ps,Th,Ph);
 If Not InstChanged(1,Round(Th*180.0/Pi*4.0)*1000+Round(Ph*180.0/Pi*2.0)+
                    OptNight*7)Then Exit;
 SetVV(AX,AY,AX+AS_,AY+AS_);
 CXl:=AS_ div 2; CYl:=AS_ div 2;
 SetFillStyle(SolidFill,LightBlue);
 Bar(0,0,AS_,AS_);
 { sol : demi-plan du cote "bas" }
 Dpx:=Th*180.0/Pi*1.8;
 SR:=Sin(Ph); CR:=Cos(Ph);
 DX:=CR; DY:=-SR;
 NX:=SR; NY:=CR;
 HX:=CXl+NX*Dpx; HY:=CYl+NY*Dpx;
 Pts[0].X:=Round(HX-DX*200.0); Pts[0].Y:=Round(HY-DY*200.0);
 Pts[1].X:=Round(HX+DX*200.0); Pts[1].Y:=Round(HY+DY*200.0);
 Pts[2].X:=Round(HX+DX*200.0+NX*200.0);
 Pts[2].Y:=Round(HY+DY*200.0+NY*200.0);
 Pts[3].X:=Round(HX-DX*200.0+NX*200.0);
 Pts[3].Y:=Round(HY-DY*200.0+NY*200.0);
 SetFillStyle(SolidFill,Brown);
 SetColor(Brown);
 FillPoly(4,Pts);
 SetColor(White);
 Line(Pts[0].X,Pts[0].Y,Pts[1].X,Pts[1].Y);
 { echelle de tangage }
 For K:=-3 to 3 do
  If K<>0 Then Begin
   Pp:=K*10.0;
   HX:=CXl+NX*(Th*180.0/Pi-Pp)*1.8;
   HY:=CYl+NY*(Th*180.0/Pi-Pp)*1.8;
   If Abs(K)=2 Then Dpx:=14.0 Else Dpx:=8.0;
   X1:=Round(HX-DX*Dpx); Y1:=Round(HY-DY*Dpx);
   X2:=Round(HX+DX*Dpx); Y2:=Round(HY+DY*Dpx);
   SetColor(White);
   Line(X1,Y1,X2,Y2);
  End;
 { repere d'inclinaison }
 For K:=-6 to 6 do Begin
  Pp:=K*10.0;
  If Abs(K)<=3 Then Begin
   X1:=CXl+Round(46.0*Sin(Pp*Pi/180.0));
   Y1:=CYl-Round(46.0*Cos(Pp*Pi/180.0));
   X2:=CXl+Round(41.0*Sin(Pp*Pi/180.0));
   Y2:=CYl-Round(41.0*Cos(Pp*Pi/180.0));
   SetColor(White);
   Line(X1,Y1,X2,Y2);
  End;
 End;
 X1:=CXl+Round(38.0*Sin(-Ph));
 Y1:=CYl-Round(38.0*Cos(-Ph));
 SetColor(Yellow);
 Line(X1,Y1,CXl+Round(32.0*Sin(-Ph-0.12)),CYl-Round(32.0*Cos(-Ph-0.12)));
 Line(X1,Y1,CXl+Round(32.0*Sin(-Ph+0.12)),CYl-Round(32.0*Cos(-Ph+0.12)));
 { avion fixe }
 SetColor(Yellow);
 Line(CXl-30,CYl,CXl-10,CYl);
 Line(CXl+10,CYl,CXl+30,CYl);
 Line(CXl-10,CYl,CXl-10,CYl+5);
 Line(CXl+10,CYl,CXl+10,CYl+5);
 SetFillStyle(SolidFill,Yellow);
 Bar(CXl-1,CYl-1,CXl+1,CYl+1);
 SetColor(LightGray);
 Rectangle(0,0,AS_,AS_);
 SetVV(0,0,639,479);
End;

{ Altimetre }
Procedure DrawALT(Var F:TFlt);
Var
 CX,K:Integer;
 Ft_:Real;
 S:String;
 X,Y:Integer;
Begin
 CX:=262;
 Ft_:=F.P.Z*FT;
 If Not InstChanged(2,Round(Ft_/5.0))Then Exit;
 DialFace(CX);
 For K:=0 to 49 do
  If K mod 5=0 Then Needle(CX,CY_I,K*7.2,R_I-2,R_I-8,White)
               Else Needle(CX,CY_I,K*7.2,R_I-2,R_I-5,LightGray);
 For K:=0 to 9 do Begin
  Str(K,S);
  DialPt(CX,CY_I,K*36.0,R_I-15,X,Y);
  PutTextC(X,Y-4,S,White);
 End;
 Str(Round(Ft_),S);
 PutTextC(CX,CY_I+14,S,LightCyan);
 PutTextC(CX,CY_I+25,'ft',LightGray);
 Needle(CX,CY_I,Frac(Ft_/10000.0)*360.0,0,R_I-24,LightGray);
 Needle(CX,CY_I,Frac(Ft_/1000.0)*360.0,0,R_I-6,White);
 SetFillStyle(SolidFill,LightGray);
 Bar(CX-1,CY_I-1,CX+1,CY_I+1);
End;

{ Conservateur de cap }
Procedure DrawHDG(Var F:TFlt);
Var
 CX,K,X,Y,X2,Y2:Integer;
 Hd,A,Dst,Brg,Loc,Gs:Real;
 S:String;
 Ils:Boolean;
Begin
 CX:=366;
 Hd:=HeadingDeg(F.F);
 ComputeNav(F,DestAp,Dst,Brg,Loc,Gs,Ils);
 If Not InstChanged(3,Round(Hd*2.0)*1000+Round(Brg)+Ord(F.AP)*300000+
                    Round(F.APHdg)*7)Then Exit;
 DialFace(CX);
 For K:=0 to 35 do Begin
  A:=K*10.0-Hd;
  If K mod 3=0 Then Begin
   Needle(CX,CY_I,A,R_I-2,R_I-8,White);
   If K=0 Then S:='N' Else If K=9 Then S:='E' Else
   If K=18 Then S:='S' Else If K=27 Then S:='W'
   Else Str(K,S);
   DialPt(CX,CY_I,A,R_I-17,X,Y);
   PutTextC(X,Y-4,S,White);
  End
   Else Needle(CX,CY_I,A,R_I-2,R_I-5,LightGray);
 End;
 { index de cap du pilote automatique }
 If F.AP Then Begin
  DialPt(CX,CY_I,F.APHdg-Hd-4.0,R_I+1,X,Y);
  DialPt(CX,CY_I,F.APHdg-Hd+4.0,R_I+1,X2,Y2);
  SetColor(LightCyan);
  Line(X,Y,X2,Y2);
  Needle(CX,CY_I,F.APHdg-Hd,R_I,R_I-6,LightCyan);
 End;
 { aiguille vers la destination }
 Needle(CX,CY_I,Brg-Hd,R_I-26,R_I-34,Yellow);
 Needle(CX,CY_I,Brg-Hd,0,R_I-34,Yellow);
 { cap numerique au centre }
 Str(Round(Hd),S);
 While Length(S)<3 do S:='0'+S;
 SetFillStyle(SolidFill,Black);
 Bar(CX-13,CY_I-6,CX+13,CY_I+6);
 SetColor(DarkGray);
 Rectangle(CX-13,CY_I-6,CX+13,CY_I+6);
 PutTextC(CX,CY_I-4,S,LightCyan);
 SetColor(Yellow);
 Line(CX,CY_I-R_I-3,CX-4,CY_I-R_I-9);
 Line(CX,CY_I-R_I-3,CX+4,CY_I-R_I-9);
End;

{ Variometre }
Procedure DrawVSI(Var F:TFlt);
Var
 Sp:TSpec;
 CX,K,X,Y,Sc:Integer;
 Vs,A,Ratio:Real;
 S:String;
Begin
 CX:=470;
 Sp:=Specs[F.Spec];
 Sc:=Sp.VSScale;
 If Sc<100 Then Sc:=2000;
 Vs:=F.V.Z*FT*60.0;
 If Not InstChanged(4,Round(Vs/20.0))Then Exit;
 DialFace(CX);
 For K:=-4 to 4 do Begin
  A:=-90.0+K/4.0*170.0;
  Needle(CX,CY_I,A,R_I-2,R_I-8,White);
  If(K<>0)and(K mod 2=0)Then Begin
   Ratio:=Abs(K)/4.0*Sc;
   If Sc>=1000 Then Str(Round(Ratio/1000.0),S) Else Str(Round(Ratio/100.0),S);
   DialPt(CX,CY_I,A,R_I-16,X,Y);
   PutTextC(X,Y-4,S,White);
  End;
 End;
 For K:=-8 to 8 do
  If K mod 2<>0 Then
   Needle(CX,CY_I,-90.0+K/8.0*170.0,R_I-2,R_I-5,LightGray);
 If Sc>=1000 Then PutTextC(CX,CY_I-26,'x1000',LightGray)
             Else PutTextC(CX,CY_I-26,'x100',LightGray);
 Str(Round(Vs/10.0)*10,S);
 PutTextC(CX,CY_I+14,S,LightCyan);
 PutTextC(CX,CY_I+25,'ft/min',LightGray);
 Needle(CX,CY_I,-90.0+Clamp(Vs,-Sc,Sc)/Sc*170.0,0,R_I-6,LightGreen);
 SetFillStyle(SolidFill,LightGray);
 Bar(CX-1,CY_I-1,CX+1,CY_I+1);
End;

Procedure VBarN(X:Integer;Frac_:Real;Col:Integer);
Var
 H:Integer;
Begin
 SetFillStyle(SolidFill,DarkGray);
 Bar(X,350,X+11,430);
 H:=Round(Clamp(Frac_,0.0,1.0)*78.0);
 SetFillStyle(SolidFill,Col);
 If H>0 Then Bar(X+1,429-H,X+10,429);
 SetColor(LightGray);
 Rectangle(X,350,X+11,430);
End;

Procedure VBar(X:Integer;Frac_:Real;Col:Integer;Const Lbl:String);
Var
 H:Integer;
Begin
 SetFillStyle(SolidFill,DarkGray);
 Bar(X,350,X+14,430);
 H:=Round(Clamp(Frac_,0.0,1.0)*78.0);
 SetFillStyle(SolidFill,Col);
 If H>0 Then Bar(X+1,429-H,X+13,429);
 SetColor(LightGray);
 Rectangle(X,350,X+14,430);
 SetFillStyle(SolidFill,Black);
 Bar(X-8,432,X+24,441);
 PutTextC(X+7,433,Copy(Lbl,1,4),LightGray);
End;

{ Manette, regime moteur (un par moteur, 4 au plus), carburant }
Procedure DrawBars(Var F:TFlt);
Var
 Sp:TSpec;
 Fu:Real;
 Col,N,I,X:Integer;
 L:String;
Begin
 Sp:=Specs[F.Spec];
 Fu:=F.Fuel/Sp.FuelCap;
 If Not InstChanged(5,Round(F.Thr*100.0)*100000+Round(F.Spool*100.0)*1000+
                    Round(Fu*100.0)*10+Ord(F.Fuel<=0.0))Then Exit;
 SetFillStyle(SolidFill,Black);
 Bar(520,340,SCR_W-1,445);
 N:=Sp.NEng;
 If N>4 Then N:=4;
 If N<1 Then N:=1;
 If Sp.Cat='G' Then Begin
  { planeur : seule la manette de remorquage }
  VBar(528,F.Thr,Yellow,Tr(L_TOW));
  Exit;
 End;
 Case Sp.Cat of
  'P':L:='RPM';
  'T':L:='TRQ';
  'R':L:='RKT';
  'C':L:='NR';
  'H':L:='PED';
  Else L:='N1';
 End;
 If Sp.Cat='H' Then Begin
  VBar(536,F.Thr,Yellow,Tr(L_THR));
  VBar(580,F.Fuel/Sp.FuelCap,LightCyan,Tr(L_STAM));
  Exit;
 End;
 VBar(522,F.Thr,Yellow,Tr(L_THR));
 For I:=0 to N-1 do Begin
  X:=544+I*17;
  If Sp.Cat='J' Then VBarN(X,F.Spool,LightGreen) Else
  If Sp.Cat='A' Then Begin
   If F.Spool>0.85 Then VBarN(X,F.Spool,LightRed)
                   Else VBarN(X,F.Spool,LightGreen);
  End
   Else VBarN(X,F.Spool,LightGreen);
 End;
 SetFillStyle(SolidFill,Black);
 Bar(544,432,544+N*17,441);
 PutText(544,433,L,LightGray);
 If Fu<0.1 Then Col:=LightRed Else Col:=LightCyan;
 VBar(616,Fu,Col,Tr(L_FUEL));
End;

Procedure Lamp(X,Y,W:Integer;Const S:String;On:Boolean;Col:Integer);
Begin
 If On Then Begin
  SetFillStyle(SolidFill,Col);
  Bar(X,Y,X+W,Y+9);
  PutText(X+4,Y+1,S,Black);
 End
  Else Begin
   SetFillStyle(SolidFill,Black);
   Bar(X,Y,X+W,Y+9);
   SetColor(DarkGray);
   Rectangle(X,Y,X+W,Y+9);
   PutText(X+4,Y+1,S,DarkGray);
  End;
End;

Procedure TextLine(Idx,Y:Integer;Const S:String;Col:Integer);
Var
 T:String;
Begin
 T:=S;
 While Length(T)<78 do T:=T+' ';
 If LastTxt[Idx]<>T Then Begin
  LastTxt[Idx]:=T;
  SetFillStyle(SolidFill,Black);
  Bar(0,Y,SCR_W-1,Y+8);
  PutText(6,Y,S,Col);
 End;
End;

Procedure DrawStatus(Var F:TFlt);
Var
 Sp:TSpec;
 W,Id:Integer;
 Dst,Brg,Loc,Gs:Real;
 Ils:Boolean;
 S,S2:String;
 Fl_,Gr:Boolean;
 Key:LongInt;
Begin
 Sp:=Specs[F.Spec];
 Id:=CurrentWarning(F);
 Fl_:=Odd(FrameNo div 6);
 Key:=Ord(F.GearDn)+2*Ord(F.GearPos>0.99)+4*F.Flaps+16*Ord(F.Brakes)+
      32*Ord(F.AP)+64*Ord(F.Assist)+128*Ord(Fl_)+256*Id+
      100000*Ord(F.Spool>0.85)+200000*Ord(F.Thr>0.0)+
      400000*Ord(F.ATO>0)+800000*Ord(F.ATOEnd>0.0);
 If F.GearPos>0.01 Then Key:=Key+1000*Ord(F.GearPos<0.99);
 If InstChanged(6,Key)Then Begin
 
  If Not Sp.Retract Then Lamp(6,449,56,Tr(L_GEAR),True,LightGreen)
  Else If F.GearPos>=0.99 Then Lamp(6,449,56,Tr(L_GEAR),True,LightGreen)
  Else If F.GearPos<=0.01 Then Lamp(6,449,56,Tr(L_GEAR),False,0)
  Else Lamp(6,449,56,Tr(L_GEAR),Fl_,LightRed);
  If Sp.HasFlaps Then
   Lamp(68,449,76,Copy(Tr(L_FLAPS),1,5)+' '+IntStr(F.Flaps),F.Flaps>0,White)
  Else Lamp(68,449,76,Copy(Tr(L_FLAPS),1,5)+' -',False,0);
  Lamp(150,449,56,Tr(L_BRAKE),F.Brakes,Yellow);
  Lamp(212,449,28,Tr(L_AP),F.AP,LightCyan);
  Lamp(246,449,44,Tr(L_STAB),F.Assist,LightGreen);
  SetFillStyle(SolidFill,Black);
  Bar(296,447,SCR_W-1,458);
  If Sp.Ab Then Lamp(296,449,28,Tr(L_AB),F.Spool>0.85,LightRed);
  If Sp.Tow Then Lamp(296,449,52,Tr(L_TOW),F.Thr>0.0,Yellow);
  If Id<>0 Then Begin
   If Fl_ or(Id<>W_STALL)Then PutText(360,449,Tr(Id),LightRed);
  End
   Else
  { decollage automatique : message clignotant, puis retour manuel }
  If F.ATO>0 Then
   Lamp(360,449,Length(Tr(W_TOAUTO))*8+12,Tr(W_TOAUTO),Fl_,LightCyan)
  Else
  If F.ATOEnd>0.0 Then
   Lamp(360,449,Length(Tr(W_TOMAN))*8+12,Tr(W_TOMAN),Fl_,LightGreen);
 End;
 ComputeNav(F,DestAp,Dst,Brg,Loc,Gs,Ils);
 S:=Tr(L_DEST)+' '+Aps[DestAp].Code+'  '+Tr(L_DIST)+' '+
    RealStr(Dst/NMILE,1)+' NM  BRG '+PadZ(Round(Brg),3);
 If Ils Then S:=S+'  ILS '+RealStr(Loc,1)+' / '+RealStr(Gs,1);
 If F.AP Then
  S:=S+'   AP: '+PadZ(Round(F.APHdg),3)+' / '+IntStr(Round(F.APAlt*FT))+
     ' ft / '+IntStr(Round(F.APSpd*KT))+' kt';
 TextLine(0,459,S,Yellow);
 S:='GS '+IntStr(Round(Sqrt(F.V.X*F.V.X+F.V.Y*F.V.Y)*KT))+' kt   G '+
    RealStr(F.GLoad,1);
 If F.Mach>0.3 Then S:=S+'   MACH '+RealStr(F.Mach,2);
 S:=S+'   '+Tr(L_FUEL)+' '+IntStr(Round(F.Fuel))+' kg   ';
 Case ViewMode of
  VIEW_COCKPIT:S:=S+Tr(V_COCKPIT);
  VIEW_CHASE:S:=S+Tr(V_CHASE);
  VIEW_TOWER:S:=S+Tr(V_TOWER);
  Else S:=S+Tr(V_MAP);
 End;
 S:=S+'   '+Copy(Specs[F.Spec].Name,1,22)+'   '+
    PadZ(Trunc(F.FlightT) div 60,2)+':'+PadZ(Trunc(F.FlightT) mod 60,2);
 TextLine(1,469,S,LightGray);
End;

Procedure DrawPanel(Var F:TFlt);
Begin
 CtxPanel;
 SetTextStyle(DefaultFont,HorizDir,1);
 DrawASI(F);
 DrawAH(F);
 DrawALT(F);
 DrawHDG(F);
 DrawVSI(F);
 DrawBars(F);
 DrawStatus(F);
End;

{ ------------------------------------------------------------------ }
{ Superpositions sur la vue 3D                                       }
{ ------------------------------------------------------------------ }

Procedure BigText(CX,Y:Integer;Const S:String;Size,Col:Integer);
Begin
 SetTextStyle(DefaultFont,HorizDir,Size);
 SetColor(Black);
 OutTextXY(CX-Length(S)*4*Size+Size,Y+Size,S);
 SetColor(Col);
 OutTextXY(CX-Length(S)*4*Size,Y,S);
 SetTextStyle(DefaultFont,HorizDir,1);
End;

{ Indicateur ILS dans le coin de la vue }
Procedure DrawILSBox(Var F:TFlt);
Var
 Dst,Brg,Loc,Gs:Real;
 Ils:Boolean;
 X0,Y0,X,Y:Integer;
Begin
 ComputeNav(F,DestAp,Dst,Brg,Loc,Gs,Ils);
 If Not Ils Then Exit;
 X0:=584; Y0:=8;
 SetFillStyle(SolidFill,Black);
 Bar(X0,Y0,X0+50,Y0+50);
 SetColor(LightGray);
 Rectangle(X0,Y0,X0+50,Y0+50);
 SetColor(DarkGray);
 Line(X0+25,Y0+2,X0+25,Y0+48);
 Line(X0+2,Y0+25,X0+48,Y0+25);
 X:=X0+25-Round(Clamp(Loc,-2.5,2.5)*9.0);
 Y:=Y0+25+Round(Clamp(Gs,-1.5,1.5)*14.0);
 SetColor(Yellow);
 Line(X,Y0+3,X,Y0+47);
 Line(X0+3,Y,X0+47,Y);
 PutTextC(X0+25,Y0+53,'ILS '+Aps[DestAp].Code,Yellow);
End;

Procedure DrawOverlay(Var F:TFlt);
Var
 Sp:TSpec;
 R:Integer;
Begin
 CtxOverlay;
 SetTextStyle(DefaultFont,HorizDir,1);
 If ViewMode<>VIEW_MAP Then DrawILSBox(F);
 If F.Crashed Then Begin
  SetFillStyle(SolidFill,Red);
  Bar(120,80,520,190);
  SetColor(Yellow);
  Rectangle(122,82,518,188);
  BigText(320,92,Tr(C_TITLE),3,Yellow);
  BigText(320,132,Tr(F.CrashMsg),1,White);
  BigText(320,160,Tr(C_AGAIN),1,LightGray);
  Exit;
 End;
 If MsgTime>0.0 Then BigText(320,40,MsgText,1,MsgColor);
 If Wx>WX_SUN Then Begin
  SetTextStyle(DefaultFont,HorizDir,1);
  PutText(8,8,Tr(M_WX_SUN+Wx),Yellow);
 End;
 If Paused Then BigText(320,150,Tr(W_PAUSE),3,White);
 If F.Belly Then BigText(320,60,Tr(C_BELLY),1,LightRed);
End;

{ ------------------------------------------------------------------ }
{ Carte                                                              }
{ ------------------------------------------------------------------ }

Procedure MapXY(Var F:TFlt;X,Y:Real;Var SX,SY:Integer);
Begin
 SX:=ViewW div 2+Round((X-F.P.X)/MapZoom);
 SY:=ViewH div 2-Round((Y-F.P.Y)/MapZoom);
End;

Procedure DrawMap(Var F:TFlt);
Var
 I,K,X,Y,X2,Y2,Rx,Ry:Integer;
 Pts:Array[0..3] Of PointType;
 Hd,CH,SH,PX,PY:Real;
 Ex,Ey,Hl:Real;
Begin
 SetViewPort(0,0,ViewW-1,ViewH-1,True);
 SetFillStyle(SolidFill,Green);
 Bar(0,0,ViewW-1,ViewH-1);
 { lacs }
 SetFillStyle(SolidFill,Blue); SetColor(Blue);
 For I:=0 to MAX_LAKE-1 do Begin
  MapXY(F,Lakes[I].X,Lakes[I].Y,X,Y);
  FillEllipse(X,Y,Round(Lakes[I].RX/MapZoom)+1,Round(Lakes[I].RY/MapZoom)+1);
 End;
 { montagnes }
 For I:=0 to MAX_MTN-1 do Begin
  MapXY(F,Mtns[I].X,Mtns[I].Y,X,Y);
  Rx:=Round(Mtns[I].R/MapZoom)+1;
  SetFillStyle(SolidFill,Brown); SetColor(Brown);
  FillEllipse(X,Y,Rx,Rx);
  SetFillStyle(SolidFill,LightGray); SetColor(LightGray);
  FillEllipse(X,Y,Round(Rx*0.6),Round(Rx*0.6));
  If Mtns[I].H>1900.0 Then Begin
   SetFillStyle(SolidFill,White); SetColor(White);
   FillEllipse(X,Y,Round(Rx*0.25)+1,Round(Rx*0.25)+1);
  End;
 End;
 { villes }
 SetFillStyle(SolidFill,DarkGray);
 For I:=0 to NBld-1 do Begin
  MapXY(F,Blds[I].X,Blds[I].Y,X,Y);
  If(X>0)and(X<ViewW-1)and(Y>0)and(Y<ViewH-1)Then Bar(X-1,Y-1,X+1,Y+1);
 End;
 { aeroports }
 SetTextStyle(DefaultFont,HorizDir,1);
 For I:=0 to NB_AIRPORT-1 do Begin
  MapXY(F,Aps[I].X,Aps[I].Y,X,Y);
  Hl:=Aps[I].Len/2.0/MapZoom;
  If Hl<4.0 Then Hl:=4.0;
  If Aps[I].AxisX Then Begin
   Ex:=Hl; Ey:=0.0;
  End
   Else Begin Ex:=0.0; Ey:=Hl; End;
  SetColor(Yellow);
  Line(X-Round(Ex),Y-Round(Ey),X+Round(Ex),Y+Round(Ey));
  Line(X-Round(Ex)+1,Y-Round(Ey)+1,X+Round(Ex)+1,Y+Round(Ey)+1);
  If I=DestAp Then Begin
   SetColor(Yellow);
   Circle(X,Y,10);
  End;
  PutText(X+12,Y-4,Aps[I].Code,White);
 End;
 { tornade }
 If TorOn Then Begin
  MapXY(F,TorX,TorY,X,Y);
  SetColor(LightRed);
  Circle(X,Y,6);
  Circle(X,Y,10);
  Line(X-5,Y-5,X+5,Y+5);
  Line(X-5,Y+5,X+5,Y-5);
 End;
 { route vers la destination }
 MapXY(F,F.P.X,F.P.Y,X,Y);
 MapXY(F,Aps[DestAp].X,Aps[DestAp].Y,X2,Y2);
 SetColor(Yellow);
 SetLineStyle(DashedLn,0,NormWidth);
 Line(X,Y,X2,Y2);
 SetLineStyle(SolidLn,0,NormWidth);
 { avion }
 Hd:=ATan2(F.F.X,F.F.Y);
 CH:=Cos(Hd); SH:=Sin(Hd);
 Pts[0].X:=X+Round(10*SH);
 Pts[0].Y:=Y-Round(10*CH);
 Pts[1].X:=X+Round(-6*CH-7*SH);
 Pts[1].Y:=Y+Round(-6*SH+7*CH);
 Pts[2].X:=X+Round(-3*SH);
 Pts[2].Y:=Y+Round(3*CH);
 Pts[3].X:=X+Round(6*CH-7*SH);
 Pts[3].Y:=Y+Round(6*SH+7*CH);
 SetFillStyle(SolidFill,White);
 SetColor(Black);
 FillPoly(4,Pts);
 { echelle }
 SetFillStyle(SolidFill,Black);
 Bar(8,ViewH-22,128,ViewH-6);
 SetColor(White);
 Line(14,ViewH-12,14+Round(10000.0/MapZoom),ViewH-12);
 PutText(14,ViewH-20,'10 km',White);
End;

Procedure RotPt(CX,CY:Integer;X,Y,Ang,Sc:Real;Var P:PointType);
Begin
 P.X:=CX+Round((X*Cos(Ang)-Y*Sin(Ang))*Sc);
 P.Y:=CY+Round((X*Sin(Ang)+Y*Cos(Ang))*Sc);
End;

{ Silhouette d'avion vue de dessus }
Procedure DrawLogoPlane(CX,CY:Integer;Ang,Sc:Real;Col,Col2:Integer);
Var
 P:Array[0..7] Of PointType;
 K:Integer;
Begin
 SetFillStyle(SolidFill,Col);
 SetColor(Black);
 { ailes }
 RotPt(CX,CY,4,-6,Ang,Sc,P[0]);   RotPt(CX,CY,52,14,Ang,Sc,P[1]);
 RotPt(CX,CY,52,22,Ang,Sc,P[2]);  RotPt(CX,CY,4,16,Ang,Sc,P[3]);
 FillPoly(4,P);
 RotPt(CX,CY,-4,-6,Ang,Sc,P[0]);  RotPt(CX,CY,-52,14,Ang,Sc,P[1]);
 RotPt(CX,CY,-52,22,Ang,Sc,P[2]); RotPt(CX,CY,-4,16,Ang,Sc,P[3]);
 FillPoly(4,P);
 { empennage }
 RotPt(CX,CY,4,28,Ang,Sc,P[0]);   RotPt(CX,CY,20,36,Ang,Sc,P[1]);
 RotPt(CX,CY,20,40,Ang,Sc,P[2]);  RotPt(CX,CY,4,38,Ang,Sc,P[3]);
 FillPoly(4,P);
 RotPt(CX,CY,-4,28,Ang,Sc,P[0]);  RotPt(CX,CY,-20,36,Ang,Sc,P[1]);
 RotPt(CX,CY,-20,40,Ang,Sc,P[2]); RotPt(CX,CY,-4,38,Ang,Sc,P[3]);
 FillPoly(4,P);
 { fuselage }
 SetFillStyle(SolidFill,Col2);
 RotPt(CX,CY,0,-50,Ang,Sc,P[0]);  RotPt(CX,CY,8,-32,Ang,Sc,P[1]);
 RotPt(CX,CY,8,34,Ang,Sc,P[2]);   RotPt(CX,CY,0,46,Ang,Sc,P[3]);
 RotPt(CX,CY,-8,34,Ang,Sc,P[4]);  RotPt(CX,CY,-8,-32,Ang,Sc,P[5]);
 FillPoly(6,P);
End;

Procedure DrawTitleBackground;
Const
 Bands:Array[0..7] Of Integer=(Blue,Blue,LightBlue,LightBlue,Cyan,Cyan,
                               LightCyan,LightCyan);
Var
 I:Integer;
 P:Array[0..3] Of PointType;
Begin
 For I:=0 to 7 do Begin
  SetFillStyle(SolidFill,Bands[I]);
  Bar(0,I*40,SCR_W-1,I*40+40);
 End;
 SetFillStyle(SolidFill,Green);
 Bar(0,330,SCR_W-1,479);
 P[0].X:=312; P[0].Y:=330; P[1].X:=328; P[1].Y:=330;
 P[2].X:=560; P[2].Y:=479; P[3].X:=80;  P[3].Y:=479;
 SetFillStyle(SolidFill,DarkGray);
 SetColor(DarkGray);
 FillPoly(4,P);
 SetColor(White);
 For I:=0 to 5 do Begin
  Line(320,340+I*I*4+I*6,320,346+I*I*4+I*6+I*2);
  Line(321,340+I*I*4+I*6,321,346+I*I*4+I*6+I*2);
 End;
 DrawLogoPlane(520,95,0.45,1.2,LightGray,White);
End;

Procedure CenterBig(Y:Integer;Const S:String;Size,Col:Integer);
Begin
 SetTextStyle(DefaultFont,HorizDir,Size);
 SetColor(Black);
 OutTextXY((SCR_W-Length(S)*8*Size) div 2+Size,Y+Size,S);
 SetColor(Col);
 OutTextXY((SCR_W-Length(S)*8*Size) div 2,Y,S);
 SetTextStyle(DefaultFont,HorizDir,1);
End;

Function OnOff(V:Integer):String;
Begin
 If V<>0 Then OnOff:=Tr(M_ON) Else OnOff:=Tr(M_OFF);
End;

Function OptionText(Row:Integer):String;
Begin
 Case Row of
  0:OptionText:=Tr(M_AIRCRAFT)+' : '+Specs[SLOT_CUR].Name;
  1:OptionText:=Tr(M_AIRPORT)+' : '+Aps[OptAirport].Name+' ('+
                Aps[OptAirport].Code+')';
  2:Begin
     Case OptStart of
      0:OptionText:=Tr(M_START)+' : '+Tr(M_ST_RUNWAY);
      1:OptionText:=Tr(M_START)+' : '+Tr(M_ST_FINAL);
      Else OptionText:=Tr(M_START)+' : '+Tr(M_ST_CRUISE);
     End;
    End;
  3:Begin
     If OptNight=1 Then OptionText:=Tr(M_TIME)+' : '+Tr(M_NIGHT)
                   Else OptionText:=Tr(M_TIME)+' : '+Tr(M_DAY);
    End;
  4:Begin
     Case OptWind of
      0:OptionText:=Tr(M_WIND)+' : '+Tr(M_CALM);
      1:OptionText:=Tr(M_WIND)+' : '+Tr(M_LIGHT);
      Else OptionText:=Tr(M_WIND)+' : '+Tr(M_STRONG);
     End;
    End;
  5:OptionText:=Tr(M_WEATHER)+' : '+Tr(M_WX_SUN+OptWeather);
  6:Begin
     Case OptDetail of
      1:OptionText:=Tr(M_DETAIL)+' : '+Tr(M_LOW);
      2:OptionText:=Tr(M_DETAIL)+' : '+Tr(M_MED);
      Else OptionText:=Tr(M_DETAIL)+' : '+Tr(M_HIGH);
     End;
    End;
  7:OptionText:=Tr(M_ASSIST)+' : '+OnOff(OptAssist);
  8:OptionText:=Tr(M_FLY);
  Else OptionText:=Tr(M_QUIT);
 End;
End;

Procedure ChangeOption(Row,Dir:Integer);
Begin
 Case Row of
  0:Begin
     OptPlane:=(OptPlane+Dir+NAc)mod NAc;
     LoadAircraft(OptPlane);
    End;
  1:OptAirport:=(OptAirport+Dir+NB_AIRPORT)mod NB_AIRPORT;
  2:OptStart:=(OptStart+Dir+3)mod 3;
  3:OptNight:=1-OptNight;
  4:OptWind:=(OptWind+Dir+3)mod 3;
  5:OptWeather:=(OptWeather+Dir+6)mod 6;
  6:Begin
     OptDetail:=OptDetail+Dir;
     If OptDetail<1 Then OptDetail:=3;
     If OptDetail>3 Then OptDetail:=1;
    End;
  7:OptAssist:=1-OptAssist;
 End;
End;

Function CatMsg(C:Char):Integer;
Begin
 CatMsg:=K_P+Pos(C,'PTJARUGHC')-1;
End;

{ Lit uniquement le nom d'une fiche }
Function AcName(I:Integer):String;
Var
 T:Text;
 L:String;
 N:Integer;
Begin
 AcName:='';
 If AcFile[I][1]='*' Then Begin
  AcName:=Specs[Ord(AcFile[I][2])-48].Name;
  Exit;
 End;
 Assign(T,AcDir+AcFile[I]+'.FLT');
 {$I-}
 Reset(T);
 {$I+}
 If IOResult<>0 Then Exit;
 N:=0;
 While(Not Eof(T))and(N<8)do Begin
  ReadLn(T,L);
  Inc(N);
  If Copy(L,1,5)='NAME=' Then Begin
   AcName:=Copy(L,6,40);
   N:=99;
  End;
 End;
 Close(T);
End;

{ Texte coupe en lignes de largeur W (en caracteres) }
Procedure DrawWrap(X,Y,W,MaxL:Integer;Const S:String;Col:Integer);
Var
 L,Wd:String;
 P,N:Integer;
 T:String;
Begin
 T:=S+' ';
 L:='';
 N:=0;
 While(Length(T)>0)and(N<MaxL)do Begin
  P:=Pos(' ',T);
  Wd:=Copy(T,1,P-1);
  Delete(T,1,P);
  If(Length(L)+Length(Wd)+1>W)and(L<>'')Then Begin
   PutText(X,Y+N*10,L,Col);
   Inc(N);
   L:='';
  End;
  If L='' Then L:=Wd Else L:=L+' '+Wd;
 End;
 If(L<>'')and(N<MaxL)Then PutText(X,Y+N*10,L,Col);
End;

{ Apercu 3D tournant de l'avion charge dans le cadre (418,40)-(628,190) }
Procedure DrawPreview(Ang:Real;HasModel:Boolean);
Var
 C:TCam;
 P,F,R,U:TVec;
 D,E:Real;
 Sp:TSpec;
Begin
 Sp:=Specs[SLOT_CUR];
 SetVV(419,41,627,189);
 VX1:=0; VY1:=0; VX2:=208; VY2:=148;
 SetFillStyle(SolidFill,LightCyan);
 Bar(0,0,208,82);
 SetFillStyle(SolidFill,Green);
 Bar(0,83,208,148);
 If HasModel Then Begin
  VSet(P,0.0,0.0,0.0); VSet(F,0.0,1.0,0.0);
  VSet(R,1.0,0.0,0.0); VSet(U,0.0,0.0,1.0);
  D:=MaxR(Sp.Len,Sp.Span)*1.45+2.0;
  E:=0.32;
  C.Foc:=250.0; C.CX:=104.0; C.CY:=70.0;
  VSet(C.P,D*Cos(E)*Sin(Ang),D*Cos(E)*Cos(Ang),D*Sin(E)-Sp.GearH*0.4);
  VSet(P,0.0,0.0,0.0);
  LookAt(C,P);
  MdlDraw(C,P,F,R,U,1.0,0.0,0.0,False,False);
 End
  Else DrawLogoPlane(104,75,Ang,1.2,White,LightGray);
 SetVV(0,0,639,479);
End;

{ boites de dialogue d'OS/2 (plus bas) qui remplacent le menu de pause
  et l'ecran d'aide de la version DOS }
Function PauseMenu : Integer; Forward;
Procedure ShowHelp; Forward;
{ ------------------------------------------------------------------ }
{ Commandes du clavier                                               }
{ ------------------------------------------------------------------ }

Procedure ToggleAP(Var F:TFlt);
Begin
 If F.OnGround or F.Crashed or(Specs[F.Spec].Cat='C')Then Exit;
 F.AP:=Not F.AP;
 If F.AP Then Begin
  F.APHdg:=Round(HeadingDeg(F.F)/5.0)*5.0;
  If F.APHdg>=360.0 Then F.APHdg:=0.0;
  F.APAlt:=Round(F.P.Z*FT/100.0)*100.0/FT;
  F.APSpd:=Sqrt(Sqr(F.V.X-Wind.X)+Sqr(F.V.Y-Wind.Y)+Sqr(F.V.Z-Wind.Z));
  SetMsg(Tr(W_APON),LightCyan,3.0);
 End
  Else Begin
   SetMsg(Tr(W_APOFF),LightCyan,3.0);
  End;
End;

{ Traite les touches. Retourne 0 = continuer, 1 = menu, 2 = quitter }
Function HandleKeys(Var F:TFlt):Integer;
Var
 Ch:Char;
 Sp:TSpec;
 Res,R:Integer;
Begin
 Res:=0;
 Sp:=Specs[F.Spec];
 While KeyPressed and(Res=0) do Begin
  Ch:=ReadKey;
  If Ch=#0 Then Begin
   Ch:=ReadKey;
   { une commande de vol rend les commandes au pilote }
   If(F.ATO<>0)and(Ord(Ch)in[71,72,73,75,77,79,80,81])Then
    EndAutoTakeoff(F,False);
   Case Ord(Ch) of
    72:If F.AP Then F.APAlt:=F.APAlt+30.48
       Else F.Elev:=Clamp(F.Elev-0.06,-1.0,1.0);
    80:If F.AP Then F.APAlt:=MaxR(100.0,F.APAlt-30.48)
       Else F.Elev:=Clamp(F.Elev+0.06,-1.0,1.0);
    75:If F.AP Then Begin
        F.APHdg:=F.APHdg-5.0;
        If F.APHdg<0.0 Then F.APHdg:=F.APHdg+360.0;
       End
       Else F.Ail:=Clamp(F.Ail-0.35,-1.0,1.0);
    77:If F.AP Then Begin
        F.APHdg:=F.APHdg+5.0;
        If F.APHdg>=360.0 Then F.APHdg:=F.APHdg-360.0;
       End
       Else F.Ail:=Clamp(F.Ail+0.35,-1.0,1.0);
    73:F.Thr:=Clamp(F.Thr+0.1,0.0,1.0);
    81:F.Thr:=Clamp(F.Thr-0.1,0.0,1.0);
    71:F.Thr:=1.0;
    79:F.Thr:=0.0;
    59:Begin ShowHelp; Paused:=False; DrawPanelBackground; End;
   End;
  End
   Else
  Begin
  If(F.ATO<>0)and(UpCase(Ch)in['+','=','-','_','Z',',','X','.',' ','B',
     'F','D','G'])Then EndAutoTakeoff(F,False);
  Case UpCase(Ch) of
   #27:Begin
        R:=PauseMenu;
        DrawPanelBackground;
        If R=3 Then StartAutoTakeoff(F) Else
        If R<>0 Then Res:=R;
       End;
   '+','=':If F.AP Then F.APSpd:=F.APSpd+2.5
           Else F.Thr:=Clamp(F.Thr+0.05,0.0,1.0);
   '-','_':If F.AP Then F.APSpd:=MaxR(30.0,F.APSpd-2.5)
           Else F.Thr:=Clamp(F.Thr-0.05,0.0,1.0);
   'Z',',':F.Rud:=Clamp(F.Rud-0.35,-1.0,1.0);
   'X','.':F.Rud:=Clamp(F.Rud+0.35,-1.0,1.0);
   ' ':Begin F.Elev:=0.0; F.Ail:=0.0; F.Rud:=0.0; End;
   'F':If Sp.HasFlaps and(F.Flaps<3)Then Inc(F.Flaps);
   'D':If Sp.HasFlaps and(F.Flaps>0)Then Dec(F.Flaps);
   'G':If Sp.Retract Then Begin
        If F.OnGround and F.GearDn Then Begin
         { on ne rentre pas le train au sol }
        End
         Else F.GearDn:=Not F.GearDn;
       End;
   'B':F.Brakes:=Not F.Brakes;
   'P':Paused:=Not Paused;
   'V':Begin
        ViewMode:=(ViewMode+1)mod 4;
       End;
   'M':If ViewMode=VIEW_MAP Then ViewMode:=VIEW_COCKPIT
       Else ViewMode:=VIEW_MAP;
   '[':MapZoom:=Clamp(MapZoom*0.7,20.0,1000.0);
   ']':MapZoom:=Clamp(MapZoom/0.7,20.0,1000.0);
   #9:DestAp:=(DestAp+1)mod NB_AIRPORT;
   'A':If F.ATO<>0 Then EndAutoTakeoff(F,False) Else ToggleAP(F);
   'S':F.Assist:=Not F.Assist;
   'N':Night:=Not Night;
   'R':Begin SetupFlight(F); DrawPanelBackground; End;
   'H','?':Begin ShowHelp; DrawPanelBackground; End;
  End;
  End;
 End;
 HandleKeys:=Res;
End;

{ ------------------------------------------------------------------ }
{ Manette de jeu : GAMEPAD.DLL (chargee si elle est la)              }
{ ------------------------------------------------------------------ }
{ Comme les jeux du dossier Jeux (VOITURE.PAS, 1942.PAS...), la DLL  }
{ est chargee par DosLoadModule au demarrage ; sans elle, ou sans    }
{ manette branchee, Flight se pilote au clavier comme avant. A       }
{ chaque image (40 ms) GpPoll rend l'etat de la manette 1 (TGpState, }
{ 64 octets) :                                                       }
{   stick gauche   -> manche (ailerons, profondeur ; pousser le      }
{                     manche fait piquer, comme la fleche haut),     }
{                     courbe exponentielle pour la finesse au centre }
{                     et retour au neutre quand on le lache ;        }
{   stick droit X, LB/RB -> palonnier (gouverne de direction) ;      }
{   stick droit Y  -> volets (haut : rentrer, bas : sortir) ;        }
{   gachettes      -> gaz progressifs (droite : plus, gauche :       }
{                     moins ; vitesse du pilote automatique s'il est }
{                     engage) ;                                      }
{   A freins (B), B pilote automatique (A), X train (G), Y vue (V),  }
{   Affichage carte (M), Menu pause (Echap), croix = fleches.        }
{ Les boutons passent par la file des touches (KeyPush) : HandleKeys }
{ les traite exactement comme le clavier. Sur l'ecran d'accueil, la  }
{ croix (ou le stick) choisit les lignes et les options, A active la }
{ ligne, Menu fait decoller. Vibrations : ecrasement, toucher des    }
{ roues, decrochage. Manette debranchee en vol : pause.              }

Const
 GS_CONN = 0; GS_BTN = 1; GS_LX = 2; GS_LY = 3; GS_RX = 4; GS_RY = 5; GS_LT = 6; GS_RT = 7;
 GB_A = $1; GB_B = $2; GB_X = $4; GB_Y = $8; GB_LB = $10; GB_RB = $20; GB_VIEW = $40; GB_MENU = $80;
 GB_UP = $800; GB_DOWN = $1000; GB_LEFT = $2000; GB_RIGHT = $4000;
 GP_DZ = 6000;
 GP_DIR = 20000;    { stick vu comme une fleche (accueil, volets) }

Var
 GpMod, FnOpen, FnClose, FnPoll, FnRumble : LongInt;
 PadOk, PadUse, PadVib, PadIdx, PadConn, PadPrev, RumbleT : LongInt;
 PadStick, PadCrash, PadGround : Boolean;
 PadDirPrev, PadHold : LongInt;   { fleches de la croix ou du stick }
 PadFlapPrev : LongInt;           { stick droit Y : -1, 0, 1 }
 PadNew : LongInt;                { boutons enfonces a cette image }
 GpSt : Array[0..15] Of LongInt;  { TGpState (64 octets) }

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
 If (M = 0) Or (DosQueryProcAddr(M, 0, OsZ(S), LongInt(@A)) <> 0) Then A := 0;
 ProcOf := A;
End;

{ chargement de GAMEPAD.DLL et GpOpen (une seule fois, au demarrage) }
Procedure PadLoad;
Begin
 PadOk := 0; GpMod := 0;
 FnOpen := 0; FnClose := 0; FnPoll := 0; FnRumble := 0;
 If DosLoadModule(LongInt(@FailBuf), 64, OsZ('GAMEPAD'), LongInt(@GpMod)) <> 0 Then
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

{ vibration (moteurs gauche et droit, 0 a 255) pendant T images }
Procedure PadRumble(L, R, T : LongInt);
Begin
 If (PadOk = 0) Or (PadUse = 0) Or (PadVib = 0) Or (PadConn = 0) Or TestMode Then Exit;
 If FnRumble = 0 Then Exit;
 Dummy := DllCall(FnRumble, PadIdx, L, R, 0);
 RumbleT := T;
End;

{ fin de vibration : a chaque image }
Procedure PadTick;
Begin
 If RumbleT > 0 Then
 Begin
  Dec(RumbleT);
  If RumbleT = 0 Then
  Begin
   RumbleT := 1;
   PadQuiet;
  End;
 End;
End;

{ lecture de la manette ; False si elle n'est pas utilisable. Une
  manette debranchee pendant le vol met le vol en pause. }
Function PadPoll : Boolean;
Var R, B : LongInt;
Begin
 PadPoll := False;
 PadNew := 0;
 If (PadOk = 0) Or (PadUse = 0) Then Exit;
 FillChar(GpSt, SizeOf(GpSt), 0);
 R := DllCall(FnPoll, PadIdx, LongInt(@GpSt), 0, 0);
 If (R = 0) And (GpSt[GS_CONN] = 1) Then
 Begin
  If PadConn = 0 Then
  Begin
   PadPrev := GpSt[GS_BTN];
   PadDirPrev := -1;
  End;
  PadConn := 1;
 End
 Else
 Begin
  If PadConn <> 0 Then
  Begin
   PadConn := 0;
   RumbleT := 0;
   PadStick := False;
   If Not Paused Then
   Begin
    Paused := True;
    SetMsg('Manette d'#130'branch'#130'e : pause (P pour reprendre)', Yellow, 5.0);
   End;
  End;
  Exit;
 End;
 B := GpSt[GS_BTN];
 PadNew := B And Not PadPrev;
 PadPrev := B;
 PadPoll := True;
End;

{ axe de -32768..32767 vers -1..1, zone morte au centre }
Function PadAxis(A : LongInt) : Real;
Begin
 If A > GP_DZ Then PadAxis := (A - GP_DZ) / (32767.0 - GP_DZ)
 Else If A < -GP_DZ Then PadAxis := (A + GP_DZ) / (32768.0 - GP_DZ)
 Else PadAxis := 0.0;
End;

{ courbe exponentielle : fine au centre, pleine course au bout }
Function PadExpo(V : Real) : Real;
Begin
 V := Clamp(V, -1.0, 1.0);
 PadExpo := 0.35 * V + 0.65 * V * V * V;
End;

{ fleche de la croix (et du stick gauche si Stick) : code de touche
  (256 + code de balayage) ou 0. Une fleche tenue se repete comme au
  clavier. }
Function PadArrow(Stick : Boolean) : LongInt;
Var D, K : LongInt;
Begin
 D := 0;
 K := GpSt[GS_BTN];
 If (K And GB_UP) <> 0 Then D := 256 + 72
 Else If (K And GB_DOWN) <> 0 Then D := 256 + 80
 Else If (K And GB_LEFT) <> 0 Then D := 256 + 75
 Else If (K And GB_RIGHT) <> 0 Then D := 256 + 77
 Else If Stick Then
 Begin
  { stick gauche : l'axe le plus pousse ; haut > 0 }
  If Abs(GpSt[GS_LY]) >= Abs(GpSt[GS_LX]) Then
  Begin
   If GpSt[GS_LY] > GP_DIR Then D := 256 + 72
   Else If GpSt[GS_LY] < -GP_DIR Then D := 256 + 80;
  End
  Else
  Begin
   If GpSt[GS_LX] > GP_DIR Then D := 256 + 77
   Else If GpSt[GS_LX] < -GP_DIR Then D := 256 + 75;
  End;
 End;
 PadArrow := 0;
 If D = 0 Then
 Begin
  PadDirPrev := 0;
  Exit;
 End;
 If D <> PadDirPrev Then
 Begin
  PadDirPrev := D;
  PadHold := 0;
  PadArrow := D;
 End
 Else
 Begin
  Inc(PadHold);
  If (PadHold >= 8) And (PadHold Mod 2 = 0) Then PadArrow := D;
 End;
End;

{ manette pendant le vol (avant HandleKeys) : les boutons deviennent des
  touches de la file, le manche, le palonnier et les gaz sont regles
  directement }
Procedure PadApply(Var F : TFlt; Dt : Real);
Var Ax, Ay, Rx, Rt, Lt : Real; K, Fp : LongInt; Own : Boolean;
Begin
 If (PadNew And GB_MENU) <> 0 Then KeyPush(27);
 If (PadNew And GB_A) <> 0 Then KeyPush(Ord('B'));
 If (PadNew And GB_B) <> 0 Then KeyPush(Ord('A'));
 If (PadNew And GB_X) <> 0 Then KeyPush(Ord('G'));
 If (PadNew And GB_Y) <> 0 Then KeyPush(Ord('V'));
 If (PadNew And GB_VIEW) <> 0 Then KeyPush(Ord('M'));
 K := PadArrow(False);
 If K <> 0 Then KeyPush(K);
 { volets : stick droit vers le haut ou le bas (une cran par poussee) }
 Fp := 0;
 If GpSt[GS_RY] > GP_DIR Then Fp := 1 Else If GpSt[GS_RY] < -GP_DIR Then Fp := -1;
 If Fp <> PadFlapPrev Then
 Begin
  If Fp = 1 Then KeyPush(Ord('D')) Else If Fp = -1 Then KeyPush(Ord('F'));
  PadFlapPrev := Fp;
 End;
 If Paused Or F.Crashed Then Exit;
 { manche : le pilote automatique et le decollage automatique gardent
   la main tant que le stick reste au centre }
 Ax := PadAxis(GpSt[GS_LX]);
 Ay := PadAxis(GpSt[GS_LY]);
 Own := (Ax <> 0.0) Or (Ay <> 0.0);
 If Own And (F.ATO <> 0) Then EndAutoTakeoff(F, False);
 If Own And (Not F.AP) Then
 Begin
  F.Ail := PadExpo(Ax);
  F.Elev := -PadExpo(Ay);
  PadStick := True;
 End
 Else If PadStick Then
 Begin
  { manche lache : profondeur au neutre (assiette de compensation) }
  PadStick := False;
  If Not F.AP Then F.Elev := 0.0;
 End;
 { palonnier }
 Rx := PadAxis(GpSt[GS_RX]);
 If (GpSt[GS_BTN] And GB_LB) <> 0 Then Rx := -1.0;
 If (GpSt[GS_BTN] And GB_RB) <> 0 Then Rx := 1.0;
 If Rx <> 0.0 Then F.Rud := PadExpo(Rx);
 { gaz : 0..255 par gachette }
 Rt := GpSt[GS_RT] / 255.0;
 Lt := GpSt[GS_LT] / 255.0;
 If (Rt > 0.06) Or (Lt > 0.06) Then
 Begin
  If F.ATO <> 0 Then EndAutoTakeoff(F, False);
  If F.AP Then F.APSpd := MaxR(30.0, F.APSpd + (Rt - Lt) * 15.0 * Dt)
  Else F.Thr := Clamp(F.Thr + (Rt - Lt) * 0.6 * Dt, 0.0, 1.0);
 End;
End;

Procedure PadFly(Var F : TFlt; Dt : Real);
Begin
 If PadPoll Then PadApply(F, Dt);
End;

{ vibrations apres une image du vol }
Procedure PadFeel(Var F : TFlt);
Begin
 If (PadOk = 0) Or (PadConn = 0) Then Exit;
 If F.Crashed Then
 Begin
  If Not PadCrash Then PadRumble(255, 255, 25);
  PadCrash := True;
 End
 Else PadCrash := False;
 If F.OnGround And (Not PadGround) And (Not F.Crashed) Then PadRumble(110, 110, 4);
 PadGround := F.OnGround;
 If (Not Paused) And (CurrentWarning(F) = W_STALL) And (RumbleT = 0) And (FrameNo Mod 8 = 0) Then
  PadRumble(0, 140, 4);
 PadTick;
End;

{ Son : alarme de decrochage }
Procedure UpdateSound(Var F:TFlt);
Var
 W:Integer;
 Want:Boolean;
Begin
 W:=CurrentWarning(F);
 Want:=(W<>0)and Odd(FrameNo div 4)and(Not Paused)and(Not F.Crashed);
 If Want and(Not SoundOn)Then Begin Sound(880); SoundOn:=True; End
 Else If(Not Want)and SoundOn Then Begin NoSound; SoundOn:=False; End;
End;


{ ================================================================== }
{ OS2-Zero : ecran d'accueil, menus d'OS/2, boites et vol a la         }
{ minuterie de PM                                                      }
{ ================================================================== }
{ La version DOS enchaine des boucles bloquantes (MainMenu, FlyLoop,   }
{ PauseMenu, PickAircraft, ShowHelp) qui lisent le clavier avec        }
{ ReadKey. Sous Presentation Manager, le programme ne doit jamais      }
{ garder la main : l'ecran d'accueil (le menu principal de la version  }
{ DOS, dessine de la meme facon) reagit a chaque touche ou clic, et le }
{ vol avance d'une image a chaque WM_TIMER (40 ms) : touches de la     }
{ file, meteo, pilote automatique, physique en sous-pas de 25 ms, vue  }
{ 3D, superpositions, tableau de bord, alarme. Les menus et les        }
{ boites de dialogue de PM figent le vol, comme les menus de la        }
{ version DOS.                                                         }

Const
 { commandes des menus }
 CM_FLY = 101; CM_RESTART = 102; CM_PAUSE = 103; CM_AUTOTO = 104; CM_AP = 105;
 CM_HOME = 106; CM_QUIT = 107;
 CM_PICK = 201; CM_SPEC = 202;
 CM_THRUP = 301; CM_THRDN = 302; CM_THRMAX = 303; CM_THRCUT = 304; CM_GEAR = 305;
 CM_FLAPSDN = 306; CM_FLAPSUP = 307; CM_BRAKES = 308; CM_CENTER = 309;
 CM_AIRPORT = 400; CM_START = 410; CM_DAY = 420; CM_NIGHT = 421; CM_WIND = 430;
 CM_WX = 440; CM_DETAIL = 450; CM_ASSIST = 460; CM_SOUND = 461;
 CM_PAD = 462; CM_PADVIB = 463;
 CM_VIEW = 500; CM_ZOOMIN = 510; CM_ZOOMOUT = 511; CM_DEST = 512;
 CM_KEYS = 601; CM_ABOUT = 602;
 { ecran d'accueil : 10 lignes (8 options, Voler, Quitter) }
 HOME_ROWS = 10;

Var
 Flying : Boolean;
 HomeRow : Integer;
 HomeY0, HomeRh : Integer;
 FlLast : LongInt;                           { KTicks de l'image precedente }
 AcNm : Array[0..MAX_AC - 1] Of String[40];  { noms des avions (liste) }
 AcNmDone : Boolean;
 QuitReq : Boolean;

Procedure MenuInit; Forward;
Procedure StartFlight; Forward;

{ --- repertoire des fiches (C:\FLIGHT) --- }

Function SmpDir : String;
Var S : String;
Begin
 S := ParamStr(0);
 If (Length(S) >= 2) And (S[2] = ':') Then S := Copy(S, 1, 2) Else S := 'C:';
 SmpDir := S + '\FLIGHT';
End;

{ noms de tous les avions de la liste (lus une fois) }
Procedure LoadAcNames;
Var I : Integer;
Begin
 If AcNmDone Then Exit;
 For I := 0 To NAc - 1 Do
 Begin
  AcNm[I] := AcName(I);
  If AcNm[I] = '' Then AcNm[I] := AcFile[I];
 End;
 AcNmDone := True;
End;

{ ------------------------------------------------------------------ }
{ Ecran d'accueil (menu principal de la version DOS)                 }
{ ------------------------------------------------------------------ }

Procedure DrawHome;
Var I, Y : Integer; S : String;
Begin
 UseCanvas(0);
 SetViewPort(0, 0, ScrW - 1, ScrH - 1, True);
 VOX := 0; VOY := 0;
 DrawTitleBackground;
 If ScrH >= 480 Then HomeRh := 26 Else HomeRh := 24;
 CenterBig(10, 'FLIGHT', 6, White);
 CenterBig(64, Tr(M_SUB), 2, Yellow);
 HomeY0 := 92;
 SetFillStyle(SolidFill, Blue);
 Bar(20, HomeY0, SCR_W - 21, HomeY0 + 10 + HOME_ROWS * HomeRh);
 SetColor(LightCyan);
 Rectangle(20, HomeY0, SCR_W - 21, HomeY0 + 10 + HOME_ROWS * HomeRh);
 Rectangle(23, HomeY0 + 3, SCR_W - 24, HomeY0 + 7 + HOME_ROWS * HomeRh);
 For I := 0 To HOME_ROWS - 1 Do
 Begin
  Y := HomeY0 + 8 + I * HomeRh;
  S := OptionText(I);
  If Length(S) * 16 > SCR_W - 70 Then SetTextStyle(DefaultFont, HorizDir, 1)
  Else SetTextStyle(DefaultFont, HorizDir, 2);
  If I = HomeRow Then
  Begin
   SetFillStyle(SolidFill, Yellow);
   Bar(30, Y - 3, SCR_W - 31, Y + HomeRh - 7);
   SetColor(Black);
  End
  Else SetColor(White);
  If Length(S) * 16 > SCR_W - 70 Then OutTextXY((SCR_W - Length(S) * 8) Div 2, Y + 4, S)
  Else OutTextXY((SCR_W - Length(S) * 16) Div 2, Y, S);
 End;
 SetTextStyle(DefaultFont, HorizDir, 1);
 Y := HomeY0 + 14 + HOME_ROWS * HomeRh;
 SetFillStyle(SolidFill, Black);
 Bar(0, Y, SCR_W - 1, ScrH - 1);
 If HomeRow = 0 Then
 Begin
  SetColor(Yellow);
  OutTextXY((SCR_W - Length(Tr(M_ACLIST)) * 8) Div 2, Y + 6, Tr(M_ACLIST));
  SetColor(LightGray);
  S := Specs[SLOT_CUR].Desc;
  If Length(S) > 78 Then S := Copy(S, 1, 77) + '.';
  OutTextXY((SCR_W - Length(S) * 8) Div 2, Y + 22, S);
 End;
 SetColor(LightGray);
 OutTextXY(6, ScrH - 12, Tr(M_NAVHINT));
 OutTextXY(SCR_W - 6 - Length(Tr(M_HELP)) * 8, ScrH - 12, Tr(M_HELP));
End;

Procedure ShowHome;
Begin
 DrawHome;
 Pending := 1;
 ShowFrame;
End;

{ choix d'une ligne de l'ecran d'accueil (Entree ou clic) }
Procedure PickAircraftBox(Fly : Boolean); Forward;

Procedure HomeAct(Row : Integer);
Begin
 Case Row Of
  9 : QuitReq := True;
  8 : StartFlight;
  0 : PickAircraftBox(False);
 Else
  ChangeOption(Row, 1);
 End;
End;

Procedure HomeKey(K : LongInt);
Begin
 Case K Of
  256 + 72 : HomeRow := (HomeRow + HOME_ROWS - 1) Mod HOME_ROWS;
  256 + 80 : HomeRow := (HomeRow + 1) Mod HOME_ROWS;
  256 + 75 : ChangeOption(HomeRow, -1);
  256 + 77 : ChangeOption(HomeRow, 1);
  256 + 73 : If HomeRow = 0 Then
             Begin
              OptPlane := (OptPlane + NAc - 10) Mod NAc;
              LoadAircraft(OptPlane);
             End;
  256 + 81 : If HomeRow = 0 Then
             Begin
              OptPlane := (OptPlane + 10) Mod NAc;
              LoadAircraft(OptPlane);
             End;
  256 + 59, Ord('h'), Ord('H'), Ord('?') : ShowHelp;
  13 : HomeAct(HomeRow);
  32 : ChangeOption(HomeRow, 1);
  27 : QuitReq := True;
 End;
 If QuitReq Then
 Begin
  Dummy := WinPostMsg(OsClient, WM_CLOSE, 0, 0);
  Exit;
 End;
 If Not Flying Then
 Begin
  MenuInit;
  ShowHome;
 End;
End;

{ clic sur une ligne de l'ecran d'accueil : la ligne est choisie puis
  activee comme par Entree (option suivante, liste des avions, voler,
  quitter) }
Procedure HomeClick(X, Y : LongInt);
Var R : LongInt;
Begin
 If (X < 30) Or (X > SCR_W - 31) Then Exit;
 R := (Y - HomeY0 - 5) Div HomeRh;
 If (Y < HomeY0 + 5) Or (R < 0) Or (R >= HOME_ROWS) Then Exit;
 HomeRow := R;
 ShowHome;
 HomeKey(13);
End;

{ manette sur l'ecran d'accueil : croix ou stick gauche = fleches,
  A = Entree, Menu = Voler }
Procedure PadHome;
Var K : LongInt;
Begin
 If Not PadPoll Then Exit;
 K := PadArrow(True);
 If K <> 0 Then HomeKey(K);
 If Flying Or QuitReq Then Exit;
 If (PadNew And GB_A) <> 0 Then HomeKey(13)
 Else If (PadNew And GB_MENU) <> 0 Then StartFlight;
End;

{ ------------------------------------------------------------------ }
{ Vol                                                                }
{ ------------------------------------------------------------------ }

Procedure StartFlight;
Begin
 UseCanvas(0);
 SetupFlight(Fl);
 ClearScreenAll;
 DrawPanelBackground;
 MapZoom := 250.0;
 KeyFlush;
 SoundOn := False;
 PadGround := Fl.OnGround; PadCrash := False; PadStick := False; PadFlapPrev := 0;
 Flying := True;
 FlLast := KTicks;
 Pending := 1;
 SetTitle('Flight - ' + Specs[SLOT_CUR].Name);
 MenuInit;
End;

Procedure EndFlight;
Begin
 Flying := False;
 Paused := False;
 NoSound;
 PadQuiet;
 SoundOn := False;
 KeyFlush;
 SetTitle('Flight');
 MenuInit;
 ShowHome;
End;

{ une image du vol (corps de la boucle FlyLoop de la version DOS) }
Procedure FlyFrame;
Var T : LongInt; Dt, Sub : Real; Res, N, I : Integer;
Begin
 T := KTicks;
 Dt := (T - FlLast) / 1000.0;
 If Dt < 0.0 Then Dt := 0.04;
 FlLast := T;
 Dt := Clamp(Dt, 0.001, 0.1);
 UseCanvas(0);
 PadFly(Fl, Dt);
 Res := HandleKeys(Fl);
 If Not Flying Then Exit;
 If Res <> 0 Then
 Begin
  If Res = 2 Then
  Begin
   Flying := False;
   Dummy := WinPostMsg(OsClient, WM_CLOSE, 0, 0);
  End
  Else EndFlight;
  Exit;
 End;
 If Not Paused Then
 Begin
  UpdateWeather(Fl, Dt);
  If Fl.ATO <> 0 Then UpdateAutoTakeoff(Fl, Dt);
  If Fl.AP Then UpdateAutopilot(Fl, Dt);
  If Fl.ATOEnd > 0.0 Then Fl.ATOEnd := Fl.ATOEnd - Dt;
  N := Trunc(Dt / 0.025) + 1;
  Sub := Dt / N;
  For I := 1 To N Do StepPhysics(Fl, Sub);
  If (Not Fl.AP) And (Fl.ATO = 0) Then
  Begin
   Fl.Ail := Fl.Ail * Exp(-2.5 * Dt);
   Fl.Rud := Fl.Rud * Exp(-2.5 * Dt);
  End;
  MsgTime := MsgTime - Dt;
  If TouchedDown And (Not StopShown) And Fl.OnGround And (Not Fl.Crashed) And
     (Sqrt(Sqr(Fl.V.X) + Sqr(Fl.V.Y)) < 0.3) And (Fl.Thr < 0.05) Then
  Begin
   StopShown := True;
   SetMsg(Tr(T_STOP), LightGreen, 6.0);
  End;
  If Fl.Crashed Then Fl.CrashT := Fl.CrashT + Dt;
 End;
 UseCanvas(0);
 BuildCamera(Cam, Fl);
 If ViewMode = VIEW_MAP Then DrawMap(Fl)
 Else RenderScene(Cam, Fl);
 DrawOverlay(Fl);
 DrawPanel(Fl);
 UpdateSound(Fl);
 PadFeel(Fl);
 Inc(FrameNo);
 ShowFrame;
End;

{ ------------------------------------------------------------------ }
{ Boite Pause (touche Echap pendant le vol)                          }
{ ------------------------------------------------------------------ }

Var
 PsClsDone : Boolean;

Function PsProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Hps : LongInt; Rc : Array[0..3] Of LongInt;
Begin
 PsProc := 0;
 Case Msg Of
  WM_PAINT :
   Begin
    Hps := WinBeginPaint(H, 0, 0);
    Dummy := WinQueryWindowRect(H, LongInt(@Rc));
    Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_PALEGRAY);
    PmText(Hps, Rc[3], 16, 10, 'Le vol est interrompu.', CLR_PMBLACK, CLR_PALEGRAY);
    Dummy := WinEndPaint(Hps);
   End;
  WM_COMMAND :
   Case Lo16(Mp1) Of
    11 : PmDone(10);
    12 : PmDone(13);
    13 : PmDone(11);
    14 : PmDone(12);
    ID_PCANCEL : PmDone(10);
   End;
  WM_CHAR : PsProc := PmDlgKey(H, Msg, Mp1, Mp2);
  WM_CLOSE : PmDone(10);
 Else
  PsProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
 End;
End;

{ 0 reprendre, 1 menu principal, 2 quitter, 3 decollage automatique
  (comme la version DOS) }
Function PauseMenu : Integer;
Var Fr, Cl, B1, R, W, Y : LongInt;
Begin
 PauseMenu := 0;
 If OsClient = 0 Then Exit;
 NoSound;
 If Not PsClsDone Then
 Begin
  PsClsDone := True;
  Dummy := WinRegisterClass(OsHab, OsZ('FLIGHTPS'), LongInt(@PsProc), 0, 0);
 End;
 W := 280;
 DlgEnter;
 Fr := PmOpenBox('FLIGHTPS', 'Flight - Pause', W, 196, Cl);
 R := 2;
 If Fr <> 0 Then
 Begin
  Y := 196 - 36 - 30;
  B1 := WinCreateWindow(Cl, WC_BUTTON, OsZ(Tr(P_RESUME)), WS_VISIBLE Or WS_TABSTOP Or BS_PUSHBUTTON Or BS_DEFAULT,
    30, Y, W - 60, 26, Cl, HWND_TOP, 11, 0, 0);
  Dummy := WinCreateWindow(Cl, WC_BUTTON, OsZ(Tr(P_TAKEOFF)), WS_VISIBLE Or WS_TABSTOP Or BS_PUSHBUTTON,
    30, Y - 34, W - 60, 26, Cl, HWND_TOP, 12, 0, 0);
  Dummy := WinCreateWindow(Cl, WC_BUTTON, OsZ(Tr(P_MENU)), WS_VISIBLE Or WS_TABSTOP Or BS_PUSHBUTTON,
    30, Y - 68, W - 60, 26, Cl, HWND_TOP, 13, 0, 0);
  Dummy := WinCreateWindow(Cl, WC_BUTTON, OsZ(Tr(M_QUIT)), WS_VISIBLE Or WS_TABSTOP Or BS_PUSHBUTTON,
    30, Y - 102, W - 60, 26, Cl, HWND_TOP, 14, 0, 0);
  R := PmModal(Fr, B1);
 End;
 DlgLeave;
 FlLast := KTicks;
 Case R Of
  11 : PauseMenu := 1;
  12 : PauseMenu := 2;
  13 : PauseMenu := 3;
  1 : PauseMenu := 0;       { Entree : bouton par defaut (Reprendre) }
 Else PauseMenu := 0;
 End;
End;

{ ------------------------------------------------------------------ }
{ Boites de texte : touches, fiche technique, a propos               }
{ ------------------------------------------------------------------ }

Procedure ShowHelp;
Var I : Integer;
Begin
 NoSound;
 TdClear;
 TdAdd('#' + Tr(H_TITLE));
 For I := 0 To 8 Do TdAdd(Tr(H_1 + I));
 TdAdd('');
 TdAdd('#Presentation Manager');
 TdAdd('Les commandes sont aussi dans les menus Vol, Avion,');
 TdAdd('Commandes, Options et Affichage. F1 ou H : cette aide.');
 TdAdd('Les menus et les bo'#140'tes de dialogue figent le vol.');
 TdAdd('');
 TdAdd('#Manette de jeu (GAMEPAD.DLL)');
 TdAdd('Stick gauche : manche (pousser = piquer, tirer = cabrer).');
 TdAdd('Stick droit : palonnier (gauche/droite), volets (haut/bas).');
 TdAdd('LB / RB : palonnier.  G'#131'chettes : gaz (droite +, gauche -).');
 TdAdd('A freins, B pilote automatique, X train, Y vue suivante.');
 TdAdd('Affichage : carte.  Menu : pause.  Croix : comme les fl'#138'ches.');
 TdAdd('Accueil : croix ou stick pour choisir, A valide, Menu d'#130'colle.');
 TdShow('Flight - ' + Tr(H_TITLE));
 FlLast := KTicks;
End;

{ fiche technique de l'avion choisi }
Procedure ShowSpec;
Var Sp : TSpec; S : String;
Begin
 Sp := Specs[SLOT_CUR];
 TdClear;
 TdAdd('#' + Sp.Name);
 TdAdd(Tr(CatMsg(Sp.Cat)));
 TdAdd('');
 If Sp.Id <> '' Then TdAdd('Fiche : ' + Sp.Id + '.FLT');
 TdAdd(Tr(D_ENG) + ' : ' + IntStr(Sp.NEng));
 TdAdd(Tr(D_VMAX) + ' : ' + IntStr(Round(Sp.VMaxKmh)) + ' km/h');
 TdAdd(Tr(D_MASS) + ' : ' + IntStr(Round(Sp.MTow)) + ' kg');
 TdAdd(Tr(D_SPAN) + ' : ' + RealStr(Sp.Span, 1) + ' m');
 TdAdd(Tr(D_LEN) + ' : ' + RealStr(Sp.Len, 1) + ' m');
 If Sp.Year > 0 Then TdAdd(Tr(D_YEAR) + ' : ' + IntStr(Sp.Year));
 If Sp.Float Then TdAdd('~ ' + Tr(T_WATER));
 TdAdd('');
 S := Sp.Desc;
 While Length(S) > 60 Do
 Begin
  TdAdd(Copy(S, 1, 60));
  Delete(S, 1, 60);
 End;
 If S <> '' Then TdAdd(S);
 TdShow('Fiche technique');
 FlLast := KTicks;
End;

Procedure ShowAbout;
Begin
 TdClear;
 TdAdd('#' + PROG_TITLE);
 TdAdd(Tr(M_SUB) + ' pour OS2-Zero');
 TdAdd('');
 TdAdd('Vue 3D (cockpit, ext'#130'rieure, tour de contr'#147'le, carte),');
 TdAdd('instruments de bord, relief, villes, a'#130'roports, nuages,');
 TdAdd('vent, m'#130't'#130'o, vol de nuit, ILS, pilote automatique et');
 TdAdd('d'#130'collage automatique. ' + IntStr(NAc) + ' avions (fiches .FLT de');
 TdAdd('C:\FLIGHT, mod'#138'les 3D .VSP de C:\OPENVSP).');
 TdAdd('');
 TdAdd('Portage pour Presentation Manager de FLIGHT.PAS');
 TdAdd('du d'#130'p'#147't AVIONIX.');
 TdAdd('Auteur : Sylvain Maltais');
 TdAdd('https://www.gladir.com/avionix');
 TdShow('A propos de Flight');
 FlLast := KTicks;
End;

{ ------------------------------------------------------------------ }
{ Boite Choix de l'avion (liste, apercu tournant, fiche)             }
{ ------------------------------------------------------------------ }

Const
 PC_W = 616; PC_H = 384;
 PC_LB = 20; PC_FLY = 3;
 PC_PVX = 344; PC_PVY = 384 - 8 - PV_H;     { apercu (coordonnees de PM) }

Var
 PcClsDone : Boolean;
 PcSel, PcOld : Integer;
 PcAng : Real;
 PcHasMdl : Boolean;
 PcCl, PcLb : LongInt;

{ apercu 3D tournant de l'avion charge, dans l'image FbPv }
Procedure DrawPreview2(Ang : Real; HasModel : Boolean);
Var
 C : TCam;
 P, F, R, U : TVec;
 D, E : Real;
 Sp : TSpec;
 S1, S2, S3, S4 : Integer;
Begin
 Sp := Specs[SLOT_CUR];
 S1 := VX1; S2 := VY1; S3 := VX2; S4 := VY2;
 UseCanvas(1);
 VX1 := 0; VY1 := 0; VX2 := PV_W - 1; VY2 := PV_H - 1;
 SetFillStyle(SolidFill, LightCyan);
 Bar(0, 0, PV_W - 1, PV_H * 55 Div 100);
 SetFillStyle(SolidFill, Green);
 Bar(0, PV_H * 55 Div 100 + 1, PV_W - 1, PV_H - 1);
 If HasModel Then
 Begin
  VSet(P, 0.0, 0.0, 0.0); VSet(F, 0.0, 1.0, 0.0);
  VSet(R, 1.0, 0.0, 0.0); VSet(U, 0.0, 0.0, 1.0);
  D := MaxR(Sp.Len, Sp.Span) * 1.45 + 2.0;
  E := 0.32;
  C.Foc := 250.0 * PV_W / 208.0; C.CX := PV_W / 2.0; C.CY := PV_H * 0.47;
  VSet(C.P, D * Cos(E) * Sin(Ang), D * Cos(E) * Cos(Ang), D * Sin(E) - Sp.GearH * 0.4);
  VSet(P, 0.0, 0.0, 0.0);
  LookAt(C, P);
  MdlDraw(C, P, F, R, U, 1.0, 0.0, 0.0, False, False);
 End
 Else DrawLogoPlane(PV_W Div 2, PV_H Div 2, Ang, 1.2, White, LightGray);
 UseCanvas(0);
 VX1 := S1; VY1 := S2; VX2 := S3; VY2 := S4;
End;

Procedure PcBlit(Hps : LongInt);
Var P : Array[0..7] Of LongInt;
Begin
 WrL(LongInt(@Bmi) + 4, PV_W);
 WrL(LongInt(@Bmi) + 8, PV_H);
 P[0] := PC_PVX; P[1] := PC_PVY; P[2] := PC_PVX + PV_W; P[3] := PC_PVY + PV_H;
 P[4] := 0; P[5] := 0; P[6] := PV_W; P[7] := PV_H;
 Dummy := GpiDrawBits(Hps, LongInt(@FbPv), LongInt(@Bmi), 4, LongInt(@P), $CC, 0);
End;

{ fiche (texte) sous l'apercu ; Y compte depuis le haut de la boite }
Procedure PcFiche(Hps : LongInt);
Var Sp : TSpec; Rc : Array[0..3] Of LongInt; Y, X : LongInt; S, T : String;
Begin
 Sp := Specs[SLOT_CUR];
 Rc[0] := 336; Rc[1] := 44; Rc[2] := PC_W - 4; Rc[3] := PC_PVY - 4;
 Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_PALEGRAY);
 X := 336; Y := PC_H - PC_PVY + 6;
 S := Sp.Name;
 If Length(S) > 34 Then S := Copy(S, 1, 34);
 PmText(Hps, PC_H, X, Y, S, CLR_DARKBLUE, CLR_PALEGRAY); Y := Y + 17;
 PmText(Hps, PC_H, X, Y, Tr(CatMsg(Sp.Cat)), CLR_DARKRED, CLR_PALEGRAY); Y := Y + 17;
 PmText(Hps, PC_H, X, Y, Tr(D_VMAX) + ' : ' + IntStr(Round(Sp.VMaxKmh)) + ' km/h', CLR_PMBLACK, CLR_PALEGRAY);
 Y := Y + 16;
 PmText(Hps, PC_H, X, Y, Tr(D_MASS) + ' : ' + IntStr(Round(Sp.MTow)) + ' kg', CLR_PMBLACK, CLR_PALEGRAY);
 Y := Y + 16;
 PmText(Hps, PC_H, X, Y, Tr(D_SPAN) + ' : ' + RealStr(Sp.Span, 1) + ' m  ' + Tr(D_ENG) + ' : ' + IntStr(Sp.NEng),
        CLR_PMBLACK, CLR_PALEGRAY);
 Y := Y + 16;
 S := Tr(D_LEN) + ' : ' + RealStr(Sp.Len, 1) + ' m';
 If Sp.Year > 0 Then S := S + '  ' + Tr(D_YEAR) + ' : ' + IntStr(Sp.Year);
 PmText(Hps, PC_H, X, Y, S, CLR_PMBLACK, CLR_PALEGRAY);
 Y := Y + 18;
 { description en lignes de 34 caracteres au plus }
 S := Sp.Desc + ' ';
 T := '';
 While (Length(S) > 0) And (Y < PC_H - 60) Do
 Begin
  If (Length(T) + Pos(' ', S) > 34) And (T <> '') Then
  Begin
   PmText(Hps, PC_H, X, Y, T, CLR_DARKGRAY, CLR_PALEGRAY);
   Y := Y + 16;
   T := '';
  End
  Else
  Begin
   T := T + Copy(S, 1, Pos(' ', S));
   Delete(S, 1, Pos(' ', S));
  End;
 End;
 If (T <> '') And (Y < PC_H - 60) Then PmText(Hps, PC_H, X, Y, T, CLR_DARKGRAY, CLR_PALEGRAY);
End;

Procedure PcShowPreview;
Var Hps : LongInt;
Begin
 DrawPreview2(PcAng, PcHasMdl);
 Hps := WinGetPS(PcCl);
 If Hps = 0 Then Exit;
 PcBlit(Hps);
 Dummy := WinReleasePS(Hps);
End;

Procedure PcSelect(I : Integer);
Var Hps : LongInt;
Begin
 If (I < 0) Or (I >= NAc) Then Exit;
 PcSel := I;
 LoadAircraft(PcSel);
 PcHasMdl := ModelPrepare(Specs[SLOT_CUR]);
 Hps := WinGetPS(PcCl);
 If Hps <> 0 Then
 Begin
  PcFiche(Hps);
  Dummy := WinReleasePS(Hps);
 End;
 PcShowPreview;
End;

Function PcProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Hps, I : LongInt; Rc : Array[0..3] Of LongInt;
Begin
 PcProc := 0;
 Case Msg Of
  WM_PAINT :
   Begin
    Hps := WinBeginPaint(H, 0, 0);
    Dummy := WinQueryWindowRect(H, LongInt(@Rc));
    Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_PALEGRAY);
    PmText(Hps, PC_H, 10, 6, Tr(M_AIRCRAFT) + ' (' + IntStr(NAc) + ')', CLR_DARKBLUE, CLR_PALEGRAY);
    PcBlit(Hps);
    PcFiche(Hps);
    Dummy := WinEndPaint(Hps);
   End;
  WM_TIMER :
   If Lo16(Mp1) = 2 Then
   Begin
    PcAng := PcAng + 0.07;
    PcShowPreview;
   End;
  WM_CONTROL :
   If Lo16(Mp1) = PC_LB Then
   Begin
    I := WinSendMsg(PcLb, LM_QUERYSELECTION, -1, 0);
    If Hi16(Mp1) = LN_SELECT Then
    Begin
     If (I >= 0) And (I <> PcSel) Then PcSelect(I);
    End
    Else If Hi16(Mp1) = LN_ENTER Then PmDone(1);
   End;
  WM_COMMAND :
   Case Lo16(Mp1) Of
    ID_POK : PmDone(1);
    PC_FLY : PmDone(3);
    ID_PCANCEL : PmDone(2);
   End;
  WM_CHAR : PcProc := PmDlgKey(H, Msg, Mp1, Mp2);
  WM_CLOSE : PmDone(2);
 Else
  PcProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
 End;
End;

Procedure PickAircraftBox(Fly : Boolean);
Var Fr, I, R : LongInt; S : String;
Begin
 If OsClient = 0 Then Exit;
 If Flying Then Exit;
 If Not PcClsDone Then
 Begin
  PcClsDone := True;
  Dummy := WinRegisterClass(OsHab, OsZ('FLIGHTAC'), LongInt(@PcProc), 0, 0);
 End;
 LoadAcNames;
 PcOld := OptPlane; PcSel := OptPlane; PcAng := 0.6;
 LoadAircraft(PcSel);
 PcHasMdl := ModelPrepare(Specs[SLOT_CUR]);
 DrawPreview2(PcAng, PcHasMdl);
 DlgEnter;
 Fr := PmOpenBox('FLIGHTAC', 'Flight - Choix de l''avion', PC_W, PC_H, PcCl);
 R := 2;
 If Fr <> 0 Then
 Begin
  PcLb := WinCreateWindow(PcCl, WC_LISTBOX, 0, WS_VISIBLE Or WS_TABSTOP, 8, 44, 320, PC_H - 44 - 28,
    PcCl, HWND_TOP, PC_LB, 0, 0);
  For I := 0 To NAc - 1 Do
  Begin
   S := AcFile[I];
   If S[1] = '*' Then S := '';
   While Length(S) < 9 Do S := S + ' ';
   S := S + Copy(AcNm[I], 1, 29);
   Dummy := WinSendMsg(PcLb, LM_INSERTITEM, -1, OsZ(S));
  End;
  Dummy := WinSendMsg(PcLb, LM_SELECTITEM, PcSel, 1);
  If PcSel > 5 Then Dummy := WinSendMsg(PcLb, LM_SETTOPINDEX, PcSel - 5, 0);
  Dummy := WinCreateWindow(PcCl, WC_BUTTON, OsZ('Choisir'), WS_VISIBLE Or WS_TABSTOP Or BS_PUSHBUTTON Or BS_DEFAULT,
    PC_W - 3 * 104 - 8, 8, 96, 26, PcCl, HWND_TOP, ID_POK, 0, 0);
  Dummy := WinCreateWindow(PcCl, WC_BUTTON, OsZ('Voler'), WS_VISIBLE Or WS_TABSTOP Or BS_PUSHBUTTON,
    PC_W - 2 * 104 - 8, 8, 96, 26, PcCl, HWND_TOP, PC_FLY, 0, 0);
  Dummy := WinCreateWindow(PcCl, WC_BUTTON, OsZ('Annuler'), WS_VISIBLE Or WS_TABSTOP Or BS_PUSHBUTTON,
    PC_W - 104 - 8, 8, 96, 26, PcCl, HWND_TOP, ID_PCANCEL, 0, 0);
  Dummy := WinStartTimer(OsHab, PcCl, 2, 80);
  R := PmModal(Fr, PcLb);
 End;
 DlgLeave;
 If (R = 1) Or (R = 3) Then OptPlane := PcSel Else OptPlane := PcOld;
 LoadAircraft(OptPlane);
 PcCl := 0;
 HomeRow := 0;
 If (R = 3) Or Fly Then
 Begin
  If R <> 2 Then StartFlight;
 End
 Else
 Begin
  MenuInit;
  ShowHome;
 End;
End;

{ ------------------------------------------------------------------ }
{ Barre de menus d'OS/2                                               }
{ ------------------------------------------------------------------ }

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
 MnW(Style); MnW(Attr); MnW(Id);
 If (Style And MIS_SEPARATOR) = 0 Then
 Begin
  For K := 1 To Length(S) Do MnB(Ord(S[K]));
  MnB(0);
 End;
End;

Procedure BuildMenuBar;
Var H0, H1, H2, I : LongInt;
Begin
 MenuLen := 0;
 H0 := MnOpen;
 MnItem(MIS_TEXT Or MIS_SUBMENU, 0, 901, '~Vol');
 H1 := MnOpen;
 MnItem(MIS_TEXT, 0, CM_FLY, '~D'#130'coller'#9'Entr'#130'e');
 MnItem(MIS_TEXT, 0, CM_RESTART, '~Recommencer le vol'#9'R');
 MnItem(MIS_TEXT, 0, CM_PAUSE, '~Pause'#9'P');
 MnItem(MIS_SEPARATOR, 0, 801, '');
 MnItem(MIS_TEXT, 0, CM_AUTOTO, 'D'#130'collage ~automatique');
 MnItem(MIS_TEXT, 0, CM_AP, 'Pilote au~tomatique'#9'A');
 MnItem(MIS_SEPARATOR, 0, 802, '');
 MnItem(MIS_TEXT, 0, CM_HOME, '~Menu principal');
 MnItem(MIS_SEPARATOR, 0, 803, '');
 MnItem(MIS_TEXT, 0, CM_QUIT, '~Quitter'#9'Alt+F4');
 MnClose(H1, 10);
 MnItem(MIS_TEXT Or MIS_SUBMENU, 0, 902, '~Avion');
 H1 := MnOpen;
 MnItem(MIS_TEXT, 0, CM_PICK, '~Choisir l''avion...');
 MnItem(MIS_TEXT, 0, CM_SPEC, '~Fiche technique...');
 MnClose(H1, 2);
 MnItem(MIS_TEXT Or MIS_SUBMENU, 0, 903, '~Commandes');
 H1 := MnOpen;
 MnItem(MIS_TEXT, 0, CM_THRUP, '~Gaz +'#9'+');
 MnItem(MIS_TEXT, 0, CM_THRDN, 'G~az -'#9'-');
 MnItem(MIS_TEXT, 0, CM_THRMAX, '~Plein gaz'#9'Origine');
 MnItem(MIS_TEXT, 0, CM_THRCUT, '~Ralenti'#9'Fin');
 MnItem(MIS_SEPARATOR, 0, 804, '');
 MnItem(MIS_TEXT, 0, CM_GEAR, '~Train d'''#130'atterrissage'#9'G');
 MnItem(MIS_TEXT, 0, CM_FLAPSDN, '~Sortir les volets'#9'F');
 MnItem(MIS_TEXT, 0, CM_FLAPSUP, 'R~entrer les volets'#9'D');
 MnItem(MIS_TEXT, 0, CM_BRAKES, '~Freins'#9'B');
 MnItem(MIS_SEPARATOR, 0, 805, '');
 MnItem(MIS_TEXT, 0, CM_CENTER, '~Centrer les commandes'#9'Espace');
 MnClose(H1, 11);
 MnItem(MIS_TEXT Or MIS_SUBMENU, 0, 904, '~Options');
 H1 := MnOpen;
 MnItem(MIS_TEXT Or MIS_SUBMENU, 0, 911, '~A'#130'roport');
 H2 := MnOpen;
 For I := 0 To NB_AIRPORT - 1 Do
  MnItem(MIS_TEXT, 0, CM_AIRPORT + I, Aps[I].Name + ' (' + Aps[I].Code + ')');
 MnClose(H2, NB_AIRPORT);
 MnItem(MIS_TEXT Or MIS_SUBMENU, 0, 912, '~D'#130'part');
 H2 := MnOpen;
 MnItem(MIS_TEXT, 0, CM_START, Tr(M_ST_RUNWAY));
 MnItem(MIS_TEXT, 0, CM_START + 1, Tr(M_ST_FINAL));
 MnItem(MIS_TEXT, 0, CM_START + 2, Tr(M_ST_CRUISE));
 MnClose(H2, 3);
 MnItem(MIS_TEXT Or MIS_SUBMENU, 0, 913, '~Heure');
 H2 := MnOpen;
 MnItem(MIS_TEXT, 0, CM_DAY, '~' + Tr(M_DAY) + #9'N');
 MnItem(MIS_TEXT, 0, CM_NIGHT, '~' + Tr(M_NIGHT) + #9'N');
 MnClose(H2, 2);
 MnItem(MIS_TEXT Or MIS_SUBMENU, 0, 914, '~Vent');
 H2 := MnOpen;
 MnItem(MIS_TEXT, 0, CM_WIND, '~' + Tr(M_CALM));
 MnItem(MIS_TEXT, 0, CM_WIND + 1, '~' + Tr(M_LIGHT));
 MnItem(MIS_TEXT, 0, CM_WIND + 2, '~' + Tr(M_STRONG));
 MnClose(H2, 3);
 MnItem(MIS_TEXT Or MIS_SUBMENU, 0, 915, '~M'#130't'#130'o');
 H2 := MnOpen;
 For I := 0 To 5 Do MnItem(MIS_TEXT, 0, CM_WX + I, '~' + Tr(M_WX_SUN + I));
 MnClose(H2, 6);
 MnItem(MIS_TEXT Or MIS_SUBMENU, 0, 916, 'Niveau de d'#130'~tail');
 H2 := MnOpen;
 MnItem(MIS_TEXT, 0, CM_DETAIL + 1, '~' + Tr(M_LOW));
 MnItem(MIS_TEXT, 0, CM_DETAIL + 2, '~' + Tr(M_MED));
 MnItem(MIS_TEXT, 0, CM_DETAIL + 3, '~' + Tr(M_HIGH));
 MnClose(H2, 3);
 MnItem(MIS_SEPARATOR, 0, 806, '');
 MnItem(MIS_TEXT, 0, CM_ASSIST, '~Stabilisateur (assistance)'#9'S');
 MnItem(MIS_TEXT, 0, CM_SOUND, 'Alarme ~sonore');
 MnItem(MIS_TEXT, 0, CM_PAD, 'Ma~nette de jeu');
 MnItem(MIS_TEXT, 0, CM_PADVIB, '~Vibrations de la manette');
 MnClose(H1, 11);
 MnItem(MIS_TEXT Or MIS_SUBMENU, 0, 905, 'A~ffichage');
 H1 := MnOpen;
 MnItem(MIS_TEXT, 0, CM_VIEW, '~Cockpit');
 MnItem(MIS_TEXT, 0, CM_VIEW + 1, 'Vue ~ext'#130'rieure');
 MnItem(MIS_TEXT, 0, CM_VIEW + 2, '~Tour de contr'#147'le');
 MnItem(MIS_TEXT, 0, CM_VIEW + 3, 'C~arte'#9'M');
 MnItem(MIS_SEPARATOR, 0, 807, '');
 MnItem(MIS_TEXT, 0, CM_ZOOMIN, '~Zoom avant (carte)'#9'[');
 MnItem(MIS_TEXT, 0, CM_ZOOMOUT, 'Zoom a~rri'#138're (carte)'#9']');
 MnItem(MIS_SEPARATOR, 0, 808, '');
 MnItem(MIS_TEXT, 0, CM_DEST, 'A'#130'roport de ~destination suivant'#9'Tab');
 MnClose(H1, 8);
 MnItem(MIS_TEXT Or MIS_SUBMENU, 0, 906, 'A~ide');
 H1 := MnOpen;
 MnItem(MIS_TEXT, 0, CM_KEYS, '~Touches...'#9'F1');
 MnItem(MIS_TEXT, 0, CM_ABOUT, '~A propos de Flight...');
 MnClose(H1, 2);
 MnClose(H0, 7);
 OsMenu := WinCreateMenu(OsFrame, LongInt(@MenuT));
End;

Procedure MnAttr(Id, Attr : LongInt; On : Boolean);
Var V : LongInt;
Begin
 If OsMenu = 0 Then Exit;
 If On Then V := Attr Else V := 0;
 Dummy := WinSendMsg(OsMenu, MM_SETITEMATTR, Id Or $10000, Attr Or (V Shl 16));
End;

Procedure MenuInit;
Var I : Integer; NightNow, AssistNow : Boolean;
Begin
 If OsMenu = 0 Then Exit;
 MnAttr(CM_FLY, MIA_DISABLED, Flying);
 MnAttr(CM_RESTART, MIA_DISABLED, Not Flying);
 MnAttr(CM_PAUSE, MIA_DISABLED, Not Flying);
 MnAttr(CM_PAUSE, MIA_CHECKED, Flying And Paused);
 MnAttr(CM_AUTOTO, MIA_DISABLED, Not Flying);
 MnAttr(CM_AP, MIA_DISABLED, Not Flying);
 MnAttr(CM_AP, MIA_CHECKED, Flying And Fl.AP);
 MnAttr(CM_HOME, MIA_DISABLED, Not Flying);
 MnAttr(CM_PICK, MIA_DISABLED, Flying);
 For I := CM_THRUP To CM_CENTER Do MnAttr(I, MIA_DISABLED, Not Flying);
 If Flying Then
 Begin
  MnAttr(CM_GEAR, MIA_CHECKED, Fl.GearDn);
  MnAttr(CM_BRAKES, MIA_CHECKED, Fl.Brakes);
 End
 Else
 Begin
  MnAttr(CM_GEAR, MIA_CHECKED, False);
  MnAttr(CM_BRAKES, MIA_CHECKED, False);
 End;
 For I := 0 To NB_AIRPORT - 1 Do
 Begin
  MnAttr(CM_AIRPORT + I, MIA_CHECKED, OptAirport = I);
  MnAttr(CM_AIRPORT + I, MIA_DISABLED, Flying);
 End;
 For I := 0 To 2 Do
 Begin
  MnAttr(CM_START + I, MIA_CHECKED, OptStart = I);
  MnAttr(CM_START + I, MIA_DISABLED, Flying);
  MnAttr(CM_WIND + I, MIA_CHECKED, OptWind = I);
  MnAttr(CM_WIND + I, MIA_DISABLED, Flying);
  MnAttr(CM_DETAIL + 1 + I, MIA_CHECKED, OptDetail = I + 1);
  MnAttr(CM_DETAIL + 1 + I, MIA_DISABLED, Flying);
 End;
 For I := 0 To 5 Do
 Begin
  MnAttr(CM_WX + I, MIA_CHECKED, OptWeather = I);
  MnAttr(CM_WX + I, MIA_DISABLED, Flying);
 End;
 If Flying Then NightNow := Night Else NightNow := OptNight = 1;
 MnAttr(CM_DAY, MIA_CHECKED, Not NightNow);
 MnAttr(CM_NIGHT, MIA_CHECKED, NightNow);
 If Flying Then AssistNow := Fl.Assist Else AssistNow := OptAssist = 1;
 MnAttr(CM_ASSIST, MIA_CHECKED, AssistNow);
 MnAttr(CM_SOUND, MIA_CHECKED, SoundEnabled);
 MnAttr(CM_PAD, MIA_DISABLED, PadOk = 0);
 MnAttr(CM_PAD, MIA_CHECKED, (PadOk <> 0) And (PadUse <> 0));
 MnAttr(CM_PADVIB, MIA_DISABLED, (PadOk = 0) Or (PadUse = 0));
 MnAttr(CM_PADVIB, MIA_CHECKED, (PadOk <> 0) And (PadUse <> 0) And (PadVib <> 0));
 For I := 0 To 3 Do
 Begin
  MnAttr(CM_VIEW + I, MIA_CHECKED, ViewMode = I);
  MnAttr(CM_VIEW + I, MIA_DISABLED, Not Flying);
 End;
 MnAttr(CM_ZOOMIN, MIA_DISABLED, (Not Flying) Or (ViewMode <> VIEW_MAP));
 MnAttr(CM_ZOOMOUT, MIA_DISABLED, (Not Flying) Or (ViewMode <> VIEW_MAP));
 MnAttr(CM_DEST, MIA_DISABLED, Not Flying);
End;

{ commandes des menus : pendant le vol, la plupart passent par la file
  des touches, comme si la touche de la version DOS avait ete frappee }
Procedure Command(Id : LongInt);
Begin
 Case Id Of
  CM_FLY : If Not Flying Then StartFlight;
  CM_RESTART : KeyPush(Ord('R'));
  CM_PAUSE : KeyPush(Ord('P'));
  CM_AUTOTO :
   If Flying Then
   Begin
    StartAutoTakeoff(Fl);
    FlLast := KTicks;
   End;
  CM_AP : KeyPush(Ord('A'));
  CM_HOME : If Flying Then EndFlight;
  CM_QUIT : Dummy := WinPostMsg(OsClient, WM_CLOSE, 0, 0);
  CM_PICK : PickAircraftBox(False);
  CM_SPEC : ShowSpec;
  CM_THRUP : KeyPush(Ord('+'));
  CM_THRDN : KeyPush(Ord('-'));
  CM_THRMAX : KeyPush(256 + 71);
  CM_THRCUT : KeyPush(256 + 79);
  CM_GEAR : KeyPush(Ord('G'));
  CM_FLAPSDN : KeyPush(Ord('F'));
  CM_FLAPSUP : KeyPush(Ord('D'));
  CM_BRAKES : KeyPush(Ord('B'));
  CM_CENTER : KeyPush(32);
  CM_AIRPORT..CM_AIRPORT + 3 : OptAirport := Id - CM_AIRPORT;
  CM_START..CM_START + 2 : OptStart := Id - CM_START;
  CM_DAY, CM_NIGHT :
   If Flying Then
   Begin
    If Night <> (Id = CM_NIGHT) Then KeyPush(Ord('N'));
   End
   Else If Id = CM_NIGHT Then OptNight := 1 Else OptNight := 0;
  CM_WIND..CM_WIND + 2 : OptWind := Id - CM_WIND;
  CM_WX..CM_WX + 5 : OptWeather := Id - CM_WX;
  CM_DETAIL + 1..CM_DETAIL + 3 : OptDetail := Id - CM_DETAIL;
  CM_ASSIST :
   If Flying Then KeyPush(Ord('S')) Else OptAssist := 1 - OptAssist;
  CM_SOUND : SoundEnabled := Not SoundEnabled;
  CM_PAD :
   Begin
    PadQuiet;
    PadUse := 1 - PadUse;
    PadConn := 0; PadStick := False;
   End;
  CM_PADVIB :
   Begin
    PadQuiet;
    PadVib := 1 - PadVib;
   End;
  CM_VIEW..CM_VIEW + 3 : If Flying Then ViewMode := Id - CM_VIEW;
  CM_ZOOMIN : KeyPush(Ord('['));
  CM_ZOOMOUT : KeyPush(Ord(']'));
  CM_DEST : KeyPush(9);
  CM_KEYS : ShowHelp;
  CM_ABOUT : ShowAbout;
 End;
 MenuInit;
 If Not Flying Then ShowHome;
End;

{ ------------------------------------------------------------------ }
{ Fenetre principale                                                 }
{ ------------------------------------------------------------------ }

Function ClientProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Hps, K : LongInt;
Begin
 ClientProc := 0;
 Case Msg Of
  WM_PAINT :
   Begin
    Hps := WinBeginPaint(H, 0, 0);
    BlitRows(Hps, 0, 0, FB_W - 1, ScrH - 1);
    Dummy := WinEndPaint(Hps);
   End;
  WM_TIMER :
   If Lo16(Mp1) = 1 Then
   Begin
    If Flying And (InDlg = 0) Then
    Begin
     If (MenuUp <> 0) Or (WinQueryActiveWindow(HWND_DESKTOP) <> OsFrame) Then
     Begin
      { menu ouvert ou fenetre inactive : le vol est fige }
      If MenuUp <> 0 Then Dummy := CanShow;
      FlLast := KTicks;
     End
     Else
     Begin
      FlyFrame;
      If Flying And (FrameNo Mod 8 = 0) Then MenuInit;
     End;
    End
    Else If (Not Flying) And (InDlg = 0) Then
    Begin
     If (MenuUp = 0) And (WinQueryActiveWindow(HWND_DESKTOP) = OsFrame) Then PadHome;
     If (Not Flying) And (Pending <> 0) Then ShowFrame;
    End;
   End;
  WM_CHAR :
   Begin
    K := KeyCode(Mp1, Mp2);
    If K < 0 Then ClientProc := WinDefWindowProc(H, Msg, Mp1, Mp2)
    Else
    Begin
     If Flying Then KeyPush(K) Else HomeKey(K);
     ClientProc := 1;
    End;
   End;
  WM_COMMAND : Command(Lo16(Mp1));
  WM_INITMENU :
   Begin
    MenuUp := 1; MenuStale := 0;
    MenuInit;
   End;
  WM_MENUEND :
   Begin
    MenuUp := 0;
    Pending := 1;
    FlLast := KTicks;
   End;
  WM_BUTTON1DOWN :
   Begin
    Dummy := WinSetFocus(HWND_DESKTOP, H);
    If Not Flying Then HomeClick(S16(Lo16(Mp1)), ScrH - 1 - S16(Hi16(Mp1)));
    ClientProc := 1;
   End;
  WM_CLOSE : Dummy := WinPostMsg(H, WM_QUIT, 0, 0);
 Else
  ClientProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
 End;
End;

{ ------------------------------------------------------------------ }
{ Essais (/TEST) : resultat sur COM1                                 }
{ ------------------------------------------------------------------ }

Var
 TOk, TTot : Integer;

Procedure TCheck(Ok : Boolean; S : String);
Begin
 Inc(TTot);
 If Ok Then
 Begin
  Inc(TOk);
  Log('FLIGHT : OK     ' + S);
 End
 Else Log('FLIGHT : ECHEC  ' + S);
End;

{ points de la vue 3D differents de la couleur C }
Function ViewPixels(C : Integer) : LongInt;
Var X, Y, N : LongInt;
Begin
 N := 0;
 For Y := 0 To ViewH - 1 Do
  For X := 0 To ScrW - 1 Do
   If Fb[(ScrH - 1 - Y) * FB_W + X] <> C Then Inc(N);
 ViewPixels := N;
End;

Procedure RunTests;
Var
 I, K, N, P1, P2, Res0 : LongInt;
 T0, T1 : LongInt;
 Spd0, Alt0 : Real;
 Ok : Boolean;
Begin
 Log('FLIGHT : essais (' + IntStr(NAc) + ' avions, fiches ' + AcDir + ', modeles ' + VspDir + ')');
 TCheck(NAc >= 200, 'liste des avions (' + IntStr(NAc) + ' fiches .FLT)');
 { toutes les fiches se lisent }
 N := 0;
 For I := 0 To NAc - 1 Do
  If LoadSpecFile(AcFile[I], Specs[SLOT_CUR]) Then Inc(N);
 TCheck(N = NAc, 'lecture de toutes les fiches (' + IntStr(N) + '/' + IntStr(NAc) + ')');
 LoadAircraft(OptPlane);
 TCheck(Specs[SLOT_CUR].Id = 'C172', 'avion par defaut : ' + Specs[SLOT_CUR].Name);
 Ok := ModelPrepare(Specs[SLOT_CUR]);
 TCheck(Ok, 'modele 3D C172.VSP (' + IntStr(MNV) + ' sommets, ' + IntStr(MNQ) + ' facettes)');
 { modeles 3D de tous les avions }
 N := 0; P1 := 0;
 For I := 0 To NAc - 1 Do
 Begin
  LoadAircraft(I);
  If ModelPrepare(Specs[SLOT_CUR]) Then Inc(N) Else Begin
   Inc(P1);
   If P1 <= 5 Then Log('FLIGHT : sans modele : ' + AcFile[I]);
  End;
 End;
 TCheck(N >= NAc - 2, 'modeles 3D de tous les avions (' + IntStr(N) + '/' + IntStr(NAc) + ')');
 LoadAircraft(OptPlane);
 { decollage : plein gaz sur la piste }
 OptStart := 0;
 SetupFlight(Fl);
 TCheck(Fl.OnGround And (Not Fl.Crashed), 'avion pose sur la piste');
 Fl.Thr := 1.0; Fl.Brakes := False;
 Alt0 := Fl.P.Z;
 For I := 1 To 30 * 40 Do StepPhysics(Fl, 0.025);
 Spd0 := Sqrt(Sqr(Fl.V.X) + Sqr(Fl.V.Y));
 Log('FLIGHT : apres 30 s plein gaz : ' + RealStr(Spd0 * KT, 0) + ' kt, altitude ' + RealStr(Fl.P.Z - Alt0, 0) +
     ' m, ecrase ' + IntStr(Ord(Fl.Crashed)));
 TCheck(Spd0 > 20.0, 'acceleration au roulage');
 { decollage automatique }
 SetupFlight(Fl);
 StartAutoTakeoff(Fl);
 TCheck(Fl.ATO <> 0, 'decollage automatique engage');
 For I := 1 To 90 * 25 Do
 Begin
  UpdateWeather(Fl, 0.04);
  If Fl.ATO <> 0 Then UpdateAutoTakeoff(Fl, 0.04);
  If Fl.AP Then UpdateAutopilot(Fl, 0.04);
  StepPhysics(Fl, 0.02); StepPhysics(Fl, 0.02);
 End;
 Log('FLIGHT : decollage auto : altitude ' + RealStr(Fl.P.Z - Alt0, 0) + ' m, ' +
     RealStr(Sqrt(Sqr(Fl.V.X) + Sqr(Fl.V.Y)) * KT, 0) + ' kt, phase ' + IntStr(Fl.ATO) + ', ecrase ' + IntStr(Ord(Fl.Crashed)));
 TCheck((Fl.P.Z - Alt0 > 100.0) And (Not Fl.Crashed), 'montee apres le decollage automatique');
 { dessin : vue cockpit, exterieure, tour, carte }
 UseCanvas(0);
 ClearScreenAll;
 DrawPanelBackground;
 MapZoom := 250.0;
 For K := 0 To 3 Do
 Begin
  ViewMode := K;
  T0 := KTicks;
  For I := 1 To 5 Do
  Begin
   BuildCamera(Cam, Fl);
   If ViewMode = VIEW_MAP Then DrawMap(Fl) Else RenderScene(Cam, Fl);
   DrawOverlay(Fl);
   DrawPanel(Fl);
  End;
  T1 := KTicks;
  P1 := ViewPixels(Fb[(ScrH - 1) * FB_W]);
  Log('FLIGHT : vue ' + IntStr(K) + ' : ' + IntStr((T1 - T0) Div 5) + ' ms par image, ' + IntStr(P1) + ' points');
  { vue de la tour : l'avion en montee n'est qu'un petit point dans le ciel }
  If K = VIEW_TOWER Then TCheck(P1 > 100, 'dessin de la vue ' + IntStr(K))
  Else TCheck(P1 > 2000, 'dessin de la vue ' + IntStr(K));
 End;
 ViewMode := VIEW_COCKPIT;
 { tableau de bord : points non noirs sous la vue }
 N := 0;
 For P2 := ViewH + 2 To ScrH - 1 Do
  For I := 0 To ScrW - 1 Do If Fb[(ScrH - 1 - P2) * FB_W + I] <> 0 Then Inc(N);
 TCheck(N > 5000, 'tableau de bord (' + IntStr(N) + ' points)');
 { ecran d'accueil }
 HomeRow := 8;
 DrawHome;
 TCheck(ViewPixels(0) > 50000, 'ecran d''accueil');
 { manette : etat fabrique (GAMEPAD.DLL n'est pas appelee) }
 OptNight := 0; OptWeather := 0; OptStart := 2;
 SetupFlight(Fl);
 KeyFlush; Paused := False;
 FillChar(GpSt, SizeOf(GpSt), 0);
 GpSt[GS_CONN] := 1; GpSt[GS_LX] := 32767; GpSt[GS_LY] := 32767;
 GpSt[GS_BTN] := GB_A Or GB_X; PadNew := GB_A Or GB_X;
 PadDirPrev := 0; PadFlapPrev := 0; PadStick := False;
 Ok := Fl.GearDn; Spd0 := Fl.Thr;
 Fl.Brakes := False;
 PadApply(Fl, 0.04);
 TCheck((Fl.Ail > 0.95) And (Fl.Elev < -0.95), 'manette : stick gauche -> manche (ailerons ' + RealStr(Fl.Ail, 2) +
        ', profondeur ' + RealStr(Fl.Elev, 2) + ')');
 Res0 := HandleKeys(Fl);
 TCheck(Fl.Brakes And (Fl.GearDn <> Ok) Or (Fl.Brakes And Not Specs[Fl.Spec].Retract),
        'manette : A -> freins, X -> train');
 GpSt[GS_LX] := 0; GpSt[GS_LY] := 0; PadNew := 0; GpSt[GS_BTN] := 0;
 PadApply(Fl, 0.04);
 TCheck(Abs(Fl.Elev) < 0.001, 'manette : manche lache -> profondeur au neutre');
 GpSt[GS_RT] := 255;
 For I := 1 To 25 Do PadApply(Fl, 0.04);
 TCheck(Fl.Thr >= MinR(1.0, Spd0 + 0.5) - 0.01, 'manette : gachette droite -> gaz (' + RealStr(Spd0, 2) + ' -> ' +
        RealStr(Fl.Thr, 2) + ')');
 GpSt[GS_RT] := 0; GpSt[GS_RY] := -32000; GpSt[GS_BTN] := GB_RB;
 I := Fl.Flaps;
 PadApply(Fl, 0.04);
 Res0 := HandleKeys(Fl);
 TCheck((Fl.Rud > 0.95) And ((Fl.Flaps = I + 1) Or (Not Specs[Fl.Spec].HasFlaps) Or (I = 3)),
        'manette : RB -> palonnier, stick droit bas -> volets');
 KeyFlush;
 { nuit, orage }
 OptNight := 1; OptWeather := WX_STORM;
 SetupFlight(Fl);
 BuildCamera(Cam, Fl);
 RenderScene(Cam, Fl);
 TCheck(Night, 'vol de nuit avec orage');
 Log('FLIGHT : ' + IntStr(TOk) + '/' + IntStr(TTot) + ' essais reussis');
End;

{ ------------------------------------------------------------------ }
{ Point d'entree                                                     }
{ ------------------------------------------------------------------ }

Var
 Rc : Integer;
 Fl0, Fw, Fh, Sw, Sh, X, Y, Over : LongInt;
 FrRc : Array[0..3] Of LongInt;
 Arg : String;

BEGIN
 DetectLanguage;
 TestMode := False; SoundEnabled := True;
 For Rc := 1 To ParamCount Do
 Begin
  Arg := UpStr(ParamStr(Rc));
  If (Arg = '/?') Or (Arg = '-?') Or (Arg = '-H') Or (Arg = '--HELP') Or (Arg = '/H') Or (Arg = '/HELP') Then
  Begin
   WriteLn('FLIGHT - Simulateur de vol (portage de FLIGHT.PAS du d'#130'p'#147't AVIONIX).');
   WriteLn;
   WriteLn('Syntaxe : FLIGHT [/NOSOUND]');
   WriteLn('          FLIGHT /TEST');
   WriteLn;
   WriteLn('  /NOSOUND  Sans l''alarme sonore de d'#130'crochage.');
   WriteLn('  /TEST     Essais automatiques, r'#130'sultat sur COM1.');
   WriteLn('  /?        Affiche cette aide.');
   WriteLn;
   WriteLn(' LANGUAGE=EN, GR, SP, IT, ALB, PT, SE, DK ou JP  Variable d''environnement');
   WriteLn('   pour choisir la langue des textes du simulateur (fran'#135'ais par d'#130'faut).');
   Halt;
  End;
  If Arg = '/TEST' Then TestMode := True;
  If Arg = '/NOSOUND' Then SoundEnabled := False;
 End;

 OsHab := 0; OsHmq := 0; OsFrame := 0; OsClient := 0; OsMenu := 0;
 InDlg := 0; MenuUp := 0; MenuStale := 0; Pending := 1; TimerOn := 0;
 PmLevel := 0; PmTopFr := 0; CurTitle := '';
 TdClsDone := False; PsClsDone := False; PcClsDone := False; AcNmDone := False;
 Flying := False; QuitReq := False; HomeRow := 8;
 GpMod := 0; PadOk := 0; PadUse := 0; PadVib := 1; PadIdx := 0; PadConn := 0; PadPrev := 0; RumbleT := 0;
 PadStick := False; PadCrash := False; PadGround := True; PadDirPrev := 0; PadHold := 0; PadFlapPrev := 0;
 KeyFlush;
 TrueMode := False;
 For Rc := 0 To 15 Do
  UiRGB[Rc] := (LongInt(UiPal[Rc, 0]) Shl 16) Or (LongInt(UiPal[Rc, 1]) Shl 8) Or UiPal[Rc, 2];
 GLinePat := $FFFF; GThick := 1; GTextSz := 1; GFillStyle := SolidFill;
 InitSpecs;
 InitWorld;
 ScanAircraft;
 OptPlane := 0;
 For Rc := 0 To NAc - 1 Do
  If AcFile[Rc] = 'C172' Then OptPlane := Rc;
 LoadAircraft(OptPlane);
 OptAirport := 0;
 OptStart := 0;
 OptNight := 0;
 OptWind := 0;
 OptDetail := 2;
 OptAssist := 1;
 OptWeather := 0;
 InitWeather(0.0, 0.0);
 MsgTime := 0.0;
 SoundOn := False;

 { taille de l'image : 640 x 480 si l'ecran le permet, sinon la vue 3D
   raccourcit (la version DOS fait de meme avec -maxscreen) }
 ScrW := 640;
 ScrH := 432;
 If TestMode Then
 Begin
  ViewW := ScrW; ViewH := ScrH - 144; SplitY := ViewH;
  UseCanvas(0); DirtyReset; InitBmi(FB_W, ScrH);
  RunTests;
  Halt(0);
 End;

 MdmInit;
 PadLoad;
 If PadOk <> 0 Then PadUse := 1;
 OsHab := WinInitialize(0);
 OsHmq := WinCreateMsgQueue(OsHab, 64);
 Dummy := WinRegisterClass(OsHab, OsZ('FLIGHT'), LongInt(@ClientProc), 0, 0);
 Fl0 := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_MINBUTTON Or FCF_TASKLIST Or FCF_DLGBORDER;
 OsFrame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl0), OsZ('FLIGHT'),
   OsZ2('Flight'), 0, 0, 0, LongInt(@OsClient));
 CurTitle := 'Flight';
 BuildMenuBar;
 FrRc[0] := 0; FrRc[1] := 0; FrRc[2] := 640; FrRc[3] := 480;
 Dummy := WinCalcFrameRect(OsFrame, LongInt(@FrRc), 0);
 Over := (FrRc[3] - FrRc[1]) - 480;
 Sw := WinQuerySysValue(HWND_DESKTOP, 20); Sh := WinQuerySysValue(HWND_DESKTOP, 21);
 ScrH := Sh - Over;
 If ScrH > FB_HMAX Then ScrH := FB_HMAX;
 If ScrH < 400 Then ScrH := 400;
 ViewW := ScrW; ViewH := ScrH - 144; SplitY := ViewH;
 UseCanvas(0); DirtyReset; InitBmi(FB_W, ScrH);
 FrRc[0] := 0; FrRc[1] := 0; FrRc[2] := ScrW; FrRc[3] := ScrH;
 Dummy := WinCalcFrameRect(OsFrame, LongInt(@FrRc), 0);
 Fw := FrRc[2] - FrRc[0]; Fh := FrRc[3] - FrRc[1];
 X := (Sw - Fw) Div 2; Y := (Sh - Fh) Div 2;
 If X < 0 Then X := 0;
 If Y < 0 Then Y := Sh - Fh;
 DrawHome;
 MenuInit;
 Dummy := WinSetWindowPos(OsFrame, HWND_TOP, X, Y, Fw, Fh,
   SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE);
 Dummy := WinSetFocus(HWND_DESKTOP, OsClient);
 Dummy := WinStartTimer(OsHab, OsClient, 1, TIMER_MS);
 TimerOn := 1;
 While WinGetMsg(OsHab, LongInt(@Qmsg), 0, 0, 0) <> 0 Do
  Dummy := WinDispatchMsg(OsHab, LongInt(@Qmsg));
 If TimerOn <> 0 Then Dummy := WinStopTimer(OsHab, OsClient, 1);
 NoSound;
 If PadOk <> 0 Then
 Begin
  PadQuiet;
  Dummy := DllCall(FnClose, 0, 0, 0, 0);
 End;
 Dummy := WinDestroyWindow(OsFrame);
END.
