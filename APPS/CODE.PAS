{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: CODE - Vitrine Studio Code, editeur de code a la maniere de
                Visual Studio Code (barre d'activite, explorateur, recherche,
                controle de code source, terminal integre, palette de
                commandes, memes parametres de ligne de commande que "code",
                panneau de clavardage avec ZeroCode), avec les menus et
                l'apparence d'OS/2 Warp.
}

Program Code;

{$R-,S-,I-}

{ Compilation : OS2PC APPS\CODE.PAS CODE.EXE

  Vitrine Studio Code est un editeur de code pour le Presentation Manager
  d'OS2-Zero organise comme Visual Studio Code, mais avec l'apparence
  d'OS/2 Warp 3 (menus deroulants a mnemoniques, panneaux gris en relief,
  selection bleu fonce, 16 couleurs) et son propre nom. Il reprend la
  charpente des EDI d'OS2-Zero (APPS/CSDEV.PAS, APPS/CPPDEV.PAS) : document
  en lignes dans un bloc DosAllocMem, annuler/retablir par journal,
  lancement asynchrone des outils (DosExecPgm EXEC_ASYNCRESULT, sortie
  redirigee dans un fichier, minuterie), execution dans une session OS/2
  en fenetre ; le code utile est recopie ici (un programme = un fichier).

  Disposition de la fenetre (tout est dessine dans la zone client, une
  seule fenetre de PM) :
  - barre d'activite a gauche (colonne d'icones dessinees : Explorateur,
    Rechercher, Controle de code source, Executer, Extensions ; Gerer en
    bas) ;
  - barre laterale (Ctrl+B) : la vue choisie ;
  - zone des editeurs : un ou deux groupes (Ctrl+\ fractionne a droite,
    Affichage -> Disposition de l'editeur -> Fractionner en bas), onglets
    a la maniere des carnets d'OS/2, onglet d'apercu (nom entre crochets
    obliques tant qu'il n'est pas modifie ou double-clique), point de
    modification (o) ; editeur avec numeros de ligne, ligne courante,
    accolade correspondante, guides de retrait, pliage selon le retrait,
    retour a la ligne (Alt+Z), zoom (Ctrl+= / Ctrl+-) ;
  - panneau inferieur (Ctrl+J) : PROBLEMES, SORTIE, TERMINAL ;
  - barre d'etat : branche Git, erreurs et avertissements, ligne et
    colonne, selection, espaces ou tabulations, encodage, fin de ligne,
    mode de langage (un clic sur un champ ouvre son choix).

  Fenetres superposees dessinees dans la zone client : l'entree rapide
  (Ctrl+P fichiers ; ":" ligne, "@" symboles, ">" palette de commandes ;
  Ctrl+Maj+P ou F1 palette ; Ctrl+Maj+O symboles ; choix du langage, de
  l'encodage, de la fin de ligne, de la branche, de la tache) et le
  widget Rechercher / Remplacer de l'editeur (Ctrl+F, Ctrl+H).

  Terminal integre : un vrai terminal interactif. Le noyau d'OS2-Zero
  offre des pseudo-terminaux (KrnSesCtl 25 a 29, ceux de SSHSRV) : une
  session CMD.EXE dont la console est traduite en sequences ANSI (UTF-8)
  et dont le clavier recoit des octets. Vitrine Studio Code lit ces octets
  a la minuterie, les interprete (petit emulateur : CR, LF, BS, ESC[nA,
  ESC[nC, ESC[H, ESC[2J, ESC[K, couleurs ESC[..m) dans une memoire de 600
  lignes de 80 colonnes, et envoie les touches tapees dans le panneau. Le
  noyau a quatre pseudo-terminaux en tout : au-dela (ou s'ils manquent),
  le terminal passe en mode "une commande a la fois" (CMD /C commande,
  sortie redirigee dans un fichier lu au fur et a mesure). Les taches
  (tasks.json), la compilation (Ctrl+F5) et les commandes Git ont leur
  propre terminal "Tache" : programme lance en asynchrone, sortie lue au
  fur et a mesure dans un fichier, code de retour connu a la fin, lignes
  analysees pour le panneau PROBLEMES.

  Outils appeles (cherches a cote de CODE.EXE, dans C:\ puis dans le
  PATH) : CSC.EXE (Zero C#, .cs), CPPC.EXE (.cpp .cc .cxx .c), OS2PC.EXE
  (.pas .pp .dpr), MODULA2C.EXE (.mod), ADAC.EXE (.adb .ada), OBERONC.EXE
  (.obn .ob2), F77C.EXE (.f .for .f77 .f90), COBOLC.EXE (.cbl .cob),
  PYTHON3.EXE (.py), NODE.EXE (.js .mjs .cjs), TSC.EXE --platform os2
  (.ts), RUBYC.EXE (.rb), RUSTC.EXE (.rs), PL1C.EXE (.pli .pl1), PERL.EXE
  (.pl .t), WEBSRV.EXE /PSP (.php), QBASIC.EXE /RUN (.bas),
  PMREXX.EXE (.rex .rexx), CMD.EXE /C (.cmd .bat), GIT.EXE (Zero Git) pour
  le controle de code source, EXPLORER.EXE pour Reveler dans
  l'Explorateur. Un programme compile est lance dans une session OS/2 en
  fenetre (avec pause de fin), comme dans les EDI d'OS2-Zero.

  Reglages : parametres utilisateur dans CODEUSER.JSN (JSON avec
  commentaires, memes cles que settings.json de VS Code) du repertoire des
  donnees (--user-data-dir, sinon celui de CODE.EXE s'il accepte
  l'ecriture, sinon D:\ ou C:\) ; etat (recents, fenetre) dans CODE.INI au
  meme endroit. Espace de travail : .vscode\settings.json, tasks.json et
  launch.json du dossier, ou (noms 8.3 du CD-ROM) SETTINGS.JSN,
  TASKS.JSN et LAUNCH.JSN a la racine du dossier ; fichiers .code-workspace
  (ou .CWS) : dossiers multiples et parametres.

  Ligne de commande : comme "code" (voir CODE --help). Lance depuis une
  session en mode texte (Fenetre OS/2, CMD.EXE), CODE.EXE se relance
  lui-meme en arriere-plan (DosExecPgm asynchrone) et rend la main tout de
  suite, comme VS Code ; avec -w / --wait il reste au premier plan et
  CMD.EXE attend la fermeture de la fenetre (CMD.EXE attend toujours la
  fin d'un programme qu'il lance). -r / --reuse-window : la fenetre deja
  ouverte (memoire partagee \SHAREMEM\VSCODE.IPC : poignee de la fenetre
  et file des demandes) recoit les fichiers et les dossiers.

  Menu Chat (Ctrl+Alt+I, champ "ZeroCode" de la barre d'etat) : un
  panneau de clavardage a droite des editeurs, a trois onglets :
  "ZeroCode" (le fournisseur et le modele regles dans ZeroCode) puis deux
  services externes, "OpenAI" et "Anthropic" par defaut, que ZeroCode
  appelle directement (/FOURNISSEUR:openai, /FOURNISSEUR:anthropic) avec
  la cle d'API reglee dans ZeroCode ou dans une variable d'environnement.
  Chaque demande lance ZEROCODE.EXE en arriere-plan, en ligne de commande
  (/FICHIER: demande, /JSON : un evenement par ligne, sortie redirigee
  dans un fichier lu a la minuterie 12) : l'editeur reste libre, meme
  avec un modele local tres lent ; Arreter tue le processus. Suite de la
  conversation par /SESSION:id, historique par /LISTE /JSON, relecture
  par /REJOUER, modeles par /MODELES /JSON (voir la section Clavardage).

  Extensions (vue Ctrl+Maj+X) : 21 extensions integrees (une par langage
  ou groupe de langages, Git, theme) ; un clic ou la selection au
  clavier ouvre leur page de details (document DK_EXTINFO, onglet
  "Extension : nom") ; Desactiver laisse les fichiers du langage en
  texte brut et fait refuser Executer (CODE.INI, Ext.os2zero.xxx=0).

  CODE /TEST (ou --test) : essais internes sans fenetre, resultats sur la
  sortie standard et sur COM1. }

Uses Dos;

Const
  WM_CREATE = $0001; WM_SIZE = $0007; WM_SETFOCUS = $000F;
  WM_COMMAND = $0020; WM_PAINT = $0023; WM_TIMER = $0024;
  WM_CLOSE = $0029; WM_QUIT = $002A; WM_CONTROL = $0030;
  WM_MOUSEMOVE = $0070; WM_BUTTON1DOWN = $0071; WM_BUTTON1UP = $0072; WM_BUTTON1DBLCLK = $0073;
  WM_BUTTON2DOWN = $0074; WM_BUTTON2UP = $0075; WM_CHAR = $007A;
  WM_REACTIVATE = $1015;               { message propre : cadre actif et repeint }
  WM_VSCIPC = $1016;                   { message propre : demandes de --reuse-window }
  FCF_TITLEBAR = 1; FCF_SYSMENU = 2; FCF_SIZEBORDER = 8; FCF_MINBUTTON = $10; FCF_MAXBUTTON = $20;
  FCF_DLGBORDER = $200; FCF_TASKLIST = $800;
  HWND_DESKTOP = 1; HWND_TOP = 3;
  SWP_SIZE = 1; SWP_MOVE = 2; SWP_ZORDER = 4; SWP_SHOW = 8; SWP_ACTIVATE = $80; SWP_MAXIMIZE = $800;
  SWP_RESTORE = $1000;
  WS_VISIBLE = $80000000; WS_TABSTOP = $00020000; WS_GROUP = $00010000;
  WC_BUTTON = $FFFF0003; WC_STATIC = $FFFF0005; WC_ENTRYFIELD = $FFFF0006; WC_LISTBOX = $FFFF0007;
  BS_PUSHBUTTON = 0; BS_AUTOCHECKBOX = 2; BS_AUTORADIOBUTTON = 4; BS_DEFAULT = $0400;
  SS_TEXT = 1; SS_GROUPBOX = 2;
  ES_AUTOSCROLL = 4; ES_MARGIN = 8;
  EM_SETTEXTLIMIT = $0143; EM_SETSEL = $0142;
  BM_QUERYCHECK = $0124; BM_SETCHECK = $0125;
  LM_DELETEALL = $016E; LM_INSERTITEM = $0161; LM_QUERYSELECTION = $0165; LM_SELECTITEM = $0164;
  LN_SELECT = 1; LN_ENTER = 5;
  MIS_TEXT = 1; MIS_SEPARATOR = 4; MIS_SUBMENU = $10;
  MIA_CHECKED = $2000; MIA_DISABLED = $4000;
  MM_INSERTITEM = $0180; MM_DELETEITEM = $0181; MM_QUERYITEM = $0182; MM_SETITEMTEXT = $018E;
  MM_SETITEMATTR = $0192;
  MB_OK = 0; MB_OKCANCEL = 1; MB_YESNO = 4; MB_YESNOCANCEL = 5; MB_INFORMATION = $30; MB_WARNING = $20;
  MB_ERROR = $40; MB_QUERY = $10; MB_MOVEABLE = $4000; MBID_OK = 1; MBID_YES = 6; MBID_NO = 7; MBID_CANCEL = 2;
  KC_CHAR = 1; KC_VIRTUALKEY = 2; KC_SCANCODE = 4; KC_SHIFT = 8; KC_CTRL = $10; KC_ALT = $20; KC_KEYUP = $40;
  VK_BACKSPACE = $05; VK_TAB = $06; VK_BACKTAB = $07; VK_NEWLINE = $08; VK_SPACE = $10; VK_ESC = $0F;
  VK_PAGEUP = $11; VK_PAGEDOWN = $12; VK_END = $13; VK_HOME = $14; VK_LEFT = $15; VK_UP = $16;
  VK_RIGHT = $17; VK_DOWN = $18; VK_INSERT = $1A; VK_DELETE = $1B; VK_ENTER = $1E;
  VK_F1 = $20;
  SPTR_ARROW = 1; SPTR_TEXT = 2; SPTR_WAIT = 3; SPTR_SIZEWE = 7; SPTR_SIZENS = 8;
  CLR_WHITE = -2; CLR_BLACK = -1; CLR_BLUE = 1; CLR_RED = 2; CLR_PINK = 3; CLR_GREEN = 4;
  CLR_CYAN = 5; CLR_YELLOW = 6; CLR_DARKGRAY = 8; CLR_DARKBLUE = 9; CLR_DARKRED = 10;
  CLR_DARKPINK = 11; CLR_DARKGREEN = 12; CLR_DARKCYAN = 13; CLR_BROWN = 14; CLR_PALEGRAY = 15;
  SYSCLR_INACTIVETITLE = -22; SYSCLR_ACTIVETITLE = -23;
  SYSCLR_ACTIVETITLETEXT = -28; SYSCLR_INACTIVETITLETEXT = -29;

  PRODUCT = 'Vitrine Studio Code';
  VERSION = '1.0.0';
  VSCVER = '1.96';                     { version de VS Code imitee (options, aide) }
  COMMITID = '2026.12.os2zero';

  { --- limites ---
    L'image du programme (code, donnees et tableaux ci-dessous) doit
    rester sous 4 Mo : au-dela, le noyau charge l'EXE hors de la fenetre
    du processus (00400000h) et PM appelle mal les procedures de fenetre
    (fenetre vide). Verifier la taille de .data apres un agrandissement. }
  MAXDOC = 24;                         { documents ouverts }
  MAXLEN = 250;                        { longueur d'une ligne }
  SLOT = 256;
  UNDOSZ = 131072; REDOSZ = 65536;
  MAXTAB = 24;                         { onglets par groupe }
  MAXNODE = 1200;                      { noeuds de l'arbre de l'Explorateur }
  MAXROOT = 8;                         { dossiers d'un espace de travail }
  MAXPROB = 300;                       { problemes }
  MAXSYM = 400;                        { symboles d'un fichier }
  MAXQI = 400;                         { elements de l'entree rapide }
  MAXREC = 10;                         { fichiers et dossiers recents }
  MAXTERM = 6;                         { terminaux }
  TLINES = 600;                        { lignes gardees par terminal }
  TCOLS = 80;
  MAXRES = 600;                        { resultats de la recherche }
  MAXRESF = 200;                       { fichiers des resultats }
  MAXSRCHF = 600;                      { fichiers parcourus par une recherche }
  MAXSCM = 200;                        { fichiers modifies (Git) }
  MAXTASK = 24;                        { taches de tasks.json }
  MAXLAUNCH = 12;
  MAXJN = 600;                         { noeuds JSON }
  MAXFOLD = 64;                        { regions pliees par document }
  MAXLOG = 200;                        { lignes de la Sortie }

  { --- dimensions --- }
  CHW = 8; CHH = 16;
  ACTW = 40;                           { barre d'activite }
  STATH = 22;                          { barre d'etat }
  TABH = 24;                           { onglets }
  SECH = 20;                           { titre d'une section de la barre laterale }
  PANH0 = 24;                          { titres du panneau }
  SBW = 14;                            { barres de defilement }
  SPLW = 4;                            { separateurs }
  GUTF = 14;                           { marge du pliage }
  TABSZ0 = 4;

  { --- vues de la barre laterale --- }
  VW_EXPLORER = 0; VW_SEARCH = 1; VW_SCM = 2; VW_RUN = 3; VW_EXT = 4; NVIEW = 5;
  { --- onglets du panneau --- }
  PN_PROBLEMS = 0; PN_OUTPUT = 1; PN_TERMINAL = 2;
  { --- zones du clavier --- }
  FA_EDITOR = 0; FA_SIDE = 1; FA_PANEL = 2; FA_CHAT = 3;
  { --- genres de documents --- }
  DK_TEXT = 0; DK_WELCOME = 1; DK_DIFF = 2; DK_KEYS = 3; DK_EXTINFO = 4;
  { --- encodages, fins de ligne --- }
  EN_UTF8 = 0; EN_UTF8BOM = 1; EN_CP850 = 2;
  EL_CRLF = 0; EL_LF = 1;

  { --- langages --- }
  LG_TEXT = 0; LG_PASCAL = 1; LG_C = 2; LG_CPP = 3; LG_CS = 4; LG_JS = 5; LG_TS = 6; LG_JSON = 7;
  LG_JSONC = 8; LG_PY = 9; LG_MD = 10; LG_HTML = 11; LG_XML = 12; LG_CSS = 13; LG_ADA = 14;
  LG_M2 = 15; LG_OBERON = 16; LG_FORTRAN = 17; LG_COBOL = 18; LG_BASIC = 19; LG_REXX = 20;
  LG_BAT = 21; LG_ASM = 22; LG_INI = 23; LG_DIFF = 24; LG_JAVA = 25;
  LG_RUBY = 26; LG_PERL = 27; LG_PHP = 28; LG_RUST = 29; LG_PLI = 30;
  NLANG = 31;

  { etats du lexeur au debut d'une ligne (bits 0..3 : genre, 4..7 : profondeur) }
  ST_NORMAL = 0; ST_CMT = 1; ST_CMT2 = 2; ST_STR = 3; ST_STR2 = 4; ST_FENCE = 5; ST_CSSB = 6;
  ST_CSSBC = 7; ST_TAG = 8;
  { couleurs de la coloration (lisibles sur blanc en 16 couleurs) }
  C_TEXT = CLR_BLACK; C_KW = CLR_DARKBLUE; C_TYPE = CLR_DARKCYAN; C_STR = CLR_DARKRED;
  C_NUM = CLR_DARKPINK; C_CMT = CLR_DARKGREEN; C_DIR = CLR_BROWN; C_FUNC = CLR_BLUE;
  C_ADD = CLR_DARKGREEN; C_DEL = CLR_RED; C_GRAY = CLR_DARKGRAY;

  { --- genres des problemes --- }
  MK_INFO = 0; MK_ERR = 1; MK_WARN = 2; MK_OK = 3; MK_FAIL = 4;

  { --- genres des symboles --- }
  SK_FUNC = 0; SK_CLASS = 1; SK_VAR = 2; SK_MODULE = 3; SK_HEAD = 4; SK_LABEL = 5; SK_KEY = 6;

  { --- terminaux --- }
  TK_NONE = 0; TK_PTY = 1; TK_SIMPLE = 2; TK_TASK = 3;

Type
  PStr = ^String;
  PLong = ^LongInt;
  PByte = ^Byte;
  TDoc = Record
    Used : Boolean;
    Kind : LongInt;                    { DK_* }
    FileName : String;                 { chemin complet ('' : sans titre) }
    Untitled : LongInt;                { numero de "Sans titre-n" }
    Caption : String[60];              { titre d'un document special }
    Lang : LongInt;
    Enc, Eol : LongInt;
    TabSz : LongInt;
    Modified, ReadOnly : Boolean;
    NLines, Cap, Mem, IdxOfs, FreeOfs, StOfs, FreeCnt, StValid : LongInt;
    CX, CY, TopL, LeftC : LongInt;
    SelOn : Boolean;
    SAX, SAY : LongInt;
    UMem, ULen, RMem, RLen, UCurGrp, UTypeLine, SavedGrp : LongInt;
    UBroken : Boolean;
    LangLocked : Boolean;              { langage choisi par l'utilisateur }
    DiffMem : LongInt;                 { diff : genre de chaque rangee }
    DiffRows : LongInt;
    DiffL, DiffR : String[80];         { noms des deux cotes }
    Folds : Array[0..MAXFOLD - 1] Of LongInt;   { premieres lignes des regions pliees }
    FoldE : Array[0..MAXFOLD - 1] Of LongInt;   { dernieres lignes }
    NFold : LongInt;
    MTime : LongInt;                   { date du fichier a l'ouverture }
    GitTmp : Boolean;                  { fichier temporaire (HEAD) a effacer }
    UseTabs : Boolean;                 { retrait par tabulations (remises a l'enregistrement) }
    FinalNl : Boolean;                 { le fichier finissait par une fin de ligne }
    HadLong : Boolean;                 { lignes de plus de 250 caracteres coupees au chargement }
  End;
  TView = Record
    CX, CY, TopL, LeftC, SAX, SAY : LongInt;
    SelOn : Boolean;
  End;
  TNode = Record
    Name : String[63];
    Parent, FirstChild, NextSib : LongInt;
    Depth : LongInt;
    IsDir, Expanded, Loaded : Boolean;
    Git : Char;                        { lettre d'etat Git (' ' : aucune) }
  End;
  TQItem = Record
    Lbl : String[90];
    Desc : String[60];
    Data, Data2, Score : LongInt;
  End;
  TSym = Record
    Name : String[60];
    Kind, Line, Depth : LongInt;
  End;
  TProb = Record
    FileName : String[120];
    Line, Col, Kind : LongInt;
    Text : String[160];
    Src : String[12];
  End;
  TTerm = Record
    Used : Boolean;
    Kind : LongInt;                    { TK_* }
    Title : String[40];
    Pty : LongInt;
    Pid : LongInt;
    Busy : Boolean;
    ExitCode : LongInt;
    OutN : String;                     { fichier de sortie (taches, mode simple) }
    OutPos : LongInt;
    Dir : String;
    Mem : LongInt;                     { TLINES lignes de TCOLS cellules (caractere, attribut) }
    Head, NL : LongInt;                { premiere ligne (anneau) et nombre de lignes }
    CRow, CCol : LongInt;              { curseur (ligne absolue, colonne) }
    Attr : LongInt;
    Top : LongInt;                     { defilement (premiere ligne affichee, -1 : en bas) }
    Esc, EscN1, EscN2, EscNi : LongInt;
    Utf, UtfCp : LongInt;
    Line : String;                     { entree en cours (mode simple) }
    Dead : Boolean;
    Purpose : LongInt;                 { travail : 0 aucun, voir JP_* }
    ParseProb : Boolean;
  End;
  TField = Record
    S : String;
    Cur : LongInt;
  End;
  TJNode = Record
    Kind : Byte;                       { 0 objet 1 tableau 2 chaine 3 nombre 4 vrai/faux 5 nul }
    Key : String[60];
    Val : String[200];
    Parent, First, Next : LongInt;
  End;

Var
  Hab, Hmq, Frame, Client, MenuHw, CtxMenu, Dummy : LongInt;
  CW, CH : LongInt;
  Docs : Array[0..MAXDOC - 1] Of TDoc;
  { groupes d'editeurs }
  NGroups, CurGrp, SplitDir : LongInt;
  GrpTabs : Array[0..1, 0..MAXTAB - 1] Of LongInt;
  GrpView : Array[0..1, 0..MAXTAB - 1] Of TView;
  GrpPrev : Array[0..1, 0..MAXTAB - 1] Of Boolean;   { onglet d'apercu }
  GrpN, GrpAct : Array[0..1] Of LongInt;
  GrpScroll : Array[0..1] Of LongInt;  { premier onglet affiche }
  LiveG, LiveT : LongInt;              { vue chargee dans le document (groupe, onglet) }
  { disposition }
  SideOn, PanelOn, StatusOn, ActOn, ZenOn, MiniOn, PanelMax : Boolean;
  SideW, PanH, SideView, PanTab, Focus : LongInt;
  EdX1, EdY1, EdX2, EdY2, PanY1, PanY2, StatY : LongInt;
  { textes }
  StatusMsg, ShownTitle : String;
  Col : Array[1..256] Of LongInt;
  EditSeq, UntitledSeq : LongInt;
  InModal : LongInt;
  TestMode : Boolean;
  NameZ, NameZ2, TxtBuf, FailBuf : Array[0..1023] Of Byte;
  ArgBuf : Array[0..4095] Of Byte;
  ArgLen, ArgStart0 : LongInt;
  MenuT : Array[0..16383] Of Byte;
  MenuLen : LongInt;
  Qmsg : Array[0..7] Of LongInt;
  ClipBuf : Array[0..32767] Of Byte;
  { repertoires }
  ExeDir, WorkDir, StartDir, DataDir, UserSetN, IniN, TmpDir : String;
  ExePath : String;                    { chemin complet de CODE.EXE }
  Locale : String[8];
  EnMode : Boolean;                    { --locale en : menus en anglais }
  { parametres en vigueur }
  SetTabSize, SetFontSize, SetAutoDelay, SetZoom : LongInt;
  SetInsertSpaces, SetWordWrap, SetLineNumbers, SetMinimap, SetAutoSave, SetRenderWs : Boolean;
  SetEol, SetEnc : LongInt;
  SetAutoSaveMode : String[20];
  SetFilesExclude, SetSearchExclude : String;
  SetTermCwd, SetTermShell : String;
  SetTrimWs, SetFinalNl, SetGitEnabled, SetConfirmDelete, SetFormatOnSave : Boolean;
  SetWelcome : Boolean;
  SetTheme : String[40];
  { recents }
  RecFiles, RecDirs : Array[1..MAXREC] Of String;
  WinPosX, WinPosY, WinPosW, WinPosH : LongInt;
  { espace de travail }
  Roots : Array[0..MAXROOT - 1] Of String;  { chemins complets avec \ final }
  RootName : Array[0..MAXROOT - 1] Of String[60];
  NRoots : LongInt;
  WsFile : String;                     { fichier .code-workspace ouvert ('' : aucun) }
  ExtDisabled : Boolean;
  Profile : String[40];
  WaitMode : Boolean;
  { divers }
  InsMode : Boolean;
  CloseCmd : LongInt;

{ --- clavardage (menu Chat) : panneau de droite, ZeroCode --- }
Const
  CHATN = 3;                           { onglets : ZeroCode et deux services externes }
  CHBUF = 49152;                       { texte des messages d'un onglet }
  CHLINE = 32768;                      { ligne d'evenement JSON de ZeroCode }
  CHMSG = 256;                         { messages d'un onglet }
  CHROWS = 4000;                       { rangees affichees }
  CHIN = 1000;                         { zone de saisie }
  CHINROWS = 3;
  CHM_ASK = 0; CHM_AGENT = 1; CHM_CHAT = 2;

Type
  TChArr = Array[0..CHLINE - 1] Of Char;
  PChArr = ^TChArr;
  TChat = Record
    Name : String[24];                 { nom de l'onglet }
    Prov : String[16];                 { fournisseur de ZeroCode ('' : son reglage) }
    Model : String[60];
    Url : String[120];
    SesId : String[12];                { session de ZeroCode (suite de la conversation) }
    Title : String[60];
    Shown : String[60];                { fournisseur / modele annonces par "ready" }
    Raw : String;                      { sortie hors JSON (message d'erreur) }
    OutN : String[120];
    Mem, BufLen, NMsg : LongInt;       { messages : Mem[0..CHBUF-1], puis la ligne en cours }
    MRole : Array[0..CHMSG - 1] Of Byte;
    MStart, MLen : Array[0..CHMSG - 1] Of LongInt;
    AgentOpen, Busy, Killed, GotDone, GotErr, GotAny, Loaded : Boolean;
    Purpose, Pid, OutH, RdPos, LineN, T0, Deltas, ExitCode, TokIn, TokOut, Top : LongInt;
    InS : Array[0..CHIN] Of Char;
    InLen, InCur : LongInt;
  End;

Var
  Chats : Array[0..CHATN - 1] Of TChat;
  ChatOn, ChatMax, ChatAttach, ChatTimerOn : Boolean;
  ChatTab, ChatW, ChatX1, ChatMode : LongInt;

{ --- PMWIN.DLL, PMGPI.DLL, PMVIOP.DLL, DOSCALLS.DLL --- }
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
Function WinQueryWindowPos(H, P : LongInt) : LongInt; External 'PMWIN';
Function WinSetWindowPos(H, HB, X, Y, Cx, Cy, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinMessageBox(HPar, HOwn, PText, PCap, Id, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinPopupMenu(HPar, HOwn, HMenu, X, Y, Id, Fs : LongInt) : LongInt; External 'PMWIN';
Function WinOpenClipbrd(Hab : LongInt) : LongInt; External 'PMWIN';
Function WinEmptyClipbrd(Hab : LongInt) : LongInt; External 'PMWIN';
Function WinSetClipbrdData(Hab, Data, Fmt, Info : LongInt) : LongInt; External 'PMWIN';
Function WinQueryClipbrdData(Hab, Fmt : LongInt) : LongInt; External 'PMWIN';
Function WinCloseClipbrd(Hab : LongInt) : LongInt; External 'PMWIN';
Function WinPostMsg(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinSendMsg(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinCreateMenu(HPar, P : LongInt) : LongInt; External 'PMWIN';
Function WinQuerySysValue(HD, Ix : LongInt) : LongInt; External 'PMWIN';
Function WinSetWindowText(H, P : LongInt) : LongInt; External 'PMWIN';
Function WinQueryWindowText(H, Cch, P : LongInt) : LongInt; External 'PMWIN';
Function WinSetFocus(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinSetActiveWindow(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinQueryActiveWindow(HD : LongInt) : LongInt; External 'PMWIN';
Function WinSetPointer(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinQuerySysPointer(HD, Id, Ld : LongInt) : LongInt; External 'PMWIN';
Function WinSetCapture(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinWindowFromID(H, Id : LongInt) : LongInt; External 'PMWIN';
Function WinUpdateWindow(H : LongInt) : LongInt; External 'PMWIN';
Function WinStartTimer(Hab, H, Id, Dt : LongInt) : LongInt; External 'PMWIN';
Function WinStopTimer(Hab, H, Id : LongInt) : LongInt; External 'PMWIN';
Function WinAlarm(HD, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinIsWindow(Hab, H : LongInt) : LongInt; External 'PMWIN';
Function GpiSetColor(Hps, C : LongInt) : LongInt; External 'PMGPI';
Function GpiSetBackColor(Hps, C : LongInt) : LongInt; External 'PMGPI';
Function GpiSetBackMix(Hps, M : LongInt) : LongInt; External 'PMGPI';
Function GpiMove(Hps, P : LongInt) : LongInt; External 'PMGPI';
Function GpiLine(Hps, P : LongInt) : LongInt; External 'PMGPI';
Function GpiDrawBits(Hps, PBits, Pbmi, N, P, Rop, Fl : LongInt) : LongInt; External 'PMGPI';
Function GpiSetCharBox(Hps, P : LongInt) : LongInt; External 'PMGPI';
Function GpiCharStringAt(Hps, PPt, N, P : LongInt) : LongInt; External 'PMGPI';
Function WinInitShield(Hab, Hmq : LongInt) : LongInt; External 'PMVIOP' Name 'WININITSHIELD';
Function WinCreateConsole(Own, PTitle, Fl, PH : LongInt) : LongInt; External 'PMVIOP' Name 'WINCREATECONSOLE';
Function DosAllocMem(PPb, Cb, Flag : LongInt) : LongInt; External 'DOSCALLS';
Function DosFreeMem(P : LongInt) : LongInt; External 'DOSCALLS';
Function DosExecPgm(PObj, CbObj, Flags, PArg, PEnv, PRes, PName : LongInt) : LongInt; External 'DOSCALLS';
Function DosSetDefaultDisk(Disk : LongInt) : LongInt; External 'DOSCALLS';
Function DosSetCurrentDir(PName : LongInt) : LongInt; External 'DOSCALLS';
Function DosCreateDir(PName, PEa : LongInt) : LongInt; External 'DOSCALLS';
Function DosDeleteDir(PName : LongInt) : LongInt; External 'DOSCALLS';
Function DosDelete(PName : LongInt) : LongInt; External 'DOSCALLS';
Function DosMove(POld, PNew : LongInt) : LongInt; External 'DOSCALLS';
Function SetStdHandle(N, H : LongInt) : LongInt; External 'DOSCALLS';
Function KSes(Op, P1, P2 : LongInt) : LongInt; External 'DOSCALLS' Name 'KrnSesCtl';
Function KTicks : LongInt; External 'DOSCALLS' Name 'GetTickCount';
Function KCmdLine : LongInt; External 'DOSCALLS' Name 'GetCommandLineA';
Function KModName(H, Buf, Size : LongInt) : LongInt; External 'DOSCALLS' Name 'GetModuleFileNameA';
Function DosWaitChild(Action, Option, PRes, PPid, Pid : LongInt) : LongInt; External 'DOSCALLS';
Function DosKillProcess(Action, Pid : LongInt) : LongInt; External 'DOSCALLS';
Function ChCloseH(H : LongInt) : LongInt; External 'DOSCALLS' Name 'CloseHandle';
Function DosAllocSharedMem(PPb, PName, Cb, Flag : LongInt) : LongInt; External 'DOSCALLS';
Function DosGetNamedSharedMem(PPb, PName, Flag : LongInt) : LongInt; External 'DOSCALLS';
Function DosSleep(Ms : LongInt) : LongInt; External 'DOSCALLS';

{ ==================================================================== }
{ Utilitaires                                                           }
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
    While (C <> 0) And (Length(S) < 255) Do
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

Function IStr(V : LongInt) : String;
Var S : String;
Begin
  Str(V, S);
  IStr := S;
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

Function Spaces(N : LongInt) : String;
Var S : String;
Begin
  S := '';
  While (N > 0) And (Length(S) < 255) Do
  Begin
    S := S + ' ';
    Dec(N);
  End;
  Spaces := S;
End;

Function TrimR(S : String) : String;
Begin
  While (Length(S) > 0) And ((S[Length(S)] = ' ') Or (S[Length(S)] = #9)) Do Delete(S, Length(S), 1);
  TrimR := S;
End;

Function Trim(S : String) : String;
Begin
  While (Length(S) > 0) And ((S[1] = ' ') Or (S[1] = #9)) Do Delete(S, 1, 1);
  Trim := TrimR(S);
End;

Function IndentOf(S : String) : LongInt;
Var K : LongInt;
Begin
  K := 0;
  While (K < Length(S)) And (S[K + 1] = ' ') Do Inc(K);
  IndentOf := K;
End;

Function IsIdCh(C : Char) : Boolean;
Begin
  IsIdCh := ((C >= 'A') And (C <= 'Z')) Or ((C >= 'a') And (C <= 'z')) Or
            ((C >= '0') And (C <= '9')) Or (C = '_');
End;

Function IsLetter(C : Char) : Boolean;
Begin
  IsLetter := ((C >= 'A') And (C <= 'Z')) Or ((C >= 'a') And (C <= 'z')) Or (C = '_');
End;

Function IsDigit(C : Char) : Boolean;
Begin
  IsDigit := (C >= '0') And (C <= '9');
End;

Function PosFrom(T, S : String; K : LongInt) : LongInt;
Var P : LongInt;
Begin
  PosFrom := 0;
  If K < 1 Then K := 1;
  If K > Length(S) Then Exit;
  P := Pos(T, Copy(S, K, 255));
  If P > 0 Then PosFrom := P + K - 1;
End;

Procedure MemMove(Src, Dst, N : LongInt);
Var Ps, Pd : PByte;
Begin
  If N <= 0 Then Exit;
  Ps := Pointer(Src); Pd := Pointer(Dst);
  Move(Ps^, Pd^, N);
End;

Function StrToInt(S : String; Def : LongInt) : LongInt;
Var V, E : LongInt;
Begin
  Val(Trim(S), V, E);
  If E = 0 Then StrToInt := V Else StrToInt := Def;
End;

Function Replace(S, A, B : String) : String;
Var P : LongInt; R : String;
Begin
  R := '';
  If A = '' Then
  Begin
    Replace := S;
    Exit;
  End;
  P := Pos(A, S);
  While P > 0 Do
  Begin
    R := R + Copy(S, 1, P - 1) + B;
    S := Copy(S, P + Length(A), 255);
    P := Pos(A, S);
  End;
  Replace := R + S;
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

Function FileSizeOf(N : String) : LongInt;
Var F : File; R : LongInt;
Begin
  FileSizeOf := -1;
  Assign(F, N);
  {$I-} Reset(F, 1); {$I+}
  R := IOResult;
  If R = 0 Then
  Begin
    FileSizeOf := FileSize(F);
    Close(F);
  End;
End;

{ repertoire d'un chemin (avec \ final), nom, extension }
Function DirOf(S : String) : String;
Var K : LongInt;
Begin
  K := Length(S);
  While (K > 0) And (S[K] <> '\') And (S[K] <> ':') And (S[K] <> '/') Do Dec(K);
  DirOf := Copy(S, 1, K);
End;

Function NameOf(S : String) : String;
Var K : LongInt;
Begin
  K := Length(S);
  While (K > 0) And (S[K] <> '\') And (S[K] <> ':') And (S[K] <> '/') Do Dec(K);
  NameOf := Copy(S, K + 1, 255);
End;

Function ChangeExt(S, E : String) : String;
Var K : LongInt;
Begin
  K := Length(S);
  While (K > 0) And (S[K] <> '.') And (S[K] <> '\') And (S[K] <> ':') Do Dec(K);
  If (K > 0) And (S[K] = '.') Then S := Copy(S, 1, K - 1);
  ChangeExt := S + E;
End;

Function ExtOf(S : String) : String;
Var K : LongInt;
Begin
  K := Length(S);
  While (K > 0) And (S[K] <> '.') And (S[K] <> '\') And (S[K] <> ':') Do Dec(K);
  If (K > 0) And (S[K] = '.') Then ExtOf := UpStr(Copy(S, K, 255)) Else ExtOf := '';
End;

Function NoExt(S : String) : String;
Begin
  NoExt := ChangeExt(NameOf(S), '');
End;

{ chemin complet (lecteur et repertoire courants), \ comme separateur }
Function FullPath(S : String) : String;
Var K : LongInt; D, Dr, R, Part : String;
Begin
  FullPath := '';
  If S = '' Then Exit;
  For K := 1 To Length(S) Do If S[K] = '/' Then S[K] := '\';
  If Copy(S, 1, 2) = '\\' Then
  Begin
    FullPath := S;
    Exit;
  End;
  { la casse des noms est gardee (FExpand met tout en majuscules) }
  If (Length(S) >= 2) And (S[2] = ':') Then
  Begin
    Dr := UpCase(S[1]) + ':';
    S := Copy(S, 3, 255);
    If (S = '') Or (S[1] <> '\') Then
    Begin
      {$I-} GetDir(Ord(Dr[1]) - 64, D); {$I+}
      If IOResult <> 0 Then D := Dr + '\';
      S := Copy(AddSlash(D), 3, 255) + S;
    End;
  End
  Else
  Begin
    GetDir(0, D);
    Dr := Copy(D, 1, 2);
    If S[1] <> '\' Then S := Copy(AddSlash(D), 3, 255) + S;
  End;
  R := '';
  S := S + '\';
  While S <> '' Do
  Begin
    K := Pos('\', S);
    Part := Copy(S, 1, K - 1);
    S := Copy(S, K + 1, 255);
    If (Part = '') Or (Part = '.') Then Continue;
    If Part = '..' Then
    Begin
      K := Length(R);
      While (K > 0) And (R[K] <> '\') Do Dec(K);
      If K > 0 Then R := Copy(R, 1, K - 1);
      Continue;
    End;
    R := R + '\' + Part;
  End;
  If R = '' Then R := '\';
  FullPath := Dr + R;
End;

Function SameName(A, B : String) : Boolean;
Begin
  SameName := UpStr(A) = UpStr(B);
End;

{ chemin relatif au dossier D (avec \ final) s'il y est }
Function RelTo(S, D : String) : String;
Begin
  If (D <> '') And (Length(S) > Length(D)) And SameName(Copy(S, 1, Length(D)), D) Then RelTo := Copy(S, Length(D) + 1, 255)
  Else RelTo := S;
End;

Function AddSlash(D : String) : String;
Begin
  If (D <> '') And (D[Length(D)] <> '\') Then D := D + '\';
  AddSlash := D;
End;

Function DirWritable(D : String) : Boolean;
Var F : Text; R : LongInt;
Begin
  Assign(F, D + 'VSCODE.$$$');
  {$I-} Rewrite(F); {$I+}
  R := IOResult;
  DirWritable := R = 0;
  If R = 0 Then
  Begin
    Close(F);
    {$I-} Erase(F); {$I+}
    R := IOResult;
  End;
End;

Function IsDir(P : String) : Boolean;
Var SR : SearchRec;
Begin
  IsDir := False;
  If P = '' Then Exit;
  If (P[Length(P)] = '\') Or (P[Length(P)] = ':') Then
  Begin
    If Length(P) <= 3 Then
    Begin
      IsDir := True;
      Exit;
    End;
    P := Copy(P, 1, Length(P) - 1);
  End;
  FindFirst(P, Directory, SR);
  IsDir := (DosError = 0) And ((SR.Attr And Directory) <> 0);
End;

{ caracteres de la page 850 pour les accents des messages :
  ^e e aigu, ^E E aigu, ^g e grave, ^a a grave, ^c c cedille, ^o o
  circonflexe, ^i i circonflexe, ^u u circonflexe, ^x e circonflexe, ^t i
  trema, ^A a circonflexe, ^w u grave }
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
        'A' : R := R + Chr(131);
        'w' : R := R + Chr(151);
      Else R := R + S[K];
      End;
    End
    Else R := R + S[K];
    Inc(K);
  End;
  Acc := R;
End;

{ texte des menus et messages selon la langue (--locale) }
Function L2(Fr, En : String) : String;
Begin
  If EnMode Then L2 := En Else L2 := Acc(Fr);
End;

{ journal du mode /TEST et des sorties de la ligne de commande : sortie
  standard et port serie COM1 }
Procedure ComOut(S : String);
Var I, C : LongInt;
Begin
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

Procedure Log(S : String);
Begin
  WriteLn(S);
  ComOut(S + Chr(13) + Chr(10));
End;

Procedure ShowMsg(Text, Cap : String; Fl : LongInt);
Begin
  If TestMode Or (Frame = 0) Then
  Begin
    If TestMode Then Log('[' + Cap + '] ' + Text);
    Exit;
  End;
  Inc(InModal);
  Dummy := WinMessageBox(HWND_DESKTOP, Frame, Z(Text), Z2(Cap), 0, Fl Or MB_MOVEABLE);
  Dec(InModal);
End;

Function AskBox(Text, Cap : String; Fl : LongInt) : LongInt;
Begin
  If TestMode Or (Frame = 0) Then
  Begin
    AskBox := MBID_YES;
    Exit;
  End;
  Inc(InModal);
  AskBox := WinMessageBox(HWND_DESKTOP, Frame, Z(Text), Z2(Cap), 0, Fl Or MB_MOVEABLE);
  Dec(InModal);
End;

Var
  LBuf : Array[0..8191] Of Byte;
  LLen : LongInt;

Procedure LClr;
Begin
  LLen := 0;
  LBuf[0] := 0;
End;

Procedure LAdd(S : String);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do
    If LLen < SizeOf(LBuf) - 2 Then
    Begin
      LBuf[LLen] := Ord(S[K]);
      Inc(LLen);
    End;
  LBuf[LLen] := 0;
End;

Function LMsgBox(Cap : String; Fl : LongInt) : LongInt;
Begin
  If TestMode Or (Frame = 0) Then
  Begin
    LMsgBox := MBID_YES;
    Exit;
  End;
  Inc(InModal);
  LMsgBox := WinMessageBox(HWND_DESKTOP, Frame, LongInt(@LBuf), Z2(Cap), 0, Fl Or MB_MOVEABLE);
  Dec(InModal);
End;

{ se placer dans le repertoire D (lecteur compris) }
Procedure GoDir(D : String);
Begin
  If (Length(D) >= 2) And (D[2] = ':') Then Dummy := DosSetDefaultDisk(Ord(UpCase(D[1])) - 64);
  If (Length(D) > 3) And (D[Length(D)] = '\') Then D := Copy(D, 1, Length(D) - 1);
  If D <> '' Then Dummy := DosSetCurrentDir(Z(D));
End;

{ correspondance d'un nom avec un motif simple (* et ?, sans casse) }
Function WildMatch(P, S : String) : Boolean;
Var I, J, SI, SJ : LongInt;
Begin
  P := UpStr(P); S := UpStr(S);
  I := 1; J := 1; SI := 0; SJ := 0;
  While J <= Length(S) Do
  Begin
    If (I <= Length(P)) And ((P[I] = '?') Or (P[I] = S[J])) Then
    Begin
      Inc(I); Inc(J);
    End
    Else If (I <= Length(P)) And (P[I] = '*') Then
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
  While (I <= Length(P)) And (P[I] = '*') Do Inc(I);
  WildMatch := I > Length(P);
End;

{ motif de type glob (files.exclude, fichiers a inclure) contre un chemin
  relatif (separateurs / ou \) : "**/" au debut accepte n'importe quel
  dossier ; un motif sans / s'applique au nom seul ; "dossier/" ou
  "dossier/**" : tout ce qui est dessous }
Function GlobMatch(P, Rel : String) : Boolean;
Var K : LongInt; N : String;
Begin
  GlobMatch := False;
  P := Trim(P);
  If P = '' Then Exit;
  For K := 1 To Length(P) Do If P[K] = '\' Then P[K] := '/';
  For K := 1 To Length(Rel) Do If Rel[K] = '\' Then Rel[K] := '/';
  If (Length(P) > 1) And (P[1] = '.') And (P[2] = '/') Then Delete(P, 1, 2);
  If Copy(P, Length(P) - 2, 3) = '/**' Then P := Copy(P, 1, Length(P) - 3);
  If (P <> '') And (P[Length(P)] = '/') Then Delete(P, Length(P), 1);
  If Copy(P, 1, 3) = '**/' Then
  Begin
    P := Copy(P, 4, 255);
    { n'importe quel element du chemin, ou toute la fin }
    N := Rel;
    While N <> '' Do
    Begin
      If WildMatch(P, N) Then
      Begin
        GlobMatch := True;
        Exit;
      End;
      K := Pos('/', N);
      { prefixe "dossier" : ce qui est dessous est aussi exclu }
      If (K > 0) And WildMatch(P, Copy(N, 1, K - 1)) Then
      Begin
        GlobMatch := True;
        Exit;
      End;
      If K = 0 Then Break;
      N := Copy(N, K + 1, 255);
    End;
    Exit;
  End;
  If Pos('/', P) = 0 Then
  Begin
    { nom seul : n'importe quel element }
    N := Rel;
    Repeat
      K := Pos('/', N);
      If K = 0 Then
      Begin
        GlobMatch := WildMatch(P, N);
        Exit;
      End;
      If WildMatch(P, Copy(N, 1, K - 1)) Then
      Begin
        GlobMatch := True;
        Exit;
      End;
      N := Copy(N, K + 1, 255);
    Until False;
  End;
  If WildMatch(P, Rel) Then GlobMatch := True
  Else If (Length(Rel) > Length(P)) And WildMatch(P, Copy(Rel, 1, Length(P))) And (Rel[Length(P) + 1] = '/') Then
    GlobMatch := True;
End;

{ liste de motifs separes par des virgules (ou des points-virgules) }
Function GlobList(L, Rel : String) : Boolean;
Var K : LongInt; P : String;
Begin
  GlobList := False;
  While L <> '' Do
  Begin
    K := Pos(',', L);
    If K = 0 Then K := Pos(';', L);
    If K = 0 Then K := Length(L) + 1;
    P := Trim(Copy(L, 1, K - 1));
    L := Copy(L, K + 1, 255);
    If (P <> '') And GlobMatch(P, Rel) Then
    Begin
      GlobList := True;
      Exit;
    End;
  End;
End;

{ ==================================================================== }
{ Problemes (declares ici : les lignes inserees ou supprimees dans un   }
{ document decalent leurs marques) et regions pliees                    }
{ ==================================================================== }

Var
  Probs : Array[0..MAXPROB - 1] Of TProb;
  NProbs, ProbSel, ProbTop : LongInt;

Procedure LineShift(W, I, D : LongInt);
Var K, J : LongInt; N : String;
Begin
  { regions pliees : decalees ; une region dont la premiere ligne
    disparait est depliee }
  K := 0;
  While K < Docs[W].NFold Do
  Begin
    If D > 0 Then
    Begin
      If Docs[W].Folds[K] >= I Then
      Begin
        Inc(Docs[W].Folds[K]); Inc(Docs[W].FoldE[K]);
      End
      Else If Docs[W].FoldE[K] >= I Then Inc(Docs[W].FoldE[K]);
    End
    Else
    Begin
      If Docs[W].Folds[K] = I Then
      Begin
        For J := K To Docs[W].NFold - 2 Do
        Begin
          Docs[W].Folds[J] := Docs[W].Folds[J + 1];
          Docs[W].FoldE[J] := Docs[W].FoldE[J + 1];
        End;
        Dec(Docs[W].NFold);
        Continue;
      End;
      If Docs[W].Folds[K] > I Then
      Begin
        Dec(Docs[W].Folds[K]); Dec(Docs[W].FoldE[K]);
      End
      Else If Docs[W].FoldE[K] >= I Then Dec(Docs[W].FoldE[K]);
      If Docs[W].FoldE[K] <= Docs[W].Folds[K] Then
      Begin
        For J := K To Docs[W].NFold - 2 Do
        Begin
          Docs[W].Folds[J] := Docs[W].Folds[J + 1];
          Docs[W].FoldE[J] := Docs[W].FoldE[J + 1];
        End;
        Dec(Docs[W].NFold);
        Continue;
      End;
    End;
    Inc(K);
  End;
  { problemes du fichier : lignes decalees }
  If (NProbs = 0) Or (Docs[W].FileName = '') Then Exit;
  N := UpStr(Docs[W].FileName);
  For K := 0 To NProbs - 1 Do
    If (UpStr(Probs[K].FileName) = N) And (Probs[K].Line > I) Then
    Begin
      If (D < 0) And (Probs[K].Line = I + 1) Then Continue;
      Probs[K].Line := MaxI(1, Probs[K].Line + D);
    End;
End;

{ ==================================================================== }
{ Documents : lignes dans un bloc DosAllocMem ; annuler / retablir      }
{ (repris de Zero C# Developer, APPS/CSDEV.PAS)                        }
{ ==================================================================== }
{ Bloc d'un document de capacite C : C lignes de SLOT octets (chaines
  Pascal), l'index (ligne -> case), la pile des cases libres et l'etat du
  lexeur au debut de chaque ligne. Chaque document a deux journaux,
  Annuler (UMem) et Retablir (RMem) : SetLine, DocIns et DocDel y ecrivent
  leur inverse ; une action de l'utilisateur forme un groupe (UndoBegin). }

Function BlockSize(C : LongInt) : LongInt;
Begin
  BlockSize := C * SLOT + C * 4 + C * 4 + C;
End;

Function AllocBlock(C : LongInt) : LongInt;
Var P : LongInt;
Begin
  P := 0;
  If DosAllocMem(LongInt(@P), C, $13) <> 0 Then P := 0;
  AllocBlock := P;
End;

Procedure SetLayout(W : LongInt);
Begin
  Docs[W].IdxOfs := Docs[W].Cap * SLOT;
  Docs[W].FreeOfs := Docs[W].IdxOfs + Docs[W].Cap * 4;
  Docs[W].StOfs := Docs[W].FreeOfs + Docs[W].Cap * 4;
End;

Function SlotOf(W, I : LongInt) : LongInt;
Begin
  SlotOf := RdL(Docs[W].Mem + Docs[W].IdxOfs + I * 4);
End;

Function LineAddr(W, I : LongInt) : LongInt;
Begin
  LineAddr := Docs[W].Mem + SlotOf(W, I) * SLOT;
End;

Function GetLine(W, I : LongInt) : String;
Var P : PStr;
Begin
  If (W < 0) Or (I < 0) Or (I >= Docs[W].NLines) Then GetLine := ''
  Else
  Begin
    P := Pointer(LineAddr(W, I));
    GetLine := P^;
  End;
End;

Function LineLen(W, I : LongInt) : LongInt;
Begin
  If (I < 0) Or (I >= Docs[W].NLines) Then LineLen := 0
  Else LineLen := RdB(LineAddr(W, I));
End;

{ ==================================================================== }
{ Annuler / Retablir                                                    }
{ ==================================================================== }
{ Chaque fenetre d'edition a deux journaux (blocs DosAllocMem) : Annuler
  (UMem, ULen) et Retablir (RMem, RLen). Les trois operations de base sur
  les lignes y ecrivent leur inverse : SetLine (U_SET : ancien texte),
  DocIns (U_INS : la ligne inseree) et DocDel (U_DEL : texte de la ligne
  supprimee). Un enregistrement : longueur (1 octet), texte, puis un
  en-tete de 18 octets (genre, longueur, ligne, groupe, colonne et ligne
  du curseur) : on peut le lire depuis la fin (Annuler) ou depuis le debut
  (oubli des plus anciens quand le journal est plein). Une action de
  l'utilisateur (frappe sur une ligne, Entree, Coller, Remplacer tout...)
  forme un groupe (UndoBegin) ; Annuler defait tout le dernier groupe et
  ecrit les inverses dans Retablir, et reciproquement. }

Const
  U_SET = 1; U_INS = 2; U_DEL = 3;
  UHDR = 18;

Var
  UTarget : LongInt;                   { 0 : action (Annuler, efface Retablir), 1 : Retablir, 2 : Annuler }
  UndoOff : Boolean;                   { chargement d'un fichier : pas de journal }
  UGrpSeq : LongInt;
  UBegX, UBegY : LongInt;              { curseur au debut du groupe }

Procedure UndoAlloc(W : LongInt);
Begin
  Docs[W].UMem := 0; Docs[W].RMem := 0;
  Docs[W].ULen := 0; Docs[W].RLen := 0;
  If DosAllocMem(LongInt(@Docs[W].UMem), UNDOSZ, $13) <> 0 Then Docs[W].UMem := 0;
  If DosAllocMem(LongInt(@Docs[W].RMem), REDOSZ, $13) <> 0 Then Docs[W].RMem := 0;
  Docs[W].UCurGrp := 0; Docs[W].UTypeLine := -1; Docs[W].UBroken := False; Docs[W].SavedGrp := 0;
End;

Procedure UndoFree(W : LongInt);
Begin
  If Docs[W].UMem <> 0 Then Dummy := DosFreeMem(Docs[W].UMem);
  If Docs[W].RMem <> 0 Then Dummy := DosFreeMem(Docs[W].RMem);
  Docs[W].UMem := 0; Docs[W].RMem := 0; Docs[W].ULen := 0; Docs[W].RLen := 0;
End;

{ groupe de l'enregistrement au sommet d'un journal (0 : vide) }
Function TopGrp(M, L : LongInt) : LongInt;
Begin
  If (M = 0) Or (L < UHDR + 1) Then TopGrp := 0
  Else TopGrp := RdL(M + L - UHDR + 6);
End;

{ debut d'une action : nouveau groupe, sauf frappe continue sur la meme
  ligne (Typing) }
Procedure UndoBegin(W : LongInt; Typing : Boolean);
Begin
  If (W < 0) Or (Docs[W].Kind <> DK_TEXT) Then Exit;
  If Typing And (Docs[W].UTypeLine = Docs[W].CY) And (Docs[W].UCurGrp <> 0) And
     (TopGrp(Docs[W].UMem, Docs[W].ULen) = Docs[W].UCurGrp) Then Exit;
  Inc(UGrpSeq);
  Docs[W].UCurGrp := UGrpSeq;
  Docs[W].UBroken := False;
  UBegX := Docs[W].CX; UBegY := Docs[W].CY;
  If Typing Then Docs[W].UTypeLine := Docs[W].CY Else Docs[W].UTypeLine := -1;
End;

{ oublier les groupes les plus anciens jusqu'a liberer Need octets ; faux
  si le groupe en cours lui-meme ne tient pas }
Function UndoTrim(W, Need : LongInt) : Boolean;
Var M, P, G, L : LongInt;
Begin
  UndoTrim := False;
  M := Docs[W].UMem;
  While UNDOSZ - Docs[W].ULen < Need Do
  Begin
    If Docs[W].ULen = 0 Then Exit;
    { groupe du premier enregistrement }
    L := RdB(M);
    G := RdL(M + 1 + L + 6);
    If G = Docs[W].UCurGrp Then Exit;
    P := 0;
    While P < Docs[W].ULen Do
    Begin
      L := RdB(M + P);
      If RdL(M + P + 1 + L + 6) <> G Then Break;
      P := P + L + 1 + UHDR;
    End;
    MemMove(M + P, M, Docs[W].ULen - P);
    Docs[W].ULen := Docs[W].ULen - P;
  End;
  UndoTrim := True;
End;

Procedure URec(W, Kind, Line : LongInt; Const S : String);
Var M, L, N, Sz, P, K : LongInt;
Begin
  If UndoOff Or (Docs[W].Kind <> DK_TEXT) Or Docs[W].ReadOnly Then Exit;
  If UTarget = 1 Then Begin M := Docs[W].RMem; L := Docs[W].RLen; Sz := REDOSZ; End
  Else
  Begin
    M := Docs[W].UMem; L := Docs[W].ULen; Sz := UNDOSZ;
    { une nouvelle modification rend Retablir caduc }
    If UTarget = 0 Then Docs[W].RLen := 0;
  End;
  If M = 0 Then Exit;
  If (UTarget = 0) And Docs[W].UBroken Then Exit;
  N := Length(S);
  If L + N + 1 + UHDR > Sz Then
  Begin
    If UTarget = 1 Then
    Begin
      { Retablir plein : on le vide (rare) }
      Docs[W].RLen := 0;
      L := 0;
    End
    Else If Not UndoTrim(W, N + 1 + UHDR) Then
    Begin
      { action plus grosse que le journal : on ne peut plus l'annuler }
      Docs[W].ULen := 0;
      Docs[W].UBroken := True;
      Exit;
    End
    Else L := Docs[W].ULen;
  End;
  P := M + L;
  WrB(P, N);
  For K := 1 To N Do WrB(P + K, Ord(S[K]));
  P := P + N + 1;
  WrB(P, Kind); WrB(P + 1, N);
  WrL(P + 2, Line); WrL(P + 6, Docs[W].UCurGrp);
  WrL(P + 10, UBegX); WrL(P + 14, UBegY);
  If UTarget = 1 Then Docs[W].RLen := L + N + 1 + UHDR Else Docs[W].ULen := L + N + 1 + UHDR;
End;

Procedure Touch(W, I : LongInt);
Begin
  If I < Docs[W].StValid Then Docs[W].StValid := MaxI(0, I);
  Docs[W].Modified := True;
  Inc(EditSeq);
End;

{ ecrire la ligne I sans journal (DocIns, chargement) }
Procedure PutLine(W, I : LongInt; S : String);
Var P : PStr;
Begin
  If Length(S) > MAXLEN Then S := Copy(S, 1, MAXLEN);
  P := Pointer(LineAddr(W, I));
  P^ := S;
End;

Procedure SetLine(W, I : LongInt; S : String);
Var P : PStr;
Begin
  If (I < 0) Or (I >= Docs[W].NLines) Then Exit;
  If Length(S) > MAXLEN Then S := Copy(S, 1, MAXLEN);
  P := Pointer(LineAddr(W, I));
  If P^ = S Then Exit;
  URec(W, U_SET, I, P^);
  P^ := S;
  Touch(W, I + 1);
End;

{ nouveau document vide de capacite C (aucune ligne) }
Function DocInit(W, C : LongInt) : Boolean;
Var K : LongInt;
Begin
  DocInit := False;
  If C < 256 Then C := 256;
  Docs[W].Mem := AllocBlock(BlockSize(C));
  If Docs[W].Mem = 0 Then Exit;
  Docs[W].Cap := C;
  SetLayout(W);
  { cases libres : C-1 ... 0 (la case 0 sort en premier) }
  For K := 0 To C - 1 Do WrL(Docs[W].Mem + Docs[W].FreeOfs + K * 4, C - 1 - K);
  Docs[W].FreeCnt := C;
  Docs[W].NLines := 0;
  Docs[W].StValid := 0;
  UndoAlloc(W);
  DocInit := True;
End;

Procedure DocFree(W : LongInt);
Begin
  If Docs[W].Mem <> 0 Then Dummy := DosFreeMem(Docs[W].Mem);
  Docs[W].Mem := 0;
  Docs[W].Cap := 0;
  Docs[W].NLines := 0;
  UndoFree(W);
End;

{ doubler la capacite }
Function DocGrow(W : LongInt) : Boolean;
Var NC, NM, K, OldCap, OldMem, OldIdx, OldSt : LongInt;
Begin
  DocGrow := False;
  OldCap := Docs[W].Cap;
  NC := OldCap * 2;
  NM := AllocBlock(BlockSize(NC));
  If NM = 0 Then Exit;
  OldMem := Docs[W].Mem;
  OldIdx := OldMem + Docs[W].IdxOfs;
  OldSt := OldMem + Docs[W].StOfs;
  MemMove(OldMem, NM, OldCap * SLOT);
  Docs[W].Mem := NM;
  Docs[W].Cap := NC;
  SetLayout(W);
  MemMove(OldIdx, NM + Docs[W].IdxOfs, OldCap * 4);
  MemMove(OldSt, NM + Docs[W].StOfs, OldCap);
  { nouvelles cases libres OldCap..NC-1, au-dessous des anciennes libres }
  MemMove(OldMem + OldCap * SLOT + OldCap * 4, NM + Docs[W].FreeOfs + (NC - OldCap) * 4, Docs[W].FreeCnt * 4);
  For K := 0 To NC - OldCap - 1 Do WrL(NM + Docs[W].FreeOfs + K * 4, NC - 1 - K);
  Docs[W].FreeCnt := Docs[W].FreeCnt + NC - OldCap;
  Dummy := DosFreeMem(OldMem);
  DocGrow := True;
End;

{ inserer la ligne S avant la ligne I (I = NLines : a la fin) }
Function DocIns(W, I : LongInt; S : String) : Boolean;
Var Sl, A : LongInt;
Begin
  DocIns := False;
  If Docs[W].FreeCnt = 0 Then
    If Not DocGrow(W) Then
    Begin
      ShowMsg(Acc('M^emoire insuffisante : le fichier est trop grand.'), PRODUCT, MB_OK Or MB_ERROR);
      Exit;
    End;
  Dec(Docs[W].FreeCnt);
  Sl := RdL(Docs[W].Mem + Docs[W].FreeOfs + Docs[W].FreeCnt * 4);
  A := Docs[W].Mem + Docs[W].IdxOfs;
  MemMove(A + I * 4, A + (I + 1) * 4, (Docs[W].NLines - I) * 4);
  WrL(A + I * 4, Sl);
  Inc(Docs[W].NLines);
  WrB(Docs[W].Mem + Sl * SLOT, 0);
  PutLine(W, I, S);
  URec(W, U_INS, I, '');
  Touch(W, I);
  If Not UndoOff Then LineShift(W, I, 1);
  DocIns := True;
End;

Procedure DocDel(W, I : LongInt);
Var A : LongInt;
Begin
  If (I < 0) Or (I >= Docs[W].NLines) Then Exit;
  URec(W, U_DEL, I, GetLine(W, I));
  A := Docs[W].Mem + Docs[W].IdxOfs;
  WrL(Docs[W].Mem + Docs[W].FreeOfs + Docs[W].FreeCnt * 4, SlotOf(W, I));
  Inc(Docs[W].FreeCnt);
  MemMove(A + (I + 1) * 4, A + I * 4, (Docs[W].NLines - I - 1) * 4);
  Dec(Docs[W].NLines);
  Touch(W, I);
  LineShift(W, I, -1);
End;

Function UndoAvail(W : LongInt) : Boolean;
Begin
  UndoAvail := (W >= 0) And (Docs[W].Kind = DK_TEXT) And (Docs[W].ULen > 0);
End;

Function RedoAvail(W : LongInt) : Boolean;
Begin
  RedoAvail := (W >= 0) And (Docs[W].Kind = DK_TEXT) And (Docs[W].RLen > 0);
End;

{ defaire le dernier groupe du journal Annuler (Redo faux) ou Retablir
  (Redo vrai) ; rend faux si le journal est vide }
Function UndoStep(W : LongInt; Redo : Boolean) : Boolean;
Var M, G, H, N, Kind, Line, K, X, Y : LongInt; S : String;
Begin
  UndoStep := False;
  If (W < 0) Or (Docs[W].Kind <> DK_TEXT) Then Exit;
  If Redo Then Begin M := Docs[W].RMem; N := Docs[W].RLen; End
  Else Begin M := Docs[W].UMem; N := Docs[W].ULen; End;
  If (M = 0) Or (N <= 0) Then Exit;
  G := TopGrp(M, N);
  Inc(UGrpSeq);
  Docs[W].UCurGrp := UGrpSeq;
  Docs[W].UBroken := False;
  UBegX := Docs[W].CX; UBegY := Docs[W].CY;
  If Redo Then UTarget := 2 Else UTarget := 1;
  X := Docs[W].CX; Y := Docs[W].CY;
  While (N > 0) And (TopGrp(M, N) = G) Do
  Begin
    H := M + N - UHDR;
    Kind := RdB(H);
    K := RdB(H + 1);
    Line := RdL(H + 2);
    X := RdL(H + 10); Y := RdL(H + 14);
    S := '';
    For N := 1 To K Do S := S + Chr(RdB(H - K + N - 1));
    N := H - K - 1 - M;
    If Redo Then Docs[W].RLen := N Else Docs[W].ULen := N;
    Case Kind Of
      U_SET : SetLine(W, Line, S);
      U_INS : DocDel(W, Line);
      U_DEL : If DocIns(W, Line, S) Then ;
    End;
    If Redo Then N := Docs[W].RLen Else N := Docs[W].ULen;
  End;
  UTarget := 0;
  Docs[W].UTypeLine := -1;
  Docs[W].SelOn := False;
  If Docs[W].NLines = 0 Then
  Begin
    UndoOff := True;
    If DocIns(W, 0, '') Then ;
    UndoOff := False;
  End;
  Docs[W].CX := X; Docs[W].CY := Y;
  { le texte est-il revenu a l'etat enregistre ? }
  Docs[W].Modified := TopGrp(Docs[W].UMem, Docs[W].ULen) <> Docs[W].SavedGrp;
  UndoStep := True;
End;

{ a l'enregistrement : l'etat courant devient l'etat "non modifie" }
Procedure UndoMarkSaved(W : LongInt);
Begin
  Docs[W].SavedGrp := TopGrp(Docs[W].UMem, Docs[W].ULen);
  Docs[W].UTypeLine := -1;
  Docs[W].UCurGrp := 0;
End;


{ ==================================================================== }
{ Langages : noms, extensions, mots-clefs                               }
{ ==================================================================== }

Const
  LangName : Array[0..NLANG - 1] Of String[22] = ('Texte brut', 'Pascal', 'C', 'C++', 'C#', 'JavaScript',
    'TypeScript', 'JSON', 'JSON avec commentaires', 'Python', 'Markdown', 'HTML', 'XML', 'CSS', 'Ada',
    'Modula-2', 'Oberon', 'Fortran', 'COBOL', 'BASIC', 'Rexx', 'Batch (CMD)', 'Assembleur', 'Ini', 'Diff', 'Java',
    'Ruby', 'Perl', 'PHP', 'Rust', 'PL/I');
  LangId : Array[0..NLANG - 1] Of String[12] = ('plaintext', 'pascal', 'c', 'cpp', 'csharp', 'javascript',
    'typescript', 'json', 'jsonc', 'python', 'markdown', 'html', 'xml', 'css', 'ada', 'modula2', 'oberon',
    'fortran', 'cobol', 'basic', 'rexx', 'bat', 'asm', 'ini', 'diff', 'java', 'ruby', 'perl', 'php', 'rust', 'pli');
  LangExt : Array[0..NLANG - 1] Of String[72] = (' .TXT .LOG .TEXT ', ' .PAS .PP .DPR .LPR .INC ', ' .C .H ',
    ' .CPP .CC .CXX .HPP .HXX .HH .C++ ', ' .CS ', ' .JS .MJS .CJS .JSX ', ' .TS .TSX .MTS ', ' .JSON .MAP ',
    ' .JSONC .JSN .CODE-WORKSPACE .CWS ', ' .PY .PYW ', ' .MD .MARKDOWN .MKD ', ' .HTM .HTML .XHTML .ASPX .ASCX .MASTER .ASP .ASMX .CSHTML .RAZOR ',
    ' .XML .XSL .XSD .SVG .CSPROJ .PLIST ', ' .CSS ', ' .ADB .ADS .ADA ', ' .MOD .DEF .MI ',
    ' .OBN .OB2 .OBERON ', ' .F .FOR .F77 .F90 .F95 .FTN ', ' .CBL .COB .CPY ', ' .BAS .BI ',
    ' .REX .REXX .ERX ', ' .CMD .BAT .SYS ', ' .ASM .S .A86 ', ' .INI .CFG .RC .GITCONFIG .EDITORCONFIG ',
    ' .DIFF .PATCH .REJ ', ' .JAVA ', ' .RB .RBW .RAKE .GEMSPEC ', ' .PL .PM .T .POD ', ' .PHP .PHTML .PHP3 .PHP4 .PHP5 ',
    ' .RS ', ' .PLI .PL1 ');
  { commentaire de ligne (Ctrl+/) ; '' : commentaire de bloc }
  LangCmt : Array[0..NLANG - 1] Of String[4] = ('', '//', '//', '//', '//', '//', '//', '', '//', '#', '',
    '', '', '', '--', '', '', '!', '*>', '''', '', 'REM ', ';', ';', '', '//', '#', '#', '//', '//', '');
  LangBlkO : Array[0..NLANG - 1] Of String[4] = ('', '{', '/*', '/*', '/*', '/*', '/*', '', '/*', '', '<!--',
    '<!--', '<!--', '/*', '', '(*', '(*', '', '', '', '/*', '', '', '', '', '/*', '', '', '/*', '/*', '/*');
  LangBlkC : Array[0..NLANG - 1] Of String[4] = ('', '}', '*/', '*/', '*/', '*/', '*/', '', '*/', '', '-->',
    '-->', '-->', '*/', '', '*)', '*)', '', '', '', '*/', '', '', '', '', '*/', '', '', '*/', '*/', '*/');

  { mots-clefs (en minuscules pour les langages sans casse) }
  KwPas1 = ' and array as asm begin case class const constructor destructor div do downto else end except ' +
           'exports file finalization finally for function goto if implementation in inherited initialization ';
  KwPas2 = ' inline interface is label library mod nil not object of on or out packed procedure program ' +
           'property raise record repeat set shl shr then threadvar to try type unit until uses var while with xor ';
  KwPas3 = ' absolute abstract external forward override private protected public published virtual ' +
           'string far near interrupt assembler cdecl stdcall ';
  TyPas = ' integer longint word byte shortint smallint cardinal real double single extended boolean char ' +
          'pointer text comp currency int64 qword ansistring widechar pchar true false writeln write readln read ';
  KwC1 = ' auto break case const continue default do else enum extern for goto if inline register restrict ' +
         'return sizeof static struct switch typedef union volatile while ';
  TyC = ' char double float int long short signed unsigned void size_t file bool true false null _bool ' +
        'printf scanf malloc free ';
  KwCpp = ' alignas alignof and asm catch class constexpr const_cast decltype delete dynamic_cast explicit ' +
          'export friend mutable namespace new noexcept not nullptr operator or override private protected ' +
          'public reinterpret_cast static_assert static_cast template this throw try typeid typename using virtual ';
  TyCpp = ' bool std string vector map list set cout cin cerr endl wchar_t auto true false size_t ' +
          'char double float int long short signed unsigned void ';
  KwCs1 = ' abstract as base break case catch checked class const continue default delegate do else ' +
          'enum event explicit extern false finally fixed for foreach goto if implicit in interface ';
  KwCs2 = ' internal is lock namespace new null operator out override params private protected public ' +
          'readonly ref return sealed sizeof stackalloc static struct switch this throw true try ';
  KwCs3 = ' typeof unchecked unsafe using virtual volatile while async await get set init value ' +
          'partial record when where yield nameof global with ';
  TyCs = ' bool byte char decimal double float int long object sbyte short string uint ulong ushort void ' +
         'var dynamic Console Math String List Dictionary Exception Task DateTime StringBuilder ';
  KwJava = ' abstract assert break case catch class const continue default do else enum extends final ' +
           'finally for goto if implements import instanceof interface native new package private protected ';
  KwJava2 = ' public return static strictfp super switch synchronized this throw throws transient try ' +
            'volatile while var record yield ';
  TyJava = ' boolean byte char double float int long short void String Object System Integer true false null ';
  KwJs = ' break case catch class const continue debugger default delete do else export extends finally ' +
         'for function if import in instanceof let new return super switch this throw try typeof var void ';
  KwJs2 = ' while with yield async await of static get set from ';
  TyJs = ' true false null undefined NaN Infinity console Math JSON Object Array String Number Boolean ' +
         'Promise Date RegExp Error Map Set require module exports process window document ';
  KwTs = ' interface type enum implements namespace declare readonly private public protected abstract ' +
         'as keyof is infer ';
  TyTs = ' any number string boolean never unknown void object symbol bigint ';
  KwPy = ' and as assert async await break class continue def del elif else except finally for from ' +
         'global if import in is lambda nonlocal not or pass raise return try while with yield match case ';
  TyPy = ' False None True print len range int str float list dict set tuple bool object self open ' +
         'input type isinstance super Exception enumerate zip map filter sorted min max sum abs ';
  KwAda1 = ' abort abs abstract accept access aliased all and array at begin body case constant declare ' +
           'delay delta digits do else elsif end entry exception exit for function generic goto if in ';
  KwAda2 = ' interface is limited loop mod new not null of or others out overriding package pragma ' +
           'private procedure protected raise range record rem renames requeue return reverse select ';
  KwAda3 = ' separate some subtype synchronized tagged task terminate then type until use when while ' +
           'with xor ';
  TyAda = ' integer natural positive float boolean character string duration true false ada text_io ' +
          'put_line put get get_line new_line integer_io float_io ';
  KwM2 = ' AND ARRAY BEGIN BY CASE CONST DEFINITION DIV DO ELSE ELSIF END EXIT EXPORT FOR FROM IF ' +
         'IMPLEMENTATION IMPORT IN LOOP MOD MODULE NOT OF OR POINTER PROCEDURE QUALIFIED RECORD REPEAT ';
  KwM22 = ' RETURN SET THEN TO TYPE UNTIL VAR WHILE WITH IS ';
  TyM2 = ' INTEGER CARDINAL REAL LONGREAL LONGINT SHORTINT BOOLEAN CHAR BITSET BYTE TRUE FALSE NIL ABS CHR ' +
         'ORD INC DEC HALT NEW DISPOSE WriteString WriteLn WriteInt WriteCard InOut Out In ';
  KwF1 = ' program end subroutine function call return if then else elseif endif do enddo continue ' +
         'goto stop print write read format dimension parameter common data implicit none open close ';
  KwF2 = ' include module use contains while select case pause entry save equivalence external intrinsic ';
  TyF = ' integer real double precision complex logical character .true. .false. .and. .or. .not. .eq. ' +
        '.ne. .lt. .le. .gt. .ge. ';
  KwCob1 = ' identification division program-id author environment configuration input-output ' +
           'file-control data working-storage linkage local-storage section procedure pic picture value ';
  KwCob2 = ' display accept move to add subtract multiply divide giving compute if else end-if perform ' +
           'until varying from by stop run goback copy file fd select assign open close read write rewrite ';
  KwCob3 = ' at end not evaluate when other end-evaluate end-perform call using returning occurs times ' +
           'redefines string unstring into inspect initialize set true false zero zeros space spaces upon ';
  TyCob = ' comp comp-3 binary packed-decimal index usage is are then also through thru ';
  KwBas1 = ' print input let if then else elseif end endif for to step next while wend do loop until ' +
           'goto gosub return dim as sub function declare call select case const rem cls locate color ';
  KwBas2 = ' screen open close line get put data read restore randomize exit shared static type and or ' +
           'not mod xor swap beep sleep system ';
  TyBas = ' integer string single double long int rnd len mid$ left$ right$ chr$ asc str$ val abs sqr ' +
          'sin cos tan timer inkey$ ucase$ lcase$ ';
  KwRexx = ' address arg call do drop else end exit forever if interpret iterate leave nop numeric options ' +
           'otherwise parse procedure pull push queue return say select signal then to trace until upper ';
  KwRexx2 = ' value var when while with expose by for over ';
  TyRexx = ' abbrev abs center copies date datatype delstr delword left length lineout linein pos right ' +
           'space strip substr time translate trunc verify word words wordpos rxfuncadd sysloadfuncs ';
  KwBat = ' echo set if else goto call rem for in do not exist errorlevel equ neq lss leq gtr geq shift ' +
          'pause cls cd chdir md mkdir rd rmdir copy del erase dir type move ren setlocal endlocal exit ';
  KwBat2 = ' start title path prompt detach extproc defined ';
  KwAsm1 = ' mov push pop call ret jmp je jne jz jnz jc jnc ja jb jae jbe jg jl jge jle loop int iret add ' +
           'sub mul imul div idiv inc dec and or xor not neg shl shr sal sar rol ror cmp test lea nop cli ';
  KwAsm2 = ' sti hlt in out rep repe repne movsb movsw movsd stosb stosw stosd lodsb lodsw cld std xchg ' +
           'cbw cwd cdq enter leave pushad popad pushf popf movzx movsx ';
  TyAsm1 = ' eax ebx ecx edx esi edi ebp esp ax bx cx dx si di bp sp al ah bl bh cl ch dl dh cs ds es fs ' +
           'gs ss db dw dd dq byte word dword ptr offset proc endp segment ends assume org equ model ';
  TyAsm2 = ' code data stack end .model .code .data .stack public extrn include macro endm near far ';
  { Ruby (extension os2zero.ruby) }
  KwRb1 = ' alias and begin break case class def defined do else elsif end ensure false for if in module ' +
          'next nil not or redo rescue retry return self super then true undef unless until when while yield ';
  KwRb2 = ' BEGIN END __FILE__ __LINE__ __method__ lambda proc loop raise require require_relative include ' +
          'extend attr_accessor attr_reader attr_writer private public protected ';
  TyRb = ' puts print p gets format sprintf new each map select times Integer Float String Array Hash ' +
         'Symbol Struct Range Comparable Enumerable Kernel Math Time File IO Dir STDOUT STDIN ARGV ENV ';
  { Perl (extension os2zero.perl) }
  KwPl1 = ' my our local sub if elsif else unless while until for foreach do last next redo return package ' +
          'use no require BEGIN END and or not xor eq ne lt gt le ge cmp x wantarray __END__ __DATA__ ';
  TyPl1 = ' print printf say chomp chop split join push pop shift unshift keys values each exists delete ' +
          'defined length substr index sprintf open close die warn eval sort reverse map grep scalar ref ';
  TyPl2 = ' bless time localtime lc uc lcfirst ucfirst abs int sqrt binmode readline STDIN STDOUT STDERR ' +
          'strict warnings utf8 constant ';
  { PHP (extension os2zero.php ; mots en minuscules : PHP ignore leur casse) }
  KwPhp1 = ' abstract and as break callable case catch class clone const continue declare default do echo ' +
           'else elseif empty enddeclare endfor endforeach endif endswitch endwhile enum extends final ';
  KwPhp2 = ' finally fn for foreach function global goto if implements include include_once instanceof ' +
           'insteadof interface isset list match namespace new or print private protected public readonly ';
  KwPhp3 = ' require require_once return static switch throw trait try unset use var while xor yield die exit ';
  TyPhp = ' int float string bool array object mixed void null true false self parent iterable never ' +
          'strlen count printf sprintf str_repeat implode explode htmlspecialchars round date in_array ';
  { Rust (extension os2zero.rust) }
  KwRs1 = ' as async await break const continue crate dyn else enum extern false fn for if impl in let loop ' +
          'match mod move mut pub ref return self Self static struct super trait true type unsafe use where while ';
  TyRs = ' i8 i16 i32 i64 i128 isize u8 u16 u32 u64 u128 usize f32 f64 bool char str String Vec Option Some ' +
         'None Result Ok Err Box HashMap Rc RefCell ';
  { PL/I (extension os2zero.pl1 ; mots en minuscules : PL/I ignore leur casse) }
  KwPli1 = ' procedure proc begin end declare dcl do while until to by if then else select when otherwise ' +
           'call return go goto stop leave iterate on signal revert put get edit list data skip page line ';
  KwPli2 = ' file open close read write allocate free options main recursive returns entry initial init ' +
           'like based static automatic external internal controlled label format into from set ';
  TyPli1 = ' pointer ptr character char varying fixed float binary bin decimal dec bit area offset ' +
           'complex real picture pic ';
  TyPli2 = ' substr length index verify translate trim mod abs max min sqrt sum date time null addr string ' +
           'repeat hbound lbound dim round floor ceil sysprint sysin endfile conversion zerodivide ';
  { Oberon (extension os2zero.oberon) : Oberon, Oberon-2, Oberon-07 }
  KwOb = ' ARRAY BEGIN BY CASE CONST DIV DO ELSE ELSIF END EXIT FOR IF IMPORT IN IS LOOP MOD MODULE OF OR ' +
         'POINTER PROCEDURE RECORD REPEAT RETURN THEN TO TYPE UNTIL VAR WHILE WITH ';
  TyOb1 = ' BOOLEAN CHAR INTEGER REAL LONGINT LONGREAL SHORTINT SET BYTE TRUE FALSE NIL ABS ASH ASR ASSERT ' +
          'CAP CHR COPY DEC ENTIER EXCL FLOOR FLT HALT INC INCL LEN LONG LSL MAX MIN NEW ODD ORD ';
  TyOb2 = ' PACK ROR SHORT SIZE UNPK SYSTEM Out In Texts Math Strings Files Int Real Ln String Char ';

{ langage d'un nom de fichier }
Function LangOfName(N : String) : LongInt;
Var E, U : String; K : LongInt;
Begin
  LangOfName := LG_TEXT;
  U := UpStr(NameOf(N));
  If (U = 'MAKEFILE') Or (U = 'CONFIG.SYS') Or (U = 'STARTUP.CMD') Then
  Begin
    If U = 'MAKEFILE' Then LangOfName := LG_TEXT Else LangOfName := LG_BAT;
    Exit;
  End;
  If (U = '.GITIGNORE') Or (U = '.GITATTRIBUTES') Then
  Begin
    LangOfName := LG_INI;
    Exit;
  End;
  If (U = 'GEMFILE') Or (U = 'RAKEFILE') Then
  Begin
    LangOfName := LG_RUBY;
    Exit;
  End;
  If (U = 'SETTINGS.JSON') Or (U = 'TASKS.JSON') Or (U = 'LAUNCH.JSON') Or (U = 'KEYBINDINGS.JSON') Or
     (U = 'TSCONFIG.JSON') Or (U = 'JSCONFIG.JSON') Then
  Begin
    LangOfName := LG_JSONC;
    Exit;
  End;
  E := ExtOf(N);
  If E = '' Then Exit;
  For K := 0 To NLANG - 1 Do
    If Pos(' ' + E + ' ', LangExt[K]) > 0 Then
    Begin
      LangOfName := K;
      Exit;
    End;
End;

{ langage d'un identificateur de VS Code ("csharp", "pascal"...) ou de son nom }
Function LangOfId(S : String) : LongInt;
Var K : LongInt;
Begin
  LangOfId := -1;
  S := LowStr(Trim(S));
  For K := 0 To NLANG - 1 Do
    If (LangId[K] = S) Or (LowStr(LangName[K]) = S) Then
    Begin
      LangOfId := K;
      Exit;
    End;
  If (S = 'c#') Or (S = 'cs') Then LangOfId := LG_CS
  Else If (S = 'js') Then LangOfId := LG_JS
  Else If (S = 'py') Then LangOfId := LG_PY
  Else If (S = 'md') Then LangOfId := LG_MD
  Else If (S = 'text') Or (S = 'txt') Then LangOfId := LG_TEXT
  Else If (S = 'cmd') Or (S = 'batch') Then LangOfId := LG_BAT
  Else If (S = 'ts') Then LangOfId := LG_TS
  Else If (S = 'rb') Then LangOfId := LG_RUBY
  Else If (S = 'rs') Then LangOfId := LG_RUST
  Else If (S = 'pl1') Or (S = 'pl/1') Or (S = 'pl/i') Then LangOfId := LG_PLI
  Else If (S = 'ob2') Or (S = 'obn') Then LangOfId := LG_OBERON;
End;

{ le langage ignore-t-il la casse ? }
Function LangNoCase(L : LongInt) : Boolean;
Begin
  LangNoCase := L In [LG_PASCAL, LG_ADA, LG_FORTRAN, LG_COBOL, LG_BASIC, LG_REXX, LG_BAT, LG_ASM, LG_HTML, LG_CSS,
                      LG_PHP, LG_PLI];
End;

Function InList(Const W, L : String) : Boolean;
Begin
  InList := Pos(' ' + W + ' ', L) > 0;
End;

{ classe d'un mot : C_KW, C_TYPE ou C_TEXT }
Function WordClass(Lang : LongInt; W : String) : LongInt;
Var R : LongInt;
Begin
  R := C_TEXT;
  If Length(W) > 30 Then
  Begin
    WordClass := R;
    Exit;
  End;
  If LangNoCase(Lang) Then W := LowStr(W);
  Case Lang Of
    LG_PASCAL :
      If InList(W, KwPas1) Or InList(W, KwPas2) Or InList(W, KwPas3) Then R := C_KW
      Else If InList(W, TyPas) Then R := C_TYPE;
    LG_C :
      If InList(W, KwC1) Then R := C_KW Else If InList(W, LowStr(TyC)) Or InList(W, TyC) Then R := C_TYPE
      Else If W = 'NULL' Then R := C_TYPE;
    LG_CPP :
      If InList(W, KwC1) Or InList(W, KwCpp) Then R := C_KW Else If InList(W, TyCpp) Then R := C_TYPE
      Else If W = 'NULL' Then R := C_TYPE;
    LG_CS :
      If InList(W, KwCs1) Or InList(W, KwCs2) Or InList(W, KwCs3) Then R := C_KW
      Else If InList(W, TyCs) Then R := C_TYPE;
    LG_JAVA :
      If InList(W, KwJava) Or InList(W, KwJava2) Then R := C_KW Else If InList(W, TyJava) Then R := C_TYPE;
    LG_JS :
      If InList(W, KwJs) Or InList(W, KwJs2) Then R := C_KW Else If InList(W, TyJs) Then R := C_TYPE;
    LG_TS :
      If InList(W, KwJs) Or InList(W, KwJs2) Or InList(W, KwTs) Then R := C_KW
      Else If InList(W, TyJs) Or InList(W, TyTs) Then R := C_TYPE;
    LG_JSON, LG_JSONC :
      If (W = 'true') Or (W = 'false') Or (W = 'null') Then R := C_KW;
    LG_PY :
      If InList(W, KwPy) Then R := C_KW Else If InList(W, TyPy) Then R := C_TYPE;
    LG_ADA :
      If InList(W, KwAda1) Or InList(W, KwAda2) Or InList(W, KwAda3) Then R := C_KW
      Else If InList(W, TyAda) Then R := C_TYPE;
    LG_M2 :
      If InList(W, KwM2) Or InList(W, KwM22) Then R := C_KW Else If InList(W, TyM2) Then R := C_TYPE;
    LG_OBERON :
      If InList(W, KwOb) Then R := C_KW Else If InList(W, TyOb1) Or InList(W, TyOb2) Then R := C_TYPE;
    LG_RUBY :
      If InList(W, KwRb1) Or InList(W, KwRb2) Then R := C_KW Else If InList(W, TyRb) Then R := C_TYPE;
    LG_PERL :
      If InList(W, KwPl1) Then R := C_KW Else If InList(W, TyPl1) Or InList(W, TyPl2) Then R := C_TYPE;
    LG_PHP :
      If InList(W, KwPhp1) Or InList(W, KwPhp2) Or InList(W, KwPhp3) Then R := C_KW
      Else If InList(W, TyPhp) Then R := C_TYPE;
    LG_RUST :
      If InList(W, KwRs1) Then R := C_KW Else If InList(W, TyRs) Then R := C_TYPE;
    LG_PLI :
      If InList(W, KwPli1) Or InList(W, KwPli2) Then R := C_KW
      Else If InList(W, TyPli1) Or InList(W, TyPli2) Then R := C_TYPE;
    LG_FORTRAN :
      If InList(W, KwF1) Or InList(W, KwF2) Then R := C_KW Else If InList(W, TyF) Then R := C_TYPE;
    LG_COBOL :
      If InList(W, KwCob1) Or InList(W, KwCob2) Or InList(W, KwCob3) Then R := C_KW
      Else If InList(W, TyCob) Then R := C_TYPE;
    LG_BASIC :
      If InList(W, KwBas1) Or InList(W, KwBas2) Then R := C_KW Else If InList(W, TyBas) Then R := C_TYPE;
    LG_REXX :
      If InList(W, KwRexx) Or InList(W, KwRexx2) Then R := C_KW Else If InList(W, TyRexx) Then R := C_TYPE;
    LG_BAT :
      If InList(W, KwBat) Or InList(W, KwBat2) Then R := C_KW;
    LG_ASM :
      If InList(W, KwAsm1) Or InList(W, KwAsm2) Then R := C_KW
      Else If InList(W, TyAsm1) Or InList(W, TyAsm2) Then R := C_TYPE;
  End;
  WordClass := R;
End;

{ ==================================================================== }
{ Extensions integrees (prises en charge des langages)                  }
{ ==================================================================== }
{ Chaque extension est une ligne des tableaux suivants : identifiant
  (os2zero.xxx), nom, categorie de VS Code (--category), langages
  qu'elle colore (ExtLangs : numeros LG_* sur deux chiffres), outils
  qu'elle appelle (ExtTool, separes par des espaces : ceux de ToolFor
  pour Executer, GIT.EXE pour le controle de code source), exemple a
  ouvrir depuis sa page de details, description et ce que reconnait sa
  coloration (francais et anglais). Une extension desactivee (bouton
  Desactiver de la page de details, CODE.INI) laisse ses langages en
  texte brut et Executer refuse ses fichiers ; --disable-extensions les
  desactive toutes pour la session. }

Const
  NEXT = 21;
  EX_TS = 4; EX_RUBY = 6; EX_PERL = 7; EX_PHP = 8; EX_RUST = 9; EX_OBERON = 15; EX_PLI = 16;
  EX_GIT = 19; EX_THEME = 20;
  ExtIds : Array[0..NEXT - 1] Of String[40] = ('os2zero.pascal', 'os2zero.csharp', 'os2zero.cpptools',
    'os2zero.javascript', 'os2zero.typescript', 'os2zero.python', 'os2zero.ruby', 'os2zero.perl', 'os2zero.php',
    'os2zero.rust', 'os2zero.markdown', 'os2zero.html-css', 'os2zero.json', 'os2zero.ada', 'os2zero.modula2',
    'os2zero.oberon', 'os2zero.pl1', 'os2zero.fortran-cobol', 'os2zero.basic-rexx-cmd', 'os2zero.git',
    'os2zero.theme-warp');
  ExtNames : Array[0..NEXT - 1] Of String[40] = ('Pascal (OS2PC)', 'C# (Zero C#, CSC)', 'C/C++ (CPPC)',
    'JavaScript (NODE)', 'TypeScript (TSC)', 'Python (PYTHON3)', 'Ruby (RUBYC)', 'Perl (PERL)', 'PHP (WEBSRV)',
    'Rust (RUSTC)', 'Markdown', 'HTML / XML / CSS', 'JSON avec commentaires', 'Ada (ADAC)', 'Modula-2 (MODULA2C)',
    'Oberon (OBERONC)', 'PL/I (PL1C)', 'Fortran / COBOL', 'BASIC / Rexx / CMD', 'Git (Zero Git)', 'Th'#138'me OS/2 Warp');
  ExtCat : Array[0..NEXT - 1] Of String[24] = ('Programming Languages', 'Programming Languages',
    'Programming Languages', 'Programming Languages', 'Programming Languages', 'Programming Languages',
    'Programming Languages', 'Programming Languages', 'Programming Languages', 'Programming Languages',
    'Programming Languages', 'Programming Languages', 'Programming Languages', 'Programming Languages',
    'Programming Languages', 'Programming Languages', 'Programming Languages', 'Programming Languages',
    'Programming Languages', 'SCM Providers', 'Themes');
  ExtLangs : Array[0..NEXT - 1] Of String[8] = ('01', '04', '0203', '05', '06', '09', '26', '27', '28', '29',
    '10', '111213', '0708', '14', '15', '16', '30', '1718', '192021', '', '');
  ExtTool : Array[0..NEXT - 1] Of String[40] = ('OS2PC.EXE', 'CSC.EXE', 'CPPC.EXE', 'NODE.EXE', 'TSC.EXE',
    'PYTHON3.EXE', 'RUBYC.EXE', 'PERL.EXE', 'WEBSRV.EXE', 'RUSTC.EXE', '', '', '', 'ADAC.EXE', 'MODULA2C.EXE',
    'OBERONC.EXE', 'PL1C.EXE', 'F77C.EXE COBOLC.EXE', 'QBASIC.EXE PMREXX.EXE CMD.EXE', 'GIT.EXE', '');
  ExtAbbr : Array[0..NEXT - 1] Of String[6] = ('PAS', 'C#', 'C++', 'JS', 'TS', 'PY', 'RB', 'PL', 'PHP', 'RS',
    'MD', 'HTML', '{ }', 'ADA', 'M2', 'OB', 'PL/I', 'F77', 'CMD', 'GIT', 'WARP');
  ExtSample : Array[0..NEXT - 1] Of String[24] = ('C:\VSCODE\BONJOUR.PAS', 'C:\CSHARP\BONJOUR.CS',
    'C:\CPP\BONJOUR.CPP', 'C:\NODEJS\BONJOUR.JS', 'C:\TS\BONJOUR.TS', 'C:\PYTHON\BONJOUR.PY',
    'C:\RUBY\BONJOUR.RB', 'C:\PERL\BONJOUR.PL', 'C:\PHP\BONJOUR.PHP', 'C:\RUST\BONJOUR.RS',
    'C:\VSCODE\LISEZMOI.MD', '', 'C:\VSCODE\TASKS.JSN', 'C:\ADA\BONJOUR.ADB', 'C:\MODULA2\BONJOUR.MOD',
    'C:\OBERON\HELLO.OBN', 'C:\PL1\BONJOUR.PLI', 'C:\F77\BONJOUR.F', 'C:\PMREXX\BONJOUR.CMD', '', '');
  ExtDescF : Array[0..NEXT - 1] Of String[200] = (
    'Langage Pascal (Turbo Pascal, Free Pascal, OS2PC) : coloration, plan des proc'#130'dures et des fonctions, compilation par OS2PC.EXE puis ex'#130'cution du programme.',
    'Langage C# : coloration, plan des classes et des m'#130'thodes, compilation par Zero C# (CSC.EXE) puis ex'#130'cution du programme.',
    'Langages C et C++ : coloration, directives du pr'#130'processeur, plan des fonctions et des classes, compilation par CPPC.EXE.',
    'Langage JavaScript : coloration (gabarits `...`), plan des fonctions, ex'#130'cution du script par Zero Node.js (NODE.EXE) dans le terminal.',
    'Langage TypeScript : coloration (types, interfaces, d'#130'corateurs), plan, compilation par Zero TypeScript (TSC.EXE) en ex'#130'cutable OS/2.',
    'Langage Python : coloration (cha'#140'nes triples, d'#130'corateurs), plan des fonctions et des classes, ex'#130'cution par PYTHON3.EXE.',
    'Langage Ruby : coloration (symboles, variables @ et $, =begin/=end), plan des m'#130'thodes, classes et modules, compilation par RUBYC.EXE.',
    'Langage Perl 5 : coloration (variables $ @ %, expressions r'#130'guli'#138'res, POD), plan des sous-programmes, ex'#130'cution par Zero Perl (PERL.EXE).',
    'Langage PHP : coloration du code entre <?php et ?> et du HTML autour, plan des fonctions et des classes, ex'#130'cution par le PHP du Serveur Web (WEBSRV /PSP).',
    'Langage Rust : coloration (dur'#130'es de vie, macros !, attributs #[...]), plan des fonctions, structures et traits, compilation par RUSTC.EXE.',
    'Documents Markdown : coloration des titres, listes, citations, code et emphase ; plan des titres.',
    'Langages HTML, XML et CSS : coloration des balises, des attributs et des r'#138'gles ; plan des titres et des r'#138'gles.',
    'Fichiers JSON et JSON avec commentaires (settings.json, tasks.json, launch.json) : coloration des cl'#130's et des valeurs.',
    'Langage Ada : coloration, plan des paquetages, proc'#130'dures et types, compilation par ADAC.EXE puis ex'#130'cution.',
    'Langage Modula-2 : coloration (commentaires imbriqu'#130's), plan des modules et des proc'#130'dures, compilation par MODULA2C.EXE.',
    'Langages Oberon, Oberon-2 et Oberon-07 : coloration (commentaires imbriqu'#130's), plan, compilation par OBERONC.EXE puis ex'#130'cution.',
    'Langage PL/I : coloration (DECLARE, PUT EDIT, %INCLUDE), plan des proc'#130'dures, compilation par PL1C.EXE puis ex'#130'cution.',
    'Langages Fortran 77/90 et COBOL : coloration (colonnes de COBOL), plan, compilation par F77C.EXE et COBOLC.EXE.',
    'BASIC, Rexx et fichiers de commandes : coloration, '#130'tiquettes, ex'#130'cution par QBASIC (ou GWBASIC), PMREXX et CMD.EXE.',
    'Contr'#147'le de code source par Zero Git (GIT.EXE) : '#130'tat, indexer, valider, branches, pull et push, comparaison.',
    'Th'#138'me de couleurs OS/2 Warp : panneaux gris en relief, s'#130'lection bleu fonc'#130', 16 couleurs.');
  ExtDescE : Array[0..NEXT - 1] Of String[200] = (
    'Pascal language (Turbo Pascal, Free Pascal, OS2PC): highlighting, outline of procedures and functions, build with OS2PC.EXE then run.',
    'C# language: highlighting, outline of classes and methods, build with Zero C# (CSC.EXE) then run.',
    'C and C++ languages: highlighting, preprocessor directives, outline of functions and classes, build with CPPC.EXE.',
    'JavaScript language: highlighting (`...` templates), outline of functions, run the script with Zero Node.js (NODE.EXE) in the terminal.',
    'TypeScript language: highlighting (types, interfaces, decorators), outline, build with Zero TypeScript (TSC.EXE) into an OS/2 program.',
    'Python language: highlighting (triple-quoted strings, decorators), outline of functions and classes, run with PYTHON3.EXE.',
    'Ruby language: highlighting (symbols, @ and $ variables, =begin/=end), outline of methods, classes and modules, build with RUBYC.EXE.',
    'Perl 5 language: highlighting ($ @ % variables, regular expressions, POD), outline of subroutines, run with Zero Perl (PERL.EXE).',
    'PHP language: highlighting of the code between <?php and ?> and of the HTML around it, outline, run with the Web Server PHP (WEBSRV /PSP).',
    'Rust language: highlighting (lifetimes, ! macros, #[...] attributes), outline of functions, structs and traits, build with RUSTC.EXE.',
    'Markdown documents: highlighting of headings, lists, quotes, code and emphasis; outline of headings.',
    'HTML, XML and CSS languages: highlighting of tags, attributes and rules; outline of headings and rules.',
    'JSON and JSON with Comments files (settings.json, tasks.json, launch.json): highlighting of keys and values.',
    'Ada language: highlighting, outline of packages, procedures and types, build with ADAC.EXE then run.',
    'Modula-2 language: highlighting (nested comments), outline of modules and procedures, build with MODULA2C.EXE.',
    'Oberon, Oberon-2 and Oberon-07 languages: highlighting (nested comments), outline, build with OBERONC.EXE then run.',
    'PL/I language: highlighting (DECLARE, PUT EDIT, %INCLUDE), outline of procedures, build with PL1C.EXE then run.',
    'Fortran 77/90 and COBOL languages: highlighting (COBOL columns), outline, build with F77C.EXE and COBOLC.EXE.',
    'BASIC, Rexx and command files: highlighting, labels, run with QBASIC (or GWBASIC), PMREXX and CMD.EXE.',
    'Source control with Zero Git (GIT.EXE): status, stage, commit, branches, pull and push, diff.',
    'OS/2 Warp color theme: raised gray panels, dark blue selection, 16 colors.');
  { ce que reconnait la coloration (vide : pas de coloration propre) }
  ExtSynF : Array[0..NEXT - 1] Of String[160] = (
    'mots-cl'#130's, { } (* *) //, directives {$...}, cha'#140'nes '#39'...'#39' et #nn, nombres $hex',
    'mots-cl'#130's, // /* */, #region et directives, cha'#140'nes "..." et @"..."',
    'mots-cl'#130's, // /* */, directives #include #define, cha'#140'nes et caract'#138'res',
    'mots-cl'#130's, // /* */, cha'#140'nes "..." '#39'...'#39' et `...` sur plusieurs lignes',
    'mots-cl'#130's de JavaScript et de TypeScript (interface, type, enum, readonly...), types any number string, d'#130'corateurs @nom',
    'mots-cl'#130's, # commentaires, cha'#140'nes triples """ et '#39#39#39', d'#130'corateurs @nom',
    'mots-cl'#130's, # et =begin/=end, cha'#140'nes, symboles :nom, variables @x @@x $x, m'#130'thodes nom? et nom!',
    'mots-cl'#130's, # et POD (=pod ... =cut), variables $x @x %x, m// s/// tr/// qw() et /.../, __END__',
    '<?php ?> et <?= (HTML autour), mots-cl'#130's sans casse, // # /* */, variables $x, cha'#140'nes',
    'mots-cl'#130's, // et /* */ imbriqu'#130's, cha'#140'nes "..." et r"...", caract'#138'res et dur'#130'es de vie '#39'a, macros nom!, #[attributs]',
    'titres #, listes, citations >, code `...` et ```, **gras**',
    'balises, attributs, <!-- -->, r'#138'gles et propri'#130't'#130's CSS',
    'cl'#130's, cha'#140'nes, nombres, true false null, // et /* */ (JSONC)',
    'mots-cl'#130's sans casse, -- commentaires, cha'#140'nes, caract'#138'res et attributs X'#39'First',
    'mots-cl'#130's en majuscules, (* *) imbriqu'#130's, cha'#140'nes',
    'mots-cl'#130's d'#39'Oberon-07 et d'#39'Oberon-2 (IS, LOOP, EXIT, WITH), proc'#130'dures standard, (* *) imbriqu'#130's',
    'mots-cl'#130's et attributs sans casse (DECLARE, FIXED, CHARACTER...), /* */, cha'#140'nes '#39'...'#39', %INCLUDE',
    'Fortran : C * ! en colonne 1, .EQ. .AND. ; COBOL : num'#130'ros de s'#130'quence, *> et * en colonne 7',
    'BASIC : REM et '#39' ; Rexx : /* */ imbriqu'#130's, '#130'tiquettes ; CMD : REM, ::, %variables%',
    '', '');
  ExtSynE : Array[0..NEXT - 1] Of String[160] = (
    'keywords, { } (* *) //, {$...} directives, '#39'...'#39' and #nn strings, $hex numbers',
    'keywords, // /* */, #region and directives, "..." and @"..." strings',
    'keywords, // /* */, #include #define directives, strings and characters',
    'keywords, // /* */, "..." '#39'...'#39' strings and multi-line `...`',
    'JavaScript and TypeScript keywords (interface, type, enum, readonly...), any number string types, @name decorators',
    'keywords, # comments, """ and '#39#39#39' triple strings, @name decorators',
    'keywords, # and =begin/=end, strings, :name symbols, @x @@x $x variables, name? and name! methods',
    'keywords, # and POD (=pod ... =cut), $x @x %x variables, m// s/// tr/// qw() and /.../, __END__',
    '<?php ?> and <?= (HTML around), case-insensitive keywords, // # /* */, $x variables, strings',
    'keywords, // and nested /* */, "..." and r"..." strings, characters and '#39'a lifetimes, name! macros, #[attributes]',
    '# headings, lists, > quotes, `...` and ``` code, **bold**',
    'tags, attributes, <!-- -->, CSS rules and properties',
    'keys, strings, numbers, true false null, // and /* */ (JSONC)',
    'case-insensitive keywords, -- comments, strings, characters and X'#39'First attributes',
    'upper-case keywords, nested (* *), strings',
    'Oberon-07 and Oberon-2 keywords (IS, LOOP, EXIT, WITH), standard procedures, nested (* *)',
    'case-insensitive keywords and attributes (DECLARE, FIXED, CHARACTER...), /* */, '#39'...'#39' strings, %INCLUDE',
    'Fortran: C * ! in column 1, .EQ. .AND.; COBOL: sequence numbers, *> and * in column 7',
    'BASIC: REM and '#39'; Rexx: nested /* */, labels; CMD: REM, ::, %variables%',
    '', '');

Var
  ExtOff : Array[0..NEXT - 1] Of Boolean;     { extension desactivee (page de details, CODE.INI) }
  ExtOffCli : Array[0..NEXT - 1] Of Boolean;  { --disable-extension id : pour la session }
  LangOff : Array[0..NLANG - 1] Of Boolean;   { langage sans coloration (son extension est desactivee) }

{ nombre de langages de l'extension I et le J-ieme (0..) }
Function ExtNLang(I : LongInt) : LongInt;
Begin
  ExtNLang := Length(ExtLangs[I]) Div 2;
End;

Function ExtLang(I, J : LongInt) : LongInt;
Begin
  ExtLang := (Ord(ExtLangs[I][J * 2 + 1]) - 48) * 10 + Ord(ExtLangs[I][J * 2 + 2]) - 48;
End;

{ extension qui prend en charge le langage L (-1 : aucune, langage toujours actif) }
Function ExtOfLang(L : LongInt) : LongInt;
Var I, J : LongInt;
Begin
  ExtOfLang := -1;
  For I := 0 To NEXT - 1 Do
    For J := 0 To ExtNLang(I) - 1 Do
      If ExtLang(I, J) = L Then
      Begin
        ExtOfLang := I;
        Exit;
      End;
End;

{ extension d'apres son identifiant (-1 : inconnue) }
Function ExtIndex(Id : String) : LongInt;
Var I : LongInt;
Begin
  ExtIndex := -1;
  Id := LowStr(Trim(Id));
  For I := 0 To NEXT - 1 Do
    If ExtIds[I] = Id Then
    Begin
      ExtIndex := I;
      Exit;
    End;
End;

{ l'extension I est-elle active ? }
Function ExtActive(I : LongInt) : Boolean;
Begin
  ExtActive := (I < 0) Or Not (ExtDisabled Or ExtOff[I] Or ExtOffCli[I]);
End;

{ recalcule LangOff apres un changement d'ExtOff ou d'ExtDisabled }
Procedure ExtLangsApply;
Var L : LongInt;
Begin
  For L := 0 To NLANG - 1 Do LangOff[L] := Not ExtActive(ExtOfLang(L));
End;


{ ==================================================================== }
{ Coloration syntaxique                                                 }
{ ==================================================================== }
{ LexLine colore la ligne S (Col[1..]) commencee dans l'etat St et rend
  l'etat a la fin de la ligne. Etats : ST_CMT (commentaire de bloc, la
  profondeur des commentaires imbriques de Modula-2, Oberon et Rexx dans
  les bits 4 a 7), ST_CMT2 (second genre de bloc : (* *) de Pascal),
  ST_STR (chaine sur plusieurs lignes : `...` de JavaScript, @"..." de C#,
  ''' de Python), ST_STR2 (""" de Python), ST_FENCE (bloc ``` de Markdown),
  ST_CSSB / ST_CSSBC (corps d'une regle CSS, avec ou sans commentaire),
  ST_TAG (balise HTML/XML ouverte). L'etat au debut de chaque ligne est
  garde dans le bloc du document (StateAt). }

Var
  LexPaint : Boolean;
  LexLang : LongInt;

Procedure SetC(A, B, C : LongInt);
Var K : LongInt;
Begin
  If Not LexPaint Then Exit;
  If A < 1 Then A := 1;
  If B > 255 Then B := 255;
  For K := A To B Do Col[K] := C;
End;

{ nombre a partir de K : rend l'indice qui suit }
Function LexNumber(Const S : String; K : LongInt) : LongInt;
Var J, N : LongInt;
Begin
  N := Length(S);
  J := K;
  If (S[J] = '$') Or (S[J] = '#') Then Inc(J);
  If (J < N) And (S[J] = '0') And ((S[J + 1] = 'x') Or (S[J + 1] = 'X') Or (S[J + 1] = 'b') Or (S[J + 1] = 'B')) Then
    J := J + 2;
  While (J <= N) And (IsIdCh(S[J]) Or (S[J] = '.')) Do
  Begin
    If (S[J] = '.') And ((J = N) Or Not IsDigit(S[J + 1])) Then Break;
    Inc(J);
  End;
  SetC(K, J - 1, C_NUM);
  LexNumber := J;
End;

{ chaine delimitee par Q a partir de K (K = le guillemet) ; Bs : la
  barre oblique inverse echappe ; Dbl : un guillemet double vaut un
  guillemet ; rend l'indice qui suit (Length + 1 si non fermee) }
Function LexQuote(Const S : String; K : LongInt; Q : Char; Bs, Dbl : Boolean) : LongInt;
Var J, N : LongInt;
Begin
  N := Length(S);
  J := K + 1;
  While J <= N Do
  Begin
    If Bs And (S[J] = '\') Then
    Begin
      J := J + 2;
      Continue;
    End;
    If S[J] = Q Then
    Begin
      If Dbl And (J < N) And (S[J + 1] = Q) Then
      Begin
        J := J + 2;
        Continue;
      End;
      Break;
    End;
    Inc(J);
  End;
  If J > N Then J := N;
  SetC(K, J, C_STR);
  LexQuote := J + 1;
End;

{ identificateur a partir de K : colore et rend l'indice qui suit }
Function LexIdent(Const S : String; K : LongInt) : LongInt;
Var J, C : LongInt; W : String;
Begin
  J := K;
  While (J <= Length(S)) And (IsIdCh(S[J]) Or ((LexLang = LG_COBOL) And (S[J] = '-')) Or
        ((LexLang = LG_BASIC) And (S[J] = '$')) Or ((LexLang = LG_ASM) And (S[J] = '.') And (J = K))) Do Inc(J);
  W := Copy(S, K, J - K);
  C := WordClass(LexLang, W);
  { Ruby : methodes vide? et trie! ; Rust : macros println! }
  If (LexLang = LG_RUBY) And (J <= Length(S)) And (S[J] In ['?', '!']) And ((J = Length(S)) Or (S[J + 1] <> '=')) Then
    Inc(J)
  Else If (LexLang = LG_RUST) And (C = C_TEXT) And (J <= Length(S)) And (S[J] = '!') And ((J = Length(S)) Or (S[J + 1] <> '=')) Then
  Begin
    C := C_FUNC;
    Inc(J);
  End;
  If (C = C_TEXT) And (J <= Length(S)) And (S[J] = '(') And Not (LexLang In [LG_COBOL, LG_BAT, LG_TEXT, LG_PLI]) Then
    C := C_FUNC;
  If C <> C_TEXT Then SetC(K, J - 1, C);
  LexIdent := J;
End;

{ commentaire de bloc a partir de K (apres l'ouvrant) : cherche Cl ;
  imbrication si Nest (profondeur D) ; rend l'indice qui suit, 0 si le
  commentaire continue a la ligne suivante (D a jour) }
Function LexBlock(Const S : String; K : LongInt; Op, Cl : String; Nest : Boolean; Var D : LongInt) : LongInt;
Var J, N, K0 : LongInt;
Begin
  N := Length(S);
  K0 := K;
  J := K;
  While J <= N Do
  Begin
    If Nest And (Op <> '') And (Copy(S, J, Length(Op)) = Op) Then
    Begin
      Inc(D);
      J := J + Length(Op);
      Continue;
    End;
    If Copy(S, J, Length(Cl)) = Cl Then
    Begin
      Dec(D);
      J := J + Length(Cl);
      If D <= 0 Then
      Begin
        SetC(K0, J - 1, C_CMT);
        LexBlock := J;
        Exit;
      End;
      Continue;
    End;
    Inc(J);
  End;
  SetC(K0, N, C_CMT);
  LexBlock := 0;
End;

{ Markdown }
Function LexMd(Const S : String; St : LongInt) : LongInt;
Var N, K, J : LongInt; T : String;
Begin
  N := Length(S);
  T := Trim(S);
  LexMd := ST_NORMAL;
  If St = ST_FENCE Then
  Begin
    SetC(1, N, C_STR);
    If Copy(T, 1, 3) <> '```' Then LexMd := ST_FENCE;
    Exit;
  End;
  If Copy(T, 1, 3) = '```' Then
  Begin
    SetC(1, N, C_STR);
    LexMd := ST_FENCE;
    Exit;
  End;
  If (T <> '') And (T[1] = '#') Then
  Begin
    SetC(1, N, C_KW);
    Exit;
  End;
  If (T <> '') And (T[1] = '>') Then
  Begin
    SetC(1, N, C_CMT);
    Exit;
  End;
  K := IndentOf(S) + 1;
  If (K <= N) And ((S[K] = '-') Or (S[K] = '*') Or (S[K] = '+')) And (K < N) And (S[K + 1] = ' ') Then SetC(K, K, C_KW);
  If (K <= N) And IsDigit(S[K]) Then
  Begin
    J := K;
    While (J <= N) And IsDigit(S[J]) Do Inc(J);
    If (J <= N) And (S[J] = '.') Then SetC(K, J, C_KW);
  End;
  K := 1;
  While K <= N Do
  Begin
    If S[K] = '`' Then
    Begin
      J := PosFrom('`', S, K + 1);
      If J = 0 Then J := N;
      SetC(K, J, C_STR);
      K := J + 1;
      Continue;
    End;
    If (S[K] = '*') And (K < N) And (S[K + 1] = '*') Then
    Begin
      J := PosFrom('**', S, K + 2);
      If J > 0 Then
      Begin
        SetC(K, J + 1, C_TYPE);
        K := J + 2;
        Continue;
      End;
    End;
    If S[K] = '[' Then
    Begin
      J := PosFrom('](', S, K);
      If J > 0 Then
      Begin
        SetC(K, J, C_FUNC);
        K := J + 1;
        J := PosFrom(')', S, K);
        If J = 0 Then J := N;
        SetC(K, J, C_NUM);
        K := J + 1;
        Continue;
      End;
    End;
    Inc(K);
  End;
End;

{ HTML / XML : balises, attributs, valeurs, commentaires <!-- --> }
Function LexHtml(Const S : String; St : LongInt) : LongInt;
Var N, K, J, D : LongInt; InTag : Boolean;
Begin
  N := Length(S);
  K := 1;
  InTag := St = ST_TAG;
  If St = ST_CMT Then
  Begin
    D := 1;
    K := LexBlock(S, 1, '', '-->', False, D);
    If K = 0 Then
    Begin
      LexHtml := ST_CMT;
      Exit;
    End;
  End;
  While K <= N Do
  Begin
    If Not InTag Then
    Begin
      If Copy(S, K, 4) = '<!--' Then
      Begin
        D := 1;
        J := LexBlock(S, K, '', '-->', False, D);
        If J = 0 Then
        Begin
          LexHtml := ST_CMT;
          Exit;
        End;
        K := J;
        Continue;
      End;
      If S[K] = '<' Then
      Begin
        J := K + 1;
        While (J <= N) And (IsIdCh(S[J]) Or (S[J] In ['/', '!', '?', ':', '-', '.'])) Do Inc(J);
        SetC(K, J - 1, C_KW);
        K := J;
        InTag := True;
        Continue;
      End;
      If S[K] = '&' Then
      Begin
        J := PosFrom(';', S, K);
        If (J > 0) And (J - K < 10) Then
        Begin
          SetC(K, J, C_NUM);
          K := J + 1;
          Continue;
        End;
      End;
      Inc(K);
    End
    Else
    Begin
      If (S[K] = '>') Or ((S[K] = '/') And (K < N) And (S[K + 1] = '>')) Or ((S[K] = '?') And (K < N) And (S[K + 1] = '>')) Then
      Begin
        If S[K] <> '>' Then
        Begin
          SetC(K, K + 1, C_KW);
          K := K + 2;
        End
        Else
        Begin
          SetC(K, K, C_KW);
          Inc(K);
        End;
        InTag := False;
        Continue;
      End;
      If (S[K] = '"') Or (S[K] = '''') Then
      Begin
        K := LexQuote(S, K, S[K], False, False);
        Continue;
      End;
      If IsLetter(S[K]) Then
      Begin
        J := K;
        While (J <= N) And (IsIdCh(S[J]) Or (S[J] In [':', '-', '.'])) Do Inc(J);
        SetC(K, J - 1, C_TYPE);
        K := J;
        Continue;
      End;
      Inc(K);
    End;
  End;
  If InTag Then LexHtml := ST_TAG Else LexHtml := ST_NORMAL;
End;

{ CSS : selecteurs (hors accolades), proprietes, valeurs }
Function LexCss(Const S : String; St : LongInt) : LongInt;
Var N, K, J, D : LongInt; Body : Boolean;
Begin
  N := Length(S);
  K := 1;
  Body := (St = ST_CSSB) Or (St = ST_CSSBC);
  If (St = ST_CMT) Or (St = ST_CSSBC) Then
  Begin
    D := 1;
    K := LexBlock(S, 1, '', '*/', False, D);
    If K = 0 Then
    Begin
      LexCss := St;
      Exit;
    End;
  End;
  While K <= N Do
  Begin
    If Copy(S, K, 2) = '/*' Then
    Begin
      D := 1;
      J := LexBlock(S, K + 2, '', '*/', False, D);
      SetC(K, K + 1, C_CMT);
      If J = 0 Then
      Begin
        If Body Then LexCss := ST_CSSBC Else LexCss := ST_CMT;
        Exit;
      End;
      K := J;
      Continue;
    End;
    If S[K] = '{' Then Body := True
    Else If S[K] = '}' Then Body := False
    Else If (S[K] = '"') Or (S[K] = '''') Then
    Begin
      K := LexQuote(S, K, S[K], True, False);
      Continue;
    End
    Else If S[K] = '@' Then
    Begin
      J := K + 1;
      While (J <= N) And (IsIdCh(S[J]) Or (S[J] = '-')) Do Inc(J);
      SetC(K, J - 1, C_DIR);
      K := J;
      Continue;
    End
    Else If Not Body And (S[K] <> ' ') And (S[K] <> ',') Then
    Begin
      J := K;
      While (J <= N) And Not (S[J] In [' ', ',', '{']) Do Inc(J);
      SetC(K, J - 1, C_KW);
      K := J;
      Continue;
    End
    Else If Body And (IsLetter(S[K]) Or (S[K] = '-')) Then
    Begin
      J := K;
      While (J <= N) And (IsIdCh(S[J]) Or (S[J] = '-')) Do Inc(J);
      D := J;
      While (D <= N) And (S[D] = ' ') Do Inc(D);
      If (D <= N) And (S[D] = ':') Then SetC(K, J - 1, C_TYPE);
      K := J;
      Continue;
    End
    Else If Body And (IsDigit(S[K]) Or (S[K] = '#')) Then
    Begin
      K := LexNumber(S, K);
      Continue;
    End;
    Inc(K);
  End;
  If Body Then LexCss := ST_CSSB Else LexCss := ST_NORMAL;
End;

{ fichiers .INI }
Function LexIni(Const S : String) : LongInt;
Var N, K, J : LongInt;
Begin
  LexIni := ST_NORMAL;
  N := Length(S);
  K := IndentOf(S) + 1;
  If K > N Then Exit;
  If (S[K] = ';') Or (S[K] = '#') Then
  Begin
    SetC(K, N, C_CMT);
    Exit;
  End;
  If S[K] = '[' Then
  Begin
    SetC(K, N, C_KW);
    Exit;
  End;
  J := PosFrom('=', S, K);
  If J > 0 Then
  Begin
    SetC(K, J - 1, C_TYPE);
    SetC(J + 1, N, C_STR);
  End;
End;

{ diff unifie (git diff) }
Function LexDiff(Const S : String) : LongInt;
Begin
  LexDiff := ST_NORMAL;
  If S = '' Then Exit;
  If (Copy(S, 1, 3) = '+++') Or (Copy(S, 1, 3) = '---') Or (Copy(S, 1, 4) = 'diff') Or (Copy(S, 1, 5) = 'index') Then
    SetC(1, Length(S), C_KW)
  Else If S[1] = '+' Then SetC(1, Length(S), C_ADD)
  Else If S[1] = '-' Then SetC(1, Length(S), C_DEL)
  Else If Copy(S, 1, 2) = '@@' Then SetC(1, Length(S), C_TYPE);
End;

{ lexeur general : commentaires de ligne et de bloc, chaines, nombres,
  mots-clefs, directives ; regles propres a chaque langage }
{ Perl (extension os2zero.perl) : variables $x @x %x ($#t, $Paquet::x),
  # commentaires, POD (=pod, =head1... jusqu'a =cut : etat ST_CMT),
  __END__ et __DATA__ (la suite du fichier : etat ST_CMT2), chaines
  "..." '...' `...`, operateurs de citation m// s/// tr/// y/// q() qq()
  qw() qr() (delimiteurs quelconques, paires () [] accolades <>) et /.../
  la ou une expression est attendue (apres =~ ( , = ! accolade ; ou un
  mot-clef). Les
  documents "here-doc" (<<FIN) ne sont pas suivis : leur marque seule est
  coloree. }
Function LexPerl(Const S : String; St : LongInt) : LongInt;
Var N, K, J, E, Parts, Dp : LongInt; Ch, Op, Cl, Prev : Char; W, T : String;

  { fin de la partie delimitee qui commence apres K (Op deja lu) : rend
    l'indice du delimiteur fermant, 0 si la ligne finit avant }
  Function PartEnd(K : LongInt) : LongInt;
  Var J : LongInt;
  Begin
    PartEnd := 0;
    Dp := 1;
    J := K;
    While J <= N Do
    Begin
      If S[J] = '\' Then
      Begin
        J := J + 2;
        Continue;
      End;
      If (Cl <> Op) And (S[J] = Op) Then Inc(Dp)
      Else If S[J] = Cl Then
      Begin
        Dec(Dp);
        If Dp = 0 Then
        Begin
          PartEnd := J;
          Exit;
        End;
      End;
      Inc(J);
    End;
  End;

  Procedure SetDelims(C : Char);
  Begin
    Op := C;
    Case C Of
      '(' : Cl := ')';
      '[' : Cl := ']';
      '{' : Cl := '}';
      '<' : Cl := '>';
    Else
      Cl := C;
    End;
  End;

Begin
  N := Length(S);
  LexPerl := ST_NORMAL;
  If St = ST_CMT2 Then
  Begin
    SetC(1, N, C_CMT);
    LexPerl := ST_CMT2;
    Exit;
  End;
  If (St = ST_CMT) Or ((N >= 2) And (S[1] = '=') And IsLetter(S[2])) Then
  Begin
    SetC(1, N, C_CMT);
    If Copy(S, 1, 4) <> '=cut' Then LexPerl := ST_CMT;
    Exit;
  End;
  T := Trim(S);
  If (T = '__END__') Or (T = '__DATA__') Then
  Begin
    SetC(1, N, C_DIR);
    LexPerl := ST_CMT2;
    Exit;
  End;
  K := 1;
  Prev := ' ';
  While K <= N Do
  Begin
    Ch := S[K];
    { variables }
    If (Ch = '$') Or (Ch = '@') Or (Ch = '%') Then
    Begin
      J := K + 1;
      If (Ch = '$') And (J <= N) And ((S[J] = '#') Or (S[J] = '$')) Then Inc(J);
      While (J <= N) And (IsIdCh(S[J]) Or ((S[J] = ':') And (J < N) And (S[J + 1] = ':') And (J + 2 <= N) And IsIdCh(S[J + 2]))) Do
        If S[J] = ':' Then J := J + 2 Else Inc(J);
      If (J = K + 1) And (Ch = '$') And (J <= N) And (S[J] In ['&', '!', '@', '/', '\', ',', ';', '.', '+', '^', '0'..'9']) Then Inc(J);
      If (J > K + 1) And Not ((Ch = '%') And (Prev In ['a', ')', ']', '}'])) Then
      Begin
        SetC(K, J - 1, C_TYPE);
        K := J;
        Prev := 'a';
        Continue;
      End;
    End;
    If Ch = '#' Then
    Begin
      SetC(K, N, C_CMT);
      Exit;
    End;
    If (Ch = '"') Or (Ch = '''') Or (Ch = '`') Then
    Begin
      K := LexQuote(S, K, Ch, True, False);
      Prev := 'a';
      Continue;
    End;
    { << 'FIN' : marque d'un here-doc }
    If (Ch = '<') And (Copy(S, K, 2) = '<<') And (K + 2 <= N) And (S[K + 2] In ['''', '"', 'A'..'Z', '_']) Then
    Begin
      J := K + 2;
      If S[J] In ['''', '"'] Then
      Begin
        J := PosFrom(S[J], S, J + 1);
        If J = 0 Then J := N;
      End
      Else
      Begin
        While (J <= N) And IsIdCh(S[J]) Do Inc(J);
        Dec(J);
      End;
      SetC(K, J, C_STR);
      K := J + 1;
      Prev := 'a';
      Continue;
    End;
    { /.../ la ou une expression est attendue }
    If (Ch = '/') And (Prev In [' ', '~', '(', ',', '=', '!', '{', ';', '&', '|', '?', ':', 'k']) Then
    Begin
      SetDelims('/');
      J := PartEnd(K + 1);
      If J = 0 Then
      Begin
        SetC(K, N, C_STR);
        Exit;
      End;
      While (J < N) And IsLetter(S[J + 1]) Do Inc(J);
      SetC(K, J, C_STR);
      K := J + 1;
      Prev := 'a';
      Continue;
    End;
    If IsDigit(Ch) Then
    Begin
      If (K > 1) And IsIdCh(S[K - 1]) Then
      Begin
        Inc(K);
        Continue;
      End;
      K := LexNumber(S, K);
      Prev := 'a';
      Continue;
    End;
    If IsLetter(Ch) Then
    Begin
      J := K;
      While (J <= N) And IsIdCh(S[J]) Do Inc(J);
      W := Copy(S, K, J - K);
      { operateurs de citation : m// s/// tr/// y/// q() qq() qw() qr() }
      If ((W = 'm') Or (W = 's') Or (W = 'y') Or (W = 'q') Or (W = 'tr') Or (W = 'qq') Or (W = 'qw') Or (W = 'qr')) And
         (J <= N) And Not IsIdCh(S[J]) And Not (S[J] In [' ', ',', ';', ')', ']', '}', '=', '-']) And
         ((K = 1) Or Not (S[K - 1] In ['$', '@', '%', '-', '>'])) Then
      Begin
        SetDelims(S[J]);
        If (W = 's') Or (W = 'tr') Or (W = 'y') Then Parts := 2 Else Parts := 1;
        E := PartEnd(J + 1);
        If (E > 0) And (Parts = 2) Then
        Begin
          If Cl <> Op Then
          Begin
            (* s{...}{...} : seconde partie avec ses propres delimiteurs *)
            E := E + 1;
            While (E <= N) And (S[E] = ' ') Do Inc(E);
            If E <= N Then
            Begin
              SetDelims(S[E]);
              E := PartEnd(E + 1);
            End
            Else E := 0;
          End
          Else E := PartEnd(E + 1);
        End;
        If E = 0 Then
        Begin
          SetC(K, N, C_STR);
          Exit;
        End;
        While (E < N) And IsLetter(S[E + 1]) Do Inc(E);
        SetC(K, E, C_STR);
        K := E + 1;
        Prev := 'a';
        Continue;
      End;
      J := LexIdent(S, K);
      If WordClass(LG_PERL, W) <> C_TEXT Then Prev := 'k' Else Prev := 'a';
      K := J;
      Continue;
    End;
    If Ch <> ' ' Then
    Begin
      If Ch In [')', ']', '}'] Then Prev := ')' Else Prev := Ch;
    End;
    Inc(K);
  End;
End;

{ PHP (extension os2zero.php) : le fichier commence en HTML ; <?php, <?=
  et <? ouvrent le code, ?> le ferme. Etat : bit 16 = dans le code PHP,
  ST_CMT = commentaire /* */ ouvert. Dans le HTML : balises, attributs,
  valeurs et <!-- -->. Dans le code : // et # (jusqu'a ?>), /* */,
  #[attributs], variables $x, chaines "..." et '...', mots-clefs sans
  casse. }
Procedure PhpHtml(Const S : String; A, B : LongInt);
Var K, J : LongInt;
Begin
  K := A;
  While K <= B Do
  Begin
    If (S[K] = '<') And (Copy(S, K, 4) = '<!--') Then
    Begin
      J := PosFrom('-->', S, K);
      If (J = 0) Or (J + 2 > B) Then J := B Else J := J + 2;
      SetC(K, J, C_CMT);
      K := J + 1;
      Continue;
    End;
    If (S[K] = '<') And (K < B) And (IsLetter(S[K + 1]) Or (S[K + 1] = '/') Or (S[K + 1] = '!')) Then
    Begin
      J := K + 1;
      While (J <= B) And (S[J] <> ' ') And (S[J] <> '>') Do Inc(J);
      SetC(K, J - 1, C_KW);
      K := J;
      While (K <= B) And (S[K] <> '>') Do
      Begin
        If (S[K] = '"') Or (S[K] = '''') Then
        Begin
          J := PosFrom(S[K], S, K + 1);
          If (J = 0) Or (J > B) Then J := B;
          SetC(K, J, C_STR);
          K := J + 1;
          Continue;
        End;
        If IsLetter(S[K]) Or (S[K] = '-') Then SetC(K, K, C_TYPE);
        Inc(K);
      End;
      If K <= B Then SetC(K, K, C_KW);
      Inc(K);
      Continue;
    End;
    Inc(K);
  End;
End;

Function LexPhp(Const S : String; St : LongInt) : LongInt;
Var N, K, J, D : LongInt; Ch : Char; InPhp : Boolean;
Begin
  N := Length(S);
  InPhp := (St And 16) <> 0;
  K := 1;
  If (St And 15) = ST_CMT Then
  Begin
    J := PosFrom('*/', S, 1);
    If J = 0 Then
    Begin
      SetC(1, N, C_CMT);
      LexPhp := ST_CMT Or 16;
      Exit;
    End;
    SetC(1, J + 1, C_CMT);
    K := J + 2;
    InPhp := True;
  End;
  While K <= N Do
  Begin
    If Not InPhp Then
    Begin
      J := PosFrom('<?', S, K);
      If J = 0 Then
      Begin
        PhpHtml(S, K, N);
        Break;
      End;
      PhpHtml(S, K, J - 1);
      If LowStr(Copy(S, J, 5)) = '<?php' Then D := J + 4
      Else If Copy(S, J, 3) = '<?=' Then D := J + 2
      Else D := J + 1;
      SetC(J, D, C_DIR);
      K := D + 1;
      InPhp := True;
      Continue;
    End;
    Ch := S[K];
    If (Ch = '?') And (K < N) And (S[K + 1] = '>') Then
    Begin
      SetC(K, K + 1, C_DIR);
      K := K + 2;
      InPhp := False;
      Continue;
    End;
    If (Ch = '#') And (K < N) And (S[K + 1] = '[') Then
    Begin
      J := PosFrom(']', S, K);
      If J = 0 Then J := N;
      SetC(K, J, C_DIR);
      K := J + 1;
      Continue;
    End;
    If ((Ch = '/') And (K < N) And (S[K + 1] = '/')) Or (Ch = '#') Then
    Begin
      J := PosFrom('?>', S, K);
      If J = 0 Then
      Begin
        SetC(K, N, C_CMT);
        Break;
      End;
      SetC(K, J - 1, C_CMT);
      K := J;
      Continue;
    End;
    If (Ch = '/') And (K < N) And (S[K + 1] = '*') Then
    Begin
      J := PosFrom('*/', S, K + 2);
      If J = 0 Then
      Begin
        SetC(K, N, C_CMT);
        LexPhp := ST_CMT Or 16;
        Exit;
      End;
      SetC(K, J + 1, C_CMT);
      K := J + 2;
      Continue;
    End;
    If (Ch = '$') And (K < N) And (IsLetter(S[K + 1]) Or (S[K + 1] = '_') Or (S[K + 1] = '$')) Then
    Begin
      J := K + 1;
      If S[J] = '$' Then Inc(J);
      While (J <= N) And IsIdCh(S[J]) Do Inc(J);
      SetC(K, J - 1, C_TYPE);
      K := J;
      Continue;
    End;
    If (Ch = '"') Or (Ch = '''') Then
    Begin
      K := LexQuote(S, K, Ch, True, False);
      Continue;
    End;
    If IsDigit(Ch) Then
    Begin
      If (K > 1) And IsIdCh(S[K - 1]) Then
      Begin
        Inc(K);
        Continue;
      End;
      K := LexNumber(S, K);
      Continue;
    End;
    If IsLetter(Ch) Then
    Begin
      K := LexIdent(S, K);
      Continue;
    End;
    Inc(K);
  End;
  If InPhp Then LexPhp := 16 Else LexPhp := ST_NORMAL;
End;

Function LexLine(Const S : String; St, Lang : LongInt; Paint : Boolean) : LongInt;
Var N, K, J, D, E, Kind : LongInt; Ch : Char; T, Bo, Bc : String; Nest, First : Boolean;
Begin
  { extension du langage desactivee : texte brut }
  If (Lang >= 0) And (Lang < NLANG) Then If LangOff[Lang] Then Lang := LG_TEXT;
  LexPaint := Paint;
  LexLang := Lang;
  N := Length(S);
  If Paint Then For K := 1 To MinI(N + 1, 256) Do Col[K] := C_TEXT;
  LexLine := ST_NORMAL;
  Case Lang Of
    LG_TEXT : Exit;
    LG_PERL : Begin LexLine := LexPerl(S, St); Exit; End;
    LG_PHP : Begin LexLine := LexPhp(S, St); Exit; End;
    LG_MD : Begin LexLine := LexMd(S, St); Exit; End;
    LG_HTML, LG_XML : Begin LexLine := LexHtml(S, St); Exit; End;
    LG_CSS : Begin LexLine := LexCss(S, St); Exit; End;
    LG_INI : Begin LexLine := LexIni(S); Exit; End;
    LG_DIFF : Begin LexLine := LexDiff(S); Exit; End;
  End;
  Kind := St And 15;
  D := St Shr 4;
  Bo := LangBlkO[Lang]; Bc := LangBlkC[Lang];
  Nest := Lang In [LG_M2, LG_OBERON, LG_REXX, LG_RUST];
  K := 1;
  { Ruby : =begin ... =end en debut de ligne }
  If Lang = LG_RUBY Then
    If (Kind = ST_CMT) Or (Copy(S, 1, 6) = '=begin') Then
    Begin
      SetC(1, N, C_CMT);
      If (Kind = ST_CMT) And (Copy(S, 1, 4) = '=end') Then LexLine := ST_NORMAL Else LexLine := ST_CMT;
      Exit;
    End;
  { suite d'une construction commencee plus haut }
  If Kind = ST_CMT Then
  Begin
    If D < 1 Then D := 1;
    K := LexBlock(S, 1, Bo, Bc, Nest, D);
    If K = 0 Then
    Begin
      LexLine := ST_CMT Or (MinI(D, 15) Shl 4);
      Exit;
    End;
  End
  Else If Kind = ST_CMT2 Then
  Begin
    D := 1;
    K := LexBlock(S, 1, '', '*)', False, D);
    If K = 0 Then
    Begin
      LexLine := ST_CMT2;
      Exit;
    End;
  End
  Else If (Kind = ST_STR) Or (Kind = ST_STR2) Then
  Begin
    If Lang = LG_PY Then
    Begin
      If Kind = ST_STR Then T := '''''''' Else T := '"""';
      J := Pos(T, S);
      If J = 0 Then
      Begin
        SetC(1, N, C_STR);
        LexLine := Kind;
        Exit;
      End;
      SetC(1, J + 2, C_STR);
      K := J + 3;
    End
    Else If Lang = LG_CS Then
    Begin
      { @"..." : "" vaut un guillemet }
      J := 1;
      While J <= N Do
      Begin
        If S[J] = '"' Then
        Begin
          If (J < N) And (S[J + 1] = '"') Then
          Begin
            J := J + 2;
            Continue;
          End;
          Break;
        End;
        Inc(J);
      End;
      If J > N Then
      Begin
        SetC(1, N, C_STR);
        LexLine := ST_STR;
        Exit;
      End;
      SetC(1, J, C_STR);
      K := J + 1;
    End
    Else
    Begin
      { `...` de JavaScript }
      J := 1;
      While (J <= N) And (S[J] <> '`') Do
      Begin
        If S[J] = '\' Then Inc(J);
        Inc(J);
      End;
      If J > N Then
      Begin
        SetC(1, N, C_STR);
        LexLine := ST_STR;
        Exit;
      End;
      SetC(1, J, C_STR);
      K := J + 1;
    End;
  End;
  { regles de ligne entiere }
  J := IndentOf(S) + 1;
  If K = 1 Then
  Begin
    Case Lang Of
      LG_C, LG_CPP, LG_CS :
        If (J <= N) And (S[J] = '#') Then
        Begin
          D := PosFrom('//', S, J);
          If D = 0 Then D := N + 1;
          SetC(J, D - 1, C_DIR);
          SetC(D, N, C_CMT);
          Exit;
        End;
      LG_FORTRAN :
        If (N > 0) And ((S[1] In ['*', '!']) Or ((S[1] In ['C', 'c']) And ((N = 1) Or Not IsIdCh(S[2])))) Then
        Begin
          SetC(1, N, C_CMT);
          Exit;
        End;
      LG_COBOL :
        Begin
          SetC(1, MinI(6, N), C_GRAY);
          If (N >= 7) And (S[7] In ['*', '/']) Then
          Begin
            SetC(7, N, C_CMT);
            Exit;
          End;
          K := MinI(N + 1, 7);
        End;
      LG_BAT :
        Begin
          T := LowStr(Copy(S, J, 4));
          If (T = 'rem ') Or (LowStr(Copy(S, J, 255)) = 'rem') Or (Copy(S, J, 2) = '::') Then
          Begin
            SetC(J, N, C_CMT);
            Exit;
          End;
          If (J <= N) And (S[J] = ':') Then
          Begin
            SetC(J, N, C_FUNC);
            Exit;
          End;
          If (J <= N) And (S[J] = '@') Then SetC(J, J, C_KW);
        End;
      LG_BASIC :
        If LowStr(Copy(S, J, 4)) = 'rem ' Then
        Begin
          SetC(J, N, C_CMT);
          Exit;
        End;
    End;
  End;
  First := True;
  While K <= N Do
  Begin
    Ch := S[K];
    { commentaire de ligne }
    T := LangCmt[Lang];
    If (Lang In [LG_C, LG_CPP, LG_CS, LG_JS, LG_TS, LG_JSONC, LG_JSON, LG_JAVA, LG_PASCAL, LG_RUST]) And (Ch = '/') And (K < N) And (S[K + 1] = '/') Then
    Begin
      SetC(K, N, C_CMT);
      Exit;
    End;
    If ((Lang In [LG_PY, LG_RUBY]) And (Ch = '#')) Or ((Lang = LG_ADA) And (Ch = '-') And (K < N) And (S[K + 1] = '-')) Or
       ((Lang = LG_FORTRAN) And (Ch = '!')) Or ((Lang = LG_ASM) And (Ch = ';')) Or
       ((Lang = LG_BASIC) And (Ch = '''')) Or ((Lang = LG_COBOL) And (Ch = '*') And (K < N) And (S[K + 1] = '>')) Then
    Begin
      SetC(K, N, C_CMT);
      Exit;
    End;
    { commentaires de bloc }
    If (Bo <> '') And (Copy(S, K, Length(Bo)) = Bo) And Not ((Lang = LG_PASCAL) And (Copy(S, K, 2) = '{$')) Then
    Begin
      D := 1;
      J := LexBlock(S, K + Length(Bo), Bo, Bc, Nest, D);
      SetC(K, K + Length(Bo) - 1, C_CMT);
      If J = 0 Then
      Begin
        LexLine := ST_CMT Or (MinI(D, 15) Shl 4);
        Exit;
      End;
      K := J;
      Continue;
    End;
    If Lang = LG_PASCAL Then
    Begin
      If Copy(S, K, 2) = '{$' Then
      Begin
        J := PosFrom('}', S, K);
        If J = 0 Then J := N;
        SetC(K, J, C_DIR);
        K := J + 1;
        Continue;
      End;
      If Copy(S, K, 2) = '(*' Then
      Begin
        D := 1;
        J := LexBlock(S, K + 2, '', '*)', False, D);
        SetC(K, K + 1, C_CMT);
        If J = 0 Then
        Begin
          LexLine := ST_CMT2;
          Exit;
        End;
        K := J;
        Continue;
      End;
      If (Ch = '#') And (K < N) And (IsDigit(S[K + 1]) Or (S[K + 1] = '$')) Then
      Begin
        K := LexNumber(S, K);
        Continue;
      End;
    End;
    { Rust : #[attribut] et #![attribut] }
    If (Lang = LG_RUST) And (Ch = '#') And (K < N) And (S[K + 1] In ['[', '!']) Then
    Begin
      J := PosFrom(']', S, K);
      If J = 0 Then J := N;
      SetC(K, J, C_DIR);
      K := J + 1;
      Continue;
    End;
    { PL/I : %INCLUDE, %DECLARE... ; TypeScript : @decorateur }
    If ((Lang = LG_PLI) And (Ch = '%')) Or ((Lang = LG_TS) And (Ch = '@')) Then
      If (K < N) And IsLetter(S[K + 1]) Then
      Begin
        J := K + 1;
        While (J <= N) And (IsIdCh(S[J]) Or (S[J] = '.')) Do Inc(J);
        SetC(K, J - 1, C_DIR);
        K := J;
        Continue;
      End;
    { Ruby : variables @x @@x $x, symboles :nom }
    If (Lang = LG_RUBY) And ((Ch = '@') Or (Ch = '$')) And (K < N) And (IsIdCh(S[K + 1]) Or (S[K + 1] = '@')) Then
    Begin
      J := K + 1;
      If S[J] = '@' Then Inc(J);
      While (J <= N) And IsIdCh(S[J]) Do Inc(J);
      SetC(K, J - 1, C_TYPE);
      K := J;
      First := False;
      Continue;
    End;
    If (Lang = LG_RUBY) And (Ch = ':') And (K < N) And (IsLetter(S[K + 1]) Or (S[K + 1] = '_')) And
       ((K = 1) Or Not (IsIdCh(S[K - 1]) Or (S[K - 1] = ':'))) Then
    Begin
      J := K + 1;
      While (J <= N) And IsIdCh(S[J]) Do Inc(J);
      If (J <= N) And (S[J] In ['?', '!']) Then Inc(J);
      SetC(K, J - 1, C_STR);
      K := J;
      Continue;
    End;
    { Rust : chaines brutes r"..." r#"..."# et d'octets b"..." }
    If (Lang = LG_RUST) And ((Ch = 'r') Or (Ch = 'b')) And (K < N) And ((K = 1) Or Not IsIdCh(S[K - 1])) Then
    Begin
      J := K + 1;
      If (Ch = 'b') And (J <= N) And (S[J] = 'r') Then Inc(J);
      If (Ch = 'b') And (J = K + 1) And (J <= N) And (S[J] = '"') Then
      Begin
        K := LexQuote(S, J, '"', True, False);
        SetC(J - 1, J - 1, C_STR);
        Continue;
      End;
      D := 0;
      While (J <= N) And (S[J] = '#') Do Begin Inc(D); Inc(J); End;
      If (J <= N) And (S[J] = '"') And ((D > 0) Or (S[J - 1] = 'r')) Then
      Begin
        T := '"';
        While Length(T) <= D Do T := T + '#';
        E := PosFrom(T, S, J + 1);
        If E = 0 Then E := N Else E := E + D;
        SetC(K, E, C_STR);
        K := E + 1;
        Continue;
      End;
    End;
    { Rust : caractere 'x' ou duree de vie 'a }
    If (Lang = LG_RUST) And (Ch = '''') Then
    Begin
      If (K < N) And (S[K + 1] = '') Then K := LexQuote(S, K, '''', True, False)
      Else If (K + 2 <= N) And (S[K + 2] = '''') Then
      Begin
        SetC(K, K + 2, C_STR);
        K := K + 3;
      End
      Else If (K < N) And (S[K + 1] >= #128) And (PosFrom('''', S, K + 1) > 0) And (PosFrom('''', S, K + 1) <= K + 5) Then
      Begin
        J := PosFrom('''', S, K + 1);
        SetC(K, J, C_STR);
        K := J + 1;
      End
      Else
      Begin
        J := K + 1;
        While (J <= N) And IsIdCh(S[J]) Do Inc(J);
        SetC(K, J - 1, C_TYPE);
        K := J;
      End;
      Continue;
    End;
    { chaines }
    If Lang = LG_PY Then
    Begin
      If (Copy(S, K, 3) = '"""') Or (Copy(S, K, 3) = '''''''') Then
      Begin
        T := Copy(S, K, 3);
        J := PosFrom(T, S, K + 3);
        If J = 0 Then
        Begin
          SetC(K, N, C_STR);
          If T = '"""' Then LexLine := ST_STR2 Else LexLine := ST_STR;
          Exit;
        End;
        SetC(K, J + 2, C_STR);
        K := J + 3;
        Continue;
      End;
      If (Ch = '@') And First Then
      Begin
        J := K + 1;
        While (J <= N) And (IsIdCh(S[J]) Or (S[J] = '.')) Do Inc(J);
        SetC(K, J - 1, C_DIR);
        K := J;
        Continue;
      End;
    End;
    If (Lang = LG_CS) And (Ch = '@') And (K < N) And (S[K + 1] = '"') Then
    Begin
      J := K + 2;
      While J <= N Do
      Begin
        If S[J] = '"' Then
        Begin
          If (J < N) And (S[J + 1] = '"') Then
          Begin
            J := J + 2;
            Continue;
          End;
          Break;
        End;
        Inc(J);
      End;
      If J > N Then
      Begin
        SetC(K, N, C_STR);
        LexLine := ST_STR;
        Exit;
      End;
      SetC(K, J, C_STR);
      K := J + 1;
      Continue;
    End;
    If (Lang In [LG_JS, LG_TS]) And (Ch = '`') Then
    Begin
      J := K + 1;
      While (J <= N) And (S[J] <> '`') Do
      Begin
        If S[J] = '\' Then Inc(J);
        Inc(J);
      End;
      If J > N Then
      Begin
        SetC(K, N, C_STR);
        LexLine := ST_STR;
        Exit;
      End;
      SetC(K, J, C_STR);
      K := J + 1;
      Continue;
    End;
    If (Ch = '"') And (Lang <> LG_PASCAL) Then
    Begin
      J := LexQuote(S, K, '"', Lang In [LG_C, LG_CPP, LG_CS, LG_JS, LG_TS, LG_JSON, LG_JSONC, LG_PY, LG_JAVA, LG_RUBY, LG_RUST],
                    Lang In [LG_ADA, LG_BASIC, LG_COBOL, LG_FORTRAN, LG_REXX, LG_PLI]);
      { JSON : une cle (chaine suivie de ":") }
      If Lang In [LG_JSON, LG_JSONC] Then
      Begin
        D := J;
        While (D <= N) And (S[D] = ' ') Do Inc(D);
        If (D <= N) And (S[D] = ':') Then SetC(K, J - 1, C_TYPE);
      End;
      K := J;
      Continue;
    End;
    If Ch = '''' Then
    Begin
      If Lang = LG_ADA Then
      Begin
        { 'x' : caractere ; sinon attribut (X'First) }
        If (K + 2 <= N) And (S[K + 2] = '''') Then
        Begin
          SetC(K, K + 2, C_STR);
          K := K + 3;
        End
        Else Inc(K);
        Continue;
      End;
      If Lang In [LG_PASCAL, LG_C, LG_CPP, LG_CS, LG_JS, LG_TS, LG_PY, LG_M2, LG_OBERON, LG_FORTRAN, LG_COBOL,
                  LG_REXX, LG_ASM, LG_JAVA, LG_RUBY, LG_PLI] Then
      Begin
        K := LexQuote(S, K, '''', Lang In [LG_C, LG_CPP, LG_CS, LG_JS, LG_TS, LG_PY, LG_JAVA, LG_RUBY],
                      Lang In [LG_PASCAL, LG_FORTRAN, LG_COBOL, LG_REXX, LG_PLI]);
        Continue;
      End;
    End;
    If (Lang = LG_BAT) And (Ch = '%') Then
    Begin
      J := PosFrom('%', S, K + 1);
      If (J > K + 1) And (Pos(' ', Copy(S, K, J - K)) = 0) Then
      Begin
        SetC(K, J, C_TYPE);
        K := J + 1;
        Continue;
      End;
      If (K < N) And (IsDigit(S[K + 1]) Or (S[K + 1] = '~')) Then
      Begin
        SetC(K, K + 1, C_TYPE);
        K := K + 2;
        Continue;
      End;
    End;
    If IsDigit(Ch) Or ((Ch = '$') And (Lang In [LG_PASCAL, LG_ASM]) And (K < N) And (IsDigit(S[K + 1]) Or (UpCase(S[K + 1]) In ['A'..'F']))) Then
    Begin
      If (K > 1) And IsIdCh(S[K - 1]) Then
      Begin
        Inc(K);
        Continue;
      End;
      K := LexNumber(S, K);
      First := False;
      Continue;
    End;
    If IsLetter(Ch) Or ((Lang = LG_FORTRAN) And (Ch = '.') And (K < N) And IsLetter(S[K + 1])) Or
       ((Lang = LG_ASM) And (Ch = '.') And (K < N) And IsLetter(S[K + 1])) Then
    Begin
      If (Lang = LG_FORTRAN) And (Ch = '.') Then
      Begin
        J := PosFrom('.', S, K + 1);
        If (J > 0) And (J - K < 8) And (WordClass(Lang, Copy(S, K, J - K + 1)) <> C_TEXT) Then
        Begin
          SetC(K, J, C_TYPE);
          K := J + 1;
          Continue;
        End;
        Inc(K);
        Continue;
      End;
      J := LexIdent(S, K);
      { Rexx : etiquette "nom:" }
      If (Lang = LG_REXX) And First And (J <= N) And (S[J] = ':') Then SetC(K, J, C_FUNC);
      If (Lang = LG_ASM) And First And (J <= N) And (S[J] = ':') Then SetC(K, J, C_FUNC);
      K := J;
      First := False;
      Continue;
    End;
    If Ch <> ' ' Then First := False;
    Inc(K);
  End;
End;


{ etat du lexeur au debut de la ligne I (calcule et garde au besoin) }
Function StateAt(W, I : LongInt) : LongInt;
Var K, St : LongInt;
Begin
  If I <= 0 Then
  Begin
    StateAt := ST_NORMAL;
    Exit;
  End;
  If I > Docs[W].NLines Then I := Docs[W].NLines;
  If Docs[W].StValid < 1 Then
  Begin
    WrB(Docs[W].Mem + Docs[W].StOfs, ST_NORMAL);
    Docs[W].StValid := 1;
  End;
  K := Docs[W].StValid - 1;
  St := RdB(Docs[W].Mem + Docs[W].StOfs + K);
  While K < I Do
  Begin
    St := LexLine(GetLine(W, K), St, Docs[W].Lang, False);
    Inc(K);
    If K < Docs[W].Cap Then WrB(Docs[W].Mem + Docs[W].StOfs + K, St);
    Docs[W].StValid := K + 1;
  End;
  StateAt := RdB(Docs[W].Mem + Docs[W].StOfs + I);
End;

Procedure ColorLine(W, I : LongInt);
Begin
  Dummy := LexLine(GetLine(W, I), StateAt(W, I), Docs[W].Lang, True);
End;

{ ==================================================================== }
{ Symboles (plan, Ctrl+Maj+O, "@" de Ctrl+P, F12)                       }
{ ==================================================================== }

Var
  Syms : Array[0..MAXSYM - 1] Of TSym;
  NSyms, SymDoc, SymSeq : LongInt;

Const
  SymKindName : Array[0..6] Of String[10] = ('fonction', 'classe', 'variable', 'module', 'titre', 'etiquette', 'cle');

{ premier identificateur de S a partir de K (points admis : Classe.Methode) }
Function IdentAt(Const S : String; K : LongInt; Dots : Boolean) : String;
Var J : LongInt;
Begin
  While (K <= Length(S)) And (S[K] = ' ') Do Inc(K);
  J := K;
  While (J <= Length(S)) And (IsIdCh(S[J]) Or (Dots And (S[J] = '.') And (J > K)) Or ((J > K) And (S[J] = '-') And Dots)) Do Inc(J);
  IdentAt := Copy(S, K, J - K);
End;

{ premier mot de S (minuscules) et le reste }
Function FirstWord(Var S : String) : String;
Var K : LongInt; W : String;
Begin
  S := Trim(S);
  K := 1;
  While (K <= Length(S)) And (IsIdCh(S[K]) Or (S[K] = '-')) Do Inc(K);
  If K = 1 Then K := 2;
  W := Copy(S, 1, K - 1);
  S := Trim(Copy(S, K, 255));
  FirstWord := LowStr(W);
End;

Const
  CNotFn = ' if for while switch return else new catch using foreach lock sizeof typeof throw case do ' +
           'await yield delete when nameof checked unchecked fixed elif with print ';
  CMods = ' public private protected internal static virtual override abstract sealed async extern ' +
          'unsafe partial readonly export default final synchronized native inline const constexpr explicit ';

{ la ligne S declare-t-elle un symbole ? (nom, genre, profondeur) }
Function SymOfLine(Lang : LongInt; S : String; Var Nm : String; Var Kind, Depth : LongInt) : Boolean;
Var T, W, U, Rest : String; K, J, Ind : LongInt;
Begin
  SymOfLine := False;
  Nm := ''; Kind := SK_FUNC;
  Ind := IndentOf(S);
  Depth := 0;
  T := Trim(S);
  If T = '' Then Exit;
  Case Lang Of
    LG_PASCAL :
      Begin
        U := T;
        W := FirstWord(U);
        If (W = 'class') Then W := FirstWord(U);
        If (W = 'procedure') Or (W = 'function') Or (W = 'constructor') Or (W = 'destructor') Then
          Nm := IdentAt(U, 1, True)
        Else If (W = 'program') Or (W = 'unit') Or (W = 'library') Then
        Begin
          Nm := IdentAt(U, 1, True);
          Kind := SK_MODULE;
        End
        Else
        Begin
          { Nom = class / record / object / interface }
          K := Pos('=', T);
          If K > 0 Then
          Begin
            Rest := LowStr(Trim(Copy(T, K + 1, 255)));
            W := FirstWord(Rest);
            If W = 'packed' Then W := FirstWord(Rest);
            If ((W = 'class') Or (W = 'record') Or (W = 'object') Or (W = 'interface')) And (Pos(';', Copy(T, K, 255)) = 0) Then
            Begin
              Nm := IdentAt(T, 1, False);
              Kind := SK_CLASS;
              If Nm <> Trim(Copy(T, 1, K - 1)) Then Nm := '';
            End;
          End;
        End;
        If Pos('.', Nm) > 0 Then Depth := 1;
      End;
    LG_C, LG_CPP, LG_CS, LG_JAVA, LG_JS, LG_TS :
      Begin
        If (Copy(T, 1, 2) = '//') Or (Copy(T, 1, 1) = '*') Or (Copy(T, 1, 2) = '/*') Or (T[1] = '#') Then Exit;
        U := T;
        Repeat
          W := FirstWord(U);
        Until Not InList(W, CMods) Or (U = '');
        If (W = 'class') Or (W = 'struct') Or (W = 'interface') Or (W = 'enum') Or (W = 'namespace') Or
           (W = 'record') Or (W = 'module') Or ((W = 'type') And (Lang = LG_TS)) Then
        Begin
          Nm := IdentAt(U, 1, True);
          If Nm = '' Then Exit;
          If W = 'namespace' Then Kind := SK_MODULE Else Kind := SK_CLASS;
          { une declaration anticipee "class X;" n'est pas un symbole }
          If (Lang In [LG_C, LG_CPP]) And (T[Length(T)] = ';') And (Pos('{', T) = 0) Then
          Begin
            Nm := '';
            Exit;
          End;
        End
        Else If W = 'function' Then
        Begin
          Nm := IdentAt(U, 1, True);
          If (U <> '') And (U[1] = '*') Then Nm := IdentAt(U, 2, True);
        End
        Else If (Lang In [LG_JS, LG_TS]) And ((W = 'const') Or (W = 'let') Or (W = 'var')) Then
        Begin
          Nm := IdentAt(U, 1, False);
          Rest := Copy(U, Length(Nm) + 1, 255);
          If Not ((Pos('=>', Rest) > 0) Or (Pos('function', Rest) > 0)) Then Nm := '';
        End
        Else
        Begin
          { definition de fonction : "type nom(...)" sans ";" final }
          K := Pos('(', T);
          If (K < 2) Or (T[Length(T)] = ';') Or (T[Length(T)] = ',') Then Exit;
          J := K - 1;
          While (J > 0) And (T[J] = ' ') Do Dec(J);
          K := J;
          While (K > 0) And (IsIdCh(T[K]) Or (T[K] = ':') Or (T[K] = '~') Or (T[K] = '.')) Do Dec(K);
          Nm := Copy(T, K + 1, J - K);
          If (Nm = '') Or Not IsLetter(Nm[1]) And (Nm[1] <> '~') Then
          Begin
            Nm := '';
            Exit;
          End;
          If InList(LowStr(IdentAt(T, 1, False)), CNotFn) Or InList(LowStr(Nm), CNotFn) Then
          Begin
            Nm := '';
            Exit;
          End;
          Rest := Trim(Copy(T, 1, K));
          { un appel ou une affectation n'est pas une definition }
          If (Pos('=', Rest) > 0) Or (Pos('.', Rest) > 0) Or (Pos('(', Rest) > 0) Or (Pos('return', Rest) > 0) Then
          Begin
            Nm := '';
            Exit;
          End;
          If (Rest = '') And Not ((Lang In [LG_JS, LG_TS]) And (Ind > 0) And (T[Length(T)] = '{')) And
             Not ((Lang In [LG_CS, LG_JAVA, LG_CPP]) And (T[Length(T)] = '{') And (Ind > 0)) Then
          Begin
            Nm := '';
            Exit;
          End;
        End;
        If Ind >= 4 Then Depth := 1;
        If Ind >= 8 Then Depth := 2;
      End;
    LG_PY :
      Begin
        U := T;
        W := FirstWord(U);
        If W = 'async' Then W := FirstWord(U);
        If W = 'def' Then Nm := IdentAt(U, 1, False)
        Else If W = 'class' Then
        Begin
          Nm := IdentAt(U, 1, False);
          Kind := SK_CLASS;
        End;
        Depth := Ind Div 4;
      End;
    LG_MD :
      If T[1] = '#' Then
      Begin
        K := 1;
        While (K <= Length(T)) And (T[K] = '#') Do Inc(K);
        Nm := Trim(Copy(T, K, 255));
        Kind := SK_HEAD;
        Depth := K - 2;
      End;
    LG_ADA :
      Begin
        U := T;
        W := FirstWord(U);
        If W = 'overriding' Then W := FirstWord(U);
        If (W = 'procedure') Or (W = 'function') Then Nm := IdentAt(U, 1, True)
        Else If (W = 'package') Or (W = 'task') Then
        Begin
          W := LowStr(IdentAt(U, 1, False));
          If W = 'body' Then Nm := IdentAt(Copy(U, 5, 255), 1, True) Else Nm := IdentAt(U, 1, True);
          Kind := SK_MODULE;
        End
        Else If W = 'type' Then
        Begin
          Nm := IdentAt(U, 1, False);
          Kind := SK_CLASS;
        End;
        If Ind >= 3 Then Depth := 1;
      End;
    LG_M2, LG_OBERON :
      Begin
        U := T;
        W := FirstWord(U);
        If (W = 'definition') Or (W = 'implementation') Then W := FirstWord(U);
        If W = 'procedure' Then
        Begin
          If (U <> '') And (U[1] = '^') Then U := Copy(U, 2, 255);
          Nm := IdentAt(U, 1, False);
        End
        Else If W = 'module' Then
        Begin
          Nm := IdentAt(U, 1, False);
          Kind := SK_MODULE;
        End;
        If (Ind >= 2) Then Depth := 1;
      End;
    LG_FORTRAN :
      Begin
        If (S[1] In ['C', 'c', '*', '!']) Then Exit;
        U := LowStr(T);
        Repeat
          W := FirstWord(U);
        Until Not ((W = 'integer') Or (W = 'real') Or (W = 'double') Or (W = 'precision') Or (W = 'logical') Or
                   (W = 'character') Or (W = 'complex') Or (W = 'recursive') Or (W = 'pure') Or (W = 'elemental')) Or (U = '');
        If (W = 'subroutine') Or (W = 'function') Then Nm := UpStr(IdentAt(U, 1, False))
        Else If (W = 'program') Or (W = 'module') Then
        Begin
          Nm := UpStr(IdentAt(U, 1, False));
          Kind := SK_MODULE;
        End;
      End;
    LG_COBOL :
      Begin
        If (Length(S) >= 7) And (S[7] In ['*', '/']) Then Exit;
        U := UpStr(T);
        If Pos('PROGRAM-ID', U) = 1 Then
        Begin
          K := Pos('.', U);
          Nm := IdentAt(Copy(T, K + 1, 255), 1, True);
          Kind := SK_MODULE;
        End
        Else If (Length(S) >= 8) And (S[8] <> ' ') And (Ind >= 7) And (Ind <= 10) And (T[Length(T)] = '.') Then
        Begin
          Nm := IdentAt(T, 1, True);
          Rest := UpStr(Trim(Copy(T, Length(Nm) + 1, 255)));
          If (Rest = '.') Then Kind := SK_LABEL
          Else If Rest = 'SECTION.' Then Kind := SK_MODULE
          Else If Rest = 'DIVISION.' Then
          Begin
            Kind := SK_HEAD;
            Nm := Nm + ' DIVISION';
          End
          Else Nm := '';
          If Pos('-', Nm) = 0 Then
            If (Kind = SK_LABEL) And Not IsLetter(Nm[1]) Then Nm := '';
        End;
        If Kind = SK_LABEL Then Depth := 1;
      End;
    LG_BASIC :
      Begin
        U := T;
        W := FirstWord(U);
        If W = 'static' Then W := FirstWord(U);
        If (W = 'sub') Or (W = 'function') Then Nm := IdentAt(U, 1, False)
        Else If (Ind = 0) And IsLetter(T[1]) And (Pos(':', T) = Length(IdentAt(T, 1, False)) + 1) Then
        Begin
          Nm := IdentAt(T, 1, False);
          Kind := SK_LABEL;
        End;
      End;
    LG_REXX :
      If (Ind = 0) And IsLetter(T[1]) Then
      Begin
        Nm := IdentAt(T, 1, False);
        If Copy(T, Length(Nm) + 1, 1) <> ':' Then Nm := '' Else Kind := SK_LABEL;
      End;
    LG_BAT :
      If (T[1] = ':') And (Length(T) > 1) And (T[2] <> ':') Then
      Begin
        Nm := IdentAt(T, 2, False);
        Kind := SK_LABEL;
      End;
    LG_ASM :
      Begin
        Nm := IdentAt(T, 1, False);
        Rest := LowStr(Trim(Copy(T, Length(Nm) + 1, 255)));
        If (Nm <> '') And (Ind = 0) And (Copy(Rest, 1, 1) = ':') Then Kind := SK_LABEL
        Else If (Nm <> '') And (Copy(Rest, 1, 4) = 'proc') Then Kind := SK_FUNC
        Else If (Nm <> '') And (Copy(Rest, 1, 7) = 'segment') Then Kind := SK_MODULE
        Else Nm := '';
      End;
    LG_INI :
      If (T[1] = '[') And (Pos(']', T) > 2) Then
      Begin
        Nm := Copy(T, 2, Pos(']', T) - 2);
        Kind := SK_MODULE;
      End;
    LG_RUBY :
      Begin
        U := T;
        W := FirstWord(U);
        If W = 'def' Then Nm := IdentAt(U, 1, True)
        Else If (W = 'class') Or (W = 'module') Then
        Begin
          If (U <> '') And (U[1] = '<') Then Exit;     { class << self }
          Nm := IdentAt(U, 1, False);
          While (Length(U) > Length(Nm) + 2) And (Copy(U, Length(Nm) + 1, 2) = '::') Do
            Nm := Nm + '::' + IdentAt(U, Length(Nm) + 3, False);
          If W = 'class' Then Kind := SK_CLASS Else Kind := SK_MODULE;
        End;
        Depth := Ind Div 2;
      End;
    LG_PERL :
      Begin
        U := T;
        W := FirstWord(U);
        If (W = 'sub') Or (W = 'package') Then
        Begin
          K := 1;
          While (K <= Length(U)) And (IsIdCh(U[K]) Or (U[K] = ':')) Do Inc(K);
          Nm := Copy(U, 1, K - 1);
          If W = 'package' Then Kind := SK_MODULE;
        End;
        If Ind >= 4 Then Depth := 1;
      End;
    LG_PHP :
      Begin
        If (Copy(T, 1, 2) = '//') Or (T[1] = '#') Or (T[1] = '*') Or (Copy(T, 1, 2) = '/*') Then Exit;
        U := T;
        Repeat
          W := FirstWord(U);
        Until Not InList(W, ' public private protected static abstract final readonly ') Or (U = '');
        If W = 'function' Then
        Begin
          If (U <> '') And (U[1] = '&') Then U := Copy(U, 2, 255);
          Nm := IdentAt(U, 1, False);
        End
        Else If (W = 'class') Or (W = 'interface') Or (W = 'trait') Or (W = 'enum') Then
        Begin
          Nm := IdentAt(U, 1, False);
          Kind := SK_CLASS;
        End
        Else If W = 'namespace' Then
        Begin
          Nm := IdentAt(Replace(U, '\', '.'), 1, True);
          Kind := SK_MODULE;
        End;
        If Ind >= 4 Then Depth := 1;
      End;
    LG_RUST :
      Begin
        If (Copy(T, 1, 2) = '//') Or (T[1] = '#') Then Exit;
        U := T;
        { extern "C" fn : sans la chaine }
        K := Pos('"', U);
        If (K > 0) And (PosFrom('"', U, K + 1) > 0) And (Pos('fn ', U) > PosFrom('"', U, K + 1)) Then
          U := Copy(U, 1, K - 1) + Copy(U, PosFrom('"', U, K + 1) + 1, 255);
        Repeat
          W := FirstWord(U);
          If (W = 'pub') And (U <> '') And (U[1] = '(') And (Pos(')', U) > 0) Then U := Copy(U, Pos(')', U) + 1, 255);
        Until Not InList(W, ' pub async unsafe const extern default ') Or (U = '');
        If W = 'fn' Then Nm := IdentAt(U, 1, False)
        Else If (W = 'struct') Or (W = 'enum') Or (W = 'trait') Or (W = 'union') Then
        Begin
          Nm := IdentAt(U, 1, False);
          Kind := SK_CLASS;
        End
        Else If W = 'impl' Then
        Begin
          K := Pos('{', U);
          If K = 0 Then K := Length(U) + 1;
          Nm := Trim(Copy(U, 1, K - 1));
          If (Nm <> '') And (Nm[1] = '<') And (Pos('>', Nm) > 0) Then Nm := Trim(Copy(Nm, Pos('>', Nm) + 1, 255));
          Nm := 'impl ' + Nm;
          Kind := SK_CLASS;
        End
        Else If W = 'mod' Then
        Begin
          Nm := IdentAt(U, 1, False);
          Kind := SK_MODULE;
        End;
        Depth := MinI(Ind Div 4, 3);
      End;
    LG_PLI :
      Begin
        K := Pos(':', T);
        If (K > 1) And (Copy(T, 1, 2) <> '/*') Then
        Begin
          U := Copy(T, K + 1, 255);
          W := FirstWord(U);
          If (W = 'procedure') Or (W = 'proc') Then
          Begin
            Nm := Trim(Copy(T, 1, K - 1));
            If IdentAt(Nm, 1, False) <> Nm Then Nm := '';
          End;
        End;
        If Ind >= 3 Then Depth := 1;
      End;
    LG_JSON, LG_JSONC :
      If (T[1] = '"') And (Ind >= 2) And (Ind <= 4) Then
      Begin
        K := PosFrom('"', T, 2);
        If (K > 2) And (Pos(':', Copy(T, K, 3)) > 0) Then
        Begin
          Nm := Copy(T, 2, K - 2);
          Kind := SK_KEY;
          Depth := Ind Div 2 - 1;
        End;
      End;
    LG_HTML, LG_XML :
      Begin
        U := LowStr(T);
        If (Copy(U, 1, 2) = '<h') And (Length(U) > 3) And (U[3] In ['1'..'6']) Then
        Begin
          K := Pos('>', T);
          J := PosFrom('<', T, K + 1);
          If J = 0 Then J := Length(T) + 1;
          Nm := Trim(Copy(T, K + 1, J - K - 1));
          Kind := SK_HEAD;
          Depth := Ord(U[3]) - 49;
        End;
      End;
    LG_CSS :
      If (T[Length(T)] = '{') And (Ind = 0) Then
      Begin
        Nm := Trim(Copy(T, 1, Length(T) - 1));
        Kind := SK_CLASS;
      End;
  End;
  If (Nm <> '') And (Length(Nm) <= 60) Then SymOfLine := True Else Nm := '';
End;

{ symboles du document W (au plus MAXSYM) }
Procedure ScanSymbols(W : LongInt);
Var I, K, D, St : LongInt; N : String;
Begin
  NSyms := 0;
  SymDoc := W;
  SymSeq := EditSeq;
  If (W < 0) Or Not Docs[W].Used Or (Docs[W].Kind <> DK_TEXT) Then Exit;
  For I := 0 To Docs[W].NLines - 1 Do
  Begin
    If NSyms >= MAXSYM Then Break;
    { pas dans un commentaire de bloc ou une chaine }
    If Docs[W].Lang In [LG_C, LG_CPP, LG_CS, LG_JS, LG_TS, LG_JAVA, LG_PASCAL, LG_PY, LG_RUBY, LG_PERL, LG_PHP, LG_RUST,
                        LG_PLI] Then
    Begin
      St := StateAt(W, I) And 15;
      If (St = ST_CMT) Or (St = ST_CMT2) Or (St = ST_STR) Or (St = ST_STR2) Then Continue;
    End;
    If SymOfLine(Docs[W].Lang, GetLine(W, I), N, K, D) Then
    Begin
      Syms[NSyms].Name := N;
      Syms[NSyms].Kind := K;
      Syms[NSyms].Line := I;
      Syms[NSyms].Depth := MaxI(0, MinI(D, 6));
      Inc(NSyms);
    End;
  End;
End;

{ ==================================================================== }
{ UTF-8 et page de codes 850                                            }
{ ==================================================================== }

Const
  Cp850Uni : Array[0..127] Of Word = (
    $00C7, $00FC, $00E9, $00E2, $00E4, $00E0, $00E5, $00E7, $00EA, $00EB, $00E8, $00EF, $00EE, $00EC, $00C4, $00C5,
    $00C9, $00E6, $00C6, $00F4, $00F6, $00F2, $00FB, $00F9, $00FF, $00D6, $00DC, $00F8, $00A3, $00D8, $00D7, $0192,
    $00E1, $00ED, $00F3, $00FA, $00F1, $00D1, $00AA, $00BA, $00BF, $00AE, $00AC, $00BD, $00BC, $00A1, $00AB, $00BB,
    $2591, $2592, $2593, $2502, $2524, $00C1, $00C2, $00C0, $00A9, $2563, $2551, $2557, $255D, $00A2, $00A5, $2510,
    $2514, $2534, $252C, $251C, $2500, $253C, $00E3, $00C3, $255A, $2554, $2569, $2566, $2560, $2550, $256C, $00A4,
    $00F0, $00D0, $00CA, $00CB, $00C8, $0131, $00CD, $00CE, $00CF, $2518, $250C, $2588, $2584, $00A6, $00CC, $2580,
    $00D3, $00DF, $00D4, $00D2, $00F5, $00D5, $00B5, $00FE, $00DE, $00DA, $00DB, $00D9, $00FD, $00DD, $00AF, $00B4,
    $00AD, $00B1, $2017, $00BE, $00B6, $00A7, $00F7, $00B8, $00B0, $00A8, $00B7, $00B9, $00B3, $00B2, $25A0, $00A0);

{ point de code Unicode -> caractere de la page 850 ('?' si absent) }
Function UniTo850(U : LongInt) : Char;
Var K : LongInt;
Begin
  If U < 128 Then
  Begin
    UniTo850 := Chr(U);
    Exit;
  End;
  For K := 0 To 127 Do
    If Cp850Uni[K] = U Then
    Begin
      UniTo850 := Chr(K + 128);
      Exit;
    End;
  Case U Of
    $2018, $2019, $2032 : UniTo850 := '''';
    $201C, $201D, $00AB, $00BB : UniTo850 := '"';
    $2013, $2014, $2212 : UniTo850 := '-';
    $2026 : UniTo850 := '.';
    $2022, $25CF : UniTo850 := Chr(249);
    $2192 : UniTo850 := '>';
    $2190 : UniTo850 := '<';
  Else
    UniTo850 := '?';
  End;
End;

{ ligne UTF-8 -> page 850 }
Function Utf8To850(Const S : String) : String;
Var R : String; K, C, U, Need : LongInt;
Begin
  R := '';
  K := 1;
  While K <= Length(S) Do
  Begin
    C := Ord(S[K]);
    If C < $80 Then
    Begin
      R := R + S[K];
      Inc(K);
      Continue;
    End;
    If (C And $E0) = $C0 Then Begin U := C And $1F; Need := 1; End
    Else If (C And $F0) = $E0 Then Begin U := C And $0F; Need := 2; End
    Else If (C And $F8) = $F0 Then Begin U := C And $07; Need := 3; End
    Else
    Begin
      R := R + S[K];
      Inc(K);
      Continue;
    End;
    Inc(K);
    While (Need > 0) And (K <= Length(S)) And ((Ord(S[K]) And $C0) = $80) Do
    Begin
      U := (U Shl 6) Or (Ord(S[K]) And $3F);
      Inc(K);
      Dec(Need);
    End;
    If Need > 0 Then R := R + '?' Else R := R + UniTo850(U);
  End;
  Utf8To850 := R;
End;

{ ligne de la page 850 -> UTF-8 }
Function Cp850ToUtf8(Const S : String) : String;
Var R : String; K, U : LongInt;
Begin
  R := '';
  For K := 1 To Length(S) Do
  Begin
    If Ord(S[K]) < 128 Then R := R + S[K]
    Else
    Begin
      U := Cp850Uni[Ord(S[K]) - 128];
      If U < $800 Then R := R + Chr($C0 Or (U Shr 6)) + Chr($80 Or (U And 63))
      Else R := R + Chr($E0 Or (U Shr 12)) + Chr($80 Or ((U Shr 6) And 63)) + Chr($80 Or (U And 63));
    End;
    If Length(R) >= 250 Then Break;
  End;
  Cp850ToUtf8 := R;
End;

{ le texte (octets 128 et plus) est-il de l'UTF-8 valide ? }
Function LooksUtf8(Const S : String) : LongInt;
Var K, C, Need, Hi : LongInt;
Begin
  { rend 1 : UTF-8 valide avec des octets >= 128, 0 : rien a dire (ASCII), -1 : pas UTF-8 }
  K := 1; Hi := 0;
  While K <= Length(S) Do
  Begin
    C := Ord(S[K]);
    Inc(K);
    If C < $80 Then Continue;
    Hi := 1;
    If (C And $E0) = $C0 Then Need := 1
    Else If (C And $F0) = $E0 Then Need := 2
    Else If (C And $F8) = $F0 Then Need := 3
    Else
    Begin
      LooksUtf8 := -1;
      Exit;
    End;
    While Need > 0 Do
    Begin
      If (K > Length(S)) Or ((Ord(S[K]) And $C0) <> $80) Then
      Begin
        LooksUtf8 := -1;
        Exit;
      End;
      Inc(K);
      Dec(Need);
    End;
  End;
  LooksUtf8 := Hi;
End;

{ ==================================================================== }
{ JSON avec commentaires (settings.json, tasks.json, launch.json,      }
{ .code-workspace) : arbre de noeuds dans JN                            }
{ ==================================================================== }

Var
  JN : Array[0..MAXJN - 1] Of TJNode;
  NJN : LongInt;
  JTxt, JLen, JPos : LongInt;          { texte a analyser (adresse, longueur) }
  JErr : String;
  JBuf : Array[0..65535] Of Byte;

Function JCh : Char;
Begin
  If JPos < JLen Then JCh := Chr(RdB(JTxt + JPos)) Else JCh := #0;
End;

{ blancs et commentaires }
Procedure JSkip;
Var C : Char;
Begin
  Repeat
    C := JCh;
    If (C = ' ') Or (C = #9) Or (C = #10) Or (C = #13) Or (C = #26) Then Inc(JPos)
    Else If (C = '/') And (JPos + 1 < JLen) And (Chr(RdB(JTxt + JPos + 1)) = '/') Then
    Begin
      While (JPos < JLen) And (JCh <> #10) Do Inc(JPos);
    End
    Else If (C = '/') And (JPos + 1 < JLen) And (Chr(RdB(JTxt + JPos + 1)) = '*') Then
    Begin
      JPos := JPos + 2;
      While (JPos + 1 < JLen) And Not ((JCh = '*') And (Chr(RdB(JTxt + JPos + 1)) = '/')) Do Inc(JPos);
      JPos := JPos + 2;
    End
    Else Exit;
  Until JPos >= JLen;
End;

Function HexVal(C : Char) : LongInt;
Begin
  C := UpCase(C);
  If (C >= '0') And (C <= '9') Then HexVal := Ord(C) - 48
  Else If (C >= 'A') And (C <= 'F') Then HexVal := Ord(C) - 55
  Else HexVal := 0;
End;

{ chaine JSON (JCh = '"') : UTF-8 et \uXXXX -> page 850 }
Function JString : String;
Var R : String; C : Char; U, K : LongInt;
Begin
  R := '';
  Inc(JPos);
  While (JPos < JLen) And (JCh <> '"') Do
  Begin
    C := JCh;
    Inc(JPos);
    If C = '\' Then
    Begin
      C := JCh;
      Inc(JPos);
      Case C Of
        'n' : C := #10;
        't' : C := #9;
        'r' : C := #13;
        'b' : C := #8;
        'f' : C := #12;
        'u' :
          Begin
            U := 0;
            For K := 1 To 4 Do
            Begin
              U := U * 16 + HexVal(JCh);
              Inc(JPos);
            End;
            C := UniTo850(U);
          End;
      End;
    End;
    If Length(R) < 255 Then R := R + C;
  End;
  Inc(JPos);
  JString := Utf8To850(R);
End;

Function JNew(Kind : LongInt; Key : String; Parent : LongInt) : LongInt;
Var K : LongInt;
Begin
  JNew := -1;
  If NJN >= MAXJN Then
  Begin
    JErr := 'trop de valeurs';
    Exit;
  End;
  K := NJN;
  Inc(NJN);
  JN[K].Kind := Kind;
  JN[K].Key := Copy(Key, 1, 60);
  JN[K].Val := '';
  JN[K].Parent := Parent; JN[K].First := -1; JN[K].Next := -1;
  { a la fin de la liste des enfants }
  If Parent >= 0 Then
  Begin
    If JN[Parent].First < 0 Then JN[Parent].First := K
    Else
    Begin
      Parent := JN[Parent].First;
      While JN[Parent].Next >= 0 Do Parent := JN[Parent].Next;
      JN[Parent].Next := K;
    End;
  End;
  JNew := K;
End;

Function JValue(Key : String; Parent : LongInt) : LongInt;
Var C : Char; K, N : LongInt; S, Kk : String;
Begin
  JValue := -1;
  JSkip;
  If JErr <> '' Then Exit;
  C := JCh;
  If C = '{' Then
  Begin
    N := JNew(0, Key, Parent);
    If N < 0 Then Exit;
    Inc(JPos);
    Repeat
      JSkip;
      If JCh = '}' Then
      Begin
        Inc(JPos);
        Break;
      End;
      If JCh <> '"' Then
      Begin
        JErr := 'cle attendue (position ' + IStr(JPos) + ')';
        Exit;
      End;
      Kk := JString;
      JSkip;
      If JCh <> ':' Then
      Begin
        JErr := '":" attendu (position ' + IStr(JPos) + ')';
        Exit;
      End;
      Inc(JPos);
      If JValue(Kk, N) < 0 Then Exit;
      JSkip;
      If JCh = ',' Then Inc(JPos)
      Else If JCh = '}' Then
      Begin
        Inc(JPos);
        Break;
      End
      Else
      Begin
        JErr := '"," ou "}" attendu (position ' + IStr(JPos) + ')';
        Exit;
      End;
    Until JPos >= JLen;
    JValue := N;
  End
  Else If C = '[' Then
  Begin
    N := JNew(1, Key, Parent);
    If N < 0 Then Exit;
    Inc(JPos);
    K := 0;
    Repeat
      JSkip;
      If JCh = ']' Then
      Begin
        Inc(JPos);
        Break;
      End;
      If JValue(IStr(K), N) < 0 Then Exit;
      Inc(K);
      JSkip;
      If JCh = ',' Then Inc(JPos)
      Else If JCh = ']' Then
      Begin
        Inc(JPos);
        Break;
      End
      Else
      Begin
        JErr := '"," ou "]" attendu (position ' + IStr(JPos) + ')';
        Exit;
      End;
    Until JPos >= JLen;
    JValue := N;
  End
  Else If C = '"' Then
  Begin
    S := JString;
    N := JNew(2, Key, Parent);
    If N < 0 Then Exit;
    JN[N].Val := Copy(S, 1, 200);
    JValue := N;
  End
  Else
  Begin
    S := '';
    While (JPos < JLen) And (JCh In ['0'..'9', '-', '+', '.', 'e', 'E', 'a'..'z']) Do
    Begin
      S := S + JCh;
      Inc(JPos);
    End;
    If S = '' Then
    Begin
      JErr := 'valeur attendue (position ' + IStr(JPos) + ')';
      Exit;
    End;
    If (S = 'true') Or (S = 'false') Then N := JNew(4, Key, Parent)
    Else If S = 'null' Then N := JNew(5, Key, Parent)
    Else If S[1] In ['0'..'9', '-', '+', '.'] Then N := JNew(3, Key, Parent)
    Else
    Begin
      JErr := 'valeur inconnue : ' + S;
      Exit;
    End;
    If N < 0 Then Exit;
    JN[N].Val := S;
    JValue := N;
  End;
End;

{ analyser le texte (adresse A, longueur L) ; rend la racine ou -1 (JErr) }
Function JsonParse(A, L : LongInt) : LongInt;
Var R : LongInt;
Begin
  NJN := 0; JErr := '';
  JTxt := A; JLen := L; JPos := 0;
  { marque d'ordre des octets UTF-8 }
  If (L >= 3) And (RdB(A) = $EF) And (RdB(A + 1) = $BB) And (RdB(A + 2) = $BF) Then JPos := 3;
  JSkip;
  If JPos >= JLen Then
  Begin
    JErr := 'fichier vide';
    JsonParse := -1;
    Exit;
  End;
  R := JValue('', -1);
  If JErr <> '' Then R := -1;
  JsonParse := R;
End;

Function JsonParseStr(S : String) : LongInt;
Begin
  PutZ(LongInt(@JBuf), S);
  JsonParseStr := JsonParse(LongInt(@JBuf), Length(S));
End;

{ lire le fichier N dans JBuf (64 Ko au plus) ; -1 si impossible }
Function JLoadFile(N : String) : LongInt;
Var F : File; Got : LongInt;
Begin
  JLoadFile := -1;
  Assign(F, N);
  {$I-} Reset(F, 1); {$I+}
  If IOResult <> 0 Then Exit;
  Got := 0;
  {$I-} BlockRead(F, JBuf, SizeOf(JBuf) - 1, Got); {$I+}
  If IOResult <> 0 Then Got := 0;
  Close(F);
  If IOResult <> 0 Then ;
  JBuf[Got] := 0;
  JLoadFile := Got;
End;

Function JsonParseFile(N : String) : LongInt;
Var L : LongInt;
Begin
  L := JLoadFile(N);
  If L < 0 Then
  Begin
    JErr := 'lecture impossible';
    JsonParseFile := -1;
    Exit;
  End;
  JsonParseFile := JsonParse(LongInt(@JBuf), L);
End;

{ enfant de la cle K de l'objet O (-1 : absent) }
Function JGet(O : LongInt; K : String) : LongInt;
Var C : LongInt;
Begin
  JGet := -1;
  If O < 0 Then Exit;
  C := JN[O].First;
  While C >= 0 Do
  Begin
    If JN[C].Key = K Then
    Begin
      JGet := C;
      Exit;
    End;
    C := JN[C].Next;
  End;
End;

Function JStr(O : LongInt; K, Def : String) : String;
Var C : LongInt;
Begin
  C := JGet(O, K);
  If (C >= 0) And (JN[C].Kind In [2, 3, 4]) Then JStr := JN[C].Val Else JStr := Def;
End;

Function JNum(O : LongInt; K : String; Def : LongInt) : LongInt;
Var C : LongInt;
Begin
  C := JGet(O, K);
  If (C >= 0) And (JN[C].Kind = 3) Then JNum := StrToInt(JN[C].Val, Def) Else JNum := Def;
End;

Function JBool(O : LongInt; K : String; Def : Boolean) : Boolean;
Var C : LongInt;
Begin
  C := JGet(O, K);
  If (C >= 0) And (JN[C].Kind = 4) Then JBool := JN[C].Val = 'true' Else JBool := Def;
End;

Function JCount(O : LongInt) : LongInt;
Var C, N : LongInt;
Begin
  N := 0;
  If O >= 0 Then
  Begin
    C := JN[O].First;
    While C >= 0 Do
    Begin
      Inc(N);
      C := JN[C].Next;
    End;
  End;
  JCount := N;
End;

Function JItem(O, I : LongInt) : LongInt;
Var C : LongInt;
Begin
  JItem := -1;
  If O < 0 Then Exit;
  C := JN[O].First;
  While (C >= 0) And (I > 0) Do
  Begin
    C := JN[C].Next;
    Dec(I);
  End;
  JItem := C;
End;

{ valeur d'un tableau de chaines (ou d'une chaine) jointe par des blancs,
  chaque element entre guillemets s'il contient un blanc }
Function JJoin(O : LongInt; Quote : Boolean) : String;
Var C : LongInt; R, V : String;
Begin
  R := '';
  If O >= 0 Then
    If JN[O].Kind = 1 Then
    Begin
      C := JN[O].First;
      While C >= 0 Do
      Begin
        V := JN[C].Val;
        If Quote And (Pos(' ', V) > 0) Then V := '"' + V + '"';
        If R <> '' Then R := R + ' ';
        R := R + V;
        C := JN[C].Next;
      End;
    End
    Else R := JN[O].Val;
  JJoin := R;
End;

{ objet "a plat" de settings.json : cle pointee "editor.tabSize" ou objet
  imbrique ("editor" : objet contenant "tabSize") : noeud ou -1 }
Function JSetting(O : LongInt; Key : String) : LongInt;
Var C, K : LongInt;
Begin
  C := JGet(O, Key);
  If C < 0 Then
  Begin
    K := Pos('.', Key);
    If K > 0 Then
    Begin
      C := JGet(O, Copy(Key, 1, K - 1));
      If (C >= 0) And (JN[C].Kind = 0) Then C := JGet(C, Copy(Key, K + 1, 255)) Else C := -1;
    End;
  End;
  JSetting := C;
End;

{ ==================================================================== }
{ Expressions regulieres simples (recherche ".*")                       }
{ ==================================================================== }
{ Pris en charge : caracteres, ".", classes [a-z] [^...], \d \w \s \D
  \W \S \b \t et \x (caractere x), ancres ^ et $, quantificateurs * + ?
  (gourmands) sur un element, alternative "|" au premier niveau ;
  parentheses acceptees pour grouper sans quantificateur. }

Var ReNoCase : Boolean;

Function ReEq(A, B : Char) : Boolean;
Begin
  If ReNoCase Then ReEq := UpCase(A) = UpCase(B) Else ReEq := A = B;
End;

{ longueur de l'element du motif P qui commence en I }
Function ReAtomLen(Const P : String; I : LongInt) : LongInt;
Var J : LongInt;
Begin
  If P[I] = '\' Then
  Begin
    If I < Length(P) Then ReAtomLen := 2 Else ReAtomLen := 1;
  End
  Else If P[I] = '[' Then
  Begin
    J := I + 1;
    If (J <= Length(P)) And (P[J] = '^') Then Inc(J);
    If (J <= Length(P)) And (P[J] = ']') Then Inc(J);
    While (J <= Length(P)) And (P[J] <> ']') Do
    Begin
      If P[J] = '\' Then Inc(J);
      Inc(J);
    End;
    ReAtomLen := MinI(J, Length(P)) - I + 1;
  End
  Else ReAtomLen := 1;
End;

Function ReClassEsc(E, C : Char) : Boolean;
Begin
  Case E Of
    'd' : ReClassEsc := IsDigit(C);
    'D' : ReClassEsc := Not IsDigit(C);
    'w' : ReClassEsc := IsIdCh(C);
    'W' : ReClassEsc := Not IsIdCh(C);
    's' : ReClassEsc := (C = ' ') Or (C = #9);
    'S' : ReClassEsc := (C <> ' ') And (C <> #9);
    't' : ReClassEsc := C = #9;
  Else
    ReClassEsc := ReEq(E, C);
  End;
End;

Function ReAtomMatch(Const P : String; I, L : LongInt; C : Char) : Boolean;
Var J, E : LongInt; Neg, Ok : Boolean; A, B : Char;
Begin
  If P[I] = '.' Then ReAtomMatch := True
  Else If P[I] = '\' Then
  Begin
    If L = 2 Then ReAtomMatch := ReClassEsc(P[I + 1], C) Else ReAtomMatch := C = '\';
  End
  Else If P[I] = '[' Then
  Begin
    E := I + L - 1;
    J := I + 1;
    Neg := (J < E) And (P[J] = '^');
    If Neg Then Inc(J);
    Ok := False;
    While J < E Do
    Begin
      If (P[J] = '\') And (J + 1 < E) Then
      Begin
        If ReClassEsc(P[J + 1], C) Then Ok := True;
        J := J + 2;
        Continue;
      End;
      A := P[J];
      If (J + 2 < E) And (P[J + 1] = '-') Then
      Begin
        B := P[J + 2];
        If ((C >= A) And (C <= B)) Or (ReNoCase And (UpCase(C) >= UpCase(A)) And (UpCase(C) <= UpCase(B))) Then Ok := True;
        J := J + 3;
      End
      Else
      Begin
        If ReEq(A, C) Then Ok := True;
        Inc(J);
      End;
    End;
    ReAtomMatch := Ok <> Neg;
  End
  Else ReAtomMatch := ReEq(P[I], C);
End;

Function ReMatchHere(Const P : String; I : LongInt; Const S : String; J : LongInt; Var EndJ : LongInt) : Boolean;
Var L, K, Mx, Mn : LongInt; Q : Char; Wb : Boolean;
Begin
  ReMatchHere := False;
  { parentheses : sans effet }
  While (I <= Length(P)) And ((P[I] = '(') Or (P[I] = ')')) Do Inc(I);
  If I > Length(P) Then
  Begin
    EndJ := J;
    ReMatchHere := True;
    Exit;
  End;
  If (P[I] = '$') And (I = Length(P)) Then
  Begin
    If J > Length(S) Then
    Begin
      EndJ := J;
      ReMatchHere := True;
    End;
    Exit;
  End;
  If (P[I] = '\') And (I < Length(P)) And (P[I + 1] = 'b') Then
  Begin
    Wb := ((J > 1) And IsIdCh(S[J - 1])) <> ((J <= Length(S)) And IsIdCh(S[J]));
    If Wb Then ReMatchHere := ReMatchHere(P, I + 2, S, J, EndJ);
    Exit;
  End;
  L := ReAtomLen(P, I);
  If I + L <= Length(P) Then Q := P[I + L] Else Q := #0;
  If (Q = '*') Or (Q = '+') Or (Q = '?') Then
  Begin
    If Q = '+' Then Mn := 1 Else Mn := 0;
    Mx := 0;
    While (J + Mx <= Length(S)) And ReAtomMatch(P, I, L, S[J + Mx]) And ((Q <> '?') Or (Mx < 1)) Do Inc(Mx);
    For K := Mx DownTo Mn Do
      If ReMatchHere(P, I + L + 1, S, J + K, EndJ) Then
      Begin
        ReMatchHere := True;
        Exit;
      End;
    Exit;
  End;
  If (J <= Length(S)) And ReAtomMatch(P, I, L, S[J]) Then ReMatchHere := ReMatchHere(P, I + L, S, J + 1, EndJ);
End;

{ une alternative du motif (sans "|") : premiere occurrence a partir de From }
Function ReSearch1(Const P, S : String; From : LongInt; Var MS, ML : LongInt) : Boolean;
Var J, E : LongInt;
Begin
  ReSearch1 := False;
  If (P <> '') And (P[1] = '^') Then
  Begin
    If (From <= 1) And ReMatchHere(P, 2, S, 1, E) Then
    Begin
      MS := 1; ML := E - 1;
      ReSearch1 := True;
    End;
    Exit;
  End;
  For J := From To Length(S) + 1 Do
    If ReMatchHere(P, 1, S, J, E) Then
    Begin
      MS := J; ML := E - J;
      ReSearch1 := True;
      Exit;
    End;
End;

{ occurrence de l'expression P dans S a partir de From (MS : debut, ML :
  longueur) ; l'alternative la plus a gauche l'emporte }
Function ReSearch(P : String; Const S : String; From : LongInt; Var MS, ML : LongInt) : Boolean;
Var K, D, S1, L1 : LongInt; A : String; Found : Boolean;
Begin
  Found := False;
  MS := 0; ML := 0;
  While True Do
  Begin
    { couper au premier "|" hors classe et hors echappement }
    K := 1; D := 0;
    While K <= Length(P) Do
    Begin
      If P[K] = '\' Then Inc(K)
      Else If P[K] = '[' Then D := 1
      Else If P[K] = ']' Then D := 0
      Else If (P[K] = '|') And (D = 0) Then Break;
      Inc(K);
    End;
    A := Copy(P, 1, K - 1);
    If ReSearch1(A, S, From, S1, L1) Then
      If Not Found Or (S1 < MS) Then
      Begin
        MS := S1; ML := L1;
        Found := True;
      End;
    If K > Length(P) Then Break;
    P := Copy(P, K + 1, 255);
  End;
  ReSearch := Found;
End;

{ le motif est-il une expression valide (crochets fermes) ? }
Function ReValid(P : String) : Boolean;
Var K, Par : LongInt; InCls : Boolean;
Begin
  ReValid := False;
  Par := 0; InCls := False;
  K := 1;
  While K <= Length(P) Do
  Begin
    If P[K] = '\' Then
    Begin
      If K = Length(P) Then Exit;
      Inc(K);
    End
    Else If InCls Then
    Begin
      If P[K] = ']' Then InCls := False;
    End
    Else If P[K] = '[' Then
    Begin
      InCls := True;
      If (K < Length(P)) And (P[K + 1] = '^') Then Inc(K);
      If (K < Length(P)) And (P[K + 1] = ']') Then Inc(K);
    End
    Else If P[K] = '(' Then Inc(Par)
    Else If P[K] = ')' Then
    Begin
      Dec(Par);
      If Par < 0 Then Exit;
    End
    Else If (P[K] In ['*', '+', '?']) And ((K = 1) Or (P[K - 1] In ['(', '|'])) Then Exit;
    Inc(K);
  End;
  ReValid := (Par = 0) And Not InCls;
End;

{ ==================================================================== }
{ Recherche dans une ligne selon les options (casse, mot entier,       }
{ expression) : premiere occurrence a partir de From (1..)              }
{ ==================================================================== }

Function MatchIn(Const Pat, S : String; From : LongInt; MCase, MWord, MRegex : Boolean; Var MS, ML : LongInt) : Boolean;
Var P, Q : LongInt; T, F : String;
Begin
  MatchIn := False;
  MS := 0; ML := 0;
  If Pat = '' Then Exit;
  If MRegex Then
  Begin
    ReNoCase := Not MCase;
    Q := From;
    While Q <= Length(S) + 1 Do
    Begin
      If Not ReSearch(Pat, S, Q, MS, ML) Then Exit;
      If (ML = 0) And (MS > Length(S)) Then Exit;
      If Not MWord Or (((MS = 1) Or Not IsIdCh(S[MS - 1])) And ((MS + ML > Length(S)) Or Not IsIdCh(S[MS + ML]))) Then
      Begin
        If ML = 0 Then ML := 0;
        MatchIn := True;
        Exit;
      End;
      Q := MS + 1;
    End;
    Exit;
  End;
  If MCase Then Begin F := Pat; T := S; End Else Begin F := UpStr(Pat); T := UpStr(S); End;
  Q := MaxI(1, From);
  While Q <= Length(T) - Length(F) + 1 Do
  Begin
    P := Pos(F, Copy(T, Q, 255));
    If P = 0 Then Exit;
    P := P + Q - 1;
    If Not MWord Or (((P = 1) Or Not IsIdCh(T[P - 1])) And ((P + Length(F) > Length(T)) Or Not IsIdCh(T[P + Length(F)]))) Then
    Begin
      MS := P; ML := Length(F);
      MatchIn := True;
      Exit;
    End;
    Q := P + 1;
  End;
End;

{ ==================================================================== }
{ Recherche floue de l'ouverture rapide (Ctrl+P)                       }
{ ==================================================================== }
{ Les lettres de la requete doivent apparaitre dans l'ordre (sans casse,
  blancs ignores) ; le score favorise les lettres consecutives, les debuts
  de mots, le nom du fichier plutot que son dossier. -1 : pas trouve. }
Function FuzzyScore(Q, Cand : String) : LongInt;
Var I, J, Sc, Run, NameStart, K : LongInt; C : Char; Prev : Char;
Begin
  FuzzyScore := -1;
  Q := UpStr(Replace(Q, ' ', ''));
  If Q = '' Then
  Begin
    FuzzyScore := 0;
    Exit;
  End;
  Cand := UpStr(Cand);
  NameStart := Length(Cand) - Length(NameOf(Cand)) + 1;
  Sc := 0; Run := 0; J := 1;
  For I := 1 To Length(Q) Do
  Begin
    C := Q[I];
    If C = '/' Then C := '\';
    While (J <= Length(Cand)) And (Cand[J] <> C) Do
    Begin
      Inc(J);
      Run := 0;
    End;
    If J > Length(Cand) Then Exit;
    Inc(Sc);
    If J > 1 Then Prev := Cand[J - 1] Else Prev := '\';
    If (Prev = '\') Or (Prev = '.') Or (Prev = '_') Or (Prev = '-') Or (Prev = ' ') Then Sc := Sc + 8;
    If Run > 0 Then Sc := Sc + 5 * Run;
    If J >= NameStart Then Sc := Sc + 3;
    Inc(Run);
    Inc(J);
  End;
  { nom exact ou debut du nom }
  K := Pos(Q, Copy(Cand, NameStart, 255));
  If K = 1 Then Sc := Sc + 40 Else If K > 0 Then Sc := Sc + 20;
  If UpStr(NoExt(Cand)) = Q Then Sc := Sc + 30;
  Sc := Sc * 4 - Length(Cand) Div 4;
  If Sc < 0 Then Sc := 0;
  FuzzyScore := Sc;
End;

{ ==================================================================== }
{ Comparaison de deux textes (plus longue sous-suite commune) et fusion }
{ a trois voies                                                         }
{ ==================================================================== }
{ Les lignes sont celles de deux documents. Les debuts et fins communs
  sont retires, puis la plus longue sous-suite commune du milieu est
  calculee par programmation dynamique (tableau de 16 bits dans un bloc
  DosAllocMem, 2 millions de cases au plus ; au-dela tout le milieu est
  donne comme change). Resultat : DRow (genre, ligne de A, ligne de B) :
  0 egales, 1 seulement dans A (supprimee), 2 seulement dans B (ajoutee). }

Const
  MAXDROW = 4000;
  DCELLS = 2000000;

Var
  DRK : Array[0..MAXDROW - 1] Of Byte;
  DRA, DRB : Array[0..MAXDROW - 1] Of LongInt;
  NDRow : LongInt;
  DHashA, DHashB : Array[0..MAXDROW - 1] Of LongInt;
  DTooBig : Boolean;

Function LineHash(Const S : String) : LongInt;
Var K, H : LongInt;
Begin
  H := Length(S);
  For K := 1 To Length(S) Do H := ((H Shl 5) Xor (H Shr 27)) Xor Ord(S[K]);
  LineHash := H;
End;

Procedure DAdd(K, A, B : LongInt);
Begin
  If NDRow >= MAXDROW Then Exit;
  DRK[NDRow] := K; DRA[NDRow] := A; DRB[NDRow] := B;
  Inc(NDRow);
End;

Function DEq(WA, I, WB, J : LongInt) : Boolean;
Begin
  DEq := (DHashA[I] = DHashB[J]) And (GetLine(WA, I) = GetLine(WB, J));
End;

{ comparer les documents WA et WB (lignes 0..NA-1 et 0..NB-1) }
Procedure DiffDocs(WA, WB : LongInt);
Var NA, NB, P, SA, SB, MA, MB, I, J, M, V, A, B : LongInt;
Begin
  NDRow := 0;
  DTooBig := False;
  NA := MinI(Docs[WA].NLines, MAXDROW - 1);
  NB := MinI(Docs[WB].NLines, MAXDROW - 1);
  { un document vide a une seule ligne vide : 0 ligne }
  If (NA = 1) And (LineLen(WA, 0) = 0) Then NA := 0;
  If (NB = 1) And (LineLen(WB, 0) = 0) Then NB := 0;
  For I := 0 To NA - 1 Do DHashA[I] := LineHash(GetLine(WA, I));
  For I := 0 To NB - 1 Do DHashB[I] := LineHash(GetLine(WB, I));
  P := 0;
  While (P < NA) And (P < NB) And DEq(WA, P, WB, P) Do Inc(P);
  SA := NA; SB := NB;
  While (SA > P) And (SB > P) And DEq(WA, SA - 1, WB, SB - 1) Do
  Begin
    Dec(SA);
    Dec(SB);
  End;
  For I := 0 To P - 1 Do DAdd(0, I, I);
  MA := SA - P; MB := SB - P;
  M := 0;
  If (MA > 0) And (MB > 0) And ((MA + 1) * (MB + 1) <= DCELLS) Then
    If DosAllocMem(LongInt(@M), (MA + 1) * (MB + 1) * 2, $13) <> 0 Then M := 0;
  If (MA > 0) And (MB > 0) And (M = 0) Then DTooBig := True;
  If M <> 0 Then
  Begin
    { L[i][j] = LCS de A[P+i..SA-1] et B[P+j..SB-1] }
    For I := MA DownTo 0 Do
      For J := MB DownTo 0 Do
      Begin
        If (I = MA) Or (J = MB) Then V := 0
        Else If DEq(WA, P + I, WB, P + J) Then V := RdB(M + ((I + 1) * (MB + 1) + J + 1) * 2) + RdB(M + ((I + 1) * (MB + 1) + J + 1) * 2 + 1) * 256 + 1
        Else
        Begin
          A := RdB(M + ((I + 1) * (MB + 1) + J) * 2) + RdB(M + ((I + 1) * (MB + 1) + J) * 2 + 1) * 256;
          B := RdB(M + (I * (MB + 1) + J + 1) * 2) + RdB(M + (I * (MB + 1) + J + 1) * 2 + 1) * 256;
          V := MaxI(A, B);
        End;
        WrW(M + (I * (MB + 1) + J) * 2, V);
      End;
    I := 0; J := 0;
    While (I < MA) And (J < MB) Do
    Begin
      If DEq(WA, P + I, WB, P + J) Then
      Begin
        DAdd(0, P + I, P + J);
        Inc(I); Inc(J);
      End
      Else
      Begin
        A := RdB(M + ((I + 1) * (MB + 1) + J) * 2) + RdB(M + ((I + 1) * (MB + 1) + J) * 2 + 1) * 256;
        B := RdB(M + (I * (MB + 1) + J + 1) * 2) + RdB(M + (I * (MB + 1) + J + 1) * 2 + 1) * 256;
        If A >= B Then
        Begin
          DAdd(1, P + I, -1);
          Inc(I);
        End
        Else
        Begin
          DAdd(2, -1, P + J);
          Inc(J);
        End;
      End;
    End;
    While I < MA Do Begin DAdd(1, P + I, -1); Inc(I); End;
    While J < MB Do Begin DAdd(2, -1, P + J); Inc(J); End;
    Dummy := DosFreeMem(M);
  End
  Else
  Begin
    For I := P To SA - 1 Do DAdd(1, I, -1);
    For J := P To SB - 1 Do DAdd(2, -1, J);
  End;
  For I := SA To NA - 1 Do DAdd(0, I, SB + I - SA);
End;

{ nombre de lignes ajoutees et supprimees du dernier DiffDocs }
Procedure DiffCount(Var Ad, De : LongInt);
Var K : LongInt;
Begin
  Ad := 0; De := 0;
  For K := 0 To NDRow - 1 Do
    If DRK[K] = 1 Then Inc(De) Else If DRK[K] = 2 Then Inc(Ad);
End;

{ fusion a trois voies : Base, A (actuelle) et B (entrante) -> document R ;
  rend le nombre de conflits (marques <<<<<<< ||||||| ======= >>>>>>>) }
Type
  TMapArr = Array[0..MAXDROW - 1] Of LongInt;
Var
  MapA, MapB : TMapArr;   { ligne de la base -> ligne de A / B (-1) }

Procedure MatchMap(WBase, WX : LongInt; Var Map : TMapArr);
Var K : LongInt;
Begin
  For K := 0 To MAXDROW - 1 Do Map[K] := -1;
  DiffDocs(WBase, WX);
  For K := 0 To NDRow - 1 Do
    If DRK[K] = 0 Then Map[DRA[K]] := DRB[K];
End;

Function SameChunk(WX, X1, X2, WY, Y1, Y2 : LongInt) : Boolean;
Var K : LongInt;
Begin
  SameChunk := False;
  If X2 - X1 <> Y2 - Y1 Then Exit;
  For K := 0 To X2 - X1 - 1 Do
    If GetLine(WX, X1 + K) <> GetLine(WY, Y1 + K) Then Exit;
  SameChunk := True;
End;

Function Merge3(WBase, WA, WB, WR : LongInt; NameA, NameB : String) : LongInt;
Var NBase, NA, NB, I, A, B, J, AJ, BJ, K, Conf : LongInt;

  Procedure Put(W, X1, X2 : LongInt);
  Var Q : LongInt;
  Begin
    For Q := X1 To X2 - 1 Do If DocIns(WR, Docs[WR].NLines, GetLine(W, Q)) Then ;
  End;

  Procedure Chunk(I1, I2, A1, A2, B1, B2 : LongInt);
  Begin
    If SameChunk(WBase, I1, I2, WA, A1, A2) Then Put(WB, B1, B2)
    Else If SameChunk(WBase, I1, I2, WB, B1, B2) Then Put(WA, A1, A2)
    Else If SameChunk(WA, A1, A2, WB, B1, B2) Then Put(WA, A1, A2)
    Else
    Begin
      Inc(Conf);
      If DocIns(WR, Docs[WR].NLines, '<<<<<<< ' + NameA) Then ;
      Put(WA, A1, A2);
      If DocIns(WR, Docs[WR].NLines, '||||||| base') Then ;
      Put(WBase, I1, I2);
      If DocIns(WR, Docs[WR].NLines, '=======') Then ;
      Put(WB, B1, B2);
      If DocIns(WR, Docs[WR].NLines, '>>>>>>> ' + NameB) Then ;
    End;
  End;

Begin
  Conf := 0;
  NBase := Docs[WBase].NLines; NA := Docs[WA].NLines; NB := Docs[WB].NLines;
  If (NBase = 1) And (LineLen(WBase, 0) = 0) Then NBase := 0;
  If (NA = 1) And (LineLen(WA, 0) = 0) Then NA := 0;
  If (NB = 1) And (LineLen(WB, 0) = 0) Then NB := 0;
  MatchMap(WBase, WA, MapA);
  MatchMap(WBase, WB, MapB);
  I := 0; A := 0; B := 0;
  While True Do
  Begin
    { prochain point d'accord : ligne de la base presente dans A et B }
    J := I;
    While (J < NBase) And Not ((MapA[J] >= A) And (MapB[J] >= B)) Do Inc(J);
    If J >= NBase Then
    Begin
      Chunk(I, NBase, A, NA, B, NB);
      Break;
    End;
    AJ := MapA[J]; BJ := MapB[J];
    If (J > I) Or (AJ > A) Or (BJ > B) Then Chunk(I, J, A, AJ, B, BJ);
    If DocIns(WR, Docs[WR].NLines, GetLine(WBase, J)) Then ;
    I := J + 1; A := AJ + 1; B := BJ + 1;
  End;
  K := 0;
  Merge3 := Conf;
End;


{ ==================================================================== }
{ Problemes : lecture des messages des compilateurs et interpretes      }
{ ==================================================================== }
{ Formes reconnues (voir le commentaire de tete) :
    FICHIER(l,c): erreur CODE: message     (CSC, CPPC, MODULA2C, ADAC...)
    FICHIER(l): avertissement: message
    fichier:l:c: error: message            (forme gcc)
    OS2PC: FATAL: ligne N : message        (fichier = source compile)
    OS2PC: warning: ligne N : message
    OS2PC: fichier(l,c) Erreur: message
    OS2PC: identificateur(s) non declare(s) (ligne) : NOM(l) NOM(l)...
    File "x.py", line N   puis   XxxError: message     (PYTHON3)
    x.js:N   puis   XxxError: message                     (NODE)     }

Var
  DiagSrc : String;                    { fichier compile (messages sans nom de fichier) }
  DiagDir : String;                    { repertoire des noms relatifs }
  PendFile : String;                   { Python / Node : emplacement en attente }
  PendLine, PendCol : LongInt;
  DiagTool : String[12];

Procedure ProbClear;
Begin
  NProbs := 0;
  ProbSel := -1;
  ProbTop := 0;
  PendFile := '';
End;

Function ProbFull(F : String) : String;
Begin
  F := Trim(F);
  If (Length(F) >= 2) And (F[1] = '"') And (F[Length(F)] = '"') Then F := Copy(F, 2, Length(F) - 2);
  F := Replace(F, '/', '\');
  If F = '' Then F := DiagSrc
  Else If Not ((Length(F) >= 2) And (F[2] = ':')) And (F[1] <> '\') Then
  Begin
    If DiagDir <> '' Then F := AddSlash(DiagDir) + F;
  End;
  If F <> '' Then F := FullPath(F);
  ProbFull := F;
End;

Procedure ProbAdd(F : String; L, C, K : LongInt; T : String);
Var I : LongInt;
Begin
  If NProbs >= MAXPROB Then Exit;
  T := Trim(T);
  { pas de doublon exact }
  For I := 0 To NProbs - 1 Do
    If (Probs[I].Line = L) And (Probs[I].Col = C) And (Probs[I].Text = Copy(T, 1, 160)) And SameName(Probs[I].FileName, F) Then Exit;
  Probs[NProbs].FileName := Copy(F, 1, 120);
  Probs[NProbs].Line := L;
  Probs[NProbs].Col := C;
  Probs[NProbs].Kind := K;
  Probs[NProbs].Text := Copy(T, 1, 160);
  Probs[NProbs].Src := DiagTool;
  Inc(NProbs);
End;

{ genre d'un message d'apres ses mots ; Rest recoit le texte qui suit le mot }
Function DiagKind(S : String; Var Rest : String) : LongInt;
Var L : String; K, P : LongInt;
Const
  KW : Array[0..9] Of String[16] = ('erreur fatale', 'fatal error', 'erreur', 'error', 'fatal',
    'avertissement', 'warning', 'attention', 'note', 'info');
  KK : Array[0..9] Of LongInt = (MK_ERR, MK_ERR, MK_ERR, MK_ERR, MK_ERR, MK_WARN, MK_WARN, MK_WARN, MK_INFO, MK_INFO);
Begin
  L := LowStr(S);
  DiagKind := -1;
  Rest := Trim(S);
  For K := 0 To 9 Do
  Begin
    P := Pos(KW[K], L);
    If (P > 0) And (P <= 4) Then
    Begin
      DiagKind := KK[K];
      Rest := Trim(Copy(S, P + Length(KW[K]), 255));
      { code eventuel puis ":" (erreur CS1002: ...) }
      P := Pos(':', Rest);
      If (P > 0) And (P <= 14) And (Pos(' ', Copy(Rest, 1, P - 1)) = 0) Then
      Begin
        If P > 1 Then Rest := Copy(Rest, 1, P - 1) + ' ' + Trim(Copy(Rest, P + 1, 255))
        Else Rest := Trim(Copy(Rest, P + 1, 255));
      End;
      Exit;
    End;
  End;
End;

Function AllDigits(S : String) : Boolean;
Var K : LongInt;
Begin
  AllDigits := S <> '';
  For K := 1 To Length(S) Do If Not IsDigit(S[K]) Then AllDigits := False;
End;

{ lire une ligne de sortie ; Vrai si un probleme a ete ajoute }
Function ParseDiag(S : String) : Boolean;
Var T, F, R, Lw : String; P, Q, L, C, K, N0 : LongInt;
Begin
  ParseDiag := False;
  N0 := NProbs;
  S := TrimR(S);
  If S = '' Then Exit;
  T := Trim(S);
  { --- Python --- }
  If Copy(T, 1, 6) = 'File "' Then
  Begin
    P := PosFrom('"', T, 7);
    Q := Pos(', line ', T);
    If (P > 0) And (Q > P) Then
    Begin
      PendFile := ProbFull(Copy(T, 7, P - 7));
      R := Copy(T, Q + 7, 255);
      L := 0; K := 1;
      While (K <= Length(R)) And IsDigit(R[K]) Do Inc(K);
      PendLine := StrToInt(Copy(R, 1, K - 1), 1);
      PendCol := 0;
    End;
    Exit;
  End;
  { --- Node : "fichier.js:N" seul sur sa ligne --- }
  P := Length(T);
  While (P > 0) And IsDigit(T[P]) Do Dec(P);
  If (P > 2) And (P < Length(T)) And (T[P] = ':') And (Pos(' ', T) = 0) Then
  Begin
    Lw := LowStr(Copy(T, 1, P - 1));
    If (Pos('.js', Lw) > 0) Or (Pos('.mjs', Lw) > 0) Or (Pos('.ts', Lw) > 0) Then
    Begin
      PendFile := ProbFull(Copy(T, 1, P - 1));
      PendLine := StrToInt(Copy(T, P + 1, 9), 1);
      PendCol := 0;
      Exit;
    End;
  End;
  { --- "XxxError: message" apres un emplacement en attente --- }
  If PendFile <> '' Then
  Begin
    P := Pos(':', T);
    If (P > 1) And ((Pos('Error', Copy(T, 1, P)) > 0) Or (Pos('Exception', Copy(T, 1, P)) > 0) Or
       (Copy(T, 1, P - 1) = 'KeyboardInterrupt')) And (Pos(' ', Copy(T, 1, P - 1)) = 0) Then
    Begin
      ProbAdd(PendFile, PendLine, PendCol, MK_ERR, T);
      PendFile := '';
      ParseDiag := True;
      Exit;
    End;
  End;
  { --- OS2PC --- }
  If Copy(T, 1, 7) = 'OS2PC: ' Then
  Begin
    T := Trim(Copy(T, 8, 255));
    Lw := LowStr(T);
    If (Copy(Lw, 1, 6) = 'fatal:') Or (Copy(Lw, 1, 8) = 'warning:') Or (Copy(Lw, 1, 13) = 'avertissement') Or
       (Copy(Lw, 1, 7) = 'erreur:') Then
    Begin
      If Lw[1] = 'f' Then K := MK_ERR Else If Lw[1] = 'e' Then K := MK_ERR Else K := MK_WARN;
      P := Pos(':', T);
      R := Trim(Copy(T, P + 1, 255));
      L := 0;
      If Copy(R, 1, 6) = 'ligne ' Then
      Begin
        Q := 7;
        While (Q <= Length(R)) And IsDigit(R[Q]) Do Inc(Q);
        L := StrToInt(Copy(R, 7, Q - 7), 0);
        R := Trim(Copy(R, Q, 255));
        If (R <> '') And (R[1] = ':') Then R := Trim(Copy(R, 2, 255));
      End;
      ProbAdd(DiagSrc, L, 0, K, R);
      ParseDiag := True;
      Exit;
    End;
    If Pos('non declare', Lw) > 0 Then
    Begin
      P := Pos(':', T);
      R := Copy(T, P + 1, 255) + ' ';
      Repeat
        R := Trim(R) + ' ';
        P := Pos('(', R);
        Q := Pos(')', R);
        If (P < 2) Or (Q < P) Then Break;
        F := Copy(R, 1, P - 1);
        L := StrToInt(Copy(R, P + 1, Q - P - 1), 0);
        ProbAdd(DiagSrc, L, 0, MK_ERR, L2('Identificateur non d'#130'clar'#130' : ', 'Undeclared identifier: ') + F);
        R := Copy(R, Q + 1, 255);
      Until R = '';
      ParseDiag := NProbs > N0;
      Exit;
    End;
    S := T;
  End;
  T := Trim(S);
  { --- FICHIER(l,c): ... ou FICHIER(l) ... --- }
  P := 1;
  While True Do
  Begin
    P := PosFrom('(', T, P);
    If P = 0 Then Break;
    Q := PosFrom(')', T, P);
    If Q = 0 Then Break;
    R := Copy(T, P + 1, Q - P - 1);
    K := Pos(',', R);
    If K > 0 Then
    Begin
      If AllDigits(Trim(Copy(R, 1, K - 1))) And AllDigits(Trim(Copy(R, K + 1, 9))) Then
      Begin
        L := StrToInt(Trim(Copy(R, 1, K - 1)), 0);
        C := StrToInt(Trim(Copy(R, K + 1, 9)), 0);
      End
      Else L := -1;
    End
    Else If AllDigits(R) Then
    Begin
      L := StrToInt(R, 0);
      C := 0;
    End
    Else L := -1;
    If (L >= 0) And (P > 1) Then
    Begin
      F := Copy(T, 1, P - 1);
      R := Trim(Copy(T, Q + 1, 255));
      If (R <> '') And (R[1] = ':') Then R := Trim(Copy(R, 2, 255));
      K := DiagKind(R, Lw);
      If K >= 0 Then
      Begin
        If K = MK_ERR Then Lw := Lw Else Lw := Lw;
        ProbAdd(ProbFull(F), L, C, K, Lw);
        ParseDiag := True;
        Exit;
      End;
    End;
    P := Q + 1;
  End;
  { --- fichier:l:c: genre: message --- }
  P := 3;
  While True Do
  Begin
    P := PosFrom(':', T, P);
    If (P = 0) Or (P >= Length(T)) Then Break;
    Q := P + 1;
    While (Q <= Length(T)) And IsDigit(T[Q]) Do Inc(Q);
    If (Q > P + 1) And (Q <= Length(T)) And (T[Q] = ':') Then
    Begin
      F := Copy(T, 1, P - 1);
      L := StrToInt(Copy(T, P + 1, Q - P - 1), 0);
      C := 0;
      R := Copy(T, Q + 1, 255);
      K := 1;
      While (K <= Length(R)) And IsDigit(R[K]) Do Inc(K);
      If (K > 1) And (K <= Length(R)) And (R[K] = ':') Then
      Begin
        C := StrToInt(Copy(R, 1, K - 1), 0);
        R := Copy(R, K + 1, 255);
      End;
      K := DiagKind(Trim(R), Lw);
      If (K >= 0) And (Pos(' ', F) = 0) Then
      Begin
        ProbAdd(ProbFull(F), L, C, K, Lw);
        ParseDiag := True;
        Exit;
      End;
      Break;
    End;
    P := P + 1;
  End;
End;

{ nombre d'erreurs et d'avertissements }
Procedure ProbCounts(Var E, W : LongInt);
Var K : LongInt;
Begin
  E := 0; W := 0;
  For K := 0 To NProbs - 1 Do
    If Probs[K].Kind = MK_ERR Then Inc(E) Else If Probs[K].Kind = MK_WARN Then Inc(W);
End;

{ marque de la ligne I (0..) du fichier N : 0 aucune, MK_ERR, MK_WARN ; C : colonne }
Function ProbMark(N : String; I : LongInt; Var C : LongInt) : LongInt;
Var K, R : LongInt;
Begin
  R := 0; C := 0;
  If (N <> '') And (NProbs > 0) Then
    For K := 0 To NProbs - 1 Do
      If (Probs[K].Line = I + 1) And ((Probs[K].Kind = MK_ERR) Or (Probs[K].Kind = MK_WARN)) Then
        If SameName(Probs[K].FileName, N) Then
          If (R = 0) Or (Probs[K].Kind = MK_ERR) Then
          Begin
            R := Probs[K].Kind;
            C := Probs[K].Col;
          End;
  ProbMark := R;
End;

{ ==================================================================== }
{ Dessin : primitives (coordonnees haut-gauche de la zone client)       }
{ ==================================================================== }

Procedure FillR(Hps, X1, Y1, X2, Y2, C : LongInt);
Var Rc : Array[0..3] Of LongInt;
Begin
  If (X2 <= X1) Or (Y2 <= Y1) Then Exit;
  Rc[0] := X1; Rc[1] := CH - Y2; Rc[2] := X2; Rc[3] := CH - Y1;
  Dummy := WinFillRect(Hps, LongInt(@Rc), C);
End;

Procedure DrawLn(Hps, X1, Y1, X2, Y2, C : LongInt);
Var P : Array[0..1] Of LongInt;
Begin
  Dummy := GpiSetColor(Hps, C);
  P[0] := X1; P[1] := CH - 1 - Y1;
  Dummy := GpiMove(Hps, LongInt(@P));
  P[0] := X2; P[1] := CH - 1 - Y2;
  Dummy := GpiLine(Hps, LongInt(@P));
End;

Procedure Bevel(Hps, X1, Y1, X2, Y2 : LongInt; Up : Boolean);
Var A, B : LongInt;
Begin
  If Up Then Begin A := CLR_WHITE; B := CLR_DARKGRAY; End
  Else Begin A := CLR_DARKGRAY; B := CLR_WHITE; End;
  DrawLn(Hps, X1, Y1, X2 - 1, Y1, A);
  DrawLn(Hps, X1, Y1, X1, Y2 - 1, A);
  DrawLn(Hps, X1, Y2 - 1, X2 - 1, Y2 - 1, B);
  DrawLn(Hps, X2 - 1, Y1, X2 - 1, Y2 - 1, B);
End;

Procedure Frame1(Hps, X1, Y1, X2, Y2, C : LongInt);
Begin
  DrawLn(Hps, X1, Y1, X2 - 1, Y1, C);
  DrawLn(Hps, X1, Y1, X1, Y2 - 1, C);
  DrawLn(Hps, X1, Y2 - 1, X2 - 1, Y2 - 1, C);
  DrawLn(Hps, X2 - 1, Y1, X2 - 1, Y2 - 1, C);
End;

{ texte de taille normale (8 x 16) : cellule haut gauche (X, Y), coupe a XMax }
Procedure TextAt(Hps, X, Y, XMax : LongInt; S : String; Fg, Bg : LongInt);
Var Rc : Array[0..3] Of LongInt;
Begin
  If (S = '') Or (X >= XMax) Then Exit;
  If Length(S) * CHW > XMax - X Then S := Copy(S, 1, (XMax - X + CHW - 1) Div CHW);
  PutZ(LongInt(@TxtBuf), S);
  Rc[0] := X; Rc[1] := CH - Y - CHH; Rc[2] := MinI(XMax, X + Length(S) * CHW); Rc[3] := CH - Y;
  Dummy := WinDrawText(Hps, Length(S), LongInt(@TxtBuf), LongInt(@Rc), Fg, Bg, 0);
End;

{ texte coupe aux blancs sur plusieurs lignes de 16 points ; rend le y
  sous la derniere ligne }
Function TextWrap(Hps, X, Y, XMax : LongInt; S : String; Fg, Bg : LongInt) : LongInt;
Var N, K : LongInt;
Begin
  N := MaxI(4, (XMax - X) Div CHW);
  While S <> '' Do
  Begin
    If Length(S) <= N Then K := Length(S) + 1
    Else
    Begin
      K := N + 1;
      While (K > 1) And (S[K] <> ' ') Do Dec(K);
      If K <= 1 Then K := N + 1;
    End;
    TextAt(Hps, X, Y, XMax, Copy(S, 1, K - 1), Fg, Bg);
    S := Copy(S, K, 255);
    While (S <> '') And (S[1] = ' ') Do Delete(S, 1, 1);
    Y := Y + CHH;
  End;
  TextWrap := Y;
End;

Procedure TextCenter(Hps, X1, Y1, X2, Y2 : LongInt; S : String; Fg, Bg : LongInt);
Var X, Y : LongInt;
Begin
  If Length(S) * CHW > X2 - X1 Then S := Copy(S, 1, MaxI(0, (X2 - X1) Div CHW));
  X := X1 + ((X2 - X1) - Length(S) * CHW) Div 2;
  Y := Y1 + ((Y2 - Y1) - CHH) Div 2;
  TextAt(Hps, X, Y, X2, S, Fg, Bg);
End;

{ --- texte a l'echelle (zoom de l'editeur) : police vectorielle de GPI,
  boite de caractere ZW x ZH points --- }
Var
  ZW, ZH : LongInt;                    { cellule de l'editeur (8 x 16 sans zoom) }

Procedure TextZ(Hps, X, Y, XMax : LongInt; S : String; Fg, Bg : LongInt);
Var P : Array[0..1] Of LongInt; Bx : Array[0..1] Of LongInt; N : LongInt;
Begin
  If (ZW = CHW) And (ZH = CHH) Then
  Begin
    TextAt(Hps, X, Y, XMax, S, Fg, Bg);
    Exit;
  End;
  If (S = '') Or (X >= XMax) Then Exit;
  N := Length(S);
  If N * ZW > XMax - X Then N := (XMax - X + ZW - 1) Div ZW;
  If N <= 0 Then Exit;
  If Bg >= 0 Then FillR(Hps, X, Y, MinI(XMax, X + N * ZW), Y + ZH, Bg);
  PutZ(LongInt(@TxtBuf), Copy(S, 1, N));
  Bx[0] := ZW Shl 16; Bx[1] := ZH Shl 16;
  Dummy := GpiSetCharBox(Hps, LongInt(@Bx));
  Dummy := GpiSetColor(Hps, Fg);
  P[0] := X; P[1] := CH - Y - ZH + (ZH * 5) Div 16;
  Dummy := GpiCharStringAt(Hps, LongInt(@P), N, LongInt(@TxtBuf));
  Bx[0] := CHW Shl 16; Bx[1] := CHH Shl 16;
  Dummy := GpiSetCharBox(Hps, LongInt(@Bx));
End;

{ triangles : Dir 0 haut, 1 bas, 2 gauche, 3 droite }
Procedure Arrow(Hps, X1, Y1, X2, Y2, Dir, C : LongInt);
Var Cx, Cy, K : LongInt;
Begin
  Cx := (X1 + X2) Div 2; Cy := (Y1 + Y2) Div 2;
  For K := 0 To 3 Do
    Case Dir Of
      0 : DrawLn(Hps, Cx - K, Cy - 2 + K, Cx + K, Cy - 2 + K, C);
      1 : DrawLn(Hps, Cx - K, Cy + 1 - K, Cx + K, Cy + 1 - K, C);
      2 : DrawLn(Hps, Cx - 2 + K, Cy - K, Cx - 2 + K, Cy + K, C);
      3 : DrawLn(Hps, Cx + 1 - K, Cy - K, Cx + 1 - K, Cy + K, C);
    End;
End;

{ ==================================================================== }
{ Icones 16 x 16 (dessinees ici, une lettre par point)                  }
{ ==================================================================== }

Const
  NICON = 35;
  IC_FILES = 0; IC_SEARCH = 1; IC_SCM = 2; IC_RUN = 3; IC_EXT = 4; IC_GEAR = 5;
  IC_FOLDER = 6; IC_FOLDOPEN = 7; IC_FILE = 8; IC_PAS = 9; IC_CS = 10; IC_CPP = 11; IC_JS = 12;
  IC_JSON = 13; IC_MD = 14; IC_PY = 15; IC_HTML = 16; IC_CMD = 17; IC_ERR = 18; IC_WARN = 19;
  IC_INFO = 20; IC_CLOSE = 21; IC_TERM = 22; IC_PLUS = 23; IC_REFRESH = 24; IC_CHECK = 25;
  IC_SPLIT = 26; IC_TRASH = 27; IC_BRANCH = 28; IC_SYNC = 29; IC_COLLAPSE = 30; IC_NEWFOLD = 31;
  IC_HIST = 32; IC_MAX = 33; IC_CHAT = 34;
  { . fond (couleur du dessous), k noir, w blanc, g gris fonce, l gris clair, b bleu fonce,
    B bleu, r rouge fonce, R rouge, y jaune, Y jaune fonce, n vert fonce, G vert, c cyan fonce, C cyan }
  IcoChars = '.kwglbBrRyYnGcC';
  IcoPal : Array[0..14] Of LongInt = ($CCCCCC, $000000, $FFFFFF, $808080, $AAAAAA, $000080, $0000FF,
    $800000, $FF0000, $FFFF00, $808000, $008000, $00C000, $008080, $00C0C0);
  IcoRows : Array[0..NICON * 16 - 1] Of String[16] = (
    { 0 fichiers (Explorateur) }
    '................', '..kkkkkkk.......', '..kwwwwwkk......', '..kwwwwwkwk.....',
    '..kwwwwwkkkk....', '..kwwkkkkkwk....', '..kwwwwwwwwk....', '..kwwkkkkkwkkkk.',
    '..kwwwwwwwwkwwk.', '..kwwkkkkkwkwwk.', '..kwwwwwwwwkwwk.', '..kkkkkkkkkkwwk.',
    '.....kwwwwwwwwk.', '.....kkkkkkkkkk.', '................', '................',
    { 1 recherche }
    '................', '.....kkkk.......', '...kk....kk.....', '..k..wwww..k....',
    '..k.wwwwww.k....', '.k.wwwwwwww.k...', '.k.wwwwwwww.k...', '.k.wwwwwwww.k...',
    '..k.wwwwww.k....', '..k..wwww..k....', '...kk....kkk....', '.....kkkk.kkk...',
    '...........kkk..', '............kkk.', '.............kk.', '................',
    { 2 gestion de source }
    '................', '...kk.......kk..', '..kGGk.....kGGk.', '..kGGk.....kGGk.',
    '...kk.......kk..', '...kk.......k...', '...kk......k....', '...kk.....k.....',
    '...kk....k......', '...kk...k.......', '...kk..k........', '...kkkk.........',
    '..kGGk..........', '..kGGk..........', '...kk...........', '................',
    { 3 executer et deboguer }
    '................', '...kk...........', '...kGkk.........', '...kGGGkk.......',
    '...kGGGGGkk.....', '...kGGGGGGGkk...', '...kGGGGGGGGGk..', '...kGGGGGGGGGGk.',
    '...kGGGGGGGGGk..', '...kGGGGGGGkk...', '...kGGGGGkk.....', '...kGGGkk.......',
    '...kGkk.........', '...kk...........', '................', '................',
    { 4 extensions }
    '................', '.kkkkkk.........', '.kBBBBk.........', '.kBBBBk..kkkkkk.',
    '.kBBBBk..kRRRRk.', '.kBBBBk..kRRRRk.', '.kkkkkk..kRRRRk.', '.........kkkkkk.',
    '.kkkkkk.kkkkkk..', '.kYYYYk.kGGGGk..', '.kYYYYk.kGGGGk..', '.kYYYYk.kGGGGk..',
    '.kYYYYk.kGGGGk..', '.kkkkkk.kkkkkk..', '................', '................',
    { 5 engrenage }
    '................', '.......kk.......', '...kk.kggk.kk...', '...kgkkggkkgk...',
    '....kggggggk....', '..kkgggkkgggkk..', '.kggggk..kggggk.', '.kgggk....kgggk.',
    '.kgggk....kgggk.', '.kggggk..kggggk.', '..kkgggkkgggkk..', '....kggggggk....',
    '...kgkkggkkgk...', '...kk.kggk.kk...', '.......kk.......', '................',
    { 6 dossier ferme }
    '................', '................', '..kkkkk.........', '.kYyyyyk........',
    '.kYyyyyykkkkkkk.', '.kyyyyyyyyyyyYk.', '.kyyyyyyyyyyyYk.', '.kyyyyyyyyyyyYk.',
    '.kyyyyyyyyyyyYk.', '.kyyyyyyyyyyyYk.', '.kyyyyyyyyyyyYk.', '.kyyyyyyyyyyyYk.',
    '.kYYYYYYYYYYYYk.', '.kkkkkkkkkkkkkk.', '................', '................',
    { 7 dossier ouvert }
    '................', '................', '..kkkkk.........', '.kYyyyyk........',
    '.kYyyyyykkkkkk..', '.kyyyyyyyyyyyk..', '.kyykkkkkkkkkkkk', '.kykyyyyyyyyyyYk',
    '.kykyyyyyyyyyYk.', '.kkyyyyyyyyyyYk.', '.kkyyyyyyyyyYk..', '.kyyyyyyyyyyYk..',
    '.kYYYYYYYYYYYk..', '.kkkkkkkkkkkkk..', '................', '................',
    { 8 fichier }
    '................', '...kkkkkkk......', '...kwwwwwkk.....', '...kwwwwwkwk....',
    '...kwwwwwkkkk...', '...kwwwwwwwwk...', '...kwwwwwwwwk...', '...kwwwwwwwwk...',
    '...kwwwwwwwwk...', '...kwwwwwwwwk...', '...kwwwwwwwwk...', '...kwwwwwwwwk...',
    '...kwwwwwwwwk...', '...kkkkkkkkkk...', '................', '................',
    { 9 Pascal }
    '................', '..kkkkkkkk......', '..kwwwwwwkk.....', '..kwwwwwwkwk....',
    '..kwbbbbwkkkk...', '..kwbwwwbwwwk...', '..kwbwwwbwwwk...', '..kwbbbbwwwwk...',
    '..kwbwwwwwwwk...', '..kwbwwwwwwwk...', '..kwbwwwwwwwk...', '..kwwwwwwwwwk...',
    '..kwwwwwwwwwk...', '..kkkkkkkkkkk...', '................', '................',
    { 10 C# }
    '................', '..kkkkkkkk......', '..kwwwwwwkk.....', '..kwwwwwwkwk....',
    '..kwwnnnwkkkk...', '..kwnwwwwnwnk...', '..kwnwwwnnnnn...', '..kwnwwwwnwnk...',
    '..kwnwwwnnnnn...', '..kwnwwwwnwnk...', '..kwwnnnwwwwk...', '..kwwwwwwwwwk...',
    '..kwwwwwwwwwk...', '..kkkkkkkkkkk...', '................', '................',
    { 11 C / C++ }
    '................', '..kkkkkkkk......', '..kwwwwwwkk.....', '..kwwwwwwkwk....',
    '..kwwBBBwkkkk...', '..kwBwwwwwwwk...', '..kwBwwBwwBwk...', '..kwBwBBBBBBk...',
    '..kwBwwBwwBwk...', '..kwBwwwwwwwk...', '..kwwBBBwwwwk...', '..kwwwwwwwwwk...',
    '..kwwwwwwwwwk...', '..kkkkkkkkkkk...', '................', '................',
    { 12 JavaScript }
    '................', '................', '.kkkkkkkkkkkkkk.', '.kyyyyyyyyyyyyk.',
    '.kyyyyyyyyyyyyk.', '.kyyyykyyykkkyk.', '.kyyyykyykyyyyk.', '.kyyyykyyykkyyk.',
    '.kyyyykyyyyykyk.', '.kykyykyyyyykyk.', '.kyykkyyykkkyyk.', '.kyyyyyyyyyyyyk.',
    '.kyyyyyyyyyyyyk.', '.kkkkkkkkkkkkkk.', '................', '................',
    { 13 JSON }
    '................', '................', '...kk......kk...', '..k..........k..',
    '..k..........k..', '..k...Y..Y...k..', '..k..........k..', '.k............k.',
    '..k..........k..', '..k...Y..Y...k..', '..k..........k..', '..k..........k..',
    '...kk......kk...', '................', '................', '................',
    { 14 Markdown }
    '................', '................', '.kkkkkkkkkkkkkk.', '.kwwwwwwwwwwwwk.',
    '.kwbwwwbwwwbwwk.', '.kwbbwbbwwwbwwk.', '.kwbwbwbwwwbwwk.', '.kwbwwwbwbbbbbk.',
    '.kwbwwwbwwbbbwk.', '.kwbwwwbwwwbwwk.', '.kwwwwwwwwwwwwk.', '.kkkkkkkkkkkkkk.',
    '................', '................', '................', '................',
    { 15 Python }
    '................', '.....bbbbb......', '....bwbbbbb.....', '....bbbbbbb.....',
    '.........bb.....', '..bbbbbbbbbyyy..', '.bbbbbbbbbbyyyy.', '.bbbbbbbbbyyyyy.',
    '.bbbbbyyyyyyyyy.', '.bbbbyyyyyyyyyy.', '..bbbyyyyyyyyy..', '.....yy.........',
    '.....yyyyyyy....', '.....yyyyywy....', '......yyyyy.....', '................',
    { 16 HTML / XML }
    '................', '................', '................', '....kk....kk....',
    '...kRk....kRk...', '..kRk......kRk..', '.kRk...kk...kRk.', 'kRk...kRk....kRk',
    '.kRk..kRk...kRk.', '..kRk.kRk..kRk..', '...kRkRk...kRk..', '....kkk.....kk..',
    '................', '................', '................', '................',
    { 17 commande / terminal }
    '................', '................', '.kkkkkkkkkkkkkk.', '.kbbbbbbbbbbbbk.',
    '.kkkkkkkkkkkkkk.', '.kkwkkkkkkkkkkk.', '.kkkwkkkkkkkkkk.', '.kkkkwkkkkkkkkk.',
    '.kkkwkkkkkkkkkk.', '.kkwkkkwwwwkkkk.', '.kkkkkkkkkkkkkk.', '.kkkkkkkkkkkkkk.',
    '.kkkkkkkkkkkkkk.', '................', '................', '................',
    { 18 erreur }
    '................', '.....kkkkkk.....', '...kkRRRRRRkk...', '..kRRRRRRRRRRk..',
    '..kRRwRRRRwRRk..', '.kRRRwwRRwwRRRk.', '.kRRRRwwwwRRRRk.', '.kRRRRRwwRRRRRk.',
    '.kRRRRwwwwRRRRk.', '.kRRRwwRRwwRRRk.', '..kRRwRRRRwRRk..', '..kRRRRRRRRRRk..',
    '...kkRRRRRRkk...', '.....kkkkkk.....', '................', '................',
    { 19 avertissement }
    '................', '.......kk.......', '......kyyk......', '......kyyk......',
    '.....kyyyyk.....', '.....kykkyk.....', '....kyykkyyk....', '....kyykkyyk....',
    '...kyyykkyyyk...', '...kyyykkyyyk...', '..kyyyyyyyyyyk..', '..kyyyykkyyyyk..',
    '.kyyyyyyyyyyyyk.', '.kkkkkkkkkkkkkk.', '................', '................',
    { 20 information }
    '................', '.....kkkkkk.....', '...kkBBBBBBkk...', '..kBBBBwwBBBBk..',
    '..kBBBBwwBBBBk..', '.kBBBBBBBBBBBBk.', '.kBBBBwwwBBBBBk.', '.kBBBBBwwBBBBBk.',
    '.kBBBBBwwBBBBBk.', '.kBBBBBwwBBBBBk.', '..kBBBwwwwBBBk..', '..kBBBBBBBBBBk..',
    '...kkBBBBBBkk...', '.....kkkkkk.....', '................', '................',
    { 21 fermer }
    '................', '................', '................', '................',
    '....kk....kk....', '.....kk..kk.....', '......kkkk......', '.......kk.......',
    '......kkkk......', '.....kk..kk.....', '....kk....kk....', '................',
    '................', '................', '................', '................',
    { 22 terminal (panneau) }
    '................', '................', '................', '..k.............',
    '...k............', '....k...........', '.....k..........', '....k...........',
    '...k............', '..k.....kkkkk...', '................', '................',
    '................', '................', '................', '................',
    { 23 plus }
    '................', '................', '................', '.......kk.......',
    '.......kk.......', '.......kk.......', '.......kk.......', '...kkkkkkkkkk...',
    '...kkkkkkkkkk...', '.......kk.......', '.......kk.......', '.......kk.......',
    '.......kk.......', '................', '................', '................',
    { 24 actualiser }
    '................', '................', '.....kkkkk.k....', '....k.....kk....',
    '...k.....kkk....', '...k............', '..k.............', '..k.............',
    '..k.............', '..k.........k...', '...k.......k....', '...k......k.....',
    '....kkkkkk......', '................', '................', '................',
    { 25 valider }
    '................', '................', '................', '.............k..',
    '............kk..', '...........kk...', '..........kk....', '..kk.....kk.....',
    '...kk...kk......', '....kk.kk.......', '.....kkk........', '......k.........',
    '................', '................', '................', '................',
    { 26 fractionner }
    '................', '................', '.kkkkkkkkkkkkkk.', '.k.....k......k.',
    '.k.....k......k.', '.k.....k......k.', '.k.....k......k.', '.k.....k......k.',
    '.k.....k......k.', '.k.....k......k.', '.k.....k......k.', '.k.....k......k.',
    '.kkkkkkkkkkkkkk.', '................', '................', '................',
    { 27 corbeille / abandonner }
    '................', '................', '......kkkk......', '..kkkkkkkkkkkk..',
    '...k........k...', '...k.k.k.k..k...', '...k.k.k.k..k...', '...k.k.k.k..k...',
    '...k.k.k.k..k...', '...k.k.k.k..k...', '...k.k.k.k..k...', '...k........k...',
    '....kkkkkkkk....', '................', '................', '................',
    { 28 branche }
    '................', '...kk...........', '..k..k......kk..', '..k..k.....k..k.',
    '...kk......k..k.', '...k........kk..', '...k........k...', '...k.......k....',
    '...k......k.....', '...k....kk......', '...k..kk........', '...kkk..........',
    '..k..k..........', '..k..k..........', '...kk...........', '................',
    { 29 synchroniser }
    '................', '................', '.....kkkkk.k....', '....k.....kk....',
    '...k.....kkk....', '..k.............', '..k.........k...', '..k.........k...',
    '...........k....', '....kkk.....k...', '....kk.....k....', '....k.kkkkk.....',
    '................', '................', '................', '................',
    { 30 tout replier }
    '................', '................', '.kkkkkkkkkkkkkk.', '.k............k.',
    '.k............k.', '.k............k.', '.k..kkkkkkkk..k.', '.k............k.',
    '.k............k.', '.k............k.', '.kkkkkkkkkkkkkk.', '................',
    '................', '................', '................', '................',
    { 31 nouveau dossier }
    '................', '................', '..kkkkk.........', '.kYyyyyk........',
    '.kYyyyyykkkkkk..', '.kyyyyyyyyyyyk..', '.kyyyyyyyyyykkk.', '.kyyyyyyyyyykGk.',
    '.kyyyyyyyykkkGkk', '.kyyyyyyyykGGGGk', '.kyyyyyyyykkkGkk', '.kyyyyyyyyyykGk.',
    '.kkkkkkkkkkkkkk.', '................', '................', '................',
    { 32 historique (horloge) }
    '................', '.....kkkkkk.....', '...kkwwwwwwkk...', '..kwwwwkwwwwwk..',
    '..kwwwwkwwwwwk..', '.kwwwwwkwwwwwwk.', '.kwwwwwkwwwwwwk.', '.kwwwwwkkkkkwwk.',
    '.kwwwwwwwwwwwwk.', '.kwwwwwwwwwwwwk.', '..kwwwwwwwwwwk..', '..kwwwwwwwwwwk..',
    '...kkwwwwwwkk...', '.....kkkkkk.....', '................', '................',
    { 33 agrandir }
    '................', '................', '..kkkkkkkkkkkk..', '..kbbbbbbbbbbk..',
    '..kbbbbbbbbbbk..', '..kwwwwwwwwwwk..', '..kwwwwwwwwwwk..', '..kwwwwwwwwwwk..',
    '..kwwwwwwwwwwk..', '..kwwwwwwwwwwk..', '..kwwwwwwwwwwk..', '..kwwwwwwwwwwk..',
    '..kkkkkkkkkkkk..', '................', '................', '................',
    { 34 clavardage (bulles) }
    '................', '.kkkkkkkkkk.....', '.kwwwwwwwwk.....', '.kwbbbbbbwk.....',
    '.kwwwwwwwwk.....', '.kwbbbbwwwk.....', '.kkwkkkkkkkkkkk.', '..kk.kCCCCCCCCk.',
    '..k..kCkkkkkkCk.', '.....kCCCCCCCCk.', '.....kCkkkkCCCk.', '.....kCCCCCCCCk.',
    '.....kkkkkkkkCk.', '............kk..', '............k...', '................');

Var
  IcoBmi : Array[0..16 + 256 * 4 - 1] Of Byte;
  IcoBits : Array[0..NICON * 16 * 16 - 1] Of Byte;
  IcoReady : Boolean;
  IcoBg : LongInt;

Procedure IcoInit;
Var I, R, K, C, A : LongInt; S : String[16];
Begin
  FillChar(IcoBmi, SizeOf(IcoBmi), 0);
  WrL(LongInt(@IcoBmi), 16);
  WrL(LongInt(@IcoBmi) + 4, NICON * 16);
  WrL(LongInt(@IcoBmi) + 8, 16);
  WrW(LongInt(@IcoBmi) + 12, 1);
  WrW(LongInt(@IcoBmi) + 14, 8);
  For I := 0 To 14 Do
  Begin
    A := LongInt(@IcoBmi) + 16 + I * 4;
    WrB(A, IcoPal[I] And 255);
    WrB(A + 1, (IcoPal[I] Shr 8) And 255);
    WrB(A + 2, (IcoPal[I] Shr 16) And 255);
  End;
  For I := 0 To NICON - 1 Do
    For R := 0 To 15 Do
    Begin
      S := IcoRows[I * 16 + R];
      For K := 1 To 16 Do
      Begin
        If K <= Length(S) Then C := Pos(S[K], IcoChars) - 1 Else C := 0;
        If C < 0 Then C := 0;
        IcoBits[(15 - R) * NICON * 16 + I * 16 + K - 1] := C;
      End;
    End;
  IcoBg := $CCCCCC;
  IcoReady := True;
End;

{ icone I en (X, Y) sur un fond RGB Bg ($CCCCCC gris, $FFFFFF blanc) }
Procedure DrawIconBg(Hps, I, X, Y, Bg : LongInt);
Var P : Array[0..7] Of LongInt;
Begin
  If Not IcoReady Then IcoInit;
  If Bg <> IcoBg Then
  Begin
    WrB(LongInt(@IcoBmi) + 16, Bg And 255);
    WrB(LongInt(@IcoBmi) + 17, (Bg Shr 8) And 255);
    WrB(LongInt(@IcoBmi) + 18, (Bg Shr 16) And 255);
    IcoBg := Bg;
  End;
  P[0] := X; P[1] := CH - Y - 16; P[2] := X + 16; P[3] := CH - Y;
  P[4] := I * 16; P[5] := 0; P[6] := I * 16 + 16; P[7] := 16;
  Dummy := GpiDrawBits(Hps, LongInt(@IcoBits), LongInt(@IcoBmi), 4, LongInt(@P), $CC, 0);
End;

Procedure DrawIcon(Hps, I, X, Y : LongInt);
Begin
  DrawIconBg(Hps, I, X, Y, $CCCCCC);
End;

{ icone d'un fichier d'apres son langage }
Function FileIcon(N : String) : LongInt;
Var L : LongInt;
Begin
  L := LangOfName(N);
  Case L Of
    LG_PASCAL, LG_M2, LG_OBERON, LG_ADA : FileIcon := IC_PAS;
    LG_CS, LG_JAVA : FileIcon := IC_CS;
    LG_C, LG_CPP, LG_FORTRAN, LG_COBOL, LG_ASM, LG_RUST, LG_PLI : FileIcon := IC_CPP;
    LG_JS, LG_TS : FileIcon := IC_JS;
    LG_JSON, LG_JSONC, LG_INI : FileIcon := IC_JSON;
    LG_MD : FileIcon := IC_MD;
    LG_PY, LG_RUBY, LG_PERL : FileIcon := IC_PY;
    LG_HTML, LG_XML, LG_CSS, LG_PHP : FileIcon := IC_HTML;
    LG_BAT, LG_REXX, LG_BASIC : FileIcon := IC_CMD;
  Else
    FileIcon := IC_FILE;
  End;
End;


{ ==================================================================== }
{ Annonces (procedures ecrites plus bas)                               }
{ ==================================================================== }

Procedure Redraw; Forward;
Procedure RedrawStatus; Forward;
Procedure RedrawEditors; Forward;
Procedure RedrawSide; Forward;
Procedure RedrawPanel; Forward;
Procedure UpdateTitle; Forward;
Procedure Layout; Forward;
Procedure IniSave; Forward;
Procedure ExplSync; Forward;
Procedure ScmRefresh; Forward;
Procedure UpdateMenus; Forward;
Procedure PaintChat(Hps : LongInt); Forward;

{ ==================================================================== }
{ Geometrie des groupes d'editeurs                                      }
{ ==================================================================== }

Const
  BRH = 18;                            { fil d'Ariane sous les onglets }
  MINIW = 64;                          { minicarte }

Var
  GX1, GY1, GX2, GY2 : Array[0..1] Of LongInt;
  SideX1, SideX2 : LongInt;

{ rectangle du texte du groupe G (sans marge, barres ni minicarte) }
Procedure TextRect(G : LongInt; Var X1, Y1, X2, Y2 : LongInt);
Begin
  X1 := GX1[G]; Y1 := GY1[G] + TABH + BRH; X2 := GX2[G] - SBW; Y2 := GY2[G];
  If Not SetWordWrap Then Y2 := Y2 - SBW;
  If MiniOn Then X2 := X2 - MINIW;
End;

{ largeur de la marge (numeros + pliage) du document W }
Function GutW(W : LongInt) : LongInt;
Var N, D : LongInt;
Begin
  If (W < 0) Or (Docs[W].Kind <> DK_TEXT) Then
  Begin
    GutW := 4;
    Exit;
  End;
  If Not SetLineNumbers Then
  Begin
    GutW := GUTF + 6;
    Exit;
  End;
  N := Docs[W].NLines; D := 1;
  While N >= 10 Do Begin N := N Div 10; Inc(D); End;
  If D < 3 Then D := 3;
  GutW := (D + 1) * ZW + GUTF;
End;

Function GrpDoc(G : LongInt) : LongInt;
Begin
  If (G < NGroups) And (GrpN[G] > 0) And (GrpAct[G] >= 0) Then GrpDoc := GrpTabs[G, GrpAct[G]]
  Else GrpDoc := -1;
End;

{ document actif (groupe courant) }
Function ActDoc : LongInt;
Begin
  ActDoc := GrpDoc(CurGrp);
End;

{ document texte actif (sinon -1) }
Function ActEdit : LongInt;
Var W : LongInt;
Begin
  W := ActDoc;
  If (W >= 0) And (Docs[W].Kind <> DK_TEXT) Then W := -1;
  ActEdit := W;
End;

Function Rows(G : LongInt) : LongInt;
Var X1, Y1, X2, Y2 : LongInt;
Begin
  TextRect(G, X1, Y1, X2, Y2);
  Rows := MaxI(1, (Y2 - Y1) Div ZH);
End;

Function Cols(G : LongInt) : LongInt;
Var X1, Y1, X2, Y2 : LongInt;
Begin
  TextRect(G, X1, Y1, X2, Y2);
  Cols := MaxI(1, (X2 - X1 - GutW(GrpDoc(G)) - 4) Div ZW);
End;

{ --- vue (curseur, defilement, selection) de chaque onglet --- }

Procedure SaveLive;
Var W : LongInt;
Begin
  If (LiveG < 0) Or (LiveG >= NGroups) Or (LiveT < 0) Or (LiveT >= GrpN[LiveG]) Then Exit;
  W := GrpTabs[LiveG, LiveT];
  GrpView[LiveG, LiveT].CX := Docs[W].CX; GrpView[LiveG, LiveT].CY := Docs[W].CY;
  GrpView[LiveG, LiveT].TopL := Docs[W].TopL; GrpView[LiveG, LiveT].LeftC := Docs[W].LeftC;
  GrpView[LiveG, LiveT].SAX := Docs[W].SAX; GrpView[LiveG, LiveT].SAY := Docs[W].SAY;
  GrpView[LiveG, LiveT].SelOn := Docs[W].SelOn;
End;

{ charger dans son document la vue de l'onglet actif du groupe G }
Procedure UseView(G : LongInt);
Var W, T : LongInt;
Begin
  If (G < 0) Or (G >= NGroups) Then Exit;
  T := GrpAct[G];
  If (T < 0) Or (T >= GrpN[G]) Then Exit;
  If (LiveG = G) And (LiveT = T) Then Exit;
  SaveLive;
  W := GrpTabs[G, T];
  Docs[W].CX := GrpView[G, T].CX; Docs[W].CY := GrpView[G, T].CY;
  Docs[W].TopL := GrpView[G, T].TopL; Docs[W].LeftC := GrpView[G, T].LeftC;
  Docs[W].SAX := GrpView[G, T].SAX; Docs[W].SAY := GrpView[G, T].SAY;
  Docs[W].SelOn := GrpView[G, T].SelOn;
  If Docs[W].CY >= Docs[W].NLines Then Docs[W].CY := MaxI(0, Docs[W].NLines - 1);
  If Docs[W].TopL >= Docs[W].NLines Then Docs[W].TopL := MaxI(0, Docs[W].NLines - 1);
  LiveG := G; LiveT := T;
End;

{ ==================================================================== }
{ Pliage, retour a la ligne : lignes visibles                           }
{ ==================================================================== }

Function Hidden(W, I : LongInt) : Boolean;
Var K : LongInt;
Begin
  Hidden := False;
  For K := 0 To Docs[W].NFold - 1 Do
    If (I > Docs[W].Folds[K]) And (I <= Docs[W].FoldE[K]) Then
    Begin
      Hidden := True;
      Exit;
    End;
End;

Function IsFolded(W, I : LongInt) : Boolean;
Var K : LongInt;
Begin
  IsFolded := False;
  For K := 0 To Docs[W].NFold - 1 Do
    If Docs[W].Folds[K] = I Then IsFolded := True;
End;

Function NextVis(W, I : LongInt) : LongInt;
Begin
  Repeat
    Inc(I);
  Until (I >= Docs[W].NLines) Or Not Hidden(W, I);
  NextVis := I;
End;

Function PrevVis(W, I : LongInt) : LongInt;
Begin
  Repeat
    Dec(I);
  Until (I < 0) Or Not Hidden(W, I);
  If I < 0 Then I := 0;
  PrevVis := I;
End;

{ fin de la region que l'on peut plier a la ligne I (selon le retrait,
  ou l'accolade / begin) ; -1 : rien a plier }
Function FoldEnd(W, I : LongInt) : LongInt;
Var Ind, K, Last : LongInt; S, T : String;
Begin
  FoldEnd := -1;
  If (I < 0) Or (I >= Docs[W].NLines - 1) Then Exit;
  S := GetLine(W, I);
  If Trim(S) = '' Then Exit;
  Ind := IndentOf(S);
  Last := -1;
  K := I + 1;
  While K < Docs[W].NLines Do
  Begin
    T := GetLine(W, K);
    If Trim(T) <> '' Then
    Begin
      If IndentOf(T) <= Ind Then
      Begin
        { la ligne fermante (accolade, end, until) fait partie de la region }
        T := LowStr(Trim(T));
        If (IndentOf(GetLine(W, K)) = Ind) And ((T[1] = '}') Or (T[1] = ']') Or (T[1] = ')') Or (Copy(T, 1, 3) = 'end') Or
           (Copy(T, 1, 5) = 'until') Or (Copy(T, 1, 2) = '</')) And (Last >= 0) Then Last := K;
        Break;
      End;
      Last := K;
    End;
    Inc(K);
  End;
  If Last > I Then FoldEnd := Last;
End;

Function LineRows(G, W, I : LongInt) : LongInt;
Var C, N : LongInt;
Begin
  If Not SetWordWrap Then
  Begin
    LineRows := 1;
    Exit;
  End;
  C := Cols(G);
  N := LineLen(W, I);
  If N <= C Then LineRows := 1 Else LineRows := (N + C - 1) Div C;
End;

{ ==================================================================== }
{ Curseur et defilement                                                 }
{ ==================================================================== }

Procedure ShowCursor(W : LongInt);
Var R, C, N, I, G : LongInt;
Begin
  If TestMode Then Exit;
  G := LiveG;
  If (G < 0) Or (GrpDoc(G) <> W) Then G := CurGrp;
  R := Rows(G); C := Cols(G);
  If Hidden(W, Docs[W].CY) Then Docs[W].CY := PrevVis(W, Docs[W].CY);
  If Docs[W].CY < Docs[W].TopL Then Docs[W].TopL := Docs[W].CY;
  If Hidden(W, Docs[W].TopL) Then Docs[W].TopL := PrevVis(W, Docs[W].TopL);
  { rangees de TopL au curseur }
  Repeat
    N := 0;
    I := Docs[W].TopL;
    While (I <= Docs[W].CY) And (I < Docs[W].NLines) Do
    Begin
      N := N + LineRows(G, W, I);
      I := NextVis(W, I);
    End;
    If (N > R) And (Docs[W].TopL < Docs[W].CY) Then Docs[W].TopL := NextVis(W, Docs[W].TopL) Else Break;
  Until False;
  If SetWordWrap Then Docs[W].LeftC := 0
  Else
  Begin
    If Docs[W].CX < Docs[W].LeftC Then Docs[W].LeftC := MaxI(0, Docs[W].CX - 4);
    If Docs[W].CX >= Docs[W].LeftC + C Then Docs[W].LeftC := Docs[W].CX - C + 1;
  End;
  If Docs[W].TopL < 0 Then Docs[W].TopL := 0;
  If Docs[W].LeftC < 0 Then Docs[W].LeftC := 0;
End;

Procedure ClampCursor(W : LongInt);
Begin
  If Docs[W].CY >= Docs[W].NLines Then Docs[W].CY := Docs[W].NLines - 1;
  If Docs[W].CY < 0 Then Docs[W].CY := 0;
  If Docs[W].CX < 0 Then Docs[W].CX := 0;
  If Docs[W].CX > MAXLEN Then Docs[W].CX := MAXLEN;
End;

Procedure CurTo(W, X, Y : LongInt; Ext : Boolean);
Begin
  If Ext Then
  Begin
    If Not Docs[W].SelOn Then
    Begin
      Docs[W].SelOn := True;
      Docs[W].SAX := Docs[W].CX; Docs[W].SAY := Docs[W].CY;
    End;
  End
  Else Docs[W].SelOn := False;
  Docs[W].CX := X; Docs[W].CY := Y;
  ClampCursor(W);
  ShowCursor(W);
  Docs[W].UTypeLine := -1;
End;

Procedure ScrollBy(W, DL, DC : LongInt);
Var K : LongInt;
Begin
  If DL > 0 Then
    For K := 1 To DL Do
    Begin
      If NextVis(W, Docs[W].TopL) >= Docs[W].NLines Then Break;
      Docs[W].TopL := NextVis(W, Docs[W].TopL);
    End
  Else
    For K := 1 To -DL Do Docs[W].TopL := PrevVis(W, Docs[W].TopL);
  Docs[W].LeftC := Docs[W].LeftC + DC;
  If Docs[W].LeftC > MAXLEN Then Docs[W].LeftC := MAXLEN;
  If Docs[W].LeftC < 0 Then Docs[W].LeftC := 0;
End;

{ ==================================================================== }
{ Selection                                                             }
{ ==================================================================== }

Procedure SelRange(W : LongInt; Var L1, C1, L2, C2 : LongInt);
Begin
  If (Docs[W].SAY < Docs[W].CY) Or ((Docs[W].SAY = Docs[W].CY) And (Docs[W].SAX <= Docs[W].CX)) Then
  Begin
    L1 := Docs[W].SAY; C1 := Docs[W].SAX; L2 := Docs[W].CY; C2 := Docs[W].CX;
  End
  Else
  Begin
    L1 := Docs[W].CY; C1 := Docs[W].CX; L2 := Docs[W].SAY; C2 := Docs[W].SAX;
  End;
End;

Function HasSel(W : LongInt) : Boolean;
Begin
  HasSel := (W >= 0) And Docs[W].SelOn And ((Docs[W].SAX <> Docs[W].CX) Or (Docs[W].SAY <> Docs[W].CY));
End;

Function InSel(W, L, C : LongInt) : Boolean;
Var L1, C1, L2, C2 : LongInt;
Begin
  InSel := False;
  If Not HasSel(W) Then Exit;
  SelRange(W, L1, C1, L2, C2);
  If (L < L1) Or (L > L2) Then Exit;
  If (L = L1) And (C < C1) Then Exit;
  If (L = L2) And (C >= C2) Then Exit;
  InSel := True;
End;

{ nombre de caracteres et de lignes selectionnes }
Procedure SelCount(W : LongInt; Var NC, NL : LongInt);
Var L1, C1, L2, C2, K : LongInt;
Begin
  NC := 0; NL := 0;
  If Not HasSel(W) Then Exit;
  SelRange(W, L1, C1, L2, C2);
  NL := L2 - L1 + 1;
  If L1 = L2 Then NC := C2 - C1
  Else
  Begin
    NC := MaxI(0, LineLen(W, L1) - C1) + 1;
    For K := L1 + 1 To L2 - 1 Do NC := NC + LineLen(W, K) + 1;
    NC := NC + C2;
  End;
End;

{ ==================================================================== }
{ Accolade correspondante                                               }
{ ==================================================================== }

Var MatchW, MatchL1, MatchC1, MatchL2, MatchC2 : LongInt;

Function CodeCh(Const S : String; C : LongInt) : Boolean;
Begin
  CodeCh := (Col[C] <> C_STR) And (Col[C] <> C_CMT) And (Col[C] <> C_DIR);
End;

Procedure FindMatch(W : LongInt);
Var S, Op, Cl : String; L, C, D, Dir, N, K, Lim : LongInt; Ch, A, B : Char;
Begin
  MatchW := -1;
  If (W < 0) Or (Docs[W].Kind <> DK_TEXT) Then Exit;
  Op := '([{'; Cl := ')]}';
  S := GetLine(W, Docs[W].CY);
  ColorLine(W, Docs[W].CY);
  C := Docs[W].CX + 1;
  If (C > Length(S)) Or ((Pos(S[C], Op) = 0) And (Pos(S[C], Cl) = 0)) Then
  Begin
    Dec(C);
    If (C < 1) Or (C > Length(S)) Or ((Pos(S[C], Op) = 0) And (Pos(S[C], Cl) = 0)) Then Exit;
  End;
  If Not CodeCh(S, C) Then Exit;
  Ch := S[C];
  If Pos(Ch, Op) > 0 Then
  Begin
    A := Ch; B := Cl[Pos(Ch, Op)]; Dir := 1;
  End
  Else
  Begin
    A := Ch; B := Op[Pos(Ch, Cl)]; Dir := -1;
  End;
  MatchL1 := Docs[W].CY; MatchC1 := C - 1;
  L := Docs[W].CY; K := C; D := 0; N := 0; Lim := 3000;
  While (L >= 0) And (L < Docs[W].NLines) And (N < Lim) Do
  Begin
    If L <> Docs[W].CY Then
    Begin
      S := GetLine(W, L);
      ColorLine(W, L);
      If Dir > 0 Then K := 1 Else K := Length(S);
    End;
    While (K >= 1) And (K <= Length(S)) Do
    Begin
      If CodeCh(S, K) Then
      Begin
        If S[K] = A Then Inc(D)
        Else If S[K] = B Then
        Begin
          Dec(D);
          If D = 0 Then
          Begin
            MatchW := W; MatchL2 := L; MatchC2 := K - 1;
            Exit;
          End;
        End;
      End;
      K := K + Dir;
    End;
    L := L + Dir;
    Inc(N);
  End;
End;

{ ==================================================================== }
{ Fichiers : lecture et ecriture par blocs de 32 Ko                     }
{ ==================================================================== }
{ Le runtime d'OS2PC n'a pas de tampon pour les fichiers texte et un
  programme PM n'est pas preempte : lecture et ecriture par blocs. }

Var
  RdF, WrF : File;
  RdBuf, WrBuf : Array[0..32767] Of Byte;
  RdPos, RdLen, WrLen : LongInt;
  RdEnd, RdCont : Boolean;
  RdNCrLf, RdNLf, RdNCr : LongInt;     { fins de ligne vues }
  RdLastEol : Boolean;                 { la derniere ligne lue finissait par une fin de ligne }

Function ROpen(N : String) : Boolean;
Begin
  Assign(RdF, N);
  {$I-} Reset(RdF, 1); {$I+}
  ROpen := IOResult = 0;
  RdPos := 0; RdLen := 0; RdEnd := False; RdCont := False;
  RdNCrLf := 0; RdNLf := 0; RdNCr := 0;
  RdLastEol := False;
End;

Procedure RFill;
Var Got : LongInt;
Begin
  RdPos := 0; RdLen := 0;
  If RdEnd Then Exit;
  Got := 0;
  {$I-} BlockRead(RdF, RdBuf, SizeOf(RdBuf), Got); {$I+}
  If (IOResult <> 0) Or (Got <= 0) Then
  Begin
    RdEnd := True;
    Got := 0;
  End;
  RdLen := Got;
End;

{ morceau de ligne suivant (au plus Max octets) ; RdCont : la ligne
  continue dans le morceau suivant ; faux a la fin du fichier }
Function RLine(Var S : String; Max : LongInt) : Boolean;
Var C : LongInt; Any : Boolean;
Begin
  S := '';
  Any := False;
  RLine := False;
  RdCont := False;
  Repeat
    If RdPos >= RdLen Then
    Begin
      RFill;
      If RdLen = 0 Then
      Begin
        RdLastEol := False;
        RLine := Any;
        Exit;
      End;
    End;
    C := RdBuf[RdPos];
    If (C <> 10) And (C <> 13) And (Length(S) >= Max) Then
    Begin
      RdCont := True;
      RLine := True;
      Exit;
    End;
    Inc(RdPos);
    Any := True;
    If C = 10 Then
    Begin
      Inc(RdNLf);
      RdLastEol := True;
      Break;
    End;
    If C = 13 Then
    Begin
      If RdPos >= RdLen Then RFill;
      If (RdPos < RdLen) And (RdBuf[RdPos] = 10) Then
      Begin
        Inc(RdPos);
        Inc(RdNCrLf);
      End
      Else Inc(RdNCr);
      RdLastEol := True;
      Break;
    End;
    If C <> 26 Then S := S + Chr(C);
  Until False;
  RLine := True;
End;

Procedure RClose;
Begin
  Close(RdF);
  If IOResult <> 0 Then ;
End;

Function WOpen(N : String) : Boolean;
Begin
  Assign(WrF, N);
  {$I-} Rewrite(WrF, 1); {$I+}
  WOpen := IOResult = 0;
  WrLen := 0;
End;

Function WFlush : Boolean;
Var Put : LongInt;
Begin
  WFlush := True;
  If WrLen = 0 Then Exit;
  Put := 0;
  {$I-} BlockWrite(WrF, WrBuf, WrLen, Put); {$I+}
  If (IOResult <> 0) Or (Put <> WrLen) Then WFlush := False;
  WrLen := 0;
End;

Function WStr(Const S : String) : Boolean;
Var K : LongInt;
Begin
  WStr := True;
  If WrLen + Length(S) + 2 > SizeOf(WrBuf) Then WStr := WFlush;
  For K := 1 To Length(S) Do WrBuf[WrLen + K - 1] := Ord(S[K]);
  WrLen := WrLen + Length(S);
End;

Function WLine(Const S : String) : Boolean;
Begin
  WLine := WStr(S + #13#10);
End;

Function WClose : Boolean;
Var Ok : Boolean;
Begin
  Ok := WFlush;
  {$I-} Close(WrF); {$I+}
  WClose := Ok And (IOResult = 0);
End;

{ tabulations -> espaces (taquets toutes les T colonnes) }
Function ExpandTabs(S : String; T : LongInt) : String;
Var R : String; K : LongInt;
Begin
  If Pos(#9, S) = 0 Then
  Begin
    ExpandTabs := S;
    Exit;
  End;
  If T < 1 Then T := 4;
  R := '';
  For K := 1 To Length(S) Do
    If S[K] = #9 Then
    Begin
      Repeat
        R := R + ' ';
      Until (Length(R) Mod T = 0) Or (Length(R) >= 255);
    End
    Else If Length(R) < 255 Then R := R + S[K];
  ExpandTabs := R;
End;

{ retrait d'espaces -> tabulations (enregistrement d'un fichier a tabulations) }
Function IndentToTabs(S : String; T : LongInt) : String;
Var N, K : LongInt; R : String;
Begin
  N := IndentOf(S);
  If (N < T) Or (T < 1) Then
  Begin
    IndentToTabs := S;
    Exit;
  End;
  R := '';
  For K := 1 To N Div T Do R := R + #9;
  IndentToTabs := R + Spaces(N Mod T) + Copy(S, N + 1, 255);
End;

{ ==================================================================== }
{ Documents                                                             }
{ ==================================================================== }

Function FreeDoc : LongInt;
Var K : LongInt;
Begin
  FreeDoc := -1;
  For K := 0 To MAXDOC - 1 Do
    If Not Docs[K].Used Then
    Begin
      FreeDoc := K;
      Exit;
    End;
End;

Function NewDocOf(Kind, C : LongInt) : LongInt;
Var W : LongInt;
Begin
  NewDocOf := -1;
  W := FreeDoc;
  If W < 0 Then
  Begin
    ShowMsg(L2('Trop de documents ouverts (', 'Too many open documents (') + IStr(MAXDOC) + ').', PRODUCT, MB_OK Or MB_WARNING);
    Exit;
  End;
  FillChar(Docs[W], SizeOf(TDoc), 0);
  Docs[W].Kind := Kind;
  If Not DocInit(W, C) Then
  Begin
    ShowMsg(L2('M'#130'moire insuffisante.', 'Out of memory.'), PRODUCT, MB_OK Or MB_ERROR);
    Exit;
  End;
  Docs[W].Used := True;
  Docs[W].Enc := SetEnc;
  Docs[W].Eol := SetEol;
  Docs[W].TabSz := SetTabSize;
  Docs[W].UseTabs := Not SetInsertSpaces;
  Docs[W].Lang := LG_TEXT;
  Docs[W].UTypeLine := -1;
  Docs[W].DiffMem := 0;
  NewDocOf := W;
End;

Procedure FreeDocNow(W : LongInt);
Begin
  If (W < 0) Or Not Docs[W].Used Then Exit;
  DocFree(W);
  If Docs[W].DiffMem <> 0 Then Dummy := DosFreeMem(Docs[W].DiffMem);
  Docs[W].DiffMem := 0;
  If Docs[W].GitTmp And (Docs[W].FileName <> '') Then Dummy := DosDelete(Z(Docs[W].FileName));
  Docs[W].Used := False;
End;

Function FindDoc(N : String) : LongInt;
Var K : LongInt;
Begin
  FindDoc := -1;
  If N = '' Then Exit;
  For K := 0 To MAXDOC - 1 Do
    If Docs[K].Used And (Docs[K].Kind = DK_TEXT) And Not Docs[K].GitTmp And SameName(Docs[K].FileName, N) Then
    Begin
      FindDoc := K;
      Exit;
    End;
End;

{ titre de l'onglet }
Function DocName(W : LongInt) : String;
Begin
  If Docs[W].Caption <> '' Then DocName := Docs[W].Caption
  Else If Docs[W].FileName = '' Then DocName := L2('Sans titre-', 'Untitled-') + IStr(Docs[W].Untitled)
  Else DocName := NameOf(Docs[W].FileName);
End;

{ date et heure d'un fichier (0 : absent) }
Function FileTime(N : String) : LongInt;
Var F : File; T : LongInt;
Begin
  FileTime := 0;
  Assign(F, N);
  {$I-} Reset(F, 1); {$I+}
  If IOResult <> 0 Then Exit;
  GetFTime(F, T);
  Close(F);
  If IOResult <> 0 Then ;
  FileTime := T;
End;

{ charger N dans W : detection de l'encodage (BOM, UTF-8 valide, sinon
  page 850), des fins de ligne (CR LF / LF) et des tabulations }
Var LoadForce : LongInt;               { encodage impose (Rouvrir avec l'encodage), -1 : detecte }

Function LoadFile(W : LongInt; N : String) : Boolean;
Var S : String; First, Bom, Bad, Hi : Boolean; K, R : LongInt;
Begin
  LoadFile := False;
  If Not ROpen(N) Then Exit;
  UndoOff := True;
  First := True; Bom := False; Bad := False; Hi := False;
  Docs[W].HadLong := False;
  Docs[W].UseTabs := False;
  Docs[W].FinalNl := False;
  While RLine(S, MAXLEN) Do
  Begin
    If First Then
    Begin
      If Copy(S, 1, 3) = #$EF#$BB#$BF Then
      Begin
        Bom := True;
        Delete(S, 1, 3);
      End;
      First := False;
    End;
    If RdCont Then Docs[W].HadLong := True;
    If (S <> '') And (S[1] = #9) Then Docs[W].UseTabs := True;
    If Not Bad Then
    Begin
      R := LooksUtf8(S);
      If R < 0 Then Bad := True Else If R > 0 Then Hi := True;
    End;
    If Not DocIns(W, Docs[W].NLines, S) Then Break;
    Docs[W].FinalNl := RdLastEol;
  End;
  RClose;
  { derniere fin de ligne : une ligne vide a la fin, comme VS Code }
  If Docs[W].FinalNl Or (Docs[W].NLines = 0) Then
    If DocIns(W, Docs[W].NLines, '') Then ;
  { encodage }
  If Bom Then Docs[W].Enc := EN_UTF8BOM
  Else If Bad Then Docs[W].Enc := EN_CP850
  Else If Hi Then Docs[W].Enc := EN_UTF8
  Else Docs[W].Enc := SetEnc;
  If (SetEnc = EN_CP850) And Not Bom And Not Hi Then Docs[W].Enc := EN_CP850;
  If LoadForce >= 0 Then Docs[W].Enc := LoadForce;
  { fins de ligne : la plus frequente ; aucune : le parametre files.eol }
  If RdNLf > RdNCrLf Then Docs[W].Eol := EL_LF
  Else If RdNCrLf > 0 Then Docs[W].Eol := EL_CRLF
  Else Docs[W].Eol := SetEol;
  { conversion : UTF-8 -> 850, tabulations -> espaces }
  For K := 0 To Docs[W].NLines - 1 Do
  Begin
    S := GetLine(W, K);
    If (Docs[W].Enc <> EN_CP850) And (LooksUtf8(S) > 0) Then S := Utf8To850(S);
    If Pos(#9, S) > 0 Then S := ExpandTabs(S, Docs[W].TabSz);
    If Length(S) > MAXLEN Then
    Begin
      S := Copy(S, 1, MAXLEN);
      Docs[W].HadLong := True;
    End;
    PutLine(W, K, S);
  End;
  Docs[W].StValid := 0;
  UndoOff := False;
  Docs[W].Modified := False;
  If Docs[W].HadLong Then Docs[W].ReadOnly := True;
  Docs[W].MTime := FileTime(N);
  LoadFile := True;
End;

{ ecrire le document W dans N (encodage et fins de ligne du document) }
Function SaveFile(W : LongInt; N : String) : Boolean;
Var K, Last : LongInt; Ok : Boolean; S, E : String;
Begin
  SaveFile := False;
  If Not WOpen(N) Then
  Begin
    ShowMsg(L2('Impossible de cr'#130'er le fichier ', 'Cannot create file ') + N + '.', PRODUCT, MB_OK Or MB_ERROR);
    Exit;
  End;
  If Docs[W].Eol = EL_LF Then E := #10 Else E := #13#10;
  Ok := True;
  If Docs[W].Enc = EN_UTF8BOM Then Ok := WStr(#$EF#$BB#$BF);
  Last := Docs[W].NLines - 1;
  { files.insertFinalNewline : une ligne vide a la fin }
  If SetFinalNl And (Last >= 0) And (LineLen(W, Last) > 0) Then
    If DocIns(W, Docs[W].NLines, '') Then Last := Docs[W].NLines - 1;
  For K := 0 To Last Do
  Begin
    S := GetLine(W, K);
    If SetTrimWs Then S := TrimR(S);
    If Docs[W].UseTabs Then S := IndentToTabs(S, Docs[W].TabSz);
    If Docs[W].Enc <> EN_CP850 Then S := Cp850ToUtf8(S);
    If Not WStr(S) Then Ok := False;
    If K < Last Then If Not WStr(E) Then Ok := False;
  End;
  If Not WClose Then Ok := False;
  If Not Ok Then
  Begin
    ShowMsg(L2('Erreur d'''#130'criture du fichier ', 'Error writing file ') + N + L2(' (disque plein ?).', ' (disk full?).'), PRODUCT, MB_OK Or MB_ERROR);
    Exit;
  End;
  Docs[W].Modified := False;
  Docs[W].MTime := FileTime(N);
  UndoMarkSaved(W);
  SaveFile := True;
End;

{ ==================================================================== }
{ Fichiers et dossiers recents                                          }
{ ==================================================================== }

Type
  TRecArr = Array[1..MAXREC] Of String;
  PRecArr = ^TRecArr;

Procedure AddRecentIn(L : PRecArr; N : String);
Var K, J : LongInt;
Begin
  If N = '' Then Exit;
  J := MAXREC;
  For K := 1 To MAXREC Do
    If SameName(L^[K], N) Then
    Begin
      J := K;
      Break;
    End;
  For K := J DownTo 2 Do L^[K] := L^[K - 1];
  L^[1] := N;
End;

Procedure AddRecent(N : String);
Begin
  AddRecentIn(PRecArr(@RecFiles), N);
End;

Procedure AddRecentDir(N : String);
Begin
  AddRecentIn(PRecArr(@RecDirs), N);
End;

{ ==================================================================== }
{ Onglets et groupes                                                    }
{ ==================================================================== }

Var
  ClosedN : Array[0..9] Of String;     { onglets fermes (Ctrl+Maj+T) }
  NClosed : LongInt;
  NavF : Array[0..31] Of String[120];  { historique (Alt+Gauche / Alt+Droite) }
  NavL : Array[0..31] Of LongInt;
  NNav, NavPos : LongInt;

Function TabOf(G, W : LongInt) : LongInt;
Var K : LongInt;
Begin
  TabOf := -1;
  For K := 0 To GrpN[G] - 1 Do
    If GrpTabs[G, K] = W Then
    Begin
      TabOf := K;
      Exit;
    End;
End;

{ le document W est-il encore montre dans un onglet ? }
Function DocShown(W : LongInt) : Boolean;
Var G : LongInt;
Begin
  DocShown := False;
  For G := 0 To NGroups - 1 Do
    If TabOf(G, W) >= 0 Then DocShown := True;
End;

Procedure ActivateTab(G, T : LongInt);
Begin
  If (G < 0) Or (G >= NGroups) Or (T < 0) Or (T >= GrpN[G]) Then Exit;
  SaveLive;
  CurGrp := G;
  GrpAct[G] := T;
  LiveG := -1;
  UseView(G);
  If T < GrpScroll[G] Then GrpScroll[G] := T;
  StatusMsg := '';
  UpdateTitle;
  ExplSync;
End;

{ montrer W dans le groupe G (onglet existant ou nouveau ; Preview :
  onglet d'apercu qui remplace l'apercu precedent) }
Procedure ShowDoc(G, W : LongInt; Preview : Boolean);
Var T, K : LongInt;
Begin
  If G >= NGroups Then G := NGroups - 1;
  If G < 0 Then G := 0;
  T := TabOf(G, W);
  If T >= 0 Then
  Begin
    If Not Preview Then GrpPrev[G, T] := False;
    ActivateTab(G, T);
    Exit;
  End;
  SaveLive;
  { remplacer l'onglet d'apercu non modifie }
  If Preview Then
    For K := 0 To GrpN[G] - 1 Do
      If GrpPrev[G, K] And Not Docs[GrpTabs[G, K]].Modified Then
      Begin
        T := GrpTabs[G, K];
        GrpTabs[G, K] := W;
        FillChar(GrpView[G, K], SizeOf(TView), 0);
        LiveG := -1;
        If Not DocShown(T) Then FreeDocNow(T);
        ActivateTab(G, K);
        Exit;
      End;
  If GrpN[G] >= MAXTAB Then
  Begin
    ShowMsg(L2('Trop d''onglets dans ce groupe.', 'Too many tabs in this group.'), PRODUCT, MB_OK Or MB_WARNING);
    Exit;
  End;
  { a droite de l'onglet actif }
  T := GrpAct[G] + 1;
  If (T < 0) Or (T > GrpN[G]) Then T := GrpN[G];
  For K := GrpN[G] DownTo T + 1 Do
  Begin
    GrpTabs[G, K] := GrpTabs[G, K - 1];
    GrpView[G, K] := GrpView[G, K - 1];
    GrpPrev[G, K] := GrpPrev[G, K - 1];
  End;
  GrpTabs[G, T] := W;
  FillChar(GrpView[G, T], SizeOf(TView), 0);
  GrpPrev[G, T] := Preview;
  Inc(GrpN[G]);
  LiveG := -1;
  ActivateTab(G, T);
End;

Procedure NavPush(N : String; L : LongInt);
Var K : LongInt;
Begin
  If N = '' Then Exit;
  If (NavPos > 0) And SameName(NavF[NavPos - 1], N) And (NavL[NavPos - 1] = L) Then Exit;
  If NavPos >= 32 Then
  Begin
    For K := 0 To 30 Do
    Begin
      NavF[K] := NavF[K + 1];
      NavL[K] := NavL[K + 1];
    End;
    NavPos := 31;
  End;
  NavF[NavPos] := N;
  NavL[NavPos] := L;
  Inc(NavPos);
  NNav := NavPos;
End;

Function NewUntitled(G : LongInt) : LongInt;
Var W : LongInt;
Begin
  NewUntitled := -1;
  W := NewDocOf(DK_TEXT, 256);
  If W < 0 Then Exit;
  Inc(UntitledSeq);
  Docs[W].Untitled := UntitledSeq;
  If DocIns(W, 0, '') Then ;
  Docs[W].Modified := False;
  UndoMarkSaved(W);
  ShowDoc(G, W, False);
  NewUntitled := W;
End;

{ ouvrir le fichier N (deja ouvert : le montrer) ; Preview : onglet
  d'apercu ; rend le document ou -1 }
Function OpenFileIn(G : LongInt; N : String; Preview, Quiet : Boolean) : LongInt;
Var W, C, Sz : LongInt;
Begin
  OpenFileIn := -1;
  N := Trim(N);
  If N = '' Then Exit;
  N := FullPath(N);
  W := FindDoc(N);
  If W >= 0 Then
  Begin
    ShowDoc(G, W, Preview);
    OpenFileIn := W;
    Exit;
  End;
  If Not FileExists(N) Then
  Begin
    If Not Quiet Then ShowMsg(L2('Fichier introuvable : ', 'File not found: ') + N, PRODUCT, MB_OK Or MB_ERROR);
    Exit;
  End;
  Sz := FileSizeOf(N);
  C := MaxI(512, Sz Div 20 + 256);
  W := NewDocOf(DK_TEXT, C);
  If W < 0 Then Exit;
  If Not LoadFile(W, N) Then
  Begin
    FreeDocNow(W);
    If Not Quiet Then ShowMsg(L2('Lecture impossible : ', 'Cannot read: ') + N, PRODUCT, MB_OK Or MB_ERROR);
    Exit;
  End;
  Docs[W].FileName := N;
  Docs[W].Lang := LangOfName(N);
  Docs[W].StValid := 0;
  UndoMarkSaved(W);
  ShowDoc(G, W, Preview);
  If Docs[W].HadLong Then
    StatusMsg := L2('Lignes de plus de 250 caract'#138'res : fichier ouvert en lecture seule', 'Lines longer than 250 characters: file opened read-only')
  Else StatusMsg := '';
  If Not TestMode Then AddRecent(N);
  OpenFileIn := W;
End;

Function OpenFile(N : String) : LongInt;
Begin
  OpenFile := OpenFileIn(CurGrp, N, False, False);
End;


{ ==================================================================== }
{ Edition                                                               }
{ ==================================================================== }

Function BraceLang(L : LongInt) : Boolean;
Begin
  BraceLang := L In [LG_C, LG_CPP, LG_CS, LG_JS, LG_TS, LG_JSON, LG_JSONC, LG_CSS, LG_JAVA, LG_PERL, LG_PHP, LG_RUST];
End;

Function CanEdit(W : LongInt) : Boolean;
Begin
  CanEdit := (W >= 0) And (Docs[W].Kind = DK_TEXT) And Not Docs[W].ReadOnly;
  If (W >= 0) And Docs[W].ReadOnly Then
  Begin
    StatusMsg := L2('Impossible de modifier un '#130'diteur en lecture seule', 'Cannot edit in read-only editor');
    RedrawStatus;
  End;
End;

Function PadTo(S : String; X : LongInt) : String;
Begin
  While Length(S) < X Do S := S + ' ';
  PadTo := S;
End;

Function TabSz(W : LongInt) : LongInt;
Begin
  If Docs[W].TabSz < 1 Then TabSz := 4 Else TabSz := Docs[W].TabSz;
End;

Function DeleteSel(W : LongInt) : Boolean;
Var L1, C1, L2, C2, K : LongInt; S, T : String;
Begin
  DeleteSel := False;
  If Not HasSel(W) Then
  Begin
    Docs[W].SelOn := False;
    Exit;
  End;
  SelRange(W, L1, C1, L2, C2);
  S := PadTo(GetLine(W, L1), C1);
  T := GetLine(W, L2);
  S := Copy(S, 1, C1) + Copy(T, C2 + 1, 255);
  For K := L2 DownTo L1 + 1 Do DocDel(W, K);
  SetLine(W, L1, Copy(S, 1, MAXLEN));
  Docs[W].CX := C1; Docs[W].CY := L1;
  Docs[W].SelOn := False;
  ShowCursor(W);
  DeleteSel := True;
End;

{ retrait de la ligne de l'accolade ouvrante qui correspond a une
  fermante tapee en debut de ligne L (-1 : introuvable) }
Function OpenBraceIndent(W, L : LongInt; Op, Cl : Char) : LongInt;
Var D, K, J, N : LongInt; S : String;
Begin
  OpenBraceIndent := -1;
  D := 1;
  K := L - 1;
  N := 0;
  While (K >= 0) And (N < 2000) Do
  Begin
    S := GetLine(W, K);
    ColorLine(W, K);
    For J := Length(S) DownTo 1 Do
      If (Col[J] <> C_STR) And (Col[J] <> C_CMT) Then
      Begin
        If S[J] = Cl Then Inc(D)
        Else If S[J] = Op Then
        Begin
          Dec(D);
          If D = 0 Then
          Begin
            OpenBraceIndent := IndentOf(S);
            Exit;
          End;
        End;
      End;
    Dec(K);
    Inc(N);
  End;
End;

Procedure TypeChar(W : LongInt; C : Char);
Var S : String; I, X : LongInt; Nx : Char; Pair : Char; Lang : LongInt;
Begin
  Lang := Docs[W].Lang;
  { fermante tapee devant la meme fermante (inseree automatiquement) : la sauter }
  If Not HasSel(W) Then
  Begin
    S := GetLine(W, Docs[W].CY);
    X := Docs[W].CX;
    If (X < Length(S)) And (S[X + 1] = C) And (C In [')', ']', '}', '"']) And BraceLang(Lang) And InsMode Then
    Begin
      Inc(Docs[W].CX);
      ShowCursor(W);
      Exit;
    End;
  End;
  If DeleteSel(W) Then ;
  If Docs[W].CX >= MAXLEN Then Exit;
  S := PadTo(GetLine(W, Docs[W].CY), Docs[W].CX);
  { fermante en debut de ligne : alignee sur la ligne de l'ouvrante }
  If (C In ['}', ']']) And BraceLang(Lang) And (Trim(Copy(S, 1, Docs[W].CX)) = '') Then
  Begin
    If C = '}' Then I := OpenBraceIndent(W, Docs[W].CY, '{', '}') Else I := OpenBraceIndent(W, Docs[W].CY, '[', ']');
    If (I >= 0) And (I <> Docs[W].CX) Then
    Begin
      S := Spaces(I) + Copy(S, Docs[W].CX + 1, 255);
      Docs[W].CX := I;
    End;
  End;
  { paires automatiques (editor.autoClosingBrackets) }
  Pair := #0;
  If Docs[W].CX < Length(S) Then Nx := S[Docs[W].CX + 1] Else Nx := ' ';
  If BraceLang(Lang) Or (Lang In [LG_PY, LG_PASCAL]) Then
    If (Nx = ' ') Or (Nx In [')', ']', '}', ';', ',']) Then
      Case C Of
        '(' : Pair := ')';
        '[' : Pair := ']';
        '{' : If BraceLang(Lang) Then Pair := '}';
        '"' : If BraceLang(Lang) Or (Lang = LG_PY) Then
                If (Docs[W].CX = 0) Or Not IsIdCh(S[Docs[W].CX]) Then Pair := '"';
      End;
  If InsMode Or (Docs[W].CX >= Length(S)) Then
  Begin
    If Length(TrimR(S)) >= MAXLEN - 1 Then Exit;
    Insert(C, S, Docs[W].CX + 1);
    If Pair <> #0 Then Insert(Pair, S, Docs[W].CX + 2);
  End
  Else S[Docs[W].CX + 1] := C;
  SetLine(W, Docs[W].CY, S);
  Inc(Docs[W].CX);
  ShowCursor(W);
End;

{ la ligne ouvre-t-elle un bloc (retrait de plus a la ligne suivante) ? }
Function OpensBlock(Lang : LongInt; S : String) : Boolean;
Var T, U : String; K : LongInt;
Begin
  OpensBlock := False;
  T := TrimR(S);
  If T = '' Then Exit;
  { sans commentaire de fin de ligne }
  K := Pos('//', T);
  If (K > 0) And (Lang <> LG_PY) Then T := TrimR(Copy(T, 1, K - 1));
  If T = '' Then Exit;
  If BraceLang(Lang) Or (Lang In [LG_PY, LG_PASCAL, LG_JSON]) Then
    If T[Length(T)] In ['{', '[', '('] Then
    Begin
      OpensBlock := True;
      Exit;
    End;
  If (Lang = LG_PY) And (T[Length(T)] = ':') Then OpensBlock := True;
  U := ' ' + LowStr(T);
  K := Length(U);
  While (K > 0) And IsIdCh(U[K]) Do Dec(K);
  U := Copy(U, K + 1, 255);
  Case Lang Of
    LG_PASCAL : If (U = 'begin') Or (U = 'repeat') Or (U = 'record') Or (U = 'of') Or (U = 'try') Or (U = 'except') Or
                   (U = 'finally') Or (U = 'var') Or (U = 'const') Or (U = 'type') Or (U = 'then') Or (U = 'do') Or
                   (U = 'else') Or (U = 'class') Or (U = 'private') Or (U = 'public') Then OpensBlock := True;
    LG_ADA : If (U = 'is') Or (U = 'begin') Or (U = 'then') Or (U = 'loop') Or (U = 'else') Or (U = 'declare') Or
                (U = 'record') Then OpensBlock := True;
    LG_M2, LG_OBERON : If (U = 'begin') Or (U = 'then') Or (U = 'do') Or (U = 'else') Or (U = 'loop') Or (U = 'repeat') Or
                          (U = 'var') Or (U = 'const') Or (U = 'type') Or (U = 'record') Or (U = 'of') Then OpensBlock := True;
    LG_BASIC : If (U = 'then') Or (U = 'else') Or (U = 'do') Then OpensBlock := True;
    LG_RUBY :
      Begin
        If (U = 'do') Or (U = 'begin') Or (U = 'else') Or (U = 'then') Or (U = 'ensure') Or (U = 'rescue') Then
          OpensBlock := True;
        T := Trim(T);
        U := LowStr(Copy(T, 1, Pos(' ', T + ' ') - 1));
        If ((U = 'def') Or (U = 'class') Or (U = 'module') Or (U = 'if') Or (U = 'unless') Or (U = 'while') Or
            (U = 'until') Or (U = 'case') Or (U = 'elsif') Or (U = 'when')) And (Copy(T, Length(T) - 2, 3) <> 'end') Then
          OpensBlock := True;
      End;
  End;
End;

Procedure NewLine(W : LongInt);
Var S, Before, After : String; K, T : LongInt;
Begin
  If DeleteSel(W) Then ;
  T := TabSz(W);
  S := GetLine(W, Docs[W].CY);
  Before := TrimR(Copy(S, 1, Docs[W].CX));
  After := Trim(Copy(S, Docs[W].CX + 1, 255));
  K := IndentOf(S);
  If K > Docs[W].CX Then K := Docs[W].CX;
  If OpensBlock(Docs[W].Lang, Before) Then
  Begin
    If (After <> '') And (After[1] In ['}', ']', ')']) And (Before <> '') And (Before[Length(Before)] In ['{', '[', '(']) Then
    Begin
      If Not DocIns(W, Docs[W].CY + 1, Spaces(K) + After) Then Exit;
      If Not DocIns(W, Docs[W].CY + 1, Spaces(K + T)) Then Exit;
      SetLine(W, Docs[W].CY, Before);
      Inc(Docs[W].CY);
      Docs[W].CX := K + T;
      ShowCursor(W);
      Exit;
    End;
    K := K + T;
  End;
  If Not DocIns(W, Docs[W].CY + 1, Spaces(K) + After) Then Exit;
  SetLine(W, Docs[W].CY, Before);
  Inc(Docs[W].CY);
  Docs[W].CX := K;
  ShowCursor(W);
End;

Procedure BackSpace(W : LongInt);
Var S, P : String; N, T : LongInt;
Begin
  If DeleteSel(W) Then Exit;
  T := TabSz(W);
  If Docs[W].CX > 0 Then
  Begin
    S := GetLine(W, Docs[W].CY);
    If (Docs[W].CX <= Length(S)) And (Trim(Copy(S, 1, Docs[W].CX)) = '') And (Docs[W].CX >= T) Then
    Begin
      N := ((Docs[W].CX - 1) Mod T) + 1;
      Delete(S, Docs[W].CX - N + 1, N);
      SetLine(W, Docs[W].CY, S);
      Docs[W].CX := Docs[W].CX - N;
    End
    Else
    Begin
      { paire vide (parentheses, crochets, accolades, guillemets) : les deux }
      If (Docs[W].CX < Length(S)) And (Pos(Copy(S, Docs[W].CX, 2), '()[]{}""') > 0) And
         (Odd(Pos(Copy(S, Docs[W].CX, 2), '()[]{}""'))) Then Delete(S, Docs[W].CX + 1, 1);
      If Docs[W].CX <= Length(S) Then Delete(S, Docs[W].CX, 1);
      SetLine(W, Docs[W].CY, S);
      Dec(Docs[W].CX);
    End;
  End
  Else If Docs[W].CY > 0 Then
  Begin
    P := GetLine(W, Docs[W].CY - 1);
    S := GetLine(W, Docs[W].CY);
    If Length(P) + Length(S) > MAXLEN Then Exit;
    SetLine(W, Docs[W].CY - 1, P + S);
    DocDel(W, Docs[W].CY);
    Dec(Docs[W].CY);
    Docs[W].CX := Length(P);
  End;
  ShowCursor(W);
End;

Procedure DeleteChar(W : LongInt);
Var S, N : String;
Begin
  If DeleteSel(W) Then Exit;
  S := GetLine(W, Docs[W].CY);
  If Docs[W].CX < Length(S) Then
  Begin
    Delete(S, Docs[W].CX + 1, 1);
    SetLine(W, Docs[W].CY, S);
  End
  Else If Docs[W].CY < Docs[W].NLines - 1 Then
  Begin
    N := GetLine(W, Docs[W].CY + 1);
    S := PadTo(S, Docs[W].CX);
    If Length(S) + Length(N) > MAXLEN Then Exit;
    SetLine(W, Docs[W].CY, S + N);
    DocDel(W, Docs[W].CY + 1);
  End;
End;

Procedure TabKey(W : LongInt);
Var N : LongInt;
Begin
  N := TabSz(W) - (Docs[W].CX Mod TabSz(W));
  If DeleteSel(W) Then ;
  While N > 0 Do
  Begin
    TypeChar(W, ' ');
    Dec(N);
  End;
End;

Procedure SelLines(W : LongInt; Var L1, L2 : LongInt);
Var C1, C2 : LongInt;
Begin
  If HasSel(W) Then
  Begin
    SelRange(W, L1, C1, L2, C2);
    If (L2 > L1) And (C2 = 0) Then Dec(L2);
  End
  Else
  Begin
    L1 := Docs[W].CY; L2 := L1;
  End;
End;

Procedure SelectLines(W, L1, L2 : LongInt);
Begin
  Docs[W].SelOn := True;
  Docs[W].SAY := L1; Docs[W].SAX := 0;
  If L2 + 1 < Docs[W].NLines Then
  Begin
    Docs[W].CY := L2 + 1; Docs[W].CX := 0;
  End
  Else
  Begin
    Docs[W].CY := L2; Docs[W].CX := LineLen(W, L2);
  End;
  ShowCursor(W);
End;

Procedure IndentBlock(W, D : LongInt);
Var L1, L2, K, N, T : LongInt; S : String;
Begin
  T := TabSz(W);
  SelLines(W, L1, L2);
  For K := L1 To L2 Do
  Begin
    S := GetLine(W, K);
    If D > 0 Then
    Begin
      If (S <> '') And (Length(S) + T <= MAXLEN) Then SetLine(W, K, Spaces(T) + S);
    End
    Else
    Begin
      N := MinI(T, IndentOf(S));
      If N > 0 Then SetLine(W, K, Copy(S, N + 1, 255));
    End;
  End;
  If HasSel(W) Or (L2 > L1) Then SelectLines(W, L1, L2)
  Else If D > 0 Then Docs[W].CX := Docs[W].CX + T
  Else Docs[W].CX := MaxI(0, Docs[W].CX - T);
  ClampCursor(W);
End;

{ Ctrl+/ : commenter ou decommenter les lignes (commentaire de ligne du
  langage ; sinon commentaire de bloc sur chaque ligne) }
Procedure ToggleComment(W : LongInt);
Var L1, L2, K, M, P : LongInt; S, T, Cm, Co, Cc : String; AllC : Boolean;
Begin
  SelLines(W, L1, L2);
  Cm := LangCmt[Docs[W].Lang];
  Co := LangBlkO[Docs[W].Lang]; Cc := LangBlkC[Docs[W].Lang];
  If (Cm = '') And (Co = '') Then
  Begin
    If Docs[W].Lang = LG_REXX Then Begin Co := '/*'; Cc := '*/'; End
    Else Cm := '#';
  End;
  M := MAXLEN;
  AllC := True;
  For K := L1 To L2 Do
  Begin
    S := GetLine(W, K);
    If Trim(S) <> '' Then
    Begin
      M := MinI(M, IndentOf(S));
      T := Trim(S);
      If Cm <> '' Then
      Begin
        If UpStr(Copy(T, 1, Length(TrimR(Cm)))) <> UpStr(TrimR(Cm)) Then AllC := False;
      End
      Else If (Copy(T, 1, Length(Co)) <> Co) Or (Copy(T, Length(T) - Length(Cc) + 1, 255) <> Cc) Then AllC := False;
    End;
  End;
  If M = MAXLEN Then
  Begin
    M := 0;
    AllC := False;
  End;
  For K := L1 To L2 Do
  Begin
    S := GetLine(W, K);
    If Not AllC Then
    Begin
      If (Trim(S) <> '') Or (L1 = L2) Then
      Begin
        If Cm <> '' Then T := Copy(PadTo(S, M), 1, M) + TrimR(Cm) + ' ' + Copy(S, M + 1, 255)
        Else T := Copy(PadTo(S, M), 1, M) + Co + ' ' + Copy(S, M + 1, 255) + ' ' + Cc;
        If Length(T) <= MAXLEN Then SetLine(W, K, T);
      End;
    End
    Else
    Begin
      P := IndentOf(S);
      T := Copy(S, P + 1, 255);
      If Cm <> '' Then
      Begin
        Delete(T, 1, Length(TrimR(Cm)));
        If (T <> '') And (T[1] = ' ') Then Delete(T, 1, 1);
      End
      Else
      Begin
        Delete(T, 1, Length(Co));
        If (T <> '') And (T[1] = ' ') Then Delete(T, 1, 1);
        T := TrimR(T);
        T := TrimR(Copy(T, 1, Length(T) - Length(Cc)));
      End;
      If Trim(S) <> '' Then SetLine(W, K, Spaces(P) + T);
    End;
  End;
  If HasSel(W) Or (L2 > L1) Then SelectLines(W, L1, L2);
  ClampCursor(W);
End;

{ Maj+Alt+A : commentaire de bloc autour de la selection }
Procedure BlockComment(W : LongInt);
Var L1, C1, L2, C2 : LongInt; S, Co, Cc : String;
Begin
  Co := LangBlkO[Docs[W].Lang]; Cc := LangBlkC[Docs[W].Lang];
  If Co = '' Then
  Begin
    ToggleComment(W);
    Exit;
  End;
  If Not HasSel(W) Then
  Begin
    S := GetLine(W, Docs[W].CY);
    Docs[W].SelOn := True;
    Docs[W].SAY := Docs[W].CY; Docs[W].SAX := IndentOf(S);
    Docs[W].CX := Length(S);
  End;
  SelRange(W, L1, C1, L2, C2);
  S := PadTo(GetLine(W, L2), C2);
  If (Copy(S, C2 - Length(Cc) + 1, Length(Cc)) = Cc) And (Copy(GetLine(W, L1), C1 + 1, Length(Co)) = Co) Then
  Begin
    Delete(S, C2 - Length(Cc) + 1, Length(Cc));
    SetLine(W, L2, S);
    S := GetLine(W, L1);
    Delete(S, C1 + 1, Length(Co));
    SetLine(W, L1, S);
    Docs[W].SelOn := False;
    Exit;
  End;
  If Length(S) + Length(Cc) > MAXLEN Then Exit;
  Insert(Cc, S, C2 + 1);
  SetLine(W, L2, S);
  S := GetLine(W, L1);
  If Length(S) + Length(Co) > MAXLEN Then Exit;
  Insert(Co, S, C1 + 1);
  SetLine(W, L1, S);
  Docs[W].SelOn := False;
  Docs[W].CY := L2;
  Docs[W].CX := C2 + Length(Cc);
  If L1 = L2 Then Docs[W].CX := Docs[W].CX + Length(Co);
  ShowCursor(W);
End;

{ Alt+Haut / Alt+Bas : deplacer les lignes ; Maj+Alt : les copier }
Procedure MoveLines(W, D : LongInt; Copying : Boolean);
Var L1, L2, K : LongInt; S : String; HadSel : Boolean;
Begin
  SelLines(W, L1, L2);
  HadSel := HasSel(W);
  If Copying Then
  Begin
    For K := 0 To L2 - L1 Do
      If Not DocIns(W, L2 + 1 + K, GetLine(W, L1 + K)) Then Exit;
    If D > 0 Then
    Begin
      Docs[W].CY := Docs[W].CY + (L2 - L1 + 1);
      Docs[W].SAY := Docs[W].SAY + (L2 - L1 + 1);
    End;
    ShowCursor(W);
    Exit;
  End;
  If (D < 0) And (L1 = 0) Then Exit;
  If (D > 0) And (L2 >= Docs[W].NLines - 1) Then Exit;
  If D < 0 Then
  Begin
    S := GetLine(W, L1 - 1);
    DocDel(W, L1 - 1);
    If Not DocIns(W, L2, S) Then Exit;
  End
  Else
  Begin
    S := GetLine(W, L2 + 1);
    DocDel(W, L2 + 1);
    If Not DocIns(W, L1, S) Then Exit;
  End;
  Docs[W].CY := Docs[W].CY + D;
  If HadSel Then Docs[W].SAY := Docs[W].SAY + D;
  ClampCursor(W);
  ShowCursor(W);
End;

{ Ctrl+Maj+K : supprimer les lignes }
Procedure DeleteLines(W : LongInt);
Var L1, L2, K : LongInt;
Begin
  SelLines(W, L1, L2);
  Docs[W].SelOn := False;
  For K := L2 DownTo L1 Do
    If Docs[W].NLines <= 1 Then SetLine(W, 0, '') Else DocDel(W, K);
  Docs[W].CY := L1;
  ClampCursor(W);
  Docs[W].CX := MinI(Docs[W].CX, LineLen(W, Docs[W].CY));
  ShowCursor(W);
End;

{ Ctrl+Entree / Ctrl+Maj+Entree : ligne vide dessous / dessus }
Procedure InsertLineNear(W : LongInt; Above : Boolean);
Var S : String; K : LongInt;
Begin
  Docs[W].SelOn := False;
  S := GetLine(W, Docs[W].CY);
  K := IndentOf(S);
  If Above Then
  Begin
    If Not DocIns(W, Docs[W].CY, Spaces(K)) Then Exit;
  End
  Else
  Begin
    If OpensBlock(Docs[W].Lang, S) Then K := K + TabSz(W);
    If Not DocIns(W, Docs[W].CY + 1, Spaces(K)) Then Exit;
    Inc(Docs[W].CY);
  End;
  Docs[W].CX := K;
  ShowCursor(W);
End;

Function OkCh(C : Char; Path : Boolean) : Boolean;
Begin
  OkCh := IsIdCh(C) Or (Path And ((C = '.') Or (C = '\') Or (C = ':') Or (C = '-') Or (C = '/')));
End;

Function WordAt(W : LongInt; Path : Boolean) : String;
Var S : String; A, B : LongInt;
Begin
  S := GetLine(W, Docs[W].CY);
  A := Docs[W].CX + 1;
  If (A > Length(S)) Or Not OkCh(S[A], Path) Then
    If (A > 1) And (A - 1 <= Length(S)) And OkCh(S[A - 1], Path) Then Dec(A);
  If (A > Length(S)) Or Not OkCh(S[A], Path) Then
  Begin
    WordAt := '';
    Exit;
  End;
  B := A;
  While (A > 1) And OkCh(S[A - 1], Path) Do Dec(A);
  While (B < Length(S)) And OkCh(S[B + 1], Path) Do Inc(B);
  WordAt := Copy(S, A, B - A + 1);
End;

Procedure SelectWord(W : LongInt);
Var S : String; A, B : LongInt;
Begin
  S := GetLine(W, Docs[W].CY);
  A := Docs[W].CX + 1;
  If (A > Length(S)) Or Not IsIdCh(S[A]) Then
    If (A > 1) And (A - 1 <= Length(S)) And IsIdCh(S[A - 1]) Then Dec(A);
  If (A > Length(S)) Or Not IsIdCh(S[A]) Then Exit;
  B := A;
  While (A > 1) And IsIdCh(S[A - 1]) Do Dec(A);
  While (B < Length(S)) And IsIdCh(S[B + 1]) Do Inc(B);
  Docs[W].SelOn := True;
  Docs[W].SAX := A - 1; Docs[W].SAY := Docs[W].CY;
  Docs[W].CX := B;
End;

Procedure SelectAll(W : LongInt);
Begin
  Docs[W].SelOn := True;
  Docs[W].SAX := 0; Docs[W].SAY := 0;
  Docs[W].CY := Docs[W].NLines - 1;
  Docs[W].CX := LineLen(W, Docs[W].CY);
  ShowCursor(W);
End;

Procedure WordRight(W : LongInt; Ext : Boolean);
Var S : String; X, Y : LongInt;
Begin
  X := Docs[W].CX; Y := Docs[W].CY;
  S := GetLine(W, Y);
  If X >= Length(S) Then
  Begin
    If Y < Docs[W].NLines - 1 Then
    Begin
      Y := NextVis(W, Y);
      If Y >= Docs[W].NLines Then Y := Docs[W].NLines - 1;
      S := GetLine(W, Y);
      X := IndentOf(S);
    End;
  End
  Else
  Begin
    While (X < Length(S)) And IsIdCh(S[X + 1]) Do Inc(X);
    While (X < Length(S)) And Not IsIdCh(S[X + 1]) Do Inc(X);
  End;
  CurTo(W, X, Y, Ext);
End;

Procedure WordLeft(W : LongInt; Ext : Boolean);
Var S : String; X, Y : LongInt;
Begin
  X := Docs[W].CX; Y := Docs[W].CY;
  S := GetLine(W, Y);
  If X > Length(S) Then X := Length(S);
  If X = 0 Then
  Begin
    If Y > 0 Then
    Begin
      Y := PrevVis(W, Y);
      X := LineLen(W, Y);
    End;
  End
  Else
  Begin
    While (X > 0) And Not IsIdCh(S[X]) Do Dec(X);
    While (X > 0) And IsIdCh(S[X]) Do Dec(X);
  End;
  CurTo(W, X, Y, Ext);
End;

{ Ctrl+Retour arriere / Ctrl+Suppr : mot entier }
Procedure DeleteWord(W : LongInt; Right : Boolean);
Begin
  If HasSel(W) Then
  Begin
    If DeleteSel(W) Then ;
    Exit;
  End;
  Docs[W].SelOn := True;
  Docs[W].SAX := Docs[W].CX; Docs[W].SAY := Docs[W].CY;
  If Right Then WordRight(W, True) Else WordLeft(W, True);
  If DeleteSel(W) Then ;
End;

{ Ctrl+Maj+\ : aller a l'accolade correspondante }
Procedure GoMatch(W : LongInt);
Begin
  FindMatch(W);
  If MatchW <> W Then
  Begin
    StatusMsg := L2('Pas de crochet correspondant au curseur', 'No matching bracket at cursor');
    Exit;
  End;
  CurTo(W, MatchC2, MatchL2, False);
End;

{ ==================================================================== }
{ Presse-papiers (CF_TEXT, lignes separees par CR LF)                   }
{ ==================================================================== }

Var ClipN : LongInt;
  ClipWholeLine : Boolean;             { copie d'une ligne entiere (sans selection) }

Procedure ClipPut(C : LongInt);
Begin
  If ClipN < SizeOf(ClipBuf) - 1 Then
  Begin
    ClipBuf[ClipN] := C;
    Inc(ClipN);
  End;
End;

Procedure ClipStr(Const S : String);
Var J : LongInt;
Begin
  For J := 1 To Length(S) Do ClipPut(Ord(S[J]));
End;

Function SelText(W : LongInt) : Boolean;
Var L1, C1, L2, C2, K : LongInt; S : String;
Begin
  SelText := False;
  ClipN := 0;
  If Not HasSel(W) Then Exit;
  SelRange(W, L1, C1, L2, C2);
  For K := L1 To L2 Do
  Begin
    S := GetLine(W, K);
    If K = L2 Then S := Copy(PadTo(S, C2), 1, C2);
    If K = L1 Then S := Copy(S, C1 + 1, 255);
    ClipStr(S);
    If K < L2 Then
    Begin
      ClipPut(13); ClipPut(10);
    End;
  End;
  ClipBuf[ClipN] := 0;
  SelText := True;
End;

Procedure ClipSend;
Begin
  ClipBuf[ClipN] := 0;
  If TestMode Then Exit;
  If WinOpenClipbrd(Hab) <> 0 Then
  Begin
    Dummy := WinEmptyClipbrd(Hab);
    Dummy := WinSetClipbrdData(Hab, LongInt(@ClipBuf), 1, $400);
    Dummy := WinCloseClipbrd(Hab);
  End;
End;

Procedure ClipText(S : String);
Begin
  ClipN := 0;
  ClipStr(S);
  ClipSend;
End;

{ Ctrl+C : la selection, ou la ligne entiere sans selection (comme VS Code) }
Procedure CopySel(W : LongInt);
Begin
  ClipWholeLine := False;
  If Not SelText(W) Then
  Begin
    ClipN := 0;
    ClipStr(GetLine(W, Docs[W].CY));
    ClipPut(13); ClipPut(10);
    ClipWholeLine := True;
  End;
  ClipSend;
  If ClipN >= SizeOf(ClipBuf) - 1 Then StatusMsg := L2('S'#130'lection trop grande : 32 Ko copi'#130's', 'Selection too large: 32 KB copied');
End;

Procedure CutSel(W : LongInt);
Begin
  CopySel(W);
  If ClipWholeLine Then DeleteLines(W)
  Else If DeleteSel(W) Then ;
End;

{ inserer le texte ASCIIZ en A (CR LF, LF, tabulations) au curseur ;
  Utf : texte UTF-8 a convertir }
Procedure InsertText(W, A : LongInt);
Var S, Tail, Cur : String; C : LongInt;
Begin
  If DeleteSel(W) Then ;
  S := PadTo(GetLine(W, Docs[W].CY), Docs[W].CX);
  Tail := Copy(S, Docs[W].CX + 1, 255);
  Cur := Copy(S, 1, Docs[W].CX);
  C := RdB(A);
  While C <> 0 Do
  Begin
    If C = 10 Then
    Begin
      SetLine(W, Docs[W].CY, Cur);
      If Not DocIns(W, Docs[W].CY + 1, '') Then Exit;
      Inc(Docs[W].CY);
      Cur := '';
    End
    Else If C = 9 Then
    Begin
      Repeat
        Cur := Cur + ' ';
      Until (Length(Cur) Mod TabSz(W) = 0) Or (Length(Cur) >= MAXLEN);
    End
    Else If (C <> 13) And (Length(Cur) < MAXLEN) Then Cur := Cur + Chr(C);
    Inc(A);
    C := RdB(A);
  End;
  Docs[W].CX := Length(Cur);
  SetLine(W, Docs[W].CY, Copy(Cur + Tail, 1, MAXLEN));
  ShowCursor(W);
End;

Procedure InsertStr(W : LongInt; S : String);
Begin
  PutZ(LongInt(@NameZ2), S);
  InsertText(W, LongInt(@NameZ2));
End;

Procedure Paste(W : LongInt);
Var A, X : LongInt; S : String;
Begin
  If WinOpenClipbrd(Hab) = 0 Then Exit;
  A := WinQueryClipbrdData(Hab, 1);
  If A <> 0 Then
  Begin
    { une ligne entiere copiee sans selection : collee au-dessus de la ligne }
    S := GetZ(A);
    If ClipWholeLine And Not HasSel(W) And (Length(S) >= 2) And (S[Length(S)] = #10) And (Pos(#10, S) = Length(S)) Then
    Begin
      X := Docs[W].CX;
      If DocIns(W, Docs[W].CY, Copy(S, 1, Length(S) - 2)) Then ;
      Inc(Docs[W].CY);
      Docs[W].CX := X;
      ShowCursor(W);
    End
    Else InsertText(W, A);
  End;
  Dummy := WinCloseClipbrd(Hab);
End;

{ ==================================================================== }
{ Rechercher / Remplacer dans l'editeur (widget Ctrl+F / Ctrl+H)        }
{ ==================================================================== }

Var
  FindStr, ReplStr : String;
  FCase, FWord, FRegex, FInSel, FindOn, ReplOn : Boolean;
  FindFocus : LongInt;                 { 0 champ Rechercher, 1 Remplacer }
  FindCur, FindTot : LongInt;          { "3 sur 12" }
  FSelL1, FSelL2 : LongInt;

Function FindInLine(W, L, From : LongInt; Var MS, ML : LongInt) : Boolean;
Begin
  FindInLine := MatchIn(FindStr, GetLine(W, L), From, FCase, FWord, FRegex, MS, ML);
End;

{ compter les occurrences et le rang de celle du curseur }
Procedure FindCount(W : LongInt);
Var L, P, MS, ML, N, L1, L2 : LongInt;
Begin
  FindTot := 0; FindCur := 0;
  If (W < 0) Or (FindStr = '') Then Exit;
  If FRegex And Not ReValid(FindStr) Then Exit;
  L1 := 0; L2 := Docs[W].NLines - 1;
  If FInSel Then Begin L1 := FSelL1; L2 := MinI(FSelL2, L2); End;
  N := 0;
  For L := L1 To L2 Do
  Begin
    P := 1;
    While FindInLine(W, L, P, MS, ML) Do
    Begin
      Inc(N);
      If (L = Docs[W].CY) And (MS - 1 + ML = Docs[W].CX) And HasSel(W) Then FindCur := N;
      If ML = 0 Then P := MS + 1 Else P := MS + ML;
      If (N > 9999) Or (P > Length(GetLine(W, L)) + 1) Then Break;
    End;
    If N > 9999 Then Break;
  End;
  FindTot := N;
End;

{ suivante (Back : precedente) a partir du curseur ; boucle au debut }
Function FindNextIn(W : LongInt; Back : Boolean) : Boolean;
Var L, K, P, MS, ML, BS, BL, C0, L1, L2, N : LongInt; Found : Boolean;
Begin
  FindNextIn := False;
  If (W < 0) Or (FindStr = '') Then Exit;
  If FRegex And Not ReValid(FindStr) Then Exit;
  L1 := 0; L2 := Docs[W].NLines - 1;
  If FInSel Then Begin L1 := FSelL1; L2 := MinI(FSelL2, L2); End;
  N := L2 - L1 + 1;
  If Not Back Then
  Begin
    L := Docs[W].CY;
    If (L < L1) Or (L > L2) Then L := L1;
    P := Docs[W].CX + 1;
    For K := 0 To N Do
    Begin
      If FindInLine(W, L, P, MS, ML) And ((ML > 0) Or (MS > P) Or (K > 0)) Then
      Begin
        Docs[W].SelOn := True;
        Docs[W].SAY := L; Docs[W].SAX := MS - 1;
        Docs[W].CY := L; Docs[W].CX := MS - 1 + ML;
        ShowCursor(W);
        FindNextIn := True;
        Exit;
      End;
      Inc(L);
      If L > L2 Then L := L1;
      P := 1;
    End;
  End
  Else
  Begin
    L := Docs[W].CY;
    If (L < L1) Or (L > L2) Then L := L2;
    C0 := Docs[W].CX;
    If HasSel(W) Then C0 := MinI(Docs[W].SAX, Docs[W].CX);
    For K := 0 To N Do
    Begin
      { derniere occurrence de la ligne avant C0 }
      Found := False;
      P := 1;
      While FindInLine(W, L, P, MS, ML) Do
      Begin
        If (MS - 1 < C0) Or (K > 0) Then
        Begin
          BS := MS; BL := ML;
          Found := True;
        End
        Else Break;
        If ML = 0 Then P := MS + 1 Else P := MS + ML;
        If P > LineLen(W, L) + 1 Then Break;
      End;
      If Found Then
      Begin
        Docs[W].SelOn := True;
        Docs[W].SAY := L; Docs[W].SAX := BS - 1;
        Docs[W].CY := L; Docs[W].CX := BS - 1 + BL;
        ShowCursor(W);
        FindNextIn := True;
        Exit;
      End;
      Dec(L);
      If L < L1 Then L := L2;
      C0 := MAXLEN + 1;
    End;
  End;
End;

{ texte de remplacement (expression : $0 = tout le texte trouve) }
Function ReplText(Const Found : String) : String;
Begin
  If FRegex Then ReplText := Replace(Replace(ReplStr, '$0', Found), '$&', Found)
  Else ReplText := ReplStr;
End;

{ la selection est-elle une occurrence ? }
Function SelIsFind(W : LongInt) : Boolean;
Var L1, C1, L2, C2, MS, ML : LongInt;
Begin
  SelIsFind := False;
  If Not HasSel(W) Then Exit;
  SelRange(W, L1, C1, L2, C2);
  If L1 <> L2 Then Exit;
  If FindInLine(W, L1, C1 + 1, MS, ML) Then SelIsFind := (MS = C1 + 1) And (ML = C2 - C1);
End;

Procedure ReplaceOne(W : LongInt);
Var L1, C1, L2, C2 : LongInt; S, F : String;
Begin
  If Not CanEdit(W) Then Exit;
  If SelIsFind(W) Then
  Begin
    SelRange(W, L1, C1, L2, C2);
    S := GetLine(W, L1);
    F := Copy(S, C1 + 1, C2 - C1);
    S := Copy(S, 1, C1) + ReplText(F) + Copy(S, C2 + 1, 255);
    SetLine(W, L1, Copy(S, 1, MAXLEN));
    Docs[W].SelOn := False;
    Docs[W].CY := L1; Docs[W].CX := C1 + Length(ReplText(F));
  End;
  If FindNextIn(W, False) Then ;
End;

Function ReplaceAllIn(W : LongInt) : LongInt;
Var L, P, MS, ML, N, L1, L2 : LongInt; S, R : String;
Begin
  ReplaceAllIn := 0;
  If (FindStr = '') Or Not CanEdit(W) Then Exit;
  L1 := 0; L2 := Docs[W].NLines - 1;
  If FInSel Then Begin L1 := FSelL1; L2 := MinI(FSelL2, L2); End;
  N := 0;
  For L := L1 To L2 Do
  Begin
    S := GetLine(W, L);
    P := 1;
    While MatchIn(FindStr, S, P, FCase, FWord, FRegex, MS, ML) Do
    Begin
      R := ReplText(Copy(S, MS, ML));
      S := Copy(S, 1, MS - 1) + R + Copy(S, MS + ML, 255);
      Inc(N);
      P := MS + Length(R);
      If ML = 0 Then Inc(P);
      If (P > Length(S) + 1) Or (Length(S) > MAXLEN) Then Break;
    End;
    If S <> GetLine(W, L) Then SetLine(W, L, Copy(S, 1, MAXLEN));
  End;
  Docs[W].SelOn := False;
  ClampCursor(W);
  ReplaceAllIn := N;
End;

{ aller a la ligne L (1..) et a la colonne C (1.., 0 : premiere non blanche) }
Procedure GotoLineCol(W, L, C : LongInt);
Var S : String; K : LongInt;
Begin
  { L, C : a partir de 0 ; C < 0 : premier caractere non blanc }
  If W < 0 Then Exit;
  If L > Docs[W].NLines - 1 Then L := Docs[W].NLines - 1;
  If L < 0 Then L := 0;
  { deplier ce qui cache la ligne }
  K := Docs[W].NFold - 1;
  While K >= 0 Do
  Begin
    If (L > Docs[W].Folds[K]) And (L <= Docs[W].FoldE[K]) Then
    Begin
      Docs[W].Folds[K] := Docs[W].Folds[Docs[W].NFold - 1];
      Docs[W].FoldE[K] := Docs[W].FoldE[Docs[W].NFold - 1];
      Dec(Docs[W].NFold);
    End;
    Dec(K);
  End;
  S := GetLine(W, L);
  If C < 0 Then C := IndentOf(S);
  Docs[W].SelOn := False;
  Docs[W].CY := L;
  Docs[W].CX := MinI(C, MAXLEN);
  { centrer la ligne }
  If Not TestMode Then
  Begin
    If (Docs[W].CY < Docs[W].TopL) Or (Docs[W].CY >= Docs[W].TopL + Rows(CurGrp) - 1) Then
      Docs[W].TopL := MaxI(0, Docs[W].CY - Rows(CurGrp) Div 3);
  End;
  ShowCursor(W);
End;

{ ==================================================================== }
{ Pliage                                                                }
{ ==================================================================== }

Procedure FoldAt(W, I : LongInt; On : Boolean);
Var K, E : LongInt;
Begin
  For K := 0 To Docs[W].NFold - 1 Do
    If Docs[W].Folds[K] = I Then
    Begin
      If Not On Then
      Begin
        Docs[W].Folds[K] := Docs[W].Folds[Docs[W].NFold - 1];
        Docs[W].FoldE[K] := Docs[W].FoldE[Docs[W].NFold - 1];
        Dec(Docs[W].NFold);
      End;
      Exit;
    End;
  If Not On Or (Docs[W].NFold >= MAXFOLD) Then Exit;
  E := FoldEnd(W, I);
  If E <= I Then Exit;
  Docs[W].Folds[Docs[W].NFold] := I;
  Docs[W].FoldE[Docs[W].NFold] := E;
  Inc(Docs[W].NFold);
End;

{ Ctrl+Maj+[ : plier la region qui contient le curseur }
Procedure FoldCursor(W : LongInt);
Var I, E : LongInt;
Begin
  I := Docs[W].CY;
  While I >= 0 Do
  Begin
    E := FoldEnd(W, I);
    If (E >= Docs[W].CY) And Not IsFolded(W, I) Then
    Begin
      FoldAt(W, I, True);
      Docs[W].CY := I;
      Docs[W].CX := MinI(Docs[W].CX, LineLen(W, I));
      Exit;
    End;
    Dec(I);
  End;
End;

Procedure UnfoldCursor(W : LongInt);
Begin
  FoldAt(W, Docs[W].CY, False);
End;

Procedure FoldAll(W : LongInt; On : Boolean);
Var I : LongInt;
Begin
  Docs[W].NFold := 0;
  If Not On Then Exit;
  I := 0;
  While (I < Docs[W].NLines) And (Docs[W].NFold < MAXFOLD) Do
  Begin
    If (IndentOf(GetLine(W, I)) <= TabSz(W)) And (FoldEnd(W, I) > I + 1) Then
    Begin
      FoldAt(W, I, True);
      I := FoldEnd(W, I);
    End;
    Inc(I);
  End;
  If Hidden(W, Docs[W].CY) Then Docs[W].CY := PrevVis(W, Docs[W].CY);
End;


{ ==================================================================== }
{ Explorateur : arbre des dossiers de l'espace de travail               }
{ ==================================================================== }
{ Noeuds dans Nodes (Parent, premier enfant, frere suivant). Chaque
  dossier racine est un noeud de profondeur 0 dont Name est le chemin
  complet. Les enfants sont lus a la premiere ouverture (FindFirst),
  dossiers d'abord, par ordre alphabetique, sans ceux de files.exclude.
  La liste visible (Vis) est refaite apres chaque changement. }

Var
  Nodes : Array[0..MAXNODE - 1] Of TNode;
  NNodes : LongInt;
  Vis : Array[0..MAXNODE - 1] Of LongInt;
  NVis, ExplSel, ExplTop : LongInt;
  ExplFocus : Boolean;
  SecOpenEd, SecFolder, SecOutline : Boolean;   { sections depliees }
  SecTimeline : Boolean;
  OutlSel, OutlTop, OpenEdSel : LongInt;

Function NodePath(N : LongInt) : String;
Var S : String;
Begin
  S := '';
  While (N >= 0) And (Nodes[N].Depth > 0) Do
  Begin
    If S = '' Then S := Nodes[N].Name Else S := Nodes[N].Name + '\' + S;
    N := Nodes[N].Parent;
  End;
  If N >= 0 Then
  Begin
    If S = '' Then S := Nodes[N].Name Else S := AddSlash(Nodes[N].Name) + S;
  End;
  NodePath := S;
End;

Function NodeRoot(N : LongInt) : LongInt;
Begin
  While (N >= 0) And (Nodes[N].Depth > 0) Do N := Nodes[N].Parent;
  NodeRoot := N;
End;

{ chemin relatif a la racine (separateur /) }
Function RootOf(N : String) : LongInt; Forward;

Function RelPath(N : String) : String;
Var K : LongInt; R : String;
Begin
  R := N;
  If RootOf(N) < 0 Then
  Begin
    RelPath := N;
    Exit;
  End;
  For K := 0 To NRoots - 1 Do
    If SameName(N, Roots[K]) Then
    Begin
      R := '';
      Break;
    End
    Else If (Length(N) > Length(Roots[K])) And SameName(Copy(N, 1, Length(Roots[K])), Roots[K]) Then
    Begin
      R := Copy(N, Length(Roots[K]) + 1, 255);
      Break;
    End;
  For K := 1 To Length(R) Do If R[K] = '\' Then R[K] := '/';
  RelPath := R;
End;

{ racine qui contient le chemin N (-1 : aucune) }
Function RootOf(N : String) : LongInt;
Var K : LongInt;
Begin
  RootOf := -1;
  For K := 0 To NRoots - 1 Do
    If SameName(AddSlash(N), Roots[K]) Or ((Length(N) > Length(Roots[K])) And SameName(Copy(N, 1, Length(Roots[K])), Roots[K])) Then
    Begin
      RootOf := K;
      Exit;
    End;
End;

Function Excluded(Rel : String; Search : Boolean) : Boolean;
Begin
  Excluded := GlobList(SetFilesExclude, Rel);
  If Search And GlobList(SetSearchExclude, Rel) Then Excluded := True;
End;

Function NodeNew(Name : String; Parent : LongInt; Dir : Boolean) : LongInt;
Var K : LongInt;
Begin
  NodeNew := -1;
  If NNodes >= MAXNODE Then Exit;
  K := NNodes;
  Inc(NNodes);
  Nodes[K].Name := Copy(Name, 1, 63);
  Nodes[K].Parent := Parent;
  Nodes[K].FirstChild := -1;
  Nodes[K].NextSib := -1;
  If Parent >= 0 Then Nodes[K].Depth := Nodes[Parent].Depth + 1 Else Nodes[K].Depth := 0;
  Nodes[K].IsDir := Dir;
  Nodes[K].Expanded := False;
  Nodes[K].Loaded := False;
  Nodes[K].Git := ' ';
  NodeNew := K;
End;

{ avant B dans l'ordre de l'explorateur ? }
Function NodeBefore(A, B : LongInt) : Boolean;
Begin
  If Nodes[A].IsDir <> Nodes[B].IsDir Then NodeBefore := Nodes[A].IsDir
  Else NodeBefore := UpStr(Nodes[A].Name) < UpStr(Nodes[B].Name);
End;

Procedure NodeLoad(N : LongInt);
Var SR : SearchRec; P, Rel : String; K, Prev, C : LongInt; Dir : Boolean;
Begin
  If Nodes[N].Loaded Then Exit;
  Nodes[N].Loaded := True;
  Nodes[N].FirstChild := -1;
  P := AddSlash(NodePath(N));
  FindFirst(P + '*.*', AnyFile Or Directory, SR);
  While DosError = 0 Do
  Begin
    If (SR.Name <> '.') And (SR.Name <> '..') And ((SR.Attr And VolumeID) = 0) Then
    Begin
      Dir := (SR.Attr And Directory) <> 0;
      Rel := RelPath(P + SR.Name);
      If Not Excluded(Rel, False) Then
      Begin
        K := NodeNew(SR.Name, N, Dir);
        If K < 0 Then Break;
        { insertion triee }
        If (Nodes[N].FirstChild < 0) Or NodeBefore(K, Nodes[N].FirstChild) Then
        Begin
          Nodes[K].NextSib := Nodes[N].FirstChild;
          Nodes[N].FirstChild := K;
        End
        Else
        Begin
          Prev := Nodes[N].FirstChild;
          C := Nodes[Prev].NextSib;
          While (C >= 0) And Not NodeBefore(K, C) Do
          Begin
            Prev := C;
            C := Nodes[C].NextSib;
          End;
          Nodes[K].NextSib := C;
          Nodes[Prev].NextSib := K;
        End;
      End;
    End;
    FindNext(SR);
  End;
End;

Procedure VisAdd(N : LongInt);
Var C : LongInt;
Begin
  If NVis >= MAXNODE Then Exit;
  Vis[NVis] := N;
  Inc(NVis);
  If Nodes[N].IsDir And Nodes[N].Expanded Then
  Begin
    NodeLoad(N);
    C := Nodes[N].FirstChild;
    While C >= 0 Do
    Begin
      VisAdd(C);
      C := Nodes[C].NextSib;
    End;
  End;
End;

{ liste visible ; avec un seul dossier, sa racine n'est pas montree }
Procedure VisBuild;
Var R, C, K : LongInt;
Begin
  NVis := 0;
  For K := 0 To NNodes - 1 Do
    If Nodes[K].Depth = 0 Then
    Begin
      R := K;
      If NRoots = 1 Then
      Begin
        Nodes[R].Expanded := True;
        NodeLoad(R);
        C := Nodes[R].FirstChild;
        While C >= 0 Do
        Begin
          VisAdd(C);
          C := Nodes[C].NextSib;
        End;
      End
      Else VisAdd(R);
    End;
  If ExplSel >= NVis Then ExplSel := NVis - 1;
End;

{ arbre neuf (garde les dossiers ouverts) }
Procedure ExplReload;
Var Open : Array[0..63] Of String[120]; NOpen, K, J, Sel : LongInt; SelP : String;
Begin
  NOpen := 0;
  SelP := '';
  If (ExplSel >= 0) And (ExplSel < NVis) Then SelP := NodePath(Vis[ExplSel]);
  For K := 0 To NNodes - 1 Do
    If Nodes[K].IsDir And Nodes[K].Expanded And (Nodes[K].Depth > 0) And (NOpen < 64) Then
    Begin
      Open[NOpen] := NodePath(K);
      Inc(NOpen);
    End;
  NNodes := 0;
  For K := 0 To NRoots - 1 Do
  Begin
    J := NodeNew(Copy(Roots[K], 1, Length(Roots[K]) - Ord(Length(Roots[K]) > 3)), -1, True);
    If J >= 0 Then Nodes[J].Expanded := True;
  End;
  { rouvrir dans l'ordre (les parents avant les enfants) }
  For J := 0 To NOpen - 1 Do
  Begin
    VisBuild;
    For K := 0 To NVis - 1 Do
      If Nodes[Vis[K]].IsDir And SameName(NodePath(Vis[K]), Open[J]) Then Nodes[Vis[K]].Expanded := True;
  End;
  VisBuild;
  Sel := -1;
  If SelP <> '' Then
    For K := 0 To NVis - 1 Do
      If SameName(NodePath(Vis[K]), SelP) Then Sel := K;
  ExplSel := Sel;
End;

{ deplier jusqu'au fichier N et le selectionner (explorer.autoReveal) }
Function ExplReveal(N : String) : Boolean;
Var K, Guard : LongInt; Found : Boolean;
Begin
  ExplReveal := False;
  If (N = '') Or (RootOf(N) < 0) Then Exit;
  Guard := 0;
  Repeat
    Found := False;
    For K := 0 To NVis - 1 Do
    Begin
      If SameName(NodePath(Vis[K]), N) Then
      Begin
        ExplSel := K;
        ExplReveal := True;
        Exit;
      End;
      If Nodes[Vis[K]].IsDir And Not Nodes[Vis[K]].Expanded And
         SameName(Copy(N, 1, Length(NodePath(Vis[K])) + 1), AddSlash(NodePath(Vis[K]))) Then
      Begin
        Nodes[Vis[K]].Expanded := True;
        Found := True;
        Break;
      End;
    End;
    If Found Then VisBuild;
    Inc(Guard);
  Until Not Found Or (Guard > 12);
End;

Procedure ExplSync;
Var W : LongInt;
Begin
  W := ActDoc;
  If (W >= 0) And (Docs[W].FileName <> '') And Not Docs[W].GitTmp Then
    If ExplReveal(Docs[W].FileName) Then ;
End;

{ ==================================================================== }
{ Fichiers de l'espace de travail (Ctrl+P, recherche)                  }
{ ==================================================================== }

Var
  WFiles : Array[0..MAXSRCHF - 1] Of String[120];
  NWFiles : LongInt;
  WFilesOk, WFilesTrunc : Boolean;

Procedure WalkDir(D : String; Depth : LongInt);
Var SR : SearchRec; Subs : Array[0..39] Of String[80]; NS, K : LongInt; Rel : String;
Begin
  If (Depth > 8) Or (NWFiles >= MAXSRCHF) Then Exit;
  NS := 0;
  FindFirst(D + '*.*', AnyFile Or Directory, SR);
  While DosError = 0 Do
  Begin
    If (SR.Name <> '.') And (SR.Name <> '..') And ((SR.Attr And VolumeID) = 0) Then
    Begin
      Rel := RelPath(D + SR.Name);
      If Not Excluded(Rel, True) Then
      Begin
        If (SR.Attr And Directory) <> 0 Then
        Begin
          If NS < 40 Then
          Begin
            Subs[NS] := SR.Name;
            Inc(NS);
          End;
        End
        Else If NWFiles < MAXSRCHF Then
        Begin
          WFiles[NWFiles] := Copy(D + SR.Name, 1, 120);
          Inc(NWFiles);
        End
        Else WFilesTrunc := True;
      End;
    End;
    FindNext(SR);
  End;
  For K := 0 To NS - 1 Do WalkDir(D + Subs[K] + '\', Depth + 1);
End;

Procedure WFilesBuild;
Var K : LongInt;
Begin
  If WFilesOk Then Exit;
  NWFiles := 0;
  WFilesTrunc := False;
  For K := 0 To NRoots - 1 Do WalkDir(Roots[K], 0);
  WFilesOk := True;
End;

{ ==================================================================== }
{ Rechercher dans les fichiers (vue Rechercher, Ctrl+Maj+F)            }
{ ==================================================================== }

Type
  TRes = Record
    F : LongInt;                       { indice dans SFiles }
    Line, Col, Len : LongInt;
    Text : String[100];
  End;

Var
  SRes : Array[0..MAXRES - 1] Of TRes;
  NSRes : LongInt;
  SFiles : Array[0..MAXRESF - 1] Of String[120];
  SFOpen : Array[0..MAXRESF - 1] Of Boolean;   { groupe deplie }
  SFCnt : Array[0..MAXRESF - 1] Of LongInt;
  NSFiles : LongInt;
  SFind, SRepl, SIncl, SExcl : TField;
  SCase, SWord, SRegex, SReplOn, SDetails : Boolean;
  SBusy : Boolean;
  SPos : LongInt;                      { prochain fichier de WFiles a lire }
  SScanned : LongInt;
  STrunc : Boolean;
  SSel, STop : LongInt;                { ligne selectionnee de l'arbre des resultats }
  SVisR : LongInt;                     { lignes de resultats visibles (Page prec. / suiv.) }
  SFieldFocus : LongInt;               { 0 rechercher 1 remplacer 2 inclure 3 exclure }
  SRow : Array[0..MAXRES + MAXRESF - 1] Of LongInt;   { arbre : >= 0 resultat, < 0 : -(fichier+1) }
  NSRow : LongInt;

Procedure SRowsBuild;
Var F, K : LongInt;
Begin
  NSRow := 0;
  For F := 0 To NSFiles - 1 Do
  Begin
    SRow[NSRow] := -(F + 1);
    Inc(NSRow);
    If SFOpen[F] Then
      For K := 0 To NSRes - 1 Do
        If SRes[K].F = F Then
        Begin
          SRow[NSRow] := K;
          Inc(NSRow);
        End;
  End;
  If SSel >= NSRow Then SSel := NSRow - 1;
End;

Procedure SearchStart;
Begin
  NSRes := 0; NSFiles := 0; NSRow := 0;
  SSel := -1; STop := 0;
  STrunc := False;
  SScanned := 0;
  If (Trim(SFind.S) = '') Or (NRoots = 0) Then
  Begin
    SBusy := False;
    Exit;
  End;
  If SRegex And Not ReValid(SFind.S) Then
  Begin
    SBusy := False;
    Exit;
  End;
  WFilesOk := False;
  WFilesBuild;
  SPos := 0;
  SBusy := True;
End;

{ le fichier N est-il retenu par "fichiers a inclure" ? }
Function SInclOk(Rel : String) : Boolean;
Begin
  If Trim(SIncl.S) = '' Then SInclOk := True Else SInclOk := GlobList(SIncl.S, Rel);
End;

{ chercher dans un fichier (lignes du document s'il est ouvert) }
Procedure SearchFile(N : String);
Var W, L, P, MS, ML, F, Cnt : LongInt; S : String; Ok : Boolean;
Begin
  If Not SInclOk(RelPath(N)) Then Exit;
  If (Trim(SExcl.S) <> '') And GlobList(SExcl.S, RelPath(N)) Then Exit;
  Inc(SScanned);
  F := -1; Cnt := 0;
  W := FindDoc(N);
  L := 0;
  If W < 0 Then
  Begin
    If FileSizeOf(N) > 400000 Then Exit;
    If Not ROpen(N) Then Exit;
  End;
  While True Do
  Begin
    If W >= 0 Then
    Begin
      If L >= Docs[W].NLines Then Break;
      S := GetLine(W, L);
    End
    Else
    Begin
      If Not RLine(S, MAXLEN) Then Break;
      { fichier binaire : abandonner }
      If Pos(#0, S) > 0 Then Break;
      If LooksUtf8(S) > 0 Then S := Utf8To850(S);
      S := ExpandTabs(S, 4);
    End;
    P := 1;
    Ok := MatchIn(SFind.S, S, P, SCase, SWord, SRegex, MS, ML);
    While Ok Do
    Begin
      If F < 0 Then
      Begin
        If NSFiles >= MAXRESF Then
        Begin
          STrunc := True;
          Break;
        End;
        F := NSFiles;
        SFiles[F] := N;
        SFOpen[F] := True;
        SFCnt[F] := 0;
        Inc(NSFiles);
      End;
      If NSRes >= MAXRES Then
      Begin
        STrunc := True;
        Break;
      End;
      SRes[NSRes].F := F;
      SRes[NSRes].Line := L;
      SRes[NSRes].Col := MS - 1;
      SRes[NSRes].Len := ML;
      SRes[NSRes].Text := Copy(S, 1, 100);
      Inc(NSRes);
      Inc(SFCnt[F]);
      Inc(Cnt);
      If ML = 0 Then P := MS + 1 Else P := MS + ML;
      If P > Length(S) Then Break;
      Ok := MatchIn(SFind.S, S, P, SCase, SWord, SRegex, MS, ML);
    End;
    If STrunc Then Break;
    Inc(L);
  End;
  If W < 0 Then RClose;
End;

{ un pas de recherche (minuterie) : quelques fichiers }
Procedure SearchStep;
Var T0 : LongInt;
Begin
  If Not SBusy Then Exit;
  T0 := KTicks;
  While (SPos < NWFiles) And Not STrunc Do
  Begin
    SearchFile(WFiles[SPos]);
    Inc(SPos);
    If KTicks - T0 > 60 Then Break;
  End;
  If (SPos >= NWFiles) Or STrunc Then SBusy := False;
  SRowsBuild;
End;

{ tout faire d'un coup (essais, remplacement) }
Procedure SearchAll;
Begin
  SearchStart;
  While SBusy Do
  Begin
    SearchFile(WFiles[SPos]);
    Inc(SPos);
    If (SPos >= NWFiles) Or STrunc Then SBusy := False;
  End;
  SRowsBuild;
End;

{ remplacer dans tous les fichiers trouves ; rend le nombre }
Function ReplaceInFiles : LongInt;
Var F, W, N, Total : LongInt; Opened : Boolean; S1 : String; C1, W1, R1, I1 : Boolean;
Begin
  ReplaceInFiles := 0;
  If NSFiles = 0 Then Exit;
  S1 := FindStr; C1 := FCase; W1 := FWord; R1 := FRegex; I1 := FInSel;
  FindStr := SFind.S; ReplStr := SRepl.S; FCase := SCase; FWord := SWord; FRegex := SRegex; FInSel := False;
  ReplStr := SRepl.S;
  Total := 0;
  For F := 0 To NSFiles - 1 Do
  Begin
    W := FindDoc(SFiles[F]);
    Opened := W >= 0;
    If Not Opened Then
    Begin
      W := NewDocOf(DK_TEXT, MaxI(512, FileSizeOf(SFiles[F]) Div 20 + 256));
      If W < 0 Then Break;
      If Not LoadFile(W, SFiles[F]) Then
      Begin
        FreeDocNow(W);
        Continue;
      End;
      Docs[W].FileName := SFiles[F];
      Docs[W].Lang := LangOfName(SFiles[F]);
    End;
    UndoBegin(W, False);
    N := ReplaceAllIn(W);
    Total := Total + N;
    { fichier ferme : enregistre ; ouvert : reste modifie (comme VS Code) }
    If Not Opened Then
    Begin
      If N > 0 Then If SaveFile(W, SFiles[F]) Then ;
      FreeDocNow(W);
    End;
  End;
  FindStr := S1; FCase := C1; FWord := W1; FRegex := R1; FInSel := I1;
  ReplaceInFiles := Total;
End;


{ ==================================================================== }
{ Terminaux du panneau                                                  }
{ ==================================================================== }
{ Chaque terminal a une memoire de TLINES lignes de TCOLS cellules
  (caractere, attribut : couleur du texte en bits 0..3, du fond en bits
  4..7, 0 = par defaut). Le petit emulateur ANSI ecrit les octets recus
  (pseudo-terminal du noyau, ou sortie d'une tache lue dans un fichier). }

Const
  JP_NONE = 0; JP_TASK = 1; JP_BUILD = 2; JP_GIT = 3; JP_GITST = 4; JP_GITBR = 5; JP_GITSHOW = 6;
  JP_SIMPLE = 7; JP_GITQ = 8; JP_RUNCMD = 9;

Var
  Terms : Array[0..MAXTERM - 1] Of TTerm;
  CurTerm : LongInt;
  OutDoc : LongInt;                    { canal Sortie (document en lecture seule) }
  PtyBuf : Array[0..4095] Of Byte;
  TermCols : LongInt;                  { colonnes affichees }

Function TermCell(T, Row, C : LongInt) : LongInt;
Begin
  TermCell := Terms[T].Mem + (((Terms[T].Head + Row) Mod TLINES) * TCOLS + C) * 2;
End;

Procedure TermClearRow(T, Row : LongInt);
Var C, A : LongInt;
Begin
  A := TermCell(T, Row, 0);
  For C := 0 To TCOLS - 1 Do
  Begin
    WrB(A + C * 2, 32);
    WrB(A + C * 2 + 1, 0);
  End;
End;

{ nouvelle ligne en bas (la plus ancienne disparait si la memoire est pleine) }
Procedure TermLF(T : LongInt);
Begin
  Inc(Terms[T].CRow);
  If Terms[T].CRow >= Terms[T].NL Then
  Begin
    If Terms[T].NL < TLINES Then
    Begin
      Inc(Terms[T].NL);
      TermClearRow(T, Terms[T].NL - 1);
    End
    Else
    Begin
      Terms[T].Head := (Terms[T].Head + 1) Mod TLINES;
      Terms[T].CRow := TLINES - 1;
      TermClearRow(T, TLINES - 1);
    End;
  End;
End;

Procedure TermPut(T, Ch : LongInt);
Var A : LongInt;
Begin
  If Terms[T].CCol >= TCOLS Then
  Begin
    Terms[T].CCol := 0;
    TermLF(T);
  End;
  A := TermCell(T, Terms[T].CRow, Terms[T].CCol);
  WrB(A, Ch);
  WrB(A + 1, Terms[T].Attr);
  Inc(Terms[T].CCol);
End;

Procedure TermReset(T : LongInt);
Begin
  Terms[T].Head := 0; Terms[T].NL := 1; Terms[T].CRow := 0; Terms[T].CCol := 0;
  Terms[T].Attr := 0; Terms[T].Esc := 0; Terms[T].Top := -1; Terms[T].Utf := 0;
  TermClearRow(T, 0);
End;

{ couleur ANSI 0..7 -> couleur de PM (indice 1..15 dans l'attribut) }
Function AnsiClr(N : LongInt; Bright : Boolean) : LongInt;
Const
  Map : Array[0..7] Of Byte = (8, 2, 4, 14, 1, 3, 5, 15);
  MapB : Array[0..7] Of Byte = (8, 2, 4, 14, 1, 3, 5, 15);
Begin
  If Bright Then AnsiClr := MapB[N And 7] Else AnsiClr := Map[N And 7];
End;

{ un code SGR }
Procedure TermSgr(T, N : LongInt);
Begin
  If N = 0 Then Terms[T].Attr := 0
  Else If (N >= 30) And (N <= 37) Then Terms[T].Attr := (Terms[T].Attr And $F0) Or AnsiClr(N - 30, False)
  Else If (N >= 90) And (N <= 97) Then Terms[T].Attr := (Terms[T].Attr And $F0) Or AnsiClr(N - 90, True)
  Else If (N >= 40) And (N <= 47) Then Terms[T].Attr := (Terms[T].Attr And $0F) Or (AnsiClr(N - 40, False) Shl 4)
  Else If N = 39 Then Terms[T].Attr := Terms[T].Attr And $F0
  Else If N = 49 Then Terms[T].Attr := Terms[T].Attr And $0F;
End;

{ octet suivant de la sortie (Utf8 : decoder l'UTF-8 vers la page 850) }
Procedure TermByte(T, B : LongInt; Utf8 : Boolean);
Var K : LongInt;
Begin
  { sequence d'echappement }
  If Terms[T].Esc = 1 Then
  Begin
    If B = Ord('[') Then
    Begin
      Terms[T].Esc := 2;
      Terms[T].EscN1 := -1; Terms[T].EscN2 := -1; Terms[T].EscNi := 0;
    End
    Else Terms[T].Esc := 0;
    Exit;
  End;
  If Terms[T].Esc = 2 Then
  Begin
    If (B >= 48) And (B <= 57) Then
    Begin
      If Terms[T].EscNi = 0 Then
      Begin
        If Terms[T].EscN1 < 0 Then Terms[T].EscN1 := 0;
        Terms[T].EscN1 := Terms[T].EscN1 * 10 + B - 48;
      End
      Else
      Begin
        If Terms[T].EscN2 < 0 Then Terms[T].EscN2 := 0;
        Terms[T].EscN2 := Terms[T].EscN2 * 10 + B - 48;
      End;
      Exit;
    End;
    If B = Ord(';') Then
    Begin
      { plusieurs codes SGR : appliquer le premier tout de suite }
      If Terms[T].EscNi > 0 Then
      Begin
        TermSgr(T, Terms[T].EscN2);
        Terms[T].EscN2 := -1;
      End
      Else Terms[T].EscNi := 1;
      Exit;
    End;
    If B = Ord('?') Then Exit;
    Terms[T].Esc := 0;
    Case Chr(B) Of
      'm' :
        Begin
          If Terms[T].EscN1 < 0 Then TermSgr(T, 0) Else TermSgr(T, Terms[T].EscN1);
          If Terms[T].EscN2 >= 0 Then TermSgr(T, Terms[T].EscN2);
        End;
      'A' : Terms[T].CRow := MaxI(0, Terms[T].CRow - MaxI(1, Terms[T].EscN1));
      'B' : For K := 1 To MaxI(1, Terms[T].EscN1) Do TermLF(T);
      'C' : Terms[T].CCol := MinI(TCOLS - 1, Terms[T].CCol + MaxI(1, Terms[T].EscN1));
      'D' : Terms[T].CCol := MaxI(0, Terms[T].CCol - MaxI(1, Terms[T].EscN1));
      'G' : Terms[T].CCol := MinI(TCOLS - 1, MaxI(1, Terms[T].EscN1) - 1);
      'K' : For K := Terms[T].CCol To TCOLS - 1 Do
            Begin
              WrB(TermCell(T, Terms[T].CRow, K), 32);
              WrB(TermCell(T, Terms[T].CRow, K) + 1, 0);
            End;
      'H', 'f' :
        Begin
          { position dans l'ecran visible : les 25 dernieres lignes }
          K := MaxI(0, Terms[T].NL - 25);
          Terms[T].CRow := MinI(Terms[T].NL - 1, K + MaxI(1, Terms[T].EscN1) - 1);
          Terms[T].CCol := MinI(TCOLS - 1, MaxI(1, Terms[T].EscN2) - 1);
        End;
      'J' : If Terms[T].EscN1 = 2 Then TermReset(T);
    End;
    Exit;
  End;
  { UTF-8 }
  If Utf8 Then
  Begin
    If Terms[T].Utf > 0 Then
    Begin
      If (B And $C0) = $80 Then
      Begin
        Terms[T].UtfCp := (Terms[T].UtfCp Shl 6) Or (B And $3F);
        Dec(Terms[T].Utf);
        If Terms[T].Utf = 0 Then TermPut(T, Ord(UniTo850(Terms[T].UtfCp)));
        Exit;
      End;
      Terms[T].Utf := 0;
    End;
    If (B And $E0) = $C0 Then Begin Terms[T].Utf := 1; Terms[T].UtfCp := B And $1F; Exit; End;
    If (B And $F0) = $E0 Then Begin Terms[T].Utf := 2; Terms[T].UtfCp := B And $0F; Exit; End;
    If (B And $F8) = $F0 Then Begin Terms[T].Utf := 3; Terms[T].UtfCp := B And $07; Exit; End;
  End;
  Case B Of
    27 : Terms[T].Esc := 1;
    13 : Terms[T].CCol := 0;
    10 :
      Begin
        TermLF(T);
        If Not Utf8 Then Terms[T].CCol := 0;
      End;
    8 : If Terms[T].CCol > 0 Then Dec(Terms[T].CCol);
    7, 0 : ;
    9 : Repeat TermPut(T, 32); Until (Terms[T].CCol Mod 8) = 0;
  Else
    TermPut(T, B);
  End;
End;

Procedure TermWrite(T : LongInt; S : String);
Var K : LongInt;
Begin
  If (T < 0) Or Not Terms[T].Used Then Exit;
  For K := 1 To Length(S) Do TermByte(T, Ord(S[K]), False);
End;

Procedure TermWriteLn(T : LongInt; S : String);
Begin
  TermWrite(T, S + #13#10);
End;

{ texte de la ligne Row (0.. depuis le haut de la memoire) }
Function TermLine(T, Row : LongInt) : String;
Var S : String; C : LongInt;
Begin
  S := '';
  For C := 0 To TCOLS - 1 Do S := S + Chr(RdB(TermCell(T, Row, C)));
  TermLine := TrimR(S);
End;

Function NewTerm(Kind : LongInt; Title, Dir : String) : LongInt;
Var T, K : LongInt;
Begin
  NewTerm := -1;
  T := -1;
  For K := 0 To MAXTERM - 1 Do
    If Not Terms[K].Used Then
    Begin
      T := K;
      Break;
    End;
  If T < 0 Then
  Begin
    StatusMsg := L2('Trop de terminaux ouverts', 'Too many terminals');
    Exit;
  End;
  FillChar(Terms[T], SizeOf(TTerm), 0);
  If DosAllocMem(LongInt(@Terms[T].Mem), TLINES * TCOLS * 2, $13) <> 0 Then
  Begin
    Terms[T].Mem := 0;
    Exit;
  End;
  Terms[T].Used := True;
  Terms[T].Kind := Kind;
  Terms[T].Title := Title;
  Terms[T].Pty := -1;
  Terms[T].Dir := Dir;
  TermReset(T);
  CurTerm := T;
  NewTerm := T;
End;

Procedure TermKillJob(T : LongInt); Forward;

Procedure CloseTerm(T : LongInt);
Var K : LongInt;
Begin
  If (T < 0) Or Not Terms[T].Used Then Exit;
  If Terms[T].Pty >= 0 Then Dummy := KSes(28, Terms[T].Pty, 0);
  TermKillJob(T);
  If Terms[T].Mem <> 0 Then Dummy := DosFreeMem(Terms[T].Mem);
  Terms[T].Used := False;
  CurTerm := -1;
  For K := MAXTERM - 1 DownTo 0 Do
    If Terms[K].Used Then CurTerm := K;
End;

{ pseudo-terminal du noyau : CMD.EXE interactif dans le dossier D }
Function StartPty(T : LongInt; D : String) : Boolean;
Var P : LongInt;
Begin
  StartPty := False;
  If D <> '' Then GoDir(D);
  P := KSes(25, 0, Z2(PRODUCT + ' - ' + Terms[T].Title));
  GoDir(WorkDir);
  If P < 0 Then Exit;
  Terms[T].Pty := P;
  Terms[T].Kind := TK_PTY;
  StartPty := True;
End;

{ lire ce que le pseudo-terminal a ecrit ; Vrai si quelque chose est arrive }
Function PollPty(T : LongInt) : Boolean;
Var A : Array[0..1] Of LongInt; R, K, Loops : LongInt;
Begin
  PollPty := False;
  If Terms[T].Pty < 0 Then Exit;
  Loops := 0;
  Repeat
    A[0] := LongInt(@PtyBuf); A[1] := SizeOf(PtyBuf);
    R := KSes(26, Terms[T].Pty, LongInt(@A));
    If R < 0 Then
    Begin
      Dummy := KSes(28, Terms[T].Pty, 0);
      Terms[T].Pty := -1;
      Terms[T].Dead := True;
      TermWriteLn(T, '');
      TermWriteLn(T, L2('[Le processus du terminal est termin'#130'. Appuyez sur une touche pour fermer le terminal.]',
                        '[The terminal process terminated. Press any key to close the terminal.]'));
      PollPty := True;
      Exit;
    End;
    If R = 0 Then Exit;
    For K := 0 To R - 1 Do TermByte(T, PtyBuf[K], True);
    PollPty := True;
    Inc(Loops);
  Until (R < SizeOf(PtyBuf)) Or (Loops > 8);
End;

Procedure PtySend(T : LongInt; S : String);
Var A : Array[0..1] Of LongInt; K : LongInt;
Begin
  If (T < 0) Or (Terms[T].Pty < 0) Or (S = '') Then Exit;
  For K := 1 To Length(S) Do PtyBuf[K - 1] := Ord(S[K]);
  A[0] := LongInt(@PtyBuf); A[1] := Length(S);
  Dummy := KSes(27, Terms[T].Pty, LongInt(@A));
End;

{ ==================================================================== }
{ Travaux : programmes lances en asynchrone, sortie dans un fichier     }
{ ==================================================================== }
{ Un seul travail a la fois ; les suivants attendent dans une file. La
  sortie (standard et erreurs) va dans un fichier que la minuterie lit au
  fur et a mesure : elle s'affiche dans le terminal du travail (s'il en a
  un) et, a la fin, est analysee (problemes, etat Git...). }

Const
  MAXJOB = 12;

Type
  TJob = Record
    Prog : String[120];
    Args : String;
    Dir : String[120];
    Purpose, Term : LongInt;
    Lbl : String[80];
    Data : String[120];
    Parse : Boolean;
  End;

Var
  Jobs : Array[0..MAXJOB - 1] Of TJob;
  NJobs : LongInt;
  JobBusy, JobKilled : Boolean;
  JobCur : TJob;
  JobPid, JobT0, JobExit, JobKillT : LongInt;
  JobOutN : String;
  JobOutF, JobRdF : File;
  JobRdPos : LongInt;
  JobLine : String;                    { ligne partielle (analyse des problemes) }
  JobQuiet : Boolean;
  { apres la compilation : executer }
  RunAfterExe, RunAfterArgs, RunAfterDir : String;
  RunAfterOn : Boolean;

Procedure JobDone; Forward;

{ chemin d'un outil : a cote de CODE.EXE, dans C:\, puis dans le PATH }
Function ToolPath(N : String) : String;
Var P : String;
Begin
  ToolPath := '';
  If FileExists(ExeDir + N) Then ToolPath := ExeDir + N
  Else If FileExists('C:\' + N) Then ToolPath := 'C:\' + N
  Else
  Begin
    P := FSearch(N, GetEnv('PATH'));
    If P <> '' Then ToolPath := FullPath(P);
  End;
End;

Function CmdExe : String;
Var C : String;
Begin
  C := GetEnv('COMSPEC');
  If (C = '') Or Not FileExists(C) Then C := ToolPath('CMD.EXE');
  If C = '' Then C := 'C:\CMD.EXE';
  CmdExe := C;
End;

Procedure ArgSet(Prog, Args : String);
Var K : LongInt;
Begin
  PutZ(LongInt(@ArgBuf), Prog);
  ArgLen := Length(Prog) + 1;
  For K := 1 To Length(Args) Do
    If ArgLen < SizeOf(ArgBuf) - 3 Then
    Begin
      ArgBuf[ArgLen] := Ord(Args[K]);
      Inc(ArgLen);
    End;
  ArgBuf[ArgLen] := 0;
  ArgBuf[ArgLen + 1] := 0;
End;

Procedure JobQueue(Prog, Args, Dir : String; Purpose, Term : LongInt; Lbl, Data : String; Parse : Boolean);
Begin
  If NJobs >= MAXJOB Then Exit;
  Jobs[NJobs].Prog := Prog;
  Jobs[NJobs].Args := Args;
  Jobs[NJobs].Dir := Dir;
  Jobs[NJobs].Purpose := Purpose;
  Jobs[NJobs].Term := Term;
  Jobs[NJobs].Lbl := Lbl;
  Jobs[NJobs].Data := Data;
  Jobs[NJobs].Parse := Parse;
  Inc(NJobs);
End;

{ lancer le premier travail de la file }
Function JobStart : Boolean;
Var R, H, K : LongInt; Res : Array[0..1] Of LongInt; PL : PLong;
Begin
  JobStart := False;
  If JobBusy Or (NJobs = 0) Then Exit;
  JobCur := Jobs[0];
  For K := 1 To NJobs - 1 Do Jobs[K - 1] := Jobs[K];
  Dec(NJobs);
  JobOutN := TmpDir + 'VSCJOB.OUT';
  Assign(JobOutF, JobOutN);
  {$I-} Rewrite(JobOutF, 1); {$I+}
  If IOResult <> 0 Then
  Begin
    StatusMsg := L2('Impossible de cr'#130'er ', 'Cannot create ') + JobOutN;
    Exit;
  End;
  JobLine := '';
  JobRdPos := 0;
  JobKilled := False;
  JobExit := -1;
  If JobCur.Parse Then
  Begin
    ProbClear;
    DiagDir := JobCur.Dir;
    { messages sans nom de fichier (OS2PC : "ligne N") : le fichier compile }
    If (JobCur.Purpose = JP_RUNCMD) Or (JobCur.Purpose = JP_BUILD) Then DiagSrc := JobCur.Data
    Else If (ActDoc >= 0) And (Docs[ActDoc].FileName <> '') Then DiagSrc := Docs[ActDoc].FileName
    Else DiagSrc := '';
    DiagTool := Copy(NameOf(NoExt(JobCur.Prog)), 1, 12);
  End;
  If (JobCur.Term >= 0) And Terms[JobCur.Term].Used Then
  Begin
    Terms[JobCur.Term].Busy := True;
    If JobCur.Lbl <> '' Then TermWriteLn(JobCur.Term, JobCur.Lbl);
  End;
  If JobCur.Dir <> '' Then GoDir(JobCur.Dir);
  PL := @JobOutF;
  H := PL^;
  Dummy := SetStdHandle(-11, H);
  Dummy := SetStdHandle(-12, H);
  Res[0] := 0; Res[1] := 0;
  ArgSet(JobCur.Prog, JobCur.Args);
  JobT0 := KTicks;
  R := DosExecPgm(LongInt(@FailBuf), 64, 2, LongInt(@ArgBuf), 0, LongInt(@Res), Z(JobCur.Prog));
  Dummy := SetStdHandle(-11, 0);
  Dummy := SetStdHandle(-12, 0);
  GoDir(WorkDir);
  If R <> 0 Then
  Begin
    Close(JobOutF);
    If IOResult <> 0 Then ;
    If (JobCur.Term >= 0) And Terms[JobCur.Term].Used Then
    Begin
      TermWriteLn(JobCur.Term, L2('Impossible de lancer ', 'Cannot start ') + JobCur.Prog + ' (' + L2('erreur ', 'error ') + IStr(R) + ').');
      Terms[JobCur.Term].Busy := False;
    End;
    StatusMsg := L2('Impossible de lancer ', 'Cannot start ') + NameOf(JobCur.Prog);
    { les travaux qui suivent dependent souvent de celui-ci }
    NJobs := 0;
    Exit;
  End;
  JobPid := Res[0];
  JobBusy := True;
  JobStart := True;
  If Not TestMode Then Dummy := WinStartTimer(Hab, Client, 7, 150);
End;

{ lire la suite du fichier de sortie ; vers le terminal et l'analyse }
Procedure JobReadMore;
Var Got, K, C : LongInt;
Begin
  Assign(JobRdF, JobOutN);
  {$I-} Reset(JobRdF, 1); {$I+}
  If IOResult <> 0 Then Exit;
  {$I-} Seek(JobRdF, JobRdPos); {$I+}
  If IOResult = 0 Then
  Begin
    Repeat
      Got := 0;
      {$I-} BlockRead(JobRdF, RdBuf, SizeOf(RdBuf), Got); {$I+}
      If IOResult <> 0 Then Got := 0;
      For K := 0 To Got - 1 Do
      Begin
        C := RdBuf[K];
        If (JobCur.Term >= 0) And Terms[JobCur.Term].Used Then TermByte(JobCur.Term, C, False);
        If C = 10 Then
        Begin
          If JobCur.Parse Then
            If ParseDiag(JobLine) Then ;
          JobLine := '';
        End
        Else If (C <> 13) And (Length(JobLine) < 255) Then JobLine := JobLine + Chr(C);
      End;
      JobRdPos := JobRdPos + Got;
    Until Got < SizeOf(RdBuf);
  End;
  Close(JobRdF);
  If IOResult <> 0 Then ;
End;

Procedure JobPoll;
Var Res : Array[0..1] Of LongInt; Pid, R : LongInt;
Begin
  If Not JobBusy Then
  Begin
    If NJobs > 0 Then
      If JobStart Then ;
    Exit;
  End;
  Res[0] := 0; Res[1] := 0; Pid := 0;
  R := DosWaitChild(0, 1, LongInt(@Res), LongInt(@Pid), JobPid);
  If (R = 129) And Not (JobKilled And (KTicks - JobKillT > 3000)) Then
  Begin
    JobReadMore;
    RedrawPanel;
    Exit;
  End;
  If R <> 0 Then Res[1] := -1;
  JobExit := Res[1];
  Close(JobOutF);
  If IOResult <> 0 Then ;
  JobReadMore;
  If JobLine <> '' Then
  Begin
    If JobCur.Parse Then
      If ParseDiag(JobLine) Then ;
    JobLine := '';
  End;
  JobBusy := False;
  If (JobCur.Term >= 0) And Terms[JobCur.Term].Used Then Terms[JobCur.Term].Busy := False;
  JobDone;
  { JobDone peut deja avoir lance le travail suivant (GitRun...) }
  If JobBusy Then Exit;
  If NJobs > 0 Then
  Begin
    If JobStart Then ;
  End
  Else If Not TestMode Then Dummy := WinStopTimer(Hab, Client, 7);
End;

{ attendre la fin des travaux (essais, sans fenetre) }
Procedure JobWaitAll;
Var N : LongInt;
Begin
  N := 0;
  Repeat
    JobPoll;
    If JobBusy Then Dummy := DosSleep(50);
    Inc(N);
  Until (Not JobBusy And (NJobs = 0)) Or (N > 6000);
End;

Procedure TermKillJob(T : LongInt);
Begin
  If JobBusy And (JobCur.Term = T) And Not JobKilled Then
  Begin
    JobKilled := True;
    JobKillT := KTicks;
    Dummy := DosKillProcess(1, JobPid);
  End;
End;

{ le texte de toute la sortie du dernier travail (pour l'analyse) }
Function JobOutOpen : Boolean;
Begin
  JobOutOpen := ROpen(JobOutN);
End;

{ terminal des taches (le reutiliser s'il existe et ne travaille pas) }
Function TaskTerm(Title : String) : LongInt;
Var K, T : LongInt;
Begin
  T := -1;
  For K := 0 To MAXTERM - 1 Do
    If Terms[K].Used And (Terms[K].Kind = TK_TASK) And Not Terms[K].Busy Then T := K;
  If T < 0 Then T := NewTerm(TK_TASK, Title, '')
  Else
  Begin
    Terms[T].Title := Title;
    TermWriteLn(T, '');
  End;
  If T >= 0 Then CurTerm := T;
  { une tache montre le terminal (pas les commandes Git) }
  If (T >= 0) And (Title <> 'Git') Then
  Begin
    PanelOn := True;
    PanTab := PN_TERMINAL;
  End;
  TaskTerm := T;
End;

{ ==================================================================== }
{ Executer dans une session OS/2 en fenetre (avec pause de fin)          }
{ ==================================================================== }

Var
  RunSes : LongInt;
  ShieldOk : Boolean;

Procedure RunInSession(Exe, Args, Dir, Title : String; Pause : Boolean);
Var Rc, S, Hc : LongInt; Res : Array[0..1] Of LongInt; Cmd, Bat, Line : String; BatF : Text;
Begin
  If TestMode Then Exit;
  Dummy := WinUpdateWindow(Client);
  Res[0] := 0; Res[1] := 0;
  Line := Exe;
  If Pos(' ', Line) > 0 Then Line := '"' + Line + '"';
  If Args <> '' Then Line := Line + ' ' + Args;
  If Pause Then
  Begin
    Cmd := CmdExe;
    Bat := TmpDir + 'VSCRUN.CMD';
    Assign(BatF, Bat);
    {$I-} Rewrite(BatF); {$I+}
    If IOResult = 0 Then
    Begin
      WriteLn(BatF, '@ECHO OFF');
      WriteLn(BatF, Line);
      WriteLn(BatF, 'ECHO.');
      WriteLn(BatF, 'PAUSE');
      Close(BatF);
      ArgSet(Cmd, '/C ' + Bat);
    End
    Else ArgSet(Cmd, '/C ' + Line);
  End
  Else
  Begin
    Cmd := Exe;
    ArgSet(Exe, Args);
  End;
  S := KSes(4, Z(Title), 0);
  If S < 0 Then
  Begin
    ShowMsg(L2('Trop de sessions : fermez un programme.', 'Too many sessions: close a program.'), PRODUCT, MB_OK Or MB_WARNING);
    Exit;
  End;
  If Dir <> '' Then GoDir(Dir);
  Dummy := KSes(12, S, 0);
  Rc := DosExecPgm(LongInt(@FailBuf), 64, 4, LongInt(@ArgBuf), 0, LongInt(@Res), Z(Cmd));
  GoDir(WorkDir);
  If Rc <> 0 Then
  Begin
    Dummy := KSes(12, -1, 0);
    Dummy := KSes(17, S, 0);
    ShowMsg(L2('Impossible de lancer ', 'Cannot start ') + Exe + ' (' + IStr(Rc) + ').', PRODUCT, MB_OK Or MB_ERROR);
    Exit;
  End;
  If Not ShieldOk Then
  Begin
    Dummy := WinInitShield(Hab, Hmq);
    ShieldOk := True;
  End;
  Hc := 0;
  If WinCreateConsole(HWND_DESKTOP, Z(Title), 1 Or 2 Or (S Shl 8), LongInt(@Hc)) <> 0 Then
    Dummy := KSes(3, S, 0);
  RunSes := S;
  Dummy := WinStartTimer(Hab, Client, 8, 500);
End;

Procedure RunPoll;
Var Info : Array[0..7] Of LongInt;
Begin
  If (RunSes >= 0) And (KSes(18, RunSes, LongInt(@Info)) = 1) Then Exit;
  Dummy := WinStopTimer(Hab, Client, 8);
  If RunSes < 0 Then Exit;
  RunSes := -1;
  Dummy := WinSetActiveWindow(HWND_DESKTOP, Frame);
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
  Dummy := WinInvalidateRect(Frame, 0, 1);
  StatusMsg := L2('Programme termin'#130'.', 'Program finished.');
  RedrawStatus;
End;

{ ==================================================================== }
{ Executer le fichier actif (Ctrl+F5 / F5) : outil selon le langage     }
{ ==================================================================== }
{ Rend la ligne de commande (Prog, Args) qui compile ou interprete le
  fichier N, et Exe : le programme produit a executer ensuite ('' : rien
  a executer apres, l'outil fait tout). }
Function ToolFor(N : String; Var Prog, Args, Exe : String; Var Interp : Boolean) : Boolean;
Var E, Q, Base : String;
Begin
  ToolFor := False;
  E := ExtOf(N);
  Q := N;
  If Pos(' ', Q) > 0 Then Q := '"' + Q + '"';
  Base := ChangeExt(N, '.EXE');
  Exe := Base;
  Interp := False;
  Prog := ''; Args := '';
  If E = '.CS' Then Begin Prog := 'CSC.EXE'; Args := '/nologo /fullpaths /out:' + Base + ' ' + Q; End
  Else If (E = '.CPP') Or (E = '.CC') Or (E = '.CXX') Or (E = '.C') Then
  Begin Prog := 'CPPC.EXE'; Args := '/NOLOGO /FULLPATHS /T:OS2 /O:' + Base + ' ' + Q; End
  Else If (E = '.PAS') Or (E = '.PP') Or (E = '.DPR') Or (E = '.LPR') Then
  Begin Prog := 'OS2PC.EXE'; Args := '-w ' + Q + ' ' + Base; End
  Else If (E = '.MOD') Or (E = '.MI') Then
  Begin Prog := 'MODULA2C.EXE'; Args := '/NOLOGO /FULLPATHS /T:OS2 /O:' + Base + ' ' + Q; End
  Else If (E = '.ADB') Or (E = '.ADA') Then
  Begin Prog := 'ADAC.EXE'; Args := '/NOLOGO /FULLPATHS /T:OS2 /O:' + Base + ' ' + Q; End
  Else If (E = '.OBN') Or (E = '.OB2') Or (E = '.OBERON') Then
  Begin Prog := 'OBERONC.EXE'; Args := '/NOLOGO /FULLPATHS /T:OS2 /O:' + Base + ' ' + Q; End
  Else If (E = '.F') Or (E = '.FOR') Or (E = '.F77') Or (E = '.FTN') Then
  Begin Prog := 'F77C.EXE'; Args := '/NOLOGO /FULLPATHS /T:OS2 /O:' + Base + ' ' + Q; End
  Else If (E = '.F90') Or (E = '.F95') Then
  Begin Prog := 'F77C.EXE'; Args := '/NOLOGO /FULLPATHS /FREE /T:OS2 /O:' + Base + ' ' + Q; End
  Else If (E = '.CBL') Or (E = '.COB') Then
  Begin Prog := 'COBOLC.EXE'; Args := '/NOLOGO /FULLPATHS /T:OS2 /O:' + Base + ' ' + Q; End
  Else If (E = '.PY') Or (E = '.PYW') Then
  Begin Prog := 'PYTHON3.EXE'; Args := Q; Interp := True; End
  Else If (E = '.JS') Or (E = '.MJS') Or (E = '.CJS') Then
  Begin Prog := 'NODE.EXE'; Args := Q; Interp := True; End
  { extensions os2zero.typescript, .ruby, .rust, .pl1 : compilateurs natifs ;
    .perl et .php : interpretes (Zero Perl, PHP du Serveur Web) }
  Else If (E = '.TS') Or (E = '.MTS') Or (E = '.CTS') Then
  Begin Prog := 'TSC.EXE'; Args := '--platform os2 /O:' + Base + ' ' + Q; End
  Else If (E = '.RB') Or (E = '.RBW') Then
  Begin Prog := 'RUBYC.EXE'; Args := '/NOLOGO /FULLPATHS /T:OS2 /O:' + Base + ' ' + Q; End
  Else If E = '.RS' Then
  Begin Prog := 'RUSTC.EXE'; Args := '/NOLOGO /FULLPATHS /T:OS2 /O:' + Base + ' ' + Q; End
  Else If (E = '.PLI') Or (E = '.PL1') Then
  Begin Prog := 'PL1C.EXE'; Args := '/NOLOGO /FULLPATHS /T:OS2 /O:' + Base + ' ' + Q; End
  Else If (E = '.PL') Or (E = '.T') Then
  Begin Prog := 'PERL.EXE'; Args := Q; Interp := True; End
  Else If (E = '.PHP') Or (E = '.PHTML') Or (E = '.PHP3') Or (E = '.PHP4') Or (E = '.PHP5') Then
  Begin Prog := 'WEBSRV.EXE'; Args := '/PSP ' + Q; Interp := True; End
  Else If (E = '.BAS') Then
  Begin
    If ToolPath('QBASIC.EXE') <> '' Then Begin Prog := 'QBASIC.EXE'; Args := '/RUN ' + Q; End
    Else Begin Prog := 'GWBASIC.EXE'; Args := Q; End;
    Interp := True;
  End
  Else If (E = '.REX') Or (E = '.REXX') Or (E = '.ERX') Then
  Begin Prog := 'PMREXX.EXE'; Args := Q; Interp := True; End
  Else If (E = '.CMD') Or (E = '.BAT') Then
  Begin Prog := 'CMD.EXE'; Args := '/C ' + Q; Interp := True; End
  Else Exit;
  If Interp Then Exe := '';
  ToolFor := True;
End;


{ ==================================================================== }
{ Controle de code source : Zero Git (GIT.EXE)                          }
{ ==================================================================== }
{ git status --porcelain -b donne la branche et les fichiers ; X (index)
  et Y (copie de travail) : M modifie, A ajoute, D supprime, R renomme,
  ?? non suivi (U dans la vue, comme VS Code). }

Type
  TScm = Record
    Path : String[120];                { relatif, separateur / }
    X, Y : Char;
  End;

Var
  Scm : Array[0..MAXSCM - 1] Of TScm;
  NScm : LongInt;
  ScmRoot : String;                    { racine du depot ('' : pas de depot) }
  ScmBranch : String[60];
  ScmAhead, ScmBehind : LongInt;
  ScmNoGit, ScmNoRepo, ScmChecked : Boolean;
  ScmMsg : TField;
  ScmSel, ScmTop : LongInt;
  ScmVisR : LongInt;                   { lignes visibles de la liste (Page prec. / suiv.) }
  ScmRows : Array[0..MAXSCM * 2 + 3] Of LongInt;   { -1 titre Indexees, -2 titre Modifications ; >=0 : Scm[i] (+10000 : indexe) }
  NScmRows : LongInt;
  ScmStagedOpen, ScmChangesOpen : Boolean;
  Branches : Array[0..39] Of String[60];
  NBranches : LongInt;
  GitExe : String;
  GitOut : String;                     { derniere ligne utile d'une commande Git }
  PendDiffN : String;                  { fichier en attente de "git show" }
  PendDiffStaged : Boolean;
  PendDiffStep : LongInt;
  DiffHeadN, DiffIdxN : String;

Function GitFound : Boolean;
Begin
  If GitExe = '' Then GitExe := ToolPath('GIT.EXE');
  GitFound := GitExe <> '';
End;

{ dossier .git au-dessus de D ('' : aucun) }
Function FindRepo(D : String) : String;
Var K : LongInt;
Begin
  FindRepo := '';
  D := AddSlash(D);
  K := 0;
  While (D <> '') And (K < 12) Do
  Begin
    If IsDir(D + '.git') Then
    Begin
      FindRepo := D;
      Exit;
    End;
    If Length(D) <= 3 Then Exit;
    D := AddSlash(DirOf(Copy(D, 1, Length(D) - 1)));
    Inc(K);
  End;
End;

Function ScmIsStaged(K : LongInt) : Boolean;
Begin
  ScmIsStaged := (Scm[K].X In ['M', 'A', 'D', 'R', 'C']);
End;

Function ScmIsChanged(K : LongInt) : Boolean;
Begin
  ScmIsChanged := (Scm[K].Y In ['M', 'D']) Or (Scm[K].X = '?');
End;

Procedure ScmRowsBuild;
Var K : LongInt;
Begin
  NScmRows := 0;
  { indexees }
  For K := 0 To NScm - 1 Do
    If ScmIsStaged(K) Then
    Begin
      If NScmRows = 0 Then
      Begin
        ScmRows[0] := -1;
        NScmRows := 1;
      End;
      If ScmStagedOpen Then
      Begin
        ScmRows[NScmRows] := K + 10000;
        Inc(NScmRows);
      End;
    End;
  ScmRows[NScmRows] := -2;
  Inc(NScmRows);
  If ScmChangesOpen Then
    For K := 0 To NScm - 1 Do
      If ScmIsChanged(K) Then
      Begin
        ScmRows[NScmRows] := K;
        Inc(NScmRows);
      End;
  If ScmSel >= NScmRows Then ScmSel := NScmRows - 1;
End;

Function ScmCount(Staged : Boolean) : LongInt;
Var K, N : LongInt;
Begin
  N := 0;
  For K := 0 To NScm - 1 Do
    If Staged And ScmIsStaged(K) Then Inc(N)
    Else If Not Staged And ScmIsChanged(K) Then Inc(N);
  ScmCount := N;
End;

{ nombre au debut de S }
Function LeadNum(S : String) : LongInt;
Var K : LongInt;
Begin
  K := 1;
  While (K <= Length(S)) And IsDigit(S[K]) Do Inc(K);
  LeadNum := StrToInt(Copy(S, 1, K - 1), 0);
End;

{ lire la sortie de git status --porcelain -b (fichier JobOutN) }
Procedure ScmParseStatus;
Var S, P : String; K : LongInt;
Begin
  NScm := 0;
  ScmAhead := 0; ScmBehind := 0;
  If Not JobOutOpen Then Exit;
  While RLine(S, 255) Do
  Begin
    If Copy(S, 1, 3) = '## ' Then
    Begin
      P := Copy(S, 4, 255);
      If Copy(P, 1, 16) = 'No commits yet o' Then P := Copy(P, 19, 255);
      If Copy(P, 1, 23) = 'Initial commit on ' Then P := Copy(P, 19, 255);
      K := Pos('...', P);
      If K > 0 Then
      Begin
        If Pos('ahead ', P) > 0 Then ScmAhead := LeadNum(Copy(P, Pos('ahead ', P) + 6, 9));
        If Pos('behind ', P) > 0 Then ScmBehind := LeadNum(Copy(P, Pos('behind ', P) + 7, 9));
        P := Copy(P, 1, K - 1);
      End;
      K := Pos(' ', P);
      If K > 0 Then P := Copy(P, 1, K - 1);
      If P = 'HEAD' Then P := 'HEAD (d'#130'tach'#130')';
      ScmBranch := Copy(P, 1, 60);
      Continue;
    End;
    If (Length(S) < 4) Or (NScm >= MAXSCM) Then Continue;
    Scm[NScm].X := S[1];
    Scm[NScm].Y := S[2];
    P := Copy(S, 4, 255);
    K := Pos(' -> ', P);
    If K > 0 Then P := Copy(P, K + 4, 255);
    If (Length(P) >= 2) And (P[1] = '"') Then P := Copy(P, 2, Length(P) - 2);
    { un dossier non suivi ("dir/") : garde tel quel }
    Scm[NScm].Path := P;
    Inc(NScm);
  End;
  RClose;
  ScmRowsBuild;
End;

{ lettre Git d'un fichier (pour l'explorateur) }
Function GitLetter(N : String) : Char;
Var K : LongInt; R : String;
Begin
  GitLetter := ' ';
  If (ScmRoot = '') Or (NScm = 0) Then Exit;
  R := RelTo(N, ScmRoot);
  For K := 1 To Length(R) Do If R[K] = '\' Then R[K] := '/';
  For K := 0 To NScm - 1 Do
    If SameName(Scm[K].Path, R) Or ((Scm[K].Path[Length(Scm[K].Path)] = '/') And
       SameName(Copy(R, 1, Length(Scm[K].Path)), Scm[K].Path)) Then
    Begin
      If Scm[K].X = '?' Then GitLetter := 'U'
      Else If Scm[K].Y <> ' ' Then GitLetter := Scm[K].Y
      Else GitLetter := Scm[K].X;
      Exit;
    End;
End;

Procedure ExplGitLetters;
Var K : LongInt;
Begin
  For K := 0 To NNodes - 1 Do
    If Not Nodes[K].IsDir Then Nodes[K].Git := GitLetter(NodePath(K)) Else Nodes[K].Git := ' ';
End;

{ racine du depot de l'espace de travail }
Procedure ScmFindRoot;
Begin
  ScmRoot := '';
  If NRoots > 0 Then ScmRoot := FindRepo(Roots[0]);
  ScmNoRepo := ScmRoot = '';
End;

{ git [args] dans le depot ; Purpose : JP_GIT (montre dans le terminal
  Git), JP_GITQ (silencieux) ... }
Procedure GitRun(Args : String; Purpose : LongInt; Data : String);
Var T : LongInt; D : String;
Begin
  If Not GitFound Then
  Begin
    ScmNoGit := True;
    StatusMsg := L2('GIT.EXE introuvable : contr'#147'le de code source indisponible', 'GIT.EXE not found: source control unavailable');
    Exit;
  End;
  D := ScmRoot;
  If D = '' Then If NRoots > 0 Then D := Roots[0] Else D := WorkDir;
  T := -1;
  If Purpose = JP_GIT Then
  Begin
    T := TaskTerm('Git');
    If T >= 0 Then Terms[T].Title := 'Git';
  End;
  JobQueue(GitExe, Args, D, Purpose, T, '> git ' + Args, Data, False);
  JobPoll;
End;

Procedure ScmRefresh;
Begin
  ScmChecked := True;
  ScmFindRoot;
  If Not GitFound Then
  Begin
    ScmNoGit := True;
    NScm := 0;
    ScmRowsBuild;
    Exit;
  End;
  If ScmRoot = '' Then
  Begin
    NScm := 0;
    ScmBranch := '';
    ScmRowsBuild;
    ExplGitLetters;
    Exit;
  End;
  GitRun('status --porcelain -b', JP_GITST, '');
End;

{ texte entre guillemets pour la ligne de commande }
Function Quote(S : String) : String;
Begin
  If (Pos(' ', S) > 0) Or (S = '') Then Quote := '"' + Replace(S, '"', '\"') + '"' Else Quote := S;
End;

{ commande Git de l'utilisateur, puis etat }
Procedure GitCmd(Args : String);
Begin
  GitRun(Args, JP_GIT, '');
  GitRun('status --porcelain -b', JP_GITST, '');
End;

Procedure GitStage(K : LongInt);
Begin
  GitCmd('add -- ' + Quote(Scm[K].Path));
End;

Procedure GitUnstage(K : LongInt);
Begin
  GitCmd('restore --staged -- ' + Quote(Scm[K].Path));
End;

Procedure GitDiscard(K : LongInt);
Var N : String;
Begin
  If Scm[K].X = '?' Then
  Begin
    N := ScmRoot + Replace(Scm[K].Path, '/', '\');
    If AskBox(L2('Supprimer le fichier non suivi ', 'Delete untracked file ') + Scm[K].Path + ' ?', PRODUCT,
              MB_YESNO Or MB_WARNING) <> MBID_YES Then Exit;
    Dummy := DosDelete(Z(N));
    ScmRefresh;
    Exit;
  End;
  If AskBox(L2('Abandonner les modifications de ', 'Discard changes in ') + Scm[K].Path + ' ?', PRODUCT,
            MB_YESNO Or MB_WARNING) <> MBID_YES Then Exit;
  GitCmd('restore -- ' + Quote(Scm[K].Path));
End;

{ [user] name et email dans le fichier de configuration N }
Procedure IdentScan(N : String; Var HasName, HasMail : Boolean);
Var S, T : String; InUser : Boolean;
Begin
  If Not FileExists(N) Then Exit;
  If Not ROpen(N) Then Exit;
  InUser := False;
  While RLine(S, 250) Do
  Begin
    T := LowStr(Trim(S));
    If (T <> '') And (T[1] = '[') Then InUser := Copy(T, 1, 6) = '[user]'
    Else If InUser Then
    Begin
      T := Replace(T, ' ', '');
      If (Copy(T, 1, 5) = 'name=') And (Length(T) > 5) Then HasName := True;
      If (Copy(T, 1, 6) = 'email=') And (Length(T) > 6) Then HasMail := True;
    End;
  End;
  RClose;
End;

{ identite de l'auteur connue de Git (depot, %HOME%\.gitconfig, C:\ ou D:\) ? }
Function GitIdentOk : Boolean;
Var HasName, HasMail : Boolean; H : String;
Begin
  HasName := GetEnv('GIT_AUTHOR_NAME') <> '';
  HasMail := (GetEnv('GIT_AUTHOR_EMAIL') <> '') Or (GetEnv('EMAIL') <> '');
  If ScmRoot <> '' Then IdentScan(ScmRoot + '.git\config', HasName, HasMail);
  H := GetEnv('HOME');
  If H <> '' Then IdentScan(AddSlash(H) + '.gitconfig', HasName, HasMail);
  IdentScan('C:\.gitconfig', HasName, HasMail);
  IdentScan('D:\.gitconfig', HasName, HasMail);
  GitIdentOk := HasName And HasMail;
End;

Var
  IdentName, PendCommit : String;      { identite demandee avant une validation }

Procedure GitCommit;
Var M : String;
Begin
  M := Trim(ScmMsg.S);
  If M = '' Then
  Begin
    ShowMsg(L2('Entrez un message de validation.', 'Please enter a commit message.'), PRODUCT, MB_OK Or MB_INFORMATION);
    Exit;
  End;
  { rien d'indexe : tout indexer (comme VS Code, git.enableSmartCommit) }
  If ScmCount(True) = 0 Then
  Begin
    If ScmCount(False) = 0 Then
    Begin
      ShowMsg(L2('Aucune modification '#133' valider.', 'There are no changes to commit.'), PRODUCT, MB_OK Or MB_INFORMATION);
      Exit;
    End;
    GitRun('add -A', JP_GIT, '');
  End;
  GitRun('commit -m ' + Quote(M), JP_GIT, '');
  GitRun('status --porcelain -b', JP_GITST, '');
  ScmMsg.S := ''; ScmMsg.Cur := 0;
End;


{ ==================================================================== }
{ Comparaison : documents de diff (cote a cote ou en ligne)             }
{ ==================================================================== }
{ Un document DK_DIFF garde deux lignes par rangee (gauche, droite) et
  le genre de chaque rangee dans DiffMem : 0 egales, 1 supprimee, 2
  ajoutee, 3 modifiee (les deux). Lecture seule. }

Var DiffInline : Boolean;

Function DiffKind(W, R : LongInt) : LongInt;
Begin
  If (Docs[W].DiffMem = 0) Or (R < 0) Or (R >= Docs[W].DiffRows) Then DiffKind := 0
  Else DiffKind := RdB(Docs[W].DiffMem + R);
End;

{ document de diff a partir des documents A et B (deja charges) }
Function MakeDiffDoc(WA, WB : LongInt; LName, RName, Cap, RFile : String) : LongInt;
Var W, K, R, I, J, NR, Del0, Del1, Add0, Add1 : LongInt; Ad, De : LongInt;
Begin
  MakeDiffDoc := -1;
  DiffDocs(WA, WB);
  W := NewDocOf(DK_DIFF, MaxI(512, NDRow * 2 + 16));
  If W < 0 Then Exit;
  If DosAllocMem(LongInt(@Docs[W].DiffMem), NDRow + 16, $13) <> 0 Then Docs[W].DiffMem := 0;
  UndoOff := True;
  NR := 0;
  K := 0;
  While K < NDRow Do
  Begin
    If DRK[K] = 0 Then
    Begin
      If DocIns(W, Docs[W].NLines, GetLine(WA, DRA[K])) Then ;
      If DocIns(W, Docs[W].NLines, GetLine(WB, DRB[K])) Then ;
      If Docs[W].DiffMem <> 0 Then WrB(Docs[W].DiffMem + NR, 0);
      Inc(NR);
      Inc(K);
      Continue;
    End;
    { bloc de suppressions puis d'ajouts : apparies en "modifiees" }
    Del0 := K;
    While (K < NDRow) And (DRK[K] = 1) Do Inc(K);
    Del1 := K;
    Add0 := K;
    While (K < NDRow) And (DRK[K] = 2) Do Inc(K);
    Add1 := K;
    I := Del0; J := Add0;
    While (I < Del1) Or (J < Add1) Do
    Begin
      If I < Del1 Then
      Begin
        If DocIns(W, Docs[W].NLines, GetLine(WA, DRA[I])) Then ;
      End
      Else If DocIns(W, Docs[W].NLines, '') Then ;
      If J < Add1 Then
      Begin
        If DocIns(W, Docs[W].NLines, GetLine(WB, DRB[J])) Then ;
      End
      Else If DocIns(W, Docs[W].NLines, '') Then ;
      If Docs[W].DiffMem <> 0 Then
      Begin
        If (I < Del1) And (J < Add1) Then R := 3 Else If I < Del1 Then R := 1 Else R := 2;
        WrB(Docs[W].DiffMem + NR, R);
      End;
      Inc(NR);
      Inc(I); Inc(J);
    End;
  End;
  If Docs[W].NLines = 0 Then
  Begin
    If DocIns(W, 0, '') Then ;
    If DocIns(W, 1, '') Then ;
  End;
  UndoOff := False;
  Docs[W].DiffRows := NR;
  Docs[W].DiffL := Copy(LName, 1, 80);
  Docs[W].DiffR := Copy(RName, 1, 80);
  Docs[W].Caption := Copy(Cap, 1, 60);
  Docs[W].FileName := RFile;
  Docs[W].ReadOnly := True;
  Docs[W].Lang := LangOfName(RFile);
  Docs[W].Modified := False;
  DiffCount(Ad, De);
  Docs[W].Untitled := Ad * 10000 + De;
  MakeDiffDoc := W;
End;

{ charger un fichier dans un document cache (non montre) }
Function LoadHidden(N : String) : LongInt;
Var W : LongInt;
Begin
  LoadHidden := -1;
  W := NewDocOf(DK_TEXT, MaxI(512, FileSizeOf(N) Div 20 + 256));
  If W < 0 Then Exit;
  If (N = '') Or Not FileExists(N) Or Not LoadFile(W, N) Then
  Begin
    { fichier absent : document vide }
    If Docs[W].NLines = 0 Then If DocIns(W, 0, '') Then ;
  End;
  Docs[W].FileName := N;
  LoadHidden := W;
End;

{ comparer deux fichiers (code -d, Comparer avec la selection) }
Function DiffFiles(A, B, Cap : String) : LongInt;
Var WA, WB, W : LongInt;
Begin
  DiffFiles := -1;
  WA := LoadHidden(A);
  If WA < 0 Then Exit;
  WB := LoadHidden(B);
  If WB < 0 Then
  Begin
    FreeDocNow(WA);
    Exit;
  End;
  If Cap = '' Then Cap := NameOf(A) + ' '#26' ' + NameOf(B);
  W := MakeDiffDoc(WA, WB, A, B, Cap, B);
  FreeDocNow(WA);
  FreeDocNow(WB);
  DiffFiles := W;
End;

{ ==================================================================== }
{ Fusion a trois voies (code -m)                                        }
{ ==================================================================== }

{ fusionner Base, A (actuel) et B (entrant) dans RFile ; rend le nombre
  de conflits ou -1 }
Function MergeFiles(A, B, Base, RFile : String) : LongInt;
Var WA, WB, WBase, WR, C : LongInt;
Begin
  MergeFiles := -1;
  WA := LoadHidden(A);
  WB := LoadHidden(B);
  WBase := LoadHidden(Base);
  WR := NewDocOf(DK_TEXT, MaxI(512, Docs[WA].NLines + Docs[WB].NLines + 64));
  If (WA < 0) Or (WB < 0) Or (WBase < 0) Or (WR < 0) Then Exit;
  UndoOff := True;
  C := Merge3(WBase, WA, WB, WR, NameOf(A), NameOf(B));
  UndoOff := False;
  If Docs[WR].NLines = 0 Then If DocIns(WR, 0, '') Then ;
  Docs[WR].Enc := Docs[WA].Enc;
  Docs[WR].Eol := Docs[WA].Eol;
  Docs[WR].UseTabs := Docs[WA].UseTabs;
  If RFile <> '' Then If SaveFile(WR, RFile) Then ;
  FreeDocNow(WA); FreeDocNow(WB); FreeDocNow(WBase); FreeDocNow(WR);
  MergeFiles := C;
End;


{ ==================================================================== }
{ Parametres (settings.json de l'utilisateur et de l'espace de travail) }
{ ==================================================================== }

Var
  WsSetN : String;                     { fichier des parametres de l'espace de travail ('' : aucun) }
  SetErr : String;                     { erreur de lecture d'un fichier de parametres }
  SetSaveFolder : Boolean;

Procedure SetDefaults;
Begin
  SetTabSize := 4; SetInsertSpaces := True; SetWordWrap := False; SetFontSize := 14;
  SetEol := EL_CRLF; SetEnc := EN_UTF8; SetAutoSave := False; SetAutoSaveMode := 'off';
  SetAutoDelay := 1000; SetLineNumbers := True; SetMinimap := False; SetRenderWs := False;
  SetFilesExclude := '**/.git,**/.svn,**/.hg,**/CVS,**/.DS_Store,**/Thumbs.db';
  SetSearchExclude := '**/node_modules,**/bower_components,**/*.code-search';
  SetTermCwd := ''; SetTermShell := '';
  SetTrimWs := False; SetFinalNl := False; SetGitEnabled := True; SetConfirmDelete := True;
  SetFormatOnSave := False; SetWelcome := True;
  SetTheme := 'OS/2 Warp';
  { clavardage : ZeroCode, puis deux services externes appeles par ZeroCode }
  Chats[0].Name := 'ZeroCode'; Chats[0].Prov := ''; Chats[0].Model := ''; Chats[0].Url := '';
  Chats[1].Name := 'OpenAI'; Chats[1].Prov := 'openai'; Chats[1].Model := ''; Chats[1].Url := '';
  Chats[2].Name := 'Anthropic'; Chats[2].Prov := 'anthropic'; Chats[2].Model := ''; Chats[2].Url := '';
  ChatMode := CHM_ASK;
  ChatAttach := True;
End;

{ objet ("motif": true, ...) -> liste "motif,motif" }
Function GlobsOf(O : LongInt) : String;
Var C : LongInt; R : String;
Begin
  R := '';
  If O >= 0 Then
  Begin
    If JN[O].Kind = 0 Then
    Begin
      C := JN[O].First;
      While C >= 0 Do
      Begin
        If (JN[C].Kind = 4) And (JN[C].Val = 'true') Then
        Begin
          If R <> '' Then R := R + ',';
          R := R + JN[C].Key;
        End;
        C := JN[C].Next;
      End;
    End
    Else If JN[O].Kind = 2 Then R := JN[O].Val;
  End;
  GlobsOf := R;
End;

{ fusion d'objets de motifs (comme VS Code) : les motifs "true" de O
  s'ajoutent a la liste Cur, les motifs "false" en sont retires }
Function GlobsMerge(Cur : String; O : LongInt) : String;
Var C : LongInt; R, P, Q : String;
Begin
  If (O < 0) Or (JN[O].Kind <> 0) Then
  Begin
    GlobsMerge := GlobsOf(O);
    Exit;
  End;
  R := Cur;
  C := JN[O].First;
  While C >= 0 Do
  Begin
    If JN[C].Kind = 4 Then
    Begin
      { retirer le motif s'il y est deja }
      Q := '';
      P := R + ',';
      While Pos(',', P) > 0 Do
      Begin
        If (Copy(P, 1, Pos(',', P) - 1) <> '') And (UpStr(Copy(P, 1, Pos(',', P) - 1)) <> UpStr(JN[C].Key)) Then
        Begin
          If Q <> '' Then Q := Q + ',';
          Q := Q + Copy(P, 1, Pos(',', P) - 1);
        End;
        P := Copy(P, Pos(',', P) + 1, 255);
      End;
      R := Q;
      If JN[C].Val = 'true' Then
      Begin
        If R <> '' Then R := R + ',';
        R := R + JN[C].Key;
      End;
    End;
    C := JN[C].Next;
  End;
  GlobsMerge := R;
End;

{ appliquer un objet de parametres (racine R de JN) }
{ parametres du clavardage : zerocode.chat1.name, .provider, .model,
  .url (onglets 1 a 3), zerocode.mode, zerocode.attachActiveFile }
Procedure ChApplySettings(R : LongInt);
Var C, K : LongInt; B, S : String;
Begin
  For K := 0 To CHATN - 1 Do
  Begin
    B := 'zerocode.chat' + IStr(K + 1) + '.';
    C := JSetting(R, B + 'name');
    If (C >= 0) And (Trim(JN[C].Val) <> '') Then Chats[K].Name := Copy(Trim(JN[C].Val), 1, 24);
    C := JSetting(R, B + 'provider');
    If C >= 0 Then Chats[K].Prov := Copy(LowStr(Trim(JN[C].Val)), 1, 16);
    C := JSetting(R, B + 'model');
    If C >= 0 Then Chats[K].Model := Copy(Trim(JN[C].Val), 1, 60);
    C := JSetting(R, B + 'url');
    If C >= 0 Then Chats[K].Url := Copy(Trim(JN[C].Val), 1, 120);
  End;
  C := JSetting(R, 'zerocode.mode');
  If C >= 0 Then
  Begin
    S := LowStr(JN[C].Val);
    If S = 'agent' Then ChatMode := CHM_AGENT
    Else If S = 'chat' Then ChatMode := CHM_CHAT
    Else ChatMode := CHM_ASK;
  End;
  C := JSetting(R, 'zerocode.attachActiveFile');
  If (C >= 0) And (JN[C].Kind = 4) Then ChatAttach := JN[C].Val = 'true';
End;

Procedure ApplySettingsObj(R : LongInt);
Var C : LongInt; S : String;
Begin
  If R < 0 Then Exit;
  ChApplySettings(R);
  C := JSetting(R, 'editor.tabSize');
  If (C >= 0) And (JN[C].Kind = 3) Then SetTabSize := MaxI(1, MinI(16, StrToInt(JN[C].Val, 4)));
  C := JSetting(R, 'editor.insertSpaces');
  If (C >= 0) And (JN[C].Kind = 4) Then SetInsertSpaces := JN[C].Val = 'true';
  C := JSetting(R, 'editor.wordWrap');
  If C >= 0 Then SetWordWrap := (JN[C].Val <> 'off') And (JN[C].Val <> 'false');
  C := JSetting(R, 'editor.fontSize');
  If (C >= 0) And (JN[C].Kind = 3) Then SetFontSize := MaxI(6, MinI(40, StrToInt(JN[C].Val, 14)));
  C := JSetting(R, 'files.eol');
  If C >= 0 Then
  Begin
    S := JN[C].Val;
    If S = #10 Then SetEol := EL_LF Else If S = #13#10 Then SetEol := EL_CRLF Else SetEol := EL_CRLF;
  End;
  C := JSetting(R, 'files.encoding');
  If C >= 0 Then
  Begin
    S := LowStr(JN[C].Val);
    If S = 'utf8bom' Then SetEnc := EN_UTF8BOM
    Else If (S = 'cp850') Or (S = 'ibm850') Then SetEnc := EN_CP850
    Else SetEnc := EN_UTF8;
  End;
  C := JSetting(R, 'files.autoSave');
  If C >= 0 Then
  Begin
    SetAutoSaveMode := Copy(JN[C].Val, 1, 20);
    SetAutoSave := SetAutoSaveMode <> 'off';
  End;
  C := JSetting(R, 'files.autoSaveDelay');
  If (C >= 0) And (JN[C].Kind = 3) Then SetAutoDelay := MaxI(100, StrToInt(JN[C].Val, 1000));
  C := JSetting(R, 'editor.lineNumbers');
  If C >= 0 Then SetLineNumbers := JN[C].Val <> 'off';
  C := JSetting(R, 'editor.minimap.enabled');
  If (C >= 0) And (JN[C].Kind = 4) Then SetMinimap := JN[C].Val = 'true';
  C := JSetting(R, 'editor.renderWhitespace');
  If C >= 0 Then SetRenderWs := (JN[C].Val = 'all') Or (JN[C].Val = 'boundary') Or (JN[C].Val = 'selection') Or (JN[C].Val = 'trailing');
  C := JSetting(R, 'files.exclude');
  If C >= 0 Then SetFilesExclude := GlobsMerge(SetFilesExclude, C);
  C := JSetting(R, 'search.exclude');
  If C >= 0 Then SetSearchExclude := GlobsMerge(SetSearchExclude, C);
  C := JSetting(R, 'terminal.integrated.cwd');
  If C >= 0 Then SetTermCwd := JN[C].Val;
  C := JSetting(R, 'files.trimTrailingWhitespace');
  If (C >= 0) And (JN[C].Kind = 4) Then SetTrimWs := JN[C].Val = 'true';
  C := JSetting(R, 'files.insertFinalNewline');
  If (C >= 0) And (JN[C].Kind = 4) Then SetFinalNl := JN[C].Val = 'true';
  C := JSetting(R, 'git.enabled');
  If (C >= 0) And (JN[C].Kind = 4) Then SetGitEnabled := JN[C].Val = 'true';
  C := JSetting(R, 'explorer.confirmDelete');
  If (C >= 0) And (JN[C].Kind = 4) Then SetConfirmDelete := JN[C].Val = 'true';
  C := JSetting(R, 'workbench.startupEditor');
  If C >= 0 Then SetWelcome := JN[C].Val <> 'none';
  C := JSetting(R, 'workbench.colorTheme');
  If C >= 0 Then SetTheme := Copy(JN[C].Val, 1, 40);
End;

{ lire un fichier de parametres ; Faux (SetErr) s'il est mal forme }
Function ApplySettingsFile(N : String) : Boolean;
Var R : LongInt;
Begin
  ApplySettingsFile := True;
  If (N = '') Or Not FileExists(N) Then Exit;
  R := JsonParseFile(N);
  If R < 0 Then
  Begin
    SetErr := NameOf(N) + ' : ' + JErr;
    ApplySettingsFile := False;
    Exit;
  End;
  ApplySettingsObj(R);
End;

{ fichier de configuration du dossier : .vscode\NOM.json ou NOM8.JSN }
Function WsConfFile(Root, Long, Short : String) : String;
Begin
  WsConfFile := '';
  If Root = '' Then Exit;
  Root := AddSlash(Root);
  If FileExists(Root + '.vscode\' + Long) Then WsConfFile := Root + '.vscode\' + Long
  Else If FileExists(Root + Short) Then WsConfFile := Root + Short;
End;

{ zoom de l'editeur d'apres editor.fontSize et Ctrl+= / Ctrl+- }
Procedure ApplyZoom;
Var L : LongInt;
Begin
  L := SetZoom;
  If SetFontSize >= 20 Then L := L + 2 Else If SetFontSize >= 16 Then L := L + 1;
  If L < 0 Then L := 0;
  If L > 3 Then L := 3;
  Case L Of
    0 : Begin ZW := 8; ZH := 16; End;
    1 : Begin ZW := 10; ZH := 20; End;
    2 : Begin ZW := 12; ZH := 24; End;
  Else
    Begin ZW := 14; ZH := 28; End;
  End;
End;

Procedure LoadAllSettings;
Var K : LongInt;
Begin
  SetErr := '';
  SetDefaults;
  If ApplySettingsFile(UserSetN) Then ;
  { parametres du fichier .code-workspace }
  If WsFile <> '' Then
  Begin
    K := JsonParseFile(WsFile);
    If K >= 0 Then ApplySettingsObj(JGet(K, 'settings'));
  End;
  WsSetN := '';
  If NRoots > 0 Then
  Begin
    WsSetN := WsConfFile(Roots[0], 'settings.json', 'SETTINGS.JSN');
    If ApplySettingsFile(WsSetN) Then ;
  End;
  ApplyZoom;
  WFilesOk := False;
End;

{ ==================================================================== }
{ Etat (CODE.INI) : recents, fenetre, disposition                       }
{ ==================================================================== }

Procedure IniLoad;
Var F : Text; S, K, V : String; P, I : LongInt;
Begin
  Assign(F, IniN);
  {$I-} Reset(F); {$I+}
  If IOResult <> 0 Then Exit;
  While Not Eof(F) Do
  Begin
    ReadLn(F, S);
    P := Pos('=', S);
    If P = 0 Then Continue;
    K := UpStr(Trim(Copy(S, 1, P - 1)));
    V := Trim(Copy(S, P + 1, 255));
    If (Copy(K, 1, 4) = 'RECF') Then
    Begin
      I := StrToInt(Copy(K, 5, 3), 0);
      If (I >= 1) And (I <= MAXREC) Then RecFiles[I] := V;
    End
    Else If (Copy(K, 1, 4) = 'RECD') Then
    Begin
      I := StrToInt(Copy(K, 5, 3), 0);
      If (I >= 1) And (I <= MAXREC) Then RecDirs[I] := V;
    End
    Else If K = 'WINX' Then WinPosX := StrToInt(V, -1)
    Else If K = 'WINY' Then WinPosY := StrToInt(V, -1)
    Else If K = 'WINW' Then WinPosW := StrToInt(V, 0)
    Else If K = 'WINH' Then WinPosH := StrToInt(V, 0)
    Else If K = 'SIDEW' Then SideW := MaxI(120, MinI(400, StrToInt(V, 200)))
    Else If K = 'PANH' Then PanH := MaxI(60, MinI(400, StrToInt(V, 140)))
    Else If K = 'ZOOM' Then SetZoom := MaxI(-1, MinI(3, StrToInt(V, 0)))
    Else If K = 'DIFFINLINE' Then DiffInline := V = '1'
    Else If K = 'MINIMAP' Then MiniOn := V = '1'
    Else If K = 'CHATON' Then ChatOn := V = '1'
    Else If K = 'CHATW' Then ChatW := MaxI(0, MinI(2000, StrToInt(V, 0)))
    Else If K = 'CHATTAB' Then ChatTab := MaxI(0, MinI(CHATN - 1, StrToInt(V, 0)))
    Else If K = 'CHATMAX' Then ChatMax := V = '1'
    Else If Copy(K, 1, 4) = 'EXT.' Then
    Begin
      { extension desactivee par sa page de details : Ext.os2zero.ruby=0 }
      I := ExtIndex(Copy(K, 5, 40));
      If I >= 0 Then ExtOff[I] := V = '0';
    End
    Else If Copy(K, 1, 5) = 'CHSES' Then
    Begin
      I := StrToInt(Copy(K, 6, 2), 0);
      If (I >= 1) And (I <= CHATN) Then Chats[I - 1].SesId := Copy(V, 1, 12);
    End
    Else If Copy(K, 1, 5) = 'CHTIT' Then
    Begin
      I := StrToInt(Copy(K, 6, 2), 0);
      If (I >= 1) And (I <= CHATN) Then Chats[I - 1].Title := Copy(V, 1, 60);
    End;
  End;
  Close(F);
  If IOResult <> 0 Then ;
End;

Procedure IniSave;
Var F : Text; K : LongInt;
Begin
  If TestMode Or (IniN = '') Then Exit;
  Assign(F, IniN);
  {$I-} Rewrite(F); {$I+}
  If IOResult <> 0 Then Exit;
  WriteLn(F, '; ' + PRODUCT + ' : etat de la session');
  WriteLn(F, 'WinX=', WinPosX);
  WriteLn(F, 'WinY=', WinPosY);
  WriteLn(F, 'WinW=', WinPosW);
  WriteLn(F, 'WinH=', WinPosH);
  WriteLn(F, 'SideW=', SideW);
  WriteLn(F, 'PanH=', PanH);
  WriteLn(F, 'Zoom=', SetZoom);
  WriteLn(F, 'DiffInline=', Ord(DiffInline));
  WriteLn(F, 'Minimap=', Ord(MiniOn));
  WriteLn(F, 'ChatOn=', Ord(ChatOn));
  WriteLn(F, 'ChatW=', ChatW);
  WriteLn(F, 'ChatTab=', ChatTab);
  WriteLn(F, 'ChatMax=', Ord(ChatMax));
  For K := 1 To CHATN Do
    If Chats[K - 1].SesId <> '' Then
    Begin
      WriteLn(F, 'ChSes', K, '=', Chats[K - 1].SesId);
      WriteLn(F, 'ChTit', K, '=', Chats[K - 1].Title);
    End;
  For K := 0 To NEXT - 1 Do
    If ExtOff[K] Then WriteLn(F, 'Ext.', ExtIds[K], '=0');
  For K := 1 To MAXREC Do
    If RecFiles[K] <> '' Then WriteLn(F, 'RecF', K, '=', RecFiles[K]);
  For K := 1 To MAXREC Do
    If RecDirs[K] <> '' Then WriteLn(F, 'RecD', K, '=', RecDirs[K]);
  Close(F);
  If IOResult <> 0 Then ;
End;

{ ==================================================================== }
{ Variables de VS Code dans tasks.json et launch.json                   }
{ ==================================================================== }

Function ExpandVars(S : String) : String;
Var W, P, Q : LongInt; F, R, V : String;
Begin
  If Pos('${', S) = 0 Then
  Begin
    ExpandVars := S;
    Exit;
  End;
  W := ActEdit;
  If W >= 0 Then F := Docs[W].FileName Else F := '';
  R := '';
  If NRoots > 0 Then R := Copy(Roots[0], 1, Length(Roots[0]) - Ord(Length(Roots[0]) > 3));
  Repeat
    P := Pos('${', S);
    If P = 0 Then Break;
    Q := PosFrom('}', S, P);
    If Q = 0 Then Break;
    V := Copy(S, P + 2, Q - P - 2);
    If (V = 'workspaceFolder') Or (V = 'workspaceRoot') Then V := R
    Else If V = 'workspaceFolderBasename' Then V := NameOf(R)
    Else If V = 'file' Then V := F
    Else If V = 'fileBasename' Then V := NameOf(F)
    Else If V = 'fileBasenameNoExtension' Then V := NameOf(NoExt(F))
    Else If V = 'fileDirname' Then V := Copy(DirOf(F), 1, Length(DirOf(F)) - Ord(Length(DirOf(F)) > 3))
    Else If V = 'fileExtname' Then V := LowStr(ExtOf(F))
    Else If V = 'relativeFile' Then V := Replace(RelPath(F), '/', '\')
    Else If V = 'relativeFileDirname' Then V := Replace(RelPath(DirOf(F)), '/', '\')
    Else If V = 'cwd' Then V := Copy(WorkDir, 1, Length(WorkDir) - Ord(Length(WorkDir) > 3))
    Else If V = 'lineNumber' Then
    Begin
      If W >= 0 Then V := IStr(Docs[W].CY + 1) Else V := '1';
    End
    Else If V = 'pathSeparator' Then V := '\'
    Else If V = 'execPath' Then V := ExeDir + 'CODE.EXE'
    Else If V = 'userHome' Then V := 'C:'
    Else If Copy(V, 1, 4) = 'env:' Then V := GetEnv(Copy(V, 5, 255))
    Else V := '';
    S := Copy(S, 1, P - 1) + V + Copy(S, Q + 1, 255);
  Until False;
  ExpandVars := S;
End;

{ ==================================================================== }
{ Taches (tasks.json) et configurations de lancement (launch.json)      }
{ ==================================================================== }

Type
  TTask = Record
    Lbl : String[60];
    Kind : String[10];                 { shell, process }
    Cmd : String[120];
    Args : String;
    Cwd : String[120];
    Group : String[10];                { build, test, '' }
    IsDef : Boolean;
    Parse : Boolean;
    Deps : String[120];
  End;
  TLaunch = Record
    Name : String[60];
    Prog : String[120];
    Args : String;
    Cwd : String[120];
    PreTask : String[60];
  End;

Var
  Tasks : Array[0..MAXTASK - 1] Of TTask;
  NTasks : LongInt;
  TasksN : String;
  Launches : Array[0..MAXLAUNCH - 1] Of TLaunch;
  NLaunches : LongInt;
  LaunchN : String;
  TaskErr : String;

Procedure LoadTasks;
Var R, A, T, C, G, K : LongInt; S : String;
Begin
  NTasks := 0;
  TaskErr := '';
  TasksN := '';
  If NRoots = 0 Then Exit;
  TasksN := WsConfFile(Roots[0], 'tasks.json', 'TASKS.JSN');
  If TasksN = '' Then Exit;
  R := JsonParseFile(TasksN);
  If R < 0 Then
  Begin
    TaskErr := NameOf(TasksN) + ' : ' + JErr;
    Exit;
  End;
  A := JGet(R, 'tasks');
  For K := 0 To JCount(A) - 1 Do
  Begin
    If NTasks >= MAXTASK Then Break;
    T := JItem(A, K);
    If (T < 0) Or (JN[T].Kind <> 0) Then Continue;
    Tasks[NTasks].Lbl := JStr(T, 'label', JStr(T, 'taskName', 'tache ' + IStr(K + 1)));
    Tasks[NTasks].Kind := LowStr(JStr(T, 'type', 'shell'));
    Tasks[NTasks].Cmd := JStr(T, 'command', '');
    Tasks[NTasks].Args := JJoin(JGet(T, 'args'), True);
    Tasks[NTasks].Cwd := JStr(JGet(T, 'options'), 'cwd', '');
    G := JGet(T, 'group');
    Tasks[NTasks].Group := '';
    Tasks[NTasks].IsDef := False;
    If G >= 0 Then
    Begin
      If JN[G].Kind = 2 Then Tasks[NTasks].Group := Copy(JN[G].Val, 1, 10)
      Else If JN[G].Kind = 0 Then
      Begin
        Tasks[NTasks].Group := Copy(JStr(G, 'kind', ''), 1, 10);
        Tasks[NTasks].IsDef := JBool(G, 'isDefault', False);
      End;
    End;
    C := JGet(T, 'problemMatcher');
    Tasks[NTasks].Parse := (C >= 0) And Not ((JN[C].Kind = 1) And (JN[C].First < 0));
    S := JJoin(JGet(T, 'dependsOn'), False);
    Tasks[NTasks].Deps := Copy(S, 1, 120);
    Inc(NTasks);
  End;
End;

Procedure LoadLaunch;
Var R, A, T, K : LongInt;
Begin
  NLaunches := 0;
  LaunchN := '';
  If NRoots = 0 Then Exit;
  LaunchN := WsConfFile(Roots[0], 'launch.json', 'LAUNCH.JSN');
  If LaunchN = '' Then Exit;
  R := JsonParseFile(LaunchN);
  If R < 0 Then
  Begin
    TaskErr := NameOf(LaunchN) + ' : ' + JErr;
    Exit;
  End;
  A := JGet(R, 'configurations');
  For K := 0 To JCount(A) - 1 Do
  Begin
    If NLaunches >= MAXLAUNCH Then Break;
    T := JItem(A, K);
    If (T < 0) Or (JN[T].Kind <> 0) Then Continue;
    Launches[NLaunches].Name := JStr(T, 'name', 'Lancement ' + IStr(K + 1));
    Launches[NLaunches].Prog := JStr(T, 'program', '');
    Launches[NLaunches].Args := JJoin(JGet(T, 'args'), True);
    Launches[NLaunches].Cwd := JStr(T, 'cwd', '');
    Launches[NLaunches].PreTask := JStr(T, 'preLaunchTask', '');
    Inc(NLaunches);
  End;
End;

Function TaskIndex(L : String) : LongInt;
Var K : LongInt;
Begin
  TaskIndex := -1;
  For K := 0 To NTasks - 1 Do
    If Tasks[K].Lbl = L Then
    Begin
      TaskIndex := K;
      Exit;
    End;
End;

{ tache de compilation par defaut (-1 : aucune) }
Function DefaultBuildTask : LongInt;
Var K, R : LongInt;
Begin
  R := -1;
  For K := NTasks - 1 DownTo 0 Do
    If Tasks[K].Group = 'build' Then
    Begin
      If (R < 0) Or Tasks[K].IsDef Then R := K;
    End;
  For K := 0 To NTasks - 1 Do
    If (Tasks[K].Group = 'build') And Tasks[K].IsDef Then R := K;
  DefaultBuildTask := R;
End;

{ ligne de commande d'une tache : Prog et Args }
Procedure TaskCmdLine(K : LongInt; Var Prog, Args, Dir : String);
Var C, P : String;
Begin
  C := ExpandVars(Tasks[K].Cmd);
  Args := ExpandVars(Tasks[K].Args);
  Dir := ExpandVars(Tasks[K].Cwd);
  If Dir = '' Then If NRoots > 0 Then Dir := Roots[0] Else Dir := WorkDir;
  If Tasks[K].Kind = 'process' Then
  Begin
    Prog := C;
    If (Pos('\', Prog) = 0) And (Pos(':', Prog) = 0) Then
    Begin
      If ExtOf(Prog) = '' Then Prog := Prog + '.EXE';
      P := ToolPath(Prog);
      If P <> '' Then Prog := P;
    End;
  End
  Else
  Begin
    { shell : CMD /C "commande arguments" }
    Prog := CmdExe;
    If Args <> '' Then C := C + ' ' + Args;
    Args := '/C ' + C;
  End;
End;

Procedure RunTask(K : LongInt);
Var T, J : LongInt; Prog, Args, Dir, D : String;
Begin
  If (K < 0) Or (K >= NTasks) Then Exit;
  T := TaskTerm(L2('T'#131'che - ', 'Task - ') + Tasks[K].Lbl);
  { dependances d'abord (dependsOn) }
  D := Tasks[K].Deps;
  While D <> '' Do
  Begin
    J := Pos(' ', D);
    If J = 0 Then J := Length(D) + 1;
    J := TaskIndex(Trim(Copy(D, 1, J - 1)));
    If (J >= 0) And (J <> K) Then
    Begin
      TaskCmdLine(J, Prog, Args, Dir);
      JobQueue(Prog, Args, Dir, JP_TASK, T, '> ' + L2('Ex'#130'cution de la t'#131'che : ', 'Executing task: ') + Tasks[J].Lbl + ' <', Tasks[J].Lbl, Tasks[J].Parse);
    End;
    J := Pos(' ', D);
    If J = 0 Then D := '' Else D := Trim(Copy(D, J + 1, 255));
  End;
  TaskCmdLine(K, Prog, Args, Dir);
  JobQueue(Prog, Args, Dir, JP_TASK, T, '> ' + L2('Ex'#130'cution de la t'#131'che : ', 'Executing task: ') + Tasks[K].Cmd + ' ' + ExpandVars(Tasks[K].Args) + ' <', Tasks[K].Lbl, Tasks[K].Parse);
  JobPoll;
End;

{ ecrire un tasks.json de base pour le fichier actif (Configurer la tache
  de generation par defaut) ; rend le nom du fichier ecrit }
Function WriteDefaultTasks : String;
Var F : Text; D, N, Prog, Args, Exe, Tool : String; W : LongInt; Interp : Boolean;
Begin
  WriteDefaultTasks := '';
  If NRoots = 0 Then Exit;
  D := Roots[0];
  W := ActEdit;
  Tool := 'CMD'; Args := '"/C", "ECHO Rien a construire"';
  If (W >= 0) And (Docs[W].FileName <> '') Then
    If ToolFor(Docs[W].FileName, Prog, Args, Exe, Interp) Then
    Begin
      Tool := NoExt(Prog);
      Args := '"' + Replace(Replace(Args, '\', '\\'), '"', '\"') + '"';
      Args := Replace(Args, ' ', '", "');
      Args := Replace(Args, Replace(Exe, '\', '\\'), '${fileDirname}\\${fileBasenameNoExtension}.exe');
      Args := Replace(Args, Replace(Docs[W].FileName, '\', '\\'), '${file}');
    End;
  { .vscode\tasks.json si le dossier accepte les noms longs, sinon TASKS.JSN }
  N := '';
  If Not IsDir(D + '.vscode') Then Dummy := DosCreateDir(Z(D + '.vscode'), 0);
  If IsDir(D + '.vscode') And DirWritable(D + '.vscode\') Then N := D + '.vscode\tasks.json'
  Else N := D + 'TASKS.JSN';
  Assign(F, N);
  {$I-} Rewrite(F); {$I+}
  If IOResult <> 0 Then Exit;
  WriteLn(F, '{');
  WriteLn(F, '    // Voir https://go.microsoft.com/fwlink/?LinkId=733558');
  WriteLn(F, '    // pour la documentation du format tasks.json');
  WriteLn(F, '    "version": "2.0.0",');
  WriteLn(F, '    "tasks": [');
  WriteLn(F, '        {');
  WriteLn(F, '            "label": "Construire",');
  WriteLn(F, '            "type": "process",');
  WriteLn(F, '            "command": "', Tool, '",');
  WriteLn(F, '            "args": [', Args, '],');
  WriteLn(F, '            "options": { "cwd": "${fileDirname}" },');
  WriteLn(F, '            "group": { "kind": "build", "isDefault": true },');
  WriteLn(F, '            "problemMatcher": ["$msCompile"]');
  WriteLn(F, '        }');
  WriteLn(F, '    ]');
  WriteLn(F, '}');
  Close(F);
  If IOResult <> 0 Then Exit;
  WriteDefaultTasks := N;
End;

{ ==================================================================== }
{ Dossiers et espaces de travail                                        }
{ ==================================================================== }

Procedure WorkspaceChanged;
Begin
  LoadAllSettings;
  LoadTasks;
  LoadLaunch;
  ExplReload;
  WFilesOk := False;
  NScm := 0; ScmBranch := '';
  If Not TestMode Then ScmRefresh;
  If NRoots > 0 Then
  Begin
    WorkDir := Roots[0];
    GoDir(WorkDir);
  End;
  UpdateTitle;
End;

Procedure AddRoot(D, Name : String);
Var K : LongInt;
Begin
  D := AddSlash(FullPath(D));
  For K := 0 To NRoots - 1 Do If SameName(Roots[K], D) Then Exit;
  If NRoots >= MAXROOT Then Exit;
  Roots[NRoots] := D;
  If Name = '' Then
  Begin
    Name := NameOf(Copy(D, 1, Length(D) - 1));
    If Name = '' Then Name := D;
  End;
  RootName[NRoots] := Copy(Name, 1, 60);
  Inc(NRoots);
End;

Procedure OpenFolder(D : String);
Begin
  NRoots := 0;
  WsFile := '';
  AddRoot(D, '');
  If Not TestMode Then AddRecentDir(Roots[0]);
  WorkspaceChanged;
End;

{ ouvrir un fichier .code-workspace : dossiers (chemins relatifs au
  fichier) et parametres }
Function OpenWorkspace(N : String) : Boolean;
Var R, A, K, T : LongInt; P, B : String;
Begin
  OpenWorkspace := False;
  N := FullPath(N);
  R := JsonParseFile(N);
  If R < 0 Then
  Begin
    ShowMsg(NameOf(N) + ' : ' + JErr, PRODUCT, MB_OK Or MB_ERROR);
    Exit;
  End;
  A := JGet(R, 'folders');
  NRoots := 0;
  B := DirOf(N);
  For K := 0 To JCount(A) - 1 Do
  Begin
    T := JItem(A, K);
    P := Replace(JStr(T, 'path', ''), '/', '\');
    If P = '' Then Continue;
    If Not ((Length(P) >= 2) And (P[2] = ':')) And (P[1] <> '\') Then P := B + P;
    AddRoot(P, JStr(T, 'name', ''));
  End;
  WsFile := N;
  If Not TestMode Then AddRecentDir(N);
  WorkspaceChanged;
  OpenWorkspace := True;
End;

{ enregistrer l'espace de travail dans N }
Function SaveWorkspace(N : String) : Boolean;
Var F : Text; K : LongInt; P, B : String;
Begin
  SaveWorkspace := False;
  Assign(F, N);
  {$I-} Rewrite(F); {$I+}
  If IOResult <> 0 Then Exit;
  B := DirOf(FullPath(N));
  WriteLn(F, '{');
  WriteLn(F, '    "folders": [');
  For K := 0 To NRoots - 1 Do
  Begin
    P := RelTo(Roots[K], B);
    If SameName(Roots[K], B) Then P := '.';
    If (Length(P) > 1) And (P[Length(P)] = '\') Then Delete(P, Length(P), 1);
    P := Replace(P, '\', '/');
    Write(F, '        { "path": "', P, '" }');
    If K < NRoots - 1 Then WriteLn(F, ',') Else WriteLn(F);
  End;
  WriteLn(F, '    ],');
  WriteLn(F, '    "settings": {}');
  WriteLn(F, '}');
  Close(F);
  If IOResult <> 0 Then Exit;
  WsFile := FullPath(N);
  SaveWorkspace := True;
End;


{ ==================================================================== }
{ Ligne de commande (memes options que "code" de VS Code)               }
{ ==================================================================== }

Const
  MAXCLI = 32;

Var
  CliTok : Array[0..63] Of String;     { mots de la ligne de commande }
  NCliTok : LongInt;
  CliFiles : Array[0..MAXCLI - 1] Of String;
  CliLine, CliCol : Array[0..MAXCLI - 1] Of LongInt;
  NCliFiles : LongInt;
  CliDirs : Array[0..MAXCLI - 1] Of String;
  NCliDirs : LongInt;
  CliAdd : Array[0..MAXCLI - 1] Of String;
  NCliAdd : LongInt;
  CliDiffA, CliDiffB : String;
  CliMerge : Array[0..3] Of String;
  CliHelp, CliVersion, CliStatus, CliListExt, CliShowVer, CliNew, CliReuse, CliWait, CliGoto, CliStdin : Boolean;
  CliTest, CliChild, CliDiff, CliMergeOn, CliVerbose, CliDisableExt : Boolean;
  CliInstall, CliUninstall, CliLocale, CliUserData, CliExtDir, CliProfile, CliCategory : String;
  CliWarn : Array[0..7] Of String;
  NCliWarn : LongInt;
  CliErr : String;
  CliStdinFile : String;
  CliCwd : String;                     { repertoire courant de l'appelant (relance) }

{ decouper la ligne en mots (guillemets : un mot avec ses blancs) }
Procedure CliSplit(S : String);
Var K : LongInt; Q : Boolean; W : String; Any : Boolean;
Begin
  NCliTok := 0;
  W := ''; Q := False; Any := False;
  For K := 1 To Length(S) Do
  Begin
    If S[K] = '"' Then
    Begin
      Q := Not Q;
      Any := True;
    End
    Else If ((S[K] = ' ') Or (S[K] = #9)) And Not Q Then
    Begin
      If (W <> '') Or Any Then
      Begin
        If NCliTok < 64 Then
        Begin
          CliTok[NCliTok] := W;
          Inc(NCliTok);
        End;
        W := '';
        Any := False;
      End;
    End
    Else W := W + S[K];
  End;
  If ((W <> '') Or Any) And (NCliTok < 64) Then
  Begin
    CliTok[NCliTok] := W;
    Inc(NCliTok);
  End;
End;

{ chemin:ligne:colonne (--goto) }
Procedure SplitGoto(S : String; Var N : String; Var L, C : LongInt);
Var K, J : LongInt; A, B : String;
Begin
  N := S; L := 0; C := 0;
  K := Length(S);
  While (K > 0) And IsDigit(S[K]) Do Dec(K);
  If (K < 3) Or (K = Length(S)) Or (S[K] <> ':') Then Exit;
  A := Copy(S, K + 1, 9);
  J := K - 1;
  While (J > 0) And IsDigit(S[J]) Do Dec(J);
  If (J >= 3) And (J < K - 1) And (S[J] = ':') Then
  Begin
    B := Copy(S, J + 1, K - J - 1);
    N := Copy(S, 1, J - 1);
    L := StrToInt(B, 0);
    C := StrToInt(A, 0);
  End
  Else
  Begin
    N := Copy(S, 1, K - 1);
    L := StrToInt(A, 0);
  End;
End;

Function CliAbs(S : String) : String;
Begin
  S := Replace(S, '/', '\');
  If (CliCwd <> '') And Not ((Length(S) >= 2) And (S[2] = ':')) And ((S = '') Or (S[1] <> '\')) Then
    S := AddSlash(CliCwd) + S;
  If S = '' Then S := CliCwd;
  CliAbs := FullPath(S);
End;

Procedure CliWarnAdd(S : String);
Begin
  If NCliWarn < 8 Then
  Begin
    CliWarn[NCliWarn] := S;
    Inc(NCliWarn);
  End;
End;

{ analyser les mots CliTok[First..] ; Exists : verifier l'existence des
  chemins (faux pendant les essais) }
Procedure CliParse(First : LongInt; Exists : Boolean);
Var K, J, L, C : LongInt; A, O, V, N : String; Opt : Boolean;

  Function NextArg : String;
  Begin
    If K + 1 < NCliTok Then
    Begin
      Inc(K);
      NextArg := CliTok[K];
    End
    Else
    Begin
      CliErr := L2('Option ', 'Option ''') + O + L2(' : argument manquant', ''' requires an argument');
      NextArg := '';
    End;
  End;

  Procedure AddPath(P : String);
  Var Ln, Cl : LongInt; Nm : String;
  Begin
    Ln := 0; Cl := 0;
    If CliGoto Then SplitGoto(P, Nm, Ln, Cl) Else Nm := P;
    Nm := CliAbs(Nm);
    If Exists And IsDir(Nm) Then
    Begin
      If NCliDirs < MAXCLI Then
      Begin
        CliDirs[NCliDirs] := Nm;
        Inc(NCliDirs);
      End;
    End
    Else If (Not Exists) And ((P = '.') Or (P = '..') Or (P[Length(P)] = '\') Or (P[Length(P)] = '/')) Then
    Begin
      If NCliDirs < MAXCLI Then
      Begin
        CliDirs[NCliDirs] := Nm;
        Inc(NCliDirs);
      End;
    End
    Else If NCliFiles < MAXCLI Then
    Begin
      CliFiles[NCliFiles] := Nm;
      CliLine[NCliFiles] := Ln;
      CliCol[NCliFiles] := Cl;
      Inc(NCliFiles);
    End;
  End;

Begin
  NCliFiles := 0; NCliDirs := 0; NCliAdd := 0; NCliWarn := 0; CliErr := '';
  CliHelp := False; CliVersion := False; CliStatus := False; CliListExt := False; CliShowVer := False;
  CliNew := False; CliReuse := False; CliWait := False; CliGoto := False; CliStdin := False; CliTest := False;
  CliChild := False; CliDiff := False; CliMergeOn := False; CliVerbose := False; CliDisableExt := False;
  CliInstall := ''; CliUninstall := ''; CliLocale := ''; CliUserData := ''; CliExtDir := ''; CliProfile := '';
  CliCategory := ''; CliStdinFile := '';
  CliDiffA := ''; CliDiffB := '';
  For J := 0 To 3 Do CliMerge[J] := '';
  { --goto s'applique a tous les fichiers : le voir d'abord }
  For K := First To NCliTok - 1 Do
    If (CliTok[K] = '-g') Or (CliTok[K] = '--goto') Or (UpStr(CliTok[K]) = '/G') Then CliGoto := True;
  K := First;
  While K < NCliTok Do
  Begin
    A := CliTok[K];
    Opt := (Length(A) >= 2) And (A[1] = '-');
    { options a la maniere d'OS/2 : /? /h /v /w /n /r /d /m /g /a /s /test }
    O := A;
    If (Length(A) >= 2) And (A[1] = '/') And (Pos('\', A) = 0) And (Pos('/', Copy(A, 2, 255)) = 0) And (Pos('.', A) = 0) Then
    Begin
      V := LowStr(Copy(A, 2, 255));
      If (V = '?') Or (V = 'h') Or (V = 'help') Then O := '--help'
      Else If (V = 'v') Or (V = 'version') Then O := '--version'
      Else If (V = 'w') Or (V = 'wait') Then O := '--wait'
      Else If (V = 'n') Then O := '--new-window'
      Else If (V = 'r') Then O := '--reuse-window'
      Else If (V = 'd') Or (V = 'diff') Then O := '--diff'
      Else If (V = 'm') Or (V = 'merge') Then O := '--merge'
      Else If (V = 'g') Or (V = 'goto') Then O := '--goto'
      Else If (V = 'a') Or (V = 'add') Then O := '--add'
      Else If (V = 's') Or (V = 'status') Then O := '--status'
      Else If V = 'test' Then O := '--test'
      Else O := '--' + V;
      Opt := True;
    End;
    If A = '-' Then
    Begin
      CliStdin := True;
      Inc(K);
      Continue;
    End;
    If Opt Then
    Begin
      { --option=valeur }
      V := '';
      J := Pos('=', O);
      If (J > 0) And (Copy(O, 1, 2) = '--') Then
      Begin
        V := Copy(O, J + 1, 255);
        O := Copy(O, 1, J - 1);
      End;
      If (O = '-h') Or (O = '--help') Then CliHelp := True
      Else If (O = '-v') Or (O = '--version') Then CliVersion := True
      Else If (O = '-s') Or (O = '--status') Then CliStatus := True
      Else If (O = '-n') Or (O = '--new-window') Then CliNew := True
      Else If (O = '-r') Or (O = '--reuse-window') Then CliReuse := True
      Else If (O = '-w') Or (O = '--wait') Then CliWait := True
      Else If (O = '-g') Or (O = '--goto') Then CliGoto := True
      Else If O = '--test' Then CliTest := True
      Else If O = '--vsc-child' Then CliChild := True
      Else If O = '--vsc-cwd' Then CliCwd := NextArg
      Else If O = '--vsc-stdin' Then CliStdinFile := NextArg
      Else If O = '--verbose' Then CliVerbose := True
      Else If O = '--list-extensions' Then CliListExt := True
      Else If O = '--show-versions' Then CliShowVer := True
      Else If O = '--disable-extensions' Then CliDisableExt := True
      Else If (O = '-d') Or (O = '--diff') Then
      Begin
        CliDiff := True;
        CliDiffA := CliAbs(NextArg);
        CliDiffB := CliAbs(NextArg);
      End
      Else If (O = '-m') Or (O = '--merge') Then
      Begin
        CliMergeOn := True;
        For J := 0 To 3 Do CliMerge[J] := CliAbs(NextArg);
      End
      Else If (O = '-a') Or (O = '--add') Then
      Begin
        N := CliAbs(NextArg);
        If NCliAdd < MAXCLI Then
        Begin
          CliAdd[NCliAdd] := N;
          Inc(NCliAdd);
        End;
      End
      Else If O = '--locale' Then Begin If V = '' Then V := NextArg; CliLocale := LowStr(V); End
      Else If O = '--user-data-dir' Then Begin If V = '' Then V := NextArg; CliUserData := CliAbs(V); End
      Else If O = '--extensions-dir' Then Begin If V = '' Then V := NextArg; CliExtDir := V; End
      Else If O = '--profile' Then Begin If V = '' Then V := NextArg; CliProfile := V; End
      Else If O = '--category' Then Begin If V = '' Then V := NextArg; CliCategory := V; End
      Else If O = '--install-extension' Then Begin If V = '' Then V := NextArg; CliInstall := V; End
      Else If O = '--uninstall-extension' Then Begin If V = '' Then V := NextArg; CliUninstall := V; End
      Else If O = '--disable-extension' Then
      Begin
        If V = '' Then V := NextArg;
        If ExtIndex(V) >= 0 Then ExtOffCli[ExtIndex(V)] := True
        Else CliWarnAdd(L2('Extension inconnue : ', 'Unknown extension: ') + V);
      End
      Else If (O = '--log') Or (O = '--sync') Or (O = '--inspect-extensions') Or
              (O = '--inspect-brk-extensions') Or (O = '--locate-extension') Or (O = '--enable-proposed-api') Or
              (O = '--folder-uri') Or (O = '--file-uri') Then
      Begin
        If (V = '') And (O <> '--inspect-extensions') Then V := NextArg;
        CliWarnAdd(L2('Option ignor'#130'e par ', 'Option ignored by ') + PRODUCT + ' : ' + O);
      End
      Else If (O = '--disable-gpu') Or (O = '--telemetry') Or (O = '--prof-startup') Or (O = '--disable-lcd-text') Or
              (O = '--max-memory') Or (O = '--disable-chromium-sandbox') Or (O = '--no-sandbox') Or
              (O = '--disable-workspace-trust') Or (O = '--transient') Or (O = '--add-mcp') Or (O = '--remove') Then
        CliWarnAdd(L2('Option ignor'#130'e par ', 'Option ignored by ') + PRODUCT + ' : ' + O)
      Else
        CliWarnAdd(L2('Avertissement : ''', 'Warning: ''') + Copy(A, 1, 40) +
                   L2(''' ne fait pas partie des options connues.', ''' is not in the list of known options.'));
      Inc(K);
      Continue;
    End;
    AddPath(A);
    Inc(K);
  End;
End;

{ texte d'aide de "code --help" (une ligne par appel de Put) }
Var
  HelpL : Array[0..63] Of String[90];
  NHelp : LongInt;

Procedure P(S : String);
Begin
  If NHelp < 64 Then
  Begin
    HelpL[NHelp] := S;
    Inc(NHelp);
  End;
End;

Procedure CliHelpText;
Begin
  NHelp := 0;
  P(PRODUCT + ' ' + VERSION);
  P('');
  If EnMode Then
  Begin
    P('Usage: code [options][paths...]');
    P('');
    P('To read from stdin, append ''-'' (e.g. ''dir | code -'')');
    P('');
    P('Options');
    P('  -d --diff <file> <file>           Compare two files with each other.');
    P('  -m --merge <path1> <path2> <base> <result> Perform a three-way merge.');
    P('  -a --add <folder>                 Add folder(s) to the last active window.');
    P('  -g --goto <file:line[:character]> Open a file at the path on the specified');
    P('                                    line and character position.');
    P('  -n --new-window                   Force to open a new window.');
    P('  -r --reuse-window                 Force to open a file or folder in an');
    P('                                    already opened window.');
    P('  -w --wait                         Wait for the files to be closed before');
    P('                                    returning.');
    P('  --locale <locale>                 The locale to use (e.g. en or fr).');
    P('  --user-data-dir <dir>             Specifies the directory that user data');
    P('                                    (settings, state) is kept in.');
    P('  --profile <profileName>           Opens the provided folder or workspace');
    P('                                    with the given profile.');
    P('  -h --help                         Print usage.');
    P('');
    P('Extensions Management');
    P('  --extensions-dir <dir>            Set the root path for extensions.');
    P('  --list-extensions                 List the installed extensions.');
    P('  --show-versions                   Show versions of installed extensions,');
    P('                                    when using --list-extensions.');
    P('  --category <category>             Filters installed extensions by category.');
    P('  --install-extension <ext-id|path> Installs or updates an extension.');
    P('  --uninstall-extension <ext-id>    Uninstalls an extension.');
    P('  --disable-extensions              Disable all installed extensions.');
    P('  --disable-extension <ext-id>      Disable the provided extension.');
    P('');
    P('Troubleshooting');
    P('  -v --version                      Print version.');
    P('  --verbose                         Print verbose output (implies --wait).');
    P('  -s --status                       Print process usage and diagnostics');
    P('                                    information.');
    P('');
    P('OS/2 style options are accepted too: /? /H /V /W /N /R /D /M /G /A /S.');
  End
  Else
  Begin
    P('Utilisation : code [options] [chemins...]');
    P('');
    P('Pour lire l''entr'#130'e standard, ajoutez ''-'' (ex. ''DIR | CODE -'')');
    P('');
    P('Options');
    P('  -d --diff <fichier> <fichier>     Compare deux fichiers.');
    P('  -m --merge <chemin1> <chemin2> <base> <r'#130'sultat>');
    P('                                    Fusion '#133' trois voies.');
    P('  -a --add <dossier>                Ajoute des dossiers '#133' la derni'#138're');
    P('                                    fen'#136'tre active.');
    P('  -g --goto <fichier:ligne[:car]>   Ouvre un fichier '#133' la ligne et '#133' la');
    P('                                    colonne indiqu'#130'es.');
    P('  -n --new-window                   Ouvre une nouvelle fen'#136'tre.');
    P('  -r --reuse-window                 Ouvre le fichier ou le dossier dans la');
    P('                                    fen'#136'tre d'#130'j'#133' ouverte.');
    P('  -w --wait                         Attend la fermeture des fichiers (de la');
    P('                                    fen'#136'tre) avant de rendre la main.');
    P('  --locale <langue>                 Langue de l''interface (fr ou en).');
    P('  --user-data-dir <dossier>         Dossier des donn'#130'es de l''utilisateur');
    P('                                    (CODEUSER.JSN, CODE.INI).');
    P('  --profile <nom>                   Ouvre avec le profil indiqu'#130'.');
    P('  -h --help                         Affiche cette aide.');
    P('');
    P('Gestion des extensions');
    P('  --extensions-dir <dossier>        Dossier des extensions.');
    P('  --list-extensions                 Liste les extensions install'#130'es.');
    P('  --show-versions                   Avec --list-extensions : les versions.');
    P('  --category <cat'#130'gorie>            Filtre les extensions par cat'#130'gorie.');
    P('  --install-extension <id|chemin>   Installe une extension.');
    P('  --uninstall-extension <id>        D'#130'sinstalle une extension.');
    P('  --disable-extensions              D'#130'sactive les extensions.');
    P('  --disable-extension <id>          D'#130'sactive une extension (session).');
    P('');
    P('D'#130'pannage');
    P('  -v --version                      Affiche la version.');
    P('  --verbose                         Sortie d'#130'taill'#130'e (implique --wait).');
    P('  -s --status                       Affiche l'''#130'tat et des diagnostics.');
    P('');
    P('Les options '#133' la mani'#138're d''OS/2 sont aussi accept'#130'es :');
    P('  /? /H /V /W /N /R /D /M /G /A /S (ex. CODE /W LISEZMOI.MD).');
  End;
End;


{ ==================================================================== }
{ Fenetre deja ouverte (--reuse-window) : memoire partagee              }
{ ==================================================================== }
{ \SHAREMEM\VSCODE.IPC (64 Ko) : 0 'VSCI', 4 poignee du cadre de la
  derniere fenetre active, 8 poignee de sa zone client, 12 longueur des
  demandes, 16.. demandes (lignes "F chemin", "G chemin|ligne|colonne",
  "O dossier", "A dossier", "D a|b", "W espace.code-workspace", "N"). }

Const
  IPCSIZE = 65536;

Var
  IpcMem : LongInt;

Function IpcOpen(Create : Boolean) : Boolean;
Var R : LongInt;
Begin
  IpcOpen := False;
  If IpcMem <> 0 Then
  Begin
    IpcOpen := True;
    Exit;
  End;
  R := DosGetNamedSharedMem(LongInt(@IpcMem), Z('\SHAREMEM\VSCODE.IPC'), 3);
  If (R <> 0) Or (IpcMem = 0) Then
  Begin
    IpcMem := 0;
    If Not Create Then Exit;
    R := DosAllocSharedMem(LongInt(@IpcMem), Z('\SHAREMEM\VSCODE.IPC'), IPCSIZE, $13);
    If (R <> 0) Or (IpcMem = 0) Then
    Begin
      IpcMem := 0;
      Exit;
    End;
    WrL(IpcMem, 0); WrL(IpcMem + 4, 0); WrL(IpcMem + 8, 0); WrL(IpcMem + 12, 0);
  End;
  IpcOpen := True;
End;

{ cette fenetre devient la "derniere active" }
Procedure IpcRegister;
Begin
  If Not IpcOpen(True) Then Exit;
  WrL(IpcMem, $49435356);
  WrL(IpcMem + 4, Frame);
  WrL(IpcMem + 8, Client);
End;

Procedure IpcUnregister;
Begin
  If IpcMem = 0 Then Exit;
  If RdL(IpcMem + 4) = Frame Then
  Begin
    WrL(IpcMem + 4, 0);
    WrL(IpcMem + 8, 0);
  End;
End;

{ une fenetre ouverte existe-t-elle ? (poignee de la zone client) }
Function IpcTarget : LongInt;
Var H : LongInt;
Begin
  IpcTarget := 0;
  If Not IpcOpen(False) Then Exit;
  If RdL(IpcMem) <> $49435356 Then Exit;
  H := RdL(IpcMem + 8);
  If (H <> 0) And (WinIsWindow(0, H) <> 0) Then IpcTarget := H;
End;

Procedure IpcAdd(S : String);
Var L, K : LongInt;
Begin
  L := RdL(IpcMem + 12);
  If L + Length(S) + 2 >= IPCSIZE - 16 Then Exit;
  For K := 1 To Length(S) Do WrB(IpcMem + 16 + L + K - 1, Ord(S[K]));
  L := L + Length(S);
  WrB(IpcMem + 16 + L, 10);
  WrL(IpcMem + 12, L + 1);
End;


{ ==================================================================== }
{ Journal du canal Sortie                                               }
{ ==================================================================== }

Var
  OutLog : Array[0..MAXLOG - 1] Of String[120];
  NOutLog, OutTop : LongInt;

Procedure OutAdd(S : String);
Var K : LongInt;
Begin
  If NOutLog >= MAXLOG Then
  Begin
    For K := 0 To MAXLOG - 2 Do OutLog[K] := OutLog[K + 1];
    NOutLog := MAXLOG - 1;
  End;
  OutLog[NOutLog] := Copy(S, 1, 120);
  Inc(NOutLog);
  OutTop := -1;
End;

{ ==================================================================== }
{ Champs de saisie dessines (entree rapide, recherche, message Git)     }
{ ==================================================================== }

Procedure FieldDraw(Hps, X1, Y1, X2 : LongInt; Var F : TField; Focused : Boolean; Hint : String);
Var N, Off, X : LongInt; S : String;
Begin
  FillR(Hps, X1, Y1, X2, Y1 + 20, CLR_WHITE);
  Bevel(Hps, X1, Y1, X2, Y1 + 20, False);
  If Focused Then Frame1(Hps, X1 + 1, Y1 + 1, X2 - 1, Y1 + 19, CLR_DARKBLUE);
  N := (X2 - X1 - 8) Div CHW;
  If N < 1 Then Exit;
  If F.S = '' Then
  Begin
    If Hint <> '' Then TextAt(Hps, X1 + 4, Y1 + 2, X2 - 4, Hint, CLR_DARKGRAY, CLR_WHITE);
    Off := 0;
  End
  Else
  Begin
    Off := 0;
    If F.Cur > N - 1 Then Off := F.Cur - N + 1;
    S := Copy(F.S, Off + 1, N);
    TextAt(Hps, X1 + 4, Y1 + 2, X2 - 4, S, CLR_BLACK, CLR_WHITE);
  End;
  If Focused Then
  Begin
    X := X1 + 4 + (F.Cur - Off) * CHW;
    FillR(Hps, X, Y1 + 3, X + 2, Y1 + 18, CLR_BLACK);
  End;
End;

{ petit bouton a bascule (Aa, ab, .*) }
Procedure ToggleBtn(Hps, X, Y : LongInt; S : String; On : Boolean);
Var W : LongInt;
Begin
  W := Length(S) * CHW + 6;
  If On Then
  Begin
    FillR(Hps, X, Y, X + W, Y + 20, CLR_WHITE);
    Bevel(Hps, X, Y, X + W, Y + 20, False);
    TextAt(Hps, X + 3, Y + 2, X + W, S, CLR_DARKBLUE, CLR_WHITE);
  End
  Else
  Begin
    FillR(Hps, X, Y, X + W, Y + 20, CLR_PALEGRAY);
    TextAt(Hps, X + 3, Y + 2, X + W, S, CLR_BLACK, CLR_PALEGRAY);
  End;
End;

Procedure IconBtn(Hps, I, X, Y : LongInt; Down : Boolean);
Begin
  FillR(Hps, X, Y, X + 20, Y + 20, CLR_PALEGRAY);
  If Down Then Bevel(Hps, X, Y, X + 20, Y + 20, False);
  DrawIcon(Hps, I, X + 2, Y + 2);
End;

{ ==================================================================== }
{ Entree rapide (Ctrl+P, palette, choix) et widget Rechercher          }
{ ==================================================================== }

Const
  QM_FILES = 1; QM_CMDS = 2; QM_LINE = 3; QM_SYMS = 4; QM_LANG = 5; QM_ENC = 6; QM_EOL = 7;
  QM_BRANCH = 8; QM_TASK = 9; QM_LAUNCH = 10; QM_TERM = 11; QM_INDENT = 12; QM_RECENT = 13;
  QM_GITMENU = 14; QM_INPUT = 15; QM_ENCSAVE = 16; QM_TABS = 17; QM_MERGEBR = 18; QM_THEME = 19;
  QM_CHATHIST = 20; QM_CHATSVC = 21; QM_CHATMODEL = 22; QM_CHATMODE = 23; QI_CHATMODEL = 9001;
  QIROWS = 12;

Var
  QiOn : Boolean;
  QiMode, QiSel, QiTop, QiN, QiInputId : LongInt;
  QiField : TField;
  QiItems : Array[0..MAXQI - 1] Of TQItem;
  QiTitle, QiHint : String;
  QiX1, QiY1, QiX2, QiY2 : LongInt;

Procedure QiRect;
Var W : LongInt;
Begin
  W := MinI(600, CW - 40);
  QiX1 := (CW - W) Div 2;
  If QiX1 < 4 Then QiX1 := 4;
  QiX2 := QiX1 + W;
  QiY1 := 6;
  QiY2 := QiY1 + 52 + MinI(QIROWS, MaxI(QiN, 1)) * 18;
  If (QiMode = QM_INPUT) Or ((QiMode = QM_LINE) And (QiN = 0)) Then QiY2 := QiY1 + 52 + 18;
End;

Procedure PaintQi(Hps : LongInt);
Var K, I, Y, Fg, Bg, X : LongInt; S, D : String;
Begin
  QiRect;
  FillR(Hps, QiX1, QiY1, QiX2, QiY2, CLR_PALEGRAY);
  Bevel(Hps, QiX1, QiY1, QiX2, QiY2, True);
  Frame1(Hps, QiX1 - 1, QiY1 - 1, QiX2 + 1, QiY2 + 1, CLR_BLACK);
  { titre }
  If QiTitle <> '' Then TextAt(Hps, QiX1 + 8, QiY1 + 4, QiX2 - 8, QiTitle, CLR_DARKBLUE, CLR_PALEGRAY);
  FieldDraw(Hps, QiX1 + 6, QiY1 + 24, QiX2 - 6, QiField, True, QiHint);
  Y := QiY1 + 50;
  If (QiN = 0) And (QiMode <> QM_INPUT) Then
  Begin
    If QiMode = QM_LINE Then
    Begin
      If ActEdit >= 0 Then
        S := L2('Ligne actuelle : ', 'Current line: ') + IStr(Docs[ActEdit].CY + 1) + L2(', caract'#138're : ', ', character: ') +
             IStr(Docs[ActEdit].CX + 1) + L2('. Tapez un num'#130'ro de ligne entre 1 et ', '. Type a line number between 1 and ') +
             IStr(Docs[ActEdit].NLines) + '.'
      Else S := L2('Ouvrez un '#130'diteur de texte pour aller '#133' une ligne.', 'Open a text editor first to go to a line.');
    End
    Else S := L2('Aucun r'#130'sultat correspondant', 'No matching results');
    TextAt(Hps, QiX1 + 10, Y, QiX2 - 8, S, CLR_DARKGRAY, CLR_PALEGRAY);
    Exit;
  End;
  If QiMode = QM_INPUT Then
  Begin
    TextAt(Hps, QiX1 + 10, Y, QiX2 - 8, L2('Appuyez sur Entr'#130'e pour confirmer ou sur '#144'chap pour annuler.',
           'Press Enter to confirm or Escape to cancel.'), CLR_DARKGRAY, CLR_PALEGRAY);
    Exit;
  End;
  For K := 0 To QIROWS - 1 Do
  Begin
    I := QiTop + K;
    If I >= QiN Then Break;
    If I = QiSel Then Begin Fg := CLR_WHITE; Bg := CLR_DARKBLUE; End
    Else Begin Fg := CLR_BLACK; Bg := CLR_WHITE; End;
    FillR(Hps, QiX1 + 6, Y, QiX2 - 6, Y + 18, Bg);
    X := QiX1 + 10;
    If (QiMode = QM_FILES) Or (QiMode = QM_RECENT) Then
    Begin
      If QiItems[I].Data2 = 1 Then DrawIconBg(Hps, IC_FOLDER, X, Y + 1, $FFFFFF * Ord(I <> QiSel) + $000080 * Ord(I = QiSel))
      Else DrawIconBg(Hps, FileIcon(QiItems[I].Lbl), X, Y + 1, $FFFFFF * Ord(I <> QiSel) + $000080 * Ord(I = QiSel));
      X := X + 20;
    End;
    S := QiItems[I].Lbl;
    TextAt(Hps, X, Y + 1, QiX2 - 8, S, Fg, Bg);
    D := QiItems[I].Desc;
    If D <> '' Then
    Begin
      If QiMode = QM_CMDS Then
      Begin
        { raccourci a droite }
        TextAt(Hps, QiX2 - 10 - Length(D) * CHW, Y + 1, QiX2 - 8, D, CLR_DARKGRAY * Ord(I <> QiSel) + CLR_WHITE * Ord(I = QiSel), Bg);
      End
      Else
      Begin
        X := X + (Length(S) + 2) * CHW;
        If I = QiSel Then TextAt(Hps, X, Y + 1, QiX2 - 8, D, CLR_PALEGRAY, Bg)
        Else TextAt(Hps, X, Y + 1, QiX2 - 8, D, CLR_DARKGRAY, Bg);
      End;
    End;
    Y := Y + 18;
  End;
End;

{ --- widget Rechercher / Remplacer --- }
Var
  FwX1, FwY1, FwX2, FwY2 : LongInt;
  FindField, ReplField : TField;

Procedure FindRect;
Var X1, Y1, X2, Y2 : LongInt;
Begin
  TextRect(CurGrp, X1, Y1, X2, Y2);
  FwX2 := X2 - 8;
  FwX1 := MaxI(X1 + 4, FwX2 - 440);
  FwY1 := Y1;
  If ReplOn Then FwY2 := FwY1 + 52 Else FwY2 := FwY1 + 28;
End;

Procedure PaintFind(Hps : LongInt);
Var X, FX2 : LongInt; S : String;
Begin
  FindRect;
  FillR(Hps, FwX1, FwY1, FwX2, FwY2, CLR_PALEGRAY);
  Bevel(Hps, FwX1, FwY1, FwX2, FwY2, True);
  { bascule remplacer }
  If ReplOn Then Arrow(Hps, FwX1 + 2, FwY1 + 4, FwX1 + 14, FwY1 + 24, 1, CLR_BLACK)
  Else Arrow(Hps, FwX1 + 2, FwY1 + 4, FwX1 + 14, FwY1 + 24, 3, CLR_BLACK);
  FX2 := FwX2 - 236;
  FieldDraw(Hps, FwX1 + 16, FwY1 + 4, FX2, FindField, FindFocus = 0, L2('Rechercher', 'Find'));
  X := FX2 + 2;
  ToggleBtn(Hps, X, FwY1 + 4, 'Aa', FCase); X := X + 24;
  ToggleBtn(Hps, X, FwY1 + 4, 'ab', FWord); X := X + 24;
  ToggleBtn(Hps, X, FwY1 + 4, '.*', FRegex); X := X + 26;
  If FindStr = '' Then S := L2('Aucun r'#130'sultat', 'No results')
  Else If FindTot = 0 Then S := L2('Aucun r'#130'sultat', 'No results')
  Else If FindCur > 0 Then S := IStr(FindCur) + L2(' sur ', ' of ') + IStr(FindTot)
  Else S := '? ' + L2('sur ', 'of ') + IStr(FindTot);
  If FRegex And Not ReValid(FindStr) Then S := L2('Expression non valide', 'Invalid regex');
  TextAt(Hps, X, FwY1 + 6, X + 88, Copy(S, 1, 11), CLR_BLACK * Ord(FindTot > 0) + CLR_RED * Ord(FindTot = 0), CLR_PALEGRAY);
  X := FwX2 - 70;
  FillR(Hps, X, FwY1 + 4, X + 20, FwY1 + 24, CLR_PALEGRAY);
  Arrow(Hps, X, FwY1 + 4, X + 20, FwY1 + 24, 0, CLR_BLACK);
  FillR(Hps, X + 22, FwY1 + 4, X + 42, FwY1 + 24, CLR_PALEGRAY);
  Arrow(Hps, X + 22, FwY1 + 4, X + 42, FwY1 + 24, 1, CLR_BLACK);
  IconBtn(Hps, IC_CLOSE, X + 46, FwY1 + 4, False);
  If ReplOn Then
  Begin
    FieldDraw(Hps, FwX1 + 16, FwY1 + 28, FX2, ReplField, FindFocus = 1, L2('Remplacer', 'Replace'));
    X := FX2 + 4;
    ToggleBtn(Hps, X, FwY1 + 28, L2('Rempl.', 'Repl.'), False);
    ToggleBtn(Hps, X + 60, FwY1 + 28, L2('Tout', 'All'), False);
  End;
End;

{ ==================================================================== }
{ Barre d'activite et barre laterale                                    }
{ ==================================================================== }

Const
  ActIco : Array[0..NVIEW - 1] Of LongInt = (IC_FILES, IC_SEARCH, IC_SCM, IC_RUN, IC_EXT);

Function ViewTitle(V : LongInt) : String;
Begin
  Case V Of
    VW_EXPLORER : ViewTitle := L2('EXPLORATEUR', 'EXPLORER');
    VW_SEARCH : ViewTitle := L2('RECHERCHER', 'SEARCH');
    VW_SCM : ViewTitle := L2('CONTROLE DE CODE SOURCE', 'SOURCE CONTROL');
    VW_RUN : ViewTitle := L2('EXECUTER ET DEBOGUER', 'RUN AND DEBUG');
  Else
    ViewTitle := 'EXTENSIONS';
  End;
End;

Procedure PaintActivity(Hps : LongInt);
Var K, Y, N : LongInt;
Begin
  FillR(Hps, 0, 0, ACTW, StatY, CLR_PALEGRAY);
  Bevel(Hps, 0, 0, ACTW, StatY, True);
  For K := 0 To NVIEW - 1 Do
  Begin
    Y := 4 + K * 40;
    If SideOn And (SideView = K) Then
    Begin
      FillR(Hps, 4, Y, ACTW - 4, Y + 34, CLR_WHITE);
      Bevel(Hps, 4, Y, ACTW - 4, Y + 34, False);
      FillR(Hps, 1, Y, 3, Y + 34, CLR_DARKBLUE);
      DrawIconBg(Hps, ActIco[K], 12, Y + 9, $FFFFFF);
    End
    Else DrawIconBg(Hps, ActIco[K], 12, Y + 9, $CCCCCC);
    { pastille : nombre de modifications (Git) }
    If K = VW_SCM Then
    Begin
      N := NScm;
      If N > 0 Then
      Begin
        FillR(Hps, 22, Y + 20, 38, Y + 34, CLR_DARKBLUE);
        If N > 99 Then TextAt(Hps, 22, Y + 19, 38, '++', CLR_WHITE, CLR_DARKBLUE)
        Else If N > 9 Then TextAt(Hps, 22, Y + 19, 38, IStr(N), CLR_WHITE, CLR_DARKBLUE)
        Else TextAt(Hps, 26, Y + 19, 38, IStr(N), CLR_WHITE, CLR_DARKBLUE);
      End;
    End;
  End;
  DrawIconBg(Hps, IC_GEAR, 12, StatY - 30, $CCCCCC);
End;

{ en-tete de section repliable de la barre laterale }
Procedure SecHeader(Hps, Y : LongInt; S : String; Open : Boolean);
Begin
  FillR(Hps, SideX1, Y, SideX2, Y + SECH, CLR_PALEGRAY);
  Bevel(Hps, SideX1, Y, SideX2, Y + SECH, True);
  If Open Then Arrow(Hps, SideX1 + 2, Y, SideX1 + 14, Y + SECH, 1, CLR_BLACK)
  Else Arrow(Hps, SideX1 + 2, Y, SideX1 + 14, Y + SECH, 3, CLR_BLACK);
  TextAt(Hps, SideX1 + 16, Y + 2, SideX2 - 4, S, CLR_BLACK, CLR_PALEGRAY);
End;

Var
  SFY : Array[0..3] Of LongInt;        { y des champs de la vue Rechercher (-1 : cache) }
  SResY, SDetY, SReplAllX : LongInt;
  ScmMsgY, ScmBtnY, ScmListY, ScmEmptyY : LongInt;
  ExplY0, OutlY0, ExplEmptyY : LongInt;
  RunBtnY, RunCfgY, RunLaunchY0, RunTaskY0, RunTaskBtnY : LongInt;
  RunSel : LongInt;                    { ligne choisie au clavier : lancements puis taches (-1 aucune) }
  SecY : Array[0..3] Of LongInt;       { y des en-tetes de l'explorateur (editeurs ouverts, dossier, structure) }
  SecEnd : Array[0..3] Of LongInt;
  ExplRows, OutlRows : LongInt;

Function ShortGit(C : Char; Var Clr : LongInt) : Char;
Begin
  ShortGit := C;
  Case C Of
    'M' : Clr := CLR_BROWN;
    'A' : Clr := CLR_DARKGREEN;
    'U' : Clr := CLR_DARKGREEN;
    'D' : Clr := CLR_RED;
  Else
    Clr := CLR_DARKGRAY;
  End;
End;

Procedure PaintExplorer(Hps, Y0 : LongInt);
Var Y, K, I, N, X, Fg, Bg, Hdr, NOpen, G, T, W, Avail, C, OutlH : LongInt; S : String; Ch : Char;
Begin
  Y := Y0;
  { ---- editeurs ouverts ---- }
  NOpen := 0;
  For G := 0 To NGroups - 1 Do NOpen := NOpen + GrpN[G];
  SecY[0] := Y;
  SecHeader(Hps, Y, L2('EDITEURS OUVERTS', 'OPEN EDITORS'), SecOpenEd);
  Y := Y + SECH;
  If SecOpenEd Then
  Begin
    For G := 0 To NGroups - 1 Do
    Begin
      If NGroups > 1 Then
      Begin
        FillR(Hps, SideX1, Y, SideX2, Y + 18, CLR_WHITE);
        TextAt(Hps, SideX1 + 8, Y + 1, SideX2, L2('GROUPE ', 'GROUP ') + IStr(G + 1), CLR_DARKGRAY, CLR_WHITE);
        Y := Y + 18;
      End;
      For T := 0 To GrpN[G] - 1 Do
      Begin
        W := GrpTabs[G, T];
        If (G = CurGrp) And (T = GrpAct[G]) Then Begin Fg := CLR_WHITE; Bg := CLR_DARKBLUE; End
        Else Begin Fg := CLR_BLACK; Bg := CLR_WHITE; End;
        FillR(Hps, SideX1, Y, SideX2, Y + 18, Bg);
        If Docs[W].Modified Then TextAt(Hps, SideX1 + 4, Y + 1, SideX2, #7, Fg, Bg);
        If Docs[W].Kind = DK_TEXT Then DrawIconBg(Hps, FileIcon(DocName(W)), SideX1 + 14, Y + 1, $FFFFFF * Ord(Bg = CLR_WHITE) + $000080 * Ord(Bg <> CLR_WHITE))
        Else DrawIconBg(Hps, IC_FILE, SideX1 + 14, Y + 1, $FFFFFF * Ord(Bg = CLR_WHITE) + $000080 * Ord(Bg <> CLR_WHITE));
        S := DocName(W);
        TextAt(Hps, SideX1 + 34, Y + 1, SideX2, S, Fg, Bg);
        If Docs[W].FileName <> '' Then
          TextAt(Hps, SideX1 + 34 + (Length(S) + 1) * CHW, Y + 1, SideX2, RelPath(DirOf(Docs[W].FileName)), CLR_DARKGRAY * Ord(Bg = CLR_WHITE) + CLR_PALEGRAY * Ord(Bg <> CLR_WHITE), Bg);
        Y := Y + 18;
        If Y > StatY - 3 * SECH Then Break;
      End;
    End;
  End;
  SecEnd[0] := Y;
  { ---- dossier (ou espace de travail) ---- }
  SecY[1] := Y;
  If NRoots = 0 Then S := L2('AUCUN DOSSIER OUVERT', 'NO FOLDER OPENED')
  Else If WsFile <> '' Then S := UpStr(NameOf(NoExt(WsFile))) + L2(' (ESPACE DE TRAVAIL)', ' (WORKSPACE)')
  Else S := UpStr(RootName[0]);
  SecHeader(Hps, Y, S, SecFolder);
  { actions de l'en-tete }
  If (NRoots > 0) And (SideX2 - SideX1 > 160) Then
  Begin
    X := SideX2 - 86;
    DrawIcon(Hps, IC_PLUS, X, Y + 2);
    DrawIcon(Hps, IC_NEWFOLD, X + 20, Y + 2);
    DrawIcon(Hps, IC_REFRESH, X + 40, Y + 2);
    DrawIcon(Hps, IC_COLLAPSE, X + 60, Y + 2);
  End;
  Y := Y + SECH;
  OutlH := 0;
  If SecOutline Then OutlH := MaxI(60, (StatY - Y) Div 3);
  Avail := StatY - Y - SECH - OutlH;
  If SecFolder Then
  Begin
    If NRoots = 0 Then
    Begin
      ExplEmptyY := Y;
      FillR(Hps, SideX1, Y, SideX2, Y + Avail, CLR_WHITE);
      TextAt(Hps, SideX1 + 8, Y + 8, SideX2 - 4, L2('Vous n''avez pas encore', 'You have not yet'), CLR_BLACK, CLR_WHITE);
      TextAt(Hps, SideX1 + 8, Y + 24, SideX2 - 4, L2('ouvert de dossier.', 'opened a folder.'), CLR_BLACK, CLR_WHITE);
      FillR(Hps, SideX1 + 8, Y + 48, SideX2 - 8, Y + 74, CLR_PALEGRAY);
      Bevel(Hps, SideX1 + 8, Y + 48, SideX2 - 8, Y + 74, True);
      TextCenter(Hps, SideX1 + 8, Y + 48, SideX2 - 8, Y + 74, L2('Ouvrir un dossier', 'Open Folder'), CLR_BLACK, CLR_PALEGRAY);
      FillR(Hps, SideX1 + 8, Y + 82, SideX2 - 8, Y + 108, CLR_PALEGRAY);
      Bevel(Hps, SideX1 + 8, Y + 82, SideX2 - 8, Y + 108, True);
      TextCenter(Hps, SideX1 + 8, Y + 82, SideX2 - 8, Y + 108, L2('Cloner un d'#130'p'#147't', 'Clone Repository'), CLR_BLACK, CLR_PALEGRAY);
      ExplRows := 0;
      Y := Y + Avail;
    End
    Else
    Begin
      ExplY0 := Y;
      ExplRows := MaxI(1, Avail Div 18);
      If ExplSel >= 0 Then
      Begin
        If ExplSel < ExplTop Then ExplTop := ExplSel;
        If ExplSel >= ExplTop + ExplRows Then ExplTop := ExplSel - ExplRows + 1;
      End;
      If ExplTop > MaxI(0, NVis - ExplRows) Then ExplTop := MaxI(0, NVis - ExplRows);
      If ExplTop < 0 Then ExplTop := 0;
      FillR(Hps, SideX1, Y, SideX2, Y + Avail, CLR_WHITE);
      For K := 0 To ExplRows - 1 Do
      Begin
        I := ExplTop + K;
        If I >= NVis Then Break;
        N := Vis[I];
        If (I = ExplSel) And ExplFocus And (Focus = FA_SIDE) Then Begin Fg := CLR_WHITE; Bg := CLR_DARKBLUE; End
        Else If I = ExplSel Then Begin Fg := CLR_BLACK; Bg := CLR_PALEGRAY; End
        Else Begin Fg := CLR_BLACK; Bg := CLR_WHITE; End;
        FillR(Hps, SideX1, Y, SideX2, Y + 18, Bg);
        X := SideX1 + 4 + (Nodes[N].Depth - Ord(NRoots = 1)) * 12;
        If Nodes[N].IsDir Then
        Begin
          If Nodes[N].Expanded Then Arrow(Hps, X, Y, X + 10, Y + 18, 1, Fg) Else Arrow(Hps, X, Y, X + 10, Y + 18, 3, Fg);
          If Nodes[N].Expanded Then C := IC_FOLDOPEN Else C := IC_FOLDER;
        End
        Else C := FileIcon(Nodes[N].Name);
        If Bg = CLR_WHITE Then DrawIconBg(Hps, C, X + 12, Y + 1, $FFFFFF)
        Else If Bg = CLR_DARKBLUE Then DrawIconBg(Hps, C, X + 12, Y + 1, $000080)
        Else DrawIconBg(Hps, C, X + 12, Y + 1, $CCCCCC);
        If Nodes[N].Depth = 0 Then S := UpStr(RootName[0]) Else S := Nodes[N].Name;
        If (Nodes[N].Depth = 0) And (NRoots > 1) Then
        Begin
          For C := 0 To NRoots - 1 Do
            If SameName(AddSlash(Nodes[N].Name), Roots[C]) Then S := UpStr(RootName[C]);
        End;
        If Nodes[N].Git <> ' ' Then
        Begin
          Ch := ShortGit(Nodes[N].Git, C);
          If Bg = CLR_WHITE Then TextAt(Hps, X + 32, Y + 1, SideX2 - 14, S, C, Bg) Else TextAt(Hps, X + 32, Y + 1, SideX2 - 14, S, Fg, Bg);
          TextAt(Hps, SideX2 - 12, Y + 1, SideX2, Ch, C * Ord(Bg = CLR_WHITE) + Fg * Ord(Bg <> CLR_WHITE), Bg);
        End
        Else TextAt(Hps, X + 32, Y + 1, SideX2 - 2, S, Fg, Bg);
        Y := Y + 18;
      End;
      Y := SecY[1] + SECH + Avail;
    End;
  End;
  SecEnd[1] := Y;
  { ---- structure (plan du fichier actif) ---- }
  SecY[2] := Y;
  SecHeader(Hps, Y, L2('STRUCTURE', 'OUTLINE'), SecOutline);
  Y := Y + SECH;
  If SecOutline Then
  Begin
    W := ActEdit;
    If (W >= 0) And ((SymDoc <> W) Or (SymSeq <> EditSeq)) Then ScanSymbols(W);
    FillR(Hps, SideX1, Y, SideX2, StatY, CLR_WHITE);
    OutlY0 := Y;
    OutlRows := MaxI(1, (StatY - Y) Div 18);
    If W < 0 Then
      TextAt(Hps, SideX1 + 8, Y + 4, SideX2, L2('Aucun '#130'diteur actif.', 'No active editor.'), CLR_DARKGRAY, CLR_WHITE)
    Else If NSyms = 0 Then
      TextAt(Hps, SideX1 + 8, Y + 4, SideX2, L2('Aucun symbole trouv'#130'.', 'No symbols found.'), CLR_DARKGRAY, CLR_WHITE)
    Else
    Begin
      If OutlTop > MaxI(0, NSyms - OutlRows) Then OutlTop := MaxI(0, NSyms - OutlRows);
      For K := 0 To OutlRows - 1 Do
      Begin
        I := OutlTop + K;
        If I >= NSyms Then Break;
        If I = OutlSel Then Begin Fg := CLR_WHITE; Bg := CLR_DARKBLUE; End Else Begin Fg := CLR_BLACK; Bg := CLR_WHITE; End;
        FillR(Hps, SideX1, Y, SideX2, Y + 18, Bg);
        X := SideX1 + 6 + Syms[I].Depth * 12;
        Case Syms[I].Kind Of
          SK_CLASS : C := CLR_BROWN;
          SK_MODULE : C := CLR_DARKCYAN;
          SK_HEAD, SK_KEY : C := CLR_DARKBLUE;
          SK_LABEL : C := CLR_DARKGREEN;
        Else
          C := CLR_DARKPINK;
        End;
        If Bg <> CLR_WHITE Then C := Fg;
        TextAt(Hps, X, Y + 1, SideX2, Copy(SymKindName[Syms[I].Kind], 1, 1), C, Bg);
        TextAt(Hps, X + 12, Y + 1, SideX2 - 2, Syms[I].Name, Fg, Bg);
        Y := Y + 18;
      End;
    End;
  End;
  SecEnd[2] := StatY;
End;

Procedure PaintSearchView(Hps, Y0 : LongInt);
Var Y, K, I, R, Fg, Bg, X, X2, F, N : LongInt; S, T : String;
Begin
  Y := Y0 + 4;
  X2 := SideX2 - 4;
  FillR(Hps, SideX1, Y0, SideX2, StatY, CLR_PALEGRAY);
  { bascule remplacer }
  If SReplOn Then Arrow(Hps, SideX1 + 2, Y, SideX1 + 14, Y + 20, 1, CLR_BLACK)
  Else Arrow(Hps, SideX1 + 2, Y, SideX1 + 14, Y + 20, 3, CLR_BLACK);
  SFY[0] := Y; SFY[1] := -1; SFY[2] := -1; SFY[3] := -1;
  FieldDraw(Hps, SideX1 + 16, Y, X2 - 76, SFind, (Focus = FA_SIDE) And (SFieldFocus = 0), L2('Rechercher', 'Search'));
  ToggleBtn(Hps, X2 - 74, Y, 'Aa', SCase);
  ToggleBtn(Hps, X2 - 50, Y, 'ab', SWord);
  ToggleBtn(Hps, X2 - 26, Y, '.*', SRegex);
  Y := Y + 24;
  If SReplOn Then
  Begin
    SFY[1] := Y;
    SReplAllX := X2 - 50;
    FieldDraw(Hps, SideX1 + 16, Y, X2 - 52, SRepl, (Focus = FA_SIDE) And (SFieldFocus = 1), L2('Remplacer', 'Replace'));
    ToggleBtn(Hps, X2 - 50, Y, L2('Tout', 'All'), False);
    Y := Y + 24;
  End;
  If SDetails Then
  Begin
    TextAt(Hps, SideX1 + 16, Y, X2, L2('fichiers '#133' inclure', 'files to include'), CLR_BLACK, CLR_PALEGRAY);
    Y := Y + 16;
    SFY[2] := Y;
    FieldDraw(Hps, SideX1 + 16, Y, X2, SIncl, (Focus = FA_SIDE) And (SFieldFocus = 2), L2('ex. *.pas, src/**', 'e.g. *.ts, src/**/include'));
    Y := Y + 22;
    TextAt(Hps, SideX1 + 16, Y, X2, L2('fichiers '#133' exclure', 'files to exclude'), CLR_BLACK, CLR_PALEGRAY);
    Y := Y + 16;
    SFY[3] := Y;
    FieldDraw(Hps, SideX1 + 16, Y, X2, SExcl, (Focus = FA_SIDE) And (SFieldFocus = 3), L2('ex. *.exe, out/**', 'e.g. *.ts, src/**/exclude'));
    Y := Y + 24;
  End
  Else
  Begin
    SDetY := Y;
    TextAt(Hps, X2 - 24, Y, X2, '...', CLR_BLACK, CLR_PALEGRAY);
    Y := Y + 16;
  End;
  { resume }
  If SBusy Then S := L2('Recherche en cours... ', 'Searching... ') + IStr(SScanned) + '/' + IStr(NWFiles)
  Else If Trim(SFind.S) = '' Then S := ''
  Else If NSRes = 0 Then S := L2('Aucun r'#130'sultat.', 'No results found.')
  Else
  Begin
    S := IStr(NSRes) + L2(' r'#130'sultat', ' result') + Copy('s', 1, Ord(NSRes > 1)) + L2(' dans ', ' in ') + IStr(NSFiles) +
         L2(' fichier', ' file') + Copy('s', 1, Ord(NSFiles > 1));
    If STrunc Then S := S + ' (+)';
  End;
  TextAt(Hps, SideX1 + 8, Y, X2, S, CLR_DARKGRAY, CLR_PALEGRAY);
  Y := Y + 18;
  SResY := Y;
  FillR(Hps, SideX1, Y, SideX2, StatY, CLR_WHITE);
  R := MaxI(1, (StatY - Y) Div 18);
  SVisR := R;
  If SSel >= 0 Then
  Begin
    If SSel < STop Then STop := SSel;
    If SSel >= STop + R Then STop := SSel - R + 1;
  End;
  If STop > MaxI(0, NSRow - R) Then STop := MaxI(0, NSRow - R);
  For K := 0 To R - 1 Do
  Begin
    I := STop + K;
    If I >= NSRow Then Break;
    If I = SSel Then Begin Fg := CLR_WHITE; Bg := CLR_DARKBLUE; End Else Begin Fg := CLR_BLACK; Bg := CLR_WHITE; End;
    FillR(Hps, SideX1, Y, SideX2, Y + 18, Bg);
    N := SRow[I];
    If N < 0 Then
    Begin
      F := -N - 1;
      If SFOpen[F] Then Arrow(Hps, SideX1 + 2, Y, SideX1 + 12, Y + 18, 1, Fg) Else Arrow(Hps, SideX1 + 2, Y, SideX1 + 12, Y + 18, 3, Fg);
      DrawIconBg(Hps, FileIcon(SFiles[F]), SideX1 + 14, Y + 1, $FFFFFF * Ord(Bg = CLR_WHITE) + $000080 * Ord(Bg <> CLR_WHITE));
      S := NameOf(SFiles[F]);
      TextAt(Hps, SideX1 + 34, Y + 1, SideX2 - 30, S, Fg, Bg);
      T := RelPath(DirOf(SFiles[F]));
      X := SideX1 + 34 + (Length(S) + 1) * CHW;
      TextAt(Hps, X, Y + 1, SideX2 - 30, T, CLR_DARKGRAY * Ord(Bg = CLR_WHITE) + CLR_PALEGRAY * Ord(Bg <> CLR_WHITE), Bg);
      S := IStr(SFCnt[F]);
      FillR(Hps, SideX2 - 8 - Length(S) * CHW - 4, Y + 2, SideX2 - 4, Y + 16, CLR_PALEGRAY);
      TextAt(Hps, SideX2 - 6 - Length(S) * CHW - 4, Y + 1, SideX2 - 4, S, CLR_BLACK, CLR_PALEGRAY);
    End
    Else
    Begin
      S := SRes[N].Text;
      { le texte autour de l'occurrence, l'occurrence surlignee }
      X := SideX1 + 30;
      T := TrimR(Copy(S, 1, SRes[N].Col));
      If Length(T) > 12 Then T := '...' + Copy(T, Length(T) - 9, 10);
      T := Trim(T);
      If (T <> '') And (Copy(S, SRes[N].Col, 1) = ' ') Then T := T + ' ';
      TextAt(Hps, X, Y + 1, SideX2 - 2, T, Fg, Bg);
      X := X + Length(T) * CHW;
      If Bg = CLR_WHITE Then
        TextAt(Hps, X, Y + 1, SideX2 - 2, Copy(S, SRes[N].Col + 1, MaxI(1, SRes[N].Len)), CLR_BLACK, CLR_YELLOW)
      Else TextAt(Hps, X, Y + 1, SideX2 - 2, Copy(S, SRes[N].Col + 1, MaxI(1, SRes[N].Len)), CLR_BLACK, CLR_YELLOW);
      X := X + MaxI(1, SRes[N].Len) * CHW;
      TextAt(Hps, X, Y + 1, SideX2 - 2, Copy(S, SRes[N].Col + SRes[N].Len + 1, 100), Fg, Bg);
    End;
    Y := Y + 18;
  End;
End;

Procedure PaintScmView(Hps, Y0 : LongInt);
Var Y, K, I, R, Fg, Bg, X, N, C, Xm : LongInt; S : String; Ch : Char; St : Boolean;
Begin
  FillR(Hps, SideX1, Y0, SideX2, StatY, CLR_PALEGRAY);
  Y := Y0 + 4;
  ScmEmptyY := Y; ScmMsgY := -1; ScmListY := -1;
  If ScmNoGit Then
  Begin
    TextAt(Hps, SideX1 + 8, Y, SideX2 - 4, L2('GIT.EXE est introuvable.', 'GIT.EXE was not found.'), CLR_BLACK, CLR_PALEGRAY);
    TextAt(Hps, SideX1 + 8, Y + 18, SideX2 - 4, L2('Installez Zero Git (C:\GIT.EXE).', 'Install Zero Git (C:\GIT.EXE).'), CLR_DARKGRAY, CLR_PALEGRAY);
    Exit;
  End;
  If NRoots = 0 Then
  Begin
    TextAt(Hps, SideX1 + 8, Y, SideX2 - 4, L2('Aucun dossier ouvert.', 'No folder opened.'), CLR_BLACK, CLR_PALEGRAY);
    FillR(Hps, SideX1 + 8, Y + 24, SideX2 - 8, Y + 50, CLR_PALEGRAY);
    Bevel(Hps, SideX1 + 8, Y + 24, SideX2 - 8, Y + 50, True);
    TextCenter(Hps, SideX1 + 8, Y + 24, SideX2 - 8, Y + 50, L2('Ouvrir un dossier', 'Open Folder'), CLR_BLACK, CLR_PALEGRAY);
    FillR(Hps, SideX1 + 8, Y + 58, SideX2 - 8, Y + 84, CLR_PALEGRAY);
    Bevel(Hps, SideX1 + 8, Y + 58, SideX2 - 8, Y + 84, True);
    TextCenter(Hps, SideX1 + 8, Y + 58, SideX2 - 8, Y + 84, L2('Cloner un d'#130'p'#147't', 'Clone Repository'), CLR_BLACK, CLR_PALEGRAY);
    Exit;
  End;
  If ScmRoot = '' Then
  Begin
    Dummy := TextWrap(Hps, SideX1 + 8, Y, SideX2 - 4, L2('Le dossier ouvert n''a pas de d'#130'p'#147't Git.',
      'The folder currently open does not have a git repository.'), CLR_BLACK, CLR_PALEGRAY);
    FillR(Hps, SideX1 + 8, Y + 40, SideX2 - 8, Y + 66, CLR_PALEGRAY);
    Bevel(Hps, SideX1 + 8, Y + 40, SideX2 - 8, Y + 66, True);
    TextCenter(Hps, SideX1 + 8, Y + 40, SideX2 - 8, Y + 66, L2('Initialiser le d'#130'p'#147't', 'Initialize Repository'), CLR_BLACK, CLR_PALEGRAY);
    FillR(Hps, SideX1 + 8, Y + 74, SideX2 - 8, Y + 100, CLR_PALEGRAY);
    Bevel(Hps, SideX1 + 8, Y + 74, SideX2 - 8, Y + 100, True);
    TextCenter(Hps, SideX1 + 8, Y + 74, SideX2 - 8, Y + 100, L2('Cloner un d'#130'p'#147't', 'Clone Repository'), CLR_BLACK, CLR_PALEGRAY);
    Exit;
  End;
  { message de validation et bouton }
  ScmMsgY := Y;
  FieldDraw(Hps, SideX1 + 6, Y, SideX2 - 6, ScmMsg, (Focus = FA_SIDE), L2('Message (Ctrl+Entr'#130'e pour valider sur ', 'Message (Ctrl+Enter to commit on ') + ScmBranch + ')');
  Y := Y + 24;
  ScmBtnY := Y;
  FillR(Hps, SideX1 + 6, Y, SideX2 - 6, Y + 24, CLR_PALEGRAY);
  Bevel(Hps, SideX1 + 6, Y, SideX2 - 6, Y + 24, True);
  DrawIcon(Hps, IC_CHECK, SideX1 + 12, Y + 4);
  TextCenter(Hps, SideX1 + 20, Y, SideX2 - 6, Y + 24, L2('Valider', 'Commit'), CLR_BLACK, CLR_PALEGRAY);
  Y := Y + 30;
  ScmListY := Y;
  FillR(Hps, SideX1, Y, SideX2, StatY, CLR_WHITE);
  R := MaxI(1, (StatY - Y) Div 18);
  ScmVisR := R;
  If ScmSel >= 0 Then
  Begin
    If ScmSel < ScmTop Then ScmTop := ScmSel;
    If ScmSel >= ScmTop + R Then ScmTop := ScmSel - R + 1;
  End;
  If ScmTop > MaxI(0, NScmRows - R) Then ScmTop := MaxI(0, NScmRows - R);
  For K := 0 To R - 1 Do
  Begin
    I := ScmTop + K;
    If I >= NScmRows Then Break;
    If I = ScmSel Then Begin Fg := CLR_WHITE; Bg := CLR_DARKBLUE; End Else Begin Fg := CLR_BLACK; Bg := CLR_WHITE; End;
    FillR(Hps, SideX1, Y, SideX2, Y + 18, Bg);
    N := ScmRows[I];
    If N < 0 Then
    Begin
      If N = -1 Then
      Begin
        S := L2('Modifications index'#130'es', 'Staged Changes');
        St := ScmStagedOpen;
        C := ScmCount(True);
      End
      Else
      Begin
        S := L2('Modifications', 'Changes');
        St := ScmChangesOpen;
        C := ScmCount(False);
      End;
      If St Then Arrow(Hps, SideX1 + 2, Y, SideX1 + 12, Y + 18, 1, Fg) Else Arrow(Hps, SideX1 + 2, Y, SideX1 + 12, Y + 18, 3, Fg);
      TextAt(Hps, SideX1 + 16, Y + 1, SideX2 - 30, S, Fg, Bg);
      S := IStr(C);
      FillR(Hps, SideX2 - 8 - Length(S) * CHW - 4, Y + 2, SideX2 - 4, Y + 16, CLR_PALEGRAY);
      TextAt(Hps, SideX2 - 6 - Length(S) * CHW - 4, Y + 1, SideX2 - 4, S, CLR_BLACK, CLR_PALEGRAY);
    End
    Else
    Begin
      St := N >= 10000;
      If St Then N := N - 10000;
      S := Scm[N].Path;
      If Pos('/', S) > 0 Then
      Begin
        X := Length(S);
        While (X > 0) And (S[X] <> '/') Do Dec(X);
        If X = Length(S) Then
        Begin
          { dossier non suivi "dir/" }
          X := X - 1;
          While (X > 0) And (S[X] <> '/') Do Dec(X);
        End;
      End
      Else X := 0;
      DrawIconBg(Hps, FileIcon(S), SideX1 + 18, Y + 1, $FFFFFF * Ord(Bg = CLR_WHITE) + $000080 * Ord(Bg <> CLR_WHITE));
      If St Then Ch := Scm[N].X Else If Scm[N].X = '?' Then Ch := 'U' Else Ch := Scm[N].Y;
      If Ch = '?' Then Ch := 'U';
      Ch := ShortGit(Ch, C);
      If Bg <> CLR_WHITE Then C := Fg;
      If I = ScmSel Then Xm := SideX2 - 76 Else Xm := SideX2 - 20;
      If Ch = 'D' Then TextAt(Hps, SideX1 + 38, Y + 1, Xm, Copy(S, X + 1, 255), C, Bg)
      Else TextAt(Hps, SideX1 + 38, Y + 1, Xm, Copy(S, X + 1, 255), Fg, Bg);
      If X > 0 Then TextAt(Hps, SideX1 + 38 + (Length(S) - X + 1) * CHW, Y + 1, Xm, Copy(S, 1, X - 1),
                           CLR_DARKGRAY * Ord(Bg = CLR_WHITE) + CLR_PALEGRAY * Ord(Bg <> CLR_WHITE), Bg);
      { actions de la ligne choisie : ouvrir, abandonner, indexer / retirer }
      If I = ScmSel Then
      Begin
        If St Then
        Begin
          FillR(Hps, SideX2 - 52, Y + 1, SideX2 - 34, Y + 17, CLR_PALEGRAY);
          TextAt(Hps, SideX2 - 48, Y + 1, SideX2 - 34, '-', CLR_BLACK, CLR_PALEGRAY);
        End
        Else
        Begin
          DrawIconBg(Hps, IC_TRASH, SideX2 - 72, Y + 1, $000080);
          FillR(Hps, SideX2 - 52, Y + 1, SideX2 - 34, Y + 17, CLR_PALEGRAY);
          TextAt(Hps, SideX2 - 48, Y + 1, SideX2 - 34, '+', CLR_BLACK, CLR_PALEGRAY);
        End;
      End;
      TextAt(Hps, SideX2 - 14, Y + 1, SideX2, Ch, C, Bg);
    End;
    Y := Y + 18;
  End;
End;

Procedure PaintRunView(Hps, Y0 : LongInt);
Var Y, K, Fg, Bg : LongInt;
Begin
  If RunSel >= NLaunches + NTasks Then RunSel := NLaunches + NTasks - 1;
  FillR(Hps, SideX1, Y0, SideX2, StatY, CLR_PALEGRAY);
  Y := Y0 + 8;
  RunBtnY := Y; RunCfgY := -1; RunTaskBtnY := -1;
  FillR(Hps, SideX1 + 8, Y, SideX2 - 8, Y + 26, CLR_PALEGRAY);
  Bevel(Hps, SideX1 + 8, Y, SideX2 - 8, Y + 26, True);
  DrawIcon(Hps, IC_RUN, SideX1 + 14, Y + 5);
  TextCenter(Hps, SideX1 + 24, Y, SideX2 - 8, Y + 26, L2('Ex'#130'cuter (Ctrl+F5)', 'Run (Ctrl+F5)'), CLR_BLACK, CLR_PALEGRAY);
  Y := Y + 34;
  Y := TextWrap(Hps, SideX1 + 8, Y, SideX2 - 4, L2('Compile le fichier actif avec l''outil d''OS2-Zero et le lance.',
    'Builds the active file with the OS2-Zero tool and runs it.'), CLR_BLACK, CLR_PALEGRAY) + 8;
  TextAt(Hps, SideX1 + 8, Y, SideX2 - 4, L2('LANCEMENT (launch.json)', 'LAUNCH (launch.json)'), CLR_DARKBLUE, CLR_PALEGRAY);
  Y := Y + 18;
  RunLaunchY0 := Y;
  If NLaunches = 0 Then
  Begin
    TextAt(Hps, SideX1 + 16, Y, SideX2 - 4, L2('(aucune)', '(none)'), CLR_DARKGRAY, CLR_PALEGRAY);
    Y := Y + 18;
    RunCfgY := Y;
    FillR(Hps, SideX1 + 8, Y, SideX2 - 8, Y + 24, CLR_PALEGRAY);
    Bevel(Hps, SideX1 + 8, Y, SideX2 - 8, Y + 24, True);
    TextCenter(Hps, SideX1 + 8, Y, SideX2 - 8, Y + 24, L2('Cr'#130'er launch.json', 'Create launch.json'), CLR_BLACK, CLR_PALEGRAY);
    Y := Y + 30;
  End
  Else
    For K := 0 To NLaunches - 1 Do
    Begin
      If K = RunSel Then
      Begin
        FillR(Hps, SideX1 + 4, Y, SideX2 - 4, Y + 18, CLR_DARKBLUE);
        TextAt(Hps, SideX1 + 16, Y, SideX2 - 4, #16' ' + Launches[K].Name, CLR_WHITE, CLR_DARKBLUE);
      End
      Else TextAt(Hps, SideX1 + 16, Y, SideX2 - 4, #16' ' + Launches[K].Name, CLR_BLACK, CLR_PALEGRAY);
      Y := Y + 18;
    End;
  Y := Y + 6;
  TextAt(Hps, SideX1 + 8, Y, SideX2 - 4, L2('TACHES (tasks.json)', 'TASKS (tasks.json)'), CLR_DARKBLUE, CLR_PALEGRAY);
  Y := Y + 18;
  RunTaskY0 := Y;
  If NTasks = 0 Then
  Begin
    TextAt(Hps, SideX1 + 16, Y, SideX2 - 4, L2('(aucune)', '(none)'), CLR_DARKGRAY, CLR_PALEGRAY);
    Y := Y + 18;
    RunTaskBtnY := Y;
    FillR(Hps, SideX1 + 8, Y, SideX2 - 8, Y + 24, CLR_PALEGRAY);
    Bevel(Hps, SideX1 + 8, Y, SideX2 - 8, Y + 24, True);
    TextCenter(Hps, SideX1 + 8, Y, SideX2 - 8, Y + 24, L2('Configurer les t'#131'ches', 'Configure Tasks'), CLR_BLACK, CLR_PALEGRAY);
  End
  Else
    For K := 0 To NTasks - 1 Do
    Begin
      If NLaunches + K = RunSel Then Begin Fg := CLR_WHITE; Bg := CLR_DARKBLUE; FillR(Hps, SideX1 + 4, Y, SideX2 - 4, Y + 18, Bg); End
      Else Begin Fg := CLR_BLACK; Bg := CLR_PALEGRAY; End;
      If Tasks[K].IsDef Then TextAt(Hps, SideX1 + 16, Y, SideX2 - 4, #16' ' + Tasks[K].Lbl + ' (build)', Fg, Bg)
      Else TextAt(Hps, SideX1 + 16, Y, SideX2 - 4, #16' ' + Tasks[K].Lbl, Fg, Bg);
      Y := Y + 18;
      If Y > StatY - 20 Then Break;
    End;
  If TaskErr <> '' Then TextAt(Hps, SideX1 + 8, StatY - 20, SideX2 - 4, TaskErr, CLR_RED, CLR_PALEGRAY);
End;

Var
  ExtSel, ExtTop : LongInt;            { extension choisie, premiere ligne affichee }
  ExtY0, ExtVisR : LongInt;            { haut de la liste, nombre de lignes visibles }

Procedure PaintExtView(Hps, Y0 : LongInt);
Var Y, K, I, Fg, Bg : LongInt;
Begin
  FillR(Hps, SideX1, Y0, SideX2, StatY, CLR_WHITE);
  Y := Y0 + 4;
  TextAt(Hps, SideX1 + 8, Y, SideX2 - 4, L2('INSTALLEES (int'#130'gr'#130'es)', 'INSTALLED (built-in)'), CLR_DARKBLUE, CLR_WHITE);
  Y := Y + 20;
  { liste defilante : la ligne choisie reste visible (fleches, Page, Debut, Fin) }
  ExtY0 := Y;
  ExtVisR := MaxI(1, (StatY - Y + 2) Div 38);
  If ExtSel < 0 Then ExtSel := 0;
  If ExtSel > NEXT - 1 Then ExtSel := NEXT - 1;
  If ExtSel < ExtTop Then ExtTop := ExtSel;
  If ExtSel >= ExtTop + ExtVisR Then ExtTop := ExtSel - ExtVisR + 1;
  If ExtTop > MaxI(0, NEXT - ExtVisR) Then ExtTop := MaxI(0, NEXT - ExtVisR);
  If ExtTop < 0 Then ExtTop := 0;
  For K := 0 To ExtVisR - 1 Do
  Begin
    I := ExtTop + K;
    If I >= NEXT Then Break;
    If I = ExtSel Then Begin Fg := CLR_WHITE; Bg := CLR_DARKBLUE; End Else Begin Fg := CLR_BLACK; Bg := CLR_WHITE; End;
    FillR(Hps, SideX1, Y, SideX2, Y + 36, Bg);
    DrawIconBg(Hps, IC_EXT, SideX1 + 6, Y + 2, $FFFFFF * Ord(Bg = CLR_WHITE) + $000080 * Ord(Bg <> CLR_WHITE));
    TextAt(Hps, SideX1 + 28, Y + 1, SideX2 - 16, Acc(ExtNames[I]), Fg, Bg);
    If Not ExtActive(I) Then
      TextAt(Hps, SideX1 + 28, Y + 18, SideX2 - 4, ExtIds[I] + L2(' (d'#130'sactiv'#130'e)', ' (disabled)'), CLR_DARKGRAY * Ord(Bg = CLR_WHITE) + CLR_PALEGRAY * Ord(Bg <> CLR_WHITE), Bg)
    Else
      TextAt(Hps, SideX1 + 28, Y + 18, SideX2 - 4, ExtIds[I] + ' ' + VERSION, CLR_DARKGRAY * Ord(Bg = CLR_WHITE) + CLR_PALEGRAY * Ord(Bg <> CLR_WHITE), Bg);
    Y := Y + 38;
  End;
  { d'autres extensions au-dessus ou au-dessous : petites fleches a droite }
  If ExtTop > 0 Then
    If ExtSel = ExtTop Then Arrow(Hps, SideX2 - 14, ExtY0 + 1, SideX2 - 2, ExtY0 + 15, 0, CLR_WHITE)
    Else Arrow(Hps, SideX2 - 14, ExtY0 + 1, SideX2 - 2, ExtY0 + 15, 0, CLR_DARKGRAY);
  If ExtTop + ExtVisR < NEXT Then
  Begin
    Y := ExtY0 + (ExtVisR - 1) * 38;
    If ExtSel = ExtTop + ExtVisR - 1 Then Arrow(Hps, SideX2 - 14, Y + 1, SideX2 - 2, Y + 15, 1, CLR_WHITE)
    Else Arrow(Hps, SideX2 - 14, Y + 1, SideX2 - 2, Y + 15, 1, CLR_DARKGRAY);
  End;
End;

Procedure PaintSide(Hps : LongInt);
Var Y, X : LongInt; S : String;
Begin
  FillR(Hps, SideX1, 0, SideX2, 24, CLR_PALEGRAY);
  Bevel(Hps, SideX1, 0, SideX2, 24, True);
  If SideView = VW_SCM Then X := SideX2 - 90 Else If SideView = VW_SEARCH Then X := SideX2 - 50 Else X := SideX2 - 8;
  S := ViewTitle(SideView);
  If Length(S) * CHW > X - SideX1 - 8 Then S := Copy(S, 1, MaxI(1, (X - SideX1 - 8) Div CHW - 1)) + #250;
  TextAt(Hps, SideX1 + 8, 4, X, S, CLR_BLACK, CLR_PALEGRAY);
  X := SideX2 - 24;
  Case SideView Of
    VW_SEARCH :
      Begin
        DrawIcon(Hps, IC_REFRESH, X - 20, 4);
        DrawIcon(Hps, IC_CLOSE, X, 4);
      End;
    VW_SCM :
      Begin
        DrawIcon(Hps, IC_CHECK, X - 60, 4);
        DrawIcon(Hps, IC_REFRESH, X - 40, 4);
        DrawIcon(Hps, IC_BRANCH, X - 20, 4);
        TextAt(Hps, X + 2, 3, SideX2, '...', CLR_BLACK, CLR_PALEGRAY);
      End;
  End;
  Y := 24;
  Case SideView Of
    VW_EXPLORER : PaintExplorer(Hps, Y);
    VW_SEARCH : PaintSearchView(Hps, Y);
    VW_SCM : PaintScmView(Hps, Y);
    VW_RUN : PaintRunView(Hps, Y);
  Else
    PaintExtView(Hps, Y);
  End;
  { separateur (deplacable) }
  FillR(Hps, SideX2, 0, SideX2 + SPLW, StatY, CLR_PALEGRAY);
  DrawLn(Hps, SideX2 + SPLW - 1, 0, SideX2 + SPLW - 1, StatY - 1, CLR_DARKGRAY);
End;


{ ==================================================================== }
{ Zone des editeurs : onglets, fil d'Ariane, texte                      }
{ ==================================================================== }

Var
  TabX1, TabX2 : Array[0..1, 0..MAXTAB - 1] Of LongInt;   { onglets dessines (-1 : caches) }
  WelLX1, WelLY1, WelLX2, WelLY2, WelLCmd : Array[0..23] Of LongInt;   { liens de la page d'accueil }
  NWelL : LongInt;
  WelShowStart : Boolean;

Function TabTitle(G, T : LongInt) : String;
Var W : LongInt; S : String;
Begin
  W := GrpTabs[G, T];
  S := DocName(W);
  If Docs[W].Kind = DK_DIFF Then S := Docs[W].Caption;
  TabTitle := S;
End;

Procedure PaintTabs(Hps, G : LongInt);
Var X, T, W, Wd, Y1, Y2, Bg, Fg, Ic : LongInt; S : String; Act : Boolean;
Begin
  Y1 := GY1[G]; Y2 := Y1 + TABH;
  FillR(Hps, GX1[G], Y1, GX2[G], Y2, CLR_PALEGRAY);
  DrawLn(Hps, GX1[G], Y2 - 1, GX2[G] - 1, Y2 - 1, CLR_WHITE);
  For T := 0 To MAXTAB - 1 Do Begin TabX1[G, T] := -1; TabX2[G, T] := -1; End;
  If GrpScroll[G] > GrpAct[G] Then GrpScroll[G] := MaxI(0, GrpAct[G]);
  { faire tenir l'onglet actif }
  Repeat
    X := GX1[G] + 2;
    For T := GrpScroll[G] To GrpAct[G] Do
      X := X + MinI(26, Length(TabTitle(G, T))) * CHW + 44;
    If (X > GX2[G] - 40) And (GrpScroll[G] < GrpAct[G]) Then Inc(GrpScroll[G]) Else Break;
  Until False;
  X := GX1[G] + 2;
  For T := GrpScroll[G] To GrpN[G] - 1 Do
  Begin
    W := GrpTabs[G, T];
    S := Copy(TabTitle(G, T), 1, 26);
    Wd := Length(S) * CHW + 44;
    If X + Wd > GX2[G] - 2 Then Break;
    Act := T = GrpAct[G];
    If Act Then Bg := CLR_WHITE Else Bg := CLR_PALEGRAY;
    If Act Then
    Begin
      FillR(Hps, X, Y1 + 1, X + Wd, Y2, Bg);
      DrawLn(Hps, X, Y1 + 1, X + Wd - 1, Y1 + 1, CLR_WHITE);
      DrawLn(Hps, X, Y1 + 1, X, Y2 - 1, CLR_WHITE);
      DrawLn(Hps, X + Wd - 1, Y1 + 1, X + Wd - 1, Y2 - 1, CLR_BLACK);
      If G = CurGrp Then FillR(Hps, X + 1, Y1 + 1, X + Wd - 1, Y1 + 3, CLR_DARKBLUE);
    End
    Else
    Begin
      FillR(Hps, X, Y1 + 4, X + Wd, Y2 - 1, Bg);
      Bevel(Hps, X, Y1 + 4, X + Wd, Y2, True);
    End;
    If Docs[W].Kind = DK_TEXT Then Ic := FileIcon(S) Else If Docs[W].Kind = DK_DIFF Then Ic := IC_SPLIT
    Else If Docs[W].Kind = DK_EXTINFO Then Ic := IC_EXT Else Ic := IC_INFO;
    If Act Then DrawIconBg(Hps, Ic, X + 4, Y1 + 5, $FFFFFF) Else DrawIconBg(Hps, Ic, X + 4, Y1 + 6, $CCCCCC);
    Fg := CLR_BLACK;
    If (Docs[W].Kind = DK_TEXT) And (Docs[W].FileName <> '') And (NProbs > 0) Then
      If ProbMark(Docs[W].FileName, -1, Ic) = 0 Then ;
    { onglet d'apercu : titre en italique dans VS Code ; ici gris fonce }
    If GrpPrev[G, T] Then Fg := CLR_DARKGRAY;
    TextAt(Hps, X + 22, Y1 + 5 + Ord(Not Act), X + Wd - 18, S, Fg, Bg);
    If Docs[W].Modified Then TextAt(Hps, X + Wd - 16, Y1 + 5 + Ord(Not Act), X + Wd - 4, #7, CLR_BLACK, Bg)
    Else If Act Then DrawIconBg(Hps, IC_CLOSE, X + Wd - 18, Y1 + 5, $FFFFFF);
    TabX1[G, T] := X; TabX2[G, T] := X + Wd;
    X := X + Wd + 1;
  End;
  { actions du groupe : fractionner }
  If GX2[G] - X > 24 Then DrawIcon(Hps, IC_SPLIT, GX2[G] - 22, Y1 + 4);
End;

{ fil d'Ariane : chemin relatif > symbole }
Procedure PaintCrumbs(Hps, G : LongInt);
Var W, Y, K, I, X : LongInt; S, P : String;
Begin
  Y := GY1[G] + TABH;
  FillR(Hps, GX1[G], Y, GX2[G], Y + BRH, CLR_WHITE);
  W := GrpDoc(G);
  If W < 0 Then Exit;
  If Docs[W].FileName <> '' Then P := Replace(RelPath(Docs[W].FileName), '/', ' > ') Else P := DocName(W);
  If Docs[W].Kind = DK_DIFF Then P := Docs[W].DiffL + '  <->  ' + Docs[W].DiffR;
  If Docs[W].Kind = DK_TEXT Then
  Begin
    If (SymDoc <> W) Or (SymSeq <> EditSeq) Then ScanSymbols(W);
    I := -1;
    For K := 0 To NSyms - 1 Do If Syms[K].Line <= Docs[W].CY Then I := K;
    If I >= 0 Then P := P + ' > ' + Syms[I].Name;
  End;
  X := GX1[G] + 8;
  TextAt(Hps, X, Y + 1, GX2[G] - 4, P, CLR_DARKGRAY, CLR_WHITE);
End;

{ --- une rangee de texte : la ligne I, morceau R (retour a la ligne) --- }
Var OccM : Array[0..256] Of Boolean;   { caracteres trouves (widget Rechercher) }

Procedure PaintLine(Hps, G, W, I, R, X1, Y, X2 : LongInt; Active : Boolean);
Var S, Run : String; K, C0, Fg, Bg, Fg0, Bg0, X, NC, Lc, Gw, Mk, MC, E, K0, K1, MS, ML, P, Ind, TS : LongInt;
  Sel, CurL, Fold : Boolean;
Begin
  Gw := GutW(W);
  CurL := Active And (I = Docs[W].CY) And Not HasSel(W);
  FillR(Hps, X1 + Gw, Y, X2, Y + ZH, CLR_WHITE);
  Mk := 0; MC := 0;
  If (I < Docs[W].NLines) And (NProbs > 0) Then Mk := ProbMark(Docs[W].FileName, I, MC);
  { marge : numero de ligne, pliage }
  FillR(Hps, X1, Y, X1 + Gw, Y + ZH, CLR_WHITE);
  If R = 0 Then
  Begin
    If SetLineNumbers And (I < Docs[W].NLines) Then
    Begin
      S := IStr(I + 1);
      If CurL Or (Active And (I = Docs[W].CY)) Then Fg := CLR_BLACK Else Fg := CLR_DARKGRAY;
      If Mk = MK_ERR Then Fg := CLR_RED Else If Mk = MK_WARN Then Fg := CLR_BROWN;
      TextZ(Hps, X1 + Gw - GUTF - Length(S) * ZW, Y, X1 + Gw - GUTF, S, Fg, CLR_WHITE);
    End;
    { triangle de pliage si la ligne suivante est plus en retrait }
    Fold := IsFolded(W, I);
    If Fold Then Arrow(Hps, X1 + Gw - GUTF + 1, Y, X1 + Gw - 2, Y + ZH, 3, CLR_BLACK)
    Else If (I + 1 < Docs[W].NLines) And (TrimR(GetLine(W, I)) <> '') Then
    Begin
      K := I + 1;
      While (K < Docs[W].NLines) And (K < I + 3) And (Trim(GetLine(W, K)) = '') Do Inc(K);
      If (K < Docs[W].NLines) And (Trim(GetLine(W, K)) <> '') And (IndentOf(GetLine(W, K)) > IndentOf(GetLine(W, I))) Then
        Arrow(Hps, X1 + Gw - GUTF + 1, Y, X1 + Gw - 2, Y + ZH, 1, CLR_DARKGRAY);
    End;
  End;
  If Mk > 0 Then
  Begin
    If Mk = MK_ERR Then FillR(Hps, X1, Y, X1 + 3, Y + ZH, CLR_RED) Else FillR(Hps, X1, Y, X1 + 3, Y + ZH, CLR_BROWN);
  End;
  If I >= Docs[W].NLines Then Exit;
  S := GetLine(W, I);
  ColorLine(W, I);
  NC := MaxI(1, (X2 - X1 - Gw - 4) Div ZW);
  If SetWordWrap Then
  Begin
    Lc := R * NC;
  End
  Else Lc := Docs[W].LeftC;
  X := X1 + Gw + 4;
  { occurrences de la recherche (widget ouvert) }
  FillChar(OccM, SizeOf(OccM), 0);
  If FindOn And (FindStr <> '') And (Docs[W].Kind = DK_TEXT) Then
  Begin
    P := 1;
    While MatchIn(FindStr, S, P, FCase, FWord, FRegex, MS, ML) Do
    Begin
      If ML = 0 Then Break;
      For K := MS To MinI(256, MS + ML - 1) Do OccM[K] := True;
      P := MS + ML;
      If P > Length(S) Then Break;
    End;
  End;
  Run := '';
  Fg0 := 0; Bg0 := 0;
  K0 := Lc + 1;
  K1 := MinI(Length(S) + 1, Lc + NC);
  For K := K0 To K1 Do
  Begin
    Sel := InSel(W, I, K - 1);
    If K > Length(S) Then
    Begin
      If Not Sel Or (SetWordWrap And (K > (R + 1) * NC)) Then Break;
      C0 := 32; Fg := CLR_WHITE; Bg := CLR_DARKBLUE;
    End
    Else
    Begin
      C0 := Ord(S[K]);
      If Sel Then Begin Fg := CLR_WHITE; Bg := CLR_DARKBLUE; End
      Else
      Begin
        Fg := Col[MinI(K, 256)]; Bg := CLR_WHITE;
        If OccM[MinI(K, 256)] Then Bg := CLR_YELLOW;
        If (MatchW = W) And (((I = MatchL1) And (K - 1 = MatchC1)) Or ((I = MatchL2) And (K - 1 = MatchC2))) Then
          Bg := CLR_PALEGRAY;
        If SetRenderWs And (C0 = 32) Then
        Begin
          C0 := 250;
          Fg := CLR_PALEGRAY;
        End;
      End;
    End;
    If (Run <> '') And ((Fg <> Fg0) Or (Bg <> Bg0)) Then
    Begin
      TextZ(Hps, X, Y, X2, Run, Fg0, Bg0);
      X := X + Length(Run) * ZW;
      Run := '';
    End;
    Run := Run + Chr(C0);
    Fg0 := Fg; Bg0 := Bg;
  End;
  If Run <> '' Then TextZ(Hps, X, Y, X2, Run, Fg0, Bg0);
  { ligne courante : cadre fin }
  If CurL Then
  Begin
    DrawLn(Hps, X1 + Gw, Y, X2 - 1, Y, CLR_PALEGRAY);
    DrawLn(Hps, X1 + Gw, Y + ZH - 1, X2 - 1, Y + ZH - 1, CLR_PALEGRAY);
  End;
  { guides de retrait }
  TS := TabSz(W);
  Ind := IndentOf(S);
  If Trim(S) = '' Then
  Begin
    K := I + 1;
    While (K < Docs[W].NLines) And (K < I + 50) And (Trim(GetLine(W, K)) = '') Do Inc(K);
    If K < Docs[W].NLines Then Ind := IndentOf(GetLine(W, K)) Else Ind := 0;
  End;
  If (R = 0) And (TS > 0) Then
  Begin
    K := TS;
    While K < Ind Do
    Begin
      If (K >= Lc) And (K < Lc + NC) Then
      Begin
        E := X1 + Gw + 4 + (K - Lc) * ZW;
        P := Y;
        While P < Y + ZH Do
        Begin
          DrawLn(Hps, E, P, E, P, CLR_PALEGRAY);
          P := P + 2;
        End;
      End;
      K := K + TS;
    End;
  End;
  If IsFolded(W, I) And (R = 0) Then
  Begin
    X := X1 + Gw + 4 + (Length(S) - Lc + 1) * ZW;
    If X < X2 - 3 * ZW Then TextZ(Hps, X, Y, X2, '...', CLR_DARKGRAY, CLR_PALEGRAY);
  End;
  { soulignement du probleme }
  If (Mk > 0) And (MC >= 1) And (R = 0) Then
  Begin
    E := MC;
    While (E < Length(S)) And IsIdCh(S[E + 1]) Do Inc(E);
    If E < MC Then E := MC;
    K := X1 + Gw + 4 + (MC - 1 - Lc) * ZW;
    X := X1 + Gw + 4 + (E - Lc) * ZW;
    If K < X1 + Gw + 4 Then K := X1 + Gw + 4;
    If X > X2 Then X := X2;
    If X > K Then
    Begin
      If Mk = MK_ERR Then C0 := CLR_RED Else C0 := CLR_BROWN;
      P := K;
      While P < X Do
      Begin
        DrawLn(Hps, P, Y + ZH - 2 + (P Div 2) Mod 2, MinI(P + 1, X - 1), Y + ZH - 2 + (P Div 2) Mod 2, C0);
        P := P + 2;
      End;
    End;
  End;
  { curseur }
  If Active And (I = Docs[W].CY) And (Docs[W].CX >= Lc) And (Docs[W].CX < Lc + NC + Ord(SetWordWrap And (Docs[W].CX = Lc + NC))) Then
    If Not SetWordWrap Or (Docs[W].CX < (R + 1) * NC) Or ((Docs[W].CX = (R + 1) * NC) And (Docs[W].CX >= Length(S))) Then
    Begin
      X := X1 + Gw + 4 + (Docs[W].CX - Lc) * ZW;
      If InsMode Then FillR(Hps, X, Y, X + 2, Y + ZH, CLR_BLACK)
      Else
      Begin
        If Docs[W].CX < Length(S) Then C0 := Ord(S[Docs[W].CX + 1]) Else C0 := 32;
        TextZ(Hps, X, Y, X2, Chr(C0), CLR_WHITE, CLR_BLACK);
      End;
    End;
End;

Procedure ThumbOf(Len, Total, Vis0, Pos0 : LongInt; Var TPos, TSize : LongInt);
Begin
  If Total <= 0 Then Total := 1;
  TSize := Len * Vis0 Div MaxI(Total, Vis0);
  If TSize < 12 Then TSize := 12;
  If TSize > Len Then TSize := Len;
  If Total > Vis0 Then TPos := (Len - TSize) * Pos0 Div MaxI(1, Total - Vis0) Else TPos := 0;
  If TPos > Len - TSize Then TPos := Len - TSize;
  If TPos < 0 Then TPos := 0;
End;

Procedure PaintVScroll(Hps, X, Y1, Y2, Total, Vis0, Pos0 : LongInt);
Var TP, TS : LongInt;
Begin
  FillR(Hps, X, Y1, X + SBW, Y2, CLR_PALEGRAY);
  DrawLn(Hps, X, Y1, X, Y2 - 1, CLR_DARKGRAY);
  If Total <= Vis0 Then Exit;
  ThumbOf(Y2 - Y1, Total, Vis0, Pos0, TP, TS);
  FillR(Hps, X + 2, Y1 + TP, X + SBW - 1, Y1 + TP + TS, CLR_PALEGRAY);
  Bevel(Hps, X + 2, Y1 + TP, X + SBW - 1, Y1 + TP + TS, True);
End;

Procedure PaintMinimap(Hps, G, W, X1, Y1, X2, Y2 : LongInt);
Var N, Top, I, Y, L, C, R : LongInt; S : String;
Begin
  FillR(Hps, X1, Y1, X2, Y2, CLR_WHITE);
  DrawLn(Hps, X1, Y1, X1, Y2 - 1, CLR_PALEGRAY);
  N := (Y2 - Y1) Div 2;
  R := Rows(G);
  Top := 0;
  If Docs[W].NLines > N Then
  Begin
    Top := Docs[W].TopL - (N - R) Div 2;
    If Top > Docs[W].NLines - N Then Top := Docs[W].NLines - N;
    If Top < 0 Then Top := 0;
  End;
  { region visible }
  Y := Y1 + (Docs[W].TopL - Top) * 2;
  FillR(Hps, X1 + 1, MaxI(Y1, Y), X2, MinI(Y2, Y + R * 2), CLR_PALEGRAY);
  For I := 0 To N - 1 Do
  Begin
    If Top + I >= Docs[W].NLines Then Break;
    S := GetLine(W, Top + I);
    L := Length(TrimR(S));
    If L = 0 Then Continue;
    C := IndentOf(S);
    If Copy(Trim(S), 1, 2) = '//' Then R := CLR_DARKGREEN Else If C = 0 Then R := CLR_DARKBLUE Else R := CLR_DARKGRAY;
    Y := Y1 + I * 2;
    DrawLn(Hps, X1 + 3 + C Div 2, Y, MinI(X2 - 2, X1 + 3 + L Div 2), Y, R);
  End;
End;

{ page d'accueil }
Procedure WelLink(Hps, X, Y : LongInt; S : String; Cmd : LongInt; Ic : LongInt);
Begin
  If Ic >= 0 Then DrawIconBg(Hps, Ic, X, Y, $FFFFFF);
  TextAt(Hps, X + 20, Y, X + 20 + Length(S) * CHW, S, CLR_BLUE, CLR_WHITE);
  If NWelL < 24 Then
  Begin
    WelLX1[NWelL] := X; WelLY1[NWelL] := Y; WelLX2[NWelL] := X + 20 + Length(S) * CHW; WelLY2[NWelL] := Y + 16;
    WelLCmd[NWelL] := Cmd;
    Inc(NWelL);
  End;
End;

Procedure PaintWelcome(Hps, G, X1, Y1, X2, Y2 : LongInt);
Var X, Y, K, N, XR : LongInt; S : String;
Begin
  FillR(Hps, X1, Y1, X2, Y2, CLR_WHITE);
  NWelL := 0;
  X := X1 + 24;
  Y := Y1 + 16;
  { logo : deux crochets bleus }
  FillR(Hps, X, Y, X + 6, Y + 34, CLR_DARKBLUE);
  FillR(Hps, X, Y, X + 16, Y + 6, CLR_DARKBLUE);
  FillR(Hps, X, Y + 28, X + 16, Y + 34, CLR_DARKBLUE);
  FillR(Hps, X + 30, Y, X + 36, Y + 34, CLR_BLUE);
  FillR(Hps, X + 20, Y, X + 36, Y + 6, CLR_BLUE);
  FillR(Hps, X + 20, Y + 28, X + 36, Y + 34, CLR_BLUE);
  TextZ(Hps, X + 48, Y, X2, '', 0, 0);
  ZW := 12; ZH := 24;
  TextZ(Hps, X + 48, Y - 2, X2 - 4, PRODUCT, CLR_BLACK, CLR_WHITE);
  ApplyZoom;
  TextAt(Hps, X + 48, Y + 22, X2 - 4, L2(''#144'dition '#130'volu'#130'e pour OS2-Zero', 'Editing evolved, for OS2-Zero'), CLR_DARKGRAY, CLR_WHITE);
  Y := Y + 52;
  XR := X1 + (X2 - X1) Div 2 + 8;
  TextAt(Hps, X, Y, XR - 8, L2('D'#130'marrer', 'Start'), CLR_BLACK, CLR_WHITE);
  Y := Y + 22;
  WelLink(Hps, X, Y, L2('Nouveau fichier...', 'New File...'), 1, IC_PLUS); Y := Y + 20;
  WelLink(Hps, X, Y, L2('Ouvrir un fichier...', 'Open File...'), 2, IC_FILE); Y := Y + 20;
  WelLink(Hps, X, Y, L2('Ouvrir un dossier...', 'Open Folder...'), 3, IC_FOLDER); Y := Y + 20;
  WelLink(Hps, X, Y, L2('Cloner un d'#130'p'#147't Git...', 'Clone Git Repository...'), 4, IC_SCM); Y := Y + 20;
  WelLink(Hps, X, Y, L2('Ouvrir un espace de travail...', 'Open Workspace...'), 5, IC_FILES); Y := Y + 30;
  TextAt(Hps, X, Y, XR - 8, L2('R'#130'cent', 'Recent'), CLR_BLACK, CLR_WHITE);
  Y := Y + 22;
  N := 0;
  For K := 1 To MAXREC Do
    If (RecDirs[K] <> '') And (N < 5) And (Y < Y2 - 40) Then
    Begin
      S := RecDirs[K];
      If (Length(S) > 3) And (S[Length(S)] = '\') Then S := Copy(S, 1, Length(S) - 1);
      WelLink(Hps, X, Y, NameOf(S), 100 + K, -1);
      TextAt(Hps, X + 24 + Length(NameOf(S)) * CHW + 8, Y, XR - 4, DirOf(S), CLR_DARKGRAY, CLR_WHITE);
      Y := Y + 18;
      Inc(N);
    End;
  If N = 0 Then
  Begin
    TextAt(Hps, X, Y, XR - 4, L2('Aucun dossier r'#130'cent.', 'No recent folders.'), CLR_DARKGRAY, CLR_WHITE);
    Y := Y + 18;
  End
  Else
  Begin
    WelLink(Hps, X, Y, L2('Plus...', 'More...'), 6, -1);
  End;
  { colonne de droite : aide }
  If X2 - XR > 200 Then
  Begin
    Y := Y1 + 68;
    TextAt(Hps, XR, Y, X2 - 4, L2('Aide', 'Help'), CLR_BLACK, CLR_WHITE);
    Y := Y + 22;
    WelLink(Hps, XR, Y, L2('Afficher toutes les commandes', 'Show All Commands'), 7, IC_GEAR); Y := Y + 20;
    TextAt(Hps, XR + 20, Y, X2 - 4, 'Ctrl+Maj+P', CLR_DARKGRAY, CLR_WHITE); Y := Y + 20;
    WelLink(Hps, XR, Y, L2('Raccourcis clavier', 'Keyboard Shortcuts'), 8, IC_INFO); Y := Y + 20;
    WelLink(Hps, XR, Y, L2('Param'#138'tres', 'Settings'), 9, IC_GEAR); Y := Y + 20;
    WelLink(Hps, XR, Y, L2('Options de la ligne de commande', 'Command Line Options'), 10, IC_CMD); Y := Y + 20;
    WelLink(Hps, XR, Y, L2('Terminal int'#130'gr'#130, 'Integrated Terminal'), 11, IC_TERM); Y := Y + 20;
  End;
  { case a cocher }
  Y := Y2 - 24;
  FillR(Hps, X, Y + 2, X + 12, Y + 14, CLR_WHITE);
  Frame1(Hps, X, Y + 2, X + 12, Y + 14, CLR_BLACK);
  If SetWelcome Then TextAt(Hps, X + 2, Y, X + 12, 'x', CLR_BLACK, CLR_WHITE);
  TextAt(Hps, X + 18, Y, X2 - 4, L2('Afficher la page d''accueil au d'#130'marrage', 'Show welcome page on startup'), CLR_BLACK, CLR_WHITE);
  If NWelL < 24 Then
  Begin
    WelLX1[NWelL] := X; WelLY1[NWelL] := Y; WelLX2[NWelL] := X2 - 4; WelLY2[NWelL] := Y + 16;
    WelLCmd[NWelL] := 12;
    Inc(NWelL);
  End;
End;

{ page de details d'une extension (onglet "Extension : nom", comme
  l'onglet de details de VS Code) : en-tete fixe (plaque, nom,
  identifiant, version, editeur, bouton Desactiver/Activer et etat),
  puis un corps qui defile (Haut, Bas, Page, Debut, Fin, ou les petites
  fleches a droite) : description, langages et extensions de fichiers,
  fonctions (coloration, plan, commentaire, Executer avec la commande
  exacte de ToolFor), outils d'OS2-Zero trouves ou non, commandes et
  lien vers un exemple. }
Var
  ExtInfoI : LongInt;                  { extension montree }
  ExtInfoTop : LongInt;                { premiere rangee du corps (defilement) }
  ExtInfoRows, ExtInfoVis : LongInt;   { rangees du corps, rangees visibles }
  ExtLX1, ExtLY1, ExtLX2, ExtLY2, ExtLCmd : Array[0..7] Of LongInt;   { liens et bouton }
  NExtL : LongInt;

Procedure ExtLinkAdd(X1, Y1, X2, Y2, Cmd : LongInt);
Begin
  If NExtL >= 8 Then Exit;
  ExtLX1[NExtL] := X1; ExtLY1[NExtL] := Y1; ExtLX2[NExtL] := X2; ExtLY2[NExtL] := Y2;
  ExtLCmd[NExtL] := Cmd;
  Inc(NExtL);
End;

Procedure PaintExtInfo(Hps, X1, Y1, X2, Y2 : LongInt);
Var I, J, L, X, Y, Top, BTop, Wd, K, Bg : LongInt; S, T, P, Prog, Args, Exe : String; Interp, On : Boolean;

  Function Vis : Boolean;
  Begin
    Vis := (Y - Top >= BTop) And (Y - Top + 16 <= Y2);
  End;

  { une rangee du corps }
  Procedure ELn(Xa : LongInt; S : String; Fg : LongInt);
  Begin
    If Vis Then TextAt(Hps, Xa, Y - Top, X2 - 16, S, Fg, CLR_WHITE);
    Y := Y + 16;
  End;

  { paragraphe coupe aux blancs ; les rangees suivantes sont en retrait de Ind }
  Procedure Para(Xa, Ind : LongInt; S : String; Fg : LongInt);
  Var N, Q : LongInt;
  Begin
    N := MaxI(10, (X2 - 16 - Xa) Div CHW);
    While Length(S) > N Do
    Begin
      Q := N + 1;
      While (Q > 1) And (S[Q] <> ' ') Do Dec(Q);
      If Q <= 1 Then Q := N + 1;
      ELn(Xa, Copy(S, 1, Q - 1), Fg);
      S := Copy(S, Q, 255);
      While (S <> '') And (S[1] = ' ') Do Delete(S, 1, 1);
      If Ind > 0 Then
      Begin
        Xa := Xa + Ind;
        N := MaxI(10, (X2 - 16 - Xa) Div CHW);
        Ind := 0;
      End;
    End;
    If S <> '' Then ELn(Xa, S, Fg);
  End;

  Procedure Head(S : String);
  Begin
    Y := Y + 6;
    If Vis Then
    Begin
      TextAt(Hps, X1 + 16, Y - Top, X2 - 16, S, CLR_DARKBLUE, CLR_WHITE);
      DrawLn(Hps, X1 + 16, Y - Top + 16, X2 - 20, Y - Top + 16, CLR_PALEGRAY);
    End;
    Y := Y + 20;
  End;

  Procedure Link(Xa : LongInt; S : String; Cmd : LongInt);
  Var Xb : LongInt;
  Begin
    Xb := MinI(X2 - 16, Xa + Length(S) * CHW);
    If Vis Then
    Begin
      TextAt(Hps, Xa, Y - Top, X2 - 16, S, CLR_BLUE, CLR_WHITE);
      DrawLn(Hps, Xa, Y - Top + 15, Xb - 1, Y - Top + 15, CLR_BLUE);
      ExtLinkAdd(Xa, Y - Top, Xb, Y - Top + 16, Cmd);
    End;
    Y := Y + 16;
  End;

Begin
  FillR(Hps, X1, Y1, X2, Y2, CLR_WHITE);
  NExtL := 0;
  I := ExtInfoI;
  If (I < 0) Or (I >= NEXT) Then Exit;
  On := ExtActive(I);
  { --- en-tete --- }
  X := X1 + 16;
  Y := Y1 + 10;
  If On Then Bg := CLR_DARKBLUE Else Bg := CLR_DARKGRAY;
  FillR(Hps, X, Y, X + 48, Y + 48, Bg);
  Bevel(Hps, X, Y, X + 48, Y + 48, True);
  TextCenter(Hps, X, Y + 16, X + 48, Y + 32, ExtAbbr[I], CLR_WHITE, Bg);
  X := X + 64;
  TextZ(Hps, X, Y, X2, '', 0, 0);
  ZW := 12; ZH := 24;
  TextZ(Hps, X, Y - 4, X2 - 4, Acc(ExtNames[I]), CLR_BLACK, CLR_WHITE);
  ApplyZoom;
  TextAt(Hps, X, Y + 20, X2 - 4, ExtIds[I] + '   v' + VERSION, CLR_DARKGRAY, CLR_WHITE);
  TextAt(Hps, X, Y + 36, X2 - 4, 'OS2-Zero  |  ' + L2('Int'#130'gr'#130'e', 'Built-in') + '  |  ' + ExtCat[I], CLR_DARKGRAY, CLR_WHITE);
  Y := Y + 58;
  If (I = EX_GIT) Or (I = EX_THEME) Then
    TextAt(Hps, X, Y + 3, X2 - 4, L2('Activ'#130'e (toujours : n'#130'cessaire '#133' l'''#130'diteur)', 'Enabled (always: required by the editor)'), CLR_DARKGREEN, CLR_WHITE)
  Else
  Begin
    If ExtOff[I] Or ExtOffCli[I] Then S := L2('Activer', 'Enable') Else S := L2('D'#130'sactiver', 'Disable');
    Wd := Length(S) * CHW + 24;
    FillR(Hps, X, Y, X + Wd, Y + 22, CLR_PALEGRAY);
    Frame1(Hps, X - 1, Y - 1, X + Wd + 1, Y + 23, CLR_BLACK);
    Bevel(Hps, X, Y, X + Wd, Y + 22, True);
    TextCenter(Hps, X, Y + 3, X + Wd, Y + 19, S, CLR_BLACK, CLR_PALEGRAY);
    ExtLinkAdd(X - 1, Y - 1, X + Wd + 1, Y + 23, 1);
    If On Then TextAt(Hps, X + Wd + 12, Y + 3, X2 - 4, L2('Install'#130'e, activ'#130'e', 'Installed, enabled'), CLR_DARKGREEN, CLR_WHITE)
    Else If ExtDisabled Then
      TextAt(Hps, X + Wd + 12, Y + 3, X2 - 4, L2('D'#130'sactiv'#130'e (--disable-extensions)', 'Disabled (--disable-extensions)'), CLR_RED, CLR_WHITE)
    Else If ExtOffCli[I] Then
      TextAt(Hps, X + Wd + 12, Y + 3, X2 - 4, L2('D'#130'sactiv'#130'e (--disable-extension)', 'Disabled (--disable-extension)'), CLR_RED, CLR_WHITE)
    Else TextAt(Hps, X + Wd + 12, Y + 3, X2 - 4, L2('Install'#130'e, d'#130'sactiv'#130'e', 'Installed, disabled'), CLR_RED, CLR_WHITE);
  End;
  Y := Y + 30;
  { onglet DETAILS (a la maniere des carnets) }
  DrawLn(Hps, X1 + 8, Y + 19, X2 - 8, Y + 19, CLR_DARKGRAY);
  FillR(Hps, X1 + 16, Y, X1 + 16 + 10 * CHW, Y + 20, CLR_PALEGRAY);
  Bevel(Hps, X1 + 16, Y, X1 + 16 + 10 * CHW, Y + 20, True);
  TextCenter(Hps, X1 + 16, Y + 2, X1 + 16 + 10 * CHW, Y + 18, L2('D'#144'TAILS', 'DETAILS'), CLR_BLACK, CLR_PALEGRAY);
  BTop := Y + 22;
  { --- corps (defile) --- }
  ExtInfoVis := MaxI(1, (Y2 - BTop) Div 16);
  If ExtInfoTop < 0 Then ExtInfoTop := 0;
  Top := ExtInfoTop * 16;
  Y := BTop;
  Head('Description');
  Para(X1 + 16, 0, L2(ExtDescF[I], ExtDescE[I]), CLR_BLACK);
  If ExtNLang(I) > 0 Then
  Begin
    Head(L2('Langages et fichiers pris en charge', 'Languages and supported files'));
    For J := 0 To ExtNLang(I) - 1 Do
    Begin
      L := ExtLang(I, J);
      Para(X1 + 16, 16, LangName[L] + ' (' + LangId[L] + ') :' + TrimR(LangExt[L]), CLR_BLACK);
    End;
    Head(L2('Fonctions', 'Features'));
    If On Then K := CLR_BLACK Else K := CLR_DARKGRAY;
    Para(X1 + 16, 16, #7' ' + L2('Coloration syntaxique : ', 'Syntax highlighting: ') + L2(ExtSynF[I], ExtSynE[I]), K);
    Para(X1 + 16, 16, #7' ' + L2('Plan, fil d''Ariane et symboles (Ctrl+Maj+O, "@" de Ctrl+P)', 'Outline, breadcrumbs and symbols (Ctrl+Shift+O, "@" in Ctrl+P)'), K);
    L := ExtLang(I, 0);
    If LangCmt[L] <> '' Then T := TrimR(LangCmt[L]) Else If LangBlkO[L] <> '' Then T := LangBlkO[L] + ' ' + LangBlkC[L] Else T := '';
    If T <> '' Then
      Para(X1 + 16, 16, #7' ' + L2('Commenter la ligne (Ctrl+K Ctrl+C) : ', 'Toggle line comment (Ctrl+K Ctrl+C): ') + T, K);
    { Executer : la commande exacte pour un fichier de chaque langage }
    For J := 0 To ExtNLang(I) - 1 Do
    Begin
      L := ExtLang(I, J);
      T := Trim(LangExt[L]);
      T := Copy(T, 1, Pos(' ', T + ' ') - 1);
      If (T <> '') And ToolFor('FICHIER' + T, Prog, Args, Exe, Interp) Then
      Begin
        If Interp Then S := L2('Ex'#130'cuter (Ctrl+F5, F5) : ', 'Run (Ctrl+F5, F5): ')
        Else S := L2('Compiler et ex'#130'cuter (Ctrl+F5, F5) : ', 'Build and run (Ctrl+F5, F5): ');
        S := S + Prog + ' ' + Args;
        If Not Interp Then S := S + L2(', puis ', ', then ') + Exe + L2(' dans une session OS/2 en fen'#130'tre', ' in a windowed OS/2 session')
        Else S := S + L2(' dans le terminal', ' in the terminal');
        Para(X1 + 16, 16, #7' ' + S, K);
      End;
    End;
  End;
  If ExtTool[I] <> '' Then
  Begin
    Head(L2('Outils d''OS2-Zero', 'OS2-Zero tools'));
    T := ExtTool[I] + ' ';
    While Pos(' ', T) > 1 Do
    Begin
      S := Copy(T, 1, Pos(' ', T) - 1);
      T := Copy(T, Pos(' ', T) + 1, 255);
      P := ToolPath(S);
      If P <> '' Then ELn(X1 + 16, S + ' : ' + P, CLR_BLACK)
      Else ELn(X1 + 16, S + L2(' : introuvable (ni '#133' c'#147't'#130' de CODE.EXE, ni dans C:\, ni dans le PATH)', ': not found'), CLR_RED);
    End;
  End;
  Head(L2('Commandes et raccourcis', 'Commands and shortcuts'));
  If I = EX_GIT Then
  Begin
    ELn(X1 + 16, L2('Ctrl+Maj+G   Contr'#147'le de code source', 'Ctrl+Shift+G   Source Control'), CLR_BLACK);
    ELn(X1 + 16, L2('Ctrl+Entr'#130'e  Valider (message de validation)', 'Ctrl+Enter     Commit'), CLR_BLACK);
  End
  Else If ExtNLang(I) > 0 Then
  Begin
    If ExtTool[I] <> '' Then
    Begin
      ELn(X1 + 16, L2('Ctrl+F5      Ex'#130'cuter sans d'#130'bogage', 'Ctrl+F5        Run Without Debugging'), CLR_BLACK);
      ELn(X1 + 16, L2('F5           D'#130'marrer (launch.json ou Ctrl+F5)', 'F5             Start (launch.json or Ctrl+F5)'), CLR_BLACK);
    End;
    ELn(X1 + 16, L2('Ctrl+K M     Changer le mode de langage', 'Ctrl+K M       Change Language Mode'), CLR_BLACK);
    ELn(X1 + 16, L2('Ctrl+Maj+O   Atteindre le symbole', 'Ctrl+Shift+O   Go to Symbol'), CLR_BLACK);
  End;
  ELn(X1 + 16, L2('Ctrl+Maj+X   Vue Extensions', 'Ctrl+Shift+X   Extensions view'), CLR_BLACK);
  If (ExtSample[I] <> '') And FileExists(ExtSample[I]) Then
  Begin
    Y := Y + 6;
    Link(X1 + 16, L2('Ouvrir l''exemple ', 'Open sample ') + ExtSample[I], 2);
  End;
  ExtInfoRows := (Y - BTop + 15) Div 16;
  If ExtInfoTop > MaxI(0, ExtInfoRows - ExtInfoVis) Then ExtInfoTop := MaxI(0, ExtInfoRows - ExtInfoVis);
  { petites fleches de defilement a droite (cliquables) }
  If ExtInfoTop > 0 Then
  Begin
    Arrow(Hps, X2 - 14, BTop + 2, X2 - 2, BTop + 16, 0, CLR_BLACK);
    ExtLinkAdd(X2 - 16, BTop, X2, BTop + 18, 3);
  End;
  If Y - Top > Y2 Then
  Begin
    Arrow(Hps, X2 - 14, Y2 - 16, X2 - 2, Y2 - 2, 1, CLR_BLACK);
    ExtLinkAdd(X2 - 16, Y2 - 18, X2, Y2, 4);
  End;
End;

{ document de diff : cote a cote (ou en ligne) }
Procedure PaintDiff(Hps, G, W, X1, Y1, X2, Y2 : LongInt);
Var R, Row, Y, K, Xm, Bg, NR, LnA, LnB, I, Sub, Kd : LongInt; S, Pf : String;

  Procedure Half(XA, XB, Line, Kind, Num : LongInt; Left : Boolean);
  Var Bc, Fc : LongInt; T : String;
  Begin
    Bc := CLR_WHITE;
    If Kind = 3 Then
    Begin
      If Left Then Bc := CLR_PINK Else Bc := CLR_GREEN;
    End
    Else If (Kind = 1) Then
    Begin
      If Left Then Bc := CLR_PINK Else Bc := CLR_PALEGRAY;
    End
    Else If Kind = 2 Then
    Begin
      If Left Then Bc := CLR_PALEGRAY Else Bc := CLR_GREEN;
    End;
    FillR(Hps, XA, Y, XB, Y + ZH, Bc);
    If (Num > 0) And Not (((Kind = 1) And Not Left) Or ((Kind = 2) And Left)) Then
    Begin
      T := IStr(Num);
      TextZ(Hps, XA + 4 * ZW - Length(T) * ZW, Y, XA + 5 * ZW, T, CLR_DARKGRAY, Bc);
    End;
    If ((Kind = 1) And Not Left) Or ((Kind = 2) And Left) Then Exit;
    T := Copy(GetLine(W, Line), Docs[W].LeftC + 1, 255);
    If Kind <> 0 Then Fc := CLR_BLACK Else Fc := CLR_BLACK;
    TextZ(Hps, XA + 6 * ZW, Y, XB, T, Fc, Bc);
  End;

Begin
  FillR(Hps, X1, Y1, X2, Y2, CLR_WHITE);
  NR := Docs[W].DiffRows;
  R := (Y2 - Y1) Div ZH;
  { numeros de ligne : compter jusqu'a la premiere rangee montree }
  LnA := 0; LnB := 0;
  If Not DiffInline Then
  Begin
    For Row := 0 To MinI(Docs[W].TopL, NR) - 1 Do
    Begin
      Kd := DiffKind(W, Row);
      If Kd <> 2 Then Inc(LnA);
      If Kd <> 1 Then Inc(LnB);
    End;
    Xm := X1 + (X2 - X1) Div 2;
    Y := Y1;
    Row := Docs[W].TopL;
    For K := 0 To R - 1 Do
    Begin
      If Row >= NR Then Break;
      Kd := DiffKind(W, Row);
      If Kd <> 2 Then Inc(LnA);
      If Kd <> 1 Then Inc(LnB);
      Half(X1, Xm - 1, Row * 2, Kd, LnA, True);
      Half(Xm + 1, X2, Row * 2 + 1, Kd, LnB, False);
      If Row = Docs[W].CY Then Frame1(Hps, X1, Y, X2, Y + ZH, CLR_DARKGRAY);
      Y := Y + ZH;
      Inc(Row);
    End;
    DrawLn(Hps, Xm, Y1, Xm, Y2 - 1, CLR_DARKGRAY);
  End
  Else
  Begin
    { en ligne : rangee modifiee = deux lignes (-, +) ; TopL compte les rangees }
    Y := Y1;
    Row := Docs[W].TopL;
    For Row := 0 To MinI(Docs[W].TopL, NR) - 1 Do
    Begin
      Kd := DiffKind(W, Row);
      If Kd <> 2 Then Inc(LnA);
      If Kd <> 1 Then Inc(LnB);
    End;
    Row := Docs[W].TopL;
    While (Y < Y2 - ZH + 1) And (Row < NR) Do
    Begin
      Kd := DiffKind(W, Row);
      For Sub := 0 To 1 Do
      Begin
        If Y >= Y2 - ZH + 1 Then Break;
        If (Kd = 0) And (Sub = 1) Then Break;
        If (Kd = 1) And (Sub = 1) Then Break;
        If (Kd = 2) And (Sub = 0) Then Continue;
        If (Kd = 0) Then Begin Bg := CLR_WHITE; Pf := ' '; I := Row * 2 + 1; Inc(LnA); Inc(LnB); End
        Else If Sub = 0 Then Begin Bg := CLR_PINK; Pf := '-'; I := Row * 2; Inc(LnA); End
        Else Begin Bg := CLR_GREEN; Pf := '+'; I := Row * 2 + 1; Inc(LnB); End;
        FillR(Hps, X1, Y, X2, Y + ZH, Bg);
        If Pf <> '+' Then S := IStr(LnA) Else S := '';
        TextZ(Hps, X1 + 4 * ZW - Length(S) * ZW, Y, X2, S, CLR_DARKGRAY, Bg);
        If Pf <> '-' Then S := IStr(LnB) Else S := '';
        TextZ(Hps, X1 + 9 * ZW - Length(S) * ZW, Y, X2, S, CLR_DARKGRAY, Bg);
        TextZ(Hps, X1 + 10 * ZW, Y, X2, Pf + ' ' + Copy(GetLine(W, I), Docs[W].LeftC + 1, 255), CLR_BLACK, Bg);
        If Row = Docs[W].CY Then Frame1(Hps, X1, Y, X2, Y + ZH, CLR_DARKGRAY);
        Y := Y + ZH;
      End;
      Inc(Row);
    End;
  End;
End;

Procedure PaintGroup(Hps, G : LongInt);
Var W, X1, Y1, X2, Y2, Y, I, R, Rw, N, Act, K : LongInt;
Begin
  PaintTabs(Hps, G);
  W := GrpDoc(G);
  If W < 0 Then
  Begin
    FillR(Hps, GX1[G], GY1[G] + TABH, GX2[G], GY2[G], CLR_PALEGRAY);
    Y := GY1[G] + (GY2[G] - GY1[G]) Div 2 - 60;
    { filigrane : le logo et les raccourcis }
    TextCenter(Hps, GX1[G], Y, GX2[G], Y + 20, PRODUCT, CLR_DARKGRAY, CLR_PALEGRAY);
    TextCenter(Hps, GX1[G], Y + 30, GX2[G], Y + 50, L2('Afficher toutes les commandes   Ctrl+Maj+P', 'Show All Commands   Ctrl+Shift+P'), CLR_DARKGRAY, CLR_PALEGRAY);
    TextCenter(Hps, GX1[G], Y + 50, GX2[G], Y + 70, L2('Atteindre le fichier            Ctrl+P', 'Go to File            Ctrl+P'), CLR_DARKGRAY, CLR_PALEGRAY);
    TextCenter(Hps, GX1[G], Y + 70, GX2[G], Y + 90, L2('Rechercher dans les fichiers  Ctrl+Maj+F', 'Find in Files       Ctrl+Shift+F'), CLR_DARKGRAY, CLR_PALEGRAY);
    TextCenter(Hps, GX1[G], Y + 90, GX2[G], Y + 110, L2('Afficher/masquer le terminal   Ctrl+'#151, 'Toggle Terminal       Ctrl+`'), CLR_DARKGRAY, CLR_PALEGRAY);
    Exit;
  End;
  UseView(G);
  PaintCrumbs(Hps, G);
  TextRect(G, X1, Y1, X2, Y2);
  If Docs[W].Kind = DK_WELCOME Then
  Begin
    PaintWelcome(Hps, G, GX1[G], Y1 - BRH, GX2[G], GY2[G]);
    Exit;
  End;
  If Docs[W].Kind = DK_EXTINFO Then
  Begin
    PaintExtInfo(Hps, GX1[G], Y1 - BRH, GX2[G], GY2[G]);
    Exit;
  End;
  If Docs[W].Kind = DK_DIFF Then
  Begin
    PaintDiff(Hps, G, W, X1, Y1, X2, Y2);
    PaintVScroll(Hps, X2, Y1, Y2, Docs[W].DiffRows, Rows(G), Docs[W].TopL);
    If MiniOn Then FillR(Hps, X2 + SBW, Y1, GX2[G], GY2[G], CLR_WHITE);
    If Not SetWordWrap Then FillR(Hps, X1, Y2, GX2[G], GY2[G], CLR_PALEGRAY);
    Exit;
  End;
  If (G = CurGrp) And (Focus = FA_EDITOR) Then FindMatch(W) Else MatchW := -1;
  Y := Y1;
  I := Docs[W].TopL;
  If Hidden(W, I) Then I := PrevVis(W, I);
  Act := Ord((G = CurGrp) And (Focus = FA_EDITOR) And Not QiOn);
  N := 0;
  While Y + ZH <= Y2 + ZH - 1 Do
  Begin
    If I >= Docs[W].NLines Then
    Begin
      FillR(Hps, X1, Y, X2, MinI(Y2, Y + ZH), CLR_WHITE);
      Y := Y + ZH;
      Continue;
    End;
    Rw := LineRows(G, W, I);
    For R := 0 To Rw - 1 Do
    Begin
      If Y >= Y2 Then Break;
      PaintLine(Hps, G, W, I, R, X1, Y, X2, Act = 1);
      Y := Y + ZH;
    End;
    I := NextVis(W, I);
    Inc(N);
    If N > 400 Then Break;
  End;
  { la derniere rangee partielle est coupee par la barre }
  K := Docs[W].NLines;
  PaintVScroll(Hps, X2, Y1, Y2, K + Rows(G) - 1, Rows(G), Docs[W].TopL);
  If MiniOn Then PaintMinimap(Hps, G, W, X2 + SBW, Y1, GX2[G], Y2);
  If Not SetWordWrap Then
  Begin
    FillR(Hps, X1, Y2, GX2[G], GY2[G], CLR_PALEGRAY);
    DrawLn(Hps, X1, Y2, GX2[G] - 1, Y2, CLR_DARKGRAY);
    If Docs[W].LeftC > 0 Then
    Begin
      K := (X2 - X1) * Docs[W].LeftC Div MAXLEN;
      FillR(Hps, X1 + K, Y2 + 2, X1 + K + 40, GY2[G] - 1, CLR_PALEGRAY);
      Bevel(Hps, X1 + K, Y2 + 2, X1 + K + 40, GY2[G] - 1, True);
    End
    Else
    Begin
      FillR(Hps, X1, Y2 + 2, X1 + 40, GY2[G] - 1, CLR_PALEGRAY);
      Bevel(Hps, X1, Y2 + 2, X1 + 40, GY2[G] - 1, True);
    End;
  End;
End;

{ ==================================================================== }
{ Panneau : PROBLEMES, SORTIE, TERMINAL                                  }
{ ==================================================================== }

Var
  ProbRow : Array[0..MAXPROB * 2] Of LongInt;   { >= 0 probleme ; < 0 : -(premier probleme du fichier + 1) }
  NProbRow : LongInt;
  PanTabX : Array[0..2] Of LongInt;
  TermSelX1, TermSelX2 : LongInt;

Procedure ProbRowsBuild;
Var K, J : LongInt; Seen : Boolean;
Begin
  NProbRow := 0;
  For K := 0 To NProbs - 1 Do
  Begin
    Seen := False;
    For J := 0 To K - 1 Do If SameName(Probs[J].FileName, Probs[K].FileName) Then Seen := True;
    If Seen Then Continue;
    ProbRow[NProbRow] := -(K + 1);
    Inc(NProbRow);
    For J := K To NProbs - 1 Do
      If SameName(Probs[J].FileName, Probs[K].FileName) Then
      Begin
        ProbRow[NProbRow] := J;
        Inc(NProbRow);
      End;
  End;
End;

Function TermName(T : LongInt) : String;
Begin
  TermName := IStr(T + 1) + ': ' + Terms[T].Title;
End;

Procedure PaintPanel(Hps : LongInt);
Var X, Y, K, I, R, Fg, Bg, E, Wn, N, T, Row, Top, C, A, Ic : LongInt; S : String;
Begin
  Y := PanY1;
  FillR(Hps, EdX1, Y, EdX2, Y + SPLW, CLR_PALEGRAY);
  DrawLn(Hps, EdX1, Y, EdX2 - 1, Y, CLR_DARKGRAY);
  Y := Y + SPLW;
  FillR(Hps, EdX1, Y, EdX2, Y + PANH0, CLR_PALEGRAY);
  ProbCounts(E, Wn);
  X := EdX1 + 8;
  For K := 0 To 2 Do
  Begin
    Case K Of
      PN_PROBLEMS : S := L2('PROBLEMES', 'PROBLEMS');
      PN_OUTPUT : S := L2('SORTIE', 'OUTPUT');
    Else
      S := 'TERMINAL';
    End;
    PanTabX[K] := X;
    If K = PanTab Then
    Begin
      TextAt(Hps, X, Y + 4, EdX2, S, CLR_BLACK, CLR_PALEGRAY);
      FillR(Hps, X, Y + PANH0 - 3, X + Length(S) * CHW, Y + PANH0 - 1, CLR_DARKBLUE);
    End
    Else TextAt(Hps, X, Y + 4, EdX2, S, CLR_DARKGRAY, CLR_PALEGRAY);
    X := X + Length(S) * CHW;
    If (K = PN_PROBLEMS) And (E + Wn > 0) Then
    Begin
      S := IStr(E + Wn);
      FillR(Hps, X + 4, Y + 5, X + 8 + Length(S) * CHW + 4, Y + 19, CLR_DARKGRAY);
      TextAt(Hps, X + 8, Y + 4, EdX2, S, CLR_WHITE, CLR_DARKGRAY);
      X := X + Length(S) * CHW + 12;
    End;
    X := X + 24;
  End;
  { a droite : choix du terminal, nouveau, supprimer, fermer }
  DrawIcon(Hps, IC_CLOSE, EdX2 - 22, Y + 4);
  TermSelX1 := -1; TermSelX2 := -1;
  If PanTab = PN_TERMINAL Then
  Begin
    DrawIcon(Hps, IC_TRASH, EdX2 - 44, Y + 4);
    DrawIcon(Hps, IC_PLUS, EdX2 - 66, Y + 4);
    If CurTerm >= 0 Then
    Begin
      S := Copy(TermName(CurTerm), 1, 24);
      TermSelX2 := EdX2 - 72;
      TermSelX1 := TermSelX2 - Length(S) * CHW - 20;
      If TermSelX1 > X Then
      Begin
        FillR(Hps, TermSelX1, Y + 2, TermSelX2, Y + 22, CLR_WHITE);
        Bevel(Hps, TermSelX1, Y + 2, TermSelX2, Y + 22, False);
        TextAt(Hps, TermSelX1 + 4, Y + 4, TermSelX2 - 14, S, CLR_BLACK, CLR_WHITE);
        Arrow(Hps, TermSelX2 - 14, Y + 2, TermSelX2 - 2, Y + 22, 1, CLR_BLACK);
      End;
    End;
  End;
  Y := Y + PANH0;
  R := MaxI(1, (PanY2 - Y) Div 16);
  Case PanTab Of
    PN_PROBLEMS :
      Begin
        FillR(Hps, EdX1, Y, EdX2, PanY2, CLR_WHITE);
        ProbRowsBuild;
        If NProbs = 0 Then
        Begin
          TextAt(Hps, EdX1 + 12, Y + 4, EdX2, L2('Aucun probl'#138'me n''a '#130't'#130' d'#130'tect'#130' dans l''espace de travail.',
                 'No problems have been detected in the workspace.'), CLR_DARKGRAY, CLR_WHITE);
          Exit;
        End;
        If ProbSel >= 0 Then
        Begin
          If ProbSel < ProbTop Then ProbTop := ProbSel;
          If ProbSel >= ProbTop + R Then ProbTop := ProbSel - R + 1;
        End;
        If ProbTop > MaxI(0, NProbRow - R) Then ProbTop := MaxI(0, NProbRow - R);
        For K := 0 To R - 1 Do
        Begin
          I := ProbTop + K;
          If I >= NProbRow Then Break;
          N := ProbRow[I];
          If (N >= 0) And (N = ProbSel) Then Begin Fg := CLR_WHITE; Bg := CLR_DARKBLUE; End
          Else Begin Fg := CLR_BLACK; Bg := CLR_WHITE; End;
          FillR(Hps, EdX1, Y, EdX2, Y + 16, Bg);
          If N < 0 Then
          Begin
            N := -N - 1;
            Arrow(Hps, EdX1 + 4, Y, EdX1 + 14, Y + 16, 1, CLR_BLACK);
            DrawIconBg(Hps, FileIcon(Probs[N].FileName), EdX1 + 16, Y, $FFFFFF);
            S := NameOf(Probs[N].FileName);
            TextAt(Hps, EdX1 + 36, Y, EdX2, S, CLR_BLACK, CLR_WHITE);
            TextAt(Hps, EdX1 + 44 + Length(S) * CHW, Y, EdX2, RelPath(DirOf(Probs[N].FileName)), CLR_DARKGRAY, CLR_WHITE);
          End
          Else
          Begin
            Case Probs[N].Kind Of
              MK_ERR : Ic := IC_ERR;
              MK_WARN : Ic := IC_WARN;
            Else
              Ic := IC_INFO;
            End;
            DrawIconBg(Hps, Ic, EdX1 + 30, Y, $FFFFFF * Ord(Bg = CLR_WHITE) + $000080 * Ord(Bg <> CLR_WHITE));
            S := Probs[N].Text;
            TextAt(Hps, EdX1 + 50, Y, EdX2 - 4, S, Fg, Bg);
            S := '  ' + Probs[N].Src + ' (' + IStr(Probs[N].Line) + ', ' + IStr(Probs[N].Col) + ')';
            TextAt(Hps, EdX1 + 50 + Length(Probs[N].Text) * CHW, Y, EdX2 - 4, S, CLR_DARKGRAY * Ord(Bg = CLR_WHITE) + CLR_PALEGRAY * Ord(Bg <> CLR_WHITE), Bg);
          End;
          Y := Y + 16;
        End;
      End;
    PN_OUTPUT :
      Begin
        FillR(Hps, EdX1, Y, EdX2, PanY2, CLR_WHITE);
        Top := OutTop;
        If (Top < 0) Or (Top > NOutLog - R) Then Top := MaxI(0, NOutLog - R);
        For K := 0 To R - 1 Do
        Begin
          If Top + K >= NOutLog Then Break;
          TextAt(Hps, EdX1 + 8, Y, EdX2 - 4, OutLog[Top + K], CLR_BLACK, CLR_WHITE);
          Y := Y + 16;
        End;
      End;
  Else
    Begin
      FillR(Hps, EdX1, Y, EdX2, PanY2, CLR_BLACK);
      If CurTerm < 0 Then
      Begin
        TextAt(Hps, EdX1 + 8, Y + 4, EdX2, L2('Aucun terminal. Ctrl+Maj+'#151' en ouvre un.', 'No terminal. Ctrl+Shift+` opens one.'), CLR_PALEGRAY, CLR_BLACK);
        Exit;
      End;
      T := CurTerm;
      Top := Terms[T].Top;
      If (Top < 0) Or (Top > Terms[T].NL - R) Then Top := MaxI(0, Terms[T].NL - R);
      For K := 0 To R - 1 Do
      Begin
        Row := Top + K;
        If Row >= Terms[T].NL Then Break;
        X := EdX1 + 6;
        S := '';
        A := -1;
        For C := 0 To MinI(TCOLS, (EdX2 - EdX1 - 10) Div CHW) - 1 Do
        Begin
          I := RdB(TermCell(T, Row, C) + 1);
          If (I <> A) And (S <> '') Then
          Begin
            If (A And 15) = 0 Then Fg := CLR_PALEGRAY Else Fg := A And 15;
            If (A Shr 4) = 0 Then Bg := CLR_BLACK Else Bg := A Shr 4;
            If Fg = 8 Then Fg := CLR_DARKGRAY;
            TextAt(Hps, X, Y, EdX2, S, Fg, Bg);
            X := X + Length(S) * CHW;
            S := '';
          End;
          A := I;
          S := S + Chr(RdB(TermCell(T, Row, C)));
        End;
        S := TrimR(S);
        If S <> '' Then
        Begin
          If (A And 15) = 0 Then Fg := CLR_PALEGRAY Else Fg := A And 15;
          If (A Shr 4) = 0 Then Bg := CLR_BLACK Else Bg := A Shr 4;
          If Fg = 8 Then Fg := CLR_DARKGRAY;
          TextAt(Hps, X, Y, EdX2, S, Fg, Bg);
        End;
        { ligne en cours de saisie (terminal simple) et curseur }
        If (Row = Terms[T].CRow) And (Focus = FA_PANEL) Then
        Begin
          X := EdX1 + 6 + Terms[T].CCol * CHW;
          If (Terms[T].Kind = TK_SIMPLE) And Not Terms[T].Busy Then
          Begin
            TextAt(Hps, X, Y, EdX2, Terms[T].Line, CLR_WHITE, CLR_BLACK);
            X := X + Length(Terms[T].Line) * CHW;
          End;
          If Not Terms[T].Busy Or (Terms[T].Kind = TK_PTY) Then FillR(Hps, X, Y + 12, X + CHW, Y + 15, CLR_WHITE);
        End;
        Y := Y + 16;
      End;
    End;
  End;
End;

{ ==================================================================== }
{ Barre d'etat                                                           }
{ ==================================================================== }

Const
  SF_BRANCH = 1; SF_PROBS = 2; SF_POS = 3; SF_INDENT = 4; SF_ENC = 5; SF_EOL = 6; SF_LANG = 7; SF_SYNC = 8;
  SF_MSG = 9; SF_BELL = 10; SF_CHAT = 11;

Var
  StatFX1, StatFX2, StatFId : Array[0..11] Of LongInt;
  NStatF : LongInt;

Procedure StatField(Hps : LongInt; Var X : LongInt; S : String; Id : LongInt; Right : Boolean);
Var W : LongInt;
Begin
  W := Length(S) * CHW + 12;
  If Right Then X := X - W;
  If NStatF < 12 Then
  Begin
    StatFX1[NStatF] := X; StatFX2[NStatF] := X + W; StatFId[NStatF] := Id;
    Inc(NStatF);
  End;
  Bevel(Hps, X + 1, StatY + 3, X + W - 1, CH - 3, False);
  TextAt(Hps, X + 6, StatY + 3, X + W - 4, S, CLR_BLACK, CLR_PALEGRAY);
  If Not Right Then X := X + W + 2 Else X := X - 2;
End;

Procedure PaintStatus(Hps : LongInt);
Var X, XR, W, E, Wn, NC, NL : LongInt; S : String;
Begin
  FillR(Hps, 0, StatY, CW, CH, CLR_PALEGRAY);
  DrawLn(Hps, 0, StatY, CW - 1, StatY, CLR_WHITE);
  NStatF := 0;
  X := 4;
  If (ScmRoot <> '') And (ScmBranch <> '') Then
  Begin
    DrawIcon(Hps, IC_BRANCH, X, StatY + 3);
    X := X + 16;
    StatField(Hps, X, ScmBranch, SF_BRANCH, False);
    S := '';
    If (ScmAhead > 0) Or (ScmBehind > 0) Then S := IStr(ScmBehind) + #25' ' + IStr(ScmAhead) + #24
    Else S := #24#25;
    StatField(Hps, X, S, SF_SYNC, False);
  End;
  ProbCounts(E, Wn);
  StatField(Hps, X, #4' ' + IStr(E) + '  ! ' + IStr(Wn), SF_PROBS, False);
  XR := CW - 4;
  W := ActDoc;
  StatField(Hps, XR, #15, SF_BELL, True);
  { clavardage : ZeroCode (* : une reponse en cours) }
  S := 'ZeroCode';
  For E := 0 To CHATN - 1 Do
    If Chats[E].Busy Then S := 'ZeroCode *';
  StatField(Hps, XR, S, SF_CHAT, True);
  If (W >= 0) And (Docs[W].Kind = DK_TEXT) Then
  Begin
    StatField(Hps, XR, LangName[Docs[W].Lang], SF_LANG, True);
    If Docs[W].Eol = EL_LF Then S := 'LF' Else S := 'CRLF';
    StatField(Hps, XR, S, SF_EOL, True);
    Case Docs[W].Enc Of
      EN_UTF8BOM : S := 'UTF-8 avec BOM';
      EN_CP850 : S := 'IBM850';
    Else
      S := 'UTF-8';
    End;
    If EnMode And (Docs[W].Enc = EN_UTF8BOM) Then S := 'UTF-8 with BOM';
    StatField(Hps, XR, S, SF_ENC, True);
    If Docs[W].UseTabs Then S := L2('Taille des tabulations : ', 'Tab Size: ') + IStr(TabSz(W))
    Else S := L2('Espaces : ', 'Spaces: ') + IStr(TabSz(W));
    StatField(Hps, XR, S, SF_INDENT, True);
    S := L2('Ln ', 'Ln ') + IStr(Docs[W].CY + 1) + ', Col ' + IStr(Docs[W].CX + 1);
    SelCount(W, NC, NL);
    If NC > 0 Then
    Begin
      If NL > 1 Then S := S + ' (' + IStr(NC) + L2(' s'#130'lectionn'#130's, ', ' selected, ') + IStr(NL) + L2(' lignes)', ' lines)')
      Else S := S + ' (' + IStr(NC) + L2(' s'#130'lectionn'#130's)', ' selected)');
    End;
    StatField(Hps, XR, S, SF_POS, True);
    If Docs[W].ReadOnly Then StatField(Hps, XR, L2('Lecture seule', 'Read-only'), 0, True);
  End
  Else If (W >= 0) And (Docs[W].Kind = DK_DIFF) Then
  Begin
    S := '+' + IStr(Docs[W].Untitled Div 10000) + ' -' + IStr(Docs[W].Untitled Mod 10000);
    StatField(Hps, XR, S, 0, True);
  End;
  { message }
  S := StatusMsg;
  If (S = '') And JobBusy Then S := L2('Ex'#130'cution : ', 'Running: ') + JobCur.Lbl;
  If (S = '') And SBusy Then S := L2('Recherche...', 'Searching...');
  If (S <> '') And (XR - X > 40) Then TextAt(Hps, X + 6, StatY + 3, XR - 4, S, CLR_DARKBLUE, CLR_PALEGRAY);
End;

{ ==================================================================== }
{ Disposition et dessin d'ensemble                                       }
{ ==================================================================== }

Procedure Layout;
Var X0, Ph, Wc : LongInt;
Begin
  If StatusOn Then StatY := CH - STATH Else StatY := CH;
  X0 := 0;
  If ActOn Then X0 := ACTW;
  SideX1 := X0;
  If SideOn Then
  Begin
    If SideW > CW - X0 - 160 Then SideW := MaxI(100, CW - X0 - 160);
    SideX2 := SideX1 + SideW;
    EdX1 := SideX2 + SPLW;
  End
  Else
  Begin
    SideX2 := SideX1;
    EdX1 := X0;
  End;
  EdX2 := CW;
  { panneau de clavardage a droite (menu Chat) }
  If ChatOn Then
  Begin
    Wc := ChatW;
    If Wc <= 0 Then Wc := MaxI(256, (CW - EdX1) Div 2);
    If Wc > CW - EdX1 - 120 Then Wc := MaxI(200, CW - EdX1 - 120);
    ChatX1 := CW - Wc;
    EdX2 := ChatX1 - SPLW;
    If EdX2 < EdX1 + 40 Then EdX2 := EdX1 + 40;
    If ChatMax Then ChatX1 := X0;
  End
  Else ChatX1 := CW;
  If PanelOn Then
  Begin
    Ph := PanH;
    If PanelMax Then Ph := StatY - 40;
    If Ph > StatY - 80 Then Ph := MaxI(60, StatY - 80);
    PanY1 := StatY - Ph;
    PanY2 := StatY;
    EdY2 := PanY1;
  End
  Else
  Begin
    PanY1 := StatY; PanY2 := StatY;
    EdY2 := StatY;
  End;
  EdY1 := 0;
  If NGroups = 2 Then
  Begin
    If SplitDir = 0 Then
    Begin
      GX1[0] := EdX1; GX2[0] := EdX1 + (EdX2 - EdX1) Div 2 - 2;
      GX1[1] := GX2[0] + 4; GX2[1] := EdX2;
      GY1[0] := EdY1; GY2[0] := EdY2; GY1[1] := EdY1; GY2[1] := EdY2;
    End
    Else
    Begin
      GX1[0] := EdX1; GX2[0] := EdX2; GX1[1] := EdX1; GX2[1] := EdX2;
      GY1[0] := EdY1; GY2[0] := EdY1 + (EdY2 - EdY1) Div 2 - 2;
      GY1[1] := GY2[0] + 4; GY2[1] := EdY2;
    End;
  End
  Else
  Begin
    GX1[0] := EdX1; GX2[0] := EdX2; GY1[0] := EdY1; GY2[0] := EdY2;
  End;
End;

Procedure PaintAll(H : LongInt);
Var Hps, G, Keep : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  Hps := WinBeginPaint(H, 0, LongInt(@Rc));
  Dummy := WinQueryWindowRect(H, LongInt(@Rc));
  If (Rc[2] > 0) And (Rc[3] > 0) Then
  Begin
    CW := Rc[2]; CH := Rc[3];
  End;
  Layout;
  If ActOn Then PaintActivity(Hps);
  If Not (ChatOn And ChatMax) Then
  Begin
    If SideOn Then PaintSide(Hps);
    Keep := CurGrp;
    For G := 0 To NGroups - 1 Do PaintGroup(Hps, G);
    UseView(Keep);
    If NGroups = 2 Then
    Begin
      If SplitDir = 0 Then FillR(Hps, GX2[0], EdY1, GX1[1], EdY2, CLR_PALEGRAY)
      Else FillR(Hps, EdX1, GY2[0], EdX2, GY1[1], CLR_PALEGRAY);
    End;
    If PanelOn Then PaintPanel(Hps);
  End;
  If ChatOn Then PaintChat(Hps);
  If StatusOn Then PaintStatus(Hps);
  If FindOn And (ActEdit >= 0) And Not (ChatOn And ChatMax) Then PaintFind(Hps);
  If QiOn Then PaintQi(Hps);
  Dummy := WinEndPaint(Hps);
End;

Procedure InvRect(X1, Y1, X2, Y2 : LongInt);
Var Rc : Array[0..3] Of LongInt;
Begin
  If TestMode Or (Client = 0) Then Exit;
  Rc[0] := X1; Rc[1] := CH - Y2; Rc[2] := X2; Rc[3] := CH - Y1;
  Dummy := WinInvalidateRect(Client, LongInt(@Rc), 0);
End;

Procedure Redraw;
Begin
  If TestMode Or (Client = 0) Then Exit;
  Dummy := WinInvalidateRect(Client, 0, 0);
End;

Procedure RedrawStatus;
Begin
  InvRect(0, StatY, CW, CH);
End;

{ les editeurs (et ce qui les recouvre) }
Procedure RedrawEditors;
Begin
  If QiOn Then Redraw
  Else InvRect(EdX1, 0, EdX2, EdY2);
  RedrawStatus;
  If SideOn And ((SideView = VW_EXPLORER) And (SecOpenEd Or SecOutline)) Then InvRect(SideX1, 0, SideX2, StatY);
End;

Procedure RedrawSide;
Begin
  InvRect(0, 0, SideX2 + SPLW, StatY);
End;

Procedure RedrawPanel;
Begin
  If PanelOn Then InvRect(EdX1, PanY1, EdX2, PanY2);
  RedrawStatus;
End;

Procedure UpdateTitle;
Var W : LongInt; T : String;
Begin
  If TestMode Or (Frame = 0) Then Exit;
  W := ActDoc;
  T := '';
  If W >= 0 Then
  Begin
    If Docs[W].Modified Then T := #7' ';
    T := T + TabTitle(CurGrp, GrpAct[CurGrp]) + ' - ';
  End;
  If NRoots > 0 Then
  Begin
    If WsFile <> '' Then T := T + NameOf(NoExt(WsFile)) + L2(' (Espace de travail) - ', ' (Workspace) - ')
    Else T := T + RootName[0] + ' - ';
  End;
  T := T + PRODUCT;
  If T <> ShownTitle Then
  Begin
    ShownTitle := T;
    Dummy := WinSetWindowText(Frame, Z(T));
  End;
End;


{ ==================================================================== }
{ Commandes : table (palette, menus, raccourcis)                        }
{ ==================================================================== }

Const
  CM_NEWFILE = 1001; CM_NEWWIN = 1002; CM_OPENFILE = 1003; CM_OPENFOLDER = 1004; CM_OPENWS = 1005;
  CM_ADDFOLDER = 1006; CM_SAVEWSAS = 1007; CM_SAVE = 1008; CM_SAVEAS = 1009; CM_SAVEALL = 1010;
  CM_AUTOSAVE = 1011; CM_PREFS = 1012; CM_SETJSON = 1013; CM_WSSETJSON = 1014; CM_REVERT = 1015;
  CM_CLOSEEDITOR = 1016; CM_CLOSEFOLDER = 1017; CM_CLOSEWIN = 1018; CM_EXIT = 1019; CM_REOPEN = 1020;
  CM_RECENT = 1021; CM_CLEARRECENT = 1022;
  CM_UNDO = 1030; CM_REDO = 1031; CM_CUT = 1032; CM_COPY = 1033; CM_PASTE = 1034; CM_FIND = 1035;
  CM_REPLACE = 1036; CM_FINDFILES = 1037; CM_REPLFILES = 1038; CM_TOGCOMMENT = 1039; CM_BLKCOMMENT = 1040;
  CM_FINDNEXT = 1041; CM_FINDPREV = 1042;
  CM_SELALL = 1050; CM_COPYUP = 1051; CM_COPYDOWN = 1052; CM_MOVEUP = 1053; CM_MOVEDOWN = 1054;
  CM_ADDNEXT = 1055; CM_SELLINE = 1056; CM_DELLINE = 1057; CM_INSBELOW = 1058; CM_INSABOVE = 1059;
  CM_INDENT = 1060; CM_OUTDENT = 1061; CM_INSMODE = 1063;
  CM_PALETTE = 1070; CM_VEXPLORER = 1071; CM_VSEARCH = 1072; CM_VSCM = 1073; CM_VRUN = 1074; CM_VEXT = 1075;
  CM_VPROBLEMS = 1076; CM_VOUTPUT = 1077; CM_VTERMINAL = 1078; CM_TOGSIDE = 1079; CM_TOGPANEL = 1080;
  CM_TOGSTATUS = 1081; CM_TOGACT = 1082; CM_MINIMAP = 1083; CM_WRAP = 1084; CM_ZOOMIN = 1085;
  CM_ZOOMOUT = 1086; CM_ZOOMRESET = 1087; CM_FULLSCREEN = 1088; CM_ZEN = 1089; CM_SPLIT = 1090;
  CM_SPLITDOWN = 1091; CM_RENDERWS = 1092; CM_FOCUS1 = 1093; CM_FOCUS2 = 1094; CM_MAXPANEL = 1095;
  CM_LINENUMS = 1096; CM_DIFFINLINE = 1097; CM_JOINGROUPS = 1098;
  CM_BACK = 1100; CM_FWD = 1101; CM_QUICKOPEN = 1102; CM_GOTOSYM = 1103; CM_GOTOLINE = 1104;
  CM_GOTODEF = 1105; CM_GOBRACKET = 1106; CM_NEXTPROB = 1107; CM_PREVPROB = 1108; CM_NEXTTAB = 1109;
  CM_PREVTAB = 1110; CM_FOLD = 1111; CM_UNFOLD = 1112; CM_FOLDALL = 1113; CM_UNFOLDALL = 1114;
  CM_RUNNODEBUG = 1120; CM_RUNDEBUG = 1121; CM_STOP = 1122; CM_OPENLAUNCH = 1123; CM_ADDCONFIG = 1124;
  CM_RUNLAUNCH = 1125;
  CM_NEWTERM = 1130; CM_RUNTASK = 1131; CM_RUNBUILD = 1132; CM_RUNACTIVE = 1133; CM_RUNSEL = 1134;
  CM_KILLTERM = 1135; CM_CLEARTERM = 1136; CM_CONFTASKS = 1137; CM_CONFBUILD = 1138; CM_TERMSELECT = 1140;
  CM_WELCOME = 1150; CM_KEYS = 1151; CM_CLIHELP = 1152; CM_ABOUT = 1153; CM_SHOWLOG = 1155;
  CM_GITINIT = 1160; CM_GITCLONE = 1161; CM_GITCOMMIT = 1162; CM_GITSTAGEALL = 1163; CM_GITUNSTAGEALL = 1164;
  CM_GITPULL = 1165; CM_GITPUSH = 1166; CM_GITFETCH = 1167; CM_GITSYNC = 1168; CM_GITBRANCH = 1169;
  CM_GITCHECKOUT = 1170; CM_GITMERGE = 1171; CM_GITLOG = 1172; CM_GITSTASH = 1173; CM_GITSTASHPOP = 1174;
  CM_GITREFRESH = 1175; CM_GITOPENCHG = 1176; CM_GITDISCARDALL = 1177; CM_GITSTAGEFILE = 1178;
  CM_GITUNSTAGEFILE = 1179; CM_GITMENU = 1180;
  CM_CHANGELANG = 1190; CM_CHANGEEOL = 1191; CM_REOPENENC = 1192; CM_SAVEENC = 1193; CM_CHANGEINDENT = 1194;
  CM_TRIMWS = 1195; CM_COMPARESAVED = 1196; CM_SELCOMPARE = 1197; CM_COMPAREWITH = 1198; CM_COPYPATH = 1199;
  CM_COPYRELPATH = 1200; CM_REVEALSIDE = 1201; CM_REVEALOS = 1202; CM_OPENTERMHERE = 1203;
  CM_ENEWFILE = 1210; CM_ENEWFOLDER = 1211; CM_ERENAME = 1212; CM_EDELETE = 1213; CM_EREFRESH = 1214;
  CM_ECOLLAPSE = 1215; CM_EOPENSIDE = 1216; CM_EFINDIN = 1217;
  CM_TCLOSEOTHERS = 1220; CM_TCLOSERIGHT = 1221; CM_TCLOSESAVED = 1222; CM_TCLOSEALL = 1223; CM_TKEEP = 1224;
  CM_SCMOPEN = 1230; CM_SCMSTAGE = 1231; CM_SCMUNSTAGE = 1232; CM_SCMDISCARD = 1233; CM_SCMOPENFILE = 1234;
  CM_RECF0 = 1300; CM_RECD0 = 1320; CM_RECNONE = 1340; CM_RECMENU = 1341; CM_PREFMENU = 1342;
  CM_APPMENU = 1343; CM_LAYMENU = 1344;
  CM_CHATTOG = 1400; CM_CHATNEW = 1401; CM_CHATHIST = 1402; CM_CHATATTACH = 1403; CM_CHATSVC = 1404;
  CM_CHATMODEL = 1405; CM_CHATMODE = 1406; CM_CHATSET = 1407; CM_CHATCLOSE = 1408; CM_CHATSTOP = 1409;
  CM_CHATMAX = 1410; CM_CHATTAB1 = 1411; CM_CHATFOCUS = 1415; CM_CHATKEYS = 1416; CM_CHATSEND = 1417;
  MAXCMD = 200;

Var
  CmdId : Array[0..MAXCMD - 1] Of LongInt;
  CmdLbl : Array[0..MAXCMD - 1] Of String[70];
  CmdKey : Array[0..MAXCMD - 1] Of String[24];
  NCmd : LongInt;
  CtxNode, CtxG, CtxT, CtxScm : LongInt;   { cibles du menu contextuel }
  CompareSel : String;                     { "Selectionner pour comparer" }
  KChord : Boolean;                        { Ctrl+K attend la 2e touche }
  FullOn : Boolean;
  SaveWinX, SaveWinY, SaveWinW, SaveWinH : LongInt;

Procedure CAdd(Id : LongInt; Fr, En, Key : String);
Begin
  If NCmd >= MAXCMD Then Exit;
  CmdId[NCmd] := Id;
  CmdLbl[NCmd] := Copy(L2(Fr, En), 1, 70);
  If EnMode Then CmdKey[NCmd] := Key
  Else
  Begin
    Key := Replace(Key, 'Shift', 'Maj');
    Key := Replace(Key, 'Enter', 'Entr'#130'e');
    Key := Replace(Key, 'Left', 'Gauche');
    Key := Replace(Key, 'Right', 'Droite');
    Key := Replace(Key, 'Up', 'Haut');
    Key := Replace(Key, 'Down', 'Bas');
    Key := Replace(Key, 'PgDn', 'PgSuiv');
    Key := Replace(Key, 'PgUp', 'PgPr'#130'c');
    CmdKey[NCmd] := Key;
  End;
  Inc(NCmd);
End;

Procedure CmdInit;
Begin
  NCmd := 0;
  CAdd(CM_NEWFILE, 'Fichier : Nouveau fichier texte', 'File: New Text File', 'Ctrl+N');
  CAdd(CM_NEWWIN, 'Nouvelle fen^xtre', 'New Window', 'Ctrl+Shift+N');
  CAdd(CM_OPENFILE, 'Fichier : Ouvrir un fichier...', 'File: Open File...', 'Ctrl+O');
  CAdd(CM_OPENFOLDER, 'Fichier : Ouvrir un dossier...', 'File: Open Folder...', 'Ctrl+K Ctrl+O');
  CAdd(CM_OPENWS, 'Fichier : Ouvrir un espace de travail ^a partir d''un fichier...', 'File: Open Workspace from File...', '');
  CAdd(CM_RECENT, 'Fichier : Ouvrir les ^el^ements r^ecents...', 'File: Open Recent...', 'Ctrl+R');
  CAdd(CM_CLEARRECENT, 'Fichier : Effacer les ^el^ements r^ecemment ouverts', 'File: Clear Recently Opened', '');
  CAdd(CM_ADDFOLDER, 'Espaces de travail : Ajouter un dossier ^a l''espace de travail...', 'Workspaces: Add Folder to Workspace...', '');
  CAdd(CM_SAVEWSAS, 'Espaces de travail : Enregistrer l''espace de travail sous...', 'Workspaces: Save Workspace As...', '');
  CAdd(CM_SAVE, 'Fichier : Enregistrer', 'File: Save', 'Ctrl+S');
  CAdd(CM_SAVEAS, 'Fichier : Enregistrer sous...', 'File: Save As...', 'Ctrl+Shift+S');
  CAdd(CM_SAVEALL, 'Fichier : Enregistrer tout', 'File: Save All', 'Ctrl+K S');
  CAdd(CM_AUTOSAVE, 'Fichier : Activer/d^esactiver l''enregistrement automatique', 'File: Toggle Auto Save', '');
  CAdd(CM_PREFS, 'Pr^ef^erences : Ouvrir les param^gtres', 'Preferences: Open Settings', 'Ctrl+,');
  CAdd(CM_SETJSON, 'Pr^ef^erences : Ouvrir les param^gtres utilisateur (JSON)', 'Preferences: Open User Settings (JSON)', '');
  CAdd(CM_WSSETJSON, 'Pr^ef^erences : Ouvrir les param^gtres de l''espace de travail (JSON)', 'Preferences: Open Workspace Settings (JSON)', '');
  CAdd(CM_KEYS, 'Pr^ef^erences : Ouvrir les raccourcis clavier', 'Preferences: Open Keyboard Shortcuts', 'Ctrl+K Ctrl+S');
  CAdd(CM_REVERT, 'Fichier : R^etablir le fichier', 'File: Revert File', '');
  CAdd(CM_CLOSEEDITOR, 'Affichage : Fermer l''^editeur', 'View: Close Editor', 'Ctrl+F4');
  CAdd(CM_CLOSEFOLDER, 'Espaces de travail : Fermer l''espace de travail', 'Workspaces: Close Workspace', 'Ctrl+K F');
  CAdd(CM_CLOSEWIN, 'Fermer la fen^xtre', 'Close Window', 'Alt+F4');
  CAdd(CM_REOPEN, 'Affichage : Rouvrir l''^editeur ferm^e', 'View: Reopen Closed Editor', 'Ctrl+Shift+T');
  CAdd(CM_EXIT, 'Fichier : Quitter', 'File: Exit', '');
  CAdd(CM_UNDO, 'Annuler', 'Undo', 'Ctrl+Z');
  CAdd(CM_REDO, 'R^etablir', 'Redo', 'Ctrl+Y');
  CAdd(CM_CUT, 'Couper', 'Cut', 'Ctrl+X');
  CAdd(CM_COPY, 'Copier', 'Copy', 'Ctrl+C');
  CAdd(CM_PASTE, 'Coller', 'Paste', 'Ctrl+V');
  CAdd(CM_FIND, 'Rechercher', 'Find', 'Ctrl+F');
  CAdd(CM_REPLACE, 'Remplacer', 'Replace', 'Ctrl+H');
  CAdd(CM_FINDNEXT, 'Rechercher suivant', 'Find Next', 'F3');
  CAdd(CM_FINDPREV, 'Rechercher pr^ec^edent', 'Find Previous', 'Shift+F3');
  CAdd(CM_FINDFILES, 'Rechercher : Rechercher dans les fichiers', 'Search: Find in Files', 'Ctrl+Shift+F');
  CAdd(CM_REPLFILES, 'Rechercher : Remplacer dans les fichiers', 'Search: Replace in Files', 'Ctrl+Shift+H');
  CAdd(CM_TOGCOMMENT, 'Basculer le commentaire de ligne', 'Toggle Line Comment', 'Ctrl+/');
  CAdd(CM_BLKCOMMENT, 'Basculer le commentaire de bloc', 'Toggle Block Comment', 'Shift+Alt+A');
  CAdd(CM_SELALL, 'S^electionner tout', 'Select All', 'Ctrl+A');
  CAdd(CM_SELLINE, 'D^evelopper la s^election de ligne', 'Expand Line Selection', 'Ctrl+L');
  CAdd(CM_COPYUP, 'Copier la ligne en haut', 'Copy Line Up', 'Shift+Alt+Up');
  CAdd(CM_COPYDOWN, 'Copier la ligne en bas', 'Copy Line Down', 'Shift+Alt+Down');
  CAdd(CM_MOVEUP, 'D^eplacer la ligne vers le haut', 'Move Line Up', 'Alt+Up');
  CAdd(CM_MOVEDOWN, 'D^eplacer la ligne vers le bas', 'Move Line Down', 'Alt+Down');
  CAdd(CM_ADDNEXT, 'Ajouter la s^election ^a la correspondance de recherche suivante', 'Add Selection To Next Find Match', 'Ctrl+D');
  CAdd(CM_DELLINE, 'Supprimer la ligne', 'Delete Line', 'Ctrl+Shift+K');
  CAdd(CM_INSBELOW, 'Ins^erer une ligne en dessous', 'Insert Line Below', 'Ctrl+Enter');
  CAdd(CM_INSABOVE, 'Ins^erer une ligne au-dessus', 'Insert Line Above', 'Ctrl+Shift+Enter');
  CAdd(CM_INDENT, 'Mettre en retrait la ligne', 'Indent Line', 'Ctrl+]');
  CAdd(CM_OUTDENT, 'Retrait n^egatif de la ligne', 'Outdent Line', 'Ctrl+[');
  CAdd(CM_INSMODE, 'Basculer le mode Insertion/Refrappe', 'Toggle Insert/Overtype Mode', 'Ins');
  CAdd(CM_PALETTE, 'Afficher toutes les commandes', 'Show All Commands', 'Ctrl+Shift+P');
  CAdd(CM_VEXPLORER, 'Affichage : Afficher l''explorateur', 'View: Show Explorer', 'Ctrl+Shift+E');
  CAdd(CM_VSEARCH, 'Affichage : Afficher la recherche', 'View: Show Search', 'Ctrl+Shift+F');
  CAdd(CM_VSCM, 'Affichage : Afficher le contr^ole de code source', 'View: Show Source Control', 'Ctrl+Shift+G');
  CAdd(CM_VRUN, 'Affichage : Afficher Ex^ecuter et d^eboguer', 'View: Show Run and Debug', 'Ctrl+Shift+D');
  CAdd(CM_VEXT, 'Affichage : Afficher les extensions', 'View: Show Extensions', 'Ctrl+Shift+X');
  CAdd(CM_VPROBLEMS, 'Affichage : Afficher les probl^gmes', 'View: Show Problems', 'Ctrl+Shift+M');
  CAdd(CM_VOUTPUT, 'Affichage : Afficher la sortie', 'View: Show Output', 'Ctrl+Shift+U');
  CAdd(CM_VTERMINAL, 'Affichage : Afficher/masquer le terminal', 'View: Toggle Terminal', 'Ctrl+`');
  CAdd(CM_TOGSIDE, 'Affichage : Afficher/masquer la barre lat^erale principale', 'View: Toggle Primary Side Bar Visibility', 'Ctrl+B');
  CAdd(CM_TOGPANEL, 'Affichage : Afficher/masquer le panneau', 'View: Toggle Panel Visibility', 'Ctrl+J');
  CAdd(CM_TOGSTATUS, 'Affichage : Afficher/masquer la barre d''^etat', 'View: Toggle Status Bar Visibility', '');
  CAdd(CM_TOGACT, 'Affichage : Afficher/masquer la barre d''activit^e', 'View: Toggle Activity Bar Visibility', '');
  CAdd(CM_MAXPANEL, 'Affichage : Agrandir/r^eduire la taille du panneau', 'View: Toggle Maximized Panel', '');
  CAdd(CM_MINIMAP, 'Affichage : Afficher/masquer la minimap', 'View: Toggle Minimap', '');
  CAdd(CM_WRAP, 'Affichage : Activer/d^esactiver le retour automatique ^a la ligne', 'View: Toggle Word Wrap', 'Alt+Z');
  CAdd(CM_RENDERWS, 'Affichage : Afficher/masquer les espaces blancs', 'View: Toggle Render Whitespace', '');
  CAdd(CM_LINENUMS, 'Affichage : Afficher/masquer les num^eros de ligne', 'View: Toggle Line Numbers', '');
  CAdd(CM_DIFFINLINE, 'Comparer : Basculer entre l''affichage en ligne et c^ote ^a c^ote', 'Compare: Toggle Inline View', '');
  CAdd(CM_ZOOMIN, 'Affichage : Zoom avant', 'View: Zoom In', 'Ctrl+=');
  CAdd(CM_ZOOMOUT, 'Affichage : Zoom arri^gre', 'View: Zoom Out', 'Ctrl+-');
  CAdd(CM_ZOOMRESET, 'Affichage : R^einitialiser le zoom', 'View: Reset Zoom', 'Ctrl+0');
  CAdd(CM_FULLSCREEN, 'Affichage : Basculer en plein ^ecran', 'View: Toggle Full Screen', 'F11');
  CAdd(CM_ZEN, 'Affichage : Basculer en mode Zen', 'View: Toggle Zen Mode', 'Ctrl+K Z');
  CAdd(CM_SPLIT, 'Affichage : Fractionner l''^editeur', 'View: Split Editor', 'Ctrl+\');
  CAdd(CM_SPLITDOWN, 'Affichage : Fractionner l''^editeur vers le bas', 'View: Split Editor Down', '');
  CAdd(CM_JOINGROUPS, 'Affichage : Disposition de l''^editeur - un seul groupe', 'View: Single Column Editor Layout', '');
  CAdd(CM_FOCUS1, 'Affichage : Focus sur le premier groupe d''^editeurs', 'View: Focus First Editor Group', 'Ctrl+1');
  CAdd(CM_FOCUS2, 'Affichage : Focus sur le deuxi^gme groupe d''^editeurs', 'View: Focus Second Editor Group', 'Ctrl+2');
  CAdd(CM_BACK, 'Atteindre : Pr^ec^edent', 'Go Back', 'Alt+Left');
  CAdd(CM_FWD, 'Atteindre : Suivant', 'Go Forward', 'Alt+Right');
  CAdd(CM_QUICKOPEN, 'Atteindre le fichier...', 'Go to File...', 'Ctrl+P');
  CAdd(CM_GOTOSYM, 'Atteindre le symbole dans l''^editeur...', 'Go to Symbol in Editor...', 'Ctrl+Shift+O');
  CAdd(CM_GOTOLINE, 'Atteindre la ligne/colonne...', 'Go to Line/Column...', 'Ctrl+G');
  CAdd(CM_GOTODEF, 'Atteindre la d^efinition', 'Go to Definition', 'F12');
  CAdd(CM_GOBRACKET, 'Atteindre le crochet', 'Go to Bracket', 'Ctrl+Shift+\');
  CAdd(CM_NEXTPROB, 'Atteindre le probl^gme suivant', 'Go to Next Problem', 'F8');
  CAdd(CM_PREVPROB, 'Atteindre le probl^gme pr^ec^edent', 'Go to Previous Problem', 'Shift+F8');
  CAdd(CM_NEXTTAB, 'Affichage : Ouvrir l''^editeur suivant', 'View: Open Next Editor', 'Ctrl+PgDn');
  CAdd(CM_PREVTAB, 'Affichage : Ouvrir l''^editeur pr^ec^edent', 'View: Open Previous Editor', 'Ctrl+PgUp');
  CAdd(CM_FOLD, 'Plier', 'Fold', 'Ctrl+Shift+[');
  CAdd(CM_UNFOLD, 'D^eplier', 'Unfold', 'Ctrl+Shift+]');
  CAdd(CM_FOLDALL, 'Plier tout', 'Fold All', 'Ctrl+K Ctrl+0');
  CAdd(CM_UNFOLDALL, 'D^eplier tout', 'Unfold All', 'Ctrl+K Ctrl+J');
  CAdd(CM_RUNDEBUG, 'D^eboguer : D^emarrer le d^ebogage', 'Debug: Start Debugging', 'F5');
  CAdd(CM_RUNNODEBUG, 'D^eboguer : Ex^ecuter sans d^ebogage', 'Debug: Run Without Debugging', 'Ctrl+F5');
  CAdd(CM_STOP, 'D^eboguer : Arr^xter', 'Debug: Stop', 'Shift+F5');
  CAdd(CM_OPENLAUNCH, 'D^eboguer : Ouvrir launch.json', 'Debug: Open launch.json', '');
  CAdd(CM_ADDCONFIG, 'D^eboguer : Ajouter une configuration...', 'Debug: Add Configuration...', '');
  CAdd(CM_RUNLAUNCH, 'D^eboguer : S^electionner et d^emarrer une configuration', 'Debug: Select and Start Debugging', '');
  CAdd(CM_NEWTERM, 'Terminal : Cr^eer un terminal', 'Terminal: Create New Terminal', 'Ctrl+Shift+`');
  CAdd(CM_RUNTASK, 'T^Aches : Ex^ecuter la t^Ache', 'Tasks: Run Task', '');
  CAdd(CM_RUNBUILD, 'T^Aches : Ex^ecuter la t^Ache de g^en^eration', 'Tasks: Run Build Task', 'Ctrl+Shift+B');
  CAdd(CM_CONFTASKS, 'T^Aches : Configurer les t^Aches', 'Tasks: Configure Task', '');
  CAdd(CM_CONFBUILD, 'T^Aches : Configurer la t^Ache de g^en^eration par d^efaut', 'Tasks: Configure Default Build Task', '');
  CAdd(CM_RUNACTIVE, 'Terminal : Ex^ecuter le fichier actif dans le terminal actif', 'Terminal: Run Active File In Active Terminal', '');
  CAdd(CM_RUNSEL, 'Terminal : Ex^ecuter le texte s^electionn^e dans le terminal actif', 'Terminal: Run Selected Text In Active Terminal', '');
  CAdd(CM_CLEARTERM, 'Terminal : Effacer', 'Terminal: Clear', '');
  CAdd(CM_KILLTERM, 'Terminal : Tuer le terminal actif', 'Terminal: Kill the Active Terminal Instance', '');
  CAdd(CM_TERMSELECT, 'Terminal : S^electionner le terminal par d^efaut', 'Terminal: Select Terminal', '');
  CAdd(CM_WELCOME, 'Aide : Bienvenue', 'Help: Welcome', '');
  CAdd(CM_CLIHELP, 'Aide : Options de la ligne de commande (code --help)', 'Help: Command Line Options (code --help)', '');
  CAdd(CM_SHOWLOG, 'Aide : Afficher la sortie (journal)', 'Help: Show Output Log', '');
  CAdd(CM_ABOUT, 'Aide : A propos', 'Help: About', '');
  CAdd(CM_GITINIT, 'Git : Initialiser le d^ep^ot', 'Git: Initialize Repository', '');
  CAdd(CM_GITCLONE, 'Git : Cloner', 'Git: Clone', '');
  CAdd(CM_GITCOMMIT, 'Git : Valider', 'Git: Commit', 'Ctrl+Enter');
  CAdd(CM_GITSTAGEALL, 'Git : Indexer toutes les modifications', 'Git: Stage All Changes', '');
  CAdd(CM_GITUNSTAGEALL, 'Git : Annuler l''indexation de toutes les modifications', 'Git: Unstage All Changes', '');
  CAdd(CM_GITDISCARDALL, 'Git : Ignorer toutes les modifications', 'Git: Discard All Changes', '');
  CAdd(CM_GITSTAGEFILE, 'Git : Indexer les modifications du fichier', 'Git: Stage Changes', '');
  CAdd(CM_GITUNSTAGEFILE, 'Git : Annuler l''indexation du fichier', 'Git: Unstage Changes', '');
  CAdd(CM_GITOPENCHG, 'Git : Ouvrir les modifications', 'Git: Open Changes', '');
  CAdd(CM_GITPULL, 'Git : Tirer (pull)', 'Git: Pull', '');
  CAdd(CM_GITPUSH, 'Git : Envoyer (push)', 'Git: Push', '');
  CAdd(CM_GITFETCH, 'Git : R^ecup^erer (fetch)', 'Git: Fetch', '');
  CAdd(CM_GITSYNC, 'Git : Synchroniser', 'Git: Sync', '');
  CAdd(CM_GITBRANCH, 'Git : Cr^eer une branche...', 'Git: Create Branch...', '');
  CAdd(CM_GITCHECKOUT, 'Git : Extraire vers...', 'Git: Checkout to...', '');
  CAdd(CM_GITMERGE, 'Git : Fusionner la branche...', 'Git: Merge Branch...', '');
  CAdd(CM_GITLOG, 'Git : Afficher l''historique (log)', 'Git: View History (log)', '');
  CAdd(CM_GITSTASH, 'Git : Remiser (stash)', 'Git: Stash', '');
  CAdd(CM_GITSTASHPOP, 'Git : Appliquer la derni^gre remise (stash pop)', 'Git: Pop Latest Stash', '');
  CAdd(CM_GITREFRESH, 'Git : Actualiser', 'Git: Refresh', '');
  CAdd(CM_CHANGELANG, 'Changer le mode de langage', 'Change Language Mode', 'Ctrl+K M');
  CAdd(CM_CHANGEEOL, 'Changer la s^equence de fin de ligne', 'Change End of Line Sequence', '');
  CAdd(CM_REOPENENC, 'Rouvrir avec l''encodage', 'Reopen with Encoding', '');
  CAdd(CM_SAVEENC, 'Enregistrer avec l''encodage', 'Save with Encoding', '');
  CAdd(CM_CHANGEINDENT, 'Convertir la mise en retrait (espaces / tabulations)', 'Convert Indentation (spaces / tabs)', '');
  CAdd(CM_TRIMWS, 'Supprimer l''espace blanc de fin', 'Trim Trailing Whitespace', 'Ctrl+K Ctrl+X');
  CAdd(CM_COMPARESAVED, 'Fichier : Comparer le fichier actif avec la version enregistr^ee', 'File: Compare Active File with Saved', 'Ctrl+K D');
  CAdd(CM_SELCOMPARE, 'Fichier : S^electionner pour comparer', 'File: Select for Compare', '');
  CAdd(CM_COMPAREWITH, 'Fichier : Comparer avec la s^election', 'File: Compare with Selected', '');
  CAdd(CM_COPYPATH, 'Fichier : Copier le chemin du fichier actif', 'File: Copy Path of Active File', 'Shift+Alt+C');
  CAdd(CM_COPYRELPATH, 'Fichier : Copier le chemin relatif du fichier actif', 'File: Copy Relative Path of Active File', '');
  CAdd(CM_REVEALSIDE, 'Fichier : R^ev^eler le fichier actif dans la barre lat^erale', 'File: Reveal Active File in Explorer View', '');
  CAdd(CM_REVEALOS, 'Fichier : R^ev^eler dans l''Explorateur OS2-Zero', 'File: Reveal in OS2-Zero Explorer', 'Shift+Alt+R');
  CAdd(CM_OPENTERMHERE, 'Ouvrir dans le terminal int^egr^e', 'Open in Integrated Terminal', '');
  CAdd(CM_ENEWFILE, 'Explorateur : Nouveau fichier...', 'Explorer: New File...', '');
  CAdd(CM_ENEWFOLDER, 'Explorateur : Nouveau dossier...', 'Explorer: New Folder...', '');
  CAdd(CM_EREFRESH, 'Explorateur : Actualiser l''explorateur', 'Explorer: Refresh Explorer', '');
  CAdd(CM_ECOLLAPSE, 'Explorateur : R^eduire les dossiers', 'Explorer: Collapse Folders in Explorer', '');
  CAdd(CM_TCLOSEOTHERS, 'Affichage : Fermer les autres ^editeurs', 'View: Close Other Editors', '');
  CAdd(CM_TCLOSERIGHT, 'Affichage : Fermer les ^editeurs ^a droite', 'View: Close Editors to the Right', '');
  CAdd(CM_TCLOSESAVED, 'Affichage : Fermer les ^editeurs enregistr^es', 'View: Close Saved Editors', 'Ctrl+K U');
  CAdd(CM_TCLOSEALL, 'Affichage : Fermer tous les ^editeurs', 'View: Close All Editors', 'Ctrl+K W');
  CAdd(CM_TKEEP, 'Affichage : Conserver l''^editeur ouvert', 'View: Keep Editor', 'Ctrl+K Enter');
  CAdd(CM_CHATTOG, 'Chat : Ouvrir le panneau de clavardage (ZeroCode)', 'Chat: Open Chat (ZeroCode)', 'Ctrl+Alt+I');
  CAdd(CM_CHATNEW, 'Chat : Nouvelle conversation', 'Chat: New Chat', 'Ctrl+L');
  CAdd(CM_CHATHIST, 'Chat : Historique des conversations...', 'Chat: Show Chats...', '');
  CAdd(CM_CHATATTACH, 'Chat : Joindre le fichier courant', 'Chat: Attach Active File', '');
  CAdd(CM_CHATSVC, 'Chat : Choisir le service et le mod^gle...', 'Chat: Select Service and Model...', '');
  CAdd(CM_CHATMODE, 'Chat : Choisir le mode (Demander, Agent, Clavardage)...', 'Chat: Select Mode (Ask, Agent, Chat)...', '');
  CAdd(CM_CHATSTOP, 'Chat : Arr^xter la r^eponse', 'Chat: Stop Response', '');
  CAdd(CM_CHATSET, 'Chat : Param^gtres du clavardage...', 'Chat: Chat Settings...', '');
  CAdd(CM_CHATMAX, 'Chat : Agrandir le panneau de clavardage', 'Chat: Maximize Chat', '');
  CAdd(CM_CHATCLOSE, 'Chat : Fermer le panneau de clavardage', 'Chat: Close Chat', '');
End;

Function CmdIndex(Id : LongInt) : LongInt;
Var K : LongInt;
Begin
  CmdIndex := -1;
  For K := 0 To NCmd - 1 Do
    If CmdId[K] = Id Then
    Begin
      CmdIndex := K;
      Exit;
    End;
End;

Function CmdKeyOf(Id : LongInt) : String;
Var K : LongInt;
Begin
  K := CmdIndex(Id);
  If K >= 0 Then CmdKeyOf := CmdKey[K] Else CmdKeyOf := '';
End;

{ ==================================================================== }
{ Menus (gabarit en memoire)                                             }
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

Var
  MCount : LongInt;                    { elements du niveau en cours }
  MStack : Array[0..7] Of LongInt;     { comptes des niveaux englobants }
  MDepth : LongInt;

{ ouvrir un niveau : le compte des elements repart de 0 }
Function MenuOpen : LongInt;
Begin
  If MenuLen = 0 Then MDepth := 0;
  MenuOpen := MenuLen;
  MW(0); MW(0); MW(0);
  If MDepth < 8 Then MStack[MDepth] := MCount;
  Inc(MDepth);
  MCount := 0;
End;

{ fermer un niveau : longueur et nombre reel d'elements (Count n'est
  qu'indicatif), puis retour au niveau englobant }
Procedure MenuClose(H, Count : LongInt);
Begin
  WrW(LongInt(@MenuT) + H, MenuLen - H);
  WrW(LongInt(@MenuT) + H + 4, MCount);
  If MDepth > 0 Then Dec(MDepth);
  If MDepth < 8 Then MCount := MStack[MDepth];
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
  Inc(MCount);
End;

{ element de menu : texte et raccourci de la table des commandes }
Procedure MC(Id : LongInt; Fr, En : String);
Var S, K : String;
Begin
  S := L2(Fr, En);
  K := CmdKeyOf(Id);
  If K <> '' Then S := S + Chr(9) + K;
  MItem(MIS_TEXT, 0, Id, S);
  Inc(MCount);
End;

Procedure MSub(Id : LongInt; Fr, En : String);
Begin
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, Id, L2(Fr, En));
  Inc(MCount);
End;

Procedure MenuAttr(Id, Mask : LongInt; On : Boolean);
Begin
  If (MenuHw = 0) Or TestMode Then Exit;
  { mp2 : masque dans le mot bas, valeur dans le mot haut }
  If On Then Dummy := WinSendMsg(MenuHw, MM_SETITEMATTR, Id Or $10000, Mask Or (Mask Shl 16))
  Else Dummy := WinSendMsg(MenuHw, MM_SETITEMATTR, Id Or $10000, Mask);
End;

Function SubMenu(Id : LongInt) : LongInt;
Var It : Array[0..3] Of LongInt;
Begin
  SubMenu := 0;
  If (MenuHw = 0) Or TestMode Then Exit;
  FillChar(It, SizeOf(It), 0);
  If WinSendMsg(MenuHw, MM_QUERYITEM, Id Or $10000, LongInt(@It)) <> 0 Then SubMenu := It[2];
End;

Procedure MenuInsert(Sub, Style, Attr, Id : LongInt; S : String);
Var It : Array[0..3] Of LongInt;
Begin
  It[0] := $FFFF Or (Style Shl 16);
  It[1] := Attr Or (Id Shl 16);
  It[2] := 0; It[3] := 0;
  PutZ(LongInt(@TxtBuf), S);
  Dummy := WinSendMsg(Sub, MM_INSERTITEM, LongInt(@It), LongInt(@TxtBuf));
End;

Procedure BuildRecentMenu;
Var Sub, K, N : LongInt; S : String;
Begin
  Sub := SubMenu(CM_RECMENU);
  If Sub = 0 Then Exit;
  For K := CM_RECF0 To CM_RECNONE Do Dummy := WinSendMsg(Sub, MM_DELETEITEM, K, 0);
  Dummy := WinSendMsg(Sub, MM_DELETEITEM, CM_RECENT, 0);
  Dummy := WinSendMsg(Sub, MM_DELETEITEM, CM_CLEARRECENT, 0);
  Dummy := WinSendMsg(Sub, MM_DELETEITEM, CM_RECNONE - 1, 0);
  Dummy := WinSendMsg(Sub, MM_DELETEITEM, CM_RECNONE - 2, 0);
  N := 0;
  For K := 1 To MAXREC Do
    If (RecDirs[K] <> '') And (K <= 6) Then
    Begin
      S := RecDirs[K];
      MenuInsert(Sub, MIS_TEXT, 0, CM_RECD0 + K - 1, '~' + IStr(N + 1) + ' ' + Copy(S, 1, 56));
      Inc(N);
    End;
  If N > 0 Then MenuInsert(Sub, MIS_SEPARATOR, 0, CM_RECNONE - 1, '');
  For K := 1 To MAXREC Do
    If (RecFiles[K] <> '') And (K <= 6) Then
    Begin
      MenuInsert(Sub, MIS_TEXT, 0, CM_RECF0 + K - 1, Copy(RecFiles[K], 1, 60));
      Inc(N);
    End;
  If N = 0 Then MenuInsert(Sub, MIS_TEXT, MIA_DISABLED, CM_RECNONE, L2('(aucun)', '(none)'));
  MenuInsert(Sub, MIS_SEPARATOR, 0, CM_RECNONE - 2, '');
  MenuInsert(Sub, MIS_TEXT, 0, CM_RECENT, L2('~Autres...', '~More...') + Chr(9) + 'Ctrl+R');
  MenuInsert(Sub, MIS_TEXT, 0, CM_CLEARRECENT, L2('~Effacer les '#130'l'#130'ments r'#130'cemment ouverts', '~Clear Recently Opened'));
End;

Procedure BuildMenu;
Var H0, H1, H2 : LongInt;
Begin
  MenuLen := 0;
  H0 := MenuOpen;
  { Fichier }
  MSub(100, '~Fichier', '~File');
  H1 := MenuOpen; MCount := 0;
  MC(CM_NEWFILE, '~Nouveau fichier texte', '~New Text File');
  MC(CM_NEWWIN, 'Nouvelle ~fen^xtre', 'New ~Window');
  MSep;
  MC(CM_OPENFILE, '~Ouvrir un fichier...', '~Open File...');
  MC(CM_OPENFOLDER, 'Ouvrir un ~dossier...', 'Open ~Folder...');
  MC(CM_OPENWS, 'Ouvrir un espace de tra~vail ^a partir d''un fichier...', 'Open Wor~kspace from File...');
  MSub(CM_RECMENU, 'Ouvrir les ^el^ements ~r^ecents', 'Open ~Recent');
  H2 := MenuOpen;
  MItem(MIS_TEXT, MIA_DISABLED, CM_RECNONE, L2('(aucun)', '(none)'));
  MenuClose(H2, 1);
  MC(CM_ADDFOLDER, 'Ajouter un dossier ^a l''espace de tra~vail...', 'A~dd Folder to Workspace...');
  MC(CM_SAVEWSAS, 'Enregistrer l''espace de travail sous...', 'Save Workspace As...');
  MSep;
  MC(CM_SAVE, '~Enregistrer', '~Save');
  MC(CM_SAVEAS, 'Enregistrer ~sous...', 'Save ~As...');
  MC(CM_SAVEALL, 'Enregistrer ~tout', 'Save A~ll');
  MC(CM_AUTOSAVE, 'Enregistrement a~utomatique', 'A~uto Save');
  MSub(CM_PREFMENU, '~Pr^ef^erences', '~Preferences');
  H2 := MenuOpen;
  MC(CM_PREFS, '~Param^gtres', '~Settings');
  MC(CM_SETJSON, 'Param^gtres utilisateur (~JSON)', 'User Settings (~JSON)');
  MC(CM_WSSETJSON, 'Param^gtres de l''~espace de travail (JSON)', '~Workspace Settings (JSON)');
  MC(CM_KEYS, '~Raccourcis clavier', '~Keyboard Shortcuts');
  MenuClose(H2, 4);
  MSep;
  MC(CM_REVERT, 'R^eta~blir le fichier', 'Re~vert File');
  MC(CM_CLOSEEDITOR, 'Fermer l''^e~diteur', 'Clos~e Editor');
  MC(CM_CLOSEFOLDER, 'Fermer le dossier', 'Close Folder');
  MSep;
  MC(CM_EXIT, '~Quitter', 'E~xit');
  MenuClose(H1, MCount);
  { Edition }
  MSub(200, '~Edition', '~Edit');
  H1 := MenuOpen; MCount := 0;
  MC(CM_UNDO, '~Annuler', '~Undo');
  MC(CM_REDO, '~R^etablir', '~Redo');
  MSep;
  MC(CM_CUT, 'Co~uper', 'Cu~t');
  MC(CM_COPY, '~Copier', '~Copy');
  MC(CM_PASTE, 'C~oller', '~Paste');
  MSep;
  MC(CM_FIND, 'Rec~hercher', '~Find');
  MC(CM_REPLACE, 'Rem~placer', '~Replace');
  MSep;
  MC(CM_FINDFILES, 'Rechercher dans les ~fichiers', 'Find ~in Files');
  MC(CM_REPLFILES, 'Remplacer dans les fic~hiers', 'Replace in Fi~les');
  MSep;
  MC(CM_TOGCOMMENT, 'Basculer le co~mmentaire de ligne', 'Toggle ~Line Comment');
  MC(CM_BLKCOMMENT, 'Basculer le commentaire de ~bloc', 'Toggle ~Block Comment');
  MenuClose(H1, MCount);
  { Selection }
  MSub(300, '~S^election', '~Selection');
  H1 := MenuOpen; MCount := 0;
  MC(CM_SELALL, '~S^electionner tout', '~Select All');
  MC(CM_SELLINE, 'S^electionner la ~ligne', 'Select ~Line');
  MSep;
  MC(CM_COPYUP, '~Copier la ligne en haut', '~Copy Line Up');
  MC(CM_COPYDOWN, 'Co~pier la ligne en bas', 'Co~py Line Down');
  MC(CM_MOVEUP, 'D^e~placer la ligne vers le haut', 'Mo~ve Line Up');
  MC(CM_MOVEDOWN, 'D^eplacer la ligne vers le ~bas', 'Move Line ~Down');
  MSep;
  MC(CM_ADDNEXT, 'Ajouter l''occurrence ~suivante', 'Add ~Next Occurrence');
  MC(CM_DELLINE, 'Supprimer la ligne', 'Delete Line');
  MC(CM_INSBELOW, 'Ins^erer une ligne en dessous', 'Insert Line Below');
  MC(CM_INSABOVE, 'Ins^erer une ligne au-dessus', 'Insert Line Above');
  MSep;
  MC(CM_INSMODE, 'Mode ~Refrappe', 'Overt~ype Mode');
  MenuClose(H1, MCount);
  { Affichage }
  MSub(400, '~Affichage', '~View');
  H1 := MenuOpen; MCount := 0;
  MC(CM_PALETTE, '~Palette de commandes...', '~Command Palette...');
  MSep;
  MSub(CM_APPMENU, 'Appa~rence', '~Appearance');
  H2 := MenuOpen;
  MC(CM_FULLSCREEN, '~Plein ^ecran', '~Full Screen');
  MC(CM_ZEN, 'Mode ~Zen', '~Zen Mode');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MC(CM_TOGSIDE, 'Barre ~lat^erale principale', 'Primary ~Side Bar');
  MC(CM_TOGSTATUS, 'Barre d''^~etat', 'Status ~Bar');
  MC(CM_TOGACT, 'Barre d''~activit^e', '~Activity Bar');
  MC(CM_TOGPANEL, 'Pa~nneau', '~Panel');
  MC(CM_MAXPANEL, 'Agrandir le panneau', 'Maximize Panel');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MC(CM_MINIMAP, '~Minimap', '~Minimap');
  MC(CM_RENDERWS, 'Afficher les ~espaces', 'Render ~Whitespace');
  MC(CM_LINENUMS, 'Num^eros de li~gne', '~Line Numbers');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MC(CM_ZOOMIN, 'Zoom a~vant', 'Zoom ~In');
  MC(CM_ZOOMOUT, 'Zoom a~rri^gre', 'Zoom ~Out');
  MC(CM_ZOOMRESET, 'R^einitialiser le zoom', 'Reset Zoom');
  MenuClose(H2, 17);
  MSub(CM_LAYMENU, '~Disposition de l''^editeur', 'Editor ~Layout');
  H2 := MenuOpen;
  MC(CM_SPLIT, 'Fractionner ~^a droite', 'Split ~Right');
  MC(CM_SPLITDOWN, 'Fractionner en ~bas', 'Split ~Down');
  MC(CM_JOINGROUPS, '~Un seul groupe', '~Single');
  MenuClose(H2, 3);
  MSep;
  MC(CM_VEXPLORER, '~Explorateur', '~Explorer');
  MC(CM_VSEARCH, '~Rechercher', '~Search');
  MC(CM_VSCM, '~Contr^ole de code source', 'Source ~Control');
  MC(CM_VRUN, 'E~x^ecuter', '~Run');
  MC(CM_VEXT, 'Ex~tensions', 'E~xtensions');
  MSep;
  MC(CM_VPROBLEMS, 'Pro~bl^gmes', '~Problems');
  MC(CM_VOUTPUT, '~Sortie', '~Output');
  MC(CM_VTERMINAL, '~Terminal', '~Terminal');
  MSep;
  MC(CM_WRAP, 'Retour automatique ^a la ~ligne', 'Word ~Wrap');
  MC(CM_DIFFINLINE, 'Comparaison en ~ligne', '~Inline Diff');
  MenuClose(H1, MCount);
  { Atteindre }
  MSub(500, 'A~tteindre', '~Go');
  H1 := MenuOpen; MCount := 0;
  MC(CM_BACK, '~Pr^ec^edent', '~Back');
  MC(CM_FWD, '~Suivant', '~Forward');
  MSep;
  MC(CM_NEXTTAB, '^Editeur s~uivant', '~Next Editor');
  MC(CM_PREVTAB, '^Editeur pr^e~c^edent', 'P~revious Editor');
  MSep;
  MC(CM_QUICKOPEN, 'Atteindre le ~fichier...', 'Go to ~File...');
  MC(CM_GOTOSYM, 'Atteindre le s~ymbole dans l''^editeur...', 'Go to ~Symbol in Editor...');
  MC(CM_GOTODEF, 'Atteindre la ~d^efinition', 'Go to ~Definition');
  MC(CM_GOTOLINE, 'Atteindre la ~ligne/colonne...', 'Go to ~Line/Column...');
  MC(CM_GOBRACKET, 'Atteindre le ~crochet', 'Go to ~Bracket');
  MSep;
  MC(CM_NEXTPROB, 'Probl^gme s~uivant', 'Next ~Problem');
  MC(CM_PREVPROB, 'Probl^gme pr^ec^edent', 'Previous Problem');
  MSep;
  MC(CM_FOLD, 'Pl~ier', 'F~old');
  MC(CM_UNFOLD, 'D^e~plier', '~Unfold');
  MC(CM_FOLDALL, 'Plier ~tout', 'Fold ~All');
  MC(CM_UNFOLDALL, 'D^eplier t~out', 'Unfold A~ll');
  MenuClose(H1, MCount);
  { Executer }
  MSub(600, 'E~x^ecuter', '~Run');
  H1 := MenuOpen; MCount := 0;
  MC(CM_RUNDEBUG, '~D^emarrer le d^ebogage', '~Start Debugging');
  MC(CM_RUNNODEBUG, 'E~x^ecuter sans d^ebogage', 'Run ~Without Debugging');
  MC(CM_STOP, '~Arr^xter', 'S~top');
  MSep;
  MC(CM_OPENLAUNCH, '~Ouvrir les configurations', '~Open Configurations');
  MC(CM_ADDCONFIG, 'A~jouter une configuration...', 'A~dd Configuration...');
  MC(CM_RUNLAUNCH, '~S^electionner une configuration...', 'Se~lect Configuration...');
  MenuClose(H1, MCount);
  { Terminal }
  MSub(700, '~Terminal', '~Terminal');
  H1 := MenuOpen; MCount := 0;
  MC(CM_NEWTERM, '~Nouveau terminal', '~New Terminal');
  MSep;
  MC(CM_RUNTASK, 'Ex^ecuter la ~t^Ache...', 'Run ~Task...');
  MC(CM_RUNBUILD, 'Ex^ecuter la t^Ache de ~g^en^eration...', 'Run ~Build Task...');
  MC(CM_RUNACTIVE, 'Ex^ecuter le fichier ~actif', 'Run ~Active File');
  MC(CM_RUNSEL, 'Ex^ecuter le texte ~s^electionn^e', 'Run ~Selected Text');
  MSep;
  MC(CM_CONFTASKS, '~Configurer les t^Aches...', '~Configure Tasks...');
  MC(CM_CONFBUILD, 'Configurer la t^Ache de g^en^eration par ~d^efaut...', 'Configure Default Build Tas~k...');
  MSep;
  MC(CM_CLEARTERM, '~Effacer le terminal', 'C~lear Terminal');
  MC(CM_KILLTERM, 'Tuer le ter~minal', '~Kill Terminal');
  MenuClose(H1, MCount);
  { Chat : clavardage avec ZeroCode (panneau de droite) }
  MSub(900, '~Chat', '~Chat');
  H1 := MenuOpen; MCount := 0;
  MC(CM_CHATTOG, '~Ouvrir le panneau de clavardage', '~Open Chat');
  MC(CM_CHATNEW, '~Nouvelle conversation', '~New Chat');
  MC(CM_CHATHIST, '~Historique des conversations...', 'Chat ~History...');
  MSep;
  MC(CM_CHATTAB1, 'Onglet ~1 : ZeroCode', 'Tab ~1: ZeroCode');
  MC(CM_CHATTAB1 + 1, 'Onglet ~2 : OpenAI', 'Tab ~2: OpenAI');
  MC(CM_CHATTAB1 + 2, 'Onglet ~3 : Anthropic', 'Tab ~3: Anthropic');
  MSep;
  MC(CM_CHATATTACH, '~Joindre le fichier courant', '~Attach Active File');
  MC(CM_CHATSVC, 'Choisir le ~service et le mod^gle...', 'Select ~Service and Model...');
  MC(CM_CHATMODE, 'Choisir le mo~de...', 'Select ~Mode...');
  MC(CM_CHATSTOP, '~Arr^xter la r^eponse', 'S~top Response');
  MSep;
  MC(CM_CHATSET, '~Param^gtres du clavardage...', 'Chat Se~ttings...');
  MC(CM_CHATKEYS, '~Cl^es d''API (ZeroCode)...', 'API ~Keys (ZeroCode)...');
  MSep;
  MC(CM_CHATMAX, 'A~grandir le panneau', 'Ma~ximize Chat');
  MC(CM_CHATCLOSE, '~Fermer le panneau', '~Close Chat');
  MenuClose(H1, MCount);
  { Aide }
  MSub(800, 'A~ide', '~Help');
  H1 := MenuOpen; MCount := 0;
  MC(CM_WELCOME, '~Bienvenue', '~Welcome');
  MC(CM_PALETTE, 'Afficher toutes les ~commandes', 'Show All ~Commands');
  MC(CM_KEYS, '~R^ef^erence des raccourcis clavier', '~Keyboard Shortcuts Reference');
  MC(CM_CLIHELP, 'Options de la ~ligne de commande', 'Command ~Line Options');
  MSep;
  MC(CM_SHOWLOG, 'Afficher la ~sortie', 'Show ~Output');
  MSep;
  MC(CM_ABOUT, '~A propos de ' + PRODUCT, '~About ' + PRODUCT);
  MenuClose(H1, MCount);
  MenuClose(H0, 9);
  MenuHw := WinCreateMenu(Frame, LongInt(@MenuT));
End;

Procedure UpdateMenus;
Var W : LongInt;
Begin
  If (MenuHw = 0) Or TestMode Then Exit;
  W := ActEdit;
  MenuAttr(CM_AUTOSAVE, MIA_CHECKED, SetAutoSave);
  MenuAttr(CM_TOGSIDE, MIA_CHECKED, SideOn);
  MenuAttr(CM_TOGSTATUS, MIA_CHECKED, StatusOn);
  MenuAttr(CM_TOGACT, MIA_CHECKED, ActOn);
  MenuAttr(CM_TOGPANEL, MIA_CHECKED, PanelOn);
  MenuAttr(CM_MAXPANEL, MIA_CHECKED, PanelMax);
  MenuAttr(CM_MINIMAP, MIA_CHECKED, MiniOn);
  MenuAttr(CM_RENDERWS, MIA_CHECKED, SetRenderWs);
  MenuAttr(CM_LINENUMS, MIA_CHECKED, SetLineNumbers);
  MenuAttr(CM_WRAP, MIA_CHECKED, SetWordWrap);
  MenuAttr(CM_DIFFINLINE, MIA_CHECKED, DiffInline);
  MenuAttr(CM_FULLSCREEN, MIA_CHECKED, FullOn);
  MenuAttr(CM_ZEN, MIA_CHECKED, ZenOn);
  MenuAttr(CM_INSMODE, MIA_CHECKED, Not InsMode);
  MenuAttr(CM_STOP, MIA_DISABLED, Not JobBusy);
  MenuAttr(CM_SAVE, MIA_DISABLED, W < 0);
  MenuAttr(CM_SAVEAS, MIA_DISABLED, W < 0);
  MenuAttr(CM_REVERT, MIA_DISABLED, (W < 0) Or (Docs[MaxI(W, 0)].FileName = ''));
  MenuAttr(CM_UNDO, MIA_DISABLED, (W < 0) Or Not UndoAvail(MaxI(W, 0)));
  MenuAttr(CM_REDO, MIA_DISABLED, (W < 0) Or Not RedoAvail(MaxI(W, 0)));
  MenuAttr(CM_CLOSEFOLDER, MIA_DISABLED, NRoots = 0);
  MenuAttr(CM_SAVEWSAS, MIA_DISABLED, NRoots = 0);
  MenuAttr(CM_WSSETJSON, MIA_DISABLED, NRoots = 0);
  MenuAttr(CM_CHATTOG, MIA_CHECKED, ChatOn);
  MenuAttr(CM_CHATMAX, MIA_CHECKED, ChatOn And ChatMax);
  MenuAttr(CM_CHATATTACH, MIA_CHECKED, ChatAttach);
  MenuAttr(CM_CHATSTOP, MIA_DISABLED, Not Chats[ChatTab].Busy);
  MenuAttr(CM_CHATCLOSE, MIA_DISABLED, Not ChatOn);
  For W := 0 To CHATN - 1 Do MenuAttr(CM_CHATTAB1 + W, MIA_CHECKED, ChatOn And (ChatTab = W));
  BuildRecentMenu;
End;

{ ==================================================================== }
{ Ecriture des parametres utilisateur (settings.json)                    }
{ ==================================================================== }
{ Le fichier est relu dans l'arbre JN, la cle changee (a la racine, en
  nom plat "editor.tabSize" comme VS Code), puis l'arbre entier est
  reecrit en UTF-8 : les autres cles et leurs valeurs sont conservees
  (les commentaires, eux, sont perdus). }

Var JOutF : Text;

Function JEsc(S : String) : String;
Var K : LongInt; R : String;
Begin
  R := '';
  For K := 1 To Length(S) Do
    Case S[K] Of
      '"' : R := R + '\"';
      '\' : R := R + '\\';
      #10 : R := R + '\n';
      #13 : R := R + '\r';
      #9 : R := R + '\t';
    Else
      R := R + S[K];
    End;
  JEsc := Cp850ToUtf8(R);
End;

Procedure JWrite(N, Ind : LongInt; Last : Boolean);
Var C : LongInt; Pre : String;
Begin
  Pre := Spaces(Ind * 4);
  Write(JOutF, Pre);
  If (JN[N].Parent >= 0) And (JN[JN[N].Parent].Kind = 0) Then Write(JOutF, '"', JEsc(JN[N].Key), '": ');
  Case JN[N].Kind Of
    0, 1 :
      Begin
        If JN[N].Kind = 0 Then Write(JOutF, '{') Else Write(JOutF, '[');
        C := JN[N].First;
        If C >= 0 Then
        Begin
          WriteLn(JOutF);
          While C >= 0 Do
          Begin
            JWrite(C, Ind + 1, JN[C].Next < 0);
            C := JN[C].Next;
          End;
          Write(JOutF, Pre);
        End;
        If JN[N].Kind = 0 Then Write(JOutF, '}') Else Write(JOutF, ']');
      End;
    2 : Write(JOutF, '"', JEsc(JN[N].Val), '"');
    5 : Write(JOutF, 'null');
  Else
    Write(JOutF, JN[N].Val);
  End;
  If Not Last Then Write(JOutF, ',');
  WriteLn(JOutF);
End;

{ racine des parametres utilisateur (nouvel objet si le fichier manque) }
Function UserRoot(N : String) : LongInt;
Var R : LongInt;
Begin
  R := -1;
  If FileExists(N) Then R := JsonParseFile(N);
  If (R < 0) Or (JN[R].Kind <> 0) Then
  Begin
    NJN := 0; JErr := '';
    R := JNew(0, '', -1);
  End;
  UserRoot := R;
End;

{ fixer la cle K : Kind 2 chaine, 3 nombre, 4 booleen, 6 liste de motifs (objet) }
Procedure JSetKey(R : LongInt; K : String; Kind : LongInt; V : String);
Var C, P : LongInt; G : String;
Begin
  C := JGet(R, K);
  If C < 0 Then C := JNew(2, K, R);
  If C < 0 Then Exit;
  JN[C].First := -1;
  If Kind = 6 Then
  Begin
    JN[C].Kind := 0;
    JN[C].Val := '';
    V := V + ',';
    While V <> '' Do
    Begin
      P := Pos(',', V);
      G := Trim(Copy(V, 1, P - 1));
      V := Copy(V, P + 1, 255);
      If G <> '' Then
      Begin
        P := JNew(4, G, C);
        If P >= 0 Then JN[P].Val := 'true';
      End;
    End;
  End
  Else
  Begin
    JN[C].Kind := Kind;
    JN[C].Val := Copy(V, 1, 200);
  End;
End;

Function JSaveFile(R : LongInt; N : String) : Boolean;
Begin
  JSaveFile := False;
  Assign(JOutF, N);
  {$I-} Rewrite(JOutF); {$I+}
  If IOResult <> 0 Then Exit;
  JWrite(R, 0, True);
  Close(JOutF);
  JSaveFile := IOResult = 0;
End;

Function BoolS(B : Boolean) : String;
Begin
  If B Then BoolS := 'true' Else BoolS := 'false';
End;

{ un parametre change (menus, barre d'etat) : enregistre dans le fichier
  de l'utilisateur }
Procedure UserSet(K : String; Kind : LongInt; V : String);
Var R : LongInt;
Begin
  If TestMode Or (UserSetN = '') Then Exit;
  R := UserRoot(UserSetN);
  If R < 0 Then Exit;
  JSetKey(R, K, Kind, V);
  If Not JSaveFile(R, UserSetN) Then
    StatusMsg := L2('Impossible d'''#130'crire ', 'Cannot write ') + UserSetN;
End;

Procedure ReloadSettings;
Begin
  LoadAllSettings;
  MiniOn := SetMinimap;
  If SetErr <> '' Then StatusMsg := SetErr;
  UpdateMenus;
  Redraw;
End;

{ ==================================================================== }
{ Boites de dialogue (modales : boucle de messages imbriquee)            }
{ ==================================================================== }

Const
  ID_DOK = 1; ID_DCANCEL = 2; ID_DLIST = 10; ID_DEF = 11; ID_DCAT = 12; ID_DUP = 13; ID_DJSON = 14;
  ID_SET0 = 100;
  FD_OPEN = 1; FD_FOLDER = 2; FD_SAVE = 3; FD_WS = 4; FD_WSSAVE = 5;

Var
  DlgFr, DlgCl, DlgEf, DlgLb, DlgRes, DlgMode : LongInt;
  DlgDir, DlgOut, DlgPrompt : String;
  DlgItems : Array[0..511] Of String[64];
  DlgNItems : LongInt;

Procedure KillBox(Fr : LongInt);
Begin
  If Fr = 0 Then Exit;
  Dummy := WinSetActiveWindow(HWND_DESKTOP, Frame);
  Dummy := WinDestroyWindow(Fr);
  Dummy := WinPostMsg(Client, WM_REACTIVATE, 0, 0);
End;

Function OpenBox(Cls, Title : String; Wd, Ht : LongInt; Var Cl : LongInt) : LongInt;
Var Fl, Fr, Sw, Sh : LongInt;
Begin
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_DLGBORDER;
  Cl := 0;
  Fr := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z(Cls), Z2(Title), 0, 0, 0, LongInt(@Cl));
  If Fr <> 0 Then
  Begin
    Sw := WinQuerySysValue(HWND_DESKTOP, 20); Sh := WinQuerySysValue(HWND_DESKTOP, 21);
    Dummy := WinSetWindowPos(Fr, HWND_TOP, MaxI(0, (Sw - Wd) Div 2), MaxI(0, (Sh - Ht) Div 2), Wd, Ht,
                             SWP_SIZE Or SWP_MOVE Or SWP_SHOW Or SWP_ZORDER Or SWP_ACTIVATE);
    Dummy := WinSetActiveWindow(HWND_DESKTOP, Fr);
  End;
  OpenBox := Fr;
End;

Function MkButton(H, Id, X, Y, Wd : LongInt; S : String; Def : Boolean) : LongInt;
Var St : LongInt;
Begin
  St := WS_VISIBLE Or WS_TABSTOP Or BS_PUSHBUTTON;
  If Def Then St := St Or BS_DEFAULT;
  MkButton := WinCreateWindow(H, WC_BUTTON, Z(S), St, X, Y, Wd, 26, H, HWND_TOP, Id, 0, 0);
End;

Function KeyDown(Mp1 : LongInt) : Boolean;
Begin
  KeyDown := ((Lo16(Mp1) And KC_KEYUP) = 0) And ((Lo16(Mp1) And KC_VIRTUALKEY) <> 0);
End;

{ texte d'une boite (Y compte depuis le haut) }
Procedure DlgText(Hps, Hgt, X, Y : LongInt; S : String; Fg : LongInt);
Var R : Array[0..3] Of LongInt;
Begin
  R[0] := X; R[2] := X + Length(S) * CHW + 2;
  R[3] := Hgt - Y; R[1] := R[3] - CHH;
  PutZ(LongInt(@TxtBuf), S);
  Dummy := WinDrawText(Hps, Length(S), LongInt(@TxtBuf), LongInt(@R), Fg, CLR_PALEGRAY, 0);
End;

{ attendre la fin de la boite (boucle imbriquee) ; rend DlgRes }
Function DlgWait : LongInt;
Var M : Array[0..7] Of LongInt;
Begin
  Inc(InModal);
  DlgRes := 0;
  While DlgRes = 0 Do
  Begin
    If WinGetMsg(Hab, LongInt(@M), 0, 0, 0) = 0 Then
    Begin
      { WM_QUIT : le remettre pour la boucle principale }
      DlgRes := 2;
      Dummy := WinPostMsg(Client, WM_CLOSE, 0, 0);
      Break;
    End;
    Dummy := WinDispatchMsg(Hab, LongInt(@M));
  End;
  Dec(InModal);
  DlgWait := DlgRes;
End;

Function EfText(H : LongInt) : String;
Var N : LongInt;
Begin
  N := WinQueryWindowText(H, 255, LongInt(@TxtBuf));
  If N < 0 Then N := 0;
  EfText := GetZ(LongInt(@TxtBuf));
End;

{ --- boite de fichier / dossier (a la maniere d'OS/2) --- }

Var FdMask : String;

Procedure FdFill;
Var SR : SearchRec; K, I, Nd : LongInt; S : String; Drv : Char; Tmp : String[64];

  Procedure Ins(T : String);
  Begin
    If DlgNItems >= 512 Then Exit;
    DlgItems[DlgNItems] := Copy(T, 1, 64);
    Inc(DlgNItems);
  End;

Begin
  DlgNItems := 0;
  If Length(DlgDir) > 3 Then Ins('[..]');
  FindFirst(DlgDir + '*.*', Directory, SR);
  While DosError = 0 Do
  Begin
    If ((SR.Attr And Directory) <> 0) And (SR.Name <> '.') And (SR.Name <> '..') Then Ins('[' + SR.Name + ']');
    FindNext(SR);
  End;
  Nd := DlgNItems;
  { tri simple des dossiers }
  For K := 1 To Nd - 1 Do
    For I := K + 1 To Nd - 1 Do
      If UpStr(DlgItems[I]) < UpStr(DlgItems[K]) Then
      Begin
        Tmp := DlgItems[I]; DlgItems[I] := DlgItems[K]; DlgItems[K] := Tmp;
      End;
  If DlgMode <> FD_FOLDER Then
  Begin
    FindFirst(DlgDir + '*.*', AnyFile, SR);
    While DosError = 0 Do
    Begin
      If (SR.Attr And (Directory Or VolumeID)) = 0 Then
        If GlobList(FdMask, SR.Name) Then Ins(SR.Name);
      FindNext(SR);
    End;
    For K := Nd To DlgNItems - 1 Do
      For I := K + 1 To DlgNItems - 1 Do
        If UpStr(DlgItems[I]) < UpStr(DlgItems[K]) Then
        Begin
          Tmp := DlgItems[I]; DlgItems[I] := DlgItems[K]; DlgItems[K] := Tmp;
        End;
  End;
  For Drv := 'A' To 'Z' Do
    If (Drv = 'C') Or (Drv = 'D') Or ((Drv <> 'A') And (Drv <> 'B') And IsDir(Drv + ':\')) Then Ins('[-' + Drv + '-]');
  If DlgLb <> 0 Then
  Begin
    Dummy := WinSendMsg(DlgLb, LM_DELETEALL, 0, 0);
    For K := 0 To DlgNItems - 1 Do
    Begin
      S := DlgItems[K];
      PutZ(LongInt(@TxtBuf), S);
      Dummy := WinSendMsg(DlgLb, LM_INSERTITEM, -1, LongInt(@TxtBuf));
    End;
  End;
  If DlgCl <> 0 Then Dummy := WinInvalidateRect(DlgCl, 0, 0);
End;

{ choisir une entree (double-clic, Entree) ; Vrai si la boite se ferme }
Function FdChoose(S : String) : Boolean;
Var N : String;
Begin
  FdChoose := False;
  S := Trim(S);
  If S = '' Then
  Begin
    If DlgMode = FD_FOLDER Then
    Begin
      DlgOut := DlgDir;
      FdChoose := True;
    End;
    Exit;
  End;
  If S = '[..]' Then
  Begin
    N := Copy(DlgDir, 1, Length(DlgDir) - 1);
    DlgDir := DirOf(N);
    FdFill;
    Exit;
  End;
  If (Copy(S, 1, 2) = '[-') And (Length(S) = 5) Then
  Begin
    DlgDir := S[3] + ':\';
    FdFill;
    Exit;
  End;
  If (S[1] = '[') And (S[Length(S)] = ']') Then
  Begin
    DlgDir := DlgDir + Copy(S, 2, Length(S) - 2) + '\';
    FdFill;
    Exit;
  End;
  { masque }
  If (Pos('*', S) > 0) Or (Pos('?', S) > 0) Then
  Begin
    FdMask := S;
    FdFill;
    Exit;
  End;
  If Not ((Length(S) >= 2) And (S[2] = ':')) And (S[1] <> '\') Then N := DlgDir + S Else N := S;
  N := FullPath(N);
  If IsDir(N) Then
  Begin
    DlgDir := AddSlash(N);
    If DlgMode = FD_FOLDER Then
    Begin
      DlgOut := DlgDir;
      FdChoose := True;
      Exit;
    End;
    FdFill;
    Exit;
  End;
  If DlgMode = FD_FOLDER Then
  Begin
    ShowMsg(L2('Dossier introuvable : ', 'Folder not found: ') + N, PRODUCT, MB_OK Or MB_WARNING);
    Exit;
  End;
  If ((DlgMode = FD_OPEN) Or (DlgMode = FD_WS)) And Not FileExists(N) Then
  Begin
    ShowMsg(L2('Fichier introuvable : ', 'File not found: ') + N, PRODUCT, MB_OK Or MB_WARNING);
    Exit;
  End;
  If ((DlgMode = FD_SAVE) Or (DlgMode = FD_WSSAVE)) And FileExists(N) Then
    If AskBox(N + L2(' existe d'#130'j'#133'. Voulez-vous le remplacer ?', ' already exists. Do you want to replace it?'), PRODUCT,
              MB_YESNO Or MB_WARNING) <> MBID_YES Then Exit;
  DlgOut := N;
  FdChoose := True;
End;

Function FileProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Hps, I : LongInt; Rc : Array[0..3] Of LongInt; S : String;
Begin
  FileProc := 0;
  Case Msg Of
    WM_CREATE :
      Begin
        DlgCl := H;
        DlgEf := WinCreateWindow(H, WC_ENTRYFIELD, 0, WS_VISIBLE Or WS_TABSTOP Or ES_AUTOSCROLL Or ES_MARGIN,
                                 10, 290, 470, 18, H, HWND_TOP, ID_DEF, 0, 0);
        Dummy := WinSendMsg(DlgEf, EM_SETTEXTLIMIT, 250, 0);
        DlgLb := WinCreateWindow(H, WC_LISTBOX, 0, WS_VISIBLE Or WS_TABSTOP, 10, 44, 470, 210, H, HWND_TOP, ID_DLIST, 0, 0);
        If (DlgMode = FD_SAVE) Or (DlgMode = FD_WSSAVE) Then S := L2('Enregistrer', 'Save')
        Else If DlgMode = FD_FOLDER Then S := L2('S'#130'lectionner', 'Select Folder')
        Else S := L2('Ouvrir', 'Open');
        Dummy := MkButton(H, ID_DOK, 270, 8, 100, S, True);
        Dummy := MkButton(H, ID_DCANCEL, 380, 8, 100, L2('Annuler', 'Cancel'), False);
        Dummy := MkButton(H, ID_DUP, 10, 8, 100, L2('Parent', 'Up'), False);
      End;
    WM_PAINT :
      Begin
        Hps := WinBeginPaint(H, 0, 0);
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_PALEGRAY);
        If DlgMode = FD_FOLDER Then S := L2('Nom du dossier :', 'Folder name:') Else S := L2('Nom du fichier :', 'File name:');
        DlgText(Hps, Rc[3], 10, Rc[3] - 310 - 18, S, CLR_BLACK);
        DlgText(Hps, Rc[3], 10, Rc[3] - 256 - 26, L2('R'#130'pertoire : ', 'Directory: ') + DlgDir, CLR_DARKBLUE);
        If DlgMode <> FD_FOLDER Then DlgText(Hps, Rc[3], 120, Rc[3] - 30, L2('Type : ', 'Type: ') + FdMask, CLR_DARKGRAY);
        Dummy := WinEndPaint(Hps);
      End;
    WM_CONTROL :
      If Lo16(Mp1) = ID_DLIST Then
      Begin
        I := WinSendMsg(DlgLb, LM_QUERYSELECTION, -1, 0);
        If (I >= 0) And (I < DlgNItems) Then
        Begin
          If Hi16(Mp1) = LN_ENTER Then
          Begin
            S := DlgItems[I];
            If FdChoose(S) Then DlgRes := 1
            Else Dummy := WinSetWindowText(DlgEf, Z(''));
          End
          Else If Hi16(Mp1) = LN_SELECT Then
            If DlgItems[I][1] <> '[' Then Dummy := WinSetWindowText(DlgEf, Z(DlgItems[I]));
        End;
      End;
    WM_COMMAND :
      Case Lo16(Mp1) Of
        ID_DOK :
          Begin
            S := EfText(DlgEf);
            If (S = '') And (DlgMode = FD_FOLDER) Then
            Begin
              I := WinSendMsg(DlgLb, LM_QUERYSELECTION, -1, 0);
              If (I >= 0) And (I < DlgNItems) And (DlgItems[I][1] = '[') And (DlgItems[I][2] <> '.') And (DlgItems[I][2] <> '-') Then
                S := Copy(DlgItems[I], 2, Length(DlgItems[I]) - 2);
            End;
            If FdChoose(S) Then DlgRes := 1
            Else Dummy := WinSetWindowText(DlgEf, Z(''));
          End;
        ID_DUP : If FdChoose('[..]') Then ;
        ID_DCANCEL : DlgRes := 2;
      End;
    WM_CHAR :
      If KeyDown(Mp1) And ((Hi16(Mp2) = VK_ENTER) Or (Hi16(Mp2) = VK_NEWLINE)) Then
      Begin
        If FdChoose(EfText(DlgEf)) Then DlgRes := 1 Else Dummy := WinSetWindowText(DlgEf, Z(''));
        FileProc := 1;
      End
      Else If KeyDown(Mp1) And (Hi16(Mp2) = VK_ESC) Then
      Begin
        DlgRes := 2;
        FileProc := 1;
      End
      Else FileProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
    WM_CLOSE : DlgRes := 2;
  Else
    FileProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

{ boite de fichier ; rend le chemin choisi ('' : annule) }
Function FileDialog(Mode : LongInt; Title, Dir, Name, Mask : String) : String;
Var Fr, Cl : LongInt;
Begin
  FileDialog := '';
  If TestMode Then Exit;
  DlgMode := Mode;
  If (Dir = '') Or Not IsDir(Dir) Then Dir := WorkDir;
  DlgDir := AddSlash(FullPath(Dir));
  If Mask = '' Then Mask := '*.*';
  FdMask := Mask;
  DlgOut := '';
  DlgLb := 0; DlgEf := 0; DlgCl := 0;
  Fr := OpenBox('VSCFILE', Title, 500, 360, Cl);
  If Fr = 0 Then Exit;
  DlgFr := Fr;
  FdFill;
  If Name <> '' Then
  Begin
    Dummy := WinSetWindowText(DlgEf, Z(Name));
    Dummy := WinSendMsg(DlgEf, EM_SETSEL, Length(Name) Shl 16, 0);
  End;
  Dummy := WinSetFocus(HWND_DESKTOP, DlgEf);
  If DlgWait = 1 Then FileDialog := DlgOut;
  KillBox(Fr);
  DlgFr := 0; DlgLb := 0; DlgEf := 0; DlgCl := 0;
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
End;

{ --- A propos --- }

Function AboutProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Hps, Y, X : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  AboutProc := 0;
  Case Msg Of
    WM_CREATE : Dummy := MkButton(H, ID_DOK, 170, 10, 100, 'OK', True);
    WM_PAINT :
      Begin
        Hps := WinBeginPaint(H, 0, 0);
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_PALEGRAY);
        Y := Rc[3] - 20;
        X := 20;
        { logo : deux crochets }
        FillR(Hps, X, 18, X + 6, 52, CLR_DARKBLUE);
        FillR(Hps, X, 18, X + 16, 24, CLR_DARKBLUE);
        FillR(Hps, X, 46, X + 16, 52, CLR_DARKBLUE);
        FillR(Hps, X + 30, 18, X + 36, 52, CLR_BLUE);
        FillR(Hps, X + 20, 18, X + 36, 24, CLR_BLUE);
        FillR(Hps, X + 20, 46, X + 36, 52, CLR_BLUE);
        DlgText(Hps, Rc[3], 76, 20, PRODUCT, CLR_DARKBLUE);
        DlgText(Hps, Rc[3], 76, 40, 'Version : ' + VERSION + ' (OS2-Zero)', CLR_BLACK);
        DlgText(Hps, Rc[3], 76, 58, L2('Compatible avec la ligne de commande de VS Code ', 'Command line compatible with VS Code ') + VSCVER, CLR_BLACK);
        DlgText(Hps, Rc[3], 76, 76, 'Commit : ' + COMMITID, CLR_BLACK);
        DlgText(Hps, Rc[3], 20, 104, L2('Un '#130'diteur de code '#130'crit en Pascal pour OS2-Zero,', 'A code editor written in Pascal for OS2-Zero,'), CLR_BLACK);
        DlgText(Hps, Rc[3], 20, 122, L2('compil'#130' par OS2PC. Ce n''est pas un produit Microsoft.', 'built with OS2PC. Not a Microsoft product.'), CLR_BLACK);
        DlgText(Hps, Rc[3], 20, 148, L2('Outils : CSC, CPPC, OS2PC, NODE, PYTHON3, GIT...', 'Tools: CSC, CPPC, OS2PC, NODE, PYTHON3, GIT...'), CLR_DARKGRAY);
        DlgText(Hps, Rc[3], 20, 166, 'Sylvain Maltais - www.gladir.com/os2-0', CLR_DARKGRAY);
        If Y < 0 Then ;
        Dummy := WinEndPaint(Hps);
      End;
    WM_COMMAND : DlgRes := 1;
    WM_CHAR :
      If KeyDown(Mp1) And ((Hi16(Mp2) = VK_ENTER) Or (Hi16(Mp2) = VK_NEWLINE) Or (Hi16(Mp2) = VK_ESC)) Then
      Begin
        DlgRes := 1;
        AboutProc := 1;
      End
      Else AboutProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
    WM_CLOSE : DlgRes := 2;
  Else
    AboutProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

Procedure AboutBox;
Var Fr, Cl : LongInt;
Begin
  If TestMode Then Exit;
  Fr := OpenBox('VSCABOUT', L2('A propos de ', 'About ') + PRODUCT, 460, 260, Cl);
  If Fr = 0 Then Exit;
  Dummy := DlgWait;
  KillBox(Fr);
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
End;

{ --- Parametres (categories a gauche, reglages a droite) --- }

Const
  MAXSETK = 24;
  SK_BOOL = 4; SK_NUM = 3; SK_STR = 2; SK_GLOB = 6;

Var
  SetKey : Array[0..MAXSETK - 1] Of String[40];
  SetLbl : Array[0..MAXSETK - 1] Of String[70];
  SetHint : Array[0..MAXSETK - 1] Of String[60];
  SetKind, SetCat : Array[0..MAXSETK - 1] Of LongInt;
  SetVal0 : Array[0..MAXSETK - 1] Of String;  { valeur a l'ouverture }
  SetCtl : Array[0..MAXSETK - 1] Of LongInt;
  NSetK, SetCurCat : LongInt;
  SetChanged : Array[0..MAXSETK - 1] Of Boolean;
  SetNewVal : Array[0..MAXSETK - 1] Of String;

Procedure SK(Cat, Kind : LongInt; Key, Fr, En, Hint : String);
Begin
  If NSetK >= MAXSETK Then Exit;
  SetKey[NSetK] := Key;
  SetLbl[NSetK] := Copy(L2(Fr, En), 1, 70);
  SetHint[NSetK] := Hint;
  SetKind[NSetK] := Kind;
  SetCat[NSetK] := Cat;
  Inc(NSetK);
End;

Procedure SetTableInit;
Begin
  NSetK := 0;
  SK(0, SK_NUM, 'editor.tabSize', 'Taille des tabulations', 'Tab Size', '1..16');
  SK(0, SK_BOOL, 'editor.insertSpaces', 'Ins^erer des espaces (Tab)', 'Insert Spaces', '');
  SK(0, SK_STR, 'editor.wordWrap', 'Retour automatique ^a la ligne', 'Word Wrap', 'off | on');
  SK(0, SK_NUM, 'editor.fontSize', 'Taille de police', 'Font Size', '14, 16, 20, 24');
  SK(0, SK_STR, 'editor.lineNumbers', 'Num^eros de ligne', 'Line Numbers', 'on | off');
  SK(0, SK_BOOL, 'editor.minimap.enabled', 'Minimap', 'Minimap', '');
  SK(0, SK_STR, 'editor.renderWhitespace', 'Afficher les espaces blancs', 'Render Whitespace', 'none | all');
  SK(1, SK_STR, 'files.autoSave', 'Enregistrement automatique', 'Auto Save', 'off | afterDelay | onFocusChange');
  SK(1, SK_NUM, 'files.autoSaveDelay', 'D^elai (ms)', 'Auto Save Delay (ms)', '1000');
  SK(1, SK_STR, 'files.eol', 'Fin de ligne par d^efaut', 'Default End of Line', 'CRLF | LF');
  SK(1, SK_STR, 'files.encoding', 'Encodage par d^efaut', 'Default Encoding', 'utf8 | utf8bom | cp850');
  SK(1, SK_GLOB, 'files.exclude', 'Fichiers exclus (motifs)', 'Files: Exclude (globs)', '**/.git, **/*.obj');
  SK(1, SK_BOOL, 'files.trimTrailingWhitespace', 'Supprimer les espaces de fin', 'Trim Trailing Whitespace', '');
  SK(1, SK_BOOL, 'files.insertFinalNewline', 'Ins^erer une fin de ligne finale', 'Insert Final Newline', '');
  SK(1, SK_BOOL, 'explorer.confirmDelete', 'Confirmer la suppression', 'Confirm Delete', '');
  SK(2, SK_GLOB, 'search.exclude', 'Exclus de la recherche (motifs)', 'Search: Exclude (globs)', '**/node_modules');
  SK(3, SK_STR, 'terminal.integrated.cwd', 'Dossier de d^epart du terminal', 'Terminal Cwd', 'C:\PROJET');
  SK(4, SK_BOOL, 'git.enabled', 'Git activ^e', 'Git: Enabled', '');
  SK(5, SK_STR, 'workbench.startupEditor', 'Au d^emarrage', 'Startup Editor', 'welcomePage | none');
  SK(5, SK_STR, 'workbench.colorTheme', 'Th^gme de couleur', 'Color Theme', 'OS/2 Warp');
End;

Function SetCurVal(I : LongInt) : String;
Var K : String;
Begin
  K := SetKey[I];
  SetCurVal := '';
  If K = 'editor.tabSize' Then SetCurVal := IStr(SetTabSize)
  Else If K = 'editor.insertSpaces' Then SetCurVal := BoolS(SetInsertSpaces)
  Else If K = 'editor.wordWrap' Then Begin If SetWordWrap Then SetCurVal := 'on' Else SetCurVal := 'off'; End
  Else If K = 'editor.fontSize' Then SetCurVal := IStr(SetFontSize)
  Else If K = 'editor.lineNumbers' Then Begin If SetLineNumbers Then SetCurVal := 'on' Else SetCurVal := 'off'; End
  Else If K = 'editor.minimap.enabled' Then SetCurVal := BoolS(MiniOn)
  Else If K = 'editor.renderWhitespace' Then Begin If SetRenderWs Then SetCurVal := 'all' Else SetCurVal := 'none'; End
  Else If K = 'files.autoSave' Then SetCurVal := SetAutoSaveMode
  Else If K = 'files.autoSaveDelay' Then SetCurVal := IStr(SetAutoDelay)
  Else If K = 'files.eol' Then Begin If SetEol = EL_LF Then SetCurVal := 'LF' Else SetCurVal := 'CRLF'; End
  Else If K = 'files.encoding' Then
  Begin
    If SetEnc = EN_UTF8BOM Then SetCurVal := 'utf8bom' Else If SetEnc = EN_CP850 Then SetCurVal := 'cp850' Else SetCurVal := 'utf8';
  End
  Else If K = 'files.exclude' Then SetCurVal := SetFilesExclude
  Else If K = 'files.trimTrailingWhitespace' Then SetCurVal := BoolS(SetTrimWs)
  Else If K = 'files.insertFinalNewline' Then SetCurVal := BoolS(SetFinalNl)
  Else If K = 'explorer.confirmDelete' Then SetCurVal := BoolS(SetConfirmDelete)
  Else If K = 'search.exclude' Then SetCurVal := SetSearchExclude
  Else If K = 'terminal.integrated.cwd' Then SetCurVal := SetTermCwd
  Else If K = 'git.enabled' Then SetCurVal := BoolS(SetGitEnabled)
  Else If K = 'workbench.startupEditor' Then Begin If SetWelcome Then SetCurVal := 'welcomePage' Else SetCurVal := 'none'; End
  Else If K = 'workbench.colorTheme' Then SetCurVal := SetTheme;
End;

Function CatName(C : LongInt) : String;
Begin
  Case C Of
    0 : CatName := L2(''#144'diteur de texte', 'Text Editor');
    1 : CatName := L2('Fichiers', 'Files');
    2 : CatName := L2('Recherche', 'Search');
    3 : CatName := 'Terminal';
    4 : CatName := 'Git';
  Else
    CatName := L2('Plan de travail', 'Workbench');
  End;
End;

{ lire les controles de la categorie affichee }
Procedure SetReadCtls;
Var K : LongInt; V : String;
Begin
  For K := 0 To NSetK - 1 Do
    If (SetCat[K] = SetCurCat) And (SetCtl[K] <> 0) Then
    Begin
      If SetKind[K] = SK_BOOL Then V := BoolS(WinSendMsg(SetCtl[K], BM_QUERYCHECK, 0, 0) <> 0)
      Else V := Trim(EfText(SetCtl[K]));
      SetNewVal[K] := V;
    End;
End;

Procedure SetMakeCtls;
Var K, Y, H : LongInt;
Begin
  For K := 0 To NSetK - 1 Do
  Begin
    If SetCtl[K] <> 0 Then Dummy := WinDestroyWindow(SetCtl[K]);
    SetCtl[K] := 0;
  End;
  H := DlgCl;
  Y := 330;
  For K := 0 To NSetK - 1 Do
    If SetCat[K] = SetCurCat Then
    Begin
      If SetKind[K] = SK_BOOL Then
      Begin
        SetCtl[K] := WinCreateWindow(H, WC_BUTTON, Z(SetLbl[K]), WS_VISIBLE Or WS_TABSTOP Or BS_AUTOCHECKBOX,
                                     180, Y - 22, 380, 20, H, HWND_TOP, ID_SET0 + K, 0, 0);
        If SetNewVal[K] = 'true' Then Dummy := WinSendMsg(SetCtl[K], BM_SETCHECK, 1, 0);
        Y := Y - 26;
      End
      Else
      Begin
        SetCtl[K] := WinCreateWindow(H, WC_ENTRYFIELD, Z(SetNewVal[K]), WS_VISIBLE Or WS_TABSTOP Or ES_AUTOSCROLL Or ES_MARGIN,
                                     182, Y - 40, 376, 18, H, HWND_TOP, ID_SET0 + K, 0, 0);
        Dummy := WinSendMsg(SetCtl[K], EM_SETTEXTLIMIT, 250, 0);
        Y := Y - 46;
      End;
    End;
  Dummy := WinInvalidateRect(H, 0, 0);
End;

Function SetProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Hps, K, Y, I : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  SetProc := 0;
  Case Msg Of
    WM_CREATE :
      Begin
        DlgCl := H;
        DlgLb := WinCreateWindow(H, WC_LISTBOX, 0, WS_VISIBLE Or WS_TABSTOP, 10, 44, 156, 310, H, HWND_TOP, ID_DCAT, 0, 0);
        For K := 0 To 5 Do
        Begin
          PutZ(LongInt(@TxtBuf), CatName(K));
          Dummy := WinSendMsg(DlgLb, LM_INSERTITEM, -1, LongInt(@TxtBuf));
        End;
        Dummy := MkButton(H, ID_DJSON, 10, 8, 220, L2('Ouvrir les param'#138'tres (JSON)', 'Open Settings (JSON)'), False);
        Dummy := MkButton(H, ID_DOK, 360, 8, 96, 'OK', True);
        Dummy := MkButton(H, ID_DCANCEL, 464, 8, 96, L2('Annuler', 'Cancel'), False);
      End;
    WM_PAINT :
      Begin
        Hps := WinBeginPaint(H, 0, 0);
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_PALEGRAY);
        DlgText(Hps, Rc[3], 10, 6, L2('Utilisateur : ', 'User: ') + Copy(UserSetN, 1, 60), CLR_DARKBLUE);
        DlgText(Hps, Rc[3], 180, 26, CatName(SetCurCat), CLR_BLACK);
        Y := 330;
        For K := 0 To NSetK - 1 Do
          If SetCat[K] = SetCurCat Then
          Begin
            If SetKind[K] = SK_BOOL Then Y := Y - 26
            Else
            Begin
              DlgText(Hps, Rc[3], 180, Rc[3] - Y + 2, SetLbl[K], CLR_BLACK);
              If SetHint[K] <> '' Then
                DlgText(Hps, Rc[3], 188 + Length(SetLbl[K]) * CHW, Rc[3] - Y + 2, '(' + SetHint[K] + ')', CLR_DARKGRAY);
              Y := Y - 46;
            End;
          End;
        Dummy := WinEndPaint(Hps);
      End;
    WM_CONTROL :
      If (Lo16(Mp1) = ID_DCAT) And (Hi16(Mp1) = LN_SELECT) Then
      Begin
        I := WinSendMsg(DlgLb, LM_QUERYSELECTION, -1, 0);
        If (I >= 0) And (I <= 5) And (I <> SetCurCat) Then
        Begin
          SetReadCtls;
          SetCurCat := I;
          SetMakeCtls;
        End;
      End;
    WM_COMMAND :
      Case Lo16(Mp1) Of
        ID_DOK : DlgRes := 1;
        ID_DJSON : DlgRes := 3;
        ID_DCANCEL : DlgRes := 2;
      End;
    WM_CHAR :
      If KeyDown(Mp1) And (Hi16(Mp2) = VK_ESC) Then
      Begin
        DlgRes := 2;
        SetProc := 1;
      End
      Else SetProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
    WM_CLOSE : DlgRes := 2;
  Else
    SetProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

Procedure OpenSettingsJson(User : Boolean); Forward;

Procedure SettingsDialog;
Var Fr, Cl, K, R, Rt : LongInt; V : String; Any : Boolean;
Begin
  If TestMode Then Exit;
  SetTableInit;
  For K := 0 To NSetK - 1 Do
  Begin
    SetVal0[K] := SetCurVal(K);
    SetNewVal[K] := SetVal0[K];
    SetCtl[K] := 0;
  End;
  SetCurCat := 0;
  DlgLb := 0;
  Fr := OpenBox('VSCSET', L2('Param'#138'tres', 'Settings') + ' - ' + PRODUCT, 580, 420, Cl);
  If Fr = 0 Then Exit;
  DlgCl := Cl;
  Dummy := WinSendMsg(DlgLb, LM_SELECTITEM, 0, 1);
  SetMakeCtls;
  R := DlgWait;
  If R <> 2 Then SetReadCtls;
  KillBox(Fr);
  DlgLb := 0; DlgCl := 0;
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
  If R = 2 Then Exit;
  { ecrire ce qui a change }
  Any := False;
  For K := 0 To NSetK - 1 Do
  Begin
    V := SetNewVal[K];
    If V <> SetVal0[K] Then
    Begin
      If Not Any Then
      Begin
        Rt := UserRoot(UserSetN);
        Any := True;
      End;
      If SetKey[K] = 'files.eol' Then
      Begin
        If UpStr(V) = 'LF' Then V := #10 Else If UpStr(V) = 'CRLF' Then V := #13#10 Else V := 'auto';
      End;
      If SetKind[K] = SK_NUM Then
      Begin
        If StrToInt(V, -99999) = -99999 Then Continue;
        V := IStr(StrToInt(V, 0));
      End;
      JSetKey(Rt, SetKey[K], SetKind[K], V);
    End;
  End;
  If Any Then
  Begin
    If JSaveFile(Rt, UserSetN) Then StatusMsg := L2('Param'#138'tres enregistr'#130's dans ', 'Settings saved to ') + UserSetN
    Else StatusMsg := L2('Impossible d'''#130'crire ', 'Cannot write ') + UserSetN;
    ReloadSettings;
  End;
  If R = 3 Then OpenSettingsJson(True);
End;

{ ==================================================================== }
{ Entree rapide : remplissage, filtre, choix                            }
{ ==================================================================== }

Const
  QI_NEWFILE = 1; QI_NEWFOLDER = 2; QI_RENAME = 3; QI_BRANCH = 4; QI_CLONEURL = 5; QI_CLONEDIR = 6;
  QI_STASH = 7; QI_RUNARGS = 8; QI_COMMIT = 9; QI_NEWROOTFILE = 10; QI_GITNAME = 11; QI_GITMAIL = 12;
  JP_CLONE = 10; JP_GITINIT = 11;

Var
  QiBase : Array[0..MAXQI - 1] Of TQItem;
  NQiBase : LongInt;
  QiTarget : String;                   { dossier ou fichier vise (explorateur) }
  CloneUrl : String;

Procedure QiBaseAdd(Lbl, Desc : String; Data, Data2 : LongInt);
Begin
  If NQiBase >= MAXQI Then Exit;
  QiBase[NQiBase].Lbl := Copy(Lbl, 1, 90);
  QiBase[NQiBase].Desc := Copy(Desc, 1, 60);
  QiBase[NQiBase].Data := Data;
  QiBase[NQiBase].Data2 := Data2;
  QiBase[NQiBase].Score := 0;
  Inc(NQiBase);
End;

Procedure QiAdd(Lbl, Desc : String; Data, Data2, Score : LongInt);
Var K, P : LongInt;
Begin
  { insertion triee par score decroissant }
  P := QiN;
  While (P > 0) And (QiItems[P - 1].Score < Score) Do Dec(P);
  If P >= MAXQI Then Exit;
  If QiN < MAXQI Then Inc(QiN);
  For K := QiN - 1 DownTo P + 1 Do QiItems[K] := QiItems[K - 1];
  QiItems[P].Lbl := Copy(Lbl, 1, 90);
  QiItems[P].Desc := Copy(Desc, 1, 60);
  QiItems[P].Data := Data;
  QiItems[P].Data2 := Data2;
  QiItems[P].Score := Score;
End;

{ mode effectif selon le premier caractere (Ctrl+P : > : @ ?) }
Function QiEff : LongInt;
Var S : String;
Begin
  QiEff := QiMode;
  If QiMode <> QM_FILES Then Exit;
  S := QiField.S;
  If S = '' Then Exit;
  Case S[1] Of
    '>' : QiEff := QM_CMDS;
    ':' : QiEff := QM_LINE;
    '@' : QiEff := QM_SYMS;
  End;
End;

Function QiQuery : String;
Var S : String;
Begin
  S := QiField.S;
  If (QiMode = QM_FILES) And (S <> '') And (S[1] In ['>', ':', '@', '?']) Then S := Copy(S, 2, 255);
  QiQuery := Trim(S);
End;

Procedure QiFilter;
Var K, Sc, L, C, E : LongInt; Q, Nm, F : String;
Begin
  QiN := 0;
  QiSel := 0; QiTop := 0;
  Q := QiQuery;
  E := QiEff;
  If (QiMode = QM_FILES) And (QiField.S <> '') And (QiField.S[1] = '?') Then
  Begin
    QiAdd('...', L2('Atteindre le fichier', 'Go to File'), 1, 0, 9);
    QiAdd('>', L2('Afficher et ex'#130'cuter des commandes', 'Show and Run Commands'), 2, 0, 8);
    QiAdd(':', L2('Atteindre la ligne/colonne', 'Go to Line/Column'), 3, 0, 7);
    QiAdd('@', L2('Atteindre le symbole dans l'''#130'diteur', 'Go to Symbol in Editor'), 4, 0, 6);
    QiTitle := '';
    Exit;
  End;
  Case E Of
    QM_FILES :
      Begin
        QiTitle := '';
        If NRoots = 0 Then
        Begin
          For K := 1 To MAXREC Do
            If RecFiles[K] <> '' Then
            Begin
              Sc := FuzzyScore(Q, RecFiles[K]);
              If Sc >= 0 Then QiAdd(NameOf(RecFiles[K]), DirOf(RecFiles[K]), -K, 0, Sc + 100 - K);
            End;
          Exit;
        End;
        WFilesBuild;
        { "fichier:ligne" }
        F := Q;
        L := Pos(':', Copy(F, 3, 255));
        If L > 0 Then F := Copy(F, 1, L + 1);
        For K := 0 To NWFiles - 1 Do
        Begin
          Nm := RelPath(WFiles[K]);
          If F = '' Then
          Begin
            Sc := 0;
            { recents d'abord }
            For C := 1 To MAXREC Do If SameName(RecFiles[C], WFiles[K]) Then Sc := 1000 - C;
            If FindDoc(WFiles[K]) >= 0 Then Sc := Sc + 500;
          End
          Else Sc := FuzzyScore(F, Nm);
          If Sc >= 0 Then QiAdd(NameOf(WFiles[K]), Replace(RelPath(DirOf(WFiles[K])), '/', '\'), K, 0, Sc);
        End;
      End;
    QM_CMDS :
      Begin
        QiTitle := '';
        For K := 0 To NCmd - 1 Do
        Begin
          Sc := FuzzyScore(Q, CmdLbl[K]);
          If (Sc < 0) And (Q <> '') And (Pos(UpStr(Q), UpStr(CmdLbl[K])) > 0) Then Sc := 1;
          If Sc >= 0 Then QiAdd(CmdLbl[K], CmdKey[K], K, 0, Sc * 10 - K Div 50);
        End;
      End;
    QM_LINE : QiTitle := '';
    QM_SYMS :
      Begin
        QiTitle := '';
        If ActEdit >= 0 Then
        Begin
          ScanSymbols(ActEdit);
          For K := 0 To NSyms - 1 Do
          Begin
            If Q = '' Then Sc := 1000 - K Else Sc := FuzzyScore(Q, Syms[K].Name);
            If Sc >= 0 Then QiAdd(Spaces(Syms[K].Depth * 2) + Syms[K].Name, SymKindName[Syms[K].Kind] + '  ' + L2('ligne ', 'line ') + IStr(Syms[K].Line + 1), K, 0, Sc);
          End;
        End;
      End;
    QM_INPUT : ;
  Else
    For K := 0 To NQiBase - 1 Do
    Begin
      If Q = '' Then Sc := 1000 - K Else Sc := FuzzyScore(Q, QiBase[K].Lbl);
      If Sc >= 0 Then QiAdd(QiBase[K].Lbl, QiBase[K].Desc, QiBase[K].Data, QiBase[K].Data2, Sc);
    End;
  End;
End;

Procedure QiOpen(Mode : LongInt; Title, Hint, Init : String);
Begin
  QiOn := True;
  QiMode := Mode;
  QiTitle := Title;
  QiHint := Hint;
  QiField.S := Init;
  QiField.Cur := Length(Init);
  QiFilter;
  If Title <> '' Then QiTitle := Title;
  FindOn := False;
  Redraw;
End;

Procedure QiClose;
Begin
  QiOn := False;
  NQiBase := 0;
  Redraw;
End;

Procedure QiInput(Id : LongInt; Title, Hint, Init : String);
Begin
  QiInputId := Id;
  QiOpen(QM_INPUT, Title, Hint, Init);
End;

Procedure QiPick(Mode : LongInt; Title, Hint : String);
Begin
  QiOpen(Mode, Title, Hint, '');
End;

{ ==================================================================== }
{ Documents : fermer, enregistrer                                        }
{ ==================================================================== }

Function SaveDocAs(W : LongInt) : Boolean;
Var N, D : String;
Begin
  SaveDocAs := False;
  If Docs[W].FileName <> '' Then D := DirOf(Docs[W].FileName)
  Else If NRoots > 0 Then D := Roots[0] Else D := WorkDir;
  If Docs[W].FileName <> '' Then N := NameOf(Docs[W].FileName) Else N := '';
  N := FileDialog(FD_SAVE, L2('Enregistrer sous', 'Save As'), D, N, '*.*');
  If N = '' Then Exit;
  If Not SaveFile(W, N) Then Exit;
  Docs[W].FileName := N;
  If Not Docs[W].LangLocked Then Docs[W].Lang := LangOfName(N);
  Docs[W].StValid := 0;
  Docs[W].Caption := '';
  AddRecent(N);
  ExplReload;
  WFilesOk := False;
  SaveDocAs := True;
End;

Function SaveDoc(W : LongInt) : Boolean;
Begin
  SaveDoc := False;
  If (W < 0) Or (Docs[W].Kind <> DK_TEXT) Then Exit;
  If Docs[W].ReadOnly And (Docs[W].FileName = '') Then Exit;
  If Docs[W].FileName = '' Then
  Begin
    SaveDoc := SaveDocAs(W);
    Exit;
  End;
  If Docs[W].ReadOnly Then
  Begin
    ShowMsg(L2('Ce document est en lecture seule.', 'This document is read-only.'), PRODUCT, MB_OK Or MB_INFORMATION);
    Exit;
  End;
  If SaveFile(W, Docs[W].FileName) Then
  Begin
    SaveDoc := True;
    StatusMsg := '';
    { un parametre ou une tache modifies : relire }
    If SameName(Docs[W].FileName, UserSetN) Or SameName(Docs[W].FileName, WsSetN) Then ReloadSettings;
    If SameName(Docs[W].FileName, TasksN) Or (Pos('TASKS.J', UpStr(Docs[W].FileName)) > 0) Then LoadTasks;
    If SameName(Docs[W].FileName, LaunchN) Or (Pos('LAUNCH.J', UpStr(Docs[W].FileName)) > 0) Then LoadLaunch;
    If ScmRoot <> '' Then ScmRefresh;
  End;
End;

Procedure SaveAll;
Var K : LongInt;
Begin
  For K := 0 To MAXDOC - 1 Do
    If Docs[K].Used And (Docs[K].Kind = DK_TEXT) And Docs[K].Modified And Not Docs[K].GitTmp Then
      If Docs[K].FileName <> '' Then
      Begin
        If SaveDoc(K) Then ;
      End;
End;

{ demander avant de fermer un document modifie ; Faux : annule }
Function AskSave(W : LongInt) : Boolean;
Var R : LongInt;
Begin
  AskSave := True;
  If (W < 0) Or Not Docs[W].Modified Or (Docs[W].Kind <> DK_TEXT) Then Exit;
  R := AskBox(L2('Voulez-vous enregistrer les modifications apport'#130'es '#133' ', 'Do you want to save the changes you made to ') +
              DocName(W) + ' ?' + #10 + L2('Vos modifications seront perdues si vous ne les enregistrez pas.',
              'Your changes will be lost if you don''t save them.'), PRODUCT, MB_YESNOCANCEL Or MB_WARNING);
  If R = MBID_CANCEL Then AskSave := False
  Else If R = MBID_YES Then AskSave := SaveDoc(W);
End;

{ fermer l'onglet T du groupe G }
Function CloseTab(G, T : LongInt; Ask : Boolean) : Boolean;
Var W, K : LongInt;
Begin
  CloseTab := False;
  If (G < 0) Or (G >= NGroups) Or (T < 0) Or (T >= GrpN[G]) Then Exit;
  W := GrpTabs[G, T];
  If Ask And Docs[W].Modified Then
  Begin
    { encore montre dans l'autre groupe : pas de question }
    K := 1 - G;
    If Not ((NGroups = 2) And (TabOf(K, W) >= 0)) Then
      If Not AskSave(W) Then Exit;
  End;
  SaveLive;
  For K := T To GrpN[G] - 2 Do
  Begin
    GrpTabs[G, K] := GrpTabs[G, K + 1];
    GrpView[G, K] := GrpView[G, K + 1];
    GrpPrev[G, K] := GrpPrev[G, K + 1];
  End;
  Dec(GrpN[G]);
  LiveG := -1;
  If GrpAct[G] >= GrpN[G] Then GrpAct[G] := GrpN[G] - 1
  Else If GrpAct[G] > T Then Dec(GrpAct[G]);
  If Not DocShown(W) Then
  Begin
    If (Docs[W].FileName <> '') And (Docs[W].Kind = DK_TEXT) And Not Docs[W].GitTmp Then
    Begin
      For K := 9 DownTo 1 Do ClosedN[K] := ClosedN[K - 1];
      ClosedN[0] := Docs[W].FileName;
      If NClosed < 10 Then Inc(NClosed);
    End;
    FreeDocNow(W);
  End;
  { groupe vide : le second disparait }
  If (NGroups = 2) And (GrpN[G] = 0) Then
  Begin
    If G = 0 Then
    Begin
      GrpN[0] := GrpN[1]; GrpAct[0] := GrpAct[1]; GrpScroll[0] := GrpScroll[1];
      For K := 0 To GrpN[1] - 1 Do
      Begin
        GrpTabs[0, K] := GrpTabs[1, K];
        GrpView[0, K] := GrpView[1, K];
        GrpPrev[0, K] := GrpPrev[1, K];
      End;
    End;
    GrpN[1] := 0;
    NGroups := 1;
    CurGrp := 0;
  End;
  If CurGrp >= NGroups Then CurGrp := 0;
  LiveG := -1;
  UseView(CurGrp);
  UpdateTitle;
  CloseTab := True;
End;

Function CloseAll(Ask : Boolean) : Boolean;
Var G : LongInt;
Begin
  CloseAll := False;
  For G := NGroups - 1 DownTo 0 Do
    While GrpN[G] > 0 Do
    Begin
      If G >= NGroups Then Break;
      If Not CloseTab(G, GrpN[G] - 1, Ask) Then Exit;
    End;
  CloseAll := True;
End;

{ tous les documents modifies : question avant de quitter }
Function QueryQuit : Boolean;
Var K, N, R : LongInt;
Begin
  QueryQuit := True;
  N := 0;
  For K := 0 To MAXDOC - 1 Do
    If Docs[K].Used And (Docs[K].Kind = DK_TEXT) And Docs[K].Modified And Not Docs[K].GitTmp Then Inc(N);
  If N = 0 Then Exit;
  If N = 1 Then
  Begin
    For K := 0 To MAXDOC - 1 Do
      If Docs[K].Used And (Docs[K].Kind = DK_TEXT) And Docs[K].Modified And Not Docs[K].GitTmp Then
        QueryQuit := AskSave(K);
    Exit;
  End;
  R := AskBox(L2('Voulez-vous enregistrer les modifications apport'#130'es aux ', 'Do you want to save the changes to the following ') +
              IStr(N) + L2(' fichiers ?', ' files?'), PRODUCT, MB_YESNOCANCEL Or MB_WARNING);
  If R = MBID_CANCEL Then QueryQuit := False
  Else If R = MBID_YES Then
    For K := 0 To MAXDOC - 1 Do
      If Docs[K].Used And (Docs[K].Kind = DK_TEXT) And Docs[K].Modified And Not Docs[K].GitTmp Then
        If Not SaveDoc(K) Then
        Begin
          QueryQuit := False;
          Exit;
        End;
End;

{ documents en lecture seule produits par l'editeur (accueil, aide...) }
Function SpecialDoc(Kind : LongInt; Cap : String) : LongInt;
Var K, W : LongInt;
Begin
  For K := 0 To MAXDOC - 1 Do
    If Docs[K].Used And (Docs[K].Kind = Kind) And (Docs[K].Caption = Cap) And (Docs[K].FileName = '') Then
    Begin
      SpecialDoc := K;
      Exit;
    End;
  W := NewDocOf(Kind, 512);
  If W >= 0 Then
  Begin
    Docs[W].Caption := Copy(Cap, 1, 60);
    Docs[W].ReadOnly := True;
  End;
  SpecialDoc := W;
End;

Procedure OpenWelcome;
Var W : LongInt;
Begin
  W := SpecialDoc(DK_WELCOME, L2('Bienvenue', 'Welcome'));
  If W < 0 Then Exit;
  If Docs[W].NLines = 0 Then If DocIns(W, 0, '') Then ;
  Docs[W].Modified := False;
  UndoMarkSaved(W);
  ShowDoc(CurGrp, W, False);
  Redraw;
End;

{ texte en lecture seule dans un onglet }
Function TextDoc(Cap : String) : LongInt;
Var W : LongInt;
Begin
  W := SpecialDoc(DK_TEXT, Cap);
  If W >= 0 Then
  Begin
    UndoOff := True;
    While Docs[W].NLines > 0 Do DocDel(W, Docs[W].NLines - 1);
    UndoOff := False;
    Docs[W].CX := 0; Docs[W].CY := 0; Docs[W].TopL := 0;
  End;
  TextDoc := W;
End;

Procedure TextDocShow(W : LongInt);
Begin
  If W < 0 Then Exit;
  If Docs[W].NLines = 0 Then If DocIns(W, 0, '') Then ;
  Docs[W].Modified := False;
  UndoMarkSaved(W);
  ShowDoc(CurGrp, W, False);
  Redraw;
End;

Procedure TAdd(W : LongInt; S : String);
Begin
  UndoOff := True;
  If DocIns(W, Docs[W].NLines, Copy(S, 1, MAXLEN)) Then ;
  UndoOff := False;
End;

Procedure KeysDoc;
Var W, K : LongInt;
Begin
  W := TextDoc(L2('Raccourcis clavier', 'Keyboard Shortcuts'));
  If W < 0 Then Exit;
  TAdd(W, PRODUCT + ' - ' + L2('R'#130'f'#130'rence des raccourcis clavier', 'Keyboard shortcuts reference'));
  TAdd(W, '');
  For K := 0 To NCmd - 1 Do
    If CmdKey[K] <> '' Then TAdd(W, PadTo(CmdKey[K], 22) + CmdLbl[K]);
  TAdd(W, '');
  TAdd(W, L2('Autres touches', 'Other keys'));
  TAdd(W, PadTo('Ctrl+K Ctrl+...', 22) + L2('accords (deux touches) comme dans VS Code', 'chords (two keys) as in VS Code'));
  TAdd(W, PadTo('Esc', 22) + L2('fermer la recherche, l''entr'#130'e rapide ; retour '#133' l'''#130'diteur', 'close find / quick input; back to the editor'));
  TAdd(W, PadTo('F2', 22) + L2('renommer (explorateur)', 'rename (explorer)'));
  TAdd(W, PadTo('Suppr / Del', 22) + L2('supprimer (explorateur)', 'delete (explorer)'));
  TAdd(W, PadTo('Shift+F10', 22) + L2('menu contextuel', 'context menu'));
  TAdd(W, PadTo('Alt+Enter', 22) + L2('remplacer tout (widget Rechercher)', 'replace all (find widget)'));
  TAdd(W, PadTo('Ctrl+Up / Ctrl+Down', 22) + L2('faire d'#130'filer d''une ligne', 'scroll by one line'));
  TAdd(W, PadTo('Ctrl+Home / Ctrl+End', 22) + L2('d'#130'but / fin du fichier', 'start / end of file'));
  TAdd(W, '');
  TAdd(W, L2('Limite : un seul curseur (pas de multicurseur). Ctrl+D s'#130'lectionne', 'Limit: a single cursor (no multi-cursor). Ctrl+D selects'));
  TAdd(W, L2('le mot puis passe '#133' l''occurrence suivante.', 'the word, then moves to the next occurrence.'));
  TextDocShow(W);
End;

Procedure CliHelpDoc;
Var W, K : LongInt;
Begin
  CliHelpText;
  W := TextDoc('code --help');
  If W < 0 Then Exit;
  For K := 0 To NHelp - 1 Do TAdd(W, HelpL[K]);
  TextDocShow(W);
End;

{ ==================================================================== }
{ Panneau et barre laterale                                              }
{ ==================================================================== }

Procedure ShowSide(V : LongInt);
Begin
  If SideOn And (SideView = V) And (Focus = FA_SIDE) Then
  Begin
    { deuxieme appui : retour a l'editeur }
    Focus := FA_EDITOR;
    Redraw;
    Exit;
  End;
  SideOn := True;
  SideView := V;
  Focus := FA_SIDE;
  ExplFocus := V = VW_EXPLORER;
  If (V = VW_SCM) And Not ScmChecked Then ScmRefresh;
  If V = VW_SEARCH Then SFieldFocus := 0;
  Redraw;
  UpdateMenus;
End;

Procedure ShowPanel(P : LongInt);
Begin
  PanelOn := True;
  PanTab := P;
  Redraw;
  UpdateMenus;
End;

Procedure NewTermIn(D : String);
Var T : LongInt;
Begin
  If D = '' Then
  Begin
    If SetTermCwd <> '' Then D := ExpandVars(SetTermCwd)
    Else If NRoots > 0 Then D := Roots[0] Else D := WorkDir;
  End;
  T := NewTerm(TK_PTY, 'cmd', D);
  If T < 0 Then Exit;
  If Not StartPty(T, D) Then
  Begin
    Terms[T].Kind := TK_SIMPLE;
    Terms[T].Title := 'cmd';
    TermWriteLn(T, L2('Terminal simple (pas de pseudo-terminal libre) : chaque ligne est ex'#130'cut'#130'e par CMD /C.',
                      'Simple terminal (no free pseudo-terminal): each line runs with CMD /C.'));
    TermWrite(T, '[' + AddSlash(D) + '] ');
  End;
  If Not TestMode Then Dummy := WinStartTimer(Hab, Client, 9, 100);
  PanelOn := True;
  PanTab := PN_TERMINAL;
  Focus := FA_PANEL;
  Redraw;
End;

Procedure ToggleTerminal;
Begin
  If PanelOn And (PanTab = PN_TERMINAL) And (Focus = FA_PANEL) Then
  Begin
    PanelOn := False;
    Focus := FA_EDITOR;
    Redraw;
    UpdateMenus;
    Exit;
  End;
  If CurTerm < 0 Then NewTermIn('')
  Else
  Begin
    PanelOn := True;
    PanTab := PN_TERMINAL;
    Focus := FA_PANEL;
    Redraw;
  End;
  UpdateMenus;
End;

{ envoyer une ligne de commande au terminal actif (cree au besoin) }
Procedure TermRun(S : String);
Var T : LongInt;
Begin
  If (CurTerm < 0) Or Not Terms[CurTerm].Used Or (Terms[CurTerm].Kind = TK_TASK) Or Terms[CurTerm].Dead Then NewTermIn('');
  T := CurTerm;
  If T < 0 Then Exit;
  PanelOn := True; PanTab := PN_TERMINAL;
  If Terms[T].Kind = TK_PTY Then PtySend(T, S + #13)
  Else
  Begin
    Terms[T].Line := S;
    TermWriteLn(T, S);
    Terms[T].Line := '';
    If Terms[T].Dir <> '' Then
      JobQueue(CmdExe, '/C ' + S, Terms[T].Dir, JP_SIMPLE, T, '', '', False)
    Else JobQueue(CmdExe, '/C ' + S, WorkDir, JP_SIMPLE, T, '', '', False);
    JobPoll;
  End;
  Redraw;
End;

{ ==================================================================== }
{ Explorateur : operations sur les fichiers                              }
{ ==================================================================== }

{ chemin vise : noeud du menu contextuel ou noeud choisi }
Function ExplTargetNode : LongInt;
Begin
  ExplTargetNode := -1;
  If (CtxNode >= 0) And (CtxNode < NNodes) Then ExplTargetNode := CtxNode
  Else If (ExplSel >= 0) And (ExplSel < NVis) Then ExplTargetNode := Vis[ExplSel];
End;

Function ExplTargetDir : String;
Var N : LongInt;
Begin
  ExplTargetDir := '';
  If NRoots > 0 Then ExplTargetDir := Roots[0];
  N := ExplTargetNode;
  If N < 0 Then Exit;
  If Nodes[N].IsDir Then ExplTargetDir := AddSlash(NodePath(N))
  Else ExplTargetDir := AddSlash(DirOf(NodePath(N)));
End;

{ supprimer un dossier et son contenu }
Function DelTree(D : String) : Boolean;
Var SR : SearchRec; P : String; Ok : Boolean;
Begin
  D := AddSlash(D);
  Ok := True;
  FindFirst(D + '*.*', AnyFile Or Directory, SR);
  While DosError = 0 Do
  Begin
    If (SR.Name <> '.') And (SR.Name <> '..') Then
    Begin
      P := D + SR.Name;
      If (SR.Attr And Directory) <> 0 Then
      Begin
        If Not DelTree(P) Then Ok := False;
      End
      Else If DosDelete(Z(P)) <> 0 Then Ok := False;
    End;
    FindNext(SR);
  End;
  If DosDeleteDir(Z(Copy(D, 1, Length(D) - 1))) <> 0 Then Ok := False;
  DelTree := Ok;
End;

Procedure ExplDelete;
Var N, K, W : LongInt; P : String;
Begin
  N := ExplTargetNode;
  If (N < 0) Or (Nodes[N].Depth = 0) Then Exit;
  P := NodePath(N);
  If SetConfirmDelete Then
  Begin
    If Nodes[N].IsDir Then
      K := AskBox(L2('Voulez-vous vraiment supprimer le dossier ''', 'Are you sure you want to delete folder ''') + Nodes[N].Name +
                  L2(''' et son contenu ?', ''' and its contents?') + #10 + L2('Cette action est irr'#130'versible.', 'This action is irreversible.'),
                  PRODUCT, MB_YESNO Or MB_WARNING)
    Else
      K := AskBox(L2('Voulez-vous vraiment supprimer ''', 'Are you sure you want to delete ''') + Nodes[N].Name + ''' ?' + #10 +
                  L2('Cette action est irr'#130'versible.', 'This action is irreversible.'), PRODUCT, MB_YESNO Or MB_WARNING);
    If K <> MBID_YES Then Exit;
  End;
  If Nodes[N].IsDir Then
  Begin
    If Not DelTree(P) Then ShowMsg(L2('Impossible de tout supprimer dans ', 'Could not delete everything in ') + P, PRODUCT, MB_OK Or MB_ERROR);
  End
  Else
  Begin
    W := FindDoc(P);
    If DosDelete(Z(P)) <> 0 Then ShowMsg(L2('Impossible de supprimer ', 'Cannot delete ') + P, PRODUCT, MB_OK Or MB_ERROR)
    Else If W >= 0 Then
    Begin
      { onglet ouvert : il reste, marque modifie (comme VS Code, "supprime") }
      Docs[W].Modified := True;
    End;
  End;
  CtxNode := -1;
  ExplReload;
  WFilesOk := False;
  ScmRefresh;
  Redraw;
End;

Procedure InputDone(Id : LongInt; S : String);
Var D, N, P : String; W, K : LongInt; F : File;
Begin
  S := Trim(S);
  Case Id Of
    QI_NEWFILE, QI_NEWFOLDER :
      Begin
        If S = '' Then Exit;
        D := QiTarget;
        N := FullPath(AddSlash(D) + Replace(S, '/', '\'));
        If FileExists(N) Or IsDir(N) Then
        Begin
          ShowMsg(L2('Un fichier ou un dossier ', 'A file or folder ') + S + L2(' existe d'#130'j'#133' '#133' cet emplacement.', ' already exists at this location.'),
                  PRODUCT, MB_OK Or MB_WARNING);
          Exit;
        End;
        If Id = QI_NEWFOLDER Then
        Begin
          If DosCreateDir(Z(N), 0) <> 0 Then ShowMsg(L2('Impossible de cr'#130'er ', 'Cannot create ') + N, PRODUCT, MB_OK Or MB_ERROR);
          ExplReload;
          If ExplReveal(N) Then ;
        End
        Else
        Begin
          { dossiers intermediaires (a/b/c.txt) }
          P := DirOf(N);
          If Not IsDir(P) Then
          Begin
            K := 4;
            While K <= Length(P) Do
            Begin
              If (P[K] = '\') And Not IsDir(Copy(P, 1, K - 1)) Then Dummy := DosCreateDir(Z(Copy(P, 1, K - 1)), 0);
              Inc(K);
            End;
            If Not IsDir(Copy(P, 1, Length(P) - 1)) Then Dummy := DosCreateDir(Z(Copy(P, 1, Length(P) - 1)), 0);
          End;
          Assign(F, N);
          {$I-} Rewrite(F, 1); {$I+}
          If IOResult <> 0 Then
          Begin
            ShowMsg(L2('Impossible de cr'#130'er ', 'Cannot create ') + N, PRODUCT, MB_OK Or MB_ERROR);
            Exit;
          End;
          Close(F);
          ExplReload;
          If ExplReveal(N) Then ;
          W := OpenFile(N);
          Focus := FA_EDITOR;
        End;
        WFilesOk := False;
        ScmRefresh;
      End;
    QI_RENAME :
      Begin
        If (S = '') Or (QiTarget = '') Then Exit;
        N := DirOf(QiTarget) + S;
        If SameName(N, QiTarget) And (N = QiTarget) Then Exit;
        If DosMove(Z(QiTarget), Z(N)) <> 0 Then
        Begin
          ShowMsg(L2('Impossible de renommer ', 'Cannot rename ') + QiTarget, PRODUCT, MB_OK Or MB_ERROR);
          Exit;
        End;
        W := FindDoc(QiTarget);
        If W >= 0 Then
        Begin
          Docs[W].FileName := N;
          If Not Docs[W].LangLocked Then Docs[W].Lang := LangOfName(N);
          Docs[W].StValid := 0;
        End;
        ExplReload;
        If ExplReveal(N) Then ;
        WFilesOk := False;
        ScmRefresh;
      End;
    QI_BRANCH : If S <> '' Then GitCmd('checkout -b ' + Quote(Replace(S, ' ', '-')));
    QI_GITNAME :
      If S <> '' Then
      Begin
        IdentName := S;
        QiInput(QI_GITMAIL, L2('Courriel de l''auteur (user.email)', 'Author email (user.email)'), 'nom@exemple.org', '');
        Exit;
      End;
    QI_GITMAIL :
      If S <> '' Then
      Begin
        GitRun('config --global user.name ' + Quote(IdentName), JP_GIT, '');
        GitRun('config --global user.email ' + Quote(S), JP_GIT, '');
        ScmMsg.S := PendCommit; ScmMsg.Cur := Length(PendCommit);
        GitCommit;
      End;
    QI_STASH :
      If S = '' Then GitCmd('stash') Else GitCmd('stash push -m ' + Quote(S));
    QI_CLONEURL :
      Begin
        If S = '' Then Exit;
        CloneUrl := S;
        D := FileDialog(FD_FOLDER, L2('Choisir le dossier du d'#130'p'#147't', 'Choose Repository Location'), WorkDir, '', '');
        If D = '' Then Exit;
        If Not GitFound Then
        Begin
          ShowMsg(L2('GIT.EXE est introuvable.', 'GIT.EXE was not found.'), PRODUCT, MB_OK Or MB_ERROR);
          Exit;
        End;
        P := CloneUrl;
        While (P <> '') And ((P[Length(P)] = '/') Or (P[Length(P)] = '\')) Do Delete(P, Length(P), 1);
        N := P;
        K := Length(N);
        While (K > 0) And (N[K] <> '/') And (N[K] <> '\') And (N[K] <> ':') Do Dec(K);
        N := Copy(N, K + 1, 255);
        If UpStr(Copy(N, Length(N) - 3, 4)) = '.GIT' Then N := Copy(N, 1, Length(N) - 4);
        If N = '' Then N := 'repo';
        JobQueue(GitExe, 'clone ' + Quote(CloneUrl) + ' ' + Quote(N), AddSlash(D), JP_CLONE, TaskTerm('Git'),
                 '> git clone ' + CloneUrl, AddSlash(D) + N, False);
        JobPoll;
        PanelOn := True; PanTab := PN_TERMINAL;
        Redraw;
      End;
    QI_RUNARGS : ;
  End;
  Redraw;
End;

{ ==================================================================== }
{ Executer (Ctrl+F5 / F5)                                               }
{ ==================================================================== }

Procedure RunFile(N, ExtraArgs : String);
Var Prog, Args, Exe, P : String; Interp : Boolean; T : LongInt;
Begin
  { l'extension du langage est desactivee : Executer ne s'en sert pas }
  T := ExtOfLang(LangOfName(N));
  If (T >= 0) And Not ExtActive(T) Then
  Begin
    ShowMsg(L2('L''extension ', 'The extension ') + ExtIds[T] + ' (' + Acc(ExtNames[T]) +
            L2(') est d'#130'sactiv'#130'e : activez-la dans la vue Extensions (Ctrl+Maj+X) pour ex'#130'cuter ', ') is disabled: enable it in the Extensions view (Ctrl+Shift+X) to run ') +
            NameOf(N) + '.', PRODUCT, MB_OK Or MB_INFORMATION);
    Exit;
  End;
  If Not ToolFor(N, Prog, Args, Exe, Interp) Then
  Begin
    { programme deja compile }
    If ExtOf(N) = '.EXE' Then
    Begin
      RunInSession(N, ExtraArgs, DirOf(N), NameOf(N), True);
      Exit;
    End;
    ShowMsg(L2('Aucun outil d''OS2-Zero ne sait ex'#130'cuter les fichiers ', 'No OS2-Zero tool can run ') + ExtOf(N) +
            L2('. Utilisez une t'#131'che (tasks.json).', ' files. Use a task (tasks.json).'), PRODUCT, MB_OK Or MB_INFORMATION);
    Exit;
  End;
  P := ToolPath(Prog);
  If P = '' Then
  Begin
    ShowMsg(Prog + L2(' est introuvable (ni '#133' c'#147't'#130' de CODE.EXE, ni dans C:\, ni dans le PATH).',
            ' was not found (next to CODE.EXE, in C:\ or in the PATH).'), PRODUCT, MB_OK Or MB_ERROR);
    Exit;
  End;
  T := TaskTerm(NameOf(N));
  If Interp Then
  Begin
    If ExtraArgs <> '' Then Args := Args + ' ' + ExtraArgs;
    JobQueue(P, Args, DirOf(N), JP_RUNCMD, T, '> ' + NameOf(P) + ' ' + Args, N, True);
  End
  Else
  Begin
    RunAfterExe := Exe;
    RunAfterArgs := ExtraArgs;
    RunAfterDir := DirOf(N);
    RunAfterOn := True;
    JobQueue(P, Args, DirOf(N), JP_BUILD, T, '> ' + NameOf(P) + ' ' + Args, N, True);
  End;
  PanelOn := True;
  PanTab := PN_TERMINAL;
  StatusMsg := L2('Compilation de ', 'Building ') + NameOf(N) + '...';
  JobPoll;
  Redraw;
End;

Procedure RunActive(Debug : Boolean);
Var W, K : LongInt; Prog, Args, Cwd : String;
Begin
  { F5 avec un launch.json : la premiere configuration }
  If Debug And (NLaunches > 0) Then
  Begin
    K := 0;
    Prog := ExpandVars(Launches[K].Prog);
    Args := ExpandVars(Launches[K].Args);
    Cwd := ExpandVars(Launches[K].Cwd);
    If Launches[K].PreTask <> '' Then
    Begin
      W := TaskIndex(Launches[K].PreTask);
      If W >= 0 Then RunTask(W);
    End;
    If Prog <> '' Then
    Begin
      If (Length(Prog) < 2) Or (Prog[2] <> ':') Then If NRoots > 0 Then Prog := Roots[0] + Prog;
      If ExtOf(Prog) = '.EXE' Then
      Begin
        If Cwd = '' Then Cwd := DirOf(Prog);
        If Launches[K].PreTask <> '' Then
        Begin
          RunAfterExe := Prog; RunAfterArgs := Args; RunAfterDir := Cwd; RunAfterOn := True;
          If Not JobBusy And (NJobs = 0) Then
          Begin
            RunAfterOn := False;
            RunInSession(Prog, Args, Cwd, NameOf(Prog), True);
          End;
        End
        Else RunInSession(Prog, Args, Cwd, NameOf(Prog), True);
      End
      Else RunFile(FullPath(Prog), Args);
      Exit;
    End;
  End;
  W := ActEdit;
  If (W < 0) Or (Docs[W].FileName = '') Then
  Begin
    If (W >= 0) And (Docs[W].FileName = '') Then
    Begin
      If Not SaveDoc(W) Then Exit;
    End
    Else
    Begin
      ShowMsg(L2('Ouvrez un fichier source (Pascal, C#, C++, Python, JavaScript...) pour l''ex'#130'cuter.',
              'Open a source file (Pascal, C#, C++, Python, JavaScript...) to run it.'), PRODUCT, MB_OK Or MB_INFORMATION);
      Exit;
    End;
  End;
  If Docs[W].Modified Then If Not SaveDoc(W) Then Exit;
  RunFile(Docs[W].FileName, '');
End;

{ ==================================================================== }
{ Git : commandes de la palette                                          }
{ ==================================================================== }

Function ScmPathOf(K : LongInt) : String;
Begin
  ScmPathOf := ScmRoot + Replace(Scm[K].Path, '/', '\');
End;

{ ouvrir les modifications d'un fichier (comparaison HEAD / arbre de travail) }
Procedure ScmOpenChanges(K : LongInt; Staged : Boolean);
Var P : String;
Begin
  If (K < 0) Or (K >= NScm) Then Exit;
  P := Scm[K].Path;
  If (Scm[K].X = '?') Or (Scm[K].X = 'A') And Not Staged And (Scm[K].Y = ' ') Then
  Begin
    { fichier nouveau : rien a comparer }
    If OpenFileIn(CurGrp, ScmPathOf(K), True, False) >= 0 Then ;
    Redraw;
    Exit;
  End;
  PendDiffN := P;
  PendDiffStaged := Staged;
  PendDiffStep := 0;
  GitRun('show HEAD:' + Quote(P), JP_GITSHOW, P);
End;

Procedure ScmStageAll(Stage : Boolean);
Begin
  If ScmRoot = '' Then Exit;
  If Stage Then GitCmd('add -A') Else GitCmd('reset -q');
End;

Function ScmIndexOf(N : String) : LongInt;
Var K : LongInt; R : String;
Begin
  ScmIndexOf := -1;
  If ScmRoot = '' Then Exit;
  R := Replace(RelTo(N, ScmRoot), '\', '/');
  For K := 0 To NScm - 1 Do
    If SameName(Scm[K].Path, R) Then
    Begin
      ScmIndexOf := K;
      Exit;
    End;
End;

Procedure NeedRepo;
Begin
  ShowMsg(L2('Aucun d'#130'p'#147't Git ouvert. Ouvrez un dossier qui contient un d'#130'p'#147't, ou initialisez-en un.',
          'There is no Git repository open. Open a folder that contains a repository, or initialize one.'), PRODUCT, MB_OK Or MB_INFORMATION);
End;

{ ==================================================================== }
{ Ouvrir fichiers, dossiers, parametres                                  }
{ ==================================================================== }

Procedure OpenSettingsJson(User : Boolean);
Var N : String; F : Text;
Begin
  If User Then N := UserSetN
  Else
  Begin
    If NRoots = 0 Then Exit;
    N := WsConfFile(Roots[0], 'settings.json', 'SETTINGS.JSN');
    If N = '' Then
    Begin
      If Not IsDir(Roots[0] + '.vscode') Then Dummy := DosCreateDir(Z(Roots[0] + '.vscode'), 0);
      If IsDir(Roots[0] + '.vscode') And DirWritable(Roots[0] + '.vscode\') Then N := Roots[0] + '.vscode\settings.json'
      Else N := Roots[0] + 'SETTINGS.JSN';
    End;
  End;
  If Not FileExists(N) Then
  Begin
    Assign(F, N);
    {$I-} Rewrite(F); {$I+}
    If IOResult = 0 Then
    Begin
      WriteLn(F, '{');
      WriteLn(F, '    // ' + PRODUCT + ' : parametres (meme format que VS Code)');
      WriteLn(F, '    "editor.tabSize": 4');
      WriteLn(F, '}');
      Close(F);
    End;
  End;
  If OpenFile(N) >= 0 Then Focus := FA_EDITOR;
  Redraw;
End;

Procedure OpenFolderAsk;
Var D : String;
Begin
  If NRoots > 0 Then D := Roots[0] Else D := WorkDir;
  D := FileDialog(FD_FOLDER, L2('Ouvrir un dossier', 'Open Folder'), D, '', '');
  If D = '' Then Exit;
  If Not QueryQuit Then Exit;
  If Not CloseAll(False) Then Exit;
  OpenFolder(D);
  SideOn := True; SideView := VW_EXPLORER;
  Redraw;
End;

Procedure CloseFolder;
Begin
  If Not QueryQuit Then Exit;
  If Not CloseAll(False) Then Exit;
  NRoots := 0;
  WsFile := '';
  WorkspaceChanged;
  OpenWelcome;
  Redraw;
End;

{ lancer un programme sans l'attendre (Explorateur OS2-Zero, nouvelle fenetre) }
Procedure StartDetached(Prog, Args, Dir : String);
Var Res : Array[0..1] Of LongInt; R : LongInt;
Begin
  If TestMode Then Exit;
  If Dir <> '' Then GoDir(Dir);
  ArgSet(Prog, Args);
  R := DosExecPgm(LongInt(@FailBuf), 64, 2, LongInt(@ArgBuf), 0, LongInt(@Res), Z(Prog));
  GoDir(WorkDir);
  If R <> 0 Then ShowMsg(L2('Impossible de lancer ', 'Cannot start ') + Prog + ' (' + IStr(R) + ').', PRODUCT, MB_OK Or MB_ERROR);
End;

Function SelfExe : String;
Begin
  SelfExe := ExePath;
End;

{ ==================================================================== }
{ Clavardage (menu Chat) : panneau de droite, ZeroCode en arriere-plan  }
{ ==================================================================== }
{ Le panneau de clavardage se place a droite des editeurs (comme la
  barre laterale secondaire de VS Code) et a trois onglets : "ZeroCode"
  (le fournisseur et le modele regles dans ZeroCode) et deux services
  externes, "OpenAI" et "Anthropic" par defaut, que ZeroCode appelle
  directement sur leur API HTTPS (/FOURNISSEUR:openai, /FOURNISSEUR:
  anthropic) avec la cle d'API reglee dans ZeroCode (ZEROCODE.INI) ou
  dans une variable d'environnement. Chaque onglet a sa conversation, sa
  zone de saisie, son modele et sa session de ZeroCode.

  Chaque demande lance ZEROCODE.EXE en arriere-plan, en ligne de
  commande (DosExecPgm asynchrone, comme les taches) :

    ZEROCODE /FICHIER:VSCZCn.TXT /JSON [/FOURNISSEUR:f] [/MODELE:m]
             [/URL:u] /LECTURE | /OUI [/OUTILS:NON] [/SESSION:id]
             /DIR:dossier

  La demande (et le fichier courant joint, au plus 400 lignes) est
  ecrite en UTF-8 dans VSCZCn.TXT ; la sortie standard de ZeroCode est
  redirigee dans VSCZCn.OUT : une ligne JSON par evenement (protocole de
  ZeroCode : ready, user, text, tool_call, tool_result, info, error,
  usage, done). La minuterie 12 (150 ms) lit la suite de ce fichier et
  le processus est attendu sans bloquer (DosWaitChild sans attente) :
  l'interface ne s'arrete jamais, meme quand le modele local met 20 s
  par jeton. La conversation continue par /SESSION:id (sessions de
  ZeroCode, C:\ZEROCODE\SESSIONS) ; l'historique vient de ZEROCODE
  /LISTE /JSON, une ancienne conversation se relit par ZEROCODE
  /SESSION:id /REJOUER, la liste des modeles par ZEROCODE /MODELES
  /JSON. Arreter tue le processus (DosKillProcess) : ZeroCode a deja
  enregistre la session apres chaque etape.

  Sans fenetre, ZeroCode ne peut pas demander d'autorisation : le mode
  "Demander" passe /LECTURE (outils de lecture seulement), le mode
  "Agent" /OUI (ecrire, modifier, commandes, compilation), le mode
  "Clavardage" /OUTILS:NON (le modele repond sans outils). }

Const
  CR_USER = 0; CR_AGENT = 1; CR_TOOL = 2; CR_RES = 3; CR_ERR = 4; CR_INFO = 5;
  CP_NONE = 0; CP_CHAT = 1; CP_REPLAY = 2; CP_LIST = 3; CP_MODELS = 4;
  { genres des rangees affichees }
  RW_BLANK = 0; RW_TEXT = 1; RW_HEAD = 2; RW_BULLET = 3; RW_CODE = 4; RW_CODETOP = 5;
  RW_CODEEND = 6; RW_USER = 7; RW_CHIP = 8; RW_TOOL = 9; RW_RES = 10; RW_ERR = 11;
  RW_INFO = 12; RW_AGENT = 13;
  RF_TOP = 1; RF_BOT = 2;
  { disposition du panneau (points) }
  CHHDR = 46;                          { onglets (24) et titre de la conversation (22) }
  CHBOT = 104;                         { piece jointe (22), saisie (56), barre du bas (26) }
  CHBUSY = 18;                         { "ZeroCode reflechit..." }
  CHMAXFILE = 400;                     { lignes jointes au plus }
  CHMAXJOIN = 24000;                   { octets joints au plus }

Var
  ChRowOfs : Array[0..CHROWS - 1] Of LongInt;
  ChRowLen, ChRowMsg : Array[0..CHROWS - 1] Of Word;
  ChRowKind, ChRowInd, ChRowFl, ChRowSt, ChRowLang : Array[0..CHROWS - 1] Of Byte;
  ChMsgRow : Array[0..CHMSG] Of LongInt;
  ChNRow, ChLayTab, ChLayCols, ChLayN : LongInt;
  ChRdF, ChTmpF : File;
  ChL : PChArr;                        { ligne d'evenement en cours d'analyse }
  ChLN : LongInt;
  JxOut : String;
  JxSink, JxCnt, JxMax, JxNl : LongInt;
  ChHistN, ChModNb : LongInt;
  ChHistS : Array[0..79] Of String;   { id #9 date #9 titre }
  ChModName : Array[0..99] Of String;
  ChPickTab : LongInt;                 { onglet vise par un choix en cours }
  ChAnim, ChKillT : LongInt;
  ChKeyErr : Boolean;                  { la derniere erreur parle de cle d'API }
  ChTabX1, ChTabX2 : Array[0..CHATN - 1] Of LongInt;
  ChZcProv : String[16];               { reglages de ZeroCode (ZEROCODE.INI) }
  ChZcModel : String[60];
  ChZcKeys : String[80];
  ChInTop : LongInt;

Procedure ChatSyncMenu; Forward;

{ partie N (0 id, 1 date, 2 titre) de la conversation K de l'historique }
Function ChHistPart(K, N : LongInt) : String;
Var S : String; P : LongInt;
Begin
  S := ChHistS[K];
  While N > 0 Do
  Begin
    P := Pos(#9, S);
    If P = 0 Then S := '' Else S := Copy(S, P + 1, 255);
    Dec(N);
  End;
  P := Pos(#9, S);
  If P > 0 Then S := Copy(S, 1, P - 1);
  ChHistPart := S;
End;

Function ChMemOk(T : LongInt) : Boolean;
Begin
  If Chats[T].Mem = 0 Then
    If DosAllocMem(LongInt(@Chats[T].Mem), CHBUF + CHLINE, $13) <> 0 Then Chats[T].Mem := 0;
  ChMemOk := Chats[T].Mem <> 0;
End;

Function ChQ(S : String) : String;
Begin
  If Pos(' ', S) > 0 Then ChQ := '"' + S + '"' Else ChQ := S;
End;

{ nom affiche d'un fournisseur de ZeroCode }
Function ChProvTitle(P : String) : String;
Begin
  P := LowStr(P);
  If P = '' Then ChProvTitle := 'ZeroCode'
  Else If P = 'openai' Then ChProvTitle := 'OpenAI'
  Else If (P = 'anthropic') Or (P = 'claude') Then ChProvTitle := 'Anthropic'
  Else If (P = 'google') Or (P = 'gemini') Then ChProvTitle := 'Google Gemini'
  Else If P = 'compat' Then ChProvTitle := L2('Serveur compatible OpenAI', 'OpenAI-compatible server')
  Else If (P = 'local') Or (P = 'gguf') Then ChProvTitle := L2('Mod^gle local (GGUF)', 'Local model (GGUF)')
  Else ChProvTitle := P;
End;

{ fournisseur et modele par defaut de ZeroCode, cles presentes (sans
  jamais garder ni afficher la valeur d'une cle) }
Procedure ChReadZcIni;
Var F : Text; S, K : String; P : LongInt;
Begin
  ChZcProv := 'anthropic'; ChZcModel := ''; ChZcKeys := ' ';
  Assign(F, 'C:\ZEROCODE\ZEROCODE.INI');
  {$I-} Reset(F); {$I+}
  If IOResult <> 0 Then Exit;
  While Not Eof(F) Do
  Begin
    ReadLn(F, S);
    P := Pos('=', S);
    If P = 0 Then Continue;
    K := LowStr(Trim(Copy(S, 1, P - 1)));
    If K = 'fournisseur' Then ChZcProv := Copy(LowStr(Trim(Copy(S, P + 1, 255))), 1, 16)
    Else If Copy(K, 1, 4) = 'cle.' Then
    Begin
      If (Length(S) > P) And (Length(ChZcKeys) < 70) Then ChZcKeys := ChZcKeys + Copy(K, 5, 12) + ' ';
    End
    Else If K = 'modele.' + ChZcProv Then ChZcModel := Copy(Trim(Copy(S, P + 1, 255)), 1, 60);
    S := '';
  End;
  Close(F);
  If IOResult <> 0 Then ;
End;

{ fournisseur effectif d'un onglet }
Function ChEffProv(T : LongInt) : String;
Var M : String;
Begin
  M := Chats[T].Model;
  If Chats[T].Prov <> '' Then ChEffProv := LowStr(Chats[T].Prov)
  Else If Pos('/', M) > 0 Then ChEffProv := LowStr(Copy(M, 1, Pos('/', M) - 1))
  Else ChEffProv := ChZcProv;
End;

{ une cle d'API est-elle connue pour ce fournisseur ? }
Function ChKeyKnown(P : String) : Boolean;
Var E : String;
Begin
  ChKeyKnown := True;
  If (P = 'compat') Or (P = 'local') Or (P = 'gguf') Or (P = 'ollama') Then Exit;
  If Pos(' ' + P + ' ', ChZcKeys) > 0 Then Exit;
  If P = 'openai' Then E := GetEnv('OPENAI_API_KEY')
  Else If (P = 'anthropic') Or (P = 'claude') Then E := GetEnv('ANTHROPIC_API_KEY')
  Else If (P = 'google') Or (P = 'gemini') Then
  Begin
    E := GetEnv('GEMINI_API_KEY');
    If E = '' Then E := GetEnv('GOOGLE_API_KEY');
  End
  Else E := 'x';
  ChKeyKnown := E <> '';
End;

Function ChKeyVar(P : String) : String;
Begin
  If P = 'openai' Then ChKeyVar := 'OPENAI_API_KEY'
  Else If (P = 'google') Or (P = 'gemini') Then ChKeyVar := 'GEMINI_API_KEY'
  Else ChKeyVar := 'ANTHROPIC_API_KEY';
End;

{ "fournisseur / modele" de la barre du bas }
Function ChModelLabel(T : LongInt) : String;
Var P, M : String;
Begin
  P := ChEffProv(T);
  M := Chats[T].Model;
  If Pos('/', M) > 0 Then M := Copy(M, Pos('/', M) + 1, 60);
  If (M = '') And (Chats[T].Prov = '') Then M := ChZcModel;
  If M = '' Then M := ChProvTitle(P) + L2(' (d^efaut)', ' (default)');
  ChModelLabel := M;
End;

Function ChModeName(M : LongInt) : String;
Begin
  Case M Of
    CHM_AGENT : ChModeName := 'Agent';
    CHM_CHAT : ChModeName := L2('Clavardage', 'Chat');
  Else
    ChModeName := L2('Demander', 'Ask');
  End;
End;

{ titre d'une conversation sans le fichier joint }
Function ChCleanTitle(S : String) : String;
Var P : LongInt;
Begin
  P := Pos('[Fichier joint', S);
  If P > 1 Then S := Trim(Copy(S, 1, P - 1));
  ChCleanTitle := S;
End;

{ ------------------------------------------------ messages d'un onglet }

Procedure ChDropFirst(T, N : LongInt);
Var K, D : LongInt;
Begin
  If N <= 0 Then Exit;
  If N >= Chats[T].NMsg Then
  Begin
    Chats[T].NMsg := 0;
    Chats[T].BufLen := 0;
  End
  Else
  Begin
    D := Chats[T].MStart[N];
    MemMove(Chats[T].Mem + D, Chats[T].Mem, Chats[T].BufLen - D);
    Chats[T].BufLen := Chats[T].BufLen - D;
    For K := N To Chats[T].NMsg - 1 Do
    Begin
      Chats[T].MRole[K - N] := Chats[T].MRole[K];
      Chats[T].MStart[K - N] := Chats[T].MStart[K] - D;
      Chats[T].MLen[K - N] := Chats[T].MLen[K];
    End;
    Chats[T].NMsg := Chats[T].NMsg - N;
  End;
  If T = ChLayTab Then ChLayTab := -1;
End;

{ place pour N octets : les plus anciens messages s'en vont }
Function ChRoom(T, N : LongInt) : Boolean;
Begin
  While (Chats[T].BufLen + N > CHBUF) And (Chats[T].NMsg > 1) Do ChDropFirst(T, 1);
  ChRoom := Chats[T].BufLen + N <= CHBUF;
End;

Procedure ChNewMsg(T, Role : LongInt);
Var K : LongInt;
Begin
  If Not ChMemOk(T) Then Exit;
  If Chats[T].NMsg >= CHMSG Then ChDropFirst(T, 1);
  K := Chats[T].NMsg;
  Chats[T].MRole[K] := Role;
  Chats[T].MStart[K] := Chats[T].BufLen;
  Chats[T].MLen[K] := 0;
  Chats[T].NMsg := K + 1;
  Chats[T].AgentOpen := Role = CR_AGENT;
End;

{ un caractere de plus au dernier message }
Procedure ChPutCh(T : LongInt; C : Char);
Var K : LongInt;
Begin
  If (Chats[T].NMsg = 0) Or (Chats[T].Mem = 0) Then Exit;
  If Not ChRoom(T, 1) Then Exit;
  K := Chats[T].NMsg - 1;
  WrB(Chats[T].Mem + Chats[T].BufLen, Ord(C));
  Inc(Chats[T].BufLen);
  Inc(Chats[T].MLen[K]);
End;

Procedure ChPutStr(T : LongInt; Const S : String);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do ChPutCh(T, S[K]);
End;

Procedure ChAddMsg(T, Role : LongInt; Const S : String);
Begin
  ChNewMsg(T, Role);
  ChPutStr(T, S);
  If Role <> CR_AGENT Then Chats[T].AgentOpen := False;
End;

Procedure ChClear(T : LongInt);
Begin
  Chats[T].NMsg := 0;
  Chats[T].BufLen := 0;
  Chats[T].AgentOpen := False;
  Chats[T].Top := -1;
  Chats[T].TokIn := 0; Chats[T].TokOut := 0;
  If T = ChLayTab Then ChLayTab := -1;
End;

{ message de l'utilisateur relu : le fichier joint ("[Fichier joint :
  chemin]" et son contenu) devient une pastille (#1 nom) }
Procedure ChFixUser(T : LongInt);
Const MK = #10#10'[Fichier joint : ';
Var K, S, E, J, P, A : LongInt; Ok : Boolean; Nm : String;
Begin
  K := Chats[T].NMsg - 1;
  If (K < 0) Or (K <> Chats[T].NMsg - 1) Then Exit;
  A := Chats[T].Mem;
  S := Chats[T].MStart[K]; E := S + Chats[T].MLen[K];
  P := -1;
  J := S;
  While (P < 0) And (J + Length(MK) <= E) Do
  Begin
    Ok := True;
    For K := 1 To Length(MK) Do
      If Chr(RdB(A + J + K - 1)) <> MK[K] Then Ok := False;
    If Ok Then P := J;
    Inc(J);
  End;
  If P < 0 Then Exit;
  Nm := '';
  J := P + Length(MK);
  While (J < E) And (RdB(A + J) <> Ord(']')) And (Length(Nm) < 120) Do
  Begin
    Nm := Nm + Chr(RdB(A + J));
    Inc(J);
  End;
  K := Chats[T].NMsg - 1;
  Chats[T].MLen[K] := P - S;
  Chats[T].BufLen := P;
  ChPutCh(T, #1);
  ChPutStr(T, NameOf(Nm));
End;

{ ------------------------------- lecture des evenements JSON de ZeroCode }

Function JxWs(P : LongInt) : LongInt;
Begin
  While (P < ChLN) And ((ChL^[P] = ' ') Or (ChL^[P] = #9) Or (ChL^[P] = #13) Or (ChL^[P] = #10)) Do Inc(P);
  JxWs := P;
End;

{ position qui suit la valeur commencant en P }
Function JxSkip(P : LongInt) : LongInt;
Var D : LongInt; InS : Boolean; C : Char;
Begin
  P := JxWs(P);
  JxSkip := P;
  If P >= ChLN Then Exit;
  C := ChL^[P];
  If C = '"' Then
  Begin
    Inc(P);
    While (P < ChLN) And (ChL^[P] <> '"') Do
    Begin
      If ChL^[P] = '\' Then Inc(P);
      Inc(P);
    End;
    JxSkip := P + 1;
    Exit;
  End;
  If (C = '{') Or (C = '[') Then
  Begin
    D := 0; InS := False;
    While P < ChLN Do
    Begin
      C := ChL^[P];
      If InS Then
      Begin
        If C = '\' Then Inc(P)
        Else If C = '"' Then InS := False;
      End
      Else If C = '"' Then InS := True
      Else If (C = '{') Or (C = '[') Then Inc(D)
      Else If (C = '}') Or (C = ']') Then
      Begin
        Dec(D);
        If D = 0 Then
        Begin
          JxSkip := P + 1;
          Exit;
        End;
      End;
      Inc(P);
    End;
    JxSkip := P;
    Exit;
  End;
  While (P < ChLN) And (ChL^[P] <> ',') And (ChL^[P] <> '}') And (ChL^[P] <> ']') And (ChL^[P] > ' ') Do Inc(P);
  JxSkip := P;
End;

{ valeur de la cle Key dans l'objet qui commence en P ; -1 : absente }
Function JxKey(P : LongInt; Const Key : String) : LongInt;
Var Q, K, N : LongInt; Ok : Boolean;
Begin
  JxKey := -1;
  If P < 0 Then Exit;
  P := JxWs(P);
  If (P >= ChLN) Or (ChL^[P] <> '{') Then Exit;
  Inc(P);
  N := Length(Key);
  Repeat
    P := JxWs(P);
    If (P >= ChLN) Or (ChL^[P] <> '"') Then Exit;
    Ok := P + N + 1 < ChLN;
    If Ok Then
    Begin
      For K := 1 To N Do
        If ChL^[P + K] <> Key[K] Then Ok := False;
      If ChL^[P + N + 1] <> '"' Then Ok := False;
    End;
    Q := JxWs(JxSkip(P));
    If (Q >= ChLN) Or (ChL^[Q] <> ':') Then Exit;
    Q := JxWs(Q + 1);
    If Ok Then
    Begin
      JxKey := Q;
      Exit;
    End;
    P := JxWs(JxSkip(Q));
    If (P < ChLN) And (ChL^[P] = ',') Then Inc(P) Else Exit;
  Until False;
End;

{ un caractere decode : vers JxOut (JxSink < 0) ou vers l'onglet JxSink }
Procedure JxEmit(C : Char);
Begin
  If C = #10 Then Inc(JxNl);
  If JxSink < 0 Then
  Begin
    If Length(JxOut) < 255 Then JxOut := JxOut + C;
  End
  Else If (JxCnt < JxMax) And (JxNl < 7) Then
  Begin
    ChPutCh(JxSink, C);
    Inc(JxCnt);
  End;
End;

Function JxHex(P : LongInt) : LongInt;
Var K, V, D : LongInt; C : Char;
Begin
  V := 0;
  For K := 0 To 3 Do
  Begin
    If P + K < ChLN Then C := UpCase(ChL^[P + K]) Else C := '0';
    If (C >= '0') And (C <= '9') Then D := Ord(C) - 48
    Else If (C >= 'A') And (C <= 'F') Then D := Ord(C) - 55
    Else D := 0;
    V := V * 16 + D;
  End;
  JxHex := V;
End;

{ chaine JSON (UTF-8, echappements) en P -> page 850 }
Procedure JxDecode(P : LongInt);
Var C, U, Need : LongInt; Ch : Char;
Begin
  If P < 0 Then Exit;
  P := JxWs(P);
  If (P >= ChLN) Or (ChL^[P] <> '"') Then Exit;
  Inc(P);
  While P < ChLN Do
  Begin
    Ch := ChL^[P];
    If Ch = '"' Then Break;
    If Ch = '\' Then
    Begin
      Inc(P);
      If P >= ChLN Then Break;
      Case ChL^[P] Of
        'n' : JxEmit(#10);
        't' : Begin JxEmit(' '); JxEmit(' '); End;
        'r', 'b', 'f' : ;
        'u' :
          Begin
            U := JxHex(P + 1);
            P := P + 4;
            If U = 10 Then JxEmit(#10)
            Else If U = 9 Then JxEmit(' ')
            Else If U >= 32 Then JxEmit(UniTo850(U));
          End;
      Else
        JxEmit(ChL^[P]);
      End;
      Inc(P);
      Continue;
    End;
    C := Ord(Ch);
    If C < $80 Then
    Begin
      JxEmit(Ch);
      Inc(P);
      Continue;
    End;
    If (C And $E0) = $C0 Then Begin U := C And $1F; Need := 1; End
    Else If (C And $F0) = $E0 Then Begin U := C And $0F; Need := 2; End
    Else If (C And $F8) = $F0 Then Begin U := C And $07; Need := 3; End
    Else
    Begin
      JxEmit('?');
      Inc(P);
      Continue;
    End;
    Inc(P);
    While (Need > 0) And (P < ChLN) And ((Ord(ChL^[P]) And $C0) = $80) Do
    Begin
      U := (U Shl 6) Or (Ord(ChL^[P]) And $3F);
      Inc(P);
      Dec(Need);
    End;
    If Need > 0 Then JxEmit('?') Else JxEmit(UniTo850(U));
  End;
End;

Function JxStr(P : LongInt) : String;
Begin
  JxOut := ''; JxSink := -1;
  JxDecode(P);
  JxStr := JxOut;
End;

Function JxGet(P : LongInt; Const Key : String) : String;
Begin
  JxGet := JxStr(JxKey(P, Key));
End;

{ chaine de la cle Key ajoutee au dernier message de l'onglet T }
Procedure JxAppend(T, P : LongInt; Const Key : String; Max : LongInt; LimitLines : Boolean);
Begin
  JxSink := T; JxCnt := 0; JxMax := Max; JxNl := 0;
  If Not LimitLines Then JxNl := -1000000000;
  JxDecode(JxKey(P, Key));
  JxSink := -1;
End;

Function JxNum(P : LongInt) : LongInt;
Var S : String;
Begin
  S := '';
  If P >= 0 Then
    While (P < ChLN) And (((ChL^[P] >= '0') And (ChL^[P] <= '9')) Or (ChL^[P] = '-')) And (Length(S) < 12) Do
    Begin
      S := S + ChL^[P];
      Inc(P);
    End;
  JxNum := StrToInt(S, 0);
End;

{ un evenement (ligne de la sortie de ZeroCode) pour l'onglet T }
Procedure ChEvent(T : LongInt);
Var P, Q, K, N : LongInt; Ty, S, A : String;
Begin
  P := JxWs(0);
  If (P >= ChLN) Or (ChL^[P] <> '{') Then
  Begin
    { ligne hors JSON : message de ZeroCode (option inconnue...) }
    S := '';
    For K := 0 To MinI(ChLN, 200) - 1 Do
      If ChL^[K] >= ' ' Then S := S + ChL^[K];
    S := Trim(S);
    If (S <> '') And (Length(Chats[T].Raw) < 200) Then
    Begin
      If Chats[T].Raw <> '' Then S := ' ' + S;
      Chats[T].Raw := Copy(Chats[T].Raw + S, 1, 240);
    End;
    Exit;
  End;
  Chats[T].GotAny := True;
  Ty := JxGet(P, 'type');
  If Ty = 'ready' Then
  Begin
    S := JxGet(P, 'provider');
    A := JxGet(P, 'model');
    If A = '' Then A := 'auto';
    Chats[T].Shown := Copy(S + ' / ' + A, 1, 60);
  End
  Else If Ty = 'user' Then
  Begin
    If Chats[T].Purpose = CP_REPLAY Then
    Begin
      ChNewMsg(T, CR_USER);
      JxAppend(T, P, 'text', CHBUF, False);
      ChFixUser(T);
      Chats[T].AgentOpen := False;
    End;
  End
  Else If Ty = 'text' Then
  Begin
    If Not Chats[T].AgentOpen Then ChNewMsg(T, CR_AGENT);
    JxAppend(T, P, 'delta', CHBUF, False);
    Inc(Chats[T].Deltas);
  End
  Else If Ty = 'tool_call' Then
  Begin
    Q := JxKey(P, 'input');
    S := '';
    If Q >= 0 Then
    Begin
      S := JxGet(Q, 'path');
      If S = '' Then S := JxGet(Q, 'command');
      If S = '' Then S := JxGet(Q, 'pattern');
      If S = '' Then S := JxGet(Q, 'file');
    End;
    ChAddMsg(T, CR_TOOL, JxGet(P, 'name') + '  ' + S);
  End
  Else If Ty = 'tool_result' Then
  Begin
    Q := JxKey(P, 'error');
    If (Q >= 0) And (ChL^[Q] = 't') Then K := CR_ERR Else K := CR_RES;
    ChNewMsg(T, K);
    JxAppend(T, P, 'output', 400, True);
    Chats[T].AgentOpen := False;
  End
  Else If Ty = 'info' Then ChAddMsg(T, CR_INFO, JxGet(P, 'message'))
  Else If Ty = 'error' Then
  Begin
    S := JxGet(P, 'message');
    If Pos('API', S) > 0 Then ChKeyErr := True;
    ChAddMsg(T, CR_ERR, L2('Erreur : ', 'Error: ') + S);
    Chats[T].GotErr := True;
  End
  Else If Ty = 'usage' Then
  Begin
    Chats[T].TokIn := JxNum(JxKey(P, 'input_tokens'));
    Chats[T].TokOut := JxNum(JxKey(P, 'output_tokens'));
  End
  Else If (Ty = 'done') Or (Ty = 'session') Then
  Begin
    If Ty = 'done' Then S := JxGet(P, 'session') Else S := JxGet(P, 'id');
    If S <> '' Then Chats[T].SesId := Copy(S, 1, 12);
    S := ChCleanTitle(JxGet(P, 'title'));
    If S <> '' Then Chats[T].Title := Copy(S, 1, 60);
    If Ty = 'done' Then Chats[T].GotDone := True;
    Chats[T].AgentOpen := False;
  End
  Else If (Ty = 'sessions') Or (Ty = 'models') Then
  Begin
    N := 0;
    Q := JxKey(P, 'items');
    If (Q >= 0) And (ChL^[Q] = '[') Then
    Begin
      Q := Q + 1;
      Repeat
        Q := JxWs(Q);
        If (Q >= ChLN) Or (ChL^[Q] = ']') Then Break;
        If (Ty = 'sessions') And (N < 80) Then
        Begin
          ChHistS[N] := Copy(JxGet(Q, 'id'), 1, 12) + #9 + Copy(JxGet(Q, 'updated'), 1, 16) + #9 + Copy(ChCleanTitle(JxGet(Q, 'title')), 1, 60);
          Inc(N);
        End
        Else If (Ty = 'models') And (N < 100) Then
        Begin
          ChModName[N] := Copy(JxStr(Q), 1, 60);
          Inc(N);
        End;
        Q := JxWs(JxSkip(Q));
        If (Q < ChLN) And (ChL^[Q] = ',') Then Inc(Q) Else Break;
      Until False;
    End;
    If Ty = 'sessions' Then ChHistN := N Else ChModNb := N;
    Chats[T].GotDone := True;
  End;
End;

{ ------------------------------------------- processus de ZeroCode }

Procedure RedrawChat;
Begin
  If ChatOn Then InvRect(ChatX1 - SPLW, 0, CW, StatY);
End;

{ lire la suite de VSCZCn.OUT ; une ligne complete = un evenement }
Procedure ChReadMore(T : LongInt);
Var Got, K, C, Base : LongInt;
Begin
  If Not ChMemOk(T) Then Exit;
  Assign(ChRdF, Chats[T].OutN);
  {$I-} Reset(ChRdF, 1); {$I+}
  If IOResult <> 0 Then Exit;
  {$I-} Seek(ChRdF, Chats[T].RdPos); {$I+}
  If IOResult = 0 Then
  Begin
    Base := Chats[T].Mem + CHBUF;
    Repeat
      Got := 0;
      {$I-} BlockRead(ChRdF, RdBuf, SizeOf(RdBuf), Got); {$I+}
      If IOResult <> 0 Then Got := 0;
      For K := 0 To Got - 1 Do
      Begin
        C := RdBuf[K];
        If C = 10 Then
        Begin
          ChL := Pointer(Base);
          ChLN := Chats[T].LineN;
          ChEvent(T);
          Chats[T].LineN := 0;
        End
        Else If Chats[T].LineN < CHLINE Then
        Begin
          WrB(Base + Chats[T].LineN, C);
          Inc(Chats[T].LineN);
        End;
      End;
      Chats[T].RdPos := Chats[T].RdPos + Got;
    Until Got < SizeOf(RdBuf);
  End;
  Close(ChRdF);
  If IOResult <> 0 Then ;
End;

{ lancer ZEROCODE.EXE Args en arriere-plan pour l'onglet T }
Function ChRun(T, Purpose : LongInt; Args : String) : Boolean;
Var Exe : String; R, H : LongInt; Res : Array[0..1] Of LongInt; PL : PLong;
Begin
  ChRun := False;
  If Chats[T].Busy Or TestMode Then Exit;
  If Not ChMemOk(T) Then Exit;
  Exe := ToolPath('ZEROCODE.EXE');
  If Exe = '' Then
  Begin
    ChAddMsg(T, CR_ERR, L2('ZeroCode (ZEROCODE.EXE) est introuvable : installez le composant Developer Kit d''OS2-Zero.',
                           'ZeroCode (ZEROCODE.EXE) was not found: install the OS2-Zero Developer Kit.'));
    RedrawChat;
    Exit;
  End;
  Chats[T].OutN := TmpDir + 'VSCZC' + IStr(T) + '.OUT';
  Assign(ChTmpF, Chats[T].OutN);
  {$I-} Rewrite(ChTmpF, 1); {$I+}
  If IOResult <> 0 Then
  Begin
    ChAddMsg(T, CR_ERR, L2('Impossible de cr^eer ', 'Cannot create ') + Chats[T].OutN);
    RedrawChat;
    Exit;
  End;
  PL := @ChTmpF;
  H := PL^;
  Dummy := SetStdHandle(-11, H);
  Dummy := SetStdHandle(-12, H);
  Res[0] := 0; Res[1] := 0;
  ArgSet(Exe, Args);
  R := DosExecPgm(LongInt(@FailBuf), 64, 2, LongInt(@ArgBuf), 0, LongInt(@Res), Z(Exe));
  Dummy := SetStdHandle(-11, 0);
  Dummy := SetStdHandle(-12, 0);
  If R <> 0 Then
  Begin
    Close(ChTmpF);
    If IOResult <> 0 Then ;
    ChAddMsg(T, CR_ERR, L2('Impossible de lancer ZeroCode (erreur ', 'Cannot start ZeroCode (error ') + IStr(R) + ').');
    RedrawChat;
    Exit;
  End;
  Chats[T].OutH := H;
  Chats[T].Pid := Res[0];
  Chats[T].Busy := True;
  Chats[T].Purpose := Purpose;
  Chats[T].Killed := False;
  Chats[T].GotDone := False; Chats[T].GotErr := False; Chats[T].GotAny := False;
  Chats[T].Raw := '';
  Chats[T].RdPos := 0; Chats[T].LineN := 0;
  Chats[T].T0 := KTicks;
  Chats[T].Deltas := 0;
  ChKeyErr := False;
  If Not ChatTimerOn Then
  Begin
    Dummy := WinStartTimer(Hab, Client, 12, 150);
    ChatTimerOn := True;
  End;
  ChRun := True;
  RedrawStatus;
End;

Procedure ChatStop(T : LongInt);
Begin
  If Not Chats[T].Busy Or Chats[T].Killed Then Exit;
  Chats[T].Killed := True;
  ChKillT := KTicks;
  Dummy := DosKillProcess(1, Chats[T].Pid);
  RedrawChat;
End;

Procedure ChatKillAll;
Var T : LongInt;
Begin
  For T := 0 To CHATN - 1 Do
    If Chats[T].Busy Then
    Begin
      Dummy := DosKillProcess(1, Chats[T].Pid);
      Dummy := ChCloseH(Chats[T].OutH);
      Chats[T].Busy := False;
    End;
End;

Procedure ChPickHistory; Forward;
Procedure ChPickModels; Forward;

{ fin du processus de l'onglet T }
Procedure ChFinish(T : LongInt);
Var S : String; P : String;
Begin
  Chats[T].AgentOpen := False;
  Case Chats[T].Purpose Of
    CP_CHAT, CP_REPLAY :
      Begin
        If Chats[T].Killed Then ChAddMsg(T, CR_INFO, L2('R^eponse interrompue.', 'Response stopped.'))
        Else If Not Chats[T].GotDone And Not Chats[T].GotErr And
                ((Chats[T].Purpose = CP_CHAT) Or Not Chats[T].GotAny) Then
        Begin
          S := L2('ZeroCode s''est arr^xt^e sans r^epondre (code ', 'ZeroCode stopped without answering (code ') +
               IStr(Chats[T].ExitCode) + ')';
          If Chats[T].Raw <> '' Then S := S + ' : ' + Chats[T].Raw;
          ChAddMsg(T, CR_ERR, S);
        End;
        If Chats[T].GotErr And ChKeyErr Then
        Begin
          P := ChEffProv(T);
          ChAddMsg(T, CR_INFO, L2('Cl^e d''API : Chat -> Param^gtres du clavardage -> Cl^es d''API (ZeroCode), ou la variable ',
                                  'API key: Chat -> Chat Settings -> API Keys (ZeroCode), or the variable ') + ChKeyVar(P) + '.');
        End;
        Chats[T].Loaded := True;
      End;
    CP_LIST :
      If Chats[T].Killed Then
      Else If Chats[T].GotDone Then ChPickHistory
      Else StatusMsg := L2('Historique indisponible ', 'History unavailable ') + Chats[T].Raw;
    CP_MODELS :
      If Not Chats[T].Killed Then ChPickModels;
  End;
  Chats[T].Purpose := CP_NONE;
  If T = ChLayTab Then ChLayTab := -1;
  RedrawChat;
  RedrawStatus;
  UpdateMenus;
End;

Procedure ChPoll(T : LongInt);
Var Res : Array[0..1] Of LongInt; Pid, R : LongInt;
Begin
  If Not Chats[T].Busy Then Exit;
  ChReadMore(T);
  Res[0] := 0; Res[1] := 0; Pid := 0;
  R := DosWaitChild(0, 1, LongInt(@Res), LongInt(@Pid), Chats[T].Pid);
  If (R = 129) And Not (Chats[T].Killed And (KTicks - ChKillT > 3000)) Then Exit;
  If R <> 0 Then Res[1] := -1;
  Chats[T].ExitCode := Res[1];
  Dummy := ChCloseH(Chats[T].OutH);
  ChReadMore(T);
  If Chats[T].LineN > 0 Then
  Begin
    ChL := Pointer(Chats[T].Mem + CHBUF);
    ChLN := Chats[T].LineN;
    ChEvent(T);
    Chats[T].LineN := 0;
  End;
  Chats[T].Busy := False;
  ChFinish(T);
End;

Function ChAnyBusy : Boolean;
Var T : LongInt;
Begin
  ChAnyBusy := False;
  For T := 0 To CHATN - 1 Do If Chats[T].Busy Then ChAnyBusy := True;
End;

{ minuterie 12 : lire les sorties, animer "reflechit..." }
Procedure ChatTimer;
Var T, N0, L0 : LongInt; Any, Chg : Boolean;
Begin
  Any := False; Chg := False;
  For T := 0 To CHATN - 1 Do
    If Chats[T].Busy Then
    Begin
      N0 := Chats[T].NMsg; L0 := Chats[T].BufLen;
      ChPoll(T);
      If (T = ChatTab) And ((N0 <> Chats[T].NMsg) Or (L0 <> Chats[T].BufLen) Or Not Chats[T].Busy) Then Chg := True;
      If Chats[T].Busy Then Any := True;
    End;
  Inc(ChAnim);
  If ChatOn And (InModal = 0) And (Chg Or (ChAnim Mod 3 = 0)) Then RedrawChat;
  If ChAnim Mod 7 = 0 Then RedrawStatus;
  If Not Any Then
  Begin
    Dummy := WinStopTimer(Hab, Client, 12);
    ChatTimerOn := False;
    RedrawStatus;
  End;
End;

{ ------------------------------------------- mise en rangees (affichage) }

Function ChCols : LongInt;
Begin
  ChCols := MaxI(12, (CW - ChatX1 - SBW - 16) Div CHW);
End;

Procedure ChRowAdd(Ofs, Len, Msg, Kind, Ind : LongInt);
Begin
  If ChNRow >= CHROWS Then Exit;
  ChRowOfs[ChNRow] := Ofs;
  ChRowLen[ChNRow] := MinI(Len, 255);
  ChRowMsg[ChNRow] := Msg;
  ChRowKind[ChNRow] := Kind;
  ChRowInd[ChNRow] := Ind;
  ChRowFl[ChNRow] := 0;
  ChRowSt[ChNRow] := 0;
  ChRowLang[ChNRow] := 0;
  Inc(ChNRow);
End;

{ une ligne [S, E) en rangees de W colonnes, coupees aux blancs (Hard :
  n'importe ou) ; rangees suivantes : genre Kind2, retrait Ind2 }
Procedure ChWrapLine(A, S, E, M, Kind, Ind, W : LongInt; Hard : Boolean; Kind2, Ind2 : LongInt);
Var N, K : LongInt;
Begin
  If W < 4 Then W := 4;
  If S >= E Then
  Begin
    ChRowAdd(S, 0, M, Kind, Ind);
    Exit;
  End;
  While S < E Do
  Begin
    N := E - S;
    If N > W Then
    Begin
      N := W;
      If Not Hard Then
      Begin
        K := N;
        While (K > 0) And (RdB(A + S + K) <> 32) Do Dec(K);
        If K > W Div 3 Then N := K;
      End;
    End;
    ChRowAdd(S, N, M, Kind, Ind);
    S := S + N;
    If Not Hard Then
      While (S < E) And (RdB(A + S) = 32) Do Inc(S);
    W := W + Ind - Ind2;
    Kind := Kind2; Ind := Ind2;
  End;
End;

{ texte de plusieurs lignes (#10) }
Procedure ChWrapText(A, S, E, M, Kind, Ind, W : LongInt);
Var Q : LongInt;
Begin
  Repeat
    Q := S;
    While (Q < E) And (RdB(A + Q) <> 10) Do Inc(Q);
    ChWrapLine(A, S, Q, M, Kind, Ind, W, False, Kind, Ind);
    S := Q + 1;
  Until Q >= E;
End;

Function ChSeg(A, S, E : LongInt) : String;
Var R : String; C : LongInt;
Begin
  R := '';
  While (S < E) And (Length(R) < 250) Do
  Begin
    C := RdB(A + S);
    If C < 32 Then C := 32;
    R := R + Chr(C);
    Inc(S);
  End;
  ChSeg := R;
End;

{ reponse de l'agent : Markdown simple (titres, listes, blocs de code) }
Procedure ChLayAgent(T, M, Cols : LongInt);
Var A, S, E, P, Q, K, L, Ind, Lang, St, W, N0 : LongInt; InCode : Boolean; Lb : String;
Begin
  A := Chats[T].Mem;
  S := Chats[T].MStart[M]; E := S + Chats[T].MLen[M];
  If ChNRow > 0 Then ChRowAdd(S, 0, M, RW_BLANK, 0);
  ChRowAdd(S, 0, M, RW_AGENT, 0);
  InCode := False; Lang := LG_TEXT; St := ST_NORMAL;
  P := S;
  While P <= E Do
  Begin
    Q := P;
    While (Q < E) And (RdB(A + Q) <> 10) Do Inc(Q);
    L := Q - P;
    K := P;
    While (K < Q) And (RdB(A + K) = 32) Do Inc(K);
    If (Q - K >= 3) And (RdB(A + K) = 96) And (RdB(A + K + 1) = 96) And (RdB(A + K + 2) = 96) Then
    Begin
      If InCode Then
      Begin
        ChRowAdd(P, 0, M, RW_CODEEND, 0);
        InCode := False;
      End
      Else
      Begin
        InCode := True;
        Lb := LowStr(Trim(ChSeg(A, K + 3, Q)));
        Lang := LangOfId(Lb);
        If (Lang < 0) And (Lb <> '') Then Lang := LangOfName('X.' + Lb);
        If Lang < 0 Then Lang := LG_TEXT;
        St := ST_NORMAL;
        ChRowAdd(K + 3, Q - K - 3, M, RW_CODETOP, 0);
        If ChNRow > 0 Then ChRowLang[ChNRow - 1] := Lang;
      End;
    End
    Else If InCode Then
    Begin
      W := MaxI(8, Cols - 2);
      K := P;
      Repeat
        N0 := MinI(W, Q - K);
        ChRowAdd(K, N0, M, RW_CODE, 1);
        If ChNRow > 0 Then
        Begin
          ChRowLang[ChNRow - 1] := Lang;
          ChRowSt[ChNRow - 1] := St And 255;
          St := LexLine(ChSeg(A, K, K + N0), St, Lang, False);
        End;
        K := K + N0;
      Until K >= Q;
    End
    Else If K >= Q Then
    Begin
      { ligne vide : une seule rangee blanche }
      If (ChNRow > 0) And (ChRowKind[ChNRow - 1] <> RW_BLANK) And (ChRowKind[ChNRow - 1] <> RW_AGENT) Then
        ChRowAdd(P, 0, M, RW_BLANK, 0);
    End
    Else
    Begin
      Ind := MinI(8, ((K - P) Div 2) * 2);
      If RdB(A + K) = Ord('#') Then
      Begin
        While (K < Q) And ((RdB(A + K) = Ord('#')) Or (RdB(A + K) = 32)) Do Inc(K);
        ChWrapLine(A, K, Q, M, RW_HEAD, Ind, Cols - Ind, False, RW_HEAD, Ind);
      End
      Else If (K + 1 < Q) And ((RdB(A + K) = Ord('-')) Or (RdB(A + K) = Ord('*')) Or (RdB(A + K) = Ord('+'))) And
              (RdB(A + K + 1) = 32) Then
        ChWrapLine(A, K + 2, Q, M, RW_BULLET, Ind + 2, Cols - Ind - 2, False, RW_TEXT, Ind + 2)
      Else
      Begin
        { liste numerotee "12. " : retrait suspendu }
        L := K;
        While (L < Q) And (RdB(A + L) >= 48) And (RdB(A + L) <= 57) Do Inc(L);
        If (L > K) And (L - K <= 3) And (L + 1 < Q) And (RdB(A + L) = Ord('.')) And (RdB(A + L + 1) = 32) Then
          ChWrapLine(A, K, Q, M, RW_TEXT, Ind, Cols - Ind, False, RW_TEXT, Ind + L - K + 2)
        Else ChWrapLine(A, K, Q, M, RW_TEXT, Ind, Cols - Ind, False, RW_TEXT, Ind);
      End;
    End;
    P := Q + 1;
    If Q >= E Then Break;
  End;
End;

Procedure ChLayMsg(T, M, Cols : LongInt);
Var A, S, E, Q, K, N : LongInt;
Begin
  ChMsgRow[M] := ChNRow;
  A := Chats[T].Mem;
  S := Chats[T].MStart[M]; E := S + Chats[T].MLen[M];
  If (Chats[T].MRole[M] <> CR_USER) And (Chats[T].MRole[M] <> CR_AGENT) And (ChNRow > 0) Then
    If (ChRowKind[ChNRow - 1] = RW_USER) Or (ChRowKind[ChNRow - 1] = RW_CHIP) Then ChRowAdd(S, 0, M, RW_BLANK, 0);
  Case Chats[T].MRole[M] Of
    CR_USER :
      Begin
        ChRowAdd(S, 0, M, RW_BLANK, 0);
        K := ChNRow;
        Q := S;
        While (Q < E) And (RdB(A + Q) <> 1) Do Inc(Q);
        ChWrapText(A, S, Q, M, RW_USER, 3, Cols - 5);
        If Q < E Then ChRowAdd(Q + 1, E - Q - 1, M, RW_CHIP, 3);
        If ChNRow > K Then
        Begin
          ChRowFl[K] := ChRowFl[K] Or RF_TOP;
          ChRowFl[ChNRow - 1] := ChRowFl[ChNRow - 1] Or RF_BOT;
        End;
      End;
    CR_AGENT : ChLayAgent(T, M, Cols);
    CR_TOOL : ChRowAdd(S, MinI(E - S, Cols - 2), M, RW_TOOL, 0);
    CR_RES :
      Begin
        N := 0;
        Repeat
          Q := S;
          While (Q < E) And (RdB(A + Q) <> 10) Do Inc(Q);
          If (Q > S) Or (N = 0) Then ChRowAdd(S, MinI(Q - S, Cols - 4), M, RW_RES, 3);
          Inc(N);
          S := Q + 1;
        Until (Q >= E) Or (N >= 6);
      End;
    CR_ERR : ChWrapText(A, S, E, M, RW_ERR, 1, Cols - 1);
  Else
    ChWrapText(A, S, E, M, RW_INFO, 1, Cols - 1);
  End;
End;

{ rangees de l'onglet T : tout refaire, ou seulement le dernier message }
Procedure ChLayout(T : LongInt);
Var M, Cols : LongInt;
Begin
  Cols := ChCols;
  If (ChLayTab <> T) Or (ChLayCols <> Cols) Or (ChLayN > Chats[T].NMsg) Then
  Begin
    ChNRow := 0;
    ChLayN := 0;
  End
  Else If ChLayN > 0 Then
  Begin
    { le dernier message mis en rangees peut avoir grandi }
    ChNRow := ChMsgRow[ChLayN - 1];
    Dec(ChLayN);
  End;
  ChLayTab := T; ChLayCols := Cols;
  For M := ChLayN To Chats[T].NMsg - 1 Do
  Begin
    ChLayMsg(T, M, Cols);
    { trop de rangees : les plus anciens messages s'en vont }
    If (ChNRow >= CHROWS - 2) And (Chats[T].NMsg > 1) Then
    Begin
      ChDropFirst(T, MaxI(1, Chats[T].NMsg Div 4));
      ChLayTab := -1;
      ChLayout(T);
      Exit;
    End;
  End;
  ChLayN := Chats[T].NMsg;
  ChMsgRow[ChLayN] := ChNRow;
End;

{ ----------------------------------------------------- dessin du panneau }

Function ChInY1 : LongInt;
Begin
  ChInY1 := StatY - CHBOT;
End;

Function ChMsgY2 : LongInt;
Begin
  If Chats[ChatTab].Busy Then ChMsgY2 := ChInY1 - CHBUSY Else ChMsgY2 := ChInY1;
End;

Function ChVisRows : LongInt;
Begin
  ChVisRows := MaxI(1, (ChMsgY2 - CHHDR - 4) Div CHH);
End;

Function ChFirstRow(T : LongInt) : LongInt;
Var V, F : LongInt;
Begin
  V := ChVisRows;
  F := Chats[T].Top;
  If (F < 0) Or (F > ChNRow - V) Then F := MaxI(0, ChNRow - V);
  ChFirstRow := F;
End;

Function ChInCols : LongInt;
Begin
  ChInCols := MaxI(8, (CW - ChatX1 - 20) Div CHW);
End;

{ fichier courant joint (document texte actif) ; -1 : aucun }
Function ChAttachDoc : LongInt;
Var W : LongInt;
Begin
  ChAttachDoc := -1;
  W := ActDoc;
  If (W >= 0) And (Docs[W].Kind = DK_TEXT) Then ChAttachDoc := W;
End;

Function ChDocName(W : LongInt) : String;
Begin
  If Docs[W].FileName <> '' Then ChDocName := NameOf(Docs[W].FileName)
  Else ChDocName := TabTitle(CurGrp, GrpAct[CurGrp]);
End;

{ rectangles de la barre du bas : modele, mode, Envoyer / Arreter }
Procedure ChBarRects(Var MX1, MX2, OX1, OX2, SX1, SX2 : LongInt);
Var T : LongInt;
Begin
  T := ChatTab;
  SX2 := CW - 6; SX1 := SX2 - 80;
  { le mode est a droite de la rangee de la piece jointe }
  OX2 := CW - 6;
  OX1 := OX2 - (Length(ChModeName(ChatMode)) + 3) * CHW;
  MX1 := ChatX1 + 6;
  MX2 := MinI(SX1 - 6, MX1 + (Length(ChModelLabel(T)) + 3) * CHW);
  If MX2 < MX1 + 24 Then MX2 := MX1 + 24;
End;

{ texte d'une rangee avec ** (gras) retire et `code` en couleur }
Procedure ChPaintMd(Hps, X, Y, XMax : LongInt; S : String; Fg : LongInt);
Var K : LongInt; R : String; Code : Boolean;

  Procedure Flush;
  Var C : LongInt;
  Begin
    If R = '' Then Exit;
    If Code Then C := CLR_DARKRED Else C := Fg;
    TextAt(Hps, X, Y, XMax, R, C, CLR_WHITE);
    X := X + Length(R) * CHW;
    R := '';
  End;

Begin
  R := ''; Code := False;
  K := 1;
  While K <= Length(S) Do
  Begin
    If (S[K] = '*') And (K < Length(S)) And (S[K + 1] = '*') Then
    Begin
      Inc(K, 2);
      Continue;
    End;
    If S[K] = '`' Then
    Begin
      Flush;
      Code := Not Code;
      Inc(K);
      Continue;
    End;
    R := R + S[K];
    Inc(K);
  End;
  Flush;
End;

Procedure ChPaintRow(Hps, T, R, Y : LongInt);
Var X1, X2, Kd, Ind, K, C0, X, A : LongInt; S : String;
Begin
  X1 := ChatX1 + 8;
  X2 := CW - SBW - 4;
  Kd := ChRowKind[R];
  Ind := ChRowInd[R];
  A := Chats[T].Mem;
  S := ChSeg(A, ChRowOfs[R], ChRowOfs[R] + ChRowLen[R]);
  Case Kd Of
    RW_AGENT :
      Begin
        FillR(Hps, X1, Y + 6, X1 + 6, Y + 12, CLR_DARKGREEN);
        TextAt(Hps, X1 + 10, Y, X2, Chats[T].Name, CLR_DARKGREEN, CLR_WHITE);
      End;
    RW_TEXT : ChPaintMd(Hps, X1 + Ind * CHW, Y, X2, S, CLR_BLACK);
    RW_BULLET :
      Begin
        TextAt(Hps, X1 + (Ind - 2) * CHW, Y, X2, #7, CLR_DARKBLUE, CLR_WHITE);
        ChPaintMd(Hps, X1 + Ind * CHW, Y, X2, S, CLR_BLACK);
      End;
    RW_HEAD : ChPaintMd(Hps, X1 + Ind * CHW, Y, X2, S, CLR_DARKBLUE);
    RW_USER, RW_CHIP :
      Begin
        FillR(Hps, X1 + 16, Y, X2, Y + CHH, CLR_PALEGRAY);
        DrawLn(Hps, X1 + 16, Y, X1 + 16, Y + CHH - 1, CLR_WHITE);
        DrawLn(Hps, X2 - 1, Y, X2 - 1, Y + CHH - 1, CLR_DARKGRAY);
        If (ChRowFl[R] And RF_TOP) <> 0 Then DrawLn(Hps, X1 + 16, Y, X2 - 1, Y, CLR_WHITE);
        If (ChRowFl[R] And RF_BOT) <> 0 Then DrawLn(Hps, X1 + 16, Y + CHH - 1, X2 - 1, Y + CHH - 1, CLR_DARKGRAY);
        If Kd = RW_USER Then TextAt(Hps, X1 + 24, Y, X2 - 4, S, CLR_BLACK, CLR_PALEGRAY)
        Else
        Begin
          DrawIconBg(Hps, FileIcon(S), X1 + 22, Y, $CCCCCC);
          TextAt(Hps, X1 + 40, Y, X2 - 4, S, CLR_DARKBLUE, CLR_PALEGRAY);
        End;
      End;
    RW_CODETOP :
      Begin
        FillR(Hps, X1, Y + 2, X2, Y + CHH, CLR_PALEGRAY);
        Frame1(Hps, X1, Y + 2, X2, Y + CHH + 1, CLR_DARKGRAY);
        If S = '' Then S := L2('code', 'code');
        TextAt(Hps, X1 + 6, Y + 1, X2 - 72, Trim(S), CLR_DARKGRAY, CLR_PALEGRAY);
        TextAt(Hps, X2 - 60, Y + 1, X2 - 4, L2('Copier', 'Copy'), CLR_DARKBLUE, CLR_PALEGRAY);
      End;
    RW_CODE :
      Begin
        DrawLn(Hps, X1, Y, X1, Y + CHH - 1, CLR_DARKGRAY);
        DrawLn(Hps, X2 - 1, Y, X2 - 1, Y + CHH - 1, CLR_DARKGRAY);
        If ChRowLang[R] = LG_TEXT Then TextAt(Hps, X1 + 6, Y, X2 - 2, S, CLR_BLACK, CLR_WHITE)
        Else
        Begin
          Dummy := LexLine(S, ChRowSt[R], ChRowLang[R], True);
          X := X1 + 6;
          K := 1;
          While K <= Length(S) Do
          Begin
            C0 := K;
            While (K <= Length(S)) And (Col[K] = Col[C0]) Do Inc(K);
            TextAt(Hps, X, Y, X2 - 2, Copy(S, C0, K - C0), Col[C0], CLR_WHITE);
            X := X + (K - C0) * CHW;
          End;
        End;
      End;
    RW_CODEEND :
      Begin
        DrawLn(Hps, X1, Y, X1, Y + 2, CLR_DARKGRAY);
        DrawLn(Hps, X2 - 1, Y, X2 - 1, Y + 2, CLR_DARKGRAY);
        DrawLn(Hps, X1, Y + 2, X2 - 1, Y + 2, CLR_DARKGRAY);
      End;
    RW_TOOL :
      Begin
        TextAt(Hps, X1, Y, X2, #16, CLR_DARKCYAN, CLR_WHITE);
        K := Pos(' ', S);
        If K = 0 Then K := Length(S) + 1;
        TextAt(Hps, X1 + 2 * CHW, Y, X2, Copy(S, 1, K - 1), CLR_DARKCYAN, CLR_WHITE);
        TextAt(Hps, X1 + (K + 1) * CHW, Y, X2, Copy(S, K + 1, 255), CLR_DARKGRAY, CLR_WHITE);
      End;
    RW_RES :
      Begin
        FillR(Hps, X1 + 8, Y, X1 + 10, Y + CHH, CLR_PALEGRAY);
        TextAt(Hps, X1 + Ind * CHW, Y, X2, S, CLR_DARKGRAY, CLR_WHITE);
      End;
    RW_ERR :
      Begin
        FillR(Hps, X1, Y, X1 + 3, Y + CHH, CLR_RED);
        TextAt(Hps, X1 + Ind * CHW, Y, X2, S, CLR_DARKRED, CLR_WHITE);
      End;
    RW_INFO : TextAt(Hps, X1 + Ind * CHW, Y, X2, S, CLR_DARKGRAY, CLR_WHITE);
  End;
End;

{ page d'accueil d'une conversation vide }
Procedure ChPaintEmpty(Hps, T, Y, Y2 : LongInt);
Var X1, X2 : LongInt; P, S : String;
Begin
  X1 := ChatX1 + 12; X2 := CW - SBW - 8;
  Y := Y + 12;
  DrawIconBg(Hps, IC_CHAT, X1, Y, $FFFFFF);
  TextAt(Hps, X1 + 22, Y, X2, Chats[T].Name, CLR_DARKBLUE, CLR_WHITE);
  Y := Y + 26;
  Y := TextWrap(Hps, X1, Y, X2, L2('Posez une question sur votre code. ', 'Ask a question about your code. ') + Chats[T].Name +
       L2(' r^epond en arri^gre-plan (ZEROCODE.EXE en ligne de commande) : l''^editeur reste libre.',
          ' answers in the background (ZEROCODE.EXE on the command line): the editor stays free.'), CLR_BLACK, CLR_WHITE);
  Y := Y + 6;
  P := ChEffProv(T);
  S := Chats[T].Model;
  If (S = '') And (Chats[T].Prov = '') Then S := ChZcModel;
  If S = '' Then S := L2('mod^gle par d^efaut', 'default model');
  Y := TextWrap(Hps, X1, Y, X2, L2('Service : ', 'Service: ') + ChProvTitle(P) + ', ' + S, CLR_DARKGRAY, CLR_WHITE);
  Y := TextWrap(Hps, X1, Y, X2, L2('Mode : ', 'Mode: ') + ChModeName(ChatMode), CLR_DARKGRAY, CLR_WHITE);
  Y := Y + 6;
  If ToolPath('ZEROCODE.EXE') = '' Then
    Y := TextWrap(Hps, X1, Y, X2, L2('ZEROCODE.EXE est introuvable : installez le Developer Kit.', 'ZEROCODE.EXE was not found: install the Developer Kit.'), CLR_DARKRED, CLR_WHITE)
  Else If Not ChKeyKnown(P) Then
  Begin
    S := L2('Aucune cl^e d''API pour ', 'No API key for ') + ChProvTitle(P) +
         L2(' : r^eglez-la dans ZeroCode (Chat -> Param^gtres du clavardage -> Cl^es d''API) ou dans la variable ',
            ': set it in ZeroCode (Chat -> Chat Settings -> API Keys) or in the variable ') + ChKeyVar(P) + '.';
    Y := TextWrap(Hps, X1, Y, X2, S, CLR_DARKRED, CLR_WHITE);
  End;
  If Y + 40 < Y2 Then
  Begin
    Y := Y + 6;
    Y := TextWrap(Hps, X1, Y, X2, L2('Entr^ee : envoyer   ^Echap : arr^xter   Ctrl+L : nouvelle conversation',
                                      'Enter: send   Esc: stop   Ctrl+L: new chat'), CLR_DARKGRAY, CLR_WHITE);
  End;
End;

Procedure PaintChat(Hps : LongInt);
Var T, X, Y, K, R, F, V, W, X1, X2, MY1, MY2, IY, IC, N, CurR, CurC, Off, MX1, MX2, OX1, OX2, SX1, SX2, D : LongInt;
    S : String; Busy : Boolean;
Begin
  T := ChatTab;
  X1 := ChatX1; X2 := CW;
  { separateur }
  If Not ChatMax Then
  Begin
    FillR(Hps, X1 - SPLW, 0, X1, StatY, CLR_PALEGRAY);
    DrawLn(Hps, X1 - 1, 0, X1 - 1, StatY - 1, CLR_DARKGRAY);
  End;
  { onglets (a la maniere des carnets d'OS/2) }
  FillR(Hps, X1, 0, X2, 24, CLR_PALEGRAY);
  DrawLn(Hps, X1, 23, X2 - 1, 23, CLR_WHITE);
  X := X1 + 4;
  W := (X2 - X1 - 6) Div CHATN - 2;
  For K := 0 To CHATN - 1 Do
  Begin
    S := Chats[K].Name;
    If Chats[K].Busy Then S := S + ' *';
    N := MinI(Length(S) * CHW + 12, W);
    ChTabX1[K] := X; ChTabX2[K] := X + N;
    If K = T Then
    Begin
      FillR(Hps, X, 2, X + N, 24, CLR_PALEGRAY);
      DrawLn(Hps, X, 2, X + N - 1, 2, CLR_WHITE);
      DrawLn(Hps, X, 2, X, 23, CLR_WHITE);
      DrawLn(Hps, X + N - 1, 2, X + N - 1, 23, CLR_DARKGRAY);
      TextAt(Hps, X + 6, 5, X + N - 2, S, CLR_DARKBLUE, CLR_PALEGRAY);
    End
    Else
    Begin
      Bevel(Hps, X, 5, X + N, 23, True);
      TextAt(Hps, X + 6, 6, X + N - 2, S, CLR_BLACK, CLR_PALEGRAY);
    End;
    X := X + N + 2;
  End;
  { titre de la conversation et icones }
  FillR(Hps, X1, 24, X2, CHHDR, CLR_PALEGRAY);
  DrawLn(Hps, X1, CHHDR - 1, X2 - 1, CHHDR - 1, CLR_DARKGRAY);
  S := Chats[T].Title;
  If S = '' Then S := L2('Nouvelle conversation', 'New Chat');
  TextAt(Hps, X1 + 8, 27, X2 - 96, S, CLR_BLACK, CLR_PALEGRAY);
  DrawIcon(Hps, IC_PLUS, X2 - 88, 27);
  DrawIcon(Hps, IC_HIST, X2 - 66, 27);
  DrawIcon(Hps, IC_MAX, X2 - 44, 27);
  DrawIcon(Hps, IC_CLOSE, X2 - 22, 27);
  { messages }
  Busy := Chats[T].Busy;
  MY1 := CHHDR; MY2 := ChMsgY2;
  FillR(Hps, X1, MY1, X2, MY2, CLR_WHITE);
  If Chats[T].Mem <> 0 Then ChLayout(T) Else ChNRow := 0;
  V := ChVisRows;
  If (Chats[T].NMsg = 0) And Not Busy Then ChPaintEmpty(Hps, T, MY1, MY2)
  Else
  Begin
    F := ChFirstRow(T);
    Y := MY1 + 4;
    For K := 0 To V - 1 Do
    Begin
      R := F + K;
      If R >= ChNRow Then Break;
      ChPaintRow(Hps, T, R, Y);
      Y := Y + CHH;
    End;
  End;
  PaintVScroll(Hps, X2 - SBW, MY1, MY2, ChNRow, V, ChFirstRow(T));
  { ZeroCode reflechit... }
  If Busy Then
  Begin
    FillR(Hps, X1, MY2, X2, ChInY1, CLR_WHITE);
    DrawLn(Hps, X1, MY2, X2 - 1, MY2, CLR_PALEGRAY);
    Case Chats[T].Purpose Of
      CP_LIST : S := L2('Lecture de l''historique', 'Loading history');
      CP_MODELS : S := L2('Liste des mod^gles', 'Listing models');
      CP_REPLAY : S := L2('Lecture de la conversation', 'Loading conversation');
    Else
      If Chats[T].Killed Then S := L2('Arr^xt en cours', 'Stopping')
      Else If Chats[T].Deltas = 0 Then S := Chats[T].Name + L2(' r^efl^echit', ' is thinking')
      Else S := Chats[T].Name + L2(' ^ecrit', ' is writing');
    End;
    S := S + Copy('...', 1, ChAnim Mod 4) + Copy('   ', 1, 3 - ChAnim Mod 4);
    D := (KTicks - Chats[T].T0) Div 1000;
    S := S + '  ' + IStr(D) + ' s';
    TextAt(Hps, X1 + 8, MY2 + 1, X2 - 8, S, CLR_DARKBLUE, CLR_WHITE);
  End;
  { piece jointe }
  IY := ChInY1;
  FillR(Hps, X1, IY, X2, StatY, CLR_PALEGRAY);
  DrawLn(Hps, X1, IY, X2 - 1, IY, CLR_DARKGRAY);
  DrawLn(Hps, X1, IY + 1, X2 - 1, IY + 1, CLR_WHITE);
  ChBarRects(MX1, MX2, OX1, OX2, SX1, SX2);
  Bevel(Hps, OX1, IY + 3, OX2, IY + 22, True);
  Arrow(Hps, OX1 + 2, IY + 3, OX1 + 14, IY + 22, 1, CLR_BLACK);
  TextAt(Hps, OX1 + 16, IY + 4, OX2 - 2, ChModeName(ChatMode), CLR_BLACK, CLR_PALEGRAY);
  K := ChAttachDoc;
  If K >= 0 Then
  Begin
    S := ChDocName(K);
    If ChatAttach Then
    Begin
      N := MinI(OX1 - 6, X1 + 6 + (Length(S) + 5) * CHW);
      FillR(Hps, X1 + 6, IY + 4, N, IY + 22, CLR_WHITE);
      Bevel(Hps, X1 + 6, IY + 4, N, IY + 22, False);
      DrawIconBg(Hps, FileIcon(S), X1 + 9, IY + 5, $FFFFFF);
      TextAt(Hps, X1 + 28, IY + 5, N - 18, S, CLR_DARKBLUE, CLR_WHITE);
      TextAt(Hps, N - 14, IY + 5, N - 2, 'x', CLR_DARKGRAY, CLR_WHITE);
    End
    Else TextAt(Hps, X1 + 8, IY + 5, OX1 - 4, L2('+ Joindre ', '+ Attach ') + S, CLR_DARKBLUE, CLR_PALEGRAY);
  End
  Else TextAt(Hps, X1 + 8, IY + 5, OX1 - 4, L2('(aucun fichier)', '(no file)'), CLR_DARKGRAY, CLR_PALEGRAY);
  { zone de saisie }
  Y := IY + 24;
  FillR(Hps, X1 + 6, Y, X2 - 6, Y + 54, CLR_WHITE);
  Bevel(Hps, X1 + 6, Y, X2 - 6, Y + 54, False);
  If Focus = FA_CHAT Then Frame1(Hps, X1 + 7, Y + 1, X2 - 7, Y + 53, CLR_DARKBLUE);
  IC := ChInCols;
  N := Chats[T].InLen;
  CurR := Chats[T].InCur Div IC; CurC := Chats[T].InCur Mod IC;
  If CurR < ChInTop Then ChInTop := CurR;
  If CurR >= ChInTop + CHINROWS Then ChInTop := CurR - CHINROWS + 1;
  If ChInTop * IC > N Then ChInTop := 0;
  If N = 0 Then
    TextAt(Hps, X1 + 10, Y + 3, X2 - 10, L2('Demandez ^a ', 'Ask ') + Chats[T].Name + L2('...', '...'), CLR_DARKGRAY, CLR_WHITE)
  Else
    For R := 0 To CHINROWS - 1 Do
    Begin
      Off := (ChInTop + R) * IC;
      If Off >= N Then Break;
      S := '';
      For K := Off To MinI(N, Off + IC) - 1 Do S := S + Chats[T].InS[K];
      TextAt(Hps, X1 + 10, Y + 3 + R * CHH, X2 - 10, S, CLR_BLACK, CLR_WHITE);
    End;
  If Focus = FA_CHAT Then
  Begin
    X := X1 + 10 + CurC * CHW;
    K := Y + 3 + (CurR - ChInTop) * CHH;
    FillR(Hps, X, K + 1, X + 2, K + CHH - 1, CLR_BLACK);
  End;
  { barre du bas : modele, Envoyer / Arreter }
  Y := StatY - 26;
  Bevel(Hps, MX1, Y + 2, MX2, Y + 22, True);
  Arrow(Hps, MX1 + 2, Y + 2, MX1 + 14, Y + 22, 1, CLR_BLACK);
  TextAt(Hps, MX1 + 16, Y + 4, MX2 - 2, ChModelLabel(T), CLR_BLACK, CLR_PALEGRAY);
  FillR(Hps, SX1, Y, SX2, Y + 24, CLR_PALEGRAY);
  Bevel(Hps, SX1, Y, SX2, Y + 24, True);
  Frame1(Hps, SX1 - 1, Y - 1, SX2 + 1, Y + 25, CLR_BLACK);
  If Busy Then TextCenter(Hps, SX1, Y, SX2, Y + 24, L2('Arr^xter', 'Stop'), CLR_DARKRED, CLR_PALEGRAY)
  Else If Chats[T].InLen > 0 Then TextCenter(Hps, SX1, Y, SX2, Y + 24, L2('Envoyer', 'Send'), CLR_BLACK, CLR_PALEGRAY)
  Else TextCenter(Hps, SX1, Y, SX2, Y + 24, L2('Envoyer', 'Send'), CLR_DARKGRAY, CLR_PALEGRAY);
End;

{ ------------------------------------------------------------ commandes }

Function ChDir : String;
Var D : String; W : LongInt;
Begin
  D := '';
  If NRoots > 0 Then D := Roots[0]
  Else
  Begin
    W := ActDoc;
    If (W >= 0) And (Docs[W].FileName <> '') Then D := DirOf(Docs[W].FileName)
    Else D := WorkDir;
  End;
  If (Length(D) > 3) And (D[Length(D)] = '\') Then D := Copy(D, 1, Length(D) - 1);
  ChDir := D;
End;

Function ChSvcArgs(T : LongInt) : String;
Var S : String;
Begin
  S := '';
  If Chats[T].Prov <> '' Then S := S + ' /FOURNISSEUR:' + Chats[T].Prov;
  If Chats[T].Model <> '' Then S := S + ' ' + ChQ('/MODELE:' + Chats[T].Model);
  If Chats[T].Url <> '' Then S := S + ' ' + ChQ('/URL:' + Chats[T].Url);
  ChSvcArgs := S;
End;

Function ChModeArgs : String;
Begin
  Case ChatMode Of
    CHM_AGENT : ChModeArgs := ' /OUI';
    CHM_CHAT : ChModeArgs := ' /LECTURE /OUTILS:NON';
  Else
    ChModeArgs := ' /LECTURE';
  End;
End;

{ ecriture UTF-8 de la demande }
Procedure ChWU8(C : Char);
Var U : LongInt;
Begin
  If WrLen + 4 > SizeOf(WrBuf) Then If WFlush Then ;
  If Ord(C) < 128 Then
  Begin
    WrBuf[WrLen] := Ord(C);
    Inc(WrLen);
    Exit;
  End;
  U := Cp850Uni[Ord(C) - 128];
  If U < $800 Then
  Begin
    WrBuf[WrLen] := $C0 Or (U Shr 6); WrBuf[WrLen + 1] := $80 Or (U And 63);
    WrLen := WrLen + 2;
  End
  Else
  Begin
    WrBuf[WrLen] := $E0 Or (U Shr 12); WrBuf[WrLen + 1] := $80 Or ((U Shr 6) And 63);
    WrBuf[WrLen + 2] := $80 Or (U And 63);
    WrLen := WrLen + 3;
  End;
End;

Procedure ChWStr(Const S : String);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do ChWU8(S[K]);
End;

Procedure ChatShow(T : LongInt); Forward;

Procedure ChatSend;
Var T, W, K, N, Sz : LongInt; Fn, Args, S, Nm : String;
Begin
  T := ChatTab;
  If (Chats[T].InLen = 0) Or TestMode Then Exit;
  If Chats[T].Busy Then
  Begin
    Dummy := WinAlarm(HWND_DESKTOP, 0);
    Exit;
  End;
  If Not ChMemOk(T) Then Exit;
  ChReadZcIni;
  If ChatAttach Then W := ChAttachDoc Else W := -1;
  { le message s'affiche tout de suite }
  ChNewMsg(T, CR_USER);
  For K := 0 To Chats[T].InLen - 1 Do ChPutCh(T, Chats[T].InS[K]);
  If W >= 0 Then
  Begin
    ChPutCh(T, #1);
    ChPutStr(T, ChDocName(W));
  End;
  Chats[T].AgentOpen := False;
  Chats[T].Top := -1;
  { la demande, en UTF-8, et le fichier joint }
  Fn := TmpDir + 'VSCZC' + IStr(T) + '.TXT';
  If Not WOpen(Fn) Then
  Begin
    ChAddMsg(T, CR_ERR, L2('Impossible de cr^eer ', 'Cannot create ') + Fn);
    RedrawChat;
    Exit;
  End;
  For K := 0 To Chats[T].InLen - 1 Do ChWU8(Chats[T].InS[K]);
  If W >= 0 Then
  Begin
    If Docs[W].FileName <> '' Then Nm := Docs[W].FileName Else Nm := ChDocName(W);
    ChWStr(#10#10'[Fichier joint : ' + Nm + ']'#10'```' + LangId[Docs[W].Lang] + #10);
    Sz := 0;
    N := MinI(Docs[W].NLines, CHMAXFILE);
    For K := 0 To N - 1 Do
    Begin
      S := GetLine(W, K);
      Sz := Sz + Length(S) + 1;
      If Sz > CHMAXJOIN Then
      Begin
        N := K;
        Break;
      End;
      ChWStr(S);
      ChWU8(#10);
    End;
    ChWStr('```'#10);
    If N < Docs[W].NLines Then
      ChWStr('(' + IStr(Docs[W].NLines - N) + ' lignes suivantes non jointes)'#10);
  End;
  If WClose Then ;
  Chats[T].InLen := 0; Chats[T].InCur := 0;
  ChInTop := 0;
  Args := ChQ('/FICHIER:' + Fn) + ' /JSON' + ChSvcArgs(T) + ChModeArgs;
  If Chats[T].SesId <> '' Then Args := Args + ' /SESSION:' + Chats[T].SesId;
  S := ChDir;
  If S <> '' Then Args := Args + ' ' + ChQ('/DIR:' + S);
  If ChRun(T, CP_CHAT, Args) Then ;
  Focus := FA_CHAT;
  RedrawChat;
  UpdateMenus;
End;

Procedure ChatNew(T : LongInt);
Begin
  If Chats[T].Busy Then ChatStop(T);
  ChClear(T);
  Chats[T].SesId := '';
  Chats[T].Title := '';
  Chats[T].Loaded := True;
  Chats[T].Shown := '';
  IniSave;
  RedrawChat;
End;

{ une conversation deja commencee (CODE.INI) : la relire }
Procedure ChEnsure(T : LongInt);
Begin
  If TestMode Or Chats[T].Loaded Or Chats[T].Busy Then Exit;
  Chats[T].Loaded := True;
  If (Chats[T].SesId = '') Or (Chats[T].NMsg > 0) Then Exit;
  If ToolPath('ZEROCODE.EXE') = '' Then Exit;
  If ChRun(T, CP_REPLAY, '/SESSION:' + Chats[T].SesId + ' /REJOUER /JSON') Then ;
End;

Procedure ChatShow(T : LongInt);
Begin
  If (T < 0) Or (T >= CHATN) Then Exit;
  ChatOn := True;
  ChatTab := T;
  Focus := FA_CHAT;
  ChInTop := 0;
  ChReadZcIni;
  ChEnsure(T);
  UpdateMenus;
  Redraw;
End;

Procedure ChatToggle;
Begin
  If ChatOn Then
  Begin
    ChatOn := False;
    ChatMax := False;
    If Focus = FA_CHAT Then Focus := FA_EDITOR;
    UpdateMenus;
    Redraw;
  End
  Else ChatShow(ChatTab);
  IniSave;
End;

Procedure ChatHistory;
Var T : LongInt;
Begin
  T := ChatTab;
  If Not ChatOn Then ChatShow(T);
  If Chats[T].Busy Then
  Begin
    StatusMsg := Chats[T].Name + L2(' travaille : attendez ou arr^xtez la r^eponse.', ' is busy: wait or stop the response.');
    RedrawStatus;
    Exit;
  End;
  ChPickTab := T;
  If ChRun(T, CP_LIST, '/LISTE /JSON') Then ;
  RedrawChat;
End;

Procedure ChPickHistory;
Var K : LongInt;
Begin
  If (InModal > 0) Or QiOn Then Exit;
  NQiBase := 0;
  QiBaseAdd(L2('Nouvelle conversation', 'New Chat'), '', -1, 0);
  For K := 0 To ChHistN - 1 Do QiBaseAdd(ChHistPart(K, 2), ChHistPart(K, 1) + '  ' + ChHistPart(K, 0), K, 0);
  QiPick(QM_CHATHIST, L2('Historique des conversations (ZeroCode)', 'Chat History (ZeroCode)'),
         L2('Rechercher une conversation', 'Search chats'));
End;

{ ouvrir l'ancienne conversation K dans l'onglet vise }
Procedure ChatOpenSession(K : LongInt);
Var T : LongInt;
Begin
  T := ChPickTab;
  If (T < 0) Or (T >= CHATN) Then T := ChatTab;
  If K < 0 Then
  Begin
    ChatNew(T);
    Exit;
  End;
  If K >= ChHistN Then Exit;
  If Chats[T].Busy Then ChatStop(T);
  ChClear(T);
  Chats[T].SesId := ChHistPart(K, 0);
  Chats[T].Title := ChHistPart(K, 2);
  Chats[T].Loaded := True;
  ChatTab := T;
  If ChRun(T, CP_REPLAY, '/SESSION:' + ChHistPart(K, 0) + ' /REJOUER /JSON') Then ;
  IniSave;
  RedrawChat;
End;

Procedure ChatPickService;
Var T : LongInt; P : String;
Begin
  T := ChatTab;
  If Not ChatOn Then ChatShow(T);
  ChPickTab := T;
  P := LowStr(Chats[T].Prov);
  NQiBase := 0;
  QiBaseAdd(L2('R^eglage de ZeroCode', 'ZeroCode setting'), L2('fournisseur choisi dans ZeroCode', 'provider chosen in ZeroCode'), 0, 0);
  QiBaseAdd('OpenAI', 'openai - api.openai.com', 1, 0);
  QiBaseAdd('Anthropic', 'anthropic - api.anthropic.com', 2, 0);
  QiBaseAdd('Google Gemini', 'google - generativelanguage.googleapis.com', 3, 0);
  QiBaseAdd(L2('Serveur compatible OpenAI', 'OpenAI-compatible server'), 'compat - Ollama, llama.cpp, LM Studio', 4, 0);
  QiBaseAdd(L2('Mod^gle local (GGUF)', 'Local model (GGUF)'), L2('local - tr^gs lent sous QEMU', 'local - very slow under QEMU'), 5, 0);
  QiPick(QM_CHATSVC, L2('Service de l''onglet ', 'Service of tab ') + Chats[T].Name +
         L2(' (actuel : ', ' (current: ') + ChProvTitle(P) + ')', '');
End;

Procedure ChSaveTab(T : LongInt);
Var B : String;
Begin
  B := 'zerocode.chat' + IStr(T + 1) + '.';
  UserSet(B + 'name', 2, Chats[T].Name);
  UserSet(B + 'provider', 2, Chats[T].Prov);
  UserSet(B + 'model', 2, Chats[T].Model);
  UserSet(B + 'url', 2, Chats[T].Url);
End;

Procedure ChatSetService(D : LongInt);
Var T : LongInt; P : String;
Begin
  T := ChPickTab;
  If (T < 0) Or (T >= CHATN) Then Exit;
  Case D Of
    1 : P := 'openai';
    2 : P := 'anthropic';
    3 : P := 'google';
    4 : P := 'compat';
    5 : P := 'local';
  Else
    P := '';
  End;
  If P <> LowStr(Chats[T].Prov) Then
  Begin
    Chats[T].Prov := P;
    Chats[T].Model := '';
    Chats[T].Shown := '';
    { onglets externes : leur nom suit le service }
    If T > 0 Then
    Begin
      If P = '' Then Chats[T].Name := 'ZeroCode ' + IStr(T + 1)
      Else Chats[T].Name := Copy(ChProvTitle(P), 1, 24);
    End;
    ChSaveTab(T);
  End;
  ChatSyncMenu;
  { puis la liste des modeles du service }
  If ChRun(T, CP_MODELS, Trim(ChSvcArgs(T) + ' /MODELES /JSON')) Then ;
  RedrawChat;
End;

Procedure ChPickModels;
Var K, T : LongInt;
Begin
  If (InModal > 0) Or QiOn Then Exit;
  T := ChPickTab;
  NQiBase := 0;
  QiBaseAdd(L2('(par d^efaut)', '(default)'), L2('celui de ZeroCode, sinon le premier de la liste', 'ZeroCode''s, else the first one'), -1, 0);
  For K := 0 To ChModNb - 1 Do QiBaseAdd(ChModName[K], '', K, 0);
  QiBaseAdd(L2('Autre mod^gle...', 'Other model...'), L2('saisir le nom', 'type its name'), -2, 0);
  If (ChModNb = 0) And (T >= 0) And (T < CHATN) And (Chats[T].NMsg > 0) And (Chats[T].MRole[Chats[T].NMsg - 1] <> CR_ERR) Then
    ChAddMsg(T, CR_INFO, L2('Liste des mod^gles indisponible ', 'Model list unavailable ') + Chats[T].Raw);
  QiPick(QM_CHATMODEL, L2('Mod^gle de l''onglet ', 'Model of tab ') + Chats[MaxI(0, T)].Name, '');
End;

Procedure ChatSetModel(S : String);
Var T : LongInt;
Begin
  T := ChPickTab;
  If (T < 0) Or (T >= CHATN) Then Exit;
  Chats[T].Model := Copy(Trim(S), 1, 60);
  Chats[T].Shown := '';
  ChSaveTab(T);
  RedrawChat;
End;

Procedure ChatPickMode;
Begin
  NQiBase := 0;
  QiBaseAdd(L2('Demander', 'Ask'), L2('outils de lecture seulement (/LECTURE)', 'read-only tools (/LECTURE)'), CHM_ASK, 0);
  QiBaseAdd('Agent', L2('^ecrire, modifier, commandes, compiler (/OUI)', 'write, edit, commands, compile (/OUI)'), CHM_AGENT, 0);
  QiBaseAdd(L2('Clavardage', 'Chat'), L2('sans outils (/OUTILS:NON)', 'no tools (/OUTILS:NON)'), CHM_CHAT, 0);
  QiPick(QM_CHATMODE, L2('Mode du clavardage', 'Chat mode'), '');
End;

Procedure ChatSetMode(M : LongInt);
Begin
  If (M < CHM_ASK) Or (M > CHM_CHAT) Then Exit;
  ChatMode := M;
  Case M Of
    CHM_AGENT : UserSet('zerocode.mode', 2, 'agent');
    CHM_CHAT : UserSet('zerocode.mode', 2, 'chat');
  Else
    UserSet('zerocode.mode', 2, 'ask');
  End;
  UpdateMenus;
  RedrawChat;
End;

{ copier le bloc de code dont la rangee de titre est R }
Procedure ChCopyBlock(T, R : LongInt);
Var A, S, E, M, K, C : LongInt;
Begin
  M := ChRowMsg[R];
  A := Chats[T].Mem;
  S := ChRowOfs[R] + ChRowLen[R] + 1;
  E := Chats[T].MStart[M] + Chats[T].MLen[M];
  For K := R + 1 To ChNRow - 1 Do
  Begin
    If ChRowMsg[K] <> M Then Break;
    If ChRowKind[K] = RW_CODEEND Then
    Begin
      E := ChRowOfs[K];
      Break;
    End;
  End;
  ClipN := 0;
  For K := S To E - 1 Do
  Begin
    C := RdB(A + K);
    If C = 10 Then
    Begin
      If K < E - 1 Then Begin ClipPut(13); ClipPut(10); End;
    End
    Else ClipPut(C);
  End;
  ClipSend;
  StatusMsg := L2('Bloc de code copi^e dans le presse-papiers.', 'Code block copied to the clipboard.');
  RedrawStatus;
End;

Procedure ChScroll(T, D : LongInt);
Var F, V : LongInt;
Begin
  V := ChVisRows;
  F := ChFirstRow(T) + D;
  If F >= ChNRow - V Then Chats[T].Top := -1
  Else Chats[T].Top := MaxI(0, F);
  RedrawChat;
End;

Procedure ChIns(T : LongInt; C : Char);
Var K : LongInt;
Begin
  If Chats[T].InLen >= CHIN Then
  Begin
    Dummy := WinAlarm(HWND_DESKTOP, 0);
    Exit;
  End;
  For K := Chats[T].InLen DownTo Chats[T].InCur + 1 Do Chats[T].InS[K] := Chats[T].InS[K - 1];
  Chats[T].InS[Chats[T].InCur] := C;
  Inc(Chats[T].InLen);
  Inc(Chats[T].InCur);
End;

Procedure ChDel(T, P : LongInt);
Var K : LongInt;
Begin
  If (P < 0) Or (P >= Chats[T].InLen) Then Exit;
  For K := P To Chats[T].InLen - 2 Do Chats[T].InS[K] := Chats[T].InS[K + 1];
  Dec(Chats[T].InLen);
  If Chats[T].InCur > P Then Dec(Chats[T].InCur);
End;

Procedure ChPaste(T : LongInt);
Var A, K, C : LongInt; Sp : Boolean;
Begin
  If WinOpenClipbrd(Hab) = 0 Then Exit;
  A := WinQueryClipbrdData(Hab, 1);
  If A <> 0 Then
  Begin
    K := 0; Sp := False;
    Repeat
      C := RdB(A + K);
      If C = 0 Then Break;
      If C < 32 Then
      Begin
        If Not Sp Then ChIns(T, ' ');
        Sp := True;
      End
      Else
      Begin
        ChIns(T, Chr(C));
        Sp := False;
      End;
      Inc(K);
    Until (K > 4000) Or (Chats[T].InLen >= CHIN);
  End;
  Dummy := WinCloseClipbrd(Hab);
End;

{ clavier quand le panneau de clavardage a le focus }
Function KeyChat(Fl, Vk, KCh : LongInt) : Boolean;
Var T, IC : LongInt; Ct, Al, Ok : Boolean; C : Char;
Begin
  Ok := True;
  T := ChatTab;
  Ct := (Fl And KC_CTRL) <> 0;
  Al := (Fl And KC_ALT) <> 0;
  IC := ChInCols;
  If (Fl And KC_VIRTUALKEY) <> 0 Then
  Begin
    Case Vk Of
      VK_ENTER, VK_NEWLINE : ChatSend;
      VK_ESC :
        If Chats[T].Busy Then ChatStop(T)
        Else Focus := FA_EDITOR;
      VK_BACKSPACE : If Chats[T].InCur > 0 Then ChDel(T, Chats[T].InCur - 1);
      VK_DELETE : ChDel(T, Chats[T].InCur);
      VK_LEFT : If Chats[T].InCur > 0 Then Dec(Chats[T].InCur);
      VK_RIGHT : If Chats[T].InCur < Chats[T].InLen Then Inc(Chats[T].InCur);
      VK_HOME :
        If Ct Then ChScroll(T, -1000000)
        Else Chats[T].InCur := (Chats[T].InCur Div IC) * IC;
      VK_END :
        If Ct Then ChScroll(T, 1000000)
        Else Chats[T].InCur := MinI(Chats[T].InLen, (Chats[T].InCur Div IC) * IC + IC - 1);
      VK_UP :
        If Chats[T].InCur >= IC Then Chats[T].InCur := Chats[T].InCur - IC
        Else ChScroll(T, -1);
      VK_DOWN :
        If Chats[T].InCur + IC <= Chats[T].InLen Then Chats[T].InCur := Chats[T].InCur + IC
        Else ChScroll(T, 1);
      VK_PAGEUP : ChScroll(T, -MaxI(1, ChVisRows - 1));
      VK_PAGEDOWN : ChScroll(T, MaxI(1, ChVisRows - 1));
      VK_SPACE :
        If Not Ct And Not Al Then ChIns(T, ' ')
        Else Ok := False;
    Else
      Ok := False;
    End;
    If Ok Then RedrawChat;
    KeyChat := Ok;
    Exit;
  End;
  If Ct And Not Al Then
  Begin
    C := UpCase(Chr(KCh And 255));
    If (KCh >= 1) And (KCh <= 26) Then C := Chr(KCh + 64);
    If C = 'V' Then ChPaste(T)
    Else If C = 'L' Then ChatNew(T)
    Else Ok := False;
    If Ok Then RedrawChat;
    KeyChat := Ok;
    Exit;
  End;
  If ((Fl And KC_CHAR) <> 0) And Not Ct And Not Al And (KCh >= 32) And (KCh < 256) Then
  Begin
    ChIns(T, Chr(KCh));
    RedrawChat;
    KeyChat := True;
    Exit;
  End;
  KeyChat := False;
End;

{ clic dans le panneau }
Procedure ChatClick(X, Y : LongInt; Dbl : Boolean);
Var T, K, R, IY, IC, MX1, MX2, OX1, OX2, SX1, SX2, N, TP, TS, MY2, V : LongInt; S : String;
Begin
  T := ChatTab;
  Focus := FA_CHAT;
  If Y < 24 Then
  Begin
    For K := 0 To CHATN - 1 Do
      If (X >= ChTabX1[K]) And (X < ChTabX2[K]) Then ChatShow(K);
    Exit;
  End;
  If Y < CHHDR Then
  Begin
    If X >= CW - 24 Then ChatToggle
    Else If X >= CW - 46 Then
    Begin
      ChatMax := Not ChatMax;
      UpdateMenus;
      Redraw;
    End
    Else If X >= CW - 68 Then ChatHistory
    Else If X >= CW - 90 Then ChatNew(T);
    Exit;
  End;
  IY := ChInY1;
  MY2 := ChMsgY2;
  If Y < MY2 Then
  Begin
    V := ChVisRows;
    If X >= CW - SBW Then
    Begin
      ThumbOf(MY2 - CHHDR, ChNRow, V, ChFirstRow(T), TP, TS);
      If Y < CHHDR + TP Then ChScroll(T, -MaxI(1, V - 1))
      Else If Y >= CHHDR + TP + TS Then ChScroll(T, MaxI(1, V - 1));
      Exit;
    End;
    R := ChFirstRow(T) + (Y - CHHDR - 4) Div CHH;
    If (Y >= CHHDR + 4) And (R >= 0) And (R < ChNRow) And (ChLayTab = T) Then
      If ChRowKind[R] = RW_CODETOP Then ChCopyBlock(T, R);
    RedrawChat;
    Exit;
  End;
  If Y < IY Then Exit;
  { piece jointe }
  ChBarRects(MX1, MX2, OX1, OX2, SX1, SX2);
  If Y < IY + 24 Then
  Begin
    If X >= OX1 Then
    Begin
      ChatPickMode;
      Exit;
    End;
    K := ChAttachDoc;
    If K >= 0 Then
    Begin
      S := ChDocName(K);
      N := MinI(OX1 - 6, ChatX1 + 6 + (Length(S) + 5) * CHW);
      If ChatAttach Then
      Begin
        If (X >= N - 18) And (X < N) Then ChatAttach := False;
      End
      Else If X < ChatX1 + 8 + (Length(S) + 10) * CHW Then ChatAttach := True;
      UserSet('zerocode.attachActiveFile', 4, BoolS(ChatAttach));
      UpdateMenus;
    End;
    RedrawChat;
    Exit;
  End;
  { zone de saisie : placer le curseur }
  If Y < IY + 78 Then
  Begin
    IC := ChInCols;
    K := (ChInTop + MaxI(0, (Y - IY - 27) Div CHH)) * IC + MaxI(0, (X - ChatX1 - 10 + CHW Div 2) Div CHW);
    Chats[T].InCur := MaxI(0, MinI(Chats[T].InLen, K));
    RedrawChat;
    Exit;
  End;
  { barre du bas }
  If (X >= SX1) And (X < SX2) Then
  Begin
    If Chats[T].Busy Then ChatStop(T) Else ChatSend;
  End
  Else If (X >= MX1) And (X < MX2) Then ChatPickService;
  RedrawChat;
End;

{ menu Chat : noms des onglets }
Procedure ChatSyncMenu;
Var K : LongInt;
Begin
  If (MenuHw = 0) Or TestMode Then Exit;
  For K := 0 To CHATN - 1 Do
  Begin
    PutZ(LongInt(@TxtBuf), L2('Onglet ~', 'Tab ~') + IStr(K + 1) + ' : ' + Chats[K].Name);
    Dummy := WinSendMsg(MenuHw, MM_SETITEMTEXT, CM_CHATTAB1 + K, LongInt(@TxtBuf));
  End;
End;

{ --- Parametres du clavardage (boite de dialogue) --- }

Const
  ID_CHE0 = 400;                       { 3 x 4 champs : nom, fournisseur, modele, adresse }
  ID_CHR0 = 420;                       { modes }
  ID_CHATT = 423;
  ID_CHKEYS = 424;

Var
  ChSetH : Array[0..15] Of LongInt;
  ChSetR : Array[0..3] Of LongInt;

Function ChSetProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Hps, K, C, Y, St : LongInt; Rc : Array[0..3] Of LongInt; S, Ex : String;
Begin
  ChSetProc := 0;
  Case Msg Of
    WM_CREATE :
      Begin
        For K := 0 To CHATN - 1 Do
        Begin
          Y := 214 - K * 28;
          For C := 0 To 3 Do
          Begin
            Case C Of
              0 : S := Chats[K].Name;
              1 : S := Chats[K].Prov;
              2 : S := Chats[K].Model;
            Else
              S := Chats[K].Url;
            End;
            Case C Of
              0 : Rc[0] := 10;
              1 : Rc[0] := 126;
              2 : Rc[0] := 238;
            Else
              Rc[0] := 412;
            End;
            Case C Of
              0 : Rc[2] := 108;
              1 : Rc[2] := 104;
              2 : Rc[2] := 166;
            Else
              Rc[2] := 166;
            End;
            ChSetH[K * 4 + C] := WinCreateWindow(H, WC_ENTRYFIELD, Z(S), WS_VISIBLE Or WS_TABSTOP Or ES_AUTOSCROLL Or ES_MARGIN,
                                                 Rc[0], Y, Rc[2], 20, H, HWND_TOP, ID_CHE0 + K * 4 + C, 0, 0);
            Dummy := WinSendMsg(ChSetH[K * 4 + C], EM_SETTEXTLIMIT, 120, 0);
          End;
        End;
        For K := 0 To 2 Do
        Begin
          St := WS_VISIBLE Or WS_TABSTOP Or BS_AUTORADIOBUTTON;
          If K = 0 Then St := St Or WS_GROUP;
          Case K Of
            0 : S := L2('Demander (lecture)', 'Ask (read-only)');
            1 : S := L2('Agent (^ecriture)', 'Agent (write)');
          Else
            S := L2('Clavardage (sans outils)', 'Chat (no tools)');
          End;
          Case K Of
            0 : Begin Rc[0] := 10; Rc[2] := 166; End;
            1 : Begin Rc[0] := 184; Rc[2] := 150; End;
          Else
            Begin Rc[0] := 344; Rc[2] := 240; End;
          End;
          ChSetR[K] := WinCreateWindow(H, WC_BUTTON, Z(S), St, Rc[0], 86, Rc[2], 20, H, HWND_TOP, ID_CHR0 + K, 0, 0);
          If K = ChatMode Then Dummy := WinSendMsg(ChSetR[K], BM_SETCHECK, 1, 0);
        End;
        ChSetR[3] := WinCreateWindow(H, WC_BUTTON, Z(L2('Joindre le fichier courant aux demandes', 'Attach the active file to requests')),
                                     WS_VISIBLE Or WS_TABSTOP Or WS_GROUP Or BS_AUTOCHECKBOX, 10, 60, 400, 20, H, HWND_TOP, ID_CHATT, 0, 0);
        If ChatAttach Then Dummy := WinSendMsg(ChSetR[3], BM_SETCHECK, 1, 0);
        Dummy := MkButton(H, ID_CHKEYS, 10, 10, 210, L2('Cl'#130's d''API (ZeroCode)...', 'API Keys (ZeroCode)...'), False);
        Dummy := MkButton(H, ID_DOK, 380, 10, 96, 'OK', True);
        Dummy := MkButton(H, ID_DCANCEL, 484, 10, 96, L2('Annuler', 'Cancel'), False);
      End;
    WM_PAINT :
      Begin
        Hps := WinBeginPaint(H, 0, 0);
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_PALEGRAY);
        DlgText(Hps, Rc[3], 10, Rc[3] - 290, L2('Chaque onglet appelle ZeroCode en arri'#138're-plan avec ce fournisseur', 'Each tab calls ZeroCode in the background with this provider'), CLR_DARKBLUE);
        DlgText(Hps, Rc[3], 10, Rc[3] - 272, L2('et ce mod'#138'le (vide : le r'#130'glage de ZeroCode).', 'and this model (empty: ZeroCode''s setting).'), CLR_DARKBLUE);
        Y := Rc[3] - 252;
        DlgText(Hps, Rc[3], 10, Y, L2('Onglet', 'Tab'), CLR_BLACK);
        DlgText(Hps, Rc[3], 126, Y, L2('Fournisseur', 'Provider'), CLR_BLACK);
        DlgText(Hps, Rc[3], 238, Y, L2('Mod'#138'le', 'Model'), CLR_BLACK);
        DlgText(Hps, Rc[3], 412, Y, L2('Adresse (facultative)', 'URL (optional)'), CLR_BLACK);
        DlgText(Hps, Rc[3], 10, Rc[3] - 150, L2('Fournisseur : openai, anthropic, google, compat, local ou vide', 'Provider: openai, anthropic, google, compat, local or empty'), CLR_DARKGRAY);
        DlgText(Hps, Rc[3], 10, Rc[3] - 128, L2('Outils de l''agent :', 'Agent tools:'), CLR_BLACK);
        Ex := L2('Cl'#130's : ZeroCode -> Mod'#138'le -> Fournisseur et mod'#138'le, ou OPENAI_API_KEY...', 'Keys: ZeroCode -> Model -> Provider and model, or OPENAI_API_KEY...');
        DlgText(Hps, Rc[3], 10, Rc[3] - 56, Ex, CLR_DARKGRAY);
        Dummy := WinEndPaint(Hps);
      End;
    WM_COMMAND :
      Case Lo16(Mp1) Of
        ID_DOK : DlgRes := 1;
        ID_DCANCEL : DlgRes := 2;
        ID_CHKEYS :
          Begin
            S := ToolPath('ZEROCODE.EXE');
            If S = '' Then ShowMsg(L2('ZEROCODE.EXE est introuvable.', 'ZEROCODE.EXE was not found.'), PRODUCT, MB_OK Or MB_WARNING)
            Else StartDetached(S, '', '');
          End;
      End;
    WM_CHAR :
      If KeyDown(Mp1) And (Hi16(Mp2) = VK_ESC) Then
      Begin
        DlgRes := 2;
        ChSetProc := 1;
      End
      Else ChSetProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
    WM_CLOSE : DlgRes := 2;
  Else
    ChSetProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

Procedure ChatSettingsDialog;
Var Fr, Cl, R, K, M : LongInt; V : Array[0..15] Of String; Att : Boolean;
Begin
  If TestMode Then Exit;
  Fr := OpenBox('VSCCHSET', L2('Param'#138'tres du clavardage', 'Chat Settings') + ' - ' + PRODUCT, 600, 346, Cl);
  If Fr = 0 Then Exit;
  R := DlgWait;
  M := ChatMode; Att := ChatAttach;
  If R = 1 Then
  Begin
    For K := 0 To 15 Do V[K] := Trim(EfText(ChSetH[K]));
    For K := 0 To 2 Do
      If WinSendMsg(ChSetR[K], BM_QUERYCHECK, 0, 0) <> 0 Then M := K;
    Att := WinSendMsg(ChSetR[3], BM_QUERYCHECK, 0, 0) <> 0;
  End;
  KillBox(Fr);
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
  If R <> 1 Then Exit;
  For K := 0 To CHATN - 1 Do
  Begin
    If V[K * 4] <> '' Then Chats[K].Name := Copy(V[K * 4], 1, 24);
    If LowStr(V[K * 4 + 1]) <> LowStr(Chats[K].Prov) Then Chats[K].Shown := '';
    Chats[K].Prov := Copy(LowStr(V[K * 4 + 1]), 1, 16);
    Chats[K].Model := Copy(V[K * 4 + 2], 1, 60);
    Chats[K].Url := Copy(V[K * 4 + 3], 1, 120);
    ChSaveTab(K);
  End;
  ChatAttach := Att;
  UserSet('zerocode.attachActiveFile', 4, BoolS(Att));
  ChatSetMode(M);
  ChReadZcIni;
  ChatSyncMenu;
  UpdateMenus;
  Redraw;
End;

{ ==================================================================== }
{ Barre d'etat : clic sur un champ                                       }
{ ==================================================================== }

Procedure PickLang;
Var K : LongInt;
Begin
  NQiBase := 0;
  For K := 0 To NLANG - 1 Do QiBaseAdd(LangName[K], '(' + LangId[K] + ')', K, 0);
  QiPick(QM_LANG, L2('S'#130'lectionner le mode de langage', 'Select Language Mode'), L2('Mode de langage', 'Language Mode'));
End;

Procedure PickEol;
Begin
  NQiBase := 0;
  QiBaseAdd('LF', '\n (Unix)', EL_LF, 0);
  QiBaseAdd('CRLF', '\r\n (OS/2, DOS, Windows)', EL_CRLF, 0);
  QiPick(QM_EOL, L2('S'#130'lectionner la s'#130'quence de fin de ligne', 'Select End of Line Sequence'), '');
End;

Procedure PickEnc(Save : Boolean);
Begin
  NQiBase := 0;
  QiBaseAdd('UTF-8', 'utf8', EN_UTF8, 0);
  QiBaseAdd(L2('UTF-8 avec BOM', 'UTF-8 with BOM'), 'utf8bom', EN_UTF8BOM, 0);
  QiBaseAdd(L2('IBM850 (Europe de l''Ouest, OS/2)', 'IBM850 (Western European, OS/2)'), 'cp850', EN_CP850, 0);
  If Save Then QiPick(QM_ENCSAVE, L2('S'#130'lectionner l''encodage du fichier '#133' enregistrer', 'Select File Encoding to Save with'), '')
  Else QiPick(QM_ENC, L2('S'#130'lectionner l''encodage du fichier '#133' rouvrir', 'Select File Encoding to Reopen with'), '');
End;

Procedure PickIndent;
Begin
  NQiBase := 0;
  QiBaseAdd(L2('Mettre en retrait avec des espaces', 'Indent Using Spaces'), '', 1, 0);
  QiBaseAdd(L2('Mettre en retrait avec des tabulations', 'Indent Using Tabs'), '', 2, 0);
  QiBaseAdd(L2('Taille des tabulations : 2', 'Tab Size: 2'), '', 12, 0);
  QiBaseAdd(L2('Taille des tabulations : 4', 'Tab Size: 4'), '', 14, 0);
  QiBaseAdd(L2('Taille des tabulations : 8', 'Tab Size: 8'), '', 18, 0);
  QiPick(QM_INDENT, L2('S'#130'lectionner une action', 'Select Action'), '');
End;

Procedure PickTask(Build : Boolean);
Var K : LongInt;
Begin
  If NTasks = 0 Then
  Begin
    NQiBase := 0;
    QiBaseAdd(L2('Configurer la t'#131'che de g'#130'n'#130'ration par d'#130'faut...', 'Configure Default Build Task...'), 'tasks.json', -1, 0);
    QiPick(QM_TASK, L2('Aucune t'#131'che '#133' ex'#130'cuter', 'No task to run found'), '');
    Exit;
  End;
  NQiBase := 0;
  For K := 0 To NTasks - 1 Do
    If Not Build Or (Tasks[K].Group = 'build') Then
      If Tasks[K].IsDef Then QiBaseAdd(Tasks[K].Lbl, 'build (' + L2('par d'#130'faut', 'default') + ')', K, 0)
      Else QiBaseAdd(Tasks[K].Lbl, Tasks[K].Group, K, 0);
  If NQiBase = 0 Then
    For K := 0 To NTasks - 1 Do QiBaseAdd(Tasks[K].Lbl, Tasks[K].Group, K, 0);
  QiPick(QM_TASK, L2('S'#130'lectionner la t'#131'che '#133' ex'#130'cuter', 'Select the task to run'), '');
End;

Procedure PickTerm;
Var K : LongInt;
Begin
  NQiBase := 0;
  For K := 0 To MAXTERM - 1 Do
    If Terms[K].Used Then QiBaseAdd(TermName(K), Terms[K].Dir, K, 0);
  QiBaseAdd(L2('Nouveau terminal', 'New Terminal'), '', -1, 0);
  QiPick(QM_TERM, L2('S'#130'lectionner le terminal', 'Select Terminal'), '');
End;

Procedure PickRecent;
Var K : LongInt;
Begin
  NQiBase := 0;
  For K := 1 To MAXREC Do
    If RecDirs[K] <> '' Then QiBaseAdd(NameOf(Copy(RecDirs[K], 1, Length(RecDirs[K]) - Ord(RecDirs[K][Length(RecDirs[K])] = '\'))), RecDirs[K], K, 1);
  For K := 1 To MAXREC Do
    If RecFiles[K] <> '' Then QiBaseAdd(NameOf(RecFiles[K]), DirOf(RecFiles[K]), K, 0);
  QiPick(QM_RECENT, L2('S'#130'lectionner '#133' ouvrir', 'Select to open'), L2('dossiers et fichiers r'#130'cents', 'recent folders and files'));
End;

Procedure PickGitMenu;
Begin
  NQiBase := 0;
  QiBaseAdd(L2('Valider', 'Commit'), 'commit', CM_GITCOMMIT, 0);
  QiBaseAdd(L2('Tirer (pull)', 'Pull'), 'pull', CM_GITPULL, 0);
  QiBaseAdd(L2('Envoyer (push)', 'Push'), 'push', CM_GITPUSH, 0);
  QiBaseAdd(L2('R'#130'cup'#130'rer (fetch)', 'Fetch'), 'fetch', CM_GITFETCH, 0);
  QiBaseAdd(L2('Synchroniser', 'Sync'), 'pull + push', CM_GITSYNC, 0);
  QiBaseAdd(L2('Cr'#130'er une branche...', 'Create Branch...'), 'checkout -b', CM_GITBRANCH, 0);
  QiBaseAdd(L2('Extraire vers...', 'Checkout to...'), 'checkout', CM_GITCHECKOUT, 0);
  QiBaseAdd(L2('Fusionner la branche...', 'Merge Branch...'), 'merge', CM_GITMERGE, 0);
  QiBaseAdd(L2('Remiser (stash)', 'Stash'), 'stash', CM_GITSTASH, 0);
  QiBaseAdd(L2('Appliquer la derni'#138're remise', 'Pop Latest Stash'), 'stash pop', CM_GITSTASHPOP, 0);
  QiBaseAdd(L2('Indexer toutes les modifications', 'Stage All Changes'), 'add -A', CM_GITSTAGEALL, 0);
  QiBaseAdd(L2('Annuler l''indexation de tout', 'Unstage All Changes'), 'reset', CM_GITUNSTAGEALL, 0);
  QiBaseAdd(L2('Afficher l''historique', 'View History'), 'log', CM_GITLOG, 0);
  QiBaseAdd(L2('Cloner un d'#130'p'#147't...', 'Clone Repository...'), 'clone', CM_GITCLONE, 0);
  QiBaseAdd(L2('Initialiser le d'#130'p'#147't', 'Initialize Repository'), 'init', CM_GITINIT, 0);
  QiBaseAdd(L2('Afficher la sortie Git', 'Show Git Output'), '', CM_VTERMINAL, 0);
  QiPick(QM_GITMENU, L2('Contr'#147'le de code source', 'Source Control'), '');
End;

Procedure DoCmd(Id : LongInt); Forward;

Procedure QiAccept;
Var I, D, D2, W, L, C, K, P : LongInt; S, Q : String;
Begin
  S := QiField.S;
  I := QiSel;
  If (QiEff <> QM_LINE) And (QiMode <> QM_INPUT) And ((I < 0) Or (I >= QiN)) Then Exit;
  If (I >= 0) And (I < QiN) Then
  Begin
    D := QiItems[I].Data;
    D2 := QiItems[I].Data2;
  End
  Else Begin D := 0; D2 := 0; End;
  K := QiEff;
  QiOn := False;
  W := ActEdit;
  If (QiMode = QM_FILES) And (S <> '') And (S[1] = '?') Then
  Begin
    Case D Of
      1 : QiOpen(QM_FILES, '', '', '');
      2 : QiOpen(QM_FILES, '', '', '>');
      3 : QiOpen(QM_FILES, '', '', ':');
      4 : QiOpen(QM_FILES, '', '', '@');
    End;
    Exit;
  End;
  Case K Of
    QM_FILES :
      Begin
        If D < 0 Then W := OpenFileIn(CurGrp, RecFiles[-D], False, False)
        Else W := OpenFileIn(CurGrp, WFiles[D], False, False);
        { fichier:ligne:colonne }
        Q := QiQuery;
        P := Pos(':', Copy(Q, 3, 255));
        If (W >= 0) And (P > 0) Then
        Begin
          Q := Copy(Q, P + 3, 255);
          P := Pos(':', Q);
          If P > 0 Then
          Begin
            L := StrToInt(Copy(Q, 1, P - 1), 1); C := StrToInt(Copy(Q, P + 1, 9), 1);
          End
          Else Begin L := StrToInt(Q, 1); C := 1; End;
          GotoLineCol(W, L - 1, C - 1);
        End;
        Focus := FA_EDITOR;
      End;
    QM_CMDS :
      Begin
        Redraw;
        DoCmd(CmdId[D]);
        Exit;
      End;
    QM_LINE :
      If W >= 0 Then
      Begin
        Q := Trim(QiQuery);
        P := Pos(':', Q);
        If P = 0 Then P := Pos(',', Q);
        If P > 0 Then
        Begin
          L := StrToInt(Trim(Copy(Q, 1, P - 1)), 0); C := StrToInt(Trim(Copy(Q, P + 1, 9)), 1);
        End
        Else Begin L := StrToInt(Q, 0); C := 1; End;
        If L < 0 Then L := Docs[W].NLines + L + 1;
        If L >= 1 Then
        Begin
          NavPush(Docs[W].FileName, Docs[W].CY);
          GotoLineCol(W, L - 1, C - 1);
        End;
        Focus := FA_EDITOR;
      End;
    QM_SYMS :
      If (W >= 0) And (D >= 0) And (D < NSyms) Then
      Begin
        NavPush(Docs[W].FileName, Docs[W].CY);
        GotoLineCol(W, Syms[D].Line, -1);
        Focus := FA_EDITOR;
      End;
    QM_LANG :
      If W >= 0 Then
      Begin
        Docs[W].Lang := D;
        Docs[W].LangLocked := True;
        Docs[W].StValid := 0;
        Inc(EditSeq);
      End;
    QM_EOL :
      If W >= 0 Then
      Begin
        If Docs[W].Eol <> D Then
        Begin
          Docs[W].Eol := D;
          Docs[W].Modified := True;
        End;
      End;
    QM_ENC :
      If (W >= 0) And (Docs[W].FileName <> '') Then
      Begin
        If Docs[W].Modified Then
          If AskBox(L2('Le fichier est modifi'#130' ; rouvrir sans enregistrer ?', 'The file is dirty; reopen without saving?'), PRODUCT, MB_YESNO Or MB_WARNING) <> MBID_YES Then
          Begin
            Redraw;
            Exit;
          End;
        UndoOff := True;
        While Docs[W].NLines > 0 Do DocDel(W, Docs[W].NLines - 1);
        UndoOff := False;
        LoadForce := D;
        If LoadFile(W, Docs[W].FileName) Then ;
        LoadForce := -1;
        UndoFree(W);
        UndoAlloc(W);
        UndoMarkSaved(W);
        ClampCursor(W);
        Inc(EditSeq);
      End;
    QM_ENCSAVE :
      If W >= 0 Then
      Begin
        Docs[W].Enc := D;
        Docs[W].Modified := True;
        If Docs[W].FileName <> '' Then If SaveDoc(W) Then ;
      End;
    QM_INDENT :
      If W >= 0 Then
      Begin
        If D = 1 Then Docs[W].UseTabs := False
        Else If D = 2 Then Docs[W].UseTabs := True
        Else Docs[W].TabSz := D - 10;
        Docs[W].Modified := True;
      End;
    QM_BRANCH :
      Begin
        If D = -1 Then QiInput(QI_BRANCH, L2('Nom de la branche', 'Branch name'), L2('Entrez le nom de la nouvelle branche', 'Please provide a new branch name'), '')
        Else GitCmd('checkout ' + Quote(Branches[D]));
      End;
    QM_MERGEBR : GitCmd('merge ' + Quote(Branches[D]));
    QM_TASK :
      If D < 0 Then DoCmd(CM_CONFBUILD) Else RunTask(D);
    QM_LAUNCH :
      Begin
        { la configuration choisie devient la premiere }
        If (D > 0) And (D < NLaunches) Then
        Begin
          Launches[MAXLAUNCH - 1] := Launches[0];
          Launches[0] := Launches[D];
          Launches[D] := Launches[MAXLAUNCH - 1];
        End;
        RunActive(True);
      End;
    QM_TERM :
      Begin
        If D < 0 Then NewTermIn('') Else CurTerm := D;
        PanelOn := True; PanTab := PN_TERMINAL; Focus := FA_PANEL;
      End;
    QM_RECENT :
      If D2 = 1 Then
      Begin
        If QueryQuit Then
          If CloseAll(False) Then
          Begin
            S := RecDirs[D];
            If UpStr(ExtOf(S)) = '.CODE-WORKSPACE' Then
            Begin
              If OpenWorkspace(S) Then ;
            End
            Else If IsDir(S) Then OpenFolder(S)
            Else ShowMsg(L2('Dossier introuvable : ', 'Folder not found: ') + S, PRODUCT, MB_OK Or MB_WARNING);
          End;
      End
      Else If OpenFile(RecFiles[D]) >= 0 Then Focus := FA_EDITOR;
    QM_GITMENU : DoCmd(D);
    QM_CHATHIST : ChatOpenSession(D);
    QM_CHATSVC : ChatSetService(D);
    QM_CHATMODEL :
      If D = -2 Then QiInput(QI_CHATMODEL, L2('Nom du mod^gle', 'Model name'), L2('ex. qwen2.5-coder, llama3', 'e.g. qwen2.5-coder, llama3'), Chats[MaxI(0, MinI(CHATN - 1, ChPickTab))].Model)
      Else If D = -1 Then ChatSetModel('')
      Else If (D >= 0) And (D < ChModNb) Then ChatSetModel(ChModName[D]);
    QM_CHATMODE : ChatSetMode(D);
    QM_INPUT :
      If QiInputId = QI_CHATMODEL Then ChatSetModel(S)
      Else InputDone(QiInputId, S);
  End;
  NQiBase := 0;
  UpdateTitle;
  Redraw;
End;

{ ==================================================================== }
{ Execution des commandes                                                }
{ ==================================================================== }

Procedure ZoomBy(D : LongInt);
Begin
  SetZoom := MaxI(-1, MinI(3, SetZoom + D));
  If D = 0 Then SetZoom := 0;
  ApplyZoom;
  IniSave;
  Redraw;
End;

Procedure SetFull(On : Boolean);
Var Sw, Sh : LongInt; P : Array[0..8] Of LongInt;
Begin
  If TestMode Or (On = FullOn) Then Exit;
  If On Then
  Begin
    FillChar(P, SizeOf(P), 0);
    Dummy := WinQueryWindowPos(Frame, LongInt(@P));
    { SWP : fl, cy, cx, y, x }
    SaveWinX := P[4]; SaveWinY := P[3]; SaveWinW := P[2]; SaveWinH := P[1];
    Sw := WinQuerySysValue(HWND_DESKTOP, 20); Sh := WinQuerySysValue(HWND_DESKTOP, 21);
    Dummy := WinSetWindowPos(Frame, HWND_TOP, -4, -4, Sw + 8, Sh + 8 + 20, SWP_SIZE Or SWP_MOVE Or SWP_ZORDER);
  End
  Else If (SaveWinW > 100) And (SaveWinH > 100) Then
    Dummy := WinSetWindowPos(Frame, HWND_TOP, SaveWinX, SaveWinY, SaveWinW, SaveWinH, SWP_SIZE Or SWP_MOVE Or SWP_ZORDER);
  FullOn := On;
  UpdateMenus;
End;

Procedure CopyPath(Rel : Boolean);
Var N : String; W : LongInt;
Begin
  N := '';
  If Focus = FA_SIDE Then
  Begin
    W := ExplTargetNode;
    If W >= 0 Then N := NodePath(W);
  End;
  If N = '' Then
  Begin
    W := ActDoc;
    If W >= 0 Then N := Docs[W].FileName;
  End;
  If N = '' Then Exit;
  If Rel Then N := Replace(RelPath(N), '/', '\');
  ClipText(N);
  StatusMsg := L2('Copi'#130' : ', 'Copied: ') + N;
End;

Function TargetFile : String;
Var N, W : LongInt;
Begin
  TargetFile := '';
  If (Focus = FA_SIDE) And (SideView = VW_EXPLORER) Then
  Begin
    N := ExplTargetNode;
    If N >= 0 Then
    Begin
      TargetFile := NodePath(N);
      Exit;
    End;
  End;
  W := ActDoc;
  If (W >= 0) And (Docs[W].FileName <> '') Then TargetFile := Docs[W].FileName;
End;

Procedure GitNeedsCheck;
Begin
  If Not ScmChecked Then ScmRefresh;
End;

{ Valider : sans identite, la demander d'abord (git config --global) }
Procedure GitCommitAsk;
Begin
  If (Trim(ScmMsg.S) <> '') And GitFound And (ScmRoot <> '') And Not GitIdentOk Then
  Begin
    PendCommit := ScmMsg.S;
    QiInput(QI_GITNAME, L2('Git ne conna'#140't pas l''auteur : nom (user.name)', 'Git does not know the author: name (user.name)'),
            L2('Votre nom', 'Your Name'), '');
    Exit;
  End;
  GitCommit;
End;

Procedure DoCmd(Id : LongInt);
Var W, K, G, T, X : LongInt; N, S : String; Sel : Boolean;
Begin
  W := ActEdit;
  StatusMsg := '';
  If (W >= 0) And (Id <> CM_UNDO) And (Id <> CM_REDO) Then UndoBegin(W, False);
  If (Id >= CM_RECF0) And (Id < CM_RECF0 + MAXREC) Then
  Begin
    If OpenFile(RecFiles[Id - CM_RECF0 + 1]) >= 0 Then Focus := FA_EDITOR;
    Redraw;
    Exit;
  End;
  If (Id >= CM_RECD0) And (Id < CM_RECD0 + MAXREC) Then
  Begin
    N := RecDirs[Id - CM_RECD0 + 1];
    If N = '' Then Exit;
    If QueryQuit Then
      If CloseAll(False) Then
      Begin
        If UpStr(ExtOf(N)) = '.CODE-WORKSPACE' Then
        Begin
          If OpenWorkspace(N) Then ;
        End
        Else If IsDir(N) Then OpenFolder(N)
        Else ShowMsg(L2('Dossier introuvable : ', 'Folder not found: ') + N, PRODUCT, MB_OK Or MB_WARNING);
      End;
    Redraw;
    Exit;
  End;
  Case Id Of
    { ---- Fichier ---- }
    CM_NEWFILE :
      Begin
        If NewUntitled(CurGrp) >= 0 Then Focus := FA_EDITOR;
      End;
    CM_NEWWIN : StartDetached(SelfExe, '--new-window', WorkDir);
    CM_OPENFILE :
      Begin
        If W >= 0 Then N := DirOf(Docs[W].FileName) Else If NRoots > 0 Then N := Roots[0] Else N := WorkDir;
        N := FileDialog(FD_OPEN, L2('Ouvrir un fichier', 'Open File'), N, '', '*.*');
        If N <> '' Then
        Begin
          If UpStr(ExtOf(N)) = '.CODE-WORKSPACE' Then
          Begin
            If QueryQuit And CloseAll(False) Then If OpenWorkspace(N) Then ;
          End
          Else If OpenFile(N) >= 0 Then Focus := FA_EDITOR;
        End;
      End;
    CM_OPENFOLDER : OpenFolderAsk;
    CM_OPENWS :
      Begin
        N := FileDialog(FD_WS, L2('Ouvrir un espace de travail', 'Open Workspace'), WorkDir, '', '*.code-workspace;*.CWS');
        If N <> '' Then If QueryQuit And CloseAll(False) Then If OpenWorkspace(N) Then ;
      End;
    CM_RECENT : PickRecent;
    CM_CLEARRECENT :
      Begin
        For K := 1 To MAXREC Do Begin RecFiles[K] := ''; RecDirs[K] := ''; End;
        IniSave;
        UpdateMenus;
      End;
    CM_ADDFOLDER :
      Begin
        N := FileDialog(FD_FOLDER, L2('Ajouter un dossier '#133' l''espace de travail', 'Add Folder to Workspace'), WorkDir, '', '');
        If N <> '' Then
        Begin
          AddRoot(N, '');
          WorkspaceChanged;
        End;
      End;
    CM_SAVEWSAS :
      If NRoots > 0 Then
      Begin
        N := FileDialog(FD_WSSAVE, L2('Enregistrer l''espace de travail', 'Save Workspace'), Roots[0], RootName[0] + '.code-workspace', '*.code-workspace;*.CWS');
        If N <> '' Then
        Begin
          If SaveWorkspace(N) Then
          Begin
            WsFile := FullPath(N);
            AddRecentDir(WsFile);
            StatusMsg := L2('Espace de travail enregistr'#130' : ', 'Workspace saved: ') + N;
          End
          Else ShowMsg(L2('Impossible d'''#130'crire ', 'Cannot write ') + N, PRODUCT, MB_OK Or MB_ERROR);
        End;
      End;
    CM_SAVE : If W >= 0 Then If SaveDoc(W) Then ;
    CM_SAVEAS : If W >= 0 Then If SaveDocAs(W) Then ;
    CM_SAVEALL : SaveAll;
    CM_AUTOSAVE :
      Begin
        SetAutoSave := Not SetAutoSave;
        If SetAutoSave Then SetAutoSaveMode := 'afterDelay' Else SetAutoSaveMode := 'off';
        UserSet('files.autoSave', 2, SetAutoSaveMode);
      End;
    CM_PREFS : SettingsDialog;
    CM_SETJSON : OpenSettingsJson(True);
    CM_WSSETJSON : OpenSettingsJson(False);
    CM_REVERT :
      If (W >= 0) And (Docs[W].FileName <> '') And FileExists(Docs[W].FileName) Then
      Begin
        UndoOff := True;
        While Docs[W].NLines > 0 Do DocDel(W, Docs[W].NLines - 1);
        UndoOff := False;
        If LoadFile(W, Docs[W].FileName) Then ;
        UndoFree(W); UndoAlloc(W); UndoMarkSaved(W);
        ClampCursor(W);
        Inc(EditSeq);
      End;
    CM_CLOSEEDITOR : If GrpN[CurGrp] > 0 Then If CloseTab(CurGrp, GrpAct[CurGrp], True) Then ;
    CM_CLOSEFOLDER : CloseFolder;
    CM_CLOSEWIN, CM_EXIT : Dummy := WinPostMsg(Client, WM_CLOSE, 0, 0);
    CM_REOPEN :
      If NClosed > 0 Then
      Begin
        N := ClosedN[0];
        For K := 0 To 8 Do ClosedN[K] := ClosedN[K + 1];
        Dec(NClosed);
        If OpenFile(N) >= 0 Then Focus := FA_EDITOR;
      End;
    { ---- Edition ---- }
    CM_UNDO : If W >= 0 Then Begin If UndoStep(W, False) Then ShowCursor(W); End;
    CM_REDO : If W >= 0 Then Begin If UndoStep(W, True) Then ShowCursor(W); End;
    CM_CUT : If (W >= 0) And CanEdit(W) Then CutSel(W);
    CM_COPY : If W >= 0 Then CopySel(W);
    CM_PASTE :
      If (Focus = FA_CHAT) And ChatOn Then ChPaste(ChatTab)
      Else If (W >= 0) And CanEdit(W) Then Paste(W);
    CM_FIND, CM_REPLACE :
      If W >= 0 Then
      Begin
        FindOn := True;
        ReplOn := Id = CM_REPLACE;
        S := '';
        If HasSel(W) And SelText(W) And (ClipN < 200) Then
        Begin
          S := '';
          For K := 0 To ClipN - 1 Do
            If (ClipBuf[K] <> 13) And (ClipBuf[K] <> 10) Then S := S + Chr(ClipBuf[K]) Else Break;
        End
        Else If Not HasSel(W) Then S := WordAt(W, False);
        If S <> '' Then FindStr := S;
        FindField.S := FindStr; FindField.Cur := Length(FindStr);
        ReplField.S := ReplStr; ReplField.Cur := Length(ReplStr);
        FindFocus := 0;
        If ReplOn And (S <> '') Then FindFocus := 1;
        FindCount(W);
        Focus := FA_EDITOR;
      End;
    CM_FINDNEXT, CM_FINDPREV :
      If (W >= 0) And (FindStr <> '') Then
      Begin
        If Not FindNextIn(W, Id = CM_FINDPREV) Then StatusMsg := L2('Aucun r'#130'sultat', 'No results');
        FindCount(W);
      End;
    CM_FINDFILES, CM_REPLFILES :
      Begin
        If (W >= 0) And HasSel(W) And SelText(W) And (ClipN < 200) Then
        Begin
          S := '';
          For K := 0 To ClipN - 1 Do
            If (ClipBuf[K] <> 13) And (ClipBuf[K] <> 10) Then S := S + Chr(ClipBuf[K]) Else Break;
          If S <> '' Then Begin SFind.S := S; SFind.Cur := Length(S); End;
        End;
        SReplOn := (Id = CM_REPLFILES) Or SReplOn;
        SideOn := True; SideView := VW_SEARCH; Focus := FA_SIDE;
        If Id = CM_REPLFILES Then SFieldFocus := 1 Else SFieldFocus := 0;
      End;
    CM_TOGCOMMENT : If (W >= 0) And CanEdit(W) Then ToggleComment(W);
    CM_BLKCOMMENT : If (W >= 0) And CanEdit(W) Then BlockComment(W);
    { ---- Selection ---- }
    CM_SELALL : If W >= 0 Then SelectAll(W);
    CM_SELLINE :
      If W >= 0 Then
      Begin
        If HasSel(W) Then
        Begin
          { etendre d'une ligne }
          SelLines(W, G, T);
          SelectLines(W, G, MinI(Docs[W].NLines - 1, T + 1));
        End
        Else SelectLines(W, Docs[W].CY, Docs[W].CY);
        ShowCursor(W);
      End;
    CM_COPYUP, CM_COPYDOWN : If (W >= 0) And CanEdit(W) Then MoveLines(W, 2 * Ord(Id = CM_COPYDOWN) - 1, True);
    CM_MOVEUP, CM_MOVEDOWN : If (W >= 0) And CanEdit(W) Then MoveLines(W, 2 * Ord(Id = CM_MOVEDOWN) - 1, False);
    CM_ADDNEXT :
      If W >= 0 Then
      Begin
        { un seul curseur : selectionner le mot, puis l'occurrence suivante }
        If Not HasSel(W) Then
        Begin
          SelectWord(W);
          If HasSel(W) And SelText(W) Then
          Begin
            S := '';
            For K := 0 To ClipN - 1 Do S := S + Chr(ClipBuf[K]);
            FindStr := S; FCase := True; FWord := True; FRegex := False;
          End;
        End
        Else
        Begin
          If SelText(W) And (ClipN < 200) Then
          Begin
            S := '';
            For K := 0 To ClipN - 1 Do S := S + Chr(ClipBuf[K]);
            If S <> FindStr Then Begin FindStr := S; FWord := False; FCase := True; FRegex := False; End;
          End;
          If Not FindNextIn(W, False) Then StatusMsg := L2('Aucune autre occurrence', 'No more occurrences');
        End;
      End;
    CM_DELLINE : If (W >= 0) And CanEdit(W) Then DeleteLines(W);
    CM_INSBELOW, CM_INSABOVE : If (W >= 0) And CanEdit(W) Then InsertLineNear(W, Id = CM_INSABOVE);
    CM_INDENT, CM_OUTDENT : If (W >= 0) And CanEdit(W) Then IndentBlock(W, 2 * Ord(Id = CM_INDENT) - 1);
    CM_INSMODE : InsMode := Not InsMode;
    { ---- Affichage ---- }
    CM_PALETTE : QiOpen(QM_FILES, '', '', '>');
    CM_VEXPLORER : ShowSide(VW_EXPLORER);
    CM_VSEARCH : ShowSide(VW_SEARCH);
    CM_VSCM : ShowSide(VW_SCM);
    CM_VRUN : ShowSide(VW_RUN);
    CM_VEXT : ShowSide(VW_EXT);
    CM_VPROBLEMS : ShowPanel(PN_PROBLEMS);
    CM_VOUTPUT : ShowPanel(PN_OUTPUT);
    CM_VTERMINAL : ToggleTerminal;
    CM_TOGSIDE :
      Begin
        SideOn := Not SideOn;
        If Not SideOn And (Focus = FA_SIDE) Then Focus := FA_EDITOR;
      End;
    CM_TOGPANEL :
      Begin
        PanelOn := Not PanelOn;
        If Not PanelOn And (Focus = FA_PANEL) Then Focus := FA_EDITOR;
      End;
    CM_TOGSTATUS : StatusOn := Not StatusOn;
    CM_TOGACT : ActOn := Not ActOn;
    CM_MAXPANEL : Begin PanelOn := True; PanelMax := Not PanelMax; End;
    CM_MINIMAP :
      Begin
        MiniOn := Not MiniOn;
        UserSet('editor.minimap.enabled', 4, BoolS(MiniOn));
        IniSave;
      End;
    CM_WRAP :
      Begin
        SetWordWrap := Not SetWordWrap;
        If SetWordWrap Then
        Begin
          UserSet('editor.wordWrap', 2, 'on');
          For K := 0 To MAXDOC - 1 Do If Docs[K].Used Then Docs[K].LeftC := 0;
        End
        Else UserSet('editor.wordWrap', 2, 'off');
      End;
    CM_RENDERWS :
      Begin
        SetRenderWs := Not SetRenderWs;
        If SetRenderWs Then UserSet('editor.renderWhitespace', 2, 'all') Else UserSet('editor.renderWhitespace', 2, 'none');
      End;
    CM_LINENUMS :
      Begin
        SetLineNumbers := Not SetLineNumbers;
        If SetLineNumbers Then UserSet('editor.lineNumbers', 2, 'on') Else UserSet('editor.lineNumbers', 2, 'off');
      End;
    CM_DIFFINLINE :
      Begin
        DiffInline := Not DiffInline;
        IniSave;
      End;
    CM_ZOOMIN : ZoomBy(1);
    CM_ZOOMOUT : ZoomBy(-1);
    CM_ZOOMRESET : ZoomBy(0);
    CM_FULLSCREEN : SetFull(Not FullOn);
    CM_ZEN :
      Begin
        ZenOn := Not ZenOn;
        SideOn := Not ZenOn; PanelOn := False; ActOn := Not ZenOn; StatusOn := Not ZenOn;
        SetFull(ZenOn);
        Focus := FA_EDITOR;
      End;
    CM_SPLIT, CM_SPLITDOWN :
      Begin
        If Id = CM_SPLITDOWN Then SplitDir := 1 Else SplitDir := 0;
        X := ActDoc;
        If NGroups = 1 Then
        Begin
          NGroups := 2;
          GrpN[1] := 0; GrpAct[1] := -1; GrpScroll[1] := 0;
          If X >= 0 Then ShowDoc(1, X, False) Else CurGrp := 1;
        End
        Else
        Begin
          If CurGrp = 0 Then G := 1 Else G := 0;
          If X >= 0 Then ShowDoc(G, X, False);
        End;
        Focus := FA_EDITOR;
      End;
    CM_JOINGROUPS :
      If NGroups = 2 Then
      Begin
        SaveLive;
        For T := 0 To GrpN[1] - 1 Do
          If TabOf(0, GrpTabs[1, T]) < 0 Then
            If GrpN[0] < MAXTAB Then
            Begin
              GrpTabs[0, GrpN[0]] := GrpTabs[1, T];
              GrpView[0, GrpN[0]] := GrpView[1, T];
              GrpPrev[0, GrpN[0]] := False;
              Inc(GrpN[0]);
            End;
        GrpN[1] := 0;
        NGroups := 1;
        CurGrp := 0;
        If GrpAct[0] < 0 Then GrpAct[0] := 0;
        LiveG := -1;
        UseView(0);
      End;
    CM_FOCUS1 : Begin CurGrp := 0; LiveG := -1; UseView(0); Focus := FA_EDITOR; End;
    CM_FOCUS2 :
      Begin
        If NGroups = 1 Then DoCmd(CM_SPLIT)
        Else Begin CurGrp := 1; LiveG := -1; UseView(1); End;
        Focus := FA_EDITOR;
      End;
    { ---- Atteindre ---- }
    CM_BACK, CM_FWD :
      Begin
        If Id = CM_BACK Then
        Begin
          If W >= 0 Then
          Begin
            If NavPos = NNav Then
            Begin
              NavPush(Docs[W].FileName, Docs[W].CY);
              Dec(NavPos);
            End;
          End;
          If NavPos > 0 Then Dec(NavPos);
        End
        Else If NavPos < NNav - 1 Then Inc(NavPos);
        If (NavPos >= 0) And (NavPos < NNav) Then
        Begin
          W := OpenFileIn(CurGrp, NavF[NavPos], False, True);
          If W >= 0 Then GotoLineCol(W, NavL[NavPos], Docs[W].CX);
        End;
      End;
    CM_QUICKOPEN : QiOpen(QM_FILES, '', L2('Rechercher des fichiers par nom (ajouter : pour aller '#133' la ligne, @ pour un symbole, > pour les commandes)',
                         'Search files by name (append : to go to line or @ to go to symbol)'), '');
    CM_GOTOSYM : QiOpen(QM_FILES, '', '', '@');
    CM_GOTOLINE : QiOpen(QM_FILES, '', '', ':');
    CM_GOTODEF :
      If W >= 0 Then
      Begin
        S := WordAt(W, False);
        If S = '' Then Exit;
        ScanSymbols(W);
        For K := 0 To NSyms - 1 Do
          If UpStr(Syms[K].Name) = UpStr(S) Then
          Begin
            NavPush(Docs[W].FileName, Docs[W].CY);
            GotoLineCol(W, Syms[K].Line, -1);
            Redraw;
            Exit;
          End;
        { les autres fichiers ouverts }
        For G := 0 To MAXDOC - 1 Do
          If Docs[G].Used And (Docs[G].Kind = DK_TEXT) And (G <> W) Then
          Begin
            ScanSymbols(G);
            For K := 0 To NSyms - 1 Do
              If UpStr(Syms[K].Name) = UpStr(S) Then
              Begin
                NavPush(Docs[W].FileName, Docs[W].CY);
                ShowDoc(CurGrp, G, False);
                GotoLineCol(G, Syms[K].Line, -1);
                Redraw;
                Exit;
              End;
          End;
        StatusMsg := L2('Aucune d'#130'finition trouv'#130'e pour ''', 'No definition found for ''') + S + '''';
      End;
    CM_GOBRACKET : If W >= 0 Then GoMatch(W);
    CM_NEXTPROB, CM_PREVPROB :
      If NProbs > 0 Then
      Begin
        If Id = CM_NEXTPROB Then ProbSel := (ProbSel + 1) Mod NProbs
        Else If ProbSel <= 0 Then ProbSel := NProbs - 1 Else Dec(ProbSel);
        W := OpenFileIn(CurGrp, Probs[ProbSel].FileName, False, True);
        If W >= 0 Then GotoLineCol(W, Probs[ProbSel].Line - 1, MaxI(0, Probs[ProbSel].Col - 1));
        StatusMsg := Probs[ProbSel].Text;
        PanelOn := True; PanTab := PN_PROBLEMS;
        Focus := FA_EDITOR;
      End;
    CM_NEXTTAB, CM_PREVTAB :
      If GrpN[CurGrp] > 1 Then
      Begin
        If Id = CM_NEXTTAB Then T := (GrpAct[CurGrp] + 1) Mod GrpN[CurGrp]
        Else T := (GrpAct[CurGrp] + GrpN[CurGrp] - 1) Mod GrpN[CurGrp];
        ActivateTab(CurGrp, T);
      End;
    CM_FOLD : If W >= 0 Then FoldCursor(W);
    CM_UNFOLD : If W >= 0 Then UnfoldCursor(W);
    CM_FOLDALL : If W >= 0 Then FoldAll(W, True);
    CM_UNFOLDALL : If W >= 0 Then FoldAll(W, False);
    { ---- Executer ---- }
    CM_RUNNODEBUG : RunActive(False);
    CM_RUNDEBUG :
      Begin
        RunActive(True);
        If NLaunches = 0 Then StatusMsg := L2('Pas de d'#130'bogueur : ex'#130'cution sans d'#130'bogage', 'No debugger: running without debugging');
      End;
    CM_STOP :
      Begin
        NJobs := 0;
        If JobBusy Then TermKillJob(JobCur.Term);
        RunAfterOn := False;
      End;
    CM_OPENLAUNCH, CM_ADDCONFIG :
      If NRoots > 0 Then
      Begin
        N := WsConfFile(Roots[0], 'launch.json', 'LAUNCH.JSN');
        If (N = '') Or (Id = CM_ADDCONFIG) And (N = '') Then
        Begin
          If Not IsDir(Roots[0] + '.vscode') Then Dummy := DosCreateDir(Z(Roots[0] + '.vscode'), 0);
          If IsDir(Roots[0] + '.vscode') And DirWritable(Roots[0] + '.vscode\') Then N := Roots[0] + '.vscode\launch.json'
          Else N := Roots[0] + 'LAUNCH.JSN';
          If Not FileExists(N) Then
          Begin
            Assign(JOutF, N);
            {$I-} Rewrite(JOutF); {$I+}
            If IOResult = 0 Then
            Begin
              WriteLn(JOutF, '{');
              WriteLn(JOutF, '    "version": "0.2.0",');
              WriteLn(JOutF, '    "configurations": [');
              WriteLn(JOutF, '        {');
              WriteLn(JOutF, '            "name": "Lancer le fichier actif",');
              WriteLn(JOutF, '            "type": "os2zero",');
              WriteLn(JOutF, '            "request": "launch",');
              WriteLn(JOutF, '            "program": "${file}",');
              WriteLn(JOutF, '            "args": [],');
              WriteLn(JOutF, '            "cwd": "${fileDirname}"');
              WriteLn(JOutF, '        }');
              WriteLn(JOutF, '    ]');
              WriteLn(JOutF, '}');
              Close(JOutF);
            End;
          End;
          LoadLaunch;
        End;
        If OpenFile(N) >= 0 Then Focus := FA_EDITOR;
      End
      Else ShowMsg(L2('Ouvrez d''abord un dossier.', 'Open a folder first.'), PRODUCT, MB_OK Or MB_INFORMATION);
    CM_RUNLAUNCH :
      Begin
        NQiBase := 0;
        For K := 0 To NLaunches - 1 Do QiBaseAdd(Launches[K].Name, Launches[K].Prog, K, 0);
        If NQiBase = 0 Then RunActive(False)
        Else QiPick(QM_LAUNCH, L2('S'#130'lectionner une configuration', 'Select a configuration'), '');
      End;
    { ---- Terminal ---- }
    CM_NEWTERM : NewTermIn('');
    CM_RUNTASK : PickTask(False);
    CM_RUNBUILD :
      Begin
        K := DefaultBuildTask;
        If K >= 0 Then RunTask(K) Else PickTask(True);
        PanelOn := True; PanTab := PN_TERMINAL;
      End;
    CM_CONFTASKS, CM_CONFBUILD :
      If NRoots > 0 Then
      Begin
        N := TasksN;
        If (N = '') Or (Id = CM_CONFBUILD) And (DefaultBuildTask < 0) Then
        Begin
          If (N <> '') And FileExists(N) Then
          Begin
            If AskBox(NameOf(N) + L2(' existe d'#130'j'#133'. Le remplacer par une t'#131'che de g'#130'n'#130'ration pour le fichier actif ?',
                      ' already exists. Replace it with a build task for the active file?'), PRODUCT, MB_YESNO Or MB_QUERY) = MBID_YES Then
              N := WriteDefaultTasks;
          End
          Else N := WriteDefaultTasks;
          LoadTasks;
        End;
        If N <> '' Then If OpenFile(N) >= 0 Then Focus := FA_EDITOR;
      End
      Else ShowMsg(L2('Ouvrez d''abord un dossier.', 'Open a folder first.'), PRODUCT, MB_OK Or MB_INFORMATION);
    CM_RUNACTIVE :
      If (W >= 0) And (Docs[W].FileName <> '') Then
      Begin
        If Docs[W].Modified Then If Not SaveDoc(W) Then Exit;
        N := Docs[W].FileName;
        If Pos(' ', N) > 0 Then N := '"' + N + '"';
        S := ExtOf(Docs[W].FileName);
        If (S = '.PY') Then N := 'PYTHON3 ' + N
        Else If (S = '.JS') Then N := 'NODE ' + N
        Else If (S = '.REX') Or (S = '.REXX') Then N := 'PMREXX ' + N
        Else If (S = '.BAS') Then N := 'QBASIC /RUN ' + N;
        TermRun(N);
        Focus := FA_PANEL;
      End;
    CM_RUNSEL :
      If (W >= 0) Then
      Begin
        If HasSel(W) Then Sel := SelText(W) Else
        Begin
          ClipN := 0;
          S := GetLine(W, Docs[W].CY);
          For K := 1 To Length(S) Do ClipPut(Ord(S[K]));
          Sel := True;
        End;
        If Sel Then
        Begin
          S := '';
          For K := 0 To ClipN - 1 Do
          Begin
            If ClipBuf[K] = 10 Then
            Begin
              If Trim(S) <> '' Then TermRun(S);
              S := '';
            End
            Else If ClipBuf[K] <> 13 Then If Length(S) < 250 Then S := S + Chr(ClipBuf[K]);
          End;
          If Trim(S) <> '' Then TermRun(S);
        End;
      End;
    CM_CLEARTERM :
      If CurTerm >= 0 Then
      Begin
        TermReset(CurTerm);
        If Terms[CurTerm].Kind = TK_PTY Then PtySend(CurTerm, 'CLS'#13)
        Else If Terms[CurTerm].Kind = TK_SIMPLE Then TermWrite(CurTerm, '[' + AddSlash(Terms[CurTerm].Dir) + '] ');
      End;
    CM_KILLTERM :
      If CurTerm >= 0 Then
      Begin
        CloseTerm(CurTerm);
        If CurTerm < 0 Then
        Begin
          PanelOn := False;
          Focus := FA_EDITOR;
        End;
      End;
    CM_TERMSELECT : PickTerm;
    { ---- Aide ---- }
    CM_WELCOME : OpenWelcome;
    CM_KEYS : KeysDoc;
    CM_CLIHELP : CliHelpDoc;
    CM_SHOWLOG : ShowPanel(PN_OUTPUT);
    CM_ABOUT : AboutBox;
    { ---- Git ---- }
    CM_GITINIT :
      Begin
        If NRoots = 0 Then
        Begin
          ShowMsg(L2('Ouvrez d''abord un dossier.', 'Open a folder first.'), PRODUCT, MB_OK Or MB_INFORMATION);
          Exit;
        End;
        If Not GitFound Then
        Begin
          ShowMsg(L2('GIT.EXE est introuvable.', 'GIT.EXE was not found.'), PRODUCT, MB_OK Or MB_ERROR);
          Exit;
        End;
        JobQueue(GitExe, 'init', Roots[0], JP_GITINIT, TaskTerm('Git'), '> git init', '', False);
        JobPoll;
      End;
    CM_GITCLONE : QiInput(QI_CLONEURL, L2('Cloner un d'#130'p'#147't Git', 'Clone Git Repository'),
                          L2('Indiquez l''adresse (URL) ou le chemin du d'#130'p'#147't', 'Provide repository URL or path'), '');
    CM_GITCOMMIT :
      Begin
        GitNeedsCheck;
        If ScmRoot = '' Then NeedRepo
        Else If Trim(ScmMsg.S) = '' Then
        Begin
          ShowSide(VW_SCM);
          Focus := FA_SIDE;
          StatusMsg := L2('Tapez le message puis Ctrl+Entr'#130'e', 'Type the message then Ctrl+Enter');
        End
        Else GitCommitAsk;
      End;
    CM_GITSTAGEALL : Begin GitNeedsCheck; If ScmRoot = '' Then NeedRepo Else ScmStageAll(True); End;
    CM_GITUNSTAGEALL : Begin GitNeedsCheck; If ScmRoot = '' Then NeedRepo Else ScmStageAll(False); End;
    CM_GITDISCARDALL :
      Begin
        GitNeedsCheck;
        If ScmRoot = '' Then NeedRepo
        Else If AskBox(L2('Voulez-vous vraiment ignorer TOUTES les modifications des fichiers suivis ?', 'Are you sure you want to discard ALL changes in tracked files?'),
                       PRODUCT, MB_YESNO Or MB_WARNING) = MBID_YES Then GitCmd('checkout -- .');
      End;
    CM_GITSTAGEFILE, CM_GITUNSTAGEFILE, CM_GITOPENCHG :
      Begin
        GitNeedsCheck;
        N := TargetFile;
        K := ScmIndexOf(N);
        If K < 0 Then StatusMsg := L2('Aucune modification Git pour ce fichier', 'No Git changes for this file')
        Else If Id = CM_GITSTAGEFILE Then GitStage(K)
        Else If Id = CM_GITUNSTAGEFILE Then GitUnstage(K)
        Else ScmOpenChanges(K, ScmIsStaged(K) And Not ScmIsChanged(K));
      End;
    CM_GITPULL : Begin GitNeedsCheck; If ScmRoot = '' Then NeedRepo Else GitCmd('pull'); End;
    CM_GITPUSH : Begin GitNeedsCheck; If ScmRoot = '' Then NeedRepo Else GitCmd('push'); End;
    CM_GITFETCH : Begin GitNeedsCheck; If ScmRoot = '' Then NeedRepo Else GitCmd('fetch'); End;
    CM_GITSYNC :
      Begin
        GitNeedsCheck;
        If ScmRoot = '' Then NeedRepo
        Else
        Begin
          GitRun('pull', JP_GIT, '');
          GitCmd('push');
        End;
      End;
    CM_GITBRANCH : Begin GitNeedsCheck; If ScmRoot = '' Then NeedRepo Else QiInput(QI_BRANCH, L2('Cr'#130'er une branche', 'Create Branch'), L2('Entrez le nom de la nouvelle branche', 'Please provide a new branch name'), ''); End;
    CM_GITCHECKOUT, CM_GITMERGE :
      Begin
        GitNeedsCheck;
        If ScmRoot = '' Then NeedRepo
        Else If Id = CM_GITCHECKOUT Then GitRun('branch', JP_GITBR, 'checkout')
        Else GitRun('branch', JP_GITBR, 'merge');
      End;
    CM_GITLOG :
      Begin
        GitNeedsCheck;
        If ScmRoot = '' Then NeedRepo Else GitRun('log --oneline -n 30', JP_GIT, '');
        PanelOn := True; PanTab := PN_TERMINAL;
      End;
    CM_GITSTASH : Begin GitNeedsCheck; If ScmRoot = '' Then NeedRepo Else QiInput(QI_STASH, L2('Remiser', 'Stash'), L2('Message (facultatif)', 'Message (optional)'), ''); End;
    CM_GITSTASHPOP : Begin GitNeedsCheck; If ScmRoot = '' Then NeedRepo Else GitCmd('stash pop'); End;
    CM_GITREFRESH : Begin ScmRefresh; ExplReload; End;
    CM_GITMENU : PickGitMenu;
    { ---- Langage, encodage ---- }
    CM_CHANGELANG : If W >= 0 Then PickLang;
    CM_CHANGEEOL : If W >= 0 Then PickEol;
    CM_REOPENENC : If (W >= 0) And (Docs[W].FileName <> '') Then PickEnc(False);
    CM_SAVEENC : If W >= 0 Then PickEnc(True);
    CM_CHANGEINDENT : If W >= 0 Then PickIndent;
    CM_TRIMWS :
      If (W >= 0) And CanEdit(W) Then
      Begin
        UndoBegin(W, False);
        For K := 0 To Docs[W].NLines - 1 Do
        Begin
          S := GetLine(W, K);
          If TrimR(S) <> S Then SetLine(W, K, TrimR(S));
        End;
        ClampCursor(W);
      End;
    CM_COMPARESAVED :
      If (W >= 0) And (Docs[W].FileName <> '') Then
      Begin
        { le document courant enregistre dans un fichier temporaire }
        N := TmpDir + 'VSCCUR.TMP';
        X := Docs[W].Enc; T := Docs[W].Eol; Sel := Docs[W].Modified;
        S := Docs[W].FileName;
        If SaveFile(W, N) Then
        Begin
          Docs[W].Modified := Sel;
          Docs[W].MTime := FileTime(S);
          K := DiffFiles(S, N, NameOf(S) + L2(' (sur le disque) '#26' ', ' (on disk) '#26' ') + NameOf(S));
          If K >= 0 Then
          Begin
            Docs[K].DiffL := Copy(S, 1, 80);
            Docs[K].DiffR := L2('Contenu de l'''#130'diteur', 'Editor contents');
            ShowDoc(CurGrp, K, False);
          End;
        End;
        Dummy := DosDelete(Z(N));
      End;
    CM_SELCOMPARE :
      Begin
        CompareSel := TargetFile;
        If CompareSel <> '' Then StatusMsg := L2('S'#130'lectionn'#130' pour comparer : ', 'Selected for compare: ') + NameOf(CompareSel);
      End;
    CM_COMPAREWITH :
      Begin
        N := TargetFile;
        If (CompareSel = '') Or (N = '') Then StatusMsg := L2('Choisissez d''abord "S'#130'lectionner pour comparer"', 'Use "Select for Compare" first')
        Else
        Begin
          K := DiffFiles(CompareSel, N, '');
          If K >= 0 Then ShowDoc(CurGrp, K, False);
        End;
      End;
    CM_COPYPATH : CopyPath(False);
    CM_COPYRELPATH : CopyPath(True);
    CM_REVEALSIDE :
      If (W >= 0) And (Docs[W].FileName <> '') Then
      Begin
        SideOn := True; SideView := VW_EXPLORER; SecFolder := True;
        If ExplReveal(Docs[W].FileName) Then ;
        Focus := FA_SIDE; ExplFocus := True;
      End;
    CM_REVEALOS :
      Begin
        N := TargetFile;
        If N = '' Then If NRoots > 0 Then N := Roots[0];
        If N <> '' Then
        Begin
          If Not IsDir(N) Then N := DirOf(N);
          S := ToolPath('EXPLORER.EXE');
          If S = '' Then ShowMsg(L2('EXPLORER.EXE (Explorateur OS2-Zero) est introuvable.', 'EXPLORER.EXE (OS2-Zero Explorer) was not found.'), PRODUCT, MB_OK Or MB_WARNING)
          Else StartDetached(S, Quote(N), N);
        End;
      End;
    CM_OPENTERMHERE :
      Begin
        N := TargetFile;
        If (N <> '') And Not IsDir(N) Then N := DirOf(N);
        If N = '' Then N := ExplTargetDir;
        NewTermIn(N);
      End;
    { ---- Explorateur ---- }
    CM_ENEWFILE, CM_ENEWFOLDER :
      If NRoots = 0 Then DoCmd(CM_NEWFILE)
      Else
      Begin
        QiTarget := ExplTargetDir;
        If Id = CM_ENEWFILE Then QiInput(QI_NEWFILE, L2('Nouveau fichier dans ', 'New file in ') + RelPath(QiTarget),
                                         L2('Nom du fichier (a/b.txt cr'#130'e les dossiers)', 'File name (a/b.txt creates folders)'), '')
        Else QiInput(QI_NEWFOLDER, L2('Nouveau dossier dans ', 'New folder in ') + RelPath(QiTarget), L2('Nom du dossier', 'Folder name'), '');
      End;
    CM_ERENAME :
      Begin
        K := ExplTargetNode;
        If (K >= 0) And (Nodes[K].Depth > 0) Then
        Begin
          QiTarget := NodePath(K);
          QiInput(QI_RENAME, L2('Renommer ', 'Rename ') + Nodes[K].Name, L2('Nouveau nom', 'New name'), Nodes[K].Name);
        End;
      End;
    CM_EDELETE : ExplDelete;
    CM_EREFRESH : Begin ExplReload; WFilesOk := False; ScmRefresh; End;
    CM_ECOLLAPSE :
      Begin
        For K := 0 To NNodes - 1 Do If Nodes[K].Depth > 0 Then Nodes[K].Expanded := False;
        VisBuild;
        ExplSel := 0; ExplTop := 0;
      End;
    CM_EOPENSIDE :
      Begin
        K := ExplTargetNode;
        If (K >= 0) And Not Nodes[K].IsDir Then
        Begin
          If NGroups = 1 Then
          Begin
            NGroups := 2; GrpN[1] := 0; GrpAct[1] := -1; GrpScroll[1] := 0; SplitDir := 0;
          End;
          If OpenFileIn(1 - CurGrp, NodePath(K), False, False) >= 0 Then Focus := FA_EDITOR;
        End;
      End;
    CM_EFINDIN :
      Begin
        SIncl.S := RelPath(ExplTargetDir) + '**';
        If (Length(SIncl.S) > 2) And (SIncl.S[1] = '/') Then Delete(SIncl.S, 1, 1);
        SIncl.Cur := Length(SIncl.S);
        SDetails := True;
        SideView := VW_SEARCH; SideOn := True; Focus := FA_SIDE; SFieldFocus := 0;
      End;
    { ---- Onglets ---- }
    CM_TCLOSEOTHERS, CM_TCLOSERIGHT, CM_TCLOSESAVED, CM_TCLOSEALL :
      Begin
        G := CtxG; T := CtxT;
        If (G < 0) Or (G >= NGroups) Then Begin G := CurGrp; T := GrpAct[G]; End;
        If (T < 0) Or (T >= GrpN[G]) Then T := GrpAct[G];
        X := GrpN[G] - 1;
        While X >= 0 Do
        Begin
          If X < GrpN[G] Then
          Begin
            Sel := False;
            Case Id Of
              CM_TCLOSEOTHERS : Sel := X <> T;
              CM_TCLOSERIGHT : Sel := X > T;
              CM_TCLOSESAVED : Sel := Not Docs[GrpTabs[G, X]].Modified;
              CM_TCLOSEALL : Sel := True;
            End;
            If Sel Then
            Begin
              If Not CloseTab(G, X, True) Then Break;
              If G >= NGroups Then Break;
            End;
          End;
          Dec(X);
        End;
        CtxG := -1;
      End;
    CM_TKEEP :
      Begin
        G := CtxG; T := CtxT;
        If (G < 0) Or (G >= NGroups) Then Begin G := CurGrp; T := GrpAct[G]; End;
        If (T >= 0) And (T < GrpN[G]) Then GrpPrev[G, T] := False;
        CtxG := -1;
      End;
    { ---- Controle de code source (menu contextuel) ---- }
    CM_SCMOPEN, CM_SCMSTAGE, CM_SCMUNSTAGE, CM_SCMDISCARD, CM_SCMOPENFILE :
      If (CtxScm >= 0) And (CtxScm < NScmRows) And (ScmRows[CtxScm] >= 0) Then
      Begin
        K := ScmRows[CtxScm];
        Sel := K >= 10000;
        If Sel Then K := K - 10000;
        Case Id Of
          CM_SCMOPEN : ScmOpenChanges(K, Sel);
          CM_SCMSTAGE : GitStage(K);
          CM_SCMUNSTAGE : GitUnstage(K);
          CM_SCMDISCARD : GitDiscard(K);
          CM_SCMOPENFILE : If OpenFile(ScmPathOf(K)) >= 0 Then Focus := FA_EDITOR;
        End;
      End;
    { ---- Chat (clavardage avec ZeroCode) ---- }
    CM_CHATTOG : ChatToggle;
    CM_CHATFOCUS : ChatShow(ChatTab);
    CM_CHATNEW :
      Begin
        If Not ChatOn Then ChatShow(ChatTab);
        ChatNew(ChatTab);
        Focus := FA_CHAT;
      End;
    CM_CHATHIST : ChatHistory;
    CM_CHATTAB1, CM_CHATTAB1 + 1, CM_CHATTAB1 + 2 : ChatShow(Id - CM_CHATTAB1);
    CM_CHATATTACH :
      Begin
        ChatAttach := Not ChatAttach;
        UserSet('zerocode.attachActiveFile', 4, BoolS(ChatAttach));
        If Not ChatOn Then ChatShow(ChatTab);
      End;
    CM_CHATSVC : ChatPickService;
    CM_CHATMODE : ChatPickMode;
    CM_CHATSTOP : ChatStop(ChatTab);
    CM_CHATSEND : ChatSend;
    CM_CHATSET : ChatSettingsDialog;
    CM_CHATKEYS :
      Begin
        N := ToolPath('ZEROCODE.EXE');
        If N = '' Then ShowMsg(L2('ZEROCODE.EXE est introuvable.', 'ZEROCODE.EXE was not found.'), PRODUCT, MB_OK Or MB_WARNING)
        Else StartDetached(N, '', '');
      End;
    CM_CHATMAX :
      Begin
        If Not ChatOn Then ChatShow(ChatTab);
        ChatMax := Not ChatMax;
        IniSave;
      End;
    CM_CHATCLOSE : If ChatOn Then ChatToggle;
  End;
  UpdateTitle;
  UpdateMenus;
  Redraw;
End;

{ ==================================================================== }
{ Fin des travaux (taches, compilation, Git)                             }
{ ==================================================================== }

Const
  JP_GITIDX = 12;

Var
  FindKbd : Boolean;                   { le clavier va au widget Rechercher }

Function FileCopy(A, B : String) : Boolean;
Var FA, FB : File; Got, Put : LongInt;
Begin
  FileCopy := False;
  Assign(FA, A);
  {$I-} Reset(FA, 1); {$I+}
  If IOResult <> 0 Then Exit;
  Assign(FB, B);
  {$I-} Rewrite(FB, 1); {$I+}
  If IOResult <> 0 Then
  Begin
    Close(FA);
    Exit;
  End;
  Repeat
    {$I-} BlockRead(FA, RdBuf, SizeOf(RdBuf), Got); {$I+}
    If IOResult <> 0 Then Got := 0;
    If Got > 0 Then
    Begin
      {$I-} BlockWrite(FB, RdBuf, Got, Put); {$I+}
      If IOResult <> 0 Then Got := 0;
    End;
  Until Got < SizeOf(RdBuf);
  Close(FA); Close(FB);
  FileCopy := IOResult = 0;
End;

{ montrer une comparaison venue de Git }
Procedure ShowGitDiff(A, B, Path, LName, RName, RFile : String);
Var K : LongInt;
Begin
  K := DiffFiles(A, B, NameOf(Replace(Path, '/', '\')) + ' (' + RName + ')');
  If K < 0 Then Exit;
  Docs[K].DiffL := Copy(Path + ' (' + LName + ')', 1, 80);
  Docs[K].DiffR := Copy(Path + ' (' + RName + ')', 1, 80);
  Docs[K].FileName := RFile;
  Docs[K].Lang := LangOfName(RFile);
  ShowDoc(CurGrp, K, True);
  Focus := FA_EDITOR;
End;

Procedure JobDone;
Var E, Wn, K : LongInt; S, P : String; T : LongInt; Ok : Boolean;
Begin
  T := JobCur.Term;
  Ok := (JobExit = 0) And Not JobKilled;
  ProbCounts(E, Wn);
  Case JobCur.Purpose Of
    JP_TASK, JP_RUNCMD, JP_BUILD :
      Begin
        If (T >= 0) And Terms[T].Used Then
        Begin
          TermWriteLn(T, '');
          If JobKilled Then TermWriteLn(T, L2('*  Le processus a '#130't'#130' arr'#136't'#130'.', '*  The process was terminated.'))
          Else If JobExit <> 0 Then
            TermWriteLn(T, L2('*  Processus termin'#130', code de sortie : ', '*  The terminal process terminated with exit code: ') + IStr(JobExit) + '.')
          Else TermWriteLn(T, L2('*  Processus termin'#130' (code de sortie 0).', '*  Terminal process exited (exit code 0).'));
          If NJobs = 0 Then
            TermWriteLn(T, L2('*  Une touche ferme ce terminal (r'#130'utilis'#130' sinon).',
                              '*  Terminal will be reused by tasks, press any key to close it.'));
        End;
        If E + Wn > 0 Then
        Begin
          StatusMsg := IStr(E) + L2(' erreur(s), ', ' error(s), ') + IStr(Wn) + L2(' avertissement(s)', ' warning(s)');
          If E > 0 Then
          Begin
            PanelOn := True;
            PanTab := PN_PROBLEMS;
            ProbSel := 0;
          End;
        End
        Else If Ok Then StatusMsg := L2('Termin'#130' : ', 'Done: ') + JobCur.Lbl;
        If JobCur.Purpose = JP_BUILD Then
        Begin
          If RunAfterOn And Ok And (E = 0) And FileExists(RunAfterExe) Then
          Begin
            RunAfterOn := False;
            StatusMsg := L2('Ex'#130'cution de ', 'Running ') + NameOf(RunAfterExe);
            RunInSession(RunAfterExe, RunAfterArgs, RunAfterDir, NameOf(RunAfterExe), True);
          End
          Else
          Begin
            RunAfterOn := False;
            If Not Ok And (E = 0) Then StatusMsg := L2(''#144'chec de la compilation (code ', 'Build failed (code ') + IStr(JobExit) + ')';
          End;
        End
        Else If (JobCur.Purpose = JP_TASK) And RunAfterOn And (NJobs = 0) Then
        Begin
          RunAfterOn := False;
          If Ok And (E = 0) And FileExists(RunAfterExe) Then RunInSession(RunAfterExe, RunAfterArgs, RunAfterDir, NameOf(RunAfterExe), True);
        End;
        If E + Wn > 0 Then
          For K := 0 To NProbs - 1 Do OutAdd(Probs[K].FileName + '(' + IStr(Probs[K].Line) + ',' + IStr(Probs[K].Col) + ') ' + Probs[K].Text);
      End;
    JP_GIT :
      Begin
        If Not Ok Then
        Begin
          StatusMsg := L2('Git : ', 'Git: ') + Copy(JobCur.Lbl, 3, 60) + L2(' a '#130'chou'#130' (code ', ' failed (code ') + IStr(JobExit) + ')';
          PanelOn := True;
          PanTab := PN_TERMINAL;
          If (T >= 0) Then CurTerm := T;
        End
        Else StatusMsg := 'Git : ' + Copy(JobCur.Lbl, 3, 70);
        OutAdd('[git] ' + Copy(JobCur.Lbl, 3, 100) + ' -> ' + IStr(JobExit));
      End;
    JP_GITST :
      Begin
        ScmParseStatus;
        ExplGitLetters;
      End;
    JP_GITINIT :
      Begin
        If Ok Then StatusMsg := L2('D'#130'p'#147't Git initialis'#130, 'Git repository initialized');
        ScmRefresh;
      End;
    JP_GITBR :
      Begin
        NBranches := 0;
        NQiBase := 0;
        If JobOutOpen Then
        Begin
          While RLine(S, 255) Do
          Begin
            S := TrimR(S);
            If Length(S) < 3 Then Continue;
            P := Trim(Copy(S, 3, 255));
            If Pos(' -> ', P) > 0 Then Continue;
            If NBranches < 40 Then
            Begin
              Branches[NBranches] := Copy(P, 1, 60);
              { GIT.EXE sur un CD (ISO 9660) rend les noms en majuscules }
              If UpStr(P) = UpStr(ScmBranch) Then
              Begin
                P := ScmBranch;
                Branches[NBranches] := P;
              End;
              If (S[1] = '*') Or (P = ScmBranch) Then QiBaseAdd(P, L2('branche actuelle', 'current branch'), NBranches, 0)
              Else QiBaseAdd(P, '', NBranches, 0);
              Inc(NBranches);
            End;
          End;
          RClose;
        End;
        If JobCur.Data = 'merge' Then
          QiPick(QM_MERGEBR, L2('S'#130'lectionner une branche '#133' fusionner dans ', 'Select a branch to merge into ') + ScmBranch, '')
        Else
        Begin
          QiBaseAdd('+ ' + L2('Cr'#130'er une branche...', 'Create new branch...'), '', -1, 0);
          QiPick(QM_BRANCH, L2('S'#130'lectionner une r'#130'f'#130'rence '#133' extraire', 'Select a ref to checkout'), '');
        End;
      End;
    JP_GITSHOW :
      Begin
        { HEAD:chemin ; vide si le fichier est nouveau }
        P := JobCur.Data;
        If Ok Then Ok := FileCopy(JobOutN, TmpDir + 'VSCHEAD.TMP');
        If Not Ok Then
        Begin
          Assign(JobRdF, TmpDir + 'VSCHEAD.TMP');
          {$I-} Rewrite(JobRdF, 1); {$I+}
          If IOResult = 0 Then Close(JobRdF);
        End;
        If PendDiffStaged Then GitRun('show :' + Quote(P), JP_GITIDX, P)
        Else ShowGitDiff(TmpDir + 'VSCHEAD.TMP', ScmRoot + Replace(P, '/', '\'), P, 'HEAD', L2('Arbre de travail', 'Working Tree'),
                         ScmRoot + Replace(P, '/', '\'));
      End;
    JP_GITIDX :
      Begin
        P := JobCur.Data;
        If Ok Then Ok := FileCopy(JobOutN, TmpDir + 'VSCIDX.TMP');
        If Not Ok Then
        Begin
          Assign(JobRdF, TmpDir + 'VSCIDX.TMP');
          {$I-} Rewrite(JobRdF, 1); {$I+}
          If IOResult = 0 Then Close(JobRdF);
        End;
        ShowGitDiff(TmpDir + 'VSCHEAD.TMP', TmpDir + 'VSCIDX.TMP', P, 'HEAD', 'Index', ScmRoot + Replace(P, '/', '\'));
      End;
    JP_SIMPLE :
      If (T >= 0) And Terms[T].Used And (Terms[T].Kind = TK_SIMPLE) Then
        TermWrite(T, '[' + AddSlash(Terms[T].Dir) + '] ');
    JP_CLONE :
      If Ok And IsDir(JobCur.Data) Then
      Begin
        If AskBox(L2('Voulez-vous ouvrir le d'#130'p'#147't clon'#130' ?', 'Would you like to open the cloned repository?') + #10 + JobCur.Data,
                  PRODUCT, MB_YESNO Or MB_QUERY) = MBID_YES Then
          If QueryQuit And CloseAll(False) Then OpenFolder(JobCur.Data);
      End
      Else If Not Ok Then StatusMsg := L2('Le clonage a '#130'chou'#130' (code ', 'Clone failed (code ') + IStr(JobExit) + ')';
  End;
  UpdateMenus;
  Redraw;
End;

{ ==================================================================== }
{ Edition d'un champ (entree rapide, recherche, message Git)             }
{ ==================================================================== }

{ Vrai si la touche a change le texte }
Function FieldKey(Var F : TField; Fl, Vk, KCh : LongInt) : Boolean;
Var Ct : Boolean; Sc : LongInt; P : String;
Begin
  FieldKey := False;
  Ct := (Fl And KC_CTRL) <> 0;
  If F.Cur > Length(F.S) Then F.Cur := Length(F.S);
  If (Fl And KC_VIRTUALKEY) <> 0 Then
  Begin
    Case Vk Of
      VK_LEFT : If F.Cur > 0 Then Dec(F.Cur);
      VK_RIGHT : If F.Cur < Length(F.S) Then Inc(F.Cur);
      VK_HOME : F.Cur := 0;
      VK_END : F.Cur := Length(F.S);
      VK_BACKSPACE :
        If F.Cur > 0 Then
        Begin
          If Ct Then
          Begin
            While (F.Cur > 0) And (F.S[F.Cur] = ' ') Do Begin Delete(F.S, F.Cur, 1); Dec(F.Cur); End;
            While (F.Cur > 0) And (F.S[F.Cur] <> ' ') Do Begin Delete(F.S, F.Cur, 1); Dec(F.Cur); End;
          End
          Else
          Begin
            Delete(F.S, F.Cur, 1);
            Dec(F.Cur);
          End;
          FieldKey := True;
        End;
      VK_DELETE :
        If F.Cur < Length(F.S) Then
        Begin
          Delete(F.S, F.Cur + 1, 1);
          FieldKey := True;
        End;
      VK_SPACE :
        If Not Ct And (Length(F.S) < 250) Then
        Begin
          Insert(' ', F.S, F.Cur + 1);
          Inc(F.Cur);
          FieldKey := True;
        End;
    End;
    Exit;
  End;
  If ((Fl And KC_CHAR) <> 0) And Not Ct And ((Fl And KC_ALT) = 0) And (KCh >= 32) And (KCh < 256) Then
  Begin
    If Length(F.S) >= 250 Then Exit;
    Insert(Chr(KCh), F.S, F.Cur + 1);
    Inc(F.Cur);
    FieldKey := True;
  End
  Else If Ct And ((KCh = 22) Or (UpCase(Chr(KCh And 255)) = 'V')) Then
  Begin
    { Ctrl+V : premiere ligne du presse-papiers }
    If WinOpenClipbrd(Hab) <> 0 Then
    Begin
      Sc := WinQueryClipbrdData(Hab, 1);
      If Sc <> 0 Then
      Begin
        P := GetZ(Sc);
        If Pos(#13, P) > 0 Then P := Copy(P, 1, Pos(#13, P) - 1);
        If Pos(#10, P) > 0 Then P := Copy(P, 1, Pos(#10, P) - 1);
        P := Copy(P, 1, 250 - Length(F.S));
        Insert(P, F.S, F.Cur + 1);
        F.Cur := F.Cur + Length(P);
      End;
      Dummy := WinCloseClipbrd(Hab);
    End;
    FieldKey := True;
  End;
End;

{ ==================================================================== }
{ Souris : conversions                                                   }
{ ==================================================================== }

Const
  DG_NONE = 0; DG_SEL = 1; DG_SIDE = 2; DG_PANEL = 3; DG_VTHUMB = 4; DG_SPLITG = 5; DG_CHAT = 6;

Var
  Drag, DragG, DragY0, DragTop0 : LongInt;
  LastClickT, LastClickX, LastClickY : LongInt;

{ position (ligne, colonne) du point X, Y dans le groupe G }
Procedure PointToPos(G, X, Y : LongInt; Var L, C : LongInt);
Var W, X1, Y1, X2, Y2, R, I, Rw, NC, Gw, Yy : LongInt;
Begin
  W := GrpDoc(G);
  L := 0; C := 0;
  If W < 0 Then Exit;
  TextRect(G, X1, Y1, X2, Y2);
  Gw := GutW(W);
  NC := MaxI(1, (X2 - X1 - Gw - 4) Div ZW);
  I := Docs[W].TopL;
  If Hidden(W, I) Then I := PrevVis(W, I);
  Yy := Y1;
  If Y < Y1 Then Y := Y1;
  R := 0;
  While I < Docs[W].NLines Do
  Begin
    Rw := LineRows(G, W, I);
    If Y < Yy + Rw * ZH Then
    Begin
      R := (Y - Yy) Div ZH;
      Break;
    End;
    Yy := Yy + Rw * ZH;
    If NextVis(W, I) >= Docs[W].NLines Then
    Begin
      R := Rw - 1;
      Break;
    End;
    I := NextVis(W, I);
  End;
  If I >= Docs[W].NLines Then I := Docs[W].NLines - 1;
  L := I;
  C := (X - X1 - Gw - 4 + ZW Div 2) Div ZW;
  If C < 0 Then C := 0;
  If SetWordWrap Then C := C + R * NC Else C := C + Docs[W].LeftC;
  If C > LineLen(W, L) Then C := LineLen(W, L);
End;

Procedure PopupMenu(X, Y : LongInt);
Begin
  If CtxMenu <> 0 Then Dummy := WinDestroyWindow(CtxMenu);
  CtxMenu := WinCreateMenu(HWND_DESKTOP, LongInt(@MenuT));
  If CtxMenu <> 0 Then Dummy := WinPopupMenu(Client, Client, CtxMenu, X, CH - 1 - Y, 0, 0);
End;

{ element de menu contextuel : texte et raccourci de la commande }
Procedure PItem(Id : LongInt; Fr, En : String; Dis : Boolean);
Var S, K : String; A : LongInt;
Begin
  S := L2(Fr, En);
  K := CmdKeyOf(Id);
  If K <> '' Then S := S + Chr(9) + K;
  If Dis Then A := MIA_DISABLED Else A := 0;
  MItem(MIS_TEXT, A, Id, S);
  Inc(MCount);
End;

Procedure CtxEditor(X, Y : LongInt);
Var H0, W : LongInt; Sel : Boolean;
Begin
  W := ActEdit;
  If W < 0 Then Exit;
  Sel := HasSel(W);
  MenuLen := 0;
  H0 := MenuOpen; MCount := 0;
  PItem(CM_GOTODEF, 'Atteindre la d^efinition', 'Go to Definition', False);
  PItem(CM_GOTOSYM, 'Atteindre le symbole...', 'Go to Symbol...', False);
  MSep;
  PItem(CM_CUT, 'Couper', 'Cut', Not Sel Or Docs[W].ReadOnly);
  PItem(CM_COPY, 'Copier', 'Copy', False);
  PItem(CM_PASTE, 'Coller', 'Paste', Docs[W].ReadOnly);
  MSep;
  PItem(CM_TOGCOMMENT, 'Basculer le commentaire de ligne', 'Toggle Line Comment', Docs[W].ReadOnly);
  PItem(CM_CHANGELANG, 'Changer le mode de langage', 'Change Language Mode', False);
  MSep;
  PItem(CM_RUNACTIVE, 'Ex^ecuter le fichier actif dans le terminal', 'Run Active File in Terminal', Docs[W].FileName = '');
  PItem(CM_RUNSEL, 'Ex^ecuter le texte s^electionn^e dans le terminal', 'Run Selected Text in Terminal', False);
  PItem(CM_RUNNODEBUG, 'Ex^ecuter sans d^ebogage', 'Run Without Debugging', False);
  MSep;
  PItem(CM_PALETTE, 'Palette de commandes...', 'Command Palette...', False);
  MenuClose(H0, MCount);
  PopupMenu(X, Y);
End;

Procedure CtxExplorer(X, Y : LongInt);
Var H0, N : LongInt; Root, Dir : Boolean;
Begin
  N := ExplTargetNode;
  Root := (N < 0) Or (Nodes[N].Depth = 0);
  Dir := (N < 0) Or Nodes[N].IsDir;
  MenuLen := 0;
  H0 := MenuOpen; MCount := 0;
  PItem(CM_ENEWFILE, 'Nouveau fichier...', 'New File...', NRoots = 0);
  PItem(CM_ENEWFOLDER, 'Nouveau dossier...', 'New Folder...', NRoots = 0);
  PItem(CM_REVEALOS, 'R^ev^eler dans l''Explorateur OS2-Zero', 'Reveal in OS2-Zero Explorer', False);
  PItem(CM_OPENTERMHERE, 'Ouvrir dans le terminal int^egr^e', 'Open in Integrated Terminal', False);
  MSep;
  PItem(CM_EOPENSIDE, 'Ouvrir sur le c^ot^e', 'Open to the Side', Dir);
  PItem(CM_EFINDIN, 'Rechercher dans le dossier...', 'Find in Folder...', Not Dir);
  MSep;
  PItem(CM_SELCOMPARE, 'S^electionner pour comparer', 'Select for Compare', Dir);
  PItem(CM_COMPAREWITH, 'Comparer avec la s^election', 'Compare with Selected', Dir Or (CompareSel = ''));
  MSep;
  PItem(CM_COPYPATH, 'Copier le chemin d''acc^gs', 'Copy Path', False);
  PItem(CM_COPYRELPATH, 'Copier le chemin d''acc^gs relatif', 'Copy Relative Path', False);
  MSep;
  PItem(CM_ERENAME, 'Renommer...' + Chr(9) + 'F2', 'Rename...' + Chr(9) + 'F2', Root);
  PItem(CM_EDELETE, 'Supprimer' + Chr(9) + 'Suppr', 'Delete' + Chr(9) + 'Del', Root);
  MenuClose(H0, MCount);
  PopupMenu(X, Y);
End;

Procedure CtxTab(X, Y : LongInt);
Var H0 : LongInt;
Begin
  MenuLen := 0;
  H0 := MenuOpen; MCount := 0;
  PItem(CM_CLOSEEDITOR, 'Fermer', 'Close', False);
  PItem(CM_TCLOSEOTHERS, 'Fermer les autres', 'Close Others', False);
  PItem(CM_TCLOSERIGHT, 'Fermer ^a droite', 'Close to the Right', False);
  PItem(CM_TCLOSESAVED, 'Fermer les ^el^ements enregistr^es', 'Close Saved', False);
  PItem(CM_TCLOSEALL, 'Tout fermer', 'Close All', False);
  MSep;
  PItem(CM_COPYPATH, 'Copier le chemin d''acc^gs', 'Copy Path', False);
  PItem(CM_COPYRELPATH, 'Copier le chemin d''acc^gs relatif', 'Copy Relative Path', False);
  PItem(CM_REVEALSIDE, 'R^ev^eler dans la vue Explorateur', 'Reveal in Explorer View', False);
  PItem(CM_REVEALOS, 'R^ev^eler dans l''Explorateur OS2-Zero', 'Reveal in OS2-Zero Explorer', False);
  MSep;
  PItem(CM_TKEEP, 'Conserver ouvert', 'Keep Open', False);
  PItem(CM_SPLIT, 'Fractionner ^a droite', 'Split Right', False);
  PItem(CM_SPLITDOWN, 'Fractionner en bas', 'Split Down', False);
  MenuClose(H0, MCount);
  PopupMenu(X, Y);
End;

Procedure CtxScmRow(X, Y : LongInt);
Var H0, K : LongInt; St : Boolean;
Begin
  If (CtxScm < 0) Or (CtxScm >= NScmRows) Or (ScmRows[CtxScm] < 0) Then Exit;
  K := ScmRows[CtxScm];
  St := K >= 10000;
  MenuLen := 0;
  H0 := MenuOpen; MCount := 0;
  PItem(CM_SCMOPEN, 'Ouvrir les modifications', 'Open Changes', False);
  PItem(CM_SCMOPENFILE, 'Ouvrir le fichier', 'Open File', False);
  MSep;
  If St Then PItem(CM_SCMUNSTAGE, 'Annuler l''indexation des modifications', 'Unstage Changes', False)
  Else
  Begin
    PItem(CM_SCMSTAGE, 'Indexer les modifications', 'Stage Changes', False);
    PItem(CM_SCMDISCARD, 'Ignorer les modifications', 'Discard Changes', False);
  End;
  MenuClose(H0, MCount);
  PopupMenu(X, Y);
End;

Procedure CtxGear(X, Y : LongInt);
Var H0 : LongInt;
Begin
  MenuLen := 0;
  H0 := MenuOpen; MCount := 0;
  PItem(CM_PALETTE, 'Palette de commandes...', 'Command Palette...', False);
  MSep;
  PItem(CM_PREFS, 'Param^gtres', 'Settings', False);
  PItem(CM_SETJSON, 'Param^gtres (JSON)', 'Settings (JSON)', False);
  PItem(CM_KEYS, 'Raccourcis clavier', 'Keyboard Shortcuts', False);
  MSep;
  PItem(CM_ABOUT, 'A propos', 'About', False);
  MenuClose(H0, MCount);
  PopupMenu(X, Y);
End;

{ ==================================================================== }
{ Souris : clics                                                         }
{ ==================================================================== }

Procedure OpenExplNode(I : LongInt; Preview : Boolean);
Var N : LongInt;
Begin
  If (I < 0) Or (I >= NVis) Then Exit;
  N := Vis[I];
  ExplSel := I;
  If Nodes[N].IsDir Then
  Begin
    Nodes[N].Expanded := Not Nodes[N].Expanded;
    If Nodes[N].Expanded Then NodeLoad(N);
    ExplGitLetters;
    VisBuild;
    Exit;
  End;
  If OpenFileIn(CurGrp, NodePath(N), Preview, False) >= 0 Then
    If Not Preview Then Focus := FA_EDITOR;
End;

Procedure OpenSearchRow(I : LongInt; Pin : Boolean);
Var N, W : LongInt;
Begin
  If (I < 0) Or (I >= NSRow) Then Exit;
  SSel := I;
  N := SRow[I];
  If N < 0 Then
  Begin
    SFOpen[-N - 1] := Not SFOpen[-N - 1];
    SRowsBuild;
    Exit;
  End;
  W := OpenFileIn(CurGrp, SFiles[SRes[N].F], Not Pin, False);
  If W < 0 Then Exit;
  GotoLineCol(W, SRes[N].Line, SRes[N].Col);
  Docs[W].SelOn := SRes[N].Len > 0;
  Docs[W].SAY := Docs[W].CY; Docs[W].SAX := SRes[N].Col;
  Docs[W].CX := SRes[N].Col + SRes[N].Len;
  ShowCursor(W);
  If Pin Then Focus := FA_EDITOR;
End;

Procedure OpenProblem(N : LongInt);
Var W : LongInt;
Begin
  If (N < 0) Or (N >= NProbs) Then Exit;
  ProbSel := N;
  W := OpenFileIn(CurGrp, Probs[N].FileName, False, False);
  If W >= 0 Then
  Begin
    GotoLineCol(W, Probs[N].Line - 1, MaxI(0, Probs[N].Col - 1));
    Focus := FA_EDITOR;
  End;
End;

Procedure ReplaceAllFiles;
Var N : LongInt;
Begin
  If NSRes = 0 Then Exit;
  If AskBox(L2('Remplacer ', 'Replace ') + IStr(NSRes) + L2(' occurrence(s) dans ', ' occurrence(s) across ') + IStr(NSFiles) +
            L2(' fichier(s) par ''', ' file(s) with ''') + SRepl.S + ''' ?', PRODUCT, MB_YESNO Or MB_QUERY) <> MBID_YES Then Exit;
  N := ReplaceInFiles;
  StatusMsg := IStr(N) + L2(' occurrence(s) remplac'#130'e(s)', ' occurrence(s) replaced');
  SearchAll;
  ScmRefresh;
End;

{ Executer : lancement (0..NLaunches-1) ou tache (NLaunches..) choisi a la souris ou par Entree }
Procedure RunPick(I : LongInt);
Begin
  If (I < 0) Or (I >= NLaunches + NTasks) Then Exit;
  If I < NLaunches Then
  Begin
    If I > 0 Then
    Begin
      Launches[MAXLAUNCH - 1] := Launches[0];
      Launches[0] := Launches[I];
      Launches[I] := Launches[MAXLAUNCH - 1];
    End;
    RunSel := 0;                       { la configuration lancee passe en tete }
    RunActive(True);
  End
  Else
  Begin
    RunSel := I;
    RunTask(I - NLaunches);
    PanelOn := True; PanTab := PN_TERMINAL;
  End;
End;

{ Extensions : page de details de l'extension I dans le groupe actif
  (un seul onglet "Extension : nom", reutilise d'une extension a
  l'autre ; le focus ne change pas : la liste garde le clavier) }
Procedure ExtShow(I : LongInt);
Var K, W, F : LongInt;
Begin
  If (I < 0) Or (I >= NEXT) Then Exit;
  W := -1;
  For K := 0 To MAXDOC - 1 Do
    If Docs[K].Used And (Docs[K].Kind = DK_EXTINFO) Then W := K;
  If W < 0 Then
  Begin
    W := NewDocOf(DK_EXTINFO, 64);
    If W < 0 Then Exit;
    Docs[W].ReadOnly := True;
    If DocIns(W, 0, '') Then ;
    Docs[W].Modified := False;
    UndoMarkSaved(W);
  End;
  If ExtInfoI <> I Then ExtInfoTop := 0;
  ExtInfoI := I;
  Docs[W].Caption := Copy(L2('Extension : ', 'Extension: ') + Acc(ExtNames[I]), 1, 60);
  F := Focus;
  ShowDoc(CurGrp, W, False);
  Focus := F;
End;

{ Desactiver / Activer l'extension I (bouton de la page de details) :
  ses langages perdent ou retrouvent leur coloration tout de suite, et
  Executer refuse ou accepte leurs fichiers ; le choix est garde dans
  CODE.INI (Ext.os2zero.xxx=0). Git et le theme restent actifs. }
Procedure ExtToggle(I : LongInt);
Var K : LongInt;
Begin
  If (I < 0) Or (I >= NEXT) Or (I = EX_GIT) Or (I = EX_THEME) Then Exit;
  If ExtOffCli[I] Then ExtOffCli[I] := False Else ExtOff[I] := Not ExtOff[I];
  ExtLangsApply;
  For K := 0 To MAXDOC - 1 Do
    If Docs[K].Used Then Docs[K].StValid := 0;
  Inc(EditSeq);
  IniSave;
  If ExtActive(I) Then StatusMsg := ExtIds[I] + L2(' : extension activ'#130'e', ': extension enabled')
  Else If ExtDisabled Then StatusMsg := ExtIds[I] + L2(' : les extensions restent d'#130'sactiv'#130'es (--disable-extensions)', ': extensions stay disabled (--disable-extensions)')
  Else StatusMsg := ExtIds[I] + L2(' : extension d'#130'sactiv'#130'e (texte brut, Ex'#130'cuter refus'#130')', ': extension disabled (plain text, Run refused)');
End;

{ liens de la page de details : 1 bouton, 2 exemple, 3 et 4 defilement }
Procedure ExtInfoCmd(C : LongInt);
Begin
  Case C Of
    1 : ExtToggle(ExtInfoI);
    2 : If (ExtInfoI >= 0) And (ExtInfoI < NEXT) And (ExtSample[ExtInfoI] <> '') Then
          If OpenFile(ExtSample[ExtInfoI]) >= 0 Then Focus := FA_EDITOR;
    3 : ExtInfoTop := MaxI(0, ExtInfoTop - MaxI(1, ExtInfoVis - 1));
    4 : ExtInfoTop := MaxI(0, MinI(ExtInfoRows - ExtInfoVis, ExtInfoTop + MaxI(1, ExtInfoVis - 1)));
  End;
End;

{ Extensions : detail de l'extension choisie (clic, Entree ou fleches) }
Procedure ExtPick(I : LongInt);
Begin
  If (I < 0) Or (I >= NEXT) Then Exit;
  ExtSel := I;
  ExtShow(I);
  StatusMsg := ExtIds[I] + ' : ' + Acc(ExtNames[I]) + L2(' (int'#130'gr'#130'e)', ' (built-in)');
End;

{ deplace une selection de liste : D lignes (Page : +-Rows, Debut/Fin : +-N) dans 0..N-1 }
Function ListMove(Sel, D, N : LongInt) : LongInt;
Begin
  If N <= 0 Then Begin ListMove := -1; Exit; End;
  If Sel < 0 Then
  Begin
    If D > 0 Then Sel := -1 Else Sel := N;
  End;
  ListMove := MaxI(0, MinI(N - 1, Sel + D));
End;

Procedure ClickSide(X, Y : LongInt; Dbl : Boolean);
Var I, K, G, T, Yy : LongInt;
Begin
  Focus := FA_SIDE;
  { en-tete de la vue : actions }
  If Y < 24 Then
  Begin
    Case SideView Of
      VW_SEARCH :
        If X >= SideX2 - 24 Then
        Begin
          SFind.S := ''; SFind.Cur := 0; SearchStart; SRowsBuild;
        End
        Else If X >= SideX2 - 44 Then Begin SearchStart; If Not TestMode Then Dummy := WinStartTimer(Hab, Client, 10, 60); End;
      VW_SCM :
        If X >= SideX2 - 24 Then PickGitMenu
        Else If X >= SideX2 - 44 Then GitRun('branch', JP_GITBR, 'checkout')
        Else If X >= SideX2 - 64 Then ScmRefresh
        Else If X >= SideX2 - 84 Then DoCmd(CM_GITCOMMIT);
    End;
    Exit;
  End;
  Case SideView Of
    VW_EXPLORER :
      Begin
        ExplFocus := False;
        If (Y >= SecY[0]) And (Y < SecY[0] + SECH) Then Begin SecOpenEd := Not SecOpenEd; Exit; End;
        If (Y >= SecY[1]) And (Y < SecY[1] + SECH) Then
        Begin
          If (NRoots > 0) And (SideX2 - SideX1 > 160) And (X >= SideX2 - 86) And (X < SideX2 - 6) Then
          Begin
            CtxNode := -1;
            Case (X - (SideX2 - 86)) Div 20 Of
              0 : DoCmd(CM_ENEWFILE);
              1 : DoCmd(CM_ENEWFOLDER);
              2 : DoCmd(CM_EREFRESH);
            Else
              DoCmd(CM_ECOLLAPSE);
            End;
          End
          Else SecFolder := Not SecFolder;
          Exit;
        End;
        If (Y >= SecY[2]) And (Y < SecY[2] + SECH) Then Begin SecOutline := Not SecOutline; Exit; End;
        If SecOpenEd And (Y >= SecY[0] + SECH) And (Y < SecEnd[0]) Then
        Begin
          Yy := SecY[0] + SECH;
          For G := 0 To NGroups - 1 Do
          Begin
            If NGroups > 1 Then Yy := Yy + 18;
            For T := 0 To GrpN[G] - 1 Do
            Begin
              If (Y >= Yy) And (Y < Yy + 18) Then
              Begin
                ActivateTab(G, T);
                Focus := FA_EDITOR;
                Exit;
              End;
              Yy := Yy + 18;
            End;
          End;
          Exit;
        End;
        If SecFolder And (Y >= SecY[1] + SECH) And (Y < SecEnd[1]) Then
        Begin
          If NRoots = 0 Then
          Begin
            If (Y >= ExplEmptyY + 48) And (Y < ExplEmptyY + 74) Then DoCmd(CM_OPENFOLDER)
            Else If (Y >= ExplEmptyY + 82) And (Y < ExplEmptyY + 108) Then DoCmd(CM_GITCLONE);
            Exit;
          End;
          I := ExplTop + (Y - ExplY0) Div 18;
          If (I >= 0) And (I < NVis) Then
          Begin
            ExplFocus := True;
            OpenExplNode(I, Not Dbl);
          End;
          Exit;
        End;
        If SecOutline And (Y >= SecY[2] + SECH) Then
        Begin
          I := OutlTop + (Y - OutlY0) Div 18;
          If (I >= 0) And (I < NSyms) And (ActEdit >= 0) Then
          Begin
            OutlSel := I;
            GotoLineCol(ActEdit, Syms[I].Line, -1);
            Focus := FA_EDITOR;
          End;
        End;
      End;
    VW_SEARCH :
      Begin
        If (Y >= SFY[0]) And (Y < SFY[0] + 20) And (X < SideX1 + 16) Then
        Begin
          SReplOn := Not SReplOn;
          Exit;
        End;
        For K := 0 To 3 Do
          If (SFY[K] >= 0) And (Y >= SFY[K]) And (Y < SFY[K] + 20) Then
          Begin
            If (K = 0) And (X >= SideX2 - 78) Then
            Begin
              If X >= SideX2 - 30 Then SRegex := Not SRegex
              Else If X >= SideX2 - 54 Then SWord := Not SWord
              Else SCase := Not SCase;
              SearchStart;
              If Not TestMode Then Dummy := WinStartTimer(Hab, Client, 10, 60);
              Exit;
            End;
            If (K = 1) And (X >= SReplAllX) Then
            Begin
              ReplaceAllFiles;
              Exit;
            End;
            SFieldFocus := K;
            Exit;
          End;
        If Not SDetails And (Y >= SDetY) And (Y < SDetY + 16) Then
        Begin
          SDetails := True;
          Exit;
        End;
        If Y >= SResY Then
        Begin
          I := STop + (Y - SResY) Div 18;
          SFieldFocus := -1;
          OpenSearchRow(I, Dbl);
        End;
      End;
    VW_SCM :
      Begin
        If ScmMsgY < 0 Then
        Begin
          { boutons : ouvrir / initialiser, cloner }
          If ScmNoGit Then Exit;
          If NRoots = 0 Then
          Begin
            If (Y >= ScmEmptyY + 24) And (Y < ScmEmptyY + 50) Then DoCmd(CM_OPENFOLDER)
            Else If (Y >= ScmEmptyY + 58) And (Y < ScmEmptyY + 84) Then DoCmd(CM_GITCLONE);
          End
          Else
          Begin
            If (Y >= ScmEmptyY + 40) And (Y < ScmEmptyY + 66) Then DoCmd(CM_GITINIT)
            Else If (Y >= ScmEmptyY + 74) And (Y < ScmEmptyY + 100) Then DoCmd(CM_GITCLONE);
          End;
          Exit;
        End;
        If (Y >= ScmMsgY) And (Y < ScmMsgY + 20) Then
        Begin
          ScmSel := -1;
          Exit;
        End;
        If (Y >= ScmBtnY) And (Y < ScmBtnY + 24) Then
        Begin
          DoCmd(CM_GITCOMMIT);
          Exit;
        End;
        If Y >= ScmListY Then
        Begin
          I := ScmTop + (Y - ScmListY) Div 18;
          If (I < 0) Or (I >= NScmRows) Then Exit;
          K := ScmRows[I];
          If K = -1 Then Begin ScmStagedOpen := Not ScmStagedOpen; ScmRowsBuild; Exit; End;
          If K = -2 Then Begin ScmChangesOpen := Not ScmChangesOpen; ScmRowsBuild; Exit; End;
          If (I = ScmSel) And (X >= SideX2 - 72) And (X < SideX2 - 14) Then
          Begin
            { actions de la ligne }
            If K >= 10000 Then
            Begin
              If X >= SideX2 - 52 Then GitUnstage(K - 10000);
            End
            Else If X >= SideX2 - 52 Then GitStage(K)
            Else GitDiscard(K);
            Exit;
          End;
          ScmSel := I;
          If K >= 10000 Then ScmOpenChanges(K - 10000, True) Else ScmOpenChanges(K, False);
          Focus := FA_SIDE;
        End;
      End;
    VW_RUN :
      Begin
        If (Y >= RunBtnY) And (Y < RunBtnY + 26) Then RunActive(False)
        Else If (RunCfgY >= 0) And (Y >= RunCfgY) And (Y < RunCfgY + 24) Then DoCmd(CM_ADDCONFIG)
        Else If (RunTaskBtnY >= 0) And (Y >= RunTaskBtnY) And (Y < RunTaskBtnY + 24) Then DoCmd(CM_CONFBUILD)
        Else If (NLaunches > 0) And (Y >= RunLaunchY0) And (Y < RunLaunchY0 + NLaunches * 18) Then
          RunPick((Y - RunLaunchY0) Div 18)
        Else If (NTasks > 0) And (Y >= RunTaskY0) And (Y < RunTaskY0 + NTasks * 18) Then
          RunPick(NLaunches + (Y - RunTaskY0) Div 18);
      End;
    VW_EXT :
      If Y >= ExtY0 Then ExtPick(ExtTop + (Y - ExtY0) Div 38);
  End;
End;

Procedure ClickFind(X, Y : LongInt);
Var FX2 : LongInt;
Begin
  FindKbd := True;
  FX2 := FwX2 - 236;
  If X < FwX1 + 16 Then
  Begin
    ReplOn := Not ReplOn;
    Exit;
  End;
  If (Y < FwY1 + 26) Then
  Begin
    If X < FX2 Then FindFocus := 0
    Else If X < FX2 + 26 Then FCase := Not FCase
    Else If X < FX2 + 50 Then FWord := Not FWord
    Else If X < FX2 + 76 Then FRegex := Not FRegex
    Else If (X >= FwX2 - 70) And (X < FwX2 - 48) Then DoCmd(CM_FINDPREV)
    Else If (X >= FwX2 - 48) And (X < FwX2 - 26) Then DoCmd(CM_FINDNEXT)
    Else If X >= FwX2 - 24 Then
    Begin
      FindOn := False;
      FindKbd := False;
    End;
    If ActEdit >= 0 Then FindCount(ActEdit);
    Exit;
  End;
  If ReplOn Then
  Begin
    If X < FX2 Then FindFocus := 1
    Else If (X >= FX2 + 4) And (X < FX2 + 60) Then
    Begin
      If ActEdit >= 0 Then
      Begin
        UndoBegin(ActEdit, False);
        ReplaceOne(ActEdit);
        FindCount(ActEdit);
      End;
    End
    Else If (X >= FX2 + 64) And (X < FX2 + 104) Then
    Begin
      If ActEdit >= 0 Then
      Begin
        UndoBegin(ActEdit, False);
        StatusMsg := IStr(ReplaceAllIn(ActEdit)) + L2(' occurrence(s) remplac'#130'e(s)', ' occurrence(s) replaced');
        FindCount(ActEdit);
      End;
    End;
  End;
End;

Procedure WelcomeCmd(C : LongInt);
Begin
  Case C Of
    1 : DoCmd(CM_NEWFILE);
    2 : DoCmd(CM_OPENFILE);
    3 : DoCmd(CM_OPENFOLDER);
    4 : DoCmd(CM_GITCLONE);
    5 : DoCmd(CM_OPENWS);
    6 : DoCmd(CM_RECENT);
    7 : DoCmd(CM_PALETTE);
    8 : DoCmd(CM_KEYS);
    9 : DoCmd(CM_PREFS);
    10 : DoCmd(CM_CLIHELP);
    11 : DoCmd(CM_NEWTERM);
    12 :
      Begin
        SetWelcome := Not SetWelcome;
        If SetWelcome Then UserSet('workbench.startupEditor', 2, 'welcomePage') Else UserSet('workbench.startupEditor', 2, 'none');
      End;
  Else
    If (C > 100) And (C <= 100 + MAXREC) Then DoCmd(CM_RECD0 + C - 101);
  End;
End;

Procedure ClickEditor(G, X, Y : LongInt; Dbl, Shift : Boolean);
Var W, X1, Y1, X2, Y2, L, C, T, K, TP, TS, Gw : LongInt;
Begin
  If G <> CurGrp Then
  Begin
    SaveLive;
    CurGrp := G;
    LiveG := -1;
    UseView(G);
    UpdateTitle;
  End;
  Focus := FA_EDITOR;
  FindKbd := False;
  { onglets }
  If Y < GY1[G] + TABH Then
  Begin
    If X >= GX2[G] - 24 Then
    Begin
      DoCmd(CM_SPLIT);
      Exit;
    End;
    For T := 0 To GrpN[G] - 1 Do
      If (TabX1[G, T] >= 0) And (X >= TabX1[G, T]) And (X < TabX2[G, T]) Then
      Begin
        If X >= TabX2[G, T] - 18 Then
        Begin
          If CloseTab(G, T, True) Then ;
        End
        Else
        Begin
          ActivateTab(G, T);
          If Dbl Then GrpPrev[G, T] := False;
        End;
        Exit;
      End;
    Exit;
  End;
  If Y < GY1[G] + TABH + BRH Then Exit;
  W := GrpDoc(G);
  If W < 0 Then Exit;
  TextRect(G, X1, Y1, X2, Y2);
  If Docs[W].Kind = DK_WELCOME Then
  Begin
    For K := 0 To NWelL - 1 Do
      If (X >= WelLX1[K]) And (X < WelLX2[K]) And (Y >= WelLY1[K]) And (Y < WelLY2[K]) Then
      Begin
        WelcomeCmd(WelLCmd[K]);
        Exit;
      End;
    Exit;
  End;
  If Docs[W].Kind = DK_EXTINFO Then
  Begin
    For K := 0 To NExtL - 1 Do
      If (X >= ExtLX1[K]) And (X < ExtLX2[K]) And (Y >= ExtLY1[K]) And (Y < ExtLY2[K]) Then
      Begin
        ExtInfoCmd(ExtLCmd[K]);
        Exit;
      End;
    Exit;
  End;
  { widget Rechercher }
  If FindOn And (Docs[W].Kind = DK_TEXT) And (G = CurGrp) Then
  Begin
    FindRect;
    If (X >= FwX1) And (X < FwX2) And (Y >= FwY1) And (Y < FwY2) Then
    Begin
      ClickFind(X, Y);
      Exit;
    End;
  End;
  { barre de defilement verticale }
  If (X >= X2) And (X < X2 + SBW) And (Y < Y2) Then
  Begin
    If Docs[W].Kind = DK_DIFF Then K := Docs[W].DiffRows Else K := Docs[W].NLines + Rows(G) - 1;
    ThumbOf(Y2 - Y1, K, Rows(G), Docs[W].TopL, TP, TS);
    If Y < Y1 + TP Then ScrollBy(W, -Rows(G), 0)
    Else If Y >= Y1 + TP + TS Then ScrollBy(W, Rows(G), 0)
    Else
    Begin
      Drag := DG_VTHUMB; DragG := G; DragY0 := Y; DragTop0 := Docs[W].TopL;
      Dummy := WinSetCapture(HWND_DESKTOP, Client);
    End;
    Exit;
  End;
  { minicarte }
  If MiniOn And (X >= X2 + SBW) And (Y < Y2) Then
  Begin
    K := Docs[W].TopL + ((Y - Y1) Div 2) - (Y2 - Y1) Div 4;
    Docs[W].TopL := MaxI(0, MinI(Docs[W].NLines - 1, K));
    Exit;
  End;
  { barre horizontale }
  If (Y >= Y2) And Not SetWordWrap Then
  Begin
    If X < X1 + (X2 - X1) * Docs[W].LeftC Div MAXLEN Then ScrollBy(W, 0, -Cols(G) Div 2) Else ScrollBy(W, 0, Cols(G) Div 2);
    Exit;
  End;
  If Docs[W].Kind = DK_DIFF Then
  Begin
    Docs[W].CY := MinI(Docs[W].DiffRows - 1, Docs[W].TopL + (Y - Y1) Div ZH);
    Exit;
  End;
  PointToPos(G, X, Y, L, C);
  Gw := GutW(W);
  { marge : pliage ou selection de la ligne }
  If X < X1 + Gw Then
  Begin
    If X >= X1 + Gw - GUTF Then
    Begin
      If IsFolded(W, L) Then FoldAt(W, L, False) Else FoldAt(W, L, True);
    End
    Else
    Begin
      SelectLines(W, L, L);
      Drag := DG_SEL; DragG := G;
      Dummy := WinSetCapture(HWND_DESKTOP, Client);
    End;
    Exit;
  End;
  If Dbl Then
  Begin
    CurTo(W, C, L, False);
    SelectWord(W);
    Exit;
  End;
  CurTo(W, C, L, Shift);
  If Not Shift Then
  Begin
    Docs[W].SelOn := True;
    Docs[W].SAX := C; Docs[W].SAY := L;
  End;
  Drag := DG_SEL; DragG := G;
  Dummy := WinSetCapture(HWND_DESKTOP, Client);
  If FindOn Then FindCount(W);
End;

Procedure ClickPanel(X, Y : LongInt; Dbl : Boolean);
Var K, I, N, Y0 : LongInt;
Begin
  Focus := FA_PANEL;
  Y0 := PanY1 + SPLW;
  If Y < Y0 Then Exit;
  If Y < Y0 + PANH0 Then
  Begin
    If X >= EdX2 - 24 Then
    Begin
      PanelOn := False;
      Focus := FA_EDITOR;
      Exit;
    End;
    If PanTab = PN_TERMINAL Then
    Begin
      If X >= EdX2 - 46 Then Begin DoCmd(CM_KILLTERM); Exit; End;
      If X >= EdX2 - 68 Then Begin DoCmd(CM_NEWTERM); Exit; End;
      If (TermSelX1 >= 0) And (X >= TermSelX1) And (X < TermSelX2) Then Begin PickTerm; Exit; End;
    End;
    For K := 2 DownTo 0 Do
      If X >= PanTabX[K] Then
      Begin
        PanTab := K;
        If (K = PN_TERMINAL) And (CurTerm < 0) Then NewTermIn('');
        Exit;
      End;
    Exit;
  End;
  If PanTab = PN_PROBLEMS Then
  Begin
    ProbRowsBuild;
    I := ProbTop + (Y - Y0 - PANH0) Div 16;
    If (I >= 0) And (I < NProbRow) Then
    Begin
      N := ProbRow[I];
      If N >= 0 Then
      Begin
        ProbSel := N;
        OpenProblem(N);
      End;
    End;
  End;
End;

Procedure ClickStatus(X : LongInt);
Var K : LongInt;
Begin
  For K := 0 To NStatF - 1 Do
    If (X >= StatFX1[K]) And (X < StatFX2[K]) Then
    Begin
      Case StatFId[K] Of
        SF_BRANCH : DoCmd(CM_GITCHECKOUT);
        SF_SYNC : DoCmd(CM_GITSYNC);
        SF_PROBS : DoCmd(CM_VPROBLEMS);
        SF_POS : DoCmd(CM_GOTOLINE);
        SF_INDENT : DoCmd(CM_CHANGEINDENT);
        SF_ENC :
          Begin
            NQiBase := 0;
            QiBaseAdd(L2('Rouvrir avec l''encodage', 'Reopen with Encoding'), '', CM_REOPENENC, 0);
            QiBaseAdd(L2('Enregistrer avec l''encodage', 'Save with Encoding'), '', CM_SAVEENC, 0);
            QiPick(QM_GITMENU, L2('S'#130'lectionner une action', 'Select Action'), '');
          End;
        SF_EOL : DoCmd(CM_CHANGEEOL);
        SF_LANG : DoCmd(CM_CHANGELANG);
        SF_BELL : DoCmd(CM_VOUTPUT);
        SF_CHAT : DoCmd(CM_CHATTOG);
      End;
      Exit;
    End;
End;

Procedure ButtonDown(X, Y : LongInt; Dbl, Shift : Boolean);
Var K, G : LongInt;
Begin
  CtxNode := -1; CtxG := -1; CtxScm := -1;
  { entree rapide ouverte : clic sur un element ou ailleurs (fermer) }
  If QiOn Then
  Begin
    QiRect;
    If (X >= QiX1) And (X < QiX2) And (Y >= QiY1) And (Y < QiY2) Then
    Begin
      If Y >= QiY1 + 50 Then
      Begin
        K := QiTop + (Y - QiY1 - 50) Div 18;
        If (K >= 0) And (K < QiN) Then
        Begin
          QiSel := K;
          QiAccept;
        End;
      End;
    End
    Else QiClose;
    Redraw;
    Exit;
  End;
  Layout;
  If Y >= StatY Then
  Begin
    ClickStatus(X);
    Redraw;
    Exit;
  End;
  { barre d'activite }
  If ActOn And (X < ACTW) Then
  Begin
    If Y >= StatY - 36 Then CtxGear(X, Y)
    Else
    Begin
      K := (Y - 4) Div 40;
      If (K >= 0) And (K < NVIEW) Then
      Begin
        If SideOn And (SideView = K) Then SideOn := False
        Else
        Begin
          SideOn := True;
          SideView := K;
          Focus := FA_SIDE;
          If (K = VW_SCM) Then ScmRefresh;
        End;
      End;
    End;
    UpdateMenus;
    Redraw;
    Exit;
  End;
  { panneau de clavardage (a droite) et son separateur }
  If ChatOn Then
  Begin
    If Not ChatMax And (X >= ChatX1 - SPLW) And (X < ChatX1) Then
    Begin
      Drag := DG_CHAT;
      Dummy := WinSetCapture(HWND_DESKTOP, Client);
      Exit;
    End;
    If X >= ChatX1 Then
    Begin
      ChatClick(X, Y, Dbl);
      UpdateMenus;
      Redraw;
      Exit;
    End;
  End;
  { separateur de la barre laterale }
  If SideOn And (X >= SideX2) And (X < SideX2 + SPLW) Then
  Begin
    Drag := DG_SIDE;
    Dummy := WinSetCapture(HWND_DESKTOP, Client);
    Exit;
  End;
  If SideOn And (X >= SideX1) And (X < SideX2) Then
  Begin
    ClickSide(X, Y, Dbl);
    Redraw;
    Exit;
  End;
  If PanelOn And (Y >= PanY1) Then
  Begin
    If Y < PanY1 + SPLW Then
    Begin
      Drag := DG_PANEL;
      Dummy := WinSetCapture(HWND_DESKTOP, Client);
      Exit;
    End;
    ClickPanel(X, Y, Dbl);
    Redraw;
    Exit;
  End;
  For G := 0 To NGroups - 1 Do
    If (X >= GX1[G]) And (X < GX2[G]) And (Y >= GY1[G]) And (Y < GY2[G]) Then
    Begin
      ClickEditor(G, X, Y, Dbl, Shift);
      Redraw;
      Exit;
    End;
End;

Procedure MouseMove(X, Y : LongInt);
Var W, L, C, X1, Y1, X2, Y2, TP, TS, K : LongInt;
Begin
  Case Drag Of
    DG_SIDE :
      Begin
        SideW := MaxI(120, MinI(CW - SideX1 - 200, X - SideX1));
        Redraw;
      End;
    DG_PANEL :
      Begin
        PanH := MaxI(60, MinI(StatY - 80, StatY - Y));
        Redraw;
      End;
    DG_CHAT :
      Begin
        ChatW := MaxI(200, MinI(CW - EdX1 - 120, CW - X));
        Redraw;
      End;
    DG_SEL :
      Begin
        W := GrpDoc(DragG);
        If (W < 0) Or (Docs[W].Kind <> DK_TEXT) Then Exit;
        TextRect(DragG, X1, Y1, X2, Y2);
        If Y < Y1 Then ScrollBy(W, -1, 0) Else If Y >= Y2 Then ScrollBy(W, 1, 0);
        PointToPos(DragG, X, MinI(Y, Y2 - 1), L, C);
        If (L <> Docs[W].CY) Or (C <> Docs[W].CX) Then
        Begin
          If Not Docs[W].SelOn Then
          Begin
            Docs[W].SelOn := True;
            Docs[W].SAX := Docs[W].CX; Docs[W].SAY := Docs[W].CY;
          End;
          Docs[W].CX := C; Docs[W].CY := L;
          ShowCursor(W);
          RedrawEditors;
        End;
      End;
    DG_VTHUMB :
      Begin
        W := GrpDoc(DragG);
        If W < 0 Then Exit;
        TextRect(DragG, X1, Y1, X2, Y2);
        If Docs[W].Kind = DK_DIFF Then K := Docs[W].DiffRows Else K := Docs[W].NLines + Rows(DragG) - 1;
        ThumbOf(Y2 - Y1, K, Rows(DragG), Docs[W].TopL, TP, TS);
        If Y2 - Y1 - TS > 0 Then
        Begin
          L := DragTop0 + (Y - DragY0) * MaxI(1, K - Rows(DragG)) Div (Y2 - Y1 - TS);
          If Docs[W].Kind = DK_DIFF Then L := MaxI(0, MinI(Docs[W].DiffRows - 1, L))
          Else L := MaxI(0, MinI(Docs[W].NLines - 1, L));
          Docs[W].TopL := L;
          RedrawEditors;
        End;
      End;
  End;
End;

Procedure ButtonUp;
Var W : LongInt;
Begin
  If Drag <> DG_NONE Then Dummy := WinSetCapture(HWND_DESKTOP, 0);
  If Drag = DG_SEL Then
  Begin
    W := GrpDoc(DragG);
    If (W >= 0) And Docs[W].SelOn And (Docs[W].SAX = Docs[W].CX) And (Docs[W].SAY = Docs[W].CY) Then Docs[W].SelOn := False;
    RedrawEditors;
  End;
  If (Drag = DG_SIDE) Or (Drag = DG_PANEL) Or (Drag = DG_CHAT) Then IniSave;
  Drag := DG_NONE;
End;

Procedure Button2(X, Y, PX, PY : LongInt);
Var K, T, I, G, L, C, W : LongInt;
Begin
  If QiOn Then Exit;
  Layout;
  CtxNode := -1; CtxG := -1; CtxScm := -1;
  If ActOn And (X < ACTW) Then Exit;
  If SideOn And (X >= SideX1) And (X < SideX2) Then
  Begin
    If (SideView = VW_EXPLORER) And SecFolder And (Y >= ExplY0) And (Y < SecEnd[1]) And (NRoots > 0) Then
    Begin
      I := ExplTop + (Y - ExplY0) Div 18;
      If (I >= 0) And (I < NVis) Then
      Begin
        ExplSel := I;
        CtxNode := Vis[I];
      End;
      Focus := FA_SIDE;
      ExplFocus := True;
      RedrawSide;
      CtxExplorer(X, Y);
    End
    Else If (SideView = VW_SCM) And (ScmListY >= 0) And (Y >= ScmListY) Then
    Begin
      I := ScmTop + (Y - ScmListY) Div 18;
      If (I >= 0) And (I < NScmRows) Then
      Begin
        ScmSel := I;
        CtxScm := I;
        RedrawSide;
        CtxScmRow(X, Y);
      End;
    End;
    Exit;
  End;
  For G := 0 To NGroups - 1 Do
    If (X >= GX1[G]) And (X < GX2[G]) And (Y >= GY1[G]) And (Y < GY2[G]) Then
    Begin
      If Y < GY1[G] + TABH Then
      Begin
        For T := 0 To GrpN[G] - 1 Do
          If (TabX1[G, T] >= 0) And (X >= TabX1[G, T]) And (X < TabX2[G, T]) Then
          Begin
            ActivateTab(G, T);
            CtxG := G; CtxT := T;
            Redraw;
            CtxTab(X, Y);
            Exit;
          End;
        Exit;
      End;
      If G <> CurGrp Then
      Begin
        SaveLive; CurGrp := G; LiveG := -1; UseView(G);
      End;
      W := ActEdit;
      If W >= 0 Then
      Begin
        Focus := FA_EDITOR;
        PointToPos(G, X, Y, L, C);
        If Not InSel(W, L, C) Then CurTo(W, C, L, False);
        Redraw;
        CtxEditor(X, Y);
      End;
      Exit;
    End;
  K := PX + PY;
End;

{ molette : WM_VSCROLL n'est pas envoye ; les fleches de la barre suffisent }

{ ==================================================================== }
{ Clavier                                                                }
{ ==================================================================== }

Procedure AfterEdit(W : LongInt);
Begin
  If FindOn And (W >= 0) Then FindCount(W);
  If SetAutoSave And Not TestMode And (Docs[W].FileName <> '') Then
  Begin
    Dummy := WinStopTimer(Hab, Client, 11);
    Dummy := WinStartTimer(Hab, Client, 11, MaxI(200, SetAutoDelay));
  End;
End;

{ touches de l'editeur ; Vrai si traitee }
Function KeyEdit(W, Fl, Vk, KCh : LongInt) : Boolean;
Var Ct, Sh, Al, Ed : Boolean; R, L : LongInt; S : String;
Begin
  KeyEdit := True;
  Ct := (Fl And KC_CTRL) <> 0;
  Sh := (Fl And KC_SHIFT) <> 0;
  Al := (Fl And KC_ALT) <> 0;
  Ed := CanEdit(W);
  R := Rows(CurGrp);
  If (Fl And KC_VIRTUALKEY) <> 0 Then
  Begin
    Case Vk Of
      VK_LEFT :
        If Ct Then WordLeft(W, Sh)
        Else If HasSel(W) And Not Sh Then
        Begin
          SelRange(W, L, R, L, R);
          SelRange(W, L, R, Docs[W].SAY, Docs[W].SAX);
          { debut de la selection }
          SelRange(W, L, R, Docs[W].CY, Docs[W].CX);
          CurTo(W, R, L, False);
        End
        Else If Docs[W].CX > 0 Then CurTo(W, Docs[W].CX - 1, Docs[W].CY, Sh)
        Else If Docs[W].CY > 0 Then CurTo(W, LineLen(W, PrevVis(W, Docs[W].CY)), PrevVis(W, Docs[W].CY), Sh);
      VK_RIGHT :
        If Ct Then WordRight(W, Sh)
        Else If Docs[W].CX < LineLen(W, Docs[W].CY) Then CurTo(W, Docs[W].CX + 1, Docs[W].CY, Sh)
        Else If NextVis(W, Docs[W].CY) < Docs[W].NLines Then CurTo(W, 0, NextVis(W, Docs[W].CY), Sh);
      VK_UP :
        If Ct And Not Sh Then ScrollBy(W, -1, 0)
        Else If Docs[W].CY > 0 Then CurTo(W, Docs[W].CX, PrevVis(W, Docs[W].CY), Sh)
        Else CurTo(W, 0, 0, Sh);
      VK_DOWN :
        If Ct And Not Sh Then ScrollBy(W, 1, 0)
        Else If NextVis(W, Docs[W].CY) < Docs[W].NLines Then CurTo(W, Docs[W].CX, NextVis(W, Docs[W].CY), Sh)
        Else CurTo(W, LineLen(W, Docs[W].CY), Docs[W].CY, Sh);
      VK_HOME :
        If Ct Then CurTo(W, 0, 0, Sh)
        Else
        Begin
          { premier caractere non blanc, puis colonne 0 }
          L := IndentOf(GetLine(W, Docs[W].CY));
          If (Docs[W].CX = L) Or (L >= LineLen(W, Docs[W].CY)) Then L := 0;
          CurTo(W, L, Docs[W].CY, Sh);
        End;
      VK_END :
        If Ct Then CurTo(W, LineLen(W, Docs[W].NLines - 1), Docs[W].NLines - 1, Sh)
        Else CurTo(W, LineLen(W, Docs[W].CY), Docs[W].CY, Sh);
      VK_PAGEUP :
        Begin
          ScrollBy(W, -R, 0);
          L := Docs[W].CY;
          For R := 1 To Rows(CurGrp) Do L := PrevVis(W, L);
          CurTo(W, Docs[W].CX, MaxI(0, L), Sh);
        End;
      VK_PAGEDOWN :
        Begin
          ScrollBy(W, R, 0);
          L := Docs[W].CY;
          For R := 1 To Rows(CurGrp) Do If NextVis(W, L) < Docs[W].NLines Then L := NextVis(W, L);
          CurTo(W, Docs[W].CX, L, Sh);
        End;
      VK_INSERT : If Sh Then Begin If Ed Then Begin UndoBegin(W, False); Paste(W); AfterEdit(W); End; End
                  Else If Ct Then CopySel(W)
                  Else InsMode := Not InsMode;
      VK_ENTER, VK_NEWLINE :
        If Ed Then
        Begin
          UndoBegin(W, False);
          NewLine(W);
          AfterEdit(W);
        End;
      VK_BACKSPACE :
        If Ed Then
        Begin
          UndoBegin(W, False);
          If Ct Then DeleteWord(W, False) Else BackSpace(W);
          AfterEdit(W);
        End;
      VK_DELETE :
        If Ed Then
        Begin
          UndoBegin(W, False);
          If Sh Then CutSel(W)
          Else If Ct Then DeleteWord(W, True)
          Else DeleteChar(W);
          AfterEdit(W);
        End;
      VK_TAB :
        If Ed Then
        Begin
          UndoBegin(W, False);
          If HasSel(W) And (Docs[W].SAY <> Docs[W].CY) Then IndentBlock(W, 1) Else TabKey(W);
          AfterEdit(W);
        End;
      VK_BACKTAB : If Ed Then Begin UndoBegin(W, False); IndentBlock(W, -1); AfterEdit(W); End;
      VK_ESC :
        Begin
          If FindOn Then Begin FindOn := False; FindKbd := False; End
          Else Docs[W].SelOn := False;
        End;
      VK_SPACE :
        If Ed And Not Ct And Not Al Then
        Begin
          UndoBegin(W, True);
          TypeChar(W, ' ');
          AfterEdit(W);
        End
        Else KeyEdit := False;
    Else
      KeyEdit := False;
    End;
    Exit;
  End;
  If ((Fl And KC_CHAR) <> 0) And Not Ct And Not Al And (KCh >= 32) And (KCh < 256) Then
  Begin
    If Not Ed Then
    Begin
      If Docs[W].ReadOnly Then StatusMsg := L2('Impossible de modifier dans un '#130'diteur en lecture seule', 'Cannot edit in read-only editor');
      Exit;
    End;
    UndoBegin(W, True);
    TypeChar(W, Chr(KCh));
    S := '';
    AfterEdit(W);
    Exit;
  End;
  KeyEdit := False;
End;

{ touche Ctrl+K puis ... }
Function KeyChord(Fl, KCh, Sc : LongInt) : Boolean;
Var C : Char; Ct : Boolean;
Begin
  KeyChord := True;
  KChord := False;
  StatusMsg := '';
  Ct := (Fl And KC_CTRL) <> 0;
  C := Chr(KCh And 255);
  If (KCh >= 1) And (KCh <= 26) Then C := Chr(KCh + 64);
  C := UpCase(C);
  If (Fl And KC_VIRTUALKEY) <> 0 Then
    If (Hi16(0) = 0) And ((KCh = 13) Or (Sc = $1C)) Then
    Begin
      DoCmd(CM_TKEEP);
      Exit;
    End;
  Case C Of
    'O' : DoCmd(CM_OPENFOLDER);
    'S' : If Ct Then DoCmd(CM_KEYS) Else DoCmd(CM_SAVEALL);
    'R' : DoCmd(CM_KEYS);
    'F' : DoCmd(CM_CLOSEFOLDER);
    'Z' : DoCmd(CM_ZEN);
    'J' : DoCmd(CM_UNFOLDALL);
    'M' : DoCmd(CM_CHANGELANG);
    'D' : DoCmd(CM_COMPARESAVED);
    'U' : DoCmd(CM_TCLOSESAVED);
    'W' : DoCmd(CM_TCLOSEALL);
    'X' : DoCmd(CM_TRIMWS);
    'C', 'K' : DoCmd(CM_TOGCOMMENT);
    '0' : DoCmd(CM_FOLDALL);
  Else
    If Sc = $0B Then DoCmd(CM_FOLDALL)
    Else StatusMsg := L2('La combinaison de touches (Ctrl+K, ', 'The key combination (Ctrl+K, ') + C + L2(') n''est pas une commande.', ') is not a command.');
  End;
End;

{ raccourcis globaux ; Vrai si traite }
Function KeyGlobal(Fl, Vk, KCh, Sc : LongInt) : Boolean;
Var C : Char; Ct, Al, Sh, Vkey : Boolean;
Begin
  KeyGlobal := True;
  Ct := (Fl And KC_CTRL) <> 0;
  Al := (Fl And KC_ALT) <> 0;
  Sh := (Fl And KC_SHIFT) <> 0;
  Vkey := (Fl And KC_VIRTUALKEY) <> 0;
  If KChord And (Vkey And ((Vk = $0A) Or (Vk = $0B) Or (Vk = $0C))) Then
  Begin
    { Ctrl, Maj, Alt seuls : attendre }
    KeyGlobal := True;
    Exit;
  End;
  If KChord Then
  Begin
    KeyGlobal := KeyChord(Fl, KCh, Sc);
    Exit;
  End;
  If Vkey Then
  Begin
    If (Vk = VK_F1) Or ((Vk = VK_F1 + 1) And Ct And Sh) Then Begin DoCmd(CM_PALETTE); Exit; End;
    If Vk = VK_F1 + 4 Then
    Begin
      If Ct Then DoCmd(CM_RUNNODEBUG)
      Else If Sh Then DoCmd(CM_STOP)
      Else DoCmd(CM_RUNDEBUG);
      Exit;
    End;
    If Vk = VK_F1 + 3 Then
    Begin
      If Ct Then DoCmd(CM_CLOSEEDITOR) Else If Not Al Then Begin KeyGlobal := False; Exit; End
      Else Begin KeyGlobal := False; Exit; End;
      Exit;
    End;
    If Vk = VK_F1 + 7 Then Begin If Sh Then DoCmd(CM_PREVPROB) Else DoCmd(CM_NEXTPROB); Exit; End;
    If Vk = VK_F1 + 10 Then Begin DoCmd(CM_FULLSCREEN); Exit; End;
    If Vk = VK_F1 + 11 Then Begin DoCmd(CM_GOTODEF); Exit; End;
    If Vk = VK_F1 + 2 Then Begin If Sh Then DoCmd(CM_FINDPREV) Else DoCmd(CM_FINDNEXT); Exit; End;
    If (Vk = VK_PAGEDOWN) And Ct Then Begin DoCmd(CM_NEXTTAB); Exit; End;
    If (Vk = VK_PAGEUP) And Ct Then Begin DoCmd(CM_PREVTAB); Exit; End;
    If (Vk = VK_TAB) And Ct Then Begin DoCmd(CM_NEXTTAB); Exit; End;
    If (Vk = VK_LEFT) And Al And Not Sh Then Begin DoCmd(CM_BACK); Exit; End;
    If (Vk = VK_RIGHT) And Al And Not Sh Then Begin DoCmd(CM_FWD); Exit; End;
    If (Focus = FA_EDITOR) And (ActEdit >= 0) And Not QiOn Then
    Begin
      If (Vk = VK_UP) And Al Then Begin If Sh Then DoCmd(CM_COPYUP) Else DoCmd(CM_MOVEUP); Exit; End;
      If (Vk = VK_DOWN) And Al Then Begin If Sh Then DoCmd(CM_COPYDOWN) Else DoCmd(CM_MOVEDOWN); Exit; End;
      If ((Vk = VK_ENTER) Or (Vk = VK_NEWLINE)) And Ct And Not FindKbd Then
      Begin
        If Sh Then DoCmd(CM_INSABOVE) Else DoCmd(CM_INSBELOW);
        Exit;
      End;
    End;
    If ((Vk = VK_ENTER) Or (Vk = VK_NEWLINE)) And Ct And (Focus = FA_SIDE) And (SideView = VW_SCM) Then
    Begin
      DoCmd(CM_GITCOMMIT);
      Exit;
    End;
  End;
  { touches de caracteres avec Ctrl ou Alt (lettre ou code de touche) }
  If Not Ct And Not Al Then
  Begin
    KeyGlobal := False;
    Exit;
  End;
  C := Chr(KCh And 255);
  If (KCh >= 1) And (KCh <= 26) Then C := Chr(KCh + 64);
  C := UpCase(C);
  If Vkey And Not (((Fl And KC_CHAR) <> 0) Or (Sc <> 0)) Then
  Begin
    KeyGlobal := False;
    Exit;
  End;
  { Ctrl+` (ou Ctrl+u-grave sur clavier francais) : terminal }
  If Ct And Not Al And ((Sc = $29) Or (C = '`') Or (KCh = 151)) Then
  Begin
    If Sh Then DoCmd(CM_NEWTERM) Else DoCmd(CM_VTERMINAL);
    Exit;
  End;
  { Ctrl+Alt+I : panneau de clavardage (comme VS Code) }
  If Ct And Al And ((C = 'I') Or (Sc = $17)) Then
  Begin
    DoCmd(CM_CHATTOG);
    Exit;
  End;
  If Al And Not Ct Then
  Begin
    If (C = 'Z') Or (Sc = $2C) Then Begin DoCmd(CM_WRAP); Exit; End;
    If Sh And ((C = 'A') Or (Sc = $1E)) Then Begin DoCmd(CM_BLKCOMMENT); Exit; End;
    If Sh And ((C = 'C') Or (Sc = $2E)) Then Begin DoCmd(CM_COPYPATH); Exit; End;
    If Sh And ((C = 'R') Or (Sc = $13)) Then Begin DoCmd(CM_REVEALOS); Exit; End;
    { Alt+lettre : la barre de menus (PM) }
    KeyGlobal := False;
    Exit;
  End;
  If Ct And Not Al Then
  Begin
    If Sh Then
    Begin
      Case Sc Of
        $19 : Begin DoCmd(CM_PALETTE); Exit; End;        { P }
        $12 : Begin DoCmd(CM_VEXPLORER); Exit; End;      { E }
        $21 : Begin DoCmd(CM_FINDFILES); Exit; End;      { F }
        $23 : Begin DoCmd(CM_REPLFILES); Exit; End;      { H }
        $22 : Begin DoCmd(CM_VSCM); Exit; End;           { G }
        $20 : Begin DoCmd(CM_VRUN); Exit; End;           { D }
        $2D : Begin DoCmd(CM_VEXT); Exit; End;           { X }
        $32 : Begin DoCmd(CM_VPROBLEMS); Exit; End;      { M }
        $16 : Begin DoCmd(CM_VOUTPUT); Exit; End;        { U }
        $31 : Begin DoCmd(CM_NEWWIN); Exit; End;         { N }
        $1F : Begin DoCmd(CM_SAVEAS); Exit; End;         { S }
        $14 : Begin DoCmd(CM_REOPEN); Exit; End;         { T }
        $18 : Begin DoCmd(CM_GOTOSYM); Exit; End;        { O }
        $30 : Begin DoCmd(CM_RUNBUILD); Exit; End;       { B }
        $25 : Begin DoCmd(CM_DELLINE); Exit; End;        { K }
        $2B : Begin DoCmd(CM_GOBRACKET); Exit; End;      { \ }
        $1A : Begin DoCmd(CM_FOLD); Exit; End;           { [ }
        $1B : Begin DoCmd(CM_UNFOLD); Exit; End;         { ] }
      End;
      Case C Of
        'P' : Begin DoCmd(CM_PALETTE); Exit; End;
        'E' : Begin DoCmd(CM_VEXPLORER); Exit; End;
        'F' : Begin DoCmd(CM_FINDFILES); Exit; End;
        'H' : Begin DoCmd(CM_REPLFILES); Exit; End;
        'G' : Begin DoCmd(CM_VSCM); Exit; End;
        'D' : Begin DoCmd(CM_VRUN); Exit; End;
        'X' : Begin DoCmd(CM_VEXT); Exit; End;
        'M' : Begin DoCmd(CM_VPROBLEMS); Exit; End;
        'U' : Begin DoCmd(CM_VOUTPUT); Exit; End;
        'N' : Begin DoCmd(CM_NEWWIN); Exit; End;
        'S' : Begin DoCmd(CM_SAVEAS); Exit; End;
        'T' : Begin DoCmd(CM_REOPEN); Exit; End;
        'O' : Begin DoCmd(CM_GOTOSYM); Exit; End;
        'B' : Begin DoCmd(CM_RUNBUILD); Exit; End;
        'K' : Begin DoCmd(CM_DELLINE); Exit; End;
      End;
      KeyGlobal := False;
      Exit;
    End;
    Case Sc Of
      $2B : Begin DoCmd(CM_SPLIT); Exit; End;            { \ }
      $35 : Begin DoCmd(CM_TOGCOMMENT); Exit; End;       { / }
      $0D : Begin DoCmd(CM_ZOOMIN); Exit; End;           { = }
      $0C : Begin DoCmd(CM_ZOOMOUT); Exit; End;          { - }
      $0B : Begin DoCmd(CM_ZOOMRESET); Exit; End;        { 0 }
      $02 : Begin DoCmd(CM_FOCUS1); Exit; End;           { 1 }
      $03 : Begin DoCmd(CM_FOCUS2); Exit; End;           { 2 }
      $33 : Begin DoCmd(CM_PREFS); Exit; End;            { , }
      $1A : Begin DoCmd(CM_OUTDENT); Exit; End;          { [ }
      $1B : Begin DoCmd(CM_INDENT); Exit; End;           { ] }
      $25 :
        Begin
          KChord := True;
          StatusMsg := L2('(Ctrl+K) a '#130't'#130' actionn'#130'. En attente d''une deuxi'#138'me touche...', '(Ctrl+K) was pressed. Waiting for second key of chord...');
          RedrawStatus;
          Exit;
        End;
    End;
    Case C Of
      '\' : Begin DoCmd(CM_SPLIT); Exit; End;
      '/' : Begin DoCmd(CM_TOGCOMMENT); Exit; End;
      '=', '+' : Begin DoCmd(CM_ZOOMIN); Exit; End;
      '-' : Begin DoCmd(CM_ZOOMOUT); Exit; End;
      ',' : Begin DoCmd(CM_PREFS); Exit; End;
      'P' : Begin DoCmd(CM_QUICKOPEN); Exit; End;
      'E' : Begin DoCmd(CM_QUICKOPEN); Exit; End;
      'N' : Begin DoCmd(CM_NEWFILE); Exit; End;
      'O' : Begin DoCmd(CM_OPENFILE); Exit; End;
      'S' : Begin DoCmd(CM_SAVE); Exit; End;
      'W' : Begin DoCmd(CM_CLOSEEDITOR); Exit; End;
      'R' : Begin DoCmd(CM_RECENT); Exit; End;
      'G' : Begin DoCmd(CM_GOTOLINE); Exit; End;
      'B' : Begin DoCmd(CM_TOGSIDE); Exit; End;
      'J' : Begin DoCmd(CM_TOGPANEL); Exit; End;
      'K' :
        Begin
          KChord := True;
          StatusMsg := L2('(Ctrl+K) a '#130't'#130' actionn'#130'. En attente d''une deuxi'#138'me touche...', '(Ctrl+K) was pressed. Waiting for second key of chord...');
          RedrawStatus;
          Exit;
        End;
    End;
    { touches de l'editeur avec Ctrl }
    If (Focus = FA_EDITOR) And (ActEdit >= 0) Then
    Begin
      Case C Of
        'Z' : Begin DoCmd(CM_UNDO); Exit; End;
        'Y' : Begin DoCmd(CM_REDO); Exit; End;
        'X' : Begin DoCmd(CM_CUT); Exit; End;
        'C' : Begin DoCmd(CM_COPY); Exit; End;
        'V' : Begin DoCmd(CM_PASTE); Exit; End;
        'A' : Begin DoCmd(CM_SELALL); Exit; End;
        'F' : Begin DoCmd(CM_FIND); FindKbd := True; Exit; End;
        'H' : Begin DoCmd(CM_REPLACE); FindKbd := True; Exit; End;
        'D' : Begin DoCmd(CM_ADDNEXT); Exit; End;
        'L' : Begin DoCmd(CM_SELLINE); Exit; End;
      End;
    End;
    If C = 'F' Then Begin DoCmd(CM_FINDFILES); Exit; End;
  End;
  KeyGlobal := False;
End;

{ entree rapide }
Function KeyQi(Fl, Vk, KCh : LongInt) : Boolean;
Begin
  KeyQi := True;
  If (Fl And KC_VIRTUALKEY) <> 0 Then
    Case Vk Of
      VK_ESC : Begin QiClose; Exit; End;
      VK_ENTER, VK_NEWLINE : Begin QiAccept; Exit; End;
      VK_UP : Begin If QiSel > 0 Then Dec(QiSel) Else QiSel := MaxI(0, QiN - 1); End;
      VK_DOWN : Begin If QiSel < QiN - 1 Then Inc(QiSel) Else QiSel := 0; End;
      VK_PAGEUP : QiSel := MaxI(0, QiSel - QIROWS);
      VK_PAGEDOWN : QiSel := MaxI(0, MinI(QiN - 1, QiSel + QIROWS));
    End;
  If QiSel < QiTop Then QiTop := QiSel;
  If QiSel >= QiTop + QIROWS Then QiTop := QiSel - QIROWS + 1;
  If FieldKey(QiField, Fl, Vk, KCh) Then
    If QiMode <> QM_INPUT Then QiFilter;
  Redraw;
End;

{ widget Rechercher }
Function KeyFind(W, Fl, Vk, KCh : LongInt) : Boolean;
{ Ln2 (et non L2) : une variable locale L2 cachait la fonction L2(Fr, En) ;
  OS2PC sautait sans message la parenthese et le mot Else qui suivaient, si
  bien que les deux If suivants s executaient aussi apres Tout remplacer
  (le message et la recherche suivante ecrasaient le compte). }
Var Sh, Al, Ct, Chg : Boolean; L1, C1, Ln2, C2 : LongInt; C : Char;
Begin
  KeyFind := True;
  Sh := (Fl And KC_SHIFT) <> 0;
  Al := (Fl And KC_ALT) <> 0;
  Ct := (Fl And KC_CTRL) <> 0;
  If (Fl And KC_VIRTUALKEY) <> 0 Then
    Case Vk Of
      VK_ESC :
        Begin
          FindOn := False; FindKbd := False;
          Redraw;
          Exit;
        End;
      VK_ENTER, VK_NEWLINE :
        Begin
          UndoBegin(W, False);
          If (FindFocus = 1) And ReplOn Then
          Begin
            If (Ct And Al) Or Al Then StatusMsg := IStr(ReplaceAllIn(W)) + L2(' occurrence(s) remplac'#130'e(s)', ' occurrence(s) replaced')
            Else ReplaceOne(W);
          End
          Else If Al And ReplOn Then StatusMsg := IStr(ReplaceAllIn(W)) + L2(' occurrence(s) remplac'#130'e(s)', ' occurrence(s) replaced')
          Else If Not FindNextIn(W, Sh) Then StatusMsg := L2('Aucun r'#130'sultat', 'No results');
          FindCount(W);
          Redraw;
          Exit;
        End;
      VK_TAB, VK_BACKTAB :
        Begin
          If ReplOn Then FindFocus := 1 - FindFocus;
          Redraw;
          Exit;
        End;
      VK_UP, VK_DOWN :
        Begin
          If Not FindNextIn(W, Vk = VK_UP) Then ;
          FindCount(W);
          Redraw;
          Exit;
        End;
    End;
  If Al And Not Ct Then
  Begin
    C := UpCase(Chr(KCh And 255));
    If C = 'C' Then FCase := Not FCase
    Else If C = 'W' Then FWord := Not FWord
    Else If C = 'R' Then FRegex := Not FRegex
    Else If C = 'L' Then FInSel := Not FInSel
    Else Begin KeyFind := False; Exit; End;
    FindCount(W);
    Redraw;
    Exit;
  End;
  If FindFocus = 0 Then
  Begin
    Chg := FieldKey(FindField, Fl, Vk, KCh);
    If Chg Then
    Begin
      FindStr := FindField.S;
      { recherche incrementale depuis le debut de la selection }
      If HasSel(W) Then
      Begin
        SelRange(W, L1, C1, Ln2, C2);
        CurTo(W, C1, L1, False);
      End;
      If FindStr <> '' Then If FindNextIn(W, False) Then ;
      FindCount(W);
    End;
  End
  Else
  Begin
    Chg := FieldKey(ReplField, Fl, Vk, KCh);
    If Chg Then ReplStr := ReplField.S;
  End;
  If Not Chg And (((Fl And KC_VIRTUALKEY) = 0) Or Ct) Then KeyFind := False;
  Redraw;
End;

Procedure ExplMove(D : LongInt);
Begin
  If NVis = 0 Then Exit;
  ExplSel := MaxI(0, MinI(NVis - 1, ExplSel + D));
End;

Function KeySide(Fl, Vk, KCh : LongInt) : Boolean;
Var N, K, I : LongInt; Chg : Boolean;
Begin
  KeySide := True;
  Case SideView Of
    VW_EXPLORER :
      Begin
        If (Fl And KC_VIRTUALKEY) <> 0 Then
        Begin
          If (ExplSel >= 0) And (ExplSel < NVis) Then N := Vis[ExplSel] Else N := -1;
          ExplFocus := True;
          Case Vk Of
            VK_UP : ExplMove(-1);
            VK_DOWN : ExplMove(1);
            VK_PAGEUP : ExplMove(-ExplRows);
            VK_PAGEDOWN : ExplMove(ExplRows);
            VK_HOME : ExplMove(-NVis);
            VK_END : ExplMove(NVis);
            VK_RIGHT :
              If (N >= 0) And Nodes[N].IsDir Then
              Begin
                If Not Nodes[N].Expanded Then OpenExplNode(ExplSel, True) Else ExplMove(1);
              End;
            VK_LEFT :
              If N >= 0 Then
              Begin
                If Nodes[N].IsDir And Nodes[N].Expanded Then OpenExplNode(ExplSel, True)
                Else If Nodes[N].Parent >= 0 Then
                  For K := 0 To NVis - 1 Do If Vis[K] = Nodes[N].Parent Then ExplSel := K;
              End;
            VK_ENTER, VK_NEWLINE : OpenExplNode(ExplSel, False);
            VK_SPACE : OpenExplNode(ExplSel, True);
            VK_DELETE : Begin CtxNode := -1; DoCmd(CM_EDELETE); End;
            VK_ESC : Focus := FA_EDITOR;
          Else
            If Vk = VK_F1 + 1 Then Begin CtxNode := -1; DoCmd(CM_ERENAME); End
            Else KeySide := False;
          End;
          Redraw;
          Exit;
        End;
        KeySide := False;
      End;
    VW_SEARCH :
      Begin
        If SFieldFocus < 0 Then
        Begin
          { arbre des resultats }
          If (Fl And KC_VIRTUALKEY) <> 0 Then
          Begin
            Case Vk Of
              VK_UP : If SSel > 0 Then Dec(SSel) Else SFieldFocus := 0;
              VK_DOWN : If SSel < NSRow - 1 Then Inc(SSel);
              VK_PAGEUP : SSel := ListMove(SSel, -MaxI(1, SVisR - 1), NSRow);
              VK_PAGEDOWN : SSel := ListMove(SSel, MaxI(1, SVisR - 1), NSRow);
              VK_HOME : SSel := ListMove(SSel, -NSRow, NSRow);
              VK_END : SSel := ListMove(SSel, NSRow, NSRow);
              VK_ENTER, VK_NEWLINE : OpenSearchRow(SSel, True);
              VK_SPACE : OpenSearchRow(SSel, False);
              VK_LEFT, VK_RIGHT :
                If (SSel >= 0) And (SSel < NSRow) And (SRow[SSel] < 0) Then
                Begin
                  SFOpen[-SRow[SSel] - 1] := Vk = VK_RIGHT;
                  SRowsBuild;
                End;
              VK_ESC : Focus := FA_EDITOR;
            Else
              KeySide := False;
            End;
            Redraw;
            Exit;
          End;
          KeySide := False;
          Exit;
        End;
        If (Fl And KC_VIRTUALKEY) <> 0 Then
          Case Vk Of
            VK_TAB, VK_BACKTAB :
              Begin
                Repeat
                  If Vk = VK_TAB Then SFieldFocus := (SFieldFocus + 1) Mod 4 Else SFieldFocus := (SFieldFocus + 3) Mod 4;
                Until (SFieldFocus = 0) Or ((SFieldFocus = 1) And SReplOn) Or ((SFieldFocus >= 2) And SDetails);
                Redraw;
                Exit;
              End;
            VK_DOWN :
              Begin
                If NSRow > 0 Then
                Begin
                  SFieldFocus := -1;
                  SSel := 0;
                End;
                Redraw;
                Exit;
              End;
            VK_ENTER, VK_NEWLINE :
              Begin
                If (SFieldFocus = 1) And ((Fl And KC_CTRL) <> 0) Then ReplaceAllFiles
                Else
                Begin
                  SearchStart;
                  If Not TestMode Then Dummy := WinStartTimer(Hab, Client, 10, 60);
                End;
                Redraw;
                Exit;
              End;
            VK_ESC :
              Begin
                Focus := FA_EDITOR;
                Redraw;
                Exit;
              End;
          End;
        If ((Fl And KC_ALT) <> 0) Then
        Begin
          Case UpCase(Chr(KCh And 255)) Of
            'C' : SCase := Not SCase;
            'W' : SWord := Not SWord;
            'R' : SRegex := Not SRegex;
          Else
            Begin
              KeySide := False;
              Exit;
            End;
          End;
          SearchStart;
          If Not TestMode Then Dummy := WinStartTimer(Hab, Client, 10, 60);
          Redraw;
          Exit;
        End;
        Case SFieldFocus Of
          0 : Chg := FieldKey(SFind, Fl, Vk, KCh);
          1 : Chg := FieldKey(SRepl, Fl, Vk, KCh);
          2 : Chg := FieldKey(SIncl, Fl, Vk, KCh);
        Else
          Chg := FieldKey(SExcl, Fl, Vk, KCh);
        End;
        { recherche pendant la frappe (comme VS Code) }
        If Chg And (SFieldFocus <> 1) Then
        Begin
          SearchStart;
          If Not TestMode Then Dummy := WinStartTimer(Hab, Client, 10, 60);
        End;
        If Not Chg And ((Fl And KC_CTRL) <> 0) Then KeySide := False;
        Redraw;
      End;
    VW_SCM :
      Begin
        If ScmSel >= 0 Then
        Begin
          If (Fl And KC_VIRTUALKEY) <> 0 Then
          Begin
            I := ScmSel;
            If (I >= 0) And (I < NScmRows) Then K := ScmRows[I] Else K := -3;
            Case Vk Of
              VK_UP : If ScmSel > 0 Then Dec(ScmSel) Else ScmSel := -1;
              VK_DOWN : If ScmSel < NScmRows - 1 Then Inc(ScmSel);
              VK_PAGEUP : ScmSel := ListMove(ScmSel, -MaxI(1, ScmVisR - 1), NScmRows);
              VK_PAGEDOWN : ScmSel := ListMove(ScmSel, MaxI(1, ScmVisR - 1), NScmRows);
              VK_HOME : ScmSel := ListMove(ScmSel, -NScmRows, NScmRows);
              VK_END : ScmSel := ListMove(ScmSel, NScmRows, NScmRows);
              VK_ENTER, VK_NEWLINE, VK_SPACE :
                If K = -1 Then Begin ScmStagedOpen := Not ScmStagedOpen; ScmRowsBuild; End
                Else If K = -2 Then Begin ScmChangesOpen := Not ScmChangesOpen; ScmRowsBuild; End
                Else If K >= 10000 Then ScmOpenChanges(K - 10000, True)
                Else If K >= 0 Then ScmOpenChanges(K, False);
              VK_DELETE : If (K >= 0) And (K < 10000) Then GitDiscard(K);
              VK_ESC : Focus := FA_EDITOR;
            Else
              KeySide := False;
            End;
            Redraw;
            Exit;
          End;
          I := ScmSel;
          If (I >= 0) And (I < NScmRows) Then K := ScmRows[I] Else K := -3;
          If (KCh = Ord('+')) And (K >= 0) And (K < 10000) Then GitStage(K)
          Else If (KCh = Ord('-')) And (K >= 10000) Then GitUnstage(K - 10000)
          Else KeySide := False;
          Redraw;
          Exit;
        End;
        If ((Fl And KC_VIRTUALKEY) <> 0) And (Vk = VK_DOWN) Then
        Begin
          If NScmRows > 0 Then ScmSel := 0;
          Redraw;
          Exit;
        End;
        If ((Fl And KC_VIRTUALKEY) <> 0) And (Vk = VK_ESC) Then
        Begin
          Focus := FA_EDITOR;
          Redraw;
          Exit;
        End;
        If ScmMsgY < 0 Then Begin KeySide := False; Exit; End;
        Chg := FieldKey(ScmMsg, Fl, Vk, KCh);
        If Not Chg And ((Fl And KC_CTRL) <> 0) Then KeySide := False;
        RedrawSide;
      End;
    VW_RUN :
      Begin
        { lancements (launch.json) puis taches (tasks.json) : fleches, Page, Debut, Fin, Entree }
        If (Fl And KC_VIRTUALKEY) = 0 Then Begin KeySide := False; Exit; End;
        N := NLaunches + NTasks;
        Case Vk Of
          VK_UP : RunSel := ListMove(RunSel, -1, N);
          VK_DOWN : RunSel := ListMove(RunSel, 1, N);
          VK_PAGEUP : RunSel := ListMove(RunSel, -8, N);
          VK_PAGEDOWN : RunSel := ListMove(RunSel, 8, N);
          VK_HOME : RunSel := ListMove(RunSel, -N, N);
          VK_END : RunSel := ListMove(RunSel, N, N);
          VK_ENTER, VK_NEWLINE, VK_SPACE :
            If RunSel >= 0 Then RunPick(RunSel) Else RunActive(False);
          VK_ESC : Focus := FA_EDITOR;
        Else
          Begin
            KeySide := False;
            Exit;
          End;
        End;
        Redraw;
      End;
    VW_EXT :
      Begin
        { extensions installees : fleches, Page, Debut, Fin ; Entree = detail (comme le clic) }
        If (Fl And KC_VIRTUALKEY) = 0 Then Begin KeySide := False; Exit; End;
        Case Vk Of
          VK_UP : ExtPick(ListMove(ExtSel, -1, NEXT));
          VK_DOWN : ExtPick(ListMove(ExtSel, 1, NEXT));
          VK_PAGEUP : ExtPick(ListMove(ExtSel, -MaxI(1, ExtVisR - 1), NEXT));
          VK_PAGEDOWN : ExtPick(ListMove(ExtSel, MaxI(1, ExtVisR - 1), NEXT));
          VK_HOME : ExtPick(ListMove(ExtSel, -NEXT, NEXT));
          VK_END : ExtPick(ListMove(ExtSel, NEXT, NEXT));
          VK_ENTER, VK_NEWLINE, VK_SPACE : ExtPick(ExtSel);
          VK_ESC : Focus := FA_EDITOR;
        Else
          Begin
            KeySide := False;
            Exit;
          End;
        End;
        Redraw;
      End;
  Else
    If ((Fl And KC_VIRTUALKEY) <> 0) And (Vk = VK_ESC) Then Begin Focus := FA_EDITOR; Redraw; End
    Else KeySide := False;
  End;
End;

Function KeyPanel(Fl, Vk, KCh : LongInt) : Boolean;
Var T, K, N : LongInt; S, A : String; Ct : Boolean;
Begin
  KeyPanel := True;
  Ct := (Fl And KC_CTRL) <> 0;
  If PanTab = PN_PROBLEMS Then
  Begin
    If (Fl And KC_VIRTUALKEY) = 0 Then Begin KeyPanel := False; Exit; End;
    Case Vk Of
      VK_UP : If ProbSel > 0 Then Dec(ProbSel);
      VK_DOWN : If ProbSel < NProbs - 1 Then Inc(ProbSel);
      VK_ENTER, VK_NEWLINE : OpenProblem(ProbSel);
      VK_ESC : Focus := FA_EDITOR;
    Else
      KeyPanel := False;
    End;
    Redraw;
    Exit;
  End;
  If PanTab = PN_OUTPUT Then
  Begin
    If (Fl And KC_VIRTUALKEY) = 0 Then Begin KeyPanel := False; Exit; End;
    If OutTop < 0 Then OutTop := MaxI(0, NOutLog - (PanY2 - PanY1 - PANH0) Div 16);
    Case Vk Of
      VK_UP : If OutTop > 0 Then Dec(OutTop);
      VK_DOWN : Inc(OutTop);
      VK_PAGEUP : OutTop := MaxI(0, OutTop - 8);
      VK_PAGEDOWN : OutTop := OutTop + 8;
      VK_ESC : Focus := FA_EDITOR;
    Else
      KeyPanel := False;
    End;
    RedrawPanel;
    Exit;
  End;
  T := CurTerm;
  If T < 0 Then Begin KeyPanel := False; Exit; End;
  { defilement }
  If ((Fl And KC_VIRTUALKEY) <> 0) And ((Fl And KC_SHIFT) <> 0) And ((Vk = VK_PAGEUP) Or (Vk = VK_PAGEDOWN)) Then
  Begin
    N := (PanY2 - PanY1 - PANH0 - SPLW) Div 16;
    If Terms[T].Top < 0 Then Terms[T].Top := MaxI(0, Terms[T].NL - N);
    If Vk = VK_PAGEUP Then Terms[T].Top := MaxI(0, Terms[T].Top - N)
    Else
    Begin
      Terms[T].Top := Terms[T].Top + N;
      If Terms[T].Top >= Terms[T].NL - N Then Terms[T].Top := -1;
    End;
    RedrawPanel;
    Exit;
  End;
  If Terms[T].Top >= 0 Then Terms[T].Top := -1;
  If Terms[T].Dead Or ((Terms[T].Kind = TK_TASK) And Not Terms[T].Busy) Then
  Begin
    { "appuyez sur une touche pour le fermer" }
    CloseTerm(T);
    If CurTerm < 0 Then
    Begin
      PanelOn := False;
      Focus := FA_EDITOR;
    End;
    Redraw;
    Exit;
  End;
  If Terms[T].Kind = TK_TASK Then
  Begin
    If Ct And (UpCase(Chr(KCh And 255)) = 'C') Or (KCh = 3) Then TermKillJob(T);
    Exit;
  End;
  If Terms[T].Kind = TK_PTY Then
  Begin
    S := '';
    If (Fl And KC_VIRTUALKEY) <> 0 Then
      Case Vk Of
        VK_ENTER, VK_NEWLINE : S := #13;
        VK_BACKSPACE : S := #8;
        VK_TAB : S := #9;
        VK_ESC : S := #27;
        VK_UP : S := #27'[A';
        VK_DOWN : S := #27'[B';
        VK_RIGHT : S := #27'[C';
        VK_LEFT : S := #27'[D';
        VK_HOME : S := #27'[H';
        VK_END : S := #27'[F';
        VK_DELETE : S := #27'[3~';
        VK_SPACE : S := ' ';
      End;
    If (S = '') And Ct And (KCh > 0) Then
    Begin
      K := Ord(UpCase(Chr(KCh And 255)));
      If (K >= 65) And (K <= 90) Then S := Chr(K - 64)
      Else If (KCh >= 1) And (KCh <= 26) Then S := Chr(KCh);
    End
    Else If (S = '') And ((Fl And KC_CHAR) <> 0) And (KCh >= 32) And (KCh < 256) Then
    Begin
      { le pseudo-terminal recoit de l'UTF-8 }
      A := Chr(KCh);
      If KCh >= 128 Then A := Cp850ToUtf8(A);
      S := A;
    End;
    If S = '' Then Begin KeyPanel := False; Exit; End;
    PtySend(T, S);
    Exit;
  End;
  { terminal simple : ligne editee ici }
  If Terms[T].Busy Then
  Begin
    If Ct And (UpCase(Chr(KCh And 255)) = 'C') Or (KCh = 3) Then TermKillJob(T);
    Exit;
  End;
  If ((Fl And KC_VIRTUALKEY) <> 0) And ((Vk = VK_ENTER) Or (Vk = VK_NEWLINE)) Then
  Begin
    S := Trim(Terms[T].Line);
    TermWriteLn(T, Terms[T].Line);
    Terms[T].Line := '';
    A := UpStr(S);
    If (A = 'CLS') Or (A = 'CLEAR') Then
    Begin
      TermReset(T);
      TermWrite(T, '[' + AddSlash(Terms[T].Dir) + '] ');
    End
    Else If A = 'EXIT' Then
    Begin
      CloseTerm(T);
      If CurTerm < 0 Then Begin PanelOn := False; Focus := FA_EDITOR; End;
    End
    Else If (Copy(A, 1, 3) = 'CD ') Or (Copy(A, 1, 3) = 'CD\') Or (A = 'CD..') Then
    Begin
      S := Trim(Copy(S, 3, 255));
      If (Length(S) >= 2) And (S[2] = ':') Then S := FullPath(S)
      Else If (S <> '') And (S[1] = '\') Then S := FullPath(Copy(Terms[T].Dir, 1, 2) + S)
      Else S := FullPath(AddSlash(Terms[T].Dir) + S);
      If IsDir(S) Then Terms[T].Dir := AddSlash(S)
      Else TermWriteLn(T, L2('Chemin introuvable.', 'The system cannot find the path specified.'));
      TermWrite(T, '[' + AddSlash(Terms[T].Dir) + '] ');
    End
    Else If S = '' Then TermWrite(T, '[' + AddSlash(Terms[T].Dir) + '] ')
    Else
    Begin
      JobQueue(CmdExe, '/C ' + S, Terms[T].Dir, JP_SIMPLE, T, '', '', False);
      JobPoll;
    End;
    RedrawPanel;
    Exit;
  End;
  If ((Fl And KC_VIRTUALKEY) <> 0) And (Vk = VK_BACKSPACE) Then
  Begin
    If Terms[T].Line <> '' Then Delete(Terms[T].Line, Length(Terms[T].Line), 1);
    RedrawPanel;
    Exit;
  End;
  If ((Fl And KC_VIRTUALKEY) <> 0) And (Vk = VK_SPACE) Then KCh := 32
  Else If (Fl And KC_CHAR) = 0 Then Begin KeyPanel := False; Exit; End;
  If (KCh >= 32) And (KCh < 256) And Not Ct And (Length(Terms[T].Line) < 200) Then Terms[T].Line := Terms[T].Line + Chr(KCh)
  Else KeyPanel := False;
  RedrawPanel;
End;

{ ==================================================================== }
{ Fenetre deja ouverte : demandes d'un autre CODE (--reuse-window)       }
{ ==================================================================== }

Procedure IpcHandle;
Var L, K, P, W, Ln, Cl : LongInt; S, A, B : String; C : Char;
Begin
  If IpcMem = 0 Then Exit;
  L := RdL(IpcMem + 12);
  S := '';
  For K := 0 To L - 1 Do
  Begin
    C := Chr(RdB(IpcMem + 16 + K));
    If C <> #10 Then
    Begin
      If Length(S) < 255 Then S := S + C;
      Continue;
    End;
    A := Copy(S, 3, 255);
    Case S[1] Of
      'F' : If OpenFile(A) >= 0 Then Focus := FA_EDITOR;
      'G' :
        Begin
          P := Pos('|', A);
          B := Copy(A, P + 1, 255);
          A := Copy(A, 1, P - 1);
          P := Pos('|', B);
          Ln := StrToInt(Copy(B, 1, P - 1), 1); Cl := StrToInt(Copy(B, P + 1, 9), 1);
          W := OpenFile(A);
          If W >= 0 Then GotoLineCol(W, MaxI(0, Ln - 1), MaxI(0, Cl - 1));
          Focus := FA_EDITOR;
        End;
      'O' : If QueryQuit And CloseAll(False) Then OpenFolder(A);
      'A' : Begin AddRoot(A, ''); WorkspaceChanged; End;
      'W' : If QueryQuit And CloseAll(False) Then If OpenWorkspace(A) Then ;
      'D' :
        Begin
          P := Pos('|', A);
          W := DiffFiles(Copy(A, 1, P - 1), Copy(A, P + 1, 255), '');
          If W >= 0 Then ShowDoc(CurGrp, W, False);
        End;
    End;
    S := '';
  End;
  WrL(IpcMem + 12, 0);
  Dummy := WinSetActiveWindow(HWND_DESKTOP, Frame);
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
  UpdateTitle;
  Redraw;
End;

{ ==================================================================== }
{ Fenetre principale                                                    }
{ ==================================================================== }

Procedure SaveWinPos;
Var P : Array[0..8] Of LongInt;
Begin
  If FullOn Or (Frame = 0) Then Exit;
  FillChar(P, SizeOf(P), 0);
  If WinQueryWindowPos(Frame, LongInt(@P)) <> 0 Then
    If (P[0] And $400) = 0 Then
    Begin
      WinPosX := P[4]; WinPosY := P[3]; WinPosW := P[2]; WinPosH := P[1];
    End;
End;

Procedure AutoSaveNow;
Var K : LongInt;
Begin
  For K := 0 To MAXDOC - 1 Do
    If Docs[K].Used And (Docs[K].Kind = DK_TEXT) And Docs[K].Modified And (Docs[K].FileName <> '') And
       Not Docs[K].ReadOnly And Not Docs[K].GitTmp Then
      If SaveFile(K, Docs[K].FileName) Then ;
  If ScmRoot <> '' Then ScmRefresh;
End;

Procedure PtyTimer;
Var T : LongInt; Any, Alive : Boolean;
Begin
  Any := False; Alive := False;
  For T := 0 To MAXTERM - 1 Do
    If Terms[T].Used And (Terms[T].Pty >= 0) Then
    Begin
      Alive := True;
      If PollPty(T) Then Any := True;
    End;
  If Any Then RedrawPanel;
  If Not Alive Then Dummy := WinStopTimer(Hab, Client, 9);
End;

Function MainProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Rc : Array[0..3] Of LongInt; Fl, Vk, KCh, Sc, W, Seq0 : LongInt; Done : Boolean;
Begin
  MainProc := 0;
  Case Msg Of
    WM_SIZE :
      Begin
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        CW := Rc[2]; CH := Rc[3];
        Layout;
        W := ActEdit;
        If W >= 0 Then ShowCursor(W);
      End;
    WM_PAINT : PaintAll(H);
    WM_TIMER :
      Case Mp1 And $FFFF Of
        7 : JobPoll;
        8 : RunPoll;
        9 : PtyTimer;
        10 :
          Begin
            SearchStep;
            If Not SBusy Then Dummy := WinStopTimer(Hab, Client, 10);
            RedrawSide;
            RedrawStatus;
          End;
        11 :
          Begin
            Dummy := WinStopTimer(Hab, Client, 11);
            AutoSaveNow;
            Redraw;
          End;
        12 : ChatTimer;
      Else
        MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
      End;
    WM_BUTTON1DOWN :
      Begin
        If InModal > 0 Then Exit;
        If WinQueryActiveWindow(HWND_DESKTOP) <> Frame Then Dummy := WinSetActiveWindow(HWND_DESKTOP, Frame);
        Dummy := WinSetFocus(HWND_DESKTOP, H);
        ButtonDown(S16(Mp1), CH - 1 - S16(Mp1 Shr 16), False, (Hi16(Mp2) And KC_SHIFT) <> 0);
        UpdateMenus;
        MainProc := 1;
      End;
    WM_BUTTON1DBLCLK :
      Begin
        If InModal > 0 Then Exit;
        ButtonDown(S16(Mp1), CH - 1 - S16(Mp1 Shr 16), True, False);
        MainProc := 1;
      End;
    WM_BUTTON1UP :
      Begin
        ButtonUp;
        MainProc := 1;
      End;
    WM_BUTTON2DOWN :
      Begin
        If InModal > 0 Then Exit;
        If WinQueryActiveWindow(HWND_DESKTOP) <> Frame Then Dummy := WinSetActiveWindow(HWND_DESKTOP, Frame);
        Button2(S16(Mp1), CH - 1 - S16(Mp1 Shr 16), S16(Mp1), S16(Mp1 Shr 16));
        MainProc := 1;
      End;
    WM_MOUSEMOVE :
      Begin
        If Drag <> DG_NONE Then MouseMove(S16(Mp1), CH - 1 - S16(Mp1 Shr 16));
        MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
      End;
    WM_REACTIVATE :
      Begin
        If (InModal = 0) And (RunSes < 0) Then
        Begin
          If WinQueryActiveWindow(HWND_DESKTOP) <> Frame Then Dummy := WinSetActiveWindow(HWND_DESKTOP, Frame);
          Dummy := WinInvalidateRect(Frame, 0, 0);
        End;
        MainProc := 1;
      End;
    WM_VSCIPC : IpcHandle;
    WM_COMMAND :
      Begin
        If InModal > 0 Then Exit;
        DoCmd(Lo16(Mp1));
      End;
    WM_CHAR :
      Begin
        Fl := Lo16(Mp1); Vk := Hi16(Mp2); KCh := Lo16(Mp2);
        Sc := (Mp1 Shr 24) And 255;
        If ((Fl And KC_KEYUP) <> 0) Or (InModal > 0) Then
        Begin
          MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
          Exit;
        End;
        Seq0 := EditSeq;
        If QiOn Then Done := KeyQi(Fl, Vk, KCh)
        Else
        Begin
          Done := KeyGlobal(Fl, Vk, KCh, Sc);
          If Not Done Then
          Begin
            W := ActEdit;
            Case Focus Of
              FA_SIDE : If SideOn Then Done := KeySide(Fl, Vk, KCh);
              FA_PANEL : If PanelOn Then Done := KeyPanel(Fl, Vk, KCh);
              FA_CHAT : If ChatOn Then Done := KeyChat(Fl, Vk, KCh);
            Else
              If W >= 0 Then
              Begin
                If FindOn And FindKbd Then Done := KeyFind(W, Fl, Vk, KCh);
                If Not Done Then
                Begin
                  If FindKbd And ((Fl And KC_VIRTUALKEY) <> 0) And (Vk <> VK_ESC) Then FindKbd := False;
                  Done := KeyEdit(W, Fl, Vk, KCh);
                End;
              End
              Else If (ActDoc >= 0) And ((Fl And KC_VIRTUALKEY) <> 0) And (Docs[ActDoc].Kind = DK_EXTINFO) Then
              Begin
                { page de details d'une extension : defilement du corps }
                Done := True;
                Case Vk Of
                  VK_UP : ExtInfoTop := MaxI(0, ExtInfoTop - 1);
                  VK_DOWN : ExtInfoTop := MaxI(0, MinI(ExtInfoRows - ExtInfoVis, ExtInfoTop + 1));
                  VK_PAGEUP : ExtInfoCmd(3);
                  VK_PAGEDOWN : ExtInfoCmd(4);
                  VK_HOME : ExtInfoTop := 0;
                  VK_END : ExtInfoTop := MaxI(0, ExtInfoRows - ExtInfoVis);
                Else
                  Done := False;
                End;
              End
              Else If (ActDoc >= 0) And ((Fl And KC_VIRTUALKEY) <> 0) Then
              Begin
                { diff : defilement }
                W := ActDoc;
                Done := True;
                Case Vk Of
                  VK_UP : If Docs[W].TopL > 0 Then Dec(Docs[W].TopL);
                  VK_DOWN : If Docs[W].TopL < MaxI(0, Docs[W].DiffRows - 1) Then Inc(Docs[W].TopL);
                  VK_PAGEUP : Docs[W].TopL := MaxI(0, Docs[W].TopL - Rows(CurGrp));
                  VK_PAGEDOWN : Docs[W].TopL := MaxI(0, MinI(Docs[W].DiffRows - 1, Docs[W].TopL + Rows(CurGrp)));
                  VK_HOME : Docs[W].TopL := 0;
                  VK_END : Docs[W].TopL := MaxI(0, Docs[W].DiffRows - Rows(CurGrp));
                  VK_LEFT : Docs[W].LeftC := MaxI(0, Docs[W].LeftC - 8);
                  VK_RIGHT : Docs[W].LeftC := MinI(MAXLEN, Docs[W].LeftC + 8);
                Else
                  Done := False;
                End;
              End;
            End;
          End;
        End;
        If Done Then
        Begin
          If (Seq0 <> EditSeq) Or (Focus = FA_EDITOR) Then
          Begin
            UpdateTitle;
            RedrawEditors;
          End;
          If Seq0 <> EditSeq Then UpdateMenus;
          MainProc := 1;
        End
        Else MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
      End;
    WM_CLOSE :
      Begin
        If InModal > 0 Then Exit;
        If Not QueryQuit Then Exit;
        SaveWinPos;
        IniSave;
        Dummy := WinPostMsg(H, WM_QUIT, 0, 0);
      End;
  Else
    MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

{ ==================================================================== }
{ CODE /TEST : essais internes (sans fenetre, sortie standard et COM1)  }
{ ==================================================================== }

Var
  TPass, TFail : LongInt;
  TD : String;                         { dossier des fichiers d'essai }

Procedure TCheck(Name : String; Ok : Boolean);
Begin
  If Ok Then
  Begin
    Inc(TPass);
    Log('OK    ' + Name);
  End
  Else
  Begin
    Inc(TFail);
    Log('ECHEC ' + Name);
  End;
End;

Procedure TEq(Name, Got, Exp : String);
Begin
  If Got = Exp Then TCheck(Name, True)
  Else
  Begin
    TCheck(Name, False);
    Log('      obtenu  : [' + Got + ']');
    Log('      attendu : [' + Exp + ']');
  End;
End;

Procedure TNum(Name : String; Got, Exp : LongInt);
Begin
  If Got = Exp Then TCheck(Name, True)
  Else
  Begin
    TCheck(Name, False);
    Log('      obtenu ' + IStr(Got) + ', attendu ' + IStr(Exp));
  End;
End;

{ ecrire S tel quel (octets) dans N }
Procedure WRaw(N, S : String);
Var F : File; Put : LongInt;
Begin
  Assign(F, N);
  {$I-} Rewrite(F, 1); {$I+}
  If IOResult <> 0 Then
  Begin
    Log('      impossible de creer ' + N);
    Exit;
  End;
  If Length(S) > 0 Then BlockWrite(F, S[1], Length(S), Put);
  Close(F);
  If IOResult <> 0 Then ;
End;

{ ajouter S a la fin de N }
Procedure WAdd(N, S : String);
Var F : File; Put : LongInt;
Begin
  Assign(F, N);
  {$I-} Reset(F, 1); {$I+}
  If IOResult <> 0 Then Exit;
  Seek(F, FileSize(F));
  If Length(S) > 0 Then BlockWrite(F, S[1], Length(S), Put);
  Close(F);
  If IOResult <> 0 Then ;
End;

{ lire les 255 premiers octets de N }
Function RRaw(N : String) : String;
Var F : File; Got, K : LongInt; S : String;
Begin
  RRaw := '';
  Assign(F, N);
  {$I-} Reset(F, 1); {$I+}
  If IOResult <> 0 Then Exit;
  S := '';
  {$I-} BlockRead(F, RdBuf, 255, Got); {$I+}
  If IOResult <> 0 Then Got := 0;
  Close(F);
  For K := 0 To Got - 1 Do S := S + Chr(RdBuf[K]);
  RRaw := S;
End;

{ document de lignes separees par | }
Function MkDoc(S : String; Lang : LongInt) : LongInt;
Var W, K : LongInt; L : String;
Begin
  W := NewDocOf(DK_TEXT, 256);
  MkDoc := W;
  If W < 0 Then Exit;
  L := '';
  For K := 1 To Length(S) Do
    If S[K] = '|' Then
    Begin
      If DocIns(W, Docs[W].NLines, L) Then ;
      L := '';
    End
    Else L := L + S[K];
  If DocIns(W, Docs[W].NLines, L) Then ;
  Docs[W].Lang := Lang;
  Docs[W].CX := 0; Docs[W].CY := 0;
End;

Function DocText(W : LongInt) : String;
Var K : LongInt; S : String;
Begin
  S := '';
  For K := 0 To Docs[W].NLines - 1 Do
  Begin
    If K > 0 Then S := S + '|';
    S := S + GetLine(W, K);
  End;
  DocText := S;
End;

Procedure Cli(S : String);
Begin
  CliSplit('code ' + S);
  CliParse(1, False);
End;

Procedure TestCli;
Var N : String; L, C : LongInt;
Begin
  Log('--- Ligne de commande ---');
  CliCwd := 'C:\PROJ';
  Cli('.');
  TNum('code . : un dossier', NCliDirs, 1);
  TCheck('code . : dossier courant', SameName(AddSlash(CliDirs[0]), 'C:\PROJ\'));
  TNum('code . : aucun fichier', NCliFiles, 0);
  Cli('-g src\main.pas:12:5');
  TNum('-g : un fichier', NCliFiles, 1);
  TCheck('-g : chemin relatif complete', SameName(CliFiles[0], 'C:\PROJ\src\main.pas'));
  TNum('-g : ligne', CliLine[0], 12);
  TNum('-g : colonne', CliCol[0], 5);
  Cli('--goto f.txt:7');
  TNum('--goto fichier:ligne', CliLine[0], 7);
  TNum('--goto sans colonne', CliCol[0], 0);
  Cli('f.txt:7');
  TEq('sans --goto : ":7" fait partie du nom', CliFiles[0], 'C:\PROJ\f.txt:7');
  Cli('-d a.txt b.txt');
  TCheck('-d : comparaison', CliDiff And SameName(CliDiffA, 'C:\PROJ\a.txt') And SameName(CliDiffB, 'C:\PROJ\b.txt'));
  Cli('--merge un.txt deux.txt base.txt res.txt');
  TCheck('-m : fusion a trois voies', CliMergeOn And SameName(NameOf(CliMerge[2]), 'base.txt') And SameName(NameOf(CliMerge[3]), 'res.txt'));
  Cli('--locale=en');
  TEq('--locale=en', CliLocale, 'en');
  Cli('--locale FR');
  TEq('--locale fr', CliLocale, 'fr');
  Cli('/?');
  TCheck('/? = --help', CliHelp);
  Cli('-h');
  TCheck('-h', CliHelp);
  Cli('/V');
  TCheck('/V = --version', CliVersion);
  Cli('--frobnicate');
  TCheck('option inconnue : avertissement', (NCliWarn = 1) And (Pos('frobnicate', CliWarn[0]) > 0));
  Cli('--disable-gpu');
  TCheck('--disable-gpu : ignoree avec avertissement', NCliWarn = 1);
  Cli('"C:\Mes Projets\a b.txt"');
  TEq('chemin entre guillemets avec blancs', CliFiles[0], 'C:\Mes Projets\a b.txt');
  Cli('-n -r -w -s');
  TCheck('-n -r -w -s', CliNew And CliReuse And CliWait And CliStatus);
  Cli('-a ..\autre');
  TCheck('-a dossier relatif', (NCliAdd = 1) And SameName(CliAdd[0], 'C:\autre'));
  Cli('-');
  TCheck('- : entree standard', CliStdin);
  Cli('--list-extensions --show-versions --category Themes');
  TCheck('--list-extensions --show-versions --category', CliListExt And CliShowVer And (CliCategory = 'Themes'));
  Cli('--install-extension ms-python.python');
  TEq('--install-extension', CliInstall, 'ms-python.python');
  Cli('--user-data-dir D:\DONNEES');
  TCheck('--user-data-dir', SameName(CliUserData, 'D:\DONNEES'));
  Cli('f1.txt f2.txt sous\');
  TCheck('deux fichiers et un dossier', (NCliFiles = 2) And (NCliDirs = 1));
  Cli('--diff seul.txt');
  TCheck('--diff sans 2e fichier : erreur', CliErr <> '');
  Cli('/test');
  TCheck('/test', CliTest);
  Cli('--profile Essai --disable-extensions');
  TCheck('--profile, --disable-extensions', (CliProfile = 'Essai') And CliDisableExt);
  Cli('projet.code-workspace');
  TCheck('fichier .code-workspace en argument', (NCliFiles = 1) And (UpStr(ExtOf(CliFiles[0])) = '.CODE-WORKSPACE'));
  SplitGoto('C:\a.txt:3', N, L, C);
  TCheck('SplitGoto lecteur + ligne', (N = 'C:\a.txt') And (L = 3) And (C = 0));
  SplitGoto('C:\a.txt', N, L, C);
  TCheck('SplitGoto sans ligne', (N = 'C:\a.txt') And (L = 0));
  CliHelpText;
  TCheck('--help : texte d''aide', (NHelp > 20) And (Pos('--diff', HelpL[6] + HelpL[7] + HelpL[8] + HelpL[9]) > 0));
  CliCwd := '';
End;

Procedure TestJson;
Var R, A, C, R2 : LongInt;
Begin
  Log('--- JSON avec commentaires ---');
  R := JsonParseStr('{ // commentaire'#13#10' "a": 1, /* bloc */ "b": [1, 2, ], "c": {"d": "x\u00e9", "e": true}, }');
  TCheck('JSON : commentaires et virgules finales acceptes', R >= 0);
  If R < 0 Then Log('      ' + JErr);
  TNum('JSON : nombre', JNum(R, 'a', 0), 1);
  TNum('JSON : tableau', JCount(JGet(R, 'b')), 2);
  TEq('JSON : \u00e9 -> 850', JStr(JGet(R, 'c'), 'd', ''), 'x'#130);
  TCheck('JSON : booleen', JBool(JGet(R, 'c'), 'e', False));
  R := JsonParseStr('{"a": }');
  TCheck('JSON mal forme : erreur', (R < 0) And (JErr <> ''));
  R := JsonParseStr('{"editor": {"tabSize": 2}}');
  C := JSetting(R, 'editor.tabSize');
  TCheck('JSetting : forme imbriquee', (C >= 0) And (JN[C].Val = '2'));
  R := JsonParseStr('{"editor.tabSize": 3}');
  C := JSetting(R, 'editor.tabSize');
  TCheck('JSetting : forme a points', (C >= 0) And (JN[C].Val = '3'));
  R := JsonParseStr('{"args": ["a b", "c", "-o:\"x\""]}');
  TEq('JJoin avec guillemets', JJoin(JGet(R, 'args'), True), '"a b" c -o:"x"');
  { ecriture puis relecture }
  R := JsonParseStr('{"a": 1}');
  JSetKey(R, 'files.exclude', 6, '**/*.OBJ,**/*.EXE');
  JSetKey(R, 'editor.tabSize', 3, '2');
  JSetKey(R, 'texte', 2, 'caf'#130' "cit'#130'"');
  JSetKey(R, 'editor.wordWrap', 2, 'on');
  TCheck('JSaveFile', JSaveFile(R, TD + 'W.JSN'));
  R2 := JsonParseFile(TD + 'W.JSN');
  TCheck('relecture du fichier ecrit', R2 >= 0);
  TNum('relecture : nombre', JNum(R2, 'editor.tabSize', 0), 2);
  TEq('relecture : liste de motifs', GlobsOf(JGet(R2, 'files.exclude')), '**/*.OBJ,**/*.EXE');
  TEq('relecture : chaine accentuee (UTF-8)', JStr(R2, 'texte', ''), 'caf'#130' "cit'#130'"');
  TCheck('fichier ecrit en UTF-8', Pos(#$C3#$A9, RRaw(TD + 'W.JSN')) > 0);
  { parametres }
  WRaw(TD + 'SET.JSN', '// parametres d''essai'#13#10'{'#13#10'  "editor.tabSize": 2,'#13#10'  "editor.insertSpaces": false,'#13#10 +
       '  "editor.wordWrap": "on", "files.eol": "\n", "files.encoding": "cp850",'#13#10);
  WAdd(TD + 'SET.JSN', 
       '  "files.autoSave": "afterDelay", "editor.lineNumbers": "off",'#13#10 +
       '  "files.exclude": { "**/*.OBJ": true, "**/TMP": false, },'#13#10 +
       '  "terminal.integrated.cwd": "D:\\", /* fin */'#13#10'}'#13#10);
  SetDefaults;
  TCheck('ApplySettingsFile', ApplySettingsFile(TD + 'SET.JSN'));
  If SetErr <> '' Then Log('      ' + SetErr);
  TNum('editor.tabSize', SetTabSize, 2);
  TCheck('editor.insertSpaces', Not SetInsertSpaces);
  TCheck('editor.wordWrap', SetWordWrap);
  TNum('files.eol "\n"', SetEol, EL_LF);
  TNum('files.encoding cp850', SetEnc, EN_CP850);
  TCheck('files.autoSave afterDelay', SetAutoSave);
  TCheck('editor.lineNumbers off', Not SetLineNumbers);
  TCheck('files.exclude : fusion avec les motifs par defaut', (Pos('**/*.OBJ', SetFilesExclude) > 0) And (Pos('**/.git', SetFilesExclude) > 0));
  TCheck('files.exclude : motif "false" ignore', Pos('TMP', SetFilesExclude) = 0);
  TEq('terminal.integrated.cwd', SetTermCwd, 'D:\');
  SetDefaults;
  A := 0;
End;

Procedure TestWorkspace;
Var P, Ar, Dr : String; K : LongInt;
Begin
  Log('--- Dossier, taches, lancement, espace de travail ---');
  WRaw(TD + 'TASKS.JSN', '{'#13#10'  // taches'#13#10'  "version": "2.0.0",'#13#10'  "tasks": ['#13#10 +
       '    { "label": "Construire", "type": "shell", "command": "OS2PC", "args": ["-w", "${file}"],'#13#10);
  WAdd(TD + 'TASKS.JSN', '      "group": { "kind": "build", "isDefault": true }, "problemMatcher": ["$msCompile"] },'#13#10);
  WAdd(TD + 'TASKS.JSN', '    { "label": "Essais", "type": "process", "command": "CMD", "args": ["/C", "ECHO ok"],'#13#10 +
       '      "options": { "cwd": "${workspaceFolder}\\SUB" }, "group": "test", "problemMatcher": [] },'#13#10'  ]'#13#10'}');
  WRaw(TD + 'LAUNCH.JSN', '{ "version": "0.2.0", "configurations": [ { "name": "Lancer", "program": "${workspaceFolder}\\A.EXE",'#13#10 +
       ' "args": ["1", "deux mots"], "cwd": "${workspaceFolder}", "preLaunchTask": "Construire" }, ] }');
  WRaw(TD + 'SETTINGS.JSN', '{ "editor.tabSize": 3 }');
  OpenFolder(TD);
  TNum('OpenFolder : une racine', NRoots, 1);
  TNum('SETTINGS.JSN du dossier applique', SetTabSize, 3);
  TNum('tasks.json : deux taches', NTasks, 2);
  If TaskErr <> '' Then Log('      ' + TaskErr);
  TEq('tasks.json : label', Tasks[0].Lbl, 'Construire');
  TNum('tache de generation par defaut', DefaultBuildTask, 0);
  TCheck('problemMatcher [] : pas d''analyse', Tasks[0].Parse And Not Tasks[1].Parse);
  TaskCmdLine(0, P, Ar, Dr);
  TCheck('tache shell : CMD /C', (Pos('CMD', UpStr(P)) > 0) And (Copy(Ar, 1, 9) = '/C OS2PC '));
  TaskCmdLine(1, P, Ar, Dr);
  TCheck('tache process : options.cwd et ${workspaceFolder}', SameName(Dr, TD + 'SUB') And (Ar = '/C "ECHO ok"'));
  TNum('launch.json : une configuration', NLaunches, 1);
  TEq('launch.json : preLaunchTask', Launches[0].PreTask, 'Construire');
  TEq('launch.json : args', Launches[0].Args, '1 "deux mots"');
  TEq('${workspaceFolderBasename}', ExpandVars('${workspaceFolderBasename}'), 'VSCTEST');
  TCheck('${workspaceFolder}', SameName(ExpandVars('${workspaceFolder}\x'), TD + 'x'));
  TEq('${pathSeparator} ${env:XYZZY}', ExpandVars('[${pathSeparator}${env:XYZZY}]'), '[\]');
  { espace de travail a plusieurs dossiers }
  WRaw(TD + 'T.CWS', '{ "folders": [ { "path": "SUB" }, { "path": ".", "name": "Racine" } ], // deux'#13#10 +
       ' "settings": { "editor.tabSize": 8 } }');
  TCheck('OpenWorkspace', OpenWorkspace(TD + 'T.CWS'));
  TNum('espace de travail : deux dossiers', NRoots, 2);
  TEq('espace de travail : nom', RootName[1], 'Racine');
  TCheck('espace de travail : premier dossier', SameName(Roots[0], TD + 'SUB\'));
  K := SetTabSize;
  TNum('espace de travail : settings', K, 8);
  TCheck('SaveWorkspace', SaveWorkspace(TD + 'T2.CWS'));
  TCheck('relecture de l''espace enregistre', OpenWorkspace(TD + 'T2.CWS') And (NRoots = 2));
  OpenFolder(TD);
End;

{ clavardage : lecture des evenements JSON de ZeroCode et mise en rangees }
Procedure ChFeed(T : LongInt; Const S : String);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do WrB(Chats[T].Mem + CHBUF + K - 1, Ord(S[K]));
  ChL := Pointer(Chats[T].Mem + CHBUF);
  ChLN := Length(S);
  ChEvent(T);
End;

{ texte brut du message M (fins de ligne et pastille comprises) }
Function ChMsgText(T, M : LongInt) : String;
Var K : LongInt; R : String;
Begin
  R := '';
  For K := Chats[T].MStart[M] To MinI(Chats[T].MStart[M] + Chats[T].MLen[M], Chats[T].MStart[M] + 250) - 1 Do
    R := R + Chr(RdB(Chats[T].Mem + K));
  ChMsgText := R;
End;

Procedure TestChat;
Var K, N, Kinds : LongInt; Ok : Boolean;
Begin
  TCheck('clavardage : memoire', ChMemOk(0));
  If Chats[0].Mem = 0 Then Exit;
  ChClear(0);
  Chats[0].Purpose := CP_CHAT;
  ChFeed(0, '{"type":"ready","name":"ZeroCode","provider":"compat","model":"essai"}');
  TEq('clavardage : ready', Chats[0].Shown, 'compat / essai');
  ChFeed(0, '{"type":"user","text":"ignore"}');
  TNum('clavardage : user ignore hors relecture', Chats[0].NMsg, 0);
  ChFeed(0, '{"type":"text","delta":"## Titre\n\nCaf'#195#169' \u00e9t\u00e9 **gras**\n- point"}');
  ChFeed(0, '{"type":"text","delta":" un\n```pascal\nBegin\n  X := 1; { note }\nEnd.\n```\nFin \"cit\u00e9\" \\ ok"}');
  TNum('clavardage : un message de l''agent', Chats[0].NMsg, 1);
  TCheck('clavardage : UTF-8 et \u', Pos('Caf'#130' '#130't'#130' **gras**', ChMsgText(0, 0)) > 0);
  TCheck('clavardage : echappements', Pos('Fin "cit'#130'" \ ok', ChMsgText(0, 0)) > 0);
  TCheck('clavardage : deltas joints', Pos('- point un'#10'```pascal', ChMsgText(0, 0)) > 0);
  ChFeed(0, '{"type":"tool_call","id":"t1","name":"read","input":{"path":"A.PAS"}}');
  TEq('clavardage : appel d''outil', ChMsgText(0, 1), 'read  A.PAS');
  ChFeed(0, '{"type":"tool_result","id":"t1","name":"read","output":"1\n2\n3\n4\n5\n6\n7\n8\n9","error":false}');
  TNum('clavardage : resultat (role)', Chats[0].MRole[2], CR_RES);
  TEq('clavardage : resultat abrege', ChMsgText(0, 2), '1'#10'2'#10'3'#10'4'#10'5'#10'6'#10'7');
  ChFeed(0, '{"type":"tool_result","id":"t2","name":"cmd","output":"refus","error":true}');
  TNum('clavardage : resultat en erreur', Chats[0].MRole[3], CR_ERR);
  ChFeed(0, '{"type":"text","delta":"Suite"}');
  TNum('clavardage : nouveau message apres outil', Chats[0].NMsg, 5);
  ChFeed(0, '{"type":"usage","input_tokens":812,"output_tokens":41}');
  TNum('clavardage : jetons', Chats[0].TokIn + Chats[0].TokOut, 853);
  ChFeed(0, '{"type":"done","session":"S0000042","title":"Essai","stopped":false,"ok":1}');
  TCheck('clavardage : done', Chats[0].GotDone And (Chats[0].SesId = 'S0000042') And (Chats[0].Title = 'Essai'));
  ChFeed(0, 'ZEROCODE : option inconnue');
  TEq('clavardage : ligne hors JSON', Chats[0].Raw, 'ZEROCODE : option inconnue');
  ChFeed(0, '{"type":"sessions","items":[{"id":"S0000001","title":"Un","updated":"2026-12-01"},{"id":"S0000002","title":"Deux \u00e9","updated":"x"}]}');
  TNum('clavardage : historique', ChHistN, 2);
  TEq('clavardage : historique (titre)', ChHistPart(1, 2), 'Deux '#130);
  TEq('clavardage : historique (id)', ChHistPart(0, 0), 'S0000001');
  ChFeed(0, '{"type":"models","provider":"compat","items":["essai-rapide","essai-complet"]}');
  TCheck('clavardage : modeles', (ChModNb = 2) And (ChModName[1] = 'essai-complet'));
  { relecture : la piece jointe devient une pastille }
  ChClear(0);
  Chats[0].Purpose := CP_REPLAY;
  ChFeed(0, '{"type":"user","text":"Explique\n\n[Fichier joint : C:\\SRC\\A.PAS]\n```pascal\nBegin End.\n```\n"}');
  TEq('clavardage : relecture (pastille)', ChMsgText(0, 0), 'Explique'#1'A.PAS');
  ChFeed(0, '{"type":"text","delta":"## Titre\n\n- point\n\n```pascal\nBegin\nEnd.\n```\nFin"}');
  { mise en rangees }
  CW := 640; CH := 480; ChatX1 := 340; StatY := 456;
  ChLayTab := -1;
  ChLayout(0);
  Kinds := 0;
  For K := 0 To ChNRow - 1 Do Kinds := Kinds Or (1 Shl ChRowKind[K]);
  Ok := (Kinds And (1 Shl RW_USER)) <> 0;
  Ok := Ok And ((Kinds And (1 Shl RW_CHIP)) <> 0) And ((Kinds And (1 Shl RW_HEAD)) <> 0);
  Ok := Ok And ((Kinds And (1 Shl RW_BULLET)) <> 0) And ((Kinds And (1 Shl RW_CODETOP)) <> 0);
  Ok := Ok And ((Kinds And (1 Shl RW_CODE)) <> 0) And ((Kinds And (1 Shl RW_CODEEND)) <> 0);
  TCheck('clavardage : rangees (bulle, pastille, titre, liste, code)', Ok);
  N := 0;
  For K := 0 To ChNRow - 1 Do If ChRowKind[K] = RW_CODE Then Inc(N);
  TNum('clavardage : lignes de code', N, 2);
  { message plus long que la largeur : coupe aux blancs }
  ChAddMsg(0, CR_INFO, 'mot mot mot mot mot mot mot mot mot mot mot mot mot mot mot mot mot mot mot mot');
  ChLayout(0);
  TCheck('clavardage : coupure des lignes', ChNRow - ChMsgRow[Chats[0].NMsg - 1] >= 2);
  ChClear(0);
  Chats[0].Purpose := CP_NONE;
End;

Procedure TestSearch;
Var S : String; N : LongInt;
Begin
  Log('--- Recherche et remplacement dans les fichiers ---');
  OpenFolder(TD);
  SIncl.S := ''; SExcl.S := ''; SRepl.S := '';
  SCase := False; SWord := False; SRegex := False;
  SFind.S := 'bonjour';
  SearchAll;
  TNum('recherche sans casse : fichiers', NSFiles, 4);
  SExcl.S := '*.OBJ';
  SearchAll;
  TNum('fichiers a exclure *.OBJ', NSFiles, 3);
  SFind.S := 'Bonjour'; SCase := True;
  SearchAll;
  TNum('respecter la casse', NSRes, 2);
  SFind.S := 'bon'; SCase := False; SWord := True;
  SearchAll;
  TNum('mot entier', NSRes, 0);
  SFind.S := '^au r.v'; SWord := False; SRegex := True; SCase := False;
  SearchAll;
  TNum('expression reguliere', NSRes, 1);
  SRegex := False; SCase := False;
  SFind.S := 'bonjour'; SIncl.S := 'SUB/**';
  SearchAll;
  TNum('fichiers a inclure SUB/**', NSFiles, 2);
  TCheck('resultats groupes par fichier', (NSRow >= 4) And (SRow[0] < 0));
  SIncl.S := '';
  SFind.S := 'Au revoir'; SRepl.S := 'Adieu';
  SearchAll;
  N := ReplaceInFiles;
  TNum('remplacer dans les fichiers', N, 1);
  S := RRaw(TD + 'SUB\B.TXT');
  TCheck('fichier remplace, fins de ligne LF gardees', (Pos('Adieu', S) > 0) And (Pos(#13, S) = 0) And (Pos('Au revoir', S) = 0));
  SFind.S := ''; SExcl.S := '';
  { liste des fichiers (Ctrl+P) }
  WFilesOk := False;
  WFilesBuild;
  TCheck('liste des fichiers du dossier', NWFiles >= 5);
End;

Procedure TestText;
Var MS, ML, W, W2, W3, WR, K : LongInt;
Begin
  Log('--- Recherche floue, expressions, motifs ---');
  TCheck('floue : lettres dans l''ordre', FuzzyScore('bjp', 'C:\X\BONJOUR.PAS') > 0);
  TNum('floue : absent', FuzzyScore('zzq', 'C:\X\BONJOUR.PAS'), -1);
  TNum('floue : ordre respecte', FuzzyScore('ab', 'BA.TXT'), -1);
  TCheck('floue : nom exact devant', FuzzyScore('main', 'SRC\MAIN.PAS') > FuzzyScore('main', 'SRC\MYAPPINFO.TXT'));
  TCheck('floue : debut de nom devant le dossier', FuzzyScore('bon', 'X\BONJOUR.CS') > FuzzyScore('bon', 'BON\XYZ.CS'));
  TCheck('regex a+b', ReSearch('a+b', 'xaaab', 1, MS, ML) And (MS = 2) And (ML = 4));
  TCheck('regex ^\d+$', ReSearch('^\d+$', '123', 1, MS, ML) And (ML = 3));
  TCheck('regex invalide', Not ReValid('a('));
  TCheck('regex classe [A-Z]\w*', ReSearch('[A-Z]\w*', 'x := Bonjour1;', 1, MS, ML) And (MS = 6) And (ML = 8));
  TCheck('MatchIn sans casse', MatchIn('FOR', 'before', 1, False, False, False, MS, ML) And (MS = 3));
  TCheck('MatchIn mot entier', Not MatchIn('for', 'before', 1, False, True, False, MS, ML));
  TCheck('glob **/node_modules', GlobMatch('**/node_modules', 'src/node_modules/x.js'));
  TCheck('glob liste *.OBJ,*.EXE', GlobList('*.OBJ,*.EXE', 'a/b.exe'));
  TCheck('glob dossier/', GlobMatch('build/', 'build/x/y'));
  TCheck('glob *.pas ne prend pas a.txt', Not GlobMatch('*.pas', 'a.txt'));
  Log('--- Encodages ---');
  TEq('UTF-8 -> 850', Utf8To850('caf'#$C3#$A9), 'caf'#130);
  TEq('850 -> UTF-8', Cp850ToUtf8('d'#133), 'd'#$C3#$A0);
  TNum('LooksUtf8 ASCII', LooksUtf8('abc'), 0);
  TNum('LooksUtf8 850', LooksUtf8('caf'#130), -1);
  TNum('LooksUtf8 UTF-8', LooksUtf8('caf'#$C3#$A9), 1);
  Log('--- Comparaison et fusion ---');
  W := MkDoc('a|b|c|d', LG_TEXT);
  W2 := MkDoc('a|c|d|e', LG_TEXT);
  DiffDocs(W, W2);
  DiffCount(MS, ML);
  TCheck('diff : 1 ajout, 1 suppression', (MS = 1) And (ML = 1));
  FreeDocNow(W); FreeDocNow(W2);
  W := MkDoc('a|b|c|d|e', LG_TEXT);
  W2 := MkDoc('a|B|c|d|e', LG_TEXT);
  W3 := MkDoc('a|b|c|D|e', LG_TEXT);
  WR := NewDocOf(DK_TEXT, 256);
  K := Merge3(W, W2, W3, WR, 'A', 'B');
  TCheck('fusion sans conflit', (K = 0) And (DocText(WR) = 'a|B|c|D|e'));
  FreeDocNow(W); FreeDocNow(W2); FreeDocNow(W3); FreeDocNow(WR);
  W := MkDoc('a|b|c', LG_TEXT);
  W2 := MkDoc('a|X|c', LG_TEXT);
  W3 := MkDoc('a|Y|c', LG_TEXT);
  WR := NewDocOf(DK_TEXT, 256);
  K := Merge3(W, W2, W3, WR, 'A', 'B');
  TCheck('fusion : un conflit marque', (K = 1) And (DocText(WR) = 'a|<<<<<<< A|X|||||||| base|b|=======|Y|>>>>>>> B|c'));
  FreeDocNow(W); FreeDocNow(W2); FreeDocNow(W3); FreeDocNow(WR);
  WRaw(TD + 'M1.TXT', 'un'#13#10'deux'#13#10'trois'#13#10);
  WRaw(TD + 'M2.TXT', 'un'#13#10'deux'#13#10'TROIS'#13#10);
  WRaw(TD + 'MB.TXT', 'un'#13#10'2'#13#10'trois'#13#10);
  WRaw(TD + 'MA.TXT', 'un'#13#10'2'#13#10'trois'#13#10'quatre'#13#10);
  K := MergeFiles(TD + 'M1.TXT', TD + 'MA.TXT', TD + 'MB.TXT', TD + 'MR.TXT');
  TNum('code -m : conflits', K, 0);
  If FileSizeOf(TD + 'MR.TXT') <= 0 Then Log('      MR.TXT : ' + IStr(FileSizeOf(TD + 'MR.TXT')));
  TEq('code -m : resultat', RRaw(TD + 'MR.TXT'), 'un'#13#10'deux'#13#10'trois'#13#10'quatre'#13#10);
  K := DiffFiles(TD + 'M1.TXT', TD + 'M2.TXT', '');
  TCheck('code -d : document de comparaison', (K >= 0) And (Docs[K].Kind = DK_DIFF) And (Docs[K].DiffRows = 4));
  If K >= 0 Then FreeDocNow(K);
End;

Procedure TestLex;
Var S : LongInt;
Begin
  Log('--- Coloration syntaxique ---');
  S := LexLine('Begin { c } X := ''s''; End;', 0, LG_PASCAL, True);
  TCheck('Pascal : mot-clef, commentaire, chaine', (Col[1] = C_KW) And (Col[7] = C_CMT) And (Col[19] = C_STR) And (Col[23] = C_KW) And (Col[13] = C_TEXT));
  S := LexLine('{ debut', 0, LG_PASCAL, True);
  TNum('Pascal : commentaire sur plusieurs lignes', S And 15, ST_CMT);
  S := LexLine('fin } Begin', S, LG_PASCAL, True);
  TCheck('Pascal : suite du commentaire', (Col[1] = C_CMT) And (Col[7] = C_KW) And ((S And 15) = ST_NORMAL));
  S := LexLine('{$R-} WriteLn(42);', 0, LG_PASCAL, True);
  TCheck('Pascal : directive, nombre', (Col[1] = C_DIR) And (Col[15] = C_NUM));
  S := LexLine('public class A { // x', 0, LG_CS, True);
  TCheck('C# : mot-clef, commentaire de ligne', (Col[1] = C_KW) And (Col[8] = C_KW) And (Col[18] = C_CMT));
  S := LexLine('var s = $"v={x}"; int n;', 0, LG_CS, True);
  TCheck('C# : chaine interpolee, type', (Col[10] = C_STR) And (Col[19] = C_TYPE));
  S := LexLine('#include <stdio.h>', 0, LG_CPP, True);
  TCheck('C++ : directive', Col[1] = C_DIR);
  S := LexLine('int x = 0x1F; /* c', 0, LG_CPP, True);
  TCheck('C++ : nombre hexa, commentaire ouvert', (Col[9] = C_NUM) And ((S And 15) = ST_CMT));
  S := LexLine('const s = "a"; // c', 0, LG_JS, True);
  TCheck('JavaScript', (Col[1] = C_KW) And (Col[11] = C_STR) And (Col[16] = C_CMT));
  S := LexLine('def f(): # c', 0, LG_PY, True);
  TCheck('Python', (Col[1] = C_KW) And (Col[10] = C_CMT));
  S := LexLine('x = """doc', 0, LG_PY, True);
  TNum('Python : chaine triple ouverte', S And 15, ST_STR2);
  S := LexLine('# Titre', 0, LG_MD, True);
  TCheck('Markdown : titre', Col[3] <> C_TEXT);
  S := LexLine('{"a": 12}', 0, LG_JSON, True);
  TCheck('JSON : cle et nombre', (Col[2] <> C_TEXT) And (Col[7] = C_NUM));
  S := LexLine('<b class="x">t</b>', 0, LG_HTML, True);
  TCheck('HTML : balise, attribut, texte', (Col[2] <> C_TEXT) And (Col[11] = C_STR) And (Col[14] = C_TEXT));
  S := LexLine('-- commentaire', 0, LG_ADA, True);
  TCheck('Ada : commentaire', Col[1] = C_CMT);
  S := LexLine('(* c *) MODULE M;', 0, LG_M2, True);
  TCheck('Modula-2 : commentaire, MODULE', (Col[1] = C_CMT) And (Col[9] = C_KW));
  S := LexLine('REM note', 0, LG_BAT, True);
  TCheck('CMD : REM', Col[1] <> C_TEXT);
  S := LexLine('+ajout', 0, LG_DIFF, True);
  TCheck('Diff : ajout', Col[1] = C_ADD);
  S := LexLine('-retrait', 0, LG_DIFF, True);
  TCheck('Diff : retrait', Col[1] = C_DEL);
  S := LexLine('[section]', 0, LG_INI, True);
  TCheck('INI : section', Col[2] <> C_TEXT);
  TNum('langage de BONJOUR.CS', LangOfName('C:\X\BONJOUR.CS'), LG_CS);
  TNum('langage de TASKS.JSN', LangOfName('TASKS.JSN'), LG_JSONC);
  TNum('langage de LISEZMOI.MD', LangOfName('LISEZMOI.MD'), LG_MD);
  TNum('langage de ADMIN.ASPX (page ASP.NET)', LangOfName('ADMIN.ASPX'), LG_HTML);
  TNum('langage par identifiant', LangOfId('cpp'), LG_CPP);
  { extensions de la demande 298 : TypeScript, Ruby, Perl, PHP, Rust, Oberon, PL/I }
  S := LexLine('def f(x) # c', 0, LG_RUBY, True);
  TCheck('Ruby : def, commentaire #', (Col[1] = C_KW) And (Col[10] = C_CMT));
  S := LexLine('@n = :sym', 0, LG_RUBY, True);
  TCheck('Ruby : variable @n, symbole :sym', (Col[1] = C_TYPE) And (Col[6] = C_STR));
  S := LexLine('=begin', 0, LG_RUBY, True);
  TNum('Ruby : =begin ouvre un commentaire', S And 15, ST_CMT);
  S := LexLine('=end', ST_CMT, LG_RUBY, True);
  TNum('Ruby : =end le ferme', S And 15, ST_NORMAL);
  S := LexLine('my $x = 1; # c', 0, LG_PERL, True);
  TCheck('Perl : my, $x, commentaire', (Col[1] = C_KW) And (Col[4] = C_TYPE) And (Col[13] = C_CMT));
  S := LexLine('$t =~ s/a/b/g;', 0, LG_PERL, True);
  TCheck('Perl : s///g', (Col[7] = C_STR) And (Col[13] = C_STR) And (Col[14] = C_TEXT));
  S := LexLine('=head1 NOM', 0, LG_PERL, True);
  TNum('Perl : POD', S And 15, ST_CMT);
  S := LexLine('<p><?php echo $a; ?></p>', 0, LG_PHP, True);
  TCheck('PHP : HTML, <?php, echo, $a', (Col[1] = C_KW) And (Col[4] = C_DIR) And (Col[10] = C_KW) And (Col[15] = C_TYPE));
  TNum('PHP : retour au HTML apres ?>', S, ST_NORMAL);
  S := LexLine('<?php', 0, LG_PHP, True);
  TNum('PHP : dans le code apres <?php', S, 16);
  S := LexLine('fn main() { println!("x"); } // c', 0, LG_RUST, True);
  TCheck('Rust : fn, macro, chaine, commentaire', (Col[1] = C_KW) And (Col[13] = C_FUNC) And (Col[20] = C_FUNC) And
         (Col[22] = C_STR) And (Col[30] = C_CMT));
  S := LexLine('fn f<''a>(x: &''a str) /* a /* b */ c', 0, LG_RUST, True);
  TCheck('Rust : duree de vie, commentaires imbriques', (Col[6] = C_TYPE) And ((S And 15) = ST_CMT));
  S := LexLine('DCL X FIXED BIN(15); /* c */', 0, LG_PLI, True);
  TCheck('PL/I : DCL, FIXED BIN, commentaire', (Col[1] = C_KW) And (Col[7] = C_TYPE) And (Col[13] = C_TYPE) And (Col[22] = C_CMT));
  S := LexLine('%INCLUDE CONST;', 0, LG_PLI, True);
  TCheck('PL/I : %INCLUDE', Col[1] = C_DIR);
  S := LexLine('MODULE M; IMPORT Out; (* c (* d *) *)', 0, LG_OBERON, True);
  TCheck('Oberon : MODULE, IMPORT, Out, (* (* *) *)', (Col[1] = C_KW) And (Col[11] = C_KW) And (Col[18] = C_TYPE) And
         (Col[23] = C_CMT) And (S = ST_NORMAL));
  S := LexLine('@Component class A {}', 0, LG_TS, True);
  TCheck('TypeScript : decorateur, class', (Col[1] = C_DIR) And (Col[12] = C_KW));
  TCheck('langages : .RB .PL1 .PHP .RS .PM', (LangOfName('A.RB') = LG_RUBY) And (LangOfName('B.PL1') = LG_PLI) And
         (LangOfName('C.PHP') = LG_PHP) And (LangOfName('D.RS') = LG_RUST) And (LangOfName('E.PM') = LG_PERL));
  TCheck('extensions : TypeScript et Oberon separees', (NEXT = 21) And (ExtOfLang(LG_TS) = EX_TS) And
         (ExtOfLang(LG_OBERON) = EX_OBERON) And (ExtOfLang(LG_M2) <> EX_OBERON) And (ExtOfLang(LG_JAVA) = -1));
  TCheck('extensions : identifiants', (ExtIndex('OS2ZERO.RUBY') = EX_RUBY) And (ExtIndex('os2zero.pl1') = EX_PLI) And
         (ExtIndex('os2zero.php') = EX_PHP) And (ExtIndex('os2zero.perl') = EX_PERL) And (ExtIndex('os2zero.rust') = EX_RUST));
  ExtOff[EX_RUBY] := True;
  ExtLangsApply;
  S := LexLine('def f', 0, LG_RUBY, True);
  TCheck('extension desactivee : texte brut', (Col[1] = C_TEXT) And Not ExtActive(EX_RUBY));
  ExtOff[EX_RUBY] := False;
  ExtLangsApply;
  S := LexLine('def f', 0, LG_RUBY, True);
  TCheck('extension reactivee : coloration', Col[1] = C_KW);
End;

Procedure TestDiag;
Var E, Wn : LongInt;
Begin
  Log('--- Messages des compilateurs (PROBLEMES) ---');
  ProbClear;
  DiagDir := 'C:\X'; DiagSrc := 'C:\X\A.PAS';
  TCheck('CSC : fichier(l,c): error CSnnnn', ParseDiag('BONJOUR.CS(5,9): error CS1002: ; expected'));
  TCheck('CSC : ligne, colonne, genre', (NProbs = 1) And (Probs[0].Line = 5) And (Probs[0].Col = 9) And (Probs[0].Kind = MK_ERR) And
         SameName(Probs[0].FileName, 'C:\X\BONJOUR.CS') And (Pos('CS1002', Probs[0].Text) > 0));
  TCheck('CPPC : fichier:l:c: erreur:', ParseDiag('C:\X\A.CPP:12:3: erreur: ''x'' non declare'));
  TCheck('CPPC : position', (Probs[1].Line = 12) And (Probs[1].Col = 3) And (Probs[1].Kind = MK_ERR));
  TCheck('fichier:l: warning:', ParseDiag('A.CPP:7: warning: unused variable'));
  TNum('avertissement', Probs[2].Kind, MK_WARN);
  TCheck('OS2PC : FATAL ligne n', ParseDiag('OS2PC: FATAL: ligne 14 : ; attendu'));
  TCheck('OS2PC : fichier compile', (Probs[3].Line = 14) And SameName(Probs[3].FileName, 'C:\X\A.PAS'));
  TCheck('OS2PC : identificateurs non declares', ParseDiag('OS2PC: identificateur(s) non declare(s) (ligne) : FOO(10) BAR(20)'));
  TCheck('OS2PC : deux problemes', (NProbs = 6) And (Probs[4].Line = 10) And (Probs[5].Line = 20));
  TCheck('ligne ordinaire ignoree', Not ParseDiag('Compilation terminee : 120 lignes.'));
  If ParseDiag('Traceback (most recent call last):') Then ;
  If ParseDiag('  File "t.py", line 3, in <module>') Then ;
  If ParseDiag('    print(x)') Then ;
  TCheck('Python : XxxError apres File "...", line n', ParseDiag('NameError: name ''x'' is not defined'));
  TCheck('Python : position', (Probs[NProbs - 1].Line = 3) And SameName(Probs[NProbs - 1].FileName, 'C:\X\t.py'));
  If ParseDiag('C:\X\t.js:4') Then ;
  If ParseDiag('console.log(y);') Then ;
  If ParseDiag('            ^') Then ;
  TCheck('Node : ReferenceError apres fichier:ligne', ParseDiag('ReferenceError: y is not defined'));
  TCheck('Node : position', (Probs[NProbs - 1].Line = 4) And SameName(NameOf(Probs[NProbs - 1].FileName), 't.js'));
  ProbCounts(E, Wn);
  TCheck('compte des erreurs et avertissements', (E = NProbs - 1) And (Wn = 1));
  ProbClear;
End;

Procedure TestGit;
Begin
  Log('--- Git : status --porcelain -b ---');
  WRaw(TD + 'ST.OUT', '## main...origin/main [ahead 2, behind 1]'#10'M  a.pas'#10' M b.pas'#10'?? neuf.txt'#10 +
       'A  c.cs'#10'R  ancien.txt -> nouveau.txt'#10' D parti.txt'#10'MM d.pas'#10);
  JobOutN := TD + 'ST.OUT';
  ScmRoot := TD;
  ScmStagedOpen := True; ScmChangesOpen := True;
  ScmParseStatus;
  TEq('branche', ScmBranch, 'main');
  TCheck('en avance / en retard', (ScmAhead = 2) And (ScmBehind = 1));
  TNum('fichiers', NScm, 7);
  TEq('renommage : nouveau nom', Scm[4].Path, 'nouveau.txt');
  TNum('indexes', ScmCount(True), 4);
  TNum('modifies', ScmCount(False), 4);
  TCheck('lettres de l''Explorateur M U A D', (GitLetter(TD + 'b.pas') = 'M') And (GitLetter(TD + 'neuf.txt') = 'U') And
         (GitLetter(TD + 'c.cs') = 'A') And (GitLetter(TD + 'parti.txt') = 'D'));
  TCheck('lignes de la vue (Indexees, Modifications)', (ScmRows[0] = -1) And (NScmRows = 4 + 4 + 2));
  WRaw(TD + 'ST.OUT', '## No commits yet on master'#10'?? a.txt'#10);
  ScmParseStatus;
  TEq('depot sans commit', ScmBranch, 'master');
  NScm := 0; ScmRoot := '';
  TCheck('Quote', Quote('a b.txt') = '"a b.txt"');
End;

Procedure TestFiles;
Var W : LongInt; S : String;
Begin
  Log('--- Fichiers : encodages et fins de ligne ---');
  SetDefaults;
  WRaw(TD + 'U8.TXT', 'caf'#$C3#$A9#13#10'x'#13#10);
  W := NewDocOf(DK_TEXT, 256);
  TCheck('UTF-8 CRLF : lecture', LoadFile(W, TD + 'U8.TXT'));
  TCheck('UTF-8 CRLF : encodage, fin de ligne, texte', (Docs[W].Enc = EN_UTF8) And (Docs[W].Eol = EL_CRLF) And (GetLine(W, 0) = 'caf'#130));
  TCheck('UTF-8 CRLF : reecriture identique', SaveFile(W, TD + 'U8B.TXT') And (RRaw(TD + 'U8B.TXT') = 'caf'#$C3#$A9#13#10'x'#13#10));
  Docs[W].Eol := EL_LF;
  TCheck('changement de fin de ligne (LF)', SaveFile(W, TD + 'U8C.TXT') And (RRaw(TD + 'U8C.TXT') = 'caf'#$C3#$A9#10'x'#10));
  Docs[W].Enc := EN_CP850;
  TCheck('Enregistrer avec l''encodage 850', SaveFile(W, TD + 'U8D.TXT') And (RRaw(TD + 'U8D.TXT') = 'caf'#130#10'x'#10));
  FreeDocNow(W);
  WRaw(TD + 'BOM.TXT', #$EF#$BB#$BF'abc'#10);
  W := NewDocOf(DK_TEXT, 256);
  TCheck('UTF-8 avec BOM, LF', LoadFile(W, TD + 'BOM.TXT') And (Docs[W].Enc = EN_UTF8BOM) And (Docs[W].Eol = EL_LF) And (GetLine(W, 0) = 'abc'));
  TCheck('BOM garde a l''enregistrement', SaveFile(W, TD + 'BOM2.TXT') And (RRaw(TD + 'BOM2.TXT') = #$EF#$BB#$BF'abc'#10));
  FreeDocNow(W);
  WRaw(TD + 'P850.TXT', 'caf'#130#10);
  W := NewDocOf(DK_TEXT, 256);
  TCheck('page 850 detectee', LoadFile(W, TD + 'P850.TXT') And (Docs[W].Enc = EN_CP850) And (GetLine(W, 0) = 'caf'#130));
  TCheck('page 850 gardee', SaveFile(W, TD + 'P850B.TXT') And (RRaw(TD + 'P850B.TXT') = 'caf'#130#10));
  FreeDocNow(W);
  WRaw(TD + 'NOEOL.TXT', 'abc');
  W := NewDocOf(DK_TEXT, 256);
  TCheck('sans fin de ligne finale', LoadFile(W, TD + 'NOEOL.TXT') And (Docs[W].NLines = 1) And Not Docs[W].FinalNl);
  TCheck('sans fin de ligne : reecriture identique', SaveFile(W, TD + 'NOEOL2.TXT') And (RRaw(TD + 'NOEOL2.TXT') = 'abc'));
  FreeDocNow(W);
  WRaw(TD + 'TAB.TXT', #9'x'#13#10);
  W := NewDocOf(DK_TEXT, 256);
  Docs[W].TabSz := 4;
  TCheck('tabulations : retrait detecte et developpe', LoadFile(W, TD + 'TAB.TXT') And Docs[W].UseTabs And (GetLine(W, 0) = '    x'));
  TCheck('tabulations remises a l''enregistrement', SaveFile(W, TD + 'TAB2.TXT') And (RRaw(TD + 'TAB2.TXT') = #9'x'#13#10));
  FreeDocNow(W);
  S := '';
  W := 0;
End;

Procedure TestEdit;
Var W, P, Ar : LongInt; Prog, Args, Exe : String; Interp : Boolean;
Begin
  Log('--- Edition ---');
  W := MkDoc('x := 1;', LG_PASCAL);
  ToggleComment(W);
  TEq('Ctrl+/ : commenter (Pascal)', GetLine(W, 0), '// x := 1;');
  ToggleComment(W);
  TEq('Ctrl+/ : decommenter', GetLine(W, 0), 'x := 1;');
  FreeDocNow(W);
  W := MkDoc('a|b|c', LG_TEXT);
  MoveLines(W, 1, False);
  TEq('Alt+Bas : deplacer la ligne', DocText(W), 'b|a|c');
  MoveLines(W, 1, True);
  TEq('Maj+Alt+Bas : copier la ligne', DocText(W), 'b|a|a|c');
  DeleteLines(W);
  TEq('Ctrl+Maj+K : supprimer la ligne', DocText(W), 'b|a|c');
  FreeDocNow(W);
  W := MkDoc('', LG_C);
  UndoBegin(W, True);
  TypeChar(W, 'f'); TypeChar(W, '(');
  TEq('parenthese fermante ajoutee', GetLine(W, 0), 'f()');
  TypeChar(W, ')');
  TEq('fermante sautee', GetLine(W, 0), 'f()');
  If UndoStep(W, False) Then ;
  TEq('Annuler la frappe', GetLine(W, 0), '');
  If UndoStep(W, True) Then ;
  TEq('Retablir', GetLine(W, 0), 'f()');
  FreeDocNow(W);
  W := MkDoc('un deux un|un', LG_TEXT);
  FindStr := 'un'; ReplStr := '1'; FCase := False; FWord := True; FRegex := False; FInSel := False;
  P := ReplaceAllIn(W);
  TCheck('Remplacer tout (Ctrl+H)', (P = 3) And (DocText(W) = '1 deux 1|1'));
  FreeDocNow(W);
  W := MkDoc('Procedure Un;|Begin|End;|Function Deux : Integer;', LG_PASCAL);
  ScanSymbols(W);
  TCheck('symboles (Ctrl+Maj+O)', (NSyms = 2) And (Syms[0].Name = 'Un') And (Syms[1].Line = 3));
  FreeDocNow(W);
  TCheck('outil : .cs -> CSC', ToolFor('C:\X\A.CS', Prog, Args, Exe, Interp) And (Prog = 'CSC.EXE') And (Exe = 'C:\X\A.EXE') And Not Interp);
  TCheck('outil : .cpp -> CPPC', ToolFor('C:\X\A.CPP', Prog, Args, Exe, Interp) And (Prog = 'CPPC.EXE'));
  TCheck('outil : .pas -> OS2PC', ToolFor('C:\X\A.PAS', Prog, Args, Exe, Interp) And (Prog = 'OS2PC.EXE'));
  TCheck('outil : .py -> PYTHON3 (interprete)', ToolFor('C:\X\A.PY', Prog, Args, Exe, Interp) And (Prog = 'PYTHON3.EXE') And Interp);
  TCheck('outil : .cmd -> CMD /C', ToolFor('C:\X\A.CMD', Prog, Args, Exe, Interp) And (Prog = 'CMD.EXE') And (Copy(Args, 1, 3) = '/C '));
  TCheck('outil : .mod .adb .obn .f .cbl', ToolFor('A.MOD', Prog, Args, Exe, Interp) And (Prog = 'MODULA2C.EXE') And
         ToolFor('A.ADB', Prog, Args, Exe, Interp) And (Prog = 'ADAC.EXE') And ToolFor('A.OBN', Prog, Args, Exe, Interp) And
         (Prog = 'OBERONC.EXE') And ToolFor('A.F', Prog, Args, Exe, Interp) And (Prog = 'F77C.EXE') And
         ToolFor('A.CBL', Prog, Args, Exe, Interp) And (Prog = 'COBOLC.EXE'));
  TCheck('outil : extension inconnue', Not ToolFor('A.XYZ', Prog, Args, Exe, Interp));
  TCheck('outil : .ts .rb .rs .pli -> TSC RUBYC RUSTC PL1C', ToolFor('A.TS', Prog, Args, Exe, Interp) And (Prog = 'TSC.EXE') And
         Not Interp And (Exe = 'A.EXE') And ToolFor('A.RB', Prog, Args, Exe, Interp) And (Prog = 'RUBYC.EXE') And
         ToolFor('A.RS', Prog, Args, Exe, Interp) And (Prog = 'RUSTC.EXE') And ToolFor('A.PLI', Prog, Args, Exe, Interp) And
         (Prog = 'PL1C.EXE'));
  TCheck('outil : .pl -> PERL, .php -> WEBSRV /PSP (interpretes)', ToolFor('A.PL', Prog, Args, Exe, Interp) And
         (Prog = 'PERL.EXE') And Interp And ToolFor('A.PHP', Prog, Args, Exe, Interp) And (Prog = 'WEBSRV.EXE') And
         (Copy(Args, 1, 5) = '/PSP ') And Interp);
  { symboles des nouveaux langages }
  W := MkDoc('class A|  def b|  end|end', LG_RUBY);
  ScanSymbols(W);
  TCheck('symboles Ruby : class, def', (NSyms = 2) And (Syms[0].Name = 'A') And (Syms[1].Name = 'b'));
  FreeDocNow(W);
  W := MkDoc('pub fn main() {|}|struct P { x: i32 }', LG_RUST);
  ScanSymbols(W);
  TCheck('symboles Rust : fn, struct', (NSyms = 2) And (Syms[0].Name = 'main') And (Syms[1].Name = 'P'));
  FreeDocNow(W);
  W := MkDoc('BONJOUR: PROCEDURE OPTIONS(MAIN);|END BONJOUR;', LG_PLI);
  ScanSymbols(W);
  TCheck('symboles PL/I : PROCEDURE', (NSyms = 1) And (Syms[0].Name = 'BONJOUR'));
  FreeDocNow(W);
  Ar := 0;
End;

Procedure RunTests;
Var K : LongInt;
Begin
  TestMode := True;
  TPass := 0; TFail := 0;
  Log(PRODUCT + ' ' + VERSION + ' - essais internes');
  TD := TmpDir + 'VSCTEST\';
  If Not IsDir(TD) Then Dummy := DosCreateDir(Z(Copy(TD, 1, Length(TD) - 1)), 0);
  If Not IsDir(TD + 'SUB') Then Dummy := DosCreateDir(Z(TD + 'SUB'), 0);
  WRaw(TD + 'A.PAS', 'Program A;'#13#10'Begin'#13#10'  WriteLn(''Bonjour'');'#13#10'End.'#13#10);
  WRaw(TD + 'SUB\B.TXT', 'bonjour monde'#10'Au revoir'#10);
  WRaw(TD + 'SUB\C.CS', 'class C { /* Bonjour */ }'#10);
  WRaw(TD + 'X.OBJ', 'bonjour');
  TCheck('dossier d''essai ' + TD, IsDir(TD) And FileExists(TD + 'SUB\C.CS'));
  TestCli;
  TestJson;
  TestText;
  TestLex;
  TestDiag;
  TestGit;
  TestFiles;
  TestEdit;
  TestWorkspace;
  TestSearch;
  TestChat;
  For K := 0 To MAXDOC - 1 Do If Docs[K].Used Then FreeDocNow(K);
  Log('');
  Log('Essais : ' + IStr(TPass + TFail) + ', reussis : ' + IStr(TPass) + ', echecs : ' + IStr(TFail));
  If TFail = 0 Then Log('CODE /TEST : TOUS LES ESSAIS REUSSIS') Else Log('CODE /TEST : ECHECS');
End;

{ ==================================================================== }
{ Options d'information (code --help, --version, --status...)            }
{ ==================================================================== }

Procedure Say(S : String);
Begin
  WriteLn(S);
End;

Function CliInfo : Boolean;
Var K, H, N, Code : LongInt; S, Id : String; Found : Boolean;
Begin
  CliInfo := True;
  Code := 0;
  If CliHelp Then
  Begin
    CliHelpText;
    For K := 0 To NHelp - 1 Do Say(HelpL[K]);
  End
  Else If CliVersion Then
  Begin
    Say(VSCVER + '.0');
    Say(COMMITID);
    Say('x86');
    Say(L2('(' + PRODUCT + ' ' + VERSION + ' pour OS2-Zero)', '(' + PRODUCT + ' ' + VERSION + ' for OS2-Zero)'));
  End
  Else If CliListExt Then
  Begin
    For K := 0 To NEXT - 1 Do
      If (CliCategory = '') Or (Pos(LowStr(CliCategory), LowStr(ExtCat[K])) > 0) Then
      Begin
        S := ExtIds[K];
        If CliShowVer Then S := S + '@' + VERSION;
        Say(S);
      End;
  End
  Else If (CliInstall <> '') Or (CliUninstall <> '') Then
  Begin
    If CliInstall <> '' Then Id := CliInstall Else Id := CliUninstall;
    Found := False;
    For K := 0 To NEXT - 1 Do If LowStr(ExtIds[K]) = LowStr(Id) Then Found := True;
    If CliInstall <> '' Then
    Begin
      Say(L2('Installation des extensions...', 'Installing extensions...'));
      If Found Then Say(L2('L''extension ''', 'Extension ''') + Id + L2(''' est d'#130'j'#133' install'#130'e (int'#130'gr'#130'e).', ''' is already installed (built-in).'))
      Else
      Begin
        Say(L2('Extension ''', 'Extension ''') + Id + L2(''' introuvable.', ''' not found.'));
        Say(L2('Vitrine Studio Code n''utilise pas le Marketplace : les langages sont int'#130'gr'#130's (CODE --list-extensions).',
               'Vitrine Studio Code does not use the Marketplace: languages are built in (CODE --list-extensions).'));
        Code := 1;
      End;
    End
    Else
    Begin
      If Found Then Say(L2('L''extension ''', 'Extension ''') + Id + L2(''' est int'#130'gr'#130'e et ne peut pas '#136'tre d'#130'sinstall'#130'e.', ''' is built-in and cannot be uninstalled.'))
      Else Say(L2('L''extension ''', 'Extension ''') + Id + L2(''' n''est pas install'#130'e.', ''' is not installed.'));
      Code := 1;
    End;
  End
  Else If CliStatus Then
  Begin
    Say(L2('Version :          ', 'Version:          ') + PRODUCT + ' ' + VERSION + ' (VS Code ' + VSCVER + ', ' + COMMITID + ')');
    Say(L2('Syst'#138'me :          OS2-Zero (OS/2 Warp)', 'OS:               OS2-Zero (OS/2 Warp)'));
    Say(L2('Programme :        ', 'Program:          ') + ExeDir + 'CODE.EXE');
    Say(L2('Donn'#130'es :          ', 'User data:        ') + DataDir);
    H := IpcTarget;
    If H <> 0 Then Say(L2('Fen'#136'tre :          ouverte (', 'Window:           open (') + IStr(H) + ')')
    Else Say(L2('Fen'#136'tre :          aucune', 'Window:           none'));
    S := '';
    If ToolPath('GIT.EXE') <> '' Then S := S + ' GIT';
    If ToolPath('CSC.EXE') <> '' Then S := S + ' CSC';
    If ToolPath('CPPC.EXE') <> '' Then S := S + ' CPPC';
    If ToolPath('OS2PC.EXE') <> '' Then S := S + ' OS2PC';
    If ToolPath('PYTHON3.EXE') <> '' Then S := S + ' PYTHON3';
    If ToolPath('NODE.EXE') <> '' Then S := S + ' NODE';
    Say(L2('Outils trouv'#130's :  ', 'Tools found:     ') + S);
    For K := 0 To NCliDirs - 1 Do
    Begin
      NRoots := 0;
      AddRoot(CliDirs[K], '');
      WFilesOk := False;
      WFilesBuild;
      Say('');
      Say(L2('Dossier ', 'Folder ') + CliDirs[K] + ' : ' + IStr(NWFiles) + L2(' fichier(s)', ' file(s)'));
      N := 0;
      For H := 0 To NWFiles - 1 Do If ExtOf(WFiles[H]) = '.PAS' Then Inc(N);
      If N > 0 Then Say('  .pas : ' + IStr(N));
      N := 0;
      For H := 0 To NWFiles - 1 Do If ExtOf(WFiles[H]) = '.CS' Then Inc(N);
      If N > 0 Then Say('  .cs  : ' + IStr(N));
      N := 0;
      For H := 0 To NWFiles - 1 Do If (ExtOf(WFiles[H]) = '.CPP') Or (ExtOf(WFiles[H]) = '.C') Or (ExtOf(WFiles[H]) = '.H') Then Inc(N);
      If N > 0 Then Say('  .c/.cpp/.h : ' + IStr(N));
      If FindRepo(CliDirs[K]) <> '' Then Say(L2('  d'#130'p'#147't Git : ', '  Git repository: ') + FindRepo(CliDirs[K]));
    End;
    NRoots := 0;
  End
  Else
  Begin
    CliInfo := False;
    Exit;
  End;
  Halt(Code);
End;

{ ==================================================================== }
{ Programme principal                                                    }
{ ==================================================================== }

Var
  MainFl, Sw, Sh, X, Y, Wd, Ht, K, W, T, Res0 : LongInt;
  S, ArgLine, Raw : String;
  InText, Sent : Boolean;
  StdF : Text;
  ResB : Array[0..1] Of LongInt;

{ dossier ecrivable pour les donnees }
Function PickDataDir : String;
Begin
  If CliUserData <> '' Then
  Begin
    If Not IsDir(CliUserData) Then Dummy := DosCreateDir(Z(CliUserData), 0);
    If IsDir(CliUserData) Then
    Begin
      PickDataDir := AddSlash(CliUserData);
      Exit;
    End;
  End;
  If DirWritable(ExeDir) Then PickDataDir := ExeDir
  Else If DirWritable('D:\') Then PickDataDir := 'D:\'
  Else PickDataDir := 'C:\';
End;

{ code - : lire l'entree standard dans un fichier temporaire }
Function ReadStdin : String;
Var N : String; F : Text; L : String; C : LongInt;
Begin
  N := TmpDir + 'VSCSTDIN.TXT';
  ReadStdin := '';
  Assign(F, N);
  {$I-} Rewrite(F); {$I+}
  If IOResult <> 0 Then Exit;
  C := 0;
  While Not Eof(Input) And (C < 20000) Do
  Begin
    ReadLn(Input, L);
    WriteLn(F, L);
    Inc(C);
  End;
  Close(F);
  If IOResult <> 0 Then ;
  ReadStdin := N;
End;

{ remettre les mots de la ligne de commande (relance) }
Function ArgsBack : String;
Var K : LongInt; R, A : String;
Begin
  R := '';
  For K := 1 To NCliTok - 1 Do
  Begin
    A := CliTok[K];
    If A = '-' Then Continue;
    If (Pos(' ', A) > 0) Or (A = '') Then A := '"' + A + '"';
    If Length(R) + Length(A) < 200 Then R := R + A + ' ';
  End;
  ArgsBack := R;
End;

BEGIN
  LoadForce := -1;
  InsMode := True;
  TestMode := False;
  Frame := 0; Client := 0; MenuHw := 0; CtxMenu := 0;
  WinPosX := -1; WinPosY := -1; WinPosW := 0; WinPosH := 0;
  NGroups := 1; CurGrp := 0; GrpAct[0] := -1; GrpAct[1] := -1; LiveG := -1; LiveT := -1;
  SideOn := True; PanelOn := False; StatusOn := True; ActOn := True;
  SideW := 200; PanH := 140; SideView := VW_EXPLORER; PanTab := PN_TERMINAL; Focus := FA_EDITOR;
  CurTerm := -1; ProbSel := -1; ExplSel := 0; SSel := -1; ScmSel := -1; QiSel := 0; OutTop := -1;
  SecOpenEd := True; SecFolder := True; SecOutline := False;
  ScmStagedOpen := True; ScmChangesOpen := True; SFieldFocus := 0;
  CtxNode := -1; CtxG := -1; CtxScm := -1; RunSes := -1;
  Drag := DG_NONE;
  SetDefaults;
  ApplyZoom;
  { chemin du programme : GetModuleFileNameA (ParamStr(0) est le nom tape) }
  FillChar(NameZ, SizeOf(NameZ), 0);
  ExePath := '';
  If KModName(0, LongInt(@NameZ), 260) > 0 Then ExePath := GetZ(LongInt(@NameZ));
  If ExePath = '' Then ExePath := FullPath(ParamStr(0));
  If ExtOf(ExePath) = '' Then ExePath := ExePath + '.EXE';
  ExeDir := DirOf(ExePath);
  GetDir(0, WorkDir);
  WorkDir := AddSlash(WorkDir);
  StartDir := WorkDir;
  { ligne de commande complete (guillemets compris) }
  Raw := '';
  If KCmdLine <> 0 Then Raw := GetZ(KCmdLine);
  CliSplit(Raw);
  If NCliTok = 0 Then CliSplit('CODE');
  CliCwd := '';
  CliParse(1, True);
  If CliCwd <> '' Then
  Begin
    { relance : chemins relatifs au repertoire de l'appelant }
    WorkDir := AddSlash(CliCwd);
    StartDir := WorkDir;
    GoDir(WorkDir);
    CliParse(1, True);
  End;
  If (CliLocale = 'en') Or (Copy(CliLocale, 1, 3) = 'en-') Then EnMode := True;
  Locale := Copy(CliLocale, 1, 8);
  If CliProfile <> '' Then Profile := Copy(CliProfile, 1, 40);
  ExtDisabled := CliDisableExt;
  ExtLangsApply;
  DataDir := PickDataDir;
  If Profile <> '' Then UserSetN := DataDir + Copy(UpStr(Replace(Profile, ' ', '')), 1, 8) + '.JSN'
  Else UserSetN := DataDir + 'CODEUSER.JSN';
  IniN := DataDir + 'CODE.INI';
  TmpDir := '';
  S := GetEnv('TMP');
  If S = '' Then S := GetEnv('TEMP');
  If (S <> '') And IsDir(S) And DirWritable(AddSlash(S)) Then TmpDir := AddSlash(S);
  If TmpDir = '' Then TmpDir := DataDir;
  If CliTest Or ((ParamCount >= 1) And (UpStr(ParamStr(1)) = '/TEST')) Then
  Begin
    RunTests;
    If TFail = 0 Then Halt(0) Else Halt(1);
  End;
  { --- options d'information : sortie standard, pas de fenetre --- }
  If Not CliChild Then For K := 0 To NCliWarn - 1 Do Say(CliWarn[K]);
  If CliErr <> '' Then
  Begin
    Say(CliErr);
    Halt(1);
  End;
  If CliInfo Then ;
  InText := (KSes(10, 0, 0) >= 0) And (KSes(1, 0, 0) <> KSes(10, 0, 0));
  { --- code - : l'entree standard --- }
  If CliStdin And (CliStdinFile = '') Then
  Begin
    CliStdinFile := ReadStdin;
    If CliStdinFile <> '' Then Say(L2('Lecture de l''entr'#130'e standard dans ', 'Reading from stdin via: ') + CliStdinFile);
  End;
  { --- une fenetre deja ouverte recoit les demandes (comme VS Code) --- }
  If Not CliNew And Not CliWait And (IpcTarget <> 0) And
     (CliReuse Or (NCliAdd > 0) Or (((NCliFiles > 0) Or (CliStdinFile <> '') Or CliDiff) And (NCliDirs = 0))) Then
  Begin
    Sent := False;
    For K := 0 To NCliFiles - 1 Do
    Begin
      If UpStr(ExtOf(CliFiles[K])) = '.CODE-WORKSPACE' Then IpcAdd('W ' + CliFiles[K])
      Else If CliLine[K] > 0 Then IpcAdd('G ' + CliFiles[K] + '|' + IStr(CliLine[K]) + '|' + IStr(MaxI(1, CliCol[K])))
      Else IpcAdd('F ' + CliFiles[K]);
      Sent := True;
    End;
    For K := 0 To NCliDirs - 1 Do Begin IpcAdd('O ' + CliDirs[K]); Sent := True; End;
    For K := 0 To NCliAdd - 1 Do Begin IpcAdd('A ' + CliAdd[K]); Sent := True; End;
    If CliDiff Then Begin IpcAdd('D ' + CliDiffA + '|' + CliDiffB); Sent := True; End;
    If CliStdinFile <> '' Then Begin IpcAdd('F ' + CliStdinFile); Sent := True; End;
    If Sent Then
    Begin
      Dummy := WinPostMsg(IpcTarget, WM_VSCIPC, 0, 0);
      Halt(0);
    End;
  End;
  { --- lance depuis une session en mode texte : se relancer en arriere-plan
    et rendre la main (sauf -w) --- }
  If InText And Not CliChild And Not CliWait And Not CliVerbose Then
  Begin
    ArgLine := ArgsBack + '--vsc-child --vsc-cwd "' + Copy(WorkDir, 1, Length(WorkDir) - Ord(Length(WorkDir) > 3)) + '"';
    If CliStdinFile <> '' Then ArgLine := ArgLine + ' --vsc-stdin "' + CliStdinFile + '"';
    S := ExePath;
    ArgSet(S, ArgLine);
    Res0 := DosExecPgm(LongInt(@FailBuf), 64, 4, LongInt(@ArgBuf), 0, LongInt(@ResB), Z(S));
    If Res0 = 0 Then Halt(0);
    { echec : rester au premier plan }
  End;
  CmdInit;
  IniLoad;
  ExtLangsApply;
  LoadAllSettings;
  MiniOn := SetMinimap Or MiniOn;
  If Profile <> '' Then Begin End;
  Hab := WinInitialize(0);
  Hmq := WinCreateMsgQueue(Hab, 64);
  Dummy := WinRegisterClass(Hab, Z('VSCODE'), LongInt(@MainProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('VSCFILE'), LongInt(@FileProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('VSCABOUT'), LongInt(@AboutProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('VSCSET'), LongInt(@SetProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('VSCCHSET'), LongInt(@ChSetProc), 0, 0);
  IcoInit;
  MainFl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_SIZEBORDER Or FCF_MINBUTTON Or FCF_MAXBUTTON Or FCF_TASKLIST;
  Frame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@MainFl), Z('VSCODE'), Z2(PRODUCT), 0, 0, 0, LongInt(@Client));
  BuildMenu;
  ChatSyncMenu;
  ChReadZcIni;
  Sw := WinQuerySysValue(HWND_DESKTOP, 20); Sh := WinQuerySysValue(HWND_DESKTOP, 21);
  If (WinPosW >= 400) And (WinPosH >= 300) Then
  Begin
    Wd := MinI(WinPosW, Sw); Ht := MinI(WinPosH, Sh);
    X := MaxI(0, MinI(WinPosX, Sw - Wd)); Y := MaxI(0, MinI(WinPosY, Sh - Ht));
  End
  Else If Sw <= 800 Then
  Begin
    X := 0; Y := 0; Wd := Sw; Ht := Sh;
  End
  Else
  Begin
    Wd := 800; Ht := MinI(600, Sh);
    X := (Sw - Wd) Div 2; Y := (Sh - Ht) Div 2;
  End;
  WinPosX := X; WinPosY := Y; WinPosW := Wd; WinPosH := Ht;
  Dummy := WinSetWindowPos(Frame, HWND_TOP, X, Y, Wd, Ht, SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE);
  Dummy := WinQueryWindowRect(Client, LongInt(@Qmsg));
  CW := Qmsg[2]; CH := Qmsg[3];
  Layout;
  { --- dossiers, espace de travail, fichiers de la ligne de commande --- }
  If NCliDirs > 0 Then
  Begin
    OpenFolder(CliDirs[0]);
    For K := 1 To NCliDirs - 1 Do AddRoot(CliDirs[K], '');
    If NCliDirs > 1 Then WorkspaceChanged;
  End;
  For K := 0 To NCliAdd - 1 Do
  Begin
    AddRoot(CliAdd[K], '');
    WorkspaceChanged;
  End;
  For K := 0 To NCliFiles - 1 Do
    If UpStr(ExtOf(CliFiles[K])) = '.CODE-WORKSPACE' Then
    Begin
      If OpenWorkspace(CliFiles[K]) Then ;
    End
    Else
    Begin
      W := OpenFileIn(CurGrp, CliFiles[K], False, True);
      If W < 0 Then
      Begin
        { fichier absent : nouveau document sous ce nom (comme VS Code) }
        W := NewUntitled(CurGrp);
        If W >= 0 Then
        Begin
          Docs[W].FileName := CliFiles[K];
          Docs[W].Lang := LangOfName(CliFiles[K]);
          Docs[W].Untitled := 0;
        End;
      End;
      If (W >= 0) And (CliLine[K] > 0) Then GotoLineCol(W, CliLine[K] - 1, MaxI(0, CliCol[K] - 1));
      If W >= 0 Then Focus := FA_EDITOR;
    End;
  If CliStdinFile <> '' Then
  Begin
    W := OpenFileIn(CurGrp, CliStdinFile, False, True);
    If W >= 0 Then Docs[W].Lang := LG_TEXT;
  End;
  If CliDiff Then
  Begin
    W := DiffFiles(CliDiffA, CliDiffB, '');
    If W >= 0 Then ShowDoc(CurGrp, W, False);
  End;
  If CliMergeOn Then
  Begin
    K := MergeFiles(CliMerge[0], CliMerge[1], CliMerge[2], CliMerge[3]);
    If K >= 0 Then
    Begin
      W := OpenFileIn(CurGrp, CliMerge[3], False, True);
      If K > 0 Then StatusMsg := IStr(K) + L2(' conflit(s) de fusion : cherchez <<<<<<<', ' merge conflict(s): look for <<<<<<<')
      Else StatusMsg := L2('Fusion sans conflit : ', 'Merged without conflicts: ') + CliMerge[3];
    End;
  End;
  { sans fichier ni dossier : page d'accueil, repertoire des exemples }
  If (NRoots = 0) And (NCliFiles = 0) And Not CliDiff And Not CliMergeOn And (CliStdinFile = '') Then
  Begin
    If IsDir(ExeDir + 'VSCODE') And (SameName(StartDir, ExeDir) Or SameName(StartDir, 'C:\')) Then
    Begin
      WorkDir := ExeDir + 'VSCODE\';
      GoDir(WorkDir);
    End;
    If SetWelcome Then OpenWelcome;
  End
  Else If (NRoots > 0) And (NCliFiles = 0) And Not CliDiff And Not CliMergeOn And SetWelcome And (GrpN[0] = 0) Then OpenWelcome;
  If SetErr <> '' Then StatusMsg := SetErr;
  If TaskErr <> '' Then StatusMsg := TaskErr;
  For K := 0 To NCliWarn - 1 Do OutAdd(CliWarn[K]);
  IpcRegister;
  UpdateTitle;
  UpdateMenus;
  Dummy := WinSetActiveWindow(HWND_DESKTOP, Frame);
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
  While WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) <> 0 Do Dummy := WinDispatchMsg(Hab, LongInt(@Qmsg));
  IpcUnregister;
  ChatKillAll;
  For T := 0 To MAXTERM - 1 Do If Terms[T].Used Then CloseTerm(T);
  For K := 0 To MAXDOC - 1 Do
    If Docs[K].Used And Docs[K].GitTmp Then Dummy := DosDelete(Z(Docs[K].FileName));
  Dummy := WinDestroyWindow(Frame);
END.
