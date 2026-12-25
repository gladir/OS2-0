{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: WORKSHOP - Atelier de ressources OS2-Zero : editeur de
                ressources Windows (scripts .RC, binaires .RES 16 et 32
                bits) avec import des ressources Macintosh et des fichiers
                GEM/Atari ST (.RSC) et export en script de ressources
                d'OS/2, dans une fenetre de Presentation Manager a l'allure
                d'OS/2 Warp 3 (dossier Developer Kit du bureau). Porte de
                WORKSHOP.PAS du depot DEV-COOLS (clone de Resource
                Workshop, Turbo Pascal 7 / Free Pascal, mode graphique VGA
                et souris INT 33h), adapte a Presentation Manager et
                complete.
}

{ Atelier de ressources OS2-Zero
  ==============================

  Syntaxe : WORKSHOP [fichier] [/TEST]

    fichier   projet a ouvrir : script .RC (ou .DLG), binaire .RES (16 ou
              32 bits, reconnu a son en-tete), image .ICO, .CUR, .ANI ou
              .BMP (projet d'une seule ressource), fichier GEM .RSC ou
              ressources Macintosh (fourche de ressources brute .RSRC,
              AppleDouble ou MacBinary) ; sans fichier, le programme se
              place dans C:\WORKSHOP (exemples) et ouvre un projet vide
    /TEST     essais du moteur sur le port serie COM1, sans fenetre :
              lecture et ecriture aller-retour des .RC et des .RES (16 et
              32 bits) pour chaque type de ressource, import Macintosh et
              GEM, editions simulees (pixels, controles, menus, chaines,
              accelerateurs, version, annulation) ; la derniere ligne donne
              "N reussis, M echoues". Compile par Free Pascal
              (fpc -Mtp WORKSHOP.PAS), le meme moteur s'essaie sous Linux
              (sortie a l'ecran).

  Origine
  -------
  DEV-COOLS/WORKSHOP.PAS (meme auteur) est une charpente en mode
  graphique VGA : fenetres, menus et souris dessines a la main, lecture
  partielle des .RC et des .RES 32 bits (dialogues, menus, chaines),
  ecriture d'un .RC vide, import GEM des formulaires, editeurs reduits a
  quelques boutons. Ses 25 points (TODO 01 a TODO 25) sont repris ici et
  termines : les points 01 a 04 (mode graphique, souris, fenetres et
  menus dessines) sont remplaces par Presentation Manager (cadre,
  barre de titre, menus deroulants d'OS/2 avec mnemoniques ~ et
  raccourcis, boites de dialogue grises, souris de PM) ; les points 05 a
  25 sont faits en entier (voir plus bas).

  Fenetre (16 couleurs, tient dans 640 x 480)
  -------------------------------------------
  - A gauche, l'explorateur du projet (TODO 22) : arbre des types de
    ressources (Dialogues, Menus, Tables de chaines, Accelerateurs,
    Version, Bitmaps, Icones, Curseurs, Curseurs animes, Donnees, types
    definis par l'utilisateur...) avec le nombre de ressources et une
    petite icone par ressource ; une branche s'ouvre et se ferme par un
    clic sur [+]/[-], par Entree ou par les fleches gauche et droite
    (Options -> Deplier / Replier l'arbre) ; menu contextuel (bouton 2 :
    proprietes, exporter, dupliquer, copier, coller, supprimer, monter,
    descendre, nouvelle ressource) ; une ressource glissee a la souris
    change de place dans le projet (Ctrl+Haut / Ctrl+Bas au clavier).
  - A droite, l'editeur de la ressource choisie, propre a son type,
    avec sa barre de titre (type, nom, langue) ; le menu Fenetre garde
    les huit derniers editeurs ouverts (Ctrl+F6 : suivant).
  - En bas, la ligne d'etat (position, taille, outil, resultat de la
    derniere commande).

  Editeurs
  --------
  - Bitmaps, icones et curseurs (TODO 11, 12, 13) : dix outils (crayon,
    ligne, rectangle, rectangle plein, ellipse, ellipse pleine,
    remplissage, pipette, gomme, point chaud des curseurs), loupe
    automatique (jusqu'a 16 fois) ou choisie par + et -, grille,
    apercu en taille reelle, palette de l'image (double-clic : changer
    une couleur, en RRGGBB), couleurs du bouton 1 et du bouton 2,
    couleur transparente (T) et inverse (I) des icones et curseurs ;
    1, 4, 8, 24 et 32 bits par point. Icones et curseurs : plusieurs
    images par groupe (onglets ; Image -> Nouvelle image / Supprimer
    l'image), masque de transparence (AND). Curseurs : point chaud ;
    curseurs animes (.ANI) : images successives, cadence, apercu anime
    (Options -> Animation des curseurs). Image -> Taille, Nombre de
    couleurs, Retourner, Rotation de 90 degres, Inverser, Effacer.
  - Dialogues (TODO 14, 15, 24) : editeur visuel (une unite de dialogue
    = 2 points ; un dialogue trop grand pour l'editeur est montre a
    l'echelle 1 avec un texte de 4 x 8 points), boite a outils de 13
    boutons (choix, bouton, bouton par defaut, case a cocher, bouton
    radio, groupe, texte, zone de saisie, liste, liste deroulante, barre
    de defilement, icone, controle personnalise) : on choisit l'outil
    puis on clique dans le dialogue ; glisser pour deplacer, poignees de
    redimensionnement (aussi pour le dialogue lui-meme), selection
    multiple (Maj+clic, rectangle elastique), fleches du clavier,
    grille d'alignement reglable avec magnetisme, alignement (gauche,
    droite, haut, bas, centrer, meme largeur, meme hauteur), ordre de
    tabulation (le montrer, avancer ou reculer un controle), proprietes
    du controle (texte, identificateur, classe, position, taille, style
    en hexadecimal et par cases, noms des styles) et du dialogue (titre,
    position, police, menu, classe, styles, DIALOGEX). Essayer (Ctrl+T) :
    une vraie fenetre de PM est construite avec des controles de PM
    (boutons, cases, champs, listes, listes deroulantes, barres de
    defilement) pour essayer le dialogue.
  - Menus (TODO 16, 24) : liste des articles (POPUP, MENUITEM,
    SEPARATOR) avec leur niveau, proprietes (texte avec &, raccourci
    apres \t, identificateur, GRAYED, INACTIVE, CHECKED, MENUBREAK,
    MENUBARBREAK, HELP), insertion, suppression, deplacement, niveau
    (Ctrl+Gauche / Ctrl+Droite), tri ; apercu de la barre de menus et
    d'un menu deroulant ; Essayer : une fenetre de PM recoit le vrai
    menu et dit quelle commande a ete choisie.
  - Tables de chaines (TODO 17) : liste identificateur / texte (\n, \t,
    \xHH), ajout, modification, suppression ; une table par langue
    (les paquets de 16 chaines du .RES sont regroupes).
  - Accelerateurs (TODO 18) : liste touche / commande / type, VIRTKEY ou
    ASCII, ALT, CONTROL, SHIFT, NOINVERT ; touches en double et
    commandes absentes signalees par Ressource -> Verifier le projet.
  - Donnees (RCDATA, types definis par l'utilisateur, MESSAGETABLE,
    FONT, HTML, manifeste... ; TODO 19) : vue hexadecimale (position,
    octets et caracteres cote a cote), ligne de 16 octets modifiee,
    inseree ou supprimee.
  - Version (TODO 20) : FILEVERSION, PRODUCTVERSION, FILEFLAGSMASK,
    FILEFLAGS, FILEOS, FILETYPE, FILESUBTYPE, blocs StringFileInfo
    (CompanyName, FileDescription, FileVersion, InternalName,
    LegalCopyright, OriginalFilename, ProductName, ProductVersion et
    toute autre cle) et VarFileInfo (Translation).
  - Langues (TODO 21) : Ressource -> Proprietes, liste de 30 langues
    (identificateur primaire et secondaire) ; LANGUAGE dans le .RC.
  - Identificateurs (Ctrl+I) : les #define du script et des en-tetes .H
    inclus, ajout, modification, suppression, references (ou chaque
    symbole sert) ; l'en-tete est reecrit a l'enregistrement. Un
    identificateur nouveau tape dans une boite de proprietes est cree.
  - Rechercher (Ctrl+F) : texte, nom ou numero dans tout le projet
    (titres, controles, articles de menu, chaines...) ; les endroits
    trouves sont listes et l'editeur s'ouvre sur celui que l'on choisit.

  Fichiers (TODO 05 a 10, 25)
  ---------------------------
  - .RC : preprocesseur (#include d'un .H, #define, #undef, #ifdef,
    #ifndef, #if, #elif, #else, #endif, #pragma code_page), expressions
    (| + - * / & ~ NOT, parentheses), commentaires // et /* */, BEGIN/END
    ou accolades, options de memoire, LANGUAGE, DIALOG et DIALOGEX (STYLE,
    EXSTYLE, CAPTION, FONT, MENU, CLASS ; tous les controles et
    CONTROL), MENU et MENUEX, STRINGTABLE, ACCELERATORS, VERSIONINFO,
    RCDATA et types definis par l'utilisateur (donnees en ligne ou
    fichier), ICON, CURSOR, BITMAP, ANICURSOR, ANIICON, FONT,
    MESSAGETABLE, HTML, DLGINCLUDE (fichiers lus a cote du script).
    Ecriture : script indente, styles par leur nom (seule la difference
    avec le style par defaut du mot cle), identificateurs par leur nom,
    fichiers .ICO, .CUR, .ANI et .BMP ecrits a cote du script. Le texte
    est en page de codes 1252 (#pragma code_page) converti en 850.
  - .RES 16 bits (Windows 3.x) et 32 bits (Win32, en-tete nul de 32
    octets) : lecture (format reconnu) et ecriture de tous les types
    (dialogues et controles, menus, paquets de 16 chaines, accelerateurs,
    VS_VERSION_INFO, groupes d'icones et de curseurs avec leurs images
    RT_ICON / RT_CURSOR, DIB, donnees brutes), alignements et tailles.
    Projet -> Compiler ecrit le .RES (16 ou 32 bits) a cote du script.
  - Import Macintosh (TODO 09) : fourche de ressources (brute,
    AppleDouble, MacBinary), carte des ressources, ICON, ICN#, icl4,
    icl8, ics#, ics4, ics8, CURS, PICT (bitmaps 1 a 8 bits compactes
    PackBits et 32 bits), MENU, DLOG + DITL, STR , STR#, vers, texte
    MacRoman converti.
  - Import GEM (TODO 10) : en-tete RSC, arbres d'OBJECT, TEDINFO,
    ICONBLK, BITBLK, chaines et images libres ; formulaires en
    dialogues, barre de menus (G_TITLE) en menu, icones, images et
    chaines (alertes) converties.
  - Export en script de ressources d'OS/2 (DLGTEMPLATE, MENU,
    STRINGTABLE, ACCELTABLE, POINTER, ICON, BITMAP ; coordonnees
    retournees de bas en haut).
  - Projet : nouveau (vide ou modele d'application), ouvrir,
    enregistrer, enregistrer sous (.RC ou .RES 16 ou 32 bits), importer
    (les ressources d'un autre fichier s'ajoutent au projet), ajouter,
    dupliquer et supprimer des ressources, exporter une ressource
    (.ICO, .CUR, .ANI, .BMP, .RC, .HTM ou .BIN), verifier la coherence
    (identificateurs en double, controles hors du dialogue, icones et
    menus absents, accelerateurs et chaines en double...), quatre
    fichiers recents et options dans WORKSHOP.INI.
  - Presse-papiers (TODO 23) : ressources entieres et controles
    (presse-papiers interne de l'atelier ; le script .RC de la ressource
    copiee va aussi dans le presse-papiers de PM, en texte), images
    entieres, articles de menu, chaines et accelerateurs. Annuler et
    Retablir (32 niveaux, une copie de la ressource par modification).

  Limites : 400 ressources, 120 controles par dialogue, 250 articles par
  menu, 1000 chaines par table, 150 accelerateurs, 16 images par icone,
  images jusqu'a 256 x 256 (les icones compressees en PNG sont gardees
  telles quelles mais ne se modifient pas), 1200 identificateurs.

  Pas de bureau fige : PM n'est pas preempte ; les lectures et les
  ecritures sont faites en memoire d'un seul bloc et durent peu.
}

Program Workshop;

{$R-,S-,I-}

{ ==================================================================== }
{ Constantes du moteur                                                  }
{ ==================================================================== }

Const
  AppName = 'Atelier de ressources';
  MaxRes = 400; MaxCtl = 120; MaxMI = 250; MaxStr = 1000; MaxAcc = 150; MaxImg = 16; MaxSym = 1200;
  MaxVB = 4; MaxVK = 24; MaxTr = 8; MaxInc = 16; MaxUndo = 32;

  RT_CURSOR = 1; RT_BITMAP = 2; RT_ICON = 3; RT_MENU = 4; RT_DIALOG = 5; RT_STRING = 6; RT_FONTDIR = 7;
  RT_FONT = 8; RT_ACCELERATOR = 9; RT_RCDATA = 10; RT_MESSAGETABLE = 11; RT_GROUP_CURSOR = 12;
  RT_GROUP_ICON = 14; RT_VERSION = 16; RT_DLGINCLUDE = 17; RT_PLUGPLAY = 19; RT_VXD = 20;
  RT_ANICURSOR = 21; RT_ANIICON = 22; RT_HTML = 23; RT_MANIFEST = 24;
  RT_IDENT = 9999;   { pseudo-type : identificateurs (explorateur) }

  MF_GRAYED = 1; MF_DISABLED = 2; MF_BITMAP = 4; MF_CHECKED = 8; MF_POPUP = $10; MF_MENUBARBREAK = $20;
  MF_MENUBREAK = $40; MF_END = $80; MF_SEP = $800; MF_HELP = $4000;
  FVIRTKEY = 1; FNOINVERT = 2; FSHIFT = 4; FCONTROL = 8; FALT = $10;
  DefMem = $1030;
  IconMem = $1010;

  { styles de Windows (prefixe WW_ : les WS_ sont ceux de PM) }
  WW_POPUP = $80000000; WW_CHILD = $40000000; WW_VISIBLE = $10000000; WW_DISABLED = $08000000;
  WW_CAPTION = $00C00000; WW_BORDER = $00800000; WW_DLGFRAME = $00400000; WW_VSCROLL = $00200000;
  WW_HSCROLL = $00100000; WW_SYSMENU = $00080000; WW_THICKFRAME = $00040000; WW_GROUP = $00020000;
  WW_TABSTOP = $00010000;
  DS_SETFONT = $40; DS_MODALFRAME = $80; DS_CENTER = $800;
  BS_DEFPUSHBUTTON = 1; BS_CHECKBOX = 2; BS_AUTOCHECKBOX = 3; BS_RADIOBUTTON = 4; BS_3STATE = 5;
  BS_AUTO3STATE = 6; BS_GROUPBOX = 7; BS_AUTORADIOBUTTON = 9;
  WES_MULTILINE = 4; WES_AUTOHSCROLL = $80; WES_READONLY = $800;
  WSS_CENTER = 1; WSS_RIGHT = 2; WSS_ICON = 3; WSS_BLACKRECT = 4; WSS_GRAYRECT = 5; WSS_BLACKFRAME = 7;
  WSS_GRAYFRAME = 8; WSS_ETCHEDFRAME = $12; WSS_BITMAP = $E;
  LBS_NOTIFY = 1; LBS_SORT = 2;
  CBS_SIMPLE = 1; CBS_DROPDOWN = 2; CBS_DROPDOWNLIST = 3;
  WSBS_VERT = 1;
  { classes predefinies }
  CL_BUTTON = $80; CL_EDIT = $81; CL_STATIC = $82; CL_LISTBOX = $83; CL_SCROLLBAR = $84; CL_COMBOBOX = $85;

  { tables de conversion de pages de codes (vers Unicode) }
  Cp850U : Array[128..255] Of Word = (
    $00C7, $00FC, $00E9, $00E2, $00E4, $00E0, $00E5, $00E7, $00EA, $00EB, $00E8, $00EF,
    $00EE, $00EC, $00C4, $00C5, $00C9, $00E6, $00C6, $00F4, $00F6, $00F2, $00FB, $00F9,
    $00FF, $00D6, $00DC, $00F8, $00A3, $00D8, $00D7, $0192, $00E1, $00ED, $00F3, $00FA,
    $00F1, $00D1, $00AA, $00BA, $00BF, $00AE, $00AC, $00BD, $00BC, $00A1, $00AB, $00BB,
    $2591, $2592, $2593, $2502, $2524, $00C1, $00C2, $00C0, $00A9, $2563, $2551, $2557,
    $255D, $00A2, $00A5, $2510, $2514, $2534, $252C, $251C, $2500, $253C, $00E3, $00C3,
    $255A, $2554, $2569, $2566, $2560, $2550, $256C, $00A4, $00F0, $00D0, $00CA, $00CB,
    $00C8, $0131, $00CD, $00CE, $00CF, $2518, $250C, $2588, $2584, $00A6, $00CC, $2580,
    $00D3, $00DF, $00D4, $00D2, $00F5, $00D5, $00B5, $00FE, $00DE, $00DA, $00DB, $00D9,
    $00FD, $00DD, $00AF, $00B4, $00AD, $00B1, $2017, $00BE, $00B6, $00A7, $00F7, $00B8,
    $00B0, $00A8, $00B7, $00B9, $00B3, $00B2, $25A0, $00A0);
  Cp1252U : Array[128..159] Of Word = (
    $20AC, $FFFD, $201A, $0192, $201E, $2026, $2020, $2021, $02C6, $2030, $0160, $2039,
    $0152, $FFFD, $017D, $FFFD, $FFFD, $2018, $2019, $201C, $201D, $2022, $2013, $2014,
    $02DC, $2122, $0161, $203A, $0153, $FFFD, $017E, $0178);
  MacRomU : Array[128..255] Of Word = (
    $00C4, $00C5, $00C7, $00C9, $00D1, $00D6, $00DC, $00E1, $00E0, $00E2, $00E4, $00E3,
    $00E5, $00E7, $00E9, $00E8, $00EA, $00EB, $00ED, $00EC, $00EE, $00EF, $00F1, $00F3,
    $00F2, $00F4, $00F6, $00F5, $00FA, $00F9, $00FB, $00FC, $2020, $00B0, $00A2, $00A3,
    $00A7, $2022, $00B6, $00DF, $00AE, $00A9, $2122, $00B4, $00A8, $2260, $00C6, $00D8,
    $221E, $00B1, $2264, $2265, $00A5, $00B5, $2202, $2211, $220F, $03C0, $222B, $00AA,
    $00BA, $03A9, $00E6, $00F8, $00BF, $00A1, $00AC, $221A, $0192, $2248, $2206, $00AB,
    $00BB, $2026, $00A0, $00C0, $00C3, $00D5, $0152, $0153, $2013, $2014, $201C, $201D,
    $2018, $2019, $00F7, $25CA, $00FF, $0178, $2044, $20AC, $2039, $203A, $FB01, $FB02,
    $2021, $00B7, $201A, $201E, $2030, $00C2, $00CA, $00C1, $00CB, $00C8, $00CD, $00CE,
    $00CF, $00CC, $00D3, $00D4, $F8FF, $00D2, $00DA, $00DB, $00D9, $0131, $02C6, $02DC,
    $00AF, $02D8, $02D9, $02DA, $00B8, $02DD, $02DB, $02C7);

  { palette de 16 couleurs (VGA, ordre de Windows) }
  Vga16 : Array[0..15] Of LongInt = ($000000, $800000, $008000, $808000, $000080, $800080, $008080, $C0C0C0,
    $808080, $FF0000, $00FF00, $FFFF00, $0000FF, $FF00FF, $00FFFF, $FFFFFF);
  { palette de 16 couleurs du Macintosh (clut 4) }
  Mac16 : Array[0..15] Of LongInt = ($FFFFFF, $FCF305, $FF6402, $DD0806, $F20884, $4600A5, $0000D4, $02ABEA,
    $1FB714, $006411, $562C05, $90713A, $C0C0C0, $808080, $404040, $000000);

Type
  TBytes = Array[0..$3FFFFFF] Of Byte;
  PBytes = ^TBytes;
  TLongs = Array[0..$FFFFFF] Of LongInt;
  PLongs = ^TLongs;

  { une image (bitmap, ou une des images d'une icone ou d'un curseur) ;
    Pix : index de palette (Bpp <= 8) ou couleur $RRGGBB (Bpp 24, 32 :
    $AARRGGBB) ; Msk : 1 = transparent (masque AND) }
  TImage = Record
    W, H, Bpp, HotX, HotY, NPal, ResId, Mem : LongInt;
    DibHs, DibCu, DibCi, DibXp, DibYp, DibSz : LongInt;   { champs du DIB lu (relecture fidele) }
    Pal : Array[0..255] Of LongInt;
    Pix : PLongs;
    Msk : PBytes;
    Raw : PBytes;        { image non decodee (PNG) gardee telle quelle }
    RawLen : LongInt;
  End;
  { groupe d'images : Kind 1 bitmap, 2 icone, 3 curseur, 4 curseur anime }
  TImgGrp = Record
    Kind, N, Rate : LongInt;
    Im : Array[1..MaxImg] Of TImage;
  End;
  PImgGrp = ^TImgGrp;

  TCtl = Record
    Cls : LongInt;             { $80..$85 ou 0 (classe nommee ClsName) }
    ClsName : String[31];
    Text : String[127];        { texte ; si TextOrd >= 0 : nom du symbole }
    TextOrd : LongInt;         { ordinal du texte (ICON 100...) ou -1 }
    Id : LongInt;
    IdName : String[31];
    X, Y, W, H, Style, ExStyle, HelpId : LongInt;
  End;
  TDialog = Record
    Ex : Boolean;
    X, Y, W, H, Style, ExStyle, HelpId : LongInt;
    Caption : String[127];
    FontName : String[31];
    FontSize, Weight, Italic, Charset : LongInt;
    MenuName, ClassName : String[31];
    MenuOrd : LongInt;         { menu par ordinal (-1 : par nom ou aucun) }
    N : LongInt;
    C : Array[1..MaxCtl] Of TCtl;
  End;
  PDialog = ^TDialog;

  TMItem = Record
    Level, Flags, Id : LongInt;
    IdName : String[31];
    Text : String[79];
  End;
  TMenu = Record
    N : LongInt;
    M : Array[1..MaxMI] Of TMItem;
  End;
  PMenu = ^TMenu;

  TStrEnt = Record
    Id : LongInt;
    IdName : String[31];
    Text : String;
  End;
  PStrEnt = ^TStrEnt;
  TStrTab = Record
    N : LongInt;
    E : Array[1..MaxStr] Of PStrEnt;
  End;
  PStrTab = ^TStrTab;

  TAcc = Record
    Key, Flags, Id : LongInt;
    IdName : String[31];
  End;
  TAccTab = Record
    N : LongInt;
    A : Array[1..MaxAcc] Of TAcc;
  End;
  PAccTab = ^TAccTab;

  TVBlock = Record
    Lang : String[8];
    NV : LongInt;
    Key : Array[1..MaxVK] Of String[39];
    Val : Array[1..MaxVK] Of String[127];
  End;
  TVer = Record
    FV, PV : Array[0..3] Of LongInt;
    Mask, Flags, OS, FType, SubType : LongInt;
    NB : LongInt;
    B : Array[1..MaxVB] Of TVBlock;
    NTr : LongInt;
    Tr : Array[1..MaxTr] Of LongInt;    { langue Shl 16 + page de codes }
  End;
  PVer = ^TVer;

  TRes = Record
    RType : LongInt;           { RT_* ou 0 (type nomme TName) }
    TName : String[31];
    Id : LongInt;              { -1 : nom en chaine (Name) }
    Name : String[63];         { nom en chaine, ou symbole de l'identificateur }
    Lang, Mem : LongInt;
    FileRef : String[79];      { fichier externe du script }
    Dlg : PDialog;
    Mnu : PMenu;
    Str : PStrTab;
    Acc : PAccTab;
    Ver : PVer;
    Img : PImgGrp;
    Raw : PBytes;
    RawLen : LongInt;
  End;
  PRes = ^TRes;

  { tampon d'ecriture qui grandit }
  TBuf = Record
    P : PBytes;
    N, Cap : LongInt;
  End;

Var
  Res : Array[1..MaxRes] Of PRes;
  NRes : LongInt;
  { identificateurs (#define) : Src 0 = script, 1 = en-tete, 2 = predefini }
  SymName : Array[1..MaxSym] Of String[39];
  SymVal : Array[1..MaxSym] Of LongInt;
  SymSrc : Array[1..MaxSym] Of Byte;
  NSym : LongInt;
  IncLine : Array[1..MaxInc] Of String[79];
  NInc : LongInt;
  HdrName : String;            { en-tete .H ecrit avec le script (premier #include "x.h") }
  HdrDirty : Boolean;
  ProjName : String;           { chemin du projet (vide : sans nom) }
  ProjDir : String;            { repertoire du projet (avec \ final) }
  Modified : Boolean;
  RcCodePage : LongInt;        { page de codes des scripts : 1252 ou 850 }
  ErrMsg : String;             { derniere erreur de lecture }
  ErrLine : LongInt;
  WarnN : LongInt;
  Dummy : LongInt;
  LastFmt : LongInt;           { format du dernier .RES lu : 16 ou 32 }

{ ==================================================================== }
{ Utilitaires                                                           }
{ ==================================================================== }

Function MaxI(A, B : LongInt) : LongInt;
Begin
  If A > B Then MaxI := A Else MaxI := B;
End;

Function MinI(A, B : LongInt) : LongInt;
Begin
  If A < B Then MinI := A Else MinI := B;
End;

Function IStr(V : LongInt) : String;
Var S : String;
Begin
  Str(V, S);
  IStr := S;
End;

Const
  HexD : String[16] = '0123456789ABCDEF';

Function HexL(V, N : LongInt) : String;
Var S : String; K : LongInt;
Begin
  S := '';
  For K := 1 To N Do
  Begin
    S := HexD[(V And 15) + 1] + S;
    V := V Shr 4;
  End;
  HexL := S;
End;

{ 0x... le plus court }
Function Hex0x(V : LongInt) : String;
Var N : LongInt;
Begin
  N := 8;
  While (N > 1) And (((V Shr ((N - 1) * 4)) And 15) = 0) Do Dec(N);
  Hex0x := '0x' + HexL(V, N);
End;

Function UpStr(S : String) : String;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do S[K] := UpCase(S[K]);
  UpStr := S;
End;

Function Trim(S : String) : String;
Begin
  While (S <> '') And ((S[1] = ' ') Or (S[1] = #9)) Do Delete(S, 1, 1);
  While (S <> '') And ((S[Length(S)] = ' ') Or (S[Length(S)] = #9)) Do Delete(S, Length(S), 1);
  Trim := S;
End;

Function PadR(S : String; N : LongInt) : String;
Begin
  While Length(S) < N Do S := S + ' ';
  PadR := Copy(S, 1, N);
End;

Function NameOnly(S : String) : String;
Var K : LongInt;
Begin
  K := Length(S);
  While (K > 0) And (S[K] <> '\') And (S[K] <> ':') And (S[K] <> '/') Do Dec(K);
  NameOnly := Copy(S, K + 1, 255);
End;

Function DirOf(S : String) : String;
Var K : LongInt;
Begin
  K := Length(S);
  While (K > 0) And (S[K] <> '\') And (S[K] <> ':') And (S[K] <> '/') Do Dec(K);
  DirOf := Copy(S, 1, K);
End;

Function ExtOf(S : String) : String;
Var K : LongInt;
Begin
  S := NameOnly(S);
  K := Length(S);
  While (K > 0) And (S[K] <> '.') Do Dec(K);
  If K = 0 Then ExtOf := '' Else ExtOf := UpStr(Copy(S, K, 255));
End;

Function ChangeExt(S, E : String) : String;
Var K : LongInt;
Begin
  K := Length(S);
  While (K > 0) And (S[K] <> '.') And (S[K] <> '\') And (S[K] <> '/') Do Dec(K);
  If (K > 0) And (S[K] = '.') Then S := Copy(S, 1, K - 1);
  ChangeExt := S + E;
End;

{ valeur d'un nombre : decimal, 0x hexadecimal, suffixes L et U ignores }
Function NumVal(S : String; Var V : LongInt) : Boolean;
Var K, D : LongInt; Neg, Hex : Boolean;
Begin
  NumVal := False;
  V := 0;
  S := Trim(S);
  Neg := False;
  If (S <> '') And (S[1] = '-') Then
  Begin
    Neg := True;
    Delete(S, 1, 1);
  End;
  While (S <> '') And (UpCase(S[Length(S)]) In ['L', 'U']) Do Delete(S, Length(S), 1);
  If S = '' Then Exit;
  Hex := False;
  If (Length(S) > 2) And (S[1] = '0') And (UpCase(S[2]) = 'X') Then
  Begin
    Hex := True;
    Delete(S, 1, 2);
  End
  Else If (S[1] = '$') And (Length(S) > 1) Then
  Begin
    Hex := True;
    Delete(S, 1, 1);
  End
  Else If (Length(S) > 1) And (UpCase(S[Length(S)]) = 'H') And (S[1] In ['0'..'9']) Then
  Begin
    Hex := True;
    Delete(S, Length(S), 1);
  End;
  For K := 1 To Length(S) Do
  Begin
    If Hex Then
    Begin
      If S[K] In ['0'..'9'] Then D := Ord(S[K]) - 48
      Else If UpCase(S[K]) In ['A'..'F'] Then D := Ord(UpCase(S[K])) - 55
      Else Exit;
      V := (V Shl 4) Or D;
    End
    Else
    Begin
      If Not (S[K] In ['0'..'9']) Then Exit;
      V := V * 10 + Ord(S[K]) - 48;
    End;
  End;
  If Neg Then V := -V;
  NumVal := True;
End;

Function W16(V : LongInt) : LongInt;
Begin
  W16 := V And $FFFF;
End;

{ mot signe }
Function S16(V : LongInt) : LongInt;
Begin
  V := V And $FFFF;
  If V >= $8000 Then V := V - $10000;
  S16 := V;
End;

{ --- pages de codes : le texte en memoire est en page 850 --- }

Function OemToUni(C : LongInt) : LongInt;
Begin
  C := C And 255;
  If C < 128 Then OemToUni := C Else OemToUni := Cp850U[C];
End;

Function UniToOem(U : LongInt) : Char;
Var K : LongInt;
Begin
  If U < 128 Then
  Begin
    UniToOem := Chr(U);
    Exit;
  End;
  For K := 128 To 255 Do
    If Cp850U[K] = U Then
    Begin
      UniToOem := Chr(K);
      Exit;
    End;
  UniToOem := '?';
End;

Function AnsiToUni(C : LongInt) : LongInt;
Begin
  C := C And 255;
  If (C >= 128) And (C <= 159) Then AnsiToUni := Cp1252U[C] Else AnsiToUni := C;
End;

Function UniToAnsi(U : LongInt) : Char;
Var K : LongInt;
Begin
  If (U < 128) Or ((U >= 160) And (U <= 255)) Then
  Begin
    UniToAnsi := Chr(U);
    Exit;
  End;
  For K := 128 To 159 Do
    If Cp1252U[K] = U Then
    Begin
      UniToAnsi := Chr(K);
      Exit;
    End;
  UniToAnsi := '?';
End;

{ chaine 850 <-> 1252 (scripts et .RES 16 bits) }
Function OemToAnsiS(S : String) : String;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do
    If Ord(S[K]) >= 128 Then S[K] := UniToAnsi(OemToUni(Ord(S[K])));
  OemToAnsiS := S;
End;

Function AnsiToOemS(S : String) : String;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do
    If Ord(S[K]) >= 128 Then S[K] := UniToOem(AnsiToUni(Ord(S[K])));
  AnsiToOemS := S;
End;

Function MacToOemS(S : String) : String;
Var K : LongInt; R : String;
Begin
  R := '';
  For K := 1 To Length(S) Do
    If S[K] = #201 Then R := R + '...'           { points de suspension }
    Else If Ord(S[K]) >= 128 Then R := R + UniToOem(MacRomU[Ord(S[K])])
    Else If (S[K] = #13) Then R := R + #10
    Else R := R + S[K];
  MacToOemS := R;
End;

{ jeu de caracteres de l'Atari ST (proche de la page 437) }
Function AtariToOemS(S : String) : String;
Var K, C : LongInt;
Begin
  For K := 1 To Length(S) Do
  Begin
    C := Ord(S[K]);
    If (C >= 128) And (C <= 154) Then { C cedille .. U trema : identiques en 850 }
    Else If C = 158 Then S[K] := #225   { sz }
    Else If (C >= 160) And (C <= 167) Then { a' i' o' u' n~ N~ a_ o_ identiques }
    Else If C = 168 Then S[K] := #168
    Else If C = 176 Then S[K] := #198   { a~ }
    Else If C = 177 Then S[K] := #228   { o~ }
    Else If C = 178 Then S[K] := #157   { O/ }
    Else If C = 179 Then S[K] := #155   { o/ }
    Else If C = 182 Then S[K] := #183   { A` }
    Else If C = 183 Then S[K] := #199   { A~ }
    Else If C = 184 Then S[K] := #229   { O~ }
    Else If C = 189 Then S[K] := #184   { (c) }
    Else If C = 190 Then S[K] := #169   { (r) }
    Else If C >= 128 Then S[K] := '?';
  End;
  AtariToOemS := S;
End;

{ ==================================================================== }
{ Journal des essais (COM1 sous OS2-Zero, ecran sous Linux)             }
{ ==================================================================== }

Var
  TNum, TOk : LongInt;

Procedure Log(S : String);
{$IFDEF OS2PC}
Var I, C : LongInt;
{$ENDIF}
Begin
{$IFDEF OS2PC}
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
{$ELSE}
  WriteLn(S);
{$ENDIF}
End;

Procedure Check(Const Nm : String; Ok : Boolean; Const Info : String);
Begin
  Inc(TNum);
  If Ok Then
  Begin
    Inc(TOk);
    Log('  ok     ' + Nm);
  End
  Else Log('  ECHEC  ' + Nm + '  (' + Info + ')');
End;

{ ==================================================================== }
{ Tampons et fichiers                                                   }
{ ==================================================================== }

Function AllocB(N : LongInt) : PBytes;
Var P : PBytes;
Begin
  If N < 16 Then N := 16;
  GetMem(P, N);
  AllocB := P;
End;

Procedure FreeB(Var P : PBytes; N : LongInt);
Begin
  If P <> Nil Then
  Begin
    If N < 16 Then N := 16;
    FreeMem(P, N);
  End;
  P := Nil;
End;

Procedure MoveB(Src : PBytes; SO : LongInt; Dst : PBytes; DO_ : LongInt; N : LongInt);
Var K : LongInt;
Begin
  If N <= 0 Then Exit;
  If (Src = Dst) And (SO < DO_) Then
  Begin
    For K := N - 1 DownTo 0 Do Dst^[DO_ + K] := Src^[SO + K];
  End
  Else
    For K := 0 To N - 1 Do Dst^[DO_ + K] := Src^[SO + K];
End;

Procedure BInit(Var B : TBuf);
Begin
  B.Cap := 4096;
  B.P := AllocB(B.Cap);
  B.N := 0;
End;

Procedure BDone(Var B : TBuf);
Begin
  FreeB(B.P, B.Cap);
  B.N := 0; B.Cap := 0;
End;

Procedure BNeed(Var B : TBuf; K : LongInt);
Var Q : PBytes; C : LongInt;
Begin
  If B.N + K <= B.Cap Then Exit;
  C := B.Cap * 2;
  While C < B.N + K Do C := C * 2;
  Q := AllocB(C);
  MoveB(B.P, 0, Q, 0, B.N);
  FreeB(B.P, B.Cap);
  B.P := Q; B.Cap := C;
End;

Procedure BByte(Var B : TBuf; V : LongInt);
Begin
  BNeed(B, 1);
  B.P^[B.N] := V And 255;
  Inc(B.N);
End;

Procedure BWord(Var B : TBuf; V : LongInt);
Begin
  BByte(B, V); BByte(B, V Shr 8);
End;

Procedure BLong(Var B : TBuf; V : LongInt);
Begin
  BByte(B, V); BByte(B, V Shr 8); BByte(B, V Shr 16); BByte(B, V Shr 24);
End;

Procedure BAlign(Var B : TBuf; A : LongInt);
Begin
  While (B.N Mod A) <> 0 Do BByte(B, 0);
End;

Procedure BPutW(Var B : TBuf; O, V : LongInt);
Begin
  B.P^[O] := V And 255; B.P^[O + 1] := (V Shr 8) And 255;
End;

Procedure BPutL(Var B : TBuf; O, V : LongInt);
Begin
  BPutW(B, O, V); BPutW(B, O + 2, V Shr 16);
End;

Procedure BBytes(Var B : TBuf; P : PBytes; N : LongInt);
Begin
  If N <= 0 Then Exit;
  BNeed(B, N);
  MoveB(P, 0, B.P, B.N, N);
  B.N := B.N + N;
End;

{ chaine terminee par un nul : en page 1252 (Ansi) ou telle quelle }
Procedure BZStr(Var B : TBuf; Const S : String; Ansi : Boolean);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do
    If Ansi Then BByte(B, Ord(UniToAnsi(OemToUni(Ord(S[K]))))) Else BByte(B, Ord(S[K]));
  BByte(B, 0);
End;

{ chaine Unicode (UTF-16) terminee par un nul }
Procedure BWStr(Var B : TBuf; Const S : String);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do BWord(B, OemToUni(Ord(S[K])));
  BWord(B, 0);
End;

{ texte d'un script (lignes) }
Procedure BText(Var B : TBuf; Const S : String);
Var K : LongInt;
Begin
  BNeed(B, Length(S) + 2);
  For K := 1 To Length(S) Do
  Begin
    B.P^[B.N] := Ord(S[K]);
    Inc(B.N);
  End;
End;

Procedure BLine(Var B : TBuf; Const S : String);
Begin
  BText(B, S);
  BByte(B, 13); BByte(B, 10);
End;

Function LoadFile(Const Name : String; Var P : PBytes; Var N : LongInt) : Boolean;
Var F : File; R : LongInt;
Begin
  LoadFile := False;
  P := Nil; N := 0;
  If Name = '' Then Exit;
  Assign(F, Name);
  FileMode := 0;
  Reset(F, 1);
  FileMode := 2;
  If IOResult <> 0 Then Exit;
  N := FileSize(F);
  If (N < 0) Or (N > 32000000) Then
  Begin
    Close(F);
    N := 0;
    Exit;
  End;
  P := AllocB(N + 16);
  R := 0;
  If N > 0 Then BlockRead(F, P^, N, R);
  Close(F);
  If (IOResult <> 0) Or (R <> N) Then
  Begin
    FreeB(P, N + 16);
    N := 0;
    Exit;
  End;
  P^[N] := 0;
  LoadFile := True;
End;

Procedure FreeFile(Var P : PBytes; N : LongInt);
Begin
  FreeB(P, N + 16);
End;

Function SaveBytes(Const Name : String; P : PBytes; N : LongInt) : Boolean;
Var F : File; R : LongInt;
Begin
  SaveBytes := False;
  Assign(F, Name);
  Rewrite(F, 1);
  If IOResult <> 0 Then Exit;
  R := 0;
  If N > 0 Then BlockWrite(F, P^, N, R);
  Close(F);
  SaveBytes := (IOResult = 0) And (R = N);
End;

Function SaveBuf(Const Name : String; Var B : TBuf) : Boolean;
Begin
  SaveBuf := SaveBytes(Name, B.P, B.N);
End;

Function FileThere(Const Name : String) : Boolean;
Var F : File;
Begin
  Assign(F, Name);
  FileMode := 0;
  Reset(F, 1);
  FileMode := 2;
  If IOResult = 0 Then
  Begin
    Close(F);
    FileThere := True;
  End
  Else FileThere := False;
  If IOResult <> 0 Then ;
End;

{ lecture dans un tampon d'entree (petit-boutiste et gros-boutiste) }
Var
  InP : PBytes;
  InN : LongInt;

Function IB(O : LongInt) : LongInt;
Begin
  If (O < 0) Or (O >= InN) Then IB := 0 Else IB := InP^[O];
End;

Function IW(O : LongInt) : LongInt;
Begin
  IW := IB(O) Or (IB(O + 1) Shl 8);
End;

Function IL(O : LongInt) : LongInt;
Begin
  IL := IW(O) Or (IW(O + 2) Shl 16);
End;

Function BEW(O : LongInt) : LongInt;
Begin
  BEW := (IB(O) Shl 8) Or IB(O + 1);
End;

Function BEL(O : LongInt) : LongInt;
Begin
  BEL := (BEW(O) Shl 16) Or BEW(O + 2);
End;

{ chaine Unicode terminee par un nul ; O avance apres le nul }
Function IWStr(Var O : LongInt) : String;
Var S : String; C : LongInt;
Begin
  S := '';
  While O + 1 < InN Do
  Begin
    C := IW(O);
    O := O + 2;
    If C = 0 Then Break;
    If Length(S) < 255 Then S := S + UniToOem(C);
  End;
  IWStr := S;
End;

{ chaine terminee par un nul (Ansi converti si Ansi) }
Function IZStr(Var O : LongInt; Ansi : Boolean) : String;
Var S : String; C : LongInt;
Begin
  S := '';
  While O < InN Do
  Begin
    C := IB(O);
    Inc(O);
    If C = 0 Then Break;
    If Length(S) < 255 Then
      If Ansi Then S := S + UniToOem(AnsiToUni(C)) Else S := S + Chr(C);
  End;
  IZStr := S;
End;

{ chaine Pascal (octet de longueur) du Macintosh }
Function IPStr(O : LongInt) : String;
Var S : String; K, N : LongInt;
Begin
  S := '';
  N := IB(O);
  For K := 1 To N Do S := S + Chr(IB(O + K));
  IPStr := MacToOemS(S);
End;

Var
  SaveInP : Array[1..4] Of PBytes;
  SaveInN : Array[1..4] Of LongInt;
  InDepth : LongInt;

Procedure PushIn(P : PBytes; N : LongInt);
Begin
  Inc(InDepth);
  If InDepth <= 4 Then
  Begin
    SaveInP[InDepth] := InP; SaveInN[InDepth] := InN;
  End;
  InP := P; InN := N;
End;

Procedure PopIn;
Begin
  If (InDepth >= 1) And (InDepth <= 4) Then
  Begin
    InP := SaveInP[InDepth]; InN := SaveInN[InDepth];
  End;
  Dec(InDepth);
End;

{ ==================================================================== }
{ Noms des styles et des constantes                                     }
{ ==================================================================== }

{ Groupes : 0 WS_ communs, 1 WS_ des controles, 2 WS_ des fenetres,
  3 DS_, 4 BS_ (type), 5 BS_ (options), 6 ES_ (type), 7 ES_, 8 SS_
  (type), 9 SS_, 10 LBS_, 11 CBS_ (type), 12 CBS_, 13 SBS_ (type),
  14 SBS_, 15 WS_EX_, 16 autres constantes, 17 combinaisons (lecture) }
Const
  NCst = 221;
  CstName : Array[1..NCst] Of String[23] = (
    'WS_POPUP', 'WS_CHILD', 'WS_MINIMIZE', 'WS_VISIBLE', 'WS_DISABLED', 'WS_CLIPSIBLINGS', 'WS_CLIPCHILDREN',
    'WS_MAXIMIZE', 'WS_CAPTION', 'WS_BORDER', 'WS_DLGFRAME', 'WS_VSCROLL', 'WS_HSCROLL', 'WS_SYSMENU',
    'WS_THICKFRAME', 'WS_GROUP', 'WS_TABSTOP', 'WS_MINIMIZEBOX', 'WS_MAXIMIZEBOX', 'WS_SIZEBOX',
    'WS_OVERLAPPED', 'WS_OVERLAPPEDWINDOW', 'WS_POPUPWINDOW', 'WS_TILED', 'WS_ICONIC', 'WS_CHILDWINDOW',
    'DS_ABSALIGN', 'DS_SYSMODAL', 'DS_3DLOOK', 'DS_FIXEDSYS', 'DS_NOFAILCREATE', 'DS_LOCALEDIT', 'DS_SETFONT',
    'DS_MODALFRAME', 'DS_NOIDLEMSG', 'DS_SETFOREGROUND', 'DS_CONTROL', 'DS_CENTER', 'DS_CENTERMOUSE',
    'DS_CONTEXTHELP', 'DS_SHELLFONT',
    'BS_PUSHBUTTON', 'BS_DEFPUSHBUTTON', 'BS_CHECKBOX', 'BS_AUTOCHECKBOX', 'BS_RADIOBUTTON', 'BS_3STATE',
    'BS_AUTO3STATE', 'BS_GROUPBOX', 'BS_USERBUTTON', 'BS_AUTORADIOBUTTON', 'BS_PUSHBOX', 'BS_OWNERDRAW',
    'BS_LEFTTEXT', 'BS_ICON', 'BS_BITMAP', 'BS_CENTER', 'BS_LEFT', 'BS_RIGHT', 'BS_VCENTER', 'BS_TOP',
    'BS_BOTTOM', 'BS_PUSHLIKE', 'BS_MULTILINE', 'BS_NOTIFY', 'BS_FLAT', 'BS_TEXT', 'BS_RIGHTBUTTON',
    'ES_LEFT', 'ES_CENTER', 'ES_RIGHT', 'ES_MULTILINE', 'ES_UPPERCASE', 'ES_LOWERCASE', 'ES_PASSWORD',
    'ES_AUTOVSCROLL', 'ES_AUTOHSCROLL', 'ES_NOHIDESEL', 'ES_OEMCONVERT', 'ES_READONLY', 'ES_WANTRETURN',
    'ES_NUMBER',
    'SS_LEFT', 'SS_CENTER', 'SS_RIGHT', 'SS_ICON', 'SS_BLACKRECT', 'SS_GRAYRECT', 'SS_WHITERECT',
    'SS_BLACKFRAME', 'SS_GRAYFRAME', 'SS_WHITEFRAME', 'SS_USERITEM', 'SS_SIMPLE', 'SS_LEFTNOWORDWRAP',
    'SS_OWNERDRAW', 'SS_BITMAP', 'SS_ENHMETAFILE', 'SS_ETCHEDHORZ', 'SS_ETCHEDVERT', 'SS_ETCHEDFRAME',
    'SS_NOPREFIX', 'SS_NOTIFY', 'SS_CENTERIMAGE', 'SS_RIGHTJUST', 'SS_REALSIZEIMAGE', 'SS_SUNKEN',
    'LBS_NOTIFY', 'LBS_SORT', 'LBS_NOREDRAW', 'LBS_MULTIPLESEL', 'LBS_OWNERDRAWFIXED',
    'LBS_OWNERDRAWVARIABLE', 'LBS_HASSTRINGS', 'LBS_USETABSTOPS', 'LBS_NOINTEGRALHEIGHT',
    'LBS_MULTICOLUMN', 'LBS_WANTKEYBOARDINPUT', 'LBS_EXTENDEDSEL', 'LBS_DISABLENOSCROLL', 'LBS_NODATA',
    'LBS_NOSEL', 'LBS_STANDARD',
    'CBS_SIMPLE', 'CBS_DROPDOWN', 'CBS_DROPDOWNLIST', 'CBS_OWNERDRAWFIXED', 'CBS_OWNERDRAWVARIABLE',
    'CBS_AUTOHSCROLL', 'CBS_OEMCONVERT', 'CBS_SORT', 'CBS_HASSTRINGS', 'CBS_NOINTEGRALHEIGHT',
    'CBS_DISABLENOSCROLL', 'CBS_UPPERCASE', 'CBS_LOWERCASE',
    'SBS_HORZ', 'SBS_VERT', 'SBS_TOPALIGN', 'SBS_BOTTOMALIGN', 'SBS_SIZEBOX', 'SBS_SIZEGRIP',
    'SBS_LEFTALIGN', 'SBS_RIGHTALIGN',
    'WS_EX_DLGMODALFRAME', 'WS_EX_NOPARENTNOTIFY', 'WS_EX_TOPMOST', 'WS_EX_ACCEPTFILES',
    'WS_EX_TRANSPARENT', 'WS_EX_MDICHILD', 'WS_EX_TOOLWINDOW', 'WS_EX_WINDOWEDGE', 'WS_EX_CLIENTEDGE',
    'WS_EX_CONTEXTHELP', 'WS_EX_RIGHT', 'WS_EX_RTLREADING', 'WS_EX_LEFTSCROLLBAR', 'WS_EX_CONTROLPARENT',
    'WS_EX_STATICEDGE', 'WS_EX_APPWINDOW',
    'VS_FF_DEBUG', 'VS_FF_PRERELEASE', 'VS_FF_PATCHED', 'VS_FF_PRIVATEBUILD', 'VS_FF_INFOINFERRED',
    'VS_FF_SPECIALBUILD', 'VS_FFI_FILEFLAGSMASK', 'VOS_UNKNOWN', 'VOS_DOS', 'VOS_OS216', 'VOS_OS232',
    'VOS_NT', 'VOS__WINDOWS16', 'VOS__PM16', 'VOS__PM32', 'VOS__WINDOWS32', 'VOS_DOS_WINDOWS16',
    'VOS_DOS_WINDOWS32', 'VOS_OS216_PM16', 'VOS_OS232_PM32', 'VOS_NT_WINDOWS32', 'VFT_UNKNOWN', 'VFT_APP',
    'VFT_DLL', 'VFT_DRV', 'VFT_FONT', 'VFT_VXD', 'VFT_STATIC_LIB', 'VFT2_UNKNOWN', 'VFT2_DRV_PRINTER',
    'VFT2_DRV_KEYBOARD', 'VFT2_DRV_LANGUAGE', 'VFT2_DRV_DISPLAY', 'VFT2_DRV_MOUSE', 'VFT2_DRV_NETWORK',
    'VFT2_DRV_SYSTEM', 'VFT2_DRV_INSTALLABLE', 'VFT2_DRV_SOUND', 'VFT2_FONT_RASTER', 'VFT2_FONT_VECTOR',
    'VFT2_FONT_TRUETYPE', 'LANG_NEUTRAL', 'SUBLANG_NEUTRAL', 'SUBLANG_DEFAULT', 'SUBLANG_SYS_DEFAULT',
    'FW_NORMAL', 'FW_BOLD', 'TRUE', 'FALSE', 'NULL', 'IDI_APPLICATION', 'IDC_ARROW',
    'MFT_STRING', 'MFT_SEPARATOR', 'MFT_RIGHTJUSTIFY', 'MFS_GRAYED', 'MFS_CHECKED', 'MFS_DEFAULT',
    'MFT_RADIOCHECK', 'MFT_MENUBREAK', 'MFT_MENUBARBREAK');
  CstVal : Array[1..NCst] Of LongInt = (
    $80000000, $40000000, $20000000, $10000000, $08000000, $04000000, $02000000,
    $01000000, $00C00000, $00800000, $00400000, $00200000, $00100000, $00080000,
    $00040000, $00020000, $00010000, $00020000, $00010000, $00040000,
    0, $00CF0000, $80880000, 0, $20000000, $40000000,
    1, 2, 4, 8, $10, $20, $40, $80, $100, $200, $400, $800, $1000, $2000, $48,
    0, 1, 2, 3, 4, 5, 6, 7, 8, 9, $A, $B,
    $20, $40, $80, $300, $100, $200, $C00, $400, $800, $1000, $2000, $4000, $8000, 0, $20,
    0, 1, 2, 4, 8, $10, $20, $40, $80, $100, $400, $800, $1000, $2000,
    0, 1, 2, 3, 4, 5, 6, 7, 8, 9, $A, $B, $C, $D, $E, $F, $10, $11, $12,
    $80, $100, $200, $400, $800, $1000,
    1, 2, 4, 8, $10, $20, $40, $80, $100, $200, $400, $800, $1000, $2000, $4000, $A00003,
    1, 2, 3, $10, $20, $40, $80, $100, $200, $400, $800, $2000, $4000,
    0, 1, 2, 4, 8, $10, 2, 4,
    1, 4, 8, $10, $20, $40, $80, $100, $200, $400, $1000, $2000, $4000, $10000, $20000, $40000,
    1, 2, 4, 8, $10, $20, $3F, 0, $10000, $20000, $30000, $40000, 1, 2, 3, 4, $10001, $10004, $20002,
    $30003, $40004, 0, 1, 2, 3, 4, 5, 7, 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 1, 2, 3, 0, 0, 1, 2,
    400, 700, 1, 0, 0, 32512, 32512,
    0, $800, $4000, 3, 8, $1000, $200, $40, $20);
  CstGrp : Array[1..NCst] Of Byte = (
    0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 2, 2, 17, 17, 17, 17, 17, 17, 17,
    3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 17,
    4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4,
    5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 17, 17,
    6, 6, 6, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7, 7,
    8, 8, 8, 8, 8, 8, 8, 8, 8, 8, 8, 8, 8, 8, 8, 8, 8, 8, 8,
    9, 9, 9, 9, 9, 9,
    10, 10, 10, 10, 10, 10, 10, 10, 10, 10, 10, 10, 10, 10, 10, 17,
    11, 11, 11, 12, 12, 12, 12, 12, 12, 12, 12, 12, 12,
    13, 13, 14, 14, 14, 14, 17, 17,
    15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15,
    16, 16, 16, 16, 16, 16, 16, 16, 16, 16, 16, 16, 16, 16, 16, 16, 16, 16, 16, 16, 16, 16, 16, 16, 16,
    16, 16, 16, 16, 16, 16, 16, 16, 16, 16, 16, 16, 16, 16, 16, 16, 16, 16, 16, 16, 16,
    16, 16, 16, 16, 16, 16,
    16, 16, 16, 16, 16, 16, 16, 16, 16);

  { touches virtuelles de Windows (en plus de VK_F1..VK_F24, VK_NUMPAD0..9, VK_0..9, VK_A..Z) }
  NVk = 32;
  VkName : Array[1..NVk] Of String[12] = (
    'VK_BACK', 'VK_TAB', 'VK_CLEAR', 'VK_RETURN', 'VK_SHIFT', 'VK_CONTROL', 'VK_MENU', 'VK_PAUSE',
    'VK_CAPITAL', 'VK_ESCAPE', 'VK_SPACE', 'VK_PRIOR', 'VK_NEXT', 'VK_END', 'VK_HOME', 'VK_LEFT', 'VK_UP',
    'VK_RIGHT', 'VK_DOWN', 'VK_SELECT', 'VK_PRINT', 'VK_SNAPSHOT', 'VK_INSERT', 'VK_DELETE', 'VK_HELP',
    'VK_MULTIPLY', 'VK_ADD', 'VK_SUBTRACT', 'VK_DECIMAL', 'VK_DIVIDE', 'VK_NUMLOCK', 'VK_SCROLL');
  VkVal : Array[1..NVk] Of Byte = (
    8, 9, $C, $D, $10, $11, $12, $13, $14, $1B, $20, $21, $22, $23, $24, $25, $26, $27, $28, $29, $2A, $2C,
    $2D, $2E, $2F, $6A, $6B, $6D, $6E, $6F, $90, $91);

  { langues (TODO 21) : identificateur, nom, nom pour LANGUAGE, page de codes }
  NLang = 30;
  LangId : Array[1..NLang] Of LongInt = (
    $0000, $040C, $0C0C, $080C, $100C, $0409, $0809, $0407, $0410, $0C0A, $040A, $0413, $0416, $0816,
    $041D, $0406, $0414, $040B, $0415, $0405, $040E, $0419, $0408, $041F, $040D, $0401, $0411, $0804,
    $0404, $0412);
  LangNm : Array[1..NLang] Of String[30] = (
    'Neutre', 'Fran'#135'ais (France)', 'Fran'#135'ais (Canada)', 'Fran'#135'ais (Belgique)',
    'Fran'#135'ais (Suisse)', 'Anglais (Etats-Unis)', 'Anglais (Royaume-Uni)', 'Allemand', 'Italien',
    'Espagnol (moderne)', 'Espagnol (traditionnel)', 'N'#130'erlandais', 'Portugais (Br'#130'sil)',
    'Portugais (Portugal)', 'Su'#130'dois', 'Danois', 'Norv'#130'gien', 'Finnois', 'Polonais', 'Tch'#138'que',
    'Hongrois', 'Russe', 'Grec', 'Turc', 'H'#130'breu', 'Arabe', 'Japonais', 'Chinois (simplifi'#130')',
    'Chinois (traditionnel)', 'Cor'#130'en');
  LangP : Array[1..NLang] Of String[15] = (
    'LANG_NEUTRAL', 'LANG_FRENCH', 'LANG_FRENCH', 'LANG_FRENCH', 'LANG_FRENCH', 'LANG_ENGLISH',
    'LANG_ENGLISH', 'LANG_GERMAN', 'LANG_ITALIAN', 'LANG_SPANISH', 'LANG_SPANISH', 'LANG_DUTCH',
    'LANG_PORTUGUESE', 'LANG_PORTUGUESE', 'LANG_SWEDISH', 'LANG_DANISH', 'LANG_NORWEGIAN', 'LANG_FINNISH',
    'LANG_POLISH', 'LANG_CZECH', 'LANG_HUNGARIAN', 'LANG_RUSSIAN', 'LANG_GREEK', 'LANG_TURKISH',
    'LANG_HEBREW', 'LANG_ARABIC', 'LANG_JAPANESE', 'LANG_CHINESE', 'LANG_CHINESE', 'LANG_KOREAN');
  LangS : Array[1..NLang] Of String[31] = (
    'SUBLANG_NEUTRAL', 'SUBLANG_FRENCH', 'SUBLANG_FRENCH_CANADIAN', 'SUBLANG_FRENCH_BELGIAN',
    'SUBLANG_FRENCH_SWISS', 'SUBLANG_ENGLISH_US', 'SUBLANG_ENGLISH_UK', 'SUBLANG_GERMAN',
    'SUBLANG_ITALIAN', 'SUBLANG_SPANISH_MODERN', 'SUBLANG_SPANISH', 'SUBLANG_DUTCH',
    'SUBLANG_PORTUGUESE_BRAZILIAN', 'SUBLANG_PORTUGUESE', 'SUBLANG_DEFAULT', 'SUBLANG_DEFAULT',
    'SUBLANG_NORWEGIAN_BOKMAL', 'SUBLANG_DEFAULT', 'SUBLANG_DEFAULT', 'SUBLANG_DEFAULT', 'SUBLANG_DEFAULT',
    'SUBLANG_DEFAULT', 'SUBLANG_DEFAULT', 'SUBLANG_DEFAULT', 'SUBLANG_DEFAULT', 'SUBLANG_ARABIC_SAUDI_ARABIA',
    'SUBLANG_DEFAULT', 'SUBLANG_CHINESE_SIMPLIFIED', 'SUBLANG_CHINESE_TRADITIONAL', 'SUBLANG_KOREAN');
  LangCP : Array[1..NLang] Of LongInt = (
    1252, 1252, 1252, 1252, 1252, 1252, 1252, 1252, 1252, 1252, 1252, 1252, 1252, 1252, 1252, 1252, 1252,
    1252, 1250, 1250, 1250, 1251, 1253, 1254, 1255, 1256, 932, 936, 950, 949);

Function LangIx(L : LongInt) : LongInt;
Var K : LongInt;
Begin
  LangIx := 0;
  For K := 1 To NLang Do
    If LangId[K] = L Then
    Begin
      LangIx := K;
      Exit;
    End;
End;

Function LangName(L : LongInt) : String;
Var K : LongInt;
Begin
  K := LangIx(L);
  If K > 0 Then LangName := LangNm[K] Else LangName := 'Langue ' + Hex0x(L);
End;

{ valeur d'un nom LANG_ / SUBLANG_ (lecture de LANGUAGE) }
Function LangWord(Const U : String; Var V : LongInt) : Boolean;
Var K : LongInt;
Begin
  LangWord := True;
  For K := 1 To NLang Do
    If LangP[K] = U Then
    Begin
      V := LangId[K] And $3FF;
      Exit;
    End;
  For K := 1 To NLang Do
    If LangS[K] = U Then
    Begin
      V := LangId[K] Shr 10;
      Exit;
    End;
  If U = 'SUBLANG_ENGLISH_CAN' Then V := 4
  Else If U = 'SUBLANG_ENGLISH_AUS' Then V := 3
  Else If U = 'SUBLANG_GERMAN_SWISS' Then V := 2
  Else If U = 'SUBLANG_ITALIAN_SWISS' Then V := 2
  Else LangWord := False;
End;

Function CstFind(Const U : String) : LongInt;
Var K : LongInt;
Begin
  CstFind := 0;
  For K := 1 To NCst Do
    If CstName[K] = U Then
    Begin
      CstFind := K;
      Exit;
    End;
End;

{ valeur d'une touche virtuelle VK_... }
Function VkValue(Const U : String; Var V : LongInt) : Boolean;
Var K, N : LongInt;
Begin
  VkValue := True;
  For K := 1 To NVk Do
    If VkName[K] = U Then
    Begin
      V := VkVal[K];
      Exit;
    End;
  If (Length(U) >= 5) And (Copy(U, 1, 4) = 'VK_F') And NumVal(Copy(U, 5, 3), N) And (N >= 1) And (N <= 24) Then
  Begin
    V := $6F + N;
    Exit;
  End;
  If (Length(U) = 10) And (Copy(U, 1, 9) = 'VK_NUMPAD') And (U[10] In ['0'..'9']) Then
  Begin
    V := $60 + Ord(U[10]) - 48;
    Exit;
  End;
  If (Length(U) = 4) And (Copy(U, 1, 3) = 'VK_') And (U[4] In ['0'..'9', 'A'..'Z']) Then
  Begin
    V := Ord(U[4]);
    Exit;
  End;
  VkValue := False;
End;

Function VkText(V : LongInt) : String;
Var K : LongInt;
Begin
  For K := 1 To NVk Do
    If VkVal[K] = V Then
    Begin
      VkText := VkName[K];
      Exit;
    End;
  If (V >= $70) And (V <= $87) Then VkText := 'VK_F' + IStr(V - $6F)
  Else If (V >= $60) And (V <= $69) Then VkText := 'VK_NUMPAD' + Chr(48 + V - $60)
  Else If ((V >= 48) And (V <= 57)) Or ((V >= 65) And (V <= 90)) Then VkText := '"' + Chr(V) + '"'
  Else VkText := IStr(V);
End;

{ noms des bits Bits pour les groupes G1..G3 (0 : aucun) ; le reste en hexadecimal }
Function BitNames(Bits, G1, G2, G3 : LongInt) : String;
Var S : String; K : LongInt;
Begin
  S := '';
  If Bits <> 0 Then
    For K := 1 To NCst Do
      If ((CstGrp[K] = G1) Or (CstGrp[K] = G2) Or (CstGrp[K] = G3)) And (CstVal[K] <> 0) And
         ((Bits And CstVal[K]) = CstVal[K]) Then
      Begin
        If S <> '' Then S := S + ' | ';
        S := S + CstName[K];
        Bits := Bits And Not CstVal[K];
        If Bits = 0 Then Break;
      End;
  If Bits <> 0 Then
  Begin
    If S <> '' Then S := S + ' | ';
    S := S + Hex0x(Bits);
  End;
  BitNames := S;
End;

{ nom du type d'une classe (BS_, SS_...) : groupe du type et masque }
Procedure ClsEnum(Cls : LongInt; Var G, Mask, GF : LongInt);
Begin
  G := 0; Mask := 0; GF := 0;
  Case Cls Of
    CL_BUTTON : Begin G := 4; Mask := $F; GF := 5; End;
    CL_EDIT : Begin G := 6; Mask := 3; GF := 7; End;
    CL_STATIC : Begin G := 8; Mask := $1F; GF := 9; End;
    CL_LISTBOX : Begin G := 0; Mask := 0; GF := 10; End;
    CL_COMBOBOX : Begin G := 11; Mask := 3; GF := 12; End;
    CL_SCROLLBAR : Begin G := 13; Mask := 1; GF := 14; End;
  End;
End;

Function EnumName(G, V : LongInt) : String;
Var K : LongInt;
Begin
  For K := 1 To NCst Do
    If (CstGrp[K] = G) And (CstVal[K] = V) Then
    Begin
      EnumName := CstName[K];
      Exit;
    End;
  EnumName := Hex0x(V);
End;

{ style complet d'un controle (CONTROL) : type, options, WS_ }
Function CtlStyleNames(Cls, Style : LongInt) : String;
Var G, Mask, GF : LongInt; S, T : String;
Begin
  ClsEnum(Cls, G, Mask, GF);
  S := '';
  If (G <> 0) Then
  Begin
    S := EnumName(G, Style And Mask);
    Style := Style And Not Mask;
  End;
  If GF <> 0 Then
  Begin
    T := BitNames(Style And $FFFF, GF, 0, 0);
    Style := Style And Not $FFFF;
    If T <> '' Then
    Begin
      If S <> '' Then S := S + ' | ';
      S := S + T;
    End;
  End;
  T := BitNames(Style, 0, 1, 0);
  If T <> '' Then
  Begin
    If S <> '' Then S := S + ' | ';
    S := S + T;
  End;
  If S = '' Then S := '0';
  CtlStyleNames := S;
End;

{ ==================================================================== }
{ Identificateurs (#define)                                             }
{ ==================================================================== }

Function SymFind(Const N : String) : LongInt;
Var K : LongInt; U : String;
Begin
  SymFind := 0;
  U := N;
  For K := 1 To NSym Do
    If SymName[K] = U Then
    Begin
      SymFind := K;
      Exit;
    End;
End;

Procedure SymSet(Const N : String; V, Src : LongInt);
Var K : LongInt;
Begin
  If N = '' Then Exit;
  K := SymFind(N);
  If K = 0 Then
  Begin
    If NSym >= MaxSym Then Exit;
    Inc(NSym);
    K := NSym;
    SymName[K] := Copy(N, 1, 39);
    SymSrc[K] := Src;
  End
  Else If SymSrc[K] = 2 Then SymSrc[K] := Src;
  SymVal[K] := V;
End;

Procedure SymDel(K : LongInt);
Var J : LongInt;
Begin
  If (K < 1) Or (K > NSym) Then Exit;
  For J := K To NSym - 1 Do
  Begin
    SymName[J] := SymName[J + 1]; SymVal[J] := SymVal[J + 1]; SymSrc[J] := SymSrc[J + 1];
  End;
  Dec(NSym);
End;

Procedure SymReset;
Begin
  NSym := 0;
  SymSet('IDOK', 1, 2); SymSet('IDCANCEL', 2, 2); SymSet('IDABORT', 3, 2); SymSet('IDRETRY', 4, 2);
  SymSet('IDIGNORE', 5, 2); SymSet('IDYES', 6, 2); SymSet('IDNO', 7, 2); SymSet('IDCLOSE', 8, 2);
  SymSet('IDHELP', 9, 2); SymSet('IDC_STATIC', -1, 2);
End;

{ texte d'un identificateur : son nom s'il est defini avec cette valeur }
Function IdText(Id : LongInt; Const Nm : String) : String;
Var K : LongInt;
Begin
  If Nm <> '' Then
  Begin
    K := SymFind(Nm);
    If (K > 0) And (SymVal[K] = Id) Then
    Begin
      IdText := Nm;
      Exit;
    End;
  End;
  IdText := IStr(Id);
End;

{ prochaine valeur libre pour un nouvel identificateur }
Function SymNextVal : LongInt;
Var K, V : LongInt;
Begin
  V := 100;
  For K := 1 To NSym Do
    If (SymSrc[K] < 2) And (SymVal[K] >= V) And (SymVal[K] < 30000) Then V := SymVal[K] + 1;
  SymNextVal := V;
End;

{ ==================================================================== }
{ Ressources en memoire                                                 }
{ ==================================================================== }

Procedure ImgFree(Var I : TImage);
Begin
  If I.Pix <> Nil Then FreeMem(I.Pix, MaxI(16, I.W * I.H * 4));
  If I.Msk <> Nil Then FreeB(I.Msk, I.W * I.H);
  If I.Raw <> Nil Then FreeB(I.Raw, I.RawLen);
  I.Pix := Nil; I.Msk := Nil; I.Raw := Nil; I.RawLen := 0;
End;

Procedure ImgInit(Var I : TImage);
Begin
  FillChar(I, SizeOf(I), 0);
  I.Pix := Nil; I.Msk := Nil; I.Raw := Nil;
  I.Mem := IconMem;
End;

{ palette par defaut selon le nombre de bits }
Procedure ImgDefPal(Var I : TImage);
Var K, R, G, B : LongInt;
Begin
  If I.Bpp = 1 Then
  Begin
    I.NPal := 2; I.Pal[0] := 0; I.Pal[1] := $FFFFFF;
  End
  Else If I.Bpp = 4 Then
  Begin
    I.NPal := 16;
    For K := 0 To 15 Do I.Pal[K] := Vga16[K];
  End
  Else If I.Bpp = 8 Then
  Begin
    I.NPal := 256;
    For K := 0 To 15 Do I.Pal[K] := Vga16[K];
    For K := 16 To 231 Do
    Begin
      R := ((K - 16) Div 36) * 51; G := (((K - 16) Div 6) Mod 6) * 51; B := ((K - 16) Mod 6) * 51;
      I.Pal[K] := (R Shl 16) Or (G Shl 8) Or B;
    End;
    For K := 232 To 255 Do
    Begin
      R := 8 + (K - 232) * 10;
      I.Pal[K] := (R Shl 16) Or (R Shl 8) Or R;
    End;
  End
  Else I.NPal := 0;
End;

{ alloue les points (tous a Fill) et le masque (tous a M) }
Function ImgAlloc(Var I : TImage; W, H, Bpp, Fill, M : LongInt) : Boolean;
Var K : LongInt;
Begin
  ImgAlloc := False;
  ImgFree(I);
  If (W < 1) Or (H < 1) Or (W > 1024) Or (H > 1024) Then Exit;
  I.W := W; I.H := H; I.Bpp := Bpp;
  GetMem(I.Pix, MaxI(16, W * H * 4));
  I.Msk := AllocB(W * H);
  If (I.Pix = Nil) Or (I.Msk = Nil) Then Exit;
  For K := 0 To W * H - 1 Do
  Begin
    I.Pix^[K] := Fill;
    I.Msk^[K] := M;
  End;
  ImgAlloc := True;
End;

Procedure ImgCopy(Const S : TImage; Var D : TImage);
Var K : LongInt;
Begin
  ImgFree(D);
  D := S;
  D.Pix := Nil; D.Msk := Nil; D.Raw := Nil;
  If S.Pix <> Nil Then
  Begin
    GetMem(D.Pix, MaxI(16, S.W * S.H * 4));
    For K := 0 To S.W * S.H - 1 Do D.Pix^[K] := S.Pix^[K];
  End;
  If S.Msk <> Nil Then
  Begin
    D.Msk := AllocB(S.W * S.H);
    MoveB(S.Msk, 0, D.Msk, 0, S.W * S.H);
  End;
  If S.Raw <> Nil Then
  Begin
    D.Raw := AllocB(S.RawLen);
    MoveB(S.Raw, 0, D.Raw, 0, S.RawLen);
  End;
End;

{ couleur $RRGGBB d'un point }
Function ImgRGB(Const I : TImage; X, Y : LongInt) : LongInt;
Var V : LongInt;
Begin
  If (I.Pix = Nil) Or (X < 0) Or (Y < 0) Or (X >= I.W) Or (Y >= I.H) Then
  Begin
    ImgRGB := 0;
    Exit;
  End;
  V := I.Pix^[Y * I.W + X];
  If I.Bpp <= 8 Then
  Begin
    If (V >= 0) And (V < 256) Then ImgRGB := I.Pal[V] And $FFFFFF Else ImgRGB := 0;
  End
  Else ImgRGB := V And $FFFFFF;
End;

{ index de palette le plus proche d'une couleur }
Function PalNear(Const I : TImage; C : LongInt) : LongInt;
Var K, B, D, BD, R, G, Bl : LongInt;
Begin
  B := 0; BD := $7FFFFFFF;
  For K := 0 To I.NPal - 1 Do
  Begin
    R := ((I.Pal[K] Shr 16) And 255) - ((C Shr 16) And 255);
    G := ((I.Pal[K] Shr 8) And 255) - ((C Shr 8) And 255);
    Bl := (I.Pal[K] And 255) - (C And 255);
    D := R * R + G * G + Bl * Bl;
    If D < BD Then
    Begin
      BD := D; B := K;
      If D = 0 Then Break;
    End;
  End;
  PalNear := B;
End;

Function DlgNew : PDialog;
Var D : PDialog;
Begin
  GetMem(D, SizeOf(TDialog));
  FillChar(D^, SizeOf(TDialog), 0);
  D^.MenuOrd := -1;
  DlgNew := D;
End;

Function MnuNew : PMenu;
Var M : PMenu;
Begin
  GetMem(M, SizeOf(TMenu));
  FillChar(M^, SizeOf(TMenu), 0);
  MnuNew := M;
End;

Function StrNew : PStrTab;
Var T : PStrTab;
Begin
  GetMem(T, SizeOf(TStrTab));
  FillChar(T^, SizeOf(TStrTab), 0);
  StrNew := T;
End;

Function AccNew : PAccTab;
Var A : PAccTab;
Begin
  GetMem(A, SizeOf(TAccTab));
  FillChar(A^, SizeOf(TAccTab), 0);
  AccNew := A;
End;

Function VerNew : PVer;
Var V : PVer;
Begin
  GetMem(V, SizeOf(TVer));
  FillChar(V^, SizeOf(TVer), 0);
  VerNew := V;
End;

Function GrpNew(Kind : LongInt) : PImgGrp;
Var G : PImgGrp; K : LongInt;
Begin
  GetMem(G, SizeOf(TImgGrp));
  FillChar(G^, SizeOf(TImgGrp), 0);
  For K := 1 To MaxImg Do ImgInit(G^.Im[K]);
  G^.Kind := Kind;
  G^.Rate := 10;
  GrpNew := G;
End;

{ ajoute une chaine a une table }
Function StrAdd(T : PStrTab; Id : LongInt; Const Nm, S : String) : Boolean;
Var E : PStrEnt;
Begin
  StrAdd := False;
  If (T = Nil) Or (T^.N >= MaxStr) Then Exit;
  GetMem(E, SizeOf(TStrEnt));
  E^.Id := Id; E^.IdName := Nm; E^.Text := S;
  Inc(T^.N);
  T^.E[T^.N] := E;
  StrAdd := True;
End;

Procedure StrDelete(T : PStrTab; K : LongInt);
Var J : LongInt;
Begin
  If (K < 1) Or (K > T^.N) Then Exit;
  FreeMem(T^.E[K], SizeOf(TStrEnt));
  For J := K To T^.N - 1 Do T^.E[J] := T^.E[J + 1];
  Dec(T^.N);
End;

Function StrFindId(T : PStrTab; Id : LongInt) : LongInt;
Var K : LongInt;
Begin
  StrFindId := 0;
  For K := 1 To T^.N Do
    If T^.E[K]^.Id = Id Then
    Begin
      StrFindId := K;
      Exit;
    End;
End;

Function ResNew(T : LongInt) : PRes;
Var R : PRes;
Begin
  GetMem(R, SizeOf(TRes));
  FillChar(R^, SizeOf(TRes), 0);
  R^.RType := T; R^.Id := 1; R^.Mem := DefMem;
  R^.Dlg := Nil; R^.Mnu := Nil; R^.Str := Nil; R^.Acc := Nil; R^.Ver := Nil; R^.Img := Nil; R^.Raw := Nil;
  ResNew := R;
End;

Procedure ResFreeData(R : PRes);
Var K : LongInt;
Begin
  If R^.Dlg <> Nil Then FreeMem(R^.Dlg, SizeOf(TDialog));
  If R^.Mnu <> Nil Then FreeMem(R^.Mnu, SizeOf(TMenu));
  If R^.Str <> Nil Then
  Begin
    For K := 1 To R^.Str^.N Do FreeMem(R^.Str^.E[K], SizeOf(TStrEnt));
    FreeMem(R^.Str, SizeOf(TStrTab));
  End;
  If R^.Acc <> Nil Then FreeMem(R^.Acc, SizeOf(TAccTab));
  If R^.Ver <> Nil Then FreeMem(R^.Ver, SizeOf(TVer));
  If R^.Img <> Nil Then
  Begin
    For K := 1 To MaxImg Do ImgFree(R^.Img^.Im[K]);
    FreeMem(R^.Img, SizeOf(TImgGrp));
  End;
  If R^.Raw <> Nil Then FreeB(R^.Raw, R^.RawLen);
  R^.Dlg := Nil; R^.Mnu := Nil; R^.Str := Nil; R^.Acc := Nil; R^.Ver := Nil; R^.Img := Nil; R^.Raw := Nil;
  R^.RawLen := 0;
End;

Procedure ResFree(Var R : PRes);
Begin
  If R = Nil Then Exit;
  ResFreeData(R);
  FreeMem(R, SizeOf(TRes));
  R := Nil;
End;

{ copie complete (presse-papiers, annulation) }
Function ResClone(R : PRes) : PRes;
Var C : PRes; K : LongInt;
Begin
  C := ResNew(R^.RType);
  C^ := R^;
  C^.Dlg := Nil; C^.Mnu := Nil; C^.Str := Nil; C^.Acc := Nil; C^.Ver := Nil; C^.Img := Nil; C^.Raw := Nil;
  If R^.Dlg <> Nil Then
  Begin
    C^.Dlg := DlgNew;
    C^.Dlg^ := R^.Dlg^;
  End;
  If R^.Mnu <> Nil Then
  Begin
    C^.Mnu := MnuNew;
    C^.Mnu^ := R^.Mnu^;
  End;
  If R^.Str <> Nil Then
  Begin
    C^.Str := StrNew;
    For K := 1 To R^.Str^.N Do Dummy := Ord(StrAdd(C^.Str, R^.Str^.E[K]^.Id, R^.Str^.E[K]^.IdName, R^.Str^.E[K]^.Text));
  End;
  If R^.Acc <> Nil Then
  Begin
    C^.Acc := AccNew;
    C^.Acc^ := R^.Acc^;
  End;
  If R^.Ver <> Nil Then
  Begin
    C^.Ver := VerNew;
    C^.Ver^ := R^.Ver^;
  End;
  If R^.Img <> Nil Then
  Begin
    C^.Img := GrpNew(R^.Img^.Kind);
    C^.Img^.N := R^.Img^.N; C^.Img^.Rate := R^.Img^.Rate;
    For K := 1 To R^.Img^.N Do ImgCopy(R^.Img^.Im[K], C^.Img^.Im[K]);
  End;
  If R^.Raw <> Nil Then
  Begin
    C^.Raw := AllocB(R^.RawLen);
    MoveB(R^.Raw, 0, C^.Raw, 0, R^.RawLen);
  End;
  ResClone := C;
End;

Procedure ProjClear;
Var K : LongInt;
Begin
  For K := 1 To NRes Do ResFree(Res[K]);
  NRes := 0;
  SymReset;
  NInc := 0;
  HdrName := ''; HdrDirty := False;
  Modified := False;
End;

Function ResAdd(R : PRes) : LongInt;
Begin
  ResAdd := 0;
  If NRes >= MaxRes Then
  Begin
    ResFree(R);
    Exit;
  End;
  Inc(NRes);
  Res[NRes] := R;
  ResAdd := NRes;
End;

Procedure ResDelete(K : LongInt);
Var J : LongInt;
Begin
  If (K < 1) Or (K > NRes) Then Exit;
  ResFree(Res[K]);
  For J := K To NRes - 1 Do Res[J] := Res[J + 1];
  Dec(NRes);
End;

{ sorte d'editeur : D dialogue, M menu, S chaines, A accelerateurs,
  V version, I images, R donnees brutes }
Function ResKind(R : PRes) : Char;
Begin
  If R^.Dlg <> Nil Then ResKind := 'D'
  Else If R^.Mnu <> Nil Then ResKind := 'M'
  Else If R^.Str <> Nil Then ResKind := 'S'
  Else If R^.Acc <> Nil Then ResKind := 'A'
  Else If R^.Ver <> Nil Then ResKind := 'V'
  Else If R^.Img <> Nil Then ResKind := 'I'
  Else ResKind := 'R';
End;

{ mot cle du type dans un script }
Function TypeKw(R : PRes) : String;
Begin
  Case R^.RType Of
    0 : TypeKw := R^.TName;
    RT_DIALOG : If (R^.Dlg <> Nil) And R^.Dlg^.Ex Then TypeKw := 'DIALOGEX' Else TypeKw := 'DIALOG';
    RT_MENU : TypeKw := 'MENU';
    RT_STRING : TypeKw := 'STRINGTABLE';
    RT_ACCELERATOR : TypeKw := 'ACCELERATORS';
    RT_VERSION : TypeKw := 'VERSIONINFO';
    RT_BITMAP : TypeKw := 'BITMAP';
    RT_GROUP_ICON : TypeKw := 'ICON';
    RT_GROUP_CURSOR : TypeKw := 'CURSOR';
    RT_ANICURSOR : TypeKw := 'ANICURSOR';
    RT_ANIICON : TypeKw := 'ANIICON';
    RT_FONT : TypeKw := 'FONT';
    RT_MESSAGETABLE : TypeKw := 'MESSAGETABLE';
    RT_RCDATA : TypeKw := 'RCDATA';
    RT_HTML : TypeKw := 'HTML';
    RT_DLGINCLUDE : TypeKw := 'DLGINCLUDE';
    RT_PLUGPLAY : TypeKw := 'PLUGPLAY';
    RT_VXD : TypeKw := 'VXD';
  Else
    TypeKw := IStr(R^.RType);
  End;
End;

{ nom du type pour l'explorateur }
Function TypeTitle(T : LongInt; Const TN : String) : String;
Begin
  Case T Of
    0 : TypeTitle := 'Type ' + TN;
    RT_DIALOG : TypeTitle := 'Dialogues';
    RT_MENU : TypeTitle := 'Menus';
    RT_STRING : TypeTitle := 'Tables de cha'#140'nes';
    RT_ACCELERATOR : TypeTitle := 'Acc'#130'l'#130'rateurs';
    RT_VERSION : TypeTitle := 'Version';
    RT_BITMAP : TypeTitle := 'Bitmaps';
    RT_GROUP_ICON : TypeTitle := 'Ic'#147'nes';
    RT_GROUP_CURSOR : TypeTitle := 'Curseurs';
    RT_ANICURSOR : TypeTitle := 'Curseurs anim'#130's';
    RT_ANIICON : TypeTitle := 'Ic'#147'nes anim'#130'es';
    RT_FONT : TypeTitle := 'Polices';
    RT_FONTDIR : TypeTitle := 'R'#130'pertoires de polices';
    RT_MESSAGETABLE : TypeTitle := 'Tables de messages';
    RT_RCDATA : TypeTitle := 'Donn'#130'es (RCDATA)';
    RT_HTML : TypeTitle := 'HTML';
    RT_MANIFEST : TypeTitle := 'Manifestes';
    RT_DLGINCLUDE : TypeTitle := 'Inclusions de dialogues';
    RT_ICON : TypeTitle := 'Images d''ic'#147'nes isol'#130'es';
    RT_CURSOR : TypeTitle := 'Images de curseurs isol'#130'es';
    RT_IDENT : TypeTitle := 'Identificateurs';
  Else
    TypeTitle := 'Type ' + IStr(T);
  End;
End;

{ nom d'une ressource (pour l'explorateur et les messages) }
Function ResName(R : PRes) : String;
Begin
  If R^.RType = RT_STRING Then ResName := LangName(R^.Lang)
  Else If R^.Id < 0 Then ResName := R^.Name
  Else If R^.Name <> '' Then ResName := R^.Name + ' (' + IStr(R^.Id) + ')'
  Else ResName := IStr(R^.Id);
End;

Function ResNameRC(R : PRes) : String;
Var K : LongInt; Ok : Boolean;
Begin
  If R^.Id >= 0 Then
  Begin
    ResNameRC := IdText(R^.Id, R^.Name);
    Exit;
  End;
  Ok := (R^.Name <> '') And Not (R^.Name[1] In ['0'..'9']);
  For K := 1 To Length(R^.Name) Do
    If Not (UpCase(R^.Name[K]) In ['A'..'Z', '0'..'9', '_']) Then Ok := False;
  If Ok Then ResNameRC := R^.Name Else ResNameRC := '"' + R^.Name + '"';
End;

{ meme type (numerique ou nomme) }
Function SameType(A, B : PRes) : Boolean;
Begin
  SameType := (A^.RType = B^.RType) And ((A^.RType <> 0) Or (UpStr(A^.TName) = UpStr(B^.TName)));
End;

Function NextResId(T : LongInt) : LongInt;
Var K, V : LongInt;
Begin
  If T = RT_VERSION Then V := 1 Else V := 100;
  For K := 1 To NRes Do
    If (Res[K]^.RType = T) And (Res[K]^.Id >= V) Then V := Res[K]^.Id + 1;
  NextResId := V;
End;

{ --- contenus par defaut des nouvelles ressources --- }

Procedure CtlSet(Var C : TCtl; Cls : LongInt; Const T : String; Id, X, Y, W, H, St : LongInt);
Begin
  FillChar(C, SizeOf(C), 0);
  C.Cls := Cls; C.ClsName := ''; C.Text := T; C.TextOrd := -1; C.Id := Id; C.IdName := '';
  C.X := X; C.Y := Y; C.W := W; C.H := H; C.Style := St Or WW_CHILD Or WW_VISIBLE;
End;

Procedure DlgDefault(D : PDialog);
Begin
  D^.Ex := False;
  D^.X := 20; D^.Y := 20; D^.W := 200; D^.H := 96;
  D^.Style := WW_POPUP Or WW_CAPTION Or WW_SYSMENU Or DS_MODALFRAME Or DS_SETFONT;
  D^.Caption := 'Dialogue';
  D^.FontName := 'MS Sans Serif'; D^.FontSize := 8; D^.Weight := 0; D^.Italic := 0; D^.Charset := 1;
  D^.N := 2;
  CtlSet(D^.C[1], CL_BUTTON, 'OK', 1, 36, 72, 50, 14, BS_DEFPUSHBUTTON Or WW_TABSTOP);
  D^.C[1].IdName := 'IDOK';
  CtlSet(D^.C[2], CL_BUTTON, 'Annuler', 2, 114, 72, 50, 14, WW_TABSTOP);
  D^.C[2].IdName := 'IDCANCEL';
End;

Procedure MItemSet(Var M : TMItem; Lv, Fl, Id : LongInt; Const T : String);
Begin
  M.Level := Lv; M.Flags := Fl; M.Id := Id; M.IdName := ''; M.Text := T;
End;

Procedure MnuDefault(M : PMenu);
Begin
  M^.N := 7;
  MItemSet(M^.M[1], 0, MF_POPUP, 0, '&Fichier');
  MItemSet(M^.M[2], 1, 0, 101, '&Nouveau'#9'Ctrl+N');
  MItemSet(M^.M[3], 1, 0, 102, '&Ouvrir...'#9'Ctrl+O');
  MItemSet(M^.M[4], 1, MF_SEP, 0, '');
  MItemSet(M^.M[5], 1, 0, 103, '&Quitter');
  MItemSet(M^.M[6], 0, MF_POPUP, 0, '&Aide');
  MItemSet(M^.M[7], 1, 0, 104, '&A propos...');
End;

Procedure VerDefault(V : PVer);
Begin
  V^.FV[0] := 1; V^.FV[1] := 0; V^.FV[2] := 0; V^.FV[3] := 0;
  V^.PV := V^.FV;
  V^.Mask := $3F; V^.Flags := 0; V^.OS := $40004; V^.FType := 1; V^.SubType := 0;
  V^.NB := 1;
  V^.B[1].Lang := '040C04E4';
  V^.B[1].NV := 8;
  V^.B[1].Key[1] := 'CompanyName'; V^.B[1].Val[1] := 'Ma soci'#130't'#130;
  V^.B[1].Key[2] := 'FileDescription'; V^.B[1].Val[2] := 'Application';
  V^.B[1].Key[3] := 'FileVersion'; V^.B[1].Val[3] := '1.0.0.0';
  V^.B[1].Key[4] := 'InternalName'; V^.B[1].Val[4] := 'APP';
  V^.B[1].Key[5] := 'LegalCopyright'; V^.B[1].Val[5] := 'Copyright (C) 2026';
  V^.B[1].Key[6] := 'OriginalFilename'; V^.B[1].Val[6] := 'APP.EXE';
  V^.B[1].Key[7] := 'ProductName'; V^.B[1].Val[7] := 'Application';
  V^.B[1].Key[8] := 'ProductVersion'; V^.B[1].Val[8] := '1.0.0.0';
  V^.NTr := 1;
  V^.Tr[1] := ($040C Shl 16) Or 1252;
End;

{ nouvelle ressource d'un type, avec un contenu de depart }
Function ResCreate(T : LongInt; Const TN : String) : PRes;
Var R : PRes; G : PImgGrp;
Begin
  R := ResNew(T);
  R^.TName := TN;
  R^.Id := NextResId(T);
  Case T Of
    RT_DIALOG :
      Begin
        R^.Dlg := DlgNew;
        DlgDefault(R^.Dlg);
      End;
    RT_MENU :
      Begin
        R^.Mnu := MnuNew;
        MnuDefault(R^.Mnu);
      End;
    RT_STRING :
      Begin
        R^.Str := StrNew;
        Dummy := Ord(StrAdd(R^.Str, 1, '', 'Cha'#140'ne'));
      End;
    RT_ACCELERATOR :
      Begin
        R^.Acc := AccNew;
        R^.Acc^.N := 1;
        R^.Acc^.A[1].Key := Ord('O'); R^.Acc^.A[1].Flags := FVIRTKEY Or FCONTROL; R^.Acc^.A[1].Id := 102;
      End;
    RT_VERSION :
      Begin
        R^.Ver := VerNew;
        VerDefault(R^.Ver);
      End;
    RT_BITMAP, RT_GROUP_ICON, RT_GROUP_CURSOR, RT_ANICURSOR :
      Begin
        Case T Of
          RT_BITMAP : G := GrpNew(1);
          RT_GROUP_ICON : G := GrpNew(2);
          RT_GROUP_CURSOR : G := GrpNew(3);
        Else
          G := GrpNew(4);
        End;
        R^.Img := G;
        G^.N := 1;
        If T = RT_BITMAP Then
        Begin
          G^.Im[1].Bpp := 4;
          ImgDefPal(G^.Im[1]);
          Dummy := Ord(ImgAlloc(G^.Im[1], 64, 64, 4, 15, 0));
        End
        Else If T = RT_GROUP_ICON Then
        Begin
          G^.Im[1].Bpp := 4;
          ImgDefPal(G^.Im[1]);
          Dummy := Ord(ImgAlloc(G^.Im[1], 32, 32, 4, 0, 1));
        End
        Else
        Begin
          G^.Im[1].Bpp := 1;
          ImgDefPal(G^.Im[1]);
          Dummy := Ord(ImgAlloc(G^.Im[1], 32, 32, 1, 0, 1));
        End;
      End;
  Else
    Begin
      R^.RawLen := 0;
      R^.Raw := AllocB(16);
    End;
  End;
  ResCreate := R;
End;

{ ==================================================================== }
{ Images : DIB, .BMP, .ICO, .CUR, .ANI (TODO 11, 12, 13)                }
{ ==================================================================== }

Function Pow2(B : LongInt) : LongInt;
Begin
  If B >= 16 Then Pow2 := 0 Else Pow2 := 1 Shl B;
End;

Function DibStride(W, Bpp : LongInt) : LongInt;
Begin
  DibStride := ((W * Bpp + 31) Div 32) * 4;
End;

{ decompression RLE8 (Bpp 8) ou RLE4 (Bpp 4) vers des index }
Procedure DibRle(Var I : TImage; O, L, Bpp : LongInt);
Var X, Y, C, V, N, K, E : LongInt;
Begin
  X := 0; Y := I.H - 1;
  E := O + L;
  While (O + 1 < E) And (Y >= 0) Do
  Begin
    N := IB(O); V := IB(O + 1);
    O := O + 2;
    If N > 0 Then
    Begin
      For K := 0 To N - 1 Do
      Begin
        If Bpp = 8 Then C := V
        Else If (K And 1) = 0 Then C := V Shr 4 Else C := V And 15;
        If (X < I.W) And (Y >= 0) Then I.Pix^[Y * I.W + X] := C;
        Inc(X);
      End;
    End
    Else If V = 0 Then
    Begin
      X := 0; Dec(Y);
    End
    Else If V = 1 Then Break
    Else If V = 2 Then
    Begin
      X := X + IB(O); Y := Y - IB(O + 1);
      O := O + 2;
    End
    Else
    Begin
      N := V;
      For K := 0 To N - 1 Do
      Begin
        If Bpp = 8 Then C := IB(O + K)
        Else If (K And 1) = 0 Then C := IB(O + K Div 2) Shr 4 Else C := IB(O + K Div 2) And 15;
        If (X < I.W) And (Y >= 0) Then I.Pix^[Y * I.W + X] := C;
        Inc(X);
      End;
      If Bpp = 8 Then K := N Else K := (N + 1) Div 2;
      O := O + K;
      If (K And 1) <> 0 Then Inc(O);
    End;
  End;
End;

{ lecture d'un DIB de InP[O..O+L) ; Icon : hauteur doublee et masque AND }
Function DibRead(O, L : LongInt; Icon : Boolean; Var I : TImage) : Boolean;
Var Hs, W, H, Bpp, Comp, Cu, NP, K, X, Y, St, P, V, Row, MSt, Pe, R, G, B : LongInt;
    TopDown : Boolean; Bf : Array[0..2] Of LongInt;
Begin
  DibRead := False;
  ImgFree(I);
  If L < 12 Then Exit;
  { image PNG (icones de Windows Vista) : gardee telle quelle }
  If (IB(O) = $89) And (IB(O + 1) = $50) And (IB(O + 2) = $4E) And (IB(O + 3) = $47) Then
  Begin
    I.W := BEL(O + 16); I.H := BEL(O + 20); I.Bpp := 32; I.NPal := 0;
    I.Raw := AllocB(L);
    MoveB(InP, O, I.Raw, 0, L);
    I.RawLen := L;
    DibRead := True;
    Exit;
  End;
  Hs := IL(O);
  Comp := 0; Cu := 0; Pe := 4;
  I.DibHs := Hs; I.DibCu := 0; I.DibCi := 0; I.DibXp := 0; I.DibYp := 0; I.DibSz := 0;
  If Hs = 12 Then
  Begin
    W := IW(O + 4); H := S16(IW(O + 6)); Bpp := IW(O + 10); Pe := 3;
  End
  Else If Hs >= 40 Then
  Begin
    W := IL(O + 4); H := IL(O + 8); Bpp := IW(O + 14); Comp := IL(O + 16);
    I.DibSz := IL(O + 20); I.DibXp := IL(O + 24); I.DibYp := IL(O + 28);
    Cu := IL(O + 32); I.DibCi := IL(O + 36); I.DibCu := Cu;
  End
  Else Exit;
  TopDown := H < 0;
  If TopDown Then H := -H;
  If Icon Then H := H Div 2;
  If Not (Bpp In [1, 4, 8, 16, 24, 32]) Then Exit;
  If (W < 1) Or (H < 1) Or (W > 1024) Or (H > 1024) Then Exit;
  If Bpp <= 8 Then
  Begin
    NP := Cu;
    If (NP = 0) Or (NP > Pow2(Bpp)) Then NP := Pow2(Bpp);
  End
  Else NP := 0;
  If Bpp = 16 Then V := 24 Else V := Bpp;
  If Not ImgAlloc(I, W, H, V, 0, 0) Then Exit;
  I.DibHs := Hs; I.DibCu := Cu;
  I.NPal := NP;
  P := O + Hs;
  Bf[0] := $7C00; Bf[1] := $3E0; Bf[2] := $1F;
  If (Comp = 3) And (Hs = 40) Then
  Begin
    Bf[0] := IL(P); Bf[1] := IL(P + 4); Bf[2] := IL(P + 8);
    P := P + 12;
  End
  Else If Comp = 3 Then
  Begin
    Bf[0] := IL(O + 40); Bf[1] := IL(O + 44); Bf[2] := IL(O + 48);
  End;
  For K := 0 To NP - 1 Do
  Begin
    I.Pal[K] := (IB(P + 2) Shl 16) Or (IB(P + 1) Shl 8) Or IB(P);
    P := P + Pe;
  End;
  St := DibStride(W, Bpp);
  If (Comp = 1) Or (Comp = 2) Then
  Begin
    DibRle(I, P, O + L - P, Bpp);
    DibRead := True;
    Exit;
  End;
  For Y := 0 To H - 1 Do
  Begin
    If TopDown Then Row := Y Else Row := H - 1 - Y;
    For X := 0 To W - 1 Do
    Begin
      Case Bpp Of
        1 : V := (IB(P + X Shr 3) Shr (7 - (X And 7))) And 1;
        4 : If (X And 1) = 0 Then V := IB(P + X Shr 1) Shr 4 Else V := IB(P + X Shr 1) And 15;
        8 : V := IB(P + X);
        16 :
          Begin
            V := IW(P + X * 2);
            If Bf[1] = $7E0 Then
            Begin
              R := (V Shr 11) And 31; G := (V Shr 5) And 63; B := V And 31;
              V := ((R * 255 Div 31) Shl 16) Or ((G * 255 Div 63) Shl 8) Or (B * 255 Div 31);
            End
            Else
            Begin
              R := (V Shr 10) And 31; G := (V Shr 5) And 31; B := V And 31;
              V := ((R * 255 Div 31) Shl 16) Or ((G * 255 Div 31) Shl 8) Or (B * 255 Div 31);
            End;
          End;
        24 : V := (IB(P + X * 3 + 2) Shl 16) Or (IB(P + X * 3 + 1) Shl 8) Or IB(P + X * 3);
        32 : V := IL(P + X * 4);
      End;
      I.Pix^[Row * W + X] := V;
    End;
    P := P + St;
  End;
  If Icon Then
  Begin
    MSt := DibStride(W, 1);
    For Y := 0 To H - 1 Do
    Begin
      If TopDown Then Row := Y Else Row := H - 1 - Y;
      If P + MSt <= O + L Then
        For X := 0 To W - 1 Do I.Msk^[Row * W + X] := (IB(P + X Shr 3) Shr (7 - (X And 7))) And 1;
      P := P + MSt;
    End;
  End;
  DibRead := True;
End;

{ taille des donnees de points d'un DIB }
Function DibBits(Const I : TImage; Icon : Boolean) : LongInt;
Var N : LongInt;
Begin
  N := DibStride(I.W, I.Bpp) * I.H;
  If Icon Then N := N + DibStride(I.W, 1) * I.H;
  DibBits := N;
End;

Procedure DibWrite(Var B : TBuf; Const I : TImage; Icon : Boolean);
Var X, Y, St, V, Acc, K, Row, Cu, MSt : LongInt;
Begin
  If I.Raw <> Nil Then
  Begin
    BBytes(B, I.Raw, I.RawLen);
    Exit;
  End;
  If I.DibHs = 12 Then
  Begin
    BLong(B, 12); BWord(B, I.W);
    If Icon Then BWord(B, I.H * 2) Else BWord(B, I.H);
    BWord(B, 1); BWord(B, I.Bpp);
    For K := 0 To I.NPal - 1 Do
    Begin
      BByte(B, I.Pal[K]); BByte(B, I.Pal[K] Shr 8); BByte(B, I.Pal[K] Shr 16);
    End;
  End
  Else
  Begin
    BLong(B, 40); BLong(B, I.W);
    If Icon Then BLong(B, I.H * 2) Else BLong(B, I.H);
    BWord(B, 1); BWord(B, I.Bpp); BLong(B, 0);
    If I.DibSz <> 0 Then BLong(B, DibBits(I, Icon)) Else BLong(B, 0);
    BLong(B, I.DibXp); BLong(B, I.DibYp);
    Cu := I.DibCu;
    If I.Bpp > 8 Then Cu := 0
    Else If Not ((Cu = I.NPal) Or ((Cu = 0) And (I.NPal = Pow2(I.Bpp)))) Then Cu := I.NPal;
    BLong(B, Cu); BLong(B, I.DibCi);
    For K := 0 To I.NPal - 1 Do
    Begin
      BByte(B, I.Pal[K]); BByte(B, I.Pal[K] Shr 8); BByte(B, I.Pal[K] Shr 16); BByte(B, 0);
    End;
  End;
  St := DibStride(I.W, I.Bpp);
  For Y := 0 To I.H - 1 Do
  Begin
    Row := I.H - 1 - Y;
    K := B.N;
    Acc := 0;
    For X := 0 To I.W - 1 Do
    Begin
      V := I.Pix^[Row * I.W + X];
      Case I.Bpp Of
        1 :
          Begin
            Acc := (Acc Shl 1) Or (V And 1);
            If (X And 7) = 7 Then
            Begin
              BByte(B, Acc);
              Acc := 0;
            End;
          End;
        4 :
          Begin
            Acc := (Acc Shl 4) Or (V And 15);
            If (X And 1) = 1 Then
            Begin
              BByte(B, Acc);
              Acc := 0;
            End;
          End;
        8 : BByte(B, V);
        24 :
          Begin
            BByte(B, V); BByte(B, V Shr 8); BByte(B, V Shr 16);
          End;
        32 : BLong(B, V);
      End;
    End;
    If (I.Bpp = 1) And ((I.W And 7) <> 0) Then BByte(B, Acc Shl (8 - (I.W And 7)));
    If (I.Bpp = 4) And ((I.W And 1) <> 0) Then BByte(B, Acc Shl 4);
    While B.N - K < St Do BByte(B, 0);
  End;
  If Icon Then
  Begin
    MSt := DibStride(I.W, 1);
    For Y := 0 To I.H - 1 Do
    Begin
      Row := I.H - 1 - Y;
      K := B.N;
      Acc := 0;
      For X := 0 To I.W - 1 Do
      Begin
        If I.Msk <> Nil Then Acc := (Acc Shl 1) Or (I.Msk^[Row * I.W + X] And 1) Else Acc := Acc Shl 1;
        If (X And 7) = 7 Then
        Begin
          BByte(B, Acc);
          Acc := 0;
        End;
      End;
      If (I.W And 7) <> 0 Then BByte(B, Acc Shl (8 - (I.W And 7)));
      While B.N - K < MSt Do BByte(B, 0);
    End;
  End;
End;

{ --- fichier .BMP --- }

Function BmpRead(P : PBytes; N : LongInt; Var I : TImage) : Boolean;
Begin
  PushIn(P, N);
  If (IB(0) = Ord('B')) And (IB(1) = Ord('M')) Then BmpRead := DibRead(14, N - 14, False, I)
  Else BmpRead := DibRead(0, N, False, I);
  PopIn;
End;

Procedure BmpWrite(Var B : TBuf; Const I : TImage);
Var Off : LongInt;
Begin
  BByte(B, Ord('B')); BByte(B, Ord('M'));
  BLong(B, 0); BLong(B, 0); BLong(B, 0);
  Off := B.N;
  DibWrite(B, I, False);
  BPutL(B, 2, B.N);
  If I.DibHs = 12 Then BPutL(B, 10, 14 + 12 + I.NPal * 3) Else BPutL(B, 10, 14 + 40 + I.NPal * 4);
  If Off = 0 Then ;
End;

{ --- fichier .ICO / .CUR --- }

Function IcoRead(P : PBytes; N : LongInt; G : PImgGrp) : Boolean;
Var Typ, Cnt, K, E, Sz, Of_ : LongInt;
Begin
  IcoRead := False;
  PushIn(P, N);
  Typ := IW(2); Cnt := IW(4);
  If (IW(0) = 0) And ((Typ = 1) Or (Typ = 2)) And (Cnt >= 1) And (6 + Cnt * 16 <= N) Then
  Begin
    G^.N := 0;
    For K := 0 To Cnt - 1 Do
      If G^.N < MaxImg Then
      Begin
        E := 6 + K * 16;
        Sz := IL(E + 8); Of_ := IL(E + 12);
        If (Of_ > 0) And (Of_ + Sz <= N) Then
        Begin
          Inc(G^.N);
          ImgInit(G^.Im[G^.N]);
          If DibRead(Of_, Sz, True, G^.Im[G^.N]) Then
          Begin
            If Typ = 2 Then
            Begin
              G^.Im[G^.N].HotX := IW(E + 4); G^.Im[G^.N].HotY := IW(E + 6);
            End;
          End
          Else Dec(G^.N);
        End;
      End;
    IcoRead := G^.N > 0;
  End;
  PopIn;
End;

Procedure IcoWrite(Var B : TBuf; G : PImgGrp; Cursor : Boolean);
Var K, Base, Ofs : LongInt; T : TBuf; Im : ^TImage;
Begin
  BWord(B, 0);
  If Cursor Then BWord(B, 2) Else BWord(B, 1);
  BWord(B, G^.N);
  Base := B.N;
  For K := 1 To G^.N * 16 Do BByte(B, 0);
  For K := 1 To G^.N Do
  Begin
    Im := @G^.Im[K];
    BInit(T);
    DibWrite(T, Im^, True);
    Ofs := Base + (K - 1) * 16;
    B.P^[Ofs] := Im^.W And 255; B.P^[Ofs + 1] := Im^.H And 255;
    If Im^.Bpp < 8 Then B.P^[Ofs + 2] := Pow2(Im^.Bpp) Else B.P^[Ofs + 2] := 0;
    B.P^[Ofs + 3] := 0;
    If Cursor Then
    Begin
      BPutW(B, Ofs + 4, Im^.HotX); BPutW(B, Ofs + 6, Im^.HotY);
    End
    Else
    Begin
      BPutW(B, Ofs + 4, 1); BPutW(B, Ofs + 6, Im^.Bpp);
    End;
    BPutL(B, Ofs + 8, T.N); BPutL(B, Ofs + 12, B.N);
    BBytes(B, T.P, T.N);
    BDone(T);
  End;
End;

{ --- fichier .ANI (RIFF ACON) --- }

Function AniRead(P : PBytes; N : LongInt; G : PImgGrp) : Boolean;
Var O, E, Id, Sz, Q, QE, F, FN : LongInt; T : PImgGrp;
Begin
  AniRead := False;
  PushIn(P, N);
  If (IL(0) = $46464952) And (IL(8) = $4E4F4341) Then { RIFF ACON }
  Begin
    G^.N := 0;
    O := 12; E := MinI(N, 8 + IL(4));
    While O + 8 <= E Do
    Begin
      Id := IL(O); Sz := IL(O + 4);
      If Id = $68696E61 Then { anih }
      Begin
        If IL(O + 8 + 28) > 0 Then G^.Rate := IL(O + 8 + 28);
      End
      Else If (Id = $5453494C) And (IL(O + 8) = $6D617266) Then { LIST fram }
      Begin
        Q := O + 12; QE := O + 8 + Sz;
        While Q + 8 <= QE Do
        Begin
          F := IL(Q + 4);
          If (IL(Q) = $6E6F6369) And (G^.N < MaxImg) Then { icon }
          Begin
            T := GrpNew(3);
            If IcoRead(@P^[Q + 8], MinI(F, N - Q - 8), T) And (T^.N > 0) Then
            Begin
              Inc(G^.N);
              ImgCopy(T^.Im[1], G^.Im[G^.N]);
            End;
            For FN := 1 To MaxImg Do ImgFree(T^.Im[FN]);
            FreeMem(T, SizeOf(TImgGrp));
          End;
          Q := Q + 8 + F + (F And 1);
        End;
      End;
      O := O + 8 + Sz + (Sz And 1);
    End;
    AniRead := G^.N > 0;
  End;
  PopIn;
End;

Procedure AniWrite(Var B : TBuf; G : PImgGrp);
Var K, LP, CP : LongInt; T : TBuf; One : PImgGrp;
Begin
  BLong(B, $46464952); BLong(B, 0); BLong(B, $4E4F4341);
  BLong(B, $68696E61); BLong(B, 36);
  BLong(B, 36); BLong(B, G^.N); BLong(B, G^.N); BLong(B, 0); BLong(B, 0); BLong(B, 0); BLong(B, 0);
  BLong(B, G^.Rate); BLong(B, 1);
  BLong(B, $5453494C); LP := B.N; BLong(B, 0); BLong(B, $6D617266);
  One := GrpNew(3);
  For K := 1 To G^.N Do
  Begin
    One^.N := 1;
    One^.Im[1] := G^.Im[K];
    BInit(T);
    IcoWrite(T, One, G^.Kind = 4);
    BLong(B, $6E6F6369); CP := T.N; BLong(B, CP);
    BBytes(B, T.P, T.N);
    If (CP And 1) <> 0 Then BByte(B, 0);
    BDone(T);
  End;
  ImgInit(One^.Im[1]);
  FreeMem(One, SizeOf(TImgGrp));
  BPutL(B, LP, B.N - LP - 4);
  BPutL(B, 4, B.N - 8);
End;

{ --- operations de dessin (editeur d'images et essais) --- }

Procedure ImgPut(Var I : TImage; X, Y, C, M : LongInt);
Begin
  If (I.Pix = Nil) Or (X < 0) Or (Y < 0) Or (X >= I.W) Or (Y >= I.H) Then Exit;
  I.Pix^[Y * I.W + X] := C;
  If I.Msk <> Nil Then I.Msk^[Y * I.W + X] := M;
End;

Function ImgGet(Const I : TImage; X, Y : LongInt) : LongInt;
Begin
  If (I.Pix = Nil) Or (X < 0) Or (Y < 0) Or (X >= I.W) Or (Y >= I.H) Then ImgGet := -1
  Else ImgGet := I.Pix^[Y * I.W + X];
End;

Function ImgMsk(Const I : TImage; X, Y : LongInt) : LongInt;
Begin
  If (I.Msk = Nil) Or (X < 0) Or (Y < 0) Or (X >= I.W) Or (Y >= I.H) Then ImgMsk := 0
  Else ImgMsk := I.Msk^[Y * I.W + X];
End;

Procedure ImgLine(Var I : TImage; X1, Y1, X2, Y2, C, M : LongInt);
Var Dx, Dy, Sx, Sy, E, E2 : LongInt;
Begin
  Dx := Abs(X2 - X1); Dy := -Abs(Y2 - Y1);
  If X1 < X2 Then Sx := 1 Else Sx := -1;
  If Y1 < Y2 Then Sy := 1 Else Sy := -1;
  E := Dx + Dy;
  While True Do
  Begin
    ImgPut(I, X1, Y1, C, M);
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

Procedure ImgRect(Var I : TImage; X1, Y1, X2, Y2, C, M : LongInt; Fill : Boolean);
Var X, Y, T : LongInt;
Begin
  If X1 > X2 Then Begin T := X1; X1 := X2; X2 := T; End;
  If Y1 > Y2 Then Begin T := Y1; Y1 := Y2; Y2 := T; End;
  For Y := Y1 To Y2 Do
    For X := X1 To X2 Do
      If Fill Or (X = X1) Or (X = X2) Or (Y = Y1) Or (Y = Y2) Then ImgPut(I, X, Y, C, M);
End;

{ ellipse inscrite dans le rectangle (X1,Y1)-(X2,Y2) }
Procedure ImgEllipse(Var I : TImage; X1, Y1, X2, Y2, C, M : LongInt; Fill : Boolean);
Var A, B, Cx2, Cy2, X, Y, T, L, R, PL, PR, Y0 : LongInt; Q : Real;
Begin
  If X1 > X2 Then Begin T := X1; X1 := X2; X2 := T; End;
  If Y1 > Y2 Then Begin T := Y1; Y1 := Y2; Y2 := T; End;
  A := X2 - X1; B := Y2 - Y1;
  Cx2 := X1 + X2; Cy2 := Y1 + Y2;
  If (A = 0) Or (B = 0) Then
  Begin
    ImgRect(I, X1, Y1, X2, Y2, C, M, True);
    Exit;
  End;
  PL := -1; PR := -1;
  For Y := Y1 To Y2 Do
  Begin
    { demi-largeur a la rangee Y }
    Q := 1.0 - Sqr((2.0 * Y - Cy2) / B);
    If Q < 0 Then Q := 0;
    T := Round(A * Sqrt(Q) / 2.0);
    L := (Cx2 Div 2) - T; R := (Cx2 + 1) Div 2 + T;
    If (Cx2 And 1) = 0 Then R := (Cx2 Div 2) + T;
    If Fill Then
    Begin
      For X := L To R Do ImgPut(I, X, Y, C, M);
    End
    Else
    Begin
      ImgPut(I, L, Y, C, M); ImgPut(I, R, Y, C, M);
      If PL >= 0 Then
      Begin
        If L < PL Then For X := L To PL - 1 Do ImgPut(I, X, Y, C, M)
        Else For X := PL + 1 To L - 1 Do ImgPut(I, X, Y - 1, C, M);
        If R > PR Then For X := PR + 1 To R Do ImgPut(I, X, Y, C, M)
        Else For X := R + 1 To PR - 1 Do ImgPut(I, X, Y - 1, C, M);
      End;
    End;
    PL := L; PR := R;
  End;
  Y0 := Y1;
  If Y0 = 0 Then ;
End;

{ remplissage de la zone de meme couleur (et meme masque) }
Procedure ImgFill(Var I : TImage; X, Y, C, M : LongInt);
Var Stk : PLongs; Sp, Cap, Old, OldM, P, XX, YY : LongInt;
Begin
  If (I.Pix = Nil) Or (X < 0) Or (Y < 0) Or (X >= I.W) Or (Y >= I.H) Then Exit;
  Old := I.Pix^[Y * I.W + X]; OldM := ImgMsk(I, X, Y);
  If (Old = C) And (OldM = M) Then Exit;
  Cap := I.W * I.H + 16;
  GetMem(Stk, Cap * 4);
  Sp := 0;
  Stk^[Sp] := Y * I.W + X; Inc(Sp);
  While Sp > 0 Do
  Begin
    Dec(Sp);
    P := Stk^[Sp];
    XX := P Mod I.W; YY := P Div I.W;
    If (I.Pix^[P] = Old) And (ImgMsk(I, XX, YY) = OldM) Then
    Begin
      I.Pix^[P] := C;
      If I.Msk <> Nil Then I.Msk^[P] := M;
      If (XX > 0) And (Sp < Cap) Then Begin Stk^[Sp] := P - 1; Inc(Sp); End;
      If (XX < I.W - 1) And (Sp < Cap) Then Begin Stk^[Sp] := P + 1; Inc(Sp); End;
      If (YY > 0) And (Sp < Cap) Then Begin Stk^[Sp] := P - I.W; Inc(Sp); End;
      If (YY < I.H - 1) And (Sp < Cap) Then Begin Stk^[Sp] := P + I.W; Inc(Sp); End;
    End;
  End;
  FreeMem(Stk, Cap * 4);
End;

{ retourne horizontalement (H) ou verticalement le rectangle donne }
Procedure ImgFlip(Var I : TImage; X1, Y1, X2, Y2 : LongInt; Horiz : Boolean);
Var X, Y, A, B, T : LongInt;
Begin
  If I.Pix = Nil Then Exit;
  For Y := Y1 To Y2 Do
    For X := X1 To X2 Do
    Begin
      If Horiz Then
      Begin
        If X >= X1 + (X2 - X1 + 1) Div 2 Then Continue;
        A := Y * I.W + X; B := Y * I.W + (X2 - (X - X1));
      End
      Else
      Begin
        If Y >= Y1 + (Y2 - Y1 + 1) Div 2 Then Continue;
        A := Y * I.W + X; B := (Y2 - (Y - Y1)) * I.W + X;
      End;
      T := I.Pix^[A]; I.Pix^[A] := I.Pix^[B]; I.Pix^[B] := T;
      If I.Msk <> Nil Then
      Begin
        T := I.Msk^[A]; I.Msk^[A] := I.Msk^[B]; I.Msk^[B] := T;
      End;
    End;
End;

{ nouvelle taille (au plus proche), Rot : rotation de 90 degres a droite }
Procedure ImgResize(Var I : TImage; W, H : LongInt; Rot : Boolean);
Var N : TImage; X, Y, SX, SY : LongInt;
Begin
  If I.Pix = Nil Then Exit;
  ImgInit(N);
  N := I;
  N.Pix := Nil; N.Msk := Nil; N.Raw := Nil;
  If Rot Then
  Begin
    W := I.H; H := I.W;
  End;
  If Not ImgAlloc(N, W, H, I.Bpp, 0, 0) Then Exit;
  For Y := 0 To H - 1 Do
    For X := 0 To W - 1 Do
    Begin
      If Rot Then
      Begin
        SX := Y; SY := I.H - 1 - X;
      End
      Else
      Begin
        SX := X * I.W Div W; SY := Y * I.H Div H;
      End;
      N.Pix^[Y * W + X] := I.Pix^[SY * I.W + SX];
      N.Msk^[Y * W + X] := ImgMsk(I, SX, SY);
    End;
  ImgFree(I);
  I := N;
End;

{ inverse les couleurs (index : complement dans la palette) }
Procedure ImgInvert(Var I : TImage; X1, Y1, X2, Y2 : LongInt);
Var X, Y, P : LongInt;
Begin
  If I.Pix = Nil Then Exit;
  For Y := Y1 To Y2 Do
    For X := X1 To X2 Do
    Begin
      P := Y * I.W + X;
      If I.Bpp <= 8 Then I.Pix^[P] := PalNear(I, (Not ImgRGB(I, X, Y)) And $FFFFFF)
      Else I.Pix^[P] := (I.Pix^[P] And Not $FFFFFF) Or ((Not I.Pix^[P]) And $FFFFFF);
    End;
End;

{ change le nombre de bits par point (couleurs ramenees a la nouvelle palette) }
Procedure ImgSetBpp(Var I : TImage; Bpp : LongInt);
Var Old : TImage; X, Y : LongInt;
Begin
  If (I.Pix = Nil) Or (I.Bpp = Bpp) Then Exit;
  ImgInit(Old);
  ImgCopy(I, Old);
  I.Bpp := Bpp;
  ImgDefPal(I);
  I.DibCu := 0;
  For Y := 0 To I.H - 1 Do
    For X := 0 To I.W - 1 Do
      If Bpp <= 8 Then I.Pix^[Y * I.W + X] := PalNear(I, ImgRGB(Old, X, Y))
      Else If Bpp = 32 Then I.Pix^[Y * I.W + X] := ImgRGB(Old, X, Y) Or $FF000000
      Else I.Pix^[Y * I.W + X] := ImgRGB(Old, X, Y);
  ImgFree(Old);
End;

{ somme de controle d'une image (essais) }
Function ImgSum(Const I : TImage) : LongInt;
Var K, S : LongInt;
Begin
  S := I.W * 7 + I.H * 13 + I.Bpp;
  If I.Pix <> Nil Then
    For K := 0 To I.W * I.H - 1 Do S := (S * 31 + I.Pix^[K] + ImgMsk(I, K Mod I.W, K Div I.W) * 5) And $FFFFFFF;
  ImgSum := S;
End;

{ ==================================================================== }
{ Donnees binaires des ressources (.RES 16 et 32 bits ; TODO 07, 08)    }
{ ==================================================================== }

{ classe predefinie d'un nom ("BUTTON"...) ou 0 }
Function ClsOfName(Const S : String) : LongInt;
Var U : String;
Begin
  U := UpStr(S);
  If U = 'BUTTON' Then ClsOfName := CL_BUTTON
  Else If U = 'EDIT' Then ClsOfName := CL_EDIT
  Else If U = 'STATIC' Then ClsOfName := CL_STATIC
  Else If U = 'LISTBOX' Then ClsOfName := CL_LISTBOX
  Else If U = 'SCROLLBAR' Then ClsOfName := CL_SCROLLBAR
  Else If U = 'COMBOBOX' Then ClsOfName := CL_COMBOBOX
  Else ClsOfName := 0;
End;

Function ClsText(Const C : TCtl) : String;
Begin
  Case C.Cls Of
    CL_BUTTON : ClsText := 'Button';
    CL_EDIT : ClsText := 'Edit';
    CL_STATIC : ClsText := 'Static';
    CL_LISTBOX : ClsText := 'ListBox';
    CL_SCROLLBAR : ClsText := 'ScrollBar';
    CL_COMBOBOX : ClsText := 'ComboBox';
  Else
    ClsText := C.ClsName;
  End;
End;

{ --- ecriture --- }

Procedure BNameOrd(Var B : TBuf; Ord_ : LongInt; Const S : String; W32 : Boolean);
Begin
  If W32 Then
  Begin
    If Ord_ >= 0 Then
    Begin
      BWord(B, $FFFF); BWord(B, Ord_);
    End
    Else BWStr(B, S);
  End
  Else
  Begin
    If Ord_ >= 0 Then
    Begin
      BByte(B, $FF); BWord(B, Ord_);
    End
    Else BZStr(B, S, True);
  End;
End;

Procedure EncDialog(Var B : TBuf; D : PDialog; W32 : Boolean);
Var K : LongInt; C : ^TCtl; Ex : Boolean;
Begin
  Ex := D^.Ex And W32;
  If Ex Then
  Begin
    BWord(B, 1); BWord(B, $FFFF); BLong(B, D^.HelpId); BLong(B, D^.ExStyle); BLong(B, D^.Style);
    BWord(B, D^.N);
  End
  Else If W32 Then
  Begin
    BLong(B, D^.Style); BLong(B, D^.ExStyle); BWord(B, D^.N);
  End
  Else
  Begin
    BLong(B, D^.Style); BByte(B, D^.N);
  End;
  BWord(B, D^.X); BWord(B, D^.Y); BWord(B, D^.W); BWord(B, D^.H);
  { menu, classe, titre }
  If D^.MenuOrd >= 0 Then BNameOrd(B, D^.MenuOrd, '', W32)
  Else If D^.MenuName <> '' Then BNameOrd(B, -1, UpStr(D^.MenuName), W32)
  Else If W32 Then BWord(B, 0) Else BByte(B, 0);
  If D^.ClassName <> '' Then BNameOrd(B, -1, D^.ClassName, W32)
  Else If W32 Then BWord(B, 0) Else BByte(B, 0);
  If W32 Then BWStr(B, D^.Caption) Else BZStr(B, D^.Caption, True);
  If (D^.Style And DS_SETFONT) <> 0 Then
  Begin
    BWord(B, D^.FontSize);
    If Ex Then
    Begin
      BWord(B, D^.Weight); BByte(B, D^.Italic); BByte(B, D^.Charset);
    End;
    If W32 Then BWStr(B, D^.FontName) Else BZStr(B, D^.FontName, True);
  End;
  For K := 1 To D^.N Do
  Begin
    C := @D^.C[K];
    If W32 Then BAlign(B, 4);
    If Ex Then
    Begin
      BLong(B, C^.HelpId); BLong(B, C^.ExStyle); BLong(B, C^.Style);
    End
    Else If W32 Then
    Begin
      BLong(B, C^.Style); BLong(B, C^.ExStyle);
    End;
    BWord(B, C^.X); BWord(B, C^.Y); BWord(B, C^.W); BWord(B, C^.H);
    If Ex Then BLong(B, C^.Id) Else BWord(B, C^.Id);
    If Not W32 Then
    Begin
      BLong(B, C^.Style);
      If C^.Cls <> 0 Then BByte(B, C^.Cls) Else BZStr(B, C^.ClsName, True);
      If C^.TextOrd >= 0 Then BNameOrd(B, C^.TextOrd, '', False) Else BZStr(B, C^.Text, True);
      BByte(B, 0);
    End
    Else
    Begin
      If C^.Cls <> 0 Then BNameOrd(B, C^.Cls, '', True) Else BWStr(B, C^.ClsName);
      If C^.TextOrd >= 0 Then BNameOrd(B, C^.TextOrd, '', True) Else BWStr(B, C^.Text);
      BWord(B, 0);
    End;
  End;
End;

{ dernier article de son niveau ? }
Function MLast(M : PMenu; I : LongInt) : Boolean;
Var J : LongInt;
Begin
  MLast := True;
  For J := I + 1 To M^.N Do
  Begin
    If M^.M[J].Level < M^.M[I].Level Then Exit;
    If M^.M[J].Level = M^.M[I].Level Then
    Begin
      MLast := False;
      Exit;
    End;
  End;
End;

{ le menu deroulant I a-t-il des articles ? }
Function MHasKids(M : PMenu; I : LongInt) : Boolean;
Begin
  MHasKids := (I < M^.N) And (M^.M[I + 1].Level > M^.M[I].Level);
End;

Procedure EncMenu(Var B : TBuf; M : PMenu; W32 : Boolean);
Var K, F : LongInt;
Begin
  BWord(B, 0); BWord(B, 0);
  For K := 1 To M^.N Do
  Begin
    F := M^.M[K].Flags And Not (MF_END Or MF_SEP);
    If ((F And MF_POPUP) <> 0) And Not MHasKids(M, K) Then F := F And Not MF_POPUP;
    If MLast(M, K) Then F := F Or MF_END;
    BWord(B, F);
    If (F And MF_POPUP) = 0 Then
    Begin
      If (M^.M[K].Flags And MF_SEP) <> 0 Then BWord(B, 0) Else BWord(B, M^.M[K].Id);
    End;
    If (M^.M[K].Flags And MF_SEP) <> 0 Then
    Begin
      If W32 Then BWord(B, 0) Else BByte(B, 0);
    End
    Else If W32 Then BWStr(B, M^.M[K].Text) Else BZStr(B, M^.M[K].Text, True);
  End;
End;

Procedure EncStrBundle(Var B : TBuf; T : PStrTab; Bundle : LongInt; W32 : Boolean);
Var K, J, L, Q : LongInt; S : String;
Begin
  For K := 0 To 15 Do
  Begin
    J := StrFindId(T, (Bundle - 1) * 16 + K);
    If J > 0 Then S := T^.E[J]^.Text Else S := '';
    L := Length(S);
    If W32 Then
    Begin
      BWord(B, L);
      For Q := 1 To L Do BWord(B, OemToUni(Ord(S[Q])));
    End
    Else
    Begin
      BByte(B, L);
      For Q := 1 To L Do BByte(B, Ord(UniToAnsi(OemToUni(Ord(S[Q])))));
    End;
  End;
End;

Procedure EncAcc(Var B : TBuf; A : PAccTab; W32 : Boolean);
Var K, F : LongInt;
Begin
  For K := 1 To A^.N Do
  Begin
    F := A^.A[K].Flags And $7F;
    If K = A^.N Then F := F Or $80;
    If W32 Then
    Begin
      BWord(B, F); BWord(B, A^.A[K].Key); BWord(B, A^.A[K].Id); BWord(B, 0);
    End
    Else
    Begin
      BByte(B, F); BWord(B, A^.A[K].Key); BWord(B, A^.A[K].Id);
    End;
  End;
End;

Var
  VerBase : LongInt;   { debut des donnees (alignements de VS_VERSION_INFO) }

Function VNode(Var B : TBuf; Const Key : String; Typ : LongInt; W32 : Boolean) : LongInt;
Begin
  While ((B.N - VerBase) Mod 4) <> 0 Do BByte(B, 0);
  VNode := B.N;
  BWord(B, 0); BWord(B, 0);
  If W32 Then
  Begin
    BWord(B, Typ);
    BWStr(B, Key);
  End
  Else BZStr(B, Key, True);
  While ((B.N - VerBase) Mod 4) <> 0 Do BByte(B, 0);
End;

Procedure VEnd(Var B : TBuf; St : LongInt);
Begin
  BPutW(B, St, B.N - St);
End;

Procedure EncVer(Var B : TBuf; V : PVer; W32 : Boolean);
Var R, S1, S2, S3, K, J, P : LongInt;
Begin
  VerBase := B.N;
  R := VNode(B, 'VS_VERSION_INFO', 0, W32);
  BPutW(B, R + 2, 52);
  BLong(B, $FEEF04BD); BLong(B, $00010000);
  BLong(B, (V^.FV[0] Shl 16) Or (V^.FV[1] And $FFFF)); BLong(B, (V^.FV[2] Shl 16) Or (V^.FV[3] And $FFFF));
  BLong(B, (V^.PV[0] Shl 16) Or (V^.PV[1] And $FFFF)); BLong(B, (V^.PV[2] Shl 16) Or (V^.PV[3] And $FFFF));
  BLong(B, V^.Mask); BLong(B, V^.Flags); BLong(B, V^.OS); BLong(B, V^.FType); BLong(B, V^.SubType);
  BLong(B, 0); BLong(B, 0);
  If V^.NB > 0 Then
  Begin
    S1 := VNode(B, 'StringFileInfo', 1, W32);
    For K := 1 To V^.NB Do
    Begin
      S2 := VNode(B, V^.B[K].Lang, 1, W32);
      For J := 1 To V^.B[K].NV Do
      Begin
        S3 := VNode(B, V^.B[K].Key[J], 1, W32);
        P := B.N;
        If W32 Then
        Begin
          BWStr(B, V^.B[K].Val[J]);
          BPutW(B, S3 + 2, (B.N - P) Div 2);
        End
        Else
        Begin
          BZStr(B, V^.B[K].Val[J], True);
          BPutW(B, S3 + 2, B.N - P);
        End;
        VEnd(B, S3);
      End;
      VEnd(B, S2);
    End;
    VEnd(B, S1);
  End;
  If V^.NTr > 0 Then
  Begin
    S1 := VNode(B, 'VarFileInfo', 1, W32);
    S2 := VNode(B, 'Translation', 0, W32);
    BPutW(B, S2 + 2, V^.NTr * 4);
    For K := 1 To V^.NTr Do
    Begin
      BWord(B, V^.Tr[K] Shr 16); BWord(B, V^.Tr[K]);
    End;
    VEnd(B, S2);
    VEnd(B, S1);
  End;
  VEnd(B, R);
End;

{ --- lecture --- }

{ nom ou ordinal (dialogues) : Ord_ >= 0 si ordinal }
Procedure INameOrd(Var O : LongInt; W32 : Boolean; Var Ord_ : LongInt; Var S : String);
Begin
  Ord_ := -1; S := '';
  If W32 Then
  Begin
    If IW(O) = $FFFF Then
    Begin
      Ord_ := IW(O + 2);
      O := O + 4;
    End
    Else S := IWStr(O);
  End
  Else
  Begin
    If IB(O) = $FF Then
    Begin
      Ord_ := IW(O + 1);
      O := O + 3;
    End
    Else S := IZStr(O, True);
  End;
End;

Function DecDialog(O, L : LongInt; W32 : Boolean) : PDialog;
Var D : PDialog; E, N, K, Od : LongInt; S : String; C : ^TCtl; Ex : Boolean;
Begin
  D := DlgNew;
  E := O + L;
  Ex := W32 And (IW(O) = 1) And (IW(O + 2) = $FFFF);
  D^.Ex := Ex;
  If Ex Then
  Begin
    D^.HelpId := IL(O + 4); D^.ExStyle := IL(O + 8); D^.Style := IL(O + 12); N := IW(O + 16);
    O := O + 18;
  End
  Else If W32 Then
  Begin
    D^.Style := IL(O); D^.ExStyle := IL(O + 4); N := IW(O + 8);
    O := O + 10;
  End
  Else
  Begin
    D^.Style := IL(O); N := IB(O + 4);
    O := O + 5;
  End;
  D^.X := S16(IW(O)); D^.Y := S16(IW(O + 2)); D^.W := S16(IW(O + 4)); D^.H := S16(IW(O + 6));
  O := O + 8;
  If (W32 And (IW(O) = 0)) Or (Not W32 And (IB(O) = 0)) Then
  Begin
    If W32 Then O := O + 2 Else O := O + 1;
  End
  Else
  Begin
    INameOrd(O, W32, Od, S);
    D^.MenuOrd := Od; D^.MenuName := S;
  End;
  If (W32 And (IW(O) = 0)) Or (Not W32 And (IB(O) = 0)) Then
  Begin
    If W32 Then O := O + 2 Else O := O + 1;
  End
  Else
  Begin
    INameOrd(O, W32, Od, S);
    D^.ClassName := S;
  End;
  If W32 Then D^.Caption := IWStr(O) Else D^.Caption := IZStr(O, True);
  If (D^.Style And DS_SETFONT) <> 0 Then
  Begin
    D^.FontSize := IW(O);
    O := O + 2;
    If Ex Then
    Begin
      D^.Weight := IW(O); D^.Italic := IB(O + 2); D^.Charset := IB(O + 3);
      O := O + 4;
    End;
    If W32 Then D^.FontName := IWStr(O) Else D^.FontName := IZStr(O, True);
  End;
  If N > MaxCtl Then N := MaxCtl;
  For K := 1 To N Do
  Begin
    If O >= E Then Break;
    C := @D^.C[K];
    FillChar(C^, SizeOf(TCtl), 0);
    If W32 Then O := ((O - VerBase + 3) And Not 3) + VerBase;
    If Ex Then
    Begin
      C^.HelpId := IL(O); C^.ExStyle := IL(O + 4); C^.Style := IL(O + 8);
      O := O + 12;
    End
    Else If W32 Then
    Begin
      C^.Style := IL(O); C^.ExStyle := IL(O + 4);
      O := O + 8;
    End;
    C^.X := S16(IW(O)); C^.Y := S16(IW(O + 2)); C^.W := S16(IW(O + 4)); C^.H := S16(IW(O + 6));
    O := O + 8;
    If Ex Then
    Begin
      C^.Id := IL(O);
      O := O + 4;
    End
    Else
    Begin
      C^.Id := S16(IW(O));
      O := O + 2;
    End;
    If Not W32 Then
    Begin
      C^.Style := IL(O);
      O := O + 4;
      If IB(O) >= $80 Then
      Begin
        C^.Cls := IB(O);
        Inc(O);
      End
      Else C^.ClsName := IZStr(O, True);
    End
    Else
    Begin
      INameOrd(O, True, Od, S);
      If Od >= 0 Then C^.Cls := Od Else
      Begin
        C^.Cls := ClsOfName(S);
        If C^.Cls = 0 Then C^.ClsName := S;
      End;
    End;
    INameOrd(O, W32, Od, S);
    C^.TextOrd := Od; C^.Text := Copy(S, 1, 127);
    If W32 Then O := O + 2 + IW(O) Else O := O + 1 + IB(O);
    D^.N := K;
  End;
  DecDialog := D;
End;

Procedure DecMenuItems(M : PMenu; Var O : LongInt; E, Lv : LongInt; W32 : Boolean);
Var F, Id : LongInt; S : String;
Begin
  Repeat
    If O + 2 > E Then Exit;
    F := IW(O);
    O := O + 2;
    Id := 0;
    If (F And MF_POPUP) = 0 Then
    Begin
      Id := IW(O);
      O := O + 2;
    End;
    If W32 Then S := IWStr(O) Else S := IZStr(O, True);
    If M^.N < MaxMI Then
    Begin
      Inc(M^.N);
      M^.M[M^.N].Level := Lv;
      M^.M[M^.N].Flags := F And Not MF_END;
      M^.M[M^.N].Id := Id;
      M^.M[M^.N].IdName := '';
      M^.M[M^.N].Text := Copy(S, 1, 79);
      If ((F And MF_POPUP) = 0) And (Id = 0) And (S = '') Then M^.M[M^.N].Flags := M^.M[M^.N].Flags Or MF_SEP;
    End;
    If (F And MF_POPUP) <> 0 Then DecMenuItems(M, O, E, Lv + 1, W32);
  Until (F And MF_END) <> 0;
End;

{ MENUEX (32 bits) : converti en menu ordinaire }
Procedure DecMenuExItems(M : PMenu; Var O : LongInt; E, Lv : LongInt);
Var Typ, St, Id, F, Fl : LongInt; S : String;
Begin
  Repeat
    O := ((O - VerBase + 3) And Not 3) + VerBase;
    If O + 14 > E Then Exit;
    Typ := IL(O); St := IL(O + 4); Id := IL(O + 8); F := IW(O + 12);
    O := O + 14;
    S := IWStr(O);
    O := ((O - VerBase + 3) And Not 3) + VerBase;
    If (F And 1) <> 0 Then O := O + 4;
    Fl := 0;
    If (Typ And $800) <> 0 Then Fl := Fl Or MF_SEP;
    If (Typ And $40) <> 0 Then Fl := Fl Or MF_MENUBREAK;
    If (Typ And $20) <> 0 Then Fl := Fl Or MF_MENUBARBREAK;
    If (Typ And $4000) <> 0 Then Fl := Fl Or MF_HELP;
    If (St And 3) <> 0 Then Fl := Fl Or MF_GRAYED;
    If (St And 8) <> 0 Then Fl := Fl Or MF_CHECKED;
    If (F And 1) <> 0 Then Fl := Fl Or MF_POPUP;
    If M^.N < MaxMI Then
    Begin
      Inc(M^.N);
      M^.M[M^.N].Level := Lv; M^.M[M^.N].Flags := Fl; M^.M[M^.N].Id := Id And $FFFF;
      M^.M[M^.N].IdName := ''; M^.M[M^.N].Text := Copy(S, 1, 79);
    End;
    If (F And 1) <> 0 Then DecMenuExItems(M, O, E, Lv + 1);
  Until (F And $80) <> 0;
End;

Function DecMenu(O, L : LongInt; W32 : Boolean) : PMenu;
Var M : PMenu; E : LongInt;
Begin
  M := MnuNew;
  E := O + L;
  If W32 And (IW(O) = 1) Then
  Begin
    O := O + 4 + IW(O + 2);
    DecMenuExItems(M, O, E, 0);
  End
  Else
  Begin
    O := O + 4 + IW(O + 2);
    DecMenuItems(M, O, E, 0, W32);
  End;
  DecMenu := M;
End;

Procedure DecStrBundle(T : PStrTab; O, L, Bundle : LongInt; W32 : Boolean);
Var K, N, Q, E, J : LongInt; S : String;
Begin
  E := O + L;
  For K := 0 To 15 Do
  Begin
    If O >= E Then Exit;
    If W32 Then
    Begin
      N := IW(O);
      O := O + 2;
    End
    Else
    Begin
      N := IB(O);
      Inc(O);
    End;
    S := '';
    For Q := 1 To N Do
    Begin
      If W32 Then
      Begin
        If Length(S) < 255 Then S := S + UniToOem(IW(O));
        O := O + 2;
      End
      Else
      Begin
        If Length(S) < 255 Then S := S + UniToOem(AnsiToUni(IB(O)));
        Inc(O);
      End;
    End;
    If N > 0 Then
    Begin
      J := StrFindId(T, (Bundle - 1) * 16 + K);
      If J > 0 Then T^.E[J]^.Text := S
      Else Dummy := Ord(StrAdd(T, (Bundle - 1) * 16 + K, '', S));
    End;
  End;
End;

Function DecAcc(O, L : LongInt; W32 : Boolean) : PAccTab;
Var A : PAccTab; F, E : LongInt;
Begin
  A := AccNew;
  E := O + L;
  Repeat
    If W32 Then
    Begin
      If O + 8 > E Then Break;
      F := IW(O);
      If A^.N < MaxAcc Then
      Begin
        Inc(A^.N);
        A^.A[A^.N].Flags := F And $7F; A^.A[A^.N].Key := IW(O + 2); A^.A[A^.N].Id := IW(O + 4);
      End;
      O := O + 8;
    End
    Else
    Begin
      If O + 5 > E Then Break;
      F := IB(O);
      If A^.N < MaxAcc Then
      Begin
        Inc(A^.N);
        A^.A[A^.N].Flags := F And $7F; A^.A[A^.N].Key := IW(O + 1); A^.A[A^.N].Id := IW(O + 3);
      End;
      O := O + 5;
    End;
  Until (F And $80) <> 0;
  DecAcc := A;
End;

{ noeud de VS_VERSION_INFO }
Procedure DecVerNode(V : PVer; O, E, Depth : LongInt; W32 : Boolean; Const Parent : String);
Var Len, VLen, P, VE, K, Q : LongInt; Key, S : String;
Begin
  While O + 4 <= E Do
  Begin
    Len := IW(O); VLen := IW(O + 2);
    If Len < 4 Then Exit;
    VE := MinI(E, O + Len);
    P := O + 4;
    If W32 Then P := P + 2;
    If W32 Then Key := IWStr(P) Else Key := IZStr(P, True);
    P := ((P - VerBase + 3) And Not 3) + VerBase;
    If Depth = 0 Then
    Begin
      If IL(P) = LongInt($FEEF04BD) Then
      Begin
        V^.FV[0] := IW(P + 10); V^.FV[1] := IW(P + 8); V^.FV[2] := IW(P + 14); V^.FV[3] := IW(P + 12);
        V^.PV[0] := IW(P + 18); V^.PV[1] := IW(P + 16); V^.PV[2] := IW(P + 22); V^.PV[3] := IW(P + 20);
        V^.Mask := IL(P + 24); V^.Flags := IL(P + 28); V^.OS := IL(P + 32); V^.FType := IL(P + 36);
        V^.SubType := IL(P + 40);
      End;
      P := P + VLen;
      P := ((P - VerBase + 3) And Not 3) + VerBase;
      DecVerNode(V, P, VE, 1, W32, Key);
    End
    Else If Depth = 1 Then
    Begin
      P := P + VLen;
      If W32 And (UpStr(Key) = 'STRINGFILEINFO') Then P := P + VLen;
      P := ((P - VerBase + 3) And Not 3) + VerBase;
      DecVerNode(V, P, VE, 2, W32, UpStr(Key));
    End
    Else If (Depth = 2) And (Parent = 'STRINGFILEINFO') Then
    Begin
      If V^.NB < MaxVB Then
      Begin
        Inc(V^.NB);
        V^.B[V^.NB].Lang := Copy(Key, 1, 8);
        V^.B[V^.NB].NV := 0;
      End;
      P := ((P + VLen - VerBase + 3) And Not 3) + VerBase;
      DecVerNode(V, P, VE, 3, W32, 'TABLE');
    End
    Else If (Depth = 2) And (Parent = 'VARFILEINFO') Then
    Begin
      If UpStr(Key) = 'TRANSLATION' Then
        For K := 0 To (VLen Div 4) - 1 Do
          If V^.NTr < MaxTr Then
          Begin
            Inc(V^.NTr);
            V^.Tr[V^.NTr] := (IW(P + K * 4) Shl 16) Or IW(P + K * 4 + 2);
          End;
    End
    Else If Depth = 3 Then
    Begin
      S := '';
      If W32 Then
      Begin
        For Q := 1 To VLen Do
        Begin
          K := IW(P + (Q - 1) * 2);
          If K = 0 Then Break;
          If Length(S) < 127 Then S := S + UniToOem(K);
        End;
      End
      Else
      Begin
        For Q := 1 To VLen Do
        Begin
          K := IB(P + Q - 1);
          If K = 0 Then Break;
          If Length(S) < 127 Then S := S + UniToOem(AnsiToUni(K));
        End;
      End;
      If (V^.NB > 0) And (V^.B[V^.NB].NV < MaxVK) Then
      Begin
        Inc(V^.B[V^.NB].NV);
        V^.B[V^.NB].Key[V^.B[V^.NB].NV] := Copy(Key, 1, 39);
        V^.B[V^.NB].Val[V^.B[V^.NB].NV] := S;
      End;
    End;
    O := ((O + Len - VerBase + 3) And Not 3) + VerBase;
  End;
End;

Function DecVer(O, L : LongInt; W32 : Boolean) : PVer;
Var V : PVer;
Begin
  V := VerNew;
  DecVerNode(V, O, O + L, 0, W32, '');
  DecVer := V;
End;

{ ==================================================================== }
{ Fichiers .RES                                                         }
{ ==================================================================== }

Const
  MaxEnt = 2000;

Var
  EType, EId, EMem, ELang, EOff, ELen : Array[1..MaxEnt] Of LongInt;
  ETName, EName : Array[1..MaxEnt] Of String[31];
  EUsed : Array[1..MaxEnt] Of Boolean;
  NEnt : LongInt;

Function ResIs32(P : PBytes; N : LongInt) : Boolean;
Begin
  PushIn(P, N);
  ResIs32 := (N >= 32) And (IL(0) = 0) And (IL(4) = 32) And (IW(8) = $FFFF) And (IW(10) = 0) And
             (IW(12) = $FFFF) And (IW(14) = 0);
  PopIn;
End;

{ liste des entrees d'un .RES }
Function ResScan(W32 : Boolean) : Boolean;
Var O, DS, HS, P, Od : LongInt; S : String;
Begin
  ResScan := False;
  NEnt := 0;
  O := 0;
  While O < InN Do
  Begin
    If NEnt >= MaxEnt Then Break;
    If W32 Then
    Begin
      If O + 32 > InN Then Break;
      DS := IL(O); HS := IL(O + 4);
      If (HS < 20) Or (O + HS + DS > InN) Or (DS < 0) Then
      Begin
        ErrMsg := 'en-t'#136'te de ressource invalide '#133' l''octet ' + IStr(O);
        Exit;
      End;
      P := O + 8;
      Inc(NEnt);
      INameOrd(P, True, Od, S);
      EType[NEnt] := Od; ETName[NEnt] := Copy(S, 1, 31);
      If Od < 0 Then EType[NEnt] := 0;
      INameOrd(P, True, Od, S);
      EId[NEnt] := Od; EName[NEnt] := Copy(S, 1, 31);
      P := (P + 3) And Not 3;
      EMem[NEnt] := IW(P + 4); ELang[NEnt] := IW(P + 6);
      EOff[NEnt] := O + HS; ELen[NEnt] := DS;
      EUsed[NEnt] := False;
      If (DS = 0) And (EType[NEnt] = 0) And (ETName[NEnt] = '') Then Dec(NEnt);
      O := (O + HS + DS + 3) And Not 3;
    End
    Else
    Begin
      P := O;
      Inc(NEnt);
      INameOrd(P, False, Od, S);
      EType[NEnt] := Od; ETName[NEnt] := Copy(S, 1, 31);
      If Od < 0 Then EType[NEnt] := 0;
      INameOrd(P, False, Od, S);
      EId[NEnt] := Od; EName[NEnt] := Copy(S, 1, 31);
      EMem[NEnt] := IW(P); DS := IL(P + 2);
      ELang[NEnt] := 0;
      EOff[NEnt] := P + 6; ELen[NEnt] := DS;
      EUsed[NEnt] := False;
      If (DS < 0) Or (P + 6 + DS > InN) Then
      Begin
        ErrMsg := 'ressource tronqu'#130'e '#133' l''octet ' + IStr(O);
        Exit;
      End;
      If (EType[NEnt] = 0) And (ETName[NEnt] = '') Then
      Begin
        Dec(NEnt);
        Break;
      End;
      O := P + 6 + DS;
    End;
  End;
  ResScan := True;
End;

{ image RT_ICON / RT_CURSOR d'un groupe }
Function FindEnt(T, Id, Lang : LongInt) : LongInt;
Var K, F : LongInt;
Begin
  F := 0;
  For K := 1 To NEnt Do
    If (EType[K] = T) And (EId[K] = Id) Then
    Begin
      If ELang[K] = Lang Then
      Begin
        FindEnt := K;
        Exit;
      End;
      If F = 0 Then F := K;
    End;
  FindEnt := F;
End;

Procedure ResSetName(R : PRes; K : LongInt);
Begin
  R^.RType := EType[K]; R^.TName := ETName[K];
  R^.Id := EId[K];
  If EId[K] < 0 Then R^.Name := EName[K] Else R^.Name := '';
  R^.Mem := EMem[K]; R^.Lang := ELang[K];
End;

Procedure ResSetRaw(R : PRes; K : LongInt);
Begin
  R^.RawLen := ELen[K];
  R^.Raw := AllocB(ELen[K]);
  MoveB(InP, EOff[K], R^.Raw, 0, ELen[K]);
End;

{ lecture d'un .RES en memoire (ajoute au projet) }
Function ResLoad(P : PBytes; N : LongInt) : Boolean;
Var W32 : Boolean; K, J, Cnt, E, Id, Typ, Img, O : LongInt; R : PRes; G : PImgGrp; Ok : Boolean;
    StrRes : Array[1..32] Of PRes; NStrRes : LongInt;
Begin
  ResLoad := False;
  ErrMsg := '';
  W32 := ResIs32(P, N);
  If W32 Then LastFmt := 32 Else LastFmt := 16;
  PushIn(P, N);
  If Not ResScan(W32) Then
  Begin
    PopIn;
    Exit;
  End;
  NStrRes := 0;
  For K := 1 To NEnt Do
  Begin
    Typ := EType[K];
    If (Typ = RT_ICON) Or (Typ = RT_CURSOR) Then Continue;
    VerBase := EOff[K];
    If Typ = RT_STRING Then
    Begin
      R := Nil;
      For J := 1 To NStrRes Do
        If StrRes[J]^.Lang = ELang[K] Then R := StrRes[J];
      If R = Nil Then
      Begin
        R := ResNew(RT_STRING);
        ResSetName(R, K);
        R^.Id := 0;
        R^.Str := StrNew;
        If ResAdd(R) = 0 Then Continue;
        If NStrRes < 32 Then
        Begin
          Inc(NStrRes);
          StrRes[NStrRes] := R;
        End;
      End;
      DecStrBundle(R^.Str, EOff[K], ELen[K], EId[K], W32);
      Continue;
    End;
    R := ResNew(Typ);
    ResSetName(R, K);
    Ok := True;
    Case Typ Of
      RT_DIALOG : R^.Dlg := DecDialog(EOff[K], ELen[K], W32);
      RT_MENU : R^.Mnu := DecMenu(EOff[K], ELen[K], W32);
      RT_ACCELERATOR : R^.Acc := DecAcc(EOff[K], ELen[K], W32);
      RT_VERSION : R^.Ver := DecVer(EOff[K], ELen[K], W32);
      RT_BITMAP :
        Begin
          R^.Img := GrpNew(1);
          R^.Img^.N := 1;
          Ok := DibRead(EOff[K], ELen[K], False, R^.Img^.Im[1]);
        End;
      RT_GROUP_ICON, RT_GROUP_CURSOR :
        Begin
          If Typ = RT_GROUP_ICON Then G := GrpNew(2) Else G := GrpNew(3);
          R^.Img := G;
          O := EOff[K];
          Cnt := IW(O + 4);
          For J := 0 To Cnt - 1 Do
          Begin
            E := O + 6 + J * 14;
            Id := IW(E + 12);
            If Typ = RT_GROUP_ICON Then Img := FindEnt(RT_ICON, Id, ELang[K]) Else Img := FindEnt(RT_CURSOR, Id, ELang[K]);
            If (Img > 0) And (G^.N < MaxImg) Then
            Begin
              Inc(G^.N);
              ImgInit(G^.Im[G^.N]);
              If Typ = RT_GROUP_ICON Then Ok := DibRead(EOff[Img], ELen[Img], True, G^.Im[G^.N])
              Else
              Begin
                Ok := DibRead(EOff[Img] + 4, ELen[Img] - 4, True, G^.Im[G^.N]);
                G^.Im[G^.N].HotX := IW(EOff[Img]); G^.Im[G^.N].HotY := IW(EOff[Img] + 2);
              End;
              If Ok Then
              Begin
                G^.Im[G^.N].ResId := Id;
                G^.Im[G^.N].Mem := EMem[Img];
                EUsed[Img] := True;
              End
              Else Dec(G^.N);
            End;
          End;
          Ok := G^.N > 0;
        End;
      RT_ANICURSOR, RT_ANIICON :
        Begin
          If Typ = RT_ANICURSOR Then R^.Img := GrpNew(4) Else R^.Img := GrpNew(5);
          Ok := AniRead(@InP^[EOff[K]], ELen[K], R^.Img);
        End;
    Else
      ResSetRaw(R, K);
    End;
    If Not Ok Then
    Begin
      ResFreeData(R);
      ResSetRaw(R, K);
      Inc(WarnN);
    End;
    Dummy := ResAdd(R);
  End;
  { images isolees (sans groupe) : gardees telles quelles }
  For K := 1 To NEnt Do
    If ((EType[K] = RT_ICON) Or (EType[K] = RT_CURSOR)) And Not EUsed[K] Then
    Begin
      R := ResNew(EType[K]);
      ResSetName(R, K);
      ResSetRaw(R, K);
      Dummy := ResAdd(R);
    End;
  PopIn;
  ResLoad := True;
End;

{ --- ecriture --- }

Procedure ResHdr(Var B : TBuf; W32 : Boolean; Typ : LongInt; Const TN : String; Id : LongInt; Const Nm : String;
                 Mem, Lang, Len : LongInt);
Var St : LongInt;
Begin
  If W32 Then
  Begin
    BAlign(B, 4);
    St := B.N;
    BLong(B, Len); BLong(B, 0);
    If Typ > 0 Then BNameOrd(B, Typ, '', True) Else BWStr(B, UpStr(TN));
    If Id >= 0 Then BNameOrd(B, Id, '', True) Else BWStr(B, UpStr(Nm));
    BAlign(B, 4);
    BLong(B, 0); BWord(B, Mem); BWord(B, Lang); BLong(B, 0); BLong(B, 0);
    BPutL(B, St + 4, B.N - St);
  End
  Else
  Begin
    If Typ > 0 Then BNameOrd(B, Typ, '', False) Else BZStr(B, UpStr(TN), True);
    If Id >= 0 Then BNameOrd(B, Id, '', False) Else BZStr(B, UpStr(Nm), True);
    BWord(B, Mem); BLong(B, Len);
  End;
End;

Procedure ResEntry(Var B : TBuf; W32 : Boolean; R : PRes; Typ, Id : LongInt; Var T : TBuf);
Begin
  ResHdr(B, W32, Typ, R^.TName, Id, R^.Name, R^.Mem, R^.Lang, T.N);
  BBytes(B, T.P, T.N);
  If W32 Then BAlign(B, 4);
End;

{ donnees d'une ressource (sauf groupes d'images et chaines) }
Procedure EncData(Var T : TBuf; R : PRes; W32 : Boolean);
Begin
  VerBase := 0;
  Case ResKind(R) Of
    'D' : EncDialog(T, R^.Dlg, W32);
    'M' : EncMenu(T, R^.Mnu, W32);
    'A' : EncAcc(T, R^.Acc, W32);
    'V' : EncVer(T, R^.Ver, W32);
    'I' :
      If R^.Img^.Kind = 1 Then DibWrite(T, R^.Img^.Im[1], False)
      Else If R^.Img^.Kind >= 4 Then AniWrite(T, R^.Img)
      Else IcoWrite(T, R^.Img, R^.Img^.Kind = 3);
    'R' : BBytes(T, R^.Raw, R^.RawLen);
  End;
End;

Procedure ResWrite(Var B : TBuf; W32 : Boolean);
Var K, J, Q, Bn, NextIco, NextCur, Id, NB : LongInt; R : PRes; T, D : TBuf; G : PImgGrp;
    Ids : Array[1..MaxImg] Of LongInt; Sz : Array[1..MaxImg] Of LongInt; Bund : Array[1..300] Of LongInt;
    UsedIco, UsedCur : Array[0..1023] Of Boolean; Im : ^TImage; Typ, Cur : LongInt;
Begin
  If W32 Then
  Begin
    BLong(B, 0); BLong(B, 32); BWord(B, $FFFF); BWord(B, 0); BWord(B, $FFFF); BWord(B, 0);
    BLong(B, 0); BLong(B, 0); BLong(B, 0); BLong(B, 0);
  End;
  For K := 0 To 1023 Do
  Begin
    UsedIco[K] := False; UsedCur[K] := False;
  End;
  NextIco := 1; NextCur := 1;
  { ordinaux des images deja pris }
  For K := 1 To NRes Do
    If (Res[K]^.Img <> Nil) And ((Res[K]^.Img^.Kind = 2) Or (Res[K]^.Img^.Kind = 3)) Then
      For J := 1 To Res[K]^.Img^.N Do
      Begin
        Id := Res[K]^.Img^.Im[J].ResId;
        If (Id > 0) And (Id < 1024) Then
        Begin
          If Res[K]^.Img^.Kind = 2 Then
          Begin
            If NextIco <= Id Then NextIco := Id + 1;
          End
          Else If NextCur <= Id Then NextCur := Id + 1;
        End;
      End;
  For K := 1 To NRes Do
  Begin
    R := Res[K];
    If (R^.Img <> Nil) And ((R^.Img^.Kind = 2) Or (R^.Img^.Kind = 3)) Then
    Begin
      G := R^.Img;
      Cur := Ord(G^.Kind = 3);
      If Cur = 1 Then Typ := RT_CURSOR Else Typ := RT_ICON;
      For J := 1 To G^.N Do
      Begin
        Im := @G^.Im[J];
        Id := Im^.ResId;
        If (Id <= 0) Or (Id >= 1024) Or ((Cur = 0) And UsedIco[Id]) Or ((Cur = 1) And UsedCur[Id]) Then
        Begin
          If Cur = 1 Then
          Begin
            Id := NextCur; Inc(NextCur);
          End
          Else
          Begin
            Id := NextIco; Inc(NextIco);
          End;
        End;
        If (Id > 0) And (Id < 1024) Then
          If Cur = 1 Then UsedCur[Id] := True Else UsedIco[Id] := True;
        Ids[J] := Id;
        BInit(D);
        If Cur = 1 Then
        Begin
          BWord(D, Im^.HotX); BWord(D, Im^.HotY);
        End;
        DibWrite(D, Im^, True);
        Sz[J] := D.N;
        ResHdr(B, W32, Typ, '', Id, '', Im^.Mem, R^.Lang, D.N);
        BBytes(B, D.P, D.N);
        If W32 Then BAlign(B, 4);
        BDone(D);
      End;
      BInit(T);
      BWord(T, 0); BWord(T, 1 + Cur); BWord(T, G^.N);
      For J := 1 To G^.N Do
      Begin
        Im := @G^.Im[J];
        If Cur = 1 Then
        Begin
          BWord(T, Im^.W); BWord(T, Im^.H * 2); BWord(T, 1); BWord(T, Im^.Bpp);
        End
        Else
        Begin
          BByte(T, Im^.W); BByte(T, Im^.H);
          If Im^.Bpp < 8 Then BByte(T, Pow2(Im^.Bpp)) Else BByte(T, 0);
          BByte(T, 0); BWord(T, 1); BWord(T, Im^.Bpp);
        End;
        BLong(T, Sz[J]); BWord(T, Ids[J]);
      End;
      ResEntry(B, W32, R, R^.RType, R^.Id, T);
      BDone(T);
    End
    Else If R^.Str <> Nil Then
    Begin
      NB := 0;
      For J := 1 To R^.Str^.N Do
      Begin
        Bn := (R^.Str^.E[J]^.Id And $FFFF) Div 16 + 1;
        Q := 1;
        While (Q <= NB) And (Bund[Q] <> Bn) Do Inc(Q);
        If (Q > NB) And (NB < 300) Then
        Begin
          Inc(NB);
          Bund[NB] := Bn;
        End;
      End;
      { paquets en ordre croissant }
      For J := 2 To NB Do
      Begin
        Bn := Bund[J]; Q := J - 1;
        While (Q >= 1) And (Bund[Q] > Bn) Do
        Begin
          Bund[Q + 1] := Bund[Q];
          Dec(Q);
        End;
        Bund[Q + 1] := Bn;
      End;
      For J := 1 To NB Do
      Begin
        BInit(T);
        EncStrBundle(T, R^.Str, Bund[J], W32);
        ResHdr(B, W32, RT_STRING, '', Bund[J], '', R^.Mem, R^.Lang, T.N);
        BBytes(B, T.P, T.N);
        If W32 Then BAlign(B, 4);
        BDone(T);
      End;
    End
    Else
    Begin
      BInit(T);
      EncData(T, R, W32);
      ResEntry(B, W32, R, R^.RType, R^.Id, T);
      BDone(T);
    End;
  End;
End;

{ ==================================================================== }
{ Scripts .RC : preprocesseur, analyse lexicale et syntaxique (TODO 05) }
{ ==================================================================== }

Const
  tkEOF = 0; tkWord = 1; tkNum = 2; tkStr = 3; tkPun = 4; tkHex = 5;
  MaxDef = 300;

Var
  LxP : PBytes;
  LxN, LxPos, LxLine : LongInt;
  LxBOL, LxDir : Boolean;
  TK, TV, TLine : LongInt;
  TS : String;
  TWide, TLong : Boolean;
  PkHave : Boolean;
  PkK, PkV, PkLine : LongInt;
  PkS : String;
  PkWide, PkLong : Boolean;
  CondN : LongInt;
  CondOn, CondHit : Array[1..32] Of Boolean;
  Abort : Boolean;
  DefName : Array[1..MaxDef] Of String[39];
  NDef : LongInt;
  RcDir : String;
  SymSrcCur : LongInt;         { 0 : symboles du script, 1 : d'un en-tete }
  EvalMode : LongInt;          { 0 : script, 1 : #if, 2 : #define }
  SrcCp : LongInt;             { page de codes du texte lu }
  CurLang : LongInt;
  HdrDepth : LongInt;
  DirBuf : Array[0..1023] Of Byte;

Procedure RcErr(Const M : String);
Begin
  If Abort Then Exit;
  Abort := True;
  ErrMsg := M;
  ErrLine := LxLine;
End;

Function CondActive : Boolean;
Var K : LongInt;
Begin
  CondActive := True;
  For K := 1 To CondN Do
    If Not CondOn[K] Then
    Begin
      CondActive := False;
      Exit;
    End;
End;

Function DefFind(Const N : String) : LongInt;
Var K : LongInt;
Begin
  DefFind := 0;
  For K := 1 To NDef Do
    If DefName[K] = N Then
    Begin
      DefFind := K;
      Exit;
    End;
End;

Function IsDefined(Const N : String) : Boolean;
Begin
  IsDefined := (SymFind(N) > 0) Or (DefFind(N) > 0) Or (UpStr(N) = 'RC_INVOKED') Or (UpStr(N) = 'WIN32');
End;

Procedure LxNext; Forward;
Function PExpr : LongInt; Forward;
Procedure HeaderScan(P : PBytes; N : LongInt); Forward;

{ texte -> page 850 selon la page de codes du script }
Function SrcText(Const S : String) : String;
Begin
  If SrcCp = 850 Then SrcText := S Else SrcText := AnsiToOemS(S);
End;

{ evaluation d'une expression ecrite dans une chaine }
Function EvalStr(Const S : String; Mode : LongInt; Var V : LongInt) : Boolean;
Var SP : PBytes; SN, SPos, SLine, SK, SV, SMode : LongInt; SS : String; SBol, SDir, SW, SL, SPk, SAb : Boolean;
    K : LongInt; SErr : String; SErrL : LongInt;
Begin
  SP := LxP; SN := LxN; SPos := LxPos; SLine := LxLine; SBol := LxBOL; SDir := LxDir;
  SK := TK; SV := TV; SS := TS; SW := TWide; SL := TLong; SPk := PkHave; SMode := EvalMode;
  SAb := Abort; SErr := ErrMsg; SErrL := ErrLine;
  For K := 1 To Length(S) Do DirBuf[K - 1] := Ord(S[K]);
  DirBuf[Length(S)] := 0;
  LxP := @DirBuf; LxN := Length(S); LxPos := 0; LxDir := True; PkHave := False; EvalMode := Mode;
  Abort := False;
  LxNext;
  V := 0;
  If TK = tkEOF Then EvalStr := False
  Else
  Begin
    V := PExpr;
    EvalStr := (Not Abort) And (TK = tkEOF);
  End;
  LxP := SP; LxN := SN; LxPos := SPos; LxLine := SLine; LxBOL := SBol; LxDir := SDir;
  TK := SK; TV := SV; TS := SS; TWide := SW; TLong := SL; PkHave := SPk; EvalMode := SMode;
  Abort := SAb; ErrMsg := SErr; ErrLine := SErrL;
End;

Function FirstWord(Var S : String) : String;
Var K : LongInt; W : String;
Begin
  S := Trim(S);
  K := 1;
  While (K <= Length(S)) And (UpCase(S[K]) In ['A'..'Z', '0'..'9', '_']) Do Inc(K);
  W := Copy(S, 1, K - 1);
  Delete(S, 1, K - 1);
  S := Trim(S);
  FirstWord := W;
End;

{ fichier a cote du script }
Function FindRcFile(Const N : String) : String;
Var S : String;
Begin
  S := N;
  If FileThere(S) And ((Pos(':', S) > 0) Or (Copy(S, 1, 1) = '\') Or (Copy(S, 1, 1) = '/')) Then
  Begin
    FindRcFile := S;
    Exit;
  End;
  If FileThere(RcDir + S) Then FindRcFile := RcDir + S
  Else If FileThere(RcDir + NameOnly(S)) Then FindRcFile := RcDir + NameOnly(S)
  Else If FileThere(RcDir + UpStr(NameOnly(S))) Then FindRcFile := RcDir + UpStr(NameOnly(S))
  Else If FileThere(S) Then FindRcFile := S
  Else FindRcFile := '';
End;

{ une directive du preprocesseur (sans le #) }
Procedure Directive(S : String);
Var W, N, F, E : String; V, K, Q : LongInt; C, Par : Boolean; P : PBytes; L : LongInt;
Begin
  W := UpStr(FirstWord(S));
  Par := True;
  For K := 1 To CondN - 1 Do
    If Not CondOn[K] Then Par := False;
  If (W = 'IF') Or (W = 'IFDEF') Or (W = 'IFNDEF') Then
  Begin
    If CondN >= 32 Then Exit;
    If Not CondActive Then
    Begin
      Inc(CondN);
      CondOn[CondN] := False; CondHit[CondN] := True;
      Exit;
    End;
    If W = 'IFDEF' Then C := IsDefined(FirstWord(S))
    Else If W = 'IFNDEF' Then C := Not IsDefined(FirstWord(S))
    Else C := EvalStr(S, 1, V) And (V <> 0);
    Inc(CondN);
    CondOn[CondN] := C; CondHit[CondN] := C;
    Exit;
  End;
  If W = 'ELIF' Then
  Begin
    If CondN = 0 Then Exit;
    Par := True;
    For K := 1 To CondN - 1 Do
      If Not CondOn[K] Then Par := False;
    If CondHit[CondN] Or Not Par Then CondOn[CondN] := False
    Else
    Begin
      C := EvalStr(S, 1, V) And (V <> 0);
      CondOn[CondN] := C; CondHit[CondN] := C;
    End;
    Exit;
  End;
  If W = 'ELSE' Then
  Begin
    If CondN = 0 Then Exit;
    Par := True;
    For K := 1 To CondN - 1 Do
      If Not CondOn[K] Then Par := False;
    CondOn[CondN] := Par And Not CondHit[CondN];
    CondHit[CondN] := True;
    Exit;
  End;
  If W = 'ENDIF' Then
  Begin
    If CondN > 0 Then Dec(CondN);
    Exit;
  End;
  If Not CondActive Then Exit;
  If W = 'DEFINE' Then
  Begin
    F := Trim(S);
    N := FirstWord(S);
    If N = '' Then Exit;
    If Copy(F, Length(N) + 1, 1) = '(' Then
    Begin
      If DefFind(N) = 0 Then If NDef < MaxDef Then Begin Inc(NDef); DefName[NDef] := N; End;
      Exit;
    End;
    { commentaire en fin de ligne }
    K := Pos('//', S);
    If K > 0 Then S := Trim(Copy(S, 1, K - 1));
    If (S <> '') And EvalStr(S, 2, V) Then SymSet(N, V, SymSrcCur)
    Else If DefFind(N) = 0 Then If NDef < MaxDef Then Begin Inc(NDef); DefName[NDef] := N; End;
    Exit;
  End;
  If W = 'UNDEF' Then
  Begin
    N := FirstWord(S);
    K := SymFind(N);
    If (K > 0) And (SymSrc[K] < 2) Then SymDel(K);
    K := DefFind(N);
    If K > 0 Then
    Begin
      DefName[K] := DefName[NDef];
      Dec(NDef);
    End;
    Exit;
  End;
  If W = 'INCLUDE' Then
  Begin
    If (SymSrcCur = 0) And (NInc < MaxInc) Then
    Begin
      Inc(NInc);
      IncLine[NInc] := Copy('#include ' + S, 1, 79);
    End;
    F := '';
    If Copy(S, 1, 1) = '"' Then
    Begin
      Q := 2;
      While (Q <= Length(S)) And (S[Q] <> '"') Do Inc(Q);
      F := Copy(S, 2, Q - 2);
    End;
    E := ExtOf(F);
    If (F <> '') And ((E = '.H') Or (E = '.HH') Or (E = '.HPP')) And (HdrDepth < 4) Then
    Begin
      N := FindRcFile(F);
      If (N <> '') And LoadFile(N, P, L) Then
      Begin
        If (HdrName = '') And (SymSrcCur = 0) Then HdrName := N;
        Inc(HdrDepth);
        V := SymSrcCur;
        SymSrcCur := 1;
        HeaderScan(P, L);
        SymSrcCur := V;
        Dec(HdrDepth);
        FreeFile(P, L);
      End
      Else Inc(WarnN);
    End;
    Exit;
  End;
  If W = 'PRAGMA' Then
  Begin
    K := Pos('CODE_PAGE', UpStr(S));
    If K > 0 Then
    Begin
      S := Copy(S, K + 9, 255);
      N := '';
      For Q := 1 To Length(S) Do
        If S[Q] In ['0'..'9'] Then N := N + S[Q];
      If NumVal(N, V) And (V > 0) Then
      Begin
        SrcCp := V;
        If SymSrcCur = 0 Then RcCodePage := V;
      End;
    End;
  End;
End;

{ en-tete .H : seules les directives comptent }
Procedure HeaderScan(P : PBytes; N : LongInt);
Var O, K : LongInt; S : String; Cont : Boolean;
Begin
  O := 0;
  While O < N Do
  Begin
    S := '';
    Repeat
      Cont := False;
      While (O < N) And (P^[O] <> 10) Do
      Begin
        If (P^[O] <> 13) And (Length(S) < 250) Then S := S + Chr(P^[O]);
        Inc(O);
      End;
      Inc(O);
      If (S <> '') And (S[Length(S)] = '\') Then
      Begin
        Delete(S, Length(S), 1);
        Cont := True;
      End;
    Until Not Cont Or (O >= N);
    S := Trim(S);
    If (S <> '') And (S[1] = '#') Then
    Begin
      Delete(S, 1, 1);
      K := Pos('/*', S);
      If K > 0 Then S := Copy(S, 1, K - 1);
      Directive(S);
    End;
  End;
End;

Function LxCh(O : LongInt) : LongInt;
Begin
  If (O < 0) Or (O >= LxN) Then LxCh := 0 Else LxCh := LxP^[O];
End;

Procedure LxNext;
Var C, D, K, V, N : LongInt; S : String; Cont, Esc : Boolean;
Begin
  If PkHave Then
  Begin
    TK := PkK; TV := PkV; TS := PkS; TWide := PkWide; TLong := PkLong; TLine := PkLine;
    PkHave := False;
    Exit;
  End;
  While True Do
  Begin
    TLine := LxLine;
    If LxPos >= LxN Then
    Begin
      TK := tkEOF; TS := '';
      Exit;
    End;
    C := LxP^[LxPos];
    If C = 10 Then
    Begin
      Inc(LxLine); LxBOL := True; Inc(LxPos);
      Continue;
    End;
    If (C = 32) Or (C = 9) Or (C = 13) Or (C = 12) Or (C = 26) Then
    Begin
      Inc(LxPos);
      Continue;
    End;
    If Not LxDir And LxBOL And (C = Ord('#')) Then
    Begin
      Inc(LxPos);
      S := '';
      Repeat
        Cont := False;
        While (LxPos < LxN) And (LxP^[LxPos] <> 10) Do
        Begin
          If (LxP^[LxPos] <> 13) And (Length(S) < 250) Then S := S + Chr(LxP^[LxPos]);
          Inc(LxPos);
        End;
        If (S <> '') And (S[Length(S)] = '\') And (LxPos < LxN) Then
        Begin
          Delete(S, Length(S), 1);
          Inc(LxPos); Inc(LxLine);
          Cont := True;
        End;
      Until Not Cont;
      K := Pos('/*', S);
      If K > 0 Then S := Copy(S, 1, K - 1);
      SymSrcCur := 0;
      Directive(S);
      Continue;
    End;
    If Not LxDir And Not CondActive Then
    Begin
      LxBOL := False;
      While (LxPos < LxN) And (LxP^[LxPos] <> 10) Do Inc(LxPos);
      Continue;
    End;
    If (C = Ord('/')) And (LxCh(LxPos + 1) = Ord('/')) Then
    Begin
      While (LxPos < LxN) And (LxP^[LxPos] <> 10) Do Inc(LxPos);
      Continue;
    End;
    If (C = Ord('/')) And (LxCh(LxPos + 1) = Ord('*')) Then
    Begin
      LxPos := LxPos + 2;
      While (LxPos < LxN) And Not ((LxP^[LxPos] = Ord('*')) And (LxCh(LxPos + 1) = Ord('/'))) Do
      Begin
        If LxP^[LxPos] = 10 Then Inc(LxLine);
        Inc(LxPos);
      End;
      LxPos := LxPos + 2;
      Continue;
    End;
    Break;
  End;
  LxBOL := False;
  TWide := False; TLong := False; TV := 0;
  C := LxP^[LxPos];
  { chaine "..." (L"..." : Unicode) }
  If ((C = Ord('L')) Or (C = Ord('l'))) And (LxCh(LxPos + 1) = Ord('"')) Then
  Begin
    TWide := True;
    Inc(LxPos);
    C := Ord('"');
  End;
  If C = Ord('"') Then
  Begin
    Inc(LxPos);
    S := '';
    While LxPos < LxN Do
    Begin
      C := LxP^[LxPos];
      Inc(LxPos);
      If C = Ord('"') Then
      Begin
        If LxCh(LxPos) = Ord('"') Then
        Begin
          Inc(LxPos);
          If Length(S) < 255 Then S := S + '"';
          Continue;
        End;
        Break;
      End;
      If C = 10 Then Inc(LxLine);
      If C = Ord('\') Then
      Begin
        D := LxCh(LxPos);
        Inc(LxPos);
        Esc := True;
        Case Chr(D) Of
          'n' : C := 10;
          't' : C := 9;
          'r' : C := 13;
          'a' : C := 7;
          'b' : C := 8;
          'f' : C := 12;
          'v' : C := 11;
          '\' : C := Ord('\');
          '"' : C := Ord('"');
          '''' : C := 39;
          'x', 'X' :
            Begin
              V := 0; N := 0;
              While (N < 2 + 2 * Ord(TWide)) And (Chr(LxCh(LxPos)) In ['0'..'9', 'a'..'f', 'A'..'F']) Do
              Begin
                D := LxCh(LxPos);
                If D <= Ord('9') Then D := D - 48 Else D := (D Or 32) - 87;
                V := V * 16 + D;
                Inc(LxPos); Inc(N);
              End;
              C := V;
            End;
          '0'..'7' :
            Begin
              V := D - 48; N := 1;
              While (N < 3) And (Chr(LxCh(LxPos)) In ['0'..'7']) Do
              Begin
                V := V * 8 + LxCh(LxPos) - 48;
                Inc(LxPos); Inc(N);
              End;
              C := V And 255;
            End;
        Else
          Begin
            { barre oblique ordinaire (chemins) }
            Dec(LxPos);
            C := Ord('\');
            Esc := False;
          End;
        End;
        If Esc Then ;
      End;
      If Length(S) < 255 Then S := S + Chr(C And 255);
    End;
    TK := tkStr; TS := S;
    Exit;
  End;
  { donnees hexadecimales '00 01 ...' (scripts de Borland) }
  If C = 39 Then
  Begin
    Inc(LxPos);
    S := '';
    While (LxPos < LxN) And (LxP^[LxPos] <> 39) And (LxP^[LxPos] <> 10) Do
    Begin
      If Length(S) < 255 Then S := S + Chr(LxP^[LxPos]);
      Inc(LxPos);
    End;
    If LxCh(LxPos) = 39 Then Inc(LxPos);
    TK := tkHex; TS := S;
    Exit;
  End;
  If Chr(C) In ['0'..'9'] Then
  Begin
    S := '';
    While Chr(LxCh(LxPos)) In ['0'..'9', 'A'..'Z', 'a'..'z'] Do
    Begin
      S := S + Chr(LxCh(LxPos));
      Inc(LxPos);
    End;
    TLong := (S <> '') And (UpCase(S[Length(S)]) = 'L');
    If Not NumVal(S, TV) Then RcErr('nombre invalide : ' + S);
    TK := tkNum; TS := S;
    Exit;
  End;
  If Chr(C) In ['A'..'Z', 'a'..'z', '_', '$', '.', '\'] Then
  Begin
    S := '';
    While Chr(LxCh(LxPos)) In ['A'..'Z', 'a'..'z', '0'..'9', '_', '$', '.', '\', ':', '/'] Do
    Begin
      If Length(S) < 255 Then S := S + Chr(LxCh(LxPos));
      Inc(LxPos);
    End;
    TK := tkWord; TS := S;
    Exit;
  End;
  Inc(LxPos);
  TK := tkPun; TS := Chr(C);
End;

Procedure LxPeek;
Var K, V, L : LongInt; S : String; W, Lo : Boolean;
Begin
  If PkHave Then Exit;
  K := TK; V := TV; S := TS; W := TWide; Lo := TLong; L := TLine;
  LxNext;
  PkK := TK; PkV := TV; PkS := TS; PkWide := TWide; PkLong := TLong; PkLine := TLine;
  TK := K; TV := V; TS := S; TWide := W; TLong := Lo; TLine := L;
  PkHave := True;
End;

Function IsW(Const U : String) : Boolean;
Begin
  IsW := (TK = tkWord) And (UpStr(TS) = U);
End;

Function IsP(C : Char) : Boolean;
Begin
  IsP := (TK = tkPun) And (TS = C);
End;

Function IsBegin : Boolean;
Begin
  IsBegin := IsW('BEGIN') Or IsP('{');
End;

Function IsEnd : Boolean;
Begin
  IsEnd := IsW('END') Or IsP('}');
End;

Procedure SkipComma;
Begin
  If IsP(',') Then LxNext;
End;

Procedure NeedBegin;
Begin
  If IsBegin Then LxNext Else RcErr('BEGIN attendu');
End;

{ --- expressions --- }

Function PFactor : LongInt;
Var V, K : LongInt; U : String;
Begin
  PFactor := 0;
  If Abort Then Exit;
  If IsP('-') Then
  Begin
    LxNext;
    V := PFactor;
    PFactor := -V;
    Exit;
  End;
  If IsP('+') Then
  Begin
    LxNext;
    V := PFactor;
    PFactor := V;
    Exit;
  End;
  If IsP('~') Or IsW('NOT') Then
  Begin
    LxNext;
    V := PFactor;
    PFactor := Not V;
    Exit;
  End;
  If IsP('!') Then
  Begin
    LxNext;
    V := PFactor;
    PFactor := Ord(V = 0);
    Exit;
  End;
  If IsP('(') Then
  Begin
    LxNext;
    V := PExpr;
    If IsP(')') Then LxNext Else RcErr(') attendue');
    PFactor := V;
    Exit;
  End;
  If TK = tkNum Then
  Begin
    PFactor := TV;
    LxNext;
    Exit;
  End;
  If TK = tkWord Then
  Begin
    U := TS;
    If (EvalMode = 1) And (U = 'defined') Then
    Begin
      LxNext;
      If IsP('(') Then
      Begin
        LxNext;
        PFactor := Ord(IsDefined(TS));
        LxNext;
        If IsP(')') Then LxNext;
      End
      Else
      Begin
        PFactor := Ord(IsDefined(TS));
        LxNext;
      End;
      Exit;
    End;
    K := SymFind(U);
    If K > 0 Then
    Begin
      PFactor := SymVal[K];
      LxNext;
      Exit;
    End;
    K := CstFind(UpStr(U));
    If K > 0 Then
    Begin
      PFactor := CstVal[K];
      LxNext;
      Exit;
    End;
    If VkValue(UpStr(U), V) Or LangWord(UpStr(U), V) Then
    Begin
      PFactor := V;
      LxNext;
      Exit;
    End;
    If EvalMode = 1 Then
    Begin
      LxNext;
      Exit;
    End;
    RcErr('identificateur inconnu : ' + U);
    Exit;
  End;
  If TK = tkStr Then
  Begin
    If Length(TS) > 0 Then PFactor := Ord(TS[1]);
    LxNext;
    Exit;
  End;
  RcErr('expression attendue');
End;

Function PTerm : LongInt;
Var V, W : LongInt; Op : Char;
Begin
  V := PFactor;
  While (IsP('*') Or IsP('/') Or IsP('%')) And Not Abort Do
  Begin
    Op := TS[1];
    LxNext;
    W := PFactor;
    If Op = '*' Then V := V * W
    Else If W = 0 Then RcErr('division par z'#130'ro')
    Else If Op = '/' Then V := V Div W Else V := V Mod W;
  End;
  PTerm := V;
End;

Function PSum : LongInt;
Var V, W : LongInt; Op : Char;
Begin
  V := PTerm;
  While (IsP('+') Or IsP('-') Or IsP('|') Or IsP('&') Or IsP('^')) And Not Abort Do
  Begin
    Op := TS[1];
    If (Op = '|') Or (Op = '&') Then
    Begin
      LxPeek;
      If (PkK = tkPun) And (PkS = Op) Then Break;
    End;
    LxNext;
    W := PTerm;
    Case Op Of
      '+' : V := V + W;
      '-' : V := V - W;
      '|' : V := V Or W;
      '&' : V := V And W;
      '^' : V := V Xor W;
    End;
  End;
  PSum := V;
End;

{ comparaisons (#if) }
Function PCmp : LongInt;
Var V, W : LongInt; Op : String;
Begin
  V := PSum;
  While (IsP('<') Or IsP('>') Or IsP('=') Or IsP('!')) And Not Abort Do
  Begin
    Op := TS;
    LxNext;
    If IsP('=') Or ((Op = '<') And IsP('<')) Or ((Op = '>') And IsP('>')) Then
    Begin
      Op := Op + TS;
      LxNext;
    End;
    W := PSum;
    If Op = '<' Then V := Ord(V < W)
    Else If Op = '>' Then V := Ord(V > W)
    Else If Op = '<=' Then V := Ord(V <= W)
    Else If Op = '>=' Then V := Ord(V >= W)
    Else If Op = '==' Then V := Ord(V = W)
    Else If Op = '!=' Then V := Ord(V <> W)
    Else If Op = '<<' Then V := V Shl (W And 31)
    Else If Op = '>>' Then V := V Shr (W And 31)
    Else RcErr('op'#130'rateur inconnu : ' + Op);
  End;
  PCmp := V;
End;

Function PAndL : LongInt;
Var V, W : LongInt;
Begin
  V := PCmp;
  While IsP('&') And Not Abort Do
  Begin
    LxNext;
    LxNext;
    W := PCmp;
    V := Ord((V <> 0) And (W <> 0));
  End;
  PAndL := V;
End;

Function PExpr : LongInt;
Var V, W : LongInt;
Begin
  V := PAndL;
  While IsP('|') And Not Abort Do
  Begin
    LxNext;
    LxNext;
    W := PAndL;
    V := Ord((V <> 0) Or (W <> 0));
  End;
  PExpr := V;
End;

{ styles : termes separes par | ; NOT x enleve des bits }
Procedure PStyle(Var V : LongInt);
Var Neg : Boolean; T : LongInt;
Begin
  Repeat
    If Abort Then Exit;
    Neg := IsW('NOT');
    If Neg Then LxNext;
    T := PTerm;
    If Neg Then V := V And Not T Else V := V Or T;
    If IsP('|') Or IsP('+') Then LxNext Else Break;
  Until False;
End;

{ chaine (chaines voisines mises bout a bout), en page 850 }
Function PStr : String;
Var S : String;
Begin
  S := '';
  If TK <> tkStr Then
  Begin
    RcErr('cha'#140'ne attendue');
    PStr := '';
    Exit;
  End;
  While TK = tkStr Do
  Begin
    S := S + TS;
    LxNext;
  End;
  PStr := SrcText(S);
End;

{ identificateur : nom de symbole garde ; un nom inconnu est cree }
Procedure PId(Var Id : LongInt; Var Nm : String);
Var K : LongInt;
Begin
  Nm := '';
  If TK = tkWord Then
  Begin
    LxPeek;
    If Not ((PkK = tkPun) And ((PkS = '+') Or (PkS = '-') Or (PkS = '|') Or (PkS = '*') Or (PkS = '/') Or
       (PkS = '&'))) Then
    Begin
      K := SymFind(TS);
      If K > 0 Then
      Begin
        Id := SymVal[K]; Nm := TS;
        LxNext;
        Exit;
      End;
      If CstFind(UpStr(TS)) = 0 Then
      Begin
        Id := SymNextVal;
        SymSet(TS, Id, 0);
        Nm := TS;
        Inc(WarnN);
        LxNext;
        Exit;
      End;
    End;
  End;
  Id := PExpr;
End;

{ nom d'une ressource (ou d'un menu, d'une icone) : ordinal, symbole ou chaine }
Procedure PName(Var Id : LongInt; Var Nm : String);
Var K : LongInt;
Begin
  Nm := '';
  If TK = tkNum Then
  Begin
    Id := TV;
    LxNext;
  End
  Else If TK = tkStr Then
  Begin
    Id := -1; Nm := SrcText(TS);
    LxNext;
  End
  Else If TK = tkWord Then
  Begin
    K := SymFind(TS);
    If K > 0 Then
    Begin
      Id := SymVal[K]; Nm := TS;
    End
    Else
    Begin
      Id := -1; Nm := TS;
    End;
    LxNext;
  End
  Else RcErr('nom de ressource attendu');
End;

{ options de memoire }
Procedure PMem(R : PRes);
Var First : Boolean; U : String;
Begin
  First := True;
  While TK = tkWord Do
  Begin
    U := UpStr(TS);
    If (U <> 'PRELOAD') And (U <> 'LOADONCALL') And (U <> 'MOVEABLE') And (U <> 'FIXED') And (U <> 'PURE') And
       (U <> 'IMPURE') And (U <> 'DISCARDABLE') And (U <> 'SHARED') And (U <> 'NONSHARED') Then Exit;
    If First Then R^.Mem := 0;
    First := False;
    If U = 'PRELOAD' Then R^.Mem := R^.Mem Or $40
    Else If U = 'LOADONCALL' Then R^.Mem := R^.Mem And Not $40
    Else If U = 'MOVEABLE' Then R^.Mem := R^.Mem Or $10
    Else If U = 'FIXED' Then R^.Mem := R^.Mem And Not $10
    Else If (U = 'PURE') Or (U = 'SHARED') Then R^.Mem := R^.Mem Or $20
    Else If (U = 'IMPURE') Or (U = 'NONSHARED') Then R^.Mem := R^.Mem And Not $20
    Else If U = 'DISCARDABLE' Then R^.Mem := R^.Mem Or $1030;
    LxNext;
  End;
End;

Procedure PLanguage(Var L : LongInt);
Var P, S : LongInt;
Begin
  LxNext;
  P := PExpr;
  SkipComma;
  S := PExpr;
  L := (S Shl 10) Or (P And $3FF);
End;

{ instructions facultatives communes (LANGUAGE, VERSION, CHARACTERISTICS) }
Function POptStmt(R : PRes) : Boolean;
Begin
  POptStmt := True;
  If IsW('LANGUAGE') Then PLanguage(R^.Lang)
  Else If IsW('VERSION') Or IsW('CHARACTERISTICS') Then
  Begin
    LxNext;
    Dummy := PExpr;
  End
  Else POptStmt := False;
End;

{ --- dialogues --- }

{ mot cle d'un controle : classe et style par defaut }
Function KwBase(Const U : String; Var Cls, St : LongInt; Var HasText : Boolean) : Boolean;
Begin
  KwBase := True;
  HasText := True;
  Cls := CL_BUTTON;
  If U = 'LTEXT' Then Begin Cls := CL_STATIC; St := WW_GROUP; End
  Else If U = 'RTEXT' Then Begin Cls := CL_STATIC; St := WSS_RIGHT Or WW_GROUP; End
  Else If U = 'CTEXT' Then Begin Cls := CL_STATIC; St := WSS_CENTER Or WW_GROUP; End
  Else If U = 'ICON' Then Begin Cls := CL_STATIC; St := WSS_ICON; End
  Else If U = 'PUSHBUTTON' Then St := WW_TABSTOP
  Else If U = 'DEFPUSHBUTTON' Then St := BS_DEFPUSHBUTTON Or WW_TABSTOP
  Else If U = 'CHECKBOX' Then St := BS_CHECKBOX Or WW_TABSTOP
  Else If U = 'AUTOCHECKBOX' Then St := BS_AUTOCHECKBOX Or WW_TABSTOP
  Else If U = 'RADIOBUTTON' Then St := BS_RADIOBUTTON
  Else If U = 'AUTORADIOBUTTON' Then St := BS_AUTORADIOBUTTON
  Else If U = 'STATE3' Then St := BS_3STATE Or WW_TABSTOP
  Else If U = 'AUTO3STATE' Then St := BS_AUTO3STATE Or WW_TABSTOP
  Else If U = 'GROUPBOX' Then St := BS_GROUPBOX
  Else If U = 'PUSHBOX' Then St := $A Or WW_TABSTOP
  Else
  Begin
    HasText := False;
    If U = 'EDITTEXT' Then Begin Cls := CL_EDIT; St := WW_BORDER Or WW_TABSTOP; End
    Else If U = 'LISTBOX' Then Begin Cls := CL_LISTBOX; St := LBS_NOTIFY Or WW_BORDER; End
    Else If U = 'COMBOBOX' Then Begin Cls := CL_COMBOBOX; St := CBS_SIMPLE Or WW_TABSTOP; End
    Else If U = 'SCROLLBAR' Then Begin Cls := CL_SCROLLBAR; St := 0; End
    Else KwBase := False;
  End;
  St := St Or WW_CHILD Or WW_VISIBLE;
End;

{ texte d'un controle : chaine, ordinal ou symbole }
Procedure PCtlText(Var C : TCtl);
Var K : LongInt;
Begin
  C.TextOrd := -1; C.Text := '';
  If TK = tkStr Then C.Text := Copy(PStr, 1, 127)
  Else If TK = tkNum Then
  Begin
    C.TextOrd := TV;
    LxNext;
  End
  Else If TK = tkWord Then
  Begin
    K := SymFind(TS);
    If K > 0 Then
    Begin
      C.TextOrd := SymVal[K]; C.Text := TS;
    End
    Else C.Text := TS;
    LxNext;
  End
  Else RcErr('texte du contr'#147'le attendu');
End;

Procedure PControl(D : PDialog);
Var U, Nm : String; C : TCtl; Base, Cls : LongInt; HasText : Boolean;
Begin
  If TK <> tkWord Then
  Begin
    RcErr('contr'#147'le attendu');
    Exit;
  End;
  U := UpStr(TS);
  LxNext;
  FillChar(C, SizeOf(C), 0);
  C.TextOrd := -1;
  If U = 'CONTROL' Then
  Begin
    PCtlText(C);
    SkipComma;
    PId(C.Id, Nm); C.IdName := Nm;
    SkipComma;
    If TK = tkStr Then
    Begin
      Nm := SrcText(TS);
      LxNext;
      C.Cls := ClsOfName(Nm);
      If C.Cls = 0 Then C.ClsName := Copy(Nm, 1, 31);
    End
    Else If TK = tkWord Then
    Begin
      C.Cls := ClsOfName(TS);
      If C.Cls = 0 Then C.ClsName := Copy(TS, 1, 31);
      LxNext;
    End
    Else C.Cls := PExpr;
    SkipComma;
    C.Style := WW_CHILD Or WW_VISIBLE;
    PStyle(C.Style);
    SkipComma;
    C.X := PExpr; SkipComma; C.Y := PExpr; SkipComma; C.W := PExpr; SkipComma; C.H := PExpr;
    If IsP(',') Then
    Begin
      LxNext;
      PStyle(C.ExStyle);
      If IsP(',') Then
      Begin
        LxNext;
        C.HelpId := PExpr;
      End;
    End;
  End
  Else
  Begin
    If Not KwBase(U, Cls, Base, HasText) Then
    Begin
      RcErr('contr'#147'le inconnu : ' + U);
      Exit;
    End;
    C.Cls := Cls;
    If HasText Then
    Begin
      PCtlText(C);
      SkipComma;
    End;
    PId(C.Id, Nm); C.IdName := Nm;
    SkipComma;
    C.X := PExpr; SkipComma; C.Y := PExpr;
    If U = 'ICON' Then
    Begin
      If IsP(',') Then
      Begin
        LxNext; C.W := PExpr; SkipComma; C.H := PExpr;
      End;
    End
    Else
    Begin
      SkipComma; C.W := PExpr; SkipComma; C.H := PExpr;
    End;
    C.Style := Base;
    If IsP(',') Then
    Begin
      LxNext;
      If Not IsP(',') Then PStyle(C.Style);
      If IsP(',') Then
      Begin
        LxNext;
        If Not IsP(',') Then PStyle(C.ExStyle);
        If IsP(',') Then
        Begin
          LxNext;
          C.HelpId := PExpr;
        End;
      End;
    End;
  End;
  If D^.N < MaxCtl Then
  Begin
    Inc(D^.N);
    D^.C[D^.N] := C;
  End;
End;

Procedure PDialogRes(R : PRes; Ex : Boolean);
Var D : PDialog; HasStyle, HasFont : Boolean; St, Id : LongInt; Nm : String;
Begin
  D := DlgNew;
  R^.Dlg := D;
  D^.Ex := Ex;
  PMem(R);
  D^.X := PExpr; SkipComma; D^.Y := PExpr; SkipComma; D^.W := PExpr; SkipComma; D^.H := PExpr;
  If Ex And IsP(',') Then
  Begin
    LxNext;
    D^.HelpId := PExpr;
  End;
  HasStyle := False; HasFont := False;
  While Not Abort And Not IsBegin Do
  Begin
    If TK = tkEOF Then
    Begin
      RcErr('BEGIN attendu');
      Exit;
    End;
    If IsW('STYLE') Then
    Begin
      LxNext;
      St := 0;
      PStyle(St);
      D^.Style := St;
      HasStyle := True;
    End
    Else If IsW('EXSTYLE') Then
    Begin
      LxNext;
      St := 0;
      PStyle(St);
      D^.ExStyle := St;
    End
    Else If IsW('CAPTION') Then
    Begin
      LxNext;
      D^.Caption := Copy(PStr, 1, 127);
    End
    Else If IsW('FONT') Then
    Begin
      LxNext;
      D^.FontSize := PExpr; SkipComma;
      D^.FontName := Copy(PStr, 1, 31);
      If IsP(',') Then
      Begin
        LxNext; D^.Weight := PExpr;
        If IsP(',') Then
        Begin
          LxNext; D^.Italic := PExpr;
          If IsP(',') Then
          Begin
            LxNext; D^.Charset := PExpr;
          End;
        End;
      End;
      HasFont := True;
    End
    Else If IsW('MENU') Then
    Begin
      LxNext;
      PName(Id, Nm);
      If Id >= 0 Then D^.MenuOrd := Id;
      D^.MenuName := Copy(Nm, 1, 31);
    End
    Else If IsW('CLASS') Then
    Begin
      LxNext;
      If TK = tkStr Then D^.ClassName := Copy(PStr, 1, 31)
      Else
      Begin
        D^.ClassName := Copy(TS, 1, 31);
        LxNext;
      End;
    End
    Else If Not POptStmt(R) Then
    Begin
      RcErr('instruction inconnue dans DIALOG : ' + TS);
      Exit;
    End;
  End;
  If Not HasStyle Then
  Begin
    D^.Style := WW_POPUP Or WW_BORDER Or WW_SYSMENU;
    If D^.Caption <> '' Then D^.Style := D^.Style Or WW_CAPTION;
  End;
  If HasFont Then D^.Style := D^.Style Or DS_SETFONT;
  NeedBegin;
  While Not Abort And Not IsEnd Do
  Begin
    If TK = tkEOF Then
    Begin
      RcErr('END attendu');
      Exit;
    End;
    PControl(D);
  End;
  LxNext;
End;

{ --- menus --- }

Procedure PMenuItems(M : PMenu; Lv : LongInt; Ex : Boolean);
Var Fl, Id, V : LongInt; Nm, T, U : String; IsPop : Boolean;
Begin
  NeedBegin;
  While Not Abort And Not IsEnd Do
  Begin
    If TK = tkEOF Then
    Begin
      RcErr('END attendu');
      Exit;
    End;
    IsPop := IsW('POPUP');
    If Not IsPop And Not IsW('MENUITEM') Then
    Begin
      RcErr('MENUITEM ou POPUP attendu');
      Exit;
    End;
    LxNext;
    Fl := 0; Id := 0; Nm := ''; T := '';
    If Not IsPop And IsW('SEPARATOR') Then
    Begin
      LxNext;
      Fl := MF_SEP;
    End
    Else
    Begin
      T := PStr;
      If Ex Then
      Begin
        If IsP(',') Then
        Begin
          LxNext;
          If Not IsP(',') Then PId(Id, Nm);
          If IsP(',') Then
          Begin
            LxNext;
            If Not IsP(',') Then
            Begin
              V := PExpr;
              If (V And $800) <> 0 Then Fl := Fl Or MF_SEP;
              Fl := Fl Or (V And (MF_MENUBREAK Or MF_MENUBARBREAK Or MF_HELP));
            End;
            If IsP(',') Then
            Begin
              LxNext;
              If Not IsP(',') Then
              Begin
                V := PExpr;
                If (V And 3) <> 0 Then Fl := Fl Or MF_GRAYED;
                If (V And 8) <> 0 Then Fl := Fl Or MF_CHECKED;
              End;
              If IsP(',') Then
              Begin
                LxNext;
                Dummy := PExpr;
              End;
            End;
          End;
        End;
      End
      Else
      Begin
        If Not IsPop And IsP(',') Then
        Begin
          LxNext;
          PId(Id, Nm);
        End;
        While IsP(',') Or (TK = tkWord) Do
        Begin
          If IsP(',') Then
          Begin
            LxNext;
            Continue;
          End;
          U := UpStr(TS);
          If U = 'GRAYED' Then Fl := Fl Or MF_GRAYED
          Else If U = 'INACTIVE' Then Fl := Fl Or MF_DISABLED
          Else If U = 'CHECKED' Then Fl := Fl Or MF_CHECKED
          Else If U = 'MENUBREAK' Then Fl := Fl Or MF_MENUBREAK
          Else If U = 'MENUBARBREAK' Then Fl := Fl Or MF_MENUBARBREAK
          Else If U = 'HELP' Then Fl := Fl Or MF_HELP
          Else Break;
          LxNext;
        End;
      End;
    End;
    If IsPop Then Fl := Fl Or MF_POPUP;
    If M^.N < MaxMI Then
    Begin
      Inc(M^.N);
      M^.M[M^.N].Level := Lv; M^.M[M^.N].Flags := Fl; M^.M[M^.N].Id := Id; M^.M[M^.N].IdName := Nm;
      M^.M[M^.N].Text := Copy(T, 1, 79);
    End;
    If IsPop Then PMenuItems(M, Lv + 1, Ex);
  End;
  LxNext;
End;

Procedure PMenuRes(R : PRes; Ex : Boolean);
Begin
  R^.Mnu := MnuNew;
  PMem(R);
  While Not Abort And Not IsBegin And POptStmt(R) Do ;
  PMenuItems(R^.Mnu, 0, Ex);
End;

{ --- tables de chaines --- }

Procedure PStringTable;
Var R, T : PRes; K, Id : LongInt; Nm, S : String;
Begin
  T := ResNew(RT_STRING);
  T^.Id := 0;
  T^.Lang := CurLang;
  PMem(T);
  While Not Abort And Not IsBegin And POptStmt(T) Do ;
  R := Nil;
  For K := 1 To NRes Do
    If (Res[K]^.Str <> Nil) And (Res[K]^.Lang = T^.Lang) Then R := Res[K];
  If R = Nil Then
  Begin
    T^.Str := StrNew;
    R := T;
    If ResAdd(R) = 0 Then
    Begin
      RcErr('trop de ressources');
      Exit;
    End;
  End
  Else ResFree(T);
  NeedBegin;
  While Not Abort And Not IsEnd Do
  Begin
    If TK = tkEOF Then
    Begin
      RcErr('END attendu');
      Exit;
    End;
    PId(Id, Nm);
    SkipComma;
    S := PStr;
    K := StrFindId(R^.Str, Id);
    If K > 0 Then
    Begin
      R^.Str^.E[K]^.Text := S; R^.Str^.E[K]^.IdName := Nm;
    End
    Else Dummy := Ord(StrAdd(R^.Str, Id, Nm, S));
  End;
  LxNext;
End;

{ --- accelerateurs --- }

Procedure PAccel(R : PRes);
Var A : PAccTab; Key, Id, Fl, V : LongInt; Nm, U, S : String;
Begin
  A := AccNew;
  R^.Acc := A;
  PMem(R);
  While Not Abort And Not IsBegin And POptStmt(R) Do ;
  NeedBegin;
  While Not Abort And Not IsEnd Do
  Begin
    If TK = tkEOF Then
    Begin
      RcErr('END attendu');
      Exit;
    End;
    Key := 0;
    If TK = tkStr Then
    Begin
      S := TS;
      If (Length(S) >= 2) And (S[1] = '^') Then Key := Ord(UpCase(S[2])) - 64
      Else If S <> '' Then Key := Ord(S[1]);
      LxNext;
    End
    Else If (TK = tkWord) And VkValue(UpStr(TS), V) Then
    Begin
      Key := V;
      LxNext;
    End
    Else Key := PExpr;
    SkipComma;
    PId(Id, Nm);
    Fl := 0;
    While IsP(',') Do
    Begin
      LxNext;
      U := UpStr(TS);
      If U = 'VIRTKEY' Then Fl := Fl Or FVIRTKEY
      Else If U = 'NOINVERT' Then Fl := Fl Or FNOINVERT
      Else If U = 'ALT' Then Fl := Fl Or FALT
      Else If U = 'SHIFT' Then Fl := Fl Or FSHIFT
      Else If U = 'CONTROL' Then Fl := Fl Or FCONTROL
      Else If U <> 'ASCII' Then
      Begin
        RcErr('option d''acc'#130'l'#130'rateur inconnue : ' + TS);
        Exit;
      End;
      LxNext;
    End;
    If A^.N < MaxAcc Then
    Begin
      Inc(A^.N);
      A^.A[A^.N].Key := Key; A^.A[A^.N].Id := Id; A^.A[A^.N].IdName := Nm; A^.A[A^.N].Flags := Fl;
    End;
  End;
  LxNext;
End;

{ --- version --- }

Function PValueStr : String;
Var S : String;
Begin
  S := '';
  While Not Abort Do
  Begin
    If TK = tkStr Then S := S + PStr
    Else If (TK = tkNum) Or (TK = tkWord) Then Dummy := PExpr
    Else Break;
    If IsP(',') Then LxNext Else Break;
  End;
  While (S <> '') And (S[Length(S)] = #0) Do Delete(S, Length(S), 1);
  PValueStr := S;
End;

Procedure PVersion(R : PRes);
Var V : PVer; K : LongInt; U, B, Key : String;
Begin
  V := VerNew;
  R^.Ver := V;
  PMem(R);
  While Not Abort And Not IsBegin Do
  Begin
    If TK = tkEOF Then
    Begin
      RcErr('BEGIN attendu');
      Exit;
    End;
    U := UpStr(TS);
    If (U = 'FILEVERSION') Or (U = 'PRODUCTVERSION') Then
    Begin
      LxNext;
      For K := 0 To 3 Do
      Begin
        If U = 'FILEVERSION' Then V^.FV[K] := PExpr Else V^.PV[K] := PExpr;
        If IsP(',') Then LxNext Else Break;
      End;
    End
    Else If U = 'FILEFLAGSMASK' Then Begin LxNext; V^.Mask := PExpr; End
    Else If U = 'FILEFLAGS' Then Begin LxNext; V^.Flags := PExpr; End
    Else If U = 'FILEOS' Then Begin LxNext; V^.OS := PExpr; End
    Else If U = 'FILETYPE' Then Begin LxNext; V^.FType := PExpr; End
    Else If U = 'FILESUBTYPE' Then Begin LxNext; V^.SubType := PExpr; End
    Else If Not POptStmt(R) Then
    Begin
      RcErr('instruction inconnue dans VERSIONINFO : ' + TS);
      Exit;
    End;
  End;
  NeedBegin;
  While Not Abort And Not IsEnd Do
  Begin
    If TK = tkEOF Then
    Begin
      RcErr('END attendu');
      Exit;
    End;
    If IsW('BLOCK') Then
    Begin
      LxNext;
      B := UpStr(PStr);
      NeedBegin;
      While Not Abort And Not IsEnd Do
      Begin
        If TK = tkEOF Then
        Begin
          RcErr('END attendu');
          Exit;
        End;
        If IsW('BLOCK') And (B = 'STRINGFILEINFO') Then
        Begin
          LxNext;
          If V^.NB < MaxVB Then
          Begin
            Inc(V^.NB);
            V^.B[V^.NB].Lang := Copy(PStr, 1, 8);
            V^.B[V^.NB].NV := 0;
          End
          Else Dummy := Length(PStr);
          NeedBegin;
          While Not Abort And Not IsEnd Do
          Begin
            If Not IsW('VALUE') Then
            Begin
              RcErr('VALUE attendu');
              Exit;
            End;
            LxNext;
            Key := PStr;
            SkipComma;
            U := PValueStr;
            If (V^.NB > 0) And (V^.B[V^.NB].NV < MaxVK) Then
            Begin
              Inc(V^.B[V^.NB].NV);
              V^.B[V^.NB].Key[V^.B[V^.NB].NV] := Copy(Key, 1, 39);
              V^.B[V^.NB].Val[V^.B[V^.NB].NV] := Copy(U, 1, 127);
            End;
          End;
          LxNext;
        End
        Else If IsW('VALUE') Then
        Begin
          LxNext;
          Key := UpStr(PStr);
          While IsP(',') And Not Abort Do
          Begin
            LxNext;
            If Key = 'TRANSLATION' Then
            Begin
              K := PExpr;
              SkipComma;
              If V^.NTr < MaxTr Then
              Begin
                Inc(V^.NTr);
                V^.Tr[V^.NTr] := (K Shl 16) Or (PExpr And $FFFF);
              End
              Else Dummy := PExpr;
            End
            Else If TK = tkStr Then Dummy := Length(PStr)
            Else Dummy := PExpr;
          End;
        End
        Else
        Begin
          RcErr('BLOCK ou VALUE attendu');
          Exit;
        End;
      End;
      LxNext;
    End
    Else
    Begin
      RcErr('BLOCK attendu');
      Exit;
    End;
  End;
  LxNext;
End;

{ --- donnees en ligne (RCDATA, types de l'utilisateur, images de Borland) --- }

Procedure PData(Var B : TBuf);
Var K, D, V : LongInt; L : Boolean; S : String;
Begin
  NeedBegin;
  While Not Abort And Not IsEnd Do
  Begin
    If TK = tkEOF Then
    Begin
      RcErr('END attendu');
      Exit;
    End;
    If IsP(',') Then LxNext
    Else If TK = tkStr Then
    Begin
      S := TS;
      If TWide Then
      Begin
        For K := 1 To Length(S) Do
          If SrcCp = 850 Then BWord(B, OemToUni(Ord(S[K]))) Else BWord(B, AnsiToUni(Ord(S[K])));
      End
      Else
        For K := 1 To Length(S) Do BByte(B, Ord(S[K]));
      LxNext;
    End
    Else If TK = tkHex Then
    Begin
      S := TS; D := -1;
      For K := 1 To Length(S) Do
      Begin
        If S[K] In ['0'..'9'] Then V := Ord(S[K]) - 48
        Else If UpCase(S[K]) In ['A'..'F'] Then V := Ord(UpCase(S[K])) - 55
        Else V := -1;
        If V >= 0 Then
        Begin
          If D < 0 Then D := V
          Else
          Begin
            BByte(B, D * 16 + V);
            D := -1;
          End;
        End;
      End;
      LxNext;
    End
    Else
    Begin
      L := (TK = tkNum) And TLong;
      V := PExpr;
      If L Then BLong(B, V) Else BWord(B, V);
    End;
  End;
  LxNext;
End;

{ ressource dans un fichier ou dans un bloc BEGIN ... END }
Function PFileOrData(R : PRes; Var B : TBuf) : Boolean;
Var F, N : String; P : PBytes; L : LongInt;
Begin
  PFileOrData := False;
  If IsBegin Then
  Begin
    PData(B);
    PFileOrData := Not Abort;
    Exit;
  End;
  If (TK = tkStr) Or (TK = tkWord) Then
  Begin
    F := TS;
    LxNext;
    R^.FileRef := Copy(NameOnly(F), 1, 79);
    N := FindRcFile(F);
    If (N = '') Or Not LoadFile(N, P, L) Then
    Begin
      Inc(WarnN);
      ErrMsg := 'fichier introuvable : ' + F;
      Exit;
    End;
    BBytes(B, P, L);
    FreeFile(P, L);
    PFileOrData := True;
    Exit;
  End;
  RcErr('nom de fichier ou BEGIN attendu');
End;

Procedure PImage(R : PRes; Kind : LongInt);
Var B : TBuf; Ok : Boolean; G : PImgGrp;
Begin
  PMem(R);
  BInit(B);
  Ok := PFileOrData(R, B);
  If Abort Then
  Begin
    BDone(B);
    Exit;
  End;
  G := GrpNew(Kind);
  R^.Img := G;
  If Ok Then
  Begin
    Case Kind Of
      1 :
        Begin
          G^.N := 1;
          Ok := BmpRead(B.P, B.N, G^.Im[1]);
        End;
      2, 3 : Ok := IcoRead(B.P, B.N, G);
    Else
      Ok := AniRead(B.P, B.N, G);
    End;
  End;
  If Not Ok Then
  Begin
    { fichier absent ou illisible : image vide (le nom est garde) }
    Inc(WarnN);
    G^.N := 1;
    If Kind = 1 Then G^.Im[1].Bpp := 4 Else If Kind = 3 Then G^.Im[1].Bpp := 1 Else G^.Im[1].Bpp := 4;
    ImgDefPal(G^.Im[1]);
    Dummy := Ord(ImgAlloc(G^.Im[1], 32, 32, G^.Im[1].Bpp, 0, Ord(Kind <> 1)));
  End;
  BDone(B);
End;

Procedure PRaw(R : PRes);
Var B : TBuf;
Begin
  PMem(R);
  While Not Abort And Not IsBegin And (TK = tkWord) And POptStmt(R) Do ;
  BInit(B);
  Dummy := Ord(PFileOrData(R, B));
  R^.RawLen := B.N;
  R^.Raw := AllocB(B.N);
  MoveB(B.P, 0, R^.Raw, 0, B.N);
  BDone(B);
End;

{ lecture d'un script en memoire (ajoute au projet) }
Function RcParse(P : PBytes; N : LongInt) : Boolean;
Var R : PRes; Id, T : LongInt; Nm, U, S : String; B : TBuf;
Begin
  LxP := P; LxN := N; LxPos := 0; LxLine := 1; LxBOL := True; LxDir := False; PkHave := False;
  CondN := 0; NDef := 0; Abort := False; ErrMsg := ''; ErrLine := 0; EvalMode := 0; HdrDepth := 0;
  CurLang := 0; SymSrcCur := 0; SrcCp := RcCodePage;
  LxNext;
  While Not Abort And (TK <> tkEOF) Do
  Begin
    If IsW('STRINGTABLE') Then
    Begin
      LxNext;
      PStringTable;
      Continue;
    End;
    If IsW('LANGUAGE') Then
    Begin
      PLanguage(CurLang);
      Continue;
    End;
    If IsW('RCINCLUDE') Then
    Begin
      LxNext;
      LxNext;
      Continue;
    End;
    If (TK <> tkWord) And (TK <> tkNum) And (TK <> tkStr) Then
    Begin
      RcErr('nom de ressource attendu');
      Break;
    End;
    PName(Id, Nm);
    If Abort Then Break;
    R := ResNew(0);
    R^.Id := Id; R^.Name := Copy(Nm, 1, 63); R^.Lang := CurLang;
    If TK = tkNum Then
    Begin
      R^.RType := TV;
      LxNext;
      PRaw(R);
    End
    Else If TK = tkWord Then
    Begin
      U := UpStr(TS);
      LxNext;
      If (U = 'DIALOG') Or (U = 'DIALOGEX') Then
      Begin
        R^.RType := RT_DIALOG;
        PDialogRes(R, U = 'DIALOGEX');
      End
      Else If (U = 'MENU') Or (U = 'MENUEX') Then
      Begin
        R^.RType := RT_MENU;
        PMenuRes(R, U = 'MENUEX');
      End
      Else If U = 'ACCELERATORS' Then
      Begin
        R^.RType := RT_ACCELERATOR;
        PAccel(R);
      End
      Else If U = 'VERSIONINFO' Then
      Begin
        R^.RType := RT_VERSION;
        PVersion(R);
      End
      Else If U = 'BITMAP' Then
      Begin
        R^.RType := RT_BITMAP;
        PImage(R, 1);
      End
      Else If U = 'ICON' Then
      Begin
        R^.RType := RT_GROUP_ICON;
        PImage(R, 2);
      End
      Else If U = 'CURSOR' Then
      Begin
        R^.RType := RT_GROUP_CURSOR;
        PImage(R, 3);
      End
      Else If U = 'ANICURSOR' Then
      Begin
        R^.RType := RT_ANICURSOR;
        PImage(R, 4);
      End
      Else If U = 'ANIICON' Then
      Begin
        R^.RType := RT_ANIICON;
        PImage(R, 5);
      End
      Else If U = 'DLGINCLUDE' Then
      Begin
        R^.RType := RT_DLGINCLUDE;
        PMem(R);
        BInit(B);
        If TK = tkStr Then S := TS Else S := '';
        LxNext;
        BZStr(B, S, False);
        R^.RawLen := B.N; R^.Raw := AllocB(B.N);
        MoveB(B.P, 0, R^.Raw, 0, B.N);
        BDone(B);
      End
      Else
      Begin
        T := 0;
        If U = 'RCDATA' Then T := RT_RCDATA
        Else If U = 'FONT' Then T := RT_FONT
        Else If U = 'MESSAGETABLE' Then T := RT_MESSAGETABLE
        Else If U = 'HTML' Then T := RT_HTML
        Else If U = 'PLUGPLAY' Then T := RT_PLUGPLAY
        Else If U = 'VXD' Then T := RT_VXD;
        R^.RType := T;
        If T = 0 Then R^.TName := Copy(U, 1, 31);
        PRaw(R);
      End;
    End
    Else
    Begin
      RcErr('type de ressource attendu');
      ResFree(R);
      Break;
    End;
    If Abort Then
    Begin
      ResFree(R);
      Break;
    End;
    If ResAdd(R) = 0 Then RcErr('trop de ressources');
  End;
  RcParse := Not Abort;
End;

{ ==================================================================== }
{ Ecriture des scripts .RC (TODO 06) et des en-tetes .H                 }
{ ==================================================================== }

Var
  InlineImg : Boolean;        { images en ligne dans le script (comme Borland) }
  WriteErr : String;

{ chaine d'un script ("" pour ", \ pour les caracteres de controle) }
Function RcEsc(Const S : String) : String;
Var K : LongInt; R : String; C : Char;
Begin
  R := '';
  For K := 1 To Length(S) Do
  Begin
    C := S[K];
    If C = '"' Then R := R + '""'
    Else If C = '\' Then R := R + '\\'
    Else If C = #10 Then R := R + '\n'
    Else If C = #9 Then R := R + '\t'
    Else If C = #13 Then R := R + '\r'
    Else If C = #7 Then R := R + '\a'
    Else If C < ' ' Then R := R + '\' + Chr(48 + (Ord(C) Shr 6)) + Chr(48 + ((Ord(C) Shr 3) And 7)) + Chr(48 + (Ord(C) And 7))
    Else R := R + C;
  End;
  RcEsc := R;
End;

Function RcQ(Const S : String) : String;
Begin
  RcQ := '"' + RcEsc(S) + '"';
End;

{ ligne du script, convertie dans la page de codes du script }
Procedure RcLine(Var B : TBuf; Const S : String);
Begin
  If RcCodePage = 850 Then BLine(B, S) Else BLine(B, OemToAnsiS(S));
End;

{ options de memoire : relues a partir de 0 (DISCARDABLE = MOVEABLE PURE DISCARDABLE) }
Function MemText(M : LongInt) : String;
Var S : String;
Begin
  If M = DefMem Then
  Begin
    MemText := '';
    Exit;
  End;
  S := '';
  If (M And $40) <> 0 Then S := ' PRELOAD';
  If (M And $1000) <> 0 Then
  Begin
    S := S + ' DISCARDABLE';
    If (M And $10) = 0 Then S := S + ' FIXED';
    If (M And $20) = 0 Then S := S + ' IMPURE';
  End
  Else
  Begin
    If (M And $10) <> 0 Then S := S + ' MOVEABLE';
    If (M And $20) <> 0 Then S := S + ' PURE';
  End;
  If S = '' Then S := ' FIXED';
  MemText := S;
End;

Function LangStmt(L : LongInt) : String;
Var K : LongInt;
Begin
  K := LangIx(L);
  If (K > 0) And (L <> 0) Then LangStmt := 'LANGUAGE ' + LangP[K] + ', ' + LangS[K]
  Else LangStmt := 'LANGUAGE ' + Hex0x(L And $3FF) + ', ' + Hex0x(L Shr 10);
End;

{ mot cle d'un controle selon sa classe et son style ('' : CONTROL) }
Function CtlKw(Const C : TCtl) : String;
Var T : LongInt; K : String;
Begin
  K := '';
  Case C.Cls Of
    CL_BUTTON :
      Begin
        T := C.Style And $F;
        Case T Of
          0 : K := 'PUSHBUTTON';
          1 : K := 'DEFPUSHBUTTON';
          2 : K := 'CHECKBOX';
          3 : K := 'AUTOCHECKBOX';
          4 : K := 'RADIOBUTTON';
          5 : K := 'STATE3';
          6 : K := 'AUTO3STATE';
          7 : K := 'GROUPBOX';
          9 : K := 'AUTORADIOBUTTON';
          10 : K := 'PUSHBOX';
        End;
      End;
    CL_STATIC :
      Begin
        T := C.Style And $1F;
        Case T Of
          0 : K := 'LTEXT';
          1 : K := 'CTEXT';
          2 : K := 'RTEXT';
          3 : K := 'ICON';
        End;
      End;
    CL_EDIT : K := 'EDITTEXT';
    CL_LISTBOX : K := 'LISTBOX';
    CL_COMBOBOX : K := 'COMBOBOX';
    CL_SCROLLBAR : K := 'SCROLLBAR';
  End;
  If (K = 'EDITTEXT') Or (K = 'LISTBOX') Or (K = 'COMBOBOX') Or (K = 'SCROLLBAR') Then
  Begin
    If (C.Text <> '') Or (C.TextOrd >= 0) Then K := '';
  End
  Else If (K <> '') And (K <> 'ICON') And (C.TextOrd >= 0) Then K := '';
  CtlKw := K;
End;

{ texte d'un controle dans le script }
Function CtlTextRC(Const C : TCtl) : String;
Begin
  If C.TextOrd >= 0 Then CtlTextRC := IdText(C.TextOrd, C.Text) Else CtlTextRC := RcQ(C.Text);
End;

{ difference de style avec le defaut du mot cle : "A | B | NOT C" }
Function StyleDiff(Cls, Def, St : LongInt) : String;
Var Add, Rem, K, G, Mask, GF, B, T, DT : LongInt; S, U : String;
Begin
  ClsEnum(Cls, G, Mask, GF);
  S := '';
  T := St And Mask; DT := Def And Mask;
  If T <> DT Then
  Begin
    If (T Or DT) = T Then S := EnumName(G, T)
    Else S := 'NOT ' + EnumName(G, DT) + ' | ' + EnumName(G, T);
  End;
  St := St And Not Mask; Def := Def And Not Mask;
  Add := St And Not Def; Rem := Def And Not St;
  If Add <> 0 Then
  Begin
    U := BitNames(Add And $FFFF, GF, 0, 0);
    If U <> '' Then
    Begin
      If S <> '' Then S := S + ' | ';
      S := S + U;
    End;
    U := BitNames(Add And Not $FFFF, 0, 1, 0);
    If U <> '' Then
    Begin
      If S <> '' Then S := S + ' | ';
      S := S + U;
    End;
  End;
  For K := 0 To 31 Do
  Begin
    B := 1 Shl K;
    If (Rem And B) <> 0 Then
    Begin
      If (B And $FFFF) <> 0 Then U := BitNames(B, GF, 0, 0) Else U := BitNames(B, 0, 1, 0);
      If S <> '' Then S := S + ' | ';
      S := S + 'NOT ' + U;
    End;
  End;
  StyleDiff := S;
End;

Procedure RcControl(Var B : TBuf; Const C : TCtl; Ex : Boolean);
Var K, S, Tail, St : String; Cls, Base : LongInt; HasText : Boolean;
Begin
  K := CtlKw(C);
  Tail := '';
  If C.ExStyle <> 0 Then Tail := ', ' + BitNames(C.ExStyle, 15, 0, 0);
  If Ex And (C.HelpId <> 0) Then
  Begin
    If Tail = '' Then Tail := ', 0';
    Tail := Tail + ', ' + IStr(C.HelpId);
  End;
  If K = '' Then
  Begin
    St := CtlStyleNames(C.Cls, C.Style And Not (WW_CHILD Or WW_VISIBLE));
    If (C.Style And WW_VISIBLE) = 0 Then St := St + ' | NOT WS_VISIBLE';
    If (C.Style And WW_CHILD) = 0 Then St := St + ' | NOT WS_CHILD';
    If (C.Cls = 0) Then S := RcQ(C.ClsName)
    Else If (C.Cls >= CL_BUTTON) And (C.Cls <= CL_COMBOBOX) Then S := RcQ(ClsText(C))
    Else S := IStr(C.Cls);
    RcLine(B, '    CONTROL ' + CtlTextRC(C) + ', ' + IdText(C.Id, C.IdName) + ', ' + S + ', ' + St + ', ' +
              IStr(C.X) + ', ' + IStr(C.Y) + ', ' + IStr(C.W) + ', ' + IStr(C.H) + Tail);
    Exit;
  End;
  Dummy := Ord(KwBase(K, Cls, Base, HasText));
  St := StyleDiff(C.Cls, Base, C.Style);
  If (St = '') And (Tail <> '') Then St := '0';
  If St <> '' Then St := ', ' + St;
  S := '    ' + PadR(K, 16);
  If HasText Then S := S + CtlTextRC(C) + ', ';
  S := S + IdText(C.Id, C.IdName) + ', ' + IStr(C.X) + ', ' + IStr(C.Y);
  If (K <> 'ICON') Or (C.W <> 0) Or (C.H <> 0) Or (St <> '') Then S := S + ', ' + IStr(C.W) + ', ' + IStr(C.H);
  RcLine(B, S + St + Tail);
End;

Procedure RcDialog(Var B : TBuf; R : PRes);
Var D : PDialog; S : String; K, St : LongInt;
Begin
  D := R^.Dlg;
  S := ResNameRC(R) + ' ' + TypeKw(R) + MemText(R^.Mem) + ' ' + IStr(D^.X) + ', ' + IStr(D^.Y) + ', ' +
       IStr(D^.W) + ', ' + IStr(D^.H);
  If D^.Ex And (D^.HelpId <> 0) Then S := S + ', ' + IStr(D^.HelpId);
  RcLine(B, S);
  St := D^.Style And Not DS_SETFONT;
  RcLine(B, 'STYLE ' + BitNames(St, 0, 2, 3));
  If St = 0 Then
  Begin
    B.N := B.N - 2;
    BText(B, '0');
    BByte(B, 13); BByte(B, 10);
  End;
  If D^.ExStyle <> 0 Then RcLine(B, 'EXSTYLE ' + BitNames(D^.ExStyle, 15, 0, 0));
  If D^.Caption <> '' Then RcLine(B, 'CAPTION ' + RcQ(D^.Caption));
  If (D^.Style And DS_SETFONT) <> 0 Then
  Begin
    S := 'FONT ' + IStr(D^.FontSize) + ', ' + RcQ(D^.FontName);
    If D^.Ex Then S := S + ', ' + IStr(D^.Weight) + ', ' + IStr(D^.Italic) + ', ' + IStr(D^.Charset);
    RcLine(B, S);
  End;
  If D^.MenuOrd >= 0 Then RcLine(B, 'MENU ' + IdText(D^.MenuOrd, D^.MenuName))
  Else If D^.MenuName <> '' Then RcLine(B, 'MENU ' + D^.MenuName);
  If D^.ClassName <> '' Then RcLine(B, 'CLASS ' + RcQ(D^.ClassName));
  RcLine(B, 'BEGIN');
  For K := 1 To D^.N Do RcControl(B, D^.C[K], D^.Ex);
  RcLine(B, 'END');
End;

Function MenuOpts(F : LongInt) : String;
Var S : String;
Begin
  S := '';
  If (F And MF_GRAYED) <> 0 Then S := S + ', GRAYED';
  If (F And MF_DISABLED) <> 0 Then S := S + ', INACTIVE';
  If (F And MF_CHECKED) <> 0 Then S := S + ', CHECKED';
  If (F And MF_MENUBREAK) <> 0 Then S := S + ', MENUBREAK';
  If (F And MF_MENUBARBREAK) <> 0 Then S := S + ', MENUBARBREAK';
  If (F And MF_HELP) <> 0 Then S := S + ', HELP';
  MenuOpts := S;
End;

Procedure RcMenu(Var B : TBuf; R : PRes);
Var M : PMenu; K, L, J : LongInt; Ind : String;
Begin
  M := R^.Mnu;
  RcLine(B, ResNameRC(R) + ' MENU' + MemText(R^.Mem));
  RcLine(B, 'BEGIN');
  L := 0;
  For K := 1 To M^.N Do
  Begin
    While L > M^.M[K].Level Do
    Begin
      Ind := '';
      For J := 0 To L Do Ind := Ind + '  ';
      Dec(L);
      RcLine(B, Copy(Ind, 1, Length(Ind) - 2) + 'END');
    End;
    L := M^.M[K].Level;
    Ind := '  ';
    For J := 1 To L Do Ind := Ind + '  ';
    If ((M^.M[K].Flags And MF_POPUP) <> 0) And MHasKids(M, K) Then
    Begin
      RcLine(B, Ind + 'POPUP ' + RcQ(M^.M[K].Text) + MenuOpts(M^.M[K].Flags));
      RcLine(B, Ind + 'BEGIN');
    End
    Else If (M^.M[K].Flags And MF_SEP) <> 0 Then RcLine(B, Ind + 'MENUITEM SEPARATOR')
    Else RcLine(B, Ind + 'MENUITEM ' + RcQ(M^.M[K].Text) + ', ' + IdText(M^.M[K].Id, M^.M[K].IdName) +
                MenuOpts(M^.M[K].Flags));
  End;
  While L > 0 Do
  Begin
    Ind := '';
    For J := 1 To L Do Ind := Ind + '  ';
    RcLine(B, Ind + 'END');
    Dec(L);
  End;
  RcLine(B, 'END');
End;

Procedure RcStrings(Var B : TBuf; R : PRes);
Var K : LongInt;
Begin
  RcLine(B, 'STRINGTABLE' + MemText(R^.Mem));
  RcLine(B, 'BEGIN');
  For K := 1 To R^.Str^.N Do
    RcLine(B, '  ' + IdText(R^.Str^.E[K]^.Id, R^.Str^.E[K]^.IdName) + ', ' + RcQ(R^.Str^.E[K]^.Text));
  RcLine(B, 'END');
End;

Function AccKeyText(Key, Fl : LongInt) : String;
Begin
  If (Fl And FVIRTKEY) <> 0 Then AccKeyText := VkText(Key)
  Else If (Key >= 1) And (Key <= 26) Then AccKeyText := '"^' + Chr(Key + 64) + '"'
  Else If (Key > 32) And (Key < 127) And (Key <> 34) And (Key <> 92) Then AccKeyText := '"' + Chr(Key) + '"'
  Else AccKeyText := IStr(Key);
End;

Function AccOpts(Fl : LongInt) : String;
Var S : String;
Begin
  S := '';
  If (Fl And FVIRTKEY) <> 0 Then S := S + ', VIRTKEY';
  If (Fl And FNOINVERT) <> 0 Then S := S + ', NOINVERT';
  If (Fl And FALT) <> 0 Then S := S + ', ALT';
  If (Fl And FSHIFT) <> 0 Then S := S + ', SHIFT';
  If (Fl And FCONTROL) <> 0 Then S := S + ', CONTROL';
  AccOpts := S;
End;

Procedure RcAccel(Var B : TBuf; R : PRes);
Var K : LongInt; A : ^TAcc;
Begin
  RcLine(B, ResNameRC(R) + ' ACCELERATORS' + MemText(R^.Mem));
  RcLine(B, 'BEGIN');
  For K := 1 To R^.Acc^.N Do
  Begin
    A := @R^.Acc^.A[K];
    RcLine(B, '  ' + AccKeyText(A^.Key, A^.Flags) + ', ' + IdText(A^.Id, A^.IdName) + AccOpts(A^.Flags));
  End;
  RcLine(B, 'END');
End;

Function CstNameOf(V, G : LongInt; Const Prefix : String) : String;
Var K : LongInt;
Begin
  For K := 1 To NCst Do
    If (CstGrp[K] = G) And (CstVal[K] = V) And (Copy(CstName[K], 1, Length(Prefix)) = Prefix) Then
    Begin
      CstNameOf := CstName[K];
      Exit;
    End;
  CstNameOf := Hex0x(V);
End;

Procedure RcVersion(Var B : TBuf; R : PRes);
Var V : PVer; K, J : LongInt; S : String;
Begin
  V := R^.Ver;
  RcLine(B, ResNameRC(R) + ' VERSIONINFO' + MemText(R^.Mem));
  RcLine(B, 'FILEVERSION ' + IStr(V^.FV[0]) + ', ' + IStr(V^.FV[1]) + ', ' + IStr(V^.FV[2]) + ', ' + IStr(V^.FV[3]));
  RcLine(B, 'PRODUCTVERSION ' + IStr(V^.PV[0]) + ', ' + IStr(V^.PV[1]) + ', ' + IStr(V^.PV[2]) + ', ' +
            IStr(V^.PV[3]));
  RcLine(B, 'FILEFLAGSMASK ' + Hex0x(V^.Mask));
  RcLine(B, 'FILEFLAGS ' + Hex0x(V^.Flags));
  RcLine(B, 'FILEOS ' + CstNameOf(V^.OS, 16, 'VOS'));
  RcLine(B, 'FILETYPE ' + CstNameOf(V^.FType, 16, 'VFT_'));
  RcLine(B, 'FILESUBTYPE ' + Hex0x(V^.SubType));
  RcLine(B, 'BEGIN');
  If V^.NB > 0 Then
  Begin
    RcLine(B, '  BLOCK "StringFileInfo"');
    RcLine(B, '  BEGIN');
    For K := 1 To V^.NB Do
    Begin
      RcLine(B, '    BLOCK ' + RcQ(V^.B[K].Lang));
      RcLine(B, '    BEGIN');
      For J := 1 To V^.B[K].NV Do
        RcLine(B, '      VALUE ' + RcQ(V^.B[K].Key[J]) + ', ' + RcQ(V^.B[K].Val[J]));
      RcLine(B, '    END');
    End;
    RcLine(B, '  END');
  End;
  If V^.NTr > 0 Then
  Begin
    RcLine(B, '  BLOCK "VarFileInfo"');
    RcLine(B, '  BEGIN');
    S := '    VALUE "Translation"';
    For K := 1 To V^.NTr Do S := S + ', ' + Hex0x(V^.Tr[K] Shr 16) + ', ' + IStr(V^.Tr[K] And $FFFF);
    RcLine(B, S);
    RcLine(B, '  END');
  End;
  RcLine(B, 'END');
End;

{ donnees en ligne : chaines de 16 octets ("\x" pour les octets non imprimables) }
Procedure RcData(Var B : TBuf; P : PBytes; N : LongInt; Hex : Boolean);
Var K, J, C : LongInt; S : String; WasHex : Boolean;
Begin
  RcLine(B, 'BEGIN');
  K := 0;
  While K < N Do
  Begin
    If Hex Then
    Begin
      S := '  ''';
      For J := K To MinI(N, K + 16) - 1 Do
      Begin
        If J > K Then S := S + ' ';
        S := S + HexL(P^[J], 2);
      End;
      S := S + '''';
    End
    Else
    Begin
      S := '  "';
      WasHex := False;
      For J := K To MinI(N, K + 16) - 1 Do
      Begin
        C := P^[J];
        If (C = 34) Then
        Begin
          S := S + '""'; WasHex := False;
        End
        Else If C = 92 Then
        Begin
          S := S + '\\'; WasHex := False;
        End
        Else If (C >= 32) And (C < 127) And Not (WasHex And (Chr(C) In ['0'..'9', 'A'..'F', 'a'..'f'])) Then
        Begin
          S := S + Chr(C); WasHex := False;
        End
        Else
        Begin
          S := S + '\x' + HexL(C, 2); WasHex := True;
        End;
      End;
      S := S + '"';
    End;
    BLine(B, S);
    K := K + 16;
  End;
  RcLine(B, 'END');
End;

{ noms de fichiers des images (8.3, uniques) }
Procedure AssignFileRefs;
Var K, J, N : LongInt; R : PRes; Base, E, S, Nm : String; Dup : Boolean;
Begin
  For K := 1 To NRes Do
  Begin
    R := Res[K];
    If (R^.Img = Nil) Or (R^.FileRef <> '') Then Continue;
    Case R^.Img^.Kind Of
      1 : Begin Base := 'B'; E := '.BMP'; End;
      2 : Begin Base := 'I'; E := '.ICO'; End;
      3 : Begin Base := 'C'; E := '.CUR'; End;
    Else
      Begin Base := 'A'; E := '.ANI'; End;
    End;
    If R^.Id >= 0 Then Nm := IStr(R^.Id) Else Nm := '';
    S := UpStr(R^.Name);
    If R^.Id < 0 Then
      For J := 1 To Length(S) Do
        If S[J] In ['A'..'Z', '0'..'9', '_'] Then Nm := Nm + S[J];
    Base := Copy(Base + Nm, 1, 8);
    N := 0;
    Repeat
      If N = 0 Then S := Base + E Else S := Copy(Base, 1, 8 - Length(IStr(N))) + IStr(N) + E;
      Dup := False;
      For J := 1 To NRes Do
        If (J <> K) And (UpStr(Res[J]^.FileRef) = S) Then Dup := True;
      Inc(N);
    Until Not Dup;
    R^.FileRef := S;
  End;
End;

{ contenu du fichier d'une ressource (image ou donnees) }
Procedure ResFileData(R : PRes; Var T : TBuf);
Begin
  If R^.Img <> Nil Then
  Begin
    Case R^.Img^.Kind Of
      1 : BmpWrite(T, R^.Img^.Im[1]);
      2 : IcoWrite(T, R^.Img, False);
      3 : IcoWrite(T, R^.Img, True);
    Else
      AniWrite(T, R^.Img);
    End;
  End
  Else BBytes(T, R^.Raw, R^.RawLen);
End;

{ une ressource dans le script ; Dir : repertoire des fichiers (vide : aucun fichier ecrit) }
Procedure RcRes(Var B : TBuf; R : PRes; Const Dir : String);
Var T : TBuf;
Begin
  Case ResKind(R) Of
    'D' : RcDialog(B, R);
    'M' : RcMenu(B, R);
    'S' : RcStrings(B, R);
    'A' : RcAccel(B, R);
    'V' : RcVersion(B, R);
  Else
    Begin
      If R^.RType = RT_DLGINCLUDE Then
      Begin
        PushIn(R^.Raw, R^.RawLen);
        Dummy := 0;
        RcLine(B, ResNameRC(R) + ' DLGINCLUDE' + MemText(R^.Mem) + ' ' + RcQ(IZStr(Dummy, False)));
        PopIn;
        Exit;
      End;
      If (R^.Img <> Nil) And InlineImg Then
      Begin
        RcLine(B, ResNameRC(R) + ' ' + TypeKw(R) + MemText(R^.Mem));
        BInit(T);
        ResFileData(R, T);
        RcData(B, T.P, T.N, True);
        BDone(T);
        Exit;
      End;
      If (R^.Img <> Nil) Or (R^.FileRef <> '') Then
      Begin
        RcLine(B, ResNameRC(R) + ' ' + TypeKw(R) + MemText(R^.Mem) + ' ' + RcQ(R^.FileRef));
        If Dir <> '' Then
        Begin
          BInit(T);
          ResFileData(R, T);
          If Not SaveBuf(Dir + R^.FileRef, T) Then WriteErr := Dir + R^.FileRef;
          BDone(T);
        End;
        Exit;
      End;
      RcLine(B, ResNameRC(R) + ' ' + TypeKw(R) + MemText(R^.Mem));
      RcData(B, R^.Raw, R^.RawLen, False);
    End;
  End;
End;

{ script complet ; Dir : ou ecrire les fichiers des images (vide : aucun) }
Procedure RcWrite(Var B : TBuf; Const Title, Dir : String);
Var K, L : LongInt;
Begin
  WriteErr := '';
  If Not InlineImg Then AssignFileRefs;
  RcLine(B, '// Script de ressources ' + Title);
  RcLine(B, '// '#130'crit par l''Atelier de ressources OS2-Zero');
  RcLine(B, '');
  RcLine(B, '#pragma code_page(' + IStr(RcCodePage) + ')');
  For K := 1 To NInc Do RcLine(B, IncLine[K]);
  L := 0;
  For K := 1 To NSym Do
    If SymSrc[K] = 0 Then
    Begin
      If L = 0 Then RcLine(B, '');
      Inc(L);
      RcLine(B, '#define ' + SymName[K] + ' ' + IStr(SymVal[K]));
    End;
  L := 0;
  For K := 1 To NRes Do
  Begin
    RcLine(B, '');
    If Res[K]^.Lang <> L Then
    Begin
      RcLine(B, LangStmt(Res[K]^.Lang));
      RcLine(B, '');
      L := Res[K]^.Lang;
    End;
    RcRes(B, Res[K], Dir);
  End;
End;

{ en-tete .H des identificateurs (symboles venus d'un en-tete) }
Procedure HdrWrite(Var B : TBuf);
Var K : LongInt;
Begin
  RcLine(B, '// Identificateurs des ressources');
  RcLine(B, '// '#130'crit par l''Atelier de ressources OS2-Zero');
  RcLine(B, '');
  For K := 1 To NSym Do
    If SymSrc[K] = 1 Then RcLine(B, '#define ' + PadR(SymName[K], 31) + ' ' + IStr(SymVal[K]));
End;

{ ==================================================================== }
{ Export en script de ressources d'OS/2                                 }
{ ==================================================================== }

Function Os2Text(Const S : String) : String;
Var K : LongInt; R : String;
Begin
  R := '';
  K := 1;
  While K <= Length(S) Do
  Begin
    If (S[K] = '&') And (K < Length(S)) And (S[K + 1] = '&') Then
    Begin
      R := R + '&';
      Inc(K);
    End
    Else If S[K] = '&' Then R := R + '~'
    Else R := R + S[K];
    Inc(K);
  End;
  Os2Text := RcQ(R);
End;

Function Os2Id(Id : LongInt; Const Nm : String) : String;
Begin
  If Id = 1 Then Os2Id := 'DID_OK'
  Else If Id = 2 Then Os2Id := 'DID_CANCEL'
  Else Os2Id := IdText(Id, Nm);
End;

Function Os2Vk(V : LongInt) : String;
Begin
  Case V Of
    8 : Os2Vk := 'VK_BACKSPACE';
    9 : Os2Vk := 'VK_TAB';
    $D : Os2Vk := 'VK_NEWLINE';
    $1B : Os2Vk := 'VK_ESC';
    $20 : Os2Vk := 'VK_SPACE';
    $21 : Os2Vk := 'VK_PAGEUP';
    $22 : Os2Vk := 'VK_PAGEDOWN';
    $23 : Os2Vk := 'VK_END';
    $24 : Os2Vk := 'VK_HOME';
    $25 : Os2Vk := 'VK_LEFT';
    $26 : Os2Vk := 'VK_UP';
    $27 : Os2Vk := 'VK_RIGHT';
    $28 : Os2Vk := 'VK_DOWN';
    $2D : Os2Vk := 'VK_INSERT';
    $2E : Os2Vk := 'VK_DELETE';
  Else
    If (V >= $70) And (V <= $87) Then Os2Vk := 'VK_F' + IStr(V - $6F)
    Else Os2Vk := '';
  End;
End;

Procedure Os2Dialog(Var B : TBuf; R : PRes);
Var D : PDialog; K, Y, T : LongInt; C : ^TCtl; S, Fcf, X : String;
Begin
  D := R^.Dlg;
  RcLine(B, 'DLGTEMPLATE ' + ResNameRC(R) + ' LOADONCALL MOVEABLE DISCARDABLE');
  RcLine(B, 'BEGIN');
  Fcf := '';
  If (D^.Style And WW_CAPTION) = WW_CAPTION Then Fcf := 'FCF_TITLEBAR';
  If (D^.Style And WW_SYSMENU) <> 0 Then
  Begin
    If Fcf <> '' Then Fcf := Fcf + ' | ';
    Fcf := Fcf + 'FCF_SYSMENU';
  End;
  If (D^.Style And WW_THICKFRAME) <> 0 Then X := 'FCF_SIZEBORDER' Else X := 'FCF_DLGBORDER';
  If Fcf <> '' Then Fcf := Fcf + ' | ';
  Fcf := Fcf + X;
  RcLine(B, '  DIALOG ' + Os2Text(D^.Caption) + ', ' + ResNameRC(R) + ', ' + IStr(D^.X) + ', ' + IStr(D^.Y) + ', ' +
            IStr(D^.W) + ', ' + IStr(D^.H) + ', WS_VISIBLE, ' + Fcf);
  If D^.FontName <> '' Then RcLine(B, '  PRESPARAMS PP_FONTNAMESIZE, "' + IStr(D^.FontSize) + '.Helv"');
  RcLine(B, '  BEGIN');
  For K := 1 To D^.N Do
  Begin
    C := @D^.C[K];
    Y := D^.H - C^.Y - C^.H;
    X := IStr(C^.X) + ', ' + IStr(Y) + ', ' + IStr(C^.W) + ', ' + IStr(C^.H);
    S := '';
    Case C^.Cls Of
      CL_BUTTON :
        Begin
          T := C^.Style And $F;
          Case T Of
            0, $A : S := 'PUSHBUTTON ' + Os2Text(C^.Text) + ', ' + Os2Id(C^.Id, C^.IdName) + ', ' + X;
            1 : S := 'DEFPUSHBUTTON ' + Os2Text(C^.Text) + ', ' + Os2Id(C^.Id, C^.IdName) + ', ' + X;
            2, 3 : S := 'AUTOCHECKBOX ' + Os2Text(C^.Text) + ', ' + Os2Id(C^.Id, C^.IdName) + ', ' + X;
            4, 9 : S := 'AUTORADIOBUTTON ' + Os2Text(C^.Text) + ', ' + Os2Id(C^.Id, C^.IdName) + ', ' + X;
            5, 6 : S := 'CONTROL ' + Os2Text(C^.Text) + ', ' + Os2Id(C^.Id, C^.IdName) + ', ' + X +
                        ', WC_BUTTON, BS_AUTO3STATE | WS_VISIBLE';
            7 : S := 'GROUPBOX ' + Os2Text(C^.Text) + ', ' + Os2Id(C^.Id, C^.IdName) + ', ' + X;
          Else
            S := 'CONTROL ' + Os2Text(C^.Text) + ', ' + Os2Id(C^.Id, C^.IdName) + ', ' + X +
                 ', WC_BUTTON, BS_USERBUTTON | WS_VISIBLE';
          End;
        End;
      CL_STATIC :
        Begin
          T := C^.Style And $1F;
          Case T Of
            0 : S := 'LTEXT ' + Os2Text(C^.Text) + ', ' + Os2Id(C^.Id, C^.IdName) + ', ' + X;
            1 : S := 'CTEXT ' + Os2Text(C^.Text) + ', ' + Os2Id(C^.Id, C^.IdName) + ', ' + X;
            2 : S := 'RTEXT ' + Os2Text(C^.Text) + ', ' + Os2Id(C^.Id, C^.IdName) + ', ' + X;
            3 : S := 'ICON ' + CtlTextRC(C^) + ', ' + Os2Id(C^.Id, C^.IdName) + ', ' + X;
            4, 5, 6 : S := 'CONTROL "", ' + Os2Id(C^.Id, C^.IdName) + ', ' + X + ', WC_STATIC, SS_FGNDRECT | WS_VISIBLE';
          Else
            S := 'CONTROL "", ' + Os2Id(C^.Id, C^.IdName) + ', ' + X + ', WC_STATIC, SS_FGNDFRAME | WS_VISIBLE';
          End;
        End;
      CL_EDIT :
        If (C^.Style And WES_MULTILINE) <> 0 Then
          S := 'MLE "", ' + Os2Id(C^.Id, C^.IdName) + ', ' + X + ', MLS_BORDER | MLS_VSCROLL | MLS_WORDWRAP'
        Else S := 'ENTRYFIELD "", ' + Os2Id(C^.Id, C^.IdName) + ', ' + X + ', ES_MARGIN';
      CL_LISTBOX : S := 'LISTBOX ' + Os2Id(C^.Id, C^.IdName) + ', ' + X;
      CL_COMBOBOX :
        Begin
          Case C^.Style And 3 Of
            2 : S := 'CBS_DROPDOWN';
            3 : S := 'CBS_DROPDOWNLIST';
          Else
            S := 'CBS_SIMPLE';
          End;
          S := 'COMBOBOX "", ' + Os2Id(C^.Id, C^.IdName) + ', ' + X + ', ' + S;
        End;
      CL_SCROLLBAR :
        If (C^.Style And 1) <> 0 Then S := 'CONTROL "", ' + Os2Id(C^.Id, C^.IdName) + ', ' + X + ', WC_SCROLLBAR, SBS_VERT | WS_VISIBLE'
        Else S := 'CONTROL "", ' + Os2Id(C^.Id, C^.IdName) + ', ' + X + ', WC_SCROLLBAR, SBS_HORZ | WS_VISIBLE';
    Else
      S := 'CONTROL ' + Os2Text(C^.Text) + ', ' + Os2Id(C^.Id, C^.IdName) + ', ' + X + ', ' + RcQ(C^.ClsName) +
           ', WS_VISIBLE';
    End;
    If (C^.Style And WW_GROUP) <> 0 Then
    Begin
      If (Copy(S, 1, 7) = 'CONTROL') Or (Copy(S, 1, 10) = 'ENTRYFIELD') Or (Copy(S, 1, 3) = 'MLE') Or
         (Copy(S, 1, 8) = 'COMBOBOX') Then S := S + ' | WS_GROUP'
      Else S := S + ', WS_GROUP';
    End;
    RcLine(B, '    ' + S);
  End;
  RcLine(B, '  END');
  RcLine(B, 'END');
End;

Procedure Os2Menu(Var B : TBuf; R : PRes);
Var M : PMenu; K, L, J : LongInt; Ind, Op : String;
Begin
  M := R^.Mnu;
  RcLine(B, 'MENU ' + ResNameRC(R) + ' LOADONCALL MOVEABLE DISCARDABLE');
  RcLine(B, 'BEGIN');
  L := 0;
  For K := 1 To M^.N Do
  Begin
    While L > M^.M[K].Level Do
    Begin
      Ind := '';
      For J := 1 To L Do Ind := Ind + '  ';
      RcLine(B, Ind + 'END');
      Dec(L);
    End;
    L := M^.M[K].Level;
    Ind := '  ';
    For J := 1 To L Do Ind := Ind + '  ';
    Op := '';
    If (M^.M[K].Flags And (MF_GRAYED Or MF_DISABLED)) <> 0 Then Op := ', , MIA_DISABLED';
    If (M^.M[K].Flags And MF_CHECKED) <> 0 Then
      If Op = '' Then Op := ', , MIA_CHECKED' Else Op := Op + ' | MIA_CHECKED';
    If ((M^.M[K].Flags And MF_POPUP) <> 0) And MHasKids(M, K) Then
    Begin
      RcLine(B, Ind + 'SUBMENU ' + Os2Text(M^.M[K].Text) + ', ' + IStr(9000 + K) + Op);
      RcLine(B, Ind + 'BEGIN');
    End
    Else If (M^.M[K].Flags And MF_SEP) <> 0 Then RcLine(B, Ind + 'MENUITEM SEPARATOR')
    Else RcLine(B, Ind + 'MENUITEM ' + Os2Text(M^.M[K].Text) + ', ' + Os2Id(M^.M[K].Id, M^.M[K].IdName) + Op);
  End;
  While L > 0 Do
  Begin
    Ind := '';
    For J := 1 To L Do Ind := Ind + '  ';
    RcLine(B, Ind + 'END');
    Dec(L);
  End;
  RcLine(B, 'END');
End;

Procedure Os2Accel(Var B : TBuf; R : PRes);
Var K : LongInt; A : ^TAcc; S, Key : String;
Begin
  RcLine(B, 'ACCELTABLE ' + ResNameRC(R));
  RcLine(B, 'BEGIN');
  For K := 1 To R^.Acc^.N Do
  Begin
    A := @R^.Acc^.A[K];
    Key := '';
    If (A^.Flags And FVIRTKEY) <> 0 Then
    Begin
      Key := Os2Vk(A^.Key);
      If Key <> '' Then S := Key + ', ' + IdText(A^.Id, A^.IdName) + ', VIRTUALKEY'
      Else S := '"' + Chr(A^.Key And 127) + '", ' + IdText(A^.Id, A^.IdName) + ', CHAR';
    End
    Else If (A^.Key >= 1) And (A^.Key <= 26) Then
      S := '"' + Chr(A^.Key + 64) + '", ' + IdText(A^.Id, A^.IdName) + ', CHAR, CONTROL'
    Else S := '"' + Chr(A^.Key And 127) + '", ' + IdText(A^.Id, A^.IdName) + ', CHAR';
    If (A^.Flags And FALT) <> 0 Then S := S + ', ALT';
    If (A^.Flags And FSHIFT) <> 0 Then S := S + ', SHIFT';
    If (A^.Flags And FCONTROL) <> 0 Then S := S + ', CONTROL';
    RcLine(B, '  ' + S);
  End;
  RcLine(B, 'END');
End;

Procedure Os2Write(Var B : TBuf; Const Dir : String);
Var K, J, Cp : LongInt; R : PRes; T : TBuf; Im : TImage; Nm : String;
Begin
  WriteErr := '';
  Cp := RcCodePage;
  RcCodePage := 850;     { les scripts d'OS/2 sont en page 850 }
  AssignFileRefs;
  RcLine(B, '/* Script de ressources d''OS/2 */');
  RcLine(B, '/* '#130'crit par l''Atelier de ressources OS2-Zero */');
  RcLine(B, '');
  RcLine(B, '#include <os2.h>');
  RcLine(B, '');
  For K := 1 To NSym Do
    If SymSrc[K] < 2 Then RcLine(B, '#define ' + SymName[K] + ' ' + IStr(SymVal[K]));
  For K := 1 To NRes Do
  Begin
    R := Res[K];
    RcLine(B, '');
    Case ResKind(R) Of
      'D' : Os2Dialog(B, R);
      'M' : Os2Menu(B, R);
      'A' : Os2Accel(B, R);
      'S' :
        Begin
          RcLine(B, 'STRINGTABLE LOADONCALL MOVEABLE DISCARDABLE');
          RcLine(B, 'BEGIN');
          For J := 1 To R^.Str^.N Do
            RcLine(B, '  ' + IdText(R^.Str^.E[J]^.Id, R^.Str^.E[J]^.IdName) + ', ' + Os2Text(R^.Str^.E[J]^.Text));
          RcLine(B, 'END');
        End;
      'I' :
        Begin
          If R^.Img^.Kind = 1 Then
          Begin
            { bitmap d'OS/2 1.x (en-tete de 12 octets) }
            Nm := ChangeExt(R^.FileRef, '.BMP');
            RcLine(B, 'BITMAP ' + ResNameRC(R) + ' ' + RcQ(Nm));
            ImgInit(Im);
            ImgCopy(R^.Img^.Im[1], Im);
            If Im.Bpp <= 8 Then Im.DibHs := 12;
            If Dir <> '' Then
            Begin
              BInit(T);
              BmpWrite(T, Im);
              If Not SaveBuf(Dir + Nm, T) Then WriteErr := Dir + Nm;
              BDone(T);
            End;
            ImgFree(Im);
          End
          Else
          Begin
            If R^.Img^.Kind = 2 Then Nm := 'ICON' Else Nm := 'POINTER';
            RcLine(B, '/* fichier de Windows : a convertir avec l''editeur d''icones d''OS/2 */');
            RcLine(B, Nm + ' ' + ResNameRC(R) + ' ' + RcQ(R^.FileRef));
            If Dir <> '' Then
            Begin
              BInit(T);
              ResFileData(R, T);
              If Not SaveBuf(Dir + R^.FileRef, T) Then WriteErr := Dir + R^.FileRef;
              BDone(T);
            End;
          End;
        End;
      'V' : RcLine(B, '/* VERSIONINFO ' + ResNameRC(R) + ' : sans '#130'quivalent dans les ressources d''OS/2 */');
    Else
      Begin
        If R^.RType = 0 Then Nm := R^.TName Else Nm := 'RCDATA';
        RcLine(B, 'RCDATA ' + ResNameRC(R) + '   /* ' + TypeKw(R) + ' */');
        RcData(B, R^.Raw, R^.RawLen, False);
      End;
    End;
  End;
  RcCodePage := Cp;
End;

{ ==================================================================== }
{ Import des ressources du Macintosh (TODO 09)                          }
{ ==================================================================== }

Const
  MaxMac = 600;

Var
  MacN : LongInt;
  MacTyp : Array[1..MaxMac] Of String[4];
  MacId : Array[1..MaxMac] Of LongInt;
  MacOff : Array[1..MaxMac] Of LongInt;
  MacLen : Array[1..MaxMac] Of LongInt;
  MacNm : Array[1..MaxMac] Of String[63];
  MacUsed : Array[1..MaxMac] Of Boolean;
  MacFork, MacForkLen : LongInt;     { position de la branche de ressources dans le fichier }
  MacSkipped : LongInt;

{ palette 256 couleurs du systeme Macintosh }
Function MacPal8(K : LongInt) : LongInt;
Var R, G, B, V : LongInt;
Const Ramp : Array[0..9] Of LongInt = ($EE, $DD, $BB, $AA, $88, $77, $55, $44, $22, $11);
Begin
  If K < 215 Then
  Begin
    R := (5 - K Div 36) * $33; G := (5 - (K Div 6) Mod 6) * $33; B := (5 - K Mod 6) * $33;
    MacPal8 := (R Shl 16) Or (G Shl 8) Or B;
  End
  Else If K = 255 Then MacPal8 := 0
  Else
  Begin
    V := Ramp[(K - 215) Mod 10];
    Case (K - 215) Div 10 Of
      0 : MacPal8 := V Shl 16;
      1 : MacPal8 := V Shl 8;
      2 : MacPal8 := V;
    Else
      MacPal8 := (V Shl 16) Or (V Shl 8) Or V;
    End;
  End;
End;

Function MacType4(O : LongInt) : String;
Begin
  MacType4 := Chr(IB(O)) + Chr(IB(O + 1)) + Chr(IB(O + 2)) + Chr(IB(O + 3));
End;

{ lecture de la carte d'une branche de ressources }
Function MacScan(Base, Len : LongInt) : Boolean;
Var DOff, MOff, DLen, MLen, TL, NL, NT, K, J, NR, RL, RO, NO_, DO_ : LongInt; T : String;
Begin
  MacScan := False;
  MacN := 0;
  If Len < 30 Then Exit;
  DOff := BEL(Base); MOff := BEL(Base + 4); DLen := BEL(Base + 8); MLen := BEL(Base + 12);
  If (DOff < 16) Or (MOff < 16) Or (DLen < 0) Or (MLen < 30) Or (DOff + DLen > Len) Or (MOff + MLen > Len) Then Exit;
  TL := Base + MOff + BEW(Base + MOff + 24);
  NL := Base + MOff + BEW(Base + MOff + 26);
  NT := BEW(TL) + 1;
  If NT = $10000 Then NT := 0;
  If NT > 500 Then Exit;
  For K := 0 To NT - 1 Do
  Begin
    T := MacType4(TL + 2 + K * 8);
    NR := BEW(TL + 2 + K * 8 + 4) + 1;
    RL := TL + BEW(TL + 2 + K * 8 + 6);
    For J := 0 To NR - 1 Do
    Begin
      RO := RL + J * 12;
      If RO + 12 > Base + Len Then Exit;
      If MacN >= MaxMac Then Break;
      Inc(MacN);
      MacTyp[MacN] := T;
      MacId[MacN] := S16(BEW(RO));
      NO_ := BEW(RO + 2);
      If NO_ <> $FFFF Then MacNm[MacN] := Copy(IPStr(NL + NO_), 1, 63) Else MacNm[MacN] := '';
      DO_ := ((IB(RO + 5) Shl 16) Or (IB(RO + 6) Shl 8) Or IB(RO + 7));
      MacOff[MacN] := Base + DOff + DO_ + 4;
      MacLen[MacN] := BEL(Base + DOff + DO_);
      If (MacLen[MacN] < 0) Or (MacOff[MacN] + MacLen[MacN] > Base + Len) Then
      Begin
        MacLen[MacN] := 0;
        Inc(WarnN);
      End;
      MacUsed[MacN] := False;
    End;
  End;
  MacScan := MacN > 0;
End;

{ trouve la branche de ressources : brute, AppleDouble ou MacBinary }
Function MacFind(N : LongInt) : Boolean;
Var K, E, DL, RL : LongInt;
Begin
  MacFind := False;
  MacFork := 0; MacForkLen := N;
  { AppleDouble / AppleSingle }
  If (N > 26) And ((BEL(0) = $00051607) Or (BEL(0) = $00051600)) Then
  Begin
    E := BEW(24);
    For K := 0 To E - 1 Do
      If BEL(26 + K * 12) = 2 Then
      Begin
        MacFork := BEL(30 + K * 12); MacForkLen := BEL(34 + K * 12);
        If (MacFork >= 0) And (MacFork + MacForkLen <= N) Then MacFind := MacScan(MacFork, MacForkLen);
        Exit;
      End;
    Exit;
  End;
  { MacBinary }
  If (N > 128) And (IB(0) = 0) And (IB(74) = 0) And (IB(1) >= 1) And (IB(1) <= 63) Then
  Begin
    DL := BEL(83); RL := BEL(87);
    If (DL >= 0) And (RL > 0) And (128 + ((DL + 127) Div 128) * 128 + RL <= N + 127) Then
    Begin
      MacFork := 128 + ((DL + 127) Div 128) * 128;
      MacForkLen := MinI(RL, N - MacFork);
      If MacScan(MacFork, MacForkLen) Then
      Begin
        MacFind := True;
        Exit;
      End;
    End;
  End;
  MacFork := 0; MacForkLen := N;
  MacFind := MacScan(0, N);
End;

Function MacFindRes(Const T : String; Id : LongInt) : LongInt;
Var K : LongInt;
Begin
  MacFindRes := 0;
  For K := 1 To MacN Do
    If (MacTyp[K] = T) And (MacId[K] = Id) Then
    Begin
      MacFindRes := K;
      Exit;
    End;
End;

{ nom de la ressource : identificateur (16 bits) }
Procedure MacName(R : PRes; K : LongInt);
Begin
  R^.Id := MacId[K] And $FFFF;
  R^.Name := '';
End;

{ image monochrome (bit 1 = noir) avec masque eventuel (bit 1 = opaque) }
Procedure MacMono(Var I : TImage; O, W, H, MO : LongInt);
Var X, Y, RB, D, M : LongInt;
Begin
  I.Bpp := 1;
  ImgDefPal(I);
  Dummy := Ord(ImgAlloc(I, W, H, 1, 1, 0));
  RB := (W + 7) Div 8;
  For Y := 0 To H - 1 Do
    For X := 0 To W - 1 Do
    Begin
      D := (IB(O + Y * RB + X Div 8) Shr (7 - X Mod 8)) And 1;
      If MO >= 0 Then M := (IB(MO + Y * RB + X Div 8) Shr (7 - X Mod 8)) And 1 Else M := 1;
      If M = 1 Then ImgPut(I, X, Y, 1 - D, 0)
      Else ImgPut(I, X, Y, D, 1);
    End;
End;

{ image en couleurs (4 ou 8 bits) ; masque pris dans la ressource monochrome }
Procedure MacColor(Var I : TImage; O, W, H, Bpp, MO : LongInt);
Var X, Y, RB, C, M, Blk, K : LongInt;
Begin
  I.Bpp := Bpp;
  If Bpp = 4 Then
  Begin
    I.NPal := 16;
    For K := 0 To 15 Do I.Pal[K] := Mac16[K];
    Blk := 15;
  End
  Else
  Begin
    I.NPal := 256;
    For K := 0 To 255 Do I.Pal[K] := MacPal8(K);
    Blk := 255;
  End;
  Dummy := Ord(ImgAlloc(I, W, H, Bpp, Blk, 0));
  RB := (W * Bpp) Div 8;
  For Y := 0 To H - 1 Do
    For X := 0 To W - 1 Do
    Begin
      If Bpp = 4 Then C := (IB(O + Y * RB + X Div 2) Shr (4 * (1 - X Mod 2))) And 15
      Else C := IB(O + Y * RB + X);
      If MO >= 0 Then M := (IB(MO + Y * (W Div 8) + X Div 8) Shr (7 - X Mod 8)) And 1 Else M := 1;
      If M = 1 Then ImgPut(I, X, Y, C, 0) Else ImgPut(I, X, Y, Blk, 1);
    End;
End;

{ une famille d'icones : ICN#, icl4, icl8, ics#, ics4, ics8, ICON }
Procedure MacIconFamily(Id : LongInt);
Var R : PRes; G : PImgGrp; K, M, Q : LongInt;
Begin
  R := ResNew(RT_GROUP_ICON);
  G := GrpNew(2);
  R^.Img := G;
  M := MacFindRes('ICN#', Id);
  If (M > 0) And (MacLen[M] >= 256) Then
  Begin
    MacUsed[M] := True;
    MacName(R, M);
    Inc(G^.N);
    MacMono(G^.Im[G^.N], MacOff[M], 32, 32, MacOff[M] + 128);
  End
  Else
  Begin
    Q := MacFindRes('ICON', Id);
    If (Q > 0) And (MacLen[Q] >= 128) Then
    Begin
      MacUsed[Q] := True;
      MacName(R, Q);
      Inc(G^.N);
      MacMono(G^.Im[G^.N], MacOff[Q], 32, 32, -1);
    End;
  End;
  K := MacFindRes('icl4', Id);
  If (K > 0) And (MacLen[K] >= 512) Then
  Begin
    MacUsed[K] := True;
    MacName(R, K);
    Inc(G^.N);
    If M > 0 Then MacColor(G^.Im[G^.N], MacOff[K], 32, 32, 4, MacOff[M] + 128)
    Else MacColor(G^.Im[G^.N], MacOff[K], 32, 32, 4, -1);
  End;
  K := MacFindRes('icl8', Id);
  If (K > 0) And (MacLen[K] >= 1024) Then
  Begin
    MacUsed[K] := True;
    MacName(R, K);
    Inc(G^.N);
    If M > 0 Then MacColor(G^.Im[G^.N], MacOff[K], 32, 32, 8, MacOff[M] + 128)
    Else MacColor(G^.Im[G^.N], MacOff[K], 32, 32, 8, -1);
  End;
  M := MacFindRes('ics#', Id);
  If (M > 0) And (MacLen[M] >= 64) Then
  Begin
    MacUsed[M] := True;
    MacName(R, M);
    Inc(G^.N);
    MacMono(G^.Im[G^.N], MacOff[M], 16, 16, MacOff[M] + 32);
  End;
  K := MacFindRes('ics4', Id);
  If (K > 0) And (MacLen[K] >= 128) Then
  Begin
    MacUsed[K] := True;
    MacName(R, K);
    Inc(G^.N);
    If M > 0 Then MacColor(G^.Im[G^.N], MacOff[K], 16, 16, 4, MacOff[M] + 32)
    Else MacColor(G^.Im[G^.N], MacOff[K], 16, 16, 4, -1);
  End;
  K := MacFindRes('ics8', Id);
  If (K > 0) And (MacLen[K] >= 256) Then
  Begin
    MacUsed[K] := True;
    MacName(R, K);
    Inc(G^.N);
    If M > 0 Then MacColor(G^.Im[G^.N], MacOff[K], 16, 16, 8, MacOff[M] + 32)
    Else MacColor(G^.Im[G^.N], MacOff[K], 16, 16, 8, -1);
  End;
  If G^.N = 0 Then ResFree(R)
  Else Dummy := ResAdd(R);
End;

{ curseur CURS : 16 x 16, donnees, masque, point chaud }
Procedure MacCursor(K : LongInt);
Var R : PRes; G : PImgGrp; X, Y, D, M, O : LongInt; I : ^TImage;
Begin
  MacUsed[K] := True;
  If MacLen[K] < 68 Then Exit;
  R := ResNew(RT_GROUP_CURSOR);
  MacName(R, K);
  G := GrpNew(3);
  R^.Img := G;
  G^.N := 1;
  I := @G^.Im[1];
  I^.Bpp := 1;
  ImgDefPal(I^);
  Dummy := Ord(ImgAlloc(I^, 32, 32, 1, 0, 1));
  O := MacOff[K];
  For Y := 0 To 15 Do
    For X := 0 To 15 Do
    Begin
      D := (BEW(O + Y * 2) Shr (15 - X)) And 1;
      M := (BEW(O + 32 + Y * 2) Shr (15 - X)) And 1;
      If M = 1 Then ImgPut(I^, X, Y, 1 - D, 0)
      Else ImgPut(I^, X, Y, D, 1);
    End;
  I^.HotY := S16(BEW(O + 64)); I^.HotX := S16(BEW(O + 66));
  Dummy := ResAdd(R);
End;

{ --- images PICT --- }

Var
  PkOut : PBytes;
  PkMax : LongInt;

{ decompression PackBits d'une ligne ; renvoie la position apres les donnees }
Function UnPackBits(O, E, W : LongInt; Words : Boolean) : LongInt;
Var N, C, K, J, U : LongInt;
Begin
  N := 0;
  If Words Then U := 2 Else U := 1;
  While (O < E) And (N < PkMax) Do
  Begin
    C := IB(O);
    Inc(O);
    If C < 128 Then
    Begin
      For K := 0 To (C + 1) * U - 1 Do
      Begin
        If N < PkMax Then PkOut^[N] := IB(O);
        Inc(N); Inc(O);
      End;
    End
    Else If C > 128 Then
    Begin
      For K := 0 To 256 - C Do
        For J := 0 To U - 1 Do
        Begin
          If N < PkMax Then PkOut^[N] := IB(O + J);
          Inc(N);
        End;
      O := O + U;
    End;
  End;
  If W = 0 Then ;
  UnPackBits := O;
End;

{ lit les lignes d'une image (empaquetees ou non) ; O avance }
Function PictRows(Var O : LongInt; E, RB, ORB, H : LongInt; Words, Raw : Boolean; Var Dst : PBytes) : Boolean;
Var Y, L, K : LongInt;
Begin
  PictRows := False;
  Dst := AllocB(ORB * H + 16);
  If Dst = Nil Then Exit;
  For Y := 0 To H - 1 Do
  Begin
    If O >= E Then Exit;
    If (RB < 8) Or Raw Then
    Begin
      For K := 0 To ORB - 1 Do Dst^[Y * ORB + K] := IB(O + K);
      O := O + RB;
    End
    Else
    Begin
      If RB > 250 Then
      Begin
        L := BEW(O); O := O + 2;
      End
      Else
      Begin
        L := IB(O); Inc(O);
      End;
      PkOut := @Dst^[Y * ORB];
      PkMax := ORB;
      Dummy := UnPackBits(O, O + L, RB, Words);
      O := O + L;
    End;
  End;
  PictRows := True;
End;

{ image PICT (version 1 ou 2) : premiere image trouvee -> bitmap }
Function PictRead(O, L : LongInt; Var I : TImage) : Boolean;
Var E, Op, V2, RB, T, Lf, B, Rt, W, H, PS, CC, PT, K, N, X, Y, C, Idx, R, G, Bl : LongInt;
    Pm, Direct : Boolean; Rows : PBytes; Pal : Array[0..255] Of LongInt;
Begin
  PictRead := False;
  E := O + L;
  If L < 14 Then Exit;
  O := O + 10;
  V2 := 0;
  If BEW(O) = $0011 Then
  Begin
    V2 := 1;
    O := O + 4;
  End
  Else If BEW(O) = $1101 Then O := O + 2
  Else Exit;
  While O < E Do
  Begin
    If V2 = 1 Then
    Begin
      If (O And 1) <> 0 Then Inc(O);
      Op := BEW(O); O := O + 2;
    End
    Else
    Begin
      Op := IB(O); Inc(O);
    End;
    Case Op Of
      $00, $1C, $1E, $38, $39, $3A, $3B, $3C, $48, $49, $4A, $4B, $4C, $58, $59, $5A, $5B, $5C, $02FF : ;
      $FF : Exit;
      $0C00 : O := O + 24;
      $01 : O := O + BEW(O);
      $03, $04, $05, $08, $0D, $15, $16, $23, $A0 : O := O + 2;
      $06, $07, $0B, $0C, $0E, $0F, $21 : O := O + 4;
      $1A, $1B, $1D, $1F : O := O + 6;
      $02, $09, $0A, $10, $20, $2E : O := O + 8;
      $22 : O := O + 6;
      $30..$37, $40..$47, $50..$57 : O := O + 8;
      $60..$67 : O := O + 12;
      $68..$6F : O := O + 4;
      $70..$7F, $80..$8F : O := O + BEW(O);
      $28 : O := O + 5 + IB(O + 4);
      $29, $2A : O := O + 2 + IB(O + 1);
      $2B : O := O + 3 + IB(O + 2);
      $2C, $2D, $A1 : O := O + 2 + BEW(O);
      $90, $91, $98, $99, $9A, $9B :
        Begin
          Direct := (Op = $9A) Or (Op = $9B);
          If Direct Then O := O + 4;
          RB := BEW(O); Pm := (RB And $8000) <> 0; RB := RB And $3FFF;
          T := S16(BEW(O + 2)); Lf := S16(BEW(O + 4)); B := S16(BEW(O + 6)); Rt := S16(BEW(O + 8));
          W := Rt - Lf; H := B - T;
          O := O + 10;
          PS := 1; CC := 1; PT := 0;
          If Pm Then
          Begin
            PT := BEW(O + 2);
            PS := BEW(O + 18); CC := BEW(O + 20);
            O := O + 36;
          End;
          If (W < 1) Or (H < 1) Or (W > 1024) Or (H > 1024) Then Exit;
          N := 0;
          If Pm And Not Direct Then
          Begin
            N := BEW(O + 6) + 1;
            O := O + 8;
            For K := 0 To N - 1 Do
            Begin
              Idx := BEW(O);
              C := ((BEW(O + 2) Shr 8) Shl 16) Or ((BEW(O + 4) Shr 8) Shl 8) Or (BEW(O + 6) Shr 8);
              If (Idx >= 0) And (Idx < 256) Then Pal[Idx] := C
              Else If K < 256 Then Pal[K] := C;
              O := O + 8;
            End;
          End;
          O := O + 18;
          If (Op = $91) Or (Op = $99) Or (Op = $9B) Then O := O + BEW(O);
          If Not Pm Then
          Begin
            N := 2; Pal[0] := $FFFFFF; Pal[1] := 0;
          End;
          If Direct And (PS = 16) Then
          Begin
            If Not PictRows(O, E, RB, RB, H, PT = 3, PT = 1, Rows) Then Exit;
          End
          Else If Direct And (PT = 4) Then
          Begin
            { une ligne = CC plans de W octets }
            If Not PictRows(O, E, RB, W * CC, H, False, False, Rows) Then Exit;
          End
          Else If Not PictRows(O, E, RB, RB, H, False, PT = 1, Rows) Then Exit;
          ImgInit(I);
          If Direct Then
          Begin
            Dummy := Ord(ImgAlloc(I, W, H, 24, 0, 0));
            I.NPal := 0;
            For Y := 0 To H - 1 Do
              For X := 0 To W - 1 Do
              Begin
                If PS = 16 Then
                Begin
                  C := (Rows^[Y * RB + X * 2] Shl 8) Or Rows^[Y * RB + X * 2 + 1];
                  R := ((C Shr 10) And 31) * 255 Div 31; G := ((C Shr 5) And 31) * 255 Div 31; Bl := (C And 31) * 255 Div 31;
                End
                Else If PT = 4 Then
                Begin
                  K := CC - 3;
                  R := Rows^[Y * W * CC + K * W + X]; G := Rows^[Y * W * CC + (K + 1) * W + X];
                  Bl := Rows^[Y * W * CC + (K + 2) * W + X];
                End
                Else
                Begin
                  R := Rows^[Y * RB + X * 4 + 1]; G := Rows^[Y * RB + X * 4 + 2]; Bl := Rows^[Y * RB + X * 4 + 3];
                End;
                ImgPut(I, X, Y, (R Shl 16) Or (G Shl 8) Or Bl, 0);
              End;
          End
          Else
          Begin
            If PS = 2 Then K := 4 Else K := PS;
            If K > 8 Then K := 8;
            Dummy := Ord(ImgAlloc(I, W, H, K, 0, 0));
            I.NPal := Pow2(K);
            For C := 0 To I.NPal - 1 Do
              If C < N Then I.Pal[C] := Pal[C] Else I.Pal[C] := 0;
            For Y := 0 To H - 1 Do
              For X := 0 To W - 1 Do
              Begin
                Case PS Of
                  1 : C := (Rows^[Y * RB + X Div 8] Shr (7 - X Mod 8)) And 1;
                  2 : C := (Rows^[Y * RB + X Div 4] Shr (2 * (3 - X Mod 4))) And 3;
                  4 : C := (Rows^[Y * RB + X Div 2] Shr (4 * (1 - X Mod 2))) And 15;
                Else
                  C := Rows^[Y * RB + X];
                End;
                ImgPut(I, X, Y, C, 0);
              End;
          End;
          FreeB(Rows, 0);
          PictRead := True;
          Exit;
        End;
    Else
      Exit;
    End;
  End;
End;

Procedure MacPict(K : LongInt);
Var R : PRes; G : PImgGrp;
Begin
  R := ResNew(RT_BITMAP);
  MacName(R, K);
  G := GrpNew(1);
  R^.Img := G;
  G^.N := 1;
  If PictRead(MacOff[K], MacLen[K], G^.Im[1]) Then
  Begin
    MacUsed[K] := True;
    Dummy := ResAdd(R);
  End
  Else ResFree(R);
End;

{ --- menus --- }

Var
  MacMn : PMenu;

{ texte d'un element de menu : raccourci Cmd -> Ctrl }
Procedure MacMenuInto(K, Lv : LongInt; Title : Boolean; Depth : LongInt);
Var O, E, MId, En, N, Ic, Kq, Mk, St, Fl, Sub : LongInt; S, T : String;
Begin
  If (K = 0) Or (Depth > 4) Then Exit;
  MacUsed[K] := True;
  O := MacOff[K]; E := O + MacLen[K];
  MId := S16(BEW(O)); En := BEL(O + 10);
  T := IPStr(O + 14);
  If T = #20 Then T := 'Pomme'
  Else If (Length(T) = 1) And (Ord(T[1]) < 32) Then T := 'Pomme';
  O := O + 15 + IB(O + 14);
  If Title Then
  Begin
    If MacMn^.N < MaxMI Then
    Begin
      Inc(MacMn^.N);
      MItemSet(MacMn^.M[MacMn^.N], Lv, MF_POPUP, 0, T);
      If (En And 1) = 0 Then MacMn^.M[MacMn^.N].Flags := MacMn^.M[MacMn^.N].Flags Or MF_GRAYED;
    End;
  End;
  N := 0;
  While (O < E) And (IB(O) > 0) Do
  Begin
    Inc(N);
    S := IPStr(O);
    O := O + 1 + IB(O);
    Ic := IB(O); Kq := IB(O + 1); Mk := IB(O + 2); St := IB(O + 3);
    O := O + 4;
    If Ic = 0 Then ;
    If St = 0 Then ;
    Fl := 0;
    If (N < 31) And (((En Shr N) And 1) = 0) Then Fl := Fl Or MF_GRAYED;
    If (S <> '') And (S[1] = '-') Then
    Begin
      Fl := MF_SEP;
      S := '';
    End;
    If (S <> '') And (S[1] = '(') And (Length(S) > 1) Then
    Begin
      Delete(S, 1, 1);
      Fl := Fl Or MF_GRAYED;
    End;
    If (Mk = $12) Or (Mk = $13) Then Fl := Fl Or MF_CHECKED;
    If (Kq = $1B) And (Mk > 0) Then
    Begin
      Sub := MacFindRes('MENU', Mk);
      If (Sub > 0) And Not MacUsed[Sub] And (MacMn^.N < MaxMI) Then
      Begin
        Inc(MacMn^.N);
        MItemSet(MacMn^.M[MacMn^.N], Lv + 1, MF_POPUP Or Fl, 0, S);
        MacMenuInto(Sub, Lv + 1, False, Depth + 1);
        Continue;
      End;
    End;
    If (Kq > 32) And (Kq < 127) Then S := S + #9'Ctrl+' + UpCase(Chr(Kq));
    If MacMn^.N < MaxMI Then
    Begin
      Inc(MacMn^.N);
      If (Fl And MF_SEP) <> 0 Then MItemSet(MacMn^.M[MacMn^.N], Lv + 1, MF_SEP, 0, '')
      Else MItemSet(MacMn^.M[MacMn^.N], Lv + 1, Fl, (MId And $FF) * 100 + N, S);
    End;
  End;
End;

Procedure MacMenus;
Var R : PRes; K, J, Mb, NM, Id : LongInt; Ids : Array[1..64] Of LongInt; T : LongInt;
Begin
  NM := 0;
  Mb := 0;
  For K := 1 To MacN Do
    If MacTyp[K] = 'MBAR' Then
    Begin
      Mb := K;
      Break;
    End;
  If Mb > 0 Then
  Begin
    MacUsed[Mb] := True;
    For J := 1 To MinI(BEW(MacOff[Mb]), 64) Do
    Begin
      Inc(NM);
      Ids[NM] := S16(BEW(MacOff[Mb] + J * 2));
    End;
  End;
  For K := 1 To MacN Do
    If (MacTyp[K] = 'MENU') And (NM < 64) Then
    Begin
      Id := MacId[K];
      T := 0;
      For J := 1 To NM Do
        If Ids[J] = Id Then T := J;
      If T = 0 Then
      Begin
        Inc(NM);
        Ids[NM] := Id;
      End;
    End;
  If NM = 0 Then Exit;
  { menus hierarchiques : traites depuis leur parent }
  R := ResNew(RT_MENU);
  If Mb > 0 Then R^.Id := MacId[Mb] And $FFFF Else R^.Id := 128;
  MacMn := MnuNew;
  R^.Mnu := MacMn;
  For J := 1 To NM Do
  Begin
    K := MacFindRes('MENU', Ids[J]);
    If (K > 0) And Not MacUsed[K] Then MacMenuInto(K, 0, True, 0);
  End;
  If MacMn^.N = 0 Then ResFree(R) Else Dummy := ResAdd(R);
End;

{ --- dialogues DLOG / ALRT + DITL --- }

Function MacDx(V : LongInt) : LongInt;
Begin
  MacDx := (V * 2) Div 3;
End;

Function MacDy(V : LongInt) : LongInt;
Begin
  MacDy := (V * 5) Div 8;
End;

Procedure MacDitl(D : PDialog; Id : LongInt; Alert : Boolean);
Var K, O, N, J, T, L, B, Rt, Ty, Ln : LongInt; C : TCtl; S : String; Dis : Boolean;
Begin
  K := MacFindRes('DITL', Id);
  If K = 0 Then Exit;
  MacUsed[K] := True;
  O := MacOff[K];
  N := BEW(O) + 1;
  If N > MaxCtl Then N := MaxCtl;
  O := O + 2;
  For J := 1 To N Do
  Begin
    If O + 14 > MacOff[K] + MacLen[K] Then Break;
    T := S16(BEW(O + 4)); L := S16(BEW(O + 6)); B := S16(BEW(O + 8)); Rt := S16(BEW(O + 10));
    Ty := IB(O + 12); Ln := IB(O + 13);
    Dis := (Ty And $80) <> 0;
    Ty := Ty And $7F;
    S := '';
    For T := 0 To Ln - 1 Do S := S + Chr(IB(O + 14 + T));
    S := MacToOemS(S);
    T := S16(BEW(O + 4));
    FillChar(C, SizeOf(C), 0);
    C.TextOrd := -1;
    C.X := MacDx(L); C.Y := MacDy(T); C.W := MacDx(Rt - L); C.H := MacDy(B - T);
    C.Id := J;
    C.Style := WW_CHILD Or WW_VISIBLE;
    Case Ty Of
      4 :
        Begin
          C.Cls := CL_BUTTON; C.Text := Copy(S, 1, 127);
          If J = 1 Then C.Style := C.Style Or BS_DEFPUSHBUTTON Or WW_TABSTOP Else C.Style := C.Style Or WW_TABSTOP;
        End;
      5 :
        Begin
          C.Cls := CL_BUTTON; C.Text := Copy(S, 1, 127); C.Style := C.Style Or BS_AUTOCHECKBOX Or WW_TABSTOP;
        End;
      6 :
        Begin
          C.Cls := CL_BUTTON; C.Text := Copy(S, 1, 127); C.Style := C.Style Or BS_AUTORADIOBUTTON;
        End;
      8 :
        Begin
          C.Cls := CL_STATIC; C.Text := Copy(S, 1, 127); C.Style := C.Style Or WW_GROUP;
        End;
      16 :
        Begin
          C.Cls := CL_EDIT; C.Text := Copy(S, 1, 127); C.Style := C.Style Or WW_BORDER Or WW_TABSTOP;
          If C.H > 14 Then C.Style := C.Style Or WES_MULTILINE;
        End;
      32 :
        Begin
          C.Cls := CL_STATIC; C.Style := C.Style Or WSS_ICON; C.TextOrd := BEW(O + 14) And $FFFF;
        End;
      64 :
        Begin
          C.Cls := CL_STATIC; C.Style := C.Style Or $E; C.TextOrd := BEW(O + 14) And $FFFF;
        End;
      7 :
        Begin
          C.Cls := CL_SCROLLBAR;
        End;
    Else
      Begin
        C.Cls := CL_STATIC; C.Style := C.Style Or 7;   { element de l'utilisateur : cadre }
      End;
    End;
    If Dis And (C.Cls <> CL_STATIC) Then C.Style := C.Style Or WW_DISABLED;
    Inc(D^.N);
    D^.C[D^.N] := C;
    O := O + 14 + Ln + (Ln And 1);
  End;
  If Alert Then ;
End;

Procedure MacDialog(K : LongInt; Alert : Boolean);
Var R : PRes; D : PDialog; O, T, L, B, Rt, Items : LongInt;
Begin
  MacUsed[K] := True;
  O := MacOff[K];
  If MacLen[K] < 12 Then Exit;
  R := ResNew(RT_DIALOG);
  MacName(R, K);
  D := DlgNew;
  R^.Dlg := D;
  T := S16(BEW(O)); L := S16(BEW(O + 2)); B := S16(BEW(O + 4)); Rt := S16(BEW(O + 6));
  D^.X := MacDx(L); D^.Y := MacDy(T); D^.W := MacDx(Rt - L); D^.H := MacDy(B - T);
  D^.Style := WW_POPUP Or WW_BORDER Or DS_MODALFRAME Or DS_SETFONT;
  D^.FontName := 'MS Sans Serif'; D^.FontSize := 8;
  D^.MenuOrd := -1;
  If Alert Then
  Begin
    Items := S16(BEW(O + 8));
    D^.Caption := '';
  End
  Else
  Begin
    Items := S16(BEW(O + 18));
    If MacLen[K] > 20 Then D^.Caption := Copy(IPStr(O + 20), 1, 127);
    If IB(O + 12) <> 0 Then D^.Style := D^.Style Or WW_SYSMENU;
    If D^.Caption <> '' Then D^.Style := D^.Style Or WW_CAPTION;
  End;
  MacDitl(D, Items, Alert);
  Dummy := ResAdd(R);
End;

{ --- chaines --- }

Function MacStrTab : PRes;
Var K : LongInt; R : PRes;
Begin
  For K := 1 To NRes Do
    If Res[K]^.Str <> Nil Then
    Begin
      MacStrTab := Res[K];
      Exit;
    End;
  R := ResNew(RT_STRING);
  R^.Id := 0;
  R^.Str := StrNew;
  If ResAdd(R) = 0 Then MacStrTab := Nil Else MacStrTab := R;
End;

Procedure MacStrings;
Var K, J, N, O, Id : LongInt; T : PRes;
Begin
  T := Nil;
  For K := 1 To MacN Do
  Begin
    If MacTyp[K] = 'STR ' Then
    Begin
      If T = Nil Then T := MacStrTab;
      If T = Nil Then Exit;
      MacUsed[K] := True;
      Id := MacId[K] And $FFFF;
      While StrFindId(T^.Str, Id) > 0 Do Id := (Id + 1) And $FFFF;
      Dummy := Ord(StrAdd(T^.Str, Id, '', IPStr(MacOff[K])));
    End
    Else If MacTyp[K] = 'STR#' Then
    Begin
      If T = Nil Then T := MacStrTab;
      If T = Nil Then Exit;
      MacUsed[K] := True;
      N := BEW(MacOff[K]);
      O := MacOff[K] + 2;
      For J := 1 To N Do
      Begin
        If O >= MacOff[K] + MacLen[K] Then Break;
        Id := ((MacId[K] And $FF) * 100 + J) And $FFFF;
        While StrFindId(T^.Str, Id) > 0 Do Id := (Id + 1) And $FFFF;
        Dummy := Ord(StrAdd(T^.Str, Id, '', IPStr(O)));
        O := O + 1 + IB(O);
      End;
    End;
  End;
End;

{ --- version --- }

Function MacRegionLang(R : LongInt) : LongInt;
Begin
  Case R Of
    1 : MacRegionLang := $040C;
    2 : MacRegionLang := $0809;
    3 : MacRegionLang := $0407;
    4 : MacRegionLang := $0410;
    5 : MacRegionLang := $0413;
    7 : MacRegionLang := $041D;
    8 : MacRegionLang := $040A;
    11 : MacRegionLang := $0C0C;
    14 : MacRegionLang := $0411;
  Else
    MacRegionLang := $0409;
  End;
End;

Function BcdV(V : LongInt) : LongInt;
Begin
  BcdV := (V Shr 4) * 10 + (V And 15);
End;

Procedure MacVersion;
Var K, O, Lg, Kind : LongInt; R : PRes; V : PVer; S : String;
Begin
  R := Nil; V := Nil;
  For K := 1 To MacN Do
    If (MacTyp[K] = 'vers') And (MacLen[K] >= 8) Then
    Begin
      MacUsed[K] := True;
      O := MacOff[K];
      If R = Nil Then
      Begin
        R := ResNew(RT_VERSION);
        R^.Id := 1;
        V := VerNew;
        R^.Ver := V;
        V^.Mask := $3F; V^.OS := 4; V^.FType := 1;
        Lg := MacRegionLang(BEW(O + 4));
        V^.NB := 1;
        V^.B[1].Lang := HexL(Lg, 4) + '04E4';
        V^.B[1].NV := 0;
        V^.NTr := 1;
        V^.Tr[1] := (Lg Shl 16) Or 1252;
      End;
      Kind := MacId[K];
      If Kind = 2 Then
      Begin
        V^.PV[0] := BcdV(IB(O)); V^.PV[1] := IB(O + 1) Shr 4; V^.PV[2] := IB(O + 1) And 15; V^.PV[3] := IB(O + 3);
      End
      Else
      Begin
        V^.FV[0] := BcdV(IB(O)); V^.FV[1] := IB(O + 1) Shr 4; V^.FV[2] := IB(O + 1) And 15; V^.FV[3] := IB(O + 3);
        If Kind <> 1 Then V^.PV := V^.FV;
        If IB(O + 2) < $80 Then V^.Flags := V^.Flags Or 2;   { VS_FF_PRERELEASE }
      End;
      S := IPStr(O + 6);
      If V^.B[1].NV < MaxVK - 1 Then
      Begin
        Inc(V^.B[1].NV);
        If Kind = 2 Then V^.B[1].Key[V^.B[1].NV] := 'ProductVersion' Else V^.B[1].Key[V^.B[1].NV] := 'FileVersion';
        V^.B[1].Val[V^.B[1].NV] := Copy(S, 1, 127);
        S := IPStr(O + 7 + IB(O + 6));
        If S <> '' Then
        Begin
          Inc(V^.B[1].NV);
          If Kind = 2 Then V^.B[1].Key[V^.B[1].NV] := 'ProductName' Else V^.B[1].Key[V^.B[1].NV] := 'FileDescription';
          V^.B[1].Val[V^.B[1].NV] := Copy(S, 1, 127);
        End;
      End;
    End;
  If R <> Nil Then Dummy := ResAdd(R);
End;

{ type de l'utilisateur pour une ressource non convertie }
Function MacTypeName(Const T : String) : String;
Var K : LongInt; S : String;
Begin
  S := 'MAC_';
  For K := 1 To 4 Do
    If UpCase(T[K]) In ['A'..'Z', '0'..'9'] Then S := S + UpCase(T[K]) Else S := S + '_';
  MacTypeName := S;
End;

{ lecture d'un fichier de ressources du Macintosh (ajoute au projet) }
Function MacLoad(P : PBytes; N : LongInt) : Boolean;
Var K, Before : LongInt; R : PRes; T : String; Done : Boolean;
Begin
  MacLoad := False;
  ErrMsg := '';
  MacSkipped := 0;
  PushIn(P, N);
  If Not MacFind(N) Then
  Begin
    PopIn;
    ErrMsg := 'branche de ressources du Macintosh introuvable';
    Exit;
  End;
  Before := NRes;
  MacMenus;
  For K := 1 To MacN Do
  Begin
    If MacUsed[K] Then Continue;
    T := MacTyp[K];
    If (T = 'ICN#') Or (T = 'ICON') Or (T = 'icl4') Or (T = 'icl8') Or (T = 'ics#') Or (T = 'ics4') Or (T = 'ics8') Then
      MacIconFamily(MacId[K])
    Else If T = 'CURS' Then MacCursor(K)
    Else If T = 'PICT' Then MacPict(K)
    Else If T = 'DLOG' Then MacDialog(K, False)
    Else If T = 'ALRT' Then MacDialog(K, True);
  End;
  MacStrings;
  MacVersion;
  For K := 1 To MacN Do
    If Not MacUsed[K] Then
    Begin
      Done := (MacTyp[K] = 'DITL');   { DITL sans dialogue : garde brut }
      If Done Then ;
      R := ResNew(0);
      R^.TName := MacTypeName(MacTyp[K]);
      MacName(R, K);
      R^.RawLen := MacLen[K];
      R^.Raw := AllocB(MacLen[K]);
      MoveB(P, MacOff[K], R^.Raw, 0, MacLen[K]);
      Inc(MacSkipped);
      Dummy := ResAdd(R);
    End;
  PopIn;
  MacLoad := NRes > Before;
End;

{ ecriture d'une branche de ressources (pour les essais : fichier de Mac fabrique) }
Var
  MkT : Array[1..32] Of String[4];
  MkId : Array[1..32] Of LongInt;
  MkData : Array[1..32] Of TBuf;
  MkN : LongInt;

Procedure MkAdd(Const T : String; Id : LongInt; Var B : TBuf);
Begin
  If MkN >= 32 Then Exit;
  Inc(MkN);
  MkT[MkN] := T; MkId[MkN] := Id; MkData[MkN] := B;
  BInit(B);
End;

Procedure BEPutW(Var B : TBuf; V : LongInt);
Begin
  BByte(B, (V Shr 8) And 255); BByte(B, V And 255);
End;

Procedure BEPutL(Var B : TBuf; V : LongInt);
Begin
  BEPutW(B, (V Shr 16) And $FFFF); BEPutW(B, V And $FFFF);
End;

Procedure BPStr(Var B : TBuf; Const S : String);
Var K : LongInt;
Begin
  BByte(B, Length(S));
  For K := 1 To Length(S) Do BByte(B, Ord(S[K]));
End;

Procedure MkFork(Var B : TBuf);
Var D, M : TBuf; K, J, NT, Ofs, Cnt, RefOfs : LongInt; Types : Array[1..32] Of String[4]; DOf : Array[1..32] Of LongInt;
    Seen : Boolean;
Begin
  BInit(D); BInit(M);
  For K := 1 To MkN Do
  Begin
    DOf[K] := D.N;
    BEPutL(D, MkData[K].N);
    BBytes(D, MkData[K].P, MkData[K].N);
  End;
  NT := 0;
  For K := 1 To MkN Do
  Begin
    Seen := False;
    For J := 1 To NT Do
      If Types[J] = MkT[K] Then Seen := True;
    If Not Seen Then
    Begin
      Inc(NT);
      Types[NT] := MkT[K];
    End;
  End;
  { carte : 16 + 4 + 2 + 2 + 2 + 2 = 28 octets d'en-tete }
  For K := 1 To 24 Do BByte(M, 0);
  BEPutW(M, 28); BEPutW(M, 0);   { types, noms (rempli ensuite) }
  BEPutW(M, NT - 1);
  RefOfs := 2 + NT * 8;
  For J := 1 To NT Do
  Begin
    Cnt := 0;
    For K := 1 To MkN Do
      If MkT[K] = Types[J] Then Inc(Cnt);
    For K := 1 To 4 Do BByte(M, Ord(Types[J][K]));
    BEPutW(M, Cnt - 1);
    BEPutW(M, RefOfs);
    RefOfs := RefOfs + Cnt * 12;
  End;
  For J := 1 To NT Do
    For K := 1 To MkN Do
      If MkT[K] = Types[J] Then
      Begin
        BEPutW(M, MkId[K]); BEPutW(M, $FFFF);
        BByte(M, 0); BByte(M, (DOf[K] Shr 16) And 255); BByte(M, (DOf[K] Shr 8) And 255); BByte(M, DOf[K] And 255);
        BEPutL(M, 0);
      End;
  Ofs := M.N;
  M.P^[26] := Ofs Shr 8; M.P^[27] := Ofs And 255;
  BEPutL(B, 256); BEPutL(B, 256 + D.N); BEPutL(B, D.N); BEPutL(B, M.N);
  While B.N < 256 Do BByte(B, 0);
  BBytes(B, D.P, D.N);
  BBytes(B, M.P, M.N);
  BDone(D); BDone(M);
  For K := 1 To MkN Do BDone(MkData[K]);
  MkN := 0;
End;

{ ==================================================================== }
{ Import des ressources GEM (.RSC de l'Atari ST et de GEM sur PC)       }
{ ==================================================================== }

Const
  G_BOX = 20; G_TEXT = 21; G_BOXTEXT = 22; G_IMAGE = 23; G_USERDEF = 24; G_IBOX = 25; G_BUTTON = 26;
  G_BOXCHAR = 27; G_STRING = 28; G_FTEXT = 29; G_FBOXTEXT = 30; G_ICON = 31; G_TITLE = 32; G_CICON = 33;
  GF_SELECTABLE = 1; GF_DEFAULT = 2; GF_EXIT = 4; GF_EDITABLE = 8; GF_RBUTTON = $10; GF_LASTOB = $20;
  GF_TOUCHEXIT = $40; GF_HIDETREE = $80;
  GS_SELECTED = 1; GS_CHECKED = 4; GS_DISABLED = 8;

Var
  GemLE : Boolean;
  GemObj, GemNObs, GemSkipped, GemImgN : LongInt;
  GemDlg : PDialog;

Function GW(O : LongInt) : LongInt;
Begin
  If GemLE Then GW := IW(O) Else GW := BEW(O);
End;

Function GL(O : LongInt) : LongInt;
Begin
  If GemLE Then GL := IL(O) Else GL := BEL(O);
End;

Function GStr(O : LongInt) : String;
Var S : String;
Begin
  S := '';
  If O > 0 Then
    While (IB(O) <> 0) And (Length(S) < 255) And (O < InN) Do
    Begin
      S := S + Chr(IB(O));
      Inc(O);
    End;
  GStr := AtariToOemS(S);
End;

{ objet K de l'arbre commencant en T }
Function GObj(T, K : LongInt) : LongInt;
Begin
  GObj := T + K * 24;
End;

{ coordonnee : caracteres (octet bas) + points (octet haut, signe) }
Function GemPx(V, Cell : LongInt) : LongInt;
Var P : LongInt;
Begin
  P := (V Shr 8) And 255;
  If P > 127 Then P := P - 256;
  GemPx := (V And 255) * Cell + P;
End;

Function GemDx(V : LongInt) : LongInt;
Begin
  GemDx := GemPx(V, 8) Div 2;
End;

Function GemDy(V : LongInt) : LongInt;
Begin
  GemDy := GemPx(V, 16) Div 2;
End;

{ couleur GEM (0 blanc, 1 noir, 2 rouge...) -> RGB }
Function GemColor(C : LongInt) : LongInt;
Const T : Array[0..15] Of LongInt = ($FFFFFF, $000000, $FF0000, $00FF00, $0000FF, $00FFFF, $FFFF00, $FF00FF,
  $C0C0C0, $808080, $800000, $008000, $000080, $008080, $808000, $800080);
Begin
  GemColor := T[C And 15];
End;

{ image monochrome GEM : mots de 16 bits, bit 1 = couleur Fg ; masque eventuel }
Procedure GemMono(Var I : TImage; D, M, WB, H, Fg : LongInt; Icon : Boolean);
Var X, Y, Bt, Mk, W : LongInt;
Begin
  W := WB * 8;
  I.Bpp := 1;
  ImgDefPal(I);
  If Not Icon Then
  Begin
    I.Pal[0] := $FFFFFF; I.Pal[1] := GemColor(Fg);
  End;
  Dummy := Ord(ImgAlloc(I, W, H, 1, 0, 0));
  For Y := 0 To H - 1 Do
    For X := 0 To W - 1 Do
    Begin
      If GemLE Then Bt := (IB(D + Y * WB + (X Div 16) * 2 + 1 - (X Mod 16) Div 8) Shr (7 - X Mod 8)) And 1
      Else Bt := (IB(D + Y * WB + X Div 8) Shr (7 - X Mod 8)) And 1;
      If Not Icon Then ImgPut(I, X, Y, Bt, 0)
      Else
      Begin
        If GemLE Then Mk := (IB(M + Y * WB + (X Div 16) * 2 + 1 - (X Mod 16) Div 8) Shr (7 - X Mod 8)) And 1
        Else Mk := (IB(M + Y * WB + X Div 8) Shr (7 - X Mod 8)) And 1;
        If Bt = 1 Then ImgPut(I, X, Y, 0, 0)
        Else If Mk = 1 Then ImgPut(I, X, Y, 1, 0)
        Else ImgPut(I, X, Y, 0, 1);
      End;
    End;
End;

{ BITBLK -> ressource BITMAP nommee ; renvoie le nom }
Function GemBitmap(O : LongInt) : String;
Var R : PRes; G : PImgGrp; WB, H : LongInt;
Begin
  WB := GW(O + 4); H := GW(O + 6);
  GemBitmap := '';
  If (WB < 1) Or (H < 1) Or (WB > 128) Or (H > 1024) Then Exit;
  R := ResNew(RT_BITMAP);
  Inc(GemImgN);
  R^.Id := -1; R^.Name := 'IMAGE' + IStr(GemImgN);
  G := GrpNew(1);
  R^.Img := G;
  G^.N := 1;
  GemMono(G^.Im[1], GL(O), 0, WB, H, GW(O + 12), False);
  GemBitmap := R^.Name;
  Dummy := ResAdd(R);
End;

{ ICONBLK -> ressource ICON nommee ; renvoie le nom }
Function GemIcon(O : LongInt) : String;
Var R : PRes; G : PImgGrp; W, H : LongInt;
Begin
  W := GW(O + 22); H := GW(O + 24);
  GemIcon := '';
  If (W < 1) Or (H < 1) Or (W > 256) Or (H > 256) Then Exit;
  R := ResNew(RT_GROUP_ICON);
  Inc(GemImgN);
  R^.Id := -1; R^.Name := 'ICONE' + IStr(GemImgN);
  G := GrpNew(2);
  R^.Img := G;
  G^.N := 1;
  GemMono(G^.Im[1], GL(O + 4), GL(O), (W + 15) Div 16 * 2, H, 1, True);
  GemIcon := R^.Name;
  Dummy := ResAdd(R);
End;

{ raccourci de fin de texte d'un menu GEM : "  Ouvrir...  ^O" }
Function GemMenuText(S : String) : String;
Var K : LongInt; Key, T : String;
Begin
  While (S <> '') And (S[Length(S)] = ' ') Do Delete(S, Length(S), 1);
  K := Pos('  ', Trim(S));
  S := Trim(S);
  Key := '';
  K := Length(S);
  While (K > 0) And (S[K] <> ' ') Do Dec(K);
  If (K > 1) And (S[K - 1] = ' ') And (Length(S) - K <= 4) And (Length(S) - K >= 2) Then
  Begin
    T := Copy(S, K + 1, 10);
    If (T[1] = '^') Or (T[1] = #7) Or (T[1] = #1) Then
    Begin
      Case T[1] Of
        '^' : Key := 'Ctrl+';
        #7 : Key := 'Alt+';
      Else
        Key := 'Maj+';
      End;
      Key := Key + Copy(T, 2, 8);
      S := Trim(Copy(S, 1, K - 1));
    End;
  End;
  If Key <> '' Then S := S + #9 + Key;
  GemMenuText := S;
End;

{ arbre de menu : barre (G_TITLE) et rideaux (G_BOX de G_STRING) }
Procedure GemMenu(T, Tr : LongInt);
Var R : PRes; M : PMenu; Bar, Act, Scr, Box, Ti, It, NTi, J, Nx, Fl, St : LongInt; Titles : Array[1..32] Of LongInt;
    S : String;
Begin
  R := ResNew(RT_MENU);
  R^.Id := -1; R^.Name := 'MENU' + IStr(Tr);
  M := MnuNew;
  R^.Mnu := M;
  Bar := GW(GObj(T, 0) + 2);          { barre }
  Scr := GW(GObj(T, 0) + 4);          { ecran des rideaux }
  Act := GW(GObj(T, Bar) + 2);        { boite des titres }
  NTi := 0;
  Ti := GW(GObj(T, Act) + 2);
  While (Ti > 0) And (Ti <> Act) And (NTi < 32) And (Ti < 1000) Do
  Begin
    Inc(NTi);
    Titles[NTi] := Ti;
    Ti := GW(GObj(T, Ti));
  End;
  Box := GW(GObj(T, Scr) + 2);
  J := 0;
  While (Box > 0) And (Box <> Scr) And (J < NTi) And (Box < 1000) Do
  Begin
    Inc(J);
    S := Trim(GStr(GL(GObj(T, Titles[J]) + 12)));
    If M^.N < MaxMI Then
    Begin
      Inc(M^.N);
      MItemSet(M^.M[M^.N], 0, MF_POPUP, 0, S);
    End;
    It := GW(GObj(T, Box) + 2);
    While (It > 0) And (It <> Box) And (It < 1000) Do
    Begin
      Fl := 0;
      St := GW(GObj(T, It) + 10);
      S := GStr(GL(GObj(T, It) + 12));
      If (St And GS_DISABLED) <> 0 Then Fl := Fl Or MF_GRAYED;
      If (St And GS_CHECKED) <> 0 Then Fl := Fl Or MF_CHECKED;
      If (Trim(S) <> '') And (Trim(S)[1] = '-') And ((Fl And MF_GRAYED) <> 0) Then
      Begin
        If M^.N < MaxMI Then
        Begin
          Inc(M^.N);
          MItemSet(M^.M[M^.N], 1, MF_SEP, 0, '');
        End;
      End
      Else If (Pos('ccessory', S) = 0) And (Pos('ccessoire', S) = 0) And (M^.N < MaxMI) Then
      Begin
        Inc(M^.N);
        MItemSet(M^.M[M^.N], 1, Fl, (Tr + 1) * 1000 + It, GemMenuText(S));
      End;
      Nx := GW(GObj(T, It));
      It := Nx;
    End;
    Box := GW(GObj(T, Box));
  End;
  If M^.N = 0 Then ResFree(R) Else Dummy := ResAdd(R);
End;

Procedure GemAdd(Const C : TCtl);
Begin
  If GemDlg^.N < MaxCtl Then
  Begin
    Inc(GemDlg^.N);
    GemDlg^.C[GemDlg^.N] := C;
  End;
End;

{ un objet de dialogue et ses enfants ; PX, PY : origine du parent en points }
Procedure GemObjTree(T, K, PX, PY, Depth : LongInt);
Var O, Ty, Fl, St, Sp, X, Y, W, H, Ch, Ju, L : LongInt; C : TCtl; S, Tm, Pre : String;
Begin
  If Depth > 12 Then Exit;
  O := GObj(T, K);
  Ty := GW(O + 6) And 255; Fl := GW(O + 8); St := GW(O + 10); Sp := GL(O + 12);
  X := PX + GemPx(GW(O + 16), 8); Y := PY + GemPx(GW(O + 18), 16);
  W := GemPx(GW(O + 20), 8); H := GemPx(GW(O + 22), 16);
  If K > 0 Then
  Begin
    FillChar(C, SizeOf(C), 0);
    C.TextOrd := -1;
    C.Id := K;
    C.X := X Div 2; C.Y := Y Div 2; C.W := MaxI(1, W Div 2); C.H := MaxI(1, H Div 2);
    C.Style := WW_CHILD;
    If (Fl And GF_HIDETREE) = 0 Then C.Style := C.Style Or WW_VISIBLE;
    If (St And GS_DISABLED) <> 0 Then C.Style := C.Style Or WW_DISABLED;
    Case Ty Of
      G_BUTTON :
        Begin
          C.Cls := CL_BUTTON;
          C.Text := Copy(GStr(Sp), 1, 127);
          If (Fl And GF_RBUTTON) <> 0 Then C.Style := C.Style Or BS_AUTORADIOBUTTON
          Else If (Fl And (GF_EXIT Or GF_TOUCHEXIT)) <> 0 Then
          Begin
            If (Fl And GF_DEFAULT) <> 0 Then C.Style := C.Style Or BS_DEFPUSHBUTTON Or WW_TABSTOP
            Else C.Style := C.Style Or WW_TABSTOP;
          End
          Else If (Fl And GF_SELECTABLE) <> 0 Then C.Style := C.Style Or BS_AUTOCHECKBOX Or WW_TABSTOP
          Else C.Style := C.Style Or WW_TABSTOP;
          GemAdd(C);
        End;
      G_STRING :
        Begin
          C.Cls := CL_STATIC;
          C.Text := Copy(GStr(Sp), 1, 127);
          C.Style := C.Style Or WW_GROUP;
          GemAdd(C);
        End;
      G_TEXT, G_BOXTEXT, G_FTEXT, G_FBOXTEXT :
        Begin
          S := GStr(GL(Sp));
          Tm := GStr(GL(Sp + 4));
          Ju := GW(Sp + 16);
          If (S <> '') And (S[1] = '@') Then S := '';
          If ((Ty = G_FTEXT) Or (Ty = G_FBOXTEXT)) And ((Fl And GF_EDITABLE) <> 0) Then
          Begin
            L := Pos('_', Tm);
            If L > 1 Then
            Begin
              Pre := Copy(Tm, 1, L - 1);
              C.Cls := CL_STATIC; C.Text := Copy(Trim(Pre), 1, 127); C.Style := (C.Style And Not WW_DISABLED) Or WW_GROUP;
              C.W := (L - 1) * 4;
              C.Id := -1;
              GemAdd(C);
              C.X := C.X + (L - 1) * 4; C.W := MaxI(8, (Length(Tm) - L + 1) * 4);
              C.Id := K;
            End;
            C.Cls := CL_EDIT; C.Text := Copy(S, 1, 127);
            C.Style := WW_CHILD Or WW_VISIBLE Or WW_BORDER Or WW_TABSTOP Or WES_AUTOHSCROLL;
            If (St And GS_DISABLED) <> 0 Then C.Style := C.Style Or WW_DISABLED;
            GemAdd(C);
          End
          Else
          Begin
            If (Ty = G_FTEXT) Or (Ty = G_FBOXTEXT) Then
            Begin
              L := Pos('_', Tm);
              If L > 0 Then S := Copy(Tm, 1, L - 1) + S Else S := Tm;
            End;
            C.Cls := CL_STATIC; C.Text := Copy(S, 1, 127);
            If Ju = 1 Then C.Style := C.Style Or WSS_RIGHT
            Else If Ju = 2 Then C.Style := C.Style Or WSS_CENTER;
            If (Ty = G_BOXTEXT) Or (Ty = G_FBOXTEXT) Then C.Style := C.Style Or WW_BORDER;
            C.Style := C.Style Or WW_GROUP;
            GemAdd(C);
          End;
        End;
      G_BOXCHAR :
        Begin
          Ch := (Sp Shr 24) And 255;
          If (Fl And (GF_SELECTABLE Or GF_EXIT Or GF_TOUCHEXIT)) <> 0 Then
          Begin
            C.Cls := CL_BUTTON; C.Style := C.Style Or WW_TABSTOP;
          End
          Else
          Begin
            C.Cls := CL_STATIC; C.Style := C.Style Or WSS_CENTER Or WW_BORDER;
          End;
          If Ch > 0 Then C.Text := AtariToOemS(Chr(Ch));
          GemAdd(C);
        End;
      G_BOX :
        Begin
          C.Cls := CL_STATIC; C.Style := C.Style Or 7;   { SS_BLACKFRAME }
          GemAdd(C);
        End;
      G_ICON :
        Begin
          C.Cls := CL_STATIC; C.Style := C.Style Or WSS_ICON;
          C.Text := GemIcon(Sp);
          If C.Text <> '' Then GemAdd(C);
          S := GStr(GL(Sp + 8));
          If S <> '' Then
          Begin
            C.Cls := CL_STATIC; C.Style := WW_CHILD Or WW_VISIBLE Or WSS_CENTER;
            C.Text := Copy(S, 1, 127);
            C.Y := C.Y + C.H; C.H := 8; C.Id := -1;
            GemAdd(C);
          End;
        End;
      G_IMAGE :
        Begin
          C.Cls := CL_STATIC; C.Style := C.Style Or $E;   { SS_BITMAP }
          C.Text := GemBitmap(Sp);
          If C.Text <> '' Then GemAdd(C);
        End;
      G_IBOX : ;
    Else
      Inc(GemSkipped);
    End;
  End;
  { enfants }
  Ch := GW(O + 2);
  L := 0;
  While (Ch > 0) And (Ch <> K) And (Ch < GemNObs) And (L < 500) Do
  Begin
    GemObjTree(T, Ch, X, Y, Depth + 1);
    Ch := GW(GObj(T, Ch));
    Inc(L);
  End;
End;

Function GemHasTitle(T : LongInt) : Boolean;
Var K : LongInt;
Begin
  GemHasTitle := False;
  For K := 0 To 300 Do
  Begin
    If GObj(T, K) + 24 > InN Then Exit;
    If (GW(GObj(T, K) + 6) And 255) = G_TITLE Then
    Begin
      GemHasTitle := True;
      Exit;
    End;
    If (GW(GObj(T, K) + 8) And GF_LASTOB) <> 0 Then Exit;
  End;
End;

Procedure GemDialog(T, Tr : LongInt);
Var R : PRes; O : LongInt;
Begin
  R := ResNew(RT_DIALOG);
  R^.Id := -1; R^.Name := 'ARBRE' + IStr(Tr);
  GemDlg := DlgNew;
  R^.Dlg := GemDlg;
  O := GObj(T, 0);
  GemDlg^.X := 0; GemDlg^.Y := 0;
  GemDlg^.W := MaxI(16, GemDx(GW(O + 20))); GemDlg^.H := MaxI(16, GemDy(GW(O + 22)));
  GemDlg^.Style := WW_POPUP Or WW_BORDER Or WW_CAPTION Or WW_SYSMENU Or DS_MODALFRAME Or DS_SETFONT;
  GemDlg^.FontName := 'MS Sans Serif'; GemDlg^.FontSize := 8;
  GemDlg^.Caption := 'Arbre ' + IStr(Tr);
  GemDlg^.MenuOrd := -1;
  GemObjTree(T, 0, 0, 0, 0);
  Dummy := ResAdd(R);
End;

Function GemCheck(N : LongInt) : Boolean;
Var Sz : LongInt;
Begin
  Sz := GW(34);
  GemCheck := (N >= 36) And (GW(2) <= N) And (GW(18) <= N) And (GW(20) <= 2000) And (GW(22) <= 200) And
              (Sz <= N + 4) And (Sz >= 36) And (GW(2) >= 36);
End;

{ lecture d'un .RSC (ajoute au projet) }
Function GemLoad(P : PBytes; N : LongInt) : Boolean;
Var K, NT, NS, NI, TI, T, Before, FS, FI : LongInt; Tb : PRes;
Begin
  GemLoad := False;
  ErrMsg := '';
  GemSkipped := 0; GemImgN := 0;
  PushIn(P, N);
  GemLE := False;
  If Not GemCheck(N) Then
  Begin
    GemLE := True;
    If Not GemCheck(N) Then
    Begin
      PopIn;
      ErrMsg := 'fichier RSC invalide';
      Exit;
    End;
  End;
  Before := NRes;
  GemObj := GW(2);
  GemNObs := GW(20);
  NT := GW(22); NS := GW(30); NI := GW(32);
  TI := GW(18); FS := GW(10); FI := GW(16);
  For K := 0 To NT - 1 Do
  Begin
    T := GL(TI + K * 4);
    If (T < 36) Or (T >= N) Then Continue;
    If GemHasTitle(T) Then GemMenu(T, K) Else GemDialog(T, K);
  End;
  If NS > 0 Then
  Begin
    Tb := ResNew(RT_STRING);
    Tb^.Id := 0;
    Tb^.Str := StrNew;
    For K := 0 To NS - 1 Do Dummy := Ord(StrAdd(Tb^.Str, K, '', GStr(GL(FS + K * 4))));
    Dummy := ResAdd(Tb);
  End;
  For K := 0 To NI - 1 Do Dummy := Length(GemBitmap(GL(FI + K * 4)));
  PopIn;
  GemLoad := NRes > Before;
End;

{ ==================================================================== }
{ Operations sur le projet : ouvrir, enregistrer, verifier, modele      }
{ ==================================================================== }

Const
  MaxVerMsg = 60;

Var
  ProjFile : String;          { fichier du projet (.RC, .RES...) }
  ProjFmt : LongInt;          { 1 .RC, 2 .RES 16 bits, 3 .RES 32 bits, 4 image, 5 .RSC, 6 Macintosh }
  Res32Default : Boolean;     { format .RES par defaut : 32 bits }
  VerMsg : Array[1..MaxVerMsg] Of String[100];
  VerRes : Array[1..MaxVerMsg] Of LongInt;
  NVerMsg : LongInt;
  MruFile : Array[1..4] Of String[79];
  OptGrid, OptSnap : Boolean;
  OptGridStep : LongInt;

{ ouverture d'une image seule (.ICO, .CUR, .ANI, .BMP) en projet }
Function ImageOpen(Const Name : String; P : PBytes; N : LongInt) : Boolean;
Var R : PRes; G : PImgGrp; E : String; Ok : Boolean;
Begin
  ImageOpen := False;
  E := ExtOf(Name);
  If E = '.BMP' Then
  Begin
    R := ResNew(RT_BITMAP); G := GrpNew(1); G^.N := 1;
    Ok := BmpRead(P, N, G^.Im[1]);
  End
  Else If E = '.CUR' Then
  Begin
    R := ResNew(RT_GROUP_CURSOR); G := GrpNew(3);
    Ok := IcoRead(P, N, G);
  End
  Else If E = '.ANI' Then
  Begin
    R := ResNew(RT_ANICURSOR); G := GrpNew(4);
    Ok := AniRead(P, N, G);
  End
  Else
  Begin
    R := ResNew(RT_GROUP_ICON); G := GrpNew(2);
    Ok := IcoRead(P, N, G);
  End;
  R^.Img := G;
  R^.FileRef := Copy(UpStr(NameOnly(Name)), 1, 79);
  If Not Ok Then
  Begin
    ResFree(R);
    ErrMsg := 'image illisible';
    Exit;
  End;
  ImageOpen := ResAdd(R) > 0;
End;

{ ouvre un fichier ; Merge : ajoute au projet ouvert }
Function ProjOpen(Const Name : String; Merge : Boolean) : Boolean;
Var P : PBytes; N : LongInt; E : String; Ok : Boolean;
Begin
  ProjOpen := False;
  ErrMsg := ''; ErrLine := 0; WarnN := 0;
  If Not LoadFile(Name, P, N) Then
  Begin
    ErrMsg := 'fichier introuvable : ' + Name;
    Exit;
  End;
  If Not Merge Then ProjClear;
  E := ExtOf(Name);
  RcDir := DirOf(Name);
  Ok := False;
  If (E = '.RC') Or (E = '.DLG') Or (E = '.RC2') Then
  Begin
    Ok := RcParse(P, N);
    If Not Merge Then ProjFmt := 1;
  End
  Else If E = '.RES' Then
  Begin
    Ok := ResLoad(P, N);
    If Not Merge Then
      If LastFmt = 32 Then ProjFmt := 3 Else ProjFmt := 2;
  End
  Else If (E = '.ICO') Or (E = '.CUR') Or (E = '.ANI') Or (E = '.BMP') Then
  Begin
    Ok := ImageOpen(Name, P, N);
    If Not Merge Then ProjFmt := 4;
  End
  Else If E = '.RSC' Then
  Begin
    Ok := GemLoad(P, N);
    If Not Merge Then ProjFmt := 5;
  End
  Else
  Begin
    { selon le contenu : .RES, Macintosh, GEM }
    If (N >= 32) And (P^[0] = 0) And (P^[1] = 0) And (P^[2] = 0) And (P^[3] = 0) And (P^[4] = 32) Then
    Begin
      Ok := ResLoad(P, N);
      If Not Merge Then ProjFmt := 3;
    End
    Else
    Begin
      Ok := MacLoad(P, N);
      If Ok Then
      Begin
        If Not Merge Then ProjFmt := 6;
      End
      Else
      Begin
        Ok := GemLoad(P, N);
        If Ok And Not Merge Then ProjFmt := 5;
      End;
    End;
  End;
  FreeFile(P, N);
  If Ok And Not Merge Then
  Begin
    ProjFile := Name;
    Modified := False;
  End;
  If Ok And Merge Then Modified := True;
  ProjOpen := Ok;
End;

{ enregistre le projet : le format suit l'extension }
Function ProjSave(Const Name : String) : Boolean;
Var B, H : TBuf; E, Hd : String; Ok : Boolean; K, NH : LongInt;
Begin
  ProjSave := False;
  E := ExtOf(Name);
  BInit(B);
  WriteErr := '';
  If E = '.RES' Then ResWrite(B, Res32Default)
  Else
  Begin
    { en-tete .H : symboles venus d'un en-tete }
    NH := 0;
    For K := 1 To NSym Do
      If SymSrc[K] = 1 Then Inc(NH);
    If (NH > 0) And (HdrName = '') Then
    Begin
      HdrName := ChangeExt(Name, '.H');
      If NInc < MaxInc Then
      Begin
        Inc(NInc);
        IncLine[NInc] := '#include "' + NameOnly(HdrName) + '"';
      End;
    End;
    RcWrite(B, NameOnly(Name), DirOf(Name));
    If (NH > 0) And (HdrName <> '') Then
    Begin
      Hd := HdrName;
      BInit(H);
      HdrWrite(H);
      If Not SaveBuf(Hd, H) Then WriteErr := Hd;
      BDone(H);
      HdrDirty := False;
    End;
  End;
  Ok := SaveBuf(Name, B);
  BDone(B);
  If Not Ok Then
  Begin
    ErrMsg := 'impossible d'''#130'crire ' + Name;
    Exit;
  End;
  If WriteErr <> '' Then
  Begin
    ErrMsg := 'impossible d'''#130'crire ' + WriteErr;
    Exit;
  End;
  ProjFile := Name;
  If E = '.RES' Then
  Begin
    If Res32Default Then ProjFmt := 3 Else ProjFmt := 2;
  End
  Else ProjFmt := 1;
  Modified := False;
  ProjSave := True;
End;

Function Os2Export(Const Name : String) : Boolean;
Var B : TBuf; Ok : Boolean;
Begin
  BInit(B);
  Os2Write(B, DirOf(Name));
  Ok := SaveBuf(Name, B) And (WriteErr = '');
  BDone(B);
  If Not Ok Then ErrMsg := 'impossible d'''#130'crire ' + Name;
  Os2Export := Ok;
End;

{ exporte une ressource image dans son format de fichier }
Function ResExport(R : PRes; Const Name : String) : Boolean;
Var B : TBuf;
Begin
  BInit(B);
  ResFileData(R, B);
  ResExport := SaveBuf(Name, B);
  BDone(B);
End;

{ --- verification du projet (TODO 22) --- }

Procedure VAdd(R : LongInt; Const S : String);
Begin
  If NVerMsg >= MaxVerMsg Then Exit;
  Inc(NVerMsg);
  VerMsg[NVerMsg] := Copy(S, 1, 100);
  VerRes[NVerMsg] := R;
End;

Function MenuHasId(Id : LongInt) : Boolean;
Var K, J : LongInt;
Begin
  MenuHasId := True;
  For K := 1 To NRes Do
    If Res[K]^.Mnu <> Nil Then
      For J := 1 To Res[K]^.Mnu^.N Do
        If Res[K]^.Mnu^.M[J].Id = Id Then Exit;
  MenuHasId := False;
End;

Function FindResByName(T, Id : LongInt; Const Nm : String) : LongInt;
Var K : LongInt;
Begin
  FindResByName := 0;
  For K := 1 To NRes Do
    If (Res[K]^.RType = T) And (((Id >= 0) And (Res[K]^.Id = Id)) Or
       ((Id < 0) And (Res[K]^.Id < 0) And (UpStr(Res[K]^.Name) = UpStr(Nm)))) Then
    Begin
      FindResByName := K;
      Exit;
    End;
End;

Function ProjVerify : LongInt;
Var K, J, Q : LongInt; R : PRes; D : PDialog; M : PMenu; S : String;
Begin
  NVerMsg := 0;
  For K := 1 To NRes Do
  Begin
    R := Res[K];
    S := TypeKw(R) + ' ' + ResName(R) + ' : ';
    For J := K + 1 To NRes Do
      If SameType(R, Res[J]) And (R^.Lang = Res[J]^.Lang) And (R^.Str = Nil) And
         (((R^.Id >= 0) And (R^.Id = Res[J]^.Id)) Or ((R^.Id < 0) And (Res[J]^.Id < 0) And (UpStr(R^.Name) = UpStr(Res[J]^.Name)))) Then
        VAdd(J, S + 'nom en double');
    If R^.Dlg <> Nil Then
    Begin
      D := R^.Dlg;
      If (D^.W <= 0) Or (D^.H <= 0) Then VAdd(K, S + 'taille nulle');
      For J := 1 To D^.N Do
      Begin
        If (D^.C[J].X < 0) Or (D^.C[J].Y < 0) Or (D^.C[J].X + D^.C[J].W > D^.W) Or (D^.C[J].Y + D^.C[J].H > D^.H) Then
          VAdd(K, S + 'contr'#147'le ' + IdText(D^.C[J].Id, D^.C[J].IdName) + ' hors du dialogue');
        { une icone ou un bitmap de taille 0 prend la taille de son image
          (comme dans Windows) : ce n'est pas un defaut }
        If ((D^.C[J].W <= 0) Or (D^.C[J].H <= 0)) And
           Not ((D^.C[J].Cls = CL_STATIC) And (((D^.C[J].Style And $1F) = WSS_ICON) Or
                ((D^.C[J].Style And $1F) = WSS_BITMAP))) Then
          VAdd(K, S + 'contr'#147'le ' + IdText(D^.C[J].Id, D^.C[J].IdName) + ' de taille nulle');
        If (D^.C[J].Id <> -1) And (D^.C[J].Id <> $FFFF) Then
          For Q := J + 1 To D^.N Do
            If D^.C[Q].Id = D^.C[J].Id Then
              VAdd(K, S + 'identificateur ' + IdText(D^.C[J].Id, D^.C[J].IdName) + ' en double');
        If (D^.C[J].Cls = CL_STATIC) And ((D^.C[J].Style And $1F) = WSS_ICON) Then
          If FindResByName(RT_GROUP_ICON, D^.C[J].TextOrd, D^.C[J].Text) = 0 Then
            VAdd(K, S + 'ic'#147'ne ' + CtlTextRC(D^.C[J]) + ' absente du projet');
      End;
      If (D^.MenuOrd >= 0) Or (D^.MenuName <> '') Then
        If FindResByName(RT_MENU, D^.MenuOrd, D^.MenuName) = 0 Then VAdd(K, S + 'menu absent du projet');
    End;
    If R^.Mnu <> Nil Then
    Begin
      M := R^.Mnu;
      If M^.N = 0 Then VAdd(K, S + 'menu vide');
      For J := 1 To M^.N Do
        If ((M^.M[J].Flags And (MF_POPUP Or MF_SEP)) = 0) And (M^.M[J].Id <> 0) Then
          For Q := J + 1 To M^.N Do
            If ((M^.M[Q].Flags And (MF_POPUP Or MF_SEP)) = 0) And (M^.M[Q].Id = M^.M[J].Id) Then
              VAdd(K, S + 'commande ' + IdText(M^.M[J].Id, M^.M[J].IdName) + ' en double');
      For J := 1 To M^.N Do
        If ((M^.M[J].Flags And MF_POPUP) <> 0) And Not MHasKids(M, J) Then
          VAdd(K, S + 'sous-menu ' + RcQ(M^.M[J].Text) + ' vide');
    End;
    If R^.Acc <> Nil Then
      For J := 1 To R^.Acc^.N Do
      Begin
        If Not MenuHasId(R^.Acc^.A[J].Id) Then
          VAdd(K, S + 'acc'#130'l'#130'rateur ' + IdText(R^.Acc^.A[J].Id, R^.Acc^.A[J].IdName) + ' sans commande de menu');
        For Q := J + 1 To R^.Acc^.N Do
          If (R^.Acc^.A[Q].Key = R^.Acc^.A[J].Key) And (R^.Acc^.A[Q].Flags = R^.Acc^.A[J].Flags) Then
            VAdd(K, S + 'touche ' + AccKeyText(R^.Acc^.A[J].Key, R^.Acc^.A[J].Flags) + ' en double');
      End;
    If R^.Str <> Nil Then
      For J := 1 To R^.Str^.N Do
        For Q := J + 1 To R^.Str^.N Do
          If R^.Str^.E[Q]^.Id = R^.Str^.E[J]^.Id Then
            VAdd(K, S + 'cha'#140'ne ' + IdText(R^.Str^.E[J]^.Id, R^.Str^.E[J]^.IdName) + ' en double');
    If R^.Img <> Nil Then
    Begin
      If R^.Img^.N = 0 Then VAdd(K, S + 'aucune image');
      For J := 1 To R^.Img^.N Do
        If (R^.Img^.Kind <> 1) And ((R^.Img^.Im[J].W > 256) Or (R^.Img^.Im[J].H > 256)) Then
          VAdd(K, S + 'image de plus de 256 points');
    End;
    If R^.Ver <> Nil Then
      If R^.Ver^.NTr = 0 Then VAdd(K, S + 'pas de bloc VarFileInfo (Translation)');
  End;
  ProjVerify := NVerMsg;
End;

{ --- projet modele (TODO 21) --- }

Procedure ProjTemplate;
Var R : PRes; K : LongInt; G : PImgGrp;
Begin
  ProjClear;
  SymSet('IDM_NOUVEAU', 101, 1); SymSet('IDM_OUVRIR', 102, 1); SymSet('IDM_ENREGISTRER', 103, 1);
  SymSet('IDM_QUITTER', 104, 1); SymSet('IDM_APROPOS', 105, 1); SymSet('IDD_APROPOS', 100, 1);
  SymSet('IDI_PRINCIPALE', 1, 1); SymSet('IDS_TITRE', 1, 1); SymSet('IDS_PRET', 2, 1);
  R := ResCreate(RT_MENU, '');
  R^.Id := 1;
  Dummy := ResAdd(R);
  R := ResCreate(RT_ACCELERATOR, '');
  R^.Id := 1;
  R^.Acc^.N := 3;
  R^.Acc^.A[1].Key := Ord('N'); R^.Acc^.A[1].Flags := FVIRTKEY Or FCONTROL; R^.Acc^.A[1].Id := 101;
  R^.Acc^.A[1].IdName := 'IDM_NOUVEAU';
  R^.Acc^.A[2].Key := Ord('O'); R^.Acc^.A[2].Flags := FVIRTKEY Or FCONTROL; R^.Acc^.A[2].Id := 102;
  R^.Acc^.A[2].IdName := 'IDM_OUVRIR';
  R^.Acc^.A[3].Key := Ord('S'); R^.Acc^.A[3].Flags := FVIRTKEY Or FCONTROL; R^.Acc^.A[3].Id := 103;
  R^.Acc^.A[3].IdName := 'IDM_ENREGISTRER';
  Dummy := ResAdd(R);
  R := ResCreate(RT_DIALOG, '');
  R^.Id := 100; R^.Name := 'IDD_APROPOS';
  R^.Dlg^.Caption := 'A propos';
  R^.Dlg^.W := 184; R^.Dlg^.H := 70;
  R^.Dlg^.N := 0;
  Inc(R^.Dlg^.N);
  CtlSet(R^.Dlg^.C[R^.Dlg^.N], CL_STATIC, '', -1, 8, 8, 21, 20, WW_CHILD Or WW_VISIBLE Or WSS_ICON);
  R^.Dlg^.C[R^.Dlg^.N].TextOrd := 1; R^.Dlg^.C[R^.Dlg^.N].Text := 'IDI_PRINCIPALE';
  Inc(R^.Dlg^.N);
  CtlSet(R^.Dlg^.C[R^.Dlg^.N], CL_STATIC, 'Application 1.0', -1, 40, 10, 130, 8, WW_CHILD Or WW_VISIBLE Or WW_GROUP);
  Inc(R^.Dlg^.N);
  CtlSet(R^.Dlg^.C[R^.Dlg^.N], CL_STATIC, 'Cr'#130#130' avec l''Atelier de ressources', -1, 40, 22, 138, 8,
         WW_CHILD Or WW_VISIBLE Or WW_GROUP);
  Inc(R^.Dlg^.N);
  CtlSet(R^.Dlg^.C[R^.Dlg^.N], CL_BUTTON, 'OK', 1, 67, 48, 50, 14,
         WW_CHILD Or WW_VISIBLE Or WW_TABSTOP Or BS_DEFPUSHBUTTON);
  R^.Dlg^.C[R^.Dlg^.N].IdName := 'IDOK';
  Dummy := ResAdd(R);
  R := ResCreate(RT_STRING, '');
  R^.Id := 0;
  R^.Str^.E[1]^.Text := 'Application'; R^.Str^.E[1]^.IdName := 'IDS_TITRE';
  Dummy := Ord(StrAdd(R^.Str, 2, 'IDS_PRET', 'Pr'#136't'));
  Dummy := ResAdd(R);
  R := ResCreate(RT_GROUP_ICON, '');
  R^.Id := 1; R^.Name := 'IDI_PRINCIPALE';
  G := R^.Img;
  { icone : cadre bleu, diagonale jaune }
  For K := 4 To 27 Do
  Begin
    ImgPut(G^.Im[1], K, 4, 9, 0); ImgPut(G^.Im[1], K, 27, 9, 0);
    ImgPut(G^.Im[1], 4, K, 9, 0); ImgPut(G^.Im[1], 27, K, 9, 0);
  End;
  ImgRect(G^.Im[1], 5, 5, 26, 26, 12, 0, True);
  ImgLine(G^.Im[1], 6, 6, 25, 25, 11, 0);
  ImgLine(G^.Im[1], 6, 25, 25, 6, 11, 0);
  Dummy := ResAdd(R);
  R := ResCreate(RT_VERSION, '');
  R^.Id := 1;
  Dummy := ResAdd(R);
  ProjFile := '';
  ProjFmt := 1;
  Modified := True;
End;

{ --- fichier WORKSHOP.INI : options et fichiers recents (TODO 24) --- }

Procedure IniLoad(Const Name : String);
Var P : PBytes; N, O, K : LongInt; S, Key, V : String;
Begin
  If Not LoadFile(Name, P, N) Then Exit;
  O := 0;
  While O < N Do
  Begin
    S := '';
    While (O < N) And (P^[O] <> 10) Do
    Begin
      If (P^[O] <> 13) And (Length(S) < 250) Then S := S + Chr(P^[O]);
      Inc(O);
    End;
    Inc(O);
    K := Pos('=', S);
    If K = 0 Then Continue;
    Key := UpStr(Trim(Copy(S, 1, K - 1)));
    V := Trim(Copy(S, K + 1, 255));
    If (Length(Key) = 4) And (Copy(Key, 1, 3) = 'MRU') And (Key[4] In ['1'..'4']) Then
      MruFile[Ord(Key[4]) - 48] := Copy(V, 1, 79)
    Else If Key = 'GRILLE' Then OptGrid := V = '1'
    Else If Key = 'MAGNETISME' Then OptSnap := V = '1'
    Else If Key = 'PAS' Then
    Begin
      If NumVal(V, K) And (K >= 2) And (K <= 20) Then OptGridStep := K;
    End
    Else If Key = 'RES32' Then Res32Default := V = '1'
    Else If Key = 'PAGECODE' Then
    Begin
      If NumVal(V, K) And ((K = 850) Or (K = 1252)) Then RcCodePage := K;
    End;
  End;
  FreeFile(P, N);
End;

Procedure IniSave(Const Name : String);
Var B : TBuf; K : LongInt;
Begin
  BInit(B);
  BLine(B, '[Atelier]');
  For K := 1 To 4 Do
    If MruFile[K] <> '' Then BLine(B, 'MRU' + IStr(K) + '=' + MruFile[K]);
  BLine(B, 'GRILLE=' + IStr(Ord(OptGrid)));
  BLine(B, 'MAGNETISME=' + IStr(Ord(OptSnap)));
  BLine(B, 'PAS=' + IStr(OptGridStep));
  BLine(B, 'RES32=' + IStr(Ord(Res32Default)));
  BLine(B, 'PAGECODE=' + IStr(RcCodePage));
  Dummy := Ord(SaveBuf(Name, B));
  BDone(B);
End;

Procedure MruAdd(Const Name : String);
Var K, J : LongInt; N : String;
Begin
  N := Copy(Name, 1, 79);
  J := 4;
  For K := 1 To 4 Do
    If UpStr(MruFile[K]) = UpStr(N) Then J := K;
  For K := J DownTo 2 Do MruFile[K] := MruFile[K - 1];
  MruFile[1] := N;
End;

{ ==================================================================== }
{ Essais (/TEST) : resultats sur le port serie COM1                     }
{ ==================================================================== }

Var
  TestDir : String;
  TB : TBuf;

Procedure TL_(Const S : String);
Begin
  BLine(TB, S);
End;

Function BufEq(Var A, B : TBuf) : Boolean;
Var K : LongInt;
Begin
  BufEq := False;
  If A.N <> B.N Then Exit;
  For K := 0 To A.N - 1 Do
    If A.P^[K] <> B.P^[K] Then Exit;
  BufEq := True;
End;

Function MemEq(A, B : PBytes; N : LongInt) : Boolean;
Var K : LongInt;
Begin
  MemEq := False;
  For K := 0 To N - 1 Do
    If A^[K] <> B^[K] Then Exit;
  MemEq := True;
End;

{ premiere difference (pour le journal) }
Function BufDiff(Var A, B : TBuf) : String;
Var K, L : LongInt; S : String;
Begin
  K := 0;
  While (K < A.N) And (K < B.N) And (A.P^[K] = B.P^[K]) Do Inc(K);
  S := 'tailles ' + IStr(A.N) + '/' + IStr(B.N) + ', '#130'cart '#133' ' + IStr(K) + ' : ';
  For L := K To MinI(K + 30, A.N) - 1 Do
    If A.P^[L] >= 32 Then S := S + Chr(A.P^[L]) Else S := S + '.';
  S := S + ' | ';
  For L := K To MinI(K + 30, B.N) - 1 Do
    If B.P^[L] >= 32 Then S := S + Chr(B.P^[L]) Else S := S + '.';
  BufDiff := S;
End;

{ le format 16 bits n'a pas de langue : on garde une seule langue }
Procedure DropLang(L : LongInt);
Var K : LongInt;
Begin
  K := NRes;
  While K >= 1 Do
  Begin
    If Res[K]^.Lang = L Then ResDelete(K);
    Dec(K);
  End;
End;

Function FindRes(T, Id : LongInt) : PRes;
Var K : LongInt;
Begin
  FindRes := Nil;
  For K := 1 To NRes Do
    If (Res[K]^.RType = T) And (Res[K]^.Id = Id) Then
    Begin
      FindRes := Res[K];
      Exit;
    End;
End;

Function FindNamed(Const Nm : String) : PRes;
Var K : LongInt;
Begin
  FindNamed := Nil;
  For K := 1 To NRes Do
    If UpStr(Res[K]^.Name) = UpStr(Nm) Then
    Begin
      FindNamed := Res[K];
      Exit;
    End;
End;

Function StrOf(R : PRes; Id : LongInt) : String;
Var K : LongInt;
Begin
  StrOf := '?';
  If (R = Nil) Or (R^.Str = Nil) Then Exit;
  K := StrFindId(R^.Str, Id);
  If K > 0 Then StrOf := R^.Str^.E[K]^.Text;
End;

{ script d'essai : toutes les instructions }
Procedure MakeTestRc;
Begin
  BInit(TB);
  TL_('// Script d''essai de l''Atelier de ressources');
  TL_('#include "absent.h"');
  TL_('#include <windows.h>');
  TL_('#define IDD_ESSAI 200');
  TL_('#define IDC_NOM 201 // nom');
  TL_('#define IDC_LISTE 202 /* liste */');
  TL_('#define IDM_OUVRIR 301');
  TL_('#define IDM_QUITTER 302');
  TL_('#define IDM_COPIER (IDM_OUVRIR + 10)');
  TL_('#define MACRO(x) ((x)+1)');
  TL_('#ifdef IDM_OUVRIR');
  TL_('#define AVEC_OUVRIR 1');
  TL_('#else');
  TL_('#define SANS_OUVRIR 1');
  TL_('#endif');
  TL_('#if defined(SANS_OUVRIR) || 0');
  TL_('CECI N''EST PAS LU');
  TL_('#elif IDM_QUITTER > 300');
  TL_('#define ELIF_OK 1');
  TL_('#endif');
  TL_('#pragma code_page(1252)');
  TL_('LANGUAGE LANG_FRENCH, SUBLANG_FRENCH');
  TL_('');
  TL_('IDD_ESSAI DIALOG DISCARDABLE 10, 20, 200, 120');
  TL_('STYLE DS_MODALFRAME | WS_POPUP | WS_CAPTION | WS_SYSMENU');
  TL_('CAPTION "Essai de dialogue"');
  TL_('FONT 8, "MS Sans Serif"');
  TL_('MENU 1');
  TL_('BEGIN');
  TL_('  LTEXT "&Nom :", -1, 8, 8, 40, 8');
  TL_('  EDITTEXT IDC_NOM, 50, 6, 100, 12, ES_AUTOHSCROLL');
  TL_('  LISTBOX IDC_LISTE, 8, 24, 80, 60, LBS_SORT | WS_VSCROLL | WS_TABSTOP');
  TL_('  COMBOBOX 203, 100, 24, 80, 60, CBS_DROPDOWNLIST | WS_VSCROLL');
  TL_('  CHECKBOX "Case", 204, 100, 44, 60, 10');
  TL_('  AUTORADIOBUTTON "Un", 205, 100, 56, 40, 10, WS_GROUP');
  TL_('  GROUPBOX "Groupe", -1, 4, 90, 100, 26');
  TL_('  CONTROL "Glissi'#232're", 206, "msctls_trackbar32", WS_CHILD | WS_VISIBLE | 1, 110, 74, 80, 12');
  TL_('  DEFPUSHBUTTON "OK", IDOK, 140, 100, 50, 14');
  TL_('  PUSHBUTTON "Annuler", IDCANCEL, 84, 100, 50, 14, NOT WS_TABSTOP');
  TL_('  ICON 1, -1, 170, 4');
  TL_('  SCROLLBAR 207, 8, 86, 80, 8');
  TL_('  CONTROL "", 208, "Edit", ES_MULTILINE | WS_BORDER, 110, 4, 50, 16');
  TL_('END');
  TL_('');
  TL_('210 DIALOGEX 0, 0, 160, 60, 1234');
  TL_('STYLE WS_POPUP | WS_BORDER');
  TL_('EXSTYLE WS_EX_TOOLWINDOW');
  TL_('CAPTION "Ex"');
  TL_('FONT 9, "Tahoma", 700, 1, 0');
  TL_('{');
  TL_('  CONTROL "Bouton", 1, "Button", BS_AUTOCHECKBOX | WS_TABSTOP, 4, 4, 60, 10, WS_EX_CLIENTEDGE, 77');
  TL_('  RTEXT "Droite", 2, 4, 20, 60, 8');
  TL_('}');
  TL_('');
  TL_('1 MENU');
  TL_('BEGIN');
  TL_('  POPUP "&Fichier"');
  TL_('  BEGIN');
  TL_('    MENUITEM "&Ouvrir...\tCtrl+O", IDM_OUVRIR');
  TL_('    MENUITEM SEPARATOR');
  TL_('    MENUITEM "&Quitter", IDM_QUITTER, GRAYED');
  TL_('  END');
  TL_('  POPUP "&Edition"');
  TL_('  BEGIN');
  TL_('    MENUITEM "&Copier", IDM_COPIER, CHECKED');
  TL_('    POPUP "&Plus"');
  TL_('    BEGIN');
  TL_('      MENUITEM "Un", 401');
  TL_('    END');
  TL_('  END');
  TL_('  MENUITEM "&Aide", 500, HELP');
  TL_('END');
  TL_('');
  TL_('2 MENUEX');
  TL_('BEGIN');
  TL_('  POPUP "&Vue", 600');
  TL_('  BEGIN');
  TL_('    MENUITEM "&Grille", 601, , MFS_CHECKED');
  TL_('    MENUITEM "", , MFT_SEPARATOR');
  TL_('    MENUITEM "&R'#232'gle", 602, MFT_STRING, MFS_GRAYED');
  TL_('  END');
  TL_('END');
  TL_('');
  TL_('1 ACCELERATORS');
  TL_('BEGIN');
  TL_('  "^O", IDM_OUVRIR');
  TL_('  VK_F4, IDM_QUITTER, VIRTKEY, ALT');
  TL_('  "C", IDM_COPIER, VIRTKEY, CONTROL, NOINVERT');
  TL_('  "a", 700');
  TL_('  65, 701, ASCII');
  TL_('  VK_DELETE, 702, VIRTKEY, SHIFT');
  TL_('END');
  TL_('');
  TL_('STRINGTABLE');
  TL_('BEGIN');
  TL_('  1, "Premi'#232're cha'#238'ne"');
  TL_('  2, "Deuxi'#232'me ""cit'#233'"""');
  TL_('  IDM_OUVRIR, "Ouvre un fichier"');
  TL_('  40000, "Loin\nsur deux lignes"');
  TL_('END');
  TL_('');
  TL_('LANGUAGE LANG_ENGLISH, SUBLANG_ENGLISH_US');
  TL_('STRINGTABLE');
  TL_('BEGIN');
  TL_('  1, "First string"');
  TL_('END');
  TL_('LANGUAGE LANG_FRENCH, SUBLANG_FRENCH');
  TL_('');
  TL_('1 VERSIONINFO');
  TL_('FILEVERSION 1, 2, 3, 4');
  TL_('PRODUCTVERSION 1, 2, 0, 0');
  TL_('FILEFLAGSMASK 0x3fL');
  TL_('FILEFLAGS 0x0L');
  TL_('FILEOS VOS__WINDOWS32');
  TL_('FILETYPE VFT_APP');
  TL_('FILESUBTYPE 0x0L');
  TL_('BEGIN');
  TL_('  BLOCK "StringFileInfo"');
  TL_('  BEGIN');
  TL_('    BLOCK "040C04E4"');
  TL_('    BEGIN');
  TL_('      VALUE "CompanyName", "Gladir\0"');
  TL_('      VALUE "FileDescription", "Essai"');
  TL_('      VALUE "FileVersion", "1.2.3.4"');
  TL_('    END');
  TL_('  END');
  TL_('  BLOCK "VarFileInfo"');
  TL_('  BEGIN');
  TL_('    VALUE "Translation", 0x40C, 1252');
  TL_('  END');
  TL_('END');
  TL_('');
  TL_('1 RCDATA');
  TL_('BEGIN');
  TL_('  1, 2L, "abc", 0x10');
  TL_('END');
  TL_('');
  TL_('DONNEES MONTYPE PRELOAD FIXED');
  TL_('BEGIN');
  TL_('  "Bonjour\0"');
  TL_('END');
  TL_('');
  TL_('4 RCDATA');
  TL_('BEGIN');
  TL_('  ''41 42 43 00''');
  TL_('END');
  TL_('');
  TL_('1 ICON "WSTESSAI.ICO"');
  TL_('IDC_MAIN CURSOR WSTESSAI.CUR');
  TL_('10 BITMAP MOVEABLE PURE "WSTESSAI.BMP"');
  TL_('11 BITMAP "WSTESS8.BMP"');
  TL_('12 BITMAP "WSTESS24.BMP"');
  TL_('20 ANICURSOR "WSTESSAI.ANI"');
  TL_('DLG DLGINCLUDE "essai.h"');
End;

{ images d'essai sur le disque }
Procedure MakeTestImages;
Var G : PImgGrp; I : TImage; B : TBuf; K : LongInt;
Begin
  G := GrpNew(2);
  G^.N := 2;
  G^.Im[1].Bpp := 4; ImgDefPal(G^.Im[1]);
  Dummy := Ord(ImgAlloc(G^.Im[1], 32, 32, 4, 0, 1));
  ImgRect(G^.Im[1], 4, 4, 27, 27, 12, 0, True);
  ImgEllipse(G^.Im[1], 8, 8, 23, 23, 14, 0, True);
  G^.Im[2].Bpp := 8; ImgDefPal(G^.Im[2]);
  Dummy := Ord(ImgAlloc(G^.Im[2], 16, 16, 8, 0, 1));
  ImgLine(G^.Im[2], 0, 0, 15, 15, 200, 0);
  ImgRect(G^.Im[2], 2, 10, 6, 14, 40, 0, False);
  BInit(B); IcoWrite(B, G, False); Dummy := Ord(SaveBuf(TestDir + 'WSTESSAI.ICO', B)); BDone(B);
  { curseur }
  For K := 1 To 2 Do ImgFree(G^.Im[K]);
  G^.N := 1;
  G^.Im[1].Bpp := 1; ImgDefPal(G^.Im[1]);
  Dummy := Ord(ImgAlloc(G^.Im[1], 32, 32, 1, 0, 1));
  ImgLine(G^.Im[1], 0, 0, 0, 20, 0, 0);
  ImgLine(G^.Im[1], 0, 0, 14, 14, 0, 0);
  ImgLine(G^.Im[1], 1, 2, 1, 18, 1, 0);
  G^.Im[1].HotX := 1; G^.Im[1].HotY := 2;
  BInit(B); IcoWrite(B, G, True); Dummy := Ord(SaveBuf(TestDir + 'WSTESSAI.CUR', B)); BDone(B);
  { curseur anime de 3 images }
  G^.N := 3; G^.Rate := 12;
  ImgCopy(G^.Im[1], G^.Im[2]); ImgCopy(G^.Im[1], G^.Im[3]);
  ImgLine(G^.Im[2], 5, 20, 20, 20, 0, 0);
  ImgLine(G^.Im[3], 5, 25, 25, 25, 0, 0);
  BInit(B); AniWrite(B, G); Dummy := Ord(SaveBuf(TestDir + 'WSTESSAI.ANI', B)); BDone(B);
  For K := 1 To 3 Do ImgFree(G^.Im[K]);
  FreeMem(G, SizeOf(TImgGrp));
  { bitmaps 4, 8 et 24 bits }
  ImgInit(I);
  I.Bpp := 4; ImgDefPal(I);
  Dummy := Ord(ImgAlloc(I, 37, 21, 4, 15, 0));
  ImgLine(I, 0, 0, 36, 20, 1, 0); ImgRect(I, 3, 3, 10, 10, 9, 0, True);
  BInit(B); BmpWrite(B, I); Dummy := Ord(SaveBuf(TestDir + 'WSTESSAI.BMP', B)); BDone(B);
  ImgSetBpp(I, 8);
  ImgFill(I, 20, 2, 100, 0);
  BInit(B); BmpWrite(B, I); Dummy := Ord(SaveBuf(TestDir + 'WSTESS8.BMP', B)); BDone(B);
  ImgSetBpp(I, 24);
  ImgPut(I, 5, 15, $123456, 0);
  BInit(B); BmpWrite(B, I); Dummy := Ord(SaveBuf(TestDir + 'WSTESS24.BMP', B)); BDone(B);
  ImgFree(I);
End;

Procedure TestImages;
Var I, J : TImage; B, B2 : TBuf; G, H : PImgGrp; Ok : Boolean; K, S1 : LongInt; P : PBytes; N : LongInt;
Begin
  ImgInit(I); ImgInit(J);
  I.Bpp := 4; ImgDefPal(I);
  Check('ImgAlloc', ImgAlloc(I, 16, 16, 4, 0, 0), '');
  ImgRect(I, 2, 2, 13, 13, 9, 0, False);
  ImgFill(I, 8, 8, 12, 0);
  Check('ImgFill (int'#130'rieur)', (ImgGet(I, 8, 8) = 12) And (ImgGet(I, 3, 3) = 12), IStr(ImgGet(I, 8, 8)));
  Check('ImgFill (bord)', (ImgGet(I, 2, 2) = 9) And (ImgGet(I, 0, 0) = 0), IStr(ImgGet(I, 2, 2)));
  ImgLine(I, 0, 15, 15, 0, 14, 0);
  Check('ImgLine', (ImgGet(I, 0, 15) = 14) And (ImgGet(I, 15, 0) = 14) And (ImgGet(I, 7, 8) = 14), '');
  S1 := ImgSum(I);
  ImgFlip(I, 0, 0, 15, 15, True); ImgFlip(I, 0, 0, 15, 15, True);
  Check('ImgFlip x 2', ImgSum(I) = S1, '');
  ImgInvert(I, 0, 0, 15, 15); ImgInvert(I, 0, 0, 15, 15);
  Check('ImgInvert x 2', ImgSum(I) = S1, '');
  ImgCopy(I, J);
  ImgResize(J, 32, 32, False);
  Check('ImgResize 32 x 32', (J.W = 32) And (J.H = 32) And (ImgGet(J, 17, 17) = 12), IStr(ImgGet(J, 17, 17)));
  ImgResize(J, 32, 32, True);
  Check('ImgResize (rotation)', (J.W = 32) And (ImgGet(J, 0, 31) <> -1), '');
  { BMP 4 bits : ecriture, lecture, ecriture identiques }
  BInit(B); BmpWrite(B, I);
  ImgFree(J);
  Ok := BmpRead(B.P, B.N, J);
  BInit(B2); BmpWrite(B2, J);
  Check('BMP 4 bits aller-retour', Ok And BufEq(B, B2) And (ImgSum(J) = S1), BufDiff(B, B2));
  BDone(B); BDone(B2);
  { BMP RLE8 fait a la main : 4 x 2 }
  BInit(B);
  BByte(B, Ord('B')); BByte(B, Ord('M')); BLong(B, 0); BLong(B, 0); BLong(B, 54 + 1024);
  BLong(B, 40); BLong(B, 4); BLong(B, 2); BWord(B, 1); BWord(B, 8); BLong(B, 1); BLong(B, 0);
  BLong(B, 0); BLong(B, 0); BLong(B, 256); BLong(B, 0);
  For K := 0 To 255 Do BLong(B, K * $010101);
  BByte(B, 4); BByte(B, 7); BByte(B, 0); BByte(B, 0);          { ligne du bas : 7 7 7 7 }
  BByte(B, 0); BByte(B, 4); BByte(B, 1); BByte(B, 2); BByte(B, 3); BByte(B, 4); BByte(B, 0); BByte(B, 1);
  ImgFree(J);
  Ok := BmpRead(B.P, B.N, J);
  Check('BMP RLE8', Ok And (ImgGet(J, 0, 1) = 7) And (ImgGet(J, 3, 0) = 4) And (ImgGet(J, 0, 0) = 1), IStr(ImgGet(J, 0, 0)));
  BDone(B);
  { ICO : groupe de 2 images }
  G := GrpNew(2);
  G^.N := 2;
  ImgCopy(I, G^.Im[1]);
  ImgResize(G^.Im[1], 32, 32, False);
  For K := 0 To 31 Do ImgPut(G^.Im[1], K, 0, 0, 1);
  G^.Im[2].Bpp := 1; ImgDefPal(G^.Im[2]);
  Dummy := Ord(ImgAlloc(G^.Im[2], 16, 16, 1, 1, 0));
  ImgLine(G^.Im[2], 0, 0, 15, 0, 0, 1);
  BInit(B); IcoWrite(B, G, False);
  H := GrpNew(2);
  Ok := IcoRead(B.P, B.N, H);
  BInit(B2); IcoWrite(B2, H, False);
  Check('ICO aller-retour', Ok And (H^.N = 2) And BufEq(B, B2) And (ImgMsk(H^.Im[1], 5, 0) = 1) And
        (ImgMsk(H^.Im[1], 5, 5) = 0) And (ImgSum(H^.Im[1]) = ImgSum(G^.Im[1])), BufDiff(B, B2));
  BDone(B); BDone(B2);
  { fichiers d'essai sur le disque }
  MakeTestImages;
  Ok := LoadFile(TestDir + 'WSTESSAI.ANI', P, N);
  For K := 1 To H^.N Do ImgFree(H^.Im[K]);
  H^.N := 0;
  Ok := Ok And AniRead(P, N, H);
  Check('ANI : lecture', Ok And (H^.N = 3) And (H^.Rate = 12) And (ImgGet(H^.Im[3], 10, 25) = 0), IStr(H^.N));
  BInit(B); AniWrite(B, H);
  Check('ANI aller-retour', (B.N = N) And MemEq(B.P, P, N), IStr(B.N) + '/' + IStr(N));
  BDone(B);
  FreeFile(P, N);
  For K := 1 To G^.N Do ImgFree(G^.Im[K]);
  For K := 1 To H^.N Do ImgFree(H^.Im[K]);
  FreeMem(G, SizeOf(TImgGrp)); FreeMem(H, SizeOf(TImgGrp));
  { reduction a 1 bit }
  ImgSetBpp(I, 1);
  Check('ImgSetBpp 1', (I.Bpp = 1) And (I.NPal = 2) And (ImgGet(I, 0, 15) <= 1), '');
  ImgFree(I); ImgFree(J);
End;

{ RC -> texte ; RES 16 / 32 -> octets }
Procedure ProjRc(Var B : TBuf);
Begin
  BInit(B);
  InlineImg := True;
  RcWrite(B, 'ESSAI.RC', '');
  InlineImg := False;
End;

Procedure ProjRes(Var B : TBuf; W32 : Boolean);
Begin
  BInit(B);
  ResWrite(B, W32);
End;

Function ParseBuf(Var B : TBuf) : Boolean;
Begin
  ProjClear;
  RcDir := TestDir;
  ParseBuf := RcParse(B.P, B.N);
End;

Function LoadResBuf(Var B : TBuf) : Boolean;
Begin
  ProjClear;
  LoadResBuf := ResLoad(B.P, B.N);
End;

Procedure TestRc;
Var Src, A, B, R16, R32, X : TBuf; Ok : Boolean; R : PRes; D : PDialog; K, V : LongInt; S : String;
Begin
  MakeTestRc;
  Src := TB;
  RcCodePage := 1252;
  Ok := ParseBuf(Src);
  Check('RC : lecture du script', Ok, ErrMsg + ' (ligne ' + IStr(ErrLine) + ')');
  If Not Ok Then
  Begin
    BDone(Src);
    Exit;
  End;
  Check('RC : nombre de ressources', NRes = 18, IStr(NRes));
  Check('RC : #define (expression)', (SymFind('IDM_COPIER') > 0) And (SymVal[SymFind('IDM_COPIER')] = 311), '');
  Check('RC : #ifdef / #else', (SymFind('AVEC_OUVRIR') > 0) And (SymFind('SANS_OUVRIR') = 0), '');
  Check('RC : #if / #elif', SymFind('ELIF_OK') > 0, '');
  Check('RC : #include', (NInc = 2) And (IncLine[2] = '#include <windows.h>'), IStr(NInc));
  Check('RC : #pragma code_page', RcCodePage = 1252, IStr(RcCodePage));
  R := FindRes(RT_DIALOG, 200);
  Check('RC : DIALOG par symbole', (R <> Nil) And (R^.Name = 'IDD_ESSAI') And (R^.Lang = $040C), '');
  If R <> Nil Then
  Begin
    D := R^.Dlg;
    Check('RC : dialogue', (D^.N = 13) And (D^.Caption = 'Essai de dialogue') And (D^.MenuOrd = 1) And
          (D^.FontSize = 8) And ((D^.Style And DS_SETFONT) <> 0) And (D^.X = 10) And (D^.H = 120), IStr(D^.N));
    Check('RC : EDITTEXT', (D^.C[2].Cls = CL_EDIT) And (D^.C[2].Style = WW_CHILD Or WW_VISIBLE Or WW_BORDER Or
          WW_TABSTOP Or $80) And (D^.C[2].IdName = 'IDC_NOM'), Hex0x(D^.C[2].Style));
    Check('RC : NOT WS_TABSTOP', (D^.C[10].Style And WW_TABSTOP) = 0, Hex0x(D^.C[10].Style));
    Check('RC : CONTROL (classe nommee)', (D^.C[8].Cls = 0) And (D^.C[8].ClsName = 'msctls_trackbar32') And
          (D^.C[8].Text = 'Glissi'#138're'), D^.C[8].Text);
    Check('RC : ICON', (D^.C[11].TextOrd = 1) And ((D^.C[11].Style And $1F) = WSS_ICON), '');
    Check('RC : CONTROL "Edit"', (D^.C[13].Cls = CL_EDIT) And ((D^.C[13].Style And WES_MULTILINE) <> 0), '');
  End;
  R := FindRes(RT_DIALOG, 210);
  Check('RC : DIALOGEX', (R <> Nil) And R^.Dlg^.Ex And (R^.Dlg^.HelpId = 1234) And (R^.Dlg^.Weight = 700) And
        (R^.Dlg^.C[1].HelpId = 77) And (R^.Dlg^.C[1].ExStyle = $200) And (R^.Dlg^.ExStyle = $80), '');
  R := FindRes(RT_MENU, 1);
  Check('RC : MENU', (R <> Nil) And (R^.Mnu^.N = 9) And (R^.Mnu^.M[3].Flags = MF_SEP) And
        ((R^.Mnu^.M[4].Flags And MF_GRAYED) <> 0) And (R^.Mnu^.M[8].Level = 2) And (R^.Mnu^.M[6].Id = 311) And
        ((R^.Mnu^.M[9].Flags And MF_HELP) <> 0), '');
  R := FindRes(RT_MENU, 2);
  Check('RC : MENUEX', (R <> Nil) And (R^.Mnu^.N = 4) And ((R^.Mnu^.M[2].Flags And MF_CHECKED) <> 0) And
        (R^.Mnu^.M[3].Flags = MF_SEP) And ((R^.Mnu^.M[4].Flags And MF_GRAYED) <> 0), '');
  R := FindRes(RT_ACCELERATOR, 1);
  Check('RC : ACCELERATORS', (R <> Nil) And (R^.Acc^.N = 6) And (R^.Acc^.A[1].Key = 15) And
        (R^.Acc^.A[2].Key = $73) And (R^.Acc^.A[2].Flags = FVIRTKEY Or FALT) And
        (R^.Acc^.A[3].Flags = FVIRTKEY Or FCONTROL Or FNOINVERT) And (R^.Acc^.A[4].Key = 97) And
        (R^.Acc^.A[5].Key = 65), '');
  R := Nil;
  For K := 1 To NRes Do
    If (Res[K]^.Str <> Nil) And (Res[K]^.Lang = $040C) Then R := Res[K];
  Check('RC : STRINGTABLE', (R <> Nil) And (R^.Str^.N = 4) And (StrOf(R, 1) = 'Premi'#138're cha'#140'ne') And
        (StrOf(R, 2) = 'Deuxi'#138'me "cit'#130'"') And (StrOf(R, 40000) = 'Loin'#10'sur deux lignes'), StrOf(R, 2));
  R := Nil;
  For K := 1 To NRes Do
    If (Res[K]^.Str <> Nil) And (Res[K]^.Lang = $0409) Then R := Res[K];
  Check('RC : STRINGTABLE (LANGUAGE)', (R <> Nil) And (StrOf(R, 1) = 'First string'), '');
  R := FindRes(RT_VERSION, 1);
  Check('RC : VERSIONINFO', (R <> Nil) And (R^.Ver^.FV[3] = 4) And (R^.Ver^.OS = 4) And (R^.Ver^.NB = 1) And
        (R^.Ver^.B[1].Val[1] = 'Gladir') And (R^.Ver^.Tr[1] = ($40C Shl 16) Or 1252), '');
  R := FindRes(RT_RCDATA, 1);
  Check('RC : RCDATA', (R <> Nil) And (R^.RawLen = 11) And (R^.Raw^[2] = 2) And (R^.Raw^[6] = Ord('a')), '');
  R := FindRes(RT_RCDATA, 4);
  Check('RC : donn'#130'es hexad'#130'cimales', (R <> Nil) And (R^.RawLen = 4) And (R^.Raw^[2] = $43), '');
  R := FindNamed('DONNEES');
  Check('RC : type de l''utilisateur', (R <> Nil) And (R^.RType = 0) And (R^.TName = 'MONTYPE') And (R^.RawLen = 8) And
        (R^.Mem = $40), '');
  R := FindRes(RT_GROUP_ICON, 1);
  Check('RC : ICON (fichier)', (R <> Nil) And (R^.Img^.N = 2) And (R^.FileRef = 'WSTESSAI.ICO'), '');
  R := FindNamed('IDC_MAIN');
  Check('RC : CURSOR', (R <> Nil) And (R^.Img^.Kind = 3) And (R^.Img^.Im[1].HotX = 1) And (R^.Img^.Im[1].HotY = 2), '');
  R := FindRes(RT_BITMAP, 10);
  Check('RC : BITMAP', (R <> Nil) And (R^.Img^.Im[1].W = 37) And (R^.Mem = $30), '');
  R := FindRes(RT_ANICURSOR, 20);
  Check('RC : ANICURSOR', (R <> Nil) And (R^.Img^.N = 3), '');
  Check('RC : avertissements', WarnN >= 1, IStr(WarnN));
  { ecriture, relecture, ecriture : textes identiques }
  ProjRc(A);
  ProjRes(R32, True);
  DropLang($0409);
  ProjRes(R16, False);
  Ok := ParseBuf(A);
  ProjRc(B);
  Check('RC aller-retour (texte identique)', Ok And BufEq(A, B), ErrMsg + ' ' + BufDiff(A, B));
  ProjRes(X, True);
  Check('RC -> RES 32 = RC relu -> RES 32', BufEq(R32, X), BufDiff(R32, X));
  BDone(X);
  DropLang($0409);
  ProjRes(X, False);
  Check('RC -> RES 16 = RC relu -> RES 16', BufEq(R16, X), BufDiff(R16, X));
  BDone(X);
  { RES : lecture, ecriture identiques }
  Ok := LoadResBuf(R16);
  Check('RES 16 : lecture', Ok And (LastFmt = 16), ErrMsg);
  ProjRes(X, False);
  Check('RES 16 aller-retour (octets identiques)', BufEq(R16, X), BufDiff(R16, X));
  BDone(X);
  R := FindRes(RT_DIALOG, 200);
  Check('RES 16 : dialogue relu', (R <> Nil) And (R^.Dlg^.N = 13) And (R^.Dlg^.C[8].ClsName = 'msctls_trackbar32'), '');
  { RES 16 -> RC -> RES 16 }
  BDone(B);
  ProjRc(B);
  Ok := ParseBuf(B);
  ProjRes(X, False);
  Check('RES 16 -> RC -> RES 16 identiques', Ok And BufEq(R16, X), ErrMsg + ' ' + BufDiff(R16, X));
  BDone(X);
  Ok := LoadResBuf(R32);
  Check('RES 32 : lecture', Ok And (LastFmt = 32), ErrMsg);
  ProjRes(X, True);
  Check('RES 32 aller-retour (octets identiques)', BufEq(R32, X), BufDiff(R32, X));
  BDone(X);
  R := FindRes(RT_DIALOG, 210);
  Check('RES 32 : DIALOGEX relu', (R <> Nil) And R^.Dlg^.Ex And (R^.Dlg^.C[1].HelpId = 77), '');
  R := FindRes(RT_VERSION, 1);
  Check('RES 32 : VERSIONINFO relu', (R <> Nil) And (R^.Ver^.B[1].NV = 3) And (R^.Ver^.B[1].Val[2] = 'Essai'), '');
  BDone(B);
  ProjRc(B);
  Ok := ParseBuf(B);
  ProjRes(X, True);
  Check('RES 32 -> RC -> RES 32 identiques', Ok And BufEq(R32, X), ErrMsg + ' ' + BufDiff(R32, X));
  BDone(X);
  { fichiers sur le disque : .RC avec images a cote, .H }
  Ok := ParseBuf(Src);
  SymSet('IDH_AIDE', 900, 1);
  Ok := Ok And ProjSave(TestDir + 'WSTOUT.RC');
  Check('Enregistrer .RC (+ images, .H)', Ok And FileThere(TestDir + 'WSTOUT.H'), ErrMsg);
  Ok := ProjOpen(TestDir + 'WSTOUT.RC', False);
  BDone(B);
  ProjRc(B);
  Check('Ouvrir .RC enregistr'#130, Ok And (NRes = 18) And (SymFind('IDH_AIDE') > 0) And (SymSrc[SymFind('IDH_AIDE')] = 1),
        ErrMsg + ' ' + IStr(NRes) + ' ' + IStr(SymFind('IDH_AIDE')));
  ProjRes(X, True);
  Check('.RC sur disque -> RES 32 identique', BufEq(R32, X), BufDiff(R32, X));
  BDone(X);
  Res32Default := False;
  DropLang($0409);
  Ok := ProjSave(TestDir + 'WSTOUT.RES') And ProjOpen(TestDir + 'WSTOUT.RES', False);
  ProjRes(X, False);
  Check('Enregistrer / ouvrir .RES 16', Ok And BufEq(R16, X) And (ProjFmt = 2), ErrMsg);
  BDone(X);
  { export OS/2 }
  Ok := Os2Export(TestDir + 'WSTOS2.RC');
  BInit(X);
  Os2Write(X, '');
  S := '';
  For K := 0 To MinI(X.N, 4000) - 1 Do ;
  V := 0;
  For K := 0 To X.N - 12 Do
    If (X.P^[K] = Ord('D')) And (X.P^[K + 1] = Ord('L')) And (X.P^[K + 2] = Ord('G')) And (X.P^[K + 3] = Ord('T')) Then Inc(V);
  Check('Export OS/2 (DLGTEMPLATE)', Ok And (V >= 2), IStr(V));
  BDone(X);
  BDone(Src); BDone(A); BDone(B); BDone(R16); BDone(R32);
End;

{ --- fichier de ressources du Macintosh fabrique --- }

Procedure MakeMacFork(Var F : TBuf);
Var B : TBuf; K, Y : LongInt;
Begin
  MkN := 0;
  BInit(B);
  { ICN# 128 : carre noir, masque plein sauf la premiere ligne }
  For K := 0 To 127 Do
    If (K Div 4 >= 8) And (K Div 4 < 24) Then BByte(B, $FF) Else BByte(B, 0);
  For K := 0 To 127 Do
    If K < 4 Then BByte(B, 0) Else BByte(B, $FF);
  MkAdd('ICN#', 128, B);
  { icl4 128 : couleur 3 (rouge) }
  For K := 0 To 511 Do BByte(B, $33);
  MkAdd('icl4', 128, B);
  { CURS 200 }
  For K := 0 To 15 Do BEPutW(B, $8000 Shr (K Mod 16));
  For K := 0 To 15 Do BEPutW(B, $FFFF);
  BEPutW(B, 3); BEPutW(B, 4);
  MkAdd('CURS', 200, B);
  { MBAR + MENU }
  BEPutW(B, 2); BEPutW(B, 128); BEPutW(B, 129);
  MkAdd('MBAR', 128, B);
  BEPutW(B, 128); BEPutW(B, 0); BEPutW(B, 0); BEPutL(B, 0); BEPutL(B, $FFFFFFFB);
  BPStr(B, #20);
  BPStr(B, 'A propos...'); BByte(B, 0); BByte(B, 0); BByte(B, 0); BByte(B, 0);
  BPStr(B, '-'); BByte(B, 0); BByte(B, 0); BByte(B, 0); BByte(B, 0);
  BByte(B, 0);
  MkAdd('MENU', 128, B);
  BEPutW(B, 129); BEPutW(B, 0); BEPutW(B, 0); BEPutL(B, 0); BEPutL(B, $FFFFFFFF);
  BPStr(B, 'Fichier');
  BPStr(B, 'Ouvrir'#201); BByte(B, 0); BByte(B, Ord('O')); BByte(B, 0); BByte(B, 0);
  BPStr(B, 'Exporter'); BByte(B, 0); BByte(B, $1B); BByte(B, 130); BByte(B, 0);
  BPStr(B, 'Quitter'); BByte(B, 0); BByte(B, Ord('Q')); BByte(B, $12); BByte(B, 0);
  BByte(B, 0);
  MkAdd('MENU', 129, B);
  BEPutW(B, 130); BEPutW(B, 0); BEPutW(B, 0); BEPutL(B, 0); BEPutL(B, $FFFFFFFF);
  BPStr(B, 'Exporter');
  BPStr(B, 'Texte'); BByte(B, 0); BByte(B, 0); BByte(B, 0); BByte(B, 0);
  BByte(B, 0);
  MkAdd('MENU', 130, B);
  { DLOG 300 + DITL 300 }
  BEPutW(B, 40); BEPutW(B, 40); BEPutW(B, 140); BEPutW(B, 340);
  BEPutW(B, 1); BByte(B, 1); BByte(B, 0); BByte(B, 1); BByte(B, 0); BEPutL(B, 0); BEPutW(B, 300);
  BPStr(B, 'R'#142'glages');
  MkAdd('DLOG', 300, B);
  BEPutW(B, 3 - 1);
  BEPutL(B, 0); BEPutW(B, 70); BEPutW(B, 200); BEPutW(B, 90); BEPutW(B, 270); BByte(B, 4); BPStr(B, 'OK');
  BEPutL(B, 0); BEPutW(B, 70); BEPutW(B, 120); BEPutW(B, 90); BEPutW(B, 190); BByte(B, 4); BPStr(B, 'Annuler');
  BByte(B, 0);
  BEPutL(B, 0); BEPutW(B, 10); BEPutW(B, 10); BEPutW(B, 26); BEPutW(B, 290); BByte(B, 8 + 128); BPStr(B, 'Votre nom :');
  MkAdd('DITL', 300, B);
  { STR et STR# }
  BPStr(B, 'Cha'#148'ne seule');
  MkAdd('STR ', 128, B);
  BEPutW(B, 2); BPStr(B, 'Un'); BPStr(B, 'Deux');
  MkAdd('STR#', 129, B);
  { vers 1 : 2.1.3 final }
  BByte(B, $02); BByte(B, $13); BByte(B, $80); BByte(B, 0); BEPutW(B, 1);
  BPStr(B, '2.1.3'); BPStr(B, '2.1.3, '#169' Gladir');
  MkAdd('vers', 1, B);
  { PICT 8 x 4 en 8 bits empaquete }
  BEPutW(B, 0); BEPutW(B, 0); BEPutW(B, 0); BEPutW(B, 4); BEPutW(B, 8);
  BEPutW(B, $0011); BEPutW(B, $02FF);
  BEPutW(B, $0C00); For K := 1 To 24 Do BByte(B, 0);
  BEPutW(B, $001E);
  BEPutW(B, $0098);
  BEPutW(B, $8008); BEPutW(B, 0); BEPutW(B, 0); BEPutW(B, 4); BEPutW(B, 8);
  BEPutW(B, 0); BEPutW(B, 0); BEPutL(B, 0); BEPutL(B, $480000); BEPutL(B, $480000);
  BEPutW(B, 0); BEPutW(B, 8); BEPutW(B, 1); BEPutW(B, 8); BEPutL(B, 0); BEPutL(B, 0); BEPutL(B, 0);
  BEPutL(B, 0); BEPutW(B, 0); BEPutW(B, 3);
  BEPutW(B, 0); BEPutW(B, $FFFF); BEPutW(B, $FFFF); BEPutW(B, $FFFF);
  BEPutW(B, 1); BEPutW(B, $FFFF); BEPutW(B, 0); BEPutW(B, 0);
  BEPutW(B, 2); BEPutW(B, 0); BEPutW(B, $FFFF); BEPutW(B, 0);
  BEPutW(B, 3); BEPutW(B, 0); BEPutW(B, 0); BEPutW(B, 0);
  BEPutW(B, 0); BEPutW(B, 0); BEPutW(B, 4); BEPutW(B, 8);
  BEPutW(B, 0); BEPutW(B, 0); BEPutW(B, 4); BEPutW(B, 8);
  BEPutW(B, 0);
  For Y := 0 To 3 Do
  Begin
    If Y = 0 Then
    Begin
      BByte(B, 2); BByte(B, $F9); BByte(B, 1);                 { 8 fois la couleur 1 }
    End
    Else
    Begin
      BByte(B, 9); BByte(B, 7);
      For K := 0 To 7 Do BByte(B, (K + Y) And 3);
    End;
  End;
  If (B.N And 1) <> 0 Then BByte(B, 0);
  BEPutW(B, $00FF);
  MkAdd('PICT', 400, B);
  { type inconnu }
  BText(B, 'son');
  MkAdd('snd ', 500, B);
  BDone(B);
  BInit(F);
  MkFork(F);
End;

Function MacCount(Const T : String) : LongInt;
Var K, N : LongInt;
Begin
  N := 0;
  For K := 1 To NRes Do
    If TypeKw(Res[K]) = T Then Inc(N);
  MacCount := N;
End;

Procedure TestMac;
Var F, W, X : TBuf; Ok : Boolean; R : PRes; M : PMenu; K : LongInt;
Begin
  MakeMacFork(F);
  ProjClear;
  WarnN := 0;
  Ok := MacLoad(F.P, F.N);
  Check('Mac : lecture de la branche de ressources', Ok, ErrMsg);
  Check('Mac : ressources converties', (MacCount('ICON') = 1) And (MacCount('CURSOR') = 1) And (MacCount('MENU') = 1) And
        (MacCount('DIALOG') = 1) And (MacCount('BITMAP') = 1) And (MacCount('VERSIONINFO') = 1) And (MacSkipped = 1),
        IStr(NRes) + ' ' + IStr(MacSkipped));
  R := FindRes(RT_GROUP_ICON, 128);
  Check('Mac : ICN# + icl4', (R <> Nil) And (R^.Img^.N = 2) And (ImgGet(R^.Img^.Im[1], 0, 10) = 0) And
        (ImgGet(R^.Img^.Im[1], 0, 30) = 1) And (ImgMsk(R^.Img^.Im[1], 5, 0) = 1) And (R^.Img^.Im[2].Bpp = 4) And
        (R^.Img^.Im[2].Pal[ImgGet(R^.Img^.Im[2], 5, 5)] = Mac16[3]), '');
  R := FindRes(RT_GROUP_CURSOR, 200);
  Check('Mac : CURS', (R <> Nil) And (R^.Img^.Im[1].HotX = 4) And (R^.Img^.Im[1].HotY = 3) And
        (ImgGet(R^.Img^.Im[1], 0, 0) = 0) And (ImgGet(R^.Img^.Im[1], 1, 0) = 1) And (ImgMsk(R^.Img^.Im[1], 20, 20) = 1), '');
  R := FindRes(RT_MENU, 128);
  If R <> Nil Then M := R^.Mnu Else M := Nil;
  Check('Mac : MBAR + MENU (hi'#130'rarchique)', (M <> Nil) And (M^.N = 8) And (M^.M[1].Text = 'Pomme') And
        (M^.M[3].Flags = MF_SEP) And (M^.M[5].Text = 'Ouvrir...'#9'Ctrl+O') And (M^.M[7].Level = 2) And
        ((M^.M[8].Flags And MF_CHECKED) <> 0) And ((M^.M[2].Flags And MF_GRAYED) = 0), '');
  R := FindRes(RT_DIALOG, 300);
  Check('Mac : DLOG + DITL', (R <> Nil) And (R^.Dlg^.N = 3) And (R^.Dlg^.Caption = 'R'#130'glages') And
        (R^.Dlg^.W = 200) And ((R^.Dlg^.C[1].Style And $F) = BS_DEFPUSHBUTTON) And (R^.Dlg^.C[3].Text = 'Votre nom :') And
        (R^.Dlg^.C[2].X = 80), '');
  R := Nil;
  For K := 1 To NRes Do
    If Res[K]^.Str <> Nil Then R := Res[K];
  Check('Mac : STR et STR#', (R <> Nil) And (StrOf(R, 128) = 'Cha'#140'ne seule') And (StrOf(R, 12902) = 'Deux'), '');
  R := FindRes(RT_VERSION, 1);
  Check('Mac : vers', (R <> Nil) And (R^.Ver^.FV[0] = 2) And (R^.Ver^.FV[1] = 1) And (R^.Ver^.FV[2] = 3) And
        (R^.Ver^.B[1].Lang = '040C04E4'), '');
  R := FindRes(RT_BITMAP, 400);
  Check('Mac : PICT', (R <> Nil) And (R^.Img^.Im[1].W = 8) And (R^.Img^.Im[1].H = 4) And
        (ImgGet(R^.Img^.Im[1], 7, 0) = 1) And (ImgGet(R^.Img^.Im[1], 2, 1) = 3) And (R^.Img^.Im[1].Pal[2] = $00FF00), '');
  R := FindRes(0, 500);
  Check('Mac : type inconnu gard'#130, (R <> Nil) And (R^.TName = 'MAC_SND_') And (R^.RawLen = 3), '');
  { le projet Mac s'ecrit en RC et se relit a l'identique }
  ProjRes(X, True);
  ProjRc(W);
  Ok := ParseBuf(W);
  ProjRes(W, True);
  Check('Mac -> RC -> RES identique', Ok And BufEq(X, W), ErrMsg + ' ' + BufDiff(X, W));
  BDone(W); BDone(X);
  { AppleDouble }
  BInit(W);
  BEPutL(W, $00051607); BEPutL(W, $00020000);
  For K := 1 To 16 Do BByte(W, 0);
  BEPutW(W, 1); BEPutL(W, 2); BEPutL(W, 38); BEPutL(W, F.N);
  BBytes(W, F.P, F.N);
  ProjClear;
  Ok := MacLoad(W.P, W.N);
  Check('Mac : AppleDouble', Ok And (MacFork = 38) And (FindRes(RT_DIALOG, 300) <> Nil), '');
  BDone(W);
  { MacBinary }
  BInit(W);
  BByte(W, 0); BByte(W, 5); BText(W, 'Essai');
  While W.N < 83 Do BByte(W, 0);
  BEPutL(W, 0); BEPutL(W, F.N);
  While W.N < 128 Do BByte(W, 0);
  BBytes(W, F.P, F.N);
  ProjClear;
  Ok := MacLoad(W.P, W.N);
  Check('Mac : MacBinary', Ok And (MacFork = 128) And (FindRes(RT_MENU, 128) <> Nil), '');
  Dummy := Ord(SaveBuf(TestDir + 'WSTMAC.BIN', W));
  Ok := ProjOpen(TestDir + 'WSTMAC.BIN', False);
  Check('Ouvrir un fichier Mac (selon le contenu)', Ok And (ProjFmt = 6), ErrMsg);
  BDone(W);
  BDone(F);
End;

{ --- fichier GEM fabrique (gros-boutiste, comme sur l'Atari ST) --- }

Var
  GmS : Array[1..40] Of LongInt;

Procedure GmPutW(Var B : TBuf; O, V : LongInt);
Begin
  B.P^[O] := (V Shr 8) And 255; B.P^[O + 1] := V And 255;
End;

Procedure GmObj(Var B : TBuf; Nx, Hd, Tl, Ty, Fl, St, Sp, X, Y, W, H : LongInt);
Begin
  BEPutW(B, Nx And $FFFF); BEPutW(B, Hd And $FFFF); BEPutW(B, Tl And $FFFF); BEPutW(B, Ty); BEPutW(B, Fl);
  BEPutW(B, St); BEPutL(B, Sp); BEPutW(B, X); BEPutW(B, Y); BEPutW(B, W); BEPutW(B, H);
End;

Const
  { icone GEM 16 x 16 de l'exemple : une disquette (etiquette en bas,
    volet en haut) }
  GemDisk : Array[0..15] Of Word = ($FFFC, $9FE6, $9FE6, $9FE6, $9FE6, $8006, $8002, $8002, $BFFA, $A00A,
    $AFEA, $A00A, $AFEA, $A00A, $BFFA, $FFFE);

Procedure MakeRsc(Var B : TBuf);
Const Txt : Array[1..17] Of String[24] = ('Nom :', '@', 'Nom : ________', 'XXXXXXXX', 'Option 1', 'Option 2',
  'OK', 'Annuler', ' Bureau ', ' Fichier ', '  A propos...', '  Desk Accessory 1 ', '  Ouvrir...    ^O',
  '--------------', '  Quitter      ^Q', 'Fichier introuvable', 'Disque plein');
Var K, Ted, Ib, Bb, Img, Obj, T0, T1, Ti, Fs, Fi : LongInt;
Begin
  BInit(B);
  For K := 1 To 36 Do BByte(B, 0);
  For K := 1 To 17 Do
  Begin
    GmS[K] := B.N;
    BText(B, Txt[K]); BByte(B, 0);
  End;
  If (B.N And 1) <> 0 Then BByte(B, 0);
  { image 16 x 4 et icone 16 x 16 }
  Img := B.N;
  For K := 0 To 3 Do BEPutW(B, $F0F0);
  For K := 0 To 15 Do BEPutW(B, $FFFF);    { masque }
  For K := 0 To 15 Do BEPutW(B, GemDisk[K]);    { donnees : une disquette }
  Ted := B.N;
  BEPutL(B, GmS[2]); BEPutL(B, GmS[3]); BEPutL(B, GmS[4]);
  BEPutW(B, 3); BEPutW(B, 6); BEPutW(B, 0); BEPutW(B, $1180); BEPutW(B, 0); BEPutW(B, 0); BEPutW(B, 9); BEPutW(B, 15);
  Ib := B.N;
  BEPutL(B, Img + 8); BEPutL(B, Img + 40); BEPutL(B, GmS[1]);
  BEPutW(B, $1000); BEPutW(B, 0); BEPutW(B, 0); BEPutW(B, 0); BEPutW(B, 0); BEPutW(B, 16); BEPutW(B, 16);
  BEPutW(B, 0); BEPutW(B, 16); BEPutW(B, 16); BEPutW(B, 8);
  Bb := B.N;
  BEPutL(B, Img); BEPutW(B, 2); BEPutW(B, 4); BEPutW(B, 0); BEPutW(B, 0); BEPutW(B, 2);
  { arbre 0 : dialogue }
  Obj := B.N;
  T0 := 0;
  GmObj(B, -1, 1, 8, G_BOX, 0, $10, $00021100, 0, 0, 30, 11);
  GmObj(B, 2, -1, -1, G_STRING, 0, 0, GmS[1], 2, 1, 10, 1);
  GmObj(B, 3, -1, -1, G_FTEXT, GF_EDITABLE, 0, Ted, 2, 3, 14, 1);
  GmObj(B, 4, -1, -1, G_BUTTON, GF_SELECTABLE Or GF_RBUTTON, GS_SELECTED, GmS[5], 2, 5, 10, 1);
  GmObj(B, 5, -1, -1, G_BUTTON, GF_SELECTABLE Or GF_RBUTTON, 0, GmS[6], 14, 5, 10, 1);
  GmObj(B, 6, -1, -1, G_BUTTON, GF_SELECTABLE Or GF_DEFAULT Or GF_EXIT, 0, GmS[7], 4, 9, 8, 1);
  GmObj(B, 7, -1, -1, G_BUTTON, GF_SELECTABLE Or GF_EXIT, 0, GmS[8], 16, 9, 10, 1);
  GmObj(B, 8, -1, -1, G_ICON, 0, 0, Ib, 26, 1, 2, 1);
  GmObj(B, 0, -1, -1, G_IMAGE, GF_LASTOB, 0, Bb, 20, $407, 2, $400);
  { arbre 1 : menu }
  T1 := B.N;
  GmObj(B, -1, 1, 5, G_IBOX, 0, 0, 0, 0, 0, 80, 25);
  GmObj(B, 5, 2, 2, G_BOX, 0, 0, $1100, 0, 0, 80, $201);
  GmObj(B, 1, 3, 4, G_IBOX, 0, 0, 0, 2, 0, 20, $301);
  GmObj(B, 4, -1, -1, G_TITLE, 0, 0, GmS[9], 0, 0, 8, $301);
  GmObj(B, 2, -1, -1, G_TITLE, 0, 0, GmS[10], 8, 0, 9, $301);
  GmObj(B, 0, 6, 9, G_IBOX, 0, 0, 0, 0, $301, 80, 19);
  GmObj(B, 9, 7, 8, G_BOX, 0, 0, $FF1100, 2, 0, 20, 2);
  GmObj(B, 8, -1, -1, G_STRING, 0, 0, GmS[11], 0, 0, 20, 1);
  GmObj(B, 6, -1, -1, G_STRING, 0, 0, GmS[12], 0, 1, 20, 1);
  GmObj(B, 5, 10, 12, G_BOX, 0, 0, $FF1100, 10, 0, 18, 3);
  GmObj(B, 11, -1, -1, G_STRING, 0, 0, GmS[13], 0, 0, 18, 1);
  GmObj(B, 12, -1, -1, G_STRING, 0, GS_DISABLED, GmS[14], 0, 1, 18, 1);
  GmObj(B, 9, -1, -1, G_STRING, GF_LASTOB, 0, GmS[15], 0, 2, 18, 1);
  Ti := B.N;
  BEPutL(B, Obj); BEPutL(B, T1);
  Fs := B.N;
  BEPutL(B, GmS[16]); BEPutL(B, GmS[17]);
  Fi := B.N;
  BEPutL(B, Bb);
  GmPutW(B, 0, 0); GmPutW(B, 2, Obj); GmPutW(B, 4, Ted); GmPutW(B, 6, Ib); GmPutW(B, 8, Bb);
  GmPutW(B, 10, Fs); GmPutW(B, 12, GmS[1]); GmPutW(B, 14, Img); GmPutW(B, 16, Fi); GmPutW(B, 18, Ti);
  GmPutW(B, 20, 22); GmPutW(B, 22, 2); GmPutW(B, 24, 1); GmPutW(B, 26, 1); GmPutW(B, 28, 1); GmPutW(B, 30, 2);
  GmPutW(B, 32, 1); GmPutW(B, 34, B.N);
  If T0 = 0 Then ;
End;

Procedure TestGem;
Var F, X, W : TBuf; Ok : Boolean; R : PRes; D : PDialog; M : PMenu; K : LongInt;
Begin
  MakeRsc(F);
  ProjClear;
  Ok := GemLoad(F.P, F.N);
  Check('GEM : lecture du .RSC', Ok, ErrMsg);
  R := FindNamed('ARBRE0');
  If R <> Nil Then D := R^.Dlg Else D := Nil;
  Check('GEM : arbre -> dialogue', (D <> Nil) And (D^.W = 120) And (D^.H = 88) And (D^.N = 10), IStr(D^.N));
  If D <> Nil Then
  Begin
    Check('GEM : G_STRING', (D^.C[1].Cls = CL_STATIC) And (D^.C[1].Text = 'Nom :') And (D^.C[1].X = 8) And (D^.C[1].Y = 8), '');
    Check('GEM : G_FTEXT -> '#130'tiquette + EDITTEXT', (D^.C[2].Text = 'Nom :') And (D^.C[3].Cls = CL_EDIT) And
          (D^.C[3].Id = 2) And (D^.C[3].X = 8 + 24), IStr(D^.C[3].X));
    Check('GEM : RBUTTON', (D^.C[4].Style And $F) = BS_AUTORADIOBUTTON, '');
    Check('GEM : bouton par d'#130'faut', ((D^.C[6].Style And $F) = BS_DEFPUSHBUTTON) And (D^.C[6].Id = 5), '');
    Check('GEM : G_ICON', (D^.C[8].Text = 'ICONE1') And ((D^.C[8].Style And $1F) = WSS_ICON) And (D^.C[9].Text = 'Nom :'), '');
    Check('GEM : G_IMAGE (coordonn'#130'es en points)', (D^.C[10].Text = 'IMAGE2') And (D^.C[10].Y = 58), IStr(D^.C[10].Y));
  End;
  R := FindNamed('MENU1');
  If R <> Nil Then M := R^.Mnu Else M := Nil;
  Check('GEM : arbre de menu', (M <> Nil) And (M^.N = 6) And (M^.M[1].Text = 'Bureau') And (M^.M[2].Text = 'A propos...') And
        (M^.M[4].Text = 'Ouvrir...'#9'Ctrl+O') And (M^.M[5].Flags = MF_SEP) And (M^.M[4].Id = 2010), '');
  R := Nil;
  For K := 1 To NRes Do
    If Res[K]^.Str <> Nil Then R := Res[K];
  Check('GEM : cha'#140'nes libres', (R <> Nil) And (StrOf(R, 1) = 'Disque plein'), '');
  R := FindNamed('ICONE1');
  Check('GEM : ICONBLK', (R <> Nil) And (ImgGet(R^.Img^.Im[1], 0, 0) = 0) And (ImgGet(R^.Img^.Im[1], 5, 5) = 1) And
        (ImgMsk(R^.Img^.Im[1], 5, 5) = 0), '');
  R := FindNamed('IMAGE3');
  Check('GEM : image libre', (R <> Nil) And (R^.Img^.Im[1].W = 16) And (ImgGet(R^.Img^.Im[1], 0, 0) = 1) And
        (ImgGet(R^.Img^.Im[1], 5, 0) = 0) And (R^.Img^.Im[1].Pal[1] = $FF0000), '');
  ProjRes(X, False);
  ProjRc(W);
  Ok := ParseBuf(W);
  ProjRes(W, False);
  Check('GEM -> RC -> RES identique', Ok And BufEq(X, W), ErrMsg + ' ' + BufDiff(X, W));
  BDone(X); BDone(W);
  Dummy := Ord(SaveBuf(TestDir + 'WSTGEM.RSC', F));
  Ok := ProjOpen(TestDir + 'WSTGEM.RSC', False);
  Check('Ouvrir un .RSC', Ok And (ProjFmt = 5), ErrMsg);
  BDone(F);
End;

{ --- modifications simulees --- }

Procedure TestEdits;
Var R, C : PRes; D : PDialog; N, K, S1, S2 : LongInt; B1, B2 : TBuf; Ok : Boolean;
Begin
  ProjTemplate;
  Check('Projet mod'#138'le', NRes = 6, IStr(NRes));
  N := ProjVerify;
  Check('V'#130'rification du mod'#138'le : aucun d'#130'faut', N = 0, IStr(N) + ' ' + VerMsg[1]);
  R := FindRes(RT_DIALOG, 100);
  ProjRc(B1);
  { annuler : copie profonde }
  C := ResClone(R);
  D := R^.Dlg;
  Inc(D^.N);
  CtlSet(D^.C[D^.N], CL_BUTTON, 'Aide', 9, 120, 48, 50, 14, WW_CHILD Or WW_VISIBLE Or WW_TABSTOP);
  D^.C[1].X := D^.C[1].X + 4;
  D^.C[4].Text := 'Fermer';
  Check('Dialogue : ajout de contr'#147'le', (D^.N = 5) And (C^.Dlg^.N = 4) And (C^.Dlg^.C[4].Text = 'OK'), '');
  K := 1;
  While (K <= NRes) And (Res[K] <> R) Do Inc(K);
  ResFree(Res[K]);
  Res[K] := C;
  ProjRc(B2);
  Check('Annuler (ResClone)', BufEq(B1, B2), BufDiff(B1, B2));
  BDone(B2);
  { menu : insertion et suppression }
  R := FindRes(RT_MENU, 1);
  N := R^.Mnu^.N;
  For K := R^.Mnu^.N DownTo 2 Do R^.Mnu^.M[K + 1] := R^.Mnu^.M[K];
  Inc(R^.Mnu^.N);
  MItemSet(R^.Mnu^.M[2], 1, 0, 110, '&Nouveau projet');
  Check('Menu : insertion', (R^.Mnu^.N = N + 1) And (R^.Mnu^.M[3].Level = 1), '');
  Inc(R^.Mnu^.N);
  R^.Mnu^.M[R^.Mnu^.N] := R^.Mnu^.M[2];
  N := ProjVerify;
  Check('V'#130'rification : commande en double', (N >= 1) And (Pos('en double', VerMsg[1]) > 0), IStr(N));
  Dec(R^.Mnu^.N);
  { chaines }
  R := Nil;
  For K := 1 To NRes Do
    If Res[K]^.Str <> Nil Then R := Res[K];
  Dummy := Ord(StrAdd(R^.Str, 3, '', 'Trois'));
  StrDelete(R^.Str, 1);
  Check('Cha'#140'nes : ajout / suppression', (R^.Str^.N = 2) And (StrOf(R, 3) = 'Trois') And (StrOf(R, 1) = '?'), '');
  { dessin d'icone }
  R := FindRes(RT_GROUP_ICON, 1);
  S1 := ImgSum(R^.Img^.Im[1]);
  ImgFill(R^.Img^.Im[1], 15, 10, 13, 0);
  S2 := ImgSum(R^.Img^.Im[1]);
  Check('Ic'#147'ne : remplissage', (S1 <> S2) And (ImgGet(R^.Img^.Im[1], 15, 10) = 13), '');
  { defauts detectes }
  R := FindRes(RT_DIALOG, 100);
  R^.Dlg^.C[2].X := 300;
  R^.Dlg^.MenuOrd := 77;
  N := ProjVerify;
  Check('V'#130'rification : hors du dialogue, menu absent', N = 2, IStr(N) + ' ' + VerMsg[1]);
  { nouvelles ressources de tous les types }
  N := NRes;
  Dummy := ResAdd(ResCreate(RT_BITMAP, ''));
  Dummy := ResAdd(ResCreate(RT_GROUP_CURSOR, ''));
  Dummy := ResAdd(ResCreate(RT_ANICURSOR, ''));
  Dummy := ResAdd(ResCreate(RT_RCDATA, ''));
  Dummy := ResAdd(ResCreate(0, 'MONTYPE'));
  Check('Nouvelles ressources', NRes = N + 5, IStr(NRes));
  ProjRes(B2, True);
  Ok := LoadResBuf(B2);
  Check('Projet modifi'#130' -> RES 32 -> relu', Ok And (NRes = N + 5), IStr(NRes) + ' ' + ErrMsg);
  BDone(B1); BDone(B2);
  { fichier INI }
  MruFile[1] := ''; MruAdd('C:\A.RC'); MruAdd('C:\B.RES'); MruAdd('C:\A.RC');
  OptGridStep := 4; OptGrid := True;
  IniSave(TestDir + 'WSTESSAI.INI');
  MruFile[1] := ''; MruFile[2] := ''; OptGridStep := 0; OptGrid := False;
  IniLoad(TestDir + 'WSTESSAI.INI');
  Check('WORKSHOP.INI : fichiers r'#130'cents et options', (MruFile[1] = 'C:\A.RC') And (MruFile[2] = 'C:\B.RES') And
        (OptGridStep = 4) And OptGrid, MruFile[1]);
End;

Procedure RunTests;
Begin
  TNum := 0; TOk := 0;
  Log('WORKSHOP /TEST : debut');
  TestImages;
  TestRc;
  TestMac;
  TestGem;
  TestEdits;
  ProjClear;
  Log('WORKSHOP /TEST : ' + IStr(TOk) + ' reussis, ' + IStr(TNum - TOk) + ' echoues');
  Log('WORKSHOP /TEST : fin');
End;


{ ==================================================================== }
{ Fichiers d'exemple (IMAGE/WORKSHOP, copies dans C:\WORKSHOP)          }
{ ==================================================================== }

Function Rgb(R, G, B : LongInt) : LongInt;
Begin
  Rgb := (R Shl 16) Or (G Shl 8) Or B;
End;

{ icone de l'atelier : une page et un marteau }
Procedure DrawAtelier(Var I : TImage; S : LongInt);
Var K, C : LongInt;
Begin
  { page }
  C := PalNear(I, $FFFFFF);
  ImgRect(I, S * 3 Div 32, S * 2 Div 32, S * 22 Div 32, S * 29 Div 32, C, 0, True);
  ImgRect(I, S * 3 Div 32, S * 2 Div 32, S * 22 Div 32, S * 29 Div 32, PalNear(I, 0), 0, False);
  ImgRect(I, S * 3 Div 32 + 1, S * 2 Div 32 + 1, S * 22 Div 32 - 1, S * 6 Div 32, PalNear(I, $000080), 0, True);
  For K := 0 To 4 Do
    If S >= 32 Then
      ImgLine(I, 6, 11 + K * 3, 18 - (K Mod 2) * 5, 11 + K * 3, PalNear(I, $808080), 0);
  { marteau }
  C := PalNear(I, $808000);
  ImgLine(I, S * 12 Div 32, S * 29 Div 32, S * 25 Div 32, S * 14 Div 32, C, 0);
  ImgLine(I, S * 13 Div 32, S * 29 Div 32, S * 26 Div 32, S * 14 Div 32, C, 0);
  If S >= 32 Then ImgLine(I, 12, 30, 25, 15, C, 0);
  C := PalNear(I, $C0C0C0);
  ImgRect(I, S * 21 Div 32, S * 8 Div 32, S * 30 Div 32, S * 13 Div 32, C, 0, True);
  ImgRect(I, S * 21 Div 32, S * 8 Div 32, S * 30 Div 32, S * 13 Div 32, PalNear(I, 0), 0, False);
  ImgRect(I, S * 24 Div 32, S * 13 Div 32, S * 26 Div 32, S * 15 Div 32, PalNear(I, $FF0000), 0, True);
End;

Procedure MakeExamples;
Var R : PRes; G : PImgGrp; B : TBuf; K, J : LongInt; I : ^TImage;
Begin
  ProjClear;
  SymReset;
  { en-tete des identificateurs }
  BInit(TB);
  TL_('/* Identificateurs du projet d''exemple CARNET */');
  TL_('#define IDI_ATELIER 1');
  TL_('#define IDC_CRAYON 2');
  TL_('#define IDC_ATTENTE 3');
  TL_('#define IDB_MAISON 4');
  TL_('#define IDM_PRINCIPAL 10');
  TL_('#define IDA_PRINCIPAL 11');
  TL_('#define IDD_APROPOS 20');
  TL_('#define IDD_OPTIONS 21');
  TL_('#define IDM_NOUVEAU 101');
  TL_('#define IDM_OUVRIR 102');
  TL_('#define IDM_ENREGISTRER 103');
  TL_('#define IDM_QUITTER 104');
  TL_('#define IDM_COUPER 111');
  TL_('#define IDM_COPIER 112');
  TL_('#define IDM_COLLER 113');
  TL_('#define IDM_POLICE 121');
  TL_('#define IDM_ETAT 122');
  TL_('#define IDM_OPTIONS 123');
  TL_('#define IDM_SOMMAIRE 131');
  TL_('#define IDM_APROPOS 132');
  TL_('#define IDC_NOM 201');
  TL_('#define IDC_PETIT 202');
  TL_('#define IDC_MOYEN 203');
  TL_('#define IDC_GRAND 204');
  TL_('#define IDC_SAUVER 205');
  TL_('#define IDC_SON 206');
  TL_('#define IDC_LISTE 207');
  TL_('#define IDC_POLICE 208');
  TL_('#define IDC_VOLUME 209');
  TL_('#define IDS_TITRE 1');
  TL_('#define IDS_PRET 2');
  TL_('#define IDS_ENREG 3');
  TL_('#define IDS_ERREUR 4');
  TL_('#define IDR_DONNEES 300');
  Dummy := Ord(SaveBuf(TestDir + 'CARNET.H', TB));
  BDone(TB);
  BInit(TB);
  TL_('// CARNET.RC : projet d''exemple de l''Atelier de ressources OS2-Zero');
  TL_('#include "CARNET.H"');
  TL_('LANGUAGE LANG_FRENCH, SUBLANG_FRENCH_CANADIAN');
  TL_('');
  TL_('IDM_PRINCIPAL MENU');
  TL_('BEGIN');
  TL_('  POPUP "&Fichier"');
  TL_('  BEGIN');
  TL_('    MENUITEM "&Nouveau\tCtrl+N", IDM_NOUVEAU');
  TL_('    MENUITEM "&Ouvrir...\tCtrl+O", IDM_OUVRIR');
  TL_('    MENUITEM "&Enregistrer\tCtrl+S", IDM_ENREGISTRER');
  TL_('    MENUITEM SEPARATOR');
  TL_('    MENUITEM "&Quitter", IDM_QUITTER');
  TL_('  END');
  TL_('  POPUP "&Edition"');
  TL_('  BEGIN');
  TL_('    MENUITEM "Co&uper\tCtrl+X", IDM_COUPER');
  TL_('    MENUITEM "&Copier\tCtrl+C", IDM_COPIER');
  TL_('    MENUITEM "C&oller\tCtrl+V", IDM_COLLER, GRAYED');
  TL_('  END');
  TL_('  POPUP "&Options"');
  TL_('  BEGIN');
  TL_('    MENUITEM "&Police...", IDM_POLICE');
  TL_('    MENUITEM "&Barre d'''#130'tat", IDM_ETAT, CHECKED');
  TL_('    MENUITEM SEPARATOR');
  TL_('    MENUITEM "Pr'#130'&f'#130'rences...", IDM_OPTIONS');
  TL_('  END');
  TL_('  POPUP "&Aide"');
  TL_('  BEGIN');
  TL_('    MENUITEM "&Sommaire\tF1", IDM_SOMMAIRE');
  TL_('    MENUITEM "&A propos de Carnet...", IDM_APROPOS');
  TL_('  END');
  TL_('END');
  TL_('');
  TL_('IDA_PRINCIPAL ACCELERATORS');
  TL_('BEGIN');
  TL_('  "N", IDM_NOUVEAU, VIRTKEY, CONTROL');
  TL_('  "O", IDM_OUVRIR, VIRTKEY, CONTROL');
  TL_('  "S", IDM_ENREGISTRER, VIRTKEY, CONTROL');
  TL_('  "X", IDM_COUPER, VIRTKEY, CONTROL');
  TL_('  "C", IDM_COPIER, VIRTKEY, CONTROL');
  TL_('  "V", IDM_COLLER, VIRTKEY, CONTROL');
  TL_('  VK_F1, IDM_SOMMAIRE, VIRTKEY');
  TL_('END');
  TL_('');
  TL_('IDD_APROPOS DIALOG 20, 20, 180, 84');
  TL_('STYLE DS_MODALFRAME | WS_POPUP | WS_CAPTION | WS_SYSMENU');
  TL_('CAPTION "A propos de Carnet"');
  TL_('FONT 8, "Helv"');
  TL_('BEGIN');
  TL_('  ICON IDI_ATELIER, -1, 10, 10, 0, 0');
  TL_('  LTEXT "Carnet 1.0", -1, 44, 10, 120, 8');
  TL_('  LTEXT "Exemple de l''Atelier de ressources OS2-Zero.", -1, 44, 22, 128, 18');
  TL_('  CTEXT "(C) 2026", -1, 44, 44, 120, 8');
  TL_('  DEFPUSHBUTTON "OK", IDOK, 65, 62, 50, 14');
  TL_('END');
  TL_('');
  TL_('IDD_OPTIONS DIALOG 30, 30, 200, 150');
  TL_('STYLE DS_MODALFRAME | WS_POPUP | WS_CAPTION | WS_SYSMENU');
  TL_('CAPTION "Pr'#130'f'#130'rences"');
  TL_('FONT 8, "Helv"');
  TL_('BEGIN');
  TL_('  LTEXT "&Nom de l''auteur :", -1, 8, 10, 70, 8');
  TL_('  EDITTEXT IDC_NOM, 80, 8, 112, 12, ES_AUTOHSCROLL');
  TL_('  GROUPBOX "Taille du texte", -1, 8, 26, 92, 52');
  TL_('  AUTORADIOBUTTON "&Petit", IDC_PETIT, 16, 38, 76, 10, WS_GROUP | WS_TABSTOP');
  TL_('  AUTORADIOBUTTON "&Moyen", IDC_MOYEN, 16, 50, 76, 10');
  TL_('  AUTORADIOBUTTON "&Grand", IDC_GRAND, 16, 62, 76, 10');
  TL_('  AUTOCHECKBOX "&Sauvegarde auto", IDC_SAUVER, 108, 30, 84, 10, WS_TABSTOP');
  TL_('  AUTOCHECKBOX "Signal so&nore", IDC_SON, 108, 44, 84, 10, WS_TABSTOP');
  TL_('  LTEXT "&Police :", -1, 108, 60, 40, 8');
  TL_('  COMBOBOX IDC_POLICE, 108, 70, 84, 60, CBS_DROPDOWNLIST | WS_VSCROLL | WS_TABSTOP');
  TL_('  LTEXT "&Fichiers r'#130'cents :", -1, 8, 84, 92, 8');
  TL_('  LISTBOX IDC_LISTE, 8, 94, 92, 40, LBS_NOTIFY | WS_VSCROLL | WS_BORDER | WS_TABSTOP');
  TL_('  LTEXT "&Volume :", -1, 108, 94, 40, 8');
  TL_('  SCROLLBAR IDC_VOLUME, 108, 104, 84, 10');
  TL_('  DEFPUSHBUTTON "OK", IDOK, 88, 130, 50, 14');
  TL_('  PUSHBUTTON "Annuler", IDCANCEL, 142, 130, 50, 14');
  TL_('END');
  TL_('');
  TL_('STRINGTABLE');
  TL_('BEGIN');
  TL_('  IDS_TITRE, "Carnet"');
  TL_('  IDS_PRET, "Pr'#136't"');
  TL_('  IDS_ENREG, "Le carnet a '#130't'#130' enregistr'#130'."');
  TL_('  IDS_ERREUR, "Impossible d''ouvrir le fichier :\n%s"');
  TL_('END');
  TL_('');
  TL_('1 VERSIONINFO');
  TL_('FILEVERSION 1, 0, 0, 1');
  TL_('PRODUCTVERSION 1, 0, 0, 1');
  TL_('FILEFLAGSMASK 0x3F');
  TL_('FILEFLAGS 0x0');
  TL_('FILEOS VOS__WINDOWS32');
  TL_('FILETYPE VFT_APP');
  TL_('FILESUBTYPE 0x0');
  TL_('BEGIN');
  TL_('  BLOCK "StringFileInfo"');
  TL_('  BEGIN');
  TL_('    BLOCK "0C0C04E4"');
  TL_('    BEGIN');
  TL_('      VALUE "CompanyName", "Gladir.com"');
  TL_('      VALUE "FileDescription", "Carnet de notes"');
  TL_('      VALUE "FileVersion", "1.0.0.1"');
  TL_('      VALUE "InternalName", "CARNET"');
  TL_('      VALUE "LegalCopyright", "(C) 2026"');
  TL_('      VALUE "OriginalFilename", "CARNET.EXE"');
  TL_('      VALUE "ProductName", "Carnet"');
  TL_('      VALUE "ProductVersion", "1.0"');
  TL_('    END');
  TL_('  END');
  TL_('  BLOCK "VarFileInfo"');
  TL_('  BEGIN');
  TL_('    VALUE "Translation", 0x0C0C, 1252');
  TL_('  END');
  TL_('END');
  TL_('');
  TL_('IDR_DONNEES RCDATA');
  TL_('BEGIN');
  TL_('  1, 2, 3, 0x1234L, "Carnet\0"');
  TL_('END');
  TL_('');
  TL_('AIDE TEXTE');
  TL_('BEGIN');
  TL_('  "Carnet : tapez vos notes, puis Fichier -> Enregistrer.\0"');
  TL_('END');
  RcDir := TestDir;
  RcCodePage := 850;
  If Not RcParse(TB.P, TB.N) Then
  Begin
    Log('EXEMPLES : erreur ' + ErrMsg + ' ligne ' + IStr(ErrLine));
    BDone(TB);
    Exit;
  End;
  BDone(TB);
  RcCodePage := 1252;
  { icone : 32 x 32 et 16 x 16 en 16 couleurs }
  R := ResNew(RT_GROUP_ICON); G := GrpNew(2); R^.Img := G; G^.N := 2;
  R^.Id := 1; R^.Name := 'IDI_ATELIER'; R^.Lang := $0C0C; R^.FileRef := 'ATELIER.ICO';
  For K := 1 To 2 Do
  Begin
    G^.Im[K].Bpp := 4; ImgDefPal(G^.Im[K]);
    J := 32 Div K;
    Dummy := Ord(ImgAlloc(G^.Im[K], J, J, 4, 0, 1));
    DrawAtelier(G^.Im[K], J);
  End;
  Dummy := ResAdd(R);
  { curseur crayon }
  R := ResNew(RT_GROUP_CURSOR); G := GrpNew(3); R^.Img := G; G^.N := 1;
  R^.Id := 2; R^.Name := 'IDC_CRAYON'; R^.Lang := $0C0C; R^.FileRef := 'CRAYON.CUR';
  I := @G^.Im[1];
  I^.Bpp := 1; ImgDefPal(I^);
  Dummy := Ord(ImgAlloc(I^, 32, 32, 1, 0, 1));
  For K := 0 To 15 Do
  Begin
    ImgLine(I^, 2 + K, 2 + K + 3, 2 + K + 3, 2 + K, 1, 0);
    ImgPut(I^, 2 + K, 2 + K + 4, 0, 0); ImgPut(I^, 2 + K + 4, 2 + K, 0, 0);
  End;
  ImgLine(I^, 0, 0, 3, 1, 0, 0); ImgLine(I^, 0, 0, 1, 3, 0, 0);
  ImgLine(I^, 18, 22, 22, 18, 0, 0);
  I^.HotX := 0; I^.HotY := 0;
  Dummy := ResAdd(R);
  { curseur anime : un sablier qui tourne }
  R := ResNew(RT_ANICURSOR); G := GrpNew(4); R^.Img := G; G^.N := 4; G^.Rate := 15;
  R^.Id := 3; R^.Name := 'IDC_ATTENTE'; R^.Lang := $0C0C; R^.FileRef := 'ATTENTE.ANI';
  For K := 1 To 4 Do
  Begin
    I := @G^.Im[K];
    I^.Bpp := 4; ImgDefPal(I^);
    Dummy := Ord(ImgAlloc(I^, 32, 32, 4, 0, 1));
    ImgEllipse(I^, 2, 2, 29, 29, PalNear(I^, $FFFF00), 0, True);
    ImgEllipse(I^, 2, 2, 29, 29, PalNear(I^, 0), 0, False);
    Case K Of
      1 : ImgLine(I^, 16, 4, 16, 27, PalNear(I^, $0000FF), 0);
      2 : ImgLine(I^, 7, 7, 24, 24, PalNear(I^, $0000FF), 0);
      3 : ImgLine(I^, 4, 16, 27, 16, PalNear(I^, $0000FF), 0);
    Else
      ImgLine(I^, 24, 7, 7, 24, PalNear(I^, $0000FF), 0);
    End;
    I^.HotX := 16; I^.HotY := 16;
  End;
  Dummy := ResAdd(R);
  { bitmap : un paysage }
  R := ResNew(RT_BITMAP); G := GrpNew(1); R^.Img := G; G^.N := 1;
  R^.Id := 4; R^.Name := 'IDB_MAISON'; R^.Lang := $0C0C; R^.FileRef := 'MAISON.BMP';
  I := @G^.Im[1];
  I^.Bpp := 4; ImgDefPal(I^);
  Dummy := Ord(ImgAlloc(I^, 96, 64, 4, PalNear(I^, $00FFFF), 0));
  ImgEllipse(I^, 70, 6, 84, 20, PalNear(I^, $FFFF00), 0, True);
  ImgEllipse(I^, -20, 36, 60, 90, PalNear(I^, $008000), 0, True);
  ImgEllipse(I^, 40, 40, 120, 96, PalNear(I^, $00FF00), 0, True);
  ImgRect(I^, 14, 30, 34, 46, PalNear(I^, $FFFFFF), 0, True);
  ImgRect(I^, 14, 30, 34, 46, PalNear(I^, 0), 0, False);
  For K := 0 To 10 Do ImgLine(I^, 12 + K, 30 - K, 36 - K, 30 - K, PalNear(I^, $800000), 0);
  ImgRect(I^, 21, 38, 26, 46, PalNear(I^, $808000), 0, True);
  ImgRect(I^, 28, 33, 31, 36, PalNear(I^, $0000FF), 0, True);
  Dummy := ResAdd(R);
  Modified := True;
  If Not ProjSave(TestDir + 'CARNET.RC') Then Log('EXEMPLES : ' + ErrMsg);
  BInit(B); ResWrite(B, True); Dummy := Ord(SaveBuf(TestDir + 'CARNET.RES', B)); BDone(B);
  BInit(B); ResWrite(B, False); Dummy := Ord(SaveBuf(TestDir + 'CARNET16.RES', B)); BDone(B);
  BInit(B); Os2Write(B, TestDir); Dummy := Ord(SaveBuf(TestDir + 'CARNETO2.RC', B)); BDone(B);
  ProjClear;
  { fichier GEM et ressources Macintosh }
  MakeRsc(B); Dummy := Ord(SaveBuf(TestDir + 'GEMDEMO.RSC', B)); BDone(B);
  MakeMacFork(B); Dummy := Ord(SaveBuf(TestDir + 'MACDEMO.RSR', B)); BDone(B);
  Log('EXEMPLES : fichiers ecrits dans ' + TestDir);
End;
{$IFDEF OS2PC}
{ ==================================================================== }
{ Interface Presentation Manager                                        }
{ ==================================================================== }

Const
  WM_CREATE = $0001; WM_SIZE = $0007; WM_COMMAND = $0020; WM_PAINT = $0023; WM_TIMER = $0024;
  WM_CLOSE = $0029; WM_QUIT = $002A; WM_CONTROL = $0030; WM_VSCROLL = $0031; WM_HSCROLL = $0032;
  WM_INITMENU = $0033;
  WM_MOUSEMOVE = $0070; WM_BUTTON1DOWN = $0071; WM_BUTTON1UP = $0072; WM_BUTTON1DBLCLK = $0073;
  WM_BUTTON2DOWN = $0074; WM_BUTTON2UP = $0075; WM_CHAR = $007A;
  FCF_TITLEBAR = 1; FCF_SYSMENU = 2; FCF_SIZEBORDER = 8; FCF_MINBUTTON = $10; FCF_MAXBUTTON = $20;
  FCF_DLGBORDER = $100; FCF_TASKLIST = $800;
  HWND_DESKTOP = 1; HWND_TOP = 3;
  SWP_SIZE = 1; SWP_MOVE = 2; SWP_ZORDER = 4; SWP_SHOW = 8; SWP_ACTIVATE = $80;
  SV_CXSCREEN = 20; SV_CYSCREEN = 21;
  MIS_TEXT = 1; MIS_SEPARATOR = 4; MIS_SUBMENU = $10; MIS_BREAK = $400; MIS_BREAKSEPARATOR = $200;
  MIA_CHECKED = $2000; MIA_DISABLED = $4000; MM_SETITEMATTR = $0192; MM_SETITEMTEXT = $018E;
  MB_OK = 0; MB_YESNOCANCEL = 5; MB_YESNO = 4; MB_QUERY = $10; MB_WARNING = $20; MB_INFORMATION = $30;
  MB_ERROR = $40; MB_MOVEABLE = $4000; MBID_YES = 6; MBID_NO = 7; MBID_CANCEL = 2;
  KC_CHAR = 1; KC_VIRTUALKEY = 2; KC_SHIFT = 8; KC_CTRL = $10; KC_ALT = $20; KC_KEYUP = $40;
  VK_BACKSPACE = $05; VK_TAB = $06; VK_BACKTAB = $07; VK_NEWLINE = $08; VK_SHIFT = $09; VK_ESC = $0F;
  VK_SPACE = $10;
  VK_PAGEUP = $11; VK_PAGEDOWN = $12; VK_END = $13; VK_HOME = $14; VK_LEFT = $15; VK_UP = $16;
  VK_RIGHT = $17; VK_DOWN = $18; VK_INSERT = $1A; VK_DELETE = $1B; VK_ENTER = $1E;
  VK_F1 = $20; VK_F2 = $21; VK_F3 = $22; VK_F4 = $23; VK_F5 = $24; VK_F6 = $25; VK_F9 = $28; VK_F10 = $29;
  CLR_WHITE = -2; CLR_BLACK = -1; CLR_BLUE = 1; CLR_RED = 2; CLR_PINK = 3; CLR_GREEN = 4; CLR_CYAN = 5;
  CLR_YELLOW = 6; CLR_DARKGRAY = 8; CLR_DARKBLUE = 9; CLR_DARKRED = 10; CLR_DARKPINK = 11; CLR_DARKGREEN = 12;
  CLR_DARKCYAN = 13; CLR_BROWN = 14; CLR_PALEGRAY = 15;
  WC_COMBOBOX = $FFFF0002; WC_BUTTON = $FFFF0003; WC_STATIC = $FFFF0005; WC_ENTRYFIELD = $FFFF0006;
  WC_LISTBOX = $FFFF0007; WC_SCROLLBAR = $FFFF0008;
  WS_VISIBLE = $80000000; WS_DISABLED = $40000000; WS_TABSTOP = $00020000; WS_GROUP = $00010000;
  PBS_PUSHBUTTON = 0; PBS_CHECKBOX = 1; PBS_AUTOCHECKBOX = 2; PBS_AUTORADIOBUTTON = 4; PBS_AUTO3STATE = 6;
  PBS_DEFAULT = $0400;
  SS_TEXT = 1; SS_GROUPBOX = 2; SS_FGNDRECT = 5; SS_FGNDFRAME = 8;
  DT_CENTER = $0100; DT_RIGHT = $0200; DT_VCENTER = $0400; PSBS_VERT = 1;
  ES_AUTOSCROLL = 4; ES_MARGIN = 8; ES_READONLY = $20;
  PCBS_DROPDOWN = 2; PCBS_DROPDOWNLIST = 4;
  EM_SETSEL = $0142; EM_SETTEXTLIMIT = $0143;
  BM_QUERYCHECK = $0124; BM_SETCHECK = $0125; BN_CLICKED = 1;
  LM_INSERTITEM = $0161; LM_SELECTITEM = $0164; LM_QUERYSELECTION = $0165; LM_DELETEALL = $016E;
  LN_SELECT = 1; LN_ENTER = 5;
  SBM_SETSCROLLBAR = $01A0; SBM_SETTHUMBSIZE = $01A6;
  SB_LINEUP = 1; SB_LINEDOWN = 2; SB_PAGEUP = 3; SB_PAGEDOWN = 4; SB_SLIDERTRACK = 5; SB_SLIDERPOSITION = 6;
  ID_OK = 1; ID_CANCEL = 2;

  { commandes des menus }
  cmNew = 101; cmNewTpl = 102; cmOpen = 103; cmSave = 104; cmSaveAs = 105; cmCompile = 106; cmExpOs2 = 107;
  cmImport = 108; cmQuit = 109; cmMru = 110;   { 110..113 }
  cmUndo = 121; cmRedo = 122; cmCut = 123; cmCopy = 124; cmPaste = 125; cmDelete = 126; cmDup = 127;
  cmFind = 128; cmSelAll = 129;
  cmNewRes = 140;  { 140..152 : types }
  cmResProps = 160; cmResLang = 161; cmResExport = 162; cmIdents = 163; cmVerify = 164; cmResUp = 165;
  cmResDown = 166;
  cmAddCtl = 170;  { 170..182 : controles }
  cmAlignL = 190; cmAlignR = 191; cmAlignT = 192; cmAlignB = 193; cmCenterH = 194; cmCenterV = 195;
  cmSameW = 196; cmSameH = 197; cmTabUp = 198; cmTabDown = 199; cmDlgProps = 200; cmTest = 201;
  cmItemIns = 210; cmItemPopup = 211; cmItemSep = 212; cmItemProps = 213; cmItemUp = 214; cmItemDown = 215;
  cmItemIn = 216; cmItemOut = 217; cmSort = 218;
  cmTool = 230;    { 230..240 : outils de dessin }
  cmImgNew = 245; cmImgDel = 246; cmImgSize = 247; cmImgBpp = 248; cmFlipH = 249; cmFlipV = 250;
  cmRotate = 251; cmInvert = 252; cmClear = 253; cmHotSpot = 254; cmImgRate = 255;
  cmGrid = 260; cmZoomIn = 261; cmZoomOut = 262; cmShowTab = 263; cmAnim = 264; cmExpand = 265; cmCollapse = 266;
  cmSnap = 270; cmGridStep = 271; cmRes32 = 272; cmCp1252 = 273; cmCp850 = 274; cmInline = 275;
  cmWin = 280;     { 280..287 : fenetres recentes }
  cmNextWin = 288;
  cmHelp = 290; cmKeys = 291; cmAbout = 292;

  { mise en page }
  TreeW = 200;       { arbre du projet }
  SbW = 16;          { barre de defilement de l'arbre }
  StatH = 20;        { ligne d'etat }
  TitH = 20;         { bandeau du haut de l'editeur }
  RowH = 18;         { ligne d'une liste }
  CW0 = 632; CH0 = 420;
  NTools = 11;
  NCtlKinds = 13;

Type
  PByte = ^Byte;
  PLong = ^LongInt;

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
Function WinGetPS(H : LongInt) : LongInt; External 'PMWIN';
Function WinReleasePS(Hps : LongInt) : LongInt; External 'PMWIN';
Function WinFillRect(Hps, P, C : LongInt) : LongInt; External 'PMWIN';
Function WinInvalidateRect(H, P, Inc : LongInt) : LongInt; External 'PMWIN';
Function WinQueryWindowRect(H, P : LongInt) : LongInt; External 'PMWIN';
Function WinSetWindowPos(H, HB, X, Y, Cx, Cy, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinCalcFrameRect(H, P, FClient : LongInt) : LongInt; External 'PMWIN';
Function WinQuerySysValue(HD, Ix : LongInt) : LongInt; External 'PMWIN';
Function WinMessageBox(HPar, HOwn, PText, PCap, Id, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinPostMsg(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinSendMsg(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinCreateMenu(HPar, P : LongInt) : LongInt; External 'PMWIN';
Function WinPopupMenu(HPar, HOwn, HMenu, X, Y, Id, Fs : LongInt) : LongInt; External 'PMWIN';
Function WinSetFocus(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinEnableWindow(H, En : LongInt) : LongInt; External 'PMWIN';
Function WinSetWindowText(H, P : LongInt) : LongInt; External 'PMWIN';
Function WinQueryWindowText(H, Cch, P : LongInt) : LongInt; External 'PMWIN';
Function WinAlarm(HD, Typ : LongInt) : LongInt; External 'PMWIN';
Function WinSetPresParam(H, Id, Cb, P : LongInt) : LongInt; External 'PMWIN';
Function WinSetActiveWindow(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinSetCapture(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinGetKeyState(HD, Vk : LongInt) : LongInt; External 'PMWIN';
Function WinStartTimer(Hab, H, Id, Dt : LongInt) : LongInt; External 'PMWIN';
Function WinStopTimer(Hab, H, Id : LongInt) : LongInt; External 'PMWIN';
Function WinOpenClipbrd(Hab : LongInt) : LongInt; External 'PMWIN';
Function WinCloseClipbrd(Hab : LongInt) : LongInt; External 'PMWIN';
Function WinEmptyClipbrd(Hab : LongInt) : LongInt; External 'PMWIN';
Function WinSetClipbrdData(Hab, D, Fmt, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinQueryClipbrdData(Hab, Fmt : LongInt) : LongInt; External 'PMWIN';
Function DosSleep(Ms : LongInt) : LongInt; External 'DOSCALLS';
Function DosQuerySysInfo(I0, I1, PBuf, Cb : LongInt) : LongInt; External 'DOSCALLS';
Function DosScanEnv(PName, PPValue : LongInt) : LongInt; External 'DOSCALLS';
Function DosFindFirst(PSpec, PHDir, Attr, PBuf, CbBuf, PCount, Level : LongInt) : LongInt; External 'DOSCALLS';
Function DosFindNext(HDir, PBuf, CbBuf, PCount : LongInt) : LongInt; External 'DOSCALLS';
Function DosFindClose(HDir : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryCurrentDisk(PDisk, PLogical : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryCurrentDir(Disk, PBuf, PLen : LongInt) : LongInt; External 'DOSCALLS';
Function DosSetCurrentDir(PName : LongInt) : LongInt; External 'DOSCALLS';
Function DosSetDefaultDisk(D : LongInt) : LongInt; External 'DOSCALLS';
Function DosDelete(PName : LongInt) : LongInt; External 'DOSCALLS';
Function GpiDrawBits(Hps, PBits, Pbmi, N, P, Rop, Fl : LongInt) : LongInt; External 'PMGPI';
Function VioGetFont(PInfo, H : LongInt) : LongInt; External 'VIOCALLS' Name 'VioGetFont';

Var
  Hab, Hmq : LongInt;

{ --- utilitaires de PM --- }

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

Function RdL(A : LongInt) : LongInt;
Var Q : PLong;
Begin
  Q := Pointer(A);
  RdL := Q^;
End;

Procedure PutZ(A : LongInt; Const S : String);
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
    While (C <> 0) And (Length(S) < 255) Do
    Begin
      S := S + Chr(C);
      Inc(A);
      C := RdB(A);
    End;
  End;
  GetZ := S;
End;

Function Lo16(V : LongInt) : LongInt;
Begin
  Lo16 := V And $FFFF;
End;

Function Hi16(V : LongInt) : LongInt;
Begin
  Hi16 := (V Shr 16) And $FFFF;
End;

Function SLo(V : LongInt) : LongInt;
Begin
  SLo := S16(V And $FFFF);
End;

Function SHi(V : LongInt) : LongInt;
Begin
  SHi := S16((V Shr 16) And $FFFF);
End;

Var
  NameZ, NameZ2 : Array[0..1023] Of Byte;

Function Z(Const S : String) : LongInt;
Begin
  PutZ(LongInt(@NameZ), S);
  Z := LongInt(@NameZ);
End;

Function Z2(Const S : String) : LongInt;
Begin
  PutZ(LongInt(@NameZ2), S);
  Z2 := LongInt(@NameZ2);
End;

Function GetEnvS(Const N : String) : String;
Var P : LongInt;
Begin
  P := 0;
  If DosScanEnv(Z(N), LongInt(@P)) = 0 Then GetEnvS := GetZ(P) Else GetEnvS := '';
End;

Var
  Frame, Client, MenuH, CtxMenu, SbH : LongInt;
  CliW, CliH : LongInt;
  Hps : LongInt;
  MsgBuf : Array[0..4095] Of Byte;
  MsgLen : LongInt;
  Qmsg : Array[0..7] Of LongInt;
  DlgFr, DlgCl, DlgW, DlgH, DlgEnd, DlgKind : LongInt;
  DlgReg : Boolean;
  ExeDir, IniName, StatMsg : String;

{ --- messages --- }

Procedure MClr;
Begin
  MsgLen := 0;
End;

Procedure MAddS(Const S : String);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do
    If MsgLen < 4000 Then
    Begin
      MsgBuf[MsgLen] := Ord(S[K]);
      Inc(MsgLen);
    End;
End;

Function MShow(Const Cap : String; Fl : LongInt) : LongInt;
Var Ow : LongInt;
Begin
  MsgBuf[MsgLen] := 0;
  If DlgFr <> 0 Then Ow := DlgFr Else Ow := Frame;
  MShow := WinMessageBox(HWND_DESKTOP, Ow, LongInt(@MsgBuf), Z2(Cap), 0, Fl Or MB_MOVEABLE);
End;

Function Ask(Const Text : String; Fl : LongInt) : LongInt;
Begin
  MClr;
  MAddS(Text);
  Ask := MShow(AppName, Fl);
End;

Function FileExists(Const N : String) : Boolean;
Var H, C, Rc : LongInt; FB : Array[0..319] Of Byte;
Begin
  H := -1; C := 1;
  Rc := DosFindFirst(Z(N), LongInt(@H), $07, LongInt(@FB), 320, LongInt(@C), 1);
  If H <> -1 Then Dummy := DosFindClose(H);
  FileExists := (Rc = 0) And (C > 0);
End;

Function DirExists(S : String) : Boolean;
Var H, C, Rc, D, Map : LongInt; FB : Array[0..319] Of Byte;
Begin
  DirExists := False;
  S := Trim(S);
  If (Length(S) = 2) And (S[2] = ':') Then S := S + '\';
  If (Length(S) = 3) And (S[2] = ':') And (S[3] = '\') Then
  Begin
    D := 0; Map := 0;
    Dummy := DosQueryCurrentDisk(LongInt(@D), LongInt(@Map));
    D := Ord(UpCase(S[1])) - 65;
    DirExists := (D >= 0) And (D < 26) And ((Map And (1 Shl D)) <> 0);
    Exit;
  End;
  While (Length(S) > 3) And (S[Length(S)] = '\') Do Delete(S, Length(S), 1);
  H := -1; C := 1;
  Rc := DosFindFirst(Z(S), LongInt(@H), $37, LongInt(@FB), 320, LongInt(@C), 1);
  If H <> -1 Then Dummy := DosFindClose(H);
  DirExists := (Rc = 0) And (C > 0) And ((FB[24] And $10) <> 0);
End;

Function CurDir : String;
Var D, Map, L : LongInt; B : Array[0..299] Of Byte; S : String;
Begin
  D := 0; Map := 0;
  Dummy := DosQueryCurrentDisk(LongInt(@D), LongInt(@Map));
  If (D < 1) Or (D > 26) Then D := 3;
  L := 260;
  FillChar(B, SizeOf(B), 0);
  S := '';
  If DosQueryCurrentDir(0, LongInt(@B), LongInt(@L)) = 0 Then S := GetZ(LongInt(@B));
  S := Chr(64 + D) + ':\' + S;
  If S[Length(S)] <> '\' Then S := S + '\';
  CurDir := S;
End;

Function FullName(S, Dir : String) : String;
Begin
  S := Trim(S);
  If (Length(S) >= 2) And (S[2] = ':') Then
  Begin
    If (Length(S) = 2) Or (S[3] <> '\') Then Insert('\', S, 3);
  End
  Else If (S <> '') And (S[1] = '\') Then S := Copy(Dir, 1, 2) + S
  Else S := Dir + S;
  FullName := S;
End;

{ --- dessin dans une image 8 bits (coordonnees de haut en bas) --- }

{ palette : 0..15 couleurs de PM, 16..231 cube 6 x 6 x 6, 232..255 gris }
Var
  Font : Array[0..4095] Of Byte;
  FontOk : Boolean;
  Scr : PBytes;
  ScrW, ScrH, ScrCap : LongInt;
  Bmi : Array[0..16 + 256 * 4 - 1] Of Byte;
  ClX1, ClY1, ClX2, ClY2 : LongInt;     { rectangle de decoupe }

Const
  PmPal : Array[0..15] Of LongInt = ($FFFFFF, $0000FF, $FF0000, $FF00FF, $00FF00, $00FFFF, $FFFF00, $000000,
    $808080, $000080, $800000, $800080, $008000, $008080, $808000, $CCCCCC);

Procedure S32B(P : PBytes; O, V : LongInt);
Begin
  P^[O] := V And 255; P^[O + 1] := (V Shr 8) And 255;
  P^[O + 2] := (V Shr 16) And 255; P^[O + 3] := (V Shr 24) And 255;
End;

Procedure InitFont;
Var K, A, C, R, G, B : LongInt; Inf : Array[0..15] Of Byte; Q : PBytes;
Begin
  FontOk := False;
  ChW := 8; ChH := 16;
  FillChar(Bmi, SizeOf(Bmi), 0);
  For K := 0 To 255 Do
  Begin
    If K < 16 Then C := PmPal[K]
    Else If K < 232 Then
    Begin
      R := ((K - 16) Div 36) * 51; G := (((K - 16) Div 6) Mod 6) * 51; B := ((K - 16) Mod 6) * 51;
      C := (R Shl 16) Or (G Shl 8) Or B;
    End
    Else
    Begin
      R := 8 + (K - 232) * 10;
      C := (R Shl 16) Or (R Shl 8) Or R;
    End;
    Bmi[16 + K * 4] := C And 255; Bmi[17 + K * 4] := (C Shr 8) And 255; Bmi[18 + K * 4] := (C Shr 16) And 255;
  End;
  For K := 0 To 15 Do Inf[K] := 0;
  Inf[0] := 14; Inf[2] := 1;
  If VioGetFont(LongInt(@Inf), 0) <> 0 Then Exit;
  A := Inf[8] Or (Inf[9] Shl 8) Or (Inf[10] Shl 16) Or (Inf[11] Shl 24);
  K := Inf[6] Or (Inf[7] Shl 8);
  If (A = 0) Or (K <> 16) Then Exit;
  Q := Pointer(A);
  For K := 0 To 4095 Do Font[K] := Q^[K];
  FontOk := True;
  ChW := 8; ChH := 16;
End;

{ couleur RGB -> index de la palette de l'ecran }
Function RgbIx(C : LongInt) : LongInt;
Var K, R, G, B : LongInt;
Begin
  C := C And $FFFFFF;
  For K := 0 To 15 Do
    If PmPal[K] = C Then
    Begin
      RgbIx := K;
      Exit;
    End;
  R := (C Shr 16) And 255; G := (C Shr 8) And 255; B := C And 255;
  If (R = G) And (G = B) And ((R Mod 51) <> 0) Then
  Begin
    K := (R - 8 + 5) Div 10;
    If K < 0 Then K := 0;
    If K > 23 Then K := 23;
    RgbIx := 232 + K;
    Exit;
  End;
  RgbIx := 16 + ((R + 25) Div 51) * 36 + ((G + 25) Div 51) * 6 + (B + 25) Div 51;
End;

Procedure ScrSize;
Var W, N : LongInt;
Begin
  W := (CliW + 3) And Not 3;
  N := W * MaxI(1, CliH);
  If (Scr = Nil) Or (N > ScrCap) Then
  Begin
    If Scr <> Nil Then FreeMem(Scr, ScrCap);
    GetMem(Scr, N);
    ScrCap := N;
  End;
  ScrW := W; ScrH := MaxI(1, CliH);
  S32B(@Bmi, 0, 16); S32B(@Bmi, 4, ScrW); S32B(@Bmi, 8, ScrH);
  Bmi[12] := 1; Bmi[13] := 0; Bmi[14] := 8; Bmi[15] := 0;
  ClX1 := 0; ClY1 := 0; ClX2 := ScrW - 1; ClY2 := ScrH - 1;
End;

Procedure ClipAll;
Begin
  ClX1 := 0; ClY1 := 0; ClX2 := ScrW - 1; ClY2 := ScrH - 1;
End;

Procedure ClipTo(X1, Y1, X2, Y2 : LongInt);
Begin
  ClX1 := MaxI(0, X1); ClY1 := MaxI(0, Y1); ClX2 := MinI(ScrW - 1, X2); ClY2 := MinI(ScrH - 1, Y2);
End;

Function PalIx(C : LongInt) : LongInt;
Begin
  If C = CLR_WHITE Then PalIx := 0
  Else If C = CLR_BLACK Then PalIx := 7
  Else If C >= 256 Then PalIx := C - 256     { index direct (couleurs des images) }
  Else PalIx := C And 15;
End;

{ couleur d'une image -> code de dessin }
Function IxCol(Ix : LongInt) : LongInt;
Begin
  IxCol := 256 + Ix;
End;

Procedure FBar(X1, Y1, X2, Y2, C : LongInt);
Var Y, X, V, O : LongInt;
Begin
  If Scr = Nil Then Exit;
  If X1 < ClX1 Then X1 := ClX1;
  If Y1 < ClY1 Then Y1 := ClY1;
  If X2 > ClX2 Then X2 := ClX2;
  If Y2 > ClY2 Then Y2 := ClY2;
  If (X2 < X1) Or (Y2 < Y1) Then Exit;
  V := PalIx(C);
  For Y := Y1 To Y2 Do
  Begin
    O := (ScrH - 1 - Y) * ScrW;
    For X := X1 To X2 Do Scr^[O + X] := V;
  End;
End;

Procedure PSet(X, Y, C : LongInt);
Begin
  If (Scr = Nil) Or (X < ClX1) Or (Y < ClY1) Or (X > ClX2) Or (Y > ClY2) Then Exit;
  Scr^[(ScrH - 1 - Y) * ScrW + X] := PalIx(C);
End;

Procedure HLine(X1, X2, Y, C : LongInt);
Begin
  FBar(X1, Y, X2, Y, C);
End;

Procedure VLine(X, Y1, Y2, C : LongInt);
Begin
  FBar(X, Y1, X, Y2, C);
End;

Procedure Frame1(X1, Y1, X2, Y2, C : LongInt);
Begin
  HLine(X1, X2, Y1, C); HLine(X1, X2, Y2, C); VLine(X1, Y1, Y2, C); VLine(X2, Y1, Y2, C);
End;

Procedure Edge(X1, Y1, X2, Y2, Lt, Dk : LongInt);
Begin
  HLine(X1, X2, Y1, Lt); VLine(X1, Y1, Y2, Lt);
  HLine(X1, X2, Y2, Dk); VLine(X2, Y1, Y2, Dk);
End;

{ cadre en relief (bouton) }
Procedure Raised(X1, Y1, X2, Y2 : LongInt);
Begin
  FBar(X1, Y1, X2, Y2, CLR_PALEGRAY);
  Edge(X1, Y1, X2, Y2, CLR_WHITE, CLR_DARKGRAY);
End;

Procedure Sunken(X1, Y1, X2, Y2, Bg : LongInt);
Begin
  FBar(X1, Y1, X2, Y2, Bg);
  Edge(X1, Y1, X2, Y2, CLR_DARKGRAY, CLR_WHITE);
End;

Var
  { taille des caracteres : 8 x 16 (normale) ou 4 x 8 (apercu d'un dialogue
    a l'echelle 1 : un point par unite de dialogue, la moitie de l'ecran
    reel ; chaque bloc de 2 x 2 points de la police donne un point) }
  ChW, ChH : LongInt;

{ texte : les caracteres hors du rectangle de decoupe ne sont pas dessines ;
  Bg = -99 : fond transparent }
Procedure OutTxt(X, Y : LongInt; Const S : String; Fg, Bg : LongInt);
Var K, R, Bits, F, B, Ch, O, Q, M : LongInt; Tr, Half : Boolean;
Begin
  If (S = '') Or (Scr = Nil) Or Not FontOk Then Exit;
  Tr := Bg = -99;
  Half := ChW = 4;
  F := PalIx(Fg);
  If Not Tr Then B := PalIx(Bg) Else B := 0;
  For K := 1 To Length(S) Do
  Begin
    If X > ClX2 Then Exit;
    If X >= ClX1 Then
    Begin
      Ch := Ord(S[K]) * 16;
      If Half Then
      Begin
        For R := 0 To 7 Do
          If (Y + R >= ClY1) And (Y + R <= ClY2) Then
          Begin
            O := (ScrH - 1 - Y - R) * ScrW + X;
            Bits := Font[Ch + R * 2] Or Font[Ch + R * 2 + 1];
            For Q := 0 To 3 Do
              If X + Q <= ClX2 Then
              Begin
                M := $C0 Shr (Q * 2);
                If (Bits And M) <> 0 Then Scr^[O + Q] := F
                Else If Not Tr Then Scr^[O + Q] := B;
              End;
          End;
      End
      Else
        For R := 0 To 15 Do
          If (Y + R >= ClY1) And (Y + R <= ClY2) Then
          Begin
            O := (ScrH - 1 - Y - R) * ScrW + X;
            Bits := Font[Ch + R];
            For Q := 0 To 7 Do
              If X + Q <= ClX2 Then
              Begin
                If (Bits And ($80 Shr Q)) <> 0 Then Scr^[O + Q] := F
                Else If Not Tr Then Scr^[O + Q] := B;
              End;
          End;
    End;
    X := X + ChW;
  End;
End;

{ texte avec mnemonique & (souligne) ; renvoie la largeur en points }
Function TextW(Const S : String) : LongInt;
Var K, N : LongInt;
Begin
  N := 0;
  K := 1;
  While K <= Length(S) Do
  Begin
    If (S[K] = '&') And (K < Length(S)) Then
    Begin
      Inc(K);
      Inc(N);
    End
    Else If (S[K] <> #9) Then Inc(N);
    Inc(K);
  End;
  TextW := N * ChW;
End;

Procedure OutMn(X, Y : LongInt; Const S : String; Fg, Bg : LongInt);
Var K : LongInt;
Begin
  K := 1;
  While K <= Length(S) Do
  Begin
    If (S[K] = '&') And (K < Length(S)) Then
    Begin
      Inc(K);
      OutTxt(X, Y, S[K], Fg, Bg);
      If S[K] <> '&' Then HLine(X, X + ChW - 1, Y + ChH - 2, Fg);
    End
    Else If S[K] = #9 Then X := X - ChW
    Else OutTxt(X, Y, S[K], Fg, Bg);
    X := X + ChW;
    Inc(K);
  End;
End;

{ texte ecrit dans un rectangle : Al 0 gauche, 1 centre, 2 droite }
Procedure OutBox(X1, Y1, X2, Y2 : LongInt; Const S : String; Fg, Bg, Al : LongInt);
Var W, X, Y, SX1, SY1, SX2, SY2 : LongInt; T : String;
Begin
  SX1 := ClX1; SY1 := ClY1; SX2 := ClX2; SY2 := ClY2;
  ClipTo(MaxI(X1, SX1), MaxI(Y1, SY1), MinI(X2, SX2), MinI(Y2, SY2));
  T := S;
  If Pos(#9, T) > 0 Then T := Copy(T, 1, Pos(#9, T) - 1);
  W := TextW(T);
  Case Al Of
    1 : X := (X1 + X2 + 1 - W) Div 2;
    2 : X := X2 + 1 - W;
  Else
    X := X1;
  End;
  Y := (Y1 + Y2 + 1 - ChH) Div 2;
  If Y2 - Y1 + 1 >= ChH * 2 Then Y := Y1;
  OutMn(X, Y, T, Fg, Bg);
  ClX1 := SX1; ClY1 := SY1; ClX2 := SX2; ClY2 := SY2;
End;

Procedure Blit(Ps, X1, Y1, X2, Y2 : LongInt);
Var P : Array[0..7] Of LongInt;
Begin
  If Scr = Nil Then Exit;
  If X2 > CliW - 1 Then X2 := CliW - 1;
  If Y2 > CliH - 1 Then Y2 := CliH - 1;
  If (X2 < X1) Or (Y2 < Y1) Then Exit;
  P[0] := X1; P[1] := CliH - 1 - Y2; P[2] := X2 + 1; P[3] := CliH - Y1;
  P[4] := X1; P[5] := ScrH - 1 - Y2; P[6] := X2 + 1; P[7] := ScrH - Y1;
  Dummy := GpiDrawBits(Ps, LongInt(Scr), LongInt(@Bmi), 4, LongInt(@P), $CC, 0);
End;

{ dessin d'une image de ressource (TImage) a l'echelle Zm, en (X, Y) ;
  Chk : damier pour les points transparents }
Procedure DrawImage(Const I : TImage; X, Y, Zm : LongInt; Chk : Boolean);
Var PX, PY, C, M, Cl : LongInt;
Begin
  If I.Pix = Nil Then Exit;
  For PY := 0 To I.H - 1 Do
  Begin
    If Y + PY * Zm > ClY2 Then Exit;
    If Y + (PY + 1) * Zm - 1 < ClY1 Then Continue;
    For PX := 0 To I.W - 1 Do
    Begin
      If X + PX * Zm > ClX2 Then Break;
      M := ImgMsk(I, PX, PY);
      C := I.Pix^[PY * I.W + PX];
      If M = 1 Then
      Begin
        { transparent (couleur 0) ou inverse }
        If (ImgRGB(I, PX, PY) And $FFFFFF) <> 0 Then Cl := CLR_DARKPINK
        Else If Chk And ((((PX * Zm) Div 4 + (PY * Zm) Div 4) And 1) = 0) Then Cl := CLR_WHITE
        Else If Chk Then Cl := CLR_PALEGRAY
        Else Cl := -1000;
      End
      Else Cl := IxCol(RgbIx(ImgRGB(I, PX, PY)));
      If Cl <> -1000 Then
      Begin
        If Zm = 1 Then PSet(X + PX, Y + PY, Cl)
        Else FBar(X + PX * Zm, Y + PY * Zm, X + PX * Zm + Zm - 1, Y + PY * Zm + Zm - 1, Cl);
      End;
    End;
  End;
  If C = 0 Then ;
End;

{ --- gabarits de menus (sous-menus imbriques) --- }

Var
  MnTpl : Array[0..8191] Of Byte;
  MnLen, MnCnt, MnDepth : LongInt;
  MnOuter, MnHdr : Array[1..8] Of LongInt;

Procedure S16W(P : PBytes; O, V : LongInt);
Begin
  P^[O] := V And 255;
  P^[O + 1] := (V Shr 8) And 255;
End;

Procedure MStart;
Begin
  MnLen := 6; MnCnt := 0; MnDepth := 0;
End;

Procedure MAddA(Id : LongInt; Const S : String; Attr : LongInt);
Begin
  If MnLen > 8000 Then Exit;
  If Id = 0 Then S16W(@MnTpl, MnLen, MIS_SEPARATOR) Else S16W(@MnTpl, MnLen, MIS_TEXT);
  S16W(@MnTpl, MnLen + 2, Attr);
  S16W(@MnTpl, MnLen + 4, Id);
  MnLen := MnLen + 6;
  If Id <> 0 Then
  Begin
    PutZ(LongInt(@MnTpl) + MnLen, S);
    MnLen := MnLen + Length(S) + 1;
  End;
  Inc(MnCnt);
End;

Procedure MAdd(Id : LongInt; Const S : String);
Begin
  MAddA(Id, S, 0);
End;

Procedure MSubBeginA(Id : LongInt; Const S : String; Attr : LongInt);
Begin
  If (MnLen > 8000) Or (MnDepth >= 8) Then Exit;
  S16W(@MnTpl, MnLen, MIS_TEXT Or MIS_SUBMENU);
  S16W(@MnTpl, MnLen + 2, Attr);
  S16W(@MnTpl, MnLen + 4, Id);
  MnLen := MnLen + 6;
  PutZ(LongInt(@MnTpl) + MnLen, S);
  MnLen := MnLen + Length(S) + 1;
  Inc(MnDepth);
  MnOuter[MnDepth] := MnCnt + 1;
  MnHdr[MnDepth] := MnLen;
  MnLen := MnLen + 6;
  MnCnt := 0;
End;

Procedure MSubBegin(Id : LongInt; Const S : String);
Begin
  MSubBeginA(Id, S, 0);
End;

Procedure MSubEnd;
Begin
  If MnDepth = 0 Then Exit;
  S16W(@MnTpl, MnHdr[MnDepth], MnLen - MnHdr[MnDepth]);
  S16W(@MnTpl, MnHdr[MnDepth] + 2, 0);
  S16W(@MnTpl, MnHdr[MnDepth] + 4, MnCnt);
  MnCnt := MnOuter[MnDepth];
  Dec(MnDepth);
End;

Procedure MFinish;
Begin
  While MnDepth > 0 Do MSubEnd;
  S16W(@MnTpl, 0, MnLen); S16W(@MnTpl, 2, 0); S16W(@MnTpl, 4, MnCnt);
End;

Procedure MenuCheck(Id : LongInt; On : Boolean);
Begin
  If MenuH = 0 Then Exit;
  If On Then Dummy := WinSendMsg(MenuH, MM_SETITEMATTR, Id Or $10000, MIA_CHECKED Or (MIA_CHECKED Shl 16))
  Else Dummy := WinSendMsg(MenuH, MM_SETITEMATTR, Id Or $10000, MIA_CHECKED);
End;

Procedure MenuEnable(Id : LongInt; On : Boolean);
Begin
  If MenuH = 0 Then Exit;
  If On Then Dummy := WinSendMsg(MenuH, MM_SETITEMATTR, Id Or $10000, MIA_DISABLED)
  Else Dummy := WinSendMsg(MenuH, MM_SETITEMATTR, Id Or $10000, MIA_DISABLED Or (MIA_DISABLED Shl 16));
End;

{ --- presse-papiers de PM (texte) --- }

Var
  ClipBuf : Array[0..32767] Of Byte;
  ClipN : LongInt;

Function ClipSendBuf(Var B : TBuf) : Boolean;
Var K : LongInt;
Begin
  ClipN := MinI(B.N, 32700);
  For K := 0 To ClipN - 1 Do ClipBuf[K] := B.P^[K];
  ClipBuf[ClipN] := 0;
  ClipSendBuf := False;
  If WinOpenClipbrd(Hab) <> 0 Then
  Begin
    Dummy := WinEmptyClipbrd(Hab);
    ClipSendBuf := WinSetClipbrdData(Hab, LongInt(@ClipBuf), 1, $400) <> 0;
    Dummy := WinCloseClipbrd(Hab);
  End;
End;

{ texte du presse-papiers (pour coller un script) }
Function ClipGet(Var B : TBuf) : Boolean;
Var P, K : LongInt;
Begin
  ClipGet := False;
  BInit(B);
  If WinOpenClipbrd(Hab) = 0 Then Exit;
  P := WinQueryClipbrdData(Hab, 1);
  If P <> 0 Then
  Begin
    K := 0;
    While (RdB(P + K) <> 0) And (K < 200000) Do
    Begin
      BByte(B, RdB(P + K));
      Inc(K);
    End;
    ClipGet := B.N > 0;
  End;
  Dummy := WinCloseClipbrd(Hab);
End;

{ --- boites de dialogue grises --- }

Procedure DlgCmd(Id : LongInt); Forward;
Procedure DlgCtl(Id, Code : LongInt); Forward;

Var
  MnKey : Array[0..23] Of Char;
  MnWin, MnId, MnKind : Array[0..23] Of LongInt;    { 0 bouton, 1 case, 2 radio }
  MnN : LongInt;

Procedure MnReg(Const T : String; H, Id, Kind : LongInt);
Var K : LongInt;
Begin
  K := Pos('~', T);
  If (K = 0) Or (K >= Length(T)) Or (MnN > 23) Then Exit;
  MnKey[MnN] := UpCase(T[K + 1]);
  MnWin[MnN] := H; MnId[MnN] := Id; MnKind[MnN] := Kind;
  Inc(MnN);
End;

Function MnHit(Ch : LongInt) : Boolean;
Var K : LongInt;
Begin
  MnHit := False;
  For K := 0 To MnN - 1 Do
    If MnKey[K] = UpCase(Chr(Ch)) Then
    Begin
      MnHit := True;
      Case MnKind[K] Of
        0 : DlgCmd(MnId[K]);
        1 :
          Begin
            Dummy := WinSendMsg(MnWin[K], BM_SETCHECK, Ord(WinSendMsg(MnWin[K], BM_QUERYCHECK, 0, 0) = 0), 0);
            DlgCtl(MnId[K], BN_CLICKED);
          End;
        2 :
          Begin
            Dummy := WinSendMsg(MnWin[K], BM_SETCHECK, 1, 0);
            DlgCtl(MnId[K], BN_CLICKED);
          End;
        3 : Dummy := WinSetFocus(HWND_DESKTOP, MnWin[K]);
      End;
      Exit;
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
        Dummy := WinEndPaint(Ps);
      End;
    WM_COMMAND : DlgCmd(Lo16(Mp1));
    WM_CONTROL : DlgCtl(Lo16(Mp1), Hi16(Mp1));
    WM_CHAR :
      Begin
        Fl := Lo16(Mp1); Vk := Hi16(Mp2);
        DlgProc := 1;
        If ((Fl And KC_KEYUP) = 0) And ((Fl And KC_VIRTUALKEY) <> 0) And ((Vk = VK_ENTER) Or (Vk = VK_NEWLINE)) Then
          DlgCmd(ID_OK)
        Else If ((Fl And KC_KEYUP) = 0) And ((Fl And KC_VIRTUALKEY) <> 0) And (Vk = VK_ESC) Then
          DlgEnd := ID_CANCEL
        Else If ((Fl And KC_KEYUP) = 0) And ((Fl And KC_ALT) <> 0) And ((Fl And KC_CHAR) <> 0) And
                MnHit(Lo16(Mp2) And 255) Then
          DlgProc := 1
        Else DlgProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
      End;
    WM_CLOSE : DlgEnd := ID_CANCEL;
  Else
    DlgProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

Function DlgOpen(Const Title : String; W, H : LongInt) : Boolean;
Var Fl, X, Y : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  If Not DlgReg Then
  Begin
    Dummy := WinRegisterClass(Hab, Z('WorkshopDlg'), LongInt(@DlgProc), 0, 0);
    DlgReg := True;
  End;
  DlgW := W; DlgH := H;
  MnN := 0; PendLbl := '';
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_DLGBORDER;
  DlgCl := 0;
  DlgFr := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('WorkshopDlg'), Z2(Title), 0, 0, 0, LongInt(@DlgCl));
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

Var
  PendLbl : String;

{ etiquette ; sa lettre soulignee (~) donne le focus au champ cree ensuite }
Function DLabel(Const S : String; X, Y, W : LongInt) : LongInt;
Begin
  If Pos('~', S) > 0 Then PendLbl := S Else PendLbl := '';
  DLabel := DCtl(WC_STATIC, Z(S), SS_TEXT Or DT_VCENTER Or $2000, X, Y, W, 20, 0);
End;

Procedure TakeLbl(R : LongInt);
Begin
  If PendLbl <> '' Then MnReg(PendLbl, R, 0, 3);
  PendLbl := '';
End;

Function DEdit(X, Y, W, Id, Lim : LongInt) : LongInt;
Var R : LongInt;
Begin
  R := DCtl(WC_ENTRYFIELD, Z(''), WS_TABSTOP Or ES_AUTOSCROLL Or ES_MARGIN, X, Y, W, 20, Id);
  Dummy := WinSendMsg(R, EM_SETTEXTLIMIT, Lim, 0);
  TakeLbl(R);
  DEdit := R;
End;

Function DBtn(Const T : String; Style, X, Y, W, Id : LongInt) : LongInt;
Var R : LongInt;
Begin
  R := DCtl(WC_BUTTON, Z(T), WS_TABSTOP Or Style, X, Y, W, 26, Id);
  MnReg(T, R, Id, 0);
  DBtn := R;
End;

Function DCheck(Const T : String; Style, X, Y, W, Id : LongInt) : LongInt;
Var R : LongInt;
Begin
  R := DCtl(WC_BUTTON, Z(T), WS_TABSTOP Or Style, X, Y, W, 18, Id);
  If (Style And PBS_AUTORADIOBUTTON) <> 0 Then MnReg(T, R, Id, 2) Else MnReg(T, R, Id, 1);
  DCheck := R;
End;

Function DList(X, Y, W, H, Id : LongInt) : LongInt;
Var R : LongInt;
Begin
  R := DCtl(WC_LISTBOX, 0, WS_TABSTOP, X, Y, W, H, Id);
  TakeLbl(R);
  DList := R;
End;

{ OK et Annuler en bas a droite }
Procedure DOkCancel;
Begin
  Dummy := DBtn('OK', PBS_PUSHBUTTON Or PBS_DEFAULT, DlgW - 204, DlgH - 36, 92, ID_OK);
  Dummy := DBtn('Annuler', PBS_PUSHBUTTON, DlgW - 104, DlgH - 36, 92, ID_CANCEL);
End;

Var
  TimerMs : LongInt;      { minuterie de l'animation (0 : arretee) }

Function DlgRun(Foc : LongInt) : LongInt;
Var Qm : Array[0..7] Of LongInt;
Begin
  If TimerMs > 0 Then Dummy := WinStopTimer(Hab, Client, 1);
  Dummy := WinEnableWindow(Frame, 0);
  Dummy := WinSetActiveWindow(HWND_DESKTOP, DlgFr);
  If Foc <> 0 Then Dummy := WinSetFocus(HWND_DESKTOP, Foc);
  DlgEnd := 0;
  While DlgEnd = 0 Do
    If WinGetMsg(Hab, LongInt(@Qm), 0, 0, 0) = 0 Then DlgEnd := ID_CANCEL
    Else Dummy := WinDispatchMsg(Hab, LongInt(@Qm));
  If TimerMs > 0 Then Dummy := WinStartTimer(Hab, Client, 1, TimerMs);
  DlgRun := DlgEnd;
End;

Procedure DlgClose;
Begin
  Dummy := WinEnableWindow(Frame, 1);
  Dummy := WinSetActiveWindow(HWND_DESKTOP, Frame);
  If DlgFr <> 0 Then Dummy := WinDestroyWindow(DlgFr);
  DlgFr := 0; DlgCl := 0; DlgKind := 0;
  Dummy := WinSetActiveWindow(HWND_DESKTOP, Frame);
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
End;

Function Checked(H : LongInt) : Boolean;
Begin
  Checked := WinSendMsg(H, BM_QUERYCHECK, 0, 0) <> 0;
End;

Procedure SetCheck(H : LongInt; On : Boolean);
Begin
  Dummy := WinSendMsg(H, BM_SETCHECK, Ord(On), 0);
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

Procedure SetText(H : LongInt; Const S : String);
Begin
  Dummy := WinSetWindowText(H, Z(S));
End;

Procedure LAdd(H : LongInt; Const S : String);
Begin
  Dummy := WinSendMsg(H, LM_INSERTITEM, -1, Z(S));
End;

Function LSel(H : LongInt) : LongInt;
Begin
  LSel := WinSendMsg(H, LM_QUERYSELECTION, -1, 0);
End;

Procedure LSetSel(H, K : LongInt);
Begin
  Dummy := WinSendMsg(H, LM_SELECTITEM, K, 1);
End;

{ ---------- choix d'un fichier ---------- }

Const
  FdMax = 600;

Var
  FdEdit, FdList, FdLbl : LongInt;
  FdDir, FdMask, FdResult : String;
  FdMustExist : Boolean;
  FdItem : Array[0..FdMax - 1] Of String[127];
  FdKind : Array[0..FdMax - 1] Of Byte;
  FdN : LongInt;
  FdBuf : Array[0..4095] Of Byte;

Function WildMatch(Const G, S : String) : Boolean;
Var I, J, SI, SJ : LongInt;
Begin
  I := 1; J := 1; SI := 0; SJ := 0;
  While J <= Length(S) Do
  Begin
    If (I <= Length(G)) And ((G[I] = '?') Or (UpCase(G[I]) = UpCase(S[J]))) Then
    Begin
      Inc(I); Inc(J);
    End
    Else If (I <= Length(G)) And (G[I] = '*') Then
    Begin
      SI := I; SJ := J;
      Inc(I);
    End
    Else If SI > 0 Then
    Begin
      I := SI + 1;
      Inc(SJ);
      J := SJ;
    End
    Else
    Begin
      WildMatch := False;
      Exit;
    End;
  End;
  While (I <= Length(G)) And (G[I] = '*') Do Inc(I);
  WildMatch := I > Length(G);
End;

{ plusieurs masques separes par ; }
Function MaskMatch(Const M, S : String) : Boolean;
Var K : LongInt; T, R : String;
Begin
  MaskMatch := True;
  R := M;
  While R <> '' Do
  Begin
    K := Pos(';', R);
    If K = 0 Then K := Length(R) + 1;
    T := Copy(R, 1, K - 1);
    Delete(R, 1, K);
    If (T <> '') And WildMatch(T, S) Then Exit;
  End;
  MaskMatch := False;
End;

Procedure FdAdd(Const S : String; K : LongInt);
Begin
  If FdN >= FdMax Then Exit;
  FdItem[FdN] := S;
  FdKind[FdN] := K;
  Inc(FdN);
End;

Procedure FdSort(A, B : LongInt);
Var I, J : LongInt; T : String[127]; TK : Byte;
Begin
  For I := A + 1 To B Do
  Begin
    T := FdItem[I]; TK := FdKind[I];
    J := I - 1;
    While (J >= A) And (UpStr(FdItem[J]) > UpStr(T)) Do
    Begin
      FdItem[J + 1] := FdItem[J]; FdKind[J + 1] := FdKind[J];
      Dec(J);
    End;
    FdItem[J + 1] := T; FdKind[J + 1] := TK;
  End;
End;

Procedure FdFill;
Var H, C, R, A, K, Off, Cur0, Map, D0 : LongInt; S : String;
Begin
  If Not DirExists(FdDir) Then FdDir := 'C:\';
  If FdDir[Length(FdDir)] <> '\' Then FdDir := FdDir + '\';
  FdN := 0;
  If Length(FdDir) > 3 Then FdAdd('[..]', 3);
  D0 := FdN;
  H := -1; C := 40;
  R := DosFindFirst(Z(FdDir + '*'), LongInt(@H), $37, LongInt(@FdBuf), 4096, LongInt(@C), 1);
  While (R = 0) And (C > 0) Do
  Begin
    Off := 0;
    While C > 0 Do
    Begin
      A := RdL(LongInt(@FdBuf) + Off + 24);
      S := '';
      For K := 0 To RdB(LongInt(@FdBuf) + Off + 28) - 1 Do S := S + Chr(RdB(LongInt(@FdBuf) + Off + 29 + K));
      If (S <> '.') And (S <> '..') And (S <> '') And (Length(S) <= 125) Then
      Begin
        If (A And $10) <> 0 Then FdAdd('[' + S + ']', 1)
        Else If MaskMatch(FdMask, S) Then FdAdd(S, 0);
      End;
      Dec(C);
      If RdL(LongInt(@FdBuf) + Off) = 0 Then C := 0 Else Off := Off + RdL(LongInt(@FdBuf) + Off);
    End;
    C := 40;
    R := DosFindNext(H, LongInt(@FdBuf), 4096, LongInt(@C));
  End;
  If H <> -1 Then Dummy := DosFindClose(H);
  FdSort(D0, FdN - 1);
  K := D0;
  For A := D0 To FdN - 1 Do
    If FdKind[A] = 1 Then
    Begin
      S := FdItem[A]; FdItem[A] := FdItem[K]; FdItem[K] := S;
      C := FdKind[A]; FdKind[A] := FdKind[K]; FdKind[K] := C;
      Inc(K);
    End;
  FdSort(D0, K - 1);
  FdSort(K, FdN - 1);
  Cur0 := 0; Map := 0;
  Dummy := DosQueryCurrentDisk(LongInt(@Cur0), LongInt(@Map));
  For K := 0 To 25 Do
    If ((Map And (1 Shl K)) <> 0) And (K <> 1) Then FdAdd('[-' + Chr(65 + K) + '-]', 2);
  Dummy := WinSendMsg(FdList, LM_DELETEALL, 0, 0);
  For K := 0 To FdN - 1 Do LAdd(FdList, FdItem[K]);
  SetText(FdLbl, 'Dossier : ' + FdDir + FdMask);
End;

Function FdParent(S : String) : String;
Begin
  If (Length(S) > 3) And (S[Length(S)] = '\') Then Delete(S, Length(S), 1);
  While (Length(S) > 3) And (S[Length(S)] <> '\') Do Delete(S, Length(S), 1);
  FdParent := S;
End;

Procedure FdActivate(K : LongInt);
Begin
  If (K < 0) Or (K >= FdN) Then Exit;
  Case FdKind[K] Of
    0 :
      Begin
        FdResult := FdDir + FdItem[K];
        DlgEnd := ID_OK;
      End;
    1 :
      Begin
        FdDir := FdDir + Copy(FdItem[K], 2, Length(FdItem[K]) - 2) + '\';
        FdFill;
      End;
    2 :
      Begin
        FdDir := FdItem[K][3] + ':\';
        FdFill;
      End;
    3 :
      Begin
        FdDir := FdParent(FdDir);
        FdFill;
      End;
  End;
End;

Procedure FdOk;
Var S, P : String; K : LongInt;
Begin
  S := Trim(CtlText(FdEdit));
  If (S <> '') And (S[1] = '"') Then Delete(S, 1, 1);
  If (S <> '') And (S[Length(S)] = '"') Then Delete(S, Length(S), 1);
  If S = '' Then
  Begin
    K := LSel(FdList);
    If (K >= 0) And (K < FdN) Then FdActivate(K) Else Dummy := WinAlarm(HWND_DESKTOP, 0);
    Exit;
  End;
  P := FullName(S, FdDir);
  If (Pos('*', P) > 0) Or (Pos('?', P) > 0) Then
  Begin
    K := Length(P);
    While (K > 0) And (P[K] <> '\') Do Dec(K);
    FdDir := Copy(P, 1, K);
    FdMask := Copy(P, K + 1, 255);
    SetText(FdEdit, '');
    FdFill;
    Exit;
  End;
  If DirExists(P) Then
  Begin
    FdDir := P;
    SetText(FdEdit, '');
    FdFill;
    Exit;
  End;
  If FdMustExist And Not FileExists(P) Then
  Begin
    Dummy := Ask('Fichier introuvable : ' + P, MB_OK Or MB_ERROR);
    Exit;
  End;
  FdResult := P;
  DlgEnd := ID_OK;
End;

{ boite d'ouverture (MustExist) ou d'enregistrement ; Mask : *.RC;*.RES }
Function FileDialog(Const Title, OkT, Mask : String; MustExist : Boolean; Var Name : String) : Boolean;
Var W, H, K : LongInt;
Begin
  FileDialog := False;
  W := 440; H := 340;
  FdMustExist := MustExist;
  FdMask := Mask;
  If Name <> '' Then
  Begin
    K := Length(Name);
    While (K > 0) And (Name[K] <> '\') Do Dec(K);
    If K > 0 Then FdDir := Copy(Name, 1, K);
  End;
  If FdDir = '' Then FdDir := CurDir;
  If Not DlgOpen(Title, W, H) Then Exit;
  DlgKind := 1;
  Dummy := DLabel('Nom du fichier :', 12, 10, 136);
  FdEdit := DEdit(150, 10, W - 162, 10, 255);
  FdLbl := DLabel('', 12, 36, W - 24);
  FdList := DCtl(WC_LISTBOX, 0, WS_TABSTOP, 12, 60, W - 24, H - 60 - 48, 11);
  Dummy := DBtn(OkT, PBS_PUSHBUTTON Or PBS_DEFAULT, W - 224, H - 38, 108, ID_OK);
  Dummy := DBtn('Annuler', PBS_PUSHBUTTON, W - 108, H - 38, 96, ID_CANCEL);
  FdFill;
  If Name <> '' Then
  Begin
    K := Length(Name);
    While (K > 0) And (Name[K] <> '\') Do Dec(K);
    SetText(FdEdit, Copy(Name, K + 1, 255));
    Dummy := WinSendMsg(FdEdit, EM_SETSEL, 255 Shl 16, 0);
  End;
  If DlgRun(FdEdit) = ID_OK Then
  Begin
    Name := FdResult;
    FileDialog := True;
  End;
  DlgClose;
End;

{ ---------- liste de choix ---------- }

Const
  MaxLd = 400;

Var
  LdList : LongInt;
  LdResult : LongInt;
  LdItem : Array[0..MaxLd - 1] Of String[100];
  LdN : LongInt;

Procedure LdClear;
Begin
  LdN := 0;
End;

Procedure LdAdd(Const S : String);
Begin
  If LdN >= MaxLd Then Exit;
  LdItem[LdN] := Copy(S, 1, 100);
  Inc(LdN);
End;

{ choix dans la liste LdItem ; renvoie l'element choisi ou -1 }
Function ListDialog(Const Title, Lbl : String; Sel : LongInt) : LongInt;
Var K, N : LongInt;
Begin
  ListDialog := -1;
  N := LdN;
  If Not DlgOpen(Title, 460, 330) Then Exit;
  DlgKind := 2;
  Dummy := DLabel(Lbl, 12, 8, 436);
  LdList := DList(12, 32, 436, 240, 11);
  For K := 0 To N - 1 Do LAdd(LdList, LdItem[K]);
  If (Sel >= 0) And (Sel < N) Then LSetSel(LdList, Sel);
  DOkCancel;
  LdResult := -1;
  If DlgRun(LdList) = ID_OK Then ListDialog := LdResult;
  DlgClose;
End;

{ ==================================================================== }
{ Etat de l'application : arbre du projet, annulation, historique       }
{ ==================================================================== }

Const
  MaxRow = 600;
  MaxU = 32;
  A_RESTORE = 0; A_INSERT = 1; A_REMOVE = 2;

Var
  Cur : PRes;                 { ressource ouverte dans l'editeur }
  Focus : LongInt;            { 0 arbre, 1 editeur }
  TrN, TrTop, TrSel : LongInt;
  TrKind : Array[0..MaxRow - 1] Of Byte;    { 0 en-tete de type, 1 ressource }
  TrRes : Array[0..MaxRow - 1] Of PRes;
  CollKey : Array[1..40] Of String[31];
  NColl : LongInt;
  { annulation : piles d'actions inverses }
  UAct, RAct : Array[1..MaxU] Of Byte;
  URes, RRes, USnap, RSnap : Array[1..MaxU] Of PRes;
  UIx, RIx : Array[1..MaxU] Of LongInt;
  UN, RN : LongInt;
  { fenetres recentes }
  Hist : Array[1..8] Of PRes;
  { presse-papiers interne }
  ClipRes : PRes;
  ClipCtl : Array[1..MaxCtl] Of TCtl;
  ClipCtlN : LongInt;
  ClipImg : TImage;
  ClipImgOk : Boolean;
  ShowTab, InlineOpt, AnimOn : Boolean;
  Dragging, TreeDrag : LongInt;

{ index d'une ressource dans Res (0 : absente) }
Function IxOf(R : PRes) : LongInt;
Var K : LongInt;
Begin
  IxOf := 0;
  If R = Nil Then Exit;
  For K := 1 To NRes Do
    If Res[K] = R Then
    Begin
      IxOf := K;
      Exit;
    End;
End;

Function TypeKey(R : PRes) : String;
Begin
  If R^.RType = 0 Then TypeKey := UpStr(R^.TName) Else TypeKey := '#' + IStr(R^.RType);
End;

Function TypeOrder(R : PRes) : LongInt;
Begin
  Case R^.RType Of
    RT_DIALOG : TypeOrder := 1;
    RT_MENU : TypeOrder := 2;
    RT_STRING : TypeOrder := 3;
    RT_ACCELERATOR : TypeOrder := 4;
    RT_VERSION : TypeOrder := 5;
    RT_BITMAP : TypeOrder := 6;
    RT_GROUP_ICON : TypeOrder := 7;
    RT_GROUP_CURSOR : TypeOrder := 8;
    RT_ANICURSOR, RT_ANIICON : TypeOrder := 9;
    RT_RCDATA : TypeOrder := 10;
  Else
    TypeOrder := 11;
  End;
End;

Function IsColl(Const K : String) : Boolean;
Var J : LongInt;
Begin
  IsColl := False;
  For J := 1 To NColl Do
    If CollKey[J] = K Then
    Begin
      IsColl := True;
      Exit;
    End;
End;

Procedure SetColl(Const K : String; On : Boolean);
Var J : LongInt;
Begin
  For J := 1 To NColl Do
    If CollKey[J] = K Then
    Begin
      If Not On Then
      Begin
        CollKey[J] := CollKey[NColl];
        Dec(NColl);
      End;
      Exit;
    End;
  If On And (NColl < 40) Then
  Begin
    Inc(NColl);
    CollKey[NColl] := K;
  End;
End;

{ lignes de l'arbre : types dans l'ordre habituel, puis types nommes }
Procedure TreeBuild;
Var O, K, J : LongInt; Done : Array[1..MaxRes] Of Boolean; Key : String; Coll : Boolean;
Begin
  TrN := 0;
  For K := 1 To NRes Do Done[K] := False;
  For O := 1 To 11 Do
    For K := 1 To NRes Do
      If Not Done[K] And (TypeOrder(Res[K]) = O) Then
      Begin
        Key := TypeKey(Res[K]);
        Coll := IsColl(Key);
        If TrN < MaxRow Then
        Begin
          TrKind[TrN] := 0; TrRes[TrN] := Res[K];
          Inc(TrN);
        End;
        For J := K To NRes Do
          If Not Done[J] And (TypeKey(Res[J]) = Key) Then
          Begin
            Done[J] := True;
            If Not Coll And (TrN < MaxRow) Then
            Begin
              TrKind[TrN] := 1; TrRes[TrN] := Res[J];
              Inc(TrN);
            End;
          End;
      End;
  If TrSel >= TrN Then TrSel := TrN - 1;
  If TrSel < 0 Then TrSel := 0;
End;

Function TypeCount(R : PRes) : LongInt;
Var K, N : LongInt; Key : String;
Begin
  N := 0;
  Key := TypeKey(R);
  For K := 1 To NRes Do
    If TypeKey(Res[K]) = Key Then Inc(N);
  TypeCount := N;
End;

Function RowOf(R : PRes) : LongInt;
Var K : LongInt;
Begin
  RowOf := -1;
  For K := 0 To TrN - 1 Do
    If (TrKind[K] = 1) And (TrRes[K] = R) Then
    Begin
      RowOf := K;
      Exit;
    End;
End;

{ --- annulation --- }

Procedure UFree(A : LongInt; R, S : PRes);
Begin
  Case A Of
    A_RESTORE : If S <> Nil Then ResFree(S);
    A_INSERT : If R <> Nil Then ResFree(R);
  End;
End;

Procedure RClear;
Var K : LongInt;
Begin
  For K := 1 To RN Do UFree(RAct[K], RRes[K], RSnap[K]);
  RN := 0;
End;

Procedure UClear;
Var K : LongInt;
Begin
  For K := 1 To UN Do UFree(UAct[K], URes[K], USnap[K]);
  UN := 0;
  RClear;
End;

Procedure UPush(A : LongInt; R, S : PRes; Ix : LongInt);
Var K : LongInt;
Begin
  If UN >= MaxU Then
  Begin
    UFree(UAct[1], URes[1], USnap[1]);
    For K := 1 To UN - 1 Do
    Begin
      UAct[K] := UAct[K + 1]; URes[K] := URes[K + 1]; USnap[K] := USnap[K + 1]; UIx[K] := UIx[K + 1];
    End;
    Dec(UN);
  End;
  Inc(UN);
  UAct[UN] := A; URes[UN] := R; USnap[UN] := S; UIx[UN] := Ix;
End;

Procedure RPush(A : LongInt; R, S : PRes; Ix : LongInt);
Var K : LongInt;
Begin
  If RN >= MaxU Then
  Begin
    UFree(RAct[1], RRes[1], RSnap[1]);
    For K := 1 To RN - 1 Do
    Begin
      RAct[K] := RAct[K + 1]; RRes[K] := RRes[K + 1]; RSnap[K] := RSnap[K + 1]; RIx[K] := RIx[K + 1];
    End;
    Dec(RN);
  End;
  Inc(RN);
  RAct[RN] := A; RRes[RN] := R; RSnap[RN] := S; RIx[RN] := Ix;
End;

{ avant une modification de R }
Procedure Snap(R : PRes);
Begin
  If R = Nil Then Exit;
  UPush(A_RESTORE, R, ResClone(R), 0);
  RClear;
  Modified := True;
End;

{ remet le contenu de S dans R (S est libere) }
Procedure RestoreInto(R, S : PRes);
Begin
  ResFreeData(R);
  R^ := S^;
  FreeMem(S, SizeOf(TRes));
End;

Procedure ResInsertAt(R : PRes; Ix : LongInt);
Var K : LongInt;
Begin
  If NRes >= MaxRes Then Exit;
  If (Ix < 1) Or (Ix > NRes + 1) Then Ix := NRes + 1;
  For K := NRes DownTo Ix Do Res[K + 1] := Res[K];
  Res[Ix] := R;
  Inc(NRes);
End;

Procedure ResRemove(R : PRes);
Var K, J : LongInt;
Begin
  K := IxOf(R);
  If K = 0 Then Exit;
  For J := K To NRes - 1 Do Res[J] := Res[J + 1];
  Dec(NRes);
End;

{ applique une action ; renvoie l'action inverse }
Procedure ApplyAct(A : LongInt; R, S : PRes; Ix : LongInt; Var IA : LongInt; Var IR, IS_ : PRes; Var II : LongInt);
Begin
  IR := R; IS_ := Nil; II := Ix;
  Case A Of
    A_RESTORE :
      Begin
        IA := A_RESTORE;
        IS_ := ResClone(R);
        RestoreInto(R, S);
      End;
    A_INSERT :
      Begin
        ResInsertAt(R, Ix);
        IA := A_REMOVE;
        Cur := R;
      End;
  Else
    Begin
      II := IxOf(R);
      ResRemove(R);
      IA := A_INSERT;
      If Cur = R Then Cur := Nil;
    End;
  End;
End;

Function DoUndo : Boolean;
Var IA, II : LongInt; IR, IS_ : PRes;
Begin
  DoUndo := False;
  If UN = 0 Then Exit;
  ApplyAct(UAct[UN], URes[UN], USnap[UN], UIx[UN], IA, IR, IS_, II);
  If UAct[UN] = A_RESTORE Then Cur := URes[UN];
  Dec(UN);
  RPush(IA, IR, IS_, II);
  Modified := True;
  DoUndo := True;
End;

Function DoRedo : Boolean;
Var IA, II : LongInt; IR, IS_ : PRes;
Begin
  DoRedo := False;
  If RN = 0 Then Exit;
  ApplyAct(RAct[RN], RRes[RN], RSnap[RN], RIx[RN], IA, IR, IS_, II);
  If RAct[RN] = A_RESTORE Then Cur := RRes[RN];
  Dec(RN);
  UPush(IA, IR, IS_, II);
  Modified := True;
  DoRedo := True;
End;

{ ajout et suppression de ressources (annulables) }
Function AddRes(R : PRes) : Boolean;
Begin
  AddRes := False;
  If NRes >= MaxRes Then
  Begin
    ResFree(R);
    Exit;
  End;
  ResInsertAt(R, NRes + 1);
  UPush(A_REMOVE, R, Nil, 0);
  RClear;
  Modified := True;
  AddRes := True;
End;

Procedure DelRes(R : PRes);
Var K : LongInt;
Begin
  K := IxOf(R);
  If K = 0 Then Exit;
  ResRemove(R);
  UPush(A_INSERT, R, Nil, K);
  RClear;
  Modified := True;
  If Cur = R Then Cur := Nil;
End;

{ --- fenetres recentes --- }

Procedure HistAdd(R : PRes);
Var K, J : LongInt;
Begin
  If R = Nil Then Exit;
  J := 8;
  For K := 1 To 8 Do
    If Hist[K] = R Then J := K;
  For K := J DownTo 2 Do Hist[K] := Hist[K - 1];
  Hist[1] := R;
End;

Procedure HistClean;
Var K, J : LongInt;
Begin
  J := 0;
  For K := 1 To 8 Do
    If (Hist[K] <> Nil) And (IxOf(Hist[K]) > 0) Then
    Begin
      Inc(J);
      Hist[J] := Hist[K];
    End;
  For K := J + 1 To 8 Do Hist[K] := Nil;
End;

Function ResLabel(R : PRes) : String;
Var S : String;
Begin
  S := TypeKw(R) + ' ' + ResName(R);
  If (R^.Lang <> 0) And (R^.RType <> RT_STRING) Then S := S + ' [' + LangName(R^.Lang) + ']';
  ResLabel := S;
End;

{ texte d'une chaine pour l'edition : \n, \t, \\ (sans doubler les guillemets) }
Function EdEsc(Const S : String) : String;
Var K : LongInt; R : String;
Begin
  R := '';
  For K := 1 To Length(S) Do
    If S[K] = '\' Then R := R + '\\'
    Else If S[K] = #10 Then R := R + '\n'
    Else If S[K] = #9 Then R := R + '\t'
    Else If S[K] = #13 Then R := R + '\r'
    Else If S[K] < ' ' Then R := R + '\x' + HexL(Ord(S[K]), 2)
    Else R := R + S[K];
  EdEsc := R;
End;

Function EdUnEsc(Const S : String) : String;
Var K, V : LongInt; R : String;
Begin
  R := '';
  K := 1;
  While K <= Length(S) Do
  Begin
    If (S[K] = '\') And (K < Length(S)) Then
    Begin
      Inc(K);
      Case S[K] Of
        'n' : R := R + #10;
        't' : R := R + #9;
        'r' : R := R + #13;
        'a' : R := R + #7;
        'x', 'X' :
          Begin
            If NumVal('0x' + Copy(S, K + 1, 2), V) Then
            Begin
              R := R + Chr(V And 255);
              K := K + 2;
            End
            Else R := R + 'x';
          End;
      Else
        R := R + S[K];
      End;
    End
    Else R := R + S[K];
    Inc(K);
  End;
  EdUnEsc := R;
End;

{ ==================================================================== }
{ Dessin : arbre, bandeaux, editeurs                                    }
{ ==================================================================== }

Var
  { editeur de dialogue }
  DSel : Array[1..MaxCtl] Of Boolean;
  DZm, DOx, DOy, DTool, DDrag, DHand, DDx, DDy, DMx, DMy : LongInt;
  DMoved : Boolean;
  DOX_, DOY_, DOW_, DOH_ : Array[1..MaxCtl] Of LongInt;
  DDlgW, DDlgH : LongInt;
  { listes (menu, chaines, accelerateurs, version, donnees) }
  LTop, LCur : LongInt;
  { editeur d'images }
  ICur, IZm, ITool, IFg, IBg, IDrag, IX0, IY0, ILX, ILY, IBtn, AnimFrame : LongInt;
  ITmp : TImage;

Function EdX1 : LongInt;
Begin
  EdX1 := TreeW + 2;
End;

Function EdX2 : LongInt;
Begin
  EdX2 := CliW - 1;
End;

Function EdY2 : LongInt;
Begin
  EdY2 := CliH - StatH - 1;
End;

Function TrVis : LongInt;
Begin
  TrVis := MaxI(1, (EdY2 - TitH) Div RowH);
End;

{ --- arbre --- }

Procedure Glyph(X, Y : LongInt; R : PRes);
Var I : ^TImage; PX, PY, SX, SY, M, Sc : LongInt;
Begin
  Case ResKind(R) Of
    'D' :
      Begin
        FBar(X + 1, Y + 2, X + 14, Y + 13, CLR_PALEGRAY); Frame1(X + 1, Y + 2, X + 14, Y + 13, CLR_BLACK);
        FBar(X + 2, Y + 3, X + 13, Y + 5, CLR_DARKBLUE); FBar(X + 8, Y + 9, X + 12, Y + 11, CLR_WHITE);
      End;
    'M' :
      Begin
        FBar(X + 1, Y + 2, X + 14, Y + 13, CLR_WHITE); Frame1(X + 1, Y + 2, X + 14, Y + 13, CLR_BLACK);
        FBar(X + 1, Y + 2, X + 14, Y + 4, CLR_PALEGRAY);
        HLine(X + 3, X + 11, Y + 7, CLR_BLACK); HLine(X + 3, X + 9, Y + 10, CLR_BLACK);
      End;
    'S' :
      Begin
        FBar(X + 1, Y + 2, X + 14, Y + 13, CLR_WHITE); Frame1(X + 1, Y + 2, X + 14, Y + 13, CLR_DARKGRAY);
        HLine(X + 3, X + 12, Y + 5, CLR_BLUE); HLine(X + 3, X + 10, Y + 8, CLR_BLUE); HLine(X + 3, X + 12, Y + 11, CLR_BLUE);
      End;
    'A' :
      Begin
        Raised(X + 1, Y + 3, X + 14, Y + 12);
        OutTxt(X + 4, Y, 'K', CLR_BLACK, -99);
      End;
    'V' :
      Begin
        FBar(X + 2, Y + 1, X + 13, Y + 14, CLR_YELLOW); Frame1(X + 2, Y + 1, X + 13, Y + 14, CLR_BROWN);
        OutTxt(X + 4, Y, 'v', CLR_BROWN, -99);
      End;
    'I' :
      Begin
        If (R^.Img <> Nil) And (R^.Img^.N > 0) Then
        Begin
          I := @R^.Img^.Im[1];
          If I^.Pix = Nil Then Exit;
          Sc := MaxI(I^.W, I^.H);
          For PY := 0 To 15 Do
            For PX := 0 To 15 Do
            Begin
              SX := PX * Sc Div 16; SY := PY * Sc Div 16;
              If (SX < I^.W) And (SY < I^.H) Then
              Begin
                M := ImgMsk(I^, SX, SY);
                If M = 0 Then PSet(X + PX, Y + PY, IxCol(RgbIx(ImgRGB(I^, SX, SY))));
              End;
            End;
        End;
      End;
  Else
    Begin
      FBar(X + 2, Y + 1, X + 13, Y + 14, CLR_WHITE); Frame1(X + 2, Y + 1, X + 13, Y + 14, CLR_DARKGRAY);
      OutTxt(X + 4, Y, '#', CLR_DARKGREEN, -99);
    End;
  End;
End;

Procedure DrawTree;
Var K, Y, R, Fg, Bg, X2 : LongInt; S : String; Hd : PRes;
Begin
  X2 := TreeW - SbW - 1;
  ClipTo(0, 0, X2, EdY2);
  If Focus = 0 Then Bg := CLR_DARKBLUE Else Bg := CLR_DARKGRAY;
  FBar(0, 0, X2, TitH - 1, Bg);
  If ProjFile = '' Then S := 'Projet sans nom' Else S := NameOnly(ProjFile);
  If Modified Then S := S + ' *';
  OutTxt(4, 2, Copy(S, 1, 23), CLR_WHITE, Bg);
  FBar(0, TitH, X2, EdY2, CLR_WHITE);
  If NRes = 0 Then
  Begin
    OutTxt(8, TitH + 8, 'Aucune ressource.', CLR_DARKGRAY, CLR_WHITE);
    OutTxt(8, TitH + 28, 'Ressource ->', CLR_DARKGRAY, CLR_WHITE);
    OutTxt(8, TitH + 44, 'Nouvelle', CLR_DARKGRAY, CLR_WHITE);
  End;
  For R := 0 To TrVis - 1 Do
  Begin
    K := TrTop + R;
    If K >= TrN Then Break;
    Y := TitH + R * RowH;
    Fg := CLR_BLACK; Bg := CLR_WHITE;
    If K = TrSel Then
    Begin
      If Focus = 0 Then Bg := CLR_DARKBLUE Else Bg := CLR_PALEGRAY;
      If Focus = 0 Then Fg := CLR_WHITE;
      FBar(0, Y, X2, Y + RowH - 1, Bg);
    End;
    If TrKind[K] = 0 Then
    Begin
      Hd := TrRes[K];
      Frame1(4, Y + 4, 12, Y + 12, CLR_DARKGRAY);
      FBar(5, Y + 5, 11, Y + 11, CLR_WHITE);
      HLine(6, 10, Y + 8, CLR_BLACK);
      If IsColl(TypeKey(Hd)) Then VLine(8, Y + 6, Y + 10, CLR_BLACK);
      If K <> TrSel Then Fg := CLR_DARKBLUE;
      S := TypeTitle(Hd^.RType, Hd^.TName) + ' (' + IStr(TypeCount(Hd)) + ')';
      OutTxt(18, Y + 1, S, Fg, -99);
    End
    Else
    Begin
      Glyph(20, Y + 1, TrRes[K]);
      S := ResName(TrRes[K]);
      If (TrRes[K]^.Lang <> 0) And (TrRes[K]^.RType <> RT_STRING) Then S := S + ' ' + LangName(TrRes[K]^.Lang);
      If TrRes[K] = Cur Then S := S + ' <';
      OutTxt(40, Y + 1, S, Fg, -99);
    End;
  End;
  VLine(TreeW - 1, 0, EdY2, CLR_DARKGRAY);
  ClipAll;
End;

Procedure DrawStatus;
Var Y : LongInt; S : String;
Begin
  Y := CliH - StatH;
  FBar(0, Y, CliW - 1, CliH - 1, CLR_PALEGRAY);
  HLine(0, CliW - 1, Y, CLR_WHITE);
  Sunken(2, Y + 2, CliW - 3, CliH - 2, CLR_PALEGRAY);
  S := StatMsg;
  If S = '' Then
  Begin
    S := IStr(NRes) + ' ressource(s)';
    If ProjFile <> '' Then S := S + ' - ' + ProjFile;
  End;
  ClipTo(4, Y + 2, CliW - 5, CliH - 2);
  OutTxt(6, Y + 2, S, CLR_BLACK, -99);
  ClipAll;
End;

Procedure EdTitle(Const S : String);
Var Bg : LongInt;
Begin
  If Focus = 1 Then Bg := CLR_DARKBLUE Else Bg := CLR_DARKGRAY;
  FBar(EdX1, 0, EdX2, TitH - 1, Bg);
  ClipTo(EdX1, 0, EdX2, TitH - 1);
  OutTxt(EdX1 + 6, 2, S, CLR_WHITE, Bg);
  ClipAll;
End;

{ bouton d'outil (enfonce si On) }
Procedure ToolBtn(X, Y, W : LongInt; Const S : String; On : Boolean);
Begin
  If On Then
  Begin
    FBar(X, Y, X + W - 1, Y + 23, CLR_WHITE);
    Edge(X, Y, X + W - 1, Y + 23, CLR_DARKGRAY, CLR_WHITE);
  End
  Else Raised(X, Y, X + W - 1, Y + 23);
  OutBox(X + 1, Y + 1, X + W - 2, Y + 22, S, CLR_BLACK, -99, 1);
End;

{ ---------- editeur de dialogue ---------- }

Const
  DKindName : Array[0..12] Of String[24] = ('S'#130'lection', 'Bouton', 'Bouton par d'#130'faut', 'Case '#133' cocher',
    'Bouton radio', 'Groupe', 'Texte', 'Zone de saisie', 'Liste', 'Liste d'#130'roulante', 'Barre de d'#130'filement',
    'Ic'#147'ne', 'Contr'#147'le personnalis'#130);
  DKindTool : Array[0..12] Of String[3] = (#16, 'Bt', 'Df', 'X', 'o', '[]', 'Tx', 'Ab', 'Li', 'Cb', '<>', 'Ic', '?');

Function DCaptionH(D : PDialog) : LongInt;
Begin
  If (D^.Style And WW_CAPTION) = WW_CAPTION Then DCaptionH := 18 Else DCaptionH := 0;
End;

Function DZoom : LongInt;
Var D : PDialog; AW, AH : LongInt;
Begin
  D := Cur^.Dlg;
  If DZm > 0 Then
  Begin
    DZoom := DZm;
    Exit;
  End;
  AW := EdX2 - EdX1 - 24; AH := EdY2 - (TitH + 36) - DCaptionH(D) - 12;
  If (D^.W * 2 <= AW) And (D^.H * 2 <= AH) Then DZoom := 2 Else DZoom := 1;
End;

Procedure DOrigin(Var X0, Y0 : LongInt);
Begin
  X0 := EdX1 + 12 - DOx;
  Y0 := TitH + 36 + 4 + DCaptionH(Cur^.Dlg) - DOy;
End;

Procedure CtlRect(K : LongInt; Var X1, Y1, X2, Y2 : LongInt);
Var X0, Y0, Zm : LongInt; C : ^TCtl;
Begin
  DOrigin(X0, Y0);
  Zm := DZoom;
  C := @Cur^.Dlg^.C[K];
  X1 := X0 + C^.X * Zm; Y1 := Y0 + C^.Y * Zm;
  X2 := X1 + MaxI(1, C^.W * Zm) - 1; Y2 := Y1 + MaxI(1, C^.H * Zm) - 1;
  If (C^.Cls = CL_STATIC) And ((C^.Style And $1F) = WSS_ICON) And (C^.W = 0) Then
  Begin
    X2 := X1 + 31; Y2 := Y1 + 31;
  End;
End;

Function FindImgRes(T, Id : LongInt; Const Nm : String) : PRes;
Var K : LongInt;
Begin
  FindImgRes := Nil;
  K := FindResByName(T, Id, Nm);
  If K > 0 Then FindImgRes := Res[K];
End;

Procedure Circle(CX, CY, Rd, Fg, Bg : LongInt);
Var X, Y : LongInt;
Begin
  For Y := -Rd To Rd Do
    For X := -Rd To Rd Do
      If X * X + Y * Y <= Rd * Rd Then
      Begin
        If X * X + Y * Y >= (Rd - 1) * (Rd - 1) Then PSet(CX + X, CY + Y, Fg) Else PSet(CX + X, CY + Y, Bg);
      End;
End;

Procedure Hatch(X1, Y1, X2, Y2 : LongInt);
Var K, J : LongInt;
Begin
  FBar(X1, Y1, X2, Y2, CLR_WHITE);
  K := X1 - (Y2 - Y1);
  While K <= X2 Do
  Begin
    For J := 0 To Y2 - Y1 Do PSet(K + J, Y2 - J, CLR_PALEGRAY);
    K := K + 6;
  End;
  Frame1(X1, Y1, X2, Y2, CLR_DARKGRAY);
End;

{ texte d'un controle sur plusieurs lignes (coupure aux espaces) }
Procedure WrapText(X1, Y1, X2, Y2 : LongInt; Const S : String; Fg, Al : LongInt);
Var Line, Rest, W : String; Y, K, Mx : LongInt;
Begin
  Mx := MaxI(1, (X2 - X1 + 1) Div ChW);
  If (Y2 - Y1 + 1 < ChH * 2) Or (Length(S) <= Mx) Then
  Begin
    OutBox(X1, Y1, X2, Y2, S, Fg, -99, Al);
    Exit;
  End;
  Rest := S; Y := Y1;
  While (Rest <> '') And (Y + ChH - 1 <= Y2 + 4) Do
  Begin
    Line := '';
    While Rest <> '' Do
    Begin
      K := Pos(' ', Rest);
      If K = 0 Then K := Length(Rest) + 1;
      W := Copy(Rest, 1, K - 1);
      If (Line <> '') And (TextW(Line + ' ' + W) > (X2 - X1 + 1)) Then Break;
      If Line = '' Then Line := W Else Line := Line + ' ' + W;
      Delete(Rest, 1, K);
    End;
    If Line = '' Then
    Begin
      Line := Copy(Rest, 1, Mx);
      Delete(Rest, 1, Mx);
    End;
    OutBox(X1, Y, X2, Y + ChH - 1, Line, Fg, -99, Al);
    Y := Y + ChH;
  End;
End;

Procedure DrawCtl(K : LongInt);
Var C : ^TCtl; X1, Y1, X2, Y2, T, Fg, Yc, Al, Zm, Bs : LongInt; R : PRes; S : String;
Begin
  C := @Cur^.Dlg^.C[K];
  CtlRect(K, X1, Y1, X2, Y2);
  Zm := DZoom;
  If (C^.Style And WW_DISABLED) <> 0 Then Fg := CLR_DARKGRAY Else Fg := CLR_BLACK;
  S := C^.Text;
  If C^.TextOrd >= 0 Then S := '';
  Case C^.Cls Of
    CL_BUTTON :
      Begin
        T := C^.Style And $F;
        Case T Of
          0, 1, $A :
            Begin
              Raised(X1, Y1, X2, Y2);
              If T = 1 Then Frame1(X1, Y1, X2, Y2, CLR_BLACK);
              OutBox(X1 + 2, Y1 + 1, X2 - 2, Y2 - 1, S, Fg, -99, 1);
            End;
          2, 3, 5, 6 :
            Begin
              Yc := (Y1 + Y2) Div 2;
              If ChW = 4 Then Bs := 3 Else Bs := 5;
              Sunken(X1, Yc - Bs, X1 + Bs * 2, Yc + Bs, CLR_WHITE);
              OutBox(X1 + Bs * 2 + 4, Y1, X2, Y2, S, Fg, -99, 0);
            End;
          4, 9 :
            Begin
              Yc := (Y1 + Y2) Div 2;
              If ChW = 4 Then Bs := 3 Else Bs := 5;
              Circle(X1 + Bs, Yc, Bs, CLR_DARKGRAY, CLR_WHITE);
              OutBox(X1 + Bs * 2 + 4, Y1, X2, Y2, S, Fg, -99, 0);
            End;
          7 :
            Begin
              Frame1(X1, Y1 + ChH Div 2, X2, Y2, CLR_DARKGRAY);
              Frame1(X1 + 1, Y1 + ChH Div 2 + 1, X2 + 1, Y2 + 1, CLR_WHITE);
              If S <> '' Then
              Begin
                FBar(X1 + ChW - 2, Y1, X1 + ChW + 1 + TextW(S), Y1 + ChH - 1, CLR_PALEGRAY);
                OutMn(X1 + ChW, Y1, S, Fg, -99);
              End;
            End;
        Else
          Hatch(X1, Y1, X2, Y2);
        End;
      End;
    CL_STATIC :
      Begin
        T := C^.Style And $1F;
        Case T Of
          0, 1, 2, $B, $C :
            Begin
              If T = 1 Then Al := 1 Else If T = 2 Then Al := 2 Else Al := 0;
              WrapText(X1, Y1, X2, Y2, S, Fg, Al);
            End;
          3 :
            Begin
              R := FindImgRes(RT_GROUP_ICON, C^.TextOrd, C^.Text);
              If R = Nil Then R := FindImgRes(RT_GROUP_CURSOR, C^.TextOrd, C^.Text);
              If (R <> Nil) And (R^.Img^.N > 0) Then DrawImage(R^.Img^.Im[1], X1, Y1, 1, False)
              Else
              Begin
                Hatch(X1, Y1, X1 + 31, Y1 + 31);
                OutTxt(X1 + 4, Y1 + 8, 'Ic', CLR_BLACK, -99);
              End;
            End;
          4 : FBar(X1, Y1, X2, Y2, CLR_BLACK);
          5 : FBar(X1, Y1, X2, Y2, CLR_DARKGRAY);
          6 : FBar(X1, Y1, X2, Y2, CLR_WHITE);
          7 : Frame1(X1, Y1, X2, Y2, CLR_BLACK);
          8 : Frame1(X1, Y1, X2, Y2, CLR_DARKGRAY);
          9 : Frame1(X1, Y1, X2, Y2, CLR_WHITE);
          $E :
            Begin
              R := FindImgRes(RT_BITMAP, C^.TextOrd, C^.Text);
              If (R <> Nil) And (R^.Img^.N > 0) Then DrawImage(R^.Img^.Im[1], X1, Y1, 1, False)
              Else Hatch(X1, Y1, X2, Y2);
            End;
        Else
          Edge(X1, Y1, X2, Y2, CLR_DARKGRAY, CLR_WHITE);
        End;
      End;
    CL_EDIT :
      Begin
        Sunken(X1, Y1, X2, Y2, CLR_WHITE);
        If (C^.Style And WES_MULTILINE) <> 0 Then WrapText(X1 + 3, Y1 + 2, X2 - 2, Y2 - 2, S, Fg, 0)
        Else OutBox(X1 + 3, Y1, X2 - 2, Y2, S, Fg, -99, (C^.Style And 3) Mod 3);
      End;
    CL_LISTBOX :
      Begin
        Sunken(X1, Y1, X2, Y2, CLR_WHITE);
        If (C^.Style And WW_VSCROLL) <> 0 Then
        Begin
          FBar(X2 - 13, Y1 + 1, X2 - 1, Y2 - 1, CLR_PALEGRAY);
          Raised(X2 - 13, Y1 + 1, X2 - 1, Y1 + 13); Raised(X2 - 13, Y2 - 13, X2 - 1, Y2 - 1);
        End;
      End;
    CL_COMBOBOX :
      Begin
        Yc := MinI(Y2, Y1 + MaxI(12, 12 * Zm) - 1);
        If (C^.Style And 3) = 1 Then
        Begin
          Sunken(X1, Y1, X2, Yc, CLR_WHITE);
          Sunken(X1, Yc + 2, X2, Y2, CLR_WHITE);
        End
        Else
        Begin
          Sunken(X1, Y1, X2, Yc, CLR_WHITE);
          Raised(X2 - 15, Y1 + 1, X2 - 1, Yc - 1);
          OutBox(X2 - 15, Y1 + 1, X2 - 1, Yc - 1, #31, CLR_BLACK, -99, 1);
        End;
      End;
    CL_SCROLLBAR :
      Begin
        FBar(X1, Y1, X2, Y2, CLR_PALEGRAY);
        If (C^.Style And 1) <> 0 Then
        Begin
          Raised(X1, Y1, X2, MinI(Y2, Y1 + (X2 - X1))); Raised(X1, MaxI(Y1, Y2 - (X2 - X1)), X2, Y2);
        End
        Else
        Begin
          Raised(X1, Y1, MinI(X2, X1 + (Y2 - Y1)), Y2); Raised(MaxI(X1, X2 - (Y2 - Y1)), Y1, X2, Y2);
        End;
      End;
  Else
    Begin
      Hatch(X1, Y1, X2, Y2);
      OutBox(X1 + 2, Y1, X2 - 2, Y2, C^.ClsName, CLR_DARKBLUE, -99, 1);
    End;
  End;
  If ((C^.Style And WW_BORDER) <> 0) And (C^.Cls <> CL_EDIT) And (C^.Cls <> CL_LISTBOX) Then Frame1(X1, Y1, X2, Y2, CLR_BLACK);
  If (C^.Style And WW_VISIBLE) = 0 Then
  Begin
    For T := X1 To X2 Do
      If (T And 3) = 0 Then
      Begin
        PSet(T, Y1, CLR_RED); PSet(T, Y2, CLR_RED);
      End;
  End;
End;

Procedure Handle(X, Y, C : LongInt);
Begin
  FBar(X - 2, Y - 2, X + 2, Y + 2, C);
End;

Procedure Handles(X1, Y1, X2, Y2, C : LongInt);
Begin
  Handle(X1, Y1, C); Handle((X1 + X2) Div 2, Y1, C); Handle(X2, Y1, C);
  Handle(X1, (Y1 + Y2) Div 2, C); Handle(X2, (Y1 + Y2) Div 2, C);
  Handle(X1, Y2, C); Handle((X1 + X2) Div 2, Y2, C); Handle(X2, Y2, C);
End;

Function DSelCount : LongInt;
Var K, N : LongInt;
Begin
  N := 0;
  For K := 1 To Cur^.Dlg^.N Do
    If DSel[K] Then Inc(N);
  DSelCount := N;
End;

Function DFirstSel : LongInt;
Var K : LongInt;
Begin
  DFirstSel := 0;
  For K := 1 To Cur^.Dlg^.N Do
    If DSel[K] Then
    Begin
      DFirstSel := K;
      Exit;
    End;
End;

Procedure DrawDialogEd;
Var D : PDialog; X0, Y0, Zm, X1, Y1, X2, Y2, K, CH, GX, GY, Bx : LongInt; S : String;
Begin
  D := Cur^.Dlg;
  FBar(EdX1, TitH, EdX2, EdY2, CLR_DARKCYAN);
  { boite a outils }
  FBar(EdX1, TitH, EdX2, TitH + 29, CLR_PALEGRAY);
  HLine(EdX1, EdX2, TitH + 29, CLR_DARKGRAY);
  Bx := EdX1 + 4;
  For K := 0 To 12 Do
  Begin
    ToolBtn(Bx, TitH + 3, 26, DKindTool[K], DTool = K);
    Bx := Bx + 28;
  End;
  Zm := DZoom;
  DOrigin(X0, Y0);
  CH := DCaptionH(D);
  ClipTo(EdX1, TitH + 30, EdX2, EdY2);
  X1 := X0 - 3; Y1 := Y0 - CH - 3; X2 := X0 + D^.W * Zm + 2; Y2 := Y0 + D^.H * Zm + 2;
  FBar(X1, Y1, X2, Y2, CLR_PALEGRAY);
  Edge(X1, Y1, X2, Y2, CLR_WHITE, CLR_BLACK);
  Edge(X1 + 1, Y1 + 1, X2 - 1, Y2 - 1, CLR_PALEGRAY, CLR_DARKGRAY);
  If CH > 0 Then
  Begin
    FBar(X0, Y0 - CH, X0 + D^.W * Zm - 1, Y0 - 2, CLR_DARKBLUE);
    If (D^.Style And WW_SYSMENU) <> 0 Then
    Begin
      Raised(X0 + 1, Y0 - CH + 1, X0 + 14, Y0 - 3);
      HLine(X0 + 4, X0 + 11, Y0 - 10, CLR_BLACK);
    End;
    ClipTo(MaxI(EdX1, X0), MaxI(TitH + 30, Y0 - CH), MinI(EdX2, X0 + D^.W * Zm - 1), MinI(EdY2, Y0 - 2));
    OutTxt(X0 + (D^.W * Zm - 8 * Length(D^.Caption)) Div 2, Y0 - CH, D^.Caption, CLR_WHITE, -99);
  End;
  ClipTo(MaxI(EdX1, X0), MaxI(TitH + 30, Y0), MinI(EdX2, X0 + D^.W * Zm - 1), MinI(EdY2, Y0 + D^.H * Zm - 1));
  If OptGrid And (OptGridStep * Zm >= 4) Then
  Begin
    GY := 0;
    While GY < D^.H Do
    Begin
      GX := 0;
      While GX < D^.W Do
      Begin
        PSet(X0 + GX * Zm, Y0 + GY * Zm, CLR_DARKGRAY);
        GX := GX + OptGridStep;
      End;
      GY := GY + OptGridStep;
    End;
  End;
  If Zm = 1 Then
  Begin
    ChW := 4; ChH := 8;
  End;
  For K := 1 To D^.N Do DrawCtl(K);
  ChW := 8; ChH := 16;
  ClipTo(EdX1, TitH + 30, EdX2, EdY2);
  For K := 1 To D^.N Do
  Begin
    CtlRect(K, X1, Y1, X2, Y2);
    If DSel[K] Then
    Begin
      If DSelCount = 1 Then Handles(X1, Y1, X2, Y2, CLR_BLACK) Else Handles(X1, Y1, X2, Y2, CLR_DARKBLUE);
    End;
    If ShowTab Then
    Begin
      S := IStr(K);
      FBar(X1, Y1, X1 + Length(S) * 8 + 1, Y1 + 15, CLR_YELLOW);
      OutTxt(X1 + 1, Y1, S, CLR_BLACK, -99);
    End;
  End;
  If DSelCount = 0 Then Handle(X0 + D^.W * Zm + 1, Y0 + D^.H * Zm + 1, CLR_BLACK);
  If DDrag = 3 Then Frame1(MinI(DDx, DMx), MinI(DDy, DMy), MaxI(DDx, DMx), MaxI(DDy, DMy), CLR_BLACK);
  ClipAll;
End;

{ ---------- editeurs en liste ---------- }

Function ListY0 : LongInt;
Begin
  If ResKind(Cur) = 'M' Then ListY0 := TitH + 128 Else ListY0 := TitH + 2;
End;

Function ListVis : LongInt;
Begin
  ListVis := MaxI(1, (EdY2 - ListY0 - RowH) Div RowH);
End;

Function MenuOpt(F : LongInt) : String;
Var S : String;
Begin
  S := '';
  If (F And MF_GRAYED) <> 0 Then S := S + 'Gris'#130' ';
  If (F And MF_DISABLED) <> 0 Then S := S + 'Inactif ';
  If (F And MF_CHECKED) <> 0 Then S := S + 'Coch'#130' ';
  If (F And MF_MENUBREAK) <> 0 Then S := S + 'Colonne ';
  If (F And MF_MENUBARBREAK) <> 0 Then S := S + 'Barre ';
  If (F And MF_HELP) <> 0 Then S := S + 'Aide ';
  MenuOpt := S;
End;

{ lignes de l'editeur de version }
Function VerRows(V : PVer) : LongInt;
Var K, N : LongInt;
Begin
  N := 7;
  For K := 1 To V^.NB Do N := N + 1 + V^.B[K].NV;
  VerRows := N + 1;
End;

{ ligne R (0..) : Kind 0 champ fixe (B = numero), 1 en-tete de bloc, 2 valeur, 3 Translation }
Procedure VerRow(V : PVer; R : LongInt; Var Kind, B, J : LongInt);
Var K : LongInt;
Begin
  Kind := 0; B := R; J := 0;
  If R < 7 Then Exit;
  R := R - 7;
  For K := 1 To V^.NB Do
  Begin
    If R = 0 Then
    Begin
      Kind := 1; B := K;
      Exit;
    End;
    Dec(R);
    If R < V^.B[K].NV Then
    Begin
      Kind := 2; B := K; J := R + 1;
      Exit;
    End;
    R := R - V^.B[K].NV;
  End;
  Kind := 3;
End;

Function VerVal(V : PVer; B : LongInt) : String;
Begin
  Case B Of
    0 : VerVal := IStr(V^.FV[0]) + ', ' + IStr(V^.FV[1]) + ', ' + IStr(V^.FV[2]) + ', ' + IStr(V^.FV[3]);
    1 : VerVal := IStr(V^.PV[0]) + ', ' + IStr(V^.PV[1]) + ', ' + IStr(V^.PV[2]) + ', ' + IStr(V^.PV[3]);
    2 : VerVal := Hex0x(V^.Mask);
    3 : VerVal := Hex0x(V^.Flags);
    4 : VerVal := CstNameOf(V^.OS, 16, 'VOS');
    5 : VerVal := CstNameOf(V^.FType, 16, 'VFT_');
  Else
    VerVal := Hex0x(V^.SubType);
  End;
End;

Const
  VerField : Array[0..6] Of String[16] = ('FILEVERSION', 'PRODUCTVERSION', 'FILEFLAGSMASK', 'FILEFLAGS', 'FILEOS',
    'FILETYPE', 'FILESUBTYPE');

Function TrText(V : PVer) : String;
Var K : LongInt; S : String;
Begin
  S := '';
  For K := 1 To V^.NTr Do
  Begin
    If S <> '' Then S := S + ', ';
    S := S + HexL(V^.Tr[K] Shr 16, 4) + ' / ' + IStr(V^.Tr[K] And $FFFF);
  End;
  TrText := S;
End;

Function ListCount : LongInt;
Begin
  Case ResKind(Cur) Of
    'M' : ListCount := Cur^.Mnu^.N;
    'S' : ListCount := Cur^.Str^.N;
    'A' : ListCount := Cur^.Acc^.N;
    'V' : ListCount := VerRows(Cur^.Ver);
  Else
    ListCount := (Cur^.RawLen + 15) Div 16;
  End;
End;

Procedure ListRow(K : LongInt; Var C1, C2, C3 : String);
Var M : ^TMItem; A : ^TAcc; Kd, B, J, O, Q, V : LongInt; S : String;
Begin
  C1 := ''; C2 := ''; C3 := '';
  Case ResKind(Cur) Of
    'M' :
      Begin
        M := @Cur^.Mnu^.M[K + 1];
        S := '';
        For J := 1 To M^.Level Do S := S + '  ';
        If (M^.Flags And MF_SEP) <> 0 Then C1 := S + '----------'
        Else If (M^.Flags And MF_POPUP) <> 0 Then C1 := S + #31' ' + M^.Text
        Else C1 := S + '  ' + M^.Text;
        J := Pos(#9, C1);
        If J > 0 Then C1 := Copy(C1, 1, J - 1) + ' ' + Copy(C1, J + 1, 255);
        If (M^.Flags And (MF_SEP Or MF_POPUP)) = 0 Then C2 := IdText(M^.Id, M^.IdName);
        C3 := MenuOpt(M^.Flags);
      End;
    'S' :
      Begin
        C1 := IdText(Cur^.Str^.E[K + 1]^.Id, Cur^.Str^.E[K + 1]^.IdName);
        C2 := EdEsc(Cur^.Str^.E[K + 1]^.Text);
      End;
    'A' :
      Begin
        A := @Cur^.Acc^.A[K + 1];
        C1 := AccKeyText(A^.Key, A^.Flags);
        If (A^.Flags And FCONTROL) <> 0 Then C1 := 'Ctrl+' + C1;
        If (A^.Flags And FSHIFT) <> 0 Then C1 := 'Maj+' + C1;
        If (A^.Flags And FALT) <> 0 Then C1 := 'Alt+' + C1;
        C2 := IdText(A^.Id, A^.IdName);
        If (A^.Flags And FVIRTKEY) <> 0 Then C3 := 'VIRTKEY' Else C3 := 'ASCII';
        If (A^.Flags And FNOINVERT) <> 0 Then C3 := C3 + ' NOINVERT';
      End;
    'V' :
      Begin
        VerRow(Cur^.Ver, K, Kd, B, J);
        Case Kd Of
          0 :
            Begin
              C1 := VerField[B]; C2 := VerVal(Cur^.Ver, B);
            End;
          1 :
            Begin
              C1 := 'BLOCK "' + Cur^.Ver^.B[B].Lang + '"';
              If NumVal('0x' + Copy(Cur^.Ver^.B[B].Lang, 1, 4), V) Then C2 := LangName(V);
            End;
          2 :
            Begin
              C1 := '  ' + Cur^.Ver^.B[B].Key[J]; C2 := Cur^.Ver^.B[B].Val[J];
            End;
        Else
          Begin
            C1 := 'Translation'; C2 := TrText(Cur^.Ver);
          End;
        End;
      End;
  Else
    Begin
      O := K * 16;
      C1 := HexL(O, 6);
      S := '';
      For Q := O To MinI(Cur^.RawLen, O + 16) - 1 Do
      Begin
        C2 := C2 + HexL(Cur^.Raw^[Q], 2) + ' ';
        If (Cur^.Raw^[Q] >= 32) Then S := S + Chr(Cur^.Raw^[Q]) Else S := S + '.';
      End;
      C3 := S;
    End;
  End;
End;

Procedure DrawMenuPreview;
Var M : PMenu; K, X, Y, Top, SelTop, PX, PW, J, Ln, Y0 : LongInt; S : String; Fg : LongInt;
Begin
  M := Cur^.Mnu;
  Y0 := TitH + 4;
  FBar(EdX1, TitH, EdX2, TitH + 127, CLR_DARKCYAN);
  FBar(EdX1 + 6, Y0, EdX2 - 6, Y0 + 19, CLR_PALEGRAY);
  Edge(EdX1 + 6, Y0, EdX2 - 6, Y0 + 19, CLR_WHITE, CLR_DARKGRAY);
  { element de premier niveau qui contient la selection }
  SelTop := 0;
  For K := 1 To MinI(LCur + 1, M^.N) Do
    If M^.M[K].Level = 0 Then SelTop := K;
  X := EdX1 + 12; PX := X;
  ClipTo(EdX1 + 7, Y0, EdX2 - 7, TitH + 124);
  For K := 1 To M^.N Do
    If M^.M[K].Level = 0 Then
    Begin
      S := M^.M[K].Text;
      If (M^.M[K].Flags And MF_GRAYED) <> 0 Then Fg := CLR_DARKGRAY Else Fg := CLR_BLACK;
      If K = SelTop Then
      Begin
        FBar(X - 4, Y0 + 2, X + TextW(S) + 3, Y0 + 17, CLR_DARKBLUE);
        Fg := CLR_WHITE;
        PX := X - 4;
      End;
      OutMn(X, Y0 + 2, S, Fg, -99);
      X := X + TextW(S) + 16;
    End;
  If (SelTop > 0) And ((M^.M[SelTop].Flags And MF_POPUP) <> 0) Then
  Begin
    { rideau }
    PW := 120; Ln := 0;
    K := SelTop + 1;
    While (K <= M^.N) And (M^.M[K].Level > 0) Do
    Begin
      If M^.M[K].Level = 1 Then
      Begin
        PW := MaxI(PW, TextW(M^.M[K].Text) + 48);
        Inc(Ln);
      End;
      Inc(K);
    End;
    If PX + PW > EdX2 - 8 Then PX := EdX2 - 8 - PW;
    Y := Y0 + 20;
    FBar(PX, Y, PX + PW, Y + MinI(Ln, 6) * 16 + 4, CLR_PALEGRAY);
    Edge(PX, Y, PX + PW, Y + MinI(Ln, 6) * 16 + 4, CLR_WHITE, CLR_BLACK);
    K := SelTop + 1; J := 0;
    While (K <= M^.N) And (M^.M[K].Level > 0) And (J < 6) Do
    Begin
      If M^.M[K].Level = 1 Then
      Begin
        Y := Y0 + 22 + J * 16;
        If K - 1 = LCur Then FBar(PX + 2, Y, PX + PW - 2, Y + 15, CLR_DARKBLUE);
        If (M^.M[K].Flags And MF_SEP) <> 0 Then
        Begin
          HLine(PX + 4, PX + PW - 4, Y + 7, CLR_DARKGRAY); HLine(PX + 4, PX + PW - 4, Y + 8, CLR_WHITE);
        End
        Else
        Begin
          If K - 1 = LCur Then Fg := CLR_WHITE
          Else If (M^.M[K].Flags And MF_GRAYED) <> 0 Then Fg := CLR_DARKGRAY
          Else Fg := CLR_BLACK;
          If (M^.M[K].Flags And MF_CHECKED) <> 0 Then OutTxt(PX + 4, Y, #251, Fg, -99);
          S := M^.M[K].Text;
          Ln := Pos(#9, S);
          If Ln > 0 Then
          Begin
            OutTxt(PX + PW - 6 - 8 * (Length(S) - Ln), Y, Copy(S, Ln + 1, 40), Fg, -99);
            S := Copy(S, 1, Ln - 1);
          End;
          OutMn(PX + 16, Y, S, Fg, -99);
          If (M^.M[K].Flags And MF_POPUP) <> 0 Then OutTxt(PX + PW - 12, Y, #16, Fg, -99);
        End;
        Inc(J);
      End;
      Inc(K);
    End;
  End;
  ClipAll;
End;

Procedure DrawList;
Var Y0, K, R, Y, Fg, Bg, X1, X2, X3 : LongInt; C1, C2, C3, H1, H2, H3 : String;
Begin
  If ResKind(Cur) = 'M' Then DrawMenuPreview;
  Y0 := ListY0;
  X1 := EdX1 + 4;
  Case ResKind(Cur) Of
    'M' : Begin H1 := 'El'#130'ment'; H2 := 'Identificateur'; H3 := 'Options'; X2 := EdX1 + 200; X3 := EdX1 + 330; End;
    'S' : Begin H1 := 'Identificateur'; H2 := 'Texte'; H3 := ''; X2 := EdX1 + 130; X3 := EdX2; End;
    'A' : Begin H1 := 'Touche'; H2 := 'Commande'; H3 := 'Type'; X2 := EdX1 + 130; X3 := EdX1 + 270; End;
    'V' : Begin H1 := 'Champ'; H2 := 'Valeur'; H3 := ''; X2 := EdX1 + 150; X3 := EdX2; End;
  Else
    Begin H1 := 'Position'; H2 := 'Octets'; H3 := 'Texte'; X2 := EdX1 + 60; X3 := EdX1 + 60 + 48 * 8; End;
  End;
  FBar(EdX1, Y0, EdX2, Y0 + RowH - 1, CLR_PALEGRAY);
  Edge(EdX1, Y0, EdX2, Y0 + RowH - 1, CLR_WHITE, CLR_DARKGRAY);
  ClipTo(EdX1, Y0, EdX2, EdY2);
  OutTxt(X1, Y0 + 1, H1, CLR_BLACK, -99); OutTxt(X2, Y0 + 1, H2, CLR_BLACK, -99); OutTxt(X3, Y0 + 1, H3, CLR_BLACK, -99);
  FBar(EdX1, Y0 + RowH, EdX2, EdY2, CLR_WHITE);
  For R := 0 To ListVis - 1 Do
  Begin
    K := LTop + R;
    If K >= ListCount Then Break;
    Y := Y0 + RowH + R * RowH;
    Fg := CLR_BLACK; Bg := CLR_WHITE;
    ClipTo(EdX1, Y0, EdX2, EdY2);
    If K = LCur Then
    Begin
      If Focus = 1 Then Bg := CLR_DARKBLUE Else Bg := CLR_PALEGRAY;
      If Focus = 1 Then Fg := CLR_WHITE;
      FBar(EdX1, Y, EdX2, Y + RowH - 1, Bg);
    End;
    ListRow(K, C1, C2, C3);
    ClipTo(X1, Y, X2 - 4, Y + RowH - 1);
    OutTxt(X1, Y + 1, C1, Fg, -99);
    ClipTo(X2, Y, X3 - 4, Y + RowH - 1);
    If ResKind(Cur) = 'R' Then ClipTo(X2, Y, X3 - 1, Y + RowH - 1);
    OutTxt(X2, Y + 1, C2, Fg, -99);
    ClipTo(X3, Y, EdX2, Y + RowH - 1);
    OutTxt(X3, Y + 1, C3, Fg, -99);
  End;
  ClipAll;
  If ListCount = 0 Then OutTxt(EdX1 + 8, Y0 + RowH + 4, 'Liste vide : Inser pour ajouter.', CLR_DARKGRAY, CLR_WHITE);
End;

{ ---------- editeur d'images ---------- }

Const
  IToolName : Array[0..9] Of String[24] = ('Crayon', 'Ligne', 'Rectangle', 'Rectangle plein', 'Ellipse',
    'Ellipse pleine', 'Remplissage', 'Pipette', 'Gomme', 'Point chaud');
  IToolTxt : Array[0..9] Of String[3] = ('Cr', '/', #219#219, #219, 'O', 'Oo', 'Rp', 'Pi', 'Gm', '+');
  Preset : Array[0..47] Of LongInt = ($000000, $800000, $008000, $808000, $000080, $800080, $008080, $C0C0C0,
    $808080, $FF0000, $00FF00, $FFFF00, $0000FF, $FF00FF, $00FFFF, $FFFFFF, $FF8080, $FFC080, $FFFF80, $80FF80,
    $80FFFF, $8080FF, $FF80FF, $C0C0FF, $804000, $FF8000, $808040, $408000, $004080, $4040FF, $8000FF, $FF0080,
    $400000, $404000, $004000, $004040, $000040, $400040, $202020, $606060, $A0A0A0, $E0E0E0, $C08040, $40C080,
    $4080C0, $C04080, $80C040, $F0F0C0);

Function CurImg : PImgGrp;
Begin
  CurImg := Cur^.Img;
End;

Function IIm : LongInt;
Begin
  If ICur < 1 Then ICur := 1;
  If ICur > Cur^.Img^.N Then ICur := Cur^.Img^.N;
  IIm := ICur;
End;

Function IPanelX : LongInt;
Begin
  IPanelX := EdX2 - 168;
End;

Function IZoom : LongInt;
Var I : ^TImage; AW, AH, Z : LongInt;
Begin
  I := @Cur^.Img^.Im[IIm];
  If IZm > 0 Then
  Begin
    IZoom := IZm;
    Exit;
  End;
  AW := IPanelX - EdX1 - 16; AH := EdY2 - (TitH + 52) - 8;
  Z := MinI(AW Div MaxI(1, I^.W), AH Div MaxI(1, I^.H));
  If Z > 16 Then Z := 16;
  If Z < 1 Then Z := 1;
  IZoom := Z;
End;

Procedure ICanvas(Var X0, Y0 : LongInt);
Begin
  X0 := EdX1 + 8; Y0 := TitH + 52;
End;

{ couleur du code (indice, -1 transparent, -2 inverse) pour l'echantillon }
Function SwatchCol(Const I : TImage; C : LongInt) : LongInt;
Begin
  If C = -1 Then SwatchCol := -1
  Else If C = -2 Then SwatchCol := -2
  Else If I.Bpp <= 8 Then SwatchCol := IxCol(RgbIx(I.Pal[C And 255]))
  Else SwatchCol := IxCol(RgbIx(C));
End;

Procedure Swatch(X1, Y1, X2, Y2 : LongInt; Const I : TImage; C : LongInt);
Var Q : LongInt;
Begin
  Q := SwatchCol(I, C);
  If Q = -1 Then
  Begin
    FBar(X1, Y1, X2, Y2, CLR_WHITE);
    VLine((X1 + X2) Div 2, Y1, Y2, CLR_PALEGRAY); HLine(X1, X2, (Y1 + Y2) Div 2, CLR_PALEGRAY);
    OutBox(X1, Y1, X2, Y2, 'T', CLR_BLACK, -99, 1);
  End
  Else If Q = -2 Then
  Begin
    FBar(X1, Y1, X2, Y2, CLR_DARKPINK);
    OutBox(X1, Y1, X2, Y2, 'I', CLR_WHITE, -99, 1);
  End
  Else FBar(X1, Y1, X2, Y2, Q);
  Frame1(X1, Y1, X2, Y2, CLR_BLACK);
End;

Function IsIconLike : Boolean;
Begin
  IsIconLike := Cur^.Img^.Kind <> 1;
End;

{ case de la palette K : rectangle }
Function PalCells(Const I : TImage) : LongInt;
Begin
  If I.Bpp <= 8 Then PalCells := Pow2(I.Bpp) Else PalCells := 48;
End;

Procedure PalCell(Const I : TImage; K : LongInt; Var X1, Y1, X2, Y2 : LongInt);
Var PX, CS, Col : LongInt;
Begin
  PX := IPanelX + 4;
  If I.Bpp = 8 Then
  Begin
    CS := 10; Col := 16;
  End
  Else
  Begin
    CS := 20; Col := 8;
  End;
  X1 := PX + (K Mod Col) * CS; Y1 := TitH + 52 + (K Div Col) * CS;
  X2 := X1 + CS - 2; Y2 := Y1 + CS - 2;
End;

Function PalValue(Const I : TImage; K : LongInt) : LongInt;
Begin
  If I.Bpp <= 8 Then PalValue := K Else PalValue := Preset[K];
End;

Procedure DrawImageEd;
Var G : PImgGrp; I : ^TImage; X0, Y0, Zm, K, X, Y, X1, Y1, X2, Y2, PX, PY, N : LongInt; S : String;
Begin
  G := Cur^.Img;
  FBar(EdX1, TitH, EdX2, EdY2, CLR_PALEGRAY);
  If G^.N = 0 Then Exit;
  I := @G^.Im[IIm];
  { outils }
  X := EdX1 + 4;
  For K := 0 To 9 Do
  Begin
    If (K = 9) And (G^.Kind <> 3) And (G^.Kind <> 4) Then Break;
    ToolBtn(X, TitH + 3, 26, IToolTxt[K], ITool = K);
    X := X + 28;
  End;
  { onglets des images du groupe }
  X := EdX1 + 4;
  For K := 1 To G^.N Do
  Begin
    S := IStr(G^.Im[K].W) + 'x' + IStr(G^.Im[K].H);
    If G^.Kind <> 1 Then S := IStr(K);
    If K = ICur Then
    Begin
      FBar(X, TitH + 30, X + Length(S) * 8 + 7, TitH + 47, CLR_WHITE);
      Frame1(X, TitH + 30, X + Length(S) * 8 + 7, TitH + 47, CLR_BLACK);
    End
    Else Edge(X, TitH + 30, X + Length(S) * 8 + 7, TitH + 47, CLR_WHITE, CLR_DARKGRAY);
    OutTxt(X + 4, TitH + 31, S, CLR_BLACK, -99);
    X := X + Length(S) * 8 + 10;
    If X > IPanelX - 40 Then Break;
  End;
  { toile }
  Zm := IZoom;
  ICanvas(X0, Y0);
  ClipTo(EdX1, Y0, IPanelX - 6, EdY2);
  Frame1(X0 - 1, Y0 - 1, X0 + I^.W * Zm, Y0 + I^.H * Zm, CLR_BLACK);
  DrawImage(I^, X0, Y0, Zm, True);
  If OptGrid And (Zm >= 4) Then
  Begin
    For PX := 1 To I^.W - 1 Do VLine(X0 + PX * Zm - 1, Y0, Y0 + I^.H * Zm - 1, CLR_PALEGRAY);
    For PY := 1 To I^.H - 1 Do HLine(X0, X0 + I^.W * Zm - 1, Y0 + PY * Zm - 1, CLR_PALEGRAY);
  End;
  If (G^.Kind = 3) Or (G^.Kind = 4) Then
  Begin
    PX := X0 + I^.HotX * Zm + Zm Div 2; PY := Y0 + I^.HotY * Zm + Zm Div 2;
    HLine(PX - 4, PX + 4, PY, CLR_RED); VLine(PX, PY - 4, PY + 4, CLR_RED);
  End;
  ClipAll;
  { palette }
  N := PalCells(I^);
  For K := 0 To N - 1 Do
  Begin
    PalCell(I^, K, X1, Y1, X2, Y2);
    Swatch(X1, Y1, X2, Y2, I^, PalValue(I^, K));
  End;
  PalCell(I^, N - 1, X1, Y1, X2, Y2);
  Y := Y2 + 6;
  PX := IPanelX + 4;
  If IsIconLike Then
  Begin
    Swatch(PX, Y, PX + 30, Y + 17, I^, -1);
    Swatch(PX + 36, Y, PX + 66, Y + 17, I^, -2);
    OutTxt(PX + 72, Y + 1, 'T / I', CLR_BLACK, -99);
    Y := Y + 24;
  End;
  { couleurs choisies }
  OutTxt(PX, Y, 'Gauche', CLR_BLACK, -99); Swatch(PX + 56, Y, PX + 86, Y + 15, I^, IFg);
  OutTxt(PX + 92, Y, 'Dr.', CLR_BLACK, -99); Swatch(PX + 120, Y, PX + 150, Y + 15, I^, IBg);
  Y := Y + 22;
  S := IStr(I^.W) + ' x ' + IStr(I^.H) + ', ';
  If I^.Bpp <= 8 Then S := S + IStr(Pow2(I^.Bpp)) + ' coul.' Else S := S + IStr(I^.Bpp) + ' bits';
  OutTxt(PX, Y, S, CLR_BLACK, -99);
  Y := Y + 18;
  OutTxt(PX, Y, IToolName[ITool], CLR_DARKBLUE, -99);
  Y := Y + 20;
  { apercu en vraie grandeur (anime) }
  K := IIm;
  If AnimOn And (G^.N > 1) And (G^.Kind >= 4) Then K := 1 + AnimFrame Mod G^.N;
  ClipTo(PX, Y, EdX2 - 2, EdY2 - 2);
  FBar(PX, Y, PX + MinI(160, G^.Im[K].W + 3), Y + MinI(EdY2 - Y - 2, G^.Im[K].H + 3), CLR_DARKCYAN);
  DrawImage(G^.Im[K], PX + 2, Y + 2, 1, False);
  ClipAll;
End;

{ ---------- dessin general ---------- }

Procedure DrawEditor;
Var S : String;
Begin
  If Cur = Nil Then
  Begin
    EdTitle(AppName);
    FBar(EdX1, TitH, EdX2, EdY2, CLR_DARKCYAN);
    OutTxt(EdX1 + 20, TitH + 30, 'Choisissez une ressource dans l''arbre', CLR_WHITE, -99);
    OutTxt(EdX1 + 20, TitH + 50, 'ou cr'#130'ez-en une (menu Ressource).', CLR_WHITE, -99);
    Exit;
  End;
  S := TypeTitle(Cur^.RType, Cur^.TName) + ' : ' + ResName(Cur);
  If (Cur^.Lang <> 0) And (Cur^.RType <> RT_STRING) Then S := S + ' [' + LangName(Cur^.Lang) + ']';
  If (ResKind(Cur) = 'D') And (DTool > 0) Then S := S + ' - ajouter : ' + DKindName[DTool];
  EdTitle(S);
  { fond de l'editeur (rien ne reste de l'editeur precedent) }
  FBar(EdX1, TitH, EdX2, EdY2, CLR_PALEGRAY);
  Case ResKind(Cur) Of
    'D' : DrawDialogEd;
    'I' : DrawImageEd;
  Else
    DrawList;
  End;
End;

Procedure UpdateSb;
Var Mx : LongInt;
Begin
  If SbH = 0 Then Exit;
  Mx := MaxI(0, TrN - TrVis);
  If TrTop > Mx Then TrTop := Mx;
  Dummy := WinSendMsg(SbH, SBM_SETSCROLLBAR, TrTop, Mx Shl 16);
  Dummy := WinSendMsg(SbH, SBM_SETTHUMBSIZE, TrVis Or (MaxI(1, TrN) Shl 16), 0);
End;

Procedure BlitAll(Ps : LongInt);
Begin
  Blit(Ps, 0, 0, TreeW - SbW - 1, CliH - 1);
  Blit(Ps, TreeW - SbW, CliH - StatH, TreeW - 1, CliH - 1);
  Blit(Ps, TreeW, 0, CliW - 1, CliH - 1);
End;

Procedure DrawAll;
Var Ps : LongInt;
Begin
  If (Client = 0) Or (Scr = Nil) Then Exit;
  ClipAll;
  DrawTree;
  DrawEditor;
  DrawStatus;
  Ps := WinGetPS(Client);
  BlitAll(Ps);
  Dummy := WinReleasePS(Ps);
End;

Procedure PaintAll(H : LongInt);
Var Ps : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  Ps := WinBeginPaint(H, 0, LongInt(@Rc));
  If Scr <> Nil Then
  Begin
    ClipAll;
    DrawTree;
    DrawEditor;
    DrawStatus;
    BlitAll(Ps);
  End;
  Dummy := WinEndPaint(Ps);
End;

{ ==================================================================== }
{ Boites de proprietes                                                  }
{ ==================================================================== }

Var
  E1, E2, E3, E4, E5, E6, E7, E8 : LongInt;          { zones de saisie }
  K1, K2, K3, K4, K5, K6, K7, K8, K9, K10 : LongInt;  { cases a cocher }
  DLst : LongInt;

{ identificateur tape : nombre, symbole connu ou nouveau symbole }
Function ParseIdent(S : String; Var Id : LongInt; Var Nm : String) : Boolean;
Var K, V : LongInt;
Begin
  ParseIdent := False;
  S := Trim(S);
  If S = '' Then Exit;
  If NumVal(S, V) Then
  Begin
    Id := V; Nm := '';
    ParseIdent := True;
    Exit;
  End;
  For K := 1 To Length(S) Do
    If Not (UpCase(S[K]) In ['A'..'Z', '0'..'9', '_']) Then Exit;
  If S[1] In ['0'..'9'] Then Exit;
  K := SymFind(S);
  If K = 0 Then
  Begin
    SymSet(S, SymNextVal, 1);
    K := SymFind(S);
    HdrDirty := True;
  End;
  If K = 0 Then Exit;
  Id := SymVal[K]; Nm := SymName[K];
  ParseIdent := True;
End;

Function NumField(H : LongInt; Var V : LongInt) : Boolean;
Begin
  NumField := NumVal(Trim(CtlText(H)), V);
End;

Procedure Bad(Const S : String);
Begin
  Dummy := Ask(S, MB_OK Or MB_ERROR);
End;

{ saisie d'une valeur }
Function InputDialog(Const Title, Lbl : String; Var S : String) : Boolean;
Begin
  InputDialog := False;
  If Not DlgOpen(Title, 420, 124) Then Exit;
  DlgKind := 3;
  Dummy := DLabel(Lbl, 12, 10, 396);
  E1 := DEdit(12, 36, 396, 10, 255);
  SetText(E1, S);
  Dummy := WinSendMsg(E1, EM_SETSEL, 255 Shl 16, 0);
  DOkCancel;
  If DlgRun(E1) = ID_OK Then
  Begin
    S := CtlText(E1);
    InputDialog := True;
  End;
  DlgClose;
End;

Function Input2(Const Title, L1, L2 : String; Var S1, S2 : String) : Boolean;
Begin
  Input2 := False;
  If Not DlgOpen(Title, 440, 150) Then Exit;
  DlgKind := 3;
  Dummy := DLabel(L1, 12, 10, 120);
  E1 := DEdit(136, 10, 292, 10, 255);
  Dummy := DLabel(L2, 12, 40, 120);
  E2 := DEdit(136, 40, 292, 11, 255);
  SetText(E1, S1); SetText(E2, S2);
  DOkCancel;
  If DlgRun(E1) = ID_OK Then
  Begin
    S1 := CtlText(E1); S2 := CtlText(E2);
    Input2 := True;
  End;
  DlgClose;
End;

Procedure ChkBits(H : LongInt; Var St : LongInt; Bit : LongInt);
Begin
  If Checked(H) Then St := St Or Bit Else St := St And Not Bit;
End;

{ --- proprietes d'un controle --- }

Function CtlProps(Var C : TCtl) : Boolean;
Var Ok : Boolean; T : TCtl; V : LongInt; S : String;
Begin
  CtlProps := False;
  If Not DlgOpen('Propri'#130't'#130's du contr'#147'le', 540, 330) Then Exit;
  DlgKind := 20;
  Dummy := DLabel('~Texte :', 12, 10, 130); E1 := DEdit(144, 10, 384, 10, 127);
  Dummy := DLabel('~Identificateur :', 12, 38, 130); E2 := DEdit(144, 38, 150, 11, 39);
  Dummy := DLabel('C~lasse :', 306, 38, 72); E3 := DEdit(380, 38, 148, 12, 31);
  Dummy := DLabel('X :', 12, 66, 24); E4 := DEdit(40, 66, 64, 13, 6);
  Dummy := DLabel('Y :', 118, 66, 24); E5 := DEdit(146, 66, 64, 14, 6);
  Dummy := DLabel('Largeur :', 226, 66, 74); E6 := DEdit(302, 66, 64, 15, 6);
  Dummy := DLabel('Hauteur :', 384, 66, 74); E7 := DEdit(464, 66, 64, 16, 6);
  Dummy := DLabel('~Style :', 12, 94, 130); E8 := DEdit(144, 94, 150, 17, 12);
  S := CtlStyleNames(C.Cls, C.Style);
  If Length(S) > 64 Then S := Copy(S, 1, 61) + '...';
  Dummy := DLabel(S, 12, 120, 516);
  K1 := DCheck('~Visible', PBS_AUTOCHECKBOX, 12, 150, 140, 30);
  K2 := DCheck('~D'#130'sactiv'#130, PBS_AUTOCHECKBOX, 170, 150, 150, 31);
  K3 := DCheck('~Arr'#136't de tabulation', PBS_AUTOCHECKBOX, 330, 150, 200, 32);
  K4 := DCheck('~Groupe', PBS_AUTOCHECKBOX, 12, 174, 140, 33);
  K5 := DCheck('~Bordure', PBS_AUTOCHECKBOX, 170, 174, 150, 34);
  K6 := DCheck('D'#130'filement ~vertical', PBS_AUTOCHECKBOX, 330, 174, 200, 35);
  Dummy := DLabel('Ic'#147'nes et bitmaps : le texte est le nom de la ressource.', 12, 204, 516);
  Dummy := DLabel('Identificateur : nombre ou symbole (cr'#130#130' au besoin).', 12, 226, 516);
  If C.TextOrd >= 0 Then S := IStr(C.TextOrd) Else S := C.Text;
  SetText(E1, S);
  SetText(E2, IdText(C.Id, C.IdName));
  SetText(E3, ClsText(C));
  SetText(E4, IStr(C.X)); SetText(E5, IStr(C.Y)); SetText(E6, IStr(C.W)); SetText(E7, IStr(C.H));
  SetText(E8, Hex0x(C.Style));
  SetCheck(K1, (C.Style And WW_VISIBLE) <> 0); SetCheck(K2, (C.Style And WW_DISABLED) <> 0);
  SetCheck(K3, (C.Style And WW_TABSTOP) <> 0); SetCheck(K4, (C.Style And WW_GROUP) <> 0);
  SetCheck(K5, (C.Style And WW_BORDER) <> 0); SetCheck(K6, (C.Style And WW_VSCROLL) <> 0);
  DOkCancel;
  Repeat
    Ok := True;
    If DlgRun(E1) <> ID_OK Then Break;
    T := C;
    S := CtlText(E1);
    If ((T.Cls = CL_STATIC) And (((T.Style And $1F) = WSS_ICON) Or ((T.Style And $1F) = WSS_BITMAP))) And
       NumVal(S, V) Then
    Begin
      T.TextOrd := V; T.Text := '';
    End
    Else
    Begin
      T.TextOrd := -1; T.Text := S;
      If (T.Cls = CL_STATIC) And (((T.Style And $1F) = WSS_ICON) Or ((T.Style And $1F) = WSS_BITMAP)) Then
        T.TextOrd := -1;
    End;
    If Not ParseIdent(CtlText(E2), T.Id, T.IdName) Then
    Begin
      Bad('Identificateur invalide.');
      Ok := False;
    End;
    S := Trim(CtlText(E3));
    T.Cls := ClsOfName(S);
    If T.Cls = 0 Then T.ClsName := Copy(S, 1, 31) Else T.ClsName := '';
    If Ok And Not (NumField(E4, T.X) And NumField(E5, T.Y) And NumField(E6, T.W) And NumField(E7, T.H)) Then
    Begin
      Bad('Position ou taille invalide.');
      Ok := False;
    End;
    If Ok And Not NumField(E8, T.Style) Then
    Begin
      Bad('Style invalide (ex. 0x50010000).');
      Ok := False;
    End;
    If Ok Then
    Begin
      ChkBits(K1, T.Style, WW_VISIBLE); ChkBits(K2, T.Style, WW_DISABLED); ChkBits(K3, T.Style, WW_TABSTOP);
      ChkBits(K4, T.Style, WW_GROUP); ChkBits(K5, T.Style, WW_BORDER); ChkBits(K6, T.Style, WW_VSCROLL);
      C := T;
      CtlProps := True;
    End;
  Until Ok;
  DlgClose;
End;

{ --- proprietes d'un dialogue --- }

Function DlgProps(D : PDialog) : Boolean;
Var Ok : Boolean; T : TDialog; S : String;
Begin
  DlgProps := False;
  If Not DlgOpen('Propri'#130't'#130's du dialogue', 480, 320) Then Exit;
  DlgKind := 21;
  Dummy := DLabel('~Titre :', 12, 10, 110); E1 := DEdit(124, 10, 344, 10, 127);
  Dummy := DLabel('X :', 12, 38, 24); E4 := DEdit(40, 38, 56, 13, 6);
  Dummy := DLabel('Y :', 108, 38, 24); E5 := DEdit(136, 38, 56, 14, 6);
  Dummy := DLabel('Largeur :', 204, 38, 72); E6 := DEdit(278, 38, 56, 15, 6);
  Dummy := DLabel('Hauteur :', 344, 38, 72); E7 := DEdit(412, 38, 56, 16, 6);
  Dummy := DLabel('~Police :', 12, 66, 110); E2 := DEdit(124, 66, 200, 11, 31);
  Dummy := DLabel('Taille :', 336, 66, 64); E3 := DEdit(412, 66, 56, 12, 4);
  Dummy := DLabel('~Menu :', 12, 94, 110); E8 := DEdit(124, 94, 120, 17, 31);
  Dummy := DLabel('C~lasse :', 256, 94, 64);
  K9 := DEdit(328, 94, 140, 18, 31);
  Dummy := DLabel('~Style :', 12, 122, 110); K10 := DEdit(124, 122, 120, 19, 12);
  K1 := DCheck('~Barre de titre', PBS_AUTOCHECKBOX, 12, 152, 150, 30);
  K2 := DCheck('Menu s~yst'#138'me', PBS_AUTOCHECKBOX, 168, 152, 150, 31);
  K3 := DCheck('Cadre ~modal', PBS_AUTOCHECKBOX, 324, 152, 150, 32);
  K4 := DCheck('~Redimensionnable', PBS_AUTOCHECKBOX, 12, 176, 150, 33);
  K5 := DCheck('~Centr'#130, PBS_AUTOCHECKBOX, 168, 176, 150, 34);
  K6 := DCheck('DIALOG~EX', PBS_AUTOCHECKBOX, 324, 176, 150, 35);
  SetText(E1, D^.Caption);
  SetText(E4, IStr(D^.X)); SetText(E5, IStr(D^.Y)); SetText(E6, IStr(D^.W)); SetText(E7, IStr(D^.H));
  SetText(E2, D^.FontName); SetText(E3, IStr(D^.FontSize));
  If D^.MenuOrd >= 0 Then SetText(E8, IStr(D^.MenuOrd)) Else SetText(E8, D^.MenuName);
  SetText(K9, D^.ClassName);
  SetText(K10, Hex0x(D^.Style));
  SetCheck(K1, (D^.Style And WW_CAPTION) = WW_CAPTION); SetCheck(K2, (D^.Style And WW_SYSMENU) <> 0);
  SetCheck(K3, (D^.Style And DS_MODALFRAME) <> 0); SetCheck(K4, (D^.Style And WW_THICKFRAME) <> 0);
  SetCheck(K5, (D^.Style And DS_CENTER) <> 0); SetCheck(K6, D^.Ex);
  DOkCancel;
  Repeat
    Ok := True;
    If DlgRun(E1) <> ID_OK Then Break;
    T := D^;
    T.Caption := CtlText(E1);
    If Not (NumField(E4, T.X) And NumField(E5, T.Y) And NumField(E6, T.W) And NumField(E7, T.H)) Or
       (T.W < 8) Or (T.H < 8) Then
    Begin
      Bad('Position ou taille invalide.');
      Ok := False;
    End;
    T.FontName := Copy(CtlText(E2), 1, 31);
    If Ok And Not NumField(E3, T.FontSize) Then T.FontSize := 8;
    S := Trim(CtlText(E8));
    If (S <> '') And NumVal(S, T.MenuOrd) Then T.MenuName := ''
    Else
    Begin
      T.MenuOrd := -1; T.MenuName := Copy(S, 1, 31);
    End;
    T.ClassName := Copy(Trim(CtlText(K9)), 1, 31);
    If Ok And Not NumField(K10, T.Style) Then
    Begin
      Bad('Style invalide.');
      Ok := False;
    End;
    If Ok Then
    Begin
      If Checked(K1) Then T.Style := T.Style Or WW_CAPTION Else T.Style := T.Style And Not WW_CAPTION;
      ChkBits(K2, T.Style, WW_SYSMENU); ChkBits(K3, T.Style, DS_MODALFRAME); ChkBits(K4, T.Style, WW_THICKFRAME);
      ChkBits(K5, T.Style, DS_CENTER);
      If T.FontName <> '' Then T.Style := T.Style Or DS_SETFONT Else T.Style := T.Style And Not DS_SETFONT;
      T.Ex := Checked(K6);
      D^ := T;
      DlgProps := True;
    End;
  Until Ok;
  DlgClose;
End;

{ --- element de menu --- }

Function TabToEsc(Const S : String) : String;
Var K : LongInt; R : String;
Begin
  R := '';
  For K := 1 To Length(S) Do
    If S[K] = #9 Then R := R + '\t' Else R := R + S[K];
  TabToEsc := R;
End;

Function EscToTab(Const S : String) : String;
Var K : LongInt; R : String;
Begin
  R := '';
  K := 1;
  While K <= Length(S) Do
  Begin
    If (S[K] = '\') And (K < Length(S)) And (S[K + 1] = 't') Then
    Begin
      R := R + #9;
      Inc(K);
    End
    Else R := R + S[K];
    Inc(K);
  End;
  EscToTab := R;
End;

Function MItemProps(Var M : TMItem) : Boolean;
Var Ok : Boolean; T : TMItem;
Begin
  MItemProps := False;
  If Not DlgOpen('El'#130'ment de menu', 460, 250) Then Exit;
  DlgKind := 22;
  Dummy := DLabel('~Texte :', 12, 10, 132); E1 := DEdit(146, 10, 302, 10, 79);
  Dummy := DLabel('(&& : lettre soulign'#130'e, \t : raccourci '#133' droite)', 12, 34, 436);
  Dummy := DLabel('~Identificateur :', 12, 60, 132); E2 := DEdit(146, 60, 140, 11, 39);
  K1 := DCheck('~Sous-menu', PBS_AUTOCHECKBOX, 12, 92, 140, 30);
  K2 := DCheck('S'#130'~parateur', PBS_AUTOCHECKBOX, 160, 92, 140, 31);
  K3 := DCheck('~Gris'#130, PBS_AUTOCHECKBOX, 308, 92, 140, 32);
  K4 := DCheck('~Inactif', PBS_AUTOCHECKBOX, 12, 116, 140, 33);
  K5 := DCheck('~Coch'#130, PBS_AUTOCHECKBOX, 160, 116, 140, 34);
  K6 := DCheck('~Aide (droite)', PBS_AUTOCHECKBOX, 308, 116, 140, 35);
  K7 := DCheck('~Nouvelle colonne', PBS_AUTOCHECKBOX, 12, 140, 152, 36);
  K8 := DCheck('Colonne et ~barre', PBS_AUTOCHECKBOX, 170, 140, 160, 37);
  SetText(E1, TabToEsc(M.Text));
  If (M.Flags And (MF_POPUP Or MF_SEP)) = 0 Then SetText(E2, IdText(M.Id, M.IdName));
  SetCheck(K1, (M.Flags And MF_POPUP) <> 0); SetCheck(K2, (M.Flags And MF_SEP) <> 0);
  SetCheck(K3, (M.Flags And MF_GRAYED) <> 0); SetCheck(K4, (M.Flags And MF_DISABLED) <> 0);
  SetCheck(K5, (M.Flags And MF_CHECKED) <> 0); SetCheck(K6, (M.Flags And MF_HELP) <> 0);
  SetCheck(K7, (M.Flags And MF_MENUBREAK) <> 0); SetCheck(K8, (M.Flags And MF_MENUBARBREAK) <> 0);
  DOkCancel;
  Repeat
    Ok := True;
    If DlgRun(E1) <> ID_OK Then Break;
    T := M;
    T.Text := Copy(EscToTab(CtlText(E1)), 1, 79);
    ChkBits(K1, T.Flags, MF_POPUP); ChkBits(K2, T.Flags, MF_SEP); ChkBits(K3, T.Flags, MF_GRAYED);
    ChkBits(K4, T.Flags, MF_DISABLED); ChkBits(K5, T.Flags, MF_CHECKED); ChkBits(K6, T.Flags, MF_HELP);
    ChkBits(K7, T.Flags, MF_MENUBREAK); ChkBits(K8, T.Flags, MF_MENUBARBREAK);
    If (T.Flags And (MF_POPUP Or MF_SEP)) = 0 Then
    Begin
      If Not ParseIdent(CtlText(E2), T.Id, T.IdName) Then
      Begin
        Bad('Identificateur de commande invalide.');
        Ok := False;
      End;
    End
    Else
    Begin
      T.Id := 0; T.IdName := '';
      If (T.Flags And MF_SEP) <> 0 Then T.Text := '';
    End;
    If Ok Then
    Begin
      M := T;
      MItemProps := True;
    End;
  Until Ok;
  DlgClose;
End;

{ --- chaine --- }

Function StrProps(Var Id : LongInt; Var Nm, Txt : String) : Boolean;
Var Ok : Boolean; I : LongInt; N : String;
Begin
  StrProps := False;
  If Not DlgOpen('Cha'#140'ne', 520, 150) Then Exit;
  DlgKind := 23;
  Dummy := DLabel('~Identificateur :', 12, 10, 132); E1 := DEdit(146, 10, 150, 10, 39);
  Dummy := DLabel('~Texte :', 12, 40, 132); E2 := DEdit(146, 40, 362, 11, 255);
  Dummy := DLabel('(\n : fin de ligne, \t : tabulation)', 12, 66, 400);
  SetText(E1, IdText(Id, Nm));
  SetText(E2, EdEsc(Txt));
  DOkCancel;
  Repeat
    Ok := True;
    If DlgRun(E2) <> ID_OK Then Break;
    If Not ParseIdent(CtlText(E1), I, N) Or (I < 0) Or (I > 65535) Then
    Begin
      Bad('Identificateur invalide (0 '#133' 65535).');
      Ok := False;
    End
    Else
    Begin
      Id := I; Nm := N;
      Txt := EdUnEsc(CtlText(E2));
      StrProps := True;
    End;
  Until Ok;
  DlgClose;
End;

{ --- accelerateur --- }

Function AccKeyParse(S : String; Virt : Boolean; Var Key : LongInt; Var Ctl : Boolean) : Boolean;
Var V : LongInt; U : String;
Begin
  AccKeyParse := True;
  Ctl := False;
  S := Trim(S);
  If (Length(S) >= 2) And (S[1] = '"') And (S[Length(S)] = '"') Then S := Copy(S, 2, Length(S) - 2);
  U := UpStr(S);
  If (Length(S) = 2) And (S[1] = '^') Then
  Begin
    If Virt Then Key := Ord(UpCase(S[2])) Else Key := Ord(UpCase(S[2])) - 64;
    Ctl := True;
  End
  Else If Length(S) = 1 Then
  Begin
    If Virt Then Key := Ord(UpCase(S[1])) Else Key := Ord(S[1]);
  End
  Else If VkValue(U, V) Then Key := V
  Else If NumVal(S, V) Then Key := V
  Else AccKeyParse := False;
End;

Function AccProps(Var A : TAcc) : Boolean;
Var Ok, Ctl : Boolean; T : TAcc; S : String;
Begin
  AccProps := False;
  If Not DlgOpen('Acc'#130'l'#130'rateur', 440, 220) Then Exit;
  DlgKind := 24;
  Dummy := DLabel('~Touche :', 12, 10, 120); E1 := DEdit(134, 10, 120, 10, 20);
  Dummy := DLabel('(A, ^C, VK_F1, 65...)', 262, 10, 170);
  Dummy := DLabel('~Commande :', 12, 40, 120); E2 := DEdit(134, 40, 150, 11, 39);
  K1 := DCheck('C~trl', PBS_AUTOCHECKBOX, 12, 74, 100, 30);
  K2 := DCheck('~Maj', PBS_AUTOCHECKBOX, 120, 74, 100, 31);
  K3 := DCheck('~Alt', PBS_AUTOCHECKBOX, 228, 74, 100, 32);
  K4 := DCheck('Touche ~virtuelle (VIRTKEY)', PBS_AUTOCHECKBOX, 12, 100, 260, 33);
  K5 := DCheck('~Sans inversion (NOINVERT)', PBS_AUTOCHECKBOX, 12, 124, 260, 34);
  S := AccKeyText(A.Key, A.Flags);
  SetText(E1, S);
  SetText(E2, IdText(A.Id, A.IdName));
  SetCheck(K1, (A.Flags And FCONTROL) <> 0); SetCheck(K2, (A.Flags And FSHIFT) <> 0);
  SetCheck(K3, (A.Flags And FALT) <> 0); SetCheck(K4, (A.Flags And FVIRTKEY) <> 0);
  SetCheck(K5, (A.Flags And FNOINVERT) <> 0);
  DOkCancel;
  Repeat
    Ok := True;
    If DlgRun(E1) <> ID_OK Then Break;
    T := A;
    T.Flags := 0;
    ChkBits(K1, T.Flags, FCONTROL); ChkBits(K2, T.Flags, FSHIFT); ChkBits(K3, T.Flags, FALT);
    ChkBits(K4, T.Flags, FVIRTKEY); ChkBits(K5, T.Flags, FNOINVERT);
    If Not AccKeyParse(CtlText(E1), (T.Flags And FVIRTKEY) <> 0, T.Key, Ctl) Then
    Begin
      Bad('Touche invalide.');
      Ok := False;
    End
    Else If Ctl And ((T.Flags And FVIRTKEY) <> 0) Then T.Flags := T.Flags Or FCONTROL;
    If Ok And Not ParseIdent(CtlText(E2), T.Id, T.IdName) Then
    Begin
      Bad('Commande invalide.');
      Ok := False;
    End;
    If Ok Then
    Begin
      A := T;
      AccProps := True;
    End;
  Until Ok;
  DlgClose;
End;

{ --- proprietes d'une ressource : nom, langue, memoire --- }

Function ResProps(R : PRes) : Boolean;
Var Ok : Boolean; K, Id, L : LongInt; Nm, S : String;
Begin
  ResProps := False;
  If Not DlgOpen('Propri'#130't'#130's de la ressource', 460, 330) Then Exit;
  DlgKind := 27;
  Dummy := DLabel('Type : ' + TypeKw(R), 12, 10, 436);
  Dummy := DLabel('~Nom ou num'#130'ro :', 12, 36, 130); E1 := DEdit(144, 36, 200, 10, 63);
  Dummy := DLabel('~Langue :', 12, 64, 130);
  DLst := DList(144, 64, 304, 120, 11);
  For K := 1 To NLang Do LAdd(DLst, LangNm[K] + ' (' + HexL(LangId[K], 4) + ')');
  K1 := DCheck('~PRELOAD', PBS_AUTOCHECKBOX, 12, 196, 140, 30);
  K2 := DCheck('~MOVEABLE', PBS_AUTOCHECKBOX, 160, 196, 140, 31);
  K3 := DCheck('P~URE', PBS_AUTOCHECKBOX, 12, 220, 140, 32);
  K4 := DCheck('~DISCARDABLE', PBS_AUTOCHECKBOX, 160, 220, 160, 33);
  Dummy := DLabel('Nom : un nombre, un symbole ou "TEXTE" (nom en cha'#140'ne).', 12, 250, 444);
  If R^.Id < 0 Then SetText(E1, '"' + R^.Name + '"') Else SetText(E1, IdText(R^.Id, R^.Name));
  If R^.RType = RT_STRING Then Dummy := WinEnableWindow(E1, 0);
  K := LangIx(R^.Lang);
  If K > 0 Then LSetSel(DLst, K - 1);
  SetCheck(K1, (R^.Mem And $40) <> 0); SetCheck(K2, (R^.Mem And $10) <> 0);
  SetCheck(K3, (R^.Mem And $20) <> 0); SetCheck(K4, (R^.Mem And $1000) <> 0);
  DOkCancel;
  Repeat
    Ok := True;
    If DlgRun(E1) <> ID_OK Then Break;
    S := Trim(CtlText(E1));
    Id := R^.Id; Nm := R^.Name;
    If R^.RType <> RT_STRING Then
    Begin
      If (Length(S) >= 2) And (S[1] = '"') And (S[Length(S)] = '"') Then
      Begin
        Id := -1; Nm := UpStr(Copy(S, 2, Length(S) - 2));
        If Nm = '' Then Ok := False;
      End
      Else If Not ParseIdent(S, Id, Nm) Then
      Begin
        If S <> '' Then
        Begin
          Id := -1; Nm := UpStr(S);
        End
        Else Ok := False;
      End;
      If Not Ok Then Bad('Nom invalide.');
    End;
    If Ok Then
    Begin
      K := LSel(DLst);
      If (K >= 0) And (K < NLang) Then L := LangId[K + 1] Else L := R^.Lang;
      Snap(R);
      R^.Id := Id; R^.Name := Copy(Nm, 1, 63); R^.Lang := L;
      ChkBits(K1, R^.Mem, $40); ChkBits(K2, R^.Mem, $10); ChkBits(K3, R^.Mem, $20);
      If Checked(K4) Then R^.Mem := R^.Mem Or $1000 Else R^.Mem := R^.Mem And Not $1000;
      ResProps := True;
    End;
  Until Ok;
  DlgClose;
End;

{ --- taille et couleurs d'une image --- }

Function ImgSizeDlg(Const Title : String; Var W, H, Bpp : LongInt; AskBpp : Boolean) : Boolean;
Var Ok : Boolean; V1, V2 : LongInt;
Begin
  ImgSizeDlg := False;
  If Not DlgOpen(Title, 400, 230) Then Exit;
  DlgKind := 28;
  Dummy := DLabel('~Largeur :', 12, 10, 100); E1 := DEdit(116, 10, 70, 10, 5);
  Dummy := DLabel('~Hauteur :', 200, 10, 90); E2 := DEdit(294, 10, 70, 11, 5);
  K1 := DCheck('~2 couleurs', PBS_AUTORADIOBUTTON Or WS_GROUP, 12, 44, 170, 30);
  K2 := DCheck('~16 couleurs', PBS_AUTORADIOBUTTON, 12, 66, 170, 31);
  K3 := DCheck('~256 couleurs', PBS_AUTORADIOBUTTON, 12, 88, 170, 32);
  K4 := DCheck('~24 bits', PBS_AUTORADIOBUTTON, 200, 44, 170, 33);
  K5 := DCheck('~32 bits (alpha)', PBS_AUTORADIOBUTTON, 200, 66, 170, 34);
  SetText(E1, IStr(W)); SetText(E2, IStr(H));
  Case Bpp Of
    1 : SetCheck(K1, True);
    8 : SetCheck(K3, True);
    24 : SetCheck(K4, True);
    32 : SetCheck(K5, True);
  Else
    SetCheck(K2, True);
  End;
  If Not AskBpp Then
  Begin
    Dummy := WinEnableWindow(K1, 0); Dummy := WinEnableWindow(K2, 0); Dummy := WinEnableWindow(K3, 0);
    Dummy := WinEnableWindow(K4, 0); Dummy := WinEnableWindow(K5, 0);
  End;
  DOkCancel;
  Repeat
    Ok := True;
    If DlgRun(E1) <> ID_OK Then Break;
    If Not (NumField(E1, V1) And NumField(E2, V2)) Or (V1 < 1) Or (V2 < 1) Or (V1 > 512) Or (V2 > 512) Then
    Begin
      Bad('Taille invalide (1 '#133' 512).');
      Ok := False;
    End
    Else
    Begin
      W := V1; H := V2;
      If Checked(K1) Then Bpp := 1
      Else If Checked(K3) Then Bpp := 8
      Else If Checked(K4) Then Bpp := 24
      Else If Checked(K5) Then Bpp := 32
      Else Bpp := 4;
      ImgSizeDlg := True;
    End;
  Until Ok;
  DlgClose;
End;

{ choix d'une couleur RGB (editeur d'images 24/32 bits et palette) }
Function ColorDlg(Var C : LongInt) : Boolean;
Var S : String; V : LongInt;
Begin
  ColorDlg := False;
  S := HexL(C And $FFFFFF, 6);
  If Not InputDialog('Couleur', 'Couleur RRGGBB en hexad'#130'cimal :', S) Then Exit;
  S := Trim(S);
  If (S <> '') And (S[1] = '#') Then Delete(S, 1, 1);
  If NumVal('0x' + S, V) And (V >= 0) And (V <= $FFFFFF) Then
  Begin
    C := V;
    ColorDlg := True;
  End
  Else Bad('Couleur invalide.');
End;

{ --- nouvelle ressource : type nomme ou numerique --- }

Function AskTypeName(Var T : LongInt; Var TN : String) : Boolean;
Var S : String; V : LongInt;
Begin
  AskTypeName := False;
  S := 'MONTYPE';
  If Not InputDialog('Ressource personnalis'#130'e', 'Nom du type (ou num'#130'ro) :', S) Then Exit;
  S := UpStr(Trim(S));
  If S = '' Then Exit;
  If NumVal(S, V) And (V > 0) And (V < 65536) Then
  Begin
    T := V; TN := '';
  End
  Else
  Begin
    T := 0; TN := Copy(S, 1, 31);
  End;
  AskTypeName := True;
End;

{ ==================================================================== }
{ Operations des editeurs                                               }
{ ==================================================================== }

Var
  ClipMI : Array[1..64] Of TMItem;
  ClipMIN : LongInt;
  ClipStrId : LongInt;
  ClipStrNm : String[31];
  ClipStrTx : String;
  ClipStrOk : Boolean;
  ClipAcc : TAcc;
  ClipAccOk : Boolean;

Procedure Status(Const S : String);
Begin
  StatMsg := S;
End;

Procedure Refresh;
Begin
  TreeBuild;
  UpdateSb;
  DrawAll;
End;

{ ouvre une ressource dans l'editeur }
Procedure OpenRes(R : PRes);
Var K : LongInt; I : ^TImage;
Begin
  If R <> Cur Then
  Begin
    Cur := R;
    For K := 1 To MaxCtl Do DSel[K] := False;
    DTool := 0; DDrag := 0; DOx := 0; DOy := 0;
    LTop := 0; LCur := 0;
    ICur := 1; IDrag := 0; AnimFrame := 0;
    If (R <> Nil) And (R^.Img <> Nil) And (R^.Img^.N > 0) Then
    Begin
      I := @R^.Img^.Im[1];
      If I^.Bpp <= 8 Then
      Begin
        IFg := PalNear(I^, 0); IBg := PalNear(I^, $FFFFFF);
      End
      Else
      Begin
        IFg := 0; IBg := $FFFFFF;
      End;
      If R^.Img^.Kind <> 1 Then IBg := -1;
    End;
  End;
  HistAdd(R);
  If R <> Nil Then
  Begin
    TreeBuild;
    K := RowOf(R);
    If K >= 0 Then
    Begin
      TrSel := K;
      If TrSel < TrTop Then TrTop := TrSel;
      If TrSel >= TrTop + TrVis Then TrTop := TrSel - TrVis + 1;
    End;
  End;
End;

{ ---------- dialogue ---------- }

Function SnapV(V : LongInt) : LongInt;
Begin
  If OptSnap And (OptGridStep > 1) Then
  Begin
    If V >= 0 Then SnapV := ((V + OptGridStep Div 2) Div OptGridStep) * OptGridStep
    Else SnapV := -(((-V + OptGridStep Div 2) Div OptGridStep) * OptGridStep);
  End
  Else SnapV := V;
End;

Function DlgNextId(D : PDialog) : LongInt;
Var K, V : LongInt;
Begin
  V := 1000;
  For K := 1 To D^.N Do
    If (D^.C[K].Id >= V) And (D^.C[K].Id < 30000) Then V := D^.C[K].Id + 1;
  DlgNextId := V;
End;

Function FirstIconName(Var Ord_ : LongInt) : String;
Var K : LongInt;
Begin
  FirstIconName := 'ICONE'; Ord_ := -1;
  For K := 1 To NRes Do
    If Res[K]^.RType = RT_GROUP_ICON Then
    Begin
      If Res[K]^.Id < 0 Then FirstIconName := Res[K]^.Name
      Else
      Begin
        FirstIconName := '';
        Ord_ := Res[K]^.Id;
      End;
      Exit;
    End;
End;

{ ajoute un controle de la sorte Kd (1..12) en (X, Y) unites de dialogue }
Procedure DAddCtl(Kd, X, Y : LongInt);
Var D : PDialog; C : ^TCtl; K, O : LongInt; S : String;
Begin
  D := Cur^.Dlg;
  If D^.N >= MaxCtl Then
  Begin
    Status('Trop de contr'#147'les dans ce dialogue.');
    Exit;
  End;
  Snap(Cur);
  Inc(D^.N);
  C := @D^.C[D^.N];
  Case Kd Of
    1 : CtlSet(C^, CL_BUTTON, 'Bouton', 0, X, Y, 50, 14, WW_TABSTOP);
    2 : CtlSet(C^, CL_BUTTON, 'OK', 0, X, Y, 50, 14, BS_DEFPUSHBUTTON Or WW_TABSTOP);
    3 : CtlSet(C^, CL_BUTTON, 'Case', 0, X, Y, 64, 10, BS_AUTOCHECKBOX Or WW_TABSTOP);
    4 : CtlSet(C^, CL_BUTTON, 'Option', 0, X, Y, 64, 10, BS_AUTORADIOBUTTON);
    5 : CtlSet(C^, CL_BUTTON, 'Groupe', 0, X, Y, 100, 50, BS_GROUPBOX);
    6 : CtlSet(C^, CL_STATIC, 'Texte', 0, X, Y, 60, 8, 0);
    7 : CtlSet(C^, CL_EDIT, '', 0, X, Y, 80, 12, $80 Or WW_BORDER Or WW_TABSTOP);   { ES_AUTOHSCROLL }
    8 : CtlSet(C^, CL_LISTBOX, '', 0, X, Y, 80, 48, LBS_NOTIFY Or WW_BORDER Or WW_VSCROLL Or WW_TABSTOP);
    9 : CtlSet(C^, CL_COMBOBOX, '', 0, X, Y, 80, 60, CBS_DROPDOWNLIST Or WW_VSCROLL Or WW_TABSTOP);
    10 : CtlSet(C^, CL_SCROLLBAR, '', 0, X, Y, 80, 10, 0);
    11 :
      Begin
        S := FirstIconName(O);
        CtlSet(C^, CL_STATIC, S, 0, X, Y, 0, 0, WSS_ICON);
        C^.TextOrd := O;
        If O >= 0 Then C^.Text := '';
      End;
  Else
    Begin
      CtlSet(C^, 0, '', 0, X, Y, 60, 20, WW_TABSTOP);
      C^.ClsName := 'MACLASSE';
    End;
  End;
  If (Kd = 6) Or (Kd = 5) Or (Kd = 11) Then C^.Id := -1 Else C^.Id := DlgNextId(D);
  For K := 1 To MaxCtl Do DSel[K] := False;
  DSel[D^.N] := True;
  Status(DKindName[Kd] + ' ajout'#130'(e).');
End;

Procedure DDeleteSel;
Var D : PDialog; K, J : LongInt;
Begin
  D := Cur^.Dlg;
  If DSelCount = 0 Then Exit;
  Snap(Cur);
  J := 0;
  For K := 1 To D^.N Do
    If Not DSel[K] Then
    Begin
      Inc(J);
      D^.C[J] := D^.C[K];
    End;
  D^.N := J;
  For K := 1 To MaxCtl Do DSel[K] := False;
End;

Procedure DSelectAll(On : Boolean);
Var K : LongInt;
Begin
  For K := 1 To MaxCtl Do DSel[K] := On And (K <= Cur^.Dlg^.N);
End;

{ alignement et taille sur le premier controle choisi }
Procedure DAlign(Cmd : LongInt);
Var D : PDialog; K, F : LongInt; A : ^TCtl;
Begin
  D := Cur^.Dlg;
  F := DFirstSel;
  If F = 0 Then Exit;
  If (DSelCount < 2) And Not ((Cmd = cmCenterH) Or (Cmd = cmCenterV)) Then
  Begin
    Status('Choisissez au moins deux contr'#147'les (Maj+clic).');
    Exit;
  End;
  Snap(Cur);
  A := @D^.C[F];
  For K := 1 To D^.N Do
    If DSel[K] Then
      Case Cmd Of
        cmAlignL : D^.C[K].X := A^.X;
        cmAlignR : D^.C[K].X := A^.X + A^.W - D^.C[K].W;
        cmAlignT : D^.C[K].Y := A^.Y;
        cmAlignB : D^.C[K].Y := A^.Y + A^.H - D^.C[K].H;
        cmCenterH : D^.C[K].X := (D^.W - D^.C[K].W) Div 2;
        cmCenterV : D^.C[K].Y := (D^.H - D^.C[K].H) Div 2;
        cmSameW : D^.C[K].W := A^.W;
        cmSameH : D^.C[K].H := A^.H;
      End;
End;

{ ordre de tabulation : deplace le controle choisi dans la liste }
Procedure DTabMove(Dir : LongInt);
Var D : PDialog; K, J : LongInt; T : TCtl;
Begin
  D := Cur^.Dlg;
  K := DFirstSel;
  If (K = 0) Or (DSelCount <> 1) Then Exit;
  J := K + Dir;
  If (J < 1) Or (J > D^.N) Then Exit;
  Snap(Cur);
  T := D^.C[K]; D^.C[K] := D^.C[J]; D^.C[J] := T;
  DSel[K] := False; DSel[J] := True;
  ShowTab := True;
  Status('Ordre de tabulation : ' + IStr(J) + ' sur ' + IStr(D^.N));
End;

Procedure DCtlProps(K : LongInt);
Var T : TCtl;
Begin
  T := Cur^.Dlg^.C[K];
  If CtlProps(T) Then
  Begin
    Snap(Cur);
    Cur^.Dlg^.C[K] := T;
  End;
End;

Procedure DDlgProps;
Var T : PDialog;
Begin
  T := DlgNew;
  T^ := Cur^.Dlg^;
  If DlgProps(T) Then
  Begin
    Snap(Cur);
    Cur^.Dlg^ := T^;
  End;
  FreeMem(T, SizeOf(TDialog));
End;

{ ---------- essai d'un dialogue dans une vraie fenetre de PM ---------- }

{ & -> ~ pour les textes de PM (&& -> &) }
Function AmpTilde(Const S : String) : String;
Var K : LongInt; R : String;
Begin
  R := '';
  K := 1;
  While K <= Length(S) Do
  Begin
    If (S[K] = '&') And (K < Length(S)) And (S[K + 1] = '&') Then
    Begin
      R := R + '&';
      Inc(K);
    End
    Else If S[K] = '&' Then R := R + '~'
    Else R := R + S[K];
    Inc(K);
  End;
  AmpTilde := R;
End;

Var
  TestLbl : LongInt;

Procedure TestDialog;
Var D : PDialog; K, X, Y, W, H, St, Cls, R, T : LongInt; C : ^TCtl; S : String;
Begin
  D := Cur^.Dlg;
  If Not DlgOpen('Essai : ' + D^.Caption, MaxI(120, D^.W * 2), MaxI(60, D^.H * 2) + 22) Then Exit;
  DlgKind := 10;
  For K := 1 To D^.N Do
  Begin
    C := @D^.C[K];
    X := C^.X * 2; Y := C^.Y * 2; W := MaxI(4, C^.W * 2); H := MaxI(4, C^.H * 2);
    St := 0; Cls := WC_STATIC;
    If C^.TextOrd >= 0 Then S := '' Else S := C^.Text;
    S := AmpTilde(S);
    Case C^.Cls Of
      CL_BUTTON :
        Begin
          Cls := WC_BUTTON;
          T := C^.Style And $F;
          Case T Of
            1 : St := PBS_PUSHBUTTON Or PBS_DEFAULT;
            2, 3 : St := PBS_AUTOCHECKBOX;
            4, 9 : St := PBS_AUTORADIOBUTTON;
            5, 6 : St := PBS_AUTO3STATE;
            7 :
              Begin
                Cls := WC_STATIC; St := SS_GROUPBOX;
              End;
          Else
            St := PBS_PUSHBUTTON;
          End;
        End;
      CL_STATIC :
        Begin
          T := C^.Style And $1F;
          Case T Of
            1 : St := SS_TEXT Or DT_CENTER Or $2000;
            2 : St := SS_TEXT Or DT_RIGHT Or $2000;
            4, 5, 6 : St := SS_FGNDRECT;
            7, 8, 9 : St := SS_FGNDFRAME;
            3, $E :
              Begin
                St := SS_FGNDFRAME; S := '';
                If W < 8 Then W := 32;
                If H < 8 Then H := 32;
              End;
          Else
            St := SS_TEXT Or $2000;
          End;
        End;
      CL_EDIT :
        Begin
          Cls := WC_ENTRYFIELD; St := ES_AUTOSCROLL Or ES_MARGIN;
          If (C^.Style And $800) <> 0 Then St := St Or ES_READONLY;
          If H > 24 Then H := 24;
        End;
      CL_LISTBOX : Cls := WC_LISTBOX;
      CL_COMBOBOX :
        Begin
          { la liste d'une liste deroulante de PM s'ouvre dans une fenetre
            a part : le controle n'a que la hauteur du champ }
          Cls := WC_COMBOBOX; St := PCBS_DROPDOWN;
          If (C^.Style And 3) = 3 Then St := PCBS_DROPDOWNLIST;
          If ((C^.Style And 3) <> 1) And (H > 24) Then H := 24;
        End;
      CL_SCROLLBAR :
        Begin
          Cls := WC_SCROLLBAR;
          If (C^.Style And 1) <> 0 Then St := PSBS_VERT;
        End;
    Else
      St := SS_FGNDFRAME;
    End;
    If (C^.Style And WW_TABSTOP) <> 0 Then St := St Or WS_TABSTOP;
    If (C^.Style And WW_GROUP) <> 0 Then St := St Or WS_GROUP;
    If (C^.Style And WW_VISIBLE) = 0 Then Continue;
    R := WinCreateWindow(DlgCl, Cls, Z(S), St, X, DlgH - Y - H, W, H, DlgCl, HWND_TOP, W16(C^.Id), 0, 0);
    If (Cls = WC_BUTTON) Or (Cls = WC_STATIC) Then GrayBack(R);
    If Cls = WC_BUTTON Then MnReg(AmpTilde(C^.Text), R, W16(C^.Id), 0);
    If Cls = WC_LISTBOX Then
    Begin
      LAdd(R, 'Premier '#130'l'#130'ment'); LAdd(R, 'Deuxi'#138'me '#130'l'#130'ment'); LAdd(R, 'Troisi'#138'me');
    End;
    If Cls = WC_COMBOBOX Then
    Begin
      LAdd(R, 'Choix 1'); LAdd(R, 'Choix 2');
      SetText(R, 'Choix 1');
    End;
    If (C^.Style And WW_DISABLED) <> 0 Then Dummy := WinEnableWindow(R, 0);
    Dummy := WinSetWindowPos(R, 0, 0, 0, 0, 0, SWP_SHOW);
  End;
  TestLbl := DCtl(WC_STATIC, Z('Essai : OK, Annuler ou '#144'chap pour fermer.'), SS_TEXT Or DT_VCENTER,
    4, DlgH - 22, DlgW - 8, 20, 0);
  Dummy := DlgRun(0);
  DlgClose;
End;

{ essai d'un menu : fenetre avec ce menu en barre }
Procedure TestMenu;
Var M : PMenu; K : LongInt; S : String; HM, A : LongInt;
Begin
  M := Cur^.Mnu;
  If Not DlgOpen('Essai du menu ' + ResName(Cur), 420, 150) Then Exit;
  DlgKind := 11;
  MStart;
  For K := 1 To M^.N Do
  Begin
    While MnDepth > M^.M[K].Level Do MSubEnd;
    S := AmpTilde(M^.M[K].Text);
    A := 0;
    If (M^.M[K].Flags And MF_CHECKED) <> 0 Then A := A Or MIA_CHECKED;
    If (M^.M[K].Flags And (MF_GRAYED Or MF_DISABLED)) <> 0 Then A := A Or MIA_DISABLED;
    If (M^.M[K].Flags And MF_SEP) <> 0 Then MAdd(0, '')
    Else If (M^.M[K].Flags And MF_POPUP) <> 0 Then MSubBeginA(5000 + K, S, A)
    Else MAddA(W16(M^.M[K].Id), S, A);
  End;
  MFinish;
  HM := WinCreateMenu(DlgFr, LongInt(@MnTpl));
  TestLbl := DCtl(WC_STATIC, Z('Choisissez une commande du menu.'), SS_TEXT Or DT_VCENTER, 12, 40, DlgW - 24, 20, 0);
  Dummy := DLabel('Annuler ou '#144'chap : fermer l''essai.', 12, 70, DlgW - 24);
  Dummy := DBtn('Fermer', PBS_PUSHBUTTON Or PBS_DEFAULT, DlgW - 104, DlgH - 36, 92, ID_CANCEL);
  Dummy := DlgRun(0);
  DlgClose;
  If HM = 0 Then ;
End;

{ ---------- menus ---------- }

{ fin du sous-arbre de l'element K (dernier indice inclus) }
Function MSubEnd_(M : PMenu; K : LongInt) : LongInt;
Var J : LongInt;
Begin
  J := K;
  While (J < M^.N) And (M^.M[J + 1].Level > M^.M[K].Level) Do Inc(J);
  MSubEnd_ := J;
End;

{ remet en ordre les niveaux et les drapeaux POPUP }
Procedure MnuFix(M : PMenu);
Var K : LongInt;
Begin
  If M^.N = 0 Then Exit;
  M^.M[1].Level := 0;
  For K := 2 To M^.N Do
    If M^.M[K].Level > M^.M[K - 1].Level + 1 Then M^.M[K].Level := M^.M[K - 1].Level + 1;
  For K := 1 To M^.N Do
  Begin
    If (K < M^.N) And (M^.M[K + 1].Level > M^.M[K].Level) Then
    Begin
      M^.M[K].Flags := (M^.M[K].Flags Or MF_POPUP) And Not MF_SEP;
      M^.M[K].Id := 0; M^.M[K].IdName := '';
    End;
    If (M^.M[K].Level = 0) And ((M^.M[K].Flags And MF_SEP) <> 0) Then
      M^.M[K].Flags := M^.M[K].Flags And Not MF_SEP;
  End;
End;

Function MenuNextId : LongInt;
Var K, J, V : LongInt;
Begin
  V := 100;
  For K := 1 To NRes Do
    If Res[K]^.Mnu <> Nil Then
      For J := 1 To Res[K]^.Mnu^.N Do
        If (Res[K]^.Mnu^.M[J].Id >= V) And (Res[K]^.Mnu^.M[J].Id < 30000) Then V := Res[K]^.Mnu^.M[J].Id + 1;
  MenuNextId := V;
End;

{ insere un element apres la ligne choisie : Kd 0 commande, 1 sous-menu, 2 separateur }
Procedure MInsert(Kd : LongInt);
Var M : PMenu; P, Lv, K, N : LongInt;
Begin
  M := Cur^.Mnu;
  If M^.N + 2 > MaxMI Then
  Begin
    Status('Menu plein.');
    Exit;
  End;
  Snap(Cur);
  If M^.N = 0 Then
  Begin
    P := 1; Lv := 0;
  End
  Else
  Begin
    K := MinI(LCur + 1, M^.N);
    If (M^.M[K].Flags And MF_POPUP) <> 0 Then
    Begin
      P := K + 1; Lv := M^.M[K].Level + 1;
    End
    Else
    Begin
      P := K + 1; Lv := M^.M[K].Level;
    End;
  End;
  If (Kd = 2) And (Lv = 0) Then Lv := 1;
  If Kd = 1 Then N := 2 Else N := 1;
  For K := M^.N DownTo P Do M^.M[K + N] := M^.M[K];
  M^.N := M^.N + N;
  Case Kd Of
    0 : MItemSet(M^.M[P], Lv, 0, MenuNextId, '&Commande');
    1 :
      Begin
        MItemSet(M^.M[P], Lv, MF_POPUP, 0, '&Menu');
        MItemSet(M^.M[P + 1], Lv + 1, 0, MenuNextId, '&Commande');
      End;
  Else
    MItemSet(M^.M[P], Lv, MF_SEP, 0, '');
  End;
  MnuFix(M);
  LCur := P - 1;
End;

Procedure MDelete;
Var M : PMenu; K, E, N, J : LongInt;
Begin
  M := Cur^.Mnu;
  If (M^.N = 0) Or (LCur >= M^.N) Then Exit;
  Snap(Cur);
  K := LCur + 1;
  E := MSubEnd_(M, K);
  N := E - K + 1;
  For J := E + 1 To M^.N Do M^.M[J - N] := M^.M[J];
  M^.N := M^.N - N;
  MnuFix(M);
  If LCur >= M^.N Then LCur := MaxI(0, M^.N - 1);
End;

{ deplace l'element et son sous-arbre avant le frere precedent ou apres le suivant }
Procedure MMove(Dir : LongInt);
Var M : PMenu; K, E, P, PE, J, N : LongInt; Tmp : Array[1..64] Of TMItem;
Begin
  M := Cur^.Mnu;
  If (M^.N = 0) Or (LCur >= M^.N) Then Exit;
  K := LCur + 1;
  E := MSubEnd_(M, K);
  N := E - K + 1;
  If N > 64 Then Exit;
  If Dir < 0 Then
  Begin
    { frere precedent }
    P := K - 1;
    While (P >= 1) And (M^.M[P].Level > M^.M[K].Level) Do Dec(P);
    If (P < 1) Or (M^.M[P].Level <> M^.M[K].Level) Then Exit;
    Snap(Cur);
    For J := 0 To N - 1 Do Tmp[J + 1] := M^.M[K + J];
    For J := K - 1 DownTo P Do M^.M[J + N] := M^.M[J];
    For J := 0 To N - 1 Do M^.M[P + J] := Tmp[J + 1];
    LCur := P - 1;
  End
  Else
  Begin
    P := E + 1;
    If (P > M^.N) Or (M^.M[P].Level <> M^.M[K].Level) Then Exit;
    PE := MSubEnd_(M, P);
    Snap(Cur);
    For J := 0 To N - 1 Do Tmp[J + 1] := M^.M[K + J];
    For J := P To PE Do M^.M[J - N] := M^.M[J];
    For J := 0 To N - 1 Do M^.M[PE - N + 1 + J] := Tmp[J + 1];
    LCur := PE - N;
  End;
  MnuFix(M);
End;

Procedure MIndent(Dir : LongInt);
Var M : PMenu; K, E, J : LongInt;
Begin
  M := Cur^.Mnu;
  If (M^.N = 0) Or (LCur >= M^.N) Then Exit;
  K := LCur + 1;
  E := MSubEnd_(M, K);
  If Dir > 0 Then
  Begin
    If (K = 1) Or (M^.M[K - 1].Level < M^.M[K].Level) Then Exit;
    If (M^.M[K - 1].Flags And MF_SEP) <> 0 Then Exit;
  End
  Else If M^.M[K].Level = 0 Then Exit;
  Snap(Cur);
  For J := K To E Do M^.M[J].Level := M^.M[J].Level + Dir;
  MnuFix(M);
End;

Procedure MProps;
Var T : TMItem;
Begin
  If LCur >= Cur^.Mnu^.N Then Exit;
  T := Cur^.Mnu^.M[LCur + 1];
  If MItemProps(T) Then
  Begin
    Snap(Cur);
    Cur^.Mnu^.M[LCur + 1] := T;
    MnuFix(Cur^.Mnu);
  End;
End;

{ ---------- chaines ---------- }

Function StrNextId(T : PStrTab) : LongInt;
Var K, V : LongInt;
Begin
  V := 1;
  For K := 1 To T^.N Do
    If T^.E[K]^.Id >= V Then V := T^.E[K]^.Id + 1;
  StrNextId := V;
End;

Procedure SEdit(Insert : Boolean);
Var T : PStrTab; Id, OldId : LongInt; Nm, Tx, OldNm, OldTx : String;
Begin
  T := Cur^.Str;
  If Insert Then
  Begin
    If T^.N >= MaxStr Then Exit;
    Id := StrNextId(T); Nm := ''; Tx := 'Nouvelle cha'#140'ne';
  End
  Else
  Begin
    If LCur >= T^.N Then Exit;
    Id := T^.E[LCur + 1]^.Id; Nm := T^.E[LCur + 1]^.IdName; Tx := T^.E[LCur + 1]^.Text;
  End;
  OldId := Id; OldNm := Nm; OldTx := Tx;
  If Not StrProps(Id, Nm, Tx) Then Exit;
  If (Insert Or (Id <> OldId)) And (StrFindId(T, Id) > 0) Then
  Begin
    Bad('Cet identificateur existe d'#130'j'#133' dans la table.');
    Exit;
  End;
  Snap(Cur);
  If Not Insert Then StrDelete(T, LCur + 1);
  If Not StrAdd(T, Id, Nm, Tx) Then Dummy := Ord(StrAdd(T, OldId, OldNm, OldTx));
  LCur := MaxI(0, StrFindId(T, Id) - 1);
End;

Procedure SDelete;
Begin
  If LCur >= Cur^.Str^.N Then Exit;
  Snap(Cur);
  StrDelete(Cur^.Str, LCur + 1);
  If LCur >= Cur^.Str^.N Then LCur := MaxI(0, Cur^.Str^.N - 1);
End;

{ ---------- accelerateurs ---------- }

Procedure AEdit(Insert : Boolean);
Var T : PAccTab; A : TAcc; K : LongInt;
Begin
  T := Cur^.Acc;
  If Insert Then
  Begin
    If T^.N >= MaxAcc Then Exit;
    FillChar(A, SizeOf(A), 0);
    A.Key := Ord('A'); A.Flags := FVIRTKEY Or FCONTROL; A.Id := 100; A.IdName := '';
  End
  Else
  Begin
    If LCur >= T^.N Then Exit;
    A := T^.A[LCur + 1];
  End;
  If Not AccProps(A) Then Exit;
  Snap(Cur);
  If Insert Then
  Begin
    K := MinI(LCur + 1, T^.N);
    If T^.N = 0 Then K := 0;
    For K := T^.N DownTo LCur + 2 Do T^.A[K + 1] := T^.A[K];
    Inc(T^.N);
    If T^.N = 1 Then LCur := 0 Else LCur := MinI(LCur + 1, T^.N - 1);
    T^.A[LCur + 1] := A;
  End
  Else T^.A[LCur + 1] := A;
End;

Procedure ADelete;
Var T : PAccTab; K : LongInt;
Begin
  T := Cur^.Acc;
  If LCur >= T^.N Then Exit;
  Snap(Cur);
  For K := LCur + 1 To T^.N - 1 Do T^.A[K] := T^.A[K + 1];
  Dec(T^.N);
  If LCur >= T^.N Then LCur := MaxI(0, T^.N - 1);
End;

Procedure AMove(Dir : LongInt);
Var T : PAccTab; A : TAcc; J : LongInt;
Begin
  T := Cur^.Acc;
  J := LCur + Dir;
  If (LCur >= T^.N) Or (J < 0) Or (J >= T^.N) Then Exit;
  Snap(Cur);
  A := T^.A[LCur + 1]; T^.A[LCur + 1] := T^.A[J + 1]; T^.A[J + 1] := A;
  LCur := J;
End;

{ ---------- version ---------- }

Function ParseVer4(S : String; Var V : Array Of LongInt) : Boolean;
Var K, P, X : LongInt; T : String;
Begin
  ParseVer4 := False;
  For K := 0 To 3 Do
  Begin
    S := Trim(S);
    P := Pos(',', S);
    If P = 0 Then P := Pos('.', S);
    If P = 0 Then P := Length(S) + 1;
    T := Trim(Copy(S, 1, P - 1));
    Delete(S, 1, P);
    If T = '' Then T := '0';
    If Not NumVal(T, X) Then Exit;
    V[K] := X And $FFFF;
  End;
  ParseVer4 := True;
End;

{ nombre ou constante (VOS_NT_WINDOWS32, VFT_APP...) }
Function CstOrNum(S : String; Var V : LongInt) : Boolean;
Var K, R, X : LongInt; T : String;
Begin
  CstOrNum := False;
  R := 0;
  S := Trim(S);
  While S <> '' Do
  Begin
    K := Pos('|', S);
    If K = 0 Then K := Length(S) + 1;
    T := UpStr(Trim(Copy(S, 1, K - 1)));
    Delete(S, 1, K);
    If NumVal(T, X) Then R := R Or X
    Else
    Begin
      X := CstFind(T);
      If X = 0 Then Exit;
      R := R Or CstVal[X];
    End;
  End;
  V := R;
  CstOrNum := True;
End;

Function ParseTr(S : String; V : PVer) : Boolean;
Var K, L, C, N : LongInt; T, A, B : String; Tr : Array[1..MaxTr] Of LongInt;
Begin
  ParseTr := False;
  N := 0;
  While Trim(S) <> '' Do
  Begin
    K := Pos(',', S);
    If K = 0 Then K := Length(S) + 1;
    T := Trim(Copy(S, 1, K - 1));
    Delete(S, 1, K);
    K := Pos('/', T);
    If K = 0 Then Exit;
    A := Trim(Copy(T, 1, K - 1)); B := Trim(Copy(T, K + 1, 255));
    If Not NumVal('0x' + A, L) Or Not NumVal(B, C) Then Exit;
    If N >= MaxTr Then Exit;
    Inc(N);
    Tr[N] := (L Shl 16) Or (C And $FFFF);
  End;
  V^.NTr := N;
  For K := 1 To N Do V^.Tr[K] := Tr[K];
  ParseTr := True;
End;

Procedure VEdit;
Var V : PVer; Kd, B, J, X : LongInt; S, S2 : String; T : TVer; Ok : Boolean;
Begin
  V := Cur^.Ver;
  VerRow(V, LCur, Kd, B, J);
  T := V^;
  Ok := False;
  Case Kd Of
    0 :
      Begin
        S := VerVal(V, B);
        If Not InputDialog(VerField[B], 'Valeur de ' + VerField[B] + ' :', S) Then Exit;
        Case B Of
          0 : Ok := ParseVer4(S, T.FV);
          1 : Ok := ParseVer4(S, T.PV);
        Else
          Begin
            Ok := CstOrNum(S, X);
            Case B Of
              2 : T.Mask := X;
              3 : T.Flags := X;
              4 : T.OS := X;
              5 : T.FType := X;
            Else
              T.SubType := X;
            End;
          End;
        End;
      End;
    1 :
      Begin
        S := T.B[B].Lang;
        If Not InputDialog('Bloc de langue', 'Langue et page de codes (8 chiffres hexad'#130'cimaux, ex. 040C04E4) :', S) Then Exit;
        S := UpStr(Trim(S));
        Ok := (Length(S) = 8) And NumVal('0x' + S, X);
        If Ok Then T.B[B].Lang := S;
      End;
    2 :
      Begin
        S := T.B[B].Key[J]; S2 := T.B[B].Val[J];
        If Not Input2('Valeur de version', 'Nom :', 'Valeur :', S, S2) Then Exit;
        Ok := Trim(S) <> '';
        If Ok Then
        Begin
          T.B[B].Key[J] := Copy(Trim(S), 1, 39); T.B[B].Val[J] := Copy(S2, 1, 127);
        End;
      End;
  Else
    Begin
      S := TrText(V);
      If Not InputDialog('Translation', 'Langue / page de codes, s'#130'par'#130'es par des virgules (ex. 040C / 1252) :', S) Then Exit;
      Ok := ParseTr(S, @T);
    End;
  End;
  If Not Ok Then
  Begin
    Bad('Valeur invalide.');
    Exit;
  End;
  Snap(Cur);
  V^ := T;
End;

Procedure VInsert;
Var V : PVer; Kd, B, J, K : LongInt;
Begin
  V := Cur^.Ver;
  VerRow(V, LCur, Kd, B, J);
  If (Kd = 1) Or (Kd = 2) Then
  Begin
    If V^.B[B].NV >= MaxVK Then Exit;
    Snap(Cur);
    If Kd = 1 Then J := 0;
    For K := V^.B[B].NV DownTo J + 1 Do
    Begin
      V^.B[B].Key[K + 1] := V^.B[B].Key[K]; V^.B[B].Val[K + 1] := V^.B[B].Val[K];
    End;
    Inc(V^.B[B].NV);
    V^.B[B].Key[J + 1] := 'Comments'; V^.B[B].Val[J + 1] := '';
    LCur := LCur + 1;
    VEdit;
  End
  Else
  Begin
    If V^.NB >= MaxVB Then Exit;
    Snap(Cur);
    Inc(V^.NB);
    V^.B[V^.NB].Lang := '040904E4';
    V^.B[V^.NB].NV := 1;
    V^.B[V^.NB].Key[1] := 'FileDescription'; V^.B[V^.NB].Val[1] := 'Application';
    If V^.NTr < MaxTr Then
    Begin
      Inc(V^.NTr);
      V^.Tr[V^.NTr] := ($0409 Shl 16) Or 1252;
    End;
  End;
End;

Procedure VDelete;
Var V : PVer; Kd, B, J, K : LongInt;
Begin
  V := Cur^.Ver;
  VerRow(V, LCur, Kd, B, J);
  If Kd = 2 Then
  Begin
    Snap(Cur);
    For K := J To V^.B[B].NV - 1 Do
    Begin
      V^.B[B].Key[K] := V^.B[B].Key[K + 1]; V^.B[B].Val[K] := V^.B[B].Val[K + 1];
    End;
    Dec(V^.B[B].NV);
  End
  Else If Kd = 1 Then
  Begin
    Snap(Cur);
    For K := B To V^.NB - 1 Do V^.B[K] := V^.B[K + 1];
    Dec(V^.NB);
  End;
  If LCur >= VerRows(V) Then LCur := VerRows(V) - 1;
End;

{ ---------- donnees brutes ---------- }

Procedure XEdit;
Var R : PRes; O, K, N, V, L : LongInt; S, T : String; NB : Array[0..127] Of Byte; P : PBytes;
Begin
  R := Cur;
  O := LCur * 16;
  S := '';
  For K := O To MinI(R^.RawLen, O + 16) - 1 Do S := S + HexL(R^.Raw^[K], 2) + ' ';
  If Not InputDialog('Donn'#130'es '#133' la position ' + HexL(O, 6),
    'Octets en hexad'#130'cimal (remplacent les ' + IStr(MinI(16, MaxI(0, R^.RawLen - O))) + ' octets de la ligne) :', S) Then Exit;
  N := 0;
  S := Trim(S);
  While S <> '' Do
  Begin
    K := Pos(' ', S);
    If K = 0 Then K := Length(S) + 1;
    T := Copy(S, 1, K - 1);
    Delete(S, 1, K);
    S := Trim(S);
    If T = '' Then Continue;
    If Not NumVal('0x' + T, V) Or (V < 0) Or (V > 255) Or (N >= 128) Then
    Begin
      Bad('Octet invalide : ' + T);
      Exit;
    End;
    NB[N] := V;
    Inc(N);
  End;
  L := MinI(16, MaxI(0, R^.RawLen - O));
  Snap(R);
  P := AllocB(MaxI(16, R^.RawLen - L + N));
  If O > 0 Then MoveB(R^.Raw, 0, P, 0, MinI(O, R^.RawLen));
  For K := 0 To N - 1 Do P^[O + K] := NB[K];
  If R^.RawLen - O - L > 0 Then MoveB(R^.Raw, O + L, P, O + N, R^.RawLen - O - L);
  If R^.Raw <> Nil Then FreeB(R^.Raw, R^.RawLen);
  R^.Raw := P;
  R^.RawLen := R^.RawLen - L + N;
End;

Procedure XInsert;
Var R : PRes; O : LongInt; P : PBytes;
Begin
  R := Cur;
  O := MinI(LCur * 16, R^.RawLen);
  Snap(R);
  P := AllocB(R^.RawLen + 16);
  FillChar(P^, R^.RawLen + 16, 0);
  If O > 0 Then MoveB(R^.Raw, 0, P, 0, O);
  If R^.RawLen - O > 0 Then MoveB(R^.Raw, O, P, O + 16, R^.RawLen - O);
  If R^.Raw <> Nil Then FreeB(R^.Raw, R^.RawLen);
  R^.Raw := P;
  R^.RawLen := R^.RawLen + 16;
End;

Procedure XDelete;
Var R : PRes; O, L : LongInt; P : PBytes;
Begin
  R := Cur;
  O := LCur * 16;
  L := MinI(16, R^.RawLen - O);
  If L <= 0 Then Exit;
  Snap(R);
  P := AllocB(MaxI(16, R^.RawLen - L));
  If O > 0 Then MoveB(R^.Raw, 0, P, 0, O);
  If R^.RawLen - O - L > 0 Then MoveB(R^.Raw, O + L, P, O, R^.RawLen - O - L);
  FreeB(R^.Raw, R^.RawLen);
  R^.Raw := P;
  R^.RawLen := R^.RawLen - L;
  If LCur > 0 Then
    If LCur * 16 >= R^.RawLen Then Dec(LCur);
End;

{ ---------- images ---------- }

Function CurI : LongInt;
Begin
  CurI := IIm;
End;

{ code de couleur -> (point, masque) a ecrire }
Procedure ColPix(Const I : TImage; C : LongInt; Var P, M : LongInt);
Begin
  M := 0;
  If C = -1 Then
  Begin
    M := 1;
    If I.Bpp <= 8 Then P := PalNear(I, 0) Else P := 0;
  End
  Else If C = -2 Then
  Begin
    M := 1;
    If I.Bpp <= 8 Then P := PalNear(I, $FFFFFF) Else P := $FFFFFF;
  End
  Else If I.Bpp = 32 Then P := C Or $FF000000
  Else P := C;
End;

Function PixCol(Const I : TImage; X, Y : LongInt) : LongInt;
Begin
  If ImgMsk(I, X, Y) = 1 Then
  Begin
    If (ImgRGB(I, X, Y) And $FFFFFF) <> 0 Then PixCol := -2 Else PixCol := -1;
  End
  Else If I.Bpp <= 8 Then PixCol := ImgGet(I, X, Y)
  Else PixCol := ImgGet(I, X, Y) And $FFFFFF;
End;

Procedure IShape(Var I : TImage; X1, Y1, X2, Y2, C : LongInt);
Var P, M : LongInt;
Begin
  ColPix(I, C, P, M);
  Case ITool Of
    0, 8 : ImgLine(I, X1, Y1, X2, Y2, P, M);
    1 : ImgLine(I, X1, Y1, X2, Y2, P, M);
    2 : ImgRect(I, X1, Y1, X2, Y2, P, M, False);
    3 : ImgRect(I, X1, Y1, X2, Y2, P, M, True);
    4 : ImgEllipse(I, X1, Y1, X2, Y2, P, M, False);
    5 : ImgEllipse(I, X1, Y1, X2, Y2, P, M, True);
  End;
End;

Function EraseCol : LongInt;
Var I : ^TImage;
Begin
  I := @Cur^.Img^.Im[IIm];
  If Cur^.Img^.Kind <> 1 Then EraseCol := -1
  Else If I^.Bpp <= 8 Then EraseCol := PalNear(I^, $FFFFFF)
  Else EraseCol := $FFFFFF;
End;

Procedure ImgOp(Cmd : LongInt);
Var G : PImgGrp; I : ^TImage; W, H, B, K, V, P, M : LongInt; S : String;
Begin
  G := Cur^.Img;
  If G^.N = 0 Then Exit;
  I := @G^.Im[IIm];
  Case Cmd Of
    cmImgNew :
      Begin
        If G^.Kind = 1 Then
        Begin
          Status('Un bitmap ne contient qu''une image.');
          Exit;
        End;
        If G^.N >= MaxImg Then Exit;
        W := I^.W; H := I^.H; B := I^.Bpp;
        If G^.Kind = 2 Then
          If Not ImgSizeDlg('Nouvelle image de l''ic'#147'ne', W, H, B, True) Then Exit;
        Snap(Cur);
        Inc(G^.N);
        ImgInit(G^.Im[G^.N]);
        ImgCopy(I^, G^.Im[G^.N]);
        If (W <> I^.W) Or (H <> I^.H) Then ImgResize(G^.Im[G^.N], W, H, False);
        If B <> I^.Bpp Then ImgSetBpp(G^.Im[G^.N], B);
        ICur := G^.N;
      End;
    cmImgDel :
      Begin
        If G^.N <= 1 Then
        Begin
          Status('Le groupe doit garder au moins une image.');
          Exit;
        End;
        Snap(Cur);
        ImgFree(G^.Im[ICur]);
        For K := ICur To G^.N - 1 Do G^.Im[K] := G^.Im[K + 1];
        ImgInit(G^.Im[G^.N]);
        Dec(G^.N);
        If ICur > G^.N Then ICur := G^.N;
      End;
    cmImgSize :
      Begin
        W := I^.W; H := I^.H; B := I^.Bpp;
        If Not ImgSizeDlg('Taille de l''image', W, H, B, False) Then Exit;
        Snap(Cur);
        I := @Cur^.Img^.Im[IIm];
        ImgResize(I^, W, H, False);
      End;
    cmImgBpp :
      Begin
        W := I^.W; H := I^.H; B := I^.Bpp;
        If Not ImgSizeDlg('Nombre de couleurs', W, H, B, True) Then Exit;
        Snap(Cur);
        I := @Cur^.Img^.Im[IIm];
        If (W <> I^.W) Or (H <> I^.H) Then ImgResize(I^, W, H, False);
        ImgSetBpp(I^, B);
        If B <= 8 Then
        Begin
          IFg := PalNear(I^, 0);
          If G^.Kind = 1 Then IBg := PalNear(I^, $FFFFFF);
        End
        Else
        Begin
          IFg := 0;
          If G^.Kind = 1 Then IBg := $FFFFFF;
        End;
      End;
    cmFlipH, cmFlipV :
      Begin
        Snap(Cur);
        I := @Cur^.Img^.Im[IIm];
        ImgFlip(I^, 0, 0, I^.W - 1, I^.H - 1, Cmd = cmFlipH);
      End;
    cmRotate :
      Begin
        Snap(Cur);
        I := @Cur^.Img^.Im[IIm];
        ImgResize(I^, I^.H, I^.W, True);
      End;
    cmInvert :
      Begin
        Snap(Cur);
        I := @Cur^.Img^.Im[IIm];
        ImgInvert(I^, 0, 0, I^.W - 1, I^.H - 1);
      End;
    cmClear :
      Begin
        Snap(Cur);
        I := @Cur^.Img^.Im[IIm];
        ColPix(I^, IBg, P, M);
        ImgRect(I^, 0, 0, I^.W - 1, I^.H - 1, P, M, True);
      End;
    cmHotSpot :
      Begin
        If (G^.Kind <> 3) And (G^.Kind <> 4) Then Exit;
        S := IStr(I^.HotX) + ', ' + IStr(I^.HotY);
        If Not InputDialog('Point chaud', 'Position X, Y du point chaud :', S) Then Exit;
        K := Pos(',', S);
        If (K = 0) Or Not NumVal(Trim(Copy(S, 1, K - 1)), W) Or Not NumVal(Trim(Copy(S, K + 1, 20)), H) Then
        Begin
          Bad('Position invalide.');
          Exit;
        End;
        Snap(Cur);
        I := @Cur^.Img^.Im[IIm];
        I^.HotX := MaxI(0, MinI(I^.W - 1, W)); I^.HotY := MaxI(0, MinI(I^.H - 1, H));
      End;
    cmImgRate :
      Begin
        If G^.Kind <> 4 Then Exit;
        S := IStr(G^.Rate);
        If Not InputDialog('Vitesse de l''animation', 'Dur'#130'e d''une image en soixanti'#138'mes de seconde :', S) Then Exit;
        If Not NumVal(S, V) Or (V < 1) Or (V > 600) Then
        Begin
          Bad('Valeur invalide (1 '#133' 600).');
          Exit;
        End;
        Snap(Cur);
        Cur^.Img^.Rate := V;
      End;
  End;
End;

{ ---------- recherche dans le projet ---------- }

Const
  MaxFound = 200;

Var
  FndRes : Array[1..MaxFound] Of PRes;
  FndSub : Array[1..MaxFound] Of LongInt;
  NFnd : LongInt;
  FindS : String;

Procedure FAdd(R : PRes; Sub : LongInt; Const S : String);
Begin
  If NFnd >= MaxFound Then Exit;
  Inc(NFnd);
  FndRes[NFnd] := R; FndSub[NFnd] := Sub;
  LdAdd(ResLabel(R) + ' : ' + S);
End;

Function Has(Const S, U : String) : Boolean;
Begin
  Has := (U <> '') And (Pos(U, UpStr(S)) > 0);
End;

Procedure FindAll(Const What : String);
Var K, J, Q : LongInt; R : PRes; U : String; D : PDialog;
Begin
  NFnd := 0;
  LdClear;
  U := UpStr(What);
  For K := 1 To NRes Do
  Begin
    R := Res[K];
    If Has(ResName(R), U) Then FAdd(R, -1, 'nom');
    If R^.Dlg <> Nil Then
    Begin
      D := R^.Dlg;
      If Has(D^.Caption, U) Then FAdd(R, -1, 'titre "' + D^.Caption + '"');
      For J := 1 To D^.N Do
        If Has(D^.C[J].Text, U) Or Has(D^.C[J].IdName, U) Or (U = IStr(D^.C[J].Id)) Then
          FAdd(R, J - 1, 'contr'#147'le ' + IdText(D^.C[J].Id, D^.C[J].IdName) + ' "' + D^.C[J].Text + '"');
    End;
    If R^.Mnu <> Nil Then
      For J := 1 To R^.Mnu^.N Do
        If Has(R^.Mnu^.M[J].Text, U) Or Has(R^.Mnu^.M[J].IdName, U) Or
           ((R^.Mnu^.M[J].Id <> 0) And (U = IStr(R^.Mnu^.M[J].Id))) Then
          FAdd(R, J - 1, 'menu "' + R^.Mnu^.M[J].Text + '"');
    If R^.Str <> Nil Then
      For J := 1 To R^.Str^.N Do
        If Has(R^.Str^.E[J]^.Text, U) Or Has(R^.Str^.E[J]^.IdName, U) Or (U = IStr(R^.Str^.E[J]^.Id)) Then
          FAdd(R, J - 1, IdText(R^.Str^.E[J]^.Id, R^.Str^.E[J]^.IdName) + ' "' + Copy(R^.Str^.E[J]^.Text, 1, 40) + '"');
    If R^.Acc <> Nil Then
      For J := 1 To R^.Acc^.N Do
        If Has(R^.Acc^.A[J].IdName, U) Or (U = IStr(R^.Acc^.A[J].Id)) Then
          FAdd(R, J - 1, 'acc'#130'l'#130'rateur ' + IdText(R^.Acc^.A[J].Id, R^.Acc^.A[J].IdName));
    If R^.Ver <> Nil Then
      For J := 1 To R^.Ver^.NB Do
        For Q := 1 To R^.Ver^.B[J].NV Do
          If Has(R^.Ver^.B[J].Val[Q], U) Then FAdd(R, -1, R^.Ver^.B[J].Key[Q] + ' "' + R^.Ver^.B[J].Val[Q] + '"');
  End;
End;

{ va au resultat N (ressource et element) }
Procedure GoFound(N : LongInt);
Var R : PRes; S : LongInt;
Begin
  R := FndRes[N]; S := FndSub[N];
  OpenRes(R);
  Focus := 1;
  If S < 0 Then Exit;
  Case ResKind(R) Of
    'D' :
      Begin
        DSelectAll(False);
        DSel[S + 1] := True;
      End;
    'V' : LCur := 0;
  Else
    Begin
      LCur := S;
      If LCur < LTop Then LTop := LCur;
      If LCur >= LTop + ListVis Then LTop := LCur - ListVis + 1;
    End;
  End;
End;

{ ---------- references croisees d'un identificateur ---------- }

Procedure RefsOf(Const Nm : String; V : LongInt);
Var K, J : LongInt; R : PRes; U : String;
Begin
  NFnd := 0;
  LdClear;
  U := UpStr(Nm);
  For K := 1 To NRes Do
  Begin
    R := Res[K];
    If (R^.Id >= 0) And (UpStr(R^.Name) = U) Then FAdd(R, -1, 'nom de la ressource');
    If R^.Dlg <> Nil Then
    Begin
      For J := 1 To R^.Dlg^.N Do
        If (UpStr(R^.Dlg^.C[J].IdName) = U) Or ((R^.Dlg^.C[J].IdName = '') And (R^.Dlg^.C[J].Id = V) And (V > 2)) Then
          FAdd(R, J - 1, 'contr'#147'le "' + R^.Dlg^.C[J].Text + '"');
      If UpStr(R^.Dlg^.MenuName) = U Then FAdd(R, -1, 'menu du dialogue');
    End;
    If R^.Mnu <> Nil Then
      For J := 1 To R^.Mnu^.N Do
        If (UpStr(R^.Mnu^.M[J].IdName) = U) Or ((R^.Mnu^.M[J].IdName = '') And (R^.Mnu^.M[J].Id = V) And (V <> 0) And
           ((R^.Mnu^.M[J].Flags And (MF_POPUP Or MF_SEP)) = 0)) Then
          FAdd(R, J - 1, 'commande "' + R^.Mnu^.M[J].Text + '"');
    If R^.Str <> Nil Then
      For J := 1 To R^.Str^.N Do
        If (UpStr(R^.Str^.E[J]^.IdName) = U) Or ((R^.Str^.E[J]^.IdName = '') And (R^.Str^.E[J]^.Id = V)) Then
          FAdd(R, J - 1, 'cha'#140'ne "' + Copy(R^.Str^.E[J]^.Text, 1, 40) + '"');
    If R^.Acc <> Nil Then
      For J := 1 To R^.Acc^.N Do
        If (UpStr(R^.Acc^.A[J].IdName) = U) Or ((R^.Acc^.A[J].IdName = '') And (R^.Acc^.A[J].Id = V) And (V <> 0)) Then
          FAdd(R, J - 1, 'acc'#130'l'#130'rateur ' + AccKeyText(R^.Acc^.A[J].Key, R^.Acc^.A[J].Flags));
  End;
End;

{ renomme ou change la valeur d'un symbole partout dans le projet }
Procedure SymApply(Const Old, New : String; V : LongInt);
Var K, J : LongInt; R : PRes; U : String;
Begin
  U := UpStr(Old);
  For K := 1 To NRes Do
  Begin
    R := Res[K];
    If (R^.Id >= 0) And (UpStr(R^.Name) = U) Then
    Begin
      R^.Name := New; R^.Id := V;
    End;
    If R^.Dlg <> Nil Then
      For J := 1 To R^.Dlg^.N Do
        If UpStr(R^.Dlg^.C[J].IdName) = U Then
        Begin
          R^.Dlg^.C[J].IdName := New; R^.Dlg^.C[J].Id := V;
        End;
    If R^.Mnu <> Nil Then
      For J := 1 To R^.Mnu^.N Do
        If UpStr(R^.Mnu^.M[J].IdName) = U Then
        Begin
          R^.Mnu^.M[J].IdName := New; R^.Mnu^.M[J].Id := V;
        End;
    If R^.Str <> Nil Then
      For J := 1 To R^.Str^.N Do
        If UpStr(R^.Str^.E[J]^.IdName) = U Then
        Begin
          R^.Str^.E[J]^.IdName := New; R^.Str^.E[J]^.Id := V;
        End;
    If R^.Acc <> Nil Then
      For J := 1 To R^.Acc^.N Do
        If UpStr(R^.Acc^.A[J].IdName) = U Then
        Begin
          R^.Acc^.A[J].IdName := New; R^.Acc^.A[J].Id := V;
        End;
  End;
  Modified := True;
  HdrDirty := True;
End;

{ ==================================================================== }
{ Commandes                                                             }
{ ==================================================================== }

Procedure SetTitle;
Var S : String;
Begin
  If ProjFile = '' Then S := AppName + ' - (sans nom)' Else S := AppName + ' - ' + ProjFile;
  If Frame <> 0 Then Dummy := WinSetWindowText(Frame, Z(S));
End;

Procedure Layout;
Begin
  ScrSize;
  If SbH <> 0 Then
    Dummy := WinSetWindowPos(SbH, HWND_TOP, TreeW - SbW, StatH, SbW, MaxI(1, CliH - StatH - TitH), SWP_SIZE Or SWP_MOVE Or SWP_SHOW);
End;

Procedure AnimSync;
Var Ms : LongInt;
Begin
  Ms := 0;
  If AnimOn And (Cur <> Nil) And (Cur^.Img <> Nil) And (Cur^.Img^.Kind = 4) And (Cur^.Img^.N > 1) Then
    Ms := MaxI(50, MaxI(1, Cur^.Img^.Rate) * 1000 Div 60);
  If Ms <> TimerMs Then
  Begin
    If TimerMs > 0 Then Dummy := WinStopTimer(Hab, Client, 1);
    TimerMs := Ms;
    If TimerMs > 0 Then Dummy := WinStartTimer(Hab, Client, 1, TimerMs);
  End;
End;

Procedure ShowErr(Const What : String);
Var S : String;
Begin
  S := What;
  If ErrMsg <> '' Then S := S + ' : ' + ErrMsg;
  If ErrLine > 0 Then S := S + ' (ligne ' + IStr(ErrLine) + ')';
  Bad(S);
End;

Procedure NewSession;
Var K : LongInt;
Begin
  UClear;
  Cur := Nil;
  For K := 1 To 8 Do Hist[K] := Nil;
  TrSel := 0; TrTop := 0; NColl := 0;
End;

Function DoSaveAs : Boolean; Forward;

Function DoSave : Boolean;
Begin
  If (ProjFile = '') Or (ProjFmt >= 4) Then
  Begin
    DoSave := DoSaveAs;
    Exit;
  End;
  DoSave := False;
  If ProjFmt = 1 Then
  Begin
    If ProjSave(ProjFile) Then
    Begin
      DoSave := True;
      Status('Enregistr'#130' : ' + ProjFile);
    End
    Else ShowErr('Enregistrement impossible');
  End
  Else
  Begin
    Res32Default := ProjFmt = 3;
    If ProjSave(ProjFile) Then
    Begin
      DoSave := True;
      Status('Enregistr'#130' : ' + ProjFile);
    End
    Else ShowErr('Enregistrement impossible');
  End;
  MruAdd(ProjFile);
  SetTitle;
End;

Function DoSaveAs : Boolean;
Var N : String;
Begin
  DoSaveAs := False;
  If ProjFile <> '' Then N := ChangeExt(ProjFile, '.RC') Else N := ProjDir + 'PROJET.RC';
  If Not FileDialog('Enregistrer le projet sous', '~Enregistrer', '*.RC;*.RES', False, N) Then Exit;
  If ExtOf(N) = '' Then N := N + '.RC';
  If FileExists(N) Then
    If Ask(N + ' existe d'#130'j'#133'. Le remplacer ?', MB_YESNO Or MB_QUERY) <> MBID_YES Then Exit;
  If ProjSave(N) Then
  Begin
    DoSaveAs := True;
    MruAdd(N);
    Status('Enregistr'#130' : ' + N);
  End
  Else ShowErr('Enregistrement impossible');
  SetTitle;
End;

Function ConfirmLose : Boolean;
Var R : LongInt;
Begin
  ConfirmLose := True;
  If Not Modified Then Exit;
  R := Ask('Le projet a '#130't'#130' modifi'#130'. Enregistrer les modifications ?', MB_YESNOCANCEL Or MB_QUERY);
  If R = MBID_YES Then ConfirmLose := DoSave
  Else If R <> MBID_NO Then ConfirmLose := False;
End;

Procedure OpenPath(Const N : String);
Begin
  NewSession;
  If ProjOpen(N, False) Then
  Begin
    MruAdd(N);
    ProjDir := DirOf(N);
    Status(IStr(NRes) + ' ressource(s) lue(s) de ' + N);
    If WarnN > 0 Then Status(IStr(NRes) + ' ressource(s) lue(s), ' + IStr(WarnN) + ' avertissement(s)');
    If ProjFmt >= 4 Then Status(IStr(NRes) + ' ressource(s) import'#130'e(s) : Enregistrer sous pour en faire un projet .RC');
  End
  Else
  Begin
    ShowErr('Lecture impossible de ' + N);
    ProjClear;
    ProjFile := '';
  End;
  TreeBuild;
  If NRes > 0 Then
  Begin
    TrSel := 1;
    OpenRes(Res[1]);
    TrSel := RowOf(Res[1]);
  End;
  SetTitle;
End;

Const
  OpenMask = '*.RC;*.RES;*.DLG;*.ICO;*.CUR;*.ANI;*.BMP;*.RSC;*.RSR;*.BIN';

Procedure CmdOpen;
Var N : String;
Begin
  If Not ConfirmLose Then Exit;
  N := ProjFile;
  If Not FileDialog('Ouvrir un projet de ressources', '~Ouvrir', OpenMask, True, N) Then Exit;
  OpenPath(N);
End;

Procedure CmdImport;
Var N : String; K0 : LongInt;
Begin
  N := '';
  If Not FileDialog('Importer des ressources', '~Importer', OpenMask, True, N) Then Exit;
  K0 := NRes;
  If ProjOpen(N, True) Then
  Begin
    Status(IStr(NRes - K0) + ' ressource(s) import'#130'e(s) de ' + N);
    If NRes > K0 Then OpenRes(Res[K0 + 1]);
    UClear;
  End
  Else ShowErr('Importation impossible de ' + N);
End;

Procedure CmdCompile;
Var N : String; B : TBuf; Ok : Boolean;
Begin
  If ProjFile <> '' Then N := ChangeExt(ProjFile, '.RES') Else N := ProjDir + 'PROJET.RES';
  If Not FileDialog('Compiler en .RES', '~Compiler', '*.RES', False, N) Then Exit;
  If ExtOf(N) = '' Then N := N + '.RES';
  BInit(B);
  ResWrite(B, Res32Default);
  Ok := SaveBuf(N, B);
  If Ok Then
  Begin
    If Res32Default Then Status(N + ' : ' + IStr(B.N) + ' octets (Win32)')
    Else Status(N + ' : ' + IStr(B.N) + ' octets (16 bits)');
  End
  Else Bad('Impossible d'''#130'crire ' + N);
  BDone(B);
End;

Procedure CmdExpOs2;
Var N : String;
Begin
  If ProjFile <> '' Then N := DirOf(ProjFile) + 'OS2.RC' Else N := ProjDir + 'OS2.RC';
  If Not FileDialog('Exporter un script OS/2', '~Exporter', '*.RC', False, N) Then Exit;
  If ExtOf(N) = '' Then N := N + '.RC';
  If Os2Export(N) Then Status('Script OS/2 '#130'crit : ' + N)
  Else ShowErr('Exportation impossible');
End;

Function ExtFor(R : PRes) : String;
Begin
  Case R^.RType Of
    RT_BITMAP : ExtFor := '.BMP';
    RT_GROUP_ICON : ExtFor := '.ICO';
    RT_GROUP_CURSOR : ExtFor := '.CUR';
    RT_ANICURSOR, RT_ANIICON : ExtFor := '.ANI';
    RT_DIALOG, RT_MENU, RT_STRING, RT_ACCELERATOR, RT_VERSION : ExtFor := '.RC';
    RT_HTML : ExtFor := '.HTM';
  Else
    ExtFor := '.BIN';
  End;
End;

Procedure CmdResExport;
Var R : PRes; N, E : String; B : TBuf; Ok : Boolean; Sv : Boolean;
Begin
  R := Cur;
  If R = Nil Then Exit;
  E := ExtFor(R);
  If R^.FileRef <> '' Then N := ProjDir + R^.FileRef
  Else If R^.Id >= 0 Then N := ProjDir + 'RES' + IStr(R^.Id) + E
  Else N := ProjDir + Copy(R^.Name, 1, 8) + E;
  If Not FileDialog('Exporter la ressource', '~Exporter', '*' + E, False, N) Then Exit;
  If E = '.RC' Then
  Begin
    BInit(B);
    Sv := InlineImg;
    InlineImg := True;
    RcRes(B, R, DirOf(N));
    InlineImg := Sv;
    Ok := SaveBuf(N, B);
    BDone(B);
  End
  Else Ok := ResExport(R, N);
  If Ok Then Status('Ressource export'#130'e : ' + N) Else Bad('Impossible d'''#130'crire ' + N);
End;

{ --- nouvelles ressources --- }

Const
  NewType : Array[0..12] Of LongInt = (RT_DIALOG, RT_MENU, RT_STRING, RT_ACCELERATOR, RT_VERSION, RT_BITMAP,
    RT_GROUP_ICON, RT_GROUP_CURSOR, RT_ANICURSOR, RT_RCDATA, 0, RT_HTML, RT_MANIFEST);

Procedure CmdNewRes(K : LongInt);
Var T, W, H, B, J : LongInt; TN : String; R : PRes; G : PImgGrp;
Begin
  T := NewType[K]; TN := '';
  If K = 10 Then
    If Not AskTypeName(T, TN) Then Exit;
  If T = RT_STRING Then
    For J := 1 To NRes Do
      If (Res[J]^.RType = RT_STRING) And (Res[J]^.Lang = 0) Then
      Begin
        OpenRes(Res[J]);
        Focus := 1;
        Status('Le projet a d'#130'j'#133' une table de cha'#140'nes (une par langue).');
        Exit;
      End;
  W := 32; H := 32; B := 4;
  If T = RT_BITMAP Then
  Begin
    W := 64; H := 64;
    If Not ImgSizeDlg('Nouveau bitmap', W, H, B, True) Then Exit;
  End
  Else If T = RT_GROUP_ICON Then
  Begin
    If Not ImgSizeDlg('Nouvelle ic'#147'ne', W, H, B, True) Then Exit;
  End;
  R := ResCreate(T, TN);
  If R = Nil Then Exit;
  If (R^.Img <> Nil) And ((T = RT_BITMAP) Or (T = RT_GROUP_ICON)) Then
  Begin
    G := R^.Img;
    If (W <> G^.Im[1].W) Or (H <> G^.Im[1].H) Then ImgResize(G^.Im[1], W, H, False);
    If B <> G^.Im[1].Bpp Then ImgSetBpp(G^.Im[1], B);
  End;
  If T = RT_ANICURSOR Then
  Begin
    G := R^.Img;
    G^.Rate := 10;
    For J := 2 To 4 Do
      If G^.N < MaxImg Then
      Begin
        Inc(G^.N);
        ImgInit(G^.Im[G^.N]);
        ImgCopy(G^.Im[1], G^.Im[G^.N]);
      End;
    { une petite animation de depart : un carre qui tourne }
    For J := 1 To G^.N Do
    Begin
      ImgRect(G^.Im[J], 0, 0, 31, 31, 0, 1, True);
      ImgRect(G^.Im[J], 4 + (J - 1) * 6, 4, 10 + (J - 1) * 6, 10, PalNear(G^.Im[J], 0), 0, True);
      G^.Im[J].HotX := 0; G^.Im[J].HotY := 0;
    End;
  End;
  If T = RT_HTML Then
  Begin
    TN := '<html><body>Bonjour</body></html>';
    If R^.Raw <> Nil Then FreeB(R^.Raw, 16);
    R^.Raw := AllocB(Length(TN));
    For J := 1 To Length(TN) Do R^.Raw^[J - 1] := Ord(TN[J]);
    R^.RawLen := Length(TN);
  End;
  If Not AddRes(R) Then
  Begin
    Status('Projet plein.');
    Exit;
  End;
  SetColl(TypeKey(R), False);
  OpenRes(R);
  Focus := 1;
  Status(TypeTitle(R^.RType, R^.TName) + ' : nouvelle ressource ' + ResName(R));
End;

Procedure CmdDupRes;
Var C : PRes;
Begin
  If Cur = Nil Then Exit;
  C := ResClone(Cur);
  If C^.RType = RT_STRING Then
  Begin
    ResFree(C);
    Status('Une seule table de cha'#140'nes par langue.');
    Exit;
  End;
  If C^.Id >= 0 Then
  Begin
    C^.Id := NextResId(C^.RType);
    C^.Name := '';
  End
  Else C^.Name := Copy(C^.Name, 1, 58) + '_COPIE';
  If AddRes(C) Then
  Begin
    OpenRes(C);
    Status('Ressource dupliqu'#130'e : ' + ResName(C));
  End;
End;

Procedure CmdDelRes;
Var R : PRes;
Begin
  If Cur = Nil Then Exit;
  R := Cur;
  If Ask('Supprimer la ressource ' + ResLabel(R) + ' ?', MB_YESNO Or MB_QUERY) <> MBID_YES Then Exit;
  DelRes(R);
  HistClean;
  TreeBuild;
  If TrSel >= TrN Then TrSel := TrN - 1;
  If (TrSel >= 0) And (TrSel < TrN) And (TrKind[TrSel] = 1) Then OpenRes(TrRes[TrSel]);
  Status('Ressource supprim'#130'e (Ctrl+Z pour annuler).');
End;

Procedure CmdResMove(Dir : LongInt);
Var K, J : LongInt; T : PRes;
Begin
  If Cur = Nil Then Exit;
  K := IxOf(Cur);
  J := K + Dir;
  While (J >= 1) And (J <= NRes) And (TypeKey(Res[J]) <> TypeKey(Cur)) Do J := J + Dir;
  If (J < 1) Or (J > NRes) Then Exit;
  T := Res[K]; Res[K] := Res[J]; Res[J] := T;
  Modified := True;
  OpenRes(Cur);
End;

{ --- presse-papiers --- }

Procedure ClipText(R : PRes);
Var B : TBuf; Sv : Boolean;
Begin
  BInit(B);
  Sv := InlineImg;
  InlineImg := True;
  RcRes(B, R, ProjDir);
  InlineImg := Sv;
  Dummy := Ord(ClipSendBuf(B));
  BDone(B);
End;

Procedure CmdCopy;
Var K, J, E : LongInt; I : ^TImage;
Begin
  If Cur = Nil Then Exit;
  If Focus = 0 Then
  Begin
    If ClipRes <> Nil Then ResFree(ClipRes);
    ClipRes := ResClone(Cur);
    ClipText(Cur);
    Status('Ressource copi'#130'e (aussi en texte de script dans le presse-papiers).');
    Exit;
  End;
  Case ResKind(Cur) Of
    'D' :
      Begin
        ClipCtlN := 0;
        For K := 1 To Cur^.Dlg^.N Do
          If DSel[K] Then
          Begin
            Inc(ClipCtlN);
            ClipCtl[ClipCtlN] := Cur^.Dlg^.C[K];
          End;
        Status(IStr(ClipCtlN) + ' contr'#147'le(s) copi'#130'(s).');
      End;
    'M' :
      If LCur < Cur^.Mnu^.N Then
      Begin
        E := MSubEnd_(Cur^.Mnu, LCur + 1);
        ClipMIN := 0;
        For J := LCur + 1 To E Do
          If ClipMIN < 64 Then
          Begin
            Inc(ClipMIN);
            ClipMI[ClipMIN] := Cur^.Mnu^.M[J];
            ClipMI[ClipMIN].Level := ClipMI[ClipMIN].Level - Cur^.Mnu^.M[LCur + 1].Level;
          End;
        Status(IStr(ClipMIN) + ' '#130'l'#130'ment(s) de menu copi'#130'(s).');
      End;
    'S' :
      If LCur < Cur^.Str^.N Then
      Begin
        ClipStrId := Cur^.Str^.E[LCur + 1]^.Id; ClipStrNm := Cur^.Str^.E[LCur + 1]^.IdName;
        ClipStrTx := Cur^.Str^.E[LCur + 1]^.Text; ClipStrOk := True;
        Status('Cha'#140'ne copi'#130'e.');
      End;
    'A' :
      If LCur < Cur^.Acc^.N Then
      Begin
        ClipAcc := Cur^.Acc^.A[LCur + 1]; ClipAccOk := True;
        Status('Acc'#130'l'#130'rateur copi'#130'.');
      End;
    'I' :
      Begin
        I := @Cur^.Img^.Im[IIm];
        If ClipImgOk Then ImgFree(ClipImg);
        ImgInit(ClipImg);
        ImgCopy(I^, ClipImg);
        ClipImgOk := True;
        Status('Image copi'#130'e (' + IStr(I^.W) + ' x ' + IStr(I^.H) + ').');
      End;
  Else
    ClipText(Cur);
  End;
End;

Procedure CmdPaste;
Var C : PRes; K, J, P, Lv, N0 : LongInt; B : TBuf; I : ^TImage; X, Y, Cl, M : LongInt;
Begin
  If (Focus = 0) Or (Cur = Nil) Then
  Begin
    If ClipRes <> Nil Then
    Begin
      C := ResClone(ClipRes);
      If (C^.Id >= 0) And (FindResByName(C^.RType, C^.Id, C^.Name) > 0) Then
      Begin
        C^.Id := NextResId(C^.RType); C^.Name := '';
      End
      Else If (C^.Id < 0) And (FindResByName(C^.RType, -1, C^.Name) > 0) Then C^.Name := Copy(C^.Name, 1, 58) + '_COPIE';
      If (C^.RType = RT_STRING) Then
      Begin
        ResFree(C);
        Status('Une seule table de cha'#140'nes par langue.');
        Exit;
      End;
      If AddRes(C) Then OpenRes(C);
      Status('Ressource coll'#130'e : ' + ResName(C));
    End
    Else If ClipGet(B) Then
    Begin
      N0 := NRes;
      RcDir := ProjDir;
      If RcParse(B.P, B.N) And (NRes > N0) Then
      Begin
        UClear;
        Modified := True;
        OpenRes(Res[N0 + 1]);
        Status(IStr(NRes - N0) + ' ressource(s) lue(s) du presse-papiers.');
      End
      Else Status('Le presse-papiers ne contient pas de script de ressources.');
      BDone(B);
    End;
    Exit;
  End;
  Case ResKind(Cur) Of
    'D' :
      If ClipCtlN > 0 Then
      Begin
        Snap(Cur);
        DSelectAll(False);
        For K := 1 To ClipCtlN Do
          If Cur^.Dlg^.N < MaxCtl Then
          Begin
            Inc(Cur^.Dlg^.N);
            Cur^.Dlg^.C[Cur^.Dlg^.N] := ClipCtl[K];
            Cur^.Dlg^.C[Cur^.Dlg^.N].X := ClipCtl[K].X + 6;
            Cur^.Dlg^.C[Cur^.Dlg^.N].Y := ClipCtl[K].Y + 6;
            If (ClipCtl[K].Id > 2) Then Cur^.Dlg^.C[Cur^.Dlg^.N].Id := DlgNextId(Cur^.Dlg);
            Cur^.Dlg^.C[Cur^.Dlg^.N].IdName := '';
            DSel[Cur^.Dlg^.N] := True;
          End;
      End;
    'M' :
      If (ClipMIN > 0) And (Cur^.Mnu^.N + ClipMIN <= MaxMI) Then
      Begin
        Snap(Cur);
        If Cur^.Mnu^.N = 0 Then
        Begin
          P := 1; Lv := 0;
        End
        Else
        Begin
          P := MSubEnd_(Cur^.Mnu, MinI(LCur + 1, Cur^.Mnu^.N)) + 1;
          Lv := Cur^.Mnu^.M[MinI(LCur + 1, Cur^.Mnu^.N)].Level;
        End;
        For J := Cur^.Mnu^.N DownTo P Do Cur^.Mnu^.M[J + ClipMIN] := Cur^.Mnu^.M[J];
        For J := 1 To ClipMIN Do
        Begin
          Cur^.Mnu^.M[P + J - 1] := ClipMI[J];
          Cur^.Mnu^.M[P + J - 1].Level := ClipMI[J].Level + Lv;
        End;
        Cur^.Mnu^.N := Cur^.Mnu^.N + ClipMIN;
        MnuFix(Cur^.Mnu);
        LCur := P - 1;
      End;
    'S' :
      If ClipStrOk And (Cur^.Str^.N < MaxStr) Then
      Begin
        Snap(Cur);
        K := ClipStrId;
        If StrFindId(Cur^.Str, K) > 0 Then K := StrNextId(Cur^.Str);
        Dummy := Ord(StrAdd(Cur^.Str, K, '', ClipStrTx));
        LCur := MaxI(0, StrFindId(Cur^.Str, K) - 1);
      End;
    'A' :
      If ClipAccOk And (Cur^.Acc^.N < MaxAcc) Then
      Begin
        Snap(Cur);
        Inc(Cur^.Acc^.N);
        Cur^.Acc^.A[Cur^.Acc^.N] := ClipAcc;
        LCur := Cur^.Acc^.N - 1;
      End;
    'I' :
      If ClipImgOk Then
      Begin
        Snap(Cur);
        I := @Cur^.Img^.Im[IIm];
        For Y := 0 To MinI(I^.H, ClipImg.H) - 1 Do
          For X := 0 To MinI(I^.W, ClipImg.W) - 1 Do
          Begin
            Cl := ImgRGB(ClipImg, X, Y);
            M := ImgMsk(ClipImg, X, Y);
            If I^.Bpp <= 8 Then Cl := PalNear(I^, Cl)
            Else If I^.Bpp = 32 Then Cl := Cl Or $FF000000;
            If Cur^.Img^.Kind = 1 Then M := 0;
            ImgPut(I^, X, Y, Cl, M);
          End;
      End;
  End;
End;

Procedure CmdDelete;
Begin
  If Cur = Nil Then Exit;
  If Focus = 0 Then
  Begin
    CmdDelRes;
    Exit;
  End;
  Case ResKind(Cur) Of
    'D' : DDeleteSel;
    'M' : MDelete;
    'S' : SDelete;
    'A' : ADelete;
    'V' : VDelete;
    'R' : XDelete;
  End;
End;

{ --- identificateurs --- }

Procedure CmdIdents;
Var Ord_ : Array[1..MaxSym] Of LongInt; N, K, J, T, R, Sel, V : LongInt; Done : Boolean; S1, S2 : String;
Begin
  Done := False;
  Sel := 0;
  Repeat
    N := 0;
    For K := 1 To NSym Do
      If SymSrc[K] < 2 Then
      Begin
        Inc(N);
        Ord_[N] := K;
      End;
    For K := 2 To N Do
    Begin
      T := Ord_[K];
      J := K - 1;
      While (J >= 1) And (UpStr(SymName[Ord_[J]]) > UpStr(SymName[T])) Do
      Begin
        Ord_[J + 1] := Ord_[J];
        Dec(J);
      End;
      Ord_[J + 1] := T;
    End;
    If Not DlgOpen('Identificateurs du projet', 540, 360) Then Exit;
    DlgKind := 30;
    Dummy := DLabel(IStr(N) + ' identificateur(s) (#define). Double-clic : r'#130'f'#130'rences.', 12, 8, 516);
    DLst := DList(12, 32, 404, 316, 11);
    For K := 1 To N Do
    Begin
      RefsOf(SymName[Ord_[K]], SymVal[Ord_[K]]);
      S1 := PadR(SymName[Ord_[K]], 24) + ' ' + PadR(IStr(SymVal[Ord_[K]]), 7) + ' ' + IStr(NFnd) + ' r'#130'f.';
      LAdd(DLst, S1);
    End;
    If (Sel >= 0) And (Sel < N) Then LSetSel(DLst, Sel);
    Dummy := DBtn('~Ajouter...', PBS_PUSHBUTTON, 428, 32, 100, 40);
    Dummy := DBtn('~Modifier...', PBS_PUSHBUTTON, 428, 64, 100, 41);
    Dummy := DBtn('~Supprimer', PBS_PUSHBUTTON, 428, 96, 100, 42);
    Dummy := DBtn('~R'#130'f'#130'rences', PBS_PUSHBUTTON Or PBS_DEFAULT, 428, 128, 100, 43);
    Dummy := DBtn('Fermer', PBS_PUSHBUTTON, 428, 322, 100, ID_CANCEL);
    R := DlgRun(DLst);
    Sel := LSel(DLst);
    DlgClose;
    If (Sel >= 0) And (Sel < N) Then K := Ord_[Sel + 1] Else K := 0;
    Case R Of
      40 :
        Begin
          S1 := 'IDC_NOUVEAU'; S2 := IStr(SymNextVal);
          If Input2('Nouvel identificateur', 'Nom :', 'Valeur :', S1, S2) Then
          Begin
            S1 := UpStr(Trim(S1));
            If (S1 = '') Or (S1[1] In ['0'..'9']) Or Not NumVal(Trim(S2), V) Then Bad('Nom ou valeur invalide.')
            Else If SymFind(S1) > 0 Then Bad('Cet identificateur existe d'#130'j'#133'.')
            Else
            Begin
              SymSet(S1, V, 1);
              HdrDirty := True; Modified := True;
            End;
          End;
        End;
      41 :
        If K > 0 Then
        Begin
          S1 := SymName[K]; S2 := IStr(SymVal[K]);
          If Input2('Modifier l''identificateur', 'Nom :', 'Valeur :', S1, S2) Then
          Begin
            S1 := Trim(S1);
            If (S1 = '') Or Not NumVal(Trim(S2), V) Then Bad('Nom ou valeur invalide.')
            Else If (UpStr(S1) <> UpStr(SymName[K])) And (SymFind(S1) > 0) Then Bad('Ce nom existe d'#130'j'#133'.')
            Else
            Begin
              UClear;
              SymApply(SymName[K], S1, V);
              SymName[K] := Copy(S1, 1, 39); SymVal[K] := V; SymSrc[K] := 1;
            End;
          End;
        End;
      42 :
        If K > 0 Then
        Begin
          RefsOf(SymName[K], SymVal[K]);
          If (NFnd = 0) Or (Ask(SymName[K] + ' est utilis'#130' ' + IStr(NFnd) + ' fois. Le supprimer quand m'#136'me ?',
             MB_YESNO Or MB_WARNING) = MBID_YES) Then
          Begin
            SymDel(K);
            HdrDirty := True; Modified := True;
          End;
        End;
      43 :
        If K > 0 Then
        Begin
          RefsOf(SymName[K], SymVal[K]);
          If NFnd = 0 Then Dummy := Ask(SymName[K] + ' n''est utilis'#130' par aucune ressource.', MB_OK Or MB_INFORMATION)
          Else
          Begin
            J := ListDialog('R'#130'f'#130'rences de ' + SymName[K], SymName[K] + ' = ' + IStr(SymVal[K]) + ' :', 0);
            If J >= 0 Then
            Begin
              GoFound(J + 1);
              Done := True;
            End;
          End;
        End;
    Else
      Done := True;
    End;
  Until Done;
End;

Procedure CmdFind;
Var K : LongInt;
Begin
  If Not InputDialog('Rechercher dans le projet', 'Texte, nom ou num'#130'ro '#133' rechercher :', FindS) Then Exit;
  If Trim(FindS) = '' Then Exit;
  FindAll(Trim(FindS));
  If NFnd = 0 Then
  Begin
    Dummy := Ask('"' + FindS + '" est introuvable.', MB_OK Or MB_INFORMATION);
    Exit;
  End;
  K := ListDialog('R'#130'sultats de la recherche', IStr(NFnd) + ' r'#130'sultat(s) pour "' + FindS + '" :', 0);
  If K >= 0 Then GoFound(K + 1);
End;

Procedure CmdVerify;
Var K : LongInt;
Begin
  Dummy := ProjVerify;
  If NVerMsg = 0 Then
  Begin
    Dummy := Ask('V'#130'rification termin'#130'e : aucun probl'#138'me trouv'#130' dans les ' + IStr(NRes) + ' ressources.',
      MB_OK Or MB_INFORMATION);
    Exit;
  End;
  LdClear;
  For K := 1 To NVerMsg Do LdAdd(VerMsg[K]);
  K := ListDialog('V'#130'rification du projet', IStr(NVerMsg) + ' remarque(s) ; choisissez-en une pour y aller :', 0);
  If (K >= 0) And (VerRes[K + 1] >= 1) And (VerRes[K + 1] <= NRes) Then
  Begin
    OpenRes(Res[VerRes[K + 1]]);
    Focus := 1;
  End;
End;

{ --- proprietes de l'element courant --- }

Procedure CmdItemProps;
Var K : LongInt;
Begin
  If Cur = Nil Then Exit;
  Case ResKind(Cur) Of
    'D' :
      Begin
        K := DFirstSel;
        If (K > 0) And (DSelCount = 1) Then DCtlProps(K) Else DDlgProps;
      End;
    'M' : MProps;
    'S' : SEdit(False);
    'A' : AEdit(False);
    'V' : VEdit;
    'R' : XEdit;
    'I' : ImgOp(cmImgSize);
  End;
End;

Procedure CmdInsert(Kd : LongInt);
Begin
  If Cur = Nil Then Exit;
  Case ResKind(Cur) Of
    'D' : DAddCtl(1, 8, 8);
    'M' : MInsert(Kd);
    'S' : SEdit(True);
    'A' : AEdit(True);
    'V' : VInsert;
    'R' : XInsert;
    'I' : ImgOp(cmImgNew);
  End;
End;

Procedure CmdMove(Dir : LongInt);
Begin
  If Cur = Nil Then Exit;
  If Focus = 0 Then
  Begin
    CmdResMove(Dir);
    Exit;
  End;
  Case ResKind(Cur) Of
    'D' : DTabMove(Dir);
    'M' : MMove(Dir);
    'A' : AMove(Dir);
  End;
End;

Procedure CmdSort;
Var A : PAccTab; K, J : LongInt; T : TAcc;
Begin
  If Cur = Nil Then Exit;
  If ResKind(Cur) = 'A' Then
  Begin
    Snap(Cur);
    A := Cur^.Acc;
    For K := 2 To A^.N Do
    Begin
      T := A^.A[K];
      J := K - 1;
      While (J >= 1) And (A^.A[J].Id > T.Id) Do
      Begin
        A^.A[J + 1] := A^.A[J];
        Dec(J);
      End;
      A^.A[J + 1] := T;
    End;
    Status('Acc'#130'l'#130'rateurs tri'#130's par commande.');
  End
  Else If ResKind(Cur) = 'S' Then Status('La table de cha'#140'nes est toujours tri'#130'e par identificateur.');
End;

Procedure CmdHelp;
Begin
  MClr;
  MAddS('Atelier de ressources OS2-Zero'#10#10);
  MAddS('A gauche, l''arbre du projet : les ressources group'#130'es par type. ');
  MAddS('Cliquez sur une ressource pour l''ouvrir dans l'''#130'diteur de droite. Tab passe de l''arbre '#133' l''');
  MAddS(#130'diteur.'#10#10);
  MAddS('Dialogues : bo'#140'te '#133' outils en haut, glisser pour d'#130'placer, poign'#130'es pour la taille, ');
  MAddS('Maj+clic pour choisir plusieurs contr'#147'les, double-clic pour les propri'#130't'#130's, Ctrl+T pour essayer.'#10);
  MAddS('Menus, cha'#140'nes, acc'#130'l'#130'rateurs, version, donn'#130'es : Inser ajoute, Suppr enl'#138've, ');
  MAddS('Entr'#130'e modifie, Ctrl+Haut/Bas d'#130'place, Ctrl+Droite/Gauche change le niveau d''un menu.'#10);
  MAddS('Images : outils en haut, couleur gauche et droite dans la palette, double-clic sur une case de ');
  MAddS('la palette pour la changer ; T transparent, I inverse (ic'#147'nes et curseurs).'#10#10);
  MAddS('Fichiers : .RC (avec son .H), .RES 16 et 32 bits, .ICO, .CUR, .ANI, .BMP ; importation ');
  MAddS('des ressources Macintosh et GEM (.RSC) ; exportation d''un script OS/2.');
  Dummy := MShow('Aide de l''Atelier de ressources', MB_OK Or MB_INFORMATION);
End;

Procedure CmdKeys;
Begin
  MClr;
  MAddS('Ctrl+N nouveau, Ctrl+O ouvrir, Ctrl+S enregistrer, F9 compiler en .RES'#10);
  MAddS('Ctrl+Z annuler, Ctrl+Y r'#130'tablir, Ctrl+X/C/V couper, copier, coller'#10);
  MAddS('Ctrl+D dupliquer, Ctrl+F rechercher, Ctrl+I identificateurs, Ctrl+E v'#130'rifier'#10);
  MAddS('Ctrl+T essayer le dialogue ou le menu, Ctrl+F6 ressource suivante'#10);
  MAddS('Tab : arbre / '#130'diteur ; Inser, Suppr, Entr'#130'e : '#130'l'#130'ments'#10);
  MAddS('Fl'#138'ches : d'#130'placer les contr'#147'les (Maj : taille) ; + et - : zoom'#10);
  MAddS('Images : 0 '#133' 9 choisissent l''outil, Pg.Pr'#130'c./Pg.Suiv. l''image du groupe');
  Dummy := MShow('Touches', MB_OK Or MB_INFORMATION);
End;

Procedure CmdAbout;
Begin
  MClr;
  MAddS('Atelier de ressources OS2-Zero'#10#10);
  MAddS('Portage pour OS2-Zero de WORKSHOP (DEV-COOLS) : '#130'diteur de ressources '#133' la ');
  MAddS('Resource Workshop, en Presentation Manager.'#10#10);
  MAddS('Dialogues, menus, cha'#140'nes, acc'#130'l'#130'rateurs, VERSIONINFO, RCDATA, bitmaps, ic'#147'nes, ');
  MAddS('curseurs et curseurs anim'#130's ; .RC, .RES 16/32 bits, Macintosh, GEM, script OS/2.'#10#10);
  MAddS('(C) 2026 Sylvain Maltais - www.gladir.com/os2-0');
  Dummy := MShow('A propos de l''Atelier de ressources', MB_OK Or MB_INFORMATION);
End;

Procedure Command(Id : LongInt); Forward;

{ ---------- menus ---------- }

Procedure BuildMenu;
Var K : LongInt;
Begin
  MStart;
  MSubBegin(300, '~Fichier');
  MAdd(cmNew, '~Nouveau projet'#9'Ctrl+N');
  MAdd(cmNewTpl, 'Nouveau d''apr'#138's un ~mod'#138'le');
  MAdd(cmOpen, '~Ouvrir...'#9'Ctrl+O');
  MAdd(cmSave, '~Enregistrer'#9'Ctrl+S');
  MAdd(cmSaveAs, 'Enregistrer ~sous...');
  MAdd(0, '');
  MAdd(cmCompile, '~Compiler en .RES...'#9'F9');
  MAdd(cmExpOs2, 'E~xporter un script OS/2...');
  MAdd(cmImport, '~Importer (RC, RES, image, Mac, GEM)...');
  MAdd(0, '');
  For K := 0 To 3 Do MAdd(cmMru + K, '~' + IStr(K + 1) + ' (vide)');
  MAdd(0, '');
  MAdd(cmQuit, '~Quitter'#9'F3');
  MSubEnd;
  MSubBegin(301, '~Edition');
  MAdd(cmUndo, '~Annuler'#9'Ctrl+Z');
  MAdd(cmRedo, '~R'#130'tablir'#9'Ctrl+Y');
  MAdd(0, '');
  MAdd(cmCut, 'Co~uper'#9'Ctrl+X');
  MAdd(cmCopy, '~Copier'#9'Ctrl+C');
  MAdd(cmPaste, 'C~oller'#9'Ctrl+V');
  MAdd(cmDelete, '~Supprimer'#9'Suppr');
  MAdd(cmDup, 'Dupli~quer la ressource'#9'Ctrl+D');
  MAdd(0, '');
  MAdd(cmItemIns, '~Ins'#130'rer un '#130'l'#130'ment'#9'Inser');
  MAdd(cmItemPopup, 'Ins'#130'rer un sous-m~enu');
  MAdd(cmItemSep, 'Ins'#130'rer un s'#130'~parateur');
  MAdd(cmItemProps, 'Propri'#130't'#130's ~de l'''#130'l'#130'ment'#9'Entr'#130'e');
  MAdd(cmItemUp, '~Monter'#9'Ctrl+Haut');
  MAdd(cmItemDown, 'Desce~ndre'#9'Ctrl+Bas');
  MAdd(cmItemIn, 'Niveau plus ~bas'#9'Ctrl+Droite');
  MAdd(cmItemOut, 'Ni~veau plus haut'#9'Ctrl+Gauche');
  MAdd(cmSort, '~Trier');
  MAdd(0, '');
  MAdd(cmFind, 'Rec~hercher...'#9'Ctrl+F');
  MAdd(cmSelAll, 'Tout s'#130'~lectionner'#9'Ctrl+A');
  MSubEnd;
  MSubBegin(302, '~Ressource');
  MSubBegin(303, '~Nouvelle');
  MAdd(cmNewRes + 0, '~Dialogue');
  MAdd(cmNewRes + 1, '~Menu');
  MAdd(cmNewRes + 2, '~Table de cha'#140'nes');
  MAdd(cmNewRes + 3, '~Acc'#130'l'#130'rateurs');
  MAdd(cmNewRes + 4, '~Version (VERSIONINFO)');
  MAdd(cmNewRes + 5, '~Bitmap...');
  MAdd(cmNewRes + 6, '~Ic'#147'ne...');
  MAdd(cmNewRes + 7, '~Curseur');
  MAdd(cmNewRes + 8, 'Curseur a~nim'#130);
  MAdd(cmNewRes + 9, 'Donn'#130'es (~RCDATA)');
  MAdd(cmNewRes + 10, '~Personnalis'#130'e...');
  MAdd(cmNewRes + 11, '~HTML');
  MAdd(cmNewRes + 12, 'Mani~feste');
  MSubEnd;
  MAdd(cmResProps, '~Propri'#130't'#130's (nom, langue, m'#130'moire)...'#9'Alt+Entr'#130'e');
  MAdd(cmResExport, '~Exporter la ressource...');
  MAdd(cmResUp, '~Monter dans le projet');
  MAdd(cmResDown, '~Descendre dans le projet');
  MAdd(0, '');
  MAdd(cmIdents, '~Identificateurs...'#9'Ctrl+I');
  MAdd(cmVerify, '~V'#130'rifier le projet'#9'Ctrl+E');
  MSubEnd;
  MSubBegin(304, '~Contr'#147'le');
  MSubBegin(305, '~Ajouter');
  For K := 1 To 12 Do MAdd(cmAddCtl + K, DKindName[K]);
  MSubEnd;
  MAdd(0, '');
  MAdd(cmAlignL, 'Aligner '#133' ~gauche');
  MAdd(cmAlignR, 'Aligner '#133' ~droite');
  MAdd(cmAlignT, 'Aligner en ~haut');
  MAdd(cmAlignB, 'Aligner en ~bas');
  MAdd(cmCenterH, '~Centrer horizontalement');
  MAdd(cmCenterV, 'Centrer ~verticalement');
  MAdd(cmSameW, 'M'#136'me ~largeur');
  MAdd(cmSameH, 'M'#136'me ha~uteur');
  MAdd(0, '');
  MAdd(cmTabUp, 'Ordre de ~tabulation : avant');
  MAdd(cmTabDown, 'Ordre de tabulation : a~pr'#138's');
  MAdd(cmShowTab, '~Montrer l''ordre de tabulation');
  MAdd(0, '');
  MAdd(cmDlgProps, 'Pr~opri'#130't'#130's du dialogue...');
  MAdd(cmTest, '~Essayer'#9'Ctrl+T');
  MSubEnd;
  MSubBegin(306, '~Image');
  MSubBegin(307, '~Outil');
  For K := 0 To 9 Do MAdd(cmTool + K, IToolName[K] + #9 + IStr(K));
  MSubEnd;
  MAdd(0, '');
  MAdd(cmImgNew, '~Nouvelle image dans le groupe...');
  MAdd(cmImgDel, '~Supprimer l''image');
  MAdd(cmImgSize, '~Taille...');
  MAdd(cmImgBpp, 'No~mbre de couleurs...');
  MAdd(0, '');
  MAdd(cmFlipH, 'Retourner ~horizontalement');
  MAdd(cmFlipV, 'Retourner ~verticalement');
  MAdd(cmRotate, '~Rotation de 90 degr'#130's');
  MAdd(cmInvert, '~Inverser les couleurs');
  MAdd(cmClear, '~Effacer');
  MAdd(0, '');
  MAdd(cmHotSpot, '~Point chaud...');
  MAdd(cmImgRate, 'Vitesse de l''~animation...');
  MSubEnd;
  MSubBegin(308, '~Options');
  MAdd(cmGrid, '~Grille');
  MAdd(cmSnap, '~Magn'#130'tisme de la grille');
  MAdd(cmGridStep, '~Pas de la grille...');
  MAdd(cmAnim, '~Animation des curseurs');
  MAdd(0, '');
  MAdd(cmZoomIn, '~Zoom avant'#9'+');
  MAdd(cmZoomOut, 'Zoom a~rri'#138're'#9'-');
  MAdd(cmExpand, '~D'#130'plier l''arbre');
  MAdd(cmCollapse, 'Rep~lier l''arbre');
  MAdd(0, '');
  MAdd(cmRes32, '.RES ~32 bits (Win32)');
  MAdd(cmCp1252, 'Scripts en page ~1252 (Windows)');
  MAdd(cmCp850, 'Scripts en page ~850 (OS/2)');
  MAdd(cmInline, '~Images dans le script (hexad'#130'cimal)');
  MSubEnd;
  MSubBegin(309, 'Fe~n'#136'tre');
  For K := 0 To 7 Do MAdd(cmWin + K, '~' + IStr(K + 1) + ' (vide)');
  MAdd(0, '');
  MAdd(cmNextWin, 'Ressource ~suivante'#9'Ctrl+F6');
  MSubEnd;
  MSubBegin(310, '~Aide');
  MAdd(cmHelp, 'Aide ~g'#130'n'#130'rale'#9'F1');
  MAdd(cmKeys, 'Aide sur les ~touches');
  MAdd(0, '');
  MAdd(cmAbout, '~A propos de l''Atelier...');
  MSubEnd;
  MFinish;
  MenuH := WinCreateMenu(Frame, LongInt(@MnTpl));
End;

Procedure MenuText(Id : LongInt; Const S : String);
Begin
  If MenuH <> 0 Then Dummy := WinSendMsg(MenuH, MM_SETITEMTEXT, Id, Z(S));
End;

Procedure SyncMenu;
Var K : LongInt; Kd : Char; S : String;
Begin
  If Cur <> Nil Then Kd := ResKind(Cur) Else Kd := ' ';
  MenuCheck(cmGrid, OptGrid); MenuCheck(cmSnap, OptSnap); MenuCheck(cmShowTab, ShowTab);
  MenuCheck(cmAnim, AnimOn); MenuCheck(cmRes32, Res32Default); MenuCheck(cmCp1252, RcCodePage = 1252);
  MenuCheck(cmCp850, RcCodePage = 850); MenuCheck(cmInline, InlineImg);
  MenuEnable(cmUndo, UN > 0); MenuEnable(cmRedo, RN > 0);
  MenuEnable(cmTest, (Kd = 'D') Or (Kd = 'M'));
  For K := cmAlignL To cmDlgProps Do MenuEnable(K, Kd = 'D');
  For K := 1 To 12 Do MenuEnable(cmAddCtl + K, Kd = 'D');
  For K := cmImgNew To cmImgRate Do MenuEnable(K, Kd = 'I');
  For K := 0 To 9 Do
  Begin
    MenuEnable(cmTool + K, Kd = 'I');
    MenuCheck(cmTool + K, (Kd = 'I') And (ITool = K));
  End;
  MenuEnable(cmItemPopup, Kd = 'M'); MenuEnable(cmItemSep, Kd = 'M');
  MenuEnable(cmItemIn, Kd = 'M'); MenuEnable(cmItemOut, Kd = 'M');
  MenuEnable(cmResProps, Cur <> Nil); MenuEnable(cmResExport, Cur <> Nil); MenuEnable(cmDup, Cur <> Nil);
  For K := 1 To 4 Do
  Begin
    If MruFile[K] <> '' Then S := '~' + IStr(K) + ' ' + MruFile[K] Else S := '~' + IStr(K) + ' (vide)';
    MenuText(cmMru + K - 1, S);
    MenuEnable(cmMru + K - 1, MruFile[K] <> '');
  End;
  HistClean;
  For K := 1 To 8 Do
  Begin
    If Hist[K] <> Nil Then S := '~' + IStr(K) + ' ' + Copy(ResLabel(Hist[K]), 1, 50) Else S := '~' + IStr(K) + ' (vide)';
    MenuText(cmWin + K - 1, S);
    MenuEnable(cmWin + K - 1, Hist[K] <> Nil);
    MenuCheck(cmWin + K - 1, (Hist[K] <> Nil) And (Hist[K] = Cur));
  End;
End;

{ menu contextuel (S : sorte) }
Procedure Context(Kd, X, Y : LongInt);
Var K : LongInt;
Begin
  MStart;
  Case Kd Of
    0 :
      Begin
        MAdd(cmResProps, '~Propri'#130't'#130's...');
        MAdd(cmResExport, '~Exporter...');
        MAdd(cmDup, '~Dupliquer');
        MAdd(cmCopy, '~Copier');
        MAdd(cmPaste, 'C~oller');
        MAdd(cmDelete, '~Supprimer');
        MAdd(0, '');
        MAdd(cmResUp, '~Monter');
        MAdd(cmResDown, 'Desce~ndre');
        MAdd(0, '');
        MSubBegin(303, 'Nouvelle ~ressource');
        For K := 0 To 9 Do MAdd(cmNewRes + K, TypeTitle(NewType[K], ''));
        MSubEnd;
      End;
    1 :
      Begin
        MAdd(cmItemProps, '~Propri'#130't'#130's...');
        MAdd(cmCut, 'Co~uper');
        MAdd(cmCopy, '~Copier');
        MAdd(cmPaste, 'C~oller');
        MAdd(cmDelete, '~Supprimer');
        MAdd(0, '');
        MSubBegin(305, '~Ajouter');
        For K := 1 To 12 Do MAdd(cmAddCtl + K, DKindName[K]);
        MSubEnd;
        MSubBegin(311, 'A~ligner');
        MAdd(cmAlignL, '~Gauche'); MAdd(cmAlignR, '~Droite'); MAdd(cmAlignT, '~Haut'); MAdd(cmAlignB, '~Bas');
        MAdd(cmSameW, 'M'#136'me ~largeur'); MAdd(cmSameH, 'M'#136'me ha~uteur');
        MSubEnd;
        MAdd(cmDlgProps, 'Propri'#130't'#130's du ~dialogue...');
        MAdd(cmTest, '~Essayer');
      End;
  Else
    Begin
      MAdd(cmItemProps, '~Modifier...');
      MAdd(cmItemIns, '~Ins'#130'rer');
      If Cur^.Mnu <> Nil Then
      Begin
        MAdd(cmItemPopup, 'Ins'#130'rer un sous-me~nu');
        MAdd(cmItemSep, 'Ins'#130'rer un s'#130'~parateur');
      End;
      MAdd(cmDelete, '~Supprimer');
      MAdd(cmCopy, '~Copier');
      MAdd(cmPaste, 'C~oller');
      If Cur^.Mnu <> Nil Then MAdd(cmTest, '~Essayer le menu');
    End;
  End;
  MFinish;
  If CtxMenu <> 0 Then Dummy := WinDestroyWindow(CtxMenu);
  CtxMenu := WinCreateMenu(HWND_DESKTOP, LongInt(@MnTpl));
  If CtxMenu <> 0 Then Dummy := WinPopupMenu(Client, Client, CtxMenu, X, CliH - 1 - Y, 0, 0);
End;

Procedure Command(Id : LongInt);
Var S : String; V, K : LongInt;
Begin
  StatMsg := '';
  Case Id Of
    cmNew :
      If ConfirmLose Then
      Begin
        NewSession;
        ProjClear;
        ProjFile := ''; ProjFmt := 1;
        Status('Nouveau projet vide.');
      End;
    cmNewTpl :
      If ConfirmLose Then
      Begin
        NewSession;
        ProjTemplate;
        TreeBuild;
        If NRes > 0 Then OpenRes(Res[1]);
        Status('Nouveau projet d''apr'#138's le mod'#138'le : ' + IStr(NRes) + ' ressources.');
      End;
    cmOpen : CmdOpen;
    cmSave : Dummy := Ord(DoSave);
    cmSaveAs : Dummy := Ord(DoSaveAs);
    cmCompile : CmdCompile;
    cmExpOs2 : CmdExpOs2;
    cmImport : CmdImport;
    cmMru, cmMru + 1, cmMru + 2, cmMru + 3 :
      If (MruFile[Id - cmMru + 1] <> '') And ConfirmLose Then OpenPath(MruFile[Id - cmMru + 1]);
    cmQuit : Dummy := WinPostMsg(Client, WM_CLOSE, 0, 0);
    cmUndo : If DoUndo Then Status('Annul'#130'.') Else Status('Rien '#133' annuler.');
    cmRedo : If DoRedo Then Status('R'#130'tabli.') Else Status('Rien '#133' r'#130'tablir.');
    cmCut :
      Begin
        CmdCopy;
        CmdDelete;
      End;
    cmCopy : CmdCopy;
    cmPaste : CmdPaste;
    cmDelete : CmdDelete;
    cmDup : CmdDupRes;
    cmFind : CmdFind;
    cmSelAll : If (Cur <> Nil) And (ResKind(Cur) = 'D') Then DSelectAll(True);
    cmNewRes .. cmNewRes + 12 : CmdNewRes(Id - cmNewRes);
    cmResProps, cmResLang : If Cur <> Nil Then Dummy := Ord(ResProps(Cur));
    cmResExport : CmdResExport;
    cmIdents : CmdIdents;
    cmVerify : CmdVerify;
    cmResUp : CmdResMove(-1);
    cmResDown : CmdResMove(1);
    cmAddCtl + 1 .. cmAddCtl + 12 :
      If (Cur <> Nil) And (ResKind(Cur) = 'D') Then
      Begin
        DAddCtl(Id - cmAddCtl, SnapV(8), SnapV(8));
        Focus := 1;
      End;
    cmAlignL .. cmSameH : If (Cur <> Nil) And (ResKind(Cur) = 'D') Then DAlign(Id);
    cmTabUp : If (Cur <> Nil) And (ResKind(Cur) = 'D') Then DTabMove(-1);
    cmTabDown : If (Cur <> Nil) And (ResKind(Cur) = 'D') Then DTabMove(1);
    cmDlgProps : If (Cur <> Nil) And (ResKind(Cur) = 'D') Then DDlgProps;
    cmTest :
      If Cur <> Nil Then
      Begin
        If ResKind(Cur) = 'D' Then TestDialog
        Else If ResKind(Cur) = 'M' Then TestMenu;
      End;
    cmItemIns : CmdInsert(0);
    cmItemPopup : CmdInsert(1);
    cmItemSep : CmdInsert(2);
    cmItemProps : CmdItemProps;
    cmItemUp : CmdMove(-1);
    cmItemDown : CmdMove(1);
    cmItemIn : If (Cur <> Nil) And (ResKind(Cur) = 'M') Then MIndent(1);
    cmItemOut : If (Cur <> Nil) And (ResKind(Cur) = 'M') Then MIndent(-1);
    cmSort : CmdSort;
    cmTool .. cmTool + 9 :
      Begin
        ITool := Id - cmTool;
        Status('Outil : ' + IToolName[ITool]);
      End;
    cmImgNew .. cmImgRate : If (Cur <> Nil) And (ResKind(Cur) = 'I') Then ImgOp(Id);
    cmGrid : OptGrid := Not OptGrid;
    cmSnap : OptSnap := Not OptSnap;
    cmGridStep :
      Begin
        S := IStr(OptGridStep);
        If InputDialog('Pas de la grille', 'Pas en unit'#130's de dialogue (2 '#133' 20) :', S) Then
          If NumVal(S, V) And (V >= 2) And (V <= 20) Then OptGridStep := V Else Bad('Valeur invalide.');
      End;
    cmShowTab : ShowTab := Not ShowTab;
    cmAnim : AnimOn := Not AnimOn;
    cmZoomIn, cmZoomOut :
      If Cur <> Nil Then
      Begin
        If Id = cmZoomIn Then V := 1 Else V := -1;
        If ResKind(Cur) = 'D' Then DZm := MaxI(1, MinI(4, DZoom + V))
        Else If ResKind(Cur) = 'I' Then IZm := MaxI(1, MinI(16, IZoom + V));
      End;
    cmExpand : NColl := 0;
    cmCollapse :
      Begin
        NColl := 0;
        For K := 1 To NRes Do
          If Not IsColl(TypeKey(Res[K])) Then SetColl(TypeKey(Res[K]), True);
        TrTop := 0;
      End;
    cmRes32 : Res32Default := Not Res32Default;
    cmCp1252 : RcCodePage := 1252;
    cmCp850 : RcCodePage := 850;
    cmInline : InlineImg := Not InlineImg;
    cmWin .. cmWin + 7 :
      If Hist[Id - cmWin + 1] <> Nil Then
      Begin
        OpenRes(Hist[Id - cmWin + 1]);
        Focus := 1;
      End;
    cmNextWin :
      Begin
        HistClean;
        If Hist[2] <> Nil Then OpenRes(Hist[2])
        Else If NRes > 0 Then OpenRes(Res[1 + IxOf(Cur) Mod NRes]);
      End;
    cmHelp : CmdHelp;
    cmKeys : CmdKeys;
    cmAbout : CmdAbout;
  End;
  If (Id <> cmQuit) And (Client <> 0) Then
  Begin
    AnimSync;
    SetTitle;
    Refresh;
  End;
End;

{ ==================================================================== }
{ Souris et clavier                                                     }
{ ==================================================================== }

Function FloorDiv(A, B : LongInt) : LongInt;
Begin
  If B <= 0 Then B := 1;
  If A >= 0 Then FloorDiv := A Div B Else FloorDiv := -((-A + B - 1) Div B);
End;

Function ShiftDown : Boolean;
Begin
  ShiftDown := (WinGetKeyState(HWND_DESKTOP, VK_SHIFT) And $8000) <> 0;
End;

Procedure EnsureL;
Begin
  If LCur < 0 Then LCur := 0;
  If LCur > ListCount - 1 Then LCur := MaxI(0, ListCount - 1);
  If LCur < LTop Then LTop := LCur;
  If LCur >= LTop + ListVis Then LTop := LCur - ListVis + 1;
  If LTop < 0 Then LTop := 0;
End;

Procedure EnsureT;
Begin
  If TrSel < 0 Then TrSel := 0;
  If TrSel > TrN - 1 Then TrSel := MaxI(0, TrN - 1);
  If TrSel < TrTop Then TrTop := TrSel;
  If TrSel >= TrTop + TrVis Then TrTop := TrSel - TrVis + 1;
  If TrTop < 0 Then TrTop := 0;
End;

{ choisit la ligne K de l'arbre (ouvre la ressource) }
Procedure TreePick(K : LongInt);
Begin
  If (K < 0) Or (K >= TrN) Then Exit;
  TrSel := K;
  EnsureT;
  If TrKind[K] = 1 Then OpenRes(TrRes[K]);
  TrSel := K;
End;

Procedure TreeToggle(K : LongInt);
Var Key : String;
Begin
  If (K < 0) Or (K >= TrN) Or (TrKind[K] <> 0) Then Exit;
  Key := TypeKey(TrRes[K]);
  SetColl(Key, Not IsColl(Key));
  TreeBuild;
  TrSel := K;
  EnsureT;
End;

{ --- arbre --- }

Function TreeMouse(Msg, X, Y : LongInt) : Boolean;
Var K, T : LongInt; R : PRes;
Begin
  TreeMouse := True;
  K := -1;
  If Y >= TitH Then K := TrTop + (Y - TitH) Div RowH;
  If K >= TrN Then K := -1;
  Case Msg Of
    WM_BUTTON1DOWN :
      Begin
        Focus := 0;
        If K < 0 Then Exit;
        If (TrKind[K] = 0) And (X < 16) Then TreeToggle(K)
        Else
        Begin
          TreePick(K);
          If TrKind[K] = 1 Then
          Begin
            TreeDrag := K;
            Dummy := WinSetCapture(HWND_DESKTOP, Client);
          End;
        End;
      End;
    WM_BUTTON1DBLCLK :
      If K >= 0 Then
      Begin
        If TrKind[K] = 0 Then TreeToggle(K)
        Else
        Begin
          TreePick(K);
          Focus := 1;
        End;
      End;
    WM_BUTTON1UP :
      If TreeDrag >= 0 Then
      Begin
        Dummy := WinSetCapture(HWND_DESKTOP, 0);
        If (K >= 0) And (K <> TreeDrag) And (TrKind[K] = 1) And (TypeKey(TrRes[K]) = TypeKey(TrRes[TreeDrag])) Then
        Begin
          R := TrRes[TreeDrag];
          T := IxOf(TrRes[K]);
          ResRemove(R);
          ResInsertAt(R, T);
          Modified := True;
          OpenRes(R);
          Status('Ressource d'#130'plac'#130'e.');
        End;
        TreeDrag := -1;
      End;
    WM_BUTTON2DOWN :
      Begin
        Focus := 0;
        If K >= 0 Then TreePick(K);
        DrawAll;
        Context(0, X, Y);
      End;
  Else
    TreeMouse := False;
  End;
End;

{ --- editeur de dialogue --- }

Function DHitCtl(X, Y : LongInt) : LongInt;
Var K, X1, Y1, X2, Y2 : LongInt;
Begin
  DHitCtl := 0;
  For K := Cur^.Dlg^.N DownTo 1 Do
  Begin
    CtlRect(K, X1, Y1, X2, Y2);
    If (X >= X1 - 1) And (X <= X2 + 1) And (Y >= Y1 - 1) And (Y <= Y2 + 1) Then
    Begin
      { un groupe ne se prend que par son bord }
      If (Cur^.Dlg^.C[K].Cls = CL_BUTTON) And ((Cur^.Dlg^.C[K].Style And $F) = 7) And
         (X > X1 + 4) And (X < X2 - 4) And (Y > Y1 + 16) And (Y < Y2 - 4) Then Continue;
      DHitCtl := K;
      Exit;
    End;
  End;
End;

Function Near(X, Y, HX, HY : LongInt) : Boolean;
Begin
  Near := (Abs(X - HX) <= 3) And (Abs(Y - HY) <= 3);
End;

Function DHitHandle(X, Y : LongInt) : LongInt;
Var K, X1, Y1, X2, Y2, MX, MY : LongInt;
Begin
  DHitHandle := 0;
  If DSelCount <> 1 Then Exit;
  K := DFirstSel;
  CtlRect(K, X1, Y1, X2, Y2);
  MX := (X1 + X2) Div 2; MY := (Y1 + Y2) Div 2;
  If Near(X, Y, X1, Y1) Then DHitHandle := 1
  Else If Near(X, Y, MX, Y1) Then DHitHandle := 2
  Else If Near(X, Y, X2, Y1) Then DHitHandle := 3
  Else If Near(X, Y, X1, MY) Then DHitHandle := 4
  Else If Near(X, Y, X2, MY) Then DHitHandle := 5
  Else If Near(X, Y, X1, Y2) Then DHitHandle := 6
  Else If Near(X, Y, MX, Y2) Then DHitHandle := 7
  Else If Near(X, Y, X2, Y2) Then DHitHandle := 8;
End;

Procedure DSaveOrig;
Var K : LongInt;
Begin
  For K := 1 To Cur^.Dlg^.N Do
  Begin
    DOX_[K] := Cur^.Dlg^.C[K].X; DOY_[K] := Cur^.Dlg^.C[K].Y;
    DOW_[K] := Cur^.Dlg^.C[K].W; DOH_[K] := Cur^.Dlg^.C[K].H;
  End;
  DDlgW := Cur^.Dlg^.W; DDlgH := Cur^.Dlg^.H;
End;

Procedure DDragTo(X, Y : LongInt);
Var D : PDialog; Zm, DX, DY, K : LongInt; C : ^TCtl;
Begin
  D := Cur^.Dlg;
  Zm := DZoom;
  DMx := X; DMy := Y;
  If DDrag = 3 Then Exit;
  If Not DMoved Then
  Begin
    If (Abs(X - DDx) < 3) And (Abs(Y - DDy) < 3) Then Exit;
    { l'etat d'avant le glissement, pour l'annulation }
    For K := 1 To D^.N Do
    Begin
      D^.C[K].X := DOX_[K]; D^.C[K].Y := DOY_[K]; D^.C[K].W := DOW_[K]; D^.C[K].H := DOH_[K];
    End;
    Snap(Cur);
    DMoved := True;
  End;
  DX := FloorDiv(X - DDx + Zm Div 2, Zm); DY := FloorDiv(Y - DDy + Zm Div 2, Zm);
  Case DDrag Of
    1 :
      For K := 1 To D^.N Do
        If DSel[K] Then
        Begin
          D^.C[K].X := SnapV(DOX_[K] + DX); D^.C[K].Y := SnapV(DOY_[K] + DY);
        End;
    2 :
      Begin
        K := DFirstSel;
        If K = 0 Then Exit;
        C := @D^.C[K];
        If DHand In [1, 4, 6] Then
        Begin
          C^.X := SnapV(DOX_[K] + DX);
          C^.W := MaxI(1, DOX_[K] + DOW_[K] - C^.X);
        End;
        If DHand In [3, 5, 8] Then C^.W := MaxI(1, SnapV(DOX_[K] + DOW_[K] + DX) - DOX_[K]);
        If DHand In [1, 2, 3] Then
        Begin
          C^.Y := SnapV(DOY_[K] + DY);
          C^.H := MaxI(1, DOY_[K] + DOH_[K] - C^.Y);
        End;
        If DHand In [6, 7, 8] Then C^.H := MaxI(1, SnapV(DOY_[K] + DOH_[K] + DY) - DOY_[K]);
      End;
    4 :
      Begin
        D^.W := MaxI(16, SnapV(DDlgW + DX));
        D^.H := MaxI(16, SnapV(DDlgH + DY));
      End;
  End;
End;

Function DlgMouse(Msg, X, Y : LongInt) : Boolean;
Var D : PDialog; K, X0, Y0, Zm, DX, DY, X1, Y1, X2, Y2, H : LongInt; Sh : Boolean;
Begin
  DlgMouse := True;
  D := Cur^.Dlg;
  Zm := DZoom;
  DOrigin(X0, Y0);
  Sh := ShiftDown;
  Case Msg Of
    WM_BUTTON1DOWN :
      Begin
        If (Y >= TitH + 3) And (Y <= TitH + 26) Then
        Begin
          K := (X - EdX1 - 4) Div 28;
          If (X >= EdX1 + 4) And (K >= 0) And (K <= 12) Then
          Begin
            DTool := K;
            If K > 0 Then Status('Cliquez dans le dialogue pour ajouter : ' + DKindName[K])
            Else Status('Outil de s'#130'lection.');
          End;
          Exit;
        End;
        If Y < TitH + 30 Then Exit;
        DX := FloorDiv(X - X0, Zm); DY := FloorDiv(Y - Y0, Zm);
        If DTool > 0 Then
        Begin
          If (DX >= 0) And (DY >= 0) And (DX < D^.W) And (DY < D^.H) Then
          Begin
            DAddCtl(DTool, SnapV(DX), SnapV(DY));
            If Not Sh Then DTool := 0;
          End;
          Exit;
        End;
        DDx := X; DDy := Y; DMx := X; DMy := Y; DMoved := False;
        DSaveOrig;
        H := DHitHandle(X, Y);
        If H > 0 Then
        Begin
          DDrag := 2; DHand := H;
        End
        Else If (DSelCount = 0) And Near(X, Y, X0 + D^.W * Zm + 1, Y0 + D^.H * Zm + 1) Then DDrag := 4
        Else
        Begin
          K := DHitCtl(X, Y);
          If K > 0 Then
          Begin
            If Sh Then
            Begin
              DSel[K] := Not DSel[K];
              Exit;
            End;
            If Not DSel[K] Then
            Begin
              DSelectAll(False);
              DSel[K] := True;
            End;
            DDrag := 1;
            Status(ClsText(D^.C[K]) + ' ' + IdText(D^.C[K].Id, D^.C[K].IdName) + ' : ' + IStr(D^.C[K].X) + ', ' +
              IStr(D^.C[K].Y) + ', ' + IStr(D^.C[K].W) + ' x ' + IStr(D^.C[K].H));
          End
          Else
          Begin
            If Not Sh Then DSelectAll(False);
            DDrag := 3;
          End;
        End;
        Dummy := WinSetCapture(HWND_DESKTOP, Client);
      End;
    WM_MOUSEMOVE :
      If DDrag > 0 Then DDragTo(X, Y)
      Else DlgMouse := False;
    WM_BUTTON1UP :
      If DDrag > 0 Then
      Begin
        DDragTo(X, Y);
        If DDrag = 3 Then
          For K := 1 To D^.N Do
          Begin
            CtlRect(K, X1, Y1, X2, Y2);
            If (X1 <= MaxI(DDx, X)) And (X2 >= MinI(DDx, X)) And (Y1 <= MaxI(DDy, Y)) And (Y2 >= MinI(DDy, Y)) And
               ((Abs(X - DDx) > 2) Or (Abs(Y - DDy) > 2)) Then DSel[K] := True;
          End;
        If DMoved Then
        Begin
          K := DFirstSel;
          If (DDrag = 4) Then Status('Dialogue : ' + IStr(D^.W) + ' x ' + IStr(D^.H))
          Else If K > 0 Then Status(IStr(D^.C[K].X) + ', ' + IStr(D^.C[K].Y) + ', ' + IStr(D^.C[K].W) + ' x ' +
            IStr(D^.C[K].H));
        End;
        DDrag := 0;
        Dummy := WinSetCapture(HWND_DESKTOP, 0);
      End;
    WM_BUTTON1DBLCLK :
      Begin
        If Y < TitH + 30 Then Exit;
        K := DHitCtl(X, Y);
        If K > 0 Then
        Begin
          DSelectAll(False);
          DSel[K] := True;
          DrawAll;
          DCtlProps(K);
        End
        Else
        Begin
          DX := FloorDiv(X - X0, Zm); DY := FloorDiv(Y - Y0 + DCaptionH(D), Zm);
          If (DX >= 0) And (DY >= 0) And (DX < D^.W) And (DY < D^.H + 10) Then DDlgProps;
        End;
      End;
    WM_BUTTON2DOWN :
      Begin
        K := DHitCtl(X, Y);
        If (K > 0) And Not DSel[K] Then
        Begin
          DSelectAll(False);
          DSel[K] := True;
        End;
        DrawAll;
        Context(1, X, Y);
      End;
  Else
    DlgMouse := False;
  End;
End;

{ --- editeur en liste --- }

Function ListMouse(Msg, X, Y : LongInt) : Boolean;
Var K, Y0 : LongInt;
Begin
  ListMouse := True;
  Y0 := ListY0 + RowH;
  K := -1;
  If Y >= Y0 Then K := LTop + (Y - Y0) Div RowH;
  If K >= ListCount Then K := -1;
  Case Msg Of
    WM_BUTTON1DOWN :
      If K >= 0 Then
      Begin
        LCur := K;
        EnsureL;
      End;
    WM_BUTTON1DBLCLK :
      If K >= 0 Then
      Begin
        LCur := K;
        DrawAll;
        CmdItemProps;
      End
      Else If Y >= Y0 Then
      Begin
        LCur := ListCount;
        CmdInsert(0);
      End;
    WM_BUTTON2DOWN :
      Begin
        If K >= 0 Then LCur := K;
        DrawAll;
        Context(2, X, Y);
      End;
  Else
    ListMouse := False;
  End;
End;

{ --- editeur d'images --- }

Procedure IPaint(X, Y : LongInt);
Var I : ^TImage; C, P, M : LongInt;
Begin
  I := @Cur^.Img^.Im[IIm];
  If IBtn = 2 Then C := IBg Else C := IFg;
  If ITool = 8 Then C := EraseCol;
  ColPix(I^, C, P, M);
  If Cur^.Img^.Kind = 1 Then M := 0;
  ImgLine(I^, ILX, ILY, X, Y, P, M);
  ILX := X; ILY := Y;
End;

Procedure IShapeTo(X, Y : LongInt);
Var I : ^TImage; C : LongInt;
Begin
  I := @Cur^.Img^.Im[IIm];
  ImgFree(I^);
  ImgInit(I^);
  ImgCopy(ITmp, I^);
  If IBtn = 2 Then C := IBg Else C := IFg;
  If (Cur^.Img^.Kind = 1) And (C < 0) Then C := EraseCol;
  IShape(I^, IX0, IY0, X, Y, C);
End;

Function ImgMouse(Msg, X, Y : LongInt) : Boolean;
Var G : PImgGrp; I : ^TImage; K, TX, X0, Y0, Zm, PX, PY, X1, Y1, X2, Y2, N, C, Btn : LongInt; S : String;
Begin
  ImgMouse := True;
  G := Cur^.Img;
  If G^.N = 0 Then Exit;
  I := @G^.Im[IIm];
  Zm := IZoom;
  ICanvas(X0, Y0);
  PX := FloorDiv(X - X0, Zm); PY := FloorDiv(Y - Y0, Zm);
  If (Msg = WM_BUTTON2DOWN) Or (Msg = WM_BUTTON2UP) Then Btn := 2 Else Btn := 1;
  Case Msg Of
    WM_BUTTON1DOWN, WM_BUTTON2DOWN, WM_BUTTON1DBLCLK :
      Begin
        { outils }
        If (Y >= TitH + 3) And (Y <= TitH + 26) And (X < IPanelX) Then
        Begin
          K := (X - EdX1 - 4) Div 28;
          If (X >= EdX1 + 4) And (K >= 0) And (K <= 9) Then
            If (K < 9) Or (G^.Kind = 3) Or (G^.Kind = 4) Then
            Begin
              ITool := K;
              Status('Outil : ' + IToolName[K]);
            End;
          Exit;
        End;
        { onglets }
        If (Y >= TitH + 30) And (Y <= TitH + 47) And (X < IPanelX) Then
        Begin
          TX := EdX1 + 4;
          For K := 1 To G^.N Do
          Begin
            S := IStr(G^.Im[K].W) + 'x' + IStr(G^.Im[K].H);
            If G^.Kind <> 1 Then S := IStr(K);
            If (X >= TX) And (X <= TX + Length(S) * 8 + 7) Then
            Begin
              ICur := K;
              I := @G^.Im[K];
              S := IStr(I^.W) + ' x ' + IStr(I^.H) + ', ' + IStr(I^.Bpp) + ' bit(s)';
              Status('Image ' + IStr(K) + ' : ' + S);
            End;
            TX := TX + Length(S) * 8 + 10;
          End;
          Exit;
        End;
        { palette }
        If X >= IPanelX Then
        Begin
          N := PalCells(I^);
          For K := 0 To N - 1 Do
          Begin
            PalCell(I^, K, X1, Y1, X2, Y2);
            If (X >= X1) And (X <= X2 + 1) And (Y >= Y1) And (Y <= Y2 + 1) Then
            Begin
              If Msg = WM_BUTTON1DBLCLK Then
              Begin
                If I^.Bpp <= 8 Then
                Begin
                  C := I^.Pal[K];
                  If ColorDlg(C) Then
                  Begin
                    Snap(Cur);
                    Cur^.Img^.Im[IIm].Pal[K] := C;
                  End;
                End
                Else
                Begin
                  C := IFg;
                  If C < 0 Then C := 0;
                  If ColorDlg(C) Then IFg := C;
                End;
              End
              Else If Btn = 2 Then IBg := PalValue(I^, K)
              Else IFg := PalValue(I^, K);
              Exit;
            End;
          End;
          PalCell(I^, N - 1, X1, Y1, X2, Y2);
          Y1 := Y2 + 6;
          If IsIconLike And (Y >= Y1) And (Y <= Y1 + 17) Then
          Begin
            If (X >= IPanelX + 4) And (X <= IPanelX + 34) Then C := -1
            Else If (X >= IPanelX + 40) And (X <= IPanelX + 70) Then C := -2
            Else Exit;
            If Btn = 2 Then IBg := C Else IFg := C;
          End;
          Exit;
        End;
        { toile }
        If Msg = WM_BUTTON1DBLCLK Then Exit;
        If (PX < 0) Or (PY < 0) Or (PX >= I^.W) Or (PY >= I^.H) Then Exit;
        IBtn := Btn;
        Case ITool Of
          7 :
            Begin
              C := PixCol(I^, PX, PY);
              If Btn = 2 Then IBg := C Else IFg := C;
              Status('Couleur prise en ' + IStr(PX) + ', ' + IStr(PY));
              Exit;
            End;
          9 :
            Begin
              Snap(Cur);
              I := @Cur^.Img^.Im[IIm];
              I^.HotX := PX; I^.HotY := PY;
              Status('Point chaud : ' + IStr(PX) + ', ' + IStr(PY));
              Exit;
            End;
          6 :
            Begin
              Snap(Cur);
              I := @Cur^.Img^.Im[IIm];
              If Btn = 2 Then C := IBg Else C := IFg;
              If (G^.Kind = 1) And (C < 0) Then C := EraseCol;
              ColPix(I^, C, X1, Y1);
              If G^.Kind = 1 Then Y1 := 0;
              ImgFill(I^, PX, PY, X1, Y1);
              Exit;
            End;
        End;
        Snap(Cur);
        I := @Cur^.Img^.Im[IIm];
        ILX := PX; ILY := PY; IX0 := PX; IY0 := PY;
        If (ITool = 0) Or (ITool = 8) Then IPaint(PX, PY)
        Else
        Begin
          ImgInit(ITmp);
          ImgCopy(I^, ITmp);
          IShapeTo(PX, PY);
        End;
        IDrag := Btn;
        Dummy := WinSetCapture(HWND_DESKTOP, Client);
      End;
    WM_MOUSEMOVE :
      If IDrag > 0 Then
      Begin
        PX := MaxI(-1, MinI(I^.W, PX)); PY := MaxI(-1, MinI(I^.H, PY));
        If (ITool = 0) Or (ITool = 8) Then IPaint(PX, PY) Else IShapeTo(PX, PY);
      End
      Else
      Begin
        If (PX >= 0) And (PY >= 0) And (PX < I^.W) And (PY < I^.H) And (X < IPanelX) Then
        Begin
          StatMsg := IStr(PX) + ', ' + IStr(PY);
          DrawStatus;
          K := WinGetPS(Client);
          Blit(K, 0, CliH - StatH, CliW - 1, CliH - 1);
          Dummy := WinReleasePS(K);
        End;
        ImgMouse := False;
      End;
    WM_BUTTON1UP, WM_BUTTON2UP :
      If IDrag > 0 Then
      Begin
        PX := MaxI(-1, MinI(I^.W, PX)); PY := MaxI(-1, MinI(I^.H, PY));
        If (ITool = 0) Or (ITool = 8) Then IPaint(PX, PY)
        Else
        Begin
          IShapeTo(PX, PY);
          ImgFree(ITmp);
        End;
        IDrag := 0;
        Dummy := WinSetCapture(HWND_DESKTOP, 0);
      End;
  Else
    ImgMouse := False;
  End;
End;

Function Mouse(Msg, Mp1, Mp2 : LongInt) : Boolean;
Var X, Y : LongInt; Done : Boolean;
Begin
  Mouse := False;
  X := SLo(Mp1); Y := CliH - 1 - SHi(Mp1);
  If (Msg <> WM_MOUSEMOVE) And (Msg <> WM_BUTTON1UP) And (Msg <> WM_BUTTON2UP) Then
  Begin
    Dummy := WinSetFocus(HWND_DESKTOP, Client);
    StatMsg := '';
  End;
  Done := False;
  If (TreeDrag >= 0) Or ((DDrag = 0) And (IDrag = 0) And (X < TreeW - SbW) And (Y < CliH - StatH)) Then
    Done := TreeMouse(Msg, X, Y)
  Else If (Cur <> Nil) And ((DDrag > 0) Or (IDrag > 0) Or ((X >= TreeW) And (Y < CliH - StatH))) Then
  Begin
    If (Msg = WM_BUTTON1DOWN) Or (Msg = WM_BUTTON2DOWN) Or (Msg = WM_BUTTON1DBLCLK) Then Focus := 1;
    Case ResKind(Cur) Of
      'D' : Done := DlgMouse(Msg, X, Y);
      'I' : Done := ImgMouse(Msg, X, Y);
    Else
      Done := ListMouse(Msg, X, Y);
    End;
  End;
  If Done Then
  Begin
    TreeBuild;
    UpdateSb;
    DrawAll;
    AnimSync;
    Mouse := True;
  End;
  If Mp2 = 0 Then ;
End;

{ --- clavier --- }

Function TreeKey(Vk : LongInt; Ct : Boolean) : Boolean;
Begin
  TreeKey := True;
  Case Vk Of
    VK_UP : If Ct Then CmdResMove(-1) Else TreePick(TrSel - 1);
    VK_DOWN : If Ct Then CmdResMove(1) Else TreePick(TrSel + 1);
    VK_PAGEUP : TreePick(MaxI(0, TrSel - TrVis));
    VK_PAGEDOWN : TreePick(MinI(TrN - 1, TrSel + TrVis));
    VK_HOME : TreePick(0);
    VK_END : TreePick(TrN - 1);
    VK_LEFT : If (TrSel < TrN) And (TrKind[TrSel] = 0) And Not IsColl(TypeKey(TrRes[TrSel])) Then TreeToggle(TrSel);
    VK_RIGHT : If (TrSel < TrN) And (TrKind[TrSel] = 0) And IsColl(TypeKey(TrRes[TrSel])) Then TreeToggle(TrSel);
    VK_ENTER, VK_NEWLINE :
      If TrSel < TrN Then
      Begin
        If TrKind[TrSel] = 0 Then TreeToggle(TrSel)
        Else
        Begin
          TreePick(TrSel);
          Focus := 1;
        End;
      End;
    VK_DELETE : CmdDelRes;
  Else
    TreeKey := False;
  End;
End;

Function DlgKey(Vk : LongInt; Sh, Ct : Boolean) : Boolean;
Var D : PDialog; K, DX, DY, F : LongInt;
Begin
  DlgKey := True;
  D := Cur^.Dlg;
  DX := 0; DY := 0;
  Case Vk Of
    VK_LEFT : DX := -1;
    VK_RIGHT : DX := 1;
    VK_UP : DY := -1;
    VK_DOWN : DY := 1;
    VK_DELETE : DDeleteSel;
    VK_ENTER, VK_NEWLINE : CmdItemProps;
    VK_ESC :
      Begin
        DSelectAll(False);
        DTool := 0;
      End;
    VK_TAB, VK_BACKTAB :
      If D^.N > 0 Then
      Begin
        F := DFirstSel;
        If (Vk = VK_BACKTAB) Or Sh Then F := F - 1 Else F := F + 1;
        If F < 1 Then F := D^.N;
        If F > D^.N Then F := 1;
        DSelectAll(False);
        DSel[F] := True;
        Status(IStr(F) + ' / ' + IStr(D^.N) + ' : ' + ClsText(D^.C[F]) + ' "' + D^.C[F].Text + '"');
      End;
  Else
    DlgKey := False;
  End;
  If ((DX <> 0) Or (DY <> 0)) And (DSelCount > 0) Then
  Begin
    Snap(Cur);
    If OptSnap And Not Sh Then
    Begin
      DX := DX * OptGridStep; DY := DY * OptGridStep;
    End;
    For K := 1 To D^.N Do
      If DSel[K] Then
      Begin
        If Sh Then
        Begin
          D^.C[K].W := MaxI(1, D^.C[K].W + DX); D^.C[K].H := MaxI(1, D^.C[K].H + DY);
        End
        Else
        Begin
          D^.C[K].X := D^.C[K].X + DX; D^.C[K].Y := D^.C[K].Y + DY;
        End;
      End;
    K := DFirstSel;
    Status(IStr(D^.C[K].X) + ', ' + IStr(D^.C[K].Y) + ', ' + IStr(D^.C[K].W) + ' x ' + IStr(D^.C[K].H));
  End;
  If Ct Then ;
End;

Function ListKey(Vk : LongInt; Sh, Ct : Boolean) : Boolean;
Begin
  ListKey := True;
  Case Vk Of
    VK_UP : If Ct Then CmdMove(-1) Else Dec(LCur);
    VK_DOWN : If Ct Then CmdMove(1) Else Inc(LCur);
    VK_PAGEUP : LCur := LCur - ListVis;
    VK_PAGEDOWN : LCur := LCur + ListVis;
    VK_HOME : LCur := 0;
    VK_END : LCur := ListCount - 1;
    VK_RIGHT : If Ct And (ResKind(Cur) = 'M') Then MIndent(1) Else ListKey := False;
    VK_LEFT : If Ct And (ResKind(Cur) = 'M') Then MIndent(-1) Else ListKey := False;
    VK_INSERT : CmdInsert(0);
    VK_DELETE : CmdDelete;
    VK_ENTER, VK_NEWLINE : CmdItemProps;
  Else
    ListKey := False;
  End;
  EnsureL;
  If Sh Then ;
End;

Function ImgKey(Vk, Ch : LongInt) : Boolean;
Begin
  ImgKey := True;
  If (Ch >= 48) And (Ch <= 57) Then
  Begin
    ITool := Ch - 48;
    If (ITool = 9) And (Cur^.Img^.Kind <> 3) And (Cur^.Img^.Kind <> 4) Then ITool := 0;
    Status('Outil : ' + IToolName[ITool]);
    Exit;
  End;
  Case Vk Of
    VK_PAGEUP : If ICur > 1 Then Dec(ICur);
    VK_PAGEDOWN : If ICur < Cur^.Img^.N Then Inc(ICur);
    VK_INSERT : ImgOp(cmImgNew);
    VK_DELETE : ImgOp(cmImgDel);
  Else
    ImgKey := False;
  End;
End;

Function KeyChar(Mp1, Mp2 : LongInt) : Boolean;
Var Fl, Vk, Ch : LongInt; Sh, Ct, Vir, Done : Boolean;
Begin
  KeyChar := True;
  Fl := Lo16(Mp1); Vk := Hi16(Mp2); Ch := Lo16(Mp2) And 255;
  If (Fl And KC_KEYUP) <> 0 Then
  Begin
    KeyChar := False;
    Exit;
  End;
  Sh := (Fl And KC_SHIFT) <> 0;
  Ct := (Fl And KC_CTRL) <> 0;
  Vir := (Fl And KC_VIRTUALKEY) <> 0;
  If (Fl And KC_ALT) <> 0 Then
  Begin
    If Vir And ((Vk = VK_ENTER) Or (Vk = VK_NEWLINE)) Then
    Begin
      Command(cmResProps);
      Exit;
    End;
    KeyChar := False;
    Exit;
  End;
  StatMsg := '';
  { Ctrl+lettre }
  If Ct And (((Fl And KC_CHAR) <> 0) Or ((Ch > 0) And (Ch < 32))) And Not Vir Then
  Begin
    If (Ch > 0) And (Ch < 27) Then Ch := Ch + 64;
    Case UpCase(Chr(Ch)) Of
      'N' : Command(cmNew);
      'O' : Command(cmOpen);
      'S' : Command(cmSave);
      'Z' : Command(cmUndo);
      'Y' : Command(cmRedo);
      'X' : Command(cmCut);
      'C' : Command(cmCopy);
      'V' : Command(cmPaste);
      'D' : Command(cmDup);
      'F' : Command(cmFind);
      'A' : Command(cmSelAll);
      'I' : Command(cmIdents);
      'E' : Command(cmVerify);
      'T' : Command(cmTest);
    Else
      KeyChar := False;
    End;
    Exit;
  End;
  Done := False;
  If Vir Then
    Case Vk Of
      VK_F1 :
        Begin
          Command(cmHelp);
          Exit;
        End;
      VK_F3 :
        Begin
          Command(cmQuit);
          Exit;
        End;
      VK_F9 :
        Begin
          Command(cmCompile);
          Exit;
        End;
      VK_F6 :
        Begin
          If Ct Then Command(cmNextWin)
          Else
          Begin
            Focus := 1 - Focus;
            DrawAll;
          End;
          Exit;
        End;
      VK_TAB :
        If (Focus = 0) Or (Cur = Nil) Or (ResKind(Cur) <> 'D') Then
        Begin
          If Cur <> Nil Then Focus := 1 - Focus Else Focus := 0;
          DrawAll;
          Exit;
        End;
    End;
  If (Ch = Ord('+')) Or (Ch = Ord('-')) Then
    If (Cur <> Nil) And ((ResKind(Cur) = 'D') Or (ResKind(Cur) = 'I')) And Not Vir Then
    Begin
      If Ch = Ord('+') Then Command(cmZoomIn) Else Command(cmZoomOut);
      Exit;
    End;
  If (Focus = 0) Or (Cur = Nil) Then
  Begin
    If Vir Then Done := TreeKey(Vk, Ct);
    If Not Done And Vir And (Vk = VK_INSERT) And (Cur <> Nil) Then
    Begin
      Done := True;
      CmdDupRes;
    End;
  End
  Else
    Case ResKind(Cur) Of
      'D' : If Vir Then Done := DlgKey(Vk, Sh, Ct);
      'I' : Done := ImgKey(Vk * Ord(Vir), Ch * Ord(Not Vir));
    Else
      If Vir Then Done := ListKey(Vk, Sh, Ct);
    End;
  If Done Then
  Begin
    TreeBuild;
    EnsureT;
    UpdateSb;
    DrawAll;
    AnimSync;
  End
  Else KeyChar := False;
End;

Procedure VScroll(Cmd, Ps : LongInt);
Var Mx : LongInt;
Begin
  Mx := MaxI(0, TrN - TrVis);
  Case Cmd Of
    SB_LINEUP : Dec(TrTop);
    SB_LINEDOWN : Inc(TrTop);
    SB_PAGEUP : TrTop := TrTop - TrVis;
    SB_PAGEDOWN : TrTop := TrTop + TrVis;
    SB_SLIDERTRACK, SB_SLIDERPOSITION : TrTop := Ps;
  End;
  If TrTop > Mx Then TrTop := Mx;
  If TrTop < 0 Then TrTop := 0;
  UpdateSb;
  DrawAll;
End;

{ ==================================================================== }
{ Boites de dialogue : commandes et notifications                       }
{ ==================================================================== }

Procedure DlgCmd(Id : LongInt);
Var K : LongInt; S : String;
Begin
  Case DlgKind Of
    1 :
      If Id = ID_OK Then FdOk
      Else If Id = ID_CANCEL Then DlgEnd := ID_CANCEL;
    2 :
      If Id = ID_OK Then
      Begin
        LdResult := LSel(LdList);
        If LdResult >= 0 Then DlgEnd := ID_OK Else Dummy := WinAlarm(HWND_DESKTOP, 0);
      End
      Else If Id = ID_CANCEL Then DlgEnd := ID_CANCEL;
    10, 11 :
      If (Id = ID_OK) Or (Id = ID_CANCEL) Then DlgEnd := ID_CANCEL
      Else
      Begin
        S := '';
        For K := 1 To NSym Do
          If (SymSrc[K] < 2) And (W16(SymVal[K]) = Id) Then S := SymName[K];
        If S <> '' Then S := ' (' + S + ')';
        SetText(TestLbl, 'Commande ' + IStr(Id) + S + ' envoy'#130'e.');
      End;
    30 : DlgEnd := Id;
  Else
    If (Id = ID_OK) Or (Id = ID_CANCEL) Then DlgEnd := Id;
  End;
End;

Procedure DlgCtl(Id, Code : LongInt);
Var K : LongInt;
Begin
  Case DlgKind Of
    1 :
      If Id = 11 Then
      Begin
        K := LSel(FdList);
        If Code = LN_ENTER Then FdActivate(K)
        Else If (Code = LN_SELECT) And (K >= 0) And (K < FdN) And (FdKind[K] = 0) Then SetText(FdEdit, FdItem[K]);
      End;
    2 :
      If (Id = 11) And (Code = LN_ENTER) Then
      Begin
        LdResult := LSel(LdList);
        If LdResult >= 0 Then DlgEnd := ID_OK;
      End;
    30 : If (Id = 11) And (Code = LN_ENTER) Then DlgEnd := 43;
    10 :
      If Code = BN_CLICKED Then
      Begin
        If (Id <> ID_OK) And (Id <> ID_CANCEL) Then SetText(TestLbl, 'Contr'#147'le ' + IStr(Id) + ' cliqu'#130'.');
      End;
  End;
End;

{ ==================================================================== }
{ Fenetre principale                                                    }
{ ==================================================================== }

Function MainProc(H, Msg0, Mp1, Mp2 : LongInt) : LongInt;
Begin
  MainProc := 0;
  Case Msg0 Of
    WM_PAINT : PaintAll(H);
    WM_SIZE :
      Begin
        CliW := Lo16(Mp2); CliH := Hi16(Mp2);
        Layout;
        If Client <> 0 Then Dummy := WinInvalidateRect(H, 0, 0);
        UpdateSb;
      End;
    WM_COMMAND : Command(Lo16(Mp1));
    WM_INITMENU : SyncMenu;
    WM_VSCROLL :
      Begin
        VScroll(Hi16(Mp2), SLo(Mp2));
        Dummy := WinSetFocus(HWND_DESKTOP, Client);
      End;
    WM_TIMER :
      Begin
        Inc(AnimFrame);
        If (Cur <> Nil) And (Cur^.Img <> Nil) Then DrawAll;
      End;
    WM_BUTTON1DOWN, WM_BUTTON1DBLCLK, WM_BUTTON2DOWN, WM_MOUSEMOVE, WM_BUTTON1UP, WM_BUTTON2UP :
      If Mouse(Msg0, Mp1, Mp2) Then MainProc := 1 Else MainProc := WinDefWindowProc(H, Msg0, Mp1, Mp2);
    WM_CHAR :
      If KeyChar(Mp1, Mp2) Then MainProc := 1 Else MainProc := WinDefWindowProc(H, Msg0, Mp1, Mp2);
    WM_CLOSE :
      If ConfirmLose Then
      Begin
        IniSave(IniName);
        Dummy := WinPostMsg(H, WM_QUIT, 0, 0);
      End;
  Else
    MainProc := WinDefWindowProc(H, Msg0, Mp1, Mp2);
  End;
End;

{ ==================================================================== }
{ Programme principal                                                   }
{ ==================================================================== }

Const
  SmpDir = 'C:\WORKSHOP';

Procedure SmpGo;
Begin
  ChDir(SmpDir);
  If IOResult <> 0 Then ;
End;

Procedure PmMain;
Var
  Fl, K, Sw, Sh, Fw, Fh : LongInt;
  Rc : Array[0..3] Of LongInt;
  S, U, Arg, T : String;
  TestMode : Boolean;
Begin
  Hab := 0; Hmq := 0;
  Frame := 0; Client := 0; MenuH := 0; CtxMenu := 0; SbH := 0; DlgFr := 0; DlgCl := 0; DlgReg := False;
  DlgKind := 0; TimerMs := 0;
  StatMsg := ''; FdDir := ''; FindS := '';
  CliW := CW0; CliH := CH0; Scr := Nil; ScrCap := 0;
  NRes := 0; NSym := 0; SymReset; NInc := 0; Modified := False; RcCodePage := 1252;
  Cur := Nil; Focus := 0; TrN := 0; TrTop := 0; TrSel := 0; NColl := 0; UN := 0; RN := 0;
  For K := 1 To 8 Do Hist[K] := Nil;
  ClipRes := Nil; ClipCtlN := 0; ClipImgOk := False; ClipMIN := 0; ClipStrOk := False; ClipAccOk := False;
  ShowTab := False; AnimOn := True; InlineImg := False; Dragging := 0; TreeDrag := -1;
  DZm := 0; IZm := 0; DDrag := 0; IDrag := 0; ITool := 0; DTool := 0;
  ProjFile := ''; ProjFmt := 1; Res32Default := True; OptGrid := True; OptSnap := True; OptGridStep := 4;
  For K := 1 To 4 Do MruFile[K] := '';
  S := ParamStr(0);
  K := Length(S);
  While (K > 0) And (S[K] <> '\') Do Dec(K);
  ExeDir := Copy(S, 1, K);
  If ExeDir = '' Then ExeDir := 'C:\';
  IniName := ExeDir + 'WORKSHOP.INI';
  TestMode := False; Arg := '';
  For K := 1 To ParamCount Do
  Begin
    S := ParamStr(K);
    U := UpStr(S);
    If U = '/TEST' Then TestMode := True
    Else If Arg = '' Then Arg := S
    Else Arg := Arg + ' ' + S;
  End;
  Arg := Trim(Arg);
  If (Arg <> '') And (Arg[1] = '"') Then Delete(Arg, 1, 1);
  If (Arg <> '') And (Arg[Length(Arg)] = '"') Then Delete(Arg, Length(Arg), 1);
  If TestMode Then
  Begin
    T := GetEnvS('TEMP');
    If T = '' Then T := GetEnvS('TMP');
    If (T = '') Or (Length(T) < 2) Then T := 'C:\';
    If T[Length(T)] <> '\' Then T := T + '\';
    TestDir := T;
    RunTests;
    Halt(0);
  End;
  IniLoad(IniName);
  If Arg = '' Then SmpGo;
  ProjDir := CurDir;
  InitFont;
  Hab := WinInitialize(0);
  Hmq := WinCreateMsgQueue(Hab, 64);
  Dummy := WinRegisterClass(Hab, Z('WorkshopMain'), LongInt(@MainProc), 0, 0);
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_SIZEBORDER Or FCF_MINBUTTON Or FCF_MAXBUTTON Or FCF_TASKLIST;
  Frame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('WorkshopMain'), Z2(AppName), 0, 0, 0,
                              LongInt(@Client));
  If Frame = 0 Then Halt(1);
  BuildMenu;
  SbH := WinCreateWindow(Client, WC_SCROLLBAR, 0, WS_VISIBLE Or PSBS_VERT, TreeW - SbW, StatH, SbW, CH0 - StatH - TitH,
                         Client, HWND_TOP, 50, 0, 0);
  Rc[0] := 0; Rc[1] := 0; Rc[2] := CW0; Rc[3] := CH0;
  Dummy := WinCalcFrameRect(Frame, LongInt(@Rc), 0);
  Fw := Rc[2] - Rc[0]; Fh := Rc[3] - Rc[1];
  Sw := WinQuerySysValue(HWND_DESKTOP, SV_CXSCREEN); Sh := WinQuerySysValue(HWND_DESKTOP, SV_CYSCREEN);
  If Fw > Sw Then Fw := Sw;
  If Fh > Sh Then Fh := Sh;
  Rc[0] := MaxI(0, (Sw - Fw) Div 2); Rc[1] := MaxI(0, (Sh - Fh) Div 2);
  Dummy := WinSetWindowPos(Frame, HWND_TOP, Rc[0], Rc[1], Fw, Fh, SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or
                           SWP_ACTIVATE);
  Dummy := WinQueryWindowRect(Client, LongInt(@Rc));
  If (Rc[2] - Rc[0] > 0) And (Rc[3] - Rc[1] > 0) Then
  Begin
    CliW := Rc[2] - Rc[0]; CliH := Rc[3] - Rc[1];
  End;
  Layout;
  SetTitle;
  If Arg <> '' Then
  Begin
    S := Arg;
    If Not ((Length(S) >= 2) And (S[2] = ':')) Then S := FullName(S, CurDir);
    OpenPath(S);
  End
  Else
  Begin
    ProjTemplate;
    Modified := False;
    TreeBuild;
    If NRes > 0 Then OpenRes(Res[1]);
    Status('Projet mod'#138'le ; Fichier -> Ouvrir : exemples de ' + SmpDir + '.');
  End;
  Refresh;
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
  DrawAll;
  While WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) <> 0 Do Dummy := WinDispatchMsg(Hab, LongInt(@Qmsg));
  If TimerMs > 0 Then Dummy := WinStopTimer(Hab, Client, 1);
  Dummy := WinDestroyWindow(Frame);
End;
{$ELSE}

{ ==================================================================== }
{ Free Pascal : essais du moteur et creation des exemples               }
{ ==================================================================== }

Procedure FpcMain;
Var
  Arg : String;
Begin
  Arg := '';
  If ParamCount >= 1 Then Arg := ParamStr(1);
  If (UpStr(Arg) = '/EXEMPLES') And (ParamCount >= 2) Then
  Begin
    TestDir := ParamStr(2);
    If TestDir[Length(TestDir)] <> '/' Then TestDir := TestDir + '/';
    MakeExamples;
    Halt(0);
  End;
  TestDir := '';
  If ParamCount >= 1 Then TestDir := ParamStr(1);
  If (TestDir <> '') And (TestDir[Length(TestDir)] <> '/') Then TestDir := TestDir + '/';
  RunTests;
End;
{$ENDIF}

BEGIN
  {$IFDEF OS2PC}
  PmMain;
  {$ELSE}
  FpcMain;
  {$ENDIF}
END.
