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
  marinades, conseils generaux, congelation des aliments). S'y ajoute une
  recette de l'auteur absente du site, le pate a la viande (pate brisee et
  garniture de porc hache a la soupe a l'oignon), avec six photos des
  etapes ; sa page est ecrite dans TOOLS/MKCUISIN.PY. Le texte (page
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
    de la sauce et du pate a la viande, 96 x 128 pour leur photo), un
    caractere par point dans une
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
    Pate a la viande   meme presentation que les sauces (cuisson,
                       ingredients de la pate et de la garniture, trois
                       etapes avec photos, conservation) ; il est aussi
                       dans la liste d'epicerie et la minuterie (45 min) ;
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
  d'epicerie, 8 convertisseur, 9 minuterie, 10 outils, 13 pate a la
  viande) ; /ING:texte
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
  P_CONV = 8; P_TIMER = 9; P_TOOLS = 10; P_DOC = 11; P_MY = 12; P_PATE = 13;
  NPAGEMENU = 11;
  { documents du flux de texte }
  D_MEALS = 0; D_SPAG = 1; D_CHAMP = 2; D_ANNEX1 = 3; D_PATE = 9;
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
  NSHOPFIX = 24;              { 21 repas + 2 sauces + pate a la viande }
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
  TXLEN = 192039;
  NTXP = 757;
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
    'tre au cong'#130'lateur.'#1'DDerni'#138're mise '#133' jour : Samedi, le 4 octobre 2025'#1'TP'#131't'#130' '#133' la viande'#1'IM'#1'PLes p'#131't'#130's '#133' la viande maison sont un d'#130'licieux mets traditionnel qu'#130'b'#130'cois, particuli'#138'rement appr'#130'ci'#130' durant le temps des F'#136'tes. Compos'#130's d''une p'#131'te tendre et feu',
    'illet'#130'e et d''une garniture de porc hach'#130' assaisonn'#130'e '#133' la soupe '#133' l''oignon, ils peuvent '#136'tre servis en repas principal ou accompagn'#130's de l'#130'gumes et de marinades.'#1'HCuisson'#1'LTemps de cuisson : 45 minutes'#1'LTemp'#130'rature du four : 400 '#248'F (205 '#248'C)'#1'HIngr'#130'dients ',
    'de la p'#131'te'#1'Q6 tasses de farine tout usage'#1'Q1 livre de graisse v'#130'g'#130'tale ou de saindoux (454 g la livre)'#1'Q2 tasses d''eau froide'#1'Q1 cuill'#138're '#133' soupe de poudre '#133' p'#131'te'#1'Q'#172' de cuill'#138're '#133' th'#130' de sel'#1'HIngr'#130'dients de la garniture'#1'QPorc hach'#130#1'Q1 sachet de pr'#130'parati',
    'on pour soupe '#133' l''oignon'#1'IN'#1'HPr'#130'paration de la p'#131'te'#1'PDans un grand bol, m'#130'langer la farine, la poudre '#133' p'#131'te et le sel. Incorporer progressivement la graisse '#133' la farine '#133' l''aide d''un coupe-p'#131'te ou d''une fourchette, jusqu'''#133' l''obtention d''une texture gran',
    'uleuse. Ajouter graduellement l''eau froide tout en m'#130'langeant jusqu'''#133' ce que la p'#131'te forme une boule homog'#138'ne. '#144'viter de trop travailler la p'#131'te afin de conserver sa tendret'#130'. Sur une surface l'#130'g'#138'rement enfarin'#130'e, abaisser la p'#131'te '#133' l''aide d''un rouleau '#133,
    ' p'#131'tisserie.'#1'IO'#1'HPr'#130'paration de la garniture'#1'PDans une grande po'#136'le, faire cuire le porc hach'#130' '#133' feu moyen en remuant r'#130'guli'#138'rement afin de bien '#130'mietter la viande. Ajouter le contenu du sachet de pr'#130'paration pour soupe '#133' l''oignon et m'#130'langer soigneuseme',
    'nt afin de r'#130'partir les assaisonnements. Poursuivre la cuisson jusqu'''#133' ce que le porc soit enti'#138'rement cuit. Retirer du feu et laisser ti'#130'dir la pr'#130'paration avant de garnir les p'#131't'#130's.'#1'IPQ'#1'HAssemblage et cuisson des p'#131't'#130's'#1'PPr'#130'chauffer le four '#133' 400 '#248'F (20',
    '5 '#248'C). D'#130'couper des portions de p'#131'te et les d'#130'poser dans de petits moules '#133' tarte en aluminium. Remplir chaque moule avec la pr'#130'paration de porc, puis recouvrir d''une seconde abaisse de p'#131'te. Presser les contours '#133' l''aide d''une fourchette afin de bien sc',
    'eller les deux abaisses. Retirer l''exc'#130'dent de p'#131'te et pratiquer deux petites incisions sur le dessus de chaque p'#131't'#130' pour permettre '#133' la vapeur de s'''#130'chapper pendant la cuisson. Enfourner pendant environ 45 minutes, ou jusqu'''#133' ce que la cro'#150'te soit bien ',
    'dor'#130'e. Laisser reposer quelques minutes avant de servir.'#1'IRS'#1'HConservation'#1'PLes p'#131't'#130's '#133' la viande se conservent au r'#130'frig'#130'rateur pendant 3 '#133' 4 jours ou au cong'#130'lateur pendant environ 2 '#133' 3 mois. Leur format individuel permet de les r'#130'chauffer facilement ',
    'selon les besoins.'#1'DDerni'#138're mise '#133' jour : Lundi, le 21 d'#130'cembre 2026'#1'Abricot'#2'Apricot'#2'Albaricoque'#2'Prunus armeniaca'#2#5'un fruit '#133' noyau '#133' chair douce et juteuse, appr'#130'ci'#130' pour sa saveur sucr'#130'e et l'#130'g'#138'rement acidul'#130'e.'#2'A'#1'Abricots s'#130'ch'#130's'#2'Dried apricots'#2'Albaric',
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
  NDOC = 10;
  DocOff : Array[0..NDOC] Of LongInt = (0, 2284, 5357, 6938, 9407, 15552, 22113, 27602, 32636, 35630, 38170);
  NING = 946;
  IngOff : Array[0..NING] Of LongInt = (
    38170, 38316, 38497, 38705, 38866, 39035, 39187, 39358, 39482, 39664, 39859, 40067,
    40266, 40447, 40639, 40846, 41014, 41157, 41396, 41572, 41710, 41870, 42068, 42276,
    42471, 42630, 42840, 42996, 43147, 43277, 43496, 43654, 43812, 43968, 44160, 44340,
    44521, 44705, 44880, 45053, 45258, 45433, 45575, 45761, 45939, 46100, 46274, 46437,
    46617, 46815, 47006, 47204, 47384, 47537, 47713, 47877, 48053, 48201, 48398, 48559,
    48729, 48933, 49106, 49256, 49447, 49634, 49790, 49965, 50130, 50278, 50451, 50634,
    50784, 50945, 51113, 51317, 51476, 51622, 51773, 51946, 52129, 52360, 52550, 52709,
    52882, 53052, 53273, 53440, 53651, 53836, 53985, 54135, 54304, 54483, 54698, 54890,
    55064, 55242, 55415, 55586, 55777, 55961, 56101, 56246, 56401, 56592, 56758, 56927,
    57079, 57229, 57405, 57588, 57738, 57877, 58034, 58197, 58392, 58564, 58802, 58964,
    59179, 59304, 59468, 59645, 59845, 60042, 60198, 60380, 60591, 60750, 60929, 61102,
    61301, 61500, 61630, 61825, 61987, 62145, 62300, 62497, 62660, 62828, 62984, 63149,
    63285, 63447, 63634, 63806, 63964, 64134, 64288, 64463, 64615, 64775, 64941, 65093,
    65242, 65410, 65585, 65735, 65911, 66103, 66356, 66481, 66646, 66793, 66946, 67109,
    67304, 67451, 67612, 67792, 67978, 68108, 68277, 68439, 68587, 68713, 68879, 69027,
    69180, 69355, 69532, 69704, 69877, 70046, 70225, 70387, 70540, 70683, 70901, 71055,
    71191, 71361, 71546, 71745, 71862, 72002, 72170, 72328, 72491, 72652, 72783, 72974,
    73173, 73322, 73473, 73649, 73786, 74000, 74136, 74306, 74476, 74627, 74782, 74973,
    75173, 75372, 75553, 75774, 75953, 76115, 76271, 76410, 76571, 76763, 76915, 77104,
    77250, 77410, 77588, 77750, 77896, 78043, 78200, 78370, 78558, 78746, 78928, 79099,
    79247, 79447, 79622, 79766, 79902, 80062, 80255, 80393, 80556, 80758, 80926, 81109,
    81260, 81437, 81600, 81836, 81995, 82152, 82288, 82446, 82606, 82751, 82896, 83109,
    83292, 83446, 83620, 83813, 83994, 84126, 84312, 84486, 84674, 84855, 85040, 85220,
    85414, 85537, 85680, 85844, 85970, 86127, 86291, 86437, 86598, 86765, 86958, 87116,
    87281, 87450, 87613, 87785, 87939, 88121, 88285, 88475, 88670, 88802, 88943, 89119,
    89333, 89481, 89651, 89798, 89929, 90067, 90229, 90358, 90511, 90707, 90836, 90996,
    91157, 91311, 91474, 91665, 91876, 92003, 92173, 92354, 92552, 92715, 92850, 92990,
    93179, 93337, 93511, 93683, 93852, 94018, 94190, 94389, 94534, 94709, 94852, 94965,
    95114, 95254, 95412, 95574, 95730, 95891, 96046, 96200, 96385, 96545, 96711, 96886,
    97043, 97194, 97348, 97539, 97704, 97897, 98058, 98209, 98356, 98507, 98696, 98855,
    99001, 99155, 99299, 99485, 99627, 99779, 99944, 100101, 100258, 100419, 100570, 100712,
    100900, 101086, 101261, 101433, 101607, 101765, 101939, 102070, 102227, 102394, 102556, 102681,
    102856, 103016, 103165, 103334, 103526, 103697, 103889, 104082, 104247, 104424, 104641, 104821,
    104965, 105135, 105311, 105511, 105673, 105891, 106049, 106231, 106406, 106565, 106734, 106939,
    107093, 107270, 107463, 107652, 107825, 108012, 108179, 108322, 108554, 108731, 108870, 108978,
    109174, 109309, 109460, 109602, 109764, 109923, 110068, 110216, 110354, 110541, 110689, 110821,
    110948, 111105, 111209, 111359, 111511, 111671, 111839, 112011, 112167, 112323, 112498, 112686,
    112890, 113087, 113239, 113386, 113592, 113736, 113848, 113996, 114149, 114318, 114499, 114640,
    114816, 114999, 115178, 115372, 115539, 115712, 115829, 116017, 116171, 116346, 116544, 116734,
    116893, 117092, 117238, 117405, 117576, 117754, 117894, 118041, 118212, 118353, 118507, 118649,
    118814, 118938, 119078, 119279, 119452, 119602, 119739, 119906, 120065, 120220, 120348, 120508,
    120705, 120855, 121021, 121210, 121339, 121483, 121614, 121771, 121926, 122071, 122268, 122457,
    122658, 122836, 123038, 123190, 123350, 123525, 123699, 123899, 124069, 124250, 124414, 124536,
    124697, 124853, 125017, 125182, 125294, 125424, 125581, 125696, 125857, 126002, 126178, 126323,
    126495, 126663, 126864, 127040, 127202, 127385, 127571, 127761, 127920, 128108, 128265, 128393,
    128545, 128730, 128867, 129066, 129212, 129372, 129513, 129667, 129822, 129985, 130186, 130371,
    130507, 130662, 130813, 130986, 131140, 131302, 131459, 131642, 131816, 132025, 132178, 132368,
    132515, 132667, 132827, 132969, 133160, 133369, 133552, 133690, 133861, 134034, 134186, 134381,
    134508, 134654, 134789, 134913, 135026, 135183, 135354, 135518, 135665, 135812, 135973, 136124,
    136278, 136454, 136585, 136769, 136931, 137077, 137249, 137425, 137584, 137741, 137895, 138038,
    138233, 138424, 138585, 138730, 138872, 138989, 139150, 139295, 139442, 139594, 139767, 139951,
    140096, 140275, 140437, 140615, 140766, 140918, 141098, 141302, 141521, 141703, 141898, 142086,
    142277, 142455, 142576, 142686, 142812, 142955, 143082, 143204, 143335, 143451, 143587, 143766,
    143952, 144137, 144332, 144446, 144574, 144705, 144912, 145093, 145255, 145399, 145579, 145726,
    145861, 145981, 146095, 146257, 146370, 146499, 146632, 146782, 146934, 147046, 147186, 147317,
    147442, 147606, 147766, 147896, 148012, 148229, 148447, 148591, 148790, 148915, 149080, 149215,
    149359, 149500, 149641, 149774, 149931, 150104, 150246, 150379, 150507, 150672, 150795, 150973,
    151121, 151298, 151436, 151582, 151728, 151870, 152019, 152213, 152371, 152553, 152738, 152876,
    153045, 153211, 153372, 153540, 153704, 153858, 154000, 154102, 154226, 154375, 154529, 154639,
    154788, 154937, 155095, 155259, 155422, 155568, 155719, 155884, 156084, 156282, 156421, 156608,
    156742, 156894, 157036, 157173, 157320, 157455, 157568, 157695, 157833, 157941, 158077, 158206,
    158351, 158498, 158638, 158773, 158910, 159071, 159220, 159382, 159487, 159643, 159773, 159928,
    160096, 160273, 160463, 160664, 160799, 160975, 161140, 161315, 161443, 161604, 161738, 161948,
    162125, 162323, 162449, 162622, 162761, 162913, 163023, 163194, 163346, 163516, 163632, 163808,
    163968, 164113, 164261, 164418, 164575, 164702, 164862, 164995, 165187, 165343, 165525, 165655,
    165817, 165966, 166177, 166336, 166511, 166635, 166785, 166940, 167141, 167309, 167440, 167640,
    167787, 167926, 168130, 168297, 168441, 168626, 168804, 168948, 169111, 169298, 169480, 169662,
    169816, 169947, 170110, 170260, 170409, 170575, 170706, 170822, 170956, 171129, 171294, 171499,
    171677, 171856, 172007, 172175, 172365, 172505, 172635, 172785, 172948, 173115, 173285, 173450,
    173613, 173772, 173932, 174137, 174289, 174435, 174580, 174727, 174852, 175015, 175177, 175355,
    175517, 175679, 175843, 175991, 176170, 176304, 176485, 176652, 176831, 177007, 177181, 177352,
    177508, 177721, 177904, 178051, 178205, 178344, 178476, 178601, 178747, 178921, 179089, 179261,
    179459, 179656, 179827, 179979, 180137, 180344, 180531, 180716, 180852, 180997, 181117, 181284,
    181442, 181596, 181721, 181864, 181985, 182120, 182269, 182399, 182608, 182714, 182858, 182994,
    183141, 183315, 183516, 183669, 183778, 183916, 184072, 184224, 184377, 184510, 184658, 184798,
    184941, 185107, 185295, 185444, 185580, 185694, 185892, 186094, 186244, 186359, 186503, 186623,
    186755, 186884, 187008, 187143, 187289, 187473, 187668, 187846, 187966, 188129, 188294, 188511,
    188639, 188804, 188964, 189118, 189280, 189432, 189573, 189712, 189865, 190056, 190183, 190312,
    190499, 190668, 190827, 190970, 191109, 191275, 191417, 191555, 191729, 191879, 192039);
  NIMG = 36;
  ImgW : Array[0..NIMG - 1] Of LongInt = (96, 96, 96, 96, 96, 96, 96, 96, 96, 96, 96, 96, 96, 96, 96, 96, 96, 96, 96, 96, 96, 72, 72, 72, 72, 72, 72, 72, 72, 96, 72, 72, 72, 72, 72, 72);
  ImgH : Array[0..NIMG - 1] Of LongInt = (72, 72, 72, 72, 72, 72, 72, 72, 72, 72, 72, 72, 72, 72, 72, 72, 72, 72, 72, 72, 128, 96, 96, 96, 96, 96, 96, 96, 96, 128, 96, 96, 96, 96, 96, 96);
  ImgOff : Array[0..NIMG] Of LongInt = (0, 6912, 13824, 20736, 27648, 34560, 41472, 48384, 55296, 62208, 69120, 76032, 82944, 89856, 96768, 103680, 110592, 117504, 124416, 131328, 138240, 150528, 157440, 164352, 171264, 178176, 185088, 192000, 198912, 205824, 218112, 225024, 231936, 238848, 245760, 252672, 259584);
  NPAL = 92;
  PalRgb : Array[0..NPAL - 1] Of LongInt = (
    $FFFFFF, $F7F5E7, $F3E0A1, $EDF7F8, $E1EBEE, $F2ECD9, $E5E3DA, $D7DEE2, $EFE4C3, $DED9CB,
    $DFD1B4, $EECC83, $E8BC68, $BBD5EB, $CED2D4, $D0CDC4, $CBC3B3, $DEC59C, $BCC2C6, $C8B99F,
    $D3B985, $B8B5B1, $9CAFC4, $D9A66E, $C4A87D, $DCA650, $BDAC91, $C49E65, $ACA8A3, $A49C92,
    $B29E7F, $B5A74F, $AE946F, $F1882D, $C88B4C, $B58A5B, $9F907D, $A17E58, $DD661A, $C08531,
    $AE7945, $AF6A31, $8A9AA6, $8C8D8B, $A08867, $918474, $9B8F42, $8D7A64, $91754E, $9A6650,
    $977E21, $99683B, $7B7E7E, $7F6F5A, $5C7891, $6F6E6A, $836649, $7D7433, $6B6050, $575F62,
    $B35B19, $9A5B2B, $8C5839, $8E5124, $775A3D, $64523F, $834E2D, $71611E, $984A14, $87451B,
    $7A4323, $B22F16, $7F390E, $67472E, $6E381B, $6B290A, $52504A, $5C4E18, $504335, $593520,
    $05208E, $383D40, $493B11, $40342A, $54240D, $2F2923, $39260D, $441003, $221E1B, $261205,
    $12100F, $070303);
  PXLEN = 259584;
  NPXP = 1022;
  PXP : Array[0..NPXP - 1] Of String[255] = (
    '~o9Qckkk``g`jjowttwtttobmbNswa_YEPks~D9DFFRaalhhhGGCaNVoVbwtojbbj[abbbaaaajliiixxEtzzjbjbpoptoj;P4;;99OSdTTOjwjtpotutpombX>bpaTaFPcag52ARFFRQglhhCC8RUP[P[objojbjP[aYbbjjjjlllxl9!V~zpoptttupbpP;9DF<8@OSZOdgztpottttvumo[LbwcYgYYkcd259FDFFRclhh8hhRU[[Ptjjjo',
    'botX>RNajbjojpxx_4+2!tztxtjtxvyvjEA<<O@@8OSQSZQkwtuobtptomumN[pjacaangj8<5DMDRcllhh8hhRXX[ozjoptpxtVPMPaYYbapjuc?888#+~zzzvuywh]b>?D@Q8@OOZSQOZdpzvttxtto[mb\Xppaja_apc55;RFRccklhhChCmpXtxvpttxvvb[VbpjV;YYVa_M<892+#E~z~zzxhG88LAMDd<@OSTddZsnnszzuttpombUbp',
    'vpjpjnYun8;D__cg_ThhhhCjvpoxyutxtxojXbpupjP1RaPRVF98;24+!6(Lmxihh88UAEM@5OSZOOZddnnsnwzvppo[booxttpbwwawzF9RYajdkslhhhjrppvxtvxvpombUmyubcE0MpgaRDA89894+)/3_lhhh8j|AADOOOOddZOZSOdsnnzzyuoXR\utusswz|zz~p?Q_acjs~khhptpptxyxyutjopvXx|p__?0PRjgRD<9?8?4++>Yll',
    'hhG8yzAEMA9OOOdnZSSOdnssswzzxobovtwvwtwwzz|~_Vaadjswl_lxbptvxvzxtttt\u\|zj_cE&EVajRAD8A9;4+4lllhlhhGybAMA9OOQOddSZSOZdnnnnsvyxtxvwtwwzwywvwyzwzswoQnlhxjbpuvyvzy[xmp\bp|vRYgP;EaucF<D9A842;RlulhhhCGgtMM@ZOZSZSdZSOS@OZZmdmnmtttzz|~zzzzwxzz~z|wssZYukxgptvxxt',
    'zxommmpmozvR_a?ERjjaF<D;8;482RkllhlDhh8h@9OZZZOZSZOZdO@@OOZrssswswzwmw~~zzvvutxswzsnnQnuppoxxyvvzypxtomjtzpaTYMNjjjYF8848A8;8RllhlRChhhROOOZZSZSZZddSOOOdOnnZsydEn~m#3PbzxxvpsssnwwndYQpwpuvyxttxtttpvRLxvpaQYQYpjaYA9D8;924+8llhhChhCgyZOZZZZZZZSZdSZdnndZO@@',
    'K>O[wU//6>ozxtsnnnwswsdZZaswzzx|uvtux[Xtp\pvpbjRYjY_aTA8D8+928RRlhlRhhhhyvZOZZZZZSZSddOZ@O@KO@.6;1U?dL#=[txzpsnsdnsssssswzwwswzabzopxoptum[RbpjajYQaaQF98D8;22RhlhhhhR_qvtOE+9@OOZOOO5)$010*4445441=o7=[xxxtwnnnnnwswwnwwswsndF9?abboto[RR!#0aYYY;YpaQD?DR822_',
    'klhhRhRompuv95;@ONOO@9""%!&10(+541511Om=VotpoppsdnnswssssssssnZQF?5?abbYRP9C2 %PP?>1?jjQAD9*?;lulhkhhompoottZ@dndd95A955+)&*+**+*114UnmN[pjbRrpnndnwssssysysnOOZZA;9QabYM95"2!!;;04E?Ma_FA2E_kxulhhRXmpmpmpt@OssnsO2@@552+&!=++10+1@dwZ6V[bR\bxndnwyswsnsssysn',
    'ZddF<9AAFQA5,8%!!1*/=N6?YEMEMgkR>Rll_>(>xrottoOnnnssdO2@?555));0//014ZmsU/=LXmRruYdyw|wssssssysynZFMF<5<MF<85C2 %>4=!106Q???00/=6$6cE0(3LjtppodnnnnZZd@?@@955@L$$(0Ln\[zU&(3=[tzoZswsssnssnsnysnndZMQZ?9D@98959) 1M; (1MYM?;;1!06$1=16($(UPoxtddnnndnnd@@@@?45',
    'nN!3Zop[6wx==6/PzojwsssssndssnnsvZmn[OYQMOMA555225!%?1*0EFMAMM46!$1*10$/&(6(#3UPd@ZnnndO@@2"15@4Or*#PPbuKXp~wX=>aMZsssssnddnddnZXOXnsVZFQYFQO?99524?9$1MMPFA;;44%#0*01$$$*6&#$3/A@OZZOOO@@52"&55;@1*NwtxbbL[xyjoYFZ?OdssndnnZdZdZUZdsdPFZZAFjD994;4;4*&4MQ?;4;',
    '91&#!$1/*$&(&$$#(=@OOO@OOOOOd"&!@ZO4@Zn>PpX>($>jbnjdE;4NsnndndOZZdUOZnQMFQFYFFQA?9?<9?<401MM?2;42&#0$!($41/(&61(#$ZZZOOOSS@S@)!!1Z@$=yO?N[V6336PQPOZA@>nndnddZdZZnOXZdZZYQQM;MFFMDOAFQ;0?FF?;+??0*%&##$#*N?&$*41&#SSOOTSO:9,,"!!4@$$)Z@ZZob>66LNPMMOM?ZZZddZZn',
    'ZOZOXZZENbdaA??AFFZAAFM91!;_QD+*?9;+&&!(##&1E;6&(1&$dd@<@<8@,,",%)*4%%*ZO?mdOE=Lb>PQON9VZVZZOZnZOZnZXZX)VsYjMA;QMFYQAA9;A14QDM?A?40%*10*&!($;E;;;10$SddO@,@@OO,@*))@+6=Z@+OnO9E>63EbVAPyZZZZOZZZZdZnO[d>?PXaFQFYFAYdQTA+4F?A&$4A?;*040+&*$ (1>A>;61*dSdnnO@O@5',
    '""&#&s@3[dE)4dOZO60LbooZnbZOO[vsZZZmdrn[ZE+>PMaYQQQM<MMF?49A%10#!?MA49441*$& 0;1??>410SdddSdd<5,"5!!EZ=[pZO45dZO-@Lm[o[VNO[Z[dsmZmnmdmd[YF?P?;MAMQFMAAQD4AFY!&;11E+*/0?+&&* 0PN&0PA>41ddSdZZnZZ@@@%PVUbwaO?5+5@5@UXL[tPMPmZbd[OVZZZZon[ZajMA1(AAFQMAF<?12A??*0',
    'AM?;!*401*&($ =46=11?E;;SO@?@ZZnwnZ@ZO>@Os?)"4@ZZOOULXtb?[baab[[VVm[o;EzsjE0&/43AAPQQFAA4+M94+ 0?;4?44;0!$&# 1=0*N1/1EE>@Vd;45OdO@OnyO?OAZ))&1OsZZd\XobEEabPVnbZVbnnZ@%OZM?;*#/;YQQQFQFAA9M;4+$ /0$??640 &!(#04/&=1E?EE=?2)"ZZZO@@LdsdO@O+";+@ynO@nrZXEMM[jaos',
    'jtopdZS@OZOOOMM/&MFYYFDFFA99?A;20!*$&;?140&(*&#&$#&>VPM1?0?;"*4ZZOZdZdsdZZZZnd+OnssZdnWOXNNPa[VPaxtF;+@ZdSZZZOE46QAQQFQFAA4&19?+40 #0?A?;;1*(&#01/(&P?=460O?9++;5OZZnyyZZZZ[55454@OZO@LZZPQVQPPawxz"$(OZZZZOd@41;FAMAAFFM<A+$4A444  &>??;;11/! #04/ ;>=43&A955',
    '1+0;Zsy|wdZEOn@5@@5@=@@@@OZZ@@dnwxxz4);ZnZdZOSO44;P??;A?MAFM990+?42* #&#;?;;1&0&$#;P4(*N;(#69@2@"+"1Z|yw|dO@ZmOO@@5@@OOZZnns,@dywtx[1>OdddnddOO;@LO;/1?AMDMFQA51994&&&#001?;6!(0*&*1316430$6AA@E5"5ZyyzssbZONZZZO@,@ZZZnnddnOOszuxt*2ZsnndndZO@K4O=;400AFFATQF',
    'MA9;;*&! 11*6114$1;=*#(0>!#/30A@M52"Z~zwzsQZnMOmmd@@,@rdndnZZZOn|wtuxtVdnZdnnZ@Z7@3O3(?0#?MFAMFFTAF* 0%*/ ;=01%6?1&40$&>;(!#((A?992;zusstsdajZwwsn"@@@OZZdndZ@dywwtptxzsddnnZ@K@71>@/(&1/1M?ADA?M951!&***# $100;*$$16&;E;6* /(MA9;"Zxlpww[[sjantod@O@@OO1OndZd',
    'yywupppvpsnddZOOOO@@L4/**>4MQM?A??54;4+*0*!#(1;1061&/0;$1E643#/6AAMO4axcgxpNjzbQAF[Z@@@@@d;UnnnsswvwtpvxoddnZOK@ZZOK@6=#*11EFQAAAQF95;+0+$# 6A;4&*0$&#6/1>11&$*3;?9EAslflxYNwzzZAQbO@@@@@ZZZmZZrnnyxxtujnnZdZ;@OZZL@3/*1=06AAQMAAAD?99?1+!$!#0;111#!&$#/0=;0#(',
    '3399;@OxikluNVwsdaQZOO-@-,@@OO6@OOrn|zojoZnnQOnO7Z7./=6(*614;PFMF?AMD?999;+**##$*1;0$06* 46;>1$(3/A;;MbxhlkuyzpaYZQMM@@@,-@@15;43>nsnoYNNssnQZZnsZ406@100$1=4;QQMAA9AA?9491%%#!&6?1&#14$&VPE>6$/6>A?;Qojgkxyz~vYQMOOO@@-,-@,5OO54ZmmZ[NPVNLbdPZZ|nO0/Z0*=*4>=?',
    'MMFA?AFAA9;421& &1*!1/!/!#1VZ>MN60>N;?;EA;>bzzzwzY@AMOM@@O@@@,@@@@On>61666>*#VwZ4m|ZN@>O6$464104MPYM9A9?A99;;44!#0&$#*$&$#6PP?>M?PN6;+?jPY[YaYYYwj?OPOO5@-@@-@@1OOXnL$&1=4>00=Nbb|w[ME?1(4>&11&=?QTYA?9?DQ;2?+44**0& !&#&3EPPPE[[VV=14npxxxVYYQQnwMOQOO@,,@@,@',
    'O@OUOZZ(&*0440>;14[wsaQ4*0E??116*;EMdaFA;9M?;9+04944***$*/*>E?PE;>;NN0+EbbobopaabaswZZZZM@,@S-@d@@OOdZm1(1=E616116??bZV;**d>*;1116AQF?M?999AAD;4?9;+&*0*#&61=;N=13$=N6MMj[a[jtobP[Pon[ns@@@O-@OOOO@ZOnw;*6Ej1*+1+1;;EbnEA0*AM>11N;?FFMADMF;<;4A?9?910&&$!($$0=',
    ';>;6&&=6MVxpupptuoAA*6PnssO@@@5OOOZOOOO;LnP;;M1&0**01=;dbAPP;?E+10A>1MMQMFAAA;0*$*A??10 $&#&&#$$EZN>>$#=5bxppptppb@O[EVsnsnOO@5S@OZO@Z@**ssV?41+0)&&01?ZbYZQ;?ME*;QA4?4AAMAD?1*1&&AA;;&$&!$$%0&&>=EE13>P9VxpopbbjY@@OddSZdnsnnOZSZSZOZ1+11nvZE?1+/***1NMPFA?;M',
    'Z?41MMEM;AMA?D;4&&&;?1;410%###%>40# (N0#VNAYxppm_tjaOO@@@@@OOSdsnZZSZOSO@@4+VwvdZN?4*11;ZEMM?M?FM??&?QFAAFM9A4&*0*0#44;?41($## =;1/#0==(((@otokbbcRFQOOO@O@@O@@@OOdZSZZO@@6+)t~yobdN;11PNMYVPbMA*??0?Q?MAFA?D?4*11* 0?E;1&1&$&&;=*$ 36$6>>AbjPRRAMFQZMOO@OSS@"',
    '5O@4ZdZnsZ@>@1%[z[VKUndN;ZPQVsbZYE#4>04MMMAFAA4;A;4* &>A?1#06& /=;6*#3 #/a[PAPYA<FRQOOZSOdndOO@@5@=nZZZdnZ@@@*;;mo[>6\tZUMPM[ZPAM1 6M4?MFQF?AA4*44*&&00?;*#1&$$&#&0/$3=LoVENAMMQQQQODQZOOO@5@OmyO0@@OO@ZOO;O1+5+EEENNVmMPPVMbMMAA;&0;PFMPAA?9?A42&**0*#;=0$&$*',
    '/!00(##$NXPNEEAAMMd?5<@O@<-@NXmvsysZ@;@1(Zn@@O+@rw;11)ow[;EVO[Q?A4=M;1?PMM??A?9;99;**4**&$*&$#*$/0E6$&##LNXUNEA@MOQOO@<<@"NmmppssZZsZ@)"@Zn4@5U|sZ;51&msooVPVZPEP1?YQ;64QMFMF?;5;;1!*1$ 4E1$14100$&1&$00#=6LNN9A@MFQYZOAd9[OQFZnOMOnndZyOZZOdOOZ*+@61&ottbobVV',
    'PFQMQQaQ?MFQPAMF9A9;2&%1&&&/?;=?=40#/6*$$00( $NE?;AOMOFM@AdO9OOdZ;1?PdsdZ@Zndyn@422>0*4+obob[bYPMMMPaFZF??MaYFFQA?F941*0&&$ ;;0;>4$#;0$(#&=0#0UE?5?A@MO95@bO8QZA+ 0MZdO+OO|syZ@/1@1**$*4t[o[bbPAAMYQQEMA?4EQAMQQ;?A?441*!$ !N;(&>;4161&&#0>(#>NL;4?@MOM<9DZQ9@',
    'Z; &;ZdbO5ZsnyS@5)0@@0*$&1n[[YboME?EQYMM?EMAMM4?FM4AA9?5+*&&#/010#6EE;;0($&=6#/U>E?;9MOM@9@OQYA5O40QnZnZnZZdO@@551*631+20#Lb[bbtVE;PAMMA;YYAA;4EM?;??;;;1!$*#0$#0#*E?==*##/6#3L>>E;;?@AF?O9MQPO9,2+AZddddddS@@+5@441$(41($#N[VboYE;VMPMAAPM?;*0?E;;*;?;?;**$ 0',
    '##$$6=?;=0$$ 06>>>>>?29AOAMZ9MONMV?,5"2MZZdn@Ond@Z@0;@($14&!>PPPPVPPEPMPMA?;MA46&4MM;1;;;;4+*##$#/(#=N?=10$333L=>=>>E49?A@sZ5FPMMMQO@"#Adwn,OvnnZZL4+11*$*1;O[NPPXPPMMMMP?;*4>4/*PEMEM;?PE;1*$ $&/*/>P>;0$#0L>==>>>>;;;A??OA5EMMMMMVE"?ZZZ-@wnZnOK@n@+11*;O@0?',
    'NNPNPPPPEE[A;0&00#>YE??E??VP;+!$*$1=36EE>=3#$=6===K>>=~[!%%&%%*14;@@<@@52,,""855,2+)&%;<AFFDA5<299<552552+0140=V=6==1?!(!(/*(*$(&&6#$$$$!=ovo[mmmmmt~v> %%&%&%%%*1MZO@@@,25,,"-,5,,+%)?O<TOFO<SD55<2@8)5C,&00*[>1;>>>=>>/$/&(((&($*6#%$&$ #>otmbmbmt~t!%%&%%)*',
    '+11?QZF2<H@@,,,"5-,5,,25<DOQd9?229"5D9895585%&%=Y01>=>>E>ER660/(&(&$#60#$$$&# #Lttmbmv~r&%&)&%&111;QQZA"@@@@,,,""@-5,,"5O<9AF<9<"TI9"95<@"52!) VE064=016EiefR>E=0/(%$&>#$%$$&$# $Pvomv~r&)&%%)%%1;MZYdM5@OH-,,,""@--5"-""@T9QTID5<5D<25DI9@52"$b;4>10?Rflhi^hM',
    '?LL6((( =0 $$$$%$&# 0mvv~r&%&)&%%+4;>YZYO5@SdS@,@,,@@,-5,-,"MQnQZIO59AO22-O<<58)4a?A61`lhlhcc_chP>E6>>>(1= $%$!$$$$$  >~~r)&)%%%*114;99@9@SSSS@,5,-@@@,",@@"5OQT9A<92582"522D5<5AEAF?Rlhlliihih_hi;>VLLN6L##$$$&$&$$$# $v~&)&%*+++1+5@@@-@@:SSS@,,,-@@-5"@,545',
    'AM2"A2<<552"<D89@DDPMRJhllllhllhliRlh=3E>>L>=(!##     #    6&)&)*)))*99@@@@,,HS@:@@,,,S@-@@",59@;OY2D9@TI5D<O885<TFPFRJcilllllllR_hci>0====EUN6$*=X[[mmob[L/*%&+)**)4O@5<@@-,5--,-@,,,@O@@"5@@@QZanTHTFTd<<^8<555F_QR^hihlulhkhhcRRlh_16==6E=LN[b[U>=6136>Xo&%',
    '+%!&+*AF92<8<9-@@@5,@,,,-SS@S@5dnssQ?AQaDFFF<dT"<@5MdYP^fRRkluhlklhRRchlR3610N>E==6/&$!$##!# $%*%+,*+;<9,55@555,5@-,--,,5-SS@@,Onja)MpoaFDRFFDlcD829^FP^hh_ilullhlccNRhhR/1/=N>==636=>=60((&((*))GGC222@55@-@<@2"-5-5"5,2"5S@"@Oj?;9spjaRDFDRIDd`D5<cTNRihlhkl',
    'llulRRhlll4(1>LE=0006>>L=/($&$((*%<GGhJ"",5-@@55<55555555,25@125+AzMdjstpaQAIAAQDD^O8"AkRP_ihkhRRllhl__hgR$6L666*/6===>LL60/($$$)0I]]]iiTD825<<5555555""55,55"552Os9Vjjjo_F^FFDRcAF5D<9Q_PPchkl_clllhhbhg1=L610&/03166==>L>6/$$#%%Ri]]eiiii@D@<999555,2"5555)5',
    '5"O@ZsjaAMsQ<FTAFFAjM<DZDI_^RURllhllhg_RlhR6L11>=&/0///366>>U66/#(&%1Y^]eheeeJFT9@9-95@555,52"+2"9@@swwsQ+ApDDD<FFFjbY<DF_j_^RPRhllhihglhR=L>=EE&$&0(14001611;4?(#%)%;FAIee]eJ59D9@9555@,"4,5"2"@5OZZkzMM<ajdYQADIOQaQ5<TT`ggf_PN_hllRhhY>EK>RE0!$!#*4116646;@',
    '@SZ6!+22,528H]eeeJ525<9"55@@@@@@@O5ZndQns)ZQsMYQFFQFM9FM9<@<9DTgicRPLNRR[bRNX6P=&$&$#*;4114;5@@@@@@d!+9555555<JJeiII`iliiSSSH@@95@@nDDAYwFQFFFYQIFIA<9FM,<DO8TIkggcRRPPNNN>>L=N00&&$1E?;4"?snZOO@OZE45588<@CHD<JeililiiiileiH52@@Snd92?OpzjQYQQQYZF9AFA<4,DSDT',
    'ZcjYbbb[RNE>6X7NE>>=1;O9;?@>OZ@@4r||v609555<<DI^<<IeiihihiheJ`I5@Hexk<<?AaszzswQ+1QVwpQYbAD@^T9@F^FIFVPN>>>66[6V>>>>EZSZ@;;>4@@55@NsO0!4A8<C@<CT`IDFIiliiee]C^JJhG]xM<QQAdwM;QQj4&IAcaYMYYD<TdC9<?MZM>>=464*6X=N;=6N@@O5ZO@OdO@@1414;4  BGGBGGBGJG]H:JklelliJh',
    'eGGBeu9MTQ9jp5)9<FjADIA9M?Ft959DO<D<;41=?;=46!=bNE4PO@55"@@OOZnO@@444414 +GBBGBBBSZBBBBBBGBBGGGBGe]G]YDFF59YwsA55kn_QTT<YjDaA"5O9<9@A5&4==411&UX?;>OO5@@sn55@ZSOOO@4=4*)&,G]nnSennnSJGBGBGBBBBBBBilhDD9Dd?anbzY28ZgdnYZO9MZQT,+8999299110*&0$/PXN>OO5@@dyd@5@@',
    '@@4O;@4;"4;IddnndsbnddZdH]GGGGGBGGB:c^DT5?FMbwjpscDQaTYQMp95bj88A9I5D<5)&$&&&&&#N[PNZd@O@nyd5@@@O6@dUK@;@@ZndnndnZdndnnZSHHGGGBGGBB8A<<T5+FMjzwnaTIQTMAFQuDAYA""S<TDDO85<911//30U[POZZOSSnyn,OO1@Z;@ZOK@@@ddssodnnbnnsnnndSGG]h]]GG]RfTQT9<QnsjVpFFTDFAcFQ9EjZ',
    '5595<<28@IO<100(=ENXNZZOOSSnys@ZnOO@@3Z|@@OSndntsdodnnnnbZdddHHSGGGGGHTTAQZFOYnp1PzsbjaFIdA2;VcQ)999O2<9<<<0/($&3EPXNZS@@OSw|y@@nnZ@@Ony@5OOnssnnonnnsnnndOdZOS@GBBBB]Q"9FAQ?Mjn;;sjajwt_dF9OM9D<5258<52@I<DA#0/=PVUEZSOO@2O|yZ@@sndZOOO>5@@snbsnsvndsnnnZdSdZ',
    'ddBB]SGeF2Dd?F?4jwE+b[QQYptQF;;QQT@<5,9TS+5SIS1(63>V[N>ZdZ5;?@nsZ@;ZndZO@@@@=OjsnbnnsndonrsnSZdOdSG]eOSnI<QQ9dYQnabwwQA_A2MQDDA;suD899<<H55?;1$016=V[>LUO4?OOOZO@@@@OddS@@@@4swnsdsdnonnnsssnndnndGeS@SSQZD<?QZnjawsTM2@FdQcQTQcQc29<@<5992*(/0/3>>PbU0;?;@EZZ',
    'Z@@55@OndOOdsnvsddsnonndssdsssyvnndSedSSSOdlZODAMjsad_cFF9+Eaja9QjF55-9<52551661(00EN[an$!??@OOSS@@@,5On@@;ZnyywdnonnnnnnnsnssZwssdnlddSOSOsYFA9Adwud_I<Yb?4AYQ?AF<,822<T@5924110/3E[[[s=#4OmsOSO@@@-@@Z@555syydsbnnvnnrnnnnsvndwsZZsSS@-SdssAOAMawsTdFDFwuYAM',
    'Ygna<5"8<<DO582600(&03NY[bn##UnnnZ@@@@-5@dd@@@ysdOssdnnnnnssyndssdnnZndOdS-OndFMQdnnswpuQIZTAFYzbYsD-@8595AT<+1>131/0=EV[bsL#/ZnsSO@@@@-@5@OOOZZ@OwvdnsZsssndssnnSZddnndnS-SSSOOdnsz|zzsoa_ZQYbxwFQM2H22<5+40%;>4==(6PVVZ[bs3#3wnZO@@@@,5@15OZ@@@@dwwsvssnnnnn',
    'sddSdnsnndssOSS@-ddddsz~wwutajajsujZjn595<59&# &4==6&$0LPV[abn[##NnSS@S@@,-@@@ZS@@@@nZssynssvnssZSZnnysnndsS@dS@@nndZZszwwzzzzpawxudC955<<9+!&%$1;;*($*//=V[[bsU.=OnSOOS@-@@@ZSSS@@@wsOdsdnsnssvsZdsnssnndndndn@SsnnnddszsaTzwwgnFQ<5552,55!%&&!*;=03/(/31Va[b',
    'dsNK7ZdSO@@S@@OOO@@O@@nydZnsnsnnnssOsnsnsnddndsndSdnssssdn[a-DQTMAF59522<85555*&&&&4;611(063EbZ[bbnNLLOdSO@ZOSS@@@@@@@sswdnnsydnvnsssnnsnsdnsdnnnSddsssZnZ6Y5ZA9"29@9,25@<<55D+$*&$0;606/$30(Vb[Z[adXUUOZOOOOOSSS@@@SOwvdsvnsynnssdsysrsnrnnnsnndssnssnnZn?T,?',
    '555522<D55-85<<20%4&%&44000(&3/!V[V[V[dOXXLOZUO@SS@@@@=;w|sdnnnsssvsnnnnynssdnsddnnnsssnnsdZdI895I82"9298"<5555&#%*&&%0;;/00((% #N[V[[[mZO\XOUOOOO@@@501snsnnnZnnvssssnssndvnssnnnndnssnnsnNMI<555<22OC+S52+5")<20***$*1;6*00! !  NQ9599UXO\mZ\O@@5"+011ntssvy',
    'ssZnnysvsnvnnysnsssddnnvnynnZ[n8O+5"255,O5ID9225+8<**0*&&*;;1($$  *+A@95,"-POOO\mrZL@=;@ENyyssnsyyndsynsrnssnsssnZvsZsvndnsnE@SDuDO<2"2+525I<@55DA1&0/*0&&0=>11+49<9;?OM@;@OZOOO@>mn\ZL>;Eswvsndnnssd|sssssZnnssnrns@ZsynnnnOQFDSFIO5952255D<@84*;*&*00*/*(;D<',
    '@<552;5;?AA?ZeSTZZO2)*3KZ\X[wwvs|vns|nZnynsrnnysnvnnndOdnndnnLOd<-<5DDD<55+9925<A) %**00003/A@5,522222;549@9@QQO^Z`S@@>##*46tywsywsvsnvd|snysnssZrssnnynsnssZ4Oi5585<+5"2<5<8<<952!$&***/00MC2225222"+554;9;;9?M`dddQPSM4=4/bswsnssdsn|Os|nsvnndZnsynZsnnsnX?@',
    'M`"D92252"<@2+D@D<4%&*00006>YH"22"+255222"+2@49@45Ad`QO;59@4(&mbZdwdv|ssnnsssZsnnddZnysnnnsr;@Z5OI<Z@<5<25DI55D8999+&0316E[jI"22"222"4"25+")95+224222+425+"@4(VosSnsOsyssssysnysnndSOsyssys@;ZO5dDF9<8O8<D8585<955<+0;46Pjjj-"+"++552252222)5@)5@+554"2)2+2,@0',
    '=w||dddOnsnvsZyZs|ynnZSdsnnnUO?O5Mg555D525@9DH@52<@D@+1QDPabjc5"+"+"52225252@2"425+9"9@+2@+"94591wwy|synnnyyynssnsnysnZdnsXZEZAO9Z`2D99@55<98<D82<<D9(;MOYbbn8"+"22+22+22"+"+@+2"524+9O+?d222525Eosws|nwydyyssvndnddnZZnsnU?@MZO5j<<uO9<9S55<55@52D@41TOcabjd,',
    '"2+"2"5222+"1"+"22+"4,"?@4,9255255VmbwsywZsnsysyysssnOOOZOnZM++OFODuTDO<92,^295"85589D9?AQbabo`,""+2"2+552"+25+";@+"245?292+94552564[dds|nysyynssnyssnZdZ>[OO?552D<55<Q<2+22225<O<<O9<AA?VabbpS"+"2"422"22+2"42"45459"@@45;259+522|1[ddn|nVXssssvssnyndndONVZZ',
    '222@QA5"Qc5985D<<5<5D<DA@<Ma[bbo`,22"+522522+24";@)5";@11495?5@d2+52~~[[snm10=VosynyvdnnnndZ?OO?2+"<T55<"52<D<5255558<95AMP[Ybjo`-"+"+25"4"5;252"@;4";;92"1"21O;5+25y|~[*!!&11>Zrwsnysnynsn?2ZnO925429<Z52D55<99-5<@<OF;M;VaYbjbn:""552525"5O@+44;5+"@@?25@45)',
    '"+2955yzy~o! %*=OAZrysvvyyd@OO;5d^<95222<2<299955O@55<<<4*61Va[abnjI,+99"+55;";5;@"52@+?;55@Z@2++2+55<yy|y~|;# 4E4=EE4*1ZX10OP9;?<O+;2@9F+9<9@9"<,8@C@<9*111VbaabojS@259)"54";55";+545;9?45@OOS@@5"5@4yyyzy~~V!&E%##2@5@@)";@@@AOAT)55<9DS8"9DC@<5CSD8<8*661Ea',
    '[abbj^C59@22@45"2;@45542@@?@+5STSZeS@SA#ywyyyy|~v1! !!#)1)5SO@+;?<O+<FAO2"ZD<55<iS8<O55:5%*1466Ya[abojS<,+2"52554"5@@;"@E;54"OdTTidSu?#&vyyyyyzy~~P% !!09;5;?425?OD5;;;`<58259D5?@555589)&+1646Ea[abjpaS@"54"4555;9;;@4?955,@dS`dd`T0 &*vvvwyyyyy|~y;! )MO%#+9',
    '+%1MO4! 49<OD55O<22<585:8+))0+1646Naaabojj`O-5+5455@;@;5555@@@OT`iid;$!&*&vwvvywywyyy~~o1  *)!0+!!#%*!%;9224?F+4Q45522+5<)01+1146;=Na[abnbakS@55525455@O@OS@ZFdisdM& &*&**vvvvwvvyywyyy~~[0 !!!#%%%!!!6Q<50! *)&?4@2&!%$&*+01114==>;N[jojobapsiO@@OOOSddd`ZQcd',
    'fQ;*#!&*&&*&vvvvvvvwvywyzyz~~V1*&&&%$&&%!4D2 !&!!&%*;!%&&)&*%&)&&&*+1161>[jjpbYbsslnddZan`QF1&10&$ !&*&*&*(*DADI5ITD988?y|yzvpsttV_caF9cD9FFDF9DF9T?F;+R?AY;gFYc?5<Fx_Y5NQ5289998598A+1~~~~~~~~~~~~~r~|ooptwDDM_F?A_<D<88ozzyotmaAM_Q<5ADDIFRY9_cATgQ9A2T_?FDA',
    '9AF999RjYTjj289DV?5552R55At~~~~~~~~~~yr~vnoostDRFR?IFRRJDT<8YyyyvYT?QYAF8<IRII_99?RF<aMFc4IcVDAa;_49c_;gjkuuFD8AR_);92894D>~~~~~~~~~~ry~voosts9_jRFF_AFgTRRRCAv~bacY_Q<RD<RIgM+Yc)TY+F5?F4FDR25gRARMRcF9Y?_`A52DD5clA22A8;A[~~~~~~~~~|~~tsttosRRg__R___g___T_D',
    'RoY_aQPYFTD8DTg_AcgFA_`c9D_+F9RY?Rj?PY99D<F?Y;+<588+A_99DDI29_2y~~~~~yb[>[ytsoswIQFTQTcTQYTc_c___YQcYMFl_RDD<R_gFDkFR99_R<gR?R+kjPPY>PkbA;ADRR_;982?289Rf84R4822~~~~b<8")+zoptstTa_TT_TjTTckc_ccaQYcjcATg<RDDRFkY4kF9_2Dg92R;cQ%aYMuA4uuc29D9DRc18585<<DT<2822',
    '_+b~~MDD5+!Pwtstoppu_T__T__TTcc___YVcacaDTkT9<DADc9?lp9kcD_A2RF;RMjpjpMDD?kRRM9c;;;D_D59DRJ_C22Ck8E~?5cA* L~tstontckTc_Tc_______aaY_YacQAcgaTADDDDAFFTDA_RDFR<YRajp_cF_Rg;1klY?k;;R89A22I^D``82+`AYY;AD4%*vwttpoptTT_T_TT_____cd_aaY_aY<Rcgag_<DADDDIDA<8MgaYT',
    '9IFY;?T?EAkP?gE?F_A9_F4;882I9Di85+DgA2DM+!L~mosotstsT_TY______cd_caaRYaaFDcccc__RRFDk9AgDD52^_9_E<2;9*FE1Pca_Y?ADRR9A_g*8+%<A5IQI825+&;5%!yy\vttsotp_Q_T_ccZ_ccccaYYYY_jA<RYQFFDF8<Rgk__D228<RAF4Fk4;;9F>P;RA9;`g9FR88RRD2)+<99DTDD2&&8*%%mytsvptpttcT_caTc_ca',
    'cjgaaYYTajF9RQIFRFRA85I_g48F++RI9g?2cF?D59R_FFD_F;?AA4D?29R28+)*2IID40*42%)2||ottptost_cc___ccjgdgka_YYYa_FR_TYTAA_<<8D__5Dg+4C<5DD58R;I<92uPMRcp6FAM;98D988222%%IO84+92!>YX~wswtststs__c__a_jkkkjjYYaY_aRF_Y_QRDFTADAAF_<F_9JDA<99898<89R0lu?8DF<;<R;;RD8+22+',
    '+)!4552*%+,~~rm\\mbmooot__d_cjggngjpgYYYRaQQYYYYRQR_FFR<DRR<_;4_DDD<;8989289RpxFDM8?58c?88++8R*2+)!)++2*%2,rr\\\XVXXXX\m___ccgjgknkuaYYQYYRYY_YQTYTRRFDD_R<8AR__DA<D8489;282DpRDADA9D?9942828c*2")))2))% Xrrq\\\\[XX\t|rc__aggjnlppuYYRP_QYYYYPR_QRFFRFA__;FA2',
    'DRA8;8l628RD&89gYFR994DRD88+422822+"2%++& %yqrmr\r\\\owzvr_ccdjkkplsuuYYYYYRYYYYFYQRQFRQRT__9RRD8RRR;*RR;8AR9D2Db>k;<88RD482222++2%+)%2)% \yrrrrr\rytywwvr_ccgknlsulspQYYYYYRY_YYRT_QFTR__ERRID9?R_RR8888488DR&2D_RA?92D84222222+82)+)+%!\yqr\rqrryvvwxywzcjkn',
    'kusuusxuYQRYYYYYYRYYYY_Q;Qca4A_k4)DDMD5AA488DA8R*2DR<<48A2482281222885+%)!&rrrrr\rrrrrvywwvrgjkksluupuzwYYYYYYRYYYYYY_YcbY0Ya_QcFA_p>DD8gA*8A8;?R<$8DA89A8;84880222CC2+)%0>77\r\r\r\rqrrrrrrgknklusuuwxxY_aYRYa_YaYRYYRacbN?kRFARRRgM_R99c48A8;Dh=&DR84DR18284',
    '81122252%%=LL=/.Wrr\rr\mmm\\\XgkkppuuuwxwxY_Y_VYYaYa_YYaYQYcP4bRDFIFRk;+^R+8A;?R+4R258D;2RN24144CD*228+%!6L>==K6/Uv|vvysspppPXjknklnuuslsuaZcYEYYYRYYYY_YRaYpYa_MFFIFa_F+8D488hR*48984A89;RR&;18Dh=228*!3N>K>>>L>37m~vwtptpVX[ggkkniknlnlun_VNPRYYYYYYRaaRa_kM',
    'YRFDFRRFRlE*8D?;R?8D849;848Ah1;RRR+8;2++8)>L>>LLL>LL3#Xsb[b[X[\\gdgggkkknknuP6=PjYYYYYYYYYaaaQajaRFDARFFRFF;98?82D_6229D2449?9;8hD22+2*8G*LLLLL>>L>>>3$LbXNU[mm\cgkncdkgjkkuN&=>acVYYVaRYacVYYY_QYRDAIFDFR22DD8?;?ha;24R8822929E4222222J2=L>>L6=L>K>>L6.>VX\\m',
    '\m_cgggggnknkuY1NEPaRVYYaaYRbaRY_YR_QIFDDDFT<D_+882;RR28h3&?428;RD42+22*2+=E>EEA16?0=L>LL>.>\\r\\r_dcdcdgggknnkcFPPVRVYRaYaaNja_YYY_FRTFDMDDRRc;18?DD44_l>9?++;DRg;2222+%4N????A??9)6U>LEL6$K\WWq\F_cgccgjdkkjwvQYV>a_VYYYaaYaaYaY__MF_FDFD?<AAR9;8D;DDDlaRR0+',
    '48?_D822);RPAAAAA?A<9)=L>>>>>/.U\\\rmD_d_adggjj`|~tTN>acVYaY_Yaaa_a_QYRA_RDFFDR?8?D?;99D8DREDA;8448;A4*DEv|aFFMAA??<5*>L>>>K>>(3U\WrDFT___ccdcZs|~>;4+?cRPYYaYaYYaY_RRT<_RFDFRu;<R89DRD8;98;92cE2822RRozxxvoFFMMAA?<5*>L>L>L>L>.=UW\DJ`_Zccc_jz~~~1+0**?cjYYaY',
    'agYacaY_QAcFRIFRRDFD+Dch318?848?cN42+$ozuvutpoRFMDAA9<20LL>LLEL>L3(LUUVMD^`cZcd~~~z~6&1*!0?QcYYRYjaYYa_aFDcFARDAADD9+DRF;DDD89D8120$##uzputptoYFMA?9<920EE>E>>>>>=$7PN~~jbQT`cw~~~~~v*+00116AYYYRYaYYaYaFA_QRFD<ADA<AA8?8D8R284&&####$xzvp[porYFMAAA99"1U>L>>>',
    '>>>>3(PN~~~~|jgdy~~z~~~~6%0+016?FPY__Ya_YaRFTFQA;DDFDMc9DD98;0&(##$$$$!Mxjt[jbmoYRFDD<95)=L>>>>>>>=>6.NYzzzz~~zt~~~~~~~~~10>1*00>;>EV_Y_Y__FDFTFIIRDR;;AA;0($#$#$$$#$##wuja[o[[jRRFAA995)=LE>>>>>>K>L(Laz~z~zz~~z~~~~~z~~~zzwjjy~r33>ENPQPYFDFFM9;4064661/$$$$',
    '$$$$$$$ 6wpoboXL\mRFMA9992&EE>>>>>>>>>>33pzzzzzzz~z~~~z~~~~zwswww~~~V666==??6=ELN1=;;??E>>6/((((($$$$$#$ojj[XXKKmRjN?<959"*LE>>>>>>>=>>6.pzzzzyzzz~~~~~~~zzpssusw~~z~t=7=K;;>K>K>LFO94=6633///((($$$$$#mujVVUL7KR[uZMAZQ5"0N>>E>>>>=>>>=(myzyzzzz~~~~~~zwsspsp',
    'suw~~~~oVV>==K=>>K=K=>=66733/3./.($.$$#$UjjpX[U7XURRjZMZX;5+6EE>>?>>=>=>>=/Uzzzzz~~~|zzwwssppnpssswz|~~w5OPE=63=K>>>=7=763333./.((($#$7t[jt[>K=XpR\caPL4155*>E>?>>>>>>>=>>3>z~~~zzzwnspnjnjnjnpppsw|~z~|Q@5Z~y\L66=6=>==76733///($#$K[zsppX=.Kmpmbg[U>4;@51*EE',
    '?>>>>>>>>>>>3=zzwwsnnjgdjdjjajjjnospwzz~zy||dr~~~~ymN===36330//((.3KUmtbptUK77XptjjppU;;@@;5+1O>E?>?>=>=>>>>/=ZnQO_adaadajaZjdjjjnpssz|zyvvy|y~zvyy|yyyr[\[\m\tvombwtt[>\xL((Uotkjkj=>OOE@;50=L?>>?;>;=;>=>=/7<A8OZYZYaaaZaaaadjjnjpswzyvvrvvrtnmnmnrnvvyyyyss',
    'v|zbX\opbUtxvuotupuubLNZMA?@94*EE?>?>=;>;==>>=(75<OQQYYZadbZYZYZaadjjpsvzyvvrrrtmmmmmrmrrsrnrsrnmnrttttmmmoomtptxxxmPYTFM@A?5"0E?>;>=?>=4==>==(K4MMQQYYabjaYQYZYZaajnjnswvvr\rmnmZ\ZmnmnrnrnrsrsmrssrZX\dmZmn\ZXUbo[aYQOMA@@5*4M>?>;>>=>=>;>>6$U;4;;?MMMYaZQQQ',
    'QQYZadjjopwyvvyr[\mmZ\\\nmrrnrrnrsnrnrn\ZmmmZWZmZZXO[dcZQDD@?92(>E?>;>;>;>>>>>>/(Vbbj[E?>NbQFQQOQQQZYaadjpswvtymmdmZrZ\n\nmnrnnrnmnrn\d\mZmZrdZrd\dnndYQFDDA@5++E??>?;>====>>>=$3jannswtswM?MOMPQQQQQZaajnowwvymn\mmn\Z\ZZ\nmnrn\Zmnn\Z\Z\Z\ZmssssssdZQFFOF<<2',
    '*;E>>;?;;>;;==>=6#KlbjwtoowN;AAEMOMFOPQQZaajntwyzmmZZ\nnmZ\ZmZrn\nnnWZmnZ\ZZWZnnssysndZYFODDA<5+&?>?;>>>;>;=;=;=/#XloobbboV5??AAAMMMMOPQQYZbjosw|mZ\\Z\nmnZ\Z\Znmn\nnWZZZdZ\nsssssnndZPMFDM<<95&1M?=?>;>;>;6=>>6.$og[a[b[bM;A?@AAAAMMMQFQQYZbjoswvZmZ\Zmn\nn\Z',
    'WZnZnZZnZWWWKZsvsnsnndZQMA@A@A<5)&;A??;>>;>;=;=>=6#=jaV[[[[[AAAA?A?AAAAMMMPOVYYbjow~rZr\Z\nZmnnZ\WOWZ\dnO@K@KrsnnddZZVOOMMAA<<52(*AA?;;;>=>=;==;>/$[_YVXPV[VAM@MM@E??A?AAAMMQQQZ[jw||ZmZZn\nnmnnsnnnZdZO7;@LdsdZZ\ZZNONMM@A@A95)&4????>;=;>>=4=>3$3uaaNPUVPXPN',
    'MOMM??9????@EMMMNNPsvs~rnrnssssyyvsyssnZ@=444OZdZXZOPONOEOAMA<95+(*;????;;;=;66>>6.#oujjNNNNUPVVAAAA?;;?;?;??A?A;4[zzzoZmnsssssnnnnZZZO@@0+14OZXOOOPON@NAMA@?@55&&4A;>;;>;?=4=;=6/#7xpppLENNNNUPE??;A?4;;;;;;?;=0EdjztEVZXZZXZUZOXZZZOO50*++@ON@ONOMOEMA@AAA99',
    '5*&*???;;?;>;==4=63$$bpjpp>>LLENNUNUVEXXE=;6;44440;obbaAMONOLOLOOUOO@NO@?1***4@E@EME>>?E@EE???@;1(&4@;;=;;;>;;=6=3.$KkYajj==>>>LLENNUVPVV[ZXVUOLE>ZmbV;?????@>@L@>E>E@>?4+(*+;@>?@EAE@EMEAE@EA?50&+M?;=;=;>;=6=;=/$$dYFQQa====>>>LELELNNUPXVVZ\ZmZmbV44;;6;=;>',
    '?>=?@>?E?@5+*&5@?@MM@OEOE@A@MAA@A9+*???;;;=;=;=4==3$$mpQMMMF66======>>>L>LELELLUNUUVV[bE4;;9;9?9?@???@>@??54)4OM@E???????MPNMME???1;??>;=;=;==4=43.#LzpcPMEA663667======>>>>>>L>LENLNUXVEEME@UOUZVONOUONOVZO??;;E4?O?A;AVbb[VNM??;??>;?;;=;=466=3.#7uppjYMA?36',
    '3766666=6==>=====>=>KELLNUXX[\mmroorob[ZbQVdoaMOMMA@FAMVbb[[VP??E?;;=;?;>;=;=6==63.#.potukYM??336336636366=636=======>>>L>LLUUUXX[\bmooobb[PYQVYVZabb[bb[[VVE??E??>;?;;>;====;66/.#(yzy|ytaFE;33333333366333667667==K==K=>>L>LNLLUPUXX[X\mo[o[ootooomm[XVVN;;;',
    '>?>?;=;>;==;=;=663.#$|~||||ytaF?/3/3/33333333333336676376=7===K=K>>K>L>LLLNUUXX[[\[XXXXPUPUN>>>?>E>;>;=;>;>===;63.#$||mX[oy|voaD/.//3./3//3.333333.333333367376767=7=K=K>KLLNNUXPXPUPUPXPNEE>;>>?>>>=;>==>==;=63.#$|~vrXNPb|ytbF/././/./.3.//3./33333333373333',
    '7676==K=K>>LELNUNNUNNUNUPNLEL>=>;>>>>;=>=>;==>==3.$.y~y|||m=Mr|tbF././.././/.3/.3/.33333333333733677=7==>K>LLLLELLNLNUPN>>>E>===>>>>=>>===>=>=63.$.v~||y||vV[oytbR|||y|y|~~V;)0;;1**PII9^TD630DA49;22%+;<58D8D9!#(($((((((///////31*303330333/0Uv~~ztwvwvwvvU\',
    'mm\L|||z|~~V1!!*+)1)*;FD8995IDI_Q?9MO@4)9O<<8*8hCJ&#333333///(((/3/3"))0303303030($6Vy~zwvwtvmXmrvrr||||~tE%)"*9444*0;98R_?)),)^`DAFOO52@OA+428848G4A;=LLLL>L>K=>L3)%%)333/33333333(#(>tzzvtt\\rrrmr||y~y%"%45)45@;@>M58_lc2!)"5kFAQOO@4@MA28hRC;1hhJ29U%1NXXN',
    'V[VMA4)%&303330330333313($6mz~mmmvrmmm||z~b%4%1A+;OEONZT<;RlR?!+,"kFAQOO@?@QA8;ChR68D1R8D?+>N4%!)0%%)"))))"*03//3333133333($3Xvvvrvmr\|||~;"40+Z4@@OZ?TDRRlgAD*),"iYAQOOO?@TA88486hR48DlR_RYA)%*+"452++*+)*)41;4)303331313630$/X||mrmL|||~"1;+1OE@>;4AR>h4l_DR',
    '+%,,dYAOOOOA@Q9DRRRRh_Rh0ck_RM?1&1O@OM5)!#)%%&+?@+"133313363663=0$3\vy\X||~y,+914;;@152ARRlhc?RR&%",gYAZOOOOMDA8Rh_gthpRC6;ug;&A4*OQOF9!%%+8JC252! 5;=0633363366663$6mrr||~~>)?44;?O4@1<khklRR?R%),5kaDQOMOOAM<Rgkoljbuhh102_A T;;Z?FF<28C88;C&+2!28A+)1631366',
    '366666/$=v|~~X)+;*1?;d549AR_lhRh_;)))8kZFQZOOOAA<RRRlpkuphR0$#<_1F4FQMFADHGh2+2G&+2C2R8!&+5;=331663636==(/|~X;5+;+*?5Z;"@4_cxx2DuR%%"CnYFFQOMSOMA;DEhjxupRR*),IR99Fd?DM9DIC8828102B8RD+++++);>6336666630=6~o1P4+;0)P4d@1?2Ypkx2&h_!)"<uTQFQOAOMOD+;Rlpupkh;&+8',
    'F5A+kY?FA98]GC81hE86/8R02+*)!!??A666366===>E|1EN++;11O;O$+@;9xxx22xA%""DwQQQFOOMAD?A4RRcpphR&)"II;A+uQAA92+hRG;6hRCh;8482+%!!4?;E46====ME;U2>>EP++5*4O;n*+@45a~x%Il8)"%OwYQQQ<ZOAOAIlRRcucb=*",RD9+4xF9??)"ehC8RR8868((*,)!!4M;>?55)1>=>>*=0>?EN2+4+4O1d?)M499',
    'pz%R^))%)IuaZQFOZMZF9DllRlx_E02"<T<;%Ad4<?9"+RhhhRCR4/422+*%!;P;??;O92%)==6666>ENV+)44*@ZZO%?9@9au)^8%)%)5~aQYQFM@TMF9DREhxkR*)"RQ?A2aM5A99"9_hRRhRhER84492!!**?@;OZ22)!!1>666>ENV4)24)Mwyn)9@?Fap2ID)")""zjQYQan_QDTR_h6jxgR++C_IAA2kP5??95RcRhRR_RDD;8AD9)  ',
    '*AAAd99D<88224=6>EEP;"41+@sd>;9;?IjaDhF)))%)spQFQFdTFFAclNRpNhM)8_T99;5pA99?99RRRgRRg>D8?DR;+)!*cZMZf^DJ]]hC822;=EEP;+41+Ms@"@@;9OzpDxA"+""!wwYFPMQQAFFil9RcRgD2JgF494?p95;A<9k_^RRjER84;181%%!Rn_ZTRF?_PTF9MNE5/>LV;+5;4ZE&%+@E9Auj5c9)")"!spYQQQQIFFTucRklgb',
    '28fYIF?9Ak?9?ADRluhRjR;D;;4;;$%!MgkZFPQPPF9+1?<822$/LQ4+41?wO"+%+@E9_p"`2)2)")jwjadpgTCIIkcCuyuR8R^TJJIAAgFAIITluxkkR;R8481?*&*;laZPPO?<95"!%%;C28($/[?+4)Ms@"5@4?@?Tuag")2"""puTCaQ_IIJ8-8CRcl_^IJJJJJIDjIT`flxklljRRD49;;2&+?cVMMAONAFD5)+) ;828$.#Nc424?O@,',
    ')4Z2AAM_~[))2+,-pd",aTcT`eOC<C8I<28",8^^DJIjuccixxuxpRPR54?49**RREN?AMQQMD52! %9C888((##Y_;9?+55&+dO;5AQz+%22)<CkD,,YnlQIJTTIICI58)",CI:IJMuu^RcxzxjjRaF29494&9RN???EOMAM@<822++2+8;$.$ $bFQn5@,2@nOAA5IzP)59<Tcj<,,APVQTIC`lc^III888-<CCIFpk__gxxpjkYa;9A4?42',
    'PN=EE4>MMOM<I@59,2+%&)$(## 3osn5O,5OnO9A9Dp2,9FTjpnF,:<NccgkT8_uuulD-,,--<_aFuxhclxpxp_aR4AA4?2NE;M?1?*;OA<D<8,""%%!%!((####=[n@@,@OdO?MQdtFRcuujpgg,5Cig`ffTDD^ie9"8:8,<J^_RxxigIgupjajMA99A?M?1E1?Z=2OOA<<9<95,")!)*$.# ##=Nd;5+@OZ??OkwtbI^kunkduD,8^SkI:Ie',
    'fC<,,:-8:<]HIIazzigRFgpajgMDARAM>4E1AVYM@QOF@958-55"%)))((####K>L552@LZZZkvoVDSTnlnkg`T85e^^T-CC:",:,-I^]JC"":^zzxl`TR_jj_FFMMDE1;1PF4Z?OOFT5+++5,,)%)))(.$###(>L=5@6@KZujXP9DD`ulniII_I,JlODI:,-,-8Txxi^eC8,),Iuzxug_cpu_TF?DF646MF5POAQOTO!9125@"")"))(($###',
    '#/>L644=;=E>LA<SI<CdfDT^u^<8llF<H::<CeilxxuJHD8,,":gupggnkp__AD_P4=4O;FYA?2)dA)O+@"5*)5"++(.(##$$$/661==;=>>9@I^lT28Ji^nlnC9`ICQuxfTICHJ^liHJHI-""R^I^_^TIJgFFc_?E>?AQPNZQE;M@55)$")))"")%(((###$$$.1=4=>>>5@<Ikux^<9If`I^_Tic,8<fxxl^IJH^SCHH^I<_`lT:I`fS`cM_',
    'kM;Z?OVVdnondbZVZPO>??"44+?4(.($##$$36===>=@5"<@TdcgTTD<I^<I`dlx9"2-<Jc`ff`iI:<,^flu`^ST@-TiiQQ_d>NQ?N6MdbZ[ZbZVn[mndXn[Zmnm((.($#$$.=>>>>K>@5<^`cZk<,`fcT<-HI^uu8582,8:DJ`lI,-"kzxxxpTJJAcxcQYcP4ZMOMEZonn[n[NnUOVZ\ZUZ[ZXZ(((.$#$$$3=;>>@7Od^dfdfxc"8C`lgI8-',
    '-C^f^^D88C58HfD"8:p~~xwupkIOjcQY_d?6OPZZZnnmdondVZ[[P[dXNVUN>N((((.#$$((/>L>KOdii``akkd,-,-IuugC<8<C`iul_<<88@8:JJIfu~zxuuwwcacjkk;EOPQ[nmnnonmnmbdnUZUMZn(Z=>($.((($$$./06>>EZ^QPNQ_T`T88-8C`lldJI@<C^iuul`<C<8CDH<:Ikxzzzxppskln4NAZ?AnnonosnononsmZnXZm>ZU>',
    '($(((.$$$((/3;>>>>?MFTOTlQfI5--8@`llllg`SJJ`guuleIC<C85,<J^gxuVucT`Q1O>M?@MZ[nosysosrnnmdonZ[Zd[((($((.#$(./3=>>=ZTIIT^ncDfxD<-88:@Tluxzxud^`f,"^uleIC<55<ITcpuTOT`O1E@?@MOOOZZVdoswstnrnrdUZ\ZV$$.$.$(($$((3>?>>Q`_5IbMND^d8`<@-<C8CTkux~zgiO"""Cfxxuifg^Tgng',
    'DITSfV1O>;OOOZ?@O1+??NZnsoZsmsm=ZZ($$$$((.$$(((>>>ELM`,8QNPD^T<DcxTC<-8-8C^uxccF",",--Tkluxx~x^IHIITza*E@=@NZO+MO**O;*/EZU0Z4nO#O53$$.$($$($$((6O>>EOF5-DN_T`^JgzxzjT8:8<:IfT^l`^::-,""-D`kuuICITO`uxa0?E@?@?;5@EZ01O/#nZ*1Z1;@$*9r$#$($(($.$$$.N>?LVF,:CQgO`n',
    'gkkkuuwgICJ^fi--_l^f`:--,8ITi^:8<<IiZIda*;??@;5;4;ZZ@61O$Zd>@/;@;5$)|X#$$$$$.$($$(6P>ENV<,CCTTgYY_CCJTTcTDDTxu,"Icn^`_III^f`HI85<CdYDFdp034@;@@42@@UOO=@6@0@K+0O@4&)t|=#$$.$$$(($$$>NEENbF,-<CTVPa`<TCDITJIIfi",Ig_skgcfxk8-8<,8IxxDOgfs01/@;5@=@L@ZU@L>@=/;40',
    '*@O5))rv|3#$#$$($($$$(=MEMM[R5,<HIMYxulsfc`cTTgf",Ci`gnlkkg,,C:<D`sxkITIdwE044@OZndZmZnnndmddnZZnZZZXOtrvv/#$$$$($.$$$.6EPMMV`<,8C:DTSkuxzuuzzzx",:^IJgcdu<,::8Jfg^pdITSuxZ1O4OZU=OZUZZmZmdZmZZmZZ\ZZZrtryv$#$$$.$$$($$(6=EPMRjF88-8:8CCCJICTTgu,-:`c`fl^D,,-<',
    'uj^IIuIOTTkzsE=@XO>>OK@[ZZZZZZZZUOZEOPOPrtrtyy(#$$$$($$($$(31=EEPYgTD8-,<I5-98DI`x8,:fuukn^""8JkzxTD^u<DITdlzQ>>@OOOL?NO[ZoZ\ZVZZPO>OZN;rtrrr|y($$$($$($($$$306=?NQQSTTC8@C<8D^llx8--fufxxC8IcTTguICSl<Td^udgdP?>OLOOOLOZdmZZdVZZZVOVEOErttrtv~y/#$$$($$$($$$/',
    '036=EPQDST^_`fdlukZg-,:Tu9QlCfuipkp^@I`g5TT_xldnZ?E@OLOZOLZZZZVZVZZZOZZOOErrtrrvy~|3#$$$$$$$($$$(/034>EP_O<<DTT`uukk8"-C`g^:88CJfkuI<C`c<OD`xsffdZEE;@ZX@VEOEOVZMOVQPPOVONtrrtovyy|~6#$$$$$$$$$$$(/003;EEVYFD<89Dgx~D"-CkJ"",<TT^^iDC<lj8D@TuuldcdOEO=@ZPZONOV',
    'ZZZPOOEOPAE?rotrrvyyy|~U#$$$$$$$$$$$$(013;>?EVjZD<DDIuQ"--xIIklklifnf88CxY58<IidulfddMEO6;OOVOVOPOZZVQZPOOM;rortrvyyyyy~\$#$$$$($$$$/($(06=E>=E[pjSI<CT,-,uxkifi`JiuT8<HzD,25H`knlk`dZOE@=4@@O>@PEEOPZPOVZZZrorortyyyyyy~v3#$$$$$$$($($$$(0=MN=6>Vb_D8T--"C`cI',
    'HIDIlwI:8_z258,<Skidlf`iZELO>44;4+@@&@5521"412rortrtvyyyyyy||U##$$$($$$$$($$$(0EPE61>V[aT5:",Jx`II^fll88-ku,,D,8Cfdfln`SnV?OUO;5514@;@45544++4orrorrrrtrvyyyy~r3#$$$$$$$$$($($$#0>PE11>PaD:,"ix```iduT-:8xk5,5,C-`uikiODSa[EEOXO>@4410*+4++0+1rorotottrtyvyvyy',
    'y~X$#$$$$$$$$$($$$$$/>P>16>?,-"HiJ`f``lI-8CllDD8HC,:OD^u`,5YVZL=>OOU@=5445444;44mororrrttvyvvyvvrt~yK###$$$$$$$($(($(&6?E>=;,-"-YTTZQQaI8,H`S]il^,,,8,C`aDAVPPZX@KLOXO@=46161111rorroororvvvvvvvrtry~r6##$$$$$$$(/($((/6;;>E5--,?E?EEMQDC,_TJTJJ8,,"CIFMEVPENL',
    'NOUOL=@UOZO@L@=;@=momrorotrvvvvvvrtrttt~~m3# $$$$$$$$((((0==;;9,:-2=EEMPRTCAE?;44;<,,"A??>>?EEEOLUOUOUK633K@LOU@7?mrorororttrvrvvrttrtrry~~m6# #$$$$($$(((6;=;?-,,)#$/3=PfIMPPPPAE<-,,5NMNPPNNNL>>633.0..$$$.$..//ororororrvvrvtrtrtrtrorty~~r=$ ##$$$$(($/=>;',
    '>8,--$(((&(6;16;??EMD-"""666630/((($(.$(((($$$$$$((/roororootrvrvvrortrortrrtvy|~vL(# #$$$$($/6=15GG5$//////3=;====;;-"""!$$$((((((($$($$$$$$($$($(/oroororrtrtrtvrororooroorrtvy|~|\6$ ##$$($(/$$4+#(/(//0316==64610,")-"(////.(((((($$$$$((((((($/omroorotrt',
    'rvrrorororoorororrtvvy~~vU3#  ##$($$##$(/////31361130/(+-,:5$/(//(/(((((((($(($((((//$roomrmorvtrttrooroooroorooororvvvy|~~vX6$   #$($((((////0303////(!::B1(//(//(((((((((((((./.(## omromortvrvrtrmommmrmorooroororrrvvvvy~|v\L/#   ##$(((////////((($&D0#(/',
    '///.//(.(((((////$## $>omromorovrttrvommrmomoomomomrmoororrvvvvvy~~|v\L3(#  ##$$$(/((((((($#$&(///3/33///.(($$### /Lmvvoomormmrttvrtrmommmoomrormrmoomrmooomrvrvvrvy|~~~|t\U=/(($$#$#$$$$$$&$$$$($$($$$$$####$3Um|~vom\mzzzzzzzz~~~b=&&&&&&&&&&&&&&&&&&&&&&&&&',
    '&&%&&$&%$!$%&%&&%&&&&&&&&&&&&&%&&%&%&&%&%&%%*Ntzzztotooboowzwzwz~~t>% #&&&(&&(&&&&&&&&&&&&$%$%&&&&&&)!)5)%%%$&&&&&&&&&&&%&%&%&&%&%&&%&%&%$%&!  0Pvzwtooooozwz~~z[*  #&&&(&&&(&&(&&(&$&$%$&&******+*+*1;52252)%&)**)*+*+*+***&%%$%$%&&%$%&%%&&&%   =ozvtoooz~~w',
    'E$ #&&&&(&&&(&&(&&$&$&&#!&#&*)*)*)*))%4;M559,""&%&&)&*****+0+1+1***%%!$%%&!&%$%&%&&%  6mwtoo~w>  !&&&(&(&&(&&(&&&&*&*&&8GG:)%&&)*)%)%299555,5")"$%%&&)&*)***+*0+1411+*&%$%$%%%&%&%&%&%  6mvtE# $&(&(&&&&&(&&&&(&***** <h]]GG!&)&%)2!4S55525,2""")$%%&&)&*)***+',
    '++0++411++*%%$!&!&%&%&&&)& !>| $&&&&&&(*(*&&&(&********<eeGGGG)%%))5<9959,2"5,,"+")%%%%&&)&)*)***++0+*+24454+&%$%!&%&%&%&&)% 0&&&(*(&(*(&(&(*(*******);ih]]GGG)%)+9<OT5-255,,"5"")"&!%%%%&&&)&)*)*)*+59@<<985-5+&&!!&%&&)&&&*%(&*(&(*&&&&(*(*&****)+)*1_e]G]GG',
    '!%+;DCOC9@@OS@""5"""""$!%&%)%&)*)*))%+@H@85::--<:-24+*%%%&%&)&)*(*(&*(&&(&(&&&&***)*)%&+Jfe]GGG]"%+ATI<9<)<@S@"""""")"&!%%%%%&%%%)*0;OHH@@:@S]S-:@+2441)%%&&&)&&*(**(%((/&&&(&*&)%%!%!2]ei]]G]GGC!++MTS85"),5,,,"""""")*)2*+22)&+1;OYTHH@:@]e]SH-"++244;+*%%)&',
    ')&(*(&$(&&&(&&&&)&)&)8G8Ehee]hGGGG]2+44YT@8,"""2,""""""2)%%5-5,+)+99MOHdeSHSeeH@:-))+++214;4+&%*&*/&$&((&(&&&%%&)&&%<]G]T`]e]]GGGGGG*<]]eH82""+,5,""2","$%5@,"""6@@<8@CHSHS]SH<-"%))++++244;;4*%&*&((((&&&*)!&**%+)AS]G]]ieieGGGGGG]5G]hi]@@,"2,,@""5"52"5@,"*',
    ',"@S@HS:@@::-""2@) !))))+++244;?;+%&((&&(%&!*)&*%)+QQ_]S]]]i]ieGGGGCGG]hG]hiC@@@@-@@"*25,55,5")"@@OeS]SH:::--@@HH-2"!!))))*+214;?;1%((($ !&%*+*%+FYQVTieI]]iii]GGGG8,Gh]GGh95I<@H@@5,",5"5@)"+)ZwiSedeSHSSSSHSH::HSH:-::-,"*+244;??+(#!&&*&++)%+QYPAPTSeO]ehli',
    ']GGGGH,G]GGGG+fI5252)"95"25@55")+S`S@SelnelleH:---:@-,:@---@:-*+144;??&$&(&**0D22QQQPQMOieieiellGGGGGGGGG]Gh:4dD255,552-@)+"55")+SiiCHdidSiiHHH---:---:@:-----"*2144;?(&&&***!2OPQQMFQAFd`diiillhGGBhhGGGGhh-5<,5@@22"+@@5"2"+")*d]SeHH::-HSH:H@------:::-----',
    ',)+144;?&(&*&*)*;MMMFMPFMQ^deeilllGGGGGhGGGG]e59<2<5,@5@"2O@,+"2""%-Hei@:H:@HSS:::--@--@-@H-@--@-)*+244;&&*****DFAFDFQQ?FOT^dSfuxlGGGBGh]GGh]8<2@-@59SO,2"@@""+"+")"SeH:::::SeSH:@H@B@-:-:-:@-,-H-&+144;&***)*ADAQMFAPAFQ^illieuxlGGGGGGhGG]]D5,<@O@,5,2")@-""',
    '""""+)@dH:::@:HHHSH::HHHH@:----@@HH-)++14;**)*09FAAMAMMFFAQZidieesxx]GGGGG]G]8"S58<@HS@5,5"),@"")"")")+OH:@@SB:-::HH:::@H:-@:-@::::,%+++1;****1IFAAMAQQMA9MTfildSiwu]GBG]hihh,"95,,9O,5@@",""-"""")")%+OH:HSH:----@SSSHH::@H-:-----")*+1+4*)+1;TQFMA9FM9?ADZSS',
    'TfTnwp]GGBhhhlh@@:@5"@@-"5@-5"+@,""",2&%%9SHSSB,-,---HddSSS::-H@---,"%%)++14**01?QA??4;MFFMMMQFAAOakou]GBB]]]l`5@O5<@O@5,"-@,,+"@",55"%%%"@SeH:--,---S:MdHBH:::::-,"!%))*+*1&++?TD9954AFQ?AMOIQOH^cjVp]G]Gh]Gxl85@@@SSO5,"5@@""+@,,,5+%%%)+@nH::-----@H)SS@H@:',
    '@:--) !! !%!);&&MTF99A5?F`OAOFIOIDIHeZNjehh]hGGlxC588HSSS@555@O@2"@@"55%%)%)+;dS-:--@-@HSi]H:::@-,%!!9TI,+5AOf+1MD2+?FIOTODTJOTIDACSHiQje]]hiGBlxI<5"9@HSF@@@@S@5+5@@@&#!%%%)2Md::@@SSSdedieS-:,"2<ZillleHHdfi04A9?AOIil`eS^ICTO<?@]SiJYle]h]GBixe<@5@@@SSA@;O',
    'SS5@@O@"+<))!%%)+MSSSSSeSeeeSieHSdlsillnuulH:Hiu04MAFF<<@Zux`HOI@<A<AD]iuIPjie]GG^ll`OOOSO9@@925HS555@@@SeHH,!%))<SS]eediSidiiniHllllsullxxiHCei+9MM95559<^ulH<<9<<A<<Sixg51P`]]]Ihh`IOeSO2"9@"""@@@"SHH:H@HS5+DSeeined]iiidiiiidenluuxuxuuiHHSi5FTD52585<<@OT',
    '^O<99999?elu9+AYDC"Rh],,5OI99,)55"+5@OS:@H@:@HOHSeeSedisidiineediiiS^lluuxluxlSHHl<ZT99,C<5D<9ADDOA9<9999SeiF%++95)Jhe@25ZSZdO@@55"-@HHH@H@HSSHS]S]ediilllideiiediieHluuulluxu^B:iIi`995@C<DD9<A599<9999<SHuc%!9<55,C^T<OzszwssnS5"@,@@@HSHSS]Seeedeeidinxiidi',
    'lfedeZHSluxuuuuuiH:iTud-22<@8@D9?99AA999<9ADHxl2!+5,2)!;OZzwnwssswyZ,2dO-SHSSSeeSediidieilenuleiidISDD^]iilxuux`TH-eZiO5259J9A<<5<99999599DSJlx<%%%)%)+4PzssSs|sSdssn@dOSSSSeeiiiiiiiiiSeniiiQ<S^ID^eIHHiuuullxcFH:^_M92258SC<OeD99599<<99HHHixg%%))+444;sdddn',
    'wdSOdssdSdSSefdisllnidiiileeiidTI?;DeS]`^HHullisf_kJ:CQF959<9<<?<O@<99555955@CHHik2!)1+1;;sddsnwdSs@dssynSSeSeeiisulilsinliSeSei^`^ii]OS]HHiliiifZRT:CYF<;5D959559<@55<59<989@IHli9%)+12;wsnnssndnSOdns|sSidedSeiiluluiiliiiSe]dT^eHSee^<8:SliidilQAC-ZQA99999',
    '59<9<C<8<99<9@<<C@exI%*241PdSsssnddn@ddns|sdiiniiiSnluuidiiiniJeS]^DaTDTID?C:]iinliiITJ,QQM99999A<<DellSS<5<8@8CSJ`xf5&+1?dSdnnndddSSnZsy|ndeniluslelTMPcliiiiS]HSi<<F<59`fe:H]eSliD5cT,QPA9AA<9<?9<OTTiH@<59<CS]SSxHA4;QnddddSSddSdynns||didiiiluuliZ_liinefS',
    ']SJJIDIIII]`eSB:HS^`DD95M,PYA?DADA9<@<DHSiH595558<-<]C<ndssnndnndSdssnsnssysnlillnilun]il`edleeeIJHS]eCIJSeiJ]H-:HTF;MTID8PYFA<DOD@IeidS^i@225989<8@H<OsSdndSddssndnddZdnysdiilslilnlldedfdi`TSeCSDCS]D@C]DT8<C-:H<94AER98MYFDA<D<DineeeiS55555<5<CH<5TdSSSSSn',
    'snnsnddSSdnysSdiilluiiilu`IllIFF4D]IIJHf<"554?988--H824A;AD8VYPQAAA<OfliedS85555955DS:59dSSSSnS||nwysSOSZdvydeSinilldiSiuiSglY<M?CS8D^HII2C8<<;<C--:-"DJ8I<CVaVQVPQMPASSO852522585<C8<HOddSddSZOSSSddOsnOOssdeediisiSeOllui`dlMAFT5+<^JH]<CC5<ACC8-,85CJ]J::VY',
    'YVFPQQPMMPAA?;52995998<5@DaddndOSSSdOSOOSdOZsnnSliiiSeD_TIfiuielFRRRJC8TJ]eCDI9<H89--,,8DCHCCFNbVQVQPPFPMAMMEME52<555988OOZsdsddssssdS@SSZUnndilSsidII2YieediuinllT9IeCJHSeC<IC<C58-,""-5CC9MP1>baQVQQVPFPAM;AQA2<D5<55<@?;?EnsdZs|wsnsZ@Onyssideedi^IFTaleedi',
    'lelfieJHHS8Hi^D8^ICHD:-,--2EENYQ116VbPYVFPPMFPAAF9?9<F<<@C2%**0Q|wds|snyyZn@dnnuuieS]diHIlglieidiieliS]SJ]:@i`I<TJJJJ::-??ENPbY+/111PbMMQMFMMFMAADT959A@9+!!*4Znnssn~ysy|ssdZdeluuiSeSSlSiiiniS]nediS^ee]H@BeiIHFHS]H:4=>EPYjM*!3/330>NFMMQMMMDAA<<40)%$!!)*;d',
    'ssdsnd~|nyyysZ@ndesxufdeSueedilieeeSieSieeS]@HSl]HTJ]HC16EMVaY4%%&=6300/0=EPFMDMDF@2&%%&%)%%*1>nnOn~sny|ddsy|nSSsiiluZ^STS`SiluidSS`dfi]ded^HCSlS^`S`Z16EMYY?&!&&&3==6300/0064=4>;4***)***&)%0QddOnssnw|sZdns|ndOLO@MFQYV_ZeincYQPaQTnkTQP[jnpauluaF?1?MQYE*%&',
    '&&***06>=630000000*00*+****)&)0?ZSdSSww|ws|sy|ZOdsnN$>!&/1=>>44+&*+061%1+$*036>PN>N=16>NYV?0%!&&*&**0//0===6613131101+4+*+**)&%%&Zndnnnyyny|||SOSZsZZs!!%%!!!!!#%!1)!%%%&0*;<21&011=EVYY?0!%&&*&**&*000//06>==611111000+0+***)&%1VOdssnywnss|OZdSZydssE#&&&)&&',
    '%&&%;P%**00101;Qi;=EVbbY>*!!&&*&******000000006=>==661111000++***)%! NnZn=1n||dSnsdOSdnsw1!&&&&&&)***&0*0111466=MP[bbN6&!%(&*&******0*0/000000001==>>=61110+00+*+*+**)*%016\|nSSnnS@OSnssE#**&*&**000011114=>?NV[aP=0%!&&&*&*&****/*0*000030030000066>=>646111',
    '+1++0+0*1;6L[nZSSSddddnddsn4$*0**000111146;>ENPVYP?0&!%&&&*&&*&**/**0*  000000300303000016;==;44111111ZMAVZdddSSOSnnZZnnnss=&001111146=;>EPPPNE60%#&&&&*&&&****/&*0*! #L00/00300301001000*0016=>>;?;;EEP[ddSSSSSSZSdSOdsssn/111664=>EEPPVN?=0*%%&&*&&**(**&*(*',
    '**0*%  =v~&/0000000003003000/***&*11=?NVdddSSSSSSSOZdddZZnnnZ=>>EENPNNEE=10&&%&&&**(**&*&*&****00*$  =r~vt=%&/0303010103000000****)&)1>ZSSSSSSS@OZZZ\\nynddnZLLE>=410*&!&%&&*&*&****&**(***/*00&#  =v~yoto~r6!&*0013030000000/00*0***+ESSdS@@S@40*(15@@;LZnO.$',
    '&&%$&$%&&&*&**(**(**/*/****/0*0&  #>v~ytotto~~~r>&%&/0000310100*0*0****)0OdSSS@20*1*&&$$$$&(//$&&&&&*&*(**(****&*******/*0/*&#  (X|~yrortotozzz~~|X6!&&000030000/**0****&0@@,10$&&(*(&&&(&&&(&*(*(*(*&*&*(**(***(**/*000*&!  #=m||vrooootooo|z|z|~~~vL0&%&/000',
    '00*/****&&&$!$$%$&&&&&&&&&**(*&*(*&&*&*(**(*****/**000/*#   #6m|~|vomomotoootozyzzzyz~~~~tU6&%&/*/*0//*&*&&&&&&&&&&&&&&*&*&(*(*&*&*(*&**/****/0*0**&$#   (>my~~yvtoooooomoooooyzyzyzzyz|~~~~ym>10*(&&&*&&*&*&*&&*&&&*&&&*&(*&*&*(*&**/***/*/***(&$$$#&=\v~~~yv',
    'ttomomomomm[ooooK7WK77myvvvvtvvvvvvvvvvvvvtvy~~|oXN=000000*00000000000+000000000+01+00RTc^ffTI^J^^JCJ`2Cpvototot7W7WWKvyvvvtvvvvwvwvvtvtwz~|v[>1&&&&/*0**00*00000000+0011+111+1+1011*4fJT^JJJCCHJCHCJJ-eJtvooptt777W\Xyvvvttvtwvtvvttwz~zoN1&#!&&/*(**(**/0000',
    '10*0010111111+111111140;fJJJCCIJICCJ^JJ8c^:Itzwvot7W7WKZyvvvtvtvvvvtwz~zoL0#!$**/*(*(*%!&/*000(?lI940000110**01+1444444?``^IJJJJ:C]JJf`)pxI-+=Xtzw77WWLmyvvvttvwtww~ztL0# &(0/*/**/*0"")%*00010gT8<I<????E?MTCFFFAAAAM?Ruiff^fff`ilgklf)_zeJ8++*>m77WWOrvvvsvt',
    'tvz~vX1#!$*/*/*(*/0014"",))*1;>?2M_52<C`c_TRYpf^efigTTYRQYg_uxuluuxlulggu^<^_kI2;F24WWKKWsvvsrvvz~o>& $*//*/*(*/*04;9225""",%)?4"%"c_DFI^`ffklukTTgi`TOTcZQ`suzzuixuufITxl^<8FYP_^CI\XOKZysvrv|z[1#!(//*/*(*/*/01;9;525-95,5"),,"" 4zk_aFA;FcpnT@fkkuldJ^fkuuu',
    'zzlkfkulf_`^u`8ATI<D]HrWKKryvs|yV*#$(/**/&/(*((*/1??2)))5@5,+5@@25""%%MF55MO<4AQ^SI`lgZxcC`^gulwwzxlCcl`iI8,Cxa`]C,ARJW77Wsyy|[*#$(0*//(*/&$(/01;EA,,"")"5,,""9,""5"")!9YZ`S@DQd`^STildkgJf``nuwpwxuljICIII5,IiJJJ82DDK..\y|n3#$(*/*/(*/($*;MOO@AdF<-,,")"5,25',
    '@,")2"2,!AdsSTO+Ound`ddknpn^`dfkuzg`^`ul`IIT^^J`fJ^I+!<YrK.y|>##(*/(*/(*((&1FSS@O5-OZI@@-,"2,5,5-5,""++29dd`dSO+OsunfslwpnlifffJ`gu^^^^dli_i`gi:figD22_x\WWs(#((*(*/(*(//6MOOSZOSO5@Sd^S<5@@@5-,2@22+)"4@sZId`SOajZknTnsunulZ```C8J^DJTfflkkkie-DxDDCDck\U6$$(',
    '(/(//(/(06EZSOTZZTOOOOAniS555@C@222-2"22+4@snZdddnunczxgZgjpsxf`if^`dIJggffnul`^^H+xcR__CJm6$((*(*/*(/(1EPTZSOZSdZZddnZOn,,55<H9,,+@5+5545AsusnuswwdkxxnRsknuuud``ii^Jik^dllu``f^C9xugkg8:/$(((/((/(((6NQPO`SOZZdZZndd5"dA2"55@@<@59@5?@4;@szusswwskdnkdpwknpk',
    'ul```HI]fi^^gnu^^feJRxkuxuH-$((&(&/*((/3NQMQOSZZ`ddZdnnn<55,5FZO+<@@9+O@??@?MszwwzujjsunuswuaapinlsieH`^JicgfklH^`iTFzlkwu]C(((((/((((3>QMPQQZdddZdknnSwd525<swsO;OIOP?OOOEOZwnaunQTnwwwwundcasifixu^J]JTcuulnlifJgkksusxuJ<(((*(*($(.6FMMPVQOaZcZnnsT@OZnOOSd',
    'nnssVZsssZQVZanwudIDH@IsxwnluldudJ``s~xslkglnillxfTJS^pxuuwx^C(((((($$(0EMMMMPaQAOanssSSnSdnnnddddbnnsndnsnZVdww_D<Old:FpdgxuudsiI^iuzuxzzxlefnl`TZIAJ^uwuzw^J(((*(#$./3EMFMMPQaZdnnssZZsnnnnwnssnssdoZbdozZZnbnc-IxuuSDsndkunduwfHTxxluxzlnifiiTOTFI^^Hgw~xeJ',
    '((*$$$.(/;I]GBBFPT^lzwszndusssnnsswyzsdnZnnnnn[sZZZAIuxgHOxunddinuzzs^wxunlzlieifdiJIITJJJJ`xwf^((($$$$(=ReGBGBHP^]]lzwzsnssswsswwwwwdsnwsbnysnnbnnZ<@IOCdwwussssuwwzzzulfizx^De`llfJ^^^TJI:-cl^(($$$$.0DI]CBGGGDazd^szwdswswwwww|wzssswysnnnsssndnZZITSdujsnl',
    'slnzwuxzzlldfxz^O`^lw~l^^^^C<85,Ce/$$$$$1]]G]]BGGJ]kwnnwwssssssswwzsdnZsswswwdsnnsnssndsslsdQkTQZTjpuuwz~uif`wzfJk`f^fzx^JkgI9555H$#$$3>IG]HehCGG]]isuwwwnssssssszsZnndnssw|wZnvsdnZnsZszza_nuQFjasuswzz~zld^lzk^iTJIJfxzfJ^e85848#085DR]]]]ie]C]]eeluzzzwwssw',
    'wwszwZnsndZv|snsnwsnsdnsnozwspxwsxzwuuwzzz~zl`^fwulsHJJCTuwuiHHH94)8&GGGBJ]e]eihh]]]heilzzzwwdwzwzz|~nnnnsnwzwdnwssssdswnnyzwuwuwwwuwzwzzwwzu`^JuwxxJDJ`flulwl`H8"+J4GBGB]hf]]leeeh]eeiluzndnszz|zzwzdnZnsssswsdssnnsnZswdwzwwwwwxwzwzzzwvwwwfSIlzks^Jfffulnif',
    'iI:I,C;BGGGGfiiBeihieeeeellundnwwwssnnnndddnsnsswwssstsnZZnns|wwwzspzzzwwppnkusi`Ifzulff^^fulf``fuIJH,B]]GJGJileGlieieeeeillsddnssswswsdSdsnnynswwssnnsnsssnvwwwzwgZ`_dJ_ZT`_dkkg`^zxn^T^^iu`IH^kzxfeeBGhJGGJlllBeihiheeeilnnnnzswzwssszdOddszswwwnsssssUZsnvs',
    'wwsj`naQTgd`Tdklul`S`xzl^HJ`gkfI^wzzzl`]GCh]]GGhulhJiiiiieeillsswnnsswsszsZSSnnsssswwwstswN=nnvssgnpd_cTTaTFOFQTdwi^Ig~lIJ^kksuduzzzuTFeGBJhGJJJlliGeihileeeiuswnndswswz||nOdddwzsOdywwyssn>mssndZ_sgQaZQD<<DC@DDTfd^`zuIJJ`kuzzzzzzlDD^BGChhJGGhxl]hliilieeil',
    'sndwwszzzz~wZnnnnnn|wO@dnyysssnswnjQTpdTa_IA<@<DDD@D``JHusJJJJ`wzwzxzwlRTfBGChe]hJ]xlhelielxeeiinZZdssswwz|sdndnwwnwnsdnnnssssnyssspnkY_awQ-<<<<@DD<QiICkuJJJJ`wzuzwxzg`T`BGCJh]JG]ixi]ililxieeilsssdnzwwssdsnddZszsnwnsnnwwsvsssssadjcank<59<D<D<D@DkfI`uJJTH',
    '^uzzwxwzzTIIBGGClh]h]hxlhiliilleiiixzwswwzns|nSnwwdswsswndnnnsssysnotjadTQFQ2589<@<DDADclJ^lTJ^HIIwzwuzzzDJIGBGChhJ]J9Fleiliilxhdswlwzwwwzw||dOdn|wwssswndddnZnysmZbonaTDDTT5585<<<<@D<Qu`cu^JJJH8azzzwzxII^BGCGclGhIZEPfiilillljnssuxzwz||wwnddnwsswsvndddZdn',
    'ssn[[[abda9DQF5,5959<ADD@Dkxww`I<HJ"Rzzxzzzu^JCGGGRlhJ]QZNPdlilllluonssuuulwwswxwzzstnotntssdnvs|nXZPQVanjDFD<2555999<<<DDQgngfCD<J"DzzwwzwzzkBCGGGkhJh]ZZN[dllllilusnsssluxuulluuuxwwsobobodrswmVVPPPQVjjDFF<,5555595<@AD@FTM^I<<H8,pzzzwtwzwBBJGRhf]]eeaO[[j',
    'lllluszwnnssuslluuluuluuuubbbbbZ[VOPPONPMPYaFD_92,5555559<<DDDS9FJ<CJB)jzxztttukCBGRhhg]hficZZ[[nlxlnswzynosn[Y[YQYaajgkllsd[Z[[VVPPNNMMPPQZF9Q55555555559@A<DTD9J<CeI8awzwtu_cgBCGGRhf^^hidsnO[[npujbnw|zsdnnswsb[VYYYVQYcaVVPQPPPMMMMMPMPpF<D52555555555<D@D',
    'DTDJCIJJCatwoacAbzCBCGh^h^elllswoZZ\Zowsmnsy|nZ[ZowswwwsssnobbbZPNEAEMMMPMMMQnYAF5,5"+2252559<ADDOJg`]CJ_bjopckpzbRBGCG_hfIZjllwzsbZ[Zowssoss|dZZZmwwssstnossssssnnbZNE?AEMMPaY<D2,2"+"2525559<<@FF4DRIRb[bjpwsYFA^8BGJJhcOZZbdnvz|sdmZ[s|wssvysmZZmy|ywwwssss',
    'sosswwsssbZPMMPdQ9D55"))255525599955;2+?b[Y[aoaQFFFQRBBGhRhjYZbdbZZms|wnmZUnZOvysysnZZZsvsywy|wywwwssssssswssQPac9DDRQ2"5555525552+ *922<P[aaYFFFFMDMBGRhckkpbZ[ZmZZZ[syssZOZOOy|wysnZZZmndmZZ[dtswwwwwssssns[QajA<DQTT29-555522"+!5A5252Qj_QQQFMAAM?Ihhcgfkpp',
    'pbZ[[[dZZny|s>OZZOr||ysnZZZsdOmoVE?EEV[nowwwwwsaMVZI<FAaxM55555""+%+5D28T2IcTZ_`ZIAQap46?clgkjjjakfcdmZ\drns|nLZZOOm|||smZZmnXssssmZV?;?ENP[bnsPPFT_MckklTF5,5224;2MOD<9<2uukgkgkjjbba1116RRbRaYacffksn[Omnss|sEOmZ@my||nZZOZnvssswwssnN?;;??EMAMPYY<CT^TI`D?9',
    '@POIIIT9F<)"bopjjba[QVPM//003>RYYY[_kkukuvnZ[nosyyOOZ\OZy|wn\OWvyyysssssvwsnZ?AEAEMMYQ8IIFIF<<I<DTR_QMkAc;)+VVVVVPPMNMMP((((*/6URYRVYYYjtsvtmZXZsyyUOnZZZvysZZOZsnnnOZyssssss[AMEMMNQQ`cc<8DFDTF)TaT)"PQ928"EPMNMMMEMPP?(&(((((/>P[RVYVosostsrnZXds|ZUZmZZsynZ',
    'ZWnsssZmywyssnZ[?MMMMMVQDQgD,,9TaQ9agj5A"D"+<;NEEENEMPP?60(((&(/(((3>PVRVbvsvvsvvrnZmsydOZZUZy|ZOZZ\nX\nmnrsysnVMEMEMPPY5F_uQ?"A5,Ra)9pY!Y<59NEEEEMPME6011($(((((/(((3>PVQV[[orsvyyvmZnvm@ZZXdy|ZOZO\OUOXZ[[nonNMMEMMMPQT<%Mk_8P,89FA2agMpA%4NEEANM>100111(&(&',
    '((&(/((((/=UVVPOPXZ[msvsmZsrOZZmdsvOO@UXOUNNPVPVPNEMEMMMPQD_<,8QFa95QpcjaAYY?1E?EEE;30011631$((((((/&/(/(((/6NV[VVVVVZ\nrsmsrO\ZdZnn@LOn\ZZ[Z[ZVVEAEMEMNPF<FpQQPQj2"cYMAMjQ?NE;;;10001131316*($(&(&(((*(/(/($(/>N[Z[VXVXmmnsrnZOXZZO\nvsnsnonnnnZNMMMMPMPYR9PM',
    'MPFaYVPPooaXE>>;60/00313111111***(((((*(((*(&/((($(3>UZ[Z[Z[\mnrnX@ZmZO\srsrnnmnmdZNMEEMMMPPVabbboooto[[UE>>=10000313101331361;0&*/&((((/((/(&((*(($$(3=NXZmZmmsvsZZZnZZZrrsvrsssn[NEENEENMNPVPVXPUNL>>=6610/000300010311131166;40)*/&((&/&(&/((((&(*($$&/=EPV',
    'ZX[mZ7LOnZOOZWZ\\XXXL?NEEEEEEELE>>>>==6100/*/000300030310313160/466=1+**0((((/((&/&((&((*(((&/14??>?=37OLOZ@@.3366===>=>=>====66630/***//0000030003010013011/(&/6;6;==40%**/&(&((((*(((&((*(/*/06;?;@@NOO@@@>/////0/0/0/0/*/**(*&*/*/0/0000030003003031010/$&0',
    ';E4446;=>>=1+**(((&(&(&(&(((((((*/14?;>;>>L@@K0((&(&((&(&(**/*//*/0/00/0000/0000030100100/(!&6E;=?64644=4;=;611+0*(((((((&(&(&(((//01;;???;60(((*(*(**/*/*///*/*0/0/*00/0/00/003000030/&(&0>PVN46;4646;=;64646411+*&*&(&$((&(&(&(&(*03100(($$$&&(*(*((*/*/(*//',
    '*//*/0//*0/00/00/000//&&&0=N[[NE>4=41446;=;===666661>?+*&&&(&$($((&((((&$$$$&$&&(&(&((*((&(*/*/*//*/*/0*/00/00/0//&(**1>NPPXXNE>1;=44144444;44441464[ybP>41****&(&$&$&$$&(&&&&(&&(&(*&(**/(&/(*(/*///*/0/*/*/*/&**16=E=UXNLENLE?=;>=146;==;664116111mvm[bbYP?;',
    '1110***(&&(&&$(&&(&((&(*((&(*(*(/*/(**//**/000016=ENUN>=36PNEEEE?E4>?>zwzzwzwzwwwwwzz~~woYAA4+))))))%))))))))))))+41+))!+ajkjkkT<kllgkkuxcTkzTHuzzxpRII__e^Rcvvvvvvvvtzzwyzwzywvzz~zwbM92))%%%)))%!)1!)%%))))))))+4+))!+wzxxxxlDDlRRxkajxlcxxpHizpucRI_R^fg_Fz',
    'vuvwtwwtzyzwzwyzzz~wjN;+%%%%)))))))%2lA 9f!))))+8+2C,)!)Dzpuxxxi^DxxR`l_[pkJHxxkHzzkckR8RJkxk2)j~tvwvtvvzzwzzwzz~sY?+)%%)))))))))))+^ID+T]5!))%55288-)2DuuVuxxlRickxlgARcx_-,:::z~uRcjRRx|xg-B,"xyvwvwvvzwzwz~ztM2%!%%)))%))))))))+RC8I9JC^!)))5,,8CD;ckjkutpR',
    'RI_RckxgDRDRkfHSdSI@IDxR?hII:--BH"R~ytwvwvzzz~zoF2%!)+%))))))))))))+AJ,CfICCJ)285888RD8_ku__cuuJflRRCgxDDRR_kxzwgSSH@8D?9RI-BfS:B,8Iz|wvvwz~zoF2%!!)VE%%)%)%%))))))4I,-<gI,C:2"58D448RR_xc_Rjxc8czgRfpkcD8RkkxxndSS929<TakkccIu]---)<z|twt~tF4%%%%)+N?%)))%%4+',
    '%+)"2^C8<JfIHC:8)"888R8RRku__gpkkD?lklxyRuRRRR_zubTOS555OuouucIck--::-,8w~vba9)!%))%2NN4)))))+gR%)))FC,8CJfTiC-C2+28Rh=Rhmuk_ckkxgDRhpxx_R__RRbx|zwutnPAdzxzx_k^:B@@5<9,8gzw2%%))!+84+4[;+))+9i^%%%5I88--f`fk]-J?22RD68R_ppukluu_hRkg_ppR_zpRcxzzzzzxwp~zujxpc',
    'fHei<5`ul@,,bt%)%)%%28;9!6P;%"+FCJ))5R8,88Cl`^lC-:2+28R/R8RpyykjuxbRRhR_xoRlxu___xzxzukwpzxupkhgHelsO5Dlxc5,Aw)%)11;CRDRD21;%)1D,D+)D8-8:8klHDlH-H2228RRDRDgxyucpuugRNRkyzxpccll_gzt|zpuoFiu_CuCHilunI5-<9@-Qz))%%)2)8hh]G85)%AI8<*MT":-<xxJHIuI,C5*8G8hR4EEbx',
    '|pckxu_RADR_xzxzzxkIkz~zup|jIBB-BCHeuussd@@<<,<M%%)5D++RI8CJCCH+_D8_IiT-IJ^if^@DxJ-:JhC88Bh;R?EcxzgcplucR_c_Jg|xxzkDl~zvukuxy:::-BHSlwxsnjT9,T))))+,2_^C8:HJ:CJ;^8TeJ_^^ieHHJHJ^fC::CIHC8J908hCFYpxj__JxkkhRRRgg_xkRkwzzz__Cuc-BB:CHJ]dfT<9Ig5!%)%%2IJC--CB<C^',
    '`IJ^e^TfIHICCS:CCSCCeHHeCCJ51?88hH4;Quj^-JzgRR^i^c_x_fxxyzxjk_gu-:HHHHH:C:<Ikk;!%)!+AJ]C8:C,8ffIIH:HJ^liSIJSJ]IeJJJ`J:HJC,8cl],-B822;QxgH:ixRTllcRgu_kkjxzxoj`lj:BH]S:JgccklQ)!%));IeCC::BCJ`i`DI-,:H:H]]fSJeSHJSeieS^Jeeixx^^I-:<12;?jwfB:ilcgucRifcf__kxpc_g',
    'i<]H:H:CkjkpY1%%))))l<eC8C8^eeJiiSi8,--::-:H^JiiS8:HHO^fiigii`efg:J1+)2;AswS::]Hkxlkk`glgR_jujRkDIgSB:H_klY4%%)))%))^J^CIJi]HHJ]SefliH:--,---:Hkuug`T^`d^d^iJC^f88<94)22;Fsude:::]lu`_culcTcjjgxQ^]::JijY;)%)%)%))))<`TlieH:CHCHC8,Izzuf]:,---HJCkz~xkf`fifnli',
    'e<,C+?9!)+24?jlS:B:BHei_RRkcR^caby_C-HeAA4?4+A2))%))))``plSC,,Cl^H58^`kuulwi^H-B:::H`upfdi``fuu`5,:!)DD5+)+2;Qxg@BB:BHHJTRRcFF_pruRTkk4!%;M+?V?+%+)%%)QlfS::,-]gulJei`dJJTJJSikI-:JeJlzle`SJf`5""-94D,2H8%"24?pcT-B-:BBH]kj_FDcuvpukM)!))+2)?Y;25C2++2A^J:CHJi',
    'iT^SigsllJJIIS:CHe]^HC:Cedukkz^"",-HFg8"-5"))+2;akdOBB::BHH^gu_TlppR;*!%%%%%)+24499D8848ux^If]JJHeJSfT^lflnlilIH,,:]H-::-:Huzx,22-CiuH"252))+"+2As^g@:-:B:HH:TfcF1*!!%))%))1244+58DRh0481?iJH]eHH]]`liSJOJJfif^H:::<-JJ-B--HxD,2-:IkJ"",5))")+)22YkZ^-,,:B:H`u',
    'M+!%%))))%)!+?41+%29RhR048!FeHJHHHC::H`uT^^I:I``S]JJ]^Jil^HHHgc),5:If`,""5"%))+")++;j^DZ@"-@Sua4%%)))))))%)%+;1)%288RE_R84eH-,------::Hxku`STH^H8C:S]eeHHiTHkx`2,-Cux@22"88%))))+)++9QggiSidc;!!)))))))%))%%!!!!!"28RRRRE&iHJC:---:HH:Hkwlxukk`SCH-HH]H:T`lIkg',
    'li`:u~k--52IHH"))))"))+2MQFM5+!%)))%)))%)%%!%%2+558DR88RRh3+`e]HHC:CH]H]lsldfkfulikliie]HfxfiiTTeiJcux^-5"8f,"))))+))))%%%%!%%))%)%%%%!!%)2AAJeeeSguxxD8RR=?9FT`^]]BHHHifjg^^^S`TJ^gckugsuzzni`fS```lliH-"H2!%))))))))))))))))%%!!))%%9FM<HC-HSlnnlllk_9864E%)',
    '2<DS`ee]eHCdjnxnfJ^HZ`SJ^SCJpxlikT:iJ:_niSBH2%))))))))))))))%%%)+;4;JeSTuxlilgIBeswsnZOOMR82?[+))%)+29nlH]SeiFPpwzxckffTJJ<`u^eJgeHeJ:M^iiJ8%)))%))))))%%%%%)29DDHH]eHeugcgRA_k:SxwsndTEEDB-RX++2"))+4cuJHHTef4+PokSlwkd`SJg`]H^fHGJ:JH<;2%%))))))))%%%)08<DJH',
    'BHH::SIOfkRclgRlc-GuusndZaO,-:-;+2+++2;YJgs`^CS``EYH-::u~zxcg^eeH`]H]`-HHHIF9!)%%)))))29D_`HBHHHS`cTRIclc_Rgxg_hRR:Bnixxupld:--9+2+++4AfS`Pjl`Sil`H:::^uswwzzliHH^:eu],HJ]T`^"M9!))+2MRI:GeB-BeulgcR_RjcgR_Rk_ptlxC-:]zxuxklx`,-2+2+2;aJHe21jllk@::HJiukT``gzu',
    'S-HHCelH"H]lYC:Jfi))54FpF":HeH:-ixffi_uuRg_k_ku_RgRj_-:SzxuluaPpI,222+4MgIJe5*?ukSJJfeinspnuuwx`H:H:J^Ji:CulZ-:HeC<%+?ac,"-:eHB-SxigklxkcRkupkuR_pbcR--Hzxxzxgcpu:1424?Y`:HJYNaTHHH`lnA4?Ppugsx_]-uxliHe^Czll-:HJ-HMFITu8",BSHB-BxkkkxxlggxoxxkpNRpjkBBdzxguxl',
    'xuvC2212EgJ:C`xiHHJH^fSe`MYjudcudi^-xzil`lIIxwl:--eCeiJ:]u^",:]SB--ixklxzuhj_jxxulR>gkjclxuuc_uxkpoD;+2;RkH-IlkHCHJlx`S^^``npgni:JCIx^lig^-Jkug-:CH^iCB:Hxi"":BSHB-:xuxxzzyjcbuxxugRjpkgxucuxuxabjYZ8+4Aa^:IleH:C^T>sxffnif^gsuJ:eCJJC`uJ:-eITf--H`u`-::Jsu:":',
    'BSHB--Hxtxwx~zkRbuutvpgpkuxljxuujjwnSZ844MgHCJldCJdQ>FkuiS]O^nxxkHHJHH:-,:iJ-BIlT,HJklH:]H<puJ"-B:HH::Bw~kgdTpujgjpuxxxxxxukkxzzjwsdTD52;aJIHSkkSikTiiI^e`C`uzzzlJDHICI<C-,::,:eI-egu`:BH@8_xg,,::BHB:Bnndnd@O_xpkuppxyxtjkupxzzspndQ+);bg8CHIJulidJfleSSTdukg',
    'lzfcfIJSHHHIC,:BH:HiAjxHH::5;Rxx:":::BSH:ndxu`OIOuxxyxpxpRRb_gguzzwsddZO4PpD8HJHJuuSJIHSJJfuiJ@TkxckuTSJJJ]HHH<C]HeD+glC-H-Dc:Cfi,-:::HSHnkzl@@OOxxz||~kRXRjgpkgxzzsndOc?R_<HJJTfTkffiS`gsxkHI^J`ukkfSITS`HC::HHHil22klJ-:CkC,:-l@"B::HHdnuwd?D@dxzzxzuXNR[gR_',
    '_cuxxuaakuNYT:^^^fd4;PMkuxui^idei:Tx`H`fIT^TSH]]HC]]D 1gkS::d<"8,:x`,-:BHSnnidOdSZzxxztxbRbukjcRbRpxukfRuaEgJ^f^SlxiTIakld^IS^^i@"`lu`I`dJ^SI:CSeHB-:C9u^J"HI)88-Hz`-,::HSinnSZ_dxzzxuxzopRRR_kpl_R_kgcclu?kIi^]SAjlTfln`IST^SJe:5HSild]f`S`IHCCei]C::iwIHe:"5',
    ':-HAjuH,-B:HSenlndwzxzzupRj_M8R_uxgc[__R?Rll)EPTT9)4_kln^`S^`e`eS:CHHJ^f`i`JTSTCHSCHeH,,SxIfI",5-:<+?ui---:BHHHSuxxxzzupxc__RDclxxkgxtRRD8Rf+*1++2Ylin`T`I``SJH<Tn``e`diuidJ^iSI<HSCH]:"IzxT"",C-8414YsH":::BHH-izxxxzkuxu_li_kuxxl_uyulcRI8+++44gxgd`IS^^S^HI',
    'Okxz`JS^`VEVxlef`SJCHSCJC-<zx,"":H@"*EN;kgH,::::HBdxxxxxupxppku_kxuxujgpuxoRB-++)++_l`fS^JS]e^cpxzxxI,8:CC94LokSH^SCCSHHI8Cu8",-HC,!)+44PudH-::B:HHefcuxzuuppplhjkpuxplcgpRICH++++);lkl`]]SA9;?VppuuTC<CCH]]H_lx`^f`H^i]lIIH,"-5-5!%)+24YuuS-B:::HHSHS]iuxxxpk',
    'RRgpgckzxuuRCJJC++++**_uldIA4+)4;PakfniCC@:H@8:H<C`llki`<99k^,,-5--++++)44YwpHB::::BBHHH:HSicuxpx<CT8HCII_lRh_ig1+++))15;;;4422;MajiT^fi`IC888,8:<HCC@]A !1kH"-8-:<?;;E444MujdB:B::::HHH:B:HIRluu_JJCJJHJ^^^c^_T++++44*))2;??;42;Aau^SJSdf`OI<88<8@,-,CHC+2pH-',
    ':C:84?44>E41Espc:-:B:HHSSGHHHHCJfCgICCH`^IHJR^TIDI11++1E4)+*+4???44+4MgiSICHO^`TD::8,,HC--:C:^gCC,,5!+1+1+24;ppcS:HSHHS]SedeS^^lC<^c^JISJJ88CDRI_k21++4=14+++++4???;424AIT^``Id`ni^CCH-::-,,HHkuJ^C*!!)"+)*44bzjkC:SeSHS]SCSfSJSCIIcsjccITCIRT__pk421++99222++',
    '++24?AE?;41+45ATluinkl`^C:-:<-:CJCJeJJH,,-82?1+V~gd^HJSHHHDTTIIT``IJTYxjjp_Tcga_R4%E412+1RR289+++++++4;AAA?;42+4jlfS^SJdi`JC:-,CJH:-:H:",82+2*1NwpcjJD-CT^fkgkgcc^TYRpupcjkcYRDDD8&&4411+;RRR=;++++1+++1;;AAMA?;4Yi`f^gln``JHH:HC:-:---882%%+4?Nbza_II8:^J__cg',
    'gccQa_?NYYgRMP;)2414*%4442+%6=6_=+++++++++++;4;AAMMFTkld^kcJJJH<CC:::,,::+884884NVXwwFAgICDCT^`d_a_QF1601*4*!60%&&*&&%444+14=;>>+++1+1+12+++>+)144?RRR_uiluJS^HJ]H8-",C:22hRDDEANRttjapaTIIITcYRaYA1!!=1&*%&)*)**&&&$+114+EXNE4+++++1+2+1;0;>4+)+++1+4DRR_ug^^',
    'JHJ]:,:^^8<RRhRERRPmbN?+ET_cY_aYMN4%!%*)*)*)***)*&)&&&4I_4+1E?;++++++++++++4>;>;1?+++)+?8984+DRFYII]C8RIR8RRR>D81+;P>4>+!*4444+*%%%***)*)***)*)***&%&D9 M_M+)0+++++1+1+1+1+12>4%+?E+);N;R8>2$%0=666*9D22R8;4;R442+2+E>>*)*%%%&))***)*)***)*)**)&)%!2D) [tEF_?*',
    '++1+++++++++++++E>4*EN;;)&;?;1*&?6*+)!++28RRRD;888D81&+>E?**+**+***)*****)***)*&*%!*D9#/ty~~X;F_;*)+++1+++1++1+++4;??>E*4;40***)4%))))%&2DR6;88=6661**&)+;+**)+**+**+*)***)*)&)&%&9D% Uztoyz~yN4RT;**+++++++++++++**)%RLE=4448A2&*)*&)%+2C8;;64?6///*+*****+*+',
    '**+*****+)*)*&*&%&5<+ =tymmoyyyz~v>;R_;+++1++1+++++++;>;P;*;ERRhE84**))*)*28886488//00+*+*+*+*+*+***)+)**&**)*&)4<4%/oyomoomzvmt|y[733333373676676=6=6=======>EPP;=>>LELENNNNNNPNNPNNPNNPNNNNNNNNNNNNNPNPNPNPPPPPPPPPPNVRQRMtt|vU3(/3373733676376767676737676K',
    'NVP?6>>>EELLENNNNNPNNNNNPNNPNPPNPNPNPNPNNNNPNPNPNPNPNPPVPVNNFDyoK$$.3.3333337337667633736766===>NPP>=>>>>>EELENNNNPNNNPNNPNNPNPPPPPPPPPPPPPNPPPPUPPPPXPPXPVVPA=$$.3.33333373376333373767=7=7=K>K>L>==>>>>>L>ELEELPNNNNNNNNNPNPNNPNPUPPXPVPVPPPUPPPNPNPPPVVVVXV',
    '#$.$./3.737373733377767=7=7===>L>E=6>==NE=>>>L>>LEEPNEN?PVMNNNNNPNPPPPPVPPVVVVVVPPPPPUPVXPPVPVVVmLUbK(.33.37/7/7737==K>K>L=;E0>E46;=;>LQA;ENEENMNNEEAMM;;EPPNNPNNPNUPPPPXVVVVXVVXVVXPPPPPPXPXVPVzsdwobL.3KbQVbXPVXLLLLLLNPA;?1+??;1?0?PQP;?QMMFPFQPMFQQA44??EP',
    'NNPNPPNPUPVPPXRVRYYYVVVVVPXPVPVVVPzvbnonwUKpnadYsajpbbjb[XVPP;1+*;;54114MaQ??PYQQFPYaYQQMF?5444;PPNNNPPPPVNXY_Y_gg_RaYXRXVPPPVPPXPswtnaospvnnQM9[noosbooopaY4!*+)*+&?4P;MaQE??YQVQFYba?4AF;14;44;NPPPPUVPXRggggccg_ccbYXYVVVVPXPVPsvtbdoowsadZZ9PsosoobZoooo=+',
    '++)&*%1+44;ZaQMMPMQPQVQQ;1QF5*?94+14>NPPPVPakjjccc___c_jjRXY[VVRXPPVsjnsbdosonAOZOVnosbnOVZ[stpP*+&%+445&4=YZMVYQaQMQVQQ?0FQ?*4<1+++?VPXPR[kjjgcjc_Rc_agbaaaY[R[VVPPstn[n[sybdP?ZONnmno[Z[ZaowE*+*+4?;?M*=Z?EYPQYE?VYQPP?04AF42?*2++6NPPcc_pjgjgc__Rc>Rujjgg__',
    '[R[RXPvstZOOownn[ZodZbZZZZbbntoY;$464NP+ZsNPE11aZ[Q46MMYQ?;;AFAA;4**41;?PVkc_ppgjcg___cNbupkpgcRabRXRVswfGOZ@tndonstnZZVZVZovjj4111;6OP*0PMO#&144bQPM;?QP??;??9A;A;*9EPVPcggRgjpgjggcjpuppbR_ggggc[V[VJJGBIZVsZOZonntM@ZZ[Ztnod040;EPNA1&+%;**?;4?4;1;EP?41M;1',
    '1?4;?MVVVPVgccR_cgppppjpujgkgbcc_ccgRXRV]JJBCQZdb@;nvtsZO[ZdZtsVQ1>?VdV?1;A?141+4O;14?04MQ?+ MMA414411MVVQVjcc_R^ccvutptpkjjkkcR__Rg[R[V`JGG:TOsnZEntnoZdnobbsoP4>>Zbn?OE?OM4A44?M;1;9?;6VM2!&?QA+0+1)=aPVaca__JR^^cutuuppkjkc_RDRggRXRV^]RGB8ow[OZvsnsbOtvsob',
    'pYY;6MP[NQQPOE;>ONQM?;AOPM;M9+#%1;;A?;;++PYVaccc_JJIRJRutvppkpgRJI;hgp[RXR^hGJBCjvnbbsonodVssononaaV9<9?MPOPPAAMZPQMPOVFMMOPA2#09EQ[M??+)%?aj_c___JJJhDRxppkgg_hDIhRukRXRVJJJGG8uysZZPZ[soststbabjaO<:-OVQbQQQMVQMQQaYQYOPMOA9)&PZ[aYM?;+%VwujccccRCRh_Jkxuppc',
    'RRJRRkpj[RXV^GCJGBc|aZnOXnostntonbYbF@<@@<QQQQaYZaQQVZaYQEaZMM?;%*VYQNa?;?4&P?E_ug_c^CR___gj_gkk_ICJkkkgaURVJJJGIGCx[bbnZtsosoobonYM@C@:C:OQQQaYbYQYYQQaQ?;?Y?;?M;M[?Qj&#;4%4)!!1jgc__Rfkkg_JCDRJRRgkgkgcVVRHhJGCGB[nwn[ZossobbabbaD@CC@C@ITZFMMYZVQYMQZTZ)*FE',
    '4MZQVQYPM9+)&%;2*!*kkpkggppkgchRCCCJRkgkggccc_C]GRGGBRoswd[notb[[[[baYD<@CDHOIaFPFYaFQYYFQ`Q2$4?MFQZYaM*1?O9$#+92)9xppppjpxpgc_hCCCCkkgkcgg__`cIGCJGGIQjtdbss[[VVY[aaaa@C@IOTpaMMQaQMQYZQY`T2#4MZVQ[PM411*;19!*@5)"jgRIIuxvpchRJIGCChpkkjcgchgsJJGCCGBPjsbstb[',
    'V[VV[babja<CO^njQFMQaYQQQVQQYQF+&MFYbYFOA*+*+))%59+""cc^CCRckgc_JJCCRCRlpgkgkgjgt^CGGRGGRosobbVVVYYYYjadjsTOajYFPQQYYnVMYYQQQQQF01QbjQYM9&+2+!1A<++)9k_^JCDDRhgJChRCBGChtkkkkgggtcGCGCGCJj[[XVVVYaYYaYYajPNbMQaaQPYQ[baQYdQPQQFQ;AaZbQZ; $<5%&ZD+&2%)__^hRCJRR',
    'f_JCG8448gukgcjcgcsjCGCGCGGoXNPPPPVajacaaaaE>PMaPQaQQYdjYQYdjaQQQMM[baQYY0#4@""OF<+2+&1Tc_R^JRhIRhRIRRC;8hypkggkc_tjChCGRGCNUNNNPPY``__njjA/PA0YYQQbYYVabYYYcaQ?MYaZAPQPQ?452"PZ?<2%)!Zk_^^RhDR;NlchkhRhRRhtupkkkfVYJGCRGCGRLRPR`^e_`ccksa;1410?AYVaaQQYnbYPYa',
    'EPYbbYM;MMM90)6Z94A`?%%1Mgc_`__6_RRpkgc_c_hG2kuppughVoRJhGRhhRJh^h^^^`cfkkQ;44*#&??bQQZPYaojaYbQQaZYZP9#MQAM1)0ZYAFO9#EbYgccccc_kgjugcgghRhI+RxptlR2PXRhRhRhJGJJJJ^`ffgkg;;;14%&0;;QYVYY[ZaVYZaYVFYaPA)*E?PZM1?bYYZ;0)[spjgccgckkpupg_ggRJJG&8kkhR82JJGGCGBCGR',
    'GRh`fkkkgcgF&&%*1?;M4&VQ?YaYaaPVQMMQbn???1;;EQ?A;QVYjE$;M[bjgaccccjpukccgg^IJJ88hpRDCCGGCGCBCGCGRhgikffcc`fiD121A;?O;$0Y;NMNYaajjYPQFM;?Q4$EA4*AZV1bn11MNYbjcgcjgjkppjccgg^ICh+GpkhRRCCCBCGCGChRhkf`^h_^`f`McFFF94*Q??;MM;+&;??bY?F;P;4AA1#MA146N6#QV$?b[V[jca',
    'cgjgppugccg_JGDC8RucRJC8BCGCCGRhRhc`h^^_h^_Ri01cQZ?+1?AAQQFF;+*&=YQMQZA%0A;+#MM4ZbZ;;Q1&;;VVVajgacgjpxogcc_hRCh81huhRJC2GRGRhRhRh_hR^]hT_e_MM4*Eg;+%;?FZAMMAM9**aaaQQAM;?1;44PZNjjj+%;>;;EPPP[kjgajpptkcjc_RhD8R8cpg_RC8JJhRhhRhRhJ^JJJ^fcg_RA9MF# #MZaM1???MA',
    '41?Z_TS1?4;?QVZM?*EM2*9+AE0;PNNVcjpkpppkjgcc_^^R8CChpghRh8JJJhRhRhJ^J]hJ^cfkkjjT-<<$1AQjQ94AMQZA;?AICHJ^9;*MMOVM9;4+"*;A99)$ENEP__jcjjpkjcbcc_JJCRCpkc_JIC^hRJhJ^^]^hR^`fggaRRpC-,-,;jYFFD;YMZaM?MOHH90O;444MAQQM@*&,+1@?5*!;NEEV__acgpjgj_cg_RRGChtkk_hI8J]hJ',
    '^^hJh_`ffkcYR[RVc:,---,@E?Q?4d;FP?M9FTOMFA99??MZFMQ<*%"%0<5+%%ENEENY___jgj_____hRJC_vpggjRG;^^^^hR^`cfigcRVRRRYjT:-,-,,-+42*1AM;;MdQFd_Q_ZMAA9OM+1O4+%)445*%*+1E>E>NY_Rcbgj_[_RchRRxpggjghRC]Jh_^iiikc^RPPRPVYYjC------,)+1+;AA;444NQ0jTFFQA@MO*&4A+)&%O?42+%+',
    '%=>>>ENY___cjjg___RRlppcjcg__JJffif`JICCCIRRPRRVYa:-------5)AQOQAM?14&P0&QaM?QFM4!9OA9+%%%?;92&2%(66===>P_R__cjg_R_gjpjgggjggcRJDC8CC:::8CQRVRYRgT--:----@@5;;Q;1T?;D??4%&YZMQM@+!;AA@5+%#1O?5&+4+10/3333>RRRRRR_cR__cppjkojb_TIII<<JC:<H^QYRVJJ^C----:::SI<;A',
    'D*;MFOMFA+& ?aYFF9&#%MA?199))1;@&1595%&3.33.3>NRRRRRRR____bR[R_R_^TJ^HCCCH`cQQVTIIH<--::::SSIDDFA4*4?FDF?4;+1MZYO2$!+QZF+A;24*?;19;952)*//.3.//36>;?EELNRUNRXRXR__TTSJCCC@IaYYVT^SICC:::HHS`IQOIQFA?FZQD?9?2%+?AF+*%0QaQ+;>MM9;4+5A5++2)(.3/3333/33366==LLNLNU',
    'NNY_^^^SJHHC-CIQYTHCCCHd^ZST`g`^QTa`AAQ+?MMD9&&&&4A+&4MFM5;EZaPP?45%*2+%2+&/////3333667=>EENNNRLRNV_TTTJSJJH:-:IJHHB:-DgdgTTg`dT_aZg`nI;1+4@;0*4A;44+19?;?EVY[QMA9+&&+2*)"&/./3.3.3766=>>LNNNNNRUPVY_S^T^^SH<CJ]JJHH--,HkcFIZFTQdj_`kD?;44*;+0ZaF;4;;4?A?VZbY[',
    'QO1+2%$%*+%!%(///333666=>>EELNNRLURNVYa_TS^_^JCJSJS]H:---,:ITITFIajdT`dcQM;44M44nYMF?;4AOEMMVoaVZN+#+)%&)!)$!(/.333367==>>LNNNNLRLURQVYa_^^Z^SJJ^JJH:-----,,CZTQZcajaT^gdkA2*?MYpaFMAMZYVMQPZ[oaaA**))&"*%)!%(//33366==>LEEELRLRLRUPPYVYa_`^^T^SJJHH------,---',
    'IajbYcZT`YTZA0**?aYQPMEQojaY[Q[Vona;+;5*&&&%$)"(/33366==>>>ELNELNLNURNVRYYabZ``S^^^JH:8----,---,-@^T_dRMFQFAFjQ*;YYZ[MQnobnbaZbaonV+++95&&&%%,"(/3366=>>>ELEENNRLRLRL=VPVYYac_`^TSJH--:-,-,--,-,-CSTS^aFQZA%4FZ4;dYPaZabajbjoVY[PjE*5)15+))!%)!(3666==>>>>ELEN',
    'LLNNL=66PYVYYaa`Z^T^H--,-:-,---,---HIIJZcTQ_?*0;??0EM?PPabZbYQQPQYQQQ;;1*++2)!++)+336=>>>>>ELENENNE>=7=6NPPRYYcd^TSH:8--,-H:,-,---@CH@C^YQQZFAA?1YA;?EM;PYaVPPQY[bPMZQ45O4!09))%)%+*6==>>>E>EEELE>=76==6NNNPVYcTTIH<:::---:J:---,::@C@<`ZYQFMMA;aMAE?M;EVabbaP',
    'MMPVZPM?41;+!#4+!15%++1=>=>>>>EEE>676=76=6NNNNPPYTO<@C@C:::--OZH:,-@:H:8<gQQFMAAFAM6;EMY>MV[[abYVPQQPA544+*+*&52%+2?**1>>>>>EE>=7676=6==7=NPNPNPPQJ@C:C:@::-<FRZZSHSHOI@CaaQFMMA??4EQM?YQEQVV[abj[MQM9;441+10+;+0+1E41=>>;>>==66666=7=7=6=PNPPPPPYYD8@:<:-9>==',
    '=;?MFQTTTTSYVQQMF?;1EQPQQPMNVVVY[bjnPYP9;;4+4+**4+4?;=;>>;>==6636767=7=6=6=6NNPPPPPVQI98<:8;6111161616?MQQQMPQVQMMA;;1;EE?V[PVV[YQY[QMQ?;4*&4;;11>6=;=;;==6666676=7=6=67=7==>EENNPPVV_O@:90/031611613166;EEPPPPaM;?;ENEEPPVPPPPVVVQQMMMO?11+11L46=4;=666636676',
    '76=66=7==6===3>=>>>>>EENM<4/3000001616646666=>?EEE>=>=ELNNNPNPPXPV[bbQ;1NbQMA1*6664=663636767666=67=76=67>=3(#667=6=363333331313633316666666666666666====>LENUPVVVVVbP40>PEE;=0666333636766=6=7=67=6==7==3/(7\6636376363333313313166363666666=6===6====>>>ELNN',
    'NNNPPPNE>===633633636667666=76=6=76=67===3//3XprXL6663676666636616663666636666666636663666=========766763667667666766766=7=6==7=6==7==63//7UR\\[toX>=663666636636363663666666666666766766736363763666766=7667666766676==6=6=7===7===3//3Km\XUU\XtotoXU>=676366',
    '66666666666666667667=6666=666=7==6=7===6==6=======6======7==7======63/37X\\\XULUX\ttttyxt\NL==66666666666667667666=666=7667=6=66=6==67====7==7==7===7===========76377U\m\\XXWLLEU\Nywyy|y|yyvwyywzyE!($/&$($($(/(((((((/0366=======>=>>>>?>?>??F?FFFFFAMMAPAAE',
    '?;610*///00030013136Ezttwwvwwvwvppt3 0$$(0)!#AC*$$(((//036363136664646;=4=;=;=;>??;FDDFDA?;MdZ2TIDI9MF4242+4+9IICC86EvwtttvtvtyzFC5+!##(/34A;2"4P1(.333630313/0013331331616;=46;?99A<99?99Fcnd4J]]JJZ@,I]JJH]]]]]HB<NzwtsvtwtzzRDJC<^9436;QI+0#!)4?;6/3/((/66&',
    '0/./00111*/0///*1ICDDJI^J^eeiillOI`iSOZOZZ2SHeCCHHJJH8Nywttttwzo*2;CII^JTfQAiD9<I2! 2<81.30#00 #(69DJ]]I<2<ID9?D^eJ^eeeieeee`fd^^TdSaFZDnd2sOAd5C:HH:8EyzwtwzzV2;F&5JeI2;_Q`iTJ,H9 #!2"5;I<2+;)1Fiei]H<82IeeeeiieJ^^^^@Je`^^JdOTdnnQznn<QsZwd*;:IT:HC-Ezywvzw;',
    '4A?F<)D`AMk_`luDC5CD$##29^J8]@";E^9<^^IQIIDI`^^eIIeTe``dZ9T`e``ZnnsTnwwns@wzsZOVEdnsF,]:E|zy~o&1A??F]DDIguF<gkD9,!%A<<++eeSD"!))D0 !D<cffff`^````AJffiiksZ^eS^inwxwssdS5Qnbzd@2zwwwwdASCN~y~b 0>??;FITiF55DF@Q<DJ^2%)@C<9SDJ2#+)%<F D`i^c````^``fT`efiiiiid^^f',
    'dnwnnwwZd5MsOsdZ)dwsssndO9[~~[ $/=AAD^^gulIi<5DDICZI%<<+%9JC<<)!%D!4^)9gfc``c`^_ff<D`J^^`f`^`S`dnd`dTZnslSwww|nSOdQsQVndZ0m~X $=??DDITll`_fuI<OD<D9%I8+)222<2I<+Dl5TulFcgcc`d`g`^fII^J^^`^^ddndZkddnZTswd54sdsO@<sZnnwssQQ~m $6^C8CI`ufIfDO`T`D^if2"TH559)2)"i',
    '@Te<%Culcgfdfgggf`D^^cfJ^e`ee`SuddwnZ`snzdZZMsO@:O"ssbwwnwwst#/6FD5<D^xxDIgTIIT`5"AZT@+^HI2%);Z`25JC2)<unlgITfkkggJT^g^Je`iffSZnwnwdZZwwZusdnsdH"@@dnOSsO?sZ1;EMT<8CTxu<9TI@F`Z^C"!%?4 *45$*)4`<<2HD2+2^8<^k`cg`lkkiZu^^eefinnnswSdxwwsdIwnOSsdS,@OsnS@"4ndOAM',
    'AMC8<IxuTTigTT`g``I@8" #!!1%0O9++!5HJ:"DuiJI)MxkcTpkslkgJ^fidddnxzdS8nsnnZdwdddsddSdOzwnS<A~snEAED8<IluppkTkl^OIJCC2)5)!!&%;A55)!%!55)))uuii,!xuinuuuukcJeiidSTnnkTSOjdkwsdsldnzznnsO@sZnOdOssAAEDITlupjITDDA88D<I@+9"%#!*%;S9D45")!)5"4TI^`8 wukuuxQ_xg`fficd',
    'ddTnsdwzsnsZTMbzwwnZdZS@@-,O5)VnEAAcF_xupug`fc`TOC<II2C@%+)+@*dTD;<D`@%%QiI5fu9!DuigIJ8Qu`^ifikkugdwzsndwdnjddvwasndsd`O-@5dZnznAMA;%?kxkduk`g`fu<`I8O^SH8)"<2<;%58,FeC%llS9)D<<JJJC:CCcz`^ffgigklnddwF5jwwwdswnszwzwpsZ-55OOsbwEM59FQAuu5gxFS<nleI8I_luI:H,"@',
    '))4!8@]`HOJ+28*%S^^II@8HCczf^e`ffgklZIndTZsnnsnnZSnasznsddS5Os"OdMAAAQTZjuxFYu^DI<I`<eInlnfSJ<,""2J5 %<eSi:!5eODC<I^C8:B8p~`J^e`gfnissuwswndZTss`ZOQsDdwsZw|sn@Ms5A9995DZFFQuwI<fIF^D^]<PxdCC5"2e9C]]+ )e<285DIcliui^H]CR~zkJ^``fgisS@swnwwTS@ZwTZdnd-;wwzwd@"',
    '4wdQ?M959<<FZaulI<fgdi^^J"!FDHC"%@JHHT5HY9`)IS82`n^TSlf8)_~~zgH]`fikldO9OzdknOgQZzddpsSVOd@@w@@"%@?~??<<TQ<Flc^STT^n`D<DC"5DD<C<")9CJ< !zxT)eCDO<I`TI^JDNzz~zgI^egdfsZidduwZnndnssswsundwdO8ZO@-OZ)s?9QQZdD<ISI<`ldD,DIIC"MugDI-"+)9SHI%Q`<-52H45I`T2H2"x~xwzk',
    'H`fiddnnddwnsgndZw`@swsdSS5@ddO@OOnZnsAAdaTY`DCeI^f`^glkgl@55cxO-"+%)C]]]5+DH<"5<%9<<+2IC<xzupxuJ^ii`ddussusnnd_ddS,;znZOSOnzdS,ZE|zzsEQ[YjFgIDi`IST^ig`^JC5_kTT")"5)"-HHD4JD"C)*%MT++DeCcxwppzpJefgngsud`ndTnncsTZSFzndZOS~snO<OdZzd1EPYVkgICSiID^IOlT`dI<<_u',
    'cT,))%)!"CO<`lH%5D!9M+%A+Dfuxzw~~uI^efkkps^dssdwwsws`ndnudSS2VwZO@-@;2s%MVVauldIDiSIeI5`ikTJIJ^dkk8"%2)%)<:5JiS,)`DT+ ?O2!)j~z~z~kJ^ffgklsnnwpswwndsdZSnzQZd"OzMZOO-O?wOMYPgldkc<J`I``@<_xJC<`f`guw<))OF2,<),5eH"<5  #;T_5%%pzxuwk`]`fgkn`ddun^SdjjsnTZswnlddn',
    'nZQO@ZZO5@PVVklkllTISI@I^TZ`JDI^SIH8MDFzufd<DH9!Di:D-!*)?zxggA2pxwzfJ^^ffkdTddud@^OswndsundwS<szndS"5ZO@Z9MQauldunI<DCT^TeA+25<<<<-2%!!~sg_k`eO!<eC5<D)?wzlklzj5j~z`IJe`ggkdcnunDdnwwcZnwadg@5@ssSd2nwdZnOFQQ`ZT``^JII^SJT2DDIFTTTJ<C9 mw_c`d<DFfIO"&I"?zzgfgp',
    'xwy~u`JJ^fgfkkpppsnnwwwnduzswdSO%Qw`S@ZwdM%nPYZ_cg^DS`^II^`i9?^leeSef:++<Vzc``9%!aiee5)22*xxk`kszz~zu`TIe``fggknkugZpsddszsnzsddSszsdOasnd2sPPacZ^`IDIOD^fi`2F2IiSfi`@"!F8A^O`O)1<S``I<5DYpdk`guzxw~pfIJ]``fggkksusnpnTZ_ssdszndMswynOZzwQwsQPFTFTui^II^S^iO"T',
    'F2<9Tli^-!!T)29IT++O<I``S"2lkcldklsaYppfICe^``fgglddduwsnnnwTZ<AuZ5wwddS,5s)[wPDFu^``^`IIf<J^<2)))%,5JieH5De5 )5O9)259iflI2)_dulkupQpjkeJC]^^`fgkd@`SpsTSuzsdn:9wdszsZSS%%sZMdADQIcnC^iO^D5ST<I4*2""%5H5DlJ^8)+5I9!FTTSC<JC8^uuuuwpYcpl`JI]^e^`fgkTSZpnSQAzspd',
    'OnZOwwwdjd@OsOS9MDQZliIOefiJ<DfIO2$ae:)!"52)i<!;>4^l)ailI^`JJ^`ukTcxsY_dgfJI]J^e`fginjpupddnwd@Q~wZQnZdwzdOzZMZ9PFFTg`I`^`iSDIfF85))?I5),,H%@+<0EFTlOFuSII`ffppgTDTpxaDDffICJ]^^^fcgkldwxnQnsTSMsnsn^O+wnd,ozn@DMYFD@F<T@OTTDOI958;)%25<5!5")!C58eJ`g`TAT`gdgw',
    'xuQIgpxnM,`iICJJ]^^ffgddO5wOFZddSn`Znnjd"sd^@9sMndEYZ9QD@ADDDD<<DZcT<2++,H"))5:<`<:<eI<@59ISTQ<_wxngnuxuu5<fJ8H]^^e`fi`SS%OYOQdpcsZTdwnSjzsZ@SZ%ZnAYF<<F<929O<<MTdTd92)!)D55)5@<@++2DHJ<!4T_DfTTdFIkuupuxkD^J,C]J]`e`f_d@"duZZkgggkdpnnD;znOauZ-dnAAAD5<<D59IZ',
    'D9DOun)))1!A@<5+8"!2%%5@e^2;Ti<TQck`D_xuuukluI]88HJ]^^efiiSTkfgf^JIITgn_dZ"nsODuZTkdAQFQ@59DO9<T@DdT_2)!%+>f8)"%"@2!4+5I9@DAIZTaTcDSTFcgnkckzgIC28H]]^J^^``e^IHICTJCCJ`ddd-dnTS`^^^IMQMOF9DO92DD<DQT"))MO*%ng@"!1<,Fgs55D2"9TITgusI<inTFIFIpzuCI:C:CHJJJHHICCC',
    'ICIf^IJII^^^TTIIJICICIEMM9In<<5D@AD9Oa59!MF4Az~I")5SHeD2I925DAAICOuk^<IuxkT_puxwkJ^85C:CCHCCCCJIJgusffTIJII^JJITRJ^T``>?MMD<5FZD<<@F_QZa! A`MxzD-<"9@]H"!H8Ji^+SI8DcTO<`uukpuuwuullgDCCJCCHJJJkdkwusfdigf`^^^cc`kgI^fI>>?MPZDd<9<<FpaZTM !*24xzIDe,"<:H-299Se^',
    '+`<<,9^`DAglnuuuuupgflfe^^eegkwQdnOguSTOMgITTF_upkgD<ID8=;>?Ea<aYYT5a~jajnN"+! 6MTc`@"2:S-:4!eie9`TT,5M9?A<gkpppuppl`^I^^eifkwzkOfOnicSSF?A9+FgccjkT^I<,=>=>EM9FnnQDswdjwxg9%+% Acdk^:":]O"!+i^59^cxc;fTF;QpppuppuppkIIJJJ^DIxccknS_Tid^O+?5ccgppuuD<<,866=;EA',
    '8AYaFATQTQ_wgQ% #aY_TQgi<,)!2+%])8]H8uuTeeiFYuupplpkplcFT<J<<D_lpcD<2+I^JJ54)RzupuwwuDC<CC6666EM25PaF9ZQOQQpkiO%%A1MTZikuT;<^^?<2HHH,TxiefJ<jxslppplppkxD!<+2CT_T_8,"<I:C:+%"jupppuux_<C:,3336MA1>EY@9QZFFgug`JJ,<Mjcif`Tuzx_Ill]CH:,<zcD<22]pwuplppkugl` 5<C8',
    'pwacIC-""::,,,_wpkpppppuccc_/3/3666=6E?MQYFDFsp^DJ"5Ixw`O<`upkIcTg`JH:"8xg")IeHHkupppkplk`ii92!MzxuII:-,-::%-Tupkpkkkjkppplp///3/366;=;MQQQOYaz`:^+"2uzgTIx~uil`D`eeH:-8xaADJ^CCIuplkpkpkffi`24uuwpD<<8-"-IRkukkgjgjggjgcgcc$.//333166=>MQMDajscIJ2"DwzpIIx~TJ',
    'lgQc^JCC,"lAgfCJICTkpkkkkkpigfffgTDcwxuulggkplggcjcgcccccccccc$$..///33316?MMAYbbJJe8,jxzwT_uzICDTgjuT:8-<l+ju^I^c_gkkgkkkl<Di^`_DIRfpkkjgggcccgcccccccc_^T`cc0#$$(/30/333;EAAQbaI^I"_wwuwwg_xc,"9_kwwc^ukcTkwuupppkkggggngDcufTAID5I^Pccgcccccc`c`c`c^T^^`^``',
    'a*#$>*$$(./36>AEMQaIH8<wuppuuwgiA2DRTT`kkpulplplppkkkggggggfg`kufJR<<I5DDcgcccc`_`_`_`c`^^^`^^^Twb&61#$$.///36?EAAYfJ<ULNVYjulpi_gxulg`d_fkkkgggggggggggdggfcggkk`f82FIDRkcc`c`_```_``^Z``^^^TOAowo2##.$$(.//33=?>?E1$3K>VjkJJIeJII_^^ckgkgggngggfgggdggcfcc`c',
    'gjkk`:))95Aggc`_`_`_^`^Z^^^^TFA;?Eotb&1$#$$$$$.((///$$#$(363LVNQRRRDC^DCJ`kdfgg`^^J^``fcf`fc`c`ccgkpl`:!255?ic`^Z`^^^^^^^JIA;;?EMPot[NwE&$$$$$#$$$$$$.(.((($##$.3KPagfJC-C`icdfHHJJS````c````c```ccgplJ"298D^`_^^^^^^SJOA;=4>MNNE6oosttwY1#$$$$$$$$$$$$($($$$$',
    '$$$#$.>NYacTITf`f^^``f````````_`^_`c`gglkc_FRDD`^`^]SID9416;ENPE=0((oooooowo?&$$$$$$$$$$$$$$$$$$$$$$$$$$(.=VkTeeeeee^^`^``^`^^`^^^^^```cgilki`e^SCD9;101=>EN>=0/(///ooooooosv[1$$$$$$$.$$$$$$$.$$$$$$$$$$$##(1;<IHS]]e]e]eeeee^e^^^S^^^^^STTIIA541006=>E>>60/(',
    '(/////oopoooooossN*$$.$$$$$$.$$$$$$.$.$$$$$$$$$###$$/+4259@<<DCDHHJHHCC<<8421+0*/066=>>=63//(((///////ooonooojootwb>&#$$$$$$$$$$$$$$$$$.$$$$$$$$$$$$$$$$$#$$#$$$/04214+***//3366=6=630(((((((/(///////ooooooooooootwb;$$$$.$$$$$$$$.$$$$$.$.$$$$$$$$$$$.$..(./',
    './././//333333333//(($((((/(/(/(//////3/ooooonoooooooots[;($$$$$$.$$$$$.$.$$$$.$.$.$$$$.#$$$$$($((((((((((((($$$$$($(((((/(/(/(/(//////3oponooooooonoooovwb;3($.$$$$.$$$$$.$.$$($($$.$.$$.$$$($$$$$$$$$($($(((((((((((((/(/(///3//////3/m\mrrUUXUm\U3\\mm\t\\L',
    '33636666=66666=666333333333666366**6=+5D<)"<CITN3333///./.((($($(Lttm\XX\\mmmr\X=LUU=6\oU\ro\6#(6663666666===3366===>ENNPPVPNPP?555E4%)2`k<:FTR`Q6333.3//.(.(.$.$#$LtrXXX\mmrm\XLU>>L\rrrrU=(/33666336676>=c`cENVPFcYVYVVVPNP_2"8HJ9+52!2u~j_kk_TQ=313.3/3.(.$',
    '.$$.##(\t\X\mmm\\\\\\rrmrym=36>=3766663671PF59Ifiu5,]eRUPPPPNEPD),<HIIDOA5D8w~xuzkFDaP^A3/.//.(.$.$$.###=omXm\X\W\X\\X\vmK0========6333K1J<,:<9ii28eJ`gPVPNNN>k9%,8HITTTDOQIFyzxAilIFlk^M>6././..$.$$.$$#(\rmm\\L7\X\\mL/6>=>=>=6==7=Q_4A<"<COIlF8eJSe_15PNL>_',
    'u5)"-CCTOO<FIZ_owA!<kiTIlgYVP>/././...$.$$$#$Xm\m=\U\\oU3/=>======76=E__;2I!<@IFcOCe^``_92%I_>Pll+%,8@CZTD<OFQuyV++2fT^TTkYPPVN7/..(.(.$.$.$#$mmm\Xmtm7/========76=LPAi?2e""IDQ``I^`dkz_M)%:eYkxu""@HC:kkg_FFQwtM52"TcIccFNPNPFA=3..(..$.$$$.#\m\mrrU/6===7==7',
    '6K65FYT`T8iD 9<<dcI^S`kzxQA+%H^fzxp),HHH<gukljFawbAA;2TljkkV>EN?<I>76..(..$..$$$m\mrmK/=======63L>+i`D^D8i^%2@DZkI^J^cszsTM*)H^^wzp)":OSJ@IJ_cpatYDD?,QxupuajbD2DRE>763.(...$..$m\r\33>==7==676PE)Jei`D<fi,22<Fc`^IT`pwkaQO0)HS^u~a",-8::TfO:<czvbDOA28zxpxpg_',
    'C8<EEE=333././...$mrX/======67=LVE)^e`_uc`iI"9)@Zkd^I^nwcMQZY1)@^^uzD":88<-pxupgOTwoA@M5"uxpwucTR8AEEE>=733./..(.(tL/==K==76=>?FA+^i`^fui`i+2%2QZpwcdppwpnY_Z%!<J^uo5,8,8:<xugpwwZD-SM<?2Dxgal`TD8_N>EE>=3733./.(.L/K======?;<TF+J^^^guf_kO)4%@d_nzwbVZsupdFF*',
    ')C^`xt2,8-8@8xpjjuptw:-d?A,5zccu`^DDJ^?>;>663373/..(3>=>==71<``lf&De^^kuk``u92%"DZajz[MdddppjZF)"<S`xz82828:<xupkpnssZ:@FA5,xu``gfJ`DCTNEPN>=3373./.>=K=76=69ilk&ReJgck`gius"5!5OQjws>OnddswcjZ4%9J`wwD,5,8:<wpnjaMswoZ:OFD,gk^ZIIgpFaj_RRa_Y[N=../.===6===L4k',
    'n5Ai_lp_ui`nzM"+)@FnwsXMZnnszzsja+%@J`x|M88888<zsnsnZss|sHSQF-TgZTIIobbRA?AN=6/=P_b7#.==7=7>LU>Y<Rlgux_Flkuwz+"%,@jsswNOdsssu~zwD))@I`w|M288I:<wwwwwssntn:nF9,InTTcbajjYFRFFEN=03=>pN#===6=K>LL;kicpkaMTTinza,2),QwnswnonswsO_dzM))<S`x~P28JH-8zwswbbntn@@sQA"',
    'Iu_j[Pcabb_R__R?>>6=3(Xb=77=761=UNYiklpV;IMikz;"),2ZsbnzyswywwZHSdM%"-J`x~R22G<5-wwsznVnvn,dwd<,C~xbYkajjja_TT_EN6=37.$E==676=M3$NLPbaXP+A<kug")),5dwswwO@nzzsd@gsM%"5S`x~N2"I8,-uzwzsbwwZ"dwnQ,C~oVcaYPabbja__gA6L=63.(77636EEE&3NLL>VE2;<lu2"!),@wzwn@:HSysv',
    'zdnwZ)),S`x~P22:8,,uzxzzZ@HO-dnbD-8pbjjpupajjpkjjR_>==773.=7.;E?EAE(#>NLX??+9iT))%,@ZzsSCSdnwwwwaZswZ))"Hfx~R528<,-pzwpD-@ddHwssQ8CojjppppxuukpkkkkRN>676.7(6E?EEEM>$(NPN48*D`2"!"<SJSCCn~zzwssz@@swA%",Iiw~V22:C"<k~z,@snsZZZnnQ,ItaupuuuluuukkkggggL67=3/=E?',
    'EE@LEOL$$Nc9^*<Q%%)-5Z`Snz~ywwwyw|wCSw;!,@Hfz~R)88JC`z~O"-ZZd@OO?dZDYopxxuupkppupkkjkc_X=>L=6A?EOLEOPO=/##jii%<9"!,@8alHInswzwtwwz|dSc%%"@Jfx~V)8CJ^@zt"HZZZZOddZZbdZbuxxuukkkhbkukkkkkRL6>L??OLEO$NO30;=#0xT 9,)%-@<ZzwSJHHntswwz~zs+!2%-Siz~Y28CJ88x@,@ZOZ@O',
    'nnZndOPjxxxuuukkgkhXRkpkkkRX>6P>=00Z>06*;O@(#PY!2+!"<<MazzznOHOztww|~wQ&%"%-^`x~a+-,J5@u5-ddZZZswsndnbnbxxuuxxbggkkR[pkkkjpcXR1**4@@ZN14@OO.(/?)2%)-9@QnzswnHJHdzwwzzsT+$")-Sfx~b+2"]8Hn"--Ssns|sdZZZnobxxxtxxukkhk_pupkkRobcE$(14@O>@3@=@U*3$>5)%:@9@Fszsvwdf',
    'd:HsswznO1!)"@Jiw~j+,8]2JO",,-@ywysZZnO@ZoxzxpxxkkkpkjRpukk__p_A0&4@K@6;@>@OO/=/&2!"@59DYw~zwwz~zH:StnznM+#),H^ix~p))CJ)Sn,@OH-d|wynd;OZOtvxxuxuppkkkkppkpkkkpjD*034@O@KOOOZO3;@0)),<<@Znwwwwwwz~sHSznwsM%$%"@]gz~j+"]H"edXOZnS:s~ssO1Od@jtxxxxpulplkpkkkgpggp',
    'kDP416@L@@OOUZO@K4+)%5<9Ogsznssvwzz~g:nwws;+*)):Siz~a""C85eZ?OOnn:-wyZO@@Z8TvpxzuppulpkkppkkplLljFOZO3;Z@KOOZZOO="+!,@9@Qswwwwwwzwz~sHHzzd?+%)"@eiz~_))CD,SSOOOS@,-:nwZOZO8IzmuxxulpukkplplR_uRp_ANP634O@@\ZOZZO15))-9@ATswwnwzwwyw~wH:wwZ;+$)":eiz~R82HI)HddO',
    'Zdd:H@,@nZdOCI~vbxxuuulpkplpkRjkkpR?OON;6OZU@OLZZK"4%,@9@Aawwwnvwwwws|~ndzwO)&)*"@]i~~RD88J"HdwZ@@nssd,-@ZZcCIu~v[uxululkpullRjcRucY0Nd@33=@KOOdZ15""-@9AOawwsszwywwzwnn~~nM1!")"S]l~~RC2CJ%:^nZZ@Zy|Z,:-OwZCIpzzx\juulukulkkpbpX_mp10OL./@=@@Zn@+9)-@9@AQszsn',
    'ywsw|~w@H:n~TO1&+",Sel~~c2)H]!-^nnd@Odn,,@-:sS:Iuzzzztmbpbuulpkpgbjmp9/*4O/1;OL@ZZ/@)":5@<DdswswwwywndwHSSgwY91*)):]el~~c)"CC#:HinUZOZnn--:-Sd8-uzzzzzxtmbjppj[Rrpokh9?51@O@6@dZOK"5)-@5<AFnwswwwwws@HS:n~znYA0%$):eeu~~g)"CH2+CSs3.ZZZndS@@Zd8-lzluluxzxxopoX',
    'R\jotp_8@@@;OO=3OnZ+5)"-@<AOFjssww|wyzOH:OwzznQA*&!)HSiu~~c)"8H5"H^dXO@OZnydZdZd:8lzuluuuzzxxxpppkppjk_895;OZZ@@UZ@+@)-@-@DAQjzwsswzwwssswssznQ?**!):eix~~g)",H<,IOOE=@@OOnnZndc<-lzxzz~~xpgckkkgkpk_R_C@O@@@ZZZOL45")@-AMDFawwwyswywss|zwsszsZM*%%"H]iz~~g",8',
    'C:5COdE1OO@Omsnnn_8,u~z~zxkckgcklckkgRpukR9O@=@UZZ@@+@!%:@<QQQawwzzz~|yswwzwsnwsdM&&$)H]i~~~g),-8C8HSZ@Zd@OZZnsdbd--lxxkf^Jclkggckulkpuuug;*/OOOZKZK"5!,@<FFQZjpw~wAAdsy||zzwdbsZ?*%!"Hexwryc%":C<-J^dddSSdOZ||nZT,8ixggkkuxxxkklxxxxxxlk_;@1OdZ@OZ1")!5<<OQQY',
    'osz~~""-IzzzwzwbnsZ9*&!"]i5",J]8"-,-<I^nSO@@SZd|wd_T88^xxuuluxullkcglkkkl_pV?>On@=@W6*)%):<MIQYjsww|~Y:J]w|wywwzwnZ?&%!,e<+]ee^lJC85CCSJddS@ZZSxwQDTC-^xlkkklklllf^f^^RDCcm>?OZ;>OL31")%"@DDQYYpwyzzzw8C:`~sz|wysdF;)&#,eC]]]JJleeD-8C^HgOOOnT_xwYIQC-Rxuullgc',
    'cc_`^^`^JDDaN1;=3076.$;%)%8<9FQaawwzzzwuJH]J~~z|wwsZD4*%%:eiHH]eeuJ^<2CCJCOPZdlIJuxYFII,DXVbpklkkcT_f`^^^^_V616=(0$3(05%)"@<DQ_dwzukkgck_CJek|~~zwnOM;*%):elGeeell8D<,C:CCCzxlgFRlz_FTC,MNEEEPajkkkjkjca__V=46*0($$$(Z1))5C<AQckgkc`gccugIH^^_cszwdFM@1!%HikJe',
    'llxl"585C8C:<xlkfDJfzYIF<,kkaE>>EENPPPPPVPVP>146>3(##/;M+!"<<<DQc```gggpux~fCC^gT^nuZFMM+#"HlRiullxc",:8C8HC8xllf?RhxQDD8,llxR>ENEEEEENENNN=1461UUNNNV!Y;!,CD9Fg`gkglpuuuz~jBIHggkklZFD9*!,]lllllxxJ,,8,8:C:8xllhRCcuQ<C<8xiifiFEEEEEEEEEE646146=NNUUE4_T)-I<9',
    'Q`lkukuuxz~zz|ICCfxukkFD@;!!:elulkfxu88"-8:CHC8xulghcuxE<^CRxii``eR>EEE>ENE41641613>UNN9A2l<,C9AQggkuxuk^kxzz~p:JJxxudT9T4#%H]ulkki~u,I,"-:CJ:Dzxxullx|F<J,ll`IJT^eMEEEEN>1644611133>P>C95ii58<DTnuxzucc_Tkppvp:CCkzkaTOA)!"]ezlckkzp8G-"8CCHCIpgkgRDxz_-<<xif',
    '88`ifgEEEE;114611613.33LAJ48iiI8DIQckul_^^QTIFcxzCCJfjncZQ4)#,Hizxxxx~i,C8,8ICH<-cTc,2C|zuDclx`CCCIp[VNE>614644161303../?8+JheL6I``fgkf_FII_gpx|~R:J^gc_QI+#!:]xzlpkxzk8G8,H^<CC8f`I88u~xxxxxxICC]IYVN>;11464616100/3/3(428]eV776LPV__9DIgxuxxxxxu-CJinT_94 ,H',
    'f~xggfuzxJC8C^8,CHCk^C8^|xzxuulC8]DRRPN;614641111313//.3./+2]]l=677=K>P_^klxpDT^gIk~JJJfkYQ)%!:]x~u`gdlzx`JC5CC5HJC`ICCxzxxxxiC8^cc[VE114464161600//( /.//1ARRcVNNLNNNVa[bpTDI8_g85RlkfkfF?!!-Guzxu``^k~xcICC8^8JHIfCCkzxzzxfCCJpj[M=414641161130//$ >/./.($$/',
    '=NVYVPNUVXRFgcTglxuD88<^u~uA) )BuzxzgI^Tf~zh88CC^ICJJJCfxxxxxiC8CgbN>411646161130//(# Xz/./.(...(.6>>Ch_VMA<DFRkxxuD58888C_F4!:u~xuxkJSIJxzxcDC8^DCJJC`zxuzxiJCJkuF;116446111300/($ 0tyt3./.$((.(../1:IefflcR<IRTcM;898C8-,:CJl~zxuu^CIIIxxuxlR^RCCIJgxxlxxfJ8',
    'JuxieJR404141130//$  Nyvot#..(.(.$($..08)5]^flxg_^FAF2+888,8HJ]JixxxluT8D8Cgxuluppa_luzxuxxi_J<^x|ueI8CuM161300/(# 3o|ttotL##.$.$.$.$((2!8CJ^`iukglf^D52"88-JCIH_kzxllxTII8^li_TA>;?cx~aflFAIC_x~ulJ8CCRE4611/($ $Vzvtorotv\$ $.$$.$.$(4"8]J^JC__ULagJJD2"2":C',
    'III`cl`cllTTgucIII:<CJ^czpDR5RRRp|xxiIDDM>46413(  >vytotrotomrr=##$.$.$$$$18CIJIIDD^N(.R_eI8)!8CCCC8IeI`kzwzwyuglf^^]^`fgjDRIRVazzkYMAEMM=4646! 6o|ttotrototm\mv\/##.$.$.$$099<288<<JD6#$=Re8)-CC8TglJ<Ckwtobb[aR28589888+DCDD?RL==;=?;6=10/# 3bzvotrototroo\m',
    'm\rvX(#$$.$.$$$$;C8C2,8CIM(##=^JCJcjul]C<C_PE>>;=?I2,22"88)!"::++II*06;660($# 6[zytrtotrtoroto\\\m\mvr=/$$$$.$.$$4888C8828_3$#$;FRaVTD8C8IM?;;=;=ERC88J8D8ADhJ8C88hI$011($#!=ozytortotoototorom\\m\mmrPPU.($$.$.$$18:C:288DM=/$#$3>>8-C8CR?>>;;=;=;>DRMRMRRYYR',
    'RRRF_l;/0/&*Nvzytrotootrotrorotozzzzsnn@@SOH-@O@#$($($$ NdO@?ZM$$((///033663666==>0=>6==>=>==66633333136131313131310/6Xtytooootozwwwwwn-@SdZ@@,@*$$((/3PzOOd@ddON(/3366666=1E+3>=E=*=;6>>?>?;>????=;66333336313131031*$(>mvtomoozwwwwwwwZZnnSS@-1$/6??Nwsnn@-n',
    'SOZ33$631333>A4+*==>N;+;*+46>>;>;>EEAEEE?>4630031313101010%$=mvtmbzwwwwwsssdOdnHSO"0;E?EM|wssS@dO-@@O*/3336;AA++4>)4VQ4%+;5%1+4>>??;?EAEMEME?=61030131031111&%=mvbwwzzwwdOnnOHSdS-"EA?EMVswssdOd@@@-@@3=62*;?A9;A;4)1M4+;Z1!+))EE?<,;EE?ENEEMEME=6300310011111',
    '&&>twwwz|nOSdHSSdS--@ZEPO[[swsnZd@@d@-@O;1;< +AAO;12;2+AOMMQ+)&2+4DC:-2EO5E?5ENAEEMA>;300003033161&/zwww|w@ZO-9SS@SS@ZNNNVZmbssdsdd@@@dZ,++&4;;4M;4??MZZadYM24+*4)CSH-2QH89I82ANEEEEEEA=1///022+1141wzwwwsSZ@ZZSS@SSO?ndZZnonsnndwnSO@@Z@"-4OO;AA5;?@QA;QYA4+4',
    '49F&)2H,;`OS^H-5EMENEEE?;94558C8:,)116wwzwnSZd:SsdS---OOmdtswzsndndsssd@Zd@@@%0;4?4+4?QO?+)+4??514<+%9S<QSIIH@55NEEEEME?RJTIJJC:8,)111zwzsnwdS--dndS@@-@?sZb|nndnssywssOwnO]O*12?@?4+AM*)+14AAZQ?MT&!+49_S`SC<59?EEMEE>Rccc_cT_cII^JCJzzwwwwwS@-@@ddSS@-4O|@dn',
    'ddnsws|sZOsssZFFDMQQOQOO?!%%%?ZMQPAQ;+*&*4T`SC98H@58>EEEQgccggg`T^c^C8c`wzswwsnS@-@@@@@SS@@)ZnOndnsssrssdZyzw9%ZZZZYZQYVZ?+*)44???A9);A 1+?`@@C@dSJ@<DEEccccggck`_`J8FlTzzwzsssS,ZsnS@,@,SS@,@@Odnsmmd|wZ5MnOA2?M??FFFQQFQ4!)&!&@9;@09F%!&)A95DQ<feS^SFYk^cfgf',
    'cfgfc^9ck^zyzztssO-Oddd@@S@OOS@@--OnmZXZmnOOMOZdMOMAAMMQQQMOQ)!*1%19+?50;+++;<A;595Qdiffdig_cccdcfc`g8Dlg^zwzwwnn@--@ZySddSO@-@@@S@OXOXV[dZZVQadQQFFFFOPZQPMQF)*+))&19?@?;;+45OO<HO<Adddinc`_`c`gcgi`I_ggfwzywwnnO,@@ZsssnOS@@S--OOLOLOZ[ZZYOPQQFQMFPOMQYZPMQd',
    '9)%&)$++1@;;?4;AOIAOD9;T`guld`_`cgfgfnfTgfg^wzzswtnnOOsnnsnZ@dddn@@@LENNOPddTMQQQZQQOMFPFQQQQZYQ9;4?* 24&?;@A@AQQ?444?TTZlslcgd`c`cfdfccgg`gzww|sywnnsdnnynS@dnZdS@@@OLNOOOZZZYOaZZQPOMOPQPFPY_;MM4O914+)AO???MZA?;?Zgd^ddplsg_^cggkfcggggcf~|wzwnnd||ssnysnnd',
    'S@@S@@@?OUOZZFMYZaZYnYQMMFQFOQZYF;sA?FM94+%?MOE@PA;A94*9TZipuul`_c`cdfccfg`gggwsw|nswsw|||s|yn|sS@SddO@NNPVdusQQjQQQQFM??MQQM>A??;4?FA*;;1%5*4APM?A@1++9S`swuun`c`dc`gggg`gkigzwnsnw~~|~|y||wZnnsZ@S@@ONNNZZscnd@ZdnZQMM?1MQEM4!+MMMO?*;4+)+&*OE@OQA9@-D`ngnuu',
    'lcc`cccikfT`nkggzwwww||~~||z|swZ@dZS@@@dSONOZQQddSHnsddZQQ?04MMZ;#&OQOM4?A4;*$&;PMAZIA9D@Tusuwusi_`dc`cd`gdIJ`^Tzz~znns|~~~~znswndnZO@SndNZnZdndSSH@nssZQQM;1MZF+#0MZPM!;M;?+%1OOEPZFA4*Tsunkwuln`gkcgffgig^Tc^Iv|VOZA99Zow~~znnnZsZnnsmOXdssnddSSH:nwsZQZQA??',
    'FM?04OYA*&MM6O+&;PZA4AIMAAlS^TZTnuigc`c`_c`c`_`gcTZ<)!!)25?OOdnssdOOSdddSSSSSSddddSSSnnOPQAFQMM;;AM9AQM4#?ZA;Z++MAQAD??OgZfZ`ZT^dlf``ccd`gfc```d``MMOZOdnsdOSSSSdddSSOSSSSSOO@@@SSSSzdO4!144AZM;4?MMQMA+*MQMMF)>ZAM@TM;_dTT_Okdkwgd^c`kkf`cfd`c`c`ssswssnndSdd',
    'dddddddSSSSdSSSSSS@@@S@OdQ11?11OMA4?OMMMA?MOPAA?+*ZZPYZaZcTYQspwluukkfd```cfdggcT_``snnnsnsssdnssnnsnnnnnnndnddddSSSSS@@ZZA?;;+MA?1>ZVMMMAEMAMOA5%>TMnacjYanwppkwslkfg`_gc`g``gkfc`cnwwwzzwwwzwswsssssssssswswsswssndSSnZMM?9???414?MOVQONA?;;AM<1Q4?YYQPFnppp',
    'wngunf``gc`g`g`c^clg`cwZnsndddddddddddddnnsswwwsw|~zwsnSnzMAOAMAO;01?1)&)4POM;41?;;+;???QPFMQkdnussxingc```dgg`cTTc`_`Z@SSSSdZOSSSSddnnswsssnnswdt~wsnSSsn@MMMMOMM;1+1+*&#*?O?+09;1;AA;1QQQPMQYTnuzzlig`T_c`^c``cg`_`gdSSOOOdZ@SdnsssssndnnZnsOyyssnndSsdQPAMO',
    'MMMM@?41++)#*)1;+01@14OA?4EQQQVFMQcz~xng^cdfcgc`c^cITTgcOndddjspZnnnddndSdnssz~dAnzwnnnS=QPYQMQMMMAAMA;41+&+1)++4"1O01QMO;;YQQYYajsxzwicdlgc`fd`c`cTIc^_,ZswwsndSSSSSSSdnnnsswndnsnnnssw?bZPQaZVAMQMAMO?;*44)0)++&4@0;OaQ??YMYYYnujnzul`gk^cc`cfcd`Igg`csnsdd@',
    '@SZddddsddsndSddddddsw|wz~wswwwznaPMOPFMMM?;A;1100+11+*+EQM9?ZQQYFVzpjYnk`c_c_`cc`cfc`ccggZ9dnssswzzddndZSZdO@Zdnswz~~zwwswwwwzzwQdYYQQPMOEAM;;41?O;&1+*AOA4+PYQQaQowjasld`c^_^`Tc`c`c`_`g@@nndddZZZ@OSOOZZnnZsswwzwwssnswzwwsnbZPZaaZMMMMMM@E944ON;44+&?;41&A',
    'ZYszQjosjuugcc`dk_`cc`cgck`g@OO@@@@@@@SSOSdnnwnnswwwsnsssws[VwwPAAMOPOPFOP?AOMMA?;>OM;;;+&244)%?aYjsQjbstsu`cTgpcc`df_`ckg_`@O@H@OOHOddOnndddddsswsndnsw~s94;EZMAMOPMMFMMFMMMMMM?O=AM???4++5+0;;AQQFYjjjouk``ccg`c`__`Z`c^TTSSSSdSdnssn@Sdddnsw~wndnsw|zzRFQ?1',
    'AQOMMMMAMAMMOMMOM?MO1EOEOM@40+&4OM9nzYjnnpmskdc`g`d_^c`c`c`c`TsswwsdSSndddSnssuulilnnnuz~zwp]]A41AQPOMFMMMMMMMA;??ON;;OMMPM?+0&)4?YYpsspjsspuf`Z`_^c_gg_gggcg`SOdSO@-SOdnslf]J]]iiieixxxlxzeBGH00;MOPMMOMOMMMMA?4?MM??EQMMO?44+*!Pz_Zpuskuswlc_`_ck^c`n``gn^^c',
    '9@SSSSndSe]GBBH]eieeh]]xlllxlBBGO++*;FMAFMMFMOMOMA????M?EOPAMAM9)*;aungunaslsxnigccTc_`c`__`^_c`@OsSwwfGHGGH]]h]]]]]GG]lllliGBee<;%&4MMMMMMMMFMFFOE?;44???FFMM@;*ZdQwkdjnaYnuwlggTck_^_`c`cTc`_`ozf^]G]G]]GGGGGGGGGGG]hillhGG]iTD5#??;OMOFMOMQQQQPO?44+4?4>OPM',
    'M4OdfduslFjsgasuud`_`n_^dcc_d`cg`T]GGBGBBBBGBGBBBGBGB]JhellhGGi^"ZxQA1&&PQFMMQQQOMAAMA;41*4;1MZF<44D<Alddadunajwuk^__^cccc```c`_^_GBBBBBBCBBBBGBCGBCGG]lllhGexz-%u~wl@**MOOZEQQQMA;14;;;400?AZQM?+;O1;unFcnupYpwuk`_^cc`_`_c_gc^c^hBBBBBBBBBCBCBGBGGJfllh]]ixz',
    'x,+wx~nZQ;?adZnZQQM?4*%++14+4ZZQMMD454 adDAFaQAQpdun`___`cc`c`^kgTT^iBBBBBGCGGGBGGGJhlllhh]ilwwuzcdwxzwsnjsdddssQO?0)*#$+*4@ZVAdF12115)MQMaxskjQnjwuf^_`_`_``c_c`^^ThBBGGhh5DCIJIJf^ghhhiixxvutuzsuwzwwwwwnswswbZV4+&%$)1;?VO?1AT;!&#9;A^`ZaszuPpwuwg`__`Z^c_^',
    '^cTT^^]GGhhhJIOOA????OZdZddyzzzzwsdMnwwwwwzwzzsnnbsj+%!**0?OZOEOM14;1*%49++dcFFQFnuwsukd^_`__`_`TT^T`^e]BGGG]]]eSSO@OOZPZdZQZnwsndObw|zzzwZsoZbosy~M +*!%;ZQNMPFQM+*2A5*4<<u~uQPpnQQanlg`_T```c`c`TJTIkli]GGGBB]xxwssnnnwzwwsswssnnn||~zsndZssnnswznrzQ#&OVMAM',
    'A4;AZ+%nT+2OTapnQQ_MFQcpnkc`ckc`_TTTIDDIMclxlllSIgwobpwwwswssswzwz~~|||zwsZsswssssdZnssws4EZPONOM1%0zu;9M4*;nn_ZFMdFMQjboukgckcTIRIRIIIIMERcudZQZZQZZZZZZZZZoZdsdo~z~wnssnnnswsswsnZdnZOZ[QQZnsnZ5&!aunSA+?91QMMMAgs_ZjbboukgTTRIIIIIRA4EMERFZZZZZZddnnnnnonsn',
    'ssdZ~~zsnnssyzssswswnZnUZOZd[nsnsddZ@MA@DTO1TZT_QFQF9Qn_ab[booppgca_aR>6//EMMMRZddbdoooonostssssssns|wndssww|nnsswwsss[PE6=OwwnsnndSOSdO)6?;DdADD;ZgMMca[V[[[bbootwtN3//00=>>>ELL7K\vz|ww|sw|~||~|||znsvwzywwnnnsnssssnU/U0PysssnnSO4@OSAOF?;*&Dd1EYPVPPVVVVY[',
    '[[jbN3//000/(((($$####.Uswsnsnnssw||~~|~||zwsvvsZnnnsswsnL=ZOd|wsssndO)2@@OZO;+1AdI9;NPNPPPPVVVVaaN6(/////0/$$$$$$$($$##/Uv|wssnssssswww|||yystvZdnnsswssnZL@r|wnnssSO54"@OD@41`S^:9N??NNNPNPPYVE3((0/0/3/0/$$$$$($($(((##/UtwywsswwssswwwzzzwtsQZnnsssnsnZXZs',
    '|snnnsS@@?25OOD@9YZH@?PM4>NNNQVP>//(/////0///0$$($($((((((./((=VnvwzwzwzwwwzwwwvotZZdddndZd>7=Z|wndnnnSAO@5"@9dZDjY;<5>EENPPPE=/(//////0///0//$$$($($((((((/3036EP[[[mnvsywyw|wsotdZddnnsdnVOXZyznZdddZOO@+5;4@AQQ1;@2>ENME=1/(/////////3///00$$$$($(((((.(//3',
    '36=?ENVVXVXVV[[nmbmoodZSOansmdsZdysnbdaZSZO@5@5415;2!1>?E>=3/(//////////////0/3(>$$$$(($((((///3066>>?ENPVZ[[[[[[[bbonOOOsZns[ZOnywbdbdddSS@@@@++46=;>=60/(/////////////0//03/$ ~[1$$$$((((((.//336=>>?>?EENVZ[[bbnbotnZOsZbnZZnvwsobsw^SZSS@4;?;4063//(//////',
    '////////////3/$#(Xy~yP0$$$(((.(////316==>>>>E>E>ENMVX[botwoZOdnortvsrwwwwS@S@5003/3./(////////////////////3/$#$Urmvwy~vN0$$$((((///3036===>>>>?E>E>>?>EENXVVS9[mm[mmbbnnnO@+(((/(.*///////////////////////$#$Lor[\vvvvz~tP0$$((((///33166=4==>=>>>?>>===>==K?5',
    '4K>>>=>==7/($((///////////(///////////////##$Lrrm\\[vvvvvvz~vV1$$((((///33666=6===;====663333336====6633.((.(/(/(/(/(/(/.//////////.///$##/UtrmX\[\Xvvvvvvvvz|z[=/((((//3016361666666633/.////3.3/3./.(((.///(/(./(//(//(//(/(/(////($#$6\tr\[\\\[\\vvvvvyvvvv',
    'y~|tP63//(////30/3133330//(((..(/((.((((.//((((.//(/(/(/(//(/(/////((($3Utvr\m\m\[\\[\jjnjnjnjnjnjnpjnjpnjjjjjjjbjojbopstswptob[UNL>==6=6666666=6=>>LLP[bbb[bb[V[V[VVEP[Y[Y[VYYVFF[YQVnjjnppjpjnjjjnpjonjojjbbbjosswspb[N>6/&##                      ##&/6=E[[',
    'bbbbYVPX[[Y[VYZVVZ[QZVVQjnjjnjnbnojnojonpojjnbnsswsjV>6/#     #####$$$$$$$$$$$$!$$!$#$##       #$1=NV[mnjb[VZ[[YV[a[VVQVopjonojnjjnojpnonjnpswsjP=*#   ##$$&$$$!$$!$!$!$!!$!#!#$!#$!$!#!$$$!$$#     #$1=NX[bbYVZ[Z[ZVZVVnononojonojonojppwspV=(#  ##$&$&$%$$%$',
    '$$##$!$$!$$$!#$!$!#$!#!$$$!$!#!$!$$$$!     #1EVbsoa[VY[VY[jnppononjonjpswwbN3$  #$$&$&$$&$$$&$$$!$#&###!$$!$#$!###!####!#!###$##$!!!$#$$$$!#   &6NbnbZYZ[aponononojppwwoE0# ##$($$$$&$&($&&$$!$!$#2G5&#(**000*/0*0/01000*(&$!!#!$#$#%$%!$%$$%$#   !6Ponbbbnpop',
    'pnopwwsP0# #$($&($&&$&$($&$$$%((&((;]-:C8*(*0*00*00011144611111610*&&$!$!$$!$!$!&$&$#  *Losjopnonpwwa=$ #$(($&($&$($($$&$$&(*3000/(]G,,8B82&$+*/*/*0*00/0011146;4=;41110&&&$!(%$!$%$&&&# !>bpspswwV0##$(((&($&$($($$$&((&//01411160AhJB,8B888A#&(&($&$+2&*0011',
    '1111464=4=4610*&$$$&$&%(&&&$ &spwwV/ #$/*&$$$(&($($$$&$((((*0611164;AF]]e]8BCCh82&$08C2!8h4#&*0000111114646446;10*&&$&&&&&&&&$wzb0##((/&!++1%$$$$$$($($$$$$(0001+01;CCCGHhleID_CBh9CBCGCIii<0&&*000011111114646;446+*&$%$&$&&&w= #(((*&!!2421&$$($($$$$#&+0141',
    '?l^<6?<8J]]ll]DD888CC8h::BJ^h`h<*$&*00001011111111614=;411100**&(#01100!!!$+41242$$$$$$$(;]GHJ]TfxxxfRFCJ]lxJ<^EhhCCC:hCB8Ch_JIGJD+$&***/42010011*4>461111011114&0161&%%&!*4511+1++#$$(14;^Te]JeellxxuliJ]HC^hghflx]CGi]:8Il^]CCJ]h8*$*28:"&(220*EE6114161101*',
    '*016=4&!%&%&)44421244*$$((01;ETfiiJJ]ekkfeH:8-Ixl`CHkJCJhC:BRlGC8^`IIG]ICC8CJDDh2&NE&111146111411*64&%%%&)*%+454421+5;*$&*/0016EYlee^JJ^^C::CC8xli`JICC8^C:B8CCJ8,CJJJJhhh]^JG^])>R*01116141414110;&!!&%&%&++42;5;+4492+"+04;;;4Alllg_^e^]^h]JRfJglliCBCJCBC8C',
    'GlhB8]JihCJJC<JChJ0Y1/111446441=4644*!%%&%%&)0444;::8998B--CJCJJIJ]^^_gxllxllliCJxl`xugJC:hC:B,CiulJ]_CJxle88C]hT!=P&114164146166464!!##!- )++558:--BA:BBB-:BJHCHJJe`cJflxxllxe8ChxiRFT]BHiG88,8ggJJICJ8^xlH8J^<! N>&016414100;ACD=;!&# OS95-,--C,-BC:BBGB",Ce',
    'JJJJJilf_IR^glxxlG8CJfuk^G]GJI8CJicfhIJBCG8hiJIJC8B8>;14014164ARhhhhD;**! OdO:-:B-B:,BGC-]]G+2"HeJCC^lxikeJJ_flxx`]CRhgulC8,ChJ]lxhfe]CCCB88DJJCCGH%=R1401114hlllhhRh;+++*-CH8:CBB8B2-BB-Jh]!MJ"HHCJelxkul`Rigglxleh88JlxC,,Ci]uzxefe]JCGC888JJIJC%#&b;04&4APc',
    '_hkhhhM;85CG::::CBBBBB8G-B-B]H DeC2JCJfjVcixxlF<<<Rux]iilux]C8]xuxzleeiihCIBC8B4/0/##&#RY06Mccbhulh_khR4<G]B:B8B:BBB:BGB:BCGe%&e]],CJ`kPfe]ei98<<C-5p~~zzllxeJfzxxxxuxxxi]JJB888/(*****=aNRl_kkullh_hhRECGG8,Bh:BGGB8BBB8G]i< I]I]C5`kNMii]lC,<D,"-8,xtux)%9il',
    'iiefixxx~~xfC8CB88841144;;ER_cpkllllhhkRERDHJ-8B]BG:BGBBBGBBG9 *^JCHJ8TJCIeiluk_cgT<8<,8,"D8"!5le^J^`fieelxiCJ8CC28G?14;;?;>VRklllllkkhLhhDHJ-G:-BB:BBBB:BBB8 $?FII]i^8JJJ^lxilxxxxx_<,DC"+""!!,8Tgglxjgeelxh888B882:84;?;ERRNPclllllkkkhM<::BhC-B:BhGG:::B< &',
    '6;>ANMIJHHJeul`fikklluuj)8<59D! %89Cxtikkgll`xxCCCBhJ-88G?E??RRRRXR[gkkkhlR;8-:BGhGBBhHhG,GG)#(161641AJJHIHee`hfihkuxyppa2955I-!%9^fuxkkkk_HB-JC8CCGlhG8CC?N>RNRj_[RURRbgkhR-]hG:G]:]hBBHBh)!01116161DCJJHfd^hchghgcxztxkjT<<HHH8CIhullxxx^BB--88888JxhhC8>RRR',
    'PRgc_RRXNNNUUR-C]h]GBGGe]B]B!#016161614JCHHS``li__gllpxyuxkoxfHHHHH:-5_lg_jgkJGBBB:,828liJ9;ARNRRR[__RRRRRRE>4)-:BHHCGehG]G##166616110;J]^OCD@ilhghuk__xuxuuxxC::@HC:,8FDRfkgf]HJGBBB,8RA;=;ERNRgR__[RXRRRRR>?&),:HH@Hhi]]2 66;61616116R^ID<58<illlkhRRlxklxx~',
    'J88C:H@HSIeeclcfheGHCBGCJD=44;;ERRRkkRRRR7>3=>;4>1!",:H]]]G2 6>;=646116002DI55,2<llhhhRhgglkluzzg:HSH:SeS^JIRRRh_eCBC8BBC>14116;EPNRRj_RR>REE?E;>>=+)%"",+!&=E>=6461610;??hR-55"TzlgchchchhluxuFFSH]SHdSIJI^c_RhRfJ:BCHG8RJD?9;66>NRURR\hRRhRE>4==>=;60//16>>=',
    '=6466101ARIhlI55,2DpihgcDDfihhRg<59<DOJeeJJCJR___ghx]CJBCG8ChJ]hihDD>>NNUNLLL>>=41====>>=>======4=6610=RRJhglR89558Ghhh<298RhIDR82-2,5<H]JJJCRc_jglxuBCCGGC"5C]fef]ICA66=666===41166663336666=6666106A^hRhpll_95DA<hhG]J5855CJC48888885<DJ^JchhcckluxhH]G]G828',
    'C]efJ<8C8//03614110+30/0313666666461;RJR__guuklF499_Ih]hGI59558JhJ888<8<-555Icllg_hllllfGJGHh:)+88fx]]<8GI1/0111001*((//33136616661Fe^_^ghuuxkR1)%!2<]hhhD858589DC8DFA8<C<889<Iuxxxxllkl]C8-G]))%%8C-8CJJG8*/000000*(//003161666600puglluxxxgcR%)"9ihficJ^I858',
    '58<D<DA8<<8<:8<8<MkxzxuxxkIGC:Bh"""))-:,",]]G2(001000&(//3031666101?QuxxxgRRMRNklD55Df_hch_8RlI589D_RJ88<<C<8885<<AR_cg__RDGCB]h,)")!)B:B,"^hC&000111+(//031611/3?Tffcilx;42+;Dhxf52<ll_J]88RlhR^A<_cC,<88ID<8889<A<89858<J]JC]C)"959)%BBBB8G4&*10011+(/031113',
    '1?T`fc_c_hxhgh_hhhi929_lxlhfRJJ82A89Dkj-,888898<8989552222,58RGCJCux~~za!":8BBC2*0++11+1//01160;JheJRJhhhilllilllh8+2DlllhglhR2)2,25cxlCCC88D<C99,55<R82,5254DJJIlxlxz~p%)-BB8GG8+01+121/011110?h_^JhhJJhhllhhhhlhJ8Chllilhllh2""25RllIJccR`__R<8-,5^lh+"Dfgkl',
    'lhlxllluzj)!-GR8CGC*+1214411116134_gRGhhihJChlhkihlhhlhlllhRlllh+)28hllC)+9ATlkli]]D8DlllIDcllllxlxlllupcR:)ChI88R8*0+1244/11111;DJlxhlxxlJJhhlhlllRhhhhllgRhlllhRh_hlhC85++2ilhhJI8<JhhhllllhllhlxxxxxgRgi52gC+8C11244444(0641;DHCJ`cxxllh]]hfhghlhkf_hhlhlhR',
    'llhh`hllhJ28,84^llhC",25]^J]hh_hllh_lxxuRNRR`T)_4&+;41244444&(16=4ETJCJJlelillhJJhRRllhlhghh_hihlhhillhhhhCC2+2hlhlC),88JJJJh^JRhllhluxlcAE___;R2%4;2444444+*(*11;?V`C:^fD8^xh]illhh]hhllhghRhlh5RhhihhhhhhRhDhhhlhJ8h]hGGJh]JhJJhllllxulER__gR9C;94244241*+(*',
    '&*1=?>MD<:CIIJxh^^hfh]HJJhhllhlhhh<ihihlhhRhhhhhghghhhJhJ]hhhJh]JhlhhhghllkRLhjgk12A444;4100++*(**&0;?EPFICeiJefklfhihh]GCCGJhhhh^hlhhlhhhhh_h_hRhlh_h]hGJJ]hlh]hllhxlllllgRR_cRkR2+2;4200++*+(***1A01?EMgeH]]`llhgflih^]GJGChJG^hhhhihlhkhghRhRhlhhhGJ]h]hhll',
    'h`^hilllullul_R____hR84200++0++**(*(04+&*4?VjRChiC^IeihiheJhhJhGGGJhheJJhhhfhchRhhhlhh]GGJhJhhffg_h_xhlhxuuxkpgRRgpR;1**++0+0+*+(*(*&&*0+&*4?YjklJfhHD:J]HCJlihhhJhG]hhGJhRh_hRhRh_hiCCJGJhhhe^hkll]JIITiuvxkglhpuE0*++++0+*+*++*&***/*+*0***1?auleB:-",-B:Bhx',
    'iihllihh]hhhJhhhhhchh_GJhhJhhhehhehgR888C^iuxuklupp>&*+*+*+*++0+*+(***/***0*0++0*+4VklhH:--:8-CJJGJxlulh]]]]hJhghRhRChGGhhhJGJHC:<CC8-8J`lzzzx[E=3*&*+++++*+*+*++**/*&*****0*0+00***0>V_hJB-,8--,,RuCHBG]]hGhh]h]GBB8:C8C8-8-,,,2:HhJ]lxxzoP>6000**+++*+*++*+0',
    '+*&!  **/**0*0*+0+000+0++14ERDCGB::-fJ,-,,--B::GJB::88,,8he88:8-,--Bllxf]J8***001+*++*+*+*+*++**&#1mr/  &*0***++0*+0+0+01+1++4?DRC888--8:--,,,,CG8,88888-JC::BCCR<8?E;0*+**+111+1++*++*+*++*+*$#0m~~~~o3  %/+0+000*+0+0+0+01121126444588D8,8-:B::--BhG:BCB888;',
    '4;1+*+)*++*++1+1+0+*++*+*++**&##6o~~|yv|~~v6   *+0+*0+0*+0+0+++1++1+++201+124455992888A9954441++*)+++++*&+++++0+++*+*+*++*&$#%>v~~|yyyyvy~~~|X$  !*0+0+0+0++0+0+0+0+1+0++++++++*+++1+1++0*++*+*+++**)%&))&*+*++*+*+++*+&###0X|~~|||yyryvry||~~~rK # !&0+++0++0',
    '++1+1+1+1+1++0++++++++++0+++++++++*)))&)*)**+++*+*++*&&!##&Lt~~~||||yym[yyvty~||~~~~m>$###&*001+1+1+1++1++1+1++0+1++0++++++*+*+**+*&)**&&*)*)*****&!###*Lt~~~~||||yytm[[vyvyov|||||~~~~rU/####$&++++121+21++++1++++++*+*+*+*+*+*+*)***)*)*)*&&%!###%6Xv~~~~|||',
    '||yyvo[[[[yvvvvotvy||||||~~~|mL0####$$&&**+++1++++1++++++++++++++*++*+)**&%%#####*=Ut~~~~~||||||yyvtm[[\[[ywvvtrorvv|y||||||~~~~|tX>/$###$###$$&&&&*&*&**&*&&&&&!&!########!06Uby~~~~~~|||~|||zyytm[V[[[[[vvvtttooootvy||||||||||~~~~|yoXU=6/&$###############',
    '####&&01=LXbv|~~~~~~||||z||||z|zytm[[[[X[X[[vvttorooomrotyy||||||||||||~~~~~~~~~zyvtmmm[\[[\[mmmotvyz|~~~~~~~~~||||||z|||z|zyyvtm[V[[X[[[X[Vyzz~t*$&*&*6;1#$&***++6E4?24OQ?++124>ueSJOJSJO9D@DDOe^SDDOuzdnssnnZQzSOn@;>XdddZnsZS@@OOSO1%+*++yz~X #**++=?44*0&%',
    ')**;agfc9PPZ;**+26Yzf^SCSeSI9<5<@DSp@<FZzzsswsnnS@OSSdS@ObdddSsnnnO@HOSO"%*+++~~> $**+++>?;51;2**4FkTT_^RFPA4*0+5QuueSSJSJefZ55<DOIucDZuuznnzsdddOOOZdSSObnnZdwdZdSO:@-,,)))*+z1 $&*++*+>?91++;;AgkQPi_RI5?d1*441DMseSJOHSnuT<8OCDHOkOidnzwswzdnsnnsndZ;Esndss',
    'ndZOnO"/E@-"%))*0 (&(&0++199?52+2?nc;%;x^IhR5M54O<"2 %eeSS^kpw<@DHO@I<S`ST_uws|~nysssnrndZVysdswsbd@O,)1M:-"))%*$(&(&*0++4MA?955;ZlA!%TfRD^f9O;9FQ9")!@dJSJSesDI@IHH<@ISgZZdwzwzwsdssZZsnsn|zsnwsndZ5,-5@@-",--"(&(*/00++)6P@5@5Opc4!<^fIJh_sz9AOd+%)!1ieSDHSu',
    'ACOC@H<<<TuTTdkswswsZOdZZnZdnswwnwnZSZ@--",@-"-@-,(///*0*+4;@9OXOVna_MD^I^DhRRw|A5<ZO"5"+neOHOiu@IH@HI@DOdSITZZgwwsds@SnnnsnsswynsnbZn@""":@-"-@:-/*/00011NMMb|rVVbFglfA<JJhDVowA899d<5?+deSISu`D@@IH@DOkJCOOT_dswsnz@SnSZdZnnswssnsson"",S::"5O@-//0001+)Nbb|',
    'yyZEZgg__IIJhhRXFZA5);Z@")+dSSS^iSO:D@CDOc`@OIDFZsnzZZsdOdSZSssnnwwwnndsn",-H@@@"@H-//001+0=Ebdr||nNVp_ZkfhRli_[<8<+25-)%5nlS^iiSD@<H@IOT^S<D@DFTdpwdddSOnnddynnswssssdO@---S@@:"2@@/0111144>Vo[s||dmowux11lhxjVO8@42?5%)2ZxfdiuSIC@HSD9DOJODDZZTdssnsdZssnndn',
    'nsssssyZSSd@--dS::,,"@03110;1*1=[rLm|bZZPtxRkkYTjzs@5@@O;"AZ?niidl`OO^S^DOIHOC@TTIdgsppsdswsnsdnnnnssnZ@OdSS@,@H@@--""010011=PPZmmyXmwO[?[k`kFD<@OO@""2)Zdwd@ZdueS249FcOHD@IH@DZ^DQnutwSSwddddnssnnsZZdddO?S@,""-SH--,31/1>Vdddyys|ZmyOntkgiiTOODZD:-""%PwzOEd',
    'dM;%%+4QSDDOIOOD@TdZ_nxzsdOnddddnnsndndsssnZ@S@@,@@-@H--101VdO@@Zsy||vsO[tupgff_ZO<SD@@"")ObQ?ZnA%)2%+9QTODOTTOI@<d`dkzwSSdSSZdnsnnnsss|snsO@SSSSnsO,@S:11Xn5"-Onysvsyn,OwjlRii`sZ@<@@@,))PZVZnd@%)dA)4PZSTdTSHODDScnnznnndnO-dwsdsnvyswsnnOHSSdddO-5,-50E[on@',
    ',Os|vyrrZntnpg>__cjbO<<-@@5@;?5@@@@"-dEN+YgTIOC-:HOOIdapsswzdS@-ddndnnnysswnsdSddSdS@@"""">Vvrvysdsysrnsmswsj`Rc__yzrPO@OSO@;+",@""@ZyZZVO<<88::OFOIOQNaonnsSdH@dSOnnddwssyndnddnnS-@H-""->m|wvs||vy|s\dmyOwgiggly||t@?doZ8@+)"-,"-@ssmZD2,"",9@OIOSFMPaZsjnsS',
    '@ddS@ndddv|ss@,SdsdSSH@:-@S-Pvwyvvys|||ysvvs6nclllxvvNN5"Ovn5@22"-,"@Sdn;@@<52588OIOSIQNPddaSnnSSdSSSSdSndsyn,5@O@55@@-,@S-)bymysvsw[[drysvs0EYlllt/Lv@*"5tO@:@@--":SsdZ@@HC5,98<OSI<?EYnnodddSddSS@OddSSZddO5S@-"",,---H:""vwsvyvrn52@Ovsss1;allxom|t4""5O@-,',
    '--:,-@VnnSeSH:8255@I241?QnnwnnsdnzsSO)+SSSSsZ@@5,5SH-,,,@--O:,svrsyysZ@M@Xvryr"1daxxrwvs2"1@5-,-@:--:@ZnOS]iieH5"-5@9+EYndddddnsw|Z55))ZSSOZZ@S5""@O-,,,-@@HS@[dXryymZ;55dy&Un*5Z%V~vvvX+$)@ZZ@--:--@SZZ`eelle,,,5<-D;ZddSSdddnzwd<@+)&5,"5SZOS-,"""5-@Sng5OSS',
    'oN@vysr?@@2Ov0Lr14O@+oUmvm+)5OXKZO@--,@SZ`eilplfC8::S,@AbZHOdddssOO@<5"))"")5nSO@@--,""",?l@",,@tOLZ|sm@@;"U|myn+2@Z@;dOZZ555nV)6>OO--SSZdSeukkiH:8:<,-DVaSddnwwODS99,+))+5"@dZ,,HS::-,,",@"H-%,ssymw~n@@?21yXr\+"OnQ+Nzs15+4ZL))+2OdSSO^e]klllee:5-",8@ddZdss',
    'nTOZD4+2)))+@+=sd,,@--@H:-----@"":lxsyz~b<@5"&yn\s4",Qn92oz`dO2Z3"-5@ZZZMOee^uggkie<-:,--:aZOnnOIOSS<20""))"+++sd,@-,,@@@H@S-"),@Sllxuz[ @O@2!\|rm4"OtZZ+MsDDi`U),5@OQd`STdiilglhfe:,,8:@:OnTdTZdS`D@2++")"+++4dd@-,"::-,:S@@-",",llllxpEossZ1@|vr4"Z[ZZ5AiJIh',
    'if225PZTEQOIeelkukg]i8,5-:::da9Zd`nuZ@<+)+)")145nsZO5"-@-,,@S-@S:"""iiillxz~yy|OOryyO1ddEZVAi]hh^hM*MdZQ"<Ieelcuugi`^:C@8@-In<9nsdd^OD2)+")))5@Ssd@S,"@-":--@@::-,,,ifhlllxuty|vmyyy\@sj"aOAeIIRD0MAVFQYZISeelgulkgllle-:OIdI9Zun^dIO5+))))))ZwdS:BBH:-",O@""-',
    'O8,,--i_lillxxvsxPMmsmO[uQQZ9A^h8AR8ha>OcZTS]:Tefgckilpi]:,8:gD5annnID<+)")")))dSBBBBBHB-@:HH-,SD<9"")k6_llllx~wl=EUP;6ZjQMZY??JD8hhhaakYT@:,ISeiiixlxl]H--,@T9?ZT_dO@<+)))"+")SGHBHB:BBSHBHB:HS?TT5""_fhlilxuwuM*EQ+)*guFAFZQ;Chh=hhapgO<2A9JHT`liklc^J:,88@I',
    'ZZQZciO8<+)")""))HHBHBBB:BBHBHBB@S9TZD-"ilxYQcjowu9)4?)#2kpAAAdxEIR?>hhjcF55<9@Iflliih`H:-55<@CdjQQ_ddO2+2")""+)"H]HBHB:BBBHHB@BBH-9TSM5lxlMQQQjwxF1;;M?FFTZ2%nw/IC>hh_ag<5<9DD^e]^i`fiJ8-5,8<DZAQQZ`dI1&+""*")")@]BHBHB::BHBBB::B:,"AICiRaaFMQOuxfPpjERgjO;*!',
    'VxDhDhRh>RJD555Z<eiiilD&iC8-5-<@8TFDOTdSD+%*++))")"@]HHBBBB:BBSBH:B::-,",@2NaZZ@14MklcLE;flY;4% txhhhE$3hAI<52QFD]eelil^eH<-2-5:-ZZFAOIOD5)*)+))"+"@eGHHBHBBHBHBB:B:B:-:--?YZYZ?"))2ga0ARkl=01++Nx^ih_hR_<D@5FQ<S]eiiih^]I85,8-5:gsSD@9OSS5**"*)+""Ze]]GHBB:BB',
    'HHBH:B::-,,-?YQZd9)@@dVEPNEN?MMM;6 9_ElR[p_ZD9DODI]eeeeief^J8,,-5-Ddwid5+<@@@+*)+"+""@O@HHBHBB:BHGHB::B::-H-MZQQZ5@dV|yM4=4;;YTaQ!!pj 1)2gFYF2FAOHeiiiiffke^C-5,-8@nssT)552,55*5@))"+@5"+@:::B:BHHGBB::B:HS,o[ZQDOyvvw|n>?;16E?E=+daQY<"DdYZDO<<ffeeeilklu^eS-',
    '-5-<Ddun"+52,5,5,5S"*"@@558<555-:BHGHHB:B:BH@-bY?OOtt[tsvyZ44014Pp[[jF"ZZ9QjnQ<TOHiliiikgkkliC-,,,"8Sss5)O2"2,5,2@S@)2@<@@<<<55)-BBHG]B::B:B:,bVOFQ[v|s|vv|N4*00YdO,5OVFaZ[sn9@IHeiiiiklllk_lk9,,,5Hdu9)55)"",2,@@@5"9@5<<<--5"*,BHGH]BB::B:B,bYQ<svy|syvwvs41',
    '00;@:,"">ZobtoTI<O]eeilkliik`^iie---@`n<"22))"5",2@S@@9@5@@-@52"+&-BBHG]SBB:::B:bb@Z|ys|\>|r\|U1106@@@-5OndEZjd9<HHiiifiiiffkkulC,,-:iO"252")"25,5@S@@@@@<<95"*+"&:BBHG]]BHB:B:BP[@o|yyyZU|snO@10169OZZSdnQZZQP@A@<]e`g_`fiifflJ,----SS"22@5"45@@@@SSOOO<@@<5+',
    ')*+):BBBSGS]B:::B:NPZs|ysyysO@5"1+#*?@@s|y|dmOZZMOQ88eeiiiie^i`I8J-,,--@d@"5@@55@O@@4125FSOI@<,*))*,HBBBHGHHHBB::BNUV[yyrvn@"""52*EO>Osy|||NsZQ[;EO<@eiiiihf^flJCC,,,--@DS,5S@O@O@@9+)+!)DOO@@2)*"*:GBBBH]]H]B::B:NE>Em||U@+""=OKUnZEZ|||m@rvb11E?@IIeeiheif^e',
    'ifII8",--OC@<5@SSS@999@992;<59982))*5GHBHBBHGSSGB::B>?>EPyyO"*)5snZZL=OX||ysmmvy@;@EOO<DeieTiieeelIF4)--@@<-@-@@@S<9@9@@9@A;;9522&%5]HGBBBBHG]S]BB:B4>?LVoZ44;ZZZOOO@LNOswsn~sOZOZ>OZF<DI^J`i]`Jee,%)",-S-<@-5--@@dO599@A@?954542)1SGHHHBBBHSef]HB:B1;E;Vom@4d',
    'yL$NEONOE[ynnZ@?=@Z?EZODeli`TJJI^`ee-,,,":S@8@--55-SdnO99<@D@99554+)Si]GGBHB:B@T`e]BB:41>>PowX"ZU)$AVZZO@on@ZZ2@mNOLdd?Oefiieellili]D""":SH@-@-5,@OdddSS@DA9?<5555)&Oe]HHHBBB:9<MTSB::614>Nbub4Z1O>#bpjNOsZSSn5@@L43nZOISJfiifiieJ8CH5",CZ@@5@@,-@SO@S:@OO@995',
    '@555"%Ee]GHBB:::@IT^`@,&1611;VpjVZPXE=jjjEM@5OOd9)+@[)ZdQQIOJJI^^CC8-,,-5-OI@:---@@O@8HH@@:@@OO55@,5"+)Z]HHBH:HOI^fT5%%&31111EukuuMZX>puY4O;"2O@9)OZZZZdPFQOOD5C:D8+"2)--HO-@@95,O@@@@S@@<8@@@M4""5542*MSGB@@@OJ`Z?&&&**/3331/RukguNZEMPE?AO@5,""@OL31;ZbMF_QD',
    '@<@J82,,5,<O@<O:,,@O<@H@H@-@,5@5;5,";;++*;@H-@CISTA0&*****3/3/30(;RapkPNOPA>OMO@9")"5==111?PdYOA99<,"2+"58OD@OC-@@@@@@O@@@-5-@-,+441114+*0A@AOTTA1&&*000*03//3///((3>+(KK;1&?>)EO@5"@O=64111;MYQA55)+2)"8@@@DH@@@,,@DOH@:@-55-5"*+464;>4&&MQZQ?0&&*0*0*0*033.3',
    '//3.//3677/60=E1*4EOO5@L6=464410;OFMO9955<<99@@O@-,,,9S@O@@-5,,@,++++4>>@UONZN;*(&*0*0000*0*333/3./33/3336K3/=63664=O>>7666=6641+12994+4M@;9@@C@-5,55@ZOH@-52+2,++*++=@UPVPE1(&(*00/0/0*0*00333333/3/3////33=K6>>633333=7=66666641+*)))*>O95@9-55555;OZ@@@55*+',
    '"1"++4>OXOL10$(*/0/0*000000000333.3/3/3/3333/3/37==K>===K==7======6;44411+1A@944552555;?ZO@:,+"+"44?@LE>6/(&(*0000*00/0000*10&6.333333.3/3/3/33///36=>K>K>K>=K===>===;444414?@5142"+15??@P,5++4;;@>=13*((*(000/0/0/00000006&#(y>(3.333333/3/3/3333////36=KELUU',
    'NUL>L>>>>;;;;1;?51+1154?@NOZ42+1;630//(*(0*/00/00000000/006&##Lt~|U//333333/3333/3/3333/0///036=>LLUNNNNNNNNPNE>;;??@NOPPNNE1+0/(*(((*//0/000000000000016( #>rtmyz~o6./33/333/333/33/3/3330/.0/3/00136666===>=;>===6=6610*$$&&(&((*/0/0*00/00/000030031( #>rtm',
    '[myyz~|X3/3333/33/333/333/3/3303303333////($&$$&$&$&(&$&($((*(*((**/0*/0/0/000003030131( $Lmtm[\bmyyyy|~yU63333/333/333033033/3/3333303300/*/(*(((*/(*//*//*///*///0/0000030303003130($3Xrtm\[mb\bppspwzzP/$(((((((((((/(/((((((//.////////////////00000001011',
    '11212424++++JHJRa`fe^eHHH-%!&%%&!3v~psszuN(#$$(((((((((/((((((./././////3/3////////0//000010101+121242122244]JJlxk_xx`::C]-#!$%%&! =szwE$ #(((((((((/(/(((.(.././///.3/////3/////////*/0000011124242++2+124+JeHJlpclxC-:BDl+!&&%%*% zV& $((((((((((/((.(..(./.',
    '/././3///3///////*/***(**(***++++2+++212122142FeJJjcTfDD--:-TF &&&&)%&1 $($((($((((/(.$.$.(../././3//////(//(*/*/*/*/*/**0*+0+++2+)<5)++++4451A]I_jT^^_T:::-8A0%#!%&)&$$(((((((((/(.$$.$..(.(././//.//////////*/*/*/*/*00+0+1+2++"De],),5)+,8@CJIa_T^JJ^FCB:,`',
    'eJ<+&%&)(((((((.(.(.$.$.$.$..(.(///////////0/*0*00*0*0*00+0+1+21+9S-:]eH"<@C<@-:]^SC_lc^CIDA<C8:I]H-81)&/((((.(((*$.$......(.((./(/////0/0000000000*000000+1+1+2<CI<-DeeCIHJ]HHJH]`^Jfk_^JRIDD^H-8-,"9+&03/.((((#4+$.$..$.(.(.///////00000/&$&*/0000/&&&*+1142',
    '9]HH<C<IeeSJC^`S]eHJ`kiJi`cRh^`F?<ICC:,"1%030//$($&+4+.$...(.(./(/.///3000/&*>ME1&000/0?MM?1++0<]SHCC:<DI^SJS`]]JS]J]fsfkugFcgif_D;JC:-)4%111/($$$50$4)..(.(.///./0/3000300ElllllN*11+_ghxll_;5HJHHC<C8<If``^]eS]J]^]duuixzk_ki_I^F4TJ-!*+;430*(#$45+(5*$..//.',
    '///30311144;RMRhlhkhP4449A9RlxxCHHHHHHCC@8DZudH]^e]^]`]]iuufz~xu_DIIe^CJD;M:?1&+0(($1,4*12(.(.//3/311444;;;5A2+;_kRE_4DRRhc?8RRC:CHHICCCCCC"_i]Se^]S]eSCI`x^i~~zuI58CDC8Yj:-1)42+0**5520+5"(./33031644;;;5;;9?944RERN_hlllh28C:CCJCCCCHHCCC:Ce^]ee]^S]JHJSkkdx',
    '~zjxT<C29VV:-H44@@45)+@@51*@?4(3303644;;;;5;95;9AA4;REhlhhhA8JCJCCCHHHHCCCC@:88@eeS]SHJJJSJJ^uuuzj[[ugIIQV<:GJ?9@@25*5@@1511@@(3316164;4499;;;5;;?A9REh_h_9JCC8CJCCHHHCHHC:C:8:8`iC^]J^HJHHCJuzuxpVPNjiJ:,H]]f@AO25@+@15@5@20O+/636641?M?A9999;545;9;R>?488JJC',
    'CIH<CHHHHCCC:<:I8-Jiiee^]]JHJJH`zuxzpEVlJ--H]JilA55@@O"+40@@@544@(66;4=;QQFF995?A995444;988HCCJHCC<CCCCHHH:<C:<H8,CiieSee^JJJ]HIjpx~zkkli:Ji]exf@9@5@@@"@)4O@@@4Z&6>;>;?YQTQ<98<AFD9;5;8CCJIHCCCCCCCHCHCCHC:<C<:58I]eeeeeSHJH]JJ`kgukuuuiH]eiul`2,@@@@5@5"400@',
    '@0Z13?=;;;EYA<A<988FF?998CCCJHCIHD<HCHCHHHCHHCC8:85-I^iee]SHHJH^]I_ifuxuuzJJ]^lx^`2@@@@@,5"155*0O5@5.E;>;;;M<59<<9<<QA8:CCICHJICJH<JCHIHCHHCHHC:8,52C^eeeJ]HCIHJJJ^nnxwl`^J]Hexk`i5@@@5,@5"+@54@@SS2(E>?;>;?_9<<A8<8IV5CCCIHICCCCH<JCCHHHHCHCCCC:<-8D^ieeSJJCH',
    'JHCITfzzxuuJ]J^ix``f5@,@5@@55O4@014@d".E>=;>?DZT<A<988Q_<:H:CDCCIHCCCHJHCCCHHHGC:<8-58CJi]e]]JCJ]JCD^k~xuz|JHHfxk^^^5@@@@O@@5@31O4@5O&3>>??ADOR_9<89<@IaF<CC:CICCCICCIJ:CCCHHHHCC:888-8IeeSeSJHCJJHI^lpJCuuJ]JxxJ]J`54OO@,212/5@ZZ@dO#=L=?AMF9IQD<<O8<TDDQD-CC',
    'CCCIHCIHCCHCHHHCHC:<:<858Iie]]JJJHC^]^id`eDNk]J^zgJ^fT5"5@"+55@0ZOOs@S;#LEE??Q92TaDD<<8DT-FDZF,-:HJCICCCHCCHCHHHC:<:<8:2,8iieJ]JJJHJ]SlxieJbu]Ccx^]^fR555++5044+dZO@@Z((XL?+Z855;AO5D88TO-DDFYT588:C:CCCHJHHCHHCCC:8CC852Dl]JS]HHCCJ]]uuGHCylJfwg^IeFAS@"*524@',
    '44O3@@@;$LVE2OF5<"6VD9998ZI,D_FAFa29FI9-:C:CH]HHGHHC:C8:858Ii^]JHJHCI]J]ukCBD~uG_zJJ]]?f@55+155@@O0*4@@$(mE2DQ58<)1Q?999<I<-<<YQD9A;AQF95IO-:H:CHCB888885,5C]e]JHJHJJ]S]ui]H?~zfYpCe]CFi)"@@045OdZ5"@O(#XZ9@<<5852!*;9<9<I8,5,MjFA<AA9<<5^F,-8,-:-8:8C858258e]',
    'JH]JHJJ]]fu]HGPzzzxRJJIRfe4@Zn45;OSZ@@@(#=tP9A885522)/;949<IC,9-4bjjYFMA@9_QAD<"8FY5,C-885,82Ce]J]JHJHJ]^eu]HIa~xzfJI,"+le?@1OZ;@O@OS@$#3ooM5<<-5522249<)9J5<52524QaQFnMAQAMDAD<?wgpT8:--225+8e]]JHJHHJ]Six]]JYzx`iC,--""S;5@@;4OOOZO$#/onb95<C5222"2DAF+ 9%O+',
    '*+"4PZFFQpRDFQFdYC,MTdbTjD:220+h<eJSHJJJ]J]l^^]`cxgiT,:HBB":4*1@@@OnZ6$#/baaQ55<C8222")?IID #+<++++0EjaFDYQQFDaQDd<)AjQ@Qa:B+*CGH]]]J]]]^JexJH]fkzxu-:GGJ,8e+*1@;@ZO.$#3oaQQA5<CC822)+"+9DI)155))+%+>njQ?DFQFFFF<aT"9ZQD<aa"8D<CHJ]JHJJ]S]iueGJ^k~~CBH]H:,^^54',
    '@@@@5$#$>bZQZQ958C<822)2+&+<Z"0TQ")!&*EUEPNQdTFFDQYjZTYAFM9QjQYp<8-:GHJ]HJ]JllJe]Jx~J::HGH,8`i@@@ZO($$/LZMIQMA<8C@:5,+"+)*41J24Fd<)&*&>E;;??MQZ^QTTZTQ<5QF8dajQFFZZ,-C:CJ]SeiuJHHCulGHGH]C,e^iO5@O($(6NMEMQQ9<98CC85"+"$#*9%A"#aa-2)$&>>;;;;;A?MQQQTFDF?Pjjada',
    'aaYss_Mj5-HH]ekze]e+ci]JJ]]8Jefi59@)#3?N?>EEE??95<HC8,2"+%!+M!1V1nA-,%#0=44;5;MQA499AQndjQYdnQDd_YAn@8nn,"--H]izkJe8cl]JGHG8f]ei95)#6E?>??>??E988CJC5"2)*)+)=+#VpbF98)#3=0144;DQF529@4T_ZiZ__YQT_DdnI-OC@8aaCCe~uJe8Tl]HH]Hwlif^)&#3?;;;=;;=;?5<<HIH5+2)&+,+*1',
    '0 PYQ85!!06+1+4249959DOF95FTTnI`wksnrnYaZFVw~~~If~xHe8FiCHHHk~zfef*/;;6;=;;;;;=;5<CHCH5"+)&+5"6Xb%2OF-5!*/1112122249DO^f9459MZI@CZnstststwswss~zxz~u^I<ie]Hexx~zfe46464444464;;;5@CICC8222+55+UZVE28D-+%&&0*++++2+25DI_M52422AnQTdsvnnnnnndndnwuux~z^`Dee]JklT',
    'x~~u1114464;4;446;,8C:CH<5++22+;XNAM@OOOOZZZZZZZZZZZZZZdZOQZZZdZddddddZdZZZZmnv|ueu~C-C8eeSHpuJ)V~zx01414444644444"5:<Jn<2225?OOZZZdnnnnnnnnnnddddddddddddnddZdZdZZZZOXOUZ\ns|zuiFxuHBHCCiec~l8 V~ul1111161444441?,,8HfSC5@OZddddZdZZdZZZZZZZZZZZZZZddZZZZZOOU',
    'OOZOZOXOZZZZZmswlxM6pf]HHCJi`pzg)4uxuu0141414414144?,8:CO<JZZddnnddnnrnsnssssnnnZrZnZnZdZZZZZ\ZZ\ZrmrZZWOWOU\ssllu;/TfJCGHieatzj+Rxxle0114141444441?,5CC-IiZZdnnssssnZZZZZdZZZZnZZnnnsnrsssssssnnnnnnrssmdrsdZnellA6eliHJ^^F[awuRuxliC/014424214241@9-HIZdZOns',
    'ssrdZOOZZZZOWOZZZWOZWOZ\nnssnZZZOWOKKKWO\syyvZZnniilIF]u^GJfRPQVbxcxll]A/0114144;+44+9<OHdwnZsysnZOOZZWOWOKKKWLKOKKWZZZnnnZZZZWWOWKKOWdnsvnO@OndllllT]fkJJJcle-MPagYFTMF(/11244";?)"*9CCTZzsZsZZOUOKKWOK77KZOOOWZZnnsssZZZZ\ZWOOWOZmnsssZ@@@msnSelux_Jgl]JJ_fI',
    '?A?MMEA?A?(01144+;UsmOdddndjsZOZOLKKKOWOOWOZZdnnnnnsysnZZZWZWOZZZnssyysnO@=@Wsysdaaapp^HkkJHR^TIA???9??999//11414dUOrysnnnnnZZOKKOWOZZZZZZZZZnnnnsssndZZZWZZWZnZnsssnZ@@@KZssnnsysvon^JCpiHJDRiA;9;99999?9111644;?)"+@snnZZZZKKOWZZnddZZZZZZZZZnnnndZZZWZZZZZn',
    'nnsnZO@@@KZnsnnnnnZXZZs`]JufJ]FRM;99?9?9?99966;;;4;;;;4+Z\ZrOOWOZ\nsnnnnnnnnddnnssndZZ\ZWZZZnnnnndZOO@OOWZn\Z\ZWOK@LMnfe^Ju^]J_F;??9?99?999A1164;444;;;5@ZWZZLOZZZZnssnnnnnnnnnsnZZZ\ZZZnnnnnZZOOOOOZWOWOK@77337@>@=ZlJH^`l]^^R;?<?A9AA9AAD53131;;64414;>ZOOWO',
    '\ZZOZWZnnssnnnnnZZZZZWZZZZZZZOOZZZZZ\\WOK@U@O@14544;;@ne]JJgk^JeF9A?<AA<?AD92)30/306;;641;;@ZZOZOZZZZZZZZnsrrrnZZZZZZZnnZdZddnnnnnndZZZZZZdZZO=54555;?de^H]kf]e]F?AAAAAADA5*)&003///34;=;;?@OOZOOZZZndZZddnnnZZZZZZWnnnssssnnndZZZZZZZZZZZZZW@;444445@Qi]JJcge',
    ']fDAAAAADA9+)*)*(((/3///6;;;66LOOZOWOOZnnnndZZZZZZZZnnnrnndZZZZZOZZZZZZZZZWOK=41452"1+14?`^e`gcJ`eDMADDD9+)&*+*+*&&(/3/.//6=?;=@LOOOOZOOdnnZZZZZZZZZZZZZZZZdnZdZdZZZWZWKKK664;;555;55544=ZlilsgJJJFFFF?2***++*+)&(&&&(/33/.06;>@LOOZOZZZOZZZZZZnndndZnnnndnZZd',
    'ZZZZKK777766;;;4;5;55;;@;?9MpwujjiifQM;+*&**+**+*)(*((*&&(/333/.37=KOWOWOOOZOZWZZZZZZZZZZZOZZZZZZZZW77736646464444;4;@5;9999;9;??MF?2*%*&*)***)*)*&&*&(*(*&*/3630.337@KOZWOZZZZZZWOZZZZZZZZZZZZZZZOK73333636461444;;54;5;9;5;9??94+%&***)***)*****((&**(**/&*(',
    '036=633377K@WOWZZZZZZZZZZZWZWWOWKK777733361614344644;4;;;?5;9??A94+)&***)*****+*)*)+**(/*/*(*/*&&(*036=7133337777KKKKKWKKK77777777777366466464;4;@=@;@;@;;??9;2+*&*****)***)**)**++&*(**(*/***/***(&*/03==6633003..33333.7376733736646464446;4;;=4;4;;;;;54++*',
    '****+*+*+***)****++&  */**/**//**(/&*(*&&*(*316===6464343161131131416166464644;;;4@;;@=511+******0*+*0*0*+*+**+++&  3m!!&/*/***/******(*/&*&*(*0011==>>=>>;=>;=;==;=4=4=;=;;>@=;;=111**********0*+*0+*+0+***++**  /\wtb4!!***0***/*/*/****/*(**&*&****011164==',
    ';=;;=;=;;;4444300+0*+*********+*+*+*0*+0+*0++0+&  3\wtmbtw[1!%**/*/*****/*/**************&*********/****/*/*/***********+**+0+*0*+*0*+0*+0+0*& #6mvtbbomboswb;&****0*0/**0****/*/**/***(***&**&**&********)****+**+*+++**+0*+*++00+*+0*+0+**$(Loytbbmmbm\U\vWW',
    '\NbjjoPPPP[Y[aV>EYpjQYjcajtoobFMAAAAA?9?EUWWWWWWWWWWW\XX\\XX\vyvvrtvX=XrW\WWWWWWWWWW\WWWLL\LvvWWWVjjooPXVV[[Y[PEPPpjQRjacYvPmtFAADAAAAAA?>WW\WWWWWWWWWWWZ\WK77U\rvvoK\rrrrrWWWW\W\W\WWWLLL\rwaWW\[jbotPPVV[obVEPVVpjFYcQYYotybFMPFAAMMAAA;LWWWWWWWWKKKWW\rmWK7',
    '7K7U\L\yyrrr\\WW\WW\WWWWULLL\rkv\WW[jbpyoNVPbyoVNVYbpY_YQQRQoyvbFMEMAMFMMMM?NW\\W\WWWKKKKXrrrrWWr\\XWUU\rrr\\WWWqW\WqWWXLLL>\moyWKL[bav|tENNV|tVNY[YjaYTFQaQYboaFPMAFFMMRFFAN\W\WWWWWWKKKL\vrr\\rrrm\\UWWWWWWWW\W\W\WWULLU>=rX\rW\W[[YyzX?EENooYP[VVca_QQ_cTQR',
    'FFMYPF__RFPFFFMW\WqW\\WWWWKKKU\\WW\\\WXWZZ\ZWW\\W\\\WWWULULL;=rmm\m[Xb[bv[NEE>ENVabYPYucYA410/0///(///1>NMFcYQMX\\W\WWWWWWWKWKU\m\WWLKKZ\WZ\ZWWrW\W\\W\LL@L?>EZmttaabbbooNEP[PMEP[YPPVP=33==LLNNUNUNNL=6.((3ERY\\W\WW\W\WWWWWrrrmrrZWLKWZZZ\Z\\\WWKWW\WL>>ENPN',
    'Z[tvsm>o[t[?VtrvYNM[[N=>>ENNNNNNNNNNPNUPXVVXL=/(/KWr\WW\WWrrryrrmrsrrnZZWKWZZ\n\WWKWWW\W@=@XZVENtotyvt=LbtNEoyvy[P>E;014??E>ELEEENNNLNNNNNNPPXVU>/..W\\WWW\mXmrmmsrr\\nmZWKW\n\\WWW\\n\LKOXVVPPYvotywo[UorNMr|yM!;?5?9?95%&6>EELELENNNNNUNUNUPUPXVN6..K\W\\rXU',
    '\r\rr\UWKWKKZ\WWZWWWWZ\\W@LZVVRV[YttowtbXvz[VboVAM0+QAFFQQR9)%%1>EEEELENLNNNNNNNUNUNXXVK..KrrvrUUU\m\\Z\ZWOWWWWWWWZZr\\ZU@UPVVVY[[otbtt[Ptv[bP??FQ?04?M9+ADDA925)>E>>EEENENNNUNNPNPUNPUVVK(.WrrUZUL\\mrssvrWK@KWZ\mrm\\\W@LNVY[b[[pbbowtUvt[E?MFQFA1;A9Q+%AA<?',
    '<A95AbPEEENLENLNNNUNUNUNPUPXV=$.\mKUUL\nrvrrsrWWrm\\mn\nZWWWUOUPPRXYQY[ay|mvyP9TMMFRA42??TA!+DA<?<M?)?jVLNENNEEELENNNNPUUPUPXVX6.K\UUUUWsvvrrsrr\\W\\nnr\\WWWUUNUPPVQa[b|yvyv;?MAMF_Q;+;FYT2*M9AAAA4+!MbPNNENENEELELNUNNPUPUPUV[L(.UXLOWLmrrrsrWWW\\nrm\\\\\WX',
    'WUULUPwt[o|wy~P2APPPQQQ?41FQQA%9A9?<424)+YVPNNNNNNNNEEENNUNPUPXPUPV[6$7\W>ULZsrrrZWWZ\nr\m\\\\\WWXWUUUyz[ty||[+;E??;E>4NQQQTF?)4D9?9+;?9)?bPPN;==>EPPNNENNNUPPNPUPUP[U$.XXLLKWZW\\WW\r\WnrZrZ\\WXWWWUL|woy|z?2DM;?;*%N14NVaYQ9*4D?992;<A+4aVE1+0*)*+>MNNNNNPUP',
    'UPPXPUPXV3$W\LUUWZW\WZWWWnrnmnm\WWWXUUWLo[b~y45Q?1+***);E44;Qj_A44F?<?9++4)+aE19?9;40**1NNENNNPPPXNPUVUPV[=$KmULOWWXWW\WZrnrnmn\WZWWWULUbPo~;+AA1++*49;+E?++EaaF?+F9999<4+))V4?MA??;;1**1ENNNNNPUPPUPNPUPU[L$7mWUUOW\WZWrrrrZ\\ZWW\WUWULwbzb)54;?01?A94+9M44?Y',
    'bQA*5?5;5A9*%+?;???A??;;1+04NENNNNVPVPPUPPPPNVP(.r\LUUOWW\\rnrZ[Z\mWWUWOKUyyo244;MA;PA9+%5"E4;?QaQF4%95;2+5+%%;;??E?????4*01?NNNNNPPPPXPNUPUPUVX((m\ULWOWr\rdmnmnmWWZWWWUL|v++4;9FYAM?*%!%!>5*;MbYTF%+922++&%2?????A?E??;1+04NENNNNPXPPPPPUPPPNVV/.\\ULUUWnnmn',
    '\[m\WWWWOWLW~>+;2;9DF?AM1%*$!?4&1AaZQQ9!4++*2+!AE????E????@60+1OLENNNPNPPPPNPNUNPUPV/.\\UUOULmr\X\WWUWZWWUWWv+4249AF96?M4&+4)4>+2QaYFFY+!+)!2+%?>QP?>??E??>;141?PNNENPPPPPPPPNPNPNNUV0$m\UKXUOUWWXWU\WWUWUWW[+459<DTY;E?!1%+%1A+;MYQQFTQ%!)%)!+?FMYaMM??E?@;;4',
    '4?dsNNNNPPPPNPNPNNPNPNNX/.m\UNUXUNWWUWWUWUWUWWN%;9DAQagadE;?*$);E1;MaQIQOgF)!!!2FRR_PVaQPE??E;154ONEENNNNPPPPMNPNNNPUPNNV(.r\UUXPXOUW\UWXWWWWW4)4Y<FTaQPjY;PQM?E?+?VdQIQIOcF9;9QQ;E__MV[OQE???5?;NPENNNMNNNPPNMMMPNPNNNUPV(7r\UNXXXUUUWXWOW\\W4)+MQFQ_M>QaNMPZ',
    '?A42;sjFFI^TFQZcYa41DRRV_bNVOVO???@POLNMNNNMPNPPPPMMNNPPNNUPP$Kt\XNXPVVULWWW\W\W;94;YQFFZcaYYajAEV?MV9"5OPFadjpYQaM;ERRbpUMZYQQZONEONENENEEEENPNMPPPMMNPNNPNXN$Xr\UPXUVZUUW\W\W\;MNQYaAM_jdaYdaabPZb")"@`aQQbwujMPc[MRbpVPpkdQQVOPONNENEEMQYODAQ[PPPPAENPNNPNV',
    '>(mrXUVXXXZXOWW\\\;?PYaYaAQgYaYab[bdO<@@HOIddYFVpuk_PRjp__YpuupdaZPPON>E>MdfksluTD_jaVYPAENNNUPNX13vmXUVPXXX\ZWWW\MMPMFYYQY_QTajjpwa<<SSTODI`daAVtpkRPRMDAYxjpsuajZAA;6;OicFDDQcj_D<jaQaVAENNNNNPU(Uv\XPXXVVXZZXWWo?4+Qj_ZTZTagnsnoF<)@`S<OOT_nc+Pt[[P52+"5pnk',
    'puddTD52+AgA<DDID<DQcpbbaRbVAENPNNNP>$rr\XVXVXX\\Z\XsFPAY_QQYajjoaQaY?,"2S^<9DOIdu? bjP4<922)QunpupjdQ@2@_ADQTckkc_DDjutugFjVMNNNNNUV/7ymXVXVX[V\m[o|QFQAAaoV[VV[QZPM5"""2,@5<DTZ_Z%/oP<995,)5ncnwlTDM<9Z^glfglikclkcFFgup^a[PENNNNNPL$mr\XV[VX[[[mm~ojomt~vNP',
    'NPVZ_YPF,",",955OT<"DQ VQ9595225dcDITHD5<9FllMgxlllklkgcTFg__kbVMNNNNNNV07|r[XX[[[[\[m|~~~yvuoNNNNQaajYO9""9",<DTO229S?&E4599,59d`ODO@^<,MFllg_kxlulllj__ci`CTabVMNNNNNUN$rrr\[X[[[[[mzz|zzvapNNNNFZYQQQ<9Zd9D@TSTZ2,Dn1)95;5@5O^IIHDHSI9Ipxlllbulxxxl_MA^`fJI',
    'TbYNENNLNNX(Krrr\[[[[\bm|zz|z|ttN>NNQTQFQa;PYTZTOIFDST@knF&;999@AOJDOOIOJ^DcuxxxlulkjXxuRD9^`^e^Db[VNENNNNP>.v\rr\[[[[mmz|yzzzzvE6ELVaQQanPFQQZFMD<@`O2@gQ095AOFDIOIDOIISSRulxxxxxuluR_uRFAD^^``IbVVNNNNLNNU$r|r\rm\[[mm|zz|zyy~[/>EPQQYYQQMPQPQYO9Dd5)"`?49@O',
    'OTMTTODHJTJTkxxxuuuxuluuklYFDAI`SJIb[VPNNLNNNV/K|vrrrmmmmr||zyzzyzv/=LNQanQQY?1MQFPQYQQ)",@1aOZcQM@T@IDOISIguuxxxxxxxuxulll_FMS`^ITbYVVNENNUNU=(~yvrr\rmrvz|z|yywyz60>EPYQMYQa1&MQFQPQQ92"&[~jnZIA?S^IIOJITuluxxxxxxxuxuulllRFT`^CTb[PVPNLNNNNN$r|vvvr\myovz|z',
    'zywy~U(6>N[PQPQYP !1;MQQQdQ*V~zaQA?9@YfSIDOIgulxuxupxxuxuxxuluRFAJ`S^b[VVXENLNLNX$U~ryvyrvymvyz|zyywzt(36=NV49QQda  #&11;9&ozz~o5?A@Ddc^HOIHTxulxuajxxxxuuxxluRA?^i^f[[VVVNLENLNP07~vvvvvyvryyz|zywvy|6$36=N5MVVVYV=   #&Nt~wwwzQ@TSTndcJIIODgxulgccpxxxxxuxul',
    'RDDclfkV[V[VNELNNLN=.~vvvvvvvr~vvyz|ywv|m#/366VVYaaYadVPNPb~wsvu@-;2DOjcadf^HCC`pkgagdakxujuxulxTFDTukjV[VV[PLELENU>$yyvvvvvvy~ztvyzyywyz3$033=VQaQQYQQaaYwzupodDD@:525ZcTddgddlzncagdcdxlajplllR<ADul[VV[VVPLELELNE$rzvtvvvvv|zzvvwyyyv~[#/366PQQQYPjbQYjspsp',
    'jckgOH@52MnTccdlsuunjdggaYkxxlllukDD<IxaPVVV[VVLELELNN$m|tvvsvvvz|zyvyyzwvyz3$/3=>PVQaQajYQjsppabZng`^OCTOadQZYgsjYncdgkdcalxluuu_RTIgjPXVVVV[PE>LELEN$X|vvvvvvv~zzzzvwyywv~m#//3(3XMMQQQQQ[ppZaojaZgnJSJ9DQFQFnwa[ajjnkljccpuuuk_cTajPPPVVVVVVL>LE>LN$X|tvvvv',
    'vvz|zyzyvyyyvv~6#(./$.NPPQQQYXwjV[Yon`ZcZTSDFQMFZjpbbajdppkkncgjkgccYcaVVPPPVPVVV>L>LELN(U|vtvvvvv|zz|zzwvwywvzt#((/.#3NP?M[[NowYaPFwujdT^`OQMMdspjjkfdccnpnljga_Y_YckIQYYQPPVVVV>>E>>LN$U|tvvvvvv|z|zwvsvyyyvv~L /(/($(=??VPNUtbVZ?awxkadfTdYjzpTcdknkkngkjkn',
    'kjcjcjpnQCQYVPPPVVP>L>>>>N(U|vvvtwvv~|zwvwysoyywvy|($(.($$.PXNNNENtjo<,?bdAcknpjspT`niniknkklsuksksknkdjfT<MVPPPVVP>>>>L>L$X|tvvvvvv|~||zyzoM[yyvv|m ((.($$=E>NNNNN[zjM9+;?nxuswaIfZcgknkllnlsluulskjYa_fiT8PVPPPYN=>>>>>L$mztvtvvvv~~~|zyw[M;Vyvvv~L ((.($$(3',
    '=LPLPjssYnjQAasswjFJgdcnklnklslluuslnkdQQdYZjI8QVNVVL>K>>K>>$ryvtvvvwv~~|~|woV?My|vvvv|3#(((($$./3=NukpV?MMM5;2Aj`_fdaggndalsckslulnkjcTMADM_dDAYMVV>==>=>>=(vvvvvvvvv~~~~|wVAV~~~yvvt|v#$(.(($$.((=oa[VVVMOFOQFOkkppaadj_pnlkkunlnkncQQQ<A9Faa<FNQP=>=>>=L6/y',
    'vtvtwvvv~~|~wo?[~~||~vtvr~m $(.(.#$.$3VVLEda[punjYaulncZagakkknuulnlngcZQYcMAA9Ac@FFPE==>==>>/Kztvvvvvvv~~~|soy~~|~|~|yvyy~U ((((.$$$.>=3>YaadT?Madpg_YYYjgndkjknuuskn_YFMI<59<2FYAMP>====K=>(Xztvtvtvwv~~~zy|~~|~~|~||vyy|~K (.(/($$$$(3EPcZjQVdjdgnjjVPancaa',
    'dagnlkgcIAYQQDD<9<5A9ME======>=(rvtvtvvtvv~~|y||||~~|~|~||yyy|~= (((.($$(.=NNYaadjjjcklulsVN_YYa_aaagkdcT5Ac_CAFcDD<QN========33zvtvvtvvwv~yyy|||||~~|~||||y|y|~6#(((./$$.=PNNVYaYVZQZQQagaENPY_Za_daggc^D9YTOF_jQDFE?=6======(Xytvtvvvvvvyy||y|||~||~|~~|||vy',
    '||~3#(((./.$6NPNPPNNVQQMMFQQPENNNPY`Z_adaaadIQ_ZQYF<MQ?6=66=6==6/tytvvtvtwtvy|yy|y||||~|~||~|||vyy|~7 ./(///.>XPNNNNVQDMMAOPNNNENNNYT_dc_Ta_FaQAD<FFQP6=6=667==/Kztvtvvvwvvvyyy|y|y||||~|~~|||||yyy|~> (.(.//3>NN>LLPFMAAMFNEENNNNNNPY_YYYVVVV[[YFYbN=6666666=',
    '6(tyvvtvtvvvvvyy|yy|y|||||~~|~||||yyyy|~U $.///333=K>33NMEEE>==>LELENENPQPVPPPPVPV[[[N6666666766/L|tvtvvtvtvwvyyyyyy|y|||||~~|~||||yyyy|~\$$(./333//($$$.#((/366==>===>ENLNNPPPPPVPN>66666666663/vvvvvvvvvvwvvyy|yyyyyyy|||~|~|~||||yy|y|~v/(.(.//3/.$$$$$$.//',
    '//3336663666==>>LNNE>663336666666/\zvtvvtvvwvvvv~~~~~~yrv|||~~yv~|vrXL=L>>6oL/XmXXUmmU3X6==XtyyytotoommX=XXbmmXXXN[[[bobmbbbbttvvvyyyyyyyyytP&  ~~~~~~~|~||~||v~~~|vmXL=L>=X[3L[mULXmX03K=6LUmtobbbbo>NmN[XmomX[XXX[[bmbobm[otootvyyyyyyyyy||r> |~~~~~~~~|~~||',
    '|~~~~yrXX6>L=PUL\UL=7UoL! UP0>KUVXVXX[V=Xmm[bmmmoUX[[[[bbobbbmtomottvyyyvyyyyvy||o~~~~~~~~|~|~|z~~~||~oXX7=E>XV3LmmUX\L& !XR0=>LNN[U=XU\mmmmmoom6&[[[[bmbmbmbooobmoovyvyyyvyyyyyy|~~~|~~~~~|~~||~~~~|~vXXL0L>[RU3=mLK>*%!*m[66>>LLPUUXLXoomomrrU Umb[bbbmjmjmb',
    'bbb[motvwvywyyvyvyyy~~~~~~~~~~~||~~~|~|||mXX3>>[\XU73633)*!Urm=6>LNNUP[R=[UmormomKLX[bb\bbbmbmbbmbmbbmptvvvvyyyyyyvy||~~|~~~~|||~~~~~||z~m\\0/U[bLWK63//*(K\=NP3>LLNPUXUVN=mmmmm\XUNb[[bbmbbmjmbbmbmjmmottvvvyyyyvyybv||||~|||~~~~~||~|~|o\m>0L[m[KL7K>7=KU1 0',
    'b>>LNLURXR\6E[[\m[[\X[[[bm[b[bbmbbbbbomjobootvvwvyyyyybt~~~~~~~~~~~~|~||z||rm\XXL\bbL6KKKUU61! 1XL>LNPUXPXRLX[RX[XX[U[[[m_m[mbbbmbmbmjmbmoompttvvywvyyooz~~~~|~~|~~|~|~||||trmXXLRm[U//36=/!)!*LNUNLNURXRXX[[XX[RU[[P[[[b\bbbb\gmbbmbmjmjmjmotttvtvyyyobt~~|~~',
    '~~|~~~|||z|||vrr\>KXmLL6/6/30!!06>LUNNUPXXXR[[[a[[XRXX[[[[bb[[bbbmbbmjmjmjmjmojotptvtttvojbw~~|~|~||~|~||||z|vtm\X67XXU=>=16601>>LLNXUPXRXX[X[R\[[X[[[[b[[b[c\_mbbbmjmbmbmmompmptttttotoooobv~z~|z~||~z||z||zvombmmURXRXL>=>L==LLLLUPXPXXRRR[X[[_[R\Rb[bb[b\bb',
    'mbbbmbmbbbmcmjmjmottttttoooboobt~z||~z~||~z||zyvrmmmromXLXELLNULLUUX[X[XXX\JCcmjbbmb[RmRm[[bRm_m_mmbbbmjm_mmmjmoootprptooooojojboz|~z|z||z||zyyvttromm\XRXU=>LUNULL=>6/*/*9CHD36=UR\pomb[_mbmbmbmb_mmjmmjmjmjmjmootttttrooooboojmjty||||z||yzyyvvttrrm[XUXRXU6',
    '(0/*1?ICDRR_CCJIEE410//=R\pmbb_m_mbmmbbmjmmjmjmmojmoprpttprooobooooobbtwyzyyzyyyyvvvtroom\[bX=3/1>FYjcJJ]igT:HHIkccc_RM60/6RmommmbbbbbmjmjmjmojmjmoootttttooojoopoooobptvvyyyyzyyvtroomottU6/1ERacbjjIHJeffCC::^bYYRRR___R4//>Ropmbbmbbmjmjmjmmjmojotptttprooo',
    'ooropoobmptyyzyyyzyvttrmtv\60;RRRVYaYj_Jee^xd:H:`gaaaY_RR`R))9;+/0Lmpmjmjmmjmomjomjooootttttoooobturpooobbopvyyzyywvvtvv\60;REMPVYYapjI<+!!+C]eiw^]ojaacpfQ<%)219?10=[pomjmjmjomjomjmoottttttoojottttotprpmbovyvvyvyzy\6*;ME9NRPRYaj?)"2,---"SGSkeSufH:HfnQD5"',
    '")++9;*/6Rrpmjmojmojmooootttttoooobptpttttttttjbpvvz~z\1*;FRPFRMFajapT-C:<GSGHHG:-HS^D<ee:-e5!)""",))+8R=/3RvtomjmjmjoooottprprpoojttpttvvtvvpootxzyP0&;RPVP4?2"DFjsj%"5,H::-SH,:-:]`)DH:-eS]H)22))))+<M_R>(3[tpoomomomoprprtttooojtotvtvyyxvoob[U=&&>RPVRb?!%',
    '+)25Ti:IM%):,"S|n@,"-HwQH:-SH,H`O<<89D9)DDNR_R6&6mttojooooootttttoopoppttuyaRNEE;4&&*=MPPPYaa+5")2:"+HIdx))-@d]:8edSB:zS:-B,)-@SJ<@T`c`5?gRC_R_N1&=bttoomoorpttttooojttxtvR;>AAEA>>=>MPPR_Yj?)C-%":,)OJH^jHdueHBH]]dSdY"BB@))%%<iS^fdcZ_I`::^YRRR>0(0Rrtxtptrt',
    'tttoot_aptyp?EREREEE;>EEEEYYYsY,-""55@SeHH^dilieHHSB::sk!"::-@H-"%SkinuwwuuT:I^_FRPME=/$&0>XtyxrtttotpEFPRpREDERER>E>;>E;%9apwu-%!5OOlOleiA"SidieS]SB:s9-H:SBdeSH:CnwwyzyplI:`TQFAAEEE;61($$&6mxrttotb5AMRPMERER>EA>?=;+%))+uzu"%2S^S:Hnzs!!9ilfH]eSH9s,:HSSdz',
    'sSO9dep~w`k``HHksJ<MEA?>>=661*&$$ovttttj58E8EREEREREE?>;+!)22)"kf,)@Sle:--HM"2HiS---ieH"S:""@iuOeiC@kknw^:f`SHHkugC:N>>;646110/0$Nyttttv8;28oRER?EE?E?;>1+)22)!"H@DO^lS],-:BHHSn`--"HiSHd-:@iz^--S`ksif^:-d^GH`knlfCA=;=66161000&=ytttttD+RyyAEDER>??>;6;2"52"',
    ')"@JS`n`eeHBHHBSewuS:-,l]SgHesuHH:H]su`se:::S]HJ`kgpkf966461110000&6xttttj2R|ybAREE?E?;>;42)2+2%"HHeuwuuzwB-:HHSzzk]H:-SzzxszzH,:S]sxSFwH-B"HHH`dg^jnu>16460130000/0vvttvD9|ytbAEDE??>;;664+)%)!)BH]slJSiwS-:BH-HS`S:B@HnDO`dTHSiS:HsfSH--@"aee^`szpca411114;1',
    '0000/0vvttj2v|tt_ED>?>;;>;;44)!"-BHB@BS]-]SeH-:-SH-@fd::HHS-::,B:Q]:--HuH::GH:siS^dg^ffY0110140010000/pvttAR|ypta?E?8>;;;;464%%-HB::@::5H],,H:-,@e]eniddndeHBHHS]HB-:SH:-BHHBS|slgiH-CJH60100/*0*0000/tvtt?vxvovR??>=;;;=;4;62)"2"@SSBHS]SI:SH@-SiSfsilideidHH',
    'H]eH-SdSHSSSSHHnppsuS"!%!580*0000*00000(pvttYyytovR;?;86;;;;64=2+))5]]eSGe]SfS]SH"ZM"Oudwwsswn]SH]e,@SiSCun]HSdn]Hik8)+";9::)/+0*0/0000(ovtttvxtovR;;;6;444;446;22!OeHSeSeii@:eS,5n;)axlnuzzzHSlidd:SeeknHss`dppjtnOAA2)M+Ql<&*0/000000(pvtttyvopvR6;4444;6461',
    '0=kuawiedeei<OiH]edsf@YwH::Hs~kHeisusS]eS]e,:~zzzvzyjAM@2;?;ItlD&0*0*0010(ovttwypoov[+44461444410*ReJxwsknfS":uSHdwzszw-B::B:HS]SelsxS]SSeHH-ducnCazpOA;?N>QHJ>1/0*000/16(ovttyvtottp4+4441161100&;BCJnunpf:-"Skdxzw~~8:HBHB:-HH-,SlskSHSi@Hd-::---nxpoaVatwk?',
    '$**/*/*0031/pvttztotootp>11011111/*&(ajjww`iz^--,,TwwsxF":HH:@HSe:-::dkgncnn-nS:-H:--djuspujsVE0(000*0/013/3vtttytoptottuoRN;10*/*(&$>uuwzzTJd:::H:@wpn:--@:SSdnH-HS:@^fww|yjvcdfS]Se@!?ucdcV0$**0/&&**//0=jvtttvptotoototvtuoR=&$$&&&Ejusa,-SS:-@HHswgHHHHHSS',
    'sl:HSSH-Supwuw||nc`SS]e5%%bwpY6&000/% &&6ERttvttttvottotoprootrpvvpL&#!&$4NA--HHI54@MdkzsHHH:@Sdwz@SdTdanjjgkksxjZi`]dQ;5+[bN6**/0& !6Nmvvvtttttttttptoprtotpoprootxt>##%(#C:H-:@12;Vz`bzwddnnnxpsjTTnvpptsgd`kpjQ`dFMM?9?;11/*0& #=mtytttrotrtttvttototoprpro',
    'rpttrtvzm0  $CJH:`D9?9s;!)2zzzwupnggwwjwzzzw|wg^T`spZZFMA+9=$*/*&#&LoyvrortotrpttvtttptttototootrtvvvvvvyzU !]ies~P2?4O)"%!4~w^SfgduYYzztapwpajjOT|bD9<2940&&*&#&Ltytoototrtrprtttvtttotottotttvrrvrvvrvvv|t?D?P[jP2+M5%)))!FdHTnplO !??2"Puj_djpw~?)"%2V*&*&#',
    '&Lvytorrtrtrottrttttvttttttprttvvvvvvvvyvvvyvy~m$  #*;4OPA?5M+2ekpgS^%%,)44?nwpjvzwwo;!%+Z1(%#&Lvyttottortottrtprttvtvttopttvyvvvvvyvyyyyyvvyvy|~V$  ;2[wssoso5S`OCjo%"942+Mw^TJYVVE(4+"M1# /Uy|vttrtrottortttrttttvtvttttvyyvyvvvyvyyxvvxyvyvyvy~zX#!?MVNbntw',
    'dSCdw~A%"22+2bs`^`6$((&3??&#0Xz|yttvvvtvtrvttrtrttrttvvttttyvyxyyxyyxyvyyyvyvyvyywyvz~zUP?  *;NPjaVVN>)%)%)+;[/EE/$**/*# #6m||vvtvvtvvvvvvvvvtvtttprvtvttvyyyyyvyvyvyyxvyvxyvyvxyvyvvvz~|t=$    *$# ##*+4A))E1###%&$! !3Ut|yvtvvvvvvvrvvvrvvvvvvvrtttvvtyywyzy',
    'yyyyyyvyvyvyvvyvyvyvyvyyvvyvzyb>/!      ;nns?4?#   #!0>XtyzyvvvvvvvvvvvvvvvtvrvvvvvvvtvvtvyyzyyyxyxyvxyvyxyvvyvvvvvyywvyvttttvyzztmP>60$*?E0EV$&6>U[tvyyvttrttvvvvvvvvvvvrvrvvvvvvvvvvvvvvyyyyzyyyyyyyyxyvyvvvxyvxvvvvvvtttttttttvyz|zywtromottyyzyyvttotrttor',
    'ttvvvvvvvvvvvvvvvvvvvvvvvtvvyzyzyyyyyyxyyvyyvvxyvvvvvtpttttttttttttttttttvvvvvvvvttttortrtottotttvvvvvvvvvvvvvvvvvvyvvvvvtvvyyyyyzyzyyyyyyvyvyvvvyvvtttotttttttttttttttttttttttttttrttttotrtrtttttvvvvvvvvvvvvvvvvvvvvvvvvvvyzyzyyzyzyyyxyyxvvvvtttttotttotttt',
    'tttttvtttttttttttttttttrttttttttrtrtttvvvvvvvvvvvvyvyvvvvvvvvvyyzyzyyyyzyyyvyvyvytttttottotttttttttvttttttttttttttrtttttttrttrttttttrtvvvvvvvvvvvyvvvxvyvvvvvvyyyyyzyzyyyyyyxyvyptttttttrttttottttttttvttttttttttttttttttttttttrttottttvvvvyvyvyvvvvvvvvvvvvvv',
    'zy|zyyzyyzyxyyvyyvttttttototrtttttttttvttttttttrtttvtvtttrtttrttttttrttttttvvvvvvvvxvyvyvyvvvvvvyzyyyzyyyyyyyyyxvttttrtotrttttttttttttttttttttttttttttttvttttttrtttttttttttvvvyvyvvvyvvyvyvyvyvvyy|yzy|yzyyyyxvvtttttttrtttttttrttttvttttttvvvvvvvvttvtrtttttt',
    'tttrttttrttttvvvvvxvyvyvvvyvvyvvyvyzyzy|yzyyzyvttttttttttttttrtttttttttttttvvvvvwvvvvvttvtvtvtttttttttttttttttvvyvvyvyvyyvxyvyvyvvy|y|yyyzyyyttvtvtvtttrttottprtttttttvttttvttpvvvwvvvvttvtttvrvttttttttttttvtvvvyvyvvvvxvvyvyvyvyyzyzyzyyzyyxtvtttttrttttttrt',
    'tttttttvttttttttvtwvvttvttvtvvtvtvvtvvtvtvvvvvvvvvvvvyvyxvyvyvyvyvyvy|y|yz|yyzyyvtvtvtvtttttttttttttvtttttttvtvuvvvvxvvvtttvvvvvvvvvvvvvvvvtvvvvvvvxvvyvvyvyyvyvvyvvzyzy|yzyzyyyvvtttvttvtttttttvtvttvvtvtrtvvtvvtxtvyvuvtvvvvvvvvvvvvvvvtvvvvvvvvvvyvvyvyvvvy',
    'vyvyvy||zyzy|yyyyyyvvvvtvtvtvvvtvvvvvvvvxvvtvtvuvvutvtvvvvvvvvyvvyvvvvvvvvvvvvvvvvvvyvvyvyvyyyvyvyyvyvmmmmrmrrm\mW*>=NVFuwwM;9MQFapswbVFQMQ_YF?F;;9MYA44AMA?MFMQYab[wwswjNPattVYbYPPPVE$#7m\\WX\r\\mrr\\\\m\mmrmm*=>LYaFjjb?FMFRapjpbPM?AQFQM?991A9454+?;;MMFQ',
    'MMPFQPapoxwVVQbQPYYYVVXVE=1$7rr\r\\mrrrr\\\W\\\\rv31>=Vj_FY?P;9TcPjstaMM??AF?1;1115942;44<?AYQPQMAFPFMMVowzjaVFAAVYY[j[VX[V0 $mr\\\rrrrrWWWWWWW\rL*>3NYj_kT?;9FgY[ptjPA?AADMQ04A<A9++;<D5?AMYncQAFQPMQPMYjjaYPMMAQa[YYaVXVE10&\r\rrrrrr\\W\W\W\\\*>6LaP?;_TT8A',
    '_b>bzsQPAAMFQQRF?AAFFDF454++FF_Y_dTY_YFQQMAAAM?MFMMPjYPQ[aVPNNN(3rX\\\r\W\XWXWXWW\36>=Vo4aM;MR_aYVM[bVFMMFFQ_QPQTQAbsT^4)+2+4;?4;4?AMFYQRM?;?AMAMQQMMMMQYbaVVXP6#Urr\r\\\rX\UUWX\U*L>Lbo0NjN?E[bYPMPAMQFQFYaYQYju_F_b2+22+29**+**+4?;QFMMM??;MFMMYQFMPFQVatoPX',
    'PL/#\rrrrr\rUXLUXW\/=>>UoM1%>_VpzoPMEFQYQQQYQMAFpuT412+!%52+&+52449?DFMA1AAMAMAAMFM_QMMMFMQaotVXPX>#7\mrrrr\ULUUWXK0E>>[V;A44Ap|zjVMMQQYQQ_A?9?ckFAA++22IO++1*49<DQFFA;?RYQQTQM??FFF?;?AAPPjaPY[XPN6#Xrrr\W\UUUXWX0=L>>mP?cPEN[abjYMMQa_F?;;A?;?MAA410429+125+',
    ';F??FZF?14MQTPQTF?AYQ?4244AMQspVV[VXPL$.\\rr\W\XWU\K0E>KEpPMjupzjNAQFMAadA;4?A;;2*41;;?9?94+99?;*AFAQR_A;4116134MFADF911+4;AYozbQ[[VPU6#W\\r\\XUWX\/=>L>NpaRPtwwjPM?AAAD;4Acn;42EM999DADFcnkgTA<1;FA;4;;A;44>;44;A94;;21++466>uwbjb[VV>&3rWWWXWUW\K0L>>>NjpVNb',
    'wYVFM<AA<A<RsuR+;4DcTF4ADQ_apnnYQMMQM;1;?FF9?A;9AA9?;24941214;00bwtzo[VVN6#mmWLWWXW\66>>L>Lmjb[abEMVQMD99TFA_a+49;DFMA5Qgn_MwkFFQQTFFFMFcY*&FRAFMFA9?;49;444;MA;[uwzwb[XP>#KrWWKWX\W0=>NRR[oajptbAQaYQD94<;;412;54A?AA1gcQFAkFAMTYQQYQYFQA*5?;M?T_M49A;?<;;;;F',
    'P?Pwwwyo[VVN3$\WWWWW\K0>NFQQjwjjpwwPPQQF<;5A4M4)2;42AQ?;2Q?AM<?9AYaZFFMA?;M;44?M??9;A;9MDAAA9?9?YN[xzzzp[[[P=$KWWW\Wr36>ETYRboYaobaMAAjM529D4+++4++1uc1+4A?A;12MdQFAAM;?14?+*?QA;4419D01AFAA????Yapwwz~zb[[PL$7WWW\\W0>>NRYbajwbYVA?9AF;25?A+*)22*&9F++)AD4+++',
    'YsaYFF;014+ME%0EA44;;;Q415AFFAAA??APaopz~~pVVPL0.WWW\\W0>>YYaajYpjaMA9AD;245942>259%2;)*5;2!!+MnwpdcbQP[>*;Q04;A;04;911+9;4AFMA???AEapbw[=UPPXP6$W\WW\71>>baajjaap?;9999225994244^?*+**)+Mm62Adzn?>;YnsdY&Y[;MPV?Y4#0244*249?AD????APVPb=(/>RPP>$Kr\W\76>>jjaj',
    'aap?;A9AIA424Rc2++9g4+959++"Q|ZAM?44?YwsP**1[bnNZ[sw>49;59+++;9;??;;??PNPzbE==E?NL(/KL\W/=>>RbjjpnM+?FQMFM229_F)+28442AFI4;YOA;;P;&1;4>tEP?4[bo[[[wUPZ;+14DA*19;2?;4E;APPvzxoN>?PE3/WKWU*>=>PaanpM+4MQQ?<?24DF?+285++4kdD?AZw;1YwA;N*NPZN4NE[|sd[3EZb1&MFFAD9*',
    '24AA;411*[wzzxzuE?PN6$LK\K0>=EupYjQ44?FYYDA425FF9+2<4+Acn9??MFdM;;PsbQZVtE[NOmVsom[U[Vsn[nMYA;;<4ARFD;414=[tzxwuN?NN=(KL\=/RVv~YYM019AQbYA922AAD4+9D249?1%&4FAZQ;A?P|zt;MOUdtbZv[Xsyy||w~[;P44;R?4AQF?;11&>zuo~b11?N=$7m\71>p~waYF14Pjp?2?429IFY2+<A92+49E;;dE',
    'awM4VPZ~z|s[dvwv[s~\.[|wU0[>EN6;;?D4?YTA44+&0zwbw=04>N>(7r\766[jYaRVFMzzj;44529TMa999FA9;;A?4;~s4ndMEZmntsbnvss|U\|yyyssrs>Esm6?EFaQ?FaZA411*NmN==?;;EL(6yr31LAARjYQa?=04;54459?9;999ZMA54;4)E~~E*[M4b~wbdonv|||rLwysy6X|~ynrs>EYQT_AQTQTA44;66==?>?>;L/3yr36?',
    'M?MajF4+)4994;245+FD45DdAQ9;?;2E~zn;1N;ZoZbos|wwyywUUULdK4Xo|ys|XPVA??9??A?;0*NpYE=;EEME>0.rr36ARFF?1+1445;99452+499+;QaPnQA411awsNj?1;;[Vb[[|sv|s7>O\nydK406nymmbE;A4;40141+*?jpE?EEjpN>3(\m36=NR4019A95++995;R+2;?42FbmEaE0+?|zoVVsZ&&>ZbPZyy|\>s||||yysnZXL',
    'ZvvPE?9A4;?544+*&#//;Ep~bE>3/Xr36>0;EAQY?442+424<lA)412[n[[[Z0;?P~o6ZPonn>1*=msrvsLm||nmssym\rnrLmX0=?;9??ZF?1+&&&*&0V~x[==3/mr31*1NbppE4229A<49MfQ4+;;orsmd=;PMntbP;Z[33[bX6LXZmrOr|srnyvs|OrmrsyL46**4S?4MA42+1+&&*NzzP=>3/my61=E>NsN;;;;ADAA5?DF_+?EOQvm[UZ',
    'Etm\VV[mZXN;Nmswvy|nrnrssr|sryr|ysvsZU@11@11$0?9442+*++1ouP==3/my7=>>=Ezo?215MA4<;52F^;4;Z[s|nX|dvnyXZsXZs|nN?Z|v|y\ssrnmn|svvyys\mZ\ZO4Z>*;?04;941414410VN6=//oy60==6E~~4++4FQ942449F?5MnnsvdXysr|y|mmV[nswnXNnrsyyrssmnr|yyyyy|rZXZnK0Z=ZA/4;??4;41;;>*06==3',
    '3oyK3==6X~~4+4+MaA4229A9MAbdy~yVZmwyysywsXZUNmwnr[sr\y|nrX>yysry|s|srOK=(LPOZaQMQM??A?;?MPE?66=03vrW066==pzE4;41??244DDPAVQ?s~|Vms|yvwdmmZmZ>4UsyZyys||sZUZ|svZvysynUnZ.1@>ZEFQMQQMMPMNPEEQP6==/=trK16=66=R;944+&+2299AZssZ=VwnLs||y|vmZNZvn[;4>myZrooyZ=Xnmmv',
    'yyysyX6U?1;;NV4?41?QVQZPYP4>aa03=/>mXL66666VE4EF994225<9A9Pbn[4bbvysyssUZmLo[oysZmnnXws\OLEZ\ZZws|ssvsZZX;;;OEE?01;MQM>EMPPMYV1/6/UrWX3=36>RN???;4;549D;*+QMso+NdsZ\s|n3UZUw[Z|s[nsonvyOK@mZVNNZrssyy|y>@L44;;?044;AP?4=;PnVE=>(3/Xmrr=6636P;**)*%+45DFA94M?Qd',
    '?;oVXUZvZ7XsmsNLsbntwwwdL=Mnn[ZPOK1=Z|ZU1(4;44?;;;;;;QQE??>b~bE6>6&/\m\q>/6314++499;99<FAQ9A4AQFP?Z>nLnymZUZNnP=vsyw|yn=4EZvywZNZMA601/+514;1;@E;O?;;QQPMEVzzpE63E03\[rqU26331+;YFAAF?AA9A9+;AA?EANUZVsdm|Z>>>E?\n\swZ>OOZvdos>&;EOO;*+12+@;5;EA=M??VM=QPEbwxn',
    'E33633m\\rU;6300*4jj?119FDAO;4<9MYAEZnsbL=dynZ6>4>6/$UZUnVNZX0/=?*$#0[Z@1101N4@44ZE???[?>dL=pzzb63336=mrqr\>63+++;PNA;2;??9;4D4?FQQV[Ps~Z66@ZbdZZZZ[4/bzN&06*O[Z>4AP+0N?@5@1**151OZAM;;;;E0=szzV/3330Lmm\\qU6/*24?64PA?;4444?9AdM?FPZ[s~|;$/NssNMZVZ[;ZV%*4MO[',
    'wV&4ZZZ1%0;@ZO;40*0;MOM;;4+&*>j~w=/.33([om\qr\1&;A?A>03NA?944?F@;A?MFPMZdwwdE**m~Z??MMZZ[41NEnZZdEAM?AcM;+*6M?@MZ@001E?424+141wwU./333=r\\\\r\7;;?QawE6PA4;5;9A41<;AQQMNjnPZs;%1ZsZAOZYZb*5?ObOVM?MOAMZMO?40*0;OaZ;16114444A4>~z6/./36UXWWr\qr=4$*4wc;QN11+$#*',
    ';<9?4??FQM[aPPQZ1EA?AAEM;4+49;NsZ;*1MAAQaM?AOZ;46;=M<44401;4;?;bzj3//33=\X\W\\\\=+41+1+*/%*1++0+49A4?_FQdMbsZMQZ>(41;?A;451+AANPA1*?@;QYNEMDQMAZQ;99A914+05;;PYtpE(./3/UW\WWrr\rrXA?9?;;;EE;42454;<?DFM?QQQjVFaY?(;&4?M?9;49A?;?;+4O?;aM;QFaY;QdA40*951+41;ZN[',
    'pjp6(.//6\W[\W\\r\r\=;>NPPnzzkP?;4;;;9;44?;MQYdpQPP;[E$EOF4A?OdN1??4Z;;A61MQFVaQZQM;*0A;1+44=VN4pjY/.(./LrUXWWmrr\\r=6=6Qswzpspwj[YD;4;?M9?;FajaQMQpbZVYPQQM5?sQ144On4?Q40(AY;FZQQM919A;11;;;1NU[z=$.//3tmUmvrrrmrrr\1>4PnpjbYjEEMQMD99AF9;AQQYMAMYbYYpAAZFQV?',
    'Q41*AQFA64;;;M;/;MYQAM?E?;41;=;=VZbb$.(.3>\UX\\Xmr\r\\rK1;6;EEjssYVPA?;9;144?QFAAAEPsaYjP;QYAQrZ?;?;MMQY?A??M?=;MM?;4EM;6?4116=Es[[3$.(/6UKW[[VVvrrrrrrm3640(;YjpsxwaA?41244?QM4;AFajnbY?;PMAMZQ?AMZFFdTPPYAYaZaQFE4>VE1;?111>?Pzs>$.$3/Lq\\rm\\mm\\rrrrU06411',
    '9QajppYQQM@449FMQM;AYaQMQMA;?AMFFAA?QdQFdYQFAQdFQYMMMN[w>101611;EV|Y(.$./6\\WWbmWWmmrvrrrrrK//314AFNjYEM??;;?AMAPaQYncdYMMQA?MDPQMAFTF?1*+1144;PYFA?EEOos>(*;6316=[0$.$3/W\WWUXo\Wvrrr\\\rrm3.(./3MMabN64;;EMAM;EaQacVQkQ??MAM?VZ;?F;11+E;4MQ;>aYQ>;;ENsy>+0;;',
    '461$!&$(./>\\qULU\[KrrmrrrrrrrU0.(.$(Ybo=$;??MMAMAPFQQQM;QYM?4A?4AA1A;49?AMM?FMAAQaa?E[bV[vE104NN;**+(.(/6\qUWWKXWbUrrrrrrr\r\r=/././xwb;>PE;EMAMVZ[A???;;AQb14;FQ1;9?AMQdncAMAMA;PMEVYwtb[N00>sn0$&&$$.3U\WUUWLX\bXrrrrrrrrrryr3/.((y~~j_M/PaM?EMN>6N?;10?Y;;',
    ';9?;4FMOQQQQYM?QM;?414>Nbspzon1&Es[*$#$..6L\\m\mXLXXXXrrrrrrrrr\r~m//.$7zbDA4PsV;;EMEExsE40*4;14?44?AMZcYZaQFAQQA;;;16;>>NjzbwN0V>?6$!$//>m\rmrrWUmmXUrrrrrvrmrrrozX/.($69ARjjN4;?VENoV;=;10*;F?14;;FQFEMPYYFM?44?;446?PE=>[owtVNjQ?*%(3=WWUWW\\XXm\XXrrtrvrrv',
    'vtttowU/((4;_aE601=;4661064;4410;?;1EYPAME;?YYQA400146=;NNNNEPXww~zz~Q**33mrXWLKK7Km\mXXvtrtttmttrsvopwU/;ARE/#(/14114614;EVjE;101VPbwd?1MZAEF;;4001;=;EVN>NjbVtwxxXN6113Xr\[\[\XX\rmmmmtttomrsttttvytbtPER3&$044;61=VQVowzzzzo?64wusw=6??EP[103/14>P[PENNXwob',
    'zzxj/##013\mmm[X[XX\mr\\rmoosmmotootootzywpP664;4=>;>=N~zsxxxwuwztmNbzua006Y[PN$0/&YpbzsYPPbpz~xj=M/#$.6=Nrmb\X\XXULUmUX[Umbtrysmmmb[mbmt||yaEA1/1;;M[YnuzwpoptwwbV>3Npua0$=oN4010=Qaju[ENPjbowX$$$$../=rr[\\XXXUUULWXKX[Loootvm[[[[[[\[moy|zo==30466/303XpsLb',
    'xw>6=6/#LwzP/*>YN==M_jwjP>6;ENL3##.$.$/3Krrm\m[XUXUUKUUULbXKorrvm[\[[\m[b[mmoty~rNVE1(.$$.$$.Uopto=?EE;6=pxxN46=VPVppo[NE=;?4(#$.$.$.37Uto\mmm\m\m\\XUWXXmXXUUL>6=orK=77KKKKKK6/&/(...//6>UUPmmXXUU7KKKN\U\[==[X==60/=3#=6KmUEN>\b[[[QYLKLNXPXNUXX[XNXUUmmVUXU',
    'UUK=rm33KKKKKKWLK7/3($3=NX[[b[\m[YVPVNUK7XXUULULPAEPXVXNL>L=U=.73*>oQVbYVV[[XXXXUPXVUPXNX[[oX>XULLK6KU7777WKKKLKL14=6UbV[UU[\m\[VMPNNMEEKXXUXXK=NE?N[XYFP[XLK6K>LV[mm[bY[[XXX[XXVXX[XUX[XXXXUV|rXLKKLKKK777KKWK=41 >Y[aaXXWUUX[[adYYYbopwwxo[P>U>==U[UXUNMbpwY',
    'YmoY[bX[b[Vm[[[mmVXmmmm[ommm[XbX|||v\UK=3KLWK7K74111=TEFQmL>AP[ttpjjsvwzzyzyyzzzzxwpaoxvxvwww~z[pY[[bmb[[t[o\[mU=NX>>N=L>>NXXXX[yyy|yKWULKKKKWLP;0ENjDEQX[bdswwzvyz|z|z|zzzzzyyzvzyzzyzzzzzzzowyp[U[=NYb>[mm[UE=>LVX=NVLX*0L+;[[tyv|r7K7WKWK[[mmm[apja[optwyvv',
    'yywzyzzzztvzzywwwwotoottwvwvpmo[[twojb* >bE >[U>U=416XP0>1!=!>3*U[yvv|\7W7WKLEmV[[UYojjtzwwvwywyzwywzw|wro[twzzywyzwtwwpvpvttp[tzpptjapN?Vb>UEN>E>*NN(U6!=136>&&=Nvtvz\7W7W7LL=V[PVXmwwzzttwvwtvwzyzzzw[[ttmowzwzzwzwyttwwzpttwztttobjz~zzpPMYR_xL(&bX6LL11=3>',
    'LULLtvszX77WWKUtntosswttstwywywzzwzzwwoo[\b[bowyzzwwzyzwwwtwtowzzb[otz~~wYbPMVbjjpu> #!VX0.L=>==E>NNvtvzW7WKWWowosomYbbotvwvwzzwvwwtmb[XPmooozzwwtyzyzzzyyzzttzytwwobjpQ88Q[YpwuspspX>//bb;7N&>PVN>>vtwwKWKW>UbVno[[ootwvwwwzsmV[mXV[[bobVXo~||zywzwunkdg_TF<D',
    '<8855,55,59DcukuwzupspzwEV[bT3XE#=[[U[vtwyKLLLU[XZ[[[tvwwwwtvt[U[[[[[[[XPXV[ozzwwwsknJH::8:--,,"",5DRR_TTQ_Zdspswwwtspt|zm[mZ7KP6#6666vwyz\/P3KNPZ[bsvttom[[[b[otottoo[b[osxwugd`HJH:C<5--,,5<<D^`R^hf`ZgNVpppustwwwwww~~wt[N>==63$$$ zvtoL>\LLPZottvwob[Xbb[m',
    'mb[[PXbswuuli``SHC8:-,,995958<I`iif^hJJhkuV1NxtjwspwztpoVP;6==EEEN>/6((/L>XXUX[[Nbso[btob[[t[XbtbUPX[plke`SC@@9<88-5<:D<55<DfuukfTfh`^^^uxE6pzvYxzzbPM??;=>NNPPNNVtV==//X[[mX>XbZr[motn[V[owowt[[opliSJHH85@O@5<8@C8-DJDDTTkuwi^`fiihRh^ktMPxzp[ppN;APPPNPNPNN',
    'NEEPv~[6L1m[rtmXX[osooobbmV[psoX[jfeSHHC:-+5@O44OOSIOSIT`dlslnf^`ffiiRR]RII_Rb|zP>;4;MPFPPVQVQVMEV[t~~~L>6mvvU[\4Psvmoto[[bobtoafJHCC:::";@OO;4OOSnTAZidssnk^JJehillhfhhJRJH@j~V02;ADPQVQPSSVPVOMSO@nytbX=rm6EE1>ttmobmbb[s[[wl^C::-:::"@OOO@4@SdsdOODdnn`JJJh',
    ']`ihlhlgxuhJ]HOHD5A_caaOQOOOcnaOOO@@SSOtbmR\UXX601mnXowobo[oaTunJ:::::HH59O@O@1OdnswdOD@nkJJJGh^hhfil^^uslhJhSHSHHHCTkkdidddnnZ@S@SdSSS_oR\pNL1bvovomswtonVZJid^C:HCHS^@2@OZ;;dddswwM5A@RIGJh^he`h_hJC:HddihReSSSH@H:CCCC<ICI_SHSHOnddS_[\pUUXovY@@mom[rsV<OFd',
    '`HJSOSZdQ4@OZO;dnn||wA+AOICJh]hh^hh`hJHH@::dfh]^iiHHHHHH@HCJJIRIISOSHSSSd^tv\$\ootVOOZZ\[ddI??OZundddaZ`O5OdO@nnsywwd+;@TIJJh^^hh_^eJH@::HHSdehJJliSH@SHHHHCCHJ^JSHSSSSSZdub>3tvv|oOOZOZO_ICM@MOZwsddZZZ@@O@@Zssssil^;??hhChJhh_^hT^HH:@HHSSdgfhCIflueHH@HSHHS',
    'STSSSHdSSddddE_PtvvvvMZnn@Jd^dZQQO15dspnsO5@OOdswnieehe?;@ThhJJJJh^hf^::H:@@H@SgsihJJCTuwlnSHSSSkfSSSSSSSinddp6Nvrtvr[ZsSC`nln+;ZOZ@@@d~a5OOOnssie]DJhf;@Odfh]GIhihR]JRC:::::B:SsdJhhh^CJflleSJfc``SSSSedddeww4VvvyyrttZ8@Zgn+%2OZOZ@::S@O@ZnssieeJhhlT9OZZTih',
    'hhuulhJGJCH-@::H@HnuID9Rxlh^JJ`ef`fiSSSSSSiddd~ndYtyomm[aQZYZaM)"2@ZO@@:@:@OOndsiehhJili2OdZIlxlkxuxgghh^HH@::@@:@dS,+)22b~xlliiiiki`SSedindSdyZQV>mNPN;QQQFQdZ"?@OSSH@@@@@SnssieeeJhhlDDnnIdxuxlllkEgpgJH@HHSS:-9@8)"9<9"AikglfRCTTdeSSSddSdnoQE=or[[NQajnjMQ',
    'Z;ZZSSS@@:@@Sdvsneihh^hfiDgwTTfuluuxl^THS@:@H@SS--2"+",dd@<<2@-2HGG<<O`dSSSSSHnmYAYLvvbV>EzzxxwZO5OSSS@H@:@@@SnsnehehiiiiDuZT^s~l`clfCH::HH:H:H@-5"@5"OdH@5555"2:CGC:55@dndSdnZb[;VUmr[XL;kliixl1+OSSSS::@H@SS@SiiihihllfYQIddz~|xllgH:HB:HH@@:SS@@@@OS@"5@+55',
    '1+*&+C5"+"@SOOFZMb[4L>mmUXklih]hl`2@O@SSS@@@HSHSSSiihilillDDOiiilllxxxH:HSSiSSH::SS@"5@5+"@5225"++*&*&(*00012;5=EoV;>\X\alllhihili@@@@SSS@@@H@S@Sdlhlhllx^<Oe^eh]h]hieHSSGeSHH:@SH@-@@55@@@5555+4"++++00011444444NrZNUX\llillllli@:@SSSS@:@H@SSSSililllllO`h]]',
    ']]hehhhHS]HS::@@Sel]-OSOSdS@555@O@@@O@@O@OM@O;14414?msm[XmRlxxlllx]:@nSS@@S@@@HSSSddlllllxTehJGfigiiii]SS:HHHHS]eehwn9ZdSSO955@S@O@@@@@OPONNZnZ6?;4>OrmortL_lxxpuxdHSS@@@H@HH@HSSSSSllllxZ^hJ]lxuuifliHSHHH:SwulilewwO@H@@@@@@@@@@SnnZZOOOOZOZsZ;>@UZmomoro=[l',
    'lxuxzSS@HS@@@@SS@SSSOSxllxd^h]]lxx`fifi]H@HSSSs~xxlii^HH@H@:@@@-@@@@Sn~~ynbZmdnnZZZZmnrXnmromXjxuxxuusH@SSH@:@H@HSdSSSsxxudeh^ixullfileH@@SSdwxzwxukiSSSH@H@:@@@-@@@@Owwsnyysoss[syssmnU[bomomXuzzuauT@nd@-SSS:@SSdsdnndwdYeefxkli`ffl^HSSSesusuxwwudSSSSnnSS:',
    '@@@@@@@SZM+25@?@>;;ZmnmZr\XbmooXXmpkjajOuw@,--SSSSSSSSSdS@ZM^ehpullfcluuSHHSSslnlnuxusdSSdswsnS@@:@@:SSO;OO?415;?OZL@LEXZrmm[mLEU\accMD_lZ5,@-@@SSSSSS@@,O@@kf`gnggcjaQPSHSSSusninlwsusdswsssswS@@@@dssO5;OndnssnE@UZOXZmn[XoX1>m=jkkc_iO;55,,--OSSSS@@@-SSSHF',
    'QYQMA;;2)+HSSSSwusninuzsssustsos|~dSSOsdnZ<9;9MOdvynZOLmZ\[Z\\y[XXXLVuzzuS945;@@@5@@@OOSdSS@@HSZVPA?;542+)HSSHdndnennfnlppswstppwz|dOOssnZODOOdan~|yX5mZU[X\m\|bmvv\UbxzsHddO4?n@"55555OZsnddnnZodE9;42+"+SSHSQaQZddSeddusswpoospswzwsywwwpncabw~~nz||m=V[m\XL',
    '~VPmm$&\aQZSdSZZ;;EZ@,@"45OZdsy|dUZbbM;2222%HS@ZQQQ[nidSSedlspojsopswswwwswwxwwws~|svsy|4Nm[\ULL~mbX6 4vapwdO;;AMn|s\@"4+5O=@Zs[MV[[bssE5++&@S@QAE?bznddSdSisnontstswtwswpj_QTYcbwvjsvoo1E[\\L>>~mm[m>=XopapM;?;n~~sVZO4"?;4+OmPPEZsbntbo[;+5@MA?;9n[ZdiSSenbn',
    'jpojswwsuwugjQEAMP_tjjwvPt&VmmU>==~tPVmr*4mwpbnV?;v~||[OE@@@354yoPPMEM?NYVobz[EA4444VnMOZdSdnoPowd_bbopsspnj__EMYYpwwyw[PvXmm\X===~yXjmm6[rrtzz~sYzwzz;5?;@L2+Oyw[PN?>;EFV[VzbPXwoX[nZUOZndbmbVOywsgcgcjkkgf^QFR_jwwoboVXommm\L>6=y~1NNotrrwzzzzz|zww|n|@*1"1O',
    '\szoYVPEAEPRLbuVbyz~z~zZONZ\noZVVUZwzzzwwwwzwuwkggjwstbmmmmm\\mXL>=6y~U$Xmrouwx~zzww||z|z~>5@6n|sv~zoaPPEEP>Rvobs~wtwwoZZ@UZZmdXZPMOYbowwywwwwwopjwwjPLrmmmmmmXUL>66y|~==mv|yowzz~zwzwzzss|zssnswzzzzxjg_R[jzwoajztwvssNZZZOZZXZZOEA@AOYZ_ZYYQQFZ[P10=6Xrmmmm\',
    'UEL=66z|ztty|~y|vyzzwsndndSSSnwniiskknuwggjcxxxwb_ZwwwonbV>OZ>@N;@?9@9@A<ADQYQQZbb[P>>UXN>mmmmmXEL>=66z||~|yrvvyz~y#=QnidSSSSd~zzwdjcc`fjjjbkpup_jsvwpYYQOE=@@>5@?@?@AAMYntosb[YN>LUXbY;E>XrmmXNL>>>66|z|z~z|vryv~U/=NVZSSSSSdxjsxwujclppjaapcwzwpbjQDDAAO?4;@',
    '@ZZdnnnswwzmNLLNLL>NVYYa>=N>NrXXUNE>>=66~z~|z~z~~z|yUA[oXPdnszS@nMnuslYVaaaPRppYcTOD<<DQZnszs543nyssdZXLaN36>NUPXVVYVVPNEUN>EUNUNL>K===6z~z~z~~z~z~~o6K\Umndlwza<PYnlncMMuuajpkaYjjnjadjjnjdsZEZnnnn[U[P>MPEN[P[VPUUNL>LNE=4&&XLNL>>===6|z|z|zz~z~z~yUUr[NNdsw',
    'zzn?!;aasupjbsxpcpospjaaMAMMMME[Z[nsyswssssV?MPN[[[[[aVEEN[P400!0>LL>=====zzzzzzwz~z~z~~oXmmLVnknwzwpnsnYpsuspkkpwbEE66*0(311==Mb[[N?Pnsvoom[bPNMEP[amb[VUVUU==10U>>=>====vv|wvw|z|zz|~~~ym\[tbaYnwzzxuwuNQnppptoppb>00111)304>=LEE=00&1N[P?NNPZNNMP[Z[bV[[XPU',
    '[[m[>K>=6===~~~~|yy|zyyz|z~~~zr\r>>PPEbYbj[jNLjwwwuoajY;1EFQMAYN0*=EE6%=0!!4VbV>ELN[VV[obNN[bbm[m[mmX=======y~~~~~~~~||||zzyz~~|zU1>>0*=>E[stswutpsjjb[P>0=EMM;0%%1&0*#!=*&%*EE>[VPN[bo[[UbtmX>LUXXL>UK6====Y[boty|~~~~~~~~|||yw|~XV[tswvoppppbbjbbowpoaY>0!06',
    '//>QVM;6EYnob[>*>Vbb[[ob[[[omVK/3K>LLX>>L6===>a[b[[Zbotvy||~~~~~~~|~~r>*6[bb[[[otpoba[bVQPVYaYN=6Na[bn[PV=**14=$&[nV[oZom[[o[UUXXULX[=#&6=====[Y[abbbbomboootvy||~~~~~~vW[[V[bLL[booba[Y[VV[[VPPVbbbV=#16 *64%=Mbom[mbmV==U=3=NXL;XUL( /6=====o[[[boboommtmooo',
    'oootvv||~~~~~oXLXo[Xbooobbbjbabb[bV[[N==$&06PPXEL[XE00;>LKX=3L66L=6>>L=NXX[=6===[vyyrmtooooooorootoooootttvy|~\636UULUUjb[V[jobbabjN>30>0=[abL673/36>KLKLLU6/LLL=(/L\oXmmrmL6===Xm|r[\rvbortoootrorotrtotoootv|o[NLKKK77\ooX=EbbUU6.603(3LNN=#%30*67=66>LK>33L',
    'UP==XXNU>U6/NL6===mrrrrtmrototrorotoorotottrtttt~~m[mbbomU.(7KK.3XUL66>X[[N00/# 06=L=>>3/*1==73UPL>L>3//0(3((7====[UXmovmooortoooototoortrtotttv~~~tX[\[bobUXmLKXXmom[UUU[[U3=30&&33$3=K>1&&6/(>>>>63.3.0=*3K.3>=Xvy~yywwvwwvwvw~wP3((((((((((*((*(*//00000000',
    '10000010110111111111111141444441244499;;9??9??;41144vy|vyywvwvtwzzV1$$&((((((*(/(((*//*/*/*/000*;;00000000100101011111111111114?FRTTRIIIFD<DADA<9411vy|yywwvwwzzo6##$(((&(&(*((&(*(*/*/*///0+2558-)*0/*/0000000000000101111+;F```gg`^TTTJIDJIIDDD<8;vy|yyywwyz',
    'wE$#$(((&((((((&((&(*(((((&&*4211499+)%04+000000/00000000000*?`fgc_^_`c^TT^IITDIIDCDC8v||yyywzz[/#$$(&(((((((&((&((((((*++222")((/4;0&"+2+/0////////*//*///*=`g`c`_`^ITk^TTIRTDITDDTT<vy|y|z~w>##$(&((((&((&&(&((($(*025<-55?5"%(/1;9IG"((////*/*/*//*//*/(0Rf',
    '_`c``^`TT`_^IFT`TIIDDDTIv||y~|[*#$(((((((((($($$$$$&*+,2,5595259,"+149]hG,&*/0*///*///*/*000/?`^c```c^Z`TTT`TIT^^TDTI9ITyy|~y>$#$((&((((&$$&$$$$!%+2,855,",2"2+5@"5@C]hhGC)&/100/000001116;=;Rc`_`gg`````^^^^TTTTIDTT8FIy|~m0#$(($(($(&($($$((&%,8,25+0;52555,',
    '"""+"<OIeh]8+//00010111464;;;?F_`c`cfkdf`c``_Z^^F`^TITTIDI~~X$#$($(((&((($$$(/0+2CGG-2511555-@:@-5""29998:,+*0001161614=4;;?EAF__``ff`f`fd`````TIc`^TITIII|>##(($(((((($$$(/3;228]GG:9@5,258@H@-<95"55+298,"101166444=44;?>?AAR__`c````df``f````TT^TTITID9=#$$',
    '((((((($$$(/36?A5<H]]GH<,2"29@DC98@55"""5<H@:522614464;;?AJ^`R?ER`_````df```^``````^TI`_JI?<&$($(($(($($(.0=?A<C<:IeheI22"25OD5)9@<-5"+9ODHIC5,5<9;;9A?<]eieeeTM__`cf`ff`f``c``d``^^TITTTI99$(($((((($(.(6;A<CDOCCTile9-<59OIO5%5DD5"5OI@DCOH@9<H8<IDA;?elliee',
    'i`_ccfgf`dfgf`d```^^^Z`TII_JA2($(((((($($.3?A<@DDIIDDlx^I_`F4AFI????@5%1D<<<<CIJC<C8<ID9?9fxxlefilg`gf`df`ffd```g`c^^`^FFTTTD9(((((($($..3A?9IDDST`O*ATRT9D_99RT54?4M;+22+9<2)D^^HC<9<OICDI`lieilldg```f`fd`````fd`d^^^D9TTJRD$(((($$.$.0422<O<DTSkc&0AD<2;AD9',
    '?A1%0>apckZFDII0DilJIC<9IJS^OCDSildYkf`c`gfff``f`d`^`^^^TD<AI^I_((($$$.#.12,29OI<T^clp4=AA<42299+))%*M4MkMMR52_;;glfID@9<OT^^OIIT_QYkf`gf``di```^`^^`^T^T<FIR^II((($.(./=259@`^@DZ`nka>MF<925555"+2)%?<9A9042!&+14ckQDD9DFIIIJOCOTaaigf`df`f```T``^^^^TJIFTgfT',
    'ID(((((.1EA,59IdJDIZcxZ2*NYD54DC<,25<2!+?A9Ya<9)%+20EblTF5?TOIS^IITT`nlfd`f`fcfdf``f``^^TIFT^TJRIF/(/.$(>FD25AO^O@TTPnM2)5A9+2<C8"29A4%)4?PQD98"%9<2%>pxiDA`IITdTOfSTkui`ff`f``f`````dTT^JIITTTIIR//$$$6FD@25DISIDcj?PM9DD<<9<98922;;+++;2?D??95)2A5&*4MRTTdcO',
    'TJO<_`Tduigf`fcf````````^T^`TTT^_TTT(($09D@DT59OS^IQfaA9A@CD54ACC<88244;92559<<955)!?O+*11?PRAM^TTF8OdT^ulfd`````d```c^`^^``TT^_`TTR/49@D@IO^<5I^dI`Y99?<DD<22AOD<@925;455955?<<982)22))4;NN;42YdIODDkkZisi```g``ifc`d^^`_`^TT``^TTT5@DD@DFISD@IZTTnc99DOJOO95',
    '9D@C<85A9+14<M99DOA9522))+2222421D^QFDDOgnglf````df````fc^Z`^T`_^__TTT9<999AS^OIITIId_F959D<<<442AID<94?M9??;O<AA95?;@522,554992*1FIODDTI_nuf``dff`gdf``f`^^``c`^^^TTR<955AF^`IDSTAQlO55555<<555+9DDO5249??@2<D@A44@?OO922552DD5)+9DDD<dcOguid`ff``cf`c`````df',
    'f`^_^_TT925ADO^dOAkd5FQDFD<<<CC8992?DD<52+4?@929OMA5EPNOM92);95295529DDDDDZIawlff```cfc``d`gd`^``^Z^^^TT559555AO<AulTTQOF@<9<@<DD<59IOD<9>OZ9@9?O<9NdXOXdZ9+49A229;59<D@D<<<Yxsf`df````d`f`````_^^^^^^^T55555;5A9AuxiOFDD<<<<C<D<99FZTFD9EVOADODD@9>ZZLZyzF+49',
    'A94++4AD<<DDADOuxi`gkc``````````_^_T^^^^cT5@DOOS`dAMdnlaD<F<99<<<O99QSFDOF99549MM@FA21=Z?LZsN1;ZY<5)4?DIFDDODDQpwi`df``d``cf``````TTQ^_^^IDI@IDTi`AZ[duxT@D99<O<DTFQdcF@FOOA54;M@MM@?55?OO\nNP;?Z<5+9A9DQTDFODQTslf````````````^_^T^TTTT^J@I<@DSn<?snakukQ<<@I',
    'DDDOIZ_ZTQMAMOAO?@A<AMOOO;>UnoENE?9D@55555<ODDTQTZkwff```_``````_``T``^IDDIJ5C@CDO^<OllnZksT5<<9<<<9;MTZQOQ;4?MOOA9++9;A@@+;snK@>@>?<D<29<9<DDODQYpwk```````^_^^`^^^`^^TIF8D,<@I@JHCITdlngsF5<52<F<925Q^DFZZNOXN?@<)++;@M@?UsrZm?OZ55D829IDDDODATZcwsf```^_`^`',
    '^`^^^`^^TIJ_D<2,<CS^5<SD4MnukQIA859<8<A9DT@QZdbZnN=O9225;NOXdrn\snKOZ;AA559IC<D_QDQ_Qnldf``_^`_^T``^T^TTJI^JIC5,5@J@2DeSA89F?DO<9<<955DIIDIIIOMEM@19A24@?;EZrsrnynLNZEAA555999<MDDZadjckid^`T``^^`^^T^^^T^JDCCF9-<H95O`^TC:"+9<555A<895<D@D9<D9+*99554?OO94UZ\',
    'msyd=>ZE9MA5<<59<@AATQTjnsi`_^_`d^`^^`gig`ICIC8CZQD@D5<JOAD`I22MD52+9DD<5<<<D55O9")4@5)4@MA;EmL>ZrsZ>O\59OA<D<9859_i_FOcpskf``dcc``^cdl`^TIIC8C<TTZ`D<OTJD9II9;ATA55<<<<<DD<@DD@95;52+)4?514ZZ=KnsnZ=ZO1595<<9A@ADiuickZ_jkf`gg`c`c`f``^TJICC8:CQIS^<@``Z_<9<5',
    '1ATF955<<AOQDC<IO<49<59522552?EXOLdZZ>1O1*9OCC<5;Aiilll^ncTZdkf```Tf`^``^_JICCCC<FQQIF9TnS_nD2244?DA<52999FDOIDDF95+++@O95555@AOUOO?@114+5;@<<95;4DIixgD`ZTQYdf`T^T^^^`^TJIICC<DPVQQQ<5OTDDQ@+)+4MD9922999?59DO9<992)&05@<995;1*4N@4;;;1@O4"2+;Y?2MAcxT<g^O_Ya',
    'gf^^T^^^`^IIICCDDNPNFQF5;ADD@D<2%2MFA599559595245AM<@<+%)4992595"&$?@10OL;X;44+#6a24jFgkDTnTIZaYad`^^^^^`T^^JFFNNNNMPQF?ODA@D9A92PZA9<M<AA5595521AQ9992%&5<92+254)#?Q+$=?;;&*;21;FMPNAgOIl`IIT_YYa````````JIFENNNMEEMQQD?M<?dY9AMbsA9MFAYM555522545;?99)$4@85+',
    '+)+)$5A1$?OZZE=?16[ajjMTTDgnJSJOTQQQYYT_^_TQME>ENAEEMEMFQA244AclM?EMszYFDQZ955555552+4AZ<2+595524+)$%99+4bY?jxsZ4);>9;?II^fSJTTIdQMNEE>=>>>>=>EEEEEEAEMQTT;++4YuYAA9[xYaF<A<A<5C<5552MZFD9595551?A+#)@52;_F4QxxxpQ42A?+A^^^JJ`O<TT?==6666==;>?E?EE?AEEMQZF<4+;',
    'nxYPMAjujxQ<AFnj<<9995;Q_DD@9<5<9)3VM2;D@9<IT^IC_lxxk_iT5DJ^ed^f^CDI566666===>>?>?E?E?EAMQF<AQ?4YgM?APuxxzT<AQpcMA?5544MngsspjA55&&??Eswp_<8C`iC<_uuliiTAD`di^SfJHHH92036==;;>?>?E??EEA;MM99Mng?MYA4;bzxxxcFDYjQcxg95599FYTasjF95+)1&=zzxxQ55Duu@<ks`fiQ9AQ_ZT',
    '^TDJHC8<4366==>;>??A94?M=+E40?Z`d_PpuM;Vuiilxg?MawxusF?bbFDADFjpkQM5)14VxzxuiI85AQF8FcOIJDA9AFTTdIDH@825C946;;>??A<<9;?;0*4*1Qdfd_Qauuc9DIFRlu??Qbdjk_pxngigkgxzzYaQ*;nkkxzxii`C9;?<:<<9DOQM<ADDDICH<<""DeC<?<A<<<A???60*012?MT`gngguxxP254+6_YAMAMYncksakuudQ',
    'YkzjwzYPpfksxufiihfxfeJ824FYQFFFDOTD<DC<5"2ie]I<A<A?D^^I5//0(1A?QZfkslxx~k22AA?RVAADQapQTuuuuug?9EbbjwpPAYuagllle]luee]<25ATfd`dg_Z<9H<A522]iJA????Eei]]]5*0$.??MTdfisunjkQ;9RRLM<FQdgnDQuxxwulQ?EME>EPFPYpcklli]]`OC<IJD529fluulgT<<<?<5"2DD?;>;>E?AH]]hC+0.$',
    '?ODQ^dlkZADFFF54>VaFAEQaYAQuxxxullkkgggjllg_gfile]JC8<9DZfO<8"<uxxui`I9D@85224=;>?EA?6/1<H]J4*$$3AOOT`nfQTg_A??VxzxP;EFQTFPpzxufiulliuxlxliclie^ISI-25MTZ`T@@<,axxlie^DD9<<24=;????=1/*(/14400.$..?MFOTcdullljuzzxxQAacjpk[aux`Zsxzu`Tlxillif^TF51D@2";F^TZTI@',
    '"?ulieeJD<DD944;;>?>60/*00///*/0(.$$.=>MaiullluxxxxxzjguxuuluuxuFMgxuskAFiif^ID99<2%QQ<5"<ZTIdTD52liie]FA?A;464>??=1*/0/00000000(.$.../3NgluilluxxxxxxxxxpYlllulDAQdc`dD2Mc_QFcI9<<MaTQJC:<IIIA<22li]JF;6646;;?;=1//00*0/0/00000/(.$.(./3EgulluuxxuxuxxzxQ1Qil',
    'luT<9Ydksg25didgZ<9"9AA^feH<<OTDAA25llID=664=;??;60/*0/0/000000000./(.$..../PuuuuuuuuxuxuujM;_gilulO9<Ydgn9+ATID<<5"249kldI-5DOD<5+QliJA46;>?>;6///0/0*00/00/0003*(/.(.$$..$/cxxxuxuuuxupajuxsZTTZ``I<9DFI@"5@<<@5,229dxu^D<5555529llRFJJM;?610///*0/00/000000',
    '00&#/(/(/.(.$.$3IixxuuuuuuuuxzzucIOIDSTTD<<II,"9@5,2"25OgldD9@@<855<kui`ei]?61/0//*0/0/00000/0030$#6././.(.(...$/;^illlxuluxxxxukQIDD<DDIOI@H5"22"2555999@I<,FD<99Tilllie]H4/////0/0/0/0/000000(!!Et((./(/(/(.$.../;RfllllfgplllncgZTD<<9CDIH@")"9O]@"-@DD@9";',
    '9464Teeee]HHH8+10/0/0/0/0/011000& /Xto/.(/(././(..(..(.4IilliTTcncQaccZ`ZIF<<@C@,""<IHO-+9OI2"))+131;H]]H:<CC8110/0/0/0/000000(#!>otom((/(/(/(/.//.((.../;D^eeMEQQFQQ_ZT_Z`ZTOC<,""5@@CO5,5"""))0300/D]H-8<888520/0/0/00/00//$!0Xttmmo/(.(./(.//(//.(.((.(.0;;',
    '33=>NPQQQQQTZT_YQD<""288998,2"5"%(0/0//4]G<CJ85<5000/0/0/003/(!&>otomomo(.(/(//(/.//////////.(/../336=>EEMFFFQFMME?2""5-8-5,"5,)%///////9H99CC842100/0/0/0/*!%6bvomommom((/((.(//(/./////.///////./././336=>?AAA?;442,55@552+5")(//*////04104C<9D9+//00/0/*&0P',
    'vtoommomomyy~~o*###$&((&(*/*/0[>==6*=>>LN6L6Zndnsnd,OS,@sZ9OSOQzwzsZnnS<@@9NPMNNbb;w~zzyzyyzobRb>&0/000&&Uz~z6    #&(*////*/&>[=>=133>X=NO+EnsO"zwS,SS"@sOO@FnZsdnnjjdO,nS"AENOVntAZ~wvwvzzvvpj* &*/*0000&~[    ##$&(/*00//00[U>>=6EL>N6NnSssd@5ZOd:@S@Zsnznaz',
    'zZZnZwwnSdH-"?EPZoos[?zzvutzyzztp[&$**/00001=  ## #%((000/0166=[E>===NN=P@@znszzs~S5s-"nn,,ssZd@dFQzszwS@S@:-UENtnosb?szvpvxvzztpp*#&***/*00 ####$$&(0/0066=66>[>>>>NX4LnS,ssA-nddnZnOndd,,|nnS"@zs~wzw@Z:@-@LNmZooon?Q|zztzyvzzjb0&&$&*/**0###!#%((*/*/666==6',
    'EU?E=VE=E=Zsnsnd",@"~wO@n-@@Sszsd:ZwwZnssn@nS-@UZ@OobabMMzwyxyxvvzppN;;1&$&**/#!##$&//&(0366==;=LP6>>>>>PLOswwdn@S@d~sOOs-"sdszsdSnns@as@OOsS"5@O@,ob[ZZ?wzvpyyxvwtpj=EE>1(&&*##!$&(&$*0316===>=EXE>>>6N6EnOd|bsOZ|d-nZZ|S"dzwwsS"dzwZ@wnZwd@5dOS-@[Zob[Mvwwtz',
    'xvbtxtxb4ENPE6*&#$$&$!$0/0316=;===NVE>?PL;L>snss@zO,|S"d~dZsd@s~wnsnwwnd,swdss@@d-,Z[[nnoOMwwtxyvwbtxoxp=EEENPE6# ## $*/00664664=MPNNLEONL?Znz|Z,Zs@dO@nzndss:,yn-swd|sww~s@Os@wn-)O[ZbbjVMbputwuvtxytta6EEEENNP##92#$&/161166==>NNUOLNNEENnsnddSZdS"@SOnnS"Sd',
    '"n|@nnZzOSwwn@Fzdd-@@dV[YZbZ@bjwppojxywwzp6?>EEENP=M:,8&/10/0304=;>M>>XENZVOZszZZZndZS@@Ssnwd,-dZOO||s|zH"dwwZwzsd-"@[ZPY[ZEMzpjtpjjwvwzzx=;EEEENENJ")-+/00?OO?36>>NN>ZPENZUdssddZnsdnT-"nwdSH@@sd,@sdsd@,|znnOOwn-@@OPZ[aQOPvwjzMppbxwtppE4>>EEENNI,",/01V^IT',
    '^Q4=>ENLUZNEEZZdwvZSn~znZ:,|n-@wnSnn-?zssd,"~sS-@"nz@-@bVVZbZMQwpjjYouowptjbj1;?>EENQC,"2(1>P`^^T^d;=?NELVPV[Pddwzwswsw~wd@Zs@"~snwwdw~|zn@ZznS@@ozsS""ZO[YjZ?bwjapaQwpvxoppxV=;>?>NQI-,4/4;>Qnid`^dM=ENLZXZVV[nznn~tZnwwnS"dSOn,wszs@@~ns~ndwsZ~zdOS-@Q9Zn[O?',
    'sppjajYopwzpwvxzP4>AAE_J"5416;;>Mcild^da>ELVVVVPVdsndnsanzsdS"@d@d,swnsO9snd<S@d~nnsn,,-@OQQdYOLujaRajjjjpowpotx[=;MN?^C)864;=4=?YTnlkkldNLLZPVZXasnZnzwz~zO@Ond,,@b|yns~|sn-ZOzws@9w@@@@ZOZAOLowtjpubpaYpjtpuzt[P>4>?^-,;0664;=E_STkxunfdMLU[[[VVnssw~wzod5"M',
    'zd:@nnnw~~z~zszs@MznS<~zs@"@VOAZ>wwwwtubYbPjjzwoYojuxV=?^,5iF?;=;>E_TgEVxlZcnVU[d[b[[dswss~ZnS,"A~dSsddszznwns|wS@wndOO|nS"@Z@ZKmztxtjopppaaYwtj[jRoza44<"Ilef`TTI^`ZfM?VukTC`VU[o[bdnnsdn~wwn@@Oy@@@OOdns~~wsSSS@n|zn"dsS@O5ZN>wuptpppxzwV[aazptb[_Rpaa<"^i`d',
    '`JTTTITITTITT:8TnELZ[Vbnwnw|j@n~ndszZ:@OddszstznS":dwswn@,dZZOOV>tpojpbvptxmapoauupojPPpjp-,YjckdkgTT`TTISTIDHC`ss=K[[VsdOjzO@swS,O~n@SsSdwwsZzsd-@@szwsO,QQZZX=wpEuppajxboutbtbPmbpbNjYYj58RPVYYkuuuln`TT^T^J`lgxsLbbjtdOszsz~vS@dwd-?|d@,|ww|dSn@,@wsd:@@AZP',
    '6pxajtbpbajjb[xobjNNRaRRbRPb8<VEPPagdkuzxxukklgdf^TTinm[[bnsssswzdO:wzd@dznH@sSts-)O@5nd@S@2@[V>ppaRpkppabYajajtjvMkVjtYYpbp,DYEMPuc``^fgkuzzuukcZ^T^`n[KPbpnd,:sOS)O~wzndwnwn@"n:%Asnwd-5@O[X[wajjjajppR_jjppabppEjj[_VYbjj5cxaFkufC-,""",Rkpsxzxuud^kubUX[bS',
    '-,sZH,Zs|zd@s~~wS@zdSZn@Sd9@Vm[mwtYjjaaujaPYabjPaVpbRxob[[bjPPTkTITTC-",88CC^-5ckxxzzzupgsun[[\a@Ownddd,wwznvzZdowZnzsd,2AZrmZ|~wpjaaaajRPpjRYpjEpt[RtxoppptpjkTDI@--,<puiSjiH-CTgkwzwzxxxsindbmrondwdS,dnOwzdS-sn:"OZOOmtbNPoy|tj[RYjajpapYEYjRbppmbNpypmNgtj',
    '_I@:---,,22<gku^:CCI^^ggpsxxzl_`nda[mrnnZOnd@@wdS-ddSOZ[oyoP=4LZtzwbxbjRakpVcEFpYYjbto_NRtxRERbVD-8-)),5,,,D`^ZifJSJHIJ^``dgsuud^`daZbbtvvtttowvtvsvvromVL416=>[o|zypbgMpVaPjPcVjj[bxtpRjPRtpoRb8,",,5T^I^lf`:5Dii`f^H:CSJJTJ`klZ^HTiT@AAQZnbnb[[VUPE>>;=16=36',
    'NXn|zvopjRaYja_aPRjjcYppmUR[RNuoVY<,"p~~xJTiu"Fg<DkI,IJkk^TIIHT`dflS,2T<"20*1+14+&&0*0;EZQZgss16>V[szttpRE[pcPYMVYjbabb__pbRRE[jbR5,Iuu_cf^i`)"~ucuC-C,azlfld^Tdfkli-DeO,2$## # ##/>Qdnf`TIin;0;>UZrwttpNkpRY;NYxajaP_b>Ro_VxPEjbccC^J:8:IS^SHHTD8,,5:8`zld`i^',
    'S^kulkiiSH<52((*06E_`fTCIJTdxjE61=>N[owypujabR=YkjbjjPjbREjR[NRXcbR;x~_CII@:<:CCC8-<I:,,,-<kxld``JCHgli`JI:",8?EVIC^IC:CIIggY>=16>6EXbwzvpbRR>RxRajMYaPaPRbEPMMcbjaNgwjDIJICCDCD<<^zzee]-"")8gxli`S:Ilif`JH,""-8TT8C<C94;E>;1161==;NP[owtppVRVupYFRAEpYaajR4g?',
    'RPYbaPTjbcgkkZIITIIfixxJHeiH-,)"9ixf]:Jgifi^H:,""",52&!$$&01;6=;6;=1ELN[mwxvo>ppjPkY;;YuaQjYN;YNbbER[P9jY[a[jTD<fkI`fkxI--Jx]:,")"IlHCkiui`eeHC-,""""% #&*01=;=;==4=E>NVbwvx[PaaREpa+YaaVYbQM?cYajP?ja"Q[VVVb_<,FxaJfiuC:,,xziHH,)"5flH-Jui:<i]H:-""",,+&$(114',
    '=;;=;>>?LV[tpz[bcpENuNjaMYYYjPPpVYjjaFVY"DYPQPak<8InxYTilC-",Ixz^]eH89lf:,CllS,Cle]H:-""",,,+066;=;>>>?>EN[ttwtuo[P_aEupMYYMbYFpYPubYYYM"5YPPPYpDCI^uw`SlH-",-8xu-xuliue8,,C`xH,:iii]:::-"",,"2;?>==;>>>ENXbwpz[[jR[axjjQaaYpaYVFpjbYbjA)5VPFNVlODSJdxsg^H-"-]',
    ':,ligwjpufHC,B8ll:"-ieie]H:-,",""-,-@A>;>>EEV[twxXjPRbbjjY>YYapjjQMpYjpjE>,QPMPMPuI<^I^uutkB,":cJ:"glnlpuiSJCH,Hu]:",Oeiee]HH:-"""",,:E>?>EEN[bttjNRtR[pYPjajajbpNYjbjjpEPFQMPMNMlc<TII^upzC,,-lcIC"ckuuuk^]]:",Jx]:""<ie:HHHHHB:-,-FA;>?>ELNVbozVaNpLpp>pujbj',
    'VjwRpjYbpuu>=NMMNMNlnCISCIIlx:),-^xTS:<ksuxkS^]:-"-iiSB,"Hi8,,9)25959ME?=?>>EENV[owuV>pbR[YxojjYYuoapYMppPVV1=MMMNNllDJCCiC:kC",,CulfTCDkuuiT^eB,,,]i`SB,"^e-<H)%$&049??;>??EEEP[bttNRpbtpR[_PbYxwRaaYzj;03401>NMNMjkDI<C]<8<J-::Hk`ldTITgxkI`eH-,,HlQ`eB-Ci]C',
    '"85852;??>;?>?EENN[[spj[[xoUEXx=jjjY>6>*>=&31=//1EMNPPYQCC8],8<^]JC88Iclkd_TulI^iJ--,-QOQ`SHJJlC"-",,-,59AEE>?>>NNP[oxoNptRjb3pPRR>$####$&/016(&(1NFNQV_@C,JI,I`uk8"":CcuucZk`8del:-:-:QFQfeJ]e],,,,-,"")"5DMMNEEEVXbtuvxtvp>=RN=/ #&$&&(*/016$$$$=PNPVYCC-<l8',
    ',D^xlH,,C<`zugj_8JJu]::,,DFFTieSCe],,-----"",,-@TZZQPX[pxztuo_R>/###$%$&&&(*016=#!$#&NPMVYD::,ei-8CTul`CC<<cxupkC:Dlf:::"-QMFal]C-JHHC::8::--,,-<CS`ddbmwxuVjt/$#!#&!$&$&(*0316> #$!#0VMPYIC:,Cii-,8TuuiICDO_uxu:,IllH::,"TFMFge],"CCC]CIHHHH:--8-88HTfM/[o66/',
    '##$!$$$&$&(*/016;=$ ####>QPYT:-)8]ff-,Dilun^TITduzC-:ixJH:-,-IFMRfD]--8:8::;ADIHHHHH:::CJD# #####!$!$!$&&&*/0166>>&$  # $NQP_:,),JJiI,,Dillng_T^cuH,,Ixi]:--",IPMgIJe-,i-,:-%$*0142222+*&##$!$!$!$!$$&&((//0316;=?$$$# # 0QQc:""":H`YC,"Iinikld_dlI""-lleH::,"',
    ',IF_eCIJ9J],,:-% !!###### #%$!$$!$&$&$&&(&*/0016==>?$&$&# # =YcC"""HeQFQD,8SilluuiflJ"8-_uee:-,,,,IQiH:DFAD],"::) $!$%#!$%$$%$$%$$!$&&&(&/*00166;>>E$$!$$$  #MgH"",*?MMDQI,<Cdllabkk`-:-<xeeH-:,,,8c`J:<MA?9],)--" #!!$!$%$%$&$$&&$&((&(*//016=;>>EE$$$%$&$  &',
    'c]--% $1MFMYI-8<TdENVjiC,,,xi^S::-"-,JlH:<AAA?<]-)-:,! $!&$!&$$%$%$$&(&((*/01666=>>?EE&!$$$!$$# /J-)  !#*?FFYI888ITMNP[T:,8ll^eH::,-C,Je-9?AAD?9J-":--% $!%$$%&$&$&(&&**/001364=?>>ELE$$$$$$&$$$    !### $1EMQF:--I_NPP_H,8kl`]]:::,-:"-C???AAA?5CC,,--% $!&$&',
    '&&&&(&(/(/03166==>>>E>>>$!$!$$$%$&$$ #!#!#!##&/06EQIAAPPPVJ,RflfHJH::-CeC",CA?MRIRI9CC-,:,"##&%$&(&(*(*0011666=;>>>?>?>E$$$$%$$$$$$&$$##$!#####%$(4NE0>PPFCCR[gk:),CIDRTeJ,8CRTliefA?IH:8-,2##&&&(&/*00031666;=>>?>>>EEN$!$!$$%$&$%$$&$!#$$!!#$#$$&0611?PQ_RPP',
    'VaI""-FMMMR^JC-8CI]^^MFFI]C-,-,!$(*/000316666=>=>>;>>>EELE$#$$!$$$$$$$%$&$$!#$$$!$!$!$*//0>NRNPFPYT,",8AADFF_`]C:8-8CIIIRJeH""B-)&/00116166=;=;>>>>>EELEEN$!#$$$%(%#%$$$$&$$!#!$&$$$$$$&$(06EPFNRPT:,",??AMFFQ_`JI:<88--C<C]^8:-:8001616=6;====>>>EELNENEE=$#!',
    '$$(&#$$&$&$$&$($$!$%&&$%$$&$&(1EPPPFYI:,"2;??AMMFY_^JJC@C858888H8--B016666====>>>EEEELEEE>LE|N&##!$#$$$$$$%$$&$&$$$$#$&((&$&$&$/>RPMQTH-",16;>?EMFQY_^SJJHH8@C,"8:H;36666===>;>EEE>LEE>ELE=0y|o0!##$%$%$%$$&$$($&$&$&$$%((*((&$&(=QPFQH,""*114;>?EMPFY__TTIICC',
    '@8-2-5,D<DD<D?>>E>E>EE>LE=10*/vv|yN&###$$$$$$$&$$$&$&$$&$$#$$&(/*(&&6MQRI:",%/116;=?>AEMPQYTZTOIHCC8"",-:8-,-9>>>>>EL>;60*//*0vtty|o6&#!$%$%$$$&$&$$$&$$$&$%$!$$&/0/(/;NQJG:2&/01164=;>??AEMFRQI_TS<:8,-8-,,,>>EEL>61/*(*/*000vvvtv||X1($$$$$&$$$$$&$$&$%$$$$$',
    '&$$$$&&(&0=DTHC0011111461=;>?>??EMMFRQIO<88-,5;;==10*(&(*//0/000>4<?CCCHRT^_^^^T^T^TTQf__cQQ__aRcT^^J^JT`ee^JJCHTcpkjkpppjppjpjpjbjbjjjjjjbjbjjbbb[[XXNV7..7XXUX9C9FIIJTT`_^TTT^^TT`^QE^MTJJJ^cc`^JJ^`_F??RI;+<JJ_cjuabpkjkjjjjjjjjjbbjbjjjjjbjjbbb[[ajXK7...K',
    'U><8:^^R^T`_^T^TI_TTTRMM>Tc^^^;?_`__T^cEER361RR>3;R__ccPRpj_=KkRRpjjpjkjjjjbjbjbjjjjbjbbb[\U\K..EP58DIR^_^_T^T^I_TR`QFRcccc^^Rh=R^_f_^cRE_cccfR6ER___c_R_c_gR77NN_Rccjjopojojjjjojoojojbjj[[XWW7./D^__R^^TT^^TT_F=_Tgc___`_^^_^^^^__TR^R.3cR__I_f____`E(RRR>N_',
    '>=_^JDRRkpkjppjbojjojjjjojjjbb[VULK7_T_^`_^^`_T^_cFT`^`_DTTI^R`RJ_R^^^RF^^F__R__RMER_IIREN_RRRRcigg`R=R_gPU_jpopjjbjojojpopjojjg[VUK__^__^_^T^___c_^_TJ^T^T^^^`^JR^_^_JR=RRM3RACD3.RgfRRJRR^E`fcR$3ARE6ccER7cgjjppojjojojjopjjobgjVUR`_T__^_^___g_`_^^JD^f^T^^',
    '^^^^I^R^_RERR6=RIJJ8Ncgc6E_RFRR_c^RD>Rhc_c__hLLcckojjptjpjpopjopjbjjja_^`_^TT_M`ccc_^^_^_^^^RJ^_^RJR^^RJR^_JRJAMJhDG8DIRNEcc__R__``_hR=>c___gg__gcjjpkRRpookmppojpjpjj`_^TTT__T___^_`T^^^JC8&CIRJ^R^DR_^^JC8C]M?Jh=5C2h_R_cckc__R__ENR7.>h_R_RNR__gcURhRgppoko',
    'jpojopjjc`__^_Tgg__^T^^^J_^BB8IJRJR^J^ERhICCJDAhN=hI;0CGAR_Rc_Rg_RRR_`__N6=RRURN_gRkR7.(=hbpopopoojppojj`_`___cc_T^^FARJ_^B:]`^R^RJ^FRJ^JRCGJ^_fM=hADR843N_RR__RFR;R^R__hRR.NN=RRRcX7>>.._ckpppopjtpopjj_Tcj_Ycc_`R`ME^ReRJ]RJRIR^_^RR^^^JJ^`_cfhch_J/>>RhP__R',
    'P>J?ARR;RR_cR.=>R__Rg_.KhXNhcbg\kpoptjjtpj`_TcaT_f``^^h^^RJ^9ReRD^^^J^^^R^cc__`^R_cg_RRRhRRN7.RgE/_RRDRR^___kRLR_7R7>RhUKR_[_ggKU7ttjb_aopg_D?f`_`TR^TAARJff^^^^R^^RJRRR^^R^_e_=R_NcREhR7....7_ihRRhf_Rc__hRR_cX77=LRRk=7_RLcclL.Xppkk_R_pc_^^__`c^_^^DRJRR^J^',
    '^^^^^`^_R^^`RRf_(3hN6fRLiN37N=.NNLRi_RKNRiN.R[RRRRR.KhRhRKR7_RRcckklkRRp>LRRgc``_``_^_Tc^_h=;hR^^_^_^_hRJ^^c^^^R6L_RR`RR=R.RN7.>=.KR7L>7=NcRLR_RRRcE=kRR_PN3RRX_RkgjRbR_>_h_c`_f`_`_^_^^_f_RR^^`^^^^^RRAM_`^_^RD_RR_RRhN.3_RR3RRREKNRk__R7EcRNRURRRhR__cRKRRRg',
    'cRRKgcUck_RhRJ`^^^^_^_^_^_^^^^^`^_^`_^RR^^Rh__JDRRDRMRf_cR..ER_R_Dh_._gcRIhR7RRRRRRR____cc_NUU>cR[_L7gRgjk__RI``__^R^T^`^_^_`^`^`^^^^h`IRJ__^^^^DRID>cR_RRRNR=R_RA7>EcccRRfN.77RRR_UR__c_cR77.LRNRRhKLgmgkc_hT_^`_^^_^_^_^^`^^^^^_^R^_^^RR^`^f^`RRMRR`REARchJ?',
    '=7R=7RRcR[RRhK.RRRgR_RLR_R_ch7.7RRRRRRRRL.Lpc_^Jc^_`__^R^^``^^^JR^^^^hRJ`JJf^`^Ef`eD?RR__RR>__]GD>RRRRg_7L>7____77Rc_cLRU._hjc.7lhgR77UhL.Rlj_J^`_`_^_T^^_^^^f_`^^^___^TT^^^R^_/Ei^hRRcJRRR__`JGBIR_RRRg3.7>Rc_R=.R_Rhch7.RRcgRc7Kg77NhjNRkKgk_^c_^_^TRT^^`_`_',
    '`^_h_h^T^J^^hD9^RD>^````ccR6DRRRJ]GChRM_Rg_RkigRERhRRNRRcaKR.L__cLLRR7$Rj_URK3_gc`^TI__`^f__^^^J_^^_TM`^_^^e^IJe^?(_hIRcgIARh..R6^G_R?J^N7kcRPN3Rh__RRL>ch_KK>Rhc6RhbRK_RXcRRRRk_g^R^c^_RM`__DIJ^RJIJ/E]^JRJ^e`chNNhTIA_RJIR>RRL__`lh?h>.Lgc_=6R_K>RccRR_cgRRh',
    'RX_hXRR_gc_cc7cLPRRg_T__R^T=`ccIJ_`^`DDDR`^^R?^^f_^R_^^`cgR^IIR.7N_cfLRR_N3Lgc_kgU7.7=^gh_Rg77LR_RPN____cLRc_LRR.LR__cRR`R_`_ccccc_hRRIJ^cc^e^^`_`R?Rfcc_ggg_MRK$URiR.Rc_iRKkRNN_7LRhER^_RP_7>cRRcRRRcgjcLXRccRL7Rc_c__TFF=_cc_c_`RRIRD`c^cc^R^^``R.Rff``ccgR=',
    'MhKNiR.7i__RR7i_NLhRRAR^^R_cgRk_khR_gKhKRg_cR_Rg_R_N__cc_RJ_PRc`_^^^^^_Rf`___`^Re_`R^=.i`c`c`^_^RRR=h.>hgf_^RRcgkk_R^ARR__NRg_N.7L__ccX=_Khg_ccRckgR_gc_cRMc`I___^_^c^>/_`_^^_^`^`^^`E3`f`_Tc`RDh^^RgMRfRgi`cRVkgc_R^_RFJ_R_R__>.7c_gRLc.LRRR__hR_gkkccccR.3=D',
    'D6Rf^`_R6Df^_^_^^^^^^^eRMRf_fR_`^___fcg_^cL=Lccg7Lgc__R_kcfN.b_Rh_N7LRgRRLKhXch__ccc_ccgcccfR=6RREf``^`^^f_^^_^`^``^_^_hD?_cf`_^R=.Rcg_MRRRR7Nl_R>gcRRhc__=7.>hgg_NRRREh_Nhj_cggcRgccc_Ngcc_fR______`_^_f^^_^^^`^`^`R.^`eeRRiF^^RREEgccRR^`^`E_N7LRi_RF_ccN7RU',
    '_Rg7.RRhRgUR__cc_chcRcgg_Njc_gcf_hRM_R^```^_^^^^`^^eRRR3f^Tk`TREhieJI>i__TJJ__e77f.=7gf_RR^c_RR.R_K7=RRbg_RNR_R__ccccccccicgccgc_cc`RER_^^^`^J^`^`^^^R^^___^GBF`ERffMNk_gR=RJ`f=>g=UhRgf`RM``RN.7l7=hRcR____R_R_____ggkcg_c_YRccc_cc^=R^^_`_^````^e``^^_R`J888',
    'C]E3ffc_c__cReRJ^PRPR7RURRg>=hRh_P7=RPc_cRR_h__chcgcc__hc_gccc_YYgcRR_fhRR``^`^^^``e``e``^^fCB92GCh=_f_ccR^fiR^RIR_g_h[NccRc_AJJRRhN_kRR__IJcg___Rg_cc_gcccgccRNKkg_R=Rc``Re^eN3f^^R^``^``cf8GBGGHJ=_igff_=REE=^cgccR__RUckRGAJGJ]MNg__RRRRRR^fcgK7MhRc_g_c_gc',
    'RKRg_ggR_gREe_`eM>e_^R````^`gJBC8B8?;R`RRic`EN_i=Rfc_cR[Rg.RlJhG8GJh6EhakRCh_JJRJch77R_gcR_c__kRRL__cc_cceFEf^_T^h^``e^RF``cfJB8BCJRRRJR6_gffR`cffcgg_RRUg.7RhJhMCGCR_kggkIR`AIJR_RREgR____Rc_g_c__ccccRRR_h_^^`^T^^^^^^_ff`f]GCCh^JRJR]RPRRfN>N_ERRagcYRRc>73',
    '_h_hIG_.RkcRRfc_^R^`eEN^R_^R^___gcgaRgcggERP_g````^``^`^^^^````^fhRf^CDR^^RN___L.RR>cM_gggRC_Rc7EhRDRJ__ggREicfcR^f`_Rg_JR^_Rhg_gc_RXkgRRf_iP/ff`^``e^e`^_^f``fffggcf_ENhR7PRgE.EhR.g37k_k`Rfc_hgcR^hRhc_fRRk_g__Jcg_flg^R^J_cc_jg_>Egc_R^RR6=cf^^``````RT`^ff',
    '``fff_c_`g_PRf_fRERcP.l=.NNcgcfcckgcfEA^_^`gkR_Rcgc_`_f_7_RJ`fc`__jgRPR__c^JARR`cfc``````^_^`_^f`f`TRff`f`g_fc^RIh_f737NR>>L___gggak_6DJ^^fR>iHJ^cf_R_fEEENIcif___ggjgkccgc`_DJf_```````_^efef`f`FTTffff^R`fcfJC]Ih>.>.PKLRR_g_cggc`]RJJJJi=K]HJ^F_fR``ccRJ_hc',
    '`^RTRjkggkcccgRR^g```^^``^_`fF>`f`^T`c^DI?^RPiRJ^<^]JR7L_R6>lg_RRcc_cf]]JJIJhLM]H]JRRf__`ff`ffc_^_^_FgcPgjggciN6l`c`_`^``feffTFf```ikg]BC4CJRi`J`R^IJJ7RgR_RRNL7RR7KE_f^JJCJJNR]CJ^MN`i`cc^`cf_`f_ffgcg_gcggggRRgcc_^^`fe````ff`f`gg``]B882G>ikc^eR;INRgc=>hR.',
    '3Nha_RN3aiJCJJ^ifJIJJRf_==RfR^ccRRR```ccgggggcgggkcc_^_``````T_`gfcf`JIT]B8GGC=Rhcf`_i_cc>RR?RhD.>gR_^hX7Re^hT`cffMFeicEMR^^IJIIfffPE^kgkacgcggkkcccfRJie``f```g``cc`JI^]8GCJGERfJ`fff`fR==3RGJhM.Rf`fNE`fPNf^^^^i_fYRPNlhRJ^JD^c`c_^^ggggcgggggc_c``fe```^``c',
    '`g`RQf^^fiJ8DCGD=h_Tff``_hRDR;hED]hRRfffRRePNRJRCI^ccR7_RRRR^^fRhgRcfif^ggjgkgkggcc_f`fff``f```c`gI9`^^iffDCGDDChfRRPMe^^^ehJRRJJC^^^fgcf`R_fhTDJJ`^cRk^RDJF`fRi_K__R_^RkkkcjgPggccfc__```fc`cffk`^e_`fc^f]IJRGRhfeJR3c`Je]^JDRC]]^J`ccf`R_J_fRD^e`fccf^]I<_IC',
    'ReNMI^DJ__pkgP>cV_ggccf^R`cf`ff^T`FRfT>_fR^eh`Jhhi_cf^TRce]]J]]]IIG^``i_>cfffIIfi``^`cf`fff^DDR``_i^D`^_^gjggV.7_kcgcfc`fffc`_ID>FNNiM_Rc``f`iR__Rc^`^JTi`]HG]I]I]R_Rf__`g^TfIefR```^_f``ff_T^`f`^_fffRJR`gjccNLNkgccfcfcfggJJ`e=?DNeAF`_gf^`iIJg>^`ee^^``^eSH',
    'I]JfFRTJ_^ff^<3Ri>E^^``i`c`fc`cMc^^J^_ecRR^fggck_._kjcg`fffcg`IJIRDERcfFD`TR`^^``^f^f___RR_`i`JIef`gTJICI]ffff`i_Re^I`f_igc__TVg`DRCJ^`_h_D^jkgkcLRkccfcffgckf``JIMEhII]cRN=`f`^`f```f`T__^gf`:]TcfTT^^^^``_fc__^ee`^f7=^^PRRcgg^JhAJ^`RT`F^gjgjgkggc_fffcfggk',
    'ff`^hc^JRTeMJ``fifefeff`_RRPEg`fFIYc`IHf^eJ^````^^f``R_gPR^^__cfgg^e^RJhR^IDRigkg_Rgcccfgfggfgkkg^CIcf_`_RJJeefi^f`ff^_^^fM>YfY`iT^^f`J^`^`^fi`_c`_``N_J^^;^f_Fgfffe^]^_^``DRikgjgcc_ffffgfgfnkkgJHIJcfc`RJRDe`f^`ffiJ^ff`if`IDYeIeeeJ`JIf`^`_>==R>^`f^He^4J^T',
    'fc`gf`^`JJ^`^RJckkppkgffgfgg``gpkpf`TJJ^Rg^H]E6i`ff]^^``fff^>geDRi]GAD^IHH^MNNF>cNE`eJIi`^`eeIJ^f^cffc^hT?J^`IR^kgkkggggfgiggffkkgk`^^eTR`g^^fcfeffff``ff`f`Mce^`J^CAFi`C^`F6I`R^ReJ^`^`f`f^TII^^If`_fc^JRJRR`R`kkggggggi`^fgggkggigeeIJffiiifefffffdeifie^^Jf',
    'eee^eDIifg`^f^J``^^]^F^^``f`fc_^I`^Jf`gfc^`eRJJ_^kkkgkggkff`fifig^`^dk`^IH^TMggf^```ffiefefde^I^e]ee]eeeffffe_^`^e^]``^e^ffi`ffIJi^4```cigf^R__Jc_kkkggfgfckig`kg^`J<`icCJHCRcigc``fie^edefff`Tee]]ee^TN`^^ieQIJF^]^ee``eTT^Dfi?Ffifffcfgkkgcgg__cggkgggggikgf',
    '`fi`JHCTgieJ]Jeffdfffffee^eiffi`OieieediT_^]ffe]SCH]]CJ^e`f`^^^ffi^eff`ffg`gkgccRT`ckkgkfkgigfffdfgiTTi``ffeT^^eiiifdi`eSJiffediiffeneTfPMcc`id]]]H]JH]ee^e`^J```fic_T``fgfgppkcFRJJkkkgkgggffgfffgfkif^ef``^^edffffif`]Siefdeiieiid^f^TD=RTfefeS]]HH:HS]e`^e^',
    'f^`TePR^^^^`cgjpw_^e^Jkgkgkgikggif`fiif``f`f`Tfeefff``ifeeeeeefeeifiee]eJJJ]]^^fiifee]B:-@]eeSiifSefiieIJ]^^^gppwg]D?^kkgkgkggifkiifffi``e`ef`i^Seeffefiidl`Siidedie]]HG]]JHG]J`edffSH]B--HHef`e`ei`^feJDIIJ``gptpJAJ^kkk_cikgggiYQifff`e^eeffeiiifiidieiieiei',
    'die^eS]GHHe`^JGBH]Sii`e]HH:-HH`e`efifffieeJJ]J]`gjupeJ]ekjkc^RTigk`FAif`eeeee`effffnidiiiiediiiiiffeHJ]SeeiS]J]SB]^JffeS]H:@SHeieeie``i_T^e]IAJ^dkptfHHegkkkgffcfk^De`e`e`eee^Riefiiiifeifeiedfdinie^T^eiie^^]SHHGSHeideSHHSHeeeSJif^`f`Fe^eFA^^^pppkS]fgkpkg`',
    '`ggkf^JRffeeeee`^ff``ffiifeiiiiiefiiigiiT^e^if`eJ?]HHIiifee]]e]``e^^eee`fffJeIJFe``guppf`kkkgkg`ckkgiifc=MiTefT`ffi`_`iieideidiiidinlldeeeJ<]e^Je`^JJ]`dgiiA;efeeeeiefefikfM^R66fcTcpupjkpkjkggkkigcgigfE_RMc`R`f`fi^deZ^fiiiieiiikilie`eJHHC9H]I<J^eie_Ydfd`i',
    'e`e`eeiefefffcT^f`fcQkpapjjpkgkkkgcgk`fgf`iiDRf`efFcT_`ie_`diiiiiiiinif`e]]]G]:C]GHI`^^eIT^eefeefe`e`efe`fff``f_ggckgcjjjpppkkggkggkfgifgfffee`ff``fR_`iefieiieideiikifee]]]GHCG]HGe``ee``e``fe`ee`e`e`fe``i``f^fcggcYpjppppkkkjkgik`gggifg``fffffeiifffifffei',
    'fi]enlifee]]]GCC]HCHGSe`eiiee`e`ee`e`fefe`f`e`fffcggggkjkpjppppkkkgkggkgiggfff`ffffffffffifififeiieeinie]]e]]JCH]JDCH]Jff^eee``^e`J`iedied^```f`cfkgkjgjjjppppkkjkggggfggigfgfffffiiif`iefiiifiiiiinliie]SeeT?I]ei19]HHeiH^ie`eSee`effieie``ff`ikcckkkjkpjppou',
    'kkkgjkggggggffifg``iif`iiefiiiiiiiideilke]]eieCI6JieIJ]]J^i]Seieeiff`fe`ef`ffffgnfkgggkjpjpjppp[pkkjkcggggggg`gfiffigfiiifiiiiffidiilinieee^ieS]I;`iiJJ]See^Ieieeeiiedeff```^dffg_ggdcjkppppotpUkpkkgjkgjggggffigiiifiiffiififdifiiflnii^^eeifeJeERi_^De^eieii',
    'effee`fefffffZ`igf`Tgkkjgppjppppopkkkkkgjggggkkgigikikiifffiffiiiiiifinlie^eiiii`]_LLg`fieTffef`fieff^`ffffiffg`ggggkjkkppppopt\ojkukkjkkkgkgkikkgigiiffiffifiififiidiii`Sf`eiiniiV6NE=T?Eiffef``ef`effifeiig`gfggknkkppjkjppuWbpjkpkkkkkkgkgggkflggffiifffifi',
    'ff`fidfQYlffiiiigikig.gNa_=fffffief^`^eeefii``gcfgggkkpkppppppoL\pjjkkkjkgkkkkggkgkgiggiiiiiiffgiffdigi^_ifgcfginkiiZNP33aiifdeiefe`ee_^ieeffffcgggnkjkppppptu\bpjbbkkjkkkkkkkgggkgggifiillifffifigi`fiJIfifggkkgkn``ea_Q_idfeefeeee^F3D]]]J`igkknkkppppppptbX',
    'ppopKVpkkkkkkkgkkgkkkkkkiiiiilffikgfififf`^flikiggpgeTDJ`g_li`fi``ee`R>J^J]JGJ]^^kgkppjppkppptXmpb[LUXkkppkkjgjkkgkkigigfkiiiifkligigfiiFT`illkkgkki`IJiAQ_iifife`^eJ=A?DC]J]GHJT^kkpppppppopouupXXbX3jpukkkklkggkgggkfgilgfffgfigfgifgi`_fllllkkpki`fee=liifi',
    'ie`^D???1D/;8I]JJ^^TcppppppptptpjU7Ub[F9jkpppkkkkkkkggkkgi`ffeiiigigfifiiiliflklllkkniiii>Yiifdeee^D]/6AhhCRhG]JCJ^_RkkpppptpopjXKUk[.96agpppiglkpukkfgklgfkgiiiiikfiidigiidigigiklplffidclfiifee^e]hRD60hhJJ^hRC^`i_jpppppojpj[[abg7.3.cgjgjpkklpuukkllkgggkk',
    'gfgiikiafikiQcicgllluljffgilfigiie^e]]]f^hRhJ^]^``^ffckpppptjpobjjcbcc...$ggggkpkpulplukkkikkgkgggflinf`ciigkiggQckfkklknlkikfiiie]ee]e`^^J`^_RRf`fgggjppppjpjjbab_cU[>...ggggggjpplpukelkkllukjgkknigiiginliiil_ViPYkkkilikfklige]eee^^^^`__f_Rgggggkkppopjp[',
    'Xg_aabNE8(//``cgkgckbpupuklllkllkkgkigggkgiiffgkikiikgfkikikggniigfgeGef_e^_`fgkgkgkgkppppppjjjYV_a_UE/28::Ac_``caackkjpuupplplpllkkkggigikikiililkilglkikkiniulkkffe]]ffff>_gc_cggkpkpUbjjpaaVRXRRXR0$+8-1\cc^^ccjjakkjjppuuullullkilkkkinilinlild`kkllgikikk',
    'kluikif`e`fg`ggkkgggpjppbbbkgj__Y__Rah;$/$3..r_ggfc`ccckkggjgupuulkkkkkinikleinilinllcdlkllkiniggkllkifdigkkfgkkkkklppjbjkYj_acjcYN_H,..)KWU\mccccfc`___ggkkkRgkkpkllkikkikidllliiiilukikllnikkkkkupikkkkkkkkgkkkpjXjpjjcjc_aa_RYPRJ$$..\tmmrmgc_TT`f_Tfcccgk[',
    'gkgkYklklklkklllknlnllllkknilulklkslklnlkkkkskpgppppXXkjgca_aa__R___^5$.KtvormmopgcTTfERgRfc`cflkkkgkkkkkklklslllllllnlslkkkkupupkppppkpksupupusjbpkjkggcccacjRRRRG1&$.Wm\X\UXXXpklggcN.NER`__^cfgkkkgggkkkggkpkskkuullukupklulpuuuuuupulpppppppakjjcacaccj_bg',
    'R?FJ-$.KULKKLULUNNNPajigRERM>T`cf`f^_f_fgikkggkkkggaULYlpppuX[jkpppkjU[pjkkplkknkkpggc__ccgQYc_cR??:)3>>=;;>;;;444PNNPjgkcR>?_RRT>Rc`T^_c`gidgggagkgk[_kpkplpkjjkkpjjb[[jkkkngkggccZTSgcd_A4"2Cf42C26;444112++++"+VVVVVVakggfRFTFNR>^f^^T``^cfcfccaYjckkgkkYak',
    'lkkjgajjLPlgcgfcccc`dca7FTF_*"-BB,&211+++++"+++"+"+2VPVPVPPVjcgkg^TMT;Digcn`Y```^c^cYY_gkggkgabkgjcgkcggfgfggg__gc`YYTO61HCH:,---*41++21++++2+2++22+PPPVVVVVVVVaajgf`F:dg``__ff`fdf`e]fgRfgdgja``d`f`f`iffg`edc``ZQE>8-54H::"$5@14221212+21+2++++++2PNPPPPPVVV',
    'VanjnnadcfcgTT`QEPY``SdfiY7cfcQP>Z`TiZ_YVNO^ZQSHSQIACH:@:H1":@54;+2412121212+2++"+2"+2PVQPVPVVVVYjgjaa[jpjdkkgccc__T_THgac>N_ZQQOTQZg_YP7E.63)?,HHISHH@::54;?4;54442++++++++++++++++22MNPPPVPVVVVYdYYYVowtppklnikgccaP-Sefc^FQH;D<,Sf_^M$3./32L.:SHSAIIMA???;9',
    ';45442444+2+++1+2+2+2++2NMPOPPPPQPQVVVVVYatvvvwvwspsjrrUSe`df^eS^PPO@H`cTOYjYYd[[XOdQFMAE???;;5;5;4441212+1+21++++++++2+PMPPPPQPVQVQVQVYQVbsvzywpbYaaabsnssknsonllnpodupjjptkjaYQMMAA???????;;;;4;42424412121+2++++++"+2MNMNONPQZPVPPPQQVQQQYaaYQYYYQQYTQQQYYQ',
    'YanjaaYYjYaajjYAA???AAEM???????;9;5;5;4422+1211+1+++++2++2MMNPNMNMPPPPOPPVQVYVYVQQYYYYYYQVQQQQQFQMAMMDAAAA9?AAAMMMMAAE????A??;;9;;;;;4441121+1++++++2+++++MNMMEMNPPPOPVVQVQVQVQYVYQYYYZQYYQQQQQQFQFFFFMFMMMMAAMAAAMAMMEAE???;??;;;54442424121++++++*)+++++E?NE',
    'MMMMPMPPPQPQPQVQVYQYYQYQQQQQYQYQQQPFMMMMMMMMMMFMMMMAAE?????A???;4;544442421+++++++++++++++2+MEMMENMNMPPMMPPPQPQVQYVQYYYYYYQQQQQQQFQQFQFFOMDMMDMMAMAMAAAA?A????;??;;44224121+2++0+1+*++++++++EMEEMMNMNMNPMPMPPQVQVQQVQYYYYYYYYYQQQQFFFFFMMFMMMMAAMAAAAAAEA?A???',
    ';9;;;;5;422++1+1+++*+++)*))+++AEMAEEMMNMMNOPPQPQVQVYYQYQVQQYQYYYYYYQYQQMFFFMMFDMMAMAMAAAAAAE?A???;;;5;4;44412+220+*++*+*++++)+EAEEM@EEOENMNQMPQPQVQQVYQYQYQYQQYQQQQYQQQYQFFFFMOMMDMAMMMAAAAAAE?A???;;54242142198++++*+*+*+++++AEAAENMNEMMNOQNPPVYQQVQYQVQQQQYQ',
    'QYgQQFFQQFQQPOMQQFMOMMMAAAMAEA?A???9?;;;;444541++4+*+*)*++++*+)+E?AEAME@NMMMNMMOMQVPFQQQQQQQQQQFFYkgc_TQFQQFQQFTFFFMMFMMMMAAAAA???9;;9;;54942121+++0+*+*+**)*)*+rLK=673333///////(/(/(/(#(6#X\>K=L\XXUULLUmrX[\UNXXNLNUNLNLLEL>==6666666vXK=33333/3/3.////((##',
    '#$3y~3UK$33/333333./.$$$((6>LUUUUUULULLLL>>>>>>>LLrmL7\\/3(((.((/($$$(K\L#KL.(###  #$$07>UUUUULK3(##  #*6LVUUNLL>>======LLrrU=myW(UrK$6K($K\#=|mK3$#      !!&06=LUXXXX[[mm\UL6/#  #/=UUL>===6==K>Lmr\KLX\Krrv33|=#UvKK7$## !!&*036=>UX[X[X[[[\\m[mm[XXXXLK/#  ',
    '/=L>===6==>LmrrL=m76UUKv$vr.LKK30066=LLUUUVUNUVX[\[\[[\[[mmmmmm[\[\[\UK3###3=>=6=K>Um\rX7\U(7v3r7L\UL=00;UX\XXXUNUNLUNUVXZX[X[[[[[[[[[mm[mm[\[[ULK/#$.=K>>KX\[rmKLm3/rLKWLK600=LXXXXUPUNLEULNUVUVX[V[XV\[[m[[[[[m[mmmmm\XXXU7.(.=LEXX\mrU=\m\KWUL=01KXZ\XXXPUU',
    'NNL>>LENNXPXVXVX[V[[[[[[m[[m[[bmbmmbm[[NK6.3=E[\mr\K=\WUL=6=UZ\XXXXOUXPNUL>=;==>NUVVVXVVX[[[[[[[[[[[[[m[[bmmmmm[XUK7.6\\\mrLUWL=1=XZ\\XXZXXUUNNUEEE==46;LOUXVVUVVXV[[[[[[[[[[[[[m[b[mbmmmZXULKX\\m\WUK;6UZm\\ZXXXUOXNNLNELL;==>>NUPVNXOXVV[V[[V[[[[[[[[[[[m[bb',
    'mbmmm\XUX\XWULK4KZmm\mZ\XZUVUPUNNELE>>44=;LOUUOUXVXVX[V[[V[[[[[[[[[[[[[[b[mmnm[\XXUUL==Zmmm\Z\\ZXUVUOUOUNNEE>>>=;>LNOUUPUVVVZX[[[[V[V[V[[[[[[[[[[b[[mmmmXWLK=L\mm\Z\\Z\XVVVUVUUOLEL?=;=;44@LUOXPVVVXV[V[V[V[[V[[[[[[[[[[[[b[[bmmULK=UnmmZm\Z\ZXZXVVVPVPUNNE>=4',
    '614==LOUPVVVVV[V[V[V[V[[V[V[V[V[Y[[[[[[[bmUK>[mm[\[Z\[[X[XVXZUVPUOUNE>;64646@LUNEVPXZXVVV[V[V[[V[V[[V[[V[V[[[[b[[mLUmmmZmZ\[[Z[ZXZXVXVVPVUPNE>>41116LOUZUOXVVVZXZV[Z[V[[[VV[[V[V[[Z[[Z[b[[U[o[Xm[[[[[X[X[VVZVVVUOXNNE>?6101+;LNUVXVVVXV[V[V[V[Z[[Z[[[V[[[V[[[[',
    '[m[bmmm[Z[[[[Z[ZXZX[VXVVPVXNOUOL;=41+0ENOUOXVNZXZ[V[[V[[[[[[[[[[Z[[[[[[[b[b[mb[m[[[Z[[X[[V[PVVVVVPPPNNL?=;=;=?E>LNNPPXV[X[[V[[Z[[Y[[[Z[[[[[[[[a[[b[bb[[[[[[[[[Z[VVVNVVVPVOXPNEE>@K;@K;>@K@LPPNNNPV[Z[[[[[[Z[[[[[[[a[[[[[b[bb[[b[[[[V[VXV[ZVVVPVOUPPPNEE>>@=34;',
    '1>?L?NZNNOLPV[V[VV[[[[a[[a[[[[a[b[[b[b[[m[[[Z[V[ZVVVVVVONVPPEEEE?E;>=;@L;>OL@UUOUNPENNZ[[[Z[b[[[[[[Z[[b[[a[b[m[b[[[[V[VVV[VPPMVPPPPEEME?N@K??L>?>>LOKMVUVPNONPPVV[b[[a[a[a[[b[[a[b[[bb[[[[Z[[VQVPMPPOVVPPPNOLE@LNLOL??>@L@>UM>OUOXVUPVUVVVVV[b[b[b[[[a[[b[b[bb',
    '[[[V[[VVPPPOVPVVVVPNNNENNN@UNNO=4=>U@LO=UPNPPNPVVV[VVPV[[[[[ba[b[[[[Zm[b[V[V[VVQVVQVVV[VVNNONNEENN>ENLL?L@KOLUNNZXVVZNNOXPVV[[[V[[b[[[b[bab[b[bb[[V[V[VVZVV[V[ZPNMNNNNOLMNNEL@6>>;;>@E9;????NNPXVVPXPVV[V[[[bb[b[b[b[b[b[[V[[YV[VVVV[VVPPPPNPUNENNOLE>E5;51@6;',
    '9;@;9??@;??NOUZXVV[[Zm[[bbb[b[b[bb[[[V[[VVY[YVZVV[VPXOU@XN?L?;5X\N5;>;451;;??5;;??@=;ENVVV[[[b[bbbbmbb[b[b[[[[[VZV[VVV[VVV[V[XPUNE?;@>?@6>?454@;;?9?O?;9???N??@EV[Z[[bbmbmbbb[b[bb[VV[YVVVVMVZ[V[VVVVPUOE??;;4=>;+44;;;????E;4@E?@;;??;??P[mmbmbobommdmZ[b[V[V',
    '[V[ZVV[[[V[[[VXEOL?5??4414;2)55";9?;@E9?EOE???1";?AEZV[oooooonmmmb[bVV[[VZ[V[[a[V[[ZXVO>?E@>E@;??2+2124;;@>?E@NONNNZV>?NN@NEPPNmnoooorooomb[V[[[[bNE[[[Z[[[[[NNE@EN?;;;;"12+"15;???@E?EEMMNM;M[ovUMPVZ[[rvrsrsoooobm[[[Z[[VEZb[[[bmVPONONE?;5?54;?++124;@EEE?M',
    'MEMNO>?MENVVEPX[[msvtvtrttooto[[[[[[b[[m[[omZVPNE;ME@>??;L[=)))+5?EMEOENMEONNOPNONZPPNPZ[bvvvvtstttooo[[[[bbbmo[b[o[PNVA?EME;5;?;4+)+2444@L@LNOEOLEMENMNM[?0N;M[m[tvyvvvvtttto[[[b[[bmb[bm[ZVVP;?MM@;45?5225)+"+;??NM?NEEO?MEEMMNV?4NO>Vbmsvyvvvvtttro[[bbm[bo',
    '[bb[ZXZVPMEOEE?@E??514+)+25?EOE?EONNMNONPPONVNE4?P[Zrywvvvvvvtttbb[bbmb[b[o[V[PNPV[XEMEMAE@;++)+44;??EEM>NNAMNNAMNP?MVVNVVXmsovvvvvvtvtt[X[m[bm[bom[[ZVNOVr[MME???>;"0+45454;;;=60(6>OEMNONMPPVVZUNmotvywyvtvvvv[[[bmbb[om[Z[[VVVNPP?E???4??;5;;4;44;;41>166//',
    'LMNPPPVNONXNN[tvvvvvvvvvvv[[[[[[mmom[[VPPPPME?E??;E;;???;;9;;;;;?;;;>;?64>ENNMPVXVV[mZtvvvvvvvvvtv[[mm[[bonmn[VNNMNEAEAEE??A??????;;944;?>;6466?>;;=MNPZV[[nmomtvwvoyvvvvvUXXV[mbomm[[VPVPM?EEEAEMEA;;E;?;?????=;;;;61=;>>;=EENUP[[mooorvvttvvvvyvL6X[[XmomZ[V',
    'PN?EEE??EEA?ME?E@>;;??;??;;=>??E;>;>?E?EE?UVPN[msvsvvvvyyvvy30XUX[mm[[VPPE>;EN;NM?E?>ME?E?;?;;4?>???;=>;>;=?>;>N?NNP>>[vtvvvvvvvvwvy3[XXX[mb[VVVVNPNENPMEEE6EMME????;?>;?>;>?;>?>;N?;=;ENLNN=LZmrvvtvvvwyvyy[XU[b[o[[VVNENNVNOE>4?E4M??E?E?E???????>??>?EEEEEU',
    'NENNPXZX\[ttvtvyyyvvyyX>K[[XmXVPLE>NLON>NEEEE?=N;EE@L?E?>?>?E??E?>E>;EEXNPPPNV\V[bomvtovvwyvvyUUU[[m[X[PNNENVU?=PNOLEM4>O>?>EA???>?E?EEEEEE?ENENENELPVV[X[mmorotvyyyvy[\X[[XmV[PUPVPVV;ENNN?N;>EE?EEAN??EE;E?=??EE?EN>EENEENPXXVX[[[m[movvvyvvXX[\[\b[VVVV[PEP',
    'NMPP?4E?;MEE?EE;EE@L@LEA>;>?>ENEE>E?PNXNKLUXm[mmVmvyvvvv[X[\V[[XXVNVVPVPENPVN=EPNNMNA?;4>?LE>MNM?N>EEENVN?NP[UVXE=>U[[NXyttvvvyy[\[[mb[[VXVP3LZX;>ENN??NOEEOU?EOLE?E;?NEEEM>ENVXPPVXVV[V[UUUmXboomotvvvv\[XU[XXU=V[V=/KZ[NEE?1=EE?ELOEENMEEE?;>OEEN?=>N[VPLNPU',
    'PXN[[mmmtm[[mmormm[\XXXX[LENE[V>>VENE>;4EENEMELM?EME(6E>?L>ENP>?EE[PLNXNUN7LXm[b[[\Xo\[om[[[\[X[XVVVV[VVXVENE>LENEOUEMENE?;;1=;L?;>NPPEPUVUPUN[XVX[mo[[\m[m[[omoor\[[\m[bXX[XVNNVVVVE>>>EXNP;NONNA;;>?;?NEA4P[LN[NXmLm[[Xbmomom[[m[mmmortvX[\mo[X[[UPUVPV[VXV?',
    '>NEEEEEU?>ON>;?EEOL?N;UVE?[N[oUro[b\[m[U[mbm[b[Xmmtt[\[mmXXUVVX[VVUVVVPNOUM?>6=P4?NEAN?>EU?;?N?PPZ[EVm[tt\m[XULL[[mX[[LXbXmoX[\bmXUUVXVP[NPNV[N>NNNE?;MNPVNMEM?1446NPVV;U[X[m[[ombX[[XVb[[[XXXUb[mmm\[\[m[[[V[VUVNNVV[[PPPUNNENVENMNEEE>00?NVXNEP[[mVNXm[[[\bm',
    'o[\[mmo[bmmXmomXX[mm[XUVXVU>VVXVb[[ENVOXPMENONMN@;?ENPPVV[P[[[[X[[\mvt\bm[[mmbmmob[mmmmmX[\m[XXPV[VV[PNVXVNENVUVPPPNNNPUE?EENPUPXVN[m[mmXLVmyvm[[[[mb\PPU[\mrmmm[[[\[XX[XNUN[VEVVUE?V[PPNNPPMPNMEENONNNNV[[[U[bmbb[mm[X[mo\[mm[Xt[[mmmmmm\[[\[X[XELNXVNEN?PVPN',
    'EPEMNPPPNNEMNPN?NXVXbXU[[[[[[PXbm[XXV[XXbom[mmmm[mm[X\[\[X[NUVVV[VE;>NNVENNEPVP>?NPN?>?1>Zm[[[b[m[mmm[PXmXLV[m[Xot[\mmmmU[mm[[m[[X[XVV[[X[bobX[V[PNNPVVMNMN>=LE?L[X[[mmm[[[[boo[[bmor[\bmm[momm[7U[mm[X\[\X[[m[[VP[m[VPNVVVVVVVPPVVUXVZXV[PUm[bm\[[m[mmmm[[\[[',
    '[\[\Xmmo\m3KL[m\[X[[X\Xb[VXPE[P[[V[[V[VVXV[V[VXVXV[[XP[[[bor[m[[mbXVo[XX[[m[bmmmmm7/7LX[m[X[\XU[[[[XV[[[[[[[[V[[V[V[NX[[[VV[o[NV[[[X[[[[[[XV\[VXVm[[mmm\mmU7.=LX[\[\[XXUb[[[m[[[[[[[[[[[V[V[Xb[V[[[XotNVX[XPX[\[[XVXVXV[m[mmmr\mmmmU737KX[\[[mXXU[[[[[[[b[[b[P',
    'UV[X[VPXV[[[[[[rt[N[XXb[[[[[XV[[bmX[\mmmmmmmYmU7.3=UX[\[[[XUbbbm[b[[[mPX[[[V[[[[[[V[XV[mm[[[[P[X[[X[[[[\bUL[mmmmmmmmVYm\K3.=KX[[\[XXLmb[b[[b[[[[bb[[[[[b[X[[V[X[[X[mb[NP[m[[X[[bXLXm\mommmrmVQY[XL7.67LX[m[[XU[m[[[XXVbm[[[[[[b[[VXNX[[[[[b[[om[\[[[m[m[X[m\bm',
    'mmmr[KVVVZm\UK.36KLXb\[[UVmb[XP[[[b[[[[m[[[[XNNm[[[[[m[mm[XVXUX[[\mm\[\mmrmU3(VVa[o~\UL7.3==U[m[\XN[b[[[[[mXE[b[Nooo[VV[[[[[[mm[[m[[XUXX[mm[m\mrmX=./$YY[Z[~~tXUK3.37=LXbmXUU[mb[m[[b[[bVXo[m[[[[m[[[mtm[b[[[[[Xmmm\mooX=/.(# Y[[b[b|~~r\UK3/36=LX[bXXb[[m[mm[',
    'XbobXU[[[[m[[Xbmrm[m[mm\\[\moomU73./# $/Y[Z[a[bowvwmXLK..336>UX[\XUbbb[[[mmm[NX[[[mbmV[m[b\[m[mbmmomXL33.($ #$3XY[a[ZbZ[abbw|m\UK7..336KPXXU[[m[mbbm[NPX[m[mbmmm[XXmmmmmmXL73./$$##$7\yya[ab[a[bbbZv~rvr\UL73./33=>LUUX[[mombX[bmbmmmbmbmmmm[XLK33./($###$3\y|',
    'yy[aaZbabZ[bVv~|||yvr\LK7(.(.33==LLLUU[X[[XXX[XXXXLL=733/(($$# #$(6XrvrrrvaZ[[Z[[baaZy~|y|v|ystm\WK73$$.(./33367=7=7=37633//./$$$$## ##$1>PPNNNNNPY[Y[[ZYa[[Yv~|y|vytbtsttrm\WK7.$$$#$$$$$($($$$$$$#######  $*;EME????;?9?a[Z[Y[a[Z[Zo|~~~~ybnoonosttvtmm\WKK7',
    '...$$.#$$$$$$.$### &1>ANM?>?E?>???EAY[YZ[Z[Zb[aYZtyyobboooonoonontttttrrr\\XWUKUKLLK>===>EMPMME?>??;??;?????YZVYYY[Y[Z[b[ZYZabbnonooobooob[d[aaaaabaa[Y[VVVQPQPQQMNEE?E?E?>?;?;?;?;?YVYY[ZYZYY[Z[abbbbbboonononojnX[babZ[ZVVQPPQPONPPPPNNNMENE?E????>;;;;???YZ',
    'VZVVYVY[ZY[a[Z[dbbnbooooonoobVbdb[a[ZVVZPVQPPPPMPONMEMEEE?E>?>;?;????AYVYYYZVZVYY[ZY[a[abbonononooonbbbbbZb[aYVVZVVVQPPOUPPNPNAEEE??>;;;;;;;;?YZVZVYYVZVZY[Z[ZabbdoobojoonojonbbbbaZ[YVYVPVQPPPVPNPNMNEME?E??>?;;;?;??rK3333333.3/3././/./(.//(./33333////3//K',
    'LLUXUUUULK=3.$###(6LXXXUL>=>K>L>rX737.../../././.((./($./33.($#    #33>XX\X\mmmmo\XUUUK7/$#  (6LUL====K>rmK33333.3/./(.(/.(($.373(#    #$/6LUXmbb[m[bmombmm[[m[mXL73$# #$6KK>=KLmrU77333.3././/.(($.KK7/$##/3=KLLNUV[b[b[bbbmbo[[ojmoombmXLLUK3(#$#(=K>K\mm733',
    '..3./3../((3KUK/033KNUXNNE>LNP[VPmb[bbbbbbbjmbbobbbom\m[XK73.# (=UX\rU73W=./.$(((7KWK3/1LXXVXNNLL>=>NVV[Va[a[[bbbbbbbjmbbbbbbbjmbm[UL7(##/\\m\7/rrK$Lm73WUK3*3LXVXPPUNNE>>46>PPPaaP[a[bbbbbbbbbbbbbmbbbbojommXU7.#XX\rL.LL\3\rWK76/1LZUVNPUPNNNE?>41)4VVaNVaaa',
    'babbabbbbbbbbbbbbmbmjbbmm[U7X\\\\67\.7KWK=31UZXUPPPPPNMEE?=4=+;=PYYPYab[abbabbabbbbjbbbbbbjbobojb[[XXXX\mK.UKKL73=UZ[XVVQPVPMNEE?>E40?E1AYYYabaabaababbjbjbbbb[bbbbbbbbbob[XXXUXmX7KUKK"LZX[VQQVPPOPMEEEE>;=*+*;VYa[a[babba[jbabbbjabbbbbbbbbjojbobbXUUX\\KWK=',
    '>UZ[VVQVPQQPNMPMEE?>?>*)+>VabVYabajbabbjbjajbbb[bbbbbbbbbobjbjUUU\WKLK=LZVVVQVQQQPPQPMPPMEE>?>041;NVZ[[abbbbajjabbbjb[babbabbbbbjbbojbLUXWKKK4O[[VVZVQQQQQQFMFPPNE?4166=>P[VbbbYbbbbbbbbaajjbbbabbbbbbcbbbjbojKLW7L==XZ[VVZVQYQQVQQQMPPP?EEUVVVVmZ[QZQZZYZaaaY',
    '[ajY[bbba[bjabjbbbbjbojbKKKK>KZ[ZVZYVYYYQVRYYYYPQPP[[NVE;4?AMMZTQTTTZQQQQZaYaYaa[bjbbbbabbjojojb=.K>UZVY[YYYYRYYYRYYQYPY[bVNA++4"1+?AOcQOFTZTQTZTTIZZTQaabbbbjabbjbojojbK3=UZ[YYYYYYTQ_YYYYYYVPbEMA;;;4++)*4OQScQIZTTMQ`Z_ZTTTQZTYYajbbbjbojoojo7KLaYYQYYYYY_R',
    'Y__aYYYVY_FFFDAA94+&&2OFI^Z^QTQMIZ`Z^adTZTQO_YQaabjojoooopKLVYYYYYYYY_YY_YaYY[aFTTQIFADA;+*)&+<<F5IQQQYQcZ`YT_QZTYZ_ZZQQYajooopoojLVYaTYa_YYRYY_aaaaYQTTTICID88A94+%*+AD<<<TFAMQ_YQQ_QYYQ_cZ__ZQTadjjjooooVYYYY_YYaYaYaaajVYICTTTJIII229544+))<IITTTFFFTQTAQPQ',
    '?QFaQ_Z__ZZaajaboopoVYY_aYYaaYaaYaaV?_`^T^ITD<DDD<1))))4@I99ATFTA;PMN6(66P_ZTZ_dcaa_djdjjoooQYRYYaYaaaaaaaFDTgc^^IJIHD88922+%*;<ITDFDA>63($$(6=/EY_FY__jacjpYajjjjboRYYVVYVaaaaaaQC_IIJTHH:::HID2))2<I@CSIIFF6(>;/6NRckR=EYF__aRRVYVPaYanjjoVYP[YVYYaaaaRITc`I',
    'JD+C^HCCI85DDJIJHIHFDDF1Pick_gc_k_/(=MYccRRYPEPkaajjnoY[Y[aYaaVY[PN_^I^^^JJI]JC:CC8CCICCCCI<DFFRc_a_[R__N333=?EF_EP_cP_VgaYjjsYY[Yaa[aabPMgICIICCeJ:ICBBHJCCHHDHSIHSDFc_Rk_bcR__=((3;?=1ERNRRcRRaaajjnVYYYYaajjVDT_HJDJICI8CJIHBGJJ]^JHJCIIDDFk_RjpuRRRhN$$3;;',
    '??EMRRNR>>RRYajjVY[_bY[jVETgHIAIJJC8IICIIHBHJHJH]JHH<T;EkRg_bpRRRkR/(/6;>;?EMRREER_PaadjYYabjaab;R^TC9;eJJCT^^TJIBHH]IHJHHJSTD2aRRRRpohRgghN>6;>DEDRRRRRRRc_YadjY[a_baj>;_`J^CJe^]JJ]JJJJ^]JSJCCCS49IEcg_cRRpjRRcbgR>RRRDE;DRR^RPERTZ_acYYabcbP4FR^^]^eJ]JJSHH',
    'HH]SJH^C:H^TDFFR_j__RppRcR_hpRE61AR?D>;ARD;AMRQTZcNY[_b[64_`JC]]]^JJJ]JH]]HJJSHCJS^_R_RRRkRREpt__RjgL/3((E?8E9AADDDRFAMFTZVYa[YP4DRJ:HJ?DeJJJIJJSCCIJ^HH^T_gcc_RgpcRctpRRh[h.(($3DRD44DD?RDDMF?QTaNVaabNERJJ^eR<IJJI9I^e^ITTTJT^TTMRRRkRkkkRopuhR[Rc_>($6R;;4;',
    'DAD8FDRAFTZ_>[[aX4A^J^JJ^JJJ`IFgfcc__R_`^FJ^aTccR__bppth[jRh[hjh3$6;;;8?D;DDDRI9MFQZ[aaaE4C_^^T^^JJT^_ccccR?RR___M_?TccjRRabjpccRgRcRjgRE3/=41;D?R9DRIRD9FTZ6Vj[3M_IIJ^``^`TJgg_cRD_hRcRhR_=Fc__YYaapkRR_cRRg_cRR=11D6;D;;RDDDFFRDQT(VbE*DRJ^^RJI^T`cupgRRkupl',
    'hjbRRRFF_QZ_Yapk_RRRR_ccRNRF?;RJD8;4CRDDADTQQ_3[aE;RJI`^^JJ_^_jpgckul_j_pgRhRAR_`QTYQYk_RRRhRRggRRMRD64DDADDRCDDRFRTQT/Nj68DDDh_JJ_`_ggjkuxpjjcRkhcRRRRE_`dYYckgRhXcR_kRL>A?RD;8?DR8;;RDIAFQTZ6>j38FR^__JI`_cgkpkkgjkp_RhbRRERhN>R?RkkkRR_RR_ckR61DRIDRD?8?D;8',
    'RDRDFTTZ>UX64RR_cc_JcccpuppuRRRgRhRRRchjgh_RPkc_Rg_g_RghRRE6RIFID9DDRRCRD9RDATYYLbV>ERD_ccc^_kkpujouphNhRbhRRRcg_cRck_R__k_gghmRRRR?DDFDDDDDCCRCD?IFDFTZ3XXNc_c_J_c^_kxppkpuvlcphRjghRRcRRhXphRggRgR_R_R>6RRDDDIFIRCDRCRDRIFFT_Z3XU6?_cR_c_ck_pupujtkRkRkbhmgR',
    'RLER_Rr____gkkcRRRNDDRD<8DDDIIDCRIDDRDRTQYL[L4DR_ccRfgc_jpppppxjhgkRRgRRRRRR_RhRR_ccRERRRRFM;DRA4ADIDDIDDDIIFRFYZa>[R8;RR__cg_ccpkppuvpp_pghRRRRRRhRRRghRbRRR=EME?DF?RDRDDDRDDRCDDR9FRTTTaLbN9DRRaRcccggjkjbxkRkkbt_RNRRRRRRNRRkb_XRcR;RR9>RAFID_RDDID8DRDRRFQ',
    'TYZaLbU4hcb_cc_kkgggkppcchRgpgRRhRRRRRRRRhm_NN>AAIFDII;DRADRDAD<ARDR^_TQYTaa6[bJ_PR__g_gggjgpgRkkRRRkpRRRRRRRRRRRhbb_RRF_F2A?AFMRRRIADRRR^RRTTTTFQaaL>m6PVa_jgcgggggkjpuggoRhvlRhbhmhRhRRRRR__^^ITID+ATFF_T_F9III_TDITTYZYaa[3UKPcR[cccgggjccjptgvuRRkkvcRptph',
    'RghhRp_hRTTOTQ9D?DDDTIRDRRIT_RQI_acdaamUKVE_RRcgc_gckpkcgpt|gRcRhoggkuypppmRjp_M^TSTOIQTFFAD99ITTTTT_QFQ_aaadao[UUEcRUjgccggkkpukcpxjRk_pRjgcpukghRhobh_TTISIQITTTAT?AQIQTTYdQMQQYdaaaobUXEgRNcccgcgkkkk_pgpggkhmggRjpggbRRrRhR_^SJOTOMTZTTQIIFIQQd__dYYaaajaa',
    'jbXULR_Rkjgcff^^pkpujg_gppR__RkpcggRgghRR_TTSJSIMFFT9QIOFOTTQFa_ajjdjadbob[XXEck[Rg_`^`fgggkk_ckpkgmc_pcjk_RmhRNR^TSISTTFADD<TDAFIQZMMdYYabjaabaoojXU>Rp[_R^`^`g``fckgggpcRRgpkjh\p_o_Rc_TJSJTSTFQTOTQDADQTYFYadaYYbabab[poXKXNkbb_c`^g^fff`c__pcjhRR_mkjptRRh',
    '___JSJSTTS_O;?QaFMQZaZaaaadjabdbabLbpbXX>_p__gc^gff`^^TRgpgmjhRRcgjtkhE=__TTSTSJSTZTM;FQZ_Z_aZcadabdababa[6Lop[XUUp[R_c^`fff^JichjRhoc_kjgkpR__R_TTTSJTSTSTTZTZQYQYQZaaaaaabaababbN>Utob\NRjbR_JI^ci^H^gkjjk_pg_RcRRg___TTTIIOST^TSTd^ZcZPYQaZadabda[aabZbupLU',
    'o[b\Xkk[R_`kgf`^J^_`cg_gkjRghjhc_T^^OI^T^S`SFTZTaaaFQZYaaaaabaab[V[bpkc[UpU=XRpg_^_^_f`ff`e`ggccghjggc_g`TTSTISS`Z^TOQTZYZdaZYZaabdbabbZ[aabVjulR\b66X_gc_RT^fgiff`I_f_^_gg__R_c^ITF^dJTST`OQTZ_Zaadaaaaaa[a[abb[b[b;bxu\7\pXRURgjRfT`ii``fJ`ffJhchkfcR_ATTTOT',
    '^STSdQQdadadaaaZaababZ[bbbabbb;;txR=7Xto[L[k_g`cfc^``ffgf^^i`fiR;DRFId^^d`d_cQQZaaadadaaadbZbbbbab[[bo?;;UjlEEUmpbR[R`_kgTcf`icfgf`kf`f^IR^d_fZ`dTcdn_ZYYZacbdaababb[[bbbb[bo[?E;4RpK3?R\pm=juggkgpkcQ_kiiikifffgidgidF__Makddgaadadjajadbabdbbbb[bnLX??;?4NX=',
    '>E=XpbRbukjkpkP=MullkikTYlgdigdggZIQZdgjngjjjdjbnbbbdbbbbbbb[Umm?;9;94AjU363LmmRbpVjpppakulc_glYQkiggdfZg`^nggdgnnndjdjjjbdbbbbbbbb[XrX3?;;;;9;?XURN/7X[Xa[jpupupkkFdj_Qcknkgdg_Qdpkdgdjgnkjjnjjdojbjbbbnm[mm6.(;?;;;;;??R[P63>7U[jbVkupkkkgklpkpkkkYgjdgknknj',
    'gnnknjnjnjjjbnbbnoom\K(..(???;9;???>M[_7KK7>UXV[upppgjkjcpkjknkkkkjkknkgdkjjjjkjjnjnbbont[L6/..(#(???EAE?EMM?m|ULLK77LLXajjupspjMYpYaupjgsjjkdkngngnkjjnjbjosso[7/...(###(???MEMMMPPAt~|rXLLK737KUVbkpupappjpgapklnYVaknknjpnjojtpno[=7..33$###$7\A???A?EMMNAv',
    '|y||r\N=77/37=KP[opuuuunjuskupkslppususpso[N76..3/($###$7\vy?AEAEMMMNMMy|yy|||ymXLKK77337=>LXV[jjkpjpsuuspnpb[VU=33.3.//$## #.Krvrrr????AANMPMN|yyyyy||||vr\ULK77..337=KKLLLLLLLK>K=737PK..($$#   #3UryvrrrrA?A?AAMMMAP|yyyyyyyy||yyvrr\UWK77..3......./......',
    '$$$#$$## $3Uv||yrrrrrrA?AAEMAEMAP|yyyyyyyyyyvyy|tjyvr\\WUK77$1=...$$$$$....33./3Lmvyr|||rr|rrrA?AAAAAAE9P|vyryyyyyyyyryyvy||~||z|yvmjpmXXXWXWWULUUUWKKKKK777K7KWKWWWUU?A???AA?AAEyyyyyryyyyyyryvyyyyy|||||~~~~~~~~~~|rXWUKKK37KcKK....##$$$..KA?A?A?A?AA;r|ryy',
    'yyyyyyyryyyy|y|y|y|||||||||||yrrr\r\WXLKfG2pK33.$$...(33?A?A?A?A?A9V||yyyyyyy|yrr||||||||||||||||||||y|yyyyrvrr\ohhpWWUK.7......A??A9A?????;[|||||||y|yyr|~|||||~|~||~|||||||||||||y|y|yrkhrvvvvyyrrvrrrA?<???@???@?;EVPXy||||||||~|y||||~~~~~~~~~~|||||||||||',
    '||||||||||y||||~||A??99???@???A???A?r|yyyryyrm[mbm[[[[[[[[bmmorrrrrrryrrrrrrq\\\\r\rW\\Wm\?99?9@????A?@?A?A?vyWrrrrrV[ab[a[YYPQMMAE????A?A?EEEENLELEEELLKLK>==>=>L9?99?;99?@???A?AA?r|vryrrrYb[[a[bb[YVVVPQPMMMMMMME????E??;?;;;;;;;4;;4;;999999999;9??AAA?9t|',
    '|yyrymVaba[a[Z[YVQQPPOPMMMMNMMMNEMEMNEE?;E?;>;;;;;;>9?99;99;99999???A9r|yrrrrmY[[[ba[a[YVVPOPPMNMEMEAEAEMMEA?EAE?>;>;==;644;99;999?99??9?9AAA9Vy||||rVVaa[a[b[[Z[VVVPPPMPMMMEMEAENMEE?EE>?>;;;;;;;=;9555595;599??@??E@?M[vrXPQ[Y[a[bZ[a[VQZPVQPOPNPMMEMEEAEEE?',
    'E?>;;>;=4=;=;;//(((((((((((((($($((((/(/6$LLU>>L\XX\X\XmrL\XUXXXXLNUUUNUNLNLNNLNUNNUPU./.(.((.(((.$($(($.((.///6.&\mN>LL\X\[\[Uv\;LENXXXXUNUXNLNNLNUNLN>>L>NLL0((/((((((((((($((((///3=/(=UXLLLEUELL[U\v>>>>>L\\\XXUXUNUNUUPUNU>>LLNLL3//(/((.((((($$(.////336',
    '.(=6=>>=>>>>E>>>vX=>>>>>EXNX\XUNLELNNLLNLL>NL>NN6333/3////.//./3//33363(0=66>>>==>LL>L>\v=>>>>>>>>>LXNLL>>>LLLNLE=>LNUN>6333333/330/303/33163//66363KUULLLNLL>NyX>>EL>>>>>=>==N>>>LLELNLLNLL>N>>K=733333/3333336633//3636366=LLLLLUNLErr=ELEEEEL>>>>>>LE>>>LEN',
    'LELNL>=>>>63===66766763333/33663633633>LLLLEUL>XyN>EEE>E>>E>>>=>>===6===>>>>>>>=>>U==6363330033336663333036113=XLLUUPLNrm=EEL>ELEE>?>E>L>66=6==>=>>=>K>>>>KLKLKKK>K===6663330310336333L\XXXXXXmvXXUNXXNNUUVUXNUPLEELELNUN===6>=66=>66666631333333300303313130U',
    'L\X\[XX[vmXXXXXXUNUPXUUNUUNL>ELELUL=K6K>=666UK=763333333330033331333300X=\\[XXXmrXXXXXXPUXUUUNUUNNL>L>LLLNNLLELL>=>LLK>====666331336331333130Lm=KZ\XXXmm\XXXXX[UXNNUNUPUUULEL>>LEUXX[XXXXXXXUL=K6767666633333331330//\L=KX\XU[mrXNXXVXXNLLNUNLNLNLLLLLLLLUXXXX',
    'NPXVXX\L>===663333633331303/6r1r31LXm[orvrm[[m\VXNLLLNLLNLNLLELLELEU[VUVXX[XX[rLKK63767666331300(/*/mmULyL>X\UULK=733=>LUUVPUNLLNLLNL>LELNU?EUPLN>EELNrX>LvU3133330333//\r\1rK\063&$!$(*3>>K=3($%#(3LUPULLLLLLLLLUU\X\XXUE>U==omLKr\UKv\06X//mL/|KrUU6*)%#!!)4',
    'LP[mmoottrmU3(##*4??;;;4;;;;???;;?;E???>mrX=XULUrXr/|U$rm(mULK*&)0>EE>YbbbjbjbbbontttoX=(#!)5<5,2,2,5,,,5,555529mrmKLm//r7r3\|0ry7LL61EUV[Zo;)+?[jbjbjbjbjjjootoXK/$#&5944;=;=;;25555599mmrX=mW6X\UX6|r\XK=6NZXQVdP>?;;PYojbjbjojooopjbojbU=3.$(UmXK%$=UU>;255',
    '59\\rmKK\|LrLr6mWK=4NZXNNZVPE1?E?V[jbajoojopopboojbjbmm[L/(LX4!*KX\m\X>998\\rrUL=L=KrvLUK;EZ[[a[YPPEEE+?;Pbbaabjpoptpoopooojbjjoo\L.==4\Xm\\\\XK>A\X\v\LL6=36KW;EZm[aab[YVEEEP;>E[ppbjpttptptpopojooobojopo\K3UmrommmXK733\\XrrULKKK>,?Udmaa[aaa[PPNV[[aaakacc',
    'cjgjkoptpooojojoopjjobmU7=/Lm\\omL #XXX\r\LLELEOZd[bbbaYabjbjVYM5ARRccc_ccccgggjptpobmmjooopjjb[XK#$KPXXm\U&\U\\mrUUUUNZbYaaYajPbjjaRA49?4MR_ggcgkpgjgcggcgptb[mppoopopj[\UKXXXXmX=X\X\UrvXUKO[oabjjYYjja_c_RF;94D9R___c__cgcjkbkj_ggpjpooppopopjbUKLmm[momU\\',
    'XUm[KLNZbjjjbjjojk_<TRTRR92;;RT_RRRER__R[RR_jjc_gkptoptppopp[X6Lm3LootLX\XXK=Modjjajjbokc_^T_RIIDA+8?JIRRR;6RcR_RD_RRppgjgjpptptppopoVU7U[Pm[oX6LmULUbjoacjjbpg_^__^TIDDRRRhFARRR__/#ERRM_ggcLRkjgggkotpopoppobU=\PNVbrmLKKLbjjjjjjopcc_J^JTRJRRJIDMR1RR_ghR6N',
    'RR_>N>R66Rggjpjkprptpoppt[L7>LUV\moKL[jjjjjjbjcT^JT^R^J_^RCRhR_RRcRNE_cha_R>036h>/RkggpjgptppptppmXKEE1E\[U7PbpjajjpaccJJ`^^^_JfhRh_R^_hc_R03>MRjRRRhRRRRN>>hRggkktpttppopbUK?V[m\3L[pjjccajg^IJ^^^^^__RR_RRDR_RR=300/R_bgDR_RRRhL=ERhR_pppvtptptpp\KL\6rL3Ubj',
    '_jjcccc_T^_^f^`h``^RJR;hR/ER660>h_RXgRX_kR__hh__cgR_uuvtpppopbU7=>t37Yjgjjjocc__^^f``_f_`ch?hcR__?RR>1>hbRRR7$/NEh[RL_R___hRRpyxttppjpXKN[\.>[pjpjop`IT`^_hc^_JRhE__kcchgREhR33>_hbgN6$((_ghLR_hR_RcR_yvvttpppbL7mL(>jpjojgc^_^`^^`_^hc__hNRgcERgRRkN6ERN=ERER',
    '*$Eh[g=/Rkgg___gpxyxttpppU7N3/P[[jjpj_^R^`fc`fR_i__cRRhR3RhR>gRR=hR(EhLRRR_k_hkRR=RRh_h_kvxvtutpp[7>$3bojcjp_RTT`_J`f_R__h__RRR$EhcR_gR>>3RhbDhRRRkNRRRR66Rh_c__cuvyxtpppbKK$3bpbjppg_^`g__hc^^h___hc_RD_c>>ch_RhRNlRN_bhR=NRgRRRhR__g_fcpxvvtvpppL7#=XbjjcRgc',
    '_c^ccR^fc_c____hchgc=Rh[hcLRRR>R_RX=RhbRl_Rc_cRRfRkpktxvuvppU7#=V>[gaR^RRfchc`cfc`hc_RR_gcERhRcRLRERhEhRc>RERg_h_RAhgch__`kupuytvtutU3 6pbXpj_f_^fc__`f___c_hg_gcRRRRRch>6h_c_cgh_RhRc_cch_gcg_g__gkpuvvxttuU3 6tpcpjcT_`ffccc_hccccRRgkR_h_ch_chRh_cg_RRc___h',
    'chccRRchchghpuupuvtxvuU3 6=>[jRRc`c^fc_hc_ffcc__RRfc____R___cgRRkhb_gR__kccgkcccR_ckgppputxttpU3 /33VjRR_Jgfcgg_RcfghRghRcch___h__Rh__E/RRRkhjLEhcgh_hggcDcckkputvvxttU/ 66=xj_k_fcgcfgcfchgkgcc_c_cR____hgRLRR36R_NNhRl__cgccchk`__puppuxvvtpK/#>NLbpgRfcfccf',
    'cgc_fg_cg_ghcch__hRR_NRh_hhkgRR__NRRhcchcgccgkkptppvxtxt=/# NX=pgR`cfgcgghkgccIh_Rc_cc_hR_gR>h_____RRhRRRRRhccccgcffggkpuuptyxLX7/( 6LVpgcfgcgf_cRcgfhakE4_hch_g_h_hRc_h_c_Rc_RhghRRcgg_^_fgkppppppuvy/L336 6N3abgcgcggggfcgccgg_Jgcc__h_c`cfhcc`h_gh_DccgkRRh',
    '_`fgcgkkpupupvxt3L$7L >V=VRlg_c`cfgcghRcg_ghcch___J^``RRR^__fc_gR_iRch__^cifccgjkputuvvoU=#UP6$3bpRkcgcc`cghjgcgcg_cggchc`c_h_h_RRh`f_R_iRRcRggfgfgkkkppjpuppxtm=($rPE?([LUcgcgccgcgc__ghcghcfcc`hc``fc`h^_`h_hRRJhgh_fig_cgkkupuppppttX=#3|MP6 ULRRk_g_fgcggg',
    'hjggcgghcf__^f`f^^R^``^ccf^_c_cRfgggkkkkPpupupuxrN/#XyMV= 6UPXkcccgkgggggggfchgccfhcf^^^f^^^^^`feff`cchgfcikkkkpuutupuvvm6#(vrPF[3#EXRpkR_gghkggRigggggffcg``^h_`^ffRRTf`ff_hcc_fkgkkppuutupptxtL$#UyrMNFVE(b[_gMckggckgikihggffgh__^_^`hR^f^^^^`ffcfggggigkup',
    'upuupupptX3#/vrrMMEPN(3VXkkcccggfillkkghgcgkIR`^^^`h^f`fcf_hg`g_hgkgkkpupupuputul=##\yrrMNMMPER[RPlggR^gcfiiifggghghgf`fhff`^^^^^h__flfikklklpuuupxpupupu>#>yrrrMMPMP>cx[U_kcgMgccffkgfgfggcf^^````ff^^_`_cf`ifglggkkuppppuptxxuR#(vrmrrMMMMAgNRRURkk__g_gchgi',
    'gfgfffh_^ff`f`f_^`cfgcgcgRggkppkuupupuvzt=##rr\\rvMMNAEM[=_LUkpR_ggggkggigfccgc_ffgR__fJJffg_Dg_gc_jpkukppputuzm/##m|rmmXmMMMMM?MRklRbaugggigkggfigihgiffcfgRJfk_hkf_R^kuppkupppppupuz[(##U[vrrr\XMMMMMMMEg[_u=_ukkkkgkigh_ilgfigighRcflgckkfkkluuppuxpuwpuyzU',
    '$# m~rrrtrm\PMPMMMMAMNRk/7pukkfkkggggilfcffgkkkRfigkfckkukuuuxtppptxuy[6# m~ymUtrrrmMAMMMAMPA_ua_1=bxlkkcRkgfkkkgkggggi_kkffgpluuuxpuuwuppxtL3# (t~vyvmyrmrrMMMMMMMFPV[vo(1?NxxkFklkgklccklkgkkllpkguklpuuwptuutxzu7(# =|~yvvyvvymrrMMMMAMAMMYby~v>&&3jxxukkkl',
    'kcglpkkklupluupupppuuuxpxzuU3# $\~|y\yrv|yy|rmMMAMMMFPVboy|~|\M&#=juxxpppuwplpkkjppputupuuupwwwxx[>$  Ly~yvyrvyry|yy|vMMMMMFPPQ[by~||~|j/ #6PuxxuxuuuujpkppuuppuuvuxxujX3#  6t~|vyvvyvryrryyryMMMMFPQPYbo||||||~|m6$ $=Vpxxxzzxxuxxxxxuxxxwm[l_   3r~|vryvvyrr',
    'yrvyrryrMMMMMPPQ[bo||||||y~~|vX3$ #/=Nbjpuuuutpob[bL/# 5) >t~|yrvvryrvvrr|ry|rrrMAMMFPPQbbo|||||y|yyv|~|y\L/$   ##$($##      ! &X|~|vryvrvvrvryryvyyyryrMMMFNFVYbbo~||||||y|yvv||~~zyr\UL36>(//36=LUXLUv|yrvyvrvvrvryryryryryyvyFPQPVQY[bbt|||||y|yyy|toyy|||~',
    '~~~|wwvwyy~|ytXXvyvvyvvyrvyrvvyryyyyyyyyyvMFVYY[bbbbv~||||||||yy|yotvyyyyyyyyvyyyytorXXyyvy||y|||yyyrrryrrrryrrrrvPPQVQYabbbt~|||||||yyyv~~vryyyyvyyyyyvmmt|rXrrr\WU\\mrv\r\\\\WXW\WUW\WUXFQPYY[bbbbv~|y|||y|yyryv|~~|yyyyyvvrrmr|~rKUUUK6NL7/3$$($$3KULL>=67[',
    '?k6=FPQPYa[abbv||||||||yyvvyry|~~|||yyyy|~~|mUXXLL7VGDX3/#### #$$$/.3=Ko4h=KPFQVYYabbav|||||||||vyvyyvvy||~~~~~~~||vvvvrrrmohhrXXKLLUUUXUXX\\m\\toXyQQQYY[Z[aZt~||||||y|rr|||||yy|||~||~||||||~|~||yyxy||~~~~~~y|||yvvvvvyyyPQVQYY[a[[o~||~|~|y|v\y~~||~~~~~~~',
    '~~~~~~~~|~~~|~|yvrrrr\\X\X\\\m\mm[\VVMQQVQVYa[aa[v~~~~~|||yy|~~~~~~~~~~||yyyyvtrorb[[[XNLN>E?;;9?;9?9?99959559QQQVYYYa[aYbvzyy|~~~|y||rbbaa[YYYQQPQFMMDAA<?995999955959959?95999?9?AAAQPQVYVY[Z[bY[Y[jo|\y\rvmQYYYYYQYVQQQPFPFPQMMAAMMA999?9?9;9;9;?;9;??9999?',
    'QQQQQYYY[a[aa[abb|rrrry[YYY[aa[ZYYYVYQQQFMFMMMA<?AA?99;9;9;9999;9999?99?QPQVVYVYaYa[a[aYb|||yvv[YaYYaZ[YYVZVQQPQMPMMADAAA?A9?99;9;99;9;9??99999?QPQQQVYYY[Z[aa[Z[y||yyvYa[a[aYY[aYYYVYQPQMOMMAAAA?A9?99;99;;95;9;9999999MQPPQQQVQVYY[a[aYo|~~ybY[aZ[a[aZV[YYYQ',
    'VQQPMMFMAMAA??9;9;9;94;455;9;9999?QMQQVVQVYY[Z[aa[aYbobY[aaa[aaZ[aVNZ[YVQVQQPFMMMAAA???9;9;5;95;;9;999;99?FPFPQQYYVZY[Ya[abbaa[aaaaaaa[aaaaVYY[ZYVQPQMMMMAA?A999;9;;9;;9;95;5;9999FFPFQPQQVVYY[aa[aabbaaba[ba[aba[aa[aYYYVQPQMMMMAA?A??99;9;545454549555;9FMQP',
    'QQVQYYYYZ[Ya[baZb[aabbababaabaaa[YYYVQQPFMMMA??99;;5;42;545425254559PUPUPNNLENXPLNLNUNNUNUE>>EL>>E>E>EENN>mvEEEE>EE>E>ENXXXXXVNNNNNNNNENENEE>NNLNLNNLENU>LLLNULUUNUL>>E>>EE>>>EL>PyXELELEE>E>EE>E>EVXNLE>E>EEEEEE>=>4LELE>LENLNXUNNLUXNUUUNLLUUNLNUNUNLNErtEEN',
    'NEEEEEEE>E>>;E>?NEELENNENNEEEE>LNNNEEELEEEUUULELL>NULNUNUULNUUPUNU[yXEUNNELEEEEEE>?>>>;>E>EEEEEEELEEEE==PUPUNUEELNNLEL>ELL>NLLNLNNLLNUNLEVtrENNNNNNNENE>EE>E?>?EL>E>>EELNEEENE>=ELELNELEEEL>>=LNUE>LNUUL>LNUNUNXXo|VNPVPNNNEENEE>??>>;>>;=;=;6=;=;>>>>N>=>>>L>',
    '?L>LEE>>>LEL>>>>NXPXX[XUUXX\X==>>LNPVVVVNNNEE??E?>;44=;=;>>>>>>>N==LLL>>=>>>LL>LPLE>LLELX\UK=631=333/.($$####(.6LV[[[[VPUNNNNENNENN>;>==L66LLLL====K>=66L>=>L>33($####!")26?NP[XXXXK>=($###.6LX[[PLELNNNUPX>>>6>>66>36=63=====14=LK3()%       )54MNOVbbbooopto',
    'm[NK6(###$6LPNNLNNNUN>>>>E>6=>=16116=>=>LLL=+-!#)%*1?;;QaQ[abjjjjjjajjjjjbbY[[PL6.##$3LPUNNNUPUPNN>==UN=6>NUOLXUL=1)1@9?OVPYgQYcaVYaajjjgjjjjpjjjojjjaaY[PL=3.$3=NUNVX[[XV>=>UN>EXUXLUL;+);?MMPP_YQQMPTaPYcajggggjkjkjpjpkopjjjbaVPL====/3=U[[VXPN==LNNLLUUN>+',
    '"+4MZVQPVYYRVR;?cPPkkkgkkjgkkpjkpjpjppjpopjjbYE=&/LK7=KNVVPX==>UPUUN;2"+?OYVYQYY___accjgc_akggcjlpkkkppppppppjpjjjjjbjjbN>ENNUL7LEPN6=PXUN;2"4?VZYYYYYcc_c_ccggcgckggkggkkpppkpjpjppppppppjjbabajjb[VXXXUK>E=UNE>22;AYaYY_c__aa_cc_cc__gcgkkggpjkpppuppppppppp',
    'ppjppjbb_Xbjjjj[YX[[XULN;5"2AYYaYcc___ac__ccRc_RaVV[bppjppppppxpputupppppppkokbjbRbjjjbjjb[[\X9822AFYYacjcc_ccccccccjcVj_RRlkkkkkgkkkppkkputuptupppppjppm[bjjjpjjjj[[[88CFYaa_ccccccggccgca_R_gRRggkklkkklllllkkplkkpplppptppmkpj[jppojpjjpjb[89___cccccgfgfeg',
    'bakggfRcgfglgcRRkllkRbckkkklklllpklpluppppjpppppppppjpkjR____cccccff__gkkgckhkcghgR6R_RRh_=33hgllhkkkg[lululkkppppppjopoppppppjpac_cfc_`cccfjjgkhccccg_RRRR?RhR_chNRhg_RE=(0ER=367Rgpllkkpppppppppppppppacaccc_ccc_kuggggfhch_hcRR^RR^_^c=6>RRE3/3h>RhllhgRk_L',
    'Rulkkkptppppppppppcacacgc_ggkghkhch_c^_h_]h^h_JRh_/&RhLRhgRhjhkRR6NkllkR3RXgpkkkuxppupuppp_Ycc__ckkkkhpgJR^^h_hRJDRJRh_RRE;hgghllcRRR=6Rh$$0RkhpkL>kgkkpkuutuptupuc_ccYgkg`Rhc_h^hRh_^^J^h^hR^hMDR_ch_RR_>Rkhg_hpllhRRjkhkhbhmkkkkuuxuppupcfc_jgghchc^Rhc^J^^^',
    '^h_^_`hRRRRRhRgR_kggk_LhUL6>ERghcc[gg_jhgkkklkuvxtupc__jpf```c`Jhc`^_h^h^J^^h_`DhR9hNNgklhkkhgg_hgR>(ERR__Rhgggkkhpkkkllxxtuc_ckf_hchch__`h_c^^^J^h_^^h?hc=6Nhkhcg_hkRgccchRRhRL>RR_hbhgRRkkklpupuxuckkcfh_ff`cefcc`_^h^^h_e^hE?R>hRNkkcfhRRR_hchjR_hpk>(hlkgR',
    '_cRkhkkhplluvxgjch_c``h_h_hchch_^^h^^^^h1/_#3_hlhgfcfRh_hc__RiEEhcNNRRhjhXhgggkkhplluuggfg`h_^ff`fchccc_h^`eh`^fR$RMMgkkkfhgih_f_ghRRhNRhkh_=3R_Rkkhghggk_Rhkufghcc_h`hchchccc_f`^h``efh_>_hRRgllkkgcgRfi_.6hgghcggk_>Nh_hkkkkghkRRhklgggfh_^c`_``ch`__h_Refff',
    'hcfhi_/>Rhkkh_RglMc==Rcgf_h_hRhhkR_RhchkllkhlRklffhccfh_h`^h_`hchchff`hc_^RAR_Rh_Rgg_h_/__/R_hcRhRRhRh_hghjR_gRhghkukcilgcgghc_c`c`_ec`h_gc`hc`hfh]1#?R_k_RR_M3=6RR_Nh>R^hf_Rkgg_gkkRhXhggkllkiifggfccfff`h_h_`chfh``heDMihR/6$6h_R=hN&;RRhRcg_h_fEERh__hk_hgg',
    'hgghghkllkgkgghg`fh_c```hf`ffe``fI?`^^_R$3l=R6RhM1hk_RhgigiN>RRR_h_hg_hgcgggighgilgkhggcfccfhcf^`fh`hfhfheh^^hgh>;RR>?RhhRhk_RcR_i_RR>RkGG_hhkkhghghkggghlkgkggghghcg```h`ffffeffffhffiR;>=h>;hchhchci_E__Ri6RihhGR^__hkc__hgihggffkgghggcgfff^hgefhfhfhfhfffh',
    'iRRRRlhRhcfffff__higkg_Rhghh^h_cchgh_chggifJkkikkgfgf`fffffhffefffefehfff;DhhlchghflkiklccR_gklhR^__RIgkh_^ghg`hlffhgikggghgffhchfffeefhihfhfffhi>6g_hgghpfBcjgJBcRBBBRh_^fRIBJhRli_`hgfihcfkgikhkkghggigfihiffififi^eiihhRRhghg_lGBB8BB8JhGGBBNhkllhG8BBg_hRk',
    'iiillgkikkkkikkiifhififhihfihihfhgifhigiiicGBBBBBBBGkGGGBill^clhBBBBBCfhGJhhiPkgkhklkhkiiikfihgigififiifiii>Rhihlkx]BBBGhGGBkhhGGG^lg_lhGBBBG:BhGBBBGGkilkkiklikhkhkgkiihgihlhghiiGGGhgRVlhBBGGhGGBB:GGhhGBBl]BhGBBGGGBJhBGBBBlkkkkhkkhkkikhkhgfffiR6ifiihGGBB',
    'GcRBBBhGhlhGhGGBBBBBGBBlGGGBGGhhBBBBBC8BkkkllklklkhkikgffhfihMRghklhBGBBBGGGBB]lihhGhhhhhGGGGGBGB:GGGChGBGGBGBBGkllkkklkkkkighghgffihBGhililAGBBGGGGBB]lGGGGBBBGGGhGBBBGGGBhGBGGBGGGGBBhlkklkkhlhlkhkgkfffhgJ8BGlhBGJklehhGGBBBGGGGBBGBBBGGBBBBBhhhhhGCGGGGGGC',
    'GGkkkklklklkkgffihfiihh]JxeBGBGG]hGehGGGGGGGGGBBBBBGBBBBBBBBBGhhGGhGGCCGBBkkkkkhplkkhkifffhfffhGGGBGBGBBGGGBGhlGGGGGGGBBBBGhGBBBBBGGGGBGBBGBGG8BCGkklkklkklkkkhkhg`ffhBBGBGGGBGGhGGGBGGhhGhhGGBBBGGBGGGGBGGBGBBBBC8CBCGBBGlklklgkchllllllfillGBGBGBGGGBGGGGGBB',
    'BGiGhhGhGBBGGGGGhGBGhGGBBBBBBCGCGBB_lklkkghojRklR8hiilhBGGGGGGGGGBBGhhGBBGGGGGGGGGhGGGGhGGGGhGGGBBBCCBG8BGBGklkllkklgRphB-BllGBBGGhilhGGGBGGGGGBGGBBBBGGBGhGGGGGGGBBhhGGBBCGGGGGGBBBlpllklhkkgphBBBxGBGBGGhiGhGGG]ihhhGGGGGGBBBBBGxhGGGGGGBBGhGBBBCGhBRhhGBGll',
    'kllklkhllBBBhiBGBBBGlGBGGheiiiihGBhhGGBBBGGGlhGGGGGBBBGhGBBBCGGBhphGBhklllkkkllgRhG8h]BBBBGhGBBBB]lhihiiGGihGBBB]hhGGBGGBGBBBlhGGBGGBGGBhklhGBulpklkkkhk(RGBBclGBGh]BBBBBhiiiiiieillGBGhlGBBBBGBGhGGGlhGGGGhGG8BhkhhBBlllkkkhlkl_RRBGhhh]heBBBBB]iiiiiiiiillGG',
    'BBBBBBBGGGGGGGGlGGGGBGGGB8GlJRhGlpklkllklhkhhhiJGBGiB:BB:GliilihiiiiihhBBBBGGBBBBBGGGBhlGGGBBGGhBBBhjRlhlllklklkglhjRGGGhGhGBBB:BihihihiillhihGBBGBGGBBBBGBBBBhlGGGBBGGGG8BBhul]klplklkhkikkhGBGGhuf]GBGhilichiilih]hlhGGGGBhBBBBBBB-BhhGGGBGGhGGBB88hlhlklkkk',
    'kkhgihGGhBBGhgihhicRhxhGhhhGBBh]GGGGGhhBBGGhGGBGh^JhBGGGhhhGBBB_lilklklkhkhfihGGhGBBGhi`RDhR_hGGGiGBBBGBBBGGGBBBGBGhihh]ehhhBBhlhGGBBGhkkiklklklkifhgkhGGGGBG]RFDRf_RhGhhi]GBBBBBBBGGGGGGBGhR]eheeee]hiihBBGh_lghulklkkikiigiiihGGGGBhfhhlhihGhCeeihBBBBBBBBhh',
    'GGBBBhJRh]eee]R^hihGhlRAhkklkklkkkiklikikfhh]]RiifRhihehRRiiiiGBGBBBChhJhhGG]h`pRJ]fheJCh`_ikkhc_hkllkkkliliklklhkgeheifhihGeikh:hR^hfhGBBGhhf^h^hffh^haD]hfee]IJJJRhkgkigglplkkklklllkkkiiffhf^RheBBhphGGBegcihBGhgfh`h`eh``h`J2hfeeh`CCCJJRihkhklllkklklkkkl',
    'khlkiff_^h_hGBBGihhh]hcf_i]]ghffh`h`fh`eeh^eeeefhCGJRh^ikklukikllklklklhklgifhk_aeh]BB:Bhieeiff_Rhg_hgfhcefh`eeh`efeh`efeJRh_^hcikkkkklpklkklkklkkiigfkcR^]GB8Bhhlihiefhcf^Jifffefefh```h`h`eeeehJJ_^IgighkgkkkkklklkklkkhkihglNRiCGGhhiihiifiifffhfhfhfhffhch',
    'ee^eeeeehfehJhRJhkgklkikklkkkklklkkkkkghkklh]hiiiiiifiicchgff`gfffffhfefeh`e`h`efe^`^^Rh`hhgllkkkkkklkkkhkkhlffchiDAiiRRhihkii`FEifhchffhfhfffh`e`h`e^h`hfh`h_fiB8BGChpklpkklklkkkkkkihgfi^_ig_hDRli__hghcgff`fiffffhffh`efh`effefefffgh8BB8BChpllklpkkplkhkgk',
    'giffihihccRRiic_lcgf_hfffhghfhffefh`f`hceehcfhR`kfBCGGGCJkupkklkuukkkkghkfiiigigfhcfkhJhgfghcchgfghgeffhf`fhff`fffffilR8i_CBRGRGhkuulpuuuplkkhkkgihkhkfi_khkkfIDhgggff_^igfhghfffhcfhchfhghghkhJh_hRhhChRkupuuxtuuukkkgkhkkkgiklhkkiki_4_hkfhg^Rhgfkkchfffhcff',
    'ffffgfgfc^CRlkgkhRgkoxuuuuupuukkkkkkiihklkklfchkihk_^kgh_Dhgckhgffhcffhffffhghghg_GIkkgppjppbbxupuuuuuuklhkigkkulkkh_fkgggf`hggihRcfh_chgffhffffhggfggfggkc_kkkgggkjjooxuupuuulkkuklklulllg_Jhc^gicfgikf_^fcgggghghgfffgghgghkifckkkkpppkjpkjpXRxuuulpuluuukkl',
    'ulkklhDc_h_cggfchchcgghghggfgffhghgggggglfggkkkkkpppkpub\LjxpuuuplkgpluukkkkkggggkR^ihk_CJgffgkgcghgfhggggghggigghcgpkpjkpjpppkpjjXkuuuluplklukkkgklkkigigi__kghJ^ichcgkhkcfggffffgkgggggk_Rppkppjuj\uPppupppuuupuppkkkkkkklkkgkgikhRggk_cigcghgcgghggggghgggk',
    'kkggR_lpkpku[Ljp>NbpppompuuluukkkkkklkkkhkkgkcRggighgcgkkggRggggkhkggggkkkgk_RpkjppULup[R6>bpukpmbuuuukgggkkkkkkkkkikgRlgggggcchkkkgggkggkkgggkkkkgkgkgppkLRx[KYT_E6Rjupkc\[uuukkpkpklkkglkkhg_khkkgkkgkkkhkkgghpggkkgjkgkgkgpjpjLptL=jjDARA6>RpppcjU_uuppkppp',
    'kkkklklkkkkkkkgkgkkkpkkgkjkgkjgkgjgjkjkpkbko[URo_ETDhfhR>RcppkbLjpuukplkpkklkkklkkkkkkgkgkkkpkkkgkkjgkjkjkjkjkbRo_tRUgpR6$KKKK7KK7=7=7KLKKKKKKKLKKLKKKKKUXUUXWUUUXX\UrmUUUUUKLKLLLUUULLLUK=LK>LL=7KK77KWK6K=7=WLWUULWLKKKKKLUUUWUWUWXUUWUWX\U\rLWUWULKLLUUUUUL',
    'LXXLKLLLK>36K77KWUU7=7=XUUWKKKKKKLKKKKKWLKXUWXXWUUUUWXU\rUUUUUK>LKLLLLL==LK=>K>LLK7=76KWUXXK=KUWLLUKLLLUUUWXXWXUUUUWXUWUUWXUU\UUrWLLWLLULUUUUUUKK==K>KL>LLLL=7KXUWXK=L\UUW\X\X\X\XXXXXXUUUUXXXUULLKL\\\\r\WXX\\WXX\XUUUUNLULLLLLULUU3KX\XWUUKXUUUXUULUWXUULLKL',
    'KLKUUWLULLLKLL\\\mv\\UL\UX\WXLLLUUULLLULLL>=L>KXUWUUUWUUUUUXUXXXXXXULKLLLK>KLKLLWULK=K\\\rv\LK=KLLX\\XUUXUUUUUUUUUL=KLUULUUUWUUUUKKUXWXXUXUULKLLKLK==LLLUULUULUU>rmKL>K>>KLX\X\XXLULLLLLLL>KLLUKWUKUUWULUKLK\XXXWUUUULUUULLLLKLLK=KK=KL=UyK=K=>K=>=KLKXXLL>K>L',
    'L>L>K=LLULLKUWLUWLKKLLUUUUULUUXULUWUWUUL7K>=>>==>=vW=LL>K>K>K>==K=KLL>KL>LLLLL>KLUKLXLWXXULKKKKULLLUUUWUWLUWUXWLUULLWULLL\yKLLL>LL>L>>K===LLK>>KLLL>LL>KUKUWLWLUWLULLL=UUUULLLUUWULUUUUWUWUKLWKKWrUKNLLLLLL>>>====>K=766667>=KK>ULLLWLUWULLLLLKLXWUUULULLUWUK7',
    '77LUUMP\\\XUUKKLKE>LELL=>>>>K66=667=>K=7=KUWLKLWUXLLLLLKLKLLLLKLUUK.$!  #*P[ZZaon[ZV[VL73EU77KU[XUUXUUULLLLUU7>7=KLUWKLUUULKUKLLL7UKKKUWK.##$13>Qdkjkjononjjnj[XLUXXWK>7UXXUUULKLKLUL=K=KKUKULKUWLLLLLKUK7KWWU=31>UVaXYpkggkjkkppppppppo[omb[\\L7.LXULLLK>KLUU',
    'UUUUUWUKLULULLLKLL7KUL>31E[dgkgkukpjjjppppppppppujboptpbmm\W..UUKK=KLLU\\XXXUUKKXK7LLULLLWK>D4;PbngkkgkkjVpppuupuvuuxtuttutpppttptommK.7ULLLLU\XXXUXULKUU=7LLLLLW=15A_jkikkgggjjujpupppkpppppupxvvxtutptptpporW7.LULULUXUUXUWKLLK7>KUUKK22<Rjgkkggkobjjkkkjcgk',
    'gcgkggcgjjlgouxvvutptttpo\7.KUUULXXUNL=6>4=LKKLL?28RkkkkkgpppukggcRNRccccfcfghpklkkg_bjuppxvuttttt\7.KUXXXUUUNrvyxv\=7K.+JYklg_ckupkkcggcRE>RRchggggg_Rgp_[ckbkjcptxvututtvm7.252""225m\UUUm\LR5Rcgkgcjpkgkkccg_RR>6A_ggjgchc>RR_[RbRkckkklptyxvvutv\7.0==;222',
    'UL=777L6Jfigkggpkkgghgggcg_RR__kggggR_gg_bRRbhmhpkgXRpRXvxtvttvW7.K\\\ULXLKLL.$J`ggkkkplkggggkggghj_gkg_gggggN>RN67KRokL.>hmURkXgyzvxturW.Urrmr\ULLLK##Ylgkl_plkkkggkcchcgghkcgcccgcRR.K6&$=38h=5;RlcK7RKKptvtvu\7..W\7/LLUL.$Kpgkx[LkhjhjhjkcgcgcggggghgckN$&',
    '/_;5)44;cM@5(alL(KgKRutxtvtK77 $/\UUUK9copklUgkgckjgcRggcchkcffglgchg[2)1315,15=05@+&+PRKRL>[XKyxtv\.7ULX[LUX..jpplURlgkgcgc_RRlllkilhlhRgicR61+;525@1+1"1@5@2*PE10$$NKryvur7Komm=UXU=Lpcl[Kl_kgc__ggklRNR;9QkE1+;9?N**O@4@5@@@@4+4.@@+1*M_P6_X\mytoK7mX\mLXW>',
    'cgklKllckkgckkhgk=%5@540+@@11";4/O=0/@@@@@@4@5;@@0+O;4;1RxWxvoK7UX\\UX>Kokl[RkgkkgjhLRlR(4*1@@;@@K@4@1514@4/1@K6@7@Kd@34@4;14;?;`xWmxrK7UUUmKLIPpkk[gjjkgggpE1hE;5*&4@@7@@K44@@1@O40@;@@@=4;7//041@O40*dx[XvxmK7>XX6|mV`tlkjlgcgggghh[0)@O;@@@=166/0@@403O@4@@',
    '@=Z@;@411@5/OZ1+9ab3Etv\K7?UXXm\WTkubjkb_ggh6/gl+*5@;@@@;/1;04@@@5O@4531@@76OnddSnn@Ld?@;641VtvX7LUNNXUKW[kpjkjgggkb=?gbA+@@=K@@=$@O@3@=34@@K024@7+0@sunO2cl-($;OE@?[moW7224PXXWXbpkbkkgghpE4l[adO@3+@454$@@.044+4Z@3/4;4OOddT//fCCf`@4OpoOUdyb7=2"2NRXX\mplpk',
    'ggkplR;RcR>@@545;111;@.@5@@@7440412ZsTE(=lkRcllulJ^Uzs[oU7U222MPWU\\okkggggkh/#!Rl@6;5@@=51@Z@05O@4101OOZ4,dM>E>l>3_AlR_a`hR\j\U7LV"))AVXW\bogpkllklR"IffN4#$$/nZ@O@.(+5@@O7//5@dOZfE_gE__3^+F74ilgkoXmV3UULUK>=XWm_mppuREklgilh_RC5-@Z4OnZ40*@5;;4O4OOOdnfYFR',
    'ERigRcJ3/_P.gpxtRJ=WyyvtmmXX\mVgx3$$Rlgkchiieiilc##0s@@O;5@@ddnndniff_cf_RgkilR6LRLRkgpjIMNom[mbooX\mo__mR!AlkkgkkM+,:ile%$@N@4@OOnS-Zffiic`_`fl>.Rhkigkkgku_RPFMmmm[mmmor\\\\ocRplulpkgkkA)5Tiif9Hlnd@@dZO@IeicgglfffiiCJhfgiklklklxK14Pyrvvrvrrv\\\r\khjlkkk',
    'pkkklcililc*!!+dZnZ)),kc_Pg__ieiifB8^fgkkplppu7$c6rrrrrroroo\\mr\rjRcuppkkkgklkiglkA529Tcik@5-`RcPEiRR]Geiefkgkkuuuxm.$rvXrrmrrrorrm\\r\r\\p_ckpkkhkcfkgig^HklliikliO]lie_Ehg3DI;gkkigkppxx7$/tymrvrmrrrvrmmr\mr\\XUbgRlkgcfffkkl_""9liiffie2"GTReiggRRigggkkl',
    'ppXK$$Utorrrrrrmryrmmmm\\r\mUNNmbRhlkiikluxl5BHekgfigi]*ST=RffhkiilkkluxxX.#Kttmmorvrrrryrmm\m\\r\\\ENENrmXallllllklfeeffifkiiiiiiRF``ikikkRxx[7$$6ottmmmrrvrr\yrr\r\mmr\r\ULNNLXr\UVbkklihkiiiffilkkfiiiihihfiiluxx[7$.>Rarmrrtrrrvrrr|r\r\mmU\rWrLNNNNN[rrmX',
    'XXbkiiiihiilulllliilillluxkV=($3ERFFVroorXrrrvr\yqmr\\rrW\\\XENUPUNUmmroo[XX[Y_agkkllxljlllikf_V=3.$/>MFMAMAYrbrr\yrrrr\|r\m\rmbUWrmUNUNPUPP[bmmpojbbb[[XXX\[[\XVXXWLLK7666?MMAAAMAFbmoovyt\rvr\|r\rX\mb\\\XLNNNUPVUUbbboobobbaabbbobmmoorr[[tvo[V>;??EAAMAVrm',
    'mborr\rrrryqmr\X\m\W\LLNLUNPVLNX[bmoojbbbYYbobobjbtyt[VmroPE=;>?A?AAD[rbombtrrrrr\yyry\\\m\WXLNNNPUNLPXP[[bojobbbbajbbobmbtvt[X[tmP>4=???9AAMmmmbmtrWrryrrq~vtrm\[\\U>NLVYNUPUNUV[boojbjbabaabbbbbovt[V[roP411;;9?AAQ\[omY[v7Lrrrrm~ymmrmm\WLNNNNNVNNNNNU[[boo',
    'bbbabaajbbbbovvmX[tVE=61;;9?AA[mmb[[orryrrrrry|r\vmm\XENULELPELNNUPP[bbbobbbaaaaaabbottbVVFM>>404;;?AAmXmm[Y|y\r\rrrmr~vWLmm\LNUPPNNNNLPNNUXV[oobbbba[aa[aYaYYYQQPVM?6004;9?<Vm\bmVt~rrrrrrrrrr||\K|\ELNZQLNENEEENPmyVbbbbbbbaaaaYaaaYYVVYVME6+014??9[\mm[b||v',
    'rrrrtvrrrvyyXUXNNNPNNELEEEXNVr~v[bbbbbbabaaaYYaYYVYQPME4/*14??AmXm[my~vrrrmrrmvrorryr>NNNNLEEENEEEENZv|~|vvoabbaa[aaaaYYYYVPPM>41114;?Pm\movy|tvrtrrmoo\Xvrr|vNPPNNPNNEELEOU[y||||yyraabaabaa[aYYVQQPN?=1114;;mX\tyy|vvvtrmrommbtmmrr|PNUPNNNENNOUNP[||||||yvm',
    '[boaabaYY[YYVVQNE;6116;MmUrvvyyvyvrrmmomb[brm[mtYUPNNNENENNNPVm|||||||yvttytaaa[aYVYVQPPE=4112;[\rvyy|vvvvomommbbb[bro\oPPNNNNENNNNOUVr~||||||~|yvvrtZbaa[aVVVPPM>111>Xvvvyyyvyvvvrommmb\[b\[oooPNNNNNNNMENUOVv|||y|||||yyvvvYYaaYYVQPPM??>LXryrvyyyyyvyvtrmom',
    'mbbmbbb[mbVVPPPPVPUOXVXZy|||||||yyyyy||vobbYYVYYY[\\\ryyrr|yyvyvyyyyvtrommmommmoboVVPVPNPVV[VZXmy|yyyyy|yyryyy||~|yvrvrrrrrr||rWryryrvyyyy||rorbmb[R\_XRPPVVXVVVXPVVXVVby|yyyyyyyyrryvry||||||y|y||~rWUrrrrrrrrrrv||toybmb[[X[RNNNVPVVPVPVVZVV[[yyyyyyy||rryry',
    'rrvvy|||~|~~yWKWrm\\\W^G[\WWKLWLWUUXXX\U\\UmVVVVVVVVVXVZV[y|yyyyyy||ry|yyvrryy||||yyr\r\\\WKK.iCE\77$$$$$$.$$..(77KxVVVVVVVVOVVVVVv||||yyy|yvr||y|||||||y|yy|yyrrr\\WWK\W7......#$.$......K\VVVVVVZVVVVVVPZ||~|||||||||~~~~~~~~~|~|~|||~||||||vrrrrrr\\m\\WWr\',
    '\\WW\\aa[YYVVPVPVPVPPV[[myyyrrr~|orttvvvvyyyyy|||y||||~|||y|yvy|yrvyrvrvyvvvrt[aY[VVVVQVPVPPPNMNQtyy|rrvtMMMEAMEA?AEEME?EMNMPNPUPUXXXXXX\X\\\\\mmmmmmma[aYYVQPPVPQPPPVPVYt|yrv|tMPPPPONMMMMAMAEAE???????AE???E?E??;;;???>?;>??aYaaYVVQPQPPQPOPVVYt~y\rymPQVQPP',
    'MMMMEMEAE@EAE?E?E?EMMNMEMEEEE?E?>??>????a[aVYVPPVQPQPPPPMPM[|~~|vMMMMPOPMAOMA?@E??A?E@??AE?EAEEEEEM?EEE?>EEEEEEEYYYVQPQPQPPPPMPOPPMMZotoVFYMPAMMMMMAAA??@>?@????@?@?9999?9A????EA?;?;???[YYVQVMPPPMPONMPPPMPMAMAMTZMMMMMAAA??@???9;;;????95599555555555255222"',
    '2,YYVQVQPQPQPPMPMMQMOMMMMFMMMMMMMAMAM@EA?A99?9995599?59999955545552255,222YVQQPPFPQMFMPMQPQPPPFPFFFMFFMMAOM@?;A??9??9?9;??9999995959558545552222,2YQQPQFPMMPMMMMMMMMMFMFMFMMFFMDAMAAA19A<?@A9?9?9999999959559555525252222,QQQQPFPFFMFMMMMFMFMMMDMMMFAFIMAADAAA',
    '?AA?9?9?9@??9?99989959555522222""2"2QVQFFFFMMMMFMMFMMMDMMMMDMAF`eDAAAAA<A9<?<?9?9?A9999999859555255522858252QQQFMPFMFMFMMDFMDMMFDMFMFMMTSAIDA<AAAAA??<?9?9@?<9989599555554588898222"QRFFFMMFMFMDMFMDMDMAMDMDMDFAAMeDMMAA<?<<9?A<?9A999<99858595898224922222"QP',
    'FFMFAMMDAMMDMMMDMDMIFMDMDMFADAYMDAAA?9<99<999999559555552282922522222"QFFFMDMDMADMAMDAAADADMADADADADAAAAAA<A<AA9?99AI999895852828222222222,22"QFFMMDMDMDADADADADAADADAADAAD<?<A<A<AA99A9?9?<<999989589525528222222+2""FFMFDMDAAADADADAAADFADADADADAADAADAA<?A<',
    '9<D9999999998995888882282222222"FFFADAADDADAADAADAADAMDADADA<DADA<ADA<?<;J]<?<999895985588428422222222"2FDMDAADAADAAA<FDA<AADD<ADADDADAD<A<AA<<?9<C?999989898598428258282222222"6K7.773773.77.>AK7.$$$$35=>T_gggcaakcpkjppuaYupjpppjooobXUL73...$3LUULUU7K7.77',
    '......7KK43..37LPVXPZckkjkkkgkccdpxppukpuppuuppppppb[UK77...23KULKK>7.3K7733KW763$)1PZZdSggglkggclkkgncdgkuugkikpuupuuwutpoutjbXLLK.L1..KUKK777KK7K>K7(",;OZgZ_kgglgcgkikkgagpccgkpukgdjplpuuuutuppwutppoo\XW77..7KK7.7ULKWK0(*@SdkkffgfcTcggaPN>NcPll^Tpgupul',
    'bpuupuuvuuvuoxuuouwppob\UK7.L777KWK63/*;Zdf^kkfcT`iTQNENPcjlkul`GCkkxxxxluxxxuuuxvwtpyututppwppom\WKK3.7@43+"5Odi`cfgcT_aMNNYkukpkggkkIJ]CflxU.pl^^puuxuxxxuxtuuputuptpspom\7.K3<H:,OZjkkikik^`kaVjilc_lkchR^fFh>/RiN=7_lR>gkkkuuuulxuutututputpwupm7K=32JH^cg',
    'ilkf``g`glcfiR^`6Rh`_^TTMcIAh_RlC229fiiifRckkklpxxxuttutuutuwpW61+<T`gigig`cg__lkk^^`IR]C]f>;`?_RR^R^JhI2)":RRPNR=_iRVkkpkpxxxvtuvpuwu3+C]ikilkiifN_igllgfi^^Re^C?R^_^_^RR^`fAAD022IR=($.Ng_gfcggklppxxxtutuvu5Hiifikffickcclll`f`^_DIR_fR^MRhEFJ^RJ_M_R$(=hGf',
    'cc_gRNLRif`ggcUuxxxvuwuwGH``fgffcc_RYi`fe`_J<R^R^^^^R^_f_f`^^<Ih_E=_feJDikicRRN>RccfggkgpppxxvuuJScklg`caulc_f`^^``f^RhfefiRRi^_f`__RRRNRRcgkIchRllgkklkRRRgiffgcgkxxzvu`kikiiccuuki`^f^R^``ff``iii^;Filifff`RRR_gccl7VX=>>R_RRcR_R_kfggfgkpxxxyflkgig_klf^`e`',
    '^`R^^JJhfffi_e^D_hcc__c_gcgRUg7...77(._hUL_g_URgfgkgikkkuzgkikikll``^efeffh`f]8__`_^RRR_`?3cN_g_RRX37>..7Rllk7URR__g_RRcggggkgkkklkfg_EahI`e`eIRhi`^^hgf```RR_RR_ERghRR[RXLRUR_ghug>hlUR_UNhmcRckkRklgfgkifgk^RgiJh`e]8G``^e]CRf`^`_eR_fR_k_g_R_k737hmjpgEL_Ll',
    'RNlR7RRkghk[7hkkkigiggMRllliff]]]ee^fJ^h_``f_^I/RiNRhkfR_73.=_pRREN.UX.RgkRhRbR_hjhK(Lkkgkgfakjcfii>Rf``f`_ffRRff`feI^MRiiR_gcgL=R7RlhCChhR7KNURUL=RhRggggh>RRkgRjkggjxlffic`ff_e_Rff^^`eif_ifhNi>NRRRgR.LLhcRDhRN7.>RRg7RhKRkhkg_chhutp_Uklu[Rff`gf_^f`f__`^_',
    '_eC=g_kYgffRRRRg_>3Rh_7..73LRbR7Kl=RmR_gjhRhklllljk7hkulgkfccggRfcf__f^RIe^/6lcii_ch7_lK7llhhK.777Ulchb.UkLl_Rh_R.RCh_NhURhRgcgggfgggggiccfRRfR^hf]^c`J==hgR>gR7hRLR>.3RR..lgkK7hk7KllglK/CBeNRkRNhllgkgiggffcggc`g_FE_ec`I`ii`?/>ii_R_>l7=..7clhh.clc7NRRhKRk',
    'LhK.JBf_.RlRhRrxf__cgcgggfc`g`DRRf`^fgcRRh7EgiRRF>i6cURNhhCGR.bL7N7b7hgRLgU>R_ggghgl[.cxgfgglkkggg_Rc_hRR^T`giRDefifg__ERlg7R7>7li`RRX7K>77L>_kkkhkhXKh_ccc_RR=lkggkgpggppgN`R__?_f`gi`e3_igf_`NPkl=L777.lgN_lhRKK=7kgKRgpgkRNR7E_h[_R.lkggggggckjg^fffe_`f``i',
    'R=._icg`E.RRRRRR>R.Kk_gkR_7hURlkhcRRkhURghcfgcgRLxggggkcfgffg_fffif`^JIf_/>lfcf_.7R7LlRkLRUKkh_gR_blKRlRLR7LhkkhcgcR__cgRkggkkkgcfkllP_`fc^eiiiJ/_ifffi^3E>.7l_RRU77Nlilkbgh7\lL7LhLhkDRkfgRIhRfcckkkkgggllxi(_ffAEJclifN_i_RiilRN_h>R_R[7>R7=LUKl_klklhh_UhcR',
    'h_RhgRRcffgfkkgcccgikk_/fg^^JR^eeeiffT>cffhRRgR>R[R7RhL.7L.Nglk_RllhglRCci`_g_c^gigckcgkgkgih_hRcf`^eeffieei^ef`feflhi^h[hk77XL37hKU.[lRglhjRhkhcg^^g_g^cfikkcgpgkkkgfggfc`Te`eiff`e`efiifl`gik_77RlRRRkRbkR7.llllkk_kRJGJJhVNf^RRcIkjgggkgcfggfffg`e```^ef`T`',
    'iRifFfiicggRXhU[chLRlRR_gkRclgllhJCh__cif_cl`^kggjggggggfggf^^``ceJF^efM>Tfe_cfggg_hYK_lRRNLlR__klhckiglgCRhcR___fllfkgcgkkkggkfcgfgJef`ffh8FeReANRclicfif^T__J^Ah7KhRgh_Ul_NkikhhhY_ffN_cfRR^kcc``cgg`fgff`fiikfeeJ^feihB8BB8C_lfRfi`J88F>R_hlc___7Ehkg__kgff',
    '_ihcgRJ^kghRCRfggffc`fffg`fieHJlieGB-:-8]iiiJffIleeifhfRkf`_URiccfRL`fgcfkk___R^kc_h^gkgggffffidffii^eli]ieCG]]hiiigg_^_a[MRifkgl_`hRhgRRkilDIifigggRRJIgg_^kkfkfg`fff`f`JD_lieeeRRi``i^_i_glkgk_EL_c_aalF`i^i_Rfiff^`R_cfgR_]JRkfglkkgggggfifff`eJI^iefiDciRR',
    '`JDgcgffF?_lRN>_RUl_F^igR^ffg_la>c_fgRRHJfkkgkkkkggggfi_gifif^JieeiefihI^RekifeeeR?ecMfcfilffRJE.R_`gFgggeRJkc^CCiklkkukkjgggcffYQ`iiiiieieifi^I`likfeeeeih`R8h`ffcclifccRRJ^ifiifRcffhR^^kkYKlpagkgg`ef3=^fffififdifiifiikfieeeiieeeJHeifER>_RleeIJekRRiiiici',
    '_fgckgkcpkkkkigfiiR_iARi`fgiilJ;PifkgfieiTFeeeeffie__ccR_iRMRicccMcffci>N___ilkuukgkikkffiiRiR^ifii^TT^]J?glgeieee^`eeiefiffc`iefiF`ifRgR>_`Rffc_R^TkpupkkkkkikifieRh`fffffSIJilG@_igiieieieeffe^eiiiffii`eigigicRhRJifii`JRuupkkkkkikfkii^eiiifiii`eeieefiigi',
    'eieieeeIef]`igfifefgigi_gRPhfJcigicgf`upgkpkkkikfliiififfififiiQMiieiiiei^^eee^IefiZ_=NfifNf``gF_7El`Ti__c=c`^ppkkkkc`_ilifiiiliiine`eiF.Rifiiiee^^ei]?^ifQ_Tc``gifif`Rciie_`f_R__RcIJukpkpklgki_fiiiliffigSie]ARR_JffiieiieiJ`ilfJJ_eH^ffifcieigccR_f_cffgR^J',
    'plukkkkkk_cii^ilefgi_`TTfi^3`eiiiieiTeiHeukHIIJ^C^Jig`JifckN/gf_`gRRc_RJuppkklpkifili^lieII^TJTce`eM^ifiiei]He]IflleCIIRJD^iifeffggR^fffi>>Rh^^Jukplpklklliililiff``eiil`gfiefiiiei`He^^iisl^CJieCHJffiffc`Iefffcch>RIR^ulpkkkkiiliiiiiff^illlllikif`ffiieiiI9',
    ']HieikiJCeieDCi`ff_RififiRMi__c6/cpplplkllliglilkg_illi^>flgi^]feiieie^]]^eiiiki`fiiigiffiiieigfk^JfJJc_llukplpkkkkiililkJJRlff_>_lkffeeii`feeieeieifgiiZ_VcggcccfIcgccgffffRClkgcpuklpkkkgilikgc^IgifiM^Rif`^`J`iieieeeefifiikkckRci__fif`fff_ffi^h`RiLERuulp',
    'klkkkkkkkccleDfeR=J_g`e^JIfieieiieiiiikkii`E=_eiiffic_ff_l^Ifgee^Ri^kuplupkkkklkkkgk]Je`ee]iTiiDMiiieiieieififkiieefihiiefffif`fT^l`ifffffiRuppulululklkikklieeee`iie^iciliiiieieiiiiigfiieeieeeh]fT^iilf`_ikiigcflRpuppuuupklkllikkkkfi;Rlf`Jilieiiiieiieifik',
    'giieieieeeieI^`TIgglQD`ce^^cllppukpkuklklklklkkliRRlifieiiE6Ffiieiel`MikfeieihiieeehIRe`JAIl`JJ_If_^llupxuuplkpklkikiklkiM`ie^iliiAAChieiiii^IliiiieiiehieiiHIe``i^i``^II_ilkl\ppulupkkgkllkkliggiiJS]Sefeh]I`fieeil]Hliiieeheieheh]e^ee`cEgiJJI_``lilK\xkuuuk',
    'klkgllgfgffliieSIiiiiJDiefiiiieDfif^iieeh]GGGHfJfiif``cI^cg_gkklxKpukplkkkkklkiiggfkiifiiiiliifieiiiiiickfigih]ee]]]]He`ffTi^^IRkkgggkguuoKupkpkpkplklllfgkiifeiiiiliifiiieieifiiiiliieeeJI]CD_ff`D`fFJ^`^^gkuluVxr\pppkkpupliliikikifilliiiliiiieeieif^_liili',
    'iefRA_>Ff`i^;ciARffTggkuuu[Yxmrxpkpuukllikikkkiiidgliiliiiiieieei^_ffikiee^hiifARckcRi^^R=_gkplpuwb[bxryxpluukliikikikkiki_N>giiii^iiiifiITe`ip`II^`i_0.=ll__lc>a>PlkuputxKX[kptvxuuukilkikkkllkf^M_>Rliii`iifii^T^fiklf]H^ff_Rgllg_gkP.blpppppxvu13[bkpmtxxuk',
    'kkfkikiliul`RlITiTfiiiiiii_fffikkiJJ^fglugkl__kkkkupuputuvuwkFAapbmmoxxklkikiklEPullili^i^filiiififQifgnkieDegglgkllglikkkpuuppuvxtugc_M_kburoxulgkiiig>kllkkkififliiggikgffliklkiiT_ilkkukkN6cukupupuputvxtkggFLXomuttollikiikklllllkllliikiffgikfklgkgfii_Tg',
    'lkgpugLXpaauppputtxvtLpigR?.KU7mlmUkxlllukuukkklxlkkfiligggkkkkkl`ITgE;iulpkpllkpjjppuptuxtxotaj^F^RJRNNklpXUlxuxxuxulklulkililF_kkkluukggi_=ajkkkluuupkppuputxuzoruvbNVd`Jkllh_mkku\txzxxuuxuxuullkiZQPcluuuuxplpkgauxxkpuppupppptupuvtUUrto[NNVX9`kccg_clppp',
    'mpxxxxuxuxulkli`allpuxlluxxuuuxkuwuvuxuputututuvtXmx\obpPPPVVdkgcc_ffkkkpoptxxxxlxuukksllpluuuuxxuuuuxupuuvxtutuptuxtttuvuroppgjVPPPPbuliT>NRf_gktjppoxxxxxuulkuluuxxxxxuuxuuuuxtxtxuvxvxxr\\tttx\[jpu_YYVVXVV[ZZJJA3i^^cajjgjptxotxwxxuuxupuuuuxuxuuuvxvuvxyx',
    'ytXUWmvppom[kg_Xb6PVVVVVVX[aS]<IMD_cg_RkcR[X[u\Xbjjupjuuxuuxyxvxxxzzvxo\UXmmttpopoK.ck7$38NNPPPVVV[bsn`d3$OlcggcckkU7bpp[U\ujuuuxvxvoxvoov[Lmomptto\pb_jj...7L$$(9PPVOXVVZV[VbbbL.(^kRcgfccgkgjkpuutptpttptpXoummxrop\XrbmjlpgbckbR7$$..34MNNNPZXVVZ[[ZmorW*i_',
    'RRTg^^fcP_gccjbbpjppptput\ppkjmjb[[guR[gc>XgiT$..354MMNONNPVVVV[Y[Z[t\OieJY2Hic_Rcc_ccgggcjkgjgjkklkkjccgNRRcpXcg$#./$.35424MNMNOUOVVVZVZ[[Yb||wpoW$:S`MQ_QEaV4@fckkgggkkl_URul=L>E3.=hg4$$$$3454424MEMNNONPOPVYVPYVQbv~~t\ddeeeO497.$>`OSH^RcgFRY...>7$$$.$/$',
    '0+#./;;4212444MEAEMNNNPPVVZY[Y[QQYVYaannnndeSL..Z^8J459MN.$.$..$......"3$04;;414124224EA?E@LONOPPPVVQVQVZVQQQYQPVVZlpmrW`icabL7......HD7777.33;;?;444444444144AE@LMEMNNMOPPQVQVYVYVYVQVQQQPQQQPZd_aYZXXXUXUUXMM>>;EA??;444444121441244K7K7K\XUUXXXXUXWUUWUUUUL',
    'WUUUUW\UUKKKUX\UUrXUUUULUUUULULUUUKKLUL>>>>K==K=K7KKKXXUWXW\WXWXUWLWLWLWLUWKUUKUULUUXU\UUvWUUUULWLUULWLUULK>K>L>K>=>K===KKKK3KXUXXUXUXXULWLUULWLULULWUUULWULUUXUWvUUUWULULWLWLUWUULLK>=>===66=36KKKK7UXXWUUXXWUXUUWLWKUKWKWLLUXUUULLWXXU\rUWUUUWUULWLUUUWUULLL',
    'LLL>K>K>K>KKK7KU\WUXXWXXXUWLUWLWUULLKWUWLUULWLUXXUXrLUUUUKUWLUUUWLUULUULLLLLLLLL>>LKK77KUUUUULUUKUUKLULWLKWUUKLLWLWLLWUWL3Wr=KUWUUULULULLUKUXULUULUUNL=KK>KK7K7KLWLUULKLLWUWUWUUWLKWLWUUUWUUXUUXXUmrUXXXXUULUKUULUUUUUUUUULUULKLLKK7K777KULWKWLWKLLKLK7K7KKK7\',
    '\XXXXXWX\X\X\rUXXUULKLUKLLLLULLLULLLLLL>K=LLK7777K7KKKKKKKKKKKXWL7K=7=7XXWXWXUUUXX\UmrUXUXW=K=K==KLKLKLKL>K>L>K=637=7K777K7KKKKKKKKKUUWUUK7KKK=X\XXXXWXXX\XXmmUWXXUK>K>LK=K>K===K==>K==376737777K77=LKKKK=K>KLLUXULULLKUXWXWXXWXUX\UmrLUUXW>K>=LLK=7=K=K>LLLLU',
    '=76=67K777K37KKKULKLLUUUKUKKLKKKKU\UXXUUUUWX\U\mWUUUL7>KLLUNLLUUULLL>=LL=6=7=67K7K=7=6KKKLKKKKKKKKKKKK7KKLWUUWUULUUUXL\mKUUULK>KLLLXUULEUL=>LKL>767=K677L76773KLLKLKKUKKKKKKKKLLKLULLULLWLUUXU\mLLLWLKKLULUULN>UXL>LLL>>366666KKX7===KXLWUKKKKLKK=KK=LUKLUUUWU',
    'ULLULUWUXrKULLL=L>LLLLL==L>K>=LLLK=7=7=6LUUU=7=UUKLLKLKLLLLLLUULLLLUWUUUUWLWLUUUUmUKLLLLLLLUNUU>K=K>KLL>LNULUUUNUWUW=KLXUUXWXXUXXXXXXXXWUUUUUUULLKL>LUX\\rXUWXXWUXUXUUUULLLNLLLLLLLNUNLNUUXXK=XULUUUULXUXUULKKLL>KLULULKLL=KL\\XmrXXLLXUXXXULLULNLLLNLNL>=>LL>',
    'LLXWUUKUXUUUUUXXXXUUULLL>K>>KK>KLLUK>=KXXXrmUK=K=>LX\UUUUUUNUUNULU>KLLLLLNXUUUUUUUKLXUXUUXUUU>K>LL>K==KLLLLLLL>UL\rLK>==>=KLUXXXULLL>LL>L>>=LLNU=>UUUWUUULKKUXXXXUUUUULUUULLLL==L======KUr>=>===K=>=>=KU>L>>KLLLLLLL>LL==LULUUWUKKLLLUUUUUULXULLLUUUUULKLLLLLK',
    'LLrX=LLL>>>>>======L>K>>>LELLL>==>>LLUWLXULLKL=LLLLLUUUUUWUUUKWXUULKKK6KK>K=7767=>L>LL>====>=======>=K>K=K>=UUUUUXULLLKLXUUULLLUULLKUL>.(#  $,<APX[[PNUE7;6.36>>>=>766666=K====K==7>UUKUWULLLLKKLUUUNLLNLK>L68)":94MF_ccccjjbjagVVLK=.16KPUL>LLLLUL=K7=>7663UL',
    'WUXLLLLLLLKLLKLKLLK4128I?Qcjgkjjbjbjjjjjojbjjjg[X>.$7ULL>LLULK>>LK==>LLUUUULLLLLL7LULKKK=;<DFRggjjjambopooojbjjotooooojjjj[K.$7LLKLLUUXUUXUXUPLLWUULLLKLL7K7K=744<^ckgca[ombjp_E_c__c_c__jjooooobojj[P/$=ULLXXXXUPXXXXUKUULLLUKLL7LL3;D8_gcjjcjckj3ElE*%1____R',
    '__cR__gkjooooobp[7#.LUXXUPXXXXPXLUUULULLLULKL30Ch_kgbccj_gR*[6/&*+Dg__RR__R__RE;_RjbmtpoobU($ENNULN>>>>>LULKULULLU7R>2hgbgUgggc_hR#XX/&1+2DR_hcRN_+4g=/>$R[RKmXmuvobA+LXXXUULL>>LU6/6LULLL74hRcg_RXg_RRcR;1E!%0%!&(6=6_=Rh/#&&Ly0&_bk=$(/6ot[3$1222545457RcbXN',
    '3=LL8Chcj_RRhIC&&Rh*$#?4!%1bov>$;cRR*%%)+aV#>c3#!$# ;vobL$15222282opmtroX=ERh_jRm_GJJGhGhDC2$$N*%4oo=3#!+Dub4)))!+4!(((($+*%*jtojR6>L??814bK=76K\[;RRggU_D8hRRRRRhDG8(0&0bt=3$$##&*NxP1)%%%&/(1(*++!*UotbaRNr\3$LrL=K>7=>NDRhbUphRR_gRbc__hc66E0&LN&&**1&&#)U[',
    '>&+?1&001(*+*%%VXotbN>=/3E[\KLK=K=PRRkp7XgbggR;_k6*2+EP>MM;0)++$%2++2MXPE11[A06*00***& E73tpb3/UXmL#L>K>7>RR^cURk_cN42&2_*+!#!=;E?;;12E?E;+9D_opRF9*%040*+*0**#4[.XtoR6>[mUKLL=KKRR^c_Rk_gRUpb1&*2+#!0E4>E?E44!+DjoVN_fpuub110*++1**/$##bj7Xpb67A4UULLK>K7Rcg[',
    'gc_gRXtvE+)+&!$04=ME;?;11*!5t>;1*&0R610&+2540)+")"RubXtjE6X1N\LULK>MRg____ckc(\t_41)22&#*>P?PbV104&%?V;&%! 0;4+*22+*5]]]]]_bo\tjR;U\X[UL>KRf_g_bcc__R(>vo;*+5)*2+Vb[vtE+011));A+42;?4;0+54$!%EY?1$##$(UpP3U[XXULLLXRg_Rg_bcjgR/vb4&8CIQl;;pPmM+0;14)%_M4DTkD41',
    '0252$$!+!  %;P[N6RX3LXXXXLLUNEfa_c_gggpo6mj0*Decjp1!Qb44+AbM;+!FjY_cvM+1*+21&&%)**E[ovENUoN7U4E[>=7>VD_bjgggcbkpNt>0jkjtvE&!Mj44+At[;)!?4HJcyv?+;A;1*)%%2VtotK#!vxN6P[1;vrtmcccjpcgbgcjpjN4_opo[>5"2j;4*9;bv?%%5?___pN/$(&*151)+AtNN6 !6toN>MX[[[mmo__cbpgghmg',
    'gjp>*;MP;9JhJclD*2M1>t;%)QkccR/##$##&!4F0%1[N%!+>p\j>>PVV[KLU\a__bccbcghmhtR+_rRJhg___f`<<4)N[C5<icgc<,($$&*$$!&48)%4;MjtU\[7>LKK>UXX\[_c_gggcbggjkghGRCJ_c_Tg__e^FYYM]5T_agIGH$$**!!%$%%IkR_gjpX3\_APrtomUXm\XcRgcjghRhjggkc_^RRRc^J_c`ccfgA4)<RPg_IJ8-5)#&**',
    '+!,Igcccajb\gRIREERVX\m[UaRcggg[cjhjhbcghfff_ffR_f_fRF<+-ig_Mc]HCGG:%$$)*:ef_ccRcjbocRa\PV[mX\m\Ubg_ggcghbggg_hgggc``fc``f`^_^C5,eMR=ccGJJC]-!2#5Hkj[N9R_bXk>?trtrro\\m[X\j__ggccghjhjccgf`R_ffcfffff`^^J^RRN_f^JJ^DDC:55#0*& +pu\bP2brbmbmo\mm\[m[gRhpkgkggkg',
    'hgfffe````hcf`cfggkgf`RRcgc_R;:B:eE %)!%%+mjN&_rmormmbm\m\m\X_kcgkhjkhkggkhgfgfhfcfffffgRPfg`h>=RcgcRJB-:po%+)&!!;Y_9>rmtr\bm\\mm\mmURjgRkphjjghggggffffffffffcfh__gg_`h__ggcJJ:bu6)++%!EjRDRrmtrmm\\mmm\mmXPLNkgRkpkhjgghgiffffgffffffccc66ghgfffcccg_ppJ")!!',
    '%EgRCYrbtv\mmmmm\mmm\[NPLXlhRkpkhkgggfffiff_Rchgfffhg6/lN_Ecgig_U_C-:-"1MaEFYrmmvmmm\bmmm\mm\PNPNNPm_Rcb_khkhgif`fh_hgfcf_RgghRR>E>h_Pck_JJCJJigQ(3[ormtrmm\mmmmm\\m\NPPPNNPochRRlkgggff```ffffff_/Rgg_cgRR__.PUgkjguuP3(Loomomvmmm\m[mmmm\mXNPUPPPUVokcRRkkkf',
    'gfhfffgff^hfREhcRlih_gkRUXUbtxY(#6mtmmom\y\mm\\mX\mm\\PNNNNNPPN[mrmRR_glklkgigfff_fkffkg`R_g_ckkoxxjK(8?[obom[rrmvmr\[X\\\m\\\NNNNNNNPNX[mop[___cgilkliiiRNiggggf=RkkkpppKE/$=FRm[[mrtoo\rrmrX\Xb\mmmXENENNNNPPP[[bbbojbRJ^_cg_gklgklllklgjkkX6R($/;RFMP[bbVor',
    'rrrrvrtm\mm[m\\EEENENNNNNPX[bbbjbjbajbVe_RJF^^RPMJJRD<C4+;1?DAAEDVmbbmbttotmyrtomm\bm\XEEENEEENNNPPV[bbbbbbbabjjjjgac`RDPFRFD>;;44;;??MDMom[[btvtrrmvyrbrboommXEENNNENNNNPPXjbbbjbjbjbajjbbjaY_bYVVPE?;16;;;?AAMR\bb[btvvrtrvyv[mtmt\mNELEENNENNNNVPaj[bbjbbbj',
    'bjbaaaaY[YVRPPM>;444;;?AAM[[b[YoyvvtrttyvrKUomXmPRNNNEENNNPPX[VbbbbobjajbjajabaaYYYPQME?;1144;?AAR[mb[[vvvvrtrotvyr>vom[RYNENNNNEMNPVotPbbjbjbjbbjbaaaaa[YQQPPM?=44649?AAR\[mMayvvvvtrXtrvvmLtmNEENEEEEEMEEP[r|o[bbbjobbjababaYaYVQPPMEE;=44;;?AA[\obPtvvvvvtt',
    'toorvv[6XNNEENEENEEENV[vy|tjoobjjbbjbaaaYYYVQVPPA>;;11;;?AR\[o[vyvyvyvrooroorryoXNNENENEEEEEN[byyyyyvvtbojbbjaY[YVQVQPFNE?>4444>??VmmbtvvyvvvvtoboorytryPNNNNEENMEEMP[oyyyyywvvtbbjbbbaYYYYQPPPMM?;646;?AAbUbtvtytorytroobmotbmtNNNNELQZZFNEVmtyyyyyyvvwjaooaa',
    'YYYVYVPFPMEE?;;4;?;V\Utvvvytoorbmoob[bombbNNNNEQ`^^MNN[ntyyyyyyywvtttvoYa[YYVQVPMME?>;=4=;A[Lryvtvvytombvtbb[[[obbPNNNEZ^dYNNZjotyyyywyyyvvvtovbYYYYQVFPPMNE?>;;;;Xmtyttvvvvvoorto[ob[[[bbPNPNNQcQNPVdpovyyyyyyzyywvvmtbYaYVYVPPMMME?>;;>Novvvtvvvvytrvytoobmb',
    'jmboPPNPNNPNPPQanoyyyyyzyyyvvvwvvjVQQQQQPMQM?E??Nmmryvtvtvvvvvvvtvvoob[[YRPPNENNPMNPPPV[ooyyyzyyyyvyvvvyyytobVVPFMPPV[[vvX\trovomtvvvtvttvmV[YRPE?M?PMNMPPPPPVV[btyyvyvywyywvtvtvw|yyvvtrrtrvy|mLWrmrvtromvtvvvvvvmoror[voX\PNPPNPPVVQPQbtyvywyvywyvtrtrrrwvwy',
    'yyvywyyoUK\mmtvvUkRmvrKLU7.3.3K373.7KpPPPPPPPPVVV[btvyvywyyyyvrtrvvortvwvwvvvtmXU\XW\tvvKl=mmX$>E##### #$..37bPPPPVVVQVVZV[syvwyyywyyzrrzyyyvtrrtvvvtrrrm\\\Xm\m7XXL7.$.7#$$...7KKKKKXPPPQPQVPVVVVVoyyyywvyvvvvovzyvvvvvvvvtvvvtvtvtrommm\\mmrmrmrrm\rtvtromro',
    'PPPVPVPQVQVQV[wyz|zvwyzvvtvzyzzyzyyzyywyvyyvvvvyyyvyvrtrrrom\\m\\\mmmm[bPPQPQPVPVVVVYZVtwtwyzvtotvvtboooojobobbbbbb[b[b[[[VVVXVPXVUVPPPPVPPPPNNMQPVVVPQVOVQPZaPPPYttvvr\mttMA?<?????A?A?<??A??A??AAAA??????EEEEE??E?????VQVQVQVPVPVVVQVQPaosyyvvttPAMMMMAM@AAA',
    'MMAAMAMAMAMAMMAMMMEAEAEAEEEEEEENMEVQVQVVZVYVZYVYVYVYbtzvtotoMMMMMMAAAEAA?AAA?A?A?A?A?AA??AEA?????AAAAAA?9?QVVQVVVYVYVYVY[YY[aoyytryaMPOMMMAAMAAAA???9A?AA??A??AAA?<??9?99999555,,2YYVVQQQVQVYVYYVYQVFVsy|zoPFM`TAAAAAA?A9A@??9?9?99999995995855555858,5,5,QPQY',
    'VVQVYYYYYYYVYVZ`QYaYPMMMIDAAAMAA@?A9??9?9?9??<?99995855989<955558,25QQPQQPQQPVYVVYQYVYfi_MMAFMMAAAAAA<?999??<?9?9<?99?9<<H9998855555828,2,2,PQQPQPQVQYQYQYQVQY`ZQMFMMDADAAA<?A?<?9<99999?9?9<99<<9985<C8952,52,28282PFPQQPQQQYYQVQPQPFQFMFADAAAAA<9A9999A9?999',
    '99999999999599598888582828222,=9ADCIT____^_T_TYcYTR`a_cT^^`R`f^ICJ^jpppppppppojbjjbjjbjbjbbb[XVV7..UXU<8I_JT_c^TT^_T_T>QT^^ARgc_J_RR34F>1?RcgjVppYXk_pppjjojjojjojjmb[j[LK..KN5<I____T_TTRT_FV__g_^R?c_c_c>RRRcR=N__c_RccR7KEY_jjppoojjbjojojobbm\X7.6I____^_^',
    '__RE_ccRc____^____Rf>=g_cR_c___=>RRL_EYfRD_jjpppojojojopjjjb[XK7__c__`__Tc___T_RTR^`_R^_^_RFRRLRRM3NgRRRRRR_gR>RM=RcLNcpopojojpopoojjj[L_c____^_ccc__^I`f^c^h_R^R^RE_>6RII6_kR>_RRRgfR6RhRc__LRjgpopopojoppojjja___T__Fcg___^__^DR^R_R^R___RRJERhIC8^REcc_____',
    'RR7Ng_ggR_jjpkh[popojpopojcc_TTcc___`_^cJ:2DRRJ^RF`RJC8^ED^188R__gcj_R__RR73R_RRX_c_73R_ppopoopojjc___ccc__FRT_JBJ^^R^_RRR^CB^RfERRAD8=RR__RRNR__gRR7LKRRgR7K(3gktpppopppj__ja_gc__RRR`IJ_RR_^_R^^`__cfghghR=N__U_RKRERERRck76RRRRb7RRRggbbmotjoopgRFc_g___RR^',
    '`RR`RJ_^R^R___h_RRacNRR=K7.cg=h_RR_h__cRU7KKRh7XRXkc77ptg_[pg_Rcc___^DRRRh^_^_h__R^`Rcc.ER>cNl=.>/=RXhRRL_g7R[RRR7LhRRKLRRckRppRpLR_ccf_c__^_chEE^_^_c__RR`c_`R=RRRhP=LRL.L7.XKU>KRXNRRRcNLhRRX=R[RRpkRbRNh_c`c`c_____cRh_`c^_R^RR`cRRFRR_ccR.=hRRRhKNhcR_=RRR',
    'XRRh_bkRURRg[RKbRkg_RRc`__R^``_^``c_^_`h_RR^_^^RRR?R__RE>LRRR>>Rp_Rh77LRRRX_ccgR77KRRcULjmkchR___`___`_c`_^c_^__`RJc`cf^RMRcRLRchD7L>=RgXRRc7NR_ccURRRgc..h_RURR7.ljR^c`___^_^c^c^_^^__R^^`_f=RfJRR_RRR_cGCRR__c.77RkR77hR__77hkUURmU7EhKR[kc^c___R_^_`c`_`_hc',
    '_^^`IA^>Ehcc_gR>RRRhBRRRRkRUggRRRNXRccK7KhgUKh7/hmRX7_k__T_`c_c_^R^_R`EReR^hR^hE6fRRgRER>7NRhhMRR7khU7Eh_RRLRhbKLRhUR_RUbR_RRRkg____^>ccII^^^D;R^^RR`gfRR`JR_RJR=LRcgaR_.7kbRRU77RhgRbURRRXhRRgcRkXLR7Nc____R__g_cc_RRI^cc^R`c_N_fgcggRR7.RlL7cc_KkRR[7>RNccRR',
    '7RRhXU_jg[KRh[L7Rcc_RRERg_cc__RRhc_gR^``_3Rk_cggREhKRR.Rh_REgRUhRRRhRRkcRXcRgRRU_hb_bhR_RcccRRgRcc_c_hERc__c_`c_^E3ig_ccRR^RR>RgkgcRcpkRRRRR_X_cU/7cg[UL7RgR__jkggcgR3=FEEf_`R6Fc__^`_^`fRE_f__fR_cgg_cRKRgcK_k___g_R7cRhU7UhRRKRRcc_g_cggjcgR7RRRfcc_cc_`_``f',
    '`RRhRR_k__R3NggRR_R7ggKRkRRggU7._kkLRRR_RRggggcRgg_NgccgccRRc_```_^_`_`__>>f`g_RRi_R>gcRRhc_KR77ggRRh_LUNRU3LRgcUR_Rc_gccgc_jccgccc_NR`_`_^`^``^RR__c^CRRRh_Ngg_ERc_3R7RRkhXRcc>.k7RhRbh[RR__c_cjgj_caRjc__hNR_`_`hcf``f`h_cI88CR=gc_cRg_hR_R[RURXcUEhR_L>RR[c',
    'RRhjhmhoh[hbhjg_XRk_PPg__hc_>`__``cc_gCBCG]E_kggRRRLR_cg_hU_g_RRhRhRccRRRR_cgRWR__bgbcg_KRgg_RgRRc`R>``R`c_`g^B8BC;EcRggR>cNRgc_R[_7khGDChA>kc_RhRRRk_3LhmhRg_gRP__gc_cRRc_^`^cf_R`cg^B8CRRRhERckRcc_cgc[RR77RhRIGRR_phR_RRR_RL_R_R_Rcggb_kbcNRcg^c`^`^^^_ffc^',
    'hRh^RRR^NRcP7RNRRkgRR_N7RhRJh7_gU_gcRhc_R_R___g_jcR[k_R_gLRfc`c`f`__``fggggcREhNLc_7=h7R7_pgR_h__cRR_hkRRkjcRck_lg____g_kc>Pg_RRR6Rg_``c`cR^_gcffccc_g_Rcc_E_c7R7>NcggjkkgNRh_gk_R_kc_cgKNRRhg__kj___khRR_gcfcfc`_fif`f__RkifcgggRRhc=.7NLLRc_kkch>RR^c7_J^Rg_',
    'RgRRR_kc_RYkpkjcjcRRgh_c`c_`fE_f_R``RRRRRg^JDh^7KRL>hjR_bRgchJIJ_KhCJRRgchj_hg_c__YgVcjgkR=l_cc_hcfffR_ffkkfG84J_kR_RDJERgRRRKKRUKL_fRCJRRJI]RRgRcccgc_cgfgckggggj_gc__`cfc_cffgg`ReC8CC>hkfhRR_RR>RR.Kh_hR7c^JhcifD_gc>L_RRR___R_jgjcjgkkkcgRcffcf_`ggccJRhCB',
    'GJE_^ggkgg>=>hhR3RgcRP_R____i_R_U_hR_JRhgcR_kgjgkkgg_cgfff_`cfccFRc`i`8DRCDhRcc`_hRNRRDhR_kgR_RVRRCJcgLRRRRch_cV_kk^kkjkcgjccgcccffcfgk`I``gg^CJCRhgREPf^`hRDRGRh_gggR_fcDJfg_kfRDR_RfNN_RR_pkRU_[ggccRcfcgf_`R_cNg_^fhRhhjf`RPf^]]]JR]^_iP_gg_Ri`f_cgcffIFR^c',
    'cR^R^gjkR7Kkgcgggcgg_JEEE_RR_gfgiRcV_c`Jff]JJIJ^RRg__g_RIhR_c`cf_fg_Rff_chgRRcjjgU>kgggcggg^I^R>RcFFc_f^gTfR_``__`f^J^`fRRIT`k`ARaN_Tfiggfc_Y_RJRcc_R`kgkRLkccgggggc^RRE_I^_R>c`_f`ffcR__ckIHcg_T^J^``ggccee`R=f_RRck^^DJf_^RTjkjkggcgggggkkf^^h_RR`R^fiffffcc',
    '_PEgg`IYcJTf`^`gff`ffRa_PRc__kg_hR^_^RDkkjc_ccgggggglk^CRggfRJJffc`fg^_`f_R_Pf_`f`^T`f`gPERRc_R^^;`__ggg``^^h_Rckppkggggkcfkpk_RJ__gI^=_ff``f`fi_RkIReJDTJHJRNRNP=R_Jg`^fJJ_c_gg`hRD__I_kkjgggkgfggkpkg`^^Rif`cfffff`gf`cPf^`^I?fgI`Q>^R^`^`^`ffc_IR^`fcg_RRJ_',
    '_ckkkkgkg^ggkgcgkfJJf_gk``ffgiffic^Jfeee^hgkff`^`f^eR```ggg_JfIFfggff^RR`ckkgkgggkigk_`I_kRHJMckccfgi`fffi`Tfe]e`R_^`iTRT^^^f`f_`T`gAfg_fggkkcgc_ckkjggkgkfcgiJCRii^J^fgigggf^`igic_ifi`iY_`fg]JCJ]Je`f`_^`gfffgfgggpgcR_ckkkkkggggfgkcgf`ffT^eiggif]Sfffdiiig',
    'fc_EN_ff`e]]HH^e``^^`cf_R``cfgptgR^Tkjkkgkkgkfikgffff_f`fgffifffefffiiffeSJJJ``ikdeSB-@]f`ii^`fg^I^^_gpvkJFTkkjgkkgikigfi_f`fffe`fffigik^iidfieSG]^JHG^`if`JH:-@^f`fficieIIJ^fgtuIFepkc_ckkkRRgfffe`fffikiikifiiinig^T]]Sef^JGHS`ifeS::HJifficig``^RJ^gpw`Hejk',
    'pg_gggDRiffh`f^gfikkffididifkifJT`ii^^^IH]Ifg^]HSJff^ei_fcReeDI^cptgJ`kpkgcgkk`^Rceffe_fg_fikiiiiiidklkkf^``i`eFJHIiideS^^e`^`f`fk`^T?Rf_pupckkjkggkkgklNE_RfRififcfdffiiiiikklfeeCIIJ^T^^e`akfM`ffefiiffkcR_ERgTpppppkkkkgkggfffiF_ff____i`_fikikiknki`e]JC<G',
    'JI^^fT^`giif`fffffff`c`lggjjjjpppjkjkgggkggghcgf`g_cgfigiiffikkiee]]GHGJGSf`i```ff`ef``ff`ffgfccggcjppppkkkkgkgkgigfggfgfiifiifffiiedliee]]]<JJDH]^ifief`e`^ffiff``ffgggkjkjjpoppkjkkggkkgggfgigiggfgikiikiilki^]f`AIee;DHJi^^i```f^ififf`cgggggpkjpjpptpkkjgj',
    'gggggfk`ikfiifiliiiidipkf]`iJI;eiTJ]^f]Tifeifff`fcfgfgkgkggjppjtp[pkpgkgkgkggiigkiikikikfggikllifefi`^TElfISef``iffffffffg_`gg`aggjppppttbpkpkjjjkgkgkkilkifgigikiikilnf^`ikieR>acef_ifffiff`fgfikfggkggkppkpoutmpplkkkkkgkkkkkgiigfigigigikgki`ffikilN>PPMEig',
    'fi`fffffigiggcggkppppjppoWkjkpkjpkkkjkkkgggliigigiffkgTaiggikkklVL>NYgiffif``ffififgcggnkpkppptpUopbpkpkkkpkgkgkkiikllfgikgggi^Tiggkkkkg^cPEgig`ffff`EDe]^fkkkjpppppptmmppXXkpkpkpgkgkkkkkkiligkkgikig_^llkkjkgTI^cglfgifeeRERJ]J]JTgkpppppptp\uoXUUpppkkkkjkk',
    'kkggligikkikigicQilulgpkiTeQPkiiif`RR;;;;CJJJ^Rkpppppttpp[Ub_=jpupkkpkkggkkgfghkgkggfkiliklllpkpikfEligfi`RD/>RJAhJJI^__pppptppoX7bX6?cjppklkupkkkkgkkkikliikikg`kgkllukfigkigif^e]hR;DhhRh^Ihgcppptpooj[gk...gjkkppupupllkkgpgkflkg_kkcgk_kkuukkkkkgilfe^eefh',
    '_hR^_fcggppptpojjbcb[7$.gggjkpppukkkklukjgkkkigkilkkgVfRkkklkkilkf]ee^_`__gRcgkgkptpppb[cbcRN4$.ccgkbgpppuluplukkkkggkkikgkllkkckkkkgkpkfge]fcfRcggkjkppjoppbjRXcRX3+:8Acc_ccbgppppuupulukkkkkkklilkkflkukkkklulkif]`gfRckjckpppXbpj_[R[Rg>$$2(\_ggcccgkjkjpuu',
    'ulkklkkkiiklkllgjllkikkkkukkgggkkkkkkpkpbjp_jcjcaR_8$$3KWmgcccgc_cggk[gpkplpklkkklplnilukkluplkkpllkkkplkjppp[bpjjcb_[R_Xc2#.UyromkcR__Rccgckgkkkbklkplululllplukkklupppupplppppppjpp[jgj_bc__RcR4$7\vm\mmppkfR7NR_cchpgkkkkkkkkplppuluuuppluuuupupupuupupjpjg',
    'bcckjbcERB#$KULLULUNNValgNN=Rcc_ccc_gkkkgkkjjYUaupuo[jppujXbppkppkpkjcg_cg_NR_c>D23>>=;=;444VPP[jk_RRRRLNRc_RccggjcjcjjgkpjjlpkpjjbUakgkggccgaPY_a1",H;+5111++++)+"+VPVPP[gkg_RRF;iggc_c`ccc_Ygkgkgbjkggjgk_gkgc_ggYYT6;IH,,--*1++++++++2++2PPVVPVXP[jkg_I^gc_',
    'c__cf``egRkcjVcccgcfcikg`ca_QM?-54::"*944+4121+2+++++2PPPPVPVVjpjjbjgcg_cRVRc__kY7caQMQZccYNK?E;@:SFDH@:@15@6;4212+1+2+1++"++2PNPVPVVVYaYV[ttpplkkkcaM:`f_RQDA<5`c_33$.+=2SSHOF@??;;;444212+++++++2++2NPPPPVPVVVVVQoyyyywppor\Sinid`^VZOSkZYbadb[NZFM??>?;;;54',
    '441211+1++++++2+MNONPPVQVPVQVQaosoaYYYYjjjbjbnsujjppjpujVMMA?E?E???;;;;44441214+4+1++++2MNNPNPPPPPQVVYQVQQYYYYQQPQFPFPFPMAAMAAMAAEAEAA?????;9;;;5442112+++++++++EMMEMMPPPQVVQVVVYVVYYYYYQQQQQMMMFMMAMEAMEAMAEEE???;;;;4444211++++++*++++EENMNMPONPPPPQVQYYYQYV',
    'QQQYVQQQFMMFMMMMMMMAEA???????;;4424121+++0+0+++++1MEEMENNNPMPPQPVQVQVYYYYYYQQQQPFQMMMMMMAMAAEAEAE??;;;;;;421+++1*+++*+*+++EAEMEMNMNPPPQVQVYVYQYVYQYYYVYQQPFFFMMMAMAMAAAAA????;;444441+42*+0+*++)++AEEMMEONMOPMPVVQVYQVQQYQVYQQFQQQPFMQFMMMMMAEAEAE????;;54424+',
    '94*+**+*++++EAEAEEEMNMMPMZPQQQVQQQPQFjgaTQQFQQQQFFMMMMMAMA?A??;?;;;4441++++*+*+**)*+7.7.7.7.7.7.7.7...7...7.7777777777777777777777777K777777K7KKKKKKKK7Ktrvbobbbtzz~~~~||~z~~z|z~~~~7.7.7.7.77.7.7.77.3..7.777.7777777777777777K77K7K77K7K7K7K7K77K7KK7Wrrrbob',
    'bjvzz~|~~~z~~~~~zz~~~~K7.77777.7.7.7..7..7...7777777777777K7W7W7777K777K777KKW7WKW7KKK7K7Wyrrmjobbxz||~~~|~z~z~~~z|~~~777..7.7.77.777377373..7777777KK7......77KKKKKKKKKWKWKK77..7WULLUKLLPyrboojoyz|~z~~z~z~~~~~zz~~~>==>>>>>?;???;;?;?A?AMW9>?>EE=0/$$/&(((#',
    '&36NE>EEEEE?=6&(***&11=EPMEDErrbojmkyz||~~~~|~~~~~~~z~~~9?9??99?99?>?9;9??>?;E\4;>;E4$!((&&(&&/0/((36?>?>M6*&&*0*0*10&!*>PMMErrooojtyz|~~~~|~z~~~~~~~z~~?;9;????;??8;8;2;8;?;RX4>;E4$&&&$&&!&$(($(3/#0M>A=&&**010**3111%%6MPAmpojobty||z~~|~~~~~~~~~~z~~9;9?9?',
    ';?;?>EE>>ERL;94XU4??;&$$!$&&!&6&//&!/3$3>N=&**0*03631313100%&PAVooojbvx|~~~~|~~z~~~~~~~z~~;9?9;9??8;mqyWqvqr>84bE4;?0&$&!!6>#&6&&&(*//&3(L&0***&**/160636311!=RUtoojjv||~~~|~~~~z~~~~~~|~~9;9??9??;8rvqvrry\;;8m>;;>&$&&&#6=!%00/(&(/03/!00***&*&16*6=*111160*',
    'XPooomoyz||~~~|~~~~~~~~~~z~~9?9;99?8;Eqvrrqrq[;;;r6;9=&$&$&!&/%!&(&(/(//((&****00*&&L0&L003*06*%LPopobpyz|~~~~|~~~z~~~~~~zz~9;99;9?;8RqvqvvryU8;Em4;?=*&&!$!&&$$$$&(&//$1&=6*0/*0*&&0*!*101013%&LVmpmjty||~~~|~~~~~~~~~~~|z~59;98;8;;\yrrrqyqE;8N\2?;>60&$#!$!',
    '$!!$&(&/$&L!UU!6***/****&**&&061*/U[mtpmv|~~~~~~|~~~z~~~~~~z|~999;;8>8;rqyqv\\rA;2RX4;;D1*&&$###!$#!##(*!P0&rr%&1&!******/**&&&046\Vbvrpy||~~~~||~~|z~~~~~~zz~5;8;8;84Arrrrrrqr9;2mN4?;>R&&&0*&&/&!$&!/&113mrrX#%00**&&&***010%+6XrV\vrry||~~~|~z|~~~z~~~~~|z|',
    '99;8;9;8Rqyqyqyy\;92o>;;8=AE1&1RE;600&&1!*/(tr\XrX(%+0*&%!&&****%0Wv[VVvrv||~|~~||~|~z~~~~~~~zz|5;8;;8>4XyrrrrrqV59;r;8>>;?RRR1/*&&&&&+=LX\rvmXU[rr=***&&%+0***37myo[XPvrvy|~~~~~|z|~~|zz~~~~zz|5;8;8>88qryqrryyL54?o4;?;?;ER\RN>3/6Nm\mvyyrmXUNU[obN0&14*0101',
    'Kr||rmPPNrvy||~~~~~|~z~~|z|~~~z|zz5;;8;?8;tqvrrqyq995Nm4?8;AA=/$#$$&/66Uy|rrr\XUNPPV; 1*****0+%&+>\mmVPXPovy|||~~~~|z||~z~z|~~zz|z5844?84Rqvyyyyrr952R\2?;E4/(&&$%*!### #Xr\XNNNMN;1)&0110&0**!%%&%*NVPPA[|||~|~~~~|||z~||z|~z~zzz;9;8;;4RyyqWqryr4;2[X2??0((*',
    '*&$&*&*!&&  &>PM?AA*!%*+000011610**%%11NQMAP||||~~~~~|~|~z|z|zz~zzyz5;8;88;mqvm\rrqX552mE;8*$&&&&&&&&&(//***! >PAE;&%%*)*&**%*061111**&&EPMM||||~~|~~|z||z||z|z|z|zy9;;8648899999959999o>94$/&$&(*&&&&&&&//&*% 1P>!+0)%&*&**&%*001646++%&NPEy|||~~|~~|y|z|z|zy',
    'z|zzyz58;A4;;;8;945;9992;r;9&0&$&$&&$&&&!%(*//**%!P4!0**)&&*!=;!*0>**161*)*>VMv~||~|y~~y|y|yz|yz|z|zyz;59?88;8;8;8;49??2Eo4;&&$!&&&#1&&&/0*///&&%!U[)*1*)&**%=>%**N*+1110+!6VAr~||~|y|~yzyz|z|zyzyzywy5;9868>8=8;489?9;2Rm;4$$!$&&!&=&&&N&$*//($%!6X)04%%&**!6',
    '?%*%L+1600+0)*[Nb~||~|y|~y|y|yzyzyzyzzyy59;;8;868;8;;9??82[X80$&!!&&!>0#!0U&&(*00&!!02++1%!%**&*40)&;10+*)1*%!UPV~||~yy|~|yyyz|yzyyzyywy48?8;;8;8=848>8;;8\N;0&&#!!&%1&!%X0&&$(/0(!!1V%00%%!!%&**11*00+*)*+)*1[PP~|~|yy|~|yzyyzy|wyzywyw14448;;8=848;8>8;4t?90',
    '&0#!%!&!%!/>((!$*(0&&!>m%)00&%!&)&*)1+*+1+*+*+%6mPN||~|yy|~|yywyyzyzwyzywy44248;8;8;;8=?;?8;r;86&1!##%!&!$! &$&(&(/$!%[r;%++1*&%&%)**11+0))*+*)UoVEy~~|yyy~|vyyyywyyywywyv48;4;?;8=8;8;8>84Ao2;>&00!!!!!!!!$!$$&/%&&%0rmmN2200*%)*))*++11+*)0% XoPEr~~yyyy~yvy',
    'wywyywywyywy;;8;8;8;8=868>8>4Rm248=$*0!&#%&$!!$&&$/&!%0mo\[vU!)+**&%**%)**+++0**&>mPAm~|yyyv||wyyvyywyywywyv;248;;;8;;8;8;>84R\2;?R6#&0&&!&&&/!(&&**%/mv\VU[rP%))*+&++*0)%**1L16>mVPE[~|vyyv|yvyvvwyywyvvvwv4;448;8=84;;8>8>4mR18;?R>$#%%*&&*0&&&!%#7mymXNEN[o',
    'X0*))+1+*+1*4>>*3mtm[PEO~|vyyv|yvwyvvwyvvwywvv454;?;;;;8;;8=884r>2;9>?RR6(#!%**&&  /=\vymXPNNMNPjjX=+%))+*%1N>UXr|r[[OLN|yvvyv|yyvvvvvywvwvvvw;428;8;86;;8=8>;8r;8;?9?ERaj[=&*/3=Umy||rm\PNNNMAMMYpub1*+%%)*%*Uy|m[PNPN?y|vvyv||vvwvsyvvvvvwyv2418;;;;;868;8>8',
    '>r249;???AR=0!&&0/$(/6\\m[UNNE@?EMAMP1040+*+14+)! L[VNNOE9m|vvvvy|ysvvvvvwvwvvvv44;8=4864;8=8>86Rm48;??9;=&#&!/&&**!%!  1NVME?;AEMMM+!+11*41+++*2! *NZNMA?[|vvvv|||vvvrvvvvvsyvv424;81;6;;;8=8>;R\1;;?D0(#%&*&&%!!*/*(&* #6O???AAP;*&61*1*%%&*&%*))!!1PP@?P|rv',
    'vvy||vtvsvvsvvvvwv;;;8644444;;8>84mR18>D/(&&&!&!%&&%&&$%(0%! $NE??M4!*16%!)%*)&*01*)&))%%XP?Myvvvv||||tvrvvvsvtvvv11448;666;8;8=86mE4;?0(&&*(&&&%&%&&%&/&//** 0PEEM%%61**)&%00)&*011)!%+!)NVEvvrvv|yz|vtvsvvvtvsvv(044161486;;68=8r=8;8$$(&&*%!&%!!&!*&***//0%',
    '#>PN;&0&11*)1**0**)*161*%))%)>Orvrvv||||vsrvtvtvvvvv1490/0668;8;68>Er44;;(&&*$!(&!!*&&#*%%&0*&** &VV106&0+))1300*0**0600+%))! =rvvrv|y|zyvvtvvtvsvtv$0?4;;06;4;8>86Rm18E($3&*#%&*0%1%&%00 &/(&&/&#X;&61=0**%11)*06+*01100*!)"%4mvrvt|y|y|vrsrvsvrvsv #0/48//44',
    '8>8>6Rm186$$&&0&!&&&&6%&!!=!!$*&$&* X;0=&11*0*6>&**L=%0*1010*)))N[ytrvy||z|wrvtvvvsvvv(/$(($$(068=8>;mR18/$*&&&*&!*&!6!!% 1/!&&&&0* L2%=**11006>)/%E[!*0*&01**))V[vttv|y|y|ytsrvsvvrvt04($$$$(18;;?8=rE48($0$&%&*!!&!6&!! (6!*&%(&$!U4%=0&/1/&=U**%1V%&10*04*)',
    ')0XVrvrvy|yz|zrtrsvvtsvv44/$1&#$4;;68=8r=4?1$*&!!!&&## //#!!!0&$&%&%!&r[)+=&*603=[0101L006300*1))=[Ntvrt|y|yz|vsrvvvtrtt4/(&?>76448=?6>t128=$&&#!&!&&!!$*&%%# 0%&!!(0Kom1)K0*60==>016361061*+0*)!LmNmvvvy|y|z|vrsrvvsvtv/0&/mU\L=8=8=8Rr2;;>&/&#%#!!!!$%&$&%%$',
    '%$&$%%3Xm\=%>6%6133*&*316131&***+)%=mP[yrvy|yy|zvrtsvyvttv$116XLW\E>0=?6Xm184?0&/*!&!!!$!#&!!$&!!!!*!!Km[XV%%>0$*0130**16600&%*)%%%>[PVyvvy||zy|ysrrvwvotv(;2LUKUXNE3;86oR1;8;=$00%!$!!!!(!$!#!#!#)%!=mmXP\E%%60&&*10/=33300&%+)*+3r[PNvrsyyyywzytootvvott;41N',
    '7KUWRL>>84rL24;8E1#3/!!! #!!&&&$!&%%*!/\r[NNPm4%!6=&!$$/7*$01*+*%)43XoVONv|yy||||||vvvvyyvtv4$+NWXUWXR>>8>r>2;;;?R*#00&&!!&!%!%&&*%&*(\v\VNENZ\+%%660*&&&(*00)%)6=6Ur[NNEryryyyyyy||||||||||((/6XW7$7b>E>Er;28;9;?R1##13&&&&0%%*%%#$7rv\VNENLOVV;%%+6410+**0)+',
    '0>>3\vmVNOE\rrrrrrrrrrryryyryy$($$($$#X[>E8Rr24;;8;;ARN0!!!**&&*0%  7Xvv\VNN?@L?AObN2))&***)&)466KWmv\ZUNNEXyrrryryrvrrrrrrrro$###/$#$\N6>4Xm2;8;;A?;9RRVE1%#0*&$(&U|yrXVNNEL>@?A?MbobP0&0**1>71\rvrXPUOUO?Oyryrrrrrrttrtootot4###66$$X>6;1mm14;;8>?8>;?Mapojb',
    '=*%$=\t\VNLNN@;;?@?9?MQaostbmmK=1&XyZXOLUOLE?L|yyyvvvvvvtvrttrtt9$##6937X3444rR+84;;??;??AA>010%! !!#%==LENOK;@;;???<A?MQYP%%&!!%##6LUXOUN@E@9y|y|y|||yy|y||y~||;/ #;;/UX994;r>2;;8;9?9AA40!#! #%!*( 0($VZUE@>;???@??AMM=%!%!&!&&&%$/.0>OX???9r|yyyyy|y|||||||',
    '~~41##;1$LX;?4>t622;;;?;?A&!$*0**&&&0&!!0$=K>N>?;;5???@M?*!!#&*0&***000)$##6OEA9m|yyyy|||y|||||y|y490#$$#=\4;0Er24848?;D;*$&*0*!!%!&&!%!1/##1ZL@K@;;?@;;*&**%%)&*****01=1)*#(VM?\|yyy|y|||||~~~|~~94##$1(=\=;0Rr14;;;;86$&(0!!!!!$&&$((&*/%!#=XU?>@;O=!!%6%%%%',
    '&&)*&%&%*10+11 =V?P|yyyy|yy||~~~|~yy;/&#(=&6\>4/mX184;8>?$/6&!%&&%$%!$!!&(*/**!!6X@K>E4!&*&*!!%%%&&**%&&&*0**0!/UOL|yyyyy|||vtodadaj;19010(/XU0/tU24;4?;*&*0&%&%!&%&&&&#!$%/%*))!6X?>O&!*6*%%%%%&%&*)&&)&*0*000+0NNyyyryyvmVZaZaajaa4#1?1$(/UL44r>1448?0&6*#&%',
    '&&!&&!&$%**&&/*$!)%!XOLL)!*0%&&%&%&)&*&&&%&**&001;!3Oryyyrm[Zabaajaajj #1/$$0$KU/6r0204?4&*&**&!!&%&$!$L%$*(&/00%&)!*XUE%!0*#!&&&)0*)*&&*&%&(&&;)>)(6r|rm[Z[bbajaajaja#10$$#/#3\6>r186480&&&$!!&! &#!!&X%&*&$%$/*%)!%\Z3!&0!!%&&!1N%&&)*&*&***&=*41*&\ym[[[a[b',
    '[ajaaaaj/114011*=UKRr444;;**&$#!#$&#0!!%0X!&/&(&$&&&&)!Um1%&&!!$%&#E>!&%&**&&**/&61)=1!>tb[bZ[aabYbabajb014444;;XUKr\144;4&&$#$!!%&&1%% 0U %//&%&($%%%!XmN!)/!!%&&!X1!%%&*(*&&****+%46$0smb[b[a[baabdaaj19;1;;;>WK6rX+;480&**&#!!!!(*!! 6L &/0$&&&&&*)!UmU%!0%',
    '!!&*%X* %$11&0&&&*/*%!1=*0mo[b[a[Y[bYaabab49980144K76WX184;*$&/*%####0%%!!>L 00&!#3/&$%%![[X%!0&#!&&$b4!!%6+&0&***0+)!06*0mbb[[Z[a[a[aaaab;4;;;1$$KW6/U;44;*&*&&&!!#!!!!!!UL!0$$$#&3*%+!!\[X*!0*!!!!![;!&!66%/*&*0+0)!03%%[mb[[[Y[Z[a[aaaa#$084;((UW=mL>44;*&0',
    '0&!&0&&*&&%!>7!*&!*&&10%*!&\X\4%*&!!!&!63)*!=>#*&&&*0*)!11%&\n[m[[Z[[Y[[aaaa /16?8$3XK777N484&&&&&&&&&!%0&& =)!!&$&#%&*!!%*mX[L)*$!!!&&%$&&%6L!%*&&**/*#*!!0[m[b[[[Y[[a[Z[aa#/4(/0(03K/3R64;;*&&/!&(&*&!%&**6&!##$&###&$!%0mXPX)%6#!#!!&%&*00*&**0&*(&64%*!(mb',
    '[bb[[YZ[ab[Y[a 0;$$(=40KK\6244;1&&1&#%&&/&!!#&0% !#!$$$%!!&!1rPU\;!30! !$!!&&*00/&&/*0*&=;%+&6[b[[b[[[[[Y[aYY[$>;&#6;;((rL00014;&$00!##&$!(*! &*&$&$/!*&&&%!\mXOXX+&**#!!$%%$&0/0****/0$&*%!1\X[bm[b[Z[V[Y[[Y[>=3.(=?40(r6/(444;&&/6&#  # #&!!$%$!&&(%&!&6!NtX',
    'ULLZU!&0)!!!##!#&*0*(&(/**+9*!EmP[b[b[[[[Y[Y[a[aL..$.4;10=r(/0411;0$!/6*(! $!$&%!#&&$&&%%!*&=r\VNENU[=!+**&&# !&$&&*&$$*194+ =m[VVmZ[b[[[[YV[[YYL3.#$66((>r(*11/064$+#&166$  %$!#!#!!(&!$60LrmXNL@LOU[;!&)***#$!%&$&**&*1!$3Kr[VOXb[[b[b[Y[Z[Y[V>7$$.6/((Ur$41',
    '0010/0&+&!&0=0#(&!! !#$&!%63KmmXUELLLL@UZK$!)010)&%!%!&&0+%/=XmXVPNOmb[[[[[a[VV[[aE.$$$($0*\U(1100/10=*!*)&%(060//*%!&%&006KmmXPN@L@@L@?EZP1&!%*0+)0101)1/37WmXNOPNNb[b[[b[Z[YV[Y[6###$/0((m=(10((04;;E101&)& $$0*001*&607UrmXXLLLLL??;?A?PYX>& !*%**!%%6KW\bX',
    'NNVPON[b[[Z[[[[[VY[[### #/3$$r60021010;;?AA>60%*1!*&!!%&66LmrmUPNN@L@;@???AA??Q[VN=+++6;>\mr\VNNNLOUOEZ[[[[[[V[[V[VV#$$#$/*$(r62444;4;;8>;8;?>;=1*&!!!3\\mrmXNLNNLL@>@;?@??A??MMFE1!!03*$=XXVLNLOLNOEAVm[[[V[[[Y[VV[$#($$60/6r/14444;;?;;;;;8?ANA4*&%**LyrUNLE',
    'ENNO>??;@>??AAMMPE0#!$*&*/# #$6XOUL?MNM@Pb[Y[V[[[[VVV[##(#$$&/=\(424484;;;?;8;;;;?;1**0&! 3X[VLNLNEE@>@;??@??O;*0*/0*1*#&/*$! #&UXZLONMAMb[[[[V[Y[[V[V$$##($$$U7$9444;;;?;?;;8;&0&!01!&&1*&&=\[XEEOLE??99???MP% (61(&0$!00$**&%##3LXOUOMAb[[V[[[[[[VV[#. #(((#',
    'r6$444484;??;8?1$&**/;1!*&(*&&(0U\ZUL@L@E9??@MM+//13/!!(%(&****&*&&!#6XZPMM[b[[[Y[[Y[[VV$($(($$(r>$&;444;8=8E;/($&/6**&&**0*&%**/K\m[UNNE???P4!&6660$!!$!&(*/$&0*&%%!!3[[POXb[Y[[[[[[V[V(($.(((/v6&048486;?;0((0&$11!%&&%&&$*1&%*&&6m[NNE@EP4!*3=$**&/&!$#&**/',
    '(&0*%)&!#3UZNVb[[V[[Z[V[V[661011$6y048644;;80((/0**&*&&&&&&$&&%0/!&0*!0m\OLLNE!%66/!&&**/&!$&&(00003*)*)!!$VVV[b[VY[X[[[[[$6;?;*&Ur24444;48=((*3*&&&&&*&*&%&%0&&6*%&0%*3U\NOX+!&6K%#&*(/0/$&&&&**/*06&!&&! =ZV[[[V[[YV[VV[049;481Ur+;4484;>1($36&&&&*&&*&**#!&',
    '0!/0(*0%&60U[XV!$1=1*&&**&*0(!&&&&$%(/30(&%;06mV[[[[VV[[V[VV;;;;281\\2484;4?4($/10$$&*&&**&&*&*&*0/ 00/0)%10[r=%361&!**&0//&/**&&0&&&330$0&40&[V[bZ[VV[VV[[V;48;8;1rN+444;;;/&&66$&&*&&&00&&!&%*/33&&//*0%!*Xv)*=3*%%&&!*0*//&$&&*/%((3/&3&&!!L[[[[[[VVbVV[V&6',
    ';400(r>244;4;8(160*&&&*+&*&0&%!6&%030/(/0*&%!)Xv0/=0%%$%$!$((*//&&*&*/0/0/(3/*&!/[[[[[[VV[VV[V(14;00/v62;44483/N*$&*&**&&&/*0&%N&&30/33&3&0%%!Xv%10&!!&%%&&&/(**0**&%*&063003&%*!Xb[[[[[VV[VV[;14860=v044;4;>(6>&&&&&&&&!6U!*%&X&%630600001*)!Ur#11%%!&%&&(&&*',
    '(*6***&0603031=*&0%=n[[[aV[P[VV[11;;4/Lr+4;4;810>E$$!$&&&%#X\#&&*X&!66016/0010%%?m!00*%%%&&*&*(/&!>6*0%16003/6=0)))!Ub[[[a[VV[VV/1981/\\1444;=/6E=$&&&&&&&%yL#&#1m!&=103=/00&00)1W&0+&&!&&&&/&**&&U=%*%0K1//06=3)*%!$o[[a[bVV[VV44;401rE1444811>E3&*&!&&!&1r0%',
    '&!=X#%6136=61&&*0+4K!1***!%&&&&&&*!0r=%*!*m6*36360&*)!$[b[[ab[V[[V8;4;4=v=244;;00E>3&*$&!&&*L\%*&!X>#*161031=%&*++=7!4***!%&*&&*/&%0r4%0%3r001=3=0%)*%&m[[[[[VVV[V01;81Ev42484;1/>>/&&&&&&&1X=&0*&[L!**363630**++1=0*1&0*%%&**&&**!3v1&*!6r)033=K6*)*%&m[[[Y[[',
    'VV[[1;;21Rr0444;860RL1&&&&&&&6[6!**6UL 013001=&*1*%>K/*6110%!&&&&&**&0r*&*%>m%330663+)&*/bb[V[a[[VYb;4;21mm084;4;4/=N0&&&&&&&6r/*&!6NU%6*=0&06006)%N773*1/0&&&%&%%&*&&X&&0&0K&3336316**)&\b[[[a[V[V[;4;41rX0444;;;/6E*$$$*&!*EX*0!&1U\!0/6*&*61&0%*==\L!6000%&',
    ')&%&&/*&0&&*(*0/3106=/*++&&V[[[[[[[VV[;;421tL1284;4800E*$&&&*&1=61*!!0X\!60*0/060**+!0Krr *=*0*%&&&&***$%&$*//$00/36=61%+%#UtoPV[Y[[VV;;246v=240;;;>01E0&&&&&&01010*&+E611%/10&600%&%6=rv3!=6*0%*)*0*/&&&&$&/6//0/16661*+&*Vm~vXVV[aVV;;42>y1240;8=8/1;6&$&&&*',
    '**0&&0*&>1&!&$0*/66*%0>/>rrL!1=1*********&/*&$03036036>**++%=mXr||oVV[[V;;80Rv02468=;>1/*E3$&&*&10***&&**&&&*/%*663*!6>/\m\\!0=61*&*&**&(/*&&0036310/==*&1)(XbVqry||oYVP;420\r0444;;486/(;6&&*&&0*&*&*&***&*00&0=300*61Lm\X[U&*6640****&&&*//00661//001)1+&3b[',
    'Prq\WW~~w[;;21t\+4;4;;=;>0(01&*&&&**&&**&*&&&&**06=0001%6\rXUXm=&1*06000**/*/61066300011*1+*#6o[NrWWWWWWry;421vL*444;;;;86(&00&&&0=*&+****&*&/*0*6=&*=+!Lr\XUPXm*33%=6**00*0361366161013+1+&&L[XNWW\WW777W;42;y=0;4;;;;6>>/*;1&*&&10*0&&&&&4*0&*&*161;!&\mXUPU',
    'PXN000>40110+0=0000610**);++&*0\UPVXW77WWqy~;42Nr624;4;;;;;?1(=4&*&&*&*60*&&*&1&0/&*6==+!Lv\UNXPXPXV0&*61>1&***10*%01%0+0+*&&&U[XXPUWWqq|||~421Rr/4;4;;=;;;;R(040*&&&&$11&*&*&00*11+;>1&1rm\XPXVPXNNP3(*06610000+0&06+04+*&&*>[UPUNUy||~||||440mr0444;;;;>;==;',
    '(61&*0*10&6*&&&&0=*+0*;4+*Vr[XPPPXVPPMPNL(03/*1466601*64+;**1>XXXUPXNN||||||||42/tK(4;4;;;;;>8=?1(;6**$06*0****001&00+0*0ErmXXUPXPXPNMEMY>03/&&+640**&*&&=>>UXXXNNUPN>r||q||q~401v7(44;;=;=>;3=;>/(;46416011++*114++1&*6>mmXXNNUPVNMNME>MN>=33/&6&%*(0/0LXXXXP',
    'UPUNMNP;m||||||~12=y/0444;;6;;;366?>4/(*16611**00000*1*(=XXXUNNULPPPPMMMMEMMEPPNP>===LL>LVVNNNNNNNPENNP?X|||||||/*Ev$4444;;=;>=;;=;>D>>>61=611144110*00L[bXNUNUNLVMMPMMMPFE?EFMMMNRPNNNRPNPEENENNNNEMMN?E|||q|||(&Rr&144;=;;66;>=;6=;>;E>E=1**&*660(/>XXXXNUNU',
    'NLNMAAMMEAMAMEMMNEMEEEPENMNFRME>EENMNMENPA?|||||||(+\\*444;;;63=6=;>;;>;6;=>>106=RNRL>>UNN>ENEEELEEMAMMEMM?=?EMEMEMEEMNMEREFMRMEEENNNNAEMN;|||||||/+t\&146466;===6;=R=;;=>;;=;>EN>L>LEEE>>>>EEN>EEE?EMMMMAMEMMEMEEEEEAENRNFPMMREEEEEMNEMNR;r||||||02v\*2146466',
    '=666;=;=>;;E>?E>6==>>>>>>>>>E>EEEE>>?EAMMM?????AENEAEAFER>NMERMFMRMFEEMNMEEN;m|||q||04yL*14646666;6=;=6;>=;>;==;=>;>>>EE>>>>>>?E>E>?>?EMMEME>AE=MANEE?EEEEENERMFFMRRRNEREENR;X~||||~>===66666666666666666==N|vvvvvvvmbmmbbmbombmooooooorm[mmmormmmmmmX[m\mmo==',
    '36363130300003000316=Nmytvttvyobmbbob[mbmbmmbm[mb[mXX[\mmmmmm\mmmXX[\t>=631000//&#$*/*00016>E>mttrvtttmmbbmoom[[\[m[mbmmm[UXUXUNUXUUXXXLLULLX[LL=6333300*00000036=>>>\vrtrtrtrm[mmootomotoottoootmUXXVXXUPUNXbmN>L>>[PUNL>>>=666666466=;=>>NX[ttrtrotvmoomoott',
    'tptttomombobX[\XUVUVXb\mmX>LLL[NXULL>>>>=6666==>>LNNL>>Nvtttrtrtromottpttomtvb[omoomXX[bXXX[UPXVm[XXXNNNom\[XXXXPUUNUNLE>=164=;Urrortrtroajbooototovvoootor\X[[\XXX[\[XXXUXUXXNNUL>===4664611000013166>VvtrvttrvoRFF[totoRY_YmmmtbRRPXXXXXPUUUNLNULLEXXNU>==66',
    '66161011000116=>>Nv|yvvyvy|jDDt|vvyaF<RtmorbDA<mmmmP<DAUL>L>L>LXXXXmX6==66163131316==;6;=NtyyyyvbvzuR_wvtvyuRFtytvvxaDYyvvvpD9Dvrmmmmm\ommtr\>1===6==16=16116>6=;Utvv|vjluzpQYpkgkzvjasgcpzvgRpjjpvt_FobbtommommorvtmNL6=616110610311L;61mo[ooruguzp9Allklzu<<',
    'klluzuYAjiclzpRRj^_mXm[\[Um[trtvm6;=61631163110EN6U|t[[[tzguzwupwuww~xjausluzxM?kkkxzj49gipmXXX\[m\Xrtro[===66110310+=+UmErvv[mbrzkkzzywvy|~|z~zy~|tvzzuzzoovx[ak`jromXXX[XUoyytU>>646610mv&>|yL|Xnvtmbmozksvwttptvwvztotwzywtpow|yvvvvvjfbrtmX[XXUEv|ttE>>==6',
    '60>||rX|vm|rv\mooooyuwzvvwtttwz|zyvtvwyvovtwvzttvvjjomm\m\m[\[|otXLL>==661>|1U[vmmy|y[[ombmwzzzztNxvz~~~y\|zzywyoPttywyvbpjbb[[[[\X\[XymmX>>>>=6;31|L!6|Xmm~r[Xtttovzzxxx|zx~~~~~~~~~zzzomvz~~zv[tut[XNXNLEXX[tmmULNL====4*|X1=|[rm~[=Eyvyv|z~bpuwp[[oty~~|ooz',
    'ux|zxu|v~~~~~om[mbmXX[X[trXNUNL==>6=*vrymo~r>N6>Evyrv~zzELNUX;[mNPNU?+[tERYVMVv>VX[XEEUULLLXXX\XvoXXNLU>=;=616|~U*X401;=Eryvy|uxNEENP1tbVX[PN1[o>PU[6Vt=XNXNLPUVXVX[XXXX|r[XULNX>==661*1110166=;>v|vy~j~zmVNXt~~tXXNXr~vPUEN=v|XE=6>ja[[XNUX[[m[~o\XUNLNX>==;6',
    '=664===;==Er|oy~_uuxzxzzz|~~~~~~~~~vto~~~~~yvyrE=3/&&//KLU~vm[XUNLN>>==6===6=666>=?o|ty~TJJIJIJJIIIJJJJJJJ^`fg^T^ccgjX60(%&#$##$(0~o\XNL>=3//*(//0/00600>==myv|~TT^TT^^T^TJTSTSTS^^^SJTOJIJSE6300(&&&/&($(y00313*(4@LLXL*///3;534>?m|y~~TJS^`STTSTT^J^J^^JZ^TZ',
    'TTT^S^U30031(! /((//~6/13E?63eeQOIJ]]@/UK43=;Usy~~dI^d`TISITISIOISIIIOIIIIOIITm0!*&!!# !(((/~=/31??35h]CIDJhhe+30/0.//(/=VRI_fiTT``^^SIJIIIOIJTOIOIOIQrX1#%66*(63/((~>*6660(ShC984+)&&&06333///(##$$$//((0016T^STSTJST````__Ta[m\>>UXUUXXUL6~N(300/(*$&# #(/&3',
    '=6=$$$(((3/3(3(((((((($;^ISJITITZ_ZcZ_Zbm[\UK>UUUUWU\Xzb$0//0/O]ermvv~3=>X7##$$$$$$$$($/./($(($$`S^J^ST^c`cccccb[\UE.$.=LLULLUuw06;60Ihherrrrt47KLK!$$#$$$$$$$$$#$$$$$#(ic`c^T`ddgdjgngb[\=hR3$(($$*58pwE;;;=.?h]e`e]h]HDIN7###!&$####(&&#$$$$#/n`Z`Z`Zcgjkjkk',
    'j[m\77Rh>R818;::pxV;??@3$Ih]GhGJJhhekU#  # #      ###$$#(Md^__Z^cjpppppppbmX677336;;R1B8pwb0?=?=.ehD;4;9ChefpmK             ##( /gidaccZcgnpuwswpboU=K7(((3/((9Dsuz6/3;;Oeh]Jh]hI]ilubrqWWK7.(/($#     ![ieedTT_ZcpspppppooX7==/0hhh6&$Ruw~N*63.ehhI??;;9Jllx\',
    't77WWqqqqqqqqWWWWWtlieeddTT_apppwppoolRK7(_hhhl60Cywzo/663eeheI]h]hekujozU #2+!+2++(=WWWWKxzueeiifacjswvwwopoulhR>kkpu[=;h~zzz3663ShehhhJMNUboxxzp#2hhh84CC4C8$###Yuwsilnidcapuzwuopoxhghhhhhhhhhhwzz~>1>36ihhS>=Qgux|xuxt#*h8>R(66R66(##*Y`jzullied]]]ixuppox',
    'lhRRhhhhhhRDwww~X6Z336^TK?iuxxz~uxxx$#h6=R/h3=>h(#!6RcTgwwuiiiprqqqrrukjlhhhRhhhh6EDuwwzt/VQ>3ELAxxxlx~xlxzz$ hh>/h3=>=R/$&3Q`_Tcwzzzqqqqqqqqqpg[XRhhhhhhRRRppwzz61PNAP?uxlluxzztzx~U#06R6R>h66R/$&6RTZ_ZckzyqqqqqqqqqqojRLK=//36;>Fpppu~L0E@PKdxxxkuxx|q|zzxr',
    '/((/(/(333(##0PTZ__Z^uqqqqqqqqqqq\gmRRL66>;;ERjnptzo/=>P?uxuuuuxxwy|zzlhylhhhRRR>>ERp\Ec_Zcgdkqqqqqqqqqqq\h_mU=44??RR^cjppz~666VAzxzxlxx|xyywyvqzhlkhlhhhhxllRNccdjjuQWqqqqqqqqqqRG]hukggkkc^Ijadk\WWWWKW\\X\qputomttvoXM8hhkhkh2JhChXLcdjjnuP qqqqqqqqqq5hJH]',
    'gkc__ITIdcgm.!+-+#!($ 7qW=UbtzzyL2&$88RhhR88ChyUE`cjppxN  7qqqqqqX#2ie]]HJRJTTIIjji\K=?;4641+&WqWcpuwxzo=hh28GBDR8CCChlENTdpuszV    #&/*###8hee]]GHTITIIccgqqqqqWWWWWqWqWgjjpvz\RRR89h;4;ChRBRlLNcgwwy~M3K(& ##### Tie]]]HCBITIIjfrqqqqWqWqWqWqqU_ajpuz\ch_CRD',
    '6>01hkhhxLE_jwxwz;W|ryq|)"+)"ieeee]HB:BCJTcd\WWWWWWWWWWWWW\YcjpuzXkotRE>DE;1/R_Rh=>_cwwwz4%036NU!%%),xieeeGBB:B:BIcpK$........7WWqXYacjpzRhht_E>ER44*;hcgKE^_pzxzm6922+)""))-~xie]B:B:::::`r.#77773773WWWqNaTY_pyRhh\pjRE;>8Rtpyx>>T^juzurq\m\\XXXUE<^wzl]B:::',
    'B-::im.LK=6=7363WWqWP[IQTjwmrKU\RRhhhhhhhhh86_TcnzxrrW\q\\q|U\^JJp~uBB::-:-:uW$/033363/7WWWWV[IIYcvvroEo\RWRh>Rhhhh0E^TOTuwKqrqr\qy# 8^IJH`zuH:B8-::w.*3336337*7WWqUVYQTTavoboL>cRRLhRhhhhh+RTITI`t%"4;=L\>DxxCIIIC<cuJ:B--:r((/3=7=7=6W.7qNVYDQT_yvt\RLmm\_hh',
    'hh3Rh09^IIOI`0 !!#!%!Cc4HICDC<8IpgC:::W $((33/0/.7.7qPVTTTaatyr\rX\trjhhhh=Rh6RJIIICIT9411+&###8I8<<CCC<CclI::K($#$$33K377.WqPVTIYcct\3rvX1RbjRRRRhRWbRIIIIOICCCCCHCCDCC8<<C<C<CC8RlcB7670/(63667K.W\X[TT_jpv\#_yR&RmpD8RRRR_IJITITII<<8888-8-8888888C8CCC:Cck',
    '$####//(((7K.q\XYIYcpuuyLXuV=oppDCCDICCDIIIIOCD:<:8888888888:888C888C88J! !440**14.7.qXXaT_jptutLXtoM_aaRCRCIIIIICICCD<<<<CC8888888888:888:888--...K777KWWq7WqNXYITajpxt=Epk4NjRRCJCICCCICD<8:88888888----8-8888888:-88:qqqqqqqq777777XXQITacjwwL>kp?McPJCICII',
    'ICDC<:C<88-88-8-8888-8-88:8:888:8:qWqWqWqq77KW3&VXTTQTagxxX3jp??jRFCCICCCCC8C<C<:<<8:<8888888<8C<<<C<CCC8C07KqqqWq7KK==*EVZTTTTapz[0jpM?jaTIJIIIDIDICDC<C<C8C<<8<8:8C88<8888888888LLK.7qqqW7LLL0;VIIOIITczp6RpF;co^CIC8C888C8<<8<888888:8<8888888888888888WLW>',
    '=3Wqq7MNN)+VTIIIOIIjt6VpF;bjI88888888888:888C8<88888:88888-8-8:88-88qLLL>K!WqK7KKK7FTIOTIII<_NVu[AgD---8--8:88:888C8<88888-88<<<8:88-8-88:88oWKUEL=WqqqqqqW?IIQIFDCC8CFRID8-888888888888C8<8888:88<C<C8:<88---888888aq9ULNKKqqqqqqqUSQIDC<<<8-,-8,-88:88C8CCC8',
    'C888:8C8<<<:8<88888--85-,88:88Im\LNNUN\qWWWWWXC<8<<C<<88588,5888C88888888:C<C88:<:8<<C8888-88888---88-DDPRRDD88988--8--88:8<8888-8-,-888-8-8:88:<88<8<88888888888888C8888DC88<DD888888D8<A<<<8888888888-8888-8-8888888888C8:88:<C8888-8888888<<888D<88DD<88888',
    '898589<88888888-8-,8,,888-888888888888<8888<88888-888-888-888888<<8<89998989<8<8988<:<88888888,88888888:8:<:<8888<888888888-88-8888888-8<DA<D888?8<8<9<<8<<8888<<888888888888888888<88C8<8:8<:88<8<885,8-,---888D<8D9D?<8D9<8<8888C8<<<888888888888C88:<8C8888',
    '888888-8-8--88-88888<88888DDA<D8D8<8<<<8D8888<8C8888888888<88888888--88----,-,8-588-5888-888-88-88D<<8D888D8A88888<8<8<888<888888-8-8-8-88-88-8,888-888-8-8---,-8-,-,8-8-8D<DD<DDA8D8D8D8D8<88888888-8--88888888-888-88888888-88-88588888888888888D<D8D8<8D888',
    '889888<88888888888888-88-88888888--8--8--8-8-8-8-8:8888-8-88D<D<8A888888888888888888888-8-8--8-8-8-8-888888888888888-8888-8:88888888<<8<888888888888888888888-88-5-88888888-8-8:888888888-88888888888:8<8<88<D<<<D8A888988888C88888-8888888888888888888888888:',
    '88888888888888C888:8C<D8D<88<8D8A8D888<888-88888-888888C8<8:88888<8:<C888888C<<888888888888888D<<8D<8D888888D88888<C8888888888<<888<888:8888888-8:8888888:<:<<<:<888<8<D<<8D8888D8D888888CDRCIRI<C<C<<C8888888888888--888888-8888588888<<<8<<<D<DD<D8D88888888',
    '8C888<DDD<888888888888888888888888888888888888<<8<8:8888DAD<D8D9DD8D8D8D888D8888888888888888C88:888888888888-8,8,-,,,""""""""",,D<D8DA8D88A8D8D8<8888888888<88888-8,,,-,,,-,,,",",,,",2,855888DDDDIRTT__DDDD888A888888888282,2",",,8,8,888,88888C<DDDDIIRT__cc',
    'ggggkkkkkflkkikkgk85828;888;8889889D8<DDR_RRR______cggggggkgkkkkkkkkkgggjgaYYYYQRPPMMNEEE>RR_Rc_R___jbcjgjgkgkkjggkgkjggjgjgaaca_YRPFNMEE>>;==6=616161331316316666pptpppopjkjcjjbcb_[RVRPNNEE?=;=661130///(&%&/*/*0/000013111616646464644=XUUUKLULKKKUKWUWLKK7',
    'K7.vvX77=>K6RhRh?1;C0h/.3=uxwW\r~zz|zwwztswwtaa_kgkiUUUWUKKKKKKKWUWUKKK7K7.mrrU3K>K7Rhh6;h4D6hC33Eux~WUx~|os|wzwwvstwggkligfULKLKKKK7.#$.77WW7K7K7.rr\m7=K6/ERh=hD=h3h//3Puu~yUxz|vo[mooobpzskihullkULK7KKK3$...77.77WW77..rmr[N=3Urm=///6h>/h=//RxxzzWk~z|wvs',
    'wwzwz|kfklxuuyKKK=7=...7..77..7.WK7.UtomX[vtzlz|lkR/(/66/(7klxzxrWx||yw|wyzwzwfkptuuxzKKK7=7.7777W7WWWW.7W.KjmmooV~~~x~zllllhK=>htzxlxzxlrWy|w||sbs|wdfutp\t|zKK7=K..7WWWWWW7WWWWK7oamtm[PyzzymFRlhlhlhlyuuulkulktqWtw|y|zvncgkxpxpmvt.7LKK77WW7W77W7WWW7WbaYr',
    'tb[Xu|xlM=>hlllhDllhxxuluugkorrm[ba[_kk`gxtpv|mXr7.=KWWWW7WW7WWW77W[aYbmrm[NpzxxlhEJIhhhARhu|gkuslpjobbmUUobgf`_Rzuuyyp[|yK7KWW7WW77W777WXc[YRbXLUXUm~|ug_NlJ_RRCh_uxgpggukaggbVNXrvvmja_xvmryrvvyr\K777W7WW7WW\d`f[Y_bX=K>Kbxxikc_g>URRhRhxukgccubaggRabaYbXr',
    'yyror7qryvvvv\WWKWWWW7WmOd```[Rj_XU=K6[lllxt_URK6lukhzu_c_cljRgRRcfRM_NRYRjormr\rpyvrxo\KWW7WWWcZ_c`aXPcRX\KL6jxxpybLXRU6Rlxlxpcgccjja[cc__RRccpbjN(=b[jvv~yr\rpk_kb[l_Xf``ZpgR_gXmL>7uxgpxxmXRU>3>hglgcgc_jb_gh__RE`i__PNLR[okpuy~|v\\\WWWXWUWKUY[khklRcXpX=7',
    'hhhhhhhpXRL=Ru||__c`co_acc_hRRhcaaYcckpmopv|zwyrr\KKKWXXLKLKPgRkxRR\pmLEhRRRERERhLLRvyxl_ccgkobRgcRRRRgR_aglRRpjkr||wuzr\\WUXuuuxp\UPglulRRRRRR>RhRhRRhRRRRRRRhhakkfkj_RhRRRF_h[RRgcR_k\pv|uxuwzrm\KmxuulxorUpkRNRURXmU6hhhhh>RRhRRRh_RPRRR_ljRRR_R^RhcaV_hXqq',
    'qqqqqywlwzxupW\xx~x|u\NLRRh_URXrX=hhhhhhhRRRRRhhhRVRVFR_b_cf___k_cgljqqqqqqqqqzawzxxllllxxlc>ERhgRmRUNoprLhh>RhhRhhRhRRRhURRRVNNNcg_Rhgi_kN&qqqqqqqqqqxnx~zxlllllh6>_lk[bb_RRLprp>RR=>RRRRRRhhUXR\RRNF6=LNR_gggRR_#Kqqqyqyq|qqnuw~|yxulR=7clkhkRbRRXR7_mtU7L=6',
    '6>=6RR>RRWRRLRNFM>NRRNRblRcP$qqyqqqqqqqqksxxzxzX/.RkkhjjbRULRRXLRjbRK\UL>UUXRWRXRRR>RERNRRNRNYPRRrzU.|qqq|q|q|qqilxxx~m#3bbR\XXULLLRLRpRLRRRRR>R66=RRRRER>RR>DERENR_abR[RRb\7q|qqqqqqqq|nluuxo3UoUKUULLLLLNLRmRUERL/3R>>==>RR>RERh>/EREENRR[_jb_\YRR.q~q|q|q|q',
    'qqiluxV6ot[ULLLLUURRUR\R76/($$$0RE=>>R>RRRR/($(RRRERR_bcjcbRX_PW||qqqqq|qqiiuPEpp\[XX[XXRrmoX[R70(($$#$$/6>>>>RDh=/($$#1RRRRRRRc___mU7RMWq~|q|qqq|fiPEpuj[XXRU\RUL0Nk=6/($$#!!#&$(0>>RRE/($$####?RRRRR____RrR7.RMKq|||||||lPEkfjmXVUXRXLL((//$$$$$#!&%#!&$(6;R',
    '6(($$#!#!#$RRRRR__b_brbN(.RM(7\qqqqUV>gccbVXNNUUNR6$$$$$&&#####%##&&&///($$###!##!#!RRRRRbcbRtbRL(/RP/(**)!!=g`_cb[NENNNN=(*&$&&!!#####%&#+*+*$$$###!#$!$#!#0RFRRbbjXtbRRN==RVX[PUPPY`ccjo[b6=RXE(***&%%## ! ##%%&+2$###########!$!##;RDR[bjRrmPPPRX[Romoooo_c',
    'ccjpbjP6NE/*++*+%!# !& !%&&&*#######!!#!!#!#!###DRYY_mbbpRPPMV[VR[X[XVTcgcjpo[b=**&++**)%%##!$!#&*+$#### #!$$&&&$!$!$!!#!RaV[j[Rm[PRVX[XRVPXV[Tccgppb[a=*12+*+&&&&!& *&#+&### # #$$&!$%% $!#!#!##*RYRb[p_p[b[[VXPR\PXaRcggpbb[b41+120+&#!!#&%&+&$ #### #(&&&$)',
    ') !#!$!$!#! 0RVbRvvpvxX[[RXRVXmePaVRobRRm6+41++&&&$#!%#&(####  # #(*&$)+! #!$!#!#!#  NRNPRbR[[VV[X[VR\_]RVVYPX[R[1+12+*&&!#$&&$$# ##### #$(&#)+% #!##!$!#!# #?REE>>EMNPURXV_RV]^YVPURPURX601+1+**&!+0$###### # ##$$#)+)  #!#!#!### 0=>FNNNE=ER[RURNR^X^]gYPNXN',
    '>N[E+41++++10*$########## #$$&")% #!$!#!$##!6?>4MFME;6=R[a_a_TJRaecaVPXNLRo1*+++0+41(# ############$$)),!!&&!#!# !*=E>;%;RA>;>>>ERRRT^^R[`aVb[RUVo[&2++1240$# ###############!!)%*+&!###&6>?=;6))RA>?E;=?R^RTTJTXcY[RbmVbbN=1121+0################.(&)))+++&# ',
    '!0=?=;611))AM?E;>=6ARJR^T^Paa[U[bUjb[=2+21$+# ###$########$$.==02222+# (6?>=;611+)%9RA>;>;=?RJR^TJY[VRXpXUjtX&++*+&)###############$./6;0&)2*+1??=;44112+%%2RA;>?=?RRRJTT^R[abN[XXpX0*+++1&)# #####$######$$$(33*&$%$;E>;;614+)))))%FE;>;??DJRRJT^T[abbXRXx6&+',
    '+*+2&!#########$####$$$$$$.(0316;1641++%!))))#+M;>?EDERJRTTTT[PPbo\XtN&++&+1(#######$######$.$.$$#$3;>;6141+)%!%%))%+!)E?;>D=;RIRIRTT[L>bpm[t[!*+0063########$#$#$$.$$###(6>;1111+)%)))%)%%%)%%RA?;>8RDRIIRJRVNL[obUom&00133=# ####$###$#$$$$##/6>;4441")%%%""',
    ')%+)%%))#;D??>>DRDRIRTIVPNXXXUL1+116/3=/#######$##$$$##$159;;414"*%%!)++)+))!%)&%&?E8>D>8RIIRIFVLPU>U>*+12*/.36=###$#$##$$####$(1244422"&)%!##++))++%&)+!+>?=6=8>ERIRJRV>LL=X=+1*+0&333>/ $###$#####(#$311+4))%"))!!#!)"++)%%)*)%0??;;DRRDRIRIFVL>UUK11+**++66',
    '3=> #!$##$##(3=3041%"5"))+")! %)&+2+++!&*&!+E?A>DRDRDDRJF[ENLL1++0+++10316N( ##$###/=;141*+)"2+%5"""%%!%%))%++!&+%!+R8E8R8R8RRIRFVULL>3+1+2+2;0*63E> &!##(646+41*#)+&)2!2"+"*!&)+2)*2)&%)+%*RE?DEDE>DRIIR[>>LU6+4202+40+11=E( #$0;642*&#)!$"*)2%"2""*!)+))+22&',
    '%*%%!*D?8>;R8RCRCRVY>=LU>01120*0+++16?E/ 0415)*)%*))#)+))!!5,5+ &+)*%2+)+&+&%1??>88R8RDDCRXTK>=LL6+122+1+0++6=?N1+22%*#&$#&+&%)22! !++2#%%&+**)!&&)%$;?8>R8RDDRCDRVT=LK===101222++++46=;VP+!$%$$%$!%%#!2,22&#)))+2++)*)&%%)!$??;;8R8>CD8RXYJKL=67>6+2121+1++14',
    '?E>0#!**#!&%$!#!$$+58822&&&+)2)&%&!!*#1D;=8>DD8R8DRX_HNL>K===611120+0+*%4;)+(&!$*#$!$##&#$$(+*+2))&%++*!%*%&!*E;;68R8>R8RDRmJINX>=K6=602+21*0212+)+++(#&&&!$#$###$#!+)+)+*2*&))&!&+%#1D?8>D;R8R8DR\RJJUVU>==7==612241242+00200&$#&&&#####$&#&+2&+2+)$!*)&%%!#4',
    '?;?DDR8RDR8RmRJJ[[XK6====660+9;+12+0++***&&!#$###$$($##&2)++**%#%*+!##6?;8D8R8R888RmchR^VXXU>76=66661+62+4+*&*&****&%#&$$($!$##$&&2*))!&#&)&#04;;;8D8D8R8R\mRCIJVXNU=66666661222212**)+((***($%!!%##&%$((*2)!&&)&%&#&;18;D8R8R88ERbhCRJIoVXXUU>300+++2222++++*',
    '+$&&(*&*/&$%#&$!$)2%%)%%)*&!&0;D8D8D888DD8RbbDCGIJomVVRXNL>=6111+282+2*+&&&&$$&&**&&&$%&!&"))+*&)*#&69?8?888DD888R\jRGRICI[m[X[XUE>NE=661*+222++&&&%&**&&*0*%&+)*)++++)&&%*4?D8D88;88888RRmh8RCCRIuX[[V[RLLEEE>=611+222+++*&*+***)*0*+**+)2)&&&)&;>AD898;888;8',
    '8R\bR8CCCJCJwpXm[XRURLNNNE>=41+12222++))+***+*+++*%)++%)++;RDA9988888888RRRR8GDGDCIItut[b[UNRNRNNEE>>=11++22*2**+))*+)+))+))&));EAE???8;8;8;D8;RXU_8CCCRCRCJo[uwXmbPNRURREEEE>>;>6402+2+++++)+*))*++24?DAAA?8A88;888;;RRRRCCCRCCRGDJobopoXboXERNRNREEREE>>;>>;',
    '4++++++*++2949REFE?D??98;8;884DR_mR8CCCCRCCCRCupojjbXmo[NEEEREE>EEEEEEAEEE?RP>?;;?MR=?A?AAAA9?A88?818Rj_pR8CC8CC8RGRJIjobutjcVmooRR?NEER>R>R>?E?EEEEREEDNAE??MEDAAA?A?D?844Rbjoj88CCCGR88RCRGIppmbupbcaotvmREE?>EE>>EEEEDR>E>AEAEAAAAAAED9?8?8484DgoppR8CC8CC8',
    'CRCGDCRCpojppaaa__btvvpRN?;EEEE?E?E>AA?E?A?A???A?8?A8?844R_ttpR88CCCC8GDCGDCRGIIppo[Pjcaa[__jtvvtjR>;;>?EEEDEEEAEAEAAM????8484E_puvu_DCCC8CCCC8GRCRGDCICoVUL[caaa_aYRYjtvvvumRN>868=;?;??99;D;2844ARcpuvumRD88C8C8C8CCC8C8CCCCICVVYNVcacajaaaaRRbktyxvpto_RRE>',
    '????;ERERRpuxvvtocR(288888C8CC8CCCCGCRCGRC3V_NY_a____a_YaaRPRabpvxyyyvxpppututuvyytm\a_RD888D8D8C8CC8C8C8CCCCGRCCJ$P_LYc_acacaaa_[_[_RVRRajjptvxvxvxvxtupcRRID?88D?4C888888C8CCCCCCRCCCRCJYYVERc___a____YR_RVYRRRRFRFRDFRFRRRDDDDDIDRRDDDCDCDCR8RCCCC8CCCGCCCR',
    'GCCJ_RRPR_Y_R_RTYR_RRRRRYRQFRFRIRFDMDDDIIIIRIRIDCCCD8CD8CC8CC8CCCCC8RCCCCRGCRQRPRY_R_Y__T_RYTQTRTQRFFRRRRRFFRIIDDIDCIDDCCD?CCD8CC8CCCCCCCCCCCGRCGRCJYTYEP__TYT__T__TY_Ra_RY__TTTTFDFDDIFIDIDDI<CDCCD8CCCCCC8CCCCCCCCRCCRCCIC_Y_NF___T____T___c__YTTTRQTRIEAFRI',
    'DDIDRIDCDCCC8CCDCCCCCRCCCCRCCG8h8hCCGRTRRFPRT__TT_______TTTTTRTITIFMMIDIRIIIJIICICDDCDCCDCDC8CCCCCCCCR8CCCRCRCT_TRR__TT_____cT_QT__RTTTTTTRIFRIRIIIRJIIICDCCCDC8CCCR/4GDCCCCCCGDRGCRBJTTTTRT__T_TT_`__TF`_^TTTTTTIIRIIIIDIIJICCICICRCCCR8RCCCR8CCCCCCCCCCCCGRC',
    'T__YRYT_TT_TT_`cc_c___T_TTT_TTTIRTRIIIIIIIIICCICCCCCCRCCCCCCCRCCCCGDRCJI__c_Q_Rcc____`a_c____^_T_T__T_TTJTJIIIIIIIIIIRCRCRCRCCCRCCRCCCCRCRCRGRGI___cQYR__Tc_`_c^Tcc____T_TT_TTT_TITIIJIICJIICICCCCCCCCRCCCCCDRCCCGCCRCRJT_dc_YVR`__`__caccc_____T__^_^TJIJIJJI',
    'IJIRJIIIRCRCRCDCCC8R8RCCRCRCRGRGCJ8#$$#####4F91337KK=/$(33KKKKLUXX\X\\\\\\\m\\m\\\\\\XULKWU;?[E8hRC8DhGhhh#$$$$#$#$;I9+3KUK1=LUXUXULULUUXX[[[[[\[m\mmmmmmmmmm\XNNUU\UN=648CCChhhhh3.7737773*<8KWN;4@\m[XXXUNNNNV[[[[[[[bmbmbmmmmrmrmmomm[VLKUWKLL=1DRhRhhGKK77',
    '7K7K7)?XU?5;U\Z\ZXVVOUOUPVVV[[b[bmbmomooooooorooroom[U6.KKKKW36hh/RhK6K377=7KKWE54LZ\Z[[XZVVUPNMPP[[ab[bbbmoooooororooroooooom[7#..7U\W6h7NhKKKWU\\\\X;5>Z[Z[ZVQQVMOMPMMPPY[abbbjoooooototptttottrtromm\7 #.KLRU>RRhEK=K77KWZ4;Z\Z[VYYQFQFMMFMFPQPYabbjoooptot',
    'pootttotttttooomm\W7$#.WWERR;>`SOOOK\X5@\[ZQQYQY_QQQQFMFMPQVYbbjoootttttttttottttttttttomXUKW7#(7K>NK>`_`QV\U5@\ZPOFQTTRQFRQAFDMFPVYabbjoottttvtttvtttttttttttorm\WXX\\.#.W>EP_`^d\X,5\ZMOFRRRYRDDRFDFFQVYYY[joottttvxtvvvvvvvtttttttromm\X\X\\U$#K\N-LMc\X",\',
    'ZAOFIRIRTFIRQIR_YPY[[bmootttvvvvyyxvvxvvvvtttttormm\\\m\[\X=.U\8aY\X",[OOR_RTRIRTDR_RRaaaY[bbmoottttvvvvyvyyyvvyvvvvttrttm\mmmmm\XmoU6X\[mX,,VQQ______RTTRT_ajYbbbbmoootttvvvyyyyyyyvyyvyvvvtttrrmmmmmmmmmbbbX>\\\5"VQF_aa_a__cjjaaajjjjjjbobootttvvyvyyyyyyyy',
    'yyyvvvvvrrmmrmrmmmmmomb_XUm9"MYR_ac___Yjpppojjppjojobbbotttvvyyvyyy|||yyyyvyvvrvrtmmrmrommoomjmbaXE"5a__acjgajptpopppppjjjbjbjooottvvvyvyyy|y|yyyyyyvvvrvrmrmrrmrrooooobbY",abjjcacggptpppopspjopjjjnoboosttvvvvyyyy||y|yyyvyryrrrqjrrormororoojbb"Djjjcjccjkg',
    'ktupsptppjontooovootttvvvvvyy|y||||yyyyqyrrrmrrrrorprprpropj8bjpcjjjjgcc_jututpptpsttA8DDovtottvvvyyyyy||y|y|yyyvvrrrrrororrtrprprbjYojjjpkgcjkkkjuwwwptstb<88,2%"<tyvvvvvvyyyyyyy|yyyyryrrrrrrrrprprprrb[bYbpjggjpjgbkppupFcpyzttwa822",,"8Yovyvyvyyyyyyyy|yy',
    'yryrrrrrrtrttttropmmbYojcjkjkppkppuy_C8C8Rozyc88828822",_tyyyyy|yy|yyyyyryqvrrrvrrvrvtttrtmjmajpjkpjkppuuvx_8RDRDD2R~R8822882288D<ayyyvyy|yyyyyyyrvrvvrvrvrvtttttrpmjbbpkpkpppupuyxR8RRDR?88RA8822)"88CC8DCRjvyvyyyyyyyrryrrrrvrvrvvvtrtttrtmajppppuuuvuvx_DDC',
    'Rh=6DE48C282))8888DRCDRFovyyyyyyryyrryvyrvrvvvvttttptoobppupputxxtyxR8DERL68=688E82822+22888?DRRRaoyyyyyyyyyyyyrrvyrvvvvtttrprpmputuuutxvxya8EER>6>R3686;D828C888868;DRRRRaot|yrrU7==>L/&>vyvvvvvtvtttoopuxpxvuxvx|R;R?>=>=6==R668R4+88488;8?8RRRcb_VN;4)*****',
    '&**+;vvvvvxvvvtttouvuvxxvxy|x?8>DR=3>>6(616D8R88D848;RD;RRRE?;222422288*22*+$=yyvyyvxvxvtouuuxvxxyx~jRER6R66hR31D68>>88R;h;8RRRDR1;E14844442881040&+0&oyyvyyvyvvxtwxvxxxyzz~cRRR=R3>R6=;R=R>R66D1;RR>>R>>=h=11184444164;10*10*N|yxyzyxyvvtwxxtxyxz|~Rg_>=36>>6',
    '6>=38>>68R8R8hRRR=>R=6(1868644/08;80144*0yyyyzzyzxvtxtxvxzzz~yRgL;=/=6>6=h366R=>h6>RRRR>RR=>614800;;6;;;408604800b|yz||z|yytwxwxzzz|~vcRER/6=666R=6R>6=6R;hhjRRRRRh>=148046;;888;6;;;6660Nyz|z|yzzyvxwxyxz~z~pg_R=36366Dh36==;R8R6Rj_>>h>RR6>868686;=8==;8=;;8',
    '6114t|z|z||zzywxxzz|z~~jgRR66;66=h666;66;D8R6>RhhRR>RRRR6=6666;8>86>668>=/64R~|z~z~z|yxyxzzz~~~k_RR66==6D>=D==688>;h6ERRRR>6>R>R66666668R=;;/4>=;;66>||~z~z|zyxzzzz~z~~cRRR6>R38R>==>>=Dh=;;6;h_jR>6R>RR=68=616;=8R61;=668=R1v|~z~z|zywzzzz~z~~_cXE6=>==R6===>',
    '>;R8h61RURhL6=R>>>R36666;;;66;14;868>=6m~z~~~z|yxzzz~z~~|cgRE;=>66666>6RR>h=8;;RhmRER=>RR>R6666;;;D668616=>>RR6R||~z~zzyvxzzz~~~v_gRR8R==>R=>h=6668;8;8>hmR==R>>=>R6=8688=8;;8;6;8=8RRRU|~~~~z|vzyzz~z~~pchRRD>R>>>66=;668;8E8>;Rph>R>R>RR==66=D>>>;==;668=RRU',
    'RU|~~~||yvwzzz~z~~pgjRhR>>>R>6=68hRR8>RR8>RobRR>R>>R>h/6666R;618=;68>=RRXRy~~~z|zvwzyzz~~~jkRRh>DR>>=668>>Rh=R8RR=EhoRR>>6>>R>==;68;>648=;8R==R\RWv~~~~yywyzz|~z~~bcRRRDRRR==8>6>R>RD>DRRR>bpRRR6>R==>R6618;8=;8=>>>RRRRmRr~~~~yywzzzzz~~~jcRh8RDRRD>R8R>h=DRD',
    'R>R>RRoRRRR>>>>6R6=686;8=>;R>>RRR\mmr~~~||yvyyz||~~~j_RR8R>RR>R==RRRR8R>h68=;Rb_RR>6>R6=>>>=8>R=68>RR>RR\Rmbt~~~|yyvwvxyzz~|j_RRRRDR>RRR8>=R>RRRRR68>RRmRRR66>R>R==>68>==8>R6RRR\mbmt~~~|yyyvyyz||~|k_RCR>>RR>RRRR8R;8RRRh>D=ER\hRRR3R===R=R66R=8>R>>>RR\gmpt~',
    '~||yzvvxyzzy~|jhR8DRD6RRRR>h=h>RRDRRRR=8RR\RRRRRR>>R6>>=;;>R>RRRRRmmoor|~||yyvtvyyzy~|RERh68h8h6Rh>68RRRR6R>DR>>=R\RRRRR>RRR6=68>8>>RRRRRbboomt~|yyyxyovuvvz~|EChRR8>h=R=hRRR>RRRRRRR>R=6>RRRRRRRR=R>==D>>>h>hRRRmmpo\t||yyyyyPvttvy~~?8ARR8>R8R8>R8R8Rh=hR368',
    'R6ERU_RRRR=RRRR6>R>R6RRRRRmjmoomy~yyvyyyLbvtvv|~A+8RRh88hRR8RhRRRRR6R;RRR>R=LcXRRRRRRRR3R=>R8RRRRRbmprmv|~yvvyyvLNpvotz~_RCD8RRRhRRRRRRRRRRR8R>RR>>ER_R\_RRRRRR>>R=8=h>R_bborbo|~|yyyvvvWLVjrtv|pRR8>8R=hhRR>h>RRh>R>hRRRR6ERmRRmRRRXRRR6=D>RRRRbbbmjry|||yyyv',
    'vvWWL_bjpytRRRh>=8RRR>RRhRhRRRR>RRRR=6EobRgmbRRmcR;R>R>RRRRobmry~~|yyyyvvt.WWNRbjjthRRhRRhR=RRRh8RRbRRRRRRURRENboRbgjo_RmhE8RR=RRRbR\t|~~~||yvvvvt(#WWP_jct[hhERRRRhRhR_RRRjh\RRRUEER7RXmjRRRgokbjR6h>RRRRRXv|~~~~|yyrrvvmK.$KWPRjp[XRCRRRhRRotvppko_R_RRRR>=R',
    'XmoocmcRcppph>RR>RR>\y|~~~~|yyvrrvtPrW..WKX_pktypkhprvvxvxvkkkjb_R\RRL>UR\crbcmgbRptp?;=RR>hy|~~~|||yyyrvrR7Lo~.7KKXhmv||||yxxvxxvxpkpkjmcmR\RLURmmoojjojEkpuR;8R>c||~~~|||yyryrr[7#vmU[$.KWU_y|zyzzyvxvyxyyxpppjmjmcmRWopprorppttutuRR>R_|||~||||yyyrrvX.$#K3',
    '7Xy..7KX_z|zzyxyxyxyxyvxtppojbbmj[orpttxyvuxvxxpERh||||||||yq|yrrU.##)7==K|y#$77W_x~yxyzwwzywxyvvvtprjmpoptpttvyyyvppovpRRy||||||yyryyrrU.# %AK77Ly||.$777Yu||yzyzwzywyxyxvvuttrpttttuyxvuyyvy|yy|||||||yyqyyr\7$# %9oK37U|y||K.77.Upzzzzzyzwzzywyxyvvtpvvvxtv',
    'yyvvxy|~|~~||||yyq|yvrrW.## )Ab[33KW|yyy~r77777Xu~zzzzzzyzyyvyyxvvyyxyyxyxvy|||~|||||yqyyyryr\7###!"PYVY3.6W|ryyy||WK77.Kmw|~zzyzwzzyxyy|yzzyyzyzyz|||||||yyyyyryry\K.## !5VVMDFK..Wyyq|yy|~vUKK..Wbwzz~zyyzyyzyzz|zzzyz|||||||y|yyrqryyr\K.$## +P[VVQQQ.3(W|y',
    'yyy|||~~mLK7.7K\twz~zzyyyzyz|yy|z||||||yyyrryyrvrWK.### )>X\XX\\\m.3.K|yyy|||||y~~r\W7.77U\tzzz~zy|y|y|zy|y|yyyyyyyyrr\K3$### %=UWKWKKWLWX37..y|y|||||Wq~|r|yrWK...7KUmtvzyz|||~||||||yyrr\WK7$###  !6UWWKWKWKKKWU3..(W|||||~|qy~|r|~~~yrWK7....KLXXboototoom\',
    'XWK7.$###   $>\\\W\WW\WWWW\\3.3./ry||||~~|~|||~~~~|~yr\WK..............### # #   #7\v|rrrrrrrrmrmrrr...$3ZMPPPv~~~~||~~~sZontvvvvrrWW77..$$$#########$3Lry|yryyyyvyvvvvsssvy//(.3dOMQFArrK|yy||O@A@@@O@@OOZdonod[\XVUNUUPUUX[\mm\W\W\\W\\\\\rrrrrvvy.(($.ZMPOQ',
    'Mrr7ryr|s@FOFOD@D@@<@5@9@@O@O@O@D@A@9@55;44255445;;;;@K@LOOUOV/$./?OFOPQOvyy|y||n@ID@DD@<@<<@::-------,--5-,5,55,5,,25,"5,555555555555$(;@OFMFOQMrry|yy|ZDOCDC@:C:@:-::-:------------,-,,,,,,",,,,,,,,,,,,,-,-4@M@MOMOFFOm||||~v@C@C@:C<:<::8:---:--------,---',
    ',,,,,,,,,,,",,,,,,,,,-,-D@?DAD@DD9@@b|~~s@<C<C<:<:C::8:::-:---:-:-----,--,-,-,,,,,,,,,,,,,,-,,,-99<<@<@<@D<<:8:--:@:@::<::::-:-:--:---:--------,-,,,,,,,,,",,,,,-,,,,-,-<9<<D<D<D@CD@C@C@CCC:C::::::<::-:-:-:-::::------,-,,,,,,,,,,,,,,,,,-,-,-8<9@<@<C<C@:<:',
    '<:<:<:<:<::8::-:-:--------------,,-,,,,,,,",,,,,,,,,,-,,--9<:<<<<@<<CC@CC@C:<:C::::<-::-:::-:::-:--:------,--,,,,,,,,",,,,,,,,-,,-8<<<:<:<:@<<:C:<:<::::--:-:::-:-::::-:--:-:------,,-,,,,,,,,,,,,,,,,--,-9)@88:<<C:C:<:C::::<::--:::--:--:-:::-:-:-------,-,,',
    ',,,,",",",,,,,-,,-,-<:8@:<:@:<::@::C:::::::HC--::-:-:-:-::::-::------,-,-,,,,,,,,",,,,,,,,--<<:<<:<:<::::::::::::::HC:HB:::B-B-:::-:-:-:------,-,,,",""",",,,,,,,,,,<8<-<:<<:<C:<:<:::-:-:::CC:IH:::::::::::--------,-,,,,",""""""",",,,,,--:<-:<:::<::<::::::',
    ':::::::::C:::--:-:-:--:-:-:----,,,,,",,,,""",",",,,,,-8:<8:8:<::8:::::C::::::-::---:::::-::-::-------,,-,,,"""""""""""",",,,,-----::8:-:::8:-::::::-:,:-:::-:-:-:::-:-::::-------,,,,""""""""""",,,,--8<:-8---------:--:-:--::-----::::B--::::-:-:-:---,,,,,,"',
    ',""""""","",,,,,ddcdd`Z^TTTJICICCHC::::-:-:-:--:--::::-:-:-:-:---8--,,2"""""""""",,,,,,-L=6>UXX\XUX\[\[X[\[\[mmmommmmmmmmmmmmm\m[\[\[\[\[\[\XW7$$..KWWUDGhhRGDhh;=EX\[\X[m[m\[\[\b\bm[bm[Lmommbmmmmmbmmmmmm[mmmmm[\XXUWW7...7WqWEChChhhh>UX[[\[\[mmmbmm[mm[[mb',
    'mbo[>Vomommbmmmmbmbmmm[bm[m\m\\XWXWWW7..7WWWRRhhhhX[X[\[\mbmmmmmbmmoXPmmomroN[toomoomommmmmbmbmmb\bmm[\\XX\X[\W. .KqWRRRhh[[\[[\Zm[m[mbmmmZm[mmnmoooromrotmotooommommommmmo\mmm\\\X\X\b\7#$Kq\7=hh[\[\[mm[m[\Zm[m[mmmmmroornromsrtrororo[oomomooommbm\m\[m\[m[',
    '\[m\7.7rqU;h[bb[[Zm[mZmmmmZmmmmnmmornrotmmtosrorsrmrorooomooommmmXmmmm\\b\mmrX7Lmq[Lmm[mXNmZmmmZmmmmmZmmoLdrrornrnrnrrsrorsroorororomormm[mmmmm[mmbmjtmWUmrmbbb[dmmmmZmm[mdmmmnrnmrnrnrrsrmrsrsttrrtrotroorormommmmmmmmmmomooopo\X\rbmbmmmZmZmmZmZm[mZr\mnrnmo',
    'nrnrnrsvrvrssrsrttrtororormmmmmmoommoomompt\\mbbnmZmmZm[mmmmZmZmmdmmmnmnmoosrn\ososrrttvttvrtrotrormmmomomoooooprjopm\bmbbmdmmbZmZZ\Z\mdm[mZ\dmod\nmromro[rnrsvvrvvsvrtrrrommmmommooortooomotmbbbbdmbdm[[mmZ\Z\Z\ZZmZ\nmmZ\doosoosrsvvvvvvvrvvrvtrrrmomooomomo',
    'opotojoobbdm[dm[bZmZ[mZmZXZ\XZ\Z\d[[ZommmZmrnvtvvrvvrvtvrrvrrrmomm[mmoooootpooojbbbZmbbdm[Z\Z[Z\Z\XZXZX[[[Z\[ZZm[[[mmnvvmZyrsrsrvrrvrmXomoLXooootooopotobbbmdbbmZ[[ZmZ\VZXZXZ\XZ\[\Z\\[mmZ\ZromdrvrsmrrrsvUmrrrromooobooopoboopobbZbb[d[mZm[[[X>KELXXZX\Z\XZ\Z',
    'mZrmZr[ZrrrsrrsmsvrvUrrrrtrooomooootoojjoobbb[bbmZmb[[[XEL@KLZX\ZUXZUUUXUXm\mnmmnrmmnrmrrrv\=mrmorttrombooootooojobdb[Zmbb[Z[XNOUU\ZXXU=KL==U@@O>L4?LUZm\ZrmmmZvrsrmUmrrmororoootoooosoonob[bbb[bZ[[[OX\Z\OW=LL=@K@=@LLOL@0;ZXUXXXZ\nmmmmmrsmrmrsrotvrvttooooo',
    'oooobbdmb[b[mZUm\XKLL@LZU@K@KOK@KO>;>;UOUOLOWUmmr\Xmrm\mrrorvrvvmmsooootnooobobbbZ[[[mmZXU@LLK>>@K@K@K4=@7544OU@L@L@XZ\L;Z\rr\\rmrrmmvtvrtrtoooooontobbb[[XZmZXXUOK@;4445@@7;@@K@;@N5;OLOOL@U44@&1rnrmrrrrorrrmotvtttooooooobbbZ[Zmm[LNZUL@644114>5565O@@@>O>@',
    'ZOOXZU@1@KE>LXrrrXXyrvtororvvvroootootbbbb[b[XVZXOL@64@65@;4451@@55@ZK@ZZXZ\@rZXnX@ZE+\rrry|yrvrtmrvvrsomoototbb[bb[LOUE?E??;@65@65@5"5OO@OOL@?=Ormnm@@XON=EOmOKUKyyvyU\vvrtrvrtonrnotbbab[NXV?@=@>@>5@4;@+5@@@@OOZZEOLO\nmm@=mXL@Z=ZmONsL5Or|L\||vrvvvvotorov',
    'bb[ZNZZNEEOU@4@N;;5@455@ONOZZ;?5@L@>@\@rs\mX;;\ZN;rELX[~~~~|yyyvvtttts\XbbVNVXN9@>@?5?@N@E;5@@@;@MZQPP@UU??UOLO4";ZXOVr~oo?4|[LUy~v|y|y\yvvvvr[\bVPPON@;ENA5AM@?O;5@>O@@OVM?OX"??;=5@;L;""5?NOmvvwU1o=>>Lrr||y|rvyvtrsttVPVNONM@EO;?OE@;5@5"5UZ@OdMEP;";=@K555',
    '55@1L;2?12[o=Ny\XXr~v\v|~yyyyvnrvvVZ[ONOP??M@?AOA@?"?5@@@?ZbZ?M?>?L;;4L4"*15@L@6@(LM)NZ||Xr~yy|~~y|y|vvvvvaYYZPM?@?M;@MF;@A5@;@@OZ^Z9?U;;;5444"2>5*1K;33=5+?PV0Z~vvymtm~~|yvyyvvvtPOPAM@9AAAAAAO<?95;,5@8OSQ?9@645454"1515@04144>ZOP?XmUVyv|tw\v~|y||yyvyyQMM@',
    'MFAA9@P9<@A<A5545--@9M@5?551@45"4;"14124"4LZ>A0UsU1U~~r[\m~~||||yyy|QFMDAMA@AAM@<9-5-955@@@C@OA5@E44+&55521++545++6O\?4rt[[[vNLy|ry~|||~ymrvFDFD@A@DA@A<9O@:-,5@,,-:-25;1;"5""",;+"1""+2+2+)@Xr\oZ[y~o[myrX||||~~~|UFFMA<ADF@D@D9<:-@:,--"":?42""15@@15""+"")"',
    '22;,5"%NrmULn|z~~t[vtr~|~~~~\UQODOD9DO:IHOHO@H@-@,5,,,"55EL50=O;,"+2""*&""1,422+Xv\Xd||~z|vrbr||~~~ymvDIIQFDDQDCICDTC<""@"",""",@4@U;?9;","+""2"""+@1UZoZWsrmwzot|~zyr|~~||~|~QIFDFFQQIC:-,<<5",,-5,5,,25>+152,")5,5@;5"5;00=>m\mr|||~zzvy~|vm|~|~~~~~IQIFFDQO',
    'F5,O<5"",--@""55,25O;5"""""12,"-H-,2,,;;U\sssr|z[m\~~yv\v~||~~~~QTDF<<QQ<8,DD-",-:C-@52;525@L@">1@")"+"4,)"4,,+Ly|s[4N~oXmyyzvyrr||~~~~~IDDD99A<<<,8@,--:,,"952"""2;@=&";*"""5"@+#4>=>;LZ?d~n[~oyt\Xt\y||~~~~~||IIIF<F<<85,-D<,-,"-@--55@"5@"@5-@+O@"")"2"5@=4',
    '@KyZm~o?oymtXXtr|~~|~~~~~|ITFDFD,558558SD,,,,,@"-,5",@-@@,25"59"""@@"""66Zyswz[tvytt|zmX~~rrv~~~~~IID8<-5588,8OIJ@:--5--@@O5"55"",""429"@@Oo@5@ZOrsrXnv~z~~z|y\\t|X\r|yv||<9859888<58<DDH,"--@@-:@O5-,-"-@""@ZO5@`ZayZOObZbX64|zcwyztv|tr|vrr|||||959<88<<DI@A',
    ';D:8,"--"",,-5-,@"","5O;-@OdYdot+5oyL)ysV[b[tyz~~yyyrmy~~||~D9<CD<<<<ID<A@D@:5-:---@-"""5,""5@2OOQVM2"aV4mv|V[yzXNvr[m~~r\yvrvy|y||~D<DCCC<C5<FQDD8,C:D----@"-@"",@"2,@ODMQ55:9@=?dv|~|zbo\ozv[\tt|ytyry\|||DDCCC8858:D,<<I<:89)"O@,5-@-",5,5,,92"@HdS?dM"2o|z',
    '~|zb[UorNPm~||rrv||||~<DFIC8888<D<<:DC,-O59QA5@",@@"",,-,@5<@:zsM[?2Obsyzvyo[XN[X[\mmzvm|rr~~|FIRRCC<CDD8,,<<-,:A5?A5592599-",,"5@OZD@AV?A?5EOLNbsy[VPNoo>Xmvv|vy\r||yRQaIB<88DCC:88"<D<A<55,-AA5955-,,"-<9aYT55OE@OVoQM[w~w\PXb\X[vyyrvrr||||9RaJ<88C:8:H-8,<',
    'O<<AO@,,@E5@-55,,--@2QZan@999OsjVYZv~~zojmoorm\rrrrry||~ADF<<88<:C,"C-<JCTD:8-,",99,@5-,,-599DDaa-TO?Qpsuwtzwvyyoo[\m\rryy|||||WDA;D88-:CC,C:85IC<FI,),-5-9@C55-@OOM99OTcZsjDQjjzzzzytoztLbov||Urr|~|||\DA<DCCC8CDD<,-DCB:?9,"-89@@C,-9@2,9QA5T`Zpnzowyppzz~~|',
    'v~yU[Xm|\Xv|||~||~DD8DDIICI<--CICHIMAA,---<5A<5OZ49T55A<55IIjwv|ztswty~~|yyYrmLU\Ur|||~~||DF<<RRTJC:-Cc8":PA9A95-AA2P<@5?2Q8COA:85OHOazwjttvov~~jRv~p\oytvr||~~|||RTRRDFDTJ8-D_--D_QMN9,<M?AQ5<9OQO""<D@<SITTawoP[jjb|z~vbo~vom|m\Xr|~~~||aF8DAA9<T<-IDC<DT@PQ',
    '9-A;59C@<<TYII2IgD<D^TcFlkbPbtz~~~~tovvvmmrrmrr~~~||95?RRFICDI^`T:-"-<M958M?9"-DO<YIH<DI<FY",OgZcdMtstz~|zyt[X\tzy||r\y|y|||5DY___aTRD``T@8@DA?,8:<9<@<@9,9T<-D<99sFMcdT_YbzwozwzywzmU\trvtry|||q||yYYYaaajjc_^TIJaTFA98,:9"5A?<5@5@;Q9<QankuAJjdjztQb~wvzwy~[',
    'm\\r|ry||~~|yyYYVYccjca_ZjY<SDD-"OIHIFF?ZO2AFMFYQAaacZnYTZPaYabs~ztyttyXzyz~|vy||rr|yvaYc_YjjaTT_jZ,TO8@FTJ]DDM;ZV5?FFAMQaaaZRjdpaRo[[[oz|v~zyzzvyv|yvy||yy||yYRcRTcaaTTIFIC_O<F<:H,,AVQDQPMQA9AY_daQYQAapVMYYYbv~zz~wyzryvv||||||rr|yYPFQ_YaaFTTOF<,:HCC:-:-,',
    'OT@TnFAFYZTYpY[Q;abY[aYaU[v~~tzv|~ytvr\y~||||yyyYQQYYQYQ9TgdT<::JCT@DC<<,,,dbQAT`IDZapYaFYaoRtwvVbtwztmottvyrrWy|~~|||||YPQFPFY[ADTYATTTgIC^TI-OC,:IDa^dkOCYabNR[AYyaDYbtvyormL\Xmmrr|\r|y|||r~~YFVRQQVRDDRa9<RQTFIf@c<<2"@9<@-C^ITYYjaVj[EjtPFN[ot\mmp\[XXr~~',
    'rvyrrrr7rvaYYVVYYQYQMM<DRYAYMIc`FTQaA2TJ8--DQQP<DMapbpmEVoXmXmvmomXX\|~~~~yyyy\Wr\[bYYajbjoRQYRFFRYTTIZDZDnTIFFIIabMMRPA9FVVbvzb[bNXV[Xm[\tmm\y~~~||||||r|[bb[aY[jbM_RY_aYjYDIIcaITTZ<P^IazRERERVVPVozyvboobmmormoXryrr~~~~|y||y|y[boaabbob;Mp_YYRRabIjgQOITIQ',
    'Yj_jppPDMPVAEXXtvzyyvvmovy|rLm|~~y||~|y|yyrrVVobPRboP9cjFjaRQpaFpQD5TOTjbokkYVRYVVb[Xobmbvx\U[tvvv~|vy||~|yrr||yqrvvmmboYMFY;FjujpYRFajQIQIdfA<jYjpuQEa[P[[obbbvttmUP\rvyyyvvy||||yr|y|rmryrtmXmoRRRERRubYjpYFjp_ZgaQY5FQYauPAboY[mb[b[vvym[vmrvym\vy|y|ry|yyy',
    'rryyvmrbbmbaYYRMFaRVj_pbFFRcja_pYFYMVbbYb[mbpto[\[[mtttm\rrU\|y|||y|yrrrWv|rm\omrbboRYMcRF_aYa[FRYFFajZ<YYaRPaabojpoooVmbXL[mXrv\yv\X|rr|y|yrr|ry|rr\Uortbmo[RRjgapbMoRERPF_aYcYYYMMRY[jtpoob[[broX\bXmvmvrrXy|ryy|qmyyyyr\\K7mrottmjojjpobYR[b?RMRFYoMRYNaRaa',
    '[ojoojb[b[otp\mrrvvyrvr\yyyqr>Uyryr\XK7KmomroooooopabMNR[RV_RRojRERYbP[oYb[bjbbPbrbvvtrtv\\y|yrrrrryrU\vrm\WK7="rmoomoobttbboR?RtjpbaPaRPjopobjtboa[bb[Ubvorrv\Xr\qryrrrr\rvrrvr\XK77K""ommmmorRRmr\mta_tbjjjR[PMkj[jtopttob[[X[[torrtrX\rrrr|rrrrvrrrm\UK77=)',
    ')2\roommmrRRmommvojpb_vtajoaVRoptwvwtt\[X[or\rryyrrrrrrrvrrrrrr\WK7776)"5W7WmrmRmmrmmrtmty\[ob[_bopbbbtootttotm[[\mrrmryyrmUWrrrrrrmr\WL7.77+%)?WW$.KWmmoromXRrmptmmmXR[_vvoottpootootrrr\\mrr\\r\ULXrrrr\\\WK7...3)%"NWKW##$.KWmortrm[mmr[ormryrto\\XXX\[m\\r',
    'rrmrrmrrXXm\mrmr\m\\WK..$.3*!!?\\W\\.###..7W\mttroomrmjmob[NEmorrmm\mrrrtrr\\rrrrmrrrrmm\XW73.$..$! ![vrrrrrK7.# $$.7KW\rprproorm[Xb[\mm\\mmrr\mrromXmmmr\rmm\XWK7$$$.$#   =v|yyyyyy\W77.$# #..7KW\mrprporprbormmmororortrmrmrm\mm\XW77.##$$$##  0r~~||||||||r',
    'rWW77$# #$$.77KW\mmommmmbmrormormommm\m\XWU77..$ ##$$##  /Urr\rrr\rryy|q~|yqWWK7$# ##$(...7KKLUXXXXXXXXXXUUUKKK77..$$   ####   *;MPE>>NLUUKXUX9;vE;9M&(&&(/&&&&$%&&(((*//(* (VNNP&&660*&*%00*&*061*!!+%%>bMv|y||~~~~|y;Ny;;?; ((&/($!$&%$$#*&/////0& >[P>&1&06',
    '0*1//3*/*&3660&))%%6Po~yy|~~~~~y;Vr4;?;$(/(#!(&$!(&&!0!!(0//// #[[40=(30)%1600/00*36101&&+% 0m~yyy~~~~~y4mr29E#$3(( &&/0&6!($03 &/(($/* X>&=3>0*0&13**/=6*016300!%))1b|y|y~~~~~~5rX2A4#$(&0&#&&(!6&!!!=$#$/&$(/ XE*K&3103&6U***LN!0/10300*))Nmy|yy~~~~~~;vP2A&',
    '$/!&&/$!/&$6$!$#3/!($&(0/ L4!>/&36006L*/$6r%&0/$060*)!Ubyyyy|~~~~~Ey>;?&$0#&!&/!!$#6$!# (6#(/!($$ UE!=3(*63$6\0*&1[*&330060*)*\[r|yy~~~~~~Ey;5A0#/&#&#&$# #/0#$!!//!($&&$&vo)0>(/6/7=m1633N6/=600*1*)1mVr|yy|~~~~~Xv+;A6$&$#!$%&$#!$/$&## 3$&!!(/Kvr=&L3&=0=7L',
    '0363660630000+!=r[[|y||~~~~~\r2;9>(/&#!###%$$$($&&$$!$&$%$3\rrL!==$3636/&/366663/&00**%1r[X~y||~~~~~r[2;9E/(//!&##!###$!#$&##!#*#!Kv\\[*!>3$&3360/*3=703$!**%%&6m[P||y|~~~~~yN2?;A6$03#$&###$($!##$## && Krr[XmV%!63(!&63/K3/63/*&*+*0/ro[Nv|y|~~~~~yE2;9?R3#3',
    '0##!##!#&&($#&&&*!/mymXNVr>%!6K0###(73#/6000%)16Uv[VNv~|~~~~~~y=5;??ER/#30(& !$%!!&(!/!&(.ryrXVNPmo1%!6=00($($//0*%%6==WvrVVOm|y||||||v449??;AR6##36(&(*0$&*$% (7v|rXVNUOUZb>)!+6=110+00*0+>L7\yrmVUN\yqvryq|yr2;9;???MRV0##!//$(&0$  K\||m\VLNNN@NQo[4&*%***&',
    '&%44=KWryr[[NOUP|||y||yy[2;9??A??ERa[N6!!1/(&((\~|v\XXNNN@>OE<Pjtpb6&0/06>K3\r~vmXXVXPOE|yyyyvvyX5;;9?M??AEAPkxvuo=*$$K\yrXXNUOL?>?MAA?FYjtwztorLK6$U~r[XXOXOUN?|~|||||yN49;???E?E?DM>003## #! $K=UNPUP?@>?AAAAMMMYbV&!/  !# /UU[ZXUN@M9v~~~~~~~;;9;????ADE;/#',
    '## #$!/( 0($[mXOLE;?@?MAAAPQ=* &#(!(&(&#/.3=UZPEM9m~||~|~~;4;9;?E9AE&#$/00&*(*3&#!3#KLLNL@L?>?@E@QM0$!#&*0&/0&033*## 3VON?[~|~~~~~;;5;???D?&#/&1& $&!$(#!#6/ #1[NL@L@;EAA=0$*/&!&&***/*01=6+*##UZ?P~~~~~~~;9;??9A1$$/0!#$&#$$&#(((//&! K\XL>E?P?##%6$!&&&&&/&&',
    '&&/131*=#3[PN~~|~~~~;;;;?A?$/6$!$&&#!&!$#$(&///*!!6ZLEEO=!&0&*!!!%&&&0*$&$&/0/*6!$UZE|~|~~~~;;;9??&(/3&&&!$&$($(& $$$0$**)#6\NLU)!*33!!&%$&$%/*&&&&*//003+*LPr~|||~|4;;?A/&6*#&&$&!(%$&$&//&(//$!&)!XZLO/!(3%(*$&%&&&*&&&&%(/&/10>%(Xr~|||rj414A1&*&*/&#!$&&$#',
    '$U!$(/$/3/&&) /\XU!!00#!(&&$1**&&$/&$&*($=*>1(0o~|rbjj?;;?*&&$$$!(##$#!#&\!/(&$$$/*$*!!m\=!&0##$&$!0X%&&*/&*&(/*$61+=*$U~robob;6;;**($###$$#0##!3\ &/(($$$/!*%!Xr;!((!#%$&#>U!&%&(/&&(0/&3>%=6$0vnoobj;4?4&&$#$$!$&&1%&#3X $//($*($$&% XrX!&/!#$&(#U> $$%*(/&&',
    '//*/1%1=($tvooob;;?*$/*$##!#$/&#!#6U (3/(&(((!0) Xr[!!/(!#&*#X4 !$3;$0($&//*%!0>0/Xwomob;;?&#&//!####0&$!#LL 33( #3/(#$%!\m\*#0(#!$&!mE %$16%3&*(0*00!(=0/[toobo;;;&!0((!$##$!$#!%XL 3$###(3/!0! \mm*!//! $$#XN!&$0>#0((*010+!&6$!Uvmomb;;4&&0/&$&/&&&&&&#U7!*',
    '(#/(&31&0!$mmm=%(*##!&#6=&&$1U#(*&$/0/*!/6)#Xtooob;?;&&/(&(&(/#&0(&#=&!$&$(#$*/#!&*r\mU)/( !!$&&$&/$1X#$*(&(/*0#&&!(\tmomo;;;&&(/#&((&$#&&&0=(###$(###$%#!/m\X\*%6# #!$!&&(0//(*/0(*(&36&*&#Xsmooo;4>1&&3&#&&(/*#$#&3!####$$$$##& 0v[Xm>!33! #!$$&&/30/&(/*//&',
    '6N)+*$\oooom16;;#$0/###($#(&##&/$$($(#(&&$&!\r\UZm*&//##$!$$&$003*(*//0($/! /\mmtmoo464>&!36$#####$($#$&$#&$/$&$&6!LymXXU\X!&0&!!## # (//0(&$//(*94 1t[Xnomo464>*#$06($###$$$&##&&(($&& /&6rrXXNOUo=!10&&&# #$&$(*($$//?;4 (mm[[oobo1/1=6$*#06=3###$$!##$##(&#',
    '!63Lrt\XNUUUZr=#&**/(#$$$&$&/($(5&#37rt[VVoomo133/3&*+$!(6=(#/&#!###$&!$677rv\XUOLOULOm>$!*110&%%!$#$&11&(6Urm[VZXoobm00/13=&$0*&$/63///(!!&&&/36KrrmXXNLULOEEObX0!!$00+**601+/3/7KrmXVVVOmoom$(3;;>E**0&&&#((//600/&337Lrv\XUNNNOE@EEEMQbX>$ !*&&0!!%0KWWrmXU',
    'ZXVP[obo3331;?ERE>60!00#0&#&&$37Lmyr\XXNUOL@>E@EMMAA[j[>=1+064=XmrrmXUXNXZPO[obo;44>;?>;9?E>666&($##0\\\vr\XUNUPUN@>@EEAAMEAMPY[>$!/66/Kmr\UUOUNPVMMVomb;;;?>A??;9?MRP>4&$!06\~v\XUUNVPUOE???@?AMEMFYX6#!#*((/ ##$=X[UUNOPOMOtbb;;;??>?;?9?;;EM6*00&# KmmXNUNX',
    'NN?E@E?EMAAON66*/0//0#&/3#$ #(UmZUNVPFMomb;;;?>???;A;/30$/0&(/6*((LmmXUNOUOEE@?AAAPY0 $36/$3(!/3$(0$$ $6UmZVVOMmob;;???>??D1((*&/>1$&&(/&((7\r[XUNNNA?AAEOV;((363#$($((/*/&*&($##6\ZXVM[ob;;;?>DD=0($$/600&&//*/&&*/3Lmt[XOUOLAAV?*#6=63(##%$(((/((/0&&%!#3mbZ',
    'P[oo;;;;A>1((0(&66$$&&$*($&0&&/(.Lt\UPLMEPE!$3K///(/&###(*(/(//0!*%##3UoVZmo;9;?1((//0&&/&$&(&($&(&3/!$1(#=tmXOLVV%#663#$(*//(#$$(//3/030%0*!##XZXob;;?;$$///(*(&&/*&&$&&0$&6(&&3%$6\mXNZ= &6K/ (*////$$/&&//0//6/!&&! /oVob;;E1$$66((($/&&/(/&$$(0$33((0%*71X',
    'm\[%#0==/$&//(/3($&&&($$((7/$(%603oZmo;E4&$/36$$&*&&//&*/&&$///#03/0&*63mrN$367*&*&*0//(//(((/&&(336(/$6=#Xm[o;?&$&66$$&*&(&0/&((&&/033$(3(30!$*X|0&K30&#&($/////$((!//$$(3/$3/&&!=omo;?&066/$&&**(*//(&$0&&333/(/3(&%!%[|6(>3&&$%$#!/(///$((*///3/3(3//&#$\bo',
    '?1/N/$&*&**&(((0/&&U&&33333(3(0%!!X~/06&!!&$$&$(/(//0&/*&/*(733/3/&/ UooE%=L$&&&&&&&$6L$/&&\((33/7//3/6&0 Xy#13&!#&&&$/($/((60*/$&6/3333K/!0*3to10L>$#$$&&(($[\$&$/[($6636330631&%>r$03*&!&&(&(/(//!=6/1&0=336/3K3***!Nv&>N>#&&$&(($$|U#&$1m$&=6/3>//0&00%6r$0',
    '0&&$$&&(/&(/(!LU$*&/K6//37==&*%%#m1>U/(*$$&$&&3|3#&$=m$&=36=K36(&/0+1W#11(0!$&(&(((*(&\W&&&$\L(336630&*% X=LL/&&$&&$$(Nr$&&#XL#*663336=$&*10=7!6**/!$&/&$*/&(&rU&/&&r>*3K376&&+&#X1LL/&&$&$&&6\>&0*&mL$//363663/**00>7&6*//&$&*/&&//$(y>$*&(v6/637K=&***#\1PL/',
    '&&$&&&&=\6$006\L#003633K&/00*>K/*6060&$&&&(&(/&(y=$/&3y/(736K=0*&0$[6LU0&&&&(&(=v/&($=UU$63=3(6=/0=*&LK7306/0&&&&&&(&//$\6$0&/U3333633=*&*$[&>N&$$$*($*Lm/0$$6X\$3/=/&/63/0&&EKWL#633*&&(&($&/&&6/$//(33/73676/4*1$X+1L&!$$&*$6L>3($$1\r#63///0=/*/1&/Krr$0=(6',
    '&&&(&&/*/(($(///(/3/36>70&**$L04U*$&&&(&66/60&&0XK16&/6/(=/0&&$6Kr|.!>=(0&**(/*/(((&($/6(/3(367==*1*$L/4>6$&&(&0(00(/1*(E1*($(0/(6=/&*=67vyU$3=00&//00///(*(((/3333336L300+*/m00+L($$&&(10//(((*6*((&((/676/$6L(Xrrm#1==3/&//////(/(((337363/=L1&10(Kp1&&E6$&*',
    '*(3//0/*(*((&*30(0=63/&==Krr\rK&36=6***/*((/((/0/6673//33*/1*(\j>*$=6&*&((/((&//(/*/&(//03=3303*1\r\\Xt7$6066/0/0/((/6336763//360011((moE1&&0*&((06/(0*//*((((/0/=>(/=6$=qt\XXmm(33$==/000//3=636=666366014*(/oo?=&*60(&((61(0/*(/(6&6(//066/>($Xy\XXXXbU(6/=>',
    '&00100=300663100(611*/(U\U>E/*>6&*(*//06/(((&00//0(/6==1(6yrXXX[XXbU//1=6=6/00313/(06//0014(((6r\X?E>$=1/*(((((61(*(/*3(/0/1=>=*(ov\\XX[[[XYU/$/3>=0//(100(/6/041//((/\[X[>>E1&>0(/0(0//6/((((0=014/=>4(Eyr\\V[X[[XNYNK(/3331==6601/6=0;0//1>\XXXX??>E(0>(*/(1',
    '6(0/&(/(06(//04006tr\\XV[[[XVPPRb=/63(/066600/01(;=3EXm\XXXV>=;>=(0E=1/1606001/1660160//=mrr\XXXX[XVPPENPRK3./((=0(/((/(3U\\[\XXXRUP;.=>E;0//1==6630/0/011010(6LXrXXXUUVVVVPPPNEPPNRLLL673/6=7=U\XRXURUXXNRP>===>EE666/6=6011;4611/1/6XomXUUXUXVVVVPFYRRENNRRR',
    'RRRXRXXRRRRUURLURURUNP>?>;=>ER>RL>=611/066//(6L\r\XXXXXUURNMQVMNPRPENRUPUNNRURURXXRRLLRUNRUREP=;>==>>=6>>LE///0>LR=6=X\RUURLUNUNNRMPFPMPA>EMRNRNRNNNRUNRRRXRRLNNNRURNN=6?>E>?=>>=>>=>RURXUUUURKLL>URNNLNNNEFPEPRNEMNNPNENNNRLRURURRPRRLNNNRUNN=6>;R>>>;E>>E>=>',
    '>K>>LL>LL>NEENLENEEEMPRPMEFMMREPNNNNNERURXRPRPRRNRNLRURN6;>=6;>>;R>E>>=>=L>LLELL>NL>NNNLE>EENMRNMM=EE>RNRNNMRNUNNRLRRVRPRRRUNRUN66>;6>>>>=66==>>=>>LRLL>E>>ENELEEE>NRMRRMEMEM>NRUEEEENRNLRNPRPRQRYR_UNRN666==6=6ER6>R>=>>>LRLRK>LELELEELEEE>EEMN>EEEE>3>NEEER>',
    '>RLERLPRMRYRVR_XNP666666>66===R6=RL>LLLL=L>>>ELEL>ELRERMN?EEEEEEEEREENLELRELRRRPFRPRYYRRPP6661==6;6>=6=6==>R>>R7L>>>>E>E>R>>ER>E;EEEEEER?ENEER>EENNRNRPRPRQRYRNNNP6=666====6=>>>>>>L>L>L>>>>>L>>L>EEEREE>EEEER>>EENNLEN>EEN=RNRFRQPRYVEPPP6136/3>6=6>>R=>==R=>',
    'LL=>>=>>LR>ELR>>E>E>==M>>>EERL>ENE>RNNRRPRPRQRYPNNPP331/36>>=>>>=>>=RK7=LL====L>>LL>R=EEEEE>>ER>=EEEUN>>R>LR=ERRPRRQQRPNNNPP;>==6>R=>>>66R>>>>6>>L=K=>>>R>R=>R>EEEREE>>E>>EENEERLELLERRXRPFRQPNNMNRNWWKWKWWKW[bbbbbobbbbbb[Y[a[[a[a[Y[YYY[Y[YbYVRY[amm[[[[[bmb',
    '[oXW\W\W737K\\KWWKWKWKWbbbbbjmbbbbaa[YY[aY[Y[Y[YYVYYYaYm|yr|vYorY[a[[[[mbXWqrqWWK/&#0\WKWKWWWKWjbabbbjjbbbaY_YYa[R[YY[RYYYYaYaYo|||~|[_vR[a[_b[bbXW\WWWKK3&!&6WKWWKWKW[jb_abbjbbb_[aVYYY_[aYYR[RYRYYYaRb|~~||m_v[Yba[[_bmt\K7WW77/&/16WWKWKWWW_b_b_bbjbcb_[RYY',
    '[R[R[R[RYRVRYYRY_b||||~oRvbRbY[_[botvW.qqK.$#&6KKWWKWW7Wg[b_[cbb_bbRb_[R_[_b_YYYVRYRRYYYYb|~~~~rRpoY[_b[aRrtvvXLWW\W7&(3WKWWWWW[__[_b_bc[_mjRN>66====LRYRVRPQRYY_Y|~|~~vRjtRb[_[b_bptyyoXWKWW73KWWWKWKW_b_bRb_bRbk[N=16414+**6=RaYYTFQRY_Y|~~~~yRayR_[_[_[cmpv',
    'yyytrmry|~WWWWWWWc[Rb_[_bc[N3114411121216>E;?ERRQYYR|~||~|RRyYYYaaabbgjjty|||||q|yWWWWWWRbRb_bRjbR=0110+114141641+*+**>QRYYRootott_Ry_Yaa[__bbjcb_jtrWWWWKWWWWKW_[__Rb_b>61>60*21++1**211++++++6EY_YRRRRR_aRtjRaaa_b_jbbcbjLKqrqLKWWWWWWh\_[_Rj>040640+0+0+*4>',
    '?++1+2++)+0>PY_a____aRptRYaa[_b__bcb[Wq\\\qKWWWWWR[Rc[_bR6411014++0**4N[R4*+12+42+6==RY_YRYa_RbvRa_a__[cb_bgmKWWWWWWWWWWWc_bRbcR>1111+0111+*+161XR2*+++++14>URYY_Y_Y_Y_zRYY_[_a_[cRov\7..qKKW\WW\R_[__b>141021*+00110144>bA2+*+0++0LmV_YRYTY_aRyTY_[_bRb_b_ptv',
    'K7Wq\WWWWW[__bRb>141111+00+0*+0164+?c;+++1++1=[VaYYTY_Y_RzaRY_a__aRb_otxv\W\qW\WqW__[RjR144111++++0+*+*+1=4+R;++*+101LmVbbYRRY_aItjQaY_[_[_Rbjpvyy\W\\W\WXR_RbRR>4411101++*+*+***046++*++*1106Xb[[aYYTY_RptF_aY_Y_[__bjuyyzvr\WWqRRbR_RgR04410+0+++0+**+*+11+2',
    '2*&*11++>m[b[YTRY_RjvIY_Y_[R_a_b_bpx||y\\WWR_[_[RR_6;40+0+0+**2111+*++224A2*)1116[VXPTPFRYRazRYY_Ya_Ya_bc__mxr7\Wq\RYR_RR_RR;400++*++**+644+*+12Ryo4)1646XUUYQPRYY_RyYTYaY_YRaRaba_j[7qr\WX__[RbRRRRc=;10+*+*+01164414=>\mto4;166LXbVVPRRTYRyaF_Y_aaRa__aj_pXK',
    '\WqW_RYR_RRRRKRR>;441++641+164;E>>EN\pR=+)=L>[[RFQRRYFtjF_aYY_Y_aY_bburW77W\YYYR[RRRRR>RbE4441>REE>=44>NUEN[omRE;)1LKL[VRQQRRRotFYY_YaYY_aY_jvvW$.qXRYYRaRRRRP/=>E_mRRmmy|rPNENXRLoyq|[MRN)6K=UYQRTQRYayIRYY_Y_YY__YjuyrKW\X_YRaRRPRRL$/=6RKWrrqmyyyrvv\roW>1>',
    'RR\bNN>+KVA4?ARRYyFQ_YYaa_YaY_bxyyr\\RVYRYRRLP>((16E>61/4?63E>LL6$&6*&##>_mptbX>61))+>66?|_FQa_Ya_Ya_Y_oxxy[\RYYRRVRE($##$(6>?3((====>RE61;;>;*$(01L[XNE4+++211>LyaFRY_Y_a_Ya_acoxx~VRYRVRRR>#$$#$$(0>616E>>(0RR=6??ARA?;??DR0!04;24?44LotpDQ_YY_Ya__aacjtxzRR',
    'VRRVRR3$/660$03/6/(13$#$(=>0$//1;EEDE>0#/1/&1;E?10YbvDQQaYY_YaY_abcbpxVRYRVRN=(6==3$$(/(//(30/$&($0/01(011>?4;6&$66#&NP\tLXY|MFPY_Y_YcaY_cjjbgRYRVRRR//==/$$(/0($60/6>6/(#$0=1;11/0DRE;R6#/6346Ec[PPyRPRTYTYTZa_aYagjcMNRRVRN3=16($$$/$/0((6/(==(#1R+$((&*($6E',
    '=EE6160(#=>MNRyVFQYY_YTY_aa_caacPPRY[RN63/REEDNMRAA6(0($/RR=RD6E?ERDR0$$$03R06=6(/6PRMtmDQYTYYTQY_a_bjcaYRL//6(=RR60(0666($$$3>E>636ED4*&*4?ER;&$##/($$($=>RNMmtDRQYY_YTY_aaajjaYRE6=R>RR>K$$EEEER0$6>A;$$3;+&/=63(&2;>?E;((#####$=LPE_yFQQY_YaQTYacjacjYRPRRE',
    'RR=6>(=R>R?=R10E>E61+/3Kq\WWKK7304;EPRE#  ##3=>RPyRPQTYTaTQTZaapbcRP>NEE_N06//NERAR;M?$0R?407WW\\K7WKKKW76A>?NR3#>(#3>LRRyVRQQYYYYTQY_acjjVN=EERR66=/LRNEEAMDR?E>&36U\\WKWKW\K7KWW>ARNN>>1 $#$L>EybFRYTYTYTQTaaajjR>=>ERU336(=LE?R?REDRR$37>\qW77WWWqK7W7UK30R',
    'RP$ =P$$>E;ttDQQYYY_QTYTacbjRN>?RN6=36(=R36EDMRR9&*KKUWUWKWKKWW7KKKWKK.>R=66=(#$=P=[yARQY_Y_YQTYaacaRP>R=E==63=L30E6RR9*(&67L\U6UWWKWW7KW7WWW770PNL= #($(>ERyMFQQYYTYTYT_ajjRPN>==6>>>(>>636R?&/**77>UWW6LWW7KKKW7W\LK70UR>N/63./$6LyERQR_YaTYTYYTajN>E;>>==//',
    '/=ERRR?&***&=K=W\W6KKKWWWWKWyWK77/EVP>>$#6V3/=y[DPQYY_YTQZTY_j>>=?>6/=77/L>ERR*00***7.>KW\WWK=WWWKWqvWU7731YP66$#(=6/0rbARQQY_aZTTY_Za==>E=6==>=(6EER4&0***%676KUWqUWWWWWqyv\WW7K3&VP>>$ ##$7$WtDFRQTY_YQTQYTa==?A=6633/(3>RD**+**&&077KLUXmqtqrrvrqXWW.K/&EY>',
    '.###$$3/=yAPRQQYYTQTZT_YNE?>63(3=/((ER6******&&7.=LUWXX[mm\\r\X\.77*&=NE(#.#$$$/=yEFFQQ_Y_QQQTY_=6=>61>>63((ED0******&%*.7KLXU\\\\\\\\WW.K*0*/L>##3/#$$.3yRERQQTQYTQMTYcE?6;/>R>=/((R6*+*+**)*&%077KWXU\\m\\q\777***0)EN$ $==$.6/rmDFQRQNQ_QQTQa=6/36>>NL($(E0',
    '*******&)&%*37KWWX\qUW=373%!**0*=NE$ #33#(0roARQQQRYaTQYTaMF/61EERL($$A**+****)*&)&!%/37777=7373&%%&*0+&6N=3 #$.3#0myAFRQTY_YTYTZ_R?EDERELR3$(D*0*+******&&&%%%&/3633(&&%&****0**N>6 ###((0jyARFRQTYaTYQTYAE;RR6RRRL/$E****+***)&*&)*&%&%%&&%!%*)*)*+*10)LV>##',
    '  (#(R|PFQQYQTYYTTYa?RRE>RRRXU/$?+*+**)****)*&&**)&&&%&*)*&****0*0)N>=* $$.3$=|YFFQTTY__ZYTZFRRR=>RRRR/(;+********)*&)*)*&*)*&)*)*))*+**+0*6QE##3./3(6|bDRQTYQaYTTQT?RIEERNR\K6(6+0***)*)**&****&***&****)**)*+00+*LN6#/NE#(=4tvDFQQTQ_YYZTYFIM?RRRULR=(4*0+*+',
    '*****)*&***)**)*)*)**0**))0*3X;>(7>P(.N4XzAFRQYTYaTTYTRRDRRE>NLL6(=+*******)**&************+**+*+*)1\AQP$3=Y3>EAR|FFRQTQ_YTY_ZIRFRRF>N>E3(6+*+**)***********+*+*)0)0***0+0+1XE6N# /V6=P>F|RDQTQTYaYTY_FFRRRRPL66((?&***+***)**************+**+0+00)=V0#>6 #E==',
    'NE?|bDQQRTY_YTYaIRFFRPRX/((6;&*********)****+**+**+**0*000+*0XE#3E( 3=3>ER9ypARQTQYYTYTaIFIRPNb>$/EE4&*+*+*+)*****************+0+00*KP*3EE( 3/$6RRAmzAFQYQTYYTQaRRRRRP6$/R($4+**)****+**)***********0+**0*+*P;$=EN1 ./3/LRD[|DFRQTQY_QTYRIF_>##>U6$#10*****+**',
    '**********+**+**000**6U*.0E>/#(66/6RMR~FFQRYTYYTYYRFRP# L>3$##$***)*)**************0**0+*0+**U;36(=E/#(/6/6PRR|YDRQRQ_QYTYFDI$#NE//(#0=+*+*******)**********+***000&=E(/6=>N=#(/333NRA|jDFQYRQTYYTMRR EE6/36(/D?&+)**)***&************)0+*&=Z0(=>>?E##(3((/RNC',
    'tvDRQTQYTYTYMF?(RL/(6==6R9**+********)****(***)***)*>ZN0(=6=EE$#/3/(=NR?k|<RQQRYTQYYRM$3_RU666=AR?*)*+*****&*&******)*****=UZ?=1/366E>($(=6$(RR?R~FDRQIYQQTYF>$/R>=>=6=D?;*)**+***&***&********))KZ?4#3;=66>00/$3AF63RRDR~VFRQRQ_QTYR==(E6((==?AR1**)***&*)***',
    '***)*)**+))K;*;;6=?E66E6$/6ER>>RRF<|aDQRQQYRQYRD>=6E.$#=D=D+*+*)**)***)*)****+***)3.*?;=/6?>1&E6#66;DRERRF8|tDRQRQRYTYFAEM/N3#$=>;R*&+)**)*)****)**)***)*0=#$//0$61=6#=*#;=AEDEERR8tzAFQFQRQIYFE?RRRR>E;0E4&*)*)***)*&*)**)*)*)*)=>% (/( /0;06?$$1?DERERARC_~D',
    'DRRQTQQQMDE>=RRREE/62**+&*))&)**********&%&L1 #$4E!#6>1$($$6;D>D?ERDDR|FFFQRFQRQF=EEERMD=?;01&**)**)**)*))*)*)*)&%>0##(3??$#140##$04EA?DEDRRDD~aDFFRQRQQDF1=RE>E?0664*+*)))*)***)*)***)*;N1 #(#0/1##$31###&>DA;?DRDDD8|t8FFQFTQRDR?=>N>R1$6//4*+*)))&%)*))*)*+',
    ')*V4#!(# #$&0&#&?#!/#6A?;;?ERRRRjlFFFRFQRQDDD=>=DR4$0>04**++*))&)&)%)&%))=E  # #  ##?*##&(#&1>DRhRhhhhhhD^hQFFFFQQDDR>=>;RC$$&681**)*))%)))&)%%+>6!##       ###6>DRRlhRRhhhghc`^h^]^[[ajulFMRD==>48/$$(;*+2++2+)%%%+)%4L1  0   &01?RR^hihhhhhhhh?Rh^h]]]]J?8Yz',
    'xlieDDME66E6>4$&($$&&24E6;2%1>+1=1%0NRRTfilihihe]heeee]J]]hJ]]]JGJJ<A9?xle]HRDR3(06;6($#&$#$$$####*?NER^Reiihihiheh]]]]]^]h]]J]J]JGJGJJJIGICD8;klC<AFDR;66=;>/$####&&14ARRhfhehehehehe]]]e]]e]J]]J]JJGJJGIJGICGCJC]CDD1_x`eiDFDR6(06;6*6ADRhfhihihe^]e]e]ehe]]',
    ']]^ee^`JhJJCJJCDCC8C8CCJIJJJ]IA?(P~zzzDRDRE((/6?Eh__hccf`ff^h^e]e]h]ee]]JJJh^JJ^DRJDIDDICRCJJhJJhJh]hR?=6LtrvvFFDRR=((16ERR__^h^h^h]eh]e]]e^]]]^]R]^JRJJRIRJhRhhhh^h^^heeeeeeeRR>RXVV[DDARR1$$$(hRhChJRhJ^JJJ^JJRJ]J^JRJJJ^h_hRh^hh`hffffiiifiiiiiilikkkb\[[[[',
    'gfhc__RRRhgCJJJJJJJ]JJJJIJJRJJ^h^h`h_effiffiilillllllllluuxxxxxwtyo\X[[[eeiihihhhfcRhIhJhIhRh^hRh^hhhfhfeififiiiillllllxlxxxxxzxzxxwvooXo~XRVRPY]]^JJDDJJ^_RJJhchR^h_^^h`fffiieiiiilllllxlxxxzxzzzzwrmmm[\XUXPPMV~REPPPYJDDFFR_iilgRhRR``ffffffifiiilllllxxxxx',
    'xxzzzzymrXKKW77L7>NNPNRPRMM~bAPRMPilllxxxzxzxJ_RciiliillllllxlxxxzzzxzzzztrmUW..K737=3NPEEEENRERNF?~o?PMFPlxxz~~~rr\tgllllxlxuuxxxzzzzz~zzvtmmXXUUENL=LLENE>==NE>M>E>EREFM?|x?PMMRzz~yvr\XWWXuxxxxzxzzzzz|vttmm[XVPPNMMMMPEEE66NN>E>/=R=>>AREEEFRE8t~?PMMF');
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
  HasStrip := (Page = P_ING) Or (Page = P_SPAG) Or (Page = P_CHAMP) Or (Page = P_PATE) Or (Page = P_MINE) Or
              (Page = P_MY) Or (Page = P_SHOP) Or (Page = P_CONV) Or (Page = P_TIMER);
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
          If (D = D_SPAG) Or (D = D_CHAMP) Or (D = D_PATE) Then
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
  AddLink('P'#131't'#130' '#133' la viande', A_NAV + P_PATE * 1000);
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
  Else If K = 23 Then ShopName := 'P'#131't'#130' '#133' la viande'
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
  { sauces et pate a la viande : lignes d'ingredients (avec la quantite) }
  For K := 21 To 23 Do
    If ShopSel[K] <> 0 Then
    Begin
      If K = 21 Then J := D_SPAG Else If K = 22 Then J := D_CHAMP Else J := D_PATE;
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
  For K := 21 To 23 Do AddLine(K_CHECK, X0 + 16, CLR_BLACK, A_SHOP + K, 0, 0, ShopName(K));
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
  AddLink('P'#131't'#130' '#133' la viande : 45 min', A_TIMER + 45);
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
    P_PATE : Begin PTitle := 'P'#131't'#130' '#133' la viande'; PSub := 'Repas'; End;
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
    P_PATE : BuildDoc(D_PATE);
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
    P_HOME, P_MEALS, P_SPAG, P_CHAMP, P_PATE : PageSec := 0;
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
            AddRow(1, S, P_PATE, 0, 'P'#131't'#130' '#133' la viande');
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
    P_SPAG, P_CHAMP, P_PATE, P_MY :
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
    P_SPAG, P_CHAMP, P_PATE, P_MY : S := 'Quantit'#130's ' + MultName(Mult);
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
  If Cur = P_PATE Then Dummy := WinSendMsg(MenuHw, MM_SETITEMATTR, (CM_PAGE + P_PATE) Or (1 Shl 16), MIA_CHECKED Or (MIA_CHECKED Shl 16))
  Else Dummy := WinSendMsg(MenuHw, MM_SETITEMATTR, (CM_PAGE + P_PATE) Or (1 Shl 16), MIA_CHECKED);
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
  If (Page = P_SPAG) Or (Page = P_CHAMP) Or (Page = P_PATE) Or (Page = P_MY) Then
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
  If ((Id >= CM_PAGE) And (Id < CM_PAGE + NPAGEMENU)) Or (Id = CM_PAGE + P_PATE) Then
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
  If HasStrip And ((Page = P_SPAG) Or (Page = P_CHAMP) Or (Page = P_PATE) Or (Page = P_MY)) And (Yt >= StripYt + 4) And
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
  MAdd(MIS_TEXT, CM_PAGE + P_PATE, 'P'#131't'#130' '#133' la ~viande');
  MAdd(MIS_TEXT, CM_PAGE + P_ING, '~Ingr'#130'dients');
  MAdd(MIS_TEXT, CM_PAGE + P_ANNEX, 'A~nnexe');
  MAdd(MIS_TEXT, CM_PAGE + P_MINE, '~Mes recettes');
  MAdd(MIS_SEPARATOR, 0, '');
  MAdd(MIS_TEXT, CM_BACK, 'Page ~pr'#130'c'#130'dente' + Chr(9) + 'Ret. arr.');
  MAdd(MIS_TEXT, CM_OPENALL, '~Tout d'#130'plier');
  MAdd(MIS_TEXT, CM_CLOSEALL, 'Tout ~replier');
  MSubEnd(H1, 12);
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
      If (D < NPAGEMENU) Or (D = P_PATE) Then StartPage := D;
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
