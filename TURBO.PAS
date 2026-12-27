{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: TURBO - Zero Turbo Pascal, environnement de developpement
                integre (EDI) en mode texte d'OS2-Zero, dans l'esprit de
                l'EDI de Turbo Pascal 7, qui compile avec OS2PC.
}

(* Compilation : OS2PC -Q TURBO.PAS TURBO.EXE   (programme OS/2 PE 32 bits)

  Syntaxe :

    TURBO [fichier...] [/TEST] [/?]

    fichier   sources ouverts chacun dans une fenetre d'edition
    /?        aide de la ligne de commande en texte (aussi /H, /AIDE),
              sans ouvrir l'EDI ; une option inconnue est refusee
    /TEST     essais automatiques (editeur, recherche, expressions,
              aide, compilation d'un programme correct et d'un programme
              qui contient une erreur volontaire) ; resultat sur le port
              serie COM1, puis fin du programme

  Zero Turbo Pascal est un EDI en mode texte (80 x 25 cellules) : il
  tourne dans une session OS/2 plein ecran ou dans une fenetre OS/2 du
  bureau (bouclier VIO de PMVIOP.DLL). Il reprend l'organisation, les
  menus, les boites de dialogue et les touches de l'EDI de Turbo Pascal 7
  (traduits en francais), mais le compilateur est OS2PC.EXE (OS/2 Pascal
  Compiler, TOOLS/OS2PC.PAS) au lieu du compilateur integre de TP7 : il
  est lance comme un processus et ses messages sont lus dans un fichier.
  Cible PE d'OS/2 : la memoire n'est pas limitee comme celle de l'EDI
  d'origine sous DOS (les lignes des fichiers sont dans le tas, sans
  limite de 64 Ko ; un fichier de plusieurs dizaines de milliers de
  lignes s'ouvre).

  Ecran : barre de menus en haut, bureau, fenetres numerotees (cadre
  double pour la fenetre active, case de fermeture [#], case de zoom,
  numero, ascenseurs, position ligne:colonne et etoile de modification
  en bas a gauche), ligne d'etat en bas (rappel des touches, aide de
  l'element de menu choisi, message d'erreur du compilateur en rouge).

  Ecran et clavier : VIOCALLS.DLL (VioWrtCellStr : seules les cellules
  changees sont ecrites ; VioSetCurPos, VioSetCurType : curseur souligne
  en insertion, plein en refrappe ; VioReadCellStr : ecran du programme
  utilisateur) et KBDCALLS.DLL (KbdCharIn sans attente : caractere, code
  de balayage et etat des touches Maj, Ctrl et Alt, codes etendus du
  BIOS).

  Souris : en plein ecran, MOUCALLS.DLL (MouOpen, MouReadEventQue,
  MouDrawPtr : pointeur en couleurs inversees dessine par la DLL) ; dans
  une fenetre OS/2, les evenements de la souris de la fenetre sont lus
  dans la console de PMVIOP.DLL qui montre la session
  (ScreenGroupToFPConsole, WinConsoleAttachMouseUser,
  WinConsoleReadPointerEvent) : MOUCALLS lirait sinon la file commune du
  noyau et prendrait les deplacements de la souris du bureau. Clic sur
  un titre de menu, un element, un bouton, une case, une liste, une
  fenetre (activation, case de fermeture, zoom, ascenseurs, position du
  curseur), double clic dans une liste. Le bouton droit (avec Ctrl selon
  Options, Environnement, Souris) cherche l'aide du mot sous le pointeur.

  Menus (memes elements que TP7, traduits ; la lettre en rouge choisit
  l'element, Alt+lettre ouvre le menu, F10 la barre) :

    Fichier   Nouveau, Ouvrir (F3), Enregistrer (F2), Enregistrer sous,
              Tout enregistrer, Changer de repertoire, Imprimer,
              Configuration de l'imprimante, Session OS/2 (CMD.EXE),
              Quitter (Alt+X), et les 5 derniers fichiers fermes
    Edition   Annuler (Alt+Retour arriere), Refaire, Couper (Maj+Suppr),
              Copier (Ctrl+Inser), Coller (Maj+Inser), Effacer
              (Ctrl+Suppr), Afficher le presse-papiers
    Chercher  Chercher (Ctrl+Q F), Remplacer (Ctrl+Q A), Chercher encore
              (Ctrl+L), Aller a la ligne, Derniere erreur du compilateur,
              Chercher l'erreur (adresse d'une erreur d'execution ->
              procedure par la carte .MAP d'OS2PC), Chercher la
              procedure (liste des procedures et fonctions du source)
    Executer  Executer (Ctrl+F9), Pas a pas (F8), Tracer (F7), Aller au
              curseur (F4), Reinitialiser le programme (Ctrl+F2),
              Parametres
    Compiler  Compiler (Alt+F9), Make (F9), Build, Destination
              (Disque / Memoire), Cible, Fichier principal, Effacer le
              fichier principal, Informations
    Deboguer  Points d'arret, Pile des appels (Ctrl+F3), Registres,
              Espions, Sortie, Ecran utilisateur (Alt+F5),
              Evaluer/modifier (Ctrl+F4), Ajouter un espion (Ctrl+F7),
              Ajouter un point d'arret
    Outils    Messages, Aller au suivant (Alt+F8), Aller au precedent
              (Alt+F7), Grep (Maj+F2), puis les outils configures
    Options   Compilateur, Memoire, Editeur de liens, Debogueur,
              Repertoires, Outils, Environnement (Preferences, Editeur,
              Souris, Demarrage, Couleurs), Ouvrir, Enregistrer
              (TURBO.TP), Enregistrer sous
    Fenetre   Mosaique, Cascade, Tout fermer, Rafraichir l'affichage,
              Taille/Deplacer (Ctrl+F5), Zoom (F5), Suivante (F6),
              Precedente (Maj+F6), Fermer (Alt+F3), Liste (Alt+0)
    Aide      Sommaire, Index (Maj+F1), Rubrique (Ctrl+F1), Aide
              precedente (Alt+F1), Utiliser l'aide, Fichiers d'aide,
              Directives de compilation, Mots reserves, Unites
              standard, Langage Pascal, Messages d'erreur, A propos

  Editeur : touches de TP7 (WordStar et CUA) : fleches, Ctrl+S/D/E/X,
  Ctrl+A/F et Ctrl+fleches (mot), Ctrl+R/C et Pg.prec/Pg.suiv,
  Ctrl+W/Z (defilement), Debut, Fin, Ctrl+Debut/Fin (haut et bas de la
  fenetre), Ctrl+Pg.prec/Pg.suiv (debut et fin du fichier), Inser ou
  Ctrl+V (insertion/refrappe), Suppr ou Ctrl+G, Retour arriere ou
  Ctrl+H, Ctrl+T (mot), Ctrl+Y (ligne), Ctrl+N (inserer une ligne),
  Ctrl+P (caractere de controle), Ctrl+Q S/D/E/X/R/C/B/K/P/Y/F/A/[/],
  Ctrl+Q 0..9 et Ctrl+K 0..9 (marques), Ctrl+K B/K/T/L/C/V/Y/H/R/W/I/U/P
  (blocs), Maj+fleches (selection), Ctrl+O I (retrait automatique),
  Ctrl+O T (tabulations), Alt+Retour arriere (annuler), Ctrl+L
  (chercher encore). Coloration syntaxique Pascal (mots reserves,
  commentaires, chaines, nombres, directives, assembleur), insertion ou
  refrappe, retrait automatique, retrait arriere, blocs persistants ou
  non, annulation et retablissement multiples (regroupement des
  frappes), sauvegarde .BAK. Recherche et remplacement : casse, mot
  entier, expression reguliere (^ $ . * + ? [ ] [^ ] \), sens, portee
  (tout ou bloc), origine (curseur ou toute la portee), demande avant
  chaque remplacement ou tout remplacer.

  Dans une fenetre OS/2, Maj+Inser, Ctrl+Inser, Maj+fleches haut et bas,
  Maj+Pg.prec et Maj+Pg.suiv sont pris par la fenetre (presse-papiers de
  PM, historique) avant d'arriver au programme : Coller et Copier se
  font alors par le menu Edition ou par Ctrl+K C / Ctrl+K V, et Maj+Inser
  colle le presse-papiers de PM comme s'il etait tape. Les touches du
  systeme de PM y gardent aussi leur role : Alt+F9 (reduire ; Compiler par le menu ou par un clic
  sur Alt+F9 dans la ligne d'etat), Alt+F10 (agrandir), Alt+F5
  (restaurer) et Alt+F4 (fermer, apres confirmation). F10 arrive a l'EDI
  depuis la demande 148 (PMVIOP le passe au programme ; Alt+Espace ouvre
  le menu de la fenetre) : il ouvre la barre de menus, comme Ctrl+F10,
  qui reste accepte. Les touches y sont
  lues dans la file de la console de PMVIOP (WinConsoleOpenKbd,
  WinConsoleReadKeyEvent) : la file de KbdCharIn de la session ne rend
  pas Ctrl, Maj et Alt avec les touches de fonction et de deplacement ;
  le code de balayage et l'etat des touches deviennent le code du BIOS
  (Ctrl+F9 = 66h, Ctrl+fleche gauche = 73h...).

  Compilation : OS2PC.EXE (a cote de TURBO.EXE, sinon C:\OS2PC.EXE, ou
  le chemin donne dans Options, Repertoires). Comme l'EDI de TP7 compile
  le texte de l'editeur, Zero Turbo Pascal ecrit le texte de la fenetre
  dans un source temporaire (TURBO$$$.PAS, dans le repertoire temporaire :
  TMP, sinon le repertoire de travail) dont la premiere ligne recoit les
  directives choisies dans Options, Compilateur et Memoire ({$R+,I+...}
  {$M ...}) ; le texte d'origine suit, et les numeros de ligne des
  messages d'OS2PC sont diminues de un. OS2PC est lance par DosExecPgm (asynchrone) avec -PRG -v -w, la
  cible (-COS2, -COS2LX, -CD, ou -CLINUX32 / -CLINUX64 : executable ELF
  de Linux sans extension, lance par ELFRUN, demande 238 ; -CMACOS64 :
  executable Mach-O 64 bits x86-64 de macOS sans extension, que Ctrl+F9
  fait executer par MACHORUN.EXE, la couche macOS d'OS2-Zero, demande
  242 ; -CMACOSARM64 : executable Mach-O 64 bits arm64 de macOS (Apple
  Silicon), signe ad hoc, execute de meme par MACHORUN.EXE, demande
  253 ; -CANDROID64 : executable ELF64 aarch64 pour Android, statique et
  PIE, execute par MACHORUN.EXE, demande 259), les symboles (-D), la carte (-GS, -GP,
  -GD), -V, les repertoires (-U, -I, -O ; pour -CD, demande 255 : le
  repertoire du source d'abord, car OS2PC.EXE compile maintenant les
  programmes MS-DOS 16 bits et leurs unites, voir DosDirArgs ; les
  erreurs d'une unite sont rapportees a son fichier) ; sa sortie standard va dans un
  fichier (SetStdHandle). La boite Compilation montre le fichier
  principal, la ligne en cours (memoire partagee \SHAREMEM\OS2PC.PRG
  remplie par OS2PC -PRG, comme pour Pascal Developer), la memoire libre
  et le resultat. Une erreur place le curseur sur sa ligne (et sur
  l'identificateur en cause quand le message le nomme) avec le message
  en rouge dans la ligne d'etat ; tous les messages vont aussi dans la
  fenetre Messages. Make (F9) ne recompile que si le source a change
  depuis la derniere compilation reussie ; Build compile toujours.
  Destination Memoire : le programme est ecrit dans le repertoire
  temporaire et efface en quittant.

  Outils, Grep (Maj+F2) : la commande GREP (C:\GREP.EXE, options par
  defaut -n -H -i $WORD *.PAS, $WORD = mot du curseur) ; ses lignes
  FICHIER:LIGNE:texte vont dans la fenetre Messages (Entree ouvre le
  fichier a la ligne). Sans GREP.EXE, Grep pour OS2Zero (ZGREP.EXE, PM)
  s'ouvre sur le bureau avec le mot a chercher.

  Executer (Ctrl+F9) : compile si besoin, puis lance le programme dans
  la meme session (DosExecPgm synchrone) : l'ecran de l'EDI fait place a
  l'ecran utilisateur, que l'on revoit ensuite par Alt+F5 ou dans la
  fenetre Sortie. Un programme de Presentation Manager s'ouvre sur le
  bureau.

  Debogage : OS2PC n'ecrit pas d'informations de ligne, il n'y a donc pas
  de debogueur integre au niveau des lignes. Tracer (F7) et Pas a pas
  (F8) compilent avec la carte .MAP (-GD) et ouvrent le programme dans
  OS2-Zero Debugger (OS2DBG.EXE, sur le bureau de PM), arrete au debut du
  corps du programme (son point d'entree : OS2DBG s'y arrete de lui-meme,
  sans /ARRET:Main, inutile puisque Main et l'entree ont la meme adresse ;
  OS2DBG accepte /ARRET:Main depuis la demande 141) ; Aller au curseur (F4) l'execute
  jusqu'a l'entree de la procedure ou de la fonction du curseur
  (/ARRET:NOM, comme Pascal Developer).
  Points d'arret : gardes, montres en rouge, listes dans la boite Points
  d'arret ; Ctrl+F8 les pose ou les retire. Pile des appels, Registres :
  fenetres qui le disent honnetement tant qu'aucun programme n'est
  debogue. Evaluer/modifier et les Espions evaluent les expressions
  constantes (entiers, reels, chaines, caracteres, Ord, Chr, Hi, Lo, Abs,
  Sqr, Sqrt, Length, Succ, Pred, Odd, operateurs de Pascal, $hexa,
  format ,H ,C ,D) ; une variable du programme demande le debogueur.

  Aide : integree au programme, navigable par liens comme celle de TP7
  (Tab et Maj+Tab : lien suivant ou precedent, Entree : suivre, Alt+F1 :
  rubrique precedente, Maj+F1 : index avec recherche par les premieres
  lettres, Ctrl+F1 : aide sur le mot sous le curseur, F1 : aide de
  l'element de menu ou de la boite). Rubriques : sommaire, EDI (menus,
  touches de l'editeur, blocs, recherche, compilation, debogage,
  options), langage (mots reserves, directives, types, procedures et
  fonctions standard des unites System, Dos, Crt, Strings), messages
  d'erreur d'OS2PC et erreurs d'execution. Aide, Fichiers d'aide propose
  aussi la reference complete PASCAL.INF dans VIEW.EXE.

  Configuration : TURBO.TP (texte CLE=VALEUR) : options du compilateur,
  memoire, editeur de liens, debogueur, repertoires, outils, preferences,
  editeur, souris, couleurs, fichiers recents ; lu au demarrage dans le
  repertoire courant puis dans celui de TURBO.EXE. Bureau : TURBO.DSK
  (fenetres ouvertes et positions du curseur) si Options, Environnement,
  Preferences le demande.

  Organisation du source :
    Partie 1  - Constantes, types, variables, appels aux DLL
    Partie 2  - Utilitaires (chaines, memoire, fichiers)
    Partie 3  - Ecran (cellules, cadres, ombres) et curseur
    Partie 4  - Clavier, souris et evenements
    Partie 5  - Textes en memoire (lignes dans le tas)
    Partie 6  - Documents, annulation, operations de base
    Partie 7  - Fenetres du bureau
    Partie 8  - Dessin de l'editeur (coloration syntaxique)
    Partie 9  - Menus
    Partie 10 - Boites de dialogue
    Partie 11 - Boites de fichiers et de repertoires
    Partie 12 - Recherche et remplacement (expressions regulieres)
    Partie 13 - Commandes de l'editeur
    Partie 14 - Compilation (OS2PC), execution, debogage
    Partie 15 - Evaluateur d'expressions constantes
    Partie 16 - Aide integree
    Partie 17 - Options et configuration
    Partie 18 - Commandes des menus
    Partie 19 - Essais (/TEST)
    Programme principal *)

Program TURBO;

{$R-,S-,I-}
{$M 1048576}

Uses Dos;

{ ==================================================================== }
{ Partie 1 - Constantes, types, variables, appels aux DLL              }
{ ==================================================================== }

Const
  Version = '1.0';
  { ecran : ScrW x ScrH (VioGetMode) ; jusqu'a 160 x 64 dans une session
    SSH (taille de la fenetre du client, demande 258) }
  MaxCols = 160;
  MaxRows = 64;
  MaxDoc = 33;              { 0 : presse-papiers ; 1..32 : fichiers }
  MaxWin = 40;
  MaxUndo = 4000;
  MaxLineLen = 255;
  MaxMsg = 800;
  MaxBrk = 64;
  MaxWatch = 32;
  MaxTool = 8;
  MaxRecent = 5;
  MaxHist = 32;

  { evenements }
  evNone = 0; evKey = 1; evDown = 2; evMove = 3; evUp = 4;

  { touches (code du BIOS : caractere, ou code de balayage * 256) }
  kbEsc = 27; kbEnter = 13; kbTab = 9; kbBack = 8;
  kbF1 = $3B00; kbF2 = $3C00; kbF3 = $3D00; kbF4 = $3E00; kbF5 = $3F00;
  kbF6 = $4000; kbF7 = $4100; kbF8 = $4200; kbF9 = $4300; kbF10 = $4400;
  kbShF1 = $5400; kbShF2 = $5500; kbShF3 = $5600; kbShF6 = $5900; kbShF10 = $5D00;
  kbCtF1 = $5E00; kbCtF2 = $5F00; kbCtF3 = $6000; kbCtF4 = $6100; kbCtF5 = $6200;
  kbCtF7 = $6400; kbCtF8 = $6500; kbCtF9 = $6600; kbCtF10 = $6700;
  kbAlF1 = $6800; kbAlF3 = $6A00; kbAlF5 = $6C00; kbAlF7 = $6E00; kbAlF8 = $6F00;
  kbAlF9 = $7000; kbAlF10 = $7100;
  kbUp = $4800; kbDown = $5000; kbLeft = $4B00; kbRight = $4D00;
  kbHome = $4700; kbEnd = $4F00; kbPgUp = $4900; kbPgDn = $5100;
  kbIns = $5200; kbDel = $5300;
  kbCtLeft = $7300; kbCtRight = $7400; kbCtEnd = $7500; kbCtPgDn = $7600;
  kbCtHome = $7700; kbCtPgUp = $8400; kbCtIns = $9200; kbCtDel = $9300;
  kbAlBack = $0E00; kbShTab = $0F00;
  kbAl0 = $8100; kbAl1 = $7800; kbAl9 = $8000;
  kbAlX = $2D00;

  { genres de fenetres }
  wkEdit = 1; wkMsg = 2; wkOutput = 3; wkWatch = 4; wkStack = 5; wkRegs = 6; wkHelp = 7;

  { controles des boites de dialogue }
  ckLabel = 1; ckInput = 2; ckButton = 3; ckCheck = 4; ckRadio = 5; ckList = 6;
  ckStatic = 7; ckColor = 8;

  { commandes }
  cmNone = 0; cmOK = 1; cmCancel = 2; cmYes = 3; cmNo = 4; cmHelpBtn = 5;
  cmListEnter = 6; cmListSel = 7; cmChangeAll = 8; cmReplaceBtn = 9; cmChdirBtn = 10;
  cmRevertBtn = 11; cmEditBtn = 12; cmDeleteBtn = 13; cmViewBtn = 14; cmClearBtn = 15;
  cmNewBtn = 16; cmModifyBtn = 17; cmEvalBtn = 18; cmWatchBtn = 19; cmInputChg = 20;
  cmColorChg = 21; cmClearAllBtn = 22;
  cmNew = 100; cmOpen = 101; cmSave = 102; cmSaveAs = 103; cmSaveAll = 104;
  cmChDir = 105; cmPrint = 106; cmPrinterSetup = 107; cmDosShell = 108; cmQuit = 109;
  cmRecent = 110; { 110..114 }
  cmUndo = 120; cmRedo = 121; cmCut = 122; cmCopy = 123; cmPaste = 124; cmClear = 125;
  cmShowClip = 126;
  cmFind = 130; cmReplace = 131; cmSearchAgain = 132; cmGotoLine = 133; cmLastError = 134;
  cmFindError = 135; cmFindProc = 136;
  cmRun = 140; cmStepOver = 141; cmTrace = 142; cmGotoCursor = 143; cmReset = 144;
  cmParams = 145;
  cmCompile = 150; cmMake = 151; cmBuild = 152; cmDest = 153; cmPrimary = 154;
  cmClearPrimary = 155; cmInfo = 156; cmTarget = 157;
  cmBreakpoints = 160; cmCallStack = 161; cmRegisters = 162; cmWatches = 163;
  cmOutput = 164; cmUserScreen = 165; cmEvaluate = 166; cmAddWatch = 167;
  cmAddBreak = 168; cmToggleBreak = 169;
  cmMessages = 170; cmNextMsg = 171; cmPrevMsg = 172; cmGrep = 173; cmTool = 174; { 174..181 }
  cmOptCompiler = 190; cmOptMemory = 191; cmOptLinker = 192; cmOptDebugger = 193;
  cmOptDirs = 194; cmOptTools = 195; cmOptPrefs = 196; cmOptEditor = 197;
  cmOptMouse = 198; cmOptStartup = 199; cmOptColors = 200; cmOptOpen = 201;
  cmOptSave = 202; cmOptSaveAs = 203;
  cmTile = 210; cmCascade = 211; cmCloseAll = 212; cmRefresh = 213; cmSizeMove = 214;
  cmZoom = 215; cmNext = 216; cmPrev = 217; cmClose = 218; cmWinList = 219;
  cmHelpContents = 230; cmHelpIndex = 231; cmHelpTopic = 232; cmHelpPrev = 233;
  cmHelpUsing = 234; cmHelpFiles = 235; cmHelpDirectives = 236; cmHelpReserved = 237;
  cmHelpUnits = 238; cmHelpLanguage = 239; cmHelpErrors = 240; cmAbout = 241;
  cmMenuBar = 242; cmInsertOptions = 243; cmLocalMenu = 244; cmBrowseSym = 245;
  cmCopyExample = 246; cmTopicAt = 247;

  { couleurs (index dans Pal) }
  clDesk = 0; clMenu = 1; clMenuHot = 2; clMenuSel = 3; clMenuSelHot = 4; clMenuDis = 5;
  clMenuSelDis = 6; clDlg = 7; clDlgFrame = 8; clLabel = 9; clLabelHot = 10;
  clBtn = 11; clBtnDef = 12; clBtnFocus = 13; clBtnHot = 14; clBtnShadow = 15;
  clInput = 16; clInputSel = 17; clCluster = 18; clClusterSel = 19; clClusterHot = 20;
  clList = 21; clListFocus = 22; clListSel = 23; clInfo = 24; clDisabled = 25;
  clEdFrame = 26; clEdFrameAct = 27; clEdIcons = 28; clEdScroll = 29; clEdText = 30;
  clEdBlock = 31; clEdError = 32; clEdBreak = 33;
  clSynComment = 34; clSynReserved = 35; clSynIdent = 36; clSynSymbol = 37;
  clSynString = 38; clSynNumber = 39; clSynAsm = 40; clSynDirective = 41;
  clMsgFrame = 42; clMsgFrameAct = 43; clMsgText = 44; clMsgSel = 45; clMsgScroll = 46;
  clHelpFrame = 47; clHelpText = 48; clHelpLink = 49; clHelpLinkSel = 50; clHelpHead = 51;
  clStatus = 52; clStatusHot = 53; clStatusErr = 54; clOutText = 55;
  NCol = 56;

  DefPal : Array[0..NCol - 1] Of Byte = (
    $71, $70, $74, $20, $24, $78, $28, $70, $7F, $70, $7E,
    $20, $2B, $2F, $2E, $70, $1F, $2F, $30, $3F, $3E,
    $30, $2F, $3F, $30, $78,
    $17, $1F, $1A, $31, $1E, $71, $4F, $4E,
    $17, $1F, $1E, $1E, $1B, $1B, $1A, $1A,
    $37, $3F, $30, $1F, $31,
    $3F, $30, $3E, $1E, $3F,
    $70, $74, $4F, $07);

Type
  PStr = ^String;
  PLong = ^LongInt;
  PByte = ^Byte;
  PWord = ^Word;

  { texte en memoire : tableau d'adresses de lignes (chaines Pascal dans
    le tas, capacite arrondie a 16 octets) }
  TText = Record
    A, N, Cap : LongInt;
  End;

  TUndo = Record
    Op : LongInt;              { 1 : texte insere ; 2 : texte supprime }
    L, C : LongInt;            { position du texte }
    T : TText;
    CurL, CurC : LongInt;      { curseur avant l'operation }
    Group : LongInt;
    Typing : Boolean;          { frappe (fusionnable) }
  End;

  TDoc = Record
    Used : Boolean;
    FileName : String;         { chemin complet ('' : sans nom) }
    NoName : String[12];       { NONAMEnn.PAS }
    T : TText;
    CL, CC : LongInt;          { curseur (ligne et colonne, depuis 0) }
    TopL, LeftC : LongInt;
    BBL, BBC, BEL, BEC : LongInt;  { bloc : debut et fin (fin exclue) }
    BHidden : Boolean;
    Modified : Boolean;
    UA : LongInt;              { tableau d'enregistrements TUndo }
    UN, UPos, UCap : LongInt;
    SaveUPos : LongInt;        { UPos au dernier enregistrement }
    ErrLine : LongInt;
    Marks : Array[0..9] Of LongInt;  { marques Ctrl+K n : ligne * 65536 + colonne }
    LastPosL, LastPosC : LongInt;
    SelAnchorL, SelAnchorC : LongInt;
    SelActive : Boolean;
  End;

  TWin = Record
    Used : Boolean;
    Kind : LongInt;
    Num : LongInt;
    X1, Y1, X2, Y2 : LongInt;
    SX1, SY1, SX2, SY2 : LongInt;
    Zoomed : Boolean;
    Doc : LongInt;
    TopL, LeftC, Sel : LongInt;
  End;

  TEvent = Record
    What : LongInt;
    Key : LongInt;
    Shift : LongInt;
    MX, MY : LongInt;
    Btn : LongInt;
    Dbl : Boolean;
  End;

  TCtl = Record
    Kind : LongInt;
    X, Y, W, H : LongInt;
    Text : String;
    Link : LongInt;
    Value : LongInt;
    First, Count : LongInt;    { elements (cases, boutons radio) dans DItems }
    Top : LongInt;
    Cmd : LongInt;
    Def : Boolean;
    MaxLen : LongInt;
    Disabled : Boolean;
    Cols : LongInt;            { colonnes d'une liste }
    Notify : Boolean;          { liste : rendre cmListSel a chaque changement }
    CurPos : LongInt;          { saisie : position du curseur }
    SelAll : Boolean;          { saisie : texte choisi (remplace a la frappe) }
    HelpId : String[24];
  End;

Var
  { ecran }
  ScrW, ScrH : LongInt;
  Scr, Old : Array[0..MaxRows * MaxCols - 1] Of Word;
  UserScr : Array[0..MaxRows * MaxCols - 1] Of Word;
  UserCurX, UserCurY : LongInt;
  UserValid : Boolean;
  CurOn, CurBig : Boolean;
  CurX, CurY : LongInt;
  OldCurX, OldCurY, OldCurShape : LongInt;
  Pal : Array[0..NCol - 1] Of Byte;
  SaveStack : Array[0..7, 0..MaxRows * MaxCols - 1] Of Word;
  SaveSP : LongInt;

  { evenements }
  KI : Array[0..15] Of Byte;
  MouH, MySes, Hcon, HconT, ConMouAtt, ConKbd : LongInt;
  MouB1, MouB2, MouLastX, MouLastY : LongInt;
  LastClickT, LastClickX, LastClickY : LongInt;
  PendEv : Array[0..15] Of TEvent;
  NPend : LongInt;
  LastShift : LongInt;
  DblSpeed : LongInt;

  { documents et fenetres }
  Docs : Array[0..MaxDoc - 1] Of TDoc;
  Wins : Array[0..MaxWin - 1] Of TWin;
  ZOrd : Array[0..MaxWin - 1] Of LongInt;
  NZ : LongInt;
  UndoGroup : LongInt;
  DocEdits : Array[0..MaxDoc - 1] Of LongInt;   { compteur de modifications (Make) }
  NoNameCnt : LongInt;
  Quit : Boolean;
  StatusErr : String;          { message d'erreur (ligne d'etat rouge) }
  StatusInfo : String;         { message d'information (ligne d'etat) }
  MenuHint : String;
  InMenu : Boolean;
  DlgHint : String;

  { messages (fenetre Messages) }
  MsgText : Array[0..MaxMsg - 1] Of String;
  MsgFile : Array[0..MaxMsg - 1] Of String[80];
  MsgLine : Array[0..MaxMsg - 1] Of LongInt;
  MsgCol : Array[0..MaxMsg - 1] Of LongInt;
  MsgN, MsgCur : LongInt;

  { options de l'editeur }
  OptInsert, OptAutoIndent, OptUseTabs, OptOptimalFill, OptBackUnindent,
  OptCursorTabs, OptGroupUndo, OptPersistent, OptSyntax, OptBackup : Boolean;
  OptTabSize : LongInt;
  OptHiExt : String;

  { recherche }
  FindStr, ReplStr : String;
  FindCase, FindWhole, FindRegex, FindBack, FindBlock, FindEntire, FindPrompt : Boolean;
  LastSearch : LongInt;        { 0 aucune, 1 chercher, 2 remplacer }
  FindHist : Array[0..MaxHist - 1] Of String[80];
  NFindHist : LongInt;

  { compilation }
  CompilerPath : String;
  ExeDir, WorkDir, TempDir, StartDir : String;
  PrimaryFile : String;
  DestMemory : Boolean;
  TargetKind : LongInt;        { 0 -COS2, 1 -COS2LX, 2 -CD, 3 -CLINUX32, 4 -CLINUX64 (demande 238),
                                 5 -CMACOS64 (demande 242), 6 -CMACOSARM64 (demande 253),
                                 7 -CANDROID64 (demande 259) }
  TPVer : LongInt;             { 0 tp7, 1 tp6, 2 tp55, 3 tp5, 4 tp4 }
  SwR, SwS, SwI, SwQ, SwB, SwX, SwV, SwT, SwP, SwA, SwN, SwG, SwE, SwL, SwD, SwH : Boolean;
  CondDefs : String;
  OptDebugInfo : Boolean;      { -V }
  StackSize, HeapMin, HeapMax : LongInt;
  MapKind : LongInt;           { 0 aucune, 1 -GS, 2 -GP, 3 -GD }
  LinkDisk : Boolean;
  DbgIntegrated : Boolean;
  DbgSwap : LongInt;           { 0 aucun, 1 intelligent, 2 toujours }
  DirExe, DirInc, DirUnit, DirObj : String;
  RunParams : String;
  LastOk, LastMap : Boolean;
  LastSrc, LastExe : String;
  LastOvr : String;      { fichier de recouvrement (-CD, unites $O) de la
                           derniere compilation, '' s il n y en a pas }
  LastOvrSize : LongInt; { sa taille en octets }
  LastLines, LastCode, LastData, LastSize, LastErrs, LastWarns, LastImports, LastTime : LongInt;
  LastTarget : LongInt;
  LastErrText : String;
  LastErrFile : String;
  LastErrLine, LastErrCol : LongInt;
  CompT0 : LongInt;
  PrgMem : LongInt;
  MemTmpFiles : Array[0..15] Of String[80];
  NMemTmp : LongInt;
  DbgPid : LongInt;
  TestMode : Boolean;
  TestNoWait : Boolean;

  { points d'arret, espions }
  BrkFile : Array[0..MaxBrk - 1] Of String[80];
  BrkLine : Array[0..MaxBrk - 1] Of LongInt;
  BrkCond : Array[0..MaxBrk - 1] Of String[60];
  BrkPass : Array[0..MaxBrk - 1] Of LongInt;
  NBrk : LongInt;
  WatchExpr : Array[0..MaxWatch - 1] Of String[60];
  NWatch : LongInt;

  { outils }
  ToolTitle : Array[0..MaxTool - 1] Of String[30];
  ToolPath : Array[0..MaxTool - 1] Of String[80];
  ToolArgs : Array[0..MaxTool - 1] Of String[100];
  ToolKey : Array[0..MaxTool - 1] Of LongInt;
  NTool : LongInt;
  GrepArgs : String;

  { preferences }
  PrefSaveEditor, PrefSaveEnv, PrefSaveDesk : Boolean;
  PrefDeskFile : LongInt;      { 0 aucun, 1 repertoire courant, 2 repertoire de la configuration }
  PrefAbout : Boolean;
  MouseCtrlRight : LongInt;    { 0 rien, 1 rubrique, 2 aller au curseur, 3 point d'arret, 4 evaluer, 5 espion }
  MouseReverse : Boolean;
  CfgFile : String;
  Recent : Array[0..MaxRecent - 1] Of String[80];
  RecentL : Array[0..MaxRecent - 1] Of LongInt;
  NRecent : LongInt;
  PrnDest : LongInt;           { 0 PRN, 1 fichier }
  PrnFile : String;
  PrnFilter : String;

  { aide }
  HelpWin : LongInt;
  HelpTopic : LongInt;
  HelpHist : Array[0..31] Of LongInt;
  HelpHistN : LongInt;
  HelpLinkSel : LongInt;

  { divers }
  Dummy : LongInt;
  ArgBuf, FailBuf, NameZ, NameZ2 : Array[0..1023] Of Byte;

{ appels aux DLL (convention _System : valeurs de 32 bits) }
Function VioWrtCellStr(PCells, Cb, Row, Col, Hvio : LongInt) : LongInt; External 'VIOCALLS';
Function VioReadCellStr(PBuf, PCb, Row, Col, Hvio : LongInt) : LongInt; External 'VIOCALLS';
Function VioSetCurPos(Row, Col, Hvio : LongInt) : LongInt; External 'VIOCALLS';
Function VioGetCurPos(PRow, PCol, Hvio : LongInt) : LongInt; External 'VIOCALLS';
Function VioSetCurType(PInfo, Hvio : LongInt) : LongInt; External 'VIOCALLS';
Function VioGetMode(PMode, Hvio : LongInt) : LongInt; External 'VIOCALLS';
Function KbdCharIn(PInfo, Wait, Hkbd : LongInt) : LongInt; External 'KBDCALLS';
Function MouOpen(PDrv, PHmou : LongInt) : LongInt; External 'MOUCALLS';
Function MouClose(Hmou : LongInt) : LongInt; External 'MOUCALLS';
Function MouReadEventQue(PEv, PWait, Hmou : LongInt) : LongInt; External 'MOUCALLS';
Function MouDrawPtr(Hmou : LongInt) : LongInt; External 'MOUCALLS';
Function MouRemovePtr(PRect, Hmou : LongInt) : LongInt; External 'MOUCALLS';
Function ScreenGroupToFPConsole(Sg : LongInt) : LongInt; External 'PMVIOP' Name 'SCREENGROUPTOFPCONSOLE';
Function WinConsoleAttachMouseUser(Hc : LongInt) : LongInt; External 'PMVIOP' Name 'WINCONSOLEATTACHMOUSEUSER';
Function WinConsoleDetachMouseUser(Hc : LongInt) : LongInt; External 'PMVIOP' Name 'WINCONSOLEDETACHMOUSEUSER';
Function WinConsoleReadPointerEvent(Hc, PEv, Wait : LongInt) : LongInt; External 'PMVIOP' Name 'WINCONSOLEREADPOINTEREVENT';
Function WinConsoleOpenKbd(Hc : LongInt) : LongInt; External 'PMVIOP' Name 'WINCONSOLEOPENKBD';
Function WinConsoleCloseKbd(Hc : LongInt) : LongInt; External 'PMVIOP' Name 'WINCONSOLECLOSEKBD';
Function WinConsoleReadKeyEvent(Hc, PKey, Wait : LongInt) : LongInt; External 'PMVIOP' Name 'WINCONSOLEREADKEYEVENT';
Function DosSleep(Ms : LongInt) : LongInt; External 'DOSCALLS';
Function DosExecPgm(PObj, CbObj, Flags, PArg, PEnv, PRes, PName : LongInt) : LongInt; External 'DOSCALLS';
Function DosWaitChild(Action, Option, PRes, PPid, Pid : LongInt) : LongInt; External 'DOSCALLS';
Function DosKillProcess(Action, Pid : LongInt) : LongInt; External 'DOSCALLS';
Function DosQuerySysInfo(First, Last, PBuf, Cb : LongInt) : LongInt; External 'DOSCALLS';
Function DosAllocSharedMem(PPb, PName, Cb, Flag : LongInt) : LongInt; External 'DOSCALLS';
Function DosGetNamedSharedMem(PPb, PName, Flag : LongInt) : LongInt; External 'DOSCALLS';
Function DosSetDefaultDisk(Disk : LongInt) : LongInt; External 'DOSCALLS';
Function DosBeep(Freq, Dur : LongInt) : LongInt; External 'DOSCALLS';
Function SetStdHandle(N, H : LongInt) : LongInt; External 'DOSCALLS';
Function KSes(Op, P1, P2 : LongInt) : LongInt; External 'DOSCALLS' Name 'KrnSesCtl';
Function KTask(Op, P1, P2, P3 : LongInt) : LongInt; External 'DOSCALLS' Name 'KrnTaskCtl';
Function KTicks : LongInt; External 'DOSCALLS' Name 'GetTickCount';

{ ==================================================================== }
{ Partie 2 - Utilitaires (chaines, memoire, fichiers)                  }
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

Procedure PutZ(A : LongInt; S : String);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do WrB(A + K - 1, Ord(S[K]));
  WrB(A + Length(S), 0);
End;

Function Z(S : String) : LongInt;
Begin
  PutZ(LongInt(@NameZ), S);
  Z := LongInt(@NameZ);
End;

Function MinI(A, B : LongInt) : LongInt;
Begin
  If A < B Then MinI := A Else MinI := B;
End;

Function MaxI(A, B : LongInt) : LongInt;
Begin
  If A > B Then MaxI := A Else MaxI := B;
End;

Function IStr(V : LongInt) : String;
Var S : String;
Begin
  Str(V, S);
  IStr := S;
End;

Function IStrW(V, W : LongInt) : String;
Var S : String;
Begin
  Str(V, S);
  While Length(S) < W Do S := ' ' + S;
  IStrW := S;
End;

Function HexStr(V, W : LongInt) : String;
Const Hx : String[16] = '0123456789ABCDEF';
Var S : String; K : LongInt;
Begin
  S := '';
  For K := 7 DownTo 0 Do S := S + Hx[((V Shr (K * 4)) And 15) + 1];
  While (Length(S) > W) And (S[1] = '0') Do Delete(S, 1, 1);
  HexStr := S;
End;

Function UpStr(S : String) : String;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do S[K] := UpCase(S[K]);
  UpStr := S;
End;

Function LoCase(C : Char) : Char;
Begin
  If (C >= 'A') And (C <= 'Z') Then LoCase := Chr(Ord(C) + 32) Else LoCase := C;
End;

Function Trim(S : String) : String;
Begin
  While (Length(S) > 0) And (S[1] = ' ') Do Delete(S, 1, 1);
  While (Length(S) > 0) And (S[Length(S)] = ' ') Do Delete(S, Length(S), 1);
  Trim := S;
End;

Function RTrimS(S : String) : String;
Begin
  While (Length(S) > 0) And ((S[Length(S)] = ' ') Or (S[Length(S)] = #9)) Do Delete(S, Length(S), 1);
  RTrimS := S;
End;

Function Spaces(N : LongInt) : String;
Var S : String;
Begin
  S := '';
  If N > 255 Then N := 255;
  While Length(S) < N Do S := S + ' ';
  Spaces := S;
End;

Function Rep(C : Char; N : LongInt) : String;
Var S : String;
Begin
  S := '';
  If N > 255 Then N := 255;
  While Length(S) < N Do S := S + C;
  Rep := S;
End;

Function PadR(S : String; N : LongInt) : String;
Begin
  If Length(S) > N Then S := Copy(S, 1, N);
  While Length(S) < N Do S := S + ' ';
  PadR := S;
End;

Function StrVal(S : String; Def : LongInt) : LongInt;
Var V, E : LongInt;
Begin
  S := Trim(S);
  If (S <> '') And (S[1] = '$') Then
  Begin
    V := 0;
    For E := 2 To Length(S) Do
      Case UpCase(S[E]) Of
        '0'..'9' : V := V * 16 + Ord(S[E]) - 48;
        'A'..'F' : V := V * 16 + Ord(UpCase(S[E])) - 55;
      Else
        Begin
          StrVal := Def;
          Exit;
        End;
      End;
    StrVal := V;
    Exit;
  End;
  Val(S, V, E);
  If E = 0 Then StrVal := V Else StrVal := Def;
End;

{ Acc : accents des chaines affichees (page de code 850) : ^e e aigu,
  ^E E aigu, ^g e grave, ^a a grave, ^c c cedille, ^o o circonflexe,
  ^i i circonflexe, ^u u circonflexe, ^x e circonflexe, ^t i trema,
  ^w a circonflexe, ^v u grave, ^^ circonflexe seul }
Function Acc(S : String) : String;
Var K : LongInt; R : String;
Begin
  R := '';
  K := 1;
  While K <= Length(S) Do
  Begin
    If (S[K] = '^') And (K < Length(S)) Then
    Begin
      Inc(K);
      Case S[K] Of
        'e' : R := R + Chr(130);
        'E' : R := R + Chr(144);
        'g' : R := R + Chr(138);
        'a' : R := R + Chr(133);
        'c' : R := R + Chr(135);
        'o' : R := R + Chr(147);
        'i' : R := R + Chr(140);
        'u' : R := R + Chr(150);
        'x' : R := R + Chr(136);
        't' : R := R + Chr(139);
        'w' : R := R + Chr(131);
        'v' : R := R + Chr(151);
        '^' : R := R + '^';
      Else R := R + '^' + S[K];
      End;
    End
    Else R := R + S[K];
    Inc(K);
  End;
  Acc := R;
End;

{ texte sans accents (comparaisons, recherche dans l'index de l'aide) }
Function Plain(S : String) : String;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do
    Case Ord(S[K]) Of
      130, 136, 137, 138, 144 : S[K] := 'e';
      131, 132, 133, 134 : S[K] := 'a';
      135 : S[K] := 'c';
      139, 140, 141 : S[K] := 'i';
      147, 148, 149 : S[K] := 'o';
      150, 151, 129 : S[K] := 'u';
    End;
  Plain := S;
End;

Function IsIdCh(C : Char) : Boolean;
Begin
  IsIdCh := ((C >= 'A') And (C <= 'Z')) Or ((C >= 'a') And (C <= 'z')) Or ((C >= '0') And (C <= '9')) Or (C = '_');
End;

Function IsIdStart(C : Char) : Boolean;
Begin
  IsIdStart := ((C >= 'A') And (C <= 'Z')) Or ((C >= 'a') And (C <= 'z')) Or (C = '_');
End;

Function FileExists(N : String) : Boolean;
Var F : File; R : LongInt;
Begin
  FileExists := False;
  If N = '' Then Exit;
  Assign(F, N);
  {$I-} Reset(F, 1); {$I+}
  R := IOResult;
  If R = 0 Then
  Begin
    Close(F);
    FileExists := True;
  End;
End;

Function DirExists(D : String) : Boolean;
Var SR : SearchRec;
Begin
  DirExists := False;
  If D = '' Then Exit;
  If (Length(D) = 3) And (D[2] = ':') Then
  Begin
    FindFirst(D + '*.*', AnyFile, SR);
    DirExists := (DosError = 0) Or (DosError = 18);
    Exit;
  End;
  If D[Length(D)] = '\' Then D := Copy(D, 1, Length(D) - 1);
  FindFirst(D, Directory, SR);
  DirExists := (DosError = 0) And ((SR.Attr And Directory) <> 0);
End;

Function FileSizeOf(N : String) : LongInt;
Var F : File; R : LongInt;
Begin
  FileSizeOf := -1;
  Assign(F, N);
  {$I-} Reset(F, 1); {$I+}
  R := IOResult;
  If R <> 0 Then Exit;
  FileSizeOf := FileSize(F);
  Close(F);
End;

Function FTimeOf(N : String) : LongInt;
Var F : File; T : LongInt;
Begin
  FTimeOf := 0;
  Assign(F, N);
  {$I-} Reset(F, 1); {$I+}
  If IOResult <> 0 Then Exit;
  T := 0;
  GetFTime(F, T);
  Close(F);
  FTimeOf := T;
End;

Procedure EraseFile(N : String);
Var F : File; R : LongInt;
Begin
  If N = '' Then Exit;
  Assign(F, N);
  {$I-} Erase(F); {$I+}
  R := IOResult;
End;

Function DirOf(S : String) : String;
Var K : LongInt;
Begin
  K := Length(S);
  While (K > 0) And (S[K] <> '\') And (S[K] <> ':') Do Dec(K);
  DirOf := Copy(S, 1, K);
End;

Function NameOf(S : String) : String;
Var K : LongInt;
Begin
  K := Length(S);
  While (K > 0) And (S[K] <> '\') And (S[K] <> ':') Do Dec(K);
  NameOf := Copy(S, K + 1, 255);
End;

Function ExtOf(S : String) : String;
Var K : LongInt;
Begin
  K := Length(S);
  While (K > 0) And (S[K] <> '.') And (S[K] <> '\') And (S[K] <> ':') Do Dec(K);
  If (K > 0) And (S[K] = '.') Then ExtOf := UpStr(Copy(S, K, 255)) Else ExtOf := '';
End;

Function ChangeExt(S, E : String) : String;
Var K : LongInt;
Begin
  K := Length(S);
  While (K > 0) And (S[K] <> '.') And (S[K] <> '\') And (S[K] <> ':') Do Dec(K);
  If (K > 0) And (S[K] = '.') Then ChangeExt := Copy(S, 1, K - 1) + E
  Else ChangeExt := S + E;
End;

Function FullPath(S : String) : String;
Begin
  If S = '' Then FullPath := ''
  Else FullPath := UpStr(FExpand(S));
End;

Function AddSlash(S : String) : String;
Begin
  If (S <> '') And (S[Length(S)] <> '\') And (S[Length(S)] <> ':') Then S := S + '\';
  AddSlash := S;
End;

Function CanWrite(D : String) : Boolean;
Var F : Text; R : LongInt;
Begin
  Assign(F, AddSlash(D) + 'TURBO$$$.TMP');
  {$I-} Rewrite(F); {$I+}
  R := IOResult;
  CanWrite := R = 0;
  If R = 0 Then
  Begin
    Close(F);
    {$I-} Erase(F); {$I+}
    R := IOResult;
  End;
End;

Function CurDir : String;
Var S : String;
Begin
  GetDir(0, S);
  CurDir := UpStr(S);
End;

{ le fichier N peut-il etre (re)cree ? absent, ou efface avec succes }
Function CanReplace(N : String) : Boolean;
Var F : File;
Begin
  CanReplace := True;
  If Not FileExists(N) Then Exit;
  Assign(F, N);
  {$I-} Erase(F); {$I+}
  CanReplace := IOResult = 0;
End;

{ correspondance d'un nom avec un masque (* et ?, sans egard a la casse) }
Function WildMatch(Mask, Name : String) : Boolean;
Var M, N, SM, SN : LongInt;
Begin
  Mask := UpStr(Mask); Name := UpStr(Name);
  M := 1; N := 1; SM := 0; SN := 0;
  While N <= Length(Name) Do
  Begin
    If (M <= Length(Mask)) And ((Mask[M] = '?') Or (Mask[M] = Name[N])) Then
    Begin
      Inc(M); Inc(N);
    End
    Else If (M <= Length(Mask)) And (Mask[M] = '*') Then
    Begin
      SM := M; SN := N;
      Inc(M);
    End
    Else If SM > 0 Then
    Begin
      M := SM + 1; Inc(SN); N := SN;
    End
    Else
    Begin
      WildMatch := False;
      Exit;
    End;
  End;
  While (M <= Length(Mask)) And (Mask[M] = '*') Do Inc(M);
  { "*.*" accepte aussi un nom sans extension }
  If (M <= Length(Mask)) And (Copy(Mask, M, 2) = '.*') And (M + 1 = Length(Mask)) Then M := Length(Mask) + 1;
  WildMatch := M > Length(Mask);
End;

{ ecriture sur le port serie COM1 (mode /TEST) }
Procedure ComPut(C : LongInt);
Begin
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

Procedure Log(S : String);
Var I : LongInt;
Begin
  For I := 1 To Length(S) Do ComPut(Ord(S[I]));
  ComPut(13);
  ComPut(10);
End;

Procedure Beep;
Begin
  If Not TestMode Then Dummy := DosBeep(800, 60);
End;

{ prepare ArgBuf : "programme#0arguments#0#0" }
Procedure SetArgs(Prog, Args : String);
Var K : LongInt;
Begin
  PutZ(LongInt(@ArgBuf), Prog);
  K := Length(Prog) + 1;
  PutZ(LongInt(@ArgBuf) + K, Args);
  WrB(LongInt(@ArgBuf) + K + Length(Args) + 1, 0);
End;

{ interpreteur de commandes }
Function ComSpec : String;
Var Cmd : String;
Begin
  Cmd := GetEnv('COMSPEC');
  If (Cmd = '') Or Not FileExists(Cmd) Then Cmd := ExeDir + 'CMD.EXE';
  If Not FileExists(Cmd) Then Cmd := 'C:\CMD.EXE';
  ComSpec := Cmd;
End;

{ ==================================================================== }
{ Partie 3 - Ecran (cellules, cadres, ombres) et curseur               }
{ ==================================================================== }

Procedure PutC(X, Y : LongInt; C : Char; At : LongInt);
Begin
  If (X >= 0) And (X < ScrW) And (Y >= 0) And (Y < ScrH) Then
    Scr[Y * ScrW + X] := Ord(C) Or ((At And 255) Shl 8);
End;

Procedure PutS(X, Y : LongInt; S : String; At : LongInt);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do PutC(X + K - 1, Y, S[K], At);
End;

{ chaine avec ~ : le texte entre deux ~ prend l'attribut AH }
Procedure PutSH(X, Y : LongInt; S : String; At, AH : LongInt);
Var K, A : LongInt; Hot : Boolean;
Begin
  Hot := False;
  For K := 1 To Length(S) Do
    If S[K] = '~' Then Hot := Not Hot
    Else
    Begin
      If Hot Then A := AH Else A := At;
      PutC(X, Y, S[K], A);
      Inc(X);
    End;
End;

Function CLen(S : String) : LongInt;
Var K, N : LongInt;
Begin
  N := 0;
  For K := 1 To Length(S) Do If S[K] <> '~' Then Inc(N);
  CLen := N;
End;

{ lettre choisie (entre ~) d'un libelle, en majuscule ; #0 si aucune }
Function HotOf(S : String) : Char;
Var K : LongInt;
Begin
  HotOf := #0;
  K := Pos('~', S);
  If (K > 0) And (K < Length(S)) Then HotOf := UpCase(S[K + 1]);
End;

Procedure FillR(X1, Y1, X2, Y2 : LongInt; C : Char; At : LongInt);
Var X, Y : LongInt;
Begin
  For Y := Y1 To Y2 Do
    For X := X1 To X2 Do PutC(X, Y, C, At);
End;

Procedure AttrR(X1, Y1, X2, Y2 : LongInt; At : LongInt);
Var X, Y : LongInt;
Begin
  For Y := Y1 To Y2 Do
    For X := X1 To X2 Do
      If (X >= 0) And (X < ScrW) And (Y >= 0) And (Y < ScrH) Then
        Scr[Y * ScrW + X] := (Scr[Y * ScrW + X] And 255) Or ((At And 255) Shl 8);
End;

{ cadre : Dbl double trait, sinon simple }
Procedure Frame(X1, Y1, X2, Y2 : LongInt; At : LongInt; Dbl : Boolean);
Var X, Y : LongInt; H, V, TL, TR, BL, BR : Char;
Begin
  If Dbl Then
  Begin
    H := #205; V := #186; TL := #201; TR := #187; BL := #200; BR := #188;
  End
  Else
  Begin
    H := #196; V := #179; TL := #218; TR := #191; BL := #192; BR := #217;
  End;
  For X := X1 + 1 To X2 - 1 Do
  Begin
    PutC(X, Y1, H, At);
    PutC(X, Y2, H, At);
  End;
  For Y := Y1 + 1 To Y2 - 1 Do
  Begin
    PutC(X1, Y, V, At);
    PutC(X2, Y, V, At);
  End;
  PutC(X1, Y1, TL, At); PutC(X2, Y1, TR, At);
  PutC(X1, Y2, BL, At); PutC(X2, Y2, BR, At);
End;

{ ombre : deux colonnes a droite, une ligne en dessous }
Procedure Shadow(X1, Y1, X2, Y2 : LongInt);
Begin
  AttrR(X2 + 1, Y1 + 1, X2 + 2, Y2 + 1, $08);
  AttrR(X1 + 2, Y2 + 1, X2 + 2, Y2 + 1, $08);
End;

{ titre centre dans la ligne du haut d'un cadre }
Procedure FrameTitle(X1, X2, Y : LongInt; T : String; At : LongInt);
Var W : LongInt;
Begin
  If T = '' Then Exit;
  T := ' ' + T + ' ';
  W := X2 - X1 - 1;
  If Length(T) > W - 8 Then T := Copy(T, 1, MaxI(0, W - 8));
  PutS(X1 + 1 + (W - Length(T)) Div 2, Y, T, At);
End;

Procedure PushScreen;
Var K : LongInt;
Begin
  If SaveSP > 7 Then Exit;
  For K := 0 To ScrH * ScrW - 1 Do SaveStack[SaveSP, K] := Scr[K];
  Inc(SaveSP);
End;

Procedure PeekScreen;
Var K : LongInt;
Begin
  If SaveSP <= 0 Then Exit;
  For K := 0 To ScrH * ScrW - 1 Do Scr[K] := SaveStack[SaveSP - 1, K];
End;

Procedure PopScreen;
Begin
  If SaveSP <= 0 Then Exit;
  PeekScreen;
  Dec(SaveSP);
End;

Procedure HideMouse; Forward;
Procedure ShowMouse; Forward;

{ ecrire les cellules changees (VioWrtCellStr), puis le curseur }
Procedure Flush;
Var Y, X, X0, X1, I, Gap, Shape : LongInt; Ci : Array[0..3] Of Word; Hid : Boolean;
Begin
  If TestMode Then Exit;
  Hid := False;
  For Y := 0 To ScrH - 1 Do
  Begin
    X := 0;
    While X < ScrW Do
    Begin
      I := Y * ScrW + X;
      If Scr[I] <> Old[I] Then
      Begin
        X0 := X; X1 := X;
        Gap := 0;
        Inc(X);
        While (X < ScrW) And (Gap < 6) Do
        Begin
          If Scr[Y * ScrW + X] <> Old[Y * ScrW + X] Then
          Begin
            X1 := X; Gap := 0;
          End
          Else Inc(Gap);
          Inc(X);
        End;
        If Not Hid Then
        Begin
          HideMouse;
          Hid := True;
        End;
        Dummy := VioWrtCellStr(LongInt(@Scr[Y * ScrW + X0]), (X1 - X0 + 1) * 2, Y, X0, 0);
        For I := Y * ScrW + X0 To Y * ScrW + X1 Do Old[I] := Scr[I];
        X := X1 + 1;
      End
      Else Inc(X);
    End;
  End;
  If Hid Then ShowMouse;
  If CurOn Then
  Begin
    If CurBig Then Shape := 1 Else Shape := 2;
  End
  Else Shape := 0;
  If (Shape <> OldCurShape) Then
  Begin
    { VIOCURSORINFO : debut, fin, largeur, attribut (-1 : cache) }
    Case Shape Of
      0 : Begin Ci[0] := 0; Ci[1] := 0; Ci[2] := 1; Ci[3] := $FFFF; End;
      1 : Begin Ci[0] := 0; Ci[1] := 15; Ci[2] := 1; Ci[3] := 0; End;
    Else
      Begin Ci[0] := 13; Ci[1] := 14; Ci[2] := 1; Ci[3] := 0; End;
    End;
    Dummy := VioSetCurType(LongInt(@Ci), 0);
    OldCurShape := Shape;
  End;
  If CurOn And ((CurX <> OldCurX) Or (CurY <> OldCurY)) Then
  Begin
    Dummy := VioSetCurPos(CurY, CurX, 0);
    OldCurX := CurX; OldCurY := CurY;
  End;
End;

{ l'ecran physique a ete change par un autre programme : tout reecrire }
Procedure Invalidate;
Var K : LongInt;
Begin
  For K := 0 To MaxRows * MaxCols - 1 Do Old[K] := $FFFF;
  OldCurShape := -1; OldCurX := -1; OldCurY := -1;
End;

{ ecran du programme utilisateur : lecture et restitution }
Procedure SaveUserScreen;
Var Cb, R, C : LongInt;
Begin
  Cb := ScrH * ScrW * 2;
  Dummy := VioReadCellStr(LongInt(@UserScr), LongInt(@Cb), 0, 0, 0);
  R := 0; C := 0;
  Dummy := VioGetCurPos(LongInt(@R), LongInt(@C), 0);
  UserCurX := C; UserCurY := R;
  UserValid := True;
End;

Procedure ShowUserScreen;
Var Ci : Array[0..3] Of Word; K : LongInt;
Begin
  If Not UserValid Then
    For K := 0 To ScrH * ScrW - 1 Do UserScr[K] := $0720;
  Dummy := VioWrtCellStr(LongInt(@UserScr), ScrH * ScrW * 2, 0, 0, 0);
  Ci[0] := 13; Ci[1] := 14; Ci[2] := 1; Ci[3] := 0;
  Dummy := VioSetCurType(LongInt(@Ci), 0);
  Dummy := VioSetCurPos(UserCurY, UserCurX, 0);
  Invalidate;
End;

{ ==================================================================== }
{ Partie 4 - Clavier, souris et evenements                             }
{ ==================================================================== }

Procedure HideMouse;
Var R : Array[0..3] Of Word;
Begin
  If MouH = 0 Then Exit;
  R[0] := 0; R[1] := 0; R[2] := ScrH; R[3] := ScrW;
  Dummy := MouRemovePtr(LongInt(@R), MouH);
End;

Procedure ShowMouse;
Begin
  If MouH <> 0 Then Dummy := MouDrawPtr(MouH);
End;

Procedure PushEv(Var E : TEvent);
Begin
  If NPend < 16 Then
  Begin
    PendEv[NPend] := E;
    Inc(NPend);
  End;
End;

Function PopEv(Var E : TEvent) : Boolean;
Var K : LongInt;
Begin
  PopEv := False;
  If NPend = 0 Then Exit;
  E := PendEv[0];
  For K := 1 To NPend - 1 Do PendEv[K - 1] := PendEv[K];
  Dec(NPend);
  PopEv := True;
End;

{ touche : KbdCharIn sans attente ; dans une fenetre OS/2, la file des
  touches de la console de PMVIOP (WinConsoleReadKeyEvent), qui garde
  Ctrl, Maj et Alt avec les touches de fonction et de deplacement (la
  file de KbdCharIn de la session ne les rend pas) }
Function PollKey(Var E : TEvent) : Boolean;
Var Ch, Sc, St : LongInt;
Begin
  PollKey := False;
  FillChar(KI, SizeOf(KI), 0);
  If (Hcon <> 0) And (ConKbd = 0) And Not TestMode Then
    If WinConsoleOpenKbd(Hcon) = 0 Then ConKbd := 1;
  If (Hcon <> 0) And (ConKbd <> 0) Then
  Begin
    { la meme touche arrive aussi a KbdCharIn : ecartee }
    While KbdCharIn(LongInt(@KI), 1, 0) = 0 Do
    Begin
      If (KI[2] And $40) = 0 Then Break;
      FillChar(KI, SizeOf(KI), 0);
    End;
    FillChar(KI, SizeOf(KI), 0);
    If WinConsoleReadKeyEvent(Hcon, LongInt(@KI), 0) <> 0 Then Exit;
    St := (KI[4] Or (KI[5] Shl 8)) And $0E;
  End
  Else
  Begin
    If KbdCharIn(LongInt(@KI), 1, 0) <> 0 Then Exit;
    St := KI[4] Or (KI[5] Shl 8);
  End;
  LastShift := St;
  If (KI[2] And $40) = 0 Then Exit;
  Ch := KI[0]; Sc := KI[1];
  E.What := evKey;
  E.Shift := St;
  E.Dbl := False;
  If ((KI[2] And 2) <> 0) Or (((Ch = 0) Or (Ch = $E0)) And (Sc <> 0) And (Sc <> $E0)) Then
  Begin
    { fenetre OS/2 (PMVIOP) : code de balayage de la touche seule et etat
      des touches Maj, Ctrl et Alt a part ; on en fait le code du BIOS
      (celui du plein ecran) : Ctrl+F9 = 66h, Alt+F3 = 6Ah, Ctrl+fleche
      gauche = 73h, Alt+1 = 78h... }
    If (Sc >= $3B) And (Sc <= $44) Then
    Begin
      If (St And 8) <> 0 Then Sc := Sc + $2D
      Else If (St And 4) <> 0 Then Sc := Sc + $23
      Else If (St And 3) <> 0 Then Sc := Sc + $19;
    End
    Else If ((St And 4) <> 0) And ((St And 8) = 0) Then
      Case Sc Of
        $4B : Sc := $73;  $4D : Sc := $74;  $4F : Sc := $75;  $51 : Sc := $76;
        $47 : Sc := $77;  $49 : Sc := $84;  $48 : Sc := $8D;  $50 : Sc := $91;
        $52 : Sc := $92;  $53 : Sc := $93;
      End
    Else If ((St And 8) <> 0) And (Sc >= $02) And (Sc <= $0B) Then Sc := Sc + $76;
    E.Key := Sc Shl 8;
  End
  Else If (Ch = 9) And ((St And 3) <> 0) Then E.Key := kbShTab
  Else E.Key := Ch;
  If E.Key = 0 Then Exit;
  PollKey := True;
End;

Procedure MouseEvent(Kind, X, Y, Btn : LongInt);
Var E : TEvent; T : LongInt;
Begin
  E.What := Kind; E.Key := 0; E.Shift := LastShift;
  E.MX := X; E.MY := Y; E.Btn := Btn; E.Dbl := False;
  If MouseReverse And (Btn <> 0) Then E.Btn := 3 - Btn;
  If Kind = evDown Then
  Begin
    T := KTicks;
    If (T - LastClickT < DblSpeed) And (X = LastClickX) And (Y = LastClickY) Then
    Begin
      E.Dbl := True;
      LastClickT := 0;
    End
    Else LastClickT := T;
    LastClickX := X; LastClickY := Y;
  End;
  PushEv(E);
End;

{ souris : console de PMVIOP (fenetre OS/2) ou MOUCALLS (plein ecran) }
Procedure PollMouse;
Var Ev : Array[0..11] Of Byte; Wt, Fs, R, C, B1, B2, N : LongInt;
Begin
  If TestMode Then Exit;
  If (KTicks - HconT > 300) Or (HconT = 0) Then
  Begin
    HconT := KTicks;
    R := ScreenGroupToFPConsole(MySes);
    If R <> Hcon Then
    Begin
      If (Hcon <> 0) And (ConMouAtt <> 0) Then Dummy := WinConsoleDetachMouseUser(Hcon);
      If (Hcon <> 0) And (ConKbd <> 0) Then Dummy := WinConsoleCloseKbd(Hcon);
      ConMouAtt := 0; ConKbd := 0;
      Hcon := R;
    End;
    If Hcon <> 0 Then
    Begin
      If MouH <> 0 Then
      Begin
        Dummy := MouClose(MouH);
        MouH := 0;
      End;
      If ConMouAtt = 0 Then
        If WinConsoleAttachMouseUser(Hcon) = 0 Then ConMouAtt := 1;
    End
    Else If KSes(9, 0, 0) <> 0 Then
    Begin
      If MouH = 0 Then
      Begin
        If MouOpen(0, LongInt(@MouH)) <> 0 Then MouH := 0
        Else Dummy := MouDrawPtr(MouH);
        MouB1 := 0; MouB2 := 0;
      End;
    End
    Else If MouH <> 0 Then
    Begin
      Dummy := MouClose(MouH);
      MouH := 0;
    End;
  End;
  If (Hcon <> 0) And (ConMouAtt <> 0) Then
  Begin
    N := 0;
    While (N < 16) And (WinConsoleReadPointerEvent(Hcon, LongInt(@Ev), 0) = 0) Do
    Begin
      Inc(N);
      Fs := Ev[0] Or (Ev[1] Shl 8);
      R := Ev[6] Or (Ev[7] Shl 8); C := Ev[8] Or (Ev[9] Shl 8);
      If R >= ScrH Then R := ScrH - 1;
      If C >= ScrW Then C := ScrW - 1;
      { la fenetre ne rend pas les relachements : un clic = appui + relachement }
      If (Fs And 4) <> 0 Then
      Begin
        MouseEvent(evDown, C, R, 1);
        MouseEvent(evUp, C, R, 1);
      End
      Else If (Fs And 16) <> 0 Then
      Begin
        MouseEvent(evDown, C, R, 2);
        MouseEvent(evUp, C, R, 2);
      End;
      MouLastX := C; MouLastY := R;
    End;
  End
  Else If MouH <> 0 Then
  Begin
    N := 0;
    Repeat
      Inc(N);
      FillChar(Ev, SizeOf(Ev), 0);
      Wt := 0;
      If MouReadEventQue(LongInt(@Ev), LongInt(@Wt), MouH) <> 0 Then Break;
      If (Ev[0] Or Ev[1] Or Ev[2] Or Ev[3] Or Ev[4] Or Ev[5]) = 0 Then Break;
      Fs := Ev[0] Or (Ev[1] Shl 8);
      R := Ev[6] Or (Ev[7] Shl 8); C := Ev[8] Or (Ev[9] Shl 8);
      If R >= ScrH Then R := ScrH - 1;
      If C >= ScrW Then C := ScrW - 1;
      If (Fs And 6) <> 0 Then B1 := 1 Else B1 := 0;
      If (Fs And $18) <> 0 Then B2 := 1 Else B2 := 0;
      If (B1 = 1) And (MouB1 = 0) Then MouseEvent(evDown, C, R, 1)
      Else If (B1 = 0) And (MouB1 = 1) Then MouseEvent(evUp, C, R, 1)
      Else If (B1 = 1) And ((C <> MouLastX) Or (R <> MouLastY)) Then MouseEvent(evMove, C, R, 1);
      If (B2 = 1) And (MouB2 = 0) Then MouseEvent(evDown, C, R, 2)
      Else If (B2 = 0) And (MouB2 = 1) Then MouseEvent(evUp, C, R, 2);
      MouB1 := B1; MouB2 := B2;
      MouLastX := C; MouLastY := R;
    Until N >= 32;
  End;
End;

Procedure Idle; Forward;

{ evenement suivant (attente) }
Procedure GetEvent(Var E : TEvent);
Var N : LongInt;
Begin
  E.What := evNone; E.Key := 0; E.Shift := 0; E.Dbl := False; E.Btn := 0;
  N := 0;
  Repeat
    If PopEv(E) Then Exit;
    If PollKey(E) Then Exit;
    PollMouse;
    If PopEv(E) Then Exit;
    Inc(N);
    If N Mod 20 = 0 Then Idle;
    Dummy := DosSleep(10);
  Until False;
End;

{ evenement sans attente : vrai s'il y en a un }
Function PeekEvent(Var E : TEvent) : Boolean;
Begin
  PeekEvent := True;
  E.What := evNone;
  If PopEv(E) Then Exit;
  If PollKey(E) Then Exit;
  PollMouse;
  If PopEv(E) Then Exit;
  PeekEvent := False;
End;

{ attendre une touche ou un clic }
Procedure WaitAny;
Var E : TEvent;
Begin
  Repeat
    GetEvent(E);
  Until (E.What = evKey) Or (E.What = evDown);
End;

Function ShiftDown(Var E : TEvent) : Boolean;
Begin
  ShiftDown := (E.Shift And 3) <> 0;
End;

Function CtrlDown(Var E : TEvent) : Boolean;
Begin
  CtrlDown := (E.Shift And 4) <> 0;
End;

{ code Alt+lettre -> lettre }
Function AltLetter(K : LongInt) : Char;
Const Row1 : String[10] = 'QWERTYUIOP'; Row2 : String[9] = 'ASDFGHJKL'; Row3 : String[7] = 'ZXCVBNM';
Var Sc : LongInt;
Begin
  AltLetter := #0;
  If (K And 255) <> 0 Then Exit;
  Sc := K Shr 8;
  If (Sc >= $10) And (Sc <= $19) Then AltLetter := Row1[Sc - $10 + 1]
  Else If (Sc >= $1E) And (Sc <= $26) Then AltLetter := Row2[Sc - $1E + 1]
  Else If (Sc >= $2C) And (Sc <= $32) Then AltLetter := Row3[Sc - $2C + 1];
End;

{ ==================================================================== }
{ Partie 5 - Textes en memoire (lignes dans le tas)                    }
{ ==================================================================== }
{ Un texte (TText) est un tableau d'adresses (bloc du tas agrandi par
  doublement) ; chaque ligne est une chaine Pascal dans son propre bloc,
  de capacite arrondie a 16 octets (une ligne qui grandit change de bloc
  seulement quand elle depasse sa capacite). Inserer ou supprimer une
  ligne deplace les adresses (Move gere le chevauchement). Il n'y a pas
  d'autre limite que la memoire (programme OS/2 32 bits). }

Function MemAlloc(Size : LongInt) : LongInt;
Var P : Pointer;
Begin
  GetMem(P, Size);
  MemAlloc := LongInt(P);
End;

Procedure MemFree(A, Size : LongInt);
Var P : Pointer;
Begin
  If A = 0 Then Exit;
  P := Pointer(A);
  FreeMem(P, Size);
End;

Function LineCap(Len : LongInt) : LongInt;
Begin
  LineCap := ((Len + 1 + 15) Div 16) * 16;
End;

Function LineNew(Const S : String) : LongInt;
Var A : LongInt; P : PStr;
Begin
  A := MemAlloc(LineCap(Length(S)));
  P := Pointer(A);
  P^ := S;
  LineNew := A;
End;

Procedure TxInit(Var T : TText);
Begin
  T.A := 0; T.N := 0; T.Cap := 0;
End;

Procedure TxNeed(Var T : TText; Need : LongInt);
Var NC, NA : LongInt;
Begin
  If Need <= T.Cap Then Exit;
  NC := T.Cap * 2;
  If NC < 64 Then NC := 64;
  While NC < Need Do NC := NC * 2;
  NA := MemAlloc(NC * 4);
  If T.N > 0 Then Move(PByte(T.A)^, PByte(NA)^, T.N * 4);
  If T.A <> 0 Then MemFree(T.A, T.Cap * 4);
  T.A := NA; T.Cap := NC;
End;

Function TxGet(Var T : TText; I : LongInt) : String;
Var P : PStr;
Begin
  If (I < 0) Or (I >= T.N) Then TxGet := ''
  Else
  Begin
    P := Pointer(RdL(T.A + I * 4));
    TxGet := P^;
  End;
End;

Function TxLen(Var T : TText; I : LongInt) : LongInt;
Begin
  If (I < 0) Or (I >= T.N) Then TxLen := 0
  Else TxLen := RdB(RdL(T.A + I * 4));
End;

Procedure TxSet(Var T : TText; I : LongInt; Const S : String);
Var A, OL : LongInt; P : PStr;
Begin
  If (I < 0) Or (I >= T.N) Then Exit;
  A := RdL(T.A + I * 4);
  OL := RdB(A);
  If LineCap(OL) <> LineCap(Length(S)) Then
  Begin
    MemFree(A, LineCap(OL));
    A := LineNew(S);
    WrL(T.A + I * 4, A);
  End
  Else
  Begin
    P := Pointer(A);
    P^ := S;
  End;
End;

Procedure TxIns(Var T : TText; I : LongInt; Const S : String);
Begin
  If I < 0 Then I := 0;
  If I > T.N Then I := T.N;
  TxNeed(T, T.N + 1);
  If I < T.N Then Move(PByte(T.A + I * 4)^, PByte(T.A + I * 4 + 4)^, (T.N - I) * 4);
  WrL(T.A + I * 4, LineNew(S));
  Inc(T.N);
End;

Procedure TxAdd(Var T : TText; Const S : String);
Begin
  TxIns(T, T.N, S);
End;

Procedure TxDel(Var T : TText; I : LongInt);
Var A : LongInt;
Begin
  If (I < 0) Or (I >= T.N) Then Exit;
  A := RdL(T.A + I * 4);
  MemFree(A, LineCap(RdB(A)));
  If I < T.N - 1 Then Move(PByte(T.A + I * 4 + 4)^, PByte(T.A + I * 4)^, (T.N - 1 - I) * 4);
  Dec(T.N);
End;

Procedure TxClear(Var T : TText);
Var I, A : LongInt;
Begin
  For I := 0 To T.N - 1 Do
  Begin
    A := RdL(T.A + I * 4);
    MemFree(A, LineCap(RdB(A)));
  End;
  If T.A <> 0 Then MemFree(T.A, T.Cap * 4);
  TxInit(T);
End;

Procedure TxCopy(Var Src, Dst : TText);
Var I : LongInt;
Begin
  TxClear(Dst);
  TxNeed(Dst, Src.N);
  For I := 0 To Src.N - 1 Do TxAdd(Dst, TxGet(Src, I));
End;

{ ==================================================================== }
{ Partie 6 - Documents, annulation, operations de base                 }
{ ==================================================================== }

Type
  PUndo = ^TUndo;

Function DLine(D, I : LongInt) : String;
Begin
  DLine := TxGet(Docs[D].T, I);
End;

Function DLen(D, I : LongInt) : LongInt;
Begin
  DLen := TxLen(Docs[D].T, I);
End;

Function DN(D : LongInt) : LongInt;
Begin
  DN := Docs[D].T.N;
End;

Function PosLess(L1, C1, L2, C2 : LongInt) : Boolean;
Begin
  PosLess := (L1 < L2) Or ((L1 = L2) And (C1 < C2));
End;

Function UndoAt(D, I : LongInt) : PUndo;
Begin
  UndoAt := Pointer(Docs[D].UA + I * SizeOf(TUndo));
End;

Procedure UndoFreeRec(D, I : LongInt);
Var U : PUndo;
Begin
  U := UndoAt(D, I);
  TxClear(U^.T);
End;

Procedure UndoClear(D : LongInt);
Var I : LongInt;
Begin
  For I := 0 To Docs[D].UN - 1 Do UndoFreeRec(D, I);
  Docs[D].UN := 0; Docs[D].UPos := 0; Docs[D].SaveUPos := 0;
End;

Procedure DocInit(D : LongInt);
Var K : LongInt;
Begin
  Docs[D].Used := True;
  Docs[D].FileName := '';
  Docs[D].NoName := '';
  TxInit(Docs[D].T);
  TxAdd(Docs[D].T, '');
  Docs[D].CL := 0; Docs[D].CC := 0; Docs[D].TopL := 0; Docs[D].LeftC := 0;
  Docs[D].BBL := 0; Docs[D].BBC := 0; Docs[D].BEL := 0; Docs[D].BEC := 0;
  Docs[D].BHidden := True;
  Docs[D].Modified := False;
  If Docs[D].UA = 0 Then
  Begin
    Docs[D].UCap := 64;
    Docs[D].UA := MemAlloc(Docs[D].UCap * SizeOf(TUndo));
  End;
  Docs[D].UN := 0; Docs[D].UPos := 0; Docs[D].SaveUPos := 0;
  Docs[D].ErrLine := -1;
  For K := 0 To 9 Do Docs[D].Marks[K] := -1;
  Docs[D].LastPosL := 0; Docs[D].LastPosC := 0;
  Docs[D].SelActive := False;
End;

Procedure DocFree(D : LongInt);
Begin
  UndoClear(D);
  TxClear(Docs[D].T);
  Docs[D].Used := False;
End;

Function DocTitle(D : LongInt) : String;
Begin
  If D = 0 Then DocTitle := Acc('Presse-papiers')
  Else If Docs[D].FileName = '' Then DocTitle := Docs[D].NoName
  Else DocTitle := Docs[D].FileName;
End;

{ ajustement d'une position apres insertion (L,C)-(EL,EC) }
Procedure AdjIns(Var PL, PC : LongInt; L, C, EL, EC : LongInt);
Begin
  If PosLess(PL, PC, L, C) Then Exit;
  If PL = L Then PC := PC - C + EC;
  PL := PL + (EL - L);
End;

{ ajustement d'une position apres suppression (L1,C1)-(L2,C2) }
Procedure AdjDel(Var PL, PC : LongInt; L1, C1, L2, C2 : LongInt);
Begin
  If PosLess(PL, PC, L1, C1) Then Exit;
  If PosLess(PL, PC, L2, C2) Then
  Begin
    PL := L1; PC := C1;
    Exit;
  End;
  If PL = L2 Then PC := PC - C2 + C1;
  PL := PL - (L2 - L1);
End;

Procedure AdjustLines(D, AtLine, Delta : LongInt); Forward;
Procedure SynDirty(D, L : LongInt); Forward;

Procedure AdjAllIns(D, L, C, EL, EC : LongInt);
Var K, ML, MC : LongInt;
Begin
  AdjIns(Docs[D].BBL, Docs[D].BBC, L, C, EL, EC);
  AdjIns(Docs[D].BEL, Docs[D].BEC, L, C, EL, EC);
  For K := 0 To 9 Do
    If Docs[D].Marks[K] >= 0 Then
    Begin
      ML := Docs[D].Marks[K] Shr 16; MC := Docs[D].Marks[K] And $FFFF;
      AdjIns(ML, MC, L, C, EL, EC);
      Docs[D].Marks[K] := (ML Shl 16) Or (MC And $FFFF);
    End;
  If EL > L Then AdjustLines(D, L + 1, EL - L);
End;

Procedure AdjAllDel(D, L1, C1, L2, C2 : LongInt);
Var K, ML, MC : LongInt;
Begin
  AdjDel(Docs[D].BBL, Docs[D].BBC, L1, C1, L2, C2);
  AdjDel(Docs[D].BEL, Docs[D].BEC, L1, C1, L2, C2);
  For K := 0 To 9 Do
    If Docs[D].Marks[K] >= 0 Then
    Begin
      ML := Docs[D].Marks[K] Shr 16; MC := Docs[D].Marks[K] And $FFFF;
      AdjDel(ML, MC, L1, C1, L2, C2);
      Docs[D].Marks[K] := (ML Shl 16) Or (MC And $FFFF);
    End;
  If L2 > L1 Then AdjustLines(D, L1 + 1, -(L2 - L1));
End;

{ fin du texte T insere en (L, C) }
Procedure TextEnd(Var T : TText; L, C : LongInt; Var EL, EC : LongInt);
Begin
  If T.N <= 1 Then
  Begin
    EL := L; EC := C + TxLen(T, 0);
  End
  Else
  Begin
    EL := L + T.N - 1; EC := TxLen(T, T.N - 1);
  End;
End;

{ insertion sans annulation ; faux si une ligne depasserait 255 caracteres }
Function InsRaw(D, L, C : LongInt; Var T : TText) : Boolean;
Var S, Head, Tail : String; K, EL, EC : LongInt;
Begin
  InsRaw := False;
  If T.N = 0 Then
  Begin
    InsRaw := True;
    Exit;
  End;
  S := DLine(D, L);
  If C > Length(S) Then C := Length(S);
  Head := Copy(S, 1, C); Tail := Copy(S, C + 1, 255);
  If T.N = 1 Then
  Begin
    If Length(Head) + TxLen(T, 0) + Length(Tail) > MaxLineLen Then Exit;
    TxSet(Docs[D].T, L, Head + TxGet(T, 0) + Tail);
  End
  Else
  Begin
    If (Length(Head) + TxLen(T, 0) > MaxLineLen) Or (TxLen(T, T.N - 1) + Length(Tail) > MaxLineLen) Then Exit;
    TxSet(Docs[D].T, L, Head + TxGet(T, 0));
    TxNeed(Docs[D].T, Docs[D].T.N + T.N);
    For K := 1 To T.N - 2 Do TxIns(Docs[D].T, L + K, TxGet(T, K));
    TxIns(Docs[D].T, L + T.N - 1, TxGet(T, T.N - 1) + Tail);
  End;
  TextEnd(T, L, C, EL, EC);
  SynDirty(D, L);
  Inc(DocEdits[D]);
  AdjAllIns(D, L, C, EL, EC);
  Docs[D].Modified := True;
  InsRaw := True;
End;

{ texte de (L1,C1) a (L2,C2) (fin exclue) }
Procedure GetRange(D, L1, C1, L2, C2 : LongInt; Var T : TText);
Var K : LongInt; S : String;
Begin
  TxClear(T);
  If L1 = L2 Then
  Begin
    S := DLine(D, L1);
    TxAdd(T, Copy(S, C1 + 1, C2 - C1));
    Exit;
  End;
  S := DLine(D, L1);
  TxAdd(T, Copy(S, C1 + 1, 255));
  For K := L1 + 1 To L2 - 1 Do TxAdd(T, DLine(D, K));
  S := DLine(D, L2);
  TxAdd(T, Copy(S, 1, C2));
End;

{ suppression sans annulation ; faux si la ligne jointe serait trop longue }
Function DelRaw(D, L1, C1, L2, C2 : LongInt) : Boolean;
Var S, S2 : String; K : LongInt;
Begin
  DelRaw := False;
  If L1 = L2 Then
  Begin
    S := DLine(D, L1);
    If C1 < Length(S) Then Delete(S, C1 + 1, C2 - C1);
    TxSet(Docs[D].T, L1, S);
  End
  Else
  Begin
    S := Copy(DLine(D, L1), 1, C1);
    S2 := Copy(DLine(D, L2), C2 + 1, 255);
    If Length(S) + Length(S2) > MaxLineLen Then Exit;
    TxSet(Docs[D].T, L1, S + S2);
    For K := L2 DownTo L1 + 1 Do TxDel(Docs[D].T, K);
  End;
  SynDirty(D, L1);
  Inc(DocEdits[D]);
  AdjAllDel(D, L1, C1, L2, C2);
  Docs[D].Modified := True;
  DelRaw := True;
End;

Procedure UndoNeed(D : LongInt);
Var NA, NC : LongInt;
Begin
  If Docs[D].UN < Docs[D].UCap Then Exit;
  NC := Docs[D].UCap * 2;
  NA := MemAlloc(NC * SizeOf(TUndo));
  Move(PByte(Docs[D].UA)^, PByte(NA)^, Docs[D].UN * SizeOf(TUndo));
  MemFree(Docs[D].UA, Docs[D].UCap * SizeOf(TUndo));
  Docs[D].UA := NA; Docs[D].UCap := NC;
End;

{ enregistrer une operation (le texte T est copie) }
Procedure UndoAdd(D, Op, L, C : LongInt; Var T : TText; Typing : Boolean);
Var U : PUndo; I : LongInt; S : String;
Begin
  { les operations retablissables sont perdues }
  For I := Docs[D].UPos To Docs[D].UN - 1 Do UndoFreeRec(D, I);
  Docs[D].UN := Docs[D].UPos;
  If Docs[D].SaveUPos > Docs[D].UN Then Docs[D].SaveUPos := -1;
  { frappe : ajoutee a l'operation precedente }
  If Typing And OptGroupUndo And (Docs[D].UN > 0) And (T.N = 1) Then
  Begin
    U := UndoAt(D, Docs[D].UN - 1);
    If (U^.Op = 1) And U^.Typing And (U^.T.N = 1) And (U^.L = L) And (U^.C + TxLen(U^.T, 0) = C) And
       (Docs[D].SaveUPos <> Docs[D].UN) Then
    Begin
      S := TxGet(U^.T, 0) + TxGet(T, 0);
      If Length(S) < 200 Then
      Begin
        TxSet(U^.T, 0, S);
        Exit;
      End;
    End;
  End;
  If Docs[D].UN >= MaxUndo Then
  Begin
    UndoFreeRec(D, 0);
    Move(PByte(Docs[D].UA + SizeOf(TUndo))^, PByte(Docs[D].UA)^, (Docs[D].UN - 1) * SizeOf(TUndo));
    Dec(Docs[D].UN);
    If Docs[D].SaveUPos > 0 Then Dec(Docs[D].SaveUPos) Else Docs[D].SaveUPos := -1;
  End;
  UndoNeed(D);
  U := UndoAt(D, Docs[D].UN);
  U^.Op := Op; U^.L := L; U^.C := C;
  TxInit(U^.T);
  TxCopy(T, U^.T);
  U^.CurL := Docs[D].CL; U^.CurC := Docs[D].CC;
  U^.Group := UndoGroup;
  U^.Typing := Typing;
  Inc(Docs[D].UN);
  Docs[D].UPos := Docs[D].UN;
End;

{ insertion enregistree (complete la ligne par des espaces si le
  curseur est au-dela de sa fin) }
Function InsText(D, L, C : LongInt; Var T : TText; Typing : Boolean) : Boolean;
Var Pad : TText; N : LongInt;
Begin
  InsText := False;
  N := DLen(D, L);
  If C > N Then
  Begin
    TxInit(Pad);
    TxAdd(Pad, Spaces(C - N));
    If Not InsRaw(D, L, N, Pad) Then
    Begin
      TxClear(Pad);
      Exit;
    End;
    UndoAdd(D, 1, L, N, Pad, Typing);
    TxClear(Pad);
  End;
  If Not InsRaw(D, L, C, T) Then Exit;
  UndoAdd(D, 1, L, C, T, Typing);
  InsText := True;
End;

Function InsStr(D, L, C : LongInt; S : String; Typing : Boolean) : Boolean;
Var T : TText;
Begin
  TxInit(T);
  TxAdd(T, S);
  InsStr := InsText(D, L, C, T, Typing);
  TxClear(T);
End;

{ coupure de ligne en (L, C) }
Function InsBreak(D, L, C : LongInt) : Boolean;
Var T : TText;
Begin
  TxInit(T);
  TxAdd(T, ''); TxAdd(T, '');
  If C > DLen(D, L) Then C := DLen(D, L);
  InsBreak := InsText(D, L, C, T, False);
  TxClear(T);
End;

Function DelText(D, L1, C1, L2, C2 : LongInt) : Boolean;
Var T : TText;
Begin
  DelText := False;
  If C1 > DLen(D, L1) Then C1 := DLen(D, L1);
  If C2 > DLen(D, L2) Then C2 := DLen(D, L2);
  If Not PosLess(L1, C1, L2, C2) Then
  Begin
    DelText := True;
    Exit;
  End;
  TxInit(T);
  GetRange(D, L1, C1, L2, C2, T);
  If DelRaw(D, L1, C1, L2, C2) Then
  Begin
    UndoAdd(D, 2, L1, C1, T, False);
    DelText := True;
  End;
  TxClear(T);
End;

Procedure UpdModified(D : LongInt);
Begin
  Docs[D].Modified := Docs[D].UPos <> Docs[D].SaveUPos;
End;

Function DoUndo(D : LongInt) : Boolean;
Var U : PUndo; G, EL, EC : LongInt;
Begin
  DoUndo := False;
  If Docs[D].UPos = 0 Then Exit;
  G := UndoAt(D, Docs[D].UPos - 1)^.Group;
  While (Docs[D].UPos > 0) And (UndoAt(D, Docs[D].UPos - 1)^.Group = G) Do
  Begin
    U := UndoAt(D, Docs[D].UPos - 1);
    If U^.Op = 1 Then
    Begin
      TextEnd(U^.T, U^.L, U^.C, EL, EC);
      If DelRaw(D, U^.L, U^.C, EL, EC) Then ;
    End
    Else If InsRaw(D, U^.L, U^.C, U^.T) Then ;
    Docs[D].CL := U^.CurL; Docs[D].CC := U^.CurC;
    Dec(Docs[D].UPos);
  End;
  UpdModified(D);
  DoUndo := True;
End;

Function DoRedo(D : LongInt) : Boolean;
Var U : PUndo; G, EL, EC : LongInt;
Begin
  DoRedo := False;
  If Docs[D].UPos >= Docs[D].UN Then Exit;
  G := UndoAt(D, Docs[D].UPos)^.Group;
  While (Docs[D].UPos < Docs[D].UN) And (UndoAt(D, Docs[D].UPos)^.Group = G) Do
  Begin
    U := UndoAt(D, Docs[D].UPos);
    TextEnd(U^.T, U^.L, U^.C, EL, EC);
    If U^.Op = 1 Then
    Begin
      If InsRaw(D, U^.L, U^.C, U^.T) Then ;
      Docs[D].CL := EL; Docs[D].CC := EC;
    End
    Else
    Begin
      If DelRaw(D, U^.L, U^.C, EL, EC) Then ;
      Docs[D].CL := U^.L; Docs[D].CC := U^.C;
    End;
    Inc(Docs[D].UPos);
  End;
  UpdModified(D);
  DoRedo := True;
End;

{ bloc visible et non vide ? }
Function HasBlock(D : LongInt) : Boolean;
Begin
  HasBlock := (Not Docs[D].BHidden) And PosLess(Docs[D].BBL, Docs[D].BBC, Docs[D].BEL, Docs[D].BEC);
End;

Function InBlock(D, L, C : LongInt) : Boolean;
Begin
  InBlock := HasBlock(D) And Not PosLess(L, C, Docs[D].BBL, Docs[D].BBC) And PosLess(L, C, Docs[D].BEL, Docs[D].BEC);
End;

Procedure SetBlock(D, L1, C1, L2, C2 : LongInt);
Var T : LongInt;
Begin
  If PosLess(L2, C2, L1, C1) Then
  Begin
    T := L1; L1 := L2; L2 := T;
    T := C1; C1 := C2; C2 := T;
  End;
  Docs[D].BBL := L1; Docs[D].BBC := C1; Docs[D].BEL := L2; Docs[D].BEC := C2;
  Docs[D].BHidden := False;
End;

{ chargement d'un fichier texte (tabulations gardees ; lignes de plus de
  255 caracteres coupees) ; rend le nombre de lignes coupees, -1 en cas
  d'erreur }
Function LoadText(N : String; Var T : TText) : LongInt;
Var F : File; Buf : Array[0..8191] Of Byte; Got, K, Cut, R : LongInt; S : String; LastCR : Boolean;
Begin
  LoadText := -1;
  Assign(F, N);
  FileMode := 0;
  {$I-} Reset(F, 1); {$I+}
  R := IOResult;
  FileMode := 2;
  If R <> 0 Then Exit;
  TxClear(T);
  S := ''; Cut := 0; LastCR := False;
  Repeat
    Got := 0;
    {$I-} BlockRead(F, Buf, SizeOf(Buf), Got); {$I+}
    If IOResult <> 0 Then Got := 0;
    For K := 0 To Got - 1 Do
    Begin
      Case Buf[K] Of
        13 :
          Begin
            TxAdd(T, S);
            S := '';
            LastCR := True;
          End;
        10 :
          Begin
            If Not LastCR Then
            Begin
              TxAdd(T, S);
              S := '';
            End;
            LastCR := False;
          End;
        26 : LastCR := False;
      Else
        Begin
          LastCR := False;
          If Length(S) >= MaxLineLen Then
          Begin
            TxAdd(T, S);
            S := '';
            Inc(Cut);
          End;
          S := S + Chr(Buf[K]);
        End;
      End;
    End;
  Until Got < SizeOf(Buf);
  Close(F);
  { derniere ligne (vide si le fichier finit par une fin de ligne :
    l'enregistrement la remet) }
  TxAdd(T, S);
  LoadText := Cut;
End;

{ enregistrement (CR LF) ; faux en cas d'erreur }
Function SaveText(N : String; Var T : TText) : Boolean;
Var F : File; Buf : Array[0..8191] Of Byte; P, K, I, R : LongInt; S : String;
Begin
  SaveText := False;
  Assign(F, N);
  {$I-} Rewrite(F, 1); {$I+}
  If IOResult <> 0 Then Exit;
  P := 0;
  For I := 0 To T.N - 1 Do
  Begin
    S := TxGet(T, I);
    If P + Length(S) + 2 > SizeOf(Buf) Then
    Begin
      {$I-} BlockWrite(F, Buf, P); {$I+}
      If IOResult <> 0 Then
      Begin
        Close(F);
        Exit;
      End;
      P := 0;
    End;
    For K := 1 To Length(S) Do
    Begin
      Buf[P] := Ord(S[K]);
      Inc(P);
    End;
    If I < T.N - 1 Then
    Begin
      Buf[P] := 13; Buf[P + 1] := 10;
      P := P + 2;
    End;
  End;
  {$I-} BlockWrite(F, Buf, P); {$I+}
  R := IOResult;
  Close(F);
  If IOResult <> 0 Then R := 1;
  SaveText := R = 0;
End;

{ ==================================================================== }
{ Partie 7 - Fenetres du bureau                                        }
{ ==================================================================== }

Function DeskTop : LongInt;
Begin
  DeskTop := 1;
End;

Function DeskBot : LongInt;
Begin
  DeskBot := ScrH - 2;
End;

Function ActiveWin : LongInt;
Begin
  If NZ = 0 Then ActiveWin := -1 Else ActiveWin := ZOrd[NZ - 1];
End;

{ document de la fenetre active (fenetre d'edition), -1 sinon }
Function ActiveDoc : LongInt;
Var W : LongInt;
Begin
  ActiveDoc := -1;
  W := ActiveWin;
  If W < 0 Then Exit;
  If Wins[W].Kind = wkEdit Then ActiveDoc := Wins[W].Doc;
End;

{ fenetre d'edition au premier plan la plus haute (hors presse-papiers) }
Function TopEditWin : LongInt;
Var K : LongInt;
Begin
  TopEditWin := -1;
  For K := NZ - 1 DownTo 0 Do
    If (Wins[ZOrd[K]].Kind = wkEdit) And (Wins[ZOrd[K]].Doc <> 0) Then
    Begin
      TopEditWin := ZOrd[K];
      Exit;
    End;
End;

Function WinOfDoc(D : LongInt) : LongInt;
Var K : LongInt;
Begin
  WinOfDoc := -1;
  For K := 0 To MaxWin - 1 Do
    If Wins[K].Used And (Wins[K].Kind = wkEdit) And (Wins[K].Doc = D) Then
    Begin
      WinOfDoc := K;
      Exit;
    End;
End;

Function WinOfKind(Kd : LongInt) : LongInt;
Var K : LongInt;
Begin
  WinOfKind := -1;
  For K := 0 To MaxWin - 1 Do
    If Wins[K].Used And (Wins[K].Kind = Kd) Then
    Begin
      WinOfKind := K;
      Exit;
    End;
End;

Procedure ActivateWin(W : LongInt);
Var K, P : LongInt;
Begin
  If (W < 0) Or Not Wins[W].Used Then Exit;
  P := -1;
  For K := 0 To NZ - 1 Do If ZOrd[K] = W Then P := K;
  If P < 0 Then Exit;
  For K := P To NZ - 2 Do ZOrd[K] := ZOrd[K + 1];
  ZOrd[NZ - 1] := W;
End;

Function FreeNum : LongInt;
Var N, K : LongInt; Taken : Boolean;
Begin
  N := 1;
  Repeat
    Taken := False;
    For K := 0 To MaxWin - 1 Do
      If Wins[K].Used And (Wins[K].Num = N) Then Taken := True;
    If Not Taken Then
    Begin
      FreeNum := N;
      Exit;
    End;
    Inc(N);
  Until N > 99;
  FreeNum := 0;
End;

Function NewWin(Kind, D, X1, Y1, X2, Y2 : LongInt) : LongInt;
Var W : LongInt;
Begin
  NewWin := -1;
  W := 0;
  While (W < MaxWin) And Wins[W].Used Do Inc(W);
  If W >= MaxWin Then Exit;
  Wins[W].Used := True;
  Wins[W].Kind := Kind;
  Wins[W].Num := FreeNum;
  Wins[W].X1 := X1; Wins[W].Y1 := Y1; Wins[W].X2 := X2; Wins[W].Y2 := Y2;
  Wins[W].Zoomed := False;
  Wins[W].Doc := D;
  Wins[W].TopL := 0; Wins[W].LeftC := 0; Wins[W].Sel := 0;
  ZOrd[NZ] := W;
  Inc(NZ);
  NewWin := W;
End;

Procedure CloseWinRaw(W : LongInt);
Var K, P : LongInt;
Begin
  If (W < 0) Or Not Wins[W].Used Then Exit;
  P := -1;
  For K := 0 To NZ - 1 Do If ZOrd[K] = W Then P := K;
  If P >= 0 Then
  Begin
    For K := P To NZ - 2 Do ZOrd[K] := ZOrd[K + 1];
    Dec(NZ);
  End;
  Wins[W].Used := False;
  If W = HelpWin Then HelpWin := -1;
End;

Procedure ZoomWin(W : LongInt);
Begin
  If W < 0 Then Exit;
  If Wins[W].Zoomed Then
  Begin
    Wins[W].X1 := Wins[W].SX1; Wins[W].Y1 := Wins[W].SY1;
    Wins[W].X2 := Wins[W].SX2; Wins[W].Y2 := Wins[W].SY2;
    Wins[W].Zoomed := False;
  End
  Else
  Begin
    Wins[W].SX1 := Wins[W].X1; Wins[W].SY1 := Wins[W].Y1;
    Wins[W].SX2 := Wins[W].X2; Wins[W].SY2 := Wins[W].Y2;
    Wins[W].X1 := 0; Wins[W].Y1 := DeskTop; Wins[W].X2 := ScrW - 1; Wins[W].Y2 := DeskBot;
    Wins[W].Zoomed := True;
  End;
End;

{ fenetres que l'on peut disposer (Mosaique, Cascade) : toutes sauf l'aide }
Procedure TileWins;
Var L : Array[0..MaxWin - 1] Of LongInt; N, K, Cols, Rows, R, C, X1, Y1, X2, Y2, H, W, Wd, Ht : LongInt;
Begin
  N := 0;
  For K := 0 To NZ - 1 Do
    If Wins[ZOrd[K]].Kind <> wkHelp Then
    Begin
      L[N] := ZOrd[K];
      Inc(N);
    End;
  If N = 0 Then Exit;
  Cols := 1;
  While Cols * Cols < N Do Inc(Cols);
  Rows := (N + Cols - 1) Div Cols;
  { plus de colonnes que de lignes : comme TP7, en hauteur d'abord }
  If Cols > Rows Then
  Begin
    K := Cols; Cols := Rows; Rows := K;
  End;
  Wd := ScrW; Ht := DeskBot - DeskTop + 1;
  For K := 0 To N - 1 Do
  Begin
    C := K Div Rows; R := K Mod Rows;
    H := Rows;
    If C = Cols - 1 Then H := N - C * Rows;
    If H < 1 Then H := 1;
    X1 := (C * Wd) Div Cols; X2 := ((C + 1) * Wd) Div Cols - 1;
    Y1 := DeskTop + (R * Ht) Div H; Y2 := DeskTop + ((R + 1) * Ht) Div H - 1;
    If R >= H Then Continue;
    W := L[K];
    Wins[W].X1 := X1; Wins[W].Y1 := Y1; Wins[W].X2 := X2; Wins[W].Y2 := Y2;
    Wins[W].Zoomed := False;
  End;
End;

Procedure CascadeWins;
Var K, W, N, I : LongInt;
Begin
  N := 0;
  For K := 0 To NZ - 1 Do If Wins[ZOrd[K]].Kind <> wkHelp Then Inc(N);
  I := 0;
  For K := 0 To NZ - 1 Do
  Begin
    W := ZOrd[K];
    If Wins[W].Kind = wkHelp Then Continue;
    Wins[W].X1 := MinI(I, 40); Wins[W].Y1 := DeskTop + MinI(I, DeskBot - DeskTop - 6);
    Wins[W].X2 := ScrW - 1; Wins[W].Y2 := DeskBot;
    Wins[W].Zoomed := False;
    Inc(I);
  End;
End;

{ ==================================================================== }
{ Partie 8 - Dessin de l'editeur (coloration syntaxique)               }
{ ==================================================================== }

Const
  NRes = 52;
  ResWords : Array[1..NRes] Of String[14] = (
    'AND', 'ASM', 'ARRAY', 'BEGIN', 'CASE', 'CONST', 'CONSTRUCTOR', 'DESTRUCTOR',
    'DIV', 'DO', 'DOWNTO', 'ELSE', 'END', 'EXPORTS', 'FILE', 'FOR', 'FUNCTION',
    'GOTO', 'IF', 'IMPLEMENTATION', 'IN', 'INHERITED', 'INLINE', 'INTERFACE',
    'LABEL', 'LIBRARY', 'MOD', 'NIL', 'NOT', 'OBJECT', 'OF', 'OR', 'PACKED',
    'PROCEDURE', 'PROGRAM', 'RECORD', 'REPEAT', 'SET', 'SHL', 'SHR', 'STRING',
    'THEN', 'TO', 'TYPE', 'UNIT', 'UNTIL', 'USES', 'VAR', 'WHILE', 'WITH', 'XOR',
    'OPERATOR');

Var
  StA, StCap, StValid : Array[0..MaxDoc - 1] Of LongInt;
  LAttr : Array[0..300] Of Byte;

Procedure SynDirty(D, L : LongInt);
Begin
  If L < StValid[D] Then StValid[D] := MaxI(0, L);
End;

Function IsReserved(W : String) : Boolean;
Var K : LongInt;
Begin
  IsReserved := False;
  W := UpStr(W);
  For K := 1 To NRes Do
    If ResWords[K] = W Then
    Begin
      IsReserved := True;
      Exit;
    End;
End;

(* coloration d'une ligne : LAttr[1..Length(S)] ; St : etat au debut puis a
   la fin (0 normal, 1 commentaire entre accolades, 2 commentaire entre
   parentheses-etoiles, 4 directive ; bit 8 : bloc asm) *)
Procedure ColorLine(Const S : String; Var St : LongInt);
Var K, J, Cm, AsmF, A : LongInt; W : String;
Begin
  Cm := St And 255; AsmF := St And 256;
  K := 1;
  While K <= Length(S) Do
  Begin
    If Cm = 1 Then
    Begin
      LAttr[K] := Pal[clSynComment];
      If S[K] = '}' Then Cm := 0;
      Inc(K);
    End
    Else If Cm = 4 Then
    Begin
      LAttr[K] := Pal[clSynDirective];
      If S[K] = '}' Then Cm := 0;
      Inc(K);
    End
    Else If Cm = 2 Then
    Begin
      LAttr[K] := Pal[clSynComment];
      If (S[K] = '*') And (K < Length(S)) And (S[K + 1] = ')') Then
      Begin
        LAttr[K + 1] := Pal[clSynComment];
        Cm := 0;
        Inc(K);
      End;
      Inc(K);
    End
    Else If S[K] = '{' Then
    Begin
      If (K < Length(S)) And (S[K + 1] = '$') Then
      Begin
        Cm := 4;
        LAttr[K] := Pal[clSynDirective];
      End
      Else
      Begin
        Cm := 1;
        LAttr[K] := Pal[clSynComment];
      End;
      Inc(K);
    End
    Else If (S[K] = '(') And (K < Length(S)) And (S[K + 1] = '*') Then
    Begin
      Cm := 2;
      LAttr[K] := Pal[clSynComment]; LAttr[K + 1] := Pal[clSynComment];
      K := K + 2;
    End
    Else If (S[K] = '/') And (K < Length(S)) And (S[K + 1] = '/') Then
    Begin
      For J := K To Length(S) Do LAttr[J] := Pal[clSynComment];
      K := Length(S) + 1;
    End
    Else If (S[K] = '''') Or (S[K] = '#') And (AsmF = 0) Then
    Begin
      If S[K] = '#' Then
      Begin
        LAttr[K] := Pal[clSynString];
        Inc(K);
        If (K <= Length(S)) And (S[K] = '$') Then
        Begin
          LAttr[K] := Pal[clSynString];
          Inc(K);
        End;
        While (K <= Length(S)) And IsIdCh(S[K]) Do
        Begin
          LAttr[K] := Pal[clSynString];
          Inc(K);
        End;
      End
      Else
      Begin
        LAttr[K] := Pal[clSynString];
        Inc(K);
        While (K <= Length(S)) And (S[K] <> '''') Do
        Begin
          LAttr[K] := Pal[clSynString];
          Inc(K);
        End;
        If K <= Length(S) Then
        Begin
          LAttr[K] := Pal[clSynString];
          Inc(K);
        End;
      End;
    End
    Else If IsIdStart(S[K]) Then
    Begin
      J := K;
      W := '';
      While (K <= Length(S)) And IsIdCh(S[K]) Do
      Begin
        W := W + UpCase(S[K]);
        Inc(K);
      End;
      If IsReserved(W) Then
      Begin
        A := Pal[clSynReserved];
        If W = 'ASM' Then AsmF := 256
        Else If (W = 'END') And (AsmF <> 0) Then AsmF := 0;
      End
      Else If AsmF <> 0 Then A := Pal[clSynAsm]
      Else A := Pal[clSynIdent];
      While J < K Do
      Begin
        LAttr[J] := A;
        Inc(J);
      End;
    End
    Else If ((S[K] >= '0') And (S[K] <= '9')) Or ((S[K] = '$') And (AsmF = 0)) Then
    Begin
      LAttr[K] := Pal[clSynNumber];
      Inc(K);
      While (K <= Length(S)) And (IsIdCh(S[K]) Or (S[K] = '.')) Do
      Begin
        If (S[K] = '.') And (K < Length(S)) And (S[K + 1] = '.') Then Break;
        LAttr[K] := Pal[clSynNumber];
        Inc(K);
      End;
    End
    Else
    Begin
      If S[K] = ' ' Then LAttr[K] := Pal[clEdText]
      Else If AsmF <> 0 Then LAttr[K] := Pal[clSynAsm]
      Else LAttr[K] := Pal[clSynSymbol];
      Inc(K);
    End;
  End;
  St := Cm Or AsmF;
End;

{ etat de coloration au debut de la ligne L (cache par document) }
Function SynStateAt(D, L : LongInt) : LongInt;
Var I, St, NC, NA : LongInt;
Begin
  If L <= 0 Then
  Begin
    SynStateAt := 0;
    Exit;
  End;
  If L + 1 > StCap[D] Then
  Begin
    NC := MaxI(1024, StCap[D] * 2);
    While NC < L + 1 Do NC := NC * 2;
    NA := MemAlloc(NC * 2);
    If StA[D] <> 0 Then
    Begin
      Move(PByte(StA[D])^, PByte(NA)^, StCap[D] * 2);
      MemFree(StA[D], StCap[D] * 2);
    End;
    StA[D] := NA; StCap[D] := NC;
  End;
  If StValid[D] < 1 Then
  Begin
    WrB(StA[D], 0); WrB(StA[D] + 1, 0);
    StValid[D] := 1;
  End;
  I := StValid[D];
  While I <= L Do
  Begin
    St := RdB(StA[D] + (I - 1) * 2) Or (RdB(StA[D] + (I - 1) * 2 + 1) Shl 8);
    ColorLine(DLine(D, I - 1), St);
    WrB(StA[D] + I * 2, St And 255); WrB(StA[D] + I * 2 + 1, St Shr 8);
    Inc(I);
  End;
  If I > StValid[D] Then StValid[D] := I;
  SynStateAt := RdB(StA[D] + L * 2) Or (RdB(StA[D] + L * 2 + 1) Shl 8);
End;

Function HiExtOk(D : LongInt) : Boolean;
Var E, M, P : String;
Begin
  HiExtOk := True;
  If Docs[D].FileName = '' Then Exit;
  E := ExtOf(Docs[D].FileName);
  M := UpStr(OptHiExt) + ';';
  While M <> '' Do
  Begin
    P := Copy(M, 1, Pos(';', M) - 1);
    Delete(M, 1, Pos(';', M));
    P := Trim(P);
    If P <> '' Then
      If WildMatch(P, NameOf(Docs[D].FileName)) Then Exit;
  End;
  HiExtOk := False;
End;

Function IsBreakLine(D, L : LongInt) : Boolean;
Var K : LongInt;
Begin
  IsBreakLine := False;
  If Docs[D].FileName = '' Then Exit;
  For K := 0 To NBrk - 1 Do
    If (BrkLine[K] = L + 1) And (BrkFile[K] = Docs[D].FileName) Then
    Begin
      IsBreakLine := True;
      Exit;
    End;
End;

Procedure AdjustLines(D, AtLine, Delta : LongInt);
Var K : LongInt;
Begin
  If Docs[D].ErrLine >= AtLine Then Docs[D].ErrLine := MaxI(AtLine - 1, Docs[D].ErrLine + Delta);
  If Docs[D].FileName = '' Then Exit;
  For K := 0 To NBrk - 1 Do
    If (BrkFile[K] = Docs[D].FileName) And (BrkLine[K] - 1 >= AtLine) Then
      BrkLine[K] := MaxI(AtLine, BrkLine[K] + Delta);
End;

{ ascenseur vertical (colonne X, lignes Y1 a Y2) }
Procedure VScroll(X, Y1, Y2, Pos, Total, At : LongInt);
Var Y, T : LongInt;
Begin
  If Y2 - Y1 < 2 Then Exit;
  PutC(X, Y1, #30, At);
  PutC(X, Y2, #31, At);
  For Y := Y1 + 1 To Y2 - 1 Do PutC(X, Y, #177, At);
  If Total <= 1 Then T := 0 Else T := (Pos * (Y2 - Y1 - 2)) Div (Total - 1);
  If T > Y2 - Y1 - 2 Then T := Y2 - Y1 - 2;
  If T < 0 Then T := 0;
  PutC(X, Y1 + 1 + T, #254, At);
End;

Procedure HScroll(X1, X2, Y, Pos, Total, At : LongInt);
Var X, T : LongInt;
Begin
  If X2 - X1 < 2 Then Exit;
  PutC(X1, Y, #17, At);
  PutC(X2, Y, #16, At);
  For X := X1 + 1 To X2 - 1 Do PutC(X, Y, #177, At);
  If Total <= 1 Then T := 0 Else T := (Pos * (X2 - X1 - 2)) Div (Total - 1);
  If T > X2 - X1 - 2 Then T := X2 - X1 - 2;
  If T < 0 Then T := 0;
  PutC(X1 + 1 + T, Y, #254, At);
End;

{ cadre de fenetre avec cases, titre et numero }
Procedure WinFrame(W : LongInt; Act : Boolean; FA, FAA, IconA : LongInt; T : String);
Var X1, Y1, X2, Y2, A : LongInt; NS : String;
Begin
  X1 := Wins[W].X1; Y1 := Wins[W].Y1; X2 := Wins[W].X2; Y2 := Wins[W].Y2;
  If Act Then A := FAA Else A := FA;
  Frame(X1, Y1, X2, Y2, A, Act);
  { titre : chemin raccourci par la gauche s'il est trop long }
  If Length(T) > X2 - X1 - 14 Then T := '..' + Copy(T, Length(T) - (X2 - X1 - 16) + 1, 255);
  FrameTitle(X1, X2, Y1, T, A);
  If Wins[W].Num > 0 Then
  Begin
    NS := IStr(Wins[W].Num);
    If Act Then PutS(X2 - 5 - Length(NS), Y1, NS, A)
    Else PutS(X2 - 1 - Length(NS), Y1, NS, A);
  End;
  If Act Then
  Begin
    PutC(X1 + 2, Y1, '[', A); PutC(X1 + 3, Y1, #254, IconA); PutC(X1 + 4, Y1, ']', A);
    PutC(X2 - 4, Y1, '[', A);
    If Wins[W].Zoomed Then PutC(X2 - 3, Y1, #18, IconA) Else PutC(X2 - 3, Y1, #24, IconA);
    PutC(X2 - 2, Y1, ']', A);
  End;
End;

Procedure DrawEditWin(W : LongInt; Act : Boolean);
Var X1, Y1, X2, Y2, D, L, Y, X, K, St, Col, A, BL1, BC1, BL2, BC2, Lines : LongInt;
    S, P : String; Syn, Blk : Boolean;
Begin
  X1 := Wins[W].X1; Y1 := Wins[W].Y1; X2 := Wins[W].X2; Y2 := Wins[W].Y2;
  D := Wins[W].Doc;
  WinFrame(W, Act, Pal[clEdFrame], Pal[clEdFrameAct], Pal[clEdIcons], DocTitle(D));
  Lines := Y2 - Y1 - 1;
  Syn := OptSyntax And HiExtOk(D) And (D <> 0);
  Blk := HasBlock(D);
  BL1 := Docs[D].BBL; BC1 := Docs[D].BBC; BL2 := Docs[D].BEL; BC2 := Docs[D].BEC;
  If Syn Then St := SynStateAt(D, Docs[D].TopL) Else St := 0;
  For Y := 0 To Lines - 1 Do
  Begin
    L := Docs[D].TopL + Y;
    If L < DN(D) Then
    Begin
      S := DLine(D, L);
      If Syn Then ColorLine(S, St)
      Else For K := 1 To Length(S) Do LAttr[K] := Pal[clEdText];
    End
    Else S := '';
    For X := 0 To X2 - X1 - 2 Do
    Begin
      Col := Docs[D].LeftC + X;
      If Col < Length(S) Then
      Begin
        A := LAttr[Col + 1];
        If S[Col + 1] = #9 Then PutC(X1 + 1 + X, Y1 + 1 + Y, ' ', A)
        Else PutC(X1 + 1 + X, Y1 + 1 + Y, S[Col + 1], A);
      End
      Else
      Begin
        A := Pal[clEdText];
        PutC(X1 + 1 + X, Y1 + 1 + Y, ' ', A);
      End;
      If L < DN(D) Then
      Begin
        If L = Docs[D].ErrLine Then A := Pal[clEdError]
        Else If IsBreakLine(D, L) Then A := Pal[clEdBreak]
        Else If Blk And InBlock(D, L, Col) Then A := Pal[clEdBlock]
        Else A := -1;
        If A >= 0 Then AttrR(X1 + 1 + X, Y1 + 1 + Y, X1 + 1 + X, Y1 + 1 + Y, A);
      End;
    End;
  End;
  { bas du cadre : modification, ligne:colonne ; ascenseurs }
  If Docs[D].Modified Then PutC(X1 + 2, Y2, '*', Pal[clEdFrameAct])
  Else If Not Act Then PutC(X1 + 2, Y2, #196, Pal[clEdFrame]);
  P := ' ' + IStr(Docs[D].CL + 1) + ':' + IStr(Docs[D].CC + 1) + ' ';
  If Act Then A := Pal[clEdFrameAct] Else A := Pal[clEdFrame];
  If X2 - X1 > 20 Then PutS(X1 + 9 - Length(P) Div 2, Y2, P, A);
  If Act Then
  Begin
    VScroll(X2, Y1 + 1, Y2 - 1, Docs[D].CL, DN(D), Pal[clEdScroll]);
    If X2 - X1 > 24 Then HScroll(X1 + 18, X2 - 2, Y2, Docs[D].LeftC, 256, Pal[clEdScroll]);
    PutC(X2 - 1, Y2, #196, Pal[clEdIcons]); PutC(X2, Y2, #217, Pal[clEdIcons]);
  End;
End;

{ ==================================================================== }
{ Partie 9 - Menus                                                     }
{ ==================================================================== }
{ Barre de 10 menus et sous-menus : elements (libelle avec ~, touche,
  commande, aide de la ligne d'etat, sous-menu, rubrique d'aide). Les
  elements sont grises selon l'etat (CmdEnabled). }

Const
  MaxMI = 160;
  MaxMenu = 14;
  NBar = 10;
  mnEnv = 10;                  { sous-menu Options, Environnement }
  mnLocal = 11;                { menu local de l'editeur (Alt+F10) }

Var
  MTitle : Array[0..MaxMenu - 1] Of String[24];
  MFirst, MCount, MBarX : Array[0..MaxMenu - 1] Of LongInt;
  MIText : Array[0..MaxMI - 1] Of String[44];
  MIKey : Array[0..MaxMI - 1] Of String[12];
  MICmd : Array[0..MaxMI - 1] Of LongInt;
  MISub : Array[0..MaxMI - 1] Of LongInt;
  MIHint : Array[0..MaxMI - 1] Of String[78];
  MIHelp : Array[0..MaxMI - 1] Of String[20];
  NMI, CurMenu : LongInt;

Procedure MBegin(M : LongInt; T : String);
Begin
  CurMenu := M;
  MTitle[M] := Acc(T);
  MFirst[M] := NMI;
  MCount[M] := 0;
End;

Procedure MAdd(T, K : String; Cmd : LongInt; Hint, HelpId : String);
Begin
  If NMI >= MaxMI Then Exit;
  MIText[NMI] := Acc(T);
  MIKey[NMI] := K;
  MICmd[NMI] := Cmd;
  MISub[NMI] := -1;
  MIHint[NMI] := Acc(Hint);
  MIHelp[NMI] := HelpId;
  Inc(NMI);
  Inc(MCount[CurMenu]);
End;

Procedure MSub(T : String; Sub : LongInt; Hint, HelpId : String);
Begin
  MAdd(T, '', 0, Hint, HelpId);
  MISub[NMI - 1] := Sub;
End;

Procedure MSep;
Begin
  MAdd('-', '', 0, '', '');
End;

Procedure BuildMenus;
Var K, X : LongInt;
Begin
  NMI := 0;
  MBegin(0, '~F~ichier');
  MAdd('~N~ouveau', '', cmNew, 'Cr^ee un nouveau fichier dans une nouvelle fen^xtre d''^edition', 'CMD_NOUVEAU');
  MAdd('~O~uvrir...', 'F3', cmOpen, 'Choisit un fichier et l''ouvre dans une fen^xtre d''^edition', 'CMD_OUVRIR');
  MAdd('~E~nregistrer', 'F2', cmSave, 'Enregistre le fichier de la fen^xtre d''^edition active', 'CMD_ENREG');
  MAdd('Enregistrer ~s~ous...', '', cmSaveAs, 'Enregistre le fichier actif sous un autre nom ou ailleurs', 'CMD_ENREG');
  MAdd('~T~out enregistrer', '', cmSaveAll, 'Enregistre tous les fichiers modifi^es', 'CMD_ENREG');
  MSep;
  MAdd('~C~hanger de r^epertoire...', '', cmChDir, 'Choisit un nouveau r^epertoire courant', 'CMD_CHDIR');
  MAdd('~I~mprimer', '', cmPrint, 'Imprime le fichier actif (ou le bloc marqu^e)', 'CMD_IMPRIMER');
  MAdd('Configuration de l''im~p~rimante...', '', cmPrinterSetup, 'Choisit la destination de l''impression', 'CMD_IMPRIMER');
  MAdd('Invite de comman~d~es OS/2', '', cmDosShell, 'Lance CMD.EXE dans cette session ; tapez EXIT pour revenir', 'CMD_SESSION');
  MAdd('~Q~uitter', 'Alt+X', cmQuit, 'Quitte Zero Turbo Pascal', 'CMD_QUITTER');
  MAdd('-', '', -1, '', '');
  For K := 0 To MaxRecent - 1 Do MAdd('', '', cmRecent + K, 'Rouvre ce fichier (ferm^e r^ecemment)', 'CMD_OUVRIR');

  MBegin(1, '~E~dition');
  MAdd('~A~nnuler', 'Alt+RetArr', cmUndo, 'Annule la derni^gre modification', 'CMD_ANNULER');
  MAdd('~R~efaire', '', cmRedo, 'R^etablit la derni^gre modification annul^ee', 'CMD_ANNULER');
  MSep;
  MAdd('Co~u~per', 'Maj+Suppr', cmCut, 'Retire le bloc et le place dans le presse-papiers', 'CMD_PRESSE');
  MAdd('~C~opier', 'Ctrl+Inser', cmCopy, 'Copie le bloc dans le presse-papiers', 'CMD_PRESSE');
  MAdd('Co~l~ler', 'Maj+Inser', cmPaste, 'Ins^gre le bloc du presse-papiers ^a la position du curseur', 'CMD_PRESSE');
  MAdd('~E~ffacer', 'Ctrl+Suppr', cmClear, 'Supprime le bloc sans le copier dans le presse-papiers', 'CMD_PRESSE');
  MSep;
  MAdd('Afficher le ~p~resse-papiers', '', cmShowClip, 'Ouvre la fen^xtre du presse-papiers', 'CMD_PRESSE');

  MBegin(2, 'C~h~ercher');
  MAdd('~C~hercher...', 'Ctrl+Q F', cmFind, 'Cherche un texte', 'CMD_CHERCHER');
  MAdd('~R~emplacer...', 'Ctrl+Q A', cmReplace, 'Cherche un texte et le remplace par un autre', 'CMD_REMPLACER');
  MAdd('Chercher ~e~ncore', 'Ctrl+L', cmSearchAgain, 'R^ep^ete la derni^gre recherche ou le dernier remplacement', 'CMD_CHERCHER');
  MSep;
  MAdd('~A~ller ^a la ligne...', '', cmGotoLine, 'Place le curseur sur une ligne donn^ee par son num^ero', 'CMD_LIGNE');
  MAdd('~D~erni^gre erreur', '', cmLastError, 'Revient ^a la derni^gre erreur du compilateur', 'CMD_ERREUR');
  MAdd('Chercher l''erre~u~r...', '', cmFindError, 'Trouve la proc^edure d''une adresse d''erreur d''ex^ecution', 'CMD_CHERCHERR');
  MAdd('Chercher la ~p~roc^edure...', '', cmFindProc, 'Liste les proc^edures et fonctions du source', 'CMD_PROCEDURE');

  MBegin(3, 'Ex^ecute~r~');
  MAdd('~E~x^ecuter', 'Ctrl+F9', cmRun, 'Compile si n^ecessaire, puis ex^ecute le programme', 'CMD_EXECUTER');
  MAdd('~P~as ^a pas', 'F8', cmStepOver, 'Pas ^a pas dans OS2-Zero Debugger (proc^edures appel^ees en entier)', 'CMD_DEBOGAGE');
  MAdd('~T~racer', 'F7', cmTrace, 'Pas ^a pas dans OS2-Zero Debugger (entre dans les proc^edures)', 'CMD_DEBOGAGE');
  MAdd('~A~ller au curseur', 'F4', cmGotoCursor, 'Ex^ecute jusqu''^a la proc^edure du curseur (OS2-Zero Debugger)', 'CMD_DEBOGAGE');
  MAdd('~R~^einitialiser le programme', 'Ctrl+F2', cmReset, 'Termine la session de d^ebogage', 'CMD_DEBOGAGE');
  MAdd('Param^etre~s~...', '', cmParams, 'Param^etres de la ligne de commande du programme', 'CMD_PARAMETRES');

  MBegin(4, '~C~ompiler');
  MAdd('~C~ompiler', 'Alt+F9', cmCompile, 'Compile le source de la fen^xtre active avec OS2PC', 'CMD_COMPILER');
  MAdd('~M~ake', 'F9', cmMake, 'Compile le fichier principal s''il a chang^e', 'CMD_COMPILER');
  MAdd('~B~uild', '', cmBuild, 'Compile toujours le fichier principal', 'CMD_COMPILER');
  MSep;
  MAdd('~D~estination', '', cmDest, 'Programme ^ecrit sur disque ou en m^emoire (fichier temporaire)', 'CMD_DESTINATION');
  MAdd('C~i~ble...', '', cmTarget, 'Choisit le genre de programme produit par OS2PC', 'CMD_CIBLE');
  MAdd('Fichier ~p~rincipal...', '', cmPrimary, 'Fichier compil^e par Make, Build et Ex^ecuter', 'CMD_PRINCIPAL');
  MAdd('E~f~facer le fichier principal', '', cmClearPrimary, 'Oublie le fichier principal', 'CMD_PRINCIPAL');
  MSep;
  MAdd('~I~nformations...', '', cmInfo, 'R^esultat de la derni^gre compilation et m^emoire', 'CMD_INFO');

  MBegin(5, '~D~^eboguer');
  MAdd('~P~oints d''arr^xt...', '', cmBreakpoints, 'Liste des points d''arr^xt', 'CMD_POINTS');
  MAdd('Pile des ~a~ppels', 'Ctrl+F3', cmCallStack, 'Fen^xtre de la pile des appels', 'CMD_PILE');
  MAdd('~R~egistres', '', cmRegisters, 'Fen^xtre des registres du processeur', 'CMD_PILE');
  MAdd('~E~spions', '', cmWatches, 'Fen^xtre des espions (expressions ^evalu^ees)', 'CMD_ESPIONS');
  MAdd('~S~ortie', '', cmOutput, 'Fen^xtre de la sortie du programme', 'CMD_SORTIE');
  MAdd('^Ecran ~u~tilisateur', 'Alt+F5', cmUserScreen, 'Montre l''^ecran du programme (une touche pour revenir)', 'CMD_SORTIE');
  MSep;
  MAdd('E~v~aluer/modifier...', 'Ctrl+F4', cmEvaluate, '^Evalue une expression', 'CMD_EVALUER');
  MAdd('Ajouter un esp~i~on...', 'Ctrl+F7', cmAddWatch, 'Ajoute une expression ^a la fen^xtre des espions', 'CMD_ESPIONS');
  MAdd('Ajouter un point ~d~''arr^xt...', '', cmAddBreak, 'Ajoute un point d''arr^xt (ligne, condition)', 'CMD_POINTS');

  MBegin(6, 'Ou~t~ils');
  MAdd('~M~essages', '', cmMessages, 'Fen^xtre des messages du compilateur et des outils', 'CMD_MESSAGES');
  MAdd('Aller au ~s~uivant', 'Alt+F8', cmNextMsg, 'Ligne du message suivant', 'CMD_MESSAGES');
  MAdd('Aller au ~p~r^ec^edent', 'Alt+F7', cmPrevMsg, 'Ligne du message pr^ec^edent', 'CMD_MESSAGES');
  MSep;
  MAdd('~G~rep', 'Maj+F2', cmGrep, 'Cherche un motif dans des fichiers (GREP.EXE)', 'CMD_GREP');
  For K := 0 To MaxTool - 1 Do MAdd('', '', cmTool + K, 'Outil configur^e (Options, Outils)', 'CMD_OUTILS');

  MBegin(7, '~O~ptions');
  MAdd('~C~ompilateur...', '', cmOptCompiler, 'Directives et options d''OS2PC', 'OPT_COMPILATEUR');
  MAdd('~M~^emoire...', '', cmOptMemory, 'Taille de la pile et du tas ({$M})', 'OPT_MEMOIRE');
  MAdd('^Editeur de ~l~iens...', '', cmOptLinker, 'Carte .MAP et tampon de l''^editeur de liens', 'OPT_LIENS');
  MAdd('D^e~b~ogueur...', '', cmOptDebugger, 'Informations de d^ebogage et ^ecran utilisateur', 'OPT_DEBOGUEUR');
  MAdd('~R~^epertoires...', '', cmOptDirs, 'R^epertoires des programmes, unit^es et inclusions ; compilateur', 'OPT_REPERTOIRES');
  MAdd('~O~utils...', '', cmOptTools, 'Programmes du menu Outils', 'OPT_OUTILS');
  MSub('~E~nvironnement', mnEnv, 'Pr^ef^erences, ^editeur, souris, d^emarrage, couleurs', 'OPT_ENV');
  MSep;
  MAdd('O~u~vrir...', '', cmOptOpen, 'Lit un fichier de configuration', 'OPT_CONFIG');
  MAdd('Enre~g~istrer TURBO.TP', '', cmOptSave, 'Enregistre la configuration', 'OPT_CONFIG');
  MAdd('Enregistrer ~s~ous...', '', cmOptSaveAs, 'Enregistre la configuration sous un autre nom', 'OPT_CONFIG');

  MBegin(8, 'Fe~n~^xtre');
  MAdd('~M~osa^tque', '', cmTile, 'Dispose les fen^xtres c^ote ^a c^ote', 'CMD_FENETRES');
  MAdd('~C~ascade', '', cmCascade, 'Dispose les fen^xtres en cascade', 'CMD_FENETRES');
  MAdd('~T~out fermer', '', cmCloseAll, 'Ferme toutes les fen^xtres', 'CMD_FENETRES');
  MAdd('~R~afra^ichir l''affichage', '', cmRefresh, 'Redessine l''^ecran', 'CMD_FENETRES');
  MSep;
  MAdd('Taille/~D~^eplacer', 'Ctrl+F5', cmSizeMove, 'D^eplace (fl^eches) ou change la taille (Maj+fl^eches) de la fen^xtre', 'CMD_FENETRES');
  MAdd('~Z~oom', 'F5', cmZoom, 'Agrandit ou r^eduit la fen^xtre active', 'CMD_FENETRES');
  MAdd('~S~uivante', 'F6', cmNext, 'Active la fen^xtre suivante', 'CMD_FENETRES');
  MAdd('~P~r^ec^edente', 'Maj+F6', cmPrev, 'Active la fen^xtre pr^ec^edente', 'CMD_FENETRES');
  MAdd('~F~ermer', 'Alt+F3', cmClose, 'Ferme la fen^xtre active', 'CMD_FENETRES');
  MSep;
  MAdd('~L~iste...', 'Alt+0', cmWinList, 'Liste des fen^xtres ouvertes', 'CMD_FENETRES');

  MBegin(9, '~A~ide');
  MAdd('~S~ommaire', '', cmHelpContents, 'Sommaire de l''aide', 'AIDE');
  MAdd('~I~ndex', 'Maj+F1', cmHelpIndex, 'Index des rubriques de l''aide', 'AIDE');
  MAdd('~R~ubrique', 'Ctrl+F1', cmHelpTopic, 'Aide sur le mot sous le curseur', 'AIDE');
  MAdd('Aide ~p~r^ec^edente', 'Alt+F1', cmHelpPrev, 'Revient ^a la rubrique d''aide pr^ec^edente', 'AIDE');
  MAdd('~U~tiliser l''aide', '', cmHelpUsing, 'Comment se servir de l''aide', 'AIDE');
  MAdd('~F~ichiers d''aide...', '', cmHelpFiles, 'R^ef^erence compl^gte PASCAL.INF (VIEW.EXE)', 'AIDE');
  MSep;
  MAdd('~D~irectives de compilation', '', cmHelpDirectives, 'Les directives {$...} d''OS2PC', 'AIDE');
  MAdd('~M~ots r^eserv^es', '', cmHelpReserved, 'Les mots r^eserv^es du langage Pascal', 'AIDE');
  MAdd('Unit^es s~t~andard', '', cmHelpUnits, 'System, Dos, Crt, Strings...', 'AIDE');
  MAdd('~L~angage Pascal', '', cmHelpLanguage, 'Le langage : types, instructions, proc^edures', 'AIDE');
  MAdd('Messages d''~e~rreur', '', cmHelpErrors, 'Erreurs du compilateur et erreurs d''ex^ecution', 'AIDE');
  MSep;
  MAdd('~A~ propos...', '', cmAbout, 'Zero Turbo Pascal : version et auteur', 'AIDE');

  MBegin(mnEnv, 'Environnement');
  MAdd('~P~r^ef^erences...', '', cmOptPrefs, 'Enregistrement automatique, bureau, ^ecran', 'OPT_ENV');
  MAdd('~E~diteur...', '', cmOptEditor, 'Options de l''^editeur', 'OPT_ENV');
  MAdd('~S~ouris...', '', cmOptMouse, 'Bouton droit, double clic, boutons invers^es', 'OPT_ENV');
  MAdd('~D~^emarrage...', '', cmOptStartup, 'Options lues au d^emarrage', 'OPT_ENV');
  MAdd('~C~ouleurs...', '', cmOptColors, 'Couleurs de l''^ecran', 'OPT_ENV');

  MBegin(mnLocal, 'Local');
  MAdd('Co~u~per', 'Maj+Suppr', cmCut, 'Retire le bloc et le place dans le presse-papiers', 'CMD_PRESSE');
  MAdd('~C~opier', 'Ctrl+Inser', cmCopy, 'Copie le bloc dans le presse-papiers', 'CMD_PRESSE');
  MAdd('Co~l~ler', 'Maj+Inser', cmPaste, 'Ins^gre le bloc du presse-papiers', 'CMD_PRESSE');
  MAdd('Copier l''~e~xemple', '', cmCopyExample, 'Copie les lignes d''exemple de la rubrique d''aide', 'AIDE');
  MSep;
  MAdd('~R~ubrique d''aide', 'Ctrl+F1', cmTopicAt, 'Aide sur le mot sous le curseur', 'AIDE');
  MAdd('~A~ller au curseur', 'F4', cmGotoCursor, 'Ex^ecute jusqu''^a la proc^edure du curseur (OS2-Zero Debugger)', 'CMD_DEBOGAGE');
  MAdd('~P~oint d''arr^xt', 'Ctrl+F8', cmToggleBreak, 'Pose ou retire un point d''arr^xt sur la ligne', 'CMD_POINTS');
  MAdd('^E~v~aluer/modifier...', 'Ctrl+F4', cmEvaluate, '^Evalue une expression', 'CMD_EVALUER');
  MAdd('Ajouter un ~e~spion...', 'Ctrl+F7', cmAddWatch, 'Ajoute une expression aux espions', 'CMD_ESPIONS');
  MAdd('Chercher le ~s~ymbole', '', cmBrowseSym, 'D^eclaration du mot sous le curseur dans le source', 'CMD_CHERCHER');

  X := 1;
  For K := 0 To NBar - 1 Do
  Begin
    MBarX[K] := X;
    X := X + CLen(MTitle[K]) + 1;
  End;
End;

Function CmdEnabled(Cmd : LongInt) : Boolean; Forward;
Function MenuItemText(I : LongInt) : String; Forward;

{ element visible ? (fichiers recents et outils absents : caches) }
Function MIVisible(I : LongInt) : Boolean;
Begin
  MIVisible := MenuItemText(I) <> '';
End;

Function MISelectable(I : LongInt) : Boolean;
Begin
  MISelectable := MIVisible(I) And (MIText[I] <> '-') And ((MISub[I] >= 0) Or CmdEnabled(MICmd[I]));
End;

Procedure DrawBar(Sel : LongInt);
Var K, X : LongInt;
Begin
  FillR(0, 0, ScrW - 1, 0, ' ', Pal[clMenu]);
  For K := 0 To NBar - 1 Do
  Begin
    X := MBarX[K];
    If K = Sel Then
    Begin
      FillR(X - 1, 0, MinI(ScrW - 1, X + CLen(MTitle[K])), 0, ' ', Pal[clMenuSel]);
      PutSH(X, 0, MTitle[K], Pal[clMenuSel], Pal[clMenuSelHot]);
    End
    Else PutSH(X, 0, MTitle[K], Pal[clMenu], Pal[clMenuHot]);
  End;
End;

{ nombre de lignes affichees d'un menu (elements visibles) }
Function MenuRows(M : LongInt) : LongInt;
Var K, N : LongInt;
Begin
  N := 0;
  For K := MFirst[M] To MFirst[M] + MCount[M] - 1 Do If MIVisible(K) Then Inc(N);
  MenuRows := N;
End;

Procedure MenuBox(M, X, Y : LongInt; Var W, H : LongInt);
Var K, L : LongInt;
Begin
  W := 10;
  For K := MFirst[M] To MFirst[M] + MCount[M] - 1 Do
    If MIVisible(K) Then
    Begin
      L := CLen(MenuItemText(K)) + Length(MIKey[K]) + 6;
      If MIKey[K] <> '' Then L := L + 2;
      If MISub[K] >= 0 Then L := L + 2;
      If L > W Then W := L;
    End;
  H := MenuRows(M) + 2;
  { separateur en derniere position (fichiers recents absents) : retire }
End;

Procedure MenuPos(M : LongInt; Var X, Y : LongInt; ParX, ParY : LongInt);
Var W, H : LongInt;
Begin
  MenuBox(M, 0, 0, W, H);
  If M < NBar Then
  Begin
    X := MBarX[M] - 1; Y := 1;
  End
  Else
  Begin
    X := ParX; Y := ParY;
  End;
  If X + W + 1 > ScrW Then X := ScrW - W - 2;
  If X < 0 Then X := 0;
  If Y + H > ScrH - 1 Then Y := MaxI(1, ScrH - 1 - H);
End;

{ dessin d'un menu deroulant ; Sel : element choisi (index global) }
Procedure DrawDrop(M, X, Y, Sel : LongInt);
Var W, H, K, R, A, AH : LongInt; T : String;
Begin
  MenuBox(M, X, Y, W, H);
  FillR(X, Y, X + W - 1, Y + H - 1, ' ', Pal[clMenu]);
  Frame(X, Y, X + W - 1, Y + H - 1, Pal[clMenu], False);
  Shadow(X, Y, X + W - 1, Y + H - 1);
  R := Y + 1;
  For K := MFirst[M] To MFirst[M] + MCount[M] - 1 Do
  Begin
    If Not MIVisible(K) Then Continue;
    T := MenuItemText(K);
    If T = '-' Then
    Begin
      PutC(X, R, #195, Pal[clMenu]);
      FillR(X + 1, R, X + W - 2, R, #196, Pal[clMenu]);
      PutC(X + W - 1, R, #180, Pal[clMenu]);
    End
    Else
    Begin
      If MISelectable(K) Then
      Begin
        If K = Sel Then
        Begin
          A := Pal[clMenuSel]; AH := Pal[clMenuSelHot];
        End
        Else
        Begin
          A := Pal[clMenu]; AH := Pal[clMenuHot];
        End;
      End
      Else
      Begin
        If K = Sel Then A := Pal[clMenuSelDis] Else A := Pal[clMenuDis];
        AH := A;
      End;
      FillR(X + 1, R, X + W - 2, R, ' ', A);
      PutSH(X + 2, R, T, A, AH);
      If MISub[K] >= 0 Then PutC(X + W - 3, R, #16, A)
      Else PutS(X + W - 2 - Length(MIKey[K]) - 1, R, MIKey[K], A);
    End;
    Inc(R);
  End;
End;

{ element sous la ligne R d'un menu affiche en Y ; -1 si aucun }
Function DropItemAt(M, Y, R : LongInt) : LongInt;
Var K, Row : LongInt;
Begin
  DropItemAt := -1;
  Row := Y + 1;
  For K := MFirst[M] To MFirst[M] + MCount[M] - 1 Do
  Begin
    If Not MIVisible(K) Then Continue;
    If Row = R Then
    Begin
      DropItemAt := K;
      Exit;
    End;
    Inc(Row);
  End;
End;

Function DropRowOf(M, Y, I : LongInt) : LongInt;
Var K, Row : LongInt;
Begin
  DropRowOf := Y + 1;
  Row := Y + 1;
  For K := MFirst[M] To MFirst[M] + MCount[M] - 1 Do
  Begin
    If Not MIVisible(K) Then Continue;
    If K = I Then
    Begin
      DropRowOf := Row;
      Exit;
    End;
    Inc(Row);
  End;
End;

Function FirstSel(M : LongInt) : LongInt;
Var K : LongInt;
Begin
  FirstSel := -1;
  For K := MFirst[M] To MFirst[M] + MCount[M] - 1 Do
    If MISelectable(K) Then
    Begin
      FirstSel := K;
      Exit;
    End;
  { aucun element actif : le premier visible (grise) }
  For K := MFirst[M] To MFirst[M] + MCount[M] - 1 Do
    If MIVisible(K) And (MIText[K] <> '-') Then
    Begin
      FirstSel := K;
      Exit;
    End;
End;

Function NextSel(M, I, Dir : LongInt) : LongInt;
Var K, N : LongInt;
Begin
  NextSel := I;
  K := I; N := 0;
  Repeat
    K := K + Dir;
    If K >= MFirst[M] + MCount[M] Then K := MFirst[M];
    If K < MFirst[M] Then K := MFirst[M] + MCount[M] - 1;
    Inc(N);
    If MIVisible(K) And (MIText[K] <> '-') Then
    Begin
      NextSel := K;
      Exit;
    End;
  Until N > MCount[M] + 1;
End;

Procedure DrawStatus; Forward;
Procedure DrawAll; Forward;
Procedure ShowHelpTopic(Id : String); Forward;

{ boucle des menus : Start = menu a ouvrir (-1 : barre seule, premier
  menu en surbrillance) ; rend la commande choisie (0 : aucune) }
Function MenuLoop(Start : LongInt; Dropped : Boolean) : LongInt;
Var Cur, Sel, Sub, SubSel, X, Y, SX, SY, W, H, K, I, R : LongInt;
    E : TEvent; C : Char; Done, ViaBar : Boolean;
Begin
  MenuLoop := 0;
  { F10 : la barre d'abord (Echap dans un menu y revient) ; Alt+lettre ou
    clic : le menu deroule (Echap ferme tout) }
  ViaBar := Not Dropped;
  Cur := Start;
  If Cur < 0 Then Cur := 0;
  Sel := FirstSel(Cur);
  Sub := -1; SubSel := -1;
  InMenu := True;
  PushScreen;
  Done := False;
  Repeat
    PeekScreen;
    DrawBar(Cur);
    X := 0; Y := 0; SX := 0; SY := 0;
    If Dropped Then
    Begin
      MenuPos(Cur, X, Y, 0, 0);
      DrawDrop(Cur, X, Y, Sel);
      If Sub >= 0 Then
      Begin
        MenuBox(Cur, X, Y, W, H);
        MenuPos(Sub, SX, SY, X + W - 4, DropRowOf(Cur, Y, Sel) + 1);
        DrawDrop(Sub, SX, SY, SubSel);
      End;
    End;
    If (Sub >= 0) And (SubSel >= 0) Then MenuHint := MIHint[SubSel]
    Else If Dropped And (Sel >= 0) Then MenuHint := MIHint[Sel]
    Else MenuHint := Acc('Fl^eches : choisir   Entr^ee : ouvrir   ^Echap : fermer');
    DrawStatus;
    CurOn := False;
    Flush;
    GetEvent(E);
    If E.What = evKey Then
    Begin
      C := AltLetter(E.Key);
      If (C <> #0) Then
      Begin
        { Alt+lettre : menu de la barre }
        For K := 0 To NBar - 1 Do
          If HotOf(MTitle[K]) = C Then
          Begin
            Cur := K; Sel := FirstSel(Cur); Sub := -1; Dropped := True;
          End;
        If C = 'S' Then Begin Cur := 2; Sel := FirstSel(Cur); Sub := -1; Dropped := True; End;
        If C = 'W' Then Begin Cur := 8; Sel := FirstSel(Cur); Sub := -1; Dropped := True; End;
        If C = 'X' Then
        Begin
          MenuLoop := cmQuit;
          Done := True;
        End;
      End
      Else
        Case E.Key Of
          kbEsc :
            If Sub >= 0 Then Sub := -1
            Else If Dropped And ViaBar Then Dropped := False
            Else Done := True;
          kbF10, kbCtF10 : Done := True;
          kbLeft :
            If Sub >= 0 Then Sub := -1
            Else
            Begin
              Dec(Cur);
              If Cur < 0 Then Cur := NBar - 1;
              Sel := FirstSel(Cur);
            End;
          kbRight :
            If (Sub < 0) And Dropped And (Sel >= 0) And (MISub[Sel] >= 0) Then
            Begin
              Sub := MISub[Sel]; SubSel := FirstSel(Sub);
            End
            Else
            Begin
              Sub := -1;
              Inc(Cur);
              If Cur >= NBar Then Cur := 0;
              Sel := FirstSel(Cur);
            End;
          kbDown, kbUp :
            If Not Dropped Then
            Begin
              Dropped := True;
              Sel := FirstSel(Cur);
            End
            Else If Sub >= 0 Then
            Begin
              If E.Key = kbDown Then SubSel := NextSel(Sub, SubSel, 1) Else SubSel := NextSel(Sub, SubSel, -1);
            End
            Else If E.Key = kbDown Then Sel := NextSel(Cur, Sel, 1) Else Sel := NextSel(Cur, Sel, -1);
          kbHome :
            If Dropped Then
            Begin
              If Sub >= 0 Then SubSel := FirstSel(Sub) Else Sel := FirstSel(Cur);
            End;
          kbEnd :
            If Dropped Then
            Begin
              If Sub >= 0 Then SubSel := NextSel(Sub, FirstSel(Sub), -1)
              Else Sel := NextSel(Cur, FirstSel(Cur), -1);
            End;
          kbF1 :
            Begin
              If (Sub >= 0) And (SubSel >= 0) Then ShowHelpTopic(MIHelp[SubSel])
              Else If Dropped And (Sel >= 0) Then ShowHelpTopic(MIHelp[Sel])
              Else ShowHelpTopic('MENUS');
              Done := True;
            End;
          kbEnter :
            If Not Dropped Then
            Begin
              Dropped := True;
              Sel := FirstSel(Cur);
            End
            Else If Sub >= 0 Then
            Begin
              If (SubSel >= 0) And MISelectable(SubSel) Then
              Begin
                MenuLoop := MICmd[SubSel];
                Done := True;
              End;
            End
            Else If (Sel >= 0) And MISelectable(Sel) Then
            Begin
              If MISub[Sel] >= 0 Then
              Begin
                Sub := MISub[Sel]; SubSel := FirstSel(Sub);
              End
              Else
              Begin
                MenuLoop := MICmd[Sel];
                Done := True;
              End;
            End;
        Else
          If (E.Key > 32) And (E.Key < 256) Then
          Begin
            C := UpCase(Chr(E.Key));
            If Not Dropped Then
            Begin
              For K := 0 To NBar - 1 Do
                If HotOf(MTitle[K]) = C Then
                Begin
                  Cur := K; Sel := FirstSel(Cur); Dropped := True;
                End;
            End
            Else
            Begin
              If Sub >= 0 Then R := Sub Else R := Cur;
              For K := MFirst[R] To MFirst[R] + MCount[R] - 1 Do
                If MIVisible(K) And (HotOf(MenuItemText(K)) = C) And MISelectable(K) Then
                Begin
                  If MISub[K] >= 0 Then
                  Begin
                    Sel := K; Sub := MISub[K]; SubSel := FirstSel(Sub);
                  End
                  Else
                  Begin
                    MenuLoop := MICmd[K];
                    Done := True;
                  End;
                  Break;
                End;
            End;
          End
          Else If (E.Key >= 256) Or (E.Key < 32) Then
          Begin
            { touche de l'EDI (Alt+F9, F2, Ctrl+...) : le menu se ferme
              et la touche est traitee }
            PushEv(E);
            Done := True;
          End;
        End;
    End
    Else If E.What = evDown Then
    Begin
      If E.MY = 0 Then
      Begin
        I := -1;
        For K := 0 To NBar - 1 Do
          If (E.MX >= MBarX[K] - 1) And (E.MX <= MBarX[K] + CLen(MTitle[K])) Then I := K;
        If I >= 0 Then
        Begin
          If (I = Cur) And Dropped Then Dropped := False
          Else
          Begin
            Cur := I; Sel := FirstSel(Cur); Sub := -1; Dropped := True;
          End;
        End
        Else Done := True;
      End
      Else
      Begin
        I := -1;
        If Dropped And (Sub >= 0) Then
        Begin
          MenuBox(Sub, 0, 0, W, H);
          If (E.MX > SX) And (E.MX < SX + W - 1) And (E.MY > SY) And (E.MY < SY + H - 1) Then
          Begin
            I := DropItemAt(Sub, SY, E.MY);
            If (I >= 0) And MISelectable(I) Then
            Begin
              MenuLoop := MICmd[I];
              Done := True;
            End;
            I := -2;
          End;
        End;
        If Dropped And (I = -1) Then
        Begin
          MenuBox(Cur, 0, 0, W, H);
          If (E.MX > X) And (E.MX < X + W - 1) And (E.MY > Y) And (E.MY < Y + H - 1) Then
          Begin
            I := DropItemAt(Cur, Y, E.MY);
            If (I >= 0) And MISelectable(I) Then
            Begin
              Sel := I;
              If MISub[I] >= 0 Then
              Begin
                Sub := MISub[I]; SubSel := FirstSel(Sub);
              End
              Else
              Begin
                MenuLoop := MICmd[I];
                Done := True;
              End;
            End;
            I := -2;
          End;
        End;
        If I = -1 Then Done := True;
      End;
    End;
  Until Done;
  PopScreen;
  InMenu := False;
  MenuHint := '';
End;

{ ==================================================================== }
{ Partie 10 - Boites de dialogue                                       }
{ ==================================================================== }
{ Boites grises a cadre double comme celles de TP7 : etiquettes (lettre
  en jaune), lignes de saisie (blanc sur bleu), boutons verts avec ombre,
  cases a cocher et boutons radio (noir sur cyan), listes (colonnes,
  ascenseur), textes, grilles de couleurs. DlgExec rend la commande d'un
  bouton (ou cmCancel, cmListEnter, cmListSel, cmColorChg) en gardant la
  boite : l'appelant peut la relancer. Trois niveaux de boites
  imbriquees (DlgPush, DlgPop). }

Const
  MaxCtl = 40;
  MaxDItem = 120;
  MaxLItem = 3000;

  mbOK = 1; mbOKCancel = 2; mbYesNo = 3; mbYesNoCancel = 4;

Type
  TDlgState = Record
    X, Y, W, H, N, Focus, NI : LongInt;
    Title, Help : String;
    C : Array[0..MaxCtl - 1] Of TCtl;
    It : Array[0..MaxDItem - 1] Of String[60];
  End;

Var
  DX, DY, DW, DH, NCtl, DFocus, NDItem : LongInt;
  DTitle, DHelp : String;
  Ctl : Array[0..MaxCtl - 1] Of TCtl;
  DItems : Array[0..MaxDItem - 1] Of String[60];
  LItems : Array[0..MaxLItem - 1] Of String[80];
  NLItem : LongInt;
  DlgStk : Array[0..2] Of TDlgState;
  DlgSP : LongInt;
  DlgDragX, DlgDragY : LongInt;

Procedure DlgPush;
Var K : LongInt;
Begin
  If DlgSP > 2 Then Exit;
  DlgStk[DlgSP].X := DX; DlgStk[DlgSP].Y := DY; DlgStk[DlgSP].W := DW; DlgStk[DlgSP].H := DH;
  DlgStk[DlgSP].N := NCtl; DlgStk[DlgSP].Focus := DFocus; DlgStk[DlgSP].NI := NDItem;
  DlgStk[DlgSP].Title := DTitle; DlgStk[DlgSP].Help := DHelp;
  For K := 0 To NCtl - 1 Do DlgStk[DlgSP].C[K] := Ctl[K];
  For K := 0 To NDItem - 1 Do DlgStk[DlgSP].It[K] := DItems[K];
  Inc(DlgSP);
End;

Procedure DlgPop;
Var K : LongInt;
Begin
  If DlgSP <= 0 Then Exit;
  Dec(DlgSP);
  DX := DlgStk[DlgSP].X; DY := DlgStk[DlgSP].Y; DW := DlgStk[DlgSP].W; DH := DlgStk[DlgSP].H;
  NCtl := DlgStk[DlgSP].N; DFocus := DlgStk[DlgSP].Focus; NDItem := DlgStk[DlgSP].NI;
  DTitle := DlgStk[DlgSP].Title; DHelp := DlgStk[DlgSP].Help;
  For K := 0 To NCtl - 1 Do Ctl[K] := DlgStk[DlgSP].C[K];
  For K := 0 To NDItem - 1 Do DItems[K] := DlgStk[DlgSP].It[K];
End;

{ nouvelle boite centree (W x H, cadre compris) }
Procedure DlgBegin(W, H : LongInt; Title, HelpId : String);
Begin
  DW := W; DH := H;
  DX := (ScrW - W) Div 2;
  DY := MaxI(1, (ScrH - H) Div 2);
  DTitle := Acc(Title);
  DHelp := HelpId;
  NCtl := 0; DFocus := -1; NDItem := 0;
  PushScreen;
End;

Procedure DlgEnd;
Begin
  PopScreen;
  MenuHint := '';
End;

Function AddCtl(Kind, X, Y, W, H : LongInt; T : String) : LongInt;
Begin
  AddCtl := -1;
  If NCtl >= MaxCtl Then Exit;
  Ctl[NCtl].Kind := Kind;
  Ctl[NCtl].X := X; Ctl[NCtl].Y := Y; Ctl[NCtl].W := W; Ctl[NCtl].H := H;
  Ctl[NCtl].Text := T;
  Ctl[NCtl].Link := -1; Ctl[NCtl].Value := 0;
  Ctl[NCtl].First := 0; Ctl[NCtl].Count := 0; Ctl[NCtl].Top := 0;
  Ctl[NCtl].Cmd := 0; Ctl[NCtl].Def := False; Ctl[NCtl].MaxLen := 255;
  Ctl[NCtl].Disabled := False; Ctl[NCtl].Cols := 1; Ctl[NCtl].Notify := False;
  Ctl[NCtl].CurPos := Length(T); Ctl[NCtl].SelAll := True;
  Ctl[NCtl].HelpId := '';
  If (DFocus < 0) And (Kind In [ckInput, ckButton, ckCheck, ckRadio, ckList, ckColor]) Then DFocus := NCtl;
  AddCtl := NCtl;
  Inc(NCtl);
End;

Function AddLabel(X, Y : LongInt; T : String; Link : LongInt) : LongInt;
Var I : LongInt;
Begin
  I := AddCtl(ckLabel, X, Y, CLen(Acc(T)), 1, Acc(T));
  If I >= 0 Then Ctl[I].Link := Link;
  AddLabel := I;
End;

Function AddStatic(X, Y : LongInt; T : String) : LongInt;
Begin
  AddStatic := AddCtl(ckStatic, X, Y, Length(Acc(T)), 1, Acc(T));
End;

Function AddInput(X, Y, W : LongInt; T : String; MaxLen : LongInt) : LongInt;
Var I : LongInt;
Begin
  I := AddCtl(ckInput, X, Y, W, 1, T);
  If I >= 0 Then Ctl[I].MaxLen := MaxLen;
  AddInput := I;
End;

{ etiquette au-dessus d'une ligne de saisie }
Function AddInputL(X, Y, W : LongInt; Lbl, T : String; MaxLen : LongInt) : LongInt;
Var I : LongInt;
Begin
  I := AddInput(X, Y + 1, W, T, MaxLen);
  Dummy := AddLabel(X, Y, Lbl, I);
  AddInputL := I;
End;

Function AddButton(X, Y, W : LongInt; T : String; Cmd : LongInt; Def : Boolean) : LongInt;
Var I : LongInt;
Begin
  I := AddCtl(ckButton, X, Y, W, 2, Acc(T));
  If I >= 0 Then
  Begin
    Ctl[I].Cmd := Cmd; Ctl[I].Def := Def;
  End;
  AddButton := I;
End;

Procedure AddItem(T : String);
Begin
  If NDItem >= MaxDItem Then Exit;
  DItems[NDItem] := Acc(T);
  Inc(NDItem);
  Inc(Ctl[NCtl - 1].Count);
  Ctl[NCtl - 1].H := Ctl[NCtl - 1].Count;
End;

{ groupe de cases a cocher (Value : bits) ou de boutons radio (Value :
  rang) ; les elements suivent par AddItem ; Lbl au-dessus }
Function AddCluster(Kind, X, Y, W : LongInt; Lbl : String; V : LongInt) : LongInt;
Var I : LongInt;
Begin
  { l'etiquette d'abord : le groupe reste le dernier controle pour AddItem }
  If Lbl <> '' Then Dummy := AddLabel(X, Y, Lbl, NCtl + 1);
  I := AddCtl(Kind, X, Y + 1, W, 0, '');
  If I >= 0 Then
  Begin
    Ctl[I].Value := V;
    Ctl[I].First := NDItem;
    Ctl[I].Top := 0;          { element ou se trouve le curseur }
  End;
  AddCluster := I;
End;

Function AddList(X, Y, W, H, Cols : LongInt; Notify : Boolean) : LongInt;
Var I : LongInt;
Begin
  I := AddCtl(ckList, X, Y, W, H, '');
  If I >= 0 Then
  Begin
    Ctl[I].Cols := Cols; Ctl[I].Notify := Notify;
  End;
  AddList := I;
End;

Function AddColor(X, Y : LongInt; Bg : Boolean; V : LongInt) : LongInt;
Var I, W, H : LongInt;
Begin
  If Bg Then
  Begin
    W := 12; H := 2;
  End
  Else
  Begin
    W := 12; H := 4;
  End;
  I := AddCtl(ckColor, X, Y, W, H, '');
  If I >= 0 Then
  Begin
    Ctl[I].Value := V;
    If Bg Then Ctl[I].Count := 8 Else Ctl[I].Count := 16;
  End;
  AddColor := I;
End;

{ ajouter les elements d'un groupe quand l'etiquette a ete creee apres :
  AddItemTo(groupe, texte) }
Procedure AddItemTo(I : LongInt; T : String);
Begin
  If (I < 0) Or (NDItem >= MaxDItem) Then Exit;
  DItems[NDItem] := Acc(T);
  Inc(NDItem);
  Inc(Ctl[I].Count);
  Ctl[I].H := Ctl[I].Count;
End;

Function CanFocus(I : LongInt) : Boolean;
Begin
  CanFocus := (I >= 0) And (I < NCtl) And (Ctl[I].Kind In [ckInput, ckButton, ckCheck, ckRadio, ckList, ckColor]) And
              Not Ctl[I].Disabled;
End;

Procedure DrawCtl(I : LongInt);
Var X, Y, K, A, AH, N, Col, R, Idx, CW, VisRows, Sc : LongInt; T, S : String; Foc : Boolean;
Begin
  X := DX + Ctl[I].X; Y := DY + Ctl[I].Y;
  Foc := I = DFocus;
  Case Ctl[I].Kind Of
    ckLabel :
      Begin
        A := Pal[clLabel];
        If (Ctl[I].Link >= 0) And (Ctl[I].Link = DFocus) Then A := (Pal[clLabel] And $F0) Or $0F;
        If (Ctl[I].Link >= 0) And Ctl[Ctl[I].Link].Disabled Then A := Pal[clDisabled];
        PutSH(X, Y, Ctl[I].Text, A, Pal[clLabelHot]);
      End;
    ckStatic : PutS(X, Y, Ctl[I].Text, Pal[clDlg]);
    ckInput :
      Begin
        T := Ctl[I].Text;
        If Ctl[I].CurPos > Length(T) Then Ctl[I].CurPos := Length(T);
        Sc := 0;
        If Ctl[I].CurPos >= Ctl[I].W - 2 Then Sc := Ctl[I].CurPos - (Ctl[I].W - 3);
        A := Pal[clInput];
        If Ctl[I].Disabled Then A := Pal[clDisabled];
        FillR(X, Y, X + Ctl[I].W - 1, Y, ' ', A);
        S := Copy(T, Sc + 1, Ctl[I].W - 2);
        If Foc And Ctl[I].SelAll And (T <> '') Then PutS(X + 1, Y, S, Pal[clInputSel])
        Else PutS(X + 1, Y, S, A);
        If Sc > 0 Then PutC(X, Y, #17, (A And $F0) Or $0A);
        If Length(T) - Sc > Ctl[I].W - 2 Then PutC(X + Ctl[I].W - 1, Y, #16, (A And $F0) Or $0A);
        If Foc Then
        Begin
          CurOn := True; CurBig := False;
          CurX := X + 1 + Ctl[I].CurPos - Sc; CurY := Y;
        End;
      End;
    ckButton :
      Begin
        If Ctl[I].Disabled Then
        Begin
          A := $28; AH := A;
        End
        Else If Foc Then
        Begin
          A := Pal[clBtnFocus]; AH := Pal[clBtnHot];
        End
        Else If Ctl[I].Def Then
        Begin
          A := Pal[clBtnDef]; AH := Pal[clBtnHot];
        End
        Else
        Begin
          A := Pal[clBtn]; AH := Pal[clBtnHot];
        End;
        FillR(X, Y, X + Ctl[I].W - 2, Y, ' ', A);
        T := Ctl[I].Text;
        PutSH(X + (Ctl[I].W - 1 - CLen(T)) Div 2, Y, T, A, AH);
        If Foc Then
        Begin
          PutC(X, Y, #16, A);
          PutC(X + Ctl[I].W - 2, Y, #17, A);
        End;
        PutC(X + Ctl[I].W - 1, Y, #220, Pal[clBtnShadow]);
        FillR(X + 1, Y + 1, X + Ctl[I].W - 1, Y + 1, #223, Pal[clBtnShadow]);
      End;
    ckCheck, ckRadio :
      Begin
        For K := 0 To Ctl[I].Count - 1 Do
        Begin
          If Ctl[I].Disabled Then A := (Pal[clCluster] And $F0) Or $08
          Else If Foc And (K = Ctl[I].Top) Then A := Pal[clClusterSel]
          Else A := Pal[clCluster];
          AH := Pal[clClusterHot];
          If Ctl[I].Disabled Then AH := A;
          FillR(X, Y + K, X + Ctl[I].W - 1, Y + K, ' ', A);
          If Ctl[I].Kind = ckCheck Then
          Begin
            If (Ctl[I].Value And (1 Shl K)) <> 0 Then S := ' [X] ' Else S := ' [ ] ';
          End
          Else If Ctl[I].Value = K Then S := ' (' + #7 + ') ' Else S := ' ( ) ';
          PutS(X, Y + K, S, A);
          PutSH(X + 5, Y + K, DItems[Ctl[I].First + K], A, AH);
          If Foc And (K = Ctl[I].Top) Then
          Begin
            CurOn := True; CurBig := False; CurX := X + 2; CurY := Y + K;
          End;
        End;
      End;
    ckList :
      Begin
        N := NLItem;
        CW := (Ctl[I].W - 1) Div Ctl[I].Cols;
        VisRows := Ctl[I].H;
        If Ctl[I].Value >= N Then Ctl[I].Value := MaxI(0, N - 1);
        { premiere ligne visible : selection visible }
        If Ctl[I].Value < Ctl[I].Top Then Ctl[I].Top := (Ctl[I].Value Div VisRows) * VisRows;
        If Ctl[I].Value >= Ctl[I].Top + VisRows * Ctl[I].Cols Then
          Ctl[I].Top := Ctl[I].Value - VisRows * Ctl[I].Cols + 1;
        If Ctl[I].Cols > 1 Then Ctl[I].Top := (Ctl[I].Top Div VisRows) * VisRows;
        FillR(X, Y, X + Ctl[I].W - 2, Y + VisRows - 1, ' ', Pal[clList]);
        For Col := 0 To Ctl[I].Cols - 1 Do
        Begin
          If Col > 0 Then
            For R := 0 To VisRows - 1 Do PutC(X + Col * CW - 1, Y + R, #179, Pal[clList]);
          For R := 0 To VisRows - 1 Do
          Begin
            Idx := Ctl[I].Top + Col * VisRows + R;
            If Idx >= N Then Continue;
            A := Pal[clList];
            If Idx = Ctl[I].Value Then
            Begin
              If Foc Then A := Pal[clListFocus] Else A := Pal[clListSel];
            End;
            T := ' ' + LItems[Idx];
            FillR(X + Col * CW, Y + R, X + Col * CW + CW - 2, Y + R, ' ', A);
            PutS(X + Col * CW, Y + R, Copy(T, 1, CW - 1), A);
          End;
        End;
        { ascenseur }
        If Ctl[I].Cols > 1 Then HScroll(X, X + Ctl[I].W - 2, Y + VisRows, Ctl[I].Value, N, Pal[clEdScroll])
        Else VScroll(X + Ctl[I].W - 1, Y, Y + VisRows - 1, Ctl[I].Value, N, Pal[clEdScroll]);
      End;
    ckColor :
      Begin
        For K := 0 To Ctl[I].Count - 1 Do
        Begin
          R := K Div 4; Col := K Mod 4;
          If Ctl[I].Count = 8 Then A := K * 16 + K Else A := K;
          FillR(X + Col * 3, Y + R, X + Col * 3 + 2, Y + R, #219, A);
          If K = Ctl[I].Value Then
          Begin
            If (K And 7) = 0 Then A := $0F Else A := K * 16;
            If Ctl[I].Count = 16 Then A := ((K Xor 15) And 15) Or (K Shl 4);
            PutC(X + Col * 3 + 1, Y + R, #8, A);
            If Foc Then
            Begin
              CurOn := True; CurBig := False; CurX := X + Col * 3 + 1; CurY := Y + R;
            End;
          End;
        End;
      End;
  End;
End;

Procedure DrawDlg;
Var K : LongInt;
Begin
  FillR(DX, DY, DX + DW - 1, DY + DH - 1, ' ', Pal[clDlg]);
  Frame(DX, DY, DX + DW - 1, DY + DH - 1, Pal[clDlgFrame], True);
  FrameTitle(DX, DX + DW - 1, DY, DTitle, Pal[clDlgFrame]);
  PutS(DX + 2, DY, '[', Pal[clDlgFrame]); PutC(DX + 3, DY, #254, (Pal[clDlgFrame] And $F0) Or $0A);
  PutS(DX + 4, DY, ']', Pal[clDlgFrame]);
  Shadow(DX, DY, DX + DW - 1, DY + DH - 1);
  CurOn := False;
  For K := 0 To NCtl - 1 Do DrawCtl(K);
End;

Procedure FocusNext(Dir : LongInt);
Var K, N : LongInt;
Begin
  If NCtl = 0 Then Exit;
  K := DFocus; N := 0;
  Repeat
    K := K + Dir;
    If K >= NCtl Then K := 0;
    If K < 0 Then K := NCtl - 1;
    Inc(N);
  Until CanFocus(K) Or (N > NCtl);
  If CanFocus(K) Then DFocus := K;
End;

Procedure SetFocus(I : LongInt);
Begin
  If CanFocus(I) Then
  Begin
    DFocus := I;
    If Ctl[I].Kind = ckInput Then
    Begin
      Ctl[I].SelAll := True;
      Ctl[I].CurPos := Length(Ctl[I].Text);
    End;
  End;
End;

Function DefaultCmd : LongInt;
Var K : LongInt;
Begin
  DefaultCmd := cmOK;
  For K := 0 To NCtl - 1 Do
    If (Ctl[K].Kind = ckButton) And Ctl[K].Def And Not Ctl[K].Disabled Then
    Begin
      DefaultCmd := Ctl[K].Cmd;
      Exit;
    End;
End;

{ lettre choisie : controle qui l'a (bouton, etiquette, element de groupe) ;
  rend la commande si un bouton est presse }
Function HotKeyCtl(C : Char) : LongInt;
Var K, J : LongInt;
Begin
  HotKeyCtl := -1;
  For K := 0 To NCtl - 1 Do
  Begin
    If Ctl[K].Disabled Then Continue;
    Case Ctl[K].Kind Of
      ckButton :
        If HotOf(Ctl[K].Text) = C Then
        Begin
          DFocus := K;
          HotKeyCtl := Ctl[K].Cmd;
          Exit;
        End;
      ckLabel :
        If (HotOf(Ctl[K].Text) = C) And CanFocus(Ctl[K].Link) Then
        Begin
          SetFocus(Ctl[K].Link);
          HotKeyCtl := 0;
          Exit;
        End;
      ckCheck, ckRadio :
        For J := 0 To Ctl[K].Count - 1 Do
          If HotOf(DItems[Ctl[K].First + J]) = C Then
          Begin
            DFocus := K;
            Ctl[K].Top := J;
            If Ctl[K].Kind = ckCheck Then Ctl[K].Value := Ctl[K].Value Xor (1 Shl J)
            Else Ctl[K].Value := J;
            HotKeyCtl := 0;
            Exit;
          End;
    End;
  End;
End;

Procedure DlgStatus;
Begin
  If DlgHint <> '' Then MenuHint := DlgHint
  Else MenuHint := Acc('Tab Champ suivant   Entr^ee Accepter   ^Echap Annuler');
End;

{ boucle d'une boite : rend une commande }
Function DlgExec : LongInt;
Var E : TEvent; I, K, R, C, Old, N, VisRows, Cmd, Idx : LongInt; Ch : Char; T : String; Done : Boolean;
Begin
  DlgExec := cmCancel;
  Done := False;
  If Not CanFocus(DFocus) Then FocusNext(1);
  Repeat
    PeekScreen;
    DlgStatus;
    DrawStatus;
    DrawDlg;
    Flush;
    GetEvent(E);
    I := DFocus;
    If E.What = evKey Then
    Begin
      Ch := AltLetter(E.Key);
      If Ch <> #0 Then
      Begin
        Cmd := HotKeyCtl(Ch);
        If Cmd > 0 Then
        Begin
          DlgExec := Cmd;
          Done := True;
        End;
        Continue;
      End;
      Case E.Key Of
        kbEsc :
          Begin
            DlgExec := cmCancel;
            Done := True;
          End;
        kbTab : FocusNext(1);
        kbShTab : FocusNext(-1);
        kbF1 :
          Begin
            DlgPush;
            PushScreen;
            ShowHelpTopic(DHelp);
            PopScreen;
            DlgPop;
          End;
        kbEnter :
          Begin
            If (I >= 0) And (Ctl[I].Kind = ckButton) Then DlgExec := Ctl[I].Cmd
            Else If (I >= 0) And (Ctl[I].Kind = ckList) And Ctl[I].Notify Then DlgExec := cmListEnter
            Else DlgExec := DefaultCmd;
            Done := True;
          End;
      Else
        If I >= 0 Then
          Case Ctl[I].Kind Of
            ckInput :
              Begin
                T := Ctl[I].Text;
                Case E.Key Of
                  kbLeft : Begin If Ctl[I].CurPos > 0 Then Dec(Ctl[I].CurPos); Ctl[I].SelAll := False; End;
                  kbRight : Begin If Ctl[I].CurPos < Length(T) Then Inc(Ctl[I].CurPos); Ctl[I].SelAll := False; End;
                  kbHome : Begin Ctl[I].CurPos := 0; Ctl[I].SelAll := False; End;
                  kbEnd : Begin Ctl[I].CurPos := Length(T); Ctl[I].SelAll := False; End;
                  kbBack :
                    Begin
                      If Ctl[I].SelAll Then
                      Begin
                        T := ''; Ctl[I].CurPos := 0;
                      End
                      Else If Ctl[I].CurPos > 0 Then
                      Begin
                        Delete(T, Ctl[I].CurPos, 1);
                        Dec(Ctl[I].CurPos);
                      End;
                      Ctl[I].SelAll := False;
                    End;
                  kbDel :
                    Begin
                      If Ctl[I].SelAll Then
                      Begin
                        T := ''; Ctl[I].CurPos := 0;
                      End
                      Else Delete(T, Ctl[I].CurPos + 1, 1);
                      Ctl[I].SelAll := False;
                    End;
                  25 :
                    Begin
                      T := ''; Ctl[I].CurPos := 0; Ctl[I].SelAll := False;
                    End;
                  kbUp : ;
                  kbDown :
                    Begin
                      DlgExec := cmInputChg;
                      Done := True;
                    End;
                Else
                  If (E.Key >= 32) And (E.Key < 256) Then
                  Begin
                    If Ctl[I].SelAll Then
                    Begin
                      T := ''; Ctl[I].CurPos := 0;
                    End;
                    Ctl[I].SelAll := False;
                    If Length(T) < Ctl[I].MaxLen Then
                    Begin
                      Insert(Chr(E.Key), T, Ctl[I].CurPos + 1);
                      Inc(Ctl[I].CurPos);
                    End;
                  End;
                End;
                Ctl[I].Text := T;
              End;
            ckButton :
              If E.Key = 32 Then
              Begin
                DlgExec := Ctl[I].Cmd;
                Done := True;
              End
              Else If (E.Key > 32) And (E.Key < 256) Then
              Begin
                Cmd := HotKeyCtl(UpCase(Chr(E.Key)));
                If Cmd > 0 Then
                Begin
                  DlgExec := Cmd;
                  Done := True;
                End;
              End
              Else If (E.Key = kbRight) Or (E.Key = kbDown) Then FocusNext(1)
              Else If (E.Key = kbLeft) Or (E.Key = kbUp) Then FocusNext(-1);
            ckCheck, ckRadio :
              Case E.Key Of
                kbUp : If Ctl[I].Top > 0 Then
                       Begin
                         Dec(Ctl[I].Top);
                         If Ctl[I].Kind = ckRadio Then Ctl[I].Value := Ctl[I].Top;
                       End;
                kbDown : If Ctl[I].Top < Ctl[I].Count - 1 Then
                         Begin
                           Inc(Ctl[I].Top);
                           If Ctl[I].Kind = ckRadio Then Ctl[I].Value := Ctl[I].Top;
                         End;
                32 : If Ctl[I].Kind = ckCheck Then Ctl[I].Value := Ctl[I].Value Xor (1 Shl Ctl[I].Top)
                     Else Ctl[I].Value := Ctl[I].Top;
              Else
                If (E.Key > 32) And (E.Key < 256) Then
                Begin
                  Cmd := HotKeyCtl(UpCase(Chr(E.Key)));
                  If Cmd > 0 Then
                  Begin
                    DlgExec := Cmd;
                    Done := True;
                  End;
                End;
              End;
            ckList :
              Begin
                Old := Ctl[I].Value;
                N := NLItem;
                VisRows := Ctl[I].H;
                Case E.Key Of
                  kbUp : Dec(Ctl[I].Value);
                  kbDown : Inc(Ctl[I].Value);
                  kbLeft : If Ctl[I].Cols > 1 Then Ctl[I].Value := Ctl[I].Value - VisRows;
                  kbRight : If Ctl[I].Cols > 1 Then Ctl[I].Value := Ctl[I].Value + VisRows;
                  kbPgUp : Ctl[I].Value := Ctl[I].Value - VisRows * Ctl[I].Cols;
                  kbPgDn : Ctl[I].Value := Ctl[I].Value + VisRows * Ctl[I].Cols;
                  kbHome, kbCtPgUp : Ctl[I].Value := 0;
                  kbEnd, kbCtPgDn : Ctl[I].Value := N - 1;
                  32 :
                    If Ctl[I].Notify Then
                    Begin
                      DlgExec := cmListEnter;
                      Done := True;
                    End;
                Else
                  If (E.Key > 32) And (E.Key < 256) Then
                  Begin
                    { recherche par la premiere lettre }
                    Ch := UpCase(Chr(E.Key));
                    For K := 1 To N Do
                    Begin
                      Idx := (Old + K) Mod N;
                      T := Trim(LItems[Idx]);
                      If (T <> '') And (UpCase(T[1]) = Ch) Then
                      Begin
                        Ctl[I].Value := Idx;
                        Break;
                      End;
                    End;
                  End;
                End;
                If Ctl[I].Value >= N Then Ctl[I].Value := N - 1;
                If Ctl[I].Value < 0 Then Ctl[I].Value := 0;
                If (Ctl[I].Value <> Old) And Ctl[I].Notify And Not Done Then
                Begin
                  DlgExec := cmListSel;
                  Done := True;
                End;
              End;
            ckColor :
              Begin
                Old := Ctl[I].Value;
                Case E.Key Of
                  kbLeft : If Ctl[I].Value Mod 4 > 0 Then Dec(Ctl[I].Value);
                  kbRight : If Ctl[I].Value Mod 4 < 3 Then Inc(Ctl[I].Value);
                  kbUp : If Ctl[I].Value >= 4 Then Ctl[I].Value := Ctl[I].Value - 4;
                  kbDown : If Ctl[I].Value + 4 < Ctl[I].Count Then Ctl[I].Value := Ctl[I].Value + 4;
                End;
                If Ctl[I].Value <> Old Then
                Begin
                  DlgExec := cmColorChg;
                  Done := True;
                End;
              End;
          End;
      End;
    End
    Else If E.What = evDown Then
    Begin
      { case de fermeture }
      If (E.MY = DY) And (E.MX >= DX + 2) And (E.MX <= DX + 4) Then
      Begin
        DlgExec := cmCancel;
        Done := True;
        Continue;
      End;
      If (E.MX < DX) Or (E.MX >= DX + DW) Or (E.MY < DY) Or (E.MY >= DY + DH) Then Continue;
      For K := 0 To NCtl - 1 Do
      Begin
        R := E.MY - DY - Ctl[K].Y; C := E.MX - DX - Ctl[K].X;
        If (R < 0) Or (C < 0) Or (C >= Ctl[K].W) Or Ctl[K].Disabled Then Continue;
        Case Ctl[K].Kind Of
          ckLabel :
            If (R = 0) And CanFocus(Ctl[K].Link) Then SetFocus(Ctl[K].Link);
          ckInput :
            If R = 0 Then
            Begin
              DFocus := K;
              Ctl[K].SelAll := False;
              Ctl[K].CurPos := MinI(Length(Ctl[K].Text), MaxI(0, C - 1));
            End;
          ckButton :
            If R = 0 Then
            Begin
              DFocus := K;
              DlgExec := Ctl[K].Cmd;
              Done := True;
            End;
          ckCheck, ckRadio :
            If R < Ctl[K].Count Then
            Begin
              DFocus := K;
              Ctl[K].Top := R;
              If Ctl[K].Kind = ckCheck Then Ctl[K].Value := Ctl[K].Value Xor (1 Shl R)
              Else Ctl[K].Value := R;
            End;
          ckList :
            If R < Ctl[K].H Then
            Begin
              DFocus := K;
              Old := Ctl[K].Value;
              If (Ctl[K].Cols = 1) And (C = Ctl[K].W - 1) Then
              Begin
                { ascenseur }
                If R = 0 Then Dec(Ctl[K].Value)
                Else If R = Ctl[K].H - 1 Then Inc(Ctl[K].Value)
                Else Ctl[K].Value := (R * NLItem) Div Ctl[K].H;
              End
              Else
              Begin
                Idx := Ctl[K].Top + (C Div ((Ctl[K].W - 1) Div Ctl[K].Cols)) * Ctl[K].H + R;
                If Idx < NLItem Then Ctl[K].Value := Idx;
              End;
              If Ctl[K].Value >= NLItem Then Ctl[K].Value := NLItem - 1;
              If Ctl[K].Value < 0 Then Ctl[K].Value := 0;
              If E.Dbl And Ctl[K].Notify Then
              Begin
                DlgExec := cmListEnter;
                Done := True;
              End
              Else If (Ctl[K].Value <> Old) And Ctl[K].Notify Then
              Begin
                DlgExec := cmListSel;
                Done := True;
              End;
            End
            Else If (R = Ctl[K].H) And (Ctl[K].Cols > 1) Then
            Begin
              DFocus := K;
              If C = 0 Then Ctl[K].Value := Ctl[K].Value - Ctl[K].H
              Else If C >= Ctl[K].W - 2 Then Ctl[K].Value := Ctl[K].Value + Ctl[K].H;
              If Ctl[K].Value >= NLItem Then Ctl[K].Value := NLItem - 1;
              If Ctl[K].Value < 0 Then Ctl[K].Value := 0;
              If Ctl[K].Notify Then
              Begin
                DlgExec := cmListSel;
                Done := True;
              End;
            End;
          ckColor :
            If (R < Ctl[K].H) And (C < 12) Then
            Begin
              DFocus := K;
              Idx := R * 4 + C Div 3;
              If Idx < Ctl[K].Count Then
              Begin
                Ctl[K].Value := Idx;
                DlgExec := cmColorChg;
                Done := True;
              End;
            End;
        End;
      End;
    End;
  Until Done;
  DlgHint := '';
End;

{ decoupage d'un texte en lignes de W caracteres au plus ('|' : nouvelle
  ligne) }
Procedure WrapText(S : String; W : LongInt; Var Lines : TText);
Var Cur, Wd : String; K : LongInt;
Begin
  TxClear(Lines);
  Cur := '';
  S := S + ' ';
  Wd := '';
  For K := 1 To Length(S) Do
  Begin
    If (S[K] = ' ') Or (S[K] = '|') Then
    Begin
      If Length(Cur) + Length(Wd) + 1 > W Then
      Begin
        TxAdd(Lines, Cur);
        Cur := Wd;
      End
      Else If Cur = '' Then Cur := Wd
      Else Cur := Cur + ' ' + Wd;
      Wd := '';
      If S[K] = '|' Then
      Begin
        TxAdd(Lines, Cur);
        Cur := '';
      End;
    End
    Else Wd := Wd + S[K];
  End;
  If Cur <> '' Then TxAdd(Lines, Cur);
End;

{ boite de message ; rend cmOK, cmYes, cmNo ou cmCancel }
Function MsgBox(Txt, Title : String; Btns : LongInt) : LongInt;
Var Lines : TText; K, W, H, NB, BX, R : LongInt;
Begin
  If TestMode Then
  Begin
    Log('MsgBox : ' + Title + ' : ' + Txt);
    If Btns = mbYesNoCancel Then MsgBox := cmNo Else If Btns = mbYesNo Then MsgBox := cmNo
    Else MsgBox := cmOK;
    Exit;
  End;
  TxInit(Lines);
  WrapText(Txt, 52, Lines);
  W := 20;
  For K := 0 To Lines.N - 1 Do W := MaxI(W, TxLen(Lines, K) + 6);
  If Btns = mbYesNoCancel Then W := MaxI(W, 44) Else W := MaxI(W, 34);
  H := Lines.N + 6;
  DlgPush;
  DlgBegin(W, H, Title, 'AIDE');
  For K := 0 To Lines.N - 1 Do Dummy := AddCtl(ckStatic, 3, 2 + K, TxLen(Lines, K), 1, TxGet(Lines, K));
  Case Btns Of
    mbOK : NB := 1;
    mbOKCancel, mbYesNo : NB := 2;
  Else
    NB := 3;
  End;
  BX := (W - NB * 12 + 2) Div 2;
  R := H - 3;
  Case Btns Of
    mbOK : Dummy := AddButton(BX, R, 10, '  ~O~K  ', cmOK, True);
    mbOKCancel :
      Begin
        Dummy := AddButton(BX, R, 10, '  ~O~K  ', cmOK, True);
        Dummy := AddButton(BX + 12, R, 10, '~A~nnuler', cmCancel, False);
      End;
    mbYesNo :
      Begin
        Dummy := AddButton(BX, R, 10, '  ~O~ui  ', cmYes, True);
        Dummy := AddButton(BX + 12, R, 10, '  ~N~on  ', cmNo, False);
      End;
    mbYesNoCancel :
      Begin
        Dummy := AddButton(BX, R, 10, '  ~O~ui  ', cmYes, True);
        Dummy := AddButton(BX + 12, R, 10, '  ~N~on  ', cmNo, False);
        Dummy := AddButton(BX + 24, R, 10, '~A~nnuler', cmCancel, False);
      End;
  End;
  MsgBox := DlgExec;
  DlgEnd;
  DlgPop;
  TxClear(Lines);
End;

Procedure ErrorBox(Txt : String);
Begin
  Dummy := MsgBox(Txt, 'Erreur', mbOK);
End;

Procedure InfoBox(Txt : String);
Begin
  Dummy := MsgBox(Txt, 'Information', mbOK);
End;

{ saisie d'une valeur : faux si annule }
Function InputBox(Title, Lbl : String; Var S : String; MaxLen : LongInt; HelpId : String) : Boolean;
Var I : LongInt;
Begin
  InputBox := False;
  If TestMode Then Exit;
  DlgPush;
  DlgBegin(50, 9, Title, HelpId);
  I := AddInputL(3, 2, 44, Lbl, S, MaxLen);
  Dummy := AddButton(10, 5, 12, '  ~O~K  ', cmOK, True);
  Dummy := AddButton(26, 5, 12, '~A~nnuler', cmCancel, False);
  SetFocus(I);
  If DlgExec = cmOK Then
  Begin
    S := Ctl[I].Text;
    InputBox := True;
  End;
  DlgEnd;
  DlgPop;
End;

{ ==================================================================== }
{ Partie 11 - Boites de fichiers et de repertoires                     }
{ ==================================================================== }

Var
  LKind : Array[0..MaxLItem - 1] Of Byte;     { 0 fichier, 1 repertoire, 2 unite, 3 parent }
  LSize, LTime : Array[0..MaxLItem - 1] Of LongInt;
  DlgDir : String;                             { repertoire de la boite de fichiers }
  OpenMask : String;

Procedure LClear;
Begin
  NLItem := 0;
End;

Procedure LAdd(S : String; Kind, Sz, Tm : LongInt);
Begin
  If NLItem >= MaxLItem Then Exit;
  LItems[NLItem] := S; LKind[NLItem] := Kind; LSize[NLItem] := Sz; LTime[NLItem] := Tm;
  Inc(NLItem);
End;

Procedure LSwap(I, J : LongInt);
Var S : String[80]; B : Byte; V : LongInt;
Begin
  S := LItems[I]; LItems[I] := LItems[J]; LItems[J] := S;
  B := LKind[I]; LKind[I] := LKind[J]; LKind[J] := B;
  V := LSize[I]; LSize[I] := LSize[J]; LSize[J] := V;
  V := LTime[I]; LTime[I] := LTime[J]; LTime[J] := V;
End;

{ tri de Shell des elements [A, B] par nom }
Procedure LSort(A, B : LongInt);
Var Gap, I, J : LongInt;
Begin
  Gap := (B - A + 1) Div 2;
  While Gap > 0 Do
  Begin
    For I := A + Gap To B Do
    Begin
      J := I - Gap;
      While (J >= A) And (UpStr(LItems[J]) > UpStr(LItems[J + Gap])) Do
      Begin
        LSwap(J, J + Gap);
        J := J - Gap;
      End;
    End;
    Gap := Gap Div 2;
  End;
End;

{ liste des fichiers (masque) puis des repertoires et des unites }
Procedure ReadDir(Dir, Mask : String; WithFiles : Boolean);
Var SR : SearchRec; F0, D0 : LongInt; C : Char;
Begin
  LClear;
  Dir := AddSlash(Dir);
  If WithFiles Then
  Begin
    FindFirst(Dir + '*.*', AnyFile, SR);
    While DosError = 0 Do
    Begin
      If ((SR.Attr And (Directory Or VolumeID)) = 0) And WildMatch(Mask, SR.Name) Then
        LAdd(UpStr(SR.Name), 0, SR.Size, SR.Time);
      FindNext(SR);
    End;
    LSort(0, NLItem - 1);
  End;
  D0 := NLItem;
  If Length(Dir) > 3 Then LAdd('..\', 3, 0, 0);
  F0 := NLItem;
  FindFirst(Dir + '*.*', Directory, SR);
  While DosError = 0 Do
  Begin
    If ((SR.Attr And Directory) <> 0) And (SR.Name <> '.') And (SR.Name <> '..') Then
      LAdd(UpStr(SR.Name) + '\', 1, 0, SR.Time);
    FindNext(SR);
  End;
  LSort(F0, NLItem - 1);
  For C := 'C' To 'H' Do
    If DirExists(C + ':\') Then LAdd(C + ':\', 2, 0, 0);
  If D0 = 0 Then ;
End;

Function FmtTime(T : LongInt) : String;
Var DT : DateTime; S : String;
Begin
  UnpackTime(T, DT);
  S := IStrW(DT.Day, 2) + '/' + Copy(IStr(100 + DT.Month), 2, 2) + '/' + IStr(DT.Year) + ' ' +
       IStrW(DT.Hour, 2) + ':' + Copy(IStr(100 + DT.Min), 2, 2);
  FmtTime := S;
End;

{ boite Ouvrir / Enregistrer sous ; Mode 0 ouvrir (Ouvrir, Remplacer),
  1 enregistrer ; rend cmOK, cmReplaceBtn ou cmCancel, Name = chemin }
Function FileDialog(Title : String; Var Name : String; Mode : LongInt; HelpId : String) : LongInt;
Var IIn, ILst, IInfo1, IInfo2, R, K : LongInt; T, Mask, Full : String; Done : Boolean;

  Procedure Refresh;
  Begin
    ReadDir(DlgDir, Mask, True);
    Ctl[ILst].Value := 0; Ctl[ILst].Top := 0;
  End;

  Procedure Info;
  Var V : LongInt;
  Begin
    Ctl[IInfo1].Text := PadR(' ' + AddSlash(DlgDir) + Mask, Ctl[IInfo1].W);
    V := Ctl[ILst].Value;
    If (V >= 0) And (V < NLItem) Then
    Begin
      If LKind[V] = 0 Then
        Ctl[IInfo2].Text := PadR(' ' + PadR(LItems[V], 14) + IStrW(LSize[V], 10) + '   ' + FmtTime(LTime[V]), Ctl[IInfo2].W)
      Else If LKind[V] = 2 Then Ctl[IInfo2].Text := PadR(' ' + LItems[V] + Acc('   unit^e'), Ctl[IInfo2].W)
      Else Ctl[IInfo2].Text := PadR(' ' + LItems[V] + Acc('   r^epertoire'), Ctl[IInfo2].W);
    End
    Else Ctl[IInfo2].Text := Spaces(Ctl[IInfo2].W);
  End;

  { choix d'un element : repertoire -> y aller ; fichier -> fin }
  Function Pick(V : LongInt) : Boolean;
  Begin
    Pick := False;
    If (V < 0) Or (V >= NLItem) Then Exit;
    Case LKind[V] Of
      0 :
        Begin
          Name := AddSlash(DlgDir) + LItems[V];
          Pick := True;
        End;
      1 : Begin DlgDir := AddSlash(DlgDir) + Copy(LItems[V], 1, Length(LItems[V]) - 1); Refresh; End;
      2 : Begin DlgDir := LItems[V]; Refresh; End;
      3 :
        Begin
          T := DlgDir;
          If T[Length(T)] = '\' Then T := Copy(T, 1, Length(T) - 1);
          DlgDir := DirOf(T);
          Refresh;
        End;
    End;
    Ctl[IIn].Text := Mask; Ctl[IIn].SelAll := True; Ctl[IIn].CurPos := Length(Mask);
  End;

  { texte de la ligne de saisie : masque, repertoire ou fichier }
  Function Accept : Boolean;
  Var P : String;
  Begin
    Accept := False;
    T := Trim(Ctl[IIn].Text);
    If T = '' Then Exit;
    If (Pos('*', T) > 0) Or (Pos('?', T) > 0) Then
    Begin
      If DirOf(T) <> '' Then
      Begin
        P := DirOf(T);
        If (Length(P) >= 2) And (P[2] = ':') Then DlgDir := FullPath(P)
        Else DlgDir := FullPath(AddSlash(DlgDir) + P);
      End;
      Mask := NameOf(T);
      Refresh;
      Ctl[IIn].Text := Mask; Ctl[IIn].SelAll := True; Ctl[IIn].CurPos := Length(Mask);
      Exit;
    End;
    If (Length(T) >= 2) And (T[2] = ':') Or (Copy(T, 1, 1) = '\') Then Full := FullPath(T)
    Else Full := FullPath(AddSlash(DlgDir) + T);
    If DirExists(Full) Then
    Begin
      DlgDir := Full;
      Refresh;
      Ctl[IIn].Text := Mask; Ctl[IIn].SelAll := True; Ctl[IIn].CurPos := Length(Mask);
      Exit;
    End;
    If (ExtOf(Full) = '') And (Pos('.', NameOf(Full)) = 0) Then Full := Full + '.PAS';
    Name := Full;
    Accept := True;
  End;

Begin
  FileDialog := cmCancel;
  If DlgDir = '' Then DlgDir := CurDir;
  Mask := OpenMask;
  If Name <> '' Then
  Begin
    If (Pos('*', Name) > 0) Or (Pos('?', Name) > 0) Then Mask := NameOf(Name)
    Else If Mode = 1 Then Mask := NameOf(Name);
    If DirOf(Name) <> '' Then DlgDir := FullPath(DirOf(Name));
  End;
  DlgBegin(66, 20, Title, HelpId);
  IIn := AddInputL(3, 2, 46, '~N~om', Mask, 79);
  ILst := AddList(3, 6, 47, 9, 3, True);
  Dummy := AddLabel(3, 5, '~F~ichiers', ILst);
  If Mode = 0 Then
  Begin
    Dummy := AddButton(52, 3, 12, '~O~uvrir', cmOK, True);
    Dummy := AddButton(52, 6, 12, '~R~emplacer', cmReplaceBtn, False);
    Dummy := AddButton(52, 9, 12, 'Annuler', cmCancel, False);
    Dummy := AddButton(52, 12, 12, 'Aide', cmHelpBtn, False);
  End
  Else
  Begin
    Dummy := AddButton(52, 3, 12, '~O~K', cmOK, True);
    Dummy := AddButton(52, 6, 12, 'Annuler', cmCancel, False);
    Dummy := AddButton(52, 9, 12, 'Aide', cmHelpBtn, False);
  End;
  IInfo1 := AddCtl(ckStatic, 2, 17, 62, 1, '');
  IInfo2 := AddCtl(ckStatic, 2, 18, 62, 1, '');
  Refresh;
  SetFocus(IIn);
  Done := False;
  Repeat
    Info;
    { panneau d'information en cyan }
    R := DlgExec;
    Case R Of
      cmCancel : Done := True;
      cmHelpBtn : ShowHelpTopic(HelpId);
      cmListSel :
        If (Ctl[ILst].Value < NLItem) And (LKind[Ctl[ILst].Value] = 0) Then
        Begin
          Ctl[IIn].Text := LItems[Ctl[ILst].Value]; Ctl[IIn].SelAll := True;
          Ctl[IIn].CurPos := Length(Ctl[IIn].Text);
        End;
      cmListEnter :
        If Pick(Ctl[ILst].Value) Then
        Begin
          FileDialog := cmOK;
          Done := True;
        End;
      cmOK, cmReplaceBtn :
        Begin
          If DFocus = ILst Then
          Begin
            If Pick(Ctl[ILst].Value) Then
            Begin
              FileDialog := R;
              Done := True;
            End;
          End
          Else If Accept Then
          Begin
            FileDialog := R;
            Done := True;
          End;
        End;
    End;
  Until Done;
  K := 0;
  DlgEnd;
  OpenMask := Mask;
End;

{ boite Changer de repertoire }
Function ChDirDialog : Boolean;
Var IIn, ILst, R, K, V : LongInt; Orig, T, P : String; Done : Boolean;

  Procedure Tree;
  Var Parts : Array[0..31] Of String[80]; NP, J, I : LongInt; S, Acc0 : String; SR : SearchRec; C : Char;
      D0 : LongInt;
  Begin
    LClear;
    For C := 'C' To 'H' Do
      If DirExists(C + ':\') Then LAdd(C + ':\', 2, 0, 0);
    S := AddSlash(DlgDir);
    NP := 0;
    Acc0 := Copy(S, 1, 3);
    LAdd('  ' + Acc0, 3, 0, 0);
    LTime[NLItem - 1] := 3;
    I := 4;
    Parts[0] := Acc0;
    While I <= Length(S) Do
    Begin
      J := I;
      While (J <= Length(S)) And (S[J] <> '\') Do Inc(J);
      Inc(NP);
      Acc0 := Acc0 + Copy(S, I, J - I) + '\';
      Parts[NP] := Acc0;
      LAdd(Spaces(2 + NP * 2) + Copy(S, I, J - I), 3, 0, Length(Acc0));
      I := J + 1;
    End;
    { chemin complet de chaque element : LTime = longueur du prefixe de S }
    D0 := NLItem;
    FindFirst(S + '*.*', Directory, SR);
    While DosError = 0 Do
    Begin
      If ((SR.Attr And Directory) <> 0) And (SR.Name <> '.') And (SR.Name <> '..') Then
        LAdd(Spaces(4 + NP * 2) + UpStr(SR.Name), 1, 0, 0);
      FindNext(SR);
    End;
    LSort(D0, NLItem - 1);
  End;

  Function PathOf(V : LongInt) : String;
  Var S : String;
  Begin
    PathOf := '';
    If (V < 0) Or (V >= NLItem) Then Exit;
    S := AddSlash(DlgDir);
    Case LKind[V] Of
      2 : PathOf := LItems[V];
      3 : PathOf := Copy(S, 1, LTime[V]);
      1 : PathOf := S + Trim(LItems[V]);
    End;
  End;

Begin
  ChDirDialog := False;
  Orig := CurDir;
  DlgDir := Orig;
  DlgBegin(54, 19, 'Changer de r^epertoire', 'CMD_CHDIR');
  IIn := AddInputL(3, 2, 34, '~N~om du r^epertoire', Orig, 79);
  ILst := AddList(3, 6, 34, 10, 1, True);
  Dummy := AddLabel(3, 5, '~A~rborescence', ILst);
  Dummy := AddButton(40, 3, 12, '  ~O~K  ', cmOK, True);
  Dummy := AddButton(40, 6, 12, '~C~hdir', cmChdirBtn, False);
  Dummy := AddButton(40, 9, 12, '~R~etour', cmRevertBtn, False);
  Dummy := AddButton(40, 12, 12, 'Aide', cmHelpBtn, False);
  Tree;
  For K := 0 To NLItem - 1 Do If (LKind[K] = 3) And (LTime[K] = Length(AddSlash(DlgDir))) Then Ctl[ILst].Value := K;
  SetFocus(IIn);
  Done := False;
  Repeat
    R := DlgExec;
    Case R Of
      cmCancel : Done := True;
      cmHelpBtn : ShowHelpTopic('CMD_CHDIR');
      cmListSel :
        Begin
          Ctl[IIn].Text := PathOf(Ctl[ILst].Value);
          Ctl[IIn].SelAll := True; Ctl[IIn].CurPos := Length(Ctl[IIn].Text);
        End;
      cmRevertBtn :
        Begin
          DlgDir := Orig; Tree;
          Ctl[IIn].Text := Orig; Ctl[IIn].SelAll := True;
        End;
      cmListEnter, cmChdirBtn, cmOK :
        Begin
          If (R = cmOK) And (DFocus <> ILst) Then T := Trim(Ctl[IIn].Text)
          Else If (R = cmChdirBtn) And (DFocus <> ILst) Then T := Trim(Ctl[IIn].Text)
          Else T := PathOf(Ctl[ILst].Value);
          If T <> '' Then
          Begin
            If (Length(T) >= 2) And (T[2] = ':') Then P := FullPath(T) Else P := FullPath(AddSlash(DlgDir) + T);
            If DirExists(P) Then
            Begin
              DlgDir := P;
              If R = cmOK Then
              Begin
                {$I-} ChDir(P); {$I+}
                V := IOResult;
                If V = 0 Then
                Begin
                  ChDirDialog := True;
                  Done := True;
                End
                Else ErrorBox(Acc('Impossible de changer de r^epertoire : ') + P);
              End
              Else
              Begin
                Tree;
                Ctl[IIn].Text := P; Ctl[IIn].SelAll := True;
                For K := 0 To NLItem - 1 Do If (LKind[K] = 3) And (LTime[K] = Length(AddSlash(DlgDir))) Then Ctl[ILst].Value := K;
              End;
            End
            Else ErrorBox(Acc('R^epertoire introuvable : ') + P);
          End;
        End;
    End;
  Until Done;
  DlgEnd;
End;

{ ==================================================================== }
{ Partie 12 - Recherche et remplacement (expressions regulieres)       }
{ ==================================================================== }
{ Expressions regulieres a la GREP (celles de l'editeur de TP7) :
    ^  debut de ligne      $  fin de ligne        .  un caractere
    *  zero ou plus        +  un ou plus          ?  zero ou un
    [abc] [a-z] [^0-9]  ensemble                  \c caractere c
  Les correspondances se font ligne par ligne. }

Const
  MaxTok = 80;
  tkChar = 1; tkAny = 2; tkSet = 3; tkBol = 4; tkEol = 5;

Type
  TCharSet = Set Of Char;

Var
  RxKind, RxRep : Array[0..MaxTok - 1] Of Byte;
  RxCh : Array[0..MaxTok - 1] Of Char;
  RxSet : Array[0..MaxTok - 1] Of TCharSet;
  RxN : LongInt;
  RxOk : Boolean;
  RxErr : String;
  RxIgnCase : Boolean;
  RxSubj : String;

Function RxCompile(P : String; IgnCase : Boolean) : Boolean;
Var K : LongInt; C, C2, Lo : Char; Neg : Boolean; S : TCharSet;
Begin
  RxN := 0; RxOk := False; RxErr := '';
  RxIgnCase := IgnCase;
  RxCompile := False;
  K := 1;
  While K <= Length(P) Do
  Begin
    If RxN >= MaxTok Then
    Begin
      RxErr := Acc('Expression trop longue');
      Exit;
    End;
    RxRep[RxN] := 0;
    C := P[K];
    If (C = '^') And (K = 1) Then RxKind[RxN] := tkBol
    Else If (C = '$') And (K = Length(P)) Then RxKind[RxN] := tkEol
    Else If C = '.' Then RxKind[RxN] := tkAny
    Else If C = '[' Then
    Begin
      Inc(K);
      Neg := False;
      If (K <= Length(P)) And (P[K] = '^') Then
      Begin
        Neg := True;
        Inc(K);
      End;
      S := [];
      If (K <= Length(P)) And (P[K] = ']') Then
      Begin
        S := [']'];
        Inc(K);
      End;
      While (K <= Length(P)) And (P[K] <> ']') Do
      Begin
        C := P[K];
        If (C = '\') And (K < Length(P)) Then
        Begin
          Inc(K);
          C := P[K];
        End;
        If (K + 2 <= Length(P)) And (P[K + 1] = '-') And (P[K + 2] <> ']') Then
        Begin
          C2 := P[K + 2];
          For Lo := C To C2 Do S := S + [Lo];
          K := K + 3;
        End
        Else
        Begin
          S := S + [C];
          Inc(K);
        End;
      End;
      If K > Length(P) Then
      Begin
        RxErr := Acc('] manquant');
        Exit;
      End;
      If IgnCase Then
        For Lo := 'A' To 'Z' Do
        Begin
          If Lo In S Then S := S + [LoCase(Lo)];
          If LoCase(Lo) In S Then S := S + [Lo];
        End;
      If Neg Then RxSet[RxN] := [#0..#255] - S Else RxSet[RxN] := S;
      RxKind[RxN] := tkSet;
    End
    Else If (C = '*') Or (C = '+') Or (C = '?') Then
    Begin
      If (RxN = 0) Or (RxKind[RxN - 1] In [tkBol, tkEol]) Or (RxRep[RxN - 1] <> 0) Then
      Begin
        RxErr := Acc('R^ep^etition sans objet : ') + C;
        Exit;
      End;
      If C = '*' Then RxRep[RxN - 1] := 1 Else If C = '+' Then RxRep[RxN - 1] := 2 Else RxRep[RxN - 1] := 3;
      Inc(K);
      Continue;
    End
    Else
    Begin
      If (C = '\') And (K < Length(P)) Then
      Begin
        Inc(K);
        C := P[K];
      End;
      RxKind[RxN] := tkChar;
      If IgnCase Then RxCh[RxN] := UpCase(C) Else RxCh[RxN] := C;
    End;
    Inc(RxN);
    Inc(K);
  End;
  RxOk := True;
  RxCompile := True;
End;

Function RxOne(T, P : LongInt) : Boolean;
Var C : Char;
Begin
  RxOne := False;
  If P > Length(RxSubj) Then Exit;
  C := RxSubj[P];
  Case RxKind[T] Of
    tkAny : RxOne := True;
    tkChar : If RxIgnCase Then RxOne := UpCase(C) = RxCh[T] Else RxOne := C = RxCh[T];
    tkSet : RxOne := C In RxSet[T];
  End;
End;

{ correspondance des jetons T.. a partir de la position P ; rend la
  position qui suit la correspondance, 0 si aucune }
Function RxHere(T, P : LongInt) : LongInt;
Var Q, R, Mn : LongInt;
Begin
  RxHere := 0;
  If T >= RxN Then
  Begin
    RxHere := P;
    Exit;
  End;
  Case RxKind[T] Of
    tkBol :
      Begin
        If P = 1 Then RxHere := RxHere(T + 1, P);
        Exit;
      End;
    tkEol :
      Begin
        If P = Length(RxSubj) + 1 Then RxHere := P;
        Exit;
      End;
  End;
  If RxRep[T] = 0 Then
  Begin
    If RxOne(T, P) Then RxHere := RxHere(T + 1, P + 1);
    Exit;
  End;
  { repetition gloutonne avec retour arriere }
  Q := P;
  While RxOne(T, Q) Do Inc(Q);
  If RxRep[T] = 3 Then Q := MinI(Q, P + 1);
  If RxRep[T] = 2 Then Mn := P + 1 Else Mn := P;
  While Q >= Mn Do
  Begin
    R := RxHere(T + 1, Q);
    If R > 0 Then
    Begin
      RxHere := R;
      Exit;
    End;
    Dec(Q);
  End;
End;

{ premiere correspondance dans S a partir de From (1..) ; Len = longueur }
Function RxFind(Const S : String; From : LongInt; Var Len : LongInt) : LongInt;
Var P, E : LongInt;
Begin
  RxFind := 0;
  RxSubj := S;
  For P := From To Length(S) + 1 Do
  Begin
    E := RxHere(0, P);
    If E > 0 Then
    Begin
      Len := E - P;
      RxFind := P;
      Exit;
    End;
    If (RxN > 0) And (RxKind[0] = tkBol) Then Exit;
  End;
End;

{ recherche simple (ou expression) dans une ligne a partir de From ;
  respecte les options (casse, mots entiers) }
Function FindInLine(Const S : String; From : LongInt; Var Len : LongInt) : LongInt;
Var P, K : LongInt; U, F : String; Ok : Boolean;
Begin
  FindInLine := 0;
  If FindRegex Then
  Begin
    P := From;
    While P <= Length(S) + 1 Do
    Begin
      K := RxFind(S, P, Len);
      If K = 0 Then Exit;
      Ok := True;
      If FindWhole Then
      Begin
        If (K > 1) And IsIdCh(S[K - 1]) Then Ok := False;
        If (K + Len <= Length(S)) And IsIdCh(S[K + Len]) Then Ok := False;
      End;
      If Ok And ((Len > 0) Or (RxN > 0)) Then
      Begin
        FindInLine := K;
        Exit;
      End;
      P := K + 1;
    End;
    Exit;
  End;
  If FindStr = '' Then Exit;
  If FindCase Then
  Begin
    U := S; F := FindStr;
  End
  Else
  Begin
    U := UpStr(S); F := UpStr(FindStr);
  End;
  Len := Length(F);
  P := From;
  While P + Len - 1 <= Length(U) Do
  Begin
    If (U[P] = F[1]) And (Copy(U, P, Len) = F) Then
    Begin
      Ok := True;
      If FindWhole Then
      Begin
        If (P > 1) And IsIdCh(U[P - 1]) Then Ok := False;
        If (P + Len <= Length(U)) And IsIdCh(U[P + Len]) Then Ok := False;
      End;
      If Ok Then
      Begin
        FindInLine := P;
        Exit;
      End;
    End;
    Inc(P);
  End;
End;

{ recherche dans le document D a partir de (L, C) ; en arriere : la
  correspondance qui commence avant (L, C). Bornes : la portee. Rend vrai
  et (FL, FC, FLen) si trouve. }
Function SearchDoc(D, L, C : LongInt; Back : Boolean; Var FL, FC, FLen : LongInt) : Boolean;
Var SL, SC, EL, EC, I, P, Len, Best, BestLen, From : LongInt; S : String;
Begin
  SearchDoc := False;
  If FindBlock And HasBlock(D) Then
  Begin
    SL := Docs[D].BBL; SC := Docs[D].BBC; EL := Docs[D].BEL; EC := Docs[D].BEC;
  End
  Else
  Begin
    SL := 0; SC := 0; EL := DN(D) - 1; EC := DLen(D, EL);
  End;
  If Not Back Then
  Begin
    If PosLess(L, C, SL, SC) Then
    Begin
      L := SL; C := SC;
    End;
    I := L;
    While I <= EL Do
    Begin
      S := DLine(D, I);
      If I = EL Then S := Copy(S, 1, EC);
      If I = L Then From := C + 1 Else From := 1;
      If (I = SL) And (From < SC + 1) Then From := SC + 1;
      P := FindInLine(S, From, Len);
      If P > 0 Then
      Begin
        FL := I; FC := P - 1; FLen := Len;
        SearchDoc := True;
        Exit;
      End;
      Inc(I);
    End;
  End
  Else
  Begin
    If PosLess(EL, EC, L, C) Then
    Begin
      L := EL; C := EC;
    End;
    I := L;
    While I >= SL Do
    Begin
      S := DLine(D, I);
      If I = EL Then S := Copy(S, 1, EC);
      If (I = SL) Then From := SC + 1 Else From := 1;
      Best := 0; BestLen := 0;
      Repeat
        P := FindInLine(S, From, Len);
        If (P > 0) And ((I <> L) Or (P - 1 < C)) Then
        Begin
          Best := P; BestLen := Len;
          From := P + 1;
        End
        Else P := 0;
      Until P = 0;
      If Best > 0 Then
      Begin
        FL := I; FC := Best - 1; FLen := BestLen;
        SearchDoc := True;
        Exit;
      End;
      Dec(I);
    End;
  End;
End;

Procedure AddHist(S : String);
Var K, J : LongInt;
Begin
  If S = '' Then Exit;
  For K := 0 To NFindHist - 1 Do
    If FindHist[K] = S Then
    Begin
      For J := K To NFindHist - 2 Do FindHist[J] := FindHist[J + 1];
      Dec(NFindHist);
      Break;
    End;
  If NFindHist >= MaxHist Then
  Begin
    For J := 0 To MaxHist - 2 Do FindHist[J] := FindHist[J + 1];
    NFindHist := MaxHist - 1;
  End;
  FindHist[NFindHist] := S;
  Inc(NFindHist);
End;

{ mot sous le curseur (texte propose dans Chercher) }
Function WordAt(D, L, C : LongInt) : String;
Var S : String; A, B : LongInt;
Begin
  WordAt := '';
  If (D < 0) Or (L >= DN(D)) Then Exit;
  S := DLine(D, L);
  If C >= Length(S) Then C := Length(S) - 1;
  If C < 0 Then Exit;
  If Not IsIdCh(S[C + 1]) Then
  Begin
    If (C > 0) And IsIdCh(S[C]) Then Dec(C) Else Exit;
  End;
  A := C + 1;
  While (A > 1) And IsIdCh(S[A - 1]) Do Dec(A);
  B := C + 1;
  While (B < Length(S)) And IsIdCh(S[B + 1]) Do Inc(B);
  WordAt := Copy(S, A, B - A + 1);
End;

{ fleche bas dans une ligne de saisie : historique ; la boite l'ouvre
  par le bouton historique ; ici, liste dans une petite boite }
Function PickHist(Var S : String) : Boolean;
Var I, K, R : LongInt;
Begin
  PickHist := False;
  If NFindHist = 0 Then Exit;
  DlgPush;
  DlgBegin(44, 14, 'Historique', 'CMD_CHERCHER');
  LClear;
  For K := NFindHist - 1 DownTo 0 Do LAdd(FindHist[K], 0, 0, 0);
  I := AddList(2, 2, 40, 8, 1, True);
  Dummy := AddButton(8, 11, 12, '  ~O~K  ', cmOK, True);
  Dummy := AddButton(24, 11, 12, 'Annuler', cmCancel, False);
  SetFocus(I);
  Repeat
    R := DlgExec;
  Until R <> cmListSel;
  If (R = cmOK) Or (R = cmListEnter) Then
  Begin
    S := LItems[Ctl[I].Value];
    PickHist := True;
  End;
  DlgEnd;
  DlgPop;
End;

{ boite Chercher (Repl = faux) ou Remplacer ; rend cmOK, cmChangeAll ou
  cmCancel }
Function FindDialog(Repl : Boolean) : LongInt;
Var IF0, IR, IOpt, IDir, IScope, IOrg, R, H, BY : LongInt; S : String;
Begin
  If Repl Then H := 19 Else H := 16;
  If Repl Then DlgBegin(56, H, 'Remplacer', 'CMD_REMPLACER')
  Else DlgBegin(56, H, 'Chercher', 'CMD_CHERCHER');
  IF0 := AddInputL(3, 2, 48, '~T~exte ^a chercher', FindStr, 80);
  If Repl Then IR := AddInputL(3, 4, 48, '~N~ouveau texte', ReplStr, 80) Else IR := -1;
  If Repl Then BY := 7 Else BY := 5;
  IOpt := AddCluster(ckCheck, 3, BY, 26, 'Options', 0);
  AddItemTo(IOpt, '~M~ajuscules/minuscules');
  AddItemTo(IOpt, 'Mots ~e~ntiers seulement');
  AddItemTo(IOpt, 'E~x~pression r^eguli^gre');
  If Repl Then AddItemTo(IOpt, '~D~emander avant');
  Ctl[IOpt].Value := Ord(FindCase) Or (Ord(FindWhole) Shl 1) Or (Ord(FindRegex) Shl 2) Or (Ord(FindPrompt) Shl 3);
  IDir := AddCluster(ckRadio, 31, BY, 22, 'Direction', Ord(FindBack));
  AddItemTo(IDir, 'En ~a~vant');
  AddItemTo(IDir, 'En a~r~ri^gre');
  If Repl Then BY := BY + 6 Else BY := BY + 5;
  IScope := AddCluster(ckRadio, 3, BY - 1, 26, 'Port^ee', Ord(FindBlock));
  AddItemTo(IScope, '~G~lobale');
  AddItemTo(IScope, 'Te~x~te choisi');
  IOrg := AddCluster(ckRadio, 31, BY - 1, 22, 'Origine', Ord(FindEntire));
  AddItemTo(IOrg, 'Depuis le ~c~urseur');
  AddItemTo(IOrg, 'Toute la ~p~ort^ee');
  If Repl Then
  Begin
    Dummy := AddButton(3, H - 3, 12, '  ~O~K  ', cmOK, True);
    Dummy := AddButton(16, H - 3, 15, 'Tout ~c~hanger', cmChangeAll, False);
    Dummy := AddButton(32, H - 3, 11, 'Annuler', cmCancel, False);
    Dummy := AddButton(44, H - 3, 9, 'Aide', cmHelpBtn, False);
  End
  Else
  Begin
    Dummy := AddButton(8, H - 3, 12, '  ~O~K  ', cmOK, True);
    Dummy := AddButton(22, H - 3, 12, 'Annuler', cmCancel, False);
    Dummy := AddButton(36, H - 3, 12, 'Aide', cmHelpBtn, False);
  End;
  SetFocus(IF0);
  DlgHint := Acc('Fl^eche bas dans le texte : historique   Entr^ee : chercher');
  Repeat
    R := DlgExec;
    If R = cmHelpBtn Then
    Begin
      If Repl Then ShowHelpTopic('CMD_REMPLACER') Else ShowHelpTopic('CMD_CHERCHER');
    End;
    If (R = cmInputChg) And (DFocus = IF0) Then
    Begin
      S := Ctl[IF0].Text;
      If PickHist(S) Then
      Begin
        Ctl[IF0].Text := S; Ctl[IF0].CurPos := Length(S); Ctl[IF0].SelAll := True;
      End;
    End;
    If (R = cmOK) Or (R = cmChangeAll) Then
    Begin
      If Ctl[IOpt].Value And 4 <> 0 Then
        If Not RxCompile(Ctl[IF0].Text, (Ctl[IOpt].Value And 1) = 0) Then
        Begin
          ErrorBox(Acc('Expression r^eguli^gre incorrecte : ') + RxErr);
          R := 0;
        End;
      If Ctl[IF0].Text = '' Then R := 0;
    End;
  Until (R = cmOK) Or (R = cmChangeAll) Or (R = cmCancel);
  If R <> cmCancel Then
  Begin
    FindStr := Ctl[IF0].Text;
    If IR >= 0 Then ReplStr := Ctl[IR].Text;
    FindCase := (Ctl[IOpt].Value And 1) <> 0;
    FindWhole := (Ctl[IOpt].Value And 2) <> 0;
    FindRegex := (Ctl[IOpt].Value And 4) <> 0;
    If Repl Then FindPrompt := (Ctl[IOpt].Value And 8) <> 0;
    FindBack := Ctl[IDir].Value = 1;
    FindBlock := Ctl[IScope].Value = 1;
    FindEntire := Ctl[IOrg].Value = 1;
    AddHist(FindStr);
  End;
  DlgEnd;
  FindDialog := R;
  S := '';
End;

{ ==================================================================== }
{ Partie 13 - Commandes de l'editeur                                   }
{ ==================================================================== }

Var
  PrefixKey : Char;            { #0, 'K', 'Q', 'O' (Ctrl+K, Ctrl+Q, Ctrl+O) }
  LiteralNext : Boolean;       { Ctrl+P : caractere suivant tel quel }
  LineSaveD, LineSaveL : LongInt;
  LineSaveS : String;
  DragW, DragKind, DragX, DragY : LongInt;  { 1 selection, 2 deplacement, 3 taille }

Procedure ShowHelpWord(W : String); Forward;

Function EdRows(W : LongInt) : LongInt;
Begin
  EdRows := MaxI(1, Wins[W].Y2 - Wins[W].Y1 - 1);
End;

Function EdCols(W : LongInt) : LongInt;
Begin
  EdCols := MaxI(1, Wins[W].X2 - Wins[W].X1 - 1);
End;

{ garder le curseur visible dans la fenetre W }
Procedure TrackCursor(W : LongInt);
Var D, R, C : LongInt;
Begin
  If (W < 0) Or (Wins[W].Kind <> wkEdit) Then Exit;
  D := Wins[W].Doc;
  If Docs[D].CL >= DN(D) Then Docs[D].CL := DN(D) - 1;
  If Docs[D].CL < 0 Then Docs[D].CL := 0;
  If Docs[D].CC < 0 Then Docs[D].CC := 0;
  If Docs[D].CC > MaxLineLen - 1 Then Docs[D].CC := MaxLineLen - 1;
  R := EdRows(W); C := EdCols(W);
  If Docs[D].CL < Docs[D].TopL Then Docs[D].TopL := Docs[D].CL;
  If Docs[D].CL >= Docs[D].TopL + R Then Docs[D].TopL := Docs[D].CL - R + 1;
  If Docs[D].TopL > MaxI(0, DN(D) - 1) Then Docs[D].TopL := MaxI(0, DN(D) - 1);
  If Docs[D].TopL < 0 Then Docs[D].TopL := 0;
  If Docs[D].CC < Docs[D].LeftC Then Docs[D].LeftC := Docs[D].CC;
  If Docs[D].CC >= Docs[D].LeftC + C Then Docs[D].LeftC := Docs[D].CC - C + 1;
End;

{ centrer la ligne du curseur (aller a une erreur, a une ligne) }
Procedure CenterCursor(W : LongInt);
Var D : LongInt;
Begin
  If (W < 0) Or (Wins[W].Kind <> wkEdit) Then Exit;
  D := Wins[W].Doc;
  Docs[D].TopL := MaxI(0, Docs[D].CL - EdRows(W) Div 2);
  TrackCursor(W);
End;

Function ExpandTabs(Const S : String; TS : LongInt) : String;
Var R : String; K : LongInt;
Begin
  If Pos(#9, S) = 0 Then
  Begin
    ExpandTabs := S;
    Exit;
  End;
  If TS < 1 Then TS := 8;
  R := '';
  For K := 1 To Length(S) Do
    If S[K] = #9 Then
    Begin
      Repeat
        If Length(R) < 255 Then R := R + ' ';
      Until (Length(R) Mod TS = 0) Or (Length(R) >= 255);
    End
    Else If Length(R) < 255 Then R := R + S[K];
  ExpandTabs := R;
End;

{ remplissage optimal : espaces de tete en tabulations }
Function CompressLead(Const S : String; TS : LongInt) : String;
Var N, K : LongInt; R : String;
Begin
  N := 0;
  While (N < Length(S)) And (S[N + 1] = ' ') Do Inc(N);
  If (N < TS) Or (TS < 2) Then
  Begin
    CompressLead := S;
    Exit;
  End;
  R := '';
  For K := 1 To N Div TS Do R := R + #9;
  R := R + Spaces(N Mod TS) + Copy(S, N + 1, 255);
  CompressLead := R;
End;

Function Indent(Const S : String) : LongInt;
Var N : LongInt;
Begin
  N := 0;
  While (N < Length(S)) And (S[N + 1] = ' ') Do Inc(N);
  If N = Length(S) Then N := -1;    { ligne vide ou blanche }
  Indent := N;
End;

{ indentation de la premiere ligne non blanche au-dessus de L }
Function PrevIndent(D, L : LongInt) : LongInt;
Var I, N : LongInt;
Begin
  PrevIndent := 0;
  For I := L DownTo 0 Do
  Begin
    N := Indent(DLine(D, I));
    If N >= 0 Then
    Begin
      PrevIndent := N;
      Exit;
    End;
  End;
End;

Procedure BeginCmd;
Begin
  Inc(UndoGroup);
End;

Procedure SaveLineFor(D : LongInt);
Begin
  If (LineSaveD <> D) Or (LineSaveL <> Docs[D].CL) Then
  Begin
    LineSaveD := D;
    LineSaveL := Docs[D].CL;
    LineSaveS := DLine(D, Docs[D].CL);
  End;
End;

Procedure GotoPos(D, L, C : LongInt);
Begin
  Docs[D].LastPosL := Docs[D].CL; Docs[D].LastPosC := Docs[D].CC;
  Docs[D].CL := MaxI(0, MinI(L, DN(D) - 1));
  Docs[D].CC := MaxI(0, MinI(C, MaxLineLen - 1));
End;

Procedure WordLeft(D : LongInt);
Var S : String; C : LongInt;
Begin
  C := Docs[D].CC;
  S := DLine(D, Docs[D].CL);
  If C > Length(S) Then C := Length(S);
  If C = 0 Then
  Begin
    If Docs[D].CL > 0 Then
    Begin
      Dec(Docs[D].CL);
      Docs[D].CC := DLen(D, Docs[D].CL);
    End;
    Exit;
  End;
  While (C > 0) And Not IsIdCh(S[C]) Do Dec(C);
  While (C > 0) And IsIdCh(S[C]) Do Dec(C);
  Docs[D].CC := C;
End;

Procedure WordRight(D : LongInt);
Var S : String; C : LongInt;
Begin
  C := Docs[D].CC;
  S := DLine(D, Docs[D].CL);
  If C >= Length(S) Then
  Begin
    If Docs[D].CL < DN(D) - 1 Then
    Begin
      Inc(Docs[D].CL);
      S := DLine(D, Docs[D].CL);
      C := 0;
      While (C < Length(S)) And (S[C + 1] = ' ') Do Inc(C);
      Docs[D].CC := C;
    End;
    Exit;
  End;
  While (C < Length(S)) And IsIdCh(S[C + 1]) Do Inc(C);
  While (C < Length(S)) And Not IsIdCh(S[C + 1]) Do Inc(C);
  Docs[D].CC := C;
End;

{ ---- presse-papiers (document 0) ---- }

{ ajoute T au presse-papiers et le choisit (comme TP7 : le presse-papiers
  garde les copies precedentes, le bloc marque la derniere) }
Procedure ClipPut(Var T : TText);
Var L, C, EL, EC : LongInt;
Begin
  L := DN(0) - 1; C := DLen(0, L);
  If (L > 0) Or (C > 0) Then
  Begin
    If InsBreak(0, L, C) Then ;
    L := L + 1; C := 0;
  End;
  If InsText(0, L, C, T, False) Then
  Begin
    TextEnd(T, L, C, EL, EC);
    SetBlock(0, L, C, EL, EC);
    Docs[0].CL := EL; Docs[0].CC := EC;
  End;
  Docs[0].Modified := False;
End;

Function BlockText(D : LongInt; Var T : TText) : Boolean;
Begin
  BlockText := False;
  If Not HasBlock(D) Then Exit;
  GetRange(D, Docs[D].BBL, Docs[D].BBC, Docs[D].BEL, Docs[D].BEC, T);
  BlockText := True;
End;

Procedure EdCopy(D : LongInt);
Var T : TText;
Begin
  TxInit(T);
  If BlockText(D, T) Then
  Begin
    If D <> 0 Then ClipPut(T);
  End;
  TxClear(T);
End;

Function EdDelBlock(D : LongInt) : Boolean;
Begin
  EdDelBlock := False;
  If Not HasBlock(D) Then Exit;
  BeginCmd;
  If DelText(D, Docs[D].BBL, Docs[D].BBC, Docs[D].BEL, Docs[D].BEC) Then
  Begin
    Docs[D].CL := Docs[D].BBL; Docs[D].CC := Docs[D].BBC;
    Docs[D].BHidden := True;
    EdDelBlock := True;
  End
  Else StatusErr := Acc('Ligne trop longue (255 caract^gres au plus)');
  UpdModified(D);
End;

Procedure EdCut(D : LongInt);
Begin
  If Not HasBlock(D) Then Exit;
  EdCopy(D);
  If EdDelBlock(D) Then ;
End;

{ insere T au curseur ; le texte insere devient le bloc }
Procedure EdInsertText(D : LongInt; Var T : TText);
Var L, C, EL, EC : LongInt;
Begin
  BeginCmd;
  L := Docs[D].CL; C := Docs[D].CC;
  If InsText(D, L, C, T, False) Then
  Begin
    TextEnd(T, L, C, EL, EC);
    SetBlock(D, L, C, EL, EC);
    If Not OptPersistent Then Docs[D].BHidden := True;
  End
  Else StatusErr := Acc('Ligne trop longue (255 caract^gres au plus)');
  UpdModified(D);
End;

Procedure EdPaste(D : LongInt);
Var T : TText;
Begin
  TxInit(T);
  If Not BlockText(0, T) Then TxCopy(Docs[0].T, T);
  If (T.N > 1) Or (TxLen(T, 0) > 0) Then
  Begin
    { coller remplace le bloc si les blocs ne sont pas persistants }
    If (Not OptPersistent) And HasBlock(D) Then If EdDelBlock(D) Then ;
    EdInsertText(D, T);
  End;
  TxClear(T);
End;

{ Ctrl+K C : copier le bloc au curseur }
Procedure EdCopyBlock(D : LongInt);
Var T : TText;
Begin
  If Not HasBlock(D) Then Exit;
  If InBlock(D, Docs[D].CL, Docs[D].CC) Then Exit;
  TxInit(T);
  If BlockText(D, T) Then EdInsertText(D, T);
  TxClear(T);
  Docs[D].BHidden := False;
End;

{ Ctrl+K V : deplacer le bloc au curseur }
Procedure EdMoveBlock(D : LongInt);
Var T : TText; L, C, EL, EC, G : LongInt;
Begin
  If Not HasBlock(D) Then Exit;
  If InBlock(D, Docs[D].CL, Docs[D].CC) Then Exit;
  TxInit(T);
  If BlockText(D, T) Then
  Begin
    BeginCmd;
    G := UndoGroup;
    L := Docs[D].CL; C := Docs[D].CC;
    { la position du curseur glisse avec la suppression du bloc }
    AdjDel(L, C, Docs[D].BBL, Docs[D].BBC, Docs[D].BEL, Docs[D].BEC);
    If DelText(D, Docs[D].BBL, Docs[D].BBC, Docs[D].BEL, Docs[D].BEC) Then
    Begin
      UndoGroup := G;
      If InsText(D, L, C, T, False) Then
      Begin
        TextEnd(T, L, C, EL, EC);
        SetBlock(D, L, C, EL, EC);
        Docs[D].CL := L; Docs[D].CC := C;
      End;
    End;
    UpdModified(D);
  End;
  TxClear(T);
End;

{ Ctrl+K I / Ctrl+K U : decaler les lignes du bloc }
Procedure EdIndentBlock(D, Dir : LongInt);
Var L, L2, N : LongInt; S : String;
Begin
  If Not HasBlock(D) Then Exit;
  BeginCmd;
  L2 := Docs[D].BEL;
  If (Docs[D].BEC = 0) And (L2 > Docs[D].BBL) Then Dec(L2);
  For L := Docs[D].BBL To L2 Do
  Begin
    S := DLine(D, L);
    If Dir > 0 Then
    Begin
      If (S <> '') And (Length(S) < MaxLineLen) Then If InsStr(D, L, 0, ' ', False) Then ;
    End
    Else
    Begin
      N := 0;
      If (S <> '') And (S[1] = ' ') Then N := 1;
      If N > 0 Then If DelText(D, L, 0, L, N) Then ;
    End;
  End;
  UpdModified(D);
End;

{ Ctrl+K T : choisir le mot du curseur }
Procedure EdMarkWord(D : LongInt);
Var S : String; A, B, C : LongInt;
Begin
  S := DLine(D, Docs[D].CL);
  C := Docs[D].CC;
  If C >= Length(S) Then C := Length(S) - 1;
  If C < 0 Then Exit;
  If Not IsIdCh(S[C + 1]) Then
  Begin
    { mot suivant }
    While (C < Length(S)) And Not IsIdCh(S[C + 1]) Do Inc(C);
    If C >= Length(S) Then Exit;
  End;
  A := C;
  While (A > 0) And IsIdCh(S[A]) Do Dec(A);
  B := C;
  While (B < Length(S)) And IsIdCh(S[B + 1]) Do Inc(B);
  SetBlock(D, Docs[D].CL, A, Docs[D].CL, B);
End;

Procedure EdMarkLine(D : LongInt);
Begin
  If Docs[D].CL < DN(D) - 1 Then SetBlock(D, Docs[D].CL, 0, Docs[D].CL + 1, 0)
  Else SetBlock(D, Docs[D].CL, 0, Docs[D].CL, DLen(D, Docs[D].CL));
End;

{ ---- frappe et effacement ---- }

Procedure EdTypeChar(D : LongInt; Ch : Char);
Var L, C : LongInt; NewG : Boolean; U : PUndo;
Begin
  L := Docs[D].CL; C := Docs[D].CC;
  SaveLineFor(D);
  If (Not OptPersistent) And HasBlock(D) Then
  Begin
    If EdDelBlock(D) Then ;
    L := Docs[D].CL; C := Docs[D].CC;
  End;
  { nouveau groupe d'annulation sauf si la frappe continue la precedente }
  NewG := True;
  If OptGroupUndo And OptInsert And (Docs[D].UPos > 0) And (Docs[D].UPos = Docs[D].UN) Then
  Begin
    U := UndoAt(D, Docs[D].UPos - 1);
    If (U^.Op = 1) And U^.Typing And (U^.T.N = 1) And (U^.L = L) And (U^.C + TxLen(U^.T, 0) = C) Then NewG := False;
  End;
  If NewG Then BeginCmd;
  If (Not OptInsert) And (C < DLen(D, L)) Then
  Begin
    If DelText(D, L, C, L, C + 1) Then ;
    UndoAt(D, Docs[D].UPos - 1)^.Typing := True;
  End
  Else If MaxI(DLen(D, L), C) >= MaxLineLen Then
  Begin
    StatusErr := Acc('Ligne trop longue (255 caract^gres au plus)');
    Beep;
    Exit;
  End;
  If InsStr(D, L, C, Ch, True) Then Docs[D].CC := C + 1;
  UpdModified(D);
End;

Procedure EdEnter(D : LongInt);
Var L, C, N : LongInt; S : String;
Begin
  BeginCmd;
  L := Docs[D].CL; C := Docs[D].CC;
  S := DLine(D, L);
  If C > Length(S) Then C := Length(S);
  N := 0;
  If OptAutoIndent Then
  Begin
    N := Indent(S);
    If N < 0 Then N := MinI(Docs[D].CC, PrevIndent(D, L));
    If N > C Then N := C;
  End;
  If InsBreak(D, L, C) Then
  Begin
    Docs[D].CL := L + 1; Docs[D].CC := 0;
    { espaces de tete deplaces avec le reste de la ligne : retires }
    S := DLine(D, L + 1);
    C := 0;
    While (C < Length(S)) And (S[C + 1] = ' ') Do Inc(C);
    If C > 0 Then If DelText(D, L + 1, 0, L + 1, C) Then ;
    If (N > 0) And (DLine(D, L + 1) <> '') Then
    Begin
      If InsStr(D, L + 1, 0, Spaces(N), False) Then ;
    End;
    Docs[D].CC := N;
  End;
  UpdModified(D);
End;

Procedure EdBackspace(D : LongInt);
Var L, C, N, P : LongInt; S : String;
Begin
  L := Docs[D].CL; C := Docs[D].CC;
  If (Not OptPersistent) And HasBlock(D) Then
  Begin
    If EdDelBlock(D) Then ;
    Exit;
  End;
  SaveLineFor(D);
  S := DLine(D, L);
  If C > Length(S) Then
  Begin
    Docs[D].CC := C - 1;
    Exit;
  End;
  If C > 0 Then
  Begin
    BeginCmd;
    N := 1;
    If OptBackUnindent And (Trim(Copy(S, 1, C)) = '') Then
    Begin
      { revenir a l'indentation precedente plus petite }
      P := 0;
      For N := L - 1 DownTo 0 Do
      Begin
        P := Indent(DLine(D, N));
        If (P >= 0) And (P < C) Then Break;
        P := 0;
      End;
      If P < 0 Then P := 0;
      N := C - P;
      If N < 1 Then N := 1;
    End;
    If DelText(D, L, C - N, L, C) Then Docs[D].CC := C - N;
  End
  Else If L > 0 Then
  Begin
    BeginCmd;
    P := DLen(D, L - 1);
    If DelText(D, L - 1, P, L, 0) Then
    Begin
      Docs[D].CL := L - 1; Docs[D].CC := P;
    End
    Else StatusErr := Acc('Ligne trop longue (255 caract^gres au plus)');
  End;
  UpdModified(D);
End;

Procedure EdDelete(D : LongInt);
Var L, C : LongInt;
Begin
  L := Docs[D].CL; C := Docs[D].CC;
  If (Not OptPersistent) And HasBlock(D) Then
  Begin
    If EdDelBlock(D) Then ;
    Exit;
  End;
  SaveLineFor(D);
  BeginCmd;
  If C < DLen(D, L) Then
  Begin
    If DelText(D, L, C, L, C + 1) Then ;
  End
  Else If L < DN(D) - 1 Then
  Begin
    { joindre la ligne suivante (completee par des espaces) }
    If C > DLen(D, L) Then If InsStr(D, L, DLen(D, L), Spaces(C - DLen(D, L)), False) Then ;
    If Not DelText(D, L, DLen(D, L), L + 1, 0) Then StatusErr := Acc('Ligne trop longue (255 caract^gres au plus)');
  End;
  UpdModified(D);
End;

Procedure EdDelWord(D : LongInt);
Var L, C, E : LongInt; S : String;
Begin
  L := Docs[D].CL; C := Docs[D].CC;
  S := DLine(D, L);
  If C >= Length(S) Then
  Begin
    EdDelete(D);
    Exit;
  End;
  BeginCmd;
  E := C;
  If IsIdCh(S[E + 1]) Then
    While (E < Length(S)) And IsIdCh(S[E + 1]) Do Inc(E)
  Else If S[E + 1] <> ' ' Then Inc(E);
  While (E < Length(S)) And (S[E + 1] = ' ') Do Inc(E);
  If DelText(D, L, C, L, E) Then ;
  UpdModified(D);
End;

Procedure EdDelLine(D : LongInt);
Var L : LongInt;
Begin
  BeginCmd;
  L := Docs[D].CL;
  If L < DN(D) - 1 Then
  Begin
    If DelText(D, L, 0, L + 1, 0) Then ;
  End
  Else If DelText(D, L, 0, L, DLen(D, L)) Then ;
  Docs[D].CC := 0;
  UpdModified(D);
End;

Procedure EdDelEol(D : LongInt);
Begin
  BeginCmd;
  If Docs[D].CC < DLen(D, Docs[D].CL) Then
    If DelText(D, Docs[D].CL, Docs[D].CC, Docs[D].CL, DLen(D, Docs[D].CL)) Then ;
  UpdModified(D);
End;

{ Ctrl+Q L : retablir la ligne }
Procedure EdRestoreLine(D : LongInt);
Var L : LongInt;
Begin
  If (LineSaveD <> D) Or (LineSaveL <> Docs[D].CL) Then Exit;
  L := Docs[D].CL;
  If DLine(D, L) = LineSaveS Then Exit;
  BeginCmd;
  If DelText(D, L, 0, L, DLen(D, L)) Then
    If InsStr(D, L, 0, LineSaveS, False) Then ;
  UpdModified(D);
End;

Procedure EdTab(D : LongInt);
Var L, C, T, I : LongInt; S, P : String;
Begin
  L := Docs[D].CC; C := L;
  T := 0;
  { tabulation intelligente : debut du mot suivant de la ligne non blanche
    precedente }
  For I := Docs[D].CL - 1 DownTo 0 Do
  Begin
    P := DLine(D, I);
    If Trim(P) = '' Then Continue;
    T := C;
    While (T < Length(P)) And (P[T + 1] <> ' ') Do Inc(T);
    While (T < Length(P)) And (P[T + 1] = ' ') Do Inc(T);
    If T >= Length(P) Then T := 0;
    Break;
  End;
  If T <= C Then T := ((C Div OptTabSize) + 1) * OptTabSize;
  If T > MaxLineLen - 1 Then Exit;
  If OptInsert Then
  Begin
    S := DLine(D, Docs[D].CL);
    If (C >= Length(S)) Then Docs[D].CC := T
    Else If Length(S) + T - C <= MaxLineLen Then
    Begin
      BeginCmd;
      If InsStr(D, Docs[D].CL, C, Spaces(T - C), False) Then Docs[D].CC := T;
      UpdModified(D);
    End;
  End
  Else Docs[D].CC := T;
End;

{ Ctrl+Q [ et Ctrl+Q ] : parenthese, crochet ou accolade correspondante }
Procedure EdMatchPair(D : LongInt; Fwd : Boolean);
Var L, C, Dep, Dir : LongInt; S : String; Op, Cl, Ch : Char;
Begin
  S := DLine(D, Docs[D].CL);
  C := Docs[D].CC;
  If C >= Length(S) Then Exit;
  Ch := S[C + 1];
  Case Ch Of
    '(' : Begin Op := '('; Cl := ')'; Dir := 1; End;
    '[' : Begin Op := '['; Cl := ']'; Dir := 1; End;
    '{' : Begin Op := '{'; Cl := '}'; Dir := 1; End;
    ')' : Begin Op := '('; Cl := ')'; Dir := -1; End;
    ']' : Begin Op := '['; Cl := ']'; Dir := -1; End;
    '}' : Begin Op := '{'; Cl := '}'; Dir := -1; End;
  Else
    Exit;
  End;
  If Fwd And (Dir < 0) Then Exit;
  If (Not Fwd) And (Dir > 0) Then Exit;
  L := Docs[D].CL;
  Dep := 0;
  Repeat
    If (C >= 0) And (C < Length(S)) Then
    Begin
      If S[C + 1] = Op Then Inc(Dep)
      Else If S[C + 1] = Cl Then Dec(Dep);
      If Dep = 0 Then
      Begin
        GotoPos(D, L, C);
        Exit;
      End;
    End;
    C := C + Dir;
    If C < 0 Then
    Begin
      Dec(L);
      If L < 0 Then Exit;
      S := DLine(D, L);
      C := Length(S) - 1;
    End
    Else If C >= Length(S) Then
    Begin
      Inc(L);
      If L >= DN(D) Then Exit;
      S := DLine(D, L);
      C := 0;
      If Length(S) = 0 Then C := -1 + 0;
    End;
  Until False;
End;

{ ---- documents : nouveau, ouvrir, enregistrer, fermer ---- }

Function FreeDoc : LongInt;
Var D : LongInt;
Begin
  FreeDoc := -1;
  For D := 1 To MaxDoc - 1 Do
    If Not Docs[D].Used Then
    Begin
      FreeDoc := D;
      Exit;
    End;
End;

Function DocCount : LongInt;
Var D, N : LongInt;
Begin
  N := 0;
  For D := 1 To MaxDoc - 1 Do If Docs[D].Used Then Inc(N);
  DocCount := N;
End;

Function DocOfFile(N : String) : LongInt;
Var D : LongInt;
Begin
  DocOfFile := -1;
  N := UpStr(N);
  For D := 1 To MaxDoc - 1 Do
    If Docs[D].Used And (UpStr(Docs[D].FileName) = N) Then
    Begin
      DocOfFile := D;
      Exit;
    End;
End;

Procedure ResetSyn(D : LongInt);
Begin
  StValid[D] := 0;
End;

{ nouvelle fenetre d'edition (decalee comme dans TP7) }
Function NewEditWin(D : LongInt) : LongInt;
Var N, X, Y : LongInt;
Begin
  N := 0;
  For X := 0 To MaxWin - 1 Do If Wins[X].Used And (Wins[X].Kind = wkEdit) Then Inc(N);
  X := N Mod 12; Y := DeskTop + N Mod 8;
  If DeskBot - Y < 6 Then Y := DeskTop;
  NewEditWin := NewWin(wkEdit, D, X, Y, ScrW - 1, DeskBot);
End;

Function NewDoc : LongInt;
Var D : LongInt;
Begin
  NewDoc := -1;
  D := FreeDoc;
  If D < 0 Then
  Begin
    ErrorBox(Acc('Trop de fichiers ouverts (32 au plus).'));
    Exit;
  End;
  DocInit(D);
  ResetSyn(D);
  Docs[D].NoName := 'NONAME' + Copy(IStr(100 + NoNameCnt Mod 100), 2, 2) + '.PAS';
  Inc(NoNameCnt);
  If NewEditWin(D) < 0 Then
  Begin
    DocFree(D);
    ErrorBox(Acc('Trop de fen^xtres ouvertes.'));
    Exit;
  End;
  NewDoc := D;
End;

Procedure RecentRemove(N : String);
Var K, J : LongInt;
Begin
  K := 0;
  While K < NRecent Do
    If UpStr(Recent[K]) = UpStr(N) Then
    Begin
      For J := K To NRecent - 2 Do
      Begin
        Recent[J] := Recent[J + 1]; RecentL[J] := RecentL[J + 1];
      End;
      Dec(NRecent);
    End
    Else Inc(K);
End;

Procedure RecentAdd(N : String; L : LongInt);
Var J : LongInt;
Begin
  If N = '' Then Exit;
  RecentRemove(N);
  If NRecent >= MaxRecent Then NRecent := MaxRecent - 1;
  For J := NRecent DownTo 1 Do
  Begin
    Recent[J] := Recent[J - 1]; RecentL[J] := RecentL[J - 1];
  End;
  Recent[0] := N; RecentL[0] := L;
  Inc(NRecent);
End;

{ document NONAME vide et intact (remplace par le premier fichier ouvert) }
Function IsBlankDoc(D : LongInt) : Boolean;
Begin
  IsBlankDoc := (D > 0) And Docs[D].Used And (Docs[D].FileName = '') And Not Docs[D].Modified And
                (DN(D) = 1) And (DLen(D, 0) = 0) And (Docs[D].UN = 0);
End;

{ ouvre un fichier (ou active sa fenetre) ; rend le document }
Function OpenFile(N : String; Line : LongInt) : LongInt;
Var D, W, K, Cut, AW : LongInt; T : TText;
Begin
  OpenFile := -1;
  N := FullPath(N);
  D := DocOfFile(N);
  If D > 0 Then
  Begin
    ActivateWin(WinOfDoc(D));
    OpenFile := D;
    Exit;
  End;
  AW := ActiveWin;
  D := FreeDoc;
  If D < 0 Then
  Begin
    ErrorBox(Acc('Trop de fichiers ouverts (32 au plus).'));
    Exit;
  End;
  DocInit(D);
  ResetSyn(D);
  Docs[D].FileName := N;
  Cut := 0;
  If FileExists(N) Then
  Begin
    TxInit(T);
    Cut := LoadText(N, T);
    If Cut < 0 Then
    Begin
      DocFree(D);
      ErrorBox(Acc('Impossible de lire ') + N);
      Exit;
    End;
    TxClear(Docs[D].T);
    Docs[D].T := T;
    For K := 0 To DN(D) - 1 Do
      If Pos(#9, DLine(D, K)) > 0 Then TxSet(Docs[D].T, K, ExpandTabs(DLine(D, K), OptTabSize));
  End;
  { la fenetre NONAME vide prend la place }
  If (AW >= 0) And (Wins[AW].Kind = wkEdit) And IsBlankDoc(Wins[AW].Doc) Then
  Begin
    DocFree(Wins[AW].Doc);
    Wins[AW].Doc := D;
    W := AW;
  End
  Else W := NewEditWin(D);
  If W < 0 Then
  Begin
    DocFree(D);
    ErrorBox(Acc('Trop de fen^xtres ouvertes.'));
    Exit;
  End;
  If Line > 0 Then
  Begin
    Docs[D].CL := MinI(Line, DN(D) - 1);
    CenterCursor(W);
  End;
  RecentRemove(N);
  If Cut > 0 Then
    InfoBox(IStr(Cut) + Acc(' ligne(s) de plus de 255 caract^gres ont ^et^e coup^ees.'));
  OpenFile := D;
End;

Function DocSaveAs(D : LongInt) : Boolean; Forward;

{ enregistrement d'un document ; faux si annule ou erreur }
Function DocSave(D : LongInt) : Boolean;
Var T : TText; K : LongInt; B : String; F : File;
Begin
  DocSave := False;
  If D <= 0 Then Exit;
  If Docs[D].FileName = '' Then
  Begin
    DocSave := DocSaveAs(D);
    Exit;
  End;
  If OptBackup And FileExists(Docs[D].FileName) Then
  Begin
    B := ChangeExt(Docs[D].FileName, '.BAK');
    EraseFile(B);
    Assign(F, Docs[D].FileName);
    {$I-} Rename(F, B); {$I+}
    If IOResult <> 0 Then ;
  End;
  If OptUseTabs Then
  Begin
    TxInit(T);
    TxCopy(Docs[D].T, T);
    For K := 0 To T.N - 1 Do TxSet(T, K, CompressLead(TxGet(T, K), OptTabSize));
    If Not SaveText(Docs[D].FileName, T) Then
    Begin
      TxClear(T);
      ErrorBox(Acc('Erreur d''^ecriture : ') + Docs[D].FileName);
      Exit;
    End;
    TxClear(T);
  End
  Else If Not SaveText(Docs[D].FileName, Docs[D].T) Then
  Begin
    ErrorBox(Acc('Erreur d''^ecriture : ') + Docs[D].FileName);
    Exit;
  End;
  Docs[D].SaveUPos := Docs[D].UPos;
  Docs[D].Modified := False;
  DocSave := True;
End;

Function DocSaveAs(D : LongInt) : Boolean;
Var N : String; K : LongInt;
Begin
  DocSaveAs := False;
  If D <= 0 Then Exit;
  N := Docs[D].FileName;
  If N = '' Then N := Docs[D].NoName;
  If FileDialog('Enregistrer le fichier sous', N, 1, 'CMD_ENREG') <> cmOK Then Exit;
  N := FullPath(N);
  K := DocOfFile(N);
  If (K > 0) And (K <> D) Then
  Begin
    ErrorBox(N + Acc(' est d^ej^a ouvert dans une autre fen^xtre.'));
    Exit;
  End;
  If FileExists(N) And (UpStr(N) <> UpStr(Docs[D].FileName)) Then
    If MsgBox(N + Acc(' existe d^ej^a. Le remplacer ?'), 'Confirmation', mbYesNo) <> cmYes Then Exit;
  { points d'arret du fichier : suivent le nouveau nom }
  For K := 0 To NBrk - 1 Do
    If (Docs[D].FileName <> '') And (BrkFile[K] = Docs[D].FileName) Then BrkFile[K] := N;
  Docs[D].FileName := N;
  ResetSyn(D);
  DocSaveAs := DocSave(D);
End;

{ demande d'enregistrer un document modifie ; faux si annule }
Function DocCanClose(D : LongInt) : Boolean;
Var R : LongInt;
Begin
  DocCanClose := True;
  If (D <= 0) Or Not Docs[D].Modified Then Exit;
  R := MsgBox(NameOf(DocTitle(D)) + Acc(' a ^et^e modifi^e. Enregistrer ?'), 'Information', mbYesNoCancel);
  If R = cmCancel Then DocCanClose := False
  Else If R = cmYes Then DocCanClose := DocSave(D);
End;

Function CloseWin(W : LongInt) : Boolean;
Var D : LongInt;
Begin
  CloseWin := False;
  If (W < 0) Or Not Wins[W].Used Then Exit;
  If Wins[W].Kind = wkEdit Then
  Begin
    D := Wins[W].Doc;
    If D > 0 Then
    Begin
      If Not DocCanClose(D) Then Exit;
      If Docs[D].FileName <> '' Then RecentAdd(Docs[D].FileName, Docs[D].CL);
      DocFree(D);
    End;
  End;
  CloseWinRaw(W);
  CloseWin := True;
End;

Function SaveAllDocs : Boolean;
Var D : LongInt;
Begin
  SaveAllDocs := True;
  For D := 1 To MaxDoc - 1 Do
    If Docs[D].Used And Docs[D].Modified Then
      If Not DocSave(D) Then
      Begin
        SaveAllDocs := False;
        Exit;
      End;
End;

{ ---- Ctrl+K R / Ctrl+K W : lire et ecrire un bloc ---- }

Procedure EdReadBlock(D : LongInt);
Var N : String; T : TText; K : LongInt;
Begin
  N := '*.PAS';
  If FileDialog('Lire un bloc', N, 0, 'CMD_BLOCS') = cmCancel Then Exit;
  TxInit(T);
  If LoadText(N, T) < 0 Then
  Begin
    ErrorBox(Acc('Impossible de lire ') + N);
    TxClear(T);
    Exit;
  End;
  For K := 0 To T.N - 1 Do TxSet(T, K, ExpandTabs(TxGet(T, K), OptTabSize));
  EdInsertText(D, T);
  Docs[D].BHidden := False;
  TxClear(T);
End;

Procedure EdWriteBlock(D : LongInt);
Var N : String; T : TText;
Begin
  If Not HasBlock(D) Then Exit;
  N := '*.PAS';
  If FileDialog(Acc('^Ecrire le bloc'), N, 1, 'CMD_BLOCS') <> cmOK Then Exit;
  If FileExists(N) Then
    If MsgBox(N + Acc(' existe d^ej^a. Le remplacer ?'), 'Confirmation', mbYesNo) <> cmYes Then Exit;
  TxInit(T);
  If BlockText(D, T) Then
    If Not SaveText(N, T) Then ErrorBox(Acc('Erreur d''^ecriture : ') + N);
  TxClear(T);
End;

{ impression : PRN ou fichier }
Procedure PrintDoc(D : LongInt; BlockOnly : Boolean);
Var F : Text; T : TText; K, R : LongInt; N : String;
Begin
  If D < 0 Then Exit;
  TxInit(T);
  If BlockOnly And HasBlock(D) Then
  Begin
    If BlockText(D, T) Then ;
  End
  Else TxCopy(Docs[D].T, T);
  If PrnDest = 1 Then N := PrnFile Else N := 'PRN';
  Assign(F, N);
  {$I-} Rewrite(F); {$I+}
  R := IOResult;
  If R <> 0 Then
  Begin
    ErrorBox(Acc('Impossible d''ouvrir ') + N + Acc(' (Fichier, Configuration de l''imprimante).'));
    TxClear(T);
    Exit;
  End;
  For K := 0 To T.N - 1 Do
  Begin
    {$I-} WriteLn(F, TxGet(T, K)); {$I+}
    If IOResult <> 0 Then
    Begin
      ErrorBox(Acc('Erreur d''impression sur ') + N);
      Break;
    End;
  End;
  {$I-} Write(F, #12); Close(F); {$I+}
  If IOResult <> 0 Then ;
  StatusInfo := IStr(T.N) + Acc(' ligne(s) imprim^ee(s) sur ') + N;
  TxClear(T);
End;

{ ---- touches de l'editeur ---- }

{ deplacement avec Maj : etend le bloc depuis l'ancre }
Procedure SelStart(D : LongInt; Var E : TEvent);
Begin
  If ShiftDown(E) Then
  Begin
    If Not Docs[D].SelActive Then
    Begin
      If HasBlock(D) And (Docs[D].BEL = Docs[D].CL) And (Docs[D].BEC = Docs[D].CC) Then
      Begin
        Docs[D].SelAnchorL := Docs[D].BBL; Docs[D].SelAnchorC := Docs[D].BBC;
      End
      Else If HasBlock(D) And (Docs[D].BBL = Docs[D].CL) And (Docs[D].BBC = Docs[D].CC) Then
      Begin
        Docs[D].SelAnchorL := Docs[D].BEL; Docs[D].SelAnchorC := Docs[D].BEC;
      End
      Else
      Begin
        Docs[D].SelAnchorL := Docs[D].CL; Docs[D].SelAnchorC := Docs[D].CC;
      End;
      Docs[D].SelActive := True;
    End;
  End
  Else Docs[D].SelActive := False;
End;

Procedure SelEnd(D : LongInt; Var E : TEvent);
Begin
  If ShiftDown(E) And Docs[D].SelActive Then
  Begin
    SetBlock(D, Docs[D].SelAnchorL, Docs[D].SelAnchorC, Docs[D].CL, Docs[D].CC);
    If Not HasBlock(D) Then Docs[D].BHidden := True;
  End
  Else If (Not OptPersistent) And HasBlock(D) Then Docs[D].BHidden := True;
End;

{ touches de deplacement ; vrai si traitee }
Function EdMoveKey(W : LongInt; Var E : TEvent) : Boolean;
Var D, K, R : LongInt;
Begin
  EdMoveKey := True;
  D := Wins[W].Doc;
  K := E.Key;
  R := EdRows(W);
  { touches WordStar }
  Case K Of
    5 : K := kbUp;         { Ctrl+E }
    24 : K := kbDown;      { Ctrl+X }
    19 : K := kbLeft;      { Ctrl+S }
    4 : K := kbRight;      { Ctrl+D }
    1 : K := kbCtLeft;     { Ctrl+A }
    6 : K := kbCtRight;    { Ctrl+F }
    18 : K := kbPgUp;      { Ctrl+R }
    3 : K := kbPgDn;       { Ctrl+C }
  End;
  { les codes de touches etendues ne tiennent pas dans un ensemble }
  Begin
    If (K <> kbUp) And (K <> kbDown) And (K <> kbLeft) And (K <> kbRight) And (K <> kbHome) And
       (K <> kbEnd) And (K <> kbPgUp) And (K <> kbPgDn) And (K <> kbCtLeft) And (K <> kbCtRight) And
       (K <> kbCtHome) And (K <> kbCtEnd) And (K <> kbCtPgUp) And (K <> kbCtPgDn) And (K <> 23) And (K <> 26) Then
    Begin
      EdMoveKey := False;
      Exit;
    End;
  End;
  SelStart(D, E);
  If K = kbUp Then
  Begin
    If Docs[D].CL > 0 Then Dec(Docs[D].CL);
  End
  Else If K = kbDown Then
  Begin
    If Docs[D].CL < DN(D) - 1 Then Inc(Docs[D].CL);
  End
  Else If K = kbLeft Then
  Begin
    If Docs[D].CC > 0 Then Dec(Docs[D].CC);
  End
  Else If K = kbRight Then
  Begin
    If Docs[D].CC < MaxLineLen - 1 Then Inc(Docs[D].CC);
  End
  Else If K = kbHome Then
  Begin
    Docs[D].CC := 0;
  End
  Else If K = kbEnd Then Docs[D].CC := DLen(D, Docs[D].CL)
  Else If K = kbPgUp Then
  Begin
    Docs[D].CL := MaxI(0, Docs[D].CL - (R - 1));
    Docs[D].TopL := MaxI(0, Docs[D].TopL - (R - 1));
  End
  Else If K = kbPgDn Then
  Begin
    Docs[D].CL := MinI(DN(D) - 1, Docs[D].CL + (R - 1));
    Docs[D].TopL := MaxI(0, MinI(DN(D) - 1, Docs[D].TopL + (R - 1)));
  End
  Else If K = kbCtLeft Then WordLeft(D)
  Else If K = kbCtRight Then WordRight(D)
  Else If K = kbCtHome Then Docs[D].CL := Docs[D].TopL
  Else If K = kbCtEnd Then Docs[D].CL := MinI(DN(D) - 1, Docs[D].TopL + R - 1)
  Else If K = kbCtPgUp Then GotoPos(D, 0, 0)
  Else If K = kbCtPgDn Then GotoPos(D, DN(D) - 1, DLen(D, DN(D) - 1))
  Else If K = 23 Then
  Begin
    { Ctrl+W : defiler vers le haut }
    If Docs[D].TopL > 0 Then
    Begin
      Dec(Docs[D].TopL);
      If Docs[D].CL >= Docs[D].TopL + R Then Dec(Docs[D].CL);
    End;
  End
  Else If K = 26 Then
  Begin
    { Ctrl+Z : defiler vers le bas }
    If Docs[D].TopL < DN(D) - 1 Then
    Begin
      Inc(Docs[D].TopL);
      If Docs[D].CL < Docs[D].TopL Then Inc(Docs[D].CL);
    End;
  End;
  If Docs[D].CL >= DN(D) Then Docs[D].CL := DN(D) - 1;
  SelEnd(D, E);
  TrackCursor(W);
End;

Procedure ExecCmd(Cmd : LongInt); Forward;

{ Ctrl+K x }
Procedure EdPrefixK(W : LongInt; Ch : Char);
Var D, N : LongInt;
Begin
  D := Wins[W].Doc;
  Case UpCase(Ch) Of
    'B' :
      Begin
        If Docs[D].BHidden Then
        Begin
          Docs[D].BEL := Docs[D].CL; Docs[D].BEC := Docs[D].CC;
          If Docs[D].BEL = 0 Then ;
        End;
        Docs[D].BBL := Docs[D].CL; Docs[D].BBC := MinI(Docs[D].CC, DLen(D, Docs[D].CL));
        Docs[D].BHidden := False;
      End;
    'K' :
      Begin
        If Docs[D].BHidden Then
        Begin
          Docs[D].BBL := Docs[D].CL; Docs[D].BBC := Docs[D].CC;
        End;
        Docs[D].BEL := Docs[D].CL; Docs[D].BEC := MinI(Docs[D].CC, DLen(D, Docs[D].CL));
        Docs[D].BHidden := False;
      End;
    'T' : EdMarkWord(D);
    'L' : EdMarkLine(D);
    'C' : EdCopyBlock(D);
    'V' : EdMoveBlock(D);
    'Y' : If EdDelBlock(D) Then ;
    'H' : Docs[D].BHidden := Not Docs[D].BHidden;
    'I' : EdIndentBlock(D, 1);
    'U' : EdIndentBlock(D, -1);
    'R' : EdReadBlock(D);
    'W' : EdWriteBlock(D);
    'P' : PrintDoc(D, True);
    'S' : If DocSave(D) Then ;
    'D' : ExecCmd(cmMenuBar);
    '0'..'9' :
      Begin
        N := Ord(Ch) - 48;
        Docs[D].Marks[N] := Docs[D].CL * 256 + MinI(Docs[D].CC, 255);
        StatusInfo := Acc('Marque ') + Ch + Acc(' plac^ee');
      End;
  End;
  TrackCursor(W);
End;

{ Ctrl+Q x }
Procedure EdPrefixQ(W : LongInt; Ch : Char);
Var D, N, R : LongInt;
Begin
  D := Wins[W].Doc;
  R := EdRows(W);
  Case UpCase(Ch) Of
    'F' : ExecCmd(cmFind);
    'A' : ExecCmd(cmReplace);
    'L' : EdRestoreLine(D);
    'Y' : EdDelEol(D);
    'B' : If Not Docs[D].BHidden Then GotoPos(D, Docs[D].BBL, Docs[D].BBC);
    'K' : If Not Docs[D].BHidden Then GotoPos(D, Docs[D].BEL, Docs[D].BEC);
    'E' : Docs[D].CL := Docs[D].TopL;
    'X' : Docs[D].CL := MinI(DN(D) - 1, Docs[D].TopL + R - 1);
    'R' : GotoPos(D, 0, 0);
    'C' : GotoPos(D, DN(D) - 1, DLen(D, DN(D) - 1));
    'S' : Docs[D].CC := 0;
    'D' : Docs[D].CC := DLen(D, Docs[D].CL);
    'P' : GotoPos(D, Docs[D].LastPosL, Docs[D].LastPosC);
    'W' : ExecCmd(cmLastError);
    '[' : EdMatchPair(D, True);
    ']' : EdMatchPair(D, False);
    '0'..'9' :
      Begin
        N := Docs[D].Marks[Ord(Ch) - 48];
        If N >= 0 Then GotoPos(D, N Div 256, N Mod 256);
      End;
  End;
  TrackCursor(W);
End;

{ Ctrl+O x }
Procedure EdPrefixO(W : LongInt; Ch : Char);
Var D : LongInt;
Begin
  D := Wins[W].Doc;
  Case UpCase(Ch) Of
    'I' : Begin OptAutoIndent := Not OptAutoIndent; If OptAutoIndent Then StatusInfo := Acc('Indentation automatique') Else StatusInfo := Acc('Sans indentation automatique'); End;
    'T' : Begin OptUseTabs := Not OptUseTabs; If OptUseTabs Then StatusInfo := Acc('Tabulations ^a l''enregistrement') Else StatusInfo := Acc('Espaces ^a l''enregistrement'); End;
    'F' : Begin OptOptimalFill := Not OptOptimalFill; StatusInfo := Acc('Remplissage optimal chang^e'); End;
    'U' : Begin OptBackUnindent := Not OptBackUnindent; StatusInfo := Acc('Retour arri^gre d^esindente chang^e'); End;
    'O' : ExecCmd(cmInsertOptions);
  End;
End;

{ touche dans une fenetre d'edition ; vrai si traitee }
Function EditKey(W : LongInt; Var E : TEvent) : Boolean;
Var D, K : LongInt; Ch : Char;
Begin
  EditKey := True;
  D := Wins[W].Doc;
  K := E.Key;
  If LiteralNext Then
  Begin
    LiteralNext := False;
    If (K > 0) And (K < 256) Then
    Begin
      BeginCmd;
      EdTypeChar(D, Chr(K));
    End;
    TrackCursor(W);
    Exit;
  End;
  If PrefixKey <> #0 Then
  Begin
    Ch := #0;
    If (K > 0) And (K < 32) Then Ch := Chr(K + 64)
    Else If (K >= 32) And (K < 256) Then Ch := Chr(K);
    Case PrefixKey Of
      'K' : EdPrefixK(W, Ch);
      'Q' : EdPrefixQ(W, Ch);
      'O' : EdPrefixO(W, Ch);
    End;
    PrefixKey := #0;
    TrackCursor(W);
    Exit;
  End;
  If EdMoveKey(W, E) Then Exit;
  If (K = kbIns) And ShiftDown(E) Then EdPaste(D)
  Else If (K = kbDel) And ShiftDown(E) Then EdCut(D)
  Else If K = kbCtIns Then EdCopy(D)
  Else If K = kbCtDel Then
  Begin
    If EdDelBlock(D) Then ;
  End
  Else If (K = kbIns) Or (K = 22) Then OptInsert := Not OptInsert
  Else If (K = kbDel) Or (K = 7) Then EdDelete(D)
  Else If K = kbBack Then EdBackspace(D)
  Else If K = kbEnter Then
  Begin
    If OptInsert Then EdEnter(D)
    Else
    Begin
      { refrappe : Entree va au debut de la ligne suivante }
      If Docs[D].CL = DN(D) - 1 Then EdEnter(D)
      Else
      Begin
        Inc(Docs[D].CL);
        Docs[D].CC := MaxI(0, Indent(DLine(D, Docs[D].CL)));
      End;
    End;
  End
  Else If K = kbTab Then EdTab(D)
  Else If K = 20 Then EdDelWord(D)                        { Ctrl+T }
  Else If K = 25 Then EdDelLine(D)                        { Ctrl+Y }
  Else If K = 14 Then                                     { Ctrl+N }
  Begin
    BeginCmd;
    If InsBreak(D, Docs[D].CL, Docs[D].CC) Then ;
    UpdModified(D);
  End
  Else If K = 11 Then PrefixKey := 'K'
  Else If K = 17 Then PrefixKey := 'Q'
  Else If K = 15 Then PrefixKey := 'O'
  Else If K = 16 Then LiteralNext := True                 { Ctrl+P }
  Else If K = 12 Then ExecCmd(cmSearchAgain)              { Ctrl+L }
  Else If K = 21 Then ExecCmd(cmUndo)                     { Ctrl+U : annuler }
  Else If K = kbAlBack Then
  Begin
    If ShiftDown(E) Then ExecCmd(cmRedo) Else ExecCmd(cmUndo);
  End
  Else If (K >= 32) And (K < 256) Then
  Begin
    EdTypeChar(D, Chr(K));
  End
  Else EditKey := False;
  TrackCursor(W);
End;

{ ==================================================================== }
{ Partie 14 - Compilation (OS2PC), execution, debogage                 }
{ ==================================================================== }
{ Le texte de l'editeur (meme non enregistre) est ecrit dans
  TURBO$$$.PAS (repertoire temporaire) precede d'une ligne de directives
  ({$R+,I-,...} et {$M pile,tasmin,tasmax} des Options) : les numeros de
  ligne d'OS2PC sont diminues de cette ligne. OS2PC tourne en
  arriere-plan (DosExecPgm asynchrone), sa sortie standard dans
  TURBO$$$.OUT ; la boite Compilation suit sa progression par la memoire
  partagee \SHAREMEM\OS2PC.PRG (option -PRG). Echap l'interrompt. }

Const
  DirOffset = 1;               { ligne de directives ajoutee en tete }

Var
  CompBusy, CompCancel : Boolean;
  CompPid : LongInt;
  CompMainName, CompCurName : String;
  CompSig : String;            { options de la derniere compilation }
  CompDoc, CompEdits : LongInt;
  CompTmp : String;
  RunPid, RunKind : LongInt;   { 0 aucun, 1 PM, 2 debogueur }
  DbgSym : String;
  PendAfter : LongInt;         { 0, 1 executer, 2 deboguer apres la compilation }
  OutF : Text;

Procedure MsgClear;
Begin
  MsgN := 0; MsgCur := 0;
End;

Procedure MsgAdd(T, F : String; L, C : LongInt);
Begin
  If MsgN >= MaxMsg Then Exit;
  MsgText[MsgN] := T;
  MsgFile[MsgN] := F;
  MsgLine[MsgN] := L;
  MsgCol[MsgN] := C;
  Inc(MsgN);
End;

Function TargetName(K : LongInt) : String;
Begin
  Case K Of
    1 : TargetName := 'OS/2 LX';
    2 : TargetName := 'MS-DOS 16 bits';
    3 : TargetName := 'Linux 32 bits';
    4 : TargetName := 'Linux 64 bits';
    5 : TargetName := 'macOS 64 bits';
    6 : TargetName := 'macOS 64 bits ARM';
    7 : TargetName := 'Android ARM64';
  Else
    TargetName := 'OS/2 PE';
  End;
End;

Function TPVerSw(K : LongInt) : String;
Begin
  Case K Of
    1 : TPVerSw := '-tp6';
    2 : TPVerSw := '-tp55';
    3 : TPVerSw := '-tp5';
    4 : TPVerSw := '-tp4';
  Else
    TPVerSw := '-tp7';
  End;
End;

Function SwC(B : Boolean; C : Char) : String;
Begin
  If B Then SwC := C + '+' Else SwC := C + '-';
End;

{ ligne de directives ajoutee en tete du source compile (directives
  qu'OS2PC respecte : I R B Q A N G X, plus $M) }
Function DirectiveLine : String;
Var S : String;
Begin
  S := '{$' + SwC(SwA, 'A') + ',' + SwC(SwB, 'B') + ',' + SwC(SwG, 'G') + ',' + SwC(SwI, 'I') + ',' +
       SwC(SwN, 'N') + ',' + SwC(SwQ, 'Q') + ',' + SwC(SwR, 'R') + ',' + SwC(SwX, 'X') + '}';
  If TargetKind <> 2 Then S := S + '{$M ' + IStr(StackSize) + ',' + IStr(HeapMin) + ',' + IStr(HeapMax) + '}';
  DirectiveLine := S;
End;

{ arguments d'OS2PC (sans le source et l'executable) }
Function CompilerArgs(ForDebug : Boolean) : String;
Var A : String; M : LongInt;
Begin
  A := '-v -w ';
  Case TargetKind Of
    1 : A := A + '-COS2LX ';
    2 : A := A + '-CD ';
    3 : A := A + '-CLINUX32 ';
    4 : A := A + '-CLINUX64 ';
    5 : A := A + '-CMACOS64 ';
    6 : A := A + '-CMACOSARM64 ';
    7 : A := A + '-CANDROID64 ';
  End;
  A := A + TPVerSw(TPVer) + ' ';
  If CondDefs <> '' Then A := A + '-D' + CondDefs + ' ';
  If OptDebugInfo Then A := A + '-V ';
  M := MapKind;
  If ForDebug Then M := 3;
  Case M Of
    1 : A := A + '-GS ';
    2 : A := A + '-GP ';
    3 : A := A + '-GD ';
  End;
  { cible -CD : -I, -U et -O viennent de DosDirArgs (repertoire du source) }
  If TargetKind <> 2 Then
  Begin
    If DirInc <> '' Then A := A + '-I' + DirInc + ' ';
    If DirUnit <> '' Then A := A + '-U' + DirUnit + ' ';
    If DirObj <> '' Then A := A + '-O' + DirObj + ' ';
  End;
  CompilerArgs := A;
End;

{ cible -CD (demande 255) : OS2PC.EXE d'OS2-Zero a le moteur DOS 16 bits,
  qui compile les unites une a une comme Turbo Pascal ; le source
  temporaire etant dans TempDir, les unites, les fichiers d'inclusion et
  les fichiers objets sont cherches dans le repertoire du source, puis
  dans ceux d'Options, Repertoires }
Function DosDirArgs(Src : String) : String;
Var Dir, A : String;
Begin
  DosDirArgs := '';
  If TargetKind <> 2 Then Exit;
  Dir := DirOf(FullPath(Src));
  If (Length(Dir) > 3) And (Dir[Length(Dir)] = '\') Then Dir := Copy(Dir, 1, Length(Dir) - 1);
  A := '-I' + Dir;
  If DirInc <> '' Then A := A + ';' + DirInc;
  A := A + ' -U' + Dir;
  If DirUnit <> '' Then A := A + ';' + DirUnit;
  A := A + ' -O' + Dir;
  If DirObj <> '' Then A := A + ';' + DirObj;
  DosDirArgs := A + ' ';
End;

{ source a compiler : Primary = fichier principal (Make, Build,
  Executer) s'il y en a un, sinon la fenetre d'edition active }
Function SourceFor(Primary : Boolean; Var D : LongInt) : String;
Var W : LongInt;
Begin
  SourceFor := '';
  D := -1;
  If Primary And (PrimaryFile <> '') Then
  Begin
    D := DocOfFile(PrimaryFile);
    SourceFor := PrimaryFile;
    Exit;
  End;
  W := ActiveWin;
  If (W < 0) Or (Wins[W].Kind <> wkEdit) Or (Wins[W].Doc = 0) Then W := TopEditWin;
  If W < 0 Then Exit;
  D := Wins[W].Doc;
  If Docs[D].FileName <> '' Then SourceFor := Docs[D].FileName
  Else SourceFor := AddSlash(WorkDir) + Docs[D].NoName;
End;

{ executable produit pour le source Src }
Function ExeFor(Src : String) : String;
Var E, Dir : String;
Begin
  If TargetKind = 2 Then E := ChangeExt(NameOf(Src), '.EXE')
  { cibles Linux : pas d'extension ; le noyau lance l'ELF par ELFRUN }
  Else If TargetKind >= 3 Then E := ChangeExt(NameOf(Src), '')
  Else E := ChangeExt(NameOf(Src), '.EXE');
  If DestMemory Then Dir := TempDir
  Else If DirExe <> '' Then Dir := AddSlash(DirExe)
  Else Dir := DirOf(Src);
  If Dir = '' Then Dir := AddSlash(WorkDir);
  If Not DestMemory Then
    If Not CanReplace(Dir + E) Then
    Begin
      If CanReplace(AddSlash(WorkDir) + E) Then Dir := AddSlash(WorkDir)
      Else Dir := TempDir;
    End;
  ExeFor := Dir + E;
End;

{ ecrit le source a compiler (texte de l'editeur ou fichier) dans
  TURBO$$$.PAS ; faux en cas d'erreur }
Function WriteCompSource(Src : String; D : LongInt) : Boolean;
Var T : TText; Cut : LongInt;
Begin
  WriteCompSource := False;
  TxInit(T);
  If D > 0 Then TxCopy(Docs[D].T, T)
  Else
  Begin
    Cut := LoadText(Src, T);
    If Cut < 0 Then
    Begin
      ErrorBox(Acc('Fichier introuvable : ') + Src);
      Exit;
    End;
  End;
  TxIns(T, 0, DirectiveLine);
  CompTmp := TempDir + 'TURBO$$$.PAS';
  If Not SaveText(CompTmp, T) Then
  Begin
    TxClear(T);
    ErrorBox(Acc('Impossible d''^ecrire ') + CompTmp);
    Exit;
  End;
  TxClear(T);
  WriteCompSource := True;
End;

Function FreeMemK : LongInt;
Var V : LongInt;
Begin
  V := 0;
  If DosQuerySysInfo(19, 19, LongInt(@V), 4) <> 0 Then V := 0;
  FreeMemK := V Div 1024;
End;

Function PhaseName(P : LongInt) : String;
Begin
  Case P Of
    1 : PhaseName := Acc('lecture du source');
    2 : PhaseName := Acc('d^eclarations');
    3 : PhaseName := Acc('proc^edures');
    4 : PhaseName := Acc('g^en^eration du code');
    5 : PhaseName := Acc('^ecriture de l''ex^ecutable');
    9 : PhaseName := Acc('termin^e');
  Else
    PhaseName := '';
  End;
End;

{ boite Compilation (comme celle de TP7) ; Final : '' pendant la
  compilation, sinon le message de fin }
Procedure DrawCompBox(Final : String; FinalAt : LongInt);
Var X, Y, W, H, Ln, Tot, Ph : LongInt; A : LongInt; Dst : String;
Begin
  W := 52; H := 11;
  X := (ScrW - W) Div 2; Y := MaxI(1, (ScrH - H) Div 2 - 1);
  A := Pal[clDlg];
  FillR(X, Y, X + W - 1, Y + H - 1, ' ', A);
  Frame(X, Y, X + W - 1, Y + H - 1, Pal[clDlgFrame], True);
  FrameTitle(X, X + W - 1, Y, 'Compilation', Pal[clDlgFrame]);
  Shadow(X, Y, X + W - 1, Y + H - 1);
  Ln := 0; Tot := 0; Ph := 0;
  If PrgMem <> 0 Then
  Begin
    Ph := RdL(PrgMem + 4); Ln := RdL(PrgMem + 8); Tot := RdL(PrgMem + 12);
  End;
  If Final <> '' Then
  Begin
    Ln := LastLines; Tot := LastLines;
  End;
  If Ln > 0 Then Ln := MaxI(0, Ln - DirOffset);
  If Tot > 0 Then Tot := MaxI(0, Tot - DirOffset);
  PutS(X + 3, Y + 2, Acc('Fichier principal : ') + Copy(CompMainName, 1, 24), A);
  PutS(X + 3, Y + 3, Acc('Compilation de    : ') + Copy(CompCurName, 1, 24), A);
  If DestMemory Then Dst := Acc('M^emoire') Else Dst := 'Disque';
  PutS(X + 3, Y + 5, 'Destination    : ' + Dst, A);
  PutS(X + 32, Y + 5, Acc('Ligne : ') + IStrW(Ln, 7), A);
  PutS(X + 3, Y + 6, Acc('M^emoire libre : ') + IStr(FreeMemK) + ' Ko', A);
  PutS(X + 32, Y + 6, Acc('Total : ') + IStrW(Tot, 7), A);
  If Final = '' Then
  Begin
    If Ph > 0 Then PutS(X + 3, Y + 8, PadR(Acc('Phase : ') + PhaseName(Ph), W - 6), A);
    PutS(X + 3, Y + 9, Acc('^Echap : interrompre'), (A And $F0) Or $08);
  End
  Else PutS(X + (W - Length(Final)) Div 2, Y + 8, Final, FinalAt);
End;

{ lance Prog (ArgBuf pret) en arriere-plan, sortie standard dans OutN ;
  attend sa fin (boite de compilation si Box) ; rend le code de retour,
  -1 s'il n'a pas pu etre lance (R = code d'erreur), -2 si interrompu }
Function RunCapture(Prog, OutN : String; Box : Boolean; Var R : LongInt) : LongInt;
Var Res : Array[0..1] Of LongInt; PL : ^LongInt; Pid, K, W, LastL, LastP : LongInt; E : TEvent;
Begin
  RunCapture := -1;
  Assign(OutF, OutN);
  {$I-} Rewrite(OutF); {$I+}
  R := IOResult;
  If R <> 0 Then Exit;
  PL := @OutF;
  Dummy := SetStdHandle(-11, PL^);
  Res[0] := 0; Res[1] := 0;
  R := DosExecPgm(LongInt(@FailBuf), 64, 2, LongInt(@ArgBuf), 0, LongInt(@Res), Z(Prog));
  Dummy := SetStdHandle(-11, 0);
  If R <> 0 Then
  Begin
    Close(OutF);
    Exit;
  End;
  CompPid := Res[0];
  CompBusy := True;
  LastL := -1; LastP := -1;
  If Box And Not TestMode Then
  Begin
    PushScreen;
    DrawCompBox('', 0);
    CurOn := False;
    Flush;
  End;
  Repeat
    Res[0] := 0; Res[1] := 0; Pid := 0;
    W := DosWaitChild(0, 1, LongInt(@Res), LongInt(@Pid), CompPid);
    If W <> 129 Then Break;
    If Box And Not TestMode And (PrgMem <> 0) Then
      If (RdL(PrgMem + 8) <> LastL) Or (RdL(PrgMem + 4) <> LastP) Then
      Begin
        LastL := RdL(PrgMem + 8); LastP := RdL(PrgMem + 4);
        PeekScreen;
        DrawCompBox('', 0);
        Flush;
      End;
    If Not TestMode Then
      While PeekEvent(E) Do
        If (E.What = evKey) And ((E.Key = kbEsc) Or (E.Key = 3)) Then
        Begin
          CompCancel := True;
          Dummy := DosKillProcess(1, CompPid);
        End;
    Dummy := DosSleep(30);
  Until False;
  CompBusy := False;
  Close(OutF);
  If Box And Not TestMode Then PopScreen;
  If W <> 0 Then Res[1] := 0;
  If CompCancel Then RunCapture := -2 Else RunCapture := Res[1];
  R := 0;
End;

Function NumAfter(S, Key : String) : LongInt;
Var P, V : LongInt;
Begin
  NumAfter := 0;
  P := Pos(Key, S);
  If P = 0 Then Exit;
  P := P + Length(Key);
  While (P <= Length(S)) And (S[P] = ' ') Do Inc(P);
  V := 0;
  While (P <= Length(S)) And (S[P] >= '0') And (S[P] <= '9') Do
  Begin
    V := V * 10 + Ord(S[P]) - 48;
    Inc(P);
  End;
  NumAfter := V;
End;

{ NOM(ligne) ... de la liste des identificateurs non declares : lignes
  corrigees de la ligne de directives }
Function FixIdList(S : String; Var FirstName : String; Var FirstLine : LongInt) : String;
Var R, Nm : String; K, V : LongInt;
Begin
  R := ''; FirstName := ''; FirstLine := -1;
  K := 1;
  While K <= Length(S) Do
  Begin
    If S[K] = '(' Then
    Begin
      V := 0;
      Inc(K);
      While (K <= Length(S)) And (S[K] >= '0') And (S[K] <= '9') Do
      Begin
        V := V * 10 + Ord(S[K]) - 48;
        Inc(K);
      End;
      If (K <= Length(S)) And (S[K] = ')') Then
      Begin
        V := MaxI(1, V - DirOffset);
        If FirstLine < 0 Then
        Begin
          FirstLine := V;
          { nom : mot qui precede la parenthese }
          Nm := R;
          While (Nm <> '') And (Nm[Length(Nm)] = ' ') Do Delete(Nm, Length(Nm), 1);
          V := Length(Nm);
          While (V > 0) And IsIdCh(Nm[V]) Do Dec(V);
          FirstName := Copy(Nm, V + 1, 255);
          V := FirstLine;
        End;
        R := R + '(' + IStr(V) + ')';
        Inc(K);
      End
      Else R := R + '(' + IStr(V);
    End
    Else
    Begin
      R := R + S[K];
      Inc(K);
    End;
  End;
  FixIdList := R;
End;

{ colonne de l'identificateur Nm dans la ligne L du source (0 si absent) }
Function ColOf(Src : String; D, L : LongInt; Nm : String) : LongInt;
Var S, U : String; P : LongInt;
Begin
  ColOf := -1;
  If (Nm = '') Or (D <= 0) Or (L < 1) Or (L > DN(D)) Then Exit;
  S := DLine(D, L - 1);
  U := UpStr(S); Nm := UpStr(Nm);
  P := Pos(Nm, U);
  While P > 0 Do
  Begin
    If ((P = 1) Or Not IsIdCh(U[P - 1])) And ((P + Length(Nm) > Length(U)) Or Not IsIdCh(U[P + Length(Nm)])) Then
    Begin
      ColOf := P - 1;
      Exit;
    End;
    U[P] := '#';
    P := Pos(Nm, U);
  End;
End;

{ mot entre apostrophes dans un message d'erreur : 'NOM' }
Function QuotedName(S : String) : String;
Var P, Q : LongInt;
Begin
  QuotedName := '';
  P := Pos('''', S);
  If P = 0 Then Exit;
  Q := P + 1;
  While (Q <= Length(S)) And (S[Q] <> '''') Do Inc(Q);
  If Q > Length(S) Then Exit;
  QuotedName := Copy(S, P + 1, Q - P - 1);
End;

{ une ligne de la sortie d'OS2PC -> fenetre Messages }
Procedure AddCompilerLine(S, Src : String; D : LongInt);
Var L, P, C, K : LongInt; Err : Boolean; T, Nm, F : String;
Begin
  Err := Pos('OS2PC: FATAL:', S) = 1;
  If Err Or (Pos('OS2PC: warning:', S) = 1) Or (Pos('OS2PC: avertissement', S) = 1) Then
  Begin
    P := Pos(':', S);
    T := Trim(Copy(S, P + 1, 255));
    P := Pos(':', T);
    T := Trim(Copy(T, P + 1, 255));
    L := -1;
    If Pos('ligne ', T) = 1 Then
    Begin
      L := NumAfter(T, 'ligne ');
      P := Pos(':', T);
      If P > 0 Then T := Trim(Copy(T, P + 1, 255));
      If L > 0 Then L := MaxI(1, L - DirOffset);
    End;
    C := -1;
    Nm := QuotedName(T);
    If Nm <> '' Then C := ColOf(Src, D, L, Nm);
    If Err Then
    Begin
      Inc(LastErrs);
      If LastErrText = '' Then
      Begin
        LastErrText := T; LastErrLine := L; LastErrCol := C; LastErrFile := Src;
      End;
      T := 'Erreur : ' + T;
    End
    Else
    Begin
      Inc(LastWarns);
      T := 'Avertissement : ' + T;
    End;
    If L >= 1 Then MsgAdd(NameOf(Src) + '(' + IStr(L) + ') ' + T, Src, L, C)
    Else MsgAdd(T, '', -1, -1);
  End
  Else If Pos('identificateur(s) non declare(s)', S) > 0 Then
  Begin
    T := Trim(Copy(S, Pos(':', S) + 1, 255));
    T := FixIdList(T, Nm, L);
    C := ColOf(Src, D, L, Nm);
    Inc(LastErrs);
    If LastErrText = '' Then
    Begin
      LastErrText := 'Erreur 3 : identificateur inconnu (' + Nm + ')';
      LastErrLine := L; LastErrCol := C; LastErrFile := Src;
    End;
    { la ligne FATAL "erreur 3" qui suit ne compte pas une deuxieme fois }
    Dec(LastErrs);
    MsgAdd(NameOf(Src) + '(' + IStr(L) + ') Erreur 3 : identificateur(s) non d' + #130 + 'clar' + #130 + '(s) : ' + T, Src, L, C);
  End
  Else If Pos('PE genere', S) > 0 Then
  Begin
    LastSize := NumAfter(S, '(');
    LastCode := NumAfter(S, 'code=');
    LastData := NumAfter(S, 'data=');
    LastImports := NumAfter(S, 'imports=');
  End
  Else If (Pos('ELF32 i386 :', S) = 1) Or (Pos('ELF64 x86-64 :', S) = 1) Or (Pos('Mach-O x86-64 :', S) = 1) Or
          (Pos('Mach-O arm64 :', S) = 1) Or (Pos('ELF64 aarch64', S) = 1) Then
  Begin
    { cibles Linux : "ELF32 i386 : N octets de code, M octets de donnees" ;
      cible macOS : "Mach-O x86-64 : N octets de code, ..." ; macOS ARM
      (demande 253) : "Mach-O arm64 : N octets de code, ..." }
    LastCode := NumAfter(S, ' : ');
    LastData := NumAfter(S, 'code, ');
  End
  Else If Pos('Lignes analysees', S) > 0 Then LastLines := NumAfter(S, ':')
  Else If (Pos('OS2PC: ', S) = 1) And (Pos(') Erreur: ', S) > 0) Then
  Begin
    { moteur DOS 16 bits (-CD, demande 255) : "OS2PC: FICHIER(ligne,colonne)
      Erreur: texte" ; FICHIER est le source temporaire (TURBO$$$.PAS, une
      ligne de directives en plus) ou une unite, un fichier d'inclusion ;
      "SYSTEM (unite integree) (l,c)" pour une unite d'OS2PC }
    P := Pos(') Erreur: ', S);
    T := Trim(Copy(S, P + 10, 255));
    Nm := Copy(S, 8, P - 8);
    K := Length(Nm);
    While (K > 0) And (Nm[K] <> '(') Do Dec(K);
    L := -1; C := -1; F := '';
    If K > 0 Then
    Begin
      S := Copy(Nm, K, 255);
      L := NumAfter(S, '(');
      C := NumAfter(S, ',') - 1;
      F := Trim(Copy(Nm, 1, K - 1));
      For P := 1 To Length(F) Do If F[P] = '/' Then F[P] := '\';
    End;
    If (K = 0) Or (Pos('(unite integree)', F) > 0) Then
    Begin
      F := ''; L := -1; C := -1;
    End
    Else If UpStr(NameOf(F)) = UpStr(NameOf(CompTmp)) Then
    Begin
      F := Src;
      L := L - DirOffset;
    End
    Else If Pos('\', F) = 0 Then F := DirOf(FullPath(Src)) + F;
    Inc(LastErrs);
    If LastErrText = '' Then
    Begin
      LastErrText := T; LastErrLine := L; LastErrCol := C; LastErrFile := F;
    End;
    If (L >= 1) And (F <> '') Then MsgAdd(NameOf(F) + '(' + IStr(L) + ') Erreur : ' + T, F, L, C)
    Else MsgAdd('Erreur : ' + T, '', -1, -1);
  End
  Else If Pos('Recouvrements : ', S) = 1 Then
  Begin
    { -CD : unites en recouvrement ($O), ecrites dans le fichier .OVR ;
      "Recouvrements : C:\DIR\MB.OVR (109 segments, 1831092 octets, ...)"
      donne le nom et la taille montres par Compiler -> Information }
    MsgAdd(Trim(S), '', -1, -1);
    If Pos(' (', S) > 17 Then
    Begin
      LastOvr := Copy(S, 17, Pos(' (', S) - 17);
      LastOvrSize := NumAfter(S, 'segments, ');
    End;
  End
  Else If (Pos(' octets de code, ', S) > 0) And (Pos('unites du source)', S) > 0) Then
  Begin
    { -CD : "N lignes (U unites du source), C octets de code, D octets de donnees." }
    LastCode := NumAfter(S, '), ');
    LastData := NumAfter(S, 'code, ');
  End
  Else If (Pos('OS2PC', S) = 1) And (Pos('OS2PC v', S) <> 1) Then
  Begin
    Inc(LastErrs);
    MsgAdd(Trim(S), '', -1, -1);
  End
  Else If Pos('Runtime error', S) > 0 Then
  Begin
    Inc(LastErrs);
    MsgAdd(Acc('Erreur interne du compilateur : ') + Trim(S), '', -1, -1);
  End;
End;

Function CompilerOk : Boolean;
Begin
  CompilerOk := FileExists(CompilerPath);
  If Not FileExists(CompilerPath) Then
    ErrorBox(Acc('Compilateur introuvable : ') + CompilerPath + Acc(' (Options, R^epertoires).'));
End;

Procedure ShowMessages; Forward;
Procedure GoToError; Forward;

{ compile Src (document D ouvert, ou -1) ; vrai si reussi }
Function CompileFile(Src : String; D : LongInt; ForDebug : Boolean) : Boolean;
Var Exe, OutN, S, Args : String; R, Code, K : LongInt; EF : Text;
Begin
  CompileFile := False;
  If Not CompilerOk Then Exit;
  If (D > 0) And PrefSaveEditor And Docs[D].Modified And (Docs[D].FileName <> '') Then
    If DocSave(D) Then ;
  If Not WriteCompSource(Src, D) Then Exit;
  Exe := ExeFor(Src);
  OutN := TempDir + 'TURBO$$$.OUT';
  Args := CompilerArgs(ForDebug);
  LastSrc := Src; LastExe := Exe; LastTarget := TargetKind;
  LastLines := 0; LastCode := 0; LastData := 0; LastImports := 0; LastSize := 0;
  LastOvr := ''; LastOvrSize := 0;
  LastErrs := 0; LastWarns := 0; LastOk := False;
  LastErrText := ''; LastErrLine := -1; LastErrCol := -1; LastErrFile := '';
  LastMap := ForDebug Or (MapKind > 0);
  CompMainName := NameOf(Src); CompCurName := NameOf(Src);
  If PrimaryFile <> '' Then CompMainName := NameOf(PrimaryFile);
  CompCancel := False;
  If D > 0 Then Docs[D].ErrLine := -1;
  If PrgMem <> 0 Then
  Begin
    For K := 0 To 15 Do WrL(PrgMem + K * 4, 0);
    WrL(PrgMem, $31475250);
    Args := '-PRG ' + Args;
  End;
  EraseFile(Exe);
  SetArgs(CompilerPath, Args + DosDirArgs(Src) + CompTmp + ' ' + Exe);
  If TestMode Then Log('Compilation : ' + CompilerPath + ' ' + Args + DosDirArgs(Src) + CompTmp + ' ' + Exe);
  CompT0 := KTicks;
  Code := RunCapture(CompilerPath, OutN, True, R);
  LastTime := KTicks - CompT0;
  MsgClear;
  MsgAdd('Compilation de ' + Src + ' -> ' + Exe + ' (' + TargetName(TargetKind) + ')', '', -1, -1);
  If Code = -1 Then
  Begin
    MsgAdd(Acc('Impossible de lancer le compilateur (erreur ') + IStr(R) + ').', '', -1, -1);
    LastErrText := Acc('Impossible de lancer ') + CompilerPath + ' (erreur ' + IStr(R) + ')';
    Inc(LastErrs);
  End
  Else
  Begin
    If Code = -2 Then
    Begin
      MsgAdd(Acc('Compilation interrompue (^Echap).'), '', -1, -1);
      LastErrText := Acc('Compilation interrompue par l''utilisateur');
      Inc(LastErrs);
    End;
    Assign(EF, OutN);
    {$I-} Reset(EF); {$I+}
    If IOResult = 0 Then
    Begin
      While Not EOF(EF) Do
      Begin
        ReadLn(EF, S);
        If TestMode Then Log('  | ' + S);
        AddCompilerLine(S, Src, D);
      End;
      Close(EF);
    End;
    If (Code > 0) And (LastErrs = 0) Then
    Begin
      MsgAdd(Acc('Le compilateur s''est termin^e avec le code ') + IStr(Code) + '.', '', -1, -1);
      LastErrText := Acc('Le compilateur s''est termin^e avec le code ') + IStr(Code);
      Inc(LastErrs);
    End;
  End;
  EraseFile(OutN);
  EraseFile(CompTmp);
  LastOk := (LastErrs = 0) And FileExists(Exe);
  If (LastErrs = 0) And Not LastOk Then
  Begin
    LastErrText := Acc('Le compilateur n''a pas produit ') + Exe;
    MsgAdd(LastErrText, '', -1, -1);
    Inc(LastErrs);
  End;
  If LastOk And (LastSize <= 0) Then LastSize := FileSizeOf(Exe);
  { recouvrement : seulement s il a ete ecrit par cette compilation (un
    ancien .OVR reste sur le disque n est pas montre) ; taille relue }
  If Not LastOk Then LastOvr := '';
  If (LastOvr <> '') And (FileSizeOf(LastOvr) > 0) Then LastOvrSize := FileSizeOf(LastOvr);
  If TestMode And LastOk Then
  Begin
    If LastOvr <> '' Then Log('Recouvrement : ' + NameOf(LastOvr) + ', ' + IStr(LastOvrSize) + ' octets')
    Else Log('Recouvrement : absent');
  End;
  If LastOk And DestMemory Then
  Begin
    K := 0;
    While (K < NMemTmp) And (MemTmpFiles[K] <> Exe) Do Inc(K);
    If (K = NMemTmp) And (NMemTmp < 16) Then
    Begin
      MemTmpFiles[NMemTmp] := Exe;
      Inc(NMemTmp);
    End;
  End;
  CompSig := Args;
  CompDoc := D;
  If D > 0 Then CompEdits := DocEdits[D] Else CompEdits := 0;
  If LastOk Then
  Begin
    MsgAdd(Acc('Compilation r^eussie : ') + IStr(MaxI(0, LastLines - DirOffset)) + Acc(' lignes, ') + NameOf(Exe) + ' (' +
           IStr(LastSize) + ' octets), ' + IStr(LastWarns) + ' avertissement(s).', '', -1, -1);
    If TestMode Then Log('Compilation reussie : ' + Exe + ' (' + IStr(LastSize) + ' octets)')
    Else If PendAfter = 0 Then
    Begin
      { comme TP7 : la boite reste jusqu'a une touche }
      PushScreen;
      DrawCompBox(Acc('Compilation r^eussie : appuyez sur une touche'), (Pal[clDlg] And $F0) Or $0F);
      CurOn := False;
      Flush;
      WaitAny;
      PopScreen;
    End;
    StatusInfo := Acc('Compilation r^eussie : ') + NameOf(Exe) + ' (' + IStr(LastSize) + ' octets)';
    If LastWarns > 0 Then ShowMessages;
    CompileFile := True;
  End
  Else
  Begin
    If TestMode Then Log('Compilation echouee : ' + LastErrText + ' ligne ' + IStr(LastErrLine) + ' colonne ' + IStr(LastErrCol + 1));
    PendAfter := 0;
    GoToError;
  End;
End;

{ le programme est-il a jour (Make, Executer) ? }
Function UpToDate(Src : String; D : LongInt; ForDebug : Boolean) : Boolean;
Begin
  UpToDate := False;
  If Not LastOk Then Exit;
  If UpStr(LastSrc) <> UpStr(Src) Then Exit;
  If Not FileExists(LastExe) Then Exit;
  If CompSig <> CompilerArgs(ForDebug) Then
    If Not ((PrgMem <> 0) And (CompSig = '-PRG ' + CompilerArgs(ForDebug))) Then Exit;
  If D > 0 Then
  Begin
    If (CompDoc <> D) Or (CompEdits <> DocEdits[D]) Then Exit;
  End
  Else If FTimeOf(Src) > FTimeOf(LastExe) Then Exit;
  UpToDate := True;
End;

Function DoCompile : Boolean;
Var D : LongInt; Src : String;
Begin
  DoCompile := False;
  Src := SourceFor(False, D);
  If Src = '' Then
  Begin
    ErrorBox(Acc('Aucun fichier ^a compiler : ouvrez un source (F3).'));
    Exit;
  End;
  DoCompile := CompileFile(Src, D, False);
End;

Function DoMake(Build, ForDebug : Boolean) : Boolean;
Var D : LongInt; Src : String;
Begin
  DoMake := False;
  Src := SourceFor(True, D);
  If Src = '' Then
  Begin
    ErrorBox(Acc('Aucun fichier ^a compiler : ouvrez un source (F3).'));
    Exit;
  End;
  If (Not Build) And UpToDate(Src, D, ForDebug) Then
  Begin
    If PendAfter = 0 Then
    Begin
      MsgClear;
      MsgAdd('Make : ' + LastExe + Acc(' est ^a jour.'), '', -1, -1);
      StatusInfo := 'Make : ' + NameOf(LastExe) + Acc(' est ^a jour, rien ^a compiler');
    End;
    DoMake := True;
    Exit;
  End;
  DoMake := CompileFile(Src, D, ForDebug);
End;

{ ---- execution ---- }

{ le programme utilise-t-il Presentation Manager ? }
Function UsesPmLine(S : String) : Boolean;
Begin
  S := UpStr(S);
  UsesPmLine := (Pos('WININITIALIZE', S) > 0) Or (Pos('WINCREATESTDWINDOW', S) > 0) Or
                (Pos('WINCREATEWINDOW', S) > 0) Or (Pos('WINMESSAGEBOX', S) > 0);
End;

Function UsesPm(Src : String; D : LongInt) : Boolean;
Var I : LongInt; F : Text; S : String;
Begin
  UsesPm := False;
  If D > 0 Then
  Begin
    For I := 0 To DN(D) - 1 Do
      If UsesPmLine(DLine(D, I)) Then
      Begin
        UsesPm := True;
        Exit;
      End;
    Exit;
  End;
  Assign(F, Src);
  {$I-} Reset(F); {$I+}
  If IOResult <> 0 Then Exit;
  While Not EOF(F) Do
  Begin
    ReadLn(F, S);
    If UsesPmLine(S) Then
    Begin
      UsesPm := True;
      Break;
    End;
  End;
  Close(F);
End;

Procedure ReleaseMouse;
Begin
  HideMouse;
  If MouH <> 0 Then
  Begin
    Dummy := MouClose(MouH);
    MouH := 0;
  End;
  If (Hcon <> 0) And (ConMouAtt <> 0) Then Dummy := WinConsoleDetachMouseUser(Hcon);
  If (Hcon <> 0) And (ConKbd <> 0) Then Dummy := WinConsoleCloseKbd(Hcon);
  ConMouAtt := 0; ConKbd := 0;
  Hcon := 0;
  HconT := 0;
End;

{ lance Prog (ArgBuf pret) dans cette session et attend sa fin (ecran
  utilisateur) ; rend le code de retour ou -1 }
Function RunHere(Prog : String; Var Rc : LongInt) : LongInt;
Var Res : Array[0..1] Of LongInt;
Begin
  RunHere := -1;
  ReleaseMouse;
  ShowUserScreen;
  Res[0] := 0; Res[1] := 0;
  Rc := DosExecPgm(LongInt(@FailBuf), 64, 0, LongInt(@ArgBuf), 0, LongInt(@Res), Z(Prog));
  If Rc = 0 Then RunHere := Res[1];
  SaveUserScreen;
  Invalidate;
End;

{ MACHORUN.EXE (couche macOS d'OS2-Zero, demande 240) : a cote de
  TURBO.EXE, sinon C:\MACHORUN.EXE ; '' s'il est absent }
Function MachoRunPath : String;
Var P : String;
Begin
  P := ExeDir + 'MACHORUN.EXE';
  If Not FileExists(P) Then P := 'C:\MACHORUN.EXE';
  If Not FileExists(P) Then P := '';
  MachoRunPath := P;
End;

Function DoRun : Boolean;
Var D, Rc, Code : LongInt; Src, Old, RunProg : String; Res : Array[0..1] Of LongInt;
Begin
  DoRun := False;
  Src := SourceFor(True, D);
  If Src = '' Then
  Begin
    ErrorBox(Acc('Aucun programme ^a ex^ecuter : ouvrez un source (F3).'));
    Exit;
  End;
  If Not UpToDate(Src, D, False) Then
  Begin
    PendAfter := 1;
    If Not CompileFile(Src, D, False) Then
    Begin
      PendAfter := 0;
      Exit;
    End;
    PendAfter := 0;
  End;
  If TargetKind = 2 Then
  Begin
    { programme MS-DOS : la machine virtuelle du noyau le lance }
  End;
  { programme macOS (demande 242 ; arm64, demande 253) : MACHORUN.EXE
    l'execute (nom du programme, puis ses parametres) }
  RunProg := LastExe;
  { programme Android ARM64 (demande 259) : MACHORUN.EXE (processeur
    AArch64) ; sans lui, le programme est a copier sur l'appareil }
  If (TargetKind = 7) And (MachoRunPath = '') Then
  Begin
    InfoBox(Acc('Programme Android ') + NameOf(LastExe) +
            Acc(' : MACHORUN.EXE est introuvable ; copier le programme sur l''appareil par adb push, puis le lancer par adb shell.'));
    Exit;
  End;
  If (TargetKind = 5) Or (TargetKind = 6) Or (TargetKind = 7) Then
  Begin
    RunProg := MachoRunPath;
    If RunProg = '' Then
    Begin
      ErrorBox(Acc('Programme macOS ') + NameOf(LastExe) +
               Acc(' : MACHORUN.EXE, la couche macOS d''OS2-Zero, est introuvable (ni ^a c^ot^e de TURBO.EXE ni dans C:\).'));
      Exit;
    End;
    SetArgs(RunProg, LastExe + ' ' + RunParams);
  End
  Else SetArgs(LastExe, RunParams);
  If (TargetKind <> 2) And UsesPm(Src, D) Then
  Begin
    { Presentation Manager : le programme ouvre ses fenetres sur le bureau }
    Res[0] := 0; Res[1] := 0;
    Rc := DosExecPgm(LongInt(@FailBuf), 64, 4, LongInt(@ArgBuf), 0, LongInt(@Res), Z(LastExe));
    If Rc <> 0 Then ErrorBox(Acc('Impossible de lancer ') + LastExe + ' (erreur ' + IStr(Rc) + ').')
    Else
    Begin
      RunPid := Res[0]; RunKind := 1;
      StatusInfo := Acc('Ex^ecution de ') + NameOf(LastExe) + Acc(' sur le bureau (Presentation Manager)');
      DoRun := True;
    End;
    Exit;
  End;
  If TestMode Then
  Begin
    Code := RunCapture(RunProg, TempDir + 'TURBO$$$.RUN', False, Rc);
    Log('Execution : code de retour ' + IStr(Code));
    DoRun := Code >= 0;
    Exit;
  End;
  Old := '';
  Code := RunHere(RunProg, Rc);
  If Rc <> 0 Then ErrorBox(Acc('Impossible de lancer ') + LastExe + ' (erreur ' + IStr(Rc) + ').')
  Else
  Begin
    StatusInfo := NameOf(LastExe) + Acc(' termin^e (code de retour ') + IStr(Code) + Acc(') - Alt+F5 : ^ecran utilisateur');
    DoRun := True;
  End;
End;

{ ---- debogage : OS2-Zero Debugger ---- }

Function DebuggerPath : String;
Var P : String;
Begin
  P := ExeDir + 'OS2DBG.EXE';
  If Not FileExists(P) Then P := 'C:\OS2DBG.EXE';
  If Not FileExists(P) Then P := '';
  DebuggerPath := P;
End;

{ un processus et ses descendants (KrnTaskCtl 11 : parent) }
Function KillTree(Pid : LongInt) : Boolean;
Var S, P, N : LongInt; Ok : Boolean;
Begin
  Ok := False;
  For S := Pid + 64 DownTo Pid + 1 Do
  Begin
    P := S; N := 0;
    Repeat
      P := KTask(11, P, 0, 0);
      Inc(N);
    Until (P = Pid) Or (P < Pid) Or (N > 8);
    If P = Pid Then
      If DosKillProcess(1, S) = 0 Then Ok := True;
  End;
  If DosKillProcess(1, Pid) = 0 Then Ok := True;
  KillTree := Ok;
End;

Function ProgramAlive : Boolean;
Begin
  ProgramAlive := (RunKind <> 0) And (RunPid > 0) And (KTask(11, RunPid, 0, 0) <> 0);
End;

Procedure DoReset;
Begin
  If ProgramAlive Then
  Begin
    If KillTree(RunPid) Then StatusInfo := Acc('Programme arr^xt^e : ') + NameOf(LastExe)
    Else StatusInfo := Acc('Le programme ne s''est pas arr^xt^e');
  End
  Else StatusInfo := Acc('Aucun programme en cours');
  RunKind := 0; RunPid := 0;
End;

{ procedure ou fonction qui contient la ligne L du document D : nom de
  son etiquette dans la carte .MAP (EXTERNE_INTERNE, 'Main' pour le corps
  du programme) }
Function RoutineAt(D, L, C : LongInt) : String;
Var
  StN : Array[0..15] Of String[120];
  StD : Array[0..15] Of LongInt;
  StB : Array[0..15] Of Boolean;
  Blk : Array[0..63] Of Byte;
  Sp, Nb, I, K, Cm : LongInt; S, T : String; InMain, WantName : Boolean;

  Procedure DoWord(T : String);
  Begin
    If WantName Then
    Begin
      WantName := False;
      If Sp < 16 Then
      Begin
        If Sp > 0 Then StN[Sp] := StN[Sp - 1] + '_' + T Else StN[Sp] := T;
        StD[Sp] := Nb; StB[Sp] := False;
        Inc(Sp);
      End;
      Exit;
    End;
    If (T = 'PROCEDURE') Or (T = 'FUNCTION') Or (T = 'CONSTRUCTOR') Or (T = 'DESTRUCTOR') Then
    Begin
      If ((Sp = 0) And (Nb = 0)) Or ((Sp > 0) And Not StB[Sp - 1] And (Nb = StD[Sp - 1])) Then WantName := True;
    End
    Else If (T = 'FORWARD') Or (T = 'EXTERNAL') Then
    Begin
      If (Sp > 0) And Not StB[Sp - 1] And (Nb = StD[Sp - 1]) Then Dec(Sp);
    End
    Else If (T = 'BEGIN') Or (T = 'ASM') Or (T = 'CASE') Or (T = 'RECORD') Or (T = 'OBJECT') Or (T = 'TRY') Then
    Begin
      If (T = 'CASE') And (Nb > 0) And (Blk[Nb - 1] = 3) Then Exit;
      If (T = 'BEGIN') Or (T = 'ASM') Then
      Begin
        If (Sp > 0) And Not StB[Sp - 1] And (Nb = StD[Sp - 1]) Then StB[Sp - 1] := True
        Else If (Sp = 0) And (Nb = 0) Then InMain := True;
      End;
      If Nb < 64 Then
      Begin
        If (T = 'RECORD') Or (T = 'OBJECT') Then Blk[Nb] := 3 Else Blk[Nb] := 1;
        Inc(Nb);
      End;
    End
    Else If T = 'END' Then
    Begin
      If Nb > 0 Then Dec(Nb);
      If (Sp > 0) And StB[Sp - 1] And (Nb = StD[Sp - 1]) Then Dec(Sp);
    End;
  End;

Begin
  Sp := 0; Nb := 0; Cm := 0; InMain := False; WantName := False;
  For I := 0 To MinI(L, DN(D) - 1) Do
  Begin
    S := DLine(D, I);
    If I = L Then S := Copy(S, 1, C);
    K := 1;
    While K <= Length(S) Do
    Begin
      If Cm = 1 Then
      Begin
        If S[K] = '}' Then Cm := 0;
        Inc(K);
      End
      Else If Cm = 2 Then
      Begin
        If (S[K] = '*') And (K < Length(S)) And (S[K + 1] = ')') Then
        Begin
          Cm := 0;
          Inc(K);
        End;
        Inc(K);
      End
      Else If S[K] = '{' Then
      Begin
        Cm := 1;
        Inc(K);
      End
      Else If (S[K] = '(') And (K < Length(S)) And (S[K + 1] = '*') Then
      Begin
        Cm := 2;
        K := K + 2;
      End
      Else If (S[K] = '/') And (K < Length(S)) And (S[K + 1] = '/') Then K := Length(S) + 1
      Else If S[K] = '''' Then
      Begin
        WantName := False;
        Inc(K);
        While (K <= Length(S)) And (S[K] <> '''') Do Inc(K);
        Inc(K);
      End
      Else If IsIdStart(S[K]) Then
      Begin
        T := '';
        While (K <= Length(S)) And IsIdCh(S[K]) Do
        Begin
          T := T + UpCase(S[K]);
          Inc(K);
        End;
        DoWord(T);
      End
      Else
      Begin
        If S[K] > ' ' Then WantName := False;
        Inc(K);
      End;
    End;
  End;
  If Sp > 0 Then RoutineAt := StN[Sp - 1]
  Else If InMain Then RoutineAt := 'Main'
  Else RoutineAt := '';
End;

{ Tracer (F7), Pas a pas (F8), Aller au curseur (F4) : le programme est
  compile avec la carte .MAP (-GD) et ouvert dans OS2-Zero Debugger (PM),
  arrete au debut du programme (Main) ou a l'entree de la procedure du
  curseur. OS2PC n'ecrit pas d'informations de ligne : le pas a pas se
  fait par instruction dans le debogueur. }
Procedure DoDebug(ToCursor : Boolean);
Var D, Rc, W : LongInt; Src, Dbg, Args : String; Res : Array[0..1] Of LongInt;
Begin
  Dbg := DebuggerPath;
  If Dbg = '' Then
  Begin
    ErrorBox(Acc('OS2-Zero Debugger (OS2DBG.EXE) est introuvable : le pas ^a pas est impossible.'));
    Exit;
  End;
  Src := SourceFor(True, D);
  If Src = '' Then
  Begin
    ErrorBox(Acc('Aucun programme ^a d^eboguer : ouvrez un source (F3).'));
    Exit;
  End;
  DbgSym := 'Main';
  If ToCursor Then
  Begin
    W := ActiveWin;
    If (W >= 0) And (Wins[W].Kind = wkEdit) And (Wins[W].Doc > 0) Then
    Begin
      DbgSym := RoutineAt(Wins[W].Doc, Docs[Wins[W].Doc].CL, Docs[Wins[W].Doc].CC);
      If DbgSym = '' Then DbgSym := 'Main';
    End;
  End;
  If Not UpToDate(Src, D, True) Then
  Begin
    PendAfter := 2;
    If Not CompileFile(Src, D, True) Then
    Begin
      PendAfter := 0;
      Exit;
    End;
    PendAfter := 0;
  End;
  If ProgramAlive Then If KillTree(RunPid) Then ;
  RunKind := 0; RunPid := 0;
  { le point d'entree d'un programme d'OS2PC est le debut de son corps
    (_TPF_Main de la carte) : OS2-Zero Debugger s'y arrete de lui-meme,
    /ARRET:Main est donc inutile (il fonctionne depuis la demande 141) }
  If UpStr(DbgSym) = 'MAIN' Then Args := LastExe
  Else Args := '/ARRET:' + DbgSym + ' ' + LastExe;
  If RunParams <> '' Then Args := Args + ' ' + RunParams;
  SetArgs(Dbg, Args);
  Res[0] := 0; Res[1] := 0;
  Rc := DosExecPgm(LongInt(@FailBuf), 64, 4, LongInt(@ArgBuf), 0, LongInt(@Res), Z(Dbg));
  If Rc <> 0 Then
  Begin
    ErrorBox(Acc('Impossible de lancer ') + Dbg + ' (erreur ' + IStr(Rc) + ').');
    Exit;
  End;
  RunPid := Res[0]; RunKind := 2;
  StatusInfo := 'OS2-Zero Debugger : ' + NameOf(LastExe) + Acc(' arr^xt^e ^a ') + DbgSym +
                Acc(' (bureau PM ; Ctrl+F2 : r^einitialiser)');
End;

{ ---- invite de commandes et outils ---- }

Procedure DoShell;
Var Rc, Code, K : LongInt; Msg : String;
Begin
  ReleaseMouse;
  For K := 0 To ScrH * ScrW - 1 Do UserScr[K] := $0720;
  Msg := Acc('Tapez EXIT pour revenir ^a Zero Turbo Pascal...');
  For K := 1 To Length(Msg) Do UserScr[K - 1] := $0700 Or Ord(Msg[K]);
  UserCurX := 0; UserCurY := 1;
  UserValid := True;
  SetArgs(ComSpec, '');
  Code := RunHere(ComSpec, Rc);
  If Rc <> 0 Then ErrorBox(Acc('Impossible de lancer ') + ComSpec + ' (erreur ' + IStr(Rc) + ').');
  If Code = 0 Then ;
End;

{ macros des outils : $EDNAME $EXENAME $DIR $NAME $EXT $LINE $COL
  $PROMPT (demande les arguments) $CAP (sortie dans Messages)
  $SAVE (enregistre tout) }
Function ExpandMacros(A : String; Var Cap, Prompt : Boolean) : String;
Var W, D : LongInt; Ed : String;

  Procedure Rpl(M, V : String);
  Var P : LongInt;
  Begin
    P := Pos(M, UpStr(A));
    While P > 0 Do
    Begin
      Delete(A, P, Length(M));
      Insert(V, A, P);
      P := Pos(M, UpStr(A));
    End;
  End;

Begin
  Cap := Pos('$CAP', UpStr(A)) > 0;
  Prompt := Pos('$PROMPT', UpStr(A)) > 0;
  If Pos('$SAVE', UpStr(A)) > 0 Then If SaveAllDocs Then ;
  W := ActiveWin;
  D := -1;
  If (W >= 0) And (Wins[W].Kind = wkEdit) Then D := Wins[W].Doc;
  Ed := '';
  If (D > 0) Then Ed := Docs[D].FileName;
  Rpl('$CAP MSG', ''); Rpl('$CAP', ''); Rpl('$PROMPT', ''); Rpl('$SAVE ALL', ''); Rpl('$SAVE', '');
  Rpl('$NOSWAP', '');
  Rpl('$EDNAME', Ed);
  Rpl('$EXENAME', LastExe);
  Rpl('$DIR', DirOf(Ed));
  Rpl('$NAME', ChangeExt(NameOf(Ed), ''));
  Rpl('$EXT', ExtOf(Ed));
  If D >= 0 Then
  Begin
    Rpl('$LINE', IStr(Docs[D].CL + 1));
    Rpl('$COL', IStr(Docs[D].CC + 1));
  End;
  ExpandMacros := Trim(A);
End;

{ sortie d'un outil (GREP : FICHIER:LIGNE:texte) -> Messages }
Procedure CaptureToMessages(OutN, Title : String);
Var F : Text; S, Fn : String; P, Q, L : LongInt;
Begin
  MsgClear;
  MsgAdd(Title, '', -1, -1);
  Assign(F, OutN);
  {$I-} Reset(F); {$I+}
  If IOResult <> 0 Then Exit;
  While Not EOF(F) Do
  Begin
    ReadLn(F, S);
    S := ExpandTabs(S, 8);
    { FICHIER:LIGNE:texte (le lecteur C: contient deja un deux-points) }
    P := Pos(':', S);
    If (P = 2) And (Length(S) > 2) Then
    Begin
      Q := Pos(':', Copy(S, 3, 255));
      If Q > 0 Then P := Q + 2 Else P := 0;
    End;
    L := -1; Fn := '';
    If P > 0 Then
    Begin
      Q := P + 1;
      L := 0;
      While (Q <= Length(S)) And (S[Q] >= '0') And (S[Q] <= '9') Do
      Begin
        L := L * 10 + Ord(S[Q]) - 48;
        Inc(Q);
      End;
      If (Q <= Length(S)) And (S[Q] = ':') And (Q > P + 1) Then
        Fn := FullPath(Copy(S, 1, P - 1))
      Else L := -1;
    End;
    If L > 0 Then MsgAdd(S, Fn, L, -1) Else MsgAdd(S, '', -1, -1);
  End;
  Close(F);
  EraseFile(OutN);
  If MsgN <= 1 Then MsgAdd(Acc('(aucune ligne trouv^ee)'), '', -1, -1);
End;

Procedure RunTool(I : LongInt);
Var A, P, OutN : String; Cap, Prompt : Boolean; Rc, Code : LongInt;
Begin
  If (I < 0) Or (I >= NTool) Then Exit;
  P := ToolPath[I];
  If Not FileExists(P) Then
  Begin
    ErrorBox(Acc('Programme introuvable : ') + P + Acc(' (Options, Outils).'));
    Exit;
  End;
  A := ExpandMacros(ToolArgs[I], Cap, Prompt);
  If Prompt Then
    If Not InputBox(Plain(ToolTitle[I]), 'Ligne de commande', A, 200, 'CMD_OUTILS') Then Exit;
  SetArgs(P, A);
  If Cap Then
  Begin
    OutN := TempDir + 'TURBO$$$.CAP';
    Code := RunCapture(P, OutN, False, Rc);
    If Code = -1 Then
    Begin
      ErrorBox(Acc('Impossible de lancer ') + P + ' (erreur ' + IStr(Rc) + ').');
      Exit;
    End;
    CaptureToMessages(OutN, Plain(ToolTitle[I]) + ' : ' + A);
    ShowMessages;
  End
  Else
  Begin
    Code := RunHere(P, Rc);
    If Rc <> 0 Then ErrorBox(Acc('Impossible de lancer ') + P + ' (erreur ' + IStr(Rc) + ').')
    Else StatusInfo := NameOf(P) + Acc(' termin^e (code de retour ') + IStr(Code) + ')';
  End;
End;

{ GREP en ligne de commande (sortie dans Messages), sinon Grep pour
  OS2Zero (ZGREP, programme de PM lance sur le bureau) }
Function GrepPath : String;
Var P : String;
Begin
  P := ExeDir + 'GREP.EXE';
  If Not FileExists(P) Then P := 'C:\GREP.EXE';
  If Not FileExists(P) Then P := 'C:\ZGREP.EXE';
  If Not FileExists(P) Then P := '';
  GrepPath := P;
End;

{ Outils, Grep (Maj+F2) : motif et fichiers, resultat dans Messages }
Procedure DoGrep;
Var P, A, OutN, W : String; Rc, Code : LongInt; Cap, Prompt : Boolean; Res : Array[0..1] Of LongInt;
Begin
  P := GrepPath;
  If P = '' Then
  Begin
    ErrorBox(Acc('GREP.EXE est introuvable (C:\ZGREP.EXE, C:\GREP.EXE).'));
    Exit;
  End;
  W := '';
  If ActiveDoc > 0 Then W := WordAt(ActiveDoc, Docs[ActiveDoc].CL, Docs[ActiveDoc].CC);
  If W = '' Then W := 'motif';
  If UpStr(NameOf(P)) = 'ZGREP.EXE' Then
  Begin
    { Grep pour OS2Zero : fenetre de PM, recherche lancee aussitot }
    A := W;
    If Not InputBox('Grep', Acc('Texte ^a chercher (Grep pour OS2Zero, *.PAS du r^epertoire courant)'), A, 120,
                    'CMD_GREP') Then Exit;
    SetArgs(P, CurDir + ' /SEARCH:' + A + ' /MASK:*.PAS /CONTENT /RUN');
    Res[0] := 0; Res[1] := 0;
    Rc := DosExecPgm(LongInt(@FailBuf), 64, 4, LongInt(@ArgBuf), 0, LongInt(@Res), Z(P));
    If Rc <> 0 Then ErrorBox(Acc('Impossible de lancer ') + P + ' (erreur ' + IStr(Rc) + ').')
    Else StatusInfo := Acc('Grep pour OS2Zero s''ouvre sur le bureau de Presentation Manager');
    Exit;
  End;
  A := GrepArgs;
  If Pos('$WORD', UpStr(A)) > 0 Then
  Begin
    Rc := Pos('$WORD', UpStr(A));
    Delete(A, Rc, 5);
    Insert(W, A, Rc);
  End
  Else A := W + ' ' + A;
  A := ExpandMacros(A, Cap, Prompt);
  If Not InputBox('Grep', Acc('Arguments (options, motif, fichiers)'), A, 200, 'CMD_GREP') Then Exit;
  SetArgs(P, A);
  OutN := TempDir + 'TURBO$$$.GRP';
  Code := RunCapture(P, OutN, False, Rc);
  If Code = -1 Then
  Begin
    ErrorBox(Acc('Impossible de lancer ') + P + ' (erreur ' + IStr(Rc) + ').');
    Exit;
  End;
  CaptureToMessages(OutN, 'Grep ' + A);
  ShowMessages;
End;

{ ---- Chercher l'erreur : adresse -> procedure (carte .MAP) ---- }

Procedure DoFindError;
Var A, MapN, S, Best, Nm : String; Adr, V, BestV, K, D, L, P : LongInt; F : Text; Found : Boolean;
Begin
  A := '';
  If Not InputBox('Chercher l''erreur', Acc('Adresse de l''erreur (hexad^ecimal)'), A, 20, 'CMD_CHERCHERR') Then Exit;
  A := UpStr(Trim(A));
  If (A <> '') And (A[1] <> '$') Then A := '$' + A;
  P := Pos(':', A);
  If P > 0 Then A := '$' + Copy(A, P + 1, 255);
  Adr := StrVal(A, -1);
  If Adr = -1 Then
  Begin
    ErrorBox(Acc('Adresse incorrecte.'));
    Exit;
  End;
  MapN := ChangeExt(LastExe, '.MAP');
  If (LastExe = '') Or Not FileExists(MapN) Then
  Begin
    ErrorBox(Acc('Pas de carte .MAP : compilez avec Options, ^Editeur de liens, Carte d^etaill^ee (ou F7 / F8).'));
    Exit;
  End;
  Assign(F, MapN);
  {$I-} Reset(F); {$I+}
  If IOResult <> 0 Then Exit;
  Best := ''; BestV := 0;
  While Not EOF(F) Do
  Begin
    ReadLn(F, S);
    V := StrVal('$' + Copy(S, 1, 8), -1);
    If (V <> -1) And (V <= Adr) And (V >= BestV) Then
    Begin
      BestV := V;
      Best := Trim(Copy(S, 10, 255));
    End;
  End;
  Close(F);
  If Best = '' Then
  Begin
    ErrorBox(Acc('Adresse hors du programme.'));
    Exit;
  End;
  Nm := Best;
  If (Copy(Nm, 1, 5) = '_TPF_') Or (Copy(Nm, 1, 5) = '_TPX_') Or (Copy(Nm, 1, 5) = '_TPE_') Then Delete(Nm, 1, 5);
  If Copy(Nm, 1, 6) = '_TPRT_' Then
  Begin
    InfoBox(Acc('L''adresse ') + HexStr(Adr, 8) + Acc(' est dans le runtime d''OS2PC (') + Best + ' + ' +
            HexStr(Adr - BestV, 1) + 'h).');
    Exit;
  End;
  { procedure imbriquee : EXTERNE_INTERNE -> le dernier nom }
  While Pos('_', Nm) > 0 Do Delete(Nm, 1, Pos('_', Nm));
  D := OpenFile(LastSrc, 0);
  If D <= 0 Then Exit;
  Found := False;
  For L := 0 To DN(D) - 1 Do
  Begin
    S := UpStr(DLine(D, L));
    K := Pos(Nm, S);
    If (K > 0) And ((Pos('PROCEDURE', S) > 0) Or (Pos('FUNCTION', S) > 0)) And (Pos('FORWARD', S) = 0) Then
    Begin
      GotoPos(D, L, K - 1);
      CenterCursor(WinOfDoc(D));
      Found := True;
    End;
  End;
  StatusInfo := Acc('Erreur ^a ') + HexStr(Adr, 8) + ' : ' + Best + ' + ' + HexStr(Adr - BestV, 1) + 'h';
  If Not Found Then InfoBox(StatusInfo);
End;

{ ---- Chercher la procedure : liste des en-tetes du source ---- }

Procedure DoFindProc;
Var D, W, L, I, R, K : LongInt; S, U : String; LineOf : Array[0..MaxLItem - 1] Of LongInt;
Begin
  W := TopEditWin;
  If W < 0 Then Exit;
  D := Wins[W].Doc;
  LClear;
  For L := 0 To DN(D) - 1 Do
  Begin
    S := DLine(D, L);
    U := UpStr(Trim(S));
    If (Copy(U, 1, 10) = 'PROCEDURE ') Or (Copy(U, 1, 9) = 'FUNCTION ') Or (Copy(U, 1, 12) = 'CONSTRUCTOR ') Or
       (Copy(U, 1, 11) = 'DESTRUCTOR ') Then
      If NLItem < MaxLItem Then
      Begin
        LineOf[NLItem] := L;
        LAdd(PadR(Trim(S), 60) + IStrW(L + 1, 6), 0, 0, 0);
      End;
  End;
  If NLItem = 0 Then
  Begin
    InfoBox(Acc('Aucune proc^edure ni fonction dans ce fichier.'));
    Exit;
  End;
  DlgBegin(76, 20, 'Chercher la proc^edure', 'CMD_PROCEDURE');
  I := AddList(2, 3, 72, 13, 1, True);
  Dummy := AddLabel(2, 2, '~P~roc^edures et fonctions (ligne)', I);
  Dummy := AddButton(20, 17, 12, '  ~O~K  ', cmOK, True);
  Dummy := AddButton(40, 17, 12, 'Annuler', cmCancel, False);
  For K := 0 To NLItem - 1 Do If LineOf[K] <= Docs[D].CL Then Ctl[I].Value := K;
  SetFocus(I);
  Repeat
    R := DlgExec;
  Until R <> cmListSel;
  If (R = cmOK) Or (R = cmListEnter) Then
  Begin
    GotoPos(D, LineOf[Ctl[I].Value], 0);
    CenterCursor(W);
  End;
  DlgEnd;
End;

{ ==================================================================== }
{ Partie 15 - Evaluateur d'expressions constantes                      }
{ ==================================================================== }
{ Deboguer, Evaluer/modifier et les espions calculent les expressions
  constantes : nombres entiers ($hexa) et reels, chaines ('..', #nn),
  booleens, operateurs du Pascal (+ - * / DIV MOD AND OR XOR NOT SHL SHR,
  comparaisons), fonctions standard (Ord, Chr, Length, Abs, Sqr, Sqrt,
  Sin, Cos, ArcTan, Ln, Exp, Trunc, Round, Hi, Lo, Odd, Pi, Succ, Pred,
  UpCase, SizeOf/High/Low des types simples) et les constantes declarees
  dans le source actif (Const NOM = expression;). La valeur d'une
  variable demande le programme en cours d'execution : l'evaluateur le
  dit au lieu d'inventer un resultat. Specificateurs : ,H (hexadecimal),
  ,C (caractere), ,D (decimal). Le mot de controle x87 d'OS2PC ne masque
  pas les exceptions : chaque operation reelle est gardee. }

Const
  vkInt = 1; vkReal = 2; vkStr = 3; vkBool = 4;

Type
  TVal = Record
    K : LongInt;
    I : LongInt;
    R : Real;
    S : String;
  End;

Var
  EvS : String;
  EvP : LongInt;
  EvErr : String;
  EvDoc : LongInt;
  EvDepth : LongInt;

Procedure EvSkip;
Begin
  While (EvP <= Length(EvS)) And (EvS[EvP] = ' ') Do Inc(EvP);
End;

Function EvPeekCh : Char;
Begin
  EvSkip;
  If EvP <= Length(EvS) Then EvPeekCh := EvS[EvP] Else EvPeekCh := #0;
End;

Procedure EvFail(M : String);
Begin
  If EvErr = '' Then EvErr := M;
End;

Function EvIdent : String;
Var T : String;
Begin
  EvSkip;
  T := '';
  While (EvP <= Length(EvS)) And IsIdCh(EvS[EvP]) Do
  Begin
    T := T + UpCase(EvS[EvP]);
    Inc(EvP);
  End;
  EvIdent := T;
End;

{ le prochain mot (sans le consommer) }
Function EvPeekWord : String;
Var Sv : LongInt;
Begin
  Sv := EvP;
  EvSkip;
  If (EvP <= Length(EvS)) And IsIdStart(EvS[EvP]) Then EvPeekWord := EvIdent Else EvPeekWord := '';
  EvP := Sv;
End;

Procedure SetInt(Var V : TVal; X : LongInt);
Begin
  V.K := vkInt; V.I := X; V.R := 0; V.S := '';
End;

Procedure SetReal(Var V : TVal; X : Real);
Begin
  V.K := vkReal; V.R := X; V.I := 0; V.S := '';
End;

Procedure SetBool(Var V : TVal; B : Boolean);
Begin
  V.K := vkBool; V.I := Ord(B); V.R := 0; V.S := '';
End;

Procedure SetStr(Var V : TVal; X : String);
Begin
  V.K := vkStr; V.S := X; V.I := 0; V.R := 0;
End;

Function AsReal(Var V : TVal) : Real;
Begin
  If V.K = vkReal Then AsReal := V.R Else AsReal := V.I;
End;

Function RealOk(X : Real) : Boolean;
Begin
  RealOk := (X < 1.0E300) And (X > -1.0E300);
End;

Procedure EvExpr(Var V : TVal); Forward;

{ valeur d'une constante declaree dans le source : Const NOM = expr; }
Function EvSourceConst(N : String; Var V : TVal) : Boolean;
Var L, P, Q : LongInt; S, U, Sv : String; SvP : LongInt; InConst : Boolean;
Begin
  EvSourceConst := False;
  If (EvDoc <= 0) Or (EvDepth > 8) Then Exit;
  InConst := False;
  For L := 0 To DN(EvDoc) - 1 Do
  Begin
    S := DLine(EvDoc, L);
    U := UpStr(S);
    Q := Pos('CONST', U);
    If (Q > 0) And ((Q = 1) Or Not IsIdCh(U[Q - 1])) And ((Q + 5 > Length(U)) Or Not IsIdCh(U[Q + 5])) Then InConst := True;
    If (Pos('VAR', Trim(U)) = 1) Or (Pos('TYPE', Trim(U)) = 1) Or (Pos('BEGIN', Trim(U)) = 1) Or
       (Pos('PROCEDURE', Trim(U)) = 1) Or (Pos('FUNCTION', Trim(U)) = 1) Then InConst := False;
    If Not InConst Then Continue;
    P := Pos(N, U);
    While P > 0 Do
    Begin
      If ((P = 1) Or Not IsIdCh(U[P - 1])) And ((P + Length(N) > Length(U)) Or Not IsIdCh(U[P + Length(N)])) Then
      Begin
        Q := P + Length(N);
        While (Q <= Length(U)) And (U[Q] = ' ') Do Inc(Q);
        If (Q <= Length(U)) And (U[Q] = '=') Then
        Begin
          S := Copy(S, Q + 1, 255);
          If Pos(';', S) > 0 Then S := Copy(S, 1, Pos(';', S) - 1);
          Sv := EvS; SvP := EvP;
          EvS := S; EvP := 1;
          Inc(EvDepth);
          EvExpr(V);
          Dec(EvDepth);
          EvS := Sv; EvP := SvP;
          EvSourceConst := True;
          Exit;
        End;
      End;
      U[P] := '#';
      P := Pos(N, U);
    End;
  End;
End;

Function TypeSize(N : String; Var Sz, Lo, Hi : LongInt) : Boolean;
Begin
  TypeSize := True;
  If N = 'BYTE' Then Begin Sz := 1; Lo := 0; Hi := 255; End
  Else If N = 'SHORTINT' Then Begin Sz := 1; Lo := -128; Hi := 127; End
  Else If N = 'CHAR' Then Begin Sz := 1; Lo := 0; Hi := 255; End
  Else If N = 'BOOLEAN' Then Begin Sz := 1; Lo := 0; Hi := 1; End
  Else If N = 'WORD' Then Begin Sz := 2; Lo := 0; Hi := 65535; End
  Else If N = 'INTEGER' Then Begin Sz := 2; Lo := -32768; Hi := 32767; End
  Else If N = 'LONGINT' Then Begin Sz := 4; Lo := -2147483647 - 1; Hi := 2147483647; End
  Else If N = 'LONGWORD' Then Begin Sz := 4; Lo := 0; Hi := 2147483647; End
  Else If N = 'CARDINAL' Then Begin Sz := 4; Lo := 0; Hi := 2147483647; End
  Else If N = 'POINTER' Then Begin Sz := 4; Lo := 0; Hi := 0; End
  Else If N = 'REAL' Then Begin Sz := 6; Lo := 0; Hi := 0; End
  Else If N = 'SINGLE' Then Begin Sz := 4; Lo := 0; Hi := 0; End
  Else If N = 'DOUBLE' Then Begin Sz := 8; Lo := 0; Hi := 0; End
  Else If N = 'EXTENDED' Then Begin Sz := 10; Lo := 0; Hi := 0; End
  Else If N = 'COMP' Then Begin Sz := 8; Lo := 0; Hi := 0; End
  Else If N = 'STRING' Then Begin Sz := 256; Lo := 0; Hi := 255; End
  Else TypeSize := False;
End;

Procedure EvFactor(Var V : TVal);
Var C : Char; N, T : String; X : LongInt; R, Sc : Real; A : TVal; Sz, Lo, Hi, D : LongInt; Neg : Boolean;
Begin
  SetInt(V, 0);
  If EvErr <> '' Then Exit;
  C := EvPeekCh;
  If C = '(' Then
  Begin
    Inc(EvP);
    EvExpr(V);
    If EvPeekCh <> ')' Then EvFail(Acc(') attendue')) Else Inc(EvP);
  End
  Else If (C = '-') Or (C = '+') Then
  Begin
    Inc(EvP);
    EvFactor(V);
    If C = '-' Then
    Begin
      If V.K = vkInt Then V.I := -V.I
      Else If V.K = vkReal Then V.R := -V.R
      Else EvFail(Acc('Types incompatibles'));
    End;
  End
  Else If C = '$' Then
  Begin
    Inc(EvP);
    X := 0; D := 0;
    While (EvP <= Length(EvS)) And (UpCase(EvS[EvP]) In ['0'..'9', 'A'..'F']) Do
    Begin
      If EvS[EvP] <= '9' Then X := X * 16 + Ord(EvS[EvP]) - 48
      Else X := X * 16 + Ord(UpCase(EvS[EvP])) - 55;
      Inc(EvP); Inc(D);
    End;
    If D = 0 Then EvFail(Acc('Nombre hexad^ecimal attendu'));
    If D > 8 Then EvFail(Acc('Nombre trop grand'));
    SetInt(V, X);
  End
  Else If (C >= '0') And (C <= '9') Then
  Begin
    R := 0; Neg := False;
    While (EvP <= Length(EvS)) And (EvS[EvP] >= '0') And (EvS[EvP] <= '9') Do
    Begin
      If R < 1.0E200 Then R := R * 10 + Ord(EvS[EvP]) - 48;
      Inc(EvP);
    End;
    If (EvP < Length(EvS)) And (EvS[EvP] = '.') And (EvS[EvP + 1] >= '0') And (EvS[EvP + 1] <= '9') Then
    Begin
      Neg := True;
      Inc(EvP);
      Sc := 0.1;
      While (EvP <= Length(EvS)) And (EvS[EvP] >= '0') And (EvS[EvP] <= '9') Do
      Begin
        R := R + (Ord(EvS[EvP]) - 48) * Sc;
        Sc := Sc / 10;
        Inc(EvP);
      End;
    End;
    If (EvP <= Length(EvS)) And (UpCase(EvS[EvP]) = 'E') Then
    Begin
      Neg := True;
      Inc(EvP);
      D := 1;
      If (EvP <= Length(EvS)) And (EvS[EvP] = '-') Then Begin D := -1; Inc(EvP); End
      Else If (EvP <= Length(EvS)) And (EvS[EvP] = '+') Then Inc(EvP);
      X := 0;
      While (EvP <= Length(EvS)) And (EvS[EvP] >= '0') And (EvS[EvP] <= '9') Do
      Begin
        If X < 1000 Then X := X * 10 + Ord(EvS[EvP]) - 48;
        Inc(EvP);
      End;
      If X > 300 Then
      Begin
        EvFail(Acc('Exposant trop grand'));
        Exit;
      End;
      While X > 0 Do
      Begin
        If D > 0 Then
        Begin
          If R > 1.0E299 Then
          Begin
            EvFail(Acc('D^ebordement'));
            Exit;
          End;
          R := R * 10;
        End
        Else R := R / 10;
        Dec(X);
      End;
    End;
    If Neg Or (R > 2147483647.0) Then SetReal(V, R) Else SetInt(V, Trunc(R));
  End
  Else If (C = '''') Or (C = '#') Then
  Begin
    T := '';
    While (EvP <= Length(EvS)) And ((EvS[EvP] = '''') Or (EvS[EvP] = '#')) Do
    Begin
      If EvS[EvP] = '#' Then
      Begin
        Inc(EvP);
        X := 0;
        If (EvP <= Length(EvS)) And (EvS[EvP] = '$') Then
        Begin
          Inc(EvP);
          While (EvP <= Length(EvS)) And (UpCase(EvS[EvP]) In ['0'..'9', 'A'..'F']) Do
          Begin
            If EvS[EvP] <= '9' Then X := X * 16 + Ord(EvS[EvP]) - 48 Else X := X * 16 + Ord(UpCase(EvS[EvP])) - 55;
            Inc(EvP);
          End;
        End
        Else
          While (EvP <= Length(EvS)) And (EvS[EvP] >= '0') And (EvS[EvP] <= '9') Do
          Begin
            X := X * 10 + Ord(EvS[EvP]) - 48;
            Inc(EvP);
          End;
        T := T + Chr(X And 255);
      End
      Else
      Begin
        Inc(EvP);
        Repeat
          While (EvP <= Length(EvS)) And (EvS[EvP] <> '''') Do
          Begin
            T := T + EvS[EvP];
            Inc(EvP);
          End;
          If EvP > Length(EvS) Then
          Begin
            EvFail(Acc('Cha^ine non termin^ee'));
            Exit;
          End;
          Inc(EvP);
          If (EvP <= Length(EvS)) And (EvS[EvP] = '''') Then
          Begin
            T := T + '''';
            Inc(EvP);
          End
          Else Break;
        Until False;
      End;
    End;
    SetStr(V, T);
  End
  Else If IsIdStart(C) Then
  Begin
    N := EvIdent;
    If N = 'NOT' Then
    Begin
      EvFactor(V);
      If V.K = vkBool Then V.I := 1 - V.I
      Else If V.K = vkInt Then V.I := Not V.I
      Else EvFail(Acc('Types incompatibles'));
    End
    Else If N = 'TRUE' Then SetBool(V, True)
    Else If N = 'FALSE' Then SetBool(V, False)
    Else If N = 'PI' Then SetReal(V, Pi)
    Else If N = 'MAXINT' Then SetInt(V, 32767)
    Else If N = 'MAXLONGINT' Then SetInt(V, 2147483647)
    Else If N = 'NIL' Then SetInt(V, 0)
    Else If EvPeekCh = '(' Then
    Begin
      Inc(EvP);
      If (N = 'SIZEOF') Or (N = 'HIGH') Or (N = 'LOW') Then
      Begin
        T := EvIdent;
        If Not TypeSize(T, Sz, Lo, Hi) Then
        Begin
          EvFail(Acc('Type inconnu de l''^evaluateur : ') + T);
          Exit;
        End;
        If N = 'SIZEOF' Then SetInt(V, Sz) Else If N = 'HIGH' Then SetInt(V, Hi) Else SetInt(V, Lo);
        If (T = 'CHAR') And (N <> 'SIZEOF') Then SetStr(V, Chr(V.I));
        If (T = 'BOOLEAN') And (N <> 'SIZEOF') Then SetBool(V, V.I <> 0);
      End
      Else
      Begin
        EvExpr(A);
        If EvErr <> '' Then Exit;
        If N = 'ORD' Then
        Begin
          If (A.K = vkStr) And (Length(A.S) = 1) Then SetInt(V, Ord(A.S[1]))
          Else If (A.K = vkInt) Or (A.K = vkBool) Then SetInt(V, A.I)
          Else EvFail(Acc('Ord : type ordinal attendu'));
        End
        Else If N = 'CHR' Then
        Begin
          If A.K = vkInt Then SetStr(V, Chr(A.I And 255)) Else EvFail(Acc('Chr : entier attendu'));
        End
        Else If N = 'LENGTH' Then
        Begin
          If A.K = vkStr Then SetInt(V, Length(A.S)) Else EvFail(Acc('Length : cha^ine attendue'));
        End
        Else If N = 'UPCASE' Then
        Begin
          If A.K = vkStr Then SetStr(V, UpStr(A.S)) Else EvFail(Acc('UpCase : caract^gre attendu'));
        End
        Else If (N = 'SUCC') Or (N = 'PRED') Then
        Begin
          If N = 'SUCC' Then X := 1 Else X := -1;
          If A.K = vkInt Then SetInt(V, A.I + X)
          Else If (A.K = vkStr) And (Length(A.S) = 1) Then SetStr(V, Chr((Ord(A.S[1]) + X) And 255))
          Else EvFail(Acc('Type ordinal attendu'));
        End
        Else If N = 'ODD' Then
        Begin
          If A.K = vkInt Then SetBool(V, Odd(A.I)) Else EvFail(Acc('Odd : entier attendu'));
        End
        Else If (N = 'HI') Or (N = 'LO') Then
        Begin
          If A.K <> vkInt Then EvFail(Acc('Entier attendu'))
          Else If N = 'HI' Then SetInt(V, (A.I Shr 8) And 255)
          Else SetInt(V, A.I And 255);
        End
        Else If N = 'ABS' Then
        Begin
          If A.K = vkInt Then SetInt(V, Abs(A.I))
          Else If A.K = vkReal Then SetReal(V, Abs(A.R))
          Else EvFail(Acc('Nombre attendu'));
        End
        Else If N = 'SQR' Then
        Begin
          If A.K = vkInt Then
          Begin
            If Abs(A.I) > 46340 Then SetReal(V, AsReal(A) * AsReal(A)) Else SetInt(V, A.I * A.I);
          End
          Else If A.K = vkReal Then
          Begin
            If Abs(A.R) > 1.0E150 Then EvFail(Acc('D^ebordement')) Else SetReal(V, A.R * A.R);
          End
          Else EvFail(Acc('Nombre attendu'));
        End
        Else If (N = 'SQRT') Or (N = 'SIN') Or (N = 'COS') Or (N = 'ARCTAN') Or (N = 'LN') Or (N = 'EXP') Or
                (N = 'TRUNC') Or (N = 'ROUND') Or (N = 'INT') Or (N = 'FRAC') Then
        Begin
          If (A.K <> vkInt) And (A.K <> vkReal) Then
          Begin
            EvFail(Acc('Nombre attendu'));
            Exit;
          End;
          R := AsReal(A);
          If N = 'SQRT' Then
          Begin
            If R < 0 Then EvFail(Acc('Sqrt : nombre n^egatif')) Else SetReal(V, Sqrt(R));
          End
          Else If N = 'SIN' Then
          Begin
            If Abs(R) > 1.0E15 Then EvFail(Acc('Argument trop grand')) Else SetReal(V, Sin(R));
          End
          Else If N = 'COS' Then
          Begin
            If Abs(R) > 1.0E15 Then EvFail(Acc('Argument trop grand')) Else SetReal(V, Cos(R));
          End
          Else If N = 'ARCTAN' Then SetReal(V, ArcTan(R))
          Else If N = 'LN' Then
          Begin
            If R <= 0 Then EvFail(Acc('Ln : nombre positif attendu')) Else SetReal(V, Ln(R));
          End
          Else If N = 'EXP' Then
          Begin
            If R > 690 Then EvFail(Acc('D^ebordement')) Else SetReal(V, Exp(R));
          End
          Else If (N = 'TRUNC') Or (N = 'ROUND') Then
          Begin
            If (R > 2147483647.0) Or (R < -2147483647.0) Then EvFail(Acc('Hors des bornes d''un LongInt'))
            Else If N = 'TRUNC' Then SetInt(V, Trunc(R)) Else SetInt(V, Round(R));
          End
          Else If N = 'INT' Then
          Begin
            If Abs(R) > 2147483647.0 Then SetReal(V, R) Else SetReal(V, Trunc(R));
          End
          Else
          Begin
            If Abs(R) > 2147483647.0 Then SetReal(V, 0) Else SetReal(V, R - Trunc(R));
          End;
        End
        Else EvFail(Acc('Fonction inconnue de l''^evaluateur : ') + N);
      End;
      If EvPeekCh <> ')' Then EvFail(Acc(') attendue')) Else Inc(EvP);
    End
    Else If Not EvSourceConst(N, V) Then
      EvFail(Acc('Symbole inconnu : ') + N + Acc(' (une variable demande le programme en cours d''ex^ecution, dans OS2-Zero Debugger)'));
  End
  Else If C = #0 Then EvFail(Acc('Expression incompl^gte'))
  Else EvFail(Acc('Caract^gre inattendu : ') + C);
End;

Procedure EvTerm(Var V : TVal);
Var B : TVal; Op : String; RA, RB : Real;
Begin
  EvFactor(V);
  While EvErr = '' Do
  Begin
    If EvPeekCh = '*' Then Op := '*'
    Else If EvPeekCh = '/' Then Op := '/'
    Else
    Begin
      Op := EvPeekWord;
      If (Op <> 'DIV') And (Op <> 'MOD') And (Op <> 'AND') And (Op <> 'SHL') And (Op <> 'SHR') Then Exit;
    End;
    If (Op = '*') Or (Op = '/') Then Inc(EvP) Else Op := EvIdent;
    EvFactor(B);
    If EvErr <> '' Then Exit;
    If Op = 'AND' Then
    Begin
      If (V.K = vkBool) And (B.K = vkBool) Then SetBool(V, (V.I And B.I) <> 0)
      Else If (V.K = vkInt) And (B.K = vkInt) Then SetInt(V, V.I And B.I)
      Else EvFail(Acc('Types incompatibles'));
    End
    Else If (V.K In [vkInt, vkReal]) And (B.K In [vkInt, vkReal]) Then
    Begin
      If (Op = '*') And (V.K = vkInt) And (B.K = vkInt) And (Abs(AsReal(V) * 1.0) < 46340) And (Abs(B.I) < 46340) Then
        SetInt(V, V.I * B.I)
      Else If Op = '*' Then
      Begin
        RA := AsReal(V); RB := AsReal(B);
        If (Abs(RA) > 1.0E150) And (Abs(RB) > 1.0) Or (Abs(RB) > 1.0E150) And (Abs(RA) > 1.0) Then EvFail(Acc('D^ebordement'))
        Else
        Begin
          RA := RA * RB;
          If (V.K = vkInt) And (B.K = vkInt) And (RA <= 2147483647.0) And (RA >= -2147483647.0) Then SetInt(V, V.I * B.I)
          Else SetReal(V, RA);
        End;
      End
      Else If Op = '/' Then
      Begin
        RB := AsReal(B);
        If RB = 0 Then EvFail(Acc('Division par z^ero'))
        Else
        Begin
          RA := AsReal(V);
          If (Abs(RB) < 1.0) And (Abs(RA) > 1.0E150) Then EvFail(Acc('D^ebordement')) Else SetReal(V, RA / RB);
        End;
      End
      Else If (V.K = vkInt) And (B.K = vkInt) Then
      Begin
        If Op = 'DIV' Then
        Begin
          If B.I = 0 Then EvFail(Acc('Division par z^ero')) Else SetInt(V, V.I Div B.I);
        End
        Else If Op = 'MOD' Then
        Begin
          If B.I = 0 Then EvFail(Acc('Division par z^ero')) Else SetInt(V, V.I Mod B.I);
        End
        Else If Op = 'SHL' Then SetInt(V, V.I Shl (B.I And 31))
        Else SetInt(V, V.I Shr (B.I And 31));
      End
      Else EvFail(Acc('Op^erande entier attendu pour ') + Op);
    End
    Else EvFail(Acc('Types incompatibles'));
  End;
End;

Procedure EvSimple(Var V : TVal);
Var B : TVal; Op : String; RA : Real;
Begin
  EvTerm(V);
  While EvErr = '' Do
  Begin
    If EvPeekCh = '+' Then Op := '+'
    Else If EvPeekCh = '-' Then Op := '-'
    Else
    Begin
      Op := EvPeekWord;
      If (Op <> 'OR') And (Op <> 'XOR') Then Exit;
    End;
    If (Op = '+') Or (Op = '-') Then Inc(EvP) Else Op := EvIdent;
    EvTerm(B);
    If EvErr <> '' Then Exit;
    If (Op = 'OR') Or (Op = 'XOR') Then
    Begin
      If (V.K = vkBool) And (B.K = vkBool) Then
      Begin
        If Op = 'OR' Then SetBool(V, (V.I Or B.I) <> 0) Else SetBool(V, (V.I Xor B.I) <> 0);
      End
      Else If (V.K = vkInt) And (B.K = vkInt) Then
      Begin
        If Op = 'OR' Then SetInt(V, V.I Or B.I) Else SetInt(V, V.I Xor B.I);
      End
      Else EvFail(Acc('Types incompatibles'));
    End
    Else If (Op = '+') And (V.K = vkStr) And (B.K = vkStr) Then SetStr(V, Copy(V.S + B.S, 1, 255))
    Else If (V.K In [vkInt, vkReal]) And (B.K In [vkInt, vkReal]) Then
    Begin
      If Op = '+' Then RA := AsReal(V) + AsReal(B) Else RA := AsReal(V) - AsReal(B);
      If Not RealOk(RA) Then EvFail(Acc('D^ebordement'))
      Else If (V.K = vkInt) And (B.K = vkInt) And (RA <= 2147483647.0) And (RA >= -2147483647.0) Then
      Begin
        If Op = '+' Then SetInt(V, V.I + B.I) Else SetInt(V, V.I - B.I);
      End
      Else SetReal(V, RA);
    End
    Else EvFail(Acc('Types incompatibles'));
  End;
End;

Procedure EvExpr(Var V : TVal);
Var B : TVal; Op : String; C : Char; Cmp : LongInt; RA, RB : Real;
Begin
  EvSimple(V);
  If EvErr <> '' Then Exit;
  C := EvPeekCh;
  Op := '';
  If C = '=' Then Op := '='
  Else If C = '<' Then
  Begin
    Op := '<';
    If (EvP < Length(EvS)) And (EvS[EvP + 1] = '>') Then Op := '<>'
    Else If (EvP < Length(EvS)) And (EvS[EvP + 1] = '=') Then Op := '<=';
  End
  Else If C = '>' Then
  Begin
    Op := '>';
    If (EvP < Length(EvS)) And (EvS[EvP + 1] = '=') Then Op := '>=';
  End;
  If Op = '' Then Exit;
  EvP := EvP + Length(Op);
  EvSimple(B);
  If EvErr <> '' Then Exit;
  Cmp := 0;
  If (V.K = vkStr) And (B.K = vkStr) Then
  Begin
    If V.S < B.S Then Cmp := -1 Else If V.S > B.S Then Cmp := 1;
  End
  Else If (V.K In [vkInt, vkReal]) And (B.K In [vkInt, vkReal]) Then
  Begin
    RA := AsReal(V); RB := AsReal(B);
    If RA < RB Then Cmp := -1 Else If RA > RB Then Cmp := 1;
  End
  Else If (V.K = vkBool) And (B.K = vkBool) Then
  Begin
    If V.I < B.I Then Cmp := -1 Else If V.I > B.I Then Cmp := 1;
  End
  Else
  Begin
    EvFail(Acc('Types incompatibles'));
    Exit;
  End;
  If Op = '=' Then SetBool(V, Cmp = 0)
  Else If Op = '<>' Then SetBool(V, Cmp <> 0)
  Else If Op = '<' Then SetBool(V, Cmp < 0)
  Else If Op = '>' Then SetBool(V, Cmp > 0)
  Else If Op = '<=' Then SetBool(V, Cmp <= 0)
  Else SetBool(V, Cmp >= 0);
End;

Function RealStr(R : Real) : String;
Var S : String;
Begin
  If (Abs(R) >= 1.0E-4) And (Abs(R) < 1.0E15) Or (R = 0) Then
  Begin
    Str(R : 0 : 10, S);
    If Pos('.', S) > 0 Then
    Begin
      While S[Length(S)] = '0' Do Delete(S, Length(S), 1);
      If S[Length(S)] = '.' Then S := S + '0';
    End;
  End
  Else Str(R, S);
  RealStr := Trim(S);
End;

Function QuoteStr(S : String) : String;
Var R : String; K : LongInt;
Begin
  R := '''';
  For K := 1 To Length(S) Do
  Begin
    If S[K] < ' ' Then R := R + '''#' + IStr(Ord(S[K])) + ''''
    Else If S[K] = '''' Then R := R + ''''''
    Else R := R + S[K];
  End;
  QuoteStr := Copy(R + '''', 1, 255);
End;

{ evaluation d'une expression (avec specificateur ,H ,C ,D) ; Ok faux
  si erreur (le texte rendu est alors le message) }
Function Evaluate(E : String; Var Ok : Boolean) : String;
Var V : TVal; Fmt : Char; P : LongInt;
Begin
  Ok := False;
  Fmt := ' ';
  P := Length(E);
  While (P > 0) And (E[P] = ' ') Do Dec(P);
  If (P > 2) And (E[P - 1] = ',') And (UpCase(E[P]) In ['H', 'C', 'D', 'X']) Then
  Begin
    Fmt := UpCase(E[P]);
    E := Copy(E, 1, P - 2);
  End;
  EvS := E; EvP := 1; EvErr := ''; EvDepth := 0;
  EvDoc := ActiveDoc;
  If EvDoc <= 0 Then EvDoc := -1;
  If (EvDoc < 0) And (TopEditWin >= 0) Then EvDoc := Wins[TopEditWin].Doc;
  If Trim(E) = '' Then
  Begin
    Evaluate := '';
    Exit;
  End;
  EvExpr(V);
  If (EvErr = '') And (EvPeekCh <> #0) Then EvFail(Acc('Fin d''expression attendue'));
  If EvErr <> '' Then
  Begin
    Evaluate := EvErr;
    Exit;
  End;
  Ok := True;
  Case V.K Of
    vkInt :
      If (Fmt = 'H') Or (Fmt = 'X') Then Evaluate := '$' + HexStr(V.I, 1)
      Else If Fmt = 'C' Then Evaluate := QuoteStr(Chr(V.I And 255))
      Else Evaluate := IStr(V.I);
    vkReal : Evaluate := RealStr(V.R);
    vkBool : If V.I <> 0 Then Evaluate := 'True' Else Evaluate := 'False';
    vkStr :
      If (Fmt = 'D') And (Length(V.S) = 1) Then Evaluate := IStr(Ord(V.S[1]))
      Else Evaluate := QuoteStr(V.S);
  End;
End;

{ ==================================================================== }
{ Partie 16 - Aide integree                                            }
{ ==================================================================== }
{ Les rubriques sont construites au demarrage (HT : nouvelle rubrique,
  HK : mots-cles de Ctrl+F1, H : une ligne). Un lien s'ecrit ~texte|ID~
  (ou ~MOT~ : la rubrique MOT). Fenetre d'aide : Tab / Maj+Tab
  choisissent un lien, Entree (ou double clic) le suit, Alt+F1 revient,
  Echap ferme. Dans l'index, la frappe cherche le mot. }

Const
  MaxTopic = 260;
  MaxHLink = 200;

Var
  HelpT : TText;
  HTopId : Array[0..MaxTopic - 1] Of String[20];
  HTopTitle : Array[0..MaxTopic - 1] Of String[50];
  HTopKeys : Array[0..MaxTopic - 1] Of String[80];
  HTopFirst, HTopCount : Array[0..MaxTopic - 1] Of LongInt;
  NTopic : LongInt;
  HLinkL, HLinkC, HLinkW : Array[0..MaxHLink - 1] Of LongInt;
  HLinkId : Array[0..MaxHLink - 1] Of String[20];
  NHLink : LongInt;
  HelpTop : LongInt;
  HelpSearch : String;

Procedure HT(Id, Title : String);
Begin
  If NTopic >= MaxTopic Then Exit;
  HTopId[NTopic] := Id;
  HTopTitle[NTopic] := Acc(Title);
  HTopKeys[NTopic] := ',' + Id + ',';
  HTopFirst[NTopic] := HelpT.N;
  HTopCount[NTopic] := 0;
  Inc(NTopic);
End;

Procedure HK(Keys : String);
Begin
  If NTopic > 0 Then HTopKeys[NTopic - 1] := HTopKeys[NTopic - 1] + UpStr(Keys) + ',';
End;

Procedure H(S : String);
Begin
  If NTopic = 0 Then Exit;
  TxAdd(HelpT, Acc(S));
  Inc(HTopCount[NTopic - 1]);
End;

Function FindTopic(Id : String) : LongInt;
Var K : LongInt;
Begin
  FindTopic := -1;
  Id := UpStr(Id);
  For K := 0 To NTopic - 1 Do
    If HTopId[K] = Id Then
    Begin
      FindTopic := K;
      Exit;
    End;
  For K := 0 To NTopic - 1 Do
    If Pos(',' + Id + ',', HTopKeys[K]) > 0 Then
    Begin
      FindTopic := K;
      Exit;
    End;
End;

{ texte affiche d'une ligne d'aide (liens sans leur marque) et liens }
Function HelpLineText(Const S : String; L : LongInt; Collect : Boolean) : String;
Var R, Lnk, Id : String; K, P : LongInt;
Begin
  R := '';
  K := 1;
  While K <= Length(S) Do
  Begin
    If S[K] = '~' Then
    Begin
      Inc(K);
      Lnk := '';
      While (K <= Length(S)) And (S[K] <> '~') Do
      Begin
        Lnk := Lnk + S[K];
        Inc(K);
      End;
      Inc(K);
      P := Pos('|', Lnk);
      If P > 0 Then
      Begin
        Id := Copy(Lnk, P + 1, 255);
        Lnk := Copy(Lnk, 1, P - 1);
      End
      Else Id := UpStr(Plain(Lnk));
      If Collect And (NHLink < MaxHLink) Then
      Begin
        HLinkL[NHLink] := L; HLinkC[NHLink] := Length(R); HLinkW[NHLink] := Length(Lnk);
        HLinkId[NHLink] := Id;
        Inc(NHLink);
      End;
      R := R + Lnk;
    End
    Else
    Begin
      R := R + S[K];
      Inc(K);
    End;
  End;
  HelpLineText := R;
End;

Procedure CollectLinks;
Var K : LongInt;
Begin
  NHLink := 0;
  If (HelpTopic < 0) Or (HelpTopic >= NTopic) Then Exit;
  For K := 0 To HTopCount[HelpTopic] - 1 Do
    Dummy := Length(HelpLineText(TxGet(HelpT, HTopFirst[HelpTopic] + K), K, True));
  If HelpLinkSel >= NHLink Then HelpLinkSel := NHLink - 1;
  If (HelpLinkSel < 0) And (NHLink > 0) Then HelpLinkSel := 0;
End;

Procedure OpenHelpWin;
Var W : LongInt;
Begin
  If (HelpWin >= 0) And Wins[HelpWin].Used Then
  Begin
    ActivateWin(HelpWin);
    Exit;
  End;
  W := NewWin(wkHelp, -1, 3, DeskTop + 2, ScrW - 4, DeskBot - 2);
  If W < 0 Then Exit;
  Wins[W].Num := 0;
  HelpWin := W;
End;

Procedure GoTopic(T : LongInt; Push : Boolean);
Begin
  If (T < 0) Or (T >= NTopic) Then Exit;
  If Push And (HelpTopic >= 0) And (HelpTopic <> T) Then
  Begin
    If HelpHistN >= 32 Then
    Begin
      Move(HelpHist[1], HelpHist[0], 31 * SizeOf(LongInt));
      HelpHistN := 31;
    End;
    HelpHist[HelpHistN] := HelpTopic;
    Inc(HelpHistN);
  End;
  HelpTopic := T;
  HelpTop := 0;
  HelpLinkSel := 0;
  HelpSearch := '';
  CollectLinks;
  OpenHelpWin;
End;

Procedure ShowHelpTopic(Id : String);
Var T : LongInt;
Begin
  If TestMode Then Exit;
  T := FindTopic(Id);
  If T < 0 Then T := FindTopic('AIDE');
  GoTopic(T, True);
End;

{ Ctrl+F1 : rubrique du mot du curseur ; sinon l'index }
Procedure ShowHelpWord(W : String);
Var T : LongInt;
Begin
  T := FindTopic(UpStr(W));
  If T < 0 Then
  Begin
    T := FindTopic('INDEX');
    GoTopic(T, True);
    If W <> '' Then StatusInfo := Acc('Pas de rubrique pour ') + W + Acc(' : index de l''aide');
    Exit;
  End;
  GoTopic(T, True);
End;

Procedure HelpBack;
Begin
  If HelpHistN <= 0 Then
  Begin
    StatusInfo := Acc('Pas de rubrique pr^ec^edente');
    Exit;
  End;
  Dec(HelpHistN);
  HelpTopic := HelpHist[HelpHistN];
  HelpTop := 0; HelpLinkSel := 0;
  CollectLinks;
  OpenHelpWin;
End;

Procedure DrawHelpWin(W : LongInt; Act : Boolean);
Var X1, Y1, X2, Y2, R, K, L, A, J : LongInt; S, T : String;
Begin
  X1 := Wins[W].X1; Y1 := Wins[W].Y1; X2 := Wins[W].X2; Y2 := Wins[W].Y2;
  If (HelpTopic < 0) Or (HelpTopic >= NTopic) Then T := 'Aide' Else T := 'Aide - ' + HTopTitle[HelpTopic];
  FillR(X1, Y1, X2, Y2, ' ', Pal[clHelpText]);
  WinFrame(W, Act, Pal[clHelpFrame], Pal[clHelpFrame], (Pal[clHelpFrame] And $F0) Or $0A, T);
  If (HelpTopic < 0) Or (HelpTopic >= NTopic) Then Exit;
  R := Y2 - Y1 - 1;
  For K := 0 To R - 1 Do
  Begin
    L := HelpTop + K;
    If L >= HTopCount[HelpTopic] Then Break;
    S := TxGet(HelpT, HTopFirst[HelpTopic] + L);
    T := HelpLineText(S, L, False);
    A := Pal[clHelpText];
    { titre (ligne qui commence par =) }
    If (T <> '') And (T[1] = '=') Then
    Begin
      Delete(T, 1, 1);
      A := Pal[clHelpHead];
    End;
    PutS(X1 + 2, Y1 + 1 + K, Copy(T, 1, X2 - X1 - 3), A);
  End;
  For J := 0 To NHLink - 1 Do
    If (HLinkL[J] >= HelpTop) And (HLinkL[J] < HelpTop + R) Then
    Begin
      If J = HelpLinkSel Then A := Pal[clHelpLinkSel] Else A := Pal[clHelpLink];
      For K := 0 To HLinkW[J] - 1 Do
        If X1 + 2 + HLinkC[J] + K < X2 Then
          AttrR(X1 + 2 + HLinkC[J] + K, Y1 + 1 + HLinkL[J] - HelpTop, X1 + 2 + HLinkC[J] + K,
                Y1 + 1 + HLinkL[J] - HelpTop, A);
    End;
  If Act Then VScroll(X2, Y1 + 1, Y2 - 1, HelpTop, MaxI(1, HTopCount[HelpTopic] - R + 1), Pal[clEdScroll]);
End;

Procedure HelpScrollToLink(W : LongInt);
Var R : LongInt;
Begin
  If (HelpLinkSel < 0) Or (HelpLinkSel >= NHLink) Then Exit;
  R := Wins[W].Y2 - Wins[W].Y1 - 1;
  If HLinkL[HelpLinkSel] < HelpTop Then HelpTop := HLinkL[HelpLinkSel];
  If HLinkL[HelpLinkSel] >= HelpTop + R Then HelpTop := HLinkL[HelpLinkSel] - R + 1;
End;

Procedure HelpFollow;
Var T : LongInt;
Begin
  If (HelpLinkSel < 0) Or (HelpLinkSel >= NHLink) Then Exit;
  T := FindTopic(HLinkId[HelpLinkSel]);
  If T < 0 Then StatusErr := Acc('Rubrique absente : ') + HLinkId[HelpLinkSel]
  Else GoTopic(T, True);
End;

{ touche dans la fenetre d'aide ; vrai si traitee }
Function HelpKey(W : LongInt; Var E : TEvent) : Boolean;
Var R, Mx, K, J : LongInt; C : Char;
Begin
  HelpKey := True;
  R := Wins[W].Y2 - Wins[W].Y1 - 1;
  Mx := MaxI(0, HTopCount[HelpTopic] - R);
  If E.Key = kbTab Then
  Begin
    If NHLink > 0 Then HelpLinkSel := (HelpLinkSel + 1) Mod NHLink;
    HelpScrollToLink(W);
  End
  Else If E.Key = kbShTab Then
  Begin
    If NHLink > 0 Then HelpLinkSel := (HelpLinkSel + NHLink - 1) Mod NHLink;
    HelpScrollToLink(W);
  End
  Else If E.Key = kbEnter Then HelpFollow
  Else If E.Key = kbEsc Then CloseWinRaw(W)
  Else If E.Key = kbUp Then HelpTop := MaxI(0, HelpTop - 1)
  Else If E.Key = kbDown Then HelpTop := MinI(Mx, HelpTop + 1)
  Else If E.Key = kbPgUp Then HelpTop := MaxI(0, HelpTop - R)
  Else If E.Key = kbPgDn Then HelpTop := MinI(Mx, HelpTop + R)
  Else If (E.Key = kbHome) Or (E.Key = kbCtPgUp) Then HelpTop := 0
  Else If (E.Key = kbEnd) Or (E.Key = kbCtPgDn) Then HelpTop := Mx
  Else If E.Key = kbBack Then
  Begin
    If HelpSearch <> '' Then Delete(HelpSearch, Length(HelpSearch), 1);
  End
  Else If (E.Key > 32) And (E.Key < 256) Then
  Begin
    { recherche dans les liens (index) : le texte tape }
    C := UpCase(Chr(E.Key));
    HelpSearch := HelpSearch + C;
    For J := 0 To NHLink - 1 Do
    Begin
      K := J;
      If Copy(UpStr(Plain(HelpLineText(TxGet(HelpT, HTopFirst[HelpTopic] + HLinkL[K]), -1, False))), HLinkC[K] + 1,
              Length(HelpSearch)) = HelpSearch Then
      Begin
        HelpLinkSel := K;
        HelpScrollToLink(W);
        Exit;
      End;
    End;
    HelpSearch := C;
  End
  Else HelpKey := False;
End;

{ clic dans la fenetre d'aide : un lien (double clic : le suivre) }
Procedure HelpClick(W : LongInt; Var E : TEvent);
Var L, C, J : LongInt;
Begin
  L := E.MY - Wins[W].Y1 - 1 + HelpTop;
  C := E.MX - Wins[W].X1 - 2;
  For J := 0 To NHLink - 1 Do
    If (HLinkL[J] = L) And (C >= HLinkC[J]) And (C < HLinkC[J] + HLinkW[J]) Then
    Begin
      If (HelpLinkSel = J) Or E.Dbl Then
      Begin
        HelpLinkSel := J;
        HelpFollow;
      End
      Else HelpLinkSel := J;
      Exit;
    End;
End;

{ boite A propos (comme celle de TP7 : grise, bouton OK vert) }
Procedure AboutBox;
Begin
  If TestMode Then Exit;
  DlgBegin(44, 14, 'A propos', 'AIDE');
  Dummy := AddCtl(ckStatic, 13, 2, 17, 1, 'Zero Turbo Pascal');
  Dummy := AddCtl(ckStatic, 16, 3, 12, 1, 'Version ' + Version);
  Dummy := AddCtl(ckStatic, 11, 5, 22, 1, Acc('EDI texte d''OS2-Zero'));
  Dummy := AddCtl(ckStatic, 12, 6, 20, 1, Acc('compilateur OS2PC'));
  Dummy := AddCtl(ckStatic, 7, 8, 30, 1, #184' 2026 Sylvain Maltais');
  Dummy := AddCtl(ckStatic, 9, 9, 26, 1, 'www.gladir.com/os2-0');
  Dummy := AddButton(16, 11, 12, '  ~O~K  ', cmOK, True);
  Dummy := DlgExec;
  DlgEnd;
End;

{ Aide, Fichiers d'aide : reference complete PASCAL.INF dans VIEW.EXE }
Procedure HelpFiles;
Var Vw, Inf : String; Rc, R, I : LongInt; Res : Array[0..1] Of LongInt;
Begin
  Vw := 'C:\VIEW.EXE';
  If Not FileExists(Vw) Then Vw := ExeDir + 'VIEW.EXE';
  Inf := 'C:\PASCAL.INF';
  If Not FileExists(Inf) Then Inf := ExeDir + 'PASCAL.INF';
  DlgBegin(60, 13, 'Fichiers d''aide', 'AIDE');
  Dummy := AddStatic(3, 2, 'Aide int^egr^ee : TURBO.EXE (toujours charg^ee).');
  Dummy := AddStatic(3, 4, 'R^ef^erence compl^gte du langage :');
  I := AddInput(3, 5, 52, Inf, 79);
  If FileExists(Vw) Then Dummy := AddStatic(3, 7, 'Lecteur : ' + Vw + ' (bureau PM)')
  Else Dummy := AddStatic(3, 7, 'VIEW.EXE est introuvable.');
  Dummy := AddButton(8, 9, 14, '~O~uvrir', cmOK, True);
  Dummy := AddButton(24, 9, 12, 'Annuler', cmCancel, False);
  Dummy := AddButton(38, 9, 12, 'Aide', cmHelpBtn, False);
  Repeat
    R := DlgExec;
    If R = cmHelpBtn Then ShowHelpTopic('AIDE');
  Until R <> cmHelpBtn;
  Inf := Trim(Ctl[I].Text);
  DlgEnd;
  If R <> cmOK Then Exit;
  If Not FileExists(Vw) Then
  Begin
    ErrorBox(Acc('VIEW.EXE est introuvable.'));
    Exit;
  End;
  If Not FileExists(Inf) Then
  Begin
    ErrorBox(Acc('Fichier introuvable : ') + Inf);
    Exit;
  End;
  SetArgs(Vw, Inf);
  Res[0] := 0; Res[1] := 0;
  Rc := DosExecPgm(LongInt(@FailBuf), 64, 4, LongInt(@ArgBuf), 0, LongInt(@Res), Z(Vw));
  If Rc <> 0 Then ErrorBox(Acc('Impossible de lancer ') + Vw + ' (erreur ' + IStr(Rc) + ').')
  Else StatusInfo := Inf + Acc(' ouvert dans VIEW.EXE (bureau PM)');
End;

{ ---- contenu de l'aide ---- }

Procedure BuildHelpMain;
Begin
  HT('AIDE', 'Sommaire');
  H('=Zero Turbo Pascal - Sommaire de l''aide');
  H('');
  H('  ~Utiliser l''aide|UTILISER~            ~Index|INDEX~');
  H('');
  H('=Environnement');
  H('  ~Les menus|MENUS~                  ~Touches de l''^editeur|TOUCHES~');
  H('  ~Fen^xtres|CMD_FENETRES~                     ~Souris|SOURIS~');
  H('  ~Fen^xtre OS/2 et plein ^ecran|SESSION~');
  H('  ~Compiler avec OS2PC|CMD_COMPILER~       ~Ex^ecuter|CMD_EXECUTER~');
  H('  ~D^eboguer|CMD_DEBOGAGE~                   ~Configuration TURBO.TP|OPT_CONFIG~');
  H('');
  H('=Langage');
  H('  ~Langage Pascal|LANGAGE~             ~Mots r^eserv^es|RESERVES~');
  H('  ~Directives de compilation|DIRECTIVES~  ~Types|TYPES~');
  H('  ~Instructions|INSTRUCTIONS~               ~Proc^edures et fonctions|PROCFUNC~');
  H('  ~Unit^es standard|UNITES~            ~Op^erateurs|OPERATEURS~');
  H('');
  H('=Messages');
  H('  ~Erreurs du compilateur|ERREURS~     ~Erreurs d''ex^ecution|RUNTIME~');
  H('');
  H('  ~A propos de Zero Turbo Pascal|APROPOS~');

  HT('UTILISER', 'Utiliser l''aide');
  H('=Utiliser l''aide');
  H('');
  H('F1 ouvre l''aide sur ce que vous faites : la commande du menu en');
  H('surbrillance, la bo^ite de dialogue ouverte, ou ce sommaire.');
  H('Ctrl+F1 donne la rubrique du mot sous le curseur de l''^editeur');
  H('(WriteLn, Begin, $R...). Maj+F1 ouvre l''~index|INDEX~.');
  H('');
  H('Dans une rubrique, les mots en surbrillance sont des liens :');
  H('  Tab, Maj+Tab   lien suivant, lien pr^ec^edent');
  H('  Entr^ee         suivre le lien choisi (ou double clic)');
  H('  Alt+F1         rubrique pr^ec^edente');
  H('  ^Echap          fermer la fen^xtre d''aide');
  H('Dans l''index, tapez le d^ebut d''un mot pour y aller.');
  H('');
  H('La r^ef^erence compl^gte du langage (PASCAL.INF) s''ouvre dans');
  H('VIEW.EXE par Aide, ~Fichiers d''aide|AIDE~.');
  H('');
  H('Retour au ~sommaire|AIDE~');

  HT('APROPOS', 'A propos');
  H('=Zero Turbo Pascal ' + Version);
  H('');
  H('EDI texte d''OS2-Zero : un environnement de d^eveloppement dans');
  H('l''esprit de l''EDI classique des ann^ees 1990, mais qui compile avec');
  H('OS2PC, le compilateur Pascal d''OS2-Zero, et produit des programmes');
  H('OS/2 32 bits (PE ou LX) ou MS-DOS 16 bits.');
  H('');
  H('Programme OS/2 32 bits en mode texte : il fonctionne en plein ^ecran');
  H('ou dans une fen^xtre OS/2, sans la limite de 64 Ko ni celle de la');
  H('m^emoire conventionnelle.');
  H('');
  H(#184' 2026 Sylvain Maltais - www.gladir.com/os2-0');
  H('');
  H('Voir aussi : ~Sommaire|AIDE~');

  HT('SESSION', 'Fen^xtre OS/2 et plein ^ecran');
  H('=Fen^xtre OS/2 et plein ^ecran');
  H('');
  H('Zero Turbo Pascal s''ex^ecute dans une session OS/2 en mode texte');
  H('(80 colonnes, 25 lignes). La souris fonctionne dans les deux cas.');
  H('');
  H('Dans une fen^xtre OS/2, la fen^xtre garde pour elle quelques touches :');
  H('  Maj+Inser   colle le presse-papiers de PM (comme une frappe) ;');
  H('              utilisez Ctrl+K C pour copier un bloc dans le fichier');
  H('  Ctrl+Inser  copie dans le presse-papiers de PM ; Ctrl+K K / B');
  H('  Maj+fl^eche haut / bas, Maj+PgPr^ec / PgSuiv : d^efilement de la');
  H('              fen^xtre ; utilisez Ctrl+K B et Ctrl+K K pour marquer');
  H('              un bloc, ou la souris (glisser).');
  H('  F10         ouvre la barre de menus (Ctrl+F10 aussi) ; Alt+Espace');
  H('              ouvre le menu de la fen^xtre');
  H('  Alt+F9      r^eduit la fen^xtre : Compiler, Compiler (Alt+C C) ou');
  H('              un clic sur Alt+F9 dans la ligne d''^etat');
  H('  Alt+F10     agrandit la fen^xtre : bouton droit pour le menu local');
  H('  Alt+F5      restaure la fen^xtre : D^eboguer, ^Ecran utilisateur');
  H('  Alt+F4      ferme la fen^xtre apr^gs confirmation : l''EDI est alors');
  H('              arr^xt^e sans enregistrer ; quittez plut^ot par Alt+X');
  H('En plein ^ecran, toutes les touches arrivent ^a l''EDI.');
  H('');
  H('Voir aussi : ~Touches de l''^editeur|TOUCHES~, ~Souris|SOURIS~');

  HT('SOURIS', 'Souris');
  H('=Souris');
  H('');
  H('  Clic sur la barre de menus      ouvre le menu');
  H('  Clic dans le texte              place le curseur');
  H('  Glisser dans le texte           marque un bloc (plein ^ecran)');
  H('  Maj+clic                         ^etend le bloc jusqu''au clic');
  H('  Double clic                      marque le mot');
  H('  Clic sur ['#254']                      ferme la fen^xtre');
  H('  Clic sur ['#24']                      zoom');
  H('  Glisser le titre                 d^eplace la fen^xtre');
  H('  Glisser le coin inf^erieur droit change sa taille');
  H('  Clic sur l''ascenseur             d^efile');
  H('  Bouton droit                     menu local (Alt+F10)');
  H('  Ctrl+bouton droit                action de Options, Environnement,');
  H('                                   Souris');
  H('  Clic sur la ligne d''^etat        la commande de la touche');
  H('');
  H('Dans une fen^xtre OS/2 la fen^xtre ne transmet que les clics : glisser');
  H('n''y marque pas de bloc (utilisez Maj+clic).');
End;

Procedure BuildHelpMenus;
Begin
  HT('MENUS', 'Les menus');
  H('=Les menus');
  H('');
  H('F10 ou Alt+lettre ouvre la barre de menus ; les fl^eches choisissent,');
  H('Entr^ee ex^ecute, ^Echap ferme. La lettre en surbrillance choisit une');
  H('commande directement.');
  H('');
  H('  ~Fichier|MENU_FICHIER~      fichiers, impression, invite OS/2, quitter');
  H('  ~Edition|MENU_EDITION~      annuler, presse-papiers');
  H('  ~Chercher|MENU_CHERCHER~     chercher, remplacer, aller ^a la ligne');
  H('  ~Ex^ecuter|CMD_EXECUTER~     ex^ecuter, pas ^a pas, param^etres');
  H('  ~Compiler|CMD_COMPILER~     compiler, make, build, destination');
  H('  ~D^eboguer|CMD_DEBOGAGE~     points d''arr^xt, espions, ^evaluer');
  H('  ~Outils|CMD_OUTILS~       messages, grep, outils configurables');
  H('  ~Options|MENU_OPTIONS~      compilateur, r^epertoires, environnement');
  H('  ~Fen^xtre|CMD_FENETRES~      disposition et choix des fen^xtres');
  H('  ~Aide|AIDE~         cette aide');
  H('');
  H('Alt+S ouvre aussi Chercher et Alt+W Fen^xtre (touches d''origine).');

  HT('MENU_FICHIER', 'Menu Fichier');
  H('=Menu Fichier');
  H('');
  H('  ~Nouveau|CMD_NOUVEAU~                 nouvelle fen^xtre NONAMEnn.PAS');
  H('  ~Ouvrir|CMD_OUVRIR~            F3     ouvre un fichier');
  H('  ~Enregistrer|CMD_ENREG~       F2     enregistre le fichier actif');
  H('  Enregistrer sous           autre nom ou autre r^epertoire');
  H('  Tout enregistrer           tous les fichiers modifi^es');
  H('  ~Changer de r^epertoire|CMD_CHDIR~');
  H('  ~Imprimer|CMD_IMPRIMER~                imprime le fichier ou le bloc');
  H('  Configuration de l''imprimante');
  H('  ~Invite de commandes OS/2|CMD_SESSION~');
  H('  ~Quitter|CMD_QUITTER~           Alt+X');
  H('Les derniers fichiers ferm^es suivent : choisissez-en un pour le');
  H('rouvrir ^a la m^eme ligne.');

  HT('CMD_NOUVEAU', 'Nouveau');
  H('=Fichier, Nouveau');
  H('');
  H('Ouvre une fen^xtre d''^edition vide nomm^ee NONAME00.PAS, NONAME01.PAS...');
  H('Le nom d^efinitif est demand^e ^a l''enregistrement (F2).');
  H('Un source sans nom peut ^etre compil^e : l''ex^ecutable va dans le');
  H('r^epertoire de travail.');

  HT('CMD_OUVRIR', 'Ouvrir');
  HK('F3');
  H('=Fichier, Ouvrir (F3)');
  H('');
  H('Le champ Nom accepte un nom de fichier, un masque (*.PAS) ou un');
  H('r^epertoire. La liste montre les fichiers du masque, puis ..\, les');
  H('r^epertoires et les unit^es (C:\, D:\...). Entr^ee ou double clic sur un');
  H('r^epertoire y va ; sur un fichier, l''ouvre. Fl^eche bas dans le champ');
  H('Nom : historique. Le bas de la bo^ite montre le chemin, la taille et');
  H('la date du fichier choisi.');
  H('');
  H('Ouvrir ajoute une fen^xtre ; Remplacer met le fichier dans la fen^xtre');
  H('active (le fichier qui s''y trouvait est ferm^e). Un fichier d^ej^a ouvert');
  H('est seulement mis au premier plan.');
  H('Il n''y a pas de limite de 64 Ko : le texte est dans la m^emoire du');
  H('programme OS/2 32 bits ; une ligne fait au plus 255 caract^gres.');

  HT('CMD_ENREG', 'Enregistrer');
  HK('F2');
  H('=Fichier, Enregistrer (F2)');
  H('');
  H('Enregistre le fichier de la fen^xtre active (lignes termin^ees par');
  H('CR LF). Un fichier sans nom passe par Enregistrer sous.');
  H('Options, Environnement, ^Editeur : copie .BAK de l''ancienne version,');
  H('tabulations ^a la place des espaces de t^ete.');
  H('Enregistrer sous : choisit un nouveau nom ; Tout enregistrer :');
  H('enregistre tous les fichiers modifi^es (marqu^es * en bas du cadre).');

  HT('CMD_CHDIR', 'Changer de r^epertoire');
  H('=Fichier, Changer de r^epertoire');
  H('');
  H('Le r^epertoire courant est celui des bo^ites Ouvrir et des programmes');
  H('lanc^es. Tapez un chemin ou choisissez dans l''arborescence ; Chdir');
  H('descend dans le r^epertoire choisi, Retour revient au r^epertoire de');
  H('d^epart, OK l''adopte.');

  HT('CMD_IMPRIMER', 'Imprimer');
  H('=Fichier, Imprimer');
  H('');
  H('Imprime le fichier actif, ou le bloc marqu^e (Ctrl+K P). La');
  H('destination (PRN ou un fichier texte) se choisit dans Configuration');
  H('de l''imprimante. Un saut de page termine l''impression.');

  HT('CMD_SESSION', 'Invite de commandes OS/2');
  H('=Fichier, Invite de commandes OS/2');
  H('');
  H('Lance l''interpr^eteur de commandes (COMSPEC, CMD.EXE) dans cette');
  H('session, ^ecran utilisateur. Tapez EXIT pour revenir ^a l''EDI :');
  H('les fichiers restent ouverts.');

  HT('CMD_QUITTER', 'Quitter');
  HK('ALT+X');
  H('=Fichier, Quitter (Alt+X)');
  H('');
  H('Quitte Zero Turbo Pascal. Les fichiers modifi^es sont propos^es ^a');
  H('l''enregistrement. Le bureau (TURBO.DSK) et la configuration');
  H('(TURBO.TP) sont enregistr^es si Options, Environnement, Pr^ef^erences');
  H('le demande.');

  HT('MENU_EDITION', 'Menu Edition');
  H('=Menu Edition');
  H('');
  H('  ~Annuler|CMD_ANNULER~     Alt+RetArr    annule la derni^gre op^eration');
  H('  Refaire                   r^etablit ce qui a ^et^e annul^e');
  H('  ~Couper|CMD_PRESSE~      Maj+Suppr    bloc -> presse-papiers');
  H('  Copier      Ctrl+Inser   copie du bloc dans le presse-papiers');
  H('  Coller      Maj+Inser    ins^gre le bloc du presse-papiers');
  H('  Effacer     Ctrl+Suppr   supprime le bloc');
  H('  Afficher le presse-papiers');

  HT('CMD_ANNULER', 'Annuler et refaire');
  H('=Edition, Annuler et Refaire');
  H('');
  H('Les op^erations sont gard^ees (4000 au plus par fichier) : Annuler');
  H('(Alt+Retour arri^gre, Ctrl+U) les d^efait une ^a une, Refaire');
  H('(Maj+Alt+Retour arri^gre) les r^etablit. Une frappe continue compte');
  H('pour une seule op^eration si Options, Environnement, ^Editeur, Grouper');
  H('les annulations est coch^e. Ctrl+Q L r^etablit la ligne courante.');

  HT('CMD_PRESSE', 'Presse-papiers');
  H('=Le presse-papiers');
  H('');
  H('Le presse-papiers est une fen^xtre d''^edition (Edition, Afficher le');
  H('presse-papiers) : chaque copie s''y ajoute et devient son bloc ;');
  H('Coller ins^gre ce bloc. Vous pouvez y choisir un autre bloc.');
  H('Les blocs se marquent avec Maj+fl^eches, la souris, ou Ctrl+K B /');
  H('Ctrl+K K. Voir ~Touches de l''^editeur|TOUCHES~.');

  HT('MENU_CHERCHER', 'Menu Chercher');
  H('=Menu Chercher');
  H('');
  H('  ~Chercher|CMD_CHERCHER~         Ctrl+Q F');
  H('  ~Remplacer|CMD_REMPLACER~        Ctrl+Q A');
  H('  Chercher encore  Ctrl+L');
  H('  ~Aller ^a la ligne|CMD_LIGNE~');
  H('  ~Derni^gre erreur|CMD_ERREUR~        Ctrl+Q W');
  H('  ~Chercher l''erreur|CMD_CHERCHERR~');
  H('  ~Chercher la proc^edure|CMD_PROCEDURE~');

  HT('CMD_CHERCHER', 'Chercher');
  HK('CTRL+Q F,CTRL+L');
  H('=Chercher (Ctrl+Q F)');
  H('');
  H('Options : Majuscules/minuscules (distinguer la casse), Mots entiers');
  H('seulement, ~Expression r^eguli^gre|REGEX~.');
  H('Direction : en avant ou en arri^gre. Port^ee : tout le fichier ou');
  H('le texte choisi (bloc). Origine : depuis le curseur ou toute la');
  H('port^ee. Ctrl+L r^ep^ete la derni^gre recherche.');
  H('Le mot sous le curseur est propos^e ; fl^eche bas : historique.');

  HT('CMD_REMPLACER', 'Remplacer');
  HK('CTRL+Q A');
  H('=Remplacer (Ctrl+Q A)');
  H('');
  H('M^emes options que ~Chercher|CMD_CHERCHER~, plus le nouveau texte et');
  H('Demander avant chaque remplacement (Oui, Non, Tout, Annuler).');
  H('OK remplace la prochaine occurrence ; Tout changer les remplace');
  H('toutes dans la port^ee. Avec une expression r^eguli^gre, le nouveau');
  H('texte peut reprendre la correspondance par &.');

  HT('REGEX', 'Expressions r^eguli^gres');
  H('=Expressions r^eguli^gres');
  H('');
  H('  ^^        d^ebut de ligne         $       fin de ligne');
  H('  .        un caract^gre            *       z^ero fois ou plus');
  H('  +        une fois ou plus        ?       z^ero ou une fois');
  H('  [abc]    un des caract^gres       [a-z]   un intervalle');
  H('  [^^0-9]   tout sauf ces caract^gres');
  H('  \c       le caract^gre c (\. \* \[ ...)');
  H('Exemple : ^^ *procedure +[a-z]+ trouve les en-t^xtes de proc^edures.');

  HT('CMD_LIGNE', 'Aller ^a la ligne');
  H('=Chercher, Aller ^a la ligne');
  H('');
  H('Place le curseur sur la ligne indiqu^ee (la premi^gre ligne est 1).');

  HT('CMD_ERREUR', 'Derni^gre erreur');
  HK('CTRL+Q W');
  H('=Chercher, Derni^gre erreur (Ctrl+Q W)');
  H('');
  H('Rouvre le fichier de la derni^gre erreur de compilation, met le');
  H('curseur sur la ligne et la colonne de l''erreur et r^ep^ete le message');
  H('en rouge sur la ligne d''^etat.');

  HT('CMD_CHERCHERR', 'Chercher l''erreur');
  H('=Chercher, Chercher l''erreur');
  H('');
  H('Une erreur d''ex^ecution donne une adresse (Runtime error 200 at');
  H('0040A13C). Tapez cette adresse : la carte .MAP du programme (Options,');
  H('^Editeur de liens, Carte d^etaill^ee) donne la proc^edure qui la contient');
  H('et le curseur va ^a son en-t^xte. OS2PC n''^ecrit pas les num^eros de');
  H('ligne : la recherche s''arr^xte ^a la proc^edure.');

  HT('CMD_PROCEDURE', 'Chercher la proc^edure');
  H('=Chercher, Chercher la proc^edure');
  H('');
  H('Liste les proc^edures, fonctions, constructeurs et destructeurs du');
  H('fichier actif avec leur ligne ; Entr^ee y va.');
End;

Procedure BuildHelpRun;
Begin
  HT('CMD_EXECUTER', 'Ex^ecuter');
  HK('CTRL+F9');
  H('=Ex^ecuter, Ex^ecuter (Ctrl+F9)');
  H('');
  H('Compile le ~fichier principal|CMD_PRINCIPAL~ (ou le fichier actif) s''il a');
  H('chang^e depuis la derni^gre compilation, puis l''ex^ecute dans cette');
  H('session : l''^ecran utilisateur remplace l''EDI jusqu''^a la fin du');
  H('programme. Alt+F5 montre ensuite cet ^ecran. Un programme qui ouvre');
  H('des fen^xtres de Presentation Manager se lance sur le bureau.');
  H('Les ~param^etres|CMD_PARAMETRES~ lui sont transmis.');

  HT('CMD_PARAMETRES', 'Param^etres');
  H('=Ex^ecuter, Param^etres');
  H('');
  H('Ligne de commande du programme ex^ecut^e (ParamStr, ParamCount).');

  HT('CMD_DEBOGAGE', 'D^eboguer');
  HK('F7,F8,F4,CTRL+F2');
  H('=D^ebogage');
  H('');
  H('OS2PC n''^ecrit pas d''informations de ligne : il n''y a donc pas de');
  H('d^ebogueur int^egr^e ligne par ligne. Tracer (F7), Pas ^a pas (F8) et');
  H('Aller au curseur (F4) compilent le programme avec la carte .MAP');
  H('(-GD) et l''ouvrent dans OS2-Zero Debugger (OS2DBG.EXE, sur le bureau');
  H('PM) : arr^xt au d^ebut du programme (Main) ou ^a l''entr^ee de la');
  H('proc^edure du curseur, puis pas ^a pas par instruction (fen^xtre CPU,');
  H('proc^edures nomm^ees). En plein ^ecran, Ctrl+^Echap montre le bureau.');
  H('R^einitialiser le programme (Ctrl+F2) arr^xte le d^ebogueur.');
  H('');
  H('Les ~points d''arr^xt|CMD_POINTS~ et les ~espions|CMD_ESPIONS~ sont gard^es');
  H('avec le bureau ; ~^Evaluer|CMD_EVALUER~ calcule les expressions');
  H('constantes.');

  HT('CMD_COMPILER', 'Compiler');
  HK('ALT+F9,F9,OS2PC');
  H('=Compiler (Alt+F9), Make (F9), Build');
  H('');
  H('Le compilateur est OS2PC (C:\OS2PC.EXE ou celui d''Options,');
  H('R^epertoires). Le texte de l''^editeur est compil^e tel quel, m^eme s''il');
  H('n''est pas enregistr^e, avec les ~directives|OPT_COMPILATEUR~ d''Options,');
  H('Compilateur. La bo^ite Compilation montre le fichier, la ligne et la');
  H('phase ; ^Echap interrompt.');
  H('Une erreur ferme la bo^ite, met le curseur ^a l''endroit de l''erreur');
  H('et affiche le message en rouge sur la ligne d''^etat ; la fen^xtre');
  H('~Messages|CMD_MESSAGES~ garde toute la sortie.');
  H('');
  H('Compiler : le fichier actif. Make : le fichier principal, s''il a');
  H('chang^e. Build : le fichier principal, toujours. Un programme OS2PC');
  H('tient dans un seul source : Make et Build ne diff^erent que par ce test.');
  H('Voir ~Destination|CMD_DESTINATION~, ~Cible|CMD_CIBLE~, ~Informations|CMD_INFO~.');

  HT('CMD_DESTINATION', 'Destination');
  H('=Compiler, Destination');
  H('');
  H('Disque : l''ex^ecutable est ^ecrit ^a c^ot^e du source (ou dans le');
  H('r^epertoire EXE d''Options, R^epertoires). M^emoire : il va dans le');
  H('r^epertoire temporaire et il est effac^e en quittant (le programme');
  H('doit ^etre un fichier pour qu''OS/2 le charge).');

  HT('CMD_CIBLE', 'Cible');
  H('=Compiler, Cible');
  H('');
  H('  OS/2 PE (d^efaut)   programme 32 bits d''OS2-Zero (-COS2)');
  H('  OS/2 LX            ex^ecutable LX qui n''importe que DOSCALLS : il');
  H('                     tourne aussi sur un OS/2 d''origine (-COS2LX)');
  H('  MS-DOS             programme 16 bits (-CD), machine virtuelle DOS');
  H('  Linux 32 bits      ex^ecutable ELF32 i386 statique (-CLINUX32), sans');
  H('                     extension : il tourne sous Linux et dans OS2-Zero');
  H('                     (le noyau le lance par ELFRUN) ; Ctrl+F9 l''ex^ecute');
  H('  Linux 64 bits      ex^ecutable ELF64 x86-64 statique (-CLINUX64)');
  H('  macOS 64 bits      ex^ecutable Mach-O 64 bits x86-64 pour macOS en mode');
  H('                     console (-CMACOS64), sans extension ; Ctrl+F9 le fait');
  H('                     ex^ecuter par MACHORUN.EXE, la couche macOS d''OS2-Zero');
  H('  macOS 64 bits ARM  ex^ecutable Mach-O 64 bits arm64 pour macOS sur');
  H('                     processeur Apple (M1 et suivants), en mode console');
  H('                     (-CMACOSARM64), sans extension, sign^e ad hoc ;');
  H('                     Ctrl+F9 le fait ex^ecuter par MACHORUN.EXE');
  H('  Android ARM64      ex^ecutable ELF64 aarch64 pour Android (et Linux');
  H('                     ARM64), console, statique, PIE (-CANDROID64), sans');
  H('                     extension ; sur le t^el^ephone : adb push, puis adb');
  H('                     shell ; Ctrl+F9 le fait ex^ecuter par MACHORUN.EXE');

  HT('CMD_PRINCIPAL', 'Fichier principal');
  H('=Compiler, Fichier principal');
  H('');
  H('Le fichier compil^e par Make, Build, Ex^ecuter et le d^ebogage, quelle');
  H('que soit la fen^xtre active. Effacer le fichier principal revient au');
  H('fichier de la fen^xtre active.');

  HT('CMD_INFO', 'Informations');
  H('=Compiler, Informations');
  H('');
  H('R^esultat de la derni^gre compilation : source, ex^ecutable, cible,');
  H('lignes, taille du code et des donn^ees, importations, dur^ee,');
  H('avertissements ; m^emoire libre d''OS/2 et nombre de fichiers.');

  HT('CMD_POINTS', 'Points d''arr^xt');
  HK('CTRL+F8');
  H('=Points d''arr^xt (Ctrl+F8)');
  H('');
  H('Ctrl+F8 pose ou retire un point d''arr^xt sur la ligne du curseur');
  H('(ligne en rouge). D^eboguer, Points d''arr^xt les liste : Modifier');
  H('(condition, nombre de passages), Supprimer, Voir (aller ^a la ligne),');
  H('Tout effacer. Ils suivent les lignes quand le texte change et sont');
  H('gard^es dans TURBO.DSK. OS2PC ne donnant pas les adresses des lignes,');
  H('OS2-Zero Debugger ne s''arr^xte pas encore sur eux : ils servent de');
  H('rep^eres (Aller au curseur s''arr^xte ^a la proc^edure).');

  HT('CMD_PILE', 'Pile des appels et registres');
  HK('CTRL+F3');
  H('=Pile des appels (Ctrl+F3) et Registres');
  H('');
  H('Ces fen^xtres montrent l''^etat du programme sous le d^ebogueur. Le pas');
  H('^a pas se fait dans OS2-Zero Debugger, qui a ses propres fen^xtres');
  H('(CPU, registres, pile, m^emoire) : les fen^xtres de l''EDI indiquent o^v');
  H('les trouver et ne montrent pas de valeurs invent^ees.');

  HT('CMD_ESPIONS', 'Espions');
  HK('CTRL+F7');
  H('=Espions (Ctrl+F7)');
  H('');
  H('La fen^xtre Espions liste des expressions et leur valeur. Les');
  H('expressions constantes (nombres, cha^ines, constantes du source,');
  H('fonctions standard) sont calcul^ees ; une variable demande le');
  H('programme en cours d''ex^ecution : la fen^xtre le dit.');
  H('Dans la fen^xtre : Inser ajoute, Suppr retire, Entr^ee modifie.');

  HT('CMD_SORTIE', 'Sortie et ^ecran utilisateur');
  HK('ALT+F5');
  H('=Sortie, ^Ecran utilisateur (Alt+F5)');
  H('');
  H('La fen^xtre Sortie montre l''^ecran laiss^e par le dernier programme ;');
  H('Alt+F5 le montre en entier (une touche pour revenir).');

  HT('CMD_EVALUER', '^Evaluer/modifier');
  HK('CTRL+F4');
  H('=^Evaluer/modifier (Ctrl+F4)');
  H('');
  H('Calcule une expression constante du Pascal :');
  H('  ($FF + 1) * 2      Chr(65) + ''BC''      Sqrt(2)      MaxLongInt');
  H('  SizeOf(LongInt)    High(Word)          ScrW * 2   (Const du source)');
  H('Sp^ecificateurs : ,H hexad^ecimal  ,C caract^gre  ,D d^ecimal.');
  H('Modifier change la valeur d''une variable du programme en cours :');
  H('ce n''est possible que dans OS2-Zero Debugger.');

  HT('CMD_MESSAGES', 'Messages');
  HK('ALT+F7,ALT+F8');
  H('=Outils, Messages');
  H('');
  H('Sortie du compilateur et des outils (Grep). Entr^ee ou double clic');
  H('sur une ligne qui cite un fichier et une ligne y va. Alt+F8 et');
  H('Alt+F7 vont au message suivant et pr^ec^edent depuis l''^editeur.');

  HT('CMD_GREP', 'Grep');
  HK('SHIFT+F2,GREP');
  H('=Outils, Grep (Maj+F2)');
  H('');
  H('Cherche un motif dans des fichiers avec la commande GREP (C:\GREP.EXE) :');
  H('-n num^eros de ligne, -i sans la casse ; $WORD est remplac^e par le mot');
  H('sous le curseur. Les lignes trouv^ees vont dans la fen^xtre Messages :');
  H('Entr^ee ouvre le fichier ^a la ligne. Arguments par d^efaut : Options,');
  H('Outils (-n -H -i $WORD *.PAS ; -H : nom du fichier). Sans GREP.EXE,');
  H('Grep pour OS2Zero (C:\ZGREP.EXE) s''ouvre sur le bureau.');

  HT('CMD_OUTILS', 'Outils');
  H('=Le menu Outils');
  H('');
  H('Options, Outils ajoute des programmes au menu Outils (8 au plus),');
  H('avec une touche (Maj+F3 ^a Maj+F10). Macros des arguments :');
  H('  $EDNAME  fichier actif      $EXENAME  dernier ex^ecutable');
  H('  $DIR $NAME $EXT  parties du fichier actif   $LINE $COL  curseur');
  H('  $PROMPT  demande les arguments    $SAVE  enregistre tout');
  H('  $CAP     sortie dans la fen^xtre Messages');
  H('Sans $CAP, le programme s''ex^ecute dans cette session (^ecran');
  H('utilisateur).');

  HT('CMD_BLOCS', 'Lire et ^ecrire un bloc');
  H('=Ctrl+K R et Ctrl+K W');
  H('');
  H('Ctrl+K R ins^gre un fichier au curseur (il devient le bloc) ; Ctrl+K W');
  H('^ecrit le bloc dans un fichier.');
End;

Procedure BuildHelpOptions;
Begin
  HT('MENU_OPTIONS', 'Menu Options');
  H('=Menu Options');
  H('');
  H('  ~Compilateur|OPT_COMPILATEUR~    directives, symboles, compatibilit^e');
  H('  ~M^emoire|OPT_MEMOIRE~        pile et tas ({$M})');
  H('  ~^Editeur de liens|OPT_LIENS~ carte .MAP');
  H('  ~D^ebogueur|OPT_DEBOGUEUR~      informations de d^ebogage');
  H('  ~R^epertoires|OPT_REPERTOIRES~    EXE, inclusions, unit^es, compilateur');
  H('  ~Outils|CMD_OUTILS~         programmes du menu Outils');
  H('  ~Environnement|OPT_ENV~  pr^ef^erences, ^editeur, souris, couleurs');
  H('  ~Ouvrir, Enregistrer|OPT_CONFIG~ la configuration TURBO.TP');

  HT('OPT_COMPILATEUR', 'Options du compilateur');
  H('=Options, Compilateur');
  H('');
  H('Directives ajout^ees en t^ete du source compil^e (celles du source');
  H('restent prioritaires). OS2PC respecte :');
  H('  ~$R|DIR_R~ v^erification des bornes  ~$I|DIR_I~ contr^ole des E/S');
  H('  ~$Q|DIR_Q~ d^ebordement             ~$B|DIR_B~ ^evaluation bool^eenne compl^gte');
  H('  ~$A|DIR_A~ alignement               ~$X|DIR_X~ syntaxe ^etendue');
  H('  $N coprocesseur, $G code 286');
  H('Symboles conditionnels : -D (s^epar^es par ; ), pour {$IFDEF}.');
  H('Compatibilit^e : TP7 (d^efaut), TP6, TP5.5, TP5, TP4 (-tpN).');
  H('Les options ^a cocher sans effet sur OS2PC ($S, $V, $T, $P, $E, $L, $D)');
  H('sont gard^ees pour la configuration mais gris^ees.');

  HT('OPT_MEMOIRE', 'M^emoire');
  H('=Options, M^emoire');
  H('');
  H('Taille de la pile, tas minimal et maximal, ajout^es comme');
  H('{$M pile,tasmin,tasmax} : OS2PC utilise la taille de la pile pour');
  H('le fil principal du programme OS/2. Le tas d''un programme OS/2 32');
  H('bits grandit selon les besoins.');

  HT('OPT_LIENS', '^Editeur de liens');
  H('=Options, ^Editeur de liens');
  H('');
  H('Carte : aucune, segments (-GS), publics (-GP) ou d^etaill^ee (-GD) :');
  H('fichier .MAP ^a c^ot^e de l''ex^ecutable, lu par OS2-Zero Debugger et');
  H('par Chercher l''erreur. Le tampon de l''^editeur de liens n''a pas de');
  H('sens pour OS2PC (tout en m^emoire).');

  HT('OPT_DEBOGUEUR', 'D^ebogueur');
  H('=Options, D^ebogueur');
  H('');
  H('Informations de d^ebogage : -V. D^ebogage int^egr^e ou autonome : le');
  H('d^ebogueur est toujours OS2-Zero Debugger (programme PM s^epar^e).');
  H('Permutation d''^ecran : l''^ecran utilisateur est toujours gard^e.');

  HT('OPT_REPERTOIRES', 'R^epertoires');
  H('=Options, R^epertoires');
  H('');
  H('  EXE          o^v ^ecrire les ex^ecutables (vide : ^a c^ot^e du source)');
  H('  Inclusions   -I    Unit^es  -U    Objets  -O');
  H('  Compilateur  chemin d''OS2PC.EXE (d^efaut : C:\OS2PC.EXE)');

  HT('OPT_OUTILS', 'Options, Outils');
  H('=Options, Outils');
  H('');
  H('Jusqu''^a 8 programmes ajout^es au menu Outils. Pour chacun :');
  H('le titre (un tilde devant la lettre soulign^ee), le chemin du programme,');
  H('ses param^etres et sa touche (Maj+F3 ^a Maj+F10). Macros des');
  H('param^etres :');
  H('');
  H('  $EDNAME   fichier de la fen^xtre active');
  H('  $DIR $NAME $EXT   r^epertoire, nom et extension de ce fichier');
  H('  $EXENAME  dernier ex^ecutable produit');
  H('  $LINE $COL        position du curseur');
  H('  $SAVE     enregistrer les fichiers avant');
  H('  $PROMPT   demander les param^etres au lancement');
  H('  $CAP MSG  sortie du programme dans la fen^xtre Messages');
  H('');
  H('Voir aussi ~Outils|CMD_OUTILS~ et ~Grep|CMD_GREP~.');

  HT('OPT_ENV', 'Environnement');
  H('=Options, Environnement');
  H('');
  H('Pr^ef^erences : enregistrement automatique des fichiers avant');
  H('d''ex^ecuter, du bureau (TURBO.DSK) et de la configuration.');
  H('^Editeur : insertion, indentation automatique, tabulations,');
  H('remplissage optimal, retour arri^gre d^esindente, blocs persistants,');
  H('grouper les annulations, copie .BAK, coloration syntaxique,');
  H('taille des tabulations, fichiers color^es (*.PAS;*.INC...).');
  H('Souris : action de Ctrl+bouton droit, vitesse du double clic,');
  H('boutons invers^es. D^emarrage : options lues au lancement.');
  H('Couleurs : chaque ^el^ement de l''^ecran.');

  HT('OPT_CONFIG', 'Configuration TURBO.TP');
  H('=Configuration TURBO.TP');
  H('');
  H('Fichier texte CLE=VALEUR : options du compilateur, m^emoire,');
  H('r^epertoires, outils, pr^ef^erences, ^editeur, souris, couleurs,');
  H('derniers fichiers. Lu au d^emarrage dans le r^epertoire courant puis');
  H('dans celui de TURBO.EXE. Options, Ouvrir lit un autre fichier ;');
  H('Enregistrer ^ecrit TURBO.TP. Le bureau (fen^xtres ouvertes, curseurs,');
  H('points d''arr^xt, espions) va dans TURBO.DSK.');

  HT('CMD_FENETRES', 'Fen^xtres');
  HK('F5,F6,ALT+F3,ALT+0,CTRL+F5');
  H('=Menu Fen^xtre');
  H('');
  H('  Mosa^tque, Cascade    disposition des fen^xtres');
  H('  Tout fermer, Rafra^ichir l''affichage');
  H('  Taille/D^eplacer Ctrl+F5 : fl^eches d^eplacent, Maj+fl^eches changent');
  H('                  la taille, Entr^ee termine');
  H('  Zoom F5, Suivante F6, Pr^ec^edente Maj+F6, Fermer Alt+F3');
  H('  Liste Alt+0     toutes les fen^xtres ; Alt+1 ^a Alt+9 : la fen^xtre de');
  H('                  ce num^ero');
End;

Procedure BuildHelpKeys;
Begin
  HT('TOUCHES', 'Touches de l''^editeur');
  H('=Touches de l''^editeur');
  H('');
  H('=D^eplacement');
  H('  Fl^eches, Ctrl+E X S D       ligne, caract^gre');
  H('  Ctrl+Gauche/Droite, Ctrl+A F mot pr^ec^edent / suivant');
  H('  D^ebut, Fin, Ctrl+Q S / Q D   d^ebut / fin de la ligne');
  H('  PgPr^ec, PgSuiv, Ctrl+R / C   page');
  H('  Ctrl+D^ebut/Fin, Ctrl+Q E/X   haut / bas de la fen^xtre');
  H('  Ctrl+PgPr^ec/PgSuiv, Ctrl+Q R/C  d^ebut / fin du fichier');
  H('  Ctrl+W, Ctrl+Z               d^efiler d''une ligne');
  H('  Ctrl+Q B / Q K               d^ebut / fin du bloc');
  H('  Ctrl+Q P                     position pr^ec^edente');
  H('  Ctrl+Q [ / Q ]               parenth^ese correspondante');
  H('  Ctrl+K 0..9, Ctrl+Q 0..9     poser / atteindre une marque');
  H('=Insertion et suppression');
  H('  Inser, Ctrl+V                insertion / refrappe');
  H('  Suppr, Ctrl+G ; RetArr, Ctrl+H  caract^gre');
  H('  Ctrl+T mot ; Ctrl+Y ligne ; Ctrl+Q Y fin de la ligne');
  H('  Ctrl+N ins^erer une ligne ; Ctrl+P caract^gre de contr^ole suivant');
  H('  Tab                          tabulation intelligente');
  H('  Alt+RetArr, Ctrl+U annuler ; Ctrl+Q L r^etablir la ligne');
  H('=Blocs');
  H('  Maj+fl^eches, souris         marquer');
  H('  Ctrl+K B / K K               d^ebut / fin du bloc');
  H('  Ctrl+K T mot ; Ctrl+K L ligne ; Ctrl+K H cacher / montrer');
  H('  Ctrl+K C copier ; Ctrl+K V d^eplacer ; Ctrl+K Y supprimer');
  H('  Ctrl+K I / K U d^ecaler ; Ctrl+K R lire ; Ctrl+K W ^ecrire');
  H('  Ctrl+K P imprimer ; Ctrl+K S enregistrer');
  H('  Ctrl+Inser, Maj+Suppr, Maj+Inser, Ctrl+Suppr presse-papiers');
  H('=Options');
  H('  Ctrl+O I indentation ; Ctrl+O T tabulations ; Ctrl+O F remplissage');
  H('  Ctrl+O U retour arri^gre d^esindente ; Ctrl+O O ins^erer les');
  H('  directives du compilateur au curseur');
  H('=Autres');
  H('  Ctrl+F1 aide sur le mot ; Ctrl+F8 point d''arr^xt ; Alt+F10 menu local');
  H('Voir aussi ~Fen^xtre OS/2 et plein ^ecran|SESSION~.');
End;

Procedure BuildHelpLang;
Begin
  HT('LANGAGE', 'Langage Pascal');
  H('=Le langage Pascal d''OS2PC');
  H('');
  H('Un programme :');
  H('  Program Nom;              { en-t^xte }');
  H('  Uses Dos, Crt;            { unit^es }');
  H('  Const ... Type ... Var ...');
  H('  Procedure ...; Function ...;');
  H('  Begin');
  H('    { instructions }');
  H('  End.');
  H('');
  H('  ~Mots r^eserv^es|RESERVES~   ~Types|TYPES~   ~Instructions|INSTRUCTIONS~');
  H('  ~Proc^edures et fonctions|PROCFUNC~   ~Op^erateurs|OPERATEURS~');
  H('  ~Directives|DIRECTIVES~   ~Unit^es standard|UNITES~');
  H('');
  H('Programmes OS/2 : appels aux DLL par');
  H('  Function X(A : LongInt) : LongInt; External ''DOSCALLS'';');

  HT('RESERVES', 'Mots r^eserv^es');
  H('=Mots r^eserv^es');
  H('');
  H('  And Array Asm ~Begin~ ~Case~ ~Const~ Constructor Destructor Div ~Do|FOR~');
  H('  DownTo Else End Exports File ~For~ ~Function|PROCFUNC~ Goto ~If~');
  H('  Implementation In Inherited Inline Interface Label Library Mod');
  H('  Nil Not Object Of Or Packed ~Procedure|PROCFUNC~ ~Program|LANGAGE~');
  H('  ~Record|TYPES~ ~Repeat~ Set Shl Shr String Then To ~Type|TYPES~ ~Unit|UNITES~');
  H('  Until ~Uses|UNITES~ ~Var~ ~While~ ~With~ Xor');

  HT('BEGIN', 'Begin...End');
  HK('END');
  H('=Begin ... End');
  H('');
  H('Instruction compos^ee : une suite d''instructions s^epar^ees par ; .');
  H('  If X > 0 Then');
  H('  Begin');
  H('    WriteLn(X);');
  H('    Dec(X);');
  H('  End;');

  HT('CONST', 'Const');
  H('=Const');
  H('');
  H('  Const');
  H('    Max = 100;                       { constante }');
  H('    Nom : String[10] = ''OS2-Zero'';   { constante typ^ee (initialis^ee) }');
  H('    Tab : Array[1..3] Of Byte = (1, 2, 3);');
  H('^Evaluer (Ctrl+F4) conna^it les constantes simples du source.');

  HT('VAR', 'Var');
  H('=Var');
  H('');
  H('  Var');
  H('    I, J : LongInt;');
  H('    S : String;');
  H('    F : Text;');
  H('Dans un en-t^xte de proc^edure, Var passe le param^etre par adresse.');

  HT('IF', 'If...Then...Else');
  HK('THEN,ELSE');
  H('=If ... Then ... Else');
  H('');
  H('  If Condition Then Instruction1 Else Instruction2;');
  H('Pas de ; avant Else. Voir aussi ~Case~.');

  HT('CASE', 'Case...Of');
  HK('OF');
  H('=Case ... Of');
  H('');
  H('  Case C Of');
  H('    ''A''..''Z'' : WriteLn(''lettre'');');
  H('    ''0''..''9'' : WriteLn(''chiffre'');');
  H('  Else');
  H('    WriteLn(''autre'');');
  H('  End;');

  HT('FOR', 'For...Do');
  HK('DO,TO,DOWNTO');
  H('=For ... To / DownTo ... Do');
  H('');
  H('  For I := 1 To 10 Do WriteLn(I);');
  H('  For I := 10 DownTo 1 Do Write(I, '' '');');
  H('Voir aussi ~While~, ~Repeat~, Break, Continue.');

  HT('WHILE', 'While...Do');
  H('=While ... Do');
  H('');
  H('  While Not EOF(F) Do');
  H('  Begin');
  H('    ReadLn(F, S);');
  H('  End;');

  HT('REPEAT', 'Repeat...Until');
  HK('UNTIL');
  H('=Repeat ... Until');
  H('');
  H('  Repeat');
  H('    Inc(I);');
  H('  Until I >= 10;');
  H('Le corps est ex^ecut^e au moins une fois.');

  HT('WITH', 'With...Do');
  H('=With ... Do');
  H('');
  H('  With Point Do');
  H('  Begin');
  H('    X := 1; Y := 2;');
  H('  End;');

  HT('INSTRUCTIONS', 'Instructions');
  H('=Instructions');
  H('');
  H('  affectation  V := expression');
  H('  appel        NomProc(param^etres)');
  H('  ~Begin~ ... End      ~If~ ... Then ... Else    ~Case~ ... Of');
  H('  ~For~ ... Do          ~While~ ... Do           ~Repeat~ ... Until');
  H('  ~With~ ... Do         Goto ^etiquette          Asm ... End');
  H('  Exit, Halt, Break, Continue');

  HT('TYPES', 'Types');
  HK('INTEGER,LONGINT,BYTE,WORD,REAL,BOOLEAN,CHAR,STRING,RECORD,ARRAY,SET');
  H('=Types');
  H('');
  H('  Byte 0..255             ShortInt -128..127');
  H('  Word 0..65535           Integer -32768..32767');
  H('  LongInt 32 bits sign^e   Cardinal, LongWord 32 bits');
  H('  Boolean, Char           String (255), String[n], AnsiString ($H+)');
  H('  Real, Single, Double, Extended, Comp');
  H('  Pointer, ^^T             Array[a..b] Of T     Record ... End');
  H('  Set Of T                File, File Of T, Text');
  H('  Type Couleur = (Rouge, Vert, Bleu);   { ^enum^eration }');
  H('Dans un programme OS/2 32 bits, Integer reste sur 16 bits ; les');
  H('param^etres des appels aux DLL sont des LongInt.');

  HT('PROCFUNC', 'Proc^edures et fonctions');
  HK('PROCEDURE,FUNCTION,FORWARD,EXTERNAL');
  H('=Proc^edures et fonctions');
  H('');
  H('  Procedure Echange(Var A, B : LongInt);');
  H('  Var T : LongInt;');
  H('  Begin');
  H('    T := A; A := B; B := T;');
  H('  End;');
  H('');
  H('  Function Carre(X : Real) : Real;');
  H('  Begin');
  H('    Carre := X * X;');
  H('  End;');
  H('Param^etres : par valeur, Var (adresse), Const. Forward annonce une');
  H('routine d^efinie plus loin ; External ''DLL'' l''importe d''une DLL.');

  HT('OPERATEURS', 'Op^erateurs');
  HK('DIV,MOD,AND,OR,XOR,NOT,SHL,SHR');
  H('=Op^erateurs');
  H('');
  H('  Not  @          (unaires, priorit^e la plus forte)');
  H('  *  /  Div  Mod  And  Shl  Shr');
  H('  +  -  Or  Xor');
  H('  =  <>  <  >  <=  >=  In    (priorit^e la plus faible)');
  H('/ donne un r^eel ; Div et Mod des entiers. And, Or, Xor, Not : bool^eens');
  H('ou bit ^a bit.');
End;

Procedure BuildHelpDirectives;
Begin
  HT('DIRECTIVES', 'Directives de compilation');
  H('=Directives de compilation');
  H('');
  H('Une directive s''^ecrit {$X+} ou {$X-} ; plusieurs : {$R-,S-,I-}.');
  H('OS2PC les respecte :');
  H('  ~{$A}|DIR_A~ alignement des donn^ees (A+)');
  H('  ~{$B}|DIR_B~ ^evaluation bool^eenne compl^gte (B-)');
  H('  ~{$I}|DIR_I~ contr^ole des entr^ees/sorties (I+)');
  H('  ~{$Q}|DIR_Q~ contr^ole des d^ebordements (Q-)');
  H('  ~{$R}|DIR_R~ contr^ole des bornes (R-)');
  H('  ~{$X}|DIR_X~ syntaxe ^etendue (X+)');
  H('  {$N} {$G} coprocesseur, code 286 ; {$H+} AnsiString');
  H('  {$M pile,tasmin,tasmax}   taille de la pile du programme');
  H('  {$DEFINE X} {$UNDEF X} {$IFDEF X} {$IFNDEF X} {$ELSE} {$ENDIF}');
  H('  {$MODE OBJFPC} syntaxe de Free Pascal   {$IMAGEBASE adr} DLL');
  H('Le symbole OS2PC est toujours d^efini.');

  HT('DIR_R', '{$R} Contr^ole des bornes');
  HK('$R,R+,R-');
  H('=$R : contr^ole des bornes');
  H('');
  H('{$R+} v^erifie les indices des tableaux et des cha^ines et les');
  H('affectations aux intervalles (erreur d''ex^ecution 201). D^efaut R-.');
  H('Options, Compilateur, Contr^ole des bornes.');

  HT('DIR_I', '{$I} Contr^ole des E/S');
  HK('$I,I+,I-');
  H('=$I : contr^ole des entr^ees/sorties');
  H('');
  H('{$I+} arr^xte le programme sur une erreur d''E/S ; {$I-} laisse le');
  H('programme tester ~IOResult~. D^efaut I+.');
  H('  {$I-} Reset(F); {$I+}');
  H('  If IOResult <> 0 Then WriteLn(''Fichier absent'');');

  HT('DIR_Q', '{$Q} D^ebordements');
  HK('$Q');
  H('=$Q : contr^ole des d^ebordements');
  H('');
  H('{$Q+} v^erifie les op^erations enti^eres (erreur 215). D^efaut Q-.');

  HT('DIR_B', '{$B} ^Evaluation bool^eenne');
  HK('$B');
  H('=$B : ^evaluation bool^eenne');
  H('');
  H('{$B-} (d^efaut) : ^evaluation raccourcie, A And B ne calcule pas B si');
  H('A est faux. {$B+} : ^evaluation compl^gte.');

  HT('DIR_A', '{$A} Alignement');
  HK('$A');
  H('=$A : alignement');
  H('');
  H('{$A+} aligne les champs des enregistrements ; {$A-} les serre');
  H('(Packed Record).');

  HT('DIR_X', '{$X} Syntaxe ^etendue');
  HK('$X');
  H('=$X : syntaxe ^etendue');
  H('');
  H('{$X+} (d^efaut) permet d''appeler une fonction comme une proc^edure');
  H('(r^esultat ignor^e) et les cha^ines AZT (PChar).');
End;

Procedure BuildHelpUnits;
Begin
  HT('UNITES', 'Unit^es standard');
  HK('USES');
  H('=Unit^es standard');
  H('');
  H('  ~System~    toujours pr^esente : E/S, cha^ines, m^emoire, maths');
  H('  ~Dos~       fichiers, r^epertoires, date et heure, environnement');
  H('  ~Crt~       ^ecran texte, couleurs, clavier');
  H('  ~Strings~   cha^ines termin^ees par z^ero (PChar)');
  H('OS2PC lit les unit^es de son r^epertoire (-U). Un programme d''OS2-Zero');
  H('d^eclare lui-m^eme ses appels aux DLL (External).');

  HT('SYSTEM', 'Unit^e System');
  H('=Unit^e System');
  H('');
  H('=Entr^ees/sorties');
  H('  ~WriteLn~ Write ~ReadLn~ Read ~Assign~ ~Reset~ ~Rewrite~ Append ~Close~');
  H('  ~EOF~ EOLn ~BlockRead~ BlockWrite ~Seek~ FilePos FileSize ~IOResult~');
  H('  Erase Rename ChDir MkDir RmDir GetDir');
  H('=Cha^ines');
  H('  ~Length~ ~Copy~ ~Pos~ ~Delete~ ~Insert~ Concat ~Str~ ~Val~ ~UpCase~');
  H('=Ordinaux et nombres');
  H('  ~Ord~ ~Chr~ ~Inc~ Dec Succ Pred Odd High Low Abs Sqr Sqrt Sin Cos');
  H('  ArcTan Ln Exp Trunc Round Int Frac Pi ~Random~ Randomize');
  H('=M^emoire');
  H('  ~New~ Dispose ~GetMem~ FreeMem ~Move~ ~FillChar~ SizeOf Addr Ptr');
  H('=Programme');
  H('  ~Halt~ Exit ~ParamStr~ ParamCount RunError');

  HT('WRITELN', 'WriteLn, Write');
  HK('WRITE');
  H('=WriteLn, Write');
  H('');
  H('D^eclaration (unit^e ~System|SYSTEM~) :');
  H('  Procedure Write([Var F : Text;] V1 [, V2, ...]);');
  H('  Procedure WriteLn([Var F : Text;] V1 [, V2, ...]);');
  H('');
  H('^Ecrit des valeurs ^a l''^ecran (sortie standard) ou dans le fichier');
  H('texte F ouvert par ~Rewrite|REWRITE~ ou Append ; WriteLn ajoute une fin');
  H('de ligne. Chaque valeur peut ^xtre suivie de sa largeur (cadr^ee ^a');
  H('droite) et, pour un r^eel, du nombre de d^ecimales : V : 8, R : 0 : 2.');
  H('Types accept^es : entiers, r^eels, Char, String, Boolean, PChar.');
  H('Write vers un fichier typ^e (File Of T) ^ecrit des enregistrements.');
  H('');
  H('Exemple :');
  H('  WriteLn(''Total : '', Total : 8, '' moyenne '', M : 0 : 2);');
  H('  Write(''Nom ? ''); ReadLn(Nom);');
  H('');
  H('Voir aussi : ~ReadLn|READLN~, ~Assign|ASSIGN~, ~Str|STR~, ~IOResult|IORESULT~');

  HT('READLN', 'ReadLn, Read');
  HK('READ');
  H('=ReadLn, Read');
  H('');
  H('  ReadLn([F,] V1, V2);');
  H('Lit des valeurs au clavier ou dans le fichier texte F. ReadLn passe');
  H('ensuite ^a la ligne suivante.');

  HT('ASSIGN', 'Assign');
  H('=Assign');
  H('');
  H('  Assign(F, ''C:\DONNEES.TXT'');');
  H('Associe un nom de fichier ^a une variable fichier, avant ~Reset~,');
  H('~Rewrite~ ou Append.');

  HT('RESET', 'Reset');
  H('=Reset');
  H('');
  H('  Reset(F);  Reset(FB, 1);');
  H('Ouvre un fichier existant (en lecture pour un fichier texte). Avec');
  H('{$I-}, ~IOResult~ indique l''erreur. FileMode choisit le mode des');
  H('fichiers non typ^es.');

  HT('REWRITE', 'Rewrite');
  H('=Rewrite');
  H('');
  H('  Rewrite(F);  Rewrite(FB, 1);');
  H('Cr^ee (ou vide) un fichier et l''ouvre en ^ecriture.');

  HT('CLOSE', 'Close');
  H('=Close');
  H('');
  H('  Close(F);');
  H('Ferme un fichier ouvert (et ^ecrit son tampon).');

  HT('EOF', 'EOF');
  H('=EOF');
  H('');
  H('  While Not EOF(F) Do ...');
  H('Vrai ^a la fin du fichier.');

  HT('BLOCKREAD', 'BlockRead, BlockWrite');
  HK('BLOCKWRITE');
  H('=BlockRead, BlockWrite');
  H('');
  H('  BlockRead(F, Tampon, Nombre, Lus);');
  H('  BlockWrite(F, Tampon, Nombre, Ecrits);');
  H('Lit ou ^ecrit des blocs dans un fichier non typ^e (Reset(F, 1)).');

  HT('SEEK', 'Seek');
  H('=Seek');
  H('');
  H('  Seek(F, Position);');
  H('Place la position d''un fichier typ^e ou non typ^e (0 : d^ebut).');

  HT('IORESULT', 'IOResult');
  H('=IOResult');
  H('');
  H('Code de la derni^gre op^eration d''E/S faite sous {$I-} (0 : r^eussie) ;');
  H('la lecture remet le code ^a z^ero. Voir ~{$I}|DIR_I~.');

  HT('LENGTH', 'Length');
  H('=Length');
  H('');
  H('  N := Length(S);');
  H('Longueur d''une cha^ine (0 ^a 255 pour String).');

  HT('COPY', 'Copy');
  H('=Copy');
  H('');
  H('  T := Copy(S, Debut, Nombre);');
  H('Partie d''une cha^ine (la premi^gre position est 1).');

  HT('POS', 'Pos');
  H('=Pos');
  H('');
  H('  P := Pos(''abc'', S);');
  H('Position d''une sous-cha^ine dans S (0 si absente).');

  HT('DELETE', 'Delete');
  H('=Delete');
  H('');
  H('  Delete(S, Debut, Nombre);');
  H('Retire des caract^gres d''une cha^ine.');

  HT('INSERT', 'Insert');
  H('=Insert');
  H('');
  H('  Insert(''abc'', S, Position);');
  H('Ins^gre une cha^ine dans S.');

  HT('STR', 'Str');
  H('=Str');
  H('');
  H('  Str(N : 6, S);  Str(R : 0 : 2, S);');
  H('Nombre -> cha^ine (m^emes formats que ~WriteLn~).');

  HT('VAL', 'Val');
  H('=Val');
  H('');
  H('  Val(S, N, Code);');
  H('Cha^ine -> nombre ; Code est la position de l''erreur (0 : r^eussi).');

  HT('UPCASE', 'UpCase');
  H('=UpCase');
  H('');
  H('  C := UpCase(C);');
  H('Majuscule d''une lettre (a..z).');

  HT('ORD', 'Ord');
  H('=Ord');
  H('');
  H('  N := Ord(''A'');   { 65 }');
  H('Rang d''une valeur ordinale (caract^gre, bool^een, ^enum^eration).');

  HT('CHR', 'Chr');
  H('=Chr');
  H('');
  H('  C := Chr(65);    { ''A'' }');
  H('Caract^gre d''un code (0..255). S''^ecrit aussi #65.');

  HT('INC', 'Inc, Dec');
  HK('DEC');
  H('=Inc, Dec');
  H('');
  H('  Inc(I);  Inc(I, 10);  Dec(I);');
  H('Augmente ou diminue une variable ordinale.');

  HT('RANDOM', 'Random, Randomize');
  HK('RANDOMIZE');
  H('=Random, Randomize');
  H('');
  H('  Randomize;  N := Random(100);  R := Random;');
  H('Nombre pseudo-al^eatoire (0..99, ou r^eel 0 <= R < 1).');

  HT('NEW', 'New, Dispose');
  HK('DISPOSE');
  H('=New, Dispose');
  H('');
  H('  New(P);  P^^.X := 1;  Dispose(P);');
  H('Alloue et lib^gre une variable dynamique point^ee par P.');

  HT('GETMEM', 'GetMem, FreeMem');
  HK('FREEMEM');
  H('=GetMem, FreeMem');
  H('');
  H('  GetMem(P, Taille);  FreeMem(P, Taille);');
  H('Bloc de m^emoire de taille quelconque (programme 32 bits : pas de');
  H('limite de 64 Ko).');

  HT('MOVE', 'Move');
  H('=Move');
  H('');
  H('  Move(Source, Dest, Nombre);');
  H('Copie des octets (les zones peuvent se chevaucher).');

  HT('FILLCHAR', 'FillChar');
  H('=FillChar');
  H('');
  H('  FillChar(Tab, SizeOf(Tab), 0);');
  H('Remplit une zone avec un octet.');

  HT('HALT', 'Halt, Exit');
  HK('EXIT');
  H('=Halt, Exit');
  H('');
  H('Halt(Code) termine le programme (code de retour, ERRORLEVEL) ;');
  H('Exit quitte la proc^edure ou la fonction en cours.');

  HT('PARAMSTR', 'ParamStr, ParamCount');
  HK('PARAMCOUNT');
  H('=ParamStr, ParamCount');
  H('');
  H('  For I := 1 To ParamCount Do WriteLn(ParamStr(I));');
  H('Param^etres de la ligne de commande (Ex^ecuter, ~Param^etres|CMD_PARAMETRES~).');
  H('ParamStr(0) est le nom du programme.');

  HT('DOS', 'Unit^e Dos');
  HK('FINDFIRST,FINDNEXT,GETDATE,GETTIME,EXEC,FSEARCH,FEXPAND,GETENV');
  H('=Unit^e Dos');
  H('');
  H('  FindFirst(''*.PAS'', AnyFile, SR); While DosError = 0 Do ...');
  H('  FindNext(SR);  SR.Name, SR.Size, SR.Attr, SR.Time');
  H('  GetDate(A, M, J, JS); GetTime(H, M, S, C); UnpackTime, PackTime');
  H('  FExpand, FSplit, FSearch, GetEnv, DiskFree, DiskSize');
  H('  Exec(Prog, Params) ; DosExitCode');
  H('Constantes : ReadOnly Hidden SysFile VolumeID Directory Archive');
  H('AnyFile.');

  HT('CRT', 'Unit^e Crt');
  HK('CLRSCR,GOTOXY,TEXTCOLOR,TEXTBACKGROUND,KEYPRESSED,READKEY,DELAY,WHEREX,WHEREY,WINDOW,SOUND,NOSOUND');
  H('=Unit^e Crt');
  H('');
  H('  ClrScr  ClrEol  GotoXY(X, Y)  WhereX  WhereY  Window(X1,Y1,X2,Y2)');
  H('  TextColor(C)  TextBackground(C)  LowVideo  NormVideo  HighVideo');
  H('  KeyPressed  ReadKey  Delay(ms)  Sound(Hz)  NoSound');
  H('Couleurs : Black Blue Green Cyan Red Magenta Brown LightGray');
  H('DarkGray LightBlue ... Yellow White, Blink.');

  HT('STRINGS', 'Unit^e Strings');
  HK('PCHAR,STRPAS,STRPCOPY,STRLEN');
  H('=Unit^e Strings');
  H('');
  H('Cha^ines termin^ees par z^ero (PChar) : StrLen StrCopy StrPCopy');
  H('StrPas StrCat StrComp StrIComp StrPos StrUpper StrLower StrNew');
  H('StrDispose. Les appels aux DLL d''OS/2 attendent souvent un PChar.');
End;

Procedure BuildHelpErrors;
Begin
  HT('ERREURS', 'Erreurs du compilateur');
  H('=Erreurs du compilateur (OS2PC)');
  H('');
  H('OS2PC s''arr^xte ^a la premi^gre erreur ; Zero Turbo Pascal met le');
  H('curseur sur la ligne (et sur le mot quand le message le cite) et');
  H('affiche le message en rouge. Messages fr^equents :');
  H('');
  H('  Erreur 3 : identificateur inconnu (NOM(ligne) ...)');
  H('     d^eclarez la constante, la variable, le type ou l''External ;');
  H('     une routine propre ^a TP ou FPC : entourez-la de');
  H('     {$IFNDEF OS2PC} ... {$ENDIF}');
  H('  ; attendu, ) attendu, := attendu   syntaxe');
  H('  Types incompatibles                v^erifiez les deux c^ot^es');
  H('  Fin de fichier inattendue          Begin sans End, commentaire');
  H('                                     non ferm^e');
  H('  Le commentaire { } ... contient une {   les commentaires { } ne');
  H('     s''imbriquent pas : ^ecrivez (* *)');
  H('  [asm] instruction non assembl^ee  d^efaut du compilateur, pas du');
  H('     programme');
  H('Les avertissements (option -w) vont dans la fen^xtre ~Messages|CMD_MESSAGES~.');

  HT('RUNTIME', 'Erreurs d''ex^ecution');
  HK('RUNTIME ERROR');
  H('=Erreurs d''ex^ecution');
  H('');
  H('  2 fichier introuvable        3 chemin introuvable');
  H('  4 trop de fichiers ouverts   5 acc^gs refus^e');
  H('  100 erreur de lecture        101 erreur d''^ecriture');
  H('  102 fichier non assign^e      103 fichier non ouvert');
  H('  104 non ouvert en lecture    105 non ouvert en ^ecriture');
  H('  106 format num^erique         200 division par z^ero');
  H('  201 hors des bornes ($R+)    202 d^ebordement de la pile');
  H('  203 tas plein                204 pointeur incorrect');
  H('  205 d^ebordement r^eel         207 op^eration r^eelle incorrecte');
  H('  215 d^ebordement entier ($Q+) 216 violation de protection');
  H('L''adresse donn^ee avec l''erreur se cherche avec Chercher,');
  H('~Chercher l''erreur|CMD_CHERCHERR~ (carte .MAP).');
End;

{ index : liens vers toutes les rubriques, par ordre alphabetique }
Procedure BuildHelpIndex;
Var Ord0 : Array[0..MaxTopic - 1] Of LongInt; N, K, J, T : LongInt; S : String;
Begin
  N := NTopic;
  For K := 0 To N - 1 Do Ord0[K] := K;
  For K := 1 To N - 1 Do
  Begin
    J := K;
    While (J > 0) And (UpStr(Plain(HTopTitle[Ord0[J - 1]])) > UpStr(Plain(HTopTitle[Ord0[J]]))) Do
    Begin
      T := Ord0[J]; Ord0[J] := Ord0[J - 1]; Ord0[J - 1] := T;
      Dec(J);
    End;
  End;
  HT('INDEX', 'Index');
  H('=Index (tapez le d^ebut d''un mot)');
  H('');
  For K := 0 To N - 1 Do
  Begin
    S := HTopTitle[Ord0[K]];
    { le titre est deja accentue : pas de second passage par Acc }
    TxAdd(HelpT, '  ~' + S + '|' + HTopId[Ord0[K]] + '~');
    Inc(HTopCount[NTopic - 1]);
  End;
End;

Procedure BuildHelp;
Begin
  TxInit(HelpT);
  NTopic := 0;
  BuildHelpMain;
  BuildHelpMenus;
  BuildHelpRun;
  BuildHelpOptions;
  BuildHelpKeys;
  BuildHelpLang;
  BuildHelpDirectives;
  BuildHelpUnits;
  BuildHelpErrors;
  BuildHelpIndex;
End;

{ ==================================================================== }
{ Partie 17 - Options et configuration                                 }
{ ==================================================================== }

Function Bit(B : Boolean; N : LongInt) : LongInt;
Begin
  If B Then Bit := 1 Shl N Else Bit := 0;
End;

Function HasBit(V, N : LongInt) : Boolean;
Begin
  HasBit := (V And (1 Shl N)) <> 0;
End;

Procedure OptCompilerDlg;
Var C1, C2, C3, IDef, IVer, R : LongInt;
Begin
  DlgBegin(70, 21, 'Options du compilateur', 'OPT_COMPILATEUR');
  C1 := AddCluster(ckCheck, 3, 2, 30, 'Contr^oles ^a l''ex^ecution', 0);
  AddItemTo(C1, 'Contr^ole des ~b~ornes ($R)');
  AddItemTo(C1, 'Contr^ole des ~E~/S ($I)');
  AddItemTo(C1, 'D^e~b~ordements ($Q)');
  Ctl[C1].Value := Bit(SwR, 0) Or Bit(SwI, 1) Or Bit(SwQ, 2);
  C2 := AddCluster(ckCheck, 3, 7, 30, 'Syntaxe et code', 0);
  AddItemTo(C2, '^Evaluation ~c~ompl^gte ($B)');
  AddItemTo(C2, 'Syntaxe ^e~t~endue ($X)');
  AddItemTo(C2, '~A~lignement des donn^ees ($A)');
  AddItemTo(C2, '~C~oprocesseur 8087 ($N)');
  AddItemTo(C2, 'Code ~2~86 ($G)');
  Ctl[C2].Value := Bit(SwB, 0) Or Bit(SwX, 1) Or Bit(SwA, 2) Or Bit(SwN, 3) Or Bit(SwG, 4);
  C3 := AddCluster(ckCheck, 36, 2, 31, 'Sans effet sur OS2PC', 0);
  AddItemTo(C3, 'Pile ($S)');
  AddItemTo(C3, 'Cha^ines Var strictes ($V)');
  AddItemTo(C3, 'Op^erateur @ typ^e ($T)');
  AddItemTo(C3, 'Param^etres ouverts ($P)');
  AddItemTo(C3, '^Emulation ($E)');
  AddItemTo(C3, 'Symboles locaux ($L)');
  AddItemTo(C3, 'Informations de d^ebogage ($D)');
  Ctl[C3].Value := Bit(SwS, 0) Or Bit(SwV, 1) Or Bit(SwT, 2) Or Bit(SwP, 3) Or Bit(SwE, 4) Or Bit(SwL, 5) Or Bit(SwD, 6);
  Ctl[C3].Disabled := True;
  IVer := AddCluster(ckRadio, 36, 11, 31, 'Co~m~patibilit^e (-tp)', TPVer);
  AddItemTo(IVer, 'Version 7 (d^efaut)');
  AddItemTo(IVer, 'Version 6');
  AddItemTo(IVer, 'Version 5.5');
  AddItemTo(IVer, 'Version 5');
  AddItemTo(IVer, 'Version 4');
  IDef := AddInputL(3, 14, 30, 'Symboles ~c~onditionnels (-D)', CondDefs, 120);
  Dummy := AddButton(14, 18, 12, '  ~O~K  ', cmOK, True);
  Dummy := AddButton(29, 18, 12, 'Annuler', cmCancel, False);
  Dummy := AddButton(44, 18, 12, 'Aide', cmHelpBtn, False);
  Repeat
    R := DlgExec;
    If R = cmHelpBtn Then ShowHelpTopic('OPT_COMPILATEUR');
  Until (R = cmOK) Or (R = cmCancel);
  If R = cmOK Then
  Begin
    SwR := HasBit(Ctl[C1].Value, 0); SwI := HasBit(Ctl[C1].Value, 1); SwQ := HasBit(Ctl[C1].Value, 2);
    SwB := HasBit(Ctl[C2].Value, 0); SwX := HasBit(Ctl[C2].Value, 1); SwA := HasBit(Ctl[C2].Value, 2);
    SwN := HasBit(Ctl[C2].Value, 3); SwG := HasBit(Ctl[C2].Value, 4);
    TPVer := Ctl[IVer].Value;
    CondDefs := Trim(Ctl[IDef].Text);
  End;
  DlgEnd;
End;

Procedure OptMemoryDlg;
Var I1, I2, I3, R, V1, V2, V3 : LongInt;
Begin
  DlgBegin(46, 12, 'Taille de la m^emoire', 'OPT_MEMOIRE');
  I1 := AddInput(28, 2, 14, IStr(StackSize), 10);
  Dummy := AddLabel(3, 2, 'Taille de la ~p~ile', I1);
  I2 := AddInput(28, 4, 14, IStr(HeapMin), 10);
  Dummy := AddLabel(3, 4, 'Tas ~m~inimal', I2);
  I3 := AddInput(28, 6, 14, IStr(HeapMax), 10);
  Dummy := AddLabel(3, 6, 'Tas ma~x~imal', I3);
  Dummy := AddButton(4, 9, 11, '  ~O~K  ', cmOK, True);
  Dummy := AddButton(17, 9, 11, 'Annuler', cmCancel, False);
  Dummy := AddButton(30, 9, 11, 'Aide', cmHelpBtn, False);
  Repeat
    R := DlgExec;
    If R = cmHelpBtn Then ShowHelpTopic('OPT_MEMOIRE');
    If R = cmOK Then
    Begin
      V1 := StrVal(Ctl[I1].Text, -1); V2 := StrVal(Ctl[I2].Text, -1); V3 := StrVal(Ctl[I3].Text, -1);
      If (V1 < 16384) Or (V1 > 67108864) Then
      Begin
        ErrorBox(Acc('Taille de pile : 16384 ^a 67108864 octets.'));
        R := 0;
      End
      Else If (V2 < 0) Or (V3 < V2) Then
      Begin
        ErrorBox(Acc('Tas : minimum positif et maximum sup^erieur au minimum.'));
        R := 0;
      End;
    End;
  Until (R = cmOK) Or (R = cmCancel);
  If R = cmOK Then
  Begin
    StackSize := V1; HeapMin := V2; HeapMax := V3;
  End;
  DlgEnd;
End;

Procedure OptLinkerDlg;
Var IM, IB, R : LongInt;
Begin
  DlgBegin(50, 14, '^Editeur de liens', 'OPT_LIENS');
  IM := AddCluster(ckRadio, 3, 2, 22, '~C~arte .MAP', MapKind);
  AddItemTo(IM, '~A~ucune');
  AddItemTo(IM, '~S~egments (-GS)');
  AddItemTo(IM, '~P~ublics (-GP)');
  AddItemTo(IM, '~D~^etaill^ee (-GD)');
  IB := AddCluster(ckRadio, 27, 2, 20, 'Tampon des liens', Ord(LinkDisk));
  AddItemTo(IB, '~M~^emoire');
  AddItemTo(IB, 'D~i~sque');
  Ctl[IB].Disabled := True;
  Dummy := AddStatic(27, 6, '(sans effet : OS2PC');
  Dummy := AddStatic(27, 7, ' lie en m^emoire)');
  Dummy := AddButton(5, 10, 11, '  ~O~K  ', cmOK, True);
  Dummy := AddButton(19, 10, 11, 'Annuler', cmCancel, False);
  Dummy := AddButton(33, 10, 11, 'Aide', cmHelpBtn, False);
  Repeat
    R := DlgExec;
    If R = cmHelpBtn Then ShowHelpTopic('OPT_LIENS');
  Until (R = cmOK) Or (R = cmCancel);
  If R = cmOK Then MapKind := Ctl[IM].Value;
  DlgEnd;
End;

Procedure OptDebuggerDlg;
Var IC, ID, IS, R : LongInt;
Begin
  DlgBegin(56, 15, 'D^ebogueur', 'OPT_DEBOGUEUR');
  IC := AddCluster(ckCheck, 3, 2, 50, 'Programme compil^e', Ord(OptDebugInfo));
  AddItemTo(IC, '~I~nformations de d^ebogage dans l''ex^ecutable (-V)');
  ID := AddCluster(ckRadio, 3, 5, 24, 'D^ebogage', 1 - Ord(DbgIntegrated));
  AddItemTo(ID, 'Int^egr^e');
  AddItemTo(ID, '~A~utonome (OS2DBG)');
  Ctl[ID].Value := 1;
  Ctl[ID].Disabled := True;
  IS := AddCluster(ckRadio, 29, 5, 24, 'Permutation d''^ecran', DbgSwap);
  AddItemTo(IS, 'Aucune');
  AddItemTo(IS, 'Intelligente');
  AddItemTo(IS, 'Toujours');
  Dummy := AddStatic(3, 10, 'Le pas ^a pas se fait dans OS2-Zero Debugger.');
  Dummy := AddButton(7, 12, 11, '  ~O~K  ', cmOK, True);
  Dummy := AddButton(22, 12, 11, 'Annuler', cmCancel, False);
  Dummy := AddButton(37, 12, 11, 'Aide', cmHelpBtn, False);
  Repeat
    R := DlgExec;
    If R = cmHelpBtn Then ShowHelpTopic('OPT_DEBOGUEUR');
  Until (R = cmOK) Or (R = cmCancel);
  If R = cmOK Then
  Begin
    OptDebugInfo := HasBit(Ctl[IC].Value, 0);
    DbgSwap := Ctl[IS].Value;
  End;
  DlgEnd;
End;

Procedure OptDirsDlg;
Var I1, I2, I3, I4, I5, R : LongInt;
Begin
  DlgBegin(64, 18, 'R^epertoires', 'OPT_REPERTOIRES');
  I1 := AddInputL(3, 2, 58, 'R^epertoire des ~E~XE', DirExe, 120);
  I2 := AddInputL(3, 4, 58, 'R^epertoires des ~i~nclusions (-I)', DirInc, 120);
  I3 := AddInputL(3, 6, 58, 'R^epertoires des ~u~nit^es (-U)', DirUnit, 120);
  I4 := AddInputL(3, 8, 58, 'R^epertoires des ~o~bjets (-O)', DirObj, 120);
  I5 := AddInputL(3, 10, 58, '~C~ompilateur OS2PC', CompilerPath, 120);
  Dummy := AddButton(10, 14, 12, '  ~O~K  ', cmOK, True);
  Dummy := AddButton(26, 14, 12, 'Annuler', cmCancel, False);
  Dummy := AddButton(42, 14, 12, 'Aide', cmHelpBtn, False);
  Repeat
    R := DlgExec;
    If R = cmHelpBtn Then ShowHelpTopic('OPT_REPERTOIRES');
    If (R = cmOK) And Not FileExists(Trim(Ctl[I5].Text)) Then
      If MsgBox(Acc('Compilateur introuvable : ') + Trim(Ctl[I5].Text) + Acc('. Garder ce chemin ?'), 'Confirmation', mbYesNo) <> cmYes Then R := 0;
  Until (R = cmOK) Or (R = cmCancel);
  If R = cmOK Then
  Begin
    DirExe := Trim(Ctl[I1].Text); DirInc := Trim(Ctl[I2].Text);
    DirUnit := Trim(Ctl[I3].Text); DirObj := Trim(Ctl[I4].Text);
    CompilerPath := Trim(Ctl[I5].Text);
  End;
  DlgEnd;
End;

Function KeyName(K : LongInt) : String;
Begin
  If (K >= 1) And (K <= 8) Then KeyName := 'Maj+F' + IStr(K + 2) Else KeyName := '';
End;

{ edition d'un outil ; faux si annule }
Function ToolEditDlg(Var T, P, A : String; Var K : LongInt) : Boolean;
Var I1, I2, I3, IK, R : LongInt;
Begin
  ToolEditDlg := False;
  DlgPush;
  DlgBegin(62, 18, 'Modifier l''outil', 'CMD_OUTILS');
  I1 := AddInputL(3, 2, 30, '~T~itre (avec ~ pour la lettre)', T, 30);
  I2 := AddInputL(3, 4, 56, 'C~h~emin du programme', P, 80);
  I3 := AddInputL(3, 6, 56, '~A~rguments ($EDNAME $CAP $PROMPT...)', A, 100);
  IK := AddCluster(ckRadio, 36, 1, 23, '~R~accourci', 0);
  AddItemTo(IK, 'Aucun');
  AddItemTo(IK, 'Maj+F3 ^a Maj+F10');
  If K > 0 Then Ctl[IK].Value := 1;
  Ctl[IK].Y := 2; Ctl[IK].H := 2;
  Dummy := AddStatic(3, 9, 'Raccourci : le premier libre de Maj+F3 ^a Maj+F10.');
  Dummy := AddButton(8, 14, 12, '  ~O~K  ', cmOK, True);
  Dummy := AddButton(24, 14, 12, 'Annuler', cmCancel, False);
  Dummy := AddButton(40, 14, 12, 'Aide', cmHelpBtn, False);
  Repeat
    R := DlgExec;
    If R = cmHelpBtn Then ShowHelpTopic('CMD_OUTILS');
    If (R = cmOK) And ((Trim(Ctl[I1].Text) = '') Or (Trim(Ctl[I2].Text) = '')) Then
    Begin
      ErrorBox(Acc('Le titre et le chemin sont obligatoires.'));
      R := 0;
    End;
  Until (R = cmOK) Or (R = cmCancel);
  If R = cmOK Then
  Begin
    T := Trim(Ctl[I1].Text); P := Trim(Ctl[I2].Text); A := Trim(Ctl[I3].Text);
    If Ctl[IK].Value = 0 Then K := 0 Else If K = 0 Then K := -1;
    ToolEditDlg := True;
  End;
  DlgEnd;
  DlgPop;
End;

Procedure AssignToolKeys;
Var I, J, K : LongInt; Used : Boolean;
Begin
  For I := 0 To NTool - 1 Do
    If ToolKey[I] < 0 Then
    Begin
      ToolKey[I] := 0;
      For K := 1 To 8 Do
      Begin
        Used := False;
        For J := 0 To NTool - 1 Do If ToolKey[J] = K Then Used := True;
        If Not Used Then
        Begin
          ToolKey[I] := K;
          Break;
        End;
      End;
    End;
End;

Procedure OptToolsDlg;
Var IL, IG, R, K, V : LongInt; T, P, A : String; Kk : LongInt;

  Procedure Fill;
  Var J : LongInt;
  Begin
    LClear;
    For J := 0 To NTool - 1 Do LAdd(PadR(Plain(Acc(ToolTitle[J])), 22) + PadR(KeyName(ToolKey[J]), 9) + NameOf(ToolPath[J]), 0, 0, 0);
    If NLItem = 0 Then LAdd(Acc('(aucun outil)'), 0, 0, 0);
  End;

Begin
  DlgBegin(66, 19, 'Outils', 'CMD_OUTILS');
  IL := AddList(3, 3, 46, 8, 1, False);
  Dummy := AddLabel(3, 2, '~L~iste des outils', IL);
  Dummy := AddButton(51, 3, 12, '~N~ouveau', cmNewBtn, False);
  Dummy := AddButton(51, 5, 12, '~M~odifier', cmEditBtn, False);
  Dummy := AddButton(51, 7, 12, '~S~upprimer', cmDeleteBtn, False);
  IG := AddInputL(3, 12, 46, 'Arguments par d^efaut de ~G~rep', GrepArgs, 100);
  Dummy := AddButton(10, 16, 12, '  ~O~K  ', cmOK, True);
  Dummy := AddButton(26, 16, 12, 'Annuler', cmCancel, False);
  Dummy := AddButton(42, 16, 12, 'Aide', cmHelpBtn, False);
  Fill;
  Repeat
    R := DlgExec;
    V := Ctl[IL].Value;
    Case R Of
      cmHelpBtn : ShowHelpTopic('CMD_OUTILS');
      cmNewBtn :
        If NTool >= MaxTool Then ErrorBox(Acc('8 outils au plus.'))
        Else
        Begin
          T := ''; P := 'C:\'; A := '$EDNAME'; Kk := -1;
          If ToolEditDlg(T, P, A, Kk) Then
          Begin
            ToolTitle[NTool] := T; ToolPath[NTool] := P; ToolArgs[NTool] := A; ToolKey[NTool] := Kk;
            Inc(NTool);
            AssignToolKeys;
            Fill;
          End;
        End;
      cmEditBtn :
        If V < NTool Then
        Begin
          T := ToolTitle[V]; P := ToolPath[V]; A := ToolArgs[V]; Kk := ToolKey[V];
          If ToolEditDlg(T, P, A, Kk) Then
          Begin
            ToolTitle[V] := T; ToolPath[V] := P; ToolArgs[V] := A; ToolKey[V] := Kk;
            AssignToolKeys;
            Fill;
          End;
        End;
      cmDeleteBtn :
        If V < NTool Then
        Begin
          For K := V To NTool - 2 Do
          Begin
            ToolTitle[K] := ToolTitle[K + 1]; ToolPath[K] := ToolPath[K + 1];
            ToolArgs[K] := ToolArgs[K + 1]; ToolKey[K] := ToolKey[K + 1];
          End;
          Dec(NTool);
          Fill;
        End;
    End;
  Until (R = cmOK) Or (R = cmCancel);
  GrepArgs := Trim(Ctl[IG].Text);
  DlgEnd;
End;

Procedure OptPrefsDlg;
Var IA, ID, IO, R : LongInt;
Begin
  DlgBegin(60, 15, 'Pr^ef^erences', 'OPT_ENV');
  IA := AddCluster(ckCheck, 3, 2, 30, 'Enregistrement automatique', 0);
  AddItemTo(IA, 'Fichiers de l''^e~d~iteur');
  AddItemTo(IA, '~E~nvironnement (TURBO.TP)');
  AddItemTo(IA, '~B~ureau (TURBO.DSK)');
  Ctl[IA].Value := Bit(PrefSaveEditor, 0) Or Bit(PrefSaveEnv, 1) Or Bit(PrefSaveDesk, 2);
  ID := AddCluster(ckRadio, 35, 2, 22, 'Fichier du bureau', PrefDeskFile);
  AddItemTo(ID, '~A~ucun');
  AddItemTo(ID, 'R^epertoire ~c~ourant');
  AddItemTo(ID, 'R^epertoire de ~T~URBO');
  IO := AddCluster(ckCheck, 3, 7, 30, 'D^emarrage', Ord(PrefAbout));
  AddItemTo(IO, '~M~ontrer A propos');
  Dummy := AddStatic(35, 8, '^Ecran : 80 x 25 (VIO)');
  Dummy := AddButton(9, 11, 12, '  ~O~K  ', cmOK, True);
  Dummy := AddButton(24, 11, 12, 'Annuler', cmCancel, False);
  Dummy := AddButton(39, 11, 12, 'Aide', cmHelpBtn, False);
  Repeat
    R := DlgExec;
    If R = cmHelpBtn Then ShowHelpTopic('OPT_ENV');
  Until (R = cmOK) Or (R = cmCancel);
  If R = cmOK Then
  Begin
    PrefSaveEditor := HasBit(Ctl[IA].Value, 0); PrefSaveEnv := HasBit(Ctl[IA].Value, 1);
    PrefSaveDesk := HasBit(Ctl[IA].Value, 2);
    PrefDeskFile := Ctl[ID].Value;
    PrefAbout := HasBit(Ctl[IO].Value, 0);
  End;
  DlgEnd;
End;

Procedure OptEditorDlg;
Var IC, IT, IE, R, V, D : LongInt;
Begin
  DlgBegin(64, 18, 'Options de l''^editeur', 'OPT_ENV');
  IC := AddCluster(ckCheck, 3, 2, 34, 'Options de l''^editeur', 0);
  AddItemTo(IC, 'Mode ~i~nsertion');
  AddItemTo(IC, '~I~ndentation automatique');
  AddItemTo(IC, '~T~abulations ^a l''enregistrement');
  AddItemTo(IC, 'Remplissage ~o~ptimal');
  AddItemTo(IC, 'Retour arri^gre ~d~^esindente');
  AddItemTo(IC, '~B~locs persistants');
  AddItemTo(IC, '~G~rouper les annulations');
  AddItemTo(IC, 'Copie de ~s~^uret^e (.BAK)');
  AddItemTo(IC, '~C~oloration syntaxique');
  Ctl[IC].Value := Bit(OptInsert, 0) Or Bit(OptAutoIndent, 1) Or Bit(OptUseTabs, 2) Or Bit(OptOptimalFill, 3) Or
                   Bit(OptBackUnindent, 4) Or Bit(OptPersistent, 5) Or Bit(OptGroupUndo, 6) Or Bit(OptBackup, 7) Or
                   Bit(OptSyntax, 8);
  IT := AddInput(54, 3, 6, IStr(OptTabSize), 2);
  Dummy := AddLabel(40, 3, '~L~argeur tab.', IT);
  IE := AddInputL(3, 12, 56, '~F~ichiers color^es', OptHiExt, 80);
  Dummy := AddButton(10, 15, 12, '  ~O~K  ', cmOK, True);
  Dummy := AddButton(26, 15, 12, 'Annuler', cmCancel, False);
  Dummy := AddButton(42, 15, 12, 'Aide', cmHelpBtn, False);
  Repeat
    R := DlgExec;
    If R = cmHelpBtn Then ShowHelpTopic('OPT_ENV');
    If R = cmOK Then
    Begin
      V := StrVal(Ctl[IT].Text, 0);
      If (V < 1) Or (V > 16) Then
      Begin
        ErrorBox(Acc('Largeur des tabulations : 1 ^a 16.'));
        R := 0;
      End;
    End;
  Until (R = cmOK) Or (R = cmCancel);
  If R = cmOK Then
  Begin
    V := Ctl[IC].Value;
    OptInsert := HasBit(V, 0); OptAutoIndent := HasBit(V, 1); OptUseTabs := HasBit(V, 2);
    OptOptimalFill := HasBit(V, 3); OptBackUnindent := HasBit(V, 4); OptPersistent := HasBit(V, 5);
    OptGroupUndo := HasBit(V, 6); OptBackup := HasBit(V, 7); OptSyntax := HasBit(V, 8);
    OptTabSize := StrVal(Ctl[IT].Text, 8);
    OptHiExt := Trim(Ctl[IE].Text);
    For D := 0 To MaxDoc - 1 Do StValid[D] := 0;
  End;
  DlgEnd;
End;

Procedure OptMouseDlg;
Var IA, ISp, IR, R : LongInt;
Begin
  DlgBegin(58, 16, 'Options de la souris', 'SOURIS');
  IA := AddCluster(ckRadio, 3, 2, 26, 'Ctrl+bouton ~d~roit', MouseCtrlRight);
  AddItemTo(IA, 'Rien');
  AddItemTo(IA, 'Rubrique d''aide');
  AddItemTo(IA, 'Aller au curseur');
  AddItemTo(IA, 'Point d''arr^xt');
  AddItemTo(IA, '^Evaluer');
  AddItemTo(IA, 'Ajouter un espion');
  If DblSpeed <= 300 Then ISp := 0 Else If DblSpeed <= 500 Then ISp := 1 Else ISp := 2;
  ISp := AddCluster(ckRadio, 31, 2, 24, 'Double clic', ISp);
  AddItemTo(ISp, '~R~apide');
  AddItemTo(ISp, '~M~oyen');
  AddItemTo(ISp, '~L~ent');
  IR := AddCluster(ckCheck, 31, 7, 24, '', Ord(MouseReverse));
  AddItemTo(IR, '~B~outons invers^es');
  Dummy := AddButton(8, 12, 12, '  ~O~K  ', cmOK, True);
  Dummy := AddButton(23, 12, 12, 'Annuler', cmCancel, False);
  Dummy := AddButton(38, 12, 12, 'Aide', cmHelpBtn, False);
  Repeat
    R := DlgExec;
    If R = cmHelpBtn Then ShowHelpTopic('SOURIS');
  Until (R = cmOK) Or (R = cmCancel);
  If R = cmOK Then
  Begin
    MouseCtrlRight := Ctl[IA].Value;
    Case Ctl[ISp].Value Of
      0 : DblSpeed := 300;
      1 : DblSpeed := 500;
    Else
      DblSpeed := 800;
    End;
    MouseReverse := HasBit(Ctl[IR].Value, 0);
  End;
  DlgEnd;
End;

Procedure OptStartupDlg;
Var IC, R : LongInt;
Begin
  DlgBegin(62, 15, 'Options de d^emarrage', 'OPT_ENV');
  IC := AddCluster(ckCheck, 3, 2, 54, 'Au d^emarrage', 0);
  AddItemTo(IC, '~R~estaurer le bureau (TURBO.DSK)');
  AddItemTo(IC, '~M~ontrer la bo^ite A propos');
  Ctl[IC].Value := Bit(PrefSaveDesk, 0) Or Bit(PrefAbout, 1);
  Dummy := AddStatic(3, 6, 'Ligne de commande :');
  Dummy := AddStatic(3, 7, '  TURBO [fichier...]   ouvre les fichiers');
  Dummy := AddStatic(3, 8, '  TURBO /TEST          essais (sortie sur COM1)');
  Dummy := AddStatic(3, 9, 'Configuration : TURBO.TP (r^epertoire courant, puis TURBO)');
  Dummy := AddButton(10, 11, 12, '  ~O~K  ', cmOK, True);
  Dummy := AddButton(26, 11, 12, 'Annuler', cmCancel, False);
  Dummy := AddButton(42, 11, 12, 'Aide', cmHelpBtn, False);
  Repeat
    R := DlgExec;
    If R = cmHelpBtn Then ShowHelpTopic('OPT_ENV');
  Until (R = cmOK) Or (R = cmCancel);
  If R = cmOK Then
  Begin
    PrefSaveDesk := HasBit(Ctl[IC].Value, 0);
    PrefAbout := HasBit(Ctl[IC].Value, 1);
  End;
  DlgEnd;
End;

{ ---- couleurs ---- }

Const
  NColGroup = 8;
  ColGroupName : Array[0..NColGroup - 1] Of String[16] = (
    'Bureau', 'Menus', 'Bo^ites', '^Editeur', 'Syntaxe', 'Messages', 'Aide', 'Ligne d''^etat');
  ColGroupFirst : Array[0..NColGroup] Of Byte = (0, 1, 7, 26, 34, 42, 47, 52, 56);
  ColName : Array[0..NCol - 1] Of String[22] = (
    'Fond',
    'Normal', 'Lettre', 'Choisi', 'Lettre choisie', 'Gris^e', 'Gris^e choisi',
    'Fond', 'Cadre', '^Etiquette', 'Lettre ^etiquette', 'Bouton', 'Bouton d^efaut',
    'Bouton actif', 'Lettre bouton', 'Ombre bouton', 'Saisie', 'Saisie choisie',
    'Cases', 'Case active', 'Lettre case', 'Liste', 'Liste active', 'Liste choisie',
    'Information', 'Gris^e',
    'Cadre', 'Cadre actif', 'Cases du cadre', 'Ascenseur', 'Texte', 'Bloc',
    'Ligne d''erreur', 'Point d''arr^xt',
    'Commentaire', 'Mot r^eserv^e', 'Identificateur', 'Symbole', 'Cha^ine',
    'Nombre', 'Assembleur', 'Directive',
    'Cadre', 'Cadre actif', 'Texte', 'Choisi', 'Ascenseur',
    'Cadre', 'Texte', 'Lien', 'Lien choisi', 'Titre',
    'Normal', 'Touche', 'Erreur', 'Sortie');

Procedure OptColorsDlg;
Var IG, II, IFg, IBg, R, G, It, K, S : LongInt; Save : Array[0..NCol - 1] Of Byte;

  Procedure FillItems;
  Var J : LongInt;
  Begin
    LClear;
    For J := ColGroupFirst[G] To ColGroupFirst[G + 1] - 1 Do LAdd(Acc(ColName[J]), 0, 0, 0);
  End;

  Procedure SyncColors;
  Begin
    It := ColGroupFirst[G] + Ctl[II].Value;
    If It >= ColGroupFirst[G + 1] Then It := ColGroupFirst[G + 1] - 1;
    Ctl[IFg].Value := Pal[It] And 15;
    Ctl[IBg].Value := (Pal[It] Shr 4) And 7;
  End;

Begin
  For K := 0 To NCol - 1 Do Save[K] := Pal[K];
  DlgBegin(64, 18, 'Couleurs', 'OPT_ENV');
  { la liste des groupes partage LItems avec celle des elements : les
    groupes sont dessines comme boutons radio }
  IG := AddCluster(ckRadio, 2, 1, 18, '~G~roupe', 0);
  For K := 0 To NColGroup - 1 Do AddItemTo(IG, ColGroupName[K]);
  II := AddList(22, 2, 20, 10, 1, True);
  Dummy := AddLabel(22, 1, '^E~l~^ement', II);
  IFg := AddColor(45, 2, False, 0);
  Dummy := AddLabel(45, 1, '~T~exte', IFg);
  IBg := AddColor(45, 8, True, 0);
  Dummy := AddLabel(45, 7, '~F~ond', IBg);
  S := AddCtl(ckStatic, 45, 11, 16, 1, '  Texte exemple ');
  Dummy := AddButton(4, 14, 12, '  ~O~K  ', cmOK, True);
  Dummy := AddButton(18, 14, 12, 'Annuler', cmCancel, False);
  Dummy := AddButton(32, 14, 12, '~D~^efaut', cmClearBtn, False);
  Dummy := AddButton(46, 14, 12, 'Aide', cmHelpBtn, False);
  G := 0;
  FillItems;
  SyncColors;
  Repeat
    { exemple : la couleur choisie }
    R := DlgExec;
    If Ctl[IG].Value <> G Then
    Begin
      G := Ctl[IG].Value;
      Ctl[II].Value := 0; Ctl[II].Top := 0;
      FillItems;
      SyncColors;
    End;
    Case R Of
      cmListSel, cmListEnter : SyncColors;
      cmColorChg :
        Begin
          It := ColGroupFirst[G] + Ctl[II].Value;
          Pal[It] := (Ctl[IBg].Value Shl 4) Or Ctl[IFg].Value;
        End;
      cmClearBtn :
        Begin
          For K := 0 To NCol - 1 Do Pal[K] := DefPal[K];
          SyncColors;
        End;
      cmHelpBtn : ShowHelpTopic('OPT_ENV');
    End;
    { la boite est redessinee avec les nouvelles couleurs (fond de l'ecran
      sauve : le bureau change au retour) }
  Until (R = cmOK) Or (R = cmCancel);
  If R = cmCancel Then For K := 0 To NCol - 1 Do Pal[K] := Save[K];
  If S = 0 Then ;
  DlgEnd;
  For K := 0 To MaxDoc - 1 Do StValid[K] := 0;
End;

{ ---- fichier de configuration TURBO.TP ---- }

Function BStr(B : Boolean) : String;
Begin
  If B Then BStr := '1' Else BStr := '0';
End;

Function SaveConfig(N : String) : Boolean;
Var F : Text; K : LongInt; S : String;
Begin
  SaveConfig := False;
  Assign(F, N);
  {$I-} Rewrite(F); {$I+}
  If IOResult <> 0 Then
  Begin
    ErrorBox(Acc('Impossible d''^ecrire ') + N);
    Exit;
  End;
  WriteLn(F, '; Zero Turbo Pascal ' + Version + ' - configuration');
  WriteLn(F, 'SwR=', BStr(SwR)); WriteLn(F, 'SwI=', BStr(SwI)); WriteLn(F, 'SwQ=', BStr(SwQ));
  WriteLn(F, 'SwB=', BStr(SwB)); WriteLn(F, 'SwX=', BStr(SwX)); WriteLn(F, 'SwA=', BStr(SwA));
  WriteLn(F, 'SwN=', BStr(SwN)); WriteLn(F, 'SwG=', BStr(SwG)); WriteLn(F, 'SwS=', BStr(SwS));
  WriteLn(F, 'SwV=', BStr(SwV)); WriteLn(F, 'SwT=', BStr(SwT)); WriteLn(F, 'SwP=', BStr(SwP));
  WriteLn(F, 'SwE=', BStr(SwE)); WriteLn(F, 'SwL=', BStr(SwL)); WriteLn(F, 'SwD=', BStr(SwD));
  WriteLn(F, 'TPVer=', TPVer);
  WriteLn(F, 'Target=', TargetKind);
  WriteLn(F, 'Defines=', CondDefs);
  WriteLn(F, 'DebugInfo=', BStr(OptDebugInfo));
  WriteLn(F, 'Stack=', StackSize); WriteLn(F, 'HeapMin=', HeapMin); WriteLn(F, 'HeapMax=', HeapMax);
  WriteLn(F, 'Map=', MapKind);
  WriteLn(F, 'DbgSwap=', DbgSwap);
  WriteLn(F, 'DestMemory=', BStr(DestMemory));
  WriteLn(F, 'DirExe=', DirExe); WriteLn(F, 'DirInc=', DirInc); WriteLn(F, 'DirUnit=', DirUnit);
  WriteLn(F, 'DirObj=', DirObj); WriteLn(F, 'Compiler=', CompilerPath);
  WriteLn(F, 'Params=', RunParams);
  WriteLn(F, 'Primary=', PrimaryFile);
  WriteLn(F, 'GrepArgs=', GrepArgs);
  For K := 0 To NTool - 1 Do
    WriteLn(F, 'Tool=', ToolTitle[K], '|', ToolPath[K], '|', ToolArgs[K], '|', ToolKey[K]);
  WriteLn(F, 'SaveEditor=', BStr(PrefSaveEditor)); WriteLn(F, 'SaveEnv=', BStr(PrefSaveEnv));
  WriteLn(F, 'SaveDesk=', BStr(PrefSaveDesk)); WriteLn(F, 'DeskFile=', PrefDeskFile);
  WriteLn(F, 'About=', BStr(PrefAbout));
  WriteLn(F, 'Insert=', BStr(OptInsert)); WriteLn(F, 'AutoIndent=', BStr(OptAutoIndent));
  WriteLn(F, 'UseTabs=', BStr(OptUseTabs)); WriteLn(F, 'OptimalFill=', BStr(OptOptimalFill));
  WriteLn(F, 'BackUnindent=', BStr(OptBackUnindent)); WriteLn(F, 'Persistent=', BStr(OptPersistent));
  WriteLn(F, 'GroupUndo=', BStr(OptGroupUndo)); WriteLn(F, 'Backup=', BStr(OptBackup));
  WriteLn(F, 'Syntax=', BStr(OptSyntax)); WriteLn(F, 'TabSize=', OptTabSize);
  WriteLn(F, 'HiExt=', OptHiExt);
  WriteLn(F, 'CtrlRight=', MouseCtrlRight); WriteLn(F, 'DblSpeed=', DblSpeed);
  WriteLn(F, 'MouseReverse=', BStr(MouseReverse));
  WriteLn(F, 'PrnDest=', PrnDest); WriteLn(F, 'PrnFile=', PrnFile);
  S := '';
  For K := 0 To NCol - 1 Do S := S + HexStr(Pal[K], 2) + ' ';
  WriteLn(F, 'Colors=', S);
  For K := 0 To NRecent - 1 Do WriteLn(F, 'Recent=', Recent[K], '|', RecentL[K]);
  For K := 0 To NFindHist - 1 Do WriteLn(F, 'Find=', FindHist[K]);
  {$I-} Close(F); {$I+}
  SaveConfig := IOResult = 0;
End;

Function LoadConfig(N : String) : Boolean;
Var F : Text; S, Key, V, P : String; K, I : LongInt;

  Function B : Boolean;
  Begin
    B := V = '1';
  End;

  Function NextPart : String;
  Var Q : LongInt;
  Begin
    Q := Pos('|', V);
    If Q = 0 Then
    Begin
      NextPart := V; V := '';
    End
    Else
    Begin
      NextPart := Copy(V, 1, Q - 1);
      Delete(V, 1, Q);
    End;
  End;

Begin
  LoadConfig := False;
  Assign(F, N);
  {$I-} Reset(F); {$I+}
  If IOResult <> 0 Then Exit;
  NTool := 0; NRecent := 0; NFindHist := 0;
  While Not EOF(F) Do
  Begin
    ReadLn(F, S);
    If (S = '') Or (S[1] = ';') Then Continue;
    K := Pos('=', S);
    If K = 0 Then Continue;
    Key := UpStr(Copy(S, 1, K - 1));
    V := Copy(S, K + 1, 255);
    If Key = 'SWR' Then SwR := B Else If Key = 'SWI' Then SwI := B Else If Key = 'SWQ' Then SwQ := B
    Else If Key = 'SWB' Then SwB := B Else If Key = 'SWX' Then SwX := B Else If Key = 'SWA' Then SwA := B
    Else If Key = 'SWN' Then SwN := B Else If Key = 'SWG' Then SwG := B Else If Key = 'SWS' Then SwS := B
    Else If Key = 'SWV' Then SwV := B Else If Key = 'SWT' Then SwT := B Else If Key = 'SWP' Then SwP := B
    Else If Key = 'SWE' Then SwE := B Else If Key = 'SWL' Then SwL := B Else If Key = 'SWD' Then SwD := B
    Else If Key = 'TPVER' Then TPVer := StrVal(V, 0) Mod 5
    Else If Key = 'TARGET' Then TargetKind := StrVal(V, 0) Mod 8
    Else If Key = 'DEFINES' Then CondDefs := V
    Else If Key = 'DEBUGINFO' Then OptDebugInfo := B
    Else If Key = 'STACK' Then StackSize := StrVal(V, StackSize)
    Else If Key = 'HEAPMIN' Then HeapMin := StrVal(V, HeapMin)
    Else If Key = 'HEAPMAX' Then HeapMax := StrVal(V, HeapMax)
    Else If Key = 'MAP' Then MapKind := StrVal(V, 0) Mod 4
    Else If Key = 'DBGSWAP' Then DbgSwap := StrVal(V, 1) Mod 3
    Else If Key = 'DESTMEMORY' Then DestMemory := B
    Else If Key = 'DIREXE' Then DirExe := V Else If Key = 'DIRINC' Then DirInc := V
    Else If Key = 'DIRUNIT' Then DirUnit := V Else If Key = 'DIROBJ' Then DirObj := V
    Else If Key = 'COMPILER' Then Begin If V <> '' Then CompilerPath := V; End
    Else If Key = 'PARAMS' Then RunParams := V
    Else If Key = 'PRIMARY' Then PrimaryFile := V
    Else If Key = 'GREPARGS' Then GrepArgs := V
    Else If Key = 'TOOL' Then
    Begin
      If NTool < MaxTool Then
      Begin
        ToolTitle[NTool] := NextPart; ToolPath[NTool] := NextPart; ToolArgs[NTool] := NextPart;
        ToolKey[NTool] := StrVal(NextPart, 0);
        Inc(NTool);
      End;
    End
    Else If Key = 'SAVEEDITOR' Then PrefSaveEditor := B Else If Key = 'SAVEENV' Then PrefSaveEnv := B
    Else If Key = 'SAVEDESK' Then PrefSaveDesk := B Else If Key = 'DESKFILE' Then PrefDeskFile := StrVal(V, 1) Mod 3
    Else If Key = 'ABOUT' Then PrefAbout := B
    Else If Key = 'INSERT' Then OptInsert := B Else If Key = 'AUTOINDENT' Then OptAutoIndent := B
    Else If Key = 'USETABS' Then OptUseTabs := B Else If Key = 'OPTIMALFILL' Then OptOptimalFill := B
    Else If Key = 'BACKUNINDENT' Then OptBackUnindent := B Else If Key = 'PERSISTENT' Then OptPersistent := B
    Else If Key = 'GROUPUNDO' Then OptGroupUndo := B Else If Key = 'BACKUP' Then OptBackup := B
    Else If Key = 'SYNTAX' Then OptSyntax := B
    Else If Key = 'TABSIZE' Then Begin OptTabSize := StrVal(V, 8); If (OptTabSize < 1) Or (OptTabSize > 16) Then OptTabSize := 8; End
    Else If Key = 'HIEXT' Then OptHiExt := V
    Else If Key = 'CTRLRIGHT' Then MouseCtrlRight := StrVal(V, 1) Mod 6
    Else If Key = 'DBLSPEED' Then DblSpeed := StrVal(V, 500)
    Else If Key = 'MOUSEREVERSE' Then MouseReverse := B
    Else If Key = 'PRNDEST' Then PrnDest := StrVal(V, 0) Mod 2
    Else If Key = 'PRNFILE' Then PrnFile := V
    Else If Key = 'COLORS' Then
    Begin
      V := Trim(V) + ' ';
      For I := 0 To NCol - 1 Do
      Begin
        P := Copy(V, 1, Pos(' ', V) - 1);
        Delete(V, 1, Pos(' ', V));
        If P <> '' Then Pal[I] := StrVal('$' + P, Pal[I]) And 255;
      End;
    End
    Else If Key = 'RECENT' Then
    Begin
      If NRecent < MaxRecent Then
      Begin
        Recent[NRecent] := NextPart; RecentL[NRecent] := StrVal(NextPart, 0);
        Inc(NRecent);
      End;
    End
    Else If Key = 'FIND' Then AddHist(V);
  End;
  Close(F);
  AssignToolKeys;
  LoadConfig := True;
End;

{ ---- bureau TURBO.DSK ---- }

Function DeskName : String;
Begin
  If PrefDeskFile = 2 Then DeskName := ExeDir + 'TURBO.DSK' Else DeskName := AddSlash(CurDir) + 'TURBO.DSK';
End;

Procedure SaveDesktop;
Var F : Text; K, W, D : LongInt;
Begin
  If PrefDeskFile = 0 Then Exit;
  Assign(F, DeskName);
  {$I-} Rewrite(F); {$I+}
  If IOResult <> 0 Then Exit;
  WriteLn(F, '; Zero Turbo Pascal - bureau');
  For K := 0 To NZ - 1 Do
  Begin
    W := ZOrd[K];
    If (Wins[W].Kind = wkEdit) And (Wins[W].Doc > 0) And (Docs[Wins[W].Doc].FileName <> '') Then
    Begin
      D := Wins[W].Doc;
      WriteLn(F, 'Win=', Docs[D].FileName, '|', Docs[D].CL, '|', Docs[D].CC, '|', Wins[W].X1, '|', Wins[W].Y1, '|',
              Wins[W].X2, '|', Wins[W].Y2, '|', Ord(Wins[W].Zoomed));
    End;
  End;
  For K := 0 To NBrk - 1 Do WriteLn(F, 'Brk=', BrkFile[K], '|', BrkLine[K], '|', BrkPass[K], '|', BrkCond[K]);
  For K := 0 To NWatch - 1 Do WriteLn(F, 'Watch=', WatchExpr[K]);
  {$I-} Close(F); {$I+}
  If IOResult <> 0 Then ;
End;

Procedure LoadDesktop;
Var F : Text; S, Key, V, N : String; K, D, W, L, C : LongInt; Wd : Array[0..4] Of LongInt; Zm : Boolean;

  Function NextPart : String;
  Var Q : LongInt;
  Begin
    Q := Pos('|', V);
    If Q = 0 Then
    Begin
      NextPart := V; V := '';
    End
    Else
    Begin
      NextPart := Copy(V, 1, Q - 1);
      Delete(V, 1, Q);
    End;
  End;

Begin
  If PrefDeskFile = 0 Then Exit;
  Assign(F, DeskName);
  {$I-} Reset(F); {$I+}
  If IOResult <> 0 Then Exit;
  While Not EOF(F) Do
  Begin
    ReadLn(F, S);
    K := Pos('=', S);
    If (K = 0) Or (S[1] = ';') Then Continue;
    Key := UpStr(Copy(S, 1, K - 1));
    V := Copy(S, K + 1, 255);
    If Key = 'WIN' Then
    Begin
      N := NextPart;
      L := StrVal(NextPart, 0); C := StrVal(NextPart, 0);
      For K := 0 To 3 Do Wd[K] := StrVal(NextPart, -1);
      Zm := NextPart = '1';
      If FileExists(N) Then
      Begin
        D := OpenFile(N, 0);
        If D > 0 Then
        Begin
          W := WinOfDoc(D);
          Docs[D].CL := MinI(L, DN(D) - 1); Docs[D].CC := C;
          If (W >= 0) And (Wd[0] >= 0) And (Wd[2] > Wd[0] + 10) And (Wd[3] > Wd[1] + 3) And (Wd[2] < ScrW) And
             (Wd[3] <= DeskBot) And (Wd[1] >= DeskTop) Then
          Begin
            Wins[W].X1 := Wd[0]; Wins[W].Y1 := Wd[1]; Wins[W].X2 := Wd[2]; Wins[W].Y2 := Wd[3];
            If Zm Then ZoomWin(W);
          End;
          If W >= 0 Then CenterCursor(W);
        End;
      End;
    End
    Else If Key = 'BRK' Then
    Begin
      If NBrk < MaxBrk Then
      Begin
        BrkFile[NBrk] := NextPart; BrkLine[NBrk] := StrVal(NextPart, 1);
        BrkPass[NBrk] := StrVal(NextPart, 0); BrkCond[NBrk] := NextPart;
        Inc(NBrk);
      End;
    End
    Else If Key = 'WATCH' Then
    Begin
      If NWatch < MaxWatch Then
      Begin
        WatchExpr[NWatch] := V;
        Inc(NWatch);
      End;
    End;
  End;
  Close(F);
End;

Procedure CfgOpenDlg;
Var N : String;
Begin
  N := '*.TP';
  If FileDialog('Ouvrir la configuration', N, 0, 'OPT_CONFIG') = cmCancel Then Exit;
  If LoadConfig(N) Then
  Begin
    CfgFile := FullPath(N);
    StatusInfo := Acc('Configuration lue : ') + CfgFile;
    Invalidate;
  End
  Else ErrorBox(Acc('Impossible de lire ') + N);
End;

Procedure CfgSaveAsDlg;
Var N : String;
Begin
  N := CfgFile;
  If N = '' Then N := 'TURBO.TP';
  If FileDialog('Enregistrer la configuration sous', N, 1, 'OPT_CONFIG') <> cmOK Then Exit;
  If ExtOf(N) = '.PAS' Then N := ChangeExt(N, '.TP');
  If SaveConfig(N) Then
  Begin
    CfgFile := FullPath(N);
    StatusInfo := Acc('Configuration enregistr^ee : ') + CfgFile;
  End;
End;

{ ==================================================================== }
{ Partie 18 - Commandes des menus, dessin, evenements                  }
{ ==================================================================== }

Const
  MaxSItem = 12;

Var
  SItemX1, SItemX2, SItemKey : Array[0..MaxSItem - 1] Of LongInt;
  NSItem : LongInt;

Function ShortPath(S : String; N : LongInt) : String;
Begin
  If Length(S) > N Then S := Copy(S, 1, 3) + '..' + Copy(S, Length(S) - N + 6, 255);
  ShortPath := S;
End;

Function MenuItemText(I : LongInt) : String;
Var C, K : LongInt;
Begin
  C := MICmd[I];
  MenuItemText := MIText[I];
  If C = -1 Then
  Begin
    If NRecent = 0 Then MenuItemText := '';
  End
  Else If (C >= cmRecent) And (C < cmRecent + MaxRecent) Then
  Begin
    K := C - cmRecent;
    If K < NRecent Then MenuItemText := '~' + IStr(K + 1) + '~ ' + ShortPath(Recent[K], 36)
    Else MenuItemText := '';
  End
  Else If (C >= cmTool) And (C < cmTool + MaxTool) Then
  Begin
    K := C - cmTool;
    If K < NTool Then
    Begin
      MenuItemText := Acc(ToolTitle[K]);
      MIKey[I] := KeyName(ToolKey[K]);
    End
    Else MenuItemText := '';
  End
  Else If C = cmDest Then
  Begin
    If DestMemory Then MenuItemText := Acc('~D~estination M^emoire') Else MenuItemText := '~D~estination Disque';
  End;
End;

Function AnyModified : Boolean;
Var D : LongInt;
Begin
  AnyModified := False;
  For D := 1 To MaxDoc - 1 Do
    If Docs[D].Used And Docs[D].Modified Then AnyModified := True;
End;

Function CmdEnabled(Cmd : LongInt) : Boolean;
Var D : LongInt;
Begin
  D := ActiveDoc;
  Case Cmd Of
    cmSave, cmSaveAs, cmPrint, cmToggleBreak, cmInsertOptions, cmPaste :
      Begin
        CmdEnabled := D > 0;
        If (Cmd = cmPaste) And (D > 0) Then CmdEnabled := (DN(0) > 1) Or (DLen(0, 0) > 0);
        If (Cmd = cmPrint) And (D = 0) Then CmdEnabled := True;
      End;
    cmSaveAll : CmdEnabled := AnyModified;
    cmUndo : CmdEnabled := (D >= 0) And (Docs[D].UPos > 0);
    cmRedo : CmdEnabled := (D >= 0) And (Docs[D].UPos < Docs[D].UN);
    cmCut, cmClear : CmdEnabled := (D >= 0) And HasBlock(D);
    cmCopy : CmdEnabled := (D > 0) And HasBlock(D);
    cmFind, cmReplace, cmGotoLine : CmdEnabled := D >= 0;
    cmSearchAgain : CmdEnabled := (D >= 0) And (LastSearch > 0);
    cmLastError : CmdEnabled := LastErrText <> '';
    cmFindProc, cmCompile : CmdEnabled := TopEditWin >= 0;
    cmMake, cmBuild, cmRun, cmStepOver, cmTrace, cmGotoCursor :
      CmdEnabled := (PrimaryFile <> '') Or (TopEditWin >= 0);
    cmReset : CmdEnabled := ProgramAlive;
    cmClearPrimary : CmdEnabled := PrimaryFile <> '';
    cmNextMsg, cmPrevMsg : CmdEnabled := MsgN > 1;
    cmTile, cmCascade, cmCloseAll, cmNext, cmPrev : CmdEnabled := NZ > 0;
    cmClose, cmZoom, cmSizeMove : CmdEnabled := ActiveWin >= 0;
    cmHelpPrev : CmdEnabled := HelpHistN > 0;
    cmCopyExample : CmdEnabled := (HelpWin >= 0) And (HelpTopic >= 0);
    cmTopicAt, cmBrowseSym : CmdEnabled := D > 0;
  Else
    CmdEnabled := True;
  End;
End;

{ ---- dessin ---- }

Procedure AddSItem(Var X : LongInt; T : String; Key : LongInt);
Var A : LongInt;
Begin
  If NSItem >= MaxSItem Then Exit;
  If X + CLen(T) + 1 >= ScrW Then Exit;
  SItemX1[NSItem] := X; SItemX2[NSItem] := X + CLen(T) - 1; SItemKey[NSItem] := Key;
  A := Pal[clStatus];
  PutSH(X, ScrH - 1, T, A, Pal[clStatusHot]);
  X := X + CLen(T) + 2;
  Inc(NSItem);
End;

Procedure DrawStatus;
Var X, W, K : LongInt; T : String;
Begin
  NSItem := 0;
  FillR(0, ScrH - 1, ScrW - 1, ScrH - 1, ' ', Pal[clStatus]);
  If StatusErr <> '' Then
  Begin
    FillR(0, ScrH - 1, ScrW - 1, ScrH - 1, ' ', Pal[clStatusErr]);
    PutS(1, ScrH - 1, Copy(StatusErr, 1, ScrW - 2), Pal[clStatusErr]);
    Exit;
  End;
  If MenuHint <> '' Then
  Begin
    X := 1;
    AddSItem(X, '~F1~ Aide', kbF1);
    PutC(X - 1, ScrH - 1, #179, Pal[clStatus]);
    PutS(X + 1, ScrH - 1, Copy(MenuHint, 1, ScrW - X - 2), Pal[clStatus]);
    Exit;
  End;
  If StatusInfo <> '' Then
  Begin
    PutS(1, ScrH - 1, Copy(StatusInfo, 1, ScrW - 2), Pal[clStatus]);
    Exit;
  End;
  X := 1;
  If PrefixKey <> #0 Then
  Begin
    PutS(1, ScrH - 1, '^' + PrefixKey, Pal[clStatusHot]);
    Case PrefixKey Of
      'K' : T := Acc('  B d^ebut  K fin  C copier  V d^eplacer  Y supprimer  H cacher  R lire  W ^ecrire  0-9 marque');
      'Q' : T := Acc('  F chercher  A remplacer  R d^ebut  C fin  L r^etablir  Y fin de ligne  [ ] paire');
      'O' : T := Acc('  I indentation  T tabulations  F remplissage  U d^esindente  O directives');
    Else
      T := '';
    End;
    PutS(3, ScrH - 1, Copy(T, 1, ScrW - 4), Pal[clStatus]);
    Exit;
  End;
  W := ActiveWin;
  K := 0;
  If W >= 0 Then K := Wins[W].Kind;
  Case K Of
    wkHelp :
      Begin
        AddSItem(X, '~F1~ Aide sur l''aide', kbF1);
        AddSItem(X, '~Alt+F1~ Pr' + #130 + 'c' + #130 + 'dente', kbAlF1);
        AddSItem(X, '~Maj+F1~ Index', kbShF1);
        AddSItem(X, '~Tab~ Lien', kbTab);
        AddSItem(X, '~'#144'chap~ Fermer', kbEsc);
      End;
    wkMsg :
      Begin
        AddSItem(X, '~F1~ Aide', kbF1);
        AddSItem(X, '~Entr' + #130 + 'e~ Aller ' + #133 + ' la ligne', kbEnter);
        AddSItem(X, '~F6~ Suivante', kbF6);
        AddSItem(X, '~F10~ Menu', kbF10);
      End;
    wkWatch :
      Begin
        AddSItem(X, '~F1~ Aide', kbF1);
        AddSItem(X, '~Inser~ Ajouter', kbIns);
        AddSItem(X, '~Suppr~ Retirer', kbDel);
        AddSItem(X, '~Entr' + #130 + 'e~ Modifier', kbEnter);
        AddSItem(X, '~F10~ Menu', kbF10);
      End;
  Else
    Begin
      AddSItem(X, '~F1~ Aide', kbF1);
      AddSItem(X, '~F2~ Enregistrer', kbF2);
      AddSItem(X, '~F3~ Ouvrir', kbF3);
      AddSItem(X, '~Alt+F9~ Compiler', kbAlF9);
      AddSItem(X, '~F9~ Make', kbF9);
      { fenetre OS/2 : depuis la demande 148, PMVIOP passe F10 au
        programme (le menu de la fenetre est sous Alt+Espace) }
      AddSItem(X, '~F10~ Menu', kbF10);
    End;
  End;
End;

Procedure DrawMsgWin(W : LongInt; Act : Boolean);
Var X1, Y1, X2, Y2, R, K, I, A : LongInt;
Begin
  X1 := Wins[W].X1; Y1 := Wins[W].Y1; X2 := Wins[W].X2; Y2 := Wins[W].Y2;
  FillR(X1, Y1, X2, Y2, ' ', Pal[clMsgText]);
  WinFrame(W, Act, Pal[clMsgFrame], Pal[clMsgFrameAct], (Pal[clMsgFrame] And $F0) Or $0A, 'Messages');
  R := Y2 - Y1 - 1;
  If Wins[W].Sel >= MsgN Then Wins[W].Sel := MsgN - 1;
  If Wins[W].Sel < 0 Then Wins[W].Sel := 0;
  If Wins[W].Sel < Wins[W].TopL Then Wins[W].TopL := Wins[W].Sel;
  If Wins[W].Sel >= Wins[W].TopL + R Then Wins[W].TopL := Wins[W].Sel - R + 1;
  For K := 0 To R - 1 Do
  Begin
    I := Wins[W].TopL + K;
    If I >= MsgN Then Break;
    A := Pal[clMsgText];
    If (I = Wins[W].Sel) And Act Then
    Begin
      A := Pal[clMsgSel];
      FillR(X1 + 1, Y1 + 1 + K, X2 - 1, Y1 + 1 + K, ' ', A);
    End;
    PutS(X1 + 2, Y1 + 1 + K, Copy(MsgText[I], 1 + Wins[W].LeftC, X2 - X1 - 3), A);
  End;
  If Act Then VScroll(X2, Y1 + 1, Y2 - 1, Wins[W].Sel, MaxI(1, MsgN), Pal[clMsgScroll]);
End;

Var
  TL : Array[0..39] Of String;

Procedure DrawTextWin(W : LongInt; Act : Boolean; Title : String; N : LongInt);
Var X1, Y1, X2, Y2, K, A : LongInt;
Begin
  X1 := Wins[W].X1; Y1 := Wins[W].Y1; X2 := Wins[W].X2; Y2 := Wins[W].Y2;
  FillR(X1, Y1, X2, Y2, ' ', Pal[clMsgText]);
  WinFrame(W, Act, Pal[clMsgFrame], Pal[clMsgFrameAct], (Pal[clMsgFrame] And $F0) Or $0A, Title);
  For K := 0 To MinI(N, Y2 - Y1 - 1) - 1 Do
  Begin
    A := Pal[clMsgText];
    If (Wins[W].Kind = wkWatch) And (K = Wins[W].Sel) And Act Then
    Begin
      A := Pal[clMsgSel];
      FillR(X1 + 1, Y1 + 1 + K, X2 - 1, Y1 + 1 + K, ' ', A);
    End;
    PutS(X1 + 2, Y1 + 1 + K, Copy(TL[K], 1, X2 - X1 - 3), A);
  End;
End;

Procedure DrawWatchWin(W : LongInt; Act : Boolean);
Var K : LongInt; Ok : Boolean;
Begin
  For K := 0 To NWatch - 1 Do
    If K < 40 Then TL[K] := WatchExpr[K] + ' : ' + Evaluate(WatchExpr[K], Ok);
  If NWatch = 0 Then TL[0] := Acc('(Inser ou Ctrl+F7 : ajouter un espion)');
  DrawTextWin(W, Act, 'Espions', MaxI(1, MinI(NWatch, 40)));
End;

Procedure DrawInfoWin(W : LongInt; Act : Boolean);
Var N : LongInt; T : String;
Begin
  N := 0;
  If Wins[W].Kind = wkStack Then T := 'Pile des appels' Else T := 'Registres';
  If (RunKind = 2) And ProgramAlive Then
  Begin
    TL[0] := Acc('OS2-Zero Debugger ex^ecute ') + NameOf(LastExe) + '.';
    TL[1] := Acc('Ses fen^xtres CPU, Registres et Pile sont sur le');
    TL[2] := Acc('bureau PM (Ctrl+^Echap en plein ^ecran).');
    N := 3;
  End
  Else
  Begin
    TL[0] := Acc('Aucun programme sous le d^ebogueur.');
    TL[1] := Acc('F7 / F8 : ouvrir le programme dans OS2-Zero');
    TL[2] := Acc('Debugger (fen^xtres CPU, registres, pile).');
    N := 3;
  End;
  DrawTextWin(W, Act, T, N);
End;

Procedure DrawOutputWin(W : LongInt; Act : Boolean);
Var X1, Y1, X2, Y2, X, Y, R, Top : LongInt; C : Word;
Begin
  X1 := Wins[W].X1; Y1 := Wins[W].Y1; X2 := Wins[W].X2; Y2 := Wins[W].Y2;
  FillR(X1, Y1, X2, Y2, ' ', Pal[clOutText]);
  WinFrame(W, Act, Pal[clMsgFrame], Pal[clMsgFrameAct], (Pal[clMsgFrame] And $F0) Or $0A, 'Sortie');
  If Not UserValid Then Exit;
  R := Y2 - Y1 - 1;
  { les dernieres lignes ecrites : jusqu'a la ligne du curseur }
  Top := MaxI(0, UserCurY - R + 1);
  For Y := 0 To R - 1 Do
    For X := 0 To X2 - X1 - 2 Do
      If (Top + Y < ScrH) And (X < ScrW) Then
      Begin
        C := UserScr[(Top + Y) * ScrW + X];
        PutC(X1 + 1 + X, Y1 + 1 + Y, Chr(C And 255), Pal[clOutText]);
      End;
End;

Procedure DrawWin(W : LongInt; Act : Boolean);
Begin
  Case Wins[W].Kind Of
    wkEdit : DrawEditWin(W, Act);
    wkMsg : DrawMsgWin(W, Act);
    wkHelp : DrawHelpWin(W, Act);
    wkWatch : DrawWatchWin(W, Act);
    wkStack, wkRegs : DrawInfoWin(W, Act);
    wkOutput : DrawOutputWin(W, Act);
  End;
  If Wins[W].X2 < ScrW - 2 Then Shadow(Wins[W].X1, Wins[W].Y1, Wins[W].X2, Wins[W].Y2);
End;

Procedure DrawAll;
Var K, W, D : LongInt;
Begin
  DrawBar(-1);
  FillR(0, DeskTop, ScrW - 1, DeskBot, #177, Pal[clDesk]);
  For K := 0 To NZ - 1 Do
  Begin
    { le curseur de chaque fenetre d'edition reste visible (Mosaique...) }
    If Wins[ZOrd[K]].Kind = wkEdit Then TrackCursor(ZOrd[K]);
    DrawWin(ZOrd[K], K = NZ - 1);
  End;
  DrawStatus;
  CurOn := False;
  W := ActiveWin;
  If (W >= 0) And (Wins[W].Kind = wkEdit) Then
  Begin
    D := Wins[W].Doc;
    TrackCursor(W);
    CurX := Wins[W].X1 + 1 + Docs[D].CC - Docs[D].LeftC;
    CurY := Wins[W].Y1 + 1 + Docs[D].CL - Docs[D].TopL;
    CurOn := (CurX < Wins[W].X2) And (CurY < Wins[W].Y2);
    CurBig := Not OptInsert;
  End;
End;

{ ---- fenetres speciales ---- }

Function OpenToolWin(Kind, Y1, Y2 : LongInt) : LongInt;
Var W : LongInt;
Begin
  W := WinOfKind(Kind);
  If W >= 0 Then
  Begin
    ActivateWin(W);
    OpenToolWin := W;
    Exit;
  End;
  If Y1 < DeskTop Then Y1 := DeskTop;
  W := NewWin(Kind, -1, 0, Y1, ScrW - 1, Y2);
  OpenToolWin := W;
End;

Procedure ShowMessages;
Var W : LongInt;
Begin
  W := OpenToolWin(wkMsg, DeskBot - 7, DeskBot);
  If W >= 0 Then
  Begin
    Wins[W].Sel := MsgCur;
    ActivateWin(W);
  End;
End;

{ aller au fichier et a la ligne du message I }
Procedure MsgGo(I : LongInt);
Var D, W : LongInt; F : String;
Begin
  If (I < 0) Or (I >= MsgN) Or (MsgLine[I] < 1) Then Exit;
  MsgCur := I;
  F := MsgFile[I];
  If F = '' Then Exit;
  D := DocOfFile(F);
  If (D < 0) And (UpStr(F) = UpStr(LastSrc)) And (CompDoc > 0) And Docs[CompDoc].Used Then D := CompDoc;
  If D < 0 Then D := OpenFile(F, 0)
  Else ActivateWin(WinOfDoc(D));
  If D <= 0 Then Exit;
  W := WinOfDoc(D);
  ActivateWin(W);
  GotoPos(D, MsgLine[I] - 1, MaxI(0, MsgCol[I]));
  If MsgCol[I] < 0 Then Docs[D].CC := MaxI(0, Indent(DLine(D, Docs[D].CL)));
  CenterCursor(W);
  If Pos('Erreur', MsgText[I]) > 0 Then Docs[D].ErrLine := Docs[D].CL;
  StatusInfo := Copy(MsgText[I], 1, 78);
End;

Procedure MsgStep(Dir : LongInt);
Var I, N, W0 : LongInt;
Begin
  I := MsgCur; N := 0;
  Repeat
    I := I + Dir;
    Inc(N);
    If (I < 0) Or (I >= MsgN) Then
    Begin
      StatusInfo := Acc('Pas d''autre message');
      Exit;
    End;
  Until MsgLine[I] >= 1;
  MsgGo(I);
  W0 := WinOfKind(wkMsg);
  If W0 >= 0 Then Wins[W0].Sel := I;
  If N = 0 Then ;
End;

Procedure GoToError;
Var D, W : LongInt;
Begin
  If LastErrText = '' Then Exit;
  If (LastErrLine >= 1) And (LastErrFile <> '') Then
  Begin
    D := DocOfFile(LastErrFile);
    If (D < 0) And (CompDoc > 0) And Docs[CompDoc].Used And (UpStr(LastErrFile) = UpStr(LastSrc)) Then D := CompDoc;
    If D < 0 Then D := OpenFile(LastErrFile, 0);
    If D > 0 Then
    Begin
      W := WinOfDoc(D);
      ActivateWin(W);
      GotoPos(D, LastErrLine - 1, 0);
      If LastErrCol >= 0 Then Docs[D].CC := LastErrCol
      Else Docs[D].CC := MaxI(0, Indent(DLine(D, Docs[D].CL)));
      Docs[D].ErrLine := Docs[D].CL;
      CenterCursor(W);
    End;
  End
  Else ShowMessages;
  StatusErr := LastErrText;
  If (StatusErr <> '') And (Pos('rreur', StatusErr) = 0) Then StatusErr := 'Erreur : ' + StatusErr;
End;

Procedure MsgWinKey(W : LongInt; Var E : TEvent);
Var R : LongInt;
Begin
  R := Wins[W].Y2 - Wins[W].Y1 - 1;
  If E.Key = kbUp Then Dec(Wins[W].Sel)
  Else If E.Key = kbDown Then Inc(Wins[W].Sel)
  Else If E.Key = kbPgUp Then Wins[W].Sel := Wins[W].Sel - R
  Else If E.Key = kbPgDn Then Wins[W].Sel := Wins[W].Sel + R
  Else If (E.Key = kbHome) Or (E.Key = kbCtPgUp) Then Wins[W].Sel := 0
  Else If (E.Key = kbEnd) Or (E.Key = kbCtPgDn) Then Wins[W].Sel := MsgN - 1
  Else If E.Key = kbLeft Then Wins[W].LeftC := MaxI(0, Wins[W].LeftC - 8)
  Else If E.Key = kbRight Then Wins[W].LeftC := MinI(200, Wins[W].LeftC + 8)
  Else If E.Key = kbEnter Then MsgGo(Wins[W].Sel)
  Else If E.Key = 32 Then
  Begin
    MsgGo(Wins[W].Sel);
    ActivateWin(W);
  End;
  If Wins[W].Sel >= MsgN Then Wins[W].Sel := MsgN - 1;
  If Wins[W].Sel < 0 Then Wins[W].Sel := 0;
End;

{ ---- espions ---- }

Procedure AddWatchExpr(S : String);
Begin
  S := Trim(S);
  If S = '' Then Exit;
  If NWatch >= MaxWatch Then
  Begin
    ErrorBox(Acc('32 espions au plus.'));
    Exit;
  End;
  WatchExpr[NWatch] := S;
  Inc(NWatch);
End;

Procedure ShowWatches;
Var W : LongInt;
Begin
  W := OpenToolWin(wkWatch, DeskBot - 5, DeskBot);
  If W >= 0 Then ActivateWin(W);
End;

Procedure DoAddWatch;
Var S : String;
Begin
  S := '';
  If ActiveDoc > 0 Then
  Begin
    If HasBlock(ActiveDoc) And (Docs[ActiveDoc].BBL = Docs[ActiveDoc].BEL) Then
      S := Copy(DLine(ActiveDoc, Docs[ActiveDoc].BBL), Docs[ActiveDoc].BBC + 1, Docs[ActiveDoc].BEC - Docs[ActiveDoc].BBC)
    Else S := WordAt(ActiveDoc, Docs[ActiveDoc].CL, Docs[ActiveDoc].CC);
  End;
  If Not InputBox('Ajouter un espion', '~E~xpression', S, 60, 'CMD_ESPIONS') Then Exit;
  AddWatchExpr(S);
  ShowWatches;
End;

Procedure WatchWinKey(W : LongInt; Var E : TEvent);
Var K, I : LongInt; S : String;
Begin
  I := Wins[W].Sel;
  If E.Key = kbUp Then Dec(Wins[W].Sel)
  Else If E.Key = kbDown Then Inc(Wins[W].Sel)
  Else If E.Key = kbIns Then DoAddWatch
  Else If (E.Key = kbDel) And (I < NWatch) Then
  Begin
    For K := I To NWatch - 2 Do WatchExpr[K] := WatchExpr[K + 1];
    Dec(NWatch);
  End
  Else If (E.Key = kbEnter) And (I < NWatch) Then
  Begin
    S := WatchExpr[I];
    If InputBox('Modifier l''espion', '~E~xpression', S, 60, 'CMD_ESPIONS') Then
      If Trim(S) <> '' Then WatchExpr[I] := Trim(S);
  End;
  If Wins[W].Sel >= NWatch Then Wins[W].Sel := NWatch - 1;
  If Wins[W].Sel < 0 Then Wins[W].Sel := 0;
End;

{ ---- evaluer ---- }

Procedure EvaluateDlg;
Var IE, IR, IN0, R : LongInt; S, Res : String; Ok : Boolean;
Begin
  S := '';
  If ActiveDoc > 0 Then
  Begin
    If HasBlock(ActiveDoc) And (Docs[ActiveDoc].BBL = Docs[ActiveDoc].BEL) Then
      S := Copy(DLine(ActiveDoc, Docs[ActiveDoc].BBL), Docs[ActiveDoc].BBC + 1, Docs[ActiveDoc].BEC - Docs[ActiveDoc].BBC)
    Else S := WordAt(ActiveDoc, Docs[ActiveDoc].CL, Docs[ActiveDoc].CC);
  End;
  DlgBegin(62, 15, '^Evaluer et modifier', 'CMD_EVALUER');
  IE := AddInputL(3, 2, 44, '~E~xpression', S, 120);
  IR := AddInputL(3, 5, 44, '~R~^esultat', '', 255);
  IN0 := AddInputL(3, 8, 44, '~N~ouvelle valeur', '', 120);
  Dummy := AddButton(49, 3, 11, '^E~v~aluer', cmEvalBtn, True);
  Dummy := AddButton(49, 6, 11, '~M~odifier', cmModifyBtn, False);
  Dummy := AddButton(49, 9, 11, 'Annuler', cmCancel, False);
  Dummy := AddButton(49, 12, 11, 'Aide', cmHelpBtn, False);
  Dummy := AddStatic(3, 12, 'Ex. : ($FF+1)*2, Chr(65), Sqrt(2), MaxInt,H');
  SetFocus(IE);
  Repeat
    If Trim(Ctl[IE].Text) <> '' Then
    Begin
      Res := Evaluate(Ctl[IE].Text, Ok);
      Ctl[IR].Text := Res;
    End;
    R := DlgExec;
    Case R Of
      cmHelpBtn : ShowHelpTopic('CMD_EVALUER');
      cmModifyBtn :
        InfoBox(Acc('Modifier une variable demande le programme en cours d''ex^ecution : utilisez OS2-Zero Debugger (F7, F8).'));
    End;
    If R = cmOK Then R := cmEvalBtn;
  Until R = cmCancel;
  DlgEnd;
End;

{ ---- points d'arret ---- }

Function BrkIndex(F : String; L : LongInt) : LongInt;
Var K : LongInt;
Begin
  BrkIndex := -1;
  For K := 0 To NBrk - 1 Do
    If (BrkLine[K] = L) And (UpStr(BrkFile[K]) = UpStr(F)) Then
    Begin
      BrkIndex := K;
      Exit;
    End;
End;

Procedure DelBrk(K : LongInt);
Var J : LongInt;
Begin
  If (K < 0) Or (K >= NBrk) Then Exit;
  For J := K To NBrk - 2 Do
  Begin
    BrkFile[J] := BrkFile[J + 1]; BrkLine[J] := BrkLine[J + 1];
    BrkCond[J] := BrkCond[J + 1]; BrkPass[J] := BrkPass[J + 1];
  End;
  Dec(NBrk);
End;

Function AddBrk(F : String; L : LongInt; C : String; P : LongInt) : Boolean;
Begin
  AddBrk := False;
  If NBrk >= MaxBrk Then
  Begin
    ErrorBox(Acc('64 points d''arr^xt au plus.'));
    Exit;
  End;
  BrkFile[NBrk] := F; BrkLine[NBrk] := L; BrkCond[NBrk] := C; BrkPass[NBrk] := P;
  Inc(NBrk);
  AddBrk := True;
End;

Procedure ToggleBreak;
Var D, K : LongInt;
Begin
  D := ActiveDoc;
  If D <= 0 Then Exit;
  If Docs[D].FileName = '' Then
  Begin
    ErrorBox(Acc('Enregistrez d''abord le fichier (F2) : les points d''arr^xt suivent son nom.'));
    Exit;
  End;
  K := BrkIndex(Docs[D].FileName, Docs[D].CL + 1);
  If K >= 0 Then DelBrk(K)
  Else If AddBrk(Docs[D].FileName, Docs[D].CL + 1, '', 0) Then ;
End;

{ modification d'un point d'arret ; faux si annule }
Function BrkEditDlg(Var F : String; Var L : LongInt; Var C : String; Var P : LongInt) : Boolean;
Var IC, IP, IF0, IL, R : LongInt;
Begin
  BrkEditDlg := False;
  DlgPush;
  DlgBegin(60, 15, 'Modifier le point d''arr^xt', 'CMD_POINTS');
  IC := AddInputL(3, 2, 54, '~C~ondition', C, 60);
  IP := AddInputL(3, 4, 12, '~N~ombre de passages', IStr(P), 8);
  IF0 := AddInputL(3, 6, 54, '~F~ichier', F, 80);
  IL := AddInputL(3, 8, 12, '~L~igne', IStr(L), 8);
  Dummy := AddButton(10, 12, 12, '  ~O~K  ', cmOK, True);
  Dummy := AddButton(26, 12, 12, 'Annuler', cmCancel, False);
  Dummy := AddButton(42, 12, 12, 'Aide', cmHelpBtn, False);
  Repeat
    R := DlgExec;
    If R = cmHelpBtn Then ShowHelpTopic('CMD_POINTS');
    If (R = cmOK) And (StrVal(Ctl[IL].Text, 0) < 1) Then
    Begin
      ErrorBox(Acc('Num^ero de ligne incorrect.'));
      R := 0;
    End;
  Until (R = cmOK) Or (R = cmCancel);
  If R = cmOK Then
  Begin
    C := Trim(Ctl[IC].Text); P := MaxI(0, StrVal(Ctl[IP].Text, 0));
    F := FullPath(Trim(Ctl[IF0].Text)); L := StrVal(Ctl[IL].Text, 1);
    BrkEditDlg := True;
  End;
  DlgEnd;
  DlgPop;
End;

Procedure DoAddBreak;
Var F, C : String; L, P : LongInt;
Begin
  F := ''; L := 1; C := ''; P := 0;
  If ActiveDoc > 0 Then
  Begin
    F := Docs[ActiveDoc].FileName;
    L := Docs[ActiveDoc].CL + 1;
  End;
  If BrkEditDlg(F, L, C, P) Then
    If BrkIndex(F, L) < 0 Then If AddBrk(F, L, C, P) Then ;
End;

Procedure BreakpointsDlg;
Var IL, R, V, D : LongInt; F, C : String; L, P : LongInt;

  Procedure Fill;
  Var K : LongInt;
  Begin
    LClear;
    For K := 0 To NBrk - 1 Do
      LAdd(PadR(NameOf(BrkFile[K]), 13) + IStrW(BrkLine[K], 6) + '  ' + PadR(BrkCond[K], 24) + IStrW(BrkPass[K], 5), 0, 0, 0);
    If NBrk = 0 Then LAdd(Acc('(aucun point d''arr^xt : Ctrl+F8 dans l''^editeur)'), 0, 0, 0);
  End;

Begin
  DlgBegin(70, 18, 'Points d''arr^xt', 'CMD_POINTS');
  Dummy := AddStatic(3, 2, 'Fichier       Ligne  Condition               Passages');
  IL := AddList(3, 3, 64, 9, 1, True);
  Dummy := AddButton(3, 14, 12, '  ~O~K  ', cmOK, True);
  Dummy := AddButton(16, 14, 12, '~M~odifier', cmEditBtn, False);
  Dummy := AddButton(29, 14, 12, '~S~upprimer', cmDeleteBtn, False);
  Dummy := AddButton(42, 14, 11, '~V~oir', cmViewBtn, False);
  Dummy := AddButton(54, 14, 13, '~T~out effacer', cmClearAllBtn, False);
  Fill;
  Repeat
    R := DlgExec;
    V := Ctl[IL].Value;
    Case R Of
      cmEditBtn, cmListEnter :
        If V < NBrk Then
        Begin
          F := BrkFile[V]; L := BrkLine[V]; C := BrkCond[V]; P := BrkPass[V];
          If BrkEditDlg(F, L, C, P) Then
          Begin
            BrkFile[V] := F; BrkLine[V] := L; BrkCond[V] := C; BrkPass[V] := P;
            Fill;
          End;
        End;
      cmDeleteBtn : If V < NBrk Then Begin DelBrk(V); Fill; End;
      cmClearAllBtn : Begin NBrk := 0; Fill; End;
      cmViewBtn :
        If V < NBrk Then
        Begin
          D := OpenFile(BrkFile[V], 0);
          If D > 0 Then
          Begin
            GotoPos(D, BrkLine[V] - 1, 0);
            CenterCursor(WinOfDoc(D));
          End;
          R := cmOK;
        End;
    End;
  Until (R = cmOK) Or (R = cmCancel);
  DlgEnd;
End;

{ ---- autres boites ---- }

Procedure InfoDlg;
Var Y : LongInt; S : String;
Begin
  DlgBegin(62, 20, 'Informations', 'CMD_INFO');
  Y := 2;
  If LastSrc = '' Then
  Begin
    Dummy := AddStatic(3, Y, 'Aucune compilation depuis le d^emarrage.');
    Inc(Y, 2);
  End
  Else
  Begin
    Dummy := AddStatic(3, Y, 'Source       : ' + ShortPath(LastSrc, 42)); Inc(Y);
    Dummy := AddStatic(3, Y, 'Ex^ecutable   : ' + ShortPath(LastExe, 42)); Inc(Y);
    Dummy := AddStatic(3, Y, 'Cible        : ' + TargetName(LastTarget)); Inc(Y);
    If LastOk Then S := 'r^eussie' Else S := '^echou^ee (' + IStr(LastErrs) + ' erreur(s))';
    Dummy := AddStatic(3, Y, 'Compilation  : ' + S); Inc(Y);
    Dummy := AddStatic(3, Y, 'Lignes       : ' + IStr(MaxI(0, LastLines - DirOffset))); Inc(Y);
    Dummy := AddStatic(3, Y, 'Taille       : ' + IStr(LastSize) + ' octets (code ' + IStr(LastCode) + ', donn^ees ' +
                             IStr(LastData) + ')'); Inc(Y);
    If LastOvr <> '' Then
      Dummy := AddStatic(3, Y, 'Recouvrement : ' + NameOf(LastOvr) + ', ' + IStr(LastOvrSize) + ' octets')
    Else Dummy := AddStatic(3, Y, 'Recouvrement : absent');
    Inc(Y);
    Dummy := AddStatic(3, Y, 'Importations : ' + IStr(LastImports)); Inc(Y);
    Dummy := AddStatic(3, Y, 'Dur^ee        : ' + IStr(LastTime Div 1000) + ',' + Copy(IStr(1000 + LastTime Mod 1000), 2, 2) + ' s'); Inc(Y);
    Dummy := AddStatic(3, Y, 'Avertissements : ' + IStr(LastWarns)); Inc(Y);
  End;
  Inc(Y);
  Dummy := AddStatic(3, Y, 'M^emoire libre (OS/2) : ' + IStr(FreeMemK) + ' Ko'); Inc(Y);
  Dummy := AddStatic(3, Y, 'Fichiers ouverts      : ' + IStr(DocCount)); Inc(Y);
  Dummy := AddStatic(3, Y, 'Compilateur : ' + ShortPath(CompilerPath, 44));
  Dummy := AddButton(25, 17, 12, '  ~O~K  ', cmOK, True);
  Dummy := DlgExec;
  DlgEnd;
End;

Procedure TargetDlg;
Var I, R : LongInt;
Begin
  DlgBegin(50, 16, 'Cible', 'CMD_CIBLE');
  I := AddCluster(ckRadio, 3, 2, 44, '~P~rogramme produit', TargetKind);
  AddItemTo(I, 'OS/2 PE 32 bits (-COS2, d^efaut)');
  AddItemTo(I, 'OS/2 LX (-COS2LX, aussi OS/2 d''origine)');
  AddItemTo(I, 'MS-DOS 16 bits (-CD)');
  AddItemTo(I, 'Linux 32 bits (-CLINUX32, ELF i386)');
  AddItemTo(I, 'Linux 64 bits (-CLINUX64, ELF x86-64)');
  AddItemTo(I, 'macOS 64 bits (-CMACOS64, Mach-O)');
  AddItemTo(I, 'macOS ARM (-CMACOSARM64, Mach-O arm64)');
  AddItemTo(I, 'Android ARM64 (-CANDROID64, ELF)');
  Dummy := AddButton(6, 12, 11, '  ~O~K  ', cmOK, True);
  Dummy := AddButton(19, 12, 11, 'Annuler', cmCancel, False);
  Dummy := AddButton(32, 12, 11, 'Aide', cmHelpBtn, False);
  Repeat
    R := DlgExec;
    If R = cmHelpBtn Then ShowHelpTopic('CMD_CIBLE');
  Until (R = cmOK) Or (R = cmCancel);
  If R = cmOK Then TargetKind := Ctl[I].Value;
  DlgEnd;
End;

Procedure PrinterDlg;
Var I, IF0, R : LongInt;
Begin
  DlgBegin(54, 13, 'Configuration de l''imprimante', 'CMD_IMPRIMER');
  I := AddCluster(ckRadio, 3, 2, 46, '~D~estination', PrnDest);
  AddItemTo(I, 'Imprimante (PRN)');
  AddItemTo(I, 'Fichier texte');
  IF0 := AddInputL(3, 6, 46, '~F~ichier', PrnFile, 80);
  Dummy := AddButton(6, 9, 12, '  ~O~K  ', cmOK, True);
  Dummy := AddButton(21, 9, 12, 'Annuler', cmCancel, False);
  Dummy := AddButton(36, 9, 12, 'Aide', cmHelpBtn, False);
  Repeat
    R := DlgExec;
    If R = cmHelpBtn Then ShowHelpTopic('CMD_IMPRIMER');
  Until (R = cmOK) Or (R = cmCancel);
  If R = cmOK Then
  Begin
    PrnDest := Ctl[I].Value;
    PrnFile := Trim(Ctl[IF0].Text);
    If (PrnDest = 1) And (PrnFile = '') Then PrnFile := AddSlash(WorkDir) + 'TURBO.PRN';
  End;
  DlgEnd;
End;

Procedure PrimaryDlg;
Var N : String;
Begin
  N := PrimaryFile;
  If N = '' Then N := '*.PAS';
  If FileDialog('Fichier principal', N, 0, 'CMD_PRINCIPAL') = cmCancel Then Exit;
  PrimaryFile := FullPath(N);
  StatusInfo := Acc('Fichier principal : ') + PrimaryFile;
End;

Procedure GotoLineDlg;
Var S : String; L, D : LongInt;
Begin
  D := ActiveDoc;
  If D < 0 Then Exit;
  S := '';
  If Not InputBox('Aller ^a la ligne', '~N~um^ero de la ligne', S, 8, 'CMD_LIGNE') Then Exit;
  L := StrVal(S, 0);
  If (L < 1) Or (L > DN(D)) Then
  Begin
    ErrorBox(Acc('Num^ero de ligne incorrect (1 ^a ') + IStr(DN(D)) + ').');
    Exit;
  End;
  GotoPos(D, L - 1, 0);
  CenterCursor(ActiveWin);
End;

Procedure WinListDlg;
Var I, R, K, W : LongInt; Ids : Array[0..MaxWin - 1] Of LongInt; T : String;
Begin
  LClear;
  For K := NZ - 1 DownTo 0 Do
  Begin
    W := ZOrd[K];
    Case Wins[W].Kind Of
      wkEdit : T := DocTitle(Wins[W].Doc);
      wkMsg : T := 'Messages';
      wkHelp : T := 'Aide';
      wkWatch : T := 'Espions';
      wkStack : T := 'Pile des appels';
      wkRegs : T := 'Registres';
      wkOutput : T := 'Sortie';
    Else
      T := '?';
    End;
    Ids[NLItem] := W;
    If Wins[W].Num > 0 Then LAdd(IStrW(Wins[W].Num, 2) + '  ' + ShortPath(T, 50), 0, 0, 0)
    Else LAdd('    ' + ShortPath(T, 50), 0, 0, 0);
  End;
  If NLItem = 0 Then
  Begin
    InfoBox(Acc('Aucune fen^xtre ouverte.'));
    Exit;
  End;
  DlgBegin(66, 17, 'Liste des fen^xtres', 'CMD_FENETRES');
  I := AddList(3, 3, 46, 10, 1, True);
  Dummy := AddLabel(3, 2, '~F~en^xtres', I);
  Dummy := AddButton(51, 3, 12, '~A~ller ^a', cmOK, True);
  Dummy := AddButton(51, 5, 12, '~S~upprimer', cmDeleteBtn, False);
  Dummy := AddButton(51, 7, 12, 'Annuler', cmCancel, False);
  Dummy := AddButton(51, 9, 12, 'Aide', cmHelpBtn, False);
  SetFocus(I);
  Repeat
    R := DlgExec;
    If R = cmHelpBtn Then ShowHelpTopic('CMD_FENETRES');
  Until (R <> cmListSel) And (R <> cmHelpBtn);
  K := Ctl[I].Value;
  DlgEnd;
  If (R = cmOK) Or (R = cmListEnter) Then ActivateWin(Ids[K])
  Else If R = cmDeleteBtn Then If CloseWin(Ids[K]) Then ;
End;

{ Ctrl+F5 : deplacer (fleches) ou changer la taille (Maj+fleches) }
Procedure SizeMove;
Var W, X1, Y1, X2, Y2, DX0, DY0 : LongInt; E : TEvent; Done : Boolean;
Begin
  W := ActiveWin;
  If W < 0 Then Exit;
  If Wins[W].Zoomed Then ZoomWin(W);
  Done := False;
  MenuHint := Acc('Fl^eches : d^eplacer   Maj+fl^eches : taille   Entr^ee : terminer   ^Echap : annuler');
  X1 := Wins[W].X1; Y1 := Wins[W].Y1; X2 := Wins[W].X2; Y2 := Wins[W].Y2;
  Repeat
    DrawAll;
    Frame(Wins[W].X1, Wins[W].Y1, Wins[W].X2, Wins[W].Y2, (Pal[clEdFrameAct] And $F0) Or $0A, False);
    CurOn := False;
    Flush;
    GetEvent(E);
    If E.What <> evKey Then Continue;
    DX0 := 0; DY0 := 0;
    If E.Key = kbLeft Then DX0 := -1 Else If E.Key = kbRight Then DX0 := 1
    Else If E.Key = kbUp Then DY0 := -1 Else If E.Key = kbDown Then DY0 := 1
    Else If E.Key = kbEnter Then Done := True
    Else If E.Key = kbEsc Then
    Begin
      Wins[W].X1 := X1; Wins[W].Y1 := Y1; Wins[W].X2 := X2; Wins[W].Y2 := Y2;
      Done := True;
    End;
    If (DX0 <> 0) Or (DY0 <> 0) Then
    Begin
      If ShiftDown(E) Then
      Begin
        If (Wins[W].X2 + DX0 - Wins[W].X1 >= 16) And (Wins[W].X2 + DX0 < ScrW) Then Wins[W].X2 := Wins[W].X2 + DX0;
        If (Wins[W].Y2 + DY0 - Wins[W].Y1 >= 4) And (Wins[W].Y2 + DY0 <= DeskBot) Then Wins[W].Y2 := Wins[W].Y2 + DY0;
      End
      Else
      Begin
        If (Wins[W].X1 + DX0 >= 0) And (Wins[W].X2 + DX0 < ScrW) Then
        Begin
          Wins[W].X1 := Wins[W].X1 + DX0; Wins[W].X2 := Wins[W].X2 + DX0;
        End;
        If (Wins[W].Y1 + DY0 >= DeskTop) And (Wins[W].Y2 + DY0 <= DeskBot) Then
        Begin
          Wins[W].Y1 := Wins[W].Y1 + DY0; Wins[W].Y2 := Wins[W].Y2 + DY0;
        End;
      End;
    End;
  Until Done;
  MenuHint := '';
End;

{ ---- chercher et remplacer ---- }

Procedure DoFind(Again : Boolean);
Var D, W, FL, FC, Len, L, C : LongInt;
Begin
  W := ActiveWin;
  D := ActiveDoc;
  If D < 0 Then Exit;
  If Not Again Then
  Begin
    If FindStr = '' Then FindStr := WordAt(D, Docs[D].CL, Docs[D].CC);
    If FindDialog(False) = cmCancel Then Exit;
    LastSearch := 1;
  End;
  If FindRegex Then
    If Not RxCompile(FindStr, Not FindCase) Then
    Begin
      ErrorBox(Acc('Expression r^eguli^gre incorrecte : ') + RxErr);
      Exit;
    End;
  L := Docs[D].CL; C := Docs[D].CC;
  If (Not Again) And FindEntire Then
  Begin
    If FindBack Then
    Begin
      L := DN(D) - 1; C := DLen(D, L) + 1;
    End
    Else
    Begin
      L := 0; C := 0;
      If FindBlock And HasBlock(D) Then
      Begin
        L := Docs[D].BBL; C := Docs[D].BBC;
      End;
    End;
  End
  Else If Again And (Not FindBack) And HasBlock(D) And (Docs[D].BBL = L) And (Docs[D].BBC = C) And
          (Docs[D].BEC > C) Then
    { curseur au debut de la correspondance precedente : la suivante }
    C := Docs[D].BEC;
  If SearchDoc(D, L, C, FindBack, FL, FC, Len) Then
  Begin
    { la correspondance devient le bloc (cachee si recherche dans le bloc) }
    If Not (FindBlock And HasBlock(D)) Then SetBlock(D, FL, FC, FL, FC + Len);
    GotoPos(D, FL, FC + Len);
    If FindBack Then Docs[D].CC := FC;
    TrackCursor(W);
  End
  Else
  Begin
    If TestMode Then Log('Chercher : non trouve ' + FindStr)
    Else InfoBox(Acc('Cha^ine non trouv^ee : ') + FindStr);
  End;
End;

{ demande avant un remplacement : 1 oui, 2 non, 3 tout, 0 annuler }
Function AskReplace : LongInt;
Var R : LongInt;
Begin
  DlgPush;
  DlgBegin(50, 8, 'Remplacer', 'CMD_REMPLACER');
  Dummy := AddStatic(3, 2, 'Remplacer cette occurrence ?');
  Dummy := AddButton(2, 4, 10, '~O~ui', cmYes, True);
  Dummy := AddButton(14, 4, 10, '~N~on', cmNo, False);
  Dummy := AddButton(26, 4, 10, '~T~out', cmChangeAll, False);
  Dummy := AddButton(38, 4, 10, 'Annuler', cmCancel, False);
  DY := ScrH - 10;
  R := DlgExec;
  DlgEnd;
  DlgPop;
  Case R Of
    cmYes : AskReplace := 1;
    cmNo : AskReplace := 2;
    cmChangeAll : AskReplace := 3;
  Else
    AskReplace := 0;
  End;
End;

Procedure DoReplace(Again : Boolean);
Var D, W, FL, FC, Len, L, C, R, N, K : LongInt; All, Ask : Boolean; Rp, M : String;
Begin
  W := ActiveWin;
  D := ActiveDoc;
  If D < 0 Then Exit;
  All := False;
  If Not Again Then
  Begin
    If FindStr = '' Then FindStr := WordAt(D, Docs[D].CL, Docs[D].CC);
    R := FindDialog(True);
    If R = cmCancel Then Exit;
    All := R = cmChangeAll;
    LastSearch := 2;
  End;
  If FindRegex Then
    If Not RxCompile(FindStr, Not FindCase) Then
    Begin
      ErrorBox(Acc('Expression r^eguli^gre incorrecte : ') + RxErr);
      Exit;
    End;
  Ask := FindPrompt And Not TestMode;
  L := Docs[D].CL; C := Docs[D].CC;
  If (Not Again) And FindEntire Then
  Begin
    If FindBack Then
    Begin
      L := DN(D) - 1; C := DLen(D, L) + 1;
    End
    Else
    Begin
      L := 0; C := 0;
      If FindBlock And HasBlock(D) Then
      Begin
        L := Docs[D].BBL; C := Docs[D].BBC;
      End;
    End;
  End;
  BeginCmd;
  N := 0;
  While SearchDoc(D, L, C, FindBack, FL, FC, Len) Do
  Begin
    GotoPos(D, FL, FC);
    TrackCursor(W);
    R := 1;
    If Ask Then
    Begin
      If Not (FindBlock And HasBlock(D)) Then SetBlock(D, FL, FC, FL, FC + Len);
      DrawAll;
      Flush;
      R := AskReplace;
      If R = 3 Then
      Begin
        Ask := False;
        All := True;
        R := 1;
      End;
    End;
    If R = 0 Then Break;
    If R = 1 Then
    Begin
      M := Copy(DLine(D, FL), FC + 1, Len);
      Rp := ReplStr;
      If FindRegex Then
      Begin
        K := Pos('&', Rp);
        While K > 0 Do
        Begin
          Delete(Rp, K, 1);
          Insert(M, Rp, K);
          K := Pos('&', Copy(Rp, K + Length(M), 255));
          If K > 0 Then K := K + Pos(M, Rp) + Length(M) - 1;
          Break;
        End;
      End;
      If DLen(D, FL) - Len + Length(Rp) > MaxLineLen Then
      Begin
        StatusErr := Acc('Ligne trop longue : remplacement impossible ligne ') + IStr(FL + 1);
        Break;
      End;
      If DelText(D, FL, FC, FL, FC + Len) Then
        If InsStr(D, FL, FC, Rp, False) Then Inc(N);
      Docs[D].BHidden := True;
      If FindBack Then
      Begin
        L := FL; C := FC;
      End
      Else
      Begin
        L := FL; C := FC + Length(Rp);
        If Len = 0 Then Inc(C);
        Docs[D].CC := C;
      End;
    End
    Else
    Begin
      If FindBack Then
      Begin
        L := FL; C := FC;
      End
      Else
      Begin
        L := FL; C := FC + MaxI(1, Len);
      End;
    End;
    If Not All Then Break;
    If C > MaxLineLen Then
    Begin
      Inc(L); C := 0;
      If L >= DN(D) Then Break;
    End;
  End;
  UpdModified(D);
  TrackCursor(W);
  If N = 0 Then
  Begin
    If TestMode Then Log('Remplacer : aucune occurrence')
    Else If R <> 0 Then InfoBox(Acc('Cha^ine non trouv^ee : ') + FindStr);
  End
  Else StatusInfo := IStr(N) + Acc(' remplacement(s)');
End;

{ Chercher le symbole : declaration du mot sous le curseur }
Procedure BrowseSymbol;
Var D, L, P : LongInt; W, U, S : String;
Begin
  D := ActiveDoc;
  If D <= 0 Then Exit;
  W := UpStr(WordAt(D, Docs[D].CL, Docs[D].CC));
  If W = '' Then Exit;
  For L := 0 To DN(D) - 1 Do
  Begin
    S := DLine(D, L);
    U := UpStr(S);
    P := Pos(W, U);
    While P > 0 Do
    Begin
      If ((P = 1) Or Not IsIdCh(U[P - 1])) And ((P + Length(W) > Length(U)) Or Not IsIdCh(U[P + Length(W)])) Then
      Begin
        { declaration : NOM suivi de : = ou ( apres Var/Const/Type/Procedure }
        U := Copy(U, P + Length(W), 255);
        U := Trim(U);
        If (Copy(U, 1, 1) = ':') And (Copy(U, 1, 2) <> ':=') Or (Copy(U, 1, 1) = '=') Or
           (Pos('PROCEDURE ' + W, UpStr(S)) > 0) Or (Pos('FUNCTION ' + W, UpStr(S)) > 0) Then
        Begin
          GotoPos(D, L, P - 1);
          CenterCursor(ActiveWin);
          StatusInfo := Acc('D^eclaration de ') + W + Acc(', ligne ') + IStr(L + 1) + Acc(' (Ctrl+Q P : retour)');
          Exit;
        End;
        Break;
      End;
      U[P] := '#';
      P := Pos(W, U);
    End;
  End;
  StatusInfo := Acc('D^eclaration introuvable dans ce fichier : ') + W;
End;

Procedure CopyExample;
Var K : LongInt; T : TText; S : String;
Begin
  If (HelpTopic < 0) Or (HelpTopic >= NTopic) Then Exit;
  TxInit(T);
  For K := 0 To HTopCount[HelpTopic] - 1 Do
  Begin
    S := HelpLineText(TxGet(HelpT, HTopFirst[HelpTopic] + K), -1, False);
    If Copy(S, 1, 2) = '  ' Then TxAdd(T, Copy(S, 3, 255));
  End;
  If T.N > 0 Then
  Begin
    TxAdd(T, '');
    ClipPut(T);
    StatusInfo := Acc('Exemple copi^e dans le presse-papiers (Maj+Inser : coller)');
  End;
  TxClear(T);
End;

{ menu local (Alt+F10, bouton droit) }
Function PopupMenu(M, X, Y : LongInt) : LongInt;
Var Sel, W, H : LongInt; E : TEvent; Done : Boolean; C : Char; K : LongInt;
Begin
  PopupMenu := 0;
  MenuBox(M, 0, 0, W, H);
  If X + W + 1 > ScrW Then X := ScrW - W - 2;
  If Y + H > ScrH - 1 Then Y := ScrH - 1 - H;
  If X < 0 Then X := 0;
  If Y < 1 Then Y := 1;
  Sel := FirstSel(M);
  PushScreen;
  Done := False;
  Repeat
    PeekScreen;
    DrawDrop(M, X, Y, Sel);
    If Sel >= 0 Then MenuHint := MIHint[Sel];
    DrawStatus;
    CurOn := False;
    Flush;
    GetEvent(E);
    If E.What = evKey Then
    Begin
      If E.Key = kbEsc Then Done := True
      Else If E.Key = kbUp Then Sel := NextSel(M, Sel, -1)
      Else If E.Key = kbDown Then Sel := NextSel(M, Sel, 1)
      Else If E.Key = kbEnter Then
      Begin
        If (Sel >= 0) And MISelectable(Sel) Then PopupMenu := MICmd[Sel];
        Done := True;
      End
      Else If (E.Key > 32) And (E.Key < 256) Then
      Begin
        C := UpCase(Chr(E.Key));
        For K := MFirst[M] To MFirst[M] + MCount[M] - 1 Do
          If MIVisible(K) And (HotOf(MenuItemText(K)) = C) And MISelectable(K) Then
          Begin
            PopupMenu := MICmd[K];
            Done := True;
            Break;
          End;
      End;
    End
    Else If E.What = evDown Then
    Begin
      If (E.MX > X) And (E.MX < X + W - 1) And (E.MY > Y) And (E.MY < Y + H - 1) Then
      Begin
        K := DropItemAt(M, Y, E.MY);
        If (K >= 0) And MISelectable(K) Then PopupMenu := MICmd[K];
      End;
      Done := True;
    End;
  Until Done;
  PopScreen;
  MenuHint := '';
End;

Procedure DoQuit;
Var D : LongInt;
Begin
  For D := 1 To MaxDoc - 1 Do
    If Docs[D].Used Then
      If Not DocCanClose(D) Then Exit;
  Quit := True;
End;

Procedure CloseAll;
Var K : LongInt;
Begin
  K := NZ - 1;
  While K >= 0 Do
  Begin
    If K < NZ Then
      If Not CloseWin(ZOrd[K]) Then Exit;
    Dec(K);
  End;
End;

Procedure ExecCmd(Cmd : LongInt);
Var D, W, K : LongInt; N : String;
Begin
  D := ActiveDoc;
  W := ActiveWin;
  If Not CmdEnabled(Cmd) Then Exit;
  Case Cmd Of
    cmNew : Dummy := NewDoc;
    cmOpen :
      Begin
        N := OpenMask;
        If N = '' Then N := '*.PAS';
        K := FileDialog('Ouvrir un fichier', N, 0, 'CMD_OUVRIR');
        If K = cmOK Then Dummy := OpenFile(N, 0)
        Else If K = cmReplaceBtn Then
        Begin
          If (W >= 0) And (Wins[W].Kind = wkEdit) And (Wins[W].Doc > 0) Then
          Begin
            If DocCanClose(Wins[W].Doc) Then
            Begin
              If Docs[Wins[W].Doc].FileName <> '' Then RecentAdd(Docs[Wins[W].Doc].FileName, Docs[Wins[W].Doc].CL);
              DocFree(Wins[W].Doc);
              DocInit(Wins[W].Doc);
              { document vide : OpenFile le remplace dans cette fenetre }
              Docs[Wins[W].Doc].NoName := 'NONAME.PAS';
              Dummy := OpenFile(N, 0);
            End;
          End
          Else Dummy := OpenFile(N, 0);
        End;
      End;
    cmSave : If DocSave(D) Then ;
    cmSaveAs : If DocSaveAs(D) Then ;
    cmSaveAll : If SaveAllDocs Then ;
    cmChDir : If ChDirDialog Then StatusInfo := Acc('R^epertoire courant : ') + CurDir;
    cmPrint : PrintDoc(D, False);
    cmPrinterSetup : PrinterDlg;
    cmDosShell : DoShell;
    cmQuit : DoQuit;
    cmUndo : If DoUndo(D) Then TrackCursor(W);
    cmRedo : If DoRedo(D) Then TrackCursor(W);
    cmCut : EdCut(D);
    cmCopy : EdCopy(D);
    cmPaste : EdPaste(D);
    cmClear : If EdDelBlock(D) Then ;
    cmShowClip :
      Begin
        K := WinOfDoc(0);
        If K >= 0 Then ActivateWin(K)
        Else Dummy := NewWin(wkEdit, 0, 10, DeskTop + 3, ScrW - 11, DeskBot - 3);
      End;
    cmFind : DoFind(False);
    cmReplace : DoReplace(False);
    cmSearchAgain : If LastSearch = 2 Then DoReplace(True) Else DoFind(True);
    cmGotoLine : GotoLineDlg;
    cmLastError : GoToError;
    cmFindError : DoFindError;
    cmFindProc : DoFindProc;
    cmRun : If DoRun Then ;
    cmStepOver, cmTrace : DoDebug(False);
    cmGotoCursor : DoDebug(True);
    cmReset : DoReset;
    cmParams :
      Begin
        N := RunParams;
        If InputBox(Acc('Param^etres du programme'), '~P~aram^etres', N, 200, 'CMD_PARAMETRES') Then RunParams := N;
      End;
    cmCompile : If DoCompile Then ;
    cmMake : If DoMake(False, False) Then ;
    cmBuild : If DoMake(True, False) Then ;
    cmDest : DestMemory := Not DestMemory;
    cmTarget : TargetDlg;
    cmPrimary : PrimaryDlg;
    cmClearPrimary : PrimaryFile := '';
    cmInfo : InfoDlg;
    cmBreakpoints : BreakpointsDlg;
    cmCallStack : Dummy := OpenToolWin(wkStack, DeskBot - 6, DeskBot);
    cmRegisters :
      Begin
        K := WinOfKind(wkRegs);
        If K >= 0 Then ActivateWin(K) Else Dummy := NewWin(wkRegs, -1, ScrW - 48, DeskTop, ScrW - 1, DeskTop + 6);
      End;
    cmWatches : ShowWatches;
    cmOutput : Dummy := OpenToolWin(wkOutput, DeskBot - 8, DeskBot);
    cmUserScreen :
      Begin
        ShowUserScreen;
        Dummy := DosSleep(150);
        WaitAny;
        Invalidate;
      End;
    cmEvaluate : EvaluateDlg;
    cmAddWatch : DoAddWatch;
    cmAddBreak : DoAddBreak;
    cmToggleBreak : ToggleBreak;
    cmMessages : ShowMessages;
    cmNextMsg : MsgStep(1);
    cmPrevMsg : MsgStep(-1);
    cmGrep : DoGrep;
    cmOptCompiler : OptCompilerDlg;
    cmOptMemory : OptMemoryDlg;
    cmOptLinker : OptLinkerDlg;
    cmOptDebugger : OptDebuggerDlg;
    cmOptDirs : OptDirsDlg;
    cmOptTools : OptToolsDlg;
    cmOptPrefs : OptPrefsDlg;
    cmOptEditor : OptEditorDlg;
    cmOptMouse : OptMouseDlg;
    cmOptStartup : OptStartupDlg;
    cmOptColors : OptColorsDlg;
    cmOptOpen : CfgOpenDlg;
    cmOptSave :
      Begin
        If CfgFile = '' Then CfgFile := AddSlash(CurDir) + 'TURBO.TP';
        If SaveConfig(CfgFile) Then StatusInfo := Acc('Configuration enregistr^ee : ') + CfgFile;
      End;
    cmOptSaveAs : CfgSaveAsDlg;
    cmTile : TileWins;
    cmCascade : CascadeWins;
    cmCloseAll : CloseAll;
    cmRefresh : Invalidate;
    cmSizeMove : SizeMove;
    cmZoom : ZoomWin(W);
    cmNext : If NZ > 1 Then ActivateWin(ZOrd[0]);
    cmPrev :
      If NZ > 1 Then
      Begin
        { la fenetre active passe sous les autres }
        K := ZOrd[NZ - 1];
        Move(ZOrd[0], ZOrd[1], (NZ - 1) * SizeOf(LongInt));
        ZOrd[0] := K;
      End;
    cmClose : If CloseWin(W) Then ;
    cmWinList : WinListDlg;
    cmHelpContents : ShowHelpTopic('AIDE');
    cmHelpIndex : ShowHelpTopic('INDEX');
    cmHelpTopic, cmTopicAt :
      If D > 0 Then ShowHelpWord(WordAt(D, Docs[D].CL, Docs[D].CC)) Else ShowHelpTopic('AIDE');
    cmHelpPrev : HelpBack;
    cmHelpUsing : ShowHelpTopic('UTILISER');
    cmHelpFiles : HelpFiles;
    cmHelpDirectives : ShowHelpTopic('DIRECTIVES');
    cmHelpReserved : ShowHelpTopic('RESERVES');
    cmHelpUnits : ShowHelpTopic('UNITES');
    cmHelpLanguage : ShowHelpTopic('LANGAGE');
    cmHelpErrors : ShowHelpTopic('ERREURS');
    cmAbout : AboutBox;
    cmMenuBar : ExecCmd(MenuLoop(-1, False));
    cmInsertOptions :
      Begin
        BeginCmd;
        If InsStr(D, Docs[D].CL, Docs[D].CC, DirectiveLine, False) Then ;
        UpdModified(D);
      End;
    cmLocalMenu : ;
    cmBrowseSym : BrowseSymbol;
    cmCopyExample : CopyExample;
  Else
    If (Cmd >= cmRecent) And (Cmd < cmRecent + MaxRecent) Then
    Begin
      K := Cmd - cmRecent;
      If K < NRecent Then
      Begin
        N := Recent[K];
        W := RecentL[K];
        If FileExists(N) Then Dummy := OpenFile(N, W)
        Else ErrorBox(Acc('Fichier introuvable : ') + N);
      End;
    End
    Else If (Cmd >= cmTool) And (Cmd < cmTool + MaxTool) Then RunTool(Cmd - cmTool);
  End;
End;

{ ---- souris dans les fenetres ---- }

Function WinAt(X, Y : LongInt) : LongInt;
Var K, W : LongInt;
Begin
  WinAt := -1;
  For K := NZ - 1 DownTo 0 Do
  Begin
    W := ZOrd[K];
    If (X >= Wins[W].X1) And (X <= Wins[W].X2) And (Y >= Wins[W].Y1) And (Y <= Wins[W].Y2) Then
    Begin
      WinAt := W;
      Exit;
    End;
  End;
End;

Procedure CtrlRightAction(W : LongInt);
Begin
  Case MouseCtrlRight Of
    1 : ExecCmd(cmTopicAt);
    2 : ExecCmd(cmGotoCursor);
    3 : ExecCmd(cmToggleBreak);
    4 : ExecCmd(cmEvaluate);
    5 : ExecCmd(cmAddWatch);
  End;
End;

{ clic dans le texte d'une fenetre d'edition }
Procedure EditMouse(W : LongInt; Var E : TEvent);
Var D, L, C, R, K0 : LongInt;
Begin
  D := Wins[W].Doc;
  R := EdRows(W);
  { ascenseur vertical }
  If E.MX = Wins[W].X2 Then
  Begin
    If E.MY = Wins[W].Y1 + 1 Then
    Begin
      If Docs[D].CL > 0 Then Dec(Docs[D].CL);
    End
    Else If E.MY = Wins[W].Y2 - 1 Then
    Begin
      If Docs[D].CL < DN(D) - 1 Then Inc(Docs[D].CL);
    End
    Else If (E.MY > Wins[W].Y1 + 1) And (E.MY < Wins[W].Y2 - 1) Then
    Begin
      Docs[D].CL := ((E.MY - Wins[W].Y1 - 2) * DN(D)) Div MaxI(1, Wins[W].Y2 - Wins[W].Y1 - 3);
      If Docs[D].CL >= DN(D) Then Docs[D].CL := DN(D) - 1;
      Docs[D].TopL := MaxI(0, Docs[D].CL - R Div 2);
    End;
    TrackCursor(W);
    Exit;
  End;
  { ascenseur horizontal }
  If E.MY = Wins[W].Y2 Then
  Begin
    If (E.MX >= Wins[W].X1 + 18) And (E.MX <= Wins[W].X2 - 2) Then
    Begin
      If E.MX = Wins[W].X1 + 18 Then Docs[D].LeftC := MaxI(0, Docs[D].LeftC - 8)
      Else If E.MX = Wins[W].X2 - 2 Then Docs[D].LeftC := MinI(200, Docs[D].LeftC + 8);
      If Docs[D].CC < Docs[D].LeftC Then Docs[D].CC := Docs[D].LeftC;
      If Docs[D].CC >= Docs[D].LeftC + EdCols(W) Then Docs[D].CC := Docs[D].LeftC + EdCols(W) - 1;
    End;
    Exit;
  End;
  L := Docs[D].TopL + E.MY - Wins[W].Y1 - 1;
  C := Docs[D].LeftC + E.MX - Wins[W].X1 - 1;
  If L >= DN(D) Then L := DN(D) - 1;
  If L < 0 Then L := 0;
  If C < 0 Then C := 0;
  If E.What = evMove Then
  Begin
    If (DragW = W) And (DragKind = 1) Then
    Begin
      Docs[D].CL := L; Docs[D].CC := C;
      SetBlock(D, Docs[D].SelAnchorL, Docs[D].SelAnchorC, L, C);
      If Not HasBlock(D) Then Docs[D].BHidden := True;
      TrackCursor(W);
    End;
    Exit;
  End;
  If E.Btn = 2 Then
  Begin
    Docs[D].CL := L; Docs[D].CC := C;
    If CtrlDown(E) Then CtrlRightAction(W)
    Else
    Begin
      K0 := PopupMenu(mnLocal, E.MX, E.MY);
      If K0 > 0 Then ExecCmd(K0);
    End;
    Exit;
  End;
  If ShiftDown(E) Then
  Begin
    If Not Docs[D].SelActive Then
    Begin
      Docs[D].SelAnchorL := Docs[D].CL; Docs[D].SelAnchorC := Docs[D].CC;
      If HasBlock(D) Then
      Begin
        Docs[D].SelAnchorL := Docs[D].BBL; Docs[D].SelAnchorC := Docs[D].BBC;
      End;
    End;
    Docs[D].CL := L; Docs[D].CC := C;
    SetBlock(D, Docs[D].SelAnchorL, Docs[D].SelAnchorC, L, C);
    Docs[D].SelActive := True;
    TrackCursor(W);
    Exit;
  End;
  Docs[D].CL := L; Docs[D].CC := C;
  If E.Dbl Then
  Begin
    EdMarkWord(D);
    TrackCursor(W);
    Exit;
  End;
  Docs[D].SelActive := False;
  If Not OptPersistent Then Docs[D].BHidden := True;
  Docs[D].SelAnchorL := L; Docs[D].SelAnchorC := C;
  DragW := W; DragKind := 1;
  TrackCursor(W);
End;

Procedure WinMouse(Var E : TEvent);
Var W, X, Y, R, I : LongInt;
Begin
  If E.What = evUp Then
  Begin
    DragKind := 0; DragW := -1;
    Exit;
  End;
  If E.What = evMove Then
  Begin
    If DragW < 0 Then Exit;
    W := DragW;
    If Not Wins[W].Used Then Exit;
    Case DragKind Of
      1 : If Wins[W].Kind = wkEdit Then EditMouse(W, E);
      2 :
        Begin
          X := E.MX - DragX; Y := E.MY - DragY;
          If X < 0 Then X := 0;
          If X + Wins[W].X2 - Wins[W].X1 >= ScrW Then X := ScrW - 1 - (Wins[W].X2 - Wins[W].X1);
          If Y < DeskTop Then Y := DeskTop;
          If Y + Wins[W].Y2 - Wins[W].Y1 > DeskBot Then Y := DeskBot - (Wins[W].Y2 - Wins[W].Y1);
          Wins[W].X2 := X + Wins[W].X2 - Wins[W].X1; Wins[W].Y2 := Y + Wins[W].Y2 - Wins[W].Y1;
          Wins[W].X1 := X; Wins[W].Y1 := Y;
        End;
      3 :
        Begin
          If (E.MX - Wins[W].X1 >= 16) And (E.MX < ScrW) Then Wins[W].X2 := E.MX;
          If (E.MY - Wins[W].Y1 >= 4) And (E.MY <= DeskBot) Then Wins[W].Y2 := E.MY;
        End;
    End;
    Exit;
  End;
  { appui }
  W := WinAt(E.MX, E.MY);
  If W < 0 Then Exit;
  If W <> ActiveWin Then
  Begin
    ActivateWin(W);
    { un clic sur le cadre d'une fenetre inactive l'active seulement }
    If (E.MY = Wins[W].Y1) Or (E.MY = Wins[W].Y2) Or (E.MX = Wins[W].X1) Or (E.MX = Wins[W].X2) Then Exit;
  End;
  If E.MY = Wins[W].Y1 Then
  Begin
    If (E.MX >= Wins[W].X1 + 2) And (E.MX <= Wins[W].X1 + 4) Then
    Begin
      If CloseWin(W) Then ;
    End
    Else If (E.MX >= Wins[W].X2 - 4) And (E.MX <= Wins[W].X2 - 2) Then ZoomWin(W)
    Else If E.Dbl Then ZoomWin(W)
    Else If Not Wins[W].Zoomed Then
    Begin
      DragW := W; DragKind := 2;
      DragX := E.MX - Wins[W].X1; DragY := E.MY - Wins[W].Y1;
    End;
    Exit;
  End;
  If (E.MY = Wins[W].Y2) And (E.MX >= Wins[W].X2 - 1) Then
  Begin
    If Wins[W].Zoomed Then ZoomWin(W);
    DragW := W; DragKind := 3;
    Exit;
  End;
  If (E.MX = Wins[W].X1) Or ((E.MY = Wins[W].Y2) And (Wins[W].Kind <> wkEdit)) Then Exit;
  Case Wins[W].Kind Of
    wkEdit : EditMouse(W, E);
    wkHelp :
      If E.MX = Wins[W].X2 Then
      Begin
        R := Wins[W].Y2 - Wins[W].Y1 - 1;
        If E.MY <= Wins[W].Y1 + 1 Then HelpTop := MaxI(0, HelpTop - 1)
        Else If E.MY >= Wins[W].Y2 - 1 Then HelpTop := MinI(MaxI(0, HTopCount[HelpTopic] - R), HelpTop + 1)
        Else HelpTop := MinI(MaxI(0, HTopCount[HelpTopic] - R), HelpTop + R);
      End
      Else If E.Btn = 2 Then
      Begin
        If PopupMenu(mnLocal, E.MX, E.MY) = cmCopyExample Then CopyExample;
      End
      Else HelpClick(W, E);
    wkMsg :
      If E.MX < Wins[W].X2 Then
      Begin
        I := Wins[W].TopL + E.MY - Wins[W].Y1 - 1;
        If I < MsgN Then
        Begin
          Wins[W].Sel := I;
          If E.Dbl Then MsgGo(I);
        End;
      End
      Else If E.MY <= Wins[W].Y1 + 1 Then Wins[W].Sel := MaxI(0, Wins[W].Sel - 1)
      Else Wins[W].Sel := MinI(MsgN - 1, Wins[W].Sel + 1);
    wkWatch :
      Begin
        I := E.MY - Wins[W].Y1 - 1;
        If I < NWatch Then
        Begin
          Wins[W].Sel := I;
          If E.Dbl Then
          Begin
            E.Key := kbEnter;
            WatchWinKey(W, E);
          End;
        End;
      End;
  End;
End;

Procedure StatusClick(Var E : TEvent);
Var K : LongInt; E2 : TEvent;
Begin
  For K := 0 To NSItem - 1 Do
    If (E.MX >= SItemX1[K]) And (E.MX <= SItemX2[K]) Then
    Begin
      E2.What := evKey; E2.Key := SItemKey[K]; E2.Shift := 0; E2.Dbl := False;
      PushEv(E2);
      Exit;
    End;
End;

{ ---- clavier ---- }

{ touches globales ; vrai si traitee }
Function GlobalKey(Var E : TEvent) : Boolean;
Var K, W, I : LongInt; C : Char;
Begin
  GlobalKey := True;
  K := E.Key;
  W := ActiveWin;
  C := AltLetter(K);
  If (C <> #0) And (PrefixKey = #0) Then
  Begin
    If C = 'X' Then ExecCmd(cmQuit)
    Else
    Begin
      For I := 0 To NBar - 1 Do
        If HotOf(MTitle[I]) = C Then
        Begin
          ExecCmd(MenuLoop(I, True));
          Exit;
        End;
      If C = 'S' Then ExecCmd(MenuLoop(2, True))
      Else If C = 'W' Then ExecCmd(MenuLoop(8, True))
      Else GlobalKey := False;
    End;
    Exit;
  End;
  If K = kbF1 Then
  Begin
    If W < 0 Then ShowHelpTopic('AIDE')
    Else
      Case Wins[W].Kind Of
        wkEdit : ShowHelpTopic('TOUCHES');
        wkMsg : ShowHelpTopic('CMD_MESSAGES');
        wkWatch : ShowHelpTopic('CMD_ESPIONS');
        wkHelp : ShowHelpTopic('UTILISER');
      Else
        ShowHelpTopic('AIDE');
      End;
  End
  Else If K = kbShF1 Then ExecCmd(cmHelpIndex)
  Else If K = kbCtF1 Then ExecCmd(cmHelpTopic)
  Else If K = kbAlF1 Then ExecCmd(cmHelpPrev)
  Else If K = kbF2 Then ExecCmd(cmSave)
  Else If K = kbF3 Then ExecCmd(cmOpen)
  Else If K = kbF4 Then ExecCmd(cmGotoCursor)
  Else If K = kbF5 Then ExecCmd(cmZoom)
  Else If K = kbF6 Then ExecCmd(cmNext)
  Else If K = kbShF6 Then ExecCmd(cmPrev)
  Else If K = kbF7 Then ExecCmd(cmTrace)
  Else If K = kbF8 Then ExecCmd(cmStepOver)
  Else If K = kbF9 Then ExecCmd(cmMake)
  Else If (K = kbF10) Or (K = kbCtF10) Then ExecCmd(MenuLoop(-1, False))
  Else If K = kbAlF9 Then ExecCmd(cmCompile)
  Else If K = kbCtF9 Then ExecCmd(cmRun)
  Else If K = kbCtF2 Then ExecCmd(cmReset)
  Else If K = kbCtF3 Then ExecCmd(cmCallStack)
  Else If K = kbCtF4 Then ExecCmd(cmEvaluate)
  Else If K = kbCtF5 Then ExecCmd(cmSizeMove)
  Else If K = kbCtF7 Then ExecCmd(cmAddWatch)
  Else If K = kbCtF8 Then ExecCmd(cmToggleBreak)
  Else If K = kbAlF3 Then ExecCmd(cmClose)
  Else If K = kbAlF5 Then ExecCmd(cmUserScreen)
  Else If K = kbAlF7 Then ExecCmd(cmPrevMsg)
  Else If K = kbAlF8 Then ExecCmd(cmNextMsg)
  Else If K = kbAlF10 Then
  Begin
    If (W >= 0) And (Wins[W].Kind = wkEdit) Then
    Begin
      I := PopupMenu(mnLocal, CurX, CurY + 1);
      If I > 0 Then ExecCmd(I);
    End
    Else If (W >= 0) And (Wins[W].Kind = wkHelp) Then
    Begin
      If PopupMenu(mnLocal, 10, 5) = cmCopyExample Then CopyExample;
    End;
  End
  Else If K = kbAl0 Then ExecCmd(cmWinList)
  Else If (K >= kbAl1) And (K <= kbAl9) Then
  Begin
    I := ((K - kbAl1) Shr 8) + 1;
    For W := 0 To MaxWin - 1 Do
      If Wins[W].Used And (Wins[W].Num = I) Then ActivateWin(W);
  End
  Else If K = kbShF2 Then ExecCmd(cmGrep)
  Else If (K >= kbShF3) And (K <= kbShF10) Then
  Begin
    I := ((K - kbShF3) Shr 8) + 1;
    For W := 0 To NTool - 1 Do
      If ToolKey[W] = I Then
      Begin
        RunTool(W);
        Exit;
      End;
    GlobalKey := False;
  End
  Else GlobalKey := False;
End;

Procedure HandleKey(Var E : TEvent);
Var W : LongInt;
Begin
  { une touche efface les messages de la ligne d'etat et la ligne de
    l'erreur en rouge }
  StatusErr := ''; StatusInfo := '';
  If ActiveDoc > 0 Then Docs[ActiveDoc].ErrLine := -1;
  If PrefixKey = #0 Then
    If GlobalKey(E) Then Exit;
  W := ActiveWin;
  If W < 0 Then
  Begin
    If E.Key = kbEsc Then ;
    Exit;
  End;
  Case Wins[W].Kind Of
    wkEdit : If Not EditKey(W, E) Then ;
    wkHelp : If Not HelpKey(W, E) Then ;
    wkMsg : MsgWinKey(W, E);
    wkWatch : WatchWinKey(W, E);
  Else
    If E.Key = kbEsc Then CloseWinRaw(W);
  End;
End;

Procedure HandleMouse(Var E : TEvent);
Var I, K : LongInt;
Begin
  If (E.What = evDown) And (E.MY = 0) Then
  Begin
    I := -1;
    For K := 0 To NBar - 1 Do
      If (E.MX >= MBarX[K] - 1) And (E.MX <= MBarX[K] + CLen(MTitle[K])) Then I := K;
    If I >= 0 Then ExecCmd(MenuLoop(I, True));
    Exit;
  End;
  If (E.What = evDown) And (E.MY = ScrH - 1) Then
  Begin
    StatusClick(E);
    Exit;
  End;
  If E.What = evDown Then
  Begin
    StatusErr := ''; StatusInfo := '';
  End;
  WinMouse(E);
End;

Procedure Idle;
Begin
  If (RunKind <> 0) And Not ProgramAlive Then
  Begin
    RunKind := 0; RunPid := 0;
  End;
End;

{ ==================================================================== }
{ Partie 19 - Essais (/TEST)                                           }
{ ==================================================================== }
{ TURBO /TEST : essais sans ecran, resultats sur COM1 (console serie) :
  editeur et annulation, blocs, recherche et expressions regulieres,
  remplacement, evaluateur, liens de l'aide, coloration, lecture et
  ecriture d'un fichier, puis compilation d'un petit programme (et son
  execution, sortie comparee), et d'un programme avec une erreur
  volontaire (ligne et colonne verifiees). }

Var
  TestOk, TestBad : LongInt;

Procedure Check(Name : String; Ok : Boolean; Info : String);
Begin
  If Ok Then
  Begin
    Inc(TestOk);
    Log('[OK]    ' + Name);
  End
  Else
  Begin
    Inc(TestBad);
    Log('[ECHEC] ' + Name + ' : ' + Info);
  End;
End;

Function DocText(D : LongInt) : String;
Var K : LongInt; S : String;
Begin
  S := '';
  For K := 0 To DN(D) - 1 Do
  Begin
    If K > 0 Then S := S + '|';
    S := S + DLine(D, K);
  End;
  DocText := Copy(S, 1, 255);
End;

Procedure SetDocText(D : LongInt; Lines : String);
Var P : LongInt;
Begin
  TxClear(Docs[D].T);
  Lines := Lines + '|';
  While Lines <> '' Do
  Begin
    P := Pos('|', Lines);
    TxAdd(Docs[D].T, Copy(Lines, 1, P - 1));
    Delete(Lines, 1, P);
  End;
  UndoClear(D);
  Docs[D].CL := 0; Docs[D].CC := 0;
  Docs[D].BHidden := True;
  StValid[D] := 0;
End;

Procedure TestEditor;
Var D, W, K, N, FL, FC, Len, St : LongInt; S, R : String; Ok : Boolean; E : TEvent; T : TText;
Begin
  D := NewDoc;
  W := WinOfDoc(D);
  Check('Nouveau document', (D > 0) And (W >= 0) And (Docs[D].NoName = 'NONAME00.PAS'), Docs[D].NoName);
  { frappe }
  For K := 1 To 5 Do EdTypeChar(D, 'abcde'[K]);
  EdEnter(D);
  For K := 1 To 3 Do EdTypeChar(D, 'xyz'[K]);
  Check('Frappe et Entree', DocText(D) = 'abcde|xyz', DocText(D));
  Check('Document modifie', Docs[D].Modified, '');
  { annuler / refaire }
  Ok := DoUndo(D);
  Check('Annuler la frappe', DocText(D) = 'abcde|', DocText(D));
  Ok := DoUndo(D);
  Check('Annuler Entree', DocText(D) = 'abcde', DocText(D));
  Ok := DoRedo(D) And DoRedo(D);
  Check('Refaire', DocText(D) = 'abcde|xyz', DocText(D));
  { retour arriere en debut de ligne : jonction }
  Docs[D].CL := 1; Docs[D].CC := 0;
  EdBackspace(D);
  Check('Retour arriere (jonction)', (DocText(D) = 'abcdexyz') And (Docs[D].CC = 5), DocText(D));
  { indentation automatique }
  SetDocText(D, '  begin');
  Docs[D].CL := 0; Docs[D].CC := 7;
  OptAutoIndent := True;
  EdEnter(D);
  Check('Indentation automatique', (DocText(D) = '  begin|') And (Docs[D].CC = 2), DocText(D) + ' col ' + IStr(Docs[D].CC));
  { blocs : Ctrl+K B / K, copie au curseur, suppression }
  SetDocText(D, 'un deux trois|quatre');
  SetBlock(D, 0, 3, 0, 7);
  Docs[D].CL := 1; Docs[D].CC := 6;
  EdCopyBlock(D);
  Check('Ctrl+K C (copier le bloc)', DocText(D) = 'un deux trois|quatredeux', DocText(D));
  SetBlock(D, 0, 0, 0, 3);
  Ok := EdDelBlock(D);
  Check('Ctrl+K Y (supprimer le bloc)', DocText(D) = 'deux trois|quatredeux', DocText(D));
  { presse-papiers }
  SetBlock(D, 0, 0, 0, 4);
  EdCopy(D);
  Docs[D].CL := 1; Docs[D].CC := 0;
  Docs[D].BHidden := True;
  EdPaste(D);
  Check('Copier / coller', DocText(D) = 'deux trois|deuxquatredeux', DocText(D));
  { deplacement du bloc }
  SetDocText(D, 'AAA BBB CCC');
  SetBlock(D, 0, 0, 0, 4);
  Docs[D].CL := 0; Docs[D].CC := 11;
  EdMoveBlock(D);
  Check('Ctrl+K V (deplacer le bloc)', DocText(D) = 'BBB CCCAAA ', DocText(D));
  { indentation de bloc }
  SetDocText(D, 'a|b|c');
  SetBlock(D, 0, 0, 2, 1);
  EdIndentBlock(D, 1);
  Check('Ctrl+K I (decaler)', DocText(D) = ' a| b| c', DocText(D));
  { touches WordStar }
  SetDocText(D, 'mot1 mot2 mot3');
  E.What := evKey; E.Shift := 0; E.Dbl := False;
  E.Key := 6;  { Ctrl+F : mot suivant }
  Dummy := Ord(EditKey(W, E));
  Check('Ctrl+F (mot suivant)', Docs[D].CC = 5, 'colonne ' + IStr(Docs[D].CC));
  E.Key := 11; Dummy := Ord(EditKey(W, E));
  E.Key := Ord('T'); Dummy := Ord(EditKey(W, E));
  Check('Ctrl+K T (marquer le mot)', HasBlock(D) And (Docs[D].BBC = 5) And (Docs[D].BEC = 9), IStr(Docs[D].BBC) + '-' + IStr(Docs[D].BEC));
  E.Key := 25; Dummy := Ord(EditKey(W, E));
  Check('Ctrl+Y (supprimer la ligne)', DocText(D) = '', DocText(D));
  Ok := DoUndo(D);
  Check('Annuler Ctrl+Y', DocText(D) = 'mot1 mot2 mot3', DocText(D));
  { recherche }
  SetDocText(D, 'Begin|  WriteLn(x);|  writeln(xy);|End.');
  FindStr := 'writeln'; FindCase := False; FindWhole := False; FindRegex := False; FindBack := False;
  FindBlock := False; FindEntire := False;
  Check('Chercher (sans la casse)', SearchDoc(D, 0, 0, False, FL, FC, Len) And (FL = 1) And (FC = 2), IStr(FL) + ':' + IStr(FC));
  FindCase := True;
  Check('Chercher (avec la casse)', SearchDoc(D, 0, 0, False, FL, FC, Len) And (FL = 2), IStr(FL));
  FindCase := False; FindStr := 'x'; FindWhole := True;
  Check('Mots entiers', SearchDoc(D, 1, 11, False, FL, FC, Len) = False, IStr(FL) + ':' + IStr(FC));
  FindWhole := False;
  Check('Chercher en arriere', SearchDoc(D, 3, 0, True, FL, FC, Len) And (FL = 2) And (FC = 10), IStr(FL) + ':' + IStr(FC));
  FindRegex := True; FindStr := '^ *[a-z]+\(x+\);$';
  Ok := RxCompile(FindStr, True);
  Check('Expression reguliere (compilation)', Ok, RxErr);
  Check('Expression reguliere (recherche)', SearchDoc(D, 0, 0, False, FL, FC, Len) And (FL = 1) And (Len = 13),
        IStr(FL) + ':' + IStr(FC) + ' long ' + IStr(Len));
  Ok := RxCompile('[0-9]+', True);
  Check('Expression reguliere [0-9]+', (RxFind('abc 1234 x', 1, Len) = 5) And (Len = 4), IStr(Len));
  Ok := RxCompile('a.c', True);
  Check('Expression reguliere a.c', RxFind('xxABCxx', 1, Len) = 3, '');
  Ok := Not RxCompile('[abc', True);
  Check('Expression reguliere incorrecte', Ok, '');
  FindRegex := False;
  { remplacer tout }
  SetDocText(D, 'a := a + 1;|b := a;');
  FindStr := 'a'; ReplStr := 'alpha'; FindWhole := True; FindPrompt := False; FindEntire := True;
  LastSearch := 2;
  Docs[D].CL := 0; Docs[D].CC := 0;
  { Tout changer : boucle de DoReplace sans la boite }
  N := 0;
  While SearchDoc(D, Docs[D].CL, Docs[D].CC, False, FL, FC, Len) Do
  Begin
    If DelText(D, FL, FC, FL, FC + Len) Then If InsStr(D, FL, FC, ReplStr, False) Then Inc(N);
    Docs[D].CL := FL; Docs[D].CC := FC + Length(ReplStr);
  End;
  Check('Remplacer tout (mots entiers)', (N = 3) And (DocText(D) = 'alpha := alpha + 1;|b := alpha;'), DocText(D));
  FindWhole := False;
  { coloration syntaxique }
  St := 0;
  ColorLine('Begin { c } x := ''s''; End;', St);
  Check('Coloration (mot reserve, commentaire, chaine)', (LAttr[1] = Pal[clSynReserved]) And (LAttr[7] = Pal[clSynComment]) And
        (LAttr[18] = Pal[clSynString]) And (St = 0), IStr(LAttr[1]) + ' ' + IStr(LAttr[7]) + ' ' + IStr(LAttr[18]));
  St := 0;
  ColorLine('x := 1; { ouvert', St);
  Check('Coloration (commentaire sur plusieurs lignes)', St = 1, IStr(St));
  { tabulations }
  Check('Tabulations developpees', ExpandTabs('a'#9'b', 8) = 'a       b', ExpandTabs('a'#9'b', 8));
  Check('Remplissage optimal', CompressLead('                x', 8) = #9#9'x', '');
  { lecture et ecriture }
  SetDocText(D, 'ligne 1||ligne 3');
  Docs[D].FileName := TempDir + 'TURBO$$T.PAS';
  OptUseTabs := False; OptBackup := False;
  Ok := DocSave(D);
  TxInit(T);
  K := LoadText(TempDir + 'TURBO$$T.PAS', T);
  Check('Enregistrer puis relire', Ok And (K = 0) And (T.N = 3) And (TxGet(T, 2) = 'ligne 3'), IStr(T.N));
  TxClear(T);
  EraseFile(TempDir + 'TURBO$$T.PAS');
  Docs[D].Modified := False;
  Ok := CloseWin(W);
  Check('Fermer la fenetre', Ok And Not Docs[D].Used, '');
End;

Procedure TestEvaluator;
Var Ok : Boolean; R : String; D, W : LongInt;
Begin
  R := Evaluate('($FF + 1) * 2', Ok);
  Check('Evaluer ($FF + 1) * 2', Ok And (R = '512'), R);
  R := Evaluate('Chr(65) + ''BC''', Ok);
  Check('Evaluer Chr(65) + ''BC''', Ok And (R = '''ABC'''), R);
  R := Evaluate('Sqrt(16)', Ok);
  Check('Evaluer Sqrt(16)', Ok And (R = '4.0'), R);
  R := Evaluate('17 Div 5 + 17 Mod 5', Ok);
  Check('Evaluer Div et Mod', Ok And (R = '5'), R);
  R := Evaluate('(3 > 2) And Not False', Ok);
  Check('Evaluer booleens', Ok And (R = 'True'), R);
  R := Evaluate('255,H', Ok);
  Check('Evaluer ,H', Ok And (R = '$FF'), R);
  R := Evaluate('10 Div 0', Ok);
  Check('Division par zero signalee', Not Ok, R);
  R := Evaluate('1.0E200 * 1.0E200', Ok);
  Check('Debordement reel signale', Not Ok, R);
  R := Evaluate('Compteur + 1', Ok);
  Check('Variable inconnue signalee', Not Ok, R);
  R := Evaluate('SizeOf(LongInt) + High(Byte)', Ok);
  Check('Evaluer SizeOf et High', Ok And (R = '259'), R);
  { constante du source actif }
  D := NewDoc;
  W := WinOfDoc(D);
  SetDocText(D, 'Program X;|Const|  Taille = 40;|  Double = Taille * 2;|Begin|End.');
  R := Evaluate('Double + 1', Ok);
  Check('Evaluer une constante du source', Ok And (R = '81'), R);
  Docs[D].Modified := False;
  Dummy := Ord(CloseWin(W));
End;

Procedure TestHelp;
Var T, K, Bad, N : LongInt; Miss : String;
Begin
  Bad := 0; N := 0; Miss := '';
  For T := 0 To NTopic - 1 Do
  Begin
    HelpTopic := T;
    CollectLinks;
    For K := 0 To NHLink - 1 Do
    Begin
      Inc(N);
      If FindTopic(HLinkId[K]) < 0 Then
      Begin
        Inc(Bad);
        If Length(Miss) < 150 Then Miss := Miss + HTopId[T] + '->' + HLinkId[K] + ' ';
      End;
    End;
  End;
  HelpTopic := -1;
  Check('Aide : ' + IStr(NTopic) + ' rubriques, ' + IStr(N) + ' liens valides', Bad = 0, IStr(Bad) + ' lien(s) absent(s) : ' + Miss);
  Bad := 0;
  For K := 0 To NMI - 1 Do
    If (MIHelp[K] <> '') And (FindTopic(MIHelp[K]) < 0) Then
    Begin
      Inc(Bad);
      Log('  rubrique du menu absente : ' + MIHelp[K]);
    End;
  Check('Aide : rubriques des menus', Bad = 0, '');
  Check('Ctrl+F1 sur WriteLn', FindTopic('WRITELN') >= 0, '');
  Check('Ctrl+F1 sur Until (mot-cle)', FindTopic('UNTIL') >= 0, '');
End;

Procedure WriteTestFile(N, Lines : String);
Var F : Text; P : LongInt;
Begin
  Assign(F, N);
  {$I-} Rewrite(F); {$I+}
  If IOResult <> 0 Then Exit;
  Lines := Lines + '|';
  While Lines <> '' Do
  Begin
    P := Pos('|', Lines);
    WriteLn(F, Copy(Lines, 1, P - 1));
    Delete(Lines, 1, P);
  End;
  Close(F);
End;

Function FileText(N : String) : String;
Var F : Text; S, R : String;
Begin
  R := '';
  Assign(F, N);
  {$I-} Reset(F); {$I+}
  If IOResult = 0 Then
  Begin
    While Not EOF(F) Do
    Begin
      ReadLn(F, S);
      If R <> '' Then R := R + '|';
      R := Copy(R + S, 1, 200);
    End;
    Close(F);
  End;
  FileText := R;
End;

Procedure TestCompile;
Var Src, Src2 : String; D, W, Rc, Code : LongInt; Ok : Boolean;
Begin
  Log('Compilateur : ' + CompilerPath);
  If Not FileExists(CompilerPath) Then
  Begin
    Check('Compilateur present', False, CompilerPath);
    Exit;
  End;
  { programme correct, ouvert dans l'editeur (non enregistre ensuite) }
  Src := TempDir + 'TURBOT1.PAS';
  WriteTestFile(Src, 'Program TurboT1;|Var I, S : LongInt;|Begin|  S := 0;|  For I := 1 To 10 Do S := S + I;|' +
                     '  WriteLn(''Somme='', S);|End.');
  D := OpenFile(Src, 0);
  Check('Ouvrir le source d''essai', D > 0, Src);
  If D <= 0 Then Exit;
  W := WinOfDoc(D);
  { modification dans l'editeur seulement : c'est elle qui est compilee }
  Docs[D].CL := 4; Docs[D].CC := 32;
  EdTypeChar(D, '*');
  EdTypeChar(D, '2');
  Check('Source modifie dans l''editeur', Pos('I*2;', DLine(D, 4)) > 0, DLine(D, 4));
  ActivateWin(W);
  Ok := DoCompile;
  Check('Compiler un programme correct', Ok And LastOk And FileExists(LastExe),
        LastErrText + ' (ligne ' + IStr(LastErrLine) + ')');
  If Ok Then
  Begin
    Check('Lignes analysees (sans la ligne des directives)', MaxI(0, LastLines - DirOffset) = 7, IStr(LastLines));
    SetArgs(LastExe, '');
    Code := RunCapture(LastExe, TempDir + 'TURBO$$$.RUN', False, Rc);
    Check('Executer le programme (sortie)', (Code = 0) And (FileText(TempDir + 'TURBO$$$.RUN') = 'Somme=110'),
          'code ' + IStr(Code) + ' sortie "' + FileText(TempDir + 'TURBO$$$.RUN') + '"');
    EraseFile(TempDir + 'TURBO$$$.RUN');
    Check('Make : programme a jour', UpToDate(Src, D, False), '');
    EdTypeChar(D, ' ');
    Check('Make : modification detectee', Not UpToDate(Src, D, False), '');
    EraseFile(LastExe);
  End;
  Docs[D].Modified := False;
  Dummy := Ord(CloseWin(W));
  { Grep : lignes FICHIER:LIGNE:texte dans la fenetre Messages }
  If (GrepPath <> '') And (UpStr(NameOf(GrepPath)) = 'GREP.EXE') Then
  Begin
    SetArgs(GrepPath, '-n -H -i somme ' + Src);
    Code := RunCapture(GrepPath, TempDir + 'TURBO$$$.GRP', False, Rc);
    CaptureToMessages(TempDir + 'TURBO$$$.GRP', 'Grep');
    Check('Grep : ligne trouvee dans Messages', (MsgN >= 2) And (MsgLine[1] = 6) And (UpStr(MsgFile[1]) = UpStr(Src)),
          IStr(MsgN) + ' message(s), ' + Copy(MsgText[MsgN - 1], 1, 60));
  End;
  EraseFile(Src);
  { programme avec une erreur volontaire : identificateur inconnu ligne 4 }
  Src2 := TempDir + 'TURBOT2.PAS';
  WriteTestFile(Src2, 'Program TurboT2;|Var I : LongInt;|Begin|  I := Inconnu + 1;|  WriteLn(I);|End.');
  D := OpenFile(Src2, 0);
  If D <= 0 Then Exit;
  W := WinOfDoc(D);
  ActivateWin(W);
  Ok := DoCompile;
  Check('Erreur detectee', (Not Ok) And (LastErrs > 0), LastErrText);
  Check('Ligne de l''erreur (4)', LastErrLine = 4, IStr(LastErrLine));
  Check('Colonne de l''erreur (8)', LastErrCol + 1 = 8, IStr(LastErrCol + 1));
  Check('Curseur sur l''erreur', (ActiveDoc = D) And (Docs[D].CL = 3) And (Docs[D].CC = 7) And (Docs[D].ErrLine = 3),
        IStr(Docs[D].CL + 1) + ':' + IStr(Docs[D].CC + 1));
  Check('Message en rouge sur la ligne d''etat', StatusErr <> '', StatusErr);
  Log('  message : ' + StatusErr);
  Docs[D].Modified := False;
  Dummy := Ord(CloseWin(W));
  EraseFile(Src2);
End;

{ cible macOS (demande 242) : -CMACOS64 donne un Mach-O 64 bits x86-64
  (FEEDFACFh, 01000007h, MH_EXECUTE) sans extension }
Procedure TestCibleMac;
Var Old, Got : LongInt; Okb : Boolean; P : String; F : File; Hd : Array[0..15] Of Byte;
Begin
  P := TempDir + 'TURBOTM.PAS';
  WriteTestFile(P, 'Program TurboTM;|Begin|  {$IFDEF DARWIN} WriteLn(''macOS''); {$ENDIF}|End.');
  Old := TargetKind;
  TargetKind := 5;
  Okb := CompileFile(P, -1, False);
  Check('Cible macOS 64 bits : compilation', Okb And LastOk And FileExists(LastExe) And
        (Pos('.', NameOf(LastExe)) = 0), LastErrText + ' ' + LastExe);
  If Okb Then
  Begin
    FillChar(Hd, SizeOf(Hd), 0);
    Got := 0;
    Assign(F, LastExe);
    FileMode := 0;
    {$I-} Reset(F, 1); {$I+}
    FileMode := 2;
    If IOResult = 0 Then
    Begin
      {$I-} BlockRead(F, Hd, 16, Got); {$I+}
      Close(F);
    End;
    Check('Cible macOS 64 bits : en-tete Mach-O', (Got = 16) And (Hd[0] = $CF) And (Hd[1] = $FA) And
          (Hd[2] = $ED) And (Hd[3] = $FE) And (Hd[4] = 7) And (Hd[7] = 1) And (Hd[12] = 2),
          IStr(Hd[0]) + ' ' + IStr(Hd[4]) + ' ' + IStr(Hd[12]));
    EraseFile(LastExe);
  End;
  TargetKind := Old;
  EraseFile(P);
End;

{ cible macOS ARM (demande 253) : -CMACOSARM64 donne un Mach-O 64 bits
  arm64 (FEEDFACFh, 0100000Ch, MH_EXECUTE, MH_PIE) sans extension }
Procedure TestCibleMacArm;
Var Old, Got : LongInt; Okb : Boolean; P : String; F : File; Hd : Array[0..31] Of Byte;
Begin
  P := TempDir + 'TURBOTA.PAS';
  WriteTestFile(P, 'Program TurboTA;|Begin|  {$IFDEF CPUAARCH64} WriteLn(''macOS arm64''); {$ENDIF}|End.');
  Old := TargetKind;
  TargetKind := 6;
  Okb := CompileFile(P, -1, False);
  Check('Cible macOS ARM : compilation', Okb And LastOk And FileExists(LastExe) And
        (Pos('.', NameOf(LastExe)) = 0), LastErrText + ' ' + LastExe);
  If Okb Then
  Begin
    FillChar(Hd, SizeOf(Hd), 0);
    Got := 0;
    Assign(F, LastExe);
    FileMode := 0;
    {$I-} Reset(F, 1); {$I+}
    FileMode := 2;
    If IOResult = 0 Then
    Begin
      {$I-} BlockRead(F, Hd, 32, Got); {$I+}
      Close(F);
    End;
    Check('Cible macOS ARM : en-tete Mach-O arm64', (Got = 32) And (Hd[0] = $CF) And (Hd[1] = $FA) And
          (Hd[2] = $ED) And (Hd[3] = $FE) And (Hd[4] = $0C) And (Hd[7] = 1) And (Hd[12] = 2) And (Hd[26] = $20),
          IStr(Hd[0]) + ' ' + IStr(Hd[4]) + ' ' + IStr(Hd[12]) + ' ' + IStr(Hd[26]));
    EraseFile(LastExe);
  End;
  TargetKind := Old;
  EraseFile(P);
End;

Procedure RunTests;
Begin
  TestOk := 0; TestBad := 0;
  Log('');
  Log('=== Zero Turbo Pascal ' + Version + ' : essais (/TEST) ===');
  Log('Repertoire temporaire : ' + TempDir);
  TestEditor;
  TestEvaluator;
  TestHelp;
  TestCompile;
  TestCibleMac;
  TestCibleMacArm;
  Log('=== TURBO TEST : ' + IStr(TestOk) + ' reussi(s), ' + IStr(TestBad) + ' echec(s) ===');
End;

{ ==================================================================== }
{ Programme principal                                                  }
{ ==================================================================== }

Procedure InitDefaults;
Var K : LongInt;
Begin
  For K := 0 To NCol - 1 Do Pal[K] := DefPal[K];
  OptInsert := True; OptAutoIndent := True; OptUseTabs := False; OptOptimalFill := True;
  OptBackUnindent := True; OptCursorTabs := False; OptGroupUndo := True; OptPersistent := True;
  OptSyntax := True; OptBackup := True; OptTabSize := 8;
  OptHiExt := '*.PAS;*.INC;*.DPR;*.PP';
  FindCase := False; FindWhole := False; FindRegex := False; FindBack := False; FindBlock := False;
  FindEntire := False; FindPrompt := True;
  SwR := False; SwS := True; SwI := True; SwQ := False; SwB := False; SwX := True; SwV := True;
  SwT := False; SwP := False; SwA := True; SwN := False; SwG := False; SwE := True; SwL := True;
  SwD := True; SwH := False;
  TPVer := 0; TargetKind := 0; CondDefs := '';
  OptDebugInfo := False;
  StackSize := 262144; HeapMin := 0; HeapMax := 655360;
  MapKind := 0; LinkDisk := False; DbgIntegrated := False; DbgSwap := 1;
  DirExe := ''; DirInc := ''; DirUnit := ''; DirObj := '';
  RunParams := ''; PrimaryFile := ''; DestMemory := False;
  GrepArgs := '-n -H -i $WORD *.PAS';
  NTool := 0;
  PrefSaveEditor := True; PrefSaveEnv := False; PrefSaveDesk := False; PrefDeskFile := 1; PrefAbout := False;
  MouseCtrlRight := 1; MouseReverse := False; DblSpeed := 500;
  PrnDest := 0; PrnFile := '';
  NRecent := 0; NFindHist := 0;
  HelpWin := -1; HelpTopic := -1; HelpHistN := 0;
  DragW := -1; DragKind := 0;
  LineSaveD := -1;
  RunKind := 0; RunPid := 0; DbgSym := 'Main';
  NoNameCnt := 0;
  OpenMask := '*.PAS';
End;

{ TURBO /? : aide de la ligne de commande en texte, sans ouvrir l'EDI
  (demande 211) ; une option inconnue est refusee de la meme facon }
Procedure CliHelp;
Begin
  WriteLn('TURBO - Zero Turbo Pascal : EDI en mode texte fa'#135'on Turbo Pascal 7');
  WriteLn('        (compilateur OS2PC)');
  WriteLn;
  WriteLn('Syntaxe : TURBO [fichier...] [/TEST] [/?]');
  WriteLn;
  WriteLn('  fichier   source ouvert dans une fen'#136'tre d'''#130'dition ; .PAS est ajout'#130' si le');
  WriteLn('            nom n''a pas d''extension et n''existe pas tel quel');
  WriteLn('  /TEST     essais automatiques (r'#130'sultats sur le port s'#130'rie COM1), puis fin');
  WriteLn('  /?        cette aide (aussi /H, /AIDE) sans ouvrir l''EDI');
  WriteLn;
  WriteLn('Sans fichier, le bureau de la session pr'#130'c'#130'dente est rouvert (case Bureau');
  WriteLn('de Options, Environnement, Pr'#130'f'#130'rences), sinon une fen'#136'tre vide.');
  WriteLn('Configuration : TURBO.TP du r'#130'pertoire courant, sinon celui de TURBO.EXE.');
  WriteLn('Compilateur   : OS2PC.EXE du r'#130'pertoire de TURBO.EXE, sinon C:\OS2PC.EXE.');
  WriteLn('Dans l''EDI : F1 aide, F10 menus, Ctrl+F9 compiler et ex'#130'cuter, Alt+X quitter.');
  WriteLn;
  WriteLn('Exemples : TURBO   TURBO HELLO   TURBO C:\PASCAL\DEMO.PAS UNITE.PAS');
End;

Procedure CliArgs;
Var K : LongInt; S : String;
Begin
  For K := 1 To ParamCount Do
  Begin
    S := UpStr(ParamStr(K));
    If (S = '/?') Or (S = '-?') Or (S = '/H') Or (S = '-H') Or (S = '/AIDE') Or (S = '/HELP') Or (S = '--HELP') Then
    Begin
      CliHelp;
      Halt(0);
    End;
  End;
  For K := 1 To ParamCount Do
  Begin
    S := UpStr(ParamStr(K));
    If (S <> '') And (S[1] = '/') And (S <> '/TEST') Then
    Begin
      WriteLn('TURBO : option inconnue : ' + ParamStr(K) + ' (TURBO /? pour l''aide).');
      Halt(1);
    End;
  End;
End;

Var
  Mi : Array[0..17] Of Word;
  Ev0 : TEvent;
  ArgI, NArgs, D0 : LongInt;
  A0 : String;
  HasFile : Boolean;

BEGIN
  CliArgs;
  FileMode := 2;
  TestMode := False;
  For ArgI := 1 To ParamCount Do
    If UpStr(ParamStr(ArgI)) = '/TEST' Then TestMode := True;
  InitDefaults;
  { repertoires }
  ExeDir := DirOf(FullPath(ParamStr(0)));
  StartDir := AddSlash(CurDir);
  WorkDir := StartDir;
  If Not CanWrite(WorkDir) Then
    If CanWrite('D:\') Then WorkDir := 'D:\'
    Else If CanWrite('C:\') Then WorkDir := 'C:\';
  TempDir := GetEnv('TMP');
  If TempDir = '' Then TempDir := GetEnv('TEMP');
  If (TempDir = '') Or Not DirExists(TempDir) Or Not CanWrite(TempDir) Then TempDir := WorkDir;
  TempDir := AddSlash(TempDir);
  DlgDir := StartDir;
  CompilerPath := ExeDir + 'OS2PC.EXE';
  If Not FileExists(CompilerPath) Then CompilerPath := 'C:\OS2PC.EXE';
  { ecran : VioGetMode (80 x 25 ; dans une session SSH, la taille de la
    fenetre du client, demande 258) }
  ScrW := 80; ScrH := 25;
  FillChar(Mi, SizeOf(Mi), 0);
  Mi[0] := 12;
  If VioGetMode(LongInt(@Mi), 0) = 0 Then
  Begin
    If (Mi[2] >= 80) And (Mi[2] <= MaxCols) Then ScrW := Mi[2];
    If (Mi[3] >= 25) And (Mi[3] <= MaxRows) Then ScrH := Mi[3];
  End;
  MySes := KSes(1, 0, 0);
  Hcon := 0; HconT := 0; MouH := 0; ConMouAtt := 0; ConKbd := 0;
  BuildMenus;
  BuildHelp;
  { presse-papiers : document 0 }
  DocInit(0);
  StValid[0] := 0;
  { configuration : repertoire courant, puis celui de TURBO.EXE }
  CfgFile := '';
  If Not TestMode Then
  Begin
    If LoadConfig(StartDir + 'TURBO.TP') Then CfgFile := StartDir + 'TURBO.TP'
    Else If LoadConfig(ExeDir + 'TURBO.TP') Then CfgFile := ExeDir + 'TURBO.TP';
  End;
  { progression d'OS2PC (-PRG) }
  PrgMem := 0;
  If DosAllocSharedMem(LongInt(@PrgMem), Z('\SHAREMEM\OS2PC.PRG'), 4096, $13) <> 0 Then
    If DosGetNamedSharedMem(LongInt(@PrgMem), Z('\SHAREMEM\OS2PC.PRG'), 3) <> 0 Then PrgMem := 0;
  If TestMode Then
  Begin
    RunTests;
    Halt(TestBad);
  End;
  { ecran d'avant (Alt+F5 avant toute execution) }
  SaveUserScreen;
  Invalidate;
  HasFile := False;
  NArgs := 0;
  For ArgI := 1 To ParamCount Do
  Begin
    A0 := ParamStr(ArgI);
    If (A0 <> '') And (A0[1] <> '/') Then
    Begin
      HasFile := True;
      If (Pos('.', NameOf(A0)) = 0) And Not FileExists(A0) Then A0 := A0 + '.PAS';
      D0 := OpenFile(A0, 0);
      Inc(NArgs);
    End;
  End;
  If (Not HasFile) And PrefSaveDesk Then LoadDesktop;
  If TopEditWin < 0 Then Dummy := NewDoc;
  If PrefAbout Then
  Begin
    DrawAll;
    Flush;
    AboutBox;
  End;
  Quit := False;
  Repeat
    DrawAll;
    Flush;
    GetEvent(Ev0);
    Case Ev0.What Of
      evKey : HandleKey(Ev0);
      evDown, evMove, evUp : HandleMouse(Ev0);
    End;
  Until Quit;
  { fin : configuration, bureau, fichiers temporaires, ecran d'origine }
  If PrefSaveEnv Then
  Begin
    If CfgFile = '' Then CfgFile := StartDir + 'TURBO.TP';
    If SaveConfig(CfgFile) Then ;
  End;
  If PrefSaveDesk Then SaveDesktop;
  If ProgramAlive And (RunKind = 2) Then If KillTree(RunPid) Then ;
  For ArgI := 0 To NMemTmp - 1 Do
  Begin
    EraseFile(MemTmpFiles[ArgI]);
    EraseFile(ChangeExt(MemTmpFiles[ArgI], '.MAP'));
  End;
  ReleaseMouse;
  ShowUserScreen;
END.
