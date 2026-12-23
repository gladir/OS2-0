{ NOTEPAD.PAS - Bloc-notes d'OS/2-0 (Presentation Manager).

  Compilation : OS2PC NOTEPAD.PAS NOTEPAD.EXE

  Portage du Bloc-notes de Pasdows 95 (KERNEL/VMM32.PAS, application
  integree au noyau de Pasdows) vers l'API d'OS/2 (PMWIN, PMGPI,
  DOSCALLS) et l'apparence de Warp 3. Les fenetres internes, la barre de
  menus dessinee, les boites Ouvrir et Enregistrer sous dessinees, la
  boite Rechercher dessinee, le presse-papiers et les boites de message
  du noyau de Pasdows sont remplaces par :
   - une fenetre standard de PM a bordure de taille (titre, menu
     systeme, reduction, agrandissement, liste des fenetres) avec ses
     barres de defilement de PM verticale et horizontale ;
   - la barre de menus de PM (Fichier, Edition, Recherche, Affichage,
     Fenetre, Aide ; mnemoniques ~, raccourcis, choix grises a
     l'ouverture du menu) ;
   - des boites de dialogue de PM : Ouvrir et Enregistrer sous (champ du
     nom, repertoire, liste des repertoires et des fichiers, masque),
     Rechercher (champ de saisie, case Respecter la casse, boutons
     Suivant et Annuler) ;
   - WinMessageBox (A propos, question avant de fermer un texte modifie,
     erreurs) ;
   - le presse-papiers de PM (CF_TEXT).
  Comme le Bloc-notes de Pasdows 95 : texte jusqu'a 256 Ko (CR seul en
  memoire, CR LF dans les fichiers ; LF seul et Ctrl+Z acceptes a la
  lecture), selection a la souris ou avec Maj et les fleches, Annuler
  (un second Annuler retablit), Couper, Copier, Coller, Supprimer,
  Selectionner tout, Heure/Date (F5), Rechercher (Ctrl+F) et Suivant
  (F3), question "Voulez-vous enregistrer les modifications ?" avant
  de fermer un texte modifie.

  Onglets (comme le Bloc-notes de Windows 11, avec l'apparence d'OS/2) :
   - une barre d'onglets en haut de la zone client, dessinee en GPI dans
     le style des onglets des carnets de Warp : biseaux gris (blanc en
     haut et a gauche, gris fonce et noir a droite), coin coupe en
     biais ; l'onglet actif est blanc, plus haut, et sans bord du bas :
     il est relie a la page (le texte). Chaque onglet montre le nom du
     fichier (ou "Sans titre", "Sans titre 2"...), une etoile quand le
     texte est modifie et une petite case de fermeture [x] ;
   - trop d'onglets pour la largeur : deux boutons a fleches, comme les
     fleches des carnets d'OS/2, font defiler la barre ;
   - chaque onglet garde son propre etat : texte, nom du fichier,
     encodage, fin de ligne, curseur, selection, defilement, Annuler,
     modifie. Seul l'onglet actif occupe les deux tampons de 256 Ko
     (texte et Annuler) ; les autres sont gardes dans des blocs a leur
     taille (StashTab / LoadTab) ;
   - Ctrl+T (ou Ctrl+N) nouvel onglet, Ctrl+W ou Ctrl+F4 fermer
     l'onglet, Ctrl+Tab / Ctrl+Maj+Tab et Ctrl+PgDn / Ctrl+PgUp onglet
     suivant ou precedent, Alt+1 a Alt+8 tel onglet, Alt+9 le dernier
     (Ctrl+1 a Ctrl+9 aussi, mais le clavier du systeme ne remet pas
     encore Ctrl+chiffre a PM, sauf Ctrl+2), Ctrl+Maj+S enregistrer
     tout, Ctrl+Maj+N nouvelle fenetre ;
   - souris : clic pour choisir, glisser pour reordonner, [x] pour
     fermer, double clic dans le vide de la barre pour un nouvel
     onglet, bouton 2 ou bouton du milieu : menu contextuel (Fermer,
     Fermer les autres, Fermer les onglets a droite, Enregistrer,
     Copier le chemin, Nouvel onglet) ;
   - menu Fenetre : onglet suivant et precedent, liste des documents
     ouverts (coche sur le document courant) ;
   - Ouvrir ouvre le fichier dans un nouvel onglet, sauf si l'onglet
     courant est vide et non modifie ; un fichier deja ouvert est
     seulement active ;
   - fermer le dernier onglet en ouvre un vide (le programme ne se ferme
     que par Fichier - Quitter ou la fermeture de la fenetre) : c'est ce
     que faisait deja Nouveau, qui gardait la fenetre avec un texte
     vide, et Ctrl+W repete ne ferme pas le programme par surprise ;
   - Quitter pose la question d'enregistrement pour chaque document
     modifie (en activant son onglet), puis garde la liste des onglets
     si l'option de session est cochee ;
   - la barre de titre montre le document courant, la barre d'etat
     (ligne, colonne, onglet, encodage, fin de ligne) suit l'onglet.
  Encodages : a l'ouverture, un fichier qui commence par EF BB BF est
  "UTF-8 avec BOM", un fichier dont tous les octets hauts forment des
  suites UTF-8 valides est "UTF-8", sinon "page de codes 850" (le texte
  du systeme). En memoire le texte est toujours en page 850 : les
  caracteres UTF-8 sont convertis (les guillemets, apostrophes, tirets
  et points de suspension typographiques en leurs equivalents ASCII,
  les autres en ?, avec un avertissement), et reconvertis a
  l'enregistrement. La fin de ligne (CR LF, LF ou CR) est reconnue a
  l'ouverture et gardee a l'enregistrement. Fichier - Encodage et
  Fichier - Fin de ligne les changent.
  Page de codes 437 (Fichier - Encodage - Page de codes 437, barre
  d'etat "Page 437") : le jeu de l'IBM PC d'origine. A la lecture,
  chaque octet passe par Unicode (table Cp437U) vers la page 850 ; ce
  qui n'existe pas dans la page 850 (lettres grecques, traits mixtes
  simple/double comme les coins B5-B8 et C6-D8) devient ? avec
  l'avertissement habituel. A l'enregistrement, la page 850 est
  reconvertie (table To437 calculee au demarrage), ? pour ce qui manque
  a la page 437 (avec un avertissement). Reconnaissance : un fichier qui
  n'est pas UTF-8 est lu en page 437 si ses octets B5-B8, BD, BE, C6,
  C7, CF-D8 (traits dans la page 437, lettres dans la page 850) touchent
  plus souvent un trait (B0-DF) qu'une lettre ASCII. Fichier -
  Encodage - Relire avec (page 850, page 437, UTF-8) relit le fichier
  en imposant l'encodage (ForceEnc), quand la reconnaissance se trompe ;
  les autres choix du menu Encodage changent seulement l'encodage de
  l'enregistrement, comme avant.
  Menu Edition (sous-menus en cascade, comme le menu Edition de
  Notepad++) et menu contextuel de la zone d'edition (bouton 2 :
  Annuler, Couper, Copier, Coller, Supprimer, Selectionner tout,
  MAJUSCULE/minuscule, Ligne, Indentation ; sans selection sous le
  pointeur, le curseur va d'abord au point du clic) :
   - Indentation : Augmenter (Tab sur une selection de plusieurs lignes)
     et Diminuer (Maj+Tab) ; l'unite est une tabulation si le document
     indente deja ainsi, sinon TabSz (4) espaces ; Diminuer enleve une
     tabulation ou jusqu'a 4 espaces ;
   - MAJUSCULE/minuscule : MAJUSCULES (Ctrl+Maj+U), minuscules
     (Ctrl+U), Premiere Lettre En Majuscule, Premiere lettre de la
     phrase, Inverser la casse, Casse aleatoire ; sur la selection, ou
     sur le mot sous le curseur ; lettres accentuees de la page 850
     comprises (tables Up850 / Lo850 tirees de Cp850U) ;
   - Ligne : Dupliquer (Ctrl+D), Supprimer les lignes en double (table
     de hachage, la premiere reste), les doubles consecutifs, Separer
     (coupe aux blancs a la largeur de la fenetre), Joindre (Ctrl+J ;
     sans selection : la ligne et la suivante), Deplacer vers le haut
     ou le bas (Ctrl+Maj+Haut/Bas), Enlever les lignes vides (avec ou
     sans blancs), Inserer une ligne vide avant ou apres, Inverser
     l'ordre, Trier aleatoirement, et Trier les lignes : ordre
     lexicographique (avec ou sans la casse), d'entier, decimal (virgule
     ou point), croissant ou decroissant. Tri stable par fusion ; les
     nombres sont compares chiffre par chiffre (pas de virgule
     flottante), les lignes sans nombre viennent en tete ;
   - Commentaire : Commenter/Decommenter (Ctrl+Q), Commenter,
     Decommenter ; le prefixe suit l'extension (// pour .PAS, .C...,
     REM pour .CMD, .BAT, .SYS, ; pour .INI, .ASM, # par defaut...) ;
   - Traitement des espacements : blancs en fin, en debut, aux deux ;
     tabulations en espaces, espaces en tabulations (debut ou tout).
  Les operations de lignes et d'espacements portent sur les lignes de
  la selection, ou sur tout le document sans selection (la ligne
  courante pour Dupliquer, Deplacer, Indentation, Commentaire). Le
  resultat est construit dans WorkB puis remplace la region d'un coup
  (ToolStore, apres Snap) : Annuler (Ctrl+Z) defait chaque operation.
  Les fins de ligne se convertissent par Fichier - Fin de ligne.
  Instance unique : NOTEPAD fichier lance pendant qu'un Bloc-notes est
  ouvert (Explorateur, bureau, ligne de commande) cherche la fenetre
  cliente de classe OS2NOTEPAD (WinBeginEnumWindows, WinWindowFromID
  FID_CLIENT, WinQueryClassName), ecrit le nom du fichier dans la
  memoire partagee nommee \SHAREMEM\NOTEPAD.OPN, poste WM_NPOPEN a la
  fenetre et attend qu'elle ait pris le nom (premier mot remis a 0) :
  le fichier s'ouvre dans un nouvel onglet de la fenetre existante, qui
  passe devant. Sans reponse en 4 secondes, le programme ouvre sa
  propre fenetre. Une boite modale ouverte dans la fenetre existante :
  le nom attend dans une file (minuterie) jusqu'a sa fermeture.
  Affichage - "Ouvrir les fichiers dans une nouvelle fenetre" (ou le
  parametre /N) garde une fenetre par lancement.
  Reglages (OS2.INI, application OS2NOTEPAD) : OpenIn (TABS ou WINDOW),
  Restore (rouvrir les onglets de la session precedente), StatusBar ;
  Count, Active, File0... : onglets de la session.

  Raccourcis : Ctrl+N, Ctrl+T, Ctrl+O, Ctrl+S, Ctrl+Maj+S, Ctrl+W,
  Ctrl+F4, Ctrl+Tab, Ctrl+PgDn, Ctrl+PgUp, Alt+1..9, Ctrl+Z, Ctrl+X,
  Ctrl+C, Ctrl+V (et Maj+Suppr, Ctrl+Inser, Maj+Inser, les touches CUA
  d'OS/2), Ctrl+A, Ctrl+F, F3, F5, Suppr, Ctrl+D, Ctrl+J, Ctrl+U,
  Ctrl+Maj+U, Ctrl+Q, Ctrl+Maj+Haut/Bas, Tab/Maj+Tab ; NOTEPAD fichier ouvre un
  fichier, NOTEPAD /N fichier dans une nouvelle fenetre.
  L'interface suit la variable LANGUAGE de CONFIG.SYS (FR, EN, GR, IT,
  SP).

  Dessin differentiel : une frappe ne redessine plus toute la fenetre.
  Paint garde une empreinte de chaque ligne affichee (caracteres
  visibles, selection, colonne du curseur, bloc), de la barre d'etat et
  de la barre d'onglets ; Redraw recalcule ces empreintes et ne fait
  repeindre (WinInvalidateRect + WinUpdateWindow, bande par bande) que
  ce qui a change : la ligne tapee et la barre d'etat pour un caractere,
  les lignes decalees pour Entree ou Retour arriere. Un defilement, un
  changement de taille ou de premiere colonne redessine tout. Paint ne
  dessine que dans le rectangle rendu par WinBeginPaint.

  Selection rectangulaire (comme Notepad++) : Alt+Maj+fleches (et
  Alt+Maj+Debut, Fin, Pg. prec., Pg. suiv.) ou Alt+glisser ; Copier,
  Couper, Coller (en colonne), Suppr, Retour arriere et la saisie sur
  toutes les lignes du bloc ; voir la partie "selection rectangulaire". }

Program Notepad;

Const
  WM_CREATE = $0001; WM_SIZE = $0007; WM_COMMAND = $0020; WM_PAINT = $0023; WM_TIMER = $0024;
  WM_CLOSE = $0029; WM_QUIT = $002A; WM_CONTROL = $0030; WM_VSCROLL = $0031; WM_HSCROLL = $0032;
  WM_INITMENU = $0033; WM_SETFOCUS = $000F;
  WM_MOUSEMOVE = $0070; WM_BUTTON1DOWN = $0071; WM_BUTTON1UP = $0072; WM_BUTTON1DBLCLK = $0073;
  WM_BUTTON2DOWN = $0074; WM_BUTTON3DOWN = $0077;
  WM_CHAR = $007A;
  WM_USER = $1000; WM_NPOPEN = $104D;
  FCF_TITLEBAR = 1; FCF_SYSMENU = 2; FCF_SIZEBORDER = 8; FCF_MINBUTTON = $10; FCF_MAXBUTTON = $20;
  FCF_VERTSCROLL = $40; FCF_HORZSCROLL = $80; FCF_DLGBORDER = $200; FCF_TASKLIST = $800;
  FID_VERTSCROLL = $8006; FID_HORZSCROLL = $8007; FID_CLIENT = $8008;
  HWND_DESKTOP = 1; HWND_TOP = 3;
  SWP_SIZE = 1; SWP_MOVE = 2; SWP_ZORDER = 4; SWP_SHOW = 8; SWP_ACTIVATE = $80; SWP_RESTORE = $1000;
  WS_VISIBLE = $80000000; WS_TABSTOP = $00020000;
  WC_BUTTON = $FFFF0003; WC_STATIC = $FFFF0005; WC_ENTRYFIELD = $FFFF0006; WC_LISTBOX = $FFFF0007;
  BS_PUSHBUTTON = 0; BS_AUTOCHECKBOX = 2; BS_DEFAULT = $0400;
  SS_TEXT = 1; DT_VCENTER = $0400;
  ES_AUTOSCROLL = 4; ES_MARGIN = 8;
  EM_SETTEXTLIMIT = $0143; EM_SETSEL = $0142;
  BM_QUERYCHECK = $0124; BM_SETCHECK = $0125;
  LM_INSERTITEM = $0161; LM_SELECTITEM = $0164; LM_QUERYSELECTION = $0165; LM_DELETEALL = $016E;
  LN_SELECT = 1; LN_ENTER = 5;
  SBM_SETSCROLLBAR = $01A0; SBM_SETTHUMBSIZE = $01A6;
  SB_LINEUP = 1; SB_LINEDOWN = 2; SB_PAGEUP = 3; SB_PAGEDOWN = 4; SB_SLIDERTRACK = 5; SB_SLIDERPOSITION = 6;
  MM_INSERTITEM = $0180; MM_DELETEITEM = $0181; MM_QUERYITEM = $0182; MM_SETITEMATTR = $0192;
  MIS_TEXT = 1; MIS_SEPARATOR = 4; MIS_SUBMENU = $10;
  MIA_CHECKED = $2000; MIA_DISABLED = $4000;
  MB_OK = 0; MB_YESNOCANCEL = 5; MB_ICONQUESTION = $10; MB_WARNING = $20; MB_INFORMATION = $30;
  MB_MOVEABLE = $4000;
  MBID_YES = 6; MBID_NO = 7;
  KC_CHAR = 1; KC_VIRTUALKEY = 2; KC_SHIFT = 8; KC_CTRL = $10; KC_ALT = $20; KC_KEYUP = $40;
  VK_BACKSPACE = $05; VK_TAB = $06; VK_BACKTAB = $07; VK_NEWLINE = $08; VK_ESC = $0F;
  VK_PAGEUP = $11; VK_PAGEDOWN = $12; VK_END = $13; VK_HOME = $14;
  VK_LEFT = $15; VK_UP = $16; VK_RIGHT = $17; VK_DOWN = $18; VK_DELETE = $1B; VK_ENTER = $1E; VK_INSERT = $1A;
  VK_F3 = $22; VK_F4 = $23; VK_F5 = $24;
  CLR_WHITE = -2; CLR_BLACK = -1; CLR_DARKGRAY = 8; CLR_DARKBLUE = 9; CLR_PALEGRAY = 15;
  { menus }
  idFile = 100; idNew = 101; idOpen = 102; idSave = 103; idSaveAs = 104; idExit = 105;
  idNewTab = 106; idNewWin = 107; idSaveAll = 108; idCloseTab = 109;
  idEdit = 110; idUndo = 111; idCut = 112; idCopy = 113; idPaste = 114; idDel = 115; idSelAll = 116;
  idTime = 117;
  idSearch = 120; idFind = 121; idFindNext = 122;
  idHelpM = 130; idAbout = 131;
  idEncM = 140; idEnc0 = 141; idEnc1 = 142; idEnc2 = 143; idEolM = 145; idEol0 = 146; idEol1 = 147; idEol2 = 148;
  idView = 150; idOptTabs = 151; idOptWin = 152; idOptSess = 153; idOptStat = 154;
  idWindow = 160; idNextTab = 161; idPrevTab = 162;
  idCtxClose = 170; idCtxOthers = 171; idCtxRight = 172; idCtxSave = 173; idCtxPath = 174;
  idWin0 = 200;
  { menu Edition : Indentation, MAJUSCULE/minuscule, Ligne, Trier,
    Commentaire, Traitement des espacements (sous-menus en cascade, aussi
    dans le menu contextuel de la zone d'edition) }
  idEnc3 = 144;
  idRelM = 179; idRel0 = 180;            { Relire avec : 180 + ENC_* }
  idIndM = 300; idIndInc = 301; idIndDec = 302;
  idCaseM = 310; idUpper = 311; idLower = 312; idTitle = 313; idSentence = 314; idInvCase = 315; idRndCase = 316;
  idLineM = 320; idDupLine = 321; idDelDup = 322; idDelDupC = 323; idSplit = 324; idJoin = 325;
  idMoveUp = 326; idMoveDn = 327; idDelEmpty = 328; idDelBlank = 329; idInsAbove = 330; idInsBelow = 331;
  idReverse = 332; idShuffle = 333;
  idSortM = 340; idSort0 = 341;          { 341-345 croissant, 346-350 decroissant }
  idComM = 360; idComTog = 361; idComAdd = 362; idComDel = 363;
  idBlankM = 370; idTrimR = 371; idTrimL = 372; idTrimB = 373; idTab2Sp = 374; idSp2TabL = 375; idSp2TabA = 376;
  { boites de dialogue }
  ID_OK = 1; ID_CANCEL = 2; ID_EF = 20; ID_LIST = 21; ID_CASE = 22;
  NoteMax = 262144;
  ChW = 8; ChH = 16;
  { onglets }
  MaxTabs = 32;
  MaxSR = 256;             { lignes de l'ecran suivies par Redraw }
  TabH = 24;               { hauteur de la barre d'onglets }
  StatBarH = 20;           { hauteur de la barre d'etat }
  ArrW = 18;               { largeur d'un bouton a fleche }
  ShName = '\SHAREMEM\NOTEPAD.OPN';
  CfgApp = 'OS2NOTEPAD';
  { encodages et fins de ligne }
  ENC_850 = 0; ENC_UTF8 = 1; ENC_BOM = 2; ENC_437 = 3;
  TabSz = 4;               { largeur d'une tabulation (conversions, indentation) }
  EOL_CRLF = 0; EOL_LF = 1; EOL_CR = 2;
  { page de codes 850 -> Unicode (80h a FFh) }
  Cp850U : Array[0..127] Of LongInt = (
    $00C7, $00FC, $00E9, $00E2, $00E4, $00E0, $00E5, $00E7, $00EA, $00EB, $00E8, $00EF, $00EE, $00EC, $00C4, $00C5,
    $00C9, $00E6, $00C6, $00F4, $00F6, $00F2, $00FB, $00F9, $00FF, $00D6, $00DC, $00F8, $00A3, $00D8, $00D7, $0192,
    $00E1, $00ED, $00F3, $00FA, $00F1, $00D1, $00AA, $00BA, $00BF, $00AE, $00AC, $00BD, $00BC, $00A1, $00AB, $00BB,
    $2591, $2592, $2593, $2502, $2524, $00C1, $00C2, $00C0, $00A9, $2563, $2551, $2557, $255D, $00A2, $00A5, $2510,
    $2514, $2534, $252C, $251C, $2500, $253C, $00E3, $00C3, $255A, $2554, $2569, $2566, $2560, $2550, $256C, $00A4,
    $00F0, $00D0, $00CA, $00CB, $00C8, $0131, $00CD, $00CE, $00CF, $2518, $250C, $2588, $2584, $00A6, $00CC, $2580,
    $00D3, $00DF, $00D4, $00D2, $00F5, $00D5, $00B5, $00FE, $00DE, $00DA, $00DB, $00D9, $00FD, $00DD, $00AF, $00B4,
    $00AD, $00B1, $2017, $00BE, $00B6, $00A7, $00F7, $00B8, $00B0, $00A8, $00B7, $00B9, $00B3, $00B2, $25A0, $00A0);
  { page de codes 437 (IBM PC d'origine) -> Unicode (80h a FFh) }
  Cp437U : Array[0..127] Of LongInt = (
    $00C7, $00FC, $00E9, $00E2, $00E4, $00E0, $00E5, $00E7, $00EA, $00EB, $00E8, $00EF, $00EE, $00EC, $00C4, $00C5,
    $00C9, $00E6, $00C6, $00F4, $00F6, $00F2, $00FB, $00F9, $00FF, $00D6, $00DC, $00A2, $00A3, $00A5, $20A7, $0192,
    $00E1, $00ED, $00F3, $00FA, $00F1, $00D1, $00AA, $00BA, $00BF, $2310, $00AC, $00BD, $00BC, $00A1, $00AB, $00BB,
    $2591, $2592, $2593, $2502, $2524, $2561, $2562, $2556, $2555, $2563, $2551, $2557, $255D, $255C, $255B, $2510,
    $2514, $2534, $252C, $251C, $2500, $253C, $255E, $255F, $255A, $2554, $2569, $2566, $2560, $2550, $256C, $2567,
    $2568, $2564, $2565, $2559, $2558, $2552, $2553, $256B, $256A, $2518, $250C, $2588, $2584, $258C, $2590, $2580,
    $03B1, $00DF, $0393, $03C0, $03A3, $03C3, $00B5, $03C4, $03A6, $0398, $03A9, $03B4, $221E, $03C6, $03B5, $2229,
    $2261, $00B1, $2265, $2264, $2320, $2321, $00F7, $2248, $00B0, $2219, $00B7, $221A, $207F, $00B2, $25A0, $00A0);

Type
  PByte = ^Byte;
  PLong = ^LongInt;
  TBytes = Array[0..NoteMax + 15] Of Byte;
  PBytes = ^TBytes;
  TLongs = Array[0..NoteMax + 1] Of LongInt;
  PLongs = ^TLongs;
  { etat d'un onglet ; pour l'onglet actif, le texte et l'etat d'edition
    sont dans les variables globales (Buf, Len, Cur...), seuls Enc, Eol
    et UNum servent }
  TTab = Record
    Path : String;
    Txt, Und : PBytes;
    TLen, ULen, TCap, UCap : LongInt;
    TCur, TSel, TTop, TLeft, TUPos : LongInt;
    TUOk, TDirty : Boolean;
    Enc, Eol, UNum : LongInt;
  End;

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
Function WinUpdateWindow(H : LongInt) : LongInt; External 'PMWIN';
Function WinQueryWindowRect(H, P : LongInt) : LongInt; External 'PMWIN';
Function WinSetWindowPos(H, HB, X, Y, Cx, Cy, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinSetWindowText(H, P : LongInt) : LongInt; External 'PMWIN';
Function WinQueryWindowText(H, Cch, P : LongInt) : LongInt; External 'PMWIN';
Function WinMessageBox(HPar, HOwn, PText, PCap, Id, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinSendMsg(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinPostMsg(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinOpenClipbrd(Hab : LongInt) : LongInt; External 'PMWIN';
Function WinEmptyClipbrd(Hab : LongInt) : LongInt; External 'PMWIN';
Function WinSetClipbrdData(Hab, Data, Fmt, Info : LongInt) : LongInt; External 'PMWIN';
Function WinQueryClipbrdData(Hab, Fmt : LongInt) : LongInt; External 'PMWIN';
Function WinCloseClipbrd(Hab : LongInt) : LongInt; External 'PMWIN';
Function WinCreateMenu(HPar, P : LongInt) : LongInt; External 'PMWIN';
Function WinPopupMenu(HPar, HOwn, HMenu, X, Y, Id, Fs : LongInt) : LongInt; External 'PMWIN';
Function WinMapWindowPoints(HFrom, HTo, P, N : LongInt) : LongInt; External 'PMWIN';
Function WinQuerySysValue(HD, Ix : LongInt) : LongInt; External 'PMWIN';
Function WinSetFocus(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinSetActiveWindow(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinSetCapture(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinEnableWindow(H, En : LongInt) : LongInt; External 'PMWIN';
Function WinWindowFromID(H, Id : LongInt) : LongInt; External 'PMWIN';
Function WinCalcFrameRect(H, P, FClient : LongInt) : LongInt; External 'PMWIN';
Function WinSetPresParam(H, Id, Cb, P : LongInt) : LongInt; External 'PMWIN';
Function WinAlarm(HD, Typ : LongInt) : LongInt; External 'PMWIN';
Function WinStartTimer(Hab, H, Id, Dt : LongInt) : LongInt; External 'PMWIN';
Function WinStopTimer(Hab, H, Id : LongInt) : LongInt; External 'PMWIN';
Function WinBeginEnumWindows(H : LongInt) : LongInt; External 'PMWIN';
Function WinGetNextWindow(He : LongInt) : LongInt; External 'PMWIN';
Function WinEndEnumWindows(He : LongInt) : LongInt; External 'PMWIN';
Function WinQueryClassName(H, Cch, P : LongInt) : LongInt; External 'PMWIN';
Function GpiSetColor(Hps, C : LongInt) : LongInt; External 'PMGPI';
Function GpiMove(Hps, P : LongInt) : LongInt; External 'PMGPI';
Function GpiLine(Hps, P : LongInt) : LongInt; External 'PMGPI';
Function PrfQueryProfileString(H, A, K, Df, B, M : LongInt) : LongInt; External 'PMMERGE';
Function PrfWriteProfileString(H, A, K, D : LongInt) : LongInt; External 'PMMERGE';
Function DosScanEnv(PName, PPValue : LongInt) : LongInt; External 'DOSCALLS';
Function DosOpen(PName, PHf, PAct, Cb, Attr, Fl, Mode, PEa : LongInt) : LongInt; External 'DOSCALLS';
Function DosRead(H, B, Cb, PA : LongInt) : LongInt; External 'DOSCALLS';
Function DosWrite(H, B, Cb, PA : LongInt) : LongInt; External 'DOSCALLS';
Function DosClose(H : LongInt) : LongInt; External 'DOSCALLS';
Function DosFindFirst(PSpec, PHDir, Attr, PBuf, CbBuf, PCount, Level : LongInt) : LongInt; External 'DOSCALLS';
Function DosFindNext(HDir, PBuf, CbBuf, PCount : LongInt) : LongInt; External 'DOSCALLS';
Function DosFindClose(HDir : LongInt) : LongInt; External 'DOSCALLS';
Function DosGetDateTime(P : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryCurrentDisk(PDisk, PLogical : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryCurrentDir(Disk, PBuf, PLen : LongInt) : LongInt; External 'DOSCALLS';
Function DosAllocSharedMem(PPb, PName, Cb, Fl : LongInt) : LongInt; External 'DOSCALLS';
Function DosGetNamedSharedMem(PPb, PName, Fl : LongInt) : LongInt; External 'DOSCALLS';
Function DosSleep(Ms : LongInt) : LongInt; External 'DOSCALLS';
Function DosExecPgm(PObj, CbObj, Flags, PArg, PEnv, PRes, PName : LongInt) : LongInt; External 'DOSCALLS';

Var
  Hab, Hmq, Frame, Client, MenuHw, Lang, Dummy : LongInt;
  NameZ, NameZ2, NameZ3, TxtBuf : Array[0..511] Of Byte;
  MenuT : Array[0..16383] Of Byte;
  MenuLen : LongInt;
  Qmsg : Array[0..7] Of LongInt;
  { texte : Buf[0..Len-1], CR seul ; Cur curseur ; Sel ancre (-1 : aucune) ;
    Top debut de la premiere ligne montree, TopLn son numero ; Left
    premiere colonne montree ; NLines nombre de lignes }
  Buf, UndoB : PBytes;
  Len, Cur, Sel, Top, TopLn, Left, NLines, MaxCol : LongInt;
  UndoLen, UndoPos : LongInt;
  UndoOk, Group, Dirty, MouseDown : Boolean;
  NotePath : String;
  FindStr : String;
  FindCase : Boolean;
  { CliW largeur de la zone client ; CliH hauteur de la zone du texte ;
    TxtTop ordonnee du haut du texte (sous la barre d'onglets) ; StatH
    hauteur de la barre d'etat (0 : cachee) }
  CliW, CliH, TxtTop, StatH : LongInt;
  { boites de dialogue }
  DlgEnd : LongInt;
  DlgFr, DlgCl, DlgEf, DlgLb, DlgDl, DlgCk : LongInt;
  FdDir, FdMask, FdRes : String;
  FdSave : Boolean;
  FdN : LongInt;
  FdItem : Array[0..399] Of String[64];
  FindBuf : Array[0..4095] Of Byte;
  RdBuf : Array[0..8191] Of Byte;
  { onglets }
  Tabs : Array[0..MaxTabs - 1] Of TTab;
  NTabs, CurTab, TabFirst, TabLast : LongInt;
  TabX1, TabX2, CloseX, CloseY : Array[0..MaxTabs - 1] Of LongInt;
  ArrowsOn, ShowCurTab : Boolean;
  DragTab, CloseDown, CtxTab, PopH : LongInt;
  LastTitle : String;
  WinSig : LongInt;
  { dessin differentiel (Redraw) : ce que montre l'ecran, releve par
    Paint. PgOk : geometrie connue (PgW... PgLeft) ; RowOk/RowA/RowB :
    empreinte de chaque ligne affichee ; StOk/PStat : barre d'etat ;
    TbOk/PTab : barre d'onglets }
  PgOk : Boolean;
  PgW, PgH, PgT, PgS, PgTop, PgLeft : LongInt;
  RowOk : Array[0..MaxSR - 1] Of Boolean;
  RowA, RowB : Array[0..MaxSR - 1] Of LongInt;
  StOk, TbOk : Boolean;
  PStat : String;
  PTab : LongInt;
  { selection rectangulaire (Alt+Maj+fleches, Alt+glisser) : BkL1/BkC1
    coin d'ancrage, BkL2/BkC2 coin du curseur (ligne, colonne ; la
    colonne peut depasser la fin de la ligne) ; BlkClipN/BlkClipH
    longueur et empreinte du dernier bloc copie (collage en colonne) }
  BlkOn, BlkDrag : Boolean;
  BkL1, BkC1, BkL2, BkC2 : LongInt;
  BlkClipN, BlkClipH : LongInt;
  { reglages }
  OptTabs, OptSession, OptStatus : Boolean;
  { instance unique : memoire partagee, noms en attente, boites modales }
  ShMem : LongInt;
  Pend : Array[0..MaxTabs - 1] Of String;
  NPend, ModalDepth : LongInt;
  { lecture des fichiers }
  LdCR, LdLossy : Boolean;
  ForceEnc : LongInt;      { Relire avec : encodage impose (-1 : reconnu) }
  { outils du menu Edition : WorkB recoit le texte transforme ; LS
    debut de chaque ligne de la region (dans Buf), LIx et LTm listes de
    lignes (ordre de sortie, tri) ; ON longueur ecrite dans WorkB }
  WorkB : PBytes;
  LS, LIx, LTm : PLongs;
  LN, LCap, ON : LongInt;
  SortMode : LongInt;
  SortDesc : Boolean;
  { casse de la page 850, page 850 -> page 437 (0 : absent) }
  Up850, Lo850 : Array[0..255] Of Byte;
  To437 : Array[0..127] Of Byte;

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

Procedure WrL(A, V : LongInt);
Var Q : PLong;
Begin
  Q := Pointer(A);
  Q^ := V;
End;

Function RdL(A : LongInt) : LongInt;
Var Q : PLong;
Begin
  Q := Pointer(A);
  RdL := Q^;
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

Function MinL(A, B : LongInt) : LongInt;
Begin
  If A < B Then MinL := A Else MinL := B;
End;

Function MaxL(A, B : LongInt) : LongInt;
Begin
  If A > B Then MaxL := A Else MaxL := B;
End;

Function UpStr(S : String) : String;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do
    If (S[K] >= 'a') And (S[K] <= 'z') Then S[K] := Chr(Ord(S[K]) - 32);
  UpStr := S;
End;

Function IStr(N : LongInt) : String;
Var S : String;
Begin
  Str(N, S);
  IStr := S;
End;

Function SVal(S : String) : LongInt;
Var K, V : LongInt;
Begin
  V := 0;
  For K := 1 To Length(S) Do
    If (S[K] >= '0') And (S[K] <= '9') Then V := V * 10 + Ord(S[K]) - 48;
  SVal := V;
End;

Function Pad2(N : LongInt) : String;
Begin
  If N < 10 Then Pad2 := '0' + IStr(N) Else Pad2 := IStr(N);
End;

Function GetEnvS(N : String) : String;
Var P : LongInt;
Begin
  P := 0;
  If DosScanEnv(Z(N), LongInt(@P)) = 0 Then GetEnvS := GetZ(P) Else GetEnvS := '';
End;

Procedure LangInit;
Var S : String;
Begin
  S := UpStr(GetEnvS('LANGUAGE'));
  If (S <> '') And (S[1] = '"') Then Delete(S, 1, 1);
  S := Copy(S, 1, 2);
  If (S = '') Or (S = 'FR') Then Lang := 0
  Else If (S = 'GR') Or (S = 'DE') Then Lang := 2
  Else If S = 'IT' Then Lang := 3
  Else If (S = 'SP') Or (S = 'ES') Then Lang := 4
  Else Lang := 1;
End;

{ texte dans la langue courante (page de codes 850) }
Function L(Fr, En, De, It, Es : String) : String;
Begin
  Case Lang Of
    1 : L := En;
    2 : L := De;
    3 : L := It;
    4 : L := Es;
  Else
    L := Fr;
  End;
End;

Function AppName : String;
Begin
  AppName := L('Bloc-notes', 'Notepad', 'Editor', 'Blocco note', 'Bloc de notas');
End;

Function BaseName(S : String) : String;
Var K : LongInt;
Begin
  K := Length(S);
  While (K > 0) And (S[K] <> '\') And (S[K] <> ':') Do Dec(K);
  BaseName := Copy(S, K + 1, 255);
End;

Function DirOf(S : String) : String;
Var K : LongInt;
Begin
  K := Length(S);
  While (K > 0) And (S[K] <> '\') Do Dec(K);
  DirOf := Copy(S, 1, K);
End;

Function MsgBox(T : String; Fl : LongInt) : LongInt;
Var I : LongInt;
Begin
  For I := 1 To Length(T) Do If T[I] = '|' Then T[I] := Chr(10);
  Inc(ModalDepth);
  MsgBox := WinMessageBox(HWND_DESKTOP, Frame, Z(T), Z2(AppName), 0, Fl Or MB_MOVEABLE);
  Dec(ModalDepth);
End;

{ repertoire courant (X:\...\) }
Function CurDir : String;
Var D, Lg, N : LongInt; B : Array[0..259] Of Byte; S : String;
Begin
  D := 0; Lg := 0;
  Dummy := DosQueryCurrentDisk(LongInt(@D), LongInt(@Lg));
  If (D < 1) Or (D > 26) Then D := 3;
  N := 250; B[0] := 0;
  Dummy := DosQueryCurrentDir(0, LongInt(@B), LongInt(@N));
  S := Chr(Ord('A') + D - 1) + ':\' + GetZ(LongInt(@B));
  If S[Length(S)] <> '\' Then S := S + '\';
  CurDir := S;
End;

Function FileExists(P : String) : Boolean;
Var H, A : LongInt;
Begin
  H := 0; A := 0;
  FileExists := False;
  If P = '' Then Exit;
  If DosOpen(Z(P), LongInt(@H), LongInt(@A), 0, 0, 1, $40, 0) = 0 Then
  Begin
    Dummy := DosClose(H);
    FileExists := True;
  End;
End;

{ ------------------------------------------- reglages (OS2.INI) }

Function CfgGet(K : String) : String;
Var B : Array[0..263] Of Byte;
Begin
  B[0] := 0;
  Dummy := PrfQueryProfileString(-1, Z(CfgApp), Z2(K), 0, LongInt(@B), 260);
  CfgGet := GetZ(LongInt(@B));
End;

Procedure CfgPut(K, V : String);
Begin
  Dummy := PrfWriteProfileString(-1, Z(CfgApp), Z2(K), Z3(V));
End;

Procedure LoadOpts;
Var S : String;
Begin
  S := UpStr(CfgGet('OpenIn'));
  OptTabs := S <> 'WINDOW';
  OptSession := CfgGet('Restore') = '1';
  OptStatus := CfgGet('StatusBar') <> '0';
End;

Procedure SaveOpts;
Begin
  If OptTabs Then CfgPut('OpenIn', 'TABS') Else CfgPut('OpenIn', 'WINDOW');
  If OptSession Then CfgPut('Restore', '1') Else CfgPut('Restore', '0');
  If OptStatus Then CfgPut('StatusBar', '1') Else CfgPut('StatusBar', '0');
End;

{ ---------------------------------------------------- texte (CR seul) }

Function LineStart(P : LongInt) : LongInt;
Begin
  While (P > 0) And (Buf^[P - 1] <> 13) Do Dec(P);
  LineStart := P;
End;

Function LineEnd(P : LongInt) : LongInt;
Begin
  While (P < Len) And (Buf^[P] <> 13) Do Inc(P);
  LineEnd := P;
End;

Function LineOf(P : LongInt) : LongInt;
Var I, N : LongInt;
Begin
  N := 0;
  For I := 0 To P - 1 Do If Buf^[I] = 13 Then Inc(N);
  LineOf := N;
End;

{ nombre de lignes et ligne la plus longue (barres de defilement) }
Procedure Measure;
Var I, C : LongInt;
Begin
  NLines := 1; MaxCol := 0; C := 0;
  For I := 0 To Len - 1 Do
    If Buf^[I] = 13 Then
    Begin
      Inc(NLines);
      If C > MaxCol Then MaxCol := C;
      C := 0;
    End
    Else Inc(C);
  If C > MaxCol Then MaxCol := C;
End;

{ geometrie de la zone client : barre d'onglets en haut, barre d'etat
  en bas, texte entre les deux }
Procedure SetGeom(W, H : LongInt);
Begin
  CliW := W;
  If OptStatus Then StatH := StatBarH Else StatH := 0;
  TxtTop := MaxL(StatH + ChH, H - TabH);
  CliH := MaxL(ChH, TxtTop - StatH);
End;

Function Rows : LongInt;
Begin
  Rows := MaxL(1, CliH Div ChH);
End;

Function Cols : LongInt;
Begin
  Cols := MaxL(1, (CliW - 4) Div ChW);
End;

{ --------------------------------------------- noms des onglets }

Function TPath(K : LongInt) : String;
Begin
  If K = CurTab Then TPath := NotePath Else TPath := Tabs[K].Path;
End;

Function TIsDirty(K : LongInt) : Boolean;
Begin
  If K = CurTab Then TIsDirty := Dirty Else TIsDirty := Tabs[K].TDirty;
End;

Function Untitled(N : LongInt) : String;
Var S : String;
Begin
  S := L('Sans titre', 'Untitled', 'Unbenannt', 'Senza nome', 'Sin t'#161'tulo');
  If N > 1 Then S := S + ' ' + IStr(N);
  Untitled := S;
End;

Function TabName(K : LongInt) : String;
Begin
  If TPath(K) = '' Then TabName := Untitled(Tabs[K].UNum) Else TabName := BaseName(TPath(K));
End;

Function TabLabel(K : LongInt) : String;
Begin
  If TIsDirty(K) Then TabLabel := '*' + TabName(K) Else TabLabel := TabName(K);
End;

Function EncName(E : LongInt) : String;
Begin
  Case E Of
    ENC_UTF8 : EncName := 'UTF-8';
    ENC_437 : EncName := L('Page 437', 'Code page 437', 'Codepage 437', 'Codici 437', 'P'#160'gina 437');
    ENC_BOM : EncName := L('UTF-8 avec BOM', 'UTF-8 with BOM', 'UTF-8 mit BOM', 'UTF-8 con BOM', 'UTF-8 con BOM');
  Else
    EncName := L('Page 850', 'Code page 850', 'Codepage 850', 'Codici 850', 'P'#160'gina 850');
  End;
End;

Function EolName(E : LongInt) : String;
Begin
  Case E Of
    EOL_LF : EolName := 'LF (Unix)';
    EOL_CR : EolName := 'CR (Mac)';
  Else
    EolName := 'CR LF';
  End;
End;

Procedure SetTitle;
Var S : String;
Begin
  If (CurTab < 0) Or (CurTab >= NTabs) Then Exit;
  S := TabLabel(CurTab) + ' - ' + AppName;
  If S <> LastTitle Then
  Begin
    LastTitle := S;
    Dummy := WinSetWindowText(Frame, Z(S));
  End;
End;

Procedure UpdateBars;
Var H : LongInt;
Begin
  H := WinWindowFromID(Frame, FID_VERTSCROLL);
  If H <> 0 Then
  Begin
    Dummy := WinSendMsg(H, SBM_SETTHUMBSIZE, Rows Or (MaxL(NLines, 1) Shl 16), 0);
    Dummy := WinSendMsg(H, SBM_SETSCROLLBAR, TopLn, MaxL(0, NLines - 1) Shl 16);
    Dummy := WinEnableWindow(H, Ord(NLines > Rows));
  End;
  H := WinWindowFromID(Frame, FID_HORZSCROLL);
  If H <> 0 Then
  Begin
    Dummy := WinSendMsg(H, SBM_SETTHUMBSIZE, Cols Or (MaxL(MaxCol + 1, 1) Shl 16), 0);
    Dummy := WinSendMsg(H, SBM_SETSCROLLBAR, Left, MaxL(0, MaxCol) Shl 16);
    Dummy := WinEnableWindow(H, Ord(MaxCol >= Cols));
  End;
End;

{ ------------------------------------------- dessin differentiel }

{ Avant, chaque frappe invalidait toute la zone client et Paint la
  repeignait en entier (fond blanc, toutes les lignes, barre d'etat,
  onglets). Maintenant Paint releve ce qu'il a dessine : une empreinte
  par ligne de l'ecran (texte montre a partir de la colonne Left,
  caracteres selectionnes, fin de ligne selectionnee, colonne du
  curseur), le texte de la barre d'etat et une empreinte de la barre
  d'onglets. Redraw recalcule ces empreintes et ne fait redessiner que
  ce qui differe : la ligne touchee par une frappe et la case
  Ligne/colonne de la barre d'etat. Chaque bande de lignes changees est
  dessinee tout de suite (WinInvalidateRect + WinUpdateWindow) : PMWIN
  ne garde qu'un rectangle a mettre a jour par fenetre, et deux zones
  invalidees ensemble deviendraient le rectangle qui les englobe. Si la
  geometrie change (defilement, colonne Left, taille de la fenetre,
  barre d'etat montree ou cachee), toute la zone est redessinee comme
  avant. }

{ lignes et colonnes du bloc rectangulaire (L1 <= L2, C1 <= C2) }
Procedure BlkBounds(Var L1, L2, C1, C2 : LongInt);
Begin
  L1 := MinL(BkL1, BkL2); L2 := MaxL(BkL1, BkL2);
  C1 := MinL(BkC1, BkC2); C2 := MaxL(BkC1, BkC2);
End;

{ selection d'une ligne de l'ecran (ligne Ln du texte, de P a E) :
  caracteres RA <= Q < RB selectionnes ; BRow : ligne du bloc
  rectangulaire ; CaretC : colonne du curseur dans la ligne (-1 : aucun) }
Procedure RowState(Ln, P, E, SA, SB : LongInt; Var RA, RB, CaretC : LongInt; Var BRow : Boolean);
Var L1, L2, C1, C2 : LongInt;
Begin
  RA := SA; RB := SB; CaretC := -1; BRow := False;
  If BlkOn Then
  Begin
    BlkBounds(L1, L2, C1, C2);
    BRow := (Ln >= L1) And (Ln <= L2) And (P <= Len);
    If BRow Then
    Begin
      RA := P + C1; RB := P + C2;
      { bloc de largeur nulle : un curseur sur chaque ligne }
      If C1 = C2 Then CaretC := C1;
    End
    Else
    Begin
      RA := -1; RB := -1;
    End;
    If (Ln = BkL2) And (P <= Len) Then CaretC := BkC2;
  End
  Else If (P <= Len) And (Cur >= P) And (Cur <= E) Then CaretC := Cur - P;
End;

{ empreinte de la ligne de l'ecran (ligne Ln du texte) qui commence a P et
  finit a E (P > Len : ligne vide sous la fin du texte) }
Procedure RowSig(Ln, P, E, SA, SB, Cs : LongInt; Var H1, H2 : LongInt);
Var Q, C, V, CaretC : LongInt; BRow : Boolean;
Begin
  If P > Len Then
  Begin
    H1 := 1; H2 := 1;
    Exit;
  End;
  RowState(Ln, P, E, SA, SB, SA, SB, CaretC, BRow);
  H1 := 5381; H2 := 7;
  Q := P + Left; C := 0;
  While (Q < E) And (C < Cs + 1) Do
  Begin
    V := Buf^[Q];
    If (V = 9) Or (V < 32) Then V := 32;
    V := V * 2 + Ord((Q >= SA) And (Q < SB));
    H1 := (H1 * 33 + V) And $3FFFFFFF;
    H2 := (H2 * 131 + V + C * 7) And $3FFFFFFF;
    Inc(Q); Inc(C);
  End;
  V := C;
  If (Not BRow) And (E >= SA) And (E < SB) And (E - P - Left >= 0) And (E - P - Left <= Cs) Then V := V + 1000;
  If (CaretC >= Left) And (CaretC - Left <= Cs) Then V := V + (CaretC - Left + 1) * 4096;
  H1 := (H1 * 33 + V) And $3FFFFFFF;
  H2 := (H2 * 131 + V + 17) And $3FFFFFFF;
  { partie du bloc au-dela de la fin de la ligne }
  If BRow Then
  Begin
    H1 := (H1 * 33 + (SA - P) + 7) And $3FFFFFFF;
    H2 := (H2 * 131 + (SB - P) * 3 + 1) And $3FFFFFFF;
  End;
End;

{ texte de la barre d'etat (champs separes par #1) }
Function StatusText : String;
Begin
  If StatH = 0 Then
  Begin
    StatusText := '';
    Exit;
  End;
  StatusText := IStr(LineOf(Cur)) + #1 + IStr(Cur - LineStart(Cur)) + #1 + IStr(CurTab) + #1 + IStr(NTabs) + #1 +
                IStr(Tabs[CurTab].Enc) + #1 + IStr(Tabs[CurTab].Eol);
End;

{ empreinte de la barre d'onglets }
Function TabSig : LongInt;
Var K, J, H : LongInt; S : String;
Begin
  H := NTabs * 7919 + CurTab * 131 + TabFirst * 17 + CliW * 3;
  For K := 0 To NTabs - 1 Do
  Begin
    S := TabLabel(K);
    For J := 1 To Length(S) Do H := (H * 31 + Ord(S[J]) + K) And $3FFFFFFF;
  End;
  TabSig := H;
End;

{ toute la zone client sera redessinee }
Procedure RedrawAll;
Begin
  PgOk := False;
  If Client <> 0 Then Dummy := WinInvalidateRect(Client, 0, 0);
End;

{ redessiner tout de suite la bande Y1..Y2 de la zone client }
Procedure RedrawBand(Y1, Y2 : LongInt);
Var Rc : Array[0..3] Of LongInt;
Begin
  Rc[0] := 0; Rc[1] := Y1; Rc[2] := CliW; Rc[3] := Y2;
  Dummy := WinInvalidateRect(Client, LongInt(@Rc), 0);
  Dummy := WinUpdateWindow(Client);
End;

Procedure Redraw;
Var R, R1, P, E, SA, SB, Cs, NR, A, B : LongInt; Same : Boolean;
Begin
  If Client = 0 Then Exit;
  NR := Rows + 1;
  If (Not PgOk) Or (NR > MaxSR) Or (CliW <> PgW) Or (CliH <> PgH) Or (TxtTop <> PgT) Or (StatH <> PgS) Or
     (Top <> PgTop) Or (Left <> PgLeft) Then
  Begin
    RedrawAll;
    Exit;
  End;
  SA := -1; SB := -1;
  If Sel >= 0 Then SelRange(SA, SB);
  Cs := Cols;
  P := Top; R1 := -1;
  For R := 0 To NR Do
  Begin
    Same := True;
    If R < NR Then
    Begin
      If P > Len Then E := P Else E := LineEnd(P);
      RowSig(TopLn + R, P, E, SA, SB, Cs, A, B);
      Same := RowOk[R] And (RowA[R] = A) And (RowB[R] = B);
      P := E + 1;
    End;
    If Not Same Then
    Begin
      If R1 < 0 Then R1 := R;
    End
    Else If R1 >= 0 Then
    Begin
      { lignes R1 a R - 1 changees }
      RedrawBand(MaxL(0, TxtTop - R * ChH), TxtTop - R1 * ChH);
      R1 := -1;
    End;
  End;
  If StatH > 0 Then
    If (Not StOk) Or (StatusText <> PStat) Then RedrawBand(0, StatH);
  If (Not TbOk) Or (TabSig <> PTab) Then RedrawBand(TxtTop, TxtTop + TabH);
End;

{ la premiere ligne montree devient la ligne N }
Procedure SetTopLine(N : LongInt);
Begin
  If N > NLines - 1 Then N := NLines - 1;
  If N < 0 Then N := 0;
  While TopLn < N Do
  Begin
    Top := LineEnd(Top) + 1;
    Inc(TopLn);
  End;
  While TopLn > N Do
  Begin
    Top := LineStart(Top - 1);
    Dec(TopLn);
  End;
End;

{ le curseur reste visible (lignes et colonnes) }
Procedure ShowCaret;
Var Ln, Col : LongInt;
Begin
  Ln := LineOf(Cur);
  If Ln < TopLn Then SetTopLine(Ln)
  Else If Ln >= TopLn + Rows Then SetTopLine(Ln - Rows + 1);
  Col := Cur - LineStart(Cur);
  { bloc rectangulaire : la colonne du curseur peut depasser la ligne }
  If BlkOn Then Col := BkC2;
  If Col < Left Then Left := MaxL(0, Col - 8);
  If Col >= Left + Cols Then Left := Col - Cols + 8;
End;

Procedure SyncUI; Forward;

Procedure Changed;
Begin
  Measure;
  If Top > Len Then Begin Top := 0; TopLn := 0; End;
  Top := LineStart(MinL(Top, Len));
  TopLn := LineOf(Top);
  ShowCaret;
  UpdateBars;
  Redraw;
  SyncUI;
End;

Procedure SelRange(Var A, B : LongInt);
Begin
  A := MinL(Sel, Cur); B := MaxL(Sel, Cur);
End;

{ copie pour Annuler (debut d'un groupe de modifications) }
Procedure Snap;
Begin
  If Group Then Exit;
  Move(Buf^, UndoB^, Len);
  UndoLen := Len; UndoPos := Cur;
  UndoOk := True;
End;

Procedure Undo;
Var I, T, N : LongInt;
Begin
  If Not UndoOk Then Exit;
  { echange : un second Annuler retablit }
  N := MaxL(UndoLen, Len);
  For I := 0 To N - 1 Do
  Begin
    T := Buf^[I]; Buf^[I] := UndoB^[I]; UndoB^[I] := T;
  End;
  T := Len; Len := UndoLen; UndoLen := T;
  T := Cur; Cur := MinL(UndoPos, Len); UndoPos := T;
  Sel := -1; Dirty := True; Group := False;
End;

{ supprimer la selection ; True s'il y en avait une }
Function DelSel : Boolean;
Var A, B : LongInt;
Begin
  DelSel := False;
  If Sel < 0 Then Exit;
  SelRange(A, B);
  Sel := -1;
  If A = B Then Exit;
  Move(Buf^[B], Buf^[A], Len - B);
  Len := Len - (B - A); Cur := A;
  Dirty := True;
  DelSel := True;
End;

{ inserer N octets de Src (texte CR LF : les LF sont retires) }
Procedure InsertText(Src, N : LongInt);
Var I, C : LongInt;
Begin
  For I := 0 To N - 1 Do
  Begin
    C := RdB(Src + I);
    If (C = 10) Or (C = 0) Then Continue;
    If Len >= NoteMax Then
    Begin
      Dummy := WinAlarm(HWND_DESKTOP, 2);
      Break;
    End;
    If Cur < Len Then Move(Buf^[Cur], Buf^[Cur + 1], Len - Cur);
    Buf^[Cur] := C;
    Inc(Len); Inc(Cur);
  End;
  Dirty := True;
End;

Procedure InsertStr(S : String);
Begin
  If S <> '' Then InsertText(LongInt(@S[1]), Length(S));
End;

{ ----------------------------------------------------- presse-papiers }

{ texte CR LF (N octets a l'adresse A) dans le presse-papiers de PM }
Procedure ClipPut(A, N : LongInt);
Begin
  WrB(A + N, 0);
  If WinOpenClipbrd(Hab) <> 0 Then
  Begin
    Dummy := WinEmptyClipbrd(Hab);
    { CF_TEXT, CFI_POINTER : PM copie le texte }
    Dummy := WinSetClipbrdData(Hab, A, 1, $400);
    Dummy := WinCloseClipbrd(Hab);
  End;
End;

Procedure CopySel;
Var A, B, I, K : LongInt; T : PBytes;
Begin
  If Sel < 0 Then Exit;
  SelRange(A, B);
  If A = B Then Exit;
  GetMem(T, (B - A) * 2 + 16);
  K := 0;
  For I := A To B - 1 Do
  Begin
    T^[K] := Buf^[I]; Inc(K);
    If Buf^[I] = 13 Then Begin T^[K] := 10; Inc(K); End;
  End;
  ClipPut(LongInt(T), K);
  FreeMem(T, (B - A) * 2 + 16);
End;

Procedure Paste;
Var A, N : LongInt;
Begin
  If WinOpenClipbrd(Hab) = 0 Then Exit;
  A := WinQueryClipbrdData(Hab, 1);
  If A <> 0 Then
  Begin
    N := 0;
    While (N < NoteMax) And (RdB(A + N) <> 0) Do Inc(N);
    Group := False; Snap; Dummy := DelSel;
    InsertText(A, N);
  End;
  Dummy := WinCloseClipbrd(Hab);
End;

{ ------------------------------------- selection rectangulaire }

{ Comme la selection en colonne de Notepad++ : Alt+Maj+fleches (et
  Alt+Maj+Debut, Fin, Pg. prec., Pg. suiv.) ou Alt+glisser avec la
  souris choisissent un rectangle de texte (lignes BkL1..BkL2, colonnes
  BkC1..BkC2). La colonne du curseur peut depasser la fin des lignes
  (espace virtuel). Sur le bloc :
   - Copier (Ctrl+C, Ctrl+Inser) : chaque ligne du bloc, suivie de CR LF ;
   - Couper (Ctrl+X, Maj+Suppr), Suppr, Retour arriere : le rectangle est
     enleve de chaque ligne ; sur un bloc de largeur nulle (un curseur sur
     chaque ligne), Suppr et Retour arriere enlevent un caractere de
     chaque ligne ;
   - un caractere tape remplace le rectangle sur chaque ligne (saisie sur
     plusieurs lignes a la fois ; les lignes trop courtes sont completees
     par des espaces) ;
   - Coller (Ctrl+V, Maj+Inser) : un texte copie depuis un bloc est colle
     en colonne (une ligne du presse-papiers par ligne du texte, a la
     colonne du bloc), sinon le rectangle est enleve et le texte est colle
     normalement.
  Annuler defait chaque operation (Snap). Une fleche sans Alt, un clic
  sans Alt ou Echap quittent le mode bloc. }

{ debut de la ligne L du texte (-1 : pas de ligne L) }
Function LinePos(L : LongInt) : LongInt;
Var P : LongInt;
Begin
  P := 0;
  While L > 0 Do
  Begin
    P := LineEnd(P);
    If P >= Len Then
    Begin
      LinePos := -1;
      Exit;
    End;
    Inc(P); Dec(L);
  End;
  LinePos := P;
End;

{ Cur suit le coin du curseur du bloc (au plus la fin de sa ligne) }
Procedure BlkSync;
Var P : LongInt;
Begin
  P := LinePos(BkL2);
  If P < 0 Then P := LineStart(Len);
  Cur := MinL(P + BkC2, LineEnd(P));
  Sel := -1;
End;

Procedure BlkStart;
Begin
  If BlkOn Then Exit;
  BkL1 := LineOf(Cur); BkC1 := Cur - LineStart(Cur);
  BkL2 := BkL1; BkC2 := BkC1;
  Sel := -1;
  BlkOn := True;
End;

Procedure BlkEnd;
Begin
  If Not BlkOn Then Exit;
  BlkOn := False; BlkDrag := False;
End;

{ debuts des lignes L1..L2 (tableau alloue par l'appelant : L2-L1+1) }
Procedure BlkStarts(L1, L2 : LongInt; T : PLongs);
Var L, P : LongInt;
Begin
  P := LinePos(L1);
  For L := L1 To L2 Do
  Begin
    T^[L - L1] := P;
    If P < 0 Then Continue;
    P := LineEnd(P);
    If P >= Len Then P := -1 Else Inc(P);
  End;
End;

{ empreinte d'un texte (reconnaitre au collage un bloc copie) }
Function BlkHash(A, N : LongInt) : LongInt;
Var I, H : LongInt;
Begin
  H := N * 7 + 3;
  For I := 0 To N - 1 Do H := (H * 31 + RdB(A + I)) And $3FFFFFFF;
  BlkHash := H;
End;

Procedure BlkCopy;
Var L1, L2, C1, C2, L, P, E, A, B, I, K, Sz : LongInt; T : PBytes; St : PLongs;
Begin
  If Not BlkOn Then Exit;
  BlkBounds(L1, L2, C1, C2);
  Sz := (L2 - L1 + 1) * (C2 - C1 + 2) + 16;
  GetMem(T, Sz);
  GetMem(St, (L2 - L1 + 1) * 4);
  BlkStarts(L1, L2, St);
  K := 0;
  For L := L1 To L2 Do
  Begin
    P := St^[L - L1];
    If P >= 0 Then
    Begin
      E := LineEnd(P);
      A := MinL(P + C1, E); B := MinL(P + C2, E);
      For I := A To B - 1 Do Begin T^[K] := Buf^[I]; Inc(K); End;
    End;
    T^[K] := 13; T^[K + 1] := 10; K := K + 2;
  End;
  ClipPut(LongInt(T), K);
  BlkClipN := K; BlkClipH := BlkHash(LongInt(T), K);
  FreeMem(St, (L2 - L1 + 1) * 4);
  FreeMem(T, Sz);
End;

{ ouvrir N octets a la position A (False : texte plein) }
Function BlkGap(A, N : LongInt) : Boolean;
Begin
  BlkGap := False;
  If Len + N > NoteMax Then Exit;
  If A < Len Then Move(Buf^[A], Buf^[A + N], Len - A);
  Len := Len + N;
  BlkGap := True;
End;

{ Modifier chaque ligne du bloc. Mode 0 : enlever le rectangle ; 1 :
  le remplacer par le caractere Ch ; 2 : Retour arriere ; 3 : Suppr.
  Les lignes sont traitees de la derniere a la premiere : les debuts des
  lignes du dessus ne bougent pas. }
Procedure BlkEdit(Mode, Ch : LongInt);
Var L1, L2, C1, C2, L, P, E, A, B, N, NC : LongInt; St : PLongs; Full : Boolean;
Begin
  If Not BlkOn Then Exit;
  BlkBounds(L1, L2, C1, C2);
  If (C1 <> C2) And (Mode >= 2) Then Mode := 0;
  If (Mode = 2) And (C1 = 0) Then Exit;
  Group := False; Snap;
  GetMem(St, (L2 - L1 + 1) * 4);
  BlkStarts(L1, L2, St);
  Full := False;
  For L := L2 DownTo L1 Do
  Begin
    P := St^[L - L1];
    If P < 0 Then Continue;
    E := LineEnd(P);
    Case Mode Of
      2 : Begin A := MinL(P + C1 - 1, E); B := MinL(P + C1, E); End;
      3 : Begin A := MinL(P + C1, E); B := MinL(P + C1 + 1, E); End;
    Else
      A := MinL(P + C1, E); B := MinL(P + C2, E);
    End;
    If B > A Then
    Begin
      Move(Buf^[B], Buf^[A], Len - B);
      Len := Len - (B - A);
      E := E - (B - A);
    End;
    If Mode = 1 Then
    Begin
      { completer la ligne par des espaces jusqu'a la colonne C1 }
      N := P + C1 - E;
      If N < 0 Then N := 0;
      If Not BlkGap(E, N) Then Begin Full := True; Break; End;
      FillChar(Buf^[E], N, 32);
      If Not BlkGap(P + C1, 1) Then Begin Full := True; Break; End;
      Buf^[P + C1] := Ch;
    End;
  End;
  FreeMem(St, (L2 - L1 + 1) * 4);
  If Full Then Dummy := WinAlarm(HWND_DESKTOP, 2);
  Case Mode Of
    1 : NC := C1 + 1;
    2 : NC := C1 - 1;
  Else
    NC := C1;
  End;
  BkC1 := NC; BkC2 := NC;
  Dirty := True;
  BlkSync;
End;

{ coller en colonne le texte A (N octets, lignes CR LF) a partir de la
  ligne L1, colonne C1 ; True si fait }
Function BlkPasteCol(A, N : LongInt) : Boolean;
Var L1, L2, C1, C2, NL, I, K, L, P, E, Pad, W, LastW : LongInt; St, LA, LW : PLongs;
Begin
  BlkPasteCol := False;
  { lignes du presse-papiers (sans la fin de ligne finale) }
  NL := 0;
  For I := 0 To N - 1 Do If RdB(A + I) = 10 Then Inc(NL);
  If (N > 0) And (RdB(A + N - 1) <> 10) Then Inc(NL);
  If NL = 0 Then Exit;
  GetMem(LA, NL * 4); GetMem(LW, NL * 4);
  K := 0; I := 0;
  While (I < N) And (K < NL) Do
  Begin
    LA^[K] := A + I; W := 0;
    While (I < N) And (RdB(A + I) <> 10) Do Begin Inc(I); Inc(W); End;
    If (W > 0) And (RdB(A + I - 1) = 13) Then Dec(W);
    LW^[K] := W; Inc(K); Inc(I);
  End;
  If BlkOn Then
  Begin
    BlkEdit(0, 0);
    BlkBounds(L1, L2, C1, C2);
  End
  Else
  Begin
    L1 := LineOf(Cur); C1 := Cur - LineStart(Cur);
  End;
  { ajouter des lignes au bout du texte si besoin }
  Measure;
  While (L1 + NL > NLines) And (Len < NoteMax) Do
  Begin
    Buf^[Len] := 13; Inc(Len); Inc(NLines);
  End;
  L2 := MinL(L1 + NL - 1, NLines - 1);
  GetMem(St, (L2 - L1 + 1) * 4);
  BlkStarts(L1, L2, St);
  LastW := 0;
  For L := L2 DownTo L1 Do
  Begin
    P := St^[L - L1];
    If P < 0 Then Continue;
    E := LineEnd(P);
    Pad := P + C1 - E;
    If Pad < 0 Then Pad := 0;
    W := LW^[L - L1];
    If Not BlkGap(E, Pad) Then Break;
    FillChar(Buf^[E], Pad, 32);
    If Not BlkGap(P + C1, W) Then Break;
    For I := 0 To W - 1 Do Buf^[P + C1 + I] := RdB(LA^[L - L1] + I);
    If L = L2 Then LastW := W;
  End;
  FreeMem(St, (L2 - L1 + 1) * 4);
  FreeMem(LW, NL * 4); FreeMem(LA, NL * 4);
  BlkEnd;
  P := LinePos(L2);
  If P < 0 Then P := 0;
  Cur := MinL(P + C1 + LastW, Len);
  Sel := -1; Dirty := True;
  BlkPasteCol := True;
End;

{ Coller : en colonne si le presse-papiers contient le dernier bloc copie }
Procedure BlkPaste;
Var A, N : LongInt;
Begin
  If WinOpenClipbrd(Hab) = 0 Then Exit;
  A := WinQueryClipbrdData(Hab, 1);
  N := 0;
  If A <> 0 Then
    While (N < NoteMax) And (RdB(A + N) <> 0) Do Inc(N);
  If (A <> 0) And (N > 0) And (N = BlkClipN) And (BlkHash(A, N) = BlkClipH) Then
  Begin
    Group := False; Snap;
    Dummy := Ord(BlkPasteCol(A, N));
    Dummy := WinCloseClipbrd(Hab);
    Exit;
  End;
  Dummy := WinCloseClipbrd(Hab);
  If BlkOn Then
  Begin
    BlkEdit(0, 0);
    BlkEnd;
  End;
  Paste;
End;

{ Alt+Maj+touche de deplacement : etendre le bloc }
Procedure BlkKey(Vk : LongInt);
Var P : LongInt;
Begin
  BlkStart;
  Case Vk Of
    VK_LEFT : If BkC2 > 0 Then Dec(BkC2);
    VK_RIGHT : If BkC2 < 1024 Then Inc(BkC2);
    VK_UP : If BkL2 > 0 Then Dec(BkL2);
    VK_DOWN : If BkL2 < NLines - 1 Then Inc(BkL2);
    VK_PAGEUP : BkL2 := MaxL(0, BkL2 - (Rows - 1));
    VK_PAGEDOWN : BkL2 := MinL(NLines - 1, BkL2 + (Rows - 1));
    VK_HOME : BkC2 := 0;
    VK_END :
      Begin
        P := LinePos(BkL2);
        If P >= 0 Then BkC2 := LineEnd(P) - P;
      End;
  End;
  BlkSync;
  Group := False;
End;

{ ------------------------------------------- outils du menu Edition }

{ Indentation, MAJUSCULE/minuscule, Ligne (et Trier), Commentaire et
  Traitement des espacements, comme le menu Edition de Notepad++. Les
  operations de lignes portent sur les lignes touchees par la selection,
  ou sur tout le document sans selection ; la casse porte sur la
  selection, ou sur le mot sous le curseur. Le texte transforme est
  ecrit dans WorkB puis remplace la region de Buf en une fois
  (ToolStore) : Snap le garde pour Annuler, qui defait donc chaque
  operation d'un coup. }

Function HasSel : Boolean;
Begin
  HasSel := (Sel >= 0) And (Sel <> Cur);
End;

{ casse de la page 850 : tables tirees de Cp850U (minuscule latine
  U+00E0..U+00FE <-> majuscule U+00C0..U+00DE) }
Procedure CaseInit;
Var K, J, U : LongInt;
Begin
  For K := 0 To 255 Do Begin Up850[K] := K; Lo850[K] := K; End;
  For K := Ord('a') To Ord('z') Do Begin Up850[K] := K - 32; Lo850[K - 32] := K; End;
  For K := 0 To 127 Do
  Begin
    U := Cp850U[K];
    If (U >= $E0) And (U <= $FE) And (U <> $F7) Then
      For J := 0 To 127 Do
        If Cp850U[J] = U - $20 Then
        Begin
          Up850[K + 128] := J + 128;
          Lo850[J + 128] := K + 128;
        End;
  End;
  { page 850 -> page 437 }
  For K := 0 To 127 Do
  Begin
    To437[K] := 0;
    For J := 127 DownTo 0 Do
      If Cp437U[J] = Cp850U[K] Then To437[K] := J + 128;
  End;
End;

Function IsLetter(C : LongInt) : Boolean;
Begin
  IsLetter := (Up850[C] <> C) Or (Lo850[C] <> C) Or (C = $E1) Or (C = $98);
End;

Function IsDigit(C : LongInt) : Boolean;
Begin
  IsDigit := (C >= 48) And (C <= 57);
End;

Function IsBlank(C : LongInt) : Boolean;
Begin
  IsBlank := (C = 32) Or (C = 9);
End;

Procedure ToolFree;
Begin
  If LS <> Nil Then FreeMem(LS, LCap * 4);
  If LIx <> Nil Then FreeMem(LIx, LCap * 4);
  If LTm <> Nil Then FreeMem(LTm, LCap * 4);
  LS := Nil; LIx := Nil; LTm := Nil; LCap := 0; LN := 0;
End;

{ lignes de Buf[A..E) : LS^[I] debut de la ligne I, LS^[LN] = E + 1 }
Function ToolLoad(A, E : LongInt) : Boolean;
Var I, N : LongInt;
Begin
  ToolFree;
  ToolLoad := False;
  N := 1;
  For I := A To E - 1 Do If Buf^[I] = 13 Then Inc(N);
  LCap := N + 2;
  GetMem(LS, LCap * 4); GetMem(LIx, LCap * 4); GetMem(LTm, LCap * 4);
  If (LS = Nil) Or (LIx = Nil) Or (LTm = Nil) Then
  Begin
    If LS <> Nil Then FreeMem(LS, LCap * 4);
    If LIx <> Nil Then FreeMem(LIx, LCap * 4);
    If LTm <> Nil Then FreeMem(LTm, LCap * 4);
    LS := Nil; LIx := Nil; LTm := Nil; LCap := 0;
    Dummy := WinAlarm(HWND_DESKTOP, 2);
    Exit;
  End;
  LN := 0; LS^[0] := A;
  For I := A To E - 1 Do
    If Buf^[I] = 13 Then
    Begin
      Inc(LN); LS^[LN] := I + 1;
    End;
  Inc(LN); LS^[LN] := E + 1;
  For I := 0 To LN - 1 Do LIx^[I] := I;
  ON := 0;
  ToolLoad := True;
End;

Function LLen(I : LongInt) : LongInt;
Begin
  LLen := LS^[I + 1] - LS^[I] - 1;
End;

Procedure OB(C : LongInt);
Begin
  If ON < NoteMax Then WorkB^[ON] := C;
  Inc(ON);
End;

{ morceau Buf[P..P+N) }
Procedure OSpan(P, N : LongInt);
Begin
  If N <= 0 Then Exit;
  If ON + N <= NoteMax Then Move(Buf^[P], WorkB^[ON], N);
  ON := ON + N;
End;

Procedure OLine(I : LongInt);
Begin
  OSpan(LS^[I], LLen(I));
End;

{ les Cnt lignes de LIx, separees par CR }
Procedure OList(Cnt : LongInt);
Var K : LongInt;
Begin
  For K := 0 To Cnt - 1 Do
  Begin
    If K > 0 Then OB(13);
    OLine(LIx^[K]);
  End;
End;

{ Buf[A..E) devient WorkB[0..ON) ; False si rien ne change ou si le
  texte deborderait (bip) }
Function ToolStore(A, E : LongInt) : Boolean;
Var I : LongInt; Same : Boolean;
Begin
  ToolStore := False;
  If (ON > NoteMax) Or (Len - (E - A) + ON > NoteMax) Then
  Begin
    Dummy := WinAlarm(HWND_DESKTOP, 2);
    Exit;
  End;
  If ON = E - A Then
  Begin
    Same := True;
    For I := 0 To ON - 1 Do
      If WorkB^[I] <> Buf^[A + I] Then Begin Same := False; Break; End;
    If Same Then Exit;
  End;
  Group := False; Snap;
  If ON <> E - A Then Move(Buf^[E], Buf^[A + ON], Len - E);
  Len := Len + ON - (E - A);
  If ON > 0 Then Move(WorkB^, Buf^[A], ON);
  Dirty := True; Group := False;
  ToolStore := True;
End;

{ lignes touchees par la selection : Buf[A..E) (une selection qui finit
  au debut d'une ligne ne prend pas cette ligne) }
Procedure SelLines(Var A, E : LongInt);
Var SA, SB : LongInt;
Begin
  SelRange(SA, SB);
  A := LineStart(SA);
  If (SB > SA) And (Buf^[SB - 1] = 13) Then E := SB - 1 Else E := LineEnd(SB);
  If E < A Then E := A;
End;

{ region d'une operation : la selection, sinon tout le document (sans
  la ligne vide qui suit un CR final), ou la ligne courante (Doc faux) }
Procedure Region(Doc : Boolean; Var A, E : LongInt);
Begin
  If HasSel Then SelLines(A, E)
  Else If Doc Then
  Begin
    A := 0; E := Len;
    If (Len > 0) And (Buf^[Len - 1] = 13) Then E := Len - 1;
  End
  Else
  Begin
    A := LineStart(Cur); E := LineEnd(Cur);
  End;
End;

{ fin de l'operation : la region transformee reste selectionnee s'il y
  avait une selection, sinon le curseur va en NewCur }
Procedure ToolDone(WasSel : Boolean; A, NewCur : LongInt);
Begin
  If WasSel Then
  Begin
    Sel := A; Cur := A + ON;
    If Cur = Sel Then Sel := -1;
  End
  Else
  Begin
    Sel := -1;
    Cur := MaxL(0, MinL(NewCur, Len));
  End;
End;

{ ----- comparaison des lignes (tri, doublons) }

Function LineEq(I, J : LongInt) : Boolean;
Var K, N, P, Q : LongInt;
Begin
  LineEq := False;
  N := LLen(I);
  If N <> LLen(J) Then Exit;
  P := LS^[I]; Q := LS^[J];
  For K := 0 To N - 1 Do If Buf^[P + K] <> Buf^[Q + K] Then Exit;
  LineEq := True;
End;

Function LineHash(I : LongInt) : LongInt;
Var K, H : LongInt;
Begin
  H := 5381;
  For K := LS^[I] To LS^[I + 1] - 2 Do
    H := ((H Shl 5) Xor ((H Shr 26) And 31) Xor Buf^[K]) And $7FFFFFFF;
  LineHash := H;
End;

{ nombre en tete de la ligne I (blancs, signe, chiffres, separateur
  decimal Dec, 0 : entier) ; IP/IL partie entiere sans les zeros de
  tete, FP/FL decimales sans les zeros de fin ; False : pas de nombre }
Function NumOf(I, Dec : LongInt; Var Neg : Boolean; Var IP, IL, FP, FL : LongInt) : Boolean;
Var P, E : LongInt; Ok : Boolean;
Begin
  P := LS^[I]; E := LS^[I + 1] - 1;
  While (P < E) And IsBlank(Buf^[P]) Do Inc(P);
  Neg := False;
  If (P < E) And ((Buf^[P] = Ord('-')) Or (Buf^[P] = Ord('+'))) Then
  Begin
    Neg := Buf^[P] = Ord('-');
    Inc(P);
  End;
  Ok := False;
  While (P < E) And (Buf^[P] = Ord('0')) Do Begin Inc(P); Ok := True; End;
  IP := P;
  While (P < E) And IsDigit(Buf^[P]) Do Begin Inc(P); Ok := True; End;
  IL := P - IP;
  FP := P; FL := 0;
  If (Dec <> 0) And (P + 1 < E) And (Buf^[P] = Dec) And IsDigit(Buf^[P + 1]) Then
  Begin
    Inc(P); FP := P;
    While (P < E) And IsDigit(Buf^[P]) Do Inc(P);
    FL := P - FP;
    While (FL > 0) And (Buf^[FP + FL - 1] = Ord('0')) Do Dec(FL);
    Ok := True;
  End;
  If (IL = 0) And (FL = 0) Then Neg := False;
  NumOf := Ok;
End;

Function NumCmp(I, J, Dec : LongInt) : LongInt;
Var NI, NJ, OI, OJ : Boolean; IPi, ILi, FPi, FLi, IPj, ILj, FPj, FLj, K, R, A, B : LongInt;
Begin
  OI := NumOf(I, Dec, NI, IPi, ILi, FPi, FLi);
  OJ := NumOf(J, Dec, NJ, IPj, ILj, FPj, FLj);
  NumCmp := 0;
  If Not OI Or Not OJ Then
  Begin
    { lignes sans nombre : avant les nombres }
    If OI Then NumCmp := 1 Else If OJ Then NumCmp := -1;
    Exit;
  End;
  If NI <> NJ Then
  Begin
    If NI Then NumCmp := -1 Else NumCmp := 1;
    Exit;
  End;
  R := 0;
  If ILi <> ILj Then
  Begin
    If ILi < ILj Then R := -1 Else R := 1;
  End
  Else
  Begin
    For K := 0 To ILi - 1 Do
      If Buf^[IPi + K] <> Buf^[IPj + K] Then
      Begin
        If Buf^[IPi + K] < Buf^[IPj + K] Then R := -1 Else R := 1;
        Break;
      End;
    If R = 0 Then
      For K := 0 To MaxL(FLi, FLj) - 1 Do
      Begin
        If K < FLi Then A := Buf^[FPi + K] Else A := 48;
        If K < FLj Then B := Buf^[FPj + K] Else B := 48;
        If A <> B Then
        Begin
          If A < B Then R := -1 Else R := 1;
          Break;
        End;
      End;
  End;
  If NI Then R := -R;
  NumCmp := R;
End;

Function LineCmp(I, J : LongInt) : LongInt;
Var K, N, NI, NJ, A, B, R : LongInt;
Begin
  Case SortMode Of
    2 : R := NumCmp(I, J, 0);
    3 : R := NumCmp(I, J, Ord(','));
    4 : R := NumCmp(I, J, Ord('.'));
  Else
    NI := LLen(I); NJ := LLen(J);
    N := MinL(NI, NJ);
    R := 0;
    For K := 0 To N - 1 Do
    Begin
      A := Buf^[LS^[I] + K]; B := Buf^[LS^[J] + K];
      If SortMode = 1 Then Begin A := Lo850[A]; B := Lo850[B]; End;
      If A <> B Then
      Begin
        If A < B Then R := -1 Else R := 1;
        Break;
      End;
    End;
    If R = 0 Then
      If NI < NJ Then R := -1 Else If NI > NJ Then R := 1;
  End;
  If SortDesc Then R := -R;
  LineCmp := R;
End;

{ tri stable (fusion de bas en haut) de LIx^[0..N) }
Procedure SortIx(N : LongInt);
Var W, Lo, Mi, Hi, I, J, K : LongInt; T : PLongs;
Begin
  W := 1;
  While W < N Do
  Begin
    Lo := 0;
    While Lo < N Do
    Begin
      Mi := MinL(Lo + W, N); Hi := MinL(Lo + 2 * W, N);
      I := Lo; J := Mi; K := Lo;
      While (I < Mi) And (J < Hi) Do
      Begin
        If LineCmp(LIx^[I], LIx^[J]) <= 0 Then Begin LTm^[K] := LIx^[I]; Inc(I); End
        Else Begin LTm^[K] := LIx^[J]; Inc(J); End;
        Inc(K);
      End;
      While I < Mi Do Begin LTm^[K] := LIx^[I]; Inc(I); Inc(K); End;
      While J < Hi Do Begin LTm^[K] := LIx^[J]; Inc(J); Inc(K); End;
      Lo := Hi;
    End;
    T := LIx; LIx := LTm; LTm := T;
    W := W * 2;
  End;
End;

{ ----- operations sur les lignes de la region (selection ou document) }

{ idDelDup, idDelDupC, idDelEmpty, idDelBlank, idReverse, idShuffle,
  idSort0.. : liste de lignes a ecrire }
Procedure LinesOp(Op : LongInt);
Var A, E, OldCur, Cnt, I, J, K, T, HSz, H : LongInt; WasSel, Keep : Boolean; Ht : PLongs;
Begin
  WasSel := HasSel; OldCur := Cur;
  Region(True, A, E);
  If Not ToolLoad(A, E) Then Exit;
  Cnt := 0;
  Case Op Of
    idDelDup :
    Begin
      { table de hachage (adressage ouvert) : la premiere ligne reste }
      HSz := 16;
      While HSz < LN * 2 Do HSz := HSz * 2;
      GetMem(Ht, HSz * 4);
      If Ht = Nil Then Begin ToolFree; Dummy := WinAlarm(HWND_DESKTOP, 2); Exit; End;
      For K := 0 To HSz - 1 Do Ht^[K] := -1;
      For I := 0 To LN - 1 Do
      Begin
        H := LineHash(I) And (HSz - 1);
        Keep := True;
        While Ht^[H] >= 0 Do
        Begin
          If LineEq(Ht^[H], I) Then Begin Keep := False; Break; End;
          H := (H + 1) And (HSz - 1);
        End;
        If Keep Then
        Begin
          Ht^[H] := I;
          LIx^[Cnt] := I; Inc(Cnt);
        End;
      End;
      FreeMem(Ht, HSz * 4);
    End;
    idDelDupC :
      For I := 0 To LN - 1 Do
        If (I = 0) Or Not LineEq(I - 1, I) Then Begin LIx^[Cnt] := I; Inc(Cnt); End;
    idDelEmpty :
      For I := 0 To LN - 1 Do
        If LLen(I) > 0 Then Begin LIx^[Cnt] := I; Inc(Cnt); End;
    idDelBlank :
      For I := 0 To LN - 1 Do
      Begin
        Keep := False;
        For J := LS^[I] To LS^[I + 1] - 2 Do
          If Not IsBlank(Buf^[J]) Then Begin Keep := True; Break; End;
        If Keep Then Begin LIx^[Cnt] := I; Inc(Cnt); End;
      End;
    idReverse :
    Begin
      For I := 0 To LN - 1 Do LIx^[I] := LN - 1 - I;
      Cnt := LN;
    End;
    idShuffle :
    Begin
      Cnt := LN;
      For I := LN - 1 DownTo 1 Do
      Begin
        J := Random(I + 1);
        T := LIx^[I]; LIx^[I] := LIx^[J]; LIx^[J] := T;
      End;
    End;
  Else
    { tris : idSort0 + 0..4 croissant, + 5..9 decroissant }
    SortMode := (Op - idSort0) Mod 5;
    SortDesc := Op - idSort0 >= 5;
    Cnt := LN;
    SortIx(LN);
  End;
  { toutes les lignes enlevees : le saut de ligne qui les suivait aussi }
  If (Cnt = 0) And (LN > 0) Then
  Begin
    If E < Len Then Inc(E) Else If A > 0 Then Dec(A);
  End;
  OList(Cnt);
  If ToolStore(A, E) Then ToolDone(WasSel, A, LineStart(MinL(OldCur, A + ON)))
  Else If Cnt < LN Then Dummy := WinAlarm(HWND_DESKTOP, 2);
  ToolFree;
End;

{ Dupliquer : la ligne courante (ou les lignes de la selection) est
  recopiee en dessous ; le curseur reste sur l'original }
Procedure DupLines;
Var A, E, OS, OC : LongInt;
Begin
  OS := Sel; OC := Cur;
  Region(False, A, E);
  ON := 0;
  OSpan(A, E - A); OB(13); OSpan(A, E - A);
  If ToolStore(A, E) Then Begin Sel := OS; Cur := OC; End;
End;

{ Deplacer la ligne (ou les lignes de la selection) d'un cran }
Procedure MoveLines(Down : Boolean);
Var A, E, A2, E2, D, OS, OC : LongInt; WasSel : Boolean;
Begin
  WasSel := HasSel; OS := Sel; OC := Cur;
  Region(False, A, E);
  ON := 0;
  If Not Down Then
  Begin
    If A = 0 Then Begin Dummy := WinAlarm(HWND_DESKTOP, 2); Exit; End;
    A2 := LineStart(A - 1);
    OSpan(A, E - A); OB(13); OSpan(A2, A - 1 - A2);
    D := -(A - A2);
    If Not ToolStore(A2, E) Then Exit;
  End
  Else
  Begin
    If E >= Len Then Begin Dummy := WinAlarm(HWND_DESKTOP, 2); Exit; End;
    E2 := LineEnd(E + 1);
    OSpan(E + 1, E2 - E - 1); OB(13); OSpan(A, E - A);
    D := E2 - E;
    If Not ToolStore(A, E2) Then Exit;
  End;
  Cur := OC + D;
  If WasSel Then Sel := OS + D Else Sel := -1;
End;

{ Inserer une ligne vide avant ou apres la ligne courante }
Procedure InsBlankLine(After : Boolean);
Var P : LongInt;
Begin
  If Len >= NoteMax Then Begin Dummy := WinAlarm(HWND_DESKTOP, 2); Exit; End;
  If After Then P := LineEnd(Cur) Else P := LineStart(Cur);
  Group := False; Snap;
  Sel := -1; Cur := P;
  InsertStr(Chr(13));
  If Not After Then Cur := P;
  Group := False;
End;

{ Joindre : les lignes de la selection (sans selection : la ligne
  courante et la suivante) ; un espace entre deux lignes, les blancs de
  tete des lignes jointes enleves }
Procedure JoinLines;
Var A, E, I, P, Q, J0 : LongInt; WasSel : Boolean;
Begin
  WasSel := HasSel;
  If WasSel Then SelLines(A, E)
  Else
  Begin
    A := LineStart(Cur); E := LineEnd(Cur);
    If E >= Len Then Begin Dummy := WinAlarm(HWND_DESKTOP, 2); Exit; End;
    E := LineEnd(E + 1);
  End;
  If Not ToolLoad(A, E) Then Exit;
  OLine(0); J0 := ON;
  For I := 1 To LN - 1 Do
  Begin
    P := LS^[I]; Q := LS^[I + 1] - 1;
    While (P < Q) And IsBlank(Buf^[P]) Do Inc(P);
    If P < Q Then
    Begin
      If (ON > 0) And Not IsBlank(WorkB^[ON - 1]) Then OB(32);
      OSpan(P, Q - P);
    End;
  End;
  If ToolStore(A, E) Then ToolDone(WasSel, A, A + J0);
  ToolFree;
End;

{ Separer : les lignes plus longues que la largeur de la fenetre sont
  coupees aux blancs }
Procedure SplitLines;
Var A, E, I, P, Q, W, K, B, OldCur : LongInt; WasSel : Boolean;
Begin
  WasSel := HasSel; OldCur := Cur;
  Region(True, A, E);
  If Not ToolLoad(A, E) Then Exit;
  W := MaxL(8, Cols - 1);
  For I := 0 To LN - 1 Do
  Begin
    If I > 0 Then OB(13);
    P := LS^[I]; Q := LS^[I + 1] - 1;
    While Q - P > W Do
    Begin
      { dernier blanc avant la limite, sinon premier apres }
      B := -1;
      For K := P + W DownTo P + 1 Do
        If IsBlank(Buf^[K]) Then Begin B := K; Break; End;
      If B < 0 Then
        For K := P + W + 1 To Q - 1 Do
          If IsBlank(Buf^[K]) Then Begin B := K; Break; End;
      If B < 0 Then Break;
      K := B;
      While (K > P) And IsBlank(Buf^[K - 1]) Do Dec(K);
      OSpan(P, K - P); OB(13);
      P := B;
      While (P < Q) And IsBlank(Buf^[P]) Do Inc(P);
    End;
    OSpan(P, Q - P);
  End;
  If ToolStore(A, E) Then ToolDone(WasSel, A, LineStart(MinL(OldCur, A + ON)));
  ToolFree;
End;

{ ----- indentation }

{ unite d'indentation : une tabulation si le document indente deja par
  tabulations, sinon TabSz espaces }
Function IndUnit : String;
Var P : LongInt; S : String;
Begin
  P := 0;
  While P < Len Do
  Begin
    If Buf^[P] = 9 Then Begin IndUnit := Chr(9); Exit; End;
    If Buf^[P] = 32 Then Break;
    P := LineEnd(P) + 1;
  End;
  S := '';
  For P := 1 To TabSz Do S := S + ' ';
  IndUnit := S;
End;

Procedure Indent(More : Boolean);
Var A, E, I, P, Q, K, D, OldCur : LongInt; WasSel : Boolean; U : String;
Begin
  WasSel := HasSel; OldCur := Cur;
  Region(False, A, E);
  If Not ToolLoad(A, E) Then Exit;
  U := IndUnit; D := 0;
  For I := 0 To LN - 1 Do
  Begin
    If I > 0 Then OB(13);
    P := LS^[I]; Q := LS^[I + 1] - 1;
    If More Then
    Begin
      If (Q > P) Or (LN = 1) Then
      Begin
        For K := 1 To Length(U) Do OB(Ord(U[K]));
        If I = 0 Then D := Length(U);
      End;
    End
    Else
    Begin
      K := 0;
      If (P < Q) And (Buf^[P] = 9) Then K := 1
      Else
        While (K < TabSz) And (P + K < Q) And (Buf^[P + K] = 32) Do Inc(K);
      P := P + K;
      If I = 0 Then D := -K;
    End;
    OSpan(P, Q - P);
  End;
  If ToolStore(A, E) Then ToolDone(WasSel, A, MaxL(A, OldCur + D));
  ToolFree;
End;

{ ----- MAJUSCULE/minuscule }

Procedure ChangeCase(Op : LongInt);
Var A, B, I, C, Prev : LongInt; InWord, Start, WasSel : Boolean;
Begin
  WasSel := HasSel;
  If WasSel Then SelRange(A, B)
  Else
  Begin
    { le mot sous le curseur }
    A := Cur; B := Cur;
    While (A > 0) And (IsLetter(Buf^[A - 1]) Or IsDigit(Buf^[A - 1])) Do Dec(A);
    While (B < Len) And (IsLetter(Buf^[B]) Or IsDigit(Buf^[B])) Do Inc(B);
  End;
  If A >= B Then Begin Dummy := WinAlarm(HWND_DESKTOP, 2); Exit; End;
  ON := 0; InWord := False; Start := True; Prev := 0;
  If A > 0 Then Prev := Buf^[A - 1];
  If (Op = idTitle) And (A > 0) Then InWord := IsLetter(Prev) Or IsDigit(Prev);
  For I := A To B - 1 Do
  Begin
    C := Buf^[I];
    Case Op Of
      idUpper : C := Up850[C];
      idLower : C := Lo850[C];
      idInvCase : If Up850[C] <> C Then C := Up850[C] Else C := Lo850[C];
      idRndCase : If Random(2) = 0 Then C := Up850[C] Else C := Lo850[C];
      idTitle :
        If IsLetter(C) Then
        Begin
          If InWord Then C := Lo850[C] Else C := Up850[C];
          InWord := True;
        End
        Else If IsDigit(C) Then InWord := True
        Else If (C = 39) And InWord And (I + 1 < B) And IsLetter(Buf^[I + 1]) Then InWord := True
        Else InWord := False;
      idSentence :
        If IsLetter(C) Then
        Begin
          If Start Then C := Up850[C] Else C := Lo850[C];
          Start := False;
        End
        Else If (C = Ord('.')) Or (C = Ord('!')) Or (C = Ord('?')) Then Start := True
        Else If IsDigit(C) Then Start := False;
    End;
    OB(C);
  End;
  If ToolStore(A, B) And Not WasSel Then Sel := -1;
End;

{ ----- commentaire d'une ligne (selon l'extension du fichier) }

Function ComPrefix : String;
Var X : String; K : LongInt;
Begin
  X := UpStr(NotePath);
  K := Length(X);
  While (K > 0) And (X[K] <> '.') And (X[K] <> '\') Do Dec(K);
  If (K > 0) And (X[K] = '.') Then X := Copy(X, K + 1, 8) Else X := '';
  If (X = 'CMD') Or (X = 'BAT') Or (X = 'SYS') Then ComPrefix := 'REM'
  Else If (X = 'INI') Or (X = 'ASM') Or (X = 'INF') Or (X = 'LSP') Or (X = 'SCM') Or (X = 'CLJ') Then ComPrefix := ';'
  Else If (X = 'SQL') Or (X = 'ADA') Or (X = 'ADB') Or (X = 'LUA') Or (X = 'HS') Then ComPrefix := '--'
  Else If (X = 'BAS') Or (X = 'VB') Or (X = 'FRM') Then ComPrefix := ''''
  Else If (X = 'TEX') Or (X = 'STY') Then ComPrefix := '%'
  Else If (X = 'PY') Or (X = 'SH') Or (X = 'PL') Or (X = 'RB') Or (X = 'MAK') Or (X = 'CONF') Or (X = 'CFG') Or
          (X = 'YML') Or (X = 'YAML') Or (X = 'TCL') Or (X = 'PS1') Or (X = 'R') Or (X = 'TXT') Or (X = '') Then
    ComPrefix := '#'
  Else ComPrefix := '//';
End;

{ Op : idComTog, idComAdd, idComDel }
Procedure Comment(Op : LongInt);
Var A, E, I, P, Q, K, D, OldCur : LongInt; WasSel, All, Add, Has : Boolean; Pf : String;

  Function HasPf(P, Q : LongInt) : Boolean;
  Var J : LongInt;
  Begin
    HasPf := False;
    If Q - P < Length(Pf) Then Exit;
    For J := 1 To Length(Pf) Do If Up850[Buf^[P + J - 1]] <> Ord(Pf[J]) Then Exit;
    HasPf := True;
  End;

Begin
  WasSel := HasSel; OldCur := Cur;
  Region(False, A, E);
  If Not ToolLoad(A, E) Then Exit;
  Pf := ComPrefix;
  All := True; Has := False;
  For I := 0 To LN - 1 Do
  Begin
    P := LS^[I]; Q := LS^[I + 1] - 1;
    While (P < Q) And IsBlank(Buf^[P]) Do Inc(P);
    If P < Q Then
    Begin
      Has := True;
      If Not HasPf(P, Q) Then All := False;
    End;
  End;
  Case Op Of
    idComAdd : Add := True;
    idComDel : Add := False;
  Else
    Add := Not (All And Has);
  End;
  D := 0;
  For I := 0 To LN - 1 Do
  Begin
    If I > 0 Then OB(13);
    P := LS^[I]; Q := LS^[I + 1] - 1;
    K := P;
    While (K < Q) And IsBlank(Buf^[K]) Do Inc(K);
    OSpan(P, K - P);
    If Add And ((K < Q) Or (LN = 1)) Then
    Begin
      For P := 1 To Length(Pf) Do OB(Ord(Pf[P]));
      OB(32);
      If I = 0 Then D := Length(Pf) + 1;
    End
    Else If Not Add And HasPf(K, Q) Then
    Begin
      P := K;
      K := K + Length(Pf);
      If (K < Q) And (Buf^[K] = 32) Then Inc(K);
      If I = 0 Then D := -(K - P);
    End;
    OSpan(K, Q - K);
  End;
  If ToolStore(A, E) Then ToolDone(WasSel, A, MaxL(A, OldCur + D));
  ToolFree;
End;

{ ----- traitement des espacements (region : selection ou document) }

Procedure Blanks(Op : LongInt);
Var A, E, I, P, Q, K, Col, W, Sp, OldCur : LongInt; WasSel : Boolean;
Begin
  WasSel := HasSel; OldCur := Cur;
  Region(True, A, E);
  If Not ToolLoad(A, E) Then Exit;
  For I := 0 To LN - 1 Do
  Begin
    If I > 0 Then OB(13);
    P := LS^[I]; Q := LS^[I + 1] - 1;
    Case Op Of
      idTrimR, idTrimL, idTrimB :
      Begin
        If Op <> idTrimR Then While (P < Q) And IsBlank(Buf^[P]) Do Inc(P);
        If Op <> idTrimL Then While (Q > P) And IsBlank(Buf^[Q - 1]) Do Dec(Q);
        OSpan(P, Q - P);
      End;
      idTab2Sp :
      Begin
        Col := 0;
        For K := P To Q - 1 Do
          If Buf^[K] = 9 Then
            Repeat OB(32); Inc(Col); Until Col Mod TabSz = 0
          Else Begin OB(Buf^[K]); Inc(Col); End;
      End;
      idSp2TabL :
      Begin
        { blancs de tete : largeur W -> W div TabSz tabulations + reste }
        W := 0; K := P;
        While (K < Q) And IsBlank(Buf^[K]) Do
        Begin
          If Buf^[K] = 9 Then W := (W Div TabSz + 1) * TabSz Else Inc(W);
          Inc(K);
        End;
        For Col := 1 To W Div TabSz Do OB(9);
        For Col := 1 To W Mod TabSz Do OB(32);
        OSpan(K, Q - K);
      End;
      idSp2TabA :
      Begin
        { au moins deux espaces qui finissent sur un taquet -> tabulation }
        Col := 0; Sp := 0;
        For K := P To Q - 1 Do
        Begin
          If Buf^[K] = 32 Then
          Begin
            Inc(Sp); Inc(Col);
            If Col Mod TabSz = 0 Then
            Begin
              If Sp >= 2 Then OB(9) Else OB(32);
              Sp := 0;
            End;
          End
          Else If Buf^[K] = 9 Then
          Begin
            Sp := 0; OB(9);
            Col := (Col Div TabSz + 1) * TabSz;
          End
          Else
          Begin
            While Sp > 0 Do Begin OB(32); Dec(Sp); End;
            OB(Buf^[K]); Inc(Col);
          End;
        End;
        While Sp > 0 Do Begin OB(32); Dec(Sp); End;
      End;
    End;
  End;
  If ToolStore(A, E) Then ToolDone(WasSel, A, LineStart(MinL(OldCur, A + ON)));
  ToolFree;
End;

{ commandes de ce menu ; False : pas une commande d'edition }
Function EditTool(Id : LongInt) : Boolean;
Begin
  EditTool := True;
  Case Id Of
    idIndInc : Indent(True);
    idIndDec : Indent(False);
    idUpper, idLower, idTitle, idSentence, idInvCase, idRndCase : ChangeCase(Id);
    idDupLine : DupLines;
    idDelDup, idDelDupC, idDelEmpty, idDelBlank, idReverse, idShuffle : LinesOp(Id);
    idSplit : SplitLines;
    idJoin : JoinLines;
    idMoveUp : MoveLines(False);
    idMoveDn : MoveLines(True);
    idInsAbove : InsBlankLine(False);
    idInsBelow : InsBlankLine(True);
    idComTog, idComAdd, idComDel : Comment(Id);
    idTrimR, idTrimL, idTrimB, idTab2Sp, idSp2TabL, idSp2TabA : Blanks(Id);
  Else
    If (Id >= idSort0) And (Id < idSort0 + 10) Then LinesOp(Id) Else EditTool := False;
  End;
End;

{ ---------------------------------------------------------- fichiers }

{ caractere Unicode -> page de codes 850 (-1 : absent) }
Function Uni850(U : LongInt) : LongInt;
Var K : LongInt;
Begin
  Uni850 := -1;
  If U < $80 Then Begin Uni850 := U; Exit; End;
  For K := 0 To 127 Do
    If Cp850U[K] = U Then
    Begin
      Uni850 := K + 128;
      Exit;
    End;
End;

{ un octet de texte (page 850) dans Buf : CR, CR LF et LF seul donnent CR }
Procedure LdByte(C : LongInt);
Begin
  If Len >= NoteMax Then Exit;
  If C = 13 Then
  Begin
    Buf^[Len] := 13; Inc(Len); LdCR := True;
  End
  Else If C = 10 Then
  Begin
    If Not LdCR Then Begin Buf^[Len] := 13; Inc(Len); End;
    LdCR := False;
  End
  Else
  Begin
    If (C <> 26) And (C <> 0) Then Begin Buf^[Len] := C; Inc(Len); End;
    LdCR := False;
  End;
End;

{ un caractere Unicode venu d'un fichier UTF-8 }
Procedure LdUni(U : LongInt);
Var C : LongInt;
Begin
  If U = $FEFF Then Exit;
  C := Uni850(U);
  If C >= 0 Then Begin LdByte(C); Exit; End;
  Case U Of
    $2018, $2019, $201A, $201B, $2032 : LdByte(39);
    $201C, $201D, $201E, $201F, $2033 : LdByte(34);
    $2010, $2011, $2012, $2013, $2014, $2015, $2212 : LdByte(45);
    $2026 : Begin LdByte(46); LdByte(46); LdByte(46); End;
    $2022, $2219 : LdByte(250);
    $20AC : LdByte(Ord('E'));
  Else
    LdByte(Ord('?'));
    LdLossy := True;
  End;
End;

Procedure ResetDoc;
Begin
  Len := 0; Cur := 0; Sel := -1; Top := 0; TopLn := 0; Left := 0;
  Dirty := False; UndoOk := False; Group := False; UndoLen := 0; UndoPos := 0;
  NotePath := '';
  If (CurTab >= 0) And (CurTab < NTabs) Then
  Begin
    Tabs[CurTab].Enc := ENC_850;
    Tabs[CurTab].Eol := EOL_CRLF;
  End;
End;

{ charger Path dans l'onglet actif (vide : nouveau document) ; deux
  passes : la premiere reconnait l'encodage et la fin de ligne, la
  seconde convertit le texte en page 850 }
Function LoadFile(Path : String) : Boolean;
Var H, A, N, I, C, Pass, Pos0, Need, Cp, NCrLf, NLf, NCr, Enc : LongInt;
    Bom, Multi, Bad, PrevCR : Boolean; P1, P2, B437, L850 : LongInt;

  { 437 : lettre de la page 850 qui est un trait double/simple de la
    page 437 (B5-B8, BD, BE, C6, C7, CF-D8) }
  Function Box437(C : LongInt) : Boolean;
  Begin
    Box437 := ((C >= $B5) And (C <= $B8)) Or (C = $BD) Or (C = $BE) Or (C = $C6) Or (C = $C7) Or
              ((C >= $CF) And (C <= $D8));
  End;

  Function BoxB(C : LongInt) : Boolean;
  Begin
    BoxB := (C >= $B0) And (C <= $DF);
  End;

  Function AscL(C : LongInt) : Boolean;
  Begin
    AscL := ((C >= 65) And (C <= 90)) Or ((C >= 97) And (C <= 122));
  End;

Begin
  ResetDoc;
  LoadFile := Path = '';
  If Path <> '' Then
  Begin
    H := 0; A := 0;
    If DosOpen(Z(Path), LongInt(@H), LongInt(@A), 0, 0, 1, $40, 0) = 0 Then
    Begin
      Dummy := DosClose(H);
      Bom := False; Multi := False; Bad := False; NCrLf := 0; NLf := 0; NCr := 0;
      P1 := 0; P2 := 0; B437 := 0; L850 := 0;
      Enc := ENC_850;
      LdCR := False; LdLossy := False;
      For Pass := 1 To 2 Do
      Begin
        H := 0; A := 0;
        If DosOpen(Z(Path), LongInt(@H), LongInt(@A), 0, 0, 1, $40, 0) <> 0 Then Break;
        Pos0 := 0; Need := 0; Cp := 0; PrevCR := False;
        Repeat
          N := 0;
          If DosRead(H, LongInt(@RdBuf), SizeOf(RdBuf), LongInt(@N)) <> 0 Then N := 0;
          For I := 0 To N - 1 Do
          Begin
            C := RdBuf[I];
            If Pass = 1 Then
            Begin
              { BOM }
              If (Pos0 + I = 0) And (C = $EF) And (N >= 3) And (RdBuf[1] = $BB) And (RdBuf[2] = $BF) Then Bom := True;
              { fins de ligne }
              If C = 13 Then
              Begin
                If PrevCR Then Inc(NCr);
                PrevCR := True;
              End
              Else
              Begin
                If C = 10 Then
                Begin
                  If PrevCR Then Inc(NCrLf) Else Inc(NLf);
                End
                Else If PrevCR Then Inc(NCr);
                PrevCR := False;
              End;
              { page 437 ou 850 : un octet B5-D8 qui est un trait dans la
                page 437 et une lettre dans la page 850, voisin d'un trait
                (437) ou d'une lettre ASCII (850) }
              If Box437(P1) Then
              Begin
                If BoxB(P2) Or BoxB(C) Then Inc(B437)
                Else If AscL(P2) Or AscL(C) Then Inc(L850);
              End;
              P2 := P1; P1 := C;
              { suites UTF-8 }
              If Need > 0 Then
              Begin
                If (C And $C0) = $80 Then
                Begin
                  Dec(Need);
                  If Need = 0 Then Multi := True;
                End
                Else
                Begin
                  Bad := True; Need := 0;
                End;
              End
              Else If C >= $80 Then
              Begin
                If (C >= $C2) And (C <= $DF) Then Need := 1
                Else If (C And $F0) = $E0 Then Need := 2
                Else If (C >= $F0) And (C <= $F4) Then Need := 3
                Else Bad := True;
              End;
            End
            Else If Enc = ENC_850 Then LdByte(C)
            Else If Enc = ENC_437 Then
            Begin
              If C < $80 Then LdByte(C) Else LdUni(Cp437U[C - 128]);
            End
            Else
            Begin
              { decodage UTF-8 }
              If (Need > 0) And ((C And $C0) = $80) Then
              Begin
                Cp := (Cp Shl 6) Or (C And $3F);
                Dec(Need);
                If Need = 0 Then LdUni(Cp);
              End
              Else
              Begin
                If Need > 0 Then Begin LdUni(-1); Need := 0; End;
                If C < $80 Then LdByte(C)
                Else If (C And $E0) = $C0 Then Begin Need := 1; Cp := C And $1F; End
                Else If (C And $F0) = $E0 Then Begin Need := 2; Cp := C And $0F; End
                Else If (C And $F8) = $F0 Then Begin Need := 3; Cp := C And 7; End
                Else LdUni(-1);
              End;
            End;
            If (Pass = 2) And (Len >= NoteMax) Then Break;
          End;
          Pos0 := Pos0 + N;
        Until (N <= 0) Or ((Pass = 2) And (Len >= NoteMax));
        Dummy := DosClose(H);
        If Pass = 1 Then
        Begin
          If PrevCR Then Inc(NCr);
          If Bom Then Enc := ENC_BOM
          Else If Multi And Not Bad Then Enc := ENC_UTF8
          Else If (B437 > 0) And (B437 > L850) Then Enc := ENC_437;
          If ForceEnc >= 0 Then Enc := ForceEnc;
          Tabs[CurTab].Enc := Enc;
          If (NLf > NCrLf) And (NLf >= NCr) Then Tabs[CurTab].Eol := EOL_LF
          Else If (NCr > NCrLf) And (NCr > NLf) Then Tabs[CurTab].Eol := EOL_CR
          Else Tabs[CurTab].Eol := EOL_CRLF;
          Need := 0;
        End;
      End;
      NotePath := Path;
      LoadFile := True;
      If LdLossy Then
        Dummy := MsgBox(L('Certains caract'#138'res de ', 'Some characters of ', 'Einige Zeichen von ',
                          'Alcuni caratteri di ', 'Algunos caracteres de ') + BaseName(Path) +
                        L(' n''existent pas dans la page de codes 850 : ils sont remplac'#130's par ?.',
                          ' do not exist in code page 850: they are replaced by ?.',
                          ' fehlen in Codepage 850: sie werden durch ? ersetzt.',
                          ' non esistono nella tabella codici 850: sono sostituiti da ?.',
                          ' no existen en la p'#160'gina de c'#162'digos 850: se reemplazan por ?.'),
                        MB_OK Or MB_INFORMATION);
    End
    Else
      Dummy := MsgBox(L('Impossible d''ouvrir ', 'Cannot open ', 'Kann nicht '#148'ffnen: ',
                        'Impossibile aprire ', 'No se puede abrir ') + Path, MB_OK Or MB_WARNING);
  End;
  SetTitle;
  Changed;
End;

{ ecrire le texte dans Path (encodage et fin de ligne de l'onglet) ;
  False si impossible }
Function WriteFile(Path : String) : Boolean;
Var H, A, W, I, K, C, U, Enc, Eol : LongInt; Ok, Lossy : Boolean;

  Procedure Flush;
  Begin
    If K > 0 Then
    Begin
      W := 0;
      If (DosWrite(H, LongInt(@RdBuf), K, LongInt(@W)) <> 0) Or (W <> K) Then Ok := False;
      K := 0;
    End;
  End;

  Procedure Put(V : LongInt);
  Begin
    RdBuf[K] := V; Inc(K);
  End;

Begin
  Ok := False;
  Enc := Tabs[CurTab].Enc; Eol := Tabs[CurTab].Eol;
  H := 0; A := 0;
  If DosOpen(Z(Path), LongInt(@H), LongInt(@A), 0, 0, $12, $41, 0) = 0 Then
  Begin
    Ok := True; K := 0; Lossy := False;
    If Enc = ENC_BOM Then Begin Put($EF); Put($BB); Put($BF); End;
    For I := 0 To Len - 1 Do
    Begin
      C := Buf^[I];
      If C = 13 Then
      Begin
        If Eol <> EOL_LF Then Put(13);
        If Eol <> EOL_CR Then Put(10);
      End
      Else If (C >= $80) And (Enc = ENC_437) Then
      Begin
        { page 850 -> page 437 ; absent : ? }
        If To437[C - 128] <> 0 Then Put(To437[C - 128])
        Else Begin Put(Ord('?')); Lossy := True; End;
      End
      Else If (C >= $80) And (Enc <> ENC_850) Then
      Begin
        U := Cp850U[C - 128];
        If U < $800 Then
        Begin
          Put($C0 Or (U Shr 6)); Put($80 Or (U And $3F));
        End
        Else
        Begin
          Put($E0 Or (U Shr 12)); Put($80 Or ((U Shr 6) And $3F)); Put($80 Or (U And $3F));
        End;
      End
      Else Put(C);
      If K >= SizeOf(RdBuf) - 8 Then Flush;
    End;
    Flush;
    Dummy := DosClose(H);
  End;
  WriteFile := Ok;
  If Ok Then
  Begin
    NotePath := Path;
    Dirty := False;
    SetTitle;
    If Lossy Then
      Dummy := MsgBox(L('Certains caract'#138'res n''existent pas dans la page de codes 437 : ils ont '#130't'#130' '#130'crits ?.',
                        'Some characters do not exist in code page 437: they were written as ?.',
                        'Einige Zeichen fehlen in Codepage 437: sie wurden als ? geschrieben.',
                        'Alcuni caratteri non esistono nella tabella codici 437: scritti come ?.',
                        'Algunos caracteres no existen en la p'#160'gina 437: se escribieron como ?.'),
                      MB_OK Or MB_INFORMATION);
  End
  Else
    Dummy := MsgBox(L('Impossible d''enregistrer ', 'Cannot save ', 'Kann nicht speichern: ',
                      'Impossibile salvare ', 'No se puede guardar ') + Path +
                    L(' (le CD-ROM est en lecture seule).', ' (the CD-ROM is read-only).',
                      ' (CD-ROM schreibgesch'#129'tzt).', ' (CD-ROM di sola lettura).',
                      ' (el CD-ROM es de s'#162'lo lectura).'), MB_OK Or MB_WARNING);
End;

{ ------------------------------------------- boites de dialogue de PM }

{ boite modale : la fenetre principale est desactivee jusqu'a DlgEnd }
Function DlgOpen(Cls, Title : String; W, H : LongInt) : Boolean;
Var Fl, X, Y : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_DLGBORDER;
  DlgCl := 0;
  DlgFr := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z(Cls), Z2(Title), 0, 0, 0, LongInt(@DlgCl));
  DlgOpen := DlgFr <> 0;
  If DlgFr = 0 Then Exit;
  Rc[0] := 0; Rc[1] := 0; Rc[2] := W; Rc[3] := H;
  Dummy := WinCalcFrameRect(DlgFr, LongInt(@Rc), 0);
  W := Rc[2] - Rc[0]; H := Rc[3] - Rc[1];
  X := MaxL(0, (WinQuerySysValue(HWND_DESKTOP, 20) - W) Div 2);
  Y := MaxL(0, (WinQuerySysValue(HWND_DESKTOP, 21) - H) Div 2);
  Dummy := WinSetWindowPos(DlgFr, HWND_TOP, X, Y, W, H, SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE);
End;

Function DlgRun(Focus : LongInt) : LongInt;
Begin
  Dummy := WinEnableWindow(Frame, 0);
  Dummy := WinSetActiveWindow(HWND_DESKTOP, DlgFr);
  If Focus <> 0 Then Dummy := WinSetFocus(HWND_DESKTOP, Focus);
  DlgEnd := 0;
  Inc(ModalDepth);
  While DlgEnd = 0 Do
    If WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) = 0 Then DlgEnd := ID_CANCEL
    Else Dummy := WinDispatchMsg(Hab, LongInt(@Qmsg));
  Dec(ModalDepth);
  DlgRun := DlgEnd;
End;

Procedure DlgClose;
Begin
  Dummy := WinEnableWindow(Frame, 1);
  Dummy := WinSetActiveWindow(HWND_DESKTOP, Frame);
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
  Dummy := WinDestroyWindow(DlgFr);
  DlgFr := 0;
End;

Function Ctl(Cls, Txt : LongInt; Style, X, Y, W, H, Id : LongInt) : LongInt;
Var C : LongInt;
Begin
  C := WinCreateWindow(DlgCl, Cls, Txt, Style Or WS_VISIBLE, X, Y, W, H, DlgCl, HWND_TOP, Id, 0, 0);
  Ctl := C;
End;

Procedure Gray(H : LongInt);
Var C : LongInt;
Begin
  C := CLR_PALEGRAY;
  Dummy := WinSetPresParam(H, 4, 4, LongInt(@C));
End;

Function CtlText(H : LongInt) : String;
Var N : LongInt; B : Array[0..259] Of Byte; S : String;
Begin
  N := WinQueryWindowText(H, 250, LongInt(@B));
  S := '';
  While (Length(S) < N) And (B[Length(S)] <> 0) Do S := S + Chr(B[Length(S)]);
  CtlText := S;
End;

{ touches communes : Entree = OK, Echap = Annuler }
Function DlgKey(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Fl, Vk : LongInt;
Begin
  Fl := Lo16(Mp1); Vk := Hi16(Mp2);
  DlgKey := 1;
  If ((Fl And KC_KEYUP) = 0) And ((Fl And KC_VIRTUALKEY) <> 0) And ((Vk = VK_ENTER) Or (Vk = VK_NEWLINE)) Then
    Dummy := WinPostMsg(H, WM_COMMAND, ID_OK, 0)
  Else If ((Fl And KC_KEYUP) = 0) And ((Fl And KC_VIRTUALKEY) <> 0) And (Vk = VK_ESC) Then DlgEnd := ID_CANCEL
  Else DlgKey := WinDefWindowProc(H, Msg, Mp1, Mp2);
End;

Procedure DlgPaint(H : LongInt);
Var Hps : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  Hps := WinBeginPaint(H, 0, 0);
  Dummy := WinQueryWindowRect(H, LongInt(@Rc));
  Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_PALEGRAY);
  Dummy := WinEndPaint(Hps);
End;

{ --- Ouvrir et Enregistrer sous --- }

Function FdMatch(N, M : String) : Boolean;
Var I, J, SI, SJ : LongInt;
Begin
  N := UpStr(N); M := UpStr(M);
  I := 1; J := 1; SI := 0; SJ := 0;
  While I <= Length(N) Do
  Begin
    If (J <= Length(M)) And ((M[J] = '?') Or (M[J] = N[I])) Then Begin Inc(I); Inc(J); End
    Else If (J <= Length(M)) And (M[J] = '*') Then Begin SJ := J; SI := I; Inc(J); End
    Else If SJ > 0 Then Begin J := SJ + 1; Inc(SI); I := SI; End
    Else Begin FdMatch := False; Exit; End;
  End;
  While (J <= Length(M)) And (M[J] = '*') Do Inc(J);
  FdMatch := J > Length(M);
End;

Procedure FdAdd(S : String);
Begin
  If FdN > 399 Then Exit;
  FdItem[FdN] := S; Inc(FdN);
  Dummy := WinSendMsg(DlgLb, LM_INSERTITEM, -1, Z(S));
End;

{ repertoires puis fichiers du masque }
Procedure FdFill;
Var H, N, Rc, Off, A, K, Pass : LongInt; S : String;
Begin
  Dummy := WinSendMsg(DlgLb, LM_DELETEALL, 0, 0);
  FdN := 0;
  If Length(FdDir) > 3 Then FdAdd('[..]');
  For Pass := 1 To 2 Do
  Begin
    H := -1; N := 1;
    Rc := DosFindFirst(Z(FdDir + '*.*'), LongInt(@H), $37, LongInt(@FindBuf), SizeOf(FindBuf), LongInt(@N), 1);
    While (Rc = 0) And (N > 0) Do
    Begin
      Off := 0;
      While N > 0 Do
      Begin
        A := RdB(LongInt(@FindBuf) + Off + 24);
        S := '';
        For K := 0 To RdB(LongInt(@FindBuf) + Off + 28) - 1 Do S := S + Chr(RdB(LongInt(@FindBuf) + Off + 29 + K));
        If (S <> '.') And (S <> '..') Then
        Begin
          If Pass = 1 Then
          Begin
            If (A And $10) <> 0 Then FdAdd('[' + S + ']');
          End
          Else If ((A And $10) = 0) And ((FdMask = '*.*') Or FdMatch(S, FdMask)) Then FdAdd(S);
        End;
        Dec(N);
        K := RdB(LongInt(@FindBuf) + Off) Or (RdB(LongInt(@FindBuf) + Off + 1) Shl 8);
        If K = 0 Then N := 0 Else Off := Off + K;
      End;
      N := 1;
      Rc := DosFindNext(H, LongInt(@FindBuf), SizeOf(FindBuf), LongInt(@N));
    End;
    If H <> -1 Then Dummy := DosFindClose(H);
  End;
  Dummy := WinSetWindowText(DlgDl, Z(FdDir + FdMask));
End;

Procedure FdEnter(D : String);
Var K : LongInt;
Begin
  If D = '..' Then
  Begin
    K := Length(FdDir) - 1;
    While (K > 0) And (FdDir[K] <> '\') Do Dec(K);
    If K > 0 Then FdDir := Copy(FdDir, 1, K);
  End
  Else FdDir := FdDir + D + '\';
  FdFill;
End;

{ choix du nom S (champ ou liste) : True si la boite est finie }
Function FdChoose(S : String) : Boolean;
Var H, N, A : LongInt;
Begin
  FdChoose := False;
  While (S <> '') And (S[1] = ' ') Do Delete(S, 1, 1);
  While (S <> '') And (S[Length(S)] = ' ') Do Delete(S, Length(S), 1);
  If S = '' Then Exit;
  If (S[1] = '[') And (S[Length(S)] = ']') Then
  Begin
    FdEnter(Copy(S, 2, Length(S) - 2));
    Exit;
  End;
  If (Pos('*', S) > 0) Or (Pos('?', S) > 0) Then
  Begin
    FdMask := S; FdFill;
    Exit;
  End;
  If (Length(S) = 2) And (S[2] = ':') Then S := S + '\';
  If (Pos(':', S) = 0) And (S[1] <> '\') Then S := FdDir + S
  Else If S[1] = '\' Then S := Copy(FdDir, 1, 2) + S;
  If S[Length(S)] = '\' Then
  Begin
    FdDir := S; FdFill;
    Exit;
  End;
  { repertoire existant : on y entre }
  H := -1; N := 1;
  If DosFindFirst(Z(S), LongInt(@H), $37, LongInt(@FindBuf), SizeOf(FindBuf), LongInt(@N), 1) = 0 Then
  Begin
    A := RdB(LongInt(@FindBuf) + 24);
    Dummy := DosFindClose(H);
    If (A And $10) <> 0 Then
    Begin
      FdDir := S + '\'; FdFill;
      Exit;
    End;
  End;
  FdRes := S;
  FdChoose := True;
End;

Function FileProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var I : LongInt;
Begin
  FileProc := 0;
  Case Msg Of
    WM_PAINT : DlgPaint(H);
    WM_CONTROL :
      If Lo16(Mp1) = ID_LIST Then
      Begin
        I := WinSendMsg(DlgLb, LM_QUERYSELECTION, -1, 0);
        If (I >= 0) And (I < FdN) Then
        Begin
          If Hi16(Mp1) = LN_ENTER Then
          Begin
            If FdChoose(FdItem[I]) Then DlgEnd := ID_OK;
          End
          Else If Hi16(Mp1) = LN_SELECT Then
            If FdItem[I][1] <> '[' Then Dummy := WinSetWindowText(DlgEf, Z(FdItem[I]));
        End;
      End;
    WM_COMMAND :
      If Lo16(Mp1) = ID_OK Then
      Begin
        If FdChoose(CtlText(DlgEf)) Then DlgEnd := ID_OK;
      End
      Else If Lo16(Mp1) = ID_CANCEL Then DlgEnd := ID_CANCEL;
    WM_CHAR : FileProc := DlgKey(H, Msg, Mp1, Mp2);
    WM_CLOSE : DlgEnd := ID_CANCEL;
  Else
    FileProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

{ boite Ouvrir (Save False) ou Enregistrer sous ; Name : nom propose,
  recoit le nom complet choisi }
Function FileDialog(Save : Boolean; Var Name : String) : Boolean;
Var W, H, C : LongInt; S, Title : String;
Begin
  FileDialog := False;
  W := 440; H := 330;
  If Save Then Title := L('Enregistrer sous', 'Save As', 'Speichern unter', 'Salva con nome', 'Guardar como')
  Else Title := L('Ouvrir', 'Open', #148'ffnen', 'Apri', 'Abrir');
  If Not DlgOpen('NPFILE', Title, W, H) Then Exit;
  C := Ctl(WC_STATIC, Z(L('Nom du fichier :', 'File name:', 'Dateiname:', 'Nome file:', 'Nombre:')),
           SS_TEXT Or DT_VCENTER, 10, H - 28, W - 20, 20, 10);
  Gray(C);
  DlgEf := Ctl(WC_ENTRYFIELD, 0, WS_TABSTOP Or ES_AUTOSCROLL Or ES_MARGIN, 10, H - 52, W - 20, 20, ID_EF);
  Dummy := WinSendMsg(DlgEf, EM_SETTEXTLIMIT, 250, 0);
  C := Ctl(WC_STATIC, Z(L('R'#130'pertoire :', 'Folder:', 'Ordner:', 'Cartella:', 'Carpeta:')),
           SS_TEXT Or DT_VCENTER, 10, H - 78, 100, 20, 11);
  Gray(C);
  DlgDl := Ctl(WC_STATIC, 0, SS_TEXT Or DT_VCENTER, 110, H - 78, W - 120, 20, 12);
  Gray(DlgDl);
  DlgLb := Ctl(WC_LISTBOX, 0, WS_TABSTOP, 10, 44, W - 20, H - 44 - 86, ID_LIST);
  If Save Then S := L('Enregistrer', 'Save', 'Speichern', 'Salva', 'Guardar') Else S := L('Ouvrir', 'Open', #148'ffnen', 'Apri', 'Abrir');
  Dummy := Ctl(WC_BUTTON, Z(S), WS_TABSTOP Or BS_PUSHBUTTON Or BS_DEFAULT, W - 208, 8, 96, 26, ID_OK);
  Dummy := Ctl(WC_BUTTON, Z(L('Annuler', 'Cancel', 'Abbrechen', 'Annulla', 'Cancelar')),
               WS_TABSTOP Or BS_PUSHBUTTON, W - 104, 8, 96, 26, ID_CANCEL);
  FdSave := Save;
  FdMask := '*.TXT';
  FdDir := DirOf(Name);
  If FdDir = '' Then FdDir := CurDir;
  S := BaseName(Name);
  FdFill;
  Dummy := WinSetWindowText(DlgEf, Z(S));
  Dummy := WinSendMsg(DlgEf, EM_SETSEL, Length(S) Shl 16, 0);
  FdRes := '';
  If DlgRun(DlgEf) = ID_OK Then
  Begin
    Name := FdRes;
    FileDialog := True;
  End;
  DlgClose;
End;

{ --- Rechercher --- }

Procedure FindNext(Quiet : Boolean);
Var I, K, N : LongInt; Ok : Boolean; C1, C2 : Char;
Begin
  If FindStr = '' Then Exit;
  N := Length(FindStr);
  For I := Cur To Len - N Do
  Begin
    Ok := True;
    For K := 1 To N Do
    Begin
      C1 := Chr(Buf^[I + K - 1]); C2 := FindStr[K];
      If Not FindCase Then Begin C1 := UpCase(C1); C2 := UpCase(C2); End;
      If C1 <> C2 Then Begin Ok := False; Break; End;
    End;
    If Ok Then
    Begin
      Sel := I; Cur := I + N; Group := False;
      ShowCaret; UpdateBars; Redraw;
      Exit;
    End;
  End;
  If Not Quiet Then
    Dummy := MsgBox(L('Impossible de trouver '#174' ', 'Cannot find "', '"', 'Impossibile trovare "',
                      'No se encuentra "') + FindStr +
                    L(' '#175'.', '".', '" nicht gefunden.', '".', '".'), MB_OK Or MB_INFORMATION);
End;

Function FindProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Begin
  FindProc := 0;
  Case Msg Of
    WM_PAINT : DlgPaint(H);
    WM_COMMAND :
      If Lo16(Mp1) = ID_OK Then
      Begin
        FindStr := CtlText(DlgEf);
        FindCase := WinSendMsg(DlgCk, BM_QUERYCHECK, 0, 0) <> 0;
        FindNext(False);
        Dummy := WinSetFocus(HWND_DESKTOP, DlgEf);
      End
      Else If Lo16(Mp1) = ID_CANCEL Then DlgEnd := ID_CANCEL;
    WM_CHAR : FindProc := DlgKey(H, Msg, Mp1, Mp2);
    WM_CLOSE : DlgEnd := ID_CANCEL;
  Else
    FindProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

Procedure FindDialog;
Var C, W, H : LongInt;
Begin
  W := 400; H := 90;
  If Not DlgOpen('NPFIND', L('Rechercher', 'Find', 'Suchen', 'Trova', 'Buscar'), W, H) Then Exit;
  C := Ctl(WC_STATIC, Z(L('Rechercher :', 'Find what:', 'Suchen nach:', 'Trova:', 'Buscar:')),
           SS_TEXT Or DT_VCENTER, 10, H - 32, 100, 20, 10);
  Gray(C);
  DlgEf := Ctl(WC_ENTRYFIELD, 0, WS_TABSTOP Or ES_AUTOSCROLL Or ES_MARGIN, 110, H - 32, W - 230, 20, ID_EF);
  Dummy := WinSendMsg(DlgEf, EM_SETTEXTLIMIT, 63, 0);
  Dummy := WinSetWindowText(DlgEf, Z(FindStr));
  Dummy := WinSendMsg(DlgEf, EM_SETSEL, Length(FindStr) Shl 16, 0);
  DlgCk := Ctl(WC_BUTTON, Z(L('Respecter la casse', 'Match case', 'Gro'#225'-/Kleinschreibung',
                                'Maiuscole/minuscole', 'Coincidir may'#163'sculas')),
               WS_TABSTOP Or BS_AUTOCHECKBOX, 10, 12, 220, 20, ID_CASE);
  Gray(DlgCk);
  Dummy := WinSendMsg(DlgCk, BM_SETCHECK, Ord(FindCase), 0);
  Dummy := Ctl(WC_BUTTON, Z(L('Suivant', 'Find Next', 'Weitersuchen', 'Successivo', 'Siguiente')),
               WS_TABSTOP Or BS_PUSHBUTTON Or BS_DEFAULT, W - 110, H - 36, 100, 26, ID_OK);
  Dummy := Ctl(WC_BUTTON, Z(L('Annuler', 'Cancel', 'Abbrechen', 'Annulla', 'Cancelar')),
               WS_TABSTOP Or BS_PUSHBUTTON, W - 110, 8, 100, 26, ID_CANCEL);
  Dummy := DlgRun(DlgEf);
  DlgClose;
End;

{ ------------------------------------------------------- commandes }

{ question "enregistrer les modifications ?" (onglet actif) ; True si on
  peut continuer }
Function AskSave : Boolean;
Var R : LongInt; S : String;
Begin
  AskSave := True;
  If Not Dirty Then Exit;
  S := TabName(CurTab);
  R := MsgBox(L('Le texte du fichier ', 'The text in the ', 'Der Text in der Datei ', 'Il testo del file ',
                'El texto del archivo ') + S +
              L(' a '#130't'#130' modifi'#130'.|Voulez-vous enregistrer les modifications ?',
                ' file has changed.|Do you want to save the changes?',
                ' wurde ge'#132'ndert.|'#142'nderungen speichern?',
                ' '#138' stato modificato.|Salvare le modifiche?',
                ' ha cambiado.|'#168'Desea guardar los cambios?'), MB_YESNOCANCEL Or MB_ICONQUESTION);
  If R = MBID_YES Then
  Begin
    If NotePath = '' Then
    Begin
      S := CurDir + '*.TXT';
      If Not FileDialog(True, S) Then Begin AskSave := False; Exit; End;
      If (Pos('.', BaseName(S)) = 0) Then S := S + '.TXT';
      AskSave := WriteFile(S);
    End
    Else AskSave := WriteFile(NotePath);
  End
  Else If R <> MBID_NO Then AskSave := False;
End;

Procedure SaveAs;
Var S : String;
Begin
  If NotePath = '' Then S := CurDir + '*.TXT' Else S := NotePath;
  If FileDialog(True, S) Then
  Begin
    If Pos('.', BaseName(S)) = 0 Then S := S + '.TXT';
    Dummy := WriteFile(S);
  End;
End;

Procedure SaveCur;
Begin
  If NotePath = '' Then SaveAs Else Dummy := WriteFile(NotePath);
End;

Procedure About;
Begin
  Inc(ModalDepth);
  Dummy := WinMessageBox(HWND_DESKTOP, Frame,
    Z(AppName + Chr(10) + 'OS/2-0 (Presentation Manager)' + Chr(10) +
      L('Port'#130' de Pasdows 95, avec onglets', 'Ported from Pasdows 95, with tabs',
        'Portiert von Pasdows 95, mit Tabs', 'Portato da Pasdows 95, con schede',
        'Portado de Pasdows 95, con pesta'#164'as') + Chr(10) + 'Copyright (C) 2026 Gladir.com'),
    Z2(L('A propos du Bloc-notes', 'About Notepad', #154'ber Editor', 'Informazioni su Blocco note',
         'Acerca del Bloc de notas')), 0, MB_OK Or MB_INFORMATION Or MB_MOVEABLE);
  Dec(ModalDepth);
End;

Procedure TimeDate;
Var B : Array[0..15] Of Byte; T : String;
Begin
  FillChar(B, SizeOf(B), 0);
  Dummy := DosGetDateTime(LongInt(@B));
  T := Pad2(B[0]) + ':' + Pad2(B[1]) + ' ' + Pad2(B[4]) + '/' + Pad2(B[5]) + '/' + IStr(B[6] Or (B[7] Shl 8));
  Group := False; Snap; Dummy := DelSel;
  InsertStr(T);
End;

{ ---------------------------------------------------------- onglets }

{ l'etat de l'onglet actif passe des variables globales a son
  enregistrement (blocs a la taille du texte et de la copie pour
  Annuler) ; False s'il manque de memoire }
Function StashTab : Boolean;
Var P, Q : PBytes; N, M : LongInt;
Begin
  StashTab := True;
  If (CurTab < 0) Or (CurTab >= NTabs) Then Exit;
  N := Len + 16;
  GetMem(P, N);
  Q := Nil; M := 0;
  If UndoOk Then
  Begin
    M := UndoLen + 16;
    GetMem(Q, M);
  End;
  If (P = Nil) Or (UndoOk And (Q = Nil)) Then
  Begin
    If P <> Nil Then FreeMem(P, N);
    If Q <> Nil Then FreeMem(Q, M);
    Dummy := MsgBox(L('M'#130'moire insuffisante pour changer d''onglet.', 'Not enough memory to switch tabs.',
                      'Zu wenig Speicher.', 'Memoria insufficiente.', 'Memoria insuficiente.'), MB_OK Or MB_WARNING);
    StashTab := False;
    Exit;
  End;
  If Len > 0 Then Move(Buf^, P^, Len);
  If (Q <> Nil) And (UndoLen > 0) Then Move(UndoB^, Q^, UndoLen);
  Tabs[CurTab].Txt := P; Tabs[CurTab].TCap := N; Tabs[CurTab].TLen := Len;
  Tabs[CurTab].Und := Q; Tabs[CurTab].UCap := M; Tabs[CurTab].ULen := UndoLen;
  Tabs[CurTab].TCur := Cur; Tabs[CurTab].TSel := Sel; Tabs[CurTab].TTop := Top;
  Tabs[CurTab].TLeft := Left; Tabs[CurTab].TUPos := UndoPos;
  Tabs[CurTab].TUOk := UndoOk; Tabs[CurTab].TDirty := Dirty;
  Tabs[CurTab].Path := NotePath;
End;

{ l'onglet K devient l'onglet actif (son texte revient dans Buf) }
Procedure LoadTab(K : LongInt);
Var P : PBytes;
Begin
  CurTab := K;
  Len := 0;
  P := Tabs[K].Txt;
  If P <> Nil Then
  Begin
    Len := Tabs[K].TLen;
    If Len > 0 Then Move(P^, Buf^, Len);
    FreeMem(P, Tabs[K].TCap);
    Tabs[K].Txt := Nil;
  End;
  UndoOk := Tabs[K].TUOk; UndoLen := Tabs[K].ULen;
  P := Tabs[K].Und;
  If P <> Nil Then
  Begin
    If UndoLen > 0 Then Move(P^, UndoB^, UndoLen);
    FreeMem(P, Tabs[K].UCap);
    Tabs[K].Und := Nil;
  End
  Else UndoOk := False;
  Cur := MinL(Tabs[K].TCur, Len); Sel := Tabs[K].TSel; Top := MinL(Tabs[K].TTop, Len);
  If Sel > Len Then Sel := -1;
  Left := Tabs[K].TLeft; UndoPos := Tabs[K].TUPos;
  Dirty := Tabs[K].TDirty; NotePath := Tabs[K].Path;
  Group := False; MouseDown := False;
End;

{ memoire d'un onglet inactif }
Procedure FreeTab(K : LongInt);
Begin
  If Tabs[K].Txt <> Nil Then FreeMem(Tabs[K].Txt, Tabs[K].TCap);
  If Tabs[K].Und <> Nil Then FreeMem(Tabs[K].Und, Tabs[K].UCap);
  Tabs[K].Txt := Nil; Tabs[K].Und := Nil;
End;

{ plus petit numero de "Sans titre" libre }
Function FreeUNum : LongInt;
Var N, J : LongInt; Used : Boolean;
Begin
  N := 1;
  Repeat
    Used := False;
    For J := 0 To NTabs - 1 Do
      If (J <> CurTab) And (TPath(J) = '') And (Tabs[J].UNum = N) Then Used := True;
    If Used Then Inc(N);
  Until Not Used;
  FreeUNum := N;
End;

{ nouvel onglet vide, qui devient l'onglet actif ; Stash : garder
  d'abord l'onglet actif }
Function NewTab(Stash : Boolean) : Boolean;
Var K : LongInt;
Begin
  NewTab := False;
  If NTabs >= MaxTabs Then
  Begin
    Dummy := MsgBox(L('Trop d''onglets ouverts (32 au plus).', 'Too many tabs (32 at most).',
                      'Zu viele Tabs (h'#148'chstens 32).', 'Troppe schede (al massimo 32).',
                      'Demasiadas pesta'#164'as (32 como m'#160'ximo).'), MB_OK Or MB_WARNING);
    Exit;
  End;
  If Stash Then
    If Not StashTab Then Exit;
  K := NTabs;
  Inc(NTabs);
  Tabs[K].Path := ''; Tabs[K].Txt := Nil; Tabs[K].Und := Nil;
  Tabs[K].TLen := 0; Tabs[K].ULen := 0; Tabs[K].TCap := 0; Tabs[K].UCap := 0;
  Tabs[K].TCur := 0; Tabs[K].TSel := -1; Tabs[K].TTop := 0; Tabs[K].TLeft := 0; Tabs[K].TUPos := 0;
  Tabs[K].TUOk := False; Tabs[K].TDirty := False;
  Tabs[K].Enc := ENC_850; Tabs[K].Eol := EOL_CRLF; Tabs[K].UNum := 0;
  CurTab := K;
  ResetDoc;
  Tabs[K].UNum := FreeUNum;
  ShowCurTab := True;
  NewTab := True;
End;

Procedure SwitchTo(K : LongInt);
Begin
  If (K < 0) Or (K >= NTabs) Or (K = CurTab) Then Exit;
  If Not StashTab Then Exit;
  BlkEnd;
  LoadTab(K);
  ShowCurTab := True;
  Changed;
End;

{ retirer l'onglet K sans question ; le dernier onglet ferme est
  remplace par un onglet vide }
Procedure DropTab(K : LongInt);
Var I, Was : LongInt;
Begin
  Was := CurTab;
  If K <> CurTab Then FreeTab(K);
  For I := K To NTabs - 2 Do Tabs[I] := Tabs[I + 1];
  Dec(NTabs);
  If NTabs = 0 Then
  Begin
    CurTab := -1;
    Dummy := NewTab(False);
  End
  Else If K = Was Then LoadTab(MinL(K, NTabs - 1))
  Else If K < Was Then Dec(CurTab);
  ShowCurTab := True;
  Changed;
End;

{ fermer l'onglet K (question si modifie) ; False si annule }
Function CloseTab(K : LongInt) : Boolean;
Begin
  CloseTab := False;
  If (K < 0) Or (K >= NTabs) Then Exit;
  If TIsDirty(K) Then
  Begin
    SwitchTo(K);
    If CurTab <> K Then Exit;
    If Not AskSave Then Begin Changed; Exit; End;
  End;
  DropTab(K);
  CloseTab := True;
End;

Procedure CloseOthers(K : LongInt);
Var J : LongInt;
Begin
  J := NTabs - 1;
  While J >= 0 Do
  Begin
    If J <> K Then
    Begin
      If Not CloseTab(J) Then Exit;
      If J < K Then Dec(K);
    End;
    Dec(J);
  End;
  SwitchTo(K);
End;

Procedure CloseRight(K : LongInt);
Begin
  While NTabs - 1 > K Do
    If Not CloseTab(NTabs - 1) Then Exit;
  SwitchTo(K);
End;

{ deplacer l'onglet A a la place B (glisser) }
Procedure MoveTab(A, B : LongInt);
Var T : TTab; I : LongInt;
Begin
  If (A = B) Or (A < 0) Or (B < 0) Or (A >= NTabs) Or (B >= NTabs) Then Exit;
  T := Tabs[A];
  If A < B Then
    For I := A To B - 1 Do Tabs[I] := Tabs[I + 1]
  Else
    For I := A DownTo B + 1 Do Tabs[I] := Tabs[I - 1];
  Tabs[B] := T;
  If CurTab = A Then CurTab := B
  Else If (A < CurTab) And (CurTab <= B) Then Dec(CurTab)
  Else If (B <= CurTab) And (CurTab < A) Then Inc(CurTab);
  ShowCurTab := True;
End;

{ ouvrir P : onglet deja ouvert active, sinon nouvel onglet (sauf si
  l'onglet actif est vide et non modifie) }
Function OpenPath(P : String) : Boolean;
Var K : LongInt; Fresh : Boolean;
Begin
  OpenPath := False;
  If P = '' Then Exit;
  For K := 0 To NTabs - 1 Do
    If UpStr(TPath(K)) = UpStr(P) Then
    Begin
      SwitchTo(K);
      OpenPath := True;
      Exit;
    End;
  Fresh := False;
  If (NotePath <> '') Or (Len <> 0) Or Dirty Then
  Begin
    If Not NewTab(True) Then Exit;
    Fresh := True;
  End;
  If LoadFile(P) Then
  Begin
    ShowCurTab := True;
    OpenPath := True;
  End
  Else If Fresh Then DropTab(CurTab);
End;

{ Enregistrer tout : chaque document modifie (Enregistrer sous pour un
  document sans nom) }
Procedure SaveAll;
Var K, Orig : LongInt;
Begin
  Orig := CurTab;
  For K := 0 To NTabs - 1 Do
    If TIsDirty(K) Then
    Begin
      SwitchTo(K);
      If CurTab = K Then SaveCur;
    End;
  SwitchTo(Orig);
  Changed;
End;

{ liste des onglets dans OS2.INI (option Restore) }
Procedure SaveSession;
Var K, N, A : LongInt;
Begin
  If Not OptSession Then Exit;
  N := 0; A := 0;
  For K := 0 To NTabs - 1 Do
    If TPath(K) <> '' Then
    Begin
      If K = CurTab Then A := N;
      CfgPut('File' + IStr(N), TPath(K));
      Inc(N);
    End;
  CfgPut('Count', IStr(N));
  CfgPut('Active', IStr(A));
End;

Procedure RestoreSession;
Var K, N, A : LongInt; P : String; Act : String;
Begin
  N := SVal(CfgGet('Count'));
  If N > MaxTabs Then N := MaxTabs;
  A := SVal(CfgGet('Active'));
  Act := '';
  For K := 0 To N - 1 Do
  Begin
    P := CfgGet('File' + IStr(K));
    If FileExists(P) Then
    Begin
      If OpenPath(P) And (K = A) Then Act := P;
    End;
  End;
  If Act <> '' Then Dummy := Ord(OpenPath(Act));
End;

{ toutes les questions d'enregistrement avant de quitter ; False si
  annule }
Function QueryQuit : Boolean;
Var K : LongInt;
Begin
  QueryQuit := False;
  For K := 0 To NTabs - 1 Do
    If TIsDirty(K) Then
    Begin
      SwitchTo(K);
      If CurTab <> K Then Exit;
      If Not AskSave Then Begin Changed; Exit; End;
    End;
  SaveSession;
  QueryQuit := True;
End;

{ Nouvelle fenetre : un autre NOTEPAD.EXE (parametre /N) }
Procedure NewWindow;
Var P : String; Res : Array[0..1] Of LongInt; Fail : Array[0..63] Of Byte; Rc : LongInt;
Begin
  P := ParamStr(0);
  If Pos(':', P) = 0 Then P := 'C:\NOTEPAD.EXE';
  PutZ(LongInt(@TxtBuf), P);
  PutZ(LongInt(@TxtBuf) + Length(P) + 1, '/N');
  WrB(LongInt(@TxtBuf) + Length(P) + 4, 0);
  Res[0] := 0; Res[1] := 0;
  Rc := DosExecPgm(LongInt(@Fail), 64, 4, LongInt(@TxtBuf), 0, LongInt(@Res), Z2(P));
  If Rc <> 0 Then
    Dummy := MsgBox(L('Impossible de lancer ', 'Cannot start ', 'Kann nicht starten: ', 'Impossibile avviare ',
                      'No se puede iniciar ') + P + ' (' + IStr(Rc) + ').', MB_OK Or MB_WARNING);
End;

{ menu Fenetre : liste des documents ouverts }
Procedure RebuildWinMenu;
Var It : Array[0..3] Of LongInt; H, K : LongInt; S : String;
Begin
  If MenuHw = 0 Then Exit;
  It[0] := 0; It[1] := 0; It[2] := 0; It[3] := 0;
  If WinSendMsg(MenuHw, MM_QUERYITEM, idWindow, LongInt(@It)) = 0 Then Exit;
  H := It[2];
  If H = 0 Then Exit;
  For K := 0 To MaxTabs - 1 Do Dummy := WinSendMsg(H, MM_DELETEITEM, idWin0 + K, 0);
  For K := 0 To NTabs - 1 Do
  Begin
    It[0] := $FFFF Or (MIS_TEXT Shl 16);
    If K = CurTab Then It[1] := MIA_CHECKED Or ((idWin0 + K) Shl 16)
    Else It[1] := (idWin0 + K) Shl 16;
    It[2] := 0; It[3] := 0;
    If K < 9 Then S := '~' + IStr(K + 1) + ' ' Else S := IStr(K + 1) + ' ';
    S := S + TabLabel(K);
    If TPath(K) <> '' Then S := S + '  (' + Copy(DirOf(TPath(K)), 1, 40) + ')';
    If K < 8 Then S := S + #9'Alt+' + IStr(K + 1)
    Else If K = NTabs - 1 Then S := S + #9'Alt+9';
    Dummy := WinSendMsg(H, MM_INSERTITEM, LongInt(@It), Z(S));
  End;
End;

{ titre et menu Fenetre a jour (le menu seulement s'il a change) }
Procedure SyncUI;
Var K, J, Sg : LongInt; S : String;
Begin
  If (CurTab < 0) Or (CurTab >= NTabs) Then Exit;
  SetTitle;
  Sg := NTabs * 7919 + CurTab * 131;
  For K := 0 To NTabs - 1 Do
  Begin
    S := TabLabel(K) + TPath(K);
    For J := 1 To Length(S) Do Sg := (Sg * 31 + Ord(S[J]) + K) And $3FFFFFFF;
  End;
  If Sg <> WinSig Then
  Begin
    WinSig := Sg;
    RebuildWinMenu;
  End;
End;

{ ------------------------------------------------- instance unique }

{ fenetre cliente d'un autre Bloc-notes (0 : aucun) }
Function FindOther : LongInt;
Var He, H, C : LongInt;
Begin
  FindOther := 0;
  He := WinBeginEnumWindows(HWND_DESKTOP);
  If He = 0 Then Exit;
  H := WinGetNextWindow(He);
  While H <> 0 Do
  Begin
    C := WinWindowFromID(H, FID_CLIENT);
    If (C <> 0) And (C <> Client) Then
    Begin
      TxtBuf[0] := 0;
      Dummy := WinQueryClassName(C, 64, LongInt(@TxtBuf));
      If GetZ(LongInt(@TxtBuf)) = 'OS2NOTEPAD' Then
      Begin
        FindOther := C;
        Break;
      End;
    End;
    H := WinGetNextWindow(He);
  End;
  Dummy := WinEndEnumWindows(He);
End;

{ remettre P a un Bloc-notes deja ouvert ; True s'il l'a pris }
Function SendToOther(P : String) : Boolean;
Var C, M, I : LongInt;
Begin
  SendToOther := False;
  C := FindOther;
  If C = 0 Then Exit;
  M := 0;
  If DosGetNamedSharedMem(LongInt(@M), Z(ShName), 3) <> 0 Then Exit;
  If M = 0 Then Exit;
  { un autre lancement en cours : attendre qu'il soit pris }
  I := 0;
  While (RdL(M) <> 0) And (I < 40) Do
  Begin
    Dummy := DosSleep(50);
    Inc(I);
  End;
  PutZ(M + 8, P);
  WrL(M + 4, C);
  WrL(M, 1);
  If WinPostMsg(C, WM_NPOPEN, 0, 0) = 0 Then
  Begin
    WrL(M, 0);
    Exit;
  End;
  I := 0;
  While (RdL(M) <> 0) And (I < 80) Do
  Begin
    Dummy := DosSleep(50);
    Inc(I);
  End;
  If RdL(M) <> 0 Then
  Begin
    WrL(M, 0);
    Exit;
  End;
  SendToOther := True;
End;

{ noms remis par d'autres lancements : ouverts quand aucune boite
  modale n'est ouverte }
Procedure ProcessPending;
Var K : LongInt; P : String;
Begin
  If (NPend = 0) Or (ModalDepth > 0) Or (DlgFr <> 0) Then Exit;
  Dummy := WinStopTimer(Hab, Client, 1);
  For K := 0 To NPend - 1 Do
  Begin
    P := Pend[K];
    Dummy := Ord(OpenPath(P));
  End;
  NPend := 0;
  Dummy := WinSetWindowPos(Frame, HWND_TOP, 0, 0, 0, 0, SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE Or SWP_RESTORE);
  Dummy := WinSetActiveWindow(HWND_DESKTOP, Frame);
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
  Changed;
End;

{ ---------------------------------------------------------- dessin }

Procedure TextAt(Hps, X, Row : LongInt; S : String; Fg, Bg : LongInt);
Var Rc : Array[0..3] Of LongInt;
Begin
  If S = '' Then Exit;
  PutZ(LongInt(@TxtBuf), S);
  Rc[0] := X; Rc[1] := TxtTop - (Row + 1) * ChH; Rc[2] := X + Length(S) * ChW; Rc[3] := TxtTop - Row * ChH;
  Dummy := WinFillRect(Hps, LongInt(@Rc), Bg);
  Dummy := WinDrawText(Hps, Length(S), LongInt(@TxtBuf), LongInt(@Rc), Fg, Bg, 0);
End;

{ rectangle plein (bornes comprises) }
Procedure Box(Hps, X1, Y1, X2, Y2, C : LongInt);
Var Rc : Array[0..3] Of LongInt;
Begin
  Rc[0] := X1; Rc[1] := Y1; Rc[2] := X2 + 1; Rc[3] := Y2 + 1;
  Dummy := WinFillRect(Hps, LongInt(@Rc), C);
End;

{ trait GPI }
Procedure GLine(Hps, X1, Y1, X2, Y2, C : LongInt);
Var P : Array[0..1] Of LongInt;
Begin
  Dummy := GpiSetColor(Hps, C);
  P[0] := X1; P[1] := Y1;
  Dummy := GpiMove(Hps, LongInt(@P));
  P[0] := X2; P[1] := Y2;
  Dummy := GpiLine(Hps, LongInt(@P));
End;

{ texte a la position X, Y (bas du caractere) }
Procedure GText(Hps, X, Y : LongInt; S : String; Fg, Bg : LongInt);
Var Rc : Array[0..3] Of LongInt;
Begin
  If S = '' Then Exit;
  PutZ(LongInt(@TxtBuf), S);
  Rc[0] := X; Rc[1] := Y; Rc[2] := X + Length(S) * ChW; Rc[3] := Y + ChH;
  Dummy := WinFillRect(Hps, LongInt(@Rc), Bg);
  Dummy := WinDrawText(Hps, Length(S), LongInt(@TxtBuf), LongInt(@Rc), Fg, Bg, 0);
End;

{ cadre en relief (Up) ou en creux }
Procedure Bevel(Hps, X1, Y1, X2, Y2 : LongInt; Up : Boolean);
Var C1, C2 : LongInt;
Begin
  If Up Then Begin C1 := CLR_WHITE; C2 := CLR_DARKGRAY; End
  Else Begin C1 := CLR_DARKGRAY; C2 := CLR_WHITE; End;
  GLine(Hps, X1, Y1, X1, Y2, C1);
  GLine(Hps, X1, Y2, X2, Y2, C1);
  GLine(Hps, X2, Y2, X2, Y1, C2);
  GLine(Hps, X2, Y1, X1, Y1, C2);
End;

{ largeur d'un onglet }
Function TabW(K : LongInt) : LongInt;
Var W : LongInt;
Begin
  W := Length(TabLabel(K)) * ChW;
  If W < 56 Then W := 56;
  W := W + 30;
  If W > 184 Then W := 184;
  TabW := W;
End;

Function SumW(A, B : LongInt) : LongInt;
Var K, S : LongInt;
Begin
  S := 0;
  For K := A To B Do S := S + TabW(K) + 1;
  SumW := S;
End;

{ place des onglets montres (TabFirst..TabLast) et de leurs cases de
  fermeture ; fleches quand ils ne tiennent pas tous }
Procedure TabLayout;
Var K, X, Avail, Y0 : LongInt;
Begin
  For K := 0 To MaxTabs - 1 Do
  Begin
    TabX1[K] := -1; TabX2[K] := -1; CloseX[K] := -1; CloseY[K] := -1;
  End;
  Avail := CliW - 8;
  ArrowsOn := SumW(0, NTabs - 1) > Avail;
  If Not ArrowsOn Then TabFirst := 0
  Else
  Begin
    Avail := CliW - 8 - 2 * ArrW - 4;
    If TabFirst > NTabs - 1 Then TabFirst := NTabs - 1;
    If TabFirst < 0 Then TabFirst := 0;
    If ShowCurTab And (CurTab >= 0) Then
    Begin
      If CurTab < TabFirst Then TabFirst := CurTab;
      While (TabFirst < CurTab) And (SumW(TabFirst, CurTab) > Avail) Do Inc(TabFirst);
    End;
    While (TabFirst > 0) And (SumW(TabFirst - 1, NTabs - 1) <= Avail) Do Dec(TabFirst);
  End;
  ShowCurTab := False;
  Y0 := TxtTop;
  X := 4; TabLast := TabFirst - 1;
  For K := TabFirst To NTabs - 1 Do
  Begin
    If (X + TabW(K) > 4 + Avail) And (K > TabFirst) Then Break;
    TabX1[K] := X; TabX2[K] := X + TabW(K) - 1;
    CloseX[K] := TabX2[K] - 15;
    If K = CurTab Then CloseY[K] := Y0 + 6 Else CloseY[K] := Y0 + 5;
    X := X + TabW(K) + 1;
    TabLast := K;
  End;
End;

{ un onglet, a la maniere des onglets des carnets de Warp }
Procedure DrawTab(Hps, K : LongInt);
Var X1, X2, YB, YH, Fill, Edge, M, BX, BY : LongInt; Act : Boolean; S : String;
Begin
  Act := K = CurTab;
  X1 := TabX1[K]; X2 := TabX2[K];
  If Act Then
  Begin
    YB := TxtTop; YH := TxtTop + TabH - 2; X1 := X1 - 2; X2 := X2 + 2;
    Fill := CLR_WHITE; Edge := CLR_DARKGRAY;
  End
  Else
  Begin
    YB := TxtTop + 1; YH := TxtTop + TabH - 5;
    Fill := CLR_PALEGRAY; Edge := CLR_WHITE;
  End;
  Box(Hps, X1 + 1, YB, X2 - 2, YH - 1, Fill);
  Box(Hps, X1 + 3, YH - 1, X2 - 3, YH - 1, Fill);
  { gauche, biseau, haut : lumiere }
  GLine(Hps, X1, YB, X1, YH - 2, Edge);
  GLine(Hps, X1, YH - 2, X1 + 2, YH, Edge);
  GLine(Hps, X1 + 2, YH, X2 - 3, YH, Edge);
  { droite : ombre }
  GLine(Hps, X2 - 2, YH, X2, YH - 2, CLR_BLACK);
  GLine(Hps, X2, YH - 2, X2, YB, CLR_BLACK);
  GLine(Hps, X2 - 1, YH - 2, X2 - 1, YB, CLR_DARKGRAY);
  If Act Then GLine(Hps, X1 + 1, YB, X1 + 1, YH - 2, CLR_WHITE);
  { nom }
  S := TabLabel(K);
  M := MaxL(1, (X2 - X1 - 28) Div ChW);
  If Length(S) > M Then S := Copy(S, 1, MaxL(1, M - 2)) + '..';
  GText(Hps, X1 + 7, YB + 2, S, CLR_BLACK, Fill);
  { case de fermeture }
  BX := CloseX[K]; BY := CloseY[K];
  If Act Then BX := BX + 1;
  Box(Hps, BX + 1, BY + 1, BX + 9, BY + 9, CLR_PALEGRAY);
  Bevel(Hps, BX, BY, BX + 10, BY + 10, True);
  GLine(Hps, BX + 3, BY + 3, BX + 7, BY + 7, CLR_BLACK);
  GLine(Hps, BX + 3, BY + 7, BX + 7, BY + 3, CLR_BLACK);
  GLine(Hps, BX + 4, BY + 3, BX + 7, BY + 6, CLR_BLACK);
  GLine(Hps, BX + 4, BY + 7, BX + 7, BY + 4, CLR_BLACK);
End;

{ bouton a fleche (comme les fleches des carnets d'OS/2) }
Procedure DrawArrow(Hps, X, Y : LongInt; Right, En : Boolean);
Var I, C, Cx : LongInt;
Begin
  Box(Hps, X + 1, Y + 1, X + ArrW - 2, Y + 14, CLR_PALEGRAY);
  Bevel(Hps, X, Y, X + ArrW - 1, Y + 15, True);
  GLine(Hps, X + ArrW - 1, Y, X + ArrW - 1, Y + 15, CLR_BLACK);
  If En Then C := CLR_BLACK Else C := CLR_DARKGRAY;
  Cx := X + ArrW Div 2;
  For I := 0 To 4 Do
    If Right Then GLine(Hps, Cx - 2 + I, Y + 3 + I, Cx - 2 + I, Y + 12 - I, C)
    Else GLine(Hps, Cx + 2 - I, Y + 3 + I, Cx + 2 - I, Y + 12 - I, C);
End;

Function ArrowX : LongInt;
Begin
  ArrowX := CliW - 2 * ArrW - 3;
End;

Procedure PaintTabs(Hps : LongInt);
Var K, YT : LongInt;
Begin
  YT := TxtTop + TabH - 1;
  Box(Hps, 0, TxtTop, CliW - 1, YT, CLR_PALEGRAY);
  TabLayout;
  { bord du haut de la page }
  GLine(Hps, 0, TxtTop, CliW - 1, TxtTop, CLR_DARKGRAY);
  For K := TabFirst To TabLast Do
    If K <> CurTab Then DrawTab(Hps, K);
  If (CurTab >= TabFirst) And (CurTab <= TabLast) Then DrawTab(Hps, CurTab);
  If ArrowsOn Then
  Begin
    Box(Hps, ArrowX - 3, TxtTop + 1, CliW - 1, YT, CLR_PALEGRAY);
    DrawArrow(Hps, ArrowX, TxtTop + 4, False, TabFirst > 0);
    DrawArrow(Hps, ArrowX + ArrW, TxtTop + 4, True, TabLast < NTabs - 1);
  End;
End;

{ case en creux de la barre d'etat }
Procedure StatField(Hps, X1, X2 : LongInt; S : String);
Begin
  If X2 <= X1 + 4 Then Exit;
  Bevel(Hps, X1, 2, X2, StatH - 3, False);
  If Length(S) * ChW > X2 - X1 - 6 Then S := Copy(S, 1, MaxL(0, (X2 - X1 - 6) Div ChW));
  GText(Hps, X1 + 4, 2, S, CLR_BLACK, CLR_PALEGRAY);
End;

Procedure PaintStatus(Hps : LongInt);
Var Ln, Col, X, W : LongInt; S : String;
Begin
  If StatH = 0 Then Exit;
  Box(Hps, 0, 0, CliW - 1, StatH - 1, CLR_PALEGRAY);
  GLine(Hps, 0, StatH - 1, CliW - 1, StatH - 1, CLR_WHITE);
  Ln := LineOf(Cur); Col := Cur - LineStart(Cur);
  X := CliW - 4;
  S := EolName(Tabs[CurTab].Eol);
  W := Length(S) * ChW + 10;
  StatField(Hps, X - W, X, S);
  X := X - W - 4;
  S := EncName(Tabs[CurTab].Enc);
  W := Length(S) * ChW + 10;
  StatField(Hps, X - W, X, S);
  X := X - W - 4;
  S := L('Onglet ', 'Tab ', 'Tab ', 'Scheda ', 'Pesta'#164'a ') + IStr(CurTab + 1) + '/' + IStr(NTabs);
  W := Length(S) * ChW + 10;
  StatField(Hps, X - W, X, S);
  X := X - W - 4;
  S := L('Ligne ', 'Ln ', 'Zeile ', 'Riga ', 'L'#161'nea ') + IStr(Ln + 1) +
       L(', colonne ', ', Col ', ', Spalte ', ', colonna ', ', columna ') + IStr(Col + 1);
  StatField(Hps, 2, X, S);
End;

{ la zone a mettre a jour Ur touche-t-elle (Inter) ou couvre-t-elle
  (sinon) la bande Y1..Y2 de toute la largeur ? }
Function UrInter(Var Ur : Array Of LongInt; Y1, Y2 : LongInt) : Boolean;
Begin
  UrInter := (Ur[0] < Ur[2]) And (Ur[1] < Y2) And (Ur[3] > Y1);
End;

Function UrCovers(Var Ur : Array Of LongInt; Y1, Y2 : LongInt) : Boolean;
Begin
  UrCovers := (Ur[0] <= 0) And (Ur[2] >= CliW) And (Ur[1] <= Y1) And (Ur[3] >= Y2);
End;

Procedure Paint(H : LongInt);
Var Hps, R, P, E, Q, C, SA, SB, X, Cs, Ch, Y1, Y2, NR, HA, HB, RA, RB, CaretC, V1 : LongInt; Rc, Ur : Array[0..3] Of LongInt;
    S : String; InSel, NowSel, BRow : Boolean;
Begin
  Hps := WinBeginPaint(H, 0, LongInt(@Ur));
  Dummy := WinQueryWindowRect(H, LongInt(@Rc));
  SetGeom(Rc[2], Rc[3]);
  { seule la zone a mettre a jour est effacee et redessinee (dessin
    differentiel, voir Redraw) }
  If Ur[0] < 0 Then Ur[0] := 0;
  If Ur[1] < 0 Then Ur[1] := 0;
  If Ur[2] > Rc[2] Then Ur[2] := Rc[2];
  If Ur[3] > Rc[3] Then Ur[3] := Rc[3];
  NR := Rows + 1;
  If (Not PgOk) Or (CliW <> PgW) Or (CliH <> PgH) Or (TxtTop <> PgT) Or (StatH <> PgS) Or (Top <> PgTop) Or
     (Left <> PgLeft) Then
  Begin
    { geometrie nouvelle : rien de ce qui est a l'ecran n'est connu }
    For R := 0 To MaxSR - 1 Do RowOk[R] := False;
    StOk := False; TbOk := False;
    PgW := CliW; PgH := CliH; PgT := TxtTop; PgS := StatH; PgTop := Top; PgLeft := Left;
    PgOk := NR <= MaxSR;
  End;
  If Ur[0] < Ur[2] Then Dummy := WinFillRect(Hps, LongInt(@Ur), CLR_WHITE);
  SA := -1; SB := -1;
  If Sel >= 0 Then SelRange(SA, SB);
  Cs := Cols;
  P := Top;
  For R := 0 To NR - 1 Do
  Begin
    Y1 := TxtTop - (R + 1) * ChH; Y2 := TxtTop - R * ChH;
    If P > Len Then E := P Else E := LineEnd(P);
    If R < MaxSR Then
      If UrCovers(Ur, MaxL(0, Y1), Y2) Then
      Begin
        RowSig(TopLn + R, P, E, SA, SB, Cs, HA, HB);
        RowA[R] := HA; RowB[R] := HB; RowOk[R] := True;
      End
      Else If UrInter(Ur, Y1, Y2) Then RowOk[R] := False;
    If (P > Len) Or Not UrInter(Ur, Y1, Y2) Then
    Begin
      P := E + 1;
      Continue;
    End;
    { selection de cette ligne (normale ou bloc rectangulaire) }
    RowState(TopLn + R, P, E, SA, SB, RA, RB, CaretC, BRow);
    { morceaux de meme etat (selectionne ou non) }
    Q := P + Left; C := 0; S := ''; X := 2; InSel := (Q >= RA) And (Q < RB);
    While (Q < E) And (C < Cs + 1) Do
    Begin
      NowSel := (Q >= RA) And (Q < RB);
      If (NowSel <> InSel) Or (Length(S) >= 200) Then
      Begin
        If InSel Then TextAt(Hps, X, R, S, CLR_WHITE, CLR_DARKBLUE) Else TextAt(Hps, X, R, S, CLR_BLACK, CLR_WHITE);
        X := X + Length(S) * ChW; S := ''; InSel := NowSel;
      End;
      Ch := Buf^[Q];
      If Ch = 9 Then Ch := 32;
      If Ch < 32 Then Ch := 32;
      S := S + Chr(Ch);
      Inc(Q); Inc(C);
    End;
    If InSel Then TextAt(Hps, X, R, S, CLR_WHITE, CLR_DARKBLUE) Else TextAt(Hps, X, R, S, CLR_BLACK, CLR_WHITE);
    { fin de ligne selectionnee }
    If (Not BRow) And (E >= SA) And (E < SB) And (E - P - Left >= 0) And (E - P - Left <= Cs) Then
    Begin
      Rc[0] := 2 + (E - P - Left) * ChW; Rc[1] := TxtTop - (R + 1) * ChH; Rc[2] := Rc[0] + 4; Rc[3] := TxtTop - R * ChH;
      Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_DARKBLUE);
    End;
    { bloc rectangulaire au-dela de la fin de la ligne (espace virtuel) }
    If BRow And (RB > E) Then
    Begin
      V1 := MaxL(RA, E) - P - Left;
      If V1 < 0 Then V1 := 0;
      If (RB - P - Left > V1) And (V1 <= Cs) Then
      Begin
        Rc[0] := 2 + V1 * ChW; Rc[1] := TxtTop - (R + 1) * ChH;
        Rc[2] := 2 + MinL(RB - P - Left, Cs + 1) * ChW; Rc[3] := TxtTop - R * ChH;
        Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_DARKBLUE);
      End;
    End;
    { curseur }
    If CaretC >= 0 Then
    Begin
      C := CaretC - Left;
      If (C >= 0) And (C <= Cs) Then
      Begin
        Rc[0] := 2 + C * ChW - 1; Rc[1] := TxtTop - (R + 1) * ChH + 1; Rc[2] := Rc[0] + 2; Rc[3] := TxtTop - R * ChH - 1;
        Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_BLACK);
      End;
    End;
    P := E + 1;
  End;
  If (StatH > 0) And UrInter(Ur, 0, StatH) Then
  Begin
    PaintStatus(Hps);
    StOk := UrCovers(Ur, 0, StatH);
    If StOk Then PStat := StatusText;
  End;
  If UrInter(Ur, TxtTop, TxtTop + TabH) Then
  Begin
    PaintTabs(Hps);
    TbOk := UrCovers(Ur, TxtTop, TxtTop + TabH);
    If TbOk Then PTab := TabSig;
  End;
  Dummy := WinEndPaint(Hps);
End;

{ position du texte sous le point X, Y de la zone client }
Function Hit(X, Y : LongInt) : LongInt;
Var R, P, Col : LongInt;
Begin
  R := (TxtTop - 1 - Y) Div ChH;
  If R < 0 Then R := 0;
  P := Top;
  While (R > 0) And (LineEnd(P) < Len) Do
  Begin
    P := LineEnd(P) + 1;
    Dec(R);
  End;
  Col := (X - 2 + 4) Div ChW + Left;
  If Col < 0 Then Col := 0;
  Hit := MinL(P + Col, LineEnd(P));
End;

{ ligne du texte sous Y (bornee au texte) }
Function HitLine(Y : LongInt) : LongInt;
Var R : LongInt;
Begin
  R := (TxtTop - 1 - Y) Div ChH;
  If Y >= TxtTop Then R := 0;
  If R < 0 Then R := 0;
  HitLine := MaxL(0, MinL(TopLn + R, NLines - 1));
End;

{ colonne sous X (peut depasser la fin de la ligne : bloc rectangulaire) }
Function HitCol(X : LongInt) : LongInt;
Var Col : LongInt;
Begin
  Col := (X - 2 + 4) Div ChW + Left;
  If Col < 0 Then Col := 0;
  If Col > 1024 Then Col := 1024;
  HitCol := Col;
End;

{ onglet sous X (-1 : aucun) }
Function TabAt(X : LongInt) : LongInt;
Var K : LongInt;
Begin
  TabAt := -1;
  For K := TabFirst To TabLast Do
    If (X >= TabX1[K]) And (X <= TabX2[K]) Then
    Begin
      TabAt := K;
      Exit;
    End;
End;

Function InClose(K, X, Y : LongInt) : Boolean;
Begin
  InClose := (K >= 0) And (X >= CloseX[K] - 1) And (X <= CloseX[K] + 12) And (Y >= CloseY[K] - 1) And
             (Y <= CloseY[K] + 11);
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

{ sous-menus en cascade du menu Edition (repris par le menu contextuel
  de la zone d'edition) }
Procedure MSubIndent;
Var H : LongInt;
Begin
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, idIndM, L('~Indentation', '~Indent', '~Einzug', '~Rientro', '~Sangr'#161'a'));
  H := MenuOpen;
  MItem(MIS_TEXT, 0, idIndInc, L('~Augmenter l''indentation', '~Increase indent', 'Einzug ~vergr'#148#225'ern',
        '~Aumenta rientro', '~Aumentar sangr'#161'a') + Chr(9) + 'Tab');
  MItem(MIS_TEXT, 0, idIndDec, L('~Diminuer l''indentation', '~Decrease indent', 'Einzug ~verkleinern',
        '~Diminuisci rientro', '~Disminuir sangr'#161'a') + Chr(9) + 'Maj+Tab');
  MenuClose(H, 2);
End;

Procedure MSubCase;
Var H : LongInt;
Begin
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, idCaseM, L('~MAJUSCULE/minuscule', 'UPPER/lower ~case', '~GROSS/klein',
        '~MAIUSCOLE/minuscole', '~MAY'#233'SCULAS/min'#163'sculas'));
  H := MenuOpen;
  MItem(MIS_TEXT, 0, idUpper, L('~MAJUSCULES', '~UPPERCASE', '~GROSSBUCHSTABEN', '~MAIUSCOLE', '~MAY'#233'SCULAS') +
        Chr(9) + 'Ctrl+Maj+U');
  MItem(MIS_TEXT, 0, idLower, L('m~inuscules', '~lowercase', '~kleinbuchstaben', 'm~inuscole', 'm~in'#163'sculas') +
        Chr(9) + 'Ctrl+U');
  MItem(MIS_TEXT, 0, idTitle, L('~Premi'#138're Lettre En Majuscule', '~Proper Case', '~Erster Buchstabe Gross',
        '~Prima Lettera Maiuscola', '~Primera Letra En May'#163'scula'));
  MItem(MIS_TEXT, 0, idSentence, L('Premi'#138're lettre de la ~phrase', '~Sentence case', '~Satzanfang gross',
        'Prima lettera della ~frase', 'Primera letra de la ~frase'));
  MItem(MIS_TEXT, 0, idInvCase, L('In~verser la casse', 'In~vert case', 'Gross/klein ~umkehren',
        '~Inverti maiuscole', '~Invertir may'#163'sculas'));
  MItem(MIS_TEXT, 0, idRndCase, L('Casse ~al'#130'atoire', '~Random case', '~Zuf'#132'llig gross/klein',
        'Maiuscole ~casuali', 'May'#163'sculas ~aleatorias'));
  MenuClose(H, 6);
End;

Procedure MSubLine;
Var H, H2 : LongInt;
Begin
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, idLineM, L('~Ligne', '~Line operations', '~Zeilen', '~Righe', '~L'#161'neas'));
  H := MenuOpen;
  MItem(MIS_TEXT, 0, idDupLine, L('~Dupliquer la ligne actuelle', '~Duplicate current line', 'Zeile ~duplizieren',
        '~Duplica riga corrente', '~Duplicar l'#161'nea actual') + Chr(9) + 'Ctrl+D');
  MItem(MIS_TEXT, 0, idDelDup, L('~Supprimer les lignes en double', 'Remove duplicate ~lines', 'Doppelte Zeilen ~entfernen',
        '~Rimuovi righe duplicate', '~Quitar l'#161'neas duplicadas'));
  MItem(MIS_TEXT, 0, idDelDupC, L('Supprimer les doubles ~cons'#130'cutifs', 'Remove ~consecutive duplicates',
        'Aufeinanderfolgende ~Doppelte entfernen', 'Rimuovi duplicati ~consecutivi', 'Quitar duplicados ~consecutivos'));
  MItem(MIS_TEXT, 0, idSplit, L('S'#130'~parer en plusieurs lignes', 'S~plit lines', 'Zeilen ~teilen', 'Di~vidi righe',
        'Di~vidir l'#161'neas'));
  MItem(MIS_TEXT, 0, idJoin, L('~Joindre plusieurs lignes', '~Join lines', 'Zeilen ~verbinden', '~Unisci righe',
        '~Unir l'#161'neas') + Chr(9) + 'Ctrl+J');
  MItem(MIS_TEXT, 0, idMoveUp, L('D'#130'placer vers le ~haut', 'Move line ~up', 'Nach ~oben verschieben',
        'Sposta in ~alto', 'Mover ~arriba') + Chr(9) + 'Ctrl+Maj+Haut');
  MItem(MIS_TEXT, 0, idMoveDn, L('D'#130'placer vers le ~bas', 'Move line do~wn', 'Nach ~unten verschieben',
        'Sposta in ~basso', 'Mover a~bajo') + Chr(9) + 'Ctrl+Maj+Bas');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, idDelEmpty, L('~Enlever les lignes vides', 'Remove ~empty lines', '~Leere Zeilen entfernen',
        'Rimuovi righe ~vuote', 'Quitar l'#161'neas ~vac'#161'as'));
  MItem(MIS_TEXT, 0, idDelBlank, L('Enlever les lignes vides (~avec blancs)', 'Remove empty lines (with ~blanks)',
        'Leere Zeilen (mit ~Leerzeichen)', 'Rimuovi righe vuote (con ~spazi)', 'Quitar l'#161'neas vac'#161'as (con ~blancos)'));
  MItem(MIS_TEXT, 0, idInsAbove, L('~Ins'#130'rer une ligne vide avant', '~Insert blank line above',
        'Leerzeile dar'#129'ber ~einf'#129'gen', '~Inserisci riga vuota sopra', '~Insertar l'#161'nea vac'#161'a encima'));
  MItem(MIS_TEXT, 0, idInsBelow, L('Ins'#130'rer une ligne vide ap~r'#138's', 'Insert blank line belo~w',
        'Leerzeile da~runter einf'#129'gen', 'Inserisci riga vuota so~tto', 'Insertar l'#161'nea vac'#161'a de~bajo'));
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, idReverse, L('In~verser l''ordre des lignes', '~Reverse line order', 'Reihenfolge ~umkehren',
        'Inverti ~ordine righe', 'Invertir ~orden'));
  MItem(MIS_TEXT, 0, idShuffle, L('Trier a~l'#130'atoirement', '~Randomize line order', '~Zuf'#132'llig sortieren',
        'Ordina a ~caso', 'Ordenar al ~azar'));
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, idSortM, L('~Trier les lignes', 'S~ort lines', 'Zeilen ~sortieren',
        'Or~dina righe', 'Or~denar l'#161'neas'));
  H2 := MenuOpen;
  MItem(MIS_TEXT, 0, idSort0, L('~Lexicographique croissant', '~Lexicographic ascending', '~Lexikografisch aufsteigend',
        '~Lessicografico crescente', '~Lexicogr'#160'fico ascendente'));
  MItem(MIS_TEXT, 0, idSort0 + 1, L('Lexicographique sans ~casse croissant', 'Lexicographic, ignore ~case, ascending',
        'Lexikografisch ohne ~Gross/klein auf.', 'Lessicografico senza ~maiuscole cresc.',
        'Lexicogr'#160'fico sin ~may'#163'sculas asc.'));
  MItem(MIS_TEXT, 0, idSort0 + 2, L('Ordre d''~entier croissant', '~Integer ascending', '~Ganzzahl aufsteigend',
        '~Intero crescente', '~Entero ascendente'));
  MItem(MIS_TEXT, 0, idSort0 + 3, L('~D'#130'cimal (virgule) croissant', '~Decimal (comma) ascending',
        '~Dezimal (Komma) aufsteigend', '~Decimale (virgola) crescente', '~Decimal (coma) ascendente'));
  MItem(MIS_TEXT, 0, idSort0 + 4, L('D'#130'cimal (~point) croissant', 'Decimal (~dot) ascending',
        'Dezimal (~Punkt) aufsteigend', 'Decimale (~punto) crescente', 'Decimal (~punto) ascendente'));
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, idSort0 + 5, L('Le~xicographique d'#130'croissant', 'Le~xicographic descending',
        'Le~xikografisch absteigend', 'Le~ssicografico decrescente', 'Le~xicogr'#160'fico descendente'));
  MItem(MIS_TEXT, 0, idSort0 + 6, L('Lexicographique sans casse d'#130'croissa~nt', 'Lexicographic, ignore case, desce~nding',
        'Lexikografisch ohne Gross/klein ab~st.', 'Lessicografico senza maiuscole decresce~nte',
        'Lexicogr'#160'fico sin may'#163'sculas desce~nd.'));
  MItem(MIS_TEXT, 0, idSort0 + 7, L('Ordre d''en~tier d'#130'croissant', 'In~teger descending', 'Gan~zzahl absteigend',
        'In~tero decrescente', 'En~tero descendente'));
  MItem(MIS_TEXT, 0, idSort0 + 8, L('D'#130'cimal (vi~rgule) d'#130'croissant', 'Decimal (co~mma) descending',
        'Dezimal (Ko~mma) absteigend', 'Decimale (vi~rgola) decrescente', 'Decimal (co~ma) descendente'));
  MItem(MIS_TEXT, 0, idSort0 + 9, L('D'#130'cimal (p~oint) d'#130'croissant', 'Decimal (d~ot) descending',
        'Dezimal (P~unkt) absteigend', 'Decimale (p~unto) decrescente', 'Decimal (p~unto) descendente'));
  MenuClose(H2, 11);
  MenuClose(H, 16);
End;

Procedure MSubCom;
Var H : LongInt;
Begin
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, idComM, L('Comme~ntaire', 'Comme~nt', '~Kommentar', 'Comme~nto', 'Comenta~rio'));
  H := MenuOpen;
  MItem(MIS_TEXT, 0, idComTog, L('~Commenter/D'#130'commenter', '~Toggle comment', 'Kommentar ~umschalten',
        '~Commenta/Decommenta', '~Comentar/Descomentar') + Chr(9) + 'Ctrl+Q');
  MItem(MIS_TEXT, 0, idComAdd, L('Commenter les ~lignes', 'Comment ~lines', 'Zeilen ~auskommentieren',
        'Commenta ~righe', 'Comentar ~l'#161'neas'));
  MItem(MIS_TEXT, 0, idComDel, L('~D'#130'commenter les lignes', '~Uncomment lines', 'Kommentar ~entfernen',
        '~Decommenta righe', '~Descomentar l'#161'neas'));
  MenuClose(H, 3);
End;

Procedure MSubBlank;
Var H : LongInt;
Begin
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, idBlankM, L('Traitement des ~espacements', '~Blank operations', '~Leerraum',
        'Gestione ~spazi', 'Tratamiento de ~espacios'));
  H := MenuOpen;
  MItem(MIS_TEXT, 0, idTrimR, L('Supprimer les blancs en ~fin de ligne', 'Trim ~trailing space', 'Leerzeichen am ~Ende entfernen',
        'Rimuovi spazi a ~fine riga', 'Quitar blancos al ~final'));
  MItem(MIS_TEXT, 0, idTrimL, L('Supprimer les blancs en ~d'#130'but de ligne', 'Trim ~leading space',
        'Leerzeichen am ~Anfang entfernen', 'Rimuovi spazi a ~inizio riga', 'Quitar blancos al ~principio'));
  MItem(MIS_TEXT, 0, idTrimB, L('Supprimer les blancs au d'#130'but ~et '#133' la fin', 'Trim leading ~and trailing',
        'Leerzeichen ~vorn und hinten entfernen', 'Rimuovi spazi ~iniziali e finali', 'Quitar blancos ~al principio y final'));
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, idTab2Sp, L('Tabulations en e~spaces', 'TAB to ~space', '~Tabulatoren in Leerzeichen',
        'Tabulazioni in ~spazi', 'Tabulaciones a e~spacios'));
  MItem(MIS_TEXT, 0, idSp2TabL, L('Espaces en tabulations (d'#130'~but)', 'Space to TAB (le~ading)',
        'Leerzeichen in Tabs (A~nfang)', 'Spazi in tabulazioni (i~nizio)', 'Espacios a tabulaciones (i~nicio)'));
  MItem(MIS_TEXT, 0, idSp2TabA, L('Espaces en tabulations (~tout)', 'Space to TAB (a~ll)', 'Leerzeichen in Tabs (~alle)',
        'Spazi in tabulazioni (~tutto)', 'Espacios a tabulaciones (~todo)'));
  MenuClose(H, 7);
End;

Procedure BuildMenu;
Var H0, H1, H2, H3 : LongInt;
Begin
  MenuLen := 0;
  H0 := MenuOpen;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, idFile, L('~Fichier', '~File', '~Datei', '~File', '~Archivo'));
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, idNewTab, L('~Nouvel onglet', '~New tab', '~Neuer Tab', '~Nuova scheda', '~Nueva pesta'#164'a') +
        Chr(9) + 'Ctrl+T');
  MItem(MIS_TEXT, 0, idNewWin, L('Nou~velle fen'#136'tre', 'New ~window', 'Neues ~Fenster', 'Nuova ~finestra',
        'Nueva ~ventana') + Chr(9) + 'Ctrl+Maj+N');
  MItem(MIS_TEXT, 0, idOpen, L('~Ouvrir...', '~Open...', #148'~ffnen...', '~Apri...', '~Abrir...') + Chr(9) + 'Ctrl+O');
  MItem(MIS_TEXT, 0, idSave, L('~Enregistrer', '~Save', '~Speichern', '~Salva', '~Guardar') + Chr(9) + 'Ctrl+S');
  MItem(MIS_TEXT, 0, idSaveAs, L('Enregistrer ~sous...', 'Save ~As...', 'Speichern ~unter...', 'Salva ~con nome...',
        'Guardar ~como...'));
  MItem(MIS_TEXT, 0, idSaveAll, L('Enregistrer tou~t', 'Save a~ll', 'A~lle speichern', 'Salva ~tutto', 'Guardar ~todo') +
        Chr(9) + 'Ctrl+Maj+S');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, idEncM, L('En~codage', 'Enco~ding', '~Kodierung', 'C~odifica', 'C~odificaci'#162'n'));
  H2 := MenuOpen;
  MItem(MIS_TEXT, 0, idEnc0, L('~Page de codes 850', 'Code ~page 850', '~Codepage 850', 'Tabella codici ~850',
        '~P'#160'gina de c'#162'digos 850'));
  MItem(MIS_TEXT, 0, idEnc3, L('Page de codes ~437', 'Code page ~437', 'Codepage ~437', 'Tabella codici ~437',
        'P'#160'gina de c'#162'digos ~437'));
  MItem(MIS_TEXT, 0, idEnc0 + 1, '~UTF-8');
  MItem(MIS_TEXT, 0, idEnc0 + 2, L('UTF-8 avec ~BOM', 'UTF-8 with ~BOM', 'UTF-8 mit ~BOM', 'UTF-8 con ~BOM',
        'UTF-8 con ~BOM'));
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, idRelM, L('~Relire avec', '~Reopen with', '~Neu laden mit', '~Riapri con',
        '~Reabrir con'));
  H3 := MenuOpen;
  MItem(MIS_TEXT, 0, idRel0, L('~Page de codes 850', 'Code ~page 850', '~Codepage 850', 'Tabella codici ~850',
        '~P'#160'gina de c'#162'digos 850'));
  MItem(MIS_TEXT, 0, idRel0 + ENC_437, L('Page de codes ~437', 'Code page ~437', 'Codepage ~437', 'Tabella codici ~437',
        'P'#160'gina de c'#162'digos ~437'));
  MItem(MIS_TEXT, 0, idRel0 + ENC_UTF8, '~UTF-8');
  MenuClose(H3, 3);
  MenuClose(H2, 6);
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, idEolM, L('Fin de ~ligne', '~Line endings', '~Zeilenende', 'Fine ~riga',
        'Fin de ~l'#161'nea'));
  H2 := MenuOpen;
  MItem(MIS_TEXT, 0, idEol0, '~CR LF (OS/2, Windows)');
  MItem(MIS_TEXT, 0, idEol0 + 1, '~LF (Unix, Linux)');
  MItem(MIS_TEXT, 0, idEol0 + 2, 'C~R (Macintosh)');
  MenuClose(H2, 3);
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, idCloseTab, L('~Fermer l''onglet', '~Close tab', 'Tab s~chlie'#225'en', 'C~hiudi scheda',
        'Ce~rrar pesta'#164'a') + Chr(9) + 'Ctrl+W');
  MItem(MIS_TEXT, 0, idExit, L('~Quitter', 'E~xit', '~Beenden', '~Esci', '~Salir'));
  MenuClose(H1, 12);
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, idEdit, L('~Edition', '~Edit', '~Bearbeiten', '~Modifica', '~Edici'#162'n'));
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, idUndo, L('~Annuler', '~Undo', '~R'#129'ckg'#132'ngig', '~Annulla', '~Deshacer') + Chr(9) + 'Ctrl+Z');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, idCut, L('Co~uper', 'Cu~t', '~Ausschneiden', '~Taglia', 'Cor~tar') + Chr(9) + 'Ctrl+X');
  MItem(MIS_TEXT, 0, idCopy, L('~Copier', '~Copy', '~Kopieren', '~Copia', '~Copiar') + Chr(9) + 'Ctrl+C');
  MItem(MIS_TEXT, 0, idPaste, L('C~oller', '~Paste', '~Einf'#129'gen', '~Incolla', '~Pegar') + Chr(9) + 'Ctrl+V');
  MItem(MIS_TEXT, 0, idDel, L('~Supprimer', 'De~lete', '~L'#148'schen', '~Elimina', '~Eliminar') + Chr(9) + 'Suppr');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, idSelAll, L('S'#130'lectionner ~tout', 'Select ~All', 'Alles ~markieren', 'Seleziona ~tutto',
        'Seleccionar ~todo') + Chr(9) + 'Ctrl+A');
  MItem(MIS_TEXT, 0, idTime, L('~Heure/Date', 'Time/~Date', '~Uhrzeit/Datum', 'Ora/~Data', '~Hora y fecha') + Chr(9) + 'F5');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MSubIndent;
  MSubCase;
  MSubLine;
  MSubCom;
  MSubBlank;
  MenuClose(H1, 15);
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, idSearch, L('~Recherche', '~Search', '~Suchen', '~Cerca', '~Buscar'));
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, idFind, L('~Rechercher...', '~Find...', '~Suchen...', '~Trova...', '~Buscar...') + Chr(9) + 'Ctrl+F');
  MItem(MIS_TEXT, 0, idFindNext, L('~Suivant', 'Find ~Next', '~Weitersuchen', 'Tr~ova successivo', 'Buscar ~siguiente') +
        Chr(9) + 'F3');
  MenuClose(H1, 2);
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, idView, L('~Affichage', '~View', '~Ansicht', '~Visualizza', '~Ver'));
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, idOptTabs, L('Ouvrir les fichiers dans des ~onglets', 'Open files in ~tabs',
        'Dateien in ~Tabs '#148'ffnen', 'Apri i file in ~schede', 'Abrir archivos en ~pesta'#164'as'));
  MItem(MIS_TEXT, 0, idOptWin, L('Ouvrir les fichiers dans une nouvelle ~fen'#136'tre', 'Open files in a new ~window',
        'Dateien in neuem ~Fenster '#148'ffnen', 'Apri i file in una nuova ~finestra',
        'Abrir archivos en una ~ventana nueva'));
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, idOptSess, L('~Rouvrir les onglets de la session pr'#130'c'#130'dente',
        '~Reopen tabs from the previous session', 'Tabs der letzten Sitzung ~wiederherstellen',
        '~Riapri le schede della sessione precedente', '~Reabrir las pesta'#164'as de la sesi'#162'n anterior'));
  MItem(MIS_TEXT, 0, idOptStat, L('~Barre d'''#130'tat', '~Status bar', '~Statusleiste', '~Barra di stato',
        '~Barra de estado'));
  MenuClose(H1, 5);
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, idWindow, L('Fe~n'#136'tre', '~Window', '~Fenster', 'Fi~nestra', 'Ve~ntana'));
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, idNextTab, L('Onglet ~suivant', 'Ne~xt tab', '~N'#132'chster Tab', 'Scheda ~successiva',
        'Pesta'#164'a ~siguiente') + Chr(9) + 'Ctrl+Tab');
  MItem(MIS_TEXT, 0, idPrevTab, L('Onglet ~pr'#130'c'#130'dent', '~Previous tab', '~Vorheriger Tab',
        'Scheda ~precedente', 'Pesta'#164'a ~anterior') + Chr(9) + 'Ctrl+Maj+Tab');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MenuClose(H1, 3);
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, idHelpM, L('A~ide', '~Help', '~Hilfe', '~Guida', '~Ayuda'));
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, idAbout, L('~A propos du Bloc-notes...', '~About Notepad...', #154'ber ~Editor...',
        '~Informazioni su Blocco note...', '~Acerca del Bloc de notas...'));
  MenuClose(H1, 1);
  MenuClose(H0, 6);
  MenuHw := WinCreateMenu(Frame, LongInt(@MenuT));
End;

Procedure MenuGray(Id : LongInt; Off : Boolean);
Var V : LongInt;
Begin
  If Off Then V := MIA_DISABLED Else V := 0;
  Dummy := WinSendMsg(MenuHw, MM_SETITEMATTR, Id Or $10000, MIA_DISABLED Or (V Shl 16));
End;

Procedure MenuCheck(Id : LongInt; On : Boolean);
Var V : LongInt;
Begin
  If On Then V := MIA_CHECKED Else V := 0;
  Dummy := WinSendMsg(MenuHw, MM_SETITEMATTR, Id Or $10000, MIA_CHECKED Or (V Shl 16));
End;

Function Dis(Off : Boolean) : LongInt;
Begin
  If Off Then Dis := MIA_DISABLED Else Dis := 0;
End;

{ menu contextuel d'un onglet (K = -1 : vide de la barre) ; X, Y dans
  la zone client }
Procedure TabPopup(K, X, Y : LongInt);
Var H0, N : LongInt; P : Array[0..1] Of LongInt;
Begin
  CtxTab := K;
  MenuLen := 0;
  H0 := MenuOpen;
  N := 1;
  If K >= 0 Then
  Begin
    MItem(MIS_TEXT, 0, idCtxClose, L('~Fermer', '~Close', '~Schlie'#225'en', '~Chiudi', '~Cerrar') + Chr(9) + 'Ctrl+W');
    MItem(MIS_TEXT, Dis(NTabs <= 1), idCtxOthers, L('Fermer les ~autres', 'Close ~others', '~Andere schlie'#225'en',
          'Chiudi le ~altre', 'Cerrar las ~dem'#160's'));
    MItem(MIS_TEXT, Dis(K >= NTabs - 1), idCtxRight, L('Fermer les onglets '#133' ~droite', 'Close tabs to the ~right',
          'Tabs ~rechts schlie'#225'en', 'Chiudi le schede a ~destra', 'Cerrar pesta'#164'as a la ~derecha'));
    MItem(MIS_SEPARATOR, 0, 0, '');
    MItem(MIS_TEXT, 0, idCtxSave, L('~Enregistrer', '~Save', '~Speichern', '~Salva', '~Guardar'));
    MItem(MIS_TEXT, Dis(TPath(K) = ''), idCtxPath, L('Copier le ~chemin', 'Copy ~path', '~Pfad kopieren',
          'Copia ~percorso', 'Copiar ~ruta'));
    MItem(MIS_SEPARATOR, 0, 0, '');
    N := 8;
  End;
  MItem(MIS_TEXT, 0, idNewTab, L('~Nouvel onglet', '~New tab', '~Neuer Tab', '~Nuova scheda', '~Nueva pesta'#164'a') +
        Chr(9) + 'Ctrl+T');
  MenuClose(H0, N);
  If PopH <> 0 Then Dummy := WinDestroyWindow(PopH);
  PopH := WinCreateMenu(HWND_DESKTOP, LongInt(@MenuT));
  P[0] := X; P[1] := Y;
  Dummy := WinMapWindowPoints(Client, HWND_DESKTOP, LongInt(@P), 1);
  If PopH <> 0 Then Dummy := WinPopupMenu(HWND_DESKTOP, Client, PopH, P[0], P[1], 0, 0);
End;

{ menu contextuel de la zone d'edition (bouton 2) : sans selection sous
  le pointeur, le curseur va d'abord au point du clic }
Procedure EditPopup(X, Y : LongInt);
Var H0, A, B, N : LongInt; P : Array[0..1] Of LongInt;
Begin
  N := Hit(X, Y);
  If HasSel Then
  Begin
    SelRange(A, B);
    If (N < A) Or (N > B) Then Begin Sel := -1; Cur := N; End;
  End
  Else
  Begin
    Sel := -1; Cur := N;
  End;
  Group := False;
  ShowCaret; UpdateBars; Redraw;
  MenuLen := 0;
  H0 := MenuOpen;
  MItem(MIS_TEXT, Dis(Not UndoOk), idUndo, L('~Annuler', '~Undo', '~R'#129'ckg'#132'ngig', '~Annulla', '~Deshacer') +
        Chr(9) + 'Ctrl+Z');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, Dis(Not HasSel), idCut, L('Co~uper', 'Cu~t', '~Ausschneiden', '~Taglia', 'Cor~tar') + Chr(9) + 'Ctrl+X');
  MItem(MIS_TEXT, Dis(Not HasSel), idCopy, L('~Copier', '~Copy', '~Kopieren', '~Copia', '~Copiar') + Chr(9) + 'Ctrl+C');
  MItem(MIS_TEXT, 0, idPaste, L('C~oller', '~Paste', '~Einf'#129'gen', '~Incolla', '~Pegar') + Chr(9) + 'Ctrl+V');
  MItem(MIS_TEXT, Dis(Not HasSel And (Cur >= Len)), idDel, L('~Supprimer', 'De~lete', '~L'#148'schen', '~Elimina',
        '~Eliminar') + Chr(9) + 'Suppr');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, idSelAll, L('S'#130'lectionner ~tout', 'Select ~All', 'Alles ~markieren', 'Seleziona ~tutto',
        'Seleccionar ~todo') + Chr(9) + 'Ctrl+A');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MSubCase;
  MSubLine;
  MSubIndent;
  MenuClose(H0, 12);
  If PopH <> 0 Then Dummy := WinDestroyWindow(PopH);
  PopH := WinCreateMenu(HWND_DESKTOP, LongInt(@MenuT));
  P[0] := X; P[1] := Y;
  Dummy := WinMapWindowPoints(Client, HWND_DESKTOP, LongInt(@P), 1);
  If PopH <> 0 Then Dummy := WinPopupMenu(HWND_DESKTOP, Client, PopH, P[0], P[1], 0, 0);
End;

{ ------------------------------------------------------ commandes }

Procedure Command(Id : LongInt);
Var S : String; K : LongInt;
Begin
  { bloc rectangulaire : Couper, Copier, Coller, Supprimer s'appliquent
    au bloc ; toute autre commande quitte le mode bloc }
  If BlkOn Then
    Case Id Of
      idCopy : Begin BlkCopy; Changed; Exit; End;
      idCut : Begin BlkCopy; BlkEdit(0, 0); Changed; Exit; End;
      idDel : Begin BlkEdit(3, 0); Changed; Exit; End;
      idPaste : Begin BlkPaste; Changed; Exit; End;
    Else
      BlkEnd;
    End
  Else If Id = idPaste Then
  Begin
    { un bloc copie se colle en colonne }
    BlkPaste;
    Changed;
    Exit;
  End;
  Case Id Of
    idNew, idNewTab : Dummy := Ord(NewTab(True));
    idNewWin : NewWindow;
    idOpen :
      Begin
        If NotePath = '' Then S := CurDir + '*.TXT' Else S := DirOf(NotePath) + '*.TXT';
        If FileDialog(False, S) Then Dummy := Ord(OpenPath(S));
      End;
    idSave : SaveCur;
    idSaveAs : SaveAs;
    idSaveAll : SaveAll;
    idCloseTab : Dummy := Ord(CloseTab(CurTab));
    idExit : If QueryQuit Then Dummy := WinPostMsg(Client, WM_QUIT, 0, 0);
    idUndo : Undo;
    idCut : If Sel >= 0 Then Begin CopySel; Group := False; Snap; Dummy := DelSel; End;
    idCopy : CopySel;
    idPaste : Paste;
    idDel : Begin Group := False; Snap; If Not DelSel And (Cur < Len) Then
              Begin Move(Buf^[Cur + 1], Buf^[Cur], Len - Cur - 1); Dec(Len); Dirty := True; End; End;
    idSelAll : Begin Sel := 0; Cur := Len; End;
    idTime : TimeDate;
    idFind : FindDialog;
    idFindNext : If FindStr = '' Then FindDialog Else FindNext(False);
    idAbout : About;
    idRel0, idRel0 + ENC_UTF8, idRel0 + ENC_437 :
      { relire le fichier en imposant l'encodage (le texte en memoire
        est remplace) }
      If NotePath <> '' Then
        If Not Dirty Or (MsgBox(L('Les modifications seront perdues. Relire le fichier ?',
                                  'Changes will be lost. Reopen the file?', 'Die '#142'nderungen gehen verloren. Neu laden?',
                                  'Le modifiche andranno perse. Riaprire il file?',
                                  'Se perder'#160'n los cambios. '#168'Reabrir el archivo?'),
                                MB_YESNOCANCEL Or MB_ICONQUESTION) = MBID_YES) Then
        Begin
          K := Cur;
          ForceEnc := Id - idRel0;
          Dummy := Ord(LoadFile(NotePath));
          ForceEnc := -1;
          Cur := MinL(K, Len);
        End;
    idEnc0, idEnc1, idEnc2, idEnc3 :
      If Tabs[CurTab].Enc <> Id - idEnc0 Then
      Begin
        Tabs[CurTab].Enc := Id - idEnc0;
        Dirty := True;
      End;
    idEol0, idEol1, idEol2 :
      If Tabs[CurTab].Eol <> Id - idEol0 Then
      Begin
        Tabs[CurTab].Eol := Id - idEol0;
        Dirty := True;
      End;
    idOptTabs : Begin OptTabs := True; SaveOpts; End;
    idOptWin : Begin OptTabs := False; SaveOpts; End;
    idOptSess :
      Begin
        OptSession := Not OptSession;
        SaveOpts;
        If Not OptSession Then CfgPut('Count', '0');
      End;
    idOptStat :
      Begin
        OptStatus := Not OptStatus;
        SaveOpts;
        SetGeom(CliW, TxtTop + TabH);
      End;
    idNextTab : If NTabs > 1 Then SwitchTo((CurTab + 1) Mod NTabs);
    idPrevTab : If NTabs > 1 Then SwitchTo((CurTab + NTabs - 1) Mod NTabs);
    idCtxClose : Dummy := Ord(CloseTab(CtxTab));
    idCtxOthers : If (CtxTab >= 0) And (CtxTab < NTabs) Then CloseOthers(CtxTab);
    idCtxRight : If (CtxTab >= 0) And (CtxTab < NTabs) Then CloseRight(CtxTab);
    idCtxSave :
      If (CtxTab >= 0) And (CtxTab < NTabs) Then
      Begin
        SwitchTo(CtxTab);
        If CurTab = CtxTab Then SaveCur;
      End;
    idCtxPath :
      If (CtxTab >= 0) And (CtxTab < NTabs) And (TPath(CtxTab) <> '') Then
      Begin
        S := TPath(CtxTab);
        PutZ(LongInt(@FindBuf), S);
        ClipPut(LongInt(@FindBuf), Length(S));
      End;
  Else
    If EditTool(Id) Then
    Else If (Id >= idWin0) And (Id < idWin0 + MaxTabs) Then
    Begin
      K := Id - idWin0;
      If K < NTabs Then SwitchTo(K);
    End;
  End;
  Changed;
End;

{ ---------------------------------------------------------- clavier }

Procedure DoKey(Fl, Ch, Vk, Sc : LongInt);
Var LS, LE, Col, Old, N : LongInt; Sh, Ctrl : Boolean; C : Char;
Begin
  Sh := (Fl And KC_SHIFT) <> 0;
  Ctrl := (Fl And KC_CTRL) <> 0;
  { onglets : Ctrl+Tab, Ctrl+Maj+Tab (le clavier donne le code etendu 94h,
    sans touche virtuelle : PMWIN ne le traduit pas en VK_TAB),
    Ctrl+PgDn, Ctrl+PgUp, Ctrl+F4 }
  If Ctrl And ((Sc = $94) Or (Sc = $0F)) Then
  Begin
    If Sh Then Command(idPrevTab) Else Command(idNextTab);
    Exit;
  End;
  { Ctrl+1 a Ctrl+8 : tel onglet ; Ctrl+9 : le dernier (touches de la
    rangee des chiffres, par leur code de balayage : sur un clavier
    AZERTY les chiffres sont en majuscule). Le noyau ne remet pour
    l'instant que Ctrl+2 a PM (les autres Ctrl+chiffre n'ont pas de code
    au BIOS) : Alt+1 a Alt+9 font la meme chose (ClientProc). }
  If Ctrl And (Sc >= $02) And (Sc <= $0A) Then
  Begin
    If Sc = $0A Then SwitchTo(NTabs - 1)
    Else If Sc - 2 < NTabs Then SwitchTo(Sc - 2);
    Exit;
  End;
  If Ctrl And ((Fl And KC_VIRTUALKEY) <> 0) Then
  Begin
    If (Vk = VK_TAB) And Not Sh Then Begin Command(idNextTab); Exit; End;
    If (Vk = VK_BACKTAB) Or ((Vk = VK_TAB) And Sh) Then Begin Command(idPrevTab); Exit; End;
    If Vk = VK_PAGEDOWN Then Begin Command(idNextTab); Exit; End;
    If Vk = VK_PAGEUP Then Begin Command(idPrevTab); Exit; End;
    If Vk = VK_F4 Then Begin Command(idCloseTab); Exit; End;
    { Ctrl+Maj+Haut / Bas : deplacer la ligne }
    If Sh And (Vk = VK_UP) Then Begin Command(idMoveUp); Exit; End;
    If Sh And (Vk = VK_DOWN) Then Begin Command(idMoveDn); Exit; End;
  End;
  If Ctrl And ((Fl And KC_CHAR) <> 0) Or Ctrl And (Ch > 0) And ((Fl And KC_VIRTUALKEY) = 0) Then
  Begin
    If (Ch >= 1) And (Ch <= 26) Then Ch := Ch + 64;
    C := UpCase(Chr(Ch));
    Case C Of
      'A' : Command(idSelAll);
      'C' : Command(idCopy);
      'X' : Command(idCut);
      'V' : Command(idPaste);
      'Z' : Command(idUndo);
      'N' : If Sh Then Command(idNewWin) Else Command(idNewTab);
      'T' : Command(idNewTab);
      'W' : Command(idCloseTab);
      'O' : Command(idOpen);
      'S' : If Sh Then Command(idSaveAll) Else Command(idSave);
      'F' : Command(idFind);
      'D' : Command(idDupLine);
      'J' : Command(idJoin);
      'U' : If Sh Then Command(idUpper) Else Command(idLower);
      'Q' : Command(idComTog);
    End;
    Exit;
  End;
  If (Fl And KC_VIRTUALKEY) <> 0 Then
  Begin
    { touches CUA d'OS/2 : Maj+Inser coller, Ctrl+Inser copier, Maj+Suppr
      couper }
    If (Vk = VK_INSERT) And Sh And Not Ctrl Then Begin Command(idPaste); Exit; End;
    If (Vk = VK_INSERT) And Ctrl And Not Sh Then Begin Command(idCopy); Exit; End;
    If (Vk = VK_DELETE) And Sh And Not Ctrl Then Begin Command(idCut); Exit; End;
    If Vk = VK_F3 Then Begin Command(idFindNext); Exit; End;
    If Vk = VK_F5 Then Begin Command(idTime); Exit; End;
    { Tab sur une selection de plusieurs lignes : indenter ; Maj+Tab :
      desindenter }
    If (Vk = VK_BACKTAB) Or ((Vk = VK_TAB) And Sh) Then Begin Command(idIndDec); Exit; End;
    If (Vk = VK_TAB) And HasSel And (LineStart(Sel) <> LineStart(Cur)) And Not BlkOn Then Begin Command(idIndInc); Exit; End;
    { Echap quitte le mode bloc }
    If (Vk = VK_ESC) And BlkOn Then
    Begin
      BlkEnd;
      ShowCaret; UpdateBars; Redraw;
      Exit;
    End;
    Old := Cur;
    Case Vk Of
      VK_LEFT, VK_RIGHT, VK_HOME, VK_END, VK_UP, VK_DOWN, VK_PAGEUP, VK_PAGEDOWN :
      Begin
        Case Vk Of
          VK_LEFT : If Cur > 0 Then Dec(Cur);
          VK_RIGHT : If Cur < Len Then Inc(Cur);
          VK_HOME : If Ctrl Then Cur := 0 Else Cur := LineStart(Cur);
          VK_END : If Ctrl Then Cur := Len Else Cur := LineEnd(Cur);
          VK_UP, VK_PAGEUP :
            For N := 1 To MaxL(1, (Ord(Vk = VK_PAGEUP) * (Rows - 1))) Do
            Begin
              LS := LineStart(Cur); Col := Cur - LS;
              If LS > 0 Then
              Begin
                LS := LineStart(LS - 1); LE := LineEnd(LS);
                Cur := MinL(LS + Col, LE);
              End;
            End;
        Else
          For N := 1 To MaxL(1, (Ord(Vk = VK_PAGEDOWN) * (Rows - 1))) Do
          Begin
            LS := LineStart(Cur); Col := Cur - LS;
            LE := LineEnd(Cur);
            If LE < Len Then
            Begin
              LS := LE + 1; LE := LineEnd(LS);
              Cur := MinL(LS + Col, LE);
            End;
          End;
        End;
        { fleche sans Alt : fin du mode bloc }
        BlkEnd;
        If Sh Then
        Begin
          If Sel < 0 Then Sel := Old;
        End
        Else Sel := -1;
        Group := False;
        ShowCaret; UpdateBars; Redraw;
        Exit;
      End;
      VK_DELETE :
      Begin
        Command(idDel);
        Exit;
      End;
      VK_BACKSPACE :
      Begin
        If BlkOn Then
        Begin
          BlkEdit(2, 0);
          Changed;
          Exit;
        End;
        Snap; Group := True;
        If Not DelSel And (Cur > 0) Then
        Begin
          Move(Buf^[Cur], Buf^[Cur - 1], Len - Cur);
          Dec(Len); Dec(Cur);
          Dirty := True;
        End;
        Changed;
        Exit;
      End;
      VK_ENTER, VK_NEWLINE : Ch := 13;
      VK_TAB : Ch := 9;
    End;
  End;
  { caractere tape sur un bloc : remplace le rectangle sur chaque ligne }
  If BlkOn And ((Ch = 9) Or ((Ch >= 32) And (Ch < 256))) Then
  Begin
    BlkEdit(1, Ch);
    Changed;
    Exit;
  End;
  If BlkOn And (Ch = 13) Then BlkEnd;
  If (Ch = 13) Or (Ch = 9) Or ((Ch >= 32) And (Ch < 256)) Then
  Begin
    Snap;
    Dummy := DelSel;
    Group := True;
    InsertStr(Chr(Ch));
    Changed;
  End;
End;

{ ------------------------------------------------------ zone client }

{ clic dans la barre d'onglets }
Procedure TabClick(X, Y : LongInt);
Var K : LongInt;
Begin
  If ArrowsOn And (X >= ArrowX) Then
  Begin
    If X < ArrowX + ArrW Then
    Begin
      If TabFirst > 0 Then Dec(TabFirst);
    End
    Else If TabLast < NTabs - 1 Then Inc(TabFirst);
    Redraw;
    Exit;
  End;
  K := TabAt(X);
  If K < 0 Then Exit;
  If InClose(K, X, Y) Then
  Begin
    CloseDown := K;
    Dummy := WinSetCapture(HWND_DESKTOP, Client);
    Exit;
  End;
  SwitchTo(K);
  DragTab := CurTab;
  Dummy := WinSetCapture(HWND_DESKTOP, Client);
End;

Function ClientProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var X, Y, N, K : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  ClientProc := 0;
  Case Msg Of
    WM_PAINT : Paint(H);
    WM_SIZE :
    Begin
      Dummy := WinQueryWindowRect(H, LongInt(@Rc));
      SetGeom(Rc[2], Rc[3]);
      ShowCurTab := True;
      { fenetre reduite en icone : la premiere ligne montree ne bouge pas
        (sinon le texte serait decale a la restauration) }
      If Rc[3] >= TabH + StatH + 2 * ChH Then ShowCaret;
      UpdateBars; Redraw;
    End;
    WM_BUTTON1DOWN, WM_BUTTON1DBLCLK :
    Begin
      Dummy := WinSetFocus(HWND_DESKTOP, H);
      X := S16(Mp1); Y := S16(Mp1 Shr 16);
      If Y >= TxtTop Then
      Begin
        { barre d'onglets ; double clic dans le vide : nouvel onglet }
        If (Msg = WM_BUTTON1DBLCLK) And (TabAt(X) < 0) And Not (ArrowsOn And (X >= ArrowX)) Then Command(idNewTab)
        Else TabClick(X, Y);
        ClientProc := 1;
        Exit;
      End;
      If Y < StatH Then
      Begin
        ClientProc := 1;
        Exit;
      End;
      Cur := Hit(X, Y); Sel := Cur; Group := False;
      BlkEnd;
      { Alt+clic : debut d'un bloc rectangulaire (Alt+glisser) }
      If (Msg = WM_BUTTON1DOWN) And ((Hi16(Mp2) And KC_ALT) <> 0) Then
      Begin
        BlkOn := True; BlkDrag := True;
        BkL1 := HitLine(Y); BkC1 := HitCol(X);
        BkL2 := BkL1; BkC2 := BkC1;
        BlkSync;
      End;
      MouseDown := True;
      Dummy := WinSetCapture(HWND_DESKTOP, H);
      Redraw;
      ClientProc := 1;
    End;
    WM_BUTTON2DOWN, WM_BUTTON3DOWN :
    Begin
      X := S16(Mp1); Y := S16(Mp1 Shr 16);
      If Y >= TxtTop Then
      Begin
        If Not (ArrowsOn And (X >= ArrowX)) Then TabPopup(TabAt(X), X, Y);
        ClientProc := 1;
      End
      Else If (Msg = WM_BUTTON2DOWN) And (Y >= StatH) And Not MouseDown And (DragTab < 0) Then
      Begin
        Dummy := WinSetFocus(HWND_DESKTOP, H);
        EditPopup(X, Y);
        ClientProc := 1;
      End
      Else ClientProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
    End;
    WM_MOUSEMOVE :
    Begin
      X := S16(Mp1); Y := S16(Mp1 Shr 16);
      If DragTab >= 0 Then
      Begin
        { l'onglet ne change de place que si la souris est dans sa place
          d'arrivee (sinon deux onglets de largeurs differentes
          s'echangeraient sans fin) }
        K := TabAt(X);
        If (K >= 0) And (K <> DragTab) Then
          If ((K > DragTab) And (X >= TabX2[K] - TabW(DragTab) + 1)) Or
             ((K < DragTab) And (X <= TabX1[K] + TabW(DragTab) - 1)) Then
          Begin
            MoveTab(DragTab, K);
            DragTab := K;
            TabLayout;
            Redraw;
            SyncUI;
          End;
      End
      Else If MouseDown And BlkDrag Then
      Begin
        N := HitLine(Y); K := HitCol(X);
        If (N <> BkL2) Or (K <> BkC2) Then
        Begin
          BkL2 := N; BkC2 := K;
          BlkSync;
          ShowCaret; UpdateBars; Redraw;
        End;
      End
      Else If MouseDown Then
      Begin
        N := Hit(X, Y);
        If Y < StatH Then N := MinL(Len, LineEnd(N) + 1);
        If N <> Cur Then
        Begin
          Cur := N;
          ShowCaret; UpdateBars; Redraw;
        End;
      End;
      ClientProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
    End;
    WM_BUTTON1UP :
    Begin
      X := S16(Mp1); Y := S16(Mp1 Shr 16);
      If CloseDown >= 0 Then
      Begin
        K := CloseDown;
        CloseDown := -1;
        Dummy := WinSetCapture(HWND_DESKTOP, 0);
        If InClose(K, X, Y) Then Dummy := Ord(CloseTab(K));
        Redraw;
      End
      Else If DragTab >= 0 Then
      Begin
        DragTab := -1;
        Dummy := WinSetCapture(HWND_DESKTOP, 0);
        Redraw;
      End
      Else If MouseDown Then
      Begin
        MouseDown := False;
        BlkDrag := False;
        Dummy := WinSetCapture(HWND_DESKTOP, 0);
        If Sel = Cur Then Sel := -1;
        Redraw;
      End;
      ClientProc := 1;
    End;
    WM_VSCROLL :
    Begin
      Case Hi16(Mp2) Of
        SB_LINEUP : SetTopLine(TopLn - 1);
        SB_LINEDOWN : SetTopLine(TopLn + 1);
        SB_PAGEUP : SetTopLine(TopLn - Rows + 1);
        SB_PAGEDOWN : SetTopLine(TopLn + Rows - 1);
        SB_SLIDERTRACK, SB_SLIDERPOSITION : SetTopLine(S16(Mp2));
      End;
      UpdateBars; Redraw;
    End;
    WM_HSCROLL :
    Begin
      Case Hi16(Mp2) Of
        SB_LINEUP : Dec(Left);
        SB_LINEDOWN : Inc(Left);
        SB_PAGEUP : Left := Left - Cols + 4;
        SB_PAGEDOWN : Left := Left + Cols - 4;
        SB_SLIDERTRACK, SB_SLIDERPOSITION : Left := S16(Mp2);
      End;
      If Left > MaxCol Then Left := MaxCol;
      If Left < 0 Then Left := 0;
      UpdateBars; Redraw;
    End;
    WM_CHAR :
    Begin
      If (Lo16(Mp1) And KC_KEYUP) = 0 Then
      Begin
        { Alt+Maj+fleches (Debut, Fin, Pg. prec., Pg. suiv.) : selection
          rectangulaire }
        If ((Lo16(Mp1) And KC_ALT) <> 0) And ((Lo16(Mp1) And KC_SHIFT) <> 0) And
           ((Lo16(Mp1) And KC_CTRL) = 0) And ((Lo16(Mp1) And KC_VIRTUALKEY) <> 0) And
           ((Hi16(Mp2) = VK_LEFT) Or (Hi16(Mp2) = VK_RIGHT) Or (Hi16(Mp2) = VK_UP) Or (Hi16(Mp2) = VK_DOWN) Or
            (Hi16(Mp2) = VK_HOME) Or (Hi16(Mp2) = VK_END) Or (Hi16(Mp2) = VK_PAGEUP) Or
            (Hi16(Mp2) = VK_PAGEDOWN)) Then
        Begin
          BlkKey(Hi16(Mp2));
          ShowCaret; UpdateBars; Redraw;
          ClientProc := 1;
          Exit;
        End;
        If ((Lo16(Mp1) And KC_ALT) <> 0) Then
        Begin
          { Alt+1 a Alt+8 : tel onglet, Alt+9 : le dernier (comme les
            fenetres du Client IRC) ; par le code de balayage (rangee des
            chiffres, 02h-0Ah, ou code etendu 78h-80h) ou le caractere }
          N := (Mp1 Shr 24) And 255;
          If (N >= $78) And (N <= $80) Then N := N - $76;
          If ((Lo16(Mp1) And KC_CTRL) = 0) And (((N >= $02) And (N <= $0A)) Or
             ((Lo16(Mp2) >= Ord('1')) And (Lo16(Mp2) <= Ord('9')))) Then
          Begin
            If (N < $02) Or (N > $0A) Then N := Lo16(Mp2) - Ord('1') + 2;
            If N = $0A Then SwitchTo(NTabs - 1)
            Else If N - 2 < NTabs Then SwitchTo(N - 2);
            ClientProc := 1;
            Exit;
          End;
          ClientProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
          Exit;
        End;
        DoKey(Lo16(Mp1), Lo16(Mp2) And 255, Hi16(Mp2), (Mp1 Shr 24) And 255);
      End;
      ClientProc := 1;
    End;
    WM_INITMENU :
      Case Lo16(Mp1) Of
        idFile, idEncM, idEolM :
        Begin
          For K := 0 To 3 Do MenuCheck(idEnc0 + K, Tabs[CurTab].Enc = K);
          For K := 0 To 2 Do MenuCheck(idEol0 + K, Tabs[CurTab].Eol = K);
        End;
        idEdit :
        Begin
          MenuGray(idUndo, Not UndoOk);
          MenuGray(idCut, (Sel < 0) And Not BlkOn);
          MenuGray(idCopy, (Sel < 0) And Not BlkOn);
        End;
        idSearch : MenuGray(idFindNext, FindStr = '');
        idView :
        Begin
          MenuCheck(idOptTabs, OptTabs);
          MenuCheck(idOptWin, Not OptTabs);
          MenuCheck(idOptSess, OptSession);
          MenuCheck(idOptStat, OptStatus);
        End;
        idWindow :
        Begin
          MenuGray(idNextTab, NTabs < 2);
          MenuGray(idPrevTab, NTabs < 2);
        End;
      End;
    WM_COMMAND : Command(Lo16(Mp1));
    WM_NPOPEN :
    Begin
      { nom remis par un autre lancement de NOTEPAD.EXE }
      { file pleine : le nom n'est pas pris, et l'autre lancement ouvre
        sa propre fenetre au bout de son delai }
      If (ShMem <> 0) And (RdL(ShMem) <> 0) And (NPend < MaxTabs) Then
      Begin
        Pend[NPend] := GetZ(ShMem + 8);
        Inc(NPend);
        WrL(ShMem, 0);
        If (ModalDepth > 0) Or (DlgFr <> 0) Then Dummy := WinStartTimer(Hab, H, 1, 300)
        Else ProcessPending;
      End;
      ClientProc := 1;
    End;
    WM_TIMER :
      If Lo16(Mp1) = 1 Then ProcessPending
      Else ClientProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
    WM_CLOSE : If QueryQuit Then Dummy := WinPostMsg(H, WM_QUIT, 0, 0);
  Else
    ClientProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

Var
  Fl, Sw, Sh, W, H, I, Rc, Other : LongInt;
  Arg, A1 : String;
  NoFwd : Boolean;

BEGIN
  LangInit;
  Len := 0; Cur := 0; Sel := -1; Top := 0; TopLn := 0; Left := 0; NLines := 1; MaxCol := 0;
  FindStr := ''; FindCase := False; MouseDown := False; DlgFr := 0; MenuHw := 0; Client := 0;
  NTabs := 0; CurTab := -1; TabFirst := 0; TabLast := -1; ShowCurTab := True; ArrowsOn := False;
  DragTab := -1; CloseDown := -1; CtxTab := -1; PopH := 0; LastTitle := ''; WinSig := -1;
  NPend := 0; ModalDepth := 0; ShMem := 0;
  Hab := WinInitialize(0);
  Hmq := WinCreateMsgQueue(Hab, 0);
  LoadOpts;
  { ligne de commande : [/N] fichier }
  Arg := ''; NoFwd := False;
  For I := 1 To ParamCount Do
  Begin
    A1 := ParamStr(I);
    If (Arg = '') And ((A1 = '/N') Or (A1 = '/n') Or (A1 = '-N') Or (A1 = '-n')) Then NoFwd := True
    Else
    Begin
      If Arg <> '' Then Arg := Arg + ' ';
      Arg := Arg + A1;
    End;
  End;
  If (Arg <> '') And (Arg[1] = '"') Then Arg := Copy(Arg, 2, Length(Arg) - 2);
  If (Arg <> '') And (Pos(':', Arg) = 0) And (Arg[1] <> '\') Then Arg := CurDir + Arg;
  { instance unique : le fichier va dans un nouvel onglet du Bloc-notes
    deja ouvert }
  If (Arg <> '') And OptTabs And Not NoFwd Then
    If SendToOther(Arg) Then Halt(0);
  Other := FindOther;
  GetMem(Buf, SizeOf(TBytes));
  GetMem(UndoB, SizeOf(TBytes));
  GetMem(WorkB, SizeOf(TBytes));
  LS := Nil; LIx := Nil; LTm := Nil; LCap := 0; LN := 0; ON := 0; ForceEnc := -1;
  CaseInit;
  Randomize;
  SetGeom(480, 320 + TabH);
  { memoire partagee de l'instance unique (gardee par le systeme) }
  Rc := DosAllocSharedMem(LongInt(@ShMem), Z(ShName), 4096, $13);
  If Rc = 0 Then WrL(ShMem, 0)
  Else If DosGetNamedSharedMem(LongInt(@ShMem), Z(ShName), 3) <> 0 Then ShMem := 0;
  Dummy := WinRegisterClass(Hab, Z('OS2NOTEPAD'), LongInt(@ClientProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('NPFILE'), LongInt(@FileProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('NPFIND'), LongInt(@FindProc), 0, 0);
  { fenetre a bordure de taille, barres de defilement de PM }
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_SIZEBORDER Or FCF_MINBUTTON Or FCF_MAXBUTTON Or FCF_TASKLIST Or
        FCF_VERTSCROLL Or FCF_HORZSCROLL;
  Client := 0;
  Frame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('OS2NOTEPAD'), Z2(AppName), 0, 0, 0,
                              LongInt(@Client));
  BuildMenu;
  Dummy := NewTab(False);
  Sw := WinQuerySysValue(HWND_DESKTOP, 20); Sh := WinQuerySysValue(HWND_DESKTOP, 21);
  W := MinL(560, Sw); H := MinL(400, Sh);
  { une seconde fenetre est decalee (en cascade) pour ne pas cacher la
    premiere }
  If Other <> 0 Then I := 24 Else I := 0;
  Dummy := WinSetWindowPos(Frame, HWND_TOP, MinL((Sw - W) Div 2 + I, MaxL(0, Sw - W)), MaxL(0, (Sh - H) Div 2 + 20 - I), W, H,
                           SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE);
  { onglets de la session precedente (premier Bloc-notes seulement) }
  If OptSession And (Other = 0) And Not NoFwd Then RestoreSession;
  If Arg <> '' Then
  Begin
    If Not OpenPath(Arg) Then Changed;
  End;
  Changed;
  Dummy := WinSetActiveWindow(HWND_DESKTOP, Frame);
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
  While WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) <> 0 Do Dummy := WinDispatchMsg(Hab, LongInt(@Qmsg));
  If PopH <> 0 Then Dummy := WinDestroyWindow(PopH);
  Dummy := WinDestroyWindow(Frame);
END.
