{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: PISCINE - Piscine : vue aerienne d'une piscine (creusee,
                hors-terre ou semi-creusee ; ronde, ovale, rectangulaire,
                en L, en U ou en haricot), liste de ses proprietes,
                arbre des entretiens (chlore, pH, alcalinite, durete,
                stabilisant, sel, choc, filtre, aspirateur, ouverture et
                fermeture de la saison) avec les valeurs cibles et les
                echeances, et consommation electrique theorique de la
                pompe de filtration et de la thermopompe, pour le
                Presentation Manager d'OS2-Zero (dossier Loisirs).
}

{ Compilation : OS2PC PISCINE.PAS   (produit PISCINE.EXE)

  L'objet "Piscine" du dossier Loisirs (demande 235). La fenetre a
  l'apparence d'OS/2 Warp 3 : barre de menus (Fichier, Edition,
  Affichage, Entretien, Aide, avec leurs mnemoniques), trois panneaux
  et une barre d'etat :

    a gauche   l'ARBRE DES ENTRETIENS, en quatre branches (Analyses,
               Traitements, Nettoyage, Saison) que l'on deplie avec les
               cases + et - ; chaque element a une pastille : verte (a
               jour), jaune (a faire aujourd'hui ou demain), rose (la
               derniere mesure est hors de la cible), rouge (echeance
               depassee), grise (hors saison ou sans objet) ; une
               branche montre en rouge le nombre d'elements en retard ;
    au centre  la VUE AERIENNE de la piscine, a l'echelle des dimensions
               saisies (image en memoire recopiee par GpiDrawBits) :
               gazon, terrasse de dalles (creusee) ou de bois
               (semi-creusee), margelle ou paroi (hors-terre), eau en
               trois teintes tramees selon la profondeur (fond incline :
               partie profonde plus foncee) avec des reflets, ligne
               d'eau, marches, echelle, ecumoire, buses de retour, drain
               de fond, projecteur, toile solaire a demi tiree avec son
               enrouleur, pompe, filtre et thermopompe relies par les
               tuyaux (enterres sous la terrasse), grille (5 pi ou 1 m),
               cotes des dimensions et fleche du nord ; dessous, la
               FICHE de l'element choisi dans l'arbre : quoi faire,
               valeur cible, frequence, dernier entretien, prochaine
               echeance, derniere mesure et ce qu'il faut corriger avec
               la quantite theorique de produit selon le volume d'eau,
               et deux boutons : "Fait aujourd'hui" et "Mesure..." ;
    a droite   la LISTE DES PROPRIETES (nom et valeur, en groupes :
               Piscine, Dimensions, Eau et climat, Equipement,
               Electricite et saison, Calculs) ; un double-clic ou
               Entree modifie la propriete (liste deroulante, zone de
               saisie avec ses unites) ; Espace ou un clic sur la case
               change une propriete oui/non ; le groupe Calculs (en
               bleu, lecture seule) donne la surface, le volume en
               litres, en gallons americains et imperiaux, les pertes
               de chaleur, l'apport solaire, le besoin de chauffe, les
               heures de la thermopompe, son COP reel, le temps de mise
               en temperature, l'evaporation et le cout de la saison ;
    en bas     la BARRE D'ETAT : consommation theorique de la pompe de
               filtration et de la thermopompe (kWh par jour et cout),
               total par jour et par mois, cout de la saison, etat du
               fichier.

  Proprietes : nom ; type (creusee, hors-terre, semi-creusee) ; forme
  (ronde, ovale, rectangulaire, en L, en U, haricot) ; revetement
  (toile vinyle, beton, fibre de verre) ; unites (imperiales : pieds et
  pouces, gallons ; metriques : metres, litres) ; diametre (ronde),
  longueur et largeur (les autres formes), largeur du bras (en L, en U)
  et longueur du bras (en L) ; profondeur (4 pieds par defaut) ; fond
  incline et profondeur maximale ; temperature exterieure ; temperature
  de l'eau desiree ; exposition au soleil ; toile solaire ;
  desinfection (chlore, sel, brome) ; pompe branchee, sa puissance (W
  ou HP) et ses heures par jour ; type de filtre (sable, cartouche,
  diatomees) ; thermopompe branchee, sa puissance de chauffe (BTU/h ou
  kW) et son COP ; eclairage, sa puissance et sa duree ; tarif
  d'electricite ($/kWh) ; dates d'ouverture et de fermeture de la
  saison. Les longueurs sont gardees en millimetres ; la saisie accepte
  24, 24 pi, 4'6", 4 pi 6 po, 54 po, 7,3 m ou 730 cm.

  Modele de calcul (estimations, decrit dans Aide -> Formules) :
    surface A        ronde pi D^2/4 ; ovale (stade) (L-W)W + pi W^2/4 ;
                     rectangle LW ; en L LW + (larg. bras)(long. bras) ;
                     en U LW - (L - 2b)(W - b) ; haricot : integration
                     numerique de la forme (grille de 160 x 80) ;
    volume           A x profondeur moyenne (fond incline : moyenne de
                     la profondeur et de la profondeur maximale) ;
                     1 gal US = 3,78541 L, 1 gal imp. = 4,54609 L ;
    pertes           A x U x (Teau - Text) x 24 h, U = 15 W/m2.C sans
                     toile, 7,5 W/m2.C avec la toile solaire ;
    apport solaire   A x 3,0 (plein soleil), 1,8 (mi-ombre) ou 0,6
                     (ombrage) kWh/m2 par jour ;
    chauffe          pertes - apport solaire (au moins 0) ;
    thermopompe      puissance P = BTU/h x 0,000293 kW ; COP reel = COP
                     x (1 - 0,025 x (26 - Text)) borne a 0,35 .. 1,2 fois
                     le COP ; arretee sous 8 C ; heures = chauffe / P
                     (au plus 24, sinon "insuffisante") ; kWh = heures x
                     P / COP reel ; elle exige la pompe de filtration,
                     qui tourne au moins aussi longtemps qu'elle ;
    pompe            W x heures / 1000 ; 1 HP = 1066 W consommes
                     (746 W / rendement 0,70) ; l'electrolyseur au sel
                     ajoute 150 W pendant la filtration ;
    mise en temp.    V x 1,163 Wh/L.C x (Teau - Text) / P ;
    evaporation      A x 6 mm par jour (1,5 mm avec la toile) ;
    cout             kWh x tarif ; par mois : x 30 ; saison : x nombre
                     de jours entre l'ouverture et la fermeture.
  Doses theoriques (le volume en m3 est V) : chlore libre
  ppm x V / 0,65 g d'hypochlorite de calcium 65 % ou ppm x V / 0,12 mL
  de chlore liquide 12 % ; pH plus 2,3 g de carbonate de sodium par m3
  et par 0,1 ; pH moins 4,5 g de bisulfate de sodium par m3 et par 0,1 ;
  alcalinite 1,8 g de bicarbonate de sodium par m3 et par ppm (2,5 g
  de bisulfate pour la baisser) ; durete 1,5 g de chlorure de calcium
  par m3 et par ppm ; stabilisant 1 g d'acide cyanurique par m3 et par
  ppm ; sel 1 g par m3 et par ppm ; choc 10 ppm ; trop eleve :
  remplacer une partie de l'eau (fraction 1 - cible / mesure).

  Entretiens (frequence par defaut, modifiable dans la fiche) : chlore
  libre (2 j, cible 1 a 3 ppm ; brome 3 a 5 ppm), pH (2 j, 7,2 a 7,6),
  alcalinite (7 j, 80 a 120 ppm), durete calcique (30 j, 200 a 400 ppm,
  150 a 250 ppm pour une toile ou de la fibre), stabilisant (30 j, 30 a
  50 ppm), sel (14 j, 2700 a 3400 ppm, si la desinfection est au sel),
  choc (7 j), algicide (7 j), ecumoire (3 j), lavage du filtre (14 j ;
  30 j aux diatomees), aspirateur (7 j), brossage (7 j), niveau d'eau
  (7 j), ligne d'eau (30 j), ouverture et fermeture de la saison (aux
  dates des proprietes). L'echeance est la date du dernier entretien
  plus la frequence ; hors de la saison (entre la fermeture et
  l'ouverture), les entretiens courants sont gris. Entretien -> Saisir
  une analyse de l'eau prend les mesures d'une bandelette ou d'une
  trousse et dit quoi corriger ; chaque entretien note une ligne dans
  le journal (Entretien -> Journal).

  Fichier : texte (page de codes 850), extension .PSC, sections et
  lignes Cle=Valeur :
    [Piscine]      Version, Nom, Type, Forme, Revetement, Unites,
                   Diametre, Longueur, Largeur, BrasLargeur,
                   BrasLongueur, Profondeur, FondIncline, ProfondeurMax
                   (longueurs en mm)
    [Eau]          TempExt, TempEau (C), Exposition, Toile, Desinfection
    [Equipement]   Pompe, PompeW, PompeHeures (dixiemes d'heure),
                   Filtre, Thermopompe, ThermoBTU, ThermoCOP (x 10),
                   Eclairage, EclairageW, EclairageHeures
    [Electricite]  Tarif (dix-milliemes de $ par kWh)
    [Saison]       Ouverture, Fermeture (AAAA-MM-JJ)
    [Affichage]    Cotes, Grille, Equipement, Nord
    [Entretien]    CODE=fait|date de la mesure|mesure x 10|frequence
                   (une date J-3 veut dire "il y a 3 jours" : les
                   exemples restent ainsi a jour quelle que soit la date)
    [Journal]      Ligne=texte
  Lancee sans fichier, l'application ouvre PISCINE.PSC (repertoire du
  programme) s'il existe, sinon une piscine hors-terre ronde de 24
  pieds, et se place dans C:\PISCINE (exemples HORSTERR.PSC,
  CREUSEE.PSC, OVALE.PSC). Edition -> Copier la fiche met la fiche
  complete (texte) dans le presse-papiers ; Fichier -> Exporter la
  fiche l'ecrit dans un fichier texte.

  Parametres : PISCINE [fichier.PSC] [/TEST]
    /TEST  essais sans fenetre, resultat sur COM1 : surfaces et volumes
           des six formes, lecture et ecriture des longueurs,
           consommation de la pompe et de la thermopompe, echeances,
           doses, ecriture puis relecture d'un fichier .PSC. }

Program PISCINE;

{$R-,S-,I-}

Const
  WM_CREATE = $0001; WM_SIZE = $0007; WM_COMMAND = $0020; WM_PAINT = $0023;
  WM_CLOSE = $0029; WM_QUIT = $002A; WM_CONTROL = $0030; WM_VSCROLL = $0031;
  WM_BUTTON1DOWN = $0071; WM_BUTTON1DBLCLK = $0073; WM_CHAR = $007A; WM_ERASEBACKGROUND = $004F;
  FCF_TITLEBAR = 1; FCF_SYSMENU = 2; FCF_SIZEBORDER = 8; FCF_MINBUTTON = $10; FCF_MAXBUTTON = $20;
  FCF_DLGBORDER = $100; FCF_TASKLIST = $800;
  HWND_DESKTOP = 1; HWND_TOP = 3;
  SWP_SIZE = 1; SWP_MOVE = 2; SWP_ZORDER = 4; SWP_SHOW = 8; SWP_HIDE = $10; SWP_ACTIVATE = $80;
  MIS_TEXT = 1; MIS_SEPARATOR = 4; MIS_SUBMENU = $10;
  MIA_CHECKED = $2000; MM_SETITEMATTR = $0192;
  MB_OK = 0; MB_YESNO = 4; MB_YESNOCANCEL = 5; MB_INFORMATION = $30; MB_QUERY = $10; MB_WARNING = $20;
  MB_ERROR = $40; MB_MOVEABLE = $4000; MBID_YES = 6; MBID_NO = 7; MBID_CANCEL = 2;
  KC_CHAR = 1; KC_VIRTUALKEY = 2; KC_SHIFT = 8; KC_CTRL = $10; KC_ALT = $20; KC_KEYUP = $40;
  VK_BACKSPACE = $05; VK_TAB = $06; VK_BACKTAB = $07; VK_ESC = $0F; VK_SPACE = $10; VK_NEWLINE = $08;
  VK_PAGEUP = $11; VK_PAGEDOWN = $12; VK_END = $13; VK_HOME = $14; VK_LEFT = $15; VK_UP = $16;
  VK_RIGHT = $17; VK_DOWN = $18; VK_INSERT = $1A; VK_DELETE = $1B; VK_ENTER = $1E; VK_F1 = $20;
  VK_F5 = $24;
  WS_VISIBLE = $80000000; WS_TABSTOP = $00020000; WS_GROUP = $00010000;
  WC_COMBOBOX = $FFFF0002; WC_BUTTON = $FFFF0003; WC_STATIC = $FFFF0005; WC_ENTRYFIELD = $FFFF0006;
  WC_LISTBOX = $FFFF0007;
  BS_PUSHBUTTON = 0; BS_AUTOCHECKBOX = 2; BS_AUTORADIOBUTTON = 4; BS_DEFAULT = $0400;
  BM_QUERYCHECK = $0124; BM_SETCHECK = $0125;
  ES_AUTOSCROLL = 4; ES_MARGIN = 8; CBS_DROPDOWNLIST = 4;
  EM_SETTEXTLIMIT = $0143; LN_SELECT = 1; LN_ENTER = 5;
  LM_INSERTITEM = $0161; LM_SELECTITEM = $0164; LM_QUERYSELECTION = $0165; LM_QUERYITEMTEXT = $0168;
  LM_DELETEALL = $016E;
  SB_LINEUP = 1; SB_LINEDOWN = 2;
  CLR_WHITE = -2; CLR_BLACK = -1; CLR_BLUE = 1; CLR_RED = 2; CLR_PINK = 3; CLR_GREEN = 4; CLR_CYAN = 5;
  CLR_YELLOW = 6; CLR_DARKGRAY = 8; CLR_DARKBLUE = 9; CLR_DARKRED = 10; CLR_DARKPINK = 11; CLR_DARKGREEN = 12;
  CLR_DARKCYAN = 13; CLR_BROWN = 14; CLR_PALEGRAY = 15;

  { commandes des menus }
  CM_NEW = 101; CM_OPEN = 102; CM_SAVE = 103; CM_SAVEAS = 104; CM_EXPORT = 105; CM_QUIT = 106;
  CM_PPOOL = 111; CM_PWATER = 112; CM_PEQUIP = 113; CM_PELEC = 114; CM_EDITPROP = 115; CM_COPY = 116;
  CM_IMP = 121; CM_MET = 122; CM_DIMS = 123; CM_GRID = 124; CM_EQUIP = 125; CM_NORTH = 126;
  CM_OPENALL = 127; CM_CLOSEALL = 128; CM_PANE = 129;
  CM_DONE = 131; CM_NOTE = 132; CM_ANALYSE = 133; CM_DUES = 134; CM_JOURNAL = 135; CM_FICHE = 136;
  CM_HELP = 141; CM_FORMULES = 142; CM_CIBLES = 143; CM_ABOUT = 144;
  { boutons de la fiche }
  ID_BDONE = 301; ID_BMES = 302;
  { dialogues }
  ID_OK = 1; ID_CANCEL = 2; ID_PREV = 3; ID_NEXT = 4;

  { types, formes... }
  T_CREUSEE = 0; T_HORSTERRE = 1; T_SEMI = 2;
  F_RONDE = 0; F_OVALE = 1; F_RECT = 2; F_L = 3; F_U = 4; F_HARICOT = 5;
  NTYPE = 3; NFORME = 6; NREV = 3; NUNIT = 2; NSUN = 3; NDES = 3; NFILT = 3;
  TypeName : Array[0..NTYPE - 1] Of String[14] = ('Creus'#130'e', 'Hors-terre', 'Semi-creus'#130'e');
  TypeLow : Array[0..NTYPE - 1] Of String[14] = ('creus'#130'e', 'hors-terre', 'semi-creus'#130'e');
  FormeName : Array[0..NFORME - 1] Of String[14] = ('Ronde', 'Ovale', 'Rectangulaire', 'En L', 'En U', 'Haricot');
  FormeLow : Array[0..NFORME - 1] Of String[14] = ('ronde', 'ovale', 'rectangulaire', 'en L', 'en U', 'en haricot');
  RevName : Array[0..NREV - 1] Of String[14] = ('Toile vinyle', 'B'#130'ton', 'Fibre de verre');
  UnitName : Array[0..NUNIT - 1] Of String[24] = ('Imp'#130'riales (pi, gal)', 'M'#130'triques (m, L)');
  UnitShort : Array[0..NUNIT - 1] Of String[12] = ('Imp'#130'riales', 'M'#130'triques');
  SunName : Array[0..NSUN - 1] Of String[14] = ('Plein soleil', 'Mi-ombre', 'Ombrag'#130);
  DesName : Array[0..NDES - 1] Of String[20] = ('Chlore', 'Sel ('#130'lectrolyse)', 'Brome');
  DesShort : Array[0..NDES - 1] Of String[10] = ('Chlore', 'Sel', 'Brome');
  FiltName : Array[0..NFILT - 1] Of String[14] = ('Sable', 'Cartouche', 'Diatom'#130'es');
  { apport solaire absorbe (kWh par m2 et par jour, x 10) }
  SunGain : Array[0..NSUN - 1] Of LongInt = (30, 18, 6);

  { entretiens }
  NM = 16; NGRP = 4;
  GName : Array[0..NGRP - 1] Of String[12] = ('Analyses', 'Traitements', 'Nettoyage', 'Saison');
  MName : Array[0..NM - 1] Of String[14] = (
    'Chlore libre', 'pH', 'Alcalinit'#130, 'Duret'#130' calc.', 'Stabilisant', 'Sel', 'Choc', 'Algicide',
    #144'cumoire', 'Lavage filtre', 'Aspirateur', 'Brossage', 'Niveau d''eau', 'Ligne d''eau', 'Ouverture',
    'Fermeture');
  MLong : Array[0..NM - 1] Of String[40] = (
    'Chlore libre', 'pH de l''eau', 'Alcalinit'#130' totale (TAC)', 'Duret'#130' calcique', 'Stabilisant (acide cyanurique)',
    'Taux de sel', 'Traitement choc', 'Algicide pr'#130'ventif', 'Paniers de l'''#130'cumoire et de la pompe',
    'Lavage du filtre', 'Aspirateur', 'Brossage des parois', 'Niveau d''eau', 'Ligne d''eau', 'Ouverture de la saison',
    'Fermeture de la saison');
  MCode : Array[0..NM - 1] Of String[3] = (
    'CHL', 'PH', 'ALC', 'DUR', 'STA', 'SEL', 'CHO', 'ALG', 'ECU', 'FIL', 'ASP', 'BRO', 'NIV', 'LIG', 'OUV', 'FER');
  MGroup : Array[0..NM - 1] Of LongInt = (0, 0, 0, 0, 0, 0, 1, 1, 2, 2, 2, 2, 2, 2, 3, 3);
  MFreqDef : Array[0..NM - 1] Of LongInt = (2, 2, 7, 30, 30, 14, 7, 7, 3, 14, 7, 7, 7, 30, 365, 365);
  MMeas : Array[0..NM - 1] Of LongInt = (1, 1, 1, 1, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0);
  { cibles (x 10) }
  MLoT : Array[0..NM - 1] Of LongInt = (10, 72, 800, 2000, 300, 27000, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0);
  MHiT : Array[0..NM - 1] Of LongInt = (30, 76, 1200, 4000, 500, 34000, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0);
  MDec : Array[0..NM - 1] Of LongInt = (1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0);
  M_CHL = 0; M_PH = 1; M_ALC = 2; M_DUR = 3; M_STA = 4; M_SEL = 5; M_CHO = 6; M_ALG = 7; M_ECU = 8;
  M_FIL = 9; M_ASP = 10; M_BRO = 11; M_NIV = 12; M_LIG = 13; M_OUV = 14; M_FER = 15;
  { etats (pastilles) }
  S_NA = 0; S_OK = 1; S_SOON = 2; S_BAD = 3; S_LATE = 4;

  { proprietes (lignes de la liste) }
  NPROP = 43;
  P_NOM = 0; P_TYPE = 1; P_FORME = 2; P_REV = 3; P_UNIT = 4;
  P_DIAM = 5; P_LONG = 6; P_LARG = 7; P_BRASA = 8; P_BRASB = 9; P_PROF = 10; P_PENTE = 11; P_PMAX = 12;
  P_TEXT = 13; P_TEAU = 14; P_SUN = 15; P_TOILE = 16; P_DES = 17;
  P_POMPE = 18; P_POMPEW = 19; P_POMPEH = 20; P_FILT = 21; P_THERMO = 22; P_THERMOP = 23; P_COP = 24;
  P_LUM = 25; P_LUMW = 26; P_LUMH = 27;
  P_TARIF = 28; P_OUV = 29; P_FER = 30;
  C_SURF = 31; C_VOL = 32; C_VOLUS = 33; C_VOLIMP = 34; C_PERTES = 35; C_SOLAIRE = 36; C_CHAUFFE = 37;
  C_HPH = 38; C_COPR = 39; C_MISE = 40; C_EVAP = 41; C_SAISON = 42;
  { sortes de proprietes }
  PK_TEXT = 0; PK_LIST = 1; PK_BOOL = 2; PK_LEN = 3; PK_TEMP = 4; PK_NUM = 5; PK_DATE = 6; PK_CALC = 7;
  PropKind : Array[0..NPROP - 1] Of LongInt = (
    PK_TEXT, PK_LIST, PK_LIST, PK_LIST, PK_LIST,
    PK_LEN, PK_LEN, PK_LEN, PK_LEN, PK_LEN, PK_LEN, PK_BOOL, PK_LEN,
    PK_TEMP, PK_TEMP, PK_LIST, PK_BOOL, PK_LIST,
    PK_BOOL, PK_NUM, PK_NUM, PK_LIST, PK_BOOL, PK_NUM, PK_NUM, PK_BOOL, PK_NUM, PK_NUM,
    PK_NUM, PK_DATE, PK_DATE,
    PK_CALC, PK_CALC, PK_CALC, PK_CALC, PK_CALC, PK_CALC, PK_CALC, PK_CALC, PK_CALC, PK_CALC, PK_CALC, PK_CALC);
  PropGrp : Array[0..NPROP - 1] Of LongInt = (
    0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 2, 2, 2, 2, 2, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 4, 4, 4,
    5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5);
  PropName : Array[0..NPROP - 1] Of String[14] = (
    'Nom', 'Type', 'Forme', 'Rev'#136'tement', 'Unit'#130's',
    'Diam'#138'tre', 'Longueur', 'Largeur', 'Bras (larg.)', 'Bras (long.)', 'Profondeur', 'Fond inclin'#130,
    'Prof. max.',
    'Temp. ext.', 'Temp. eau', 'Exposition', 'Toile solaire', 'D'#130'sinfection',
    'Pompe', 'Puiss. pompe', 'Filtration', 'Filtre', 'Thermopompe', 'Puiss. chauf.', 'COP', #144'clairage',
    'Puiss. lampe', 'Dur'#130'e lampe',
    'Tarif', 'Ouverture', 'Fermeture',
    'Surface', 'Volume', 'Volume (US)', 'Volume (imp.)', 'Pertes', 'Apport sol.', 'Chauffe', 'Thermop. (h)',
    'COP r'#130'el', 'Mise en temp.', #144'vaporation', 'Co'#150't saison');
  NPGRP = 6;
  PGrpName : Array[0..NPGRP - 1] Of String[26] = (
    'Piscine', 'Dimensions', 'Eau et climat', #144'quipement', #144'lectricit'#130' et saison',
    'Calculs (estimations)');

  { listes des boites de dialogue }
  L_TYPE = 1; L_FORME = 2; L_REV = 3; L_UNIT = 4; L_SUN = 5; L_DES = 6; L_FILT = 7; L_ITEM = 8;

  { mise en page }
  ROWH = 16; CAPH = 20; STATH = 44; SBW = 14; NCOL = 13;
  { image de la vue }
  VMAXW = 1024; VMAXH = 768;
  { palette de l'image (couleurs d'OS/2 en 16 couleurs) }
  K_BLACK = 0; K_DBLUE = 1; K_DGREEN = 2; K_DCYAN = 3; K_DRED = 4; K_DPINK = 5; K_BROWN = 6; K_PGRAY = 7;
  K_DGRAY = 8; K_BLUE = 9; K_GREEN = 10; K_CYAN = 11; K_RED = 12; K_PINK = 13; K_YELLOW = 14; K_WHITE = 15;
  PalRGB : Array[0..15] Of LongInt = (
    $000000, $000080, $008000, $008080, $800000, $800080, $808000, $CCCCCC,
    $808080, $0000FF, $00FF00, $00FFFF, $FF0000, $FF00FF, $FFFF00, $FFFFFF);
  { trame ordonnee 4 x 4 }
  Bayer : Array[0..15] Of LongInt = (0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5);
  ShadeC : Array[0..2] Of LongInt = (K_CYAN, K_BLUE, K_DBLUE);

  MonName : Array[1..12] Of String[10] = ('janvier', 'f'#130'vrier', 'mars', 'avril', 'mai', 'juin', 'juillet',
    'ao'#150't', 'septembre', 'octobre', 'novembre', 'd'#130'cembre');

  MAXJ = 80; BUFSZ = 65536;

Type
  PLong = ^LongInt;

Var
  Hab, Hmq, Frame, Client, Dummy, CW, CH, Hps, MenuHw : LongInt;
  NameZ, NameZ2, TxtBuf : Array[0..511] Of Byte;
  MenuT : Array[0..4095] Of Byte;
  MenuLen : LongInt;
  Qmsg : Array[0..7] Of LongInt;
  TestMode : Boolean;
  Today : LongInt;
  { --- la piscine --- }
  PNom : String[40];
  PType, PForme, PRev, PUnit, PSun, PDes, PFilt : LongInt;
  PDiam, PLong_, PLarg, PBrasA, PBrasB, PProf, PPente, PPMax : LongInt;     { mm }
  PTExt, PTEau, PToile : LongInt;
  PPompe, PPompeW, PPompeH, PThermo, PThermoBTU, PThermoCOP : LongInt;
  PLum, PLumW, PLumH, PTarif, POuv, PFer : LongInt;
  ShowDims, ShowGrid, ShowEquip, ShowNorth : LongInt;
  { entretiens }
  MLast, MFreq, MVal, MValD : Array[0..NM - 1] Of LongInt;
  NJ : LongInt;
  JTxt : Array[0..MAXJ - 1] Of String[90];
  { resultats des calculs }
  CArea, CVol, CLoss, CSolar, CNeed, CPth, CCop, CRun, CHpKWh, CPumpH, CPumpKWh, CSaltKWh, CLumKWh : Real;
  CTotKWh, CDayCost, CWarmH, CEvap : Real;
  CSeasonDays : LongInt;
  HpMsg : String[40];
  { fichiers }
  FilePath, ExeDir, DefDir, SmpDir, LastDir, LoadMsg : String;
  Dirty : LongInt;
  Buf : Array[0..BUFSZ - 1] Of Byte;
  BufLen : LongInt;
  RepBuf : Array[0..BUFSZ - 1] Of Byte;
  RepLen : LongInt;
  InModal : LongInt;
  { interface }
  Focus, TreeSel, TreeTop, PropSel, PropTop : LongInt;
  GOpen : Array[0..NGRP - 1] Of LongInt;
  NR : LongInt;
  RKind, RIdx : Array[0..31] Of LongInt;      { arbre : 0 branche, 1 element }
  NPR : LongInt;
  PRow : Array[0..63] Of LongInt;             { liste : -1 - groupe, sinon propriete }
  BDone, BMes : LongInt;
  { mise en page (coordonnees depuis le haut) }
  TX1, TX2, PX1, PX2, CX1, CX2, YTop, YBot, VX1, VY1, VX2, VY2, DY1 : LongInt;
  { image de la vue }
  Fb : Array[0..VMAXW * VMAXH - 1] Of Byte;
  Bmi : Array[0..16 + 16 * 4 - 1] Of Byte;
  ImgW, ImgH, ImgOk : LongInt;
  VS, VOx, VOy : Real;
  BoxL, BoxW, MDeck : LongInt;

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
Function WinMessageBox(HPar, HOwn, PText, PCap, Id, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinPostMsg(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinSendMsg(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinCreateMenu(HPar, P : LongInt) : LongInt; External 'PMWIN';
Function WinQuerySysValue(HD, Ix : LongInt) : LongInt; External 'PMWIN';
Function WinQueryWindowText(H, Cch, P : LongInt) : LongInt; External 'PMWIN';
Function WinSetWindowText(H, P : LongInt) : LongInt; External 'PMWIN';
Function WinSetActiveWindow(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinSetFocus(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinQueryFocus(HD : LongInt) : LongInt; External 'PMWIN';
Function WinEnableWindow(H, En : LongInt) : LongInt; External 'PMWIN';
Function WinSetPresParam(H, Id, Cb, P : LongInt) : LongInt; External 'PMWIN';
Function WinOpenClipbrd(Hab : LongInt) : LongInt; External 'PMWIN';
Function WinEmptyClipbrd(Hab : LongInt) : LongInt; External 'PMWIN';
Function WinSetClipbrdData(Hab, Data, Fmt, Info : LongInt) : LongInt; External 'PMWIN';
Function WinCloseClipbrd(Hab : LongInt) : LongInt; External 'PMWIN';
Function WinCalcFrameRect(H, P, FClient : LongInt) : LongInt; External 'PMWIN';
Function GpiSetColor(Hps, C : LongInt) : LongInt; External 'PMGPI';
Function GpiMove(Hps, P : LongInt) : LongInt; External 'PMGPI';
Function GpiLine(Hps, P : LongInt) : LongInt; External 'PMGPI';
Function GpiDrawBits(Hps, PBits, Pbmi, N, P, Rop, Fl : LongInt) : LongInt; External 'PMGPI';
Function DosQueryCurrentDisk(PDisk, PLogical : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryPathInfo(P, Lev, Buf, Cb : LongInt) : LongInt; External 'DOSCALLS';
Function DosOpen(PName, PHf, PAct, Cb, Attr, Fl, Mode, PEa : LongInt) : LongInt; External 'DOSCALLS';
Function DosRead(H, B, Cb, PA : LongInt) : LongInt; External 'DOSCALLS';
Function DosWrite(H, B, Cb, PA : LongInt) : LongInt; External 'DOSCALLS';
Function DosClose(H : LongInt) : LongInt; External 'DOSCALLS';
Function DosDelete(P : LongInt) : LongInt; External 'DOSCALLS';
Function DosGetDateTime(P : LongInt) : LongInt; External 'DOSCALLS';
Function DosFindFirst(PSpec, PHDir, Attr, PBuf, CbBuf, PCount, Level : LongInt) : LongInt; External 'DOSCALLS';
Function DosFindNext(HDir, PBuf, CbBuf, PCount : LongInt) : LongInt; External 'DOSCALLS';
Function DosFindClose(HDir : LongInt) : LongInt; External 'DOSCALLS';
Function DosSetCurrentDir(P : LongInt) : LongInt; External 'DOSCALLS';
Function DosSetDefaultDisk(N : LongInt) : LongInt; External 'DOSCALLS';

{ ==================================================================== }
{ Utilitaires                                                           }
{ ==================================================================== }

Function RdB(A : LongInt) : LongInt;
Type PB_ = ^Byte;
Var Q : PB_;
Begin
  Q := Pointer(A);
  RdB := Q^;
End;

Procedure WrB(A, V : LongInt);
Type PB_ = ^Byte;
Var Q : PB_;
Begin
  Q := Pointer(A);
  Q^ := V And 255;
End;

Procedure PutZ(A : LongInt; S : String);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do WrB(A + K - 1, Ord(S[K]));
  WrB(A + Length(S), 0);
End;

Function GetZ(A : LongInt) : String;
Var S : String; K : LongInt;
Begin
  S := '';
  K := 0;
  While (K < 255) And (RdB(A + K) <> 0) Do
  Begin
    S := S + Chr(RdB(A + K));
    Inc(K);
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

Function Pad2(V : LongInt) : String;
Begin
  If (V >= 0) And (V < 10) Then Pad2 := '0' + IStr(V) Else Pad2 := IStr(V);
End;

Function MinI(A, B : LongInt) : LongInt;
Begin
  If A < B Then MinI := A Else MinI := B;
End;

Function MaxI(A, B : LongInt) : LongInt;
Begin
  If A > B Then MaxI := A Else MaxI := B;
End;

Function MinR(A, B : Real) : Real;
Begin
  If A < B Then MinR := A Else MinR := B;
End;

Function MaxR(A, B : Real) : Real;
Begin
  If A > B Then MaxR := A Else MaxR := B;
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

Function UpStr(S : String) : String;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do S[K] := UpCase(S[K]);
  UpStr := S;
End;

Function LowStr(S : String) : String;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do
    If (S[K] >= 'A') And (S[K] <= 'Z') Then S[K] := Chr(Ord(S[K]) + 32);
  LowStr := S;
End;

Function Trim(S : String) : String;
Begin
  While (Length(S) > 0) And (S[1] = ' ') Do Delete(S, 1, 1);
  While (Length(S) > 0) And (S[Length(S)] = ' ') Do Delete(S, Length(S), 1);
  Trim := S;
End;

Function FileExists(S : String) : Boolean;
Var B : Array[0..63] Of Byte;
Begin
  FileExists := DosQueryPathInfo(Z(S), 1, LongInt(@B), 64) = 0;
End;

{ taille d'un fichier ; -1 absent, -2 repertoire }
Function PathSize(Name : String) : LongInt;
Var B : Array[0..63] Of Byte; K : LongInt;
Begin
  While (Length(Name) > 3) And (Name[Length(Name)] = '\') Do Delete(Name, Length(Name), 1);
  For K := 0 To 63 Do B[K] := 0;
  If DosQueryPathInfo(Z(Name), 1, LongInt(@B), 24) <> 0 Then PathSize := -1
  Else If (B[20] And $10) <> 0 Then PathSize := -2
  Else PathSize := B[12] + B[13] * 256 + B[14] * 65536 + B[15] * 16777216;
End;

Function Cut(S : String; N : LongInt) : String;
Begin
  If N < 1 Then Cut := ''
  Else If Length(S) > N Then Cut := Copy(S, 1, MaxI(0, N - 1)) + '.'
  Else Cut := S;
End;

Function PadR(S : String; N : LongInt) : String;
Begin
  S := Cut(S, N);
  While Length(S) < N Do S := S + ' ';
  PadR := S;
End;

Function ValI(S : String; Var V : LongInt) : Boolean;
Var K : LongInt; Neg : Boolean;
Begin
  ValI := False;
  V := 0;
  S := Trim(S);
  If S = '' Then Exit;
  Neg := S[1] = '-';
  If Neg Then Delete(S, 1, 1);
  If S = '' Then Exit;
  For K := 1 To Length(S) Do
  Begin
    If (S[K] < '0') Or (S[K] > '9') Then Exit;
    If V < 100000000 Then V := V * 10 + Ord(S[K]) - 48;
  End;
  If Neg Then V := -V;
  ValI := True;
End;

Function Clip(V, Lo, Hi : LongInt) : LongInt;
Begin
  If V < Lo Then V := Lo;
  If V > Hi Then V := Hi;
  Clip := V;
End;

{ arrondi protege (le mot de controle du x87 laisse passer les
  debordements) }
Function RoundL(R : Real) : LongInt;
Begin
  If R > 2.0E9 Then R := 2.0E9;
  If R < -2.0E9 Then R := -2.0E9;
  RoundL := Round(R);
End;

Function TruncL(R : Real) : LongInt;
Begin
  If R > 2.0E9 Then R := 2.0E9;
  If R < -2.0E9 Then R := -2.0E9;
  TruncL := Trunc(R);
End;

Function FloorL(R : Real) : LongInt;
Var K : LongInt;
Begin
  K := TruncL(R);
  If K > R Then Dec(K);
  FloorL := K;
End;

{ ==================================================================== }
{ Dates (numero de jour : jours depuis le 1er janvier 1970)             }
{ ==================================================================== }

Function DayNum(Y, M, D : LongInt) : LongInt;
Var Era, Yoe, Doy, Doe, Mp : LongInt;
Begin
  If M <= 2 Then Dec(Y);
  Era := Y Div 400;
  Yoe := Y - Era * 400;
  If M > 2 Then Mp := M - 3 Else Mp := M + 9;
  Doy := (153 * Mp + 2) Div 5 + D - 1;
  Doe := Yoe * 365 + Yoe Div 4 - Yoe Div 100 + Doy;
  DayNum := Era * 146097 + Doe - 719468;
End;

Procedure FromDay(N : LongInt; Var Y, M, D : LongInt);
Var Z_, Era, Doe, Yoe, Doy, Mp : LongInt;
Begin
  Z_ := N + 719468;
  Era := Z_ Div 146097;
  Doe := Z_ - Era * 146097;
  Yoe := (Doe - Doe Div 1460 + Doe Div 36524 - Doe Div 146096) Div 365;
  Y := Yoe + Era * 400;
  Doy := Doe - (365 * Yoe + Yoe Div 4 - Yoe Div 100);
  Mp := (5 * Doy + 2) Div 153;
  D := Doy - (153 * Mp + 2) Div 5 + 1;
  If Mp < 10 Then M := Mp + 3 Else M := Mp - 9;
  If M <= 2 Then Inc(Y);
End;

Function ValidDate(Y, M, D : LongInt) : Boolean;
Var Y2, M2, D2 : LongInt;
Begin
  ValidDate := False;
  If (Y < 1900) Or (Y > 2200) Or (M < 1) Or (M > 12) Or (D < 1) Or (D > 31) Then Exit;
  FromDay(DayNum(Y, M, D), Y2, M2, D2);
  ValidDate := (Y2 = Y) And (M2 = M) And (D2 = D);
End;

Function YearOf(N : LongInt) : LongInt;
Var Y, M, D : LongInt;
Begin
  FromDay(N, Y, M, D);
  YearOf := Y;
End;

{ meme jour et meme mois que N, dans l'annee Y (29 fevrier -> 28) }
Function SameMD(N, Y : LongInt) : LongInt;
Var Y0, M, D : LongInt;
Begin
  FromDay(N, Y0, M, D);
  If (M = 2) And (D = 29) And Not ValidDate(Y, 2, 29) Then D := 28;
  SameMD := DayNum(Y, M, D);
End;

{ mois x 100 + jour }
Function MDOf(N : LongInt) : LongInt;
Var Y, M, D : LongInt;
Begin
  FromDay(N, Y, M, D);
  MDOf := M * 100 + D;
End;

Function DStr(N : LongInt) : String;
Var Y, M, D : LongInt;
Begin
  If N = 0 Then
  Begin
    DStr := '';
    Exit;
  End;
  FromDay(N, Y, M, D);
  DStr := Pad2(D) + '/' + Pad2(M) + '/' + IStr(Y);
End;

Function DShort(N : LongInt) : String;
Var Y, M, D : LongInt;
Begin
  If N = 0 Then
  Begin
    DShort := '';
    Exit;
  End;
  FromDay(N, Y, M, D);
  DShort := Pad2(D) + '/' + Pad2(M) + '/' + Pad2(Y Mod 100);
End;

Function DIso(N : LongInt) : String;
Var Y, M, D : LongInt;
Begin
  If N = 0 Then
  Begin
    DIso := '';
    Exit;
  End;
  FromDay(N, Y, M, D);
  DIso := IStr(Y) + '-' + Pad2(M) + '-' + Pad2(D);
End;

{ "15 mai" }
Function DDay(N : LongInt) : String;
Var Y, M, D : LongInt; S : String;
Begin
  FromDay(N, Y, M, D);
  If D = 1 Then S := '1er' Else S := IStr(D);
  DDay := S + ' ' + MonName[M];
End;

{ AAAA-MM-JJ, JJ/MM/AAAA ou JJ-MM-AAAA ; vide : N = 0 }
Function ParseDate(S : String; Var N : LongInt) : Boolean;
Var P : Array[0..2] Of LongInt; K, J, Y, M, D : LongInt;
Begin
  ParseDate := False;
  S := Trim(S);
  N := 0;
  If S = '' Then
  Begin
    ParseDate := True;
    Exit;
  End;
  For K := 0 To 2 Do P[K] := -1;
  J := 0;
  For K := 1 To Length(S) Do
    If (S[K] >= '0') And (S[K] <= '9') Then
    Begin
      If P[J] < 0 Then P[J] := 0;
      If P[J] < 100000 Then P[J] := P[J] * 10 + Ord(S[K]) - 48;
    End
    Else If (S[K] = '-') Or (S[K] = '/') Or (S[K] = '.') Or (S[K] = ' ') Then
    Begin
      If P[J] >= 0 Then Inc(J);
      If J > 2 Then Exit;
    End
    Else Exit;
  If (P[0] < 0) Or (P[1] < 0) Or (P[2] < 0) Then Exit;
  If P[0] > 31 Then
  Begin
    Y := P[0]; M := P[1]; D := P[2];
  End
  Else
  Begin
    D := P[0]; M := P[1]; Y := P[2];
    If Y < 100 Then Y := Y + 2000;
  End;
  If Not ValidDate(Y, M, D) Then Exit;
  N := DayNum(Y, M, D);
  ParseDate := True;
End;

Function DateOf(S : String) : LongInt;
Var N : LongInt;
Begin
  S := Trim(S);
  { date relative au jour (fichiers d'exemple) : J, J-3, J+2 }
  If (S <> '') And (UpCase(S[1]) = 'J') Then
  Begin
    Delete(S, 1, 1);
    If (S <> '') And (S[1] = '+') Then Delete(S, 1, 1);
    If S = '' Then N := 0
    Else If Not ValI(S, N) Then N := 0;
    DateOf := Today + N;
  End
  Else If ParseDate(S, N) Then DateOf := N Else DateOf := 0;
End;

Procedure InitToday;
Var D : Array[0..15] Of Byte; K : LongInt;
Begin
  For K := 0 To 15 Do D[K] := 0;
  Dummy := DosGetDateTime(LongInt(@D));
  K := D[6] Or (D[7] Shl 8);
  If ValidDate(K, D[5], D[4]) Then Today := DayNum(K, D[5], D[4])
  Else Today := DayNum(2026, 7, 1);
End;

{ ==================================================================== }
{ Nombres : affichage et lecture (virgule decimale, espace des milliers) }
{ ==================================================================== }

{ entier avec l'espace des milliers }
Function Thou(V : LongInt) : String;
Var S, R : String; K, N : LongInt; Neg : Boolean;
Begin
  Neg := V < 0;
  If Neg Then V := -V;
  S := IStr(V);
  R := '';
  N := 0;
  For K := Length(S) DownTo 1 Do
  Begin
    If (N > 0) And (N Mod 3 = 0) Then R := ' ' + R;
    R := S[K] + R;
    Inc(N);
  End;
  If Neg Then R := '-' + R;
  Thou := R;
End;

{ V divise par 10^Dec, Dec decimales }
Function FmtFix(V, Dec : LongInt) : String;
Var P, A, B : LongInt; S, F : String; Neg : Boolean;
Begin
  If Dec <= 0 Then
  Begin
    FmtFix := Thou(V);
    Exit;
  End;
  P := 1;
  For A := 1 To Dec Do P := P * 10;
  Neg := V < 0;
  If Neg Then V := -V;
  A := V Div P; B := V Mod P;
  F := IStr(B);
  While Length(F) < Dec Do F := '0' + F;
  S := Thou(A) + ',' + F;
  If Neg Then S := '-' + S;
  FmtFix := S;
End;

Function FmtR(R : Real; Dec : LongInt) : String;
Var P : Real; K : LongInt;
Begin
  P := 1.0;
  For K := 1 To Dec Do P := P * 10.0;
  FmtR := FmtFix(RoundL(R * P), Dec);
End;

{ 1 decimale sous 100, aucune au-dessus }
Function FmtKWh(R : Real) : String;
Begin
  If R < 99.95 Then FmtKWh := FmtR(R, 1) Else FmtKWh := FmtR(R, 0);
End;

Function Money(R : Real) : String;
Begin
  Money := FmtR(R, 2) + ' $';
End;

Function MoneyI(R : Real) : String;
Begin
  If R < 10.0 Then MoneyI := FmtR(R, 2) + ' $' Else MoneyI := FmtR(R, 0) + ' $';
End;

{ nombre decimal (virgule ou point) suivi d'unites ignorees ; V en
  dixiemes (Dec = 1), centiemes (Dec = 2)... }
Function ParseFix(S : String; Dec : LongInt; Var V : LongInt) : Boolean;
Var K, D, N, Ip, Fp : LongInt; Neg, Any, Frac : Boolean;
Begin
  ParseFix := False;
  V := 0;
  S := Trim(S);
  K := 1;
  Neg := False;
  If (K <= Length(S)) And (S[K] = '-') Then
  Begin
    Neg := True;
    Inc(K);
  End;
  Ip := 0; Fp := 0; D := 0; Any := False; Frac := False;
  While K <= Length(S) Do
  Begin
    If (S[K] >= '0') And (S[K] <= '9') Then
    Begin
      Any := True;
      If Frac Then
      Begin
        If D < Dec Then
        Begin
          Fp := Fp * 10 + Ord(S[K]) - 48;
          Inc(D);
        End;
      End
      Else If Ip < 10000000 Then Ip := Ip * 10 + Ord(S[K]) - 48;
    End
    Else If ((S[K] = ',') Or (S[K] = '.')) And Not Frac Then Frac := True
    Else If (S[K] = ' ') And Not Frac And (K < Length(S)) And (S[K + 1] >= '0') And (S[K + 1] <= '9') And
            (K + 3 <= Length(S)) Then
      { espace des milliers : "50 000" }
    Else Break;
    Inc(K);
  End;
  If Not Any Then Exit;
  While D < Dec Do
  Begin
    Fp := Fp * 10;
    Inc(D);
  End;
  N := 1;
  For D := 1 To Dec Do N := N * 10;
  V := Ip * N + Fp;
  If Neg Then V := -V;
  ParseFix := True;
End;

{ reste de la chaine apres le nombre (unites), en minuscules }
Function UnitPart(S : String) : String;
Var K : LongInt;
Begin
  S := LowStr(Trim(S));
  K := 1;
  While (K <= Length(S)) And (((S[K] >= '0') And (S[K] <= '9')) Or (S[K] = ',') Or (S[K] = '.') Or
        (S[K] = '-') Or (S[K] = ' ')) Do Inc(K);
  UnitPart := Trim(Copy(S, K, 255));
End;

{ ==================================================================== }
{ Longueurs : affichage et lecture                                      }
{ ==================================================================== }

{ "24 pi", "4 pi 6 po" ou "7,32 m" }
Function FmtLen(Mm : LongInt) : String;
Var I, F, P : LongInt;
Begin
  If PUnit = 0 Then
  Begin
    I := RoundL(Mm / 25.4);
    F := I Div 12; P := I Mod 12;
    If P = 0 Then FmtLen := IStr(F) + ' pi'
    Else If F = 0 Then FmtLen := IStr(P) + ' po'
    Else FmtLen := IStr(F) + ' pi ' + IStr(P) + ' po';
  End
  Else FmtLen := FmtFix(RoundL(Mm / 10.0), 2) + ' m';
End;

{ lecture d'un nombre reel a partir de P (avance P) }
Function ReadNum(S : String; Var P : LongInt; Var R : Real) : Boolean;
Var Any, Frac : Boolean; Q : Real;
Begin
  ReadNum := False;
  R := 0.0; Q := 0.1; Any := False; Frac := False;
  While (P <= Length(S)) And (S[P] = ' ') Do Inc(P);
  While P <= Length(S) Do
  Begin
    If (S[P] >= '0') And (S[P] <= '9') Then
    Begin
      Any := True;
      If Frac Then
      Begin
        R := R + (Ord(S[P]) - 48) * Q;
        Q := Q / 10.0;
      End
      Else If R < 1.0E6 Then R := R * 10.0 + (Ord(S[P]) - 48);
    End
    Else If ((S[P] = ',') Or (S[P] = '.')) And Not Frac Then Frac := True
    Else Break;
    Inc(P);
  End;
  ReadNum := Any;
End;

{ unite apres un nombre : lettres, ' et " }
Function ReadUnit(S : String; Var P : LongInt) : String;
Var U : String;
Begin
  U := '';
  While (P <= Length(S)) And (S[P] = ' ') Do Inc(P);
  While (P <= Length(S)) And (((S[P] >= 'a') And (S[P] <= 'z')) Or (S[P] = '''') Or (S[P] = '"')) Do
  Begin
    U := U + S[P];
    Inc(P);
  End;
  ReadUnit := U;
End;

{ facteur d'une unite en mm (0 : inconnue) }
Function UnitMm(U : String) : Real;
Begin
  If U = '' Then
  Begin
    If PUnit = 0 Then UnitMm := 304.8 Else UnitMm := 1000.0;
  End
  Else If (U = '''') Or (U = 'pi') Or (U = 'pied') Or (U = 'pieds') Or (U = 'ft') Then UnitMm := 304.8
  Else If (U = '"') Or (U = '''''') Or (U = 'po') Or (U = 'pouce') Or (U = 'pouces') Or (U = 'in') Then UnitMm := 25.4
  Else If U = 'm' Then UnitMm := 1000.0
  Else If U = 'cm' Then UnitMm := 10.0
  Else If U = 'mm' Then UnitMm := 1.0
  Else UnitMm := 0.0;
End;

{ 24 ; 24 pi ; 4'6" ; 4 pi 6 po ; 54 po ; 7,3 m ; 730 cm }
Function ParseLen(S : String; Var Mm : LongInt) : Boolean;
Var P, N : LongInt; R, F, T : Real; U : String;
Begin
  ParseLen := False;
  S := LowStr(Trim(S));
  P := 1; T := 0.0; N := 0;
  While P <= Length(S) Do
  Begin
    If Not ReadNum(S, P, R) Then Exit;
    U := ReadUnit(S, P);
    F := UnitMm(U);
    If F = 0.0 Then Exit;
    { deuxieme nombre sans unite apres des pieds : des pouces }
    If (U = '') And (N > 0) Then F := 25.4;
    T := T + R * F;
    Inc(N);
    While (P <= Length(S)) And (S[P] = ' ') Do Inc(P);
    If N > 3 Then Exit;
  End;
  If N = 0 Then Exit;
  Mm := RoundL(T);
  ParseLen := True;
End;

{ temperature : "22 C (72 F)" en imperial }
Function FmtTemp(C : LongInt) : String;
Var S : String;
Begin
  S := IStr(C) + ' '#248'C';
  If PUnit = 0 Then S := IStr(C) + #248'C/' + IStr(RoundL(C * 1.8 + 32.0)) + #248'F';
  FmtTemp := S;
End;

{ lecture d'une temperature en C ; "72 F" ou "72F" est converti }
Function ParseTemp(S : String; Var C : LongInt) : Boolean;
Var V : LongInt; U : String;
Begin
  ParseTemp := False;
  If Not ParseFix(S, 1, V) Then Exit;
  U := UnitPart(S);
  If (U <> '') And ((U[Length(U)] = 'f') Or (Pos('f', U) > 0)) Then C := RoundL((V / 10.0 - 32.0) / 1.8)
  Else C := RoundL(V / 10.0);
  ParseTemp := (C >= -40) And (C <= 50);
End;

{ ==================================================================== }
{ La piscine : valeurs par defaut                                       }
{ ==================================================================== }

Procedure JAdd(S : String);
Var K : LongInt;
Begin
  If NJ >= MAXJ Then
  Begin
    For K := 1 To MAXJ - 1 Do JTxt[K - 1] := JTxt[K];
    NJ := MAXJ - 1;
  End;
  JTxt[NJ] := Copy(S, 1, 90);
  Inc(NJ);
End;

Procedure NewPool;
Var K, Y : LongInt;
Begin
  PNom := 'Ma piscine';
  PType := T_HORSTERRE; PForme := F_RONDE; PRev := 0; PUnit := 0; PSun := 0; PDes := 0; PFilt := 0;
  PDiam := 7315; PLong_ := 9144; PLarg := 4877; PBrasA := 1829; PBrasB := 1829;
  PProf := 1219; PPente := 0; PPMax := 1829;
  PTExt := 22; PTEau := 28; PToile := 1;
  PPompe := 1; PPompeW := 1070; PPompeH := 80; PThermo := 0; PThermoBTU := 50000; PThermoCOP := 50;
  PLum := 0; PLumW := 40; PLumH := 30;
  PTarif := 1065;
  Y := YearOf(Today);
  POuv := DayNum(Y, 5, 15); PFer := DayNum(Y, 9, 15);
  For K := 0 To NM - 1 Do
  Begin
    MLast[K] := 0; MFreq[K] := MFreqDef[K]; MVal[K] := -1; MValD[K] := 0;
  End;
  NJ := 0;
  Dirty := 0;
End;

{ ==================================================================== }
{ Formes : appartenance d'un point et surface                           }
{ ==================================================================== }

{ boite de la forme (mm) }
Procedure ComputeBox;
Begin
  Case PForme Of
    F_RONDE :
      Begin
        BoxL := PDiam; BoxW := PDiam;
      End;
    F_L :
      Begin
        BoxL := PLong_; BoxW := PLarg + PBrasB;
      End;
  Else
    BoxL := PLong_; BoxW := PLarg;
  End;
  If BoxL < 300 Then BoxL := 300;
  If BoxW < 300 Then BoxW := 300;
End;

{ point (U, V) dans le rectangle X1..X2, Y1..Y2 agrandi de D (D < 0 :
  reduit) ; coins arrondis quand D > 0 }
Function InRect(U, V, X1, Y1, X2, Y2, D : Real) : Boolean;
Var Dx, Dy : Real;
Begin
  If D <= 0.0 Then InRect := (U >= X1 - D) And (U <= X2 + D) And (V >= Y1 - D) And (V <= Y2 + D)
  Else
  Begin
    Dx := 0.0; Dy := 0.0;
    If U < X1 Then Dx := X1 - U Else If U > X2 Then Dx := U - X2;
    If V < Y1 Then Dy := Y1 - V Else If V > Y2 Then Dy := V - Y2;
    InRect := Dx * Dx + Dy * Dy <= D * D;
  End;
End;

Function InCircle(U, V, Cx, Cy, R : Real) : Boolean;
Begin
  If R <= 0.0 Then InCircle := False
  Else InCircle := (U - Cx) * (U - Cx) + (V - Cy) * (V - Cy) <= R * R;
End;

{ distance (au carre) du point au segment horizontal X1..X2 en Y }
Function InHSeg(U, V, X1, X2, Y, R : Real) : Boolean;
Var Dx : Real;
Begin
  Dx := 0.0;
  If U < X1 Then Dx := X1 - U Else If U > X2 Then Dx := U - X2;
  InHSeg := Dx * Dx + (V - Y) * (V - Y) <= R * R;
End;

{ le point (U, V) (mm, depuis le coin de la boite) est-il dans la forme
  agrandie de D mm ? }
Function InShape(U, V, D : Real) : Boolean;
Var L, W, A, B, R1, R2, C1x, C1y, C2x, C2y, T, Cy, R : Real; Res : Boolean;
Begin
  L := BoxL; W := BoxW;
  Case PForme Of
    F_RONDE : Res := InCircle(U, V, L / 2.0, L / 2.0, L / 2.0 + D);
    F_OVALE :
      If L >= W Then Res := InHSeg(U, V, W / 2.0, L - W / 2.0, W / 2.0, W / 2.0 + D)
      Else Res := InRect(U, V, 0.0, 0.0, L, W, D);
    F_L :
      Begin
        A := PBrasA; W := PLarg;
        If A > L Then A := L;
        Res := InRect(U, V, 0.0, 0.0, L, W, D) Or InRect(U, V, L - A, 0.0, L, BoxW, D);
      End;
    F_U :
      Begin
        A := PBrasA;
        If A > L / 2.0 Then A := L / 2.0;
        If A > W Then A := W;
        Res := InRect(U, V, 0.0, 0.0, A, W, D) Or InRect(U, V, L - A, 0.0, L, W, D) Or
               InRect(U, V, 0.0, W - A, L, W, D);
      End;
    F_HARICOT :
      Begin
        If L < W Then L := W;
        R1 := W / 2.0; C1x := R1; C1y := W / 2.0;
        R2 := W * 0.38; C2x := L - R2; C2y := W - R2;
        If C2x < C1x Then C2x := C1x;
        Res := InCircle(U, V, C1x, C1y, R1 + D) Or InCircle(U, V, C2x, C2y, R2 + D);
        If (Not Res) And (U >= C1x) And (U <= C2x) And (C2x > C1x) Then
        Begin
          T := (U - C1x) / (C2x - C1x);
          Cy := C1y + (C2y - C1y) * T;
          R := R1 + (R2 - R1) * T + D;
          Res := Abs(V - Cy) <= R;
        End;
        { echancrure du cote haut, entre les deux lobes }
        If Res Then
        Begin
          B := C1x + (C2x - C1x) * 0.55;
          If InCircle(U, V, B, -W * 0.14, W * 0.36 - D) Then Res := False;
        End;
      End;
  Else
    Res := InRect(U, V, 0.0, 0.0, L, W, D);
  End;
  InShape := Res;
End;

{ surface en m2 }
Function ShapeArea : Real;
Var L, W, A, B, S : Real; I, J, N : LongInt;
Begin
  ComputeBox;
  L := BoxL; W := BoxW;
  Case PForme Of
    F_RONDE : S := Pi * L * L / 4.0;
    F_OVALE :
      If L >= W Then S := (L - W) * W + Pi * W * W / 4.0 Else S := L * W;
    F_L :
      Begin
        A := PBrasA; B := PBrasB;
        If A > L Then A := L;
        S := L * PLarg + A * B;
      End;
    F_U :
      Begin
        A := PBrasA;
        If A > L / 2.0 Then A := L / 2.0;
        If A > W Then A := W;
        S := L * W - (L - 2.0 * A) * (W - A);
      End;
    F_HARICOT :
      Begin
        N := 0;
        For J := 0 To 79 Do
          For I := 0 To 159 Do
            If InShape((I + 0.5) * L / 160.0, (J + 0.5) * W / 80.0, 0.0) Then Inc(N);
        S := N * L * W / 12800.0;
      End;
  Else
    S := L * W;
  End;
  ShapeArea := S / 1.0E6;
End;

{ ==================================================================== }
{ Calculs : volume, chaleur, electricite                                }
{ ==================================================================== }

Function AvgDepth : Real;
Begin
  If (PPente <> 0) And (PPMax > PProf) Then AvgDepth := (PProf + PPMax) / 2000.0
  Else AvgDepth := PProf / 1000.0;
End;

Function SeasonDays : LongInt;
Var N : LongInt;
Begin
  If (POuv = 0) Or (PFer = 0) Then
  Begin
    SeasonDays := 120;
    Exit;
  End;
  N := SameMD(PFer, YearOf(POuv)) - POuv;
  If N <= 0 Then N := N + 365;
  SeasonDays := N;
End;

Procedure Recalc;
Var U, F, PumpW : Real;
Begin
  CArea := ShapeArea;
  CVol := CArea * AvgDepth * 1000.0;
  If PToile <> 0 Then U := 7.5 Else U := 15.0;
  CLoss := CArea * U * (PTEau - PTExt) * 24.0 / 1000.0;
  CSolar := CArea * SunGain[Clip(PSun, 0, NSUN - 1)] / 10.0;
  CNeed := CLoss - CSolar;
  If CNeed < 0.0 Then CNeed := 0.0;
  CPth := PThermoBTU * 0.00029307;
  F := 1.0 - 0.025 * (26 - PTExt);
  If F < 0.35 Then F := 0.35;
  If F > 1.2 Then F := 1.2;
  CCop := PThermoCOP / 10.0 * F;
  CRun := 0.0; CHpKWh := 0.0; HpMsg := '';
  If PThermo <> 0 Then
  Begin
    If PPompe = 0 Then HpMsg := 'exige la pompe'
    Else If PTExt < 8 Then HpMsg := 'trop froid (< 8 '#248'C)'
    Else If (CPth <= 0.01) Or (CCop <= 0.1) Then HpMsg := 'puissance nulle'
    Else
    Begin
      CRun := CNeed / CPth;
      If CRun > 24.0 Then
      Begin
        CRun := 24.0;
        HpMsg := 'insuffisante';
      End;
      CHpKWh := CRun * CPth / CCop;
    End;
  End;
  CPumpH := 0.0; CPumpKWh := 0.0; CSaltKWh := 0.0;
  If PPompe <> 0 Then
  Begin
    CPumpH := PPompeH / 10.0;
    If CRun > CPumpH Then CPumpH := CRun;
    PumpW := PPompeW;
    CPumpKWh := PumpW * CPumpH / 1000.0;
    If PDes = 1 Then CSaltKWh := 150.0 * CPumpH / 1000.0;
  End;
  CLumKWh := 0.0;
  If PLum <> 0 Then CLumKWh := PLumW * (PLumH / 10.0) / 1000.0;
  CTotKWh := CPumpKWh + CSaltKWh + CLumKWh + CHpKWh;
  CDayCost := CTotKWh * PTarif / 10000.0;
  CSeasonDays := SeasonDays;
  CWarmH := 0.0;
  If (PTEau > PTExt) And (CPth > 0.01) Then CWarmH := CVol * 1.163 * (PTEau - PTExt) / 1000.0 / CPth;
  If PToile <> 0 Then CEvap := CArea * 1.5 Else CEvap := CArea * 6.0;
End;

{ ==================================================================== }
{ Entretiens : cibles, echeances, etats, conseils                      }
{ ==================================================================== }

Function ItVisible(I : LongInt) : Boolean;
Begin
  { le sel seulement avec un electrolyseur ; pas de stabilisant avec le
    brome (l'acide cyanurique ne protege que le chlore) }
  ItVisible := ((I <> M_SEL) Or (PDes = 1)) And ((I <> M_STA) Or (PDes <> 2));
End;

Function ItName(I : LongInt) : String;
Begin
  If (I = M_CHL) And (PDes = 2) Then ItName := 'Brome' Else ItName := MName[I];
End;

Function ItLong(I : LongInt) : String;
Begin
  If (I = M_CHL) And (PDes = 2) Then ItLong := 'Brome' Else ItLong := MLong[I];
End;

Function ItLo(I : LongInt) : LongInt;
Begin
  If (I = M_CHL) And (PDes = 2) Then ItLo := 30
  Else If (I = M_DUR) And (PRev <> 1) Then ItLo := 1500
  Else ItLo := MLoT[I];
End;

Function ItHi(I : LongInt) : LongInt;
Begin
  If (I = M_CHL) And (PDes = 2) Then ItHi := 50
  Else If (I = M_DUR) And (PRev <> 1) Then ItHi := 2500
  Else ItHi := MHiT[I];
End;

{ milieu de la cible (x 10) }
Function ItMid(I : LongInt) : LongInt;
Begin
  If I = M_PH Then ItMid := 74
  Else If I = M_CHL Then ItMid := (ItLo(I) + ItHi(I)) Div 2
  Else If I = M_SEL Then ItMid := 32000
  Else ItMid := (ItLo(I) + ItHi(I)) Div 2;
End;

Function ItUnit(I : LongInt) : String;
Begin
  If I = M_PH Then ItUnit := '' Else ItUnit := ' ppm';
End;

{ mesure (x 10) en texte }
Function MeasStr(I, V : LongInt) : String;
Begin
  If MDec[I] = 1 Then MeasStr := FmtFix(V, 1) + ItUnit(I)
  Else MeasStr := Thou(RoundL(V / 10.0)) + ItUnit(I);
End;

Function TargetStr(I : LongInt) : String;
Begin
  If MMeas[I] = 0 Then TargetStr := ''
  Else If MDec[I] = 1 Then TargetStr := FmtFix(ItLo(I), 1) + ' '#133' ' + FmtFix(ItHi(I), 1) + ItUnit(I)
  Else TargetStr := Thou(ItLo(I) Div 10) + ' '#133' ' + Thou(ItHi(I) Div 10) + ItUnit(I);
End;

{ la saison est-elle ouverte le jour N ? (mois et jour seulement) }
Function InSeason(N : LongInt) : Boolean;
Var A, B, C : LongInt;
Begin
  If (POuv = 0) Or (PFer = 0) Then
  Begin
    InSeason := True;
    Exit;
  End;
  A := MDOf(POuv); B := MDOf(PFer); C := MDOf(N);
  If A <= B Then InSeason := (C >= A) And (C <= B)
  Else InSeason := (C >= A) Or (C <= B);
End;

{ prochaine echeance de l'element I }
Function ItDue(I : LongInt) : LongInt;
Var Y, D : LongInt;
Begin
  Y := YearOf(Today);
  If I = M_OUV Then
  Begin
    If POuv = 0 Then
    Begin
      ItDue := 0;
      Exit;
    End;
    D := SameMD(POuv, Y);
    If ((MLast[I] <> 0) And (MLast[I] >= D - 90)) Or ((PFer <> 0) And (Today > SameMD(PFer, Y)) And (SameMD(PFer, Y) > D)) Then
      D := SameMD(POuv, Y + 1);
    ItDue := D;
  End
  Else If I = M_FER Then
  Begin
    If PFer = 0 Then
    Begin
      ItDue := 0;
      Exit;
    End;
    D := SameMD(PFer, Y);
    If (MLast[I] <> 0) And (MLast[I] >= D - 90) Then D := SameMD(PFer, Y + 1);
    ItDue := D;
  End
  Else If MLast[I] = 0 Then ItDue := Today
  Else ItDue := MLast[I] + MaxI(1, MFreq[I]);
End;

Function MeasBad(I : LongInt) : Boolean;
Begin
  MeasBad := (MMeas[I] <> 0) And (MVal[I] >= 0) And ((MVal[I] < ItLo(I)) Or (MVal[I] > ItHi(I)));
End;

Function ItState(I : LongInt) : LongInt;
Var D : LongInt;
Begin
  If Not ItVisible(I) Then
  Begin
    ItState := S_NA;
    Exit;
  End;
  If (I < M_OUV) And Not InSeason(Today) Then
  Begin
    ItState := S_NA;
    Exit;
  End;
  D := ItDue(I);
  If D = 0 Then ItState := S_NA
  Else If D < Today Then ItState := S_LATE
  Else If MeasBad(I) Then ItState := S_BAD
  Else If D <= Today + 1 Then ItState := S_SOON
  Else ItState := S_OK;
End;

Function GroupState(G : LongInt; Var Late : LongInt) : LongInt;
Var I, S, W : LongInt;
Begin
  W := S_NA; Late := 0;
  For I := 0 To NM - 1 Do
    If (MGroup[I] = G) And ItVisible(I) Then
    Begin
      S := ItState(I);
      If S = S_LATE Then Inc(Late);
      If S > W Then W := S;
    End;
  GroupState := W;
End;

{ "aujourd'hui", "demain", "dans 3 j", "en retard de 2 j" }
Function DueText(I : LongInt) : String;
Var D, N : LongInt;
Begin
  D := ItDue(I);
  N := D - Today;
  If D = 0 Then DueText := '(date '#133' fixer)'
  Else If (I < M_OUV) And Not InSeason(Today) Then DueText := 'hors saison'
  Else If N = 0 Then DueText := 'aujourd''hui'
  Else If N = 1 Then DueText := 'demain'
  Else If N > 1 Then DueText := 'dans ' + IStr(N) + ' j'
  Else DueText := 'en retard de ' + IStr(-N) + ' j';
End;

Function Verdict(I : LongInt) : String;
Begin
  If MVal[I] < 0 Then Verdict := ''
  Else If MVal[I] < ItLo(I) Then Verdict := 'trop bas'
  Else If MVal[I] > ItHi(I) Then Verdict := 'trop '#130'lev'#130
  Else Verdict := 'correct';
End;

Function Grams(G : Real) : String;
Begin
  If G >= 10000.0 Then Grams := FmtR(G / 1000.0, 0) + ' kg'
  Else If G >= 1000.0 Then Grams := FmtR(G / 1000.0, 1) + ' kg'
  Else Grams := FmtR(G, 0) + ' g';
End;

Function Liters(Ml : Real) : String;
Begin
  If Ml >= 1000.0 Then Liters := FmtR(Ml / 1000.0, 1) + ' L' Else Liters := FmtR(Ml, 0) + ' mL';
End;

{ conseil de correction d'apres la derniere mesure, et quantite
  theorique de produit (estimation) ; '' si rien a corriger }
Function Correction(I : LongInt) : String;
Var Vm, D, F : Real; S : String;
Begin
  S := '';
  Vm := CVol / 1000.0;
  If (MMeas[I] <> 0) And (MVal[I] >= 0) Then
  Begin
    If MVal[I] < ItLo(I) Then
    Begin
      D := (ItMid(I) - MVal[I]) / 10.0;
      Case I Of
        M_CHL :
          If PDes = 2 Then S := 'Ajouter des pastilles de brome au brominateur (environ ' +
                                Grams(D * Vm / 0.6) + ' de brome '#133' 60 %).'
          Else If PDes = 1 Then S := 'Augmenter la production de l'''#130'lectrolyseur ou ajouter ' +
                                     Grams(D * Vm / 0.65) + ' d''hypochlorite de calcium 65 %.'
          Else S := 'Ajouter environ ' + Grams(D * Vm / 0.65) + ' d''hypochlorite de calcium 65 % (ou ' +
                    Liters(D * Vm / 0.12) + ' de chlore liquide 12 %).';
        M_PH : S := 'Ajouter environ ' + Grams(D / 0.1 * 2.3 * Vm) + ' de carbonate de sodium (pH plus).';
        M_ALC : S := 'Ajouter environ ' + Grams(1.8 * D * Vm) + ' de bicarbonate de sodium.';
        M_DUR : S := 'Ajouter environ ' + Grams(1.5 * D * Vm) + ' de chlorure de calcium.';
        M_STA : S := 'Ajouter environ ' + Grams(1.0 * D * Vm) + ' d''acide cyanurique (stabilisant).';
        M_SEL : S := 'Ajouter environ ' + Grams(1.0 * D * Vm) + ' de sel pour piscine (moteur arr'#136't'#130').';
      End;
    End
    Else If MVal[I] > ItHi(I) Then
    Begin
      D := (MVal[I] - ItMid(I)) / 10.0;
      F := 1.0 - ItMid(I) / MaxR(1.0, MVal[I] * 1.0);
      Case I Of
        M_CHL : S := 'Ne plus ajouter de produit : laisser baisser (soleil, toile retir'#130'e). ' +
                     'Baignade d'#130'conseill'#130'e au-dessus de 5 ppm.';
        M_PH : S := 'Ajouter environ ' + Grams(D / 0.1 * 4.5 * Vm) + ' de bisulfate de sodium (pH moins).';
        M_ALC : S := 'Ajouter environ ' + Grams(2.5 * D * Vm) + ' de bisulfate de sodium, en plusieurs fois.';
        M_DUR, M_STA, M_SEL :
          S := 'Remplacer environ ' + FmtR(F * 100.0, 0) + ' % de l''eau (' + Thou(RoundL(F * CVol)) + ' L).';
      End;
    End;
  End;
  Correction := S;
End;

{ ce qu'il faut faire (conseil general) }
Function Advice(I : LongInt) : String;
Var Vm : Real;
Begin
  Vm := CVol / 1000.0;
  Case I Of
    M_CHL :
      If PDes = 2 Then Advice := 'Mesurer le brome (bandelette ou trousse) ; garder le brominateur garni.'
      Else If PDes = 1 Then Advice := 'Mesurer le chlore libre ; r'#130'gler la production de l'''#130'lectrolyseur.'
      Else Advice := 'Mesurer le chlore libre (bandelette ou trousse DPD) ; garder le chlorinateur garni.';
    M_PH : Advice := 'Mesurer le pH : '#133' corriger avant le chlore, qui agit mal hors de 7,2 '#133' 7,6.';
    M_ALC : Advice := 'L''alcalinit'#130' stabilise le pH : la corriger en premier.';
    M_DUR : Advice := 'Une eau trop douce attaque le rev'#136'tement ; trop dure, elle entartre.';
    M_STA : Advice := 'Le stabilisant prot'#138'ge le chlore du soleil ; trop, il le rend inefficace.';
    M_SEL : Advice := 'Mesurer le taux de sel (bandelette ou affichage de l'''#130'lectrolyseur).';
    M_CHO :
      If PDes = 1 Then Advice := 'Super-chloration de l'''#130'lectrolyseur ou choc sans chlore (le soir).'
      Else Advice := 'Choc d''environ 10 ppm le soir : ' + Grams(10.0 * Vm / 0.65) +
                     ' d''hypochlorite de calcium 65 %.';
    M_ALG : Advice := 'Algicide pr'#130'ventif : environ ' + Liters(5.0 * Vm) + ' (50 mL par 10 m3, voir l'''#130'tiquette).';
    M_ECU : Advice := 'Vider le panier de l'''#130'cumoire et le pr'#130'filtre de la pompe (moteur arr'#136't'#130').';
    M_FIL :
      Case PFilt Of
        1 : Advice := 'Rincer la cartouche au jet ; la tremper dans un d'#130'graissant une fois par saison.';
        2 : Advice := 'Lavage '#133' contre-courant, puis remettre la poudre de diatom'#130'es.';
      Else
        Advice := 'Lavage '#133' contre-courant (2 '#133' 3 min) et rin'#135'age (30 s) quand la pression monte de 8 '#133' 10 lb/po2.';
      End;
    M_ASP : Advice := 'Passer l''aspirateur au fond, filtration en marche (vanne sur Filtration ou '#144'gout).';
    M_BRO : Advice := 'Brosser les parois, les marches et la ligne d''eau vers le drain.';
    M_NIV : Advice := 'Garder l''eau au milieu de l''ouverture de l'''#130'cumoire ; '#130'vaporation estim'#130'e : ' +
                      Thou(RoundL(CEvap)) + ' L par jour.';
    M_LIG : Advice := 'Nettoyer la ligne d''eau avec un nettoyant non moussant pour piscine.';
    M_OUV : Advice := 'Retirer la toile d''hiver, remettre l''eau '#133' niveau, remonter pompe et filtre, choc et analyse compl'#138'te.';
    M_FER : Advice := #144'quilibrer l''eau, choc, baisser le niveau, purger les tuyaux, hivernage et toile d''hiver.';
  Else
    Advice := '';
  End;
End;

Function FreqText(I : LongInt) : String;
Begin
  If I >= M_OUV Then FreqText := 'chaque ann'#130'e'
  Else If MFreq[I] = 1 Then FreqText := 'chaque jour'
  Else If MFreq[I] = 7 Then FreqText := 'chaque semaine'
  Else FreqText := 'tous les ' + IStr(MFreq[I]) + ' jours';
End;

{ noter un entretien fait le jour D }
Procedure MarkDone(I, D : LongInt);
Begin
  MLast[I] := D;
  JAdd(DShort(D) + ' ' + ItLong(I) + ' : fait');
  Dirty := 1;
End;

Procedure SetMeasure(I, V, D : LongInt);
Begin
  MVal[I] := V; MValD[I] := D;
  If D > MLast[I] Then MLast[I] := D;
  JAdd(DShort(D) + ' ' + ItLong(I) + ' : ' + MeasStr(I, V) + ' (' + Verdict(I) + ')');
  Dirty := 1;
End;

{ ==================================================================== }
{ Fichier .PSC (texte, sections et lignes Cle=Valeur)                   }
{ ==================================================================== }

Procedure BAdd(S : String);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do
    If BufLen < BUFSZ - 2 Then
    Begin
      If (S[K] = #13) Or (S[K] = #10) Then Buf[BufLen] := 32 Else Buf[BufLen] := Ord(S[K]);
      Inc(BufLen);
    End;
  If BufLen < BUFSZ - 2 Then
  Begin
    Buf[BufLen] := 13; Buf[BufLen + 1] := 10;
    BufLen := BufLen + 2;
  End;
End;

Procedure KV(K, V : String);
Begin
  BAdd(K + '=' + V);
End;

Procedure KI(K : String; V : LongInt);
Begin
  BAdd(K + '=' + IStr(V));
End;

Procedure BuildFile;
Var I : LongInt;
Begin
  BufLen := 0;
  BAdd('; Piscine (OS2-Zero) - fiche de piscine');
  BAdd('[Piscine]');
  KI('Version', 1);
  KV('Nom', PNom);
  KI('Type', PType); KI('Forme', PForme); KI('Revetement', PRev); KI('Unites', PUnit);
  KI('Diametre', PDiam); KI('Longueur', PLong_); KI('Largeur', PLarg);
  KI('BrasLargeur', PBrasA); KI('BrasLongueur', PBrasB);
  KI('Profondeur', PProf); KI('FondIncline', PPente); KI('ProfondeurMax', PPMax);
  BAdd('[Eau]');
  KI('TempExt', PTExt); KI('TempEau', PTEau); KI('Exposition', PSun); KI('Toile', PToile);
  KI('Desinfection', PDes);
  BAdd('[Equipement]');
  KI('Pompe', PPompe); KI('PompeW', PPompeW); KI('PompeHeures', PPompeH); KI('Filtre', PFilt);
  KI('Thermopompe', PThermo); KI('ThermoBTU', PThermoBTU); KI('ThermoCOP', PThermoCOP);
  KI('Eclairage', PLum); KI('EclairageW', PLumW); KI('EclairageHeures', PLumH);
  BAdd('[Electricite]');
  KI('Tarif', PTarif);
  BAdd('[Saison]');
  KV('Ouverture', DIso(POuv)); KV('Fermeture', DIso(PFer));
  BAdd('[Affichage]');
  KI('Cotes', ShowDims); KI('Grille', ShowGrid); KI('Equipement', ShowEquip); KI('Nord', ShowNorth);
  BAdd('[Entretien]');
  For I := 0 To NM - 1 Do
    KV(MCode[I], DIso(MLast[I]) + '|' + DIso(MValD[I]) + '|' + IStr(MVal[I]) + '|' + IStr(MFreq[I]));
  BAdd('[Journal]');
  For I := 0 To NJ - 1 Do KV('Ligne', JTxt[I]);
End;

Var
  PSec : LongInt;

Function IntOf(S : String) : LongInt;
Var V : LongInt;
Begin
  If ValI(S, V) Then IntOf := V Else IntOf := 0;
End;

{ champ N (0..) d'une valeur separee par | }
Function Field(S : String; N : LongInt) : String;
Var K : LongInt;
Begin
  For K := 1 To N Do
    If Pos('|', S) > 0 Then Delete(S, 1, Pos('|', S)) Else S := '';
  If Pos('|', S) > 0 Then S := Copy(S, 1, Pos('|', S) - 1);
  Field := S;
End;

Procedure ParseKV(K, V : String);
Var N, I : LongInt;
Begin
  K := UpStr(Trim(K));
  N := IntOf(V);
  Case PSec Of
    1 :
      If K = 'NOM' Then PNom := Copy(V, 1, 40)
      Else If K = 'TYPE' Then PType := Clip(N, 0, NTYPE - 1)
      Else If K = 'FORME' Then PForme := Clip(N, 0, NFORME - 1)
      Else If K = 'REVETEMENT' Then PRev := Clip(N, 0, NREV - 1)
      Else If K = 'UNITES' Then PUnit := Clip(N, 0, 1)
      Else If K = 'DIAMETRE' Then PDiam := Clip(N, 600, 30000)
      Else If K = 'LONGUEUR' Then PLong_ := Clip(N, 600, 40000)
      Else If K = 'LARGEUR' Then PLarg := Clip(N, 600, 30000)
      Else If K = 'BRASLARGEUR' Then PBrasA := Clip(N, 300, 30000)
      Else If K = 'BRASLONGUEUR' Then PBrasB := Clip(N, 300, 30000)
      Else If K = 'PROFONDEUR' Then PProf := Clip(N, 300, 5000)
      Else If K = 'FONDINCLINE' Then PPente := Clip(N, 0, 1)
      Else If K = 'PROFONDEURMAX' Then PPMax := Clip(N, 300, 6000);
    2 :
      If K = 'TEMPEXT' Then PTExt := Clip(N, -40, 50)
      Else If K = 'TEMPEAU' Then PTEau := Clip(N, 0, 40)
      Else If K = 'EXPOSITION' Then PSun := Clip(N, 0, NSUN - 1)
      Else If K = 'TOILE' Then PToile := Clip(N, 0, 1)
      Else If K = 'DESINFECTION' Then PDes := Clip(N, 0, NDES - 1);
    3 :
      If K = 'POMPE' Then PPompe := Clip(N, 0, 1)
      Else If K = 'POMPEW' Then PPompeW := Clip(N, 0, 10000)
      Else If K = 'POMPEHEURES' Then PPompeH := Clip(N, 0, 240)
      Else If K = 'FILTRE' Then PFilt := Clip(N, 0, NFILT - 1)
      Else If K = 'THERMOPOMPE' Then PThermo := Clip(N, 0, 1)
      Else If K = 'THERMOBTU' Then PThermoBTU := Clip(N, 0, 1000000)
      Else If K = 'THERMOCOP' Then PThermoCOP := Clip(N, 10, 150)
      Else If K = 'ECLAIRAGE' Then PLum := Clip(N, 0, 1)
      Else If K = 'ECLAIRAGEW' Then PLumW := Clip(N, 0, 5000)
      Else If K = 'ECLAIRAGEHEURES' Then PLumH := Clip(N, 0, 240);
    4 :
      If K = 'TARIF' Then PTarif := Clip(N, 0, 100000);
    5 :
      If K = 'OUVERTURE' Then POuv := DateOf(V)
      Else If K = 'FERMETURE' Then PFer := DateOf(V);
    6 :
      If K = 'COTES' Then ShowDims := Clip(N, 0, 1)
      Else If K = 'GRILLE' Then ShowGrid := Clip(N, 0, 1)
      Else If K = 'EQUIPEMENT' Then ShowEquip := Clip(N, 0, 1)
      Else If K = 'NORD' Then ShowNorth := Clip(N, 0, 1);
    7 :
      For I := 0 To NM - 1 Do
        If K = MCode[I] Then
        Begin
          MLast[I] := DateOf(Field(V, 0));
          MValD[I] := DateOf(Field(V, 1));
          If Trim(Field(V, 2)) = '' Then MVal[I] := -1 Else MVal[I] := Clip(IntOf(Field(V, 2)), -1, 1000000);
          N := IntOf(Field(V, 3));
          If N > 0 Then MFreq[I] := Clip(N, 1, 365);
        End;
    8 :
      If K = 'LIGNE' Then JAdd(V);
  End;
End;

Procedure ParseFile;
Var P, E, J : LongInt; S, T : String;
Begin
  NewPool;
  PSec := 0;
  P := 0;
  While P < BufLen Do
  Begin
    E := P;
    While (E < BufLen) And (Buf[E] <> 10) And (Buf[E] <> 13) Do Inc(E);
    S := '';
    For J := P To E - 1 Do
      If Length(S) < 255 Then S := S + Chr(Buf[J]);
    While (E < BufLen) And ((Buf[E] = 10) Or (Buf[E] = 13)) Do Inc(E);
    P := E;
    S := Trim(S);
    If (S = '') Or (S[1] = ';') Then Continue;
    If (S[1] = '[') And (S[Length(S)] = ']') Then
    Begin
      T := UpStr(Copy(S, 2, Length(S) - 2));
      If T = 'PISCINE' Then PSec := 1
      Else If T = 'EAU' Then PSec := 2
      Else If T = 'EQUIPEMENT' Then PSec := 3
      Else If T = 'ELECTRICITE' Then PSec := 4
      Else If T = 'SAISON' Then PSec := 5
      Else If T = 'AFFICHAGE' Then PSec := 6
      Else If T = 'ENTRETIEN' Then PSec := 7
      Else If T = 'JOURNAL' Then PSec := 8
      Else PSec := 0;
    End
    Else
    Begin
      J := Pos('=', S);
      If J > 0 Then ParseKV(Copy(S, 1, J - 1), Copy(S, J + 1, 255));
    End;
  End;
  Dirty := 0;
End;

{ lire un fichier entier dans Buf ; -1 : absent }
Function ReadFile(Path : String) : LongInt;
Var H, Act, Rd, Rc : LongInt;
Begin
  BufLen := 0; H := 0; Act := 0;
  Rc := DosOpen(Z(Path), LongInt(@H), LongInt(@Act), 0, 0, $01, $40, 0);
  If Rc <> 0 Then
  Begin
    ReadFile := -1;
    Exit;
  End;
  Rd := 0;
  Rc := DosRead(H, LongInt(@Buf), BUFSZ, LongInt(@Rd));
  Dummy := DosClose(H);
  If Rc = 0 Then BufLen := Rd;
  ReadFile := Rc;
End;

Function WriteFile(Path : String; A, Len : LongInt) : LongInt;
Var H, Act, Wr, Rc : LongInt;
Begin
  H := 0; Act := 0;
  Rc := DosOpen(Z(Path), LongInt(@H), LongInt(@Act), Len, 0, $12, $41, 0);
  If Rc = 0 Then
  Begin
    Wr := 0;
    If Len > 0 Then Rc := DosWrite(H, A, Len, LongInt(@Wr));
    If (Rc = 0) And (Wr <> Len) Then Rc := 112;
    Dummy := DosClose(H);
  End;
  WriteFile := Rc;
End;

Function BaseName(P : String) : String;
Var K : LongInt;
Begin
  K := Length(P);
  While (K > 0) And (P[K] <> '\') And (P[K] <> ':') Do Dec(K);
  BaseName := Copy(P, K + 1, 255);
End;

{ enregistrer ; sur refus, essayer D:\ }
Function SavePool : LongInt;
Var Rc : LongInt; Alt : String;
Begin
  BuildFile;
  Rc := WriteFile(FilePath, LongInt(@Buf), BufLen);
  Alt := 'D:\' + BaseName(FilePath);
  If (Rc <> 0) And (UpStr(FilePath) <> UpStr(Alt)) Then
  Begin
    Rc := WriteFile(Alt, LongInt(@Buf), BufLen);
    If Rc = 0 Then FilePath := Alt;
  End;
  If Rc = 0 Then Dirty := 0;
  SavePool := Rc;
End;

Function LoadPool(Path : String) : LongInt;
Var Rc : LongInt;
Begin
  Rc := ReadFile(Path);
  If Rc = 0 Then
  Begin
    ParseFile;
    FilePath := Path;
  End;
  LoadPool := Rc;
End;

{ ==================================================================== }
{ Image de la vue aerienne (8 bits, palette de 16 couleurs)              }
{ ==================================================================== }

Procedure SetL(O, V : LongInt);
Begin
  Bmi[O] := V And 255; Bmi[O + 1] := (V Shr 8) And 255;
  Bmi[O + 2] := (V Shr 16) And 255; Bmi[O + 3] := (V Shr 24) And 255;
End;

Procedure InitBmi;
Var K : LongInt;
Begin
  For K := 0 To SizeOf(Bmi) - 1 Do Bmi[K] := 0;
  SetL(0, 16); SetL(4, ImgW); SetL(8, ImgH);
  Bmi[12] := 1; Bmi[13] := 0; Bmi[14] := 8; Bmi[15] := 0;
  For K := 0 To 15 Do
  Begin
    Bmi[16 + K * 4] := PalRGB[K] And 255;
    Bmi[17 + K * 4] := (PalRGB[K] Shr 8) And 255;
    Bmi[18 + K * 4] := (PalRGB[K] Shr 16) And 255;
  End;
End;

Procedure PPix(X, Y, C : LongInt);
Begin
  If (X >= 0) And (X < ImgW) And (Y >= 0) And (Y < ImgH) Then Fb[(ImgH - 1 - Y) * ImgW + X] := C;
End;

Function GPix(X, Y : LongInt) : LongInt;
Begin
  If (X >= 0) And (X < ImgW) And (Y >= 0) And (Y < ImgH) Then GPix := Fb[(ImgH - 1 - Y) * ImgW + X]
  Else GPix := -1;
End;

Procedure BRect(X1, Y1, X2, Y2, C : LongInt);
Var X, Y : LongInt;
Begin
  If X1 < 0 Then X1 := 0;
  If Y1 < 0 Then Y1 := 0;
  If X2 > ImgW - 1 Then X2 := ImgW - 1;
  If Y2 > ImgH - 1 Then Y2 := ImgH - 1;
  For Y := Y1 To Y2 Do
    For X := X1 To X2 Do Fb[(ImgH - 1 - Y) * ImgW + X] := C;
End;

Procedure BLine(X1, Y1, X2, Y2, C : LongInt);
Var Dx, Dy, Sx, Sy, E, E2 : LongInt;
Begin
  Dx := Abs(X2 - X1); Dy := -Abs(Y2 - Y1);
  If X1 < X2 Then Sx := 1 Else Sx := -1;
  If Y1 < Y2 Then Sy := 1 Else Sy := -1;
  E := Dx + Dy;
  While True Do
  Begin
    PPix(X1, Y1, C);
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

{ ligne epaisse de 2 points }
Procedure BLine2(X1, Y1, X2, Y2, C : LongInt);
Begin
  BLine(X1, Y1, X2, Y2, C);
  If Abs(X2 - X1) >= Abs(Y2 - Y1) Then BLine(X1, Y1 + 1, X2, Y2 + 1, C) Else BLine(X1 + 1, Y1, X2 + 1, Y2, C);
End;

Procedure BBox(X1, Y1, X2, Y2, C : LongInt);
Begin
  BLine(X1, Y1, X2, Y1, C); BLine(X2, Y1, X2, Y2, C);
  BLine(X2, Y2, X1, Y2, C); BLine(X1, Y2, X1, Y1, C);
End;

Procedure BDisc(Cx, Cy, R, C : LongInt);
Var Dy, W : LongInt;
Begin
  For Dy := -R To R Do
  Begin
    W := 0;
    While (W + 1) * (W + 1) + Dy * Dy <= R * R + R Do Inc(W);
    BLine(Cx - W, Cy + Dy, Cx + W, Cy + Dy, C);
  End;
End;

Procedure BCircle(Cx, Cy, R, C : LongInt);
Var Dy, W, Wp : LongInt;
Begin
  Wp := -1;
  For Dy := -R To R Do
  Begin
    W := 0;
    While (W + 1) * (W + 1) + Dy * Dy <= R * R + R Do Inc(W);
    PPix(Cx - W, Cy + Dy, C); PPix(Cx + W, Cy + Dy, C);
    If (Wp >= 0) And (Abs(W - Wp) > 1) Then
    Begin
      BLine(Cx - W, Cy + Dy, Cx - Wp, Cy + Dy, C);
      BLine(Cx + W, Cy + Dy, Cx + Wp, Cy + Dy, C);
    End;
    Wp := W;
  End;
End;

{ coordonnees : mm de la piscine -> points de l'image }
Function PxX(U : Real) : LongInt;
Begin
  PxX := FloorL(VOx + U * VS);
End;

Function PxY(V : Real) : LongInt;
Begin
  PxY := FloorL(VOy + V * VS);
End;

Function MmLen(Mm : Real) : LongInt;
Begin
  MmLen := RoundL(Mm * VS);
End;

{ bord haut (bas si Bottom) de la forme a l'abscisse U (mm) ; -1 : aucun }
Function EdgeV(U : Real; Bottom : Boolean) : Real;
Var K : LongInt; V : Real;
Begin
  EdgeV := -1.0;
  For K := 0 To 400 Do
  Begin
    If Bottom Then V := BoxW - K * BoxW / 400.0 Else V := K * BoxW / 400.0;
    If InShape(U, V, 0.0) Then
    Begin
      EdgeV := V;
      Exit;
    End;
  End;
End;

Function EdgeU(V : Real) : Real;
Var K : LongInt; U : Real;
Begin
  EdgeU := -1.0;
  For K := 0 To 400 Do
  Begin
    U := K * BoxL / 400.0;
    If InShape(U, V, 0.0) Then
    Begin
      EdgeU := U;
      Exit;
    End;
  End;
End;

{ couleur de l'eau : profondeur (teinte tramee) et reflets }
Function WaterColor(X, Y : LongInt; U, V : Real) : LongInt;
Var D, Q, W, T, R : Real; B, F : LongInt;
Begin
  D := PProf;
  If (PPente <> 0) And (PPMax > PProf) Then
  Begin
    If (PForme = F_RONDE) Or ((PType = T_HORSTERRE) And (PForme = F_OVALE)) Then
    Begin
      { fond en cuvette : plus profond au centre }
      R := Sqrt(Sqr(U - BoxL / 2.0) + Sqr(V - BoxW / 2.0)) / MaxR(1.0, BoxW / 2.0);
      If R < 0.3 Then T := 1.0 Else If R > 0.8 Then T := 0.0 Else T := (0.8 - R) / 0.5;
    End
    Else
    Begin
      T := U / MaxR(1.0, BoxL * 1.0);
      If T < 0.4 Then T := 0.0 Else If T > 0.7 Then T := 1.0 Else T := (T - 0.4) / 0.3;
    End;
    D := PProf + (PPMax - PProf) * T;
  End;
  Q := 0.15 + (D - 700.0) / 1700.0 * 1.85;
  If Q < 0.0 Then Q := 0.0;
  If Q > 1.99 Then Q := 1.99;
  W := Sin(U * 0.0045 + 2.0 * Sin(V * 0.0021)) + 0.6 * Sin(V * 0.0063 - U * 0.0017);
  If W > 1.38 Then
  Begin
    If Q < 0.9 Then WaterColor := K_WHITE Else WaterColor := K_CYAN;
    Exit;
  End;
  B := TruncL(Q);
  F := TruncL((Q - B) * 16.0);
  If F > Bayer[(Y And 3) * 4 + (X And 3)] Then Inc(B);
  If B > 2 Then B := 2;
  WaterColor := ShadeC[B];
End;

{ gazon : vert fonce mouchete }
Function GrassColor(X, Y : LongInt) : LongInt;
Begin
  If ((X * 7 + Y * 13) Mod 17 = 0) Or ((X * 3 + Y * 5) Mod 29 = 0) Then GrassColor := K_GREEN
  Else GrassColor := K_DGREEN;
End;

{ terrasse : dalles grises (creusee) ou planches de bois (semi-creusee) }
Function DeckColor(X, Y : LongInt; U, V : Real) : LongInt;
Var Px : Real;
Begin
  Px := 1.0 / MaxR(VS, 0.0001);
  If PType = T_SEMI Then
  Begin
    If FloorL(V / 150.0) <> FloorL((V + Px) / 150.0) Then DeckColor := K_BLACK
    Else If ((FloorL(V / 150.0) * 7 + X Div 23) Mod 9 = 0) And (X Mod 23 = 0) Then DeckColor := K_BLACK
    Else DeckColor := K_BROWN;
  End
  Else
  Begin
    If (FloorL(U / 600.0) <> FloorL((U + Px) / 600.0)) Or (FloorL(V / 600.0) <> FloorL((V + Px) / 600.0)) Then
      DeckColor := K_DGRAY
    Else DeckColor := K_PGRAY;
  End;
End;

{ echelle : deux montants et des barreaux, du point (U, V0 - Out) au
  point (U, V0 + Inn), largeur 500 mm }
Procedure DrawLadder(U, V0, Out, Inn : Real);
Var X1, X2, Y1, Y2, Y, N, K : LongInt;
Begin
  X1 := PxX(U - 250.0); X2 := PxX(U + 250.0);
  If X2 - X1 < 3 Then X2 := X1 + 3;
  Y1 := PxY(V0 - Out); Y2 := PxY(V0 + Inn);
  N := MaxI(2, RoundL((Out + Inn) / 260.0));
  For K := 1 To N - 1 Do
  Begin
    Y := Y1 + (Y2 - Y1) * K Div N;
    BLine(X1, Y, X2, Y, K_WHITE);
  End;
  BLine(X1, Y1, X1, Y2, K_PGRAY); BLine(X2, Y1, X2, Y2, K_PGRAY);
  BLine(X1 - 1, Y1, X1 - 1, Y2, K_DGRAY); BLine(X2 + 1, Y1, X2 + 1, Y2, K_DGRAY);
End;

{ tuyau (2 points) seulement sur le gazon : il passe sous la terrasse }
Procedure Pipe(X1, Y1, X2, Y2 : LongInt);
Var Dx, Dy, Sx, Sy, E, E2, C, K : LongInt;
Begin
  Dx := Abs(X2 - X1); Dy := -Abs(Y2 - Y1);
  If X1 < X2 Then Sx := 1 Else Sx := -1;
  If Y1 < Y2 Then Sy := 1 Else Sy := -1;
  E := Dx + Dy;
  While True Do
  Begin
    For K := 0 To 1 Do
    Begin
      If Dx >= -Dy Then C := GPix(X1, Y1 + K) Else C := GPix(X1 + K, Y1);
      If (C = K_DGREEN) Or (C = K_GREEN) Then
      Begin
        If K = 0 Then C := K_PGRAY Else C := K_DGRAY;
        If Dx >= -Dy Then PPix(X1, Y1 + K, C) Else PPix(X1 + K, Y1, C);
      End;
    End;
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

Var
  EqY, EqPumpX, EqFiltX, EqHpX, SkimX, SkimY, RetX, RetY : LongInt;

Procedure RenderView;
Var X, Y, X1, X2, Y1, Y2, C, K, N, Ml, Mr, Mt, Mb, AvW, AvH, Cop, R, G, Ex, Ey : LongInt;
    U, V, Px, Dk, Cp, Tl, Tw, E, Gs, A : Real; InW : Boolean;
Begin
  ImgOk := 0;
  If (ImgW < 32) Or (ImgH < 32) Then Exit;
  InitBmi;
  ComputeBox;
  Case PType Of
    T_CREUSEE :
      Begin
        Dk := 1000.0; Cp := 300.0;
      End;
    T_SEMI :
      Begin
        Dk := 1100.0; Cp := 250.0;
      End;
  Else
    Dk := 0.0; Cp := 250.0;
  End;
  MDeck := RoundL(Dk + Cp);
  Ml := 14; Mr := 14; Mt := 26; Mb := 12;
  If ShowDims <> 0 Then
  Begin
    Ml := 30; Mt := 30;
  End;
  If ShowEquip <> 0 Then Mb := Mb + 52;
  AvW := ImgW - Ml - Mr; AvH := ImgH - Mt - Mb;
  If AvH < 40 Then
  Begin
    Mb := 12; AvH := ImgH - Mt - Mb;
  End;
  If (AvW < 20) Or (AvH < 20) Then
  Begin
    Ml := 4; Mr := 4; Mt := 4; Mb := 4;
    AvW := ImgW - 8; AvH := ImgH - 8;
  End;
  Tl := BoxL + 2.0 * MDeck; Tw := BoxW + 2.0 * MDeck;
  VS := MinR(AvW / Tl, AvH / Tw);
  If VS <= 0.0001 Then VS := 0.0001;
  VOx := Ml + (AvW - Tl * VS) / 2.0 + MDeck * VS;
  VOy := Mt + (AvH - Tw * VS) / 2.0 + MDeck * VS;
  Px := 1.0 / VS;
  { gazon }
  For Y := 0 To ImgH - 1 Do
    For X := 0 To ImgW - 1 Do Fb[(ImgH - 1 - Y) * ImgW + X] := GrassColor(X, Y);
  { terrasse, margelle et eau }
  X1 := MaxI(0, PxX(-MDeck) - 1); X2 := MinI(ImgW - 1, PxX(BoxL + MDeck) + 1);
  Y1 := MaxI(0, PxY(-MDeck) - 1); Y2 := MinI(ImgH - 1, PxY(BoxW + MDeck) + 1);
  For Y := Y1 To Y2 Do
  Begin
    V := (Y + 0.5 - VOy) / VS;
    For X := X1 To X2 Do
    Begin
      U := (X + 0.5 - VOx) / VS;
      C := -1;
      If InShape(U, V, 0.0) Then
      Begin
        C := WaterColor(X, Y, U, V);
        { ligne d'eau (carreaux) d'une piscine creusee }
        If (PType <> T_HORSTERRE) And Not InShape(U, V, -MaxR(150.0, 1.2 * Px)) Then C := K_DCYAN;
      End
      Else If InShape(U, V, Cp) Then
      Begin
        If PType = T_HORSTERRE Then
        Begin
          If InShape(U, V, Cp - MaxR(60.0, 1.0 * Px)) Then C := K_WHITE Else C := K_DGRAY;
        End
        Else If ((X + Y) Mod 7 = 0) Then C := K_PGRAY
        Else C := K_WHITE;
      End
      Else If (Dk > 0.0) And InShape(U, V, Cp + Dk) Then C := DeckColor(X, Y, U, V);
      If C >= 0 Then Fb[(ImgH - 1 - Y) * ImgW + X] := C;
    End;
  End;
  { marches (creusee, semi-creusee) a l'extremite peu profonde }
  If PType <> T_HORSTERRE Then
  Begin
    A := BoxW * 0.5;
    If PForme = F_L Then A := PLarg * 0.5;
    For K := 0 To 2 Do
    Begin
      X1 := PxX(K * 300.0); X2 := PxX((K + 1) * 300.0) - 1;
      Y1 := PxY(A - BoxW * 0.2); Y2 := PxY(A + BoxW * 0.2);
      If PForme = F_U Then
      Begin
        Y1 := PxY(PLarg - PBrasA * 0.9); Y2 := PxY(PLarg);
        X1 := PxX(BoxL / 2.0 - 900.0 + K * 600.0); X2 := PxX(BoxL / 2.0 - 300.0 + K * 600.0) - 1;
      End;
      For Y := Y1 To Y2 Do
        For X := X1 To X2 Do
        Begin
          U := (X + 0.5 - VOx) / VS; V := (Y + 0.5 - VOy) / VS;
          If InShape(U, V, -MaxR(150.0, 1.2 * Px)) Then
          Begin
            If (X = X2) Or (Y = Y1) Or (Y = Y2) Then PPix(X, Y, K_WHITE) Else PPix(X, Y, K_PGRAY);
          End;
        End;
    End;
  End;
  { toile solaire a demi tiree et son enrouleur }
  If PToile <> 0 Then
  Begin
    E := BoxL * 0.55;
    For Y := PxY(0.0) To PxY(BoxW) Do
      For X := PxX(0.0) To PxX(E) Do
      Begin
        U := (X + 0.5 - VOx) / VS; V := (Y + 0.5 - VOy) / VS;
        If InShape(U, V, 0.0) Then
        Begin
          { toile a bulles : sarcelle a points clairs, ourlet blanc }
          If (X >= PxX(E) - 1) Then PPix(X, Y, K_WHITE)
          Else If (X >= PxX(E) - 2) Then PPix(X, Y, K_DGRAY)
          Else If ((Y Mod 4 = 0) And (X Mod 4 = 0)) Or ((Y Mod 4 = 2) And (X Mod 4 = 2)) Then PPix(X, Y, K_CYAN)
          Else PPix(X, Y, K_DCYAN);
        End;
      End;
    X := PxX(-MDeck * 0.55);
    If X < 2 Then X := 2;
    Y1 := PxY(-200.0); Y2 := PxY(BoxW + 200.0);
    BRect(X - 2, Y1, X + 2, Y2, K_PGRAY);
    BLine(X - 2, Y1, X - 2, Y2, K_WHITE);
    BLine(X + 2, Y1, X + 2, Y2, K_DGRAY);
    BRect(X - 3, Y1 - 2, X + 3, Y1, K_BLACK);
    BRect(X - 3, Y2, X + 3, Y2 + 2, K_BLACK);
  End;
  { echelle }
  If PType = T_HORSTERRE Then
  Begin
    U := BoxL * 0.42;
    V := EdgeV(U, False);
    If V >= 0.0 Then DrawLadder(U, V, 900.0, 800.0);
  End
  Else
  Begin
    U := BoxL * 0.9;
    If PForme = F_U Then U := BoxL - PBrasA / 2.0;
    V := EdgeV(U, False);
    If V >= 0.0 Then DrawLadder(U, V, 250.0, 600.0);
  End;
  { ecumoire (bord haut) }
  U := BoxL * 0.72;
  If PForme = F_U Then U := PBrasA / 2.0;
  V := EdgeV(U, False);
  SkimX := PxX(U); SkimY := PxY(V);
  If V >= 0.0 Then
  Begin
    R := MaxI(3, MmLen(200.0));
    BRect(SkimX - R, SkimY - R - 1, SkimX + R, SkimY + R Div 2, K_WHITE);
    BBox(SkimX - R, SkimY - R - 1, SkimX + R, SkimY + R Div 2, K_DGRAY);
    BRect(SkimX - R + 2, SkimY - 1, SkimX + R - 2, SkimY + R Div 2 - 1, K_DGRAY);
  End;
  { buses de retour (bord bas) }
  RetX := -1; RetY := -1;
  For K := 0 To 1 Do
  Begin
    U := BoxL * (0.3 + 0.32 * K);
    If PForme = F_U Then U := BoxL * (0.25 + 0.5 * K);
    V := EdgeV(U, True);
    If V >= 0.0 Then
    Begin
      X := PxX(U); Y := PxY(V);
      R := MaxI(1, MmLen(70.0));
      BDisc(X, Y - 1, R + 1, K_DGRAY);
      PPix(X, Y - 1, K_WHITE);
      If K = 0 Then
      Begin
        RetX := X; RetY := Y;
      End;
    End;
  End;
  { drain de fond (creusee) }
  If PType = T_CREUSEE Then
  Begin
    If PPente <> 0 Then U := BoxL * 0.85 Else U := BoxL * 0.5;
    V := BoxW * 0.5;
    If PForme = F_L Then V := PLarg * 0.5;
    If PForme = F_U Then
    Begin
      U := BoxL * 0.5; V := PLarg - PBrasA * 0.5;
    End;
    If InShape(U, V, 0.0) Then
    Begin
      R := MaxI(2, MmLen(150.0));
      X := PxX(U); Y := PxY(V);
      BRect(X - R, Y - R, X + R, Y + R, K_DGRAY);
      BBox(X - R, Y - R, X + R, Y + R, K_BLACK);
      If R >= 3 Then
      Begin
        BLine(X, Y - R, X, Y + R, K_BLACK); BLine(X - R, Y, X + R, Y, K_BLACK);
      End;
    End;
  End;
  { projecteur }
  If PLum <> 0 Then
  Begin
    U := BoxL * 0.5;
    If PForme = F_U Then U := PBrasA / 2.0;
    V := EdgeV(U, True);
    If V >= 0.0 Then
    Begin
      X := PxX(U); Y := PxY(V) - 2;
      R := MaxI(6, MmLen(900.0));
      For Ey := -R To 0 Do
        For Ex := -R To R Do
          If (Ex * Ex + Ey * Ey <= R * R) And (((X + Ex + Y + Ey) And 1) = 0) Then
          Begin
            C := GPix(X + Ex, Y + Ey);
            If (C = K_BLUE) Or (C = K_DBLUE) Then PPix(X + Ex, Y + Ey, K_CYAN)
            Else If C = K_CYAN Then PPix(X + Ex, Y + Ey, K_WHITE);
          End;
      BDisc(X, Y, 2, K_YELLOW);
    End;
  End;
  { grille (5 pi ou 1 m), en pointilles }
  If ShowGrid <> 0 Then
  Begin
    If PUnit = 0 Then Gs := 1524.0 Else Gs := 1000.0;
    If Gs * VS >= 6.0 Then
    Begin
      N := FloorL((-VOx / VS) / Gs) - 1;
      While N * Gs * VS + VOx < ImgW Do
      Begin
        X := PxX(N * Gs);
        If (X >= 0) And (X < ImgW) Then
          For Y := 0 To ImgH - 1 Do
            If Y Mod 3 = 0 Then
            Begin
              C := GPix(X, Y);
              If C = K_WHITE Then PPix(X, Y, K_DGRAY) Else PPix(X, Y, K_WHITE);
            End;
        Inc(N);
      End;
      N := FloorL((-VOy / VS) / Gs) - 1;
      While N * Gs * VS + VOy < ImgH Do
      Begin
        Y := PxY(N * Gs);
        If (Y >= 0) And (Y < ImgH) Then
          For X := 0 To ImgW - 1 Do
            If X Mod 3 = 0 Then
            Begin
              C := GPix(X, Y);
              If C = K_WHITE Then PPix(X, Y, K_DGRAY) Else PPix(X, Y, K_WHITE);
            End;
        Inc(N);
      End;
    End;
  End;
  { equipement : pompe, filtre, thermopompe et tuyaux }
  EqY := -1;
  If (ShowEquip <> 0) And (Mb >= 52) Then
  Begin
    EqY := ImgH - 50;
    EqPumpX := 26; EqFiltX := 80; EqHpX := 158;
    If ImgW >= 300 Then EqHpX := 170;
    If ImgW < 210 Then
    Begin
      EqFiltX := 66; EqHpX := 110;
    End;
    { tuyaux : ecumoire -> pompe, filtre -> (thermopompe) -> retour }
    G := ImgW - 7;
    If SkimX >= 0 Then
    Begin
      Y := PxY(-MDeck) - 5;
      If Y < 2 Then Y := 2;
      Pipe(SkimX, SkimY, SkimX, Y);
      Pipe(SkimX, Y, G, Y);
      Pipe(G, Y, G, EqY + 12);
      Pipe(G, EqY + 12, EqPumpX + 14, EqY + 12);
    End;
    If PThermo <> 0 Then K := EqHpX Else K := EqFiltX;
    If RetX >= 0 Then
    Begin
      Y := PxY(BoxW + MDeck) + 4;
      If Y > EqY - 4 Then Y := EqY - 4;
      Pipe(K, EqY, K, Y);
      Pipe(K, Y, RetX, Y);
      Pipe(RetX, Y, RetX, RetY);
    End;
    BRect(EqPumpX + 14, EqY + 11, EqFiltX - 12, EqY + 12, K_PGRAY);
    If PThermo <> 0 Then BRect(EqFiltX + 12, EqY + 11, EqHpX - 14, EqY + 12, K_PGRAY);
    { pompe : corps, moteur et voyant }
    BRect(EqPumpX - 14, EqY + 4, EqPumpX + 2, EqY + 20, K_DGRAY);
    BRect(EqPumpX + 2, EqY + 6, EqPumpX + 14, EqY + 18, K_PGRAY);
    BBox(EqPumpX - 14, EqY + 4, EqPumpX + 14, EqY + 20, K_BLACK);
    For K := 0 To 3 Do BLine(EqPumpX - 12, EqY + 7 + K * 3, EqPumpX, EqY + 7 + K * 3, K_BLACK);
    If PPompe <> 0 Then BDisc(EqPumpX + 8, EqY + 12, 2, K_GREEN) Else BDisc(EqPumpX + 8, EqY + 12, 2, K_RED);
    { filtre : cuve et vanne multivoies, vus de dessus }
    BDisc(EqFiltX, EqY + 12, 11, K_PGRAY);
    BCircle(EqFiltX, EqY + 12, 11, K_BLACK);
    If PFilt = 1 Then BDisc(EqFiltX, EqY + 12, 6, K_WHITE)
    Else BDisc(EqFiltX, EqY + 12, 5, K_DGRAY);
    BLine(EqFiltX, EqY + 12, EqFiltX + 7, EqY + 6, K_BLACK);
    { thermopompe : caisson, grille et ventilateur }
    If PThermo <> 0 Then
    Begin
      BRect(EqHpX - 14, EqY - 1, EqHpX + 14, EqY + 25, K_PGRAY);
      BBox(EqHpX - 14, EqY - 1, EqHpX + 14, EqY + 25, K_BLACK);
      BDisc(EqHpX, EqY + 12, 10, K_DGRAY);
      BCircle(EqHpX, EqY + 12, 10, K_BLACK);
      BLine(EqHpX - 9, EqY + 12, EqHpX + 9, EqY + 12, K_BLACK);
      BLine(EqHpX, EqY + 3, EqHpX, EqY + 21, K_BLACK);
      BLine(EqHpX - 6, EqY + 6, EqHpX + 6, EqY + 18, K_PGRAY);
      BLine(EqHpX - 6, EqY + 18, EqHpX + 6, EqY + 6, K_PGRAY);
      BDisc(EqHpX, EqY + 12, 2, K_WHITE);
      If (CRun > 0.0) Then BDisc(EqHpX + 11, EqY + 2, 1, K_GREEN) Else BDisc(EqHpX + 11, EqY + 2, 1, K_RED);
    End;
  End;
  { fleche du nord }
  If ShowNorth <> 0 Then
  Begin
    X := ImgW - 14; Y := 5;
    For K := 0 To 9 Do BLine(X - K Div 2, Y + K, X + K Div 2, Y + K, K_WHITE);
    BLine(X, Y, X - 5, Y + 10, K_BLACK); BLine(X, Y, X + 5, Y + 10, K_BLACK);
    BLine(X - 5, Y + 10, X + 5, Y + 10, K_BLACK);
    { lettre N }
    BLine(X - 3, Y + 21, X - 3, Y + 13, K_WHITE); BLine(X + 3, Y + 21, X + 3, Y + 13, K_WHITE);
    BLine(X - 3, Y + 13, X + 3, Y + 21, K_WHITE);
  End;
  ImgOk := 1;
End;

{ ==================================================================== }
{ Dessin dans la fenetre (coordonnees depuis le haut)                   }
{ ==================================================================== }

Var
  UpdT, UpdB, UpdL, UpdR : LongInt;

Procedure Fill(X1, Yt1, X2, Yt2, C : LongInt);
Var Rc : Array[0..3] Of LongInt;
Begin
  If (X2 <= X1) Or (Yt2 <= Yt1) Then Exit;
  Rc[0] := X1; Rc[1] := CH - Yt2; Rc[2] := X2; Rc[3] := CH - Yt1;
  Dummy := WinFillRect(Hps, LongInt(@Rc), C);
End;

Procedure GLn(X1, Yt1, X2, Yt2, C : LongInt);
Var P : Array[0..1] Of LongInt;
Begin
  Dummy := GpiSetColor(Hps, C);
  P[0] := X1; P[1] := CH - 1 - Yt1;
  Dummy := GpiMove(Hps, LongInt(@P));
  P[0] := X2; P[1] := CH - 1 - Yt2;
  Dummy := GpiLine(Hps, LongInt(@P));
End;

Procedure Box(X1, Yt1, X2, Yt2, C : LongInt);
Begin
  GLn(X1, Yt1, X2, Yt1, C);
  GLn(X2, Yt1, X2, Yt2, C);
  GLn(X2, Yt2, X1, Yt2, C);
  GLn(X1, Yt2, X1, Yt1, C);
End;

{ relief de Warp 3 : saillant ou creux }
Procedure Bevel(X1, Yt1, X2, Yt2 : LongInt; Raised : Boolean);
Begin
  If Raised Then
  Begin
    GLn(X1, Yt1, X2 - 1, Yt1, CLR_WHITE);
    GLn(X1, Yt1, X1, Yt2 - 1, CLR_WHITE);
    GLn(X1, Yt2, X2, Yt2, CLR_BLACK);
    GLn(X2, Yt1, X2, Yt2, CLR_BLACK);
    GLn(X1 + 1, Yt2 - 1, X2 - 1, Yt2 - 1, CLR_DARKGRAY);
    GLn(X2 - 1, Yt1 + 1, X2 - 1, Yt2 - 1, CLR_DARKGRAY);
  End
  Else
  Begin
    GLn(X1, Yt1, X2, Yt1, CLR_DARKGRAY);
    GLn(X1, Yt1, X1, Yt2, CLR_DARKGRAY);
    GLn(X1 + 1, Yt1 + 1, X2 - 1, Yt1 + 1, CLR_BLACK);
    GLn(X1 + 1, Yt1 + 1, X1 + 1, Yt2 - 1, CLR_BLACK);
    GLn(X1, Yt2, X2, Yt2, CLR_WHITE);
    GLn(X2, Yt1, X2, Yt2, CLR_WHITE);
  End;
End;

Procedure TextT(X, Yt : LongInt; S : String; Fg, Bg : LongInt);
Var Rc : Array[0..3] Of LongInt;
Begin
  If S = '' Then Exit;
  PutZ(LongInt(@TxtBuf), S);
  Rc[0] := X; Rc[1] := CH - Yt - 16; Rc[2] := X + Length(S) * 8; Rc[3] := CH - Yt;
  Dummy := WinDrawText(Hps, Length(S), LongInt(@TxtBuf), LongInt(@Rc), Fg, Bg, 0);
End;

Procedure TextC(Cx, Yt : LongInt; S : String; Fg, Bg : LongInt);
Begin
  TextT(Cx - Length(S) * 4, Yt, S, Fg, Bg);
End;

Function NeedXY(X1, Yt1, X2, Yt2 : LongInt) : Boolean;
Begin
  NeedXY := (Yt2 > UpdT) And (Yt1 < UpdB) And (X2 > UpdL) And (X1 < UpdR);
End;

{ disque plein de rayon R centre en (Cx, Cy) }
Procedure Disc(Cx, Cy, R, C : LongInt);
Var Dy, Hw : LongInt;
Begin
  For Dy := -R To R Do
  Begin
    Hw := 0;
    While (Hw + 1) * (Hw + 1) + Dy * Dy <= R * R + R Do Inc(Hw);
    GLn(Cx - Hw, Cy + Dy, Cx + Hw, Cy + Dy, C);
  End;
End;

Procedure Circle(Cx, Cy, R, C : LongInt);
Var Dy, Hw : LongInt;
Begin
  For Dy := -R To R Do
  Begin
    Hw := 0;
    While (Hw + 1) * (Hw + 1) + Dy * Dy <= R * R + R Do Inc(Hw);
    GLn(Cx - Hw, Cy + Dy, Cx - Hw, Cy + Dy, C);
    GLn(Cx + Hw, Cy + Dy, Cx + Hw, Cy + Dy, C);
  End;
End;

{ pastille d'etat (centre Cx, Cy) }
Procedure Pastille(St, Cx, Cy : LongInt);
Var Fi : LongInt;
Begin
  Case St Of
    S_OK : Fi := CLR_GREEN;
    S_SOON : Fi := CLR_YELLOW;
    S_BAD : Fi := CLR_PINK;
    S_LATE : Fi := CLR_RED;
  Else
    Fi := CLR_PALEGRAY;
  End;
  Disc(Cx, Cy, 5, Fi);
  Circle(Cx, Cy, 5, CLR_DARKGRAY);
  If St = S_LATE Then
  Begin
    GLn(Cx, Cy - 3, Cx, Cy + 1, CLR_WHITE);
    GLn(Cx, Cy + 3, Cx, Cy + 3, CLR_WHITE);
  End
  Else If St = S_OK Then
  Begin
    GLn(Cx - 3, Cy, Cx - 1, Cy + 2, CLR_DARKGREEN);
    GLn(Cx - 1, Cy + 2, Cx + 3, Cy - 2, CLR_DARKGREEN);
  End;
End;

Procedure Arrow(X1, Yt1, Dir : LongInt);
Var K, Cx, Cy : LongInt;
Begin
  Fill(X1, Yt1, X1 + SBW, Yt1 + SBW, CLR_PALEGRAY);
  Bevel(X1, Yt1, X1 + SBW - 1, Yt1 + SBW - 1, True);
  Cx := X1 + SBW Div 2 - 1; Cy := Yt1 + SBW Div 2;
  For K := 0 To 3 Do
    If Dir < 0 Then GLn(Cx - K, Cy - 2 + K, Cx + K, Cy - 2 + K, CLR_BLACK)
    Else GLn(Cx - K, Cy + 1 - K, Cx + K, Cy + 1 - K, CLR_BLACK);
End;

{ barre de defilement verticale entre T1 et T2 }
Procedure PaintSB(X1, T1, T2, Tot, Vis, Tp : LongInt);
Var TH, ThH, ThY : LongInt;
Begin
  Fill(X1, T1, X1 + SBW, T2, CLR_PALEGRAY);
  Arrow(X1, T1, -1);
  Arrow(X1, T2 - SBW, 1);
  TH := (T2 - SBW) - (T1 + SBW);
  Fill(X1, T1 + SBW, X1 + SBW, T2 - SBW, CLR_WHITE);
  GLn(X1, T1 + SBW, X1, T2 - SBW - 1, CLR_DARKGRAY);
  ThH := MaxI(10, TH * Vis Div MaxI(1, Tot));
  If ThH > TH Then ThH := TH;
  ThY := T1 + SBW + (TH - ThH) * Tp Div MaxI(1, Tot - Vis);
  Fill(X1, ThY, X1 + SBW, ThY + ThH, CLR_PALEGRAY);
  Box(X1, ThY, X1 + SBW - 1, ThY + ThH - 1, CLR_BLACK);
  Bevel(X1 + 1, ThY + 1, X1 + SBW - 2, ThY + ThH - 2, True);
End;

{ clic dans une barre de defilement : deplacement (0 : rien) }
Function ClickSB(Yt, T1, T2, Tot, Vis, Tp : LongInt) : LongInt;
Var TH, ThH, ThY : LongInt;
Begin
  ClickSB := 0;
  If Tot <= Vis Then Exit;
  If (Yt >= T1) And (Yt < T1 + SBW) Then ClickSB := -1
  Else If (Yt >= T2 - SBW) And (Yt < T2) Then ClickSB := 1
  Else If (Yt >= T1 + SBW) And (Yt < T2 - SBW) Then
  Begin
    TH := (T2 - SBW) - (T1 + SBW);
    ThH := MaxI(10, TH * Vis Div MaxI(1, Tot));
    ThY := T1 + SBW + (TH - ThH) * Tp Div MaxI(1, Tot - Vis);
    If Yt < ThY Then ClickSB := -(Vis - 1) Else If Yt >= ThY + ThH Then ClickSB := Vis - 1;
  End;
End;

{ titre d'un panneau (bande grise saillante) }
Procedure Caption(X1, X2, Yt : LongInt; S : String; Act : Boolean);
Var Fg : LongInt;
Begin
  Fill(X1, Yt, X2 + 1, Yt + CAPH, CLR_PALEGRAY);
  Bevel(X1, Yt, X2, Yt + CAPH - 1, True);
  If Act Then Fg := CLR_DARKBLUE Else Fg := CLR_BLACK;
  TextT(X1 + 6, Yt + 2, Cut(S, (X2 - X1 - 10) Div 8), Fg, CLR_PALEGRAY);
End;

{ ==================================================================== }
{ Mise en page, arbre et liste des proprietes                           }
{ ==================================================================== }

Procedure Layout;
Var Tw_, Pw_, DetH, Nw, Nh : LongInt;
Begin
  If CW >= 760 Then
  Begin
    Tw_ := 176; Pw_ := 264;
  End
  Else
  Begin
    Tw_ := 140; Pw_ := 232;
  End;
  YTop := 4; YBot := CH - STATH - 4;
  TX1 := 4; TX2 := TX1 + Tw_;
  PX2 := CW - 5; PX1 := PX2 - Pw_;
  CX1 := TX2 + 5; CX2 := PX1 - 5;
  DetH := CAPH + 6 * ROWH + 40;
  If CH >= 560 Then DetH := CAPH + 8 * ROWH + 40;
  If YBot - YTop - CAPH - DetH < 140 Then DetH := MaxI(CAPH + 2 * ROWH + 38, YBot - YTop - CAPH - 140);
  DY1 := YBot - DetH;
  VX1 := CX1 + 2; VY1 := YTop + CAPH + 2; VX2 := CX2 - 1; VY2 := DY1 - 6;
  Nw := (VX2 - VX1) And (Not 3);
  Nh := VY2 - VY1;
  If Nw > VMAXW Then Nw := VMAXW;
  If Nh > VMAXH Then Nh := VMAXH;
  If Nw < 0 Then Nw := 0;
  If Nh < 0 Then Nh := 0;
  If (Nw <> ImgW) Or (Nh <> ImgH) Then
  Begin
    ImgW := Nw; ImgH := Nh;
    RenderView;
  End;
  If BDone <> 0 Then
  Begin
    Dummy := WinSetWindowPos(BDone, HWND_TOP, CX1 + 6, CH - YBot + 6, 120, 24, SWP_SIZE Or SWP_MOVE Or SWP_SHOW);
    Dummy := WinSetWindowPos(BMes, HWND_TOP, CX1 + 132, CH - YBot + 6, MaxI(40, MinI(100, CX2 - CX1 - 138)), 24,
                             SWP_SIZE Or SWP_MOVE Or SWP_SHOW);
  End;
End;

Procedure BuildTree;
Var G, I : LongInt;
Begin
  NR := 0;
  For G := 0 To NGRP - 1 Do
  Begin
    RKind[NR] := 0; RIdx[NR] := G; Inc(NR);
    If GOpen[G] <> 0 Then
      For I := 0 To NM - 1 Do
        If (MGroup[I] = G) And ItVisible(I) Then
        Begin
          RKind[NR] := 1; RIdx[NR] := I; Inc(NR);
        End;
  End;
End;

{ code de la ligne R : element 0..NM-1 ou 100 + branche }
Function RowCode(R : LongInt) : LongInt;
Begin
  If RKind[R] = 0 Then RowCode := 100 + RIdx[R] Else RowCode := RIdx[R];
End;

Function TreeRowOf(Code : LongInt) : LongInt;
Var R : LongInt;
Begin
  TreeRowOf := -1;
  For R := 0 To NR - 1 Do
    If RowCode(R) = Code Then TreeRowOf := R;
End;

Function ListT : LongInt;
Begin
  ListT := YTop + CAPH + 1;
End;

Function TreeVis : LongInt;
Begin
  TreeVis := MaxI(1, (YBot - 2 - ListT) Div ROWH);
End;

Function PropVisible(P : LongInt) : Boolean;
Begin
  Case P Of
    P_DIAM : PropVisible := PForme = F_RONDE;
    P_LONG, P_LARG : PropVisible := PForme <> F_RONDE;
    P_BRASA : PropVisible := (PForme = F_L) Or (PForme = F_U);
    P_BRASB : PropVisible := PForme = F_L;
    P_PMAX : PropVisible := PPente <> 0;
    C_HPH, C_COPR, C_MISE : PropVisible := PThermo <> 0;
  Else
    PropVisible := True;
  End;
End;

Procedure BuildProps;
Var G, P : LongInt;
Begin
  NPR := 0;
  For G := 0 To NPGRP - 1 Do
  Begin
    PRow[NPR] := -1 - G; Inc(NPR);
    For P := 0 To NPROP - 1 Do
      If (PropGrp[P] = G) And PropVisible(P) Then
      Begin
        PRow[NPR] := P; Inc(NPR);
      End;
  End;
End;

Function PropRowOf(P : LongInt) : LongInt;
Var R : LongInt;
Begin
  PropRowOf := -1;
  For R := 0 To NPR - 1 Do
    If PRow[R] = P Then PropRowOf := R;
End;

Function PropVis : LongInt;
Begin
  PropVis := MaxI(1, (YBot - 2 - ListT) Div ROWH);
End;

{ "1,50" -> "1,5", "1,00" -> "1" }
Function StripZ(S : String) : String;
Begin
  If Pos(',', S) > 0 Then
  Begin
    While (S <> '') And (S[Length(S)] = '0') Do Delete(S, Length(S), 1);
    If (S <> '') And (S[Length(S)] = ',') Then Delete(S, Length(S), 1);
  End;
  StripZ := S;
End;

Function PumpStr : String;
Begin
  If PUnit = 0 Then PumpStr := StripZ(FmtR(PPompeW / 1066.0, 2)) + ' HP'
  Else PumpStr := Thou(PPompeW) + ' W';
End;

Function HeatStr : String;
Begin
  If PUnit = 0 Then HeatStr := Thou(PThermoBTU) + ' BTU/h'
  Else HeatStr := FmtR(PThermoBTU * 0.00029307, 1) + ' kW';
End;

Function OuiNon(V : LongInt) : String;
Begin
  If V <> 0 Then OuiNon := 'Oui' Else OuiNon := 'Non';
End;

Function AreaStr : String;
Begin
  If PUnit = 0 Then AreaStr := Thou(RoundL(CArea * 10.7639)) + ' pi'#253
  Else AreaStr := FmtR(CArea, 1) + ' m'#253;
End;

Function Vol10(R : Real) : String;
Begin
  Vol10 := Thou(RoundL(R / 10.0) * 10);
End;

Function PropValue(P : LongInt) : String;
Begin
  Case P Of
    P_NOM : PropValue := PNom;
    P_TYPE : PropValue := TypeName[PType];
    P_FORME : PropValue := FormeName[PForme];
    P_REV : PropValue := RevName[PRev];
    P_UNIT : PropValue := UnitShort[PUnit];
    P_DIAM : PropValue := FmtLen(PDiam);
    P_LONG : PropValue := FmtLen(PLong_);
    P_LARG : PropValue := FmtLen(PLarg);
    P_BRASA : PropValue := FmtLen(PBrasA);
    P_BRASB : PropValue := FmtLen(PBrasB);
    P_PROF : PropValue := FmtLen(PProf);
    P_PENTE : PropValue := OuiNon(PPente);
    P_PMAX : PropValue := FmtLen(PPMax);
    P_TEXT : PropValue := FmtTemp(PTExt);
    P_TEAU : PropValue := FmtTemp(PTEau);
    P_SUN : PropValue := SunName[PSun];
    P_TOILE : PropValue := OuiNon(PToile);
    P_DES : PropValue := DesShort[PDes];
    P_POMPE : If PPompe <> 0 Then PropValue := 'Branch'#130'e' Else PropValue := 'Non';
    P_POMPEW : PropValue := PumpStr;
    P_POMPEH : PropValue := StripZ(FmtFix(PPompeH, 1)) + ' h/j';
    P_FILT : PropValue := FiltName[PFilt];
    P_THERMO : If PThermo <> 0 Then PropValue := 'Branch'#130'e' Else PropValue := 'Non';
    P_THERMOP : PropValue := HeatStr;
    P_COP : PropValue := FmtFix(PThermoCOP, 1);
    P_LUM : PropValue := OuiNon(PLum);
    P_LUMW : PropValue := Thou(PLumW) + ' W';
    P_LUMH : PropValue := StripZ(FmtFix(PLumH, 1)) + ' h/j';
    P_TARIF : PropValue := FmtFix(PTarif, 4) + ' $/kWh';
    P_OUV : PropValue := DStr(POuv);
    P_FER : PropValue := DStr(PFer);
    C_SURF : PropValue := AreaStr;
    C_VOL : PropValue := Vol10(CVol) + ' L';
    C_VOLUS : PropValue := Vol10(CVol / 3.78541) + ' gal';
    C_VOLIMP : PropValue := Vol10(CVol / 4.54609) + ' gal';
    C_PERTES : PropValue := FmtKWh(MaxR(CLoss, 0.0)) + ' kWh/j';
    C_SOLAIRE : PropValue := FmtKWh(CSolar) + ' kWh/j';
    C_CHAUFFE : PropValue := FmtKWh(CNeed) + ' kWh/j';
    C_HPH :
      If (HpMsg <> '') And (CRun <= 0.0) Then PropValue := HpMsg
      Else PropValue := FmtR(CRun, 1) + ' h/j';
    C_COPR : PropValue := FmtR(CCop, 1);
    C_MISE : If CWarmH > 0.0 Then PropValue := FmtR(CWarmH, 0) + ' h' Else PropValue := '-';
    C_EVAP : PropValue := Thou(RoundL(CEvap)) + ' L/j';
    C_SAISON : PropValue := MoneyI(CDayCost * CSeasonDays);
  Else
    PropValue := '';
  End;
End;

{ ==================================================================== }
{ Fiche de l'element choisi (texte mis en lignes)                       }
{ ==================================================================== }

Const
  MAXDL = 40;

Var
  NDL : LongInt;
  DLTxt : Array[0..MAXDL - 1] Of String[100];
  DLClr : Array[0..MAXDL - 1] Of LongInt;

Procedure DAdd(S : String; C : LongInt);
Begin
  If NDL < MAXDL Then
  Begin
    DLTxt[NDL] := Copy(S, 1, 100); DLClr[NDL] := C;
    Inc(NDL);
  End;
End;

{ ajoute S coupe en lignes de W caracteres }
Procedure DWrap(S : String; C, W : LongInt);
Var K, B : LongInt;
Begin
  If W < 8 Then W := 8;
  While Length(S) > W Do
  Begin
    B := W + 1;
    While (B > 1) And (S[B] <> ' ') Do Dec(B);
    If B <= 1 Then B := W + 1;
    DAdd(Copy(S, 1, B - 1), C);
    Delete(S, 1, B);
    While (S <> '') And (S[1] = ' ') Do Delete(S, 1, 1);
    C := C;
    K := 0;
  End;
  If S <> '' Then DAdd(S, C);
End;

Function StClr(St : LongInt) : LongInt;
Begin
  Case St Of
    S_LATE : StClr := CLR_RED;
    S_BAD : StClr := CLR_DARKPINK;
    S_SOON : StClr := CLR_BROWN;
    S_OK : StClr := CLR_DARKGREEN;
  Else
    StClr := CLR_DARKGRAY;
  End;
End;

{ lignes de la fiche de l'element (ou de la branche) Code, W colonnes }
Procedure BuildDetail(Code, W : LongInt);
Var I, G, St, L : LongInt; S : String;
Begin
  NDL := 0;
  If (Code >= 100) And (Code < 100 + NGRP) Then
  Begin
    G := Code - 100;
    St := GroupState(G, L);
    S := GName[G];
    If L > 0 Then S := S + ' : ' + IStr(L) + ' en retard';
    DAdd(S, CLR_DARKBLUE);
    For I := 0 To NM - 1 Do
      If (MGroup[I] = G) And ItVisible(I) Then
        DWrap(ItName(I) + ' : ' + DueText(I), StClr(ItState(I)), W);
    Exit;
  End;
  If (Code < 0) Or (Code >= NM) Then
  Begin
    DAdd('Choisissez un entretien dans l''arbre.', CLR_DARKGRAY);
    Exit;
  End;
  I := Code;
  St := ItState(I);
  DAdd(ItLong(I), CLR_DARKBLUE);
  { d'abord ce qui demande une action : mesure, correction, echeance }
  If (MMeas[I] <> 0) And (MVal[I] >= 0) Then
  Begin
    If MeasBad(I) Then G := CLR_DARKPINK Else G := CLR_DARKGREEN;
    DWrap('Mesure : ' + MeasStr(I, MVal[I]) + ' le ' + DShort(MValD[I]) + ', ' + Verdict(I), G, W);
  End;
  S := Correction(I);
  If S <> '' Then DWrap(S + ' (estimation)', CLR_DARKRED, W);
  If MLast[I] = 0 Then S := 'Jamais fait' Else S := 'Fait le ' + DShort(MLast[I]);
  DWrap(S + ', prochain le ' + DShort(ItDue(I)) + ' (' + DueText(I) + ')', StClr(St), W);
  If MMeas[I] <> 0 Then DWrap('Cible : ' + TargetStr(I) + ' ; ' + FreqText(I), CLR_BLACK, W)
  Else DWrap('Fr'#130'quence : ' + FreqText(I), CLR_BLACK, W);
  DWrap(Advice(I), CLR_BLACK, W);
End;

{ ==================================================================== }
{ Peinture                                                              }
{ ==================================================================== }

Procedure PaintTree;
Var R, Yt, Fg, Bg, X, Xr, Vis, Code, St, L, G : LongInt; Sel : Boolean; S : String;
Begin
  Caption(TX1, TX2, YTop, 'Entretien', Focus = 0);
  Fill(TX1, ListT, TX2 + 1, YBot, CLR_WHITE);
  Bevel(TX1, ListT, TX2, YBot, False);
  Vis := TreeVis;
  Xr := TX2 - 2;
  If NR > Vis Then
  Begin
    Xr := TX2 - 2 - SBW;
    PaintSB(Xr, ListT + 2, YBot - 1, NR, Vis, TreeTop);
  End;
  For R := TreeTop To MinI(NR - 1, TreeTop + Vis - 1) Do
  Begin
    Yt := ListT + 2 + (R - TreeTop) * ROWH;
    Code := RowCode(R);
    Sel := Code = TreeSel;
    Bg := CLR_WHITE; Fg := CLR_BLACK;
    If Sel Then
    Begin
      If Focus = 0 Then
      Begin
        Bg := CLR_DARKBLUE; Fg := CLR_WHITE;
      End
      Else Bg := CLR_PALEGRAY;
    End;
    If RKind[R] = 0 Then
    Begin
      G := RIdx[R];
      X := TX1 + 5;
      { case + ou - }
      Fill(X, Yt + 3, X + 9, Yt + 12, CLR_WHITE);
      Box(X, Yt + 3, X + 8, Yt + 11, CLR_DARKGRAY);
      GLn(X + 2, Yt + 7, X + 6, Yt + 7, CLR_BLACK);
      If GOpen[G] = 0 Then GLn(X + 4, Yt + 5, X + 4, Yt + 9, CLR_BLACK);
      St := GroupState(G, L);
      S := GName[G];
      Fill(X + 12, Yt, Xr, Yt + ROWH, Bg);
      If (Not Sel) Or (Focus <> 0) Then Fg := CLR_DARKBLUE;
      TextT(X + 14, Yt, Cut(S, (Xr - X - 16) Div 8), Fg, Bg);
      If L > 0 Then
      Begin
        S := '(' + IStr(L) + ')';
        If X + 14 + (Length(GName[G]) + 1) * 8 + Length(S) * 8 < Xr Then
        Begin
          If Sel And (Focus = 0) Then Fg := CLR_YELLOW Else Fg := CLR_RED;
          TextT(X + 14 + (Length(GName[G]) + 1) * 8, Yt, S, Fg, Bg);
        End;
      End;
    End
    Else
    Begin
      X := TX1 + 18;
      { trait de l'arbre }
      GLn(TX1 + 9, Yt, TX1 + 9, Yt + ROWH Div 2, CLR_PALEGRAY);
      GLn(TX1 + 9, Yt + ROWH Div 2, X - 2, Yt + ROWH Div 2, CLR_PALEGRAY);
      St := ItState(RIdx[R]);
      Pastille(St, X + 5, Yt + 8);
      Fill(X + 12, Yt, Xr, Yt + ROWH, Bg);
      If (St = S_LATE) And Not (Sel And (Focus = 0)) Then Fg := CLR_RED;
      TextT(X + 14, Yt, Cut(ItName(RIdx[R]), (Xr - X - 16) Div 8), Fg, Bg);
    End;
  End;
End;

Procedure PaintView;
Var P : Array[0..7] Of LongInt; S : String; X, Y, X1, X2, Y1, Y2, Yl, Xl : LongInt;
Begin
  S := 'Vue a'#130'rienne : ' + TypeLow[PType] + ', ' + FormeLow[PForme];
  If Length(S) * 8 + 10 > CX2 - CX1 Then S := TypeName[PType] + ', ' + FormeLow[PForme];
  If Length(S) * 8 + 10 > CX2 - CX1 Then S := 'Vue a'#130'rienne';
  Caption(CX1, CX2, YTop, S, False);
  Fill(CX1, VY1 - 2, CX2 + 1, DY1 - 4, CLR_PALEGRAY);
  Bevel(CX1, VY1 - 1, CX2, VY2 + 1, False);
  If (ImgOk = 0) Or (ImgW <= 0) Then Exit;
  P[0] := VX1; P[1] := CH - VY1 - ImgH; P[2] := VX1 + ImgW; P[3] := CH - VY1;
  P[4] := 0; P[5] := 0; P[6] := ImgW; P[7] := ImgH;
  Dummy := GpiDrawBits(Hps, LongInt(@Fb), LongInt(@Bmi), 4, LongInt(@P), $CC, 0);
  If VX1 + ImgW < VX2 Then Fill(VX1 + ImgW, VY1, VX2, VY1 + ImgH, CLR_DARKGREEN);
  { cotes }
  If ShowDims <> 0 Then
  Begin
    X1 := VX1 + PxX(0.0); X2 := VX1 + PxX(BoxL);
    Y1 := VY1 + PxY(0.0); Y2 := VY1 + PxY(BoxW);
    Yl := VY1 + PxY(-MDeck) - 10;
    If Yl < VY1 + 4 Then Yl := VY1 + 4;
    Xl := VX1 + PxX(-MDeck) - 10;
    If Xl < VX1 + 4 Then Xl := VX1 + 4;
    { longueur (ou diametre), au-dessus }
    GLn(X1, Yl, X2, Yl, CLR_WHITE);
    GLn(X1, Yl - 3, X1, Y1 - 2, CLR_WHITE);
    GLn(X2, Yl - 3, X2, Y1 - 2, CLR_WHITE);
    GLn(X1, Yl, X1 + 4, Yl - 3, CLR_WHITE); GLn(X1, Yl, X1 + 4, Yl + 3, CLR_WHITE);
    GLn(X2, Yl, X2 - 4, Yl - 3, CLR_WHITE); GLn(X2, Yl, X2 - 4, Yl + 3, CLR_WHITE);
    If PForme = F_RONDE Then S := 'diam. ' + FmtLen(PDiam) Else S := FmtLen(PLong_);
    X := (X1 + X2) Div 2 - Length(S) * 4;
    If X < VX1 + 1 Then X := VX1 + 1;
    If X + Length(S) * 8 > VX1 + ImgW - 1 Then X := VX1 + ImgW - 1 - Length(S) * 8;
    TextT(X, Yl - 8, S, CLR_BLACK, CLR_WHITE);
    { largeur, a gauche }
    If PForme <> F_RONDE Then
    Begin
      GLn(Xl, Y1, Xl, Y2, CLR_WHITE);
      GLn(Xl - 3, Y1, X1 - 2, Y1, CLR_WHITE);
      GLn(Xl - 3, Y2, X1 - 2, Y2, CLR_WHITE);
      GLn(Xl, Y1, Xl - 3, Y1 + 4, CLR_WHITE); GLn(Xl, Y1, Xl + 3, Y1 + 4, CLR_WHITE);
      GLn(Xl, Y2, Xl - 3, Y2 - 4, CLR_WHITE); GLn(Xl, Y2, Xl + 3, Y2 - 4, CLR_WHITE);
      If PForme = F_L Then S := FmtLen(PLarg + PBrasB) Else S := FmtLen(PLarg);
      X := Xl - Length(S) * 4;
      If X < VX1 + 1 Then X := VX1 + 1;
      TextT(X, (Y1 + Y2) Div 2 - 8, S, CLR_BLACK, CLR_WHITE);
    End;
    { profondeurs dans l'eau }
    If (X2 - X1 > 100) And (Y2 - Y1 > 40) Then
    Begin
      If PPente <> 0 Then
      Begin
        If (PForme = F_RONDE) Or ((PType = T_HORSTERRE) And (PForme = F_OVALE)) Then
        Begin
          S := FmtLen(PPMax);
          TextT((X1 + X2) Div 2 - Length(S) * 4, (Y1 + Y2) Div 2 - 8, S, CLR_WHITE, CLR_DARKBLUE);
        End
        Else
        Begin
          { en U, les etiquettes vont dans la base (les bras sont etroits) }
          Yl := (Y1 + Y2) Div 2 + 2; Xl := (Y1 + Y2) Div 2 - 8;
          If PForme = F_U Then
          Begin
            Yl := Y2 - MmLen(PBrasA) Div 2 - 8; Xl := Yl;
          End;
          S := FmtLen(PProf);
          TextT(X1 + (X2 - X1) Div 6 - Length(S) * 4 + 6, Yl, S, CLR_BLACK, CLR_CYAN);
          S := FmtLen(PPMax);
          TextT(X1 + (X2 - X1) * 5 Div 6 - Length(S) * 4, Xl, S, CLR_WHITE, CLR_DARKBLUE);
        End;
      End;
    End;
  End;
  { etiquettes de l'equipement }
  If (EqY >= 0) And (ImgH > 60) Then
  Begin
    Y := VY1 + EqY + 26;
    If Y + 16 <= VY1 + ImgH Then
    Begin
      TextC(VX1 + EqPumpX, Y, 'Pompe', CLR_WHITE, CLR_DARKGREEN);
      TextC(VX1 + EqFiltX, Y, 'Filtre', CLR_WHITE, CLR_DARKGREEN);
      { l'etiquette de la thermopompe ne doit pas chevaucher celle du filtre }
      If (PThermo <> 0) And (EqHpX + 44 < ImgW) And (EqHpX - 44 >= EqFiltX + 30) Then
        TextC(VX1 + EqHpX, Y, 'Thermopompe', CLR_WHITE, CLR_DARKGREEN)
      Else If (PThermo <> 0) And (EqHpX + 20 < ImgW) Then
        TextC(VX1 + EqHpX, Y, 'T.P.', CLR_WHITE, CLR_DARKGREEN);
    End;
  End;
End;

Function DetCols : LongInt;
Begin
  DetCols := MaxI(8, (CX2 - CX1 - 12) Div 8);
End;

Procedure PaintDetail;
Var K, Yt, N : LongInt; S : String;
Begin
  If (TreeSel >= 0) And (TreeSel < NM) Then S := 'Fiche : ' + ItName(TreeSel)
  Else If TreeSel >= 100 Then S := 'Branche : ' + GName[TreeSel - 100]
  Else S := 'Fiche';
  Caption(CX1, CX2, DY1, S, False);
  Fill(CX1, DY1 + CAPH, CX2 + 1, YBot + 1, CLR_PALEGRAY);
  Bevel(CX1, DY1 + CAPH, CX2, YBot - 34, False);
  Fill(CX1 + 2, DY1 + CAPH + 2, CX2 - 1, YBot - 35, CLR_WHITE);
  Bevel(CX1, DY1, CX2, YBot, True);
  BuildDetail(TreeSel, DetCols);
  N := (YBot - 36 - (DY1 + CAPH + 3)) Div ROWH;
  For K := 0 To MinI(NDL, N) - 1 Do
  Begin
    Yt := DY1 + CAPH + 3 + K * ROWH;
    TextT(CX1 + 6, Yt, Cut(DLTxt[K], DetCols), DLClr[K], CLR_WHITE);
  End;
  If NDL > N Then TextT(CX2 - 30, YBot - 36 - ROWH, '...', CLR_DARKGRAY, CLR_WHITE);
End;

{ case a cocher dessinee }
Procedure CheckBox(X, Yt : LongInt; On : Boolean; Bg : LongInt);
Begin
  Fill(X, Yt + 3, X + 11, Yt + 14, CLR_WHITE);
  Box(X, Yt + 3, X + 10, Yt + 13, CLR_DARKGRAY);
  If On Then
  Begin
    GLn(X + 2, Yt + 8, X + 4, Yt + 11, CLR_BLACK);
    GLn(X + 3, Yt + 8, X + 5, Yt + 11, CLR_BLACK);
    GLn(X + 4, Yt + 11, X + 8, Yt + 5, CLR_BLACK);
    GLn(X + 5, Yt + 11, X + 9, Yt + 5, CLR_BLACK);
  End;
End;

Function PropColX : LongInt;
Begin
  PropColX := PX1 + 4 + 13 * 8 + 4;
End;

Function BoolProp(P : LongInt) : LongInt;
Begin
  Case P Of
    P_PENTE : BoolProp := PPente;
    P_TOILE : BoolProp := PToile;
    P_POMPE : BoolProp := PPompe;
    P_THERMO : BoolProp := PThermo;
    P_LUM : BoolProp := PLum;
  Else
    BoolProp := 0;
  End;
End;

Procedure PaintProps;
Var R, Yt, Fg, Bg, Xr, Vis, P, Xc : LongInt; Sel : Boolean;
Begin
  Caption(PX1, PX2, YTop, 'Propri'#130't'#130's', Focus = 1);
  Fill(PX1, ListT, PX2 + 1, YBot, CLR_WHITE);
  Bevel(PX1, ListT, PX2, YBot, False);
  Vis := PropVis;
  Xr := PX2 - 2;
  If NPR > Vis Then
  Begin
    Xr := PX2 - 2 - SBW;
    PaintSB(Xr, ListT + 2, YBot - 1, NPR, Vis, PropTop);
  End;
  Xc := PropColX;
  For R := PropTop To MinI(NPR - 1, PropTop + Vis - 1) Do
  Begin
    Yt := ListT + 2 + (R - PropTop) * ROWH;
    P := PRow[R];
    If P < 0 Then
    Begin
      Fill(PX1 + 2, Yt, Xr, Yt + ROWH, CLR_PALEGRAY);
      GLn(PX1 + 2, Yt + ROWH - 1, Xr - 1, Yt + ROWH - 1, CLR_DARKGRAY);
      TextT(PX1 + 6, Yt, Cut(PGrpName[-1 - P], (Xr - PX1 - 8) Div 8), CLR_DARKBLUE, CLR_PALEGRAY);
      Continue;
    End;
    Sel := P = PropSel;
    Bg := CLR_WHITE; Fg := CLR_BLACK;
    If Sel Then
    Begin
      If Focus = 1 Then
      Begin
        Bg := CLR_DARKBLUE; Fg := CLR_WHITE;
      End
      Else Bg := CLR_PALEGRAY;
    End;
    Fill(PX1 + 2, Yt, Xr, Yt + ROWH, Bg);
    TextT(PX1 + 6, Yt, Cut(PropName[P], 13), Fg, Bg);
    GLn(Xc - 3, Yt, Xc - 3, Yt + ROWH - 1, CLR_PALEGRAY);
    If PropKind[P] = PK_CALC Then
    Begin
      If Not (Sel And (Focus = 1)) Then Fg := CLR_DARKBLUE;
    End;
    If PropKind[P] = PK_BOOL Then
    Begin
      CheckBox(Xc, Yt, BoolProp(P) <> 0, Bg);
      TextT(Xc + 15, Yt, Cut(PropValue(P), (Xr - Xc - 16) Div 8), Fg, Bg);
    End
    Else TextT(Xc, Yt, Cut(PropValue(P), (Xr - Xc - 1) Div 8), Fg, Bg);
    GLn(PX1 + 2, Yt + ROWH - 1, Xr - 1, Yt + ROWH - 1, CLR_PALEGRAY);
  End;
End;

Procedure Panel(X1, X2, Yt : LongInt; S : String);
Begin
  Fill(X1 + 2, Yt + 2, X2, Yt + 19, CLR_PALEGRAY);
  Bevel(X1, Yt, X2, Yt + 19, False);
  TextT(X1 + 5, Yt + 2, Cut(S, (X2 - X1 - 8) Div 8), CLR_BLACK, CLR_PALEGRAY);
End;

Procedure PaintStatus;
Var A, B, Y1, Y2 : LongInt; S : String;
Begin
  Y1 := CH - STATH + 1; Y2 := Y1 + 21;
  A := 4 + (CW - 8) Div 2;
  If PPompe = 0 Then S := 'Filtration : pompe non branch'#130'e'
  Else S := 'Filtration : ' + FmtKWh(CPumpKWh + CSaltKWh) + ' kWh/j = ' + Money((CPumpKWh + CSaltKWh) * PTarif / 10000.0) + '/j';
  Panel(4, A - 2, Y1, S);
  If PThermo = 0 Then S := 'Thermopompe : non branch'#130'e'
  Else If (HpMsg <> '') And (CRun <= 0.0) Then S := 'Thermopompe : ' + HpMsg
  Else If CNeed <= 0.0 Then S := 'Thermopompe : 0 kWh/j (soleil suffit)'
  Else
  Begin
    S := 'Thermopompe : ' + FmtKWh(CHpKWh) + ' kWh/j = ' + Money(CHpKWh * PTarif / 10000.0) + '/j';
    If HpMsg <> '' Then S := S + ', ' + HpMsg;
  End;
  Panel(A + 2, CW - 5, Y1, S);
  A := 4 + (CW - 8) * 55 Div 100;
  B := 4 + (CW - 8) * 84 Div 100;
  S := 'Total : ' + FmtKWh(CTotKWh) + ' kWh/j, ' + Money(CDayCost) + '/j, ' + MoneyI(CDayCost * 30.0) + '/mois';
  Panel(4, A - 2, Y2, S);
  Panel(A + 2, B - 2, Y2, 'Saison ' + IStr(CSeasonDays) + ' j : ' + MoneyI(CDayCost * CSeasonDays));
  If Dirty <> 0 Then S := 'Modifi'#130 Else S := 'Enregistr'#130;
  Panel(B + 2, CW - 5, Y2, S);
End;

Procedure PaintAll(H : LongInt);
Var Rc, Up : Array[0..3] Of LongInt;
Begin
  Hps := WinBeginPaint(H, 0, LongInt(@Up));
  If Hps = 0 Then Exit;
  Dummy := WinQueryWindowRect(H, LongInt(@Rc));
  If (Rc[2] <> CW) Or (Rc[3] <> CH) Then
  Begin
    CW := Rc[2]; CH := Rc[3];
    Layout;
  End;
  UpdL := Up[0]; UpdR := Up[2]; UpdT := CH - Up[3]; UpdB := CH - Up[1];
  If (UpdR <= UpdL) Or (UpdB <= UpdT) Then
  Begin
    UpdL := 0; UpdR := CW; UpdT := 0; UpdB := CH;
  End;
  If NeedXY(0, 0, CW, 4) Then Fill(0, 0, CW, 4, CLR_PALEGRAY);
  If NeedXY(0, 0, 4, CH) Then Fill(0, 0, 4, CH, CLR_PALEGRAY);
  If NeedXY(TX2, 0, CX1, CH) Then Fill(TX2 + 1, 0, CX1, CH, CLR_PALEGRAY);
  If NeedXY(CX2, 0, PX1, CH) Then Fill(CX2 + 1, 0, PX1, CH, CLR_PALEGRAY);
  If NeedXY(PX2, 0, CW, CH) Then Fill(PX2 + 1, 0, CW, CH, CLR_PALEGRAY);
  If NeedXY(0, YBot, CW, CH - STATH + 1) Then Fill(0, YBot + 1, CW, CH - STATH + 1, CLR_PALEGRAY);
  If NeedXY(CX1, DY1 - 5, CX2 + 1, DY1) Then Fill(CX1, DY1 - 4, CX2 + 1, DY1, CLR_PALEGRAY);
  If NeedXY(TX1, 0, TX2 + 1, YBot + 1) Then PaintTree;
  If NeedXY(CX1, 0, CX2 + 1, DY1) Then PaintView;
  If NeedXY(CX1, DY1, CX2 + 1, YBot + 1) Then PaintDetail;
  If NeedXY(PX1, 0, PX2 + 1, YBot + 1) Then PaintProps;
  If NeedXY(0, CH - STATH, CW, CH) Then PaintStatus;
  Dummy := WinEndPaint(Hps);
End;

Procedure InvalT(X1, Yt1, X2, Yt2 : LongInt);
Var Rc : Array[0..3] Of LongInt;
Begin
  Rc[0] := X1; Rc[1] := CH - Yt2; Rc[2] := X2; Rc[3] := CH - Yt1;
  Dummy := WinInvalidateRect(Client, LongInt(@Rc), 0);
End;

Procedure Redraw;
Begin
  If Client <> 0 Then Dummy := WinInvalidateRect(Client, 0, 0);
End;

Procedure RedrawTree;
Begin
  InvalT(TX1, 0, TX2 + 1, YBot + 1);
  InvalT(CX1, DY1, CX2 + 1, YBot + 1);
End;

Procedure RedrawProps;
Begin
  InvalT(PX1, 0, PX2 + 1, YBot + 1);
End;

{ ==================================================================== }
{ Listes de choix des boites de dialogue                                }
{ ==================================================================== }

Var
  ItemMap : Array[0..NM - 1] Of LongInt;
  NItemMap : LongInt;

Procedure BuildItemMap;
Var I : LongInt;
Begin
  NItemMap := 0;
  For I := 0 To NM - 1 Do
    If ItVisible(I) Then
    Begin
      ItemMap[NItemMap] := I;
      Inc(NItemMap);
    End;
End;

Function ListCount(L : LongInt) : LongInt;
Begin
  Case L Of
    L_TYPE : ListCount := NTYPE;
    L_FORME : ListCount := NFORME;
    L_REV : ListCount := NREV;
    L_UNIT : ListCount := NUNIT;
    L_SUN : ListCount := NSUN;
    L_DES : ListCount := NDES;
    L_FILT : ListCount := NFILT;
    L_ITEM : ListCount := NItemMap;
  Else
    ListCount := 0;
  End;
End;

Function ListItem(L, K : LongInt) : String;
Begin
  Case L Of
    L_TYPE : ListItem := TypeName[K];
    L_FORME : ListItem := FormeName[K];
    L_REV : ListItem := RevName[K];
    L_UNIT : ListItem := UnitName[K];
    L_SUN : ListItem := SunName[K];
    L_DES : ListItem := DesName[K];
    L_FILT : ListItem := FiltName[K];
    L_ITEM : ListItem := ItLong(ItemMap[K]);
  Else
    ListItem := '';
  End;
End;

{ ==================================================================== }
{ Boites de dialogue                                                    }
{ ==================================================================== }

Procedure ShowMsg(T, C : String; Fl : LongInt);
Begin
  Inc(InModal);
  Dummy := WinMessageBox(HWND_DESKTOP, Frame, Z(T), Z2(C), 0, Fl Or MB_MOVEABLE);
  Dec(InModal);
End;

Function CtlText(H : LongInt) : String;
Var K : LongInt;
Begin
  For K := 0 To 259 Do TxtBuf[K] := 0;
  Dummy := WinQueryWindowText(H, 255, LongInt(@TxtBuf));
  CtlText := Trim(GetZ(LongInt(@TxtBuf)));
End;

Procedure Gray(H : LongInt);
Var C : LongInt;
Begin
  C := CLR_PALEGRAY;
  Dummy := WinSetPresParam(H, 4, 4, LongInt(@C));
End;

Var
  SvHps, SvCH : LongInt;

Procedure DlgPaintBegin(Ps, H : LongInt);
Begin
  SvHps := Hps; SvCH := CH;
  Hps := Ps; CH := H;
End;

Procedure DlgPaintEnd;
Begin
  Hps := SvHps; CH := SvCH;
End;

Var
  ModalDone : LongInt;

Procedure ModalLoop(Fr, Focus_ : LongInt);
Var Q : Array[0..7] Of LongInt;
Begin
  Dummy := WinEnableWindow(Frame, 0);
  Inc(InModal);
  Dummy := WinSetActiveWindow(HWND_DESKTOP, Fr);
  If Focus_ <> 0 Then Dummy := WinSetFocus(HWND_DESKTOP, Focus_);
  While ModalDone = 0 Do
  Begin
    If WinGetMsg(Hab, LongInt(@Q), 0, 0, 0) = 0 Then
    Begin
      ModalDone := 1;
      Dummy := WinPostMsg(Client, WM_CLOSE, 0, 0);
    End
    Else Dummy := WinDispatchMsg(Hab, LongInt(@Q));
  End;
  Dec(InModal);
  Dummy := WinEnableWindow(Frame, 1);
End;

Procedure ModalEnd(Fr : LongInt);
Begin
  Dummy := WinDestroyWindow(Fr);
  Dummy := WinSetActiveWindow(HWND_DESKTOP, Frame);
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
End;

{ cadre de dialogue centre, zone client de W x H }
Function DlgFrame(Cls, Title : String; W, H : LongInt; Var Cl : LongInt) : LongInt;
Var Fl, Fr, Sw, Sh, Fw, Fh : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_DLGBORDER;
  Cl := 0;
  Fr := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z(Cls), Z2(Title), 0, 0, 0, LongInt(@Cl));
  If Fr <> 0 Then
  Begin
    Rc[0] := 0; Rc[1] := 0; Rc[2] := W; Rc[3] := H;
    Dummy := WinCalcFrameRect(Fr, LongInt(@Rc), 0);
    Fw := Rc[2] - Rc[0]; Fh := Rc[3] - Rc[1];
    If (Fw < W) Or (Fw > W + 40) Then Fw := W + 8;
    If (Fh < H) Or (Fh > H + 60) Then Fh := H + 30;
    Sw := WinQuerySysValue(HWND_DESKTOP, 20); Sh := WinQuerySysValue(HWND_DESKTOP, 21);
    Dummy := WinSetWindowPos(Fr, HWND_TOP, MaxI(0, (Sw - Fw) Div 2), MaxI(0, (Sh - Fh) Div 2), Fw, Fh,
                             SWP_SIZE Or SWP_MOVE Or SWP_SHOW Or SWP_ZORDER Or SWP_ACTIVATE);
  End;
  DlgFrame := Fr;
End;

Function MkCtl(Par : LongInt; Cls : LongInt; T : String; St, X, Y, W, H, Id : LongInt) : LongInt;
Begin
  If T = '' Then MkCtl := WinCreateWindow(Par, Cls, 0, WS_VISIBLE Or St, X, Y, W, H, Par, HWND_TOP, Id, 0, 0)
  Else MkCtl := WinCreateWindow(Par, Cls, Z(T), WS_VISIBLE Or St, X, Y, W, H, Par, HWND_TOP, Id, 0, 0);
End;

Function MkEf(Par, X, Y, W, Id, Lim : LongInt; V : String) : LongInt;
Var E : LongInt;
Begin
  E := MkCtl(Par, WC_ENTRYFIELD, '', WS_TABSTOP Or WS_GROUP Or ES_AUTOSCROLL Or ES_MARGIN, X, Y, W, 20, Id);
  Dummy := WinSendMsg(E, EM_SETTEXTLIMIT, Lim, 0);
  Dummy := WinSetWindowText(E, Z(V));
  MkEf := E;
End;

Function MkBtn(Par : LongInt; T : String; X, Y, W, Id : LongInt; Def : Boolean) : LongInt;
Var St : LongInt;
Begin
  St := WS_TABSTOP Or WS_GROUP Or BS_PUSHBUTTON;
  If Def Then St := St Or BS_DEFAULT;
  MkBtn := MkCtl(Par, WC_BUTTON, T, St, X, Y, W, 26, Id);
End;

{ ==================================================================== }
{ Formulaire generique (boite de saisie modale)                         }
{ ==================================================================== }

Const
  FMAX = 16;
  FK_TEXT = 0; FK_COMBO = 1; FK_CHECK = 2;
  FLW = 148;                   { colonne des etiquettes }

Var
  FN, FFr, FCl, FOk, FW, FH, FAbout, FIntroN : LongInt;
  FKind, FSel, FWid, FLim, FCtl, FRow : Array[0..FMAX - 1] Of LongInt;
  FLab : Array[0..FMAX - 1] Of String[34];
  FVal : Array[0..FMAX - 1] Of String[160];
  FList : Array[0..FMAX - 1] Of LongInt;
  FHint : Array[0..FMAX - 1] Of String[60];
  FIntro : Array[0..5] Of String[80];
  FTitle : String;

Procedure FormBegin(Title, Intro : String);
Var K : LongInt;
Begin
  FN := 0; FAbout := 0; FTitle := Title;
  NDL := 0;
  If Intro <> '' Then DWrap(Intro, 0, 62);
  FIntroN := MinI(6, NDL);
  For K := 0 To FIntroN - 1 Do FIntro[K] := DLTxt[K];
End;

Procedure FIntroAdd(S : String);
Begin
  If FIntroN < 6 Then
  Begin
    FIntro[FIntroN] := Copy(S, 1, 80);
    Inc(FIntroN);
  End;
End;

Function FAddF(Kind : LongInt; Lab : String) : LongInt;
Begin
  FAddF := -1;
  If FN >= FMAX Then Exit;
  FKind[FN] := Kind; FLab[FN] := Lab; FVal[FN] := ''; FSel[FN] := 0; FWid[FN] := 0; FLim[FN] := 60;
  FList[FN] := 0; FHint[FN] := '';
  FAddF := FN;
  Inc(FN);
End;

Procedure FText(Lab, V : String; Lim, Wid : LongInt; Hint : String);
Var K : LongInt;
Begin
  K := FAddF(FK_TEXT, Lab);
  If K < 0 Then Exit;
  FVal[K] := V; FLim[K] := Lim; FWid[K] := Wid; FHint[K] := Hint;
End;

Procedure FCombo(Lab : String; L, Sel, Wid : LongInt);
Var K : LongInt;
Begin
  K := FAddF(FK_COMBO, Lab);
  If K < 0 Then Exit;
  FList[K] := L; FSel[K] := Sel; FWid[K] := Wid;
End;

Procedure FCheck(Lab : String; On : Boolean);
Var K : LongInt;
Begin
  K := FAddF(FK_CHECK, Lab);
  If K < 0 Then Exit;
  FSel[K] := Ord(On);
End;

Procedure FormRead;
Var K : LongInt;
Begin
  For K := 0 To FN - 1 Do
    Case FKind[K] Of
      FK_TEXT : FVal[K] := CtlText(FCtl[K]);
      FK_COMBO : FSel[K] := MaxI(0, WinSendMsg(FCtl[K], LM_QUERYSELECTION, -1, 0));
      FK_CHECK : FSel[K] := Ord(WinSendMsg(FCtl[K], BM_QUERYCHECK, 0, 0) <> 0);
    End;
End;

{ petite piscine vue de dessus (A propos, aide) }
Procedure MiniPool(X, Yt, W, H : LongInt);
Var K : LongInt;
Begin
  Fill(X, Yt, X + W, Yt + H, CLR_DARKGREEN);
  Fill(X + 4, Yt + 4, X + W - 4, Yt + H - 4, CLR_PALEGRAY);
  Fill(X + 8, Yt + 8, X + W - 8, Yt + H - 8, CLR_WHITE);
  Fill(X + 11, Yt + 11, X + W - 11, Yt + H - 11, CLR_CYAN);
  Fill(X + W Div 2, Yt + 11, X + W - 11, Yt + H - 11, CLR_BLUE);
  Fill(X + W * 3 Div 4, Yt + 11, X + W - 11, Yt + H - 11, CLR_DARKBLUE);
  For K := 0 To 2 Do GLn(X + 14 + K * 10, Yt + 18 + K * 6, X + 22 + K * 10, Yt + 16 + K * 6, CLR_WHITE);
  { echelle }
  GLn(X + W - 22, Yt + 5, X + W - 22, Yt + 20, CLR_DARKGRAY);
  GLn(X + W - 16, Yt + 5, X + W - 16, Yt + 20, CLR_DARKGRAY);
  For K := 0 To 3 Do GLn(X + W - 22, Yt + 7 + K * 4, X + W - 16, Yt + 7 + K * 4, CLR_DARKGRAY);
End;

Function FormProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Fl, Vk, Ps, K, Yt, F : LongInt; Rc : Array[0..3] Of LongInt; IsCb : Boolean;
Begin
  FormProc := 0;
  Case Msg Of
    WM_PAINT :
      Begin
        Ps := WinBeginPaint(H, 0, 0);
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        Dummy := WinFillRect(Ps, LongInt(@Rc), CLR_PALEGRAY);
        DlgPaintBegin(Ps, Rc[3]);
        If FAbout <> 0 Then
        Begin
          MiniPool(16, 16, 64, 56);
          For K := 0 To FIntroN - 1 Do TextT(96, 14 + K * 18, FIntro[K], CLR_BLACK, CLR_PALEGRAY);
        End
        Else
          For K := 0 To FIntroN - 1 Do TextT(12, 10 + K * 16, FIntro[K], CLR_DARKBLUE, CLR_PALEGRAY);
        For K := 0 To FN - 1 Do
        Begin
          Yt := FRow[K];
          If FKind[K] <> FK_CHECK Then TextT(12, Yt + 3, Cut(FLab[K] + ' :', 18), CLR_BLACK, CLR_PALEGRAY);
          If (FHint[K] <> '') And (FKind[K] = FK_TEXT) And (FWid[K] > 0) Then
            TextT(FLW + 12 + FWid[K] + 8, Yt + 3, Cut(FHint[K], (FW - FLW - FWid[K] - 24) Div 8), CLR_DARKGRAY,
                  CLR_PALEGRAY);
        End;
        DlgPaintEnd;
        Dummy := WinEndPaint(Ps);
      End;
    WM_ERASEBACKGROUND : FormProc := 0;
    WM_COMMAND :
      Case Lo16(Mp1) Of
        ID_OK :
          Begin
            FormRead;
            FOk := 1;
            ModalDone := 1;
          End;
        ID_CANCEL : ModalDone := 1;
      End;
    WM_CHAR :
      Begin
        Fl := Lo16(Mp1); Vk := Hi16(Mp2);
        If ((Fl And KC_KEYUP) = 0) And ((Fl And KC_VIRTUALKEY) <> 0) And ((Vk = VK_ENTER) Or (Vk = VK_NEWLINE)) Then
        Begin
          FormRead;
          FOk := 1;
          ModalDone := 1;
          FormProc := 1;
        End
        Else If ((Fl And KC_KEYUP) = 0) And ((Fl And KC_VIRTUALKEY) <> 0) And (Vk = VK_ESC) Then
        Begin
          F := WinQueryFocus(HWND_DESKTOP);
          IsCb := False;
          For K := 0 To FN - 1 Do
            If (FKind[K] = FK_COMBO) And (FCtl[K] = F) Then IsCb := True;
          If Not IsCb Then ModalDone := 1;
          FormProc := 1;
        End
        Else FormProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
      End;
    WM_CLOSE : ModalDone := 1;
  Else
    FormProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

{ montrer le formulaire ; vrai si OK (valeurs dans FVal et FSel) }
Function FormRun : Boolean;
Var K, J, Y, Nc, W, X : LongInt;
Begin
  FW := 540;
  Y := 10 + FIntroN * 16;
  If FIntroN > 0 Then Y := Y + 8;
  If FAbout <> 0 Then Y := 10 + MaxI(FIntroN * 18, 72);
  For K := 0 To FN - 1 Do
  Begin
    FRow[K] := Y;
    Y := Y + 28;
  End;
  FH := Y + 46;
  FOk := 0; ModalDone := 0;
  FFr := DlgFrame('PsForm', FTitle, FW, FH, FCl);
  If FFr = 0 Then
  Begin
    FormRun := False;
    Exit;
  End;
  For K := 0 To FN - 1 Do
  Begin
    Y := FH - FRow[K];
    W := FWid[K];
    If W = 0 Then W := FW - FLW - 24;
    X := FLW + 12;
    Case FKind[K] Of
      FK_TEXT :
        FCtl[K] := MkEf(FCl, X, Y - 23, W, 100 + K, FLim[K], FVal[K]);
      FK_COMBO :
        Begin
          FCtl[K] := MkCtl(FCl, WC_COMBOBOX, '', WS_TABSTOP Or WS_GROUP Or CBS_DROPDOWNLIST, X, Y - 24, W, 22, 100 + K);
          Nc := ListCount(FList[K]);
          For J := 0 To Nc - 1 Do Dummy := WinSendMsg(FCtl[K], LM_INSERTITEM, -1, Z(ListItem(FList[K], J)));
          Dummy := WinSendMsg(FCtl[K], LM_SELECTITEM, MaxI(0, MinI(Nc - 1, FSel[K])), 1);
        End;
      FK_CHECK :
        Begin
          FCtl[K] := MkCtl(FCl, WC_BUTTON, FLab[K], WS_TABSTOP Or WS_GROUP Or BS_AUTOCHECKBOX, X, Y - 22,
                           FW - X - 12, 20, 100 + K);
          Gray(FCtl[K]);
          Dummy := WinSendMsg(FCtl[K], BM_SETCHECK, FSel[K], 0);
        End;
    End;
  End;
  If FAbout <> 0 Then Dummy := MkBtn(FCl, 'OK', FW - 112, 10, 96, ID_OK, True)
  Else
  Begin
    Dummy := MkBtn(FCl, 'OK', 12, 10, 96, ID_OK, True);
    Dummy := MkBtn(FCl, 'Annuler', 116, 10, 96, ID_CANCEL, False);
  End;
  Dummy := WinInvalidateRect(FCl, 0, 1);
  If FN > 0 Then ModalLoop(FFr, FCtl[0]) Else ModalLoop(FFr, 0);
  ModalEnd(FFr);
  FFr := 0;
  FormRun := FOk <> 0;
End;

{ ==================================================================== }
{ Boite Ouvrir / Enregistrer (controles de PM)                          }
{ ==================================================================== }

Const
  FbW = 460; FbH = 340;

Var
  FbFrame, FbClient, FbName, FbList, FbChkH : LongInt;
  FbOk, FbFilt, FbSave : Boolean;
  FbDir, FbMask, FbExt, FbRes : String;
  FbN : LongInt;
  FbItem : Array[0..399] Of String[80];
  FbBuf : Array[0..4095] Of Byte;

Function FbMatch(N, M : String) : Boolean;
Var I, J, SI, SJ : LongInt; R, Done : Boolean;
Begin
  N := UpStr(N); M := UpStr(M);
  I := 1; J := 1; SI := 0; SJ := 0; R := True; Done := False;
  While (I <= Length(N)) And Not Done Do
  Begin
    If (J <= Length(M)) And ((M[J] = '?') Or (M[J] = N[I])) Then
    Begin
      Inc(I); Inc(J);
    End
    Else If (J <= Length(M)) And (M[J] = '*') Then
    Begin
      SJ := J; SI := I; Inc(J);
    End
    Else If SJ > 0 Then
    Begin
      J := SJ + 1; Inc(SI); I := SI;
    End
    Else
    Begin
      R := False; Done := True;
    End;
  End;
  If R Then
  Begin
    While (J <= Length(M)) And (M[J] = '*') Do Inc(J);
    R := J > Length(M);
  End;
  FbMatch := R;
End;

Function FbShow(N : String) : Boolean;
Begin
  If FbFilt Then FbShow := FbMatch(N, '*.' + FbExt)
  Else FbShow := (FbMask = '*.*') Or (FbMask = '*') Or FbMatch(N, FbMask);
End;

Procedure FbAdd(S : String);
Begin
  If FbN > 399 Then Exit;
  FbItem[FbN] := S;
  Inc(FbN);
  Dummy := WinSendMsg(FbList, LM_INSERTITEM, -1, Z(S));
End;

Procedure FbFill;
Var H, N, Rc, Off, A, K, Pass, Dsk, Map : LongInt; S : String;
Begin
  Dummy := WinSendMsg(FbList, LM_DELETEALL, 0, 0);
  FbN := 0;
  If Length(FbDir) > 3 Then FbAdd('[..]');
  For Pass := 1 To 2 Do
  Begin
    H := -1; N := 1;
    Rc := DosFindFirst(Z(FbDir + '*.*'), LongInt(@H), $37, LongInt(@FbBuf), SizeOf(FbBuf), LongInt(@N), 1);
    While (Rc = 0) And (N > 0) Do
    Begin
      Off := 0;
      While N > 0 Do
      Begin
        A := FbBuf[Off + 24];
        S := '';
        For K := 0 To FbBuf[Off + 28] - 1 Do
          If K < 78 Then S := S + Chr(FbBuf[Off + 29 + K]);
        If (S <> '.') And (S <> '..') Then
        Begin
          If Pass = 1 Then
          Begin
            If (A And $10) <> 0 Then FbAdd('[' + S + ']');
          End
          Else If ((A And $10) = 0) And FbShow(S) Then FbAdd(S);
        End;
        Dec(N);
        K := FbBuf[Off] Or (FbBuf[Off + 1] Shl 8);
        If K = 0 Then N := 0 Else Off := Off + K;
      End;
      N := 1;
      Rc := DosFindNext(H, LongInt(@FbBuf), SizeOf(FbBuf), LongInt(@N));
    End;
    If H <> -1 Then Dummy := DosFindClose(H);
  End;
  Dsk := 0; Map := 0;
  If DosQueryCurrentDisk(LongInt(@Dsk), LongInt(@Map)) = 0 Then
    For K := 0 To 25 Do
      If ((Map Shr K) And 1) <> 0 Then FbAdd('[-' + Chr(65 + K) + '-]');
  If FbClient <> 0 Then Dummy := WinInvalidateRect(FbClient, 0, 0);
End;

Procedure FbEnter(D : String);
Var K : LongInt;
Begin
  If D = '..' Then
  Begin
    K := Length(FbDir) - 1;
    While (K > 0) And (FbDir[K] <> '\') Do Dec(K);
    If K > 0 Then FbDir := Copy(FbDir, 1, K);
  End
  Else FbDir := FbDir + D + '\';
  FbFill;
End;

Function FbChoose(S : String) : Boolean;
Var Sz : LongInt; R : Boolean;
Begin
  R := False;
  S := Trim(S);
  If S = '' Then
  Else If (Length(S) = 5) And (Copy(S, 1, 2) = '[-') And (Copy(S, 4, 2) = '-]') Then
  Begin
    FbDir := S[3] + ':\'; FbFill;
  End
  Else If (S[1] = '[') And (S[Length(S)] = ']') Then FbEnter(Copy(S, 2, Length(S) - 2))
  Else If (Pos('*', S) > 0) Or (Pos('?', S) > 0) Then
  Begin
    FbMask := S; FbFilt := False;
    If FbChkH <> 0 Then Dummy := WinSendMsg(FbChkH, BM_SETCHECK, 0, 0);
    FbFill;
  End
  Else
  Begin
    If (Length(S) = 2) And (S[2] = ':') Then S := S + '\';
    If (Pos(':', S) = 0) And (S[1] <> '\') Then S := FbDir + S
    Else If S[1] = '\' Then S := Copy(FbDir, 1, 2) + S;
    If S[Length(S)] = '\' Then
    Begin
      FbDir := S; FbFill;
    End
    Else
    Begin
      Sz := PathSize(S);
      If Sz = -2 Then
      Begin
        FbDir := S + '\'; FbFill;
      End
      Else If (Not FbSave) And (Sz < 0) Then
        Dummy := WinMessageBox(HWND_DESKTOP, FbFrame, Z('Fichier introuvable : ' + S), Z2('Piscine'), 0,
                               MB_OK Or MB_WARNING Or MB_MOVEABLE)
      Else
      Begin
        If FbSave And (Pos('.', Copy(S, Length(S) - 4, 5)) = 0) Then S := S + '.' + FbExt;
        FbRes := S;
        R := True;
      End;
    End;
  End;
  FbChoose := R;
End;

Function FbProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var P, Fl, Vk, I, K : LongInt; Rc : Array[0..3] Of LongInt; S : String;
Begin
  FbProc := 0;
  Case Msg Of
    WM_PAINT :
      Begin
        P := WinBeginPaint(H, 0, 0);
        If P <> 0 Then
        Begin
          Dummy := WinQueryWindowRect(H, LongInt(@Rc));
          Dummy := WinFillRect(P, LongInt(@Rc), CLR_PALEGRAY);
          DlgPaintBegin(P, Rc[3]);
          TextT(10, 6, 'Nom du fichier :', CLR_BLACK, CLR_PALEGRAY);
          S := 'Dossier : ' + FbDir;
          If FbFilt Then S := S + '*.' + FbExt Else S := S + FbMask;
          TextT(10, 54, Cut(S, (FbW - 20) Div 8), CLR_DARKBLUE, CLR_PALEGRAY);
          DlgPaintEnd;
          Dummy := WinEndPaint(P);
        End;
      End;
    WM_ERASEBACKGROUND : FbProc := 0;
    WM_CONTROL :
      Begin
        K := Hi16(Mp1);
        If Lo16(Mp1) = 102 Then
        Begin
          I := WinSendMsg(FbList, LM_QUERYSELECTION, -1, 0);
          If (I >= 0) And (I < FbN) Then
          Begin
            If K = LN_ENTER Then
            Begin
              If FbChoose(FbItem[I]) Then
              Begin
                FbOk := True; ModalDone := 1;
              End;
            End
            Else If (K = LN_SELECT) And (FbItem[I][1] <> '[') Then
              Dummy := WinSetWindowText(FbName, Z(FbItem[I]));
          End;
        End
        Else If Lo16(Mp1) = 103 Then
        Begin
          FbFilt := WinSendMsg(FbChkH, BM_QUERYCHECK, 0, 0) <> 0;
          If FbFilt Then FbMask := '*.*';
          FbFill;
        End;
      End;
    WM_COMMAND :
      Case Lo16(Mp1) Of
        1 :
          If CtlText(FbName) <> '' Then
          Begin
            If FbChoose(CtlText(FbName)) Then
            Begin
              FbOk := True; ModalDone := 1;
            End;
          End
          Else
          Begin
            I := WinSendMsg(FbList, LM_QUERYSELECTION, -1, 0);
            If (I >= 0) And (I < FbN) Then
              If FbChoose(FbItem[I]) Then
              Begin
                FbOk := True; ModalDone := 1;
              End;
          End;
      Else
        ModalDone := 1;
      End;
    WM_CHAR :
      Begin
        Fl := Lo16(Mp1); Vk := Hi16(Mp2);
        If ((Fl And KC_KEYUP) = 0) And ((Fl And KC_VIRTUALKEY) <> 0) And ((Vk = VK_ENTER) Or (Vk = VK_NEWLINE)) Then
          Dummy := WinPostMsg(H, WM_COMMAND, 1, 0)
        Else If ((Fl And KC_KEYUP) = 0) And ((Fl And KC_VIRTUALKEY) <> 0) And (Vk = VK_ESC) Then ModalDone := 1
        Else FbProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
      End;
    WM_CLOSE : ModalDone := 1;
  Else
    FbProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

{ Save : enregistrer (sinon ouvrir) ; Ext : PSC ou TXT ; Path : nom
  propose, puis choisi }
Function FileBox(Title, Ext : String; Save : Boolean; Var Path : String) : Boolean;
Var I : LongInt; S : String;
Begin
  FileBox := False;
  FbSave := Save; FbExt := Ext;
  Path := Trim(Path);
  I := Length(Path);
  While (I > 0) And (Path[I] <> '\') Do Dec(I);
  FbDir := Copy(Path, 1, I);
  If (Length(FbDir) < 3) Or (FbDir[2] <> ':') Then FbDir := LastDir;
  If (Length(FbDir) < 3) Or (FbDir[2] <> ':') Then FbDir := 'C:\';
  If PathSize(Copy(FbDir, 1, MaxI(3, Length(FbDir) - 1))) <> -2 Then FbDir := Copy(FbDir, 1, 3);
  S := Copy(Path, I + 1, 255);
  If Pos('*', S) > 0 Then S := '';
  FbMask := '*.*';
  FbFilt := True;
  ModalDone := 0; FbOk := False; FbRes := '';
  FbFrame := DlgFrame('PsFile', Title, FbW, FbH, FbClient);
  If FbFrame = 0 Then Exit;
  FbName := MkEf(FbClient, 10, FbH - 50, FbW - 20, 101, 250, S);
  FbList := MkCtl(FbClient, WC_LISTBOX, '', WS_TABSTOP Or WS_GROUP, 10, 76, FbW - 20, FbH - 160, 102);
  FbChkH := MkCtl(FbClient, WC_BUTTON, 'Seulement les fichiers *.' + Ext, WS_TABSTOP Or WS_GROUP Or BS_AUTOCHECKBOX,
                  10, 46, FbW - 20, 20, 103);
  Gray(FbChkH);
  Dummy := WinSendMsg(FbChkH, BM_SETCHECK, 1, 0);
  If Save Then S := 'Enregistrer' Else S := 'Ouvrir';
  Dummy := MkBtn(FbClient, S, 10, 10, 110, 1, True);
  Dummy := MkBtn(FbClient, 'Annuler', 128, 10, 90, 2, False);
  FbFill;
  If Save Then ModalLoop(FbFrame, FbName) Else ModalLoop(FbFrame, FbList);
  ModalEnd(FbFrame);
  FbFrame := 0; FbClient := 0;
  If FbOk And (FbRes <> '') Then
  Begin
    Path := FbRes;
    I := Length(FbRes);
    While (I > 0) And (FbRes[I] <> '\') Do Dec(I);
    LastDir := Copy(FbRes, 1, I);
    FileBox := True;
  End;
End;

{ ==================================================================== }
{ Fenetre d'aide (pages, illustration)                                  }
{ ==================================================================== }

Const
  HMAX = 120; HPP = 22;

Var
  HelpN, HelpFr, HelpCl, HelpPage, HelpPic, HelpPrev, HelpNext : LongInt;
  HelpL : Array[0..HMAX - 1] Of String[74];

Procedure HL(S : String);
Begin
  If HelpN < HMAX Then
  Begin
    HelpL[HelpN] := S;
    Inc(HelpN);
  End;
End;

{ ligne coupee en morceaux de 70 caracteres }
Procedure HW(S : String);
Var B : LongInt;
Begin
  While Length(S) > 70 Do
  Begin
    B := 71;
    While (B > 1) And (S[B] <> ' ') Do Dec(B);
    If B <= 1 Then B := 71;
    HL(Copy(S, 1, B - 1));
    Delete(S, 1, B);
    If (S <> '') And (S[1] = ' ') Then Delete(S, 1, 1);
    S := '  ' + S;
  End;
  HL(S);
End;

Function HelpPages : LongInt;
Var N : LongInt;
Begin
  N := HelpN;
  If HelpPic <> 0 Then N := N + 8;
  HelpPages := MaxI(1, (N + HPP - 1) Div HPP);
End;

{ schema : piscine, ecumoire, buses, pompe, filtre et thermopompe }
Procedure HelpDrawing(X, Yt : LongInt);
Var K : LongInt;
Begin
  Fill(X, Yt, X + 560, Yt + 120, CLR_DARKGREEN);
  Box(X, Yt, X + 559, Yt + 119, CLR_BLACK);
  Fill(X + 20, Yt + 14, X + 300, Yt + 106, CLR_PALEGRAY);
  Fill(X + 30, Yt + 24, X + 290, Yt + 96, CLR_WHITE);
  Fill(X + 34, Yt + 28, X + 286, Yt + 92, CLR_CYAN);
  Fill(X + 160, Yt + 28, X + 286, Yt + 92, CLR_BLUE);
  Fill(X + 230, Yt + 28, X + 286, Yt + 92, CLR_DARKBLUE);
  For K := 0 To 3 Do GLn(X + 50 + K * 30, Yt + 40 + K * 10, X + 70 + K * 30, Yt + 37 + K * 10, CLR_WHITE);
  { ecumoire, buses, drain }
  Fill(X + 214, Yt + 22, X + 230, Yt + 32, CLR_WHITE);
  Box(X + 214, Yt + 22, X + 230, Yt + 32, CLR_DARKGRAY);
  Disc(X + 100, Yt + 90, 3, CLR_DARKGRAY);
  Disc(X + 180, Yt + 90, 3, CLR_DARKGRAY);
  Fill(X + 252, Yt + 55, X + 262, Yt + 65, CLR_DARKGRAY);
  { equipement }
  Fill(X + 340, Yt + 70, X + 372, Yt + 90, CLR_DARKGRAY);
  Disc(X + 410, Yt + 80, 13, CLR_PALEGRAY);
  Circle(X + 410, Yt + 80, 13, CLR_BLACK);
  Fill(X + 446, Yt + 64, X + 478, Yt + 96, CLR_PALEGRAY);
  Disc(X + 462, Yt + 80, 11, CLR_DARKGRAY);
  { tuyaux }
  GLn(X + 222, Yt + 22, X + 222, Yt + 8, CLR_PALEGRAY);
  GLn(X + 222, Yt + 8, X + 520, Yt + 8, CLR_PALEGRAY);
  GLn(X + 520, Yt + 8, X + 520, Yt + 60, CLR_PALEGRAY);
  GLn(X + 520, Yt + 60, X + 356, Yt + 60, CLR_PALEGRAY);
  GLn(X + 356, Yt + 60, X + 356, Yt + 70, CLR_PALEGRAY);
  GLn(X + 372, Yt + 80, X + 397, Yt + 80, CLR_PALEGRAY);
  GLn(X + 423, Yt + 80, X + 446, Yt + 80, CLR_PALEGRAY);
  GLn(X + 462, Yt + 96, X + 462, Yt + 112, CLR_PALEGRAY);
  GLn(X + 462, Yt + 112, X + 100, Yt + 112, CLR_PALEGRAY);
  GLn(X + 100, Yt + 112, X + 100, Yt + 93, CLR_PALEGRAY);
  TextT(X + 236, Yt + 16, #144'cumoire', CLR_WHITE, CLR_DARKGREEN);
  TextT(X + 40, Yt + 96 - 16, 'buses', CLR_BLACK, CLR_CYAN);
  TextT(X + 180, Yt + 60, 'drain', CLR_WHITE, CLR_BLUE);
  TextT(X + 320, Yt + 92, 'Pompe', CLR_WHITE, CLR_DARKGREEN);
  TextT(X + 384, Yt + 46, 'Filtre', CLR_WHITE, CLR_DARKGREEN);
  TextT(X + 440, Yt + 98, 'Thermopompe', CLR_WHITE, CLR_DARKGREEN);
End;

Function HelpProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Ps, K, Fl, Vk, C, Y0, Ln : LongInt; Rc : Array[0..3] Of LongInt; S : String;
Begin
  HelpProc := 0;
  Case Msg Of
    WM_PAINT :
      Begin
        Ps := WinBeginPaint(H, 0, 0);
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        Dummy := WinFillRect(Ps, LongInt(@Rc), CLR_PALEGRAY);
        DlgPaintBegin(Ps, Rc[3]);
        Y0 := 8;
        If (HelpPic <> 0) And (HelpPage = 0) Then
        Begin
          HelpDrawing(20, 8);
          Y0 := 136;
        End;
        Ln := HPP;
        If (HelpPic <> 0) And (HelpPage = 0) Then Ln := HPP - 8;
        Fill(10, Y0, Rc[2] - 10, Y0 + 6 + HPP * 16 - (HPP - Ln) * 16, CLR_WHITE);
        Bevel(9, Y0 - 1, Rc[2] - 10, Y0 + 6 + Ln * 16, False);
        For K := 0 To Ln - 1 Do
        Begin
          C := HelpPage * HPP + K;
          If (HelpPic <> 0) And (HelpPage > 0) Then C := C - 8;
          If (C < 0) Or (C >= HelpN) Then Continue;
          S := HelpL[C];
          Fl := CLR_BLACK;
          If (S <> '') And (S[1] = '*') Then
          Begin
            Delete(S, 1, 1);
            Fl := CLR_DARKBLUE;
          End;
          TextT(16, Y0 + 2 + K * 16, S, Fl, CLR_WHITE);
        End;
        If HelpPages > 1 Then
          TextT(Rc[2] - 120, Rc[3] - 26, 'Page ' + IStr(HelpPage + 1) + '/' + IStr(HelpPages), CLR_DARKGRAY,
                CLR_PALEGRAY);
        DlgPaintEnd;
        Dummy := WinEndPaint(Ps);
      End;
    WM_ERASEBACKGROUND : HelpProc := 0;
    WM_COMMAND :
      Case Lo16(Mp1) Of
        ID_PREV :
          If HelpPage > 0 Then
          Begin
            Dec(HelpPage);
            Dummy := WinInvalidateRect(H, 0, 1);
          End;
        ID_NEXT :
          If HelpPage < HelpPages - 1 Then
          Begin
            Inc(HelpPage);
            Dummy := WinInvalidateRect(H, 0, 1);
          End;
      Else
        ModalDone := 1;
      End;
    WM_CHAR :
      Begin
        Fl := Lo16(Mp1); Vk := Hi16(Mp2);
        If ((Fl And KC_KEYUP) = 0) And ((Fl And KC_VIRTUALKEY) <> 0) And
           ((Vk = VK_ENTER) Or (Vk = VK_NEWLINE) Or (Vk = VK_ESC)) Then
        Begin
          ModalDone := 1;
          HelpProc := 1;
        End
        Else If ((Fl And KC_KEYUP) = 0) And ((Fl And KC_VIRTUALKEY) <> 0) And (Vk = VK_PAGEDOWN) Then
          Dummy := WinPostMsg(H, WM_COMMAND, ID_NEXT, 0)
        Else If ((Fl And KC_KEYUP) = 0) And ((Fl And KC_VIRTUALKEY) <> 0) And (Vk = VK_PAGEUP) Then
          Dummy := WinPostMsg(H, WM_COMMAND, ID_PREV, 0)
        Else HelpProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
      End;
    WM_CLOSE : ModalDone := 1;
  Else
    HelpProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

Procedure HelpRun(Title : String);
Var W, H, B, N : LongInt;
Begin
  If HelpPic <> 0 Then
  Begin
    { 8 lignes de moins sur la premiere page (dessin) }
    N := HelpN + 8;
  End
  Else N := HelpN;
  W := 616;
  If N > HPP Then H := 14 + HPP * 16 + 46 Else H := 14 + MaxI(N, 3) * 16 + 46;
  If HelpPic <> 0 Then H := 14 + HPP * 16 + 46;
  HelpPage := 0;
  ModalDone := 0;
  HelpFr := DlgFrame('PsHelp', Title, W, H, HelpCl);
  If HelpFr = 0 Then Exit;
  B := MkBtn(HelpCl, 'OK', 12, 8, 96, ID_OK, True);
  If N > HPP Then
  Begin
    HelpPrev := MkBtn(HelpCl, '< Pr'#130'c.', 116, 8, 96, ID_PREV, False);
    HelpNext := MkBtn(HelpCl, 'Suiv. >', 220, 8, 96, ID_NEXT, False);
  End;
  Dummy := WinInvalidateRect(HelpCl, 0, 1);
  ModalLoop(HelpFr, B);
  ModalEnd(HelpFr);
  HelpPic := 0;
End;

{ ==================================================================== }
{ Proprietes : modification                                             }
{ ==================================================================== }

Procedure SetTitle;
Var S : String;
Begin
  If Frame = 0 Then Exit;
  If FilePath = '' Then S := 'Piscine - Sans titre' Else S := 'Piscine - ' + BaseName(FilePath);
  Dummy := WinSetWindowText(Frame, Z(S));
End;

Procedure MCheck(Id : LongInt; On : Boolean);
Begin
  If MenuHw = 0 Then Exit;
  If On Then Dummy := WinSendMsg(MenuHw, MM_SETITEMATTR, Id Or (1 Shl 16), MIA_CHECKED Or (MIA_CHECKED Shl 16))
  Else Dummy := WinSendMsg(MenuHw, MM_SETITEMATTR, Id Or (1 Shl 16), MIA_CHECKED);
End;

Procedure CheckMenus;
Begin
  MCheck(CM_IMP, PUnit = 0);
  MCheck(CM_MET, PUnit = 1);
  MCheck(CM_DIMS, ShowDims <> 0);
  MCheck(CM_GRID, ShowGrid <> 0);
  MCheck(CM_EQUIP, ShowEquip <> 0);
  MCheck(CM_NORTH, ShowNorth <> 0);
End;

{ choix encore valides apres un changement }
Procedure FixSel;
Begin
  BuildTree;
  BuildProps;
  If TreeRowOf(TreeSel) < 0 Then
  Begin
    If (TreeSel >= 0) And (TreeSel < NM) Then TreeSel := 100 + MGroup[TreeSel]
    Else TreeSel := 100;
  End;
  If PropRowOf(PropSel) < 0 Then
  Begin
    If PropSel = P_DIAM Then PropSel := P_LONG
    Else If (PropSel = P_LONG) Or (PropSel = P_LARG) Or (PropSel = P_BRASA) Or (PropSel = P_BRASB) Then PropSel := P_DIAM
    Else PropSel := P_TYPE;
    If PropRowOf(PropSel) < 0 Then PropSel := P_TYPE;
  End;
  If TreeTop > MaxI(0, NR - TreeVis) Then TreeTop := MaxI(0, NR - TreeVis);
  If PropTop > MaxI(0, NPR - PropVis) Then PropTop := MaxI(0, NPR - PropVis);
End;

{ apres toute modification de la piscine }
Procedure Changed;
Begin
  Dirty := 1;
  Recalc;
  RenderView;
  FixSel;
  CheckMenus;
  Redraw;
End;

{ apres un entretien (la vue ne change pas) }
Procedure Changed2;
Begin
  Dirty := 1;
  FixSel;
  Redraw;
End;

Procedure Bad(S : String);
Begin
  ShowMsg(S, 'Piscine', MB_OK Or MB_WARNING);
End;

Function ListOf(P : LongInt) : LongInt;
Begin
  Case P Of
    P_TYPE : ListOf := L_TYPE;
    P_FORME : ListOf := L_FORME;
    P_REV : ListOf := L_REV;
    P_UNIT : ListOf := L_UNIT;
    P_SUN : ListOf := L_SUN;
    P_DES : ListOf := L_DES;
    P_FILT : ListOf := L_FILT;
  Else
    ListOf := 0;
  End;
End;

Function GetList(P : LongInt) : LongInt;
Begin
  Case P Of
    P_TYPE : GetList := PType;
    P_FORME : GetList := PForme;
    P_REV : GetList := PRev;
    P_UNIT : GetList := PUnit;
    P_SUN : GetList := PSun;
    P_DES : GetList := PDes;
    P_FILT : GetList := PFilt;
  Else
    GetList := 0;
  End;
End;

Procedure SetList(P, V : LongInt);
Begin
  Case P Of
    P_TYPE :
      Begin
        If (V = T_HORSTERRE) And (PType <> T_HORSTERRE) And (PPMax > 2000) Then PPMax := 1829;
        If (V = T_CREUSEE) And (PType <> T_CREUSEE) And (PPMax < 2000) Then PPMax := 2438;
        PType := Clip(V, 0, NTYPE - 1);
      End;
    P_FORME : PForme := Clip(V, 0, NFORME - 1);
    P_REV : PRev := Clip(V, 0, NREV - 1);
    P_UNIT : PUnit := Clip(V, 0, NUNIT - 1);
    P_SUN : PSun := Clip(V, 0, NSUN - 1);
    P_DES : PDes := Clip(V, 0, NDES - 1);
    P_FILT :
      Begin
        PFilt := Clip(V, 0, NFILT - 1);
        If PFilt = 2 Then MFreq[M_FIL] := 30 Else MFreq[M_FIL] := 14;
      End;
  End;
End;

Procedure SetBool(P, V : LongInt);
Begin
  Case P Of
    P_PENTE :
      Begin
        PPente := V;
        If (V <> 0) And (PPMax <= PProf) Then PPMax := PProf + 610;
      End;
    P_TOILE : PToile := V;
    P_POMPE : PPompe := V;
    P_THERMO : PThermo := V;
    P_LUM : PLum := V;
  End;
End;

{ valeur en texte d'une propriete, pour la saisie }
Function EditValue(P : LongInt) : String;
Begin
  Case P Of
    P_TEXT : EditValue := IStr(PTExt);
    P_TEAU : EditValue := IStr(PTEau);
    P_POMPEW : EditValue := PumpStr;
    P_THERMOP : EditValue := HeatStr;
    P_TARIF : EditValue := FmtFix(PTarif, 4);
  Else
    EditValue := PropValue(P);
  End;
End;

Function EditHint(P : LongInt) : String;
Begin
  Case PropKind[P] Of
    PK_LEN : EditHint := 'ex. 24 pi, 4''6", 7,3 m';
    PK_TEMP : EditHint := #248'C (ou 72 F)';
    PK_DATE : EditHint := 'JJ/MM/AAAA';
  Else
    Case P Of
      P_POMPEW : EditHint := 'W ou HP (1 HP = 1066 W)';
      P_POMPEH, P_LUMH : EditHint := 'heures par jour';
      P_THERMOP : EditHint := 'BTU/h ou kW';
      P_COP : EditHint := 'ex. 5,0';
      P_LUMW : EditHint := 'W (DEL 40 W, halog'#138'ne 300 W)';
      P_TARIF : EditHint := '$ par kWh';
    Else
      EditHint := '';
    End;
  End;
End;

{ lire S dans la propriete P ; Err : message si refus }
Function SetPropStr(P : LongInt; S : String; Var Err : String) : Boolean;
Var V, Lo, Hi : LongInt; U : String; Ok : Boolean;
Begin
  SetPropStr := False;
  Err := PropName[P] + ' : valeur invalide (' + S + ').';
  Ok := False;
  Case PropKind[P] Of
    PK_TEXT :
      Begin
        PNom := Copy(Trim(S), 1, 40);
        Ok := True;
      End;
    PK_LEN :
      If ParseLen(S, V) Then
      Begin
        Case P Of
          P_DIAM :
            Begin
              Lo := 1800; Hi := 15000;
            End;
          P_LONG :
            Begin
              Lo := 1800; Hi := 30000;
            End;
          P_LARG :
            Begin
              Lo := 1200; Hi := 15000;
            End;
          P_PROF :
            Begin
              Lo := 600; Hi := 3000;
            End;
          P_PMAX :
            Begin
              Lo := 900; Hi := 4000;
            End;
        Else
          Lo := 600; Hi := 15000;
        End;
        If (V < Lo) Or (V > Hi) Then Err := PropName[P] + ' : entre ' + FmtLen(Lo) + ' et ' + FmtLen(Hi) + '.'
        Else
        Begin
          Case P Of
            P_DIAM : PDiam := V;
            P_LONG : PLong_ := V;
            P_LARG : PLarg := V;
            P_BRASA : PBrasA := V;
            P_BRASB : PBrasB := V;
            P_PROF : PProf := V;
            P_PMAX : PPMax := V;
          End;
          Ok := True;
        End;
      End;
    PK_TEMP :
      If ParseTemp(S, V) Then
      Begin
        If P = P_TEXT Then PTExt := V
        Else If (V >= 10) And (V <= 40) Then PTEau := V
        Else V := -999;
        Ok := V <> -999;
        If Not Ok Then Err := 'Temp'#130'rature de l''eau : entre 10 et 40 '#248'C.';
      End;
    PK_DATE :
      If ParseDate(S, V) And (V <> 0) Then
      Begin
        If P = P_OUV Then POuv := V Else PFer := V;
        Ok := True;
      End;
    PK_NUM :
      Begin
        U := UnitPart(S);
        Case P Of
          P_POMPEW :
            If ParseFix(S, 2, V) Then
            Begin
              If (Pos('hp', U) > 0) Or (Pos('cv', U) > 0) Or ((U = '') And (V <= 1000)) Then V := RoundL(V / 100.0 * 1066.0)
              Else If Pos('kw', U) > 0 Then V := RoundL(V / 100.0 * 1000.0)
              Else V := RoundL(V / 100.0);
              If (V >= 50) And (V <= 5000) Then
              Begin
                PPompeW := V; Ok := True;
              End
              Else Err := 'Puissance de la pompe : de 50 '#133' 5000 W.';
            End;
          P_POMPEH, P_LUMH :
            If ParseFix(S, 1, V) And (V >= 0) And (V <= 240) Then
            Begin
              If P = P_POMPEH Then PPompeH := V Else PLumH := V;
              Ok := True;
            End
            Else Err := 'Dur'#130'e : de 0 '#133' 24 heures par jour.';
          P_THERMOP :
            If ParseFix(S, 1, V) Then
            Begin
              If (Pos('kw', U) > 0) Or ((U = '') And (V < 1000)) Then V := RoundL(V / 10.0 * 3412.14)
              Else V := RoundL(V / 10.0);
              If (V >= 0) And (V <= 300000) Then
              Begin
                PThermoBTU := V; Ok := True;
              End
              Else Err := 'Puissance de chauffe : au plus 300 000 BTU/h.';
            End;
          P_COP :
            If ParseFix(S, 1, V) And (V >= 10) And (V <= 150) Then
            Begin
              PThermoCOP := V; Ok := True;
            End
            Else Err := 'COP : de 1,0 '#133' 15,0.';
          P_LUMW :
            If ParseFix(S, 0, V) And (V >= 0) And (V <= 2000) Then
            Begin
              PLumW := V; Ok := True;
            End;
          P_TARIF :
            If ParseFix(S, 4, V) Then
            Begin
              If V > 50000 Then V := V Div 100;
              If (V >= 0) And (V <= 50000) Then
              Begin
                PTarif := V; Ok := True;
              End;
            End;
        End;
      End;
  End;
  SetPropStr := Ok;
End;

{ explication d'une valeur calculee }
Procedure CalcInfo(P : LongInt);
Var S : String;
Begin
  Case P Of
    C_SURF : S := 'Surface de l''eau selon la forme et les dimensions (haricot : int'#130'gration num'#130'rique).';
    C_VOL, C_VOLUS, C_VOLIMP :
      S := 'Volume = surface x profondeur moyenne ; 1 gal US = 3,785 L, 1 gal imp. = 4,546 L.';
    C_PERTES : S := 'Pertes = surface x U x (Teau - Text) x 24 h ; U = 15 W/m2.C sans toile, 7,5 avec la toile solaire.';
    C_SOLAIRE : S := 'Apport solaire absorb'#130' : 3,0 (plein soleil), 1,8 (mi-ombre) ou 0,6 (ombrag'#130') kWh/m2 par jour.';
    C_CHAUFFE : S := 'Besoin de chauffe = pertes - apport solaire (au moins 0).';
    C_HPH : S := 'Heures de la thermopompe = besoin de chauffe / puissance de chauffe (au plus 24 h).';
    C_COPR : S := 'COP r'#130'el = COP x (1 - 0,025 x (26 - Text)) : il baisse quand l''air refroidit.';
    C_MISE : S := 'Mise en temp'#130'rature depuis la temp'#130'rature ext'#130'rieure : volume x 1,163 Wh/L.C x dT / puissance.';
    C_EVAP : S := #144'vaporation : environ 6 mm par jour sans toile, 1,5 mm avec la toile solaire.';
    C_SAISON : S := 'Co'#150't de la saison = co'#150't par jour x jours entre l''ouverture et la fermeture.';
  Else
    S := '';
  End;
  If S <> '' Then ShowMsg(S + ' (Aide -> Formules utilis'#130'es)', PropName[P], MB_OK Or MB_INFORMATION);
End;

Procedure ToggleProp(P : LongInt);
Begin
  If PropKind[P] <> PK_BOOL Then Exit;
  If BoolProp(P) <> 0 Then SetBool(P, 0) Else SetBool(P, 1);
  Changed;
End;

Procedure EditProp(P : LongInt);
Var Err : String;
Begin
  If (P < 0) Or (P >= NPROP) Then Exit;
  Case PropKind[P] Of
    PK_BOOL : ToggleProp(P);
    PK_CALC : CalcInfo(P);
    PK_LIST :
      Begin
        FormBegin('Modifier : ' + PropName[P], '');
        FCombo(PropName[P], ListOf(P), GetList(P), 260);
        If FormRun Then
          If FSel[0] <> GetList(P) Then
          Begin
            SetList(P, FSel[0]);
            Changed;
          End;
      End;
  Else
    FormBegin('Modifier : ' + PropName[P], '');
    If PropKind[P] = PK_TEXT Then FText(PropName[P], PNom, 40, 330, '')
    Else FText(PropName[P], EditValue(P), 24, 150, EditHint(P));
    If FormRun Then
    Begin
      If SetPropStr(P, FVal[0], Err) Then Changed Else Bad(Err);
    End;
  End;
End;

{ formulaires groupes (menu Edition) }
Procedure FPropText(P : LongInt);
Begin
  If PropKind[P] = PK_TEXT Then FText(PropName[P], PNom, 40, 330, '')
  Else FText(PropName[P], EditValue(P), 24, 150, EditHint(P));
End;

Procedure ApplyText(K, P : LongInt; Var Errs : String);
Var Err : String;
Begin
  If FVal[K] = EditValue(P) Then Exit;
  If Not SetPropStr(P, FVal[K], Err) Then
    If Errs = '' Then Errs := Err;
End;

Procedure EditPool;
Var Errs : String; NewUnit : LongInt;
Begin
  FormBegin('Propri'#130't'#130's de la piscine', 'Les longueurs s'''#130'crivent 24 pi, 4''6", 4 pi 6 po, 7,3 m ou 730 cm.');
  FPropText(P_NOM);                                       { 0 }
  FCombo('Type', L_TYPE, PType, 200);                     { 1 }
  FCombo('Forme', L_FORME, PForme, 200);                  { 2 }
  FCombo('Rev'#136'tement', L_REV, PRev, 200);             { 3 }
  FCombo('Unit'#130's', L_UNIT, PUnit, 200);              { 4 }
  FText('Diam'#138'tre (ronde)', FmtLen(PDiam), 24, 150, '');      { 5 }
  FText('Longueur', FmtLen(PLong_), 24, 150, '');                  { 6 }
  FText('Largeur', FmtLen(PLarg), 24, 150, '');                    { 7 }
  FText('Bras : largeur', FmtLen(PBrasA), 24, 150, 'en L et en U');{ 8 }
  FText('Bras : longueur', FmtLen(PBrasB), 24, 150, 'en L');       { 9 }
  FText('Profondeur', FmtLen(PProf), 24, 150, '4 pi par d'#130'faut'); { 10 }
  FCheck('Fond inclin'#130' (partie profonde)', PPente <> 0);        { 11 }
  FText('Profondeur max.', FmtLen(PPMax), 24, 150, 'fond inclin'#130); { 12 }
  If Not FormRun Then Exit;
  Errs := '';
  PNom := Copy(FVal[0], 1, 40);
  If FVal[5] <> FmtLen(PDiam) Then ApplyText(5, P_DIAM, Errs);
  ApplyText(6, P_LONG, Errs);
  ApplyText(7, P_LARG, Errs);
  ApplyText(8, P_BRASA, Errs);
  ApplyText(9, P_BRASB, Errs);
  ApplyText(10, P_PROF, Errs);
  ApplyText(12, P_PMAX, Errs);
  SetList(P_TYPE, FSel[1]);
  SetList(P_FORME, FSel[2]);
  SetList(P_REV, FSel[3]);
  NewUnit := FSel[4];
  SetBool(P_PENTE, FSel[11]);
  PUnit := NewUnit;
  Changed;
  If Errs <> '' Then Bad(Errs);
End;

Procedure EditWater;
Var Errs : String;
Begin
  FormBegin('Eau et climat', 'La temp'#130'rature ext'#130'rieure et l''exposition au soleil servent au calcul de la chauffe.');
  FPropText(P_TEXT);
  FPropText(P_TEAU);
  FCombo('Exposition', L_SUN, PSun, 200);
  FCheck('Toile solaire', PToile <> 0);
  FCombo('D'#130'sinfection', L_DES, PDes, 200);
  If Not FormRun Then Exit;
  Errs := '';
  ApplyText(0, P_TEXT, Errs);
  ApplyText(1, P_TEAU, Errs);
  SetList(P_SUN, FSel[2]);
  PToile := FSel[3];
  SetList(P_DES, FSel[4]);
  Changed;
  If Errs <> '' Then Bad(Errs);
End;

Procedure EditEquip;
Var Errs : String;
Begin
  FormBegin(#144'quipement', 'Pompe de filtration, thermopompe et '#130'clairage (consommation dans la barre d'''#130'tat).');
  FCheck('Pompe de filtration branch'#130'e', PPompe <> 0);   { 0 }
  FPropText(P_POMPEW);                                       { 1 }
  FPropText(P_POMPEH);                                       { 2 }
  FCombo('Filtre', L_FILT, PFilt, 200);                      { 3 }
  FCheck('Thermopompe branch'#130'e', PThermo <> 0);         { 4 }
  FPropText(P_THERMOP);                                      { 5 }
  FPropText(P_COP);                                          { 6 }
  FCheck(#144'clairage (projecteur)', PLum <> 0);            { 7 }
  FPropText(P_LUMW);                                         { 8 }
  FPropText(P_LUMH);                                         { 9 }
  If Not FormRun Then Exit;
  Errs := '';
  PPompe := FSel[0];
  ApplyText(1, P_POMPEW, Errs);
  ApplyText(2, P_POMPEH, Errs);
  SetList(P_FILT, FSel[3]);
  PThermo := FSel[4];
  ApplyText(5, P_THERMOP, Errs);
  ApplyText(6, P_COP, Errs);
  PLum := FSel[7];
  ApplyText(8, P_LUMW, Errs);
  ApplyText(9, P_LUMH, Errs);
  Changed;
  If Errs <> '' Then Bad(Errs);
End;

Procedure EditElec;
Var Errs : String;
Begin
  FormBegin(#144'lectricit'#130' et saison', 'Tarif par d'#130'faut : prix r'#130'sidentiel au Qu'#130'bec au-del'#133' de la premi'#138're tranche (modifiable).');
  FPropText(P_TARIF);
  FPropText(P_OUV);
  FPropText(P_FER);
  If Not FormRun Then Exit;
  Errs := '';
  ApplyText(0, P_TARIF, Errs);
  ApplyText(1, P_OUV, Errs);
  ApplyText(2, P_FER, Errs);
  Changed;
  If Errs <> '' Then Bad(Errs);
End;

{ ==================================================================== }
{ Entretiens : boites de dialogue                                       }
{ ==================================================================== }

Function SelItem : LongInt;
Begin
  If (TreeSel >= 0) And (TreeSel < NM) Then SelItem := TreeSel Else SelItem := -1;
End;

Procedure DoDone;
Var I : LongInt;
Begin
  I := SelItem;
  If I < 0 Then
  Begin
    Bad('Choisissez d''abord un entretien dans l''arbre (une branche regroupe plusieurs entretiens).');
    Exit;
  End;
  MarkDone(I, Today);
  Changed2;
End;

{ lecture d'une mesure (x 10) ; faux si vide ou invalide }
Function ReadMeasure(I : LongInt; S : String; Var V : LongInt; Var Err : String) : Boolean;
Begin
  ReadMeasure := False;
  Err := '';
  If Trim(S) = '' Then Exit;
  If Not ParseFix(S, 1, V) Then
  Begin
    Err := ItName(I) + ' : mesure invalide (' + S + ').';
    Exit;
  End;
  If (V < 0) Or ((I = M_PH) And ((V < 40) Or (V > 110))) Or (V > 1000000) Then
  Begin
    Err := ItName(I) + ' : mesure hors des limites (' + S + ').';
    Exit;
  End;
  ReadMeasure := True;
End;

Procedure DoNote;
Var I, K, D, V : LongInt; Err : String;
Begin
  BuildItemMap;
  K := 0;
  For I := 0 To NItemMap - 1 Do
    If ItemMap[I] = TreeSel Then K := I;
  FormBegin('Noter un entretien', 'Choisissez l''entretien fait et sa date ; la mesure est facultative (analyses de l''eau).');
  FCombo('Entretien', L_ITEM, K, 300);
  FText('Date', DStr(Today), 12, 120, 'JJ/MM/AAAA');
  FText('Mesure', '', 12, 120, 'ppm (pH sans unit'#130')');
  If Not FormRun Then Exit;
  I := ItemMap[Clip(FSel[0], 0, NItemMap - 1)];
  If Not ParseDate(FVal[1], D) Or (D = 0) Then
  Begin
    Bad('Date invalide : ' + FVal[1]);
    Exit;
  End;
  If (MMeas[I] <> 0) And ReadMeasure(I, FVal[2], V, Err) Then SetMeasure(I, V, D)
  Else
  Begin
    If Err <> '' Then Bad(Err);
    MarkDone(I, D);
  End;
  TreeSel := I;
  If GOpen[MGroup[I]] = 0 Then GOpen[MGroup[I]] := 1;
  Changed2;
End;

{ resultat d'une analyse : ce qu'il faut corriger }
Procedure ShowCorrections(D : LongInt);
Var I, N : LongInt; S : String;
Begin
  HelpN := 0;
  HL('*Analyse de l''eau du ' + DStr(D) + ' (volume : ' + Vol10(CVol) + ' L)');
  HL('');
  N := 0;
  For I := 0 To M_SEL Do
    If ItVisible(I) And (MVal[I] >= 0) And (MValD[I] = D) Then
    Begin
      S := ItName(I) + ' : ' + MeasStr(I, MVal[I]) + ' (cible ' + TargetStr(I) + ') : ' + Verdict(I);
      HW(S);
      If Correction(I) <> '' Then
      Begin
        HW('  ' + Correction(I));
        Inc(N);
      End;
    End;
  HL('');
  If N = 0 Then HL('*L''eau est '#130'quilibr'#130'e : rien '#133' corriger.')
  Else
  Begin
    HL('*Ordre conseill'#130' : alcalinit'#130', puis pH, puis chlore.');
    HW('Quantit'#130's th'#130'oriques (estimations) : suivre l'''#130'tiquette du produit, ajouter en plusieurs fois, ' +
       'filtration en marche, et mesurer de nouveau apr'#138's 6 heures.');
  End;
  HelpRun('R'#130'sultat de l''analyse');
End;

Procedure DoAnalyse;
Var I, K, D, V : LongInt; Map : Array[0..M_SEL] Of LongInt; Err, Errs : String; Any : Boolean;
Begin
  FormBegin('Saisir une analyse de l''eau', 'Entrez les valeurs mesur'#130'es (bandelette ou trousse) ; ' +
            'laissez vide ce qui n''a pas '#130't'#130' mesur'#130'.');
  K := 0;
  For I := 0 To M_SEL Do
    If ItVisible(I) Then
    Begin
      Map[K] := I;
      FText(ItName(I), '', 12, 120, 'cible ' + TargetStr(I));
      Inc(K);
    End;
  FText('Date', DStr(Today), 12, 120, 'JJ/MM/AAAA');
  If Not FormRun Then Exit;
  If Not ParseDate(FVal[K], D) Or (D = 0) Then
  Begin
    Bad('Date invalide : ' + FVal[K]);
    Exit;
  End;
  Errs := ''; Any := False;
  For I := 0 To K - 1 Do
    If ReadMeasure(Map[I], FVal[I], V, Err) Then
    Begin
      SetMeasure(Map[I], V, D);
      Any := True;
    End
    Else If (Err <> '') And (Errs = '') Then Errs := Err;
  If Errs <> '' Then Bad(Errs);
  If Not Any Then Exit;
  GOpen[0] := 1;
  Changed2;
  ShowCorrections(D);
End;

{ fiche d'un entretien : dernier entretien, frequence, mesure }
Procedure ItemFiche(I : LongInt);
Var S, Err : String; D, V, F, KF, KM, KD : LongInt;
Begin
  If (I < 0) Or (I >= NM) Then Exit;
  FormBegin('Fiche : ' + ItLong(I), Advice(I));
  If MMeas[I] <> 0 Then FIntroAdd('Cible : ' + TargetStr(I) + ' ; prochain : ' + DStr(ItDue(I)) + ' (' + DueText(I) + ')')
  Else FIntroAdd('Prochain : ' + DStr(ItDue(I)) + ' (' + DueText(I) + ')');
  If MLast[I] = 0 Then S := '' Else S := DStr(MLast[I]);
  FText('Fait le', S, 12, 120, 'JJ/MM/AAAA');
  KD := 0; KF := -1; KM := -1;
  If I < M_OUV Then
  Begin
    FText('Fr'#130'quence', IStr(MFreq[I]), 6, 120, 'jours');
    KF := FN - 1;
  End;
  If MMeas[I] <> 0 Then
  Begin
    If MVal[I] >= 0 Then S := MeasStr(I, MVal[I]) Else S := '';
    FText('Derni'#138're mesure', S, 12, 120, 'cible ' + TargetStr(I));
    KM := FN - 1;
  End;
  FCheck('Fait aujourd''hui (' + DStr(Today) + ')', False);
  If Not FormRun Then Exit;
  If Not ParseDate(FVal[KD], D) Then
  Begin
    Bad('Date invalide : ' + FVal[KD]);
    Exit;
  End;
  MLast[I] := D;
  If KF >= 0 Then
    If ValI(FVal[KF], F) And (F >= 1) And (F <= 365) Then MFreq[I] := F Else Bad('Fr'#130'quence : de 1 '#133' 365 jours.');
  If KM >= 0 Then
  Begin
    If MVal[I] >= 0 Then S := MeasStr(I, MVal[I]) Else S := '';
    If FVal[KM] <> S Then
    Begin
      If Trim(FVal[KM]) = '' Then MVal[I] := -1
      Else If ReadMeasure(I, FVal[KM], V, Err) Then SetMeasure(I, V, MaxI(D, Today * Ord(D = 0)))
      Else If Err <> '' Then Bad(Err);
    End;
  End;
  If FSel[FN - 1] <> 0 Then MarkDone(I, Today);
  Dirty := 1;
  Changed2;
End;

Procedure ShowDues;
Var I, J, T, N : LongInt; Ord_ : Array[0..NM - 1] Of LongInt;
Begin
  N := 0;
  For I := 0 To NM - 1 Do
    If ItVisible(I) Then
    Begin
      Ord_[N] := I;
      Inc(N);
    End;
  For I := 1 To N - 1 Do
  Begin
    T := Ord_[I]; J := I - 1;
    While (J >= 0) And (ItDue(Ord_[J]) > ItDue(T)) Do
    Begin
      Ord_[J + 1] := Ord_[J];
      Dec(J);
    End;
    Ord_[J + 1] := T;
  End;
  HelpN := 0;
  HL('*'#144'ch'#130'ances des entretiens (aujourd''hui : ' + DStr(Today) + ')');
  If Not InSeason(Today) Then HL('La saison est ferm'#130'e : les entretiens courants reprendront '#133' l''ouverture.');
  HL('');
  For I := 0 To N - 1 Do
    HL(PadR(DStr(ItDue(Ord_[I])), 12) + PadR(Cut(ItLong(Ord_[I]), 33), 34) + DueText(Ord_[I]));
  HelpRun(#144'ch'#130'ances');
End;

Procedure ShowJournal;
Var I : LongInt;
Begin
  HelpN := 0;
  HL('*Journal des entretiens (' + IStr(NJ) + ' lignes)');
  HL('');
  If NJ = 0 Then HL('Aucun entretien not'#130' pour le moment.');
  For I := NJ - 1 DownTo 0 Do HL(Copy(JTxt[I], 1, 74));
  HelpRun('Journal');
End;

{ ==================================================================== }
{ Aide                                                                  }
{ ==================================================================== }

Procedure HelpMain;
Begin
  HelpN := 0; HelpPic := 1;
  HL('*Piscine - vue a'#130'rienne, propri'#130't'#130's, entretien et consommation');
  HW('Au centre, la vue a'#130'rienne suit les propri'#130't'#130's : forme, dimensions, type (creus'#130'e : terrasse de dalles ; ' +
     'semi-creus'#130'e : terrasse de bois ; hors-terre : paroi), fond inclin'#130' (eau plus fonc'#130'e),');
  HW('  toile solaire (bleu-vert '#133' bulles), '#130'quipement. Dessous, la fiche de l''entretien choisi.');
  HW('A gauche, l''arbre des entretiens : pastille verte ('#133' jour), jaune (aujourd''hui ou demain), rose (mesure hors ' +
     'cible), rouge (en retard), grise (hors saison).');
  HL('');
  HL('*Clavier et souris');
  HL('Tab : changer de panneau (arbre ou propri'#130't'#130's) ; Haut, Bas, Pg. pr'#130'c.,');
  HL('Pg. suiv. : choisir ; Entr'#130'e ou double-clic : modifier la propri'#130't'#130' ou');
  HL('ouvrir la fiche de l''entretien ; Espace : case oui/non, plier une branche ;');
  HL('Gauche, Droite : plier, d'#130'plier ; F5 : fait aujourd''hui ; Ctrl+S :');
  HL('enregistrer ; F1 : cette aide. Double-clic dans la vue : propri'#130't'#130's.');
  HL('');
  HL('*Barre d'''#130'tat');
  HW('Consommation th'#130'orique de la pompe de filtration (et de l'''#130'lectrolyseur au sel) et de la thermopompe, ' +
     'par jour, total par jour et par mois, co'#150't de la saison. Voir Aide -> Formules utilis'#130'es.');
  HL('');
  HL('*Analyses');
  HW('Entretien -> Saisir une analyse de l''eau : entrez les valeurs de la bandelette ; Piscine dit quoi corriger, avec ' +
     'une quantit'#130' th'#130'orique de produit selon le volume d''eau (estimation : suivre l'''#130'tiquette).');
  HL('');
  HL('*Fichier');
  HW('Une piscine est un fichier texte .PSC ; les exemples sont dans C:\PISCINE (HORSTERR.PSC, CREUSEE.PSC, OVALE.PSC). ' +
     #144'dition -> Copier la fiche met toute la fiche dans le presse-papiers.');
  HelpRun('Aide de Piscine');
End;

Procedure HelpFormules;
Begin
  HelpN := 0;
  HL('*Formules utilis'#130'es (estimations)');
  HL('*Surface A et volume V');
  HL('  ronde : pi x D'#253' / 4 ; ovale (stade) : (L - W) x W + pi x W'#253' / 4 ;');
  HL('  rectangle : L x W ; en L : L x W + (largeur bras x longueur bras) ;');
  HL('  en U : L x W - (L - 2b) x (W - b), b = largeur des bras ;');
  HL('  haricot : int'#130'gration num'#130'rique sur une grille de 160 x 80.');
  HL('  V = A x profondeur moyenne (fond inclin'#130' : moyenne des deux) ;');
  HL('  1 gal US = 3,78541 L ; 1 gal imp. = 4,54609 L ; 1 pi = 0,3048 m.');
  HL('*Chaleur');
  HL('  pertes (kWh/j) = A x U x (Teau - Text) x 24 / 1000, U = 15 W/m'#253'.'#248'C');
  HL('  sans toile, 7,5 avec la toile solaire (moins d'''#130'vaporation) ;');
  HL('  apport solaire = A x 3,0 / 1,8 / 0,6 kWh/m'#253' (soleil, mi-ombre, ombre) ;');
  HL('  chauffe = pertes - apport (au moins 0).');
  HL('*Thermopompe');
  HL('  puissance P (kW) = BTU/h x 0,000293 ; COP r'#130'el = COP x (1 - 0,025 x');
  HL('  (26 - Text)), born'#130' de 0,35 '#133' 1,2 fois le COP ; arr'#136't sous 8 '#248'C ;');
  HL('  heures = chauffe / P (au plus 24 : sinon insuffisante) ;');
  HL('  kWh/j = heures x P / COP r'#130'el. La pompe tourne au moins autant.');
  HL('  Mise en temp'#130'rature (h) = V x 1,163 Wh/L.'#248'C x (Teau - Text) / P.');
  HL('*Pompe et autres');
  HL('  kWh/j = W x heures / 1000 ; 1 HP = 1066 W consomm'#130's (746 W / 0,70) ;');
  HL('  '#130'lectrolyseur au sel : 150 W pendant la filtration ; projecteur :');
  HL('  W x heures. Co'#150't = kWh x tarif ; mois = 30 jours ; saison = jours');
  HL('  entre l''ouverture et la fermeture. '#144'vaporation : 6 mm/j (1,5 avec toile).');
  HL('*Doses (V en m3, ppm = g/m3)');
  HL('  chlore : ppm x V / 0,65 g d''hypochlorite de calcium 65 %, ou');
  HL('  ppm x V / 0,12 mL de chlore liquide 12 % ; choc : 10 ppm ;');
  HL('  pH plus : 2,3 g de carbonate de sodium par m3 et par 0,1 ;');
  HL('  pH moins : 4,5 g de bisulfate de sodium par m3 et par 0,1 ;');
  HL('  alcalinit'#130' : 1,8 g de bicarbonate par m3 et par ppm (2,5 g de');
  HL('  bisulfate pour la baisser) ; duret'#130' : 1,5 g de chlorure de calcium ;');
  HL('  stabilisant : 1 g d''acide cyanurique ; sel : 1 g par m3 et par ppm ;');
  HL('  trop '#130'lev'#130' : remplacer la fraction 1 - cible / mesure de l''eau.');
  HL('Ce sont des ordres de grandeur : suivre l'''#130'tiquette des produits.');
  HelpRun('Formules utilis'#130'es');
End;

Procedure HelpCibles;
Var I : LongInt;
Begin
  HelpN := 0;
  HL('*Valeurs cibles de l''eau et fr'#130'quences');
  HL('');
  For I := 0 To M_SEL Do
    HL(PadR(Cut(ItLong(I), 31), 32) + PadR(TargetStr(I), 20) + FreqText(I));
  HL('');
  HW('Brome (d'#130'sinfection au brome) : 3 '#133' 5 ppm. Duret'#130' calcique : 200 '#133' 400 ppm pour le b'#130'ton, ' +
     '150 '#133' 250 ppm pour une toile vinyle ou la fibre de verre.');
  HL('Sel : seulement avec un '#130'lectrolyseur (2700 '#133' 3400 ppm).');
  HL('');
  For I := M_CHO To NM - 1 Do HL(PadR(Cut(ItLong(I), 39), 40) + FreqText(I));
  HelpRun('Valeurs cibles');
End;

Procedure About;
Begin
  FormBegin('A propos de Piscine', '');
  FAbout := 1;
  FIntro[0] := 'Piscine - vue a'#130'rienne et entretien';
  FIntro[1] := 'OS2-Zero, 2026 - Sylvain Maltais';
  FIntro[2] := 'www.gladir.com/os2-0';
  FIntro[3] := 'Propri'#130't'#130's, chlore, pH, consommation...';
  FIntroN := 4;
  Dummy := FormRun;
End;

{ ==================================================================== }
{ Fiche complete en texte (presse-papiers, exportation)                 }
{ ==================================================================== }

Procedure RAdd(S : String);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do
    If RepLen < BUFSZ - 3 Then
    Begin
      RepBuf[RepLen] := Ord(S[K]);
      Inc(RepLen);
    End;
  If RepLen < BUFSZ - 3 Then
  Begin
    RepBuf[RepLen] := 13; RepBuf[RepLen + 1] := 10;
    RepLen := RepLen + 2;
  End;
End;

Procedure BuildReport;
Var P, I, G : LongInt;
Begin
  RepLen := 0;
  RAdd('Piscine : ' + PNom + ' (' + DStr(Today) + ')');
  RAdd('');
  For G := 0 To NPGRP - 1 Do
  Begin
    RAdd(PGrpName[G]);
    For P := 0 To NPROP - 1 Do
      If (PropGrp[P] = G) And PropVisible(P) Then RAdd('  ' + PadR(PropName[P], 16) + PropValue(P));
  End;
  RAdd('');
  RAdd('Consommation electrique theorique (par jour)');
  RAdd('  Pompe de filtration : ' + FmtKWh(CPumpKWh) + ' kWh (' + FmtR(CPumpH, 1) + ' h)');
  If CSaltKWh > 0.0 Then RAdd('  Electrolyseur au sel : ' + FmtKWh(CSaltKWh) + ' kWh');
  If CLumKWh > 0.0 Then RAdd('  Eclairage : ' + FmtKWh(CLumKWh) + ' kWh');
  If PThermo <> 0 Then RAdd('  Thermopompe : ' + FmtKWh(CHpKWh) + ' kWh (' + FmtR(CRun, 1) + ' h) ' + HpMsg);
  RAdd('  Total : ' + FmtKWh(CTotKWh) + ' kWh, ' + Money(CDayCost) + ' par jour, ' + MoneyI(CDayCost * 30.0) +
       ' par mois, ' + MoneyI(CDayCost * CSeasonDays) + ' pour la saison (' + IStr(CSeasonDays) + ' j)');
  RAdd('');
  RAdd('Entretien');
  For I := 0 To NM - 1 Do
    If ItVisible(I) Then
    Begin
      RAdd('  ' + PadR(ItLong(I), 36) + 'prochain ' + DStr(ItDue(I)) + ' (' + DueText(I) + ')');
      If (MMeas[I] <> 0) And (MVal[I] >= 0) Then
        RAdd('      mesure ' + MeasStr(I, MVal[I]) + ' le ' + DStr(MValD[I]) + ' : ' + Verdict(I) + ' (cible ' +
             TargetStr(I) + ')');
      If Correction(I) <> '' Then RAdd('      ' + Correction(I));
    End;
  RAdd('');
  RAdd('Estimations : voir Aide -> Formules utilisees.');
End;

Procedure CopyReport;
Begin
  BuildReport;
  RepBuf[RepLen] := 0;
  If WinOpenClipbrd(Hab) <> 0 Then
  Begin
    Dummy := WinEmptyClipbrd(Hab);
    Dummy := WinSetClipbrdData(Hab, LongInt(@RepBuf), 1, $400);
    Dummy := WinCloseClipbrd(Hab);
  End;
End;

{ ==================================================================== }
{ Fichiers                                                              }
{ ==================================================================== }

Function HasExt(P : String) : Boolean;
Var K : LongInt;
Begin
  HasExt := False;
  For K := Length(P) DownTo 1 Do
  Begin
    If P[K] = '\' Then Exit;
    If P[K] = '.' Then
    Begin
      HasExt := True;
      Exit;
    End;
  End;
End;

Procedure AfterFile;
Begin
  SetTitle;
  Recalc;
  RenderView;
  FixSel;
  CheckMenus;
  Redraw;
End;

Function DoSave : Boolean;
Var Rc : LongInt; Old : String;
Begin
  DoSave := False;
  If FilePath = '' Then FilePath := ExeDir + 'PISCINE.PSC';
  Old := FilePath;
  Rc := SavePool;
  If Rc <> 0 Then
  Begin
    ShowMsg('Impossible d''enregistrer ' + FilePath + ' (erreur ' + IStr(Rc) + ').', 'Enregistrer', MB_OK Or MB_ERROR);
    Exit;
  End;
  SetTitle;
  Redraw;
  If UpStr(Old) <> UpStr(FilePath) Then
    ShowMsg('Le disque ' + Copy(Old, 1, 2) + ' refuse l'''#130'criture : la piscine est enregistr'#130'e dans ' + FilePath + '.',
            'Enregistrer', MB_OK Or MB_INFORMATION);
  DoSave := True;
End;

Function DoSaveAs : Boolean;
Var P : String;
Begin
  DoSaveAs := False;
  P := FilePath;
  If P = '' Then P := DefDir + 'PISCINE.PSC';
  If Not FileBox('Enregistrer la piscine sous', 'PSC', True, P) Then Exit;
  If Not HasExt(P) Then P := P + '.PSC';
  FilePath := P;
  DoSaveAs := DoSave;
End;

{ vrai si on peut continuer }
Function ConfirmSave : Boolean;
Var R : LongInt;
Begin
  ConfirmSave := True;
  If Dirty = 0 Then Exit;
  Inc(InModal);
  R := WinMessageBox(HWND_DESKTOP, Frame, Z('La piscine a '#130't'#130' modifi'#130'e. Voulez-vous enregistrer les modifications ?'),
                     Z2('Piscine'), 0, MB_YESNOCANCEL Or MB_QUERY Or MB_MOVEABLE);
  Dec(InModal);
  If R = MBID_YES Then ConfirmSave := DoSave
  Else If R = MBID_NO Then ConfirmSave := True
  Else ConfirmSave := False;
End;

Procedure DoOpen;
Var P : String; Rc : LongInt;
Begin
  If Not ConfirmSave Then Exit;
  P := FilePath;
  If P = '' Then P := DefDir + '*.PSC';
  If Not FileBox('Ouvrir une piscine', 'PSC', False, P) Then Exit;
  Rc := LoadPool(P);
  If Rc <> 0 Then
  Begin
    ShowMsg('Impossible de lire ' + P + ' (erreur ' + IStr(Rc) + ').', 'Ouvrir', MB_OK Or MB_ERROR);
    Exit;
  End;
  AfterFile;
End;

Procedure DoNew;
Begin
  If Not ConfirmSave Then Exit;
  NewPool;
  FilePath := '';
  AfterFile;
End;

Procedure DoExport;
Var P : String; Rc : LongInt;
Begin
  BuildReport;
  P := DefDir + 'PISCINE.TXT';
  If Not FileBox('Exporter la fiche', 'TXT', True, P) Then Exit;
  If Not HasExt(P) Then P := P + '.TXT';
  Rc := WriteFile(P, LongInt(@RepBuf), RepLen);
  If Rc <> 0 Then ShowMsg('Impossible d'''#130'crire ' + P + ' (erreur ' + IStr(Rc) + ').', 'Exporter', MB_OK Or MB_ERROR)
  Else ShowMsg(P + ' : ' + IStr(RepLen) + ' octets '#130'crits.', 'Exporter', MB_OK Or MB_INFORMATION);
End;

Procedure Quit;
Begin
  If InModal > 0 Then Exit;
  If ConfirmSave Then Dummy := WinPostMsg(Client, WM_QUIT, 0, 0);
End;

{ une seule mesure (bouton Mesure... de la fiche) }
Procedure MeasureOne(I : LongInt);
Var D, V : LongInt; Err : String;
Begin
  FormBegin('Mesure : ' + ItLong(I), 'Cible : ' + TargetStr(I) + '. ' + Advice(I));
  FText('Valeur mesur'#130'e', '', 12, 120, ItUnit(I));
  FText('Date', DStr(Today), 12, 120, 'JJ/MM/AAAA');
  If Not FormRun Then Exit;
  If Not ParseDate(FVal[1], D) Or (D = 0) Then
  Begin
    Bad('Date invalide : ' + FVal[1]);
    Exit;
  End;
  If Not ReadMeasure(I, FVal[0], V, Err) Then
  Begin
    If Err = '' Then Err := 'Aucune valeur entr'#130'e.';
    Bad(Err);
    Exit;
  End;
  SetMeasure(I, V, D);
  Changed2;
  If Correction(I) <> '' Then
    ShowMsg(ItName(I) + ' : ' + MeasStr(I, V) + ', ' + Verdict(I) + '. ' + Correction(I) + ' (estimation)',
            'Correction', MB_OK Or MB_INFORMATION);
End;

{ ==================================================================== }
{ Selection, clavier et souris                                          }
{ ==================================================================== }

Procedure TreeEnsure;
Var R, Vis : LongInt;
Begin
  R := TreeRowOf(TreeSel);
  Vis := TreeVis;
  If R < 0 Then Exit;
  If R < TreeTop Then TreeTop := R;
  If R >= TreeTop + Vis Then TreeTop := R - Vis + 1;
  If TreeTop > MaxI(0, NR - Vis) Then TreeTop := MaxI(0, NR - Vis);
  If TreeTop < 0 Then TreeTop := 0;
End;

Procedure PropEnsure;
Var R, Vis : LongInt;
Begin
  R := PropRowOf(PropSel);
  Vis := PropVis;
  If R < 0 Then Exit;
  { montrer aussi le titre du groupe }
  If (R > 0) And (PRow[R - 1] < 0) And (R - 1 < PropTop) Then PropTop := R - 1
  Else If R < PropTop Then PropTop := R;
  If R >= PropTop + Vis Then PropTop := R - Vis + 1;
  If PropTop > MaxI(0, NPR - Vis) Then PropTop := MaxI(0, NPR - Vis);
  If PropTop < 0 Then PropTop := 0;
End;

Procedure TreeMove(D : LongInt);
Var R : LongInt;
Begin
  R := TreeRowOf(TreeSel);
  If R < 0 Then R := 0;
  R := Clip(R + D, 0, NR - 1);
  TreeSel := RowCode(R);
  TreeEnsure;
  RedrawTree;
End;

Procedure PropMove(D : LongInt);
Var R, S : LongInt;
Begin
  R := PropRowOf(PropSel);
  If R < 0 Then R := 1;
  S := 1;
  If D < 0 Then S := -1;
  R := Clip(R + D, 0, NPR - 1);
  While (R >= 0) And (R < NPR) And (PRow[R] < 0) Do R := R + S;
  If R >= NPR Then
  Begin
    R := NPR - 1;
    While (R > 0) And (PRow[R] < 0) Do Dec(R);
  End;
  If R < 0 Then
  Begin
    R := 0;
    While (R < NPR - 1) And (PRow[R] < 0) Do Inc(R);
  End;
  PropSel := PRow[R];
  PropEnsure;
  RedrawProps;
End;

Procedure ToggleGroup(G : LongInt);
Begin
  If GOpen[G] <> 0 Then GOpen[G] := 0 Else GOpen[G] := 1;
  If (TreeSel >= 0) And (TreeSel < NM) And (MGroup[TreeSel] = G) And (GOpen[G] = 0) Then TreeSel := 100 + G;
  BuildTree;
  TreeEnsure;
  RedrawTree;
End;

Procedure TreeLR(D : LongInt);
Var G : LongInt;
Begin
  If TreeSel >= 100 Then
  Begin
    G := TreeSel - 100;
    If (D < 0) And (GOpen[G] <> 0) Then ToggleGroup(G)
    Else If (D > 0) And (GOpen[G] = 0) Then ToggleGroup(G)
    Else If D > 0 Then TreeMove(1);
  End
  Else If (TreeSel >= 0) And (D < 0) Then
  Begin
    TreeSel := 100 + MGroup[TreeSel];
    TreeEnsure;
    RedrawTree;
  End;
End;

Procedure SetFocus(F : LongInt);
Begin
  If F = Focus Then Exit;
  Focus := F;
  RedrawTree;
  RedrawProps;
End;

Procedure EnterSel;
Begin
  If Focus = 0 Then
  Begin
    If TreeSel >= 100 Then ToggleGroup(TreeSel - 100)
    Else ItemFiche(TreeSel);
  End
  Else EditProp(PropSel);
End;

Procedure SpaceSel;
Begin
  If Focus = 0 Then
  Begin
    If TreeSel >= 100 Then ToggleGroup(TreeSel - 100) Else DoDone;
  End
  Else If PropKind[PropSel] = PK_BOOL Then ToggleProp(PropSel)
  Else EditProp(PropSel);
End;

Procedure Scroll(D : LongInt);
Begin
  If Focus = 0 Then
  Begin
    TreeTop := Clip(TreeTop + D, 0, MaxI(0, NR - TreeVis));
    RedrawTree;
  End
  Else
  Begin
    PropTop := Clip(PropTop + D, 0, MaxI(0, NPR - PropVis));
    RedrawProps;
  End;
End;

Procedure Click(X, Yt : LongInt; Dbl : Boolean);
Var R, D, P, Code, Vis : LongInt;
Begin
  If (Yt >= YTop) And (Yt <= YBot) And (X >= TX1) And (X <= TX2) Then
  Begin
    SetFocus(0);
    If Yt < ListT + 2 Then Exit;
    Vis := TreeVis;
    If (NR > Vis) And (X >= TX2 - 2 - SBW) Then
    Begin
      D := ClickSB(Yt, ListT + 2, YBot - 1, NR, Vis, TreeTop);
      If D <> 0 Then
      Begin
        Focus := 0;
        Scroll(D);
      End;
      Exit;
    End;
    R := TreeTop + (Yt - ListT - 2) Div ROWH;
    If (R < 0) Or (R >= NR) Then Exit;
    Code := RowCode(R);
    TreeSel := Code;
    If RKind[R] = 0 Then
    Begin
      If Dbl Or (X < TX1 + 16) Then ToggleGroup(RIdx[R]) Else RedrawTree;
    End
    Else
    Begin
      RedrawTree;
      If Dbl Then ItemFiche(Code)
      Else If (X >= TX1 + 18) And (X <= TX1 + 29) And (MMeas[Code] = 0) Then ;
    End;
  End
  Else If (Yt >= YTop) And (Yt <= YBot) And (X >= PX1) And (X <= PX2) Then
  Begin
    SetFocus(1);
    If Yt < ListT + 2 Then Exit;
    Vis := PropVis;
    If (NPR > Vis) And (X >= PX2 - 2 - SBW) Then
    Begin
      D := ClickSB(Yt, ListT + 2, YBot - 1, NPR, Vis, PropTop);
      If D <> 0 Then
      Begin
        Focus := 1;
        Scroll(D);
      End;
      Exit;
    End;
    R := PropTop + (Yt - ListT - 2) Div ROWH;
    If (R < 0) Or (R >= NPR) Then Exit;
    P := PRow[R];
    If P < 0 Then Exit;
    PropSel := P;
    RedrawProps;
    If (PropKind[P] = PK_BOOL) And (X >= PropColX - 2) And (X <= PropColX + 12) Then ToggleProp(P)
    Else If Dbl Then EditProp(P);
  End
  Else If (X >= VX1) And (X <= VX2) And (Yt >= VY1) And (Yt <= VY2) And Dbl Then EditPool;
End;

Procedure Command(K : LongInt);
Var G : LongInt;
Begin
  Case K Of
    CM_NEW : DoNew;
    CM_OPEN : DoOpen;
    CM_SAVE : Dummy := Ord(DoSave);
    CM_SAVEAS : Dummy := Ord(DoSaveAs);
    CM_EXPORT : DoExport;
    CM_QUIT : Quit;
    CM_PPOOL : EditPool;
    CM_PWATER : EditWater;
    CM_PEQUIP : EditEquip;
    CM_PELEC : EditElec;
    CM_EDITPROP : EditProp(PropSel);
    CM_COPY :
      Begin
        CopyReport;
        ShowMsg('La fiche de la piscine (' + IStr(RepLen) + ' caract'#138'res) est dans le presse-papiers.', 'Copier',
                MB_OK Or MB_INFORMATION);
      End;
    CM_IMP, CM_MET :
      Begin
        PUnit := K - CM_IMP;
        Changed;
      End;
    CM_DIMS, CM_GRID, CM_EQUIP, CM_NORTH :
      Begin
        Case K Of
          CM_DIMS : ShowDims := 1 - ShowDims;
          CM_GRID : ShowGrid := 1 - ShowGrid;
          CM_EQUIP : ShowEquip := 1 - ShowEquip;
          CM_NORTH : ShowNorth := 1 - ShowNorth;
        End;
        Changed;
      End;
    CM_OPENALL, CM_CLOSEALL :
      Begin
        For G := 0 To NGRP - 1 Do GOpen[G] := Ord(K = CM_OPENALL);
        If (K = CM_CLOSEALL) And (TreeSel >= 0) And (TreeSel < NM) Then TreeSel := 100 + MGroup[TreeSel];
        BuildTree;
        TreeEnsure;
        RedrawTree;
      End;
    CM_PANE : SetFocus(1 - Focus);
    CM_DONE, ID_BDONE : DoDone;
    ID_BMES :
      If (SelItem >= 0) And (MMeas[SelItem] <> 0) Then MeasureOne(SelItem) Else DoAnalyse;
    CM_NOTE : DoNote;
    CM_ANALYSE : DoAnalyse;
    CM_DUES : ShowDues;
    CM_JOURNAL : ShowJournal;
    CM_FICHE :
      If SelItem >= 0 Then ItemFiche(SelItem)
      Else Bad('Choisissez d''abord un entretien dans l''arbre.');
    CM_HELP : HelpMain;
    CM_FORMULES : HelpFormules;
    CM_CIBLES : HelpCibles;
    CM_ABOUT : About;
  End;
End;

Function MainProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Fl, Vk, Cc, Ct : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  MainProc := 0;
  Case Msg Of
    WM_CREATE :
      Begin
        Client := H;
        BDone := WinCreateWindow(H, WC_BUTTON, Z('~Fait ce jour'), BS_PUSHBUTTON, 0, 0, 128, 24, H,
                                 HWND_TOP, ID_BDONE, 0, 0);
        BMes := WinCreateWindow(H, WC_BUTTON, Z('~Mesure...'), BS_PUSHBUTTON, 0, 0, 92, 24, H,
                                HWND_TOP, ID_BMES, 0, 0);
      End;
    WM_SIZE :
      Begin
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        If (Rc[2] <> CW) Or (Rc[3] <> CH) Then
        Begin
          CW := Rc[2]; CH := Rc[3];
          Layout;
          FixSel;
          TreeEnsure;
          PropEnsure;
          Redraw;
        End;
      End;
    WM_PAINT : PaintAll(H);
    WM_ERASEBACKGROUND : MainProc := 1;
    WM_BUTTON1DOWN, WM_BUTTON1DBLCLK :
      Begin
        Dummy := WinDefWindowProc(H, Msg, Mp1, Mp2);
        If InModal = 0 Then
        Begin
          Dummy := WinSetFocus(HWND_DESKTOP, Client);
          Click(S16(Mp1), CH - 1 - S16(Mp1 Shr 16), Msg = WM_BUTTON1DBLCLK);
        End;
        MainProc := 1;
      End;
    WM_COMMAND :
      Begin
        If InModal = 0 Then
        Begin
          Command(Lo16(Mp1));
          If InModal = 0 Then Dummy := WinSetFocus(HWND_DESKTOP, Client);
        End;
      End;
    WM_VSCROLL :
      Begin
        If Hi16(Mp2) = SB_LINEUP Then Scroll(-3)
        Else If Hi16(Mp2) = SB_LINEDOWN Then Scroll(3);
      End;
    WM_CHAR :
      Begin
        Fl := Lo16(Mp1); Cc := Lo16(Mp2); Vk := Hi16(Mp2);
        Ct := Fl And KC_CTRL;
        If ((Fl And KC_KEYUP) <> 0) Or (InModal > 0) Then
          MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2)
        Else If (Ct <> 0) And ((Fl And KC_CHAR) <> 0) And ((Cc = Ord('s')) Or (Cc = Ord('S')) Or (Cc = 19)) Then
        Begin
          Command(CM_SAVE);
          MainProc := 1;
        End
        Else If (Ct <> 0) And ((Fl And KC_CHAR) <> 0) And ((Cc = Ord('o')) Or (Cc = Ord('O')) Or (Cc = 15)) Then
        Begin
          Command(CM_OPEN);
          MainProc := 1;
        End
        Else If (Fl And KC_VIRTUALKEY) <> 0 Then
        Begin
          MainProc := 1;
          Case Vk Of
            VK_TAB, VK_BACKTAB : SetFocus(1 - Focus);
            VK_UP : If Focus = 0 Then TreeMove(-1) Else PropMove(-1);
            VK_DOWN : If Focus = 0 Then TreeMove(1) Else PropMove(1);
            VK_PAGEUP : If Focus = 0 Then TreeMove(-(TreeVis - 1)) Else PropMove(-(PropVis - 1));
            VK_PAGEDOWN : If Focus = 0 Then TreeMove(TreeVis - 1) Else PropMove(PropVis - 1);
            VK_HOME : If Focus = 0 Then TreeMove(-1000) Else PropMove(-1000);
            VK_END : If Focus = 0 Then TreeMove(1000) Else PropMove(1000);
            VK_LEFT : If Focus = 0 Then TreeLR(-1) Else SetFocus(0);
            VK_RIGHT : If Focus = 0 Then TreeLR(1) Else SetFocus(1);
            VK_SPACE : SpaceSel;
            VK_ENTER, VK_NEWLINE : EnterSel;
            VK_F1 : HelpMain;
            VK_F5 : DoDone;
          Else
            MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
          End;
        End
        Else If ((Fl And KC_CHAR) <> 0) And (Cc = 32) Then
        Begin
          SpaceSel;
          MainProc := 1;
        End
        Else MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
      End;
    WM_CLOSE : Quit;
  Else
    MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

{ ==================================================================== }
{ Menu (gabarit MENUTEMPLATE)                                           }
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

Function MSubBegin : LongInt;
Begin
  MSubBegin := MenuLen;
  MW(0); MW(0); MW(0);
End;

Procedure MSubEnd(H, Count : LongInt);
Begin
  MenuT[H] := (MenuLen - H) And 255; MenuT[H + 1] := ((MenuLen - H) Shr 8) And 255;
  MenuT[H + 4] := Count And 255; MenuT[H + 5] := 0;
End;

Var
  MCount : LongInt;

Procedure MAdd(Style, Id : LongInt; S : String);
Var K : LongInt;
Begin
  MW(Style); MW(0); MW(Id);
  If (Style And MIS_SEPARATOR) = 0 Then
  Begin
    For K := 1 To Length(S) Do MB(Ord(S[K]));
    MB(0);
  End;
  Inc(MCount);
End;

Procedure MSep;
Begin
  MAdd(MIS_SEPARATOR, 0, '');
End;

Procedure BuildMenu;
Var H0, H1, N0 : LongInt;
Begin
  MenuLen := 0;
  H0 := MSubBegin;
  N0 := 0;
  MAdd(MIS_TEXT Or MIS_SUBMENU, 90, '~Fichier'); Inc(N0);
  H1 := MSubBegin; MCount := 0;
  MAdd(MIS_TEXT, CM_NEW, '~Nouvelle piscine');
  MAdd(MIS_TEXT, CM_OPEN, '~Ouvrir...' + Chr(9) + 'Ctrl+O');
  MSep;
  MAdd(MIS_TEXT, CM_SAVE, '~Enregistrer' + Chr(9) + 'Ctrl+S');
  MAdd(MIS_TEXT, CM_SAVEAS, 'Enregistrer ~sous...');
  MSep;
  MAdd(MIS_TEXT, CM_EXPORT, 'E~xporter la fiche...');
  MSep;
  MAdd(MIS_TEXT, CM_QUIT, '~Quitter');
  MSubEnd(H1, MCount);
  MAdd(MIS_TEXT Or MIS_SUBMENU, 91, #144'~dition'); Inc(N0);
  H1 := MSubBegin; MCount := 0;
  MAdd(MIS_TEXT, CM_PPOOL, 'Propri'#130't'#130's de la ~piscine...');
  MAdd(MIS_TEXT, CM_PWATER, '~Eau et climat...');
  MAdd(MIS_TEXT, CM_PEQUIP, #144'~quipement...');
  MAdd(MIS_TEXT, CM_PELEC, #144'~lectricit'#130' et saison...');
  MSep;
  MAdd(MIS_TEXT, CM_EDITPROP, '~Modifier la propri'#130't'#130'...' + Chr(9) + 'Entr'#130'e');
  MSep;
  MAdd(MIS_TEXT, CM_COPY, '~Copier la fiche');
  MSubEnd(H1, MCount);
  MAdd(MIS_TEXT Or MIS_SUBMENU, 92, '~Affichage'); Inc(N0);
  H1 := MSubBegin; MCount := 0;
  MAdd(MIS_TEXT, CM_IMP, 'Unit'#130's ~imp'#130'riales (pi, gal)');
  MAdd(MIS_TEXT, CM_MET, 'Unit'#130's ~m'#130'triques (m, L)');
  MSep;
  MAdd(MIS_TEXT, CM_DIMS, '~Cotes');
  MAdd(MIS_TEXT, CM_GRID, '~Grille');
  MAdd(MIS_TEXT, CM_EQUIP, #144'~quipement');
  MAdd(MIS_TEXT, CM_NORTH, 'Fl'#138'che du ~nord');
  MSep;
  MAdd(MIS_TEXT, CM_OPENALL, 'Tout ~d'#130'plier');
  MAdd(MIS_TEXT, CM_CLOSEALL, 'Tout ~replier');
  MAdd(MIS_TEXT, CM_PANE, 'Changer de ~panneau' + Chr(9) + 'Tab');
  MSubEnd(H1, MCount);
  MAdd(MIS_TEXT Or MIS_SUBMENU, 93, 'E~ntretien'); Inc(N0);
  H1 := MSubBegin; MCount := 0;
  MAdd(MIS_TEXT, CM_DONE, '~Fait aujourd''hui' + Chr(9) + 'F5');
  MAdd(MIS_TEXT, CM_NOTE, '~Noter un entretien...');
  MAdd(MIS_TEXT, CM_ANALYSE, 'Saisir une ~analyse de l''eau...');
  MAdd(MIS_TEXT, CM_FICHE, 'F~iche de l''entretien...');
  MSep;
  MAdd(MIS_TEXT, CM_DUES, #144'~ch'#130'ances...');
  MAdd(MIS_TEXT, CM_JOURNAL, '~Journal...');
  MSubEnd(H1, MCount);
  MAdd(MIS_TEXT Or MIS_SUBMENU, 95, 'A~ide'); Inc(N0);
  H1 := MSubBegin; MCount := 0;
  MAdd(MIS_TEXT, CM_HELP, 'Aide ~g'#130'n'#130'rale' + Chr(9) + 'F1');
  MAdd(MIS_TEXT, CM_FORMULES, '~Formules utilis'#130'es');
  MAdd(MIS_TEXT, CM_CIBLES, '~Valeurs cibles de l''eau');
  MSep;
  MAdd(MIS_TEXT, CM_ABOUT, 'A ~propos de Piscine');
  MSubEnd(H1, MCount);
  MSubEnd(H0, N0);
  MenuHw := WinCreateMenu(Frame, LongInt(@MenuT));
End;

{ ==================================================================== }
{ Essais (/TEST) : resultats sur COM1                                   }
{ ==================================================================== }

Var
  TTot, TOk : LongInt;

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

Procedure TCheck(Ok : Boolean; S : String);
Begin
  Inc(TTot);
  If Ok Then
  Begin
    Inc(TOk);
    Log('PISCINE : OK     ' + S);
  End
  Else Log('PISCINE : ECHEC  ' + S);
End;

Function InR(R, Lo, Hi : Real) : Boolean;
Begin
  InR := (R >= Lo) And (R <= Hi);
End;

{ nombre de points d'eau dans l'image }
Function WaterPix : LongInt;
Var K, N, C : LongInt;
Begin
  N := 0;
  For K := 0 To ImgW * ImgH - 1 Do
  Begin
    C := Fb[K];
    If (C = K_CYAN) Or (C = K_BLUE) Or (C = K_DBLUE) Then Inc(N);
  End;
  WaterPix := N;
End;

Procedure RunTests;
Var V, F, I, N, OldL, OldF, OldT : LongInt; S : String; Ok : Boolean;
Begin
  TTot := 0; TOk := 0;
  Log('PISCINE : essais (aujourd''hui ' + DStr(Today) + ')');
  NewPool;
  POuv := Today - 30; PFer := Today + 60;
  { 1. ronde 24 pi x 4 pi }
  Recalc;
  TCheck(InR(CArea, 41.9, 42.2), 'ronde 24 pi : surface ' + FmtR(CArea, 2) + ' m2 (42,03)');
  TCheck(InR(CVol, 51000.0, 51500.0), 'ronde 24 pi x 4 pi : ' + Vol10(CVol) + ' L, ' + Vol10(CVol / 3.78541) +
         ' gal US (51 230 L, 13 530 gal)');
  { 2. ovale 15 x 30 pi }
  PForme := F_OVALE; PLong_ := 9144; PLarg := 4572;
  Recalc;
  TCheck(InR(CArea, 37.0, 37.6), 'ovale 15 x 30 pi : surface ' + FmtR(CArea, 2) + ' m2 (37,32)');
  { 3. rectangulaire 16 x 32, 4 -> 8 pi }
  PType := T_CREUSEE; PForme := F_RECT; PLong_ := 9754; PLarg := 4877; PPente := 1; PProf := 1219; PPMax := 2438;
  Recalc;
  TCheck(InR(CVol / 3.78541, 22800.0, 23150.0), 'rectangle 16 x 32 pi, 4 a 8 pi : ' + Vol10(CVol / 3.78541) +
         ' gal US (22 980)');
  { 4. en L, en U, haricot }
  PPente := 0;
  PForme := F_L; PLong_ := 9000; PLarg := 4000; PBrasA := 2000; PBrasB := 2000;
  Recalc;
  TCheck(InR(CArea, 39.9, 40.1), 'en L 9 x 4 m + bras 2 x 2 m : ' + FmtR(CArea, 2) + ' m2 (40)');
  PForme := F_U;
  Recalc;
  TCheck(InR(CArea, 25.9, 26.1), 'en U 9 x 4 m, bras de 2 m : ' + FmtR(CArea, 2) + ' m2 (26)');
  PForme := F_HARICOT;
  Recalc;
  TCheck(InR(CArea, 20.0, 34.0), 'haricot 9 x 4 m : ' + FmtR(CArea, 2) + ' m2 (moins que 36)');
  TCheck(InShape(4500.0, 2000.0, 0.0) Or InShape(2000.0, 2000.0, 0.0), 'haricot : centre dans l''eau');
  TCheck(Not InShape(-100.0, -100.0, 0.0), 'haricot : coin hors de l''eau');
  { 5. longueurs et temperatures }
  TCheck(ParseLen('4''6"', V) And (V = 1372), '4''6" = ' + IStr(V) + ' mm (1372)');
  TCheck(ParseLen('7,3 m', V) And (V = 7300), '7,3 m = ' + IStr(V) + ' mm');
  TCheck(ParseLen('24 pi', V) And (V = 7315), '24 pi = ' + IStr(V) + ' mm (7315)');
  TCheck(ParseLen('4 pi 6 po', V) And (V = 1372), '4 pi 6 po = ' + IStr(V) + ' mm');
  TCheck(ParseLen('730 cm', V) And (V = 7300), '730 cm = ' + IStr(V) + ' mm');
  TCheck(Not ParseLen('abc', V), 'abc refuse');
  TCheck(ParseTemp('72 F', V) And (V = 22), '72 F = ' + IStr(V) + ' C');
  TCheck(ParseTemp('-5', V) And (V = -5), '-5 C');
  TCheck(FmtLen(7315) = '24 pi', 'FmtLen(7315) = ' + FmtLen(7315));
  TCheck(FmtLen(1372) = '4 pi 6 po', 'FmtLen(1372) = ' + FmtLen(1372));
  { 6. consommation de la pompe }
  NewPool;
  POuv := Today - 30; PFer := Today + 60;
  Recalc;
  TCheck(InR(CTotKWh, 8.55, 8.57), 'pompe 1070 W x 8 h : ' + FmtKWh(CTotKWh) + ' kWh/j (8,56)');
  TCheck(InR(CDayCost, 0.90, 0.92), 'cout : ' + Money(CDayCost) + '/j (0,91 $)');
  TCheck(CSeasonDays = 90, 'saison : ' + IStr(CSeasonDays) + ' j (90)');
  { 7. thermopompe }
  PThermo := 1; PTExt := 15; PTEau := 28; PToile := 0; PSun := 2;
  Recalc;
  TCheck(InR(CNeed, 165.0, 178.0), 'besoin de chauffe a 15 C, ombre, sans toile : ' + FmtKWh(CNeed) + ' kWh/j (171)');
  TCheck(InR(CRun, 11.0, 12.5) And (HpMsg = ''), 'thermopompe 50 000 BTU : ' + FmtR(CRun, 1) + ' h/j (11,7)');
  TCheck(InR(CHpKWh, 45.0, 50.0), 'thermopompe : ' + FmtKWh(CHpKWh) + ' kWh/j (47,3)');
  TCheck(InR(CPumpH, CRun - 0.01, CRun + 0.01), 'la pompe suit la thermopompe : ' + FmtR(CPumpH, 1) + ' h');
  PToile := 1; PSun := 0; PTExt := 22;
  Recalc;
  TCheck(CHpKWh = 0.0, 'plein soleil et toile a 22 C : thermopompe a l''arret');
  PTExt := 5;
  Recalc;
  TCheck((CHpKWh = 0.0) And (HpMsg <> ''), 'a 5 C : ' + HpMsg);
  PPompe := 0; PTExt := 20;
  Recalc;
  TCheck(HpMsg = 'exige la pompe', 'sans pompe : ' + HpMsg);
  { 8. echeances }
  NewPool;
  POuv := Today - 30; PFer := Today + 60;
  Recalc;
  MLast[M_PH] := Today - 3;
  TCheck(ItState(M_PH) = S_LATE, 'pH mesure il y a 3 jours (aux 2 jours) : en retard');
  MarkDone(M_PH, Today);
  TCheck(ItState(M_PH) = S_OK, 'pH fait aujourd''hui : a jour (' + DueText(M_PH) + ')');
  TCheck(ItDue(M_PH) = Today + 2, 'prochain pH : ' + DStr(ItDue(M_PH)));
  MLast[M_FIL] := Today - 13;
  TCheck(ItState(M_FIL) = S_SOON, 'filtre : demain (' + DueText(M_FIL) + ')');
  TCheck(ItDue(M_FER) = PFer, 'fermeture : ' + DStr(ItDue(M_FER)));
  { 9. analyses et doses }
  SetMeasure(M_CHL, 5, Today);
  TCheck(MeasBad(M_CHL) And (Correction(M_CHL) <> ''), 'chlore 0,5 ppm : ' + Correction(M_CHL));
  SetMeasure(M_CHL, 20, Today);
  TCheck((Not MeasBad(M_CHL)) And (Correction(M_CHL) = ''), 'chlore 2,0 ppm : ' + Verdict(M_CHL));
  SetMeasure(M_PH, 80, Today);
  TCheck(MeasBad(M_PH) And (Pos('bisulfate', Correction(M_PH)) > 0), 'pH 8,0 : ' + Correction(M_PH));
  SetMeasure(M_PH, 68, Today);
  TCheck(MeasBad(M_PH) And (Pos('carbonate', Correction(M_PH)) > 0), 'pH 6,8 : ' + Correction(M_PH));
  TCheck(ItVisible(M_SEL) = False, 'sel cache avec le chlore');
  PDes := 1;
  TCheck(ItVisible(M_SEL), 'sel visible avec l''electrolyseur');
  PDes := 0;
  { 10. fichier : aller-retour }
  PNom := 'Essai'; PForme := F_U; PLong_ := 8500; PBrasA := 1500; PThermo := 1; PThermoBTU := 65000;
  PTExt := 18; ShowGrid := 0;
  MLast[M_ASP] := Today - 4; MFreq[M_ASP] := 5;
  OldL := NJ;
  BuildFile;
  N := BufLen;
  NewPool;
  ParseFile;
  TCheck((PNom = 'Essai') And (PForme = F_U) And (PLong_ = 8500) And (PBrasA = 1500), 'fichier : forme et dimensions');
  TCheck((PThermo = 1) And (PThermoBTU = 65000) And (PTExt = 18) And (ShowGrid = 0), 'fichier : equipement et climat');
  TCheck((MLast[M_ASP] = Today - 4) And (MFreq[M_ASP] = 5) And (MVal[M_PH] = 68), 'fichier : entretiens et mesures');
  TCheck(NJ = OldL, 'fichier : journal (' + IStr(NJ) + ' lignes, ' + IStr(N) + ' octets)');
  { 11. image de la vue pour chaque forme }
  ImgW := 400; ImgH := 280;
  OldF := PForme; OldT := PType;
  For F := 0 To NFORME - 1 Do
    For I := 0 To NTYPE - 1 Do
    Begin
      PForme := F; PType := I;
      Recalc;
      RenderView;
      N := WaterPix;
      TCheck((ImgOk <> 0) And (N > 2000), 'vue ' + FormeLow[F] + ', ' + TypeLow[I] + ' : ' + IStr(N) + ' points d''eau');
    End;
  PForme := OldF; PType := OldT;
  { 12. saisie des proprietes }
  Ok := SetPropStr(P_POMPEW, '1,5 HP', S) And (PPompeW = 1599);
  TCheck(Ok, 'pompe 1,5 HP = ' + IStr(PPompeW) + ' W');
  Ok := SetPropStr(P_THERMOP, '17,6 kW', S) And InR(PThermoBTU, 60000, 60100);
  TCheck(Ok, 'thermopompe 17,6 kW = ' + IStr(PThermoBTU) + ' BTU/h');
  TCheck(Not SetPropStr(P_DIAM, '200 pi', S), 'diametre 200 pi refuse : ' + S);
  Ok := SetPropStr(P_TEXT, '30', S) And (PTExt = 30);
  TCheck(Ok, 'temperature exterieure 30 C');
  Log('PISCINE : ' + IStr(TOk) + ' / ' + IStr(TTot) + ' essais reussis');
End;

{ ==================================================================== }
{ Programme principal                                                   }
{ ==================================================================== }

Var
  Arg, FArg : String;
  K, D, Mp, Sw, Sh, Ww, Wh, FrFl, Rc : LongInt;

BEGIN
  TestMode := False; FArg := '';
  For K := 1 To ParamCount Do
  Begin
    Arg := ParamStr(K);
    If UpStr(Arg) = '/TEST' Then TestMode := True
    Else If (Arg <> '') And (Arg[1] <> '/') Then FArg := Arg;
  End;
  ExeDir := ParamStr(0);
  K := Length(ExeDir);
  While (K > 0) And (ExeDir[K] <> '\') Do Dec(K);
  ExeDir := Copy(ExeDir, 1, K);
  If ExeDir = '' Then ExeDir := 'C:\';
  DefDir := ExeDir;
  { les exemples : C:\PISCINE (ou le dossier PISCINE du disque du programme) }
  SmpDir := Copy(ExeDir, 1, 2) + '\PISCINE\';
  If PathSize(Copy(SmpDir, 1, Length(SmpDir) - 1)) <> -2 Then
  Begin
    SmpDir := 'C:\PISCINE\';
    If PathSize('C:\PISCINE') <> -2 Then SmpDir := '';
  End;
  If SmpDir <> '' Then
  Begin
    DefDir := SmpDir;
    D := Ord(UpCase(SmpDir[1])) - 64;
    Dummy := DosSetDefaultDisk(D);
    Dummy := DosSetCurrentDir(Z(Copy(SmpDir, 1, Length(SmpDir) - 1)));
  End;
  LastDir := DefDir;
  Mp := 0;
  InitToday;
  ImgW := 0; ImgH := 0; ImgOk := 0;
  InitBmi;
  ShowDims := 1; ShowGrid := 1; ShowEquip := 1; ShowNorth := 1;
  If TestMode Then
  Begin
    RunTests;
    Halt(0);
  End;
  NewPool;
  FilePath := '';
  If FArg <> '' Then
  Begin
    If (Pos('\', FArg) = 0) And (Pos(':', FArg) = 0) Then
    Begin
      If (SmpDir <> '') And FileExists(SmpDir + FArg) Then FArg := SmpDir + FArg
      Else If FileExists(SmpDir + FArg + '.PSC') And (SmpDir <> '') Then FArg := SmpDir + FArg + '.PSC'
      Else FArg := ExeDir + FArg;
    End;
    If Not HasExt(FArg) Then FArg := FArg + '.PSC';
    Rc := LoadPool(FArg);
    If Rc <> 0 Then
    Begin
      LoadMsg := 'Impossible de lire ' + FArg + ' : une nouvelle piscine est ouverte sous ce nom.';
      FilePath := FArg;
    End;
  End
  Else If FileExists(ExeDir + 'PISCINE.PSC') Then Rc := LoadPool(ExeDir + 'PISCINE.PSC')
  Else If FileExists('D:\PISCINE.PSC') And (UpStr(Copy(ExeDir, 1, 2)) <> 'D:') Then Rc := LoadPool('D:\PISCINE.PSC');
  Recalc;
  For K := 0 To NGRP - 1 Do GOpen[K] := 1;
  Focus := 1; TreeTop := 0; PropTop := 0; PropSel := P_TYPE;
  TreeSel := 100;
  BuildTree;
  BuildProps;
  { choisir le premier entretien en retard }
  For K := NR - 1 DownTo 0 Do
    If (RKind[K] = 1) And (ItState(RIdx[K]) = S_LATE) Then TreeSel := RIdx[K];
  If TreeSel = 100 Then TreeSel := M_CHL;
  Hab := WinInitialize(0);
  Hmq := WinCreateMsgQueue(Hab, 64);
  Dummy := WinRegisterClass(Hab, Z('PISCINE'), LongInt(@MainProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('PsForm'), LongInt(@FormProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('PsFile'), LongInt(@FbProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('PsHelp'), LongInt(@HelpProc), 0, 0);
  FrFl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_SIZEBORDER Or FCF_MINBUTTON Or FCF_MAXBUTTON Or FCF_TASKLIST;
  Frame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@FrFl), Z('PISCINE'), Z2('Piscine'), 0, 0, 0,
                              LongInt(@Client));
  BuildMenu;
  CheckMenus;
  SetTitle;
  Sw := WinQuerySysValue(HWND_DESKTOP, 20); Sh := WinQuerySysValue(HWND_DESKTOP, 21);
  Ww := MinI(Sw, 636); Wh := MinI(Sh, 472);
  If Sw >= 800 Then Ww := 780;
  If Sh >= 600 Then Wh := 560;
  Dummy := WinSetWindowPos(Frame, HWND_TOP, MaxI(0, (Sw - Ww) Div 2), MaxI(0, (Sh - Wh) Div 2), Ww, Wh,
                           SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE);
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
  If LoadMsg <> '' Then ShowMsg(LoadMsg, 'Piscine', MB_OK Or MB_WARNING);
  While WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) <> 0 Do Dummy := WinDispatchMsg(Hab, LongInt(@Qmsg));
  Dummy := WinDestroyWindow(Frame);
END.
