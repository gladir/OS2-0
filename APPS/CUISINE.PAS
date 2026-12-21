{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: CUISINE - Cuisiner : livre de recettes de cuisine (repas,
                sauces, ingredients, conseils de l'annexe, recettes
                personnelles, liste d'epicerie, convertisseur de mesures
                et minuterie) pour le Presentation Manager d'OS2-Zero
                (dossier Loisirs).
}

{ Compilation : OS2PC CUISINE.PAS   (produit CUISINE.EXE)

  L'objet "Cuisiner" du dossier Loisirs. Le nom visible est "Cuisiner"
  (et non "Cuisine") pour ne pas le confondre avec la section du site.

  Le contenu vient de la section Cuisine du site de l'auteur
  (https://www.gladir.com/CUISINE/) : la liste des 21 repas avec leur
  photo et les composantes de l'assiette, les deux recettes detaillees
  (sauce a spaghetti et sauce aux champignons), la liste des 946
  ingredients (francais, anglais, espagnol, latin, description) avec leur
  categorie (fruits, legumes et champignons ; herbes, epices et graines ;
  huiles et matieres grasses ; miels et confitures, auxiliaires de
  patisserie, condiments et conserves ; produits laitiers et fermiers) et
  les six pages de l'annexe (utilisation des herbes, confitures, gelees et
  marinades, conseils generaux, congelation des aliments). Le texte (page
  de codes 850) et les vignettes des photos sont ecrits dans ce source,
  entre les lignes "Donnees : debut" et "Donnees : fin", par l'outil hote
  TOOLS/MKCUISIN.PY (voir son commentaire) :
  - TXP : reservoirs de 254 caracteres mis bout a bout (un seul flux de
    texte, lu par TxC) ; une page est une suite de blocs : une lettre
    (T titre, H sous-titre, P paragraphe, L puce, N etape numerotee,
    Q ingredient avec quantite, I rangee d'images, C en-tetes d'une table,
    R rangee de table, M repas, D date de mise a jour), le texte, #1 a la
    fin du bloc, #2 entre les champs, #3 saut de ligne dans une case, #4
    suivi d'un chiffre : lien vers une page, #5 : "Cet ingredient est " ;
    DocOff : debut de chaque page, IngOff : debut de chaque ingredient ;
  - PXP : les vignettes (96 x 72 pour les repas, 72 x 96 pour les etapes
    de la sauce, 96 x 128 pour sa photo), un caractere par point dans une
    palette commune de 92 couleurs (PalRgb). Elles sont decodees a leur
    premier affichage dans une image de 8 bits par point recopiee par
    GpiDrawBits ; en 16 couleurs (VGA, DevQueryCaps), elles sont tramees
    (Floyd-Steinberg, erreur diffusee aux 3/4) dans les 16 couleurs du VGA.

  La fenetre a l'apparence d'OS/2 Warp 3 : barre de menus (Fichier,
  Edition, Affichage, Recettes, Outils, Aide), a gauche le sommaire en
  arbre comme sur le site (Les bases, Ingredients, Annexe, plus Mes
  recettes et Outils ; les cases + et - replient une section), a droite
  la page avec son titre, une bande d'outils (zone de saisie, boutons)
  pour certaines pages, une barre de defilement dessinee, et une barre
  d'etat en bas. Pages :
    Accueil            sommaire avec liens, nombre de repas et
                       d'ingredients, vignettes ;
    Liste des recettes les 21 repas, vignette et composantes ;
    Sauces             presentation, preparation, photos des etapes,
                       ingredients ; Quantites x1/2, x1, x2, x3, x4
                       recalcule les quantites (1/2, 1/4, 3/4, 1/8,
                       "Une", "Un"...) ; lien vers la minuterie quand le
                       texte donne une duree de cuisson ;
    Ingredients        tous ou par categorie ; zone "Rechercher" qui
                       filtre en tapant (francais, anglais, espagnol et
                       latin, sans tenir compte des accents ni de la
                       casse) ; la fiche de l'ingredient choisi (nom en
                       quatre langues, categories, description) ;
    Annexe             textes et tableaux (une table est montree rangee
                       par rangee : "colonne : valeur") ;
    Mes recettes       recettes personnelles (nom, categorie, portions,
                       ingredients, etapes) ajoutees, modifiees et
                       supprimees par une boite de dialogue (deux listes
                       avec zone de saisie et boutons Ajouter, Remplacer,
                       Retirer) ; gardees dans CUISINER.DAT, fichier texte
                       simple du repertoire du programme (D:\CUISINER.DAT
                       si l'ecriture y est refusee ; sur le CD-ROM, C: a
                       un disque virtuel en memoire, perdu a l'arret) :
                         [Recette]
                         Nom=...
                         Categorie=...
                         Portions=...
                         Ingredient=...   (une ligne par ingredient)
                         Etape=...        (une ligne par etape)
    Liste d'epicerie   cocher des recettes : leurs ingredients regroupes
                       (sans tenir compte des accents, de la casse ni du
                       pluriel), avec le nombre de recettes ; Enregistrer
                       ecrit un fichier .TXT ;
    Convertisseur      tasse, c. a soupe, c. a the, ml, l, oz liquide ;
                       oz, lb, g, kg ; degres F et C ; reperes du four ;
    Minuterie          grands chiffres, +1, +5, -1 minute, Demarrer,
                       Arreter, Zero, durees courantes ; alarme par DosBeep
                       (une note par tic de la minuterie de PM : rien ne
                       bloque le Presentation Manager) ; le temps restant
                       reste dans la barre d'etat sur les autres pages.
  Edition -> Copier la page met le texte de la page dans le presse-papiers ;
  Fichier -> Enregistrer la page... l'ecrit dans un fichier texte.
  Clavier : fleches, Pg. prec., Pg. suiv., Debut, Fin (defilement, ou
  liste des ingredients), Ret. arr. (page precedente), Ctrl+F
  (rechercher un ingredient), Suppr (supprimer la recette personnelle
  affichee), F1 (aide).
  Parametres : CUISINE [/PAGE:n] [/ING:texte] ; /PAGE:n ouvre la page n
  (0 accueil, 1 liste des recettes, 2 sauce a spaghetti, 3 sauce aux
  champignons, 4 ingredients, 5 annexe, 6 mes recettes, 7 liste
  d'epicerie, 8 convertisseur, 9 minuterie, 10 outils) ; /ING:texte
  ouvre les ingredients avec cette recherche. }

Program CUISINE;

{$R-,S-,I-}

Const
  WM_CREATE = $0001; WM_SIZE = $0007; WM_COMMAND = $0020; WM_PAINT = $0023; WM_TIMER = $0024;
  WM_CLOSE = $0029; WM_QUIT = $002A; WM_CONTROL = $0030;
  WM_BUTTON1DOWN = $0071; WM_BUTTON1DBLCLK = $0073; WM_CHAR = $007A;
  FCF_TITLEBAR = 1; FCF_SYSMENU = 2; FCF_SIZEBORDER = 8; FCF_MINBUTTON = $10; FCF_MAXBUTTON = $20;
  FCF_DLGBORDER = $100; FCF_TASKLIST = $800;
  HWND_DESKTOP = 1; HWND_TOP = 3;
  SWP_SIZE = 1; SWP_MOVE = 2; SWP_ZORDER = 4; SWP_SHOW = 8; SWP_HIDE = $10; SWP_ACTIVATE = $80;
  MIS_TEXT = 1; MIS_SEPARATOR = 4; MIS_SUBMENU = $10;
  MIA_CHECKED = $2000; MM_SETITEMATTR = $0192;
  MB_OK = 0; MB_YESNO = 4; MB_INFORMATION = $30; MB_QUERY = $10; MB_WARNING = $20; MB_ERROR = $40;
  MB_MOVEABLE = $4000; MBID_YES = 6;
  KC_CHAR = 1; KC_VIRTUALKEY = 2; KC_CTRL = $10; KC_ALT = $20; KC_KEYUP = $40;
  VK_BACKSPACE = $05; VK_TAB = $06; VK_ESC = $0F; VK_NEWLINE = $08; VK_PAGEUP = $11; VK_PAGEDOWN = $12;
  VK_END = $13; VK_HOME = $14; VK_UP = $16; VK_DOWN = $18; VK_DELETE = $1B; VK_ENTER = $1E; VK_F1 = $20;
  WS_VISIBLE = $80000000; WS_TABSTOP = $00020000;
  WC_BUTTON = $FFFF0003; WC_STATIC = $FFFF0005; WC_ENTRYFIELD = $FFFF0006; WC_LISTBOX = $FFFF0007;
  BS_PUSHBUTTON = 0; BS_DEFAULT = $0400; ES_AUTOSCROLL = 4; ES_MARGIN = 8; SS_GROUPBOX = 2;
  EM_SETTEXTLIMIT = $0143; EN_CHANGE = 4; LN_SELECT = 1; LN_ENTER = 5;
  LM_QUERYITEMCOUNT = $0160; LM_INSERTITEM = $0161; LM_DELETEITEM = $0163; LM_SELECTITEM = $0164;
  LM_QUERYSELECTION = $0165; LM_SETITEMTEXT = $0166; LM_QUERYITEMTEXT = $0168; LM_DELETEALL = $016E;
  CLR_WHITE = -2; CLR_BLACK = -1; CLR_BLUE = 1; CLR_RED = 2; CLR_PINK = 3; CLR_GREEN = 4; CLR_CYAN = 5;
  CLR_YELLOW = 6; CLR_DARKGRAY = 8; CLR_DARKBLUE = 9; CLR_DARKRED = 10; CLR_DARKPINK = 11; CLR_DARKGREEN = 12;
  CLR_DARKCYAN = 13; CLR_BROWN = 14; CLR_PALEGRAY = 15;

  { commandes des menus }
  CM_NEW = 101; CM_SAVEPAGE = 102; CM_SAVESHOP = 103; CM_QUIT = 104;
  CM_COPY = 111; CM_FIND = 112; CM_EDIT = 113; CM_DEL = 114; CM_BACK = 115;
  CM_PAGE = 120;              { + numero de page (P_*) }
  CM_OPENALL = 140; CM_CLOSEALL = 141;
  CM_MULT = 150;              { + 0..4 : x1/2, x1, x2, x3, x4 }
  CM_TSTART = 160;
  CM_HELP = 201; CM_ABOUT = 202;
  { controles de la bande d'outils }
  ID_SEARCH = 301; ID_CONV = 302;
  ID_BNEW = 310; ID_BEDIT = 311; ID_BDEL = 312; ID_BSAVE = 313; ID_BALL = 314; ID_BNONE = 315;
  ID_BP1 = 316; ID_BP5 = 317; ID_BM1 = 318; ID_BSTART = 319; ID_BZERO = 320;
  NBTN = 11;
  { dialogues }
  ID_OK = 1; ID_CANCEL = 2; ID_EF = 10;
  ID_ENOM = 401; ID_ECAT = 402; ID_EPOR = 403; ID_LING = 404; ID_EING = 405; ID_LSTEP = 406; ID_ESTEP = 407;
  ID_IADD = 410; ID_IREP = 411; ID_IDEL = 412; ID_SADD = 413; ID_SREP = 414; ID_SDEL = 415;
  ID_GING = 416; ID_GSTEP = 417;
  { pages }
  P_HOME = 0; P_MEALS = 1; P_SPAG = 2; P_CHAMP = 3; P_ING = 4; P_ANNEX = 5; P_MINE = 6; P_SHOP = 7;
  P_CONV = 8; P_TIMER = 9; P_TOOLS = 10; P_DOC = 11; P_MY = 12;
  NPAGEMENU = 11;
  { documents du flux de texte }
  D_MEALS = 0; D_SPAG = 1; D_CHAMP = 2; D_ANNEX1 = 3;
  { sortes de lignes de la page }
  K_TEXT = 0; K_HEAD = 1; K_SUB = 2; K_LINK = 3; K_DATE = 4; K_CHECK = 5; K_RADIO = 6; K_RULE = 7;
  K_BLANK = 8; K_NOTE = 9;
  { actions des lignes (LArg) }
  A_NAV = 100000;             { + page * 1000 + argument }
  A_SHOP = 20000;             { + recette cochee }
  A_UNIT = 30000;             { + unite du convertisseur }
  A_TIMER = 40000;            { + minutes }
  A_ALL = 5; A_NONE = 6; A_TOOLS = 7;
  MAXL = 1600; MAXPL = 48; MAXR = 160; MAXHIST = 32;
  ROWH = 16; LISTW = 212; STATH = 22; HDRH = 26; SBW = 14; STRIPH = 30; FICHEL = 9;
  { recettes personnelles }
  MYMAX = 120; MYBUFSZ = 65536;
  { liste d'epicerie }
  NSHOPFIX = 23;              { 21 repas + 2 sauces }
  MAXIT = 400;
  { convertisseur }
  NUNIT = 12;

Type
  PLong = ^LongInt;

{ ==================================================================== }
{ Donnees de la section Cuisine de gladir.com                           }
{ ==================================================================== }

{ --- Donnees : debut (bloc ecrit par TOOLS/MKCUISIN.PY, ne pas modifier a la main) --- }
{ Texte et vignettes de la section Cuisine de gladir.com (fabriques par
  TOOLS/MKCUISIN.PY) : voir le commentaire en tete du programme. }

Const
  POOL = 254;
  TXLEN = 189499;
  NTXP = 747;
  TXP : Array[0..NTXP - 1] Of String[255] = (
    'TListe des recettes'#1'MBrochette aux boeufs'#2'0'#2'Boeuf, oignon, champignon, Piment rouge'#2'Riz blanc'#2'Salade, oignon rouge, concombre, persil'#1'MBrochette Slovaquie'#2'1'#2'Cube de porc marin'#130#2'Riz brun'#2'Pain'#2'Brocoli, Carotte, Chou'#2'Concombre, Oignon, Celeri, Ail, Huile d''',
    'Olive'#2'Ketchup'#1'MBurger aux champignons'#2'2'#2'Pain '#133' burger, gros champignon, oeuf bouillie, feuille d'''#130'pinard, mayonnaise, fromage suisse'#1'MClub Sandwich'#2'3'#2'Pain '#133' sandwich, Poulet, Bacon, Tomate, Salade, Mayonnaise'#2'Salade de chou, cornichon '#133' l''aneth'#2'Frite'#1'MC'#147,
    'telette de porc'#2'4'#2'C'#147'telette de porc'#2'Carotte, Chou-fleur, Brocoli'#2'Patate r'#147'ti'#2'Croissant'#1'MCreton/Frite'#2'5'#2'Baguette de pain, creton, Olive, Fromage'#2'Frite'#2'Carotte, Brocoli, F'#138've verte, Brocoli, chou-fleur, chou de Bruxelle'#1'MCroque-monsieur'#2'6'#2'Frite'#2'Pain sandwi',
    'ch, Bacon, Cheez Whiz, Olive verte'#1'MG'#130'n'#130'ral Tao'#2'7'#2'Navet, Carotte, Brocoli'#2'Riz'#2'Poulet aux aigres douces'#1'MHot Chicken/Poutine'#2'8'#2'Pain sandwich, Poulet, Canne de petit pois'#2'Frites, fromage r'#131'p'#130', sauce '#133' Poutine'#1'MHot Dog'#2'9'#2'Pain Hot Dog, Margarine, saucisse '#133' ',
    'Hot Dog, Relish, Moutarde'#2'Frite'#2'Ketchup'#2'Salade de chou'#1'MP'#131'tes aux poulets'#2':'#2'Carotte, F'#138've verte, Brocoli, Asperge'#2'P'#131'tes tire-bouchons, Poulet, Fromage Cheddar r'#131'p'#130#2'Pain rond'#1'MP'#130'toncles '#133' la friture'#2'-'#2'P'#130'toncles, Tabasco, Sauce Worcestershire, Jus de citro',
    'n, Farine, chapelure, Oeuf, Huile d''arachide'#1'MPizza'#2';'#2'Pizza'#2'Frite'#2'Salade aux carottes'#2'Ketchup'#1'MPoulet/P'#131'tes/Patates (triple P)'#2'<'#2'Fromage Feta, Oignon, Olive verte, Courge, Tomate, Persil, Huile d''Olive, Jus de citron'#2'Poulet'#2'P'#131'tes'#2'Patate r'#147'ti'#2'Carotte, Cho',
    'u, Brocoli'#1'MPoulet et tourti'#138're '#133' la fran'#135'aise'#2'='#2'Poulet, tourti'#138're'#2'Frite'#2'F'#138've verte'#2'Salade de chou'#1'MPoulet et tourti'#138're voyageur'#2'>'#2'Poulet, tourti'#138're'#2'Salade de macaroni'#2'Fromage en cube'#2'Patate r'#147'ti'#2'Pain de pita, sauce '#133' l''ail'#2'Radis japonais'#1'MPoutine'#2'?'#2'Frit',
    'es, Fromage en grain ou Fromage r'#131'p'#130', sauce '#133' poutine'#1'MSoupe '#133' l''oignon'#2'@'#2'Oignon roti, ail, piment rouge'#2'Eau, Bovril au boeuf'#2'Extr'#130'mit'#130' d''un pain '#133' sandwich, Fromage Cheddar ou Mozzarella r'#131'p'#130', Persil'#1'MSous-marin'#2'A'#2'Pain '#133' sous-marin, viande '#133' fondu au bo',
    'euf, fromage, oignon, salade, piment, tomate'#1'MSpaghetti gratin'#130#2'B'#2'P'#131'te '#133' Spaghetti'#2#4'1Sauce '#133' Spaghetti'#2'Pain rond'#2'Fromage Cheddar ou Mozzarella r'#131'p'#130#1'MSteak/Frites'#2'C'#2'Steak'#2'Frites'#2'Canne de petit pois vert'#1'DDerni'#138're mise '#133' jour : Jeudi, le 12 octobre 2023'#1'TS',
    'auce '#133' Spaghetti'#1'ID'#1'PUne sauce '#133' spaghetti est une pr'#130'paration culinaire liquide ou semi-liquide, g'#130'n'#130'ralement utilis'#130'e pour accompagner les p'#131'tes, en particulier les spaghetti. Elle est souvent '#133' base de tomates, fra'#140'ches ou en conserve, auxquelles on a',
    'joute divers ingr'#130'dients pour enrichir le go'#150't, comme l''ail, l''oignon, les herbes aromatiques (basilic, origan), et parfois des l'#130'gumes ou des champignons. Certaines recettes incluent '#130'galement de la viande hach'#130'e, comme du boeuf ou du porc, pour en fair',
    'e une sauce plus consistante et nourrissante. Le r'#147'le principal de la sauce '#133' spaghetti est de donner du go'#150't et de l''onctuosit'#130' aux p'#131'tes, tout en apportant des nutriments et des ar'#147'mes. Selon les traditions r'#130'gionales, elle peut '#136'tre plus '#130'paisse ou pl',
    'us liquide, plus douce ou plus relev'#130'e. On la laisse souvent mijoter lentement pour que les saveurs se m'#130'langent et s''intensifient. En r'#130'sum'#130', c''est un '#130'l'#130'ment central de nombreux repas italiens ou inspir'#130's de la cuisine italienne, appr'#130'ci'#130' pour sa simpl',
    'icit'#130' et sa richesse gustative.'#1'HPr'#130'paration'#1'PPrenez un grand chaudron et faites-y revenir la viande, de pr'#130'f'#130'rence du boeuf mi-maigre hach'#130'. Ajoutez une cuill'#138're d''huile d''olive et 50 millilitres d''eau de source, puis laissez cuire doucement jusqu'''#133' ce ',
    'que la viande soit bien dor'#130'e et tendre. Une fois la viande parfaitement cuite, vous pourrez incorporer les autres ingr'#130'dients de la recette pour obtenir une sauce savoureuse et homog'#138'ne.'#1'IEFGHIJKL'#1'PAjoutez tous les types de pr'#130'parations '#133' base de tomate',
    's : les tomates en d'#130's, la p'#131'te de tomates, la sauce tomate, le jus de tomates, la cr'#138'me de tomates, ainsi que la sauce chili. M'#130'langez bien pour que toutes les saveurs se combinent harmonieusement.'#1'PIncorporez maintenant les '#130'pices '#133' spaghetti, le sel e',
    't le poivre, puis ajoutez g'#130'n'#130'reusement le sucre, environ quatre cuill'#138'res '#133' soupe, pour '#130'quilibrer les saveurs et donner une l'#130'g'#138're douceur '#133' la sauce.'#1'PAu fur et '#133' mesure que vous pr'#130'parez les l'#130'gumes, commencez par ceux '#130'tant les plus durs, comme les ',
    'carottes, et terminez par les l'#130'gumes plus tendres. Ajoutez-les directement dans le chaudron au fil de la d'#130'coupe pour faciliter la cuisson. Pour un ordre optimal de pr'#130'paration, commencez par l''oignon, puis le poireau, les carottes, le c'#130'leri, la courge',
    'tte, le piment et enfin les champignons. Cette m'#130'thode permet aux l'#130'gumes de cuire de mani'#138're uniforme tout en conservant leurs textures et leurs saveurs.'#1'PFaire cuire '#133' feu moyen pendant environ 2 heures.'#1'HIngr'#130'dient'#1'QUne cuill'#138're '#133' soupe d''huile d''oliv',
    'e'#1'Q50 millilitres d''eau de source'#1'Q2 livres de Boeuf mi-maigre hach'#130#1'Q2 cannes de p'#131'tes tomates'#1'Q2 cannes de sauces tomates'#1'Q1 canne de tomate en d'#130's'#1'Q1 canne de jus de tomates'#1'Q1 canne de cr'#138'me de tomates'#1'Q1 bouteille de sauce Chili'#1'Q3 gros oignons (oig',
    'non blanc, aussi nomm'#130' espagnol, oignon jaune, oignon rouge)'#1'Q10 carottes'#1'Q5 branches de c'#130'leri'#1'Q1 courgettes'#1'Q1 piment'#1'Q1 poireau'#1'Q3 morceaux d''ail dans une gousse d''ail'#1'QUn casseau de champignon'#1'QSel, poivre et sucre au go'#150't'#1'DDerni'#138're mise '#133' jour : Mer',
    'credi, le 13 ao'#150't 2025'#1'TSauce aux champignons'#1'PIl s''agit d''une d'#130'licieuse trempette onctueuse, sp'#130'cialement con'#135'ue pour accompagner les fondues au boeuf. Cette sauce met en valeur la saveur riche et terreuse des champignons, tout en ajoutant une touche c',
    'r'#130'meuse et parfum'#130'e qui rehausse le go'#150't de la viande. Elle se marie parfaitement avec les morceaux de boeuf tendres, leur apportant une note gourmande et raffin'#130'e '#133' chaque bouch'#130'e.'#1'HIngr'#130'dient'#1'Q1 boite de champignons'#1'Q1 cuill'#138're '#133' table de f'#130'cule de ma'#139,
    's'#1'Q1'#171' sel'#1'Q1 cuill'#138're '#133' table de citron'#1'Q1 tasse de cr'#138'me (avec une cuill'#138're de vinaigre)'#1'Q1/8 cuill'#138're '#133' th'#130' de Tabasco'#1'HPr'#130'paration'#1'PVerser d''abord la bo'#140'te de champignons au complet, sans en retirer le jus, afin de profiter pleinement de toute leur sa',
    'veur naturelle et de leur ar'#147'me riche. Ensuite, incorporer soigneusement la f'#130'cule de ma'#139's, les champignons, un filet de jus de citron, une pinc'#130'e de sel ainsi qu''un peu de sauce Tabasco pour relever d'#130'licatement le go'#150't. M'#130'langer le tout avec soin jusqu',
    ''''#133' obtenir une pr'#130'paration bien homog'#138'ne, puis porter lentement '#133' '#130'bullition en remuant constamment pour '#130'viter que la sauce n''attache ou ne forme des grumeaux. Enfin, juste avant de servir, ajouter une touche g'#130'n'#130'reuse de cr'#138'me afin d''obtenir une textur',
    'e velout'#130'e et un go'#150't plus doux et raffin'#130' qui viendra sublimer la pr'#130'paration.'#1'PVoici les '#130'tapes clefs :'#1'LVerser la boite de champignon au complet avec l''eau'#1'LM'#130'langer f'#130'cule de ma'#139's, champignons, citron, sel, tabasco'#1'LPorter '#133' '#130'bullition'#1'LAjouter de la',
    ' cr'#138'me juste avant de servir.'#1'DDerni'#138're mise '#133' jour : Mercredi, le 13 ao'#150't 2025'#1'TUtilisation des herbes aromatis'#130' fra'#140'ches ou s'#130'ch'#130'es'#1'PL''utilisation des diff'#130'rentes herbes, qu''elles soient fra'#140'chement cueillies ou pr'#130'alablement s'#130'ch'#130'es, doit '#136'tre soigneu',
    'sement pens'#130'e afin de reconstituer et d''enrichir les saveurs dans les plats pr'#130'par'#130's, apportant ainsi un go'#150't plus intense et une touche aromatique compl'#138'te '#133' chaque recette r'#130'alis'#130'e.'#1'CIngr'#130'dient'#2'Salades'#2'Viandes / Rago'#150'ts / Foie / Gibier'#2'Poissons / Crust',
    'ac'#130's / Mollusques'#2'Soupes / Borsht / L'#130'gumes'#2'Autres utilisations / Sauces / Divers'#1'RAneth'#2'Chou, pommes de terre'#2'Agneau'#2'Poissons, mollusques'#2'Borsht, soupe aux pommes de terre'#2'Concombre frais ou marin'#130's (dill)'#1'RAnis'#2'Salades de pommes'#2'-'#2'-'#2'-'#2'Feuilles fra'#140'ches',
    '; graines : p'#131'tisseries, bonbons, fromage cottage'#1'RBasilic'#2'Salades vertes'#2'Viandes, rago'#150'ts, pains de viande, foie'#2'Poissons, crustac'#130's'#2'Soupes aux l'#130'gumes'#2'Recettes aux tomates; sauce B'#130'chamel'#1'RCerfeuil'#2'Salades vertes'#2'Plats au fromage'#2'Poissons'#2'Soupes aux po',
    'mmes de terre et aux l'#130'gumes'#2'Oeufs'#1'RCiboulette'#2'Salades'#2'-'#2'-'#2'-'#2'Omelettes; pommes de terre; sauces'#1'REstragon'#2'-'#2'Poulet, veau, gibier'#2'Poissons'#2'Soupes, consomm'#130#2'Sauces b'#130'arnaise, tartare, mayonnaise; oeufs'#1'RFenouil'#2'-'#2'-'#2'Poissons'#2'Courts-bouillons'#2'Sauces'#1'RLaurier',
    #2'-'#2'Boeuf brais'#130', rago'#150'ts, abats, p'#131't'#130' de foie gras; gibier'#2'Poissons'#2'Bouillon, consomm'#130', soupes'#2'Conserves au vinaigre; aspics; jus de tomates ('#133' utiliser avec discr'#130'tion)'#1'RMarjolaine'#2'-'#2'Boeuf brais'#130', porc, agneau, rago'#150'ts; farces '#133' volaille ou gibier'#2'-'#2'-'#2'T',
    'omates'#1'RMenthe'#2'Salades'#2'Agneau (r'#147'tis et rago'#150'ts)'#2'-'#2'-'#2'Compotes de fruits, fruits glac'#130's; breuvages chauds ou glac'#130's; sorbets, glaces; gel'#130'es'#1'ROrigan'#2'-'#2'Farces; porc, veau'#2'Poissons'#2'Soupes aux l'#130'gumes et aux tomates'#2'Mets espagnols, mexicains, italiens; oeufs',
    ' durs, omelettes, garniture '#133' sandwich; poulet frit'#1'RPersil'#2'Salades vertes, salades de chou'#2'Viandes; farces'#2'-'#2'Soupes, chowders'#2'Garniture et assaisonnement; sauces au beurre, B'#130'chamel, fines herbes, aux tomates; l'#130'gumes; omelettes'#1'RRomarin'#2'-'#2'Viandes, porc',
    ', agneau, rago'#150'ts; volaille'#2'Poissons'#2'-'#2'Pommes de terre, navet, chou-fleur'#1'RSarriette'#2'-'#2'Veau, porc, rago'#150'ts, pains de viande, boeuf hach'#130'; farces'#2'Chowders de poisson'#2'Soupes et mets aux l'#130'gumineuses'#2'Choucroute; sauces'#1'RSauge'#2'-'#2'Porc, charcuterie, farces, vo',
    'laille, oie, canard; rago'#150'ts'#2'Poissons d''eau sal'#130'e'#2'L'#130'gumineuses'#2'-'#1'RThym'#2'-'#2'Porc et boeuf hach'#130', p'#131't'#130' de foie; farces'#2'Poissons, mollusques'#2'Soupes aux hu'#140'tres et palourdes'#2'Mets au fromage ('#133' utiliser avec discr'#130'tion)'#1'DDerni'#138're mise '#133' jour : Samedi, le 4 octo',
    'bre 2025'#1'TConfitures - Gel'#130'es - Marinades'#1'PLes confitures, les gel'#130'es et les marinades constituent depuis longtemps des accompagnements essentiels '#133' la table familiale, apportant non seulement de la vari'#130't'#130' et de la richesse aux repas du quotidien, mais ',
    'aussi une touche de raffinement et de couleur lors des occasions festives ou des repas sp'#130'ciaux.'#1'PElles permettent d''ajouter une note d''originalit'#130', de douceur ou de vivacit'#130' '#133' une assiette autrement simple, transformant un mets ordinaire en un plaisir g',
    'ustatif complet.'#1'PPar leurs teintes vives, leurs textures brillantes et leurs saveurs sucr'#130'es ou piquantes, elles contribuent '#133' rehausser la pr'#130'sentation des plats et '#133' en exalter le go'#150't.'#1'PM'#136'me si, de nos jours, les '#130'piceries et supermarch'#130's regorgent d',
    'e pots bien align'#130's contenant une multitude de vari'#130't'#130's de confitures, de gel'#130'es et de marinades pr'#136'tes '#133' l''emploi, de nombreuses m'#130'nag'#138'res et cuisini'#138'res passionn'#130'es pr'#130'f'#138'rent encore pr'#130'parer elles-m'#136'mes leurs provisions maison.'#1'PElles trouvent dans cet',
    'te activit'#130' non seulement une satisfaction personnelle et artisanale, mais aussi une garantie de qualit'#130', de fra'#140'cheur et de puret'#130' des ingr'#130'dients utilis'#130's.'#1'PLa plupart de ces ma'#140'tresses de maison se fient '#133' leurs recettes familiales favorites, transmis',
    'es de g'#130'n'#130'ration en g'#130'n'#130'ration, mais elles demeurent '#130'galement curieuses et enthousiastes '#133' l''id'#130'e d''exp'#130'rimenter de nouvelles pr'#130'parations ou d''adapter d''anciennes recettes selon les fruits disponibles ou les go'#150'ts du moment.'#1'HConfitures'#1'PLes confitures',
    ' sont avant tout des pr'#130'parations culinaires '#133' base de fruits et de sucre, soigneusement cuites jusqu'''#133' l''obtention d''une texture onctueuse et savoureuse. Elles se divisent g'#130'n'#130'ralement en deux grandes cat'#130'gories distinctes : d''une part, les confitures c',
    'laires ou traditionnelles, et d''autre part, les marmelades et confitures '#130'paisses, dont la consistance diff'#138're l'#130'g'#138'rement.'#1'PDans les confitures claires, les fruits ou les morceaux de fruits, souvent entiers ou coup'#130's r'#130'guli'#138'rement, apparaissent gonfl'#130's, ',
    'tendres et translucides.'#1'PIls baignent dans un sirop limpide, dense et sucr'#130', o'#151' ils sont uniform'#130'ment r'#130'partis, cr'#130'ant un '#130'quilibre parfait entre la pulpe du fruit et la brillance du sirop.'#1'PCe type de confiture s'#130'duit autant par sa beaut'#130' visuelle que ',
    'par son go'#150't d'#130'licat, puisqu''elle permet de savourer le fruit dans toute son int'#130'grit'#130'.'#1'PLe terme marmelade, lorsqu''il est utilis'#130' seul, d'#130'signe habituellement une pr'#130'paration '#130'labor'#130'e '#133' partir d''agrumes tels que le citron, l''orange ou le pamplemousse, o',
    'u encore une combinaison harmonieuse de plusieurs fruits, dont au moins l''un doit '#136'tre un agrume.'#1'PCes fruits sont soigneusement tranch'#130's en lamelles fines ou hach'#130's menu, puis cuits lentement dans un sirop jusqu'''#133' obtenir une texture ferme et l'#130'g'#138'rement',
    ' g'#130'lifi'#130'e.'#1'PLa marmelade se distingue donc par son go'#150't vif et parfum'#130', ainsi que par la pr'#130'sence de fines '#130'corces qui en rehaussent le caract'#138're.'#1'PCependant, dans un sens plus large, le mot "marmelade" s''applique aussi '#133' une confiture particuli'#138'rement '#130,
    'paisse, presque prise en gel'#130'e sans l'''#136'tre compl'#138'tement.'#1'POn l''emploie alors pour d'#130'signer des pr'#130'parations comme la marmelade de framboises, la marmelade de prunes ou encore la marmelade de raisin, pr'#130'sentant une texture plus dense et velout'#130'e, mais san',
    's la rigidit'#130' d''une gel'#130'e compl'#138'te.'#1'HGel'#130'es'#1'PLes gel'#130'es de fruits sont des pr'#130'parations fines et transparentes, r'#130'alis'#130'es '#133' partir du jus extrait d''un seul fruit ou du m'#130'lange du jus de plusieurs fruits compl'#130'mentaires, auquel on ajoute la quantit'#130' exact',
    'e de sucre n'#130'cessaire '#133' la prise naturelle.'#1'PLeur palette de couleurs est riche et nuanc'#130'e, allant du rose d'#130'licat des coings et des pommes jusqu''au violet profond et lustr'#130' du raisin, en passant par des teintes dor'#130'es ou ambr'#130'es selon les vari'#130't'#130's utili',
    's'#130'es.'#1'PUne gel'#130'e de fruit r'#130'ussie doit conserver sa forme lorsqu''on la d'#130'moule tout en restant souple et l'#130'g'#138'rement tremblotante au mouvement de l''assiette.'#1'PElle doit poss'#130'der la couleur naturelle, le parfum et la saveur caract'#130'ristiques du fruit dont e',
    'lle provient, sans aucune alt'#130'ration.'#1'PSa texture id'#130'ale est tendre, fine et transparente, se coupant ais'#130'ment '#133' la cuill'#138're ou au couteau, tout en se brisant net et en laissant appara'#140'tre des faces lisses et brillantes.'#1'PUne gel'#130'e de qualit'#130' doit ainsi ',
    'offrir un '#130'quilibre parfait entre la fermet'#130' et la d'#130'licatesse.'#1'PDans certaines recettes, l''emploi de pectine commerciale est recommand'#130' afin d''assurer la r'#130'ussite de la prise, notamment pour les fruits naturellement pauvres en pectine.'#1'PBien que la quan',
    'tit'#130' de sucre indiqu'#130'e puisse sembler excessive, elle demeure essentielle pour garantir la conservation, la texture et la clart'#130' du produit fini.'#1'PCette proportion pr'#130'cise permet en effet de maintenir l'''#130'quilibre chimique n'#130'cessaire '#133' la formation d''une ',
    'gel'#130'e stable et savoureuse.'#1'HMarinades'#1'PLes marinades et les achars constituent une autre forme pr'#130'cieuse de conservation culinaire, faite '#133' partir de fruits ou de l'#130'gumes plong'#130's dans un vinaigre aromatis'#130', souvent relev'#130' d''un m'#130'lange d'''#130'pices, d''herbes',
    ' et de condiments soigneusement dos'#130's.'#1'PElles permettent de pr'#130'server les aliments tout en leur conf'#130'rant une saveur piquante, acidul'#130'e et parfum'#130'e, caract'#130'ristique des conserves maison bien r'#130'ussies.'#1'PChaque marinade doit offrir un go'#150't agr'#130'able et harm',
    'onieux, qui r'#130'sulte de l'''#130'quilibre subtil entre les saveurs acides, sal'#130'es, sucr'#130'es et '#130'pic'#130'es.'#1'PIl existe une grande vari'#130't'#130' de pr'#130'parations : marinades de fruits entiers ou en morceaux, l'#130'gumes tranch'#130's ou confits, cornichons '#133' la moutarde, et bien s'#150'r',
    ' une gamme vari'#130'e de condiments '#130'pic'#130's.'#1'PParmi ces derniers, on retrouve des sp'#130'cialit'#130's telles que la sauce chili, le chutney parfum'#130', ainsi que les catsups - qu''ils soient '#133' base de l'#130'gumes ou de fruits -, r'#130'duits par une cuisson lente jusqu'''#133' obtentio',
    'n d''une sauce '#130'paisse, concentr'#130'e et riche en ar'#147'mes.'#1'PLes marinades, tout comme les confitures et les gel'#130'es, t'#130'moignent du savoir-faire culinaire et de la cr'#130'ativit'#130' des cuisiniers, alliant tradition, science et plaisir gustatif dans l''art de la conser',
    'vation.'#1'DDerni'#138're mise '#133' jour : Samedi, le 4 octobre 2025'#1'TConseils g'#130'n'#130'raux sur les marinades'#1'LIl est fortement recommand'#130' de choisir des l'#130'gumes et des fruits '#130'tant fermes, frais et en bon '#130'tat pour pr'#130'parer des marinades r'#130'ussies. Il n''est absolument ',
    'pas n'#130'cessaire que les fruits soient compl'#138'tement m'#150'rs ; au contraire, des fruits l'#130'g'#138'rement fermes conservent mieux leur texture pendant le processus de marinage et apportent une meilleure tenue '#133' la marinade finale. La s'#130'lection de produits de qualit'#130' ',
    'est donc un facteur d'#130'terminant pour obtenir un r'#130'sultat optimal, '#133' la fois au niveau du go'#150't et de la consistance.'#1'LDans certaines pr'#130'parations de marinades, il est conseill'#130' de faire tremper les l'#130'gumes dans de l''eau sal'#130'e avant de les immerger dans la',
    ' marinade proprement dite. Ce trempage pr'#130'alable a plusieurs effets b'#130'n'#130'fiques : il permet de maintenir les l'#130'gumes fermes pendant tout le proc'#130'd'#130' de marinage et contribue '#133' '#130'liminer l''amertume naturelle de certains l'#130'gumes, ce qui am'#130'liore consid'#130'rablem',
    'ent leur saveur finale. Pour pr'#130'parer la saumure, il est essentiel de suivre avec pr'#130'cision les instructions sp'#130'cifiques donn'#130'es dans chaque recette. L''usage insuffisant de sel peut entra'#140'ner des marinades molles ou visqueuses, tandis qu''un exc'#138's de sel ',
    'risque de faire r'#130'tr'#130'cir les l'#130'gumes ou de les rendre coriaces et peu agr'#130'ables '#133' consommer.'#1'POn peut utiliser du sel iod'#130' pour pr'#130'parer la saumure ou la marinade, mais il est important de ne pas employer le sel trait'#130' pour l'''#130'coulement libre (celui qui ',
    'ne se compacte pas facilement). Ce type de sel peut troubler la saumure ou la marinade, en particulier lorsqu''il est utilis'#130' en grande quantit'#130', comme c''est souvent le cas pour les cornichons au fenouil (dill). Une bonne ma'#140'trise de la quantit'#130' et du typ',
    'e de sel garantit ainsi la r'#130'ussite des marinades et la pr'#130'servation de la texture des l'#130'gumes et des fruits.'#1'LIl est recommand'#130' d''utiliser du vinaigre de bonne qualit'#130' pour toutes les marinades, de pr'#130'f'#130'rence un vinaigre pur et non dilu'#130'. Si le vinaigre',
    ' choisi est trop faible ou trop dilu'#130', la texture des marinades sera souvent molle, et leur dur'#130'e de conservation sera fortement compromise. Sur le march'#130', on trouve principalement quatre types de vinaigre : le vinaigre blanc, le vinaigre de cidre, le vi',
    'naigre m'#130'lang'#130' et le vinaigre de malt. Le vinaigre blanc est id'#130'al pour les produits de couleur claire, tels que les oignons, les concombres m'#150'rs, les choux-fleurs ou les poires, car il permet de conserver une belle couleur naturelle. Le vinaigre de cidr',
    'e et le vinaigre de malt sont employ'#130's lorsque l''on souhaite donner aux marinades une saveur caract'#130'ristique particuli'#138're. Le vinaigre m'#130'lang'#130' est g'#130'n'#130'ralement compos'#130' '#133' parts '#130'gales de vinaigre blanc et de vinaigre de cidre, offrant un compromis entre c',
    'ouleur et go'#150't.'#1'LL''ajout d''une petite quantit'#130' d''alun pendant le processus de marinage peut am'#130'liorer consid'#130'rablement la texture de certaines marinades. Cet ingr'#130'dient permet d''obtenir des l'#130'gumes plus croustillants et fermes, ce qui est particuli'#138'remen',
    't utile pour certaines pr'#130'parations traditionnelles, o'#151' la croquant et la tenue sont essentiels pour le plaisir gustatif et l''aspect visuel des conserves. L''emploi de l''alun doit toutefois '#136'tre mesur'#130' et pr'#130'cis pour '#130'viter tout effet n'#130'gatif sur la saveu',
    'r ou la s'#130'curit'#130' alimentaire des produits marin'#130's.'#1'LIl est tr'#138's important de renouveler la provision d'''#130'pices chaque ann'#130'e, car leur go'#150't a tendance '#133' s''att'#130'nuer ou '#133' s'''#130'mousser lorsqu''elles sont entrepos'#130'es pendant une longue p'#130'riode. L''usage des '#130'pices',
    ' doit toujours se faire avec prudence et une grande pr'#130'cision dans les mesures, car certaines, telles que le clou de girofle, le m'#130'lange des quatre-'#130'pices et le piment fort, ont une saveur particuli'#138'rement piquante et prononc'#130'e. Une quantit'#130' excessive d''',
    #130'pices, ou un temps de cuisson trop long dans le vinaigre, peut non seulement foncer la couleur des marinades, mais aussi leur donner un go'#150't amer et d'#130'sagr'#130'able. Il est donc essentiel de respecter les proportions et de suivre attentivement les indicatio',
    'ns des recettes pour obtenir une marinade savoureuse et '#130'quilibr'#130'e.'#1'PLes '#130'pices enti'#138'res pr'#130'sentent l''avantage de donner '#133' la fois une meilleure couleur et un go'#150't plus riche que les '#130'pices moulues. Pour les utiliser correctement, il est conseill'#130' de les',
    ' placer dans un petit sac de mousseline ou un sachet '#133' '#130'pices, afin qu''elles puissent infuser dans le vinaigre ou dans la marinade sans se disperser. Le sac doit '#136'tre suffisamment grand pour permettre au liquide de circuler et de p'#130'n'#130'trer correctement '#133' ',
    'travers toutes les '#130'pices, maximisant ainsi leur ar'#147'me et leur saveur dans la pr'#130'paration finale. Apr'#138's l''infusion, le sac est retir'#130', laissant la marinade parfum'#130'e et color'#130'e '#133' souhait.'#1'LPour pr'#130'parer vos marinades, il est recommand'#130' de vous servir d''us',
    'tensiles fabriqu'#130's en '#130'mail, en aluminium ou en acier inoxydable. Il faut absolument '#130'viter l''emploi d''ustensiles en fer, cuivre ou laiton, car le vinaigre et le sel contenus dans les marinades r'#130'agissent avec ces m'#130'taux, provoquant une d'#130'coloration ind'#130,
    'sirable et pouvant alt'#130'rer le go'#150't final des pr'#130'parations. L''utilisation des mat'#130'riaux appropri'#130's garantit donc non seulement la qualit'#130' gustative des marinades, mais aussi leur apparence attrayante.'#1'LLes marinades peuvent '#136'tre conserv'#130'es dans des bocaux',
    ' ou des pots en gr'#138's propres et adapt'#130's '#133' cet usage. Il est important que les contenants soient st'#130'rilis'#130's avant usage, '#133' moins qu''il ne s''agisse de marinades ayant une haute teneur en vinaigre et en sucre, qui se conservent naturellement mieux. Certaine',
    's pr'#130'parations, ainsi que certaines sauces, ont tendance '#133' se d'#130'colorer lorsqu''elles sont stock'#130'es dans des pots en verre. Dans ces cas, et lorsque la recette le recommande, il est pr'#130'f'#130'rable d''utiliser des bocaux '#133' fermeture herm'#130'tique afin de pr'#130'server',
    ' au mieux la couleur et la fra'#140'cheur de la marinade.'#1'PSi vous utilisez des pots en gr'#138's, il est essentiel de les entreposer dans un endroit frais et sec. Il faut '#130'galement veiller '#133' ce que les l'#130'gumes ou les fruits soient enti'#138'rement recouverts par la so',
    'lution de vinaigre afin de pr'#130'venir la formation de moisissures ou de d'#130'p'#147'ts ind'#130'sirables. Pour assurer cette couverture, on peut placer sur la surface des marinades une assiette ou une planchette de bois d'#130'coup'#130'e '#133' la taille int'#130'rieure du pot, puis la c',
    'harger d''une pierre ou de tout autre objet lourd afin de maintenir les aliments bien immerg'#130's. Cette technique garantit une conservation optimale et une qualit'#130' constante des marinades tout au long de leur entreposage.'#1'DDerni'#138're mise '#133' jour : Samedi, le ',
    '4 octobre 2025'#1'TConseils g'#130'n'#130'raux de confitures'#1'LPresque tous les types de bocaux ou de pots de conservation peuvent '#136'tre utilis'#130's pour la pr'#130'paration et la mise en pot des confitures maison. Le choix du contenant importe peu, tant qu''il est propre, sans',
    ' fissure et capable de supporter la chaleur. Avant tout usage, il faut laver soigneusement les bocaux '#133' l''eau chaude savonneuse, puis les rincer '#133' grande eau afin d'''#130'liminer toute trace de r'#130'sidu ou de d'#130'tergent. Ensuite, vient l'''#130'tape cruciale de la st'#130,
    'rilisation, qui peut '#136'tre r'#130'alis'#130'e soit au four, soit dans l''eau bouillante, selon la m'#130'thode vous convenant le mieux :'#1'LPour la st'#130'rilisation au four, placez les bocaux sur la grille, sans couvercle, et chauffez-les '#133' 225'#248'F (environ 110'#248'C) pendant au mo',
    'ins dix minutes. Sortez-les du four seulement au moment o'#151' vous en avez besoin, en les manipulant avec pr'#130'caution. Laissez-les ti'#130'dir l'#130'g'#138'rement avant de les remplir pour '#130'viter un choc thermique.'#1'LPour la st'#130'rilisation '#133' l''eau, immergez les bocaux dans ',
    'une grande casserole d''eau chaude, en les disposant la t'#136'te en bas dans un '#133' deux pouces d''eau. Portez '#133' '#130'bullition et laissez bouillir durant quinze minutes compl'#138'tes. Conservez-les ensuite dans l''eau chaude jusqu''au moment de les utiliser, afin qu''ils ',
    'restent st'#130'riles et pr'#136'ts '#133' '#136'tre remplis sans risque de contamination.'#1'LChoisissez des fruits fermes, sains et parfaitement m'#150'rs, sans meurtrissures ni taches, car la qualit'#130' du fruit d'#130'termine toujours celle de la confiture. Pr'#130'parez-les selon les indic',
    'ations pr'#130'cises de la recette choisie, en retirant les parties dures, noyaux, tiges et p'#130'pins si n'#130'cessaire. Mesurez soigneusement les fruits pr'#130'par'#130's avant de les cuire, car les proportions influencent directement la texture finale. '#144'vitez de traiter de',
    ' trop grandes quantit'#130's '#133' la fois : ne d'#130'passez jamais trois pintes de fruits pour une seule pr'#130'paration, afin d''assurer une cuisson homog'#138'ne et un contr'#147'le parfait de la consistance.'#1'LPour les confitures au sens strict, il est essentiel de suivre rigour',
    'eusement les indications de la recette. Ces instructions tiennent compte du type de fruit, de son taux de sucre naturel et de sa teneur en pectine. Pour les marmelades et les confitures '#130'paisses, la pr'#130'paration diff'#138're l'#130'g'#138'rement. Faites cuire d''abord le',
    's fruits ('#133' l''exception des abricots, des p'#136'ches, des poires, ainsi que des fraises ou framboises lorsqu''elles sont utilis'#130'es seules) avant d''ajouter l''eau indiqu'#130'e dans la recette. Cette premi'#138're cuisson, faite '#133' d'#130'couvert et '#133' feu r'#130'gulier, permet d''at',
    'tendrir la chair et d''extraire les saveurs essentielles. Calculez le temps de cuisson '#133' partir du moment o'#151' l'''#130'bullition commence franchement et brassez souvent pour '#130'viter que les fruits n''attachent au fond. Quant aux fruits mentionn'#130's plus haut - abric',
    'ots, p'#136'ches, poires, fraises et framboises - ils doivent '#136'tre m'#130'lang'#130's directement au sucre et laiss'#130's '#133' reposer au minimum une heure avant la cuisson finale. Ce temps de repos favorise la mac'#130'ration, aide '#133' lib'#130'rer les sucs et donne '#133' la confiture une t',
    'exture brillante et velout'#130'e.'#1'LUne fois la premi'#138're cuisson termin'#130'e, ajoutez le sucre selon la recette, puis portez de nouveau '#133' '#130'bullition. Faites bouillir '#133' d'#130'couvert, en remuant fr'#130'quemment, jusqu'''#133' atteindre la consistance voulue. Le temps de cuisso',
    'n doit '#136'tre calcul'#130' '#133' partir du moment o'#151' le m'#130'lange bout vigoureusement. Cette phase est cruciale, car c''est '#133' ce moment que se d'#130'veloppe la couleur, la brillance et la texture caract'#130'ristiques d''une bonne confiture.'#1'LComme les temp'#130'ratures finales vari',
    'ent selon les esp'#138'ces de fruits, et que le temps de cuisson ne peut '#136'tre qu''une indication approximative, il est pr'#130'f'#130'rable de v'#130'rifier la consistance '#133' la main. Pour cela, retirez la marmite du feu et d'#130'posez une cuiller'#130'e '#133' th'#130' de confiture sur une sou',
    'coupe froide. Laissez refroidir rapidement, puis inclinez la soucoupe : si la confiture se fige lentement et ne coule pas, elle est pr'#136'te. Sinon, remettez-la sur le feu et prolongez la cuisson de quelques minutes avant de refaire le test. Sachez que cert',
    'ains fruits comme les gadelles noires, les groseilles et les prunes Damson sont naturellement tr'#138's riches en pectine. Leurs confitures '#130'paississent beaucoup en refroidissant. Il est donc important de ne pas les cuire trop longtemps, car elles risqueraien',
    't de devenir trop denses et difficiles '#133' tartiner.'#1'LVersez la confiture encore bouillante dans les bocaux st'#130'rilis'#130's et bien chauff'#130's, en laissant un espace libre d''environ un demi-pouce sous le bord. Cette marge est n'#130'cessaire pour '#130'viter le d'#130'bordement',
    ' et pour permettre '#133' la paraffine de bien adh'#130'rer. Prenez soin de ne pas '#130'clabousser les parois sup'#130'rieures des bocaux, car les traces de confiture emp'#136'chent souvent la paraffine de sceller correctement, ce qui pourrait entra'#140'ner des fuites ou des moisis',
    'sures.'#1'LLaissez la confiture ti'#130'dir l'#130'g'#138'rement avant de verser sur sa surface une mince couche de paraffine fondue encore chaude. Faites d'#130'licatement tourner le bocal afin que la paraffine recouvre parfaitement les parois internes et forme une couche uni',
    'forme. Une fois durcie, ajoutez une seconde couche pour un scellement optimal. Terminez en couvrant le bocal d''un couvercle de verre, de m'#130'tal ou simplement d''un papier '#130'pais bien ajust'#130'. Enfin, rangez les bocaux dans un endroit frais, sec et '#133' l''abri de',
    ' la lumi'#138're directe, afin que vos confitures conservent longtemps leur saveur, leur couleur et leur parfum authentique.'#1'DDerni'#138're mise '#133' jour : Samedi, le 4 octobre 2025'#1'TConseils g'#130'n'#130'raux de gel'#130'es'#1'LAvant de commencer la pr'#130'paration de toute gel'#130'e, il e',
    'st essentiel de st'#130'riliser soigneusement tous les verres et bocaux que vous comptez utiliser. Cette '#130'tape, identique '#133' celle qu''on applique pour les confitures, permet d'''#130'liminer toute trace de bact'#130'rie ou d''humidit'#130' r'#130'siduelle qui pourrait alt'#130'rer la co',
    'nservation du produit fini. La st'#130'rilisation garantit une meilleure durabilit'#130' et pr'#130'serve la puret'#130' des saveurs.'#1'LChoisissez toujours des fruits de qualit'#130' sup'#130'rieure, exempts de taches ou de parties ab'#140'm'#130'es. Pour obtenir un '#130'quilibre id'#130'al de saveur et',
    ' de texture, il est recommand'#130' d''utiliser moiti'#130' de fruits bien m'#150'rs pour le go'#150't sucr'#130' et moiti'#130' de fruits l'#130'g'#138'rement moins m'#150'rs pour leur richesse naturelle en pectine, n'#130'cessaire '#133' la prise de la gel'#130'e. Lavez-les soigneusement '#133' grande eau, puis pr'#130'pa',
    'rez-les selon les instructions donn'#130'es dans le tableau pr'#130'c'#130'dent, en retirant p'#130'pins, queues ou tiges si n'#130'cessaire.'#1'LUne fois les fruits pr'#136'ts, ajoutez la quantit'#130' exacte d''eau froide indiqu'#130'e dans les tableaux de r'#130'f'#130'rence. Faites mijoter le tout dans ',
    'une grande marmite, de pr'#130'f'#130'rence '#133' fond '#130'pais, '#133' feu doux et '#133' couvert, jusqu'''#133' ce que les fruits deviennent tendres et bien pulpeux. Durant la cuisson, '#130'crasez d'#130'licatement les fruits pour en extraire tous les sucs naturels, ce qui renforcera le go'#150't e',
    't la consistance du jus '#133' venir.'#1'LVersez ensuite les fruits encore chauds dans une '#130'tamine humide, ou dans un sac confectionn'#130' de plusieurs '#130'paisseurs de coton '#133' fromage. Suspendez ce sac au-dessus d''un grand bol ou d''une terrine et laissez le jus s'''#130'cou',
    'ler naturellement, sans jamais presser. Si vous pressez trop fort, vous obtiendrez certes plus de liquide, mais celui-ci deviendra trouble, et la gel'#130'e finale manquera de limpidit'#130' et de finesse.'#1'LTravaillez toujours par petites quantit'#130's de jus, soit en',
    'viron huit tasses au maximum '#133' la fois. Mesurez avec pr'#130'cision la quantit'#130' obtenue, car elle d'#130'terminera la proportion exacte de sucre '#133' ajouter plus tard, une fois que le bouillage et le test de pectine auront '#130't'#130' effectu'#130's.'#1'LVersez le jus dans une gran',
    'de marmite et faites-le bouillir '#133' d'#130'couvert pendant environ trois minutes. Retirez-le ensuite du feu pour proc'#130'der '#133' l''essai de pectine, indispensable pour savoir si la gel'#130'e pourra prendre correctement.'#1'PEssai de pectine : Dans une tasse propre, versez',
    ' une cuiller'#130'e '#133' th'#130' de jus de fruit et ajoutez-y une cuiller'#130'e '#133' th'#130' d''alcool ('#130'thylique ou m'#130'thylique '#133' friction, mais jamais d''alcool propylique). M'#130'langez rapidement les deux liquides et laissez reposer trente secondes sans go'#150'ter. Si une masse g'#130'lat',
    'ineuse semblable '#133' de la gel'#130'e se forme, cela indique que le jus contient suffisamment de pectine. Vous pouvez alors ajouter le sucre. Dans le cas contraire, prolongez le bouillage du jus en r'#130'p'#130'tant le test '#133' intervalles r'#130'guliers jusqu'''#133' obtenir un r'#130's',
    'ultat concluant.'#1'LUne fois le test r'#130'ussi, mesurez le sucre avec soin : comptez une tasse de sucre pour chaque tasse de jus si le caillot s''est bien form'#130' apr'#138's trois minutes de bouillage. Si la pectine est un peu plus faible, continuez '#133' faire bouillir ',
    'encore un peu et utilisez plut'#147't trois quarts de tasse de sucre par tasse de jus.'#1'LAjoutez ensuite le sucre mesur'#130' lentement dans le jus bouillant, en remuant pour bien le dissoudre. Continuez '#133' faire bouillir vivement '#133' d'#130'couvert, tout en '#130'cumant la sur',
    'face '#133' mesure que l'''#130'cume se forme. Cette '#130'tape permet d''obtenir une gel'#130'e d''aspect clair et d''un go'#150't pur.'#1'LPour savoir si la gel'#130'e est pr'#136'te, plongez une cuill'#138're m'#130'tallique dans le sirop bouillant, retirez-la et tenez-la au-dessus de la marmite. Laiss',
    'ez le liquide s'''#130'couler le long du rebord : si deux gouttes se rejoignent pour former un mince filet continu appel'#130' "nappe", la cuisson est parfaite. Retirez imm'#130'diatement du feu, car une cuisson prolong'#130'e rendrait la gel'#130'e trop dure et alt'#130'rerait sa tex',
    'ture.'#1'LLaissez le jus reposer une minute dans la casserole, puis retirez le reste de l'''#130'cume avec une cuill'#138're froide ou une fourchette. Cette petite attente permet aux bulles d''air de remonter '#133' la surface et assure une finition plus limpide.'#1'LVersez en',
    'suite la gel'#130'e chaude avec pr'#130'caution dans des verres st'#130'rilis'#130's et bien chauff'#130's, en les remplissant jusqu'''#133' environ un demi-pouce du bord. Avant d''ajouter la paraffine, essuyez minutieusement les parois internes du verre au-dessus du niveau de la gel'#130'e',
    ' pour assurer une adh'#130'rence parfaite et '#130'viter les infiltrations d''air.'#1'LLaissez la gel'#130'e refroidir partiellement jusqu'''#133' ce qu''elle commence '#133' prendre, puis versez dessus une mince couche de paraffine fondue et chaude. Laissez-la durcir, puis ajoutez un',
    'e seconde couche afin de bien sceller le tout. Remuez doucement le verre pour que la paraffine adh'#138're aux parois et forme une barri'#138're '#130'tanche. Enfin, couvrez les verres et rangez-les dans un endroit frais, sec et '#133' l''abri de la lumi'#138're, o'#151' vos gel'#130'es co',
    'nserveront longtemps leur go'#150't d'#130'licat et leur transparence app'#130'tissante.'#1'DDerni'#138're mise '#133' jour : Samedi, le 4 octobre 2025'#1'TLa cong'#130'lation des aliments'#1'PLa cong'#130'lation des fruits est une m'#130'thode pratique et efficace pour pr'#130'server leur fra'#140'cheur, leur g',
    'o'#150't et leur valeur nutritive tout au long de l''ann'#130'e. Toutefois, pour obtenir des r'#130'sultats optimaux, il est essentiel de choisir des fruits de qualit'#130', de les pr'#130'parer correctement et de les emballer de mani'#138're appropri'#130'e avant de les placer au cong'#130'lat',
    'eur. Le tableau ci-dessous fournit des indications d'#130'taill'#130'es sur diff'#130'rents fruits couramment congel'#130's, en pr'#130'cisant pour chacun le choix des fruits, les '#130'tapes de pr'#130'paration adapt'#130'es '#133' chaque type de fruit, ainsi que les techniques d''empaquetage et d''',
    'entreposage recommand'#130'es afin de garantir une conservation optimale et un go'#150't pr'#130'serv'#130' apr'#138's d'#130'cong'#130'lation :'#1'CFruits'#2'Choix et pr'#130'paration'#2'Empaquetage'#1'RAbricots'#2'Il est important de s'#130'lectionner des abricots '#130'tant bien fermes mais suffisamment m'#150'rs pour '#136,
    'tre savoureux. Lavez-les soigneusement '#133' l''eau claire sans les blanchir, puis traitez-les avec de l''acide ascorbique afin de pr'#130'venir l''oxydation et la perte de couleur. Pour les puddings et desserts cuits, coupez les abricots en deux et d'#130'noyautez-les. ',
    'Pour la pr'#130'paration des tartes ou autres p'#131'tisseries, il est pr'#130'f'#130'rable de les couper en quatre parties et de retirer les noyaux avec soin.'#2'Pour la cong'#130'lation, placez les abricots pr'#130'par'#130's dans un sirop mod'#130'r'#130'ment clair et froid. Si vous pr'#130'f'#130'rez sucrer',
    ' les fruits, utilisez environ deux tiers de tasse de sucre pour chaque quatre tasses de fruits pr'#130'par'#130's afin d''obtenir un go'#150't '#130'quilibr'#130' et une texture agr'#130'able apr'#138's d'#130'cong'#130'lation.'#1'RFramboises'#2'S'#130'lectionnez des framboises bien fermes mais '#133' maturit'#130' opti',
    'male pour conserver la saveur et la texture. Il est recommand'#130' de trier les fruits pour '#130'liminer ceux '#130'tant ab'#140'm'#130's ou trop mous, puis de les laver d'#130'licatement si n'#130'cessaire afin de ne pas les '#130'craser.'#2'Pour l''entreposage, vous pouvez ajouter du sucre '#133' r',
    'aison d''un demi-tasse pour quatre tasses de framboises pr'#130'par'#130'es. Alternativement, elles peuvent '#136'tre congel'#130'es dans un sirop clair et froid, ce qui permet de pr'#130'server leur go'#150't et leur forme lors de la d'#130'cong'#130'lation.'#1'RRhubarbe'#2'Choisissez des tiges de r',
    'hubarbe tendres et de couleur vive, sans parties fibreuses ou ab'#140'm'#130'es. Lavez-les soigneusement et parez-les pour retirer les extr'#130'mit'#130's dures. Vous pouvez ensuite proc'#130'der de diff'#130'rentes fa'#135'ons :'#3'1. Coupez les tiges en morceaux de 8 '#133' 10 pouces pour cert',
    'aines pr'#130'parations.'#3'2. Pour des utilisations plus petites, coupez-les en tron'#135'ons d''un pouce environ.'#3'3. Pour pr'#130'parer une sauce sucr'#130'e, ajoutez du sucre au go'#150't et faites refroidir la sauce avant la cong'#130'lation.'#2'Pour congeler la rhubarbe, attachez les t',
    'iges en bottes et enveloppez-les pour les prot'#130'ger. Pour les morceaux plus petits, vous pouvez les congeler sans sucre. Si vous pr'#130'parez une sauce sucr'#130'e, versez-la dans des contenants appropri'#130's et assurez-vous qu''elle est bien refroidie avant de la met',
    'tre au cong'#130'lateur.'#1'DDerni'#138're mise '#133' jour : Samedi, le 4 octobre 2025'#1'Abricot'#2'Apricot'#2'Albaricoque'#2'Prunus armeniaca'#2#5'un fruit '#133' noyau '#133' chair douce et juteuse, appr'#130'ci'#130' pour sa saveur sucr'#130'e et l'#130'g'#138'rement acidul'#130'e.'#2'A'#1'Abricots s'#130'ch'#130's'#2'Dried apricots'#2'Albaric',
    'oques secos'#2'Prunus armeniaca siccus'#2#5'un abricot d'#130'shydrat'#130', concentr'#130' en sucres naturels, utilis'#130' en p'#131'tisserie ou en collation '#130'nerg'#130'tique.'#2'A'#1'Achill'#130'e'#2'Yarrow'#2'Milenrama'#2'Achillea millefolium'#2#5'une plante herbac'#130'e aux notes l'#130'g'#138'rement am'#138'res et florales, ut',
    'ilis'#130'e pour ses vertus aromatiques et m'#130'dicinales dans certaines pr'#130'parations traditionnelles.'#2'B'#1'Acide citrique'#2'Citric acid'#2#181'cido c'#161'trico'#2'Acidum citricum'#2#5'un acide organique naturel utilis'#130' pour acidifier, conserver et aromatiser les aliments et boissons',
    '.'#2'H'#1'Acide tartrique'#2'Tartaric acid'#2#181'cido tart'#160'rico'#2'Acidum tartaricum'#2#5'un acide organique utilis'#130' comme stabilisant et r'#130'gulateur d''acidit'#130' dans p'#131'tisseries et confiseries.'#2'H'#1'Adrienne'#2'Adrienne potato'#2'Patata Adrienne'#2'Solanum tuberosum'#2#5'une vari'#130't'#130' de pomme ',
    'de terre '#133' chair ferme, id'#130'ale pour les plats saut'#130's ou les salades.'#2'A'#1'Ail'#2'Garlic'#2'Ajo'#2'Allium sativum'#2#5'un bulbe aromatique au go'#150't piquant et prononc'#130', utilis'#130' pour relever sauces, viandes, l'#130'gumes et plats traditionnels '#133' travers le monde.'#2'B'#1'Ail'#2'Garlic'#2'A',
    'jo'#2'Allium sativum'#2#5'un bulbe aromatique au go'#150't piquant, utilis'#130' pour relever les plats sal'#130's et leurs sauces.'#2'A'#1'Ail au vinaigre'#2'Pickled garlic'#2'Ajo en vinagre'#2'Allium sativum + Acetum'#2#5'de l''ail conserv'#130' dans du vinaigre, utilis'#130' pour parfumer plats et sauc',
    'es avec une saveur douce et piquante.'#2'H'#1'Amandes effil'#130'es s'#130'ch'#130'es'#2'Sliced dried almonds'#2'Almendras laminadas secas'#2'Prunus dulcis siccus'#2#5'constitu'#130' d''amandes tranch'#130'es finement et s'#130'ch'#130'es, utilis'#130'es pour d'#130'corer desserts et p'#131'tisseries.'#2'A'#1'Amandes en coque s'#130,
    'ch'#130'es'#2'Dried almonds in shell'#2'Almendras con c'#160'scara secas'#2'Prunus dulcis in testa siccus'#2#5'une amande conserv'#130'e dans sa coque, s'#130'ch'#130'e pour prolonger sa dur'#130'e et pr'#130'server son ar'#147'me naturel.'#2'A'#1'Amandes en poudre s'#130'ch'#130'es'#2'Dried ground almonds'#2'Almendra molida se',
    'ca'#2'Prunus dulcis pulveris siccus'#2#5'de la poudre d''amande s'#130'ch'#130'e, utilis'#130'e pour les g'#131'teaux, macarons et autres pr'#130'parations sucr'#130'es.'#2'A'#1'Amandes enti'#138'res s'#130'ch'#130'es'#2'Whole dried almonds'#2'Almendras enteras secas'#2'Prunus dulcis integra siccus'#2#5'une amande enti'#138're s'#130,
    'ch'#130'e, croquante et nutritive, consomm'#130'e nature ou grill'#130'e.'#2'A'#1'Amandes mond'#130'es s'#130'ch'#130'es'#2'Blanched dried almonds'#2'Almendras peladas secas'#2'Prunus dulcis exsulcatus siccus'#2#5'une amande d'#130'barrass'#130'e de sa peau et s'#130'ch'#130'e, utilis'#130'e en confiserie ou en p'#131'tisserie.'#2'A'#1'A',
    'mandes tranch'#130'es s'#130'ch'#130'es'#2'Chopped dried almonds'#2'Almendras troceadas secas'#2'Prunus dulcis concisus siccus'#2#5'compos'#130' d''amandes s'#130'ch'#130'es et coup'#130'es en morceaux, parfaites pour garnir salades, plats ou desserts.'#2'A'#1'Ambo'#2'Ambo mango'#2'Mango Ambo'#2'Mangifera indica var.',
    ' Ambo'#2#5'une vari'#130't'#130' de mangue '#133' chair ferme et parfum'#130'e, souvent utilis'#130'e dans les desserts ou les salades tropicales.'#2'A'#1'Ambrosia'#2'Ambrosia'#2'Ambros'#161'a'#2'-'#2#5'une pr'#130'paration cr'#130'meuse sucr'#130'e '#133' base de lait et de fruits, souvent utilis'#130'e comme dessert riche et onc',
    'tueux.'#2'P'#1'Amchoor'#2'Amchur / Mango powder'#2'Polvo de mango seco'#2'Mangifera indica'#2#5'une poudre obtenue '#133' partir de mangues vertes s'#130'ch'#130'es, utilis'#130'e dans la cuisine indienne pour apporter une saveur acidul'#130'e et fruit'#130'e aux currys, chutneys et marinades.'#2'B'#1'Ami du',
    ' Chambertin'#2'Ami du Chambertin cheese'#2'Queso Ami du Chambertin'#2'Lactis vacca'#2#5'un fromage fran'#135'ais '#133' p'#131'te molle et cro'#150'te lav'#130'e, au go'#150't puissant, originaire de Bourgogne.'#2'P'#1'Ananas'#2'Pineapple'#2'Pi'#164'a'#2'Ananas comosus'#2#5'un fruit tropical juteux et sucr'#130', appr'#130'ci'#130' po',
    'ur sa saveur acidul'#130'e et sa richesse en vitamine C.'#2'A'#1'Ananas s'#130'ch'#130#2'Dried pineapple'#2'Pi'#164'a seca'#2'Ananas comosus siccus'#2#5'un ananas d'#130'shydrat'#130', concentr'#130' en ar'#147'mes sucr'#130's, id'#130'al pour les collations ou les p'#131'tisseries.'#2'A'#1'Aneth'#2'Dill'#2'Eneldo'#2'Anethum graveolens'#2#5'un',
    'e herbe aromatique aux feuilles fines et parfum'#130'es, au go'#150't l'#130'g'#138'rement citronn'#130' et frais, utilis'#130'e pour assaisonner poissons, sauces, marinades et salades.'#2'B'#1'Ang'#130'lique'#2'Angelica / Garden Angelica'#2'Ang'#130'lica'#2'Angelica archangelica'#2#5'une plante au parfum doux e',
    't l'#130'g'#138'rement musqu'#130', dont les tiges confites et les racines aromatiques servent en p'#131'tisserie et en liqueurs.'#2'B'#1'Ang'#130'lique confite'#2'Candied angelica'#2'Ang'#130'lica confitada'#2'Angelica archangelica'#2#5'une plante dont les tiges sont confites dans du sucre, utilis'#130'e p',
    'our d'#130'corer et aromatiser desserts et p'#131'tisseries.'#2'H'#1'Anis'#2'Anise'#2'An'#161's'#2'Pimpinella anisum'#2#5'une graine aromatique au go'#150't doux et anis'#130', utilis'#130'e pour parfumer p'#131'tisseries, liqueurs, pains et plats m'#130'diterran'#130'ens.'#2'B'#1'Anis '#130'toil'#130#2'Star anise'#2'An'#161's estrellado'#2'Ill',
    'icium verum'#2#5'une '#130'pice en forme d'''#130'toile au parfum puissant et sucr'#130', tr'#138's utilis'#130'e dans la cuisine asiatique et pour aromatiser boissons, desserts et plats mijot'#130's.'#2'B'#1'Anjou'#2'Anjou pear'#2'Pera Anjou'#2'Pyrus communis var. Anjou'#2#5'une vari'#130't'#130' de poire '#133' chair te',
    'ndre et juteuse, utilis'#130'e pour les desserts, salades ou confitures.'#2'A'#1'Anone'#2'Cherimoya / Custard apple'#2'Chirimoya'#2'Annona cherimola'#2#5'un fruit tropical '#133' chair cr'#130'meuse et parfum'#130'e, au go'#150't rappelant la banane et l''ananas.'#2'A'#1'Artichaut'#2'Artichoke'#2'Alcachofa'#2'Cyn',
    'ara scolymus'#2#5'un l'#130'gume-fleur '#133' saveur d'#130'licate, souvent servi bouilli, en salade ou en pur'#130'e.'#2'A'#1'Asa foetida'#2'Asafoetida / Hing'#2'Asaf'#130'tida'#2'Ferula asafoetida'#2#5'une r'#130'sine aromatique au parfum intense et sulfur'#130', employ'#130'e en petite quantit'#130' dans la cuisine in',
    'dienne pour relever les plats v'#130'g'#130'tariens et les lentilles.'#2'B'#1'Aslago (Asiago)'#2'Asiago cheese'#2'Queso Asiago'#2'Lactis vacca'#2#5'un fromage italien '#133' p'#131'te press'#130'e, au go'#150't doux ou affin'#130' selon l'''#131'ge, souvent r'#131'p'#130' sur les p'#131'tes.'#2'P'#1'Asperges'#2'Asparagus'#2'Esp'#160'rragos'#2'Aspa',
    'ragus officinalis'#2#5'une tige tendre et savoureuse, souvent servie '#133' la vapeur ou en accompagnement de viandes et poissons.'#2'A'#1'Aubergine'#2'Eggplant / Aubergine'#2'Berenjena'#2'Solanum melongena'#2#5'un l'#130'gume '#133' chair tendre et peau violette, utilis'#130' dans les plats mijo',
    't'#130's, grill'#130's ou farcis.'#2'A'#1'Aubergine s'#130'ch'#130'e'#2'Dried eggplant'#2'Berenjena seca'#2'Solanum melongena siccus'#2#5'une aubergine d'#130'shydrat'#130'e, concentr'#130'e en saveur, souvent utilis'#130'e dans les pr'#130'parations orientales ou v'#130'g'#130'tariennes.'#2'A'#1'Aubergine tha'#139'landaise'#2'Thai eggplant',
    #2'Berenjena tailandesa'#2'Solanum virginianum'#2#5'une petite aubergine verte au go'#150't amer, typique de la cuisine asiatique, surtout dans les currys.'#2'A'#1'Avocat - Persea americana'#2'Avocado'#2'Aguacate'#2'Persea americana'#2#5'un fruit '#133' chair cr'#130'meuse et grasse, riche en bon',
    's lipides, souvent utilis'#130' dans les salades, tartines et guacamoles.'#2'A'#1'Avocat fuerte'#2'Fuerte avocado'#2'Aguacate fuerte'#2'Persea americana var. Fuerte'#2#5'une vari'#130't'#130' d''avocat '#133' peau lisse et fine, connue pour sa chair onctueuse et son go'#150't d'#130'licatement beurr'#130'.'#2'A',
    #1'Avocat haas'#2'Hass avocado'#2'Aguacate hass'#2'Persea americana var. Hass'#2#5'une vari'#130't'#130' d''avocat '#133' peau '#130'paisse et granuleuse, tr'#138's cr'#130'meux, id'#130'al pour le guacamole et les tartines.'#2'A'#1'Babeurre'#2'Buttermilk'#2'Suero de leche'#2'Lac fermentatum'#2#5'un liquide ferment'#130' au go'#150,
    't acidul'#130', obtenu apr'#138's la fabrication du beurre, utilis'#130' dans les p'#131'tisseries et marinades.'#2'P'#1'Baie de geni'#138'vre'#2'Juniper berry'#2'Baya de enebro'#2'Juniperus communis'#2#5'une baie parfum'#130'e au go'#150't bois'#130' et r'#130'sineux, utilis'#130'e pour aromatiser gibiers, marinades, cho',
    'ucroute et certaines liqueurs comme le gin.'#2'B'#1'Balmoral'#2'Balmoral apple'#2'Manzana balmoral'#2'Malus domestica var. Balmoral'#2#5'une pomme croquante et l'#130'g'#138'rement acidul'#130'e, utilis'#130'e autant pour les desserts que pour les compotes.'#2'A'#1'Banane'#2'Banana'#2'Pl'#160'tano'#2'Musa paradi',
    'siaca'#2#5'un fruit sucr'#130' et tendre, riche en potassium, souvent consomm'#130' cru ou utilis'#130' dans les p'#131'tisseries.'#2'A'#1'Banane cavendish'#2'Cavendish banana'#2'Pl'#160'tano cavendish'#2'Musa acuminata var. Cavendish'#2#5'la vari'#130't'#130' de banane la plus r'#130'pandue au monde, appr'#130'ci'#130'e pour',
    ' sa texture douce et sa saveur sucr'#130'e.'#2'A'#1'Banane figue'#2'Lady finger banana'#2'Pl'#160'tano dominico'#2'Musa acuminata var. Sucrier'#2#5'une petite banane tr'#138's sucr'#130'e, '#133' la chair fine, parfaite pour les desserts et les fruits flamb'#130's.'#2'A'#1'Banane fruit'#2'Dessert banana'#2'Pl'#160'tano',
    ' de fruta'#2'Musa acuminata'#2#5'une banane douce consomm'#130'e crue, couramment utilis'#130'e dans les salades de fruits ou les smoothies.'#2'A'#1'Banane plantain'#2'Plantain banana'#2'Pl'#160'tano macho'#2'Musa paradisiaca var. Plantain'#2#5'une banane ferme et peu sucr'#130'e, utilis'#130'e cuite com',
    'me l'#130'gume dans de nombreux plats tropicaux.'#2'A'#1'Banane s'#130'ch'#130'e'#2'Dried banana'#2'Pl'#160'tano seco'#2'Musa paradisiaca siccus'#2#5'une banane d'#130'shydrat'#130'e, concentr'#130'e en sucre et en ar'#147'mes, id'#130'ale pour les encas ou les mueslis.'#2'A'#1'Banon '#133' la feuille'#2'Banon cheese in leaf'#2'Queso',
    ' Banon en hoja'#2'Lactis vacca / capra'#2#5'un fromage proven'#135'al envelopp'#130' de feuilles de ch'#131'taignier, au go'#150't cr'#130'meux et l'#130'g'#138'rement bois'#130'.'#2'P'#1'Basilic'#2'Basil'#2'Albahaca'#2'Ocimum basilicum'#2#5'une herbe aromatique au go'#150't frais et poivr'#130', essentielle dans les cuisines m'#130,
    'diterran'#130'ennes et asiatiques pour relever sauces, salades et plats de p'#131'tes.'#2'B'#1'Beaufort d''estive'#2'Beaufort summer cheese'#2'Queso Beaufort de verano'#2'Lactis vacca'#2#5'un fromage savoyard '#133' p'#131'te cuite press'#130'e, produit en altitude durant l'''#130't'#130', '#133' la saveur fruit'#130'e',
    ' et parfum'#130'e.'#2'P'#1'Bedford giant'#2'Bedford Giant apple'#2'Manzana bedford giant'#2'Malus domestica var. Bedford Giant'#2#5'une vari'#130't'#130' de pomme de grande taille, juteuse et l'#130'g'#138'rement acidul'#130'e, parfaite pour les tartes et jus.'#2'A'#1'Bega Brown Wax'#2'Bega Brown Wax cheese'#2'Que',
    'so Bega con cera marr'#162'n'#2'Lactis vacca'#2#5'un fromage australien affin'#130' recouvert de cire brune, au go'#150't doux et beurr'#130', appr'#130'ci'#130' en tranches.'#2'P'#1'Bel top'#2'Bel Top pear'#2'Pera bel top'#2'Pyrus communis var. Bel Top'#2#5'une poire douce et parfum'#130'e, '#133' chair fine, utilis'#130'e',
    ' en p'#131'tisserie ou consomm'#130'e fra'#140'che.'#2'A'#1'Bergeron'#2'Bergeron apricot'#2'Albaricoque bergeron'#2'Prunus armeniaca var. Bergeron'#2#5'une vari'#130't'#130' d''abricot fran'#135'ais, charnu et sucr'#130', pris'#130' pour les confitures et les p'#131'tisseries.'#2'A'#1'Bette'#2'Swiss chard'#2'Acelga'#2'Beta vulgaris ',
    'subsp. cicla'#2#5'un l'#130'gume-feuille aux c'#147'tes charnues, appr'#130'ci'#130' pour sa douceur et sa polyvalence dans les gratins ou saut'#130's.'#2'A'#1'Betterave'#2'Beetroot'#2'Remolacha'#2'Beta vulgaris subsp. vulgaris'#2#5'une racine rouge et sucr'#130'e, consomm'#130'e crue, cuite ou en jus pour sa s',
    'aveur terreuse et sa richesse en nutriments.'#2'A'#1'Beurre'#2'Butter'#2'Mantequilla'#2'Butyrum'#2#5'une mati'#138're grasse obtenue par barattage de la cr'#138'me, utilis'#130'e pour la cuisson, les sauces et les p'#131'tisseries.'#2'P'#1'Beurre de cacahu'#138'tes'#2'Peanut butter'#2'Mantequilla de cacahuete',
    #2'Arachis hypogaea'#2#5'une p'#131'te obtenue '#133' partir de cacahu'#138'tes grill'#130'es, utilis'#130'e pour tartiner, p'#131'tisser ou aromatiser desserts et sauces.'#2'H'#1'Beurre doux'#2'Unsalted butter'#2'Mantequilla sin sal'#2'Butyrum delicatum'#2#5'un beurre sans ajout de sel, id'#130'al pour les recet',
    'tes sucr'#130'es et les pr'#130'parations d'#130'licates.'#2'P'#1'Beurr'#130' bosc'#2'Bosc pear'#2'Pera bosc'#2'Pyrus communis var. Bosc'#2#5'une poire '#133' peau brune et chair ferme, tr'#138's aromatique, id'#130'ale pour les desserts cuits et les poires poch'#130'es.'#2'A'#1'Bicarbonate de soude'#2'Baking soda'#2'Bicarb',
    'onato de sodio'#2'Natrium bicarbonicum'#2#5'une poudre alcaline utilis'#130'e comme levure chimique et agent levant dans les p'#131'tisseries et certaines pr'#130'parations culinaires.'#2'H'#1'Bintje'#2'Bintje potato'#2'Papa bintje'#2'Solanum tuberosum var. Bintje'#2#5'une vari'#130't'#130' de pomme de t',
    'erre n'#130'erlandaise polyvalente, parfaite pour la pur'#130'e, les frites ou les gratins.'#2'A'#1'Bitter'#2'Bitter'#2'Amargo'#2'-'#2#5'une pr'#130'paration alcoolis'#130'e aromatis'#130'e avec des herbes ou des plantes am'#138'res, utilis'#130'e pour parfumer cocktails et digestifs.'#2'H'#1'Black diamond'#2'Black ',
    'Diamond apple'#2'Manzana black diamond'#2'Malus domestica var. Black Diamond'#2#5'une rare vari'#130't'#130' de pomme violette fonc'#130'e, '#133' la chair croquante et sucr'#130'e, cultiv'#130'e en altitude.'#2'A'#1'Black prince'#2'Black Prince tomato'#2'Tomate black prince'#2'Solanum lycopersicum var. Blac',
    'k Prince'#2#5'une tomate ancienne '#133' la peau brun-rouge, r'#130'put'#130'e pour sa saveur riche et l'#130'g'#138'rement fum'#130'e.'#2'A'#1'Blanquilla'#2'Blanquilla pear'#2'Pera blanquilla'#2'Pyrus communis var. Blanquilla'#2#5'une poire espagnole '#133' peau fine et chair juteuse, tr'#138's rafra'#140'chissante en '#130,
    't'#130'.'#2'A'#1'Bleu d''Auvergne'#2'Blue d''Auvergne cheese'#2'Queso Azul de Auvernia'#2'Lactis vacca'#2#5'un fromage '#133' p'#131'te persill'#130'e fran'#135'aise, au go'#150't fort et cr'#130'meux, parfait pour sauces et plateaux.'#2'P'#1'Bleu de brebis'#2'Sheep''s blue cheese'#2'Queso azul de oveja'#2'Lactis ovis'#2#5'un fr',
    'omage '#133' p'#131'te persill'#130'e fait de lait de brebis, '#133' la texture onctueuse et au go'#150't soutenu.'#2'P'#1'Bleu de Gex'#2'Bleu de Gex cheese'#2'Queso Azul de Gex'#2'Lactis vacca'#2#5'un fromage au lait cru du Jura, '#133' p'#131'te persill'#130'e douce et '#133' cro'#150'te naturelle fine.'#2'P'#1'Blue Castello'#2,
    'Blue Castello cheese'#2'Queso Blue'#2'Castello Lactis vacca'#2#5'un fromage danois '#133' p'#131'te molle persill'#130'e, au go'#150't doux et cr'#130'meux, souvent servi avec fruits ou pain.'#2'P'#1'Bocconcini'#2'Bocconcini (cheese)'#2'Bocconcini (queso fresco)'#2'Lactis vacca'#2#5'un petit fromage frais i',
    'talien '#133' p'#131'te fil'#130'e, semblable '#133' la mozzarella, utilis'#130' dans salades et plats froids.'#2'P'#1'Bolet ba'#139#2'Bay bolete'#2'Boleto bayo'#2'Imleria badia'#2#5'un champignon comestible brun, '#133' chair ferme et douce, souvent utilis'#130' dans les sauces et risottos.'#2'A'#1'Bonchester'#2'Bonch',
    'ester cheese'#2'Queso Bonchester'#2'Lactis vacca'#2#5'un fromage '#130'cossais '#133' p'#131'te molle et cro'#150'te fleurie, inspir'#130' du Brie, '#133' la saveur douce et beurr'#130'e.'#2'P'#1'Bonde en G'#131'tine'#2'Bonde en G'#131'tine cheese'#2'Queso Bonde en G'#131'tine'#2'Lactis capra'#2#5'un fromage de ch'#138'vre poitevin, en ',
    'forme de bonde, '#133' p'#131'te molle et go'#150't l'#130'g'#138'rement acidul'#130'.'#2'P'#1'Bouillon de cubes'#2'Bouillon cubes'#2'Cubos de caldo'#2'-'#2#5'un bouillon d'#130'shydrat'#130' de viande, volaille, poisson ou l'#130'gumes m'#130'lang'#130' avec sel, herbes et '#130'pices, utilis'#130' pour pr'#130'parer bouillons, potages et s',
    'auces.'#2'H'#1'Bouillon liquide'#2'Liquid bouillon'#2'Caldo l'#161'quido'#2'-'#2#5'un bouillon pr'#136't '#133' l''emploi, liquide et aromatis'#130', utilis'#130' pour cuisiner potages, sauces et plats mijot'#130's.'#2'H'#1'Boules argent'#130'es'#2'Silver drag'#130'es'#2'Bolitas plateadas'#2'-'#2#5'une d'#130'coration sucr'#130'e comestible,',
    ' utilis'#130'e pour embellir g'#131'teaux, p'#131'tisseries et desserts.'#2'H'#1'Boules brillantes'#2'Shiny sugar balls'#2'Bolitas brillantes'#2'-'#2#5'une d'#130'coration sucr'#130'e et brillante, utilis'#130'e pour d'#130'corer p'#131'tisseries et desserts festifs.'#2'H'#1'Boules multicolores'#2'Colored sugar balls'#2'Bol',
    'itas multicolores'#2'-'#2#5'une d'#130'coration sucr'#130'e color'#130'e, utilis'#130'e pour ajouter couleur et fantaisie '#133' g'#131'teaux, cupcakes et desserts.'#2'H'#1'Boulette d''Avesnes'#2'Boulette d''Avesnes cheese'#2'Queso Boulette d''Avesnes'#2'Lactis vacca'#2#5'un fromage du Nord de la France, affin'#130' ',
    'avec du paprika et du geni'#138'vre, au go'#150't relev'#130' et '#130'pic'#130'.'#2'P'#1'Bouquet garni'#2'Bouquet garni / Herb bundle'#2'Ramillete de hierbas'#2'- (m'#130'lange culinaire)'#2#5'un assemblage d''herbes aromatiques - souvent laurier, thym et persil - servant '#133' parfumer les bouillons, rago',
    #150'ts et sauces pendant la cuisson.'#2'B'#1'Bourrache'#2'Borage'#2'Borraja'#2'Borago officinalis'#2#5'une plante aromatique aux fleurs '#130'toil'#130'es et feuilles l'#130'g'#138'rement poivr'#130'es, utilis'#130'e pour parfumer salades, soupes, boissons et plats estivaux.'#2'B'#1'Boursin'#2'Boursin cheese'#2'Queso',
    ' Boursin'#2'Lactis vacca'#2#5'un fromage frais '#133' p'#131'te molle, assaisonn'#130' d''ail et de fines herbes, id'#130'al pour les tartines et ap'#130'ritifs.'#2'P'#1'Boysenberry'#2'Boysenberry'#2'Mora boysen'#2'Rubus ursinus '#158' Rubus idaeus'#2#5'un fruit hybride entre la framboise et la m'#150're, sucr'#130' et ',
    'acidul'#130', parfait pour les confitures et tartes.'#2'A'#1'Braeburn'#2'Braeburn apple'#2'Manzana braeburn'#2'Malus domestica var. Braeburn'#2#5'une pomme croquante et juteuse, '#130'quilibrant douceur et acidit'#130', souvent utilis'#130'e en p'#131'tisserie.'#2'A'#1'Braeburn de Nouvelle-Z'#130'lande'#2'New Z',
    'ealand Braeburn apple'#2'Manzana braeburn de Nueva Zelanda'#2'Malus domestica var. Braeburn (NZ)'#2#5'une pomme n'#130'o-z'#130'landaise tr'#138's aromatique, '#133' chair ferme, id'#130'ale pour les compotes et tartes.'#2'A'#1'Bramble'#2'Brambleberry (Blackberry)'#2'Zarzamora'#2'Rubus fruticosus'#2#5'une b',
    'aie sauvage noire et juteuse, '#133' saveur sucr'#130'e-acidul'#130'e, utilis'#130'e pour les confitures et desserts.'#2'A'#1'Bramley''s seedling'#2'Bramley''s seedling apple'#2'Manzana bramley'#2'Malus domestica var. Bramley''s Seedling'#2#5'une vari'#130't'#130' anglaise de pomme '#133' cuire, tr'#138's acidul'#130'e,',
    ' parfaite pour les tartes et compotes traditionnelles.'#2'A'#1'Brebis Pyr'#130'n'#130'es'#2'Pyrenean sheep cheese'#2'Queso de oveja pirenaico'#2'Lactis ovis'#2#5'un fromage '#133' p'#131'te press'#130'e non cuite, au go'#150't doux et l'#130'g'#138'rement fruit'#130', typique des montagnes pyr'#130'n'#130'ennes.'#2'P'#1'Brie'#2'Brie ch',
    'eese'#2'Queso Brie'#2'Lactis vacca'#2#5'un fromage fran'#135'ais '#133' p'#131'te molle et cro'#150'te fleurie, r'#130'put'#130' pour sa texture cr'#130'meuse et son ar'#147'me subtil.'#2'P'#1'Brie bleu'#2'Blue Brie'#2'Queso Brie azul'#2'Lactis vacca'#2#5'une variante du Brie, marbr'#130'e de moisissures bleues, combinant douc',
    'eur cr'#130'meuse et notes cors'#130'es.'#2'P'#1'Brie de Meaux'#2'Brie de Meaux cheese'#2'Queso Brie de Meaux'#2'Lactis vacca'#2#5'un fromage AOP d'''#215'le-de-France, '#133' p'#131'te molle, offrant une saveur fruit'#130'e et une texture fondante.'#2'P'#1'Brocoli'#2'Broccoli'#2'Br'#162'coli'#2'Brassica oleracea var. ital',
    'ica'#2#5'un l'#130'gume vert en bouquets, riche en fibres et vitamines, souvent cuit '#133' la vapeur ou saut'#130' pour accompagner les plats.'#2'A'#1'Brown''s seedling'#2'Brown''s seedling apple'#2'Manzana Brown''s seedling'#2'Malus domestica var. Brown''s Seedling'#2#5'une vari'#130't'#130' ancienne de',
    ' pomme anglaise, '#133' chair ferme et acidul'#130'e, utilis'#130'e pour les compotes et les cidres.'#2'A'#1'Cacahu'#138'tes en coque'#2'Peanuts in shell'#2'Cacahuetes con c'#160'scara'#2'Arachis hypogaea'#2#5'une l'#130'gumineuse grill'#130'e ou bouillie dans sa coque, consomm'#130'e en collation ou utilis'#130'e da',
    'ns les recettes sal'#130'es.'#2'A'#1'Cacahu'#138'tes enti'#138'res'#2'Whole peanuts'#2'Cacahuetes enteras'#2'Arachis hypogaea'#2#5'constitu'#130' de graines enti'#138'res de cacahu'#138'te, employ'#130'es dans les plats, les sauces et les p'#131'tisseries.'#2'A'#1'Cacahu'#138'tes grill'#130'es'#2'Roasted peanuts'#2'Cacahuetes tostada',
    's'#2'Arachis hypogaea'#2#5'une cacahu'#138'te r'#147'tie pour d'#130'velopper une saveur intense, utilis'#130'e comme en-cas ou ingr'#130'dient croquant.'#2'A'#1'Calville'#2'Calville apple'#2'Manzana calville'#2'Malus domestica var. Calville'#2#5'une pomme fran'#135'aise parfum'#130'e et juteuse, pris'#130'e pour les d',
    'esserts et la p'#131'tisserie traditionnelle.'#2'A'#1'Camembert (laitier)'#2'Camembert (dairy)'#2'Camembert (industrial)'#2'Lactis vacca'#2#5'un fromage '#133' p'#131'te molle et cro'#150'te fleurie, fabriqu'#130' industriellement, '#133' go'#150't doux et cr'#130'meux.'#2'P'#1'Camembert de Normandie'#2'Camembert de Norm',
    'andie cheese'#2'Queso Camembert de Normand'#161'a'#2'Lactis vacca'#2#5'un fromage AOP au lait cru, '#133' cro'#150'te fleurie, '#133' la saveur franche et '#133' la texture onctueuse.'#2'P'#1'Camomille'#2'Chamomile'#2'Manzanilla'#2'Chamaemelum nobile'#2#5'une fleur aromatique au parfum doux et floral, utili',
    's'#130'e pour ses vertus apaisantes et pour parfumer infusions, desserts et sirops.'#2'B'#1'Candi blanc'#2'White rock sugar'#2'Az'#163'car candi blanco'#2'-'#2#5'un sucre cristallis'#130' de couleur blanche, utilis'#130' pour sucrer boissons et confiseries.'#2'H'#1'Candi brun'#2'Brown rock sugar'#2'Az'#163'ca',
    'r candi moreno'#2'-'#2#5'un sucre cristallis'#130' brun, apportant saveur caram'#130'lis'#130'e et sucr'#130'e aux desserts et boissons.'#2'H'#1'Canneberge'#2'Cranberry'#2'Ar'#160'ndano rojo'#2'Vaccinium macrocarpon'#2#5'une petite baie rouge acidul'#130'e, riche en antioxydants, utilis'#130'e dans les sauces et c',
    'onfitures.'#2'A'#1'Canneberges s'#130'ch'#130'es'#2'Dried cranberries'#2'Ar'#160'ndanos rojos secos'#2'Vaccinium macrocarpon'#2#5'une version d'#130'shydrat'#130'e de la canneberge, sucr'#130'e et tendre, id'#130'ale pour les salades, desserts et mueslis.'#2'A'#1'Cannelle'#2'Cinnamon'#2'Canela'#2'Cinnamomum zeylanicum'#2#5'un',
    'e '#130'corce s'#130'ch'#130'e au go'#150't chaud et sucr'#130', couramment utilis'#130'e dans les desserts, plats mijot'#130's et boissons chaudes.'#2'B'#1'Cantaloup'#2'Cantaloupe melon'#2'Mel'#162'n cantalupo'#2'Cucumis melo var. cantalupensis'#2#5'un melon orang'#130', sucr'#130' et parfum'#130', souvent consomm'#130' frais ou e',
    'n entr'#130'e avec du jambon cru.'#2'A'#1'Carambole'#2'Starfruit'#2'Carambola'#2'Averrhoa carambola'#2#5'un fruit tropical en forme d'''#130'toile, juteux et l'#130'g'#138'rement acidul'#130', utilis'#130' en salade ou d'#130'coration.'#2'A'#1'Caramel liquide'#2'Liquid caramel'#2'Caramelo l'#161'quido'#2'-'#2#5'un sucre caram'#130'lis'#130' ',
    'dissous, utilis'#130' pour aromatiser et colorer p'#131'tisseries, sauces et desserts.'#2'H'#1'Cardamome'#2'Cardamom'#2'Cardamomo'#2'Elettaria cardamomum'#2#5'une graine aromatique au go'#150't '#133' la fois citronn'#130' et '#130'pic'#130', utilis'#130'e dans les p'#131'tisseries, currys, th'#130's et plats orientaux.'#2'B',
    #1'Carom'#2'Ajwain / Carom seed'#2'Semillas de ajwain'#2'Trachyspermum ammi'#2#5'une graine indienne au parfum puissant, proche du thym, utilis'#130'e pour aromatiser pains, currys et plats de l'#130'gumes.'#2'B'#1'Carotte'#2'Carrot'#2'Zanahoria'#2'Daucus carota subsp. sativus'#2#5'une racine oran',
    'ge sucr'#130'e et croquante, consomm'#130'e crue, cuite ou en jus pour sa saveur douce.'#2'A'#1'Carr'#130's de gomme'#2'Gum squares'#2'Gomas de az'#163'car'#2'-'#2#5'une pr'#130'paration g'#130'lifi'#130'e sucr'#130'e, utilis'#130'e pour confiseries et d'#130'corations de p'#131'tisseries.'#2'H'#1'Carvi'#2'Caraway'#2'Alcaravea'#2'Carum carvi',
    #2#5'une petite graine au go'#150't l'#130'g'#138'rement anis'#130' et terreux, utilis'#130'e pour parfumer pains, fromages, viandes et choucroute.'#2'B'#1'Cashel Blue'#2'Cashel Blue cheese'#2'Queso Azul Cashel'#2'Lactis vacca'#2#5'un fromage irlandais '#133' p'#131'te persill'#130'e, au go'#150't '#130'quilibr'#130' entre douceu',
    'r lact'#130'e et l'#130'g'#138're amertume.'#2'P'#1'Casse'#2'Cassia / Chinese cinnamon'#2'Casia / Canela de China'#2'Cinnamomum cassia'#2#5'une '#130'pice proche de la cannelle, au go'#150't plus cors'#130' et bois'#130', utilis'#130'e dans les desserts, sauces et plats asiatiques.'#2'B'#1'Cassis jumbo'#2'Jumbo blackcurr',
    'ant'#2'Gros grosella negra'#2'Ribes nigrum'#2#5'une vari'#130't'#130' de cassis '#133' gros fruits, au go'#150't puissant et acidul'#130', id'#130'ale pour les confitures et sirops.'#2'A'#1'Cassis myrtille'#2'Blackcurrant blueberry mix'#2'Mezcla de grosella negra y ar'#160'ndano'#2'Ribes nigrum / Vaccinium myrtil',
    'lus'#2'Cet ingr'#130'dient combine les saveurs du cassis et de la myrtille, offrant un '#130'quilibre entre acidit'#130' et douceur en dessert.'#2'A'#1'Cassonade en cristaux'#2'Brown sugar crystals'#2'Az'#163'car moreno en cristales'#2'-'#2#5'un sucre brun en gros cristaux, utilis'#130' pour parfumer',
    ' desserts, p'#131'tisseries et sauces.'#2'H'#1'Cerfeuil'#2'Chervil'#2'Perejil franc'#130's'#2'Anthriscus cerefolium'#2#5'une herbe aromatique aux feuilles fines et d'#130'licates, au go'#150't doux et l'#130'g'#138'rement anis'#130', souvent utilis'#130'e pour parfumer sauces, soupes, omelettes et salades.'#2'B'#1'Cer',
    'ise'#2'Cherry'#2'Cereza'#2'Prunus avium'#2#5'un petit fruit rouge '#133' noyau, sucr'#130' ou acidul'#130', utilis'#130' frais, confit ou en p'#131'tisserie.'#2'A'#1'Cerises confites'#2'Candied cherries'#2'Cerezas confitadas'#2'-'#2#5'une cerise conserv'#130'e dans du sucre, utilis'#130'e pour d'#130'corer et aromatiser g'#131'te',
    'aux, p'#131'tisseries et desserts.'#2'H'#1'Cerises s'#130'ch'#130'es'#2'Dried cherries'#2'Cerezas secas'#2'Prunus avium'#2#5'une cerise d'#130'shydrat'#130'e, sucr'#130'e et moelleuse, parfaite pour les g'#131'teaux, les mueslis et les m'#130'langes de fruits secs.'#2'A'#1'Champignon de couche'#2'Button mushroom'#2'Champi'#164#162,
    'n de cultivo'#2'Agaricus bisporus'#2#5'un champignon cultiv'#130' en int'#130'rieur, '#133' saveur douce et texture ferme, utilis'#130' dans de nombreuses pr'#130'parations culinaires.'#2'A'#1'Champignon de paille'#2'Straw mushroom'#2'Champi'#164#162'n de paja'#2'Volvariella volvacea'#2#5'un champignon cultiv'#130' s',
    'ur paille, tr'#138's utilis'#130' en Asie, tendre et l'#130'g'#138'rement sucr'#130', parfait pour les saut'#130's et soupes.'#2'A'#1'Champignons'#2'Mushrooms'#2'Champi'#164'ones'#2'Fungi'#2'Cet ingr'#130'dient d'#130'signe les divers champignons comestibles, riches en umami et utilis'#130's dans une vari'#130't'#130' de plats.'#2'A'#1,
    'Champignons blancs'#2'White mushrooms'#2'Champi'#164'ones blancos'#2'Agaricus bisporus'#2#5'un champignon frais '#133' chapeau blanc, ferme et neutre en go'#150't, adapt'#130' aux salades, sauces et plats saut'#130's.'#2'A'#1'Champignons noirs'#2'Black fungus / Wood ear'#2'Hongo negro'#2'Auricularia auricu',
    'la-judae'#2#5'un champignon noir comestible, croquant et g'#130'latineux, utilis'#130' dans la cuisine asiatique, notamment dans les soupes et saut'#130's.'#2'A'#1'Channa'#2'Snake gourd'#2'Calabaza serpiente'#2'Trichosanthes cucumerina'#2#5'un l'#130'gume tropical allong'#130', '#133' chair douce, souvent ',
    'utilis'#130' dans les currys et plats mijot'#130's.'#2'A'#1'Chanterelle cendr'#130'e'#2'Grey chanterelle'#2'Cantarela ceniza'#2'Cantharellus cinereus'#2#5'un champignon sauvage gris, d'#130'licat et parfum'#130', employ'#130' saut'#130' ou en sauce pour rehausser les plats.'#2'A'#1'Chanterelle commune'#2'Golden chan',
    'terelle'#2'Rebozuelo com'#163'n'#2'Cantharellus cibarius'#2#5'un champignon jaune dor'#130', aromatique et ferme, parfait pour les saut'#130's, sauces et omelettes.'#2'A'#1'Chanterelle en trompette'#2'Black trumpet'#2'Trompette de la mort'#2'Craterellus cornucopioides'#2#5'un champignon noir en fo',
    'rme de trompette, intense en go'#150't, souvent s'#130'ch'#130' pour aromatiser sauces et risottos.'#2'A'#1'Chanterelle s'#130'ch'#130'e'#2'Dried chanterelle'#2'Cantarela seca'#2'Cantharellus cibarius siccus'#2#5'une chanterelle d'#130'shydrat'#130'e, concentrant sa saveur fruit'#130'e et bois'#130'e, id'#130'ale pour les',
    ' plats mijot'#130's et les sauces.'#2'A'#1'Chapelure'#2'Breadcrumbs'#2'Pan rallado'#2'-'#2#5'du pain s'#130'ch'#130' et '#130'miett'#130', utilis'#130' pour paner, gratiner et '#130'paissir certaines pr'#130'parations.'#2'H'#1'Charentais lisse'#2'Charentais melon'#2'Mel'#162'n Charentais'#2'Cucumis melo var. cantalupensis'#2#5'un melon',
    ' rond et lisse, '#133' chair orange sucr'#130'e et parfum'#130'e, parfait pour les desserts ou en salade de fruits.'#2'A'#1'Charlotte'#2'Charlotte potato'#2'Patata Charlotte'#2'Solanum tuberosum var. Charlotte'#2#5'une pomme de terre '#133' chair ferme, adapt'#130'e aux gratins, salades et cuisson',
    ' vapeur.'#2'A'#1'Chayotte'#2'Chayote'#2'Chayote / Pataste'#2'Sechium edule'#2#5'un l'#130'gume vert en forme de poire, '#133' chair croquante et douce, utilis'#130' dans les saut'#130's, soupes et gratins.'#2'A'#1'Cheshire'#2'Cheshire cheese'#2'Queso Cheshire'#2'Lactis vacca'#2#5'un fromage anglais '#133' p'#131'te friab',
    'le, au go'#150't sal'#130' et l'#130'g'#138'rement acidul'#130', souvent utilis'#130' en cuisine.'#2'P'#1'Chicor'#130'e fris'#130'e'#2'Curly endive'#2'Escarola rizada'#2'Cichorium endivia var. crispum'#2#5'une salade '#133' feuilles fris'#130'es, l'#130'g'#138'rement am'#138're, souvent utilis'#130'e en salade ou brais'#130'e comme l'#130'gume d''accom',
    'pagnement.'#2'A'#1'Chicor'#130'e sauvage'#2'Wild chicory'#2'Achicoria silvestre'#2'Cichorium intybus'#2#5'une plante sauvage aux feuilles l'#130'g'#138'rement am'#138'res, utilis'#130'e en salade ou comme l'#130'gume cuit.'#2'A'#1'Chilliwack'#2'Chilliwack apple'#2'Manzana Chilliwack'#2'Malus domestica var. Chilliwack',
    #2#5'une pomme croquante et juteuse, id'#130'ale '#133' croquer ou '#133' cuisiner en compotes et tartes.'#2'A'#1'Chlorophylle liquide'#2'Liquid chlorophyll'#2'Clorofila l'#161'quida'#2'-'#2#5'un colorant naturel vert, extrait des plantes, utilis'#130' pour colorer p'#131'tisseries et boissons.'#2'H'#1'Chocolat',
    ' '#133' cuire'#2'Cooking chocolate'#2'Chocolate para cocinar'#2'-'#2#5'un chocolat destin'#130' '#133' la cuisson, utilis'#130' pour fondre et incorporer dans desserts, g'#131'teaux et sauces.'#2'H'#1'Chou'#2'Cabbage'#2'Col'#2'Brassica oleracea'#2#5'un l'#130'gume '#133' feuilles compactes, riche en fibres, utilis'#130' cru ',
    'en salade ou cuit dans divers plats.'#2'A'#1'Chou cabus'#2'Head cabbage'#2'Col de cabeza'#2'Brassica oleracea var. capitata'#2#5'un chou rond '#133' feuilles serr'#130'es, appr'#130'ci'#130' pour la choucroute, les soupes et les brais'#130's.'#2'A'#1'Chou chinois'#2'Chinese cabbage / Napa cabbage'#2'Col china',
    #2'Brassica rapa subsp. pekinensis'#2#5'un chou allong'#130' aux feuilles tendres, tr'#138's utilis'#130' dans les saut'#130's, soupes et salades asiatiques.'#2'A'#1'Chou de Bruxelles'#2'Brussels sprouts'#2'Coles de Bruselas'#2'Brassica oleracea var. gemmifera'#2#5'un petit chou vert formant des bo',
    'urgeons serr'#130's, souvent r'#147'ti ou cuit '#133' la vapeur.'#2'A'#1'Chou de Milan'#2'Savoy cabbage'#2'Col de Mil'#160'n'#2'Brassica oleracea var. sabauda'#2#5'un chou '#133' feuilles frip'#130'es, tendre et savoureux, id'#130'al pour les gratins et farcis.'#2'A'#1'Chou de Milan'#2'Savoy cabbage'#2'Col rizado'#2'Brass',
    'ica oleracea var. sabauda'#2#5'similaire au pr'#130'c'#130'dent, '#133' feuilles vertes et gaufr'#130'es, utilis'#130' pour les soupes et plats mijot'#130's.'#2'A'#1'Chou fris'#130#2'Kale'#2'Col rizado'#2'Brassica oleracea var. sabellica'#2#5'un chou aux feuilles tr'#138's fris'#130'es et vert fonc'#130', riche en vitamines',
    ', consomm'#130' cru ou cuit.'#2'A'#1'Chou rouge'#2'Red cabbage'#2'Col lombarda'#2'Brassica oleracea var. capitata f. rubra'#2#5'un chou '#133' feuilles rouges ou violettes, l'#130'g'#138'rement sucr'#130', utilis'#130' en salade ou cuit en brais'#130'.'#2'A'#1'Chou vert'#2'Green cabbage'#2'Col verde'#2'Brassica oleracea v',
    'ar. capitata f. alba'#2#5'un chou '#133' feuilles vertes, polyvalent pour salades, soupes et plats cuits.'#2'A'#1'Chou-fleur'#2'Cauliflower'#2'Coliflor'#2'Brassica oleracea var. botrytis'#2#5'un l'#130'gume '#133' t'#136'te blanche compacte, tendre et l'#130'g'#138'rement sucr'#130'e, utilis'#130' cru, vapeur ou r'#147't',
    'i.'#2'A'#1'Chou-rave'#2'Kohlrabi'#2'Colinabo'#2'Brassica oleracea var. gongylodes'#2#5'un l'#130'gume '#133' tige renfl'#130'e et croquante, consomm'#130' cru en salade ou cuit comme l'#130'gume d''accompagnement.'#2'A'#1'Choucroute'#2'Sauerkraut'#2'Chucrut'#2'Brassica oleracea var. capitata'#2#5'du chou ferment'#130', ut',
    'ilis'#130' comme accompagnement ou ingr'#130'dient pour plats traditionnels.'#2'H'#1'Cho'#139'-sam'#2'Choy sum'#2'Cho'#161' sum'#2'Brassica rapa var. parachinensis'#2#5'un l'#130'gume asiatique aux tiges et feuilles tendres, utilis'#130' dans les saut'#130's et soupes.'#2'A'#1'Chutney de fruits'#2'Fruit chutney'#2'Chut',
    'ney de frutas'#2'-'#2#5'une pr'#130'paration sucr'#130'e-acidul'#130'e '#133' base de fruits et d'''#130'pices, utilis'#130'e comme condiment pour viandes et fromages.'#2'H'#1'Chutney de tomates'#2'Tomato chutney'#2'Chutney de tomates'#2'-'#2#5'une pr'#130'paration sucr'#130'e-acidul'#130'e '#133' base de tomates et d'''#130'pices, uti',
    'lis'#130'e comme condiment pour plats chauds ou froids.'#2'H'#1'Chutney doux'#2'Sweet chutney'#2'Chutney dulce'#2'-'#2#5'un condiment fruit'#130' et l'#130'g'#138'rement sucr'#130', utilis'#130' pour accompagner viandes, fromages et plats exotiques.'#2'H'#1'Chutney '#133' la mangue'#2'Mango chutney'#2'Chutney de mango'#2,
    '-'#2#5'une pr'#130'paration sucr'#130'e-acidul'#130'e '#133' base de mangue et d'''#130'pices, utilis'#130'e comme condiment pour viandes et plats exotiques.'#2'H'#1'Ciboulette'#2'Chives'#2'Cebollino'#2'Allium schoenoprasum'#2#5'une herbe aromatique aux tiges fines et creuses, au go'#150't doux d''oignon, utilis'#130,
    'e pour relever salades, omelettes, sauces et plats cuisin'#130's.'#2'B'#1'Cinq-'#130'pices'#2'Five-spice powder'#2'Cinco especias chinas'#2'- (m'#130'lange culinaire)'#2#5'un m'#130'lange aromatique chinois compos'#130' de poivre de Sichuan, d''anis '#130'toil'#130', de fenouil, de clou de girofle et de cann',
    'elle, utilis'#130' pour parfumer viandes, volailles et poissons.'#2'B'#1'Citron'#2'Lemon'#2'Lim'#162'n'#2'Citrus limon'#2#5'un agrume jaune, acidul'#130' et parfum'#130', utilis'#130' pour aromatiser plats, boissons et desserts.'#2'A'#1'Citron en conserve'#2'Preserved lemon'#2'Lim'#162'n en conserva'#2'-'#2#5'un citron c',
    'onserv'#130' dans du sel ou du sucre, utilis'#130' pour parfumer sauces, tajines et plats m'#130'diterran'#130'ens.'#2'H'#1'Citron vert (lime)'#2'Lime'#2'Lima'#2'Citrus aurantiifolia'#2#5'un petit agrume vert au go'#150't acide et frais, utilis'#130' dans les cocktails, sauces et marinades.'#2'A'#1'Cliban'#2'Cl',
    'iban apple'#2'Manzana Cliban'#2'Malus domestica var. Cliban'#2#5'une pomme ferme et sucr'#130'e, adapt'#130'e '#133' la consommation crue ou '#133' la cuisson en desserts.'#2'A'#1'Clotted cream'#2'Clotted cream'#2'Nata coagulada'#2'Lac coagulatum'#2#5'une cr'#138'me '#130'paisse anglaise, obtenue par chauffage l',
    'ent du lait, utilis'#130'e pour accompagner les scones.'#2'P'#1'Clou de girofle'#2'Clove'#2'Clavo de olor'#2'Syzygium aromaticum'#2#5'un bouton floral s'#130'ch'#130' au go'#150't chaud, sucr'#130' et piquant, employ'#130' pour aromatiser plats mijot'#130's, marinades, desserts et boissons chaudes.'#2'B'#1'Cl'#130'men',
    'tine'#2'Clementine'#2'Clementina'#2'Citrus '#158' clementina'#2#5'un agrume petit et juteux, facile '#133' peler, id'#130'al '#133' consommer frais ou en salade de fruits.'#2'A'#1'Coco blanc'#2'White bean'#2'Frijol blanco'#2'Phaseolus vulgaris'#2#5'un haricot sec blanc, riche en prot'#130'ines et fibres, utili',
    's'#130' dans les soupes, salades et plats mijot'#130's.'#2'A'#1'Coco rose (haricot borlotti)'#2'Borlotti bean'#2'Frijol borlotti'#2'Phaseolus vulgaris'#2#5'un haricot rose '#133' t'#131'ches rouges, cr'#130'meux '#133' la cuisson, employ'#130' dans les plats italiens et rago'#150'ts.'#2'A'#1'Coeur de Poitevin'#2'Coeur de',
    ' Poitevin cheese'#2'Queso Coraz'#162'n de Poitevin'#2'Lactis capra'#2#5'un fromage de ch'#138'vre en forme de cour, '#133' p'#131'te molle et go'#150't d'#130'licat, symbole de la r'#130'gion poitevine.'#2'P'#1'Coing'#2'Quince'#2'Membrillo'#2'Cydonia oblonga'#2#5'un fruit jaune dur et parfum'#130', utilis'#130' cuit en confitu',
    'res, p'#131'tes de fruits ou compotes.'#2'A'#1'Colonel yate'#2'Colonel Yate apple'#2'Manzana Colonel Yate'#2'Malus domestica var. Colonel Yate'#2#5'une pomme juteuse et acidul'#130'e, adapt'#130'e '#133' la cuisson ou '#133' la consommation crue.'#2'A'#1'Colorants alimentaires'#2'Food coloring'#2'Colorantes a',
    'limentarios'#2'-'#2#5'une substance utilis'#130'e pour colorer aliments et p'#131'tisseries, sous forme liquide, poudre ou gel.'#2'H'#1'Concentr'#130' de tomates'#2'Tomato paste'#2'Concentrado de tomate'#2'-'#2#5'une pur'#130'e de tomates '#130'paissie, utilis'#130'e pour enrichir sauces, soupes et plats mijo',
    't'#130's.'#2'H'#1'Concombre'#2'Cucumber'#2'Pepino'#2'Cucumis sativus'#2#5'un l'#130'gume vert croquant et rafra'#140'chissant, consomm'#130' cru en salade ou en pickles.'#2'A'#1'Concombre de serre'#2'Greenhouse cucumber'#2'Pepino de invernadero'#2'Cucumis sativus'#2#5'un concombre cultiv'#130' sous serre, '#133' peau fin',
    'e et saveur douce, id'#130'al pour les salades.'#2'A'#1'Concombre hollandais'#2'Dutch cucumber'#2'Pepino holand'#130's'#2'Cucumis sativus'#2#5'un concombre long et fin, sans p'#130'pins, parfait pour les salades et crudit'#130's.'#2'A'#1'Concombre libanais'#2'Lebanese cucumber'#2'Pepino liban'#130's'#2'Cucumis s',
    'ativus'#2#5'un petit concombre tendre et croquant, utilis'#130' dans les salades m'#130'diterran'#130'ennes.'#2'A'#1'Condiment aux citrons verts'#2'Lime condiment'#2'Condimento de lim'#162'n verde'#2'-'#2#5'une pr'#130'paration '#133' base de citrons verts, utilis'#130'e pour relever viandes, poissons et plats ',
    'exotiques.'#2'H'#1'Condiment aux cornichons'#2'Pickle condiment'#2'Condimento de pepinillos'#2'-'#2#5'une pr'#130'paration aromatique de cornichons, utilis'#130'e pour accompagner sandwiches, viandes et plats froids.'#2'H'#1'Condiment aux ma'#139's doux'#2'Sweet corn condiment'#2'Condimento de ma'#161'z ',
    'dulce'#2'-'#2#5'une pr'#130'paration '#133' base de ma'#139's doux, utilis'#130'e pour garnir sandwiches, salades et plats cuisin'#130's.'#2'H'#1'Condiment '#133' la mangue'#2'Mango condiment'#2'Condimento de mango'#2'-'#2#5'une pr'#130'paration '#133' base de mangue et d'''#130'pices, utilis'#130'e pour accompagner viandes, from',
    'ages et plats exotiques.'#2'H'#1'Confiture d''abricots'#2'Apricot jam'#2'Mermelada de albaricoque'#2'-'#2#5'une pr'#130'paration sucr'#130'e de fruits d''abricots cuits, utilis'#130'e pour tartiner pains, p'#131'tisseries et desserts.'#2'H'#1'Confiture de fraises'#2'Strawberry jam'#2'Mermelada de fresa'#2'-'#2#5,
    'une pr'#130'paration sucr'#130'e '#133' base de fraises cuites, utilis'#130'e pour tartiner, garnir ou aromatiser desserts et p'#131'tisseries.'#2'H'#1'Confiture de framboises'#2'Raspberry jam'#2'Mermelada de frambuesa'#2'-'#2#5'une pr'#130'paration sucr'#130'e '#133' base de framboises, utilis'#130'e pour tartiner p',
    'ains, g'#131'teaux et desserts.'#2'H'#1'Conf'#130'rence'#2'Conference pear'#2'Pera Conference'#2'Pyrus communis var. Conference'#2#5'une poire allong'#130'e, juteuse et sucr'#130'e, id'#130'ale pour manger fra'#140'che ou cuire.'#2'A'#1'Corella'#2'Corella pear'#2'Pera Corella'#2'Pyrus communis var. Corella'#2#5'une poire',
    ' douce et croquante, tr'#138's parfum'#130'e, consomm'#130'e fra'#140'che ou en dessert.'#2'A'#1'Coriandre'#2'Coriander / Cilantro'#2'Cilantro / Coriandro'#2'Coriandrum sativum'#2#5'une herbe aromatique aux feuilles fra'#140'ches et aux graines parfum'#130'es, utilis'#130'e pour rehausser les plats orientau',
    'x, asiatiques et m'#130'diterran'#130'ens.'#2'B'#1'Cornichon '#133' l''aneth'#2'Dill pickle'#2'Pepinillo eneldo'#2'-'#2#5'un petit concombre conserv'#130' avec aneth et vinaigre, utilis'#130' pour accompagner viandes et sandwiches.'#2'H'#1'Cornichons'#2'Pickles'#2'Pepinillos'#2'-'#2#5'un petit concombre conserv'#130' dans',
    ' du vinaigre ou de la saumure, utilis'#130' comme condiment ou garniture.'#2'H'#1'Cornille (dolique '#133' oeil noir)'#2'Black-eyed pea'#2'Frijol ojo negro'#2'Vigna unguiculata'#2#5'une l'#130'gumineuse '#133' oil noir, riche en prot'#130'ines, utilis'#130'e dans les rago'#150'ts et salades.'#2'A'#1'Cottage chees',
    'e'#2'Cottage cheese'#2'Reques'#162'n / Queso cottage'#2'Caseus lactis'#2#5'un fromage frais granuleux '#133' p'#131'te molle, riche en prot'#130'ines et souvent utilis'#130' dans les plats l'#130'gers ou salades.'#2'P'#1'Cottage cheese en cr'#138'me'#2'Creamed cottage cheese'#2'Reques'#162'n cremoso'#2'Caseus lactis crem',
    'osus'#2#5'une version plus douce et onctueuse du cottage cheese, enrichie de cr'#138'me pour une texture lisse et velout'#130'e.'#2'P'#1'Courge'#2'Squash'#2'Calabaza'#2'Cucurbita'#2#5'un l'#130'gume '#133' chair ferme, sucr'#130'e ou neutre, consomm'#130' r'#147'ti, en soupe ou en gratin.'#2'A'#1'Courge "acorn"'#2'Acorn',
    ' squash'#2'Calabaza bellota'#2'Cucurbita pepo'#2#5'une petite courge en forme de gland, '#133' chair douce, souvent r'#147'tie ou farcie.'#2'A'#1'Courge "Butternut"'#2'Butternut squash'#2'Calabaza butternut'#2'Cucurbita moschata'#2#5'une courge allong'#130'e '#133' chair douce et orang'#130'e, parfaite pour',
    ' les soupes, pur'#130'es et gratins.'#2'A'#1'Courge "golden nugget"'#2'Golden nugget squash'#2'Calabaza golden nugget'#2'Cucurbita maxima'#2#5'une courge ronde et dor'#130'e, '#133' chair sucr'#130'e, utilis'#130'e r'#147'tie ou en soupe.'#2'A'#1'Courge "Jap"'#2'Japanese pumpkin'#2'Calabaza japonesa'#2'Cucurbita maxi',
    'ma'#2#5'une courge japonaise '#133' chair sucr'#130'e et ferme, id'#130'ale pour les soupes, pur'#130'es et plats mijot'#130's.'#2'A'#1'Courge "kabocha"'#2'Kabocha squash'#2'Calabaza kabocha'#2'Cucurbita maxima'#2#5'une courge japonaise verte et sucr'#130'e, '#133' texture cr'#130'meuse, id'#130'ale pour les soupes et pu',
    'r'#130'es.'#2'A'#1'Courgette'#2'Zucchini'#2'Calabac'#161'n'#2'Cucurbita pepo'#2#5'un l'#130'gume vert allong'#130', tendre et neutre en go'#150't, consomm'#130' cru, saut'#130' ou en gratin.'#2'A'#1'Cox''s orange pippin'#2'Cox''s orange pippin apple'#2'Manzana Cox''s orange pippin'#2'Malus domestica var. Cox''s Orange Pippin'#2,
    #5'une pomme sucr'#130'e et aromatique, parfaite pour manger crue ou en dessert.'#2'A'#1'Crayeux de Roncq'#2'Crayeux de Roncq cheese'#2'Queso Crayeux de Roncq'#2'Lactis vacca'#2#5'un fromage du Nord de la France, '#133' p'#131'te molle et cro'#150'te fleurie, caract'#130'ris'#130' par une texture crayeus',
    'e et un go'#150't doux.'#2'P'#1'Cream cheese'#2'Cream cheese'#2'Queso crema'#2'Caseus cremosus'#2#5'un fromage frais onctueux, souvent utilis'#130' pour les desserts, les gla'#135'ages ou les tartines.'#2'P'#1'Cresson de fontaine'#2'Watercress'#2'Berro'#2'Nasturtium officinale'#2#5'une plante aquatique aux',
    ' feuilles piquantes et poivr'#130'es, utilis'#130'e en salade et en soupe.'#2'A'#1'Cresson de jardin'#2'Garden cress'#2'Mastuerzo / berro de jard'#161'n'#2'Lepidium sativum'#2#5'une plante potag'#138're aux feuilles l'#130'g'#138'rement piquantes, souvent ajout'#130'e aux salades et sandwichs.'#2'A'#1'Crottin'#2'Cro',
    'ttin cheese'#2'Queso Crottin'#2'Caseus caprinus'#2#5'un petit fromage de ch'#138'vre, '#133' p'#131'te molle, au go'#150't qui s''affirme avec l''affinage.'#2'P'#1'Crottin de Chavignol'#2'Crottin de Chavignol cheese'#2'Queso Crottin de Chavignol'#2'Caseus caprinus chaviniacensis'#2#5'un fromage de ch'#138'vre',
    ' AOP du Berry, '#133' p'#131'te molle, appr'#130'ci'#130' pour sa texture fine et son go'#150't de noisette.'#2'P'#1'Cr'#138'me aigre'#2'Sour cream'#2'Crema agria'#2'Lac acidum'#2#5'une cr'#138'me ferment'#130'e '#133' la saveur acidul'#130'e, souvent utilis'#130'e en cuisine ou en garniture.'#2'P'#1'Cr'#138'me de tartre'#2'Cream of tartar'#2,
    'Crema t'#160'rtara'#2'Potassium bitartrate'#2#5'un sel acide d'#130'riv'#130' du raisin, utilis'#130' comme stabilisant dans les blancs d''oufs et levure chimique.'#2'H'#1'Cr'#138'me double'#2'Double cream'#2'Crema doble'#2'Lac cremosus'#2'duplex Cet ingr'#130'dient est une cr'#138'me tr'#138's '#130'paisse et riche en mati',
    #138'res grasses, parfaite pour les desserts et sauces.'#2'P'#1'Cr'#138'me fleurette'#2'Whipping cream'#2'Nata l'#161'quida'#2'Lac liquefactus'#2#5'une cr'#138'me fluide non ferment'#130'e, utilis'#130'e pour la chantilly ou les pr'#130'parations l'#130'g'#138'res.'#2'P'#1'Cr'#138'me '#130'paisse'#2'Thick cream / Heavy cream'#2'Crema esp',
    'esa'#2'Lac densum'#2#5'une cr'#138'me riche et ferment'#130'e, '#133' la texture ferme, id'#130'ale pour la cuisine et les sauces.'#2'P'#1'Cr'#138'me '#130'paisse l'#130'g'#138're'#2'Light thick cream'#2'Crema espesa ligera'#2'Lac levissimus'#2#5'une version all'#130'g'#130'e de la cr'#138'me '#130'paisse, conservant l''onctuosit'#130' tout en ',
    'r'#130'duisant la teneur en mati'#138'res grasses.'#2'P'#1'Cumin'#2'Cumin'#2'Comino'#2'Cuminum cyminum'#2#5'une graine aromatique au go'#150't chaud et terreux, tr'#138's utilis'#130'e dans les cuisines orientales, indiennes et m'#130'diterran'#130'ennes pour relever viandes, sauces et currys.'#2'B'#1'Cumin noir'#2,
    'Black cumin / Nigella'#2'Comino negro / Neguilla'#2'Nigella sativa'#2#5'une petite graine noire au go'#150't l'#130'g'#138'rement amer et poivr'#130', employ'#130'e pour aromatiser pains, currys et plats du Moyen-Orient.'#2'B'#1'Curcuma'#2'Turmeric'#2'C'#163'rcuma'#2'Curcuma longa'#2#5'une racine jaune-orang'#130'e r',
    #130'duite en poudre, utilis'#130'e pour colorer et parfumer les plats, notamment dans les currys, les sauces et les riz.'#2'B'#1'Curry en poudre'#2'Curry powder'#2'Polvo de curry'#2'- (m'#130'lange culinaire)'#2#5'un m'#130'lange d'''#130'pices compos'#130' g'#130'n'#130'ralement de curcuma, coriandre, cumin, g',
    'ingembre et fenugrec, utilis'#130' pour parfumer plats indiens, volailles et sauces.'#2'B'#1'Custard en poudre'#2'Custard powder'#2'Polvo para natillas'#2'-'#2#5'une pr'#130'paration en poudre '#133' base de lait et amidon, utilis'#130'e pour pr'#130'parer rapidement cr'#138'me anglaise ou dessert cr'#130'm',
    'eux.'#2'H'#1'C'#131'pre'#2'Caper'#2'Alcaparra'#2'Capparis spinosa'#2#5'un bouton floral marin'#130' au go'#150't sal'#130' et acidul'#130', souvent utilis'#130' pour relever sauces, poissons et plats m'#130'diterran'#130'ens.'#2'B'#1'C'#138'be s'#130'ch'#130#2'Dried onion mushroom'#2'Hongo cebolla seco'#2'Boletus edulis'#2#5'un champignon s'#130'ch',
    #130', '#133' saveur bois'#130'e et concentr'#130'e, id'#130'al pour les sauces et risottos.'#2'A'#1'C'#130'leri-blanche'#2'Celery'#2'Apio'#2'Apium graveolens var. dulce'#2#5'une vari'#130't'#130' de c'#130'leri '#133' tiges croquantes et aromatiques, utilis'#130'e crue ou cuite.'#2'A'#1'C'#130'leri-rave'#2'Celeriac / Root celery'#2'Apio nabo',
    #2'Apium graveolens var. rapaceum'#2#5'une racine de c'#130'leri ronde et ferme, '#133' saveur douce, consomm'#130'e en pur'#130'e ou r'#147'tie.'#2'A'#1'C'#130'leri-rave au vinaigre'#2'Pickled celeriac'#2'Apio nabo en vinagre'#2'Apium graveolens var. rapaceum'#2#5'du c'#130'leri-rave conserv'#130' dans du vinaigre, u',
    'tilis'#130' comme condiment ou garniture de plats froids.'#2'H'#1'Daikon'#2'Daikon radish'#2'R'#160'bano daikon'#2'Raphanus sativus var. longipinnatus'#2#5'un radis blanc long et croquant, doux et juteux, utilis'#130' cru, marin'#130' ou cuit.'#2'A'#1'Dan-ben hannah israeli'#2'Israeli Dan-ben Hannah m',
    'elon'#2'Mel'#162'n Dan-ben Hannah'#2'Cucumis melo var. inodorus'#2#5'un melon sucr'#130' '#133' chair orange p'#131'le et parfum'#130'e, parfait frais ou en salade de fruits.'#2'A'#1'Danablu'#2'Danablu cheese'#2'Queso azul dan'#130's'#2'Caseus caeruleus danicus'#2#5'un fromage bleu danois '#133' p'#131'te persill'#130'e, au go',
    #150't piquant et texture cr'#130'meuse.'#2'P'#1'Datte'#2'Date'#2'D'#160'til'#2'Phoenix dactylifera'#2#5'un fruit sucr'#130' et charnu du palmier dattier, consomm'#130' frais ou s'#130'ch'#130', souvent utilis'#130' dans les desserts et p'#131'tisseries.'#2'A'#1'Dattes s'#130'ch'#130'es'#2'Dried dates'#2'D'#160'tiles secos'#2'Phoenix dactylifera',
    #2#5'une datte d'#130'shydrat'#130'e, concentrant sa douceur et sa texture moelleuse, id'#130'ale pour les collations et p'#131'tisseries.'#2'A'#1'Deep Blue'#2'Deep Blue cheese'#2'Queso Deep Blue'#2'Caseus caeruleus profundus'#2#5'un fromage bleu anglais moderne, riche et cors'#130', au go'#150't intense ',
    'et '#133' la p'#131'te onctueuse.'#2'P'#1'Delaware'#2'Delaware grape'#2'Uva Delaware'#2'Vitis labrusca'#2#5'un raisin petit et sucr'#130', utilis'#130' pour la consommation fra'#140'che, le jus et la vinification.'#2'A'#1'Desir'#130'e'#2'Desir'#130'e potato'#2'Patata Desir'#130'e'#2'Solanum tuberosum'#2#5'une pomme de terre rouge ',
    #133' chair ferme, adapt'#130'e '#133' la cuisson vapeur, r'#147'tie ou en pur'#130'e.'#2'A'#1'Dextrose'#2'Dextrose'#2'Dextrosa'#2'D-glucose'#2#5'un sucre simple d'#130'riv'#130' du ma'#139's ou de l''amidon, utilis'#130' pour sucrer, fermenter ou aromatiser p'#131'tisseries et boissons.'#2'H'#1'Dolcelatte'#2'Dolcelatte cheese'#2'Que',
    'so Dolcelatte'#2'Caseus caeruleus dulcis'#2#5'un fromage italien bleu doux, '#133' la texture cr'#130'meuse et au go'#150't moins prononc'#130' que le gorgonzola.'#2'P'#1'Double Gloucester'#2'Double Gloucester cheese'#2'Queso Double Gloucester'#2'Caseus gloucesterii duplex'#2#5'un fromage anglais '#133' ',
    'p'#131'te dure, de couleur orang'#130'e, au go'#150't beurr'#130' et l'#130'g'#138'rement noisett'#130'.'#2'P'#1'Doyenn'#130' du comice'#2'Comice pear'#2'Pera Doyenn'#130' du Comice'#2'Pyrus communis var. Doyenn'#130' du Comice'#2#5'une poire juteuse et sucr'#130'e, tr'#138's parfum'#130'e, id'#130'ale pour la consommation crue ou les desser',
    'ts.'#2'A'#1'Ducketts Caerphilly'#2'Ducketts Caerphilly cheese'#2'Queso Ducketts Caerphilly'#2'Caseus caerphillanus'#2#5'un fromage gallois '#133' p'#131'te friable, au go'#150't frais et acidul'#130', souvent consomm'#130' jeune.'#2'P'#1'Dukkah'#2'Dukkah'#2'Dukkah'#2'- (m'#130'lange culinaire '#130'gyptien)'#2#5'un m'#130'lange '#130'g',
    'yptien de noix, de graines et d'''#130'pices broy'#130'es, servi en accompagnement du pain et de l''huile d''olive.'#2'B'#1'Durian'#2'Durian'#2'Duri'#162'n'#2'Durio zibethinus'#2#5'un fruit tropical connu pour son odeur forte et sa chair cr'#130'meuse et sucr'#130'e, consomm'#130' frais ou en dessert.'#2'A'#1'E',
    'arly Laxton Brogdale'#2'Early Laxton Brogdale apple'#2'Manzana Early Laxton Brogdale'#2'Malus domestica var. Early Laxton Brogdale'#2#5'une pomme pr'#130'coce, douce et juteuse, id'#130'ale pour manger fra'#140'che ou cuire.'#2'A'#1'Eau de fleur d''oranger'#2'Orange blossom water'#2'Agua de flo',
    'r de azahar'#2'-'#2#5'un distillat aromatique des fleurs d''oranger, utilis'#130' pour parfumer p'#131'tisseries, desserts et boissons.'#2'H'#1'Eau de rose'#2'Rose water'#2'Agua de rosas'#2'-'#2#5'un distillat aromatique des p'#130'tales de rose, utilis'#130' pour parfumer p'#131'tisseries, desserts et bo',
    'issons.'#2'H'#1'Echalote'#2'Shallot'#2'Chalota'#2'Allium ascalonicum'#2#5'un petit bulbe proche de l''oignon, au go'#150't fin et l'#130'g'#138'rement sucr'#130', utilis'#130' cru ou cuit.'#2'A'#1'Eclats de chocolat'#2'Chocolate chips / Chunks'#2'Trozos de chocolate'#2'-'#2#5'constitu'#130' de petits morceaux de chocolat,',
    ' utilis'#130's pour p'#131'tisseries, biscuits et desserts.'#2'H'#1'Ecorce d''agrumes s'#130'ch'#130'e'#2'Dried citrus peel'#2'C'#160'scara de c'#161'tricos seca'#2'Citrus spp.'#2#5'l'''#130'corce d''agrumes d'#130'shydrat'#130'e, parfum'#130'e et am'#138're, utilis'#130'e pour aromatiser desserts, confiseries et boissons.'#2'A'#1'Edam'#2'Edam',
    ' cheese'#2'Queso Edam'#2'Caseus edamensis'#2#5'un fromage n'#130'erlandais '#133' p'#131'te semi-dure et cro'#150'te rouge, au go'#150't doux et l'#130'g'#138'rement sal'#130'.'#2'P'#1'Edulcorant de synth'#138'se'#2'Artificial sweetener'#2'Edulcorante sint'#130'tico'#2'-'#2#5'une substance chimique utilis'#130'e pour sucrer aliments et ',
    'boissons sans apporter de calories.'#2'H'#1'Eggiano Parmigiano'#2'Eggiano Parmigiano cheese'#2'Queso tipo Parmigiano Eggiano'#2'Caseus parmigianus imitatus'#2#5'une imitation du parmesan, '#133' p'#131'te dure et saveur sal'#130'e, utilis'#130'e r'#131'p'#130'e dans les plats italiens.'#2'P'#1'Emlett'#2'Emlett ',
    'cheese'#2'Queso Emlett'#2'Lactis vacca'#2#5'un fromage '#133' p'#131'te semi-ferme, au go'#150't doux et l'#130'g'#138'rement acidul'#130', souvent utilis'#130' en tranches ou dans les sandwiches.'#2'P'#1'Emmental'#2'Emmental cheese'#2'Queso Emmental'#2'Lactis vacca'#2#5'un fromage suisse '#133' p'#131'te dure et trous caract'#130,
    'ristiques, au go'#150't fruit'#130' et l'#130'g'#138'rement noisett'#130', id'#130'al pour gratins et fondues.'#2'P'#1'Empire'#2'Empire apple'#2'Manzana Empire'#2'Malus domestica var. Empire'#2#5'une pomme croquante et sucr'#130'e, id'#130'ale '#133' croquer ou pour cuisiner tartes et compotes.'#2'A'#1'Endive'#2'Endive / Belg',
    'ian endive'#2'Endibia'#2'Cichorium endivia var. latifolia'#2#5'une chicor'#130'e '#133' c'#147'nes blancs et feuilles serr'#130'es, l'#130'g'#138'rement am'#138're, consomm'#130'e crue en salade ou cuite.'#2'A'#1'Enokitake'#2'Enoki mushroom'#2'Hongo enoki'#2'Flammulina velutipes'#2#5'un champignon fin et blanc, '#133' texture ',
    'croquante, souvent utilis'#130' dans les soupes et plats asiatiques.'#2'A'#1'Epices '#133' saumure'#2'Pickling spices'#2'Especias para encurtidos'#2'- (m'#130'lange culinaire)'#2#5'un assemblage d'''#130'pices aromatiques comme la moutarde, le laurier, le poivre et le clou de girofle, utilis'#130' ',
    'pour parfumer les marinades et les conserves.'#2'B'#1'Epicure'#2'Epicure cheese'#2'Queso Epicure'#2'Lactis vacca'#2#5'un fromage cr'#130'meux et aromatique, appr'#130'ci'#130' pour les plateaux de fromages et les accompagnements raffin'#130's.'#2'P'#1'Epinards'#2'Spinach'#2'Espinaca'#2'Spinacia oleracea'#2#5'un',
    'e feuille verte tendre, riche en vitamines et min'#130'raux, utilis'#130'e crue en salade ou cuite en accompagnement.'#2'A'#1'Esrom'#2'Esrom cheese'#2'Queso Esrom'#2'Lactis vacca'#2#5'un fromage danois '#133' p'#131'te semi-ferme et cro'#150'te lav'#130'e, au go'#150't doux et l'#130'g'#138'rement piquant.'#2'P'#1'Essence ',
    'd''amandes'#2'Almond essence'#2'Esencia de almendra'#2'-'#2#5'un ar'#147'me concentr'#130' extrait des amandes, utilis'#130' pour parfumer p'#131'tisseries, desserts et confiseries.'#2'H'#1'Essence d''orange'#2'Orange essence'#2'Esencia de naranja'#2'-'#2#5'un ar'#147'me concentr'#130' extrait de zestes d''orange, uti',
    'lis'#130' pour parfumer desserts, p'#131'tisseries et boissons.'#2'H'#1'Essence '#133' vanille'#2'Vanilla essence'#2'Esencia de vainilla'#2'-'#2#5'un ar'#147'me concentr'#130' de vanille, utilis'#130' pour parfumer desserts, p'#131'tisseries et cr'#138'mes.'#2'H'#1'Estima'#2'Estima potato'#2'Patata Estima'#2'Solanum tuberosum'#2,
    #5'une pomme de terre '#133' chair ferme, polyvalente pour la cuisson vapeur, r'#147'tie ou en pur'#130'e.'#2'A'#1'Estragon'#2'Tarragon'#2'Estrag'#162'n'#2'Artemisia dracunculus'#2#5'une herbe aromatique au go'#150't l'#130'g'#138'rement anis'#130' et poivr'#130', tr'#138's pris'#130'e dans la cuisine fran'#135'aise pour parfumer les',
    ' sauces, les vinaigres et les plats de volaille.'#2'B'#1'Extrait de levure concentr'#130#2'Yeast extract'#2'Extracto de levadura'#2'-'#2#5'un concentr'#130' aromatique obtenu '#133' partir de levure, utilis'#130' pour donner go'#150't umami aux sauces, soupes et bouillons.'#2'H'#1'Extrait de malt'#2'Malt',
    ' extract'#2'Extracto de malta'#2'-'#2#5'un sirop ou poudre sucr'#130'e '#133' base de grains malt'#130's, utilis'#130' pour aromatiser pains, bi'#138'res et desserts.'#2'H'#1'Farine '#133' pain et '#133' pizza'#2'Bread and pizza flour'#2'Harina para pan y pizza'#2'-'#2#5'une farine riche en gluten, utilis'#130'e pour la f',
    'abrication de pains, pizzas et autres p'#131'tes lev'#130'es.'#2'H'#1'Farmers Union Vintage'#2'Farmers Union Vintage cheese'#2'Queso Farmers Union Vintage'#2'Lactis vacca'#2#5'un fromage australien affin'#130', '#133' p'#131'te ferme et go'#150't prononc'#130', souvent utilis'#130' r'#131'p'#130' ou en tranches.'#2'P'#1'Fenouil',
    #2'Fennel'#2'Hinojo'#2'Foeniculum vulgare'#2#5'une plante aromatique au parfum anis'#130', utilis'#130'e aussi bien en l'#130'gume qu''en condiment pour les poissons, salades et plats m'#130'diterran'#130'ens.'#2'B'#1'Fenouil'#2'Fennel'#2'Hinojo'#2'Foeniculum vulgare'#2#5'un l'#130'gume aromatique '#133' bulbe croquant ',
    'et saveur anis'#130'e, consomm'#130' cru, r'#147'ti ou en soupe.'#2'A'#1'Fenugrec'#2'Fenugreek'#2'Fenogreco'#2'Trigonella foenum-graecum'#2#5'une plante dont les graines sont utilis'#130'es comme '#130'pice et condiment, apportant une saveur l'#130'g'#138'rement am'#138're et sucr'#130'e aux plats.'#2'B'#1'Feta'#2'Feta cheese',
    #2'Queso Feta'#2'Lactis caprinus / ovum'#2#5'un fromage grec '#133' p'#131'te friable, sal'#130' et l'#130'g'#138'rement acidul'#130', traditionnellement fabriqu'#130' au lait de brebis ou de ch'#138'vre.'#2'P'#1'Feuille de ch'#136'ne rouge'#2'Red oak leaf lettuce'#2'Lechuga hoja de roble roja'#2'Lactuca sativa'#2#5'une salad',
    'e '#133' feuilles rouges et tendres, l'#130'g'#138'rement am'#138'res, consomm'#130'e crue en salade ou garniture.'#2'A'#1'Feuille de ch'#136'ne verte'#2'Green oak leaf lettuce'#2'Lechuga hoja de roble verde'#2'Lactuca sativa'#2#5'une salade '#133' feuilles vertes et tendres, au go'#150't doux, id'#130'ale pour les s',
    'alades fra'#140'ches.'#2'A'#1'Feuille de curry'#2'Curry leaves'#2'Hojas de curry'#2'Murraya koenigii'#2#5'constitu'#130' de feuilles aromatiques utilis'#130'es principalement dans la cuisine indienne pour parfumer les currys et sauces.'#2'B'#1'Feuille de laurier'#2'Bay leaf'#2'Hoja de laurel'#2'Laurus ',
    'nobilis'#2#5'une feuille s'#130'ch'#130'e '#133' l''ar'#147'me bois'#130' et l'#130'g'#138'rement amer, servant '#133' parfumer les sauces, les soupes et les plats mijot'#130's.'#2'B'#1'Feuilles de vigne en conserve'#2'Canned vine leaves'#2'Hojas de parra en conserva'#2'Vitis vinifera'#2#5'constitu'#130' de feuilles de vigne c',
    'uites et conserv'#130'es, utilis'#130'es pour pr'#130'parer plats farcis et mezze.'#2'H'#1'Figue'#2'Fig'#2'Higo'#2'Ficus carica'#2#5'un fruit sucr'#130' et juteux, consomm'#130' frais ou s'#130'ch'#130', utilis'#130' dans les desserts et confitures.'#2'A'#1'Figue de barbarie'#2'Prickly pear'#2'Tuna / Higo chumbo'#2'Opuntia fic',
    'us-indica'#2#5'un fruit du cactus, juteux et sucr'#130', consomm'#130' frais ou en confiture.'#2'A'#1'Figues s'#130'ch'#130'es'#2'Dried figs'#2'Higos secos'#2'Ficus carica'#2#5'un fruit de figuier d'#130'shydrat'#130', concentrant douceur et texture moelleuse, utilis'#130' en p'#131'tisserie et collation.'#2'A'#1'Fines he',
    'rbes'#2'Herbs'#2'Hierbas finas'#2'Herbae'#2#5'un m'#130'lange de feuilles aromatiques utilis'#130'es pour parfumer d'#130'licatement les plats.'#2'B'#1'Fiore Sardo'#2'Fiore Sardo cheese'#2'Queso Fiore Sardo'#2'Lactis ovium'#2#5'un fromage sarde '#133' p'#131'te press'#130'e et affin'#130' au lait de brebis, '#133' go'#150't cors'#130,
    ' et texture ferme.'#2'P'#1'Firmgold'#2'Firmgold apple'#2'Manzana Firmgold'#2'Malus domestica var. Firmgold'#2#5'une pomme croquante et sucr'#130'e, adapt'#130'e '#133' la consommation crue ou '#133' la cuisson en dessert.'#2'A'#1'Flageolet'#2'Flageolet bean'#2'Jud'#161'a flageolet'#2'Phaseolus vulgaris'#2#5'un petit',
    ' haricot vert tendre, utilis'#130' dans les rago'#150'ts et accompagnements mijot'#130's.'#2'A'#1'Flame'#2'Flame seedless grape'#2'Uva Flame sin semillas'#2'Vitis vinifera'#2#5'un raisin rouge sucr'#130' et sans p'#130'pins, consomm'#130' frais ou utilis'#130' en jus et salades de fruits.'#2'A'#1'Flavour gold'#2'Fla',
    'vour gold apple'#2'Manzana Flavour gold'#2'Malus domestica var. Flavour Gold'#2#5'une pomme jaune '#133' chair croquante et douce, id'#130'ale pour croquer ou cuisiner.'#2'A'#1'Fleur du Maquis'#2'Fleur du Maquis cheese'#2'Queso Fleur du Maquis'#2'Lactis caprinus'#2#5'un fromage corse '#133' p'#131'te m',
    'olle et cro'#150'te fleurie, fabriqu'#130' au lait de ch'#138'vre, au go'#150't parfum'#130' aux herbes locales.'#2'P'#1'Fontina'#2'Fontina cheese'#2'Queso Fontina'#2'Lactis vacca'#2#5'un fromage italien '#133' p'#131'te semi-ferme, cr'#130'meux, au go'#150't doux et l'#130'g'#138'rement noisett'#130', parfait pour fondre.'#2'P'#1'Forell',
    'e'#2'Forelle pear'#2'Pera Forelle'#2'Pyrus communis var. Forelle'#2#5'une poire de petite taille, douce et juteuse, avec des taches rouges, consomm'#130'e crue ou en dessert.'#2'A'#1'Fourme d''Ambert'#2'Fourme d''Ambert cheese'#2'Queso Fourme d''Ambert'#2'Lactis vacca'#2#5'un fromage bleu fran',
    #135'ais '#133' p'#131'te persill'#130'e, '#133' la texture fondante et au go'#150't doux et fruit'#130'.'#2'P'#1'Fraise des bois'#2'Wild strawberry'#2'Fresa silvestre'#2'Fragaria vesca'#2#5'une petite fraise aromatique et sucr'#130'e, souvent utilis'#130'e dans les desserts ou consomm'#130'e fra'#140'che.'#2'A'#1'Fraise Elsanta'#2'El',
    'santa strawberry'#2'Fresa Elsanta'#2'Fragaria '#158' ananassa'#2#5'une fraise de culture, juteuse et sucr'#130'e, id'#130'ale pour les desserts, confitures et salades de fruits.'#2'A'#1'Framboise commune'#2'Common raspberry'#2'Frambuesa com'#163'n'#2'Rubus idaeus'#2#5'une framboise rouge, douce et parf',
    'um'#130'e, consomm'#130'e fra'#140'che, en confiture ou p'#131'tisserie.'#2'A'#1'Framboise jaune'#2'Yellow raspberry'#2'Frambuesa amarilla'#2'Rubus idaeus var. aurea'#2#5'une vari'#130't'#130' de framboise '#133' couleur jaune, douce et aromatique, id'#130'ale pour manger fra'#140'che ou cuisiner.'#2'A'#1'Francine'#2'Francine',
    ' apple'#2'Manzana Francine'#2'Malus domestica var. Francine'#2#5'une pomme sucr'#130'e et juteuse, parfaite pour la consommation crue ou la cuisson en dessert.'#2'A'#1'Fromage blanc aux fines herbes'#2'Herb-flavored fresh cheese'#2'Queso fresco con hierbas'#2'Caseus recens'#2#5'un fromag',
    'e frais cr'#130'meux assaisonn'#130' de fines herbes, id'#130'al pour tartines, dips et sauces.'#2'P'#1'Fromage de ch'#138'vre cendr'#130#2'Ash-coated goat cheese'#2'Queso de cabra ceniciento'#2'Lactis caprinus'#2#5'un fromage de ch'#138'vre recouvert de cendres alimentaires, '#133' p'#131'te molle et saveur d',
    #130'licatement acidul'#130'e.'#2'P'#1'Fructose'#2'Fructose'#2'Fructosa'#2'D-fructose'#2#5'un sucre simple naturel pr'#130'sent dans les fruits, utilis'#130' pour sucrer aliments et boissons.'#2'H'#1'Fruit de l''arbre '#133' pain'#2'Breadfruit'#2'Fruta del pan'#2'Artocarpus altilis'#2#5'un fruit tropical '#133' chair f'#130'c',
    'ulente, consomm'#130' cuit, r'#147'ti ou en pur'#130'e.'#2'A'#1'Fruit de la passion'#2'Passion fruit'#2'Maracuy'#160' / Fruta de la pasi'#162'n'#2'Passiflora edulis'#2#5'un petit fruit tropical '#133' pulpe acidul'#130'e et parfum'#130'e, utilis'#130' frais ou en jus et desserts.'#2'A'#1'Fruit de la passion de Panama'#2'Panam',
    'a passion fruit'#2'Maracuy'#160' de Panam'#160#2'Passiflora edulis f. flavicarpa'#2#5'une vari'#130't'#130' de fruit de la passion, '#133' pulpe sucr'#130'e et aromatique, id'#130'ale pour les jus et desserts tropicaux.'#2'A'#1'Fruits confits'#2'Candied fruits'#2'Frutas confitadas'#2'-'#2#5'constitu'#130' de fruits cons',
    'erv'#130's dans du sucre, utilis'#130' pour p'#131'tisseries, g'#131'teaux et d'#130'corations.'#2'H'#1'Fruits m'#130'lang'#130's s'#130'ch'#130's'#2'Mixed dried fruits'#2'Frutas secas mixtas'#2'-'#2#5'un m'#130'lange de fruits s'#130'ch'#130's vari'#130's, concentrant douceur et ar'#147'mes, utilis'#130' en collation ou p'#131'tisserie.'#2'A'#1'Fuji'#2'Fuji a',
    'pple'#2'Manzana Fuji'#2'Malus domestica var. Fuji'#2#5'une pomme sucr'#130'e et croquante, consomm'#130'e crue ou utilis'#130'e dans les desserts et compotes.'#2'A'#1'Ful medami'#2'Fava beans'#2'Habas'#2'Vicia faba'#2#5'une f'#138've s'#130'ch'#130'e, riche en prot'#130'ines, utilis'#130'e dans les rago'#150'ts, soupes et plat',
    's mijot'#130's.'#2'A'#1'F'#138've - Vicia faba'#2'Fava bean'#2'Haba'#2'Vicia faba'#2#5'une l'#130'gumineuse '#133' graines charnues, nutritive et polyvalente, consomm'#130'e cuite ou en pur'#130'e.'#2'A'#1'Gabriel'#2'Gabriel cheese'#2'Queso Gabriel'#2'Lactis vacca'#2#5'un fromage '#133' p'#131'te molle au lait de vache, au go'#150't do',
    'ux et cr'#130'meux, souvent appr'#130'ci'#130' sur plateau de fromages.'#2'P'#1'Galanga'#2'Galangal'#2'Galanga'#2'Languas galanga'#2#5'une racine '#130'pic'#130'e, proche du gingembre, utilis'#130'e pour son ar'#147'me piquant et citronn'#130'.'#2'B'#1'Galia'#2'Galia melon'#2'Mel'#162'n Galia'#2'Cucumis melo var. reticulatus'#2#5'un me',
    'lon sucr'#130' '#133' chair verte et parfum'#130'e, id'#130'al '#133' consommer frais ou en salade de fruits.'#2'A'#1'Galia d''Isra'#137'l'#2'Israeli Galia melon'#2'Mel'#162'n Galia de Israel'#2'Cucumis melo var. reticulatus'#2#5'une vari'#130't'#130' de melon Galia cultiv'#130'e en Isra'#137'l, sucr'#130'e et juteuse, parfaite pour',
    ' les desserts ou en frais.'#2'A'#1'Garam masala'#2'Garam masala'#2'Garam masala'#2'-'#2#5'un m'#130'lange d'''#130'pices indiennes chauffantes, ajoutant chaleur et complexit'#130' aux plats.'#2'B'#1'Garrotxa'#2'Garrotxa cheese'#2'Queso Garrotxa'#2'Lactis caprinus'#2#5'un fromage catalan de ch'#138'vre '#133' p'#131'te fer',
    'me et cro'#150'te naturelle, au go'#150't l'#130'g'#138'rement terreux et affin'#130'.'#2'P'#1'Gaucher'#2'Gaucher apple'#2'Manzana Gaucher'#2'Malus domestica var. Gaucher'#2#5'une pomme sucr'#130'e et croquante, consomm'#130'e crue ou utilis'#130'e pour la cuisson et les desserts.'#2'A'#1'Gaviota'#2'Gaviota apple'#2'Manzana',
    ' Gaviota'#2'Malus domestica var. Gaviota'#2#5'une pomme douce et aromatique, id'#130'ale pour manger fra'#140'che ou pr'#130'parer des compotes.'#2'A'#1'Gel'#130'e de fraise'#2'Strawberry jelly'#2'Gelatina de fresa'#2'-'#2#5'une pr'#130'paration sucr'#130'e '#133' base de pur'#130'e de fraises et g'#130'lifiant, utilis'#130'e po',
    'ur tartiner ou garnir desserts.'#2'H'#1'Gel'#130'es de groseilles'#2'Red currant jelly'#2'Gelatina de grosella roja'#2'-'#2#5'une gel'#130'e sucr'#130'e obtenue '#133' partir de groseilles rouges, utilis'#130'e pour tartiner, garnir ou accompagner plats et desserts.'#2'H'#1'Gentleman''s relish - Patum Pe',
    'perium'#2'Gentleman''s relish - Patum Peperium'#2'Relish de caballero - Patum Peperium'#2'-'#2#5'une p'#131'te sal'#130'e '#133' base de poisson et d'''#130'pices, utilis'#130'e comme condiment sur toasts et sandwiches.'#2'H'#1'Germes'#2'Sprouts'#2'Brotes'#2'-'#2#5'une jeune pousse de plante comestible, tendre e',
    't nutritive, souvent utilis'#130'e en salade ou sandwich.'#2'A'#1'Germes d''alfalfa'#2'Alfalfa sprouts'#2'Brotes de alfalfa'#2'Medicago sativa'#2#5'la pousse jeune de luzerne, croquante et douce, ajout'#130'e aux salades et sandwichs pour sa fra'#140'cheur.'#2'A'#1'Germes de Daikon'#2'Daikon sprou',
    'ts'#2'Brotes de daikon'#2'Raphanus sativus var. longipinnatus'#2#5'la pousse tendre du radis Daikon, l'#130'g'#138'rement piquante, utilis'#130'e crue en salade ou garniture.'#2'A'#1'Germes de graines de moutarde'#2'Mustard sprouts'#2'Brotes de semillas de mostaza'#2'Brassica spp.'#2#5'la jeune po',
    'usse de graines de moutarde, au go'#150't l'#130'g'#138'rement piquant, utilis'#130'e crue en salade ou sandwich.'#2'A'#1'Germes de soja'#2'Soybean sprouts'#2'Brotes de soja'#2'Glycine max'#2#5'la pousse tendre du soja, croquante et l'#130'g'#138'rement sucr'#130'e, souvent utilis'#130'e dans la cuisine asiatiqu',
    'e.'#2'A'#1'Ghee'#2'Ghee'#2'Ghee'#2'Butyrum clarificatum'#2#5'un beurre clarifi'#130' utilis'#130' dans la cuisine indienne, r'#130'sistant '#133' la chaleur et riche en ar'#147'mes.'#2'P'#1'Gingembre'#2'Ginger'#2'Jengibre'#2'Zingiber officinale'#2#5'une racine piquante et parfum'#130'e, utilis'#130'e fra'#140'che ou s'#130'ch'#130'e pour ar',
    'omatiser sucr'#130' et sal'#130'.'#2'B'#1'Gingembre au vinaigre'#2'Pickled ginger'#2'Jengibre en vinagre'#2'Zingiber officinale + Acetum'#2#5'du gingembre marin'#130' dans du vinaigre, utilis'#130' pour accompagner sushis, plats asiatiques et salades.'#2'H'#1'Gingembre confit'#2'Candied ginger'#2'Jengibr',
    'e confitado'#2'Zingiber officinale'#2#5'du gingembre cuit dans du sucre, utilis'#130' pour confiseries, p'#131'tisseries et desserts.'#2'H'#1'Gingembre s'#130'ch'#130#2'Dried ginger'#2'Jengibre seco'#2'Zingiber officinale'#2#5'le rhizome de gingembre d'#130'shydrat'#130', concentrant saveur piquante et ar'#147'm',
    'e, utilis'#130' en cuisine et p'#131'tisserie.'#2'A'#1'Gippsland Blue'#2'Gippsland Blue cheese'#2'Queso Gippsland Blue'#2'Lactis vacca'#2#5'un fromage bleu australien '#133' p'#131'te persill'#130'e, cr'#130'meux et cors'#130', id'#130'al pour les sauces ou plateaux.'#2'P'#1'Glen Moy'#2'Glen Moy apple'#2'Manzana Glen Moy'#2'Ma',
    'lus domestica var. Glen Moy'#2#5'une pomme sucr'#130'e et aromatique, adapt'#130'e '#133' la consommation fra'#140'che ou en pr'#130'paration culinaire.'#2'A'#1'Glen Prosen'#2'Glen Prosen apple'#2'Manzana Glen Prosen'#2'Malus domestica var. Glen Prosen'#2#5'une pomme '#133' chair ferme et sucr'#130'e, id'#130'ale po',
    'ur manger crue ou cuire en dessert.'#2'A'#1'Glutamate de sodium'#2'Monosodium glutamate (MSG)'#2'Glutamato monos'#162'dico'#2'-'#2#5'un sel de l''acide glutamique, utilis'#130' comme exhausteur de go'#150't pour rehausser la saveur des plats.'#2'H'#1'Golden Delicious'#2'Golden Delicious apple'#2'Manz',
    'ana Golden Delicious'#2'Malus domestica var. Golden Delicious'#2#5'une pomme jaune douce et juteuse, polyvalente pour manger crue, en compote ou en p'#131'tisserie.'#2'A'#1'Gombo'#2'Okra'#2'Quimbomb'#162' / Ocra'#2'Abelmoschus esculentus'#2#5'un l'#130'gume vert en gousse, mucilagineux, utilis'#130,
    ' dans les soupes, rago'#150'ts et plats mijot'#130's.'#2'A'#1'Gorgonzola'#2'Gorgonzola cheese'#2'Queso Gorgonzola'#2'Lactis vacca'#2#5'un fromage italien '#133' p'#131'te persill'#130'e, au go'#150't cr'#130'meux et piquant, souvent utilis'#130' dans les sauces et les salades.'#2'P'#1'Gouda'#2'Gouda cheese'#2'Queso Gouda'#2'La',
    'ctis vacca'#2#5'un fromage n'#130'erlandais '#133' p'#131'te semi-dure, doux et l'#130'g'#138'rement sucr'#130', parfait en tranches ou r'#131'p'#130'.'#2'P'#1'Goyave'#2'Guava'#2'Guayaba'#2'Psidium guajava'#2#5'un fruit tropical sucr'#130' et parfum'#130', consomm'#130' frais, en jus ou confiture.'#2'A'#1'Graine d''aneth'#2'Dill seed'#2'Semill',
    'a de eneldo'#2'Anethum graveolens'#2#5'une petite graine aromatique utilis'#130'e pour parfumer sauces, marinades et conserves.'#2'B'#1'Graine de c'#130'leri'#2'Celery seed'#2'Semilla de apio'#2'Apium graveolens'#2#5'une graine parfum'#130'e, utilis'#130'e pour relever les soupes, salades et pickles',
    '.'#2'B'#1'Graine de fenouil'#2'Fennel seed'#2'Semilla de hinojo'#2'Foeniculum vulgare'#2#5'une graine douce et anis'#130'e, utilis'#130'e pour parfumer pains, plats mijot'#130's et confiseries.'#2'B'#1'Graine de moutarde'#2'Mustard seed'#2'Semilla de mostaza'#2'Fam. Brassica'#2#5'une petite graine piquante',
    ', utilis'#130'e enti'#138're ou moulue pour relever sauces et plats cuisin'#130's.'#2'B'#1'Graine de pavot'#2'Poppy seed'#2'Semilla de amapola'#2'Papaver somniferum'#2#5'une graine fine et croquante, utilis'#130'e pour parfumer pains, p'#131'tisseries et plats sal'#130's.'#2'B'#1'Graine de soja'#2'Soybean'#2'Soya ',
    '/ Semilla de soja'#2'Glycine max'#2#5'une l'#130'gumineuse riche en prot'#130'ines, utilis'#130'e dans la cuisine, les sauces et les produits ferment'#130's.'#2'A'#1'Graine de s'#130'same'#2'Sesame seed'#2'Semilla de s'#130'samo'#2'Sesamum indicum'#2#5'une graine ol'#130'agineuse, riche en ar'#147'me, utilis'#130'e dans p'#131't',
    'isseries, pains et plats sal'#130's.'#2'B'#1'Graine de tournesol'#2'Sunflower seed'#2'Semilla de girasol'#2'Helianthus annuus'#2#5'une graine nutritive et croquante, utilis'#130'e dans salades, pains et collations.'#2'B'#1'Graisse de rognon de boeuf'#2'Beef kidney fat / Suet'#2'Grasa de ri'#164#162'n d',
    'e res'#2'Bos taurus'#2#5'une graisse animale solide utilis'#130'e pour p'#131'tisseries traditionnelles, fritures et plats rustiques.'#2'D'#1'Graisse de r'#147'ti'#2'Dripping / Roast fat'#2'Grasa de asado'#2'-'#2#5'une graisse r'#130'cup'#130'r'#130'e des viandes r'#147'ties, utilis'#130'e pour rehausser la saveur de s',
    'auces et plats chauds.'#2'D'#1'Grana Padano'#2'Grana Padano cheese'#2'Queso Grana Padano'#2'Lactis vacca'#2#5'un fromage italien '#133' p'#131'te dure, affin'#130', au go'#150't fruit'#130' et sal'#130', id'#130'al r'#131'p'#130' sur p'#131'tes et risottos.'#2'P'#1'Granny Smith'#2'Granny Smith apple'#2'Manzana Granny Smith'#2'Malus dome',
    'stica var. Granny Smith'#2#5'une pomme verte acidul'#130'e, croquante et juteuse, id'#130'ale pour manger crue ou cuisiner.'#2'A'#1'Greengage'#2'Greengage plum'#2'Ciruela greengage'#2'Prunus domestica var. italica'#2#5'une prune verte ou jaune, sucr'#130'e et parfum'#130'e, consomm'#130'e fra'#140'che ou e',
    'n confiture.'#2'A'#1'Grenade'#2'Pomegranate'#2'Granada'#2'Punica granatum'#2#5'un fruit '#133' nombreuses graines rouges juteuses, sucr'#130'es et acidul'#130'es, utilis'#130' en jus, salade ou dessert.'#2'A'#1'Grenadille'#2'Passion fruit'#2'Maracuy'#160' / Parcha'#2'Passiflora edulis'#2#5'un fruit tropical '#133' pulpe ',
    'parfum'#130'e et acidul'#130'e, souvent utilis'#130' pour les jus et desserts.'#2'A'#1'Grenadille violette'#2'Purple passion fruit'#2'Maracuy'#160' morado'#2'Passiflora edulis f. edulis'#2#5'une vari'#130't'#130' de fruit de la passion '#133' peau violette et pulpe sucr'#130'e-acidul'#130'e, consomm'#130' frais ou en jus.',
    #2'A'#1'Grenadine'#2'Grenadine syrup'#2'Jarabe de granadina'#2'-'#2#5'un sirop sucr'#130' et rouge, g'#130'n'#130'ralement '#133' base de grenades, utilis'#130' pour parfumer et colorer boissons et cocktails.'#2'H'#1'Gros champignon de Paris'#2'Large white mushroom'#2'Champi'#164#162'n de Par'#161's grande'#2'Agaricus bispo',
    'rus'#2#5'un champignon '#133' chapeau blanc, ferme et savoureux, utilis'#130' cru en salade ou cuit dans divers plats.'#2'A'#1'Gros sel'#2'Coarse salt'#2'Sal gruesa'#2'Chlorure de sodium'#2#5'un sel cristallin de grosse granulom'#130'trie, utilis'#130' pour assaisonner, conserver et cuire certain',
    's aliments.'#2'H'#1'Groseille blanche'#2'White currant'#2'Grosella blanca'#2'Ribes rubrum var. album'#2#5'une petite baie translucide et acidul'#130'e, consomm'#130'e fra'#140'che ou en confiture.'#2'A'#1'Groseille rouge'#2'Red currant'#2'Grosella roja'#2'Ribes rubrum'#2#5'une petite baie rouge, acidul'#130'e e',
    't parfum'#130'e, utilis'#130'e en confitures, sauces et desserts.'#2'A'#1'Groseille '#133' maquereau'#2'Gooseberry'#2'Grosella espinosa'#2'Ribes uva-crispa'#2#5'une baie ronde et acidul'#130'e, consomm'#130'e fra'#140'che ou cuite en dessert ou confiture.'#2'A'#1'Groseille '#133' maquereau jaune'#2'Yellow gooseberry',
    #2'Grosella espinosa amarilla'#2'Ribes uva-crispa var. aurea'#2#5'une baie jaune acidul'#130'e, utilis'#130'e pour confitures, desserts ou consommation fra'#140'che.'#2'A'#1'Groseille '#133' maquereau rouge'#2'Red gooseberry'#2'Grosella espinosa roja'#2'Ribes uva-crispa'#2#5'une baie rouge acidul'#130'e, i',
    'd'#130'ale pour tartes, confitures et plats sucr'#130's.'#2'A'#1'Groseilles s'#130'ch'#130'es'#2'Dried red currants'#2'Grosellas secas'#2'-'#2#5'constitu'#130' de groseilles d'#130'shydrat'#130'es, utilis'#130'es pour p'#131'tisseries, desserts et salades.'#2'H'#1'Gruy'#138're'#2'Gruy'#138're cheese'#2'Queso Gruy'#138're'#2'Lactis vacca'#2#5'un froma',
    'ge suisse '#133' p'#131'te dure, au go'#150't doux '#133' prononc'#130', souvent utilis'#130' dans les fondues et gratins.'#2'P'#1'G'#130'latine'#2'Gelatin'#2'Gelatina'#2'-'#2#5'une substance prot'#130'ique d''origine animale, utilis'#130'e comme agent g'#130'lifiant pour desserts, confiseries et mousses.'#2'H'#1'G'#130'lifiant en co',
    'mprim'#130#2'Gelatin tablets'#2'Comprimidos gelificantes'#2'-'#2#5'une g'#130'latine pr'#136'te '#133' l''emploi sous forme de comprim'#130's, utilis'#130'e pour pr'#130'parer rapidement gel'#130'es et desserts g'#130'lifi'#130's.'#2'H'#1'Haden'#2'Haden mango'#2'Mango Haden'#2'Mangifera indica'#2#5'une vari'#130't'#130' de mangue tropicale suc',
    'r'#130'e et juteuse, consomm'#130'e fra'#140'che ou en jus et desserts.'#2'A'#1'Haloumi'#2'Halloumi cheese'#2'Queso Halloumi'#2'Lactis ovium / vacca'#2#5'un fromage chypriote '#133' p'#131'te ferme, r'#130'sistant '#133' la cuisson, id'#130'al pour griller ou po'#136'ler.'#2'P'#1'Haricot adzuki (azuki)'#2'Adzuki bean'#2'Frijol a',
    'dzuki'#2'Vigna angularis'#2#5'une petite l'#130'gumineuse rouge, sucr'#130'e et nutritive, utilis'#130'e en p'#131'tisserie asiatique ou en soupe.'#2'A'#1'Haricot beurre'#2'Wax bean'#2'Jud'#161'a mantequilla'#2'Phaseolus vulgaris'#2#5'une vari'#130't'#130' de haricot jaune '#133' chair tendre, consomm'#130'e cuite en accomp',
    'agnement ou en salade.'#2'A'#1'Haricot blanc'#2'White bean'#2'Frijol blanco'#2'Phaseolus vulgaris'#2#5'une l'#130'gumineuse blanche riche en prot'#130'ines, utilis'#130'e dans les rago'#150'ts, soupes et plats mijot'#130's.'#2'A'#1'Haricot d''Espagne (Coco plat)'#2'Flat bean'#2'Jud'#161'a plana'#2'Phaseolus coccineus'#2,
    #5'un haricot large et plat, tendre apr'#138's cuisson, consomm'#130' en salade ou plats cuisin'#130's.'#2'A'#1'Haricot de Lima'#2'Lima bean'#2'Frijol de Lima'#2'Phaseolus lunatus'#2#5'une l'#130'gumineuse charnue, douce et nutritive, utilis'#130'e dans les rago'#150'ts et plats mijot'#130's.'#2'A'#1'Haricot filet'#2,
    'Green bean'#2'Jud'#161'a verde'#2'Phaseolus vulgaris'#2#5'un haricot fin et tendre, consomm'#130' frais ou cuit dans les salades et plats saut'#130's.'#2'A'#1'Haricot mange-tout'#2'Snap bean / Sugar snap'#2'Jud'#161'a comestible'#2'Phaseolus vulgaris'#2#5'un haricot dont la gousse et les graines sont c',
    'onsomm'#130'es, croquant et sucr'#130', id'#130'al saut'#130' ou cru en salade.'#2'A'#1'Haricot mange-tout'#2'Snow pea'#2'Guisante de vaina comestible'#2'Pisum sativum var. macrocarpon'#2#5'une gousse fine consomm'#130'e enti'#138're, tendre et l'#130'g'#138'rement sucr'#130'e, utilis'#130'e en saut'#130's ou salades.'#2'A'#1'Harico',
    't mungo (soja vert)'#2'Mung bean'#2'Frijol mungo'#2'Vigna radiata'#2#5'une petite l'#130'gumineuse verte, riche en prot'#130'ines, consomm'#130'e germ'#130'e ou cuite dans soupes et plats asiatiques.'#2'A'#1'Haricot mungo jaune'#2'Yellow mung bean'#2'Frijol mungo amarillo'#2'Vigna radiata var. aurea'#2#5,
    'une vari'#130't'#130' de haricot mungo '#133' graines jaunes, utilis'#130'e en soupe, pur'#130'e ou desserts.'#2'A'#1'Haricot noir'#2'Black bean'#2'Frijol negro'#2'Phaseolus vulgaris'#2#5'une l'#130'gumineuse noire, nutritive et riche en prot'#130'ines, utilis'#130'e dans la cuisine latino-am'#130'ricaine et les rago',
    #150'ts.'#2'A'#1'Haricot pinto'#2'Pinto bean'#2'Frijol pinto'#2'Phaseolus vulgaris'#2#5'un haricot beige tachet'#130' de brun, tendre et savoureux, utilis'#130' en chili, soupes et plats mijot'#130's.'#2'A'#1'Haricot rouge'#2'Red kidney bean'#2'Frijol rojo / Frijol ri'#164#162'n'#2'Phaseolus vulgaris'#2#5'une l'#130'gumine',
    'use rouge fonc'#130', ferme apr'#138's cuisson, id'#130'ale pour chili, salades et plats mijot'#130's.'#2'A'#1'Haricot vert'#2'Green bean'#2'Jud'#161'a verde'#2'Phaseolus vulgaris'#2#5'un haricot frais '#133' gousse tendre, consomm'#130' cuit, saut'#130' ou cru en salade.'#2'A'#1'Haricot-kilom'#138'tre'#2'Kilometer bean'#2'Jud'#161'a',
    ' kilom'#130'trica'#2'Phaseolus vulgaris'#2#5'un haricot tr'#138's long, tendre et savoureux, consomm'#130' cuit en rago'#150'ts ou '#133' la vapeur.'#2'A'#1'Harry Pring'#2'Harry Pring apple'#2'Manzana Harry Pring'#2'Malus domestica var. Harry Pring'#2#5'une pomme douce et juteuse, id'#130'ale pour manger fra'#140,
    'che ou pr'#130'parer des desserts.'#2'A'#1'Havarti'#2'Havarti cheese'#2'Queso Havarti'#2'Lactis vacca'#2#5'un fromage danois '#133' p'#131'te semi-ferme, cr'#130'meux et l'#130'g'#138'rement acidul'#130', parfait pour les sandwiches et plateaux.'#2'P'#1'Hay'#2'Hay'#2'Heno'#2'-'#2#5'du foin utilis'#130' parfois comme fourrage aroma',
    'tique dans la cuisson ou infusion pour donner un go'#150't herbac'#130'.'#2'A'#1'Herbes de Provence'#2'Herbes de Provence'#2'Hierbas de Provenza'#2'-'#2#5'un m'#130'lange d''herbes aromatiques typiques du sud de la France, utilis'#130' pour parfumer viandes, l'#130'gumes et sauces.'#2'B'#1'Herman'#2'Herman ',
    'apple'#2'Manzana Herman'#2'Malus domestica var. Herman'#2#5'une pomme sucr'#130'e et croquante, adapt'#130'e '#133' la consommation crue ou cuite en tartes et compotes.'#2'A'#1'Honeydew'#2'Honeydew melon'#2'Mel'#162'n honeydew'#2'Cucumis melo var. inodorus'#2#5'un melon '#133' chair verte douce et juteuse, ',
    'consomm'#130' frais ou en salade de fruits.'#2'A'#1'Huile aromatis'#130'e'#2'Flavored oil'#2'Aceite aromatizado'#2'-'#2#5'une huile de base '#133' laquelle sont ajout'#130's herbes, '#130'pices ou fruits, utilis'#130'e pour rehausser les saveurs des plats.'#2'D'#1'Huile au pamplemousse'#2'Grapefruit oil'#2'Aceite ',
    'de pomelo'#2'Citrus paradisi'#2#5'une huile aromatis'#130'e au pamplemousse, utilis'#130'e pour ajouter une touche fra'#140'che et fruit'#130'e '#133' des plats ou vinaigrettes.'#2'D'#1'Huile d''amande'#2'Almond oil'#2'Aceite de almendra'#2'Prunus amygdalus'#2#5'une huile douce extraite des amandes, utili',
    's'#130'e en p'#131'tisserie, pour les desserts et parfois en cosm'#130'tique.'#2'D'#1'Huile d''arachide'#2'Peanut oil'#2'Aceite de cacahuete / man'#161#2'Arachis hypogaea'#2#5'une huile r'#130'sistante '#133' la chaleur, obtenue '#133' partir d''arachides, utilis'#130'e pour les fritures et la cuisine asiatique.',
    #2'D'#1'Huile d''avocat'#2'Avocado oil'#2'Aceite de aguacate'#2'Persea americana'#2#5'une huile extraite de la pulpe d''avocat, riche en acides gras et utilis'#130'e pour les salades, cuissons douces et plats raffin'#130's.'#2'D'#1'Huile d''olive'#2'Olive oil'#2'Aceite de oliva'#2'Olea europaea'#2#5'une',
    ' huile issue des olives, utilis'#130'e aussi bien pour la cuisson que pour les assaisonnements et les sauces.'#2'D'#1'Huile d''olive l'#130'g'#138're'#2'Light olive oil'#2'Aceite de oliva ligero'#2'Olea europaea'#2#5'une huile d''olive raffin'#130'e au go'#150't plus doux, utilis'#130'e pour la cuisson o',
    'u les pr'#130'parations l'#130'g'#138'res.'#2'D'#1'Huile d''olive vierge extra'#2'Extra virgin olive oil'#2'Aceite de oliva virgen extra'#2'Olea europaea'#2#5'une huile d''olive de premi'#138're pression '#133' froid, reconnue pour sa richesse aromatique et son usage cru en assaisonnement.'#2'D'#1'Huile d',
    'e carthame'#2'Safflower oil'#2'Aceite de c'#160'rtamo'#2'Carthamus tinctorius'#2#5'une huile l'#130'g'#138're extraite des graines de carthame, utilis'#130'e pour la cuisson douce et les assaisonnements.'#2'D'#1'Huile de citron'#2'Lemon oil'#2'Aceite de lim'#162'n'#2'Citrus limon'#2#5'une huile parfum'#130'e au cit',
    'ron, utilis'#130'e pour aromatiser salades, poissons et desserts.'#2'D'#1'Huile de colza'#2'Rapeseed oil / Canola oil'#2'Aceite de colza'#2'Brassica napus'#2#5'une huile v'#130'g'#130'tale l'#130'g'#138're et stable, utilis'#130'e pour la cuisson, les sauces et les vinaigrettes.'#2'D'#1'Huile de coprah'#2'Cocon',
    'ut oil'#2'Aceite de coco'#2'Cocos nucifera'#2#5'une huile extraite de la chair s'#130'ch'#130'e de la noix de coco, utilis'#130'e pour la cuisson, la p'#131'tisserie et les fritures.'#2'D'#1'Huile de cuisson solidifi'#130'e'#2'Solidified cooking oil'#2'Aceite de cocina solidificado'#2'-'#2#5'une huile v'#130'g'#130't',
    'ale transform'#130'e en graisse solide, utilis'#130'e pour fritures et pr'#130'parations n'#130'cessitant de la tenue.'#2'D'#1'Huile de c'#138'pe'#2'Porcini mushroom oil'#2'Aceite de boletus'#2'Boletus edulis'#2#5'une huile parfum'#130'e aromatis'#130'e aux c'#138'pes, utilis'#130'e pour relever p'#131'tes, risottos et vi',
    'andes.'#2'D'#1'Huile de graines de courge'#2'Pumpkin seed oil'#2'Aceite de semilla de calabaza'#2'Cucurbita pepo'#2#5'une huile sombre et aromatique extraite des graines de courge, appr'#130'ci'#130'e pour sa saveur de noisette et ses usages en salades.'#2'D'#1'Huile de ma'#139's'#2'Corn oil'#2'Acei',
    'te de ma'#161'z'#2'Zea mays'#2#5'une huile v'#130'g'#130'tale douce et polyvalente, utilis'#130'e pour la friture, la p'#131'tisserie et la cuisine quotidienne.'#2'D'#1'Huile de moutarde'#2'Mustard oil'#2'Aceite de mostaza'#2'Brassica juncea'#2#5'une huile piquante et aromatique extraite des graines de m',
    'outarde, utilis'#130'e dans la cuisine indienne et asiatique.'#2'D'#1'Huile de noisette'#2'Hazelnut oil'#2'Aceite de avellana'#2'Corylus avellana'#2#5'une huile fine et douce au go'#150't de noisette, utilis'#130'e pour les desserts, vinaigrettes et plats d'#130'licats.'#2'D'#1'Huile de noix'#2'Walnut',
    ' oil'#2'Aceite de nuez'#2'Juglans regia'#2#5'une huile aromatique au go'#150't bois'#130', utilis'#130'e pour les vinaigrettes, sauces froides et plats raffin'#130's.'#2'D'#1'Huile de pistache'#2'Pistachio oil'#2'Aceite de pistacho'#2'Pistacia vera'#2#5'une huile fine et aromatique, utilis'#130'e pour parfu',
    'mer vinaigrettes, desserts et plats gastronomiques.'#2'D'#1'Huile de p'#130'pins de raisin'#2'Grape seed oil'#2'Aceite de semilla de uva'#2'Vitis vinifera'#2#5'une huile l'#130'g'#138're et neutre issue des p'#130'pins de raisin, souvent utilis'#130'e pour les marinades, fritures et assaisonnement',
    's.'#2'D'#1'Huile de soja'#2'Soybean oil'#2'Aceite de soja'#2'Glycine max'#2#5'une huile v'#130'g'#130'tale douce et neutre, utilis'#130'e pour la friture, les sauces et la cuisine asiatique.'#2'D'#1'Huile de s'#130'same'#2'Sesame oil'#2'Aceite de s'#130'samo'#2'Sesamum indicum'#2#5'une huile parfum'#130'e extraite des gr',
    'aines de s'#130'same, tr'#138's utilis'#130'e dans la cuisine asiatique pour son ar'#147'me grill'#130'.'#2'D'#1'Huile de tournesol'#2'Sunflower oil'#2'Aceite de girasol'#2'Helianthus annuus'#2#5'une huile v'#130'g'#130'tale l'#130'g'#138're extraite des graines de tournesol, utilis'#130'e pour la cuisson, les vinaigrette',
    's et les fritures.'#2'D'#1'Huile de truffe'#2'Truffle oil'#2'Aceite de trufa'#2'Tuber melanosporum / Tuber aestivum'#2#5'une huile aromatis'#130'e '#133' la truffe, utilis'#130'e en touche finale pour parfumer plats gastronomiques et sauces.'#2'D'#1'Huile v'#130'g'#130'tale'#2'Vegetable oil'#2'Aceite vegetal'#2,
    '-'#2#5'une huile extraite de diverses plantes, utilis'#130'e comme base polyvalente pour la cuisson, la friture et les assaisonnements.'#2'D'#1'Huile v'#130'g'#130'tale '#130'paisse'#2'Thick vegetable oil'#2'Aceite vegetal espeso'#2'-'#2#5'une huile v'#130'g'#130'tale '#133' texture dense, utilis'#130'e pour la frit',
    'ure, les marinades et certaines pr'#130'parations de p'#131'tisserie.'#2'D'#1'Huile '#133' l''orange'#2'Orange oil'#2'Aceite de naranja'#2'Citrus sinensis'#2#5'une huile aromatis'#130'e '#133' l''orange, utilis'#130'e pour parfumer p'#131'tisseries, sauces et plats sucr'#130's ou sal'#130's.'#2'D'#1'Hysope'#2'Hyssop'#2'Hisopo'#2'Hyss',
    'opus officinalis'#2#5'une plante aromatique aux feuilles et fleurs parfum'#130'es, utilis'#130'e pour relever plats et infusions.'#2'B'#1'H'#130'lichrysum'#2'Helichrysum / Immortelle'#2'Siempreviva'#2'Helichrysum angustifolium'#2#5'une plante aux fleurs dor'#130'es et s'#130'ch'#130'es, au parfum chaud et ',
    'l'#130'g'#138'rement r'#130'sineux, utilis'#130'e pour aromatiser certaines pr'#130'parations culinaires et infusions.'#2'B'#1'Iberico'#2'Iberico cheese'#2'Queso Ib'#130'rico'#2'Lactis vacca'#2#5'un fromage espagnol affin'#130', '#133' p'#131'te ferme et go'#150't prononc'#130', issu souvent de lait de vache ou m'#130'lang'#130' avec du',
    ' lait de brebis.'#2'P'#1'Idiazabal'#2'Idiazabal cheese'#2'Queso Idiazabal'#2'Lactis ovium'#2#5'un fromage espagnol de brebis fum'#130', '#133' p'#131'te ferme et saveur l'#130'g'#138'rement piquante.'#2'P'#1'Igname'#2'Yam'#2#165'ame'#2'Dioscorea spp.'#2#5'un tubercule f'#130'culent, nutritif et sucr'#130', utilis'#130' cuit, en pur'#130'e',
    ' ou frit.'#2'A'#1'Italian Snow Queen'#2'Italian Snow Queen pea'#2'Guisante italiano Snow Queen'#2'Pisum sativum var. macrocarpon'#2#5'un pois mange-tout italien '#133' gousses tendres, croquant et sucr'#130', id'#130'al en saut'#130' ou vapeur.'#2'A'#1'Jaboticaba'#2'Jaboticaba'#2'Jaboticaba'#2'Plinia caulif',
    'lora'#2#5'un fruit tropical violet fonc'#130', juteux et sucr'#130', consomm'#130' frais ou en confiture.'#2'A'#1'Jacquin'#2'Jacquin apple'#2'Manzana Jacquin'#2'Malus domestica var. Jacquin'#2#5'une pomme aromatique, sucr'#130'e et croquante, utilis'#130'e fra'#140'che ou cuite en dessert.'#2'A'#1'Jaque'#2'Jackfrui',
    't'#2'Yaca / Jaca'#2'Artocarpus heterophyllus'#2#5'un fruit tropical tr'#138's volumineux, sucr'#130' '#133' maturit'#130' et utilis'#130' en plat sal'#130' ou sucr'#130'.'#2'A'#1'Jarlsberg'#2'Jarlsberg cheese'#2'Queso Jarlsberg'#2'Lactis vacca'#2#5'un fromage norv'#130'gien '#133' p'#131'te semi-ferme, doux et noisett'#130', reconnaissa',
    'ble '#133' ses trous caract'#130'ristiques.'#2'P'#1'Jersey Royal'#2'Jersey Royal potato'#2'Patata Jersey Royal'#2'Solanum tuberosum var. Jersey Royal'#2#5'une pomme de terre petite et savoureuse, id'#130'ale bouillie ou r'#147'tie.'#2'A'#1'Jeune cho'#139'-sam'#2'Baby choy sum'#2'Cho'#139'-sam joven'#2'Brassica rapa v',
    'ar. parachinensis'#2#5'un jeune l'#130'gume vert tendre, consomm'#130' saut'#130', en soupe ou vapeur.'#2'A'#1'Jeune poireau'#2'Baby leek'#2'Puerro joven'#2'Allium ampeloprasum var. porrum'#2#5'un poireau tendre et fin, utilis'#130' dans les soupes, plats saut'#130's et quiches.'#2'A'#1'Jeune '#130'pi de ma'#139's'#2'Ba',
    'by corn'#2'Ma'#161'z tierno'#2'Zea mays'#2#5'un '#130'pi de ma'#139's immature, tendre et sucr'#130', consomm'#130' entier dans les saut'#130's et salades.'#2'A'#1'Jindi Triple Cream'#2'Jindi Triple Cream cheese'#2'Queso Jindi Triple Cream'#2'Lactis vacca'#2#5'un fromage cr'#130'meux australien '#133' triple cr'#138'me, riche ',
    'et onctueux, id'#130'al sur les plateaux ou tartines.'#2'P'#1'Jules Guyot'#2'Jules Guyot grape'#2'Uva Jules Guyot'#2'Vitis vinifera'#2#5'un raisin sucr'#130' et juteux, utilis'#130' pour la consommation fra'#140'che ou la vinification.'#2'A'#1'Julia'#2'Julia apple'#2'Manzana Julia'#2'Malus domestica var. Ju',
    'lia'#2#5'une pomme croquante et sucr'#130'e, id'#130'ale '#133' manger crue ou en p'#131'tisserie.'#2'A'#1'Jumbocot'#2'Jumbocot apricot'#2'Albaricoque Jumbocot'#2'Prunus armeniaca'#2#5'un abricot gros et parfum'#130', consomm'#130' frais ou en confiture.'#2'A'#1'Kaiser Wilhelm'#2'Kaiser Wilhelm grape'#2'Uva Kaiser Wil',
    'helm'#2'Vitis vinifera'#2#5'un raisin '#133' chair ferme et sucr'#130'e, id'#130'al pour manger frais ou pour la vinification.'#2'A'#1'Kaki'#2'Persimmon'#2'Caqui'#2'Diospyros kaki'#2#5'un fruit sucr'#130' '#133' la chair orang'#130'e, consomm'#130' frais ou en dessert.'#2'A'#1'Kashkaval'#2'Kashkaval cheese'#2'Queso Kashkaval'#2,
    'Lactis vacca / ovium'#2#5'un fromage des Balkans '#133' p'#131'te semi-ferme, au go'#150't prononc'#130', utilis'#130' r'#131'p'#130' ou fondu.'#2'P'#1'Kasseri'#2'Kasseri cheese'#2'Queso Kasseri'#2'Lactis ovium / vacca'#2#5'un fromage grec '#133' p'#131'te fil'#130'e, ferme et l'#130'g'#138'rement '#130'lastique, id'#130'al pour griller ou fondr',
    'e.'#2'P'#1'Ka'#139'lan'#2'Chinese kale'#2'Kai-lan / Col rizado chino'#2'Brassica oleracea var. alboglabra'#2#5'un l'#130'gume vert feuillu, tendre et l'#130'g'#138'rement amer, utilis'#130' saut'#130' ou vapeur.'#2'A'#1'Keen''s Cheddar'#2'Keen''s Cheddar cheese'#2'Queso Cheddar Keen''s'#2'Lactis vacca'#2#5'un cheddar anglai',
    's affin'#130', '#133' p'#131'te ferme et go'#150't intense, souvent utilis'#130' r'#131'p'#130' ou en tranches.'#2'P'#1'Kefalotyri'#2'Kefalotyri cheese'#2'Queso Kefalotyri'#2'Lactis vacca / capra'#2#5'un fromage grec '#133' p'#131'te dure ou semi-dure, au go'#150't sal'#130' et l'#130'g'#138'rement piquant, utilis'#130' r'#131'p'#130' ou grill'#130'.'#2'P'#1'Ker',
    'vella'#2'Kervella cheese'#2'Queso Kervella'#2'Lactis vacca'#2#5'un fromage '#133' p'#131'te molle '#133' cro'#150'te fleurie, au go'#150't doux et texture cr'#130'meuse, originaire de Bretagne.'#2'P'#1'King Edward'#2'King Edward potato'#2'Patata King Edward'#2'Solanum tuberosum'#2#5'une pomme de terre '#133' chair farin',
    'euse, id'#130'ale pour r'#147'tir, cuire ou faire de la pur'#130'e.'#2'A'#1'King Island Admiralty'#2'King Island Admiralty cheese'#2'Queso King Island Admiralty'#2'Lactis vacca'#2#5'un fromage australien '#133' p'#131'te ferme, affin'#130', au go'#150't riche et l'#130'g'#138'rement fruit'#130'.'#2'P'#1'King Island Bass Strait'#2,
    'King Island Bass Strait cheese'#2'Queso King Island Bass Strait'#2'Lactis vacca'#2#5'un fromage '#133' p'#131'te ferme d''Australie, aromatique et cr'#130'meux, parfait pour les plateaux.'#2'P'#1'King Island Black Wax Matured'#2'King Island Black Wax Matured'#2'Queso King Island Cera Negra'#2'L',
    'actis vacca'#2#5'un fromage '#133' p'#131'te ferme recouvert de cire noire, affin'#130' pour d'#130'velopper un go'#150't intense et beurr'#130'.'#2'P'#1'King Island Surprise Bay King'#2'Island Surprise Bay cheese'#2'Queso King Island Surprise Bay'#2'Lactis vacca'#2#5'un fromage '#133' p'#131'te semi-ferme australie',
    'n, cr'#130'meux et aromatique, utilis'#130' en tranches ou r'#131'p'#130'.'#2'P'#1'King''s Acre'#2'King''s Acre potato'#2'Patata King''s Acre'#2'Solanum tuberosum'#2#5'une vari'#130't'#130' de pomme de terre polyvalente, utilis'#130'e bouillie, r'#147'tie ou en pur'#130'e.'#2'A'#1'Kipfler'#2'Kipfler potato'#2'Patata Kipfler'#2'Solanum',
    ' tuberosum'#2#5'une petite pomme de terre allong'#130'e, ferme et savoureuse, parfaite r'#147'tie ou '#133' la vapeur.'#2'A'#1'Kirkham''s Lancashire'#2'Kirkham''s Lancashire cheese'#2'Queso Kirkham''s Lancashire'#2'Lactis vacca'#2#5'un fromage anglais '#133' p'#131'te ferme et friable, au go'#150't doux et l'#130,
    'g'#138'rement acidul'#130', parfait pour tartines et cuisine.'#2'P'#1'Kiwano'#2'Horned melon'#2'Mel'#162'n cornudo'#2'Cucumis metuliferus'#2#5'un fruit tropical '#133' peau '#130'pineuse et pulpe verte juteuse, consomm'#130' frais ou en salade.'#2'A'#1'Kiwi'#2'Kiwi'#2'Kiwi'#2'Actinidia deliciosa'#2#5'un fruit brun '#133' chai',
    'r verte sucr'#130'e et acidul'#130'e, consomm'#130' frais ou en jus.'#2'A'#1'Kiwi s'#130'ch'#130#2'Dried kiwi'#2'Kiwi deshidratado'#2'Actinidia deliciosa'#2#5'un kiwi d'#130'shydrat'#130', sucr'#130' et l'#130'g'#138'rement acidul'#130', utilis'#130' en collation ou p'#131'tisserie.'#2'A'#1'Kumquat'#2'Kumquat'#2'Kumquat'#2'Fortunella japonica'#2#5'un pe',
    'tit agrume comestible entier, sucr'#130' '#133' l''ext'#130'rieur et acidul'#130' '#133' l''int'#130'rieur, utilis'#130' frais ou confit.'#2'A'#1'Lait aromatis'#130#2'Flavored milk'#2'Leche aromatizada'#2'Lac aromatum'#2#5'un lait auquel on ajoute des ar'#147'mes naturels ou artificiels pour lui donner une saveur dou',
    'ce et agr'#130'able.'#2'P'#1'Lait concentr'#130#2'Condensed milk'#2'Leche condensada'#2'Lac concentratum'#2#5'un lait dont l''eau a '#130't'#130' partiellement retir'#130'e, donnant une consistance '#130'paisse et sucr'#130'e, utilis'#130' en p'#131'tisserie.'#2'P'#1'Lait condens'#130#2'Condensed milk'#2'Leche condensada'#2'Lac conde',
    'nsatum'#2#5'un lait '#130'paissi et sucr'#130', souvent utilis'#130' pour les desserts et confiseries.'#2'P'#1'Lait de ch'#138'vre'#2'Goat''s milk'#2'Leche de cabra'#2'Lac caprinum'#2#5'un lait produit par les ch'#138'vres, au go'#150't l'#130'g'#138'rement acidul'#130' et digeste, utilis'#130' pour boire ou fabriquer des from',
    'ages.'#2'P'#1'Lait de ch'#138'vre caill'#130#2'Curdled goat''s milk'#2'Leche de cabra cuajada'#2'Lac coagulatum caprinum'#2#5'un lait de ch'#138'vre transform'#130' en caill'#130', base pour les fromages frais et certains desserts.'#2'P'#1'Lait de vache'#2'Cow''s milk'#2'Leche de vaca'#2'Lac vaccinum'#2#5'un lait pr',
    'oduit par les vaches, riche en nutriments, consomm'#130' nature ou utilis'#130' pour fabriquer fromages, cr'#138'mes et yaourts.'#2'P'#1'Lait demi-'#130'cr'#130'm'#130#2'Semi-skimmed milk'#2'Leche semidesnatada'#2'Lac dimidiatum'#2#5'un lait dont une partie de la cr'#138'me a '#130't'#130' retir'#130'e, offrant un '#130'quil',
    'ibre entre go'#150't et faible teneur en mati'#138'res grasses.'#2'P'#1'Lait en poudre'#2'Powdered milk'#2'Leche en polvo'#2'Lac pulveratum'#2#5'un lait d'#130'shydrat'#130' sous forme de poudre, pratique pour conservation longue et utilisation en p'#131'tisserie.'#2'P'#1'Lait '#130'cr'#130'm'#130#2'Skimmed milk'#2'Leche ',
    'desnatada'#2'Lac excrematum'#2#5'un lait dont toute la cr'#138'me a '#130't'#130' retir'#130'e, tr'#138's faible en mati'#138'res grasses, utilis'#130' pour boire ou cuisiner l'#130'ger.'#2'P'#1'Laitue'#2'Lettuce'#2'Lechuga'#2'Lactuca sativa'#2#5'une salade verte '#133' feuilles tendres, consomm'#130'e crue en salade ou garnitur',
    'e.'#2'A'#1'Laitue chrysanth'#138'me'#2'Chrysanthemum lettuce'#2'Lechuga crisantemo'#2'Chrysanthemum coronarium var. spatiosum'#2#5'une laitue '#133' feuilles fris'#130'es et l'#130'g'#138'rement am'#138'res, id'#130'ale crue en salade ou cuite.'#2'A'#1'Laitue iceberg'#2'Iceberg lettuce'#2'Lechuga iceberg'#2'Lactuca sativa',
    #2#5'une laitue '#133' cour compact et feuilles croquantes, consomm'#130'e crue en salade ou garniture.'#2'A'#1'Langres'#2'Langres cheese'#2'Queso Langres'#2'Lactis vacca'#2#5'un fromage fran'#135'ais '#133' p'#131'te molle et cro'#150'te lav'#130'e, '#133' go'#150't doux et l'#130'g'#138'rement fruit'#130', fabriqu'#130' dans la r'#130'gion de',
    ' Champagne.'#2'P'#1'Lavande'#2'Lavender'#2'Lavanda'#2'Lavandula angustifolia'#2#5'une herbe aromatique aux fleurs violettes et au parfum floral intense, souvent utilis'#130'e pour parfumer desserts, infusions et plats m'#130'diterran'#130'ens.'#2'B'#1'Leicester rouge'#2'Red Leicester cheese'#2'Queso',
    ' Leicester rojo'#2'Lactis vacca'#2#5'un fromage anglais '#133' p'#131'te ferme et couleur orang'#130'e, au go'#150't doux et l'#130'g'#138'rement noisett'#130', id'#130'al r'#131'p'#130' ou en tranches.'#2'P'#1'Lemon curd'#2'Lemon curd'#2'Crema de lim'#162'n'#2'-'#2#5'une cr'#138'me sucr'#130'e et acidul'#130'e '#133' base de citron, oufs et beurre, uti',
    'lis'#130'e pour garnir tartes, p'#131'tisseries et desserts.'#2'H'#1'Lemon-grass'#2'Lemongrass / Citronella'#2'Hierba de lim'#162'n'#2'Cymbopogon citratus'#2#5'une tige parfum'#130'e originaire d''Asie, au go'#150't citronn'#130' et floral, tr'#138's pris'#130'e dans la cuisine tha'#139'landaise et les infusions.'#2'B'#1'Le',
    'ntille brune'#2'Brown lentil'#2'Lenteja marr'#162'n'#2'Lens culinaris'#2#5'une lentille brune ferme et nutritive, utilis'#130'e dans les soupes, rago'#150'ts et salades.'#2'A'#1'Lentille corail cass'#130'e'#2'Split red lentil'#2'Lenteja coral partida'#2'Lens culinaris'#2#5'une lentille rouge fendue, tendr',
    'e et rapide '#133' cuire, id'#130'ale pour les soupes et pur'#130'es.'#2'A'#1'Lentille corail enti'#138're'#2'Whole red lentil'#2'Lenteja coral entera'#2'Lens culinaris'#2#5'une lentille rouge enti'#138're, douce et nutritive, utilis'#130'e dans les soupes et plats mijot'#130's.'#2'A'#1'Lentille verte du Puy'#2'Puy ',
    'green lentil'#2'Lenteja verde de Puy'#2'Lens esculenta'#2#5'une lentille verte fran'#135'aise, ferme apr'#138's cuisson, parfum'#130'e et adapt'#130'e aux salades ou plats chauds.'#2'A'#1'Leo'#2'Leo apple'#2'Manzana Leo'#2'Malus domestica var. Leo'#2#5'une pomme sucr'#130'e et croquante, consomm'#130'e fra'#140'che o',
    'u utilis'#130'e en desserts et compotes.'#2'A'#1'Levure chimique'#2'Baking powder'#2'Levadura qu'#161'mica'#2'-'#2#5'un agent levant compos'#130' de bicarbonate et d''acides, utilis'#130' pour faire lever p'#131'tes et g'#131'teaux.'#2'H'#1'Levure de boulanger s'#138'che'#2'Dry yeast'#2'Levadura seca'#2'Saccharomyces cerev',
    'isiae'#2#5'une levure d'#130'shydrat'#130'e utilis'#130'e pour faire lever pains, brioches et autres p'#131'tes ferment'#130'es.'#2'H'#1'Leyden'#2'Leyden cheese'#2'Queso Leyden'#2'Lactis vacca'#2#5'un fromage hollandais '#133' p'#131'te ferme, assaisonn'#130' de cumin, au go'#150't l'#130'g'#138'rement '#130'pic'#130' et sal'#130'.'#2'P'#1'Limbourg'#2'Li',
    'mburger cheese'#2'Queso Limburger'#2'Lactis vacca'#2#5'un fromage belge '#133' p'#131'te molle et cro'#150'te lav'#130'e, c'#130'l'#138'bre pour son ar'#147'me puissant et go'#150't piquant.'#2'P'#1'Limonera'#2'Limonera orange'#2'Naranja Limonera'#2'Citrus '#158' sinensis'#2#5'une orange sucr'#130'e et juteuse, consomm'#130'e crue ou ut',
    'ilis'#130'e en jus et p'#131'tisserie.'#2'A'#1'Litch rouge d''Isra'#137'l'#2'Red lychee'#2'Lichi rojo de Israel'#2'Litchi chinensis'#2#5'un petit fruit tropical '#133' peau rouge et chair blanche sucr'#130'e, consomm'#130' frais ou en dessert.'#2'A'#1'Litch tha'#139#2'Thai lychee'#2'Lichi tailand'#130's'#2'Litchi chinensis'#2#5'u',
    'n fruit tropical sucr'#130' et juteux, utilis'#130' frais ou en conserve.'#2'A'#1'Livarot'#2'Livarot cheese'#2'Queso Livarot'#2'Lactis vacca'#2#5'un fromage normand '#133' p'#131'te molle et cro'#150'te lav'#130'e, au go'#150't prononc'#130' et texture fondante.'#2'P'#1'Liv'#138'che'#2'Lovage'#2'Lev'#161'stico'#2'Levisticum officinale'#2#5,
    'une plante aromatique dont les feuilles et tiges sont utilis'#130'es pour parfumer soupes, bouillons et plats mijot'#130's, avec une saveur rappelant le c'#130'leri.'#2'B'#1'Llanglofflan'#2'Llanglofflan cheese'#2'Queso Llanglofflan'#2'Lactis vacca'#2#5'un fromage gallois traditionnel, '#133' ',
    'p'#131'te semi-ferme et go'#150't doux, souvent utilis'#130' en tranches ou plateau.'#2'P'#1'Loch Ness'#2'Loch Ness apple'#2'Manzana Loch Ness'#2'Malus domestica var. Loch Ness'#2#5'une pomme juteuse et aromatique, id'#130'ale '#133' manger crue ou en p'#131'tisserie.'#2'A'#1'Loganberry'#2'Loganberry'#2'Mora Logan',
    #2'Rubus '#158' loganobaccus'#2#5'un fruit rouge fonc'#130', acidul'#130' et sucr'#130', utilis'#130' en confitures, desserts ou jus.'#2'A'#1'Loganberry rouge'#2'Red loganberry'#2'Mora Logan roja'#2'Rubus '#158' loganobaccus'#2#5'une vari'#130't'#130' de loganberry rouge, savoureuse et acidul'#130'e, utilis'#130'e en confitures',
    ' et p'#131'tisserie.'#2'A'#1'Lollo rossa'#2'Lollo rossa lettuce Lechuga'#2'Lollo rossa'#2'Lactuca sativa'#2#5'une laitue '#133' feuilles fris'#130'es rouges, croquantes et l'#130'g'#138'rement am'#138'res, id'#130'ale en salade.'#2'A'#1'Lollo verte'#2'Lollo verde lettuce'#2'Lechuga Lollo verde'#2'Lactuca sativa'#2#5'une laitu',
    'e '#133' feuilles fris'#130'es vertes, tendre et croquante, consomm'#130'e crue en salade.'#2'A'#1'Lupin'#2'Lupin'#2'Altramuz'#2'Lupinus luteus'#2#5'une l'#130'gumineuse riche en prot'#130'ines, souvent utilis'#130'e cuite ou en farine pour p'#131'tisserie.'#2'A'#1'Maasdam'#2'Maasdam cheese'#2'Queso Maasdam'#2'Lactis vacc',
    'a'#2#5'un fromage hollandais '#133' p'#131'te semi-ferme avec trous, au go'#150't doux et fruit'#130', id'#130'al pour fondre ou trancher.'#2'P'#1'Macis'#2'Mace'#2'Macis'#2'Myristica fragrans'#2#5'l''enveloppe aromatique s'#130'ch'#130'e de la noix de muscade, utilis'#130'e pour parfumer p'#131'tisseries, sauces et plats ',
    'sal'#130's avec une saveur chaude et l'#130'g'#138'rement piquante.'#2'B'#1'Majorero'#2'Majorero cheese'#2'Queso Majorero'#2'Lactis caprinum'#2#5'un fromage espagnol de ch'#138'vre des Canaries, '#133' p'#131'te ferme, go'#150't piquant et l'#130'g'#138'rement sal'#130'.'#2'P'#1'Manchego'#2'Manchego cheese'#2'Queso Manchego'#2'Lactis ov',
    'ium'#2#5'un fromage espagnol '#133' p'#131'te ferme, fabriqu'#130' au lait de brebis, au go'#150't cors'#130' et texture l'#130'g'#138'rement granuleuse.'#2'P'#1'Manchego (AOC)'#2'Manchego (PDO) cheese'#2'Queso Manchego (DOP)'#2'Lactis ovium'#2#5'un fromage espagnol prot'#130'g'#130' AOC, '#133' p'#131'te ferme et go'#150't prononc'#130', p',
    'roduit exclusivement dans la r'#130'gion de La Manche.'#2'P'#1'Mandarine'#2'Mandarin'#2'Mandarina'#2'Citrus reticulata'#2#5'un petit agrume sucr'#130' et juteux, consomm'#130' frais ou utilis'#130' en jus et desserts.'#2'A'#1'Mangoustan'#2'Mangosteen'#2'Mangost'#160'n'#2'Garcinia mangostana'#2#5'un fruit tropical ro',
    'nd '#133' chair blanche, juteuse et sucr'#130'e, consomm'#130' frais ou en dessert.'#2'A'#1'Mangue'#2'Mango'#2'Mango'#2'Mangifera indica'#2#5'un fruit tropical '#133' chair douce et juteuse, utilis'#130' frais, en jus, en salade ou en dessert.'#2'A'#1'Mangue s'#130'ch'#130#2'Dried mango'#2'Mango deshidratado'#2'Mangifer',
    'a indica'#2#5'une mangue d'#130'shydrat'#130'e, sucr'#130'e et l'#130'g'#138'rement acidul'#130'e, consomm'#130'e en collation ou p'#131'tisserie.'#2'A'#1'Mara des bois'#2'Mara des bois strawberry'#2'Fresa Mara des bois'#2'Fragaria '#158' ananassa'#2#5'une fraise parfum'#130'e, sucr'#130'e et juteuse, consomm'#130'e fra'#140'che ou en desse',
    'rt.'#2'A'#1'Marfona'#2'Marfona potato'#2'Patata Marfona'#2'Solanum tuberosum'#2#5'une pomme de terre '#133' chair ferme et savoureuse, adapt'#130'e '#133' la cuisson, pur'#130'e ou r'#147'tie.'#2'A'#1'Margarine au colza'#2'Rapeseed margarine / Canola margarine'#2'Margarina con aceite de colza'#2'Brassica napus'#2#5,
    'une margarine enrichie en huile de colza, utilis'#130'e pour la cuisson et les plats '#130'quilibr'#130's.'#2'D'#1'Margarine au soja'#2'Soy margarine'#2'Margarina con aceite de soja'#2'Glycine max'#2#5'une margarine contenant de l''huile de soja, utilis'#130'e pour la cuisson et la p'#131'tisserie ',
    'gr'#131'ce '#133' sa texture souple.'#2'D'#1'Margarine au tournesol'#2'Sunflower margarine'#2'Margarina con aceite de girasol'#2'Helianthus annuus'#2#5'une margarine enrichie en huile de tournesol, utilis'#130'e pour les pr'#130'parations l'#130'g'#138'res et les p'#131'tisseries.'#2'D'#1'Margarine de cuisson'#2'Coo',
    'king margarine'#2'Margarina para cocinar'#2'-'#2#5'une margarine formul'#130'e pour supporter la chaleur, utilis'#130'e pour la cuisson, les sauces et les p'#131'tes '#133' g'#131'teaux.'#2'D'#1'Margarine '#133' l''huile d''olive'#2'Olive oil margarine'#2'Margarina con aceite de oliva'#2'Olea europaea'#2#5'une mar',
    'garine enrichie en huile d''olive, utilis'#130'e comme substitut du beurre pour la cuisson ou la tartine.'#2'D'#1'Margose (poire de merveille)'#2'Bitter melon'#2'Mel'#162'n amargo'#2'Momordica charantia'#2#5'un l'#130'gume amer tropical, utilis'#130' cuit ou farci dans les plats asiatiques.'#2'A'#1,
    'Maris Bard'#2'Maris Bard potato'#2'Patata Maris Bard'#2'Solanum tuberosum'#2#5'une vari'#130't'#130' de pomme de terre polyvalente, adapt'#130'e '#133' la cuisson au four, bouillie ou r'#147'tie.'#2'A'#1'Marjolaine'#2'Marjoram'#2'Mejorana'#2'Origanum majorana'#2#5'une herbe aromatique douce et l'#130'g'#138'rement sucr'#130,
    'e, utilis'#130'e pour parfumer les sauces, viandes, soupes et plats m'#130'diterran'#130'ens.'#2'B'#1'Marmelade au sucre roux'#2'Brown sugar marmalade'#2'Mermelada con az'#163'car moreno'#2'-'#2#5'une confiture pr'#130'par'#130'e avec fruits et sucre roux, utilis'#130'e pour tartiner pains et p'#131'tisseries.'#2'H',
    #1'Marmelade d''orange '#130'paisse'#2'Thick orange marmalade'#2'Mermelada de naranja espesa'#2'-'#2#5'une confiture '#130'paisse '#133' base d''oranges et sucre, utilis'#130'e pour tartiner, garnir et parfumer desserts et p'#131'tisseries.'#2'H'#1'Marmelade d''oranges'#2'Orange marmalade'#2'Mermelada de nar',
    'anja'#2'-'#2#5'une confiture d''oranges '#133' la texture souple, utilis'#130'e pour tartiner ou aromatiser desserts et p'#131'tisseries.'#2'H'#1'Marmelade de citrons verts'#2'Lime marmalade'#2'Mermelada de lim'#162'n verd'#2'-'#2#5'une confiture pr'#130'par'#130'e avec citrons verts et sucre, utilis'#130'e pour ta',
    'rtiner, parfumer desserts et p'#131'tisseries.'#2'H'#1'Maroilles'#2'Maroilles cheese'#2'Queso Maroilles'#2'Lactis vacca'#2#5'un fromage fran'#135'ais '#133' p'#131'te molle et cro'#150'te lav'#130'e, au go'#150't fort et cr'#130'meux, typique du Nord de la France.'#2'P'#1'Marrons'#2'Chestnuts'#2'Casta'#164'as'#2'Castanea sativa'#2#5'un',
    ' fruit '#133' coque dur, sucr'#130' et farineux, consomm'#130' cuit, grill'#130' ou en pur'#130'e.'#2'A'#1'Marrons glac'#130's'#2'Candied chestnuts'#2'Casta'#164'as confitadas'#2'Castanea sativa'#2#5'une ch'#131'taigne confite dans du sucre, utilis'#130'e pour desserts, p'#131'tisseries et d'#130'corations.'#2'H'#1'Marshmallow'#2'Marsh',
    'mallow'#2'Malvavisco'#2'-'#2#5'une confiserie moelleuse '#133' base de sucre, sirop et g'#130'lifiant, utilis'#130'e pour desserts, p'#131'tisseries et en d'#130'coration.'#2'H'#1'Mascarpone'#2'Mascarpone cheese'#2'Queso Mascarpone'#2'Lactis vacca'#2#5'un fromage italien frais et tr'#138's cr'#130'meux, utilis'#130' princ',
    'ipalement pour les desserts comme le tiramisu.'#2'P'#1'Mayonnaise'#2'Mayonnaise'#2'Mayonesa'#2'-'#2#5'une sauce '#130'mulsionn'#130'e '#133' base d''huile, oufs et vinaigre ou citron, utilis'#130'e pour assaisonner sandwiches, salades et plats froids.'#2'H'#1'Ma'#139's doux'#2'Sweet corn'#2'Ma'#161'z dulce'#2'Zea mays',
    #2#5'un '#130'pi de ma'#139's tendre et sucr'#130', consomm'#130' cuit, grill'#130' ou en salade.'#2'A'#1'McIntosh'#2'McIntosh apple'#2'Manzana McIntosh'#2'Malus domestica'#2#5'une pomme juteuse et acidul'#130'e, id'#130'ale '#133' manger fra'#140'che ou en compote.'#2'A'#1'Medjool de Californie'#2'Medjool date'#2'D'#160'til Medjool de ',
    'California'#2'Phoenix dactylifera'#2#5'une datte charnue et sucr'#130'e, consomm'#130'e fra'#140'che ou s'#130'ch'#130'e en collation.'#2'A'#1'Melon'#2'Melon'#2'Mel'#162'n'#2'Cucumis melo'#2#5'un fruit sucr'#130' et juteux, souvent consomm'#130' frais en dessert ou salade de fruits.'#2'A'#1'Melon d''Espagne jaune Canari'#2'Canar',
    'y melon'#2'Mel'#162'n canario'#2'Cucumis melo var. inodorus'#2#5'un melon jaune sucr'#130' '#133' chair ferme, consomm'#130' frais ou en salade de fruits.'#2'A'#1'Melon s'#130'ch'#130#2'Dried melon'#2'Mel'#162'n deshidratado'#2'Cucumis melo'#2#5'un melon d'#130'shydrat'#130', sucr'#130' et l'#130'g'#138'rement acidul'#130', utilis'#130' en collation',
    ' ou p'#131'tisserie.'#2'A'#1'Menthe'#2'Mint'#2'Menta'#2'Mentha'#2#5'une plante aromatique aux feuilles fra'#140'ches et au go'#150't rafra'#140'chissant, id'#130'ale pour les boissons, desserts, sauces et certaines pr'#130'parations sal'#130'es.'#2'B'#1'Mesclun'#2'Mesclun'#2'Mezcla de hojas'#2'Lactuca sativa et autres'#2#5'un',
    ' m'#130'lange de jeunes pousses de salade, croquant et parfum'#130', consomm'#130' cru en salade.'#2'A'#1'Messina black seedless'#2'Messina black seedless grape'#2'Uva negra sin semillas Messina'#2'Vitis vinifera'#2#5'un raisin noir sucr'#130' et sans p'#130'pins, consomm'#130' frais ou utilis'#130' en jus.',
    #2'A'#1'Messina green seedless'#2'Messina green seedless grape'#2'Uva verde sin semillas Messina'#2'Vitis vinifera'#2#5'un raisin vert sucr'#130' et sans p'#130'pins, consomm'#130' frais ou en dessert.'#2'A'#1'Miel d''oranger'#2'Orange blossom honey'#2'Miel de flor de azahar'#2'-'#2#5'un miel floral produi',
    't par les abeilles '#133' partir de fleurs d''oranger, utilis'#130' pour sucrer et parfumer desserts, boissons et p'#131'tisseries.'#2'H'#1'Miel de bruy'#138're'#2'Heather honey'#2'Miel de brezo'#2'-'#2#5'un miel fonc'#130' et aromatique issu de la bruy'#138're, utilis'#130' pour sucrer et parfumer desserts,',
    ' boissons et pr'#130'parations culinaires.'#2'H'#1'Miel de pin'#2'Pine honey'#2'Miel de pino'#2'-'#2#5'un miel produit '#133' partir de miellat de pin, au go'#150't r'#130'sineux et sucr'#130', utilis'#130' pour desserts et pr'#130'parations culinaires.'#2'H'#1'Miel de tournesol'#2'Sunflower honey'#2'Miel de girasol'#2'-'#2,
    #5'un miel clair et doux produit par les abeilles sur fleurs de tournesol, utilis'#130' pour sucrer et aromatiser desserts et boissons.'#2'H'#1'Miel de tr'#138'fle'#2'Clover honey'#2'Miel de tr'#130'bol'#2'-'#2#5'un miel clair et doux produit par les abeilles sur fleurs de tr'#138'fle, utilis'#130' ',
    'pour sucrer et aromatiser desserts, boissons et p'#131'tisseries.'#2'H'#1'Miel de tr'#138'fle cr'#130'meux'#2'Creamed clover honey'#2'Miel cremoso de tr'#130'bol'#2'-'#2#5'un miel de tr'#138'fle travaill'#130' pour obtenir une texture onctueuse, utilis'#130' pour tartiner ou sucrer desserts et boissons.'#2'H'#1'M',
    'illeens'#2'Milleens cheese'#2'Queso Milleens'#2'Lactis vacca'#2#5'un fromage irlandais '#133' p'#131'te molle, au go'#150't doux et l'#130'g'#138'rement acidul'#130', id'#130'al pour plateaux ou cuisine.'#2'P'#1'Mimolette vieille'#2'Aged Mimolette'#2'Queso Mimolette viejo'#2'Lactis vacca'#2#5'un fromage fran'#135'ais '#133' p'#131'te ',
    'dure et couleur orange, affin'#130' longtemps pour d'#130'velopper go'#150't intense et texture friable.'#2'P'#1'Mincemeat'#2'Mincemeat'#2'Picadillo dulce'#2'-'#2#5'une pr'#130'paration sucr'#130'e '#133' base de fruits secs, '#130'pices et parfois alcool, utilis'#130'e pour garnir tartes et p'#131'tisseries.'#2'H'#1'Mizun',
    'a'#2'Mizuna'#2'Mizuna'#2'Brassica rapa var. japonica'#2#5'une verdure japonaise '#133' feuilles fines et poivr'#130'es, utilis'#130'e crue ou cuite.'#2'A'#1'Mohon (AOC)'#2'Mohon (PDO) cheese'#2'Queso Mohon (DOP)'#2'Lactis vacca'#2#5'un fromage fran'#135'ais '#133' p'#131'te semi-ferme prot'#130'g'#130' par une AOC, au go'#150't d',
    'oux et aromatique.'#2'P'#1'Monarde'#2'Bee balm'#2'Monarda'#2'Monarda didyma'#2#5'une plante aromatique aux feuilles et fleurs parfum'#130'es, utilis'#130'e pour infusions, salades et plats pour son go'#150't citronn'#130' et l'#130'g'#138'rement '#130'pic'#130'.'#2'B'#1'Monique'#2'Monique apple'#2'Manzana Monique'#2'Malus dome',
    'stica'#2#5'une pomme sucr'#130'e et juteuse, id'#130'ale pour la consommation crue ou en p'#131'tisserie.'#2'A'#1'Montgomery''s Cheddar'#2'Montgomery''s Cheddar cheese'#2'Queso Cheddar Montgomery''s'#2'Lactis vacca'#2#5'un cheddar anglais artisanal '#133' p'#131'te ferme, affin'#130' pour un go'#150't riche, l'#130'g'#138'r',
    'ement piquant et texture dense.'#2'P'#1'Morille s'#130'ch'#130'e'#2'Dried morel'#2'Morilla seca'#2'Morchella conica'#2#5'un champignon s'#130'ch'#130' au parfum intense, utilis'#130' pour parfumer sauces et plats mijot'#130's.'#2'A'#1'Moutarde allemande'#2'German mustard'#2'Mostaza alemana'#2'-'#2#5'une moutarde aromatiq',
    'ue et l'#130'g'#138'rement piquante, utilis'#130'e pour assaisonner viandes, sandwiches et sauces.'#2'H'#1'Moutarde am'#130'ricaine'#2'American mustard'#2'Mostaza americana'#2'-'#2#5'une moutarde douce et jaune, utilis'#130'e pour sandwiches, hot-dogs et plats froids.'#2'H'#1'Moutarde aux fines herbes'#2'H',
    'erb mustard'#2'Mostaza con hierbas'#2'-'#2#5'une moutarde aromatis'#130'e aux herbes, utilis'#130'e pour assaisonner viandes, sauces et salades.'#2'H'#1'Moutarde chinoise'#2'Chinese mustard greens'#2'Mostaza china'#2'Brassica juncea'#2#5'une plante '#133' feuilles piquantes et croquantes, utilis'#130'e',
    ' crue en salade ou cuite.'#2'A'#1'Moutarde de Dijon'#2'Dijon mustard'#2'Mostaza de Dijon'#2'-'#2#5'une moutarde piquante et fine, originaire de Dijon, utilis'#130'e pour assaisonner sauces, viandes et sandwiches.'#2'H'#1'Moutarde de Dijon aux cassis'#2'Dijon mustard with blackcurrant'#2'Mo',
    'staza de Dijon con grosella negra'#2'-'#2#5'une moutarde de Dijon l'#130'g'#138'rement sucr'#130'e aux cassis, utilis'#130'e pour accompagner viandes et fromages.'#2'H'#1'Moutarde de grains piment'#130'e'#2'Spicy grain mustard'#2'Mostaza de granos picante'#2'-'#2#5'une moutarde '#133' base de grains entiers e',
    't '#130'pices, utilis'#130'e pour relever plats, sandwiches et charcuteries.'#2'H'#1'Moutarde douce'#2'Mild mustard'#2'Mostaza dulce'#2'-'#2#5'une moutarde peu piquante, utilis'#130'e pour assaisonner sandwiches, sauces et plats froids.'#2'H'#1'Moutarde forte anglaise'#2'English hot mustard'#2'Mosta',
    'za fuerte inglesa'#2'-'#2#5'une moutarde tr'#138's piquante, utilis'#130'e pour relever viandes, charcuteries et sauces.'#2'H'#1'Moutarde proven'#135'ale'#2'Proven'#135'al mustard'#2'Mostaza provenzal'#2'-'#2#5'une moutarde aromatis'#130'e aux herbes de Provence, utilis'#130'e pour viandes, sauces et salades.',
    #2'H'#1'Moutarde '#133' l''ancienne'#2'Whole grain mustard'#2'Mostaza a la antigua'#2'-'#2#5'une moutarde pr'#130'par'#130'e avec graines enti'#138'res, offrant texture et saveur prononc'#130'e pour viandes et sauces.'#2'H'#1'Moutarde '#133' l''estragon'#2'Tarragon mustard'#2'Mostaza con estrag'#162'n'#2'-'#2#5'une moutarde ar',
    'omatis'#130'e '#133' l''estragon, utilis'#130'e pour parfumer sauces, viandes et salades.'#2'H'#1'Moutarde '#133' la tomate'#2'Tomato mustard'#2'Mostaza con tomate'#2'-'#2#5'une moutarde aromatis'#130'e '#133' la tomate, utilis'#130'e pour assaisonner sandwiches, viandes et plats cuisin'#130's.'#2'H'#1'Mozzarella'#2'Mozza',
    'rella cheese'#2'Queso Mozzarella'#2'Lactis vacca'#2#5'un fromage italien '#133' p'#131'te fil'#130'e, frais et cr'#130'meux, utilis'#130' surtout pour les pizzas et salades.'#2'P'#1'Mozzarella fum'#130'e'#2'Smoked Mozzarella'#2'Queso Mozzarella ahumado'#2'Lactis vacca'#2#5'une mozzarella '#133' p'#131'te fil'#130'e ayant subi ',
    'un l'#130'ger fumage, apportant un go'#150't aromatique et l'#130'g'#138'rement bois'#130'e.'#2'P'#1'Mrs Seater''s Orkney'#2'Mrs Seater''s Orkney cheese'#2'Queso Mrs Seater''s Orkney'#2'Lactis vacca'#2#5'un fromage '#130'cossais '#133' p'#131'te ferme, au go'#150't doux et cr'#130'meux, typique des '#140'les Orcades.'#2'P'#1'Mungabaree',
    'na '#133' cro'#150'te lav'#130'e'#2'Mungabareena washed-rind cheese'#2'Queso Mungabareena de corteza lavada'#2'Lactis vacca'#2#5'un fromage australien '#133' p'#131'te molle avec cro'#150'te lav'#130'e, au go'#150't aromatique et l'#130'g'#138'rement piquant.'#2'P'#1'Munster'#2'Munster cheese'#2'Queso Munster'#2'Lactis vacca'#2#5'un f',
    'romage fran'#135'ais '#133' p'#131'te molle et cro'#150'te lav'#130'e, au go'#150't puissant et cr'#130'meux, originaire d''Alsace.'#2'P'#1'Muscade'#2'Nutmeg'#2'Nuez moscada'#2'Myristica fragrans'#2#5'une graine aromatique utilis'#130'e r'#131'p'#130'e ou moulue pour parfumer desserts, sauces et plats sal'#130's avec une saveur',
    ' chaude et l'#130'g'#138'rement piquante.'#2'B'#1'Muscat noir'#2'Black muscat grape'#2'Uva moscatel negra'#2'Vitis vinifera'#2#5'un raisin noir sucr'#130' et parfum'#130', consomm'#130' frais ou utilis'#130' en vin et desserts.'#2'A'#1'Muscat s'#130'ch'#130#2'Dried muscat grape'#2'Uva moscatel seca'#2'Vitis vinifera'#2#5'un rais',
    'in muscat s'#130'ch'#130', sucr'#130' et aromatique, utilis'#130' en p'#131'tisserie ou en collation.'#2'A'#1'Myrtilles s'#130'ch'#130'es'#2'Dried blueberries'#2'Ar'#160'ndanos secos'#2'Vaccinium corymbosum'#2#5'une baie s'#130'ch'#130'e, sucr'#130'e et acidul'#130'e, utilis'#130'e en p'#131'tisserie, c'#130'r'#130'ales ou collation.'#2'A'#1'M'#131'che'#2'Lamb''s le',
    'ttuce'#2'Can'#162'nigos'#2'Valerianella locusta'#2#5'une salade '#133' petites feuilles tendres et l'#130'g'#138'rement sucr'#130'es, consomm'#130'e crue en salade.'#2'A'#1'M'#130'lange pour soupe aux haricots'#2'Bean soup mix'#2'Mezcla para sopa de frijoles'#2'm'#130'lange de l'#130'gumineuses'#2#5'un m'#130'lange de haricots et l',
    #130'gumes secs pr'#136't '#133' cuire pour pr'#130'parer des soupes nutritives.'#2'A'#1'M'#130'lange pour soupe aux lentilles'#2'Lentil soup mix'#2'Mezcla para sopa de lentejas'#2'm'#130'lange de l'#130'gumineuses'#2#5'un m'#130'lange de lentilles et l'#130'gumes secs, con'#135'u pour r'#130'aliser rapidement des soupes rich',
    'es en prot'#130'ines.'#2'A'#1'M'#130'lange '#133' farce tout pr'#136't'#2'Ready-made stuffing mix'#2'Mezcla para relleno lista'#2'-'#2#5'un m'#130'lange assaisonn'#130' pr'#136't '#133' l''emploi, utilis'#130' pour farcir volailles, l'#130'gumes et pr'#130'parations sal'#130'es.'#2'H'#1'M'#130'lasse'#2'Molasses'#2'Melaza'#2'-'#2#5'un sirop '#130'pais obtenu lor',
    's du raffinage du sucre, utilis'#130' pour sucrer et aromatiser p'#131'tisseries et desserts.'#2'H'#1'M'#130'lasse de grenade'#2'Pomegranate molasses'#2'Melaza de granada'#2'-'#2#5'un sirop concentr'#130' de grenade, utilis'#130' pour aciduler et parfumer sauces, marinades et plats m'#130'diterran'#130'ens.',
    #2'H'#1'M'#130'lasse noire'#2'Blackstrap molasses'#2'Melaza negra'#2'-'#2#5'un sirop fonc'#130' et amer issu du raffinage du sucre, utilis'#130' pour sucrer, parfumer et enrichir desserts et plats cuisin'#130's.'#2'H'#1'M'#130'lasse raffin'#130'e'#2'Refined molasses'#2'Melaza refinada'#2'-'#2#5'un sirop de sucre purifi'#130,
    ', utilis'#130' pour sucrer et parfumer p'#131'tisseries, confiseries et boissons.'#2'H'#1'M'#130'lisse'#2'Lemon balm'#2'Melisa'#2'Melissa officinalis'#2#5'une herbe aromatique aux feuilles vertes et parfum citronn'#130', utilis'#130'e pour parfumer infusions, desserts, sauces et certains plats m'#130'd',
    'iterran'#130'ens.'#2'B'#1'Nadine'#2'Nadine apple'#2'Manzana Nadine'#2'Malus domestica'#2#5'une pomme sucr'#130'e et croquante, consomm'#130'e fra'#140'che ou utilis'#130'e en dessert.'#2'A'#1'Nameko'#2'Nameko mushroom'#2'Setas Nameko'#2'Pholiota nameko'#2#5'un champignon japonais '#133' chapeau lisse et l'#130'g'#138'rement visque',
    'ux, utilis'#130' en soupe ou saut'#130's.'#2'A'#1'Napol'#130'on'#2'Napoleon apple'#2'Manzana Napol'#130'on'#2'Malus domestica'#2#5'une pomme juteuse et aromatique, id'#130'ale '#133' consommer crue ou en p'#131'tisserie.'#2'A'#1'Nashi'#2'Asian pear'#2'Pera asi'#160'tica'#2'Pyrus pyrifolia'#2#5'une poire asiatique croquante et jute',
    'use, consomm'#130'e fra'#140'che ou en salade.'#2'A'#1'Navet'#2'Turnip'#2'Nabo'#2'Brassica rapa subsp. rapa'#2#5'un l'#130'gume racine blanc et l'#130'g'#138'rement sucr'#130', consomm'#130' cru ou cuit.'#2'A'#1'Navet blanc'#2'White turnip'#2'Nabo blanco'#2'Brassica rapa subsp. rapa'#2#5'une vari'#130't'#130' de navet '#133' chair blanche, ',
    'tendre et douce, utilis'#130'e en soupe, pur'#130'e ou rago'#150't.'#2'A'#1'Navet '#133' collet violet'#2'Purple-top turnip'#2'Nabo violeta'#2'Brassica rapa subsp. rapa'#2#5'un navet '#133' collet violet et chair blanche, sucr'#130' et croquant, utilis'#130' cuit ou en salade.'#2'A'#1'Nectarine'#2'Nectarine'#2'Nectarin',
    'a'#2'Prunus persica var. nucipersica'#2#5'un fruit '#133' peau lisse et chair juteuse, sucr'#130' et l'#130'g'#138'rement acidul'#130', consomm'#130' frais ou en dessert.'#2'A'#1'Neufch'#131'tel'#2'Neufch'#131'tel cheese'#2'Queso Neufch'#131'tel'#2'Lactis vacca'#2#5'un fromage fran'#135'ais '#133' p'#131'te molle, en forme de cour, au go'#150,
    't doux et l'#130'g'#138'rement sal'#130'.'#2'P'#1'Nicola'#2'Nicola potato'#2'Patata Nicola'#2'Solanum tuberosum'#2#5'une pomme de terre '#133' chair ferme et farineuse, id'#130'ale pour la cuisson vapeur ou en gratin.'#2'A'#1'Noisette en coque'#2'Hazelnut in shell'#2'Avellana con c'#160'scara'#2'Corylus avellana'#2#5'une',
    ' noisette enti'#138're prot'#130'g'#130'e par sa coque, utilis'#130'e en p'#131'tisserie ou en collation.'#2'A'#1'Noisette en poudre'#2'Ground hazelnut'#2'Avellana molida'#2'Corylus avellana'#2#5'une noisette finement moulue, utilis'#130'e pour aromatiser p'#131'tisseries et desserts.'#2'A'#1'Noisette enti'#138're'#2'Who',
    'le hazelnut'#2'Avellana entera'#2'Corylus avellana'#2#5'une noisette compl'#138'te, croquante et sucr'#130'e, consomm'#130'e crue, grill'#130'e ou en p'#131'tisserie.'#2'A'#1'Noix de cajou enti'#138're s'#130'ch'#130#2'Dried whole cashew'#2'Anacardo entero seco'#2'Anacardium occidentale'#2#5'une noix de cajou s'#130'ch'#130'e, do',
    'uce et cr'#130'meuse, utilis'#130'e en collation ou en cuisine.'#2'A'#1'Noix de coco'#2'Coconut'#2'Coco'#2'Cocos nucifera'#2#5'le fruit de cocotier, utilis'#130' frais, r'#131'p'#130' ou en lait pour desserts et plats tropicaux.'#2'A'#1'Noix de coco grill'#130'e'#2'Toasted coconut'#2'Coco tostado'#2'Cocos nucifera'#2#5'd',
    'e la noix de coco s'#130'ch'#130'e et l'#130'g'#138'rement grill'#130'e, utilis'#130'e pour aromatiser desserts, p'#131'tisseries et plats exotiques.'#2'H'#1'Noix de coco s'#130'ch'#130'e'#2'Desiccated coconut'#2'Coco deshidratado'#2'Cocos nucifera'#2#5'de la noix de coco r'#131'p'#130'e et s'#130'ch'#130'e, utilis'#130'e pour p'#131'tisseries, d',
    'esserts et garnitures.'#2'H'#1'Noix de coco s'#130'ch'#130'e'#2'Dried coconut'#2'Coco seco'#2'Cocos nucifera'#2#5'de la noix de coco r'#131'p'#130'e et s'#130'ch'#130'e, utilis'#130'e pour p'#131'tisserie, confiserie ou sauces.'#2'A'#1'Noix de macadamia en poudre'#2'Ground macadamia'#2'Macadamia molida'#2'Macadamia integrifoli',
    'a'#2#5'la noix de macadamia finement moulue, ajoutant une saveur cr'#130'meuse aux p'#131'tisseries.'#2'A'#1'Noix de macadamia enti'#138're'#2'Whole macadamia'#2'Macadamia entera'#2'Macadamia integrifolia'#2#5'une noix de macadamia compl'#138'te, croquante et beurr'#130'e, utilis'#130'e en collation ou p'#131't',
    'isserie.'#2'A'#1'Noix de pecan en cerneaux'#2'Pecan halves'#2'Pacanas en mitades'#2'Carya illinoinensis'#2#5'la noix de p'#130'can d'#130'barrass'#130'e de sa coque, id'#130'ale pour p'#131'tisseries ou salades.'#2'A'#1'Noix de pecan en coque'#2'Pecan in shell'#2'Pacanas con c'#160'scara'#2'Carya illinoinensis'#2#5'une n',
    'oix de p'#130'can enti'#138're prot'#130'g'#130'e par sa coque, consomm'#130'e grill'#130'e ou crue.'#2'A'#1'Noix de pecan en poudre'#2'Ground pecan'#2'Pacanas molidas'#2'Carya illinoinensis'#2#5'la noix de p'#130'can finement moulue, utilis'#130'e pour parfumer g'#131'teaux et desserts.'#2'A'#1'Noix de vinaigre'#2'Pickled nu',
    'ts'#2'Nueces en vinagre'#2'-'#2#5'constitu'#130' de noix conserv'#130'es dans du vinaigre, utilis'#130' comme condiment ou accompagnement.'#2'H'#1'Noix du Br'#130'sil en coque s'#130'ch'#130#2'Dried Brazil nut in shell'#2'Nuez de Brasil con c'#160'scara seca'#2'Bertholletia excelsa'#2#5'une noix du Br'#130'sil s'#130'ch'#130'e, e',
    'ncore dans sa coque, riche en saveur et en nutriments.'#2'A'#1'Noix du Br'#130'sil enti'#138'res s'#130'ch'#130#2'Dried whole Brazil nut'#2'Nuez de Brasil entera seca'#2'Bertholletia excelsa'#2#5'une noix du Br'#130'sil s'#130'ch'#130'e, compl'#138'te et croquante, utilis'#130'e en collation ou p'#131'tisserie.'#2'A'#1'Noix e',
    'n cerneaux'#2'Walnut halves'#2'Nueces en mitades'#2'Juglans regia'#2#5'la noix d'#130'barrass'#130'e de sa coque et s'#130'par'#130'e en deux moiti'#130's, id'#130'ale pour p'#131'tisserie et salades.'#2'A'#1'Noix en coque'#2'Walnut in shell'#2'Nuez con c'#160'scara'#2'Juglans regia'#2#5'une noix enti'#138're prot'#130'g'#130'e par sa coqu',
    'e, '#133' consommer crue, grill'#130'e ou en cuisine.'#2'A'#1'Noix en poudre'#2'Ground walnut'#2'Nuez molida'#2'Juglans regia'#2#5'une noix finement moulue, utilis'#130'e pour aromatiser p'#131'tisseries, sauces et desserts.'#2'A'#1'N'#138'fle'#2'Medlar'#2'N'#161'spero'#2'Mespilus germanica'#2#5'un fruit '#133' chair tendre e',
    't acidul'#130'e, souvent consomm'#130' cuit ou en compote.'#2'A'#1'Oeuf au vinaigre'#2'Pickled egg'#2'Huevo en vinagre'#2'Ovum acetatum'#2#5'un ouf cuit et conserv'#130' dans du vinaigre, donnant une saveur acidul'#130'e et une longue conservation.'#2'P'#1'Oeuf d''Autriche'#2'Austrian egg'#2'Huevo de Aust',
    'ria'#2'Ovum vaccinum'#2#5'un ouf de poule produit en Autriche, utilis'#130' frais dans la cuisine ou p'#131'tisserie.'#2'P'#1'Oeuf d'''#130'meu'#2'Emu egg'#2'Huevo de em'#163#2'Ovum emu'#2#5'un gros ouf d'''#130'meu, riche en prot'#130'ines et utilis'#130' dans les recettes n'#130'cessitant de grandes quantit'#130's.'#2'P'#1'Oeuf',
    ' de caille'#2'Quail egg'#2'Huevo de codorniz'#2'Ovum coturnix'#2#5'un petit ouf de caille, d'#130'licat et raffin'#130', souvent utilis'#130' dans les entr'#130'es ou garnitures.'#2'P'#1'Oeuf de cane "Campbell"'#2'Campbell duck egg'#2'Huevo de pato Campbell'#2'Ovum anas'#2#5'un oeuf de cane de race Campbe',
    'll, plus grand et plus riche que l''ouf de poule, '#133' saveur douce.'#2'P'#1'Oeuf de cane "Indian runner"'#2'Indian runner duck egg'#2'Huevo de pato Indian runner'#2'Ovum anas'#2#5'un oeuf de cane de race Indian Runner, utilis'#130' pour la cuisson ou la consommation directe.'#2'P'#1'Oeu',
    'f de cane bleue'#2'Blue duck egg'#2'Huevo de pato azul'#2'Ovum anas'#2#5'un oeuf de cane '#133' coquille bleue, distinctif par sa couleur et sa saveur riche.'#2'P'#1'Oeuf de cane en conserve'#2'Preserved duck egg'#2'Huevo de pato en conserva'#2'Ovum anas conservatum'#2#5'un oeuf de cane tra',
    'it'#130' pour conservation longue, utilis'#130' dans la cuisine asiatique.'#2'P'#1'Oeuf de cane frais'#2'Fresh duck egg'#2'Huevo de pato fresco'#2'Ovum anas'#2#5'un ouf de cane non transform'#130', utilis'#130' comme oeuf de poule classique mais plus riche en go'#150't.'#2'P'#1'Oeuf de cent ans'#2'Century ',
    'egg'#2'Huevo centenario'#2'Ovum centenarium'#2#5'un oeuf de cane ou de poule ferment'#130' pendant plusieurs semaines '#133' mois, '#133' la texture g'#130'lifi'#130'e et saveur unique.'#2'P'#1'Oeuf de pintade'#2'Guinea fowl egg'#2'Huevo de pintada'#2'Ovum numidicum'#2#5'un ouf de pintade, plus petit que l''',
    'ouf de poule, au go'#150't l'#130'g'#138'rement plus prononc'#130'.'#2'P'#1'Oeuf de poule'#2'Chicken egg'#2'Huevo de gallina'#2'Ovum gallus'#2#5'un ouf de poule classique, polyvalent pour la cuisson, la p'#131'tisserie ou consommation directe.'#2'P'#1'Oeuf de poule "Brahma"'#2'Brahma chicken egg'#2'Huevo de g',
    'allina Brahma'#2'Ovum gallus brahma'#2#5'un ouf de poule de race Brahma, plus gros et riche, appr'#130'ci'#130' pour la cuisine ou p'#131'tisserie.'#2'P'#1'Oeuf de poule "Buttercup"'#2'Buttercup chicken egg'#2'Huevo de gallina Buttercup'#2'Ovum gallus Buttercup'#2#5'un ouf de poule de race Butt',
    'ercup, de taille moyenne et au go'#150't doux, utilis'#130' en cuisine ou p'#131'tisserie.'#2'P'#1'Oeuf de poule "Lavender Arcana"'#2'Lavender Arcana chicken egg'#2'Huevo de gallina Lavender Arcana'#2'Ovum gallus Lavender Arcana'#2#5'un ouf de poule de race Lavender Arcana, connu pour sa',
    ' coquille color'#130'e et sa saveur d'#130'licate.'#2'P'#1'Oeuf de poule "Maran"'#2'Maran chicken egg'#2'Huevo de gallina Maran'#2'Ovum gallus Maran'#2#5'un ouf de poule de race Maran, souvent '#133' coquille fonc'#130'e, riche en go'#150't et id'#130'al pour la cuisson.'#2'P'#1'Oeuf de poule "Orpington"'#2'Orp',
    'ington chicken egg'#2'Huevo de gallina Orpington'#2'Ovum gallus Orpington'#2#5'un ouf de poule de race Orpington, gros et cr'#130'meux, parfait pour p'#131'tisserie et plats cuisin'#130's.'#2'P'#1'Oeuf de poule "Shaver"'#2'Shaver chicken egg'#2'Huevo de gallina'#2'Shaver Ovum gallus Shaver'#2#5'un',
    ' ouf de poule de race Shaver, de taille standard, polyvalent pour toutes pr'#130'parations culinaires.'#2'P'#1'Oeuf de poule "Wellsummer"'#2'Wellsummer chicken egg'#2'Huevo de gallina Wellsummer'#2'Ovum gallus Wellsummer'#2#5'un ouf de poule de race Wellsummer, connu pour sa co',
    'quille color'#130'e et sa saveur douce.'#2'P'#1'Oeuf de poule Bantam'#2'Bantam chicken egg'#2'Huevo de gallina Bantam'#2'Ovum gallus Bantam'#2#5'un petit ouf de poule de race Bantam, souvent utilis'#130' pour les entr'#130'es ou plats d'#130'coratifs.'#2'P'#1'Ogen'#2'Ogen apple'#2'Manzana Ogen'#2'Malus dome',
    'stica'#2#5'une vari'#130't'#130' de pomme sucr'#130'e et juteuse, consomm'#130'e crue ou en p'#131'tisserie.'#2'A'#1'Oignon'#2'Onion'#2'Cebolla'#2'Allium cepa'#2#5'un bulbe aromatique, utilis'#130' cru ou cuit pour parfumer de nombreux plats.'#2'A'#1'Oignon blanc'#2'White onion'#2'Cebolla blanca'#2'Allium cepa'#2#5'un oignon',
    ' '#133' chair claire, au go'#150't doux, id'#130'al pour salades et cuisson.'#2'A'#1'Oignon blanc frais'#2'Fresh white onion'#2'Cebolla blanca fresca'#2'Allium cepa'#2#5'un jeune oignon blanc encore tendre, utilis'#130' cru ou l'#130'g'#138'rement cuit.'#2'A'#1'Oignon d''Espagne'#2'Spanish onion'#2'Cebolla espa'#164'ola',
    #2'Allium cepa'#2#5'un oignon large et doux, parfait pour cuisson lente et salades.'#2'A'#1'Oignon grelot'#2'Pearl onion'#2'Cebolla perla'#2'Allium cepa'#2#5'un petit oignon rond, souvent utilis'#130' entier en pickles ou brais'#130'.'#2'A'#1'Oignon nouveau'#2'Spring onion / Green onion'#2'Cebolleta'#2,
    'Allium fistulosum'#2#5'un oignon jeune avec tiges vertes, au go'#150't doux et frais.'#2'A'#1'Oignon rouge'#2'Red onion'#2'Cebolla morada'#2'Allium cepa'#2#5'un oignon '#133' peau rouge, l'#130'g'#138'rement sucr'#130', id'#130'al cru ou grill'#130'.'#2'A'#1'Oignon rouge d''Italie'#2'Italian red onion'#2'Cebolla roja italia',
    'na'#2'Allium cepa'#2#5'une vari'#130't'#130' d''oignon rouge italienne, douce et aromatique.'#2'A'#1'Oignons au vinaigre'#2'Pickled onions'#2'Cebollas en vinagre'#2'Allium cepa'#2#5'compos'#130' d''oignons conserv'#130's dans du vinaigre, utilis'#130's pour assaisonner sandwiches, salades et plats froids.'#2,
    'H'#1'Olives kalamata'#2'Kalamata olives'#2'Aceitunas Kalamata'#2'Olea europaea var. sativa'#2#5'une olive grecque violette, charnue et aromatique, utilis'#130'e en salade, antipasti et plats m'#130'diterran'#130'ens.'#2'H'#1'Olives noires en rouelles'#2'Sliced black olives'#2'Aceitunas negras en ',
    'rodajas'#2'Olea europaea'#2#5'constitu'#130' d''olives noires tranch'#130'es, utilis'#130'es pour garnir pizzas, salades et plats cuisin'#130's.'#2'H'#1'Olives vertes fourr'#130'es'#2'Stuffed green olives'#2'Aceitunas verdes rellenas'#2'Olea europaea'#2#5'constitu'#130' d''olives vertes garnies de poivrons, pim',
    'ents ou amandes, utilis'#130' comme amuse-bouche ou condiment.'#2'H'#1'Orange'#2'Orange'#2'Naranja'#2'Citrus sinensis'#2#5'un agrume juteux et sucr'#130', consomm'#130' frais ou utilis'#130' en jus et desserts.'#2'A'#1'Orange navel'#2'Navel orange'#2'Naranja navel'#2'Citrus sinensis'#2#5'une orange sans p'#130'pins,',
    ' douce et facile '#133' peler, parfaite '#133' croquer.'#2'A'#1'Orange sanguine'#2'Blood orange'#2'Naranja sanguina'#2'Citrus sinensis'#2#5'une orange au jus rouge vif, au go'#150't sucr'#130' et l'#130'g'#138'rement acidul'#130'.'#2'A'#1'Origan'#2'Oregano'#2'Or'#130'gano'#2'Origanum vulgare'#2#5'une herbe aromatique aux feuilles ',
    'petites et parfum'#130'es, au go'#150't chaud et l'#130'g'#138'rement piquant, utilis'#130'e pour relever pizzas, sauces, viandes et plats m'#130'diterran'#130'ens.'#2'B'#1'Oseille'#2'Sorrel'#2'Acedera / Vinagrera'#2'Rumex scutatus'#2#5'une plante aux feuilles acidul'#130'es, souvent utilis'#130'e pour donner une tou',
    'che fra'#140'che et citronn'#130'e aux potages, sauces et salades.'#2'B'#1'Ossau-Iraty'#2'Ossau-Iraty cheese'#2'Queso Ossau-Iraty'#2'Lactis ovium'#2#5'un fromage fran'#135'ais de brebis '#133' p'#131'te ferme, au go'#150't fruit'#130' et l'#130'g'#138'rement sal'#130', typique du B'#130'arn.'#2'P'#1'Packham''s triumph'#2'Packham''s trium',
    'ph pear'#2'Pera Packham''s Triumph'#2'Pyrus communis'#2#5'une poire sucr'#130'e '#133' chair ferme, consomm'#130'e crue ou en cuisson.'#2'A'#1'Pak-cho'#139' - bette chinois'#2'Pak choi / Bok choy'#2'Pak choi / Bok choy'#2'Brassica rapa subsp. chinensis'#2#5'un l'#130'gume asiatique aux tiges croquantes et fe',
    'uilles tendres, utilis'#130' en saut'#130's.'#2'A'#1'Pak-cho'#139' en rosette'#2'Baby pak choi'#2'Pak choi beb'#130#2'Brassica rapa subsp. chinensis'#2#5'un petit pak-cho'#139' tendre, parfait pour cuisson rapide ou salade.'#2'A'#1'Pakistani honey'#2'Pakistani honey'#2'Miel de Pakist'#160'n'#2'-'#2#5'un miel produit au',
    ' Pakistan, sucr'#130' et parfum'#130', utilis'#130' comme '#130'dulcorant naturel.'#2'A'#1'Pamplemousse'#2'Grapefruit'#2'Pomelo'#2'Citrus '#158' paradisi'#2#5'un agrume juteux au go'#150't l'#130'g'#138'rement amer, consomm'#130' frais ou en jus.'#2'A'#1'Panais'#2'Parsnip'#2'Chiriv'#161'a'#2'Pastinaca sativa'#2#5'une racine sucr'#130'e et farine',
    'use, utilis'#130'e r'#147'tie, en pur'#130'e ou en soupe.'#2'A'#1'Panch phora'#2'Panch phoran'#2'Panch phoran'#2'-'#2#5'un m'#130'lange de cinq '#130'pices enti'#138'res traditionnel de l''Inde, utilis'#130' pour parfumer les currys, l'#130'gumes et plats mijot'#130's.'#2'B'#1'Papaye'#2'Papaya'#2'Papaya'#2'Carica papaya'#2#5'un fruit tr',
    'opical sucr'#130' '#133' la chair orange, consomm'#130' frais ou en smoothies.'#2'A'#1'Papaye solo'#2'Solo papaya'#2'Papaya solo'#2'Carica papaya'#2#5'une vari'#130't'#130' de papaye allong'#130'e, douce et juteuse, id'#130'ale crue ou en salade.'#2'A'#1'Papaye s'#130'ch'#130#2'Dried papaya'#2'Papaya seca'#2'Carica papaya'#2#5'une pa',
    'paye d'#130'shydrat'#130'e, concentr'#130'e en sucre, utilis'#130'e en snack ou p'#131'tisserie.'#2'A'#1'Paprika'#2'Paprika'#2'Piment'#162'n'#2'Capsicum tetragonum'#2#5'une poudre de piment doux ou fort, utilis'#130'e pour colorer et relever sauces, viandes et plats mijot'#130's.'#2'B'#1'Parmesan r'#131'p'#130#2'Grated Parmesan'#2,
    'Parmesano rallado'#2'Parmigiano Reggiano'#2#5'un fromage italien '#133' p'#131'te dure, r'#131'p'#130' pour assaisonner p'#131'tes, salades et gratins.'#2'P'#1'Past'#138'que'#2'Watermelon'#2'Sand'#161'a'#2'Citrullus lanatus'#2#5'un fruit tr'#138's juteux et rafra'#140'chissant, consomm'#130' cru ou en jus.'#2'A'#1'Patate douce blanche',
    #2'White sweet potato'#2'Batata blanca'#2'Ipomoea batatas'#2#5'une racine sucr'#130'e '#133' chair blanche, cuite en pur'#130'e, r'#147'tie ou frite.'#2'A'#1'Patate douce rouge'#2'Red sweet potato'#2'Batata roja'#2'Ipomoea batatas'#2#5'une racine sucr'#130'e '#133' chair rouge-orange, riche en b'#136'ta-carot'#138'ne.'#2'A'#1'Pat',
    'rone'#2'Patrone'#2'Patrone'#2'-'#2#5'un l'#130'gume ou fruit rare, utilis'#130' localement selon la vari'#130't'#130' (description g'#130'n'#130'rale '#133' pr'#130'ciser).'#2'A'#1'Pecorino Romano'#2'Pecorino Romano cheese'#2'Queso Pecorino Romano'#2'Lactis ovium'#2#5'un fromage italien de brebis '#133' p'#131'te dure, sal'#130' et piquant',
    ', utilis'#130' r'#131'p'#130' ou en cuisine.'#2'P'#1'Pecorino vieux'#2'Aged Pecorino'#2'Pecorino viejo'#2'Lactis ovium'#2#5'un Pecorino affin'#130' longtemps, '#133' p'#131'te ferme et go'#150't prononc'#130', parfait pour r'#131'per ou d'#130'guster nature.'#2'P'#1'Pentland javelin'#2'Pentland javelin'#2'Pentland javelin'#2'-'#2#5'une vari',
    #130't'#130' de pomme de terre, '#133' chair ferme, id'#130'ale pour r'#147'tir ou pur'#130'e.'#2'A'#1'Pepino'#2'Pepino'#2'Pepino'#2'Solanum muricatum'#2#5'un fruit sucr'#130' ressemblant '#133' un melon, consomm'#130' cru en salade ou dessert.'#2'A'#1'Persil fris'#130#2'Curly parsley'#2'Perejil rizado'#2'Petroselinum crispum'#2#5'une he',
    'rbe aromatique aux feuilles boucl'#130'es et d'#130'coratives, au go'#150't frais et l'#130'g'#138'rement amer, utilis'#130'e pour garnir et parfumer plats, sauces et soupes.'#2'B'#1'Persil plat'#2'Flat-leaf parsley'#2'Perejil liso'#2'Petroselinum neapolitanum'#2#5'une herbe aromatique aux feuilles lis',
    'ses et au go'#150't plus prononc'#130' que le persil fris'#130', id'#130'ale pour assaisonner sauces, salades et plats cuisin'#130's.'#2'B'#1'Pesto'#2'Pesto'#2'Pesto'#2'-'#2#5'une sauce italienne '#133' base de basilic, pignons, parmesan, ail et huile d''olive, utilis'#130'e pour p'#131'tes, viandes et l'#130'gumes.'#2'H',
    #1'Petits oignons au vinaigre'#2'Pearl onions in vinegar'#2'Cebollitas en vinagre'#2'Allium cepa var. aggregatum'#2#5'constitu'#130' de petits oignons conserv'#130's dans du vinaigre, utilis'#130's comme condiment ou garniture.'#2'H'#1'Pholiote'#2'Pholiota'#2'Pholiota'#2'Pholiota spp.'#2#5'un champigno',
    'n comestible aux chapeaux brun-orang'#130's, utilis'#130' cuit dans les plats.'#2'A'#1'Physalis'#2'Physalis / Cape gooseberry'#2'Physalis / Aguaymanto'#2'Physalis peruviana'#2#5'un petit fruit sucr'#130' entour'#130' d''une enveloppe papier, consomm'#130' frais ou en confiture.'#2'A'#1'Picasso'#2'Picasso ap',
    'ple'#2'Manzana Picasso'#2'-'#2#5'une vari'#130't'#130' de pomme sucr'#130'e et acidul'#130'e, id'#130'ale pour la consommation crue ou en p'#131'tisserie.'#2'A'#1'Piccalilli'#2'Piccalilli'#2'Piccalilli'#2'-'#2#5'un condiment anglais '#133' base de l'#130'gumes, '#130'pices et vinaigre, utilis'#130' pour accompagner viandes et froma',
    'ges.'#2'H'#1'Pickles'#2'Pickles'#2'Pepinillos'#2'-'#2#5'constitu'#130' de l'#130'gumes conserv'#130's dans du vinaigre ou de la saumure, utilis'#130' comme condiment ou accompagnement.'#2'H'#1'Picos'#2'Picos (Spanish cheese)'#2'Queso Picos'#2'Lactis vacca'#2#5'un fromage espagnol '#133' p'#131'te ferme, sal'#130' et l'#130'g'#138'remen',
    't piquant, typique d''Andalousie.'#2'P'#1'Picota'#2'Picota cherry'#2'Cereza Picota'#2'Prunus avium'#2#5'une cerise douce et juteuse, souvent consomm'#130'e fra'#140'che ou utilis'#130'e en confiserie.'#2'A'#1'Pied-bleu'#2'Blue foot mushroom'#2'Champi'#164#162'n azul'#2'Lepista nuda'#2#5'un champignon comestible '#133' c',
    'hapeau violet-brun, appr'#130'ci'#130' pour ses saveurs intenses '#133' la cuisson.'#2'A'#1'Pied-de-mouton'#2'Hedgehog mushroom'#2'Hongo dientes de perro'#2'Hydnum repandum'#2#5'un champignon '#133' chapeau beige avec des aiguillons sous le chapeau, savoureux cuit dans les plats.'#2'A'#1'Piel de sa',
    'po'#2'Toad skin melon'#2'Mel'#162'n piel de sapo'#2'Cucumis melo'#2#5'un melon '#133' peau verte tachet'#130'e et chair sucr'#130'e, consomm'#130' frais ou en dessert.'#2'A'#1'Pignons'#2'Pine nuts'#2'Pi'#164'ones'#2'Pinus spp.'#2#5'une graine ol'#130'agineuse extraite des pignons de pin, utilis'#130'e dans les pestos et p'#131'ti',
    'sseries.'#2'A'#1'Piment'#2'Chili pepper'#2'Pimiento / Chile'#2'Capsicum spp.'#2#5'un fruit '#130'pic'#130' utilis'#130' pour relever les plats, frais, s'#130'ch'#130' ou en poudre.'#2'A'#1'Piment allong'#130' du Vi'#136'tnam'#2'Vietnamese long chili'#2'Chile largo de Vietnam'#2'Capsicum annuum'#2#5'un piment fin et allong'#130', u',
    'tilis'#130' frais pour des plats vietnamiens '#130'pic'#130's.'#2'A'#1'Piment d''Anatheim'#2'Anaheim chili'#2'Chile de Anaheim'#2'Capsicum annuum'#2#5'un piment doux '#133' moyen piquant, souvent r'#147'ti ou farci.'#2'A'#1'Piment de Cayenne'#2'Cayenne pepper'#2'Pimienta de Cayena'#2'Capsicum annuum, var. frutesc',
    'ens'#2#5'un piment tr'#138's piquant utilis'#130' en poudre pour relever sauces, plats mijot'#130's et marinades.'#2'B'#1'Piment de Cayenne'#2'Cayenne pepper'#2'Chile de Cayena'#2'Capsicum annuum'#2#5'un piment rouge tr'#138's piquant, utilis'#130' s'#130'ch'#130' ou en poudre pour '#130'picer les plats.'#2'A'#1'Piment en',
    ' saumure'#2'Pickled chili peppers'#2'Chiles en salmuera'#2'Capsicum spp.'#2#5'constitu'#130' de piments conserv'#130's dans de la saumure, utilis'#130' pour relever sauces, plats et condiments.'#2'H'#1'Piment habanero'#2'Habanero pepper'#2'Chile habanero'#2'Capsicum chinense'#2#5'un piment extr'#136'memen',
    't fort, utilis'#130' pour relever sauces et marinades.'#2'A'#1'Piment jalapeno'#2'Jalapeno pepper'#2'Chile jalape'#164'o'#2'Capsicum annuum'#2#5'un piment vert '#133' rouge moyen, piquant mod'#130'r'#130', utilis'#130' frais, farci ou en sauce.'#2'A'#1'Piment oiseau'#2'Bird''s eye chili'#2'Chile de p'#160'jaro'#2'Capsicum ',
    'frutescens'#2#5'un petit piment tr'#138's piquant, typique de la cuisine asiatique et africaine.'#2'A'#1'Piment poblano'#2'Poblano chili'#2'Chile poblano'#2'Capsicum annuum'#2#5'un piment doux '#133' moyen, souvent r'#147'ti ou farci, typique de la cuisine mexicaine.'#2'A'#1'Piment serrano'#2'Serrano',
    ' chili'#2'Chile serrano'#2'Capsicum annuum'#2#5'un piment fin et piquant, utilis'#130' frais ou en sauce, commun dans la cuisine mexicaine.'#2'A'#1'Piment-banane jaune'#2'Yellow banana pepper'#2'Pimiento banana amarillo'#2'Capsicum annuum'#2#5'un piment doux et allong'#130', jaune '#133' maturit'#130',',
    ' utilis'#130' frais ou en conserve pour relever les plats l'#130'g'#138'rement.'#2'A'#1'Piment-banane rouge'#2'Red banana pepper'#2'Pimiento banana rojo'#2'Capsicum annuum'#2#5'un piment doux et sucr'#130', rouge '#133' maturit'#130', souvent utilis'#130' marin'#130' ou en salade.'#2'A'#1'Piments au vinaigre'#2'Vinegar p',
    'ickled peppers'#2'Chiles en vinagre'#2'Capsicum spp.'#2#5'constitu'#130' de piments conserv'#130's dans du vinaigre, utilis'#130' pour assaisonner et parfumer plats et sauces.'#2'H'#1'Pimprenelle'#2'Salad burnet'#2'Pimpinela'#2'Sanguisorba minor'#2#5'une plante herbac'#130'e aux feuilles fines et au go',
    #150't l'#130'g'#138'rement noisette, souvent utilis'#130'e dans les salades et les sauces fra'#140'ches.'#2'B'#1'Pink eye'#2'Pink eye potato'#2'Papa Pink Eye'#2'Solanum tuberosum'#2#5'une pomme de terre '#133' chair ferme, id'#130'ale pour les pur'#130'es et cuissons au four.'#2'A'#1'Pink fir apple'#2'Pink fir apple po',
    'tato'#2'Papa Pink Fir Apple'#2'Solanum tuberosum'#2#5'une pomme de terre '#133' forme allong'#130'e et chair ferme, excellente en cuisson vapeur ou r'#147'tie.'#2'A'#1'Pink lady'#2'Pink Lady apple'#2'Manzana Pink Lady'#2'Malus domestica'#2#5'une vari'#130't'#130' de pomme croquante et sucr'#130'e-acidul'#130'e, parfa',
    'ite pour la consommation crue et les desserts.'#2'A'#1'Pistaches en poudre'#2'Ground pistachios'#2'Pistachos en polvo'#2'Pistacia vera'#2#5'constitu'#130' de pistaches finement moulues, utilis'#130' pour p'#131'tisseries, glaces et desserts.'#2'A'#1'Pistaches grill'#130'es'#2'Roasted pistachios'#2'Pistac',
    'hos tostados'#2'Pistacia vera'#2#5'des pistaches torr'#130'fi'#130'es, consomm'#130'es en snack ou ajout'#130'es aux plats pour leur saveur grill'#130'e.'#2'A'#1'Pistaches sal'#130'es'#2'Salted pistachios'#2'Pistachos salados'#2'Pistacia vera'#2#5'constitu'#130' de pistaches grill'#130'es et sal'#130'es, utilis'#130'es comme enc',
    'as ou dans les recettes sal'#130'es.'#2'A'#1'Pitahaya'#2'Dragon fruit'#2'Fruta del drag'#162'n'#2'Hylocereus spp.'#2#5'un fruit tropical '#133' peau rose et chair blanche ou rouge, consomm'#130' frais ou en salade de fruits.'#2'A'#1'Pleurote'#2'Oyster mushroom'#2'Setas ostra'#2'Pleurotus ostreatus'#2#5'un champ',
    'ignon '#133' saveur d'#130'licate, souvent utilis'#130' saut'#130' ou dans les plats mijot'#130's.'#2'A'#1'Poire'#2'Pear'#2'Pera'#2'Pyrus communis'#2#5'un fruit sucr'#130' '#133' chair juteuse, consomm'#130' frais, cuit ou en compote.'#2'A'#1'Poire s'#130'ch'#130#2'Dried pear'#2'Pera seca'#2'Pyrus communis'#2#5'une poire d'#130'shydrat'#130'e, util',
    'is'#130'e dans les desserts, compotes ou en snack.'#2'A'#1'Poireau'#2'Leek'#2'Puerro'#2'Allium ampeloprasum var. porrum'#2#5'un l'#130'gume '#133' longues feuilles cylindriques, utilis'#130' dans les soupes, quiches et plats mijot'#130's.'#2'A'#1'Poir'#130'e rhubarbe'#2'Rhubarb chard'#2'Acelga-r'#160'bano'#2'Beta vulgaris',
    ' subsp. cicla'#2#5'une poir'#130'e dont les c'#147'tes rappellent la rhubarbe, utilis'#130'e cuite ou en gratins.'#2'A'#1'Pois'#2'Peas'#2'Guisantes'#2'Pisum sativum'#2#5'une graine verte comestible, consomm'#130'e fra'#140'che, en conserve ou surgel'#130'e.'#2'A'#1'Pois cass'#130' jaune'#2'Yellow split peas'#2'Guisantes pa',
    'rtidos amarillos'#2'Pisum sativum'#2#5'un pois sec '#130'clat'#130' de couleur jaune, utilis'#130' pour soupes et pur'#130'es.'#2'A'#1'Pois cass'#130' vert'#2'Green split peas'#2'Guisantes partidos verdes'#2'Pisum sativum'#2#5'un pois vert sec '#130'clat'#130', id'#130'al pour les soupes, pur'#130'es et plats mijot'#130's.'#2'A'#1'Poi',
    's chiche'#2'Chickpea'#2'Garbanzo / Garbanzo'#2'Cicer arietinum'#2#5'une l'#130'gumineuse ronde et beige, riche en prot'#130'ines, utilis'#130'e dans les soupes, salades et houmous.'#2'A'#1'Pois de Nouvelle-Guin'#130'e'#2'New Guinea bean'#2'Frijol de Nueva Guinea'#2'Phaseolus vulgaris'#2#5'une vari'#130't'#130' de h',
    'aricot tropical, consomm'#130'e cuite dans les plats traditionnels.'#2'A'#1'Pois gourmand'#2'Snow pea'#2'Guisante tierno / Tirabeque'#2'Pisum sativum var. saccharatum'#2#5'un pois dont la cosse est comestible, croquant, utilis'#130' en saut'#130's ou salades.'#2'A'#1'Pois mange-tout'#2'Snap pea'#2'G',
    'uisante comestible'#2'Pisum sativum var. macrocarpon'#2#5'un pois '#133' cosse tendre et sucr'#130'e, consomm'#130' cru ou cuit rapidement.'#2'A'#1'Pois sec entier'#2'Whole dried peas'#2'Guisante seco entero'#2'Pisum sativum'#2#5'un pois sec entier, utilis'#130' pour les soupes, rago'#150'ts et pur'#130'es tr',
    'aditionnelles.'#2'A'#1'Poivre'#2'Black pepper'#2'Pimienta'#2'Piper nigrum'#2#5'une baie s'#130'ch'#130'e et moulue utilis'#130'e pour relever sauces, viandes et plats divers avec une saveur piquante et aromatique.'#2'B'#1'Poivre de la Jama'#139'que'#2'Allspice'#2'Pimienta de Jamaica'#2'Pimenta dioica'#2#5'une b',
    'aie aromatique qui rappelle un m'#130'lange de cannelle, muscade et clou de girofle, utilis'#130'e pour parfumer plats sucr'#130's et sal'#130's.'#2'B'#1'Poivre du Sichuan'#2'Sichuan pepper'#2'Pimienta de Sichu'#160'n'#2'Zanthoxylum piperitum'#2#5'une baie s'#130'ch'#130'e qui produit une sensation l'#130'g'#138'reme',
    'nt anesth'#130'siante sur la langue et parfume plats asiatiques et sauces.'#2'B'#1'Poivre noir'#2'Black pepper'#2'Pimienta negra'#2'Piper nigrum'#2#5'un fruit s'#130'ch'#130' et broy'#130' utilis'#130' comme '#130'pice pour relever plats, sauces et viandes.'#2'H'#1'Poivre rose'#2'Pink pepper'#2'Pimienta rosa'#2'Schin',
    'us molle / Schinus terebinthifolius'#2#5'une baie aromatique au go'#150't l'#130'g'#138'rement sucr'#130' et poivr'#130', utilis'#130'e pour parfumer plats, salades et sauces.'#2'H'#1'Poivron'#2'Bell pepper'#2'Pimiento / Pimiento morr'#162'n'#2'Capsicum annuum'#2#5'un l'#130'gume croquant, sucr'#130' ou l'#130'g'#138'rement amer, ',
    'consomm'#130' cru ou cuit.'#2'A'#1'Poivron jaune'#2'Yellow bell pepper'#2'Pimiento amarillo'#2'Capsicum annuum'#2#5'un poivron doux, jaune '#133' maturit'#130', utilis'#130' cru en salade ou cuit en plats vari'#130's.'#2'A'#1'Poivron orange'#2'Orange bell pepper'#2'Pimiento naranja'#2'Capsicum annuum'#2#5'un poivron',
    ' sucr'#130' de couleur orange, parfait pour les saut'#130's et gratins.'#2'A'#1'Poivron rouge'#2'Red bell pepper'#2'Pimiento rojo'#2'Capsicum annuum'#2#5'un poivron sucr'#130' rouge, riche en vitamines, consomm'#130' cru, grill'#130' ou cuit.'#2'A'#1'Poivron s'#130'ch'#130#2'Dried bell pepper'#2'Pimiento seco'#2'Capsicu',
    'm annuum'#2#5'un poivron d'#130'shydrat'#130', utilis'#130' pour assaisonner sauces, rago'#150'ts et plats mijot'#130's.'#2'A'#1'Poivron vert'#2'Green bell pepper'#2'Pimiento verde'#2'Capsicum annuum'#2#5'un poivron non m'#150'r, croquant et l'#130'g'#138'rement amer, utilis'#130' cru ou cuit.'#2'A'#1'Pomelo'#2'Grapefruit'#2'Pomelo ',
    '/ Toronja'#2'Citrus paradisi'#2#5'un agrume juteux '#133' go'#150't acidul'#130', consomm'#130' frais ou en jus.'#2'A'#1'Pomelo jaune'#2'Yellow grapefruit'#2'Pomelo amarillo'#2'Citrus paradisi'#2#5'un pomelo '#133' chair jaune, sucr'#130'-acide, utilis'#130' cru ou en jus.'#2'A'#1'Pomelo rose'#2'Pink grapefruit'#2'Pomelo rosa',
    #2'Citrus paradisi'#2#5'un pomelo '#133' chair rose, l'#130'g'#138'rement sucr'#130' et acidul'#130', consomm'#130' frais ou en jus.'#2'A'#1'Pomme'#2'Apple'#2'Manzana'#2'Malus domestica'#2#5'un fruit croquant et sucr'#130' ou acidul'#130', consomm'#130' cru, cuit ou en jus.'#2'A'#1'Pomme de lait'#2'Milk apple'#2'Manzana lechosa'#2'Caloca',
    'rpum sapota'#2#5'un fruit '#133' chair douce et cr'#130'meuse, souvent consomm'#130' frais ou en dessert.'#2'A'#1'Pomme de terre'#2'Potato'#2'Patata / Papa'#2'Solanum tuberosum'#2#5'un tubercule nutritif, utilis'#130' bouilli, frit, cuit au four ou en pur'#130'e.'#2'A'#1'Pomme de terre nouvelle'#2'New potato'#2'P',
    'atata nueva'#2'Solanum tuberosum'#2#5'une pomme de terre jeune et tendre, id'#130'ale pour r'#147'tir ou cuire '#133' la vapeur.'#2'A'#1'Pomme sauvage'#2'Wild apple'#2'Manzana silvestre'#2'Malus sylvestris'#2#5'un fruit acidul'#130' provenant de pommiers sauvages, utilis'#130' en compotes ou confitures.'#2,
    'A'#1'Pomme s'#130'ch'#130#2'Dried apple'#2'Manzana seca'#2'Malus domestica'#2#5'une pomme d'#130'shydrat'#130'e, sucr'#130'e et concentr'#130'e, utilis'#130'e dans les desserts et mueslis.'#2'A'#1'Pomm'#130'e beurre'#2'Butter apple'#2'Manzana mantequilla'#2'Diospyros blancoi'#2#5'un fruit '#133' chair cr'#130'meuse, doux et beurr'#130', sou',
    'vent consomm'#130' frais.'#2'A'#1'Pontiac'#2'Pontiac potato'#2'Patata Pontiac'#2'Solanum tuberosum'#2#5'une vari'#130't'#130' de pomme de terre rouge, polyvalente pour la cuisson et la pur'#130'e.'#2'A'#1'Port-Salut'#2'Port-Salut cheese'#2'Queso Port-Salut'#2'Lactis vacca'#2#5'un fromage fran'#135'ais '#133' p'#131'te semi-fe',
    'rme et cro'#150'te lav'#130'e, au go'#150't doux et cr'#130'meux, id'#130'al sur plateau.'#2'P'#1'Pousse d'''#130'pinard'#2'Spinach shoot'#2'Brote de espinaca'#2'Spinacia oleracea'#2#5'un jeune pousses d'''#130'pinard, tendre et d'#130'licat, utilis'#130' cru ou l'#130'g'#138'rement cuit.'#2'A'#1'Provolone'#2'Provolone cheese'#2'Queso Provo',
    'lone'#2'Lactis vacca'#2#5'un fromage italien '#133' p'#131'te fil'#130'e, doux ou piquant selon l''affinage, utilis'#130' pour fondre ou en tranches.'#2'P'#1'Prune'#2'Plum'#2'Ciruela'#2'Prunus domestica'#2#5'un fruit juteux et sucr'#130', consomm'#130' frais, s'#130'ch'#130' ou en confitures.'#2'A'#1'Pruneaux s'#130'ch'#130#2'Dried plum',
    ' / Prune'#2'Ciruela seca / Prune'#2'Prunus domestica'#2#5'une prune d'#130'shydrat'#130'e, sucr'#130'e et concentr'#130'e, utilis'#130'e en p'#131'tisserie ou desserts.'#2'A'#1'Prunes s'#130'ch'#130#2'Dried plums'#2'Ciruelas secas'#2'Prunus domestica'#2#5'un fruit d'#130'shydrat'#130', sucr'#130', utilis'#130' en desserts, compotes et mues',
    'lis.'#2'A'#1'Psalliote'#2'Psalliota / Button mushroom'#2'Champi'#164#162'n'#2'Agaricus bisporus'#2#5'un champignon comestible '#133' chapeau blanc, utilis'#130' cru ou cuit dans de nombreux plats.'#2'A'#1'Purple congo'#2'Purple Congo potato'#2'Patata Purple Congo'#2'Solanum tuberosum'#2#5'une vari'#130't'#130' de pomme',
    ' de terre '#133' chair violette, utilis'#130'e pour la cuisson et la pur'#130'e color'#130'e.'#2'A'#1'Pur'#130'e de marrons'#2'Chestnut puree'#2'Pur'#130' de casta'#164'as'#2'Castanea sativa'#2#5'une pr'#130'paration sucr'#130'e ou nature '#133' base de marrons cuits, utilis'#130'e pour desserts, p'#131'tisseries et garnitures.'#2'H'#1'P',
    'yengana Cloth Cheddar'#2'Pyengana Cloth Cheddar cheese'#2'Queso Pyengana Cloth Cheddar'#2'Lactis vacca'#2#5'un cheddar australien traditionnel, '#133' p'#131'te ferme et go'#150't prononc'#130', souvent appr'#130'ci'#130' affin'#130'.'#2'P'#1'Pyramide de ch'#138'vre frais'#2'Fresh goat cheese pyramid'#2'Pir'#160'mide de qu',
    'eso de cabra fresco'#2'Lactis caprinus recens'#2#5'un fromage de ch'#138'vre frais, pr'#130'sent'#130' en forme de pyramide, cr'#130'meux et l'#130'g'#138'rement acidul'#130'.'#2'P'#1'P'#131'te d''amandes'#2'Marzipan'#2'Mazap'#160'n'#2'-'#2#5'une p'#131'te sucr'#130'e '#133' base d''amandes et sucre, utilis'#130'e pour p'#131'tisseries, confiseries e',
    't d'#130'corations.'#2'H'#1'P'#131'te d''anchois'#2'Anchovy paste'#2'Pasta de anchoas'#2'Engraulis encrasicolus'#2#5'une p'#131'te concentr'#130'e de filets d''anchois, utilis'#130'e pour parfumer sauces, plats cuisin'#130's et vinaigrettes.'#2'H'#1'P'#131'te de haricots'#2'Bean paste'#2'Pasta de frijoles / alubias'#2'Phase',
    'olus spp.'#2#5'une pur'#130'e concentr'#130'e de haricots, utilis'#130'e pour soupes, sauces et pr'#130'parations asiatiques.'#2'H'#1'P'#131'te tomates s'#130'ch'#130'es'#2'Sun-dried tomato paste'#2'Pasta de tomates secas'#2'Solanum lycopersicum'#2#5'une pur'#130'e de tomates s'#130'ch'#130'es, utilis'#130'e pour sauces, pizzas, p',
    #131'tes et plats mijot'#130's.'#2'H'#1'P'#131'tisson'#2'Pattypan squash'#2'P'#131'tisson'#2'Cucurbita pepo'#2#5'une courge de petite taille, aplatie et crant'#130'e, consomm'#130'e cuite ou farcie.'#2'A'#1'P'#131'tisson jaune'#2'Yellow pattypan'#2'P'#131'tisson amarillo'#2'Cucurbita pepo'#2#5'une vari'#130't'#130' de p'#131'tisson '#133' chair jaun',
    'e, tendre et douce, id'#130'ale pour cuisson vapeur ou saut'#130'e.'#2'A'#1'P'#131'tisson vert'#2'Green pattypan'#2'P'#131'tisson verde'#2'Cucurbita pepo'#2#5'une courge ronde et aplatie de couleur verte, utilis'#130'e cuite ou farcie.'#2'A'#1'P'#130'pites de beurre de cacahu'#138'tes'#2'Peanut butter chips'#2'Chips de',
    ' mantequilla de cacahuete'#2'Arachis hypogaea'#2#5'constitu'#130' de petites p'#130'pites de beurre de cacahu'#138'tes, utilis'#130'es dans p'#131'tisseries, biscuits et desserts.'#2'H'#1'P'#130'pites de chocolat blanc'#2'White chocolate chips'#2'Chips de chocolate blanco'#2'-'#2#5'constitu'#130' de petites p'#130'pite',
    's de chocolat blanc, utilis'#130'es pour p'#131'tisseries, biscuits et desserts.'#2'H'#1'P'#130'tales de rose cristallis'#130's'#2'Candied rose petals'#2'P'#130'talos de rosa confitados'#2'Rosa spp.'#2#5'constitu'#130' de p'#130'tales de rose recouverts de sucre cristallis'#130', utilis'#130's pour d'#130'corer desserts e',
    't p'#131'tisseries.'#2'H'#1'P'#136'che'#2'Peach'#2'Durazno / Melocot'#162'n'#2'Prunus persica'#2#5'un fruit sucr'#130' '#133' chair juteuse, consomm'#130' frais, en dessert ou en confiture.'#2'A'#1'P'#136'che plate'#2'Flat peach / Donut peach'#2'Durazno plano'#2'Prunus persica var. platycarpa'#2#5'une vari'#130't'#130' de p'#136'che aplatie',
    ' et sucr'#130'e, id'#130'ale pour manger crue ou en salade de fruits.'#2'A'#1'P'#136'che s'#130'ch'#130#2'Dried peach'#2'Durazno seco'#2'Prunus persica'#2#5'une p'#136'che d'#130'shydrat'#130'e, sucr'#130'e et concentr'#130'e, utilis'#130'e dans les desserts ou mueslis.'#2'A'#1'Raclette'#2'Raclette cheese'#2'Queso Raclette'#2'Lactis vacca'#2,
    #5'un fromage suisse '#133' p'#131'te semi-ferme, fondu pour '#136'tre racl'#130' sur pommes de terre et charcuteries.'#2'P'#1'Radis'#2'Radish'#2'R'#160'bano'#2'Raphanus sativus'#2#5'une racine croquante et l'#130'g'#138'rement piquante, consomm'#130'e crue ou cuite.'#2'A'#1'Radis rond blanc'#2'White round radish'#2'R'#160'bano bl',
    'anco redondo'#2'Raphanus sativus var. sativus'#2#5'un radis '#133' chair blanche et ronde, croquant et doux, utilis'#130' cru ou en pickles.'#2'A'#1'Radis rose'#2'Red radish'#2'R'#160'bano rojo'#2'Raphanus sativus'#2#5'un radis '#133' peau rose et chair blanche, croquant et l'#130'g'#138'rement piquant, conso',
    'mm'#130' cru ou en salade.'#2'A'#1'Raifort'#2'Horseradish'#2'R'#160'bano picante'#2'Armoracia rusticana'#2#5'une racine au go'#150't piquant et puissant, utilis'#130'e pour relever sauces, condiments et accompagnements de viandes.'#2'B'#1'Raisin'#2'Grape'#2'Uva'#2'Vitis vinifera'#2#5'un fruit juteux et sucr'#130', c',
    'onsomm'#130' frais ou transform'#130' en jus, vin ou confiture.'#2'A'#1'Raisins de Corinthe s'#130'ch'#130#2'Corinthian raisin / Zante currant'#2'Pasas de Corinto'#2'Vitis vinifera'#2#5'un petit raisin noir s'#130'ch'#130', sucr'#130' et parfum'#130', utilis'#130' en p'#131'tisserie et desserts.'#2'A'#1'Raisins de Smyrne s'#130'ch',
    #130#2'Smyrna raisin'#2'Pasas de Esmirna'#2'Vitis vinifera'#2#5'un raisin s'#130'ch'#130' plus gros que le raisin de Corinthe, utilis'#130' pour desserts et cuisson.'#2'A'#1'Raisins secs'#2'Raisins'#2'Pasas'#2'Vitis vinifera'#2#5'un raisin d'#130'shydrat'#130', sucr'#130' et concentr'#130', utilis'#130' dans les p'#131'tisseries, c',
    #130'r'#130'ales et plats cuisin'#130's.'#2'A'#1'Ramboutan'#2'Rambutan'#2'Rambut'#160'n'#2'Nephelium lappaceum'#2#5'un fruit tropical '#133' peau rouge velue et '#133' chair juteuse et sucr'#130'e, consomm'#130' frais ou en dessert.'#2'A'#1'Ratte'#2'Ratte potato'#2'Patata Ratte'#2'Solanum tuberosum'#2#5'une petite pomme de terre ',
    'allong'#130'e, '#133' chair ferme et go'#150't d'#130'licat, id'#130'ale pour cuisson vapeur ou r'#147'tie.'#2'A'#1'Rayon de miel'#2'Honeycomb'#2'Panal de miel'#2'-'#2#5'le miel conserv'#130' dans sa structure de cire naturelle, utilis'#130' pour sucrer, d'#130'corer et parfumer desserts et plats.'#2'H'#1'Red Anjou'#2'Red Anj',
    'ou pear'#2'Pera Red Anjou'#2'Pyrus communis'#2#5'une poire rouge, sucr'#130'e et juteuse, consomm'#130'e fra'#140'che ou en dessert.'#2'A'#1'Red Delicious'#2'Red Delicious apple'#2'Manzana Red Delicious'#2'Malus domestica'#2#5'une pomme rouge sucr'#130'e et croquante, id'#130'ale pour manger crue ou en sala',
    'de de fruits.'#2'A'#1'Rhubarbe'#2'Rhubarb'#2'Ruibarbo'#2'Rheum rhabarbarum'#2#5'une tige acide et fibreuse, utilis'#130'e cuite dans les desserts, compotes ou confitures.'#2'A'#1'Ricota au lait de brebis'#2'Sheep milk ricotta'#2'Ricotta de leche de oveja'#2'Lactis ovium recens'#2#5'une ricotta fa',
    'briqu'#130'e au lait de brebis, douce et cr'#130'meuse, utilis'#130'e en p'#131'tisserie ou plats sal'#130's.'#2'P'#1'Ricotta'#2'Ricotta cheese'#2'Queso Ricotta'#2'Lactis vacca recens'#2#5'un fromage italien frais et doux, '#133' texture cr'#130'meuse, utilis'#130' pour les desserts et plats sal'#130's.'#2'P'#1'Ricotta cui',
    'te'#2'Baked ricotta'#2'Ricotta horneada'#2'Lactis vacca recens coctum'#2#5'une ricotta l'#130'g'#138'rement cuite, ferme en surface mais cr'#130'meuse '#133' l''int'#130'rieur, id'#130'ale pour tartes et gratins.'#2'P'#1'Rocha'#2'Rocha pear'#2'Pera Rocha'#2'Pyrus communis'#2#5'une poire portugaise ferme et juteuse, ',
    'id'#130'ale pour consommation crue ou en dessert.'#2'A'#1'Romaine'#2'Romaine lettuce'#2'Lechuga romana'#2'Lactuca sativa var. longifolia'#2#5'une vari'#130't'#130' de laitue '#133' feuilles longues et croquantes, utilis'#130'e en salade ou sandwichs.'#2'A'#1'Romano'#2'Romano bean / Italian flat bean'#2'Jud'#161'a ',
    'Romano'#2'Phaseolus vulgaris'#2#5'un haricot plat vert, tendre et sucr'#130', consomm'#130' cuit '#133' la vapeur ou saut'#130'.'#2'A'#1'Romarin'#2'Rosemary'#2'Romero'#2'Rosmarinus officinalis'#2#5'une herbe aromatique au parfum bois'#130' et l'#130'g'#138'rement camphr'#130', tr'#138's utilis'#130'e pour parfumer les viandes, l',
    'es r'#147'tis, les pommes de terre et les plats m'#130'diterran'#130'ens.'#2'B'#1'Roncal (AOC)'#2'Roncal cheese (PDO)'#2'Queso Roncal (DOP)'#2'Lactis ovium'#2#5'un fromage espagnol de brebis prot'#130'g'#130' AOC, '#133' p'#131'te ferme et go'#150't cors'#130', typique de Navarre.'#2'P'#1'Roquefort'#2'Roquefort cheese'#2'Queso R',
    'oquefort'#2'Lactis ovium'#2#5'un fromage fran'#135'ais de brebis '#133' p'#131'te persill'#130'e, au go'#150't puissant et texture cr'#130'meuse, affin'#130' en caves de Roquefort.'#2'P'#1'Roquette'#2'Arugula / Rocket'#2'R'#163'cula'#2'Eruca sativa'#2#5'une salade aux feuilles poivr'#130'es, utilis'#130'e crue en salade ou en ga',
    'rniture.'#2'A'#1'Roseval'#2'Roseval potato'#2'Patata Roseval'#2'Solanum tuberosum'#2#5'une pomme de terre '#133' peau rouge et chair jaune, ferme et parfum'#130'e, id'#130'ale r'#147'tie ou saut'#130'e.'#2'A'#1'Ros'#130' des pr'#130's'#2'Ros'#130' des pr'#130's potato'#2'Patata Ros'#130' des pr'#130's'#2'Solanum tuberosum'#2#5'une pomme de terre',
    ' '#133' chair tendre et rose clair, utilis'#130'e bouillie ou saut'#130'e.'#2'A'#1'Rouge de cochenille'#2'Cochineal red / Carmine'#2'Rojo de cochinilla'#2'Dactylopius coccus'#2#5'un colorant naturel obtenu '#133' partir d''insectes cochenilles, utilis'#130' pour colorer aliments, boissons et p'#131'tiss',
    'eries.'#2'H'#1'Rouge du Roussillon'#2'Red Roussillon potato'#2'Patata Rouge du Roussillon'#2'Solanum tuberosum'#2#5'une pomme de terre '#133' peau rouge et chair ferme, id'#130'ale pour gratins et r'#147'tis.'#2'A'#1'Rougette'#2'Rougette cheese (small round)'#2'Queso Rougette'#2'-'#2#5'un petit fromage ron',
    'd '#133' p'#131'te molle, consomm'#130' frais ou l'#130'g'#138'rement fondu.'#2'A'#1'Routons de capucine au vinaigre'#2'Pickled nasturtium buds'#2'Capuchinas en vinagre'#2'Tropaeolum majus'#2#5'constitu'#130' de bourgeons de capucine conserv'#130's dans du vinaigre, utilis'#130's comme condiment ou garniture.'#2'H'#1,
    'Royal Gala'#2'Royal Gala apple'#2'Manzana Royal Gala'#2'Malus domestica'#2#5'une pomme sucr'#130'e '#133' peau rouge et jaune, croquante, consomm'#130'e crue ou en dessert.'#2'A'#1'Royal Gem'#2'Royal Gem apple'#2'Manzana Royal Gem'#2'Malus domestica'#2#5'une pomme sucr'#130'e et croquante, id'#130'ale pour con',
    'sommation crue ou en dessert.'#2'A'#1'Rue'#2'Rue'#2'Ruda'#2'Ruta graveolens'#2#5'une plante aromatique aux feuilles persistantes et au parfum amer et p'#130'n'#130'trant, utilis'#130'e avec parcimonie pour aromatiser certaines sauces, liqueurs et plats traditionnels.'#2'B'#1'Russet Burbank'#2'Rus',
    'set Burbank potato'#2'Patata Russet Burbank'#2'Solanum tuberosum'#2#5'une pomme de terre '#133' peau rugueuse et chair farineuse, parfaite pour pur'#130'es ou frites.'#2'A'#1'Rutabaga'#2'Rutabaga'#2'Nabo sueco'#2'Brassica napobrassica'#2#5'un l'#130'gume racine sucr'#130' et l'#130'g'#138'rement '#130'pic'#130', consomm'#130' ',
    'cuit '#133' la vapeur, en pur'#130'e ou r'#147'tis.'#2'A'#1'R'#130'glisse'#2'Licorice'#2'Regaliz'#2'Glycyrrhiza glabra'#2#5'une racine sucr'#130'e et aromatique utilis'#130'e pour parfumer confiseries, infusions et desserts, ainsi que certaines pr'#130'parations m'#130'dicinales.'#2'B'#1'Safran'#2'Saffron'#2'Azafr'#160'n'#2'Crocus ',
    'sativus'#2#5'le stigmate s'#130'ch'#130' de la fleur de crocus, utilis'#130' pour colorer et parfumer plats, sauces et desserts avec une saveur d'#130'licate et florale.'#2'B'#1'Sage Derby'#2'Sage Derby cheese'#2'Queso Sage Derby'#2'Lactis vacca'#2#5'un fromage anglais '#133' p'#131'te ferme aromatis'#130' aux ',
    'herbes, l'#130'g'#138'rement cr'#130'meux et doux.'#2'P'#1'Saindoux'#2'Lard'#2'Manteca de cerdo'#2'Sus scrofa domesticus'#2#5'une graisse fondue de porc, utilis'#130'e pour la cuisson, les p'#131'tisseries et certaines sp'#130'cialit'#130's r'#130'gionales.'#2'D'#1'Saint-Marcellin'#2'Saint-Marcellin cheese'#2'Queso Saint-Ma',
    'rcellin'#2'Lactis vacca'#2#5'un fromage fran'#135'ais '#133' p'#131'te molle et cro'#150'te fine, au go'#150't d'#130'licat et l'#130'g'#138'rement lact'#130', produit en Rh'#147'ne-Alpes.'#2'P'#1'Saint-Nectaire'#2'Saint-Nectaire cheese'#2'Queso Saint-Nectaire'#2'Lactis vacca'#2#5'un fromage fran'#135'ais '#133' p'#131'te semi-ferme, cro'#150'te la',
    'v'#130'e, au go'#150't doux et l'#130'g'#138'rement fruit'#130', typique d''Auvergne.'#2'P'#1'Saint-Nectaire'#2'Saint-Nectaire cheese'#2'Queso Saint-Nectaire'#2'Lactis vacca'#2#5'un fromage fran'#135'ais '#133' p'#131'te semi-ferme, cro'#150'te lav'#130'e, au go'#150't doux et l'#130'g'#138'rement fruit'#130', typique d''Auvergne.'#2'P'#1'Salad Blue',
    #2'Salad Blue potato'#2'Patata Salad Blue'#2'Solanum tuberosum'#2#5'une pomme de terre '#133' chair bleue, ferme et savoureuse, id'#130'ale pour salades ou vapeur.'#2'A'#1'Salak'#2'Snake fruit'#2'Fruta serpiente'#2'Salacca zalacca'#2#5'un fruit tropical '#133' peau '#130'cailleuse et chair sucr'#130'e-acidul'#130,
    'e, consomm'#130' frais.'#2'A'#1'Salers'#2'Salers cheese'#2'Queso Salers'#2'Lactis vacca'#2#5'un fromage fran'#135'ais '#133' p'#131'te ferme et cro'#150'te lav'#130'e, au go'#150't puissant et aromatique, fabriqu'#130' au lait cru de vache.'#2'P'#1'Salsifis'#2'Salsify'#2'Salsif'#161#2'Tragopogon porrifolius'#2#5'une racine longue et ',
    'fine, '#133' go'#150't doux et l'#130'g'#138'rement noisette, consomm'#130'e cuite en pur'#130'e ou saut'#130'e.'#2'A'#1'Sambal olek'#2'Sambal olek'#2'Sambal olek'#2'-'#2#5'une p'#131'te de piments indon'#130'sienne, utilis'#130'e comme condiment piquant pour sauces, viandes et plats exotiques.'#2'H'#1'Sansho de poudre'#2'Sansho p',
    'owder'#2'Polvo de Sansho'#2'-'#2#5'une poudre de baie japonaise l'#130'g'#138'rement piquante et citronn'#130'e, utilis'#130'e pour relever viandes, poissons et sauces.'#2'B'#1'Santa Rosa'#2'Santa Rosa plum'#2'Ciruela Santa Rosa'#2'Prunus salicina'#2#5'une prune juteuse et acidul'#130'e, consomm'#130'e fra'#140'che o',
    'u en confiture.'#2'A'#1'Sapote'#2'Sapote'#2'Zapote'#2'Pouteria sapota'#2#5'un fruit tropical '#133' chair sucr'#130'e et cr'#130'meuse, consomm'#130' frais ou en dessert.'#2'A'#1'Sapotille'#2'Sapodilla'#2'Sapote'#2'Manilkara zapota'#2#5'un fruit tropical sucr'#130' '#133' chair granuleuse et parfum'#130'e, consomm'#130' frais ou e',
    'n smoothie.'#2'A'#1'Sarrette'#2'Summer savory'#2'Sarriette'#2'Satureja spp.'#2#5'une herbe aromatique aux feuilles fines, utilis'#130'e pour parfumer viandes, l'#130'gumes et sauces avec un go'#150't l'#130'g'#138'rement poivr'#130'.'#2'B'#1'Sauce aigre-douce'#2'Sweet and sour sauce'#2'Salsa agridulce'#2'-'#2#5'une sauce',
    ' sucr'#130'e et l'#130'g'#138'rement acidul'#130'e, utilis'#130'e pour accompagner viandes, l'#130'gumes et plats asiatiques.'#2'H'#1'Sauce au piment rouge (tabasco)'#2'Red chili sauce (Tabasco)'#2'Salsa de chile rojo (Tabasco)'#2'Capsicum spp.'#2#5'une sauce tr'#138's piquante '#133' base de piments rouges, uti',
    'lis'#130'e pour relever plats, sauces et marinades.'#2'H'#1'Sauce aux canneberges'#2'Cranberry sauce'#2'Salsa de ar'#160'ndanos'#2'Vaccinium macrocarpon'#2#5'une sauce sucr'#130'e-acidul'#130'e '#133' base de canneberges, utilis'#130'e pour accompagner viandes et desserts.'#2'H'#1'Sauce aux pommes'#2'Apple sauc',
    'e'#2'Salsa de manzana'#2'Malus domestica'#2#5'une pur'#130'e de pommes cuite et sucr'#130'e ou nature, utilis'#130'e comme accompagnement de viandes, desserts et p'#131'tisseries.'#2'H'#1'Sauce barbecue'#2'Barbecue sauce'#2'Salsa barbacoa'#2'-'#2#5'une sauce sucr'#130'e, fum'#130'e et l'#130'g'#138'rement '#130'pic'#130'e, utilis'#130'e',
    ' pour mariner et accompagner viandes grill'#130'es.'#2'H'#1'Sauce de haricots noirs'#2'Black bean sauce'#2'Salsa de frijoles negros'#2'-'#2#5'une sauce ferment'#130'e '#133' base de haricots noirs, utilis'#130'e pour parfumer plats asiatiques et saut'#130's.'#2'H'#1'Sauce de poisson (Nuoc-m'#131'm)'#2'Fish sauc',
    'e'#2'Salsa de pescado (Nuoc-m'#131'm)'#2'-'#2#5'une sauce liquide ferment'#130'e '#133' base de poissons, utilis'#130'e comme condiment ou assaisonnement dans la cuisine asiatique.'#2'H'#1'Sauce de soya'#2'Soy sauce'#2'Salsa de soja'#2'-'#2#5'une sauce ferment'#130'e '#133' base de soja et bl'#130', utilis'#130'e pour ass',
    'aisonner plats, marinades et sauces.'#2'H'#1'Sauce piment'#130'e'#2'Hot sauce'#2'Salsa picante'#2'-'#2#5'une sauce relev'#130'e '#133' base de piments, utilis'#130'e pour '#130'picer plats, sauces et marinades.'#2'H'#1'Sauce satay'#2'Satay sauce'#2'Salsa satay'#2'-'#2#5'une sauce '#133' base de cacahu'#138'tes et '#130'pices, util',
    'is'#130'e pour accompagner brochettes, viandes et plats asiatiques.'#2'H'#1'Sauce tartare'#2'Tartare sauce'#2'Salsa t'#160'rtara'#2'-'#2#5'une sauce cr'#130'meuse '#133' base de mayonnaise, cornichons et c'#131'pres, utilis'#130'e pour accompagner poissons et fruits de mer.'#2'H'#1'Sauce teriyaki'#2'Teriyaki sa',
    'uce'#2'Salsa teriyaki'#2'-'#2#5'une sauce japonaise sucr'#130'e-sal'#130'e '#133' base de soja, sucre et mirin, utilis'#130'e pour mariner et glacer viandes et l'#130'gumes.'#2'H'#1'Sauce tomate'#2'Tomato sauce'#2'Salsa de tomate'#2'Solanum lycopersicum'#2#5'une pr'#130'paration '#133' base de tomates cuites et assai',
    'sonn'#130'es, utilis'#130'e pour p'#131'tes, pizzas et plats mijot'#130's.'#2'H'#1'Sauce Worcestershire'#2'Worcestershire sauce'#2'Salsa Worcestershire'#2'-'#2#5'une sauce anglaise ferment'#130'e et assaisonn'#130'e, utilis'#130'e pour relever viandes, sauces et cocktails.'#2'H'#1'Sauce '#133' la menthe'#2'Mint sauce'#2'Sal',
    'sa de menta'#2'Mentha spp.'#2#5'une sauce '#133' base de menthe, vinaigre et sucre, utilis'#130'e pour accompagner viandes et plats britanniques.'#2'H'#1'Sauce '#133' la moutarde'#2'Mustard sauce'#2'Salsa de mostaza'#2'-'#2#5'une sauce '#133' base de moutarde, utilis'#130'e pour assaisonner viandes, sand',
    'wiches et plats chauds ou froids.'#2'H'#1'Sauce '#133' la prune'#2'Plum sauce'#2'Salsa de ciruela'#2'-'#2#5'une sauce sucr'#130'e-acidul'#130'e '#133' base de prunes, utilis'#130'e pour accompagner viandes, volailles et plats asiatiques.'#2'H'#1'Sauge'#2'Sage'#2'Salvia'#2'Salvia officinalis'#2#5'une herbe aromatique',
    ' aux feuilles gris-vert et parfum'#130'es, au go'#150't l'#130'g'#138'rement amer et '#130'pic'#130', utilis'#130'e pour parfumer viandes, sauces, l'#130'gumes et plats m'#130'diterran'#130'ens.'#2'B'#1'Sebago'#2'Sebago potato'#2'Patata Sebago'#2'Solanum tuberosum'#2#5'une pomme de terre '#133' chair ferme et go'#150't l'#130'g'#138'rement s',
    'ucr'#130', id'#130'ale pour cuisson vapeur ou r'#147'tie.'#2'A'#1'Sel'#2'Salt'#2'Sal'#2'Chlorure de sodium'#2#5'un min'#130'ral cristallin utilis'#130' pour assaisonner, conserver et rehausser la saveur des aliments dans la cuisine.'#2'B'#1'Sel d''ail'#2'Garlic salt'#2'Sal de ajo'#2'Allium sativum + NaCl'#2#5'un m'#130'la',
    'nge de sel et d''ail s'#130'ch'#130', utilis'#130' pour assaisonner viandes, l'#130'gumes et sauces.'#2'H'#1'Sel d''oignon'#2'Onion salt'#2'Sal de cebolla'#2'Allium cepa + NaCl'#2#5'un m'#130'lange de sel et d''oignon s'#130'ch'#130', utilis'#130' pour relever plats, sauces et marinades.'#2'H'#1'Sel de cuisine'#2'Table salt',
    #2'Sal de cocina'#2'Chlorure de sodium'#2#5'un sel raffin'#130' utilis'#130' pour assaisonner et conserver aliments.'#2'H'#1'Sel de c'#130'leri'#2'Celery salt'#2'Sal de apio'#2'Apium graveolens + NaCl'#2#5'un m'#130'lange de sel et de graines de c'#130'leri, utilis'#130' pour assaisonner soupes, salades et cock',
    'tails.'#2'H'#1'Sel marin'#2'Sea salt'#2'Sal marina'#2'Chlorure de sodium'#2#5'un sel naturel extrait de l''eau de mer, utilis'#130' pour assaisonner et relever plats et pr'#130'parations culinaires.'#2'H'#1'Shadows of Blue'#2'Shadows of Blue cheese'#2'Queso Shadows of Blue'#2'Lactis vacca'#2#5'un froma',
    'ge anglais '#133' p'#131'te persill'#130'e, cr'#130'meux et puissant, souvent utilis'#130' sur plateau ou en cuisine.'#2'P'#1'Shimeji'#2'Shimeji mushroom'#2'Hongo Shimeji'#2'Hypsizygus tessellatus'#2#5'un champignon '#133' petits chapeaux, '#133' saveur douce et texture croquante, utilis'#130' saut'#130' ou en soupe.',
    #2'A'#1'Shitake'#2'Shiitake mushroom'#2'Hongo Shiitake'#2'Lentinula edodes'#2#5'un champignon brun '#133' chapeau charnu, au go'#150't umami prononc'#130', utilis'#130' en cuisine asiatique ou saut'#130'e.'#2'A'#1'Shitake "gourmet"'#2'Gourmet Shiitake'#2'Shiitake gourmet'#2'Lentinula edodes'#2#5'un champignon Shiit',
    'ake de qualit'#130' sup'#130'rieure, charnu et parfum'#130', id'#130'al pour plats raffin'#130's.'#2'A'#1'Shitake s'#130'ch'#130#2'Dried Shiitake'#2'Shiitake seco'#2'Lentinula edodes'#2#5'un champignon Shiitake s'#130'ch'#130', concentrant ses ar'#147'mes umami, r'#130'hydrat'#130' avant cuisson.'#2'A'#1'Shungiku'#2'Garland chrysanthemum'#2,
    'Crisantemo comestible'#2'Chrysanthemum coronarium'#2#5'une verdure aux feuilles l'#130'g'#138'rement am'#138'res, utilis'#130'e dans les soupes, saut'#130's et plats asiatiques.'#2'A'#1'Silvanberry'#2'Silvanberry'#2'Mora silvanberry'#2'Rubus spp.'#2#5'un petit fruit rouge '#133' saveur sucr'#130'e-acidul'#130'e, consom',
    'm'#130' frais ou en confiture.'#2'A'#1'Single Gloucester'#2'Single Gloucester cheese'#2'Queso Single Gloucester'#2'Lactis vacca'#2#5'un fromage anglais '#133' p'#131'te ferme, au go'#150't doux et l'#130'g'#138'rement fruit'#130', id'#130'al en tranches ou plateau.'#2'P'#1'Sirop d'''#130'glantine'#2'Rosehip syrup'#2'Jarabe de esc',
    'aramujo'#2'Rosa canina'#2#5'un sirop sucr'#130' pr'#130'par'#130' '#133' partir de fruits d'''#130'glantier, utilis'#130' pour parfumer boissons et desserts.'#2'H'#1'Sirop d'''#130'rable'#2'Maple syrup'#2'Jarabe de arce'#2'Acer saccharum'#2#5'un sirop sucr'#130' obtenu '#133' partir de la s'#138've d'''#130'rable, utilis'#130' pour sucrer et',
    ' aromatiser desserts, cr'#136'pes et p'#131'tisseries.'#2'H'#1'Sirop de cassis'#2'Blackcurrant syrup'#2'Jarabe de grosella negra'#2'Ribes nigrum'#2#5'un sirop sucr'#130' et fruit'#130' '#133' base de cassis, utilis'#130' pour parfumer boissons, desserts et p'#131'tisseries.'#2'H'#1'Sirop de glucose'#2'Glucose syrup'#2,
    'Jarabe de glucosa'#2'-'#2#5'un sirop sucr'#130' obtenu '#133' partir de l''amidon, utilis'#130' pour sucrer, lier et donner texture aux p'#131'tisseries et confiseries.'#2'H'#1'Sirop de riz'#2'Rice syrup'#2'Jarabe de arroz'#2'Oryza sativa'#2#5'un sirop obtenu '#133' partir de riz cuit et hydrolys'#130', utilis',
    #130' comme '#130'dulcorant et liant dans p'#131'tisseries et desserts.'#2'H'#1'Sirop de sucre'#2'Sugar syrup'#2'Jarabe de az'#163'car'#2'-'#2#5'un sirop simple pr'#130'par'#130' '#133' partir de sucre et d''eau, utilis'#130' pour sucrer boissons, desserts et confiseries.'#2'H'#1'Souci'#2'Marigold'#2'Cal'#130'ndula'#2'Calendula off',
    'icinalis'#2#5'une plante aux fleurs color'#130'es et l'#130'g'#138'rement am'#138'res, utilis'#130'e pour d'#130'corer et parfumer salades, plats et infusions, tout en apportant une touche m'#130'dicinale douce.'#2'B'#1'South Cape Vintage'#2'South Cape Vintage cheese'#2'Queso South Cape Vintage'#2'Lactis va',
    'cca'#2#5'un cheddar australien affin'#130', '#133' p'#131'te ferme et go'#150't riche, parfait pour r'#131'per ou d'#130'guster nature.'#2'P'#1'Spenwood'#2'Spenwood cheese'#2'Queso Spenwood'#2'Lactis vacca'#2#5'un fromage anglais '#133' p'#131'te dure, inspir'#130' du Pecorino, au go'#150't fruit'#130' et l'#130'g'#138'rement piquant.'#2'P'#1'Spr',
    'ing Belle'#2'Spring Belle apple'#2'Manzana Spring Belle'#2'Malus domestica'#2#5'une pomme croquante et juteuse, parfaite pour manger crue ou en salade de fruits.'#2'A'#1'Spring Red'#2'Spring Red apple'#2'Manzana Spring Red'#2'Malus domestica'#2#5'une pomme sucr'#130'e et l'#130'g'#138'rement acidul'#130'e',
    ', id'#130'ale pour tartes et desserts.'#2'A'#1'Spunta'#2'Spunta potato'#2'Patata Spunta'#2'Solanum tuberosum'#2#5'une pomme de terre ferme et allong'#130'e, adapt'#130'e '#133' la cuisson vapeur ou r'#147'tie.'#2'A'#1'Stella'#2'Stella cherry'#2'Cereza Stella'#2'Prunus avium'#2#5'une cerise douce et juteuse, id'#130'ale p',
    'our consommer fra'#140'che ou en dessert.'#2'A'#1'Stilton'#2'Stilton cheese'#2'Queso Stilton'#2'Lactis vacca'#2#5'un fromage anglais '#133' p'#131'te persill'#130'e, cr'#130'meux et au go'#150't prononc'#130', id'#130'al en plateau ou sauce.'#2'P'#1'Stracchino affin'#130#2'Aged Stracchino'#2'Stracchino madurado'#2'Lactis vacca'#2#5'u',
    'n fromage italien '#133' p'#131'te molle, l'#130'g'#138'rement affin'#130', au go'#150't doux et cr'#130'meux, parfait sur pain ou pizza.'#2'P'#1'Substitut d''oeuf'#2'Egg substitute'#2'Sustituto de huevo'#2'-'#2#5'un produit v'#130'g'#130'tal ou chimique utilis'#130' pour remplacer les oufs dans les pr'#130'parations culinaires',
    ' et p'#131'tisseries.'#2'H'#1'Sucre cristallis'#130#2'Granulated sugar'#2'Az'#163'car cristal'#2'Saccharum spp.'#2#5'un sucre raffin'#130' en cristaux fins, utilis'#130' pour sucrer et aromatiser desserts, p'#131'tisseries et boissons.'#2'H'#1'Sucre cristallis'#130' brun'#2'Brown granulated sugar'#2'Az'#163'car moreno cri',
    'stalizado'#2'Saccharum spp.'#2#5'un sucre cristallis'#130' contenant m'#130'lasse, utilis'#130' pour sucrer et aromatiser desserts, p'#131'tisseries et sauces.'#2'H'#1'Sucre d'''#130'rable cristallis'#130#2'Maple sugar'#2'Az'#163'car de arce cristalizado'#2'Acer saccharum'#2#5'un sucre obtenu par cristallisation ',
    'du sirop d'''#130'rable, utilis'#130' pour sucrer et parfumer desserts et p'#131'tisseries.'#2'H'#1'Sucre de m'#130'lasse'#2'Molasses sugar'#2'Az'#163'car de melaza'#2'-'#2#5'un sucre contenant une forte proportion de m'#130'lasse, utilis'#130' pour sucrer et parfumer p'#131'tisseries, sauces et desserts.'#2'H'#1'Sucre',
    ' en morceaux'#2'Sugar cubes'#2'Az'#163'car en cubos'#2'Saccharum spp.'#2#5'un sucre raffin'#130' compact'#130' en petits cubes, utilis'#130' pour sucrer boissons, caf'#130's et th'#130's.'#2'H'#1'Sucre en poudre'#2'Powdered sugar'#2'Az'#163'car en polvo'#2'Saccharum spp.'#2#5'un sucre finement moulu, utilis'#130' pour saupou',
    'drer, sucrer et d'#130'corer p'#131'tisseries et desserts.'#2'H'#1'Sucre glace'#2'Icing sugar / Confectioners'' sugar'#2'Az'#163'car glas / az'#163'car impalpable'#2'Saccharum spp.'#2#5'un sucre tr'#138's finement moulu, souvent additionn'#130' d''amidon, utilis'#130' pour gla'#135'ages, d'#130'corations et p'#131'tisseries',
    '.'#2'H'#1'Sucre roux (cassonade)'#2'Brown sugar'#2'Az'#163'car moreno / mascabado'#2'Saccharum spp.'#2#5'un sucre cristallis'#130' brun contenant de la m'#130'lasse, utilis'#130' pour sucrer et parfumer desserts et p'#131'tisseries.'#2'H'#1'Sucre roux en morceaux'#2'Brown sugar cubes'#2'Az'#163'car moreno en cubos',
    #2'Saccharum spp.'#2#5'un sucre brun compact'#130' en morceaux, utilis'#130' pour sucrer boissons et certaines pr'#130'parations culinaires.'#2'H'#1'Sugrane'#2'Sugarcane'#2'Ca'#164'a de az'#163'car'#2'Saccharum officinarum'#2#5'une tige sucr'#130'e riche en jus, utilis'#130'e pour obtenir du sucre ou des boissons',
    '.'#2'A'#1'Sumac'#2'Sumac'#2'Sumac'#2'Rhus coriaria'#2#5'une '#130'pice obtenue '#133' partir de baies s'#130'ch'#130'es, utilis'#130'e pour apporter une saveur acidul'#130'e aux plats et salades.'#2'B'#1'Sunberry'#2'Sunberry'#2'Baya sunberry'#2'Solanum nigrum'#2#5'un petit fruit noir comestible, utilis'#130' frais ou pour les',
    ' confitures.'#2'A'#1'Sureau'#2'Elderberry'#2'Sa'#163'co'#2'Sambucus nigra'#2#5'un fruit ou fleur aromatique utilis'#130' pour infusions, sirops, confitures et desserts avec un go'#150't sucr'#130' et l'#130'g'#138'rement floral.'#2'B'#1'Tahini'#2'Tahini'#2'Tahini / pasta de s'#130'samo'#2'Sesamum indicum'#2#5'une p'#131'te de grai',
    'nes de s'#130'same broy'#130'es, utilis'#130'e pour sauces, tartinades et pr'#130'parations orientales.'#2'H'#1'Taleggio'#2'Taleggio cheese'#2'Queso Taleggio'#2'Lactis vacca'#2#5'un fromage italien '#133' p'#131'te molle, cro'#150'te lav'#130'e, au go'#150't fruit'#130' et cr'#130'meux, fond bien '#133' la cuisson.'#2'P'#1'Tamarillo'#2'Tama',
    'rillo'#2'Tomate arbol'#2'Solanum betaceum'#2#5'un fruit ovale au go'#150't acidul'#130', consomm'#130' frais, en sauce ou en chutney.'#2'A'#1'Tamarin'#2'Tamarind'#2'Tamarindo'#2'Tamarindus indica'#2#5'un fruit '#133' pulpe acidul'#130'e utilis'#130' pour parfumer sauces, chutneys, boissons et plats exotiques.'#2'B'#1,
    'Tangelo'#2'Tangelo'#2'Tangelo'#2'Citrus '#158' tangelo'#2#5'un agrume hybride juteux et sucr'#130', parfait pour jus ou consommation directe.'#2'A'#1'Tangelo Ugli'#2'Ugli tangelo'#2'Tangelo Ugli'#2'Citrus '#158' tangelo'#2#5'un agrume hybride '#133' peau rugueuse et chair sucr'#130'e, utilis'#130' frais ou en jus.'#2,
    'A'#1'Tapenade'#2'Tapenade'#2'Tapenade'#2'Olea europaea / Capparis'#2#5'une pur'#130'e d''olives, c'#131'pres et anchois, utilis'#130'e comme condiment ou tartinade m'#130'diterran'#130'enne.'#2'H'#1'Taro'#2'Taro'#2'Taro'#2'Colocasia esculenta'#2#5'un tubercule f'#130'culent, utilis'#130' bouilli, en pur'#130'e ou frit dans diver',
    'ses cuisines tropicales.'#2'A'#1'Tarrawingee '#133' cro'#150'te lav'#130'e'#2'Tarrawingee washed-rind cheese'#2'Queso Tarrawingee de corteza lavada'#2'Lactis vacca'#2#5'un fromage australien '#133' p'#131'te semi-ferme et cro'#150'te lav'#130'e, au go'#150't aromatique et l'#130'g'#138'rement piquant.'#2'P'#1'Taxo'#2'Taxo'#2'Taxo'#2'Pas',
    'siflora tarminiana'#2#5'un fruit de la passion au go'#150't acidul'#130', consomm'#130' frais ou en jus.'#2'A'#1'Tayberry'#2'Tayberry'#2'Mora Tayberry'#2'Rubus fruticosus '#158' Rubus idaeus'#2#5'une baie rouge fonc'#130' sucr'#130'e et acidul'#130'e, id'#130'ale pour confitures et desserts.'#2'A'#1'Teifi'#2'Teifi cheese'#2'Que',
    'so Teifi'#2'Lactis vacca'#2#5'un fromage gallois '#133' p'#131'te ferme et go'#150't doux, souvent utilis'#130' sur plateau ou en cuisine.'#2'P'#1'Tentation'#2'Tentation apple'#2'Manzana Tentaci'#162'n'#2'Malus domestica'#2#5'une pomme juteuse et sucr'#130'e, parfaite pour les collations et les salades de fru',
    'its.'#2'A'#1'Tetilla (AOC)'#2'Tetilla cheese (PDO)'#2'Queso Tetilla (DOP)'#2'Lactis vacca'#2#5'un fromage espagnol prot'#130'g'#130' AOC '#133' p'#131'te molle, de forme conique, au go'#150't cr'#130'meux et l'#130'g'#138'rement acidul'#130'.'#2'P'#1'Thym'#2'Thyme'#2'Tomillo'#2'Thymus vulgaris'#2#5'une plante aromatique aux petites feu',
    'illes intenses et parfum'#130'es, indispensable dans les marinades, les bouillons et les m'#130'langes d''herbes comme le bouquet garni.'#2'B'#1'Tilsit'#2'Tilsit cheese'#2'Queso Tilsit'#2'Lactis vacca'#2#5'un fromage allemand '#133' p'#131'te semi-ferme, au go'#150't doux et l'#130'g'#138'rement piquant, id'#130,
    'al en tranches ou fondu.'#2'P'#1'Tomate'#2'Tomato'#2'Tomate'#2'Solanum lycopersicum'#2#5'un fruit rouge ou jaune, souvent utilis'#130' cru, cuit ou en sauce.'#2'A'#1'Tomate cerise'#2'Cherry tomato'#2'Tomate cherry'#2'Solanum lycopersicum'#2#5'une petite tomate sucr'#130'e, id'#130'ale pour salades, ap'#130'riti',
    'fs et garnitures.'#2'A'#1'Tomate coeur de boeuf'#2'Beefsteak tomato'#2'Tomate coraz'#162'n de buey'#2'Solanum lycopersicum'#2#5'une tomate charnue et savoureuse, parfaite pour trancher ou cuisiner.'#2'A'#1'Tomate en grappe'#2'Cluster tomato'#2'Tomate en racimo'#2'Solanum lycopersicum'#2#5'un grou',
    'pe de tomates attach'#130'es '#133' la m'#136'me tige, utilis'#130'es fra'#140'ches ou en sauce.'#2'A'#1'Tomate hydroponique'#2'Hydroponic tomato'#2'Tomate hidrop'#162'nica'#2'Lycopersicon esculentum'#2#5'une tomate cultiv'#130'e sans sol, offrant une chair ferme et savoureuse.'#2'A'#1'Tomate olivette (Roma)'#2'Roma',
    ' tomato'#2'Tomate Roma'#2'Solanum lycopersicum'#2#5'une tomate allong'#130'e, id'#130'ale pour les sauces et les conserves.'#2'A'#1'Tomate piriforme jaune'#2'Yellow pear tomato'#2'Tomate pera amarilla'#2'Solanum lycopersicum'#2#5'une petite tomate jaune en forme de poire, douce et juteuse.'#2'A'#1,
    'Tomate ronde'#2'Round tomato'#2'Tomate redonda'#2'Solanum lycopersicum'#2#5'une tomate classique, polyvalente pour la cuisson et la consommation crue.'#2'A'#1'Tomate s'#130'ch'#130'e'#2'Sun-dried tomato'#2'Tomate seca'#2'Solanum lycopersicum'#2#5'une tomate d'#130'shydrat'#130'e, utilis'#130'e pour ajouter une',
    ' saveur intense aux plats.'#2'A'#1'Tomme'#2'Tomme cheese'#2'Queso Tomme'#2'Lactis vacca'#2#5'un fromage fran'#135'ais '#133' p'#131'te semi-ferme, fabriqu'#130' '#133' partir de lait de vache, brebis ou ch'#138'vre, au go'#150't doux et rustique.'#2'P'#1'Tomme de Savoie'#2'Tomme de Savoie cheese'#2'Queso Tomme de Saboy',
    'a'#2'Lactis vacca'#2#5'un fromage fran'#135'ais de Savoie '#133' p'#131'te semi-ferme, l'#130'g'#138'rement fruit'#130' et cr'#130'meux, parfait sur plateau ou gratins.'#2'P'#1'Tommy Atkins'#2'Tommy Atkins mango'#2'Mango Tommy Atkins'#2'Mangifera indica'#2#5'une mangue sucr'#130'e et ferme, id'#130'ale pour la consommation ',
    'fra'#140'che ou en salade.'#2'A'#1'Tong ho'#2'Tong ho'#2'Tong ho'#2'Glebionis coronaria'#2#5'une verdure aux feuilles l'#130'g'#138'rement am'#138'res, utilis'#130'e dans les plats saut'#130's ou en salade.'#2'A'#1'Toor'#2'Toor dal'#2'Toor'#2'Cajanus cajan'#2#5'un haricot indien riche en prot'#130'ines, utilis'#130' surtout dans l',
    'es dal et soupes.'#2'A'#1'Top Paddock lav'#130' au vin'#2'Top Paddock wine-washed cheese'#2'Queso Top Paddock lavado en vino'#2'Lactis vacca'#2#5'un fromage australien '#133' p'#131'te semi-ferme, lav'#130' au vin, offrant un go'#150't aromatique et complexe.'#2'P'#1'Top Paddock '#133' cro'#150'te lav'#130'e'#2'Top Paddo',
    'ck washed-rind cheese'#2'Queso Top Paddock de corteza lavada'#2'Lactis vacca'#2#5'un fromage australien '#133' p'#131'te semi-ferme, cro'#150'te lav'#130'e, au go'#150't riche et l'#130'g'#138'rement piquant.'#2'P'#1'Topinambour'#2'Jerusalem artichoke'#2'Topinambo'#2'Helianthus tuberosus'#2#5'un tubercule comestible ',
    'au go'#150't l'#130'g'#138'rement sucr'#130', souvent utilis'#130' en pur'#130'e ou r'#147'ti.'#2'A'#1'Tragedy'#2'Tragedy apple'#2'Manzana Tragedy'#2'Malus domestica'#2#5'une vari'#130't'#130' de pomme consomm'#130'e crue ou cuite en desserts.'#2'A'#1'Trompette-de-la-mort'#2'Black trumpet'#2'Trompeta negra'#2'Craterellus cornucopioides'#2,
    #5'un champignon noir au go'#150't fum'#130', id'#130'al pour sauces et risottos.'#2'A'#1'Truffe'#2'Truffle'#2'Trufa'#2'Tuber spp.'#2#5'un champignon souterrain tr'#138's aromatique, utilis'#130' comme condiment ou garniture fine.'#2'A'#1'Truffe de chine'#2'Chinese truffle'#2'Trufa china'#2'Tuber indicum'#2#5'un champ',
    'ignon proche de la truffe europ'#130'enne, utilis'#130' pour ses ar'#147'mes.'#2'A'#1'Tr'#130'vise'#2'Radicchio'#2'Radicchio'#2'Cichorium intybus'#2#5'une vari'#130't'#130' de chicor'#130'e rouge, l'#130'g'#138'rement am'#138're, utilis'#130'e en salade ou grill'#130'e.'#2'A'#1'Tr'#130'vise'#2'Radicchio'#2'Radicchio'#2'Cichorium intybus'#2#5'une chicor'#130'e ',
    'rouge '#133' feuilles serr'#130'es, id'#130'ale pour salades et plats cuits.'#2'A'#1'Urad blanc'#2'White urad bean'#2'Frijol urad blanco'#2'Vigna mungo'#2#5'un haricot indien riche en prot'#130'ines, utilis'#130' pour dal et p'#131'te ferment'#130'e.'#2'A'#1'Urad noir'#2'Black urad bean'#2'Frijol urad negro'#2'Vigna mungo',
    #2#5'un haricot noir indien, souvent utilis'#130' dans les plats traditionnels et fermentations.'#2'A'#1'Vacherin Mont d''Or'#2'Vacherin Mont d''Or cheese'#2'Queso Vacherin Mont d''Or'#2'Lactis vacca'#2#5'un fromage fran'#135'ais '#133' p'#131'te molle et fondante, envelopp'#130' de bois d'''#130'pic'#130'a, parfa',
    'it '#133' racler chaud.'#2'P'#1'Vanille'#2'Vanilla'#2'Vainilla'#2'Vanilla planifolia'#2#5'une gousse aromatique provenant d''orchid'#130'es, utilis'#130'e pour parfumer desserts, p'#131'tisseries, glaces et boissons avec une saveur douce et chaleureuse.'#2'B'#1'Vergeoise brune'#2'Brown sugar syrup / So',
    'ft brown sugar'#2'Az'#163'car moreno blando'#2'Saccharum spp.'#2#5'un sucre brun fin et humide, utilis'#130' pour sucrer et parfumer desserts et p'#131'tisseries.'#2'H'#1'Verjus'#2'Verjuice'#2'Verjus'#2'-'#2#5'un jus acide de raisin non m'#150'r, utilis'#130' pour assaisonner sauces, vinaigrettes et marinad',
    'es.'#2'H'#1'Vermicelles arc-en-ciel'#2'Rainbow sprinkles'#2'Confites de colores'#2'-'#2#5'constitu'#130' de petits vermicelles sucr'#130's multicolores, utilis'#130's pour d'#130'corer g'#131'teaux et desserts.'#2'H'#1'Vermicelles cacaot'#130's'#2'Cocoa sprinkles'#2'Confites de cacao'#2'-'#2#5'constitu'#130' de petits vermice',
    'lles sucr'#130's au cacao, utilis'#130's pour d'#130'corer g'#131'teaux, desserts et p'#131'tisseries.'#2'H'#1'Verveine odorante'#2'Lemon verbena'#2'Verbena de olor'#2'Aloysia triphylla'#2#5'une herbe aromatique aux feuilles parfum'#130'es et citronn'#130'es, utilis'#130'e pour parfumer infusions, desserts, sauc',
    'es et certaines pr'#130'parations culinaires.'#2'B'#1'Victoria'#2'Victoria apple'#2'Manzana Victoria'#2'Malus domestica'#2#5'une pomme sucr'#130'e et juteuse, consomm'#130'e crue ou cuite en p'#131'tisserie.'#2'A'#1'Vinaigre aromatis'#130#2'Flavored vinegar'#2'Vinagre aromatizado'#2'-'#2#5'un vinaigre auquel ont '#130,
    't'#130' ajout'#130's herbes, fruits ou '#130'pices, utilis'#130' pour assaisonner salades et plats.'#2'H'#1'Vinaigre balsamique'#2'Balsamic vinegar'#2'Vinagre bals'#160'mico'#2'-'#2#5'un vinaigre italien vieilli, sucr'#130' et acidul'#130', utilis'#130' pour assaisonner salades, l'#130'gumes et sauces.'#2'H'#1'Vinaigre d''a',
    'lcool'#2'Distilled vinegar'#2'Vinagre de alcohol'#2'-'#2#5'un vinaigre obtenu par fermentation d''alcool, utilis'#130' pour assaisonner et conserver aliments.'#2'H'#1'Vinaigre de cidre'#2'Apple cider vinegar'#2'Vinagre de sidra'#2'-'#2#5'un vinaigre obtenu '#133' partir de cidre de pomme, utilis'#130,
    ' pour assaisonner salades, sauces et marinades.'#2'H'#1'Vinaigre de framboise'#2'Raspberry vinegar'#2'Vinagre de frambuesa'#2'-'#2#5'un vinaigre aromatis'#130' '#133' la framboise, utilis'#130' pour vinaigrettes, sauces et marinades.'#2'H'#1'Vinaigre de malt'#2'Malt vinegar'#2'Vinagre de malta'#2'-'#2#5'un',
    ' vinaigre produit '#133' partir d''orge malt'#130'e, utilis'#130' pour assaisonner plats et conserves.'#2'H'#1'Vinaigre de vin'#2'Wine vinegar'#2'Vinagre de vino'#2'-'#2#5'un vinaigre obtenu par fermentation de vin, utilis'#130' pour sauces, marinades et conserves.'#2'H'#1'Vinaigre de x'#130'r'#138's'#2'Sherry v',
    'inegar'#2'Vinagre de jerez'#2'-'#2#5'un vinaigre espagnol vieilli '#133' base de x'#130'r'#138's, utilis'#130' pour assaisonner salades et plats cuisin'#130's.'#2'H'#1'Violettes cristallis'#130'es'#2'Candied violets'#2'Violetas cristalizadas'#2'Viola spp.'#2#5'constitu'#130' de fleurs de violette recouvertes de sucre',
    ' cristallis'#130', utilis'#130'es pour d'#130'corer desserts et p'#131'tisseries.'#2'H'#1'Waldo'#2'Waldo apple'#2'Manzana Waldo'#2'Malus domestica'#2#5'une pomme croquante et l'#130'g'#138'rement acidul'#130'e, utilis'#130'e en dessert ou salades.'#2'A'#1'Walthamcross'#2'Waltham Cross apple'#2'Manzana Walthamcross'#2'Malus dom',
    'estica'#2#5'une pomme polyvalente, id'#130'ale pour compotes et cuisson.'#2'A'#1'Wasabi'#2'Wasabi'#2'Wasabi'#2'Wasabia japonica'#2#5'une racine piquante de la famille des crucif'#138'res, utilis'#130'e r'#131'p'#130'e pour relever sushis, sauces et plats japonais avec une saveur forte et piquante.'#2'B'#1'W',
    'atsonia (fromage)'#2'Watsonia cheese'#2'Queso Watsonia'#2'Lactis vacca'#2#5'un fromage australien '#133' p'#131'te ferme, au go'#150't doux et l'#130'g'#138'rement fruit'#130', utilis'#130' en tranches ou plateau.'#2'P'#1'Wensleydale'#2'Wensleydale cheese'#2'Queso Wensleydale'#2'Lactis vacca'#2#5'un fromage anglais '#133' p'#131,
    'te ferme, au go'#150't l'#130'g'#138'rement acidul'#130', souvent associ'#130' aux fruits secs.'#2'P'#1'Wigmore'#2'Wigmore cheese'#2'Queso Wigmore'#2'Lactis caprinus'#2#5'un fromage anglais de ch'#138'vre '#133' p'#131'te molle, cro'#150'te fleurie, au go'#150't d'#130'licat et cr'#130'meux.'#2'P'#1'Williams'#2'Williams pear'#2'Pera Williams'#2'P',
    'yrus communis'#2#5'une poire juteuse et sucr'#130'e, souvent utilis'#130'e crue, en compote ou en poires au vin.'#2'A'#1'Yaourt aromatis'#130#2'Flavored yogurt'#2'Yogur aromatizado'#2'Lactis vacca recens'#2#5'un yaourt enrichi en ar'#147'mes ou fruits, doux et cr'#130'meux, utilis'#130' comme dessert ou ',
    'collation.'#2'P'#1'Yaourt nature'#2'Plain yogurt'#2'Yogur natural'#2'Lactis vacca recens'#2#5'un yaourt classique non sucr'#130', '#133' texture cr'#130'meuse et go'#150't l'#130'g'#138'rement acidul'#130'.'#2'P'#1'Yaourt '#133' boire'#2'Drinking yogurt'#2'Yogur bebible'#2'Lactis vacca recens'#2#5'un yaourt liquide pr'#136't '#133' boire, r',
    'afra'#140'chissant et l'#130'g'#138'rement acidul'#130'.'#2'P'#1'Yuulong Lavender'#2'Yuulong Lavender cheese'#2'Queso Yuulong Lavender'#2'Lactis vacca'#2#5'un fromage australien '#133' p'#131'te ferme aromatis'#130' '#133' la lavande, offrant une saveur florale unique.'#2'P'#1'Za-Atar'#2'Za''atar'#2'Za''atar'#2'-'#2#5'un m'#130'lange d'''#130,
    'pices du Moyen-Orient '#133' base de thym, sumac et s'#130'same, utilis'#130' pour assaisonner pains, viandes et l'#130'gumes.'#2'B'#1'Zamora'#2'Zamora cheese'#2'Queso Zamora'#2'Lactis ovium'#2#5'un fromage espagnol '#133' p'#131'te ferme de brebis, au go'#150't cors'#130' et l'#130'g'#138'rement sal'#130', typique de la r'#130'gio',
    'n de Zamora.'#2'P'#1);
  NDOC = 9;
  DocOff : Array[0..NDOC] Of LongInt = (0, 2284, 5357, 6938, 9407, 15552, 22113, 27602, 32636, 35630);
  NING = 946;
  IngOff : Array[0..NING] Of LongInt = (
    35630, 35776, 35957, 36165, 36326, 36495, 36647, 36818, 36942, 37124, 37319, 37527,
    37726, 37907, 38099, 38306, 38474, 38617, 38856, 39032, 39170, 39330, 39528, 39736,
    39931, 40090, 40300, 40456, 40607, 40737, 40956, 41114, 41272, 41428, 41620, 41800,
    41981, 42165, 42340, 42513, 42718, 42893, 43035, 43221, 43399, 43560, 43734, 43897,
    44077, 44275, 44466, 44664, 44844, 44997, 45173, 45337, 45513, 45661, 45858, 46019,
    46189, 46393, 46566, 46716, 46907, 47094, 47250, 47425, 47590, 47738, 47911, 48094,
    48244, 48405, 48573, 48777, 48936, 49082, 49233, 49406, 49589, 49820, 50010, 50169,
    50342, 50512, 50733, 50900, 51111, 51296, 51445, 51595, 51764, 51943, 52158, 52350,
    52524, 52702, 52875, 53046, 53237, 53421, 53561, 53706, 53861, 54052, 54218, 54387,
    54539, 54689, 54865, 55048, 55198, 55337, 55494, 55657, 55852, 56024, 56262, 56424,
    56639, 56764, 56928, 57105, 57305, 57502, 57658, 57840, 58051, 58210, 58389, 58562,
    58761, 58960, 59090, 59285, 59447, 59605, 59760, 59957, 60120, 60288, 60444, 60609,
    60745, 60907, 61094, 61266, 61424, 61594, 61748, 61923, 62075, 62235, 62401, 62553,
    62702, 62870, 63045, 63195, 63371, 63563, 63816, 63941, 64106, 64253, 64406, 64569,
    64764, 64911, 65072, 65252, 65438, 65568, 65737, 65899, 66047, 66173, 66339, 66487,
    66640, 66815, 66992, 67164, 67337, 67506, 67685, 67847, 68000, 68143, 68361, 68515,
    68651, 68821, 69006, 69205, 69322, 69462, 69630, 69788, 69951, 70112, 70243, 70434,
    70633, 70782, 70933, 71109, 71246, 71460, 71596, 71766, 71936, 72087, 72242, 72433,
    72633, 72832, 73013, 73234, 73413, 73575, 73731, 73870, 74031, 74223, 74375, 74564,
    74710, 74870, 75048, 75210, 75356, 75503, 75660, 75830, 76018, 76206, 76388, 76559,
    76707, 76907, 77082, 77226, 77362, 77522, 77715, 77853, 78016, 78218, 78386, 78569,
    78720, 78897, 79060, 79296, 79455, 79612, 79748, 79906, 80066, 80211, 80356, 80569,
    80752, 80906, 81080, 81273, 81454, 81586, 81772, 81946, 82134, 82315, 82500, 82680,
    82874, 82997, 83140, 83304, 83430, 83587, 83751, 83897, 84058, 84225, 84418, 84576,
    84741, 84910, 85073, 85245, 85399, 85581, 85745, 85935, 86130, 86262, 86403, 86579,
    86793, 86941, 87111, 87258, 87389, 87527, 87689, 87818, 87971, 88167, 88296, 88456,
    88617, 88771, 88934, 89125, 89336, 89463, 89633, 89814, 90012, 90175, 90310, 90450,
    90639, 90797, 90971, 91143, 91312, 91478, 91650, 91849, 91994, 92169, 92312, 92425,
    92574, 92714, 92872, 93034, 93190, 93351, 93506, 93660, 93845, 94005, 94171, 94346,
    94503, 94654, 94808, 94999, 95164, 95357, 95518, 95669, 95816, 95967, 96156, 96315,
    96461, 96615, 96759, 96945, 97087, 97239, 97404, 97561, 97718, 97879, 98030, 98172,
    98360, 98546, 98721, 98893, 99067, 99225, 99399, 99530, 99687, 99854, 100016, 100141,
    100316, 100476, 100625, 100794, 100986, 101157, 101349, 101542, 101707, 101884, 102101, 102281,
    102425, 102595, 102771, 102971, 103133, 103351, 103509, 103691, 103866, 104025, 104194, 104399,
    104553, 104730, 104923, 105112, 105285, 105472, 105639, 105782, 106014, 106191, 106330, 106438,
    106634, 106769, 106920, 107062, 107224, 107383, 107528, 107676, 107814, 108001, 108149, 108281,
    108408, 108565, 108669, 108819, 108971, 109131, 109299, 109471, 109627, 109783, 109958, 110146,
    110350, 110547, 110699, 110846, 111052, 111196, 111308, 111456, 111609, 111778, 111959, 112100,
    112276, 112459, 112638, 112832, 112999, 113172, 113289, 113477, 113631, 113806, 114004, 114194,
    114353, 114552, 114698, 114865, 115036, 115214, 115354, 115501, 115672, 115813, 115967, 116109,
    116274, 116398, 116538, 116739, 116912, 117062, 117199, 117366, 117525, 117680, 117808, 117968,
    118165, 118315, 118481, 118670, 118799, 118943, 119074, 119231, 119386, 119531, 119728, 119917,
    120118, 120296, 120498, 120650, 120810, 120985, 121159, 121359, 121529, 121710, 121874, 121996,
    122157, 122313, 122477, 122642, 122754, 122884, 123041, 123156, 123317, 123462, 123638, 123783,
    123955, 124123, 124324, 124500, 124662, 124845, 125031, 125221, 125380, 125568, 125725, 125853,
    126005, 126190, 126327, 126526, 126672, 126832, 126973, 127127, 127282, 127445, 127646, 127831,
    127967, 128122, 128273, 128446, 128600, 128762, 128919, 129102, 129276, 129485, 129638, 129828,
    129975, 130127, 130287, 130429, 130620, 130829, 131012, 131150, 131321, 131494, 131646, 131841,
    131968, 132114, 132249, 132373, 132486, 132643, 132814, 132978, 133125, 133272, 133433, 133584,
    133738, 133914, 134045, 134229, 134391, 134537, 134709, 134885, 135044, 135201, 135355, 135498,
    135693, 135884, 136045, 136190, 136332, 136449, 136610, 136755, 136902, 137054, 137227, 137411,
    137556, 137735, 137897, 138075, 138226, 138378, 138558, 138762, 138981, 139163, 139358, 139546,
    139737, 139915, 140036, 140146, 140272, 140415, 140542, 140664, 140795, 140911, 141047, 141226,
    141412, 141597, 141792, 141906, 142034, 142165, 142372, 142553, 142715, 142859, 143039, 143186,
    143321, 143441, 143555, 143717, 143830, 143959, 144092, 144242, 144394, 144506, 144646, 144777,
    144902, 145066, 145226, 145356, 145472, 145689, 145907, 146051, 146250, 146375, 146540, 146675,
    146819, 146960, 147101, 147234, 147391, 147564, 147706, 147839, 147967, 148132, 148255, 148433,
    148581, 148758, 148896, 149042, 149188, 149330, 149479, 149673, 149831, 150013, 150198, 150336,
    150505, 150671, 150832, 151000, 151164, 151318, 151460, 151562, 151686, 151835, 151989, 152099,
    152248, 152397, 152555, 152719, 152882, 153028, 153179, 153344, 153544, 153742, 153881, 154068,
    154202, 154354, 154496, 154633, 154780, 154915, 155028, 155155, 155293, 155401, 155537, 155666,
    155811, 155958, 156098, 156233, 156370, 156531, 156680, 156842, 156947, 157103, 157233, 157388,
    157556, 157733, 157923, 158124, 158259, 158435, 158600, 158775, 158903, 159064, 159198, 159408,
    159585, 159783, 159909, 160082, 160221, 160373, 160483, 160654, 160806, 160976, 161092, 161268,
    161428, 161573, 161721, 161878, 162035, 162162, 162322, 162455, 162647, 162803, 162985, 163115,
    163277, 163426, 163637, 163796, 163971, 164095, 164245, 164400, 164601, 164769, 164900, 165100,
    165247, 165386, 165590, 165757, 165901, 166086, 166264, 166408, 166571, 166758, 166940, 167122,
    167276, 167407, 167570, 167720, 167869, 168035, 168166, 168282, 168416, 168589, 168754, 168959,
    169137, 169316, 169467, 169635, 169825, 169965, 170095, 170245, 170408, 170575, 170745, 170910,
    171073, 171232, 171392, 171597, 171749, 171895, 172040, 172187, 172312, 172475, 172637, 172815,
    172977, 173139, 173303, 173451, 173630, 173764, 173945, 174112, 174291, 174467, 174641, 174812,
    174968, 175181, 175364, 175511, 175665, 175804, 175936, 176061, 176207, 176381, 176549, 176721,
    176919, 177116, 177287, 177439, 177597, 177804, 177991, 178176, 178312, 178457, 178577, 178744,
    178902, 179056, 179181, 179324, 179445, 179580, 179729, 179859, 180068, 180174, 180318, 180454,
    180601, 180775, 180976, 181129, 181238, 181376, 181532, 181684, 181837, 181970, 182118, 182258,
    182401, 182567, 182755, 182904, 183040, 183154, 183352, 183554, 183704, 183819, 183963, 184083,
    184215, 184344, 184468, 184603, 184749, 184933, 185128, 185306, 185426, 185589, 185754, 185971,
    186099, 186264, 186424, 186578, 186740, 186892, 187033, 187172, 187325, 187516, 187643, 187772,
    187959, 188128, 188287, 188430, 188569, 188735, 188877, 189015, 189189, 189339, 189499);
  NIMG = 29;
  ImgW : Array[0..NIMG - 1] Of LongInt = (96, 96, 96, 96, 96, 96, 96, 96, 96, 96, 96, 96, 96, 96, 96, 96, 96, 96, 96, 96, 96, 72, 72, 72, 72, 72, 72, 72, 72);
  ImgH : Array[0..NIMG - 1] Of LongInt = (72, 72, 72, 72, 72, 72, 72, 72, 72, 72, 72, 72, 72, 72, 72, 72, 72, 72, 72, 72, 128, 96, 96, 96, 96, 96, 96, 96, 96);
  ImgOff : Array[0..NIMG] Of LongInt = (0, 6912, 13824, 20736, 27648, 34560, 41472, 48384, 55296, 62208, 69120, 76032, 82944, 89856, 96768, 103680, 110592, 117504, 124416, 131328, 138240, 150528, 157440, 164352, 171264, 178176, 185088, 192000, 198912, 205824);
  NPAL = 92;
  PalRgb : Array[0..NPAL - 1] Of LongInt = (
    $FFFFFF, $F9F6D9, $EAF5F7, $E7EAE5, $D5E4EF, $DCDCD8, $ECE5CA, $F1E2AA, $DFD6C1, $DBCDAC,
    $EACF8C, $EABF6A, $CAD3DB, $CFCCC5, $BCC3C9, $D2C099, $C7C0B0, $D4B883, $BCB3A1, $B2B4B8,
    $D0B06A, $C4A579, $D9A452, $BFAE8C, $BE9E60, $A5A7A9, $AEA494, $A69987, $B29F7B, $AE936E,
    $F08F2F, $C68C47, $B38A59, $9A8D7C, $B39D3B, $E8701F, $BF7A31, $AB7A47, $A86C36, $969898,
    $81898D, $A08A68, $959049, $9D7E59, $878179, $907D68, $917442, $7E7364, $6A757A, $8B7254,
    $99664C, $968124, $976236, $776854, $7A7331, $5E615F, $C85812, $AB6322, $99572A, $8C552E,
    $8B573E, $965716, $8B4C23, $7F6342, $6B5D49, $6C5336, $72621C, $7F4F31, $7E4625, $A44317,
    $884417, $793E1C, $8E320A, $7B390E, $6C3F24, $6B3416, $6E2506, $5A5248, $5C4F18, $5B4632,
    $573421, $434744, $463B2F, $493B11, $383028, $5A2910, $3A270D, $4F1A05, $350E03, $29231E,
    $1F160B, $0B0504);
  PXLEN = 205824;
  NPXP = 811;
  PXP : Array[0..NPXP - 1] Of String[255] = (
    '~p6Rdkll\\e\bpqusuwuqspnnnBtw`]`>Nkt~J6ALLS``miffDDAdBVpVa|qppnbp`abbabb`dplihixxMuyypappqpqupp;P08;65CccGUFkwpqspquuuqnnVHpqdOdNRddd22>LFLSShiffDD6SMPVPapbppppnNVbVpbbpppmmmxm8"R~|qqqsquuqpqN86AL959CWTOWoyuqquuqqzunqXBnvb`e`Rkdc0+6LALLSdmff6SYSIXaPqpnpq',
    'apqV<RN]npbkpqxxd3*+"v~qzqpuxzzwnB>69CC95KTOTWOkwuqsnuqqsnupMVqk`dbdkke2@0AJASdvmfY>YYSX]XpypqqsqzuVNBNdV]bbpkxd=272#)~yy|wuyuffd:>>9O59KTOWKOWcoyuquvuupXnnXPukbbd`dtd228SLSddhmffSYSnpQq|zkuqyzvnXSnqpR3]VSa]N6660* B~~~y|yfD76B>JAc5CKTTWcWotot|yuuqqsnnM]u',
    'wqpkbqOwk26>]]deUGiffYS]uqszyquxuynpVnqxqkN1RVSPSL66600)#1#IrxiiY@6M>>J92KTOOOWccootow|ysqpa]snysqtpwwav~A6S]bdkkwiifY]uqquyqzxzqpnnMnysbd<.Nlk]SA966660)&./]iifY6]~>JJKKOKccTOTWCcttow|yupXPXxuwswu||~|~q>N`dbbt~lffkqquuyzyzxsnpquXz|q]]<)NSbkR>A66668)*<]mm',
    'ifY6zy<>J9=CKTWoWTTKcotttw|yyknquuwwttwwy||~]Rbdbcqwmfiunqquyuyzquusnqn|yp]e>%<VddS>66@600)3lmmiffYDzn>J=9KKOKccWTWTTooototzzxuzxutzw||wzwwz|y|tttRolivkkquxzuyynupqXnq~u]`eN;B]qbS9@666306AmxmiffSDkuJJKKOKTWTcTWTTCKWWWrWorsuu||~~||yywyyy~||wtwW`vlxksquyzu',
    'yzqrnnsqn|uS]`><SqkbA6@86606*SlmmifASY>f9=KTWWTWWTKWTKCCKKWrttt|tw|waz~~y|zuzqytw|tobOpvqkqzyzxuyypyqrnnq|q`O`>Npkb`A66066266SmmiiSSYYY]KKKWWTOTTWccTKKKWKooWt|WBo~p"1Mnyyyuvtttow|ocWLqxqqzyysuzwuqsu]IxzqbSSRVkdbS>6@6860016miifAYYSezTKWWWWWWWWTcWWWooWWKK8',
    'H=KVwM-/4<syxqtooowtttc`Wbtw|yy|uyuqyXPuqXquqbbR`k``bO>6A6*606ASiifSfYD]zuWKWWWTWWTTccKTKKK=KK%831IKaH"4asyyuttooottwtttw|wwwwyabypqypqqupVVpqbbb`R`bLL66@2610SimiSYYSnuuuK>*2KKKTOKK2&"**.%01083013r::ayyxuvooocowttwowwtwtocL6=abnqqr]SN#")b``R;RqdRA6FF610f',
    'hifffSSrnquz828=KKJKA5+(!"#*-#(00*81.Kr3PpqqqqstcootwttztttttoWOL=0>aabVSM6@0 #RJ;<1=kbR>A6%66ixmi]ff]rqrnquWKWocc529820*&&%*-)*-**1KtWMaqnn]nxooctwtttttzttoKKOW=88R`bVL62(*!!3;.3<<Lb]L>*>]lxxmffSSrqnqqrq9KttcwK09922+*#!3***.)*KWzP:P]n]Xnwpcow|wttottztwo',
    'WccL969JLL=22,&! 1)%3N1<`>J>NeqSHSmm]:-HzqnsqpKoootocK+=958+&&8-%-.13WntM.:MPXSrxWc|w|tttttttzt|cWLJL926AL952@* #=33#1.1R;<;...44#4]B.%.HqqsupccoooWccK5K5850=K"#$/KnXV|P#$/:nq|pWtwtttttttot|toroWLLO=6A>56226& 1J3 %.L`>>88.#.1#.;.4%#-MQquxccoooccoWC2K9=08',
    'oI#1Ksqa4yy:;4%PyppwtttttcctoootuWnoWL`RKLA>2220+0!&=1%.JLJ>JJ13##...1#.%%/%".PNc9WotocKC52(0250Kt%"PNnv:Vq~wP:<aJWtttttocoooWoWQKWntRWLOOLOL9668*0=8#1JBLL>;600#"....###-3#"$/%>9KWKWKCK550(&=88K1&KwuxnnHXyypp`LO=KcttoocoWoWcWPVctbLL``>Kk>6808088)%3JR=803',
    '61##"#..%##%%##"%:KKKKCKKTCKc(%#=KK08Wo;MvV:-#Hpaobo>;3BtoocooKWWWKPWcWJLLK`LLL>=6=>6=61)1>J=*801##%##%#31%%$3.%"#TTcKKFTT9TC&!!0WK#;zK=MaP:./4RLNKOJ==oococcWWKWoKQccOW`ORJ8LLJL>F>LL8.=LL>8.>;*)##""""%N<%#%31%"WTKFTTC552+("!15&")WKKWpnH43BBRLKKK=KWWccWWo',
    'WKWKWKa=Pac`>=<=LL`>>LJ61#8\LA.)6=3*###%""#1<;3#%.##cTK5C599++++!&(0#&)KK=noK=:BaHNRNJ8KrKWWKWoWKcoWQWP)Vt`bL=8LJLWLA>68=*1SJJ=>88)#)*.)####;=;;31.#TccT5+C5WC+5*&&K(34WK(KoK5BH4.BbKJN|WRWWKWWKcWWoKab=8PP`RRL`L>ObOO>)8L=>&#3>6;))3.)%%# %1;>;63.%cccooK9KC+',
    '+(&"&t<1ab=&8cKWK3.BnspaobKKWWztWWWoWurW`>*;PN`OROLL>J>L=08>#1. "=L=0;03*)## .31<=<31.TTccccc92+++""BK:atWK00cWK,=InnnaPBRWaWbtnWnonnoW``R=N;8L=LRL>>>OA0>L]##811>.)%16.&#% .RB%.J>;11ccTcTWoWWC2C&KVMpw`K=0+0555WQHasNNPbWbpRPKVWVWosa`bbB>1%>>LRAJA==*1>=8%.',
    '>>=8#%3)1%#%# ;33311<B=;cCJ5KKWottW=WK<JKt=&(8=WWKKIIVun>VbaabaWPVabp8=|tbB)%.3.B=LROL>>0)J60. .=;1=10;)"#%" 13.%B1-1><<9Ko808KoK5Ko|K=K9W(!&*KtWWcrQrbB>aaRVobVVbpoW=!WWJ=8)"%;OORRLLL>>>>83*# .)#==13) %!% .4)%;1<<=B3=0&(KcWC9KKWtWKKK((8*KtoKKWrWPBJB`pbpt',
    'ptpqoWTCKKKTKJB)#JL`SLALL968>>21*"%##;=111##%%"%#"#;VLB3;.=8*&3WWKTWWWtoKWWWoc*KottWooQPNNNNa`RNayqN8*9WcTWTWKJ31R>ROLLLA>1%*==)0. ".>>=831.%#"..%-#N<;33.K68(*80KWWo||WWKWW00000KKWKK<WWNRRRNP`xyy(#%KWWTWKc931;L>>>>LL>>>)#1>303  %;=;8811%# ".3. ;;;1.%9=58',
    '**)=Wt||wcWKKrK+5C888C8KCKWTCCWtwyyy3&8WcWcWKTK018K<=8>=J>L>66.)>01) "#"3>;81#.%#"3N3#)B;%"3=605**(*W||z|cK=WcKKCC2CKKKKWcot+Cc|wqyV*<KoccoccWK8K<R8%1<=L>ALO>21680&##").1=31#%)%#)11/33.."1>9=K++8W|||twbWKKVWWKC+KKWWcooWoKKt|qyq)1WoococoKKK81K3;3..>AL>UOJ',
    'L6>83)%# 11%3*11#13;% %.;#"./.JKK0+(W~ww~oKOoLKanc55+5oocooWWWKo|wuqzqVcoWoooWKK/;1K/&;."=LLJ>LLU>A) .#&. ;3..#3;1%31#%<3%" -%982808|xwttubbb`|wwt+CCCKKWcccWCW|zwvqqy|tcWooWK8K33=<)$&1%1J==J>=>68*##))%  #11);)##.1#3B33% -%J==5*Kylvtwa`tbWptbc5TCCKK1KocWW',
    '||wqququqqoocWKKKKKHK1.)-=3JSJ=>=68080)%).#"%181.31#%1;"3B311"%4>>KB0bx_exvBp|pO>LaW5C5CKW8KtoottzwxuqxxsccoWK=KKWKK333"%1.>LL>>>SL6081).#  1B81#%.##"1-1;11%#%/8=8J=vmilyVNw|w`JObKC5C5CWWXWWQtoozzxuukooWWW83KWKK:1-)1;.3B>RJ>=>J666=*)##"#);111"###".-;;. -',
    '/1882KKxhivxBVtwbWOONK5C5+CCKK1KKKot|yskpWpoOOoK8W:--33%-1133LLLL>>>A>8868*&%# #%*;)#.3% 31;8.$%/%>88Jbyimlqy|qbObRKJCC5+,5C*800.HttopVBNttoOKcotW3-3=3.)"131;LRJ=A8>>6=06*%# "#3;1%".3#%RNB<3"-1;>=8Rpdhezy~~uOOJ9KKCC++5C(2KK80WWrVVNPPMBbbKVW|oK..W)%;.1<3<',
    'JLL>=>L>>8830*& %1)#*%#)# 1V`<BJ4.BB8=8BJ3<kyzyz|`=AKK955TCC55CKKCKr;41313;. P|W3n|VK<;K3#3331.3JJ`J6=6=>688801#")##".##""/RJ<<BBNB38.=pN]VVb``Owb=KNKK95C5C55=*KKKoK"%143;..;Bba~|WJ==1%1;#11%3>RSS>=6=AR60=*00%).% "#"%.BRNPB`aRV:10sqxyqaRVORowJKOKK5,+C5+T',
    'K5KKKWV%$%.33.<313VwonK3).<<=111%;>Jb`L>86J688).3881))%#%)%H<<N=;<3BB1*Bbbppqqa`batwWWWWKC+CT5CWCKKKWnc/%1;<311111=BbbN;)%cB%;*1.3=OL>J=68=>>A80=88*%%.% %133;N;1.$;M1JJbaa]nqsbNaNtpWotK5CK+CKKKK5WKc|3)3<b1))1)138=boJ=.%>J;11N3<LL>J>LL8>83>=8>8*)#%##%#".3',
    '3;;1$#;1JVxqqqquvs>J%1PottK5C55KCKTKKKK8KrN88N1&.)%*13;bb>RK;==*1)B;1JJOAL>>>0.%#)===1. #%"#%"##BWM<;#":8bxqqqqqsd9KaBPtttoKKC2TKKTTKKC%#ttR=1*.)&%%.1=Wa`RR8=JB%8R>3=0>>J>>>1).%%>>83&#%"###.%#H3<B1/<P8Vxqqqnnp`C9KccTWWotooKKTWTKKW+*0*ozWJ=1*.&%)1MJRLJ=3L',
    '`=31L>>J8<J>6J81&%#8=138..#" "#<3." -B."PM9Vyqqn]qbbKC55CCCKTTctoWWTWTTK5=3)KzunKK;3).1;W>JJ8J>JJ==#=SL>>LJ6>0&).)."138;8.%#"" ;81%".;:$%%9pqskndpSLKWTKCCCCCC5KKKcWTWWKKC3*)s~|snbK31*NJJVVNbJJ);=.<L=J>L>6J=3).1% *;>81%.%##%33%# /4#4H;JapNSSBALOOJKKKKTT5(',
    '8CC3WcWotWK8K*"a|VVHMsWM8VKPRwaO`<"3=.3>LJ>L>>88>80% #;><1".3% .;33."/ ".a`PJN`>6LSLKLWTKWccKK5K588oKWWcoW5K2)88npaH3XsWPBPJ`VKJJ1 3>3<LLRL=>=1)10.%%..=8)"1##"#"%.%"1:HpVBN>JJROOOKFKOTCKC0=KozK*8KKKKKWK8K0*8(MBBMMPpNJRRNbLJ=J8#.3SJJL>>6=6>00#&).)";3."##%',
    '-#..%""$MVMM<B>>JK`=259CK55KBVrut|tWC8C0#WcC8K(=tz8**&pua;BPRWP=>13J;.<LJJ==>=6;663).1)%##)%#"%#%.<3"#""HMPPB<>>KJOKKA999+BnaqkttWWtW5(*KWo0C5K~tK=8*#rtspPLP`N>N1=`R830RJL>L=80881"%*# 3B1".31..#%1%"..":4BMM=99KLLWWK9c8VKOKcoOKKotcWtKKWKWKKW&)801#pssbppRR',
    'NJRJRO`R=NLRLJJJ6>880##1#%&%;=;=;1.".1-##.1% "MB=8>KJKLA>AcK5KKW`31;KWtWW=Woo|oK00*K.-0)spsnanVLJNJL`L`L=8JbRLLO>>L63*))%%" 83.3;3#"3.#%"#3/".MB=0=9KAK659bK5OWA* )JWoK0KK|tzW5)*K)%%#%8sVpanbNJ=N`RRJJ>=3>R>JRR86J6001)#" #J;#%<;313.#%".;% HMB80=JAKJ65KWR69',
    'O8 #;WbbK+cotwWC0&.=K)&##1oXaVaqB>;JRONJ=>J=JJ0>L>8>=;>3*%#%").1."1B=;31##$;4"-M<<<86>KJA29KNO>5K3.RoWoWoWWcKC5280)1/**0."IaabauRB8N>JJ>8R`>>31>J=3==8881!#%".""."%B=;3.""%3"/BHH<88=9JK6K6KRKN2+0(JWccccccTC5*8K010$%10$!"BaVppVB;RNLN=>RJ<8..<>33);88=8%&# .',
    '""#"3;<33.## /4HH;<H8*=>K9JW6JNJNR=++**KOWcoCKocKK=*88%#13#";PNMNVNNJJNJJ>=3J>33%1LJ;.88830*%""#"-%":B<31."///H;:H;HB889>>tO6KNJJKRKK( >cwo+KtooKWK0*01%")*=KaNNPPPNJN>NN=8)3<1%%N>JJN8<RB81%# "%-%-<N<;.$"/HH:;;H<H888==6K90JJJJJJR=(=W`W,5zoWtKHKoK)*1)8KK);',
    'MNNNNNNNBJVB8.%..";`B<=<=<RN8)##%#1:14<B;;."#:3::;:;:;~a!#&#&&&108999C92++2(+522+0*&&&36ALLA929026902022+).111;V33;:16#%"%%%%%#%#%4"####";supnnnnnnu~z< !#&!#!#&%1KOK9CC+++++(,+5++(!&=G9OALK9G9229295&2@+&..%V;.;;;H:;:.#-%%%%%%")4 #### ";runnnnnu~u #&&#&&)',
    '.1*;RWK+5CC5+++(+5++,+026KAOc6=005(2A5652252!%#;V.3;:<;BBBR14.-%%$##"3."####"  Husrnnu~u&&&#&!%)*1;ROW>*5CCC+,+(+C,,+++2C96>L965(OG2*2259(20!& PB.33;-14>gifSHB3-.%#"#H #$###%" #Pusnu~u&#&&#&!&13JWRcJ+CKC5++,+(C,2++++(AO8OOFA292>902FF5920(#b83;..>S_iii]i>',
    '<BI/%%$ ;. ###"###" .nzz~r&&#&&#!.0;=VOWK2CT^T5+5++CC+5+5++(KOkLWFF06>F+02F9625&0a==3.fmiim]]]f_S;B4;H<-.: ##"#####$  H~~u&&#&!&)101865969TTTTC,5+,,C5+++C,+0KOO6>96+25*(2(29292A<>S;Smiimiiiif]fi3<VIBI3B"""##$#$#"#" #z~&%&#&)))1*299C59CCTTTC+++5CC,2(C+202',
    '>J*+>*9562++9A6599LNASGiimmlimmiiiSmf:1H;;H<:%"""    "     4&&#&))&&)869CC9++CTC5C,+,+TC+55(+5898KO*F5AUA2A9A5526UARNSGfmlmlmimiS]]fi<.;:;:BMM4#%HMVXnrpnXB-%&&))&)&0F9299C,+,5,+,C+++CCCC+55=CKb`lTFOLUe99U69222LdRL[feilvlihie]S]mi]/4;:3B;HManaPH;11/3<Pr&#',
    ')!!&))>K6+555555955+5,+,+TTCCC5cottO=>OdALLA9_G(9@0AeRS[iSSivmeihiiSS]fiS.4..BHB3;1-##""""" "#&&&)+)*0>5+055525+5C,,5,++55TTC9+Koo`)Jpq`L>SLL9v\A506URN]ff]ivvmilm]]SSifS-1.:BB::4/1:H;4.%%##%)&&DY@0*+5529595=+(25++0+++(2K9+=Ko=88tqp`SAALSGAc\A26_UMSifiiei',
    'qmmi]SSiii3%.HBB4...3H<B:.%#$#%%&#9YYYY*(2529C255822222+2++2=0+8(KwJbpttpdO>F>>LAA[F5+>hLP]ifimS]lmii]]ieS#4H334)%1::;HHB4-%%$"#&)FYYYiiU95+25982522+0++20+52(200Kt=Rbbpp`FULALSd>A6966OUSM]iimS]mmief]]i14M41.%./1141:;HBH4-#$"&&SgY^iiimj9KA5585225+0*+200(0',
    '2+KCWtbb>LtR6F]6LF>bL=AU9L]USMSiimimi]]]iiS4H11<:#.%-.-143:;M31-"$&#1`]Zi^fZiGAO=9585255+02+2+(0+25KoyttR*>kF>A9LALpaO9AFdk][SMSeimiffeifS1BH;<B%"%.%.3..131138;%"!&#8L6E^f^YG26969502582++0+*0+25KWWkyLJ6bbd`LAALFLbR26UO_eh_]NN]fmi]if];MH<SB%###"%31*44313K',
    'CTW1!)0++205E^fi^G202=5*2555CCC9CC5WocFow&WOqJWOLLLLL6LL69A56AUhm]]MHBSSS]XNP/P:#### %80*1088K5555KW *52222227FZfiFF_jm^jcTTC95525Co>AJOwLRFLL`OFLF>96LJ+5AF5OFkeh]]SNMMMM;:I:N).%%#1J=33*;tcKWKKKWB3022559@@A9G^jmimijmiiigT205KWoc20=Kq|bO`LRRR`L6>L>6229TAU',
    'Oee`dan]SMB:4S:M<;<318F88===KWK58t||z1*=22299AGU99Fgiiiiiii^G^F2CE^xo69=>bty|qwR*1RRwqRVb>A7\U5AFWAONVPMH<<34X4P<<H;BWTT==8=3C552=KtK. 0659@@9@G_FAFAhmjifY^@[GEfDYyA9OO=btJ8ROb3&F>da`>``A>TcA29=J\J<;3131%3X3N3:4N>9K5WKCKWT5C111380  ?YDDDDDEZDYE7Gjm^mmiSf',
    'iYDD^w6JOO8cq2&69Lb>AFA2J6Lu6+6AF9A681.3<;331#:nB<3NO55,(5CKKToKCC130110 *DD?DD??ZT???DD?D?DDDDDDfYYZOALL06`yt>22ll\OOO5`pA`>(2F696A98%33;111%NP<;;TK25Cto0+KTWKKK5383)&#,DZooT^oooTZD?D?DD??????imi@>6Ad>`ppy`02\cbo]\K6A`OU+*6266026.1.%%.#%PPN;JK59CW|cC2C8',
    'KK+K=888*08FcooooscpcbWcEYDDDDDDYD?7\GAU0=LJbwptq\ARdOORJp=2pb2596G2A52&%#&#%#%#BXNBccCCKo|c25K5K08cKI88C=WocobccWbocooWKTEDYDDDD?D,>A6U2*LJbywobOFOOL>LOvA=`>(+O9G9KF6296.1../.MXRNWWKTTc|o0KT0KKK8WKHKC9ccttontocootoooc^YEYfYYYDZS_OOU89OotpRkLLOAA>dLO6Bb\',
    '026299*59FC91..%3BMPNWKTCKTtzt5WcKK5K1W|K+KTocoutcocoosooKccWCETDYYDDEOU9OUKA`oq1N|tbkbLFc>08RbO&562F096999.%%#$/BNQNWTCCTTt|zKCooWKCKozC2TKtowooposotooocWcTCTCD??D?YO*6L>O=Jpp88tpbbwu]cJ8FJ6A92*2690*@C9A>"..4PPMBWTKC80K||K=KooTWKKK=8K9toatoswcooooncTWcW',
    'ccDDETD^L+>e8L=8bw>*pVOL`pqRL68ROFA92+6GT*0^FU*-4/<PVMHKcW8===ozWC8WocTKC=C88KptobootoWsottoTWcCoTDY^TToF>OL=cRRoabwwR6d>0JOAA>8vxA52659C226;1".14;Pa<HPK0=KKKTKC5C5WWcTKCC58ttotctoorototutoocoocY^TCcTOUA9=O`opbwvOL*AL\OdRFObK`059995660%%%.-.;;PbP.;=8=KTW',
    'cC5555KocKKWtottcosooooootcttt|zoocTfcTTCTctOOA=JovWd`\LF8*Bbk`8RkR222566002*311%./BMVbn#"===KCWTC5550ToK25Woz|wbooosooooototoWtwtoolccTTKCtOK>6=owvc\F>Ob<0>OR>>L5+5+09F952031/.-1H`aat; 3KotKTCCCC,5KKC222tzzotcoouoosooootzoottWTtcTC,Wcwt>K>J`wtOeL9Lwv`<J',
    '`dqW55*,96AF25*3..#%./NVVpp" PoooTCCCC52KcWCC8zzcCttbooooottwocttcooWocKcT,CocLJLcottwqvOF\O>L`yb`oL,@5062>U6)3;1/1-.:BVVbtH"-VotWCCCC5555KKCWWTCKztoooWttwocttooTTcooocoT,TTTCTootw|~ytp`WUO`aywLOJ+A+092)3*#8<1:3%4NPRaabt/ /woWCCCC5+5800KTCC55c|tt|ttooooo',
    'tccTctoooWttCTT75cccct|~wwwubpaptvp`kk262926&  %1;33%#.<PPWanon""KocKCCC5+5C5KTTCCC9oWttzottttttWWWooztooooWCccCCcocWWt|wwyyyyqdwxvcA505596)###!1;3-%"-.%:PaabtM-4KcTKKCC5CCCTWTTC2CwtKctWouoouzoTctotuoocococcCTttcocct|w``wywkoLO9+22*022 #&##)3;...#//1VWab',
    'ntMH:WcTTKCTCCKCCCCKC5ozcWowotooottWottotocctctocTctotttcoa`,AOOJ=A86200952222)#%#&183/1$.4.BaaaWboIIIKcTCKWKKCTCC5KCCttwocotzoototozoototcoocoooccctttWoW4O2W>6*+696+0+@5922A*#)%#.33.1.#/.-PbVaaaoPMQKKKKKKKTTCC5CKKwuctwot|oottotzttuooototoocotottooWo<U26',
    '22+20+6950552590)#0&"&33../##/%#VaVVVWaKPXKKQKKKTTCC5=:8w|wcooouttztoooozottcotccoootttootoWb@562F50(6226(92222#"#%%##*33)./%%&  MVVVaaaVKXQKKKKKCCCC3.1ttooooWoozotttotooW|oototcocoutootcML@922260+FA(G20*+*(60)))%#%0;1%..#    BK=26=KQKXrXXK=K0*))11ostutz',
    'ttWctztutozto|ttuttoWootozotWWo5L*0+022+F2GA2+*8)59%).)%#)3;1%#"  )*>J52+(5NKKKWrrWK0;3=KMz|ttttz|oct|outoutotttcWttctztcotoB>GAvKF9+(**2*2F9@52AA*#..%)%#.3;11*0=6=2=KJ>59KTOKK5BWrrKKH8<twutoooottW|ttuttWcottroso=WtzooooKOACOFAF062+*22A9960%3)%)...%)%8A9',
    '99220280=9>=W^UTUWO+&&/IQWXXwzwt|uou|oWo|otroo|touooroKcooWooBKc9252AKA522*65*296) #%)%.../.>@2+20(0**8888==9OKOUcTW>K8"")33s|wt|zttttzW|uo|tottWttttototowtW3Kj25569(0+092969692*#!%%)%...J9+*0200+*+2805886==>c_\cOKOK131%pstttttoso|Wt|otzooWWoztoWtottoQ=5',
    'K[(95**2+)99*(AA962#&%....1HRE(0+*(+200(0((0=05=28>ccFO08298$%nbWcwWw|toootutWtoooWWo|toooot3KW2OF9OA926+29F2695666*#.114BakF+*+*(0**+*+2()(50*+00**0*0*2*(C*-PstTotKt|tzotztoztoooTKt|tt|t<8KK2cAF695F99A552566225*.813Nkpd5((*(*22002*00+&09(8=+020(0(**0+9.',
    ';w~|ccoKotoztWtWt||ooTTWttorKK=K69h222A02+A6A@92+99AA*/O>Lbbpc2((*((00+*0+0+90+8*+*6(69)09*(50261ww|~twooozzztztotowtoWootPWBW>K5dU+A65A229659@6096A6#8AL`apb5+(**0*+0(0+**(*5*+*200*5K*9W0*02+2Bntztztzwoz|tttocococWWoooK;=KOF2k9>vK665U2+62592+A901OLcabp_+',
    '(*(+(000*0(**((0(0((0+(=K*05020002Pnntt|tWwotztz|tttoKKWWKoVJ**AFKAtU9F96*2G062*52256A6=AObabp\+(*(0(*(22+*(02*(89**+088050*2020+033bccw~owtzzotttzzooWWW=aKR8280@9029O>*++0+*59F59F6=9>=PabbsT+(+*(0+0*+***(0+*02028(9K008+0=+000|1VcWo|oQWttttztoozooocKBPWT',
    '0+09O>0(O\0622A96252999>9>Ja`bpp^+(0((20+000(0+008(0(8=0*050=0Kc**20~~aason1.4Qou|ozzWoococW=KK>0(*9F256+026A620222256689JLaabnp_,*+(*02*0(28000(K80(8580(0*0+J62(02||~X)!"&11<Wrwto|to|oto=0WgF6*20059U2*A2295252999GJ8L;P`Vbpph9((82*2+2*2K5*0050*(K=9*2900(',
    '(*0822|z|~r! !%3KJWsztuz||c=KK82c\98000*9*9066622F9229590-31Va`abpkC++26(*022+82850005*=882KK90**(*029z|||~~3" 3B*;HB3-1WQ**KK88=9K*6096A*66595(9+5C9@96&111Raabbpb^9+06((50(020+8(02825=+29TTKC92+2C0|zz|z~~V!&<!""*C+C5()8=K99AAO&2092Ac2+6AA992@GC556)13.Bb',
    '`aappUC05=0(=20*+8=0580+K===(5TOT^cTCT="zzz|z||~u1  !" )*&8TK9+2=9K*5L9O+*U99226jT59A2292&%1313V`aabpk[52(0(20220+2K8508K28+0KWUUc^Om< %zzzzz|z|~~P# ! *=828=002=KA08=8U9+6+22A269225255&&.*1:1Ba``bppc[9+20*00808288828850+5cT^cg^`. %%zzzzzz|zz|~|; !%>K!"*6',
    '*!1LL0  069OA22L900925255*&&).1333Bbaabppbc@,2*22258=5582225C5TW^ljc3#"&%%uzuzzzz|z|z~~p.  )&!.)"! #)!#860*0=L(3O0220*(65))1.*113;3Bb`bppbdoOC5+002222CKCTTKOKcllcJ% #&%&%zuwzzwzzzz|z|~~a) "!"!##!#!"3O58)  )&#=090!"!#&))*11113;;<BVppppbbqqcTCCCKTTcc\WOOce',
    'eO;) #%&%%%%uzuzuzzuzzz|zz|~~V1%&#!####!!3A0 #&##&#)8!#&%&%#%&#&&%)..141<appsb`bqqlodcOdkcOL*%1.## ##&%%&%%)A>>F2FGA6656z~z|wqqssR]ddL8dA6ALAL6AL6U6L8*S=>`8eRSd=26Lx`]0NR2+66862262A**~~~~~~~~~~~~~r~|spstuAAA]L=>]9A766p~|zpupa>L`L62A>AFFS`6Se6UkL8>0S\=JA>',
    '=>L666Sb`Ubp*66AV>2220S02Bs~~~~~~~~~~zu~zppstuASLS=FLSFSFS96S|zzzVO=S`>F96FSFL]86=SL6dJL\0FdRA>]8U36d]8kblvmL@66S]&66*260A<~~~~~~~~~~rz~upstst6]kSSA]>S_SGSFA6z~ndd``S=GA9GFeL*Sd(S`)L86S3AAS12eR>RJSeL6S=]e>2+AA2dl602>666a~~~~~~~~~~~~ustssqSSbU]S]\]d]\]S[F',
    'Ls]``RL`ASA2ASh]>_eJ>\_d6A])L6SS=Sk<LS66>6S=`8*>266*>]66A@A06]0z~~~~~znX<X|ststwAOFSOU\OSO]\\\]]]]Rd`JLv]SAF6[SeL>lLS66\F6hL>S*kpNR`;Pkd>8>ASSS867*6226Sf62S36+*~~~~b65+!*yssquq]d]OUU]d]Sdhe]dd`RReed>Ue9LAASLl`0lL6]0>h60S8dS!d`Bv<8vxd06A6ASd.626266FS62202',
    ']*n~~JAA2)!MwtstspqtU]\]OU\OUddU\]`RdddbASlS66A6Ad8=vl=ee9\>0SA8RJbqkqLA>=kSLA8d366AGA26@SG[A2*6i2J~=2\>) M~sutsptdlU\]Ud]\]]U\d]``]``bL>\edUAAAAA>FFS>>USALS6]Sbkq]dA`Se;*hvV>k88S66A00FGF[[20*_>]V2>J0!%zwutspsqUSU]UOU]U\\`ddd`bR]`]6UdedeSAA>AAALAA96Ah]`S',
    '6FJS8=]=B>lL>eJ=L]>6SS00620F6Aj62*Ah>0>J*!H~rrtsptstU]UO]\\]\`\d\d```S`bLA\ddd]]SSFAh6>eAA20]d2]<908;&L>.Sb]]R;>ASS66]e.20#>66FGF220*#82#"|zXwsquqst]OU]\d\`\ddddb``R`]k>9SOSLFAL26Shk]]A*229S>F3Fk0686N<N8S>66_e6AS>6SSA0)*962AGF90#&6)&!rzsuwsstsq\]]d`Ud\dd',
    'dekd``]SbbL6SSOLLLSA26F]e26A)*FF2k<0_N;A26SSLLA]N;;>>1A606A22*&)*GF90.)00#&0||sqsqssss]\d\\`\dbebkk`````]dAS`O]S>A]6A6AS]2Ae*0A66AA26F6AA20vNLS\l3L>J866A66202*&!FA90*6*!<VP~ztzwuwtwu\\\`]d\kkllkc``]R``RL]`]OSALSAA6AS]6F]6SAA666266A26S.mv=6>F686S;2SA2000*',
    ')&!082*)#)+~~rrXXnnnnprs]`e`debekoeqb]V`S``S```SSOS]LAS6ASFAS60[AAA626662226SqyAAA6>26_666*.6A)**&!&*)0&&*,rrrQXXPPPPQnr\\Odeekklkkvb`SR`SR`S``L]SOSSLAA]SA6>S]]A6A6A066226*AqS>A>>6A6660*626f)0*&&&*&&! QrrrrXXXXVQnu|r\d]ddkeolvtv``RR`RS``SRS`OSALSL>S]0F60',
    'AS>666i106S6%66e]LS660ASA6202*061**(+&*)& #zzrrXrrXXXrzyzr]d\doklqvovxR`SV]R`S``NRSSRLSSSU]d6SSA6SSS3)]S26@S6@*Ad;l;662SA061100**0&*&!*(& Xzrrrrrrrzuzyzur]ddkklltvvvtRSVSRSS``S`SS`SLSL]]>SSLA66SSSS62662666S)*L]S>662662000001*2*&*&*! Q~rrrrrrrzzuwwyzydeok',
    'lvtvvvwvR`R```VSVS``R]UO3Red3>Uk0&ALAA26A066AA6S)*AS6666660600210*0@70(&&!%rrrrrrrrrrrzzzwzueklltvvvtxyy`S`S`R]R]`R]```dbV*V]]SdLA]kHAA6i>%66666S>#6AA86666260A.0006@0)&#.H4:QrrQrXrrrrrrrrrkkollvvxxwyw`]``R`]```]R`]R]dbB=lSJASSSeB][86]66A666i3%AF60AS10636',
    '21*0002*&#;BH:/-QrrrrrrrrrrXXPekllvtxtxwxx``U`VS``Vd`VS``R`dR3bRAALASq8*S[)6666S.3S206A60S>06.23@A%002*##3HH:HH4-QzzzzzrzsspPPklkolvvtvvtv`\d`BV`VSV]VSa]Rd`qRd]JLSLL]]S)66666fS%262606668SS%;.6Ai8*02*#.MH;HHHIH/4r~zurqqqVPXeclhlohltlvvodRMNSVS`VS`S`dR]`kJ',
    'VSLAASSASm<)6A66>>6A6066222>f.3SSS)62***7):BHHHBHHHI/$QunnnXPXXnehekhholhooxN3:Nb]V]R]VSV]b]bRdb]SL>ASLLSLA666663A]3106A30666666fF***0)7@)BHHBHBHHHHH/$IaPMMXrXXdeohchkhklkxB#;HdbRV`R]V]``RVS``S`SA>FAASF00A66666iS612S66.0616<01020**E24MHBH::HH;HHH4-HPPXnr',
    'Xr\dkedeekokox`1BBN]RSV````RbdV]``S]LSAAA>AS>A]*6606SS*6f.%66.66SA10*00)0*:<<<<J11=.:BHBB:-HXrXXXrUdcecekckklkodLPNPSVSV]a]bNd]`]``]ASSLALAASS]61666S00fm<;6.*66Si82*00)#0N<<>=>==6&:BHHBI4#IXQQrXLUedddekekokwuRURHd`R````dVab``S`]LL\FAAJ>6>>S626S0>A>m]SS.1',
    '066]>60*&8SN>>>>=>6>6&:BHHH<H-$QQXrXnA`_`\ceekkW|~wLN;d]VR`]`Vd`]]`]R]L>\LS>S>S666A6666A6ASB>>66066662)>Nu~]LL>>>==62):BH<H;H<-/QQrQAFO\\`ddcdUt~~H81*<dRR`V]R``Vd``SSU6\SLAASm8>F66>SA6666660]B002.]SnyyxzpLLLL>>692)HH<H<H<B:-:QQQAG\\`e\d\b|~~~1*.%)<deRRd`',
    'dkV`db]`S>dLFSLSS>FA*>fe.1662066]N02.#pyuxuqssSJJ>>6>60)BBHBHBHHI/-IIQRJA[\\dcb~~~~~4!1)")=Rd`VRRk````]`LAeL>SA>>AA6)SSA6AAA666610.#""uyqxqqsr]LA>==66+.IBHBHHH<<:$4MB~~pbOG\\w~~~~~z)).)111J`S`R]bRV]`dJA]LSAA6A>>6A6666A6S066%%#"""#x|ypXqpr]LJ>>966(1M<H<<;',
    'H;H;--PB~~~~~pec|~~~~~~~3&).111<LRS`]`]bSbLLSLSJ8A>FAJf<6A662.%%##""$"!Bykuapnnp]LLJA=62&3I<<HH<;H;H:$M`~|||~~|w~~~~~~~~~1.;1%..<;;BR`]``]]FJFSFFFSAS;;>>6.%####"$"$"""xxp]XkXXp]LL>6662&;BH<H;H;H;H<-Hd|~y~y|~~|~~~~~~~~~~ywppw~r4/;BNLRL`LAALJ633.13141%###$',
    '$#$$""$ 4wqpapQMXnSS>>6650!HB<;H<<H;HHH/4q|y~y||y~~~~~~~~~~|wtwww~~~P144::=;33BIB43;8=<<<;3---$%$$"$"$"$pepXPXHHnSbM==622*)BB<<;<:<;;;<4%s||||y|||~~~~~~~~wvtvtwx~~~~u::::88HHH:HHKA53;444/---$%$$$"$""avpVPPH/HX]uWJ>WR5(.M;<H<;<:<:;H3-ny|y||y~~~~~~~~wttqtq',
    'ttw~~~~pRPH:::HHHHH:H;:444//-----$$$"$""MpkqPaIHQISVeUKVW32&3B<<;<H;;;H;;;-M|||||~~~|~|wwovqoqotqtw||~~z5KKB:4/::H:H:::444////---$$$""4saqsVH::QrSX]dPB1102&HB<<H<;<H;;;H;/H|~~~y~ywoqookoopkoqqtqw~~~~|R=5W~|XH43:1:H:::44//---$$"$:XywpqQ:-Hrsp]qnM;18=5*)B<',
    '<<;;<;H<H;HH/:|ywwqooeockbobbbokpoqtwy~|~|||as~~~~|nN;:34///.--$--/:QpspquMH:4XrqpkqqI3=K=58*1BB<<<;;;;;;H<;.:`oOKWdWb`bbbb`bbbbopqqt|||zzu|||~|uzz|||zuXaXXXnswsnnwsqaHXyH$-Isqqkkp:=KK=5=0);B=<=;;;;;:;;;:-4995OO``WbWbW`W`cbkbopttw||uuuuuusororrrouzz|zzzt',
    'z||nPnrsnMqyzxrqqqqxn<NWJ=9=50)<<<;;;<;;33;H;:%42=KOOO``bbb`O```dcbkopqw|zzurrurrrWrrorrrtrotrtrortsusspnnsnnsqzyxynNVULJ9>98*.B<;<;;;;;3;:;;:$:0JLLR```bc`RO`O`W`bbokqtwzzurrrroXXWXrWrrtrrtrtrrortraQarnXonaaPMppabOOLAJ992)3K;=;;;;H;;;;;<4$I;388<JJJVb`ORO',
    'OR``dbbopqwzuuurXXWrWXrWrorrorrtrtrortrWrWXWWQWnWWQKXcd`OAJ995*%;<=;;;;;;;H;HH<--PbbbVB;=MaOKLRKROOOW`bboptwzuzrnrWrrKXrrrrorotrroororWrWrWrrWrWrWoooc`OAJA998(1B<<=;;;;;;:;;<4$-kboptwuwtJ=JLLLRKRRO`Wbboqwzu|rnWrWrrWQWrWrrroorWrorWXWXWXWWrottztocWOLAKK990',
    '&3<<;;=8;;;33;;H4"HvbpwsspwN8=JJJKJLLKRO``bppqwz|nnrWrWroWWWrWorroorKXooWXWQWXrotzttocWRLLAA962)%=<;=;;;=;;3;:;3-"PvpppbbpV88==>>JJKNLLROO`bopu||rWXXWrrrrWQWXWorrWorKXWXWWWottttttocWNJKAJ>950&.K8;;;;;;;;3;;H3$$qbaaaann=8>>>>=>>JJJKLRRW`apptwzWXWXWrWrorWQ',
    'QWWorWWoWQKQHXtzotoooWWKJ>J99962*#8J=;=;;;;;33:;;4$4k`VVVVaa>>>>=>=>=>>JJJKRRRWbppw~rWrXWrWrWoooKQQKKWroKHHHIrtoooWWWKRKL>A>9=50#)<>==;;;;;;33;;;-"adRPPPVVPJJJK>>>===>=JJJJKRRV`pw||XWrWWroorootooorWWK38=KWtWWWWWVKPKJJJ99952&#0B==;83;;;;;:;:4"4vb`MPPPPPNJ',
    'JKJK========JJJJNJNtws~uroottttzzzzzttcWK8103KWrWWPKPKNJJJK9>=92)%&;=;=8=;8;3:3;H1-"pxkbMMMMNPPP>=>==888=8======;3a|||oXortttttooocWWWKC2**03KWKKKKKKJKJ>>>>9650$&1=8;8;8;;3333;4-"4yqqqBBBBMMMPB==8>;3383388;88.BWk|uJKWKXWQKQWKWKWWKK5*-)*8KKKKBKNJJ>>>>9=9=',
    '0)#)=>;8;=;;8;3:3:-$$aqkqq;HHBBMBMMPPBPPB;;383303.3onb`>JJMKKKKKKKIKKKK>51%))0K==>JB;<=J=J=====8*%%3>8;8;8;;;333;/-":l``bk:;H;HBBBMBMPPPVaVVPKMB<=anpP8====<=<<<<B=B<<==0)%&)8==K==J=J=JJ=JJ=J=2*$)K=8;3;3;8;3:3:-"$pOLRSb::::;HH<BBIBMMMMPPPXWananbP338333;;=',
    '==;=======5*%#8K9=K=KKJKJ>>K=K=99=)%==8;83;8;3333;/$"nlRJLJL443::::;HH<H<BBBBBMBMMPPPan<888=88=8=8=====K==80&3K9K=====8==KJBJJJ===18==;8;;33;3:3:4$"IyqbLJB>444434:::::;:;H;HHHHBHMBMNVP<BB=KBKPWWKKKKNJKKWK==88=0=K6J8>PanaVJB=;8;=;=;;83;3333:1$"4wqqkSJ><41',
    '444443434:;H::;;:;HHHHBIBMQVXXnrrsrrsnaabRVbpbJKJ>J>K=LRabaaVJ=<><8;8;=8;8;3:3:34/$$-spuvk`J=<///4/1444444:3/34:::::;HHHHBIMMMMPPXannrppnbaL`RR`R``bbannaVVPB;=<<=;8;8;;;3;33;34/$"$z|z||sbR=8////////141/1/44443::::::;HHHHHIMIMMQPPPXXXnrannprsssrnnVVPPN;8;',
    '<<<;;;;;8;;;::;34-$$$~~|~|~zsbL=-//./././/////////4/44444:4:::::HHHHHHHIBIMMMPXVXaXVPPPPPMPB<;;=<<<;8;;;;;3:;;34/-"$z~XXXrz~up]J-----/-/--/-////////////4/4/444444:4:::HHHHMIMMPPPMPMPMQMMB<;;;;<<;;;;3;;;;;;34/-"$z~zrXNNnz~rpL--------/---/--/-//////////4//',
    '444::::H:HHHBIBMMMMMMMMMPMB<BH;;;<<<;;;;;;;:;:;4/-$$z~z~z~n;Nr~sbL----------/--/-///////////4//444444:::HHHHBHMBBIBMBMMM<;<BH;:;;H;:<:;:;:;:;:4/-$-z~|~z~~rVVszsnS~||||z~~~V3&*3;*).NFF6UGJ14.>>0880*!*89266AA6#"$$$$%$-%%-------/*)/.///.///-.Mz~~yuwuwzuwuQX',
    'rrXI|~|||~~R*! )*&*)&;J@62>2FAF\L>6JK90(=A966)2DDS&"//4///---%$-./-1(&&/././/.///%#4P|~|wuwuznQrrurr~||~~u<!&*)8030.);26S[6&(+(Ze>>FKK8+=K9*2*6A10D3>8;HBI<HHH;:;B/&&!&//./////.///%"%Hs~|wusXnrrunr|~z~|!*&00(32====J66]md0"&(2lL>OKK989K>*6YYS33YfY*6M&.MPPP',
    'PaPJB0&!&1///././//.//4.%"4n~|rXruurXr~||~n!1!1=*8KKKKWO66SmS6#(++hL>OKK999O>26D]S46S1S66<)<M3!!&)&!((&&&&(&//-//1//1/////%"1XuzuurrrX|~z~;(3.)W88KKW8SASSme>>&&+(jO>OKKK=KK>6636;fS36Ai]]S`>&&%**08***&*&&(0180&.///1/11/44-#-X||rrrI~|~~(08)0K=K820>S;f0m]>S',
    '*&++dOJLKKK99K6FASSSf]Sf.]ldSJ;*%*K9K92&!"&!&#)9A(*11/1/1//41/44.$/XzzXQ~|~|+)81388=00*>SSii]6SS%&(,e`>OKKKKKA>6Sf]]q]iSA36xd6#>3)KKOL6!!!*6ZA*2*! 23;.4//14/14143/"4rrr~|~~;&=018=K0=26i]imSS<S#&+2kdJKKAKK9A6Si]kvkeqff1.*]> U88W6LF6*6@662@%)+#02A*!044/141',
    '444443-$:u~|~V&*8)1=8c20==SemiAi];&((5h`LLWKKT=>>FSSmqlqq]f%#"9]0J0LOJL>AEDY2)0D%*0?)f0#&)+;4//41414143:%-~~Q38*3))=8W8+K0]dxx1@mS!!(9lOLLOFKOKAA8S<eexxq]S%)+FS68Sd=JJ6AG@66063.0D6S>)***)(;;3//144414.:4~r1N0(8.&K0c=*80`qlx*%iS"&+9vOOLOK9KAL>)3SiqxklS6%(5',
    'F2>)k`=L>26YDD33f<61-6A.2)&)!!8><344143:3:;B|1BN**811K8K#*986yyx20m>&((AwOOLLKKK=A6>0SS]qqfS.%(FS0>*vR9>=**fSD64ff6f6666**!! 3<8J31::3;BB;N1;;BN**0)1O8o&(K*2]~x#Am6((!Fw`ORL9WKAL>Sm]Sex]e;)(+UA6*0yJ6=6()ffD;SS6636%%)+&! 3J3;=02(1::<;):.;BBM*(1*1K*c=&K086',
    'qy&SS&&!&Fx`OROKOAWL6AivSix]B.0(AS68!Jd2=66(*[ffSY>S3-31*))#!3R8==;K8+!&;:1444<BBP*&03)KWWK!==96bq&[6&(!!5~bOORLL>OAL6>S>]ykS))(SF>>*dJ0J86*6SfSYSSf>S6206*#"))8J8KT0+)!!1H444<<BR0(10&>t|r(89=L`l*G@&(&((ypRO``o\OASS]f4lxhS)(A\F=>0kR2==62LdSfSS]S>@66>A6&  ',
    ')>9>c68A676(033:H<BP8)01)9tc=8889FbbFfA&&&&(tsLLLRdOLJA[mSSqNfA)2[S6682k>82=66SSSfS]]<A66>S6*&!%eWJOg[A[Y[Y@2+03;BBN8*0**KtK(C=88KyqAxJ(+((!ww`LRJOO>LLhm;S]Se>+GeF0=0=q686=96h]fSS]BS61616.#!#LkWOUSS8]NSS6LN<2-HBP8)883RJ!!(=K6>xp0e6&(&(!qq`RRRLFLLUvdShlk]',
    '06iROA<8>k=6=>AFxm]SkM6S26163###Ahl`RKPKNL6**;A62*"-BR0)00<wK(*!*9=6Uq+[0&0&(!qtbbdtkF@@Fl]@xyxS6S[UGGFA>kA>FFSmxxmeS<S606.6%%)8ldOKNJ>=52( !!8@02$$-a=*8&Jt5+058===Ovdd(&+((+lwG@bLUGGG5,76Sdq]f@GEGZGFAdSF_imxhmqkNSA*6360#16dRNBJKJ>LA2&*& 66*6$%"Me*10=K9+',
    '(0W0K>A`~a&(**+,ld++`UdU[^F9@@7F9+5++6ZG@GFkve_hxyxxq]SS00>0;%)A]BB=>KRRJA2+! !66662$$" `\86=*52%*cK089S|*!*0(6@v9,+OktSFGUGFFAE22&(+@E9FGAqx]SeyyykkS]J06360%6]B<==BKJ>J99600*)0066$-$ $bLLo0C++KoK>>0FyN&266Gdk6++>PRRUA@_v_UFFF55727@@SLvk[]eyxqknSa866361*',
    'SM3BB1=JJKA9F925++)&%)$$"  /sso2K++KoK6>6Aq0+6FUpqlL+79N]\hlG6[xvmmF+,+,57]]Avxi_mxqxq]bS0>>1<0S;;J=1=%8K>9A95++&!!!!!$-" "":ao5C+5WWK=AObqLS_vxkkce2,@eg_gc[AAZgg2+,9,,6ZU]Syxl_Seqqkak>>=6>6B;1B1<R81KF9965952++&!&)$$" "":Bo=2*CKW6=OkwubFWjvokkvA+5^UcG7@g',
    'gA9,+5,,@7GEFG]~ym_SFkq]bkJJ>S>L<3>*BR`JKKFLA622522+!&&&$-"""":B<0008KKW`ltrVAUUlollc[U25^[^G2@@7(+7,,FfZE@((7Uyyxv\UL]pk]LL>AL<1;.RL0`=KFAO2)**2++!!(!&$-""""$HB;858=HWtpPP2AA^vlvcGFUF+GmFAF7,+,,,Uxxj[fA,+(+Fv|yvk\dqv]UL>AN313>L2NK>OKOK!6*0+9+(&()($-$"""',
    '".HB308;;;B<B=9TF5AggAG\v\95mlF6E777@_imxxxZEA7+++7evlkekll]U>>]L333J6LV>60(c9)K*9*+&(0+*($-$""""$$3/33:8:;H87G[mU+5GjUjmhA5_FAFvxeGF@FG^mj@ZEF,+&F\FUU\GFGkLL_]<><=JRNNRK<8J=20&!((&&((&!$-$""""$$-1:3:;;H55CFlvxd65FgcF\UGh\+5@_xym[GFEUZ@E@[S6[_mG@@_gU^dJ\',
    'hJ;R=KRRcootbcaKWKP==;(00*=3$--$"""$.4;:3;HK+(5KO`ekUGL9GG9G\ely6(0,@G\^g^_jF75,Ugmv\UUG@2GjoOL\b<JR=J:BobaWaWaVoabonWrWVnon$$-$"""$-:<;H;:H559U__Wj9+[_\U5,@GZxx222++55AG^mF+2(hywyylGTG9bx\RUdL3KKKN<WbopWpaKnPKPWaWMWaKVV-$$-$"""$.3H;H=HKc[_cgeyd(7@_mhF55',
    ',@[g[[A57@25FgA+,7v~~yxwqhFOdeO]`e<3RNWRWoopbopbPWaaPVWQKQKQ<M$%$-$"$$$--;B=HKcgjc\dojd+,2,Fxx_@755@[mml]A56,@57ZGEex~yxxvwwd`dblk8BKROWpbporopooanoKPPMWo$W:H$$%$-$"$#-%.::;BW^RNBR\U_U5,,5@_mleGG99@[jxvm_A@55@A@97Fhyy~yyqvvlvo3K<KB>ososotrorootnWoXWnHWP;',
    '$$$-$-$"$$--.;H;H;<ALUFOlO_F2,,5@\llmvh[GGG\hmxj_E@9@6+27F[eyvVqdO^O1B=K==KWWnouwtousoronooVWPoW$%$$$$-"$%--/;<<:WGFFOUhbAgyA5,555@Umvyyyve[[g+([xm[EA9229FGdlvOFU^L1K===KKKKWWKnoztttroronKXWaK$$$%$$%$"$$%/;;<;R\U5FbNJ9[_5_A9,@95@Glvy~|hjK+((@_xymjge[Gkoe',
    'FFTGcR.K<8KKKO6KK1*==BWrtoatntn;Wa%$$$$$$-$#$$-;B;BHL\+5RBRAUU7AdyS@755,5@Uvy\\L(+++,,Ullxxy~y[FCFF\ya&B=8KKTK*>K))K8%)=WM1K;cK"K8/"$#$%$$$$#$$3KH;JNF2,AN`G_\GhyyykF57579EgG\m_Z77,,((,A_hvxF@AUF\vy`.=K898>80K=W)1K-"tK.1K38=#)5s#"$$$$#$%$#$-I=<BVK+77SeO^k',
    'kkjlxtwkF@G[gl,,\l^_[7,,+5FGh_7,9@FjOOcd%3==C80=08WWK11K#Wo==.8K80#&|Q""#$#$$$$$#$3M<<BV92@@UGb`R\97GGU_UAAGxx+(Fdh\\\FFG[g^E@925AdOAFcq.10K8=C0*K=KKK3K1=*==.)KC0#&u|:"$"$#$#%$$"$;KHBN`F+27AURNb_AGA@FGFFFgh++Ebdtle_exk5,59+5FxyAFk_w.1-25888K==WMK;8K3);3.',
    ')KK0(&uu|/""$$#$$$$#$$:NBJNVS2+@@FJ`xvvvh\\_\Ue_(+@j_ekvllh+,979@\vyhOOFcw=.305KccWWoWorocrcWoWWnWWWKPsrzz-""$$$#$#$#$%3BJJNV[9+5@7AUUgvyyxxyyyx++7[EUgc_x7+77,GehUleFTGxwW1K8WWK:WKMWWWWWWWnWWWoWKnWbuurzu%""$#$$$#$#$$4;BJBSdL55,57,@@AGF@SUkx,,7_\c_j`A++,A',
    'vh]FFxFAUTlyvB3=KKH;KHBWWnWnWaWWMKV=KKKKruur|z$"$"$#$$$$#"%-4;<BN]eGA5,29F5,559F[x5+7_mvllU+(7FhyyU@Uv9AFUcl|O<<KKKKB=KIWWoWaWKWWKK<KVK8sruru~z%"$$#$#$#$$$$./1;<BROGGGA59@96A[mvy5,,exexy@,F_S]evF@[m6W\Ux_obK;=KBKKKMKWWnWWaVWaWPWKBK=sururu~|-""$$#$#$#$#$-',
    './1;BNRFFU^U___mxlUe,,,[v=Sl@hvjlkvU9F[e5OU\yjco`<==KKKPKKVWWVWRWKWWKWWKKJrururzz~|/ $"$"$$#$#"#%/./3;BROF69AUT\vxol5+,@\hG755@GglvF7A^b5F9\yvjecWBK8BKW<KBKBKRWJRRRKNKPKJsruruu|z~~: #"$"#$"$$$"$%/.1;<BV`L9965Aey~9(,@hG+(,9GUU[jA@9ve5AFTvvlgccK<K8KKKWKJKO',
    'WOWKKR=KNJ==ururuzzzz~~I""#$"$###$###%./.;<;BVpUA9AAAmS(,7yFAjlhmjgl_55@yS229Fjcxl_ccJJK38KVKRKRKRWVROWRKKJ8rsrurzzzzz|~X#"##$#$"$"$-##%.4;<<3BVpkU@AAG+,+vyjjhj_GhxU57@yA0+2@^lolj_cWJ=B88K=K==KBBKKRKNW`WOsrurruz|zzz|~z/""$"$$#$#$$$$#%.;JB;3<Vb`A5U,,+@[dF',
    'EFAGlxA75\~++6+@Glhjtg_jWB=K;00800=9&=5000*0*0rsruruzzzzzzz~|I""$##$$####$$"$$.<P<41;Pa]U27(+Gx_G@Ugvl75,lv++@2,@ecgjjcThWBKKM808*0=598020*()0rsrssrurzuzzzz|~u/ "$"#$"$##$#$#"$.<N<11;NbA7+(jy^__jcmU,75xl2+2,7,\vjloF9OWVI<KKK=8880.)*0*))*1rrsrurururzzzzzz',
    'z~Q# $""$#$"#$#$$#"".<N;41H=+,(EjG^g\_vF,5@mmA@6@@+7OA[v_+6VPWM;HKWKH88003038303rsrrururuzzzzzzzru~|:"""#$"$#$##$%$$$#4<>;;;,,(,UOUORO`F5+E[Z[imZ,++,+@\dA9VNKPPK:IKKKH831111111rrsrsrrurzzzzzzurur|~s4 ""#"#"$#$-%$%%-33;;<2,,,<<<B>NRA@+\GUGGG5+++@FFJBRNBMB',
    'KIKKI;HKKWKK<=:88;rrrsrsrurzuuuuzuruuru~~n/" "$#$###$#$%$1;3;;2,,,03<BNNSG@>B;33089,+(9<;<<<<<JBMKQKKKH4//3KKKKI8;rprrsrsruuuuzuzruuuursz~~n4" ""#$#$#$%$%4;3;<,,+&"%%.;NgF>SNSN>B9+++5BJNNNNNMBH;4//---$$$$$$$---rrsrsrrsruuurzrrurrursruz~~r:# """$#$#$$%:;;',
    '<,+,,"%-$#$3314;;<BJ@,++(3441//-%$$$$$$$$$%$$$"$$$%-rsrsrsrsuurzrzurrururursuuz~~zI%  "#"$#$#.3342DY2$%-.-.-/3;3;33;8,((("#$$%$%$$%$#$#$$#$#$#$$#$%-srsrsrsruuuuuurrurursrsrrruzz|~|X:"  "#$#$%-##0)"%-%-../14;33411.+((,($----%-%$%$$$##$#$#$%$%$$-rrrsrsruur',
    'ururrrrsrrssrsssrruzzz~~zQ/"  ""$#$$""#%--%-./.1441/..$),+?2$%-%--%$%$%%$$#$$%$%$%--%$rpsnrrssuuruuurrrrrsrrsrrsrsrruzzz|~~uQ4#   ""%#$$%--%-./..-..--%#7?@*$-%----%$-$$%%$%$-%---$"" rrrsrpruurzrurrrrsnrsrrsrrsrsrrruuzuz|~~zXH."   ""#$%------.--%%$"#A)"%.',
    '--%----%$%$-%----$" "#Hrprprnrsuuuuuurrrnrprprprprrrrsrrrruuzzuzz~~|zXI/%"  """##%--$%$%%%#"##%-.././/-.--%$$#"   -Bnuurrrrrrpruuururrrnrnrrrprrnrprprsrsrrrruuuuuuz|~~~|uXM:--$$""""#$"$"$#$"$#$$$$##$"$""""$/Mr|~zrrnny|y|y|y|~~~p3%#%#%#%##%##%#%#%#%#%####',
    '####################&#%#%&#&##&#####&######!.Bu|||sssspppp|w|w||~~q<# "#%#%#%#%#%#%#&#%&####&#%&%&&)&#&2&!!#!&&%&&%&%&#&####&##&#&&##&#&&#&#!  .Pw|wsssprpy|w~~~V.  "#%#%#%%%#%#&%##%####&&&%&))))))).82002+)#&%&)))))))))))#&#####&##&##!##&%!   ;r|wsrsp|~~|',
    'B!  #%%%#%#%#%%%%%##%##"####)%)&)&)&&&*=J2252((&#&#&%&%))))*.**.))&&##!##!##&###&#&#  1nzspr~w<  "%%%%#%%#%%%%####&%)%&7DD?&#&&%&&&&&*66+52++((&!#&#&&%&%)))).)*101*))&#!##!##!#&#&#&#  4pzuB  #%%#%#%%#%%%%##%&)).)% 6iYYYD##&&&&* 0T022*2+0((+&#!&#&&%&&%)))',
    ').*)110*.*%&###!%##&#&#&&&  <| #%#%#%%%%%%%#&#%%)%)%)&)6ffYYYD&!&!&2966552*+++++(((#!##&#&&%&)&))))*)))*008**&##!#!##&#&%&%! .%%%%%%%%%%#%#%%%)%))))&%3ifYYYDD&!&)69FT22+22++++((((&"!#&&#&&&&%)&))&*2699555522(%&#!##&#&#&%)!%#%#%%%%##%%%%%%%)))&)&)1diYYYYE',
    '!&*8ACAA59CCT5(+++((((#!#!&&#&%&&&&&&)CC955575,575***&#!#&&#&&%&%%%%%%##%%%%%%&%&)&&&&#*Eg^YYDDY(!*>SF956(6CTC(++(((((#!#&##!&&#&&&*3ACEC75@ZZE777*003*)!##&&#&&%%%%%#%%.%#%#&%&&&#"!"*ffiZYYYDY7")*JUG55*&+5+++((+((((&&*()0*&&)*;LWUECC7CZ^ZTC,((*10801&&#&&',
    '%&%%%##%#%##%#&#&&&#&7D5>ff^YfYDDYY2)08OUA5+(((+++((+(++&#!252+*&*6=ACF^jTET^gCC?,&()***0380.&#&&%%%#%%$%%%%#!&&)%&&9YYYU_^^fYYDDYYD&9YZ^E5++((2+++(+(+("!25++((39956C9CTETYTE72(!&&()***00880)#&&#%%$%%##&&!%&%!)&>ZZYYYhfi^YYDDYYY2EYfi^75++(2+5+(*++*(555((',
    '+(9TCET7@C?,,+(+9& !&&&))***138;8)&#%%$%%##!)&%)&&*LRUZZYY^i^ifYDDD7YDfYYYiiAC9C55CC(&+2+22+5+!(C9C^TZZC?775,C7CT,0(!!&(&&)**008=;*#$%%# "&#)*&#)F`RROjcFY^iiiYYDDY2+YYfDYf62F5CC952+(0++55(((&TyjT^^^TETTTTCTC77CET7,77,+()*1038=<*$""##)%)*&#*RRN>NU^^FZfimj',
    'YYDDY?+YYYYYD*gF202+(*52+0+5=0())cTGCTjlogjm^E7,,,7?,,77,,,7C,&**303=<%##%%%&*>+*ORRLRLK^^jci^mmYDDDYYYDYYDY?*_9022052+25(*0+2(&(TjjCC^jcTjoC?C7,,75,,,C7,5,,,()*1038<#%%%&))"0FLRLJNR>Lc^j^jimmYYDDYYDYDYYf,89+2C5+*((9C2(*(+(&)cYZ^ECC7,CZC?CC,,,,,57C7,,5,,',
    ',&**338;#%#%))&)8JJLALRLARUc^cjmmmYDDDYiDDYYYf269+56+K25*0CC++**((&5T^jC?77CE^T?C?,,C,,7,7C,C,,55&)**03;%%&)%&)>L>JJLRR6LOO^e^^xyjYYDDDfYDDYY69+95958CT5((C5+()((+(&Z^E77777T^TC?CCC?C,7,7,77,+,C,&*110;%&%)))=A>LLL>L>LOUjmjcgvymYDDDYYfDYfZA2+99CC+5++((C5((',
    '(((((&9^C77,C7C?TEC?7CCCCC7,,,,CCE?,&)*103&))&.8L>>J>AJLL=OWgcjg^mwxYDDDYDYYY7(G255CTC95+0(&+5+((+(((&*TC7CCT?7,7?CC?7?C?7,C7,C,7C7+!)**13)%&)1FF>>J>RRJ>6JGjjm^TlwvYDDDYiiiY+*55++5C22C5++((5+(((((&!)CC?CTD7,,,,CTTCCCCC?C,C,,,,,(&))**3&))18ULJA>=LA==>>OcF',
    'TeUkwtYYDDYiYii9@792+9A+++C5++*5++(+++#!!9TC^T?,,+,,,Ccj^TDC,7C?,,,+(!&&*)10&).1=LA==38JAJLJJOA>>O`qpwYDD?ffYx[29C559KC2+(555+(+5++++0!!&&9T^C?,,+,,,T7JcEC?C,C7,,+(!!&&)))*%))=U>6880=LO=>>FKOFFZcbVqZYYDfYYmx5+A9CTTC2+(5C5+*(C+++2(!!&&*AjT,C,,,5,CC(GTCC?C',
    '?7,,& ! !!!!&0&&JUA8=>2=L\O6OFOFFACE^]BpifiYiDDmx@555CTTT982+CK5+*55++0&!&!&*8cT,,7,5,CC^jZC77C7,+!!!6UF+*86Og)1JA0*=FAFGFAOGATFA9AZEjOkfYYfiDDmxG52(59CcC9K9CTC2*2CCK&"!!!&&0Jc7?CCCTT^ggj^E77+&0=Ujvlm^@Cggh)3>8=>AGcmc^TZFAUF9=ATZjGOv^YffD?mxf=955C9TT958C',
    'TC85KCC(*6&&!!!&*JTCTT^c^^^^^j^ECjtljlvoxxmE7Egx.3J>LF99A\vy^ECF99=99AZjxARkliYYD[mm^TKTKT6AK502CT58+C2CT^CC+!!&)6T^^^^^j^cgcjjjTjmvvvvmvxxjE@^j*6>L620229^vvC9A669>69Tjyg01J_YYZGif[FO^cA+(25((0CC5+TCCC?CCZ2*AZ^^jcg^^cjjgjjjj^^jovxxxxxxjECZj0FOA2+252999GU',
    '^A9662669Zmx6*>RA@(SYY2+0KF522(58((2CCTCCC7CCCETE^^^^cmvjcjjj^c^jclT_lmxxxvxxvZ?Ej9UO582@92A92=AKA>669668T^jA!)*62&Gfi9+2WTWcK9555(25CCC?CCCETEZ^TZ^j^jtjmj^cjj^cmjgEjxvxvjvxxZC7jFo^66+9@6AA69=26698626>ZExe!!8622,@[O5O|t|wttoW+(C+CCCCCTE^^Z^^^^^cjjjjwmjgj',
    'mg^j^TE^mxxvxxxxgE7jGxj20059599==26=>666669ACxm0!*2++!!8OO|wowttt|zW++cK,CTZTZ^^^cgjjcg^jo^lxl^jjgCOA>ZTgjvxvvx_UC,gWhF0+09G5AA62966666266ATZmxA!!!&&)*1L|ttTt|tTcttoKWTT^T^^cjjcj^jjjj^^jjjjO9TUFA[^G@EgxvxmvxdFE7^UJ6+025[A6F^A662665665CECiye!&&&**308tccct',
    'wcTCcttcTcTT^^jjvlmjlcjjjm^^jj^OF=8Ag^Z^^@ZvmjlljWkZ,@OJ682965999F99662285229@EEjl*!)*110;tcctotcTtCWztzc^T^T^^jjvxmjmvjjvg^^T^jU_ZjgZCZ^7?jljjj^\RS7@`L928968202599226266666ACEjj6!&.**;xtoottocoTKcoo|wTcj^^^^cmlvvvjjlgjg^^^^U^_ETg^^697^vjjcjmFJ@,OR>66666',
    '66699@9596695995C@^yF&)*03JcTtttoccoCccot|tcjjlojj^cvvxcjcjjjjT^T^UA\OAGFA=@7ZgjjmjjFUG+ORJ6886669=A^vj^T565697@ET_yg0&.1=cToooocccTWoWt||ocgjcmvvm^mOJL_mjjjjZZEZe9=F926_g^?CZ^Tmj92\G+RL>6>9=69665TFU^F95265@T^ZGxE>08RoccccTTccTczoot|~cj^jjjvvxjj\\vjjj^cZ',
    'TEZTEA@GFFZ[^Z77E^G_AA86J,NVA=>A99=999AFTjC262526755Z@9octtoocoocTcttotott|tomomljjvxo^^x^^^vgg^GZEEZ^@FGZ^jZZE,7EUL8JUAA5RRL9>AFA9G^ggTZj@0+266295@T7OtTcocTccttoocccWco|tcjjmvvjojvjjcg_ejcGT^@FA@ZZA@@GAU56@,7C780JBS65JRNA9>A9Ajjc^gjT22022989@@52OcTTTTCt',
    'wootoocTTco|o^cjjjvvjjjvv^FvlFAL89^EFGT^>(+50=877,7@703>2>A5R`RR>=9=K^mj^^T62022622@Z726c^CTToT||ow|tTTTWczzc^TgojvmgjTjvjFhvO>A=AZ2AZEFF+F59>26@,,7,(AG6FA7VaRRRNRLN>OTF5202002526959CAoTTcoTWKTTTWcCtoKKttc^^^jjmjT^Fmmxj^cmJ>LS2(9[ZEZ5@72>>@A7,,,2@EZE77P`',
    '`RNRLRLJLLJ>=82026265555AAWococCTTTcTTKTTcKWtoo^tjjjT^A`UK^jvj^vFSSSE@6GE^^@AG66E26,,(,6A@E@@FBaRRRRNRNLJ>BJ>B>2*9222656AKdootcottwtoTCCTWQoocjj^ojjFF0Sj^^^oxgjxjU8Gf@GCZ^@>EA@@26,,((,2@7=BN1<naRRRRRRNLJJ8>R>09A26225C=8<<otcct|wtotWCKowtxcg^^c^^FJU`mg^gj',
    'l^mgg^GE@[7EjZ96GF@E@7,+,,0<BNSR.13VaRRRNLNLJN>>A6=86F99@@*!)).R|wct~to||WoCcooxxg^T^jcEFmhmj^j^vg^mm^ZZTE77j\F9UGEEE77,>=BNSa`)..11NaLLRLNJLLJ>>AG626=96)!!%3Wootto~|o||ttcWc^jxxj^^T^jTjjjoj^Tj^jjTG^^YT@@^mE@FEZ^E70:;BNVdN&#/./.1HNJJ>LJJJA>>690.&##!!#)3c',
    'ttctoc~|tzz|oWCoj^vxvc^^Tvg^jjlj^^^^c^Zj^^^EC?^j^@GGZE714<NRdV1##&:4/..%/3BRLLA>LF90%&#&&&#&)1<ooKo~to|~ccz||oTToojvv\WZOU^^jovjg^TUcjj^^gc^@C^lT[_^^O13BLSV=%#&#&1::1/..-..4333;80)%&&)&&&#&)RcWKowoo|wtWcot|tcKBO9ALN`VWW^jjbORN`OOkoORNVpqobqmvdJ<1;JRRB)##',
    '&%&%%.4H:4.1.........))))%)%&&.;WTcTTwz|wt~tz|WKWtoM"<"#.13<;30.&)..31#0)#)..4HNB<M;11;NRRB)##&#&%%)..%.3;:41/1.1....*0.)))&%&&!%Oocooo||oz|~|TCTWtcWt!!#!#"!"!"!!*&!#!#&)%890*%.113BVV`<)!#&#&%)%&)....-.3:;34111111..*)))))&&#1RKctto|wott|KWcWW|cttB %%&&#&',
    '#!%#8N#))..1.13Oj3;BPapR;)###%&%%)%)%)........4;;;:1111.*...))))&&&! NtWc;1r||cTotcTKcotw3 &#%&##)))%&))..111333JPVbnN3%###&%%%)%)%).)..........14;H;:131.1*.*))))))%&&#.11X~oCcooTCTToot<")%&%&)%.....11133;BNPaaN;)#"#&%&%%&%)%)%).%.............1:;;:331111',
    '.*.)))))133IVoWTWTcccccccto3#).)%....111333;<NPRVN;.%###&%%#%&%%)%)).%" ....././.1/.1...133;:331111111WJ=VVcccTTTTooWWoootw3%...1111333;<BNRNN<3)###&#&%%&%&%%)%%).%#  I.........../.....%..133;;;88;<JNaccTTTTTTTTcTCottto..111333<<BNNPJ<3.%##%%&%%%%%&%%%)%',
    ')).%#" :z~%%......1./..1.....%%%%)113<JVcccTTTTTTTTWccoWToooW:;HBBMNNBB<;1.%##%&%%&%%&%&%)%%)%)..%#  4u~us:##..././..1........))%)&&&1<OTcTTTTTCKTWKXXoztccoWI<<<;11.%%###&%%&%%%)%)%%)%%%)%)..%"  :u~zsss~s3"#%..1..../.....)%.).)%).BTTTTCCTC0-%-188K8KKoK$$',
    '&#######&%&%%%)%%)%%)%)%%))%..)#   Hz~|sssss~~~r<%#%%../1..1......%)))&&.KcTTTC*)-0%#&#%#"$$--#%%%%&%%)%%%%)%%%%&%)%.%.)...)%   -Q~~zsrsssss|||~~~P1##%.........%.)%)%)&%.9C+*."##%%#%#%%%%#%#)%%&%%%%%%%)%%)%)%)%%).)..%%   "Hn|~urrssssssp|||||~~~uM.##%....',
    '..)%.%%%%%&#######&%&#&%&%&%%&%%%%%%%%%%&%%%)%%)%).)...%#   "4n|~|zrnprprprprp|||||||~~~~uM1%#%%)-)-)%.%%&#%#%#%&%#%#%%%%#%%%%%%%&%%&%%)%))%).)...%%#"   %Hn|~~zzsrprpspnssspsz||||||||~~~~~|aH1.%%#%%%%&%%%%&%#%&%&%&%&%%%%%%)%%%%%%)%).%%.%%%%##"""%:Xu~~~zz',
    'usrppnprnrnXpnspH:IH4:rzzzuuuuzuzzzzuzuzuuuz|~~|rXM3.....)...........).....*....*..*..SU\U_gUFUG[[Z@E_+@qussssss:IIIQIr|uzuuzuwuuuwuuuuuw|~~uX</&##%).%)%..)..)..*....*1**1.*1*.1)1*.1gGU[ZGE@E@EE@@GE2fGuuspsss:I/IQQzzzuuuuuzuzuzuuw|~|sB1# ##%)%%%%%%.)....',
    '1.%..1.1.1.1*1.11*1111*8gGGE@@GEF@EG[EZ6e[7Fuw|tss/IIIIQ|uzuuuuwuwuwu|~|pB.""#%).%%%%%&!#.%...%;jG61..)11*.).)1*.010031=_f[FGGGG7@ZGG__(qxE,*:Vs||/IIIQrzuzuuuuuuzz~|uB. "#%.%)%%)%.)+(!!%1...1eU59F9=<;<><JSAFLL>JB>J=]vggg[gf_[llhhme&]y_G2*))<n::IIQrzuuuuu',
    'uz|~wP1" %%.%%%%%...10)(+(&)13;<*J\206@f_[SS`lh[[_jeUUSSRSk\vxvvxxxmmmhem[9][lG*8L*3IIIIQtuzuuuz||s<# #%.%%%.%.%..1880+,(((+!&=2(!(dUAAFU__gklvhU[ej^OFOeOOdvwyyvhyxvhF]ymU97ASP][@ErQQIQzuuuu||a1" %.-%%.%.%%..18=82+2552+2((++(( 3yl`dL>8LdvoG9ehvvv_G[govvx',
    '~yvjhhxjhU[Ux[6>SG6FZErQ:Irztz||P.""%.-%%.%-%%%-%1=8+(&&055+*259+5+(!!JL28JL93=OUTF^meWxc@\[hxvwwywm@]v_hG5+7y]_Z?26GGQ4/Qtz||X%""%.%-%%%%%#%-.1;B>2++(!+2+++*52((2+(( =O\TTCAOdc^TGhleoeZe_\ovtqwxvvkG@FAF,+FmZEG2*AAI//Q||r."#%.%-%.%-%$%8JKC99cL5,++(&+0++2',
    '5++&+(*+!>ctUTA(Kvo\ceclovh^\_ghxyk_\_vl[@F[[UGg_ZUF*#6]rI/z|H""%%%-%.%%%%$1FTT9K55KWGC5,+(++2+275+(((*02ccc\cC*KvtlcvtwlovhcggG\kvG[Z[jll_h_hi7_hhA2+]xXIQr-"%%-%-%%%%%.4JKKTWKTK25TcTT9599952++5+0()(0KtUFccOOWo`olWetvovl^\_^F,G^AGU_gjlhlhg,AyAA@AdlXQ4$$%',
    '%%%%-%%-.3<W^COWcOTKKKKojG2259C9++05*(*0*09toWccccwkdyyeOkkttxh^cg[\gFGkeghlwje[ZE(y[SS]7Gr4$$%%%-%-)-%/BNOWTKTW^TWWccWAo++229C5++*95*05*0>ttvovtxwckyxo`tkqvxtg_^gj[Elg\cjlx_^g[@6ylllh77-"$%$%-%%-%-/LRNO^OOWWcWWocc2+c>+*25C95C05C0=8889tytttwwtlckvdoxokol',
    'xv^\_EEZgjU[hlvZ[_^GSxllyv@,#$%-%%%-%$-/JRLRKTWTWccWcoot622+2AWK*5FC6)KK59=KJtywyytbotvottyt`dqjcvvj^F^[Gj_hhomFZ_jULyvvxvf@%$%$%-%$$%/<RJNROTcbcUcokoWtc2+29twtJ8KFKK=KKKJKWwt`woOOqwwwwvocdbvhgjyvZGZZGdvvjlvjgGhlkvvlwvG7%%$%%%$$$-4LJJLROK`cWWootT7TWoAKTc',
    'oottWWtto`RORWoxteF9E@KlywomvvcteGc[x~yvvleljlvlxgUGGUvytvyyG@$%%-%$#$%/<JJJNN`O>LcottTTtTcotoocccooopobotoWVbwwd95Olc7LtchxxxcvoE[hv|xx|yyvg^lv_UOF9GGvyv|y[Z%-$%$"$$-/>JFJJNRbWcoottWWtooootootsttWoWncs|WWocpW5FxxxGCqoclvocvwgEGyxvvyymjggjjTFOOA^[Eew~x_G',
    '%$%$$$$-.;FYY??LNOZvwwwytcttttootwww|oooaocoooWtVWd9FxxhCFwxocchov||v[wyvjvyvj^jcggGFFGGGGE_yx_[%%$"$"$$3SfEDDDENffZm|wwtoxttwtwtw|wwooowtoozwoobocW99FT@cwwvvttvwwx||yvvgj|x\F^glmgE[\[GGF7,dl[%%$"$$$1>FZ?DDDEAawc[v|wctttwtww||t|ttwwztoooottocoWWFGTdtktot',
    'xotywxwyyvjcgwy\F^Uly~vZ[[[@952,@_-$$$""1YYYZZ?DYYZkwoo|wttttttwwwwtcoWtttwwtbtootottobtttvcOqOF`Odtvwx|~xjg^x~_Gh\gUgyy[GhhF620,E$"""/<EYZEfi@DEYfjvtwwttttttwtt|tWtocottw~wcoztooWttWtyyb`kwSLebvvvwy|~ylc[vyoZjUGGZ_yyhGZ^22602")52ASZfYZifYEYZf^mv||ywwttw',
    'wtw|wWotocWw|totowtotcotop|wtvxtvwywwtyy||~|x_^gxxlv@GEAGvwxhEEE60)6%DYDDGffZfiffZYfZfjmy||ytow|w|||~ooootow|wcowttttWtwoo||wtxwywwxwyw||wyyv\GUxwyxG@[[gvxlxl^E5((Z0DDDDEffZZmffffffgjmxyocoty||||w|coWootttwtcttootoWo|Ww|wwwytywwy|||wuwwwgUElwvv^G_ggvljhg',
    'jA7E+@8DDDDEiii?giiif^ffgjmvocowwwttootccccotottwwtttuotWWoot||ww|tq|y|wwqolqtvhcFgywl_g[[gvvg^__xFZE+DEYYGDZimfEmifif^f^mmltccottwtwwtcTctoo|owwwttoototttouwww|whW\W_UUUU\\cllg^UyylUG^Ujx^FEUlyygf[DEfYYDGmmmDfjigi^i^imotooytww|ttt|cFcot|twwwotttttMWtrtw',
    'wwlo\ldOUcec`Wllvv^U_yyvZFFgelcGUw|~yl_[D@fYGYDfxm[Yigiji^i^mvotwootwwtt|tOTToottto|t|ttuwK4tozothoqc`dOO\OAFFOOcxhTGc~lFGZlhvv_wyy|xSFgDDGfYYGYmmiEiigimf^ijvtwtoctwtt||~oTcccw|tWW|wtzttoHWtwoc`\teO``OA99AA9AAOj_[[|vGGZ\hw|y|y|ylAA[D?EffDf@ixmZfmigmji^il',
    'tocwwt||||~|Toooooo|tK5oo||tttttwobOOlbOdUO99999AA9A\_G@xvGZGZ\y|wyywylFUgDD@ffYYYGmxffijimxfggjoWWctttww||ococowwowowcooottttoztwtkqoU`bwL299999AA9OgF@lxGGEG[wywywy|heU_?D@fiSYGYmxifmmgmxj^ijmtttcow|tttotobcWt|wowotoowwtzttttqbckd`ho925999A9A9AlgG[vGEGE',
    '[v|ywwy|yGFFDDD@ifYfYfxmfimijxmi^jjw|wtww|tw|oTow|ctwotwocooottt|onstbdWUOLS+256999A9A9djGUvGZ[EFFw|xvy|yAGFD@D@ifYSY;Jmfijjimxgctwmx||wwww||cKco|wwtwtwoccooWowwoabpo``AAO`22266999A99Ox__xUGGEE2e||yw|wG@\DDDD]iYfFRBN^jmmjmmmbotwvxyw||~|woccowtttwttWoWWco',
    'ttrVWVapcd6ASA222256999AAAlxwy[E9EG+S~y|y||x\E?@DFYlfYfSWNPcmmjmxjtpottwxmvx|txyw|ywssosssttcouw|oVVPRVakbALA>+222266699A9Okoe_AA9E(9yywyyzy|l@DDYSifSYfUWMVcmmmmjmxtotttvvxxvvmvxxxwwtpbppoaoutnPPKNNRRbo>FL6++222226999A9AUJ[F97E2,syy|wuwyw?DSDDeffff[WRVVb',
    'mmxjtv|woottxomvmvmvvvmxxvnbanbnWVPKNPJKNRVdLA]6+222222269>9AAO9>Z99Y@(p|ywutuvl@DDSffiSffidWWaWrvmmosw|wsotsaV`VR``bbkllvvoaWVVVPKNNJNJNLR`A6O222222222269A9AOA6G9@fA,dzywswSde?@DYSfifffhctoPWaotvpooz||tWootwtbaVV`RRR`\`PPRPKNNNJJJNJNNtL6A2+020202022=9AA',
    'ATAEAEGG@dswqbd>b~@?DDfffSfimmtwoWXWXowsoot||oWWnoztwwtwttopbpaWNJBBJJJJJJNJRqO>F22+*(0+2022699AAFOh[f@E]npppelq|bS?@DSfffS`klvw|tWaWXoztsosw|nWWWawwtttsosttttwtosbRN><J>JJL``9A0++*(*002002699>FA0ALFSndnpqwq`L>S?D@DSf]RWWboou||tnWWXt|zttwwtWaWn|||wwwttts',
    'tostwtwttbVNJJRbL6>2+*&(*2+2+22862228*0;naVaapbRLLLLS@?D]ffeRWacaWWnt||taWQoWKz|t|toWKWutzw|w||w|wwttttottwttRNbd6AASF+(2522202020* )8209SVd`OLLFLAJA?D]ffhlqbaWaaWaWWszwtWKKKKz|z|toWWWroWnWVVcstww|wwwtttot`Lbb99AS`S+622222+0+(!0>2+0+Rk`ROLLJ>=L<Ffffkikqq',
    'qbWaaWnWWoz|s=WWKKu|||zoWWWtcKroVB=<JPWnttwwwww`NVOF>A>]yJ22220+*&!)8A+6G0FdO`UdUFJKbp33>]mekkdp]q_\bnWXcrtt|o<WWWKr|||toQWWoQttttrWP=;==MPVbosRJLU]AelllUL+0+0*080AF9666+vvhhlhkobpba11.3N]]X]]adghlotWPWott|uKKWWKX|||oWWQWoztutwwttoN=88=<JJ>JN``9AUUUF\A99',
    '>LOFFFO6S6(*ppqppba`VRNN%.../HS]VV]]llvlvzoXWrot|zKMWWKW||zoWKKz||ttttttuwtoV>=>B>JNRO5@FAFAA9A9AGF]LLk>d6!(RVPRPRNJJJNN$%%%%-4MS]PSVSapstwtnWXWo||KKrWQWz|tWXKWtoooKWztttttta=JJJJJRO\de97ALAUF&]dS!(SR606(BNJNJJJBNNL<%$$%%%$-:PSVRVRptssuutrWXWz|XKWcWWtzoK',
    'WQouttWr|wzwtoWV>BJBJNRRASh>++6S]R6`kb5>(A(*66BBBBBBJNL<1.#%%$%-%%$/HNSVRbuwutztusoXWt|WKWWKXz|WKWKrWXXWrostztoPJJJJJNN`0LUxS6+=2+S`(6q`!`626BBBB>BNL<1.11$%$%$%%-%%$/HNVRPVnoruzzztrWrtrBWWKr||WKWKXKPPPVaapppNJBJBJJRRG9!Jl]6L+56L>0`kJq>!8N<<JNJ;1.1/11#$%$',
    '%%%-%-%%$-:MVRPNPKXWrtztrWtoQWWWouzKKKKQKMKMKPPPPJBJ>JJJNSA\6+5RL]62Sq]bd=SV=1B;>B<31../1111$%$%%$%$%%-%%%%-4BPWVPPPPPartsrooKXWWWooK=KrWaaWVVWVKB>BJBNJNF9JqSRLSb0(d`JJJkR=MB8;31.../111/11)%#$%%$%%-%%-%%$#%-:PVWVVVVVanouroWIWWWKWrtttoorooooWNJJJJJNNVS6RJ',
    'JNLb`VLNppaVB;;31....111./11/1&%%%$%%%%%%%%-%%-%$#%/HPVWaVVanrouoWBWWWKXurtroroorcWMJBBJBJNNV`abnsppsrnVMI<;:1.....1/./.11/111;.))%$%$%$-%$%%%-%%%%$##/:MVWnWnrrttWWXoWWWrzuttutsoaBBBBBJBNNNPPPPNPMB<;:341.%.....1..1.1/1.1/1331)).%%$%%-%%$%$%%-$%%%###.4BMK',
    'VVXrK:BKoWKKKQXXXPXPB<BBBBBB<BBB<<H;:441.-%.%./../././.1/.1/14.%333:1))).%$%$%%%%%%$%%$%%-%%%%1;==<=;/:KBKWK=//1443:;;;;;;;:;3441/..%%%-..........1..1..1.1..%#.3333;;1.%)%%%$%%$%%%#%%%$%%$%.%.38;8=K<PKK5C8---%-.-.-.-.-%.%%%%%%.%...........1/...../1./%%#.',
    '3B13133:;;3.)..%$%$%$%%$%%%$%%%%-..3==8;==B=5K-$%%%%#%%%%%%%%%.%....................1/.1..##%3<8;<13133333;;31).).%$%$%#%$%%#%$%%%-.13;8=;83*$$%%%%%%-%-%%..%.-..%.%.%.%..%......./....%##.<NPM13333333;33331131*.)%%%#$%#%$%%$%%%%%..11.%#$"$&$%%%%%%%%.%%-.%',
    ')%-.%.-...-...-.../..%%#%.;MXVMB;333110333;;;3433431;<))%%#%##$#%$#%$%%###"###%#%%#%%%%%%%%%%%%.-.%.%..%.%.....-.%%#%.1;MMPPPMB<18;31113333331311314]znN;3*)%.%%#$###$##$%#%$%#%#%%%%%%%%%%%-%.%%%-%.%.%..%-%%%%%).3;<:MPMBBMB<<3;;;0333383331111111nunn]nVN<3',
    '01*..)%%%%#%#%#%%%%#%%%%%%%-%%)%%%-%.%-%.%.%...133BMMMH:44NM<B<B<>3;<;|w|w|w|w|wzww|~~~wp`>>0)&&&&&&!&&&&&&&&&&&&*3*)(&!(akkkklS6mllhllxy\SlySExwyykSFF][_[Fezuzuwuzuu|y|w|yzywzy|~ywbL8*)&!!&&&&&!)*!&&!&(&(&&&&*0*&&!)yyyxyxm@AmS]xl]pxmexyv@j~qxdSS[S[_e]Ny',
    'zuwuuwwu|w|w|w||w|~ypJ8)&!!&&&&&&(&!*m> 6_!&&&&(6+*?+&!&Aypxyxxi[LxxS\m]VqlEEyyhCyyl]kS6ASixv*&k~uwuwuuz|y|y|w|~~tV6*&!!&&&&&&&(&&&*[EA)G^2!&&&22+272&2AxwVqxyv]hekylh>Fex],,777y~xSdkF]x~yh,?++xzzzuzwu|w|w|~yqJ0!!!!&&&&&&&(&&()*S@6F6G@G!&&(2+22@A8]hkkvvqS',
    'SF]S]lxeLSASle@TcTECAAxS<fFF7,,??(]~zwwzzw|w|~|qJ*!!&*!&&&&&&(&&(&&)>E+@_F7@Z&+6266@SA6]lx]]dxvSil]G7kxF6SS]lxywhTTC999>6]E,?gZ??+,F||zuwz|~|qJ0!!!&P<!&&&&&&&&(&&(0F+,A_F,@7*+22@316SAex]]Spxe6]y]]_vkeA6SkkyxocTT6229]]dld\SvT,,,(9y|uws~qR0!!!!&)N=!&&&&!0)',
    '&&()0S@,@G_FF772()266S6SSeqe]klklA6mmlzySvSSSS]ywbOTF202KvsxvdF_l,?772+5y~uaa6&!&&&&*NM3()&&()kS!(&&AE277GgUj@,@0*26Af;S]kvq]]mkxeSSelxy]S]]SSdy|ywwtpKJbyyyy]h[7@C9255+5k~w*!&&&!*62)3];*&()6h[!!&8F,52,g_gj^,E6*0SS46S]kqvhmqv]]]fe]qqS]yqSdx|~y|yywq~yvbyle',
    '_Efj52\vm9,(du&&&&!!0666#1M8!(*L@G)!8G227,@m\[l@,@**06S.AASlzykkxxdSS]]]xqNmyv]]]yywyqlxqyyvqhefF^mtA2Avy\2+>w&&!118@S6SA*13!&1A,9*&A,7,76mlEAm@,E0*06DSSAAezyqkkxxeSSSezyyv]emm]eyu~yqvsLjx]@m@EilxoC259595Oy&&&!)*)6fffD72&&>@2A&LS+7,6myG@GxE+@2)6D6fS3><kz',
    '|qdqxv]S6SS]vyyyyxlFly~|wq|pAD?,E@E^vtxtcA995+9J&!&2A)*GS7@E@@E*SA6[FmG2@Gfj_^@AxZ,7EfE27?f;>S<dyydeqvv]]S][Se~yyykAv~~uxkvxy7?,,?EZjywxocO52G&(&&*+0fS@,7EG7@G8[6GfGU[[i^EEG@GZh@77E@E@7S6.6YSA]qye]UGxlheSGSed]ylSlwy|y]]Eqd,??C7ET^gcO96Fh2!!&&!0A[7,7@7@@[',
    '[GEfg[UgF@G@@Z7@@G@@[EEf@@G00>6@YE0;Lvk[,ZykSS[i\\\x]_xyz~xpl]hv,?CEEE@7779Fhl0 &&!)>Ef@777+7feFFE7EGZvg^FETZGG^GZF^G7EZ@+6fif0,7@**8RwhE,mxSGmm]Shx]lhkxyzkk\mb7??^Z7GeddhlS)!&&&3Gf@@77@DFfl_AF,+7?@EZZ^UG^ZEGZ^g^^[Egfjxy[SF,76*08=kyc??gx_ex\Sl__e]]qyqd]e',
    'l9ZC@@7@hkll`1!!&&&&v9[@2E5ZffGggGg5+,,7,77EZEmjT,7ECFTgjhejj_fee7Y1))08>vw^77EEkymkh[emeSUkvkSl@FgZ?7@[lv`0!!&&&&&&UG^@EGiZE@G^Z^jmjE7,,,,,,7Eexve\U\_hU\^gG@Gg57680)*08Jtt_^?,?Zlx_]exv_U]kkkyR[Z77Zjk`8&!&&&&&&&&9^Glj^E,@E@@@5+GyyxgZ7+,,7@E@l~~yhg[gjcjvj',
    'g@+71>8!&)*0=ktT7??7E^i]SShdS\]dnz]77@^9=0<**>0&&&&&&&\_vlZ@++@m[E27Z_ltvvxj^E,?777E[vlgcjc^gxv_2+7#&AA2(&*08Lyd9???C?EZSSSdAL]qsuSGll0!&3J*=V8*&)&&&&RlgG77+,fevvZ[h\gGZGGGTghF77E^Evym^_^F^g2((,60A++@6&(*2=vdT7C,???EZlbdLAevuqmqJ&!!&)0&=V800@2)*0A[G7@EZj',
    'jG[UjgvvmFGFFZ,EE^ZZE@@@^kvlhy\((,,EJj5(2,*&(*08`l\F??,?C?EZhv]UmqqS;&!!&!&!&)00066A6220xxUEgZEZE^ETgT[jcmjvjvE@++7^@,77,7Cvyy++*,@jmF(+5+&())**=v\c5?,??CEE7U_dL1)#!!&&&!&0000*02ASf.62*=jZEZ^EEZ^^llGUGGGggg^E7777,ZG,?7,@yA+0,@@lG(++2&)()((*0`k\c,+,7?,Cgv',
    'L)!!!&&)&&&!*;31)&06SfS.16 F^EEEEE@,7E^xG^O@9G^^GZTEZZGjmZCEEge!+,7Ee_+((2(&&(&())*8kUAOC(,7^v`0!!&&)&&&&&!&)8*&&*2@S<]SA0^E,,,,,,,,?7ExqvgGGC^A7@7ZZ^^ECjUEhxe+2,@vy@+0+52!&&()()()8Ohch^ccb8!!&&&&&&&&&&&!! ! !(02SSSS<%jEE@7,,,7EE7Clxvxxll\GC@7EEZE7Z_mFke',
    'mj^7v~l,2++FY@(&)&)(&(**JOLJ8)!!&&&&&&&&&&!!!#0*226AS66SSS3)_^^EE@7@EYEZmvlcejhvmjljggiZEgy_jjUUgjG\xx^5,(5g+(&(&&(&&&&&!!!!!!&&!&!!&!!!!)*>>Z^^^GhxxxA6SS;66AU[Z^Y@E@E^cbh\UTZ^UGUhelvglt~yhg^gG^[_mvg@,+F0!!&&&(&&&&&&&&&&&&!!!!)(!!8S>9E@,?^jtolmlm]6633>!&',
    '06AO^^^^^EEeokxleGUC[^UET[@ZlyvjkU7jG7Ujj^7?0!&&&&&&&&&)&&&&&!&&*338EgU]vxmhmeF@^twtoWOAJS716a*(&&&(*6hjEZZ^gLNtwyy_lcgOGG7dvZ^Ge^EfE9JUoiZ5!&&&&(&&&(&&&&&&&*6AFEEZ^E^xedhS>]m7ZwxtocOJ<A?,SP**((&()8evT@ET^j0)NpvTlxl_cZGe_ZEZgEEZ7EE96*!!&(&&&&&(&!&&)67AGE',
    '??E77ETF_hSemdSm],DtxwccW`K+,?58******8]Gev^Z@U^dB`@,,7v~~xdc^^^@gZEZ^,EEE@L6!&!&&&&&&*6A][E??EET_dOSSdle]Sexl]]S]7?jjyxvvv^7,,2*****0B_T_Nkx^Tjl^@7@7^vtwyyyvgEZZ@fm^,EE^U^^(J6!&(*0>]F7Y^?,D^xmhdS]Sede]]Sk]qxmx@,?Tyyxxlvy[,+*****8]ZE^0*bvmjC57EZgxlUU\oyx',
    'G,E@7^mE(?Uj`97Zgj&&02LqA+,DgD,,jxhej[vvSh]e]lqdS]SkS,,^yyvvx]NqF,00**0NhFE^8)<vlZGZ^gjcvoqvvwycE7E7ZZGg7@xvU57Eg7A!*<]e+(,7^T?,TxlghvyldSlqqmv]]q]p],,Tyyxyxk]qv7*0008][7EGSN`UECE[vj>1<Rpvhvy[Z,mymjEg^Aylv,7@Z,E>LFUm6(,?^E?,?yjhlxymeeyqyxlkMSq]v??^~xkxxv',
    'xxz@0**0JeG7@^yj@EE@^gTgWLVpxccv_gZ,yyjj_lFFyxj7,,^@^iZ7Zx[(+7TY?,,jxmlxyx]e]kxzvmS:kqd_vxvx]]xxqqpA2*08Sl@5Fmj@@@Zvy\TZ^^\hlklh7Z@FyUmlg[,Gjxh,7@E[j@77Exj+(??TC?,7yxxyy~yddnvyxve]]vqexxdxxxxbbkOW6*0<][7Ej_E@@^O=txggjjgUcvvT7^@ZG7^vZ7,^FOg,,E_v^,?7Gvv7(7',
    '?TY?,,Cyuxwv~|l]]xqxuqkvkxxvkxxvppxoUT600NeF@Gv^@T^R;Llvj^TGTlyyhE@Z@E75,7jE,?GlU+@ElvE7Z?>lvT(,?,T?,??w~kkcOvqknkqqyyxxyxvlqyyypttcWA2*;]GEEElkUjhSjjF^^^9^xyyyvGF@E@@9@2+77,7^G,ihx^7?E96]yg++???T???ovckcCF]yvlvxqx|yqplvlyyytqocL*&8dk7@EFTvmo^Ugm^GGT_xkk',
    'vye__FG^E@EE@,7?@7Ej>dxEC7728Sxx@(,?,?TC?ocyv^KKCxyxzyqxqVS]]kev|~wto\WK8NqA5@GEGxvZUCETZGcxlG@FlydjvUTGEZZE@E6@ZE^@)kv@,E,A_7@gj+,??7CTColyt99CKxyy|~~kSP]nkkmexyytoWT`<S]7@ZGGgOlcgjG^cvxlEAT[^vlkgTFUT\E777@EEjm0*hmE,7@k@,7,jC(,?C?T^ttx\>KCkyyyzyxPMS]]]]',
    ']]xyyvbdkvJVU7[[[gd0;LJjxyxh[gcgj7Ux^@_gFGUTZE^ZE?ZZ9 *kj^,7g9(2+7y^+???CTlojcTWTOyyyyuyaSnvqk]]nSkxxheSvdBeGUgZ[lxjGFdkvcZFU^ZjC(\vx^F^cG^UF7@Z^E?,?@=vUG+EF(55,Ey_,+7C?^ojoWT`byyyyqyypqSSS]qmm]Mekee]vm=lFiZTG>olGhll^FGTUTZ^7,ETjv^^_\T^FC7C^iZ@77gyFEZ7++',
    '7,E9pvC+,??C^Tovocx~yyyxqSp]>6S]mxk]k]]S>Smm&BNUU6&3]hvo[cGU^_^gT7@@GEZk_g_GGUG@EGC@^E,+GwFgF(+257516xj,,,??CECZtyyxy~vqyd]]SF]myxlexuSS66Sf))***1SvjjcU[G[c[T@9Uh_^^^_jwjgT[jTF9EZ@EZ5(G|yG(++7,5013`lF+,?,?CD,jyxyxyqmxx]mi]lxxyv]xzxleSF7*)*10exjc^FZU^TZE@',
    'Gkyy\GG^dR<Vxjg^_ZECCZ@E@,9yy+((7E@()<N8khC,,?,?T?cyyxyyvqyqqlm]lxxyvdkkqyqS7?)*)**]v__UTZTZ^UevyyywF,57@@61MplUET[@@TEEG,@x,++,C@+!&)30NvcC,?C?C?T^g_vxyvxqqlm]hkqvyvleevS@@?*)))&8mjt^^ZG98;=PqqlxU97A@CYZE\vx^^g\E^gZmFF@+(,5,2!!()01]wvZ,??,?C?TETZjxxxxqk',
    ']SeqeehyxxvS7Gf@**)))&\xj_F63*)08Lbkglg@@75EC57@7@\mmlg^>56l^++,,,,)***&03SwqE?,?C??CDEE?CZlkqylxA@G7@@FF]m]f]h_***)(&*0888300*8BdbjUThj^F@5522,97EA@7^=  1l@+,5575>8;<301Lqqc?C??,C?CEC?77EFGvxvSGE@GGEG[[]_[[U*)*)03)&&0;=680*8Bdv^GG^cgdG@@25759,,+@E7*0kE,',
    '7@770=31<<30Bvqd7,CC?CCEZEEC?C@ZgAeG@@G[[EEGGGSFAF1**)1<3)))*0<==80*1JkjT@@CF\\U@776++E77,7@@Gk@@+,0 **.1(10;qqcT7?CTD^^T^^^^Z^j@7U\[FEGUE6,AFGSSl0***3310*())*3=<=8010>FO[^^GUclh[@@E,75,,+E?qlZZA)!!!+)&)3*b|dh@CZ^TCZZT@GjTG[A@Feqkd\FGAFSUS]qk11**)660*2*)',
    '*)*0<>>=81*008>Ovmlhlv^Z@7755,7@Z@G^GEF+,,606*1V~keU@ZZE@E9[UFFU\^FG]]wkpvUOee]]S8#B001)0SS026)***)**18>>><83*)3bvgTUZG_h^G@77+@E@7,7@7++,+)0)*BwqdkG@2@G[gkeok\\\O]Lvxqdbld]SA>A6%&301*)3S]B6;))**)**)188=>>>=88Uh^jThvo_[ZE@7E@7,7,,,670##*1<Ma|d`FA77GG\\dh',
    'h_dO]]<B`SeRJP;&0010%&301**%1:3]3)*)**)**))*816>>J>LShv_Ul_GGEC@7@777+,77*262660NPVzxA>kA@AFGU_\``dRL13.1%1)!3.##%%%%#3001*33;<;)*********)*<))*08=SSS]xjjxGZUEEZE7,(+@7*2SSAA>>NSqubbv`UGFAUd`Rd`>.!!4*%)&&%&&)&)%%#)*13*<PBB1*)**)*.*)1;*3<3)))))**0ASS\veZ[',
    'ZEEZ7+7f[66fSfS>SSMnaN<*<U\`U]\`>N0#!&&)&%&&%&)%&&)%##0F]3)*BB8*)**.******)8;3<;*<***))<6660)>SLRFF^@5SFA@ASS<A;1*8N<3;)!%0303*)#!&&%&)%))))&)&)%&%#&A6 J\J*&)))*.***)*.****1<3&*6B)&8B8A661##*::41)6600S6333S;33*0)B<<)&)#!#&&&))%)&)&)&&%&)&%&&##0A& Xu<A]=)',
    ')***)*)****)**))<;1)<N33)%6<6.));1)))!)*06SSDS;>6>661%)<<<)))))))%)&)))%)&))&)%&)##)A6 -uz~~V8L]8)))***.*)**.****03<<<B)333..%)&3&&&&&&%0@S446;;4431%)&%)3))))))))))%)&)&%&%&%&%#&66& Pzur|z~zM3SS6)))**)*)*)*)*)*)))#SB<813066*%&&&&&&)*D63;3361-.%))))))))))',
    ')))))&)&)%)&)&&&#&26*"4uzrprz|z~~u<;SS8)*)**)***)*)*)6;3N;);>SSfS60)))&&&)02663366-...))))))))))))&%))%)&)&)%&%)090#.nyrnprn|znu||X:///4/44444444:4:4::4:::::;BNN;3H<<BBBBMBNMNNNMNNMNNMNNMNMNBNBNMNMNNNNNNNNNNNNNPNPNNRRSRAsu~uI/$-////4///444444444444444:4H',
    'MPL;;;HHHBHBBMBMBNMNBNMNNBNMNNNNNNMNNBNBMMNMNMNNMPNNNNPNPPNNJAzr:$$-////////44/444444/44444:4::HBPN<;;;H<<BBBBBMBNNNMJNBNNNNNMNMNNNNPNPNNNNNNNNNPNMNNPNPPRPPN>:$$--/-////4/4/44////4/444:4:4:HH<H<H;:H<;HHHBHBBBMNBBBMNBNMBNNNNNNNPNNPNPPPNPNNMNNNNPNPNPPPPVPV',
    '""$$$////4/44/4//444:4::::::::HH<H:4;::B>3<<H<H<BB<PNBN;NRMJNMBNMNMNNPPNPRPRVPVPPPPNNNMPNPRNPPPPpHQnH$-////4////4/::::HH:I::<*<<338;;<BRB3<M<BNJBMB>>JJ83JNNMNNBNNNMNMNPPPRPPRPVPSPPPPNPNPPPRPRP~tbwsnI-/:rQXnQQXQIIIIIIINB8=1.=6818.<LRL==SLJLNLLNJLRL>038<BN',
    'MNMNNNNPNPRPPPSVS]VVVVRPPNPNRPPPVPwwboopwIHro`c`tapsnnnnXPPPJ31))3880113J`R=<NRRRLR`bRRRLL=8300;NNNMNNNPNPNP]]]]ee]S]VPVSVPPNPSPPPtzupbousztpOK8aopsqbpppsbV3!)*&)*#=0L8JbR>;>`LRRJRbb=3>L8*08308BPNNMNPNP]beedddeddddVVVPSVPNPPNPtwsbcroztWWWW8Kzposspappsp3.',
    ')*&&&#0.10;O`RNJJNRRR`RR81OA8)=61)18;NNPNPP]pkedkd]]]]]kdPVVPVVPPNPPtposoaoupoJKRKRbstncKKaWswsL))&#*308&1;`WJR`R`OJRRRR=.JO=&39****;VNPPSakkkkddd]U]ddkn]a]]aSVSPPNtsoaoatzobK;WKKsopoaaWaWsw<)*))0<8=>%;R<B`NR`B=R`NRJ=)0>L01=)**)1JNNd_]qkdkdd]USd;]qkkdk]]',
    'a]VVPPutuWKKozooVcobWaWWaWbbpss`8"113NK.VtNKB11``VO13JJ`L=;;JL>>80))103<PVhd]qqkkde]\deBbqqqlkdS]aVVSVwtgDKWJtpcpsotoWVKWVKswpb111133NN&.RJN!%.03bRLJ;;RL<=3=8==8=;)8BNRNdheSekkkkkkdeqvqqd]]eekedSVVPZGY?FWKtWKWpsouK5WWaWuopb.3);JKN=1&)#8%&==0<3813JL=1*J81',
    '1=38<JRVRPVeddS]deqkqkdqqqekk]dd]edeaP]PZGY?7`Wbc=8otutWKabWWssVO1;=PbP=18>=*30)8J8*38*3JR=* JL=8*30*1JVRRVddd]G[]euuxuqqkkkkqdS[SSe]PPV[ZED?SKtoWJouopbcopbbtqN3;<WpcBJ=>KJ3=33=J318==;1RJ*#&8O>.*.1)3aNP]dd][SG[]exuqzvqkkke[G>[eeVVSV[YSDD6kwVKWutptWKsztsp',
    'p`R;1JNaJRONL>8<KJKJ=8>KJJ8J=*"#188>=88)*N`Rbddd]GGFGGSqxqqlkqeSGA8]hk]PPS[fEDD7nwtabwopppVtuoppoabR656=JRNKNJ>J`LRNLKRLJJKN=*!)8BRVJ<=*&!=addd]\[GGGf@Sxuqkkk]fASf]vkVPPSGZGDD7q|pWWNaWsotstsbbbpbK975KRObROLNRLNOR``R`KNLLJ6&#N``bRJ=8)&Pxwkddd_S@Sf]Gkxxqke',
    'SSYF[kkk]PVSf@DSDD]~`WoKPostuostpbRbL97979OROLbR`bRRR`b`R>``LJ=8&%O`RM`=8=3&N=B]ve]_[@Sf]]hk]eql[AAShlkk]PPNEfGDSDAyabboWstsospppp`J9@9C79FOLR``b`K`ROLaO=8=O=3=J3Na=Rk% 80#0&!"*dkd]SSdhle]G@@ASGSelhhkdPSPEYGDDD?]pwoaWsttppaaap`AC9@9C@CO`LLJ``RRONOO`O)%L<',
    '8JWORR`NJ8*%&#80& .lkqlkelqqeefS@@DS]hekeede]]@ZDSSDDSsswbWpssnaVaaab`99C@ACFOdLLNO`RR`OLO^O*#8=JLR`R`J)18F6#")9*(=xqqlkqqxqe]fG@@A@ikkheee]fddGEDDSDFOoscnttaaVVVVa`bd9@CAFOq`JJRbLJR``R`_O0"1J`OR`RJ3*1)818!)90((phSFFqyuqefSYSDS@]llkkek]egtGDSDDDDNptbtsnV',
    'VPVVVbbbp`99F\okOLJO``RLRRROORF)%>L`b`JK>).&*&&!86*((d_[@@S]lee[FGF@D6Dqqhkelhk_q]D@SDSDSpsppaVVV``R`bbbktOFWk`JLRRR`p`LWOLRROOL*1RbbVOJ6#*0)!1>6*)(6h\[S@@SSfeSDSYA@DSiqkhkleeeudEDDADDSoaXVPPRV]``````oNMbJR``RRR``b`N`dRLRLLO3BWabR`8 #=+&&OF*&*!)O\[fS@FFS',
    'f]SDS6316fqqeek]k]udDSDSDD@kPMNNNNV`bddb`b`<BNN`RR`RR`bp`ROobbRORJJ`b`RR`*"09+(KL9)**&1U]]G[SD]SSf]@YS@66]yqlekke]tp@D@DADDMIMNNNRSd_\\pkb>-N>.R`RRbR`RWpO`RdbL<J`a`BLRLO=18++J`690!)!`h\[]G[SS6NiefeSffSYSxqllkiePVGGDSDSDNMNSS][_[\d_kt`;13*)=J`Rb`RRVpb`N``',
    'JN`bb`>;LJJ=)&3R=3=\6!#*Bhd][[]4fBSvkke]]ffY*kxqqvefVpSYSYSfffSf[fZ[[__ehkR=30)"%;=bRR`ROaop``bRRb`R`L8">O>>1))WR>LK6 Bb`kdded]]klkqk]hi]SSY%fuqqmS*MVSffSYSDSYGYG[__ehhk=8010##.88R`R`V``a`V`bRRLObN>)&B;RWJ*<baO`;))asqekddeehlqqve]he]fDS%6iqeS@*GEYDDDDDSD',
    'SYSfeilheeeL&#&%1=8J1#RR8```b`RRRJJRbo===138<R=>8RR`b>#3JabbeddeddkqqldeeeSFSD66ihf6A@DEDADA@D@Df]iilee_e__i>110>8=K=#.`;JNJV``pk`LRLJ8=N8#<J3%=VR1ao11NJVnkde]kekkqqk]]hffDSD3Dqh]SDA@D@D@DADSf]ie]f]f][i]JdLAJ60)R=;=J>8.&;=<bR=L8N81>>*"J>*33N3"RV#;baVVbdk',
    'ddekkqvkdeh]SS@A6Sm]fSA6@DADADSf]f]fff]f[[]Sh.1eRO=*18>>LOLL8*&#3`ONLd>#*>8*"JN3WaW83O1%88PRPbkdddkkquqedd]fSDS@1fqiSD>2DSDSYSff]ffSfSfSf_]AL0%Je8)#8=LOJJJ>J8).b``RO=J8;1831KONbob*&8;3;=PNNakqddkqqxkkde]SfA6D6]v]]SD6GGSY]ffSfSffSYGf]ie]R>6>L" #J\WL1===J>',
    '1*<``ZO*=38=ROaJ=)BL0&8*B<13PNNRdkpkqqqqdk]e]fSS6S@fqef]S7YGffSfSfffSDSfSfekkkbU,99#1>RbR83>JLW>8=>E@CGZ=8%JJLRJ880)()8=66&!BBBN]]dkdkqkk]dk]]fDADSkke]YF@[fSYfffSYSfff]fkddVSp@,,,+8bOLLA8OJbbJ=LACE61L8003K>ROJA)&+)1A62&"3MBBP]]ddpkkdk]]efSSS@]qke]SD6GfGf',
    'SSffSff]fh]]V]SRd7,+,,+9B=O=3d8JL=>=LGOJJ>=8==JOLJO9%#(!)92*#&<N<BB]]]]dkkd]]d]]SY@SvqekhfS6ZfSffSfff]ik]]PPSP]aU7,,,,,,*10)*J>;8NdLLbUO\OJ9==JL)*O0)!&038&#))1B<BBMS`]]dpk]]]]]fASxqkede]Y6[GfSffieh]]SPNSSSSVk@,,,,,,+&**.8=J8033JR1bOLLRJ9KK)&3=*&&&K900)&*',
    '!3H;<<N]]]]ddpk]]]Sfqqq]kke]]GGfiie]]F@@@SSNSPPSVd7,,,,,,,2)=OLLJ>=10%N)%R`J>KLJ0"6K92)&#!<86*!*&%44:::;N]]]]]kk]]]dkqkdk]keh_FSF67@@7776@SSSSS]dO,,7,,,,C5288O81O=8J==3!#``JOL9*!8>>>5)!"1K=0)*0.1)-///4HSSSSSS]]]]]]qqkkqk]]UG@F9@E@77EGSSPSFG\@,,,7,?7TF98=',
    'J)3ALLAL>)& =bOLL6& #A>=*=5&&*8>&*062&#///---HJSASSFSS]]]]]]X]]PUUGZZF@@@F[dRSPSGG@7,7,77CTGOAALA0.3=AJL638)*L``A*##)O`K*=300.=8186620(%--//--//:;<<<<BMSMMPSMPN]\UUGG@7@@FdVSR]GTG@@777C@ZcFFLFOL>=LWOA=8>0#)=>K*%!.R`R*;<JL838*0>8*)+&%---//-/-///44::BMBMMM',
    'MNR\\UUZGE@@,@FS`UE@@@F[cUGT_e[WGO`\>>O*<>LA6##%&1>*%0JKJ80B``NL=00&&0)!*(%----/////444;<BHBMMNMSMR`UGTUGGZ@7,7FGEE?,,@ceeUUe\_U`d`hchF8.*198))3=810**;>3=BRWaRJ>80#%*0))(#---/-///444;:<BBMNMSMMNRV\GUUT[UE7@ZZZEEC7,,@odAFcLOOdoU\jJ6830)8*.W\L83838===RVbVa',
    'RK1**&"!)(#!#---////444:<H<BMBMBMMSMRRa\T[U[^F@GZGZEE7,,,,,GUOFOF`bbUc_dLL300J33k`>R=83>O>JNRpaR`L)")&!&##&#!%---//444:;<<HMBNMSMNMNRVSbUU\UTZGGZTGE7,,,,,,,9UOO`dbddUUjko>0.;J`obL>>L`RRJRLVapb`>))&&&)(#&!#$-////44:;:HBBBBMBMBNNNRRV`bU\\\UT[GGE?7,,,,,+,,,',
    'F]bb`bWU\OOO>)%)=``NRJBLppbV`RaWspb8)82)#&#&#&(%-.//44:;;B<BBBMBSMMMSMPRR`ab\\T[[TZGC75,,,,,,,,,,9\WUdOJLOL>LkR)8````JRosbbp``aapoR*)*60&#&#!+(%.//43:;;H<BHBBMBMBSMH;RRVS`a\\\\T[ZE,,7,,,,,,,+,,@TGUU\LL`>#3LO3;bORa`bbVpbpoVVWPb<)0&*20&&"&&!%/443:;;<<HBBBM',
    'BMBMB::4RRRV``dc\UUZC5,,,7,+,,,+,,,FEGTUc`O\=&.8==.>J<LNbb`oRRRLRVRRR881))**)!)(&..1:3;;H<H<BBBBBMS::44:BNRPSad\UTG@75,,,,E,,,,,,,C@@@AU`OOOL>>=1O=;==J;NR`VNRRV`aNJWL88K0")2)&&&&*%1;:;;<<B<HBBB:444::4MBNNR`dOGGC@777,,,7G7,,,+,C7C79\WSLLJJ=8`N><=N3BRabbaN',
    'JJN``RJ=0*8*!"0)!*0#*).;;;<H<HBBB::44:4:4:NNNMNN`GK9@97@77,,,AcC7+,C7@759cSRLJ>JL>J1;>NR=JRaVab`RNRRK=8011&)%%80#)06)&3H;H;;<<<:4444::4::4MNBNNNNOG99@7777779LR]UTCGCFF9@b`RLLJ>=<3>RJ=RRJRVVVabpaLNN88301*.*)2*)*0<31;<;;<<::4444:4:4:4:4NNNNNPRVOA5979776;:;',
    '3;<JLOUUTUURROLJL=81<RNRRLNBPVVVVbppL`L8880*1*.%0.38;33;;;;::4444444:4:4:::4BNMNNNNRVG557753411.111113<JLRONRRRRL>==818>B=RaPPP`VR``RJR=88%#83811;33;;;;;:44444444:4:4::44::HBBMNPNRR`A996....1141141114;<JNNNRVJ=;8BN<BPNPNNPNV`RRNJJKN811)11<3333;33444/4444',
    '44:4:4:4:4:::/;H;H<H<BBNL93.......1141343413:;<BBB<:;;HBBMNNNPNPPPVnb`31NbRJ>0&43334444/4444444:4:4:4:4:::H4%"4444444/////-/./1/14/1/1414334343444444:::;;HBMMPPPRVVaN3)<NB=;3/14/4/4444444:4:44:4:4:4:::4-%/n444444444/4/141/14/14/44/144444343:33:33;;HBBIBM',
    'MNNNMNNB;::344/44/444444444:4:4:4:4:4::::/---XrpPH44444444144/14/141414144441444444444444:44:3::3:4:444444444444444444444:4:4:4::4::::4/--4MQnXXupP<444/44441441444444444414444443444444444444444444444444:44:4444444:3:4:3:4:;4:;:44---HnXXMQXPssupVN<:344441',
    '44414144441444434344443444:44434:44:4:3:::::4::4::::::3::::::::3:::4/.-:QXnXQIIMPXsssuzzsaM<;4444344444143443444:4:43:4:434:3:4:4::3::::::3::::::3:3::::::3:::::444/:IXnnXQQQIHBPXMwzz|||||zzuz|z|z<#$#-%#$$$$#.%-%%%$%-./14:3:;:;;;;;;<;<<<<<=L=LFLFJJJJJL>B>',
    '<;31.%.-.......1.1/1B|quuzzzzzwzqks1 .##$.&!">@)$"$$%--./4141/1413343343;3;3;;8;;=8LA>AL==8>kO0FF@A6JL000**0*6GF@@61Bzwuwsuwuqz|S96)# "$-.398*(0L4$-///4/.///)./1//./.1411333318>68A666666L\oc0Z^ZZGTC0FZZEEZZYEZED6B|wsuwsuu||SAZ7@G>114=OF.*"!&2=;1-/.%$.31%',
    '.---..111%-.---%1FAAAGGG[[fiijlvKF^g[KW>WT0GE^@@EEZE@7B|wuquuw~p)*2@FFZFUgL>gA65F*  *951-/.".. "-18AGZZE609FA6>AU^ZGfffi^^^[^ec^GUcUWLTKoW0tK>c2@7EE7,B|wzuuy|R08L%0Z_G*8\OejOE+E9 #"0(23F9+);&*Lji^^E95*Ff^ffii^ZUfZU9Tg^[^GcFOcooO|to5OtWwc%8@@U7E@,<|zyw|w8',
    '0=>L9&A[>Lh]_lxAA2@>"  05[G5Z9(8>\86^[FFFFAF^[[_GFgG[__cW8G^[^_WotvOowwotKw|tWKW<cotK+Z7B~|z~p%1>=;FZAAFevL9elA52!!>9@*)^gZ9+!)(>. !A6_gegg_[[_^_=GggjjltO^_[^httytttcc+Rcb|cC*|ywwwc>ECB~|~n .;==;AGFjF05>FAO99E[0!&9996ZAG0 *!!9L A_jU___\[\__gU[fggjjjjcZ^\',
    'coxoowwUc2JtOtcO(cwtttocK9V~~a "/;=>AU[hxlGj929AAFUF&99*&6G999&!!A!0[&6h___\__[[_g9>_G[[_g^[cUceocWoOWotoTwww|oTKbOoRPoo`)r~V $;86AAFGvm_]gmAAF9AA2&F2()*+05+F9*Am2]vlF\he\_d_e\^gFF[E[^[[^\cccWo\clWGtwc28ootT59tWotttoOO~n "4[A6@F[xgFgAF\U^AUj_2&GZ+26&0&(j',
    'AF_9!@xldeh_eeeee^AGU_gG^^_[g^TwcewoW\toyoTWNtC79C(ttbwwtwwts"-4L@29@\xyAFgOFFT\5(>OU9*ZEF*&&2d\02EF*(6vjvcFUhjohhGUUh[Z[ggj^WWowowcWWwwWvtcotcC+C9coKTtK=tW13>LG96@Uxx66UF9Fd\U9(!!=0 %08!&)3\952E@***^59Ul\\helhlj\v[Z^ggjocovwTcxwytWFwoFTtcT+5KwcTC(0ocK>J',
    '>JA57FxxS[ghUUWg\^G95( "!#1#)F2**!2@E9(AmlGE!AyldUlvlvohG[ggcc_tywoE5toooWcwocctccccK|woT5>~toB=J>59FlxqkhUklZFFG@9+&2&!##!;>60&!! 52((&xvgj+!yvjkxvxxh\Gggj\WToloOcKbcowvotock||cotCCtcoKcKtt>>BA@UmvqkLGAAA65A5FA)5*!"!&!3T6A00(( &2&2OF^_5 wxlxvwOOxh[gjjc\',
    'ocTotctytowWFKbywyoWcWT97,+O2&VoB>>\L]yvqxe_h\\OG9@FF0@7&(&*9)\OF86F_9&!SgF2ex6 AvhdGG5`x\[gghllveWwyttcwckccbuwWtobtccT2C0cWo|o>>J8&=kyl\xl\h\gv@\F5FUTG5&(50A8!07+Fg9&mv^2&A6@GGG@77@]y_[gghghlvoccyA2pwwwoowotyw|wqtW5+2KKtbw>J86LL>xv2dyAG9om_F5F\vvE7E2(C',
    '!&8!2@Z^@GG*(6)&GZUFE97E7dyhZ^_gehhl\FocWWqootkocUobtyotccT5Ko(KcK>>6OO\kvyLOxUFF5G\9ZEllt_GE5++(0G2 !9^^^7!2^G9A9FZ@5,@7q~_G[__ghhovtwwvwoc\TttWOKOtKcwqWw|wc9Kt2==662>OLLOvyA9gFL[AfG9Lwc@@5(+^5@ZZ* &^9052AFemjml[EY@S~~hGZ^_ehjlTKoyowwTO9WwOccoc50ww|wcC(',
    '0woL>J62299L`\tmF9gecjU[G(!AFF@(!>Z@EG2E`6^&FZ50UjWGUmg6(]~~yeEZ__hlvcK5KwoooFcOWyccqtTOJoC9w97(&9=~<=69OO6Fv\\TGOUj\A9A@(2A99@5+!6@E9 #yxO(^9FA9F\OFZGABy~|~eF[_jgcvWc^cwvWlocowttwtwccwcK5TKC,KW(t=6OOUcA9FTG9_mcA29FF@(Lvk9G5(*)5ZEA!R_552+A08G[U+F+(y~yxyh',
    'E^gjc^oocowowcoc`wc9tytcTT29ccKCKKoWct=>dbROd@9gFG_^\ejjhj@22dxG,((!&9Z^Z2*F@9++A&299(0F7>yyvqyvFfhjWccxtvwtclc`c\T+8|oUKTKo|cT+WB|||w>RV`bLhF@j^FGU\jh_UG@2]lUG+&(2((5@E90G@(@&&&>U)*AfA_xwkq|vG^ghhovtc^ocUoocvWUTKyocWKT~toC9KcW|c*BRVVkhFAGjFAZFFvT\eF99Uv',
    'bU+!&&!!+@E9^mF!2A!=J*!=*Agxyyy~~vG[_ghlqvWcttcwwtwtccoot\TT+`wWOC598*t!JVP`vv\F@jZFgO2^hhUG@G\dlo5(&*&&!59+Uj^+&^AO) =O+ )d~|~~~lGZgehkvtloxqtwwobtcWGo|WWc+J|KRKC,K=wKJVNevjlc9G_C_Z96\yE@A^g\gvx9&(FF+29(+,^E(62   8O]6!!q~xvyh[[[ghohWccwo[TdobtlTWvwolcWt',
    'oWOCCWWT0>NRRlvjlmGFTGAFUU\\UAFUUCF5LAL|w_d9@F5 Ag7@5!)&ByxheJ+qywyeGZ__gl_T\cvc9WTtwoctwocwT9tyocT*+WKCT8JR`vjcvlA9A9G^G^>(22699@,+!! ~vk\k\^F!9^@569)=w~llvyb8k~y_FZ[_ehkckowkC\owwbTqw`ch92CttUW+twcKtKLOOd\O_c[GGFU^OG0AAAFGGUF9@6 nw`\c_99LgFF(&G(8yye_hv',
    'yww~w[GG[g_hhlolqtoowytoktwwwcTT!RwWT9WwcK!oNR`WehU@G^[FFG^j2=[m^^U^g7**6Ryc_^6&#`jg^0()**yxl\lqy~~~q_GEf__ehklklvkWotcoo|to|tccKt|tcKWwoW0tRR`\\U\FAFF9[gj^*L*FjZgj_9(!L6>[A_K&)9G^^F92A`qelcgvywv~vgFF^[__ehklqttktkOUWwtdtyocLtywoTOywRwtRNLOLUxjUFF[T^jT&U',
    'F066GmjZ5 #G(*9FG**F9O[_G+0jkclhhtq`bqqgF@f[^__hhlcccwwtooowTW9>tW2wwccT+2t)awL>Ol\\^U^GFg9G[9+&&&!,2Tj^@5A[2 &2O2&026jgmF*(]evllvq`kkh_GEZ[[^_ehcC\OqtGWvytdo59wct|tWUT&!tW>cJ9OO\h9^jFTA2GT>A2)*+(!2@5AjZ^6&*2F6!JGU^99G@2[vxvxwqOdol_GEZZ[__ehlOTWvoTO=|ttc',
    'KoWFwwwcbcCKtTT6L>L]ljFFg^jG99gFF*#d^5*!(2+&j9!3<0Ul&dojA^ZGZ[\vlOdyvOddkgGEZ[Z[^gehokqvqccowc@L~wWOoWbwycK|W>W2NLFWe_G^T_j^AFhA62)&=F0&++F!9)9)BLOmKAxUFF_gelvkUAUky`AA_gF@ZZ[[[_ehllcwyoOovTOKtovoUK(wtc+syoC>J`JAAA9OAFGO9FF6522)!0+@2!2+&!F22iG_e\U9U^keew',
    'wxFLeqyqA2_gG7EZZ[[__hhcC2xKAWbcTk\Wookc(tcT95tJoc>V`6OA99AAAA99AW\U9**(0@*&(259^779^F9@06OOOF9Uxykeomxwv25iF6EZZ[^_ghcTT!K`KOcqbtWOcwoTo|vW7WW!WoB`L95K96*6K99AO_Oh60&!&@22&+C99*)+@EG9!0O[AgOUoLFlvxvvxlA[G,@ZZZf_ggU\C(cvWWlhehlckooA8yoOWxW5Wo>>9>2A6A26FO',
    '96AOto&&&*#>C52)5(!*#!09^^03Uj9OO\h\A\xwvvllvGG26DGZ[[[gjoUTlee_[GFEGeodcW(otKAtUOle>OLO926AK66WAAcU`+&!&)<_5&(!*@+"3*2F59A>FUO\`\AGUK\ekldl|eE@+7EEZZZZ[^^_ZGEF@GG@@G\cec5coO[_[[GG>RJFL6AA50AA99OO((&JL&#kk9+!*9+Fev22>0(6UFGkvvG9hkOOFAOlyx@E@A7@EZGEEEE@@@',
    'F@FgUFFGF[UUGGFGF@F@FFBJL6Fc9669A9A6L\06 LA0>|~F(&2T@g@*O500A>6FAFvoU9FvxlO]lwxwkS[227@7@E@@7@FGGevvh_GGGFFZGGGFUGUU__<<J>>92FWA99AAWO`d! >_LyyA,9+2CZE(!@5Zi[*ZF5A\UA9\xvllvxwvxlmfA@@E@@EFG[hekxwlc_lgg[[_[]e\lhFU_F;<<JR`Ac>296Atb`OL ")*1xySAZ+*57C7(92ZgG',
    '1^95+6\cAAevlqvvvqvh_mg_f[gfekyFooKkvWTKAeOSUF]vqldA9F@53;;;J`9``OO6`~k`okB((!"1JO_^C(+7Z,73#gj^2_OU22A6==9dlqvtvvqv\[F[[_j_vwykFcTcj\UTL==6*JeedkkG[F9+;;;<<J6LoqO9wwboxyk6!)& >ddl[7(7ZE( *gZ26Zdxd2gUL8OqltqvqvqllFGGGG[@SxddojWUUjc^K*62ddeqqxvA952543:3B>',
    '5>RbLAOF`F`weO! "```OOeh9+("0(#Z(6^E5xxS^giLRxqvvqvqlvdLF9G76AUvkdA9*(A^GE23&SyvvvwwxA@77@4414JJ00R`A6OOLOOlljA&!>1JUUjlxO89[[=9*@EE+Uyj^gG9kyvqlqlqlqlxA"6**@S\U]5++9F7@7)&(kwqqqvvw]7A7+///3B>*<B`>6O`LAovk[GG+9Jddjc[Gvyy[LmmZ@E?(@y\A9*+Zvwvqvqlqvhm_!29@6',
    'lw]eF@,(+77+++\wkqlqqqvqeed]././4433:<=JOOO>Lvq\@U(2FyxcG9dxvhF\Og^ZE7(,ye*&FfEEkvqlqlqlk_jh6+#>yywFE7,+,77!,Uxlkqkkkkkqqlvl---///4333;JONKL``y\7[*(+xykFFx~vjm\A_gZE7,5xd>9ZZA@Fxlqllkllh_j_*1xvwv>697+++FSlvkkkekkekkeeddd$----/.4433;NRLAbptdEG+(AwyqFFy~SG',
    'meO\[G@@,(v>kg@G@@GkvklklqvegggggGAdxyvvvehlmlkeeeeededdddeded$"----//1/43<JJ>OabGG^5+kwyyO\v~F@ASekvU77+@l)kxUF\d]kkkhkhll9Al[[]AFSdllkekheddeddedd_d\d\UU_\\*"$$$...--//;>>>Rp`FZG(]ywwwxe\x_+(6]lwxdUvl\SlxvvvvqlkheekhhA\m_U>FA2F[Needddd_\\_\\\d_UG[[[\\[',
    'a)"$;%#$$--/1;B>>RdFE56xvqlqwwkj>+ASUU\oklvvlvllqvkkkeheehehe\lvhGS69F2AAded__\\\d\\\_\\\^U^[[UUwa#11"$$$--//4=B>=`gG6MMMP`kvllh[eyvlh\e\hlklhkkekehhekeeeee_ekll_g50AFAShe\d\d\\\\\\\\^\[\[UGK>swp0""$"$----/1:<<<<1$/HHPblGGE_UFA_[U_lchehekeegeeeeeeee_e_de',
    'ekkl_7&(60>eh\\\\\\[\\[U[[^UGA>=;>psp&/#"$""$$$$----$"""$/44BPJRSSFAFG@@Eelehee^[ZT[[_e__e_\_\_\_ekll^7!*22=l\_\\\\[[[^^TGF>8;;>NLssaMw=%"$$""$""$""$$----$"""$$/HP]ehG@57_h_ceEFGGZ\___\__\_c\\d_dhlvG(066@U_\U[[^ZZZGA>833<BNN<1psstswV*#"$$"$$"$$$$$$$$$""$',
    '"$$"$-:N]]d]FGg_g[^^__^\_^\_^\[\[[\\eehll\]LSA@_[^ZZGFA83143BBNB3/%-sppspsws=%"$$"$"$"$"$"$"$$$$$"$"$$$"$-4VlG^^^^^^[^[^[_^\[[\^[[[[[\_ehjlmg__UGF9=01.1:<BBB;/%-%--pspppspswV1#"$"$"$"$"$$"$"$"$$$"$""$$$""$18AFEZZZ^Z^^^^^^^^Z^[Z[Z^Z[Z[GGGA980...3:<B<;4.-$',
    '%----.ppspspppsutJ)"$$$"$$"$"$"$$$"$$$$$$"""$""""""$%*0026999A@AEGEFC@@96501*.)-..43;H;;4/--%$%---%.-.sppspspsppswp;%""$"$"$$"$"$"$$$"$$$$$$"$"$"$$"$""$"""""$$#%.00*0.)-%--//443:34/.%$%%$%--%-----.-psppsprpspspuub8#"$"$"$$"$"$$"$$$$$$$$$$$$$""$"$$$------',
    '-------/-///4/1/./-%$$%$$--%-%---%-..-.-ppspspspspprppuua8%$$"$"$$$"$$$$$#$$$$$$$$$$$$$$$"$"$$$$$$$$-$-$-$%$#$$#$#$$%$%%-%-$--%$-.---.-/sppspspspsppsppswza8.-$$$"$$"$$$$"$$$$$%$$$$$$$$$$$$$$$"$$$#$#$$#$$%$%$%$$%$%-$-$-%---./%--.--.-rXrrrQIQQXnI/XXnnXsXXI',
    '//4/44443:4444:444////////4144144)%4:*0A9((99FUN////-/----$$$$$$$IsunXQXXXnrrrXQ:MMMH4XsQXrrX4$$441/1434444;:1/44:;:<BBNNNPNNNN=8+5B3!(*_k97FUS\R14/-/-/----$$$$$""IusQPXXrXrrXQMM:HHnrrrrQ:---434444/444<3__\BBVJAdVVRVVRPNN]0(7@G2*2*!+x~d\kl]UR;/1/--/---$$',
    '$$$$""$XuXQXnrnXXXXXrrrrr|r:/4;H/44441/441LL26Fgjv2+ffSNPNNNN<PA!+7FEFAFA0A5y~wxylAA`RU>/------$-$$$$$"":rnXnXQXQXXXXQnur:/:;:;:3:34//4H/Z9+796hj+5fZ^hMPNNMB<k6!+7FEOGOAOFOJzyx>hmFLlhUJ<4-----$-$$$$$""-XsrrXXI4XXXXrH-4H;:;::4;:4:R]396(7AFFlF2fGG^\*8RMBH]',
    'm2!+5@@OOF9AOO]swB!9hjGFvh]PPH------$$$$$$"""QXXr:XQQXrQ-/::::;:::44:B\U8+F!9AFFcFAgZ^gW80!E]HNmv*!+57@UOA9KAOt|P**+eU\SUk`NNRM4/-----$$$$$$"$nrnXQrur4-:::;:::::4;BNAh=+g((F9O\UFZ^_qy]J&!@^Slxx((CE@5lke]LAOwsJ20(UdFd_LMNNMNB:/-----$$$$$$"XXrrrrI-4::::3:4',
    '4:32L`S_S6iA 2A9ecG[U_k|yO>*!EGhyxq(+EC@7kvvlkL`zb>>00GveklR<<M=7F::4------$$$$$rXXrr:-::::3::44<H*i\9_A5i^!09AOlFZU[cvytOJ)!EZ\w~k!(7ETT7GFUekbs`AJ6+Syxlxakb>2ASB:44/------$$$nXuX//H:;:3:443MB&Ggj\A6fj+009KeU[FG\lwq\OJ*&C^[x~d(+,57@GcF79\|zbAL>+2yyqyqe]',
    '@26BBB:4//-------$XuQ-:H::::44:BVB&Zi[[x\_jF(6!AOoeUFUowbALbO1!@G[v|J(7557,qyvvkKUzk>9L0+vyqvv\US6A<B<H:4///-----$uI-:::;:44:;<A=*[i_[evj_j(0&+K\twecqqyopOWO&!9G\vp6+,,575xvkkww`9,TJ9=+>yddv_GA2fB<B<H://///---$I-H;:::4;=89GL*G[[Ueve\jO(*!9b\o|wbRWtvqbOL)',
    '&AZ^xu++52797yvkkvqtw75c==22ye_v_UAAG[<;;;:4/4:/---$/H:::::16__me#Af[Ulxh\_v6*!*C`WkwnJcccqtb`J&(9Tex|5+2+776yvqksotuW77O=2+xx\_egG_@AUJBNBH:////---H;:::4:16jml%SfUeeh_hjvt(2 5ARows<Kocbtxbc`8!5G_ywA222679xqppcJtwpW7KLA+jkUOFFeqL]b]SV]aaXI:/---:::34:;I0l',
    'h2>j[lv]xe_oyL(*!9KowtVKWootyytkc)!9G^x|>62,776ytotpWtt|tTFOF,UeOOGFqnbR>=>J;4%;Mnn4$$::4:4HHMHO>Slevx`Lmjvw|*(&,AottwMKWtttw~|w>&(9G_w~N267@76ywwwwttoso7cL6+Fo\U\badb]SLLLBB;./:HsI"::4::HHBH8hldllbJSUho~`++!+KwptwpootwtFWeyJ&&5T_x~N06DS,6ywtwbbouo7CtO>+',
    '@x\baRdbbnSS]\S<;H44/$Vn::4::/3:MM]jlmpV2SAjky8+&+2Wtpo|wwz|wwW@ToA!(5G_y~S*+E6,,wwt|oPowp,cwb6+@~ya`k`bkpb]UUSBB3;44-$B:4:4/;B1#MHPaaPP)>>jvb+!(+2cwtwwKCo||tbCctJ&(5T^x~N**E5+,vyyytbwwW+WwoO+@~pVdb`Pabpbd]deJ4<:4/-$:44/4B>B$.MBBBP<206mx+(!!+At|woC7CGwwt',
    '|cowW&&+Ggy~N2*76+,x~wy|WCCC,csWL,7qnbkqqq]pkqkkdS];::4:/-44-:<=BBB$#HMIP<6*6jO&&!+CW|tT@Uckwww|`WtwW&&(Egy~S2+,@+,kywqA,5o^TtwoO5@ppkqqlvxxvlqkkvlSM;444-4-4B=B=BK<$$JNM06)A\+(!(5GTZ@@o~||wwtw97ww>!+,Cgy~P*+6@*7q~y+CtotWWWpoO,Lsbqvvxvvvvvqlke]l]I44:/-:<B',
    '=BB=BKH"$Jd6[)6F!!&55\^To|~|wwwwu~wCTw8 +CE_y~S&5@YA[y~K(,WWc9KK=ca9]pqxxxqqkqvvqlkkk]eSHHH:4>=BKBKKMK;-""djj!A6*!+C2WvEGctw|tuww|~cZc#&(5Z_y~V&27GZ9yu(CWWWWKccWWccRbxyxxvlmee]lvlllmk]:4HB=<KBBK$BK1.8;"/x] 2+&!599`|wTGECowsww|~~o) 0!5Tjy~S*7@G65y9+CWKKKK',
    'ooWobKRpyyxvxxkkhkeS]kqllkSX:4KH8..W;.3%8K=%"P` 0*!+55Ab|||oCEG|tww|~wO&!+!,Z_y~a+22E2@x+,ccWWWtwtoWobpbyxxuxxkekehSXqllkkq]]P1%%3K=WK/0=KK%--=(+!&55JKoytwoET@c|ww||tO.#((2Z^x~p)+*Y6@o+,,Ttot|tcWWWoonxyxxxyqhhhe]qvlkkSknn>#%10=K8;*==KK-1";2&!7599Lt|wtwdg',
    'c7Ettw|oO*"&(5^hy~p)+,Z+GT(,+,Cww|tWWoK9Wsxyypzxqllkhk]qvkh]nl]>.#3==K08K=KKK-3-%0!(C26AOw~yw||~|E7Tso|oK)"&+C^gx~q)(@Z&Zc+CCC,c~wwoW=KTKuuyxxxxlqlllkkqlqlkklk>).18KK8KKKKKK18K&)!255>Wo|wwwww|~t@T|oww>&#!+7^gy~p((YF(^cQKWoT7w~wtK*KcAbuyxyxqvvlqlkqlkeqekv',
    'k>K3118K8KKKKWK8H3*!!259Ket|ottww||~l@owwt8)&&(7Tjy~d)+@52^c=KToo7,w|WK5KT5UuqyyxqvqmvklmqlklmBlkLNKK/8WK8KKWKKK8(*!+99>Otwwwwwu||y~tC@||c61#&(C^jy~]&&@9+ZTKKCWC+,7owTKWO5Fypvyxvvvvlkqlqm]]vSq]>KP3/3KKKKKWWWK*0&(55=9Otwwow|wwww~wE7wwO8*"&+,^jy~S6+EF(EccK',
    'WWc7CC+CoWcK7F~znyxxvvmqllvllP]qlq]6JKK33KKKHWKKWH(0!+559JWwwwowww|wt|~o^|wK)&&(&7^j~~S@6,G(@cwWKCootc+,CKa^@Fx~qnqxxmvmqlvll]k]]q]].Bc=/13K=KKWW15((599>Kd|wtwwzwww|wot~~oA1"((+E^m~~SA+@G!7^oWK5W||W+?,K|TFFq|yynpqvvvlvvllk]qX]nq1*KK$-8;K;WoK(8&,5999Oo|to',
    'wwww~~wC@7c~UJ0&((+T^m~~]+&EZ!5ZoooKKco,+C,7tO7@x|||ysnpkdqvvlqqp]qnq6-.1K-18KK=KW%5(+759=KWwwtuw|wzccwCTTlw`81%&&7^^m~~d((@@ 5EjoKKKWoo,,,,Tc5,vyyyy|ysrnkqqk]Pqrqke2821=KK38WWK=*5!,55=9Lowtw|wwwtCCU7l~|o`>)##!CZ^x~~k&(@@2(@Tt/-WWWocTCCWc7,vyvvvxyyyxsqpQ',
    'Q]rqsqf6CC8CKK83KoW*2&(7599KLbwtwt||w|T@7Tw||oO=)&"(?^ix~~e&(7E2(EUoPKKKWowoWcW\7,m|vvvvxyyyyqvvkqqkpk]2588KWKK8KWK(9(,55K>9`pwwwtw|wztotwtt|oR=.&"(C^iy~~h((+E9+FKKB32CCKtcWoWd9,m|yyy~~yqdellkhkkq]]]@9CK8KWWKKK.5*&C59AKJ`wwwwtw|wtt||wtt|tOL%&#(7Yjy~~e(+,',
    '@72@Kc=3KTKKWttood5+x~y~yyldheekm]lme]lvlS=K5==KWWKI(5!!799KRObww|||~||tw||wtowtcJ#&"(C^j~~~h&+,7@2ETTBWcCCWWstbb\,,myxv_GG_mlehelvveqmxmh8).KKKW;W8(5"+99LLL`bqw~w>>otz||||woboc=%!"(D^ywr|d!+7@6,G^cccTTWKW||oWO27eyeeklvxyxlllxxxyyyvk]8=1KcKKKW1(&!299FLO`',
    'pw|~~((,E|||w|wbotO=)#!+Yj0(+E[5(,2,9E[jTCKCTWc~wdWG5,fyxxvmxxxvmhehmvhll]qV==KcK8KK/)&&!79AOL`btww~~]7ZZw||w|wwwoW8&%"+^9+ZifZmE@2,@AZTccTKKWUywOAS@,Symkhlllmlme[_[SGA@]n<=KW=8KH//(&!+99JOO`qwz|||w,@7_~ww|||wcL8)! ,^@fYfEGmifA27@GFgPCKoUGxwOFOA,Syvvvvhd',
    'dd\\[[_[UAA]N13;./44-$8#&!596FR`bwy|y|xxGEfG~~||wttOA3&#!7if@EZ^fxGZ9+@AE@OKKojFUxy`LFE+AVVbkllll_U\_[[[[G]V313:%/$-$.0!((99AO`bwyqllhdk\@Gfk~~~|wtKA8)#&7^mEf^imm2A9+@7@@@yymeFSmy`FFA,JB<BBN`kkkkkkkd]]]V;11%.$""$%W*(&2@9=Rdjhl_\ed_xeFEZU\dt|wcLJ>*#!?mkZi',
    'jjyl(252@5@79xlleAGfy`LF9+ml]B<<BBNNPNPNPPVN;113H.%"".3N("(999AS\__\eehlvy~_@@ZhU[hwULAJ*"(EmSjmxmy_++7776@@6xmm_>S_yRAA5+mmxR;<BBB<BBBBBNB;1311MPMBMP!`8!+@96Lh\elevvvxwy~k7EFhekjlWFJ8&",ZmlmmmxxG+,2+77@77xmmeS@]xS6@76xihhjS<BBBB<BBBB311111:MMMMB0]S&,F96',
    'Odjlvlvxxy~y||G@@eyvllLA98!!7^mvmkhyx72(,77@E76ymmff]my>9GASxmh[_iS<B<><BJ<3113111/:NMM6>*m9+@6>Oeklvyxk\ky~y~k7EGyxxcO6O0"!E^mvhlj~q2E+++@@G7Ayyxxmmx~>AZ+mm[GGG[[J<B<BB;11313111//HP;@62im,59ASkvxyv\\\Ueqqzq7@@hykdUF>&!(Z^yv\hlyv,D2(77AE@@qdqdSAx~],67xm_',
    '27]gjeBBBB313131111//-/B>G06iiL2@AUbhxv\U\OSFFdv|F?FgqkW`O0% +Yh~xyyy~h+E,+7F@@72fS\2+A|yvAely[@@7SqaRMB;31313131/1//--/62*GYjH3F__eeleUFFFUhqy~~S7F[ed\OA*"!7Zxyvllyyl7E6+E[7@@7h_G27x~yyyxxxS@@f@]PN<3111313111/../-/$3*7ffP4:4HRR]]6AFhxxxyxxyv,EGjkO\=0 +?',
    'h~xhe_v~mSD6@[6+@EAhU@,]|yyxvxm@7[@SSNB;111311111/...--/--*0Y[iH44:::HR][hvxqA][eSe~GEGglOO&#!7Zy~x\helyy[[72@@2@Y6gF7Ex|yyymmA7S[]aPB3113131111/..-% ----1>SFdPMIIIMMRaaavSAF6Sh2,Svlgl_L=" 7Dv~yl\\Tl~y_@@@7G6EEEe@@lyyyyxh@7SmpaB;111311111/..--# H----$$$-',
    ':NP]VNNMPPSSedSimyx@62@]v~x>& (?v~xyhG[Gh~y_67@AfF@GGG@fyxxyxiF57kaM;3113311111./.-$  V|----$$$-$//H;@f]VJ>6AFSkyyvA2677,@]L0!7x~xxxlFZFGyyxeA@6GA@GGE[yyxyxhG7GmxA;113101111/./-%" .s|s/--$-$--$$-/.7Ef_hm_S6FSSdJ266,@6,+7@Ev~yxxxU@FFFxyxxmSSGA@EGfyxvyxeG2',
    '[myifGS3)13111/..%$ "M|zrs"$--$$$$$$$-.7%2Z[_mxhUUAAA0*267+7EEZZhxyylxS999@hxvmvlk]]mmyzvxxh\U@[x~m_F7@mB111/..-$" .s|ssssI"$$$-$-$-$$-*"7@GZ_lxkkmg]A2+*,62EFEF[lyxlmxGF@9Umj\SJ<;=]y~aimL>F7]x~vmG,@@SB131..-" #P|zssssszX$"$$$$$$$$$2(6ZGfGAU]MI]hG[A**+*7@',
    'AFE\el__vmU]\veFFF79AEf]yqAS8SSSq|yxhFAAB;3331/%  Hu|ssssrssXru:""$$-$$$$$17@@GF@AA[N$-N[fE6&!,@@@95GfF[lywwyzvhm_[[fZ_ekkASASP]|yqSN>BBN33111# 4s|ussssssssrXruX-""$-$$$$".866262@6EL4"$4Sf9&5@@6GhmG9EkwspnnadS02262626*6FAA<SB:;;;;83;1.-# 1n|zsssssrssrsXn',
    'rXrzQ-"$$$$$$$$$8@,@*+5@F>-""3[EEGdkvmZ@6@SPB<;;;<A++++*,6)!(?7*(FF%.1331.$#""1n|zssssrssssrssnXXrXrzr:-$$$$$$$$"3,77@72+9S1$"$;AS]P]A7@7FL;;3;33<]@,AE6@6AAfF6@26fG".1.-#"#3p|zsssssssssrssssXXXrXXrrPPI/$$$$$$$$157@7027FB3-$"$/:<,276@A<<;8;;;3;<BS>SSSS]SS',
    'SSSSSi;...#%Nu|zsssrssrssrsssrss|w||tooC5TCC,9CA"$$#$$" McCK8WJ$"$----/./44/343:;;.:;4;;;;;;:3441///.4/141/1/1/1.1/.%4Puzuprspss|ywwwwo5CTccC9+C%"$%%./N|COc5ocKN--/11443431B*.;:<;%;33:<<<;;<=<<;;;41//./1/1/1/1/1.1%#%Hnzunrnp|wwww|twOWtccTC+0".1;<J|tooC,o',
    'TCW/1#/1/1/1H>0)-:;;M8*8).34<;;8;=<>>>B><;;//./.1/.1.1.11.##:nwsnnywwwwwttwcKcoCTC*/8B=<J|wttTCcC,CCK%-/4.4;=J*)0<)1RP0&)80!1*1<;;<8;B>BJB>B<;3/../1/./..11.&#:nzpww||wwcCtcCCTcT,(=J=BKPtwttcCcCC5,CC/:30)8===8>80&1J8)8O0!*&&BB=9+8BB=BBB>JB>B;3...1.1..1111',
    '%#Hswww|~cKW^CWTc^,5CW=KPPat|toWcCKWC+CK8.;6 )>>K8*080*=KKJO*#&**39@7,0BA2<>8BBBB>BB<;/....1../111&-||ww||7WT55TcCTTCKPBNKapatoctWWCCCWW+(*%0883A838=JOWd``J*8))0&@ZC,+RE56@5+BJBBB>B><84.-%.00)1131wwwwwtWT5WWTTCCTC=rcaWopttooowoWK2KW5+5*OK8=>0=8JO>8R`=0*0',
    '38F&)+E+8^FTZC52>BJBBB<<882026@,7,&.11|w|woTcc5cocT,,,KKcnttw|oococttocCWcC7C#)80=3)0=KK=)&*0==0*36)&6Z9OUCOF@22BBB>BBB=SGSFGG@75+(11*w|wtowcT,,cocTC,CC<tWW|tocott||otKwoCTL)*1=A=0)JJ))**3>J`R>JU&"**=UT_GC525<B>BBB<S_d\\\G\eFF[E@F|w|w|wtcC,,CccTTC+0K~KWo',
    'cootwt~tWKttwWALJAOOKOKL>!!&!=OJRL>L8))#)3U^T@56C952<BB<Reedheh_UU_[@6\_|wwtwtoT55C5C5CTTC,(KoTocctttrttcW||w2&WWOWO`O`RW=)&%03===>=&89 **8_@9CAgZT@9ABB__\eeeeh\\\G2SjG||w|twtT,TtocC+55CTK+C5Kcotrao|wW0KoK>08J=>NLLLOJL8!&&"&=98=*;L!##&>60AF9c^^TZA`h]\eee',
    'eeee_[2dm[||||ttoC,KoccCCTCKKTCC,5CtWXWXnoKKJK`cJKL>>JJK`RJRK&#&*!08(=0*8*))6=98852Odcgc_lc\\__e_e_\h7Amd[|w|wwotC,,5WtWcWWCC,CCCCCKQKPPWcWWROWcL`LJLKLL`OJJOA&)*&&&18=9=88*08AK9CF9=decjl_d\dd_cehh\A\heew|ywwooK+5KWtttoCTCCT,+KKMMBKWVWW`LLROLOJLLLLK`WRJR_',
    '6&#&%"**1K38=389KO9F988Uchtvc\U_e_eehhgUeee\w||twuocKWooozoWCcccoCCKHKBKPKccOJORRORKLLKJLRRRR``O=80=) 00#8==>9=WO6313=OUUoxleed\\e_ech\eeh_e|ww|tw|ootcoozcTCcoWcTC,KBBBKKNO\`WKbW`ORJLLKRLKNO`8JJ1L6*0*&K>9==JW>=8=WgcUcetmlkU\dchhg\ehheee~|w|wooc|~tto|tooc',
    'TCCTCC5KBKPWWLLO``WOo`KJJLRLLR``A8tJ=KJ83*"6KK=KK=8<88&=G\olxtlc\\__eeeeee_eee|t||to|tw~~|t||o|tTCTccC=KMMKcvtLObORORLL==JORJ=>==;3=J>)88*&0)3=JJ=>>**)6W^xtxxl\\eed_eehc\eljewwotow~~|~|||||WootWCKCCKIKMWWvcooCVcoWRJJ;1JO>J3!.>JKL=%83*#*#)KJ=RO98C5A^obovt',
    'l_\\c\ecjhU\lhke|wwww|~~~~|||twWCWWT55CcTKBKWROcc^CctcbWLO=)3JJO8 %KKLJ0=>18)!%8NJ>WG98@9Fwvvwxvj\dee\_e_e_FU\UU||~|oto~~~~~|towocoWTKKoWKVoWcoc^TCCottWOOJ;1JOL1"*J`LJ#3K3=*"1JKJLWA>1.Utvoltxlo_ek_eeeejhUG_\Fw|VKW>66Voz~~|oooWtWooorWMottoccTTC7owtOOOO===',
    'LK8.1K`>)&J>3L*&8K`>0>LL>>jcUGOWkxjec_\\\_c\\\_c_UO>(!!!006KTWottcKTTcccTTTTTTccccTTTooKKR>LONJ8;>J=>OL0 =OJ;O)*JJO>A==LgW_[W\T\dlc___ec\ege_\_e\\JJKOOcotcTTTTTcccTTCTTTTTCCCCCCTCcwcK3"031>KJ=1=JKRJ>*.JRJJL&<O>J>OA8\cUWUKl\oxl_\\_hle__e_\\\_\tttwttoocKcc',
    'cccccccTcTTcTcTTTCCCTTCKcF11=11OJ=0;L>JJ>;>KN>>=*%W`LOd``dORRvtxtxvoje_\c_\geeeeU\\_toooottttcottoototooooccocccccTTTT7C`O>=88)J>=1=cNJJJ>JJJJK98!<OLo`bc``qwkqoxtllhh\\_e_e\\cle_\_owww|ywwwywwtttttttotttwwttwtttocTToWJK88===1138JRORKJ==;8>J9*R3=R`RLNovqt',
    'xkoxlc[_e__e\e\_\_lh_\wcotococccccccccccootwwwwww|~|ytcTo|A>JJJJK8)1=*)!%3KRJ811888*8===RRLJOkckwtvwjjhd_\c_ehc_UUd\\\W9TCTTcOCTTTcTcottwwttootwcs~wtocTtoJ>KJJKJJ801*.)&")=K=*)=818=>81LRRLNROOlt~yllc\U\\_\\_\de\\\ecTTTTKcW9WcotttttoccoWotKz|twoocTobOK>JJ',
    'LJJJ>83**)&"&&08))0=13O>;8BORRRLLRcy|yjc[e_e\h\\\\\GGUeeOccoWbwoWoooccocTcotww~c>o|toooT8RRORJRJJJ>>J>=10)&)0&)*1*1K*1KJK8;ORRO``bvy|wl_ele\ce__e_\OFd\U+Wtw|tccTTTTTTToooottwtcotootttz=baLRbWR>KLL>JJ=3.10))))*&0>*3KbO==RLR``kwpkywl_eo\_e\_c_e_Gee\etotccC',
    'CTWoccotccoocTcoTocctw|w|~wtwww|o`LJRLKJJK=8=8.1*.)10)))>O>==`L`RLRytb`oj\\\_\\___e\\\_eeeT=cotoww|ycWocTWWcOKTcott|~~|wwtwww|w|wRb`ORLLLJJ>J=801;K8#1*)=K>0)R`RRbRpwpbvlc_dU\U\U\\e_\dUehA5ooccWTWW9TTCKWWooWttww||wttotw|wwtob`K`WbWNLJJJJ>==13KK380)&=831&=',
    '`OtyRbstptvh\\\eo\d_d\\ech\eCCTCCCCCCKKTTWcoowootwwwtotttwtaVwwN>>JKRLLLLJ=>LJK>=8=JJ;83*#000&#=``ktRbbqtvve\\eq_\\ee\\elh\\CKCCCCKCKTcKcocccccowttocotw~q608BWL>KLLJLJJJKJJLJJ>=J<JJ8==0*)8*)88>RLL`bopnwjeUdee_d\\\\\\_\UOKTTTWKcotwoCTcccot|~xoobtw~~yOLO=.',
    '>KJJLJJ>J>JLKJJKJ=JK1=K>JK>3))#0LJ=oy`btkontl_\ch\\\\\\c\e\\_Ott|wtcTcocecWotwxvmjmoooxy~ywqZ^>31JRLKJJJLJKJJJ>88=RJ8;LLNLJ8**#)3=O`qttqktqtve_U\\\\\he\eeede\TKTTTC,COcctm^ZEYZiji^jxxxxyyg?DE))8LLJLJKJLJ>JJ>=3=JJ==BKJJL>3**)!Ny`\tvtltxwv_\\Udh\\\ld_ho[\\',
    '5CTcTTocT^ZD?DEY^iiifYfxxmmxmD?YA*))8KJJJLJKLLLKJ>====J=>RLJJ>>=&&8`woetkbtvoyleced\d\\\eU\U\U\\5WoTwwgEYDDYZYffYYYYYYYmmmmiDDY^A8#%0JJ>LJJLJJLLLLJ=813===LLJJ9=&WcRylcbo``oxwlhhU\kUU\\c\\\\\\\swh^ZYDYYYYYYYDDDYDEEYfimmiDDYoU92";=8LLKLJJLKRKRKJ=30*383=JKJ',
    'J0Oce^tvlLkvo`vtvh\Udh\\c_\\e\_e\UfDDDD?D?D?D????DE?EYYfimmiDYj^(UyO=*%#KRLJJKROLL>>J>83*)331JOO=01A9<vccdbvlbbwxh\\\\d\_d_\\\d\\\Y???????@D?@DDD@DDDEfimmYYYxy2&t~xv9).JOKOJOROJ=8108881).=JOOJ=*8A08xlLdowo`qwxc_UU\d\\\\\\hdU\Ui???D?@D???D?@DDDEZfmmiYYjy|',
    'y+*xy~tWR8;WcWpWOLJ=3)&.)1013WOOLJA080"`WA=L`L>Rqbtm_\\\\\e\e\UleU[\i??D7DD@DDDDDDDGfmmmiYYixwwvydcwy|wloosoccttOK=*&%"!))3=KOJcL*11*8&JOJ`ytlbOkowveU\\\\\\\\\e\[UUiDDDDfY6AAFFFSf[iiffimx|uuuxyttywwwwwwotttwb`R0.&!#%18=WR=1>O8#& 82>\^W\tyvRqwtxh\U\\\U\\\',
    '\\UG[UYDDYfffAFA>====K`WU^b||yyywtcJpwwwww|w||topbtp)!"&.)=KRKJL>108*%#28)*ddLLRNovwqtle\\\U\\\\UGUU_[iYDDYYYY^^TTKCKKWKWWWOWowtocKbw||||wWtpbbpt|~L *)##8WRJJLKOJ*%1A8)0>9w~xRLkoORbkve\UUd\__\_\GGGFkmifDDD??fxyxtoooo||wwttwwtooo|~~|tocWttootw|ps~L &NOJ>K',
    '>38>`*!lK10FO\olRO`LJObtol_d_ke\UUUUFFAAJ]vxmvl[Fewpnswwwwtutww|w|~~~|~|wtWttwttttcWotttt3BORJJR>1#)~v88A0&8cvO`KJdLJObbpvle_k\OSFSFFASFJJNdxdWOKWRWWWWWWWWWoWWtco~|~|ottoootwttttoWcoTKWVORWotoW8& dxjW>)==1RJL>>ovW\knnsvoeUSGFFFFSF>3BJBSLOWWWcWccoooooooto',
    'ttca~~|ooott||tttwwwoWoMWKWcaottoocT9J=99OK1UUOURJOL6OeWaaaapsqqebd]dN;3.->BJNSWocbWpppsosstutstttot~wobttww|oottwwttonNB:3K|ttotccTKToC)3=8KUJAA8`cJJb`aVVaaanpsuwsM1-...:;<;<BH:HXz|||t|tw~|~~~||||otww||wwocotottttoQ-K-PwwtotccK05TW9KK=3)&>c1>`PPNPPRVVVV',
    'aapbB1%-..-.-%%$$$""""-Qtwtotoottw|~~~|~~||wtuztWooottwtoH:WKc~wtotoTT)05CKOK8)1>cF83NNNNNNPNPRVa`B4%-/.-..-"$"$"$$$$$""-Qu|wtttottttww||~||zuuuWcootwwttoWHKr~ttottcK0005KKA00\^Z59N8BBNNNNNRVRB4%--.--.-..$$$#$$$$$$$$""-Mu|wwtwwwttttww|||wstOWootttotoWPWt',
    '|tootoT9K5*5KC99=OWF9=NJ3<BNNRVN;/%%--.-..-.-.$"$#$#$#$%$%--%%4Vpww|w|w|ww|wwwwtusWOoccocWcH4:W|wocoooT9KC0+89cc>b`292<BBBNNNB4.-%--.-.--.-.-."$$#$$$$$$%$--//.3HPVaanstwww|||wupsoOccooopcKPKW||oWbccWTK5*253>>OO1890;BJNB;/-%-----.--..-.-..$""$$#$$%$%--%-/',
    '143<BJPVVPVPVVaprbnpscWTKbotproWo|tsbcbUWTK55C00008*"1<<B<3/-%----.-.%-.-.--...%<#"#$$#$$$-$--.//1:;<<<JNPVaaaVVWannpoKCKtWosWWWozwbWobccTTCC5K)*13;8;;1------.-.%-.--.-%.-..-" ~a1#"#$$%$%$-%-../43;<<<<<BNPPaannporso`KtWboWWntztpbtwTTO^CC18=83.//-----.-%-',
    '----.-%--.-..-#"%Xz~zP.###$$-$%---/.44;;;;<<<<<BBBNPVabpu|o`Kcossuutuw|wwTCTC0///--------%-.--.--.%.--.-.-.-#"#Irrzu|~uN.##$$%-----./143:;:;<<<<<<<<;<HBMNPVT5XnnannnaoooT5.$$%%----.--)-.---.--%---.--.%-#"#IrsXXzzuz|~uM.##$$%-%-.-//43:;::;;;<<<;H:;:;:H:=2',
    '3HH<H;H::4-$$$----%-.-------%.-%-.-.--%.-%""#IrsXXXXuzzuzz||yP1##$$%--../143433::;::;:344/4////43:4:44/.-$-$--%-%---%-%-%-%---%--%--.-.$""%QsrnXXXnXzuzuzuzzz~zn;%%$$---./.4.4414343441/------/-//-.---$-----%-%-%---%------%-.-.--%-#"#4XssXXXXXXXXzuzzuzzzzu',
    '||~qP4.-%----./.././1/./---$-$----$--$$-$---$-%--%--%%--%-%-%---%--%%%#/MrusnXnXnXXXXXopkopopkopopoqopkpoppbpbppbpppbpstqtuqspnaMMHH;:43:4344143:;;HBHPaapaanaaVVVVVPBPVV`VVVRVVLAa`RRkpopoqopokpbkppopqpobopbbppqtwttpVM<4.%"                       ""#-1;BVa',
    'bppaVPPPaa`VV`V`RWVVVRRRpobpopkpppoppoqpopobpppttwtpPB4%"      """"####"##"#"#"#"#"#""""       "#.:NPapppbVVVWVVVVbWRVRRoppopppobopopqopqpkqtxtbN3%"    "##########""#"#"#"#"#"#"#""##"###"##""      #/3MVXbbV`VWaVVVRRVpqopqoppopppoppqttwqV3%"  ""##%#######',
    '"#"""##"###"#"#"#"# #""#"#"#"#"#"####""    ".<VbtoaVWVWVWVpoqqpopoppkpqtwwbM1"  ""##########$##$#""#""""###""#"""" #""" # "" ""#"#""#"####"    #4MaobaRVaapqpopppppotwwpB."  "#$%#$#%$#%$#$##""#""0Y+#"%%)%.))%)))..).*.%%####"!""##"###"#####"   #1Potbbaoptp',
    'tpoqwyqN." ""%$%##$##$########$%%%$8Y,7@2)%..)......111313111111*.%%##!""###########"  %Hptpqqqpotywa3#""#$%###$#$####$##$%$%.1..-%ZE,+7?@*#".%%%%.%.).%..111133333311.)%###"########%#" #;aqtotwwV."""$#%#$%$%#$%#$#$#%%%%.131111/AfY7,,?7,6A"%%%####*0#))..1',
    '111131333333*.%########%#&%# #tswwV% "#%%)#$$%##$#$#$#$%%%--11111113>FZYfZ77@@f6*%#.6@0#6i0"#).)...1*11133333331*%####%#%%#%%#wyb. "%$-%!*.*#"$#$#$#$#$$"$"%...1).18@@@DEiifSAf@Df6?D7D@@ii61#%).)..1.1111111133333*.########%w;""%$%%#!"*00*%#$#$#$#$""#*)111',
    '<j[>0;>5EZfmm[@>262@@2f77DG[iffA%#%).).*...*1*111111333311*1))%%%"%1...!"!#*3*10*#"$#$"#%8YEEZZGgyyxiSA@ZfmmU7SSff@@?@fD7,@fSGEDGA)#%%.%.00....1*)3;33111*..1111#.131%#&#!&001****.""$%118U[fZZfgimyyvmjEYEA[fiffmxf@EiG?2SmfG@@GYf6)#%02?(%%2*.)<B11111111.*.',
    ').1133#!!%&#)08001*00)"#$%.1;>SgigZGZfjkef@7,,Sxm]@EhF?Gf@7?SmDE2f[FEYYA@77@SAAf+%BB%.1111311111.)33##!&#&&&)00801*128)"%%...14<Vmgf[ZG[[@77@@6xmi_GG@@6f@7?6@@D6+@GEGGffff[YEfY&<S%.111111113111)3% !%&##&).00328*0382)(*.13883>mlmeU[[ZZffY[FiSemmh@@?S?@D7@',
    'Emf?7fGifEEf76Y@fG%V1..1111313133313)!#!##&#))080877266,?,,@G@EGEEf[[]exmxxmmmi7[xm[xxeE@7i@770@immGfS@Exif677[fS#;N%.11103130.13313""!"!, &(*06277,?A7???7,DGEEFEGf__Uemxxxmyf7@emmSNSYD@fD6626dkGG@EE7]xm@7Sf6# B<%)131111..6>AA33!&  KT62,,,,@+,?@7?DY?(+@f',
    'GEGGGjlgUFS[hmxymE7@Sfxl[DZYGF2DGifefGE@D@7]mGEG77D2<;*1.13131ASifffF3&)# KcT7,7?77?+?Y?2YYY)0+EfEE@[mxljfGG[emxy[G@Gfevm@5+EfYGmxffff@@@?66ESE@D@D#3S13)1*13fmiiifff3*))),@@57@??,D+,??,GYY L@+EE@G^mxlvx[Sheevymff76Gmx@++@ifl~mghffG?@@@27GGSGA#"%d413%3>S]',
    ']eiffSS326?Y7777?7???77D,D,7fE Lf7+F@GgkVejmymF697Smxffimxxf@7[xxyyxfgiifAD@@6D...%#"#"S].1>]d]hmii]ffD47DY@7?7?7?D??DDD,D@Yf&%fZZ+@G_kN_iZfh66999,2q~~|ylxmfGgyyxyxxmyyiGGDD666%%%%)%%;]B]ikklmmi]fffS<@YE,,?Y@?DD?,D??7@Yi6 FZEZE0flJJig[m@+9A++,7+ysqy&!<jm',
    'ihf_hxxy~~yfF6@767601110;;<]]nlemmmmifeS<SAEZ,,EY?D7DD??DD??D6 )[E@EZ6SZAE[jmxhUdgS559+22(A6(!0m^[G[[hjf_jyi@@6D@07Y61386<3<PSlmmvmlheiHffAEE,Y,77D7?DD77??D6 #<LG@[i[5EEZ[mxjmxxxyx]7+@@((+(!!25Sehmxkh^gmxf676D6027283<8>SSMN]mmxmlheif>977?fD,?7?fYD777D6"%',
    '1;;BJJGEEEG_xm_gllmvmxvp)6926>! !65@yqlllevm_xxF7D7Yf22?@>>;<JSSSPP]]llhih];7,7?DiYD?fDfY+DD)"%.11311>EGEFE^^_feiikxyyqq]*622E5 #6ffqylelk]E?,EA6@@YmfD6D6<S;SN]]d]QSPS]ni]S,YfY?DE7Yi7DD7Y.#).141111AEFET^g[f_fefe]xzuxqdG96EEE77Semmmxxyf??7,76662SmifD0>SNS',
    'NSdk]SSMMSMMSM,@YfYY?DYfYDYD#".14111413E@EEEe^mi]]fmmmzzxxqqxeE@ECE7,2]mk]kkkEY???727*7miS6;<SSSSS]]]]MSSMSB;3(,7?E@@DffDYE "11331411.;Ef[ACAAhmfievq]]xxxvvyy@77@@@7+,S>]_legf@EDD??26S>33;<SBSd]]]XS]SSSSB<<#&+7CE@EfifY* 31:31111114SGS99229immmifSSmxlmxyy',
    'U,7@C77ETFff[l_e[fYE@@DDFA33836<SMSdk]SSS/H/;B;3H1!(+7CYYYE2 3;;3414111..*AF222+9mmif]f]fhmlvxy~g7@EC@T^T[GFSSSf]f@?77?DA;111.3;<SSM]]]]IBSB><6;;H:*(!(+0*!#:B;:33411/.3>6iG22++F|m]ffffeiimlxvLLUE^ET^^FEGSe]SfffE7?@D@6SYA66334;MSMSSS]]SSSS;1:3<;34..%14H<:',
    '3:3114.1ASFfiS+22+Jlhfh]S>fiff]e>2599FT^^ZEFE[]]]efyf@ED@D7@fEffifS6<HBMMMMBBB;4313:::;H;::::3:3:3411.3SSSfimS622+9Yfff6026Sf@AS2+2+227ZZZGF@S]]keiyqD@@DED)2DSfiffE@6:4:4444;331.33414/44434334311.3>fSffmhm]66A>6fYYYY2622DS@322755,25AFZ[fif]eqmvx[DGYYD206',
    '?[fgG66@6.-..4344..1/-../.1144143311;SSS]femvkmN026]GfYfYA62226Dff2667675222F]lme]immmliGYDEY@%)22imfY>6DD/..1.1.1.)%---/1/41434341Jf[[[eelvyqS.)&!*7ffff@622226AA7AS66977556AAvyxxmvmlmY@2,YY&(&&6@,77YGD@%.......)%--..11414131..qvhmmmxxxk]S#(&6ifiiffSY622',
    '666@6AA67A6975569AkxyyxmxkFDE7Df*((&&7,+(+fY@0%..1...%%-..//11131/1=Rxxxxe]NNNShmA22A_f]fiS6SiS266@SSG2767@672556>>S]ded]SAED@Yf+&(!!!??7+*[f@%....1*.%--.11/1/./;Sfeelmx;10)2Afxe20>ml]SY66SifSf66e]@2776FA67256969626269Gf@@Y@!*566&!??D?,Y0%%.1.1*1-%..1/11',
    '1=Sf_e]f]immfffmffi606SmxmifSDS20666Alh,27026667652622+++++22SDEF@xy~~~d!(?,DD@*)..*.1*1%-.111.3GfiGSGf[fimmmimiif6**AmmifiiiS0)*220fxm7@677@@A66,22AF6002022>SEGmxmyy|q!&,D@0DD7..**1*1-.1111.=i[SYYffGffimifiimfS6DfmmimimlS2)*+2SmmSSfeS]]SS762+2fif**Afhhm',
    'mfmxmlmxyp!!,DD6DDA%*1*101111111/3GiSSffifYDeiiff]ififfmmm]]imif**+6fimA&*8>SmmiifY@6@mmiSAfmmmmmxvmlvvqdS7!@fS66S6..*1010..11118@SmxfmxxiSGfiihmmiSfffiimiS]immfSfffmf@22**0imifEF67FiiiimmlimmimxxxxydShm5*i>.7@1**30030%.1113A@@Gf_xxmmffYfff]imfif]fiiimfS',
    'miiffeimfD06220fmii@)+02YSDSffS]iie]mxzxSNLS_S&]0%*311003123%%1333JUZ@FGmfmmiifYSfSSiimiiffiSfiiifiiiiifffS60*0fiii@&22@DSYSfffSfiiilxxme>B]]]8S0#081031030)%%%113;R\@7[fA9SxffimmYffY]imfefSfif3SffiiffffYffSfifiiS2YffYDSYfDfYSiimimxvmBS]]iS6@863010031.)%%',
    '%%1;8<NA79@F@ZxfS]ffffDSYffiifiiff6iifiifffffffffffiffYfDffffYiYSiiiii]mmllBN]eeq.06108631..))%%%)%);<=NS@@fmEfimmf]iifYGD6YSffffffiifiiffffSfSfSfifSYffYSDfiifffiiiimmimmhSS]e]kS**2301..*.*)%%)%1>.1<>NegEYU_mmieiiiffYFYDDYYDfYffffffffffSffSffiffYDfYfffim',
    'ffSfiimvvvmxh]S]]]]fG6*0...)*)))%%%%.0)%)1<SpS@fiFSFfiiiffGffYSfDSDfffDSffff]ffSYSfiffYYYSYYfff]e]ffvmm]xvqxqmeS]]m]3*).)*)*.)*)%%)%%%)))%)1<`dlmEffEA6YGD@YilfffYfYfffYYfSffSfSSffff@@DSDffffffiqmSSEASixzxkemihvB%)))*).))))))%%%%)%)))))))*<axmfD7+++,@7@fm',
    'iifiiifffffffSfffffffSDSYfYfffffffi]S,27@fixxxllvqkH%)))*.)*)*))*)%%)%%)%..).).)))3PkmfD7,,@22DSEYSvmvifYYYfYYfffDSfAYYYffffDf@@6@@D6,@Ffvy~|xVM4/%%))))))))))*)))%)%)%.%)%)%)*.).)%.;PdfG?,,,2,2+Sx@@DDYfYYfYYYfDD6D6@@D662202027DfGfimyynN:41..))))*))*)*).)',
    '))#!  %)%))%).).)..).*.*)13BSA@DD77,fS+2+2267D6Df@@666222Sf66762,2,@mlxefG6%)).*..))*)))))))))*)#"1nr-  %%.).))*.)).).*.*.*)*1<ASA676,,7?2,22*2DD602@2727Y@77D?FS766B3.%)%))11*1.*))))))*))*))#"1n~~~~r/  #)).).).).)*).)*.1*1*11*30062662,,,7?6667?iD7?@@7663',
    '311)))%))))*)*.*.)*)))*))*)))%#"4p~~~zu~~~u4   )*).).).).*.*)*.**.***.**1*0018026222666663011.))))))*)*))))**)*.*))))))*))%#"#;u~~~zzzzu|~~~~Q#  #%)*)*.))*.)**.*.*.**.)*))))*)))******.)).*)*.*)*)))%%%%)))))))))))*))%#"".P|~~~|z|zrzuuz~~~~~u:  "#%)*.*.*.)',
    '.*.*1*.**1)***)*)**))).)*.***.*.)))%)%%%))%)))*)*)*)))%#""%Bu~~~~|~|~zrXzzzrz~~~~~~~r:#"""#)).**1*1.1.*.***.*.***.**.***.*).)))))))%)))%&&))))))%)%#"" %Bs~~~~~|~zzzrrXazzzzsu||~||~~~~sI.""""#%)..**11111.*1*.*.*..*.).)))))))))))))%&))&)&%###"" #3Pz~~~~~||',
    '|zz|zrXXaazzzzzruzz~~|||~~~~|nI.""""##%%)).*.*.*1*1**.*.**.*.))*.*))))))%&## " ""%3Pu~~~~~|~|~||||zrnXaVXVzzuuusrsuzz|~|~z|~~~~~~sPH.#""""""####%%%%%)%)%%)%%)%%####"""" " #.:Mnz~~~~~~~|~~|~|~zzurXXVXaXVzzuusssrrruzz~z~~||||~~~~~~~zrXM:4.###""""""""""""""',
    '"""##%.1:BPru|~~~~~~~||~||~||~z|zurXVVXVaVVXzuussssrprrruzz|~|~~z||||~|~~~~~~~~~|zusrnnXXaXXnnnrpuuz||~~~~~~~~~~|~|~|~||~|||zzzrrXPVXVaVXVXV|z|~u%#%%#%3;1"#%%))))3<8=*0KO=)**01<v^^TFF^TF2AA9AF^^EAAOl~ccttooWK|TTcC0HVWccWotcTC9CTTK0#)))*z|~P #%))*8;00%)#&',
    '&&);]he\6NRO;%))*3Vyg^GCT^ZF692999TvA9KWyztt|tooTCKTTcTCKnoccOtoooCCCCTC&&&))*~~; "%)*)*;=88180))1LlOG][SLNJ0%.*2Ovx^TTGGT^c`229KFFtcAWvwyoo|tcccKKKWccTKaoccWwcWcWC995+,&&)))~1 #%%))))<==*()8;=hhRRh]SF2=c1)03*ABv^^TFCGlvO55C@ACFlFjcoywtw|cotootocT8<woctt',
    'ocWCoK(.B5,(!&&). ##%%)*)08==00**=ke8!8x[SfS2J03K9(0 !c^TZTltx9A@FC@F9TcGO\wwt|~oztttosoWVVwtcwwtbcKK+(.JC,((&&&#$%%%.)*)3J>=8288Wm=!!UhSAZe6K68LO5+&!A^TGZT^w9FCAEC99FTgWOcwy|wwtootWWtoto||tcwtocT2+,29C,(,,,(%%%%-).))&3K>255Kkd0!>[_GGf]q|69OW*!! 0j^TCFZv',
    '9ACAC@999UvUW\otwwwtTKccWoWoot|wowoWWW57,(+C,(,C,+%-%...)*08>5KPKWp]dJAGF[AfGSy|=29OO(5*(o^GCEjtACFCECAAK^TFOUWewwtcw9Toootootw|owobWo5+((7C,(5C,5-%.%.)1.NJKn|uPVbLhmeA6GGf>Spy>566W92=*c^TFTx^AC@AC@AFoGAFTO\ctztowKToTWcWootwtotosoo((,CC,++C75-....1)&Mbn~',
    'z|KBVhe]USEGifSX>W>2&8W5(&(oTGTZjTA9@C9AOc^CACAAWtk|WTtcCcTTWttoowwwooott++,CCC5(KC5%...1*);Bacu||uKPq\`kg[Sii]P959)+05(!8omU^gl^9C9C@AFOUF9AAJLObtwcccTTotccwootwttttcC5,,,T7CC(+C7...11*33;Vrau||oapwxy*3iimkaL5980=2!&0Wxc^ltTF9C@TA=CFTCAAOcOcvtotcWttooco',
    'totttt|WTTcC5,cT7,,(+5./1..31)1;VsHr~aWaNsx]kk]Sk|tC,9CK8(>W=ojj^v^TFT\TA@FCECAOGO\ovtptctwtbtcoootttoW9CoTTC+CCCC,,+(....0.;NNVrX|Qa|KW<Vl[lLA9AFC9((+&Wbwc9Wcx^T*0=J\FTCAFCA9cTAOltuwTTwocccrotootWWcccK=TC+((,TC,,+/1.1<Vcccw|t|XnwKpqklihOKAC`A75((!KwwK>c',
    'cJ8!!*0LTAAFKAFCAO_WUox|tcCtWcccootococtttoWCTC5+CC2CC,,1.1PcK5CWuz||utKatwlehfdWF9T9C7((&KbV=WoJ!&0!*8RUCAFTUKF99c_co|wTccTTWcototottt|totK5TTTTooK+7T7.1Pp5(5Co|tzuzo+KwkvShi_tW959CC+()KVWWoW9!(WJ&0RWUWcUT@CFATdol|ooccoC5cwtctcz|o|tooKTTTcccC5,2,5*<Xsc9',
    '2Ct|zztrcotqpe;d]dbpK99,CC+==885CCC(2cBJ*RhTFF@,7CKFKebowoyyccC,ccocoot|tttotcT^cccTC7+(((;Pzsz|touztrrtntztk_Sd]]z|uNK9KWK98*(,5((CT|WXOO965277KFFTFRJapootTcC5oTToocWwtt|ococcocT,CC,(++Bn|zuu||t||tXorzKweihemz~|s=9cpW55*((,+(,CtroW>+++(+5AOCFTABN`cqootT',
    'CTcT5occcz|ttK+TctcTTCC7,CC5Mw|wzuzt~|~ztttt4odmmmyzuMK0+Kuo5C**+,++CTco;9C92(255KFTTOKNNcWbTooTccTcTTcToct|c+59FC22C52+5T,&nzr|uutzWXWuztzt.JRmmms.IuB((2sK55C5,,+,TtcWC9C722555GTF68JRotpccc^cTTTCKToTTWoWK2CC,((+,5,5C7(+t|tu|uto3+CKzttt18bmmxsr|t3((8KC,,',
    ',,C,,CKtcT^ZE@2+059C00*<Roowootco|tTC&*TTTTtWK92+5WC,+++7,7CC+strrz|uWK>6Purzr**a`yxrzzr+(0525+,C,,,,CVoKT^ii^E2+22@81>Vtcccccotw|W50&&cTTCWKCT5((9T,,++5C7CECnnWu|tXK885oz%Qo)0W&V~uztX*"&CWWC,,C,,CTWW_^^mv^,++27298Vc^TcTcco|wc95*&&2+(5cTKE5++((+55Toc5C^T',
    'pK;t||rK9C(Kz)Ir00KC)sPnzr&(0KW:VK5,,,,WW^gimqlf9577G,9>bWCKccottOKA92(&&((&0oTKC7,,++(++9mA(++CsKMX|tn998*K|r|o)0CW=8WKWK025rP&3<KC,,TcT\TgvhhjE7577+,APcTccowwK9T652()&*5(KcT2+TCC,,++++5(T,!+tszW|~o=C8+/|QrX((KoK*M|t32*0W<&()0WcTTK[^^jvmmi^7,2++5CcbTott',
    'oOFWA0*+&(&(5*0tc++77,CC7,,,,,C((7xxt||~aC98+#|oXz0*+Kt2*o|\gK0W1(2,9WKcJK^^[lhkhii727+,,5WdKooTFKTT90)*(&()0()tc+5,++C?CCCC5+(+9Tmmxxya 9C90#X|rr0(Kt`W*JvA>i\Q&,2=KOccGU^jmvemif_7++,7C7FoOcOT\c^A50)*(&((.)0ocK5++,7++7TCC,(+++mmmmylBstoW*K|zr3+KaWW0>jGSf',
    'ig*+8KWOJRFT^glhvle[g5+,5777c\6W\covOC9*&*((&*02otKC,(,C,+,CC77T7((+igmmmx~||z|KKr|zK*oc=`OJgYfff[J)JWWO(9F^^jexxei[Z7@@57,Fo98otc^WCA0&((&(&2CWtcCT+(C,+,,,9C57,,++jefmmmyws|~urzz|QKtb*WO>fGFF>.L>PLO`OGT^fmevlhhmmm^,5OCjL2WxoUcFF2)(&(&&&WwcT??C?C,(+CC((,',
    'C5++,5i]mimmxyusyNJrtrKWvROO6=[f6Af6f]<Od`OZZ7UgghellvqjZ7,57cA2`oooOA9()(&(&(&cT???????577CE,,TA>5+((h3]mmmmy~xm3BMM33RkRJWR==EA3Yff]bkWO@5,EZ^gilmvxmfE,,+9U89`W\eF95)&&(((&(ED?C?????TD?C??CT6UO2(+]eemmmxxuxJ%JR*&&lvL9LcR8FfY<ff]qeF5268TFG_mjlme[E,,55@K',
    'O`O`\cT59*&((((&(CZ??E?C???T??C?CE6S\A+(imxSLbpswx6!3=&"*ll>=>cx<FDB<ff]eL2295AF^mljigfE7,525@9doOOWcgK*)+(((((((CYE?????C?DE????C95OUA2mxmNOOObwxL0;8J8FLOW0#kz.SA<Sff]h9096JAZiZ[j__iE52,055AW9LOUccF*%**(&((&(CYE?T?????EDC?C??,,(9FClSaWLBLOvxePqk<ShkK8) ',
    '`y@fASff3SSA222O9^jiim>&j@52+55@5ULJKO\TA*#)()&((&(CZED?E??C??E???C??,+(+70Jb`OK*3Jlm]<B3gmR;0! syfifA%/fAFA20LLCZ^ijmm\fE9,+5,5,OcA>FOFC0&%)(&&(((A^YE?E?????EDC????,77,,=VWOW6(&(*h]/>Slm:)1.*BxffiSfS]AA9+LO6G^fiii[[ZF5,2,2,9cvWA96KTT5&)(&(*((TgZZDE???C?',
    'DT??C?C?,+,,8`ROc=(5CbPBNJBN;LJN81 6]HmS]q]S>6AFAE^^^^^iggZZ5++2,5@htjc2(6C99)))*)(((KC9CE?E????EDD?????,,C,J`KWO29cV||J3333;SUWL!!pq .)*hL]A0A=KCfiiijghhgZ@,2,2,ActwT(02+250)05&((*55(+9C77??CDEE?C?C??CT,paROKLzzuw|o<<813B;J;.b`O`9(Fd``AAA5jggg^jmklv[^Z,',
    ',2,5Fctl)(8*+++5+5T+)(5C2255502,???EY?????CC?,pV>KLsuatzuzW30)11NqX`oL+OO6RboLATAEmjijjlhlmlm72++++5Gtt2&K+(+2+++CT5&0C99999550&,?CDYT?C?????(aRKAOaz|t|uz|B0...`dK+2KRLbWatk=9FE^iijjjllmh]mk5,++,Acv6&28((++0+5CC2(55595955++%+??YEY???C???+pVK9tuz|zzzzzt4*',
    '..8C5+(+;aonspTF9CZ^ihllmljl_[ji^,,57^t5(0+!((0+++KCC5=9599555(**&,??EYZY?C???C?nbAW~|u|X;|rX|K/1.1CC5,5KoWJbcb56FEgigjjjighhlvm@+,,7jK(00+*&+++0+CTK9C999952+)&*&7??DEYT???C???Pa9o~zz|QK|toK;0.1/=CWcTWoRWORKJ9C5^^ge[\egigemG,+,,,TT(+092(*5CC5CWTKKCK9C50*',
    '&)(&????TDTY?C???CBNWt|zuz|tK5500)")=CCu|||cnKWWBKO57f^ijii_[h_F6E,+,,,@cC*2C558CKC=0*02KOKC950(%(%+DC??YYETD????CNMPaz|rzc8+(++1)BK;Ktz|||MtWKa;=K7A^gimjif[gmG@@+,(,,CAT++TCCCK5==*)&!&9KKCC0&&))CD????TYCY?C??CMB<BX||QK*((;KIKoW<X|||r=uuo11<=9FF^iii[gg[f',
    'jg@G5(,,,KCA55CTTT5=559580892652+&&)2DD????YYTTD???C;;;BPz|K+&(8toWQI3KP|~ztnru|=8KJKF9A^i^Gmig^gmFL0&,,C9555559CT95=5=999=88600*&&0YEE?C??TDZ^YC??C3<<BPsX008KnKKKKKBMKtwto~tKWKK=KWK99F[G_i[[E^^+!&++,T55C,5555CWK5859999=20800&0^YEDE????Z^^^???718<;Poo=3o',
    'zK$KBKKK=a|ooWK83KKK<WAAgmj_GGGFZ_i^7+,(+7T7575,++9TctK5=9K99=5820*&T^YE?E???CAU^^Z?C?11;<PpuP+WI&"BKRWKKpoCWW(9oMKHWc>F^gjjgfmmimjZ@(((7ET9555,25Cccc^CK9=9=55220(#K^ZEED????2>JUZ??7113;Bbxa1W*K;"pqkBKtKWTo55KH31tWKF^Ggjggjj_E77E2(+@TC755C+5CTKCTCCCK9585',
    '8520(!BgYEDC???CAFF\^C(&1111;VqpPWKQB:kkb<K>2KCc5&)KW&WWOLKCGGG[G@@6,2+,27CF9555,5CCC5CC795CCKK225+2*()WYED?CCC9OUgO0&#&/111.<vlxvNaP<pv`1K5(+K9=)KWVTWbRLOOF92@7A5(*+&,,CG59C5+5C9K9CCC95559CJ0++250*&J^?CC7CAG^U=)#%&)///11.SmkevNWBJRB=>KK++((5KI.18WbJJUOA',
    '99CE50++2,5O99C9++CK5CCCCC55555280+(83**);CC75AF[U=.#%))%)-/-/-.%3SalhNNNJ=<KJK99*(++8:1.1=NbWL>569+(0((25FC9CC,C5CC9CC9CC,5255+*310.*1*%)=99OTU=*%%))..))/-/-/----4<*$H:;0%==&=KC+(CW1331*18J`K>00(**&+5999CKC55,+5KCKC555+2,5+)*133;;3&%JRWL=.%%%....%.)//-/',
    '-.----/444/4.3<.*3=KK0CH433331*.8LKLK862269569CC95,++5WCC9552++C+)*)*3;<KBKMWN3.%%%.).%.))).///-/-/-/.///4H/-::/343;K=H/:4343331*.0860*0L>26C9C952+52KWCCC52+*+0*))(.8KIKPP<1%#%%)...)....%.//////-/-/-.-///::::;44////::4:4444331))&&&);K68=522+2228KKKC550))',
    '+*(**3<KQKH3%%#%...%..%...)..1////-////-//-/-/-/4:HH:3::::::4:3:343380101)1>95002+02008=WK55+*(***88=KH;1-%#%%...............%4//////-//-//.///-/-.4:;HHIHH:H:H:;H;;3;3303*0>=8010*(08=8KK22*)038==;1-.%%%%.....%..%......1% -z:--//////./-/-///./.--/.3:HHIMM',
    'MIBH<H;;;;;8;18=0**10088KKJW0**0331/-%-%%-)-..%...........1% "Ms~~M--////////.//.//-//..----.14:HBIMMMMBNBBNNB<=8=;=KKKKMKB<1(.-%%%%%%.-)...............1% "Hrsr||~s4--/////-///-///./////..--.-.../14343:;:;;;;::3344/1-%###%##%-%.-)-..-....../..../1% "Hrsn',
    'nnzz|~|Q4-///.//.///.///././/-///////..--%%$###$#$%#$%##%#%%%%-%-%)-)-.........../..1/1% $HrsnnnXn|zz||~zM4///////.///.///././../././//1./%%-%%%%%%%-%-%.-%--%.%-.-...-......./../1./%"/QssnXnXnnnqqtqwyyP%$%$$%$%$%%-%-%-%%$%$%-----.--.-.----.-..-.......1*.',
    '1*100010**))GEGR]_ggZ^EE@,!###&#!/u~qttywB$"#$$%$%%-%-$-%$%$$-----------.-/-.-.-.-.-......1.*.1***0*10**0*00ZZZlxlSxxe77@Y, ##!#&  :tywB"""$$%$%$$%$-%-%$-$----------/-/-/-.--.-%.%-%-%.....1*110010*****000GZEGvvdvx@,7?Fm)#&#&&&& yP# $$#%$%$%-%--%$$$-$----',
    '----/--/--.---.%%%.%%.%%)%)))))****)**0*0**03*FiEZkdU_L@,,7,UL #&#&#&&4 "$$%$-$%$-%-$-$$$--$--$------/--.-%%%%%.%.%%.%)%.)%.)*****&9,&*(**0100=^FUb]G[[S@77,5>*#"##&&&"$-$%$%$%-%-$$$$$$$-$-$-----/----%-.%...%.%.%.%..).).******(@iZ2!02&*257@ZF]]U[GGUA@?72[',
    '^Z6*&#&&-$#-$%--$$$$$$$$$$-$------------..%..-.....)...)..).**1**5E,7Z^E(7@@5@,7^GGFUl_[@FF69777Ef?56*&&--$%-$%$-%$$$$--$-------$-----..-......%.)-.)...).**1***9@F9,A^i@AEG^E@EEZ^UZgl][GGSAAU@,5,++2)&..--%-$%"0.$$$-------$-----/-.....%%##%.....%%#&%)110*',
    '5ZE@9@9G^^ZG@^[ZZ^EEghjGg_\Sf[[L>6FE77+(1&./..$$%"%*01$$-----$------/-.....%);JB1#...).=JJ<1)*.9Z^E@@55AF[TGT^ZZZZ^ZZgvghxhA]hie]A8F@7,(*#111-%#"$8($0)$----------/-/../...<lmmmmN).1.]ihmmm]82@ZEE7@@59Fg^^UZ^^EZZZ^^txhyyl]lh[FfL2SZ, )*83..%$$"08)%0.$-----',
    '-/-///.11108LLSiiei]S0006=6Smxy@EEEEE@@A@5@OyeE^Z^^ZZ^ZZjxvgy~yv]AF@g[AG@;J7=.&).%#$*+0.*0$$---/-///11308888>0)3]iSB]3>S]i]>0fS77@E@@@@@@@@(OjZZ^^ZZ^^G@G^x^k~~yxA26@A@5Vk7,1&80*.&%820).8*$/-/////3338888886=603S<SB]iiim]26@7@@E@@@@E@@@@5@^Z^^Z^GZZZEFGoley',
    '~ypyU6@+6SP7,E089500&*K500-C80$////4338888828886>>08SBeiiii6@D@E@@@EEE@@@@@7557A^fZ^ZEGEGZZE\xvxypVaxgFSLP9?EZ=69K+2*0CC00**K=-///411130382888208=>>N>fffS6DAA6@F@@@EE@E@@7@7757[j@GZZZGEEECGvyvyqPRMkjE7,EZZ_9KK+2K(2008550)K*-4/1431=J=>66868800888S<;067SE@',
    '@EE6E@@EE@@@759@72Zjig^Z^ZZEEEE_|xxysBRlZ,,EZEmm9225CK000*KC5530K%433388OLLF262==668003666?@@@GE@6@@@@@E@E7797@@7+@gi^Z^^ZGEGZEGdqw~yklmg@EiZfxg95955C2+8)0KKKC0W%4;;;8<ROOO9665ALA68886@@FE@@@@@@@@@@@@@E@7@@9726@Zgg^^^ZEGE^GG\ljvvxvxj@Zggxl_*25CC5555*0.)8',
    'K)K1/=;8;3B`>6>9665AL6682?@@EFEAE@6E@@@EEE@E@@7572,2E[i^^^ZEEEEZZG[hgtyvxyEZZfmx_[05C5KC220*+0**K5C0-B;;888J62969596S>67E@F@FYF@G@@F@EEE@E@?EE@7522+A[ig^ZZ@@F@ZEGUolyxl_[EZE[xl_h2C5C80C2(*K208KTT*%B;;;;;9]669>595SR2?@AE@F@@@@@7G@@@E@E@E@@@977,2@[i^^ZZZ@E',
    'EG@FZgy|xxvG^E[my[__2C+C55550K080085c+$B;;;8=>\O996655F]67@@9@A@F@@@AEGE@@@EE@E@775227AGi^^ZZE@GZE@AUl~yvy~EEEgyhZ[[85K5CKC55K.0K085C$/H;;=JAKOU69656@FdLA@77@F@@@F@@GE7@@@EEEE@797722,Fi^Z^ZZE@GEGFZvqZ@uvZZZxxGZG_20KK55101)0KKWKcK":B;<J>L6FOA99F56U9AF9,@@',
    '@@@FE@FE@@@@@@E@E7@576727Fif^ZGGGE@ZZ^hh[f9NhZZGyhZ[gU2+8C0*088*WKWoCT8"MHB=6O60OdAA69,FU5F>dS+77@E@@F@7@@@EE@EE7779776+06iiZZZZEGEGZZlxjfGnxY@dyUZ[_S2+0**0*08*cWKK5W%$PM=*O6223>L2996GF,AAL`S+277@77@@EGE@@EE@@@779@,22@mZGZZEE7@GZZxvED@|mEeyeUGfF>TC*&0005',
    '00K185C8"IP<*KF29(3RA6655UF+A`A>Ld*6LS6277@@EYE?EEE79767622FiZZZEEE@EZZZxj@?A~xE]yGZZZ6_528(008CKK))2CC$$pB0AF266(1N=6669F5,96`O>6>8>SA62GA,7?7@E?@,7776,22@ffZEEEEGGZZZxjYE<~yiRq@fZ@Li(*K=*08KWW2*CK$"Va2K59222*!.86665F522,JkL>6A=6692UL+,5+,9,,75A522026fZ',
    'EZZZEEZZZ^xZEEL~y~yGGGESh^*8Wc808CTWC5C$";sN5955222*&)86069G@+220abkRLJA96US>A9+6LO2,@,722222@fZZEZEEEGZ^gxZEEa~yy_GE+(*ji=C0KW8=KCCTK""/ppJ099222*+*0=6&8G092*2*8RbOLkJ>S>JA>A96wkqS57,2*22.6fZYZEGE@ZZZjxZZZS~x_g@+,,(+T888K80KTTWK""-ppb829@20+2(0A=F* 6!F*',
    '&*(0N`LAOqSJARLeOA+AOdbOkA7+*.1YAfZZEEZZZZZm[ZY_dy_jU+7DE?(70)05KCKcW3$"-bbWR269@5**+*(6FF9 "*6()**)BkbLJSOOLA`OAd7!AoO9Sd7?*.@DEZZZEZZ^ZZ^xZEZghyyv,7YED+5g*%058CTK$""/pbOR>257@5+0&*()=AG&*22&)(%)<pbO=JARLFLL9bO+8`O>9a]+2AA7EYEZEZEZZZgxfEY[l~~@?EED7+^G80',
    '5KCC3$"$;bWL`O855@95+0&+(#)9U(.UO(&!%)<PBNJRdUALAL`e`OO>LA8ObSSq65,?EEEZZZZZmlEiEGx~G?7DEE,6fj9K5WK%""/BVKFOJ>56@@52+*()&.0*O2*Rd5&&%&;B3;;>JR`\O`O`OO92RL5d`oRFL``2,@7@EZZZlxGEE@xvEDEEZE+f[gK2CK%"-3BJBJLR6965@972*(*!")=!>( bW5+&#%H;88888>=JLOOOFAL8Npbbbd',
    '`b]ot`Ap2,@EZ^jy^Zf(diZZEZY5Ffgj255)"1<B=<<<B<6629E@5++()#!)J 1R1o>,2!".;13888JO=288>OkckO`eoOAc]`>tC,oo++,,EZjylZg5emZEZYE5iZ^j65)"1B=;<<=<=<655@G@2*+&))&&;* VqaL6,) /:.1008ARL20698OUWhOdWSOUUJWoA5F@92db@?j~xEf2GxYEEEExmggZ&#"1<8;8;8;8;=269@E@2(+&&)2(%1',
    '. N`O52!".1*1*1006828AFL88AWUoA_wktoso`bOLRw~~~Fe~yE^9Ai@EEEj~yg^g%.3;3333333;3;55@E@@2**&&*2(:Pa#0KL5+#%)11*1*00006ACUg6288A`F@ATostutswtwwtt~|xy~xZF>igZEZyx~yg^1313333838338829@F@@50***0+*MRV=+5A,*#&%.))******2AF\K00000>oOOotzoooooooocowxvy~|\fAgZZZlmU',
    'y~~v11111303030333+5@7@@9+***003VN>NKAKOKOWWWWWWWOWTWOWcWKRKWWcWcccccWcWWWWWWoz|v^x~F,76[^ZElvZ&P~yy.1101031303018+277Gl92*026JKWWWccoocooocooccWccococcccoocWWWcWWWKWKQKQWrt||xjLyvE?E@@ji\~m2 V~xm.1111101011308++7F_G@0@FWccoWcWWWcWWcWWWWWWWWWWWWcWWWWKKKK',
    'KKWKKWKQWWWWWrtyvxJ3lgZE?@Zj[t~e)0vyvx.101011303001=+577U9GTcWcooWcoorttotttotroWrWrWoWWWWWWWXWXWrWrrWrKIKIKXtvjlx3-UgG@EEj^`syb)Syxmg.111010101031=,2@@,FjWWcoottttrWWWWWWWWWWoWWooototttztttttorootrtrorouoWogmm>4[miEE[[LaawvSmymi@-.10101010001=5,@FWcWKot',
    'tzooWKKWWWWKKKKWKKKKKKWXorttoWWWKQKIIIIKrtz|zWKojglmFFZxZEYeSLRRbydxmmZ>%.1101038*10*=9FEcwoWtztoWKKKWWKKII:IIQIIIIQQWroooWWWWQKIKIHIKrotzoK5KtojxjmS^flZZG]m^5JNbeVSFJL-..1001(;=())2@@G`|tWtWWKKIIIIIH4:IQKQKKKWWtttoWWWWWQKQKIQKrorttWK8KWzc^^mxx]Zel[E[]gF',
    '6>=JJ>=>>=%..110*8KzaKccbocbtWKWKIHHIKKKKQQWWWooooot|toWWWQWQKWWWrttzztoKK88WtztW`abpv[@llZESG[G>;=====866-.11018nMKu|toooooWWKIHKIKKWWXWWWWWooootttocWWWQKQWWWWotttoWKK=KKttoot|wtno\EEqgEEASg>8868686666.111338=(&(BoooWWWWHHKKWWooWWWWWWWWWWoooocWWWQKWWWWW',
    'ootoWKKCK=KottooooWXKnt^ZGv_EfASJ86=66666=6633388308880*WXWrWKIKQWrtooooooooWWootoooWWQWQWWWroooooWKKKKKKWrWXWQQKI=BKog^[GvfZG]N6==6=6==666=114338383880KWKWWIKWWWWotttooooooottoWWWWWWWotoooWWKKKKKKKQKIH::44/3;==8WmZEZ_vZZ[S86=6==6=6=>>0/.1133013138=KQKKK',
    'XWKKKWWrottotoooWWWWWQWWWWWKWKKKWWWWWXQIHIKKKK1003888Ko^ZEGhlfGfL8>=>>>>=>J60&1/-./33831188KWKQKWWoWWWKWWotrrroWWWWWWWoWoWWoWoooooooWWWWWWWWWK3000580=c^ZZZl_Z^fA=>>>6>>A>2)&&%./--./3;8388=KKWKKKKWooWWWooooWWWWWQWrotttttotooWWKWWWWWWWWWKIK0000008=OgZEZ\eg',
    'ZgA>>>>>A>8)&&)&%%%/----13;838KKKKKKKKWootooWWWWWWWWororooWWWWWKKWWWWWWWWKKIH:010000*.*0<gZ__edZ^fAJ>AAA6*&&))))%%#%-//--/1;;3:=KKKKKWKKWooWWWWWWWWWWWWWWWWoWcWoWWWWWQQIH::38888282082083WmjlveGEZLLLL=*)&))))))%%%%#%.//--/1;=HKKKKWKKWKWWWWWWooWooWooooWoWWo',
    'WWWKI:://44::38380828858===>qxwkkhjgLJ8*)%)))))))&%%%%%%#%.///--/1:HKQKWKKKKKKWQWKWWWWWWKWKWKWWWWWWI///4444431300808288585=88888<JL=*)&#%&%))))&))%%%%%%%%%%./4/.-//:HKQKKWWWWKWKWKWWWWWWWWWWWWWWKKI/:/4/441111333088888888288==60)&%&%)))&)%)&)&)%%%%%%%%%%%%',
    './4://///4HIKQKWWWWWWWWWWWQWQQQII::4/4/4/4/441113130888888888==>60))&%)))&%)&)&))%))%%%%%)%)%%)%%%%.1::4//////44::IHIIIH:I::4444/44:4:4:44433338888=88=888=5=80))%&%))&)%)&)%)%)&))%%%%%%.%.%.%%%%&%%%./:::4/////------///////44444444444333308388888=8=8201)&',
    '%)))).))))))%)&)))))  %.%)%)%.%%)%%)%%%%%%%)//::::4:44444////4/44/4/4444433333383888=8830*))%&%)))))))).))))))))))  /r!!%.%.%)%)%.%%%%%%)%%%%&-)//1::H:H:H;H::::::3:3:3;8388;888;8311*))%%)%))).).).).)).))%)))%  /Xwun1 !%).%.%.))%.)%)%%)%%%)%&%%%%..1*1133;',
    '888;8;83833331111).))&%%&%))))).)))).))).))))))&" /Xwsnptwa1!#&)%)%%.)%.%.%)%)%)%%)%))%&%%%%)%%)--)-)-)-.%)%)%)%&)&)-)))))))))))).)))).)).*.)% "4nzqnnpnpptwn8%%)%.)%.)%).)-)-)%.)%)%)%)%)&%)%)%&&%&%&%&&)%)))))).))))).).).).).)).).)).*.)%#%HszsnnpnnnXQXuQQ',
    'QMbppsNPNPVVVbP<BVqbSObddbuspnLJJ>>>>=8><IQQQQQQQQQIQXQXXXQQnuzzuurzQ:QrXQXQQQQQQQQQQQQQIHXIuzIQQXpbpsMPVVVa`aNBJRkqLRkb``uMrqL>>>>>>>=>=<QQQQQQQQIQQQQQXXQI4:IXrzzrHXzrrrrQQQQQQQQQQQQIIIQuzbQQQXpbpsPNRPVsbPBNPVqbS`dR]`suzpL>LL>>JJ>>>;IQQQQQQQIIIIIQXrrII/',
    ':H:IXIXzzrrrrQQQQQQQQQQQIIIHXrkzQQQXpbq|pNPNn|sRBPabk``ORLOSpzzaLJBJ>JLJJL>=IQQQQQQQQII/IQrrrrIQrrQQQQQXrurXQQQQQQQQQQQQIII;XrrzQIIXn`u~sBBNVzuPNV`Vkd`SLR]R`npbJRJ>LLJLLLL>MQrQQQQQQIII:IXzrrXrrrrrXQQQQQQQQQQQQQQQQQQIIIH;rXXrQQIrVaz|P<BBBspaNaRRb`]OL\dOSL',
    'LL>RRLU\SLRLLLBQQQQQQQQQQIII:IQXQIQrXQQQWQrQQQQQQQQQQQQIIIII43rrnrXrQnanuaM<B<BBRabVP`vd`>31....-----.1HBJL]]ONQrQQQQQQQQIIIIIQrrQQQIIIQXWQWQQQrQQQQrQQIIIH;<BWnrunanraprBBPVNJBNVaNNRP;//4;HBIMNMNMBH:4--$4<SRXQQQQQQQQQQQQQXrrrrrQQI:QWQWWXXXXQQIIQQQIH:INPB',
    'WnuzsnHpasa<RuszVJNVaB;;;<BNNMMNBMMNMNPPPPVPB:-$-HXrQQQQQQQrrrrrrrrrrrWXQIIQWrrXQQIIIQQQI:IPVRBJunu|uq:BnsM=szzzaN<<;*13;B<B<BBBBBBMBMBMMMMMPPVP:-$/QQQQQQQrQrrrXrzrXrrWXIIQWrWQQIQQQrXIHIVVSNNVusszwsVMssMNs|zB!3=86=662&%1H<B<BBBBMBMMNMNMMMMMVXI:-/IQQQQrQI',
    'XrrruXIIIIIIQQQQQQQIQQXrQHIVVRPSaauqsuunVzznRnnVJJ.*S>LLLSL6&!#1<B<BBBBMBMBMMMNMNMMMPQX://IrrzrQQIQrQXXrQQQQQQQQQQQXrXrXIHMRRSVV]XssnqqaMuuanN==LR=.0=J6*=LA960+);B<;B<BBBMBMNMMMMNMMPMXQI--QrrQQQIQrrruttrIIIIIQXrrrXXQIIKMPV]nX]qnbpzuMzsaB6LLLL>*8>=L*&=>=9',
    '>960JaPBBBBBBBBBMNMMMNMMMMQPQH$-XrIIQIQuuzurtrQQrXXXrrrrrQQQINNNPPVVR`aa||nzzN6SJ>LS>31=6S>!*A=>6=L=&=pPBMBMBBBB<BMMMMMNMPMPPXQ4$HQQIQIQuzrurrrrXXQQrWorXQQQQQMMMNNPR`Vn||u|z8=JJJL\L8)8LO]*&J66>>=0)!JaNNBBBMBBBHBBMNMMMNPMMMPXI$$QQIMMIrrrturQQQQrrrrrXXQXQQ',
    'QQMIMPwwVs|zz~N*BNNPRRO>01LSO>#6>=69010&)`VNNBNBNNMJBBBBMMNMMPPPMPPX:":XIIKIXtrrrXQQQrrrXrXXrQQQQQQQQIz|au||~V*8>=88<<1JPROOL=&896=8*8>6)=aNPN;;3;BNNMBBNMMPMNMPNPPPVM$-XQIIIQrQrQQQXrXXrrrrXXrQQQQIII|zpz||<*AJ8<=)#N11JR`]O6&3A=6600=>(0aRB*).)%&.;KMBBBNMNP',
    'MNMPMPMPX/"QXIIKIQQQQQQQQrooWrrXQQQQQQIIsVn~z16L>1*%#))0B038Rb`>00L6=66**0&)bB*==883*))1BNBMBNMPNPMPMPMPNV:"HXQIIQQQQQQQQtrrrcrXQQQQQIIIbNs~8*=J1)*)088*B=*.>bbL=)L666=90*))R0<J===831))1BJBNMNNPMPMNPNPMPVI$4rQIKQQQQQQrrrtrWXQXQQQQQIIzb|n(3088.*<>60*6J038`',
    'bR>)868286=&!)=8==>===88.).1NBBJMNNPPNMNMPMPMPP$-rXIIQQXQXrrrrWXWXXQQQQIIIz|s*008JJ;J>6)&+(B30<RbRL0!=080*8)!&88=<=<====3).*<MBMJMNPNPPNNNNNPMPP-$rXIKQIQrXroorWprQQQQQQII|z)*08=LU>N=)#"&";8)8L``OL&)60*)*&!08<===><=<=81).0NBJMNMNNPNPMNMMNNNPP-$XXIIQKIrorn',
    'XnrQQQQQIIQI~<(3086>L==J1&&#!=3&1>b`SL8 0**&0)!>B=<=<=B====1*11JBBBBNNNPNNNNPNMMNMPP/$rXIIQQIWrXXXQQQQQQQQIQu*30089F83=J1&*1&0;)0N``FJ`*!)&!0(!<<LN=<===<==810*<KMMJMNNNNNPNNMNNMNMNP/$XrIIKQQQQQQIQQQQQQIQQa)0069LS`3B=#*#*!1B*8J`OOFOO!!&!&!*<LLV`JJ<=<=<881',
    '0<osBMJMNPNNNNNNMNNMNMMP-$rXIIQKQMIQQQQQQIQIQIN!8=A>L\kbd<8<&#)3B*8LaLLOFkL&!! 0LSSSSVaRLB==B8183KJBBBNNNNNNNJNJNMNNNMNMV--rXQMQPPQIQQQQQQQQQQ3&0S>ASdLNo`3LRN===*<RbOFOFL\L886SL;<]]JRVRKJ<==0=8JP<JMBMJNNNNNNNJJNMNNMMNP-/rXQMPPPQIQQQQQQQQQ0))JSLO`L;R`JNNO',
    '=B0*;opLFL[OFO`d`b1*SS]S]nNPRKJ>===KNBMJJMBNNNNNNJNJBNNMNMMNP$IrXPMPPPXIIQQQQQQQ8688`OLL`db```bJJR=JR=+2LJL\ckqRR]N6<SM]sNNUOROWKKJNNBJBBBBBBBNNNNNNJJNNNBNMPM$QuXQPMPPXQIQQQQQQ3JJR``>J\cb``bb`aR`p(!(7cdONbutkJL]]BSdqVNkkcORRRJKLBBBBBJOOLA>RVNRNN>BMNMNMNP',
    '<$rrQPPPPPWQQIQQQX8<N````JOb]``ababbK95CCGFWc`L`qvv]NRdqd]Vvwvqdc`RLNJ;B<J_elvvvUA]paRVR=BNBNMNMP1/urQPQPQPQWQQQQrNJNJN``OS`OU`bkswb95TZTFAT\dd>PuqlNPSL>>]wkqtv`bO>>;33LjcLAAOdb\A9ddRaR>BBNMNMNP$QuXPPPPPXXXXQQQp=0*Lk`OO]O`koqopF6(A^T9FFOckc.NqaaN0+*(0vol',
    'qtkcUA20)JcA=AAAA9AFdqpadSbV>BNBNMMNH$rrXQPPVPVXWXXPtLNJ`UOR`dbps`ObR=+(+OU96AAOcv= npN8660+(NxcvwlbcO9+9U>ASU_ljd]AAkuquhLpRBJMNBMMR-:zrVPXPXPXXXnn|RLL>>bpVVVVVO`LJ8(++++C29ATU`U#.pR6662+&2odkwvGAJ96WUhmeemlhemkdAFhvq[`aNBNBMNBNB$rrXXPVVXVaann~sbsnu~uMN',
    'MNR```PA+(+(+502KG9*CO PR62620+0k_AFTFF2=5LmmJexmlmlllhdULh][knRJNBMBMMP.:zrXVXPVXVXnn|~~~|uqqMNMNRWbd`K5((5++9AOK0(6^8#J0285+26c^KAACG5+JLlmh]kxmxmmmk``\j[FGbaRBNBMNMMB$rrrXVXVaXaan|||||z]qMBNBL`OORL96Wb69>TUGW++Ao1)828658KZAFFCFZG5LvxmmvkxqxxxxSJAU_gGF',
    'FpaNBBMBMMP-IzrrrVXaXann|||||~usM<BMOORLO`;L`OTOAOAA^K>ojJ#868699FTAKFFCT[A\xxyxxvmlkXxxSA6U^[gZAbVPBNBMBNN:$zrrrXXaaXnn|||||||w<4B<R`OR`oNLRR`LLC6AcF+AcO.689KKLFGFFCGFUTSxmxyxxxvmvS]qSJ>A^U^[FbVPNBMBMMMP$rzrrrrXVanr||||||z~n%HBMRR``LRJLRLRRL99^0((\=0=5K',
    'FOJGKFACGFTGlxxyxxxxxvxxkm]AA>G[UGGnVPRBMBMBMP-:~zrrrrnnrr~|||||w|u.3BNR`oRR`<1JOLROROR((+A1aKW_OA>TFACAGGFhxxxyxxxyxxxvmmv]LJG^UFTbVPPNBBMMBP:$~zzrrrrrru||||||z||4/;MJ`RLRO`1#JLLRLVK6+(&a~koUK>=UZOFFTFUxmvxyyxyyxxxxvmmlSLU\Z@UnVPVNBMBMMNM"r~uzzrXrzru~||',
    '|zwz~M%4;MVNORRON #18JRORbR&V~ybLJ=69W_TFAGFemvxxxvvyxxxxxxxvmSL>GgGUbVVPVBBBMBBP$Q~uzzzrzzru|||||zw|u#/4;MV08RRcb  "#.188)n||~p8=99K\cZFCFCUyxvxxbbyyxxqxyxxmR>6\j[eaVVVPMBBMBMN/4~uzuzzzzrzz||||zzz~4%/4:B8JP`R`R3    %Bu~www|K9WGOoddZFFCAexxvdddkyxxyyvxvx',
    'S>A\vghVVVVVMBIBMBM:-~zuzzzzur~zz|||zzw~n"-/1:PR`a`VbbRRBRp~yqwt@2609KckWec^E9@\vkdedddlyvpvxxvm]AAUxjpVVVVVNHBBBINH"zzuuuzuzz~|szz||zzz~.#.4.:RR`ORORR```wwwtsdCAC52+8`dGcdcjclyqdbecdbxx]nvqmxLA>AvvVPVVVVPBBIBBMB"u|zzuzuzz|~|uzz|zwz~X"-.44PRLR`RpbR`ptqvq',
    'bckhFEC0+JoUedclvxtckcke``lxxmmmvh>A9AxbNVVPVVNHBBHBBM"r|uuzuzuz~||wz|z|zzw|/$-1:<NRR`R`kO`btqobadko\TF@UFWdOW`cvbbkcddlo\dvxxmxv]SGFhpNPPRVPVPBHBBHBM$Q~uuzuzuz|||||uz|zzz~n --/$/PJJOLRRRaqq`bpbWUchUTG6AONLLowbVakoqhlkcdlxvxkd\]]bNPNPPRVVPBHBHBHN$Q~uuuzu',
    'zz||||||wzwzzw~4"---$-NNRRRRVPwpRa`podddWGTAKNKLOqpbbbbcltklkdbdkkdd]]`aPRRPRPPVP<HHBHBM#M|uuzuzuz|~|||yzzzzzu|u"$---"/MN=JaVBstV`NL|qcdO\^FOJJbtqpkkeeddkololeb]]SSblFFVRRNNRPVNH<H<HBM$Q~uuuzuzu|||ywwuwz|zzz~H %--$$$:==VPBPubV`=WwyodWhUb`bytU\clolockkolk',
    'kkdbkkokOAGVRNRNRVP<H<H<HB$M|uuzuzuz~~||wzwup|zzzz|-"$--$"-PPMMBBMspp9+>bbJehooktqG\ohlhojllvvvtltltokdkgU9AVNNPRVNH<H<H<B$X|uzuuzuz~|~||z|qBV|zzu~n $$-$$":B<BMMBMa|pA8*8=oxwqwbFgWdclollltllvvvvloe``WhhU5NVNNPRM:;HH<H<$n|uuuzuzz~~~~||waJ8Vzzzu~I -$-$""$/',
    ':BNMNbvt`pbO>bvtxoAU_bdlllllvlltvxvtllcROd`WkF5RRNNVB:H;;HH;$szuuzuzwu~~~~|wpP=Nz|uzuz~-"$$-$$$$-4:MvlqR=LJJ220=o]\gebhcoeWvvcvvvvlloddOJ=AJ`cA>RNRRH;;:H;H:%uzuuzuuzu~~~~~uV>P~~~zzuu|z""$--$$$$-$3saVVPRJKLLOJLlhqo`dbe`qomlomlolohcOOO6>6Ld`9LNPN:;:<:;H4-|',
    'uuzuzuzu~~~~|b<a~~~~~zuuu~r $$%-$"$$$4RPBBbaaqtlo``wlkc``kbhoklvvvlvjcddL`dL>98>d9ANRB:;:;H;<-:|uuuuzuwz~~~~tpz~~~~|~~zuzz~Q $-$-$$$$-::/;`dWdU=BWkklU`V`ckkeokolvtvok`ORJL9266+L`AJN;::;:::H%Qyuuzuuzuu~~~|z~~~~~~~~|~zzz|~H $---$"$"$%4<R``kRRbobclobVN`ld`d',
    'dbclllkdF>ROFAA6=92>2JB::;::;;:%szuuuuzuwz~~|z||~|~~~~|~z~zz~z~: $-$--$"$$:NM`WbcbkcdllvvlPN`W``Wd`dckc_G2>d\A9L\AA9RB;:3::;::.4yuuuzuuzuu~|z~z~|~~~~~|~~z~zz~|~4 -$-%-$$$HNMNR`aVV`OOOO`l`BMNRd``dbdked\A6OUFL\bOALJ<4::3::3H%Qzuuuuzuwzuzz~zz~z~z~~|~~~~~zzz',
    'z~~/"$-$--$$4NNBMNNNNOLLJNLOPBBMMN`_O`cddbWeLO``ROL6JL8::34:3::4%uzuzuuwuuuz|zz~zz~z~~z~~z~z~z~zzz~~4 $------:PPNMBMVOJJJJKRBBMBBMNOO\dbOUd`F`O>A>FLSR34343443:%H|uuuuzuzzuzz~zz~zz~z~~~~~~~~~zzzzz~~H $----//HNBHBBNLA=>ALBBBBNBNMMN`WO`RVRPVVa`L`aM344:4444:',
    '4%uzuuzuuuuzwuzzzzz~z~z~z~~~~~z~~~zzzz~~I $$---///::H//NNBBB;:;HBBBBBBNNRPPPPNPPPVVaVM3434143443%I|uzuuuzuwuzz|zz~zzzz~z~z~~~~~z~z~zzzz~~X"$---//./.$$"$$"$--/44::;::;HBMBBNNNNNNPNM;4144344444/.zzuuzuzuuzuzuzzzzzzzzzz~z~~z~~~~~z~zzzz~~u-$-----/-$$$$"$$$--',
    '-./.44141414:;:<BMNB;:41/41444144.Xyuuzuuuzzuzwz~~~~~~zuz|~~~~zz~~urXI:BH<4rI%PnXMQnrM/X4::Puz|zupsssnnX:VQnnnXPQMVVanpnpnnnauuuuzzzzzzzzz|uM#  ~~~~~~~|~~|~|~z~~~~unQH:BH:Pn/IXnMMQaX./H34IQnssnanap;MaMXVnrnXXPPXannnpnnpassssuzz|z|zz|zz||sH ~~~~~~~~~~~~~z',
    '|~~~~|rXQ4H<;MNHXQI:4QrB  QN.:HMPVPXPaV:XnnnXnpnrMXVVX]nnnpnnnspnpsuzzzzzzzz|z|~|r~~~~~~~~~~~~~|~~~~|~rQX4;HHSQ4InrQQXH% #QS.;HHMMXM:PQXnrnnnsrr1#aXannnbnpnbppnnnprzzzz|zzzzzzz||~~~~~~~~~~~~z~~~~~~~zPQH1<HVVI1:VIHH)! )rV14<HBBPMPQHVrrnrnrsI"Mnan]nnnpnnnn',
    'npnnnqszzzzz|zzzzzzz~~~~~~~~~~~~|~~~~~|~|nQX.HH]XQQ4/4/1&)!Qrn;4<HMMMPPP;VPnrprsn:IVnannnndnnknnnndnnnssuzzzzz|zzzzz|~~~~~~~~~|~~~~~~~|~~rXn-)MXnIIH4/.%-%:X:MM4HBBMMMPPVM:XnrnrXQMMnaX]nnnnnnndnnnpnpnqsuuzzzzzzzzznu|~|~~|~|~~~~~~~|~~|rXnH.MXpXHI:HH:4IQ. .',
    'a;HBIMNPPPX4BaXanXXnPXaann]n]nnknnnknnpnnprqsuzzzz|zzzpu~~~~~~~~~~~~~~|~|~|rrXXQHXn]I4H:HII4.! 1VM:BMMMPPP]HP]PXVPVXMVX]nnnnnnnnndnnnpnppnpnssuuzzzzzzpp|~~~~~~~~~~~~|~~z~~rrrQQMNnnQ--44:/ &!%HMMMBMMPPPVPaXXP]QPXXPX]Xn]n]n]n]nnnnknnnpnsnpsuquzzzzzpnu~~~~~',
    '~~~~~~|~z~~z~uurXH:VnMH4-4-/.!!.4BIMMMMPPPVX]X]X]XPPP]X]X]XnXnnnnnpnknnnknnpnqnquuuuuuuuppnw~~~~~~|~~~~~~z~||zrnXP:4QPM;:;.4:)/<HHBMPMMPVPPXPX]XX]X]XX]XnX]n]n]nnnknnnnnnnpnqnrqsququssspppnz~~|~|~~|~z~|~||zzrnnnnQXPPPMH;HB:;IHBIMPPPVXSS]P]Q]XX]X]X]n]nnnnn',
    'nn]nnnpnknnknnnqnssssussssppppnq~~|~|~|~~|~z~z~urrrrrrnPMPIHBIMHBMQPXPXXPQXSD]nnnnk]XVX]Xnn]n]X]nnnpnnpnr]nnnpnnqrqussusnsprpppnpz~|~|~z~|~z~zzzusrsrnXXMPM:;BPMIIHH;4.%%%6@@B/::MPnnkn]X]Xnnnnnknnnknnknnqnnpnqnqsuqusssppprpppnpsz||~||z~zz|zzuuusrnX]QSXPM4',
    '$/.)1;F@ASS]E@EFB<81.%/:Mnqrkn]n]nnn]nnpnrnqnnknqnrrqssuqsrpppnqrqrpnpuzzz|zz||zzzuzrrsrnXXnP:/.1;N]p_EZGikG7EE@ldd]]S>;.%4Pnqrnnnknnpnnknpnpnnrnqnqrsssussppsnqrqsppnsuzzzz|zz|zzururnsusM4%1<S]bdbp@EZ^gg@777Up]S]S]S]]S3..:]sqnnnnknnnqnnpnqnkrnqqusuqssspp',
    'psprqrpnkpuzz|z||z|zuurrszX4.;SS]VV]Vp[Z^^[xg7Z7\e\a`]`SS_S&)26)%.Inqqnnnqnnqnpnpnnqnrqsuqusspprpsuqspqnnnpsz|z|zzzzurzzX/.6JJBNSP]`qkF9*! 1CZZjw[Zsbb]bleS5!(*16;1.:]sqnnknnqnqnqnqrkrsususspspnquuupusqspnpuzzzzzz||X4%8J<<LSNS`bb=&+*+,7+(ZEZl^Ztg@7EgcRA2(',
    '())*68%-4Puqnrpnnnnnqnrqrqsusssspppsqssuuuuuqsppszz|~|X/%6LSNSS>S`bbqG,@75YYCDED?,CZ[A9^^7,^5 ((+(,&&*2S;%4PuqprqnqnrkrnqusususppspsqsuquuquuupsqzyzP.%8SNSN1=*(AAbvp!(2+@?,7TC,7,7T^&AE77^Z^C)*+!(&((AJ]S;%/nuqnqnqnrqrqrsssssspspuquuuzzzzzqnnaM:#%;LSNRb<!!',
    '*(*2Ug@FJ&(7,(T~o9++,EwOC?,EC+E^E9956A8&9ANS]S3#4pusnrknqnsqsususspppqsquvznSNB<<1%#.;BNNPSaa*0*&+7(*CE_y&!,5c^,5^cT?7|T?,7,(,7^F99Ged\2=hS@S]SN.%4nuuqrrqrssusqupsskquyszS3<>>>><;;<BSNS\Vk<&@,!*7+(LZC[cFcx^??EYZjTcO(??C&!&!9jT^ec\\\Ae7,[]SSS<.#1Nsuuuqsss',
    'uussps]aqqzq<ABSBS<<;;<BBBS``v`+,(+22CF^Z7_\jvj^TET??7to!(77,CC2(!TlhjtwwwmU7E\`LNLNB;%#%.<Xqzzsusssss>NSPk]<S>BS<<B;;;B3&8avwv,!!0CLjOl^j>(^g^j^ZZTC?t8,?CT?c^ZT7@hww|||qvF7^UOL>>B<<<4.%###4pzsussub2>>SNN>BS<BB><<;;)&(&*v|v+!0T^T7Eoyt! 5jvgT^^^?8t,7TETjy',
    'vTF5W^t~u_h^_E?qvF7N<><<;334..%##suuusup26>6>S<S<SB>B<;;)#&+*!(lg+(9Tm^?,,T>(2FjT,,,^^T(T7((CjtO^jC9vhkw\7__ECZovl@7B<;;34311.%.#Mzsussu6606kS<BS<S<<<;;**&20(!(CCALUj^T,,,??C^c^,,+CmYC^577oy[,,Z^ollh^,,o^EE[kkv^@>;333411....#:ysussv>.Szz<S<><<<<6336*(0+)',
    '((7G^Tlc^^???TET^yvT?,+j^TeE^txE?7CZtvdv^7?,TY?Tgkhqlg;334111.4...%4ysusub*S|zp<>S<><6;;;31)***!(EE^wwxv|yC7C?C^y|oZC77Ty|ytyyC+C^ZtyZKwC,?+CZE\_e^bql<1431..1....%.zuuszA6~zudB>B><<<;6310)&&&!(?EZmvZZjwE,?C?,CZ^Z7?C?oAC\cUFT^T,Cvc^@7,C(d^^^cq|qeb1111.831',
    '......uuusp2u|uu]BA<<6;6;3310)!(,??C?7TZ,ZZ^T,7,ZE,Cec77CC^,?,+?7G^?,,EvC?,ED7tjTZdhUg^O.1..111......%qzus6S|zqu]<><6;;;36333#!,DT?7C7?2EZ++D,,+C^Yclgccjc^T?EETYE?,7TT7,?CDCT|tlkjE,@ZF1/1..)%......%uuus=zzzsuS<6;;63;333330(*+(5TT?CTZTECTCC,TjTgvojjc^j^CE',
    'EZ^C,Tc^7TZTTEChtlwvT(!!!07))..........%qzus]zyupuS;;63336333330&(!2^Z^TY^^ZcE^EC+WA(OvgwwwtwlTYC^^,7TjT@xoZZT^qZ@jl5()*2877&%).)%.....%suuuszzspzS363364336111;0*!F^?^^T^jg@7^Z,+o8&`yovwy|yC^oj^c7T^gjlCtvThtposoF>=0(B*Om7%.).......%szquuzwspzP1;331333331',
    '.3mv`wm^c^^i5FjCYccvc9`w@7?Cv~lE^jvwvT^^T^^,5~|||w||p>J9*8<3FsmA%.%......%nzuswzsssu]*3013133311..SfGywtlojE(7x^C^y|v~w,?7,??CTZZ^ltyZZ^E^EC,cvel9dyoO>8=B=LEG<1%.)%...14%qzsuzzqsqsu1*31311111..%3?@GltkqgC,(Tecy|w~~5?C?C?C,EE,+TmooTETc7T^,77,,,oyppa`auwl;',
    '#%.%..%...1%suuu|upsssqq;1*11111..%%%]kkww_hyU,,,+OwwtxL(7C?C?CT^?,7Cclhlcoo7cG7,?75,\oxtqvkqVB.%.%.)%..1.%4uuuszqsssqruxqSB3*.%%.%%"<wqw||ZOc777?7Cwqo@,,CCCTcmC,CT?9U^ww||bzdcjTTZ^9 =vdddV)#%.).%#.%%..:kuuquzssqssqrssuuqqS;%####%>bvtd+,ZT7,CCEtweCCE?CZ^',
    'tl7CTZC,Txqwww|~kc^^Z^^2&!pwqV1%.).-# #%1B]suuusuuuqsssssqrssssuuzqB#"###3B>,,TCE2*JJck~vE?CCCTc|yCT_TdWqpbhhkqypUo^T^O80*VaN3%.%.#  3Mpuzuusuuuuuusssssrqssqsssprqzu<" #%"@@@,79*08PyWb|wogolqwqtb`Opztptue__kvbO\cLNJ===;11%).% ";nuzuusrsssusuussqssqssssrq',
    'rquuuszyn.  #@EE?^J==6t8!!2|y|ytokekwxow||yz|wkTU^tqdOL>>*88#%%.% #Hszuurssssssuuuuusussssssrqrsuuuuuzuu||M !^j^o~L088K((! 0~wUU_ecv`Vy|vbqwqbkbOO~bA69*60.#%)% %Muzusrssrssssssuuuusqsssssqsuuuuruuuuuuzz~s;A8PapN0)>2!(!(!N^CUovlK !;=*(Nvk\dkkw~;!(!0R.#)#"',
    '#Muzusrsssssurussuusuususuqssuuuuuuzzzzzzzzuu|~n#  "%82KR==8J*0^jveT^!!2(088qwqbz|zwp;!&*W1##"#Mu|usrssssrussusuruuuuuusqssuzzuzzzzzzzzzzzzzzzz~~V#  81`wtsttn8T\FCbp!*201*Jx\GG`PRB-3((J1" %Pz~usususrususurusussuuuususuzzzzzzzzzzzzzzzzzzzzzzz~|P"!8NPNbpsy',
    'cECWw~B!(00(*pt\^U3#%%#.<=% .X||zuuuuuuuuuuuruusuruuuuuusuuzzzzzzzzzzzzzzzzzzzzzzzzz|~|MP=  %;JNbbVVM<&!(!&*0X.<<-#%%-%" "4n||zuuuuuuuzuuuuzuuuuusssuuuuuzyzzyzyzzzzzzzzzzzzzzzzzzzzzz|~|u:#    .#    .*0=&&J/"""#%#" #1Mu||uuuuzuzuzuuzuzuuzzuzuusuuuuuzzzz|z',
    'zzzzzzzyzzzzzzzzzzzzzzzzzzzz|wn<.       3opw=0;    "!.;Vs||zzuuzuzuzuzuzuzuuuuuzuzuuuuuuzuz||z|z|z|zyzzzzyzzzzzzzzzzzzzzuususzz||unPH1.#)<=1<V#%1HNasz|zusssuuuuzuzzzuzuzuuuuzuzuzzzuuuuzuzz|z|z|zzzzzzzzzzzzzxzuxuzzzuuuqusususuzz||||zssrnssuz|||zussssssrsr',
    'uzuzzuzuzuuzuzuuzzuzuzuzzuuz||z||z||z|zyzzyzzuyuzzzzzqsqsquuusuusuusususuuuzuzuzuussrsssruruuususuzuzuzuzzuzuzuzuzzzuzuzuuzuz|z|z|z|z|zzzzzzzzuzzuzuusssuussusuquusuuuusususussususuusususussssusuuzuzzzuzuzuzzzzuzuzzuzuzuuz||z|z|z|z|zzzyzzzzuuuussssusssusu',
    'suusuuusuuuuusuuususussususssurusususuzuzuzzuzzuzuzzzzzzuzuuzu|z|||||z|zz|zzzzzzzquqsssssssusssuusuuuquusssuusssuususuususususususssuuuzuzuzzuzzzzzuzzuzzzzzuuz|z|zz|zz|z|zzyzzzqusuusssusususussuuquuusussssuuuuuuuusuususurusuruurusuuuzzuzzzuuzzzuzzzuzuzuz',
    '|z|z||z|z|z|zzzzzzsusssusssussusuuquuusususuuusssuuusuuuusuusuussususususuuuzzzzuzzzuzzzzzzzzzzu|z|z|z|z|zz|z|zzzquusussusssusussuususuussuuquuuuqsuuusususususuusususususuzuzuzzzzuzzzuzzuzzuzu|z||||z|z|zz|zzuuuususursusususuuquuuussuuuuzwuwuzusuuuuuuusur',
    'usususususuusuzzzzzzzzzzzzzzzzzzzz|||z|z|z|z|zzuuuususussussussuusususuuusuuxzuzuzzzuuuuusuuuuuuuuusususususuuuzuzzzzzzzzzzzzzzzzz|z|||z||z|zzuuuuuuuususususuususuusuussuuuusquzuzuzzuuuuuuusuuusuusuuusuuuuuuuzzzuzzzuzzzzzzzzzz|z|z||z|zzzzuuuuquusuusuusus',
    'susuuuuuuuuqsuuuuuzxzuqzusuuuuuuuuuuuuuuuuuuuuuzuzzzzzzzzzzzzzzzzzuz||||z|z||z|zuuuuuuuususususuuuuusuquuquuuuvuzxuzzzuuuuuuzuuzuzuzzuzuzuzuzzuzuzuzuzzuzzzzzzzuzzzz|z||z~z|z|zzzuuuuquuuuuusususuuuuuuuussuzuuuuuzuuyuzuuuzzzzzzuzuzuzuzuuzuuzzzuzzzzzzzzzzzz',
    'zzzzzz|||z~z|z|z|zzzzuuzuuuuuuuuuuuuuuuzuzuuuuuxzuxuuuuzuzzuzzzuzzzzuzzzuzuzzuzzuuzzzzzzzzzzzzzzzzzzzzrrXrrrrrrXrI%<:MRLxwwJ88JSLbqqwpRLRJO`OL=A88=>`>13>L==JLLR``bawwtypJN`wsRVb`NPNRB$ :rXXQQrrXXrrrXXXXrXrrrrn%;HMRdJbpb=LALR`qbtbNJ=>RLOJ==8166080*683JJLR',
    'JJLNRNbpswwRVRbRN`VRRVVPB;1"4rrrXrXrrrrrXXQQQXQXrz/1H:PbdF`<N88]dRptqaJJ==>L;*;1*18600800==JORLLJ>LLLJJRpwyp`RN>>R``abVPPaP.""rrXXXrrrzrQQQQQQQrrI)H.N`bdhU688SeRaqqpR>=>>>LL1*>>96.*86A86>J`lbOJLLNLNRJ`kpbRRJJ>Na`V`aVPPB..#XrXrrrrzrrQQXQQQQXX-;4HaR8;]UU69',
    ']b<a|tRN=>JLSRSL>=ALLAA080*)LL`OddOO``LRSJ><>>=JLJNLpRRR`aVPBNM$4rXXXrrQQXQQQQQQQr/4H:Vp3dJ3JS]``RNabPLJLLLRURLRSS>atUU0&)0*08=380<>LL]ROJ8;=J>JJRLLLJLR`baPPPP4"IzrXrrXXrQXQQQQrI-HH<pp)BkJ<<abVNJN>JSLLL`\OROkx`L`b***0**2))))%*0;8RL>JJ>8=>LJJSOJJNLNRbqpPP',
    'PB-"XrrrrrrXQQIQQQQ/:H:PpB3#;]Rq|pNJBLR`RRO`RJJLqvO100* &5**&)20006=>LJ>1>>JJJ=JJLL`OJLJLLRapuVPPPH"4rrrrrrXMIQIQQI-HHHaV3>18>s~ypRNJROORO`>6==dkL>>)**2FA**1)08>ALLL>6;SURSOSJ;>LJL=8==>NLbbNVVPPM4"QrrrrQXQMQQQQ/:HHHnN=dS;NVbbpRLJRd`L=06>;8;AJ=3*.002**00*',
    '8F=8SUL=10JRSLROL>>SF>1*08=JRqqVRaVPNH$-XrrrXQXQQQQI-HHHBlRJdwqypN>RLJ>`d>81>>830)1038666=3*6668%>LJLR]>81114111AL>>L61*.16JVq|bRaXPPN4"QXrrXQQQQQQ/:H<HBqbNPqwwpN>=>>>A80>dk810>J866AJJL\lekO>=18L>38;8>81383838=638801**134<q|apbaPP<$/rQQQQQQQQQ-HHHHMkqRNn',
    'waRLJ6>9>>>SvxR*80L\UA36AS]doqo]OJJS>818=LA6=J86=>6;6*061*110;.)pwq|paVPM4"rXQIIQIQX/4<HB<Hnkaaab=JRRL>66GA>``*063ALJ>8Seo`LwlLLLOOLLLJL\]%%LS>LJL>6=81680303A<3aqwyznVPP<":rQIIQQXQ-H<BSSapbbqubBRb`LA60=8831*880>6=>*eeOJ>kA>JO`RL`OOLR>)0=8>>SUL38>6=>8886N',
    'S=NywyzpaVNM/$rQQIQQXI-HBLSRpwpkqwwNLRRL662>0J0)0801>S>;*O=>>9=8J`\`LLJ><8J803=J==88>86J>>>=6;6<SNVyyy|uaVnN:"IQIIQQr/4HBSOSbpVapabJ>>bL206A0.*(0))0vd1)0>=>81*LdLL>>J8=*3=)%=S>83318A.1>L>>>==6Vbquy|~ynVVP<$/QQIXXQ/:HJS`b`pwb`R>=6>L8006>))&00%&6N**(>>0*)*',
    '`t`ORL8.11*JB&.>B13888F3*0>LA>>>;=>Nbpq~~~qVPPM--QQQXrI-HHV]Vbb]qp`N>6>A000263*<028&*6&)08*!"*JqwlobbLRa;.8R)18>;*088*1)688>LJ>==>><dpbwa:MNRPN4$QQIQX:/H<]bbdkabk=88666000660*30[6&.&)&*Jn3*Abyp=;8VoobR&VV=JNR;V1")100)006=>A<8<=<RPPa;%-<SNNH$:rQQX/4HHpbbb',
    'bbkB8>6>F=000S]0*(6e3*606))(R~O>J=30<`xtP)).anbN`atw=36886.))88866;8;=SBNynB3:B<M<-/IIQQ/:H;RbkpkkJ)8LSJAL*06]L)(0600*>FF88`L>;8N8#181<s>N<3aboXWawMNO;*)3A>)*683633>8<NNzyypM;=NM.-IHQQ$:H;SbbkqJ*8JRO=>6*0AL=**52)*3l\A=6`w8*Ry>8J.MPWM3M=a|zcX/<Vc1%JLF>A6)',
    '106>6311)ayzyyyw<>NB4$IHQI-H4Bxb`bR01=A``A>006AL6**90*>dk==;JFWR38NtbRWNtBWBKnVtrnaMaWupWpLS>3860>SS>6111;auywyvN;NM:$:IX:/NSz~`RJ.18>RbV>60*>>>0*2A006=*#%0LJcL8=BN~|o;JPMcsnWuWXr|||||~a;N338S=3>SL=30.&;ywq~b11;N;$:XX:/<s~w`]N18Nkt=08002FFV0*6>60)0=>88b>',
    '`wJ8RNW~|~oWnt|zVz~X-X|zM.a;<N338=A3=`S>101#.|wnw4.0;B<$:rX444Vk`bNSLJ||b830006SL`666A>688>=1=~o3ocJBVnoutnoztt~In|||ztzss;Bun3;JL]S8L``>311&MnBH3<;8BB%4zr/4<J>Rk`Rd<310808026668666\J=8083(<~~<.aJ0b~tpatrw|||rIw|sz3Q|~|orw;BROO\>RUOO>01;1::3<=<8;H-/zr/4<',
    '>>BdbL3&&08630008*L>00Ac>O68=8*B~|o8.K;Poaaos|wzz|zMQKIWH3Qr||t|QPR>==8====31)JvV<;;=BNB</-rr/4>SLL<1)*808866080)086*8O`NqLJ3.*awtNb<13=VPbaW|tw~s4HIXrzoH8.3rzrnWB;>083.*30)%=pqB<<BkpN;/-Xr/4;NS3)*8>60**8682S)*6<00LnaBWB.*<~|pP`tK)#;WbPn|z|XHt||||||toWQK',
    'XuzP=<8>08=801))#"%.8>s~b<H/-Pr/3;.3=BSR>00**0006m>&0*1VoaXaV.8=N~p3VKrtn=1-;asszuBr||rouozrXrrrKXQ13=====OL80)&#%&#.V~ya:;/-nr4..1BpqqJ3006>682LeS0)88sstnc:8KMbtnN;VV/1XoQ1MXWXrKs|ttrzzt|Krror|H33#%0O>3AJ8****%%&NyyP;:.-nz413B<MqJ;808>A>>26>F\*<<KRznXKX',
    'BtnXVVaacPM8Mnwtzz|rtrutrt|uuzr||utzKKK1*>1*#.=808*))).1pxN4;/-nz4:<H:<|p<*08>>86800LU808W`z|oX|bwszPXtPVt|oK;W|z||Xttrorr|tuz|zuXrWrWB3W=)8=.1=80101031-PJ4;./nz:.:;4B~~3))0LL800006L>8JootzWPzts|||noPWptwnPMrtuzzrttror|z|z|||rWQKoH.KHW=-88=83811888..3::.',
    '/szH/4;1P~~0*0*Nd>00*>>8J>ap|~zVWrzzzzwzuWXNMowttXtrX||rtQ<z|urz|r|zoQB:$BPK`bRJKJ==><8<JNB=43:./uzI/44:;syJ0301;=010AAL>RR=t~|Pnt||ztorWXWV<1MtzXz|t~|tKQW|utXz|t|oQcW-1=BW>LOJRRJNLNJP<JRN34:-:srI.:3:43R;;80)&)00666dtsW;RwoIw~|z|zXWMWzsW;3HW|WrrrwX;Wrroz',
    'z|ztzQ1KH188JR1=31=RRRRRVR3;`b./:.:nQI/44.3V<3>J688*0266>8RboV3bnt|t|tuQWrBrao|sWnroVwtWPB<nWPWtz|ttztWnK;83KBB=.*8JRJ<>BNLNVR1%4.QsQQ1441<SN;==832026A8))LJuo.JatWXu|o/QWMwVV|taotort|Q=BWWPKIWottz||zH;K1383=.033>N=33;NoVB3<%/%Qnrz43444N8)&)&#)28AA>68J>Rb',
    '=8tPQMWuW/QtatMBtnoswwwoI8BotWPKPH1:W|WI1%3313=888888RR><<=p~bB4:3%/XrrrH-4/11))8688666LAL6>1>FLN=V=oIo|rWPPKoP3zs|w||o31=Wt||WNWJ=3-1-*0*8808>==K;88ORNJBPyypB44<.-XXrrI/3//1*8]L>>L6>>6>=*8>=>=JMKXKtWr|WH;HB;WrXtzWHKKWzoro;%3JKK3*)*0*=808=J3J==VJ;RRBbwyp',
    'B//:.4nnrrI:4/.))0pb=1*=LA>L8098J`B>VotnB;nwoW3;3;4.#MaKoVJWQ)-;=)"".VW=01.1K0=23WB===a;;bB3qw|p1/./4:rrXrQI4.*))8PJ>8186=880J0>LLLRXKw~a31KWncWWWXW4%ozM&.3)KVV;3>K..J=9581%)08*KRJ>888;>.3u~yP-//4.<rrrrrQ4-)00<33M>680301=6>bA=RKaat~|8#%KozJJWWVW;WV!%1BKa',
    'wV%3W`O1!.8=WK83)%.8KOJ881*%%<p~w:/-//%XpnXQrQ4%0>=>;.4B><803>A>89=JLNJOotwo<%.n~W==JJW`V31JJtRWcJ=K=>bK8))8K=9KW=*.1<=100.131wyI---4/3rrQrrQr4:;>Sdw<3NB88888>01=8>ORJJpoPWo;!1Woa=K`OWb&88KWLVJ=JK=LOJK=0.%18KWW811110308=1;~y3--//4MXQQXrrr:4#%0wd8RB1*)"")',
    '8=6638=LRJVaKNRO1<J=>>J>83*068Ptc8)1>>>ObJ6>KO8113;J=813.1818=8ayp/--/.:XQQQXrQr:.1*.*.).#)***.*06>88dLObLbt`NLWB#3*8=>8001)=JBN=*)8A8RRBBJLON>WO88=9801)*888R`qs<$--/.IQXXQrrrrrQJ=8=338BB80000389=ALJ=LRRbRLbO;-;#3=J==80=>88=810K=8dJ;OL``8Lk>3*)=2**1*;`BV',
    'qpq3$---4XQXQQrXXrrX:;<MLRpyyqN<33880=830=6JL`bo`RN3`B#<OJ8==KcM0<83O88>41JOLP`RWLJ8%)=81*333RM3qp`-$-/-IrQQQQrrrrXr:434RqywtqqwkV]A838=J8=8L`kdRBRtb`VRLRLK0=xR*18Oo3;R3)%=]8L`ORJ618J81.8831NMay;$---/srIrzrrrrrrrX4;3Noqoa`bJBJRJA88>A=8JRO`J>J`bR`q>J`LRP=',
    'O11)=RL>33838J;%;JOO>J=>;810;3;;PVbn$$$-/HXQQnXPrrrrXrr:4833BBbvtVRN>=8=8030=SJ>=>>Ntb`bN8R`>RsW=8=8LJOR===>J;3=J>>;1<J;3=11133Btaa/$$-//IIInXPPurrrrrrr/33.%;Obqwyy`==0*010=LJ88>L`kob`=8LJ>JWL=>JOLLcULR`>`d``OLB1<VB13=3.1;<N|t<$$$/-IrQXrrXXrrXXrrrzI-311*',
    '=Sbdpq`RLL>10=LJOJ3>``RJRJ>;==JLL>>=RhOL\ORJ=R\LROJJLBWz<1.1311;<V|V%$$--4XXQQrnQQrXzzrrrrz:--/11>LNkV=J>88;=>L>NbL`kbb]JJL>=JALRJ>LOL=1).11338NRR=<<BRos<%%31/133a.$$--/QXQQQQrQIurrrrrrrrr/-$-/1BL`nB3338>J>>;>`RdbOOkR=>>JJ=VW8=L81**<;0JO3;b`R<8;BBuz<).8;',
    '33."#%$$--HrQXQIQXXIrrrrrrrrrzI/-$-$$Vap:#;==JJ>J>NLRROJ8RON;0>=3>61>888=>JJ=LA>JLb`=BVbVatB1.3JB3)%)%$$/4XQQQQIQQXMuurrrrrrrQr:---$/yvp;;NB;>J>JR``B8<=38>Rb118LO18===JR`oe>J=L=;LJBRatqpXJ..=tp.%#&$$-/QXQQQQIQXnVrrzrzrrrrrzr4---$y~~b\N)NbB<BNN;3B<8118`88',
    '8==33AJLOORO`J=LN8=313;Bbwqwsn1%<ta%""#$-4IXXrrXQIQQXMurrrrrrrrrr~X/--$4|nF=3NqR;8BJ<Byw>3)%1;13630=AJ`d```RL>OO>38811;<;BpypwB.R<;3###-/HXrrrXrQQrXXMrurzrzrrrzrrzX--$$16>SkbB38=RBMpR3381.)3L=1338LRL>JL`OLL=13=3333<NB;;arwwPNpR>&#--:QIIIQQrQQrXQQurrzrrzz',
    'zrzruzM-$-1;]`<3/13;3131.13818*.8<8*BRLJJB8<O`L=3).13333NBNBBMVww~~y~R%%.4rrXQIII:IXXXXPuzrzrzrrrzrzpqzM.3ASB%"$.13.13111<<Vp<81.1RNbwb=1JOB>N;83.)13;;BPBHNpnVuwyxPM3114QrXXXXQQQQzrXrrururrruuuruu|spuN>N1%$.333313VRVpwyy~yp<13qwwx34=<BNV1./)13;NVNBBNPwpb',
    'yyxb/"".1.XrnnXXXXQXrrXXrrppsrrrrsrusss|zquN;11838;8;;B~yqywywqx~snMnyva..4`VPN#..$`qpyw`NPnqy~yp:J."$$43MrnnXXXQQQIQXQQXMnrsszunnnnnnnnu~|yaB<1%138JV`owywqpvuwwaV</Mqxb.":pB3...3Sbbta<JNpbszP""$"$--HrrnXXQPQMQIIIQHQnIprssuraXaaXVXnnrz~|p:;/.334/-1/PquBa',
    'xw<3;4%"BwyN.);VN3;BdbwpN;33JJI-""$$$$//HruXXnXPQQQIIIQQIXXHssuznXVXaannaannpsz~sMRB1$$$$$$$-Mpuup:;<B;1:qyyB13:RPRqqsVN<;3<3$"$$$$$-/4QsrXnrrnXnXXXQQQQXnXQQMIH43rrH:4:II:IH:4/#.-$$--.4<MMMnnXXMI::I:MXQXV:;XP::4..:.":4HnMBM;naaVaR`HHIMPPPMMPPXPMPPMnnVMPM',
    'QIH:rn/4::I:IHII:4-/$$4:IVPanXnnaVNPRMII/QXMQIIIN>BNPPPMHHM:M:///-HpRVn`RVXVPQPPMPQPPMPMQXXsPHXIIHH:IQ44/II:IIIII/3;4MnRXPQXXnXnPJPMMNBHHXPMQQH:M>=NXVVLLVPIH4HHIPannVa`VXVXVXXPXPXXXMPnVPPPQP|sQIHHH:II//I:II:441 ;VVdbQQQQMXPVdbOO`apqzzzpaN<M<;4IaMPQMNbsz`',
    'Vnn`anXVpVVnXVXanXMnnnanrrXrXXaX|~|uXQH:/:QII::://11;O>LOnI;BNasuqbptzw||||w||y|yywqbpyzwzxuy|yapaVannbVnsXpXXnP:BX<HM;H;;MXPPXPzzz~zIIIIIII:IIQ:/HMk>JRXXbctwz|zz|||||~||||||z|z||z|y||y||y|su|qVPX8Baa;XnnaPH:<HPV3MPMQ).H);Vnuzz|r/IIIII:QrXrXXbqcaanqtuzzu',
    'zw|w|||~|qw||ywzwwsspssswuwwsppaauwspa) <nB HaMHM:311QP.H.#:#;1%Mazzz~X4IIIIIIXQXXQVppbu||tzw|wz|wz||w|wssXsw|w|ww|wswwswuuwssauyqqsbbqM8Vp;MBM;B;%NM-I3#;.13H#%:Muuu|X:III/II:XXQPPnww|wuuwzzuww||||ywaXssnp|y|||y|w|suwwysqsw|ustpbb~~y|kNNSR]yH-%aP4HB.1:.:',
    'BMBIuuu|Q:IIIIQrrssttwustwzw|wzwy|w|ywpsXanVnsww|www|w|wwwuwssw~|aVsu~~~wRpRJRnkkkx;  #VV.$I;;;;HHMMuwu|Q/IIQQrzstsXaanpuuwzw|ywwzwsnaaVMnsrs||wwzw||||||zy|su|wqywpapkO55RV`qwvtqttPH.%nn8:M%;NVM;<uuwwIIQI:QXVonaapsuwwzww|qrVanPPnanpnVPs~|~|zw|wvhlee`UAA9',
    '92522+22+26@dvqv|wwqqq~qBPanU/QB";aVQXuuwzII:IQXQWXaauuwwwuwusaMaVXVXaaPPPPnp|yywxtlhZ@@5775,,+(++2ASS\GUO`Oktqtwwwutqs~|nan`::M:"4434uwz|Q-Q/:QMWantutssnaVnnVsspsuqnnaVptyxvc_^GE@7A9,,2++,69A[[Sf[id\bNPvqqvtuwwwwww~~zuaM;::1/#$" |zusIHXIIMWputuwsnaPnnVn',
    'pnaXPVntwvxmj\^GF@557++56222,9F[gjg[fSY[kxR/NyqpwtqwyuqqPN;03;BBBM<./-$.I<MQMQXaIntranusnVasaVnsnMPPakvjg^GCC95955,,57@9029F_xvle[fff[]fmyB1q|u]wyybNJ<;83<MMMNMJPsP::%-PaarX<PrWsnapsoaPapwpuunapqlj^EEC529K=255@@52AGAAUUhvyh[__hmfSffeuBNyyqVqsN8BJNNNNMNNN',
    'J<BNz~a3I1XXsunQPVpupssnanVastsVVp_^ZEC@7,*0KK02KKTFKGFU^cvvoje[[fimiSFfASF]Sb|~N;<08JNRRRRRRRNNBPau~~~BH4nzzIXa4Ptznnspanapnss`_ZE@@777+0KKK80KTToO9Wjctvoh_GGfijimefffSDGC@b~P)08>JLRRNNWTRPVKKTCCozsn]4rr4<B1<tsnpnpnnatVVwvZ@77,777(=KKKC0CKctcOKAcoo[GEZf',
    'f[iimimeymfSfCCEA2>]d]`OOKTK^obKKCCCTCOunnMnMQP3.1npXpwrnoVr``vlZ7777?@E25KKC51KWotwcCJ9olGEGfYfff_ii][lxlfffETTCEC@GqjcccccctTCCCKcTWT]q]XqMB1nususXtwtssW\GjjT@7@@COTK(KKK58ccctwwL89KFEGYffffff[fS@7C_cifGfZZTECC7@@@@@AAFSTCTCToc^T]XPuNMXpz`5CnrnnrtR6AKc',
    '[FETGTWcO05KWK8ooo||w>*=KF@Efffff[fffG@CC77cgff[goECECEC@@@FYSGS@TTCTTTcW^uzX"XsrsVKKWWXabcA==KWvoccWc\cK5KcKCcot||wb*8=ZEGGfYfSffSf[E?77CCT_ffGGmj^?CEETCE@@@Z[GTETTZTTc\va<4uuu|sKKWKWTUG@K>KKKwtcbWWW55KC8Wtttvjm[8==iYFYfffffSf[ECCC?CETekgf@FfvvcEC?CTECT',
    'EUTTTEcTT^cccB]NuzzuzKWooCF\Tc`KRK08cttovK5KKKctwti^fff=89UiYSYSYSffff77?7CCCCThtiffF@GmxvoZTET^lgTZTT^TTjoccq1NuruuraVoW?clvo)6WKWK5Cc~W5KCKottj^ZAGif8=CcfffD@fiiSfSS77C7?C?CZoeGffif@[gmm^TZg\_^TTTT^ccccww3PzzzzusuU59Wco*!0KKWTCC,TKCCKottjffGffiU8CWW\if',
    'YfqmmfDYS@C,,C?C7CltF@6SmxfGZGff__ehT^T^T^cjTo~o\aszrpXXdKW`W`J&(*KWCCC,C?CKKtctgiffYimi0KccFlxmmxxxdhfff@EC,CC?5CcG2(&*1a~xmmkhihjj^TTTccjcTczWOP<nMPM8ROOJRcO*5KCTCCCCCCCKotojiffGfiiAJolFcxxxvvvkBeqeFEC?TTCC,5C2((696(AhhkmiFFFWc^TT^ccTcssLB;rrnVNR`kkbJR',
    'W8WWTTTCC?C,Cottt^ifffffi>hwOThxmxxxm[SEG@77CCTE,,0)((+cgC56072+EDE@9F^c^TTTTTcpV>`IuznV;Jy|yywWK8KTTTCC?CCCCcotofiffiiimAxWU[q~v\_liAE7?C?CC?CC,2+52(TcC55202+07ED@7+25cocTccaaa8PInsXPI3lmijxv0(CTTTC?CCCCCCCTmiifiiimeROFcc|~~xvme@?C?CCCCC?Tc55CKKT5+58*22',
    '*)&#*@2)(*9TTKLWJba0IHnnQPhmifffm_*CCCTTcCCCCCTTTTiiiiimmxAAKhjjmmmxyyE7ETZj^EC?CCTC+252(*5500+0*))%%%%%.1.0*80;BrW3<XQXbmmmiffimi5CCCCcCCCCCCCTCcmiimimxU5O^fffYfYfifCTYE^TCC?CTEC599559C92058(****(*%.*.1130003BsXBPXXmimmmmmmiCCCTTTTCC?CCTTTcjmiimmxmO[fYZ',
    'YffffffEETET?C?CTiiZ,KTTTWTK220CKC9CC99KKKKKK8*3310<ntnaQrNmxymlmx[,CccCCCCCCCCTTTc^ximmmxO^fYGfheimiiZZTCCCCCT^^fiwo5WWTTK522CCCCC9C5KKKJBKKoW38;3=KrrpruM]vxyqxycCcTCCCCCCCCCTTTTTxmmxxW[fYZiyvxhgmiZTC?C?TyxijmfwwKCCCCC,C5CCCCKooWWKKKKKWWtW;=;QWronsrs4am',
    'mxxyyTTCCCCCCCCCCTTTTTxmmxoUfYflyx_gjgiZC7TTTTxyyymii^CCCCC?CCC5CCCCCt~~woWWooooWWWWWorPrnrprPpyvyyvxvC?TTCC7CCCCToTT^txxxcfffhyvmm_imfCCCE^jtyyyxvqoTTTC?CCCCCC+CCCCKw|to||snttXozztnrPVnrprnPx|yvdqOCoc5CCTCCCCTooococwc`ffexljm[hhl_CTTT^txtxwxwxcTTCTtoTCC',
    'CC,CCCCCWJ(10=9==88WnonWuXPnprrVQXvkk`bGtwC+,,TTTTTT^TTcTCWK]_fvxmmeelvv^CETTvtojoxwxtcTTjwwtoTCCCCCCCcK8KK=0088=KVKB=BXWrrnXnBBQXaddLA\lW0,5,5CTcTTTCTC+CC=hg_dbkedb]RLTCTE^tvojovwvtvctwttttwTCCCCcttK0=KocottoK<KPKVVnoVQpP4;n:kkldUjK825+55,CTTTTCC7,CTTCF',
    'R`OJ>88**)CZTTTwtvojovyttvwtstst|~WCKKoocW9286KKbt|aWKBrWXaWXX|XVQXHVmyyxT6008K555C59KTTcTTCCCTWVL>=880*(&ETTEcoojcjojovoqtwtsqqw||oKKttoWFKCO`Wp~||V8oPMVXXrX~aXzuXMny|tCccK0=oK(85522KcttcctoWpbJ8800***TTETO`RWcc^c^cvttwqpptqtw|wtwwwwqkdWbw~~o||~X;VaXXQM',
    '~VPnn#%X`OW^cTWW83=KC+5+00KKot||bPVabJ80*+*!CTCOORRVoc^TT^cvtqpptsqtwtwwwwtwxwyww~~tuwz|3MnXXQHB~nnX4 3ubqwcK88>Jo~tXC*0*8K8=WtWMRaWnttB00)&CEKKJ==p|ooc^c^cvtpptqstwtwwtvp]RORdbuwbtusr*BVXXIH;~nnVnH;Prq`qJ;=8o~~uKWK**580*KnPN>`tpptppV;)5C>B=88oaWccTT^obo',
    'kosptwwqwvvkbO>BLN`qppwuPs&PrnQ;::~sNVnr%3nwqboR=8z~|~nKJK8K1*8|pNNJ<B=NRPppyaB<3013VcKKWc^TtsKnwd`bnqqtqtqb\`BJ`Sqww|waNzQrnXQ;::~|Ppnr1Xurs|~~tVw|w|8882K=*0KztaNN<=;=NVVPyaPPwrVaoWMKWocanaPPw|vcedbkkkh_\SLS]pwzsasPVsnXrXMH4:z~/NMruruzy|y||||w||o|=(***K',
    'Vt~pVRNB<JNSBnwVaz~||~|WKKParoaVWMWw|y|wwwywwwxqeebytqnrnnnXnXnQBH34|~M$Pnurqxy~~yw||||~|~=8=0o~sw~|qaNNBBN<Pxpaw~wwwwpWa=KWWrWVKPJKOppwwzwwwwwoqptwbPBrrXrnrXXMB:43z~~4:nz~zrwy|~ywyw|ytt||ttttw~yy|yke]SVkyzpak|uqzttNKWWKWWPWWK>=J9K`W\W``RLLRbP1.:4PrrnnnX',
    'MIH;41|||ss||~z|z|y|wvoco^TTTtwjcjllolwxhekdyyxupU`wwwqpbV<KW<=K8==8999>9>ARORRWbbVPH;MPM<nrrnrQMBH;44|~~~~zuuz|z~|":Ooo^TTTTc~|ywcbe\\_bpbdkvxkdbtwyp``RK<;=K80=K9=9J=JWpsssbaVMHBMPaa;<<QrrXPMBHH:34~||~~||uuzz~Q%:MVWcTTTTcybtyywbdlvqkbnkdwywtpbRA>9>K=085',
    'KWWWoootw|wnM<IMBH<MRV`a=3M;MrPQMMH<;:34~|~|~~~~~||zQ=asPJTttycCeJovtj`RdbbNSkqVdOO>96AKbotwt881otttcWPMWM14HPNMPVVVVRPM<MM;BMMMMM<:H;43~|~||~|~|~~~r1HXQnocvwy`>R`olodJJqvapql]`bkobdodopobtWBKtoooaPVP;BNBBVPVVMMMMH;MMB;3#%PMMI<:;:34|||~|||~~~|~zQQrVMMctw',
    'y|o8!8`btvqkbvxqdqstqkb`J>>JJJJaWnczwwwttts`=NNNVaaaaaV<BBaN3)1!-HI<H;::;:|||||yw|||~~~~rXXnIRooowywtqtkakwttqlkqwbBB11%.-/11;3NaWaM=KrtuspnVbNNN<PVabbaPPPMM:;..MHH;::3:3zu|wzw||~|||~~~|rXaun``ow|ywxwtNLvpqqqsqqn;..11*&1.1;:BHB:..!1JVP<BPNVBJNPWaanVVXVPM',
    'XnnaH:;:3:;:~~~~|z||||w~|~~~~~rXr<<NPBb`apakM<qwwwvpbp`31BLRJ>RN.);B<3!;.!#3VaV;BBMaPRannBMabnnaaXrnQ:;:::;:|~~~~~~~~~|~|||w|~~||Q/;<.):<BVtuqwqwqtpbb`P<.;BJN;.#!.&.% "3)##&BB;VVNNVnpnXPasnQHHQXPHHP::3::;V`nsu||~~~~~~~~|~||||~PVasqwupqqqqpnbnbpwspbR<.".1',
    '%.<RRN33B`ppba<)HPbaaaprVXaprVH-/HHHBPH;H:3:;:aaaaVVapszz|~~~~~~~~~~~sH%4annaaXpqqsbaVbRRNRV``B:1M`VppVPP8.)11;"&asPnnWrbVanXMQPXIMPX: %3:::;:aVaabapprnnsrsuz||~~~~~~~uQXaVaaIIaappnaaaVVVVaVNPVanbV3"13 %13!;NasannpnV3HM:1;MQB;QMH%"%43:3::r`Vappapprnspnpn',
    'rprsuz|~~~~~~sPIVpXPnsppnbbbbbaaabV`aN4;#%.1NPPBHaPB.)3HHHQ:.I41I:1<HI;MQVX;4:;:nu~zrnusprpsrrsssssrsprsuuuz|~X4-4MQIMPpbVVapppbaapMH./H.:aabI44/-/4HHHIIHP4/HII:%-HXpPnrrnH4::;Pr~rXXuunssssssssrsssssssrsssz|saMIH:H4:XrrP:BnnMP4-4/1%/BMM:"#1/.1:4:1HIH://I',
    'NP:3XPPIHM4.MM3:3:rrrruuXsssssrprssssrsssssssuuu~~nVnnnrrI-$4I:-/PQI44HPVVM-.-  .1:H:HH1%)*;::/MMBHBH/--.%/%$4::::aMQrrurrsrsusrssssssrsssusssuu~~~uPXaXnrnMQnIHQQnpnaMMQaaM434.%%//$.:HH1#%4-%HH<:4/-/-.3-/I$/H:Puz~z|zwwuwuwuw~wP1%$%%%%%%%%%%%%%%%.........',
    '.1....1..1.1.1111111111111013010*00888888=8=8=831*10zz~zzwzwzwuw~yV1"$#%$%$%$%-%%%%%-.%.%.%...))88%.......1.1.....1.*1111111*10=LSSSGFFFFAAAA>9=6011uz~z|zwzww||p1""#$%$%%%%%%%$%$%%%-.%-.%.*02252(%..%.................*1*.8L\e_hh_\GUGUFAFGFA@A962zz~uzzwwzy',
    'wB#"#$%$%%$%$%$%%%%%-%-%%%%#)1**.366*!&.0)..........)........=\gh\UU\\\\UUUFFGAFFAA@A5zz~z|zz|~V.""$%$%%$%%%%$%$%$%%$%%%)**0*+&%-.18*%((0)..-..%.%.%.%.....%3[h_\_\\\FUh\UUFFUAAGAASG9zz~z||~w;""#%$%$#%%$%$#%#%#$$%%)02552282(!%%138ED(%-%.%-%.%-%-%.%%%%%.Sg',
    '\\\_\\[GO_UUFFU\UFFFAAUFzz~z~~V%"#$%$%$%$%$%$##$#$"%&*+++2250025++)10>ZfY+#%-..%.-%.%.-.....-<_]\___\\\\UUG\UFS[[GASF6AGzz~~zH#"#$%$%#%%$%#$#$"#"!*+2522++++*+*25+0C@ZfYY7)&%1..-....11.113;;S[\\_eh_\^\^\UU[UFUUFAUF6FFz~~r.""%$%%$%$%$$#$#$%%&+5+0+*.82*22++',
    '+(+&(5FFfff7)......1.111133;==>]_\__glc_g_\\^\UUF\\GFSGFFF~~Q#"$#$%$$%%$%#$$$%.)+7YD5021*22257C55+((2=5657+))...1111133338;6<>L]\\_ec___c__\[\^\F\\[GFGFAF~:""$#$%$%%$%$"$$%1;0+6YYD7592+0259C@5592(+0**65++).1/1133331388==>>S][\_______\^e__c[UUUUUGSGA63""$',
    '%$%$%$%$#$$-13=>26EYYY@5++*+69F955522+*(29E@7+21113333386>Z[_S=BS\\________\\^\^\\_[GF\UGF6>#$%$#$%$%$$$$$/3=>997@F^ifE0+**2AA+)2AC52((9A@F@@5+27688666>ffi^fgSL]\\\___cgc__^d\__^\UUFS[UF66$#$%$%$%$$$$-1<>99AF@9Gim^62928KGO0&2A92(2KFCA@F@A59E76FA>;6^mvj^g',
    'i\]\eh_cg__gg\\^c_\U[[\OFFUG>0$%$$%$%$$$$$4<>9A@AGFAAmx\F[[F0>FA>6==A2!0A9969AFG@5966FA66>gyym^gjme_h_g___ge____e_\^U^UFFUGSA6$%$%$-$$$$-4=66@AAFO\F&BUSS6J]68SU23<0J8)0**69*&@[[E@959FFA@A[jj^jmjce_\__cg_c^c__c___\U[A6SUUFA$$%$%$$$$-.00*9F9ATUjb#.>A908>96',
    '==0!.;aldh`AAAF*AjjZ@A66FGGUF@AZjme`le__cg_eg_____^[\^U[UA6>FUGU%$%$$$$$$1*0+5FK9O\cmv3;>960*066*&)!%N0NhJJS00d8;hm_GA@69FT[TGKFUURRhg_____gh_[\[[\[\UGZU9ASG\AF$%$$$$$-;0259c^9AUchl`<JJ>602222(*+&&=66>6.00!&).1dlS9>6AAFGGFF@FW`dlc___e_cg\\[\^\T[[UGFLSg_U',
    'FA%-%-%-4<A+86F^O9FUdxW0&NOA20@@9++26*!)>=6`]=5&!*0*<bvUF0>OFFT[FKGFeomgg__g___gc_^e^\[UUFFUUUGFFF--$-$-<F>+09OGGAOOLtJ*)0>6**995(06>0&&0<LRJ65*!66*&<lxjA>\FFO^OFcUUlvj_ec_g_\_^e_\_\UUUGFFUUUFFS-%$"$1LA9+8AFTFCee<NJ5AA9666565+088*)*8*=A6=52&096#%3JSSUecG',
    'OGF9\\Tevjcg____^__\_^\_UG^\UFUU\USU-$%.8CACO25FTUFOdd=6>9@960AA@9560038600266>62+&!<A))11<RS=>UWOF6FcUUvvj___\\c_c^\\\^\\_^SU\[UUUF%069CAAFU98F[cF\U8=99A962*>F@9@6*08102622=99650&00(&0;BJ830O[OAAAho\omg\^_cg_gh\__U\^U\[OG\\\USG89CA9>FTO99TUOOjb86>FOFF20',
    '69A9952>6**0>A66AA>60+0&&(0*0*00*J\OFA9Ohoevgc\____e_\_cgU\\[U\\\\\USG5>62=9OZGFFFOFc\L6069999800>F9A22=A8<=8F9=>=2=6=2+++220660&0AFK9AOFWhvg^_ge___cg____U^\^e[U[UUUF9602=F\cFATU9OlK2522699202*6AAA2008>=909A>900J=KF80*62*A92&)=AAAA\cFcxj\_c__\eg_\_\_\U\e',
    'g\^U[UUU6+89AKU^K6lc8LOALA959@@56206AA92**1=96+8KA=8BKBKK60(0620620069AAAAOOdxlcg____c_\_\^hc_^\\[U\UUUU206802AK9>vmOULLK9969999A92=FAA98=PO996=F9=KnWKPW`2)0=>*06606>9AA999Owvgge________c_^\\\\U^U[[UG2225282>6>xxjLAAA96999@A986A\OFA=>KR9JKAA98=WX=aw|L)36',
    '>60))89A99AA99Sxxj\ho\_\_\___\_\\U[UU[U[\G2A9KFT_c>Jbtm\JAA965959F86OUKAKA=8888AA9K>0*3K<KXtN*8WO62)36>GAAAAAAOoyjc_____^\___^\[_\UOO[U^UG9T9FAOj\>WVcxxO9A669AA@OFLecAAOKK9208JAJK>=88=KPWsMK;<O92*8>6AOOALOAL`tv^__\^\\\_c_\_\^UUUUGO[GG9@9CATh9=tobcxlO59AA',
    'AAAAOW`WOKJ>JJ>K=99=9KKKC=;KnoBBB=6A9222226FAAOFOUkxg__\\\_^\[[\^\\U^[[FAAFG5@99AFT9Lvmc\oxK296699>62JO\OOL83=KKK>6)*889K9*3tr<B====9A9029699AFAO`tyo^_\^\\_\\[\[[[[\[\GFF6A+5CFCGF7GTdvoeqL562+6F66*2F\AAWWNKPB=A5)(*8>>9=MtrWW<KW229606GA9AFJALW]tvg_\\^\\[[',
    '\[\[U^\[GFG]A9+25@GT29GA8>oxoOFA226959>6AO9OWcaWoB;K9*008JKKrorWztHKW8>A2+6@A9A`OAO`Ovoh__\\[\U[U^_[U[GGGGUGF@2+59GC09^^=56A=AA96996+6AFFAFFFFK<J>06=009=8BVrtrtzoIKa=>=2026669AAA`dWkbljc[U\[\^U[[UG[UUGUG@@@L525F52G\TG@7()69228696229A9@6=A6)*88200=KK=0KnX',
    'ou|c3HW==L>6692599>9OOOkovh_\U\\c[\[[\jhh_G@F@67\O9AA29FF>A_G00>A0**6AA926@9922C6(&292(39L=8BrB:QttW;KX06K>9A65628\h]FLdotlg\^\ee\_[\elc[GF@F77@OO\c@5FTGA6LA62>UA2099999A99AAAA68200*&0=2*3WX3<otoKHKK1262696>99Ajxj\o\`kog_ece\__\gc^[UGF@@677OFTU99c\\\6598',
    '1=OF622699LFF99FK6089252*0220==KIKWWWH0K3)8E9@528JlmixjUvcFWdhg__\[_\^\[\[G@A@@7AAOLFF6OjTWlA0000>J>92*666LAAGA9L90*(*>K552209JKPKQ=K*11(889@96280AFhxhAU\OOOch\UUUU[[\[GGFF@@6ANPROO=2OOAAKA(!*3>A650*666=82AA96650&&.29625821)3K=2888*KK0(0)3`=*J>dxU9eUO``b',
    'eg[UZU[[^[GFG@@AANNNLRL2399LA99*&*>R>262226220088=K699*#&0650052*#"=9*.KI3P300)"3d01kLelAOjTF````c_[[[U[\U[GGAJNMBBJLRJ9LA>9A6>9*R`>6=L=>926622*0=L=66+#!866**08+&"=K1";888#.80.;LJNBJeFOl_FGO\R``_^\^^[^[UFLBNBJBJBJRO>=L69bO=>Jat>6AJA`J2222+020888=2)#0952*',
    '())&#8>*#=KWWB;=03V`kkBUUAejTGGFOORRV`O]\\]O><BBBBBB>BJLOA*08=clJ=>JwyRLJL`622+22220(0JO>**25220**&"!62*1b`<dyvO3%3<88=FFUgTGUTFdOJJBBH;H;;;;<<B>B>B>BJLOO8*)3`xRJ=8`w]`F9A6>66992220BOO@2652621=<*"&95*8]L3SxyxvL8*>=*6[^ZGG^F9UF=;:44443:;<<<<B<><>BJR\A>0)8',
    'kx]NJ>kvkyO69Lkk9665603O\AA>56268)/OJ08A>69FGUEA\lyxlUjS2A[Z^_UcZAAF8141433:;;;<<=<<<><>JOK>9O<3RkL=>Nxyyy]9>RtbA>=2230LhkttqbJ22&#<<BtwvO96@_j@9]xvlmjU>A\ch^\gZEEE60.413:;;;<<<=<=>BB8JJ86Jhc=J`>38n|yxx_LA`dRdxk60886J`ObtpL62*&*&:y~yxS229xv76lt\gjF6=O]WG',
    'UTAF@7560/43;;;;<==>63<>;)B0)>W\h`LqvJ3Rxiimxh=JawyvvL=bbLA>ALdqlLJ2&*3RyyxxjF22>RS5FeFGG9>=>LOU\A@G75+6@6333;;===9668=3..3)1Nec\dObmxd=9FLSmv<=Rbbck`lyohjhhkxyyVbR&;pjhyyyjifF6;=97962AOLA=>AAFFAC@9+(Af@6=69>996>=;3.%.1*=JUchcekvxyL023.3]`>J>L`kelv`kvveO',
    '`qypxyVRqhhvymghiYexgfE5*0LOORFLAFOA9@A60(+iiZFA9>6=FU[F2.%.$1==OUelvvxy~k006><PS>>AO`vOOxvvxxb>8BbbnwqN>Vx`bmmmifmx^gZ922>Oe\\ceUW66C9920+[iG9;8<=<fiYYZ2..$-==JW[cjvtlbkS26SSBJ=AO`koJLxyxyvlO=BJ<<BNLL`kdlmmjYZUF@9FG9206emvxveU999692(*AA=;;=<><>EZYi@).$$',
    '=KAOUgvjO>ALLJ81;PdLJBO`]9Rvyyxxjmlhhekklmh]ehjj^ZT@596AU_O95+9xyxmh_@6AA52+*33;;=<><1.16EfE0.$$1>AKO\oeOOh\>==VxyxR8<LORLNqyyvglxmjjxxxmmhemj^[GGF5+0AOW_O995+]yxmjf[AA69500;;8<=<;.-%%-.01..$$$-<LKOU\ovmmvkvy~yyR>]bdvkabxx\OvyyxcUmxmmmjgUGL8*99+*8LUUUUC9',
    '+8xmig^ZA99A6133;==;3.%.....%...$$$$-4<B\hvmmmxxyyxyykexxvxmvvxvLLoxtxk>Alhg\F9669+&RO92+9UOT\OA2*mii^ZA>=>83338=<31%...........--$$$-//Jcmxjmmxxyxxxyyyyq`lmvxmA>LeW\cA0J\UOLdF65=JdOFG779FAFA>+0mmGGF;434338=<31.%..%.%.%.....--$$$---/BhvmvvvxxxxxxyyyL1Rjj',
    'mxO96Okold02cjceO9502>>Uj^G56OGC>=+8mjGA:1433;=<31.-..-...........----$$----MxxvxxxxxxxxxlbJ8]hjvxjF6>Oeko6(JGFA99+*008lm_C52AAA>2*LxgG633;;=;31..%..%............-$---$$--$-]xxxxxxxxxxkbkxylWUOU_\F96>FO9(099992++*6dxx[A9,2522+8mjSLG[>;;81..--..-....%...-',
    '..%"---$--$$-$$/Gmxxxvvxxxvxyyyx\FFAKGTGA99@C2(992++*+2KjvcA5A99222=hxj[fiZ631-.%.%..%...-.......# 3-$-----$---$-8UmmmmxvvvyyyxxoOOAA9AAFFCF@5(++*+2225669F90AK56=FjmmmiiZE0.%-.-..-..-........- #<u---------$$-$$-;LgmmxjgelvmmcdeUOA9669FFE9+&(2FT@+0AA9A2(8',
    '2313U^^i^^@EE5.....-..-...-11...# .Vus-$-$-------$--$$-4FijmgUO\hWR`cd\\OOA999C9+(+6TEC2+2TC+((&*1/18EYZ@77@76*0.%..%...-.....%"#;punn-----$----------$-/8A[i^JBRRRLSWWUW^\\OF97,((29ACA2+2*((!&..1.->YE,676562*..-..-......%#")Pusrnr-$-$---$----------$---8;',
    '//:<NRLRROOOOWUOOL5((+55565++++(!)-.---8ZE7@E6272....-..-.-..#"#<surnnrp-$-$----------------$--$--//4:<B>JLLLLLL><=0(+2,552+(02(&-.-..%-6E66E@601*..-......%##3ausnnrprn-%-$-%-$------------/----------//4:;>>><=830+*22552**2(!%--.--.-.2..0@66A6....-.%-%&)N',
    'zuprnrprnrzz~~s% ""##%%%%%%-%.a;H34):<:BM3H3Wocotoc+CT+9tO9KTKO|w|oWpoT5C5=MNJJNbb8w~y|z|zy|pnSaH%)....%#Q|~|3    "#%%-%-.%.%HV;H31/.HPHBK*<otC(|wT+TT(9tTK9KoWtcoookcC2tC+=BKPPpu=W~zwzw||zzqd. %%%....)#~V     "#%%-....-..aM;;:3HBHM3McWtto95WOc7CTCTto|o`y',
    '|OWo`wwocTC7+=BNWposa=|yzvsyz||uqa##)%.)...1:  " ""#%%-....1143nBHH3;MM;K59|ttw|o~T2t5(oo+2toWcCcKR|t|wTCTC,,M<Mosstp=t|wuzyzy|qqq% %%%%.).. """""##%-.../3:34;VH<;HMP3IoT,tt95oocoOoCocc,+|otT(A|w|w|w9W77,9IKXnpbpp8W|y|uyzz||pd.%##&%%.%."" "!#%%-%%.143:33',
    'IM=H;P<;<:Wtotoc(+7(~|CCt,CCKw|t^5WwwWottoCoT,KIW5KsbabKB|wyzyzuwysqN3;1##%%)%"""###-%%%./34:;:;<M3;<;;HKHKtw|Wo7TKc~tCOo5(ooo|tcToot9Ww9KKtT(5=TC+onbaK=|yuqzywzzqqk;<B<1%#%%""!"#%%#%..143;;;:BPB;B;3M3BoKc|btKW|W,oWW~C+c|wwtT+W|wc9woTwcC0cTC,KaWppWBwzwsy',
    'zynqysyd3BNN<3%%""##%"#%../13:3:3;MPBH<PB:H<tottC|T+~T(c~WWwT9t~wotowwoW+twctt5Cc,+WWXoppRKuvuy|zunq|pyp;<<BMNB1 " " #%.-11433433BPMKHBKBB<Wo|~W+WoKcCCo|tcttC+|o,twc|wt|~tCKtCwo,(KXWapbRJpqwqwqxuyysu]3<BBBBNN""6*"#%%11/1143:;NBMKIJMBBBowoccTWcT(CWKooT(TT',
    '(o~9ooW|TKwwoCJ~Wc5CCWVVOabK>bpwqqppwzuyys3<<BBBMN:J7,5#-1/../143;<M<HPBMWPKWt|WOWocUT5CTottc,,oTKK|~t~wC+cwwWt|tc,(5aRR`WVKK|qkqqbqwxz|yy;;<<BBBBBG+!7)...=KF;13;<BB<WN<NWMcttccWltboW5(owc^CC5to,9tcooC+||ooOKwo,CCKPWVbRJNwupyNqppwyquq<3<<BBBBN@+(+%..R^FT',
    '^L3:<BNIMVJBBVWcwwWOo~|oW,+~o,5wocco+=|ttc+(~wC5C(o|C,CXWN`bWJKwqbb`pvsuqskad13=;<BBR@,+*%1;R\[UG\c;3<BBMKPVVRccw|wttwt~wcCTtC(~tc|wcw~~|oCT|oT5Cb~tT((WKVbbW=pwpdqaRwqwyppvzS;;<;>BRE2+0.33<RojecU\N;<MIVPVVPWtwoo~uOo|woT(cTTo+wtwtCK|ot~ocwtW~|cCT,CN6WpWK;',
    'tqvbdb`pqwwuxzyyN3;>BB]Z(+3133;;Jdjm\\c`<<BPWPRPPbttcttWt|ooT(9c9c+twtoK5toc5T7o~toto,+,5WKRc`KBvp```kpbpqqwqpuyX;3JJ<\7(6133;3;<OOjtjlvcJIIVKPVRato`c|ww~yKCCoc,+Ca||tt~|to,WT|woC2wCC,CKK`9KHswukqqbq``qpuqqyuaN<3;<U,+8.3313;<\UUoxxoecJIMaaVVRottw~w|pc2(J',
    '~^79ooow~~|~|t|tCJ|tK9~|tC(KVK9VBwwyuqwb`bRbkywsVkpxyR3<[+2jL838;;<\OcBVxvUecVIVoaaaVotwtt~aoT+(9~cTooco||owtt|wc5wocTK~oT(CKAWHnyuyqppqqqa]VwukabNqya339(Gm^ggUGS\\^_L<RvlO@gVIapaboootbt~wwoCCK|9CCKTcow~~wocTT7o~|c(ctTCK5KMHwwqsqqqyyzV]n]yqsp]aSkb`7+Uj\g',
    '^OGFUFOFFUFOG97GoBIVaPbowot|o5t~oct|KC5Kcco|ts|oT(5cwtwtC+cWOKKVHqsqbqpuquxnaqpawqqppNNqpk2+SbekkelUU\GGOGUFF@@\wv:HaVPtcCs|FCtwT+K~oCWoTW|wtcwt^5CCt|wtC+KRWWV3wqBqqq]pxnqqunvnNpnqaNdV]p,6SNRV`kxxvvjcGUUUZZ[lhxtInnoskKtytw~zTCcwc,=|oC+|ww~oTcC+Cwoc75K=WN',
    '4qxbbvbqbakpdaxpnkMJNdVSbPNb2ARBLPdc_hwyyxvlllh_c_GOjoaaVbottttw|cC7w|cCW|oC5wTst,!KC2ocCT929WX;qqbRqkqq]n]VpapqpuBk]nq]Vqkp+ARBNNle\^UgeqxyywvldUUU[\taHQato\,5tTC(K~w|ocwtwoC(o7!>towc22KKVXVw`bbkdbvqV]kpqq]nqqNkp]aP]abp2exdLkxeA5+(+(+SkqvyyyxvcUlxbMQabT',
    ',+tWT+Wt~wo9t~~wTKwcTco5Tc59KrXb|takkbbqq`LV]bkN]Vq]Pxpn]aaqPNUkUFGO@,++,77A[,2elxw|yyxqetxoaaXaCKwcccc+w||ot|Wcptco|tc,0>WrrW|~uqkVd`]pRNqkN]ppBqunSsypuqqqqpkGAF@,,+5vmjUhj@,@UclyywyywxvclbarrosbwcT,ccTw|cT5to7(TWKJronMKr|~tpV]Vbbkq]q`<]pSpqqnnNqys]Mduk',
    '\F@5,2,+,*+=elv^77@GUUekovwyyv\cgcaXnsopW9oc9KwcT5WcTKWarzsM;3Has|wpxndSbkqRb>Nv`Vkauk]NSsz]BPdP955,((+,++2A[\TjgGZFEFG[^_ehvxvcUc^c`apuzzuusptuutswuunaPB311:<ap~zzqdpJqRdNbSbNkbVdzuqNkN]skqVp5+(++2S[F[jg^52Alj^g^@7@GTGGT\hl\[FUoG9=>KWbopnaVPPNB;<;331314',
    'BVn|yzpqkSaVka]bNSpbkVqqpM]VNNxpSV9+(m~~yGGjv(Fh9>jF2FGlj\GFFFG\_ojZ,(Z6(0*)1)*1*%&...3JRRWovt13HPat|uuqSB]kdLVJN`bb]bd]Vq]P]BSnnS,+Gvx]_g[j^!+~xdx@,@+`~jhjjTUchhvj,AgC2+""" " ""-;Rcho^UFjk3.3HKXswuqqBkqSV3N]wbkaN]n<SpnSxMMkdbd@[F757FG^UEEFA5++27,_yvc_j[',
    'G[kvmojjGE52*%-%.3B]\gG@FGUeyeB14;:Mapwyuqp]pS;VkkpbkNpbSBkP]B]P]aa8y~\@F@@797C9@5,@F7,++,9lxlc^^G@Chmj^TF7(,2=BRL@[E@9@FGdeV;311;3BVnuyuqnSS;PxSbdJVdNbNSbBNJJdpd]NewdAFGFA@9@@97]yygZY7(((6hxvgcZ7Emjg^GE,((,7OU2@99603<<31131:;:BPaswuqqPSPxvSLR>Bq`]bbS1h<',
    'SNVpaRUpbdkkjUFGGFFghxyGE[iE,+((6lxgZ?Fhj_j[C7,((+(,0####%.1;33;43;1<BMVnwyzpHqvdPk`88]w`RpRN8SNbb<SaN6baa`apOA5hlF_gly@,5EyZ7,(!(FmE7lhvj^g^E7,,((((&" %%.133;33;1:B<MPnwwu]N]dP<v`*`V]R`bRN=dVdnS8ka(S`RVRb\9+Fy`Gghm@7+,yygEE,((6_mF7Zxg77jZE7,(((+,*##%.13',
    ';;;3;<<<BPasqynndqBNvBk]J`RVkRJqRVkpaLR`(9VRRNak95Fly`Gjm@,(+Fyy[Z^@56lg7+7mmZ+@mgZE?,+((,++)1133;;;;<;<<Matuwuxn]M]]MvqJ``NbRNqRRvb`VRL(2VNNN`v9@F[tx\UjE,(,,5xx,xxmjx^7++E[yE+7jg^ZC7,,((+++*8<;;;;;<H<KQnwqyX]sSa]xppR]a`qa`RLqpbVbbJ!5RNRJRvFAUG_wwk^E,(,Z',
    '7+vghwklvg@@,@,mm7+,jjj^YE?,+++(+,,29=<;;<<IRaswwVpMSnbpb]<V``qkpRJqVbqkB;,LRNNBRvO9ZFUxtql@,+,_G7+evkvpxjGZ?@+Em^7(+E^i^^^E?7,((((+,7<;<<<BMapswnNSqSaqVNk`kabbqJ`pdpkqBNLPJJNJNl\6GGFZvqy7++,x[F7+\kvxxlZ[Z7++ZxZ?((9j^7EECZ?C?,+,A>;;<<<BNPasyP]MqMqq<qqpbd',
    'VkwRqk`bqvv<;JJJNBNljAGECFGvy7(+,ZyGZ95lvvxlTZ^7,(,ijT?+(Ej7++2)02226JJ;;;=<BBBPapwxP<q]X]VxqbkaVvp]qVJqqNVP.;BJJBNlvAT9@j77l7(,+@xv_G@AhxxhG[^?,+,Ej\Z?,(^Z,7E&###.0==;8=;<BBBPVnuqMSqnqpPV]PbSywV]``yb8./3.1;NJJNkkAE9@^769G,77El\lcUOGoxlF^g@,,+TmFc^?,@if@',
    '(,2,208==;;<<<<BBMVasvnaVysPBVy;ppd]<4;-<:%.1:%-1BNBNRVF@@5Z+59fZE@,5F_vhdUUxvF[jZ,,+,OLL\^EEZm@(,++,,+26>B=<<=<BKPapyqMqqMkn.qNSS:#"""""%%/13%%#1NNJNV`9@+ZE+F[xl6+(7@exvc]o_5^gm7,7,7RLOeZZZ^Z,+++,+((((2AJJB<BBPVnquvyuxqH3NN4-""##%#%....3#$#$3RNNRS@@,6m7',
    '+@[xmE+,@5\yxekU5GZm^77,+ALLUj^Z@iE+,,,,,,+(+,59OWWRPPasxyuup]PB."""#####%%%.11;""""%BNNR`A7@+fi22@Gxm[@799dxvql@5@m^77,(5LLLdm^?+ZE@@77777,,++,7@G^cknnwyvSnx%""#"#####%%%..13; #"" 1PLNVF77+Eig,22UmxlFAAF\txx7+Fmm@?7,(GLJLe_Z,(@@@Z@FF@EE7,,5555@GgJ-Vs44-',
    '""#"#"###%%%..133;# """";RNRU7,(2Zjg,+AjmvjUUFOevy@,@jxZC7,+,FLJS_AZ7,77,776>A@EEEE?777@ZA """" #"##"###%#%..11:;;##    #NLR\7+(+EZjF++@hlljh\O\dxE++@ygZ7,,++FLJhFE^,+i7+7,!#..*0010**&% #""###"#"####%%%...143;<#$#" " .RR_7((+7E_O@++Fjlollc\_vE(+,mm^E77+(',
    ',ALUg@FG2SY++?,! #""" " " "####"#"#####%%%%...143;;<####" " ;Rd@(((E_FJS@+5GjmlxxhcjG+,,]x^^7,,+++SSgZ7AS>>Y2(77( #!#########"########%#%%%../33;;H<#####"  "Ne@+(,&;LJJSF,5Acml`bll^,7,6xg^E,,,,+5_[E79>>=6Y+&,,(  #"!"############%%%%%...113:;<<B##"####  #',
    'dY,,! #1>LJOA5,9GdBNRbl@++2xjZZ77,(,+ZmE76>>>66Z,(,7+" #"!##########%%#%%%...143:;<<BB###"##$#" -G7!  ""%=LL]F555FOJMNaU7+2mm^^E77,,7+Ei,6>>>J>6E,+,,,& ##"#######%#%%%%-../133:;<<HB<#"####"###    # " "#1<JRF9,,G\NNN]E+7hm\^Z777+77(,@88>>=>=8@7++7,! #!###',
    '%#%#%%%%%...143:3;<<<<<;##"#"##$##$" "#"!"" "%..1BSF>=NNNRE,ShmgEEE7?,7f@(+F>;>SSFF6FE,,7,& "###%#%%%%%...14133;;H<H<;<B#"###$######## #"""!" "##%3B<1;RRLF@SVkk7(+@AARU^Z+,@S[mii_>6FE,5,,+""#%#%%%..../1433::;;<;<<<BM##"#"##"#######""#"#"#""###.31.<NRSSNN',
    'Rb@((,LJ>LS[E@75@EG^GLL>SZ77+,+##%%)..../1343:;;;H<;<HBB<B""###"###$##$####""##"##"#"#%.-.;NLNNNSP[+(+9>>AJL]_Z@72,7A@FFGGf@+(?,(#%...113433;;:;;;;H<BBBBB#"""###$#"######### #####"####%%-3BNNNLRS7+(+6<>ALLS][GE97555,@9@ZZ57,77..141433:;:3;;HB<BBBMBBB;# "',
    '#"-%"#"##$#$#####""#####$###%%/<SNNNSG7,(23=<>JJLS\[GG@7@6,5557F7,,7.11333:3:3;;HB<BBBBB<<I<|M%"""#""########$#$######%%$#%###%%<NLNLOE,++118;<>NNS`]UUGGE@57@+(57E6.4444::;;H;BB<BHB<<HB<3/z~n1 ""#####"$#$##$###$##"##$%%$%###%;RLLSE+(().33;;=>BJLS\\UOGF@A',
    '75,+22+A9A99>=H<<BH<B<BBH;4..%uz|zM&"""###########$###$####"#%%-%-%%4LRLG7++!..113;;<BJJNRSUUUFFEF75+(+,77,+,6;<H;<B<H;4.)%%).uuuz~r3#""##"#$#$#$######$#$###"##%%.%%%;NOED72#..11338;;;>B>JNLSLUGG975,25,,+,;<<BB;:1-%%%-....uzuuu|~P1%######$##$#$#$#####$##',
    '#$#"#%%%#.3JGE@...1111111;;8;<<=JJLNSSFF955,+283;;1-%%#%%.%..-..H396A@@@GS\\U[UUUUUUOO_\\\OS\]dRdGU[G[GG_gfZZEEESdlqkkqqkqkqqpqpkbbbpbpbpbpbbpbpbaaXPQNV/-$:QPQQ676LGAGG]_[UUGU[UUU_[LJUJSGGGG\e\[[G[[[J<>LS316E[]dkqdbqqkkbkbdkpkpkbbkpbkbpbpbbppanabbXH:/--I',
    'IH957ZS[[U\UU[UGSUUUGOJN<U\[[[;<[\\[F[_<BS141GS;/;J\]deNPld]::vS]pkpkpkppbkppkpbpppbpbabbaXQQI/-HP25AGS[S[UUUUGSUOS\SNS\d\d[[Gf3S[]e][_SB]]_]_S4BS_]]_]S]_deP::HM]S]kkpqpqpp]ppkpkppppknbnXXXII/$/@U]]SU[UU[[UU\L;UUe\]\U\]U[][[[][\SS[N-4dS]]S[f]]S_\<$SSS;NS',
    'H:][GASSdqkkqpqpbppnkpknqpkkpaXXQQI/]][[_[[\[UUU]\LU\U_\>USG[[[SF[S[][FL[[L]]S]USB<S[FFSBL]NSSSeiei[S:S]hPM]kqpkpnkppppkppppppkbVQQ:]U]U]U][U\U\\d][\UGG[[GU[][[S[S[[S[S:SS>/S>AA4-Sk_SGSSS[<ge_S$/>S<4]_BS4dkpqqqpknkppqpqpkppbkbVMS\[U]UUU\U]]e\\UUUGFG_[U[[',
    '[[[GSG[S[S<SS:4SFYG6Bdde4B[SAS]][]G><Sfe]e]]]MHe]dkpksqpppkpkpqpppbkbb\[\UUU]\J\edd\U[[[[[[[S[UG[GSSfSS[GU[SGG>J[GFD6@SGBB]e]]S]]_][fS:;e]f]ie]]ekkkqkS]qqpqnqpqpkpqpd\\\USUU\S\]\[U_S[U[S@,%@@SS[GGAL[[UG@6@f><Yf367*f]]]_]ld]]S][BBS4-<]]]SSB]]]]dMSfSdqqpqq',
    'ppkspqpk_\\\U\Udk]U[S[[G[U[??7SGS[AfS[>SfF@@EA>f>;fS3.@DAN]Sd]]d]SSS]]]]N4:]SMSN]e]kS:--:f]qsqnqqpqpqpkp\\U]]\ddUU[[L>UU[[??[[GSGS[SFS[[GG@DGf]fN;f>AY;8/SSSS]]SAS;F[][]]SS-MB:]SS]P4HH--]ekqqqpppsqpqpk\Udb]`_\\\S[J<[G[SE[GSFSG[[[SS[S[[G[][]eif]fS-;<SiB]]S',
    'N<[<>SL;S[]f]-:HSS]Se]/:ePMe]dk]qqqsqnkqpp\UUedS\e_[[[ffSSSf6SfSA[S[S[[[S[[_][_[]]]e]SSSfSSB:-Si<-][S>SS[S]]kSHS]4M:HSeMH]]]]ek:I4ssq]]nkqk\>=_\\_US[G>BG[feS[[[G[[[GSFS[[S[]f]:S]BfS<fS/-//-/]lfSSff]Sf]]f]S]]S44HHSSi:4]MM]elM/Qsqqq]S]qe][U[\\\[U][AA[SL[G[',
    'G[][[[[SS[[[SSf]$/fB4eSBiN//M4/MIMSi]SHB]eM-P]SSMSS/HiSS]HM:]S]]ekkqlSSlHB]Se\__\]_]UU[\_]f3;fG[[[[][Sf[S[[][[]S4B]SSfSS:S/MM4-H:-:P4I:4:M]SMS]]]S]I:eSS]SI/S]M]]kkk]]]]H]][e\[__[\\[][][e[SS[[[][[[[SS>A]f][US>[NSfSS_N-/]SS4M]SBHMSl]]]/M]SMSHS]S]]]]fSH]SS]',
    'e]S:k]M]q]Sf[G_[\[[][[]\[U[[]Zf][[[[]GSS[SSf][UASFASSS]]_S-/HfSS]Af]-]edSAi]4SSNSSSM]f]]]e]MIIHfSS]M:]]kke]]SF\\[UUUS[[\[[][f][[[[[[[ffSS[[U[]G[ASSA:]]]SSSMS4]]S>4HHe]e]SfI-44SS]]NS]]]f]]/4/H]IS]]HIkndk]f[[\\\][[[]U[\[[[][[[][S[[][GFS[[[f_[USBSSfS<>S]fG<',
    '4/]:4N]]S]SSf:/SS]]S]SIS]]]]h4-4]S]SMS]SH$Ive][G\[\[]\]G[[\[[[[GU[[[[[SG_[Gf[[]B_[[A>SS]]SSH]]YDS:SSSSi]4I:4]]]]:4]]]]MSM-]fed-:l]e]:/I]M-]qk]Y]_]\[UUU][U[\[_\[[[[S[[[UG[[[S[[-Bi[fSS][SSN]f]fDDFS]]SSk/-4IS]]S4-P]]]fi/-M]]hQe4H]4/MiiMSkH]k][\\U]\UFU[][[\[',
    '\[][[f\][GSf[A8[SA<[_f[_]_S4ASNSSYD@SS>]Sd]]kheSBS]]]BSS]]IM/H]f]HI]]/-]d]M]:/]he[\GS[\]__][[\[G][U[[N[[[[[f[EGfU>$]fSSeeF6Sf/-S4[EfSASfI:k]]MM4Sfe]N]<<f]]H:H]ee4S]d]:]XS]SP]Sl]eUUU\U_SJ_]\AFG[GGFF-BZ[GFG[[__fBMfG@>]]GFS<SMB][fm[6f:-Hi]]:4S]:HS]f]S]eh]Sf',
    ']S]f]S]]k]]]d4eIMSShUS]]U[S;[d\AG[\]fAA@Sf][S=[[_\[S_[[_eeSGFEN-:M]edBSS]S/Ik]]ieM:/4:f]e]Se/4IS]MSM]]]]]I]]dH]S/HS[\dSS\S]_]_de__][SGFS[\[[f[[_[_S<S_e\]eek]NS:$MSiS-Pf]eS:l]MM]::Ni<Sf]SN]4I]SSfSSS]k]hHP]]e]::P][d]]SFJ;]d\\]\]GUSSAf][ddUS[[\[S-Sg_\__dhS3',
    'NfHMi]-4h]]SS:h]BMeSSNSfSS]]i]e]h]]]]HeH]]e]]]]]]P]S]]de]FS_NS]_\U\[][[S_\\]\_[U[[_S]:-m\_\d\[[[SSS:i-:ihe]]SS]khh]Sf<SSS]N]]]M-:I]]]eS4]H]e]]]]]i]]]e\]_SJ_[F\]][\[_U<-]_[][U[[[\[[[B/]__\U\_SBffSS_BS_ShifdPSlde]SSfSA]]S]]]]H-4]eeSH]4HSS]]f]]]hel]dd_S-/:A',
    'A4]_[\[S4>f]\[U[[[[[\[fSJS__\S\\[[]]gee]]_H:Ie]h4Ih]]fS]k]iN-]]S]fM4ISeS]I:eS]f]]]i]]e]hed\_S:4NSB_[_[\U[f][U[[\[\[\U[Ui@<]___][S4-S_e]SSSSS4Im]SHeiSS]]e]44-Hhfh]MSSSBf]If]]ehe]]]ee]]Neddd_]]f]][][\[[_][\[][[[_[[L-][ffS]hL[[SSBBee]SS[]f]B]N4H]e]SF]]_M4QS',
    'SSk//MS]]]MS]]e]]ei]]fdi]Meddedf]]SA]S\__[\[[[[[[[[[S]S/_[Uk\GS>igfGF:i]]SE[[]f4:d/4:]h]SSf]]SP/M]H4HSS]i]]MS]S]]]ef]ed]ehddddedd_efSBL[[U\\UG[[_[[[[SU[dS][D@A_<SgiBSk]hS;SG[i::eHId]eefSB__SM-4m::f]]]]]]fS]S]f]]]eelee]dd]Ned]]d_];S[[U_[[[_[_[_^[[[USeG776',
    '?f<4__\]]]]_S[SS[NPSS4]MS]dH:fSf]S4:PM]]]]S]]]]fi]h]e]]e]ee]d\]]SheSS]_fSS\[_[U[[^\^___^_[[g@760D@f:]e\_eS[_iS[GF]]d]e]I]]]]fBYSSS]M]i]S]SSYfe]]]Se]i]fde]ehe]SMHle]S4S]_[][\iB/g[US[^_[\___7DDDDEG3]iee_];NBB4[]eeeS]]]MeeSE>GDYfANe]]SSSSSS]fei::B]]]de]e]ed',
    'S:Se]eh]]iSB_[[[L<g[[S[_\\[\eZ?77?7;;S_SSl_\BN]i;Sh]]]]]S]-]mGYD>DEY4Bi]k]@f]SGSS]i44]]ee]]e]]h]SI]]ed]]__JBf\[U[[[\_g[LLg__hE?77?SSSSGS4]eieS_]he\he]PSMe//PfffA@Y@S]hkeiSSf6SGG]SNIeS]]S]Sf]e]d]]_]e_SSS]f\UU_[[[[[Z[\[____ZYD>ffSFGSYSNSSeN<N]BSSde]]SS]I4/',
    ']ffSDfS/Sh]SSf]]fSf]fBMfS][]S]]]edk]]eedeBNS]e_[_[[[[[[[[[\____[f]SiS@ASfSSM]]SB-SSH_J]heeSF]S]:BfSSSSS]eeSBeeh]S[f]_Se]SG]fSfe]ed]SPke]Sf]iN/_g_[__[_^_[U[_____eiheg[BBiS4NSiB-H[S-e/:edk[S[e]i]eSSYSff]eSSh]h]]S_h]hm][SfS[]i]kkU<Bh]]G]S]44_g[[_^__[[SU[[__',
    '__ge_]_]fe]SSe]_SISeN-l:-MNdeee]eehefBSf]]fhh]]S]hf][]f]:]SS[f]]]]ke]NV]\\[S>SS______[___[U\_U_g^g_USg__]_e]e_[SFf]f:/4MMHHB]]]ehk]mS4>FfSgSHiEG_]e]S]hHBBN@fhe[[]ekdehddee[[AG_\_\__[_\U\ggg___[LGU_eegfS]i]_E@fEfH-H-MHBSS]e]ehe]ffSYSD[i::fEGZS]gS__[eSSfe_',
    '_]]SLkkkekedeeSS[e_\_[[_[_U_^L;_^_UU\eUFF6[SNhGU[>GfZS4I]S4Hih]]S]]]eeGfFGFGfINYEEGSS_]]_e_f[e][[[S[SddNeeeediB4m\\_[\[[_g_ggUL_g__jhhED@1@GSi\G[SGFES4]eS]SSMH4N]4IH]iGYS@EGJSZ@GfBB_i___]_ee]__\gekdedkeehekNShd_]U[________g___ee_eY?761DHil_[fS;FJS]d:<fS-',
    '/Mfd]SN/]iS@YSfeiGFZGSiS;:SeG[]_SSS[e_ddehehdeeekhe\d[U__^__^S\_h_e__GFGZ?6DDE:Sfd__[i]deHSS<SYS-HiS][iP4][GfSf]_g>Lfj]BNS[[FGFG__eN>]hekd]eeeelhe]_eGUg__[__\\g\_dd_ZFf[6DEDS>SfSggh___S:;/SYSf>-Mi]iBB]eNSe[[[[h]hSSNNm[SGSGF[_\e\[Ukhekdkekhed]__\___[_[___',
    '_e\OLgU[ggG7A@DA3f_Ug__[\fSAS;f>FYfSSgegSSfNNSGF@F[d_N4]SSSS[ffSfeNe_hiUhkekhelheed\e__g_______\\hA6_[[g_iA6DAADfiSSNJ_[[[ffGASGEFf[[_h\gdS]_fSAEG[\_]h[SAFS[_Si]H]]S[]GkklddkNeede__\]___g___gej\^g[\g_\_YESYSSfefFS/__Z[ZZf>S@YGS[]fde_S]G[gSA[fgh\_h[ZG6[FA',
    'F_N>F[FF\]klePHeS]ekd__\S_____g[U[LSgUH\gS[f_fSffi]__[SSdfZZYZfYS@Yff[i]H]g_gFF_i__[\\e__g_[AAS[_\g[F[[]UhkkeS-4ahde\g____ee\[FA<JNBjJS]\_[ggiS]]S]]f[GGj[ZYEYAZEfSSSe]]_e[UfG_gS__[\\_[__eUSG_h[[\_i]]GS[kdddMIMlee_ee_e_eeGG[f;<ABg>L[]eg[\jFGi<[__f[[_[^ZZE',
    'FZG_FN[G][_i[9/Fj<B[U__j____ge\N_[[G[]__SG[ekkdh]/Skkde__egek^FGGLL<S_gAA_SR^[U_f[e[f]U\SS\_j_GF^g_eSGF@EZg_h_\j]SfUF__]je_\]SRe_AS@Gf][_SA[kkkkdH]kd\e_e_eee__^ESJ<fFFf[SN;\g_U__[__g_S\U\de^7ZUe^SUfUZ\_[\__]\[_^[[g4:[[PNS_hhG[f>G[[S[[SUkeedlheed\gegegehl',
    'hg\Uf_[GSG_JSf_ggg^gg_g\\SSNBh__FFUd_G@_[_ZU_\__[[_^_S]hPSG[\]\hhe[f[GGfS[FAFhekk]Seed_ege_hehlke^@F_g\f]SZZfg_g\g_gg[][[gJ<VgOegUU[_^G[[^[[gj_]\_\__B]GZ[;[gUSee_g[[fU[[f]ASjhkkkde]__gegegeclleGEFG\hd\SGSA^_g^^_ggGZgg_ge[F>]fFf^^Z_GEg_U_UH:;R;[\h[E^Z3G[S',
    'g\_hh_Z[GG[[[SG_klklhe_ehghh_\jqlle^SGZ[S_[@ZB4i^ggZ^\_gg_gU<h^FSgZY>A[F@E[NBNLH[BBf_EGj[[^gZEG[e[_e__[fG6S[_FSUkkkkkhhhhghhegehlkh_[[fGSdh[^g[gg_g_g^[_g^g\J\gG_ZZA>Li_@[\L3F[SUUfG[_[^g_g\UFFZGG__\e_[USGFS[Gekhlhhehhg_[ghehleele^fFG_gjjgg_g_gg_ggggg_^UGg',
    '^ggZ_AFihg\^_[Ff_[Z[[L[[[[g_g\][F_[G__e_e[[f[FG_]hllhehheee^_h_jhU\^cl_[FEZUNeh_[\_^ggg_ggg__^F[^Y^f^ffggeg_^\\\[_^Z^[[^[g_h\hgGGg[0__\ehg_[S\SU[]hhkhheeg_hjhgehU^G9[j_@EG@S\je__^egg^^g^jgg[U^g^Z^^ZUJ]Z[jgFFGFGZ[^^^_gOU[Agj=Agjeg_gehlkedeh]\ekhhhehehhlhg',
    '\ejgGE9UhggZZG^ghhch_gj^^^gj^cj^Li^i^^jiU][Zgg^^E@FZZ@G^_^__[G^g_j[_gg_g_e_hlk\d]S[elklhehhheh__eghhUFj[_gg^G[Z^ggjgeh_^GGggj^ggjgggj^OhJN\__j^Z^YEYZEY^^[g^[G_[__j_]U__ge_ekqldJSGGkhkhlhhhgghggcgehjg^^_g^U[^ggggggj^ZZgg^^ggjgjjg[gUGL:S]^^g^^^ZE?CCZZ^^[^[',
    'gU_Z_RSG[[[\eeqqq_^fZGlkhkhhhhhhhe_ggjg__g_g\Ugg^ggc^_j^g^^g^jgcgggg^^^^ZEYEfZ\gjj^^^Y?7,CZfg[jggZ^gjjfFEZ[[[ekqzeZA=[khkhhkhhhejjjgghj_[f_g^^g^Z^ggggggjjj^Zjgg^gj^^YDDYZUEDZZ^_gegZET?,,CE^^g^^gh[[g^GFFFZ[_kqtqZ>Gfklk\djhhhhj`Sgggg^_[[^jgggjgjgjggj^jjggj',
    'cj^[^^YTET^^[EE?YZ^^j\^ZEC?,EE^^_ggggggi^^GGZZZ^ekqq^EZ^kkk\[S]hej\J>j__^gfg^fgg_ggljhgjjggggjgjjhg^EFZY^^j^ZZZY?TZTggg^Z?CCEEggf^jg__j]U^fZFAG[ektu_EE^khllh____l\@[_g_f_^f^[Sgggjjgjgggj^j^cj^ojj^[ZUg^j^[ZZZFED^@^j^^^CCYE^g^Z[ig[[g\Lf^^A>Z[Ulqqh^Zgklkkh_',
    '_hhk_[GSgg^f^gf_[gg\\gggj^jgjjjj^gjjjhjjU[i^gh[^U=ZEE@jjg^^Y^^^^[^_G^g^_gg_G^GGL^\\kvqq_\lkklke\_khhjjg\:JiSi^U_ggg_]_jcjg^j^jgjjcjlllg^^fE>ZiGZ^[ZTE^_ecjj>;^^_^^fjg^ggjlhL[S13e_Odvqqklqkhkhhkhjhdhhg_B]SN[_S[__gj[_gU^gjjjjgjjjjllj^_fGEE@6EYFAGZgi^``hgc^i',
    'g^^g^igi^ggg_\S[e\e_Skqbkqkqkkkkhhehk__hgeiiAS__g_LeSU_j^\\^jjjgjgjjhjj^^^YYYE7@YEEF[[Z^FG[[^ggg^g^_^gg^_^gg[__\hgekhdkpkqpqlhkhkhhhh_hgh_ee^^g_g___S]_g^gjgjg^jggjjogg^fY^YYE?YEDYZ___i[^^_g^g^gg^_^g^g__^gg_gU_eehd`kkqqqqlklkhhhk_hhhghg___ggggggig_gjg_ggj',
    'gj^^jljg^^YZYY79YE@EEZ^^gji^g^^_gZ^f_g^g[g^__g__eeeehkkkkqpkqqlkkhkkhhhhhheggg_gghgggggggjjggj^ggg^^jlj^fZ^^^E@EZGA@EZZgg[^^gg[^^_G^gggigg[[_____glekkkkpkkqqqklkkhkeeeehhheg_gggghjgg_gggjjjgjjjjjjvjg^Y^^fG=Fffi.6ZDE^iE^i^_^[g^[ggggggg^__g_jhedklkkkkbqqsq',
    'lklkkhkhehehgehgh_[jgg_jggggjjgjjjj^jjjoiZ^^i^AG1EigFGZZTZjZZgi^^ggggg^gg_^_eg_klehkekkkkqqkqqqXllkkkeeekeehe_ghjggjhgjjjggjjjggjgjjjljj^^^^g^ZZF;\jiZE^Z^iZO^gggfigg__g___\\_gceUehedkkqkqpssqQlqkkhkkkkhehe_hgghjjgjjggjjjjg_j^jjglljj^[fgjj^Gf<RjUUA^Zgg_gi',
    'gggg^_g^gggggU_hhg_\ckkekqqqqqqqqqllllkeeeedhhkhhhhjhljj_gggggjjgjjjgjomj^[^gijj^^]BHh\gjgUggg^_^i^ggUgggggjegh\eheeklkqkqkqsquXpplqlkklkkkhkhhhjejhjggggggjggjgjgjjcjjjcZ__gjjhjgR4NB;O;Jgg^gg___g^gg_ggggje_egecllklqkqkqpqvQnqbllklkkllhkhhhhhlhhggjjiggggj',
    'hg^ejcgR`jggjgjjjhhme/bBdd;gghggggg[_[f_fjgjg__e_chhkkqkqqqkqqqIXqpkkkklkhlklkeelhhhhhhgjjjjhgghghggheg[Ujgedhjhhljj`MN/4`jggg^ggg^_fgU^i^fg_geehhkkkklqlqqqqqXXqpnallkklklhllhehhlhhhhgmjmggghjghgh_ejGGghghehhkkh\^^\dN\jh__^gg^f^UL/AYZZZ_hhhkkkkqqqlqqqunX',
    'qqqpIPlqlllhlkekkhhlkhhhjjjijmgghjejghgj__UgmjhhkklhcGAG_e\jg_^jg_ff_S<G[ZYGYEZ[UlhqqlkqlqqpqqQpqnVIIVkkqlkkkkkhhlhhhlhhgjjjjjhjljehghgjFF_jlmlhkhlh^FGi=R]jjjjgg[UfG3>>A@YFYEEZGUhlqqqqqqqqsqqxpVPnP/kqvklllllkekhehhhhhljg_hhejhghjgjj\\gmvmmlkllh_^i^Hjjjgg',
    'gg[[A><<1A-36GYGYG[SeqlqqqqqsqqqpM:In]L6kkqqlhlllhllhhkhhhgg__gjghjehggjgjmjhmjlmlllljjlj;]jjggggf[AZ-1>YYSSYYZG@S[\FkkqqkqsqsqpPIIqa-;4]kqqqhhlllvlkehllh_hhjjjjjjhjjghhjj\jejhljvkv_gjddjjhjg^^[^ffSA44fYYSffG@f_hdkqqqqqsppkaXVkk4$4-dekekqlllqvvlllmlehklh',
    'hg_jhhj\djjhO\jehmvmvvkgcgjmhghjj^f^fYYg[fGffSfG[_]___kqqqqqskqbpddd]n---$hekkkkkqvvvqvlllhlhkkkhhgljjhd\jhhhlhdRdhglllllljjhjjjj^Zf^Z^[[fSf]fSSfdfeeekqqqqpqpbbdn]nP]H$$-eeeekkkqqvlvlflljlmvhkekjlhhghjjjljjjjdRgR`jhhjlljejljg_fZf^_G[[f]]_]Seekhkkqqqkpkka',
    'Pp]]ddM<2-/-\_dhhedkdqvvvllvlllvllekhhehhjjhcjejljjjldehlljlhhojjh_g^Y^g[g[S_e_hekkhkkkvkqqqpkpVP]d]MI%+7959_\[\dd]pkkqqqxvlvvvmvmllhhhohhjjjjjjlmhhljlljjhhjhvvlh_j^YZgggg;]hd]eekkkqkPnkpka]VSP]PVN1$.55*Xd_\[\ekddkkkpkqvvvlvllllllljhjhjlljljmc_lllmhhlhlh',
    'llmlhjg^^_eeehhhhkkekqqqpabkked]V]]S]f8"-$.--r]ehee\ddekkkekkvvvvmvlljljjlllgjojjmjlmeejllljjljhklvljhhhhhjhehhklklvqlpakkad]bddd]N]E+$-):QQXred__e__\]\ehklhVekllllmlhlhlhjcmjmlojjlvlllmvljlohlllvllhhllllhekqllkPqkkbkdd]a]]]SMSE"$$-XuXrrned]SU\_]U___\el]',
    'kkklVlllllljllmvlljmllvmlhojlvvllllllvlllllolqlkqqqqQPkkdd]dad]]S]][[2$$Iuzrrrrrqe_UGhBSeSe\e_dlllhhhlhlllllvlvmlvllvjvlvhlllvlvlqvqvllqlqvqvqqvpbqkkkkddkd]dk]SSGE*%$-QXXQXQQPPqllhe_B-BBS\\][_gehlhhhhhhleellltllxvmvvvltlmvvvvvvvvqvqvvqqqvqqalkkddddddk]bd',
    'S=AG,#$HQIHIIIIMMMBPakhh]HSB<U__g__\\e\ehhlhekhlkkebMI`lvtlvPVpkvqqqpMXqqklkvlkolkkedd]]\\eR]]]dS;<7&/HH3::;;;8330PNNNkehdS<<USSSHS\[U[U\ehheekhdekekV]lqkqvvqkkkllkbnaVkklkkhkeedddT\cde`J0(0@_80@01;3010*****((*RPRPPVbkeh_SNGLBRBUe\UU\^U_ee_d\bVedllelkV`l',
    'llkbbbdkINmh_e_de\d_c\`:JUL`)(,??+#0**********()(**0PPNRPNNVbekheUULG3Aje_j\`_\^\\\\]SdhhehehdbkekdhhekeheeeeedUee_O`OF4*G7E7+,,7&00*****)**********NRPRPRPPRPV`bke__L7^ecdU\_g__cg^gZgeRh_ckba_\^c___ggg_gd^cd\cUOB;5520C?7+#2503*1**1*******(*(*(*NJNNNPRPVP',
    'Rbkokobcee_eUU\RBN]\c[Wgh]4dj\OP;^W\gd`OVMF^WOTETUAA@C777C1(75038**00*10*0****)*(*****PPRPRPRRRVVckdb`abqkchlhded]]UUUCgddHB]WOOCOR`h`UN4<-4/&6+EEFFCEC97518=8880801**)**********)*(**JJNKPNPRPRRVd`VVVswssqlllhlec\bN,^^_eULSC8A=+TgUUJ$4$-40I-7TETAFFJ>==888',
    '800000100***)**********0NNNNNKPRPRRPRRRRRauzuzuwwtloprrMT^^cg^^^GNNO9C^e`K`nVWWaVQKcOKJ><===8888888010*0******)*)(**(***NJNKPNRNKPVRRVRVRObsw||wpb`bbapqottoqoscvvltoevkbkqqkkbRRKJ>==<====;=88800030010111*1******)****JJNJNNKP`RRNRNRRRRRR`a``RO`RROO]RRRR`R',
    '`bkob`R`k`bbbk`>=====>BJ======888888803001**01*****))**(*0NJNNJNBJNNNKNNRRRVR`RRRR`````RRRORORLLLJ>>JA>>===6>=>JNJJ>J======<=88=888880030*01***.*)***(*)**JBJBJJNNNKPNRRRVRRRRR`RORR`R`O`RORRORLRLLLLLLJLJJJJJJ>>>J>BJJB====8=;88803030010***.**)*))&**)(*B<JB',
    'JBJNNNNRNRNKPRRRRR`VR`RORRRORSORORLLLJJJJAJJAJJJJJJ>>=>====><=;88080800010**1**))*)*))))****JBJJBJJJNKNJNKNRNRRRRVRR`R```RORRRRRRLOLLLLLLJLJJJAJJ>J>J>B=><====8==8830010*01**))*)*))***)))**JB>BJJMJNBNJNNNNRRRRRRRRO`R`R````ROOLOLLLRLLJLJLJJJ>>>>>>>>>=>><==',
    '88888888001**)*1*))*)*)&)()())>BJB>BJBJJNJNNLRNRRRRR`RRRRR`RROR`R`SR`RLLJLLJJAJAJ>JJ>J>>>>><>=====388030300*****))*))))))))*()J=B>BJ>JBJBJNKNLRRRRRVRR`R`RSORRSOSROORORORLLLKLLJJJJ>JJ>>>J>>>=>====8880001101*67.**))))))*()*)B>=BJJJJJJNJNOJNNRVRRORRRRRRRORO',
    'R`eORLLLRLOLLLJOFLALJAJJ>J>>>=><===8=8888000030)*0*))))&)*)))))*=>B>=JBJBJJJJJNLJRRLLRRRRORORRLRL`khdUOOLOLRLOFOLLLJLJJAJ>J>>B=>==8888;880830**1*.))))))*))))&))rI::44////-/------%---%$"%4 XQHH:HXXQQMIIMnrXXXPMXQMBMMMMIBIBHH;:3434434zQH:4/////.-.---%--#""',
    '"#/z~4IH$/////////---$""#-.HBIMQMMMIMHMMHH;H;H;HHBurI:XX-/-$$/$$.-$#$%HXI"HI--""   ""#.4HMQIQMIH/-"   "%4IPMMIIH<H3:3:3HHMrrQ4rzQ$QrH$4I$#:X":zrH-$"      !!&.4;IMQPQPXnnnXQH4-"  "-;MMMH3:;:3:;HIrrn:IQXIrrz//~4"QuH::$""  "&%.14:HIPXXPXaXaXnXnnnXVPQQM:-"  ',
    '-:HH;:3:::;InrrI:r44QQHz"zr-IIH/-/14;HMMQMQMMPPXVXaXaXaXannnnnnXaXXXXQH/" "/:;:4:HHMnXuQ:XQ$4u/r/IQQI4-.3IXXXPQMMMMMBMMPPXVVXVXaXaXnXXnnnnnaXaXQHH-""-:<H;HQXXrrHIX/-rIIQQH4).3IXXPQPMMMIBMIBMPQPVVPVPVXaaXaanaXnannnnnXPQXM:-$-:HMQXXrrQ4XrXHQII4.1HQWXPQPPMP',
    'MMB:<IBIKQPPVQVPXVXaaaXaaaXnannnnnrnaXXIH4-/3BXXnrXH:XQII:4:IXWXQXPPMPMMMH<;3;3HBPKQWPPPPVVVXaaVXaaaXaaXnannrnnaQQH4//XXXrrIIQI:/:KXWXQXPPQKQMMMBBH;333;IKQPPPPPXPVXWXVaaaaaaXaaannnnnprnXQQI:QXXrXQII44KXrXXXWQPPPQKIBBIBB:3:;;BMPPMPPPPVVVXVVXVXVaVaaaaaaaan',
    'nnnrWXQMQXQQQIH/HXrXrXWXQVPPKQBKIKBH=H333;KIKQNPPPVVXVVaVVVaaVXVXaXaaaaanaanrrXXXQQII4HQorXWXXXWQKQPMKQMBI<BH;;;;;HKINMKQKQVPWXVVaVVXVaaVVaVXaXaanannnoXQQII4HWrrWXXWXWQVXKQPMNMBBB<;3;333HMKPPMPPVVVPVVVXVVVVVVaaVaVVaVaaaaannnIIH3MrrnXXWXXXVVVPPPKPPNKI<<33',
    '31188IKMPPPVPPVVVVVVVVaVVaVVXVaVVaVVaXWXnnQHHXroXWXWXaWXWQWPVPPPMMMBB<:11131=MMKHRPRVVVVVVVVaVVaVVVVVVVVVVaXaaaaanIIarnXaXnXaXVVVVVPPPPPKPNMB<;31113HKMPPPPVPVRVVVVVVVaVVVVXVVVXaVaVVaaaanMnrWPaaWXWVVVVVVPVVPPPPPNMB=;31)**;KIPKPPRVVVVVVWVaVVaVaVaaVVVVaVaaa',
    'anaannnaXaXaaXVaVVVVVPPVKPPNMKM<;331.*HBKMPPPPPWPVVVXVVaVaVaVaVaaVaaaaaaaanannanaaWXVWVVVVVPPWPPPPPKMBM=;3;33;KHHKMKPPPVaVVVWVaVaVaaaaaVaaaVaaaXaaannaaaaXVVaVVVVVPKPPPRPKPNNBB;<;;=K4;B=HBPMKMJPPaVXaVaaaaVaVaaaaaaaaaaananaaaXaVaVaVVVVWPVPPKPPNRNBB=<<=;113',
    '3;<=BKPMBMJMPaVVaPaaaaaaaaVaVaaaVaaannaXaaaVVVVVVVVPPPKPNNKNB<BB<<;=;;=K3<KHBBPKPKMKMKVaaaVaaaaVaaaaaaaaaaaaanaaaaVaVaVRVVKPKNPRKNPBBJB=BKH=;K:H;;KIJBPPPMNMJMPPVWaaaaaaaaaaaVaanaananaaVaVaVVKPRJNPNPRPNNNJBBJBBBKH=;;K<H=KI=KMNPPKPPKPPPPPaaaaaaaaaaaaaaaaan',
    'aXVXVaVPNRNKPRRPRVNBNBJBBKBMKMM833KM<MK:MKMKPMNPVPVVVNVVaaaaaaaaaaaaaanaVVVVVVVKVRPVRVVVPJMKMNBBMB<BIBB<<H<KIKIKPPPPVNNMPPVVVVVVVaaaaaaaaaaaaaanaVVVaVRVVRVVVVVNNNJMJMKBBKIBB=3;==3;==88B=B=JMKPRPKMPVVXVVaaaaanaaaaananVVXVVVVVVVRVVVVNPKMPNMMBMMK<B<<8800=8=',
    '88==2======MNPVPKVaaXaananbnanaabnaaVVaVVRVVVVVRVVPPPKMBKM=<<88PXK38=80018=8=888====8=KXVPaaananbnnanbanaaVaVaVVVVVRVRVVPWPVVPPMM<=8===J3;<083==3=8=K=88===M==<BKXVaaannnbnonaaanaaVVVVVVRRNRVWVVPVVPPKM>===88:<8*00888=8==J80>>==88==8==PaannnonrnrnbnWnaVVVV',
    'VVVWPRaaXPVaVPPBBK=8=;01*180&08(88==9=8=JJJ===**8==JPVWrprporonpnnVnVVVaVVaVaaaaVWXVaPK<=B=;==8==0***0088====KJNJJKVR<<BJJJ>KPMnsssrsssrpraaPVVaVnN<aaVVVnaaVMK<JJB===88(0*(*008===K<==JBNJB8JXsuNBPPVaasusssssppppnVaaaVaVBWnVVannVKPNKBJ=88=083=*)*008JJ=B=J',
    'BBKJN==JJJPPJMVVanuuuutssssrsraVaaaanVanaarbVPNJ<;JB====8<X3&&)*88=KBJJJJBBNNNKMJKVPKMPVaatzzuuuuussssaaaanaannanaoXKPKB==JJ808883*&**0*8=BBJJM=KBJJJJNJNV=.B8JaanuzzzuuuussspVaanaanonannnVVPN;=NJ==00=80+0((**8==JJ=JMJJ=J<BJNJP<3KM=Pppuuzzzuuuuuspanannann',
    'anaaVRVVKBJJ>>==J==0*0*&&02=BKB<JKMJJNKMJNNKPJB0=PVVszwuzzzuuuusnanananannrWPWPJMRaVBJJJJ==80)&*008===BJ;MJJJMJJJNN=JPPNPPPntsuzzzuzuuuuaVVnnnnanonXaVVKPPsXJBJ====8*(10080088;31/$4<KBJMKNJNPRVVPMnsszzzzuuzuuuVXananbnnraaWVVPKNNN=<=8=3==838808338331;113--',
    '<JJPNNPJNNPBMWuzuzwuzuzuzuVXVnaannsaaaPPJNNBB=B==;B88==888888388=3;8;;833<BBNJPVPPVannruwuzuzzuzuzVnnnVXbronnaPNJMNJ<>B>B===<===;=88=388<8;1333;;;;;BJNVVWaprorsuzuszzuzzzMPPXannrnnbaPKPNJ<B>BB=JB>88<==;==8=83;8;;343;<<38BBJMPVannrpszzuszzzuzzI4VXVXnonaVP',
    'KM<BB==<B>B=J<=B=;88=;;==;;8;=;=;;3;<<=BB<MPPMapuuuuzzuzzzzz/.PMXanraVVPNB<;BJ;JB==;BJ<><=;=883=;==;;;;;;;;=<3<B<BNM;<asuzuuuzzuzzzz/XQPXVnnVVPVPBNB<NNJBBJ4BJJB===<8;=;=;;==3<=<;J<;3;BBBMN;HXrsuzuuzzzzzuzVXMaXXpXVPPNBNNPNNB;8;J1J=<=B=<===;=<==;==;<<BB>BM',
    'BJMNNPXWVasuuszzwzzzzzX:HXaXnVVPB<;BMKM=NB=BB=3N8<BJBB=<==<=<<<B<=B;;<BPMPNNMVVXVnrruusuzzzzzzMMMXaanPVNMMBMPN;;MJPBBB3<JB===J;=<;<<><=BB<B=BBBN<NBBPPVVPXnnsrsuzzzzzzXXXVXXnPVPPNPKPP8BJMJ=J8;BB=<<BJ==B=<=<;<=B<<BJ<BBBB<MNPPPXaVVnanruzzzuzVPXXVXaXVPPVVPBN',
    'NBNK;3B;=JB==J<;BBJB=B>B;;=<<BBB<;B<NMPMHIMPnnrnVnzzzzzzXPnXVXaVPPNPVNRPBJPPM8BNBJBNB=83;=<B=JMJ=N;BBBNVN<NNVPPPI:HInXBVzusuzuzzXXVXnpXaPPVN/BVV3<BBN<;KMJBJN=BJJ<B=;<JB<BJ<<MPPNPPPPVXVVMMPXVnsnnsszuzuaXPQVQVM:VVP;-HVVJBB;1;<B=BBKBBJBJ<B=8<NJ<B<;;NVVNBMPM',
    'PPMaXnnrsnnXrnrrrnXXPQPPXBBMBVVHHKMBB;;3=BBJBBBB=BJB$3B;<<HBNN<<<MVNIMPMMM4IXnanaXXVraasnXXaXXXVXPVPPaPRPVBMB;BBMBNNJBJBJ=881:3B=;=BNNBNPPMPMMaPVXXnnaXananXVrnrsrXXanXanVPVVVMNPPVPB;;HBKMN;JPBJ<;3=<8<N<B0PVBMVMPnInXVPapnrpnXnXannnsruzVXXnraXPXPMPMPPaVPPB',
    '<JBBBBBB=<NJ<;=B=P><B;NVB<aBXsMssVnXXnXMXnnannXVnnsuXVnnnPQPPPPaVPNPPPPJNPB<<1:P0<NB>J<;BN<8=N<NNVVBPnasuXnXVMBIVnnPXVMPnXXsXXXnnVMQPVVMVMNNPaN8MJBB;=BNNPJJBJ=1331BPPP;NaVapVXrnnVXaPXaXVnXVPMnXnnrXVXnnXXVVXPMVMNPPaaNPPNMJBJPJJNBB>B;).;NPPN<NaXnPMVnnaXXnn',
    'raannnnnnnnXnrnXPXnnaQMPPPP;PVPPnVVBMPNPNBBJMJJM=8<BKPPPVVPaaaVXXXXnzuXnnaVrannnrnaXrrnnXXXnXPPPVVPVaNNVVVMBJPPRPPNNNNNPB=J<MMJPMPNXnnnnPBPrzunVnXVnnXPNPVXnsrnnXVXaXXPXVMMMVPBPPMB=PVNPBNNNJNNB=BJMJNMMPaVaMaXnnnaannPXnpnXnnVXsXarnnnrnXXXaXXVPIBMPVNBB<NPPN',
    'BJBJNNPKBJBNMKN;BVVVnVQVnVanaPXXnaQVQaXQnnnVnnnnXnnaXaXXVXVMMPVVPPB8<BNNBMJBNPN;BMNB=H=1<VnaXaanaXnnnVMVnPIVaXaPsunXnrrnMXnnXXanXVXVPVVVVXnpnVXVaNMJPPPJNBNH:<J8IVVVXnnXanXanpsXnnnsrnXnnnVnrrnX:InnnXVXXXPXaaXaVPVnaVNJVPPPVRPPNVPMPPVPVaMPnanrXaaXannnaXnVXa',
    'VXaXXnrnXn/HIXnXXVXVXXVnaPPNBaNVXPaVVVVVPVVVVPPaPVXaPMaaVnsnXnaXnnVVnXVPnXnaXrnnnr4-:IVnaXVXXPIaaXaXPaVaVnVaaVVVVVVVNPnVXVPasaBVXVnVXaXaaXPPaVPPVXannrnXnnQ/-4IQXaXXaXQMnaVVnnaaaVaaaaaVVVVVXaXVVaaPssPMaVPQPaaaXPVPXPXXnnnnrnnnrXnQ:-4IMXaXaXVQMaXnaaXaaaanVM',
    'PPXVXVNPVVaVXVXsuVMVPVnXaXaaPVXaanPXnnrnrXrnVXQ:-/HIVXXXnaQMnanaaaXaanPPaaaVaaaaXVVaVPXnnaXnVMaPXaVXnVXanMHXnnnnrnnrRVnXI--:HQVaXaXPMnnnnaanXVannaXVaVXnaPaXVVXVVVVnnaMPVnnPPXanPIXnnrnrXrrnRVVXQI4-/:IPnXaXQManaVXVPPnnaXaaaaaaVPPMVXaaXannVsnaXaXnnanXVXnXXn',
    'XrrrX:VRRVrQQH//4HIVnaXXMVnnaPPXaaanVXanXaaaPMMaaXaXaXnnnaPPPMPXaXnnXXnnrrnI/-RVaWs~XQI/-/::IXnaXPManVXaaXnPBVnaMnsnnVPnaaaananXannXPQXPXnnnXnnrrQ:--$VV`aa~~rQQH/-/::MVnnPIMnnaaaaVnaaaVVsnnVVVXnVXanunnaXaXVXPnnXnnrrQ:---" V`aa`n~~~uQQ:/-/44IPnnQPnaaranna',
    'PnsaVIVnXnanaPnnrnXnnnnXXXXnsrnQ://-" "-`VWaaWasuzzrQIH/-//4HMPXnPMnnnaXannrVMPVaannnPnnXnaaXXnnnrsnXH4/-$"""$4Q`aaaaaaababz~rQQ:/--//4HMXPQVnnannnnVMPVXnnannnnnPQnnnrnnQI4/--$"""#4Xzzaab`abababVz~rzrXQI4/--/44HHMMPXanprnVXannnnnnnnnnnnXPI:4/--$$"""$4Qz~',
    'zz`aWabaWaabWz~~~~zzrXIH/-$--//::HIIMMXVXXVXPXXPXMMI::4/--$$"" ""%4Qrzrrzu`a`aWaabaaVz~~z|zz|rurXQH4/$$$---///44::4444/4///--$$$"""" ""#1<NRNMNMBN`VV`V`VWaWVz~zz|zzursuuurrQQI/-$$""$"$"$$$$$$$"$""""""""  ".3BJB=;8=8===aWaa`a`aaaOp~~~~~znpospssuuurrrQQI:4',
    '/$$$$$"$""$"$$$""  #1;JJJ<<=<>;=<==B`V`WaWa`aWaWaszzsnbpspsorpssssuuuurrrrXQQIIIIII:H:;;;BNNNJB=<8=;8<=====<`VVRVV`VaaaaaW`VWbnpporppppppbabaaanaanbaaVVVRRRRRKPRJJB=<<=<<=;=8;8;=8=``RWVWVW`VW`aababbnonsopsoppppPabaWa``RRRRKRRNJNNNNNJMJJBJ<<=<==;=388===`R',
    'VVR`RVR`V```aWabbpppppppsoronPoabaaWaVRPRPKPKPKNNNNJBBBB=B<=<;=8;==;==VWVWR`VWV`WVVWaaaabnopppsoropponbnbbaa`VWRVVRPRNPNKNNNNJB>B=B=;8;88888=8R`RR`R`R`RV``a`aWabbpppopppsppppbbbabWVVVRRRRPRNKPNNNNBJBBJ<<=<;8;8;=8;=rH////////-/-/-------------/////----/-.H',
    'IIIQQQQMIH:/-$" "%4IPPQMIH::HHHHrQ44//-------$----$--$$$-//-$#"    ".4HQPXXXannrnXQQQIH:-$  "$:IMI::::HHrrH/////--------$--$$-/:/$""   "#-4HPPnnnaannnpnnpnVanXXXI4/$   $4:H;:HHrrQ44////-/------$$/:H4-$""%/:HHIMMPaanaannanprVappnnprpnQIIIH/$ $"%:I:HXrr://',
    '/$/-/----$$/II:/-//HMQPMMB<BMPVVNnnanbnnbnpnnppnnnbpnnnnQI4/$" $:IQXrI4/Q:$/$$$$-4II:/-/IQXPPMBBHH;;MPVVPa`aaabbnbnpbnnpbnnnnapnpnXQI4$""-XXrX:-rrI$Ir4/QII/-/IQKQPNMMMB<;33;RNPb`Pa`aabbndnbbnbndnbnnbnpnpnnXI:$$QXXrI/IIQ4XrQI:/-4IQKQPPNMNJBB<;1.)3PRbJRaba',
    'dnbabbandnbnbnbnnbnppnpnnXQ:QXXXX//X-:III///QQWPPPKNNNJBB<3;3*38NR`N`adababbabbnbnbnbnabpnknpnpnpaXPQQXXrI-QIII//HQQWXPPKPPNNBBB;=B1*;B*B```aababababndnbbbbndnndnnndnpbnbaVQXMQXQ::II:/IQXWQKRPRNLNJB=B<<;3)*)8P`a`a]bbbbaabbnbbpndnandndndnppppnpaQPIQrQIII/',
    ':QQWPPWRRRLNNJNNBB=<;<)&)<V`bRVababbbbbbbpbbpndnananbnabnbpnbpMQQXQIII/IXXKVWPRRLNRRLNRNJB<;<<.3.;JPaaVabbnbVpbbndnp]anbbbbbndndnpbppbIIQIHI:/QXWPWPRRRRRRRLJLNNJB<31133<PVVbab`bbnpbbnbbabppbnabnbapndnbbnppbHIIHI4:QWXWQVR`RRSRORRLNNN<BBNPPPPrWaK`OW`````a`',
    'Vbb`aban]abbndnbnbpppppbHIHH:HXWXWVWR``SRRRS`SRRRPNVVNPJ;0==JJWULOOOOOORO`````baaapbbpbbbbnpppbb:-:HIXWVV``R]O``R``RR`RVVbRNB**0)**=>L\OOLUO\OOUOOFOdOO`bbbnbnbabppppppb:/:QaWP````SSR]R]```RRPbBJ>8883*)&)3KUT\OOT\OJO\\U`UOOOOO``bpbnbnbpppppp:HIaVR``R`S``S',
    ']`]``RV`R]LLL>>>80*#&*ALFUUUL`LLOW\cUW\UO`OL`OR`bbpppppppsHIP`O`S```V]`O]```Vb`LUOFFF>A68*&&&*99A6FOLOOR\UcOU`O`OUWU\`OO`bbqpspsppIPa`S```]VSR]`b]b`SOSUOFAFA65>601!))9A996OLJJS``LO`R`UR\dW`U`OO`kpbpssspP`R``]`V]````]bbVSGAUOGGGFA206080)&&9FSGUGFLFOOO>RLR',
    ';RL`O\W\WU``dbbbppspR``]````a]a]``aR<\UUU[FGA9A9A60&&)&09G28AOLS>;LNB:$43L`UO`\dd`dWbbbbppssRRSV]``d`b]abaSAGed^[FGF@@926+0)!)09GFFJA><4/%$"$4;-<]dL`U`cbdbq`dcpppbsRSVRVVV`]a]adL@UFFGU@E777EG@*))+6F@FEOFFL1$<3-4J]]iS:BRL]`dRSP]PNb`bokbpVVRVVRVV]abbRFUd\F',
    'G@)@ZE@@F62A9GEZ@EGA>AL1Niek]ee]k]-$;NU\dSSVN>Nk]bbbos`VV`a]adV`aNJ]UG[^UZGEZEE7@@,@E@F@A@CAAFLSd]]]]]]]B///;<<L]BN]dN]Vdd`bksV]a]aa]b`bNJeG@FF9@^E@EF??@E@@@EAEGFEFAJeSSk]ndS]]<#-.36;1<SNSSdSS]abbbqVVVS`a`bpV>UU@G9GE@F7@FFE?EZGfZGEG@ECAJLl]SkqxSSS]S##/;<',
    ';<BJSSBS<<]N]bboR]Vad]abV>GeEG>GGG@6FF@FAD?EEEEEZEG@>U8BhSe]pp]SSiM-%-3363>>BSSM<S]L`bbkV`]bbadn3L\G@86fZE@G[G[GFDEEZFEGE@GTGA0]]SS]qk]S]kfS:3;;>>JSSSSSSS]]`dcbV]abdbn<6\_U[@G[[ZZGZZGEZGZEZG@@@Z26F>de]]S]nk]S]]hS<SASS>;>SS[SB>SS`OdbV`]abbN0LS[GZZfZZZGZED',
    'EEZZZEZ@7EUFJLJS]k]]SkqS]S]elS<44>S6>>8>S>6<LSOOWdNV]a]a33]\G@ZfZZGGZZEEZZEZFT@@EG_]S]SSSkSSBqq]]]]eB-4#-<6>6;>6AAASL>JLUWRVa]aM0>GG7EZ6A^GEGEGGZ@9FGZEGUUWeee]Sel]]]uq]]]]]/%%$/>SA30>A>S>ALJ=SO\MV]n]P<SGGZfF=FZGG8F[^UFUUGGUTUUJSSSi]kkl]nqv]]S]]]H#"3S6336',
    'A>>6FAS>SOO`;VabP1>[G[[G[ZEU[GL_edd]]S\[]FG[`U_]]S]nkqqh]e]]]]i]4#4;;066>6AAASF8ALO`aa]aB3@[U[G[[GGGUU_dedS>SA]]fB]6SeddSS]pkq]]]]S]]ee]B.-3116A<S6AASGA8FO`4Vba/>]FEUU[[[[[Ghk]]SA]e]f]]S];L_`]```aqqSS]]S]]]]SS341A33A36SAAAASS>S`$VdB%FSZSfSGG[U\dqqeSShmkm',
    ']k]]SSLLUO```]qh]SS]S]fe]BSS63SY6661ASA>>ASSOO4VaB6FFG[[GUG[UUkqhdlvv]k]lh]]S>S]\SO`RVk]]SS]]]]hSNALA13>S>AAAA@SASSFO`-Nd:2AAA_]EG[]\ekkkvxqkdkSkf]]SSS>]_cO]dleS]S]]]i]<<><SA8666S66;SAF6LSO\4<p.6AS[]_GE\\\kkvlhkkqq]S]e]>SSfB<S;]khhSSf]SS]eS4.SFSASA66A666',
    'S@SASUO`HMV43SS]_d[S_ddvvqqvSBSiS]fS]]]]iiS]Nee]]e]]]S]iSSB3ASAFA6AASSDS66S>>SO`HnP;>SA]fde[[kkqvppvvfS]]]]SSSf]]]]]h]S]]h]ke]eSSS>>S>FAAAAA@ASAS6SA>SU`4VQNd]]_S]][]kxvqkqqxq]lf]]f]S]]SS]]q]]]hSk]]]]];4SSAAAFASFAAS@AAASFASU`-PM4<]eS]_]eldqqvqkuk]l]]e]ke]',
    'SBBS]Sq]f]]eie]SSS>>SAA66@A@FF@6SDBSFASUO`HnH8>S]d]]_ed]kqvqqqxdefk]]]]SBSS]]SSSS]]eNNSSSSS>8ASA0>ASAAA@SASASSLS``HaV66SS]]e_]_dkqqqqzqq]qe]SSSSS]]SSSif]d]]S4>B>8AL<SASAA>AAASAAAS6ASSOU`HpB6ASS]]]_dekkkkdykShk]qfSBSSSSSSBSSe]nPS]]8SS6;S>FAASSAAS@6AAASSJS',
    'S``dMbM0f]]]]e]lkkeekqkeee]kq]SSSSSSSSSSS]k]BM;>>FLASF8>S>SFAA>6ASSFS[SSOUWb4VaS]Sa]]e]ehekklkSkk]SSkvSSSSSSSSSSSf]n]SSLUA0>6>ALSSSS6SFSSSSSSS[SLR`bHHn:NP]]kedekeekkkqx]]kS]xl]]fS]]SSSSSS]]][USGFA*>SFLSS[A6SFF[SAGGSU``dWn/IHS]]]ddeeekdeddpqkyqS]elx]]kxlf',
    'f]ffSe]fSGGOGO8A=>AFSFS>SGSS[SFSUdbWd`XMIPB]SV]ed\e_lqkekqq~kS]Seq]eqvzqee]S]u]J[GOGKFFSFF>A66SGSGSG]SLS`d`bbbsnIM<eSMkedeehlkqmqdqye]e]k]k]eqvledS]q]f][GGTFLOOUS>S6>FSFSU]\RJLOObbcbpnMPM]SMdddeeehklkdldqeeke]]k]]vk]k]SqS]][SGTFUFJUUOOSFFAFLU`\Wd`V`bdb`b',
    'ppPIM]]Skke_e_U\llqvkk]ekk]]]]qq]k]]]]f]S[[GGTGO>LOF6OFLLOOUOLdW`kbbbbbbpnaPX<]l]Ve]_[__hhhlq]]lqlkk]]kdkk]Sk]SSSSGTGTOTF=AAAOAALFOWJJd``bbbbbWbpppXM:]qa]SU[[_h\__\hekkk]]S]qqee]q]q]]][UGGTGGULOOLOOA>AKOON`Wb`V`bbabbXqpPHQNkn]]e_Ug[^ge_e]]kkk]]]]kkesuSS]',
    'f]SGGTGTUO\L8=O`L>O`\``d`bcbbbbbabBnqXXPH]q]]k\[hgh_U[GSevdk]]]S]kkuh]><]S[UTGTGTUTOJ;LO\```WdWbbbbbbabbba4IpqXPMMqaV]_[\_g_^Gh_ek]]q]]hkekqSf]SS[SGGTUUTGUO\OOR`OO``WdWb`bb`bWabaN:QqpnXM]d]]SGGU_h[@[hhedl]le]S]S]]]][UUGTFOTU[TOUcUc\WNOO```bbbWbaaababvlIQ',
    'pXnXQkq]]U\leg^[E_[]eh]kke]k]iee]U[[FFUGUT\TFOT\W`dNR``Wbb`bba`bV`aaqq]]QqM:P]kp]S[U\h_gg[__ee]eh]eei]df_SGcGFT^c[TUFOW```WW`W``bbWaabba`VabVdxlPXp44P]e_]US[_hggggF[hfSfih]]S]eUFGAO^TOGT\OOO\O`cdb``bWbabaabababbn8byx]4XqPPPNkkSeU[jj___G\ghE[eiie_S\>OUUFO',
    '^GTU\ORWbWb`bcbWabababaabaanbn8;qz]:4QuqVI]q]e__e_U_^h_h__[i__iS8ASFL^W\\c\dcOO``cdcb`b`bWbbbabbnbaanp<8;MkqBBMnqn]P][\heUdg^h_egg_h__gUSF\\\c\cgOcec``WO`bbcbbWbbabaaabanaapX=<80SqH/;PXqn:dqkklklkdS]jlgjhjge_hhecjhJ\UN`okcdb`bcbbbbbbbbbabanbappMQ=8=83BX:',
    '<>:XppVkvkkkqkP3NvmvlhlU`ljchhchc\AO`eckckobbcbbbbbbbabnbpnbaInr=88863>pM4.4HnnNbqVkqlq`vvl\\hl`Ohhhhce`e\\chcbkokkckbkopobbbapbnbnXQsX/;888888;PQSB-:QnP]XdqvvvqllLdk`SdlkhceeWOclokeckokokokcpbbpbpbnbppXnn:$$=88888;6<NnN3/H:IappPvqqlkhkllllkoll`keeelolok',
    'oeokkokpopbpbpbnoprnaH$$/$;==;88=8><>a]:H::HMVPVvqqlkclkbqlkklkkoloklloeckkokbkokpopbppouaI4--/$"-==<>B><JBN=n~III::::IPnkpvvqvbJ`q`bltekvbkodohkokokppppbpottsV:----$"""$===JJJBJLN>s~~rQIIH44:HIPpkqxq`qlbqbblkvkVRdlokokkpokpqtppa:/--//$$""$4X=<==<>>JNJBu',
    '~z~~rXI:44-/4:HMVpqvvxvkkvvovqkvlqvltvtqtpVM:4--/--$"""$:Xzz=>=B>BJJJJJzzzzz~~zrQII:://44:HIPVappqoplvtwotqppaPM:///----$"" "$Hrzrrr====>>NNNJN~zz~zzz~~~urXQIH4//-//4::HHIIHHIIHHH::/:PH-$$$$""  "/Quzzrrzr>==>=B>JJ>N~zzzzzzzzz~zzzrrXQIH44--/-/--/--------$',
    '$$"$$$"" "4Qu~|zrrzrru=>=>J>J>J=P|zzzzzzzzzzzzz~rszzrrQQQI4/$/4$-$$$$$$$$--//--/Iruuzz~zzrzzrr>=>>>>J>B6N~zzzzzzzzzzzzrzzz~~~~~zzzzrrqrXQXQQQQIQQIQIIHH:H/44::IIIQQQII==>===>=>=Bzzzzzzzzzzzzrzzzzzzzzz~~~~~~~~~~~~~~rQQIIH:4/HnII$--$$$$$$$/:=====>==>>8r~zzz',
    'zzzzzzzzzzzz~zz~zz~zz~z~~~~z~zrrrrrQQQIInY*sH//-$$$-$-//>=>>=>=>=B=P~zzzzzzzz~zrzz~~z~z~~z~~~~~z~z~zz~zzzzzzzrrXrYYqQQQI//-----$>==========8X|~~z~~z~zzzr~~z~~~z~~~z~z~z~z~z~z~~z~zzzzzzrqirzzrrzzrrzrrr>======>====8BMPQzz~z~zzz~~zzz~~z~~~~~~~~~~~~~~z~z~~z~',
    'z~~z~zz~~zzz~~~~~z=>=6=9=====>====><u~zzzzzzrrXnXXXXXVXXXXnXrrrrrruruzrzrrrzrXrQXrrrQXQQXX==66=6==9=9==>>=>=uzQrzrrrXananba`RPLJJ>>>=8=><B<H<HIIHIIHIIIIHIH::::HHH66=868=6====>==>>=s~zzrrzrXaaaaabaaVVRRNNNNJJJJJJJ====J>=;3;3;3;:33;33386868682=866===>===r~',
    'zzzrzrVaaa`aaa`VRRRRRLNJJJNJJBJBJBBBJB=<8<<3;;;3838;6686866828=68==>>8s~zrzrzXVa`abaaa`VVRPLNNJNJBJB>BJJJJJ<=<BB=;;;83833333868686=6=6=6=6=>==Rz~zzzrQ`VbaaabaaVVVRRNKNNJJJJJB><BBJJB><B<<8;;;8;838862282828588=6==>=>=BXurXPP`Vaaaaaa`aOPRRRPRKNNNJJBJJBJ<B><',
    '==<;;;833383;8----$-$-$%$-$$$$$$$$$$--%-4"IMMHHBXQXXXXPruIXPQPXQPIBMMMMMMMMBMMMMMMMMPM--$-%$-$%$$%$%$%$$%-%-%-.4-%XXM;HHXXXPXXMuX3HBMQXPQPIMXMBMBIMMMBI;H<HMMB.%-$-$%$-$-$$%$$%%$----/4-%:PXBIBIMBBIXMXz:H<H;MPXXPQPQMMMMMMMMMMH;BIBHB/----$-$$%$%$$#$----..44',
    '--:4:;:;;;BH<H<;zQ;<<;;HIPQPXXMIBIBIMBIBMHBMBHMM4//.-.-.----.-./-..//4/%-33/;HH;:;HBHB;Xz:H;H<H<;H;HPMIB;HHBBIBBH;HBIMNH4///////.//./-././44/.-44414HMIIMIMIBHMzQ;<HB<<<H;;H;:BH<H<BHBMBIBI<<M<HH:44//.///.////44//.-/3/1/41:IIBIHPBI<rr<BBB<HB<<H<H;HBH<;HBBM',
    'IBBMBH:;;H/43::::4444441//../414/1/14/HI<IHBMI<PzM<BHBBBH<<;;;;H<:3:3::;;HH;HH;H;HMH:41/1//.////1444/1/1/.41/.:QBIMQMBMrr;BBB<<B<<<<HB<H;:334:;:;H;:;HH;H;HHHHHHH:::::344//1///./1/4.1IXXPXPQPrzQQMIPQMMPQPPMMQNIBHBBBIMM3::4;:43:H444444441/1///1/-../1//1/.Q',
    'HXXXQVXXurQVXPXPMMMMQMQMMMBBHHHBBPI:H3HH;443IH::4/1///////././1/1/1//..Q;XXXXMPrrQPQPQPQPMQMPMMMMMHBHBHIIMBHBHBH;;;HIHH::::44141/1//1//1///1-Ir3HXXPQVXrXPXVQVXPQMMMMMMMQMBHBHB<BIPXXPXPXQVPQH:::44344/4//1///1//1--)XI3HXXPQXrrXMPXPQPMBIBMMIMIBIMIBIHIIPQVXP',
    'MMVPQPXHH:::444/41////1//./-3r/r11HPnXrturrVXnXPPMHMBIBBIBMBHBHBIBBMVQPMXPXXPXrMH::/34444414///.%.%)rrQI|HHXXQMIH:4//:HBQMPPMMHIBMIBIHBIBIB<BPMBB<B<BMsXHIuI////////1.-.QuX/rHX%:/%#""%%/HHH:/%"#"#4HPPMIIIHBIHIIMQXQXPQPI;I;;rnIHrrIHzX.4Q.-rH.|HrQQ4)&!" !&1',
    'MNVnnsssurnM4$""%1==88888838===8;=8<=<<<nrQ:QIIIrXr.|Q"rr%rII:)#&.;BB<`bapppbbabpssuupX:$"!&250++++0++++2+0222+6rrrHIr.-u:r/X|/r|4II41HKQWap8&)=abpbnppbpppppspsV:-""%2630;;;8;822222826nrrQ:nQ/QXIX4|rXQI43IWVPVbN<=;8NVppbpbpppqppqppppnQ:/-$%MnQH!":IMH8022',
    '26XXuXI:X|IrIr4rQH:3BWVBB`RRB*;J<RVpb]pppppqpqnppnpbpanXI--IV1!)HQnrXQ<866XXruQH:I:HrzIIH:<WXaaVaRNBBB)=8NpbaankqpssqpqpppppnkpqpXI-4;3XXXXXXXQI<>XXXzXIH::/4HQ:BWnaa`ba`NJ<BN8<<aqqbkqssqqsqssqsppppnpnqpnXH/QnrrrnnXH4//XXQrrQIHHHH+HKnn`ba`a`aPNNPVaabdkddd',
    'dkkkqqqqsqrppqnqpqpppnnQ4:-InXXrrH" XQQrrXIIHIKKWaWbbba]apbpbVSJ8>SLdd]]ddd]edkkqqqpnnnpppqpqpbXQH""HQPQnXM%XQXQruQIQIBVb`bb`abRdpbdS>36=0JS]ekehhlkkkdeddkqqnXnqrqpqpqkaXIHXQPPrX:PXQXQruQI<Kapbbbb]`pbd]d]LS880A6L]]]e]]deddkkkd]kkkqpqqsqsqpqpnQHHnrXXrnMXX',
    'QQXaIHMWbppbpbpnkk]9SFSSF6*88S[]]SS<S]]S]N]akk]]ekqsqsqqspqqaQ4Hr1BrpsIXXPXH:Jpbbkbbkppke\UG]SSFA>*66SFSSJ;3NiS]SN]]SqqkkekqqsqsqqpqpVQ:MXNnnqP4HnIIMbppddbpbqk\UU\\UFAAASSfS>SSSf]."<SSJ]i]]BSk]kkkkqsqsqqpqqnI:XPNParrHIHIaqbkpbppqd\]G[GSGSGSfAS>S.SSSe]S4S',
    'SS]:MBS44SkkkkkkquqsqqsqqXI:;HPPXns:IVppkppkdpdUUG[GS[SfSS@SSSfS]]SNBf]]]]];..4fH-]hedqkdqsqqsqqqnP:IB1<XXI:Qbqddbdsd]_GG[[[[[Sf_Sf[f]]f]]S..<N]d]SS]SSSSB;<]]]kkkquqsqsqqnI:<PnnX4IVqpbdddqe]FG[[[[[SfSS[SS>SSSS;./..S]]k>]]]SSfB;>Sf]]lqquuqqqsqqXIIa4sI/Mpd',
    'dppd]d_]U[[[f]f__[[SGS3fS.<S43.;i]MSdSS]e]]]ff]f]f]]vxuuqsqqqnI:4<s/:Vpkkbkqdd\U[[___[_[_]f<ffSfS<SS;.;]]S]M4#-MB]fSH]]]]]]SSqzzuqqskqPHIVX-Hakpqbpq\GS[[[__][SSfN]]l]]eiSBiS4.<]i]hN4#%%]]]MS]f]]f]S]yzuuqqqqnI:nI$Hpqbqpk_UU[_[[f][fe[]fBSefBShSS]B4BSS4BS<S',
    '%#Bf]e:-Sfee]]fdqyzxuuqqqQ4M/-NaVkbqb][S[__\_eS]i]]fSS]S/SfSHiSS:fS%B]SB]S]k]efSS:SSf]]dkxzzuqqkqX:H$/nkndqq]SUU\[U__[SSf]f]]SS%<i]S]]];;/]]f>fSSSiMS]]S44S]f]f]duxzxuqqqnHH$/bqpkpke[]__][[_[[_]_]]f]S>f]<:f]fSfSSeSS]]e]4BS]SS]f]f]e]eevxzzuuqqqH4"4Vadpd]ed',
    '[\\_][]fd[_]f]]ffh]f:Se]]]MSSS:S]SS4S]eSi]SfS]SSiShqkuzxuuvqQ/ :VHak]SUSSe_[e[_ee]f]]SS]]eMS]]f]B]<S]Bf]]HBSSe]f]]<fef]]]fkvqxzuuxuqQ/ 4qpPqb]_][__]___][]e]fe]ehSSSS]]f:4ff]f]]]f]]Sf]ef]]i]kfi]]klqqzxuuqqM/ 4qpdqkeU[\e__]]___]eeSShhSSf]ff]fffS]]f]]]]]]f]',
    'i]eiSSee]efekvxqvzuxzxQ/ 4;HakN]]___ee_e]fei]e]]S]]i]]]]]]]f]iS]e]f]iS]]ee]ie]f]]]ehkqqvquzuquM/ %//PkLS[Ue__he]Sfee]f]fS]fd]f]f]]Sf]]H-SS]e]eMBfi]e]iei]A]ekllqxuxzqqI- 34;xp]h]_e__eeef]hihee]]e]iS]]]ff]SHSS/:S]MS]Si]]ief]]eif]]lqqqqzzuuqI-";MIpqeSge_ed_',
    'eee]_e]ei]i]e]f]]]]S]SSf]ffi]SSf]BSSf]eei]heelkqqqvuyuys:-" MP:qeS__eeeeeehieeF]]Se]f]]f]ffS:f]]f]]SSfSSSSS]i]efeeeeeklqqxquyzIP:-$ 4BVkk_ee_he]e]]he]fm>3]i]fef]]]fSf]f]f]S]]Sfef]S]ie]]f]hkqkqqqqqzx-H//4 3M/]nh_e]eeeefee]ide]Sf]f]]f]ff]f]f]f]fei]S]fehSSf',
    ']]ieehklqqxqvuys4H$4B ;P:VShede__ee]heS]e]iefeef]]Sf]f]SS]f]]f]eSfkS]f]f]ehe]eekqqqqxzzsM:"MN4#4nk]kee]e]eeehefeee]]eee]fff]]f]fSSf]i]]]iB]]SieeefelhlqqkqvqqxuX:-#rNB;%VHP]hehdfeeee]]idefeiefe]eefei]f]f]fe]fSSf]ff]eie]]llkvqqvqvquqX4"/|JR/ PHVSk]e]eeeeie',
    'eeeeefke]ff]f]fd]fS]f]f]f]fSf]e]fekhlhkkSqvqqqqysI%"Q|JRH 4MPPl]eeeheeeeheie]ief]he]f][f]f]fSf]ieief]e]idehlllqqxqqxqxzun4"%uuNLV/"BP]qkS]hehhhe]ehieeeei]ifdf][_]feSSSf]i]]ie]]ihelklqvqxuqqqyuM#"QzrJJNV<%nV]eN_hheeheihhheieeei]S][f]fSf_[]f]fei]eihiekhlqv',
    'qvqxqxqqqQ/"-zruJN>NM%/PPll]e]eheimmhheei]ihSSf][ff_[f]fe_]gefh]]hlhllqvvqxqqqvqm:""XzrrJJNJNBS]PPmeeS[heehlihiee]iefe]f____[[[][[]felihmhlllqvqxqxqxqqqx<"HzrurNJNJN<]xnM]l\hN_]eieheeeieefe[fe_f_fe[[[_____hhemehhqvvqqqvquxyxP"$urrurJJJJ>kM]NMSql]]h]e]fhh',
    'ieeefef][__e____[]__eeedeSeklkvkvvvqvvzyu:""suXXruJJJB>J]4eHMklS]ehhekhehhe]hee]fee]]]_SEieh]>i]ed]kqqvkqqqxqx|n-" r|rrrQrJJJJ>BJSkmSn]vkhehhhhhhihihieieefeSGih[\m_[S]lvqkqxqvqqvqqzyX$" QXurrrXQNJJJJJJBe]]v:]vlklhhhhe[fhmeehhheeS[hlhelhelhlxvqqvvqxxqux|I',
    '$" n~rurzrrXNJNJJJJ>NMNm-4qxlhhllehhelieefehihi]eihhedllvvvvxxuvqqsxyzX4" r~|nIzrurrJ>JJJ>JLB]x]]4:axxlhdSle_hllhhehkklSlhhehllvxvwvuxxqqqyqH4" %u~zzunzrrrrLJJJJJLNLP]zr#0<NxyhLhllelldellkhhlmvqhkvlvqvwxqvvuxyyu:$" :|~zzzzzzzrrs>JJJJJ>>LVnz~zH#%.bxyvlkvl',
    'ldevqlklvvvlvvvqvqvqvwxuxyuM/"""n~~zXzzr~zz~rXJJJ>JJLNRapz~~~XJ%";pxyxvlqxxqvlqkkkqqvuvvvvqvwxwyxaH#" H|~zzzrzzzr~zz~uLJJLJLNLRap|~|~~|b. "1PvyxxyvvvxkkkqqvxqqqwwxyxqqP4   4u~|zzzzzzrzrzzzrzJJJLLNRRVnp|~z~|~~~X:" ":Vqxyyyyyxxxyxxyxxyywnam]   /s~|uzuzuzrz',
    'zzrzrzzuJJJJJLNRabs|~z~~zz~~~zP4" "-3MapqxxwvwqpnVnH-" 2& Hu~~zuzuzrzzzrrzzzzrruJ>JJLNRRbnp~~~z~z~zzz|~~zXI-"   """$"""      " %Q|~|uuzurzrzrrzzrzzzzzzrJJLNJNRRabs~z~z~z~z~zuu|~~~y|uXQH/3;---/4:IMVIMu~zuzzurzzrzzzzrzzzzzzrzzLRNRRRVabns~~z~z~z~zz~rrz||~~~',
    '~~~|ywuwz|~||uQPuzzzzzzzzrzzrzrzzzrzzzzzzzJLR`Vabbnpu~|~z~z~zzzz~zsrzzzzz|z|zzz|zzsrrXQzzzz~zz~z~zzzzrzrrrzzrzrrzuLNRRR`aapbu~|~~z~z~~zzz~~zuzzzzzzzzzzurnu~uQrurrIQXXrrzrrXQXXQQQQQQIXQIQLRRR`abapau~|z~z~~zzzzzzz~~~z~zzzzuurrr|~rHQQIH4II4-/$"$$$/HQIII:/4X',
    'In4:LJRRRaabbbz~~z~z~z~zzzrzzz~~~z~~zzzz~~~|rIQQMH:PY6X/-"""" "$$$$-/:Ir1i::LRRR``aaabu~z~z~z~~zzzzzzzr~z~~~~~~~~~zzzzzurrrrYfrXQIHIIQQQQQXXXXXXspXzRRRR`V`aa`s~~~~~~zz~rr~z~~zzz~z~~~~~|~~~~|~~~~|zyzz~~|~~~~~z|~zzzzzzzzzzLRRRRa`abVs~~z~z~~z~zXz~~~~~~~~~~~',
    '~~~~~~~~~~~~~~~zzurrrXXQXQXXXrXrrXXXPNRRRR```aa`az~~~~~~z~zz~~~~~~~~~~~~zz|zzurrrrnXXPPMIB;B<88===8===88882226RRRRVV``aaVau|zz~~~~zz~zrnaaaVVVRPRPNNJJJJ>=666686266286828668888=6==>>>RRRRORV``aa`aaanr~XzXrzrRV````R`RRRRLRLNLLLJ>>>>>=66=86868886=866=66666=',
    'RLRRR`V`a`aaa`abp|rzrrzX``V`a`a````RRRRRLNLJJJ>>=>>=6868868886886686=866RRRRR`R``a`baa``a|~zzzzX``V````V`RVORRRKLLJJ>AJ>6>==686868666828==668666LLLRRRVRV`V`a`aa`z~~zzzV`a`aa`a```V`RRRRNLJJJ>>>>==6=8=88868888686866866LRLRRRRRO`V``a`aVs~~~zX`a`a``a`aRaOV`R',
    'RRRLLLJJ>>>>==66886880820888688666LNRNRRR`V`V`aab`aVarnVabab`ab`a`PN`V`RVRRRNLJJJJ>=>==8868288888682866666LLLRROVRR`V``aabbab`ab`ab`ab`ab`bPWa`VOVRRLNLJJ=>===68688888288886882866LLLLNRRORRV```a`ababa`ba`bab`baaWa`a`V`RRKRJJJJ>>>==68888828820202828286LNLR',
    'KRRRVOV`Va`a`ab`ababbbabab`baba```VRRRNLLJJJ>==6=8882008008000002228MPMPMMBBBMPMMMBMMMMMMMB<H<B;<<B<<<BMB<nzBBBB<<B<<BBMPPPXPPMBMMBMBBBBBMBB;MBBMBMMBBMMHBI<MMMMMMIB;HBH<BH<<<<M<M|PHBB<B<<B<<<<BH<PXMBB<<<BBBBBB;3<3BHBBHBBBMMPMIMMQMMIQMMMIMMMIBMMMIBMBsuHBM',
    'BBBBB<BHB<<;;<;;MBBBBMBBBBBBBB;BMMBB<BBH<BMPIBHMBHMMIBIMMMMMMQMMMMXzQBNMBBBBBBB<<<<<<;;BB;B<<BBBBBBBBB;:PMPMMMBBBMIBHBHBIBHBMIBMMIBHMMMBBPurBMNBMBMBBBBBB<<<<<;<B<<B<<BBBBBBBB<:<BHMMBBBBBB;H3BMMBH<MMMI<IBPMMMPPs|PNNPNNNJBBBB<=<<;;;8<;33;33;3;;<;;<BH:H<<H<',
    'HH<HBH<HHBHBH;HHMPMPPXXMMQQrQ;:H<BMMPPVRPMBB=B=B<<;33;3;;;;<<;H<M;:HIHH;;;HHBI<BMM<HBHBBPXQH:4/1:///--$$"""""$-4HPaaaVPPNMBBBBMBBMB<:;;3B43IBBH;::;HH;14BH:;I;4/$"""""!(&03=MNaVXPQH;H$$"""-4IPVVPBBMMNMNPPH<H1HH/3:14:11::3:343:HH/%&!"      &23JNJWabnbpsqsp',
    'pVMH4$" "$4HPMBBBMMMM<<;<B<4:H331/13:;;HHIH;),!"&!%1=3;LdNWabpbkbkbbpppppba`aVPB:-"""4HMPBMMMMMMMBH3;MB:3HMKIMQQB31&0C8<LON`eROebRV`bkbbkkpbkkkkppppbb`VVPH:/$$44MNMPVaVPVH:;PI<BPQQIM<3*)8=BNNN\`RSJL]`N`dddkekkkkkkkpkkqkqkppp]VNB:;::/-:MaXVPPB;:BMMBIMMB;0',
    '(*0JKVRNR`RRRR3<eNNlhkkhlkekkqkqqpkqpqpkpkppdVB;#.HH:::MVPPV4;HMMQMB;*(*=KVR``R]]]]dddke\]dkhedkqlklkqqkqkqqqpkqpkpdnkpaN;BMMQI:HBNN1;MQPB;**0>R``S`]V]d]ddddeheeehhkkkeklqqqkqkqqkqqqqkqkppdn]appbVPPQPQHH<:MMB<*+8>````]d]]b]d\d]\_]]edkkkkekqklqqvvqqqqqqqq',
    'qqkqqnkn]PdpkppaVVXXQIHM82(*>``]`]d]U]bd]\_\]]dS]VP]nvkqqlqvqvuvqquqqqqqqqqkqknknVnknkbkpaVaaX66+*AS`]`dddd]eddd\e]dk]VdbSSvhhlhleklkvlllvvvuvqqqqqqqkqkn]nkkppkpkpaVV57@LS]`]ddkee_eedede]]]]hSSeellmklhlmmvllllklqlqvvqqxqqnqqkXkqnqkpkpkkna26S]]ddddd_e__fe',
    'b]kkh_S]eehme]SShmmlV]dlkhlllmmllllvqqqqqqkqqkqqqqqqkqkkS]]]d_dd__ei]]ekleehehee_eS4S]SNi]:-4eeimmeild]vvmvlmlqlqqqqkrqqqqqqkqpk]dd_e\\_dd_ddpkhe_ef]e]SSSS6S[Sf]fNSfi]S<4%/<SH/4:Mhlmmqlqlqqqqqqqqqqqqqdd]de]]_dd]lvhhiefe]ffffSFfASf]]f:1;SSB/-4f;Simim]]l]I',
    'Svmkqlqqqqqqqqqqqq]dbdded]ehkili]f]f_f]f]f[ff]]Sf].%SiH]i]]feieSS4BimlmB4SQeklqlvxqvvqqqvq]]]d]\ekkhlihe[Sf]f]f[FASSSffSS>3]ieiiieSSS44SS%#/SehmeBHhekllqvxuqvqvqvddd\]ekhf]f]ffSf[[f[S[[ffffSf>SS]fe]S]]HSi]i]fimm]S]]keie]eeklllvvxuvqqv___dbkef_f]fSff]Y]f[',
    'f[fSfSfSSSSSfSeS]eeie]M]SH4:B]fh]i]ee]e]eklllvvxzvuvd]]dq_f____Sf]fSf][[GGf[[ffAfS3fBBiiiiehl]i]feS<%BSS]]S]ieehhhhlllmqxyvqe]dlefdfef]f]fe]f]f[Y]f[Sf]6if:3Sfke]i]]i]]f]e]]SfSH<S]]]e]i]Smehllvvxzx\kle_]fef_f_fef]][fGf[ff[f><S;iBSekfe]]SSSi]ie]f]ik:-fihi]',
    ']]]]ihlhlmqvxxkk__f__f]_f]f]ef]f]f[f]fSf4%]#.]fkifi]iSfff]]]Si<Bi]SBN]f]e]]i]ihhilmvvxeee_[_]ffefeffeeef[f[ff[ffS#]BS]ikkeiiif]f]ifSSfSSfi]]:4S]]fihheeei]Sflvegief]f]fefeef]f]ef]f[f__i];]iSSeiqike]eSih]-4if]f]eee]<B]feiiihieh]Sfivee_ef]f_f]f]fef]]f]Sfefe',
    'f]fif]-;]eik]fSilB]::S]ie]ff]ffffS]]]]ihiliiiSkmhi_fef]_]f]f]fef]fef_fef]fS<SfSfS]]hff]-]]/SfifS]fSfff]ff]eSfeS]iekqheile_eef]fefef]f]f]iefef_f_fff.#;S]i]]S]M444SS]B]<SSff]SefeeilhS]Sfhiilmlhi_heeeeefe]f__feffeff]fi>NifS%4%/i]S4i<%6S]fSfi]ffiHHS]]]i]]fei',
    'fki]ihhmlieleief]hfe]f]fefefeffefS6f]f]S#4i4S4Si>.if]S]ihieM<SS]ff]i]fh]efeihefhmmhleeeeefefefe[feffiefffif]f]ii3;SS;<SffSfi]SfM]i]SS<SiYD]ffhii]ieiihei]ihhieeefeeefe_f_fefefei_fifffiS4>4i;;fffff]ie]Bf]]e4SfeYDSfS]fie]]]iieieeelehieeefeef]fefefiiffefefei',
    'iNSSSifSffffie]f]iheee]SfefffSf]i]i]ff]ieieGhlikehieefe_ieifiefeiefifiefe<>ffi]fifellill]eS]eli]Sf]]SSfl]f]iif]iiefihhhhhhei]hfefeieffeififei_ifi;4i]ieifki@fnhSD]SDD@Sff]fSD@fSfiiS]ifihi]fhhlikiheihiieifeiifieeii[fihifSSfii]]mD?@?7D,ffDDDDBiimlfD6DD]]eSi',
    'leilmhhhhlhliliheieieifeieiieiffeieffifeiieY?D?DDD?@iYDDDflmS]mYD@?D@DffDfffiNlhmhiklikiihieieihiieifeihfiiHSiiilmqY?DDDYDDDkifYDYSml]miD@?DD7DfY@DDDElhllhilhikikieihhiefhiiieiilYDYf]]PlfDDDDfYDD7?DYYfDD?mY?fDD@DYD@YfD@D@DllhmhlhhhilieieiefeeiN4iieiiDDD?',
    'Y]SDD?YffmfYYDDD???DDD@iDYYDDYfYD@D6D@7DlhlllhhlhhhihhhfeifieSNiihmfDD??DDDD?DYhifYYifffYYDYDDDDD7DDD@YYDDDDD@DDllmlllililikieiei]imY?Dfivfv>D??DDYDD?fmYDYDDDDDDYYYD?DDDDDfYDDDDDDDDDD[llllhlllhhikeieefiefS7DDmf?DfkmffiYD?7DDDDDD?DD?DDYD???DfYfifDADDDDDDD',
    'DDlllllilillheieifeiiefYGxf?DDDDfYYifDYDDDYYDD????DYD????DDDDDfYDDYYYD6D@Dlklhlhlllihieiei]feffDYY?DDDD?YYDDDimYDDYYDD????YYDDD?D?DDDDDDDDDDADD6DDllllhlhillhliei]iiifDDDDDDDDDDiDDDDDYYfYYYYYDDDDDDDDDD?DDDD@D@D6A6DDDDDDllmllhk]lmmhlmiiikmYDDDDDDDDDDYDYYD?',
    'DDiDiiYYDDDYDDDYYDDDYDDDD@DDD@DAD@@flllmhe]keMivS6ihhmfDDDDDDDDDDDDDiYD?DDYDYYYYYYYYDDDYYDDYfYYD@D@6@@D6DD?Dlmlmlimlh]qf?7?lmDD?DDfmmiYYDDDDYYDDDDDD?DDDDDiYDDYYYYDDYYYDD@@DDDDDDDD?vlmlmlhil]lYD?DxYDDDDDfiYfYDDfiffYDDYYDDD?DDDDxiDDYYYD??YYYD@D@DYDSiYDDDlm',
    'lmllmhimmDD?YeDD??DYmDDDDYiiiiiiDDYYDDD?DDDYiiYDDDDD??YYY@@D@DYDflfDDflvlvllhlmeNfD6ff???DDiDDDD?fmiiiimDYiiDD?DYfYDDDDDDYD?DmiYDDDDDDDDfkmfD?vmlllilili-SD?D]if?Dff????DfiiiiiifimmYDDfmYD??DDDDfDDYifYYYDYDD@6YifYD?vllllhlhli]SSDDfffYff7????YhiiijijiimmYD',
    'D????D?DDDDYYYYiYDDDDDYDD@DmSSfDmlmllmliliifffiSDDDi?????EmimmjijimjmiYD???YD??DDDDDD?YmDYDD?DYYD@?i]]iYvlmlllmhiki]]DDYYDiDD??7Diii_iiiimmgffD?DDDDD???DD????iiDDD?DDDDD6D7fmmYlvlllmhlihlhfDDDYileYDDD]iih]ffimmfYfmiYDDDDfD????D?7DifYDDDDDfYYD@72fvfllllmh',
    'hieiifDYYD?DfihifieSimiYYii??DfYDDDDDfYDDDYYYD?DffSYDDDYfYYDDD?]mimlllllihffkfYYfYD?Yif]S>iSSiYDYiD???D??DDDYDDD?DDiiiffffffDDfifYYD7DfmilllmllhliefiifDDDDDDfSS>SfSSYDYfifDD?D???DDYDDDDDDfSYffffffffimfD@DSfmehmlllmhmhihikhifYYYD@ffffififYfYfiefD?DD??DDYf',
    'DDD?DfSSYfffffFSiffDfi]>flillllhlhmhmhhikiffYYSfiiSfiifiSSiiiiDDD???@fffffYDSffkSGffffEEff]ikief]ikmllllilhmkmllikifffiiiffDiiif@fSSeefDD?DffffSfffffff]Afff_ff@SYSSfhhihfemvllllmllmlllihheifeSSifD?fqfYDDfefiY?DieffffffeffffS0ffffffFDASD]ieihkmhllllllliqm',
    'iklihf]]]f]fY??YiffYffe]]mfGifi]if]ff]f]fffff_fef@AYSSfhiklllhlmlmlmllhlhihhiei]]fffDD7Dfiififi]Sif]ieifefiffiffffff_f_gfESff]feeiklhllllllllmhlhlihielk]fYD?0DYfiiiieefef]Siefeffefefff]feff_ffiGYS]FiikhhhllllllllmklmikhhiemBSiADSffiiiieiiiefefffiffhifeff',
    'eff_f_ff_fffSfSSfkellhhllllllllllkliliefhlifffiiiiieieh]]iefefeeiefefifeffefff_fi_ff[fSffffihqlhllkllhlhhilhhie]iiN<iiSSfieihieS<ihi]fhfeffi]iff]ff_f[f_ff_f]f]iD6DDD]mklllllmlllkikikii]if]ie]fSSil]]i]feefifhifefhffefifeff_fi_feifeii6D6@@@fqvllllllqhhhhhh',
    'eiieiifi]fSSih]]meei]fdeieiefieifeffefefef_fieSfkf@DDDDDSlvvllqlqmllhhhieheieheie]f]lfffefhef]fiefefeffeffefefefeieeilS7e]@@DSSYfkvvqmqxqqllkhehieihieih]iiileS@feieei]]ihi]iiefhfefi]iefeifeifSff]ffYSDSlvvvxxqxxqmlhhhhikihilihhhkhi]1f]ieieSSf]ilhfeifefefi',
    'fefeiefeefASikkkf]ikpxvqxqvvxqmhhhhhikikllhmi]ieiie]feeifAfh]ie]i]ifefeefeiefehfe]DFmkeqqkqknpyvxqxqvvqllihhlikqmli]]ihheef]ieiefS]i]fefifefhieiei]ieieieh]]lkke]kkkknqxvxqxvvvlllllhlqmllhfSf]]iheiehhefSi]ieeeeiei]i]ieeieheie]lllklqqkkkkpqXPxxqvvvvmqqvllq',
    'vvlll]Ff]f]]heef]fi]ikeefefefeieiei]ieielehklkkkkqqqkqvnaIpxvvvvvqmklqmvmkhhli]iki]]ihi]Af]i]ikeeefeefefeeieeeehie]hqklqkkkqqqkqpkPqvxvvvvlllvvkeklmhllhehef]keiSfeef]hefheeieeei]ehehheeh]]lqkqkqqkXqNqqqvqqxxvvvvqmkkhlhlllhikhhm]SehiSfheeihe]eefkeeeheehhh',
    'klehS]lqkkqv]Iqq<Bkpqqpnqxvqvvklekklmlhlkhhhl]Siehe]i]eheieSeeeehheeeeekkkhh]]kkqlqMIqqaS4<]qvqqnnvxvvkekklllhlhhhliki]ehhikhe]hkkhekeeeeehheekklhkkekeqlkH]xXH]S[B4Nqvql]n]xxvqlhkqlllhhllkhe]lhkkhkhhhlhhkhehkekhkkkekkkkkkkqq]IquHHndA>]>4;]qqq]nM]xvqmqlqq',
    'qlkllllhkhhhhkhheklllhkekekkkekkekkekkkqk]qqXMSq]<UA]fiS;S]qqlnMnvvqvqlllqllhlllmhkhlhkhkkkkqlkkkkkkkekkkkkkkk]]nnqXMeqS4#HHH:/I:::::4HIIHIHHIHIHIIHIHHIIQQQQQQIQQQXIrrIQIQQHHIIIIMQMIHIQH:HHHHI:4H:::IQH/::4:QIIIIIIIHIHHHIIIIQIQQIQQIQQQQXQXrIQIQIIHHIMMQMMI',
    'HPQIHIIIHH/4H:4IIQQ::::QQIQH:H:I:I:I:IHQIHQQQQQQQIQIQXQXrIQIIIHHIHIIBIH::IH:H:HHHH::44:QQQQH::QQIIIIIIIQIQIQQQQIIQIQQQQQIQQQQQQIuIIIQIIIIIMQIQIHH::HHHHHIIHH:/IQQQQI4IQQIQQQQQQQQQQQQQQQIQQQQQIIIHHHXXnQuXQXQXXQQXQQMQMQMIIMHMIMMMMM/IQQQQQI:QQQIQQQIQQQQQIIII',
    'HIIIIQIIIIIHHIXXXruXXQIXQQXQQMIIMMIMHIMIBI::HHHQQQQIIQQQQIQQQQXQXQQQIHIHI:HHIHIIIQIHHHXXXrzQIH:HHIQXXQMQQMIMMMMMIMHHHIQIIQIIQQIIQHHQQQQQQQQQHHHIHHH::HIIMIIMIIQQHrrII:HHH:IXXXQXQMMIIIIHIIH:IHIIIIIIIQQIIHIHXQPQQMQMIIIQIIIIIHHIH:HH::H:IzH:H:H:HH:HHHXQBHHHHI',
    'HBI<:HHMIIIIIQIQQIH:IHIQQQMIIQQIIIQIQQII:HH:HH:HH:zQ:IHHHHHHH:::::HIHHHHHIHIHMH:IIHIQIIQQIII:I:IIIIMIMQQIQQQIQQIIIIIIIIIHnzHIIHHHHH<HH:H:;HIHHHHHBHBHIH:IIIIIIQQQIIHII:QQMIIIIMQQIIQIQQQIQIIIQIHIrQ:IIMIMBHH<H;:::HH::444:::::HHIIIIIQIQIIIIIH:IQQQMMIIIIIQI::',
    '44IQIJPXXXQQQHIHH<HHNBH;H;;<H44444:::H:::HIIQIIIQQIIIIIIIHHIIHIIMQ:-$#"""$PXVWWrpaWVVQI:/BI:4HQXPQMQMMMIIBIMI:H4:HIIIIIIQIIHIIHHI:IIHHIIH-""$..<RclelkppqoppobVQIMQQQHH:IXPQQIIHHHHQI:::I:IQII:QQIIIIHHI:4IIQI:4/HIVWVVqldkkkklqkqlkqvqpappnXXQI//IQMIIHHHHIII',
    'QIQMIQIHIQIIHIHHHI::II://HWblhlkvlqkdkqqqqqqqqqqvpnpsqsrnrXI/-IQHHHHHIQXXXQPQII:Q:4IIIIHIQIHB::PbkkhhhkkkPqqqqvqvwvuyuvuquqqquqqusrrXI-4IIHIIIXXQPQPIIIIQ:4IIIHIQ4/3>]bljlhkkekkqpqvqvqkqqqvlqqxzxzxuvsuqqqsrrQ/-IQIIMMQPMQMIIHIH:HHIII:4*>Sdkhlekkppppkllkdhk',
    'heelhedkkqlkqqxzzququqssrX4-IIIMMQQMMH:4:3:H::II;22Sllhhlhkqvqkee]SB]]_e__eeehilqlhd]pqqqvxzquuuuur4-IIXQPQPMMrzzyuX:4I-)S]hme]ekqxkkeheeSB<SS]eeehei]Sek]]nk]ke]qqzyqxuquur4-12+((*+2nXIMQrrIN3S_ehhdplkkhhe]e]SS<1B]heeee]e;N]]]]]]kkkkmvqqzzuzuuuQ:-/:;80*+',
    'QI::44I/Gfhhhheqlkheiehhee]SS]]ieeke]]id]]XSXdkekhkX]kMXxuxuuuzQ/$IXXXQHQIHHI-$S_hhllkqmkheheheeeei]ehe]eeeheBHSN4:H]kkB/Hf]ISlSpyzzqzurQ-QrrrrXMIHI:$"`lhkm]qmklheele]ieeeeheeeedk]SS-:4##:/6f:00]v]I:X:HsuzqzzX:--QX4/IIMI/$:velxXMheieeeheeeefeeieeeee]mM##',
    '-];2&313]F58%]xH$:kHPmuzuxrI/4$$-XIMQ:8dsplmMkhe]kee]]k]efeefdeimi]ie]*)11*5+*2;*8C*#)NSHPBH]QIzzuzX/:IIQaIMQ-/nqkxMMmeleeee]S]mmmhhmiieShi]]4*)800+50)***K050&PB1.#$BHuzuur:IrXr:QQQ;IpemaHm]kk]]]ehikSBN=8Rl<1*38=N%%W8858KK5K***-KC**)>]N3]QXryur:4rQXrIPIH',
    '\elvHlm]lkhehieek;%2580.*=K**(80%K5//KK8KC88582K01)K8381]xIzzrI4QQXXMXHHpkmVPlklleehBSmS%0%*C58K5=K1=0010K3-*883C1=KWK10K08108=3_yQrxrI/QQQXHIFPsmk]kdkkekem<1i<88&%3KK1K=380KC18K0.C5CKK303:--.01KK0.)hvXQuynI/HQQ3|rR\qlqkqe]keki]iS.&=K855C8/14..8C1*3K585K',
    '88KK8K1**85-KW*)8Wn4BqzXI4HMXMnXI`lvnkkk]hee1.el*&258KK58-18.0CK82KK0811KK11KcocToj9BW==8301PsuQ4IQMBXIIQXkldqke]ki];;hd=*KC8HKC3$8T8388185K8.*8=1..KvtoF0dj5$$8KB==ansI4/*2MPQQQnvknkkkhhmB3m]ndK51.5003#KK-108*0WK-.302KKcTU--g@@g^90TkoKKryX::0(0BRQQXnqvvk',
    'ehhkmS3S]];K550881**8C$58K5=830/010WtUB$;mhS]mmxlG[IyuVrQ4Q0+*LNQQXXpkkhheele)"#Sj91=88K800KK815K583-1KKW1+c>;B<m;4]JmS]d_fSXqXQ/IP)&(<VQQXnrkklmmmmS*@i_N0$$$*oWKK81-*8CKK3-)3CcKTjB]hB]]/[)N43gmklsQnP4QIIIHH:QQX]pqqv]Hhleii_[S@2,9W0KcW8.)82880K3KKKcoe]JS',
    'BLihS\G/-]N-kqysSG:QzzzspnQXrXVkx4""]mhkefiifijmd""*tC5K525CccoocjgggU_e]]elhmS4BSHNm_qkFLBrnnnpnpQXXs]]nP#>llehlkN*+7lm^!#9K80KKKoT2\gggj_\\_gmH-SieihhlemxSSPJAnnnXnnnrrXrXrneSlmmmqkhkl>&0Tjjg5KjtcCCcTKCAi_eehjj_ghi@@ffhhlllmqvyH10MzzzuuuuuuXXXXXkfkllkl',
    'qlkll_jmjje)!!*WWoW&&+j\]Nh]]jifji@6fehklqvqqm/$]:urrrrrrrrrXXrrrrqSdvqqllhhlllhhmk=006UdjkC+5_S_N<mSSYY^gfiieklvvxxp-$rzQurrrrurrsrrXrrrQXp]elqleieeikhje[EhmmijhmlCYmi_]B_e4AA;hhlhklqqxz:$/s|nrzrrrrrzuXrrXXrXrQPneSmleefeghll\(+6jlhghgg**EUUii_iSNidkhhkl',
    'vkQI$"MsrsrurrrrrzzXrXrQrrXrIMBnnSimhmihmvxm0?DghhghgiZ(GU3Ni_eiilmhllxxxX-":uunrrurzrrrzrrrXrXrrrQQMBBMrnM]mlmqmvmmgfg_ejgjjjmjiiSL[_ihhhl]xxn4$"4susrnnruurrrzzrrXrnXrXrrQHMMBPrXQPnllmieiihjggjlllgjjjiiigghhmxxxa4$$HSbrnsururrzrrzzrrXXrXQrXQrIMMNMMXurnX',
    'MVneiliiijjmvmvljjjjjmmmmxvP:$$/MSSJRsrrrQrzrzrrzrrrXXrrIQrQXIBMNMNMnrrrsVQXaSaddhlmxmvkmmmlle[PH/$$-;LL>>JJVrnsuXzrrzrXzrQrXrrnQQrrIMMMPMPPXnnppqpnnnVXQPXQaXXPPQQQIHH4443<JJ>>J>>JnpnrzzuXrzrrzrrrQrrXQXXQIMMMMNPMNnanprppbbb`bnbpnnnssuraVszraP<;==>>>J>Rrr',
    'pnrurXrzrXzrrrQQXrXQXIIBBMMPPMMPnnppppnba``bpnpppnszuXPnsrPB3;=<===>>nsnrnpsrrrzrXzzrzrQXnXQQIMMMNMMBMPPVanpppnpbbabnppnnpsuuaPnrnP;13===6>>LnXpnnsrQrzrrrrzzrrrrXXXQHMBR`MMPMMMPanppppababbbabpabsuuXVaurN31188=6>>RXnrnVnu:IzzrrrzzrrrXnQXIIMBMMRBMBMMPPanpr',
    'bnbba``pbnpnruznPXsV=;3.388=>>aXnnaVsurzrrrrrzzrXzrnXQHMMMBBNBBMMMMPanpnpbnbbabab`abpsunRRNJ;;3.388=>>nXnnaV|zrrrrzrrrzzQIXnXIMMNMMMMBMMJMPPPnppnbnba]a````b```RRRRN<1..03==6VXXnnVs~rrrrrrrrrzzzXI~XBBM`OBBBBBBBBPnzPapnbnbab`a`a````RRVVRJB3.)18==6aXrnnn~|u',
    'rrrrrzrrrzzzQIPMMNNBMBBBBBPMPr~uanbabnbbab`b````VR`RNJB1..*38=>rQnanz~zurrrrrrzrrrzzrHMMNBBBBBB<B<BKVz~~|zusababab`ab`a``RRRNJ<31.1386PXXrpzz|uuuzrrrrrXXzrrzzMNMNMNMBBBBBKMaz~|~~zzsaba`bb`a``V`VRRNJ<;111388nQXszz~zuzrrrrrrrrrrrrzzNNMNMJMJBKMMMPa~~z~~|zzr',
    '`bs`bab```VRRRRN<311*33NrQrzzzzuzzrrrrrrnXnrXXrr`MNMJBBBMBMKMPn~z~zz~~zusuzuab`a`V`VVRNNB;311*8VXuzzz~uzzzrrrrrnnXXnurXpNMNMMBBKBMJMKVr~|z~z~z~~zzuus`bb`a`VRRPNB;111;XuuuzzzzzzuzurrXnn]nnXXsrpPNMJMKMBMKMMPVu~~z~z~~z~zzzzuV````VRRRJJ=<<BQrzuuzzzzzzzzrurnr',
    'nnnnn]n]nnPPNPNMPPNMPKPV|~z~z~z~zzzz|~zzspa`VRVV`anXXr|zruzzzzzzzzz~rurrnnrnnrnrpnPPPPKMPPVVVVVa|zzzzzzz~zzzzz~~~zzzuururrrr~~rQrzzzzzzzz~z~rrsnnn]X]XSNSNVRPPPPRPKPVPVn|z~zzz~zzzrzzrzz|~~~z~zz~z~~rIQrzrrrrrrzrz~~ruzpnnX]QnSMMBPPRPRPPRVVVVVazzzzzzzz~zrrzz',
    'rrzuz~~~~~~~zQIQrrXXQQaYXXQQ:IIIIQIXQQXIXXQnRPVPVRPPRPVVRa|zzzz~zz~zrzzzzzrzzzz~z~zzrXrXQQQII/k@MQ:/$$$$$$$$$$--:4IzPRRVRVRVRVRVPRz~~~zzzzzzzr~~zzzz~zz~zz~zzzzzrrrQQIIQQ4//-$$$"$$$$-///-HXVVVRVVRPRPKPRNV|~~~~~~~z~~~~~~~~~~~~~~~~~~~z~~z~zzzrrzrrrrrrXQXQrr',
    'QXQQQQ`bVVVVRPRRPRPPNPXVnzzzurr~zrruuuzuzzzzzzzz~zz~~z~z~~zzzzzzrzzzrzrzzrzrzua``VRVRRPRPRRNNNJNPszzzzrzuMJBB>BB=<BBBBMBHMMMIMMQMQQQQQXXQQQXrXXrrrrrXna`a`VRPRRRNPNRPKPRVu~zru~rMNNLNNJJJJJ>JB>=J=8===<=<=<B<<<<<<<;3H;H:;:;H=aVd`VRRNRNRKPKNPRP`u~zrrzrNRRRRK',
    'NJJJJJ>J=J=B>B==<>BJNJJBBJBB=<=<=;=;<=<=`a`VRRRRRRPRNNNLNNJ`|~~~zBJJNNKNJJKJ=======>==>=B==><BJ<BBJ=BBB=<<BBB<BB`V`VRRNRNNKNRJRRNNJN`rurNL]NJJJJJJJ>J>=>====>=======668==6=====B===8====``RRRRNLNNNNJNJNKNLJJ>>JJOUJJJJJ>>>=======888===6662662222222200200+*+',
    '*+VRVRRRRNRRLNLNKJNLNJLLJLJJJJLJJJ>JJJ>9>==6=8682866626662622082220+202+(+`RRRRNLNKNLNJLNNRLNLNLLLLLLLJJ9LA>=0>===6=6=6=6=666626262822602220+0+0+*RRRRLLNJLLJJJJLJLLJLJLLJLJLL>JJ>J>>08>9=69=6=8=66666662622622200220+0+*+RRRLRLLLNLJLJJJLJJJJJ>JJJA>LGJ>>>A>>',
    '=>=>==6=6=6=668662626222022+*+****++ROLLLLLJLJLJJALJJAJAJAJAJJJ^^A>>>>9=9=96=686=6>666666662222220200022220+RRSLLLLJLJJAJLJJAJLJJLLJLAJUF>GA=9>>>=>==9=6=69=66662626282202066666+20+SRLLLJJJJAJJJAJAJJAJAJAJAJL>JA^AJ>>>>9=966>=6=9=66662626262262002222*0)+RL',
    'LLJJAJJAJAJJAJAJAJALLAJAAJAJA>VLA>>=66666966666622622222022222*20*2+*+LLLLAJAJAJ>JAJJ>>>>A>A>>A>>A>>>9>>>>9>>9>=6=89A66262262222200000*00*02*+RLLJJAJJAJA>>A>A>A>>>A>>>A>>A9=>9>96>6>6=6=66>96666662222022020000+****(LLAJAJA>>>A>>>A>>>ALA>A>A>A>>>A>>>>>9=6>',
    '69A8666626626662272260200000*+*+LLLA>>>A>A>>A>A>A>>A>A>>A>>A9>9>96A>>96>8EY9=66666626226262222020200+**+LA>JA>>9>A>9>9A>>6A>>>A>9A>A>AA>>>9>9>6666F66666626266222222220200*0*+*+4H4-/:/44///4/:>I/-$"$$-83;W\eeed`dkdlkkqqva]xpkqqqppppnVMI4//$$$/IQIIII:H4-/4',
    '--/---:I:4/$-/4HKVPR`\hkkkllklbdcqxqvvlkvvqvvqqqqqsaVIH4//$$0/HQII:H4//I:///:Q4//$&4PVac\ekellkeellhekdchlxvkhllqvvvvwxuqqquvsnQQII/I.$-IIHH4//QI/I:I/-/+3KWcWWhhhlhekjjjkjbeoddelqvkhckqvqvqxxqxsqxwqsssnXQIH/$$4IH4/III:QI-$-=Toohhghe_O\ee]NNHNdNvv[[kdvvvv',
    'aqvvqxxuqwuxquxqqvwsssXXQI/-H4/4:II//--:Wcc[hlg_S_jOSMBBP]klkvm_D@lvxyxxmvxyxxxvxyuqqywvuqqvwqssrXQIH//:I////4Kcoeggh_U\bJNB]kvlvkekhvFYZ@_mxM/sm[\vvxvyxyxxuvuvvqwqqqqqsrXX:/:/IT5*KWcqhhhhh\UlbNkhme]mlefS[_Af<-SiM:4]mS;elkkvvxvmxyxquvquqwqqwwun4:I/1FEW_k',
    'hllg_ge_hl_hhG][3Sf_U[USL]S6_]SmA*06hiijg]]lkvlqxxxzqxuqwwqvxqI4/-9U_ghgjh_eeU]vkk[[[FSZEGf<;[>SSS[SfGfE*((7SNNMS:]mSNlllqvxxzxuvuvuxw//CUghlljljeN]jhvligi[[G_[@6SS[[S_SG[[g>>>.00ES:$$-Md]ee_hhklqqxyzvwqxwq2Egjgljhgg_l]dmmmfe[[]ASS[_S]LSfBAS[SS[N]S$$3fYf',
    'e]]e]BBShe[hhdMxyxyxuwxuEE^__g__\d]L]j__f\[U9S[S[S[[G][_]i_[[7SfSB4]ifFAimhdSSMHS_e_hhhkkqqyxuvwE[_llh_dbvmdd_[[[\__[Sff_fi]Si][i]][SSNBSSfhhSfeSimehlmiSS]dieee_elxyyzvghlhjje\xxljf[g[L[__g___imhU3Limle_e\SSSeeedm:PS:HHS]SP]]V]]ehehehlqxyyzelhhhh\lm_[__[',
    '[_U[[EGfg_eg_[[A]___][]]h]eSMh/---/:$-]]SH]]]N]eeihhehlkvyhhmhjhlm\[[_gggg[_iY6][[\[SS]Sf=/]N]hd]SM44H--4Xxll4QS]]]k]SM]idkelhlllvhhe\B]fFf_[fFFii[[[iie__[SS]SS]<ShhSS]SPMMSQ]qhmeHiqMS]MM]e]]]lk]kmhehhlehh\SkiGfgfZ6Yf[[fZ7S_[\_]fSSiS]i]e]]]k4/:]nkqfHI]Ii',
    'NShM4]]heihX4eehihhheeJSjmmhg_ZYYf[[gG[f]___[UF-SjBSmefS]4//:]kSSBI-MP-Shh]f]]S]eei:$MlkkhehdlnehhiHSi[g__[egGSg__ggFULShi]Se]hH:S4ImiADYi]4HIMMSI:f]Seief]<SSke]nmekpxm_gh__ge\_[Lh_][_fie]igfLh<B]SSeS-HIffS6]SB//HSQh:S]HShi]h]ffilqq]MlmxS]_g_ge[Sg__]\_[[',
    ']fA:edlSe_iSN]Pe]H/]i]4///4I]X]::m:]]]]]ef]]iimivkk4]mvveheeeehU___]_e[SSfZ-4m\jj]dg:]mH4mmfi4/444Qm]h]-QhHk]SSfS/SDf]MhM]fShfehheeheeeheeeSSgSUf_[Z_[G;:fgS:fS4hSIN;-/X]//q]i:4m]:HmhimH-A?fMSeSMfiqihhhehfeeeed_e[JB[_[_G^jj_<-Hij]P]Hm44///kiff-dmk4I]]]H]k',
    'I]H-SD_]/]i]fSqxh]_dhdheh_e\h_>NSf_[gedSSf4BejSSAHi4]MMMif@YM/nI:I/]H]]]I]MHS]_i]]em]-]xh_eellkehe]Ld]fSS[U_ejSAfhiee\]BSme4Q4B:li]SSM::H44IH]keieiiMH]]eef]MSHmhehhkqhhqskL\S_[<]__ej_f4]jhg]fBNlm:M:44/liI]miP:I::edHS]qem]BS4B]]]]]-mhkeekeedkk_]ggf_[fe\_j',
    'F:$]jde_B-SSPSSS:Q/:kfdkS]:kI]lle]]SieMSi]fiheeSHmhhkkh_eeege]ghghg\[GFg]-<m__g]-4P/Mm]]MSIHkf]e]]]lHMmSHS/Mieie]idS]]]hSleeklheegmmmNU_e_[fiiiU-]jh_gi]-MH-:l]]SM44Imimk]ke:XmB4I]BfhSSieeSGf]fddlhlhheemmxi$]hg>BGemigJ\jUShjmSB]eHN]S]4HS::IIHl]kkemif]S]fS',
    'fS]fhSS]fehglledddhhhl]/_h[ZGSUgg^iggS<dggf]]fS<SX]4]lH-:H-Ilmi]]imfeiSSfi]]e]]fkhe_kekkkkihi[_S__\Ugfgggggg_g__g_giii]f]]l44MI/4kIM/XmS]meeSfie]ef]e]i]]ilhldekkhlhe_h__e_G^^_gg^_^[^gijgm_eih]:4Sk]M]kQ]lS//lmmlhl]qSDDSGfSMf]SS]Fkkekhkeee_hehg_g^___^_g_U_',
    'gSj_LehhedkPS]M]]iMSlSS]ke]]mhmmfSDSf]fmeSem[\kekeekeeheeeheU^___[ZA[__L;]_g[\gehefi]H]qSSBHmN]]km]ilhhli>Sff]S]]_mmhhkeekhlhel_egegZ^__ggf6FfUfBLSdmm\hhgSS]]]f>f4HiSef]Pi]Mihhffi]]eeN]_eSS[he___dee_eeeg[ggjhgffZSigiY?7?72@\ihSfm[E,5SHS]fm]f]]:Hihh]]iei]',
    'fhideSG[he_S@Seheg___gggh_egfEZmggY?27,?YiliGe_FmgfififSme]]MSi]deSBfeeeehh]]]S[he]f[ihheeggggheegjj[gij[if@YYffimjeh][]dVNSiekel]fe]fk]SihmBSieheheSSEGhhSfhkhhheeggh_g_Z>]mig^iJ]i[]iU]h]elhhh]BH]d]]dvS[ife]NiheiSfN]_ehS]fFFhhhllhheeeehgg__^^GG[j^giA\hGS',
    '_GAeehjgL<\mSMH]SMm]LSieS[fhe]mdHf]ieSSEGilhklllkhkeeej]jjgjgZGg^gj^gi[GUS^lhgfffS;feJfdikieiS[<-N]feSeeh_SShe[7@ilmklllkdkhe_g_OS_jjjjj^j^j_j[Agmjhgg^^iif_S6f__edemg_d_SSG[h_jj_SfdgfS[[lk]:xknelhe_gg/:[gggghjggjgjjgjjkggi^iijfi^EEfieBSHS]iefFGfhSSihmh_h',
    ']ie_hkkdqlklhjhggiS]i=Sj_ggjjjG8Ljgjhgi^gSL^g^fgggj]]]_S]mLJ]idedN\i\_iHN]][hmlvxhhhllhggiiSiSUjggj^OU^ZG<hlhggi^f[[^gj^gjg___i_ggS_ihShS:]_S_h_SS[Ullxqkllhhhjl_j_Sg\gggggFEGjjY7]jeji^igi^g^ggZ^jjigggj_ggeeeid]fGSihii_FGvxqkkllhmhhhji[_ijggjjjg^^jg^gjhhg',
    'iji^i^^Fg^ZgjejgggghghjdeRNf_G[jeheeg_wqdllkkhhhhjjjjggjgjggggjSJijgjjjgiUUg^iZFigj\U:Bhj_Bg__eL]4BifSj]]d:]_[qllklle_]imjijijmgjjhgggjL$Sjggjj^^[[^iZ>Ui^S]Ud_[jjgj_^S\mig]eg]S]\S_FGvqllqllhhl]_jjjmiggjoUg^Z>SS]Gggii^iigiG[jmeGGU_EZegggdhgged]S]_d_efhS[G',
    'lqvkllklj]_jj[img_ejU^GOii\/_^jjjjijGg^E^vlF@GG[@[Zhh^Zjg_lB/eg][hSSeS[Gvvqlllllhhjjj[mj_FF[GUGe__g>[jgjggjZ@^^Fgmm^@FFFG@Ujhg^gheeUGiggiHHS_[[Gvvlllklmlmjjmjmgg__^gjjj__higgiji^i^E^ZZjjlv^7Zhi@EEgghggd_F_geed]f<SES[vqlqlllhjjjjjjjhg^jmmjmmjlhgf_gjjggjF6',
    'ZEjgjlgZ@gg^AFg_gg]SigjghSLi[Sf4-_vvlllllmmjjmjmhe]jmmg\<ejjh[ZggigggiZ^Y^ggjjlj[ggmggjggjjg_gh_j[GfS[d]lmqlqvllllhhjmjllGEVjje];]mlg^^gij_gg^iigggggjhj\`Rehe\d_eF_hedegh_iGAmhedvvllqlklhjllle_[EehggL[Sl_^\_G^jgg^i^^^gjggjll]lS\j]]gjg\g_g\egi[_[GiHMSvvvl',
    'lllhlljll_dv[Ff_]3G]e^g[GFgjigiiigijgjlhjj\<:]iijgggh]g_dj\Fggg[\Si[qvlvvlqklhmhhkklYEi[fiZiUjiJAiji^igggiggjglhgifgiiiig__gj__gG[m_geg_ghiLvqvvvvvmvlllljlli_gg[[jj^[j\jmjjijggi^jjjhhgiigiif^iff_G[jjlg_`jljgh_emSqvqvvvvqlllmjlllllgg;SmggEjmi_ijjigggijgjj',
    'eiji^i^i^fi^GU_UGehjSA[df[[_mmqvqqqvvlmlllljllkljSSmggjgijB4Lgiggijj^Bmjegigiigii^fi@S[^G>Fm[ZG[G_]]jmqvxvvmqllkmljmhlljjJ_g^^gjji<>Afjiggjj[Fmjgiigii^ii^ii@Gf_\jUl_[[AF\hmmlXqqxqvllekmlllhmjhhijG^TZgggfYG[ggggjmZEjjji^i^gi^fffffUgg[\>hjGZF\[_mljIXxvvvvl',
    'llhhmlhhee_mjg^ZEjjjiGAi[igijj^Ahge_ii^ifYDYEE_Gfjjg_\\F[ee\ehhmxIpvlqvllkkllmiheegjjjgjjjjmjggjggjijji_hjj_iiY^ffYYYEf_g_Uj[[FShhkehlhvxnIqqllqkkqvilmmghhljggjjjjjjjgjijgi^jgjjgjmjgi^fFFZ9A\_g^A_gA[[_[UelvvvPxrXqqqkkqvvmlmjhljlhgjjmjjjjmgjji^g^jgU\mjjlj',
    'ig_SJ]<Fg\hU8_g>SfeUekkvvwaaxruullqvxhmiljhhljjhjdhjjmjjjiji^ji^j[Uggjlg_fZgij_>NgleSlU[L:]hkvvqxwnVnxrzxqmxvlmhljljlljhjh]NH_jjjg^gjjgjjFU_^hl_EF[fh\.-:mm]]ldHdHNllqvvuxHQ]qvuzyvxvlhmlhjljlvjh[J\;Smmig_jjgjjUG[gjhvgZE[_e]Rhlme\elR$bmlqqvqxux1/Xdqqnuxxxh',
    'lhhhjhhjlmm_SjGSgGejjjjjgj[egejhlhZE[egmvhll]]mhklvvqvqxuuxuhS>aq]nnsyxqmhhjhlmBRxljjmh[j[ejmjjjgjeSggjklj^Agehlhllmhjhllqvvvqqqxzxue]]L]qnusryvmhljhje<hmvmllhgjgjjjehjhhg_mhhljhjU[hmlkvvlM:dvkvqqvqxuuxzuvheLHXpduqssmmhhjmhlvlmllllmmjjjjgeejhhllhlhejj\Sh',
    'mlevvdIPkb]vqvqquvuxsIkjeG=-HQ:nvnIlxmmlvlvvlllvxvjlejjjhehllllll[GUg<;jmqlkvlmlqppqqqxuxuxusxak[LUSSSBIkmqQPxxxxxxxxllmxlljmjmL]llllvvkhhh]:]klhlvvvxqkqqvqvuvxysszqnMPc\Ghmmi]nkmxXqyyyxxxxxxxvmljjOSNdvlxvvyvvllkdxxykvqvqvqqqvqvuxzsIQsssXNBVV8^q]dh]dmkqp',
    'rqyyxxxxxxvvlljc]mvlxxmmxxxvvvxlqwxuxxuvvqxuqxuvuQrxXsnqMNNPVclh[_]_ehqlksksyyyxxxxvllvlmvvvxxvxxxxxxxvqvzxzvuxqquvyuuquxqssqqdkRPKPMbvjjU<NSg]ekqpqqpyyxyyvvvlvvvvxxyyyxuxqxvwxuxuxuxzyyysXXsuuxnXpqv]]`VVVPVaVcFZ=4iZ[eakkkdqquqqyxxxxxxvqxvxvxxxxqyxzxuxzyy',
    'ysQIQruqqrnXle]X]4NPPPRPVPVaTZ9AKJ\de]Skd]nPXqnQnpbxqkxvxxuxyyxzyyyyzxrXIQnrrqrkqqH-nm/$/5NNKPNVVVVbqo^c/"Kmdeee]kkI4nqqaMXvpqxvxzyusuynpuXIrqXquxrXqp]pn/$-:H$$%5NNPNKPPRVVaapnI/$[h]]h__dhlkkkvvxuqqussqqqQsqnrxsnqXXrnnkqlk]hk]X/$$$-/1BJNMPVKVVVWaabrrI.g]',
    'SSSh[[_dS]dddknnkqqqqqqxqXqqqknpn]Xev]VkdHPki]$$-/30JJKMKNPPWPVV`VaauXOi^G`0Cj_]Rd_]de_ekdkkkkkkqlmklk]edNSSdqP]h$"$-$$43800JBJMKMKPPRVWVV`Vb~|wqsQ"?T[JS`LBdP3C__hlhedlhm]MSxq;BH</$:ie3"$$$/800000JBKBJNNNKPRVRRVRVaz~~rXbc^g^F88:$$;_KTE[PdeNS`---:4$$$$$-$',
    ')*"$.380*10100JBBJBKBNNNRRWVVWVORV`Rbboooo^^^I-$cG5G326AM$$$$-$$$$---$*1$.388010100*00B===JBJKNKPRPRVRRRVRRRRORRRPbtorrQWjddn<:---//-CN/:44//43888301303010010>B>JBJJMJNNKNRRRRVRWR`RRRRRLKLSRNac\``WQQQQQQIQNNIHHIH<;8333330110101000::H:HXQQQQQQQQQQIQIQIIII',
    'IQIQIQXQIHHHQQXQMuQIQQIIIIQIIIIIIQHHHMI;HHHH::H:H4:I:QQQMQXXQQQQIQIIQIQIQIIIQIIIIIIQQQPIQuQIMIQIIQIIIIQMIIHHHHIHH;:;:H::HH:I/IQQQQQQQQPQIIQIIIIIIQIIIIQIQQIIIQXIQuQQQIIIIIQIQIIQQQIHH:;;::::4444HI:I4IQQQMQQPQQQQIIQIIQIIIIIIQPQIMIIIQXQXrIQQQIQQIIQIQIQQIIIII',
    'HIH<HHHH;HII:I:QQQQQQQQQQMQIIIQIIIIIIIIIIIQIIIQQPIXuIIIQIIIIQIIIQIIIMIMIBIBIBI<IHHH:I::IQIIQMIMMIIQIIIIQIIIIIIIIIIIIIIQQI4Qr:HQQQIQIIIMIIIIIQQIMMIMMIHHH:HI:::::IQIQIIIIIIQIIQQIIIIIQQQQQQQQQQQPQMXrQQQQPIMIIIIMIMQMQMMQMIMIMIHHIH::I:I:IIIIIIIIIIIIII4HH:H::Q',
    'QQQQQXQQVXXQrrQQPQQIHIMHIIMIIMIMIMIIIMIH:HHIH:::::::H:HHHH:::IQQI/::::4QXQQQQQQMQQXMXrQQQQM:H:H::HHHHHHHHHH;HH:H4/:::::::I/I:II:I:IHQIQIQI4I:I:QQXQQXQQQQXXQrrIQQPQHHHHHH:HHH:::H::HH::/444/::::::/III:I::I:IIIIQIIIIIIQQQXQQQQQQXXQnrIQMQQ:H::IM:::::H:HIBHIM',
    ':44:44::::I/:::III:IIIIIIIIII:II:QQQQQQMQMMQXMXrIQMQI:HHIHMMIIIMMIMHHHHB:4::44::::4::4I:II:I:I:I:H:I:::::IQQIQIIIQIQQIXrHIIQH:HHIIMQMMIIMI4HHHBH444:H444I:4::/IIIIII:II:I::I:IIIIIIIIIQIIIIMQMXrIIIQIHHHIMIMIMHMPIHBIBH:444:44:IQ4:::IQIII:I:I:::I::I:IIIIIQIQ',
    'IIIIMQQQQrHIIIH:IHHMIBI::IHHH:HHHH:::4:4IQQI:::QIIII:I:IIIIIIIIIIIIIQIQIIIIQIIMQMrIIIHIIHIIMMIMH:;:HHHBIBMIMIMMMIIQQ::IQIIQQQQQQQQQQQQQQQIIIQQIIIIIHIQQXXrQQQQQPQQPQMQMMMIMBIBIBIIBIMMIBQQQQ:IQQIQIQIQQQQQQIIIII:IIIIIIIIH::HXXQnrQQHMQMQPQQHHMIMIBIMMBI::HBIH',
    'HMQQIQIIQIIQIQQQQQQQIHHHHH::HI:HIIIHHHHXPXurQH;:HHMQXQPMQMMMIMMIMMHHMHBMIBQQIQIQIQ:IQQQQQQQIQHHHIHH::::IIHIHIHHMHXrHHH:;:::MQMQXMIHHHBHHHH;:BIMI:<QIIQQIIII:QQQQQIQIQIIIIQIIII::H::::::HMuH::;::H;H::;HMHHHHHIBBMHBIHHHH;HIIIIQIIHIIIIIQIIMIQIIIIQIQIIIHIIHIHH',
    'HIuIHHBHH<H:;H::::;IHH<HHIHBHBH::;HBIQQIQQIH:I:IIIIIMMMQQIIIIIQQQIIHHH:H:HI:44:4:H<BB<;::3:;:::4:;:HH:HHH:H:IQIIQQIIII:IQQMMIIIMIIIIQHH-$""""26>PPXVPIMI433-/4<H<;::41434:;:::::::::MIIQQIIIIIH:IIMMIMIIIHHH42&&@80>N\dedddpbkddaPIH4-/4:PPBHHBIBMI::4H::444IQ',
    'IIQMIIHIIHHIIHHHIIH3*05F>SdekkkbdnppkpppppndpkkaPH$$:IIBHHIMIHHHHH::HHIIQQQIHIIHI:IIIIHH489ALSheekdnappqrkppdpkrqpsspnppkpaH$$4IIHIIMQQPQPQPPPIIIQMHIIHHI4::::/439Gdee]dXpnnqk]B]e]]]]]]]k]srqnppnppXP-$4MIBQPXMMPPQPPIIMQIIIBHII:II/:A6[eekpdkdkk/<m<.#*]]]]]',
    ']]d]]]ekqprqpppqX:"-IIPQPMQPXMPXIIQBIBIIHMI:I/.F[]hkdn]k]eN.X4.#))Ai]]SS]]S]]]B3]]dnnuqppnI-$BMMMMMH:BH;IMI:QIMBMI:Q;1f]kkNdki]]]]#PV.#1)0AS]eeSBf.3]:%<#P]VHnQrquqn=*HXPQMMBIH;HM4.4HMHII43fG]k]]Pk]N]e]2.B"#)&##%4:3];Bf)#%#By.#]]q4#$.4pqX4$1000200024SdbPM',
    '4:IHAD]eedSGGS@%%Sf)#"=3#!1apuH#8f]S%&#&*XV"H]/###" ;uqaB"*2*00222ssrsrsP:BSS]]Sn]DGYDfYYAD*#$N&&1ss:4"")Aqd3)&&!)0#%-$$#))!)pssbS4:M<60*3aH::4HXX6Sf]lIkA2fSSSS]fAD6$.&%ns:.##""#.MxN0&#&!#-%1%%*)#&Mrqn]SBrX4#MrHHH:::HN>Se]QqfSS]hS]]]ffe31B.#MB&%%).%##&MV',
    '<#)=1%..1%)))!#VXsunN<:-/BXaHHH:H:MSSel:Qi]kfS3]m4)1%<N;NJ;))**##***+NXMB11V>)3%.)).%# B//sqn4%PPnI"IH:H:HSSSeM]k]eM30%*]))#"#;;<<88*0<=>8*8ASqp]A6)#.3.).%))%!1a/QqpS4HVrIHHI:H:PS[f]Sk]eSMqn1))*)#".<1=B<<33!)AbsVB[eqvxa11)%***.%%$""np4Xqa44<3PIIIHHH4S]kX',
    'e]]k]QuqB)&*%#".3;B>;=8.1%!8s;31%#.S31.%)000))(*&(SqnQqpB4V.MXIMHHHB]e]]]]ee]#Xu]3*)+*&"&<R<NbS1.3&!=R8%&! .83))*2))2ZZYfY]dqXsqS8MXPXMIH:]_]e]]k]]]S%Hup;))0()**VbVuuB)..1&&8>*0*8=301)20#"&<]=*"""#-MqM/MXXVMIHIQSe]]d]dkekS-up1%2EFLm83qNnJ)*;13&&]J0AUlA3.',
    '**2*##")!  #3PVM4PP4IPPPPIHPMBe]]k]edkqq4nq%)@fdkq1!Rb33*=bJ3(!LpS]dzJ)1%*01%#!))&Bbsu<MMqM4Q1BaH:4HPA]pkdkek]kqMqH.kqksuB# Jb03*>ua8& =8@[\zu=*8=81&&!!*VsssH #uuN4Ma.;uusr]e]pq]k]kkkqnM0]pppX;2(0e=0)88nu=&!0=[SdqB.$%%)*80)*>sNH4 "3uqN;NPaXXnnrd]_nqeek]k',
    ']kv;)8NN;6GfY]mA%*J1<u8!(SkeeS%"""""##1L)#1VM&!)=qXpH;SPPnHIMXd]]]dk]eeekkqS)]sSGfg]]]h_6A0&Ba@2>jded92%##%&##"&05(#08JpsQXV4:IH:HMQXXX]e]eeke]eeekhYYNDS]e]Sh]UiGF]VJZ2S]]kFDE#"%)#"!##!FkS]ekqP/X]BSrusnQPnXX]]deede]eeeeke]fSSSdfG]___deh>0&9SSe]EE722&"#)&',
    ')!,@kedddpnXkSFPB<NVQXrXM]S_kek]]eeee]eh_fef]_fS]e\_NF6*7id]Jd[E@ED?#"#)&7fe]ddS]knp]S]XNVnnPXnXQae]ek]ie]ieef]ieee\_ee\_g_[\[@2+fNS4e_EYG@Y,"0"2Ekp]N6S]nPkH>susssrXXrXVXp]]hh]eieeeeeeeefS]ge__g__h[[[GGSSN]f[GGf>A@?02 .%% )qvnnN0nrnnnnpXnnXXXne]elhhkeeie',
    'ieidef[__f_eg__heelef]SSde_]S37?7fB &&!"!*npM%]snrrnnnXrXXnXP]h]ehheheeheiefehg____g___iSNhe__<3SdedSY?,7qp#*&&!!8]]2<rrsunnnnnXrXrnQNki]hkeieeieeehfeiggg__gid_]_Sih]f]f]ee]SE7bu3&()&">pSASsnurnXXXnnrXnXXNBMkd]hkkeeeieiehieegiei_e_efe44eieieeeeeedqqE(&#!',
    '#<dSASrrsunnrnrnXrXrnXNNMPm]Slkhieei]ieei__]S_efhei]i4-iN]B_eeh]P]@7?,(.JbBA`rrnzrXrXnnnnXnrXMMNMMNk]Se]]hheiei___f]fegei]Seie]S:<;]]S]l]E[@FGihO$4arrrsrrXnnrnnrXXXXNNNNNMMk_fS]lhhehe_f__geiefeS-Nie]]iS]f]-MMekdkqvP.$IpprnnzrXrXXXnnnXrXXMNMNNNPPsk]SShmie',
    'ieeggieg_[_i]>i]Smh]fdkSMXMnux]-"4nsrnsrnzXrnXnXXXrrXXMNBMNMNNMVrsn]S]ellmihhhgeg[hhi]hi]S]h]ekqquxq:-26VsnpnXsrXzrrXXXXXXnXXXMNBNMMNMNPanrpa]]]]hkmhlihiSNheike_:]hllqqqIB-#:LVnaansrsrnurrrXQXnXrXrQBBMBBNNNNPVnn]rqnbSG[]dh]hllehlvllmddllM4S%"%;SLJSVnnVsr',
    'srrrzrunXXnXnXXBBBBBBBBMNMPVnndnbpndkaVf]SGL[[SNLGGSA9@8*01>>>>>>VnnnnpuusurzurrnrnnrXQBBBBBBBNBNNPVaanpbndnabppkbhb\_SANFSFJ<8333;8<>>JLnnaabrzurrruzrnunnrXrPBBBNBBBNBNNPPdpabpbndbbbbbbbba]]aVVNNB<3118886>>ASnnaanuuzurrzzzXrsruXrBBB<BBNBBNMNNPakapnbpnbp',
    'bbpbadaV`aSRRNJ<813038;>>JVXna]pzuuuruuzzrHIsnXnLRNBNBBNBNNMPaPanbbpbbbbpbbdab`a]RRRNN><8111886>>SXnpaVuzzuuurruzzsHusrP]SMBMNBBJBBPVssPbnppnpbnbbbbba]b`VRRLNJ<330336<>>SXXp>azzzzuurXsrzzrHurBBBBBBBBBBJBNVs~pababppbpbpbada`a`RRRNNB=;3103;6<AXXpnNuzzuzuus',
    'ursruuX3XBM<BBBBBBB<JVauz|upppnpbbbbba]a`RVRRRNL><;31336<>SXnnauzzzzzuurpupruuzpPBNBMBBB<>BBNVrzzz|zzzsppnpbndV`VRSRRNNJB<830336<6VXnpszzzzuzzrsnprszruzMMBMBBBJNBBJPasz|z|zzuusbpbbbab```VRRNLNJ<;3303<6>nPnszuzurrzusrsanssnnuNMNBNBRWUKBBPnszzzz|zzzwpbppad',
    'V`RVRRRNNJB=;8333>6PnIuzuzzupssnnspnaasnnpNMBJBR\U\JMNabu|z|zz|zzuupuzpa``VR`RNRJJB<<;3838<nIrzuuzuzurnnusnbaVannbMNNBBO\^ONNRopuzzz|zz|zzuzusua`a`RRRNNNJJ<=;8;88PnszuuzuzzupruupnpnaaanpNNMNMO\OMNPcppz|z|z|zzz|zwunup``V`RRRNJNJB<=33<Mrzzuuuzzuzuszzssnnnp',
    'npnpPNNNNMNNNNRbqszzzzz|z|zzuuzzupRRRRRRNLLJ==<<NnnuzuuuuuuzuzzuuuznspV]VNSNBBBJNJBNNPRapsz|z|z|zzzzzzzz|zupa`RLNJRNVVnuuQnrrszsnszuzuuusurVVVSMB6B=NNJNNNPPRPRabszzzz|zz|zzzszuuz||zzuusrsuzz|rIQrrsuurrnzuuuzzuznrsrsnusXXNNNNNNRNPRKPbuzzzzzzzzzzsssursuzzz',
    '|zzz|zzrIHXXruuuQlSrurHIM4/--/:/4//4HsNNNNNPNRRPVVbszzzzzzzz|zruuuurusuzzzzuzurQQXQXQuzz:m:nrQ$HH"""""""$$-/:XNNRPKPRPRVVRaszzzz|z|zz|srz|zzzuusuuzuurrrrXXXQnXr4QXH:-$-4"$$$$-:IH:IIQNRNPRRPRPWPVVs|z|zzzzzzzurz|zzzuuuuzuuuuwuuuuuurrnrXXrrrrrrrrrXrzurrrrrr',
    'NNNRPRPKPRRRPVz||||wzz|uzuz|||z||||z|zzzzzzzzzzzzzuzzrrrrrrrXXrXXXrrXXXnRNRRRNRPRPRPW`Ruwuwz|uursuzsppsppnpppnpbnbnaaaaaaVXVPPPPVPPMPPMPQPMPPPNJNRRPRPRRRPRR``RNN`stzusXruuJ================>=====>>=<><<=<>B=B==<=<=;==RRPRRRRPKPRRRPRRRaps|zzusuL>JJJJJ>J>>J',
    'JJJ>JJJJJJJJJJJ>JJB>B>BB>BBJBBBJBJRRRRVRVRVV`VV`VVRVbu|zusupJJJNJJ>>>>=>==>=>=======>=><>=><=====>>>>>===6RRVRRRVRVRVVRVOV```p|zsrzaJLLLJJ>>>J>>=9==6=>=>====>>>===6=6=88666222+++VVRRRRRRRR`R`VRVRRRRu|~|sLNL^G=>>>>=====>=====6=6666862666222222222,+22+RRRR',
    'RRRVR`V`R`R`VR`\ORaRLJJJFJ>>>>J>>9===6=66=6==6=666622226266622222,+2RLRRRPRRRRRRVR`RR`gjWJJ>LLJ>>>>>>=966=69=6=6=666666=9@666562222222222+0+RRRRRLRRRR`R`RRRROc\LLLJJ>>>>>9=9===666666666=6=6=69966227E26222222+220+LLNLRRRRRO`RRRRLNRSLJL>A>A>9>6>66666>=6=66',
    '86668666682266626722222202002+;6>A@FU]\U\UUU\O]\`US\d]dU[[[S\g[F@E[kqqqqqqvpqppbpbpppbpbppbnXPPV/$-QQM95FSGU]\]UUU\UUS<L]U[>Se\UU]SS11S;46S]kkPqk]Ql]qqkpppbpkppbppbnakXII/$HM25G]\][U[SSSS]LR]de[[L<_d][dHNSS]S:B]dd]SddS4HH]]kkqqqpnkpppppppnpnXQ:-4F]]][]U]',
    'UUOBUdd]]]]]][[]]]S_<:h]eS]_]]\4<SSH]I]gSJ]dpkqqnkpppkpqkpnnXQI/]]_]\\\U]d]]\U\SUG[\[S][[]SLSSBSSJ/MgSSSSSS]hSHS>:]]MMdqqsppppppqpkpkbXI]_]]]U]\]ed]\UF[e]\]f]SS][S<];4SFF3]hS<]SSSeeS1Af]]]]BPekqksqpqppqpqnkka]\]UU]Ledd\][][[AF[[SUS[S[]]FS>SfF@6[NBdd]]]]]',
    ']]4MedeeS]dkqlSdsqpqpqppqp_\]UUdd]][_U[\G70ASSS[SA_SE@6f<Af.67S]]edk]]]]S]4/]]SSS]k]:/S]qqspspqqppd\]]ddd]\JSU]G?Z[S[S[SS][@@[SfBSS>>63]S]]]SBJ]]]]M4IHM]]]4:-/ipqqqqssqpp\]ka]ed\[SSS[GG]SSSfSS[[][[feehf]S;SS]M]S:S<SBSSei44S]SP]4Q]Pek]nnqsknqqeSLd\e\]]SS[',
    ']SSfSS[]S[S[]]_]N]]dS]S4:4-]h:]fSSf]]]]]I4H:]k4SS]k]4:rsk]]qe]Fd\dU[[>SSSf[S[[[[[S[]S_]-BSH]Bi4/:/:PSi]NM]]4]]XSS/If]SHIQS]qXqq]kIS]ede_\\]]]f_>B[[][]_]SS__][S:S]SfS:HMM/H4/QHMHHSPM]SS]MM]]SM:S]]]kkS]]B][e\\_]\][]]_Sf]__][SSSS]_SSSSS]]]S-:fSMSfHHi]S]:]SM',
    'SM]]f]eSI]S]XS:]Xkk]]G_\]]U][\\[_]f][]f][S[][][FSS<S]]SBBHS]SHH]k]Si44HS]]S]]d]]44H]M]MIenk]fS]\\\][]_]_][]_][][_SS[___[NJS]SBS]fS4HB4S]S]S]4MS]]]MM]Se]//]]]MS]4/qk]fd\\]\][\_]_[][][]S[[_]_:SiSSS]]SN]fDDM]]]e//4]k]/4]]]]44elMI]]Q4HfHM]k][d][]SU][\[d[_]f\',
    '\[SfF>[<<if]deN<SS]fDSSS]]PQk]SSSMSS]]H4H]iM:]4-inS]4]l]\S\\\\\][]U]SfBS_[[fS[fB4fSSeS>]H:BSff>SS:heM:M]]]]ISe]II]]M]]]I]]]QS]keU]\]]<\eAG[[SA;L[[LS_egSS[SS]GGS4HS]e]S]/4k]SSM44]]]]]MM]]S]]]]eX]PIS:M]d]S]S]]ed]]_]FFf]_]Sf\\B_eeeehSS4/SlI4e]]HkSSX4ISBf]S]',
    '4MS]]M]]k]H]]]I4]]d]SSBSed]e]SSS[dde][\\]/NidedeS<]:]S/Si]SHhSQ]SSSfS]d]]]]]]SSQ]]d]]]]]SddeS]_Sdd]_[_JNi]]\[]_\[B4ie]d]S]fSS:Seee]]]qh]SSSS]S]]I/4]e]IM:]]]]]ek]hdd]/:ABBf]_]4S]\][][[_gS<]h]]gSS]he]]SHSk]H]k]]]]]S4n]eS4I]]]4S]]]]e]ekekdeN:NSSe_\][[][]_fe',
    '[SSiSS]h]]S4BikSS]S:]kHSkSSieM44]eeIM]S]S]]]kee]e]dMkddefeS]]_\__]_[\[\]_:;__e]S]i]SHe]]S]e]HS4:]hSSe]IIM]M/M]]]MS]]]]e]eee]kddh]e]]BS_][][[__[\SS]]]f@SSSiSBm]]<f]]/X:M]eeSSe]H/]:Bf]]]]]]]]]eeekedd]Vee]]iBS][_]f_\_____]eF62DS4_e]]]e]]S]S]MSQS]MIffSIHS]]]',
    'S]e]]]kh]]e]eee]PPl]NNi]]__]B[_]\___\_@D6DZ<]leeSS]BS]]e]]S]k]SSSY]S]]S]SSf]h]IS]]ee]eh]HSee]SeSS__S;_]S_\\[h[?7D6>B_]eiNH]SNi]e]]]4kfDADf>Hee]S]SS]i]/Mfk]]k]kSM]]ed]eNS_][[[__[Sdee[?6DSSS[<Nei]]]]]l]SQ]4:SfSSDSS]keSfSSSS]H]]]]]]]eek]ke]MSei]_[\_[[\]__df',
    'fS]fASfSSP]M4]MS]kk]S]I4SfSSf:]eN]e]Sf]]S]S]]]]]kdSVl]]]iHMi_]____][__edeid_S<iHB]e/H]:S/]keS]f]]]SfSie]Ske]]]i]lh]]Sfh]kdHNe]]SS4Sh]____\S\]g_gh]e]]h]Sde]B]e/]4HMe]hkkkeBBf]ee]]]he]]hHMSSi]]]kk]d]k]SS]e]ge_\d[_g__e]UShih]eheSSff://QHMS]]kk]i<SSf]:]GfSe]',
    ']eSSS]ie]]]kkkkeh]S[ef]___]__B\e[S\_SSSS]e]G@ff4HPBHi]]]]]hffYSY]:f@SS]]e]i]]i]]][`eVekeh]:i]d_]__gegS\e_ll_D60S]iS]SASBSeSSSH:]QHH]eS@SSSSEfNSe]]e]i]]efhdkdkeke]]ke]]fe__]\hege\]f@7@@<iefeSS]SS:SS-Hi]]S:]fSffhfJSfeH<]]S]]]]S]kkdekdkvkde]]h__e\_eeedGSf@D',
    'DS<]fehideH:<ffS/SefPM]S]]]]h]]]M]iSSfAfee]Skkkdklhe]eefe__\_de_LSe[i[6>DAAiS]e]_fSBSSAfS]hhSfSPSS@GeeHSSSSff]]]]kh[kkklddkdde]ee_e_eeh\F_\he[@SASffSHNf]ffSSSD]f]hee]Si]AGfe]hfSASSSeMB]SS]qlSM]]keee]]_ee_[eS\dNh][if]ffeefSSh[ZffFAff]iM]ee]Si]fdeeehfS>S]f',
    'dS][Sekk]/Ikkdee_ehe[S><B]SS]__eiS]S]d_S__fEEFYSSS]]]h]SSfS]e]_e]he]Sie]fefS]_kdkM:lkeeeeekUFfS;NeLL]]gUeU_S]__]]fe[GZ]iSSSSflf<S]M][gheie]]]]SSS_]]S[kklVBkdeeeeeh_[FNB[GS[SH__]g_ei]]]]dhG@dh]S[Gf_]hee]if]S:f]P]]l][AGf]fSSkkdkhe]eeeehlkh[[efSS[S[ejg_g_e]',
    ']LBdh[S]dGG__U[eh__i_S]]PSd]]le[fSf]]SAhkkd]e]hhhehhqh[@See_S[G_g__ej]U_g]S]NeU[g_[G__geNBSNe]S[[8f]]ehhf[Sf_SS_kkqlehhhheelql\SG[]eGG:[gg[____j]SlFSfZAUG@GSMSBS:]SGh[[fSG]_\he]iS>f]SUlkqekhheheelkkh[fS]h_fdegeg__gh_\Ng[_[F6egF_S;[S]fSf[_egd]FG[[eee[SSSU',
    ']_klkhkhe[hhheehl_SGf]kh__eghhghg_[Gggf^[fhhh__[__[fS_\_hhe\G_SFeeeef[SG]ellkhehelhel]_FSmGEELdld__gh^gghg_SgZZgfS]\_jUSS[[[g[g]\G_e>ge]geelkdee]dkkhekhhle_hhG@ShhZG[ghhhehg[^jgh_\jij_hS][gg^E@ZZE_g__[U_hg_hgehehqkdS]_lklkhkheehehdh__gg][^hhghhZGghgejjgh',
    'e\]BBdge^^ZYEE^^__[\_\_]S[__eeqqkS[Gkklkkhhhheihhgg_eUg_gh_gjg^j^gcgjhj^^^GGG[_jhg^Z?,9Zg_gh[_gh[F[[]eqzkZASlkkhlhhlhhhhh[_gg_h^^hggghjj[gjg_j^ZDTZZEYZ_gh\ZT,,CZg__gh_g^FFG[_kqvSA_kld]dhklSSh_gg_fghghjhjhjhghjohh[TZZZ^gZZEDT_hg^EC,EUjggjehh_f[GF[equ^E^kq',
    'le]hehASig_f_g]_ghjlhgjhgghgljgGU^jj_[ZFEZEgh^ZCTZ^g[_j[_\Sg^AF[eqveG^klkh_elh_]]]i_gf\eg]hgjhgjjjjclllje[__j[_LZEFjhh^E^^_^[_g_gl\UU=S_\qwq_kkkkkelkhliMB]]gShgje\h_gjjjcjjlllg_f@FFZGGUZg_`ogJ_g_ggigghjeSUBSeSqqkqqklkkhkhdheei>]_e]]]\j_Wejjjjjlklg_^ZY@5Y',
    'EF[\^UU_gjjg_g_gg_ge__\mekekbqpqlkklkhhhhhhefegh__]dggjgjghggljj^fYYE@YEYZe_j____g_gg^_g_g_gee_dekdbqkqqqlkkhkhhhhheeghggjihjhgejgj^jljg^^^Z@GGA@Z[gggg___^[_ghg___egeehkkkkqpqqlkkkkhkhkhhgehhhhheghjjhjjjjlljZZi[>Fff3@EZjU^gg^__[ggjgg__eeheklkkqpqqqqlkkkk',
    'ekhehhh[jhghjggljjjjgjllgZ^jGF8fjG[ZZgZGjgggjgg_g_eeehkhkekkqpkqualqkkkkkekeehjhlhjihjljghhhllvj_^ghgZSBmgFZ^ge_gggggeghge\\he\\kkdqqqquqnlqlkkkekhlhhhljjhhhjhjhjhjjllg[gjlg^SHd\gc\hgggjgg\geghjeehhekkqkqqsqsnqqlqklkkklhlhlhhjhghhghjhjhkhh^_gjjlmM;NNJBjg',
    'gge___ggjhhheeekkvkqqkqqsQpklqklkllkekllhhgmihhghhgehhSdjekjhllmRIHB`ehghjg__ggggj_eeekkkqqqqqqsQkqbqhlklqlkhkhkhhhmmlghjhhheh[Uhheklkle[\RBhje_gggg[B>fZfehlkkkqlqqqunnqqXPlqqlkkkkkllklhlhmmehlhhjje\[lmlhkleOF[dejhgj__fSBSZYGE[UelqqqqqqqqXvpQIMqqlqllkklk',
    'hlhhmhghhlhhhhl_LjvmvklqgUfLRhjjjg[SS;36;AYGYUSkvqqqqssqqXMnd3kqqllllllekhkhehgihlhhhjhmjhmlmlqlhjeBljhgg_SA-6SS6SfGF[]]qqqqsqqqQ:nP4=dkqqllqvqlkllehlhlhmhhhhjhdhlllvvlghkhjhlg[fffS;AffYf[Ffedqqqqsqpnakk/$-ekkkqqvvvvlmlkkkkhhlhhdhldhh]kmlvlhlljhljgf[f^_f',
    'ff]S]feeeqqqsqqpned]n/$$ekkkkqqqvlhllmvkkhhllhhhlllleReVhllllhlmhg^f^[[]]]iS]khkkqqqqqnVdndXB3$-d\ekdkkqqvvvqlxlklkheljljhjmlllehlllhllleefYee_S_ekkklkqkqqqndVPd]P/)75>e]\]dkkkqqqvvvvvvlllkkjljllllelmlllhllvlhjgZ_hhSdkdekqqqQnkk]a]]Vd;"$+%Xdheedddqkkkqvv',
    'vmlllllljhllmlmeklvlhllklvvhhhhlelklkqlqpkkdbdk]]P[5$#4IIndddeed]eekl]nlqkvlllllhlvljllxlllvvllkvvlllkllqdlqvanqdnk]n]]a]]0"$QurrrldS[]Sdee]hkllkklllvllvvmvvlvvlklvvvlqvlqllvqqvqqqqXdkk]dd]]S]F3"4rsrXnnqlheS4MS]e]ikhlhkklkklvvvkvvmvvqlvvvqvqvvqvqqvqqnkkd',
    'k]kkpk]BS?"$HQIIIIMMMRblhMB;S]e]]e]]hllkhkkkkVMdvqxpaplqvqXnqqlqqqlkkdedde]NS]d;>0/H;3438300PPNabl]SSSSHS]]]]]eeekdddkbkqkkplqlqkndIbkkheedeedN`]]1(+E8*211*****)()*PPPPNakke]SSB8ieee]__d_d]Vklelkakkeekekdehhddee``O48FF++,,&1)***)*******NNPRPNPPakkh\A[k_S',
    'd]]ee__^eShdeVd\ee\eejje_edUOJ855077()5010*1******)*(*NPNNPRVVdqkbbkkee_dSPS]\Ul]:]dRBO`cd`MH;B89CFLAC@,C*258810*1******)*(***NNRPRPRPVb`VVusqqlllhddN7^d]NO9>9,_dU//$-*4+TTEAK>=;=380301*************JNNKNPPRRPRRRpzz|zwqkprXTjlhgc[RVKTl`OpabWXNOKJ><==88883',
    '00001**1)*)*)***NJNNPRRPRPRVRVbsqs`V```kbpbbpovtqbqqpqvbRNJ><B=<===;88083010111*******(*JNJNJNNRNNRRRRRRRRR``RRRRLRKNLNLJ>J>>>JJ>>B>>====<8=88883010**1**.))*)**BBJBMJNKPRRPRRRVRVR`R`VORRRRLLJJLJJJJJ>JB>J=BB><==8;88300301*1*))*)))*)*BBJBJNNNNNNRNRRRR`R`VR',
    'RRRORRRLLLJLJJJJJJJ>>B====<=88800101***))*)*)*)***JBJBJJMJJNNNRPRVRR`R````R`RRLRLLLJLJJJJ>>B>>><><=8;883830***.*))*))))&))B>BBJBKMJNKNRRRRVRRRRRR`R`RO`RRNLLJJJJ>J>J>=J>>====88380301*0*)*))))*(*)><JJBJBJBKNNRPRRRVR`R`RRR`ORLRORLLJOLJJJJJJ>B><><==;8800101*',
    '82.))))))))*B=>B>BJJNJNJNVRRRRRRRRLRLkk]ORLRLRLOLLLJJJ>J>>=>==8=8838001*))))))))))&)');
{ --- Donnees : fin --- }

Var
  Hab, Hmq, Frame, Client, Dummy, CW, CH, Hps, MenuHw : LongInt;
  NameZ, NameZ2, TxtBuf : Array[0..511] Of Byte;
  MenuT : Array[0..4095] Of Byte;
  MenuLen : LongInt;
  Qmsg : Array[0..7] Of LongInt;
  NormTab : Array[0..255] Of Char;
  { page courante }
  Page, PArg, Top, NL, Mult : LongInt;
  PTitle, PSub : String;
  Hist, HistA : Array[0..MAXHIST - 1] Of LongInt;
  NHist : LongInt;
  { lignes de la page }
  LKind, LX, LClr, LArg, LBul, LLab : Array[0..MAXL - 1] Of LongInt;
  LTxt : Array[0..MAXL - 1] Of String[100];
  { images placees dans la page (ligne, decalage) }
  NPl : LongInt;
  PlImg, PlLine, PlX, PlDy : Array[0..MAXPL - 1] Of LongInt;
  { tampon de mise en lignes }
  WB : Array[0..8191] Of Byte;
  WBLen : LongInt;
  FL : Array[0..15] Of String[100];
  NFL : LongInt;
  { arbre du sommaire }
  SecOpen : Array[0..4] Of LongInt;
  NR, TreeTop : LongInt;
  RKind, RSec, RPage, RArg : Array[0..MAXR - 1] Of LongInt;
  RTxt : Array[0..MAXR - 1] Of String[40];
  { vignettes }
  ImgPix : Array[0..PXLEN] Of Byte;
  ImgReady : Array[0..NIMG - 1] Of LongInt;
  Bmi : Array[0..16 + 256 * 4 - 1] Of Byte;
  Bmi16 : Array[0..16 + 16 * 4 - 1] Of Byte;
  Vga16 : Array[0..15] Of LongInt;
  Bpp, Dither : LongInt;
  ErrR, ErrG, ErrB : Array[0..2 * 130] Of LongInt;
  { ingredients }
  IngCat, IngN, IngTop, IngCur : LongInt;
  IngList : Array[0..NING - 1] Of LongInt;
  IngMask : Array[0..NING - 1] Of Byte;
  CatCount : Array[0..5] Of LongInt;
  IngQuery : String;
  { controles de la bande d'outils }
  EfSearch, EfConv : LongInt;
  Btn : Array[0..NBTN - 1] Of LongInt;
  { recettes personnelles }
  MyBuf : Array[0..MYBUFSZ - 1] Of Byte;
  MyLen, MyN : LongInt;
  MyPos, MyEnd : Array[0..MYMAX] Of LongInt;
  DatPath, ExeDir, DefDir, MyErr : String;
  { liste d'epicerie }
  ShopSel : Array[0..NSHOPFIX + MYMAX] Of Byte;
  NIt : LongInt;
  ItKey : Array[0..MAXIT - 1] Of String[60];
  ItTxt : Array[0..MAXIT - 1] Of String[100];
  ItCnt : Array[0..MAXIT - 1] Of LongInt;
  { convertisseur }
  ConvUnit : LongInt;
  ConvVal : Double;
  ConvOk : LongInt;
  ConvTxt : String;
  { minuterie }
  TmRun, TmLeft, TmEnd, TmAlarm, TmDone, TmTimer, InModal : LongInt;
  TmpBuf : Array[0..16383] Of Byte;
  TmpLen : LongInt;
  { texte exporte (page, liste) }
  RepBuf : Array[0..131071] Of Byte;
  RepLen : LongInt;
  { fenetre Enregistrer }
  InFr, InCl, InEf, InKind : LongInt;
  { fenetre de recette personnelle }
  EdFr, EdCl, EdIdx : LongInt;
  EdNom, EdCat, EdPor, EdLIng, EdEIng, EdLStep, EdEStep : LongInt;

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
Function WinShowWindow(H, Show : LongInt) : LongInt; External 'PMWIN';
Function WinOpenWindowDC(H : LongInt) : LongInt; External 'PMWIN';
Function WinStartTimer(Hab, H, Id, Ms : LongInt) : LongInt; External 'PMWIN';
Function WinStopTimer(Hab, H, Id : LongInt) : LongInt; External 'PMWIN';
Function WinOpenClipbrd(Hab : LongInt) : LongInt; External 'PMWIN';
Function WinEmptyClipbrd(Hab : LongInt) : LongInt; External 'PMWIN';
Function WinSetClipbrdData(Hab, Data, Fmt, Info : LongInt) : LongInt; External 'PMWIN';
Function WinCloseClipbrd(Hab : LongInt) : LongInt; External 'PMWIN';
Function GpiSetColor(Hps, C : LongInt) : LongInt; External 'PMGPI';
Function GpiMove(Hps, P : LongInt) : LongInt; External 'PMGPI';
Function GpiLine(Hps, P : LongInt) : LongInt; External 'PMGPI';
Function GpiDrawBits(Hps, PBits, Pbmi, N, P, Rop, Fl : LongInt) : LongInt; External 'PMGPI';
Function DevQueryCaps(H, St, N, P : LongInt) : LongInt; External 'PMGPI';
Function DosQuerySysInfo(I0, I1, PBuf, Cb : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryCurrentDisk(PDisk, PLogical : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryPathInfo(P, Lev, Buf, Cb : LongInt) : LongInt; External 'DOSCALLS';
Function DosOpen(PName, PHf, PAct, Cb, Attr, Fl, Mode, PEa : LongInt) : LongInt; External 'DOSCALLS';
Function DosRead(H, B, Cb, PA : LongInt) : LongInt; External 'DOSCALLS';
Function DosWrite(H, B, Cb, PA : LongInt) : LongInt; External 'DOSCALLS';
Function DosClose(H : LongInt) : LongInt; External 'DOSCALLS';
Function DosBeep(Freq, Dur : LongInt) : LongInt; External 'DOSCALLS';
Function KDisk(Op, P1, P2 : LongInt) : LongInt; External 'DOSCALLS' Name 'KrnDiskCtl';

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

Procedure WrL(A, V : LongInt);
Var Q : PLong;
Begin
  Q := Pointer(A);
  Q^ := V;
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

Function Trim(S : String) : String;
Begin
  While (Length(S) > 0) And (S[1] = ' ') Do Delete(S, 1, 1);
  While (Length(S) > 0) And (S[Length(S)] = ' ') Do Delete(S, Length(S), 1);
  Trim := S;
End;

Function Bit(V, N : LongInt) : Boolean;
Begin
  Bit := ((V Shr N) And 1) <> 0;
End;

Function FileExists(S : String) : Boolean;
Var Buf : Array[0..63] Of Byte;
Begin
  FileExists := DosQueryPathInfo(Z(S), 1, LongInt(@Buf), 64) = 0;
End;

Function MsCount : LongInt;
Var V : LongInt;
Begin
  V := 0;
  Dummy := DosQuerySysInfo(14, 14, LongInt(@V), 4);
  MsCount := V;
End;

Function Cut(S : String; N : LongInt) : String;
Begin
  If N < 1 Then Cut := ''
  Else If Length(S) > N Then Cut := Copy(S, 1, MaxI(0, N - 1)) + '>'
  Else Cut := S;
End;

{ premiere lettre en majuscule (lettres non accentuees seulement) }
Function CapFirst(S : String) : String;
Begin
  If (Length(S) > 0) And (S[1] >= 'a') And (S[1] <= 'z') Then S[1] := UpCase(S[1]);
  CapFirst := S;
End;

{ --- comparaison sans accents ni casse (page de codes 850) --- }

Procedure NS(C : LongInt; T : Char);
Begin
  NormTab[C] := T;
End;

Procedure InitNorm;
Var K : LongInt;
Begin
  For K := 0 To 255 Do NormTab[K] := Chr(K);
  For K := Ord('A') To Ord('Z') Do NormTab[K] := Chr(K + 32);
  NS(Ord('-'), ' '); NS(39, ' '); NS(Ord('.'), ' '); NS(Ord(','), ' ');
  NS(129, 'u'); NS(130, 'e'); NS(131, 'a'); NS(132, 'a'); NS(133, 'a'); NS(134, 'a'); NS(135, 'c');
  NS(136, 'e'); NS(137, 'e'); NS(138, 'e'); NS(139, 'i'); NS(140, 'i'); NS(141, 'i'); NS(142, 'a');
  NS(143, 'a'); NS(144, 'e'); NS(145, 'a'); NS(146, 'a'); NS(147, 'o'); NS(148, 'o'); NS(149, 'o');
  NS(150, 'u'); NS(151, 'u'); NS(152, 'y'); NS(153, 'o'); NS(154, 'u'); NS(155, 'o'); NS(157, 'o');
  NS(160, 'a'); NS(161, 'i'); NS(162, 'o'); NS(163, 'u'); NS(164, 'n'); NS(165, 'n'); NS(128, 'c');
  NS(181, 'a'); NS(182, 'a'); NS(183, 'a'); NS(198, 'a'); NS(199, 'a'); NS(210, 'e'); NS(211, 'e');
  NS(212, 'e'); NS(214, 'i'); NS(215, 'i'); NS(216, 'i'); NS(222, 'i'); NS(224, 'o'); NS(226, 'o');
  NS(227, 'o'); NS(228, 'o'); NS(229, 'o'); NS(233, 'u'); NS(234, 'u'); NS(235, 'u'); NS(236, 'y');
  NS(237, 'y');
End;

{ minuscules sans accents, espaces reduits }
Function NormS(S : String) : String;
Var K : LongInt; R : String; C : Char;
Begin
  R := '';
  For K := 1 To Length(S) Do
  Begin
    C := NormTab[Ord(S[K])];
    If (C <> ' ') Or ((R <> '') And (R[Length(R)] <> ' ')) Then R := R + C;
  End;
  While (R <> '') And (R[Length(R)] = ' ') Do Delete(R, Length(R), 1);
  NormS := R;
End;

{ ==================================================================== }
{ Flux de texte des donnees                                             }
{ ==================================================================== }

Function TxC(P : LongInt) : LongInt;
Begin
  If (P < 0) Or (P >= TXLEN) Then TxC := 1
  Else TxC := Ord(TXP[P Div POOL][P Mod POOL + 1]);
End;

{ champ (jusqu'a #1 ou #2, au plus 255 caracteres) ; P reste sur le
  separateur }
Function TxStr(Var P : LongInt) : String;
Var S : String; C : LongInt;
Begin
  S := '';
  C := TxC(P);
  While (C <> 1) And (C <> 2) Do
  Begin
    If C = 5 Then
    Begin
      If Length(S) < 236 Then S := S + 'Cet ingr'#130'dient est ';
    End
    Else If Length(S) < 255 Then S := S + Chr(C);
    Inc(P);
    C := TxC(P);
  End;
  TxStr := S;
End;

{ passer au champ suivant (apres #2) ; faux a la fin du bloc }
Function TxNext(Var P : LongInt) : Boolean;
Begin
  If TxC(P) = 2 Then
  Begin
    Inc(P);
    TxNext := True;
  End
  Else TxNext := False;
End;

{ passer a la fin du bloc (apres #1) }
Procedure TxEndBlock(Var P : LongInt);
Begin
  While (P < TXLEN) And (TxC(P) <> 1) Do Inc(P);
  Inc(P);
End;

{ --- tampon WB : texte a mettre en lignes --- }

Procedure WBClear;
Begin
  WBLen := 0;
End;

Procedure WBAdd(S : String);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do
    If WBLen < SizeOf(WB) Then
    Begin
      WB[WBLen] := Ord(S[K]);
      Inc(WBLen);
    End;
End;

{ copier un champ du flux dans WB ; P reste sur le separateur }
Procedure WBField(Var P : LongInt);
Var C : LongInt;
Begin
  C := TxC(P);
  While (C <> 1) And (C <> 2) Do
  Begin
    If C = 5 Then WBAdd('Cet ingr'#130'dient est ')
    Else If WBLen < SizeOf(WB) Then
    Begin
      WB[WBLen] := C;
      Inc(WBLen);
    End;
    Inc(P);
    C := TxC(P);
  End;
End;

{ ==================================================================== }
{ Lignes de la page                                                     }
{ ==================================================================== }

Procedure ClearLines;
Begin
  NL := 0; NPl := 0;
End;

Procedure AddLine(K, X, Clr, Arg, Bul, Lab : LongInt; S : String);
Begin
  If NL >= MAXL Then Exit;
  LKind[NL] := K; LX[NL] := X; LClr[NL] := Clr; LArg[NL] := Arg; LBul[NL] := Bul; LLab[NL] := Lab;
  LTxt[NL] := Copy(S, 1, 100);
  Inc(NL);
End;

Procedure AddBlank;
Begin
  If (NL > 0) And (LKind[NL - 1] <> K_BLANK) Then AddLine(K_BLANK, 0, 0, 0, 0, 0, '');
End;

{ couper WB en lignes d'au plus Wc caracteres (#3 : saut de ligne) ;
  Bul et Lab ne valent que pour la premiere ligne ; ToFL : dans FL (fiche
  de l'ingredient) plutot que dans la page }
Procedure WrapWB(K, X, Wc, Clr, Arg, Bul, Lab : LongInt; ToFL : Boolean);
Var P, J, E, Nx, Sp : LongInt; S : String; First : Boolean;
Begin
  If Wc < 8 Then Wc := 8;
  If Wc > 100 Then Wc := 100;
  P := 0; First := True;
  While P < WBLen Do
  Begin
    While (P < WBLen) And (WB[P] = 32) Do Inc(P);
    If P >= WBLen Then Break;
    If WB[P] = 3 Then
    Begin
      Inc(P);
      Continue;
    End;
    J := P;
    While (J < WBLen) And (WB[J] <> 3) And (J - P < Wc) Do Inc(J);
    If (J >= WBLen) Or (WB[J] = 3) Then
    Begin
      E := J; Nx := J;
      If (Nx < WBLen) Then Inc(Nx);
    End
    Else If WB[J] = 32 Then
    Begin
      E := J; Nx := J + 1;
    End
    Else
    Begin
      Sp := J - 1;
      While (Sp > P) And (WB[Sp] <> 32) Do Dec(Sp);
      If Sp > P Then
      Begin
        E := Sp; Nx := Sp + 1;
      End
      Else
      Begin
        E := J; Nx := J;
      End;
    End;
    S := '';
    For J := P To E - 1 Do S := S + Chr(WB[J]);
    While (S <> '') And (S[Length(S)] = ' ') Do Delete(S, Length(S), 1);
    If ToFL Then
    Begin
      If NFL < 16 Then
      Begin
        FL[NFL] := S;
        Inc(NFL);
      End;
    End
    Else If First Then AddLine(K, X, Clr, Arg, Bul, Lab, S)
    Else AddLine(K, X, Clr, Arg, 0, 0, S);
    First := False;
    P := Nx;
  End;
End;

Procedure AddWrap(K, X, Wc, Clr : LongInt; S : String);
Begin
  WBClear;
  WBAdd(S);
  WrapWB(K, X, Wc, Clr, 0, 0, 0, False);
End;

Procedure AddImg(K, Line, X, Dy : LongInt);
Begin
  If NPl >= MAXPL Then Exit;
  PlImg[NPl] := K; PlLine[NPl] := Line; PlX[NPl] := X; PlDy[NPl] := Dy;
  Inc(NPl);
End;

{ ==================================================================== }
{ Vignettes                                                             }
{ ==================================================================== }

Function PxC(P : LongInt) : LongInt;
Var C : LongInt;
Begin
  C := Ord(PXP[P Div POOL][P Mod POOL + 1]);
  { alphabet : 32..126 sans l'apostrophe (39) ni les accolades (123, 125) }
  C := C - 32;
  If C > 7 Then Dec(C);
  If C > 90 Then Dec(C);
  If C > 91 Then Dec(C);
  If C >= NPAL Then C := NPAL - 1;
  If C < 0 Then C := 0;
  PxC := C;
End;

Function RgbDist(A, B : LongInt) : LongInt;
Var Dr, Dg, Db : LongInt;
Begin
  Dr := ((A Shr 16) And 255) - ((B Shr 16) And 255);
  Dg := ((A Shr 8) And 255) - ((B Shr 8) And 255);
  Db := (A And 255) - (B And 255);
  RgbDist := Dr * Dr * 3 + Dg * Dg * 4 + Db * Db * 2;
End;

Function Clamp(V : LongInt) : LongInt;
Begin
  If V < 0 Then V := 0;
  If V > 255 Then V := 255;
  Clamp := V;
End;

{ decoder la vignette K dans ImgPix (lignes de bas en haut, comme
  GpiDrawBits les attend) ; en 16 couleurs : tramage de Floyd-Steinberg
  dans les couleurs du VGA }
Procedure DecodeImg(K : LongInt);
Var W, H, O, X, Y, V, R, G, B, J, Bj, Bd, D, Er, Eg, Eb, Rgb : LongInt;
  CR, CG, CB, NR_, NG_, NB_ : Array[0..131] Of LongInt;
Begin
  If (K < 0) Or (K >= NIMG) Then Exit;
  If ImgReady[K] <> 0 Then Exit;
  W := ImgW[K]; H := ImgH[K]; O := ImgOff[K];
  For X := 0 To 131 Do
  Begin
    CR[X] := 0; CG[X] := 0; CB[X] := 0;
  End;
  For Y := 0 To H - 1 Do
  Begin
    For X := 0 To 131 Do
    Begin
      NR_[X] := 0; NG_[X] := 0; NB_[X] := 0;
    End;
    For X := 0 To W - 1 Do
    Begin
      V := PxC(O + Y * W + X);
      If Dither = 0 Then ImgPix[O + (H - 1 - Y) * W + X] := V
      Else
      Begin
        Rgb := PalRgb[V];
        R := Clamp(((Rgb Shr 16) And 255) + CR[X + 1] Div 16);
        G := Clamp(((Rgb Shr 8) And 255) + CG[X + 1] Div 16);
        B := Clamp((Rgb And 255) + CB[X + 1] Div 16);
        Rgb := (R Shl 16) Or (G Shl 8) Or B;
        Bj := 0; Bd := $7FFFFFFF;
        For J := 0 To 15 Do
        Begin
          D := RgbDist(Vga16[J], Rgb);
          If D < Bd Then
          Begin
            Bd := D; Bj := J;
          End;
        End;
        ImgPix[O + (H - 1 - Y) * W + X] := Bj;
        { erreur diffusee aux 3/4 : trame moins bruitee sur 16 couleurs }
        Er := (R - ((Vga16[Bj] Shr 16) And 255)) * 3 Div 4;
        Eg := (G - ((Vga16[Bj] Shr 8) And 255)) * 3 Div 4;
        Eb := (B - (Vga16[Bj] And 255)) * 3 Div 4;
        CR[X + 2] := CR[X + 2] + Er * 7; CG[X + 2] := CG[X + 2] + Eg * 7; CB[X + 2] := CB[X + 2] + Eb * 7;
        NR_[X] := NR_[X] + Er * 3; NG_[X] := NG_[X] + Eg * 3; NB_[X] := NB_[X] + Eb * 3;
        NR_[X + 1] := NR_[X + 1] + Er * 5; NG_[X + 1] := NG_[X + 1] + Eg * 5; NB_[X + 1] := NB_[X + 1] + Eb * 5;
        NR_[X + 2] := NR_[X + 2] + Er; NG_[X + 2] := NG_[X + 2] + Eg; NB_[X + 2] := NB_[X + 2] + Eb;
      End;
    End;
    For X := 0 To 131 Do
    Begin
      CR[X] := NR_[X]; CG[X] := NG_[X]; CB[X] := NB_[X];
    End;
  End;
  ImgReady[K] := 1;
End;

Procedure S32(A, O, V : LongInt);
Begin
  WrB(A + O, V); WrB(A + O + 1, V Shr 8); WrB(A + O + 2, V Shr 16); WrB(A + O + 3, V Shr 24);
End;

Procedure InitImages;
Var K, A : LongInt;
Begin
  Vga16[0] := $000000; Vga16[1] := $0000AA; Vga16[2] := $00AA00; Vga16[3] := $00AAAA;
  Vga16[4] := $AA0000; Vga16[5] := $AA00AA; Vga16[6] := $AA5500; Vga16[7] := $AAAAAA;
  Vga16[8] := $555555; Vga16[9] := $5555FF; Vga16[10] := $55FF55; Vga16[11] := $55FFFF;
  Vga16[12] := $FF5555; Vga16[13] := $FF55FF; Vga16[14] := $FFFF55; Vga16[15] := $FFFFFF;
  FillChar(Bmi, SizeOf(Bmi), 0);
  FillChar(Bmi16, SizeOf(Bmi16), 0);
  A := LongInt(@Bmi);
  S32(A, 0, 16); WrB(A + 12, 1); WrB(A + 14, 8);
  For K := 0 To NPAL - 1 Do
  Begin
    WrB(A + 16 + K * 4, PalRgb[K]); WrB(A + 17 + K * 4, PalRgb[K] Shr 8); WrB(A + 18 + K * 4, PalRgb[K] Shr 16);
  End;
  A := LongInt(@Bmi16);
  S32(A, 0, 16); WrB(A + 12, 1); WrB(A + 14, 8);
  For K := 0 To 15 Do
  Begin
    WrB(A + 16 + K * 4, Vga16[K]); WrB(A + 17 + K * 4, Vga16[K] Shr 8); WrB(A + 18 + K * 4, Vga16[K] Shr 16);
  End;
  For K := 0 To NIMG - 1 Do ImgReady[K] := 0;
End;

{ dessiner la vignette K, coin superieur gauche (X, Yt), seulement entre
  les lignes ClipT et ClipB de la fenetre (coordonnees depuis le haut) }
Procedure DrawImg(K, X, Yt, ClipT, ClipB : LongInt);
Var W, H, R0, R1, A : LongInt; P : Array[0..7] Of LongInt;
Begin
  If (K < 0) Or (K >= NIMG) Then Exit;
  W := ImgW[K]; H := ImgH[K];
  R0 := MaxI(0, ClipT - Yt); R1 := MinI(H, ClipB - Yt);
  If R0 >= R1 Then Exit;
  DecodeImg(K);
  If Dither <> 0 Then A := LongInt(@Bmi16) Else A := LongInt(@Bmi);
  S32(A, 4, W); S32(A, 8, H);
  P[0] := X; P[1] := CH - (Yt + R1); P[2] := X + W; P[3] := CH - (Yt + R0);
  P[4] := 0; P[5] := H - R1; P[6] := W; P[7] := H - R0;
  Dummy := GpiDrawBits(Hps, LongInt(@ImgPix[ImgOff[K]]), A, 4, LongInt(@P), $CC, 0);
End;

{ ==================================================================== }
{ Disposition (coordonnees Yt comptees depuis le haut de la fenetre)    }
{ ==================================================================== }

Function ListX2 : LongInt;
Begin
  ListX2 := 6 + LISTW;
End;

Function BoxX1 : LongInt;
Begin
  BoxX1 := ListX2 + 6;
End;

Function HasStrip : Boolean;
Begin
  HasStrip := (Page = P_ING) Or (Page = P_SPAG) Or (Page = P_CHAMP) Or (Page = P_MINE) Or (Page = P_MY) Or
              (Page = P_SHOP) Or (Page = P_CONV) Or (Page = P_TIMER);
End;

Function StripYt : LongInt;
Begin
  StripYt := 6 + HDRH + 4;
End;

Function CYt1 : LongInt;
Begin
  If HasStrip Then CYt1 := StripYt + STRIPH + 4 Else CYt1 := 6 + HDRH + 4;
End;

Function CYt2 : LongInt;
Begin
  CYt2 := CH - STATH - 4;
End;

Function SbX1 : LongInt;
Begin
  SbX1 := CW - 6 - 2 - SBW;
End;

Function X0 : LongInt;
Begin
  X0 := BoxX1 + 10;
End;

{ caracteres d'une ligne de texte de la page }
Function TW : LongInt;
Begin
  TW := MaxI(20, (SbX1 - 6 - X0) Div 8);
End;

Function VisRows : LongInt;
Begin
  VisRows := MaxI(1, (CYt2 - CYt1 - 8) Div ROWH);
End;

Function MaxTop : LongInt;
Begin
  MaxTop := MaxI(0, NL - VisRows);
End;

{ liste des ingredients : rangees au-dessus de la fiche }
Function IngRows : LongInt;
Begin
  IngRows := MaxI(3, VisRows - FICHEL - 1);
End;

Function TreeVis : LongInt;
Begin
  TreeVis := MaxI(1, (CYt2 - 10) Div ROWH);
End;

{ ==================================================================== }
{ Noms                                                                  }
{ ==================================================================== }

Function CatName(C : LongInt) : String;
Begin
  Case C Of
    0 : CatName := 'Tous les ingr'#130'dients';
    1 : CatName := 'Fruits, l'#130'gumes et champignons';
    2 : CatName := 'Herbes, '#130'pices et graines';
    3 : CatName := 'Huiles et mati'#138'res grasses';
    4 : CatName := 'Miels et confitures, auxiliaires de p'#131'tisserie, condiments et conserves';
    5 : CatName := 'Produits laitiers et fermiers';
  Else CatName := '';
  End;
End;

Function CatShort(C : LongInt) : String;
Begin
  Case C Of
    0 : CatShort := 'Tous les ingr'#130'dients';
    1 : CatShort := 'Fruits et l'#130'gumes';
    2 : CatShort := 'Herbes et '#130'pices';
    3 : CatShort := 'Huiles et graisses';
    4 : CatShort := 'Miels et confitures';
    5 : CatShort := 'Produits laitiers';
  Else CatShort := '';
  End;
End;

Function AnnexShort(D : LongInt) : String;
Begin
  Case D Of
    3 : AnnexShort := 'Utilisation des herbes';
    4 : AnnexShort := 'Conf./Gel'#130'es/Marinades';
    5 : AnnexShort := 'Conseils : marinades';
    6 : AnnexShort := 'Conseils : confitures';
    7 : AnnexShort := 'Conseils : gel'#130'es';
    8 : AnnexShort := 'La cong'#130'lation';
  Else AnnexShort := '';
  End;
End;

Function AnnexName(D : LongInt) : String;
Begin
  Case D Of
    3 : AnnexName := 'Utilisation des herbes';
    4 : AnnexName := 'Confitures/Gel'#130'es/Marinades';
    5 : AnnexName := 'Conseils g'#130'n'#130'raux sur les marinades';
    6 : AnnexName := 'Conseils g'#130'n'#130'raux de confitures';
    7 : AnnexName := 'Conseils g'#130'n'#130'raux de gel'#130'es';
    8 : AnnexName := 'La cong'#130'lation des aliments';
  Else AnnexName := '';
  End;
End;

Function SecName(S : LongInt) : String;
Begin
  Case S Of
    0 : SecName := 'Les bases';
    1 : SecName := 'Ingr'#130'dients';
    2 : SecName := 'Annexe';
    3 : SecName := 'Mes recettes';
    4 : SecName := 'Outils';
  Else SecName := '';
  End;
End;

Function SecPage(S : LongInt) : LongInt;
Begin
  Case S Of
    0 : SecPage := P_HOME;
    1 : SecPage := P_ING;
    2 : SecPage := P_ANNEX;
    3 : SecPage := P_MINE;
  Else SecPage := P_TOOLS;
  End;
End;

Function MultName(M : LongInt) : String;
Begin
  Case M Of
    0 : MultName := 'x'#171;
    1 : MultName := 'x1';
    2 : MultName := 'x2';
    3 : MultName := 'x3';
  Else MultName := 'x4';
  End;
End;

{ multiplicateur x 2 (1 = x1/2, 2 = x1...) }
Function Mult2 : LongInt;
Begin
  If Mult = 0 Then Mult2 := 1 Else Mult2 := Mult * 2;
End;

{ ==================================================================== }
{ Recettes personnelles (texte de CUISINER.DAT dans MyBuf)              }
{ ==================================================================== }

{ ligne commencant en P (sans CR LF) ; P passe a la ligne suivante }
Function MyLine(Var P : LongInt; Lim : LongInt) : String;
Var S : String; C : LongInt;
Begin
  S := '';
  While (P < Lim) And (MyBuf[P] <> 10) And (MyBuf[P] <> 13) Do
  Begin
    If Length(S) < 255 Then S := S + Chr(MyBuf[P]);
    Inc(P);
  End;
  If (P < Lim) And (MyBuf[P] = 13) Then Inc(P);
  If (P < Lim) And (MyBuf[P] = 10) Then Inc(P);
  C := 0;
  MyLine := S;
End;

Function IsRecHead(S : String) : Boolean;
Begin
  IsRecHead := UpStr(Trim(S)) = '[RECETTE]';
End;

{ indexer les recettes de MyBuf }
Procedure MyIndex;
Var P, Q : LongInt; S : String; Stop : Boolean;
Begin
  MyN := 0; P := 0; Stop := False;
  While (P < MyLen) And Not Stop Do
  Begin
    Q := P;
    S := MyLine(P, MyLen);
    If IsRecHead(S) Then
    Begin
      If MyN > 0 Then MyEnd[MyN - 1] := Q;
      If MyN >= MYMAX Then Stop := True
      Else
      Begin
        MyPos[MyN] := Q;
        Inc(MyN);
        MyEnd[MyN - 1] := MyLen;
      End;
    End;
  End;
End;

{ valeur de Cle (n-ieme occurrence, a partir de 0) dans la recette K ;
  Ok : trouvee }
Function MyGet(K : LongInt; Cle : String; N : LongInt; Var Ok : Boolean) : String;
Var P, E, J : LongInt; S, C : String;
Begin
  MyGet := ''; Ok := False;
  If (K < 0) Or (K >= MyN) Then Exit;
  P := MyPos[K]; E := MyEnd[K];
  S := MyLine(P, E);
  C := UpStr(Cle) + '=';
  While P < E Do
  Begin
    S := MyLine(P, E);
    J := Pos('=', S);
    If (J > 0) And (UpStr(Trim(Copy(S, 1, J - 1))) + '=' = C) Then
    Begin
      If N = 0 Then
      Begin
        MyGet := Copy(S, J + 1, 255);
        Ok := True;
        Exit;
      End;
      Dec(N);
    End;
  End;
End;

Function MyVal(K : LongInt; Cle : String) : String;
Var Ok : Boolean;
Begin
  MyVal := Trim(MyGet(K, Cle, 0, Ok));
End;

Function MyCount(K : LongInt; Cle : String) : LongInt;
Var N : LongInt; Ok : Boolean; S : String;
Begin
  N := 0;
  Repeat
    S := MyGet(K, Cle, N, Ok);
    If Ok Then Inc(N);
  Until (Not Ok) Or (N > 200);
  MyCount := N;
End;

Function MyName(K : LongInt) : String;
Var S : String;
Begin
  S := MyVal(K, 'Nom');
  If S = '' Then S := '(sans nom)';
  MyName := S;
End;

{ ==================================================================== }
{ Quantites (Recettes -> Quantites)                                     }
{ ==================================================================== }
{ la police de PM (page de codes 437) a les signes 1/2 et 1/4 mais pas 3/4 }

Function FmtQ16(V : LongInt) : String;
Var W, R, A, B : LongInt; F : String;
Begin
  W := V Div 16; R := V Mod 16;
  F := '';
  If R = 8 Then F := #171
  Else If R = 4 Then F := #172
  Else If R <> 0 Then
  Begin
    A := R; B := 16;
    While (A Mod 2 = 0) And (B > 1) Do
    Begin
      A := A Div 2; B := B Div 2;
    End;
    F := IStr(A) + '/' + IStr(B);
    If W > 0 Then F := ' ' + F;
  End;
  If W > 0 Then FmtQ16 := IStr(W) + F
  Else If F <> '' Then FmtQ16 := F
  Else FmtQ16 := '0';
End;

{ singulier / pluriel d'un mot d'unite (vrai si connu) }
Function PluralOf(W : String; Var Sg, Pl : String) : Boolean;
Const NW = 15;
Var K : LongInt; A, B : String;
Begin
  PluralOf := False;
  For K := 1 To NW Do
  Begin
    Case K Of
      1 : Begin A := 'cuill'#138're'; B := 'cuill'#138'res'; End;
      2 : Begin A := 'canne'; B := 'cannes'; End;
      3 : Begin A := 'boite'; B := 'boites'; End;
      4 : Begin A := 'bo'#140'te'; B := 'bo'#140'tes'; End;
      5 : Begin A := 'tasse'; B := 'tasses'; End;
      6 : Begin A := 'bouteille'; B := 'bouteilles'; End;
      7 : Begin A := 'casseau'; B := 'casseaux'; End;
      8 : Begin A := 'livre'; B := 'livres'; End;
      9 : Begin A := 'branche'; B := 'branches'; End;
      10 : Begin A := 'morceau'; B := 'morceaux'; End;
      11 : Begin A := 'carotte'; B := 'carottes'; End;
      12 : Begin A := 'oignon'; B := 'oignons'; End;
      13 : Begin A := 'piment'; B := 'piments'; End;
      14 : Begin A := 'poireau'; B := 'poireaux'; End;
    Else
      Begin A := 'gousse'; B := 'gousses'; End;
    End;
    If (W = A) Or (W = B) Then
    Begin
      Sg := A; Pl := B;
      PluralOf := True;
      Exit;
    End;
  End;
End;

{ accorder le premier mot d'unite de R (apres un eventuel "gros") }
Function Accord(R : String; Plur : Boolean) : String;
Var I, J : LongInt; W, Sg, Pl, Lw : String;
Begin
  I := 1;
  While (I <= Length(R)) And (R[I] = ' ') Do Inc(I);
  J := I;
  While (J <= Length(R)) And (R[J] <> ' ') And (R[J] <> '(') Do Inc(J);
  W := Copy(R, I, J - I);
  Lw := W;
  If (Length(Lw) > 0) And (Lw[1] >= 'A') And (Lw[1] <= 'Z') Then Lw[1] := Chr(Ord(Lw[1]) + 32);
  If (Lw = 'gros') Or (Lw = 'grosse') Or (Lw = 'grosses') Or (Lw = 'petit') Or (Lw = 'petits') Then
  Begin
    Accord := Copy(R, 1, J - 1) + Accord(Copy(R, J, 255), Plur);
    Exit;
  End;
  If PluralOf(Lw, Sg, Pl) Then
  Begin
    If Plur Then W := Pl Else W := Sg;
    Accord := Copy(R, 1, I - 1) + W + Copy(R, J, 255);
  End
  Else If Plur And (Length(Lw) >= 3) And (Lw[Length(Lw)] >= 'a') And (Lw[Length(Lw)] <= 'z') And
          (Pos(Lw[Length(Lw)], 'sxz') = 0) And (Pos('.', Lw) = 0) And (Pos('''', Lw) = 0) And
          (Lw <> 'une') And (Lw <> 'des') And (Lw <> 'sel') Then
  Begin
    { mot inconnu : pluriel regulier (botte -> bottes, gateau -> gateaux) }
    If Copy(Lw, Length(Lw) - 1, 2) = 'au' Then W := W + 'x' Else W := W + 's';
    Accord := Copy(R, 1, I - 1) + W + Copy(R, J, 255);
  End
  Else Accord := R;
End;

{ recalculer la quantite au debut de S (multiplicateur M2 / 2) }
Function ScaleQty(S : String; M2 : LongInt) : String;
Var I, Q, W, A, B, N : LongInt; Ls, R : String; Found : Boolean;
Begin
  ScaleQty := S;
  If M2 = 2 Then Exit;
  Ls := S;
  For I := 1 To Length(Ls) Do Ls[I] := NormTab[Ord(Ls[I])];
  Found := False; Q := 0; I := 1;
  If Copy(Ls, 1, 4) = 'une ' Then
  Begin
    Q := 16; I := 4; Found := True;
  End
  Else If Copy(Ls, 1, 3) = 'un ' Then
  Begin
    Q := 16; I := 3; Found := True;
  End
  Else
  Begin
    W := 0; N := 0;
    While (I <= Length(S)) And (S[I] >= '0') And (S[I] <= '9') And (N < 5) Do
    Begin
      W := W * 10 + Ord(S[I]) - 48;
      Inc(I); Inc(N);
    End;
    If N > 0 Then
    Begin
      Found := True;
      If (I < Length(S)) And (S[I] = '/') And (S[I + 1] >= '1') And (S[I + 1] <= '9') Then
      Begin
        Inc(I);
        B := 0;
        While (I <= Length(S)) And (S[I] >= '0') And (S[I] <= '9') Do
        Begin
          B := B * 10 + Ord(S[I]) - 48;
          Inc(I);
        End;
        If (B = 1) Or (B = 2) Or (B = 4) Or (B = 8) Or (B = 16) Then Q := W * 16 Div B
        Else Found := False;
      End
      Else Q := W * 16;
    End;
    If I <= Length(S) Then
    Begin
      A := 0;
      If S[I] = #171 Then A := 8 Else If S[I] = #172 Then A := 4 Else If S[I] = #243 Then A := 12;
      If A > 0 Then
      Begin
        If Not Found Then Q := 0;
        Q := Q + A; Found := True; Inc(I);
      End;
    End;
  End;
  If Not Found Then Exit;
  N := Q * M2 Div 2;
  R := Copy(S, I, 255);
  If (Q < 32) And (N >= 32) Then R := Accord(R, True)
  Else If (Q >= 32) And (N < 32) Then R := Accord(R, False);
  ScaleQty := FmtQ16(N) + R;
End;

{ ==================================================================== }
{ Construction des pages                                                }
{ ==================================================================== }

Procedure AddHead(S : String);
Begin
  AddWrap(K_HEAD, X0, TW, CLR_DARKBLUE, S);
End;

Procedure AddSub(S : String);
Begin
  AddBlank;
  AddWrap(K_SUB, X0, TW, CLR_DARKBLUE, S);
End;

Procedure AddPara(S : String);
Begin
  AddWrap(K_TEXT, X0, TW, CLR_BLACK, S);
End;

Procedure AddNote(S : String);
Begin
  AddWrap(K_NOTE, X0, TW, CLR_DARKGRAY, S);
End;

Procedure AddLink(S : String; Arg : LongInt);
Begin
  WBClear;
  WBAdd(S);
  WrapWB(K_LINK, X0 + 14, TW - 2, CLR_BLUE, Arg, 1, 0, False);
End;

Procedure AddBullet(S : String);
Begin
  WBClear;
  WBAdd(S);
  WrapWB(K_TEXT, X0 + 14, TW - 2, CLR_BLACK, 0, 1, 0, False);
End;

{ ligne "Etiquette : valeur" (etiquette en gris fonce) }
Procedure AddLab(L, V : String);
Begin
  WBClear;
  WBAdd(L + ' : ' + V);
  WrapWB(K_TEXT, X0, TW, CLR_BLACK, 0, 0, Length(L) + 3, False);
End;

{ reserver les lignes d'une rangee d'images de hauteur H }
Procedure ReserveRows(H : LongInt);
Var N, K : LongInt;
Begin
  N := (H + 8 + ROWH - 1) Div ROWH;
  For K := 1 To N Do AddLine(K_BLANK, 0, 0, 0, 0, 0, '');
End;

{ rangee(s) d'images : codes chr(48 + numero) }
Procedure AddImgRow(Codes : String);
Var K, X, Mh, Im, Line : LongInt;
Begin
  X := X0; Mh := 0; Line := NL;
  For K := 1 To Length(Codes) Do
  Begin
    Im := Ord(Codes[K]) - 48;
    If (Im < 0) Or (Im >= NIMG) Then Continue;
    If (X > X0) And (X + ImgW[Im] > SbX1 - 6) Then
    Begin
      ReserveRows(Mh);
      X := X0; Mh := 0; Line := NL;
    End;
    AddImg(Im, Line, X, 4);
    X := X + ImgW[Im] + 8;
    Mh := MaxI(Mh, ImgH[Im]);
  End;
  If Mh > 0 Then ReserveRows(Mh);
End;

{ duree de cuisson dans le paragraphe (WB) : "N heure(s)" ou "N minute(s)" }
Function CookMinutes : LongInt;
Var K, J, V : LongInt; S : String;
Begin
  CookMinutes := 0;
  For K := 0 To WBLen - 1 Do
    If (WB[K] >= 48) And (WB[K] <= 57) And ((K = 0) Or (WB[K - 1] = 32)) Then
    Begin
      V := 0; J := K;
      While (J < WBLen) And (WB[J] >= 48) And (WB[J] <= 57) Do
      Begin
        V := V * 10 + WB[J] - 48;
        Inc(J);
      End;
      S := '';
      While (J < WBLen) And (Length(S) < 8) Do
      Begin
        S := S + Chr(WB[J]);
        Inc(J);
      End;
      If (Copy(S, 1, 6) = ' heure') And (V > 0) And (V < 24) Then
      Begin
        CookMinutes := V * 60;
        Exit;
      End;
      If (Copy(S, 1, 7) = ' minute') And (V > 0) And (V < 1000) Then
      Begin
        CookMinutes := V;
        Exit;
      End;
    End;
End;

Function DurStr(M : LongInt) : String;
Begin
  If M >= 60 Then
  Begin
    If M Mod 60 = 0 Then DurStr := IStr(M Div 60) + ' h'
    Else DurStr := IStr(M Div 60) + ' h ' + Pad2(M Mod 60);
  End
  Else DurStr := IStr(M) + ' min';
End;

{ page de la section Cuisine : blocs du document D }
Procedure BuildDoc(D : LongInt);
Var P, E, K, Num, NH, Tx, Wc, Line, Im, Mn : LongInt; S : String;
    Hd : Array[0..7] Of String[60];
Begin
  P := DocOff[D]; E := DocOff[D + 1];
  Num := 0; NH := 0;
  While P < E Do
  Begin
    K := TxC(P);
    Inc(P);
    If K <> Ord('N') Then
      If K <> Ord('L') Then Num := 0;
    Case Chr(K) Of
      'T' :
        Begin
          WBClear; WBField(P);
          WrapWB(K_HEAD, X0, TW, CLR_DARKBLUE, 0, 0, 0, False);
        End;
      'H' :
        Begin
          AddBlank;
          WBClear; WBField(P);
          WrapWB(K_SUB, X0, TW, CLR_DARKBLUE, 0, 0, 0, False);
        End;
      'P' :
        Begin
          WBClear; WBField(P);
          WrapWB(K_TEXT, X0, TW, CLR_BLACK, 0, 0, 0, False);
          If (D = D_SPAG) Or (D = D_CHAMP) Then
          Begin
            Mn := CookMinutes;
            If Mn > 0 Then AddLink('Minuterie : ' + DurStr(Mn) + ' (cliquez pour la r'#130'gler)', A_TIMER + Mn);
          End;
          AddBlank;
        End;
      'L' :
        Begin
          WBClear; WBField(P);
          WrapWB(K_TEXT, X0 + 14, TW - 2, CLR_BLACK, 0, 1, 0, False);
        End;
      'N' :
        Begin
          Inc(Num);
          WBClear; WBAdd(IStr(Num) + '. '); WBField(P);
          WrapWB(K_TEXT, X0 + 14, TW - 2, CLR_BLACK, 0, 0, 0, False);
        End;
      'Q' :
        Begin
          S := TxStr(P);
          AddBullet(ScaleQty(S, Mult2));
        End;
      'I' :
        Begin
          S := TxStr(P);
          AddImgRow(S);
        End;
      'C' :
        Begin
          NH := 0;
          Repeat
            If NH < 8 Then
            Begin
              Hd[NH] := TxStr(P);
              Inc(NH);
            End
            Else S := TxStr(P);
          Until Not TxNext(P);
        End;
      'R' :
        Begin
          AddBlank;
          WBClear; WBField(P);
          WrapWB(K_TEXT, X0 + 14, TW - 2, CLR_DARKBLUE, 0, 2, 0, False);
          Num := 1;
          While TxNext(P) Do
          Begin
            WBClear;
            If (Num < NH) Then WBAdd(Hd[Num] + ' : ');
            Tx := WBLen;
            WBField(P);
            If Not ((WBLen = Tx + 1) And (WB[Tx] = Ord('-'))) And (WBLen > Tx) Then
            Begin
              If Num < NH Then WrapWB(K_TEXT, X0 + 14, TW - 2, CLR_BLACK, 0, 0, Length(Hd[Num]) + 3, False)
              Else WrapWB(K_TEXT, X0 + 14, TW - 2, CLR_BLACK, 0, 0, 0, False);
            End;
            Inc(Num);
          End;
          Num := 0;
        End;
      'M' :
        Begin
          S := TxStr(P);
          Dummy := Ord(TxNext(P));
          Im := TxC(P) - 48;
          Inc(P);
          Line := NL;
          If (Im >= 0) And (Im < NIMG) Then
          Begin
            AddImg(Im, Line, X0, 4);
            Tx := X0 + ImgW[Im] + 10;
          End
          Else Tx := X0 + 106;
          Wc := MaxI(12, (SbX1 - 6 - Tx) Div 8);
          AddLine(K_BLANK, 0, 0, 0, 0, 0, '');
          AddWrap(K_SUB, Tx, Wc, CLR_DARKBLUE, S);
          While TxNext(P) Do
          Begin
            If TxC(P) = 4 Then
            Begin
              Inc(P);
              Mn := TxC(P) - 48;
              Inc(P);
              WBClear; WBField(P);
              If Mn = D_SPAG Then Mn := P_SPAG Else Mn := P_CHAMP;
              WrapWB(K_LINK, Tx + 12, Wc - 2, CLR_BLUE, A_NAV + Mn * 1000, 1, 0, False);
            End
            Else
            Begin
              WBClear; WBField(P);
              WrapWB(K_TEXT, Tx + 12, Wc - 2, CLR_BLACK, 0, 1, 0, False);
            End;
          End;
          While NL - Line < 6 Do AddLine(K_BLANK, 0, 0, 0, 0, 0, '');
          AddLine(K_RULE, 0, 0, 0, 0, 0, '');
        End;
      'D' :
        Begin
          AddBlank;
          WBClear; WBField(P);
          WrapWB(K_NOTE, X0, TW, CLR_DARKGRAY, 0, 0, 0, False);
        End;
    End;
    TxEndBlock(P);
  End;
End;

{ premier paragraphe (ou puce) du document D, coupe a N caracteres }
Function DocIntro(D, N : LongInt) : String;
Var P, E, K : LongInt; S : String;
Begin
  DocIntro := '';
  P := DocOff[D]; E := DocOff[D + 1];
  While P < E Do
  Begin
    K := TxC(P);
    Inc(P);
    If (K = Ord('P')) Or (K = Ord('L')) Then
    Begin
      S := TxStr(P);
      If Length(S) > N Then
      Begin
        S := Copy(S, 1, N);
        While (S <> '') And (S[Length(S)] <> ' ') Do Delete(S, Length(S), 1);
        S := Trim(S) + '...';
      End;
      DocIntro := S;
      Exit;
    End;
    TxEndBlock(P);
  End;
End;

Procedure BuildHome;
Var K : LongInt;
Begin
  AddHead('Cuisiner');
  AddImg(18, NL, X0, 4); AddImg(15, NL, X0 + 104, 4); AddImg(0, NL, X0 + 208, 4);
  ReserveRows(72);
  WBClear;
  WBAdd('Bienvenue dans Cuisiner, le livre de recettes d''OS2-Zero. Son contenu vient de la section Cuisine ' +
        'de gladir.com (www.gladir.com/CUISINE) : les repas de tous les jours, des recettes d'#130'taill'#130'es, ');
  WBAdd('la liste des ingr'#130'dients et des conseils pour les confitures, les gel'#130'es, les marinades et la ' +
        'cong'#130'lation. Cliquez sur un titre soulign'#130' pour ouvrir sa page.');
  WrapWB(K_TEXT, X0, TW, CLR_BLACK, 0, 0, 0, False);
  AddSub('Les bases');
  AddLink('Liste des recettes (21 repas)', A_NAV + P_MEALS * 1000);
  AddLink('Sauce '#133' spaghetti', A_NAV + P_SPAG * 1000);
  AddLink('Sauce aux champignons', A_NAV + P_CHAMP * 1000);
  AddSub('Ingr'#130'dients');
  For K := 0 To 5 Do AddLink(CatName(K) + ' (' + IStr(CatCount[K]) + ')', A_NAV + P_ING * 1000 + K);
  AddSub('Annexe');
  For K := 3 To 8 Do AddLink(AnnexName(K), A_NAV + P_DOC * 1000 + K);
  AddSub('Mes recettes');
  If MyN = 0 Then AddLink('Mes recettes (aucune pour l''instant)', A_NAV + P_MINE * 1000)
  Else AddLink('Mes recettes (' + IStr(MyN) + ')', A_NAV + P_MINE * 1000);
  AddSub('Outils');
  AddLink('Liste d'''#130'picerie', A_NAV + P_SHOP * 1000);
  AddLink('Convertisseur de mesures', A_NAV + P_CONV * 1000);
  AddLink('Minuterie', A_NAV + P_TIMER * 1000);
  AddBlank;
  AddNote('Section Cuisine de gladir.com, derni'#138're mise '#133' jour : Dimanche, le 2 novembre 2025.');
End;

Procedure BuildAnnex;
Var K : LongInt;
Begin
  AddHead('Annexe');
  AddPara('Conseils de cuisine de la section Cuisine de gladir.com : herbes, confitures, gel'#130'es, marinades ' +
          'et cong'#130'lation des aliments.');
  For K := 3 To 8 Do
  Begin
    AddBlank;
    AddLink(AnnexName(K), A_NAV + P_DOC * 1000 + K);
    WBClear; WBAdd(DocIntro(K, 150));
    WrapWB(K_NOTE, X0 + 14, TW - 2, CLR_DARKGRAY, 0, 0, 0, False);
  End;
End;

Procedure BuildTools;
Begin
  AddHead('Outils');
  AddBlank;
  AddLink('Liste d'''#130'picerie', A_NAV + P_SHOP * 1000);
  WBClear;
  WBAdd('Cochez des repas et des recettes : leurs ingr'#130'dients sont regroup'#130's dans une liste '#133' ' +
        'enregistrer en fichier texte.');
  WrapWB(K_NOTE, X0 + 14, TW - 2, CLR_DARKGRAY, 0, 0, 0, False);
  AddBlank;
  AddLink('Convertisseur de mesures', A_NAV + P_CONV * 1000);
  WBClear;
  WBAdd('Tasses, cuill'#138'res, millilitres, litres, onces, livres, grammes, kilogrammes et degr'#130's ' +
        'Fahrenheit ou Celsius.');
  WrapWB(K_NOTE, X0 + 14, TW - 2, CLR_DARKGRAY, 0, 0, 0, False);
  AddBlank;
  AddLink('Minuterie', A_NAV + P_TIMER * 1000);
  WBClear;
  WBAdd('Minuterie de cuisson avec alarme sonore ; elle continue de tourner pendant que vous consultez les ' +
        'autres pages.');
  WrapWB(K_NOTE, X0 + 14, TW - 2, CLR_DARKGRAY, 0, 0, 0, False);
End;

Procedure BuildMine;
Var K : LongInt; S : String;
Begin
  AddHead('Mes recettes');
  AddPara('Vos propres recettes : nom, cat'#130'gorie, portions, ingr'#130'dients et '#130'tapes de pr'#130'paration. ' +
          'Elles sont gard'#130'es dans le fichier ' + DatPath + '.');
  If MyErr <> '' Then
  Begin
    AddBlank;
    AddNote(MyErr);
  End;
  AddBlank;
  If MyN = 0 Then
    AddNote('Aucune recette pour l''instant : cliquez sur "Nouvelle recette..." (ou Fichier -> Nouvelle recette).')
  Else
    For K := 0 To MyN - 1 Do
    Begin
      S := MyVal(K, 'Categorie');
      If S <> '' Then S := MyName(K) + ' (' + S + ')' Else S := MyName(K);
      AddLink(S, A_NAV + P_MY * 1000 + K);
    End;
End;

Procedure BuildMy(K : LongInt);
Var N, J, Pn : LongInt; S, T : String; Ok : Boolean;
Begin
  If (K < 0) Or (K >= MyN) Then
  Begin
    AddHead('Recette introuvable');
    Exit;
  End;
  AddHead(MyName(K));
  S := MyVal(K, 'Categorie');
  If S <> '' Then AddLab('Cat'#130'gorie', S);
  S := MyVal(K, 'Portions');
  If S <> '' Then
  Begin
    T := ScaleQty(S, Mult2);
    If T <> S Then T := T + ' (' + MultName(Mult) + ')';
    AddLab('Portions', T);
  End;
  N := MyCount(K, 'Ingredient');
  AddSub('Ingr'#130'dients');
  If N = 0 Then AddNote('(aucun)');
  For J := 0 To N - 1 Do AddBullet(ScaleQty(Trim(MyGet(K, 'Ingredient', J, Ok)), Mult2));
  N := MyCount(K, 'Etape');
  AddSub('Pr'#130'paration');
  If N = 0 Then AddNote('(aucune '#130'tape)');
  For J := 0 To N - 1 Do
  Begin
    WBClear;
    WBAdd(IStr(J + 1) + '. ' + Trim(MyGet(K, 'Etape', J, Ok)));
    WrapWB(K_TEXT, X0 + 14, TW - 2, CLR_BLACK, 0, 0, 0, False);
    WBClear; WBAdd(Trim(MyGet(K, 'Etape', J, Ok)));
    Pn := CookMinutes;
    If Pn > 0 Then AddLink('Minuterie : ' + DurStr(Pn), A_TIMER + Pn);
  End;
End;

{ --- liste d'epicerie --- }

Function ShopName(K : LongInt) : String;
Var P, J : LongInt;
Begin
  ShopName := '';
  If K < 21 Then
  Begin
    { K-ieme bloc M du document des repas }
    P := DocOff[D_MEALS]; J := -1;
    While P < DocOff[D_MEALS + 1] Do
    Begin
      If TxC(P) = Ord('M') Then
      Begin
        Inc(J);
        If J = K Then
        Begin
          Inc(P);
          ShopName := TxStr(P);
          Exit;
        End;
      End;
      Inc(P);
      TxEndBlock(P);
    End;
  End
  Else If K = 21 Then ShopName := 'Sauce '#133' spaghetti'
  Else If K = 22 Then ShopName := 'Sauce aux champignons'
  Else ShopName := MyName(K - NSHOPFIX);
End;

{ cle de regroupement : sans accents ni casse, sans "s" ou "x" final }
Function ItemKey(S : String) : String;
Var R, W, T : String; K : LongInt;
Begin
  R := NormS(S) + ' ';
  T := ''; W := '';
  For K := 1 To Length(R) Do
    If R[K] = ' ' Then
    Begin
      If (Length(W) > 3) And ((W[Length(W)] = 's') Or (W[Length(W)] = 'x')) Then Delete(W, Length(W), 1);
      If W <> '' Then
      Begin
        If T <> '' Then T := T + ' ';
        T := T + W;
      End;
      W := '';
    End
    Else W := W + R[K];
  ItemKey := Copy(T, 1, 60);
End;

Procedure ShopAdd(S : String);
Var K, J : LongInt; Ky : String;
Begin
  S := Trim(S);
  While (S <> '') And (S[Length(S)] = '.') Do Delete(S, Length(S), 1);
  S := Trim(S);
  If S = '' Then Exit;
  Ky := ItemKey(S);
  If Ky = '' Then Exit;
  For K := 0 To NIt - 1 Do
    If ItKey[K] = Ky Then
    Begin
      Inc(ItCnt[K]);
      Exit;
    End;
  If NIt >= MAXIT Then Exit;
  { insertion en ordre alphabetique }
  J := NIt;
  While (J > 0) And (ItKey[J - 1] > Ky) Do
  Begin
    ItKey[J] := ItKey[J - 1]; ItTxt[J] := ItTxt[J - 1]; ItCnt[J] := ItCnt[J - 1];
    Dec(J);
  End;
  ItKey[J] := Ky; ItTxt[J] := Copy(CapFirst(S), 1, 100); ItCnt[J] := 1;
  Inc(NIt);
End;

{ ajouter les elements d'une composante de repas (separes par des virgules) }
Procedure ShopSplit(S : String);
Var K : LongInt; W : String;
Begin
  W := '';
  For K := 1 To Length(S) Do
    If S[K] = ',' Then
    Begin
      ShopAdd(W);
      W := '';
    End
    Else W := W + S[K];
  ShopAdd(W);
End;

Procedure BuildShopItems;
Var K, P, E, J, N, R : LongInt; S : String; Ok : Boolean;
Begin
  NIt := 0;
  { repas }
  P := DocOff[D_MEALS]; E := DocOff[D_MEALS + 1]; J := -1;
  While P < E Do
  Begin
    If TxC(P) = Ord('M') Then
    Begin
      Inc(J);
      If (J < 21) And (ShopSel[J] <> 0) Then
      Begin
        R := P + 1;
        S := TxStr(R);
        Dummy := Ord(TxNext(R));
        Inc(R);
        While TxNext(R) Do
        Begin
          If TxC(R) = 4 Then Inc(R, 2);
          S := TxStr(R);
          ShopSplit(S);
        End;
      End;
    End;
    Inc(P);
    TxEndBlock(P);
  End;
  { sauces : lignes d'ingredients (avec la quantite) }
  For K := 21 To 22 Do
    If ShopSel[K] <> 0 Then
    Begin
      If K = 21 Then J := D_SPAG Else J := D_CHAMP;
      P := DocOff[J]; E := DocOff[J + 1];
      While P < E Do
      Begin
        If TxC(P) = Ord('Q') Then
        Begin
          Inc(P);
          ShopAdd(TxStr(P));
        End
        Else Inc(P);
        TxEndBlock(P);
      End;
    End;
  { recettes personnelles }
  For K := 0 To MyN - 1 Do
    If ShopSel[NSHOPFIX + K] <> 0 Then
    Begin
      N := MyCount(K, 'Ingredient');
      For J := 0 To N - 1 Do ShopAdd(MyGet(K, 'Ingredient', J, Ok));
    End;
End;

Function ShopChosen : LongInt;
Var K, N : LongInt;
Begin
  N := 0;
  For K := 0 To NSHOPFIX + MyN - 1 Do
    If ShopSel[K] <> 0 Then Inc(N);
  ShopChosen := N;
End;

Procedure BuildShop;
Var K, N : LongInt;
Begin
  AddHead('Liste d'''#130'picerie');
  AddNote('Cochez les repas et les recettes '#133' pr'#130'parer : leurs ingr'#130'dients sont regroup'#130's plus bas.');
  AddSub('Repas');
  For K := 0 To 20 Do AddLine(K_CHECK, X0 + 16, CLR_BLACK, A_SHOP + K, 0, 0, ShopName(K));
  AddSub('Recettes');
  For K := 21 To 22 Do AddLine(K_CHECK, X0 + 16, CLR_BLACK, A_SHOP + K, 0, 0, ShopName(K));
  For K := 0 To MyN - 1 Do AddLine(K_CHECK, X0 + 16, CLR_BLACK, A_SHOP + NSHOPFIX + K, 0, 0, Cut(ShopName(NSHOPFIX + K), TW - 3));
  BuildShopItems;
  N := ShopChosen;
  AddSub('Liste d'''#130'picerie : ' + IStr(NIt) + ' article(s), ' + IStr(N) + ' recette(s)');
  If N = 0 Then AddNote('Aucune recette coch'#130'e.');
  For K := 0 To NIt - 1 Do
    If ItCnt[K] > 1 Then AddBullet(ItTxt[K] + ' (x' + IStr(ItCnt[K]) + ')')
    Else AddBullet(ItTxt[K]);
End;

{ --- convertisseur --- }

Function UnitName(U : LongInt) : String;
Begin
  Case U Of
    0 : UnitName := 'tasse';
    1 : UnitName := 'c. '#133' soupe';
    2 : UnitName := 'c. '#133' th'#130;
    3 : UnitName := 'millilitre (ml)';
    4 : UnitName := 'litre (l)';
    5 : UnitName := 'once liquide (oz)';
    6 : UnitName := 'once (oz)';
    7 : UnitName := 'livre (lb)';
    8 : UnitName := 'gramme (g)';
    9 : UnitName := 'kilogramme (kg)';
    10 : UnitName := 'degr'#130' Fahrenheit ('#248'F)';
  Else UnitName := 'degr'#130' Celsius ('#248'C)';
  End;
End;

Function UnitGroup(U : LongInt) : LongInt;
Begin
  If U <= 5 Then UnitGroup := 0 Else If U <= 9 Then UnitGroup := 1 Else UnitGroup := 2;
End;

{ valeur d'une unite dans l'unite de base (ml ou g) }
Function UnitBase(U : LongInt) : Double;
Begin
  Case U Of
    0 : UnitBase := 250.0;
    1 : UnitBase := 15.0;
    2 : UnitBase := 5.0;
    3 : UnitBase := 1.0;
    4 : UnitBase := 1000.0;
    5 : UnitBase := 29.5735;
    6 : UnitBase := 28.3495;
    7 : UnitBase := 453.592;
    8 : UnitBase := 1.0;
    9 : UnitBase := 1000.0;
  Else UnitBase := 1.0;
  End;
End;

{ nombre en francais : au plus 2 decimales, virgule, espace des milliers }
Function FmtNum(V : Double) : String;
Var Neg : Boolean; C, W, F : LongInt; S, R : String; K, N : LongInt;
Begin
  If (V > 1.0E9) Or (V < -1.0E9) Then
  Begin
    FmtNum := '(trop grand)';
    Exit;
  End;
  Neg := V < 0;
  If Neg Then V := -V;
  If V >= 1.0E7 Then
  Begin
    W := Trunc(V + 0.5); F := 0; C := W;
  End
  Else
  Begin
    C := Round(V * 100.0);
    W := C Div 100; F := C Mod 100;
  End;
  Str(W, S);
  R := ''; N := 0;
  For K := Length(S) DownTo 1 Do
  Begin
    If (N > 0) And (N Mod 3 = 0) Then R := ' ' + R;
    R := S[K] + R;
    Inc(N);
  End;
  If F <> 0 Then
  Begin
    If F Mod 10 = 0 Then R := R + ',' + IStr(F Div 10)
    Else R := R + ',' + Pad2(F);
  End;
  If Neg And (C <> 0) Then R := '-' + R;
  FmtNum := R;
End;

{ lire la quantite tapee : 1,5 ou 1.5 ou 3/4 ou 1 1/2 ou 1#171 }
Function ParseNum(S : String; Var V : Double) : Boolean;
Var K, I, A, B, Neg : LongInt; Ip, Fp, Fd : Double; Any : Boolean;
Begin
  ParseNum := False;
  S := Trim(S);
  If S = '' Then Exit;
  Neg := 0; I := 1;
  If S[1] = '-' Then
  Begin
    Neg := 1; I := 2;
  End;
  Ip := 0.0; Any := False; A := 0;
  While (I <= Length(S)) And (S[I] >= '0') And (S[I] <= '9') Do
  Begin
    If Ip < 1.0E9 Then Ip := Ip * 10.0 + (Ord(S[I]) - 48);
    A := A * 10 + Ord(S[I]) - 48;
    If A > 100000000 Then A := 100000000;
    Inc(I); Any := True;
  End;
  If (I <= Length(S)) And ((S[I] = ',') Or (S[I] = '.')) Then
  Begin
    Inc(I);
    Fp := 0.0; Fd := 1.0;
    While (I <= Length(S)) And (S[I] >= '0') And (S[I] <= '9') Do
    Begin
      If Fd < 1.0E8 Then
      Begin
        Fd := Fd * 10.0;
        Fp := Fp + (Ord(S[I]) - 48) / Fd;
      End;
      Inc(I); Any := True;
    End;
    Ip := Ip + Fp;
  End
  Else If (I <= Length(S)) And (S[I] = '/') And Any Then
  Begin
    { A/B }
    Inc(I); B := 0;
    While (I <= Length(S)) And (S[I] >= '0') And (S[I] <= '9') And (B < 100000) Do
    Begin
      B := B * 10 + Ord(S[I]) - 48;
      Inc(I);
    End;
    If B = 0 Then Exit;
    Ip := A / B;
  End
  Else If (I <= Length(S)) And (S[I] = ' ') And Any Then
  Begin
    { 1 1/2 }
    K := I + 1; A := 0;
    While (K <= Length(S)) And (S[K] >= '0') And (S[K] <= '9') And (A < 100000) Do
    Begin
      A := A * 10 + Ord(S[K]) - 48;
      Inc(K);
    End;
    If (K <= Length(S)) And (S[K] = '/') Then
    Begin
      Inc(K); B := 0;
      While (K <= Length(S)) And (S[K] >= '0') And (S[K] <= '9') And (B < 100000) Do
      Begin
        B := B * 10 + Ord(S[K]) - 48;
        Inc(K);
      End;
      If B = 0 Then Exit;
      Ip := Ip + A / B;
      I := K;
    End;
  End;
  If (I <= Length(S)) And ((S[I] = #171) Or (S[I] = #172) Or (S[I] = #243)) Then
  Begin
    If S[I] = #171 Then Ip := Ip + 0.5 Else If S[I] = #172 Then Ip := Ip + 0.25 Else Ip := Ip + 0.75;
    Inc(I); Any := True;
  End;
  If Not Any Then Exit;
  While (I <= Length(S)) And (S[I] = ' ') Do Inc(I);
  If I <= Length(S) Then Exit;
  If Neg <> 0 Then Ip := -Ip;
  V := Ip;
  ParseNum := True;
End;

Function ConvFrom(U : LongInt) : String;
Var V : Double;
Begin
  ConvFrom := '';
  If ConvOk = 0 Then Exit;
  If UnitGroup(U) <> UnitGroup(ConvUnit) Then Exit;
  If UnitGroup(U) = 2 Then
  Begin
    If U = ConvUnit Then V := ConvVal
    Else If U = 11 Then V := (ConvVal - 32.0) * 5.0 / 9.0
    Else V := ConvVal * 9.0 / 5.0 + 32.0;
  End
  Else V := ConvVal * UnitBase(ConvUnit) / UnitBase(U);
  ConvFrom := FmtNum(V);
End;

Function PadR(S : String; N : LongInt) : String;
Begin
  While Length(S) < N Do S := S + ' ';
  PadR := S;
End;

Procedure BuildConv;
Var U, F : LongInt; S : String;
Begin
  AddHead('Convertisseur de mesures');
  AddNote('Tapez une quantit'#130' (ex. 1,5 ou 3/4 ou 1 1/2), puis cliquez sur son unit'#130' : les '#130'quivalences ' +
          's''affichent en face des autres unit'#130's.');
  For U := 0 To NUNIT - 1 Do
  Begin
    If U = 0 Then AddSub('Volume')
    Else If U = 6 Then AddSub('Masse')
    Else If U = 10 Then AddSub('Temp'#130'rature');
    S := ConvFrom(U);
    AddLine(K_RADIO, X0 + 16, CLR_BLACK, A_UNIT + U, 0, 0, PadR(UnitName(U), 24) + S);
  End;
  AddSub('Rep'#138'res');
  AddBullet('Mesures m'#130'triques canadiennes : 1 tasse = 250 ml, 1 c. '#133' soupe = 15 ml, 1 c. '#133' th'#130' = 5 ml.');
  AddBullet('1 once liquide (am'#130'ricaine) = 29,57 ml ; 1 once = 28,35 g ; 1 livre = 453,6 g = 16 onces.');
  AddBullet('Temp'#130'ratures du four :');
  F := 250;
  While F <= 475 Do
  Begin
    S := '  ' + IStr(F) + ' '#248'F = ' + IStr(Round((F - 32) * 5 / 9)) + ' '#248'C';
    S := PadR(S, 20) + IStr(F + 25) + ' '#248'F = ' + IStr(Round((F + 25 - 32) * 5 / 9)) + ' '#248'C';
    AddLine(K_TEXT, X0 + 14, CLR_BLACK, 0, 0, 0, S);
    F := F + 50;
  End;
End;

{ --- minuterie --- }

Procedure BuildTimer;
Var K : LongInt;
Begin
  AddHead('Minuterie');
  { place des grands chiffres (dessines par PaintTimer) }
  For K := 1 To 6 Do AddLine(K_BLANK, 0, 0, 0, 0, 0, '');
  AddSub('Dur'#130'es courantes');
  AddLink('Oeuf '#133' la coque : 3 min', A_TIMER + 3);
  AddLink('Oeuf mollet : 6 min', A_TIMER + 6);
  AddLink('Oeuf dur : 10 min', A_TIMER + 10);
  AddLink('P'#131'tes (spaghetti) : 10 min', A_TIMER + 10);
  AddLink('Riz blanc : 18 min', A_TIMER + 18);
  AddLink('Patates bouillies : 20 min', A_TIMER + 20);
  AddLink('Riz brun : 45 min', A_TIMER + 45);
  AddLink('Sauce '#133' spaghetti : 2 h', A_TIMER + 120);
  AddBlank;
  AddNote('La minuterie continue de tourner quand vous consultez les autres pages : le temps restant est ' +
          'dans la barre d'''#130'tat. A z'#130'ro, une alarme sonore retentit.');
End;

{ --- page courante --- }

Procedure PageTitles;
Begin
  PSub := '';
  Case Page Of
    P_HOME : Begin PTitle := 'Accueil'; PSub := 'Les bases'; End;
    P_MEALS : Begin PTitle := 'Liste des recettes'; PSub := '21 repas'; End;
    P_SPAG : Begin PTitle := 'Sauce '#133' spaghetti'; PSub := 'Sauces'; End;
    P_CHAMP : Begin PTitle := 'Sauce aux champignons'; PSub := 'Sauces'; End;
    P_ING : Begin PTitle := CatName(IngCat); PSub := ''; End;
    P_ANNEX : PTitle := 'Annexe';
    P_DOC : Begin PTitle := AnnexName(PArg); PSub := 'Annexe'; End;
    P_MINE : PTitle := 'Mes recettes';
    P_MY : Begin PTitle := MyName(PArg); PSub := 'Mes recettes'; End;
    P_TOOLS : PTitle := 'Outils';
    P_SHOP : Begin PTitle := 'Liste d'''#130'picerie'; PSub := 'Outils'; End;
    P_CONV : Begin PTitle := 'Convertisseur'; PSub := 'Outils'; End;
    P_TIMER : Begin PTitle := 'Minuterie'; PSub := 'Outils'; End;
  End;
End;

Procedure BuildPage;
Begin
  ClearLines;
  PageTitles;
  Case Page Of
    P_HOME : BuildHome;
    P_MEALS : BuildDoc(D_MEALS);
    P_SPAG : BuildDoc(D_SPAG);
    P_CHAMP : BuildDoc(D_CHAMP);
    P_ANNEX : BuildAnnex;
    P_DOC : BuildDoc(PArg);
    P_MINE : BuildMine;
    P_MY : BuildMy(PArg);
    P_TOOLS : BuildTools;
    P_SHOP : BuildShop;
    P_CONV : BuildConv;
    P_TIMER : BuildTimer;
  End;
  If Top > MaxTop Then Top := MaxTop;
  If Top < 0 Then Top := 0;
End;

{ ==================================================================== }
{ Ingredients                                                           }
{ ==================================================================== }

Procedure InitIngredients;
Var K, P, M, J : LongInt;
Begin
  For J := 0 To 5 Do CatCount[J] := 0;
  CatCount[0] := NING;
  For K := 0 To NING - 1 Do
  Begin
    { masque des categories : dernier champ (64 + bits) }
    P := IngOff[K + 1] - 2;
    M := TxC(P) - 64;
    If (M < 0) Or (M > 31) Then M := 0;
    IngMask[K] := M;
    For J := 0 To 4 Do
      If Bit(M, J) Then Inc(CatCount[J + 1]);
  End;
End;

{ noms de l'ingredient K : francais, anglais, espagnol, latin }
Procedure IngNames(K : LongInt; Var Fr, En, Es, La : String);
Var P : LongInt;
Begin
  P := IngOff[K];
  Fr := TxStr(P); Dummy := Ord(TxNext(P));
  En := TxStr(P); Dummy := Ord(TxNext(P));
  Es := TxStr(P); Dummy := Ord(TxNext(P));
  La := TxStr(P);
End;

{ description de l'ingredient K dans WB }
Procedure IngDesc(K : LongInt);
Var P, J : LongInt;
Begin
  P := IngOff[K];
  For J := 1 To 4 Do
  Begin
    While (TxC(P) <> 2) And (TxC(P) <> 1) Do Inc(P);
    Dummy := Ord(TxNext(P));
  End;
  WBClear;
  WBField(P);
End;

Function Contains(Hay, Needle : String) : Boolean;
Begin
  Contains := (Needle = '') Or (Pos(Needle, Hay) > 0);
End;

{ filtrer : categorie IngCat et recherche IngQuery }
Procedure FilterIng;
Var K, Old : LongInt; Q, Fr, En, Es, La : String;
Begin
  If (IngCur >= 0) And (IngCur < IngN) Then Old := IngList[IngCur] Else Old := -1;
  Q := NormS(IngQuery);
  IngN := 0;
  For K := 0 To NING - 1 Do
    If (IngCat = 0) Or Bit(IngMask[K], IngCat - 1) Then
    Begin
      If Q <> '' Then
      Begin
        IngNames(K, Fr, En, Es, La);
        If Not (Contains(NormS(Fr), Q) Or Contains(NormS(En), Q) Or Contains(NormS(Es), Q) Or
                Contains(NormS(La), Q)) Then Continue;
      End;
      IngList[IngN] := K;
      Inc(IngN);
    End;
  IngCur := 0;
  For K := 0 To IngN - 1 Do
    If IngList[K] = Old Then IngCur := K;
  If IngN = 0 Then IngCur := -1;
  IngTop := MaxI(0, MinI(IngTop, IngN - IngRows));
  If IngCur >= 0 Then
  Begin
    If IngCur < IngTop Then IngTop := IngCur;
    If IngCur >= IngTop + IngRows Then IngTop := IngCur - IngRows + 1;
  End;
  If Old = -1 Then IngTop := 0;
End;

Function CatList(M : LongInt) : String;
Var J : LongInt; S : String;
Begin
  S := '';
  For J := 0 To 4 Do
    If Bit(M, J) Then
    Begin
      If S <> '' Then S := S + ' ; ';
      S := S + CatName(J + 1);
    End;
  If S = '' Then S := '(aucune)';
  CatList := S;
End;

{ ==================================================================== }
{ Dessin                                                                }
{ ==================================================================== }

Var
  UpdT, UpdB, UpdL, UpdR : LongInt;    { zone a mettre a jour (depuis le haut) }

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

{ la zone (Yt1..Yt2) touche-t-elle la zone a mettre a jour ? }
Function NeedY(Yt1, Yt2 : LongInt) : Boolean;
Begin
  NeedY := (Yt2 > UpdT) And (Yt1 < UpdB);
End;

Function NeedXY(X1, Yt1, X2, Yt2 : LongInt) : Boolean;
Begin
  NeedXY := (Yt2 > UpdT) And (Yt1 < UpdB) And (X2 > UpdL) And (X1 < UpdR);
End;

{ --- icones 16 x 16 des sections --- }
Procedure DrawIcon(S, X, Y : LongInt);
Var K : LongInt;
Begin
  Case S Of
    0 :
      Begin
        { livre de recettes : couverture rouge, pages blanches }
        Fill(X + 2, Y + 1, X + 14, Y + 15, CLR_DARKRED);
        Fill(X + 4, Y + 2, X + 14, Y + 13, CLR_WHITE);
        Box(X + 2, Y + 1, X + 14, Y + 15, CLR_BLACK);
        GLn(X + 4, Y + 1, X + 4, Y + 15, CLR_BLACK);
        GLn(X + 6, Y + 5, X + 12, Y + 5, CLR_DARKGRAY);
        GLn(X + 6, Y + 8, X + 12, Y + 8, CLR_DARKGRAY);
        GLn(X + 6, Y + 11, X + 11, Y + 11, CLR_DARKGRAY);
      End;
    1 :
      Begin
        { carotte et ses fanes }
        For K := 0 To 8 Do Fill(X + 3 + K, Y + 6 + K Div 2 - K Div 3, X + 8 + K Div 2, Y + 8 + K Div 2, CLR_BROWN);
        Fill(X + 4, Y + 6, X + 9, Y + 9, CLR_BROWN);
        Fill(X + 5, Y + 9, X + 9, Y + 12, CLR_BROWN);
        Fill(X + 6, Y + 12, X + 8, Y + 15, CLR_BROWN);
        Fill(X + 3, Y + 1, X + 5, Y + 6, CLR_DARKGREEN);
        Fill(X + 6, Y + 0, X + 8, Y + 6, CLR_GREEN);
        Fill(X + 9, Y + 2, X + 11, Y + 6, CLR_DARKGREEN);
      End;
    2 :
      Begin
        { page de conseils }
        Fill(X + 3, Y + 1, X + 13, Y + 15, CLR_WHITE);
        Box(X + 3, Y + 1, X + 13, Y + 15, CLR_BLACK);
        GLn(X + 10, Y + 1, X + 13, Y + 4, CLR_BLACK);
        For K := 0 To 3 Do GLn(X + 5, Y + 5 + K * 2, X + 11, Y + 5 + K * 2, CLR_DARKBLUE);
      End;
    3 :
      Begin
        { fiche de recette personnelle }
        Fill(X + 1, Y + 3, X + 15, Y + 14, CLR_YELLOW);
        Box(X + 1, Y + 3, X + 15, Y + 14, CLR_BLACK);
        GLn(X + 1, Y + 6, X + 15, Y + 6, CLR_RED);
        For K := 0 To 2 Do GLn(X + 3, Y + 8 + K * 2, X + 13, Y + 8 + K * 2, CLR_DARKBLUE);
      End;
  Else
    Begin
      { minuterie de cuisine }
      Fill(X + 3, Y + 3, X + 13, Y + 15, CLR_RED);
      Fill(X + 5, Y + 5, X + 11, Y + 13, CLR_WHITE);
      Box(X + 3, Y + 3, X + 13, Y + 15, CLR_BLACK);
      Fill(X + 6, Y + 1, X + 10, Y + 3, CLR_BLACK);
      GLn(X + 8, Y + 9, X + 8, Y + 6, CLR_BLACK);
      GLn(X + 8, Y + 9, X + 10, Y + 9, CLR_BLACK);
    End;
  End;
End;

{ section d'une page }
Function PageSec(Pg : LongInt) : LongInt;
Begin
  Case Pg Of
    P_HOME, P_MEALS, P_SPAG, P_CHAMP : PageSec := 0;
    P_ING : PageSec := 1;
    P_ANNEX, P_DOC : PageSec := 2;
    P_MINE, P_MY : PageSec := 3;
  Else PageSec := 4;
  End;
End;

{ --- arbre du sommaire --- }

Procedure AddRow(K, S, Pg, A : LongInt; T : String);
Begin
  If NR >= MAXR Then Exit;
  RKind[NR] := K; RSec[NR] := S; RPage[NR] := Pg; RArg[NR] := A; RTxt[NR] := Copy(T, 1, 40);
  Inc(NR);
End;

Procedure BuildTree;
Var S, K : LongInt;
Begin
  NR := 0;
  For S := 0 To 4 Do
  Begin
    AddRow(0, S, SecPage(S), 0, SecName(S));
    If SecOpen[S] <> 0 Then
      Case S Of
        0 :
          Begin
            AddRow(1, S, P_MEALS, 0, 'Liste des recettes');
            AddRow(1, S, P_SPAG, 0, 'Sauce '#133' spaghetti');
            AddRow(1, S, P_CHAMP, 0, 'Sauce aux champignons');
          End;
        1 : For K := 1 To 5 Do AddRow(1, S, P_ING, K, CatShort(K));
        2 : For K := 3 To 8 Do AddRow(1, S, P_DOC, K, AnnexShort(K));
        3 : For K := 0 To MyN - 1 Do AddRow(1, S, P_MY, K, MyName(K));
        4 :
          Begin
            AddRow(1, S, P_SHOP, 0, 'Liste d'''#130'picerie');
            AddRow(1, S, P_CONV, 0, 'Convertisseur');
            AddRow(1, S, P_TIMER, 0, 'Minuterie');
          End;
      End;
  End;
  TreeTop := MaxI(0, MinI(TreeTop, NR - TreeVis));
End;

Function RowSelected(R : LongInt) : Boolean;
Begin
  If RPage[R] <> Page Then RowSelected := False
  Else If (Page = P_ING) Then RowSelected := RArg[R] = IngCat
  Else If (Page = P_DOC) Or (Page = P_MY) Then RowSelected := RArg[R] = PArg
  Else RowSelected := True;
End;

{ fleche de barre de defilement (Dir -1 haut, 1 bas) }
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
  If Tot <= Vis Then
  Begin
    GLn(X1, T1, X1, T2 - 1, CLR_DARKGRAY);
    Exit;
  End;
  Arrow(X1, T1, -1);
  Arrow(X1, T2 - SBW, 1);
  TH := (T2 - SBW) - (T1 + SBW);
  Fill(X1, T1 + SBW, X1 + SBW, T2 - SBW, CLR_WHITE);
  GLn(X1, T1 + SBW, X1, T2 - SBW - 1, CLR_DARKGRAY);
  ThH := MaxI(10, TH * Vis Div MaxI(1, Tot));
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

Procedure PaintTree;
Var R, Yt, Fg, Bg, X, Xr, Vis : LongInt; Sel : Boolean;
Begin
  Bevel(6, 6, ListX2, CYt2, False);
  Fill(8, 8, ListX2, CYt2, CLR_WHITE);
  Vis := TreeVis;
  If NR > Vis Then Xr := ListX2 - 2 - SBW Else Xr := ListX2 - 1;
  For R := TreeTop To MinI(NR - 1, TreeTop + Vis - 1) Do
  Begin
    Yt := 10 + (R - TreeTop) * ROWH;
    Sel := RowSelected(R);
    If RKind[R] = 0 Then
    Begin
      { case + ou - }
      Fill(10, Yt + 4, 19, Yt + 13, CLR_WHITE);
      Box(10, Yt + 4, 18, Yt + 12, CLR_DARKGRAY);
      GLn(12, Yt + 8, 16, Yt + 8, CLR_BLACK);
      If SecOpen[RSec[R]] = 0 Then GLn(14, Yt + 6, 14, Yt + 10, CLR_BLACK);
      DrawIcon(RSec[R], 22, Yt);
      X := 42;
    End
    Else
    Begin
      { trait de l'arbre }
      GLn(14, Yt, 14, Yt + 8, CLR_DARKGRAY);
      If (R + 1 < NR) And (RKind[R + 1] = 1) Then GLn(14, Yt + 8, 14, Yt + ROWH, CLR_DARKGRAY);
      GLn(14, Yt + 8, 22, Yt + 8, CLR_DARKGRAY);
      X := 26;
    End;
    If Sel Then
    Begin
      Fill(X - 2, Yt, MinI(Xr, X + Length(Cut(RTxt[R], (Xr - X) Div 8)) * 8 + 2), Yt + ROWH, CLR_DARKBLUE);
      Fg := CLR_WHITE; Bg := CLR_DARKBLUE;
    End
    Else
    Begin
      Fg := CLR_BLACK; Bg := CLR_WHITE;
      If RKind[R] = 0 Then Fg := CLR_DARKBLUE;
    End;
    TextT(X, Yt, Cut(RTxt[R], (Xr - X) Div 8), Fg, Bg);
  End;
  If NR > Vis Then PaintSB(ListX2 - 1 - SBW, 8, CYt2 - 1, NR, Vis, TreeTop);
End;

Procedure PaintHeader;
Var X1, X2, Room, Yt : LongInt; S : String;
Begin
  X1 := BoxX1; X2 := CW - 6;
  Fill(X1, 6, X2, 6 + HDRH, CLR_PALEGRAY);
  Bevel(X1, 6, X2, 6 + HDRH, True);
  Yt := 6 + (HDRH - 16) Div 2;
  DrawIcon(PageSec(Page), X1 + 6, Yt);
  Room := (X2 - 8 - (X1 + 28)) Div 8;
  S := Cut(PTitle, Room);
  TextT(X1 + 28, Yt, S, CLR_DARKBLUE, CLR_PALEGRAY);
  Room := (X2 - 8 - (X1 + 28 + Length(S) * 8 + 16)) Div 8;
  If (PSub <> '') And (Room > 4) Then
    TextT(X1 + 28 + Length(S) * 8 + 16, Yt, Cut(PSub, Room), CLR_DARKGRAY, CLR_PALEGRAY);
End;

{ --- bande d'outils --- }

Function TogX(K : LongInt) : LongInt;
Begin
  TogX := BoxX1 + 8 + 11 * 8 + 4 + K * 30;
End;

Procedure PaintStrip;
Var X1, X2, Yt, K, Fg : LongInt; S : String;
Begin
  If Not HasStrip Then Exit;
  X1 := BoxX1; X2 := CW - 6;
  Yt := StripYt;
  Fill(X1, Yt, X2, Yt + STRIPH, CLR_PALEGRAY);
  Bevel(X1, Yt, X2, Yt + STRIPH, True);
  Case Page Of
    P_ING :
      Begin
        TextT(X1 + 8, Yt + 7, 'Rechercher :', CLR_BLACK, CLR_PALEGRAY);
        S := IStr(IngN) + ' / ' + IStr(CatCount[IngCat]);
        TextT(X2 - 8 - Length(S) * 8, Yt + 7, S, CLR_DARKGRAY, CLR_PALEGRAY);
      End;
    P_CONV : TextT(X1 + 8, Yt + 7, 'Quantit'#130' :', CLR_BLACK, CLR_PALEGRAY);
    P_SPAG, P_CHAMP, P_MY :
      Begin
        TextT(X1 + 8, Yt + 7, 'Quantit'#130's :', CLR_BLACK, CLR_PALEGRAY);
        For K := 0 To 4 Do
        Begin
          S := MultName(K);
          Fill(TogX(K), Yt + 4, TogX(K) + 28, Yt + 26, CLR_PALEGRAY);
          Bevel(TogX(K), Yt + 4, TogX(K) + 27, Yt + 25, K <> Mult);
          If K = Mult Then Fg := CLR_DARKBLUE Else Fg := CLR_BLACK;
          TextT(TogX(K) + 14 - Length(S) * 4 + Ord(K = Mult), Yt + 7 + Ord(K = Mult), S, Fg, CLR_PALEGRAY);
        End;
      End;
    P_MINE :
      TextT(X1 + 8 + 172, Yt + 7, Cut(DatPath, (X2 - X1 - 188) Div 8), CLR_DARKGRAY, CLR_PALEGRAY);
  End;
End;

{ --- grands chiffres de la minuterie --- }

Procedure Seg7(X, Y, D, C, Off : LongInt);
Const DW = 26; DH = 50; T = 5;
Var M, Cl : LongInt;
Begin
  Case D Of
    0 : M := $3F; 1 : M := $06; 2 : M := $5B; 3 : M := $4F; 4 : M := $66;
    5 : M := $6D; 6 : M := $7D; 7 : M := $07; 8 : M := $7F; 9 : M := $6F;
  Else M := 0;
  End;
  If Bit(M, 0) Then Cl := C Else Cl := Off;
  Fill(X + T, Y, X + DW - T, Y + T, Cl);
  If Bit(M, 1) Then Cl := C Else Cl := Off;
  Fill(X + DW - T, Y + T, X + DW, Y + DH Div 2, Cl);
  If Bit(M, 2) Then Cl := C Else Cl := Off;
  Fill(X + DW - T, Y + DH Div 2, X + DW, Y + DH - T, Cl);
  If Bit(M, 3) Then Cl := C Else Cl := Off;
  Fill(X + T, Y + DH - T, X + DW - T, Y + DH, Cl);
  If Bit(M, 4) Then Cl := C Else Cl := Off;
  Fill(X, Y + DH Div 2, X + T, Y + DH - T, Cl);
  If Bit(M, 5) Then Cl := C Else Cl := Off;
  Fill(X, Y + T, X + T, Y + DH Div 2, Cl);
  If Bit(M, 6) Then Cl := C Else Cl := Off;
  Fill(X + T, Y + DH Div 2 - 2, X + DW - T, Y + DH Div 2 + 3, Cl);
End;

Function TimerText(S : LongInt) : String;
Begin
  If S >= 3600 Then TimerText := IStr(S Div 3600) + ':' + Pad2((S Div 60) Mod 60) + ':' + Pad2(S Mod 60)
  Else TimerText := Pad2(S Div 60) + ':' + Pad2(S Mod 60);
End;

{ position de l'affichage de la minuterie (haut) ; faux s'il est cache }
Function TimerYt(Var Yt : LongInt) : Boolean;
Begin
  Yt := CYt1 + 4 + (1 - Top) * ROWH + 6;
  TimerYt := (Page = P_TIMER) And (Yt >= CYt1 + 2) And (Yt + 84 <= CYt2);
End;

Procedure PaintTimer;
Var Yt, X, K, W, C, Off : LongInt; S, St : String;
Begin
  If Not TimerYt(Yt) Then Exit;
  S := TimerText(TmLeft);
  W := 0;
  For K := 1 To Length(S) Do
    If S[K] = ':' Then W := W + 14 Else W := W + 34;
  X := X0 + MaxI(0, (SbX1 - 6 - X0 - W) Div 2);
  Fill(X - 12, Yt, X + W + 6, Yt + 66, CLR_WHITE);
  Box(X - 12, Yt, X + W + 6, Yt + 66, CLR_DARKGRAY);
  If TmAlarm > 0 Then C := CLR_RED
  Else If TmRun <> 0 Then C := CLR_DARKGREEN
  Else C := CLR_BLACK;
  Off := CLR_WHITE;
  For K := 1 To Length(S) Do
    If S[K] = ':' Then
    Begin
      Fill(X + 4, Yt + 20, X + 9, Yt + 25, C);
      Fill(X + 4, Yt + 40, X + 9, Yt + 45, C);
      X := X + 14;
    End
    Else
    Begin
      Seg7(X, Yt + 8, Ord(S[K]) - 48, C, Off);
      X := X + 34;
    End;
  If (TmAlarm > 0) Or (TmDone <> 0) Then St := 'Termin'#130' !'
  Else If TmRun <> 0 Then St := 'En marche'
  Else If TmLeft > 0 Then St := 'Arr'#136't'#130'e'
  Else St := 'Choisissez une dur'#130'e';
  Fill(X0, Yt + 68, SbX1 - 6, Yt + 86, CLR_WHITE);
  TextT(X0 + MaxI(0, (SbX1 - 6 - X0 - Length(St) * 8) Div 2), Yt + 69, St, C, CLR_WHITE);
End;

{ --- contenu de la page --- }

Procedure PaintLine(I, Yt : LongInt);
Var X, N, Fg, Wc : LongInt; S, A : String;
Begin
  X := LX[I];
  S := LTxt[I];
  Wc := MaxI(1, (SbX1 - 4 - X) Div 8);
  Case LKind[I] Of
    K_HEAD :
      Begin
        TextT(X, Yt, Cut(S, Wc), CLR_DARKBLUE, CLR_WHITE);
        If (I + 1 >= NL) Or (LKind[I + 1] <> K_HEAD) Then GLn(X0 - 2, Yt + 15, SbX1 - 6, Yt + 15, CLR_DARKGRAY);
      End;
    K_SUB : TextT(X, Yt, Cut(S, Wc), CLR_DARKBLUE, CLR_WHITE);
    K_LINK :
      Begin
        If LBul[I] <> 0 Then Fill(X - 10, Yt + 6, X - 5, Yt + 11, CLR_BLUE);
        S := Cut(S, Wc);
        TextT(X, Yt, S, CLR_BLUE, CLR_WHITE);
        GLn(X, Yt + 14, X + Length(S) * 8 - 1, Yt + 14, CLR_BLUE);
      End;
    K_NOTE, K_DATE : TextT(X, Yt, Cut(S, Wc), CLR_DARKGRAY, CLR_WHITE);
    K_RULE : GLn(X0, Yt + 8, SbX1 - 8, Yt + 8, CLR_PALEGRAY);
    K_CHECK :
      Begin
        Fill(X - 15, Yt + 3, X - 4, Yt + 14, CLR_WHITE);
        Box(X - 15, Yt + 3, X - 5, Yt + 13, CLR_BLACK);
        If ShopSel[LArg[I] - A_SHOP] <> 0 Then
        Begin
          GLn(X - 13, Yt + 8, X - 11, Yt + 11, CLR_DARKGREEN);
          GLn(X - 13, Yt + 7, X - 11, Yt + 10, CLR_DARKGREEN);
          GLn(X - 11, Yt + 11, X - 6, Yt + 4, CLR_DARKGREEN);
          GLn(X - 11, Yt + 10, X - 7, Yt + 4, CLR_DARKGREEN);
        End;
        TextT(X, Yt, Cut(S, Wc), CLR_BLACK, CLR_WHITE);
      End;
    K_RADIO :
      Begin
        { cercle (octogone) }
        GLn(X - 12, Yt + 3, X - 8, Yt + 3, CLR_DARKGRAY);
        GLn(X - 8, Yt + 3, X - 5, Yt + 6, CLR_DARKGRAY);
        GLn(X - 5, Yt + 6, X - 5, Yt + 10, CLR_WHITE);
        GLn(X - 5, Yt + 10, X - 8, Yt + 13, CLR_WHITE);
        GLn(X - 8, Yt + 13, X - 12, Yt + 13, CLR_WHITE);
        GLn(X - 12, Yt + 13, X - 15, Yt + 10, CLR_DARKGRAY);
        GLn(X - 15, Yt + 10, X - 15, Yt + 6, CLR_DARKGRAY);
        GLn(X - 15, Yt + 6, X - 12, Yt + 3, CLR_DARKGRAY);
        If ConvUnit = LArg[I] - A_UNIT Then Fill(X - 12, Yt + 6, X - 7, Yt + 11, CLR_BLACK);
        If UnitGroup(LArg[I] - A_UNIT) = UnitGroup(ConvUnit) Then Fg := CLR_BLACK Else Fg := CLR_DARKGRAY;
        N := MinI(24, Length(S));
        TextT(X, Yt, Copy(S, 1, N), Fg, CLR_WHITE);
        If Length(S) > N Then TextT(X + N * 8, Yt, Cut(Copy(S, N + 1, 100), Wc - N), CLR_DARKBLUE, CLR_WHITE);
      End;
    K_TEXT :
      Begin
        If LBul[I] = 1 Then Fill(X - 10, Yt + 6, X - 5, Yt + 11, CLR_BLACK)
        Else If LBul[I] = 2 Then Fill(X - 11, Yt + 5, X - 4, Yt + 12, CLR_DARKBLUE);
        S := Cut(S, Wc);
        N := MinI(LLab[I], Length(S));
        If N > 0 Then
        Begin
          A := Copy(S, 1, N);
          TextT(X, Yt, A, CLR_DARKGRAY, CLR_WHITE);
          TextT(X + N * 8, Yt, Copy(S, N + 1, 255), LClr[I], CLR_WHITE);
        End
        Else TextT(X, Yt, S, LClr[I], CLR_WHITE);
      End;
  End;
End;

Procedure PaintIng;
Forward;

Procedure PaintContent;
Var X1, X2, R, I, Yt, K, Iy, T1, T2 : LongInt;
Begin
  X1 := BoxX1; X2 := CW - 6;
  Bevel(X1, CYt1, X2, CYt2, False);
  Fill(X1 + 2, CYt1 + 2, X2, CYt2, CLR_WHITE);
  If Page = P_ING Then
  Begin
    PaintIng;
    Exit;
  End;
  If Top > MaxTop Then Top := MaxTop;
  If Top < 0 Then Top := 0;
  For R := 0 To VisRows - 1 Do
  Begin
    I := Top + R;
    If I >= NL Then Break;
    Yt := CYt1 + 4 + R * ROWH;
    If NeedY(Yt, Yt + ROWH) Then PaintLine(I, Yt);
  End;
  { images }
  T1 := CYt1 + 2; T2 := CYt2 - 1;
  For K := 0 To NPl - 1 Do
  Begin
    Iy := CYt1 + 4 + (PlLine[K] - Top) * ROWH + PlDy[K];
    If (Iy < T2) And (Iy + ImgH[PlImg[K]] > T1) And NeedY(Iy, Iy + ImgH[PlImg[K]]) Then
      DrawImg(PlImg[K], PlX[K], Iy, T1, T2);
  End;
  If Page = P_TIMER Then PaintTimer;
  PaintSB(SbX1, CYt1 + 2, CYt2 - 1, NL, VisRows, Top);
End;

{ liste des ingredients (haut) et fiche (bas) }
Procedure PaintIng;
Var R, I, K, Yt, Fy, Fg, Bg, Wc, N, Lw : LongInt; Fr, En, Es, La, S : String;
Begin
  Wc := MaxI(10, (SbX1 - 6 - X0) Div 8);
  N := IngRows;
  For R := 0 To N - 1 Do
  Begin
    I := IngTop + R;
    If I >= IngN Then Break;
    Yt := CYt1 + 4 + R * ROWH;
    If Not NeedY(Yt, Yt + ROWH) Then Continue;
    K := IngList[I];
    IngNames(K, Fr, En, Es, La);
    If I = IngCur Then
    Begin
      Fill(X0 - 4, Yt, SbX1 - 4, Yt + ROWH, CLR_DARKBLUE);
      Fg := CLR_WHITE; Bg := CLR_DARKBLUE;
    End
    Else
    Begin
      Fg := CLR_BLACK; Bg := CLR_WHITE;
    End;
    Lw := MinI(26, Wc Div 2 + 4);
    TextT(X0, Yt, Cut(Fr, Lw - 1), Fg, Bg);
    If I = IngCur Then TextT(X0 + Lw * 8, Yt, Cut(En, Wc - Lw), CLR_WHITE, Bg)
    Else TextT(X0 + Lw * 8, Yt, Cut(En, Wc - Lw), CLR_DARKGRAY, Bg);
  End;
  If IngN = 0 Then TextT(X0, CYt1 + 4, Cut('Aucun ingr'#130'dient ne correspond '#133' la recherche.', Wc), CLR_DARKGRAY, CLR_WHITE);
  PaintSB(SbX1, CYt1 + 2, CYt1 + 4 + N * ROWH, IngN, N, IngTop);
  { fiche }
  Fy := CYt1 + 4 + N * ROWH + 4;
  Fill(BoxX1 + 2, Fy, CW - 6, CYt2, CLR_PALEGRAY);
  GLn(BoxX1 + 2, Fy, CW - 7, Fy, CLR_DARKGRAY);
  GLn(BoxX1 + 2, Fy + 1, CW - 7, Fy + 1, CLR_WHITE);
  If (IngCur < 0) Or (IngCur >= IngN) Then Exit;
  If Not NeedY(Fy, CYt2) Then Exit;
  K := IngList[IngCur];
  IngNames(K, Fr, En, Es, La);
  Wc := MaxI(10, (CW - 14 - X0) Div 8);
  Yt := Fy + 4;
  TextT(X0, Yt, Cut(Fr, Wc), CLR_DARKBLUE, CLR_PALEGRAY);
  S := Cut(CatList(IngMask[K]), Wc - Length(Fr) - 3);
  If Length(Fr) + 3 < Wc Then TextT(CW - 14 - Length(S) * 8, Yt, S, CLR_DARKGRAY, CLR_PALEGRAY);
  Yt := Yt + ROWH;
  TextT(X0, Yt, 'Anglais :', CLR_DARKGRAY, CLR_PALEGRAY);
  TextT(X0 + 11 * 8, Yt, Cut(En, Wc - 11), CLR_BLACK, CLR_PALEGRAY);
  Yt := Yt + ROWH;
  TextT(X0, Yt, 'Espagnol :', CLR_DARKGRAY, CLR_PALEGRAY);
  TextT(X0 + 11 * 8, Yt, Cut(Es, Wc - 11), CLR_BLACK, CLR_PALEGRAY);
  Yt := Yt + ROWH;
  TextT(X0, Yt, 'Latin :', CLR_DARKGRAY, CLR_PALEGRAY);
  TextT(X0 + 11 * 8, Yt, Cut(La, Wc - 11), CLR_BLACK, CLR_PALEGRAY);
  Yt := Yt + ROWH;
  IngDesc(K);
  NFL := 0;
  WrapWB(K_TEXT, 0, Wc, 0, 0, 0, 0, True);
  For R := 0 To NFL - 1 Do
    If Yt + R * ROWH + ROWH <= CYt2 Then TextT(X0, Yt + R * ROWH, FL[R], CLR_BLACK, CLR_PALEGRAY);
End;

Procedure Panel(X1, X2 : LongInt; S : String);
Var Yt : LongInt;
Begin
  Yt := CH - STATH;
  Fill(X1 + 2, Yt + 2, X2, CH - 3, CLR_PALEGRAY);
  Bevel(X1, Yt, X2, CH - 3, False);
  TextT(X1 + 5, Yt + 2, Cut(S, (X2 - X1 - 8) Div 8), CLR_BLACK, CLR_PALEGRAY);
End;

Function StatusLeft : String;
Var S : String;
Begin
  Case Page Of
    P_ING : S := IStr(IngN) + ' ingr'#130'dient(s)';
    P_MEALS : S := '21 repas';
    P_MINE : S := IStr(MyN) + ' recette(s)';
    P_SHOP : S := IStr(NIt) + ' article(s)';
    P_SPAG, P_CHAMP, P_MY : S := 'Quantit'#130's ' + MultName(Mult);
  Else S := 'Cuisiner';
  End;
  StatusLeft := S;
End;

Function StatusTimer : String;
Begin
  If (TmAlarm > 0) Or (TmDone <> 0) Then StatusTimer := 'Minuterie : termin'#130' !'
  Else If TmRun <> 0 Then StatusTimer := 'Minuterie : ' + TimerText(TmLeft)
  Else If TmLeft > 0 Then StatusTimer := 'Minuterie : ' + TimerText(TmLeft) + ' (pause)'
  Else StatusTimer := 'Minuterie arr'#136't'#130'e';
End;

Procedure PaintStatus;
Var A, B : LongInt; S : String;
Begin
  A := 6 + (CW - 12) * 30 Div 100;
  B := 6 + (CW - 12) * 64 Div 100;
  Panel(6, A - 2, StatusLeft);
  Panel(A + 2, B - 2, StatusTimer);
  If Page = P_ING Then
    S := 'Ingr'#130'dient ' + IStr(IngCur + 1) + ' / ' + IStr(IngN)
  Else
    S := 'Lignes ' + IStr(MinI(NL, Top + 1)) + '-' + IStr(MinI(NL, Top + VisRows)) + ' / ' + IStr(NL);
  Panel(B + 2, CW - 7, S);
End;

Procedure PaintAll(H : LongInt);
Var Rc, Up : Array[0..3] Of LongInt;
Begin
  Hps := WinBeginPaint(H, 0, LongInt(@Up));
  If Hps = 0 Then Exit;
  Dummy := WinQueryWindowRect(H, LongInt(@Rc));
  CW := Rc[2]; CH := Rc[3];
  UpdL := Up[0]; UpdR := Up[2]; UpdT := CH - Up[3]; UpdB := CH - Up[1];
  If (UpdR <= UpdL) Or (UpdB <= UpdT) Then
  Begin
    UpdL := 0; UpdR := CW; UpdT := 0; UpdB := CH;
  End;
  { fonds gris (bords, entre les zones) }
  If NeedXY(0, 0, CW, 6) Then Fill(0, 0, CW, 6, CLR_PALEGRAY);
  If NeedXY(0, 0, 6, CH) Then Fill(0, 0, 6, CH, CLR_PALEGRAY);
  If NeedXY(ListX2, 0, BoxX1, CH) Then Fill(ListX2 + 1, 0, BoxX1, CH, CLR_PALEGRAY);
  If NeedXY(CW - 6, 0, CW, CH) Then Fill(CW - 5, 0, CW, CH, CLR_PALEGRAY);
  If NeedXY(BoxX1, 6 + HDRH, CW, CYt1) Then Fill(BoxX1, 6 + HDRH + 1, CW, CYt1, CLR_PALEGRAY);
  If NeedXY(0, CYt2, CW, CH) Then Fill(0, CYt2 + 1, CW, CH - STATH, CLR_PALEGRAY);
  If NeedXY(0, 0, ListX2 + 1, CYt2 + 1) Then PaintTree;
  If NeedXY(BoxX1, 0, CW, 6 + HDRH + 1) Then PaintHeader;
  If HasStrip And NeedXY(BoxX1, StripYt, CW, StripYt + STRIPH + 1) Then PaintStrip;
  If NeedXY(BoxX1, CYt1, CW, CYt2 + 1) Then PaintContent;
  If NeedY(CH - STATH, CH) Then PaintStatus;
  Dummy := WinEndPaint(Hps);
End;

{ invalider une zone (coordonnees depuis le haut) }
Procedure InvalT(X1, Yt1, X2, Yt2 : LongInt);
Var Rc : Array[0..3] Of LongInt;
Begin
  Rc[0] := X1; Rc[1] := CH - Yt2; Rc[2] := X2; Rc[3] := CH - Yt1;
  Dummy := WinInvalidateRect(Client, LongInt(@Rc), 0);
End;

Procedure Redraw;
Begin
  Dummy := WinInvalidateRect(Client, 0, 1);
End;

Procedure RedrawContent;
Begin
  InvalT(BoxX1, CYt1, CW, CYt2 + 1);
  InvalT(0, CH - STATH, CW, CH);
End;

Procedure RedrawStatus;
Begin
  InvalT(0, CH - STATH, CW, CH);
End;

{ ==================================================================== }
{ Fichiers                                                              }
{ ==================================================================== }

Procedure ShowMsg(T, C : String; Fl : LongInt);
Begin
  Inc(InModal);
  Dummy := WinMessageBox(HWND_DESKTOP, Frame, Z(T), Z2(C), 0, Fl Or MB_MOVEABLE);
  Dec(InModal);
End;

Function AskYes(T, C : String) : Boolean;
Begin
  Inc(InModal);
  AskYes := WinMessageBox(HWND_DESKTOP, Frame, Z(T), Z2(C), 0, MB_YESNO Or MB_QUERY Or MB_MOVEABLE) = MBID_YES;
  Dec(InModal);
End;

{ lire un fichier entier dans A (au plus Max octets) ; -1 : absent }
Function ReadFile(Path : String; A, Max : LongInt; Var Len : LongInt) : LongInt;
Var H, Act, Rd, Rc : LongInt;
Begin
  Len := 0; H := 0; Act := 0;
  Rc := DosOpen(Z(Path), LongInt(@H), LongInt(@Act), 0, 0, $01, $40, 0);
  If Rc <> 0 Then
  Begin
    ReadFile := -1;
    Exit;
  End;
  Rd := 0;
  Rc := DosRead(H, A, Max, LongInt(@Rd));
  Dummy := DosClose(H);
  If Rc = 0 Then Len := Rd;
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

Procedure LoadMy;
Var Rc : LongInt;
Begin
  MyErr := '';
  MyLen := 0;
  Rc := ReadFile(DatPath, LongInt(@MyBuf), MYBUFSZ, MyLen);
  If (Rc = -1) And (UpStr(DatPath) <> 'D:\CUISINER.DAT') Then
    If ReadFile('D:\CUISINER.DAT', LongInt(@MyBuf), MYBUFSZ, MyLen) <> -1 Then DatPath := 'D:\CUISINER.DAT';
  If MyLen >= MYBUFSZ Then MyErr := 'Le fichier est trop gros : seuls les premiers 64 Ko sont lus.';
  MyIndex;
End;

{ enregistrer MyBuf ; sur refus, essayer D:\ (CD-ROM en lecture seule) }
Function SaveMy : LongInt;
Var Rc : LongInt;
Begin
  Rc := WriteFile(DatPath, LongInt(@MyBuf), MyLen);
  If (Rc <> 0) And (UpStr(DatPath) <> 'D:\CUISINER.DAT') Then
  Begin
    Rc := WriteFile('D:\CUISINER.DAT', LongInt(@MyBuf), MyLen);
    If Rc = 0 Then DatPath := 'D:\CUISINER.DAT';
  End;
  SaveMy := Rc;
End;

Procedure TmpAdd(S : String);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do
    If TmpLen < SizeOf(TmpBuf) Then
    Begin
      TmpBuf[TmpLen] := Ord(S[K]);
      Inc(TmpLen);
    End;
End;

Procedure TmpLine(S : String);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do
    If (S[K] = #13) Or (S[K] = #10) Then S[K] := ' ';
  TmpAdd(S + #13#10);
End;

{ remplacer la recette K (ou ajouter si K < 0) par TmpBuf ; faux si
  MyBuf est plein }
Function MyReplace(K : LongInt) : Boolean;
Var A, B, D, I : LongInt; H : String;
Begin
  MyReplace := False;
  If (MyLen = 0) And (TmpLen > 0) Then
  Begin
    { fichier nouveau : ligne de commentaire en tete }
    H := '; Cuisiner (OS2-Zero) : recettes personnelles' + #13#10;
    For I := 1 To Length(H) Do MyBuf[I - 1] := Ord(H[I]);
    MyLen := Length(H);
  End;
  If (K < 0) Or (K >= MyN) Then
  Begin
    A := MyLen; B := MyLen;
    { la fin du fichier doit finir par un saut de ligne }
    If (MyLen > 0) And (MyBuf[MyLen - 1] <> 10) Then
    Begin
      If MyLen + 2 > MYBUFSZ Then Exit;
      MyBuf[MyLen] := 13; MyBuf[MyLen + 1] := 10;
      MyLen := MyLen + 2;
      A := MyLen; B := MyLen;
    End;
  End
  Else
  Begin
    A := MyPos[K]; B := MyEnd[K];
  End;
  D := TmpLen - (B - A);
  If MyLen + D > MYBUFSZ Then Exit;
  If D > 0 Then
    For I := MyLen - 1 DownTo B Do MyBuf[I + D] := MyBuf[I]
  Else If D < 0 Then
    For I := B To MyLen - 1 Do MyBuf[I + D] := MyBuf[I];
  For I := 0 To TmpLen - 1 Do MyBuf[A + I] := TmpBuf[I];
  MyLen := MyLen + D;
  MyIndex;
  MyReplace := True;
End;

{ ==================================================================== }
{ Texte de la page (presse-papiers, fichier)                            }
{ ==================================================================== }

Procedure RAdd(S : String);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do
    If RepLen < SizeOf(RepBuf) - 3 Then
    Begin
      RepBuf[RepLen] := Ord(S[K]);
      Inc(RepLen);
    End;
  If RepLen < SizeOf(RepBuf) - 3 Then
  Begin
    RepBuf[RepLen] := 13; RepBuf[RepLen + 1] := 10;
    RepLen := RepLen + 2;
  End;
End;

Function Rep(C : Char; N : LongInt) : String;
Var S : String;
Begin
  S := '';
  While (N > 0) And (Length(S) < 200) Do
  Begin
    S := S + C;
    Dec(N);
  End;
  Rep := S;
End;

Procedure PageText;
Var I, N : LongInt; S, Fr, En, Es, La : String;
Begin
  RepLen := 0;
  RAdd('Cuisiner - ' + PTitle);
  RAdd(Rep('=', MinI(78, Length(PTitle) + 11)));
  RAdd('');
  If Page = P_ING Then
  Begin
    If (IngCur >= 0) And (IngCur < IngN) Then
    Begin
      I := IngList[IngCur];
      IngNames(I, Fr, En, Es, La);
      RAdd(Fr);
      RAdd('Anglais : ' + En);
      RAdd('Espagnol : ' + Es);
      RAdd('Latin : ' + La);
      RAdd('Cat'#130'gorie : ' + CatList(IngMask[I]));
      IngDesc(I);
      NFL := 0;
      WrapWB(K_TEXT, 0, 72, 0, 0, 0, 0, True);
      For N := 0 To NFL - 1 Do RAdd(FL[N]);
    End;
    Exit;
  End;
  For I := 0 To NL - 1 Do
  Begin
    N := MaxI(0, (LX[I] - X0) Div 8);
    S := Rep(' ', N);
    Case LKind[I] Of
      K_BLANK : S := '';
      K_RULE : S := Rep('-', 40);
      K_CHECK :
        If ShopSel[LArg[I] - A_SHOP] <> 0 Then S := S + '[x] ' + LTxt[I] Else S := S + '[ ] ' + LTxt[I];
      K_RADIO :
        If ConvUnit = LArg[I] - A_UNIT Then S := S + '(*) ' + LTxt[I] Else S := S + '( ) ' + LTxt[I];
    Else
      Begin
        If (LBul[I] <> 0) And (N >= 2) Then S := Rep(' ', N - 2) + '- ';
        S := S + LTxt[I];
      End;
    End;
    RAdd(S);
    If (LKind[I] = K_HEAD) And ((I + 1 >= NL) Or (LKind[I + 1] <> K_HEAD)) Then RAdd(Rep('-', 40));
  End;
  If Page = P_TIMER Then RAdd(StatusTimer);
End;

Procedure ShopText;
Var K : LongInt;
Begin
  RepLen := 0;
  BuildShopItems;
  RAdd('Liste d'''#130'picerie (Cuisiner)');
  RAdd('============================');
  RAdd('');
  RAdd('Recettes :');
  For K := 0 To NSHOPFIX + MyN - 1 Do
    If ShopSel[K] <> 0 Then RAdd('  - ' + ShopName(K));
  RAdd('');
  RAdd('Articles (' + IStr(NIt) + ') :');
  For K := 0 To NIt - 1 Do
    If ItCnt[K] > 1 Then RAdd('  [ ] ' + ItTxt[K] + ' (x' + IStr(ItCnt[K]) + ')')
    Else RAdd('  [ ] ' + ItTxt[K]);
End;

Procedure CopyPage;
Begin
  PageText;
  RepBuf[RepLen] := 0;
  If WinOpenClipbrd(Hab) <> 0 Then
  Begin
    Dummy := WinEmptyClipbrd(Hab);
    { CF_TEXT, CFI_POINTER : PM copie le texte }
    Dummy := WinSetClipbrdData(Hab, LongInt(@RepBuf), 1, $400);
    Dummy := WinCloseClipbrd(Hab);
  End;
End;

{ ==================================================================== }
{ Navigation                                                            }
{ ==================================================================== }

Procedure CheckMenus;
Var K, Cur : LongInt;
Begin
  If MenuHw = 0 Then Exit;
  Cur := Page;
  If Cur = P_DOC Then Cur := P_ANNEX;
  If Cur = P_MY Then Cur := P_MINE;
  For K := 0 To NPAGEMENU - 1 Do
    If K = Cur Then Dummy := WinSendMsg(MenuHw, MM_SETITEMATTR, (CM_PAGE + K) Or (1 Shl 16), MIA_CHECKED Or (MIA_CHECKED Shl 16))
    Else Dummy := WinSendMsg(MenuHw, MM_SETITEMATTR, (CM_PAGE + K) Or (1 Shl 16), MIA_CHECKED);
  For K := 0 To 4 Do
    If K = Mult Then Dummy := WinSendMsg(MenuHw, MM_SETITEMATTR, (CM_MULT + K) Or (1 Shl 16), MIA_CHECKED Or (MIA_CHECKED Shl 16))
    Else Dummy := WinSendMsg(MenuHw, MM_SETITEMATTR, (CM_MULT + K) Or (1 Shl 16), MIA_CHECKED);
End;

Procedure PlaceCtl(H, X, W : LongInt; Ef : Boolean);
Var Y, Hh : LongInt;
Begin
  If Ef Then
  Begin
    Hh := 20; Y := CH - (StripYt + 5 + Hh);
  End
  Else
  Begin
    Hh := 22; Y := CH - (StripYt + 4 + Hh);
  End;
  Dummy := WinSetWindowPos(H, 0, X, Y, W, Hh, SWP_MOVE Or SWP_SIZE Or SWP_SHOW);
End;

Procedure ShowStripCtl;
Var K, X1, X2, X : LongInt; Vis : Array[0..NBTN + 1] Of Boolean;
Begin
  If Client = 0 Then Exit;
  X1 := BoxX1; X2 := CW - 6;
  For K := 0 To NBTN + 1 Do Vis[K] := False;
  Case Page Of
    P_ING :
      Begin
        PlaceCtl(EfSearch, X1 + 8 + 13 * 8, MaxI(80, MinI(200, X2 - 80 - (X1 + 112))), True);
        Vis[NBTN] := True;
      End;
    P_CONV :
      Begin
        PlaceCtl(EfConv, X1 + 8 + 11 * 8 + 4, 120, True);
        Vis[NBTN + 1] := True;
      End;
    P_MINE :
      Begin
        PlaceCtl(Btn[0], X1 + 8, 164, False);
        Vis[0] := True;
      End;
    P_MY :
      Begin
        X := TogX(5) + 6;
        PlaceCtl(Btn[1], X, 96, False);
        Vis[1] := True;
        If X + 100 + 96 <= X2 - 4 Then
        Begin
          PlaceCtl(Btn[2], X + 100, 96, False);
          Vis[2] := True;
        End;
      End;
    P_SHOP :
      Begin
        PlaceCtl(Btn[3], X1 + 8, 120, False);
        PlaceCtl(Btn[4], X1 + 132, 104, False);
        PlaceCtl(Btn[5], X1 + 240, 128, False);
        Vis[3] := True; Vis[4] := True; Vis[5] := True;
      End;
    P_TIMER :
      Begin
        PlaceCtl(Btn[6], X1 + 8, 64, False);
        PlaceCtl(Btn[7], X1 + 76, 64, False);
        PlaceCtl(Btn[8], X1 + 144, 64, False);
        PlaceCtl(Btn[9], X1 + 216, 88, False);
        PlaceCtl(Btn[10], X1 + 308, 64, False);
        For K := 6 To 10 Do Vis[K] := True;
      End;
  End;
  For K := 0 To NBTN - 1 Do
    If Not Vis[K] Then Dummy := WinShowWindow(Btn[K], 0);
  If Not Vis[NBTN] Then Dummy := WinShowWindow(EfSearch, 0);
  If Not Vis[NBTN + 1] Then Dummy := WinShowWindow(EfConv, 0);
End;

{ faire voir la rangee selectionnee de l'arbre }
Procedure TreeShowSel;
Var R : LongInt;
Begin
  For R := 0 To NR - 1 Do
    If RowSelected(R) Then
    Begin
      If R < TreeTop Then TreeTop := R;
      If R >= TreeTop + TreeVis Then TreeTop := R - TreeVis + 1;
      Exit;
    End;
End;

Procedure SetFocusPage;
Begin
  If Page = P_ING Then Dummy := WinSetFocus(HWND_DESKTOP, EfSearch)
  Else If Page = P_CONV Then Dummy := WinSetFocus(HWND_DESKTOP, EfConv)
  Else Dummy := WinSetFocus(HWND_DESKTOP, Client);
End;

Procedure GoPage(Pg, A : LongInt; Push : Boolean);
Var Same : Boolean;
Begin
  If (Pg = P_MY) And ((A < 0) Or (A >= MyN)) Then Pg := P_MINE;
  If Pg = P_ING Then Same := (Page = P_ING) And (IngCat = A)
  Else Same := (Page = Pg) And (PArg = A);
  If Push And Not Same Then
  Begin
    If NHist >= MAXHIST Then
    Begin
      Move(Hist[1], Hist[0], (MAXHIST - 1) * 4);
      Move(HistA[1], HistA[0], (MAXHIST - 1) * 4);
      NHist := MAXHIST - 1;
    End;
    Hist[NHist] := Page;
    If Page = P_ING Then HistA[NHist] := IngCat Else HistA[NHist] := PArg;
    Inc(NHist);
  End;
  If Not Same Then Top := 0;
  Page := Pg; PArg := A;
  If Pg = P_ING Then
  Begin
    If (A < 0) Or (A > 5) Then A := 0;
    IngCat := A; PArg := A;
    FilterIng;
  End;
  SecOpen[PageSec(Page)] := 1;
  BuildTree;
  TreeShowSel;
  BuildPage;
  ShowStripCtl;
  CheckMenus;
  Redraw;
  SetFocusPage;
End;

Procedure GoBack;
Begin
  If NHist <= 0 Then Exit;
  Dec(NHist);
  GoPage(Hist[NHist], HistA[NHist], False);
End;

{ reconstruire la page sans changer de position }
Procedure Rebuild;
Begin
  BuildPage;
  RedrawContent;
End;

Procedure Scroll(D : LongInt);
Var T : LongInt;
Begin
  If Page = P_ING Then Exit;
  T := MaxI(0, MinI(MaxTop, Top + D));
  If T <> Top Then
  Begin
    Top := T;
    RedrawContent;
  End;
End;

Procedure IngMove(D : LongInt);
Var C : LongInt;
Begin
  If IngN = 0 Then Exit;
  C := MaxI(0, MinI(IngN - 1, IngCur + D));
  If C = IngCur Then Exit;
  IngCur := C;
  If IngCur < IngTop Then IngTop := IngCur;
  If IngCur >= IngTop + IngRows Then IngTop := IngCur - IngRows + 1;
  RedrawContent;
End;

Procedure SetMult(M : LongInt);
Begin
  If (M < 0) Or (M > 4) Then Exit;
  Mult := M;
  CheckMenus;
  If (Page = P_SPAG) Or (Page = P_CHAMP) Or (Page = P_MY) Then
  Begin
    BuildPage;
    Redraw;
  End;
End;

{ ==================================================================== }
{ Minuterie                                                             }
{ ==================================================================== }

Procedure TimerTick;
Forward;

Procedure TimerArm;
Begin
  If TmTimer = 0 Then
  Begin
    Dummy := WinStartTimer(Hab, Client, 1, 250);
    TmTimer := 1;
  End;
End;

Procedure TimerDisarm;
Begin
  If (TmTimer <> 0) And (TmRun = 0) And (TmAlarm = 0) Then
  Begin
    Dummy := WinStopTimer(Hab, Client, 1);
    TmTimer := 0;
  End;
End;

Procedure TimerShow;
Var Yt : LongInt;
Begin
  If InModal > 0 Then Exit;
  If TimerYt(Yt) Then InvalT(X0 - 14, Yt, SbX1 - 4, Yt + 88);
  RedrawStatus;
End;

Procedure TimerButtons;
Begin
  If TmRun <> 0 Then Dummy := WinSetWindowText(Btn[9], Z('Arr'#136'ter'))
  Else Dummy := WinSetWindowText(Btn[9], Z('D'#130'marrer'));
End;

Procedure TimerStart;
Begin
  If TmRun <> 0 Then
  Begin
    { arreter : garder le temps restant }
    TimerTick;
    TmRun := 0;
  End
  Else
  Begin
    If TmLeft <= 0 Then
    Begin
      ShowMsg('Choisissez d''abord une dur'#130'e (+1 min, +5 min ou une dur'#130'e courante).', 'Minuterie',
              MB_OK Or MB_INFORMATION);
      Exit;
    End;
    TmDone := 0; TmAlarm := 0;
    TmEnd := MsCount + TmLeft * 1000;
    TmRun := 1;
    TimerArm;
  End;
  TimerDisarm;
  TimerButtons;
  TimerShow;
End;

Procedure TimerAdd(Sec : LongInt);
Begin
  TmDone := 0; TmAlarm := 0;
  If TmRun <> 0 Then
  Begin
    TmEnd := TmEnd + Sec * 1000;
    TimerTick;
  End
  Else
  Begin
    TmLeft := MaxI(0, MinI(99 * 3600, TmLeft + Sec));
  End;
  TimerDisarm;
  TimerShow;
End;

Procedure TimerSet(Min : LongInt);
Begin
  TmRun := 0; TmAlarm := 0; TmDone := 0;
  TmLeft := MaxI(0, MinI(99 * 60, Min) * 60);
  TimerDisarm;
  TimerButtons;
  TimerShow;
End;

Procedure TimerTick;
Var Rem, Old : LongInt;
Begin
  Old := TmLeft;
  If TmRun <> 0 Then
  Begin
    Rem := (TmEnd - MsCount + 999) Div 1000;
    If Rem <= 0 Then
    Begin
      TmLeft := 0; TmRun := 0;
      TmAlarm := 16; TmDone := 1;
      TimerButtons;
      Old := -1;
    End
    Else TmLeft := Rem;
  End;
  If TmAlarm > 0 Then
  Begin
    If TmAlarm Mod 2 = 0 Then
    Begin
      If TmAlarm Mod 4 = 0 Then Dummy := DosBeep(880, 120) Else Dummy := DosBeep(660, 120);
    End;
    Dec(TmAlarm);
    If TmAlarm = 0 Then Old := -1;
  End;
  If TmLeft <> Old Then TimerShow;
  TimerDisarm;
End;

{ ==================================================================== }
{ Fenetre Enregistrer (page ou liste d'epicerie)                        }
{ ==================================================================== }

Procedure CloseInput;
Begin
  If InFr <> 0 Then Dummy := WinDestroyWindow(InFr);
  InFr := 0; InCl := 0; InEf := 0;
End;

Procedure InputDone;
Var S : String; Rc : LongInt;
Begin
  Dummy := WinQueryWindowText(InEf, 200, LongInt(@TxtBuf));
  S := Trim(GetZ(LongInt(@TxtBuf)));
  CloseInput;
  If S = '' Then Exit;
  If InKind = 1 Then ShopText Else PageText;
  Rc := WriteFile(S, LongInt(@RepBuf), RepLen);
  If Rc = 0 Then
    ShowMsg('Le texte a '#130't'#130' enregistr'#130' dans ' + S + ' (' + IStr(RepLen) + ' octets).', 'Enregistrer',
            MB_OK Or MB_INFORMATION)
  Else ShowMsg('Impossible d'''#130'crire ' + S + ' (erreur ' + IStr(Rc) + ').', 'Enregistrer', MB_OK Or MB_ERROR);
  Redraw;
End;

Procedure SaveDialog(Kind : LongInt);
Var Fl, Sw, Sh : LongInt; T : String;
Begin
  If InFr <> 0 Then
  Begin
    Dummy := WinSetActiveWindow(HWND_DESKTOP, InFr);
    Exit;
  End;
  InKind := Kind;
  If Kind = 1 Then T := 'Enregistrer la liste d'''#130'picerie' Else T := 'Enregistrer la page';
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_DLGBORDER;
  InCl := 0;
  InFr := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('CuInput'), Z2(T), 0, 0, 0, LongInt(@InCl));
  If InFr = 0 Then Exit;
  Sw := WinQuerySysValue(HWND_DESKTOP, 20); Sh := WinQuerySysValue(HWND_DESKTOP, 21);
  Dummy := WinSetWindowPos(InFr, HWND_TOP, MaxI(0, (Sw - 420) Div 2), MaxI(0, (Sh - 160) Div 2), 420, 160,
                           SWP_SIZE Or SWP_MOVE Or SWP_SHOW Or SWP_ZORDER Or SWP_ACTIVATE);
  Dummy := WinSetActiveWindow(HWND_DESKTOP, InFr);
  Dummy := WinSetFocus(HWND_DESKTOP, InEf);
End;

Function InputProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Fl, Vk, Ps : LongInt; Rc, Tr : Array[0..3] Of LongInt; S : String;
Begin
  InputProc := 0;
  Case Msg Of
    WM_CREATE :
      Begin
        InCl := H;
        InEf := WinCreateWindow(H, WC_ENTRYFIELD, 0, WS_VISIBLE Or WS_TABSTOP Or ES_AUTOSCROLL Or ES_MARGIN,
                                92, 44, 308, 18, H, HWND_TOP, ID_EF, 0, 0);
        Dummy := WinSendMsg(InEf, EM_SETTEXTLIMIT, 200, 0);
        If InKind = 1 Then S := DefDir + 'EPICERIE.TXT' Else S := DefDir + 'CUISINER.TXT';
        Dummy := WinSetWindowText(InEf, Z(S));
        Dummy := WinCreateWindow(H, WC_BUTTON, Z('Enregistrer'), WS_VISIBLE Or WS_TABSTOP Or BS_PUSHBUTTON Or BS_DEFAULT,
                                 200, 8, 104, 24, H, HWND_TOP, ID_OK, 0, 0);
        Dummy := WinCreateWindow(H, WC_BUTTON, Z('Annuler'), WS_VISIBLE Or WS_TABSTOP Or BS_PUSHBUTTON,
                                 312, 8, 88, 24, H, HWND_TOP, ID_CANCEL, 0, 0);
      End;
    WM_PAINT :
      Begin
        Ps := WinBeginPaint(H, 0, 0);
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        Dummy := WinFillRect(Ps, LongInt(@Rc), CLR_PALEGRAY);
        Tr[0] := 12; Tr[2] := Rc[2] - 8;
        Tr[1] := Rc[3] - 24; Tr[3] := Rc[3] - 8;
        If InKind = 1 Then PutZ(LongInt(@TxtBuf), 'La liste d'''#130'picerie est un fichier texte')
        Else PutZ(LongInt(@TxtBuf), 'Le texte de la page est un fichier texte');
        Dummy := WinDrawText(Ps, -1, LongInt(@TxtBuf), LongInt(@Tr), CLR_BLACK, CLR_PALEGRAY, 0);
        Tr[1] := Rc[3] - 40; Tr[3] := Rc[3] - 24;
        PutZ(LongInt(@TxtBuf), '(page de codes 850).');
        Dummy := WinDrawText(Ps, -1, LongInt(@TxtBuf), LongInt(@Tr), CLR_BLACK, CLR_PALEGRAY, 0);
        Tr[0] := 8; Tr[1] := 44; Tr[2] := 82; Tr[3] := 62;
        PutZ(LongInt(@TxtBuf), 'Fichier :');
        Dummy := WinDrawText(Ps, -1, LongInt(@TxtBuf), LongInt(@Tr), CLR_BLACK, CLR_PALEGRAY, 0);
        Dummy := WinEndPaint(Ps);
      End;
    WM_COMMAND :
      If Lo16(Mp1) = ID_OK Then InputDone
      Else If Lo16(Mp1) = ID_CANCEL Then CloseInput;
    WM_CHAR :
      Begin
        Fl := Lo16(Mp1); Vk := Hi16(Mp2);
        If ((Fl And KC_KEYUP) = 0) And ((Fl And KC_VIRTUALKEY) <> 0) And ((Vk = VK_ENTER) Or (Vk = VK_NEWLINE)) Then
          InputDone
        Else If ((Fl And KC_KEYUP) = 0) And ((Fl And KC_VIRTUALKEY) <> 0) And (Vk = VK_ESC) Then CloseInput
        Else InputProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
      End;
    WM_CLOSE : CloseInput;
  Else
    InputProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

{ ==================================================================== }
{ Fenetre de recette personnelle                                        }
{ ==================================================================== }

Procedure EditClose;
Begin
  If EdFr <> 0 Then Dummy := WinDestroyWindow(EdFr);
  EdFr := 0; EdCl := 0;
End;

Function CtlText(H : LongInt) : String;
Begin
  Dummy := WinQueryWindowText(H, 255, LongInt(@TxtBuf));
  CtlText := Trim(GetZ(LongInt(@TxtBuf)));
End;

Function LbText(H, I : LongInt) : String;
Begin
  WrB(LongInt(@TxtBuf), 0);
  Dummy := WinSendMsg(H, LM_QUERYITEMTEXT, (I And $FFFF) Or (255 Shl 16), LongInt(@TxtBuf));
  LbText := GetZ(LongInt(@TxtBuf));
End;

Function LbSel(H : LongInt) : LongInt;
Begin
  LbSel := WinSendMsg(H, LM_QUERYSELECTION, -1, 0);
End;

{ Ajouter (Op 0), Remplacer (1), Retirer (2) dans la liste Lb depuis Ef }
Procedure EdListOp(Lb, Ef, Op : LongInt);
Var S : String; I, N : LongInt;
Begin
  S := CtlText(Ef);
  I := LbSel(Lb);
  N := WinSendMsg(Lb, LM_QUERYITEMCOUNT, 0, 0);
  Case Op Of
    0 :
      If S <> '' Then
      Begin
        Dummy := WinSendMsg(Lb, LM_INSERTITEM, -1, Z(S));
        Dummy := WinSendMsg(Lb, LM_SELECTITEM, N, 1);
        Dummy := WinSetWindowText(Ef, Z(''));
      End;
    1 :
      If (S <> '') And (I >= 0) And (I < N) Then Dummy := WinSendMsg(Lb, LM_SETITEMTEXT, I, Z(S));
    2 :
      If (I >= 0) And (I < N) Then
      Begin
        Dummy := WinSendMsg(Lb, LM_DELETEITEM, I, 0);
        Dummy := WinSetWindowText(Ef, Z(''));
        If I < N - 1 Then Dummy := WinSendMsg(Lb, LM_SELECTITEM, I, 1)
        Else If I > 0 Then Dummy := WinSendMsg(Lb, LM_SELECTITEM, I - 1, 1);
      End;
  End;
  Dummy := WinSetFocus(HWND_DESKTOP, Ef);
End;

Procedure EditDone;
Var S : String; I, N, K : LongInt;
Begin
  S := CtlText(EdNom);
  If S = '' Then
  Begin
    ShowMsg('Donnez un nom '#133' la recette.', 'Recette', MB_OK Or MB_WARNING);
    Dummy := WinSetFocus(HWND_DESKTOP, EdNom);
    Exit;
  End;
  TmpLen := 0;
  TmpLine('[Recette]');
  TmpLine('Nom=' + S);
  TmpLine('Categorie=' + CtlText(EdCat));
  TmpLine('Portions=' + CtlText(EdPor));
  N := WinSendMsg(EdLIng, LM_QUERYITEMCOUNT, 0, 0);
  For I := 0 To N - 1 Do TmpLine('Ingredient=' + LbText(EdLIng, I));
  N := WinSendMsg(EdLStep, LM_QUERYITEMCOUNT, 0, 0);
  For I := 0 To N - 1 Do TmpLine('Etape=' + LbText(EdLStep, I));
  TmpLine('');
  K := EdIdx;
  If Not MyReplace(K) Then
  Begin
    ShowMsg('Le fichier des recettes est plein (64 Ko).', 'Recette', MB_OK Or MB_ERROR);
    Exit;
  End;
  If (K < 0) Or (K >= MyN) Then K := MyN - 1;
  { la liste d'epicerie suit l'ordre des recettes : on la remet a zero }
  For I := NSHOPFIX To NSHOPFIX + MYMAX Do ShopSel[I] := 0;
  EditClose;
  I := SaveMy;
  If I <> 0 Then
    ShowMsg('Impossible d'''#130'crire ' + DatPath + ' (erreur ' + IStr(I) + ') : la recette est gard'#130'e ' +
            'jusqu'''#133' la fermeture de Cuisiner.', 'Recette', MB_OK Or MB_ERROR);
  GoPage(P_MY, K, True);
End;

Function EditProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Fl, Vk, Ps, F, Id : LongInt; Rc, Tr : Array[0..3] Of LongInt;

  Procedure Lab(X, Y : LongInt; S : String);
  Begin
    Tr[0] := X; Tr[1] := Y; Tr[2] := X + Length(S) * 8; Tr[3] := Y + 18;
    PutZ(LongInt(@TxtBuf), S);
    Dummy := WinDrawText(Ps, -1, LongInt(@TxtBuf), LongInt(@Tr), CLR_BLACK, CLR_PALEGRAY, 0);
  End;

Begin
  EditProc := 0;
  Case Msg Of
    WM_CREATE : EdCl := H;
    WM_PAINT :
      Begin
        Ps := WinBeginPaint(H, 0, 0);
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        Dummy := WinFillRect(Ps, LongInt(@Rc), CLR_PALEGRAY);
        Lab(12, Rc[3] - 32, 'Nom :');
        Lab(12, Rc[3] - 60, 'Cat'#130'gorie :');
        Lab(320, Rc[3] - 60, 'Portions :');
        Dummy := WinEndPaint(Ps);
      End;
    WM_CONTROL :
      Begin
        Id := Lo16(Mp1);
        If (Hi16(Mp1) = LN_SELECT) Or (Hi16(Mp1) = LN_ENTER) Then
        Begin
          If Id = ID_LING Then
          Begin
            F := LbSel(EdLIng);
            If F >= 0 Then Dummy := WinSetWindowText(EdEIng, Z(LbText(EdLIng, F)));
          End
          Else If Id = ID_LSTEP Then
          Begin
            F := LbSel(EdLStep);
            If F >= 0 Then Dummy := WinSetWindowText(EdEStep, Z(LbText(EdLStep, F)));
          End;
        End;
      End;
    WM_COMMAND :
      Case Lo16(Mp1) Of
        ID_OK : EditDone;
        ID_CANCEL : EditClose;
        ID_IADD : EdListOp(EdLIng, EdEIng, 0);
        ID_IREP : EdListOp(EdLIng, EdEIng, 1);
        ID_IDEL : EdListOp(EdLIng, EdEIng, 2);
        ID_SADD : EdListOp(EdLStep, EdEStep, 0);
        ID_SREP : EdListOp(EdLStep, EdEStep, 1);
        ID_SDEL : EdListOp(EdLStep, EdEStep, 2);
      End;
    WM_CHAR :
      Begin
        Fl := Lo16(Mp1); Vk := Hi16(Mp2);
        If ((Fl And KC_KEYUP) = 0) And ((Fl And KC_VIRTUALKEY) <> 0) And ((Vk = VK_ENTER) Or (Vk = VK_NEWLINE)) Then
        Begin
          F := WinQueryFocus(HWND_DESKTOP);
          { Entree dans un champ d'ingredient ou d'etape rempli : Ajouter ;
            ailleurs (ou champ vide) : OK }
          If (F = EdEIng) And (CtlText(EdEIng) <> '') Then EdListOp(EdLIng, EdEIng, 0)
          Else If (F = EdEStep) And (CtlText(EdEStep) <> '') Then EdListOp(EdLStep, EdEStep, 0)
          Else EditDone;
          EditProc := 1;
        End
        Else If ((Fl And KC_KEYUP) = 0) And ((Fl And KC_VIRTUALKEY) <> 0) And (Vk = VK_ESC) Then EditClose
        Else EditProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
      End;
    WM_CLOSE : EditClose;
  Else
    EditProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

Function MkBtn(H : LongInt; T : String; X, Y, W, Id : LongInt) : LongInt;
Begin
  MkBtn := WinCreateWindow(H, WC_BUTTON, Z(T), WS_VISIBLE Or WS_TABSTOP Or BS_PUSHBUTTON, X, Y, W, 24, H, HWND_TOP,
                           Id, 0, 0);
End;

Function MkEf(H, X, Y, W, Id, Lim : LongInt) : LongInt;
Var E : LongInt;
Begin
  E := WinCreateWindow(H, WC_ENTRYFIELD, 0, WS_VISIBLE Or WS_TABSTOP Or ES_AUTOSCROLL Or ES_MARGIN, X, Y, W, 20, H,
                       HWND_TOP, Id, 0, 0);
  Dummy := WinSendMsg(E, EM_SETTEXTLIMIT, Lim, 0);
  MkEf := E;
End;

Procedure EditOpen(K : LongInt);
Var Fl, Sw, Sh, Ww, Wh, W, Hh, G2, G1, Ew, N, J : LongInt; Rc : Array[0..3] Of LongInt; T : String; Ok : Boolean;
Begin
  If EdFr <> 0 Then
  Begin
    Dummy := WinSetActiveWindow(HWND_DESKTOP, EdFr);
    Exit;
  End;
  EdIdx := K;
  If (K >= 0) And (K < MyN) Then T := 'Modifier la recette' Else T := 'Nouvelle recette';
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_DLGBORDER;
  EdCl := 0;
  EdFr := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('CuEdit'), Z2(T), 0, 0, 0, LongInt(@EdCl));
  If EdFr = 0 Then Exit;
  Sw := WinQuerySysValue(HWND_DESKTOP, 20); Sh := WinQuerySysValue(HWND_DESKTOP, 21);
  Ww := MinI(Sw, 528); Wh := MinI(Sh, 452);
  Dummy := WinSetWindowPos(EdFr, HWND_TOP, MaxI(0, (Sw - Ww) Div 2), MaxI(0, (Sh - Wh) Div 2), Ww, Wh,
                           SWP_SIZE Or SWP_MOVE Or SWP_SHOW Or SWP_ZORDER Or SWP_ACTIVATE);
  Dummy := WinQueryWindowRect(EdCl, LongInt(@Rc));
  W := Rc[2]; Hh := Rc[3];
  { champs du haut }
  EdNom := MkEf(EdCl, 104, Hh - 34, W - 116, ID_ENOM, 60);
  EdCat := MkEf(EdCl, 104, Hh - 62, 200, ID_ECAT, 30);
  EdPor := MkEf(EdCl, 404, Hh - 62, W - 416, ID_EPOR, 10);
  { ingredients }
  G2 := Hh - 74; G1 := G2 - 146;
  Ew := W - 28 - 252 - 8;
  Dummy := WinCreateWindow(EdCl, WC_STATIC, Z('Ingr'#130'dients (un par ligne, avec la quantit'#130')'), WS_VISIBLE Or SS_GROUPBOX,
                           6, G1, W - 12, G2 - G1, EdCl, HWND_TOP, ID_GING, 0, 0);
  EdLIng := WinCreateWindow(EdCl, WC_LISTBOX, 0, WS_VISIBLE Or WS_TABSTOP, 14, G1 + 38, W - 28, G2 - G1 - 58, EdCl,
                            HWND_TOP, ID_LING, 0, 0);
  EdEIng := MkEf(EdCl, 14, G1 + 10, Ew, ID_EING, 120);
  Dummy := MkBtn(EdCl, 'Ajouter', 14 + Ew + 8, G1 + 8, 76, ID_IADD);
  Dummy := MkBtn(EdCl, 'Remplacer', 14 + Ew + 88, G1 + 8, 92, ID_IREP);
  Dummy := MkBtn(EdCl, 'Retirer', 14 + Ew + 184, G1 + 8, 76, ID_IDEL);
  { etapes }
  G2 := G1 - 6; G1 := G2 - 146;
  Dummy := WinCreateWindow(EdCl, WC_STATIC, Z('Pr'#130'paration (une '#130'tape par ligne)'), WS_VISIBLE Or SS_GROUPBOX,
                           6, G1, W - 12, G2 - G1, EdCl, HWND_TOP, ID_GSTEP, 0, 0);
  EdLStep := WinCreateWindow(EdCl, WC_LISTBOX, 0, WS_VISIBLE Or WS_TABSTOP, 14, G1 + 38, W - 28, G2 - G1 - 58, EdCl,
                             HWND_TOP, ID_LSTEP, 0, 0);
  EdEStep := MkEf(EdCl, 14, G1 + 10, Ew, ID_ESTEP, 240);
  Dummy := MkBtn(EdCl, 'Ajouter', 14 + Ew + 8, G1 + 8, 76, ID_SADD);
  Dummy := MkBtn(EdCl, 'Remplacer', 14 + Ew + 88, G1 + 8, 92, ID_SREP);
  Dummy := MkBtn(EdCl, 'Retirer', 14 + Ew + 184, G1 + 8, 76, ID_SDEL);
  { OK, Annuler }
  Dummy := WinCreateWindow(EdCl, WC_BUTTON, Z('OK'), WS_VISIBLE Or WS_TABSTOP Or BS_PUSHBUTTON Or BS_DEFAULT,
                           W - 12 - 96 - 8 - 96, 6, 96, 24, EdCl, HWND_TOP, ID_OK, 0, 0);
  Dummy := MkBtn(EdCl, 'Annuler', W - 12 - 96, 6, 96, ID_CANCEL);
  { valeurs de la recette }
  If (K >= 0) And (K < MyN) Then
  Begin
    Dummy := WinSetWindowText(EdNom, Z(MyVal(K, 'Nom')));
    Dummy := WinSetWindowText(EdCat, Z(MyVal(K, 'Categorie')));
    Dummy := WinSetWindowText(EdPor, Z(MyVal(K, 'Portions')));
    N := MyCount(K, 'Ingredient');
    For J := 0 To N - 1 Do Dummy := WinSendMsg(EdLIng, LM_INSERTITEM, -1, Z(Trim(MyGet(K, 'Ingredient', J, Ok))));
    N := MyCount(K, 'Etape');
    For J := 0 To N - 1 Do Dummy := WinSendMsg(EdLStep, LM_INSERTITEM, -1, Z(Trim(MyGet(K, 'Etape', J, Ok))));
  End;
  Dummy := WinInvalidateRect(EdCl, 0, 1);
  Dummy := WinSetActiveWindow(HWND_DESKTOP, EdFr);
  Dummy := WinSetFocus(HWND_DESKTOP, EdNom);
End;

Procedure DeleteMy;
Var K, Rc : LongInt;
Begin
  If Page <> P_MY Then
  Begin
    ShowMsg('Ouvrez d''abord une de vos recettes (section Mes recettes).', 'Supprimer', MB_OK Or MB_INFORMATION);
    Exit;
  End;
  K := PArg;
  If (K < 0) Or (K >= MyN) Then Exit;
  If EdFr <> 0 Then EditClose;
  If Not AskYes('Supprimer la recette "' + Cut(MyName(K), 60) + '" ?', 'Supprimer') Then Exit;
  TmpLen := 0;
  If Not MyReplace(K) Then Exit;
  For Rc := NSHOPFIX To NSHOPFIX + MYMAX Do ShopSel[Rc] := 0;
  Rc := SaveMy;
  If Rc <> 0 Then ShowMsg('Impossible d'''#130'crire ' + DatPath + ' (erreur ' + IStr(Rc) + ').', 'Supprimer',
                          MB_OK Or MB_ERROR);
  NHist := 0;
  GoPage(P_MINE, 0, False);
End;

Procedure EditMy;
Begin
  If Page <> P_MY Then
  Begin
    ShowMsg('Ouvrez d''abord une de vos recettes (section Mes recettes).', 'Modifier', MB_OK Or MB_INFORMATION);
    Exit;
  End;
  EditOpen(PArg);
End;

{ ==================================================================== }
{ Commandes, souris et clavier                                          }
{ ==================================================================== }

Procedure DoAction(A : LongInt);
Var K : LongInt;
Begin
  If A >= A_NAV Then GoPage((A - A_NAV) Div 1000, (A - A_NAV) Mod 1000, True)
  Else If A >= A_TIMER Then
  Begin
    TimerSet(A - A_TIMER);
    If Page <> P_TIMER Then GoPage(P_TIMER, 0, True);
  End
  Else If A >= A_UNIT Then
  Begin
    ConvUnit := A - A_UNIT;
    Rebuild;
  End
  Else If A >= A_SHOP Then
  Begin
    K := A - A_SHOP;
    If (K >= 0) And (K <= NSHOPFIX + MYMAX) Then ShopSel[K] := 1 - ShopSel[K];
    Rebuild;
  End;
End;

Procedure ShopAll(V : LongInt);
Var K : LongInt;
Begin
  For K := 0 To NSHOPFIX + MyN - 1 Do ShopSel[K] := V;
  Rebuild;
End;

Procedure Command(Id : LongInt);
Begin
  If (Id >= CM_PAGE) And (Id < CM_PAGE + NPAGEMENU) Then
  Begin
    GoPage(Id - CM_PAGE, 0, True);
    Exit;
  End;
  If (Id >= CM_MULT) And (Id <= CM_MULT + 4) Then
  Begin
    SetMult(Id - CM_MULT);
    Exit;
  End;
  Case Id Of
    CM_NEW, ID_BNEW : EditOpen(-1);
    CM_EDIT, ID_BEDIT : EditMy;
    CM_DEL, ID_BDEL : DeleteMy;
    CM_SAVEPAGE : SaveDialog(0);
    CM_SAVESHOP, ID_BSAVE :
      If ShopChosen = 0 Then
        ShowMsg('Cochez d''abord des recettes dans Outils -> Liste d'''#130'picerie.', 'Liste d'''#130'picerie',
                MB_OK Or MB_INFORMATION)
      Else SaveDialog(1);
    CM_QUIT : Dummy := WinPostMsg(Client, WM_CLOSE, 0, 0);
    CM_COPY : CopyPage;
    CM_FIND :
      Begin
        If Page <> P_ING Then GoPage(P_ING, 0, True);
        Dummy := WinSetFocus(HWND_DESKTOP, EfSearch);
      End;
    CM_BACK : GoBack;
    ID_BALL : ShopAll(1);
    ID_BNONE : ShopAll(0);
    ID_BP1 : TimerAdd(60);
    ID_BP5 : TimerAdd(300);
    ID_BM1 : TimerAdd(-60);
    ID_BSTART, CM_TSTART : TimerStart;
    ID_BZERO : TimerSet(0);
    CM_HELP :
      ShowMsg('Le sommaire '#133' gauche ouvre les pages (+ et - replient une section). Un titre soulign'#130' est ' +
              'un lien ; Ret. arr. revient en arri'#138're. Ingr'#130'dients : tapez dans Rechercher (Ctrl+F). ' +
              'Recettes -> Quantit'#130's ajuste les portions.', 'Cuisiner - Utilisation', MB_OK Or MB_INFORMATION);
    CM_ABOUT :
      ShowMsg('Cuisiner pour OS2-Zero : recettes, ingr'#130'dients et conseils de la section Cuisine de ' +
              'gladir.com, recettes personnelles, liste d'''#130'picerie, convertisseur et minuterie. ' +
              #144'crit en Pascal, compil'#130' par OS2PC.', 'A propos de Cuisiner', MB_OK Or MB_INFORMATION);
  End;
End;

Procedure OpenAll(V : LongInt);
Var K : LongInt;
Begin
  For K := 0 To 4 Do SecOpen[K] := V;
  SecOpen[PageSec(Page)] := 1;
  BuildTree;
  TreeShowSel;
  Redraw;
End;

Procedure Click(X, Yt : LongInt);
Var R, D, I, Pos0 : LongInt;
Begin
  { arbre du sommaire }
  If (X >= 8) And (X < ListX2) And (Yt >= 8) And (Yt < CYt2) Then
  Begin
    If (NR > TreeVis) And (X >= ListX2 - 1 - SBW) Then
    Begin
      D := ClickSB(Yt, 8, CYt2 - 1, NR, TreeVis, TreeTop);
      If D <> 0 Then
      Begin
        TreeTop := MaxI(0, MinI(NR - TreeVis, TreeTop + D));
        Redraw;
      End;
      Exit;
    End;
    R := TreeTop + (Yt - 10) Div ROWH;
    If (Yt < 10) Or (R < 0) Or (R >= NR) Then Exit;
    If (RKind[R] = 0) And (X < 21) Then
    Begin
      SecOpen[RSec[R]] := 1 - SecOpen[RSec[R]];
      BuildTree;
      Redraw;
      Exit;
    End;
    GoPage(RPage[R], RArg[R], True);
    Exit;
  End;
  { bande d'outils : Quantites }
  If HasStrip And ((Page = P_SPAG) Or (Page = P_CHAMP) Or (Page = P_MY)) And (Yt >= StripYt + 4) And
     (Yt < StripYt + 26) Then
  Begin
    For I := 0 To 4 Do
      If (X >= TogX(I)) And (X < TogX(I) + 28) Then SetMult(I);
    Exit;
  End;
  { contenu }
  If (X >= BoxX1) And (Yt >= CYt1) And (Yt < CYt2) Then
  Begin
    If Page = P_ING Then
    Begin
      If X >= SbX1 Then
      Begin
        If Yt < CYt1 + 4 + IngRows * ROWH Then
        Begin
          D := ClickSB(Yt, CYt1 + 2, CYt1 + 4 + IngRows * ROWH, IngN, IngRows, IngTop);
          If D <> 0 Then
          Begin
            IngTop := MaxI(0, MinI(IngN - IngRows, IngTop + D));
            RedrawContent;
          End;
        End;
      End
      Else
      Begin
        R := (Yt - CYt1 - 4) Div ROWH;
        If (Yt >= CYt1 + 4) And (R < IngRows) And (IngTop + R < IngN) Then
        Begin
          IngCur := IngTop + R;
          RedrawContent;
        End;
      End;
      Dummy := WinSetFocus(HWND_DESKTOP, EfSearch);
      Exit;
    End;
    If X >= SbX1 Then
    Begin
      D := ClickSB(Yt, CYt1 + 2, CYt2 - 1, NL, VisRows, Top);
      If D <> 0 Then Scroll(D);
      Exit;
    End;
    If Yt < CYt1 + 4 Then Exit;
    I := Top + (Yt - CYt1 - 4) Div ROWH;
    If (I < 0) Or (I >= NL) Then Exit;
    { une ligne coupee en deux appartient au meme lien }
    Pos0 := LX[I];
    Case LKind[I] Of
      K_LINK :
        If (X >= Pos0 - 12) And (X < Pos0 + Length(LTxt[I]) * 8 + 4) Then DoAction(LArg[I]);
      K_CHECK, K_RADIO :
        If (X >= Pos0 - 18) And (X < Pos0 + Length(LTxt[I]) * 8 + 4) Then DoAction(LArg[I]);
    End;
  End;
End;

Procedure EfChanged(Id : LongInt);
Var S : String; V : Double;
Begin
  If Id = ID_SEARCH Then
  Begin
    Dummy := WinQueryWindowText(EfSearch, 100, LongInt(@TxtBuf));
    S := GetZ(LongInt(@TxtBuf));
    If S = IngQuery Then Exit;
    IngQuery := S;
    FilterIng;
    If HasStrip Then InvalT(BoxX1, StripYt, CW, StripYt + STRIPH + 1);
    RedrawContent;
  End
  Else If Id = ID_CONV Then
  Begin
    Dummy := WinQueryWindowText(EfConv, 60, LongInt(@TxtBuf));
    S := GetZ(LongInt(@TxtBuf));
    ConvTxt := S;
    V := 0.0;
    If ParseNum(S, V) Then
    Begin
      ConvVal := V; ConvOk := 1;
    End
    Else ConvOk := 0;
    Rebuild;
  End;
End;

Procedure Relayout;
Var Rc : Array[0..3] Of LongInt;
Begin
  Dummy := WinQueryWindowRect(Client, LongInt(@Rc));
  CW := Rc[2]; CH := Rc[3];
  BuildTree;
  TreeShowSel;
  If Page = P_ING Then FilterIng;
  BuildPage;
  ShowStripCtl;
End;

Function MainProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Fl, Vk, Cc, K : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  MainProc := 0;
  Case Msg Of
    WM_CREATE :
      Begin
        Client := H;
        EfSearch := WinCreateWindow(H, WC_ENTRYFIELD, 0, WS_TABSTOP Or ES_AUTOSCROLL Or ES_MARGIN, 0, 0, 100, 20, H,
                                    HWND_TOP, ID_SEARCH, 0, 0);
        Dummy := WinSendMsg(EfSearch, EM_SETTEXTLIMIT, 60, 0);
        EfConv := WinCreateWindow(H, WC_ENTRYFIELD, 0, WS_TABSTOP Or ES_AUTOSCROLL Or ES_MARGIN, 0, 0, 100, 20, H,
                                  HWND_TOP, ID_CONV, 0, 0);
        Dummy := WinSendMsg(EfConv, EM_SETTEXTLIMIT, 30, 0);
        Dummy := WinSetWindowText(EfConv, Z('1'));
        For K := 0 To NBTN - 1 Do
        Begin
          Case K Of
            0 : PutZ(LongInt(@TxtBuf), 'Nouvelle recette...');
            1 : PutZ(LongInt(@TxtBuf), 'Modifier...');
            2 : PutZ(LongInt(@TxtBuf), 'Supprimer');
            3 : PutZ(LongInt(@TxtBuf), 'Enregistrer...');
            4 : PutZ(LongInt(@TxtBuf), 'Tout cocher');
            5 : PutZ(LongInt(@TxtBuf), 'Tout d'#130'cocher');
            6 : PutZ(LongInt(@TxtBuf), '+1 min');
            7 : PutZ(LongInt(@TxtBuf), '+5 min');
            8 : PutZ(LongInt(@TxtBuf), '-1 min');
            9 : PutZ(LongInt(@TxtBuf), 'D'#130'marrer');
          Else PutZ(LongInt(@TxtBuf), 'Z'#130'ro');
          End;
          Btn[K] := WinCreateWindow(H, WC_BUTTON, LongInt(@TxtBuf), WS_TABSTOP Or BS_PUSHBUTTON, 0, 0, 80, 22, H,
                                    HWND_TOP, ID_BNEW + K, 0, 0);
        End;
      End;
    WM_SIZE :
      Begin
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        If (Rc[2] <> CW) Or (Rc[3] <> CH) Then
        Begin
          Relayout;
          Redraw;
        End;
      End;
    WM_PAINT : PaintAll(H);
    WM_TIMER : TimerTick;
    WM_BUTTON1DOWN, WM_BUTTON1DBLCLK :
      Begin
        Dummy := WinDefWindowProc(H, Msg, Mp1, Mp2);
        Dummy := WinSetFocus(HWND_DESKTOP, Client);
        Click(S16(Mp1), CH - 1 - S16(Mp1 Shr 16));
        MainProc := 1;
      End;
    WM_COMMAND :
      Case Lo16(Mp1) Of
        CM_OPENALL : OpenAll(1);
        CM_CLOSEALL : OpenAll(0);
      Else Command(Lo16(Mp1));
      End;
    WM_CONTROL :
      If Hi16(Mp1) = EN_CHANGE Then EfChanged(Lo16(Mp1));
    WM_CHAR :
      Begin
        Fl := Lo16(Mp1); Cc := Lo16(Mp2); Vk := Hi16(Mp2);
        If (Fl And KC_KEYUP) <> 0 Then
          MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2)
        Else If ((Fl And KC_CTRL) <> 0) And ((Fl And KC_CHAR) <> 0) And ((Cc = Ord('f')) Or (Cc = Ord('F')) Or (Cc = 6)) Then
        Begin
          Command(CM_FIND);
          MainProc := 1;
        End
        Else If (Fl And KC_VIRTUALKEY) <> 0 Then
        Begin
          MainProc := 1;
          Case Vk Of
            VK_UP : If Page = P_ING Then IngMove(-1) Else Scroll(-1);
            VK_DOWN : If Page = P_ING Then IngMove(1) Else Scroll(1);
            VK_PAGEUP : If Page = P_ING Then IngMove(-(IngRows - 1)) Else Scroll(-(VisRows - 1));
            VK_PAGEDOWN : If Page = P_ING Then IngMove(IngRows - 1) Else Scroll(VisRows - 1);
            VK_HOME : If Page = P_ING Then IngMove(-100000) Else Scroll(-100000);
            VK_END : If Page = P_ING Then IngMove(100000) Else Scroll(100000);
            VK_BACKSPACE : GoBack;
            VK_DELETE : If Page = P_MY Then DeleteMy;
            VK_F1 : Command(CM_HELP);
          Else
            MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
          End;
        End
        Else If (Page = P_ING) And ((Fl And KC_CHAR) <> 0) And (Cc >= 32) And ((Fl And (KC_CTRL Or KC_ALT)) = 0) Then
        Begin
          { une lettre tapee dans la page : dans la zone Rechercher }
          Dummy := WinSetFocus(HWND_DESKTOP, EfSearch);
          Dummy := WinSendMsg(EfSearch, Msg, Mp1, Mp2);
          MainProc := 1;
        End
        Else MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
      End;
    WM_CLOSE :
      Begin
        CloseInput;
        EditClose;
        Dummy := WinPostMsg(H, WM_QUIT, 0, 0);
      End;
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

Procedure MAdd(Style, Id : LongInt; S : String);
Var K : LongInt;
Begin
  MW(Style); MW(0); MW(Id);
  If (Style And MIS_SEPARATOR) = 0 Then
  Begin
    For K := 1 To Length(S) Do MB(Ord(S[K]));
    MB(0);
  End;
End;

Procedure BuildMenu;
Var H0, H1 : LongInt;
Begin
  MenuLen := 0;
  H0 := MSubBegin;
  MAdd(MIS_TEXT Or MIS_SUBMENU, 100, '~Fichier');
  H1 := MSubBegin;
  MAdd(MIS_TEXT, CM_NEW, '~Nouvelle recette...');
  MAdd(MIS_SEPARATOR, 0, '');
  MAdd(MIS_TEXT, CM_SAVEPAGE, '~Enregistrer la page...');
  MAdd(MIS_TEXT, CM_SAVESHOP, 'Enregistrer la ~liste d'''#130'picerie...');
  MAdd(MIS_SEPARATOR, 0, '');
  MAdd(MIS_TEXT, CM_QUIT, '~Quitter');
  MSubEnd(H1, 6);
  MAdd(MIS_TEXT Or MIS_SUBMENU, 105, #144'~dition');
  H1 := MSubBegin;
  MAdd(MIS_TEXT, CM_COPY, '~Copier la page');
  MAdd(MIS_TEXT, CM_FIND, '~Rechercher un ingr'#130'dient' + Chr(9) + 'Ctrl+F');
  MAdd(MIS_SEPARATOR, 0, '');
  MAdd(MIS_TEXT, CM_EDIT, '~Modifier la recette...');
  MAdd(MIS_TEXT, CM_DEL, '~Supprimer la recette');
  MSubEnd(H1, 5);
  MAdd(MIS_TEXT Or MIS_SUBMENU, 106, '~Affichage');
  H1 := MSubBegin;
  MAdd(MIS_TEXT, CM_PAGE + P_HOME, 'A~ccueil');
  MAdd(MIS_TEXT, CM_PAGE + P_MEALS, '~Liste des recettes');
  MAdd(MIS_TEXT, CM_PAGE + P_SPAG, 'Sauce '#133' ~spaghetti');
  MAdd(MIS_TEXT, CM_PAGE + P_CHAMP, 'Sauce aux c~hampignons');
  MAdd(MIS_TEXT, CM_PAGE + P_ING, '~Ingr'#130'dients');
  MAdd(MIS_TEXT, CM_PAGE + P_ANNEX, 'A~nnexe');
  MAdd(MIS_TEXT, CM_PAGE + P_MINE, '~Mes recettes');
  MAdd(MIS_SEPARATOR, 0, '');
  MAdd(MIS_TEXT, CM_BACK, 'Page ~pr'#130'c'#130'dente' + Chr(9) + 'Ret. arr.');
  MAdd(MIS_TEXT, CM_OPENALL, '~Tout d'#130'plier');
  MAdd(MIS_TEXT, CM_CLOSEALL, 'Tout ~replier');
  MSubEnd(H1, 11);
  MAdd(MIS_TEXT Or MIS_SUBMENU, 107, '~Recettes');
  H1 := MSubBegin;
  MAdd(MIS_TEXT, CM_MULT + 0, 'Quantit'#130's x'#171' (~moiti'#130')');
  MAdd(MIS_TEXT, CM_MULT + 1, 'Quantit'#130's x~1');
  MAdd(MIS_TEXT, CM_MULT + 2, 'Quantit'#130's x~2');
  MAdd(MIS_TEXT, CM_MULT + 3, 'Quantit'#130's x~3');
  MAdd(MIS_TEXT, CM_MULT + 4, 'Quantit'#130's x~4');
  MAdd(MIS_SEPARATOR, 0, '');
  MAdd(MIS_TEXT, CM_NEW, '~Nouvelle recette...');
  MAdd(MIS_TEXT, CM_EDIT, 'M~odifier la recette...');
  MAdd(MIS_TEXT, CM_DEL, '~Supprimer la recette');
  MSubEnd(H1, 9);
  MAdd(MIS_TEXT Or MIS_SUBMENU, 108, '~Outils');
  H1 := MSubBegin;
  MAdd(MIS_TEXT, CM_PAGE + P_SHOP, '~Liste d'''#130'picerie');
  MAdd(MIS_TEXT, CM_PAGE + P_CONV, '~Convertisseur de mesures');
  MAdd(MIS_TEXT, CM_PAGE + P_TIMER, '~Minuterie');
  MAdd(MIS_SEPARATOR, 0, '');
  MAdd(MIS_TEXT, CM_TSTART, '~D'#130'marrer ou arr'#136'ter la minuterie');
  MSubEnd(H1, 5);
  MAdd(MIS_TEXT Or MIS_SUBMENU, 200, 'A~ide');
  H1 := MSubBegin;
  MAdd(MIS_TEXT, CM_HELP, '~Utilisation' + Chr(9) + 'F1');
  MAdd(MIS_SEPARATOR, 0, '');
  MAdd(MIS_TEXT, CM_ABOUT, '~A propos de Cuisiner');
  MSubEnd(H1, 3);
  MSubEnd(H0, 6);
  MenuHw := WinCreateMenu(Frame, LongInt(@MenuT));
End;

{ ==================================================================== }
{ Programme principal                                                   }
{ ==================================================================== }

Var
  FrFl, Sw, Sh, Ww, Wh, K, D, Mp, Hdc, StartPage : LongInt;
  Arg, Q : String;

BEGIN
  Page := P_HOME; PArg := 0; Top := 0; NL := 0; Mult := 1; NHist := 0; TreeTop := 0;
  IngCat := 0; IngN := 0; IngTop := 0; IngCur := 0; IngQuery := '';
  InFr := 0; InCl := 0; InEf := 0; EdFr := 0; EdCl := 0; MenuHw := 0; Client := 0; CW := 624; CH := 420;
  TmRun := 0; TmLeft := 0; TmAlarm := 0; TmDone := 0; TmTimer := 0; InModal := 0;
  ConvUnit := 0; ConvVal := 1.0; ConvOk := 1; ConvTxt := '1';
  Dither := 0; Bpp := 0;
  For K := 0 To 4 Do SecOpen[K] := 1;
  For K := 0 To NSHOPFIX + MYMAX Do ShopSel[K] := 0;
  StartPage := P_HOME; Q := '';
  For K := 1 To ParamCount Do
  Begin
    Arg := ParamStr(K);
    If (UpStr(Copy(Arg, 1, 6)) = '/PAGE:') And (Length(Arg) >= 7) Then
    Begin
      D := 0;
      For Mp := 7 To Length(Arg) Do
        If (Arg[Mp] >= '0') And (Arg[Mp] <= '9') Then D := D * 10 + Ord(Arg[Mp]) - 48;
      If D < NPAGEMENU Then StartPage := D;
    End
    Else If UpStr(Copy(Arg, 1, 5)) = '/ING:' Then
    Begin
      Q := Copy(Arg, 6, 60);
      StartPage := P_ING;
    End;
  End;
  { repertoire du programme : fichier des recettes personnelles }
  ExeDir := ParamStr(0);
  K := Length(ExeDir);
  While (K > 0) And (ExeDir[K] <> '\') Do Dec(K);
  ExeDir := Copy(ExeDir, 1, K);
  If ExeDir = '' Then ExeDir := 'C:\';
  DatPath := ExeDir + 'CUISINER.DAT';
  { fichiers exportes : C: si ce n'est pas le CD-ROM, sinon D: }
  DefDir := 'C:\';
  D := 0; Mp := 0;
  Dummy := DosQueryCurrentDisk(LongInt(@D), LongInt(@Mp));
  If (KDisk(12, 0, 0) = 2) And Bit(Mp, 3) Then DefDir := 'D:\';
  InitNorm;
  InitIngredients;
  InitImages;
  LoadMy;
  Hab := WinInitialize(0);
  Hmq := WinCreateMsgQueue(Hab, 64);
  Dummy := WinRegisterClass(Hab, Z('CUISINER'), LongInt(@MainProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('CuInput'), LongInt(@InputProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('CuEdit'), LongInt(@EditProc), 0, 0);
  FrFl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_SIZEBORDER Or FCF_MINBUTTON Or FCF_MAXBUTTON Or FCF_TASKLIST;
  Frame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@FrFl), Z('CUISINER'), Z2('Cuisiner'), 0, 0, 0, LongInt(@Client));
  BuildMenu;
  { 16 couleurs : vignettes tramees }
  Hdc := 0;
  If Client <> 0 Then Hdc := WinOpenWindowDC(Client);
  If Hdc <> 0 Then
    If DevQueryCaps(Hdc, 16, 1, LongInt(@Bpp)) = 0 Then Bpp := 0;
  If (Bpp > 0) And (Bpp <= 4) Then Dither := 1;
  IngQuery := Q;
  If Q <> '' Then Dummy := WinSetWindowText(EfSearch, Z(Q));
  Sw := WinQuerySysValue(HWND_DESKTOP, 20); Sh := WinQuerySysValue(HWND_DESKTOP, 21);
  Ww := MinI(Sw, 636); Wh := MinI(Sh, 472);
  If Sw >= 800 Then Ww := 700;
  If Sh >= 600 Then Wh := 540;
  Dummy := WinSetWindowPos(Frame, HWND_TOP, MaxI(0, (Sw - Ww) Div 2), MaxI(0, (Sh - Wh) Div 2), Ww, Wh,
                           SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE);
  Relayout;
  GoPage(StartPage, 0, False);
  While WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) <> 0 Do Dummy := WinDispatchMsg(Hab, LongInt(@Qmsg));
  If TmTimer <> 0 Then Dummy := WinStopTimer(Hab, Client, 1);
  Dummy := WinDestroyWindow(Frame);
END.
