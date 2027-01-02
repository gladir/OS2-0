{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: P4DEV - Pascal/4 Developer, environnement de developpement
                integre (EDI) du langage Pascal/4 pour le Presentation
                Manager d'OS2-Zero.
}

Program P4DEV;

{$R-,S-,I-}

{ Compilation : OS2PC APPS\P4DEV.PAS   (produit P4DEV.EXE)

  Pascal/4 Developer est l'environnement de developpement du langage
  Pascal/4 (Pascal avec les extensions de gestion d'ABAP/4 : types DECIMAL
  et DATE, domaines, tables internes, SQL integre, rapports, ecrans de
  selection, ecrans et formulaires, transactions, modules fonction). Il
  reprend l'editeur a fenetres multiples (MDI) de Pascal Developer
  (PASDEV.PAS) : la coloration connait les mots du Pascal (bleu fonce) et
  ceux de Pascal/4 (brun). Le compilateur est un programme a part,
  PASCAL4.EXE (PASCAL4.PAS a la racine du depot) : l'EDI le lance en
  asynchrone, sa sortie standard redirigee vers un fichier ; PASCAL4
  traduit le source .P4 en un programme Pascal puis appelle OS2PC.EXE. Les
  messages des deux etapes arrivent dans la fenetre Messages (double clic
  ou Entree : la ligne du source .P4, ou celle du Pascal traduit pour une
  erreur d'OS2PC). La boite Compilation suit la traduction puis les etapes
  d'OS2PC (option /PRG de PASCAL4 : memoire partagee \SHAREMEM\OS2PC.PRG).

  Menus (a la facon d'OS/2 Warp) : Fichier (Nouveau, Nouveau a partir d'un
  modele, Ouvrir, Importer ABAP/4, Enregistrer, Enregistrer sous,
  Enregistrer tout, Fermer, Quitter), Edition, Recherche, Executer,
  Compiler (Compiler, Verifier la syntaxe, Traduire en Pascal,
  Information, destination PE pour OS2-Zero ou LX pour un OS/2 d'origine,
  Options du compilateur), Outils (Concepteur d'ecrans et de formulaires),
  Fenetre, Aide (Touches, Langage Pascal/4, A propos).

  Importer ABAP/4 : un convertisseur integre (procedures Ab* de ce
  fichier) transforme un programme ABAP/4 (.ABAP, .ABP, .TXT) en Pascal/4 :
  DATA, TYPES, CONSTANTS, PARAMETERS, SELECT-OPTIONS, TABLES, tables
  internes (APPEND, READ TABLE, LOOP AT, SORT, COLLECT...), Open SQL,
  WRITE et listes, FORM/PERFORM, FUNCTION/CALL FUNCTION, evenements
  (INITIALIZATION, START-OF-SELECTION, TOP-OF-PAGE...), chaines (CONCATENATE,
  SPLIT, REPLACE...), structures de controle. Ce qui n'a pas d'equivalent
  (ABAP Objets, Dynpro, macros) devient un commentaire et un avertissement
  dans la fenetre Messages (double clic : la ligne du source ABAP). Le
  resultat s'ouvre dans une nouvelle fenetre (NOM.P4, modifie).

  Concepteur d'ecrans et de formulaires : une fenetre avec son propre menu
  ou l'on place a la souris des textes, des champs de saisie, des boutons
  et des cadres sur une grille de 72 colonnes et 20 lignes (glisser pour
  deplacer, double clic : Proprietes). Deux genres : SCREEN (disposition
  libre : TEXT, FIELD AT, BUTTON AT, BOX) et FORM (disposition automatique,
  champs types avec leurs regles : REQUIRED, READONLY, RANGE, PATTERN...).
  Le concepteur lit l'ecran ou le formulaire sous le curseur du source,
  puis l'y remplace, l'insere au curseur ou cree un nouveau programme qui
  l'affiche (CALL SCREEN).

  Executer : le programme Pascal/4 (programme en mode texte) est lance dans
  une nouvelle session, dans une fenetre OS/2 ; CMD.EXE fait PAUSE a la
  fin. Le repertoire du source en lecture seule (CD-ROM) : le source est
  enregistre et compile dans le repertoire de travail.

  Touches : F2 enregistrer, F3 ouvrir, Alt+F3 fermer, F6 fenetre suivante,
  F9 compiler, Maj+F9 verifier la syntaxe, Ctrl+F9 executer, Alt+X
  quitter, plus celles de l'editeur de Pascal Developer.

  Sources UTF-8 (methode de C++ Developer, demande 381) : voir RawUnits,
  LoadFile et SaveFile ; l'editeur montre un source UTF-8 en page 850 et
  l'enregistre sans perte (lignes non modifiees recopiees octet par
  octet, debut et fin communs d'une ligne modifiee gardes tels quels,
  perte annoncee avant d'enregistrer). L'encodage est dans la ligne
  d'etat ; menu Fichier, Encodage : UTF-8, UTF-8 avec BOM, page 850,
  Rouvrir en UTF-8, Rouvrir en page 850. Tabulations : 8 colonnes, comme
  avant.

  Parametres : fichiers sources a ouvrir (.ABAP ou .ABP : importes) ;
  P4DEV /TEST : essais internes sans fenetre (sources UTF-8 : detection,
  conversion, fichiers UTF-8, UTF-8 avec BOM et page 850 ouverts puis
  enregistres a l'identique, lignes modifiees, perte annoncee, 2000
  lignes), resultats sur la sortie standard et sur COM1. }

Uses Dos;

Const
  WM_CREATE = $0001; WM_SIZE = $0007; WM_SETFOCUS = $000F;
  WM_COMMAND = $0020; WM_PAINT = $0023; WM_TIMER = $0024;
  WM_CLOSE = $0029; WM_QUIT = $002A; WM_CONTROL = $0030; WM_INITMENU = $0033;
  WM_MOUSEMOVE = $0070; WM_BUTTON1DOWN = $0071; WM_BUTTON1UP = $0072; WM_BUTTON1DBLCLK = $0073;
  WM_BUTTON2DOWN = $0074; WM_BUTTON2UP = $0075; WM_CHAR = $007A;
  FCF_TITLEBAR = 1; FCF_SYSMENU = 2; FCF_SIZEBORDER = 8; FCF_MINBUTTON = $10; FCF_MAXBUTTON = $20;
  FCF_DLGBORDER = $200; FCF_TASKLIST = $800;
  HWND_DESKTOP = 1; HWND_TOP = 3;
  SWP_SIZE = 1; SWP_MOVE = 2; SWP_ZORDER = 4; SWP_SHOW = 8; SWP_ACTIVATE = $80;
  WS_VISIBLE = $80000000; WS_TABSTOP = $00020000;
  WC_BUTTON = $FFFF0003; WC_STATIC = $FFFF0005; WC_ENTRYFIELD = $FFFF0006; WC_LISTBOX = $FFFF0007;
  BS_PUSHBUTTON = 0; BS_DEFAULT = $0400; ES_AUTOSCROLL = 4; ES_MARGIN = 8;
  EM_SETTEXTLIMIT = $0143; EM_SETSEL = $0142;
  LM_DELETEALL = $016E; LM_INSERTITEM = $0161; LM_QUERYSELECTION = $0165; LM_SELECTITEM = $0164;
  LN_SELECT = 1; LN_ENTER = 5;
  MIS_TEXT = 1; MIS_SEPARATOR = 4; MIS_SUBMENU = $10;
  MIA_CHECKED = $2000; MIA_DISABLED = $4000; MM_SETITEMATTR = $0192;
  MB_OK = 0; MB_YESNO = 4; MB_YESNOCANCEL = 5; MB_INFORMATION = $30; MB_WARNING = $20; MB_ERROR = $40;
  MB_QUERY = $10; MB_MOVEABLE = $4000; MBID_YES = 6; MBID_NO = 7; MBID_CANCEL = 2;
  KC_CHAR = 1; KC_VIRTUALKEY = 2; KC_SHIFT = 8; KC_CTRL = $10; KC_ALT = $20; KC_KEYUP = $40;
  VK_BACKSPACE = $05; VK_TAB = $06; VK_BACKTAB = $07; VK_NEWLINE = $08; VK_ESC = $0F;
  VK_PAGEUP = $11; VK_PAGEDOWN = $12; VK_END = $13; VK_HOME = $14; VK_LEFT = $15; VK_UP = $16;
  VK_RIGHT = $17; VK_DOWN = $18; VK_INSERT = $1A; VK_DELETE = $1B; VK_ENTER = $1E;
  VK_F1 = $20;
  SPTR_ARROW = 1; SPTR_TEXT = 2; SPTR_WAIT = 3; SPTR_SIZENWSE = 5; SPTR_MOVE = 10;
  CLR_WHITE = -2; CLR_BLACK = -1; CLR_BLUE = 1; CLR_RED = 2; CLR_PINK = 3; CLR_GREEN = 4;
  CLR_CYAN = 5; CLR_YELLOW = 6; CLR_DARKGRAY = 8; CLR_DARKBLUE = 9; CLR_DARKRED = 10;
  CLR_DARKPINK = 11; CLR_DARKGREEN = 12; CLR_DARKCYAN = 13; CLR_BROWN = 14; CLR_PALEGRAY = 15;
  { couleurs du systeme (barres de titre, comme les cadres de PM) }
  SYSCLR_INACTIVETITLE = -22; SYSCLR_ACTIVETITLE = -23;
  SYSCLR_ACTIVETITLETEXT = -28; SYSCLR_INACTIVETITLETEXT = -29;
  DRO_FILL = 1; DRO_OUTLINE = 2;
  DT_CENTER = $100; DT_VCENTER = $400; DT_MNEMONIC = $2000;

  { --- commandes --- }
  CM_NEW = 101; CM_OPEN = 102; CM_SAVE = 103; CM_SAVEAS = 104; CM_SAVEALL = 105;
  CM_CLOSE = 106; CM_EXIT = 107;
  CM_CUT = 201; CM_COPY = 202; CM_PASTE = 203; CM_CLEAR = 204; CM_SELALL = 205;
  CM_FIND = 301; CM_FINDNEXT = 302; CM_GOTO = 303; CM_OPENCUR = 304;
  CM_RUN = 401; CM_PARAMS = 402;
  CM_COMPILE = 501; CM_INFO = 502; CM_TGTPM = 503; CM_TGTCON = 504;
  CM_TILE = 601; CM_CASCADE = 602; CM_NEXT = 603; CM_MESSAGES = 604; CM_CLOSEALL = 605;
  CM_WIN0 = 650;                       { 650..665 : fenetres (menu Fenetre) }
  CM_KEYS = 701; CM_ABOUT = 702;
  { --- Pascal/4 Developer : commandes de plus --- }
  CM_NEWTPL = 108; CM_IMPORT = 109;
  CM_SYNTAX = 505; CM_TRANSLATE = 506; CM_OPTIONS = 507; CM_OPENGEN = 508;
  CM_DESIGNER = 801;
  CM_LANGREF = 703;
  { Fichier, Encodage (sources UTF-8 dans l'editeur, comme C++ Developer) }
  CM_ENCMENU = 142; CM_ENCUTF8 = 143; CM_ENCBOM = 144; CM_ENC850 = 145;
  CM_REOPENU8 = 146; CM_REOPEN850 = 147;
  DM_TPL = 6; DM_IMPORT = 7;
  BS_AUTOCHECKBOX = 2; BM_QUERYCHECK = $0124; BM_SETCHECK = $0125;
  { mots de Pascal/4 (coloration en brun) }
  KW4A = ' TABLE TABLES DOMAIN SELECT FROM WHERE INTO LOOP ENDLOOP APPEND READ MODIFY DELETE INSERT ' +
         'UPDATE COMMIT ROLLBACK WORK REPORT SCREEN FORM FIELD BUTTON TEXT BOX CALL PARAMETERS ';
  KW4B = ' SELECTOPTIONS SELECT-OPTIONS CORRESPONDING ON INITIALIZATION VALIDATE TRANSACTION MESSAGE ' +
         'MODULE IMPORTING EXPORTING DATABASE EXEC SQL ENDEXEC ENDSELECT PRINT HEADER DETAIL ';
  KW4C = ' FOOTER PAGEFOOTER SUBTOTAL ULINE NEWLINE SKIP TITLE PAGEWIDTH PAGELENGTH DATA SORT BY AT ' +
         'SIZE WIDTH CAPTION LABEL READONLY REQUIRED RANGE PATTERN VALUES DEFAULT KEY UNIQUE ';
  KW4D = ' STANDARD SORTED HASHED COLLECT ENDAT FIRST LAST CLEAR FREE DESCRIBE FILTER ASSIGN ' +
         'ASSIGNING UNASSIGN FIELD-SYMBOLS START FINISH COMMAND ORDER SINGLE COUNT CURSOR FETCH ';
  KW4E = ' OPEN CLOSE AUTHORITY CHECK ENQUEUE DEQUEUE SUBMIT REMOTE DESTINATION JOB BACKGROUND ' +
         'RETURN NAME TYPE MINIMUM MAXIMUM DESCRIPTION REFERENCES CONNECT DISCONNECT ';
  KW4F = ' DECIMAL NUMERIC CURRENCY QUANTITY DATE TIME DATETIME TIMESTAMP TRY EXCEPT RAISE ' +
         'ENDTRY SYS NEW-PAGE NEWPAGE LINES INDEX TRANSPORTING ADJACENT DUPLICATES ';
  ID_DOK = 1; ID_DCANCEL = 2; ID_DEF = 20; ID_DLIST = 21;
  { dialogues }
  DM_SAVEAS = 1; DM_FIND = 2; DM_GOTO = 3; DM_PARAMS = 4; DM_OPEN = 5;

  { --- limites et dimensions --- }
  MAXWIN = 16;                         { fenetres (sources et Messages) }
  MAXLEN = 250;                        { longueur d'une ligne de source }
  SLOT = 256;                          { octets par ligne dans le bloc d'un document }
  { encodage d'un source (comme C++ Developer, demande 381) : page 850
    (defaut d'un nouveau document), UTF-8, UTF-8 avec BOM (EF BB BF) }
  EN_850 = 0; EN_UTF8 = 1; EN_BOM = 2;
  { fin d'une ligne d'origine : aucune (derniere ligne), LF, CR LF, CR }
  OE_NONE = 0; OE_LF = 1; OE_CRLF = 2; OE_CR = 3;
  ORGSZ = 12;                          { origine d'une case : decalage, longueur+fin, pertes }
  MAXUN = 600;                         { unites (caracteres) d'une ligne d'origine analysees }
  MAXMSG = 300;                        { lignes de la fenetre Messages }
  CHW = 8; CHH = 16;                   { cellule de la police du systeme }
  BRD = 3;                             { bordure des fenetres d'edition }
  TTLH = 20;                           { barre de titre }
  SBW = 16;                            { barres de defilement }
  STATH = 22;                          { barre d'etat }
  TABSZ = 2;                           { tabulation : espaces }
  WK_EDIT = 1; WK_MSG = 2;
  { glisser de la souris }
  DG_NONE = 0; DG_MOVE = 1; DG_SIZE = 2; DG_VTHUMB = 3; DG_HTHUMB = 4; DG_SEL = 5;
  { etats du lexeur de coloration (debut de ligne) }
  ST_NORMAL = 0; ST_BRACE = 1; ST_PAREN = 2;
  { mots reserves et directives de Turbo Pascal (coloration ; ceux de
    Pascal/4 : KW4A a KW4F) }
  { (deux chaines : une constante chaine a au plus 255 caracteres) }
  KEYWORDS = ' AND ARRAY ASM BEGIN CASE CONST CONSTRUCTOR DESTRUCTOR DIV DO DOWNTO ELSE END ' +
             'EXPORTS FILE FOR FUNCTION GOTO IF IMPLEMENTATION IN INHERITED INLINE INTERFACE ';
  KEYWORDS2 = ' LABEL LIBRARY MOD NIL NOT OBJECT OF OR PACKED PROCEDURE PROGRAM RECORD REPEAT SET ' +
              'SHL SHR STRING THEN TO TYPE UNIT UNTIL USES VAR WHILE WITH XOR ';
  DIRECTIVES = ' ABSOLUTE ASSEMBLER EXTERNAL FAR FORWARD INTERRUPT NEAR PRIVATE PUBLIC ' +
               'VIRTUAL NAME INDEX ';

Type
  PStr = ^String;
  PLong = ^LongInt;
  PByte = ^Byte;
  TWin = Record
    Used : Boolean;
    Kind : LongInt;                    { WK_EDIT ou WK_MSG }
    X, Y, W, H : LongInt;              { position dans la zone de travail (haut gauche) }
    NX, NY, NW, NH : LongInt;          { position avant agrandissement }
    Max : Boolean;
    FileName : String;                 { '' : sans nom }
    Untitled : LongInt;                { numero de NONAMEnn.PAS }
    Modified : Boolean;
    NLines, Cap : LongInt;             { lignes, capacite du bloc }
    Mem : LongInt;                     { bloc : lignes (SLOT octets), index, pile libre, etats }
    IdxOfs, FreeOfs, StOfs : LongInt;
    FreeCnt : LongInt;
    StValid : LongInt;                 { etats de coloration valides pour les lignes 0..StValid-1 }
    CX, CY : LongInt;                  { curseur : colonne et ligne (0 = premiere) }
    TopL, LeftC : LongInt;             { defilement }
    SelOn : Boolean;
    SAX, SAY : LongInt;                { ancre de la selection }
    Num : LongInt;                     { numero affiche dans le titre }
    ShownMod : Boolean;                { etat Modifie dessine dans le titre }
    Caption : String[40];              { titre d'une fenetre sans fichier (reference...) }
    { encodage et fichier d'origine (sources UTF-8, voir LoadFile) }
    Enc : LongInt;                     { EN_850, EN_UTF8, EN_BOM : encodage a l'enregistrement }
    OrgUtf : Boolean;                  { les lignes d'origine sont lues comme de l'UTF-8 }
    Eol : LongInt;                     { fin de ligne des nouvelles lignes (0 : CR LF) }
    NoFinalEol : Boolean;              { pas de fin de ligne apres la derniere ligne }
    RawMem, RawLen : LongInt;          { octets du fichier tels quels (0 : aucun) }
    OrgOfs : LongInt;                  { origines des cases dans le bloc }
    LosMem, LosN, LosTot : LongInt;    { lignes d'origine a perte (voir LosBuild) }
  End;

Var
  Hab, Hmq, Frame, Client, MenuHw, CtxMenu, Dummy : LongInt;
  CW, CH : LongInt;                    { zone client }
  Wins : Array[0..MAXWIN - 1] Of TWin;
  ZOrd : Array[0..MAXWIN - 1] Of LongInt;  { ordre d'empilement : ZOrd[NZ-1] = active }
  NZ : LongInt;
  MsgWin : LongInt;                    { fenetre Messages (-1) }
  MsgText : Array[0..MAXMSG - 1] Of String;
  MsgLine : Array[0..MAXMSG - 1] Of LongInt;
  MsgCount, MsgSel, MsgTop : LongInt;
  MsgKind : Array[0..MAXMSG - 1] Of Byte;  { 0 : source .P4, 1 : Pascal traduit, 2 : source ABAP }
  MsgK : LongInt;                     { genre des messages ajoutes (MsgAdd) }
  LastAbap : String;                  { dernier programme ABAP/4 importe }
  InsMode : Boolean;
  Target : LongInt;                    { 0 : executable PE (OS2-Zero), 1 : LX (OS/2 d'origine) }
  RunParams : String;
  FindText : String;
  UntitledSeq, WinSeq : LongInt;
  StatusMsg : String;
  { glisser de la souris }
  Drag, DragWin, DragDX, DragDY : LongInt;
  { derniere compilation (Information) }
  LastSrc, LastExe : String;
  LastGen : String;                    { programme Pascal traduit (NOM.PAS) }
  LastOk, LastDone : Boolean;
  LastLines, LastCode, LastData, LastImports, LastSize, LastErrs, LastWarns, LastTime : LongInt;
  LastTarget : LongInt;
  { repertoires }
  ExeDir, WorkDir, CompilerPath : String;
  { dialogue courant (non modal) }
  DlgFr, DlgCl, DlgEf, DlgLb, DlgMode : LongInt;
  DlgPrompt, DlgDir : String;
  { boites Information et A propos }
  InfoFr, AboutFr : LongInt;
  CompFr, CompCl, PrgMem, CompLastLine, CompLastPh : LongInt;   { boite de compilation, progression d'OS2PC }
  NameZ, NameZ2, TxtBuf, ArgBuf, FailBuf : Array[0..1023] Of Byte;
  MenuT : Array[0..4095] Of Byte;
  MenuLen : LongInt;
  Qmsg : Array[0..7] Of LongInt;
  ClipBuf : Array[0..16383] Of Byte;
  PicBmi : Array[0..15 + 64] Of Byte;  { BITMAPINFO2 (16 octets) + 16 couleurs }
  PicBits : Array[0..72 * 176 - 1] Of Byte;
  PicReady : Boolean;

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
Function GpiSetColor(Hps, C : LongInt) : LongInt; External 'PMGPI';
Function GpiMove(Hps, P : LongInt) : LongInt; External 'PMGPI';
Function GpiBox(Hps, Fl, P, H, V : LongInt) : LongInt; External 'PMGPI';
Function GpiLine(Hps, P : LongInt) : LongInt; External 'PMGPI';
Function GpiDrawBits(Hps, PBits, Pbmi, N, P, Rop, Fl : LongInt) : LongInt; External 'PMGPI';
Function WinInitShield(Hab, Hmq : LongInt) : LongInt; External 'PMVIOP' Name 'WININITSHIELD';
Function WinCreateConsole(Own, PTitle, Fl, PH : LongInt) : LongInt; External 'PMVIOP' Name 'WINCREATECONSOLE';
Function DosAllocMem(PPb, Cb, Flag : LongInt) : LongInt; External 'DOSCALLS';
Function DosFreeMem(P : LongInt) : LongInt; External 'DOSCALLS';
Function DosExecPgm(PObj, CbObj, Flags, PArg, PEnv, PRes, PName : LongInt) : LongInt; External 'DOSCALLS';
Function DosSetDefaultDisk(Disk : LongInt) : LongInt; External 'DOSCALLS';
Function DosSetCurrentDir(PName : LongInt) : LongInt; External 'DOSCALLS';
Function SetStdHandle(N, H : LongInt) : LongInt; External 'DOSCALLS';
Function KSes(Op, P1, P2 : LongInt) : LongInt; External 'DOSCALLS' Name 'KrnSesCtl';
Function KTicks : LongInt; External 'DOSCALLS' Name 'GetTickCount';
Function DosWaitChild(Action, Option, PRes, PPid, Pid : LongInt) : LongInt; External 'DOSCALLS';
Function DosKillProcess(Action, Pid : LongInt) : LongInt; External 'DOSCALLS';
Function DosSleep(Ms : LongInt) : LongInt; External 'DOSCALLS';
Function DosAllocSharedMem(PPb, PName, Cb, Flag : LongInt) : LongInt; External 'DOSCALLS';
Function DosGetNamedSharedMem(PPb, PName, Flag : LongInt) : LongInt; External 'DOSCALLS';
Function WinStartTimer(Hab, H, Id, Dt : LongInt) : LongInt; External 'PMWIN';
Function WinStopTimer(Hab, H, Id : LongInt) : LongInt; External 'PMWIN';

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

{ nombre avec separateur des milliers (espace) }
Function NStr(V : LongInt) : String;
Var S, R : String; K, N : LongInt;
Begin
  S := IStr(V);
  R := '';
  N := 0;
  For K := Length(S) DownTo 1 Do
  Begin
    If (N > 0) And (N Mod 3 = 0) And (S[K] <> '-') Then R := ' ' + R;
    R := S[K] + R;
    Inc(N);
  End;
  NStr := R;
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
  While (Length(S) > 0) And (S[Length(S)] = ' ') Do Delete(S, Length(S), 1);
  TrimR := S;
End;

Function Trim(S : String) : String;
Begin
  While (Length(S) > 0) And (S[1] = ' ') Do Delete(S, 1, 1);
  Trim := TrimR(S);
End;

Function IsIdCh(C : Char) : Boolean;
Begin
  IsIdCh := ((C >= 'A') And (C <= 'Z')) Or ((C >= 'a') And (C <= 'z')) Or
            ((C >= '0') And (C <= '9')) Or (C = '_');
End;

{ copie memoire avec recouvrement }
Procedure MemMove(Src, Dst, N : LongInt);
Var Ps, Pd : PByte;
Begin
  If N <= 0 Then Exit;
  Ps := Pointer(Src); Pd := Pointer(Dst);
  Move(Ps^, Pd^, N);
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

{ repertoire d'un chemin (avec \ final), nom sans repertoire, extension }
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

Function ChangeExt(S, E : String) : String;
Var K : LongInt;
Begin
  K := Length(S);
  While (K > 0) And (S[K] <> '.') And (S[K] <> '\') And (S[K] <> ':') Do Dec(K);
  If (K > 0) And (S[K] = '.') Then S := Copy(S, 1, K - 1);
  ChangeExt := S + E;
End;

Function HasExt(S : String) : Boolean;
Var K : LongInt;
Begin
  K := Length(S);
  While (K > 0) And (S[K] <> '.') And (S[K] <> '\') And (S[K] <> ':') Do Dec(K);
  HasExt := (K > 0) And (S[K] = '.');
End;

{ chemin complet (lecteur et repertoire courants) }
Function FullPath(S : String) : String;
Begin
  If S = '' Then FullPath := ''
  Else FullPath := UpStr(FExpand(S));
End;

Procedure ShowMsg(Text, Cap : String; Fl : LongInt);
Begin
  Dummy := WinMessageBox(HWND_DESKTOP, Frame, Z(Text), Z2(Cap), 0, Fl Or MB_MOVEABLE);
End;

{ messages de plus de 255 caracteres (limite des chaines) : texte cumule
  dans LBuf par LAdd, puis affiche par LMsgBox }
Var
  LBuf : Array[0..4095] Of Byte;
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
    If LLen < 4094 Then
    Begin
      LBuf[LLen] := Ord(S[K]);
      Inc(LLen);
    End;
  LBuf[LLen] := 0;
End;

Function LMsgBox(Cap : String; Fl : LongInt) : LongInt;
Begin
  LMsgBox := WinMessageBox(HWND_DESKTOP, Frame, LongInt(@LBuf), Z2(Cap), 0, Fl Or MB_MOVEABLE);
End;

Function AskYesNo(Text, Cap : String; Fl : LongInt) : LongInt;
Begin
  AskYesNo := WinMessageBox(HWND_DESKTOP, Frame, Z(Text), Z2(Cap), 0, Fl Or MB_MOVEABLE);
End;

{ caracteres du CP850 pour les accents des messages }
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
        'e' : R := R + Chr(130);       { e aigu }
        'E' : R := R + Chr(144);       { E aigu }
        'g' : R := R + Chr(138);       { e grave }
        'a' : R := R + Chr(133);       { a grave }
        'c' : R := R + Chr(135);       { c cedille }
        'o' : R := R + Chr(147);       { o circonflexe }
        'i' : R := R + Chr(140);       { i circonflexe }
        'u' : R := R + Chr(150);       { u circonflexe }
        'x' : R := R + Chr(136);       { e circonflexe }
      Else R := R + S[K];
      End;
    End
    Else R := R + S[K];
    Inc(K);
  End;
  Acc := R;
End;

{ ==================================================================== }
{ Documents : lignes dans un bloc DosAllocMem                           }
{ ==================================================================== }
{ Bloc d'un document de capacite C : C lignes de SLOT octets (chaines
  Pascal), puis l'index (C LongInt : ligne -> numero de case), la pile
  des cases libres (C LongInt) et l'etat de coloration au debut de
  chaque ligne (C octets). Inserer ou supprimer une ligne deplace
  seulement l'index. Sources UTF-8 : puis l'origine de chaque case
  (ORGSZ octets : decalage de la ligne dans le fichier d'origine RawMem
  ou -1, longueur plus fin de ligne OE_* dans les 4 bits du haut, nombre
  de caracteres a perte), voir LoadFile et SaveFile. }

Function BlockSize(C : LongInt) : LongInt;
Begin
  BlockSize := C * SLOT + C * 4 + C * 4 + C + C * ORGSZ;
End;

Function AllocBlock(C : LongInt) : LongInt;
Var P : LongInt;
Begin
  P := 0;
  If DosAllocMem(LongInt(@P), BlockSize(C), $13) <> 0 Then P := 0;
  AllocBlock := P;
End;

{ bloc de Sz octets (fichier d'origine, table des pertes ; 0 : echec) }
Function AllocRaw(Sz : LongInt) : LongInt;
Var P : LongInt;
Begin
  P := 0;
  If DosAllocMem(LongInt(@P), Sz, $13) <> 0 Then P := 0;
  AllocRaw := P;
End;

Procedure SetLayout(W : LongInt);
Begin
  Wins[W].IdxOfs := Wins[W].Cap * SLOT;
  Wins[W].FreeOfs := Wins[W].IdxOfs + Wins[W].Cap * 4;
  Wins[W].StOfs := Wins[W].FreeOfs + Wins[W].Cap * 4;
  Wins[W].OrgOfs := Wins[W].StOfs + Wins[W].Cap;
End;

Function SlotOf(W, I : LongInt) : LongInt;
Begin
  SlotOf := RdL(Wins[W].Mem + Wins[W].IdxOfs + I * 4);
End;

Function LineAddr(W, I : LongInt) : LongInt;
Begin
  LineAddr := Wins[W].Mem + SlotOf(W, I) * SLOT;
End;

Function GetLine(W, I : LongInt) : String;
Var P : PStr;
Begin
  If (W < 0) Or (I < 0) Or (I >= Wins[W].NLines) Then GetLine := ''
  Else
  Begin
    P := Pointer(LineAddr(W, I));
    GetLine := P^;
  End;
End;

Function LineLen(W, I : LongInt) : LongInt;
Begin
  If (I < 0) Or (I >= Wins[W].NLines) Then LineLen := 0
  Else LineLen := RdB(LineAddr(W, I));
End;

Procedure Touch(W, I : LongInt);
Begin
  If I < Wins[W].StValid Then Wins[W].StValid := MaxI(0, I);
  Wins[W].Modified := True;
End;

Procedure SetLine(W, I : LongInt; S : String);
Var P : PStr;
Begin
  If (I < 0) Or (I >= Wins[W].NLines) Then Exit;
  If Length(S) > MAXLEN Then S := Copy(S, 1, MAXLEN);
  P := Pointer(LineAddr(W, I));
  P^ := S;
  Touch(W, I + 1);
End;

{ nouveau document vide de capacite C (une ligne vide) }
Function DocInit(W, C : LongInt) : Boolean;
Var K : LongInt;
Begin
  DocInit := False;
  If C < 256 Then C := 256;
  Wins[W].Mem := AllocBlock(C);
  If Wins[W].Mem = 0 Then Exit;
  Wins[W].Cap := C;
  SetLayout(W);
  { cases libres : C-1 ... 0 (la case 0 sort en premier) }
  For K := 0 To C - 1 Do WrL(Wins[W].Mem + Wins[W].FreeOfs + K * 4, C - 1 - K);
  Wins[W].FreeCnt := C;
  Wins[W].NLines := 0;
  Wins[W].StValid := 0;
  DocInit := True;
End;

Procedure DocFree(W : LongInt);
Begin
  If Wins[W].Mem <> 0 Then Dummy := DosFreeMem(Wins[W].Mem);
  If Wins[W].RawMem <> 0 Then Dummy := DosFreeMem(Wins[W].RawMem);
  If Wins[W].LosMem <> 0 Then Dummy := DosFreeMem(Wins[W].LosMem);
  Wins[W].RawMem := 0; Wins[W].RawLen := 0;
  Wins[W].LosMem := 0; Wins[W].LosN := 0; Wins[W].LosTot := 0;
  Wins[W].Mem := 0;
  Wins[W].Cap := 0;
  Wins[W].NLines := 0;
End;

{ doubler la capacite }
Function DocGrow(W : LongInt) : Boolean;
Var NC, NM, K, OldCap, OldMem, OldIdx, OldSt, OldOrg : LongInt;
Begin
  DocGrow := False;
  OldCap := Wins[W].Cap;
  NC := OldCap * 2;
  NM := AllocBlock(NC);
  If NM = 0 Then Exit;
  OldMem := Wins[W].Mem;
  OldIdx := OldMem + Wins[W].IdxOfs;
  OldSt := OldMem + Wins[W].StOfs;
  OldOrg := OldMem + Wins[W].OrgOfs;
  MemMove(OldMem, NM, OldCap * SLOT);
  Wins[W].Mem := NM;
  Wins[W].Cap := NC;
  SetLayout(W);
  MemMove(OldIdx, NM + Wins[W].IdxOfs, OldCap * 4);
  MemMove(OldSt, NM + Wins[W].StOfs, OldCap);
  MemMove(OldOrg, NM + Wins[W].OrgOfs, OldCap * ORGSZ);
  { nouvelles cases libres OldCap..NC-1, au-dessous des anciennes libres }
  MemMove(OldMem + OldCap * SLOT + OldCap * 4, NM + Wins[W].FreeOfs + (NC - OldCap) * 4, Wins[W].FreeCnt * 4);
  For K := 0 To NC - OldCap - 1 Do WrL(NM + Wins[W].FreeOfs + K * 4, NC - 1 - K);
  Wins[W].FreeCnt := Wins[W].FreeCnt + NC - OldCap;
  Dummy := DosFreeMem(OldMem);
  DocGrow := True;
End;

{ inserer la ligne S avant la ligne I (I = NLines : a la fin) }
Function DocIns(W, I : LongInt; S : String) : Boolean;
Var Sl, A : LongInt;
Begin
  DocIns := False;
  If Wins[W].FreeCnt = 0 Then
    If Not DocGrow(W) Then
    Begin
      ShowMsg(Acc('M^emoire insuffisante : le fichier est trop grand.'), 'Pascal/4 Developer', MB_OK Or MB_ERROR);
      Exit;
    End;
  Dec(Wins[W].FreeCnt);
  Sl := RdL(Wins[W].Mem + Wins[W].FreeOfs + Wins[W].FreeCnt * 4);
  A := Wins[W].Mem + Wins[W].IdxOfs;
  MemMove(A + I * 4, A + (I + 1) * 4, (Wins[W].NLines - I) * 4);
  WrL(A + I * 4, Sl);
  Inc(Wins[W].NLines);
  WrB(Wins[W].Mem + Sl * SLOT, 0);
  { ligne nouvelle : sans origine dans le fichier (sources UTF-8) }
  WrL(Wins[W].Mem + Wins[W].OrgOfs + Sl * ORGSZ, -1);
  SetLine(W, I, S);
  Touch(W, I);
  DocIns := True;
End;

Procedure DocDel(W, I : LongInt);
Var A : LongInt;
Begin
  If (I < 0) Or (I >= Wins[W].NLines) Then Exit;
  A := Wins[W].Mem + Wins[W].IdxOfs;
  WrL(Wins[W].Mem + Wins[W].FreeOfs + Wins[W].FreeCnt * 4, SlotOf(W, I));
  Inc(Wins[W].FreeCnt);
  MemMove(A + (I + 1) * 4, A + I * 4, (Wins[W].NLines - I - 1) * 4);
  Dec(Wins[W].NLines);
  Touch(W, I);
End;

{ ==================================================================== }
{ Coloration syntaxique : etat (commentaire ouvert) au debut des lignes }
{ ==================================================================== }

{ etat a la fin de la ligne S commencee dans l'etat St }
Function ScanState(S : String; St : LongInt) : LongInt;
Var K, N : LongInt; C : Char;
Begin
  K := 1;
  N := Length(S);
  While K <= N Do
  Begin
    C := S[K];
    If St = ST_BRACE Then
    Begin
      If C = '}' Then St := ST_NORMAL;
      Inc(K);
    End
    Else If St = ST_PAREN Then
    Begin
      If (C = '*') And (K < N) And (S[K + 1] = ')') Then
      Begin
        St := ST_NORMAL;
        Inc(K);
      End;
      Inc(K);
    End
    Else
    Begin
      If C = '{' Then St := ST_BRACE
      Else If (C = '(') And (K < N) And (S[K + 1] = '*') Then
      Begin
        St := ST_PAREN;
        Inc(K);
      End
      Else If (C = '/') And (K < N) And (S[K + 1] = '/') Then K := N
      Else If C = '''' Then
      Begin
        Inc(K);
        While (K <= N) And (S[K] <> '''') Do Inc(K);
      End;
      Inc(K);
    End;
  End;
  ScanState := St;
End;

Function StateAt(W, I : LongInt) : LongInt;
Var K, St : LongInt;
Begin
  If I <= 0 Then
  Begin
    StateAt := ST_NORMAL;
    Exit;
  End;
  If I > Wins[W].NLines Then I := Wins[W].NLines;
  If Wins[W].StValid < 1 Then
  Begin
    WrB(Wins[W].Mem + Wins[W].StOfs, ST_NORMAL);
    Wins[W].StValid := 1;
  End;
  K := Wins[W].StValid - 1;
  St := RdB(Wins[W].Mem + Wins[W].StOfs + K);
  While K < I Do
  Begin
    St := ScanState(GetLine(W, K), St);
    Inc(K);
    If K < Wins[W].Cap Then WrB(Wins[W].Mem + Wins[W].StOfs + K, St);
    Wins[W].StValid := K + 1;
  End;
  StateAt := RdB(Wins[W].Mem + Wins[W].StOfs + I);
End;

{ ==================================================================== }
{ Page 850 et UTF-8 : sources UTF-8 dans l'editeur (methode de C++     }
{ Developer, demande 381)                                              }
{ ==================================================================== }
{ point de code Unicode des octets 128..255 de la page 850 }
Const
  Cp850Uni : Array[0..127] Of Word = (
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
    $00B0, $00A8, $00B7, $00B9, $00B3, $00B2, $25A0, $00A0
  );

{ octet de la page 850 d'un point de code ('?' s'il n'y est pas ;
  guillemets et tirets typographiques rapproches) }
Function UniTo850(U : LongInt) : LongInt;
Var K : LongInt;
Begin
  If U < 128 Then
  Begin
    UniTo850 := U;
    Exit;
  End;
  For K := 0 To 127 Do
    If Cp850Uni[K] = U Then
    Begin
      UniTo850 := K + 128;
      Exit;
    End;
  Case U Of
    $2018, $2019 : UniTo850 := 39;
    $201C, $201D : UniTo850 := 34;
    $2013, $2014 : UniTo850 := 45;
    $2026 : UniTo850 := 46;
    { euro : E (l'octet D5h de la page 858 est un cadre dans la police de
      PM ; demande 381) }
    $20AC : UniTo850 := 69;
  Else UniTo850 := 63;
  End;
End;

{ ligne UTF-8 -> page 850 (un octet qui n'est pas de l'UTF-8 valide est
  garde tel quel) }
Function Utf8To850(Const S : String) : String;
Var K, N, C, U : LongInt; R : String;
Begin
  R := '';
  N := Length(S);
  K := 1;
  While K <= N Do
  Begin
    C := Ord(S[K]);
    If (C >= $C2) And (C <= $DF) And (K < N) And ((Ord(S[K + 1]) And $C0) = $80) Then
    Begin
      U := ((C And $1F) Shl 6) Or (Ord(S[K + 1]) And $3F);
      R := R + Chr(UniTo850(U));
      K := K + 2;
    End
    Else If (C >= $E0) And (C <= $EF) And (K + 1 < N) And ((Ord(S[K + 1]) And $C0) = $80) And
            ((Ord(S[K + 2]) And $C0) = $80) Then
    Begin
      U := ((C And $0F) Shl 12) Or ((Ord(S[K + 1]) And $3F) Shl 6) Or (Ord(S[K + 2]) And $3F);
      If U <> $FEFF Then R := R + Chr(UniTo850(U));
      K := K + 3;
    End
    Else If (C >= $F0) And (C <= $F4) And (K + 2 < N) And ((Ord(S[K + 1]) And $C0) = $80) Then
    Begin
      R := R + '?';
      K := K + 4;
    End
    Else
    Begin
      R := R + S[K];
      Inc(K);
    End;
  End;
  Utf8To850 := R;
End;

{ --- sources UTF-8 dans l'editeur (comme C++ Developer, demande 381) ---

  L'editeur garde le texte d'un document en page 850 (la police de PM) :
  une ligne de MAXLEN caracteres au plus par case. A l'ouverture
  (LoadFile), le fichier entier est lu tel quel dans un bloc (RawMem).
  Il est de l'UTF-8 s'il commence par la marque EF BB BF (BOM), ou si
  toutes ses suites d'octets de 80h et plus sont de l'UTF-8 valide (sans
  forme trop longue ni substitut, U8Valid) et qu'il y en a au moins une ;
  sinon il est lu en page 850, octets tels quels, comme avant. Chaque
  ligne est decodee (RawUnits : UTF-8 -> page 850 par UniTo850,
  tabulations developpees) et sa case retient son origine : decalage et
  longueur dans RawMem, fin de ligne (LF, CR LF, CR ou aucune) et nombre
  de caracteres "a perte" : ceux qui ne se reecrivent pas a l'identique
  depuis la page 850 (cadres Unicode, symboles, emoji, lettres d'autres
  alphabets, montres par ? ou par un signe proche ; un ^Z, une marque
  FEFF au milieu du fichier ou un octet invalide d'un fichier force en
  UTF-8).

  A l'enregistrement (SaveFile), sans perte :
  - une ligne dont le texte est encore celui de son origine (meme apres
    une modification annulee) est recopiee octet par octet : accents,
    caracteres hors de la page 850, tabulations, espaces de fin, fin de
    ligne ;
  - une ligne modifiee garde les octets d'origine de son debut et de sa
    fin communs avec le nouveau texte (unites de RawUnits) : seul le
    milieu est converti de la page 850 en UTF-8 (ou laisse en 850) ; un
    caractere hors de la page 850 qu'on n'a pas touche survit ;
  - une ligne sans origine (inseree, collee, retablie par Annuler apres
    un effacement, deplacee) dont le texte est celui d'une ligne
    d'origine a perte reprend les octets de celle-ci (table LosMem, avec
    une cle de hachage du texte) ;
  - avant d'ecrire, SaveFile compte les caracteres a perte des lignes
    d'origine qui ne seraient pas reecrits (ligne effacee, modifiee a
    l'endroit du caractere, ou encodage change) : s'il y en a, une boite
    le dit et demande de confirmer.
  Le fichier est produit en memoire en deux passes (EmitLine : la taille
  et les pertes, puis les octets), ecrit par blocs de 32 Ko, puis devient
  le nouveau fichier d'origine (origines des lignes mises a jour).
  L'encodage (UTF-8, UTF-8 BOM, Page 850) est montre dans la ligne
  d'etat ; Fichier, Encodage choisit celui de l'enregistrement ou rouvre
  le fichier en forcant l'UTF-8 ou la page 850. Un nouveau document est
  en page 850 avec des fins de ligne CR LF, comme avant. Compiler
  enregistre les fichiers modifies dans leur encodage, sans fichier
  intermediaire : PASCAL4 lit les memes octets qu'avant. }

{ octets UTF-8 d'un caractere de la page 850 }
Function Cp850ToU8(C : Char) : String;
Var U : LongInt;
Begin
  If Ord(C) < 128 Then
  Begin
    Cp850ToU8 := C;
    Exit;
  End;
  U := Cp850Uni[Ord(C) - 128];
  If U < $800 Then Cp850ToU8 := Chr($C0 Or (U Shr 6)) + Chr($80 Or (U And 63))
  Else Cp850ToU8 := Chr($E0 Or (U Shr 12)) + Chr($80 Or ((U Shr 6) And 63)) + Chr($80 Or (U And 63));
End;

{ suite UTF-8 a l'adresse A (Rem octets disponibles) : sa longueur (2 a
  4) et son point de code U ; 0 : pas une suite valide (octet isole,
  forme trop longue, substitut, au-dela de 10FFFFh) }
Function U8Seq(A, Rem : LongInt; Var U : LongInt) : LongInt;
Var C, N, Lo, Hi, K, B : LongInt;
Begin
  U8Seq := 0;
  U := 0;
  C := RdB(A);
  Lo := $80; Hi := $BF;
  If (C >= $C2) And (C <= $DF) Then
  Begin
    N := 2;
    U := C And $1F;
  End
  Else If (C >= $E0) And (C <= $EF) Then
  Begin
    N := 3;
    U := C And $0F;
    If C = $E0 Then Lo := $A0;
    If C = $ED Then Hi := $9F;
  End
  Else If (C >= $F0) And (C <= $F4) Then
  Begin
    N := 4;
    U := C And $07;
    If C = $F0 Then Lo := $90;
    If C = $F4 Then Hi := $8F;
  End
  Else Exit;
  If Rem < N Then Exit;
  For K := 1 To N - 1 Do
  Begin
    B := RdB(A + K);
    If K > 1 Then
    Begin
      Lo := $80;
      Hi := $BF;
    End;
    If (B < Lo) Or (B > Hi) Then Exit;
    U := (U Shl 6) Or (B And $3F);
  End;
  U8Seq := N;
End;

{ le bloc (A, L) est-il de l'UTF-8 valide ? Hi : il contient au moins
  une suite de plusieurs octets }
Function U8Valid(A, L : LongInt; Var Hi : Boolean) : Boolean;
Var K, N, U : LongInt;
Begin
  U8Valid := False;
  Hi := False;
  K := 0;
  While K < L Do
  Begin
    If RdB(A + K) < $80 Then Inc(K)
    Else
    Begin
      N := U8Seq(A + K, L - K, U);
      If N = 0 Then Exit;
      Hi := True;
      K := K + N;
    End;
  End;
  U8Valid := True;
End;

{ ligne lue hors de l'editeur (premier commentaire d'un exemple) : en
  page 850 si c'est de l'UTF-8 valide avec au
  moins une suite de plusieurs octets, sinon telle quelle }
Function U8Line(S : String) : String;
Var Hi : Boolean;
Begin
  U8Line := S;
  If Length(S) = 0 Then Exit;
  If U8Valid(LongInt(@S[1]), Length(S), Hi) Then
    If Hi Then U8Line := Utf8To850(S);
End;

{ unite (caractere) de la ligne d'origine a l'adresse A (Rem octets) :
  rend sa longueur en octets ; Ch : caractere de la page 850 montre (-1 :
  rien, -2 : tabulation) ; Lo : 1 si l'unite ne se reecrit pas a
  l'identique a partir de Ch (hors de la page 850, ^Z, FEFF, octet
  invalide d'un fichier force en UTF-8) }
Function RawUnit(A, Rem : LongInt; Utf : Boolean; Var Ch, Lo : LongInt) : LongInt;
Var C, N, U : LongInt;
Begin
  RawUnit := 1;
  Lo := 0;
  C := RdB(A);
  Ch := C;
  If C = 9 Then Ch := -2
  Else If C = 26 Then
  Begin
    Ch := -1;
    Lo := 1;
  End
  Else If Utf And (C >= $80) Then
  Begin
    N := U8Seq(A, Rem, U);
    If N = 0 Then Lo := 1
    Else
    Begin
      RawUnit := N;
      If U = $FEFF Then
      Begin
        Ch := -1;
        Lo := 1;
      End
      Else
      Begin
        Ch := UniTo850(U);
        If (Ch < 128) Or (Cp850Uni[Ch - 128] <> U) Then Lo := 1;
      End;
    End;
  End;
End;

{ unites de la derniere ligne analysee par RawUnits : decalage et
  longueur dans la ligne d'origine, colonne et largeur dans le texte
  montre, caracteres a perte }
Var
  UnOfs, UnLen, UnCol, UnW, UnLoss : Array[0..MAXUN] Of LongInt;

{ analyser la ligne d'origine (A, L) : S, le texte montre (page 850,
  tabulations developpees, MAXLEN caracteres au plus) ; rend le nombre
  d'unites ; la derniere peut etre la "queue" (de largeur nulle) : ce qui
  depasse la colonne MAXLEN ou MAXUN unites, garde tel quel par
  EmitLine ; Loss : caracteres a perte de la ligne }
Function RawUnits(A, L : LongInt; Utf : Boolean; Var S : String; Var Loss : LongInt) : LongInt;
Var K, N, Ch, Lo, Len, Wd, J : LongInt;
Begin
  S := '';
  Loss := 0;
  N := 0;
  K := 0;
  While K < L Do
  Begin
    If (Length(S) >= MAXLEN) Or (N >= MAXUN - 1) Then
    Begin
      UnOfs[N] := K; UnLen[N] := L - K; UnCol[N] := Length(S); UnW[N] := 0; UnLoss[N] := 0;
      While K < L Do
      Begin
        K := K + RawUnit(A + K, L - K, Utf, Ch, Lo);
        UnLoss[N] := UnLoss[N] + Lo;
      End;
      Loss := Loss + UnLoss[N];
      Inc(N);
      Break;
    End;
    Len := RawUnit(A + K, L - K, Utf, Ch, Lo);
    UnOfs[N] := K; UnLen[N] := Len; UnCol[N] := Length(S); UnLoss[N] := Lo;
    If Ch = -2 Then
    Begin
      Wd := 8 - Length(S) Mod 8;
      If Length(S) + Wd > MAXLEN Then Wd := MAXLEN - Length(S);
      For J := 1 To Wd Do S := S + ' ';
    End
    Else If Ch = -1 Then Wd := 0
    Else
    Begin
      S := S + Chr(Ch);
      Wd := 1;
    End;
    UnW[N] := Wd;
    Loss := Loss + Lo;
    Inc(N);
    K := K + Len;
  End;
  RawUnits := N;
End;

{ cle de hachage d'un texte (positive) }
Function LineHash(Const S : String) : LongInt;
Var K, H : LongInt;
Begin
  H := Length(S);
  For K := 1 To Length(S) Do H := (((H And $03FFFFFF) Shl 5) Or (H Shr 26)) Xor Ord(S[K]);
  LineHash := H;
End;

{ --- origine de la ligne I (voir BlockSize) --- }
Function OrgAddr(W, I : LongInt) : LongInt;
Begin
  OrgAddr := Wins[W].Mem + Wins[W].OrgOfs + SlotOf(W, I) * ORGSZ;
End;

Procedure SetOrg(W, I, Ofs, Len, Eol, Loss : LongInt);
Var A : LongInt;
Begin
  A := OrgAddr(W, I);
  WrL(A, Ofs);
  WrL(A + 4, Len Or (Eol Shl 28));
  WrL(A + 8, Loss);
End;

{ fin de ligne des lignes sans origine }
Function DocEol(W : LongInt) : LongInt;
Begin
  If Wins[W].Eol = OE_NONE Then DocEol := OE_CRLF Else DocEol := Wins[W].Eol;
End;

{ --- table des lignes d'origine a perte, par decalage croissant (une
  entree de LOSSZ octets : decalage, longueur et fin, pertes, cle du
  texte montre, pertes gardees par l'enregistrement en cours) --- }
Const
  LOSSZ = 20;

Procedure LosBuild(W : LongInt);
Var K, N, A, Ofs, LE, Lo, P, Lo2 : LongInt; S : String;
Begin
  If Wins[W].LosMem <> 0 Then Dummy := DosFreeMem(Wins[W].LosMem);
  Wins[W].LosMem := 0; Wins[W].LosN := 0; Wins[W].LosTot := 0;
  If Wins[W].RawMem = 0 Then Exit;
  N := 0;
  For K := 0 To Wins[W].NLines - 1 Do
  Begin
    A := OrgAddr(W, K);
    If (RdL(A) >= 0) And (RdL(A + 8) > 0) Then Inc(N);
  End;
  If N = 0 Then Exit;
  P := AllocRaw(N * LOSSZ);
  If P = 0 Then Exit;
  N := 0;
  For K := 0 To Wins[W].NLines - 1 Do
  Begin
    A := OrgAddr(W, K);
    Ofs := RdL(A);
    Lo := RdL(A + 8);
    If (Ofs >= 0) And (Lo > 0) Then
    Begin
      LE := RdL(A + 4);
      If RawUnits(Wins[W].RawMem + Ofs, LE And $0FFFFFFF, Wins[W].OrgUtf, S, Lo2) > 0 Then ;
      WrL(P + N * LOSSZ, Ofs);
      WrL(P + N * LOSSZ + 4, LE);
      WrL(P + N * LOSSZ + 8, Lo);
      WrL(P + N * LOSSZ + 12, LineHash(S));
      WrL(P + N * LOSSZ + 16, 0);
      Wins[W].LosTot := Wins[W].LosTot + Lo;
      Inc(N);
    End;
  End;
  Wins[W].LosMem := P;
  Wins[W].LosN := N;
End;

{ l'enregistrement garde Kept caracteres a perte de l'origine Ofs }
Procedure LosKeep(W, Ofs, Kept : LongInt);
Var L, H, M, V, A : LongInt;
Begin
  If (Kept <= 0) Or (Wins[W].LosN = 0) Then Exit;
  L := 0; H := Wins[W].LosN - 1;
  While L <= H Do
  Begin
    M := (L + H) Div 2;
    A := Wins[W].LosMem + M * LOSSZ;
    V := RdL(A);
    If V = Ofs Then
    Begin
      If RdL(A + 16) < Kept Then WrL(A + 16, Kept);
      Exit;
    End;
    If V < Ofs Then L := M + 1 Else H := M - 1;
  End;
End;

{ --- sortie de SaveFile : EmA = 0 : compter seulement (EmPos) --- }
Var
  EmA, EmCap, EmPos : LongInt;

Procedure EmB(B : LongInt);
Begin
  If (EmA <> 0) And (EmPos < EmCap) Then WrB(EmA + EmPos, B);
  Inc(EmPos);
End;

Procedure EmRaw(A, L : LongInt);
Begin
  If L <= 0 Then Exit;
  If (EmA <> 0) And (EmPos + L <= EmCap) Then MemMove(A, EmA + EmPos, L);
  EmPos := EmPos + L;
End;

{ texte en page 850, ecrit en UTF-8 (Utf) ou tel quel }
Procedure EmText(Const S : String; Utf : Boolean);
Var K, J : LongInt; T : String;
Begin
  For K := 1 To Length(S) Do
    If Not Utf Or (Ord(S[K]) < 128) Then EmB(Ord(S[K]))
    Else
    Begin
      T := Cp850ToU8(S[K]);
      For J := 1 To Length(T) Do EmB(Ord(T[J]));
    End;
End;

Procedure EmEol(E : LongInt);
Begin
  If (E = OE_CRLF) Or (E = OE_CR) Then EmB(13);
  If (E = OE_CRLF) Or (E = OE_LF) Then EmB(10);
End;

{ ecrire la ligne K de W (Last : la derniere ecrite) ; Same : les octets
  d'origine sont dans l'encodage de l'enregistrement ; Rec (deuxieme
  passe) : la ligne ecrite devient l'origine de sa case }
Procedure EmitLine(W, K : LongInt; Last, Utf, Same, Rec : Boolean);
Var T, D : String; A, R, Ofs, LE, Ln, OwnEol, NLoss, Lo, N, I, J, P, Q, E, Start, H : LongInt;
    Done : Boolean;
Begin
  T := GetLine(W, K);
  Start := EmPos;
  OwnEol := OE_NONE; NLoss := 0; Done := False;
  A := OrgAddr(W, K);
  Ofs := RdL(A);
  If Same And (Ofs >= 0) Then
  Begin
    LE := RdL(A + 4);
    Ln := LE And $0FFFFFFF;
    OwnEol := (LE Shr 28) And 3;
    R := Wins[W].RawMem + Ofs;
    N := RawUnits(R, Ln, Utf, D, Lo);
    If D = T Then
    Begin
      { ligne inchangee : ses octets d'origine }
      EmRaw(R, Ln);
      NLoss := Lo;
    End
    Else
    Begin
      { ligne modifiee : le debut et la fin communs avec le texte gardent
        leurs octets d'origine, le milieu est converti }
      P := 0; I := 0;
      While (I < N) And (UnW[I] <= Length(T) - P) And
            (Copy(T, P + 1, UnW[I]) = Copy(D, UnCol[I] + 1, UnW[I])) Do
      Begin
        P := P + UnW[I];
        Inc(I);
      End;
      Q := Length(T); J := N - 1;
      While (J >= I) And (UnW[J] <= Q - P) And
            (Copy(T, Q - UnW[J] + 1, UnW[J]) = Copy(D, UnCol[J] + 1, UnW[J])) Do
      Begin
        Q := Q - UnW[J];
        Dec(J);
      End;
      D := Copy(T, P + 1, Q - P);
      If J = N - 1 Then
      Begin
        { rien de garde a la fin : espaces de fin retires, comme avant }
        D := TrimR(D);
        If D = '' Then
          While (I > 0) And (UnW[I - 1] > 0) And (UnLen[I - 1] = 1) And
                ((RdB(R + UnOfs[I - 1]) = 32) Or (RdB(R + UnOfs[I - 1]) = 9)) Do Dec(I);
      End;
      For E := 0 To I - 1 Do NLoss := NLoss + UnLoss[E];
      For E := J + 1 To N - 1 Do NLoss := NLoss + UnLoss[E];
      If I < N Then EmRaw(R, UnOfs[I]) Else EmRaw(R, Ln);
      EmText(D, Utf);
      If J + 1 < N Then EmRaw(R + UnOfs[J + 1], Ln - UnOfs[J + 1]);
    End;
    LosKeep(W, Ofs, NLoss);
    Done := True;
  End
  Else If Same And (Ofs < 0) And (Wins[W].LosN > 0) Then
  Begin
    { ligne sans origine : le texte d'une ligne d'origine a perte ? }
    H := LineHash(T);
    E := 0;
    While Not Done And (E < Wins[W].LosN) Do
    Begin
      A := Wins[W].LosMem + E * LOSSZ;
      If RdL(A + 12) = H Then
      Begin
        LE := RdL(A + 4);
        Ln := LE And $0FFFFFFF;
        R := Wins[W].RawMem + RdL(A);
        N := RawUnits(R, Ln, Utf, D, Lo);
        If D = T Then
        Begin
          EmRaw(R, Ln);
          OwnEol := (LE Shr 28) And 3;
          NLoss := Lo;
          If RdL(A + 16) < Lo Then WrL(A + 16, Lo);
          Done := True;
        End;
      End;
      Inc(E);
    End;
  End;
  If Not Done Then EmText(TrimR(T), Utf);
  Ln := EmPos - Start;
  { fin de ligne : celle de l'origine, sinon celle du document ; apres la
    derniere ligne, seulement si le fichier en avait une }
  E := OE_NONE;
  If Not Last Then
  Begin
    If OwnEol <> OE_NONE Then E := OwnEol Else E := DocEol(W);
  End
  Else If OwnEol <> OE_NONE Then E := OwnEol
  Else If Not Wins[W].NoFinalEol Then E := DocEol(W);
  EmEol(E);
  If Rec Then SetOrg(W, K, Start, Ln, E, NLoss);
End;


{ ==================================================================== }
{ Fichiers                                                              }
{ ==================================================================== }

Function ExpandTabs(S : String) : String;
Var R : String; K : LongInt;
Begin
  If Pos(#9, S) = 0 Then
  Begin
    ExpandTabs := S;
    Exit;
  End;
  R := '';
  For K := 1 To Length(S) Do
    If S[K] = #9 Then
    Begin
      Repeat
        R := R + ' ';
      Until (Length(R) Mod 8 = 0) Or (Length(R) >= MAXLEN);
    End
    Else If Length(R) < 255 Then R := R + S[K];
  ExpandTabs := R;
End;


{ charger le fichier N dans le document W (deja initialise) ; Faux si
  le fichier ne peut etre lu. Sources UTF-8 (comme C++ Developer,
  demande 381) : le fichier entier est garde
  tel quel (RawMem), son encodage detecte (ForceEnc : Rouvrir en...) et
  chaque ligne retient son origine (voir RawUnits et SaveFile) }
Var
  ForceEnc : LongInt;                  { -1 : detecter ; EN_UTF8 ou EN_850 : force }
  SaveLost : LongInt;                  { caracteres perdus au dernier SaveFile (essais) }
  TestMode : Boolean;                  { P4DEV /TEST : essais sans fenetre }

Function LoadFile(W : LongInt; N : String) : Boolean;
Var Sz, Cap, A, L, C, St, P, E, Nx, Kind, Loss, NLf, NCrLf, NCr, Got : LongInt;
    Utf, Hi, Bom : Boolean; S : String; F : File; Pb : PByte;
Begin
  LoadFile := False;
  Sz := FileSizeOf(N);
  If Sz < 0 Then Exit;
  Assign(F, N);
  {$I-} Reset(F, 1); {$I+}
  If IOResult <> 0 Then Exit;
  Cap := Sz + 16;
  A := AllocRaw(Cap);
  If A = 0 Then
  Begin
    Close(F);
    If IOResult <> 0 Then ;
    Exit;
  End;
  Wins[W].RawMem := A;
  L := 0;
  { par blocs de 32 Ko : le fichier entier, octets tels quels }
  Repeat
    C := MinI(32768, Cap - L);
    Got := 0;
    Pb := Pointer(A + L);
    {$I-} BlockRead(F, Pb^, C, Got); {$I+}
    If (IOResult <> 0) Or (Got <= 0) Then Break;
    L := L + Got;
  Until L >= Cap;
  Close(F);
  If IOResult <> 0 Then ;
  Wins[W].RawLen := L;
  { encodage : marque EF BB BF, ou UTF-8 valide avec au moins une suite
    de plusieurs octets ; sinon la page 850, octets tels quels }
  Bom := (L >= 3) And (RdB(A) = $EF) And (RdB(A + 1) = $BB) And (RdB(A + 2) = $BF);
  If ForceEnc = EN_850 Then Utf := False
  Else If ForceEnc = EN_UTF8 Then Utf := True
  Else
  Begin
    Utf := Bom;
    If Not Utf Then
      If U8Valid(A, L, Hi) Then Utf := Hi;
  End;
  St := 0;
  If Utf And Bom Then St := 3;
  If Not Utf Then Wins[W].Enc := EN_850
  Else If Bom Then Wins[W].Enc := EN_BOM
  Else Wins[W].Enc := EN_UTF8;
  Wins[W].OrgUtf := Utf;
  { lignes (CR LF, LF ou CR) }
  NLf := 0; NCrLf := 0; NCr := 0;
  Wins[W].NoFinalEol := False;
  P := St;
  While P < L Do
  Begin
    E := P;
    While (E < L) And (RdB(A + E) <> 10) And (RdB(A + E) <> 13) Do Inc(E);
    Kind := OE_NONE;
    Nx := E;
    If E < L Then
    Begin
      If RdB(A + E) = 10 Then
      Begin
        Kind := OE_LF; Nx := E + 1; Inc(NLf);
      End
      Else If (E + 1 < L) And (RdB(A + E + 1) = 10) Then
      Begin
        Kind := OE_CRLF; Nx := E + 2; Inc(NCrLf);
      End
      Else
      Begin
        Kind := OE_CR; Nx := E + 1; Inc(NCr);
      End;
    End;
    If RawUnits(A + P, E - P, Utf, S, Loss) >= 0 Then ;
    If Not DocIns(W, Wins[W].NLines, S) Then Break;
    SetOrg(W, Wins[W].NLines - 1, P, E - P, Kind, Loss);
    Wins[W].NoFinalEol := Kind = OE_NONE;
    P := Nx;
  End;
  { fin de ligne des lignes ajoutees : celle du fichier (la plus
    frequente), CR LF pour un fichier d'une seule ligne }
  If (NLf > 0) And (NLf >= NCrLf) And (NLf >= NCr) Then Wins[W].Eol := OE_LF
  Else If (NCr > 0) And (NCr > NCrLf) Then Wins[W].Eol := OE_CR
  Else Wins[W].Eol := OE_CRLF;
  If Wins[W].NLines = 0 Then
  Begin
    If DocIns(W, 0, '') Then ;
    Wins[W].NoFinalEol := False;
  End;
  LosBuild(W);
  Wins[W].Modified := False;
  LoadFile := True;
End;

{ enregistrer W dans N (voir RawUnits : sans perte) }
Function SaveFile(W : LongInt; N : String) : Boolean;
Var K, Last, Lost, Total, NewMem, E, P, C, Put : LongInt; Ok, Utf, Same : Boolean; F : File; Pb : PByte;
Begin
  SaveFile := False;
  SaveLost := 0;
  Utf := Wins[W].Enc <> EN_850;
  Same := (Wins[W].RawMem <> 0) And (Wins[W].OrgUtf = Utf);
  { sans les lignes vides ajoutees a la fin (celles du fichier restent) ;
    un document vide donne un fichier vide }
  Last := Wins[W].NLines - 1;
  While (Last >= 0) And (TrimR(GetLine(W, Last)) = '') And (RdL(OrgAddr(W, Last)) < 0) Do Dec(Last);
  { passe 1 : taille et caracteres perdus }
  For E := 0 To Wins[W].LosN - 1 Do WrL(Wins[W].LosMem + E * LOSSZ + 16, 0);
  EmA := 0; EmCap := 0; EmPos := 0;
  If Wins[W].Enc = EN_BOM Then EmPos := 3;
  For K := 0 To Last Do EmitLine(W, K, K = Last, Utf, Same, False);
  Total := EmPos;
  Lost := 0;
  For E := 0 To Wins[W].LosN - 1 Do
    Lost := Lost + RdL(Wins[W].LosMem + E * LOSSZ + 8) - RdL(Wins[W].LosMem + E * LOSSZ + 16);
  SaveLost := Lost;
  If (Lost > 0) And Not TestMode Then
  Begin
    LClr;
    LAdd(NameOf(N) + Acc(' contenait ') + IStr(Lost) + Acc(' caract^gre(s) absent(s) de la page de codes 850 '));
    LAdd(Acc('(cadres, symboles, emoji, autres alphabets...), que l''^editeur montre par ? ou par un signe proche. '));
    If Same Then LAdd(Acc('Des lignes qui les contenaient ont ^et^e effac^ees ou modifi^ees ^a leur place'))
    Else LAdd(Acc('L''encodage a chang^e (') + EncName(Wins[W].Enc) + ')');
    LAdd(Acc(' : ces caract^gres seront perdus (le fichier gardera ce que montre l''^editeur).'#10#10 +
             'Enregistrer quand m^xme ?'));
    If LMsgBox('Enregistrer', MB_YESNO Or MB_WARNING) <> MBID_YES Then Exit;
  End;
  NewMem := AllocRaw(Total + 16);
  If NewMem = 0 Then
  Begin
    ShowMsg(Acc('M^emoire insuffisante pour enregistrer ') + N + '.', 'Pascal/4 Developer', MB_OK Or MB_ERROR);
    Exit;
  End;
  { passe 2 : les octets ; chaque ligne ecrite devient son origine }
  EmA := NewMem; EmCap := Total + 16; EmPos := 0;
  If Wins[W].Enc = EN_BOM Then
  Begin
    EmB($EF); EmB($BB); EmB($BF);
  End;
  For K := 0 To Last Do EmitLine(W, K, K = Last, Utf, Same, True);
  EmA := 0;
  For K := Last + 1 To Wins[W].NLines - 1 Do WrL(OrgAddr(W, K), -1);
  If Wins[W].RawMem <> 0 Then Dummy := DosFreeMem(Wins[W].RawMem);
  Wins[W].RawMem := NewMem;
  Wins[W].RawLen := Total;
  Wins[W].OrgUtf := Utf;
  LosBuild(W);
  { ecriture par blocs de 32 Ko }
  Assign(F, N);
  {$I-} Rewrite(F, 1); {$I+}
  If IOResult <> 0 Then
  Begin
    ShowMsg(Acc('Impossible de cr^eer le fichier ') + N + '.', 'Pascal/4 Developer', MB_OK Or MB_ERROR);
    Exit;
  End;
  Ok := True;
  P := 0;
  While Ok And (P < Total) Do
  Begin
    C := MinI(Total - P, 32768);
    Put := 0;
    Pb := Pointer(NewMem + P);
    {$I-} BlockWrite(F, Pb^, C, Put); {$I+}
    If (IOResult <> 0) Or (Put <> C) Then Ok := False;
    P := P + C;
  End;
  {$I-} Close(F); {$I+}
  If IOResult <> 0 Then Ok := False;
  If Not Ok Then
  Begin
    ShowMsg(Acc('Erreur d''^ecriture du fichier ') + N + '.', 'Pascal/4 Developer', MB_OK Or MB_ERROR);
    Exit;
  End;
  Wins[W].Modified := False;
  SaveFile := True;
End;

{ ==================================================================== }
{ Dessin (coordonnees depuis le coin haut gauche de la zone client)     }
{ ==================================================================== }

Function WorkH : LongInt;
Begin
  WorkH := MaxI(0, CH - STATH);
End;

{ rectangle plein (X1, Y1) - (X2, Y2) exclus }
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

{ relief : clair en haut a gauche, sombre en bas a droite (Up) ou l'inverse }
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

{ texte : cellule haut gauche (X, Y), coupe a XMax }
Procedure TextAt(Hps, X, Y, XMax : LongInt; S : String; Fg, Bg : LongInt);
Var Rc : Array[0..3] Of LongInt;
Begin
  If (S = '') Or (X >= XMax) Then Exit;
  PutZ(LongInt(@TxtBuf), S);
  Rc[0] := X; Rc[1] := CH - Y - CHH; Rc[2] := MinI(XMax, X + Length(S) * CHW); Rc[3] := CH - Y;
  Dummy := WinDrawText(Hps, Length(S), LongInt(@TxtBuf), LongInt(@Rc), Fg, Bg, 0);
End;

{ texte centre dans (X1, Y1) - (X2, Y2) }
Procedure TextCenter(Hps, X1, Y1, X2, Y2 : LongInt; S : String; Fg, Bg : LongInt);
Var X, Y : LongInt;
Begin
  If Length(S) * CHW > X2 - X1 Then S := Copy(S, 1, MaxI(0, (X2 - X1) Div CHW));
  X := X1 + ((X2 - X1) - Length(S) * CHW) Div 2;
  Y := Y1 + ((Y2 - Y1) - CHH) Div 2;
  TextAt(Hps, X, Y, X2, S, Fg, Bg);
End;

{ petits triangles des boutons de defilement : Dir 0 haut, 1 bas, 2 gauche, 3 droite }
Procedure Arrow(Hps, X1, Y1, X2, Y2, Dir : LongInt);
Var Cx, Cy, K : LongInt;
Begin
  Cx := (X1 + X2) Div 2; Cy := (Y1 + Y2) Div 2;
  For K := 0 To 3 Do
    Case Dir Of
      0 : DrawLn(Hps, Cx - K, Cy - 2 + K, Cx + K, Cy - 2 + K, CLR_BLACK);
      1 : DrawLn(Hps, Cx - K, Cy + 1 - K, Cx + K, Cy + 1 - K, CLR_BLACK);
      2 : DrawLn(Hps, Cx - 2 + K, Cy - K, Cx - 2 + K, Cy + K, CLR_BLACK);
      3 : DrawLn(Hps, Cx + 1 - K, Cy - K, Cx + 1 - K, Cy + K, CLR_BLACK);
    End;
End;

{ ==================================================================== }
{ Fenetres : geometrie                                                  }
{ ==================================================================== }

Function TopWin : LongInt;
Begin
  If NZ > 0 Then TopWin := ZOrd[NZ - 1] Else TopWin := -1;
End;

{ fenetre d'edition active (-1 : aucune, ou la fenetre Messages est devant) }
Function ActEdit : LongInt;
Var W : LongInt;
Begin
  W := TopWin;
  If (W >= 0) And (Wins[W].Kind = WK_EDIT) Then ActEdit := W Else ActEdit := -1;
End;

Procedure Geo(W : LongInt; Var X, Y, Wd, Ht : LongInt);
Begin
  If Wins[W].Max Then
  Begin
    X := 0; Y := 0; Wd := CW; Ht := WorkH;
  End
  Else
  Begin
    X := Wins[W].X; Y := Wins[W].Y; Wd := Wins[W].W; Ht := Wins[W].H;
  End;
End;

{ zone du texte (X1, Y1) - (X2, Y2) exclus }
Procedure TextArea(W : LongInt; Var X1, Y1, X2, Y2 : LongInt);
Var X, Y, Wd, Ht : LongInt;
Begin
  Geo(W, X, Y, Wd, Ht);
  X1 := X + BRD; Y1 := Y + BRD + TTLH;
  X2 := X + Wd - BRD - SBW; Y2 := Y + Ht - BRD - SBW;
End;

Function Rows(W : LongInt) : LongInt;
Var X1, Y1, X2, Y2 : LongInt;
Begin
  TextArea(W, X1, Y1, X2, Y2);
  Rows := MaxI(1, (Y2 - Y1) Div CHH);
End;

Function Cols(W : LongInt) : LongInt;
Var X1, Y1, X2, Y2 : LongInt;
Begin
  TextArea(W, X1, Y1, X2, Y2);
  Cols := MaxI(1, (X2 - X1 - 4) Div CHW);
End;

Function ContentLines(W : LongInt) : LongInt;
Begin
  If Wins[W].Kind = WK_MSG Then ContentLines := MsgCount Else ContentLines := Wins[W].NLines;
End;

Function WinTitle(W : LongInt) : String;
Var T : String;
Begin
  If Wins[W].Kind = WK_MSG Then T := 'Messages'
  Else If (Wins[W].FileName = '') And (Wins[W].Caption <> '') Then T := Wins[W].Caption
  Else If Wins[W].FileName = '' Then T := 'NONAME' + IStr(Wins[W].Untitled) + '.P4'
  Else T := Wins[W].FileName;
  If (Wins[W].Kind = WK_EDIT) And Wins[W].Modified Then T := T + ' *';
  WinTitle := T;
End;

{ ==================================================================== }
{ Selection                                                             }
{ ==================================================================== }

{ debut (L1, C1) et fin (L2, C2) exclue de la selection, dans l'ordre }
Procedure SelRange(W : LongInt; Var L1, C1, L2, C2 : LongInt);
Begin
  If (Wins[W].SAY < Wins[W].CY) Or ((Wins[W].SAY = Wins[W].CY) And (Wins[W].SAX <= Wins[W].CX)) Then
  Begin
    L1 := Wins[W].SAY; C1 := Wins[W].SAX; L2 := Wins[W].CY; C2 := Wins[W].CX;
  End
  Else
  Begin
    L1 := Wins[W].CY; C1 := Wins[W].CX; L2 := Wins[W].SAY; C2 := Wins[W].SAX;
  End;
End;

Function HasSel(W : LongInt) : Boolean;
Begin
  HasSel := (W >= 0) And Wins[W].SelOn And
            ((Wins[W].SAX <> Wins[W].CX) Or (Wins[W].SAY <> Wins[W].CY));
End;

{ le caractere (L, C) est-il selectionne ? }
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

{ ==================================================================== }
{ Dessin des fenetres                                                   }
{ ==================================================================== }

{ couleurs des caracteres de la ligne S (etat St au debut) dans Col }
Var Col : Array[0..256] Of Byte;     { couleurs des caracteres (ColorLine) }

Procedure ColorLine(S : String; St : LongInt);
Var K, N, J, C0 : LongInt; Wd : String; Dir : Boolean;
Begin
  N := Length(S);
  K := 1;
  Dir := False;
  While K <= N Do
  Begin
    If St = ST_BRACE Then
    Begin
      If Dir Then Col[K] := CLR_DARKCYAN Else Col[K] := CLR_DARKGREEN;
      If S[K] = '}' Then
      Begin
        St := ST_NORMAL;
        Dir := False;
      End;
      Inc(K);
    End
    Else If St = ST_PAREN Then
    Begin
      Col[K] := CLR_DARKGREEN;
      If (S[K] = '*') And (K < N) And (S[K + 1] = ')') Then
      Begin
        Col[K + 1] := CLR_DARKGREEN;
        St := ST_NORMAL;
        Inc(K);
      End;
      Inc(K);
    End
    Else If S[K] = '{' Then
    Begin
      St := ST_BRACE;
      Dir := (K < N) And (S[K + 1] = '$');
      If Dir Then Col[K] := CLR_DARKCYAN Else Col[K] := CLR_DARKGREEN;
      Inc(K);
    End
    Else If (S[K] = '(') And (K < N) And (S[K + 1] = '*') Then
    Begin
      St := ST_PAREN;
      Col[K] := CLR_DARKGREEN; Col[K + 1] := CLR_DARKGREEN;
      K := K + 2;
    End
    Else If (S[K] = '/') And (K < N) And (S[K + 1] = '/') Then
    Begin
      While K <= N Do
      Begin
        Col[K] := CLR_DARKGREEN;
        Inc(K);
      End;
    End
    Else If S[K] = '''' Then
    Begin
      Col[K] := CLR_DARKRED;
      Inc(K);
      While (K <= N) And (S[K] <> '''') Do
      Begin
        Col[K] := CLR_DARKRED;
        Inc(K);
      End;
      If K <= N Then
      Begin
        Col[K] := CLR_DARKRED;
        Inc(K);
      End;
    End
    Else If (S[K] = '#') And (K < N) And (((S[K + 1] >= '0') And (S[K + 1] <= '9')) Or (S[K + 1] = '$')) Then
    Begin
      Col[K] := CLR_DARKRED;
      Inc(K);
      If (K <= N) And (S[K] = '$') Then
      Begin
        Col[K] := CLR_DARKRED;
        Inc(K);
      End;
      While (K <= N) And IsIdCh(S[K]) Do
      Begin
        Col[K] := CLR_DARKRED;
        Inc(K);
      End;
    End
    Else If ((S[K] >= '0') And (S[K] <= '9')) Or
            ((S[K] = '$') And (K < N) And (Pos(UpCase(S[K + 1]), '0123456789ABCDEF') > 0)) Then
    Begin
      Col[K] := CLR_DARKPINK;
      Inc(K);
      While (K <= N) And (IsIdCh(S[K]) Or (S[K] = '.')) Do
      Begin
        If (S[K] = '.') And (K < N) And (S[K + 1] = '.') Then Break;
        Col[K] := CLR_DARKPINK;
        Inc(K);
      End;
    End
    Else If IsIdCh(S[K]) Then
    Begin
      J := K;
      While (J <= N) And IsIdCh(S[J]) Do Inc(J);
      Wd := ' ' + UpStr(Copy(S, K, J - K)) + ' ';
      If (Pos(Wd, KEYWORDS) > 0) Or (Pos(Wd, KEYWORDS2) > 0) Then C0 := CLR_DARKBLUE
      Else If (Pos(Wd, KW4A) > 0) Or (Pos(Wd, KW4B) > 0) Or (Pos(Wd, KW4C) > 0) Or (Pos(Wd, KW4D) > 0) Or
              (Pos(Wd, KW4E) > 0) Or (Pos(Wd, KW4F) > 0) Then C0 := CLR_BROWN
      Else If Pos(Wd, DIRECTIVES) > 0 Then C0 := CLR_BLUE
      Else C0 := CLR_BLACK;
      While K < J Do
      Begin
        Col[K] := C0;
        Inc(K);
      End;
    End
    Else
    Begin
      Col[K] := CLR_BLACK;
      Inc(K);
    End;
  End;
End;

{ une ligne de texte de la fenetre d'edition W }
Procedure PaintLine(Hps, W, I, X1, Y, X2 : LongInt; Active : Boolean);
Var S, Run : String; K, C0, Fg, Bg, Fg0, Bg0, X, NC, Lc : LongInt;
  Sel : Boolean;
Begin
  FillR(Hps, X1, Y, X2, Y + CHH, CLR_WHITE);
  If I >= Wins[W].NLines Then Exit;
  S := GetLine(W, I);
  ColorLine(S, StateAt(W, I));
  NC := (X2 - X1 - 4) Div CHW;
  Lc := Wins[W].LeftC;
  X := X1 + 4;
  Run := '';
  Fg0 := 0; Bg0 := 0;
  For K := Lc + 1 To MinI(Length(S) + 1, Lc + NC) Do
  Begin
    Sel := InSel(W, I, K - 1);
    If K > Length(S) Then
    Begin
      { fin de ligne selectionnee : une case }
      If Not Sel Then Break;
      C0 := 32; Fg := CLR_WHITE; Bg := CLR_DARKBLUE;
    End
    Else
    Begin
      C0 := Ord(S[K]);
      If Sel Then Begin Fg := CLR_WHITE; Bg := CLR_DARKBLUE; End
      Else Begin Fg := Col[K]; Bg := CLR_WHITE; End;
    End;
    If (Run <> '') And ((Fg <> Fg0) Or (Bg <> Bg0)) Then
    Begin
      TextAt(Hps, X, Y, X2, Run, Fg0, Bg0);
      X := X + Length(Run) * CHW;
      Run := '';
    End;
    Run := Run + Chr(C0);
    Fg0 := Fg; Bg0 := Bg;
  End;
  If Run <> '' Then TextAt(Hps, X, Y, X2, Run, Fg0, Bg0);
  { curseur }
  If Active And (I = Wins[W].CY) And (Wins[W].CX >= Lc) And (Wins[W].CX < Lc + NC) Then
  Begin
    X := X1 + 4 + (Wins[W].CX - Lc) * CHW;
    If InsMode Then FillR(Hps, X, Y, X + 2, Y + CHH, CLR_BLACK)
    Else
    Begin
      If Wins[W].CX < Length(S) Then C0 := Ord(S[Wins[W].CX + 1]) Else C0 := 32;
      TextAt(Hps, X, Y, X2, Chr(C0), CLR_WHITE, CLR_BLACK);
    End;
  End;
End;

Procedure PaintText(Hps, W : LongInt; Active : Boolean);
Var X1, Y1, X2, Y2, R, K, I, Fg, Bg : LongInt; S : String;
Begin
  TextArea(W, X1, Y1, X2, Y2);
  If (X2 <= X1) Or (Y2 <= Y1) Then Exit;
  R := (Y2 - Y1 + CHH - 1) Div CHH;
  If Wins[W].Kind = WK_MSG Then
  Begin
    For K := 0 To R - 1 Do
    Begin
      I := Wins[W].TopL + K;
      If (I < MsgCount) And (I = MsgSel) And Active Then Begin Fg := CLR_WHITE; Bg := CLR_DARKBLUE; End
      Else If (I < MsgCount) And (MsgLine[I] = -2) Then Begin Fg := CLR_DARKRED; Bg := CLR_WHITE; End
      Else Begin Fg := CLR_BLACK; Bg := CLR_WHITE; End;
      FillR(Hps, X1, Y1 + K * CHH, X2, MinI(Y2, Y1 + (K + 1) * CHH), Bg);
      If I < MsgCount Then
      Begin
        S := Copy(MsgText[I], Wins[W].LeftC + 1, 255);
        TextAt(Hps, X1 + 4, Y1 + K * CHH, X2, S, Fg, Bg);
      End;
    End;
    Exit;
  End;
  For K := 0 To R - 1 Do
  Begin
    If Y1 + (K + 1) * CHH > Y2 Then
    Begin
      FillR(Hps, X1, Y1 + K * CHH, X2, Y2, CLR_WHITE);
      Break;
    End;
    PaintLine(Hps, W, Wins[W].TopL + K, X1, Y1 + K * CHH, X2, Active);
  End;
End;

{ position (0..Len) et taille du curseur d'une barre de defilement }
Procedure ThumbOf(Len, Total, Vis, Pos : LongInt; Var TPos, TSize : LongInt);
Begin
  If Total <= Vis Then
  Begin
    TPos := 0; TSize := Len;
    Exit;
  End;
  TSize := MaxI(12, (Len * Vis) Div Total);
  If TSize > Len Then TSize := Len;
  TPos := ((Len - TSize) * Pos) Div MaxI(1, Total - Vis);
  If TPos > Len - TSize Then TPos := Len - TSize;
  If TPos < 0 Then TPos := 0;
End;

Procedure PaintButton(Hps, X1, Y1, X2, Y2 : LongInt);
Begin
  FillR(Hps, X1, Y1, X2, Y2, CLR_PALEGRAY);
  Bevel(Hps, X1, Y1, X2, Y2, True);
End;

Procedure PaintScrollBars(Hps, W : LongInt);
Var X1, Y1, X2, Y2, L, TP, TS, MaxC : LongInt;
Begin
  TextArea(W, X1, Y1, X2, Y2);
  { verticale }
  FillR(Hps, X2, Y1, X2 + SBW, Y2, CLR_PALEGRAY);
  DrawLn(Hps, X2, Y1, X2, Y2 - 1, CLR_DARKGRAY);
  PaintButton(Hps, X2, Y1, X2 + SBW, Y1 + SBW); Arrow(Hps, X2, Y1, X2 + SBW, Y1 + SBW, 0);
  PaintButton(Hps, X2, Y2 - SBW, X2 + SBW, Y2); Arrow(Hps, X2, Y2 - SBW, X2 + SBW, Y2, 1);
  L := Y2 - Y1 - 2 * SBW;
  If L > 4 Then
  Begin
    ThumbOf(L, ContentLines(W), Rows(W), Wins[W].TopL, TP, TS);
    PaintButton(Hps, X2, Y1 + SBW + TP, X2 + SBW, Y1 + SBW + TP + TS);
  End;
  { horizontale }
  FillR(Hps, X1, Y2, X2, Y2 + SBW, CLR_PALEGRAY);
  DrawLn(Hps, X1, Y2, X2 - 1, Y2, CLR_DARKGRAY);
  PaintButton(Hps, X1, Y2, X1 + SBW, Y2 + SBW); Arrow(Hps, X1, Y2, X1 + SBW, Y2 + SBW, 2);
  PaintButton(Hps, X2 - SBW, Y2, X2, Y2 + SBW); Arrow(Hps, X2 - SBW, Y2, X2, Y2 + SBW, 3);
  L := X2 - X1 - 2 * SBW;
  MaxC := MAXLEN + 1;
  If L > 4 Then
  Begin
    ThumbOf(L, MaxC, Cols(W), Wins[W].LeftC, TP, TS);
    PaintButton(Hps, X1 + SBW + TP, Y2, X1 + SBW + TP + TS, Y2 + SBW);
  End;
  { coin de redimensionnement }
  FillR(Hps, X2, Y2, X2 + SBW, Y2 + SBW, CLR_PALEGRAY);
  DrawLn(Hps, X2 + 4, Y2 + SBW - 2, X2 + SBW - 2, Y2 + 4, CLR_DARKGRAY);
  DrawLn(Hps, X2 + 8, Y2 + SBW - 2, X2 + SBW - 2, Y2 + 8, CLR_DARKGRAY);
  DrawLn(Hps, X2 + 12, Y2 + SBW - 2, X2 + SBW - 2, Y2 + 12, CLR_DARKGRAY);
End;

Procedure PaintFrame(Hps, W : LongInt; Active : Boolean);
Var X, Y, Wd, Ht, Tb, Tf, B, K : LongInt; T : String;
Begin
  Geo(W, X, Y, Wd, Ht);
  { bordure en relief }
  FillR(Hps, X, Y, X + Wd, Y + BRD, CLR_PALEGRAY);
  FillR(Hps, X, Y + Ht - BRD, X + Wd, Y + Ht, CLR_PALEGRAY);
  FillR(Hps, X, Y, X + BRD, Y + Ht, CLR_PALEGRAY);
  FillR(Hps, X + Wd - BRD, Y, X + Wd, Y + Ht, CLR_PALEGRAY);
  Bevel(Hps, X, Y, X + Wd, Y + Ht, True);
  DrawLn(Hps, X + BRD - 1, Y + BRD - 1, X + Wd - BRD, Y + BRD - 1, CLR_DARKGRAY);
  { barre de titre aux couleurs du systeme }
  If Active Then Begin Tb := SYSCLR_ACTIVETITLE; Tf := SYSCLR_ACTIVETITLETEXT; End
  Else Begin Tb := SYSCLR_INACTIVETITLE; Tf := SYSCLR_INACTIVETITLETEXT; End;
  FillR(Hps, X + BRD, Y + BRD, X + Wd - BRD, Y + BRD + TTLH, Tb);
  B := TTLH - 4;
  { case de fermeture (menu systeme) a gauche }
  PaintButton(Hps, X + BRD + 2, Y + BRD + 2, X + BRD + 2 + B, Y + BRD + 2 + B);
  FillR(Hps, X + BRD + 5, Y + BRD + 1 + B Div 2, X + BRD + B - 1, Y + BRD + 3 + B Div 2, CLR_BLACK);
  { case d'agrandissement a droite }
  PaintButton(Hps, X + Wd - BRD - 2 - B, Y + BRD + 2, X + Wd - BRD - 2, Y + BRD + 2 + B);
  If Wins[W].Max Then
  Begin
    { restaurer : deux petites fenetres }
    K := X + Wd - BRD - 2 - B;
    DrawLn(Hps, K + 6, Y + BRD + 5, K + B - 4, Y + BRD + 5, CLR_BLACK);
    DrawLn(Hps, K + B - 4, Y + BRD + 5, K + B - 4, Y + BRD + B - 7, CLR_BLACK);
    FillR(Hps, K + 4, Y + BRD + 8, K + B - 6, Y + BRD + 10, CLR_BLACK);
    DrawLn(Hps, K + 4, Y + BRD + 8, K + 4, Y + BRD + B - 2, CLR_BLACK);
    DrawLn(Hps, K + B - 7, Y + BRD + 8, K + B - 7, Y + BRD + B - 2, CLR_BLACK);
    DrawLn(Hps, K + 4, Y + BRD + B - 2, K + B - 7, Y + BRD + B - 2, CLR_BLACK);
  End
  Else
  Begin
    K := X + Wd - BRD - 2 - B;
    FillR(Hps, K + 4, Y + BRD + 6, K + B - 4, Y + BRD + 8, CLR_BLACK);
    DrawLn(Hps, K + 4, Y + BRD + 6, K + 4, Y + BRD + B - 2, CLR_BLACK);
    DrawLn(Hps, K + B - 5, Y + BRD + 6, K + B - 5, Y + BRD + B - 2, CLR_BLACK);
    DrawLn(Hps, K + 4, Y + BRD + B - 2, K + B - 5, Y + BRD + B - 2, CLR_BLACK);
  End;
  { titre : numero et nom }
  Wins[W].ShownMod := Wins[W].Modified;
  T := IStr(Wins[W].Num) + ' - ' + WinTitle(W);
  TextCenter(Hps, X + BRD + B + 6, Y + BRD, X + Wd - BRD - B - 6, Y + BRD + TTLH, T, Tf, Tb);
End;

Procedure PaintWin(Hps, W : LongInt; Active : Boolean);
Begin
  PaintFrame(Hps, W, Active);
  PaintText(Hps, W, Active);
  PaintScrollBars(Hps, W);
End;

Function TargetName(T : LongInt) : String;
Begin
  If T = 0 Then TargetName := 'PE (OS2-Zero)' Else TargetName := 'LX (OS/2)';
End;

{ nom de l'encodage d'un source (sources UTF-8) }
Function EncName(E : LongInt) : String;
Begin
  Case E Of
    EN_UTF8 : EncName := 'UTF-8';
    EN_BOM : EncName := 'UTF-8 BOM';
  Else EncName := 'Page 850';
  End;
End;

Procedure PaintStatus(Hps : LongInt);
Var Y, W, X, R : LongInt; S : String;
Begin
  Y := WorkH;
  FillR(Hps, 0, Y, CW, CH, CLR_PALEGRAY);
  DrawLn(Hps, 0, Y, CW - 1, Y, CLR_WHITE);
  W := ActEdit;
  R := CW - 4;
  { champs de droite : destination, modifie, insertion, position }
  S := TargetName(Target);
  X := R - Length(S) * CHW - 8;
  Bevel(Hps, X, Y + 3, R, CH - 2, False);
  TextAt(Hps, X + 4, Y + 4, R, S, CLR_BLACK, CLR_PALEGRAY);
  R := X - 4;
  If InsMode Then S := 'Insertion' Else S := 'Refrappe';
  X := R - 9 * CHW - 8;
  Bevel(Hps, X, Y + 3, R, CH - 2, False);
  TextAt(Hps, X + 4, Y + 4, R, S, CLR_BLACK, CLR_PALEGRAY);
  R := X - 4;
  If (W >= 0) And Wins[W].Modified Then S := Acc('Modifi^e') Else S := '';
  X := R - 7 * CHW - 8;
  Bevel(Hps, X, Y + 3, R, CH - 2, False);
  TextAt(Hps, X + 4, Y + 4, R, S, CLR_DARKRED, CLR_PALEGRAY);
  R := X - 4;
  { encodage du source : UTF-8, UTF-8 BOM ou Page 850 }
  If W >= 0 Then S := EncName(Wins[W].Enc) Else S := '';
  X := R - 9 * CHW - 8;
  Bevel(Hps, X, Y + 3, R, CH - 2, False);
  TextAt(Hps, X + 4, Y + 4, R, S, CLR_BLACK, CLR_PALEGRAY);
  R := X - 4;
  If W >= 0 Then S := 'Ligne ' + IStr(Wins[W].CY + 1) + '  Col ' + IStr(Wins[W].CX + 1) Else S := '';
  X := R - 17 * CHW - 8;
  Bevel(Hps, X, Y + 3, R, CH - 2, False);
  TextAt(Hps, X + 4, Y + 4, R, S, CLR_BLACK, CLR_PALEGRAY);
  { message ou rappel des touches }
  If StatusMsg <> '' Then S := StatusMsg
  Else S := Acc('F2 Enreg.  F3 Ouvrir  F9 Compiler  Maj+F9 Syntaxe  Ctrl+F9 Ex^ecuter');
  Bevel(Hps, 4, Y + 3, X - 4, CH - 2, False);
  TextAt(Hps, 8, Y + 4, X - 6, S, CLR_BLACK, CLR_PALEGRAY);
End;

Procedure PaintAll(H : LongInt);
Var Hps, K, W, X1, Y1, X2, Y2 : LongInt; Rc : Array[0..3] Of LongInt; Only : Boolean;
Begin
  Rc[0] := 0; Rc[1] := 0; Rc[2] := 0; Rc[3] := 0;
  Hps := WinBeginPaint(H, 0, LongInt(@Rc));
  { seulement la zone de texte de la fenetre active a mettre a jour ? }
  W := TopWin;
  Only := False;
  If W >= 0 Then
  Begin
    TextArea(W, X1, Y1, X2, Y2);
    Only := (Rc[2] > Rc[0]) And (Rc[0] >= X1) And (Rc[2] <= X2) And (CH - Rc[3] >= Y1) And (CH - Rc[1] <= Y2);
  End;
  If Only Then PaintText(Hps, W, True)
  Else
  Begin
    FillR(Hps, 0, 0, CW, WorkH, CLR_DARKGRAY);
    For K := 0 To NZ - 1 Do PaintWin(Hps, ZOrd[K], K = NZ - 1);
    If NZ = 0 Then
      TextCenter(Hps, 0, 0, CW, WorkH, Acc('Fichier, Nouveau (Ctrl+N) ou Ouvrir (F3) : un source Pascal'),
                 CLR_PALEGRAY, CLR_DARKGRAY);
    PaintStatus(Hps);
  End;
  Dummy := WinEndPaint(Hps);
End;

{ ==================================================================== }
{ Invalidation                                                          }
{ ==================================================================== }

Procedure InvRect(X1, Y1, X2, Y2 : LongInt);
Var Rc : Array[0..3] Of LongInt;
Begin
  Rc[0] := X1; Rc[1] := CH - Y2; Rc[2] := X2; Rc[3] := CH - Y1;
  Dummy := WinInvalidateRect(Client, LongInt(@Rc), 0);
End;

Procedure Redraw;
Begin
  Dummy := WinInvalidateRect(Client, 0, 0);
End;

{ texte de la fenetre active seulement (frappe) ; barre d'etat a part }
Procedure RedrawText(W : LongInt);
Var X1, Y1, X2, Y2 : LongInt;
Begin
  If (W <> TopWin) Or (Wins[W].ShownMod <> Wins[W].Modified) Then
  Begin
    Redraw;
    Exit;
  End;
  TextArea(W, X1, Y1, X2, Y2);
  InvRect(X1, Y1, X2, Y2);
  InvRect(0, WorkH, CW, CH);
End;

{ ==================================================================== }
{ Fenetres : creation, activation, disposition                          }
{ ==================================================================== }

Procedure ZRemove(W : LongInt);
Var K, J : LongInt;
Begin
  J := 0;
  For K := 0 To NZ - 1 Do
    If ZOrd[K] <> W Then
    Begin
      ZOrd[J] := ZOrd[K];
      Inc(J);
    End;
  NZ := J;
End;

Procedure Activate(W : LongInt);
Begin
  If (W < 0) Or Not Wins[W].Used Then Exit;
  ZRemove(W);
  ZOrd[NZ] := W;
  Inc(NZ);
  Redraw;
End;

Function FreeWin : LongInt;
Var K : LongInt;
Begin
  FreeWin := -1;
  For K := 0 To MAXWIN - 1 Do
    If Not Wins[K].Used Then
    Begin
      FreeWin := K;
      Exit;
    End;
End;

{ position par defaut d'une nouvelle fenetre (en cascade) }
Procedure PlaceNew(W : LongInt);
Var N : LongInt;
Begin
  N := NZ Mod 8;
  Wins[W].X := 8 + N * 22;
  Wins[W].Y := 6 + N * 22;
  Wins[W].W := MaxI(220, CW - 60 - N * 22);
  Wins[W].H := MaxI(140, WorkH - 50 - N * 22);
  If Wins[W].X + Wins[W].W > CW Then Wins[W].W := MaxI(120, CW - Wins[W].X);
  If Wins[W].Y + Wins[W].H > WorkH Then Wins[W].H := MaxI(100, WorkH - Wins[W].Y);
  Wins[W].Max := False;
End;

Function NewWin(Kind : LongInt) : LongInt;
Var W : LongInt;
Begin
  NewWin := -1;
  W := FreeWin;
  If W < 0 Then
  Begin
    ShowMsg(Acc('Trop de fen^xtres ouvertes : fermez-en une.'), 'Pascal/4 Developer', MB_OK Or MB_WARNING);
    Exit;
  End;
  FillChar(Wins[W], SizeOf(TWin), 0);
  Wins[W].Used := True;
  Wins[W].Kind := Kind;
  Wins[W].FileName := '';
  Inc(WinSeq);
  Wins[W].Num := WinSeq;
  PlaceNew(W);
  NewWin := W;
End;

{ document vide sans nom }
Function NewDoc : LongInt;
Var W : LongInt;
Begin
  NewDoc := -1;
  W := NewWin(WK_EDIT);
  If W < 0 Then Exit;
  If Not DocInit(W, 512) Then
  Begin
    Wins[W].Used := False;
    ShowMsg(Acc('M^emoire insuffisante.'), 'Pascal/4 Developer', MB_OK Or MB_ERROR);
    Exit;
  End;
  If DocIns(W, 0, '') Then ;
  Wins[W].Modified := False;
  Inc(UntitledSeq);
  Wins[W].Untitled := UntitledSeq;
  Activate(W);
  NewDoc := W;
End;

Function FindDoc(N : String) : LongInt;
Var K : LongInt;
Begin
  FindDoc := -1;
  N := FullPath(N);
  For K := 0 To MAXWIN - 1 Do
    If Wins[K].Used And (Wins[K].Kind = WK_EDIT) And (Wins[K].FileName = N) Then
    Begin
      FindDoc := K;
      Exit;
    End;
End;

{ ouvrir N (deja ouvert : l'activer) ; Quiet : sans message d'erreur }
Function OpenDoc(N : String; Quiet : Boolean) : LongInt;
Var W, C, Sz : LongInt;
Begin
  OpenDoc := -1;
  N := Trim(N);
  If N = '' Then Exit;
  If Not HasExt(N) And Not FileExists(N) Then N := N + '.P4';
  N := FullPath(N);
  W := FindDoc(N);
  If W >= 0 Then
  Begin
    Activate(W);
    OpenDoc := W;
    Exit;
  End;
  If Not FileExists(N) Then
  Begin
    If Not Quiet Then ShowMsg(Acc('Fichier introuvable : ') + N, 'Pascal/4 Developer', MB_OK Or MB_ERROR);
    Exit;
  End;
  W := NewWin(WK_EDIT);
  If W < 0 Then Exit;
  { capacite : environ une ligne par 20 octets du fichier }
  Sz := FileSizeOf(N);
  C := MaxI(512, Sz Div 20 + 256);
  If Not DocInit(W, C) Then
  Begin
    Wins[W].Used := False;
    ShowMsg(Acc('M^emoire insuffisante pour ') + N, 'Pascal/4 Developer', MB_OK Or MB_ERROR);
    Exit;
  End;
  If Not LoadFile(W, N) Then
  Begin
    DocFree(W);
    Wins[W].Used := False;
    ShowMsg(Acc('Lecture impossible : ') + N, 'Pascal/4 Developer', MB_OK Or MB_ERROR);
    Exit;
  End;
  Wins[W].FileName := N;
  Activate(W);
  StatusMsg := NameOf(N) + ' : ' + NStr(Wins[W].NLines) + ' lignes';
  OpenDoc := W;
End;

Procedure CloseWinNow(W : LongInt);
Begin
  If W = MsgWin Then MsgWin := -1;
  If Wins[W].Kind = WK_EDIT Then DocFree(W);
  Wins[W].Used := False;
  ZRemove(W);
  Redraw;
End;

Function SaveDoc(W : LongInt) : Boolean; Forward;
Procedure OpenInput(Mode : LongInt; Title, Prompt, Def : String); Forward;

{ fermer W en demandant d'enregistrer ; Faux : annule }
Function CloseWin(W : LongInt) : Boolean;
Var R : LongInt;
Begin
  CloseWin := False;
  If (W < 0) Or Not Wins[W].Used Then Exit;
  If (Wins[W].Kind = WK_EDIT) And Wins[W].Modified Then
  Begin
    Activate(W);
    R := AskYesNo(WinTitle(W) + Acc(' a ^et^e modifi^e. Enregistrer les modifications ?'),
                  'Pascal/4 Developer', MB_YESNOCANCEL Or MB_QUERY);
    If R = MBID_CANCEL Then Exit;
    If R = MBID_YES Then
      If Not SaveDoc(W) Then Exit;
  End;
  CloseWinNow(W);
  CloseWin := True;
End;

Function CloseAll : Boolean;
Var K : LongInt;
Begin
  CloseAll := False;
  For K := 0 To MAXWIN - 1 Do
    If Wins[K].Used Then
      If Not CloseWin(K) Then Exit;
  CloseAll := True;
End;

Procedure Tile;
Var K, N, C, R, I, Wd, Ht, W, AreaH : LongInt;
Begin
  If NZ = 0 Then Exit;
  { Messages en bas sur toute la largeur, les sources en grille au-dessus }
  AreaH := WorkH;
  If (MsgWin >= 0) And Wins[MsgWin].Used Then
  Begin
    Wins[MsgWin].Max := False;
    Wins[MsgWin].H := MaxI(80, WorkH Div 3);
    Wins[MsgWin].X := 0; Wins[MsgWin].W := CW;
    Wins[MsgWin].Y := WorkH - Wins[MsgWin].H;
    AreaH := Wins[MsgWin].Y;
  End;
  N := 0;
  For K := 0 To NZ - 1 Do
    If Wins[ZOrd[K]].Kind = WK_EDIT Then Inc(N);
  If N = 0 Then
  Begin
    Redraw;
    Exit;
  End;
  C := 1;
  While C * C < N Do Inc(C);
  R := (N + C - 1) Div C;
  Wd := CW Div C; Ht := AreaH Div R;
  I := 0;
  For K := 0 To NZ - 1 Do
  Begin
    W := ZOrd[K];
    If Wins[W].Kind = WK_EDIT Then
    Begin
      Wins[W].Max := False;
      Wins[W].X := (I Mod C) * Wd; Wins[W].Y := (I Div C) * Ht;
      Wins[W].W := Wd; Wins[W].H := Ht;
      { derniere rangee incomplete : les fenetres s'elargissent }
      If (I Div C = R - 1) And (N Mod C <> 0) Then
      Begin
        Wins[W].W := CW Div (N Mod C);
        Wins[W].X := (I Mod C) * Wins[W].W;
      End;
      Inc(I);
    End;
  End;
  Redraw;
End;

Procedure Cascade;
Var K, W : LongInt;
Begin
  For K := 0 To NZ - 1 Do
  Begin
    W := ZOrd[K];
    Wins[W].Max := False;
    Wins[W].X := K * 22; Wins[W].Y := K * 22;
    Wins[W].W := MaxI(200, CW - (NZ - 1) * 22);
    Wins[W].H := MaxI(120, WorkH - (NZ - 1) * 22);
  End;
  Redraw;
End;

Procedure NextWin;
Var T : LongInt;
Begin
  If NZ < 2 Then Exit;
  { la fenetre active passe dessous }
  T := ZOrd[NZ - 1];
  MemMove(LongInt(@ZOrd[0]), LongInt(@ZOrd[1]), (NZ - 1) * 4);
  ZOrd[0] := T;
  Redraw;
End;

Procedure ToggleMax(W : LongInt);
Begin
  Wins[W].Max := Not Wins[W].Max;
  Redraw;
End;

{ ==================================================================== }
{ Curseur et defilement                                                 }
{ ==================================================================== }

{ rendre le curseur visible }
Procedure ShowCursor(W : LongInt);
Var R, C : LongInt;
Begin
  R := Rows(W); C := Cols(W);
  If Wins[W].CY < Wins[W].TopL Then Wins[W].TopL := Wins[W].CY;
  If Wins[W].CY >= Wins[W].TopL + R Then Wins[W].TopL := Wins[W].CY - R + 1;
  If Wins[W].CX < Wins[W].LeftC Then Wins[W].LeftC := Wins[W].CX;
  If Wins[W].CX >= Wins[W].LeftC + C Then Wins[W].LeftC := Wins[W].CX - C + 1;
  If Wins[W].TopL < 0 Then Wins[W].TopL := 0;
  If Wins[W].LeftC < 0 Then Wins[W].LeftC := 0;
End;

Procedure ClampCursor(W : LongInt);
Begin
  If Wins[W].CY >= Wins[W].NLines Then Wins[W].CY := Wins[W].NLines - 1;
  If Wins[W].CY < 0 Then Wins[W].CY := 0;
  If Wins[W].CX < 0 Then Wins[W].CX := 0;
  If Wins[W].CX > MAXLEN Then Wins[W].CX := MAXLEN;
End;

{ deplacement : Ext etend la selection (Maj) }
Procedure CurTo(W, X, Y : LongInt; Ext : Boolean);
Begin
  If Ext Then
  Begin
    If Not Wins[W].SelOn Then
    Begin
      Wins[W].SelOn := True;
      Wins[W].SAX := Wins[W].CX; Wins[W].SAY := Wins[W].CY;
    End;
  End
  Else Wins[W].SelOn := False;
  Wins[W].CX := X; Wins[W].CY := Y;
  ClampCursor(W);
  ShowCursor(W);
End;

Procedure ScrollBy(W, DL, DC : LongInt);
Var MaxT : LongInt;
Begin
  MaxT := MaxI(0, ContentLines(W) - 1);
  Wins[W].TopL := Wins[W].TopL + DL;
  If Wins[W].TopL > MaxT Then Wins[W].TopL := MaxT;
  If Wins[W].TopL < 0 Then Wins[W].TopL := 0;
  Wins[W].LeftC := Wins[W].LeftC + DC;
  If Wins[W].LeftC > MAXLEN Then Wins[W].LeftC := MAXLEN;
  If Wins[W].LeftC < 0 Then Wins[W].LeftC := 0;
End;

{ ==================================================================== }
{ Edition                                                               }
{ ==================================================================== }

{ ligne completee d'espaces jusqu'a la colonne X }
Function PadTo(S : String; X : LongInt) : String;
Begin
  While Length(S) < X Do S := S + ' ';
  PadTo := S;
End;

{ supprimer la selection ; Vrai si quelque chose a ete supprime }
Function DeleteSel(W : LongInt) : Boolean;
Var L1, C1, L2, C2, K : LongInt; S, T : String;
Begin
  DeleteSel := False;
  If Not HasSel(W) Then
  Begin
    Wins[W].SelOn := False;
    Exit;
  End;
  SelRange(W, L1, C1, L2, C2);
  S := PadTo(GetLine(W, L1), C1);
  T := GetLine(W, L2);
  S := Copy(S, 1, C1) + Copy(T, C2 + 1, 255);
  For K := L2 DownTo L1 + 1 Do DocDel(W, K);
  SetLine(W, L1, S);
  Wins[W].CX := C1; Wins[W].CY := L1;
  Wins[W].SelOn := False;
  ShowCursor(W);
  DeleteSel := True;
End;

Procedure TypeChar(W : LongInt; C : Char);
Var S : String;
Begin
  If DeleteSel(W) Then ;
  If Wins[W].CX >= MAXLEN Then Exit;
  S := PadTo(GetLine(W, Wins[W].CY), Wins[W].CX);
  If InsMode Or (Wins[W].CX >= Length(S)) Then
  Begin
    If Length(TrimR(S)) >= MAXLEN Then Exit;
    Insert(C, S, Wins[W].CX + 1);
  End
  Else S[Wins[W].CX + 1] := C;
  SetLine(W, Wins[W].CY, S);
  Inc(Wins[W].CX);
  ShowCursor(W);
End;

{ Entree : couper la ligne, retrait de la ligne courante }
Procedure NewLine(W : LongInt);
Var S, Ind : String; K : LongInt;
Begin
  If DeleteSel(W) Then ;
  S := GetLine(W, Wins[W].CY);
  K := 0;
  While (K < Length(S)) And (S[K + 1] = ' ') Do Inc(K);
  If K > Wins[W].CX Then K := Wins[W].CX;
  Ind := Spaces(K);
  If Not DocIns(W, Wins[W].CY + 1, Ind + Trim(Copy(S, Wins[W].CX + 1, 255))) Then Exit;
  SetLine(W, Wins[W].CY, TrimR(Copy(S, 1, Wins[W].CX)));
  Inc(Wins[W].CY);
  Wins[W].CX := K;
  ShowCursor(W);
End;

Procedure BackSpace(W : LongInt);
Var S, P : String;
Begin
  If DeleteSel(W) Then Exit;
  If Wins[W].CX > 0 Then
  Begin
    S := GetLine(W, Wins[W].CY);
    If Wins[W].CX <= Length(S) Then Delete(S, Wins[W].CX, 1);
    SetLine(W, Wins[W].CY, S);
    Dec(Wins[W].CX);
  End
  Else If Wins[W].CY > 0 Then
  Begin
    P := GetLine(W, Wins[W].CY - 1);
    S := GetLine(W, Wins[W].CY);
    If Length(P) + Length(S) > MAXLEN Then Exit;
    SetLine(W, Wins[W].CY - 1, P + S);
    DocDel(W, Wins[W].CY);
    Dec(Wins[W].CY);
    Wins[W].CX := Length(P);
  End;
  ShowCursor(W);
End;

Procedure DeleteChar(W : LongInt);
Var S, N : String;
Begin
  If DeleteSel(W) Then Exit;
  S := GetLine(W, Wins[W].CY);
  If Wins[W].CX < Length(S) Then
  Begin
    Delete(S, Wins[W].CX + 1, 1);
    SetLine(W, Wins[W].CY, S);
  End
  Else If Wins[W].CY < Wins[W].NLines - 1 Then
  Begin
    N := GetLine(W, Wins[W].CY + 1);
    S := PadTo(S, Wins[W].CX);
    If Length(S) + Length(N) > MAXLEN Then Exit;
    SetLine(W, Wins[W].CY, S + N);
    DocDel(W, Wins[W].CY + 1);
  End;
End;

Procedure DeleteLine(W : LongInt);
Begin
  Wins[W].SelOn := False;
  If Wins[W].NLines <= 1 Then SetLine(W, 0, '')
  Else DocDel(W, Wins[W].CY);
  ClampCursor(W);
  Wins[W].CX := 0;
  ShowCursor(W);
End;

Procedure TabKey(W : LongInt);
Var N : LongInt;
Begin
  N := TABSZ - (Wins[W].CX Mod TABSZ);
  While N > 0 Do
  Begin
    TypeChar(W, ' ');
    Dec(N);
  End;
End;

{ mot sous le curseur ; Path : caracteres d'un nom de fichier admis }
Function OkCh(C : Char; Path : Boolean) : Boolean;
Begin
  OkCh := IsIdCh(C) Or (Path And ((C = '.') Or (C = '\') Or (C = ':') Or (C = '-')));
End;

Function WordAt(W : LongInt; Path : Boolean) : String;
Var S : String; A, B : LongInt;
Begin
  S := GetLine(W, Wins[W].CY);
  A := Wins[W].CX + 1;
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

{ selectionner le mot sous le curseur (double clic) }
Procedure SelectWord(W : LongInt);
Var S : String; A, B : LongInt;
Begin
  S := GetLine(W, Wins[W].CY);
  A := Wins[W].CX + 1;
  If (A > Length(S)) Or Not IsIdCh(S[A]) Then Exit;
  B := A;
  While (A > 1) And IsIdCh(S[A - 1]) Do Dec(A);
  While (B < Length(S)) And IsIdCh(S[B + 1]) Do Inc(B);
  Wins[W].SelOn := True;
  Wins[W].SAX := A - 1; Wins[W].SAY := Wins[W].CY;
  Wins[W].CX := B;
End;

Procedure SelectAll(W : LongInt);
Begin
  Wins[W].SelOn := True;
  Wins[W].SAX := 0; Wins[W].SAY := 0;
  Wins[W].CY := Wins[W].NLines - 1;
  Wins[W].CX := LineLen(W, Wins[W].CY);
  ShowCursor(W);
End;

{ mot suivant / precedent }
Procedure WordRight(W : LongInt; Ext : Boolean);
Var S : String; X, Y : LongInt;
Begin
  X := Wins[W].CX; Y := Wins[W].CY;
  S := GetLine(W, Y);
  If X >= Length(S) Then
  Begin
    If Y < Wins[W].NLines - 1 Then
    Begin
      Inc(Y);
      S := GetLine(W, Y);
      X := 0;
      While (X < Length(S)) And (S[X + 1] = ' ') Do Inc(X);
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
  X := Wins[W].CX; Y := Wins[W].CY;
  S := GetLine(W, Y);
  If X > Length(S) Then X := Length(S);
  If X = 0 Then
  Begin
    If Y > 0 Then
    Begin
      Dec(Y);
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

{ ==================================================================== }
{ Presse-papiers (CF_TEXT, lignes separees par CR LF)                   }
{ ==================================================================== }

Var ClipN : LongInt;

Procedure ClipPut(C : LongInt);
Begin
  If ClipN < SizeOf(ClipBuf) - 1 Then
  Begin
    ClipBuf[ClipN] := C;
    Inc(ClipN);
  End;
End;

Function SelText(W : LongInt) : Boolean;
Var L1, C1, L2, C2, K, J : LongInt; S : String;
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
    For J := 1 To Length(S) Do ClipPut(Ord(S[J]));
    If K < L2 Then
    Begin
      ClipPut(13); ClipPut(10);
    End;
  End;
  ClipBuf[ClipN] := 0;
  SelText := True;
End;

Procedure CopySel(W : LongInt);
Begin
  If Not SelText(W) Then Exit;
  If WinOpenClipbrd(Hab) <> 0 Then
  Begin
    Dummy := WinEmptyClipbrd(Hab);
    Dummy := WinSetClipbrdData(Hab, LongInt(@ClipBuf), 1, $400);
    Dummy := WinCloseClipbrd(Hab);
  End;
End;

Procedure CutSel(W : LongInt);
Begin
  CopySel(W);
  If DeleteSel(W) Then ;
End;

{ inserer le texte T (CR LF, LF) au curseur }
Procedure InsertText(W, A : LongInt);
Var S, Tail, Cur : String; C : LongInt;
Begin
  If DeleteSel(W) Then ;
  S := PadTo(GetLine(W, Wins[W].CY), Wins[W].CX);
  Tail := Copy(S, Wins[W].CX + 1, 255);
  Cur := Copy(S, 1, Wins[W].CX);
  C := RdB(A);
  While C <> 0 Do
  Begin
    If C = 10 Then
    Begin
      SetLine(W, Wins[W].CY, Cur);
      If Not DocIns(W, Wins[W].CY + 1, '') Then Exit;
      Inc(Wins[W].CY);
      Cur := '';
    End
    Else If C = 9 Then
    Begin
      Repeat
        Cur := Cur + ' ';
      Until Length(Cur) Mod 8 = 0;
    End
    Else If (C <> 13) And (Length(Cur) < MAXLEN) Then Cur := Cur + Chr(C);
    Inc(A);
    C := RdB(A);
  End;
  Wins[W].CX := Length(Cur);
  SetLine(W, Wins[W].CY, Cur + Tail);
  ShowCursor(W);
End;

Procedure Paste(W : LongInt);
Var A : LongInt;
Begin
  If WinOpenClipbrd(Hab) = 0 Then Exit;
  A := WinQueryClipbrdData(Hab, 1);
  If A <> 0 Then InsertText(W, A);
  Dummy := WinCloseClipbrd(Hab);
End;

{ ==================================================================== }
{ Recherche                                                             }
{ ==================================================================== }

{ occurrence suivante de FindText (sans distinction des majuscules) }
Procedure FindAgain(W : LongInt);
Var K, Y, X, P : LongInt; S, F : String;
Begin
  If (W < 0) Or (FindText = '') Then Exit;
  F := UpStr(FindText);
  Y := Wins[W].CY;
  X := Wins[W].CX;
  For K := 0 To Wins[W].NLines Do
  Begin
    S := UpStr(GetLine(W, Y));
    If K = 0 Then S := Spaces(MinI(X, Length(S))) + Copy(S, X + 1, 255);
    P := Pos(F, S);
    If P > 0 Then
    Begin
      Wins[W].SelOn := True;
      Wins[W].SAY := Y; Wins[W].SAX := P - 1;
      Wins[W].CY := Y; Wins[W].CX := P - 1 + Length(F);
      ShowCursor(W);
      StatusMsg := '';
      Redraw;
      Exit;
    End;
    Inc(Y);
    X := 0;
    If Y >= Wins[W].NLines Then Y := 0;
  End;
  StatusMsg := Acc('Cha^ine introuvable : ') + FindText;
  Redraw;
End;

Procedure GotoLine(W, N : LongInt);
Begin
  If W < 0 Then Exit;
  If N < 1 Then N := 1;
  If N > Wins[W].NLines Then N := Wins[W].NLines;
  Wins[W].SelOn := False;
  Wins[W].CY := N - 1;
  Wins[W].CX := 0;
  { la ligne au premier tiers de la fenetre }
  Wins[W].TopL := MaxI(0, N - 1 - Rows(W) Div 3);
  ShowCursor(W);
  Redraw;
End;

{ ==================================================================== }
{ Fenetre Messages                                                      }
{ ==================================================================== }

Procedure MsgClear;
Begin
  MsgCount := 0;
  MsgSel := -1;
End;

{ Ln : ligne du source (>= 1), -1 : sans ligne, -2 : erreur sans ligne }
Procedure MsgAdd(S : String; L : LongInt);
Begin
  If MsgCount >= MAXMSG Then Exit;
  MsgText[MsgCount] := S;
  MsgLine[MsgCount] := L;
  MsgKind[MsgCount] := MsgK;
  Inc(MsgCount);
End;

Procedure ShowMessages;
Var W : LongInt;
Begin
  If MsgWin < 0 Then
  Begin
    W := NewWin(WK_MSG);
    If W < 0 Then Exit;
    MsgWin := W;
    Wins[W].X := 0; Wins[W].W := CW;
    Wins[W].H := MaxI(100, WorkH Div 3);
    Wins[W].Y := MaxI(0, WorkH - Wins[W].H);
  End;
  Wins[MsgWin].TopL := 0;
  Activate(MsgWin);
End;

{ aller a la ligne du message I : source Pascal/4, programme Pascal
  traduit (erreur d'OS2PC) ou source ABAP/4 (importation) }
Procedure MsgGo(I : LongInt);
Var W : LongInt; N : String;
Begin
  If (I < 0) Or (I >= MsgCount) Or (MsgLine[I] < 1) Then Exit;
  Case MsgKind[I] Of
    1 : N := LastGen;
    2 : N := LastAbap;
  Else
    N := LastSrc;
  End;
  W := FindDoc(N);
  If W < 0 Then W := OpenDoc(N, False);
  If W < 0 Then Exit;
  Activate(W);
  GotoLine(W, MsgLine[I]);
  StatusMsg := MsgText[I];
End;

{ ==================================================================== }
{ Compilation et execution                                              }
{ ==================================================================== }

{ fenetre d'edition la plus haute (meme si Messages est devant) }
Function SrcWin : LongInt;
Var K : LongInt;
Begin
  SrcWin := -1;
  For K := NZ - 1 DownTo 0 Do
    If Wins[ZOrd[K]].Kind = WK_EDIT Then
    Begin
      SrcWin := ZOrd[K];
      Exit;
    End;
End;

Function SaveDoc(W : LongInt) : Boolean;
Begin
  SaveDoc := False;
  If Wins[W].FileName = '' Then
  Begin
    OpenInput(DM_SAVEAS, 'Enregistrer sous', 'Nom du fichier :', WorkDir + 'NONAME' + IStr(Wins[W].Untitled) + '.P4');
    Exit;
  End;
  If SaveFile(W, Wins[W].FileName) Then
  Begin
    SaveDoc := True;
    StatusMsg := Acc('Enregistr^e : ') + Wins[W].FileName;
  End;
  Redraw;
End;

{ valeur entiere qui suit Key dans S (ex. 'code=') }
Function NumAfter(S, Key : String) : LongInt;
Var P, V, E : LongInt; T : String;
Begin
  NumAfter := -1;
  P := Pos(Key, S);
  If P = 0 Then Exit;
  T := '';
  P := P + Length(Key);
  While (P <= Length(S)) And (S[P] = ' ') Do Inc(P);
  While (P <= Length(S)) And (S[P] >= '0') And (S[P] <= '9') Do
  Begin
    T := T + S[P];
    Inc(P);
  End;
  If T = '' Then Exit;
  Val(T, V, E);
  If E = 0 Then NumAfter := V;
End;

{ le repertoire D (avec \ final) accepte-t-il un nouveau fichier ? }
Function DirWritable(D : String) : Boolean;
Var F : Text; R : LongInt;
Begin
  Assign(F, D + 'P4DEV.$$$');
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

{ Mode de la derniere compilation : 0 compiler, 1 verifier la syntaxe
  (PASCAL4 /S), 2 traduire en Pascal (PASCAL4 /P) }
Var
  CompMode, LastMode : LongInt;
  OptKeep, OptUnk, OptVerb : Boolean;   { /K, /U, /V }
  OptDefs, OptComp : String;            { /D:... (symboles separes par des blancs), /C:chemin d'OS2PC }
  LastGenKept : Boolean;
  CompNote : String;                    { remarque de la compilation (copie du source...) }

{ message de PASCAL4 ou d'OS2PC -> texte de la fenetre Messages et ligne }
Procedure AddCompilerLine(S : String);
Var L, P, Q, K, E : LongInt; Err : Boolean; T : String;
Begin
  { PASCAL4 : SOURCE.P4(ligne) Erreur : texte | Avertissement : texte }
  P := Pos(') Erreur : ', S);
  Q := Pos(') Avertissement : ', S);
  If (P > 0) Or (Q > 0) Then
  Begin
    Err := (P > 0) And ((Q = 0) Or (P < Q));
    If Not Err Then P := Q;
    K := P - 1;
    While (K > 0) And (S[K] <> '(') Do Dec(K);
    L := -1;
    If K > 0 Then
    Begin
      Val(Copy(S, K + 1, P - K - 1), L, E);
      If E <> 0 Then L := -1;
    End;
    T := Trim(Copy(S, P + 2, 255));
    If Err Then Inc(LastErrs) Else Inc(LastWarns);
    If L >= 1 Then T := NameOf(LastSrc) + '(' + IStr(L) + ') ' + T
    Else If Err Then L := -2;
    MsgK := 0;
    MsgAdd(T, L);
    Exit;
  End;
  { OS2PC (programme Pascal traduit) : OS2PC: FATAL: ligne N: texte }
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
    End;
    If Err Then
    Begin
      Inc(LastErrs);
      T := 'Erreur (OS2PC) : ' + T;
      If L < 1 Then L := -2;
    End
    Else
    Begin
      Inc(LastWarns);
      T := 'Avertissement (OS2PC) : ' + T;
    End;
    If L >= 1 Then T := NameOf(LastGen) + '(' + IStr(L) + ') ' + T;
    MsgK := 1;
    MsgAdd(T, L);
    MsgK := 0;
  End
  Else If Pos('PE genere', S) > 0 Then
  Begin
    LastCode := NumAfter(S, 'code=');
    LastData := NumAfter(S, 'data=');
    LastImports := NumAfter(S, 'imports=');
  End
  Else If Pos('Le programme traduit est gard', S) = 1 Then
  Begin
    LastGenKept := True;
    MsgAdd(Trim(S) + Acc(' (double clic sur une erreur d''OS2PC : sa ligne)'), -1);
  End
  Else If Pos('PASCAL4 :', S) = 1 Then
  Begin
    If (LastErrs = 0) And (Pos('trop d''erreurs', S) = 0) Then Inc(LastErrs);
    MsgAdd(Trim(S), -2);
  End
  Else If (Pos('OS2PC', S) = 1) And (Pos('OS2PC v', S) <> 1) Then
  Begin
    Inc(LastErrs);
    MsgAdd(Trim(S), -2);
  End
  Else If Pos('Runtime error', S) > 0 Then
  Begin
    Inc(LastErrs);
    MsgAdd(Acc('Erreur interne du compilateur : ') + Trim(S), -2);
  End
  Else If (Pos('Syntaxe correcte', S) = 1) Or (OptVerb And (Trim(S) <> '') And
          (Pos('Compilation r', S) <> 1) And (Pos('Traduction termin', S) <> 1) And
          (Pos(' erreur(s), ', S) = 0)) Then
    MsgAdd(Trim(S), -1);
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

Procedure SetWait(On : Boolean);
Begin
  If On Then Dummy := WinSetPointer(HWND_DESKTOP, WinQuerySysPointer(HWND_DESKTOP, SPTR_WAIT, 0))
  Else Dummy := WinSetPointer(HWND_DESKTOP, WinQuerySysPointer(HWND_DESKTOP, SPTR_ARROW, 0));
End;

Var PendCmd : LongInt;                 { commande a reprendre apres Enregistrer sous }

{ compilation en cours (PASCAL4.EXE lance en asynchrone : l'EDI et le
  bureau restent vivants ; un minuteur attend la fin du compilateur) }
Var
  CompBusy, PendRun, CompCancel : Boolean;
  CompPid, CompT0 : LongInt;
  CompEF : Text;
  CompErrN : String;

Procedure CompileDone(R, Code : LongInt); Forward;
Procedure CompBoxOpen; Forward;
Procedure CompBoxClose; Forward;

{ le fichier N peut-il etre (re)cree ? absent, ou efface avec succes
  (un fichier du CD-ROM ne peut pas etre remplace) }
Function CanReplace(N : String) : Boolean;
Var F : File;
Begin
  CanReplace := True;
  If Not FileExists(N) Then Exit;
  Assign(F, N);
  {$I-} Erase(F); {$I+}
  CanReplace := IOResult = 0;
End;

Function ModeName(M : LongInt) : String;
Begin
  Case M Of
    1 : ModeName := Acc('V^erification de la syntaxe');
    2 : ModeName := 'Traduction en Pascal';
  Else
    ModeName := 'Compilation';
  End;
End;

{ options de PASCAL4 tirees de la boite Options du compilateur }
Function CompOptions(Mode : LongInt) : String;
Var A, D : String; K : LongInt;
Begin
  A := '';
  Case Mode Of
    1 : A := '/S';
    2 : A := '/P';
  Else
    Begin
      If Target = 1 Then A := '/LX';
      If OptKeep Then A := A + ' /K';
      If PrgMem <> 0 Then A := A + ' /PRG';
    End;
  End;
  If OptUnk Then A := A + ' /U';
  If OptVerb Then A := A + ' /V';
  { symboles : un /D: par mot }
  D := Trim(OptDefs);
  While D <> '' Do
  Begin
    K := 1;
    While (K <= Length(D)) And (D[K] <> ' ') And (D[K] <> ',') And (D[K] <> ';') Do Inc(K);
    If K > 1 Then A := A + ' /D:' + Copy(D, 1, K - 1);
    D := Trim(Copy(D, K + 1, 255));
  End;
  If Trim(OptComp) <> '' Then A := A + ' /C:' + Trim(OptComp);
  CompOptions := Trim(A);
End;

Function CompileMode(Mode : LongInt) : Boolean;
Var W, R, K : LongInt; Src, Exe, ErrN, Args : String; Res : Array[0..1] Of LongInt;
  PL : PLong;
Begin
  CompileMode := False;
  If CompBusy Then
  Begin
    StatusMsg := Acc('Compilation d^ej^a en cours (Annuler dans la bo^ite Compilation pour l''arr^xter)...');
    InvRect(0, WorkH, CW, CH);
    If CompFr <> 0 Then Dummy := WinSetActiveWindow(HWND_DESKTOP, CompFr);
    Exit;
  End;
  W := SrcWin;
  If W < 0 Then
  Begin
    ShowMsg(Acc('Aucun source ^a compiler : ouvrez un fichier Pascal/4.'), 'Compiler', MB_OK Or MB_INFORMATION);
    Exit;
  End;
  If Wins[W].FileName = '' Then
  Begin
    Case Mode Of
      1 : PendCmd := CM_SYNTAX;
      2 : PendCmd := CM_TRANSLATE;
    Else
      PendCmd := CM_COMPILE;
    End;
    Activate(W);
    If SaveDoc(W) Then ;
    Exit;
  End;
  { repertoire du source en lecture seule (CD-ROM) : PASCAL4 y ecrirait le
    programme traduit ; le source est enregistre dans le repertoire de travail }
  If Not DirWritable(DirOf(Wins[W].FileName)) And (DirOf(Wins[W].FileName) <> WorkDir) Then
  Begin
    Wins[W].FileName := WorkDir + NameOf(Wins[W].FileName);
    Wins[W].Modified := True;
    CompNote := Acc('R^epertoire en lecture seule : le source est enregistr^e sous ') + Wins[W].FileName;
  End;
  If Wins[W].Modified Then
    If Not SaveFile(W, Wins[W].FileName) Then Exit;
  If Not FileExists(CompilerPath) Then
  Begin
    ShowMsg(Acc('Le compilateur PASCAL4.EXE est introuvable (') + CompilerPath + ').', 'Compiler', MB_OK Or MB_ERROR);
    Exit;
  End;
  Src := Wins[W].FileName;
  Exe := ChangeExt(Src, '.EXE');
  ErrN := DirOf(Src) + 'P4DEV.ERR';
  { ancien .EXE qui ne peut pas etre remplace (en cours d'execution) :
    sorties dans le repertoire de travail }
  If (Mode = 0) And Not CanReplace(Exe) Then
  Begin
    If CanReplace(WorkDir + NameOf(Exe)) And (WorkDir <> DirOf(Exe)) Then Exe := WorkDir + NameOf(Exe)
    Else Exe := 'D:\' + NameOf(Exe);
  End;
  Assign(CompEF, ErrN);
  {$I-} Rewrite(CompEF); {$I+}
  R := IOResult;
  If R <> 0 Then
  Begin
    ErrN := WorkDir + 'P4DEV.ERR';
    Assign(CompEF, ErrN);
    {$I-} Rewrite(CompEF); {$I+}
    R := IOResult;
    If R <> 0 Then
    Begin
      ShowMsg(Acc('Impossible de cr^eer ') + ErrN + '.', 'Compiler', MB_OK Or MB_ERROR);
      Exit;
    End;
  End;
  CompMode := Mode; LastMode := Mode;
  LastSrc := Src; LastExe := Exe; LastTarget := Target;
  LastGen := ChangeExt(Src, '.PAS'); LastGenKept := False;
  LastLines := Wins[W].NLines; LastCode := 0; LastData := 0; LastImports := 0; LastSize := 0;
  LastErrs := 0; LastWarns := 0; LastOk := False; LastDone := True;
  StatusMsg := ModeName(Mode) + ' de ' + NameOf(Src) + '...';
  Redraw;
  Dummy := WinUpdateWindow(Client);
  SetWait(True);
  Args := CompOptions(Mode) + ' ' + Src;
  If Mode = 0 Then Args := Args + ' ' + Exe;
  SetArgs(CompilerPath, Args);
  { sortie standard du compilateur -> fichier (heritee par PASCAL4 et
    par OS2PC qu'il lance) }
  PL := @CompEF;
  Dummy := SetStdHandle(-11, PL^);
  Res[0] := 0; Res[1] := 0;
  CompT0 := KTicks;
  CompErrN := ErrN;
  { progression : OS2PC -PRG (PASCAL4 /PRG) ecrit l'etape et la ligne dans
    la memoire partagee \SHAREMEM\OS2PC.PRG ; avant OS2PC, l'etape 0 est
    la traduction par PASCAL4 }
  If PrgMem <> 0 Then
  Begin
    For K := 0 To 15 Do WrL(PrgMem + K * 4, 0);
    WrL(PrgMem, $31475250);
  End;
  CompLastLine := -1; CompLastPh := -1;
  CompBoxOpen;
  { EXEC_ASYNCRESULT : le resultat est lu par DosWaitChild (minuteur) }
  R := DosExecPgm(LongInt(@FailBuf), 64, 2, LongInt(@ArgBuf), 0, LongInt(@Res), Z(CompilerPath));
  Dummy := SetStdHandle(-11, 0);
  If R <> 0 Then
  Begin
    CompileDone(R, 0);
    Exit;
  End;
  CompPid := Res[0];
  CompBusy := True;
  CompileMode := True;
  Dummy := WinStartTimer(Hab, Client, 7, 100);
End;

Function Compile : Boolean;
Begin
  Compile := CompileMode(0);
End;

{ fin du compilateur (minuteur 7) : rend vrai quand il est termine }
Function CompilePoll : Boolean;
Var Res : Array[0..1] Of LongInt; Pid, R : LongInt;
Begin
  CompilePoll := False;
  If Not CompBusy Then Exit;
  Res[0] := 0; Res[1] := 0; Pid := 0;
  { DCWA_PROCESS, DCWW_NOWAIT }
  R := DosWaitChild(0, 1, LongInt(@Res), LongInt(@Pid), CompPid);
  If R = 129 Then
  Begin
    { ERROR_CHILD_NOT_COMPLETE : boite de compilation mise a jour }
    If (PrgMem <> 0) And (CompCl <> 0) Then
      If (RdL(PrgMem + 8) <> CompLastLine) Or (RdL(PrgMem + 4) <> CompLastPh) Then
      Begin
        CompLastLine := RdL(PrgMem + 8); CompLastPh := RdL(PrgMem + 4);
        Dummy := WinInvalidateRect(CompCl, 0, 0);
      End;
    Exit;
  End;
  CompBusy := False;
  Dummy := WinStopTimer(Hab, Client, 7);
  If R <> 0 Then Res[1] := 0;
  CompileDone(0, Res[1]);
  CompilePoll := True;
End;

Procedure CompileDone(R, Code : LongInt);
Var K, W : LongInt; S, ErrN, Exe, Src : String; EF : Text;
Begin
  LastTime := KTicks - CompT0;
  CompBoxClose;
  Close(CompEF);
  SetWait(False);
  ErrN := CompErrN; Exe := LastExe; Src := LastSrc;
  MsgClear;
  If CompNote <> '' Then MsgAdd(CompNote, -1);
  CompNote := '';
  Case CompMode Of
    1 : MsgAdd(Acc('V^erification de la syntaxe de ') + Src, -1);
    2 : MsgAdd('Traduction de ' + Src + ' -> ' + LastGen, -1);
  Else
    MsgAdd('Compilation de ' + Src + ' -> ' + Exe + ' (' + TargetName(LastTarget) + ')', -1);
  End;
  If CompCancel Then
  Begin
    MsgAdd(Acc('Compilation interrompue : le compilateur a ^et^e arr^xt^e (bouton Annuler).'), -2);
    Inc(LastErrs);
    CompCancel := False;
  End;
  If R <> 0 Then
  Begin
    MsgAdd(Acc('Impossible de lancer le compilateur (erreur ') + IStr(R) + ').', -2);
    Inc(LastErrs);
  End
  Else
  Begin
    Assign(EF, ErrN);
    {$I-} Reset(EF); {$I+}
    If IOResult = 0 Then
    Begin
      While Not EOF(EF) Do
      Begin
        ReadLn(EF, S);
        AddCompilerLine(S);
      End;
      Close(EF);
    End;
    If (Code <> 0) And (LastErrs = 0) Then
    Begin
      MsgAdd(Acc('Le compilateur s''est termin^e avec le code ') + IStr(Code) + '.', -2);
      Inc(LastErrs);
    End;
  End;
  { le fichier .ERR n'est plus utile }
  Assign(EF, ErrN);
  {$I-} Erase(EF); {$I+}
  K := IOResult;
  Case CompMode Of
    1 : LastOk := (LastErrs = 0) And (Code = 0) And (R = 0);
    2 : LastOk := (LastErrs = 0) And FileExists(LastGen);
  Else
    LastOk := (LastErrs = 0) And FileExists(Exe);
  End;
  If LastOk And (CompMode = 0) Then LastSize := FileSizeOf(Exe);
  If LastOk Then
  Begin
    Case CompMode Of
      1 : S := Acc('Syntaxe correcte : ') + NStr(LastLines) + ' lignes, ' + IStr(LastWarns) + ' avertissement(s).';
      2 : S := Acc('Traduction termin^ee : ') + NameOf(LastGen) + ' (' + NStr(FileSizeOf(LastGen)) + ' octets), ' +
               IStr(LastWarns) + ' avertissement(s).';
    Else
      S := Acc('Compilation r^eussie : ') + NStr(LastLines) + Acc(' lignes, ') + NameOf(Exe) + ' (' +
           NStr(LastSize) + ' octets), ' + IStr(LastWarns) + ' avertissement(s).';
    End;
    MsgAdd(S, -1);
    If (CompMode = 0) And OptKeep Then MsgAdd(Acc('Programme Pascal traduit gard^e : ') + LastGen, -1);
    StatusMsg := S;
  End
  Else
  Begin
    MsgAdd(ModeName(CompMode) + Acc(' ^echou^ee : ') + IStr(LastErrs) + ' erreur(s).', -2);
    StatusMsg := ModeName(CompMode) + Acc(' ^echou^ee : voir la fen^xtre Messages');
    PendRun := False;
  End;
  If (Not LastOk) Or (LastWarns > 0) Then
  Begin
    ShowMessages;
    { premiere erreur avec une ligne : y aller }
    For K := 0 To MsgCount - 1 Do
      If (MsgLine[K] >= 1) And (Pos('Erreur', MsgText[K]) > 0) Then
      Begin
        MsgSel := K;
        MsgGo(K);
        Break;
      End;
  End;
  { traduction : ouvrir le programme Pascal produit (recharge s'il etait
    deja ouvert et non modifie) }
  If LastOk And (CompMode = 2) Then
  Begin
    W := FindDoc(LastGen);
    If (W >= 0) And Not Wins[W].Modified Then
    Begin
      CloseWinNow(W);
      W := -1;
    End;
    If W < 0 Then W := OpenDoc(LastGen, False) Else Activate(W);
  End;
  Redraw;
End;

{ bouton Annuler (ou Echap, ou fermeture) de la boite de compilation :
  arreter le compilateur (PASCAL4.EXE qui ne finirait pas) et rendre la
  main ; la sortie deja produite est affichee dans la fenetre Messages }
Procedure CompileAbort;
Var Res : Array[0..1] Of LongInt; Pid, K : LongInt;
Begin
  If Not CompBusy Then Exit;
  Dummy := WinStopTimer(Hab, Client, 7);
  CompBusy := False;
  CompCancel := True;
  { DKP_PROCESS : PASCAL4 (un OS2PC deja lance finit seul) ; puis recolter sa fin }
  Dummy := DosKillProcess(1, CompPid);
  For K := 1 To 50 Do
  Begin
    Res[0] := 0; Res[1] := 0; Pid := 0;
    If DosWaitChild(0, 1, LongInt(@Res), LongInt(@Pid), CompPid) <> 129 Then Break;
    Dummy := DosSleep(20);
  End;
  CompileDone(0, 0);
End;

Var ShieldOk : Boolean;
    RunSes : LongInt;      { session du programme lance (-1 : aucune) }

{ minuteur 8 : la session du programme lance est-elle finie (fenetre
  fermee) ? Alors l'EDI redevient la fenetre active et reprend le clavier
  (sinon les touches ne vont plus nulle part jusqu'au prochain clic) }
Procedure RunPoll;
Var Info : Array[0..7] Of LongInt;
Begin
  If (RunSes >= 0) And (KSes(18, RunSes, LongInt(@Info)) = 1) Then Exit;
  Dummy := WinStopTimer(Hab, Client, 8);
  If RunSes < 0 Then Exit;
  RunSes := -1;
  Dummy := WinSetActiveWindow(HWND_DESKTOP, Frame);
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
  StatusMsg := Acc('Programme termin^e.');
  InvRect(0, WorkH, CW, CH);
End;

{ un programme Pascal/4 est un programme en mode texte (ecran de selection,
  ecrans, listes) : il est toujours lance dans une session OS/2 en fenetre }
Procedure RunProgram;
Var W, Rc, S, Hc : LongInt; Res : Array[0..1] Of LongInt; Exe, Cmd, Cmd2 : String; BatF : Text;
Begin
  W := SrcWin;
  If W < 0 Then Exit;
  { compiler d'abord si le source a change depuis la derniere compilation }
  If (Not LastOk) Or (LastMode <> 0) Or (LastSrc <> Wins[W].FileName) Or Wins[W].Modified Or
     (LastTarget <> Target) Or Not FileExists(LastExe) Then
  Begin
    { compilation d'abord (asynchrone) : l'execution suit a sa fin }
    PendRun := True;
    If Not Compile Then
    Begin
      If Not CompBusy And (PendCmd = 0) Then PendRun := False
      { Enregistrer sous d'abord (source sans nom) : c'est Executer qui
        reprend ensuite, pas Compiler seul (qui oublierait l'execution) }
      Else If Not CompBusy And (PendCmd = CM_COMPILE) Then PendCmd := CM_RUN;
      Exit;
    End;
  End;
  If CompBusy Then Exit;
  Exe := LastExe;
  { repeindre l'EDI maintenant : sinon le dessin en attente (compilation)
    passerait par-dessus la fenetre du programme }
  Dummy := WinUpdateWindow(Client);
  Res[0] := 0; Res[1] := 0;
  { nouvelle session dans une fenetre OS/2 ; l'interpreteur de commandes
    lance le programme dans son repertoire puis PAUSE (la fenetre reste
    ouverte) }
  Cmd := GetEnv('COMSPEC');
  If (Cmd = '') Or Not FileExists(Cmd) Then Cmd := ExeDir + 'CMD.EXE';
  If Not FileExists(Cmd) Then Cmd := 'C:\CMD.EXE';
  { CMD.EXE n'enchaine pas deux commandes sur /C : un fichier de commandes
    P4RUN.CMD, ecrit a cote du programme, le lance puis fait PAUSE }
  Cmd2 := DirOf(Exe) + 'P4RUN.CMD';
  Assign(BatF, Cmd2);
  {$I-} Rewrite(BatF); {$I+}
  If IOResult = 0 Then
  Begin
    WriteLn(BatF, 'ECHO OFF');
    WriteLn(BatF, 'CLS');
    If RunParams = '' Then WriteLn(BatF, Exe) Else WriteLn(BatF, Exe + ' ' + RunParams);
    WriteLn(BatF, 'PAUSE');
    Close(BatF);
    SetArgs(Cmd, '/C ' + Cmd2);
  End
  Else If RunParams = '' Then SetArgs(Cmd, '/C ' + Exe)
  Else SetArgs(Cmd, '/C ' + Exe + ' ' + RunParams);
  S := KSes(4, Z(NameOf(Exe)), 0);
  If S < 0 Then
  Begin
    ShowMsg('Trop de sessions : fermez un programme.', Acc('Ex^ecuter'), MB_OK Or MB_WARNING);
    Exit;
  End;
  { repertoire courant : celui du programme (ses bases SQLite, ses fichiers) }
  If (Length(Exe) > 2) And (Exe[2] = ':') Then Dummy := DosSetDefaultDisk(Ord(UpCase(Exe[1])) - 64);
  Cmd2 := DirOf(Exe);
  If Length(Cmd2) > 3 Then Cmd2 := Copy(Cmd2, 1, Length(Cmd2) - 1);
  Dummy := DosSetCurrentDir(Z(Cmd2));
  Dummy := KSes(12, S, 0);
  Rc := DosExecPgm(LongInt(@FailBuf), 64, 4, LongInt(@ArgBuf), 0, LongInt(@Res), Z(Cmd));
  If Rc <> 0 Then
  Begin
    Dummy := KSes(12, -1, 0);
    Dummy := KSes(17, S, 0);
    ShowMsg(Acc('Impossible de lancer ') + Exe + ' (erreur ' + IStr(Rc) + ').', Acc('Ex^ecuter'), MB_OK Or MB_ERROR);
    Exit;
  End;
  If Not ShieldOk Then
  Begin
    Dummy := WinInitShield(Hab, Hmq);
    ShieldOk := True;
  End;
  Hc := 0;
  If WinCreateConsole(HWND_DESKTOP, Z(NameOf(Exe)), 1 Or 2 Or (S Shl 8), LongInt(@Hc)) <> 0 Then
    Dummy := KSes(3, S, 0);
  RunSes := S;
  Dummy := WinStartTimer(Hab, Client, 8, 500);
  StatusMsg := Acc('Ex^ecution de ') + NameOf(Exe) + ' (session OS/2 en fen^xtre)';
  { la barre d'etat seulement : la fenetre du programme est devant l'EDI }
  InvRect(0, WorkH, CW, CH);
End;

{ ==================================================================== }
{ Embleme de la boite A propos : "P/4" en grosses lettres sur un        }
{ panneau bleu, au-dessus d'une feuille de rapport (144 x 176 pels)     }
{ ==================================================================== }
Const
  PIC_W = 144; PIC_H = 176;
  { lettres de 5 x 7 points (une chaine par rangee, '#' : point allume) }
  LogoP : Array[0..6] Of String[5] = ('#### ', '#   #', '#   #', '#### ', '#    ', '#    ', '#    ');
  LogoS : Array[0..6] Of String[5] = ('    #', '   # ', '   # ', '  #  ', ' #   ', ' #   ', '#    ');
  Logo4 : Array[0..6] Of String[5] = ('   # ', '  ## ', ' # # ', '#  # ', '#####', '   # ', '   # ');

{ rectangle plein, coordonnees depuis le haut de la fenetre (hauteur Hh) }
Procedure ABox(Hps, Hh, X1, Y1, X2, Y2, C : LongInt);
Var Rc : Array[0..3] Of LongInt;
Begin
  Rc[0] := X1; Rc[1] := Hh - Y2; Rc[2] := X2; Rc[3] := Hh - Y1;
  Dummy := WinFillRect(Hps, LongInt(@Rc), C);
End;

Procedure LogoChar(Hps, Hh, X, Y, Px, C : LongInt; Ch : Char);
Var R, K : LongInt; S : String;
Begin
  For R := 0 To 6 Do
  Begin
    Case Ch Of
      'P' : S := LogoP[R];
      '/' : S := LogoS[R];
    Else
      S := Logo4[R];
    End;
    For K := 1 To 5 Do
      If S[K] = '#' Then ABox(Hps, Hh, X + (K - 1) * Px, Y + R * Px, X + K * Px, Y + (R + 1) * Px, C);
  End;
End;

Procedure DrawPic(Hps, X, Y, Hh : LongInt);
Var K, Yy : LongInt;
Begin
  { panneau bleu et bordure en relief }
  ABox(Hps, Hh, X, Y, X + PIC_W, Y + PIC_H, CLR_DARKBLUE);
  ABox(Hps, Hh, X, Y, X + PIC_W, Y + 2, CLR_BLUE);
  ABox(Hps, Hh, X, Y, X + 2, Y + PIC_H, CLR_BLUE);
  { "P/4" : ombre noire puis lettres jaunes }
  LogoChar(Hps, Hh, X + 14, Y + 10, 6, CLR_BLACK, 'P');
  LogoChar(Hps, Hh, X + 59, Y + 10, 6, CLR_BLACK, '/');
  LogoChar(Hps, Hh, X + 104, Y + 10, 6, CLR_BLACK, '4');
  LogoChar(Hps, Hh, X + 11, Y + 7, 6, CLR_YELLOW, 'P');
  LogoChar(Hps, Hh, X + 56, Y + 7, 6, CLR_YELLOW, '/');
  LogoChar(Hps, Hh, X + 101, Y + 7, 6, CLR_YELLOW, '4');
  { feuille de rapport : en-tete, lignes, sous-total }
  ABox(Hps, Hh, X + 20, Y + 62, X + 128, Y + 166, CLR_DARKGRAY);
  ABox(Hps, Hh, X + 16, Y + 58, X + 124, Y + 162, CLR_WHITE);
  ABox(Hps, Hh, X + 16, Y + 58, X + 124, Y + 72, CLR_DARKCYAN);
  ABox(Hps, Hh, X + 22, Y + 62, X + 60, Y + 67, CLR_WHITE);
  For K := 0 To 6 Do
  Begin
    Yy := Y + 78 + K * 10;
    ABox(Hps, Hh, X + 22, Yy, X + 50 + (K * 7) Mod 20, Yy + 4, CLR_DARKGRAY);
    ABox(Hps, Hh, X + 86 + (K * 5) Mod 12, Yy, X + 118, Yy + 4, CLR_DARKBLUE);
  End;
  ABox(Hps, Hh, X + 80, Y + 148, X + 118, Y + 149, CLR_BLACK);
  ABox(Hps, Hh, X + 22, Y + 152, X + 56, Y + 156, CLR_DARKRED);
  ABox(Hps, Hh, X + 84, Y + 152, X + 118, Y + 156, CLR_DARKRED);
End;

Procedure DlgText(Hps, Hh, X, Y : LongInt; S : String; Fg : LongInt);
Var Rc : Array[0..3] Of LongInt;
Begin
  If S = '' Then Exit;
  PutZ(LongInt(@TxtBuf), S);
  Rc[0] := X; Rc[1] := Hh - Y - CHH; Rc[2] := X + Length(S) * CHW; Rc[3] := Hh - Y;
  Dummy := WinDrawText(Hps, Length(S), LongInt(@TxtBuf), LongInt(@Rc), Fg, CLR_PALEGRAY, 0);
End;

Procedure InfoLine(Hps, Hh, Y : LongInt; L, V : String);
Begin
  DlgText(Hps, Hh, 16, Y, L, CLR_BLACK);
  DlgText(Hps, Hh, 220, Y, V, CLR_DARKBLUE);
End;

Function InfoProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Hps, Hh, Y, W : LongInt; Rc : Array[0..3] Of LongInt; S : String;
Begin
  InfoProc := 0;
  Case Msg Of
    WM_CREATE :
      Dummy := WinCreateWindow(H, WC_BUTTON, Z('OK'), WS_VISIBLE Or WS_TABSTOP Or BS_PUSHBUTTON Or BS_DEFAULT,
                               196, 8, 84, 26, H, HWND_TOP, ID_DOK, 0, 0);
    WM_PAINT :
      Begin
        Hps := WinBeginPaint(H, 0, 0);
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_PALEGRAY);
        Hh := Rc[3];
        Y := 12;
        W := SrcWin;
        If Not LastDone Then
        Begin
          DlgText(Hps, Hh, 16, Y, Acc('Aucun programme n''a encore ^et^e compil^e.'), CLR_BLACK);
          Y := Y + 24;
          If W >= 0 Then
          Begin
            InfoLine(Hps, Hh, Y, 'Source :', NameOf(WinTitle(W))); Y := Y + 20;
            InfoLine(Hps, Hh, Y, 'Lignes :', NStr(Wins[W].NLines)); Y := Y + 20;
          End;
          InfoLine(Hps, Hh, Y, 'Destination :', TargetName(Target)); Y := Y + 28;
          DlgText(Hps, Hh, 16, Y, Acc('Compilez (F9) pour conna^itre la taille du'), CLR_DARKGRAY);
          DlgText(Hps, Hh, 16, Y + 18, Acc('programme ; Maj+F9 v^erifie la syntaxe seule.'), CLR_DARKGRAY);
        End
        Else
        Begin
          If LastOk Then S := Acc('r^eussie') Else S := Acc('^echou^ee');
          InfoLine(Hps, Hh, Y, ModeName(LastMode) + ' :', S); Y := Y + 20;
          InfoLine(Hps, Hh, Y, 'Source :', NameOf(LastSrc)); Y := Y + 20;
          If LastMode = 0 Then InfoLine(Hps, Hh, Y, 'Programme :', NameOf(LastExe))
          Else If LastMode = 2 Then InfoLine(Hps, Hh, Y, 'Pascal traduit :', NameOf(LastGen))
          Else InfoLine(Hps, Hh, Y, 'Programme :', '-');
          Y := Y + 20;
          If LastTarget = 0 Then S := 'PE pour OS2-Zero' Else S := Acc('LX pour un OS/2 d''origine');
          InfoLine(Hps, Hh, Y, 'Destination :', S); Y := Y + 20;
          InfoLine(Hps, Hh, Y, 'Lignes du source :', NStr(LastLines)); Y := Y + 26;
          If (LastMode = 0) And LastOk Then
          Begin
            InfoLine(Hps, Hh, Y, Acc('Taille du fichier .EXE :'), NStr(LastSize) + ' octets'); Y := Y + 20;
            If LastCode > 0 Then
            Begin
              InfoLine(Hps, Hh, Y, 'Taille du code :', NStr(LastCode) + ' octets'); Y := Y + 20;
              InfoLine(Hps, Hh, Y, Acc('Taille des donn^ees :'), NStr(LastData) + ' octets'); Y := Y + 20;
            End;
          End;
          If (LastMode = 2) And LastOk Then
          Begin
            InfoLine(Hps, Hh, Y, Acc('Taille du Pascal traduit :'), NStr(FileSizeOf(LastGen)) + ' octets'); Y := Y + 20;
          End;
          InfoLine(Hps, Hh, Y, 'Options :', CompOptions(LastMode)); Y := Y + 20;
          InfoLine(Hps, Hh, Y, Acc('Dur^ee :'), IStr(LastTime Div 1000) + ',' + IStr((LastTime Mod 1000) Div 100) + ' s');
          Y := Y + 20;
          InfoLine(Hps, Hh, Y, 'Avertissements :', IStr(LastWarns) + '   Erreurs : ' + IStr(LastErrs));
        End;
        Dummy := WinEndPaint(Hps);
      End;
    WM_COMMAND :
      If InfoFr <> 0 Then
      Begin
        Dummy := WinDestroyWindow(InfoFr);
        InfoFr := 0;
      End;
    WM_CHAR :
      If ((Lo16(Mp1) And KC_KEYUP) = 0) And ((Lo16(Mp1) And KC_VIRTUALKEY) <> 0) And
         ((Hi16(Mp2) = VK_ESC) Or (Hi16(Mp2) = VK_ENTER) Or (Hi16(Mp2) = VK_NEWLINE)) Then
        InfoProc := WinSendMsg(H, WM_COMMAND, ID_DOK, 0)
      Else InfoProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
    WM_CLOSE :
      If InfoFr <> 0 Then
      Begin
        Dummy := WinDestroyWindow(InfoFr);
        InfoFr := 0;
      End;
  Else
    InfoProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

Function AboutProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Hps, Hh, X : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  AboutProc := 0;
  Case Msg Of
    WM_CREATE :
      Dummy := WinCreateWindow(H, WC_BUTTON, Z('OK'), WS_VISIBLE Or WS_TABSTOP Or BS_PUSHBUTTON Or BS_DEFAULT,
                               326, 12, 90, 26, H, HWND_TOP, ID_DOK, 0, 0);
    WM_PAINT :
      Begin
        Hps := WinBeginPaint(H, 0, 0);
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_PALEGRAY);
        Hh := Rc[3];
        { cadre en creux autour de l'image }
        Rc[0] := 10; Rc[1] := Hh - 14 - PIC_H - 2; Rc[2] := 14 + PIC_W + 2; Rc[3] := Hh - 10;
        Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_DARKGRAY);
        DrawPic(Hps, 12, 12, Hh);
        X := 180;
        DlgText(Hps, Hh, X, 16, 'Pascal/4 Developer', CLR_DARKBLUE);
        DlgText(Hps, Hh, X, 36, 'Version 1.0', CLR_BLACK);
        DlgText(Hps, Hh, X, 58, Acc('Environnement de d^eveloppement'), CLR_BLACK);
        DlgText(Hps, Hh, X, 76, 'Pascal/4 pour OS2-Zero', CLR_BLACK);
        DlgText(Hps, Hh, X, 94, '(PASCAL4 + OS2PC, import ABAP/4)', CLR_DARKGRAY);
        DlgText(Hps, Hh, X, 128, 'Auteur : Sylvain Maltais', CLR_BLACK);
        DlgText(Hps, Hh, X, 148, 'Date : 2026', CLR_BLACK);
        DlgText(Hps, Hh, X, 166, 'Licence : MIT', CLR_BLACK);
        Dummy := WinEndPaint(Hps);
      End;
    WM_COMMAND, WM_CLOSE :
      If AboutFr <> 0 Then
      Begin
        Dummy := WinDestroyWindow(AboutFr);
        AboutFr := 0;
      End;
    WM_CHAR :
      If ((Lo16(Mp1) And KC_KEYUP) = 0) And ((Lo16(Mp1) And KC_VIRTUALKEY) <> 0) And
         ((Hi16(Mp2) = VK_ESC) Or (Hi16(Mp2) = VK_ENTER) Or (Hi16(Mp2) = VK_NEWLINE)) Then
        AboutProc := WinSendMsg(H, WM_COMMAND, ID_DOK, 0)
      Else AboutProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  Else
    AboutProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

{ fenetre de dialogue centree (cadre) : Cls, titre, taille du cadre }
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

{ boite de compilation (comme celle de Borland Pascal) : fichier,
  destination, etape, ligne, erreurs ; fermee a la fin de la compilation }
Function PhaseName(Ph : LongInt) : String;
Begin
  Case Ph Of
    1 : PhaseName := 'Lecture du Pascal traduit';
    2 : PhaseName := Acc('D^eclarations');
    3 : PhaseName := Acc('Proc^edures et instructions');
    4 : PhaseName := Acc('G^en^eration du code');
    5 : PhaseName := Acc('^Ecriture de ') + NameOf(LastExe);
    9 : PhaseName := Acc('Termin^ee');
  Else
    PhaseName := 'Traduction Pascal/4 -> Pascal';
  End;
End;

Function CompProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Hps, Hh, Y, Ph, Ln, Tot, Pc, T, Bw : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  CompProc := 0;
  Case Msg Of
    WM_PAINT :
      Begin
        Hps := WinBeginPaint(H, 0, 0);
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_PALEGRAY);
        Hh := Rc[3]; Bw := Rc[2];
        Ph := 0; Ln := 0; Tot := 0;
        If PrgMem <> 0 Then
        Begin
          Ph := RdL(PrgMem + 4); Ln := RdL(PrgMem + 8); Tot := RdL(PrgMem + 12);
        End;
        If (SrcWin >= 0) And (Wins[SrcWin].NLines > Tot) Then Tot := Wins[SrcWin].NLines;
        If Ln > Tot Then Tot := Ln;
        Y := 12;
        InfoLine(Hps, Hh, Y, 'Fichier principal :', NameOf(LastSrc)); Y := Y + 20;
        If Ph > 0 Then Begin InfoLine(Hps, Hh, Y, 'Pascal traduit :', NameOf(LastGen)); Y := Y + 20; End;
        InfoLine(Hps, Hh, Y, 'Destination :', TargetName(LastTarget)); Y := Y + 20;
        InfoLine(Hps, Hh, Y, Acc('^Etape :'), PhaseName(Ph)); Y := Y + 20;
        InfoLine(Hps, Hh, Y, 'Ligne :', NStr(Ln) + ' / ' + NStr(Tot)); Y := Y + 20;
        If PrgMem <> 0 Then
        Begin
          InfoLine(Hps, Hh, Y, 'Erreurs :', IStr(RdL(PrgMem + 16)) + '   Avertissements : ' + IStr(RdL(PrgMem + 20)));
          Y := Y + 20;
        End;
        T := KTicks - CompT0;
        InfoLine(Hps, Hh, Y, Acc('Dur^ee :'), IStr(T Div 1000) + ',' + IStr((T Mod 1000) Div 100) + ' s');
        Y := Y + 28;
        { barre de progression : lecture 0-20 %, declarations 20-30 %,
          procedures 30-70 % (selon la ligne), code 70-90 %, ecriture 90 % }
        If Tot <= 0 Then Tot := 1;
        Case Ph Of
          1 : Pc := (Ln * 20) Div Tot;
          2 : Pc := 25;
          3 : Pc := 30 + (Ln * 40) Div Tot;
          4 : Pc := 80;
          5 : Pc := 95;
          9 : Pc := 100;
        Else
          Pc := 0;
        End;
        If Pc > 100 Then Pc := 100;
        Rc[0] := 16; Rc[2] := Bw - 16; Rc[3] := Hh - Y; Rc[1] := Rc[3] - 18;
        Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_DARKGRAY);
        Rc[0] := 17; Rc[1] := Rc[1] + 1; Rc[3] := Rc[3] - 1; Rc[2] := Bw - 17;
        Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_WHITE);
        Rc[2] := 17 + ((Bw - 34) * Pc) Div 100;
        If Rc[2] > Rc[0] Then Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_DARKBLUE);
        Dummy := WinEndPaint(Hps);
      End;
    WM_CREATE :
      Dummy := WinCreateWindow(H, WC_BUTTON, Z('Annuler'), WS_VISIBLE Or WS_TABSTOP Or BS_PUSHBUTTON Or BS_DEFAULT,
                               328, 10, 90, 26, H, HWND_TOP, ID_DCANCEL, 0, 0);
    { Annuler, Echap ou fermeture : arreter le compilateur ; sinon la boite
      se ferme d'elle-meme a la fin de la compilation }
    WM_COMMAND, WM_CLOSE : CompileAbort;
    WM_CHAR :
      If ((Lo16(Mp1) And KC_KEYUP) = 0) And ((Lo16(Mp1) And KC_VIRTUALKEY) <> 0) And
         (Hi16(Mp2) = VK_ESC) Then
        CompileAbort
      Else CompProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  Else
    CompProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

Procedure CompBoxOpen;
Begin
  If CompFr <> 0 Then Dummy := WinDestroyWindow(CompFr);
  CompFr := OpenBox('P4COMP', ModeName(CompMode), 440, 250, CompCl);
End;

Procedure CompBoxClose;
Begin
  If CompFr <> 0 Then Dummy := WinDestroyWindow(CompFr);
  CompFr := 0; CompCl := 0;
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
End;

Procedure ShowInfo;
Var Cl : LongInt;
Begin
  If InfoFr <> 0 Then Dummy := WinDestroyWindow(InfoFr);
  InfoFr := OpenBox('P4INFO', 'Information', 480, 360, Cl);
  If Cl <> 0 Then Dummy := WinSetFocus(HWND_DESKTOP, WinWindowFromID(Cl, ID_DOK));
End;

Procedure ShowAbout;
Var Cl : LongInt;
Begin
  If AboutFr <> 0 Then Dummy := WinDestroyWindow(AboutFr);
  AboutFr := OpenBox('P4ABOUT', Acc('A propos de Pascal/4 Developer'), 440, 250, Cl);
  If Cl <> 0 Then Dummy := WinSetFocus(HWND_DESKTOP, WinWindowFromID(Cl, ID_DOK));
End;

{ ======================= convertisseur ABAP/4 -> Pascal/4 ======================= }
{ Le source ABAP (lignes AbSrc) est decoupe en lexemes (AbLex), puis en
  instructions terminees par un point, les chaines "X: a, b." etant
  developpees en "X a." et "X b." (AbSplit). Chaque instruction est
  traduite (AbStmt) dans une des sections du programme Pascal/4 : types,
  constantes, parametres, variables, aides, routines (FORM), evenements et
  programme principal (START-OF-SELECTION et instructions hors evenement).
  Les sections sont des listes chainees de lignes reunies a la fin
  (AbAssemble) dans l'ordre que demande Pascal/4. Ce qui n'a pas
  d'equivalent (ABAP Objets, macros, Dynpro...) devient un commentaire
  (ABAP : ...) et un avertissement avec le numero de ligne. }

Const
  AbMaxTok = 40000;
  AbMaxOut = 24000;
  AbMaxSt = 12000;
  AbMaxStTok = 60000;
  AbMaxSym = 1500;
  AbMaxFld = 3000;
  AbMaxWarn = 300;
  AbMaxBlk = 64;
  AbMaxSec = 40;

  { genres de lexemes }
  akId = 1; akNum = 2; akStr = 3; akBStr = 4; akTpl = 5; akSym = 6; akCom = 7;

  { genres de valeurs }
  avUnk = 0; avInt = 1; avFloat = 2; avDec = 3; avStr = 4; avDate = 5; avTime = 6; avBool = 7;
  avRec = 8; avTab = 9; avPtr = 10; avCursor = 11; avSel = 12;

  { sections du programme produit }
  sHead = 1; sType = 2; sConst = 3; sTable = 4; sDb = 5; sPar = 6; sSel = 7; sVar = 8; sFS = 9;
  sHelp = 10; sFwd = 11; sProc = 12; sEvInit = 13; sEvVal = 14; sEvOut = 15; sEvTop = 16;
  sEvEnd = 17; sEvLine = 18; sEvCmd = 19; sEvFin = 20; sMain = 21; sLocV = 22; sBody = 23;
  sTypeC = 24; sInit = 25; sFmHdr = 26; sTmp = 30; sOut = 39;

  { blocs ouverts }
  abkIf = 1; abkCase = 2; abkDo = 3; abkWhile = 4; abkLoop = 5; abkSelect = 6; abkTry = 7; abkAt = 8;
  abkProvide = 9;

Type
  AbPStr = ^String;
  AbBytes = Array[0..256] Of Byte;
  AbPBytes = ^AbBytes;
  AbTok = Record
    K : Byte;
    Ln : LongInt;
    Sp : Boolean;           { precede d'un blanc }
    S : AbPStr;             { texte (chaine : sans les apostrophes) }
    Off, Len : AbPStr;      { acces x+off(len) colle a l'identificateur }
  End;
  AbToks = Array[1..AbMaxTok] Of AbTok;
  AbPToks = ^AbToks;
  AbSym = Record
    Name : String[40];      { en majuscules }
    Pas : String[40];       { nom Pascal }
    Kind : Byte;            { 1 var, 2 type, 3 const, 4 param, 5 sel, 6 fs, 7 form, 8 table db }
    V : Byte;               { genre de valeur }
    Ty : AbPStr;            { texte du type Pascal/4 }
    Rec : LongInt;          { type enregistrement (symbole de type) }
    Elem : LongInt;         { table : symbole du type de ligne (0 si scalaire) }
    ElemV : Byte;           { table : genre de la ligne }
    ElemTy : AbPStr;        { table : texte du type de ligne }
    FFirst, FCount : LongInt; { type enregistrement : champs }
    Dec : LongInt;
    Local : Boolean;
    Hdr : Boolean;          { table avec ligne d'en-tete (OCCURS, WITH HEADER LINE) }
    Generic : Boolean;      { symbole de champ de type generique }
  End;
  AbFld = Record
    Name : String[40];
    Pas : String[40];
    V : Byte;
    Ty : AbPStr;
    Rec : LongInt;
    Owner : LongInt;        { type enregistrement proprietaire }
  End;
  AbSymArr = Array[1..AbMaxSym] Of AbSym;
  AbPSymArr = ^AbSymArr;
  AbFldArr = Array[1..AbMaxFld] Of AbFld;
  AbPFldArr = ^AbFldArr;
  AbOutArr = Array[1..AbMaxOut] Of AbPStr;
  AbPOutArr = ^AbOutArr;
  AbNextArr = Array[1..AbMaxOut] Of LongInt;
  AbPNextArr = ^AbNextArr;
  AbStRec = Record
    A, B : LongInt;         { lexemes de l'instruction dans AbStT }
    Ln : LongInt;
    Com : Boolean;          { commentaire seul }
  End;
  AbStArr = Array[1..AbMaxSt] Of AbStRec;
  AbPStArr = ^AbStArr;
  AbStTArr = Array[1..AbMaxStTok] Of LongInt;
  AbPStTArr = ^AbStTArr;

Var
  AbT : AbPToks;
  AbNT : LongInt;
  AbSy : AbPSymArr;
  AbNSy : LongInt;
  AbFl : AbPFldArr;
  AbNFl : LongInt;
  AbPool : AbPOutArr;
  AbNx : AbPNextArr;
  AbNPool : LongInt;
  AbHead, AbTail : Array[1..AbMaxSec] Of LongInt;
  AbSt : AbPStArr;
  AbNSt : LongInt;
  AbStT : AbPStTArr;
  AbNStT : LongInt;
  AbWarnLn : Array[1..AbMaxWarn] Of LongInt;
  AbWarnS : Array[1..AbMaxWarn] Of AbPStr;
  AbNWarn, AbNConv, AbNSkip : LongInt;
  AbProg, AbTitle, AbSrcName : String;
  { instruction courante : lexemes Q..QE-1 (indices dans AbStT) }
  AbQ, AbQE, AbCurLn : LongInt;
  AbCur : LongInt;          { section des instructions }
  AbVarSec : LongInt;       { section des declarations DATA }
  AbInd : LongInt;          { indentation }
  AbInProc : Boolean;
  AbProcHdr : String;
  AbProcIsFM : Boolean;
  AbBlk : Array[1..AbMaxBlk] Of Byte;
  AbBlkS : Array[1..AbMaxBlk] Of String[200]; { CASE : expression ; DO/WHILE : compteur }
  AbBlkF : Array[1..AbMaxBlk] Of Boolean;     { CASE : WHEN deja vu ; TRY : CATCH vu }
  AbNBlk : LongInt;
  AbDoDepth, AbDoMaxG, AbDoMaxL : LongInt;
  AbUseSyIndex, AbUseSql, AbUseWrite, AbUseK : Boolean;
  AbHelpUsed : String;      { |COND|SHIFT|... aides deja produites }
  AbTmpNames : String;      { variables AbW_t deja declarees }
  AbRecDepth : LongInt;     { BEGIN OF imbriques }
  AbRecSym : Array[1..8] Of LongInt;
  AbRecIsVar : Array[1..8] Of Boolean;
  AbRecTab : Array[1..8] Of Boolean;
  AbRecSec : Array[1..8] Of LongInt;
  AbRecKind : Array[1..8] Of Byte;  { 1 TYPES, 2 DATA, 3 CONSTANTS }
  AbEvSec : LongInt;        { evenement courant (0 : principal) }
  AbInClass : LongInt;      { CLASS ... ENDCLASS a ignorer }
  AbFmParA, AbFmParB : LongInt; { FUNCTION : lexemes du commentaire d'interface }
  AbCallKinds : Array[1..64] Of String[80]; { PERFORM : genres des arguments par routine }
  AbCallForm : Array[1..64] Of String[40];
  AbNCall : LongInt;
  AbBoolWrite : Boolean;
  AbUseFd : Boolean;
  AbPend : Array[1..64] Of AbPStr;  { commentaires en attente }
  AbNPend : LongInt;

{ ---------- utilitaires ---------- }
Function AbUp(S : String) : String;
Var I : LongInt;
Begin
  For I := 1 To Length(S) Do S[I] := UpCase(S[I]);
  AbUp := S;
End;

Function AbIStr(N : LongInt) : String;
Var S : String;
Begin
  Str(N, S);
  AbIStr := S;
End;

{ copie de S sur le tas, suivie d'un octet nul : les comparaisons et
  concatenations d'OS2PC lisent une chaine Pascal en ASCIIZ (depuis son
  premier caractere jusqu'au #0), comme le fait son runtime }
Function AbNewStr(S : String) : AbPStr;
Var P : AbPStr;
Begin
  GetMem(P, Length(S) + 2);
  Move(S, P^, Length(S) + 1);
  AbPBytes(P)^[Length(S) + 1] := 0;
  AbNewStr := P;
End;

Procedure AbFreeStr(Var P : AbPStr);
Begin
  If P <> Nil Then FreeMem(P, Length(P^) + 2);
  P := Nil;
End;

Function AbGet(P : AbPStr) : String;
Begin
  If P = Nil Then AbGet := '' Else AbGet := P^;
End;

Function AbQuote(S : String) : String;
Var I : LongInt; R : String;
Begin
  R := '''';
  For I := 1 To Length(S) Do
  Begin
    If S[I] = '''' Then R := R + '''';
    R := R + S[I];
  End;
  AbQuote := R + '''';
End;

Function AbIsIdCh(C : Char) : Boolean;
Begin
  AbIsIdCh := ((C >= 'A') And (C <= 'Z')) Or ((C >= 'a') And (C <= 'z')) Or ((C >= '0') And (C <= '9')) Or
              (C = '_') Or (C = '%') Or (C = '$') Or (C = '#');
End;

Function AbIsLetter(C : Char) : Boolean;
Begin
  AbIsLetter := ((C >= 'A') And (C <= 'Z')) Or ((C >= 'a') And (C <= 'z')) Or (C = '_');
End;

Function AbInList(L, U : String) : Boolean;
Begin
  AbInList := Pos('|' + U + '|', L) > 0;
End;

{ commentaire Pascal sans accolade fermante }
Function AbComText(S : String) : String;
Var I : LongInt;
Begin
  For I := 1 To Length(S) Do
    If S[I] = '}' Then S[I] := ')' Else If S[I] = '{' Then S[I] := '(';
  AbComText := S;
End;

{ ---------- sections du programme produit ---------- }
Procedure AbOut(Sec : LongInt; S : String);
Var I, K : LongInt; Ind : String;
Begin
  If (AbNPend > 0) And (Sec <> sHelp) And (Sec <> sFwd) And (Sec <> sTypeC) And (Sec <> sOut) And (Sec <> sFmHdr) Then
  Begin
    K := AbNPend; AbNPend := 0;
    Ind := ''; I := 1;
    While (I <= Length(S)) And (S[I] = ' ') Do Begin Ind := Ind + ' '; Inc(I); End;
    For I := 1 To K Do
    Begin
      AbOut(Sec, Ind + '{' + AbGet(AbPend[I]) + ' }');
      AbFreeStr(AbPend[I]);
    End;
  End;
  If AbNPool >= AbMaxOut Then Exit;
  Inc(AbNPool);
  AbPool^[AbNPool] := AbNewStr(S);
  AbNx^[AbNPool] := 0;
  If AbHead[Sec] = 0 Then AbHead[Sec] := AbNPool Else AbNx^[AbTail[Sec]] := AbNPool;
  AbTail[Sec] := AbNPool;
End;

{ ajoute toutes les lignes de Src a la fin de Dst ; Src devient vide }
Procedure AbMoveSec(Src, Dst : LongInt);
Begin
  If AbHead[Src] = 0 Then Exit;
  If AbHead[Dst] = 0 Then AbHead[Dst] := AbHead[Src] Else AbNx^[AbTail[Dst]] := AbHead[Src];
  AbTail[Dst] := AbTail[Src];
  AbHead[Src] := 0; AbTail[Src] := 0;
End;

Function AbSpaces(N : LongInt) : String;
Var S : String;
Begin
  S := '';
  While (N > 0) And (Length(S) < 200) Do Begin S := S + ' '; Dec(N); End;
  AbSpaces := S;
End;

{ ligne d'instruction dans la section courante, indentee }
Procedure AbEmit(S : String);
Begin
  AbOut(AbCur, AbSpaces(2 + AbInd * 2) + S);
End;

Procedure AbWarn(S : String);
Begin
  If AbNWarn < AbMaxWarn Then
  Begin
    Inc(AbNWarn);
    AbWarnLn[AbNWarn] := AbCurLn;
    AbWarnS[AbNWarn] := AbNewStr(S);
  End;
End;

{ ---------- lexemes ---------- }
Procedure AbAddTok(K : Byte; Ln : LongInt; Sp : Boolean; S : String);
Begin
  If AbNT >= AbMaxTok Then Exit;
  Inc(AbNT);
  AbT^[AbNT].K := K;
  AbT^[AbNT].Ln := Ln;
  AbT^[AbNT].Sp := Sp;
  AbT^[AbNT].S := AbNewStr(S);
  AbT^[AbNT].Off := Nil;
  AbT^[AbNT].Len := Nil;
End;

{ une ligne du source ABAP }
Procedure AbLexLine(L : String; Ln : LongInt);
Var I, J, N : LongInt; C : Char; S : String; Sp : Boolean;
Begin
  N := Length(L);
  If (N > 0) And (L[1] = '*') Then
  Begin
    AbAddTok(akCom, Ln, True, Copy(L, 2, 255));
    Exit;
  End;
  I := 1; Sp := True;
  While I <= N Do
  Begin
    C := L[I];
    If (C = ' ') Or (C = #9) Then Begin Sp := True; Inc(I); Continue; End;
    If C = '"' Then
    Begin
      AbAddTok(akCom, Ln, True, Copy(L, I + 1, 255));
      Exit;
    End;
    If (C = '''') Or (C = '`') Then
    Begin
      S := '';
      J := I + 1;
      While J <= N Do
      Begin
        If L[J] = C Then
        Begin
          If (J < N) And (L[J + 1] = C) Then Begin S := S + C; J := J + 2; Continue; End;
          Break;
        End;
        S := S + L[J];
        Inc(J);
      End;
      If C = '''' Then AbAddTok(akStr, Ln, Sp, S) Else AbAddTok(akBStr, Ln, Sp, S);
      I := J + 1;
      { texte 'abc'(001) : numero de texte ignore }
      If (I <= N) And (L[I] = '(') Then
      Begin
        J := I + 1;
        While (J <= N) And (L[J] >= '0') And (L[J] <= '9') Do Inc(J);
        If (J <= N) And (L[J] = ')') And (J > I + 1) Then I := J + 1;
      End;
      Sp := False;
      Continue;
    End;
    If C = '|' Then
    Begin
      { gabarit de chaine |texte (expr) texte| }
      S := '';
      J := I + 1;
      While (J <= N) And (L[J] <> '|') Do
      Begin
        If (L[J] = '\') And (J < N) Then Begin S := S + L[J] + L[J + 1]; J := J + 2; Continue; End;
        S := S + L[J];
        Inc(J);
      End;
      AbAddTok(akTpl, Ln, Sp, S);
      I := J + 1; Sp := False;
      Continue;
    End;
    If (C = '<') And (I < N) And AbIsLetter(L[I + 1]) Then
    Begin
      { symbole de champ <fs> }
      J := I + 1;
      While (J <= N) And (AbIsIdCh(L[J]) Or (L[J] = '-')) And (L[J] <> '>') Do Inc(J);
      If (J <= N) And (L[J] = '>') Then
      Begin
        S := Copy(L, I, J - I + 1);
        I := J + 1;
        { <fs>-champ }
        While (I < N) And (L[I] = '-') And AbIsLetter(L[I + 1]) Do
        Begin
          J := I + 1;
          While (J <= N) And AbIsIdCh(L[J]) Do Inc(J);
          S := S + Copy(L, I, J - I);
          I := J;
        End;
        AbAddTok(akId, Ln, Sp, S);
        Sp := False;
        Continue;
      End;
    End;
    If AbIsLetter(C) Or (C = '%') Or ((C = '/') And (I < N) And AbIsLetter(L[I + 1]) And
       (Pos('/', Copy(L, I + 2, 32)) > 0) And (Pos(' ', Copy(L, I + 1, Pos('/', Copy(L, I + 2, 32)))) = 0)) Then
    Begin
      { espace de noms /XXX/nom : le / ne fait partie du nom que dans ce cas }
      J := I;
      If C = '/' Then Begin Inc(J); While (J <= N) And (L[J] <> '/') Do Inc(J); Inc(J); End;
      While (J <= N) And (AbIsIdCh(L[J]) Or (((L[J] = '-') Or (L[J] = '~')) And (J < N) And AbIsLetter(L[J + 1]))) Do
        Inc(J);
      S := Copy(L, I, J - I);
      If (J < N) And (L[J] = '[') And (L[J + 1] = ']') Then Begin S := S + '[]'; J := J + 2; End;
      AbAddTok(akId, Ln, Sp, S);
      I := J; Sp := False;
      { x+off(len) ou x(len) colles }
      If (I < N) And (L[I] = '+') And (AbIsIdCh(L[I + 1])) Then
      Begin
        J := I + 1;
        While (J <= N) And (AbIsIdCh(L[J]) Or ((L[J] = '-') And (J < N) And AbIsLetter(L[J + 1]))) Do Inc(J);
        AbT^[AbNT].Off := AbNewStr(Copy(L, I + 1, J - I - 1));
        I := J;
      End;
      If (I < N) And (L[I] = '(') And (L[I + 1] <> ' ') And (L[I + 1] <> ')') Then
      Begin
        J := I + 1;
        While (J <= N) And (L[J] <> ')') And (L[J] <> ' ') And (L[J] <> '(') Do Inc(J);
        If (J <= N) And (L[J] = ')') Then
        Begin
          AbT^[AbNT].Len := AbNewStr(Copy(L, I + 1, J - I - 1));
          I := J + 1;
        End;
      End;
      Continue;
    End;
    If (C >= '0') And (C <= '9') Then
    Begin
      J := I;
      While (J <= N) And (L[J] >= '0') And (L[J] <= '9') Do Inc(J);
      AbAddTok(akNum, Ln, Sp, Copy(L, I, J - I));
      I := J; Sp := False;
      { position/longueur de WRITE : 10(5) }
      If (I < N) And (L[I] = '(') And (L[I + 1] >= '0') And (L[I + 1] <= '9') Then
      Begin
        J := I + 1;
        While (J <= N) And (L[J] <> ')') Do Inc(J);
        AbT^[AbNT].Len := AbNewStr(Copy(L, I + 1, J - I - 1));
        I := J + 1;
      End;
      Continue;
    End;
    { symboles de deux caracteres }
    If I < N Then
    Begin
      S := Copy(L, I, 2);
      If (S = '<>') Or (S = '<=') Or (S = '>=') Or (S = '><') Or (S = '=<') Or (S = '=>') Or (S = '->') Or
         (S = '**') Or (S = '&&') Or (S = '?=') Or (S = '+=') Or (S = '-=') Or (S = '*=') Or (S = '/=') Then
      Begin
        If S = '=<' Then S := '<=';
        If S = '><' Then S := '<>';
        AbAddTok(akSym, Ln, Sp, S);
        I := I + 2; Sp := False;
        Continue;
      End;
    End;
    AbAddTok(akSym, Ln, Sp, C);
    Inc(I); Sp := False;
  End;
End;

{ ---------- instructions ---------- }
Procedure AbAddSt(A, B, Ln : LongInt; Com : Boolean);
Begin
  If AbNSt >= AbMaxSt Then Exit;
  Inc(AbNSt);
  AbSt^[AbNSt].A := A; AbSt^[AbNSt].B := B; AbSt^[AbNSt].Ln := Ln; AbSt^[AbNSt].Com := Com;
End;

Procedure AbAddStT(I : LongInt);
Begin
  If AbNStT < AbMaxStTok Then Begin Inc(AbNStT); AbStT^[AbNStT] := I; End;
End;

Function AbTokIs(I : LongInt; S : String) : Boolean;
Begin
  AbTokIs := (I >= 1) And (I <= AbNT) And (AbT^[I].K = akSym) And (AbT^[I].S^ = S);
End;

Function AbTokW(I : LongInt; W : String) : Boolean;
Begin
  AbTokW := (I >= 1) And (I <= AbNT) And (AbT^[I].K = akId) And (AbUp(AbT^[I].S^) = W);
End;

{ decoupe les lexemes en instructions (point final, chaines X: a, b.) }
Procedure AbSplitStmts;
Var I, A, B, J, Colon, D, K, PA, Ln : LongInt; ExecSql : Boolean;
Begin
  I := 1;
  While I <= AbNT Do
  Begin
    If AbT^[I].K = akCom Then
    Begin
      A := AbNStT + 1; AbAddStT(I);
      AbAddSt(A, AbNStT + 1, AbT^[I].Ln, True);
      Inc(I);
      Continue;
    End;
    { une instruction : jusqu'au point (EXEC SQL : jusqu'a ENDEXEC) }
    A := I;
    ExecSql := AbTokW(I, 'EXEC') And AbTokW(I + 1, 'SQL');
    J := I;
    D := 0; Colon := 0;
    While J <= AbNT Do
    Begin
      If ExecSql Then
      Begin
        If AbTokW(J, 'ENDEXEC') Then Break;
      End
      Else
      Begin
        If AbTokIs(J, '(') Then Inc(D) Else If AbTokIs(J, ')') Then Dec(D);
        If AbTokIs(J, '.') Then Break;
        If AbTokIs(J, ':') And (Colon = 0) And (D = 0) Then Colon := J;
      End;
      Inc(J);
    End;
    B := J;  { lexeme du point (exclu) }
    Ln := AbT^[A].Ln;
    { commentaires au milieu de l'instruction : avant elle }
    For K := A To B - 1 Do
      If AbT^[K].K = akCom Then
      Begin
        PA := AbNStT + 1; AbAddStT(K);
        AbAddSt(PA, AbNStT + 1, AbT^[K].Ln, True);
      End;
    If ExecSql Then
    Begin
      PA := AbNStT + 1;
      For K := A To B Do If AbT^[K].K <> akCom Then AbAddStT(K);
      AbAddSt(PA, AbNStT + 1, Ln, False);
      I := B + 1;
      If AbTokIs(I, '.') Then Inc(I);
      Continue;
    End;
    If Colon = 0 Then
    Begin
      PA := AbNStT + 1;
      For K := A To B - 1 Do If AbT^[K].K <> akCom Then AbAddStT(K);
      If AbNStT + 1 > PA Then AbAddSt(PA, AbNStT + 1, Ln, False);
    End
    Else
    Begin
      { prefixe A..Colon-1, puis morceaux separes par les virgules }
      K := Colon + 1;
      While K < B Do
      Begin
        PA := AbNStT + 1;
        For J := A To Colon - 1 Do If AbT^[J].K <> akCom Then AbAddStT(J);
        D := 0;
        While (K < B) And Not ((D = 0) And AbTokIs(K, ',')) Do
        Begin
          If AbTokIs(K, '(') Then Inc(D) Else If AbTokIs(K, ')') Then Dec(D);
          If AbT^[K].K <> akCom Then AbAddStT(K);
          Inc(K);
        End;
        AbAddSt(PA, AbNStT + 1, AbT^[AbStT^[PA]].Ln, False);
        Inc(K);  { virgule }
      End;
    End;
    I := B + 1;
  End;
End;

{ ---------- acces aux lexemes de l'instruction courante ---------- }
Function AbTN(I : LongInt) : LongInt;
Begin
  If (I >= AbQ) And (I < AbQE) Then AbTN := AbStT^[I] Else AbTN := 0;
End;

Function AbTS(I : LongInt) : String;
Var N : LongInt;
Begin
  N := AbTN(I);
  If N = 0 Then AbTS := '' Else AbTS := AbT^[N].S^;
End;

Function AbTU(I : LongInt) : String;
Var N : LongInt;
Begin
  N := AbTN(I);
  If (N = 0) Or (AbT^[N].K <> akId) Then AbTU := '' Else AbTU := AbUp(AbT^[N].S^);
End;

Function AbTK(I : LongInt) : Byte;
Var N : LongInt;
Begin
  N := AbTN(I);
  If N = 0 Then AbTK := 0 Else AbTK := AbT^[N].K;
End;

Function AbIsW(I : LongInt; W : String) : Boolean;
Begin
  AbIsW := AbTU(I) = W;
End;

Function AbIsSy(I : LongInt; S : String) : Boolean;
Begin
  AbIsSy := (AbTK(I) = akSym) And (AbTS(I) = S);
End;

{ position du premier mot W au niveau 0 (parentheses), a partir de I ; 0 sinon }
Function AbFindW(I : LongInt; W : String) : LongInt;
Var D : LongInt;
Begin
  AbFindW := 0; D := 0;
  While I < AbQE Do
  Begin
    If AbIsSy(I, '(') Then Inc(D) Else If AbIsSy(I, ')') Then Dec(D)
    Else If (D = 0) And AbIsW(I, W) Then Begin AbFindW := I; Exit; End;
    Inc(I);
  End;
End;

{ fin d'une clause : premier mot de la liste L (|A|B|) au niveau 0, sinon AbQE }
Function AbClauseEnd(I : LongInt; L : String) : LongInt;
Var D : LongInt;
Begin
  D := 0;
  While I < AbQE Do
  Begin
    If AbIsSy(I, '(') Then Inc(D) Else If AbIsSy(I, ')') Then Dec(D)
    Else If (D = 0) And (AbTK(I) = akId) And AbInList(L, AbTU(I)) Then Break;
    Inc(I);
  End;
  AbClauseEnd := I;
End;

{ texte source des lexemes [A, B) (pour les commentaires) }
Function AbSrcText(A, B : LongInt) : String;
Var I, N : LongInt; S, R : String;
Begin
  R := '';
  For I := A To B - 1 Do
  Begin
    N := AbTN(I);
    If N = 0 Then Continue;
    Case AbT^[N].K Of
      akStr : S := AbQuote(AbT^[N].S^);
      akBStr : S := '`' + AbT^[N].S^ + '`';
      akTpl : S := '|' + AbT^[N].S^ + '|';
    Else
      S := AbT^[N].S^;
    End;
    If AbT^[N].Off <> Nil Then S := S + '+' + AbT^[N].Off^;
    If AbT^[N].Len <> Nil Then S := S + '(' + AbT^[N].Len^ + ')';
    If (R <> '') And AbT^[N].Sp Then R := R + ' ';
    If Length(R) + Length(S) > 230 Then Begin R := R + '...'; Break; End;
    R := R + S;
  End;
  AbSrcText := R;
End;

{ instruction non convertie : commentaire + avertissement }
Procedure AbUnsupported(Why : String);
Begin
  AbEmit('{ ABAP : ' + AbComText(AbSrcText(AbQ, AbQE)) + ' }');
  If Why <> '' Then AbWarn(Why + ' : ' + AbSrcText(AbQ, AbQ + 3))
  Else AbWarn('instruction non convertie : ' + AbSrcText(AbQ, AbQ + 3));
  Inc(AbNSkip);
End;

{ ---------- symboles ---------- }
Function AbFindSym(U : String) : LongInt;
Var I : LongInt;
Begin
  AbFindSym := 0;
  { les symboles locaux (fin de la liste) masquent les globaux }
  For I := AbNSy DownTo 1 Do
    If AbSy^[I].Name = U Then Begin AbFindSym := I; Exit; End;
End;

Const
  AbReserved = '|AND|ARRAY|BEGIN|CASE|CONST|DIV|DO|DOWNTO|ELSE|END|FILE|FOR|FUNCTION|GOTO|IF|IN|LABEL|MOD|NIL|NOT|OF|OR|';
  AbReserved2 = '|PACKED|PROCEDURE|PROGRAM|RECORD|REPEAT|SET|THEN|TO|TYPE|UNTIL|VAR|WHILE|WITH|STRING|XOR|SHL|SHR|';
  AbReserved3 = '|UNIT|USES|INTERFACE|IMPLEMENTATION|OBJECT|CONSTRUCTOR|DESTRUCTOR|INLINE|ASM|EXCEPT|TRY|FINALLY|RAISE|';
  AbReserved4 = '|LENGTH|COPY|POS|LINES|UPPER|LOWER|TRIM|INTSTR|DECSTR|DATESTR|TIMESTR|WRITE|WRITELN|SYS|EXIT|';
  AbReserved5 = '|BREAK|CONTINUE|INC|DEC|HALT|TRUE|FALSE|ABS|SQRT|ROUND|TRUNC|FRAC|STR|VAL|CHR|ORD|INTEGER|LONGINT|REAL|';
  AbReserved6 = '|DOUBLE|BOOLEAN|CHAR|BYTE|WORD|TEXT|INPUT|OUTPUT|READ|READLN|DELETE|INSERT|ASSIGN|RESULT|DATE|TIME|';
  AbReserved7 = '|TODAY|NOW|MATCH|PADR|PADL|SIN|COS|EXP|LN|PI|SQR|ODD|SUCC|PRED|NEW|DISPOSE|SIZEOF|MAX|MIN|CLOSE|';
  AbReserved8 = '|RESET|REWRITE|APPEND|EOF|SEEK|RANDOM|RANDOMIZE|KEY|DATABASE|TABLE|FORM|SCREEN|REPORT|DOMAIN|CURSOR|';

{ nom Pascal d'un identificateur ABAP simple (sans composant) }
Function AbPasPart(S : String) : String;
Var I : LongInt; U : String;
Begin
  While (Length(S) > 0) And (S[1] = '/') Do Delete(S, 1, 1);
  For I := 1 To Length(S) Do
    If (S[I] = '/') Or (S[I] = '%') Or (S[I] = '$') Or (S[I] = '#') Then S[I] := '_';
  If (S <> '') And (S[1] >= '0') And (S[1] <= '9') Then S := 'N' + S;
  U := AbUp(S);
  If AbInList(AbReserved, U) Or AbInList(AbReserved2, U) Or AbInList(AbReserved3, U) Or AbInList(AbReserved4, U) Or
     AbInList(AbReserved5, U) Or AbInList(AbReserved6, U) Or AbInList(AbReserved7, U) Or AbInList(AbReserved8, U) Then
    S := S + '_';
  If (Length(U) > 2) And (Copy(U, 1, 2) = 'P4') Then S := 'X' + S;
  AbPasPart := S;
End;

Function AbAddSym(Name : String; Kind, V : Byte; Ty : String) : LongInt;
Var I : LongInt;
Begin
  AbAddSym := 0;
  If AbNSy >= AbMaxSym Then Exit;
  Inc(AbNSy);
  I := AbNSy;
  AbSy^[I].Name := AbUp(Name);
  AbSy^[I].Pas := AbPasPart(Name);
  AbSy^[I].Kind := Kind;
  AbSy^[I].V := V;
  AbSy^[I].Ty := AbNewStr(Ty);
  AbSy^[I].Rec := 0; AbSy^[I].Elem := 0; AbSy^[I].ElemV := avUnk; AbSy^[I].ElemTy := Nil;
  AbSy^[I].FFirst := 0; AbSy^[I].FCount := 0; AbSy^[I].Dec := 0;
  AbSy^[I].Local := AbInProc;
  AbSy^[I].Hdr := False;
  AbSy^[I].Generic := False;
  AbAddSym := I;
End;

{ retire les symboles locaux de la routine qui se termine }
Procedure AbPopLocals;
Begin
  While (AbNSy > 0) And AbSy^[AbNSy].Local Do
  Begin
    AbFreeStr(AbSy^[AbNSy].Ty);
    AbFreeStr(AbSy^[AbNSy].ElemTy);
    Dec(AbNSy);
  End;
End;

{ champ F du type enregistrement R ; 0 si absent }
Function AbFindFld(R : LongInt; F : String) : LongInt;
Var I : LongInt;
Begin
  AbFindFld := 0;
  If R < 1 Then Exit;
  For I := 1 To AbNFl Do
    If (AbFl^[I].Owner = R) And (AbFl^[I].Name = F) Then Begin AbFindFld := I; Exit; End;
End;

{ ---------- noms et champs systeme ---------- }
Function AbSysField(U : String) : String;
Begin
  If (U = 'SUBRC') Then AbSysField := 'Sys.SubRC'
  Else If U = 'TABIX' Then AbSysField := 'Sys.TabIndex'
  Else If U = 'DBCNT' Then AbSysField := 'Sys.DBCount'
  Else If U = 'DATUM' Then AbSysField := 'Sys.Date'
  Else If U = 'DATLO' Then AbSysField := 'Sys.Date'
  Else If U = 'UZEIT' Then AbSysField := 'Sys.Time'
  Else If U = 'TIMLO' Then AbSysField := 'Sys.Time'
  Else If U = 'UNAME' Then AbSysField := 'Sys.UserName'
  Else If U = 'LANGU' Then AbSysField := 'Sys.Language'
  Else If U = 'MANDT' Then AbSysField := 'Sys.ClientID'
  Else If U = 'PAGNO' Then AbSysField := 'Sys.PageNumber'
  Else If U = 'LINNO' Then AbSysField := 'Sys.LineNumber'
  Else If U = 'UCOMM' Then AbSysField := 'Sys.UCommand'
  Else If U = 'LILLI' Then AbSysField := 'Sys.ListLine'
  Else If U = 'BATCH' Then AbSysField := 'Sys.BatchMode'
  Else If U = 'REPID' Then AbSysField := 'Sys.ProgName'
  Else If U = 'CPROG' Then AbSysField := 'Sys.ProgName'
  Else If U = 'MSGTY' Then AbSysField := 'Sys.MsgType'
  Else If U = 'INDEX' Then Begin AbSysField := 'SyIndex'; AbUseSyIndex := True; End
  Else If U = 'TFILL' Then AbSysField := 'Sys.DBCount'
  Else AbSysField := '';
End;

{ nom Pascal d'un designateur ABAP (a-b-c, <fs>-c, sy-subrc) ; V : genre de valeur }
Function AbDesig(S : String; Var V : Byte) : String;
Var U, Part, R, F : String; P, Sy, Rc, Fl : LongInt; Fs, NoHdr : Boolean;
Begin
  V := avUnk;
  NoHdr := False;
  If (Length(S) > 2) And (Copy(S, Length(S) - 1, 2) = '[]') Then
  Begin
    Delete(S, Length(S) - 1, 2);
    NoHdr := True;
  End;
  U := AbUp(S);
  If (U = 'SY-VLINE') Then Begin V := avStr; AbDesig := '''|'''; Exit; End;
  If (U = 'SY-ULINE') Then Begin V := avStr; AbDesig := '''----------------------------------------'''; Exit; End;
  If (U = 'SY-FDPOS') Then Begin V := avInt; AbUseFd := True; AbDesig := 'AbFdPos'; Exit; End;
  If (U = 'SY-LINSZ') Then Begin V := avInt; AbDesig := '80'; Exit; End;
  If (U = 'SY-TCODE') Or (U = 'SY-DYNNR') Or (U = 'SY-SYSID') Or (U = 'SY-HOST') Then
  Begin
    V := avStr; AbDesig := ''''''; Exit;
  End;
  If (Copy(U, 1, 3) = 'SY-') Or (Copy(U, 1, 5) = 'SYST-') Then
  Begin
    F := Copy(U, Pos('-', U) + 1, 40);
    R := AbSysField(F);
    If R <> '' Then
    Begin
      If (F = 'DATUM') Or (F = 'DATLO') Then V := avDate
      Else If (F = 'UZEIT') Or (F = 'TIMLO') Then V := avTime
      Else If (F = 'UNAME') Or (F = 'LANGU') Or (F = 'UCOMM') Or (F = 'REPID') Or (F = 'CPROG') Or (F = 'MSGTY') Or
              (F = 'MANDT') Then V := avStr
      Else V := avInt;
      AbDesig := R;
      Exit;
    End;
    AbDesig := 'Sys.' + Copy(S, Pos('-', S) + 1, 40);
    Exit;
  End;
  If U = 'ABAP_TRUE' Then Begin V := avBool; AbDesig := 'True'; Exit; End;
  If (U = 'ABAP_FALSE') Or (U = 'ABAP_UNDEFINED') Then Begin V := avBool; AbDesig := 'False'; Exit; End;
  If U = 'SPACE' Then Begin V := avStr; AbDesig := ''''''; Exit; End;
  If Copy(U, 1, 5) = 'TEXT-' Then Begin V := avStr; AbDesig := AbQuote(S); Exit; End;
  R := '';
  Rc := 0;
  Fs := (S <> '') And (S[1] = '<');
  If Fs Then
  Begin
    P := Pos('>', S);
    Part := Copy(S, 1, P);
    Delete(S, 1, P);
    If (S <> '') And (S[1] = '-') Then Delete(S, 1, 1);
    R := Part;
    Sy := AbFindSym(AbUp(Part));
    If Sy > 0 Then Begin V := AbSy^[Sy].V; Rc := AbSy^[Sy].Rec; End;
    If S = '' Then Begin AbDesig := R; Exit; End;
  End;
  { parties separees par - ou ~ }
  While S <> '' Do
  Begin
    P := 1;
    While (P <= Length(S)) And (S[P] <> '-') And (S[P] <> '~') Do Inc(P);
    Part := Copy(S, 1, P - 1);
    Delete(S, 1, P);
    If R = '' Then
    Begin
      Sy := AbFindSym(AbUp(Part));
      If Sy > 0 Then
      Begin
        R := AbSy^[Sy].Pas; V := AbSy^[Sy].V; Rc := AbSy^[Sy].Rec;
        If AbSy^[Sy].Hdr And Not NoHdr Then
        Begin
          R := R + '_W'; V := AbSy^[Sy].ElemV; Rc := AbSy^[Sy].Elem;
        End;
      End
      Else
      Begin
        R := AbPasPart(Part); V := avUnk; Rc := 0;
      End;
    End
    Else
    Begin
      Fl := AbFindFld(Rc, AbUp(Part));
      If Fl > 0 Then
      Begin
        R := R + '.' + AbFl^[Fl].Pas; V := AbFl^[Fl].V; Rc := AbFl^[Fl].Rec;
      End
      Else
      Begin
        R := R + '.' + AbPasPart(Part); V := avUnk; Rc := 0;
      End;
    End;
  End;
  AbDesig := R;
End;

Function AbNeedHelp(N : String) : Boolean;
Begin
  AbNeedHelp := Pos('|' + N + '|', AbHelpUsed) = 0;
  If Pos('|' + N + '|', AbHelpUsed) = 0 Then AbHelpUsed := AbHelpUsed + '|' + N + '|';
End;

Procedure AbHelper(N : String);
Begin
  If Not AbNeedHelp(N) Then Exit;
  If N = 'CONDENSE' Then
  Begin
    AbOut(sHelp, 'Function AbCondense(S : String; NoGaps : Boolean) : String;');
    AbOut(sHelp, 'Var I : LongInt; R : String;');
    AbOut(sHelp, 'Begin');
    AbOut(sHelp, '  R := '''';');
    AbOut(sHelp, '  For I := 1 To Length(S) Do');
    AbOut(sHelp, '    If S[I] <> '' '' Then R := R + S[I]');
    AbOut(sHelp, '    Else If Not NoGaps And (R <> '''') And (R[Length(R)] <> '' '') Then R := R + '' '';');
    AbOut(sHelp, '  If (R <> '''') And (R[Length(R)] = '' '') Then Delete(R, Length(R), 1);');
    AbOut(sHelp, '  AbCondense := R;');
    AbOut(sHelp, 'End;');
  End
  Else If N = 'SPLIT' Then
  Begin
    AbOut(sHelp, '{ partie N (1..) de S separee par Sep ; Last : la partie N et le reste }');
    AbOut(sHelp, 'Function AbSplitPart(S, Sep : String; N : LongInt; Last : Boolean) : String;');
    AbOut(sHelp, 'Var P, K : LongInt;');
    AbOut(sHelp, 'Begin');
    AbOut(sHelp, '  AbSplitPart := '''';');
    AbOut(sHelp, '  If Sep = '''' Then Sep := '' '';');
    AbOut(sHelp, '  K := 1;');
    AbOut(sHelp, '  While K < N Do');
    AbOut(sHelp, '  Begin');
    AbOut(sHelp, '    P := Pos(Sep, S);');
    AbOut(sHelp, '    If P = 0 Then Exit;');
    AbOut(sHelp, '    Delete(S, 1, P + Length(Sep) - 1);');
    AbOut(sHelp, '    Inc(K);');
    AbOut(sHelp, '  End;');
    AbOut(sHelp, '  P := Pos(Sep, S);');
    AbOut(sHelp, '  If (P = 0) Or Last Then AbSplitPart := S Else AbSplitPart := Copy(S, 1, P - 1);');
    AbOut(sHelp, 'End;');
    AbOut(sHelp, 'Function AbSplitCount(S, Sep : String) : LongInt;');
    AbOut(sHelp, 'Var P, K : LongInt;');
    AbOut(sHelp, 'Begin');
    AbOut(sHelp, '  If Sep = '''' Then Sep := '' '';');
    AbOut(sHelp, '  K := 1;');
    AbOut(sHelp, '  P := Pos(Sep, S);');
    AbOut(sHelp, '  While P > 0 Do');
    AbOut(sHelp, '  Begin');
    AbOut(sHelp, '    Inc(K);');
    AbOut(sHelp, '    Delete(S, 1, P + Length(Sep) - 1);');
    AbOut(sHelp, '    P := Pos(Sep, S);');
    AbOut(sHelp, '  End;');
    AbOut(sHelp, '  AbSplitCount := K;');
    AbOut(sHelp, 'End;');
  End
  Else If N = 'FIND' Then
  Begin
    AbOut(sHelp, '{ FIND : position (0..) de Sub dans S, -1 si absent ; Sys.SubRC = 0 ou 4 }');
    AbOut(sHelp, 'Function AbFind(Sub, S : String; NoCase : Boolean) : LongInt;');
    AbOut(sHelp, 'Var P : LongInt;');
    AbOut(sHelp, 'Begin');
    AbOut(sHelp, '  If NoCase Then P := Pos(Upper(Sub), Upper(S)) Else P := Pos(Sub, S);');
    AbOut(sHelp, '  If P > 0 Then Sys.SubRC := 0 Else Sys.SubRC := 4;');
    AbOut(sHelp, '  AbFind := P - 1;');
    AbOut(sHelp, 'End;');
  End
  Else If N = 'REPLACE' Then
  Begin
    AbOut(sHelp, '{ REPLACE [ALL OCCURRENCES OF] Old IN S WITH New ; Sys.SubRC = 0 ou 4 }');
    AbOut(sHelp, 'Function AbReplace(S, Old, New_ : String; All : Boolean) : String;');
    AbOut(sHelp, 'Var P : LongInt; R : String;');
    AbOut(sHelp, 'Begin');
    AbOut(sHelp, '  R := '''';');
    AbOut(sHelp, '  Sys.SubRC := 4;');
    AbOut(sHelp, '  If Old <> '''' Then');
    AbOut(sHelp, '    Repeat');
    AbOut(sHelp, '      P := Pos(Old, S);');
    AbOut(sHelp, '      If P = 0 Then Break;');
    AbOut(sHelp, '      Sys.SubRC := 0;');
    AbOut(sHelp, '      R := R + Copy(S, 1, P - 1) + New_;');
    AbOut(sHelp, '      Delete(S, 1, P + Length(Old) - 1);');
    AbOut(sHelp, '    Until Not All;');
    AbOut(sHelp, '  AbReplace := R + S;');
    AbOut(sHelp, 'End;');
  End
  Else If N = 'SHIFT' Then
  Begin
    AbOut(sHelp, 'Function AbShift(S : String; N : LongInt; Right, Circ : Boolean) : String;');
    AbOut(sHelp, 'Var I : LongInt;');
    AbOut(sHelp, 'Begin');
    AbOut(sHelp, '  For I := 1 To N Do');
    AbOut(sHelp, '    If S <> '''' Then');
    AbOut(sHelp, '    Begin');
    AbOut(sHelp, '      If Right Then');
    AbOut(sHelp, '      Begin');
    AbOut(sHelp, '        If Circ Then S := S[Length(S)] + Copy(S, 1, Length(S) - 1) Else S := '' '' + S;');
    AbOut(sHelp, '      End');
    AbOut(sHelp, '      Else If Circ Then S := Copy(S, 2, 255) + S[1]');
    AbOut(sHelp, '      Else S := Copy(S, 2, 255);');
    AbOut(sHelp, '    End;');
    AbOut(sHelp, '  AbShift := S;');
    AbOut(sHelp, 'End;');
  End
  Else If N = 'POW' Then
  Begin
    AbOut(sHelp, 'Function AbPow(A, B : Double) : Double;');
    AbOut(sHelp, 'Var I, N : LongInt; R : Double;');
    AbOut(sHelp, 'Begin');
    AbOut(sHelp, '  If (Frac(B) = 0) And (Abs(B) < 1000) Then');
    AbOut(sHelp, '  Begin');
    AbOut(sHelp, '    R := 1; N := Trunc(Abs(B));');
    AbOut(sHelp, '    For I := 1 To N Do R := R * A;');
    AbOut(sHelp, '    If B < 0 Then R := 1 / R;');
    AbOut(sHelp, '    AbPow := R;');
    AbOut(sHelp, '  End');
    AbOut(sHelp, '  Else If A > 0 Then AbPow := Exp(B * Ln(A))');
    AbOut(sHelp, '  Else AbPow := 0;');
    AbOut(sHelp, 'End;');
  End
  Else If N = 'CMP' Then
  Begin
    AbOut(sHelp, '{ operateurs de comparaison de chaines d''ABAP : CO CN CA NA CS NS CP NP }');
    AbOut(sHelp, 'Function AbCmp(A, Op, B : String) : Boolean;');
    AbOut(sHelp, 'Var I : LongInt; R : Boolean;');
    AbOut(sHelp, '  Function Like(S, P : String) : Boolean;');
    AbOut(sHelp, '  Var K : LongInt;');
    AbOut(sHelp, '  Begin');
    AbOut(sHelp, '    If P = '''' Then Begin Like := S = ''''; Exit; End;');
    AbOut(sHelp, '    If P[1] = ''*'' Then');
    AbOut(sHelp, '    Begin');
    AbOut(sHelp, '      For K := 0 To Length(S) Do');
    AbOut(sHelp, '        If Like(Copy(S, K + 1, 255), Copy(P, 2, 255)) Then Begin Like := True; Exit; End;');
    AbOut(sHelp, '      Like := False; Exit;');
    AbOut(sHelp, '    End;');
    AbOut(sHelp, '    If S = '''' Then Begin Like := False; Exit; End;');
    AbOut(sHelp, '    If (P[1] = ''+'') Or (UpCase(P[1]) = UpCase(S[1])) Then');
    AbOut(sHelp, '      Like := Like(Copy(S, 2, 255), Copy(P, 2, 255))');
    AbOut(sHelp, '    Else Like := False;');
    AbOut(sHelp, '  End;');
    AbOut(sHelp, 'Begin');
    AbOut(sHelp, '  R := False;');
    AbOut(sHelp, '  If (Op = ''CS'') Or (Op = ''NS'') Then R := Pos(Upper(B), Upper(A)) > 0');
    AbOut(sHelp, '  Else If (Op = ''CP'') Or (Op = ''NP'') Then R := Like(Trim(A), Trim(B))');
    AbOut(sHelp, '  Else If (Op = ''CA'') Or (Op = ''NA'') Then');
    AbOut(sHelp, '  Begin');
    AbOut(sHelp, '    For I := 1 To Length(A) Do If Pos(A[I], B) > 0 Then R := True;');
    AbOut(sHelp, '  End');
    AbOut(sHelp, '  Else');
    AbOut(sHelp, '  Begin');
    AbOut(sHelp, '    R := True;');
    AbOut(sHelp, '    For I := 1 To Length(A) Do If Pos(A[I], B) = 0 Then R := False;');
    AbOut(sHelp, '  End;');
    AbOut(sHelp, '  If (Op = ''NS'') Or (Op = ''NP'') Or (Op = ''NA'') Or (Op = ''CN'') Then R := Not R;');
    AbOut(sHelp, '  If R Then Sys.SubRC := 0 Else Sys.SubRC := 4;');
    AbOut(sHelp, '  AbCmp := R;');
    AbOut(sHelp, 'End;');
  End
  Else If N = 'FLOAT' Then
  Begin
    AbOut(sHelp, 'Function AbFloatStr(X : Double) : String;');
    AbOut(sHelp, 'Var S : String;');
    AbOut(sHelp, 'Begin');
    AbOut(sHelp, '  Str(X:0:6, S);');
    AbOut(sHelp, '  While (Pos(''.'', S) > 0) And (S[Length(S)] = ''0'') Do Delete(S, Length(S), 1);');
    AbOut(sHelp, '  If S[Length(S)] = ''.'' Then Delete(S, Length(S), 1);');
    AbOut(sHelp, '  AbFloatStr := S;');
    AbOut(sHelp, 'End;');
  End
  Else If N = 'BOOL' Then
  Begin
    AbOut(sHelp, 'Function AbBoolStr(B : Boolean) : String;');
    AbOut(sHelp, 'Begin');
    AbOut(sHelp, '  If B Then AbBoolStr := ''X'' Else AbBoolStr := '''';');
    AbOut(sHelp, 'End;');
  End
  Else If N = 'CEIL' Then
  Begin
    AbOut(sHelp, 'Function AbCeil(X : Double) : LongInt;');
    AbOut(sHelp, 'Begin');
    AbOut(sHelp, '  If (Frac(X) > 0) Then AbCeil := Trunc(X) + 1 Else AbCeil := Trunc(X);');
    AbOut(sHelp, 'End;');
    AbOut(sHelp, 'Function AbFloor(X : Double) : LongInt;');
    AbOut(sHelp, 'Begin');
    AbOut(sHelp, '  If (Frac(X) < 0) Then AbFloor := Trunc(X) - 1 Else AbFloor := Trunc(X);');
    AbOut(sHelp, 'End;');
  End
  Else If N = 'DELLEAD' Then
  Begin
    AbOut(sHelp, 'Function AbDelLead(S, C : String) : String;');
    AbOut(sHelp, 'Begin');
    AbOut(sHelp, '  If C = '''' Then C := '' '';');
    AbOut(sHelp, '  While (S <> '''') And (Pos(S[1], C) > 0) Do Delete(S, 1, 1);');
    AbOut(sHelp, '  AbDelLead := S;');
    AbOut(sHelp, 'End;');
    AbOut(sHelp, 'Function AbDelTrail(S, C : String) : String;');
    AbOut(sHelp, 'Begin');
    AbOut(sHelp, '  If C = '''' Then C := '' '';');
    AbOut(sHelp, '  While (S <> '''') And (Pos(S[Length(S)], C) > 0) Do Delete(S, Length(S), 1);');
    AbOut(sHelp, '  AbDelTrail := S;');
    AbOut(sHelp, 'End;');
  End
  Else If N = 'COUNT' Then
  Begin
    AbOut(sHelp, 'Function AbCount(Sub, S : String) : LongInt;');
    AbOut(sHelp, 'Var N, P : LongInt;');
    AbOut(sHelp, 'Begin');
    AbOut(sHelp, '  N := 0;');
    AbOut(sHelp, '  If Sub <> '''' Then');
    AbOut(sHelp, '    Repeat');
    AbOut(sHelp, '      P := Pos(Sub, S);');
    AbOut(sHelp, '      If P > 0 Then Begin Inc(N); Delete(S, 1, P + Length(Sub) - 1); End;');
    AbOut(sHelp, '    Until P = 0;');
    AbOut(sHelp, '  AbCount := N;');
    AbOut(sHelp, 'End;');
  End
  Else If N = 'CX' Then
  Begin
    AbOut(sHelp, '{ CATCH : la classe d''exception C correspond-elle a l''exception levee (Sys.Message) ? }');
    AbOut(sHelp, 'Function AbCx(C : String) : Boolean;');
    AbOut(sHelp, 'Var E : String;');
    AbOut(sHelp, 'Begin');
    AbOut(sHelp, '  E := Upper(Sys.Message);');
    AbOut(sHelp, '  If (C = ''CX_ROOT'') Or (C = ''CX_STATIC_CHECK'') Or (C = ''CX_DYNAMIC_CHECK'') Or (C = ''CX_NO_CHECK'') Then');
    AbOut(sHelp, '    AbCx := True');
    AbOut(sHelp, '  Else If E = C Then AbCx := True');
    AbOut(sHelp, '  Else If (Copy(E, 1, 3) <> ''CX_'') And (Copy(C, 1, 6) = ''CX_SY_'') Then AbCx := True');
    AbOut(sHelp, '  Else AbCx := False;');
    AbOut(sHelp, 'End;');
  End
  Else If N = 'GUIDOWN' Then
  Begin
    AbOut(sHelp, '{ GUI_DOWNLOAD : ecrit les lignes d''une table dans un fichier texte }');
    AbOut(sHelp, 'Procedure AbGuiDownload(Fn : String; Var T : Table Of String);');
    AbOut(sHelp, 'Var F : Text; S : String;');
    AbOut(sHelp, 'Begin');
    AbOut(sHelp, '  Assign(F, Fn);');
    AbOut(sHelp, '  Rewrite(F);');
    AbOut(sHelp, '  If IOResult <> 0 Then Begin Sys.SubRC := 1; Exit; End;');
    AbOut(sHelp, '  Loop At T Into S;');
    AbOut(sHelp, '    WriteLn(F, S);');
    AbOut(sHelp, '  EndLoop;');
    AbOut(sHelp, '  Close(F);');
    AbOut(sHelp, '  Sys.SubRC := 0;');
    AbOut(sHelp, 'End;');
  End
  Else If N = 'GUIUP' Then
  Begin
    AbOut(sHelp, '{ GUI_UPLOAD : lit un fichier texte dans une table }');
    AbOut(sHelp, 'Procedure AbGuiUpload(Fn : String; Var T : Table Of String);');
    AbOut(sHelp, 'Var F : Text; S : String;');
    AbOut(sHelp, 'Begin');
    AbOut(sHelp, '  Assign(F, Fn);');
    AbOut(sHelp, '  Reset(F);');
    AbOut(sHelp, '  If IOResult <> 0 Then Begin Sys.SubRC := 1; Exit; End;');
    AbOut(sHelp, '  Clear T;');
    AbOut(sHelp, '  While Not Eof(F) Do');
    AbOut(sHelp, '  Begin');
    AbOut(sHelp, '    ReadLn(F, S);');
    AbOut(sHelp, '    Append S To T;');
    AbOut(sHelp, '  End;');
    AbOut(sHelp, '  Close(F);');
    AbOut(sHelp, '  Sys.SubRC := 0;');
    AbOut(sHelp, 'End;');
  End
  Else If N = 'TRANSLATE' Then
  Begin
    AbOut(sHelp, '{ TRANSLATE s USING ''aAbB'' : remplace a par A, b par B... }');
    AbOut(sHelp, 'Function AbTranslate(S, R : String) : String;');
    AbOut(sHelp, 'Var I, K : LongInt;');
    AbOut(sHelp, 'Begin');
    AbOut(sHelp, '  For I := 1 To Length(S) Do');
    AbOut(sHelp, '  Begin');
    AbOut(sHelp, '    K := 1;');
    AbOut(sHelp, '    While K < Length(R) Do');
    AbOut(sHelp, '    Begin');
    AbOut(sHelp, '      If S[I] = R[K] Then Begin S[I] := R[K + 1]; Break; End;');
    AbOut(sHelp, '      K := K + 2;');
    AbOut(sHelp, '    End;');
    AbOut(sHelp, '  End;');
    AbOut(sHelp, '  AbTranslate := S;');
    AbOut(sHelp, 'End;');
  End
  Else If N = 'NUMSTR' Then
  Begin
    AbOut(sHelp, '{ valeur numerique d''une chaine (0 si invalide) }');
    AbOut(sHelp, 'Function AbNum(S : String) : Double;');
    AbOut(sHelp, 'Var R : Double; E : Integer;');
    AbOut(sHelp, 'Begin');
    AbOut(sHelp, '  S := Trim(S);');
    AbOut(sHelp, '  Val(S, R, E);');
    AbOut(sHelp, '  If E <> 0 Then R := 0;');
    AbOut(sHelp, '  AbNum := R;');
    AbOut(sHelp, 'End;');
  End;
End;

{ ---------- expressions ---------- }
Function AbExpr(A, B : LongInt; Var V : Byte) : String; Forward;
Function AbCond(A, B : LongInt) : String; Forward;
Function AbTabRef(I : LongInt) : String; Forward;

{ fin d'un operande simple (lexeme ou groupe entre parentheses ou appel f( ... )) }
Function AbOperandEnd(I : LongInt) : LongInt;
Var D : LongInt;
Begin
  If AbIsSy(I, '(') Or ((AbTK(I) = akId) And AbIsSy(I + 1, '(') And Not AbT^[AbTN(I + 1)].Sp) Then
  Begin
    If AbTK(I) = akId Then Inc(I);
    D := 0;
    Repeat
      If AbIsSy(I, '(') Then Inc(D) Else If AbIsSy(I, ')') Then Dec(D);
      Inc(I);
    Until (D = 0) Or (I >= AbQE);
    AbOperandEnd := I;
  End
  Else If AbIsSy(I, '-') Or AbIsSy(I, '+') Then AbOperandEnd := AbOperandEnd(I + 1)
  Else AbOperandEnd := I + 1;
End;

{ conversion en chaine selon le genre }
Function AbToStr(E : String; V : Byte) : String;
Begin
  Case V Of
    avInt : AbToStr := 'IntStr(' + E + ')';
    avDec : AbToStr := 'DecStr(' + E + ', 2)';
    avFloat : Begin AbHelper('FLOAT'); AbToStr := 'AbFloatStr(' + E + ')'; End;
    avDate : AbToStr := 'DateStr(' + E + ')';
    avTime : AbToStr := 'TimeStr(' + E + ')';
    avBool : Begin AbHelper('BOOL'); AbToStr := 'AbBoolStr(' + E + ')'; End;
  Else
    AbToStr := E;
  End;
End;

{ gabarit |texte (expr) texte| }
Function AbTemplate(S : String) : String;
Var R, Lit, Ex : String; I, D, J, SaveQ, SaveQE, K, BaseNT, BaseST : LongInt; V : Byte;
Begin
  R := ''; Lit := ''; I := 1;
  While I <= Length(S) Do
  Begin
    If (S[I] = '\') And (I < Length(S)) Then
    Begin
      If S[I + 1] = 'n' Then Lit := Lit + ' ' Else Lit := Lit + S[I + 1];
      I := I + 2; Continue;
    End;
    If S[I] = '{' Then
    Begin
      D := 1; J := I + 1;
      While (J <= Length(S)) And (D > 0) Do
      Begin
        If S[J] = '{' Then Inc(D) Else If S[J] = '}' Then Dec(D);
        If D > 0 Then Inc(J);
      End;
      Ex := Copy(S, I + 1, J - I - 1);
      { options de mise en forme (WIDTH = ..., ALIGN = ...) ignorees }
      K := Pos(' WIDTH', AbUp(Ex)); If K > 0 Then Ex := Copy(Ex, 1, K - 1);
      K := Pos(' ALIGN', AbUp(Ex)); If K > 0 Then Ex := Copy(Ex, 1, K - 1);
      K := Pos(' DECIMALS', AbUp(Ex)); If K > 0 Then Ex := Copy(Ex, 1, K - 1);
      If Lit <> '' Then Begin If R <> '' Then R := R + ' + '; R := R + AbQuote(Lit); Lit := ''; End;
      { lexemes temporaires de l'expression, traduits comme une instruction }
      BaseNT := AbNT; BaseST := AbNStT;
      AbLexLine(Ex, AbCurLn);
      SaveQ := AbQ; SaveQE := AbQE;
      For K := BaseNT + 1 To AbNT Do AbAddStT(K);
      AbQ := BaseST + 1; AbQE := AbNStT + 1;
      Ex := AbToStr(AbExpr(AbQ, AbQE, V), V);
      AbQ := SaveQ; AbQE := SaveQE;
      For K := BaseNT + 1 To AbNT Do Begin AbFreeStr(AbT^[K].S); AbFreeStr(AbT^[K].Off); AbFreeStr(AbT^[K].Len); End;
      AbNT := BaseNT; AbNStT := BaseST;
      If R <> '' Then R := R + ' + ';
      R := R + Ex;
      I := J + 1;
      Continue;
    End;
    Lit := Lit + S[I];
    Inc(I);
  End;
  If (Lit <> '') Or (R = '') Then Begin If R <> '' Then R := R + ' + '; R := R + AbQuote(Lit); End;
  AbTemplate := R;
End;

{ fonctions predefinies d'ABAP }
Function AbFunc(U : String; Args : String; Var V : Byte) : String;
Begin
  V := avUnk;
  If (U = 'STRLEN') Or (U = 'NUMOFCHAR') Then Begin V := avInt; AbFunc := 'Length(' + Args + ')'; End
  Else If U = 'LINES' Then Begin V := avInt; AbFunc := 'Lines(' + Args + ')'; End
  Else If U = 'ABS' Then AbFunc := 'Abs(' + Args + ')'
  Else If U = 'SQRT' Then Begin V := avFloat; AbFunc := 'Sqrt(' + Args + ')'; End
  Else If U = 'SIN' Then Begin V := avFloat; AbFunc := 'Sin(' + Args + ')'; End
  Else If U = 'COS' Then Begin V := avFloat; AbFunc := 'Cos(' + Args + ')'; End
  Else If U = 'EXP' Then Begin V := avFloat; AbFunc := 'Exp(' + Args + ')'; End
  Else If U = 'LOG' Then Begin V := avFloat; AbFunc := 'Ln(' + Args + ')'; End
  Else If U = 'LOG10' Then Begin V := avFloat; AbFunc := '(Ln(' + Args + ') / Ln(10))'; End
  Else If U = 'TRUNC' Then Begin V := avInt; AbFunc := 'Trunc(' + Args + ')'; End
  Else If U = 'FRAC' Then Begin V := avFloat; AbFunc := 'Frac(' + Args + ')'; End
  Else If U = 'CEIL' Then Begin V := avInt; AbHelper('CEIL'); AbFunc := 'AbCeil(' + Args + ')'; End
  Else If U = 'FLOOR' Then Begin V := avInt; AbHelper('CEIL'); AbFunc := 'AbFloor(' + Args + ')'; End
  Else If U = 'SIGN' Then Begin V := avInt; AbFunc := 'Ord(' + Args + ' > 0) - Ord(' + Args + ' < 0)'; End
  Else If U = 'TO_UPPER' Then Begin V := avStr; AbFunc := 'Upper(' + Args + ')'; End
  Else If U = 'TO_LOWER' Then Begin V := avStr; AbFunc := 'Lower(' + Args + ')'; End
  Else If U = 'CONDENSE' Then Begin V := avStr; AbHelper('CONDENSE'); AbFunc := 'AbCondense(' + Args + ', False)'; End
  Else If U = 'STRLEN' Then AbFunc := 'Length(' + Args + ')'
  Else If (U = 'XSDBOOL') Or (U = 'BOOLC') Then Begin V := avBool; AbFunc := '(' + Args + ')'; End
  Else AbFunc := '';
End;

{ un operande : lexeme I (et suivants pour un appel) ; renvoie le texte, I avance }
Function AbOperand(Var I : LongInt; B : LongInt; Var V : Byte) : String;
Var N, E, D, K : LongInt; S, U, R, Args, Sep, Part : String; V2 : Byte;
Begin
  V := avUnk;
  N := AbTN(I);
  If N = 0 Then Begin AbOperand := ''; Inc(I); Exit; End;
  Case AbT^[N].K Of
    akNum :
      Begin
        V := avInt;
        AbOperand := AbT^[N].S^;
        Inc(I);
        Exit;
      End;
    akStr, akBStr :
      Begin
        V := avStr;
        S := AbT^[N].S^;
        { litteral numerique '1.5' : nombre }
        If (Length(S) > 0) And (((S[1] >= '0') And (S[1] <= '9')) Or (S[1] = '-')) Then
        Begin
          K := 1;
          If S[1] = '-' Then K := 2;
          While (K <= Length(S)) And (((S[K] >= '0') And (S[K] <= '9')) Or (S[K] = '.')) Do Inc(K);
          If (K > Length(S)) And (Pos('.', S) > 0) And (S <> '-') Then V := avFloat;
        End;
        If V = avFloat Then AbOperand := S Else AbOperand := AbQuote(S);
        Inc(I);
        Exit;
      End;
    akTpl :
      Begin
        V := avStr;
        AbOperand := '(' + AbTemplate(AbT^[N].S^) + ')';
        Inc(I);
        Exit;
      End;
    akSym :
      Begin
        S := AbT^[N].S^;
        If S = '(' Then
        Begin
          E := AbOperandEnd(I);
          AbOperand := '(' + AbExpr(I + 1, E - 1, V) + ')';
          I := E;
          Exit;
        End;
        If (S = '@') Then Begin Inc(I); AbOperand := AbOperand(I, B, V); Exit; End;
        Inc(I);
        AbOperand := S;
        Exit;
      End;
  End;
  { identificateur }
  S := AbT^[N].S^;
  U := AbUp(S);
  { appel de fonction f( args ) }
  If AbIsSy(I + 1, '(') And Not AbT^[AbTN(I + 1)].Sp Then
  Begin
    E := AbOperandEnd(I);
    { arguments : nom = valeur ignores (val = x) ; separes par des virgules }
    Args := ''; Sep := '';
    K := I + 2; D := 0;
    While K < E - 1 Do
    Begin
      If (AbTK(K) = akId) And AbIsSy(K + 1, '=') And ((AbTU(K) = 'VAL') Or (AbTU(K) = 'TABLE') Or (AbTU(K) = 'SUB') Or
         (AbTU(K) = 'DEL')) Then K := K + 2;
      D := K;
      While (D < E - 1) And Not AbIsSy(D, ',') Do
      Begin
        If AbIsSy(D, '(') Then D := AbOperandEnd(D) Else Inc(D);
      End;
      If (U = 'LINES') And (D = K + 1) And (AbTK(K) = akId) Then Part := AbTabRef(K) Else
      Part := AbExpr(K, D, V2);
      If Part <> '' Then Begin Args := Args + Sep + Part; Sep := ', '; End;
      K := D + 1;
    End;
    R := AbFunc(U, Args, V);
    If R = '' Then
    Begin
      R := AbPasPart(S) + '(' + Args + ')';
      AbWarn('fonction ou methode non convertie : ' + S);
    End;
    AbOperand := R;
    I := E;
    Exit;
  End;
  R := AbDesig(S, V);
  If (AbT^[N].Off <> Nil) Or (AbT^[N].Len <> Nil) Then
  Begin
    { acces x+off(len) : Copy }
    If AbT^[N].Off <> Nil Then Part := AbGet(AbT^[N].Off) Else Part := '0';
    If (Part <> '') And AbIsLetter(Part[1]) Then Part := AbDesig(Part, V2);
    If AbT^[N].Len <> Nil Then Args := AbGet(AbT^[N].Len) Else Args := '255';
    If Args = '*' Then Args := '255';
    If (Args <> '') And AbIsLetter(Args[1]) Then Args := AbDesig(Args, V2);
    R := 'Copy(' + R + ', ' + Part + ' + 1, ' + Args + ')';
    V := avStr;
  End;
  AbOperand := R;
  Inc(I);
End;

{ expression arithmetique ou de chaine [A, B) }
Function AbExpr(A, B : LongInt; Var V : Byte) : String;
Var I, J : LongInt; R, X, Y, U, S : String; V1, V2 : Byte; StrCat : Boolean;
Begin
  R := ''; V := avUnk; I := A; StrCat := False;
  While I < B Do
  Begin
    U := AbTU(I);
    If AbTK(I) = akSym Then
    Begin
      S := AbTS(I);
      If (S = '&&') Or (S = '&') Then
      Begin
        R := R + ' + '; StrCat := True; Inc(I); Continue;
      End;
      If S = '**' Then
      Begin
        { puissance : operande precedent ** operande suivant }
        Inc(I);
        Y := AbOperand(I, B, V2);
        { R se termine par l'operande gauche : on le reprend tel quel }
        J := Length(R);
        X := R;
        R := '';
        AbHelper('POW');
        R := 'AbPow(' + X + ', ' + Y + ')';
        V := avFloat;
        Continue;
      End;
      If (S = '+') Or (S = '-') Or (S = '*') Or (S = '/') Then
      Begin
        R := R + ' ' + S + ' ';
        If (S = '/') And (V = avInt) Then V := avFloat;
        Inc(I); Continue;
      End;
      If (S = ')') Or (S = ',') Then Begin Inc(I); Continue; End;
    End;
    If U = 'DIV' Then Begin R := R + ' Div '; Inc(I); Continue; End;
    If U = 'MOD' Then Begin R := R + ' Mod '; Inc(I); Continue; End;
    If (U = 'BIT-AND') Or (U = 'BIT-OR') Or (U = 'BIT-XOR') Then
    Begin
      R := R + ' ' + Copy(U, 5, 3) + ' '; Inc(I); Continue;
    End;
    If (U = 'EXACT') Or (U = 'CONV') Or (U = 'CORRESPONDING') Or (U = 'VALUE') Or (U = 'NEW') Or (U = 'REF') Or
       (U = 'COND') Or (U = 'SWITCH') Or (U = 'REDUCE') Or (U = 'FILTER') Or (U = 'CAST') Then
    Begin
      { expressions constructeurs : CONV type( x ) -> x }
      If (U = 'CONV') Or (U = 'EXACT') Or (U = 'CAST') Then
      Begin
        Inc(I);
        If (AbTK(I) = akId) Or AbIsSy(I, '#') Then
        Begin
          If AbIsSy(I + 1, '(') Then
          Begin
            J := AbOperandEnd(I);
            R := R + '(' + AbExpr(I + 2, J - 1, V1) + ')';
            V := V1;
            I := J;
            Continue;
          End;
        End;
      End;
      AbWarn('expression constructeur non convertie : ' + U);
    End;
    X := AbOperand(I, B, V1);
    If V = avUnk Then V := V1
    Else If (V = avInt) And ((V1 = avFloat) Or (V1 = avDec)) Then V := V1;
    If (V1 = avStr) And (R <> '') Then StrCat := True;
    R := R + X;
  End;
  If StrCat Then V := avStr;
  AbExpr := R;
End;

{ genre d'une expression (premier operande) }
Function AbKindOf(A, B : LongInt) : Byte;
Var V : Byte; S : String;
Begin
  S := AbExpr(A, B, V);
  AbKindOf := V;
End;

{ ---------- conditions ---------- }
Function AbRelOp(I : LongInt) : String;
Var U, S : String;
Begin
  AbRelOp := '';
  U := AbTU(I);
  If AbTK(I) = akSym Then
  Begin
    S := AbTS(I);
    If (S = '=') Or (S = '<>') Or (S = '<') Or (S = '>') Or (S = '<=') Or (S = '>=') Then AbRelOp := S;
    Exit;
  End;
  If U = 'EQ' Then AbRelOp := '='
  Else If U = 'NE' Then AbRelOp := '<>'
  Else If U = 'LT' Then AbRelOp := '<'
  Else If U = 'GT' Then AbRelOp := '>'
  Else If U = 'LE' Then AbRelOp := '<='
  Else If U = 'GE' Then AbRelOp := '>='
  Else If (U = 'CO') Or (U = 'CN') Or (U = 'CA') Or (U = 'NA') Or (U = 'CS') Or (U = 'NS') Or (U = 'CP') Or (U = 'NP') Then
    AbRelOp := U
  Else If (U = 'IS') Or (U = 'IN') Or (U = 'BETWEEN') Then AbRelOp := U
  Else If (U = 'NOT') And ((AbTU(I + 1) = 'IN') Or (AbTU(I + 1) = 'BETWEEN')) Then AbRelOp := 'NOT';
End;

{ valeur initiale du genre V, pour IS INITIAL }
Function AbInitialTest(E : String; V : Byte; Neg : Boolean) : String;
Var Op : String;
Begin
  If Neg Then Op := ' <> ' Else Op := ' = ';
  Case V Of
    avInt, avFloat, avDec, avDate, avTime : AbInitialTest := '(' + E + Op + '0)';
    avBool : If Neg Then AbInitialTest := E Else AbInitialTest := '(Not ' + E + ')';
    avTab : AbInitialTest := '(Lines(' + E + ')' + Op + '0)';
    avPtr : AbInitialTest := '(' + E + Op + 'Nil)';
  Else
    AbInitialTest := '(' + E + Op + ''''')';
  End;
End;

{ comparaison simple [A, B) }
Function AbCompare(A, B : LongInt) : String;
Var I, D, J, K : LongInt; Op, L, R, R2 : String; VL, VR : Byte; Neg : Boolean;
Begin
  { operateur au niveau 0 }
  I := A; D := 0; Op := '';
  While I < B Do
  Begin
    If AbIsSy(I, '(') Then Inc(D) Else If AbIsSy(I, ')') Then Dec(D)
    Else If D = 0 Then
    Begin
      Op := AbRelOp(I);
      If Op <> '' Then Break;
    End;
    Inc(I);
  End;
  If Op = '' Then
  Begin
    { predicat seul : fonction booleenne ou variable }
    AbCompare := AbExpr(A, B, VL);
    Exit;
  End;
  L := AbExpr(A, I, VL);
  Neg := False;
  If Op = 'NOT' Then Begin Neg := True; Inc(I); Op := AbTU(I); End;
  If Op = 'IS' Then
  Begin
    J := I + 1;
    If AbIsW(J, 'NOT') Then Begin Neg := Not Neg; Inc(J); End;
    If AbIsW(J, 'INITIAL') Then AbCompare := AbInitialTest(L, VL, Neg)
    Else If AbIsW(J, 'ASSIGNED') Then
    Begin
      If Neg Then AbCompare := '(Not Assigned(' + L + '))' Else AbCompare := 'Assigned(' + L + ')';
    End
    Else If AbIsW(J, 'BOUND') Then
    Begin
      If Neg Then AbCompare := '(' + L + ' = Nil)' Else AbCompare := '(' + L + ' <> Nil)';
    End
    Else If AbIsW(J, 'SUPPLIED') Or AbIsW(J, 'REQUESTED') Then
    Begin
      If Neg Then AbCompare := 'False' Else AbCompare := 'True';
    End
    Else
    Begin
      AbWarn('predicat IS non converti : ' + AbTS(J));
      AbCompare := 'True';
    End;
    Exit;
  End;
  If Op = 'IN' Then
  Begin
    R := AbExpr(I + 1, B, VR);
    If Neg Then AbCompare := '(Not (' + L + ' In ' + R + '))' Else AbCompare := '(' + L + ' In ' + R + ')';
    Exit;
  End;
  If Op = 'BETWEEN' Then
  Begin
    K := AbFindW(I + 1, 'AND');
    If K = 0 Then K := B;
    R := AbExpr(I + 1, K, VR);
    R2 := AbExpr(K + 1, B, VR);
    If Neg Then AbCompare := '((' + L + ' < ' + R + ') Or (' + L + ' > ' + R2 + '))'
    Else AbCompare := '((' + L + ' >= ' + R + ') And (' + L + ' <= ' + R2 + '))';
    Exit;
  End;
  R := AbExpr(I + 1, B, VR);
  If Length(Op) = 2 Then
    If (Op[1] >= 'A') And (Op[1] <= 'Z') Then
    Begin
      AbHelper('CMP');
      AbCompare := 'AbCmp(' + L + ', ' + AbQuote(Op) + ', ' + R + ')';
      Exit;
    End;
  { booleen compare a 'X' ou a '' }
  If (VL = avBool) And (R = '''X''') Then R := 'True';
  If (VL = avBool) And (R = '''''') Then R := 'False';
  If (VR = avBool) And (L = '''X''') Then L := 'True';
  AbCompare := '(' + L + ' ' + Op + ' ' + R + ')';
End;

{ condition [A, B) : OR, AND, NOT, parentheses }
Function AbCondOr(A, B : LongInt) : String; Forward;

Function AbCondFactor(A, B : LongInt) : String;
Var D, I : LongInt; Grp : Boolean;
Begin
  If AbIsW(A, 'NOT') And Not ((AbTU(A + 1) = 'IN') Or (AbTU(A + 1) = 'BETWEEN')) Then
  Begin
    AbCondFactor := '(Not ' + AbCondFactor(A + 1, B) + ')';
    Exit;
  End;
  { ( condition ) : groupe si les parentheses couvrent tout et contiennent un operateur de comparaison }
  If AbIsSy(A, '(') And (AbOperandEnd(A) = B) Then
  Begin
    Grp := False; D := 0;
    For I := A + 1 To B - 2 Do
    Begin
      If AbIsSy(I, '(') Then Inc(D) Else If AbIsSy(I, ')') Then Dec(D)
      Else If (D = 0) And ((AbRelOp(I) <> '') Or AbIsW(I, 'AND') Or AbIsW(I, 'OR')) Then Grp := True;
    End;
    If Grp Then Begin AbCondFactor := '(' + AbCondOr(A + 1, B - 1) + ')'; Exit; End;
  End;
  AbCondFactor := AbCompare(A, B);
End;

Function AbCondAnd(A, B : LongInt) : String;
Var I, D, S : LongInt; R : String; Btw : Boolean;
Begin
  R := ''; S := A; D := 0; I := A; Btw := False;
  While I < B Do
  Begin
    If AbIsSy(I, '(') Then Inc(D) Else If AbIsSy(I, ')') Then Dec(D)
    Else If (D = 0) And AbIsW(I, 'BETWEEN') Then Btw := True
    Else If (D = 0) And AbIsW(I, 'AND') Then
    Begin
      If Btw Then Btw := False  { AND de BETWEEN a AND b }
      Else
      Begin
        If R <> '' Then R := R + ' And ';
        R := R + AbCondFactor(S, I);
        S := I + 1;
      End;
    End;
    Inc(I);
  End;
  If R <> '' Then R := R + ' And ';
  AbCondAnd := R + AbCondFactor(S, B);
End;

Function AbCondOr(A, B : LongInt) : String;
Var I, D, S : LongInt; R : String;
Begin
  R := ''; S := A; D := 0; I := A;
  While I < B Do
  Begin
    If AbIsSy(I, '(') Then Inc(D) Else If AbIsSy(I, ')') Then Dec(D)
    Else If (D = 0) And AbIsW(I, 'OR') Then
    Begin
      If R <> '' Then R := R + ' Or ';
      R := R + AbCondAnd(S, I);
      S := I + 1;
    End;
    Inc(I);
  End;
  If R <> '' Then R := R + ' Or ';
  AbCondOr := R + AbCondAnd(S, B);
End;

Function AbCond(A, B : LongInt) : String;
Begin
  If A >= B Then AbCond := 'True' Else AbCond := AbCondOr(A, B);
End;

{ ---------- types ---------- }
Var
  AbCUsed : Array[1..255] Of Boolean;
  AbPUsed : Array[0..14] Of Boolean;
  AbForms : Array[1..200] Of String[40];   { routines FORM appelees ou definies }
  AbFormTy : Array[1..200] Of AbPStr;      { types des arguments vus a l'appel, separes par | }
  AbFormDef : Array[1..200] Of Boolean;
  AbNForm : LongInt;
  AbDs : Array[1..16] Of String[80];       { OPEN DATASET : texte du nom du fichier }
  AbNDs : LongInt;
  AbLoopDepth : LongInt;                   { boucles ouvertes dans la routine (EXIT, CHECK) }
  AbSymMark : LongInt;
  AbSkipTo : String[40];                   { CLASS, METHOD, DEFINE... : mot qui termine le bloc saute }
  AbStIdx : LongInt;
  AbRecName : Array[1..8] Of String[40];
  AbNWa : LongInt;                         { variables de travail AbWa1.. }
  AbWaTy : Array[1..20] Of String[60];
  AbUseRc, AbUseS : Boolean;
  AbFmHdrOpen : Boolean;
  AbEvLoop : LongInt;

Function AbCType(N : LongInt) : String;
Begin
  If N < 1 Then N := 1;
  If N > 255 Then N := 255;
  If Not AbCUsed[N] Then
  Begin
    AbCUsed[N] := True;
    AbOut(sTypeC, '  AbC' + AbIStr(N) + ' = String[' + AbIStr(N) + '];');
  End;
  AbCType := 'AbC' + AbIStr(N);
End;

Function AbPType(D : LongInt) : String;
Begin
  If D < 0 Then D := 0;
  If D > 14 Then D := 14;
  If Not AbPUsed[D] Then
  Begin
    AbPUsed[D] := True;
    AbOut(sTypeC, '  AbP' + AbIStr(D) + ' = Decimal[15, ' + AbIStr(D) + '];');
  End;
  AbPType := 'AbP' + AbIStr(D);
End;

Function AbTyOfV(V : Byte) : String;
Begin
  Case V Of
    avInt : AbTyOfV := 'LongInt';
    avFloat : AbTyOfV := 'Double';
    avDec : AbTyOfV := AbPType(2);
    avDate : AbTyOfV := 'Date';
    avTime : AbTyOfV := 'Time';
    avBool : AbTyOfV := 'Boolean';
    avPtr : AbTyOfV := 'Pointer';
    avCursor : AbTyOfV := 'Cursor';
  Else
    AbTyOfV := 'String';
  End;
End;

{ genre d'un texte de type produit par le convertisseur }
Procedure AbTyInfo(Ty : String; Var V : Byte; Var Rc, El : LongInt; Var ElV : Byte; Var ElTy : String);
Var U, E, Ety2 : String; Sy, P, Rc2, El2 : LongInt; V2, ElV2 : Byte;
Begin
  V := avUnk; Rc := 0; El := 0; ElV := avUnk; ElTy := '';
  U := AbUp(Ty);
  P := Pos('TABLE OF ', U);
  If P > 0 Then
  Begin
    V := avTab;
    E := Copy(Ty, P + 9, 255);
    P := Pos(' WITH ', AbUp(E));
    If P > 0 Then E := Copy(E, 1, P - 1);
    ElTy := E;
    AbTyInfo(E, V2, Rc2, El2, ElV2, Ety2);
    ElV := V2; El := Rc2;
    Exit;
  End;
  If (U = 'LONGINT') Or (U = 'INTEGER') Then V := avInt
  Else If U = 'DOUBLE' Then V := avFloat
  Else If (Copy(U, 1, 3) = 'ABP') And (Length(U) > 3) And (U[4] >= '0') And (U[4] <= '9') Then V := avDec
  Else If (Copy(U, 1, 3) = 'ABC') And (Length(U) > 3) And (U[4] >= '0') And (U[4] <= '9') Then V := avStr
  Else If Copy(U, 1, 6) = 'STRING' Then V := avStr
  Else If U = 'DATE' Then V := avDate
  Else If U = 'TIME' Then V := avTime
  Else If U = 'BOOLEAN' Then V := avBool
  Else If U = 'POINTER' Then V := avPtr
  Else If U = 'CURSOR' Then V := avCursor
  Else
  Begin
    For Sy := AbNSy DownTo 1 Do
      If (AbSy^[Sy].Kind = 2) And (AbUp(AbSy^[Sy].Pas) = U) Then
      Begin
        V := AbSy^[Sy].V; Rc := AbSy^[Sy].Rec; El := AbSy^[Sy].Elem; ElV := AbSy^[Sy].ElemV;
        ElTy := AbGet(AbSy^[Sy].ElemTy);
        Exit;
      End;
  End;
End;

{ type nomme aux lexemes I.. (sans TYPE) ; I avance }
Function AbTypeName(Var I : LongInt; Len : String; Var V : Byte; Var Rc, El : LongInt; Var ElV : Byte;
                    Var ElTy : String; Var Dc : LongInt) : String;
Var U, T, K, Kind, Keys : String; Sy, Decs, LenN, E : LongInt; V2 : Byte; Rc2, El2, Dc2 : LongInt; ElTy2 : String;
    ElV2 : Byte;
Begin
  V := avUnk; Rc := 0; El := 0; ElV := avUnk; ElTy := ''; Dc := 0;
  AbTypeName := 'String';
  U := AbTU(I);
  If (U = 'REF') And AbIsW(I + 1, 'TO') Then
  Begin
    I := I + 3; V := avPtr; AbTypeName := 'Pointer';
    Exit;
  End;
  Kind := '';
  If (U = 'STANDARD') Or (U = 'SORTED') Or (U = 'HASHED') Or (U = 'ANY') Or (U = 'INDEX') Then
  Begin
    If U = 'SORTED' Then Kind := 'Sorted ' Else If U = 'HASHED' Then Kind := 'Hashed ';
    If (AbTU(I + 1) = 'TABLE') Or (AbTU(I + 1) = 'RANGE') Then Begin Inc(I); U := AbTU(I); End;
  End;
  If ((U = 'TABLE') Or (U = 'RANGE')) And (AbIsW(I + 1, 'OF') Or (I + 1 >= AbQE) Or AbIsW(I + 1, 'WITH')) Then
  Begin
    Inc(I);
    If AbIsW(I, 'OF') Then Inc(I);
    If U = 'RANGE' Then AbWarn('RANGE OF converti en table de valeurs');
    V2 := avStr; Rc2 := 0; Dc2 := 0; T := 'String';
    If (AbTK(I) = akId) And Not AbIsW(I, 'WITH') Then
    Begin
      Sy := AbFindSym(AbUp(AbTS(I)));
      If (Sy > 0) And (AbSy^[Sy].Kind <> 2) And (AbSy^[Sy].Kind <> 8) Then
      Begin
        T := AbGet(AbSy^[Sy].Ty); V2 := AbSy^[Sy].V; Rc2 := AbSy^[Sy].Rec; Dc2 := AbSy^[Sy].Dec;
        Inc(I);
      End
      Else
      Begin
        T := AbTypeName(I, '', V2, Rc2, El2, ElV2, ElTy2, Dc2);
        If T = 'AbC1' Then T := 'String';
      End;
    End;
    El := Rc2; ElV := V2; ElTy := T;
    Keys := '';
    While (I < AbQE) And AbIsW(I, 'WITH') And Not AbIsW(I + 1, 'HEADER') Do
    Begin
      Inc(I);
      If AbIsW(I, 'UNIQUE') Then Begin Keys := 'Unique '; Inc(I); End;
      If AbIsW(I, 'NON-UNIQUE') Then Inc(I);
      If AbIsW(I, 'EMPTY') Or AbIsW(I, 'DEFAULT') Then
      Begin
        Inc(I); If AbIsW(I, 'KEY') Then Inc(I);
        Keys := '';
        Continue;
      End;
      If AbIsW(I, 'KEY') Then
      Begin
        Inc(I);
        If AbIsW(I, 'PRIMARY_KEY') Then Begin Inc(I); If AbIsW(I, 'COMPONENTS') Then Inc(I); End;
        K := '';
        While (AbTK(I) = akId) And Not AbIsW(I, 'WITH') And Not AbIsW(I, 'INITIAL') And Not AbIsW(I, 'VALUE') And
              Not AbIsW(I, 'OCCURS') And Not AbIsW(I, 'READ-ONLY') Do
        Begin
          If Not AbIsW(I, 'TABLE_LINE') And (V2 = avRec) Then
          Begin
            If K <> '' Then K := K + ', ';
            K := K + AbPasPart(AbTS(I));
          End;
          Inc(I);
        End;
        If K <> '' Then Keys := ' With ' + Keys + 'Key ' + K Else Keys := '';
        Continue;
      End;
    End;
    If AbIsW(I, 'INITIAL') And AbIsW(I + 1, 'SIZE') Then I := I + 3;
    If Copy(Keys, 1, 1) <> ' ' Then Keys := '';
    If (Kind <> '') And (Keys = '') Then Kind := '';
    V := avTab;
    AbTypeName := Kind + 'Table Of ' + T + Keys;
    Exit;
  End;
  Inc(I);
  Decs := -1; LenN := 0;
  If Len <> '' Then Val(Len, LenN, E);
  While (I < AbQE) And (AbIsW(I, 'LENGTH') Or AbIsW(I, 'DECIMALS')) Do
  Begin
    If AbIsW(I, 'LENGTH') Then Begin Val(AbTS(I + 1), LenN, E); I := I + 2; End
    Else Begin Val(AbTS(I + 1), Decs, E); I := I + 2; End;
  End;
  If (U = 'I') Or (U = 'INT4') Or (U = 'INT2') Or (U = 'INT1') Or (U = 'INT8') Or (U = 'B') Or (U = 'S') Or
     (U = 'INT') Or (U = 'INTEGER') Or (U = 'SYTABIX') Or (U = 'SY-TABIX') Or (U = 'SY-INDEX') Or
     (U = 'SY-SUBRC') Or (U = 'SY-DBCNT') Or (U = 'SYST_TABIX') Or (U = 'SYSUBRC') Then
  Begin V := avInt; AbTypeName := 'LongInt'; End
  Else If (U = 'F') Or (U = 'DECFLOAT16') Or (U = 'DECFLOAT34') Or (U = 'FLTP') Then
  Begin V := avFloat; AbTypeName := 'Double'; End
  Else If (U = 'P') Or (U = 'DEC') Or (U = 'CURR') Or (U = 'QUAN') Or (U = 'WERTV8') Or (U = 'NETPR') Then
  Begin
    V := avDec;
    If Decs < 0 Then
    Begin
      If (U = 'CURR') Or (U = 'WERTV8') Or (U = 'NETPR') Then Decs := 2 Else If U = 'QUAN' Then Decs := 3 Else Decs := 0;
    End;
    Dc := Decs;
    AbTypeName := AbPType(Decs);
  End
  Else If (U = 'C') Or (U = 'N') Or (U = 'CHAR') Or (U = 'NUMC') Then
  Begin
    V := avStr;
    If LenN <= 0 Then LenN := 1;
    AbTypeName := AbCType(LenN);
  End
  Else If (U = 'STRING') Or (U = 'XSTRING') Or (U = 'X') Or (U = 'SSTRING') Or (U = 'CLIKE') Or (U = 'CSEQUENCE') Or
          (U = 'SIMPLE') Or (U = 'ANY') Or (U = 'DATA') Or (U = 'CHAR255') Or (U = 'TEXT') Or (U = 'XSEQUENCE') Or
          (U = 'NUMERIC') Then
  Begin
    V := avStr; AbTypeName := 'String';
    If (U = 'ANY') Or (U = 'DATA') Or (U = 'SIMPLE') Or (U = 'NUMERIC') Then V := avUnk;
  End
  Else If (U = 'D') Or (U = 'DATS') Or (U = 'DATUM') Or (U = 'SY-DATUM') Or (U = 'SYDATUM') Then
  Begin V := avDate; AbTypeName := 'Date'; End
  Else If (U = 'T') Or (U = 'TIMS') Or (U = 'UZEIT') Or (U = 'SY-UZEIT') Or (U = 'SYUZEIT') Then
  Begin V := avTime; AbTypeName := 'Time'; End
  Else If (U = 'TIMESTAMP') Or (U = 'TIMESTAMPL') Or (U = 'UTCLONG') Then Begin V := avFloat; AbTypeName := 'Double'; End
  Else If (U = 'ABAP_BOOL') Or (U = 'BOOLEAN') Or (U = 'BOOLE_D') Or (U = 'FLAG') Or (U = 'XFELD') Or
          (U = 'ABAP_BOOLEAN') Then
  Begin V := avBool; AbTypeName := 'Boolean'; End
  Else If U = 'CURSOR' Then Begin V := avCursor; AbTypeName := 'Cursor'; End
  Else
  Begin
    Sy := AbFindSym(U);
    If (Sy > 0) And (AbSy^[Sy].Kind = 2) Then
    Begin
      V := AbSy^[Sy].V; Rc := AbSy^[Sy].Rec; El := AbSy^[Sy].Elem; ElV := AbSy^[Sy].ElemV;
      ElTy := AbGet(AbSy^[Sy].ElemTy); Dc := AbSy^[Sy].Dec;
      AbTypeName := AbSy^[Sy].Pas;
    End
    Else
    Begin
      V := avStr;
      AbTypeName := 'String';
      AbWarn('type du dictionnaire ABAP ' + AbTS(I - 1) + ' remplac'#130' par String');
    End;
  End;
End;

{ type d'un designateur (LIKE x, LIKE s-champ) }
Function AbLikeOf(S : String; Var V : Byte; Var Rc, El : LongInt; Var ElV : Byte; Var ElTy : String;
                  Var Dc : LongInt) : String;
Var U, Part, Ty : String; P, Sy, Fl : LongInt; X : String;
Begin
  V := avStr; Rc := 0; El := 0; ElV := avUnk; ElTy := ''; Dc := 0;
  AbLikeOf := 'String';
  U := AbUp(S);
  If (Copy(U, 1, 3) = 'SY-') Or (Copy(U, 1, 5) = 'SYST-') Then
  Begin
    X := AbDesig(S, V);
    AbLikeOf := AbTyOfV(V);
    If (V = avStr) Then AbLikeOf := 'String';
    Exit;
  End;
  If (Length(S) > 2) And (Copy(S, Length(S) - 1, 2) = '[]') Then Delete(S, Length(S) - 1, 2);
  P := 1;
  If (S <> '') And (S[1] = '<') Then P := Pos('>', S) + 1;
  While (P <= Length(S)) And (S[P] <> '-') And (S[P] <> '~') Do Inc(P);
  Part := Copy(S, 1, P - 1);
  Delete(S, 1, P);
  Sy := AbFindSym(AbUp(Part));
  If Sy = 0 Then
  Begin
    AbWarn('LIKE : ' + Part + ' inconnu (String)');
    Exit;
  End;
  Ty := AbGet(AbSy^[Sy].Ty); V := AbSy^[Sy].V; Rc := AbSy^[Sy].Rec; El := AbSy^[Sy].Elem; ElV := AbSy^[Sy].ElemV;
  ElTy := AbGet(AbSy^[Sy].ElemTy); Dc := AbSy^[Sy].Dec;
  If AbSy^[Sy].Hdr And (S <> '') Then Begin Ty := ElTy; V := ElV; Rc := El; El := 0; End;
  While S <> '' Do
  Begin
    P := 1;
    While (P <= Length(S)) And (S[P] <> '-') And (S[P] <> '~') Do Inc(P);
    Part := AbUp(Copy(S, 1, P - 1));
    Delete(S, 1, P);
    Fl := AbFindFld(Rc, Part);
    If Fl = 0 Then
    Begin
      AbWarn('LIKE : composant ' + Part + ' inconnu (String)');
      V := avStr; AbLikeOf := 'String';
      Exit;
    End;
    Ty := AbGet(AbFl^[Fl].Ty); V := AbFl^[Fl].V; Rc := AbFl^[Fl].Rec; El := 0;
  End;
  AbLikeOf := Ty;
End;

{ TYPE t / LIKE x / (rien : C de la longueur Len) }
Function AbTypeAt(Var I : LongInt; Len : String; Var V : Byte; Var Rc, El : LongInt; Var ElV : Byte;
                  Var ElTy : String; Var Dc : LongInt) : String;
Var Sy : LongInt; S : String;
Begin
  V := avUnk; Rc := 0; El := 0; ElV := avUnk; ElTy := ''; Dc := 0;
  If AbIsW(I, 'TYPE') Then
  Begin
    Inc(I);
    AbTypeAt := AbTypeName(I, Len, V, Rc, El, ElV, ElTy, Dc);
    Exit;
  End;
  If AbIsW(I, 'LIKE') Then
  Begin
    Inc(I);
    If AbIsW(I, 'LINE') And AbIsW(I + 1, 'OF') Then
    Begin
      I := I + 2;
      Sy := AbFindSym(AbUp(AbTS(I)));
      Inc(I);
      AbTypeAt := 'String'; V := avStr;
      If (Sy > 0) And (AbSy^[Sy].V = avTab) Then
      Begin
        V := AbSy^[Sy].ElemV; Rc := AbSy^[Sy].Elem; AbTypeAt := AbGet(AbSy^[Sy].ElemTy);
      End;
      Exit;
    End;
    If AbIsW(I, 'TABLE') Or AbIsW(I, 'STANDARD') Or AbIsW(I, 'SORTED') Or AbIsW(I, 'HASHED') Or AbIsW(I, 'RANGE') Or
       (AbIsW(I, 'REF') And AbIsW(I + 1, 'TO')) Then
    Begin
      AbTypeAt := AbTypeName(I, Len, V, Rc, El, ElV, ElTy, Dc);
      Exit;
    End;
    S := AbTS(I);
    Inc(I);
    AbTypeAt := AbLikeOf(S, V, Rc, El, ElV, ElTy, Dc);
    Exit;
  End;
  V := avStr;
  If Len = '' Then AbTypeAt := AbCType(1) Else
  Begin
    Val(Len, Sy, Rc);
    Rc := 0;
    AbTypeAt := AbCType(Sy);
  End;
End;

{ ---------- valeurs initiales ---------- }
Function AbIsDigits(S : String) : Boolean;
Var I : LongInt;
Begin
  AbIsDigits := S <> '';
  For I := 1 To Length(S) Do If (S[I] < '0') Or (S[I] > '9') Then AbIsDigits := False;
End;

{ valeur Pascal/4 des lexemes [A, B) pour une variable du genre V ; '' si aucune }
Function AbValue(A, B : LongInt; V : Byte) : String;
Var E, S : String; VE : Byte;
Begin
  AbValue := '';
  If A >= B Then Exit;
  If AbIsW(A, 'IS') And AbIsW(A + 1, 'INITIAL') Then Exit;
  S := '';
  If (AbTK(A) = akStr) Or (AbTK(A) = akBStr) Then S := AbTS(A);
  E := AbExpr(A, B, VE);
  Case V Of
    avBool :
      Begin
        If (S = 'X') Then E := 'True'
        Else If ((AbTK(A) = akStr) Or (AbTK(A) = akBStr)) Then E := 'False';
      End;
    avInt, avFloat, avDec :
      If (AbTK(A) = akStr) Or (AbTK(A) = akBStr) Then
      Begin
        If (S <> '') And (S <> '-') And ((S[1] = '-') Or (S[1] = '.') Or ((S[1] >= '0') And (S[1] <= '9'))) Then E := S
        Else E := '0';
        If (V = avInt) And (Pos('.', E) > 0) Then E := Copy(E, 1, Pos('.', E) - 1);
      End;
    avDate :
      Begin
        If (Length(S) = 8) And AbIsDigits(S) Then
        Begin
          E := Copy(S, 1, 4);
          While (Length(E) > 1) And (E[1] = '0') Do Delete(E, 1, 1);
          E := 'MakeDate(' + E + ', ';
          If S[5] = '0' Then E := E + S[6] Else E := E + Copy(S, 5, 2);
          E := E + ', ';
          If S[7] = '0' Then E := E + S[8] Else E := E + Copy(S, 7, 2);
          E := E + ')';
        End
        Else If (VE = avStr) Then E := '';
      End;
    avTime : If VE = avStr Then E := '';
    avStr : If (VE <> avStr) And (VE <> avUnk) Then E := AbToStr(E, VE);
  End;
  AbValue := E;
End;

{ conversion d'une expression du genre VE vers le genre VD (affectation) }
Function AbConv(E : String; VE, VD : Byte) : String;
Begin
  AbConv := E;
  Case VD Of
    avInt :
      If VE = avStr Then Begin AbHelper('NUMSTR'); AbConv := 'Round(AbNum(' + E + '))'; End
      Else If (VE = avFloat) Or (VE = avDec) Then AbConv := 'Round(' + E + ')'
      Else If VE = avBool Then AbConv := 'Ord(' + E + ')';
    avFloat, avDec :
      If VE = avStr Then Begin AbHelper('NUMSTR'); AbConv := 'AbNum(' + E + ')'; End;
    avStr :
      If (VE <> avStr) And (VE <> avUnk) And (VE <> avRec) And (VE <> avTab) Then AbConv := AbToStr(E, VE);
    avBool :
      If E = '''X''' Then AbConv := 'True'
      Else If (E = '''''') Or (E = ''' ''') Then AbConv := 'False'
      Else If VE = avStr Then AbConv := '(' + E + ' = ''X'')';
  End;
End;

{ ---------- declarations ---------- }
Procedure AbAddField(R : LongInt; Name : String; V : Byte; Ty : String; Rc : LongInt);
Begin
  If AbNFl >= AbMaxFld Then Exit;
  Inc(AbNFl);
  AbFl^[AbNFl].Name := AbUp(Name);
  AbFl^[AbNFl].Pas := AbPasPart(Name);
  AbFl^[AbNFl].V := V;
  AbFl^[AbNFl].Ty := AbNewStr(Ty);
  AbFl^[AbNFl].Rec := Rc;
  AbFl^[AbNFl].Owner := R;
End;

Procedure AbSetSym(Sy : LongInt; V : Byte; Rc, El : LongInt; ElV : Byte; ElTy : String; Dc : LongInt);
Begin
  If Sy = 0 Then Exit;
  AbSy^[Sy].V := V; AbSy^[Sy].Rec := Rc; AbSy^[Sy].Elem := El; AbSy^[Sy].ElemV := ElV;
  AbSy^[Sy].ElemTy := AbNewStr(ElTy); AbSy^[Sy].Dec := Dc;
End;

{ deja declare au meme niveau ? }
Function AbDeclared(Name : String) : Boolean;
Var Sy : LongInt;
Begin
  Sy := AbFindSym(AbUp(Name));
  AbDeclared := (Sy > 0) And (AbSy^[Sy].Local = AbInProc) And (AbSy^[Sy].Kind <> 7);
End;

{ declaration d'une variable (ou constante) : ligne Pascal/4 + symbole }
Procedure AbDeclVar(Name, Ty, Init : String; V : Byte; Rc, El : LongInt; ElV : Byte; ElTy : String; Dc : LongInt;
                    Kind : Byte; Hdr : Boolean);
Var Sy, Sec : LongInt; Pas, L : String;
Begin
  If AbDeclared(Name) Then Exit;
  Sy := AbAddSym(Name, Kind, V, Ty);
  AbSetSym(Sy, V, Rc, El, ElV, ElTy, Dc);
  Pas := AbSy^[Sy].Pas;
  If Kind = 3 Then
  Begin
    If (Init <> '') And (V <> avRec) And (V <> avTab) Then
    Begin
      AbOut(sConst, '  ' + Pas + ' = ' + Init + ';');
      Exit;
    End;
    AbSy^[Sy].Kind := 1;
  End;
  If Kind = 4 Then Sec := sVar Else Sec := AbVarSec;
  L := '  ' + Pas + ' : ' + Ty;
  If Init <> '' Then
  Begin
    If Length(L) + Length(Init) < 240 Then L := L + ' = ' + Init
    Else AbOut(sInit, '  ' + Pas + ' := ' + Init + ';');
  End;
  AbOut(Sec, L + ';');
  If Hdr Then
  Begin
    AbSy^[Sy].Hdr := True;
    AbOut(Sec, '  ' + Pas + '_W : ' + ElTy + ';');
  End;
End;

Procedure AbBeginRec(Kind : Byte; Name : String; Occ : Boolean);
Var D, Sy : LongInt; TN : String;
Begin
  If AbRecDepth >= 8 Then Exit;
  Inc(AbRecDepth);
  D := AbRecDepth;
  If (Kind = 1) And (D = 1) Then TN := Name Else TN := 'T_' + Name;
  Sy := AbAddSym(TN, 2, avRec, '');
  AbSy^[Sy].Rec := Sy;
  AbFreeStr(AbSy^[Sy].Ty);
  AbSy^[Sy].Ty := AbNewStr(AbSy^[Sy].Pas);
  AbRecSym[D] := Sy;
  AbRecKind[D] := Kind;
  AbRecTab[D] := Occ;
  AbRecName[D] := Name;
  AbRecSec[D] := sTmp + D;
  AbHead[sTmp + D] := 0; AbTail[sTmp + D] := 0;
End;

Procedure AbEndRec;
Var D, Sy, P : LongInt; TN : String;
Begin
  If AbRecDepth = 0 Then Exit;
  D := AbRecDepth;
  Sy := AbRecSym[D];
  TN := AbSy^[Sy].Pas;
  If AbHead[sTmp + D] = 0 Then AbOut(sTmp + D, '    AbVide : Byte;');
  AbOut(sType, '  ' + TN + ' = Record');
  AbMoveSec(sTmp + D, sType);
  AbOut(sType, '  End;');
  Dec(AbRecDepth);
  If AbRecDepth > 0 Then
  Begin
    P := AbRecSym[AbRecDepth];
    AbOut(AbRecSec[AbRecDepth], '    ' + AbPasPart(AbRecName[D]) + ' : ' + TN + ';');
    AbAddField(P, AbRecName[D], avRec, TN, Sy);
    Exit;
  End;
  If AbRecKind[D] = 1 Then Exit;
  If AbRecTab[D] Then
    AbDeclVar(AbRecName[D], 'Table Of ' + TN, '', avTab, 0, Sy, avRec, TN, 0, 1, True)
  Else
    AbDeclVar(AbRecName[D], TN, '', avRec, Sy, 0, avUnk, '', 0, 1, False);
End;

{ TYPES (1), DATA (2), CONSTANTS (3), STATICS (4) }
Procedure AbDecl(Kind : Byte);
Var I, VA, VB, Rc, El, Dc, Sy, F : LongInt; Name, Len, Ty, ElTy, Init : String; V, ElV : Byte; Hdr : Boolean;
Begin
  I := AbQ + 1;
  If I >= AbQE Then Exit;
  If AbIsW(I, 'BEGIN') And AbIsW(I + 1, 'OF') Then
  Begin
    If AbIsW(I + 2, 'COMMON') Then Begin AbUnsupported('DATA BEGIN OF COMMON PART'); Exit; End;
    AbBeginRec(Kind, AbTS(I + 2), (AbFindW(I + 3, 'OCCURS') > 0) Or (AbFindW(I + 3, 'HEADER') > 0));
    Exit;
  End;
  If AbIsW(I, 'END') And AbIsW(I + 1, 'OF') Then Begin AbEndRec; Exit; End;
  If (AbRecDepth > 0) And (AbIsW(I, 'INCLUDE')) Then
  Begin
    { INCLUDE TYPE t / INCLUDE STRUCTURE s : copie des champs }
    Sy := AbFindSym(AbUp(AbTS(I + 2)));
    If (Sy > 0) And (AbSy^[Sy].Rec > 0) Then
    Begin
      Rc := AbSy^[Sy].Rec;
      For F := 1 To AbNFl Do
        If AbFl^[F].Owner = Rc Then
        Begin
          AbOut(AbRecSec[AbRecDepth], '    ' + AbFl^[F].Pas + ' : ' + AbGet(AbFl^[F].Ty) + ';');
          AbAddField(AbRecSym[AbRecDepth], AbFl^[F].Name, AbFl^[F].V, AbGet(AbFl^[F].Ty), AbFl^[F].Rec);
        End;
    End
    Else AbWarn('INCLUDE : structure inconnue ' + AbTS(I + 2));
    Exit;
  End;
  Name := AbTS(I);
  If AbTK(I) <> akId Then Begin AbUnsupported(''); Exit; End;
  Len := AbGet(AbT^[AbTN(I)].Len);
  Inc(I);
  Ty := AbTypeAt(I, Len, V, Rc, El, ElV, ElTy, Dc);
  Hdr := False; VA := 0; VB := 0;
  While I < AbQE Do
  Begin
    If AbIsW(I, 'OCCURS') Then
    Begin
      I := I + 2;
      If V <> avTab Then
      Begin
        El := Rc; ElV := V; ElTy := Ty; Ty := 'Table Of ' + Ty; V := avTab; Rc := 0;
      End;
    End
    Else If AbIsW(I, 'WITH') And AbIsW(I + 1, 'HEADER') Then Begin Hdr := True; I := I + 3; End
    Else If AbIsW(I, 'VALUE') Then
    Begin
      VA := I + 1;
      VB := AbClauseEnd(VA, '|READ-ONLY|');
      I := VB;
    End
    Else Inc(I);
  End;
  Init := '';
  If VA > 0 Then Init := AbValue(VA, VB, V);
  If (Init = '') And (Kind = 3) And (VA > 0) Then
  Begin
    Case V Of
      avInt, avFloat, avDec : Init := '0';
      avBool : Init := 'False';
      avStr : Init := '''''';
    End;
  End;
  If AbRecDepth > 0 Then
  Begin
    AbOut(AbRecSec[AbRecDepth], '    ' + AbPasPart(Name) + ' : ' + Ty + ';');
    AbAddField(AbRecSym[AbRecDepth], Name, V, Ty, Rc);
    If (Init <> '') And (AbRecDepth = 1) And (AbRecKind[1] <> 1) And Not AbRecTab[1] Then
    Begin
      If AbInProc Then AbWarn('VALUE d''un champ local ignor'#130' : ' + Name)
      Else AbOut(sInit, '  ' + AbPasPart(AbRecName[1]) + '.' + AbPasPart(Name) + ' := ' + Init + ';');
    End;
    Exit;
  End;
  If Kind = 1 Then
  Begin
    If AbDeclared(Name) Then Exit;
    Sy := AbAddSym(Name, 2, V, Ty);
    AbSetSym(Sy, V, Rc, El, ElV, ElTy, Dc);
    AbFreeStr(AbSy^[Sy].Ty);
    AbSy^[Sy].Ty := AbNewStr(AbSy^[Sy].Pas);
    AbOut(sType, '  ' + AbSy^[Sy].Pas + ' = ' + Ty + ';');
    Exit;
  End;
  If Hdr And (V <> avTab) Then Hdr := False;
  AbDeclVar(Name, Ty, Init, V, Rc, El, ElV, ElTy, Dc, Kind, Hdr);
End;

{ PARAMETERS p[(n)] [TYPE t | LIKE x] [DEFAULT v] [OBLIGATORY] [AS CHECKBOX] ... }
Procedure AbParam;
Var I, Rc, El, Dc, Sy : LongInt; Name, Len, Ty, ElTy, Def, L : String; V, ElV, VD : Byte; Req : Boolean;
Begin
  I := AbQ + 1;
  Name := AbTS(I);
  Len := AbGet(AbT^[AbTN(I)].Len);
  Inc(I);
  Ty := AbTypeAt(I, Len, V, Rc, El, ElV, ElTy, Dc);
  Def := ''; Req := False;
  While I < AbQE Do
  Begin
    If AbIsW(I, 'DEFAULT') Then
    Begin
      Inc(I);
      If (AbTK(I) = akStr) Or (AbTK(I) = akBStr) Then Def := AbQuote(AbTS(I))
      Else If AbTK(I) = akNum Then Def := AbTS(I)
      Else If AbIsSy(I, '-') And (AbTK(I + 1) = akNum) Then Begin Def := '-' + AbTS(I + 1); Inc(I); End
      Else If (AbTU(I) = 'SY-DATUM') Or (AbTU(I) = 'SY-DATLO') Then Def := '''TODAY'''
      Else If (AbTU(I) = 'ABAP_TRUE') Then Def := '''X'''
      Else If (AbTK(I) = akId) Then
      Begin
        Sy := AbFindSym(AbTU(I));
        If (Sy > 0) And (AbSy^[Sy].Kind = 3) Then Def := AbSy^[Sy].Pas;
      End;
      Inc(I);
    End
    Else If AbIsW(I, 'OBLIGATORY') Then Begin Req := True; Inc(I); End
    Else If AbIsW(I, 'AS') And AbIsW(I + 1, 'CHECKBOX') Then Begin Ty := 'Boolean'; V := avBool; I := I + 2; End
    Else If AbIsW(I, 'RADIOBUTTON') Then Begin Ty := 'Boolean'; V := avBool; I := I + 3; End
    Else Inc(I);
  End;
  If (V = avDate) And (Length(Def) = 10) And AbIsDigits(Copy(Def, 2, 8)) Then
    Def := '''' + Copy(Def, 2, 4) + '-' + Copy(Def, 6, 2) + '-' + Copy(Def, 8, 2) + '''';
  If (V = avBool) And (Def = ''' ''') Then Def := '';
  If AbDeclared(Name) Then Exit;
  Sy := AbAddSym(Name, 4, V, Ty);
  AbSetSym(Sy, V, Rc, El, ElV, ElTy, Dc);
  L := '  ' + AbSy^[Sy].Pas + ' : ' + Ty;
  If Def <> '' Then L := L + ' Default ' + Def;
  If Req Then L := L + ' Required';
  AbOut(sPar, L + ';');
  VD := V;
End;

{ SELECT-OPTIONS s FOR x ... }
Procedure AbSelOpt;
Var I, Rc, El, Dc, Sy : LongInt; Name, Ty, ElTy : String; V, ElV : Byte;
Begin
  I := AbQ + 1;
  Name := AbTS(I);
  If Not AbIsW(I + 1, 'FOR') Then Begin AbUnsupported('SELECT-OPTIONS sans FOR'); Exit; End;
  Ty := AbLikeOf(AbTS(I + 2), V, Rc, El, ElV, ElTy, Dc);
  If (V = avRec) Or (V = avTab) Or (V = avUnk) Then Begin Ty := 'String'; V := avStr; End;
  If AbDeclared(Name) Then Exit;
  Sy := AbAddSym(Name, 5, avSel, Ty);
  AbSy^[Sy].ElemV := V;
  AbOut(sSel, '  ' + AbSy^[Sy].Pas + ' : ' + Ty + ';');
End;

{ FIELD-SYMBOLS <fs> [TYPE t | LIKE x | STRUCTURE s DEFAULT x] }
Procedure AbFieldSym;
Var I, Rc, El, Dc, Sy : LongInt; Name, Ty, ElTy : String; V, ElV : Byte;
Begin
  I := AbQ + 1;
  Name := AbTS(I);
  Inc(I);
  V := avUnk; Rc := 0; El := 0; ElV := avUnk; ElTy := ''; Dc := 0;
  If AbIsW(I, 'STRUCTURE') Then
  Begin
    Inc(I);
    Ty := AbTypeName(I, '', V, Rc, El, ElV, ElTy, Dc);
  End
  Else If AbIsW(I, 'TYPE') Or AbIsW(I, 'LIKE') Then Ty := AbTypeAt(I, '', V, Rc, El, ElV, ElTy, Dc)
  Else Ty := 'String';
  If AbFindSym(AbUp(Name)) > 0 Then Exit;
  Sy := AbAddSym(Name, 6, V, Ty);
  AbSy^[Sy].Pas := '<' + AbPasPart(Copy(Name, 2, Length(Name) - 2)) + '>';
  AbSy^[Sy].Local := False;
  AbSetSym(Sy, V, Rc, El, ElV, ElTy, Dc);
  If (V = avUnk) Or (V = avTab) Then AbSy^[Sy].Generic := True;
  If V = avUnk Then AbSy^[Sy].V := avStr;
End;

{ symbole de champ generique : prend le type de la ligne d'une table ou d'une variable }
Procedure AbRefineFS(Fs : String; Ty : String; V : Byte; Rc : LongInt);
Var Sy : LongInt;
Begin
  Sy := AbFindSym(AbUp(Fs));
  If (Sy = 0) Or (AbSy^[Sy].Kind <> 6) Then
  Begin
    { FIELD-SYMBOL(<fs>) en ligne }
    If (Fs = '') Or (Fs[1] <> '<') Then Exit;
    Sy := AbAddSym(Fs, 6, V, Ty);
    AbSy^[Sy].Pas := '<' + AbPasPart(Copy(Fs, 2, Length(Fs) - 2)) + '>';
    AbSy^[Sy].Local := False;
    AbSy^[Sy].Generic := True;
  End;
  If Not AbSy^[Sy].Generic Then Exit;
  AbSy^[Sy].Generic := False;
  AbFreeStr(AbSy^[Sy].Ty);
  AbSy^[Sy].Ty := AbNewStr(Ty);
  AbSy^[Sy].V := V;
  AbSy^[Sy].Rec := Rc;
End;

{ TABLES dbtab : zone de travail dont les champs sont ceux qu'utilise le programme (dbtab-champ) }
Procedure AbTables;
Var I, K, N, Sy, R : LongInt; Name, U, F, Seen : String;
Begin
  Name := AbTS(AbQ + 1);
  U := AbUp(Name) + '-';
  If AbFindSym(AbUp(Name)) > 0 Then Exit;
  R := AbAddSym('T_' + Name, 2, avRec, '');
  AbSy^[R].Rec := R;
  AbFreeStr(AbSy^[R].Ty);
  AbSy^[R].Ty := AbNewStr(AbSy^[R].Pas);
  AbOut(sType, '  ' + AbSy^[R].Pas + ' = Record');
  Seen := '|'; N := 0;
  For I := 1 To AbNT Do
    If (AbT^[I].K = akId) And (Copy(AbUp(AbT^[I].S^), 1, Length(U)) = U) Then
    Begin
      F := Copy(AbUp(AbT^[I].S^), Length(U) + 1, 40);
      K := Pos('-', F); If K > 0 Then F := Copy(F, 1, K - 1);
      K := Pos('[', F); If K > 0 Then F := Copy(F, 1, K - 1);
      If (F <> '') And (Pos('|' + F + '|', Seen) = 0) And (Length(Seen) < 200) Then
      Begin
        Seen := Seen + F + '|';
        AbOut(sType, '    ' + AbPasPart(Copy(AbT^[I].S^, Length(U) + 1, Length(F))) + ' : String;');
        AbAddField(R, F, avStr, 'String', 0);
        Inc(N);
      End;
    End;
  If N = 0 Then AbOut(sType, '    AbVide : Byte;');
  AbOut(sType, '  End;');
  Sy := AbAddSym(Name, 8, avRec, AbSy^[R].Pas);
  AbSy^[Sy].Rec := R;
  AbOut(sVar, '  ' + AbSy^[Sy].Pas + ' : ' + AbSy^[R].Pas + ';');
  AbWarn('TABLES ' + Name + ' : champs de la table d''apr'#138's leur usage (String)');
End;

Function AbBoolS(B : Boolean) : String;
Begin
  If B Then AbBoolS := 'True' Else AbBoolS := 'False';
End;

{ ---------- blocs ---------- }
Procedure AbPush(K : Byte; S : String);
Begin
  If AbNBlk >= AbMaxBlk Then Exit;
  Inc(AbNBlk);
  AbBlk[AbNBlk] := K;
  AbBlkS[AbNBlk] := S;
  AbBlkF[AbNBlk] := False;
End;

Function AbTop : Byte;
Begin
  If AbNBlk = 0 Then AbTop := 0 Else AbTop := AbBlk[AbNBlk];
End;

{ verifie le bloc ouvert ; False (et avertissement) si ce n'est pas K }
Function AbIsTop(K : Byte; W : String) : Boolean;
Begin
  AbIsTop := AbTop = K;
  If AbTop <> K Then
  Begin
    AbWarn(W + ' sans bloc ouvert correspondant');
    AbEmit('{ ABAP : ' + W + ' }');
  End;
End;

Procedure AbPop;
Begin
  If AbNBlk > 0 Then Dec(AbNBlk);
End;

Procedure AbOpenBegin;
Begin
  AbEmit('Begin');
  Inc(AbInd);
End;

Procedure AbCloseEnd(S : String);
Begin
  If AbInd > 0 Then Dec(AbInd);
  AbEmit(S);
End;

{ ---------- references aux tables ---------- }
{ nom Pascal/4 de la table interne du lexeme I (sans la ligne d'en-tete) }
Function AbTabRef(I : LongInt) : String;
Var S : String; Sy : LongInt; V : Byte;
Begin
  S := AbTS(I);
  If (Length(S) > 2) And (Copy(S, Length(S) - 1, 2) = '[]') Then Delete(S, Length(S) - 1, 2);
  Sy := AbFindSym(AbUp(S));
  If Sy > 0 Then AbTabRef := AbSy^[Sy].Pas Else AbTabRef := AbDesig(S, V);
End;

Function AbTabSym(I : LongInt) : LongInt;
Var S : String;
Begin
  S := AbTS(I);
  If (Length(S) > 2) And (Copy(S, Length(S) - 1, 2) = '[]') Then Delete(S, Length(S) - 1, 2);
  AbTabSym := AbFindSym(AbUp(S));
End;

Function AbIsTab(I : LongInt) : Boolean;
Var Sy : LongInt;
Begin
  Sy := AbTabSym(I);
  AbIsTab := (Sy > 0) And ((AbSy^[Sy].V = avTab) Or (AbSy^[Sy].Kind = 6) And AbSy^[Sy].Generic);
End;

{ ligne d'en-tete de la table du lexeme I ('' si aucune) }
Function AbHdrOf(I : LongInt) : String;
Var Sy : LongInt;
Begin
  AbHdrOf := '';
  Sy := AbTabSym(I);
  If (Sy > 0) And AbSy^[Sy].Hdr Then AbHdrOf := AbSy^[Sy].Pas + '_W';
End;

{ variable de travail globale du type Ty (AbWa1...) }
Function AbWorkVar(Ty : String) : String;
Var I : LongInt;
Begin
  For I := 1 To AbNWa Do
    If AbWaTy[I] = Ty Then Begin AbWorkVar := 'AbWa' + AbIStr(I); Exit; End;
  If AbNWa < 20 Then Inc(AbNWa);
  AbWaTy[AbNWa] := Ty;
  AbWorkVar := 'AbWa' + AbIStr(AbNWa);
End;

{ cible d'un INTO / ASSIGNING : DATA(x) et FIELD-SYMBOL(<fs>) en ligne declarent la variable }
Function AbIntoTarget(I : LongInt; LineTy : String; LineV : Byte; LineRc : LongInt) : String;
Var N, Sy : LongInt; Nm : String; V : Byte;
Begin
  N := AbTN(I);
  If (N > 0) And (AbT^[N].K = akId) And (AbT^[N].Len <> Nil) And
     ((AbUp(AbT^[N].S^) = 'DATA') Or (AbUp(AbT^[N].S^) = 'FINAL')) Then
  Begin
    Nm := AbT^[N].Len^;
    If Not AbDeclared(Nm) Then
    Begin
      Sy := AbAddSym(Nm, 1, LineV, LineTy);
      AbSy^[Sy].Rec := LineRc;
      AbOut(AbVarSec, '  ' + AbSy^[Sy].Pas + ' : ' + LineTy + ';');
    End;
    AbIntoTarget := AbPasPart(Nm);
    Exit;
  End;
  If (N > 0) And (AbT^[N].K = akId) And (AbT^[N].Len <> Nil) And (AbUp(AbT^[N].S^) = 'FIELD-SYMBOL') Then
  Begin
    Nm := AbT^[N].Len^;
    AbRefineFS(Nm, LineTy, LineV, LineRc);
    Sy := AbFindSym(AbUp(Nm));
    If Sy > 0 Then AbIntoTarget := AbSy^[Sy].Pas Else AbIntoTarget := Nm;
    Exit;
  End;
  If (AbTS(I) <> '') And (AbTS(I)[1] = '<') Then AbRefineFS(AbTS(I), LineTy, LineV, LineRc);
  AbIntoTarget := AbDesig(AbTS(I), V);
End;

{ ---------- WRITE ---------- }
Const
  AbWriteOpts = '|NO-GAP|LEFT-JUSTIFIED|RIGHT-JUSTIFIED|CENTERED|COLOR|INTENSIFIED|INVERSE|INPUT|HOTSPOT|NO-ZERO|NO-SIGN|DECIMALS|CURRENCY|UNIT|USING|UNDER|AS|QUICKINFO|EXPONENT|ROUND|DD/MM/YY|MM/DD/YY|DD/MM/YYYY|';
  AbWriteOpts2 = '|MM/DD/YYYY|DDMMYY|MMDDYY|YYMMDD|ENVIRONMENT|STYLE|FRAMES|RESET|NO-GROUPING|TIME|';

Procedure AbWrite;
Var I, E, N : LongInt; X : String; V : Byte;
Begin
  AbUseWrite := True;
  I := AbQ + 1;
  If AbIsW(I, 'AT') Then Inc(I);
  If AbIsSy(I, '/') Then
  Begin
    AbEmit('NewLine;');
    Inc(I);
  End;
  { position : WRITE 10 x, WRITE /5(20) x }
  N := AbTN(I);
  If (AbTK(I) = akNum) And (I + 1 < AbQE) And ((N > 0) And ((AbT^[N].Len <> Nil) Or Not AbT^[N].Sp Or
     (AbTK(I + 1) <> akSym))) And Not AbIsW(I + 1, 'NO-GAP') Then Inc(I);
  If I >= AbQE Then Exit;
  If AbIsW(I, 'SY-ULINE') Then Begin AbEmit('ULine;'); Exit; End;
  E := AbClauseEnd(I, AbWriteOpts);
  If AbClauseEnd(I, AbWriteOpts2) < E Then E := AbClauseEnd(I, AbWriteOpts2);
  If E <= I Then Exit;
  X := AbExpr(I, E, V);
  If X = '' Then Exit;
  If V = avBool Then X := AbToStr(X, V);
  If AbFindW(E, 'NO-GAP') > 0 Then AbEmit('Write(' + X + ');')
  Else AbEmit('Write(' + X + ', '' '');');
End;

{ ---------- affectations ---------- }
Procedure AbAssignTo(Dst : String; VD : Byte; A, B : LongInt; Op : String);
Var E : String; VE : Byte; I : LongInt; Div_ : Boolean;
Begin
  E := AbExpr(A, B, VE);
  Div_ := False;
  For I := A To B - 1 Do If AbIsSy(I, '/') Then Div_ := True;
  If Op <> '' Then
  Begin
    E := Dst + ' ' + Op + ' (' + E + ')';
    If Op = '/' Then Div_ := True;
  End;
  If (VD = avInt) And Div_ And (VE <> avStr) Then E := 'Round(' + E + ')'
  Else E := AbConv(E, VE, VD);
  If (VD = avBool) And (VE = avBool) Then ;
  AbEmit(Dst + ' := ' + E + ';');
End;

{ x = expr, x += expr, DATA(x) = expr, x+off(len) = expr }
Procedure AbAssign;
Var N, Sy, I : LongInt; S, Dst, Op, Nm, E, Off, Len : String; VD, VE : Byte;
Begin
  N := AbTN(AbQ);
  I := AbQ + 1;
  Op := '';
  If AbIsSy(I, '+=') Then Op := '+' Else If AbIsSy(I, '-=') Then Op := '-' Else If AbIsSy(I, '*=') Then Op := '*'
  Else If AbIsSy(I, '/=') Then Op := '/';
  S := AbTS(AbQ);
  { DATA(x) = expr : declaration en ligne }
  If ((AbUp(S) = 'DATA') Or (AbUp(S) = 'FINAL')) And (AbT^[N].Len <> Nil) Then
  Begin
    Nm := AbT^[N].Len^;
    E := AbExpr(AbQ + 2, AbQE, VE);
    If Not AbDeclared(Nm) Then
    Begin
      Sy := AbAddSym(Nm, 1, VE, AbTyOfV(VE));
      If VE = avUnk Then AbSy^[Sy].V := avStr;
      AbOut(AbVarSec, '  ' + AbSy^[Sy].Pas + ' : ' + AbTyOfV(VE) + ';');
    End;
    AbEmit(AbPasPart(Nm) + ' := ' + E + ';');
    Exit;
  End;
  If (AbT^[N].Off <> Nil) Or (AbT^[N].Len <> Nil) Then
  Begin
    { affectation d'une sous-chaine : x+off(len) = v }
    Dst := AbDesig(S, VD);
    Off := AbGet(AbT^[N].Off);
    If Off = '' Then Off := '0';
    If AbIsLetter(Off[1]) Then Off := AbDesig(Off, VE);
    Len := AbGet(AbT^[N].Len);
    If (Len <> '') And AbIsLetter(Len[1]) Then Len := AbDesig(Len, VE);
    E := AbExpr(AbQ + 2, AbQE, VE);
    E := AbToStr(E, VE);
    If (Len = '') Or (Len = '*') Then
      AbEmit(Dst + ' := Copy(' + Dst + ', 1, ' + Off + ') + ' + E + ';')
    Else
      AbEmit(Dst + ' := PadR(Copy(' + Dst + ', 1, ' + Off + '), ' + Off + ') + PadR(' + E + ', ' + Len +
             ') + Copy(' + Dst + ', ' + Off + ' + ' + Len + ' + 1, 255);');
    Exit;
  End;
  Dst := AbDesig(S, VD);
  AbAssignTo(Dst, VD, AbQ + 2, AbQE, Op);
End;

{ ---------- conditions de CASE ---------- }
Function AbWhenCond(Sel : String; A, B : LongInt) : String;
Var I, S, D : LongInt; R, X : String; V : Byte;
Begin
  R := ''; S := A; D := 0; I := A;
  While I <= B Do
  Begin
    If (I = B) Or ((D = 0) And AbIsW(I, 'OR')) Then
    Begin
      X := AbExpr(S, I, V);
      If R <> '' Then R := R + ' Or ';
      R := R + '(' + Sel + ' = ' + X + ')';
      S := I + 1;
    End
    Else If AbIsSy(I, '(') Then Inc(D) Else If AbIsSy(I, ')') Then Dec(D);
    Inc(I);
  End;
  AbWhenCond := R;
End;

{ ---------- boucles DO et WHILE ---------- }
Procedure AbDoOpen(Cond : String; NExpr : String);
Var D : LongInt; Iv : String;
Begin
  AbUseSyIndex := True;
  Inc(AbDoDepth);
  D := AbDoDepth;
  If AbInProc Then Begin If D > AbDoMaxL Then AbDoMaxL := D; End
  Else If D > AbDoMaxG Then AbDoMaxG := D;
  Iv := 'AbI' + AbIStr(D);
  AbEmit(Iv + ' := 0;');
  If NExpr <> '' Then
  Begin
    AbEmit('AbN' + AbIStr(D) + ' := ' + NExpr + ';');
    AbEmit('While ' + Iv + ' < AbN' + AbIStr(D) + ' Do');
  End
  Else AbEmit('While ' + Cond + ' Do');
  AbOpenBegin;
  AbEmit('Inc(' + Iv + ');');
  AbEmit('SyIndex := ' + Iv + ';');
  Inc(AbLoopDepth);
End;

Procedure AbDoClose;
Begin
  AbCloseEnd('End;');
  If AbDoDepth > 0 Then Dec(AbDoDepth);
  If AbLoopDepth > 0 Then Dec(AbLoopDepth);
  If AbDoDepth > 0 Then AbEmit('SyIndex := AbI' + AbIStr(AbDoDepth) + ';');
End;

{ ---------- SQL ---------- }
Const
  AbSqlWords = '|SELECT|SINGLE|DISTINCT|FROM|INTO|TABLE|APPENDING|CORRESPONDING|FIELDS|OF|WHERE|AND|OR|NOT|IN|ORDER|BY|ASCENDING|DESCENDING|GROUP|HAVING|UP|TO|ROWS|JOIN|INNER|LEFT|OUTER|ON|AS|COUNT|SUM|MIN|MAX|AVG|';
  AbSqlWords2 = '|LIKE|BETWEEN|IS|NULL|UPDATE|SET|DELETE|INSERT|VALUES|MODIFY|EXISTS|ESCAPE|';

{ texte SQL des lexemes [A, B) ; Into : forme pour SELECT (cibles sans :) }
Function AbSqlText(A, B : LongInt; Var Lines : Array Of String; Var NL : LongInt) : Boolean;
Var I, N, D, Sy, K, FA : LongInt; R, U, S, X : String; V : Byte; InInto, Host, InFields, PrevField : Boolean;

  Procedure Put(T : String; Sp : Boolean);
  Begin
    If (Length(R) + Length(T) > 200) Then
    Begin
      If NL <= High(Lines) Then Lines[NL] := R;
      Inc(NL);
      R := '  ';
    End;
    If Sp And (R <> '') And (R[Length(R)] <> ' ') And (R[Length(R)] <> '(') Then R := R + ' ';
    R := R + T;
  End;

Begin
  R := ''; NL := 0; InInto := False; Host := False; InFields := False; PrevField := False;
  I := A;
  FA := 0;
  While I < B Do
  Begin
    N := AbTN(I);
    U := AbTU(I);
    If (U = 'SELECT') Then Begin InFields := True; PrevField := False; End;
    If (U = 'FROM') Then InFields := False;
    If AbT^[N].K = akSym Then
    Begin
      S := AbT^[N].S^;
      If S = '@' Then Begin Host := True; Inc(I); Continue; End;
      If S = ',' Then PrevField := False;
      If (S = '(') Then Put(S, AbT^[N].Sp)
      Else If (S = ')') Or (S = ',') Then R := R + S
      Else Put(S, True);
      Inc(I);
      Continue;
    End;
    If (AbT^[N].K = akStr) Or (AbT^[N].K = akBStr) Then
    Begin
      Put(AbQuote(AbT^[N].S^), True); Inc(I); Continue;
    End;
    If AbT^[N].K = akNum Then Begin Put(AbT^[N].S^, True); Inc(I); Continue; End;
    { mots }
    If (U = 'INTO') Or (U = 'APPENDING') Then InInto := True
    Else If (U = 'WHERE') Or (U = 'ORDER') Or (U = 'UP') Or (U = 'GROUP') Or (U = 'FROM') Then InInto := False;
    If (U = 'ORDER') And AbIsW(I + 1, 'BY') And AbIsW(I + 2, 'PRIMARY') Then Begin I := I + 4; Continue; End;
    If (U = 'CLIENT') And AbIsW(I + 1, 'SPECIFIED') Then Begin I := I + 2; Continue; End;
    If (U = 'BYPASSING') Then Begin I := I + 2; Continue; End;
    If (U = 'FOR') And AbIsW(I + 1, 'ALL') Then
    Begin
      AbWarn('FOR ALL ENTRIES non converti');
      I := I + 4;
      Continue;
    End;
    If (U = 'EQ') Then Begin Put('=', True); Inc(I); Continue; End;
    If (U = 'NE') Then Begin Put('<>', True); Inc(I); Continue; End;
    If (U = 'LT') Then Begin Put('<', True); Inc(I); Continue; End;
    If (U = 'GT') Then Begin Put('>', True); Inc(I); Continue; End;
    If (U = 'LE') Then Begin Put('<=', True); Inc(I); Continue; End;
    If (U = 'GE') Then Begin Put('>=', True); Inc(I); Continue; End;
    If AbInList(AbSqlWords, U) Or AbInList(AbSqlWords2, U) Then
    Begin
      S := AbT^[N].S^;
      Put(S, True);
      Inc(I);
      Continue;
    End;
    S := AbT^[N].S^;
    For K := 1 To Length(S) Do If S[K] = '~' Then S[K] := '.';
    { liste des champs sans virgules (ancienne syntaxe) }
    If InFields Then
    Begin
      If PrevField Then R := R + ',';
      PrevField := True;
      Put(S, True);
      Inc(I);
      Continue;
    End;
    Sy := AbFindSym(AbUp(Copy(S, 1, Pos('-', S + '-') - 1)));
    If (Copy(AbUp(S), 1, 3) = 'SY-') Then Sy := -1;
    If (U = 'DATA') And (AbT^[N].Len <> Nil) Then
    Begin
      X := AbIntoTarget(I, 'String', avStr, 0);
      AbWarn('INTO @DATA( ) : variable ' + X + ' de type String');
      Put(X, True);
    End
    Else If InInto Then
    Begin
      If (Sy > 0) And (AbSy^[Sy].Kind = 8) Then X := AbSy^[Sy].Pas Else X := AbDesig(S, V);
      Put(X, True);
    End
    Else If Host Or ((Sy <> 0) And Not ((Sy > 0) And (AbSy^[Sy].Kind = 8) And (Pos('-', S) = 0))) Then
    Begin
      X := AbDesig(S, V);
      If (Sy > 0) And (AbSy^[Sy].Kind = 5) Then Put(X, True) Else Put(':' + X, True);
    End
    Else Put(S, True);
    Host := False;
    Inc(I);
  End;
  If NL <= High(Lines) Then Lines[NL] := R;
  Inc(NL);
  AbSqlText := True;
End;

Procedure AbEmitSql(A, B : LongInt; Prefix, Suffix : String);
Var L : Array[0..15] Of String; N, I : LongInt;
Begin
  AbUseSql := True;
  AbSqlText(A, B, L, N);
  If N > 16 Then N := 16;
  For I := 0 To N - 1 Do
  Begin
    If I = 0 Then L[I] := Prefix + L[I];
    If I = N - 1 Then L[I] := L[I] + Suffix;
    AbEmit(L[I]);
  End;
End;

Procedure AbSelect;
Var I, IntoP, Sy : LongInt; Loop, Single, IntoTab, Agg : Boolean; U, Ex : String;
Begin
  Single := AbIsW(AbQ + 1, 'SINGLE');
  IntoTab := False; IntoP := 0;
  I := AbQ;
  While I < AbQE Do
  Begin
    If (AbIsW(I, 'INTO') Or AbIsW(I, 'APPENDING')) And (IntoP = 0) Then
    Begin
      IntoP := I;
      If AbIsW(I + 1, 'TABLE') Or AbIsW(I + 2, 'TABLE') Or AbIsW(I + 4, 'TABLE') Then IntoTab := True;
      If AbIsW(I, 'APPENDING') Then IntoTab := True;
    End;
    Inc(I);
  End;
  { agregats seuls : pas de boucle }
  Agg := False;
  I := AbQ + 1;
  If AbIsW(I, 'SINGLE') Or AbIsW(I, 'DISTINCT') Then Inc(I);
  U := AbTU(I);
  If ((U = 'COUNT') Or (U = 'SUM') Or (U = 'MIN') Or (U = 'MAX') Or (U = 'AVG')) And AbIsSy(I + 1, '(') And
     (AbFindW(AbQ, 'GROUP') = 0) Then Agg := True;
  Loop := Not Single And Not IntoTab And Not Agg;
  { TABLES dbtab : INTO implicite }
  Ex := '';
  If IntoP = 0 Then
  Begin
    I := AbFindW(AbQ, 'FROM');
    If I > 0 Then
    Begin
      Sy := AbFindSym(AbTU(I + 1));
      If (Sy > 0) And (AbSy^[Sy].Kind = 8) Then
      Begin
        { insere INTO dbtab avant WHERE / ORDER / UP }
        I := AbClauseEnd(I + 2, '|WHERE|ORDER|UP|GROUP|');
        If I >= AbQE Then Ex := ' Into ' + AbSy^[Sy].Pas
        Else
        Begin
          AbEmitSql(AbQ, I, '', ' Into ' + AbSy^[Sy].Pas);
          AbEmitSql(I, AbQE, '  ', ';');
          If Loop Then Begin AbPush(abkSelect, ''); Inc(AbInd); Inc(AbLoopDepth); End;
          Exit;
        End;
      End;
    End;
  End;
  AbEmitSql(AbQ, AbQE, '', Ex + ';');
  If Loop Then
  Begin
    AbPush(abkSelect, '');
    Inc(AbInd);
    Inc(AbLoopDepth);
  End;
End;

{ INSERT / UPDATE / MODIFY / DELETE dbtab FROM wa : ordre SQL par les champs de wa }
Procedure AbDbRec(Op : Byte; Tab : String; WaI : LongInt);
Var Sy, Rc, F, N, El : LongInt; Wa, Cols, Vals, Sets, Key, L, Ty, ElTy : String; V, ElV : Byte; Dc : LongInt;
    FromTab : Boolean;
Begin
  AbUseSql := True;
  FromTab := False;
  If AbIsW(WaI, 'TABLE') Then Begin FromTab := True; Inc(WaI); End;
  Ty := AbLikeOf(AbTS(WaI), V, Rc, El, ElV, ElTy, Dc);
  Wa := AbDesig(AbTS(WaI), V);
  If FromTab Then
  Begin
    Rc := El;
    Wa := AbWorkVar(ElTy);
    AbEmit('Loop At ' + AbTabRef(WaI) + ' Into ' + Wa + ';');
    Inc(AbInd);
  End;
  If Rc = 0 Then
  Begin
    AbUnsupported('zone de travail inconnue');
    If FromTab Then Begin Dec(AbInd); AbEmit('EndLoop;'); End;
    Exit;
  End;
  Cols := ''; Vals := ''; Sets := ''; Key := ''; N := 0;
  For F := 1 To AbNFl Do
    If AbFl^[F].Owner = Rc Then
    Begin
      Inc(N);
      If N > 1 Then Begin Cols := Cols + ', '; Vals := Vals + ', '; End;
      Cols := Cols + AbFl^[F].Pas;
      Vals := Vals + ':' + Wa + '.' + AbFl^[F].Pas;
      If N = 1 Then Key := AbFl^[F].Pas + ' = :' + Wa + '.' + AbFl^[F].Pas
      Else
      Begin
        If Sets <> '' Then Sets := Sets + ', ';
        Sets := Sets + AbFl^[F].Pas + ' = :' + Wa + '.' + AbFl^[F].Pas;
      End;
    End;
  If (Length(Cols) > 220) Or (Length(Vals) > 220) Or (Length(Sets) > 220) Then
  Begin
    AbUnsupported('enregistrement trop large pour la conversion');
    If FromTab Then Begin Dec(AbInd); AbEmit('EndLoop;'); End;
    Exit;
  End;
  If Op = 1 Then
  Begin
    AbEmit('Insert Into ' + Tab + ' (' + Cols + ')');
    AbEmit('  Values (' + Vals + ');');
  End
  Else If Op = 3 Then AbEmit('Delete From ' + Tab + ' Where ' + Key + ';')
  Else
  Begin
    If Sets <> '' Then
    Begin
      AbEmit('Update ' + Tab + ' Set ' + Sets);
      AbEmit('  Where ' + Key + ';');
    End
    Else AbEmit('Sys.DBCount := 0;');
    If Op = 4 Then
    Begin
      AbEmit('If Sys.DBCount = 0 Then');
      AbEmit('  Insert Into ' + Tab + ' (' + Cols + ')');
      AbEmit('    Values (' + Vals + ');');
    End;
  End;
  If FromTab Then Begin Dec(AbInd); AbEmit('EndLoop;'); End;
End;

{ ---------- tables internes ---------- }
Procedure AbAppend;
Var I, T, A, Sy : LongInt; Src, Tab, Rest, Fs : String; V : Byte;
Begin
  T := AbFindW(AbQ + 1, 'TO');
  I := AbQ + 1;
  If T = 0 Then
  Begin
    { APPEND itab. : ligne d'en-tete }
    Tab := AbTabRef(I);
    Src := AbHdrOf(I);
    If Src = '' Then Begin AbUnsupported('APPEND sans TO'); Exit; End;
    AbEmit('Append ' + Src + ' To ' + Tab + ';');
    Exit;
  End;
  Tab := AbTabRef(T + 1);
  Sy := AbTabSym(T + 1);
  Rest := '';
  A := T + 2;
  If AbIsW(A, 'SORTED') Then Begin AbWarn('APPEND ... SORTED BY : ajout simple'); A := A + 3; End;
  If AbIsW(A, 'ASSIGNING') Then
  Begin
    If Sy > 0 Then Fs := AbIntoTarget(A + 1, AbGet(AbSy^[Sy].ElemTy), AbSy^[Sy].ElemV, AbSy^[Sy].Elem)
    Else Fs := AbTS(A + 1);
    Rest := ' Assigning ' + Fs;
  End
  Else If AbIsW(A, 'REFERENCE') Then AbWarn('APPEND ... REFERENCE INTO ignor'#130);
  If AbIsW(I, 'INITIAL') And AbIsW(I + 1, 'LINE') Then
  Begin
    AbEmit('Append Initial Line To ' + Tab + Rest + ';');
    Exit;
  End;
  If AbIsW(I, 'LINES') And AbIsW(I + 1, 'OF') Then
  Begin
    A := AbClauseEnd(I + 3, '|FROM|TO|');
    If A < T Then AbWarn('APPEND LINES OF ... FROM/TO : toutes les lignes');
    AbEmit('Append Lines Of ' + AbTabRef(I + 2) + ' To ' + Tab + ';');
    Exit;
  End;
  Src := AbExpr(I, T, V);
  If (Sy > 0) And (AbSy^[Sy].ElemV <> avUnk) Then Src := AbConv(Src, V, AbSy^[Sy].ElemV);
  AbEmit('Append ' + Src + ' To ' + Tab + Rest + ';');
End;

Procedure AbInsertItab(IntoP : LongInt);
Var I, A, Sy : LongInt; Src, Tab, Idx : String; V : Byte;
Begin
  I := AbQ + 1;
  A := IntoP + 1;
  If AbIsW(A, 'TABLE') Then Inc(A);
  Tab := AbTabRef(A);
  Sy := AbTabSym(A);
  Idx := '';
  If AbFindW(A, 'INDEX') > 0 Then Idx := ' Index ' + AbExpr(AbFindW(A, 'INDEX') + 1, AbQE, V);
  If AbIsW(I, 'LINES') And AbIsW(I + 1, 'OF') Then
  Begin
    AbEmit('Insert Lines Of ' + AbTabRef(I + 2) + ' Into ' + Tab + Idx + ';');
    Exit;
  End;
  If AbIsW(I, 'INITIAL') Then
  Begin
    AbEmit('Insert Initial Line Into ' + Tab + Idx + ';');
    Exit;
  End;
  Src := AbExpr(I, IntoP, V);
  If (Sy > 0) And (AbSy^[Sy].ElemV <> avUnk) Then Src := AbConv(Src, V, AbSy^[Sy].ElemV);
  AbEmit('Insert ' + Src + ' Into ' + Tab + Idx + ';');
End;

Procedure AbInsert;
Var I, Sy : LongInt;
Begin
  I := AbFindW(AbQ + 1, 'INTO');
  If (I > AbQ + 1) Then
  Begin
    If AbIsW(I + 1, 'TABLE') Or AbIsTab(I + 1) Then Begin AbInsertItab(I); Exit; End;
  End;
  If AbIsW(AbQ + 1, 'INTO') Then
  Begin
    { INSERT INTO dbtab VALUES wa  /  INSERT INTO t (a, b) VALUES (...) }
    If AbIsW(AbQ + 3, 'VALUES') And Not AbIsSy(AbQ + 4, '(') Then Begin AbDbRec(1, AbTS(AbQ + 2), AbQ + 4); Exit; End;
    AbEmitSql(AbQ, AbQE, '', ';');
    Exit;
  End;
  { INSERT itab INDEX i (ligne d'en-tete) }
  If AbIsTab(AbQ + 1) And (AbHdrOf(AbQ + 1) <> '') And Not AbIsW(AbQ + 2, 'FROM') Then
  Begin
    If AbIsW(AbQ + 2, 'INDEX') Then
      AbEmit('Insert ' + AbHdrOf(AbQ + 1) + ' Into ' + AbTabRef(AbQ + 1) + ' Index ' + AbExpr(AbQ + 3, AbQE, Byte(Sy)) + ';')
    Else AbEmit('Append ' + AbHdrOf(AbQ + 1) + ' To ' + AbTabRef(AbQ + 1) + ';');
    Exit;
  End;
  { INSERT dbtab FROM wa / FROM TABLE itab ; INSERT dbtab (zone TABLES) }
  If AbIsW(AbQ + 2, 'FROM') Then Begin AbDbRec(1, AbTS(AbQ + 1), AbQ + 3); Exit; End;
  Sy := AbFindSym(AbTU(AbQ + 1));
  If (Sy > 0) And (AbSy^[Sy].Kind = 8) Then Begin AbDbRec(1, AbTS(AbQ + 1), AbQ + 1); Exit; End;
  AbUnsupported('');
End;

Procedure AbModify;
Var I, T, F, X : LongInt; Tab, Wa, Idx, Tr, Wh : String; V : Byte;
Begin
  I := AbQ + 1;
  If AbIsW(I, 'TABLE') Then Inc(I);
  If AbIsTab(I) Then
  Begin
    Tab := AbTabRef(I);
    Wa := ''; Idx := ''; Tr := ''; Wh := '';
    F := AbFindW(I, 'FROM');
    If F > 0 Then Wa := AbDesig(AbTS(F + 1), V) Else Wa := AbHdrOf(I);
    X := AbFindW(I, 'INDEX');
    If X > 0 Then Idx := ' Index ' + AbExpr(X + 1, AbClauseEnd(X + 1, '|TRANSPORTING|FROM|WHERE|'), V);
    X := AbFindW(I, 'TRANSPORTING');
    If X > 0 Then
    Begin
      T := X + 1;
      Tr := ' Transporting';
      While (T < AbQE) And Not AbIsW(T, 'WHERE') Do
      Begin
        If Tr <> ' Transporting' Then Tr := Tr + ',';
        Tr := Tr + ' ' + AbPasPart(AbTS(T));
        Inc(T);
      End;
    End;
    X := AbFindW(I, 'WHERE');
    If X > 0 Then Wh := ' Where ' + AbCond(X + 1, AbQE);
    If Wa = '' Then Begin AbUnsupported('MODIFY sans FROM'); Exit; End;
    If (Idx = '') And (AbLoopDepth > 0) And (Wh = '') And Not AbIsW(AbQ + 1, 'TABLE') Then Idx := ' Index Sys.TabIndex';
    AbEmit('Modify ' + Tab + ' From ' + Wa + Idx + Tr + Wh + ';');
    Exit;
  End;
  { MODIFY dbtab FROM wa / FROM TABLE itab }
  If AbIsW(AbQ + 2, 'FROM') Then Begin AbDbRec(4, AbTS(AbQ + 1), AbQ + 3); Exit; End;
  AbDbRec(4, AbTS(AbQ + 1), AbQ + 1);
End;

Procedure AbDelete;
Var I, X, Sy : LongInt; Tab, S, Cmp : String; V : Byte;
Begin
  I := AbQ + 1;
  If AbIsW(I, 'ADJACENT') Then
  Begin
    X := AbFindW(I, 'FROM');
    Tab := AbTabRef(X + 1);
    Cmp := '';
    X := AbFindW(I, 'COMPARING');
    If (X > 0) And Not AbIsW(X + 1, 'ALL') Then
    Begin
      Cmp := ' Comparing';
      For Sy := X + 1 To AbQE - 1 Do
      Begin
        If Sy > X + 1 Then Cmp := Cmp + ',';
        Cmp := Cmp + ' ' + AbPasPart(AbTS(Sy));
      End;
    End;
    AbEmit('Delete Adjacent Duplicates From ' + Tab + Cmp + ';');
    Exit;
  End;
  If AbIsW(I, 'DATASET') Then
  Begin
    S := AbExpr(I + 1, AbQE, V);
    AbEmit('Assign(AbFDel, ' + S + ');');
    AbEmit('Erase(AbFDel);');
    AbEmit('If IOResult = 0 Then Sys.SubRC := 0 Else Sys.SubRC := 4;');
    AbNeedHelp('FDEL');
    Exit;
  End;
  If AbIsW(I, 'FROM') And Not AbIsTab(I + 1) Then
  Begin
    { DELETE FROM dbtab WHERE ... }
    If AbIsW(I + 2, 'WHERE') Or (I + 2 >= AbQE) Then Begin AbEmitSql(AbQ, AbQE, '', ';'); Exit; End;
  End;
  If AbIsW(I, 'TABLE') Then
  Begin
    { DELETE TABLE itab FROM wa / WITH TABLE KEY k = v }
    Tab := AbTabRef(I + 1);
    X := AbFindW(I, 'FROM');
    If X > 0 Then
    Begin
      AbEmit('Delete Table ' + Tab + ' From ' + AbDesig(AbTS(X + 1), V) + ';');
      Exit;
    End;
    X := AbFindW(I, 'KEY');
    If X > 0 Then
    Begin
      S := '';
      Inc(X);
      While X < AbQE Do
      Begin
        If S <> '' Then S := S + ', ';
        Sy := AbClauseEnd(X + 2, '|=|');
        { valeur : jusqu'au prochain "champ =" }
        Sy := X + 2;
        While (Sy < AbQE) And Not ((AbTK(Sy) = akId) And AbIsSy(Sy + 1, '=')) Do Inc(Sy);
        S := S + AbPasPart(AbTS(X)) + ' = ' + AbExpr(X + 2, Sy, V);
        X := Sy;
      End;
      AbEmit('Delete Table ' + Tab + ' With Table Key ' + S + ';');
      Exit;
    End;
    AbUnsupported('');
    Exit;
  End;
  If AbIsTab(I) Then
  Begin
    Tab := AbTabRef(I);
    If AbIsW(I + 1, 'INDEX') Then AbEmit('Delete ' + Tab + ' Index ' + AbExpr(I + 2, AbQE, V) + ';')
    Else If AbIsW(I + 1, 'WHERE') Then AbEmit('Delete ' + Tab + ' Where ' + AbCond(I + 2, AbQE) + ';')
    Else If AbIsW(I + 1, 'FROM') Then
    Begin
      X := AbFindW(I + 1, 'TO');
      If X > 0 Then
        AbEmit('Delete ' + Tab + ' From ' + AbExpr(I + 2, X, V) + ' To ' + AbExpr(X + 1, AbQE, V) + ';')
      Else AbEmit('Delete ' + Tab + ' From ' + AbExpr(I + 2, AbQE, V) + ';');
    End
    Else If I + 1 >= AbQE Then AbEmit('Delete ' + Tab + ' Index Sys.TabIndex;')
    Else AbUnsupported('');
    Exit;
  End;
  { DELETE dbtab FROM wa / FROM TABLE itab }
  If AbIsW(I + 1, 'FROM') Then Begin AbDbRec(3, AbTS(I), I + 2); Exit; End;
  Sy := AbFindSym(AbTU(I));
  If (Sy > 0) And (AbSy^[Sy].Kind = 8) Then Begin AbDbRec(3, AbTS(I), I); Exit; End;
  If AbIsW(I, 'FROM') Then Begin AbEmitSql(AbQ, AbQE, '', ';'); Exit; End;
  AbUnsupported('');
End;

{ READ TABLE t ... ; READ DATASET f INTO x }
Procedure AbReadTable;
Var I, X, Sy, E : LongInt; Tab, R, K, Dst, Fs : String; V : Byte;
Begin
  I := AbQ + 2;
  Tab := AbTabRef(I);
  Sy := AbTabSym(I);
  R := 'Read Table ' + Tab;
  Dst := '';
  Inc(I);
  While I < AbQE Do
  Begin
    If AbIsW(I, 'INDEX') Then
    Begin
      E := AbClauseEnd(I + 1, '|INTO|ASSIGNING|TRANSPORTING|BINARY|REFERENCE|COMPARING|USING|');
      R := R + ' Index ' + AbExpr(I + 1, E, V);
      I := E;
    End
    Else If AbIsW(I, 'WITH') Then
    Begin
      Inc(I);
      If AbIsW(I, 'TABLE') Then Inc(I);
      If AbIsW(I, 'KEY') Then Inc(I);
      K := '';
      If (AbTK(I) = akId) And AbIsSy(I + 1, '=') Then
      Begin
        While (I < AbQE) And (AbTK(I) = akId) And AbIsSy(I + 1, '=') Do
        Begin
          X := I + 2;
          While (X < AbQE) And Not ((AbTK(X) = akId) And AbIsSy(X + 1, '=')) And
                Not AbInList('|INTO|ASSIGNING|TRANSPORTING|BINARY|REFERENCE|COMPARING|', AbTU(X)) Do Inc(X);
          If K <> '' Then K := K + ', ';
          If AbIsW(I, 'TABLE_LINE') Then K := K + 'Table_Line = ' + AbExpr(I + 2, X, V)
          Else If (Sy > 0) And (AbSy^[Sy].ElemV <> avRec) Then K := K + 'Table_Line = ' + AbExpr(I + 2, X, V)
          Else K := K + AbPasPart(AbTS(I)) + ' = ' + AbExpr(I + 2, X, V);
          I := X;
        End;
      End
      Else
      Begin
        E := AbClauseEnd(I, '|INTO|ASSIGNING|TRANSPORTING|BINARY|REFERENCE|COMPARING|');
        K := AbExpr(I, E, V);
        I := E;
      End;
      R := R + ' With Key ' + K;
    End
    Else If AbIsW(I, 'FROM') Then
    Begin
      R := R + ' From ' + AbDesig(AbTS(I + 1), V);
      I := I + 2;
    End
    Else If AbIsW(I, 'BINARY') Then Begin R := R + ' Binary Search'; I := I + 2; End
    Else If AbIsW(I, 'INTO') Then
    Begin
      If Sy > 0 Then Dst := ' Into ' + AbIntoTarget(I + 1, AbGet(AbSy^[Sy].ElemTy), AbSy^[Sy].ElemV, AbSy^[Sy].Elem)
      Else Dst := ' Into ' + AbDesig(AbTS(I + 1), V);
      I := I + 2;
    End
    Else If AbIsW(I, 'ASSIGNING') Then
    Begin
      If Sy > 0 Then Fs := AbIntoTarget(I + 1, AbGet(AbSy^[Sy].ElemTy), AbSy^[Sy].ElemV, AbSy^[Sy].Elem)
      Else Fs := AbTS(I + 1);
      Dst := ' Assigning ' + Fs;
      I := I + 2;
      If AbIsW(I, 'CASTING') Then Inc(I);
    End
    Else If AbIsW(I, 'TRANSPORTING') Then
    Begin
      If AbIsW(I + 1, 'NO') Then Begin Dst := ' Transporting No Fields'; I := I + 3; End
      Else Begin I := AbClauseEnd(I + 1, '|INTO|ASSIGNING|WITH|INDEX|BINARY|FROM|'); End;
    End
    Else If AbIsW(I, 'COMPARING') Then I := AbClauseEnd(I + 1, '|INTO|ASSIGNING|WITH|INDEX|BINARY|FROM|TRANSPORTING|')
    Else If AbIsW(I, 'REFERENCE') Then Begin AbWarn('READ TABLE ... REFERENCE INTO ignor'#130); I := I + 3; End
    Else Inc(I);
  End;
  If (Dst = '') And (AbHdrOf(AbQ + 2) <> '') Then Dst := ' Into ' + AbHdrOf(AbQ + 2);
  AbEmit(R + Dst + ';');
End;

Procedure AbSort;
Var I, Sy : LongInt; Tab, By, S : String; Desc, D2, IsRec : Boolean;
Begin
  I := AbQ + 1;
  Tab := AbTabRef(I);
  Sy := AbTabSym(I);
  IsRec := (Sy > 0) And (AbSy^[Sy].ElemV = avRec);
  Inc(I);
  Desc := False; By := '';
  While I < AbQE Do
  Begin
    If AbIsW(I, 'DESCENDING') Then Begin Desc := True; Inc(I); End
    Else If AbIsW(I, 'ASCENDING') Or AbIsW(I, 'STABLE') Then Inc(I)
    Else If AbIsW(I, 'AS') Then I := I + 2
    Else If AbIsW(I, 'BY') Then
    Begin
      Inc(I);
      While (I < AbQE) And (AbTK(I) = akId) Do
      Begin
        S := AbPasPart(AbTS(I));
        If AbIsW(I, 'TABLE_LINE') Or Not IsRec Then
        Begin
          Inc(I);
          If AbIsW(I, 'DESCENDING') Then Begin Desc := True; Inc(I); End
          Else If AbIsW(I, 'ASCENDING') Then Inc(I);
          Continue;
        End;
        Inc(I);
        D2 := Desc;
        If AbIsW(I, 'DESCENDING') Then Begin D2 := True; Inc(I); End
        Else If AbIsW(I, 'ASCENDING') Then Inc(I);
        If AbIsW(I, 'AS') Then I := I + 2;
        If By <> '' Then By := By + ', ';
        By := By + S;
        If D2 Then By := By + ' Descending';
      End;
    End
    Else Inc(I);
  End;
  If By <> '' Then AbEmit('Sort ' + Tab + ' By ' + By + ';')
  Else If Desc Then AbEmit('Sort ' + Tab + ' Descending;')
  Else AbEmit('Sort ' + Tab + ';');
End;

Procedure AbLoopAt;
Var I, E, Sy : LongInt; Tab, R, X : String; V : Byte; HasDst : Boolean;
Begin
  I := AbQ + 2;
  If AbIsW(I, 'SCREEN') Then
  Begin
    AbUnsupported('LOOP AT SCREEN');
    AbEmit('If False Then');
    AbOpenBegin;
    AbPush(abkLoop, 'S');
    Exit;
  End;
  Tab := AbTabRef(I);
  Sy := AbTabSym(I);
  R := 'Loop At ' + Tab;
  HasDst := False;
  Inc(I);
  While I < AbQE Do
  Begin
    If AbIsW(I, 'INTO') Then
    Begin
      If Sy > 0 Then X := AbIntoTarget(I + 1, AbGet(AbSy^[Sy].ElemTy), AbSy^[Sy].ElemV, AbSy^[Sy].Elem)
      Else X := AbDesig(AbTS(I + 1), V);
      R := R + ' Into ' + X; HasDst := True;
      I := I + 2;
    End
    Else If AbIsW(I, 'ASSIGNING') Then
    Begin
      If Sy > 0 Then X := AbIntoTarget(I + 1, AbGet(AbSy^[Sy].ElemTy), AbSy^[Sy].ElemV, AbSy^[Sy].Elem)
      Else X := AbTS(I + 1);
      R := R + ' Assigning ' + X; HasDst := True;
      I := I + 2;
      If AbIsW(I, 'CASTING') Then Inc(I);
    End
    Else If AbIsW(I, 'REFERENCE') Then Begin AbWarn('LOOP AT ... REFERENCE INTO ignor'#130); I := I + 3; End
    Else If AbIsW(I, 'TRANSPORTING') Then Begin R := R + ' Transporting No Fields'; HasDst := True; I := I + 3; End
    Else If AbIsW(I, 'FROM') Or AbIsW(I, 'TO') Then
    Begin
      E := AbClauseEnd(I + 1, '|FROM|TO|WHERE|INTO|ASSIGNING|USING|');
      If AbIsW(I, 'FROM') Then R := R + ' From ' Else R := R + ' To ';
      R := R + AbExpr(I + 1, E, V);
      I := E;
    End
    Else If AbIsW(I, 'WHERE') Then
    Begin
      E := AbClauseEnd(I + 1, '|GROUP|');
      R := R + ' Where ' + AbCond(I + 1, E);
      I := E;
    End
    Else If AbIsW(I, 'USING') Then I := I + 3
    Else If AbIsW(I, 'GROUP') Then Begin AbWarn('LOOP AT ... GROUP BY non converti'); I := AbQE; End
    Else Inc(I);
  End;
  If Not HasDst And (AbHdrOf(AbQ + 2) <> '') Then R := R + ' Into ' + AbHdrOf(AbQ + 2);
  AbEmit(R + ';');
  Inc(AbInd);
  AbPush(abkLoop, '');
  Inc(AbLoopDepth);
End;

{ ---------- chaines ---------- }
Procedure AbConcat;
Var I, IntoP, SepP, E : LongInt; R, Sep, Dst, X : String; V, VD : Byte;
Begin
  IntoP := AbFindW(AbQ + 1, 'INTO');
  If IntoP = 0 Then Begin AbUnsupported(''); Exit; End;
  SepP := AbFindW(IntoP, 'SEPARATED');
  E := AbClauseEnd(IntoP + 1, '|SEPARATED|RESPECTING|IN|');
  Dst := AbDesig(AbTS(IntoP + 1), VD);
  Sep := '';
  If SepP > 0 Then Sep := AbToStr(AbExpr(SepP + 2, AbClauseEnd(SepP + 2, '|RESPECTING|IN|'), V), V);
  If AbIsW(AbQ + 1, 'LINES') And AbIsW(AbQ + 2, 'OF') Then
  Begin
    AbUseS := True;
    AbEmit(Dst + ' := '''';');
    AbEmit('Loop At ' + AbTabRef(AbQ + 3) + ' Into AbS;');
    If Sep <> '' Then AbEmit('  If Sys.TabIndex > 1 Then ' + Dst + ' := ' + Dst + ' + ' + Sep + ';');
    AbEmit('  ' + Dst + ' := ' + Dst + ' + AbS;');
    AbEmit('EndLoop;');
    Exit;
  End;
  R := '';
  I := AbQ + 1;
  While I < IntoP Do
  Begin
    E := AbOperandEnd(I);
    X := AbToStr(AbExpr(I, E, V), V);
    If R <> '' Then
    Begin
      If Sep <> '' Then R := R + ' + ' + Sep;
      R := R + ' + ';
    End;
    R := R + X;
    I := E;
  End;
  If R = '' Then R := '''''';
  AbEmit(Dst + ' := ' + R + ';');
End;

Procedure AbShiftSt;
Var I, N : LongInt; Dst, By, C : String; V, VD : Byte; Right, Circ : Boolean;
Begin
  I := AbQ + 1;
  Dst := AbDesig(AbTS(I), VD);
  By := '1'; Right := False; Circ := False;
  Inc(I);
  While I < AbQE Do
  Begin
    If AbIsW(I, 'BY') Then
    Begin
      N := AbClauseEnd(I + 1, '|PLACES|LEFT|RIGHT|CIRCULAR|');
      By := AbExpr(I + 1, N, V);
      I := N;
    End
    Else If AbIsW(I, 'RIGHT') Then Begin Right := True; Inc(I); End
    Else If AbIsW(I, 'CIRCULAR') Then Begin Circ := True; Inc(I); End
    Else If AbIsW(I, 'DELETING') Then
    Begin
      C := AbExpr(I + 2, AbQE, V);
      AbHelper('DELLEAD');
      If AbIsW(I + 1, 'LEADING') Then AbEmit(Dst + ' := AbDelLead(' + Dst + ', ' + C + ');')
      Else AbEmit(Dst + ' := AbDelTrail(' + Dst + ', ' + C + ');');
      Exit;
    End
    Else If AbIsW(I, 'UP') Then
    Begin
      AbUnsupported('SHIFT ... UP TO');
      Exit;
    End
    Else Inc(I);
  End;
  AbHelper('SHIFT');
  AbEmit(Dst + ' := AbShift(' + Dst + ', ' + By + ', ' + AbBoolS(Right) + ', ' + AbBoolS(Circ) + ');');
End;

Procedure AbFindSt;
Var I, InP, E : LongInt; Sub, Src, Nc : String; V : Byte; All : Boolean;
Begin
  AbHelper('FIND');
  AbUseRc := True;
  I := AbQ + 1;
  All := False;
  If AbIsW(I, 'FIRST') Then I := I + 3
  Else If AbIsW(I, 'ALL') Then Begin All := True; I := I + 3; End;
  If AbIsW(I, 'SUBSTRING') Then Inc(I);
  If AbIsW(I, 'REGEX') Or AbIsW(I, 'PCRE') Then
  Begin
    AbWarn('FIND REGEX : recherche d''une sous-cha'#140'ne');
    Inc(I);
  End;
  InP := AbFindW(I, 'IN');
  If InP = 0 Then Begin AbUnsupported(''); Exit; End;
  Sub := AbExpr(I, InP, V);
  I := InP + 1;
  If AbIsW(I, 'SECTION') Then Begin AbWarn('FIND ... SECTION ignor'#130); I := AbClauseEnd(I, '|OF|') + 1; End;
  E := AbClauseEnd(I, '|IGNORING|RESPECTING|MATCH|RESULTS|SUBMATCHES|');
  Src := AbExpr(I, E, V);
  Nc := 'False';
  If AbFindW(E, 'IGNORING') > 0 Then Nc := 'True';
  AbEmit('AbRc := AbFind(' + Sub + ', ' + Src + ', ' + Nc + ');');
  AbUseFd := True;
  AbEmit('If Sys.SubRC = 0 Then AbFdPos := AbRc;');
  I := E;
  While I < AbQE Do
  Begin
    If AbIsW(I, 'MATCH') And AbIsW(I + 1, 'OFFSET') Then
    Begin
      AbEmit('If Sys.SubRC = 0 Then ' + AbDesig(AbTS(I + 2), V) + ' := AbRc;');
      I := I + 3;
    End
    Else If AbIsW(I, 'MATCH') And AbIsW(I + 1, 'LENGTH') Then
    Begin
      AbEmit('If Sys.SubRC = 0 Then ' + AbDesig(AbTS(I + 2), V) + ' := Length(' + Sub + ');');
      I := I + 3;
    End
    Else If AbIsW(I, 'MATCH') And AbIsW(I + 1, 'COUNT') Then
    Begin
      AbHelper('COUNT');
      AbEmit(AbDesig(AbTS(I + 2), V) + ' := AbCount(' + Sub + ', ' + Src + ');');
      I := I + 3;
    End
    Else Inc(I);
  End;
  If All Then ;
End;

{ SEARCH s FOR sub (ancienne forme) }
Procedure AbSearch;
Var F : LongInt; Src, Sub : String; V : Byte;
Begin
  AbHelper('FIND');
  AbUseRc := True; AbUseFd := True;
  F := AbFindW(AbQ + 1, 'FOR');
  If F = 0 Then Begin AbUnsupported(''); Exit; End;
  Src := AbExpr(AbQ + 1, F, V);
  Sub := AbExpr(F + 1, AbClauseEnd(F + 1, '|ABBREVIATED|STARTING|ENDING|AND|'), V);
  AbEmit('AbRc := AbFind(' + Sub + ', ' + Src + ', True);');
  AbEmit('If Sys.SubRC = 0 Then AbFdPos := AbRc;');
End;

Procedure AbReplaceSt;
Var I, InP, WithP, E : LongInt; Old, New_, Dst : String; V, VD : Byte; All : Boolean;
Begin
  AbHelper('REPLACE');
  I := AbQ + 1;
  All := False;
  If AbIsW(I, 'FIRST') Then I := I + 3
  Else If AbIsW(I, 'ALL') Then Begin All := True; I := I + 3; End;
  If AbIsW(I, 'SUBSTRING') Then Inc(I);
  If AbIsW(I, 'REGEX') Or AbIsW(I, 'PCRE') Then Begin AbWarn('REPLACE REGEX : remplacement de sous-cha'#140'ne'); Inc(I); End;
  WithP := AbFindW(I, 'WITH');
  InP := AbFindW(I, 'IN');
  If (WithP = 0) Then Begin AbUnsupported(''); Exit; End;
  If (InP > 0) And (InP < WithP) Then
  Begin
    Old := AbExpr(I, InP, V);
    Dst := AbDesig(AbTS(InP + 1), VD);
    E := AbClauseEnd(WithP + 1, '|IGNORING|RESPECTING|REPLACEMENT|IN|');
    New_ := AbExpr(WithP + 1, E, V);
  End
  Else
  Begin
    { REPLACE old WITH new INTO s }
    E := AbFindW(WithP, 'INTO');
    If E = 0 Then Begin AbUnsupported(''); Exit; End;
    Old := AbExpr(I, WithP, V);
    New_ := AbExpr(WithP + 1, E, V);
    Dst := AbDesig(AbTS(E + 1), VD);
  End;
  AbEmit(Dst + ' := AbReplace(' + Dst + ', ' + Old + ', ' + New_ + ', ' + AbBoolS(All) + ');');
End;

Procedure AbSplitSt;
Var AtP, IntoP, I, N, K : LongInt; Src, Sep, Dst : String; V : Byte;
Begin
  AbHelper('SPLIT');
  AtP := AbFindW(AbQ + 1, 'AT');
  IntoP := AbFindW(AbQ + 1, 'INTO');
  If (AtP = 0) Or (IntoP = 0) Then Begin AbUnsupported(''); Exit; End;
  Src := AbExpr(AbQ + 1, AtP, V);
  Sep := AbExpr(AtP + 1, IntoP, V);
  If AbIsW(IntoP + 1, 'TABLE') Then
  Begin
    AbUseK := True;
    AbEmit('Clear ' + AbTabRef(IntoP + 2) + ';');
    AbEmit('For AbK := 1 To AbSplitCount(' + Src + ', ' + Sep + ') Do');
    AbEmit('Begin');
    AbEmit('  Append AbSplitPart(' + Src + ', ' + Sep + ', AbK, False) To ' + AbTabRef(IntoP + 2) + ';');
    AbEmit('End;');
    Exit;
  End;
  { cibles : jusqu'a IN CHARACTER MODE }
  N := AbClauseEnd(IntoP + 1, '|IN|');
  K := 0;
  For I := IntoP + 1 To N - 1 Do
  Begin
    Inc(K);
    Dst := AbDesig(AbTS(I), V);
    AbEmit(Dst + ' := AbSplitPart(' + Src + ', ' + Sep + ', ' + AbIStr(K) + ', ' + AbBoolS(I = N - 1) + ');');
  End;
End;

{ ---------- fichiers (DATASET) ---------- }
Function AbDsVar(A, B : LongInt) : String;
Var K : LongInt; T : String;
Begin
  T := AbUp(AbSrcText(A, B));
  For K := 1 To AbNDs Do
    If AbDs[K] = T Then Begin AbDsVar := 'AbF' + AbIStr(K); Exit; End;
  If AbNDs < 16 Then Inc(AbNDs);
  AbDs[AbNDs] := T;
  AbDsVar := 'AbF' + AbIStr(AbNDs);
End;

Procedure AbOpenDataset;
Var F, E : LongInt; Fv, Fn, Mode : String; V : Byte;
Begin
  F := AbFindW(AbQ + 2, 'FOR');
  If F = 0 Then F := AbQE;
  Fv := AbDsVar(AbQ + 2, F);
  Fn := AbExpr(AbQ + 2, F, V);
  Mode := 'Reset';
  If AbIsW(F + 1, 'OUTPUT') Then Mode := 'Rewrite'
  Else If AbIsW(F + 1, 'APPENDING') Then Mode := 'Append'
  Else If AbIsW(F + 1, 'UPDATE') Then AbWarn('OPEN DATASET FOR UPDATE : ouvert en lecture');
  If AbFindW(F, 'BINARY') > 0 Then AbWarn('OPEN DATASET IN BINARY MODE : fichier texte');
  AbEmit('Assign(' + Fv + ', ' + Fn + ');');
  AbEmit(Mode + '(' + Fv + ');');
  AbEmit('If IOResult = 0 Then Sys.SubRC := 0 Else Sys.SubRC := 8;');
  E := AbFindW(F, 'MESSAGE');
  If E > 0 Then AbEmit('If Sys.SubRC <> 0 Then ' + AbDesig(AbTS(E + 1), V) + ' := ''Ouverture impossible'';');
End;

Procedure AbTransfer;
Var T, E : LongInt; X : String; V : Byte;
Begin
  T := AbFindW(AbQ + 1, 'TO');
  If T = 0 Then Begin AbUnsupported(''); Exit; End;
  E := AbClauseEnd(T + 1, '|LENGTH|NO|');
  X := AbExpr(AbQ + 1, T, V);
  AbEmit('WriteLn(' + AbDsVar(T + 1, E) + ', ' + AbToStr(X, V) + ');');
End;

Procedure AbReadDataset;
Var IntoP, E : LongInt; Fv, Dst : String; V : Byte;
Begin
  IntoP := AbFindW(AbQ + 2, 'INTO');
  If IntoP = 0 Then Begin AbUnsupported(''); Exit; End;
  Fv := AbDsVar(AbQ + 2, IntoP);
  Dst := AbDesig(AbTS(IntoP + 1), V);
  AbUseS := True;
  AbEmit('If Eof(' + Fv + ') Then Sys.SubRC := 4 Else');
  AbEmit('Begin');
  AbEmit('  ReadLn(' + Fv + ', AbS);');
  AbEmit('  ' + Dst + ' := ' + AbConv('AbS', avStr, V) + ';');
  AbEmit('  Sys.SubRC := 0;');
  AbEmit('End;');
  E := 0;
End;

{ ---------- appels ---------- }
Function AbFormIdx(Name : String) : LongInt;
Var I : LongInt; U : String;
Begin
  U := AbUp(Name);
  For I := 1 To AbNForm Do If AbForms[I] = U Then Begin AbFormIdx := I; Exit; End;
  If AbNForm < 200 Then Inc(AbNForm);
  AbForms[AbNForm] := U;
  AbFormTy[AbNForm] := Nil;
  AbFormDef[AbNForm] := False;
  AbFormIdx := AbNForm;
End;

{ type texte d'un argument (pour les parametres sans type d'une FORM) }
Function AbArgType(A, B : LongInt) : String;
Var V, ElV : Byte; Rc, El, Dc : LongInt; ElTy, X : String;
Begin
  If (B = A + 1) And (AbTK(A) = akId) Then
  Begin
    X := AbTS(A);
    If AbFindSym(AbUp(Copy(X, 1, Pos('-', X + '-') - 1))) > 0 Then
    Begin
      AbArgType := AbLikeOf(X, V, Rc, El, ElV, ElTy, Dc);
      Exit;
    End;
  End;
  X := AbExpr(A, B, V);
  AbArgType := AbTyOfV(V);
End;

Procedure AbPerform;
Var I, E, K : LongInt; Name, Args, Tys, X : String; V : Byte;
Begin
  I := AbQ + 1;
  Name := AbTS(I);
  Inc(I);
  If AbIsW(I, 'IN') And AbIsW(I + 1, 'PROGRAM') Then
  Begin
    AbWarn('PERFORM ... IN PROGRAM : routine appel'#130'e localement');
    I := I + 3;
  End;
  If AbIsW(I, 'IF') And AbIsW(I + 1, 'FOUND') Then I := I + 2;
  If AbIsW(I, 'ON') Then Begin AbWarn('PERFORM ... ON COMMIT : appel imm'#130'diat'); I := I + 2; End;
  Args := ''; Tys := '';
  While I < AbQE Do
  Begin
    If AbIsW(I, 'USING') Or AbIsW(I, 'CHANGING') Or AbIsW(I, 'TABLES') Then Begin Inc(I); Continue; End;
    E := AbOperandEnd(I);
    If AbIsSy(I, '-') Then E := AbOperandEnd(I);
    X := AbExpr(I, E, V);
    If AbIsTab(I) And (AbHdrOf(I) <> '') Then X := AbTabRef(I);
    If Args <> '' Then Args := Args + ', ';
    Args := Args + X;
    If Length(Tys) < 200 Then Tys := Tys + AbArgType(I, E) + '|';
    I := E;
  End;
  K := AbFormIdx(Name);
  If AbFormTy[K] = Nil Then AbFormTy[K] := AbNewStr(Tys);
  If Args = '' Then AbEmit(AbPasPart(Name) + ';') Else AbEmit(AbPasPart(Name) + '(' + Args + ');');
End;

Procedure AbCallFunction;
Var I, Mode, E, Fn, Tb : LongInt; Name, R, X, Fil, TabArg : String; V : Byte; First : Boolean;
Begin
  I := AbQ + 2;
  E := AbClauseEnd(I, '|DESTINATION|EXPORTING|IMPORTING|CHANGING|TABLES|EXCEPTIONS|STARTING|IN|');
  Name := AbExpr(I, E, V);
  { GUI_DOWNLOAD / GUI_UPLOAD : fichier texte <-> table }
  If (AbUp(Name) = '''GUI_DOWNLOAD''') Or (AbUp(Name) = '''GUI_UPLOAD''') Or (AbUp(Name) = '''WS_DOWNLOAD''') Or
     (AbUp(Name) = '''WS_UPLOAD''') Then
  Begin
    Fn := 0; Tb := 0;
    For I := E To AbQE - 2 Do
      If AbIsSy(I + 1, '=') Then
      Begin
        If AbIsW(I, 'FILENAME') Then Fn := I + 2;
        If AbIsW(I, 'DATA_TAB') Then Tb := I + 2;
      End;
    If (Fn > 0) And (Tb > 0) Then
    Begin
      Fil := AbExpr(Fn, Fn + 1, V);
      TabArg := AbTabRef(Tb);
      If Pos('DOWN', AbUp(Name)) > 0 Then
      Begin
        AbHelper('GUIDOWN');
        AbEmit('AbGuiDownload(' + Fil + ', ' + TabArg + ');');
      End
      Else
      Begin
        AbHelper('GUIUP');
        AbEmit('AbGuiUpload(' + Fil + ', ' + TabArg + ');');
      End;
      Exit;
    End;
  End;
  R := 'Call Function ' + Name;
  Mode := 0; First := True;
  I := E;
  While I < AbQE Do
  Begin
    If AbIsW(I, 'DESTINATION') Then
    Begin
      E := AbClauseEnd(I + 1, '|EXPORTING|IMPORTING|CHANGING|TABLES|EXCEPTIONS|');
      R := R + ' Destination ' + AbExpr(I + 1, E, V);
      I := E;
      Continue;
    End;
    If AbIsW(I, 'STARTING') Or (AbIsW(I, 'IN') And AbIsW(I + 1, 'UPDATE')) Or (AbIsW(I, 'IN') And AbIsW(I + 1, 'BACKGROUND')) Then
    Begin
      AbWarn('CALL FUNCTION asynchrone : appel synchrone');
      I := AbClauseEnd(I + 1, '|EXPORTING|IMPORTING|CHANGING|TABLES|EXCEPTIONS|DESTINATION|');
      Continue;
    End;
    If AbIsW(I, 'EXPORTING') Then Begin Mode := 1; R := R + ' Exporting'; First := True; Inc(I); Continue; End;
    If AbIsW(I, 'IMPORTING') Then Begin Mode := 2; R := R + ' Importing'; First := True; Inc(I); Continue; End;
    If AbIsW(I, 'CHANGING') Then Begin Mode := 3; R := R + ' Changing'; First := True; Inc(I); Continue; End;
    If AbIsW(I, 'TABLES') Then Begin Mode := 4; First := True; Inc(I); Continue; End;
    If AbIsW(I, 'EXCEPTIONS') Then Begin Mode := 5; R := R + ' Exceptions'; First := True; Inc(I); Continue; End;
    If (AbTK(I) = akId) And AbIsSy(I + 1, '=') Then
    Begin
      E := I + 2;
      While (E < AbQE) And Not ((AbTK(E) = akId) And AbIsSy(E + 1, '=')) And
            Not AbInList('|EXPORTING|IMPORTING|CHANGING|TABLES|EXCEPTIONS|', AbTU(E)) Do Inc(E);
      If Mode = 4 Then
        AbWarn('CALL FUNCTION ... TABLES ' + AbTS(I) + ' non transmis (Pascal/4 : IMPORTING/EXPORTING)')
      Else
      Begin
        If Mode = 5 Then X := AbTS(I + 2) Else X := AbExpr(I + 2, E, V);
        If Length(R) > 180 Then Begin AbEmit(R); R := ' '; End;
        R := R + ' ' + AbTS(I) + ' = ' + X;
      End;
      I := E;
      Continue;
    End;
    Inc(I);
  End;
  AbEmit(R + ';');
End;

{ FORM nom [TABLES ...] [USING ...] [CHANGING ...] }
Procedure AbForm;
Var I, K, Mode, ArgN, Rc, El, Dc, Sy, P, LenP : LongInt; Name, Pn, Ty, ElTy, Hdr, Tys, CallTy, Decl : String;
    V, ElV : Byte; ByVal : Boolean;
Begin
  If AbInProc Then Begin AbUnsupported('FORM imbriqu'#130'e'); Exit; End;
  I := AbQ + 1;
  Name := AbTS(I);
  Inc(I);
  K := AbFormIdx(Name);
  AbFormDef[K] := True;
  Tys := AbGet(AbFormTy[K]);
  AbSymMark := AbNSy;
  AbInProc := True;
  Hdr := '';
  Mode := 0; ArgN := 0;
  While I < AbQE Do
  Begin
    If AbIsW(I, 'TABLES') Then Begin Mode := 4; Inc(I); Continue; End;
    If AbIsW(I, 'USING') Then Begin Mode := 1; Inc(I); Continue; End;
    If AbIsW(I, 'CHANGING') Then Begin Mode := 3; Inc(I); Continue; End;
    If AbIsW(I, 'RAISING') Then Break;
    If AbTK(I) <> akId Then Begin Inc(I); Continue; End;
    Inc(ArgN);
    { VALUE(p) / REFERENCE(p) }
    Pn := AbTS(I);
    ByVal := Mode = 1;
    P := AbTN(I);
    If ((AbUp(Pn) = 'VALUE') Or (AbUp(Pn) = 'REFERENCE')) And (AbT^[P].Len <> Nil) Then
    Begin
      If AbUp(Pn) = 'REFERENCE' Then ByVal := False;
      Pn := AbT^[P].Len^;
    End;
    Inc(I);
    { type texte vu a l'appel }
    CallTy := Tys;
    For P := 2 To ArgN Do CallTy := Copy(CallTy, Pos('|', CallTy) + 1, 255);
    If Pos('|', CallTy) > 0 Then CallTy := Copy(CallTy, 1, Pos('|', CallTy) - 1) Else CallTy := '';
    Ty := '';
    V := avUnk; Rc := 0; El := 0; ElV := avUnk; ElTy := ''; Dc := 0;
    If AbIsW(I, 'TYPE') Or AbIsW(I, 'LIKE') Then
    Begin
      LenP := I;
      Ty := AbTypeAt(I, '', V, Rc, El, ElV, ElTy, Dc);
      { types generiques : ANY, STANDARD TABLE, ANY TABLE, DATA, C sans longueur... }
      If (V = avUnk) Or ((V = avTab) And (Pos('Table Of String', Ty) > 0) And Not AbIsW(I - 1, 'STRING')) Or
         ((Ty = 'AbC1') And (CallTy <> '')) Then
        If CallTy <> '' Then Ty := '';
    End
    Else If AbIsW(I, 'STRUCTURE') Then
    Begin
      Inc(I);
      Ty := AbTypeName(I, '', V, Rc, El, ElV, ElTy, Dc);
      If Mode = 4 Then Ty := 'Table Of ' + Ty;
    End;
    If Ty = '' Then
    Begin
      If CallTy <> '' Then Ty := CallTy
      Else If Mode = 4 Then Ty := 'Table Of String'
      Else Ty := 'String';
      AbTyInfo(Ty, V, Rc, El, ElV, ElTy);
      If (V = avStr) And ByVal Then Ty := 'String';
    End
    Else If (Mode = 4) And (Pos('TABLE OF', AbUp(Ty)) = 0) Then Ty := 'Table Of ' + Ty;
    AbTyInfo(Ty, V, Rc, El, ElV, ElTy);
    If V = avUnk Then V := avStr;
    If (V = avTab) Or (Mode = 4) Or (V = avRec) Then ByVal := False;
    If Pos('TABLE OF', AbUp(Ty)) > 0 Then
    Begin
      { type de parametre : table de la ligne, sans cle }
      P := Pos(' WITH ', AbUp(Ty));
      If P > 0 Then Ty := Copy(Ty, 1, P - 1);
      P := Pos('TABLE OF', AbUp(Ty));
      Ty := 'Table Of ' + Copy(Ty, P + 9, 255);
    End;
    If Hdr <> '' Then Hdr := Hdr + '; ';
    If Not ByVal Then Hdr := Hdr + 'Var ';
    Hdr := Hdr + AbPasPart(Pn) + ' : ' + Ty;
    Sy := AbAddSym(Pn, 1, V, Ty);
    AbSetSym(Sy, V, Rc, El, ElV, ElTy, Dc);
    If (V = avTab) And (Mode = 4) And (ElV = avRec) Then
    Begin
      { TABLES : la table a une ligne d'en-tete dans la routine }
      AbSy^[Sy].Hdr := True;
      AbOut(sLocV, '  ' + AbSy^[Sy].Pas + '_W : ' + ElTy + ';');
    End;
  End;
  If Hdr <> '' Then Decl := 'Procedure ' + AbPasPart(Name) + '(' + Hdr + ')' Else Decl := 'Procedure ' + AbPasPart(Name);
  AbProcHdr := Decl;
  AbProcIsFM := False;
  AbOut(sFwd, Decl + '; Forward;');
  AbCur := sBody;
  AbVarSec := sLocV;
  AbInd := 0;
  AbDoDepth := 0; AbDoMaxL := 0; AbLoopDepth := 0;
  AbNBlk := 0;
End;

{ FUNCTION nom. + interface en commentaires *" }
Procedure AbFunction;
Var K, J, Mode, Rc, El, Dc, Sy, SaveQ, SaveQE, BaseNT, BaseST, I, N : LongInt; Name, Pn, Ty, ElTy, Line, Txt : String;
    V, ElV : Byte;
Begin
  If AbInProc Then Begin AbUnsupported('FUNCTION imbriqu'#130'e'); Exit; End;
  Name := AbTS(AbQ + 1);
  AbSymMark := AbNSy;
  AbInProc := True;
  AbProcIsFM := True;
  AbHead[sFmHdr] := 0; AbTail[sFmHdr] := 0;
  AbOut(sFmHdr, 'Function Module ' + AbPasPart(Name) + ';');
  AbCur := sBody;
  AbVarSec := sLocV;
  AbInd := 0;
  AbDoDepth := 0; AbDoMaxL := 0; AbLoopDepth := 0;
  AbNBlk := 0;
  { commentaires d'interface qui suivent }
  Mode := 0;
  K := AbStIdx + 1;
  SaveQ := AbQ; SaveQE := AbQE;
  While (K <= AbNSt) And AbSt^[K].Com Do
  Begin
    Txt := AbGet(AbT^[AbStT^[AbSt^[K].A]].S);
    If (Txt = '') Or (Txt[1] <> '"') Then Break;
    AbSt^[K].Ln := -1;    { commentaire consomme }
    Delete(Txt, 1, 1);
    BaseNT := AbNT; BaseST := AbNStT;
    AbLexLine(Txt, AbCurLn);
    For I := BaseNT + 1 To AbNT Do AbAddStT(I);
    AbQ := BaseST + 1; AbQE := AbNStT + 1;
    I := AbQ;
    While I < AbQE Do
    Begin
      If AbIsW(I, 'IMPORTING') Then Begin Mode := 1; Inc(I); Continue; End;
      If AbIsW(I, 'EXPORTING') Then Begin Mode := 2; Inc(I); Continue; End;
      If AbIsW(I, 'CHANGING') Then Begin Mode := 3; Inc(I); Continue; End;
      If AbIsW(I, 'TABLES') Then Begin Mode := 4; Inc(I); Continue; End;
      If AbIsW(I, 'EXCEPTIONS') Or AbIsW(I, 'RAISING') Then Begin Mode := 5; Inc(I); Continue; End;
      If (AbTK(I) = akId) And (Mode > 0) Then
      Begin
        Pn := AbTS(I);
        N := AbTN(I);
        If ((AbUp(Pn) = 'VALUE') Or (AbUp(Pn) = 'REFERENCE')) And (AbT^[N].Len <> Nil) Then Pn := AbT^[N].Len^;
        Inc(I);
        If Mode = 5 Then
        Begin
          AbOut(sFmHdr, '  Exceptions ' + AbPasPart(Pn) + ';');
          Continue;
        End;
        V := avStr; Ty := 'String'; Rc := 0; El := 0; ElV := avUnk; ElTy := ''; Dc := 0;
        If AbIsW(I, 'TYPE') Or AbIsW(I, 'LIKE') Then Ty := AbTypeAt(I, '', V, Rc, El, ElV, ElTy, Dc)
        Else If AbIsW(I, 'STRUCTURE') Then Begin Inc(I); Ty := AbTypeName(I, '', V, Rc, El, ElV, ElTy, Dc); End;
        If Mode = 4 Then Begin Ty := 'Table Of ' + Ty; V := avTab; End;
        If V = avUnk Then Begin V := avStr; Ty := 'String'; End;
        Sy := AbAddSym(Pn, 1, V, Ty);
        AbSetSym(Sy, V, Rc, El, ElV, ElTy, Dc);
        If (V = avTab) Or (V = avRec) Then
        Begin
          AbWarn('param'#138'tre ' + Pn + ' de module fonction (table ou structure) : variable locale');
          AbOut(sLocV, '  ' + AbSy^[Sy].Pas + ' : ' + Ty + ';');
        End
        Else
        Begin
          Case Mode Of
            1 : Line := '  Importing ';
            2 : Line := '  Exporting ';
          Else
            Line := '  Changing ';
          End;
          Line := Line + AbSy^[Sy].Pas + ' : ' + Ty;
          If AbIsW(I, 'DEFAULT') Then
          Begin
            J := AbClauseEnd(I + 1, '|OPTIONAL|');
            Line := Line + ' Default ' + AbExpr(I + 1, J, V);
            I := J;
          End;
          AbOut(sFmHdr, Line + ';');
        End;
        While (I < AbQE) And (AbIsW(I, 'OPTIONAL') Or AbIsW(I, 'DEFAULT')) Do
        Begin
          If AbIsW(I, 'DEFAULT') Then I := I + 2 Else Inc(I);
        End;
        Continue;
      End;
      Inc(I);
    End;
    For I := BaseNT + 1 To AbNT Do Begin AbFreeStr(AbT^[I].S); AbFreeStr(AbT^[I].Off); AbFreeStr(AbT^[I].Len); End;
    AbNT := BaseNT; AbNStT := BaseST;
    Inc(K);
  End;
  AbQ := SaveQ; AbQE := SaveQE;
End;

{ retire les symboles locaux (les symboles de champ restent globaux) }
Procedure AbPopLocals2;
Var I, J : LongInt;
Begin
  J := AbSymMark;
  For I := AbSymMark + 1 To AbNSy Do
  Begin
    If AbSy^[I].Local Then
    Begin
      AbFreeStr(AbSy^[I].Ty);
      AbFreeStr(AbSy^[I].ElemTy);
    End
    Else
    Begin
      Inc(J);
      If J <> I Then AbSy^[J] := AbSy^[I];
    End;
  End;
  AbNSy := J;
End;

Procedure AbEndForm;
Var I : LongInt; L : String;
Begin
  If Not AbInProc Then Begin AbUnsupported('ENDFORM sans FORM'); Exit; End;
  While AbNBlk > 0 Do
  Begin
    AbWarn('bloc non ferm'#130' avant la fin de la routine');
    AbCloseEnd('End;');
    AbPop;
  End;
  If AbProcIsFM Then AbMoveSec(sFmHdr, sProc) Else AbOut(sProc, AbProcHdr + ';');
  If (AbHead[sLocV] <> 0) Or (AbDoMaxL > 0) Then
  Begin
    AbOut(sProc, 'Var');
    If AbDoMaxL > 0 Then
    Begin
      L := '  ';
      For I := 1 To AbDoMaxL Do
      Begin
        If I > 1 Then L := L + ', ';
        L := L + 'AbI' + AbIStr(I) + ', AbN' + AbIStr(I);
      End;
      AbOut(sProc, L + ' : LongInt;');
    End;
    AbMoveSec(sLocV, sProc);
  End;
  AbOut(sProc, 'Begin');
  AbMoveSec(sBody, sProc);
  AbOut(sProc, 'End;');
  AbOut(sProc, '');
  AbInProc := False;
  AbProcIsFM := False;
  AbPopLocals2;
  AbCur := AbEvSec;
  AbVarSec := sVar;
  AbInd := 0;
  AbDoDepth := 0; AbLoopDepth := 0;
End;


{ ---------- evenements ---------- }
Procedure AbEvent(Sec : LongInt);
Begin
  If AbInProc Then
  Begin
    AbWarn('routine non termin'#130'e avant un '#130'v'#130'nement');
    AbEndForm;
  End;
  While AbNBlk > 0 Do
  Begin
    AbWarn('bloc non ferm'#130' avant un '#130'v'#130'nement');
    AbCloseEnd('End;');
    AbPop;
  End;
  AbEvSec := Sec;
  AbCur := Sec;
  AbInd := 0;
  AbDoDepth := 0; AbLoopDepth := 0;
End;

{ bloc a sauter jusqu'au mot W (CLASS ... ENDCLASS, DEFINE ... END-OF-DEFINITION...) }
Procedure AbSkipBlock(W, Why : String);
Begin
  AbSkipTo := W;
  AbEmit('{ ABAP : ' + AbComText(AbSrcText(AbQ, AbQE)) + ' }');
  AbWarn(Why + ' : ' + AbSrcText(AbQ, AbQ + 3));
  Inc(AbNSkip);
End;

{ une instruction ABAP (lexemes AbQ..AbQE-1) }
Procedure AbStmt;
Var U, U2, X, Y, C : String; I, E, Sy, N : LongInt; V, VD : Byte;
Begin
  U := AbTU(AbQ);
  U2 := AbTU(AbQ + 1);
  Inc(AbNConv);
  If AbSkipTo <> '' Then
  Begin
    AbEmit('{ ABAP : ' + AbComText(AbSrcText(AbQ, AbQE)) + ' }');
    If U = AbSkipTo Then AbSkipTo := '';
    Exit;
  End;
  { programme et declarations }
  If (U = 'REPORT') Or (U = 'PROGRAM') Or (U = 'FUNCTION-POOL') Then
  Begin
    If AbProg = '' Then AbProg := AbPasPart(AbTS(AbQ + 1));
    Exit;
  End;
  If (U = 'TYPE-POOLS') Or (U = 'TYPE-POOL') Or (U = 'CLASS-POOL') Or (U = 'SELECTION-SCREEN') Or (U = 'FORMAT') Or
     (U = 'BREAK-POINT') Or (U = 'LOG-POINT') Or (U = 'RESERVE') Or (U = 'NODES') Or (U = 'BACK') Or
     (U = 'POSITION') Or (U = 'SET') And ((U2 = 'BLANK') Or (U2 = 'MARGIN')) Then
  Begin
    AbEmit('{ ABAP : ' + AbComText(AbSrcText(AbQ, AbQE)) + ' }');
    Exit;
  End;
  If U = 'INCLUDE' Then
  Begin
    If (U2 = 'TYPE') Or (U2 = 'STRUCTURE') Then Begin AbDecl(2); Exit; End;
    AbEmit('{ ABAP : ' + AbComText(AbSrcText(AbQ, AbQE)) + ' }');
    AbWarn('INCLUDE ' + AbTS(AbQ + 1) + ' : recopier le source inclus avant la conversion');
    Exit;
  End;
  If U = 'TYPES' Then Begin AbDecl(1); Exit; End;
  If (U = 'DATA') Or (U = 'CLASS-DATA') Then
  Begin
    N := AbTN(AbQ);
    If (AbT^[N].Len <> Nil) And AbIsSy(AbQ + 1, '=') Then Begin AbAssign; Exit; End;
    AbDecl(2);
    Exit;
  End;
  If U = 'STATICS' Then Begin AbDecl(4); Exit; End;
  If U = 'CONSTANTS' Then Begin AbDecl(3); Exit; End;
  If (U = 'PARAMETERS') Or (U = 'PARAMETER') Then Begin AbParam; Exit; End;
  If (U = 'SELECT-OPTIONS') Or (U = 'RANGES') Then
  Begin
    If U = 'RANGES' Then AbWarn('RANGES converti en SELECT-OPTIONS');
    AbSelOpt;
    Exit;
  End;
  If U = 'FIELD-SYMBOLS' Then Begin AbFieldSym; Exit; End;
  If U = 'TABLES' Then Begin AbTables; Exit; End;
  { evenements }
  If (U = 'INITIALIZATION') Or (U = 'LOAD-OF-PROGRAM') Then Begin AbEvent(sEvInit); Exit; End;
  If (U = 'AT') And (U2 = 'SELECTION-SCREEN') Then
  Begin
    If AbIsW(AbQ + 2, 'OUTPUT') Then AbEvent(sEvOut) Else AbEvent(sEvVal);
    Exit;
  End;
  If U = 'START-OF-SELECTION' Then Begin AbEvent(sMain); Exit; End;
  If U = 'END-OF-SELECTION' Then Begin AbEvent(sEvFin); Exit; End;
  If U = 'TOP-OF-PAGE' Then Begin AbEvent(sEvTop); Exit; End;
  If U = 'END-OF-PAGE' Then Begin AbEvent(sEvEnd); Exit; End;
  If (U = 'AT') And (U2 = 'LINE-SELECTION') Then Begin AbEvent(sEvLine); Exit; End;
  If (U = 'AT') And ((U2 = 'USER-COMMAND') Or (Copy(U2, 1, 2) = 'PF')) Then Begin AbEvent(sEvCmd); Exit; End;
  If (U = 'GET') And Not ((U2 = 'TIME') Or (U2 = 'REFERENCE') Or (U2 = 'PARAMETER') Or (U2 = 'CURSOR') Or
     (U2 = 'BIT') Or (U2 = 'RUN') Or (U2 = 'PF-STATUS')) Then
  Begin
    AbUnsupported('GET (base de donnees logique)');
    Exit;
  End;
  { routines }
  If U = 'FORM' Then Begin AbForm; Exit; End;
  If (U = 'ENDFORM') Or (U = 'ENDFUNCTION') Then Begin AbEndForm; Exit; End;
  If U = 'FUNCTION' Then Begin AbFunction; Exit; End;
  If U = 'MODULE' Then
  Begin
    If AbFindW(AbQ, 'OUTPUT') + AbFindW(AbQ, 'INPUT') > 0 Then AbSkipBlock('ENDMODULE', 'module Dynpro non converti')
    Else AbUnsupported('MODULE');
    Exit;
  End;
  If U = 'CLASS' Then
  Begin
    If (AbFindW(AbQ, 'DEFERRED') > 0) Or (AbFindW(AbQ, 'LOAD') > 0) Then AbUnsupported('CLASS')
    Else AbSkipBlock('ENDCLASS', 'classe ABAP Objets non convertie');
    Exit;
  End;
  If U = 'INTERFACE' Then Begin AbSkipBlock('ENDINTERFACE', 'interface ABAP Objets non convertie'); Exit; End;
  If U = 'METHOD' Then Begin AbSkipBlock('ENDMETHOD', 'm'#130'thode non convertie'); Exit; End;
  If U = 'DEFINE' Then Begin AbSkipBlock('END-OF-DEFINITION', 'macro non convertie'); Exit; End;
  If (U = 'PROVIDE') Then Begin AbSkipBlock('ENDPROVIDE', 'PROVIDE non converti'); Exit; End;
  { controle }
  If U = 'IF' Then
  Begin
    AbEmit('If ' + AbCond(AbQ + 1, AbQE) + ' Then');
    AbOpenBegin;
    AbPush(abkIf, '');
    Exit;
  End;
  If U = 'ELSEIF' Then
  Begin
    If Not AbIsTop(abkIf, 'ELSEIF') Then Exit;
    AbCloseEnd('End');
    AbEmit('Else If ' + AbCond(AbQ + 1, AbQE) + ' Then');
    AbOpenBegin;
    Exit;
  End;
  If U = 'ELSE' Then
  Begin
    If Not AbIsTop(abkIf, 'ELSE') Then Exit;
    AbCloseEnd('End');
    AbEmit('Else');
    AbOpenBegin;
    Exit;
  End;
  If U = 'ENDIF' Then
  Begin
    If Not AbIsTop(abkIf, 'ENDIF') Then Exit;
    AbCloseEnd('End;');
    AbPop;
    Exit;
  End;
  If U = 'CASE' Then
  Begin
    X := AbExpr(AbQ + 1, AbQE, V);
    If (AbTK(AbQ + 1) = akId) And AbIsSy(AbQ + 2, '(') Then
    Begin
      AbWarn('CASE TYPE OF non converti');
    End;
    AbPush(abkCase, X);
    Exit;
  End;
  If U = 'WHEN' Then
  Begin
    If Not AbIsTop(abkCase, 'WHEN') Then Exit;
    If AbIsW(AbQ + 1, 'OTHERS') Then
    Begin
      If AbBlkF[AbNBlk] Then
      Begin
        AbCloseEnd('End');
        AbEmit('Else');
        AbOpenBegin;
      End
      Else
      Begin
        AbEmit('If True Then');
        AbOpenBegin;
        AbBlkF[AbNBlk] := True;
      End;
      Exit;
    End;
    C := AbWhenCond(AbBlkS[AbNBlk], AbQ + 1, AbQE);
    If AbBlkF[AbNBlk] Then
    Begin
      AbCloseEnd('End');
      AbEmit('Else If ' + C + ' Then');
    End
    Else AbEmit('If ' + C + ' Then');
    AbOpenBegin;
    AbBlkF[AbNBlk] := True;
    Exit;
  End;
  If U = 'ENDCASE' Then
  Begin
    If Not AbIsTop(abkCase, 'ENDCASE') Then Exit;
    If AbBlkF[AbNBlk] Then AbCloseEnd('End;');
    AbPop;
    Exit;
  End;
  If U = 'DO' Then
  Begin
    I := AbFindW(AbQ + 1, 'TIMES');
    If AbFindW(AbQ + 1, 'VARYING') > 0 Then AbWarn('DO ... VARYING non converti');
    If I > 0 Then AbDoOpen('', AbExpr(AbQ + 1, I, V)) Else AbDoOpen('True', '');
    AbPush(abkDo, '');
    Exit;
  End;
  If U = 'WHILE' Then
  Begin
    E := AbClauseEnd(AbQ + 1, '|VARY|');
    AbDoOpen(AbCond(AbQ + 1, E), '');
    AbPush(abkWhile, '');
    Exit;
  End;
  If (U = 'ENDDO') Or (U = 'ENDWHILE') Then
  Begin
    If (AbTop <> abkDo) And (AbTop <> abkWhile) Then Begin AbIsTop(abkDo, U); Exit; End;
    AbDoClose;
    AbPop;
    Exit;
  End;
  If (U = 'LOOP') And (U2 = 'AT') Then Begin AbLoopAt; Exit; End;
  If U = 'ENDLOOP' Then
  Begin
    If Not AbIsTop(abkLoop, 'ENDLOOP') Then Exit;
    If AbBlkS[AbNBlk] = 'S' Then AbCloseEnd('End;')
    Else
    Begin
      If AbInd > 0 Then Dec(AbInd);
      AbEmit('EndLoop;');
      If AbLoopDepth > 0 Then Dec(AbLoopDepth);
    End;
    AbPop;
    Exit;
  End;
  If (U = 'AT') And ((U2 = 'FIRST') Or (U2 = 'LAST') Or (U2 = 'NEW') Or (U2 = 'END')) Then
  Begin
    If U2 = 'NEW' Then X := 'At New ' + AbPasPart(AbTS(AbQ + 2))
    Else If U2 = 'END' Then X := 'At End Of ' + AbPasPart(AbTS(AbQ + 3))
    Else If U2 = 'FIRST' Then X := 'At First' Else X := 'At Last';
    AbEmit(X + ';');
    Inc(AbInd);
    AbPush(abkAt, '');
    Exit;
  End;
  If U = 'ENDAT' Then
  Begin
    If Not AbIsTop(abkAt, 'ENDAT') Then Exit;
    If AbInd > 0 Then Dec(AbInd);
    AbEmit('EndAt;');
    AbPop;
    Exit;
  End;
  If (U = 'ON') And (U2 = 'CHANGE') Then
  Begin
    AbWarn('ON CHANGE OF non converti (bloc toujours ex'#130'cut'#130')');
    AbEmit('If True Then { ABAP : ' + AbComText(AbSrcText(AbQ, AbQE)) + ' }');
    AbOpenBegin;
    AbPush(abkIf, '');
    Exit;
  End;
  If U = 'ENDON' Then
  Begin
    If Not AbIsTop(abkIf, 'ENDON') Then Exit;
    AbCloseEnd('End;');
    AbPop;
    Exit;
  End;
  If U = 'SELECT' Then Begin AbSelect; Exit; End;
  If U = 'ENDSELECT' Then
  Begin
    If Not AbIsTop(abkSelect, 'ENDSELECT') Then Exit;
    If AbInd > 0 Then Dec(AbInd);
    AbEmit('EndSelect;');
    If AbLoopDepth > 0 Then Dec(AbLoopDepth);
    AbPop;
    Exit;
  End;
  If U = 'TRY' Then
  Begin
    AbEmit('Try');
    Inc(AbInd);
    AbPush(abkTry, '');
    Exit;
  End;
  If (U = 'CATCH') And (AbTop = abkTry) Then
  Begin
    AbHelper('CX');
    I := AbQ + 1;
    If AbIsW(I, 'BEFORE') Then I := I + 2;
    C := '';
    While (I < AbQE) And Not AbIsW(I, 'INTO') Do
    Begin
      If C <> '' Then C := C + ' Or ';
      C := C + 'AbCx(' + AbQuote(AbUp(AbTS(I))) + ')';
      Inc(I);
    End;
    If C = '' Then C := 'True';
    If AbBlkS[AbNBlk] = 'C' Then Begin AbWarn('CATCH apr'#138's CLEANUP'); Exit; End;
    If Not AbBlkF[AbNBlk] Then
    Begin
      If AbInd > 0 Then Dec(AbInd);
      AbEmit('Except');
      Inc(AbInd);
      AbEmit('If ' + C + ' Then');
      AbOpenBegin;
      AbBlkF[AbNBlk] := True;
    End
    Else
    Begin
      AbCloseEnd('End');
      AbEmit('Else If ' + C + ' Then');
      AbOpenBegin;
    End;
    Exit;
  End;
  If (U = 'CLEANUP') And (AbTop = abkTry) Then
  Begin
    If AbBlkF[AbNBlk] Then
    Begin
      AbCloseEnd('End');
      AbEmit('Else');
      AbOpenBegin;
    End
    Else
    Begin
      If AbInd > 0 Then Dec(AbInd);
      AbEmit('Except');
      Inc(AbInd);
      AbOpenBegin;
    End;
    AbBlkS[AbNBlk] := 'C';
    Exit;
  End;
  If U = 'ENDTRY' Then
  Begin
    If Not AbIsTop(abkTry, 'ENDTRY') Then Exit;
    If AbBlkS[AbNBlk] = 'C' Then
    Begin
      AbEmit('Raise Sys.Message;');
      AbCloseEnd('End;');
    End
    Else If AbBlkF[AbNBlk] Then
    Begin
      AbCloseEnd('End');
      AbEmit('Else Raise Sys.Message;');
    End
    Else
    Begin
      If AbInd > 0 Then Dec(AbInd);
      AbEmit('Except');
      Inc(AbInd);
      AbEmit('Raise Sys.Message;');
    End;
    AbCloseEnd('End;');
    AbPop;
    Exit;
  End;
  If U = 'RAISE' Then
  Begin
    I := AbQ + 1;
    If AbIsW(I, 'RESUMABLE') Then Inc(I);
    If AbIsW(I, 'EXCEPTION') Then
    Begin
      Inc(I);
      If AbIsW(I, 'TYPE') Then X := AbUp(AbTS(I + 1)) Else X := 'CX_ROOT';
    End
    Else If AbIsW(I, 'SHORTDUMP') Then X := 'CX_ROOT'
    Else X := AbUp(AbTS(I));
    AbEmit('Sys.Message := ' + AbQuote(X) + ';');
    AbEmit('Raise Sys.Message;');
    Exit;
  End;
  If U = 'EXIT' Then
  Begin
    If AbLoopDepth > 0 Then AbEmit('Break;') Else AbEmit('Exit;');
    Exit;
  End;
  If U = 'CONTINUE' Then Begin AbEmit('Continue;'); Exit; End;
  If U = 'CHECK' Then
  Begin
    If (AbQ + 2 = AbQE) And (AbTK(AbQ + 1) = akId) Then
    Begin
      Sy := AbFindSym(AbTU(AbQ + 1));
      If (Sy > 0) And (AbSy^[Sy].Kind = 5) Then Begin AbEmit('{ ABAP : ' + AbSrcText(AbQ, AbQE) + ' }'); Exit; End;
    End;
    C := AbCond(AbQ + 1, AbQE);
    If AbLoopDepth > 0 Then AbEmit('If Not ' + C + ' Then Continue;') Else AbEmit('If Not ' + C + ' Then Exit;');
    Exit;
  End;
  If (U = 'RETURN') Or (U = 'STOP') Or (U = 'REJECT') Then Begin AbEmit('Exit;'); Exit; End;
  If U = 'LEAVE' Then
  Begin
    If U2 = 'PROGRAM' Then AbEmit('Leave Program;')
    Else If (U2 = 'LIST-PROCESSING') Or (U2 = 'SCREEN') Or (U2 = 'TO') Then AbUnsupported('LEAVE (Dynpro)')
    Else AbEmit('Exit;');
    Exit;
  End;
  { listes }
  If U = 'WRITE' Then
  Begin
    If U2 = 'TO' Then Begin AbUnsupported(''); Exit; End;
    If (AbFindW(AbQ + 1, 'TO') > 0) And (AbFindW(AbQ + 1, 'TO') = AbQ + 2) Then
    Begin
      { WRITE x TO y : conversion en texte }
      AbAssignTo(AbDesig(AbTS(AbQ + 3), VD), avStr, AbQ + 1, AbQ + 2, '');
      Exit;
    End;
    AbWrite;
    Exit;
  End;
  If U = 'ULINE' Then Begin AbUseWrite := True; AbEmit('ULine;'); Exit; End;
  If U = 'SKIP' Then
  Begin
    AbUseWrite := True;
    If AbIsW(AbQ + 1, 'TO') Then AbEmit('WriteLn;')
    Else If AbQ + 1 < AbQE Then AbEmit('Skip ' + AbExpr(AbQ + 1, AbQE, V) + ';')
    Else AbEmit('Skip;');
    Exit;
  End;
  If U = 'NEW-LINE' Then Begin AbUseWrite := True; AbEmit('NewLine;'); Exit; End;
  If U = 'NEW-PAGE' Then Begin AbUseWrite := True; AbEmit('New-Page;'); Exit; End;
  If (U = 'HIDE') Or (U = 'SUM') Then Begin AbUnsupported(U); Exit; End;
  { affectations et calcul }
  If (U = 'MOVE') And (U2 <> 'EXACT') Then
  Begin
    I := AbFindW(AbQ + 1, 'TO');
    If I = 0 Then Begin AbUnsupported(''); Exit; End;
    AbAssignTo(AbDesig(AbTS(I + 1), VD), VD, AbQ + 1, I, '');
    Exit;
  End;
  If U = 'MOVE-CORRESPONDING' Then
  Begin
    I := AbFindW(AbQ + 1, 'TO');
    If I = 0 Then Begin AbUnsupported(''); Exit; End;
    X := AbDesig(AbTS(AbQ + 1), V);
    If AbIsTab(AbQ + 1) And AbIsW(I + 1, AbTU(I + 1)) And AbIsTab(I + 1) Then
    Begin
      X := AbTabRef(AbQ + 1);
      Y := AbTabRef(I + 1);
    End
    Else Y := AbDesig(AbTS(I + 1), V);
    AbEmit('Move-Corresponding ' + X + ' To ' + Y + ';');
    Exit;
  End;
  If U = 'COMPUTE' Then
  Begin
    I := AbQ + 1;
    If AbIsW(I, 'EXACT') Then Inc(I);
    If Not AbIsSy(I + 1, '=') Then Begin AbUnsupported(''); Exit; End;
    AbAssignTo(AbDesig(AbTS(I), VD), VD, I + 2, AbQE, '');
    Exit;
  End;
  If (U = 'ADD') Or (U = 'SUBTRACT') Or (U = 'MULTIPLY') Or (U = 'DIVIDE') Then
  Begin
    If U = 'ADD' Then Begin I := AbFindW(AbQ + 1, 'TO'); X := '+'; End
    Else If U = 'SUBTRACT' Then Begin I := AbFindW(AbQ + 1, 'FROM'); X := '-'; End
    Else Begin I := AbFindW(AbQ + 1, 'BY'); If U = 'MULTIPLY' Then X := '*' Else X := '/'; End;
    If I = 0 Then Begin AbUnsupported(''); Exit; End;
    If (U = 'ADD') Or (U = 'SUBTRACT') Then
      AbAssignTo(AbDesig(AbTS(I + 1), VD), VD, AbQ + 1, I, X)
    Else
      AbAssignTo(AbDesig(AbTS(AbQ + 1), VD), VD, I + 1, AbQE, X);
    Exit;
  End;
  If (U = 'ADD-CORRESPONDING') Or (U = 'SUBTRACT-CORRESPONDING') Or (U = 'MULTIPLY-CORRESPONDING') Or
     (U = 'DIVIDE-CORRESPONDING') Then
  Begin
    AbUnsupported(U);
    Exit;
  End;
  If (U = 'CLEAR') Or (U = 'REFRESH') Or (U = 'FREE') Then
  Begin
    If (U = 'REFRESH') Or ((U = 'FREE') And AbIsTab(AbQ + 1)) Then X := AbTabRef(AbQ + 1)
    Else X := AbDesig(AbTS(AbQ + 1), V);
    If AbFindW(AbQ + 1, 'WITH') > 0 Then AbWarn('CLEAR ... WITH : remise a z'#130'ro simple');
    If (U = 'FREE') And AbIsTab(AbQ + 1) Then AbEmit('Free ' + X + ';') Else AbEmit('Clear ' + X + ';');
    Exit;
  End;
  { chaines }
  If U = 'CONCATENATE' Then Begin AbConcat; Exit; End;
  If U = 'CONDENSE' Then
  Begin
    AbHelper('CONDENSE');
    X := AbDesig(AbTS(AbQ + 1), V);
    AbEmit(X + ' := AbCondense(' + X + ', ' + AbBoolS(AbFindW(AbQ + 1, 'NO-GAPS') > 0) + ');');
    Exit;
  End;
  If U = 'TRANSLATE' Then
  Begin
    X := AbDesig(AbTS(AbQ + 1), V);
    If AbIsW(AbQ + 2, 'TO') And AbIsW(AbQ + 3, 'UPPER') Then AbEmit(X + ' := Upper(' + X + ');')
    Else If AbIsW(AbQ + 2, 'TO') And AbIsW(AbQ + 3, 'LOWER') Then AbEmit(X + ' := Lower(' + X + ');')
    Else If AbIsW(AbQ + 2, 'USING') Then
    Begin
      AbHelper('TRANSLATE');
      AbEmit(X + ' := AbTranslate(' + X + ', ' + AbExpr(AbQ + 3, AbQE, V) + ');');
    End
    Else AbUnsupported('');
    Exit;
  End;
  If U = 'SHIFT' Then Begin AbShiftSt; Exit; End;
  If U = 'FIND' Then Begin AbFindSt; Exit; End;
  If U = 'SEARCH' Then Begin AbSearch; Exit; End;
  If U = 'REPLACE' Then Begin AbReplaceSt; Exit; End;
  If U = 'SPLIT' Then Begin AbSplitSt; Exit; End;
  If U = 'OVERLAY' Then Begin AbUnsupported(''); Exit; End;
  { tables internes et base de donnees }
  If U = 'APPEND' Then Begin AbAppend; Exit; End;
  If U = 'INSERT' Then Begin AbInsert; Exit; End;
  If U = 'MODIFY' Then
  Begin
    If (U2 = 'SCREEN') Or (U2 = 'LINE') Or (U2 = 'CURRENT') Then Begin AbUnsupported(''); Exit; End;
    AbModify;
    Exit;
  End;
  If U = 'DELETE' Then Begin AbDelete; Exit; End;
  If (U = 'READ') And (U2 = 'TABLE') Then Begin AbReadTable; Exit; End;
  If (U = 'READ') And (U2 = 'DATASET') Then Begin AbReadDataset; Exit; End;
  If U = 'SORT' Then Begin AbSort; Exit; End;
  If U = 'COLLECT' Then
  Begin
    I := AbFindW(AbQ + 1, 'INTO');
    If I = 0 Then AbEmit('Collect ' + AbHdrOf(AbQ + 1) + ' Into ' + AbTabRef(AbQ + 1) + ';')
    Else AbEmit('Collect ' + AbDesig(AbTS(AbQ + 1), V) + ' Into ' + AbTabRef(I + 1) + ';');
    Exit;
  End;
  If (U = 'DESCRIBE') And (U2 = 'TABLE') Then
  Begin
    I := AbFindW(AbQ + 2, 'LINES');
    If I > 0 Then AbEmit('Describe Table ' + AbTabRef(AbQ + 2) + ' Lines ' + AbDesig(AbTS(I + 1), V) + ';');
    Exit;
  End;
  If U = 'DESCRIBE' Then Begin AbUnsupported(''); Exit; End;
  If U = 'UPDATE' Then
  Begin
    If AbIsW(AbQ + 2, 'FROM') Then AbDbRec(2, AbTS(AbQ + 1), AbQ + 3)
    Else If AbIsW(AbQ + 2, 'SET') Then AbEmitSql(AbQ, AbQE, '', ';')
    Else
    Begin
      Sy := AbFindSym(U2);
      If (Sy > 0) And (AbSy^[Sy].Kind = 8) Then AbDbRec(2, AbTS(AbQ + 1), AbQ + 1) Else AbUnsupported('');
    End;
    Exit;
  End;
  If (U = 'COMMIT') Then Begin AbUseSql := True; AbEmit('Commit Work;'); Exit; End;
  If (U = 'ROLLBACK') Then Begin AbUseSql := True; AbEmit('Rollback Work;'); Exit; End;
  If (U = 'EXEC') And (U2 = 'SQL') Then
  Begin
    AbUseSql := True;
    I := AbQ + 2;
    If AbIsW(I, 'PERFORMING') Then I := I + 2;
    E := AbQE;
    If AbIsW(E - 1, 'ENDEXEC') Then Dec(E);
    AbEmit('Exec Sql');
    X := '  ';
    While I < E Do
    Begin
      Y := AbSrcText(I, I + 1);
      If Length(X) + Length(Y) > 200 Then Begin AbEmit(X); X := '  '; End;
      If (X <> '  ') And AbT^[AbTN(I)].Sp Then X := X + ' ';
      X := X + Y;
      Inc(I);
    End;
    If X <> '  ' Then AbEmit(X);
    AbEmit('EndExec;');
    Exit;
  End;
  If (U = 'OPEN') And (U2 = 'CURSOR') Then
  Begin
    I := AbFindW(AbQ + 2, 'FOR');
    If I = 0 Then Begin AbUnsupported(''); Exit; End;
    X := AbTS(I - 1);
    AbEmitSql(I + 1, AbQE, 'Open Cursor ' + AbDesig(X, V) + ' For ', ';');
    Exit;
  End;
  If (U = 'OPEN') And (U2 = 'DATASET') Then Begin AbOpenDataset; Exit; End;
  If U = 'FETCH' Then
  Begin
    I := AbFindW(AbQ + 1, 'CURSOR');
    E := AbFindW(AbQ + 1, 'INTO');
    If (I = 0) Or (E = 0) Then Begin AbUnsupported(''); Exit; End;
    AbEmitSql(E, AbQE, 'Fetch Next Cursor ' + AbDesig(AbTS(I + 1), V) + ' ', ';');
    Exit;
  End;
  If (U = 'CLOSE') And (U2 = 'CURSOR') Then Begin AbEmit('Close Cursor ' + AbDesig(AbTS(AbQ + 2), V) + ';'); Exit; End;
  If (U = 'CLOSE') And (U2 = 'DATASET') Then Begin AbEmit('Close(' + AbDsVar(AbQ + 2, AbQE) + ');'); Exit; End;
  If U = 'TRANSFER' Then Begin AbTransfer; Exit; End;
  { appels }
  If (U = 'CALL') And (U2 = 'FUNCTION') Then Begin AbCallFunction; Exit; End;
  If U = 'CALL' Then
  Begin
    AbUnsupported('CALL ' + U2);
    Exit;
  End;
  If U = 'PERFORM' Then Begin AbPerform; Exit; End;
  If U = 'SUBMIT' Then
  Begin
    X := 'Submit ' + AbTS(AbQ + 1);
    I := AbQ + 2;
    While I < AbQE Do
    Begin
      If AbIsW(I, 'WITH') And (AbTK(I + 1) = akId) And (AbIsSy(I + 2, '=') Or AbIsW(I + 2, 'EQ')) Then
      Begin
        E := AbClauseEnd(I + 3, '|WITH|AND|VIA|TO|USING|EXPORTING|');
        X := X + ' With ' + AbTS(I + 1) + ' = ' + AbExpr(I + 3, E, V);
        I := E;
      End
      Else If AbIsW(I, 'AND') And AbIsW(I + 1, 'RETURN') Then Begin X := X + ' And Return'; I := I + 2; End
      Else Inc(I);
    End;
    AbEmit(X + ';');
    Exit;
  End;
  If U = 'MESSAGE' Then
  Begin
    I := AbQ + 1;
    C := 'I';
    X := '';
    N := AbTN(I);
    If (AbTK(I) = akId) And (AbT^[N].Len <> Nil) And (Length(AbTS(I)) >= 2) And
       (Pos(UpCase(AbTS(I)[1]), 'EWISAX') > 0) And AbIsDigits(Copy(AbTS(I), 2, 3)) Then
    Begin
      { MESSAGE e001(zz) WITH a b }
      C := UpCase(AbTS(I)[1]);
      X := AbQuote(AbUp(AbT^[N].Len^) + Copy(AbTS(I), 2, 3));
      Inc(I);
    End
    Else If AbIsW(I, 'ID') Then
    Begin
      E := AbFindW(I, 'NUMBER');
      X := AbToStr(AbExpr(I + 1, AbClauseEnd(I + 1, '|TYPE|NUMBER|'), V), V);
      If E > 0 Then X := X + ' + '' '' + ' + AbToStr(AbExpr(E + 1, E + 2, V), V);
      I := AbClauseEnd(I, '|WITH|');
    End
    Else
    Begin
      E := AbClauseEnd(I, '|TYPE|WITH|DISPLAY|RAISING|INTO|');
      X := AbToStr(AbExpr(I, E, V), V);
      I := E;
    End;
    Y := '';
    While I < AbQE Do
    Begin
      If AbIsW(I, 'TYPE') Then
      Begin
        If (AbTK(I + 1) = akStr) And (AbTS(I + 1) <> '') Then C := UpCase(AbTS(I + 1)[1]);
        I := I + 2;
      End
      Else If AbIsW(I, 'WITH') Then
      Begin
        Inc(I);
        While (I < AbQE) And Not AbInList('|DISPLAY|RAISING|INTO|TYPE|', AbTU(I)) Do
        Begin
          E := AbOperandEnd(I);
          X := X + ' + '' '' + ' + AbToStr(AbExpr(I, E, V), V);
          I := E;
        End;
      End
      Else If AbIsW(I, 'INTO') Then
      Begin
        Y := AbDesig(AbTS(I + 1), V);
        I := I + 2;
      End
      Else Inc(I);
    End;
    If Y <> '' Then Begin AbEmit(Y + ' := ' + X + ';'); Exit; End;
    If (C = 'A') Or (C = 'X') Then C := 'E';
    AbEmit('Message ' + X + ' Type ''' + C + ''';');
    Exit;
  End;
  If U = 'AUTHORITY-CHECK' Then
  Begin
    X := 'Authority Check Object ' + AbExpr(AbQ + 2, AbQ + 3, V);
    I := AbQ + 3;
    While I < AbQE Do
    Begin
      If AbIsW(I, 'ID') Then
      Begin
        X := X + ' Id ' + AbExpr(I + 1, I + 2, V);
        If AbIsW(I + 2, 'DUMMY') Then Begin X := X + ' Dummy'; I := I + 3; End
        Else If AbIsW(I + 2, 'FIELD') Then Begin X := X + ' Field ' + AbExpr(I + 3, I + 4, V); I := I + 4; End
        Else I := I + 2;
      End
      Else Inc(I);
    End;
    AbEmit(X + ';');
    Exit;
  End;
  If U = 'ASSIGN' Then
  Begin
    I := AbFindW(AbQ + 1, 'TO');
    If (I = 0) Or AbIsW(AbQ + 1, 'COMPONENT') Or AbIsSy(AbQ + 1, '(') Or AbIsW(AbQ + 1, 'LOCAL') Then
    Begin
      AbUnsupported('ASSIGN dynamique');
      Exit;
    End;
    Y := AbLikeOf(AbTS(AbQ + 1), V, Sy, E, VD, C, N);
    X := AbIntoTarget(I + 1, Y, V, Sy);
    AbEmit('Assign ' + AbDesig(AbTS(AbQ + 1), V) + ' To ' + X + ';');
    Exit;
  End;
  If U = 'UNASSIGN' Then Begin AbEmit('Unassign ' + AbDesig(AbTS(AbQ + 1), V) + ';'); Exit; End;
  If (U = 'GET') And (U2 = 'TIME') Then
  Begin
    I := AbFindW(AbQ + 2, 'FIELD');
    If AbIsW(AbQ + 2, 'STAMP') Then Begin AbUnsupported('GET TIME STAMP'); Exit; End;
    If I > 0 Then AbEmit(AbDesig(AbTS(I + 1), V) + ' := Now;')
    Else AbEmit('{ ABAP : GET TIME (Sys.Date et Sys.Time) }');
    Exit;
  End;
  If (U = 'GET') And (U2 = 'REFERENCE') Then
  Begin
    I := AbFindW(AbQ + 2, 'INTO');
    If I = 0 Then Begin AbUnsupported(''); Exit; End;
    AbEmit(AbDesig(AbTS(I + 1), V) + ' := @' + AbDesig(AbTS(AbQ + 3), V) + ';');
    Exit;
  End;
  If U = 'WAIT' Then
  Begin
    I := AbFindW(AbQ + 1, 'TO');
    E := AbFindW(AbQ + 1, 'SECONDS');
    If (I > 0) And (E > 0) Then AbEmit('Wait Up To ' + AbExpr(I + 1, E, V) + ' Seconds;')
    Else AbUnsupported('');
    Exit;
  End;
  If U = 'ASSERT' Then
  Begin
    I := AbQ + 1;
    If AbFindW(I, 'CONDITION') > 0 Then I := AbFindW(I, 'CONDITION') + 1;
    AbEmit('If Not ' + AbCond(I, AbQE) + ' Then Message ''ASSERT'' Type ''E'';');
    Exit;
  End;
  If (U = 'SET') Or (U = 'GET') Or (U = 'CREATE') Or (U = 'EXPORT') Or (U = 'IMPORT') Or (U = 'CONVERT') Or
     (U = 'COMMUNICATION') Or (U = 'SUPPLY') Or (U = 'CONTEXTS') Or (U = 'DEMAND') Or (U = 'EDITOR-CALL') Or
     (U = 'SYNTAX-CHECK') Or (U = 'GENERATE') Or (U = 'SCROLL') Or (U = 'WINDOW') Or (U = 'PRINT-CONTROL') Or
     (U = 'FREE') Or (U = 'RECEIVE') Or (U = 'ENDCLASS') Or (U = 'ENDMETHOD') Or (U = 'ENDMODULE') Then
  Begin
    AbUnsupported('');
    Exit;
  End;
  { affectation }
  If AbIsSy(AbQ + 1, '=') Or AbIsSy(AbQ + 1, '+=') Or AbIsSy(AbQ + 1, '-=') Or AbIsSy(AbQ + 1, '*=') Or AbIsSy(AbQ + 1, '/=') Or
     AbIsSy(AbQ + 1, '?=') Then
  Begin
    If (AbTK(AbQ) = akId) And (Pos('->', AbSrcText(AbQ, AbQE)) = 0) And (Pos('=>', AbSrcText(AbQ, AbQE)) = 0) Then
    Begin
      AbAssign;
      Exit;
    End;
  End;
  { appel fonctionnel ou de methode }
  AbUnsupported('');
End;

{ ---------- assemblage du programme Pascal/4 ---------- }
Procedure AbEmitEvent(Sec : LongInt; Name : String);
Begin
  If AbHead[Sec] = 0 Then Exit;
  AbOut(sOut, 'On ' + Name);
  AbOut(sOut, 'Begin');
  AbMoveSec(Sec, sOut);
  AbOut(sOut, 'End;');
  AbOut(sOut, '');
End;

Procedure AbAssemble;
Var I, K, N : LongInt; L, Ty : String;
Begin
  AbOut(sOut, '{ ' + AbProg + '.P4 - programme converti d''ABAP/4 en Pascal/4 par Pascal/4 Developer');
  If AbSrcName <> '' Then AbOut(sOut, '  Source ABAP : ' + AbSrcName);
  AbOut(sOut, '  Instructions : ' + AbIStr(AbNConv) + ', non converties : ' + AbIStr(AbNSkip) +
              ', avertissements : ' + AbIStr(AbNWarn));
  AbOut(sOut, '}');
  AbOut(sOut, 'Program ' + AbProg + ';');
  If AbTitle <> '' Then AbOut(sOut, 'Title ' + AbQuote(AbTitle) + ';');
  AbMoveSec(sHead, sOut);
  AbOut(sOut, '');
  If (AbHead[sTypeC] <> 0) Or (AbHead[sType] <> 0) Then
  Begin
    AbOut(sOut, 'Type');
    AbMoveSec(sTypeC, sOut);
    AbMoveSec(sType, sOut);
    AbOut(sOut, '');
  End;
  If AbHead[sConst] <> 0 Then
  Begin
    AbOut(sOut, 'Const');
    AbMoveSec(sConst, sOut);
    AbOut(sOut, '');
  End;
  If AbUseSql Then
  Begin
    AbOut(sOut, 'Database SQLite ' + AbQuote(AbProg + '.db') + ';');
    AbOut(sOut, '');
  End;
  If AbHead[sPar] <> 0 Then
  Begin
    AbOut(sOut, 'Parameters');
    AbMoveSec(sPar, sOut);
  End;
  If AbHead[sSel] <> 0 Then
  Begin
    AbOut(sOut, 'SelectOptions');
    AbMoveSec(sSel, sOut);
  End;
  If (AbHead[sPar] <> 0) Or (AbHead[sSel] <> 0) Then AbOut(sOut, '');
  { variables generees }
  If AbUseSyIndex Then AbOut(sVar, '  SyIndex : LongInt;');
  If AbDoMaxG > 0 Then
  Begin
    L := '  ';
    For I := 1 To AbDoMaxG Do
    Begin
      If I > 1 Then L := L + ', ';
      L := L + 'AbI' + AbIStr(I) + ', AbN' + AbIStr(I);
    End;
    AbOut(sVar, L + ' : LongInt;');
  End;
  If AbUseRc Then AbOut(sVar, '  AbRc : LongInt;');
  If AbUseFd Then AbOut(sVar, '  AbFdPos : LongInt;');
  If AbUseK Then AbOut(sVar, '  AbK : LongInt;');
  If AbUseS Then AbOut(sVar, '  AbS : String;');
  For I := 1 To AbNDs Do AbOut(sVar, '  AbF' + AbIStr(I) + ' : Text;');
  If Pos('|FDEL|', AbHelpUsed) > 0 Then AbOut(sVar, '  AbFDel : Text;');
  For I := 1 To AbNWa Do AbOut(sVar, '  AbWa' + AbIStr(I) + ' : ' + AbWaTy[I] + ';');
  If AbHead[sVar] <> 0 Then
  Begin
    AbOut(sOut, 'Var');
    AbMoveSec(sVar, sOut);
    AbOut(sOut, '');
  End;
  N := 0;
  For I := 1 To AbNSy Do
    If AbSy^[I].Kind = 6 Then
    Begin
      If N = 0 Then AbOut(sOut, 'Field-Symbols');
      Inc(N);
      Ty := AbGet(AbSy^[I].Ty);
      If AbSy^[I].Generic Then
      Begin
        AbWarn('symbole de champ ' + AbSy^[I].Name + ' g'#130'n'#130'rique : type String');
        Ty := 'String';
      End;
      AbOut(sOut, '  ' + AbSy^[I].Pas + ' : ' + Ty + ';');
    End;
  If N > 0 Then AbOut(sOut, '');
  If AbHead[sHelp] <> 0 Then
  Begin
    AbOut(sOut, '{ ---- aides de la conversion ABAP/4 ---- }');
    AbMoveSec(sHelp, sOut);
    AbOut(sOut, '');
  End;
  { routines appelees mais absentes du source : coquilles vides }
  For K := 1 To AbNForm Do
    If Not AbFormDef[K] Then
    Begin
      AbWarn('FORM ' + AbForms[K] + ' absente du source : routine vide');
      L := AbGet(AbFormTy[K]);
      Ty := ''; N := 0;
      While Pos('|', L) > 0 Do
      Begin
        Inc(N);
        If Ty <> '' Then Ty := Ty + '; ';
        If Pos('TABLE OF', AbUp(Copy(L, 1, Pos('|', L) - 1))) > 0 Then
          Ty := Ty + 'Var P' + AbIStr(N) + ' : ' + Copy(L, 1, Pos('|', L) - 1)
        Else If Pos('ABC', AbUp(Copy(L, 1, 3))) = 1 Then Ty := Ty + 'P' + AbIStr(N) + ' : String'
        Else Ty := Ty + 'P' + AbIStr(N) + ' : ' + Copy(L, 1, Pos('|', L) - 1);
        Delete(L, 1, Pos('|', L));
      End;
      If Ty <> '' Then L := 'Procedure ' + AbPasPart(AbForms[K]) + '(' + Ty + ');'
      Else L := 'Procedure ' + AbPasPart(AbForms[K]) + ';';
      AbOut(sProc, '{ FORM absente du source ABAP }');
      AbOut(sProc, L);
      AbOut(sProc, 'Begin');
      AbOut(sProc, 'End;');
      AbOut(sProc, '');
    End;
  If AbHead[sFwd] <> 0 Then
  Begin
    AbMoveSec(sFwd, sOut);
    AbOut(sOut, '');
  End;
  AbMoveSec(sProc, sOut);
  { evenements }
  If (AbHead[sInit] <> 0) Then
  Begin
    { valeurs initiales avant INITIALIZATION }
    AbMoveSec(sEvInit, sInit);
    AbMoveSec(sInit, sEvInit);
  End;
  AbEmitEvent(sEvInit, 'Initialization');
  AbEmitEvent(sEvOut, 'BeforeOutput');
  AbEmitEvent(sEvVal, 'Validate');
  AbEmitEvent(sEvTop, 'PageHeader');
  AbEmitEvent(sEvEnd, 'PageFooter');
  AbEmitEvent(sEvLine, 'LineSelect');
  AbEmitEvent(sEvCmd, 'Command');
  If (AbHead[sEvFin] <> 0) And AbUseWrite Then AbOut(sEvFin, '  NewLine;');
  AbEmitEvent(sEvFin, 'Finish');
  AbOut(sOut, 'Begin');
  AbMoveSec(sMain, sOut);
  If AbUseWrite Then AbOut(sOut, '  NewLine;');
  AbOut(sOut, 'End.');
End;

{ ---------- interface du convertisseur ---------- }
Var
  AbSrcLn : LongInt;
  AbReady : Boolean;

Procedure AbInit;
Var I : LongInt;
Begin
  If Not AbReady Then
  Begin
    New(AbT); New(AbSy); New(AbFl); New(AbPool); New(AbNx); New(AbSt); New(AbStT);
    AbReady := True;
  End;
  AbNT := 0; AbNSy := 0; AbNFl := 0; AbNPool := 0; AbNSt := 0; AbNStT := 0; AbNWarn := 0; AbNConv := 0; AbNSkip := 0;
  For I := 1 To AbMaxSec Do Begin AbHead[I] := 0; AbTail[I] := 0; End;
  For I := 1 To 255 Do AbCUsed[I] := False;
  For I := 0 To 14 Do AbPUsed[I] := False;
  AbProg := ''; AbTitle := ''; AbSrcName := '';
  AbSrcLn := 0; AbInd := 0; AbInProc := False; AbProcIsFM := False; AbNBlk := 0;
  AbDoDepth := 0; AbDoMaxG := 0; AbDoMaxL := 0; AbLoopDepth := 0;
  AbUseSyIndex := False; AbUseSql := False; AbUseWrite := False; AbUseK := False; AbUseRc := False; AbUseS := False;
  AbUseFd := False;
  AbHelpUsed := ''; AbRecDepth := 0; AbEvSec := sMain; AbCur := sMain; AbVarSec := sVar;
  AbNForm := 0; AbNDs := 0; AbNWa := 0; AbSkipTo := ''; AbNPend := 0; AbSymMark := 0;
End;

{ libere la memoire du travail precedent (le resultat AbHead[sOut] aussi) }
Procedure AbClear;
Var I : LongInt;
Begin
  If Not AbReady Then Exit;
  For I := 1 To AbNT Do Begin AbFreeStr(AbT^[I].S); AbFreeStr(AbT^[I].Off); AbFreeStr(AbT^[I].Len); End;
  For I := 1 To AbNSy Do Begin AbFreeStr(AbSy^[I].Ty); AbFreeStr(AbSy^[I].ElemTy); End;
  For I := 1 To AbNFl Do AbFreeStr(AbFl^[I].Ty);
  For I := 1 To AbNPool Do AbFreeStr(AbPool^[I]);
  For I := 1 To AbNWarn Do AbFreeStr(AbWarnS[I]);
  For I := 1 To AbNForm Do AbFreeStr(AbFormTy[I]);
  For I := 1 To AbNPend Do AbFreeStr(AbPend[I]);
  AbNT := 0; AbNSy := 0; AbNFl := 0; AbNPool := 0; AbNWarn := 0; AbNForm := 0; AbNPend := 0;
End;

Procedure AbAddLine(S : String);
Var I : LongInt;
Begin
  Inc(AbSrcLn);
  For I := 1 To Length(S) Do If S[I] = #9 Then S[I] := ' ';
  AbLexLine(S, AbSrcLn);
End;

{ convertit le source ABAP charge par AbAddLine ; Name : nom du fichier (programme par defaut) }
Procedure AbRun(Name : String);
Var K, I : LongInt; T : String;
Begin
  AbSrcName := Name;
  AbSplitStmts;
  For K := 1 To AbNSt Do
  Begin
    AbStIdx := K;
    AbQ := AbSt^[K].A; AbQE := AbSt^[K].B; AbCurLn := AbSt^[K].Ln;
    If AbCurLn < 0 Then Continue;
    If AbSt^[K].Com Then
    Begin
      T := AbGet(AbT^[AbStT^[AbQ]].S);
      { commentaires d'en-tete (rien d'autre n'est encore produit) : sous
        la ligne Program }
      I := sType;
      While (I < sOut) And (AbHead[I] = 0) Do Inc(I);
      If (I = sOut) And (AbNPend = 0) Then
      Begin
        AbOut(sHead, '{' + ' ' + AbComText(T) + ' }');
        Continue;
      End;
      If AbNPend < 64 Then
      Begin
        Inc(AbNPend);
        AbPend[AbNPend] := AbNewStr(' ' + AbComText(T));
      End;
      Continue;
    End;
    AbStmt;
  End;
  If AbInProc Then Begin AbWarn('ENDFORM manquant'); AbEndForm; End;
  While AbNBlk > 0 Do
  Begin
    AbWarn('bloc non ferm'#130' a la fin du source');
    AbCloseEnd('End;');
    AbPop;
  End;
  If AbRecDepth > 0 Then AbWarn('BEGIN OF sans END OF');
  If AbNPend > 0 Then AbOut(sMain, '');
  If AbProg = '' Then
  Begin
    T := Name;
    I := Length(T);
    While (I > 0) And (T[I] <> '\') And (T[I] <> '/') And (T[I] <> ':') Do Dec(I);
    T := Copy(T, I + 1, 255);
    If Pos('.', T) > 0 Then T := Copy(T, 1, Pos('.', T) - 1);
    If T = '' Then T := 'Converti';
    AbProg := AbPasPart(T);
  End;
  AbAssemble;
End;

{ ==================================================================== }
{ Importer ABAP/4, modeles, reference du langage                        }
{ ==================================================================== }

{ document neuf (fenetre d'edition) rempli par l'appelant ; Cap : lignes prevues }
Function NewFilledDoc(Cap : LongInt) : LongInt;
Var W : LongInt;
Begin
  NewFilledDoc := -1;
  W := NewWin(WK_EDIT);
  If W < 0 Then Exit;
  If Not DocInit(W, MaxI(512, Cap + 64)) Then
  Begin
    Wins[W].Used := False;
    ShowMsg(Acc('M^emoire insuffisante.'), 'Pascal/4 Developer', MB_OK Or MB_ERROR);
    Exit;
  End;
  NewFilledDoc := W;
End;

{ programme ABAP/4 N -> nouveau document Pascal/4 (NOM.P4, modifie) ;
  avertissements dans la fenetre Messages (double clic : la ligne ABAP) }
Procedure ImportAbap(N : String);
Var F : Text; S, Dst : String; W, I, K, R : LongInt;
Begin
  N := FullPath(Trim(N));
  If Not FileExists(N) Then
  Begin
    ShowMsg(Acc('Fichier introuvable : ') + N, 'Importer ABAP/4', MB_OK Or MB_ERROR);
    Exit;
  End;
  If FileSizeOf(N) > 1500000 Then
  Begin
    ShowMsg(Acc('Le programme ABAP/4 est trop grand (1,5 Mo au plus).'), 'Importer ABAP/4', MB_OK Or MB_ERROR);
    Exit;
  End;
  SetWait(True);
  StatusMsg := 'Conversion de ' + NameOf(N) + ' en Pascal/4...';
  InvRect(0, WorkH, CW, CH);
  Dummy := WinUpdateWindow(Client);
  AbClear;
  AbInit;
  Assign(F, N);
  {$I-} Reset(F); {$I+}
  R := IOResult;
  If R <> 0 Then
  Begin
    SetWait(False);
    ShowMsg(Acc('Lecture impossible : ') + N, 'Importer ABAP/4', MB_OK Or MB_ERROR);
    Exit;
  End;
  While Not EOF(F) Do
  Begin
    ReadLn(F, S);
    AbAddLine(S);
  End;
  Close(F);
  AbRun(NameOf(N));
  { le resultat : nouvelle fenetre }
  W := NewFilledDoc(AbNPool);
  If W < 0 Then
  Begin
    AbClear;
    SetWait(False);
    Exit;
  End;
  I := AbHead[sOut]; K := 0;
  While I <> 0 Do
  Begin
    If Not DocIns(W, K, ExpandTabs(AbPool^[I]^)) Then Break;
    Inc(K);
    I := AbNx^[I];
  End;
  If K = 0 Then If DocIns(W, 0, '') Then ;
  Dst := ChangeExt(N, '.P4');
  If Not DirWritable(DirOf(Dst)) Then Dst := WorkDir + NameOf(Dst);
  If FindDoc(Dst) >= 0 Then Dst := WorkDir + 'IMPORT' + IStr(UntitledSeq + 1) + '.P4';
  Wins[W].FileName := Dst;
  Wins[W].Modified := True;
  { messages : avertissements de la conversion }
  LastAbap := N;
  MsgClear;
  MsgAdd('Importation ABAP/4 : ' + N + ' -> ' + Dst, -1);
  MsgK := 2;
  For I := 1 To AbNWarn Do
    MsgAdd(NameOf(N) + '(' + IStr(AbWarnLn[I]) + ') Avertissement : ' + AbWarnS[I]^, AbWarnLn[I]);
  MsgK := 0;
  S := IStr(AbNConv) + Acc(' instruction(s) convertie(s), ') + IStr(AbNSkip) + ' non convertie(s), ' +
       IStr(AbNWarn) + ' avertissement(s) ; ' + NStr(K) + Acc(' lignes Pascal/4 produites.');
  MsgAdd(S, -1);
  MsgAdd(Acc('Enregistrez (F2) puis compilez (F9) ; Maj+F9 v^erifie la syntaxe.'), -1);
  AbClear;
  SetWait(False);
  If AbNWarn > 0 Then ShowMessages;
  Wins[W].CX := 0; Wins[W].CY := 0;
  Activate(W);
  StatusMsg := Acc('Import^e : ') + NameOf(Dst) + ' - ' + S;
  Redraw;
End;

{ --- modeles de programmes (Fichier, Nouveau a partir d'un modele) --- }
{ TplText : les lignes des modeles ; une ligne '@' + nom commence un modele }
Const
  TPL_LINES = 278;
  TplText : Array[1..TPL_LINES] Of String[100] = (
    '@Programme simple (types DECIMAL et DATE)',
    '{ CALCUL - programme Pascal/4 }',
    'Program Calcul;',
    '',
    'Var',
    '  I : Integer;',
    '  Total : Decimal[12, 2];',
    '  Jour : Date;',
    '',
    'Begin',
    '  Total := 0;',
    '  For I := 1 To 10 Do Total := Total + I * 1.25;',
    '  Jour := Sys.Date;',
    '  WriteLn(''Total : '', Total);',
    '  WriteLn(''Date : '', Jour);',
    'End.',
    '@Rapport (en-t'#136'te, d'#130'tail, sous-totaux, pied)',
    '{ RAPPORT - rapport : table interne, en-tete, detail, sous-totaux, pied }',
    'Program Rapport;',
    '',
    'Type',
    '  TLigne = Record',
    '    Region : String[4];',
    '    Client : String[20];',
    '    Montant : Decimal[12, 2];',
    '  End;',
    '',
    'Var',
    '  Tab : Standard Table Of TLigne;',
    '  L : TLigne;',
    '',
    'Report RVentes;',
    '  Title ''Ventes par region'';',
    '  PageWidth 60;',
    '  Data Tab Into L;',
    '  Sort By Region, Client;',
    '  Header',
    '  Begin',
    '    WriteLn(''Region Client               Montant'');',
    '  End;',
    '  Detail',
    '  Begin',
    '    WriteLn(Region:6, '' '', Client:20, '' '', Montant:10:2);',
    '  End;',
    '  Subtotal By Region',
    '  Begin',
    '    WriteLn(''  Total '', Region, '' : '', Sum(Montant):10:2);',
    '  End;',
    '  Footer',
    '  Begin',
    '    ULine;',
    '    WriteLn(''Total general : '', Sum(Montant):10:2, '' ('', Count(*), '' lignes)'');',
    '  End;',
    'End;',
    '',
    'Procedure Ajouter(R, C : String; M : Double);',
    'Begin',
    '  L.Region := R; L.Client := C; L.Montant := M;',
    '  Append L To Tab;',
    'End;',
    '',
    'Begin',
    '  Ajouter(''EST'', ''Alpha'', 150.50);',
    '  Ajouter(''OUES'', ''Beta'', 75.25);',
    '  Ajouter(''EST'', ''Gamma'', 320.00);',
    '  Print RVentes;',
    'End.',
    '@Table persistante et SQL (SQLite)',
    '{ CLIENTS - table persistante et SQL integre (base SQLite T3.DB) }',
    'Program Clients;',
    '',
    'Table Client Name ''clients'';',
    '  No : Integer Key;',
    '  Nom : String[30] Label ''Nom'';',
    '  Ville : String[20];',
    'End;',
    '',
    'Database SQLite ''CLIENTS.DB'';',
    '',
    'Var',
    '  C : Client;',
    '  Tab : Standard Table Of Client;',
    '  N : Integer;',
    '',
    'Begin',
    '  Exec Sql',
    '    CREATE TABLE IF NOT EXISTS clients (no INTEGER PRIMARY KEY, nom TEXT, ville TEXT)',
    '  EndExec;',
    '  Delete From clients Where no > 0;',
    '  For N := 1 To 3 Do',
    '  Begin',
    '    C.No := N;',
    '    C.Nom := ''Client '' + IntStr(N);',
    '    C.Ville := ''Montreal'';',
    '    Insert Client From C;',
    '  End;',
    '  Commit Work;',
    '  Select * From clients Into Table Tab Order By no;',
    '  WriteLn(''Clients lus : '', Sys.DBCount);',
    '  Loop At Tab Into C;',
    '    WriteLn(C.No:3, '' '', C.Nom, '' ('', C.Ville, '')'');',
    '  EndLoop;',
    '  Select Count(*) From clients Into N;',
    '  WriteLn(''Nombre : '', N);',
    'End.',
    '@Domaines et r'#138'gles de validation',
    '{ PRODUITS - domaines et regles de validation }',
    'Program Produits;',
    '',
    'Domain Montant = Decimal[12, 2] Minimum 0 Description ''Montant'';',
    'Domain CodeProduit = String[6] Pattern ''[A-Z][A-Z0-9]*'' Required;',
    '',
    'Type',
    '  TProduit = Record',
    '    Code : CodeProduit;',
    '    Nom : String[30] Required;',
    '    Prix : Montant;',
    '    Stock : Integer Range 0 To 9999 Default 0;',
    '  End;',
    '',
    'Var',
    '  P : TProduit;',
    '',
    'Validate TProduit.Prix;',
    'Begin',
    '  If Prix > 10000 Then Message ''Prix trop eleve'' Type ''E'';',
    'End;',
    '',
    'Begin',
    '  P.Code := ''A100'';',
    '  P.Nom := ''Marteau'';',
    '  P.Prix := 19.95;',
    '  Try',
    '    Validate P;',
    '    WriteLn(''Produit valide : '', P.Code, '' '', P.Nom, '' '', P.Prix);',
    '  Except',
    '    WriteLn(''Refuse : '', Sys.Message);',
    '  End;',
    '  P.Prix := 20000;',
    '  Try',
    '    Validate P;',
    '    WriteLn(''Produit valide'');',
    '  Except',
    '    WriteLn(''Refuse : '', Sys.Message);',
    '  End;',
    'End.',
    '@'#144'cran de s'#130'lection et '#130'v'#130'nements',
    '{ SELECTION - ecran de selection et evenements',
    '  Ecran de selection : F8 execute ; /BATCH PMAX=50 : sans ecran }',
    'Program Selection;',
    'Title ''Selection des articles'';',
    '',
    'Parameters',
    '  PMax : Integer Default 100 Range 1 To 1000 Label ''Montant maximal'';',
    '  PDetail : Boolean Default ''X'' Label ''Detail'';',
    '',
    'SelectOptions',
    '  SCode : String[5] Label ''Code'';',
    '',
    'Var',
    '  I : Integer;',
    '  Code : String[5];',
    '',
    'On Initialization',
    'Begin',
    '  WriteLn(''Initialisation'');',
    'End;',
    '',
    'On Validate',
    'Begin',
    '  If PMax < 10 Then Message ''Montant trop petit'' Type ''E'';',
    'End;',
    '',
    'On Finish',
    'Begin',
    '  WriteLn(''Fin du traitement'');',
    'End;',
    '',
    'Begin',
    '  WriteLn(''Maximum : '', PMax);',
    '  For I := 1 To 5 Do',
    '  Begin',
    '    Code := ''A'' + IntStr(I);',
    '    If Code In SCode Then',
    '      If PDetail Then WriteLn(''Code retenu : '', Code);',
    '  End;',
    'End.',
    '@Transaction (annulation en cas d''erreur)',
    '{ VIREMENT - transaction : les modifications sont annulees en cas d''erreur }',
    'Program Virement;',
    '',
    'Table Compte Name ''comptes'';',
    '  No : Integer Key;',
    '  Solde : Decimal[14, 2];',
    'End;',
    '',
    'Database SQLite ''COMPTES.DB'';',
    '',
    'Var',
    '  C : Compte;',
    '  Montant : Decimal[14, 2];',
    '',
    'Begin',
    '  Exec Sql',
    '    CREATE TABLE IF NOT EXISTS comptes (no INTEGER PRIMARY KEY, solde REAL)',
    '  EndExec;',
    '  Delete From comptes Where no > 0;',
    '  C.No := 1; C.Solde := 500; Insert Compte From C;',
    '  C.No := 2; C.Solde := 100; Insert Compte From C;',
    '  Commit Work;',
    '  Montant := 250;',
    '  Transaction',
    '    Update comptes Set solde = solde - :Montant Where no = 1;',
    '    Select Single * From comptes Into C Where no = 2;',
    '    If C.Solde < 0 Then Message ''Solde negatif'' Type ''E'';',
    '    Update comptes Set solde = solde + :Montant Where no = 2;',
    '    Commit Work;',
    '    WriteLn(''Virement effectue'');',
    '  Except',
    '    WriteLn(''Virement annule : '', Sys.Message);',
    '  End;',
    '  Select Single * From comptes Into C Where no = 1;',
    '  WriteLn(''Compte 1 : '', C.Solde);',
    'End.',
    '@Module fonction (CALL FUNCTION, RFC)',
    '{ TAXES - module fonction (appel local ou a distance par RFC) }',
    'Program Taxes;',
    '',
    'Function Module Taxe;',
    '  Importing Montant : Double; Province : String[2] Default ''QC'';',
    '  Exporting Taxe : Double; Texte : String[60];',
    'Begin',
    '  If Province = ''QC'' Then Taxe := Round(Montant * 0.14975, 2)',
    '  Else Taxe := Round(Montant * 0.13, 2);',
    '  Texte := ''Taxe '' + Province;',
    'End;',
    '',
    'Var',
    '  T : Double;',
    '  S : String[60];',
    '',
    'Begin',
    '  Call Function ''TAXE'' Exporting Montant = 100.0 Province = ''ON'' Importing Taxe = T Texte = S;',
    '  WriteLn(S, '' : '', T:8:2, '' rc='', Sys.SubRC);',
    'End.',
    '@'#144'cran et formulaire de saisie',
    '{ SAISIE - ecran (disposition libre) et formulaire (disposition automatique) }',
    'Program Saisie;',
    '',
    'Var',
    '  Nom : String[30];',
    '  Ville : String[20];',
    '',
    'Form Fiche;',
    '  Title ''Fiche client'';',
    '  Field Code : String[6] Required Label ''Code'';',
    '  Field Courriel : String[40] Pattern ''.*@.*'' Label ''Courriel'';',
    '  Field Age : Integer Range 0 To 120 Label ''Age'';',
    '  Button OK Caption ''Enregistrer'';',
    '  Button CANCEL Caption ''Annuler'';',
    'End;',
    '',
    'Screen Accueil;',
    '  Title ''Client'';',
    '  Text ''Saisie du client'' At 1, 2;',
    '  Box ''Adresse'' At 3, 2 Size 5, 40;',
    '  Field Nom At 4, 4 Width 30 Label ''Nom'';',
    '  Field Ville At 5, 4 Width 20 Label ''Ville'';',
    '  Button OK Caption ''Continuer'' At 9, 2;',
    '  Button CANCEL Caption ''Annuler'' At 9, 16;',
    'End;',
    '',
    'Begin',
    '  Call Screen Accueil;',
    '  WriteLn(''Commande : '', Sys.UCommand, '' Nom : '', Nom);',
    '  Call Screen Fiche;',
    '  WriteLn(''Fiche : '', Sys.UCommand, '' '', Fiche.Code);',
    'End.');


Function TplCount : LongInt;
Var K, N : LongInt;
Begin
  N := 0;
  For K := 1 To TPL_LINES Do
    If (Length(TplText[K]) > 0) And (TplText[K][1] = '@') Then Inc(N);
  TplCount := N;
End;

Function TplName(I : LongInt) : String;
Var K, N : LongInt;
Begin
  TplName := '';
  N := 0;
  For K := 1 To TPL_LINES Do
    If (Length(TplText[K]) > 0) And (TplText[K][1] = '@') Then
    Begin
      Inc(N);
      If N = I Then
      Begin
        TplName := Copy(TplText[K], 2, 255);
        Exit;
      End;
    End;
End;

{ nouveau document a partir du modele I (1..TplCount) }
Procedure NewFromTpl(I : LongInt);
Var K, N, W, L : LongInt; On : Boolean;
Begin
  W := NewFilledDoc(64);
  If W < 0 Then Exit;
  N := 0; L := 0; On := False;
  For K := 1 To TPL_LINES Do
  Begin
    If (Length(TplText[K]) > 0) And (TplText[K][1] = '@') Then
    Begin
      Inc(N);
      On := N = I;
    End
    Else If On Then
    Begin
      If Not DocIns(W, L, TplText[K]) Then Break;
      Inc(L);
    End;
  End;
  If L = 0 Then If DocIns(W, 0, '') Then ;
  Inc(UntitledSeq);
  Wins[W].Untitled := UntitledSeq;
  Wins[W].Modified := True;
  Activate(W);
  StatusMsg := Acc('Nouveau programme d''apr^gs le mod^gle : ') + TplName(I);
  Redraw;
End;

{ --- reference du langage (Aide, Langage Pascal/4) --- }
Const
  REF_LINES = 99;
  RefText : Array[1..REF_LINES] Of String[100] = (
    '{ Langage Pascal/4 - reference (Aide de Pascal/4 Developer) }',
    '',
    'Pascal/4 est au Pascal ce qu''ABAP/4 est au langage de quatrieme generation',
    'de SAP : un Pascal ordinaire (celui d''OS2PC : Turbo Pascal 7, Try/Except)',
    'auquel s''ajoutent les instructions d''un langage de gestion. PASCAL4 traduit',
    'un programme Pascal/4 (.P4) en un programme Pascal complet, puis appelle',
    'OS2PC pour produire l''executable OS/2 (.EXE, PE ou LX avec /LX).',
    '',
    'Utilisation :',
    '  PASCAL4 [options] source[.P4] [sortie.EXE]',
    '  /P traduire seulement, /K garder le .PAS traduit, /S syntaxe seulement,',
    '  /C:chemin compilateur OS2PC, /LX executable LX, /D:sym symbole,',
    '  /RT:fichier runtime externe, /RTOUT:fichier ecrire le runtime integre,',
    '  /U identificateurs inconnus en avertissement, /Q silencieux, /V details,',
    '  /PRG progression d''OS2PC (-PRG) pour l''EDI Pascal/4 Developer.',
    'Les messages d''erreur ont la forme  SOURCE.P4(ligne) Erreur : texte  (lus',
    'par l''EDI Pascal/4 Developer). Code de sortie : 0 succes, 1 erreurs du',
    'programme, 2 probleme de fichier ou d''option.',
    '',
    'Le langage (mots-cles contextuels : un identificateur declare par le',
    'programme garde son sens Pascal ; APPEND(F) reste l''Append de Turbo Pascal) :',
    '',
    'Types de gestion',
    '  DECIMAL[p, s], NUMERIC[p, s], CURRENCY[p, s, ''CAD''], QUANTITY[p, s, ''KG''],',
    '  DATE, TIME, DATETIME, TIMESTAMP. Les valeurs DECIMAL sont arrondies a s',
    '  decimales a chaque affectation ; WriteLn les met en forme (2 decimales,',
    '  devise, unite, date AAAA-MM-JJ, heure HH:MM:SS).',
    'Domaines et clauses de validation',
    '  DOMAIN Montant = DECIMAL[12, 2] MINIMUM 0 DESCRIPTION ''Montant'';',
    '  Clauses d''un champ, d''une variable ou d''un parametre : REQUIRED, RANGE a TO',
    '  b, MINIMUM, MAXIMUM, PATTERN ''motif'', VALUES (''A'', ''B''), DEFAULT v, UNIQUE,',
    '  READONLY, REFERENCES Table(Champ), KEY, LABEL ''texte'', VALIDATE Fonction.',
    '  VALIDATE x; verifie une variable ou un enregistrement ; un bloc',
    '  VALIDATE Type.Champ; Begin ... End; ajoute un controle (MESSAGE E refuse).',
    'Tables persistantes et base de donnees',
    '  TABLE Client NAME ''clients''; Id : Integer KEY; Nom : String[40]; End;',
    '  DATABASE SQLite ''VENTES.DB'';  (SQLite, PostgreSQL, MariaDB, Oracle,',
    '  SQLServer, ODBC) ; CONNECT TO pilote info AS nom ; DISCONNECT ;',
    '  SET CONNECTION nom. Le programme lance avec /DDL[:pilote] ecrit les',
    '  CREATE TABLE de ses tables persistantes.',
    'SQL integre (variables de l''hote :x ou directement par leur nom)',
    '  SELECT ... FROM ... INTO x | INTO TABLE t | APPENDING TABLE t [WHERE]',
    '  [ORDER BY] [UP TO n ROWS] ; SELECT ... ENDSELECT (boucle) ;',
    '  INSERT, UPDATE, DELETE, MODIFY (enregistrement ou requete), COMMIT WORK,',
    '  ROLLBACK WORK, OPEN CURSOR c FOR SELECT ..., FETCH NEXT CURSOR c INTO x,',
    '  CLOSE CURSOR c, EXEC SQL ... ENDEXEC. Sys.SubRC = 0 si succes,',
    '  Sys.DBCount = lignes traitees.',
    'Tables internes',
    '  T : [STANDARD | SORTED | HASHED] TABLE OF Ligne [WITH [UNIQUE] KEY a, b];',
    '  APPEND x TO t ; APPEND LINES OF t2 TO t ; APPEND INITIAL LINE TO t ;',
    '  INSERT x INTO t [INDEX i] ; COLLECT x INTO t ; SORT t [BY a DESCENDING] ;',
    '  READ TABLE t [INDEX i | WITH KEY a = v] [INTO x] [BINARY SEARCH] ;',
    '  LOOP AT t [INTO x] [WHERE cond] ... ENDLOOP ; FOR x IN t DO ... ;',
    '  AT FIRST / AT LAST / AT NEW f / AT END OF f ... ENDAT ;',
    '  MODIFY t FROM x [INDEX i] [TRANSPORTING a] ; DELETE t [INDEX i | WHERE',
    '  cond] ; DELETE ADJACENT DUPLICATES FROM t ; CLEAR t ; FREE t ;',
    '  DESCRIBE TABLE t LINES n ; FILTER t WHERE cond ; Lines(t) ; t[i].Champ.',
    '  MOVE-CORRESPONDING a TO b copie les champs de meme nom.',
    'Symboles de champ',
    '  FIELD-SYMBOLS <fs> : Ligne ; ASSIGN x TO <fs> ; LOOP AT t ASSIGNING <fs> ;',
    '  UNASSIGN <fs> ; Assigned(<fs>).',
    'Programmes de liste et rapports',
    '  REPORT Nom; TITLE e; PAGEWIDTH n; PAGELENGTH n; DATA t INTO x; SORT BY f;',
    '  NEWPAGE BY f; HEADER Begin ... End; DETAIL Begin ... End; SUBTOTAL BY f',
    '  Begin ... Sum(x) ... End; FOOTER Begin ... Count(*) ... End; PAGEFOOTER',
    '  Begin ... End; END; puis PRINT Nom. NEW-PAGE, SKIP n, ULINE, NEWLINE (termine',
    '  la ligne commencee, sans ligne vide si elle est deja terminee).',
    'Ecran de selection',
    '  PARAMETERS p : DATE DEFAULT ''TODAY'' LABEL ''Date'' ; SELECT-OPTIONS s :',
    '  String[10] ; (x In s dans une condition ou WHERE col In s). L''ecran',
    '  s''affiche avant l''execution (F8 execute) ; NOM=valeur sur la ligne de',
    '  commande ; /BATCH sans ecran.',
    'Evenements',
    '  ON INITIALIZATION, ON VALIDATE (AT SELECTION-SCREEN), ON START, ON FINISH,',
    '  ON PAGEHEADER, ON PAGEFOOTER, ON LINESELECT (double clic / Entree sur une',
    '  ligne de la liste, Sys.ListLine), ON COMMAND (Sys.UCommand), ON',
    '  BEFOREOUTPUT, ON AFTERINPUT.',
    'Ecrans et formulaires',
    '  SCREEN Nom; TITLE e; TEXT e AT r, c; FIELD x AT r, c [WIDTH n] [LABEL e]',
    '  [READONLY]; BUTTON cmd CAPTION e AT r, c; BOX e AT r, c SIZE h, w; END;',
    '  FORM Nom; TITLE e; FIELD f : type clauses; BUTTON cmd CAPTION e; END;',
    '  (disposition automatique, regles verifiees a la saisie) ; CALL SCREEN Nom.',
    'Transactions, droits, verrous, messages',
    '  TRANSACTION ... EXCEPT ... END (annulation automatique) ;',
    '  AUTHORITY CHECK OBJECT ''Z_VENTES'' ID ''ACTVT'' FIELD ''03'' (Sys.SubRC) ;',
    '  ENQUEUE objet KEY cle [WAIT] ; DEQUEUE objet KEY cle ;',
    '  MESSAGE ''texte'' TYPE ''I'' | ''S'' | ''W'' | ''E'' (E : erreur, arrete ou leve).',
    'Modules fonction, RFC, travaux d''arriere-plan',
    '  FUNCTION MODULE Nom; IMPORTING a : T; EXPORTING b : T; [REMOTE;] Begin',
    '  ... End; CALL FUNCTION ''NOM'' [DESTINATION ''hote:port''] EXPORTING a = x',
    '  IMPORTING b = y ; le programme lance avec /RFC:port sert ses modules',
    '  REMOTE. SUBMIT prog WITH p = v [JOB ''nom''] [IN BACKGROUND] [AND RETURN].',
    'Champs systeme Sys.*',
    '  Sys.SubRC, Sys.TabIndex, Sys.DBCount, Sys.Date, Sys.Time, Sys.UserName,',
    '  Sys.Language, Sys.ClientID, Sys.PageNumber, Sys.LineNumber, Sys.UCommand,',
    '  Sys.ListLine, Sys.BatchMode, Sys.ProgName, Sys.Message, Sys.MsgType.',
    '',
    'Exemples : C:\PASCAL4 (VENTES.P4, ARTICLES.P4...) ; modeles : Fichier,',
    'Nouveau a partir d''un modele ; ABAP/4 : Fichier, Importer ABAP/4.');


Procedure ShowLangRef;
Var K, W : LongInt;
Begin
  For K := 0 To MAXWIN - 1 Do
    If Wins[K].Used And (Wins[K].Kind = WK_EDIT) And (Wins[K].Caption <> '') Then
    Begin
      Activate(K);
      Exit;
    End;
  W := NewFilledDoc(REF_LINES);
  If W < 0 Then Exit;
  For K := 1 To REF_LINES Do
    If Not DocIns(W, K - 1, RefText[K]) Then Break;
  Wins[W].Caption := Acc('Langage Pascal/4 (r^ef^erence)');
  Wins[W].Modified := False;
  Activate(W);
End;

{ ==================================================================== }
{ Dialogues : saisie, ouverture, liste des fenetres                     }
{ ==================================================================== }

Var
  DlgWin : LongInt;                    { fenetre concernee (Enregistrer sous) }
  DlgItems : Array[0..511] Of String;  { elements de la liste }
  DlgNItems : LongInt;

Procedure CloseDlg;
Begin
  If DlgFr <> 0 Then
  Begin
    Dummy := WinDestroyWindow(DlgFr);
    Dummy := WinSetFocus(HWND_DESKTOP, Client);
  End;
  DlgFr := 0; DlgCl := 0; DlgEf := 0; DlgLb := 0;
End;

Procedure OpenInput(Mode : LongInt; Title, Prompt, Def : String);
Var Cl : LongInt;
Begin
  CloseDlg;
  DlgMode := Mode; DlgPrompt := Prompt;
  If Mode = DM_SAVEAS Then DlgWin := SrcWin;
  DlgFr := OpenBox('P4INPUT', Title, 460, 130, Cl);
  If DlgFr = 0 Then Exit;
  Dummy := WinSetWindowText(DlgEf, Z(Def));
  Dummy := WinSendMsg(DlgEf, EM_SETSEL, Length(Def) Shl 16, 0);
  Dummy := WinSetFocus(HWND_DESKTOP, DlgEf);
End;

Procedure ListAdd(S : String);
Begin
  If DlgNItems > 511 Then Exit;
  DlgItems[DlgNItems] := S;
  Inc(DlgNItems);
  Dummy := WinSendMsg(DlgLb, LM_INSERTITEM, -1, Z(S));
End;

{ repertoires puis sources de DlgDir (*.P4, *.PAS ; importation : *.ABAP, *.ABP, *.TXT) }
Procedure FillOpenList;
Var SR : SearchRec; N, E : String; K : LongInt;
Begin
  Dummy := WinSendMsg(DlgLb, LM_DELETEALL, 0, 0);
  DlgNItems := 0;
  If Length(DlgDir) > 3 Then ListAdd('[..]');
  FindFirst(DlgDir + '*.*', Directory, SR);
  While DosError = 0 Do
  Begin
    If ((SR.Attr And Directory) <> 0) And (SR.Name <> '.') And (SR.Name <> '..') Then ListAdd('[' + SR.Name + ']');
    FindNext(SR);
  End;
  FindFirst(DlgDir + '*.*', AnyFile, SR);
  While DosError = 0 Do
  Begin
    If (SR.Attr And Directory) = 0 Then
    Begin
      N := UpStr(SR.Name);
      K := Length(N);
      While (K > 0) And (N[K] <> '.') Do Dec(K);
      If K > 0 Then E := Copy(N, K, 255) Else E := '';
      If DlgMode = DM_IMPORT Then
      Begin
        If (E = '.ABAP') Or (E = '.ABP') Or (E = '.TXT') Then ListAdd(SR.Name);
      End
      Else If (E = '.P4') Or (E = '.P4P') Or (E = '.PAS') Or (E = '.TXT') Then ListAdd(SR.Name);
    End;
    FindNext(SR);
  End;
  Dummy := WinInvalidateRect(DlgCl, 0, 0);
End;

Procedure OpenFileDlg(Mode : LongInt);
Var Cl : LongInt;
Begin
  CloseDlg;
  DlgMode := Mode;
  If DlgDir = '' Then DlgDir := WorkDir;
  If Mode = DM_IMPORT Then DlgFr := OpenBox('P4OPEN', 'Importer un programme ABAP/4', 470, 360, Cl)
  Else DlgFr := OpenBox('P4OPEN', 'Ouvrir un fichier', 470, 360, Cl);
  If DlgFr = 0 Then Exit;
  FillOpenList;
  If Mode = DM_IMPORT Then Dummy := WinSetWindowText(DlgEf, Z('*.ABP'))
  Else Dummy := WinSetWindowText(DlgEf, Z('*.P4'));
  Dummy := WinSetFocus(HWND_DESKTOP, DlgEf);
End;

Procedure WinListDlg;
Var Cl, K, W : LongInt;
Begin
  CloseDlg;
  DlgMode := 0;
  DlgFr := OpenBox('P4LIST', Acc('Fen^xtres'), 470, 300, Cl);
  If DlgFr = 0 Then Exit;
  DlgNItems := 0;
  For K := NZ - 1 DownTo 0 Do
  Begin
    W := ZOrd[K];
    ListAdd(IStr(Wins[W].Num) + ' - ' + WinTitle(W));
    DlgItems[DlgNItems - 1] := IStr(W);
  End;
  Dummy := WinSendMsg(DlgLb, LM_SELECTITEM, 0, 1);
  Dummy := WinSetFocus(HWND_DESKTOP, DlgLb);
End;

{ Fichier, Nouveau a partir d'un modele : liste des modeles }
Procedure TplDlg;
Var Cl, K : LongInt;
Begin
  CloseDlg;
  DlgMode := DM_TPL;
  DlgFr := OpenBox('P4LIST', Acc('Nouveau ^a partir d''un mod^gle'), 470, 300, Cl);
  If DlgFr = 0 Then Exit;
  DlgNItems := 0;
  For K := 1 To TplCount Do ListAdd(TplName(K));
  Dummy := WinSendMsg(DlgLb, LM_SELECTITEM, 0, 1);
  Dummy := WinSetWindowText(WinWindowFromID(Cl, ID_DOK), Z(Acc('Cr^eer')));
  Dummy := WinSetFocus(HWND_DESKTOP, DlgLb);
End;

Procedure Command(Id : LongInt); Forward;

{ chemin d'un repertoire choisi dans la liste ou tape }
Function IsDir(P : String) : Boolean;
Var SR : SearchRec;
Begin
  IsDir := False;
  If P = '' Then Exit;
  If (P[Length(P)] = '\') Or (P[Length(P)] = ':') Then
  Begin
    IsDir := True;
    Exit;
  End;
  FindFirst(P, Directory, SR);
  IsDir := (DosError = 0) And ((SR.Attr And Directory) <> 0);
End;

Procedure OpenChoice(S : String);
Var P : String; K : LongInt;
Begin
  S := Trim(S);
  { chemin complet tape a la suite du masque (*.ABPC:\X\Y.ABP) : la
    derniere unite donnee l'emporte }
  K := Length(S);
  While (K > 2) And (S[K] <> ':') Do Dec(K);
  If K > 2 Then S := Copy(S, K - 1, 255);
  { nom tape devant le masque laisse dans la zone (VENTES.P4*.P4) : le
    masque est ote }
  If DlgMode = DM_IMPORT Then P := '*.ABP' Else P := '*.P4';
  If (Length(S) > Length(P)) And (UpStr(Copy(S, Length(S) - Length(P) + 1, 255)) = P) Then
  Begin
    K := Length(S) - Length(P);
    If (S[K] <> '\') And (S[K] <> ':') And (Pos('*', Copy(S, 1, K)) = 0) And
       (Pos('?', Copy(S, 1, K)) = 0) Then S := Copy(S, 1, K);
  End;
  If S = '' Then Exit;
  If S = '[..]' Then
  Begin
    P := Copy(DlgDir, 1, Length(DlgDir) - 1);
    DlgDir := DirOf(P);
    FillOpenList;
    Exit;
  End;
  If (S[1] = '[') And (S[Length(S)] = ']') Then
  Begin
    DlgDir := DlgDir + Copy(S, 2, Length(S) - 2) + '\';
    FillOpenList;
    Exit;
  End;
  If (Length(S) < 2) Or ((S[2] <> ':') And (S[1] <> '\')) Then P := DlgDir + S Else P := S;
  If (Pos('*', P) > 0) Or (Pos('?', P) > 0) Then
  Begin
    DlgDir := DirOf(FullPath(P));
    FillOpenList;
    Exit;
  End;
  If IsDir(P) Then
  Begin
    P := FullPath(P);
    If P[Length(P)] <> '\' Then P := P + '\';
    DlgDir := P;
    FillOpenList;
    Exit;
  End;
  K := DlgMode;
  CloseDlg;
  If K = DM_IMPORT Then ImportAbap(P)
  Else If OpenDoc(P, False) >= 0 Then ;
End;

Procedure DlgDone;
Var S : String; I, V, E, W : LongInt;
Begin
  Dummy := WinQueryWindowText(DlgEf, 255, LongInt(@TxtBuf));
  S := Trim(GetZ(LongInt(@TxtBuf)));
  Case DlgMode Of
    DM_SAVEAS :
      Begin
        W := DlgWin;
        If (W < 0) Or Not Wins[W].Used Or (S = '') Then
        Begin
          CloseDlg;
          Exit;
        End;
        If Not HasExt(S) Then S := S + '.P4';
        S := FullPath(S);
        If FileExists(S) And (S <> Wins[W].FileName) Then
          If AskYesNo(Acc('Le fichier ') + S + Acc(' existe d^ej^a. Le remplacer ?'), 'Enregistrer sous',
                      MB_YESNO Or MB_QUERY) <> MBID_YES Then Exit;
        CloseDlg;
        If SaveFile(W, S) Then
        Begin
          Wins[W].FileName := S;
          StatusMsg := Acc('Enregistr^e : ') + S;
          Redraw;
          If PendCmd <> 0 Then
          Begin
            I := PendCmd;
            PendCmd := 0;
            Command(I);
          End;
        End;
      End;
    DM_FIND :
      Begin
        CloseDlg;
        FindText := S;
        FindAgain(SrcWin);
      End;
    DM_GOTO :
      Begin
        CloseDlg;
        Val(S, V, E);
        If E = 0 Then GotoLine(SrcWin, V);
      End;
    DM_PARAMS :
      Begin
        CloseDlg;
        RunParams := S;
      End;
    DM_TPL :
      Begin
        I := WinSendMsg(DlgLb, LM_QUERYSELECTION, -1, 0);
        CloseDlg;
        If (I >= 0) And (I < DlgNItems) Then NewFromTpl(I + 1);
      End;
    DM_OPEN, DM_IMPORT :
      Begin
        I := WinSendMsg(DlgLb, LM_QUERYSELECTION, -1, 0);
        If (S = '') And (I >= 0) And (I < DlgNItems) Then S := DlgItems[I];
        OpenChoice(S);
      End;
  Else
    Begin
      { liste des fenetres }
      I := WinSendMsg(DlgLb, LM_QUERYSELECTION, -1, 0);
      CloseDlg;
      If (I >= 0) And (I < DlgNItems) Then
      Begin
        Val(DlgItems[I], W, E);
        If (E = 0) And (W >= 0) And (W < MAXWIN) And Wins[W].Used Then Activate(W);
      End;
    End;
  End;
End;

Function DlgCharKey(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Fl, Vk : LongInt;
Begin
  Fl := Lo16(Mp1); Vk := Hi16(Mp2);
  DlgCharKey := 1;
  If ((Fl And KC_KEYUP) = 0) And ((Fl And KC_VIRTUALKEY) <> 0) And ((Vk = VK_ENTER) Or (Vk = VK_NEWLINE)) Then DlgDone
  Else If ((Fl And KC_KEYUP) = 0) And ((Fl And KC_VIRTUALKEY) <> 0) And (Vk = VK_ESC) Then CloseDlg
  Else DlgCharKey := WinDefWindowProc(H, Msg, Mp1, Mp2);
End;

Function InputProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Hps : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  InputProc := 0;
  Case Msg Of
    WM_CREATE :
      Begin
        DlgCl := H;
        DlgEf := WinCreateWindow(H, WC_ENTRYFIELD, 0, WS_VISIBLE Or WS_TABSTOP Or ES_AUTOSCROLL Or ES_MARGIN,
                                 8, 44, 432, 18, H, HWND_TOP, ID_DEF, 0, 0);
        Dummy := WinSendMsg(DlgEf, EM_SETTEXTLIMIT, 250, 0);
        Dummy := WinCreateWindow(H, WC_BUTTON, Z('OK'), WS_VISIBLE Or WS_TABSTOP Or BS_PUSHBUTTON Or BS_DEFAULT,
                                 264, 8, 84, 24, H, HWND_TOP, ID_DOK, 0, 0);
        Dummy := WinCreateWindow(H, WC_BUTTON, Z('Annuler'), WS_VISIBLE Or WS_TABSTOP Or BS_PUSHBUTTON,
                                 356, 8, 84, 24, H, HWND_TOP, ID_DCANCEL, 0, 0);
      End;
    WM_PAINT :
      Begin
        Hps := WinBeginPaint(H, 0, 0);
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_PALEGRAY);
        DlgText(Hps, Rc[3], 8, 10, DlgPrompt, CLR_BLACK);
        Dummy := WinEndPaint(Hps);
      End;
    WM_COMMAND :
      If Lo16(Mp1) = ID_DOK Then DlgDone Else If Lo16(Mp1) = ID_DCANCEL Then CloseDlg;
    WM_CHAR : InputProc := DlgCharKey(H, Msg, Mp1, Mp2);
    WM_CLOSE : CloseDlg;
  Else
    InputProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

Function OpenProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Hps, I : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  OpenProc := 0;
  Case Msg Of
    WM_CREATE :
      Begin
        DlgCl := H;
        DlgEf := WinCreateWindow(H, WC_ENTRYFIELD, 0, WS_VISIBLE Or WS_TABSTOP Or ES_AUTOSCROLL Or ES_MARGIN,
                                 8, 266, 444, 18, H, HWND_TOP, ID_DEF, 0, 0);
        Dummy := WinSendMsg(DlgEf, EM_SETTEXTLIMIT, 250, 0);
        DlgLb := WinCreateWindow(H, WC_LISTBOX, 0, WS_VISIBLE Or WS_TABSTOP, 8, 40, 444, 196, H, HWND_TOP, ID_DLIST, 0, 0);
        Dummy := WinCreateWindow(H, WC_BUTTON, Z('Ouvrir'), WS_VISIBLE Or WS_TABSTOP Or BS_PUSHBUTTON Or BS_DEFAULT,
                                 276, 8, 84, 24, H, HWND_TOP, ID_DOK, 0, 0);
        Dummy := WinCreateWindow(H, WC_BUTTON, Z('Annuler'), WS_VISIBLE Or WS_TABSTOP Or BS_PUSHBUTTON,
                                 368, 8, 84, 24, H, HWND_TOP, ID_DCANCEL, 0, 0);
      End;
    WM_PAINT :
      Begin
        Hps := WinBeginPaint(H, 0, 0);
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_PALEGRAY);
        DlgText(Hps, Rc[3], 8, Rc[3] - 284 - 20, 'Nom du fichier :', CLR_BLACK);
        DlgText(Hps, Rc[3], 8, Rc[3] - 236 - 20, Acc('R^epertoire : ') + DlgDir, CLR_DARKBLUE);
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
            Dummy := WinSetWindowText(DlgEf, Z(''));
            OpenChoice(DlgItems[I]);
          End
          Else If Hi16(Mp1) = LN_SELECT Then
            If DlgItems[I][1] <> '[' Then Dummy := WinSetWindowText(DlgEf, Z(DlgItems[I]));
        End;
      End;
    WM_COMMAND :
      If Lo16(Mp1) = ID_DOK Then DlgDone Else If Lo16(Mp1) = ID_DCANCEL Then CloseDlg;
    WM_CHAR : OpenProc := DlgCharKey(H, Msg, Mp1, Mp2);
    WM_CLOSE : CloseDlg;
  Else
    OpenProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

Function WinListProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Hps : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  WinListProc := 0;
  Case Msg Of
    WM_CREATE :
      Begin
        DlgCl := H;
        DlgEf := 0;
        DlgLb := WinCreateWindow(H, WC_LISTBOX, 0, WS_VISIBLE Or WS_TABSTOP, 8, 40, 444, 210, H, HWND_TOP, ID_DLIST, 0, 0);
        Dummy := WinCreateWindow(H, WC_BUTTON, Z('Activer'), WS_VISIBLE Or WS_TABSTOP Or BS_PUSHBUTTON Or BS_DEFAULT,
                                 276, 8, 84, 24, H, HWND_TOP, ID_DOK, 0, 0);
        Dummy := WinCreateWindow(H, WC_BUTTON, Z('Annuler'), WS_VISIBLE Or WS_TABSTOP Or BS_PUSHBUTTON,
                                 368, 8, 84, 24, H, HWND_TOP, ID_DCANCEL, 0, 0);
      End;
    WM_PAINT :
      Begin
        Hps := WinBeginPaint(H, 0, 0);
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_PALEGRAY);
        Dummy := WinEndPaint(Hps);
      End;
    WM_CONTROL :
      If (Lo16(Mp1) = ID_DLIST) And (Hi16(Mp1) = LN_ENTER) Then DlgDone;
    WM_COMMAND :
      If Lo16(Mp1) = ID_DOK Then DlgDone Else If Lo16(Mp1) = ID_DCANCEL Then CloseDlg;
    WM_CHAR : WinListProc := DlgCharKey(H, Msg, Mp1, Mp2);
    WM_CLOSE : CloseDlg;
  Else
    WinListProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

{ ==================================================================== }
{ Menus                                                                 }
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

Procedure MSep;
Begin
  MItem(MIS_SEPARATOR, 0, 0, '');
End;

Procedure BuildMenu;
Var H0, H1, H2 : LongInt;
Begin
  MenuLen := 0;
  H0 := MenuOpen;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 100, '~Fichier');
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, CM_NEW, '~Nouveau' + Chr(9) + 'Ctrl+N');
  MItem(MIS_TEXT, 0, CM_NEWTPL, Acc('Nouveau ^a partir d''un ~mod^gle...'));
  MItem(MIS_TEXT, 0, CM_OPEN, '~Ouvrir...' + Chr(9) + 'F3');
  MItem(MIS_TEXT, 0, CM_IMPORT, '~Importer ABAP/4...');
  MSep;
  MItem(MIS_TEXT, 0, CM_SAVE, '~Enregistrer' + Chr(9) + 'F2');
  MItem(MIS_TEXT, 0, CM_SAVEAS, 'Enregistrer ~sous...');
  MItem(MIS_TEXT, 0, CM_SAVEALL, 'Enregistrer ~tout');
  { encodage du source (coche : celui de l'enregistrement) }
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, CM_ENCMENU, 'Encod~age');
  H2 := MenuOpen;
  MItem(MIS_TEXT, 0, CM_ENCUTF8, '~UTF-8');
  MItem(MIS_TEXT, 0, CM_ENCBOM, 'UTF-8 avec ~BOM');
  MItem(MIS_TEXT, 0, CM_ENC850, 'Page de codes ~850');
  MSep;
  MItem(MIS_TEXT, 0, CM_REOPENU8, 'Rouvrir en U~TF-8');
  MItem(MIS_TEXT, 0, CM_REOPEN850, 'Rouvrir en ~page 850');
  MenuClose(H2, 6);
  MSep;
  MItem(MIS_TEXT, 0, CM_CLOSE, '~Fermer' + Chr(9) + 'Alt+F3');
  MSep;
  MItem(MIS_TEXT, 0, CM_EXIT, '~Quitter' + Chr(9) + 'Alt+X');
  MenuClose(H1, 13);
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 200, '~Edition');
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, CM_CUT, '~Couper' + Chr(9) + 'Maj+Suppr');
  MItem(MIS_TEXT, 0, CM_COPY, 'C~opier' + Chr(9) + 'Ctrl+Ins');
  MItem(MIS_TEXT, 0, CM_PASTE, 'Co~ller' + Chr(9) + 'Maj+Ins');
  MItem(MIS_TEXT, 0, CM_CLEAR, '~Effacer' + Chr(9) + 'Ctrl+Suppr');
  MSep;
  MItem(MIS_TEXT, 0, CM_SELALL, Acc('~Tout s^electionner') + Chr(9) + 'Ctrl+A');
  MenuClose(H1, 6);
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 300, '~Recherche');
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, CM_FIND, '~Rechercher...' + Chr(9) + 'Ctrl+F');
  MItem(MIS_TEXT, 0, CM_FINDNEXT, '~Occurrence suivante' + Chr(9) + 'Ctrl+L');
  MItem(MIS_TEXT, 0, CM_GOTO, Acc('~Aller ^a la ligne...') + Chr(9) + 'Ctrl+G');
  MSep;
  MItem(MIS_TEXT, 0, CM_OPENCUR, 'Ouvrir le ~fichier au curseur' + Chr(9) + 'Ctrl+Entr' + Chr(130) + 'e');
  MenuClose(H1, 5);
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 400, Acc('Ex^ecu~ter'));
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, CM_RUN, Acc('~Ex^ecuter') + Chr(9) + 'Ctrl+F9');
  MItem(MIS_TEXT, 0, CM_PARAMS, Acc('~Param^gtres...'));
  MenuClose(H1, 2);
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 500, '~Compiler');
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, CM_COMPILE, '~Compiler' + Chr(9) + 'F9');
  MItem(MIS_TEXT, 0, CM_SYNTAX, Acc('~V^erifier la syntaxe') + Chr(9) + 'Maj+F9');
  MItem(MIS_TEXT, 0, CM_TRANSLATE, '~Traduire en Pascal');
  MItem(MIS_TEXT, 0, CM_OPENGEN, 'Ouvrir le ~Pascal traduit');
  MItem(MIS_TEXT, 0, CM_INFO, '~Information...');
  MSep;
  MItem(MIS_TEXT, MIA_CHECKED, CM_TGTPM, Acc('Ex^ecutable P~E (OS2-Zero)'));
  MItem(MIS_TEXT, 0, CM_TGTCON, Acc('Ex^ecutable ~LX (OS/2 d''origine)'));
  MSep;
  MItem(MIS_TEXT, 0, CM_OPTIONS, '~Options du compilateur...');
  MenuClose(H1, 10);
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 800, '~Outils');
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, CM_DESIGNER, Acc('~Concepteur d''^ecrans et de formulaires...'));
  MItem(MIS_TEXT, 0, CM_IMPORT, '~Importer ABAP/4...');
  MenuClose(H1, 2);
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 600, Acc('Fe~n^xtre'));
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, CM_TILE, Acc('~Mosa^ique'));
  MItem(MIS_TEXT, 0, CM_CASCADE, '~Cascade');
  MItem(MIS_TEXT, 0, CM_NEXT, '~Suivante' + Chr(9) + 'F6');
  MItem(MIS_TEXT, 0, CM_MESSAGES, 'M~essages');
  MItem(MIS_TEXT, 0, CM_WIN0, '~Liste...' + Chr(9) + 'Alt+0');
  MSep;
  MItem(MIS_TEXT, 0, CM_CLOSEALL, '~Fermer tout');
  MenuClose(H1, 7);
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 700, 'A~ide');
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, CM_KEYS, '~Touches' + Chr(9) + 'F1');
  MItem(MIS_TEXT, 0, CM_LANGREF, '~Langage Pascal/4');
  MSep;
  MItem(MIS_TEXT, 0, CM_ABOUT, '~A propos de Pascal/4 Developer...');
  MenuClose(H1, 4);
  MenuClose(H0, 8);
  MenuHw := WinCreateMenu(Frame, LongInt(@MenuT));
End;

Procedure SetTarget(T : LongInt);
Var M : LongInt;
Begin
  Target := T;
  M := WinWindowFromID(Frame, $8005);
  If T = 0 Then
  Begin
    Dummy := WinSendMsg(M, MM_SETITEMATTR, CM_TGTPM Or $10000, MIA_CHECKED Or (MIA_CHECKED Shl 16));
    Dummy := WinSendMsg(M, MM_SETITEMATTR, CM_TGTCON Or $10000, MIA_CHECKED);
  End
  Else
  Begin
    Dummy := WinSendMsg(M, MM_SETITEMATTR, CM_TGTCON Or $10000, MIA_CHECKED Or (MIA_CHECKED Shl 16));
    Dummy := WinSendMsg(M, MM_SETITEMATTR, CM_TGTPM Or $10000, MIA_CHECKED);
  End;
  StatusMsg := 'Destination : ' + TargetName(T);
  Redraw;
End;

{ attribut d'un element du menu (recherche dans les sous-menus) }
Procedure MenuAttr(Id, Mask : LongInt; On : Boolean);
Begin
  If (MenuHw = 0) Or TestMode Then Exit;
  If On Then Dummy := WinSendMsg(MenuHw, MM_SETITEMATTR, Id Or $10000, Mask Or (Mask Shl 16))
  Else Dummy := WinSendMsg(MenuHw, MM_SETITEMATTR, Id Or $10000, Mask);
End;

{ coches et elements grises (Fichier, Encodage : le source actif) }
Procedure MenuStates;
Var W : LongInt;
Begin
  W := SrcWin;
  MenuAttr(CM_ENCUTF8, MIA_CHECKED, (W >= 0) And (Wins[W].Enc = EN_UTF8));
  MenuAttr(CM_ENCBOM, MIA_CHECKED, (W >= 0) And (Wins[W].Enc = EN_BOM));
  MenuAttr(CM_ENC850, MIA_CHECKED, (W >= 0) And (Wins[W].Enc = EN_850));
  MenuAttr(CM_REOPENU8, MIA_DISABLED, (W < 0) Or (Wins[W].FileName = '') Or (Wins[W].Caption <> ''));
  MenuAttr(CM_REOPEN850, MIA_DISABLED, (W < 0) Or (Wins[W].FileName = '') Or (Wins[W].Caption <> ''));
End;

{ Fichier, Encodage (comme C++ Developer, demande 381) : l'encodage de
  l'enregistrement de W (le texte ne change pas ; le fichier est marque
  modifie) }
Procedure SetEnc(W, E : LongInt);
Begin
  If (W < 0) Or Not Wins[W].Used Or (Wins[W].Kind <> WK_EDIT) Then Exit;
  If Wins[W].Caption <> '' Then
  Begin
    StatusMsg := Acc('Fen^xtre de r^ef^erence : encodage inchang^e.');
    Redraw;
    Exit;
  End;
  If Wins[W].Enc = E Then Exit;
  Wins[W].Enc := E;
  Wins[W].Modified := True;
  StatusMsg := Acc('Encodage ^a l''enregistrement : ') + EncName(E) + ' (F2 : enregistrer)';
  Redraw;
End;

{ Fichier, Encodage, Rouvrir en UTF-8 / en page 850 : relire le fichier
  de W en forcant l'encodage F (EN_UTF8 ou EN_850) }
Procedure ReloadDoc(W, F : LongInt);
Var N : String; C, X, Y, T : LongInt;
Begin
  If (W < 0) Or Not Wins[W].Used Or (Wins[W].Kind <> WK_EDIT) Then Exit;
  N := Wins[W].FileName;
  If (N = '') Or (Wins[W].Caption <> '') Or Not FileExists(N) Then
  Begin
    ShowMsg(Acc('Ce document n''a pas de fichier ^a relire.'), 'Encodage', MB_OK Or MB_INFORMATION);
    Exit;
  End;
  If Wins[W].Modified Then
    If AskYesNo(WinTitle(W) + Acc(' a ^et^e modifi^e : les modifications seront perdues. Rouvrir quand m^xme ?'),
                'Encodage', MB_YESNO Or MB_WARNING) <> MBID_YES Then Exit;
  X := Wins[W].CX; Y := Wins[W].CY; T := Wins[W].TopL;
  DocFree(W);
  C := MaxI(512, FileSizeOf(N) Div 20 + 256);
  ForceEnc := F;
  If Not DocInit(W, C) Then
  Begin
    ForceEnc := -1;
    ShowMsg(Acc('M^emoire insuffisante.'), 'Pascal/4 Developer', MB_OK Or MB_ERROR);
    CloseWinNow(W);
    Exit;
  End;
  If Not LoadFile(W, N) Then
  Begin
    If Wins[W].NLines = 0 Then If DocIns(W, 0, '') Then ;
    ShowMsg(Acc('Lecture impossible : ') + N, 'Pascal/4 Developer', MB_OK Or MB_ERROR);
  End;
  ForceEnc := -1;
  Wins[W].CX := X; Wins[W].CY := Y; Wins[W].TopL := MinI(T, MaxI(0, Wins[W].NLines - 1));
  ClampCursor(W);
  Wins[W].SelOn := False;
  Wins[W].StValid := 0;
  Wins[W].Modified := False;
  StatusMsg := NameOf(N) + Acc(' relu en ') + EncName(Wins[W].Enc);
  Redraw;
End;

{ menu contextuel de l'editeur, au point (X, Y) de PM }
Procedure ShowContext(X, Y : LongInt);
Var H0, W, A, N : LongInt; F : String;
Begin
  W := ActEdit;
  If W < 0 Then Exit;
  If HasSel(W) Then A := 0 Else A := MIA_DISABLED;
  MenuLen := 0;
  H0 := MenuOpen;
  MItem(MIS_TEXT, A, CM_CUT, '~Couper' + Chr(9) + 'Maj+Suppr');
  MItem(MIS_TEXT, A, CM_COPY, 'C~opier' + Chr(9) + 'Ctrl+Ins');
  MItem(MIS_TEXT, 0, CM_PASTE, 'Co~ller' + Chr(9) + 'Maj+Ins');
  MItem(MIS_TEXT, A, CM_CLEAR, '~Effacer' + Chr(9) + 'Ctrl+Suppr');
  MSep;
  MItem(MIS_TEXT, 0, CM_SELALL, Acc('~Tout s^electionner') + Chr(9) + 'Ctrl+A');
  MSep;
  F := WordAt(W, True);
  If F <> '' Then MItem(MIS_TEXT, 0, CM_OPENCUR, 'Ouvrir le ~fichier ' + F)
  Else MItem(MIS_TEXT, MIA_DISABLED, CM_OPENCUR, 'Ouvrir le ~fichier au curseur');
  MItem(MIS_TEXT, 0, CM_GOTO, Acc('~Aller ^a la ligne...'));
  MSep;
  MItem(MIS_TEXT, 0, CM_COMPILE, 'Co~mpiler' + Chr(9) + 'F9');
  MItem(MIS_TEXT, 0, CM_SYNTAX, Acc('~V^erifier la syntaxe') + Chr(9) + 'Maj+F9');
  MItem(MIS_TEXT, 0, CM_RUN, Acc('Ex^ecute~r') + Chr(9) + 'Ctrl+F9');
  MItem(MIS_TEXT, 0, CM_INFO, '~Information...');
  MSep;
  MItem(MIS_TEXT, 0, CM_DESIGNER, Acc('Concepteur d''^ecra~ns...'));
  N := 16;
  MenuClose(H0, N);
  If CtxMenu <> 0 Then Dummy := WinDestroyWindow(CtxMenu);
  CtxMenu := WinCreateMenu(HWND_DESKTOP, LongInt(@MenuT));
  If CtxMenu <> 0 Then Dummy := WinPopupMenu(Client, Client, CtxMenu, X, Y, 0, 0);
End;

{ Maj+F10 : menu contextuel au curseur du texte }
Procedure ContextAtCursor;
Var W, X1, Y1, X2, Y2, X, Y : LongInt;
Begin
  W := ActEdit;
  If W < 0 Then Exit;
  TextArea(W, X1, Y1, X2, Y2);
  X := MinI(X2 - 1, MaxI(X1, X1 + 4 + (Wins[W].CX - Wins[W].LeftC) * CHW));
  Y := MinI(Y2 - 1, MaxI(Y1, Y1 + (Wins[W].CY - Wins[W].TopL + 1) * CHH));
  ShowContext(X, CH - 1 - Y);
End;

{ ouvrir le fichier dont le nom est sous le curseur (directive $I X.INC, Uses X) }
Procedure OpenAtCursor;
Var W, R : LongInt; N, D : String;
Begin
  W := ActEdit;
  If W < 0 Then Exit;
  N := WordAt(W, True);
  If N = '' Then
  Begin
    StatusMsg := Acc('Aucun nom de fichier sous le curseur');
    Redraw;
    Exit;
  End;
  If Wins[W].FileName <> '' Then D := DirOf(Wins[W].FileName) Else D := WorkDir;
  R := -1;
  If FileExists(D + N) Then R := OpenDoc(D + N, True)
  Else If FileExists(D + N + '.P4') Then R := OpenDoc(D + N + '.P4', True)
  Else If FileExists(D + N + '.PAS') Then R := OpenDoc(D + N + '.PAS', True)
  Else If FileExists(D + N + '.INC') Then R := OpenDoc(D + N + '.INC', True)
  Else If FileExists(N) Then R := OpenDoc(N, True)
  Else If FileExists(N + '.PAS') Then R := OpenDoc(N + '.PAS', True);
  If R < 0 Then ShowMsg(Acc('Fichier introuvable : ') + N, 'Ouvrir le fichier au curseur', MB_OK Or MB_WARNING);
End;

Procedure ShowKeys;
Begin
  LClr;
  LAdd(Acc('F2 enregistrer, F3 ouvrir, Alt+F3 fermer, F6 fen^xtre suivante, Alt+0 liste des fen^xtres, ') +
       Acc('F9 compiler, Maj+F9 v^erifier la syntaxe, Ctrl+F9 ex^ecuter, Alt+X quitter. '));
  LAdd(Acc('Maj+fl^gches : s^election ; Ctrl+Ins/Ctrl+C copier, Maj+Suppr/Ctrl+X couper, ') +
       Acc('Maj+Ins/Ctrl+V coller, Ctrl+A tout s^electionner, Ctrl+Y supprimer la ligne. '));
  LAdd(Acc('Ctrl+F rechercher, Ctrl+L suivant, Ctrl+G aller ^a la ligne. Bouton 2 ou Maj+F10 : ') +
       Acc('menu contextuel. Concepteur : glisser, double clic ou Entr^ee (propri^et^es), Suppr. '));
  LAdd(Acc('Fichier, Encodage : un source UTF-8 est montr^e en page 850 et r^eenregistr^e sans perte ') +
       Acc('(UTF-8, UTF-8 avec BOM ou page 850 ; Rouvrir en UTF-8 ou en page 850). L''encodage est dans la ligne d''^etat.'));
  Dummy := LMsgBox('Touches', MB_OK Or MB_INFORMATION);
End;

{ ==================================================================== }
{ Options du compilateur (boite P4OPTS)                                 }
{ ==================================================================== }

Const
  ID_OKEEP = 50; ID_OUNK = 51; ID_OVERB = 52; ID_OLX = 53; ID_ODEFS = 54; ID_OCOMP = 55; ID_OP4 = 56;

Var
  OptFr, OptCl : LongInt;

Function MkCheck(H, Id, X, Y, Wd : LongInt; S : String; On : Boolean) : LongInt;
Var C : LongInt;
Begin
  C := WinCreateWindow(H, WC_BUTTON, Z(S), WS_VISIBLE Or WS_TABSTOP Or BS_AUTOCHECKBOX, X, Y, Wd, 20, H, HWND_TOP, Id, 0, 0);
  If On Then Dummy := WinSendMsg(C, BM_SETCHECK, 1, 0);
  MkCheck := C;
End;

Function MkEntry(H, Id, X, Y, Wd : LongInt; S : String) : LongInt;
Var C : LongInt;
Begin
  C := WinCreateWindow(H, WC_ENTRYFIELD, 0, WS_VISIBLE Or WS_TABSTOP Or ES_AUTOSCROLL Or ES_MARGIN, X, Y, Wd, 18,
                       H, HWND_TOP, Id, 0, 0);
  Dummy := WinSendMsg(C, EM_SETTEXTLIMIT, 200, 0);
  Dummy := WinSetWindowText(C, Z(S));
  MkEntry := C;
End;

Function CtlText(H, Id : LongInt) : String;
Begin
  WrB(LongInt(@TxtBuf), 0);
  Dummy := WinQueryWindowText(WinWindowFromID(H, Id), 255, LongInt(@TxtBuf));
  CtlText := Trim(GetZ(LongInt(@TxtBuf)));
End;

Function CtlChecked(H, Id : LongInt) : Boolean;
Begin
  CtlChecked := WinSendMsg(WinWindowFromID(H, Id), BM_QUERYCHECK, 0, 0) <> 0;
End;

Procedure OptClose(Ok : Boolean);
Var S : String;
Begin
  If OptFr = 0 Then Exit;
  If Ok Then
  Begin
    OptKeep := CtlChecked(OptCl, ID_OKEEP);
    OptUnk := CtlChecked(OptCl, ID_OUNK);
    OptVerb := CtlChecked(OptCl, ID_OVERB);
    OptDefs := CtlText(OptCl, ID_ODEFS);
    OptComp := CtlText(OptCl, ID_OCOMP);
    S := CtlText(OptCl, ID_OP4);
    If S <> '' Then CompilerPath := FullPath(S);
    If CtlChecked(OptCl, ID_OLX) Then SetTarget(1) Else SetTarget(0);
    StatusMsg := 'Options de PASCAL4 : ' + CompOptions(0);
  End;
  Dummy := WinDestroyWindow(OptFr);
  OptFr := 0; OptCl := 0;
  Redraw;
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
End;

Function OptProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Hps, Hh : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  OptProc := 0;
  Case Msg Of
    WM_CREATE :
      Begin
        Dummy := MkCheck(H, ID_OKEEP, 12, 214, 430, Acc('Garder le programme Pascal traduit (/K)'), OptKeep);
        Dummy := MkCheck(H, ID_OUNK, 12, 190, 430, Acc('Identificateurs inconnus : avertissements (/U)'), OptUnk);
        Dummy := MkCheck(H, ID_OVERB, 12, 166, 430, Acc('Messages d^etaill^es (/V)'), OptVerb);
        Dummy := MkCheck(H, ID_OLX, 12, 142, 430, Acc('Ex^ecutable LX pour un OS/2 d''origine (/LX)'), Target = 1);
        Dummy := MkEntry(H, ID_ODEFS, 200, 110, 240, OptDefs);
        Dummy := MkEntry(H, ID_OCOMP, 200, 82, 240, OptComp);
        Dummy := MkEntry(H, ID_OP4, 200, 54, 240, CompilerPath);
        Dummy := WinCreateWindow(H, WC_BUTTON, Z('OK'), WS_VISIBLE Or WS_TABSTOP Or BS_PUSHBUTTON Or BS_DEFAULT,
                                 264, 10, 84, 26, H, HWND_TOP, ID_DOK, 0, 0);
        Dummy := WinCreateWindow(H, WC_BUTTON, Z('Annuler'), WS_VISIBLE Or WS_TABSTOP Or BS_PUSHBUTTON,
                                 356, 10, 84, 26, H, HWND_TOP, ID_DCANCEL, 0, 0);
      End;
    WM_PAINT :
      Begin
        Hps := WinBeginPaint(H, 0, 0);
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_PALEGRAY);
        Hh := Rc[3];
        DlgText(Hps, Hh, 12, Hh - 260, Acc('Options pass^ees ^a PASCAL4.EXE :'), CLR_DARKBLUE);
        DlgText(Hps, Hh, 12, Hh - 128, 'Symboles (/D:) :', CLR_BLACK);
        DlgText(Hps, Hh, 12, Hh - 100, 'Compilateur OS2PC (/C:) :', CLR_BLACK);
        DlgText(Hps, Hh, 12, Hh - 72, 'Programme PASCAL4.EXE :', CLR_BLACK);
        Dummy := WinEndPaint(Hps);
      End;
    WM_COMMAND : OptClose(Lo16(Mp1) = ID_DOK);
    WM_CHAR :
      If ((Lo16(Mp1) And KC_KEYUP) = 0) And ((Lo16(Mp1) And KC_VIRTUALKEY) <> 0) And (Hi16(Mp2) = VK_ESC) Then
        OptClose(False)
      Else If ((Lo16(Mp1) And KC_KEYUP) = 0) And ((Lo16(Mp1) And KC_VIRTUALKEY) <> 0) And
              ((Hi16(Mp2) = VK_ENTER) Or (Hi16(Mp2) = VK_NEWLINE)) Then
        OptClose(True)
      Else OptProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
    WM_CLOSE : OptClose(False);
  Else
    OptProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

Procedure ShowOptions;
Begin
  If OptFr <> 0 Then
  Begin
    Dummy := WinSetActiveWindow(HWND_DESKTOP, OptFr);
    Exit;
  End;
  OptFr := OpenBox('P4OPTS', 'Options du compilateur', 470, 320, OptCl);
  If OptCl <> 0 Then Dummy := WinSetFocus(HWND_DESKTOP, WinWindowFromID(OptCl, ID_OKEEP));
End;

{ ==================================================================== }
{ Concepteur d'ecrans et de formulaires                                 }
{ ==================================================================== }
{ Les elements (textes, champs, boutons, cadres) sont places sur une
  grille de DCOLS x DROWS cellules de 8 x 16 pels, comme l'ecran en mode
  texte que dessine le runtime de Pascal/4 (fond gris, champs sur fond
  cyan, cadres bleus, boutons "< Texte >"). En FORM, les champs et les
  boutons sont disposes automatiquement (comme le fait PASCAL4) : le
  canevas montre alors cette disposition et l'ordre des elements. }

Const
  DE_TEXT = 1; DE_FIELD = 2; DE_BUTTON = 3; DE_BOX = 4;
  DMAX = 48; DCOLS = 72; DROWS = 20;
  DGX = 8; DGY = 34;                   { coin haut gauche de la grille (depuis le haut du client) }
  DCLW = 592; DCLH = 418;              { zone client du concepteur }
  ID_DNAME = 60; ID_DTITLE = 61;
  ID_BTEXT = 62; ID_BFIELD = 63; ID_BBUTTON = 64; ID_BBOX = 65; ID_BPROPS = 66; ID_BDEL = 67;
  ID_BAPPLY = 68; ID_BNEWDOC = 69;
  CM_DSCREEN = 901; CM_DFORM = 902; CM_DCLEAR = 903; CM_DREAD = 904; CM_DAPPLY = 905;
  CM_DNEWDOC = 906; CM_DCLOSE = 907; CM_DPREVIEW = 908;
  CM_DTEXT = 911; CM_DFIELD = 912; CM_DBUTTON = 913; CM_DBOX = 914; CM_DPROPS = 915; CM_DDEL = 916;
  CM_DUP = 917; CM_DDOWN = 918;
  { proprietes }
  ID_PTXT = 70; ID_PNAME = 71; ID_PTYPE = 72; ID_PROW = 73; ID_PCOL = 74; ID_PW = 75; ID_PH = 76;
  ID_PEXTRA = 77; ID_PRO = 78; ID_PREQ = 79;

Type
  TDElem = Record
    Kind, Row, Col, W, H : LongInt;
    Name : String[40];                 { champ : variable ; bouton : commande }
    Txt : String[80];                  { texte, libelle, legende, titre du cadre }
    Ty : String[40];                   { champ : type Pascal/4 }
    RO, Req : Boolean;                 { READONLY, REQUIRED }
    Extra : String[80];                { formulaire : autres clauses (Range 1 To 9...) }
  End;

Var
  DEl : Array[1..DMAX] Of TDElem;
  DN, DSel : LongInt;
  DForm : Boolean;                     { FORM (disposition automatique) ou SCREEN }
  DName, DTitle : String;
  DesFr, DesCl, DesNameEf, DesTitleEf : LongInt;
  DDrag : Boolean;
  DDR, DDC : LongInt;                  { prise de l'element tire (cellules) }
  DSrcW, DSrcL1, DSrcL2 : LongInt;     { bloc lu dans le source : fenetre, lignes }
  DSrcName : String;
  PropFr, PropCl, PropI : LongInt;
  DOut : Array[1..200] Of String;
  DNOut : LongInt;
  { lecture d'une declaration : lexeme courant }
  DTS, DTE : LongInt;

{ 'texte' (apostrophes doublees) }
Function PQuote(S : String) : String;
Var K : LongInt; R : String;
Begin
  R := '''';
  For K := 1 To Length(S) Do
  Begin
    If S[K] = '''' Then R := R + '''';
    R := R + S[K];
  End;
  PQuote := R + '''';
End;

Function IsIdent(S : String) : Boolean;
Var K : LongInt;
Begin
  IsIdent := False;
  If S = '' Then Exit;
  If Not (UpCase(S[1]) In ['A'..'Z', '_']) Then Exit;
  For K := 2 To Length(S) Do
    If Not IsIdCh(S[K]) Then Exit;
  IsIdent := True;
End;

{ largeur affichee d'un champ (comme le runtime : WIDTH, sinon d'apres le type) }
Function DFieldW(I : LongInt) : LongInt;
Var P, Q, V, E : LongInt; T : String;
Begin
  DFieldW := 15;
  If DEl[I].W > 0 Then
  Begin
    DFieldW := DEl[I].W;
    Exit;
  End;
  T := UpStr(DEl[I].Ty);
  P := Pos('[', T); Q := Pos(']', T);
  If (Pos('STRING', T) = 1) And (P > 0) And (Q > P) Then
  Begin
    Val(Trim(Copy(T, P + 1, Q - P - 1)), V, E);
    If (E = 0) And (V > 0) Then DFieldW := MinI(V, 50);
  End
  Else If Pos('STRING', T) = 1 Then DFieldW := 50
  Else If Pos('DATETIME', T) = 1 Then DFieldW := 19
  Else If Pos('TIMESTAMP', T) = 1 Then DFieldW := 19
  Else If Pos('DATE', T) = 1 Then DFieldW := 10
  Else If Pos('TIME', T) = 1 Then DFieldW := 8
  Else If Pos('BOOLEAN', T) = 1 Then DFieldW := 3
  Else If Pos('CHAR', T) = 1 Then DFieldW := 1;
End;

{ position affichee de l'element I (FORM : disposition automatique) }
Procedure DPos(I : LongInt; Var R, C : LongInt);
Var K, NF : LongInt;
Begin
  R := DEl[I].Row; C := DEl[I].Col;
  If Not DForm Then Exit;
  NF := 0;
  For K := 1 To DN Do If DEl[K].Kind = DE_FIELD Then Inc(NF);
  If DEl[I].Kind = DE_FIELD Then
  Begin
    R := 0;
    For K := 1 To I Do If DEl[K].Kind = DE_FIELD Then Inc(R);
    If R > 18 Then R := 18;
    C := 2;
  End
  Else If DEl[I].Kind = DE_BUTTON Then
  Begin
    R := MinI(NF, 18) + 2;
    C := 2;
    For K := 1 To I - 1 Do
      If DEl[K].Kind = DE_BUTTON Then C := C + Length(DEl[K].Txt) + 4;
  End;
End;

{ l'element I est-il montre (FORM : ni texte ni cadre) ? }
Function DShown(I : LongInt) : Boolean;
Begin
  DShown := Not DForm Or (DEl[I].Kind = DE_FIELD) Or (DEl[I].Kind = DE_BUTTON);
End;

{ rectangle de l'element I en cellules : lignes R1..R2, colonnes C1..C2 }
Procedure DRect(I : LongInt; Var R1, C1, R2, C2 : LongInt);
Var L : String;
Begin
  DPos(I, R1, C1);
  R2 := R1; C2 := C1;
  Case DEl[I].Kind Of
    DE_TEXT : C2 := C1 + MaxI(1, Length(DEl[I].Txt)) - 1;
    DE_FIELD :
      Begin
        L := DEl[I].Txt;
        If DForm And (L = '') Then L := DEl[I].Name;
        If L <> '' Then C2 := C1 + 22 + DFieldW(I) - 1 Else C2 := C1 + DFieldW(I) - 1;
      End;
    DE_BUTTON : C2 := C1 + Length(DEl[I].Txt) + 3;
    DE_BOX :
      Begin
        R2 := R1 + MaxI(2, DEl[I].H) - 1;
        C2 := C1 + MaxI(4, DEl[I].W) - 1;
      End;
  End;
End;

{ element sous la cellule (R, C) : les cadres en dernier (on peut choisir
  ce qui est dedans) ; 0 : aucun }
Function DHit(R, C : LongInt) : LongInt;
Var I, R1, C1, R2, C2 : LongInt;
Begin
  DHit := 0;
  For I := DN DownTo 1 Do
    If DShown(I) And (DEl[I].Kind <> DE_BOX) Then
    Begin
      DRect(I, R1, C1, R2, C2);
      If (R >= R1) And (R <= R2) And (C >= C1) And (C <= C2) Then
      Begin
        DHit := I;
        Exit;
      End;
    End;
  For I := DN DownTo 1 Do
    If DShown(I) And (DEl[I].Kind = DE_BOX) Then
    Begin
      DRect(I, R1, C1, R2, C2);
      If (R >= R1) And (R <= R2) And (C >= C1) And (C <= C2) Then
      Begin
        DHit := I;
        Exit;
      End;
    End;
End;

Procedure DesText(Hps, Hh, X, Y : LongInt; S : String; Fg, Bg : LongInt);
Var Rc : Array[0..3] Of LongInt;
Begin
  If S = '' Then Exit;
  PutZ(LongInt(@TxtBuf), S);
  Rc[0] := X; Rc[1] := Hh - Y - CHH; Rc[2] := X + Length(S) * CHW; Rc[3] := Hh - Y;
  Dummy := WinDrawText(Hps, Length(S), LongInt(@TxtBuf), LongInt(@Rc), Fg, Bg, 0);
End;

Function PadR(S : String; N : LongInt) : String;
Begin
  If Length(S) > N Then S := Copy(S, 1, N);
  While Length(S) < N Do S := S + ' ';
  PadR := S;
End;

{ coin haut gauche de la cellule (R, C) dans le client }
Function DX(C : LongInt) : LongInt;
Begin
  DX := DGX + (C - 1) * CHW;
End;

Function DY(R : LongInt) : LongInt;
Begin
  DY := DGY + (R - 1) * CHH;
End;

Procedure DesPaintElem(Hps, Hh, I : LongInt);
Var R1, C1, R2, C2, X, Y : LongInt; L, S : String;
Begin
  DRect(I, R1, C1, R2, C2);
  X := DX(C1); Y := DY(R1);
  Case DEl[I].Kind Of
    DE_TEXT : DesText(Hps, Hh, X, Y, DEl[I].Txt, CLR_BLACK, CLR_PALEGRAY);
    DE_FIELD :
      Begin
        L := DEl[I].Txt;
        If DForm And (L = '') Then L := DEl[I].Name;
        If DForm And DEl[I].Req Then L := L + ' *';
        If L <> '' Then
        Begin
          DesText(Hps, Hh, X, Y, PadR(L, 21), CLR_BLACK, CLR_PALEGRAY);
          X := DX(C1 + 22);
        End;
        If UpStr(DEl[I].Ty) = 'BOOLEAN' Then S := '[ ]' Else S := PadR(DEl[I].Name, DFieldW(I));
        If DEl[I].RO Then DesText(Hps, Hh, X, Y, S, CLR_DARKGRAY, CLR_PALEGRAY)
        Else DesText(Hps, Hh, X, Y, S, CLR_BLACK, CLR_DARKCYAN);
      End;
    DE_BUTTON : DesText(Hps, Hh, X, Y, '< ' + DEl[I].Txt + ' >', CLR_BLACK, CLR_PALEGRAY);
    DE_BOX :
      Begin
        { cadre bleu (lignes simples) et titre }
        ABox(Hps, Hh, X + 3, Y + 7, DX(C2 + 1) - 4, Y + 8, CLR_DARKBLUE);
        ABox(Hps, Hh, X + 3, DY(R2) + 7, DX(C2 + 1) - 4, DY(R2) + 8, CLR_DARKBLUE);
        ABox(Hps, Hh, X + 3, Y + 7, X + 4, DY(R2) + 8, CLR_DARKBLUE);
        ABox(Hps, Hh, DX(C2 + 1) - 5, Y + 7, DX(C2 + 1) - 4, DY(R2) + 8, CLR_DARKBLUE);
        If DEl[I].Txt <> '' Then DesText(Hps, Hh, X + 2 * CHW, Y, ' ' + DEl[I].Txt + ' ', CLR_DARKBLUE, CLR_PALEGRAY);
      End;
  End;
End;

Procedure DesPaint(H : LongInt);
Var Hps, Hh, K, R1, C1, R2, C2, X1, Y1, X2, Y2 : LongInt; Rc : Array[0..3] Of LongInt; S : String;
Begin
  Hps := WinBeginPaint(H, 0, 0);
  Dummy := WinQueryWindowRect(H, LongInt(@Rc));
  Hh := Rc[3];
  Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_PALEGRAY);
  DesText(Hps, Hh, 8, 9, 'Nom :', CLR_BLACK, CLR_PALEGRAY);
  DesText(Hps, Hh, 200, 9, 'Titre :', CLR_BLACK, CLR_PALEGRAY);
  If DForm Then S := 'FORM' Else S := 'SCREEN';
  DesText(Hps, Hh, DCLW - 8 - Length(S) * CHW, 9, S, CLR_DARKBLUE, CLR_PALEGRAY);
  { grille : cadre en creux, fond gris clair comme l'ecran du runtime }
  X1 := DGX - 2; Y1 := DGY - 2; X2 := DGX + DCOLS * CHW + 2; Y2 := DGY + DROWS * CHH + 2;
  ABox(Hps, Hh, X1, Y1, X2, Y1 + 1, CLR_DARKGRAY);
  ABox(Hps, Hh, X1, Y1, X1 + 1, Y2, CLR_DARKGRAY);
  ABox(Hps, Hh, X1, Y2 - 1, X2, Y2, CLR_WHITE);
  ABox(Hps, Hh, X2 - 1, Y1, X2, Y2, CLR_WHITE);
  { reperes : un point toutes les 4 colonnes et toutes les 2 lignes }
  For K := 0 To (DROWS Div 2) Do
  Begin
    Y1 := DGY + K * 2 * CHH;
    For R1 := 0 To DCOLS Div 4 Do
    Begin
      X1 := DGX + R1 * 4 * CHW;
      ABox(Hps, Hh, X1, Y1, X1 + 1, Y1 + 1, CLR_DARKGRAY);
    End;
  End;
  { cadres d'abord, puis les autres elements }
  For K := 1 To DN Do If DShown(K) And (DEl[K].Kind = DE_BOX) Then DesPaintElem(Hps, Hh, K);
  For K := 1 To DN Do If DShown(K) And (DEl[K].Kind <> DE_BOX) Then DesPaintElem(Hps, Hh, K);
  { selection : rectangle rouge }
  If (DSel >= 1) And (DSel <= DN) And DShown(DSel) Then
  Begin
    DRect(DSel, R1, C1, R2, C2);
    X1 := DX(C1) - 2; Y1 := DY(R1) - 1; X2 := DX(C2 + 1) + 1; Y2 := DY(R2 + 1) + 1;
    ABox(Hps, Hh, X1, Y1, X2, Y1 + 2, CLR_RED);
    ABox(Hps, Hh, X1, Y2 - 2, X2, Y2, CLR_RED);
    ABox(Hps, Hh, X1, Y1, X1 + 2, Y2, CLR_RED);
    ABox(Hps, Hh, X2 - 2, Y1, X2, Y2, CLR_RED);
  End;
  { ligne d'etat du concepteur }
  If (DSel >= 1) And (DSel <= DN) Then
  Begin
    Case DEl[DSel].Kind Of
      DE_TEXT : S := 'Texte';
      DE_FIELD : S := 'Champ ' + DEl[DSel].Name;
      DE_BUTTON : S := 'Bouton ' + DEl[DSel].Name;
    Else
      S := 'Cadre';
    End;
    DPos(DSel, R1, C1);
    S := S + ' - ligne ' + IStr(R1) + ', colonne ' + IStr(C1);
  End
  Else If DForm Then S := Acc('Formulaire : champs et boutons dispos^es automatiquement')
  Else S := Acc('Cliquez un ^el^ement pour le choisir ; glissez pour le d^eplacer');
  DesText(Hps, Hh, 8, DGY + DROWS * CHH + 6, PadR(S, 70), CLR_DARKBLUE, CLR_PALEGRAY);
  Dummy := WinEndPaint(Hps);
End;

Procedure DesRedraw;
Begin
  If DesCl <> 0 Then Dummy := WinInvalidateRect(DesCl, 0, 0);
End;

Procedure DesReadNames;
Begin
  If DesCl = 0 Then Exit;
  DName := CtlText(DesCl, ID_DNAME);
  DTitle := CtlText(DesCl, ID_DTITLE);
End;

Procedure DesShowNames;
Begin
  If DesCl = 0 Then Exit;
  Dummy := WinSetWindowText(WinWindowFromID(DesCl, ID_DNAME), Z(DName));
  Dummy := WinSetWindowText(WinWindowFromID(DesCl, ID_DTITLE), Z(DTitle));
End;

{ premiere ligne libre sous les elements }
Function DFreeRow : LongInt;
Var I, R1, C1, R2, C2, M : LongInt;
Begin
  M := 0;
  For I := 1 To DN Do
    If DEl[I].Kind <> DE_BOX Then
    Begin
      DRect(I, R1, C1, R2, C2);
      If R2 > M Then M := R2;
    End;
  DFreeRow := MinI(DROWS, M + 1);
End;

Function DNameUsed(N : String) : Boolean;
Var I : LongInt;
Begin
  DNameUsed := False;
  For I := 1 To DN Do
    If UpStr(DEl[I].Name) = UpStr(N) Then DNameUsed := True;
End;

Procedure DesAdd(Kind : LongInt);
Var I, K : LongInt;
Begin
  If DN >= DMAX Then
  Begin
    ShowMsg(Acc('Trop d''^el^ements (48 au plus).'), 'Concepteur', MB_OK Or MB_WARNING);
    Exit;
  End;
  If DForm And ((Kind = DE_TEXT) Or (Kind = DE_BOX)) Then
  Begin
    ShowMsg(Acc('Un formulaire (FORM) n''a que des champs et des boutons, dispos^es automatiquement. ') +
            Acc('Choisissez Type - ^Ecran (SCREEN) pour placer des textes et des cadres.'), 'Concepteur',
            MB_OK Or MB_INFORMATION);
    Exit;
  End;
  Inc(DN);
  I := DN;
  FillChar(DEl[I], SizeOf(TDElem), 0);
  DEl[I].Kind := Kind;
  DEl[I].Row := DFreeRow; DEl[I].Col := 2;
  Case Kind Of
    DE_TEXT : DEl[I].Txt := 'Texte';
    DE_FIELD :
      Begin
        K := 1;
        While DNameUsed('Champ' + IStr(K)) Do Inc(K);
        DEl[I].Name := 'Champ' + IStr(K);
        DEl[I].Txt := DEl[I].Name;
        DEl[I].Ty := 'String[20]';
      End;
    DE_BUTTON :
      Begin
        If Not DNameUsed('OK') Then
        Begin
          DEl[I].Name := 'OK'; DEl[I].Txt := 'OK';
        End
        Else If Not DNameUsed('CANCEL') Then
        Begin
          DEl[I].Name := 'CANCEL'; DEl[I].Txt := 'Annuler';
        End
        Else
        Begin
          K := 1;
          While DNameUsed('CMD' + IStr(K)) Do Inc(K);
          DEl[I].Name := 'CMD' + IStr(K); DEl[I].Txt := 'Bouton';
        End;
        { boutons cote a cote sur la meme ligne }
        For K := 1 To DN - 1 Do
          If (DEl[K].Kind = DE_BUTTON) And (DEl[K].Row >= DEl[I].Row - 1) Then
          Begin
            DEl[I].Row := DEl[K].Row;
            DEl[I].Col := MaxI(DEl[I].Col, DEl[K].Col + Length(DEl[K].Txt) + 6);
          End;
      End;
    DE_BOX :
      Begin
        DEl[I].Txt := 'Groupe'; DEl[I].H := 4; DEl[I].W := 40;
        If DEl[I].Row + 3 > DROWS Then DEl[I].Row := MaxI(1, DROWS - 3);
      End;
  End;
  If DEl[I].Row > DROWS Then DEl[I].Row := DROWS;
  If DEl[I].Col > DCOLS Then DEl[I].Col := 1;
  DSel := I;
  DesRedraw;
End;

Procedure DesDelete;
Var K : LongInt;
Begin
  If (DSel < 1) Or (DSel > DN) Then Exit;
  For K := DSel To DN - 1 Do DEl[K] := DEl[K + 1];
  Dec(DN);
  If DSel > DN Then DSel := DN;
  DesRedraw;
End;

{ FORM : changer l'ordre (haut / bas) ; SCREEN : deplacer d'une ligne }
Procedure DesMove(DR, DC : LongInt);
Var T : TDElem; J : LongInt;
Begin
  If (DSel < 1) Or (DSel > DN) Then Exit;
  If DForm Then
  Begin
    J := DSel + DR;
    If (DR = 0) Or (J < 1) Or (J > DN) Then Exit;
    T := DEl[DSel]; DEl[DSel] := DEl[J]; DEl[J] := T;
    DSel := J;
  End
  Else
  Begin
    DEl[DSel].Row := MaxI(1, MinI(DROWS, DEl[DSel].Row + DR));
    DEl[DSel].Col := MaxI(1, MinI(DCOLS, DEl[DSel].Col + DC));
  End;
  DesRedraw;
End;

{ --- proprietes de l'element choisi --- }

Procedure PropClose(Ok : Boolean);
Var I, V, E : LongInt; S : String;
Begin
  If PropFr = 0 Then Exit;
  I := PropI;
  If Ok And (I >= 1) And (I <= DN) Then
  Begin
    DEl[I].Txt := CtlText(PropCl, ID_PTXT);
    If WinWindowFromID(PropCl, ID_PNAME) <> 0 Then
    Begin
      S := CtlText(PropCl, ID_PNAME);
      If S <> '' Then DEl[I].Name := S;
    End;
    If WinWindowFromID(PropCl, ID_PTYPE) <> 0 Then
    Begin
      S := CtlText(PropCl, ID_PTYPE);
      If S <> '' Then DEl[I].Ty := S;
    End;
    Val(CtlText(PropCl, ID_PROW), V, E); If (E = 0) And (V >= 1) And (V <= DROWS) Then DEl[I].Row := V;
    Val(CtlText(PropCl, ID_PCOL), V, E); If (E = 0) And (V >= 1) And (V <= DCOLS) Then DEl[I].Col := V;
    If WinWindowFromID(PropCl, ID_PW) <> 0 Then
    Begin
      Val(CtlText(PropCl, ID_PW), V, E);
      If (E = 0) And (V >= 0) And (V <= DCOLS) Then DEl[I].W := V;
    End;
    If WinWindowFromID(PropCl, ID_PH) <> 0 Then
    Begin
      Val(CtlText(PropCl, ID_PH), V, E);
      If (E = 0) And (V >= 2) And (V <= DROWS) Then DEl[I].H := V;
    End;
    If WinWindowFromID(PropCl, ID_PEXTRA) <> 0 Then DEl[I].Extra := CtlText(PropCl, ID_PEXTRA);
    If WinWindowFromID(PropCl, ID_PRO) <> 0 Then DEl[I].RO := CtlChecked(PropCl, ID_PRO);
    If WinWindowFromID(PropCl, ID_PREQ) <> 0 Then DEl[I].Req := CtlChecked(PropCl, ID_PREQ);
  End;
  Dummy := WinDestroyWindow(PropFr);
  PropFr := 0; PropCl := 0;
  DesRedraw;
  If DesFr <> 0 Then Dummy := WinSetActiveWindow(HWND_DESKTOP, DesFr);
End;

{ libelles des lignes de la boite Proprietes (selon le genre d'element) }
Function PropLabel(Id : LongInt) : String;
Var K : LongInt;
Begin
  K := 0;
  If (PropI >= 1) And (PropI <= DN) Then K := DEl[PropI].Kind;
  Case Id Of
    ID_PTXT :
      Case K Of
        DE_FIELD : PropLabel := Acc('Libell^e (LABEL) :');
        DE_BUTTON : PropLabel := Acc('L^egende (CAPTION) :');
        DE_BOX : PropLabel := 'Titre du cadre :';
      Else
        PropLabel := 'Texte :';
      End;
    ID_PNAME : If K = DE_BUTTON Then PropLabel := 'Commande (Sys.UCommand) :' Else PropLabel := 'Variable / champ :';
    ID_PTYPE : PropLabel := 'Type Pascal/4 :';
    ID_PROW : PropLabel := 'Ligne (AT) :';
    ID_PCOL : PropLabel := 'Colonne :';
    ID_PW : If K = DE_BOX Then PropLabel := 'Largeur (SIZE) :' Else PropLabel := 'Largeur (WIDTH, 0 : du type) :';
    ID_PH : PropLabel := 'Hauteur (SIZE) :';
    ID_PEXTRA : PropLabel := 'Autres clauses :';
  Else
    PropLabel := '';
  End;
End;

Function PropProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Hps, Hh, Id, Ch : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  PropProc := 0;
  Case Msg Of
    WM_PAINT :
      Begin
        Hps := WinBeginPaint(H, 0, 0);
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_PALEGRAY);
        Hh := Rc[3];
        For Id := ID_PTXT To ID_PEXTRA Do
        Begin
          Ch := WinWindowFromID(H, Id);
          If Ch <> 0 Then
          Begin
            Dummy := WinQueryWindowRect(Ch, LongInt(@Rc));
            { position du controle : sa ligne, d'apres son numero }
            DlgText(Hps, Hh, 12, 10 + (Id - ID_PTXT) * 28, PropLabel(Id), CLR_BLACK);
          End;
        End;
        Dummy := WinEndPaint(Hps);
      End;
    WM_COMMAND : PropClose(Lo16(Mp1) = ID_DOK);
    WM_CHAR :
      If ((Lo16(Mp1) And KC_KEYUP) = 0) And ((Lo16(Mp1) And KC_VIRTUALKEY) <> 0) And (Hi16(Mp2) = VK_ESC) Then
        PropClose(False)
      Else If ((Lo16(Mp1) And KC_KEYUP) = 0) And ((Lo16(Mp1) And KC_VIRTUALKEY) <> 0) And
              ((Hi16(Mp2) = VK_ENTER) Or (Hi16(Mp2) = VK_NEWLINE)) Then
        PropClose(True)
      Else PropProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
    WM_CLOSE : PropClose(False);
  Else
    PropProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

{ ligne Id de la boite Proprietes : saisie a droite de son libelle }
Procedure PropRow(Hh, Id : LongInt; S : String);
Begin
  Dummy := MkEntry(PropCl, Id, 240, Hh - 10 - (Id - ID_PTXT) * 28 - 18, 220, S);
End;

Procedure ShowProps;
Var Hh, K : LongInt; Rc : Array[0..3] Of LongInt; T : String;
Begin
  If (DSel < 1) Or (DSel > DN) Then
  Begin
    ShowMsg(Acc('Choisissez d''abord un ^el^ement (clic sur le canevas).'), Acc('Propri^et^es'), MB_OK Or MB_INFORMATION);
    Exit;
  End;
  If PropFr <> 0 Then PropClose(False);
  PropI := DSel;
  K := DEl[DSel].Kind;
  Case K Of
    DE_TEXT : T := 'Texte';
    DE_FIELD : T := 'Champ';
    DE_BUTTON : T := 'Bouton';
  Else
    T := 'Cadre';
  End;
  PropFr := OpenBox('P4PROPS', Acc('Propri^et^es - ') + T, 490, 380, PropCl);
  If PropCl = 0 Then Exit;
  Dummy := WinQueryWindowRect(PropCl, LongInt(@Rc));
  Hh := Rc[3];
  PropRow(Hh, ID_PTXT, DEl[DSel].Txt);
  If (K = DE_FIELD) Or (K = DE_BUTTON) Then PropRow(Hh, ID_PNAME, DEl[DSel].Name);
  If K = DE_FIELD Then PropRow(Hh, ID_PTYPE, DEl[DSel].Ty);
  If Not DForm Then
  Begin
    PropRow(Hh, ID_PROW, IStr(DEl[DSel].Row));
    PropRow(Hh, ID_PCOL, IStr(DEl[DSel].Col));
  End;
  If (K = DE_BOX) Or ((K = DE_FIELD) And Not DForm) Then PropRow(Hh, ID_PW, IStr(DEl[DSel].W));
  If K = DE_BOX Then PropRow(Hh, ID_PH, IStr(DEl[DSel].H));
  If (K = DE_FIELD) And DForm Then PropRow(Hh, ID_PEXTRA, DEl[DSel].Extra);
  If K = DE_FIELD Then
  Begin
    Dummy := MkCheck(PropCl, ID_PRO, 12, 70, 220, 'Lecture seule (READONLY)', DEl[DSel].RO);
    If DForm Then Dummy := MkCheck(PropCl, ID_PREQ, 240, 70, 220, 'Obligatoire (REQUIRED)', DEl[DSel].Req);
  End;
  Dummy := WinCreateWindow(PropCl, WC_BUTTON, Z('OK'), WS_VISIBLE Or WS_TABSTOP Or BS_PUSHBUTTON Or BS_DEFAULT,
                           284, 12, 84, 26, PropCl, HWND_TOP, ID_DOK, 0, 0);
  Dummy := WinCreateWindow(PropCl, WC_BUTTON, Z('Annuler'), WS_VISIBLE Or WS_TABSTOP Or BS_PUSHBUTTON,
                           376, 12, 84, 26, PropCl, HWND_TOP, ID_DCANCEL, 0, 0);
  Dummy := WinInvalidateRect(PropCl, 0, 0);
  Dummy := WinSetFocus(HWND_DESKTOP, WinWindowFromID(PropCl, ID_PTXT));
End;

{ --- code Pascal/4 produit par le concepteur (DOut[1..DNOut]) --- }

Procedure DO_(S : String);
Begin
  If DNOut < 200 Then
  Begin
    Inc(DNOut);
    DOut[DNOut] := S;
  End;
End;

{ la variable N est-elle declaree dans le document W (ligne "N : ...") ? }
Function DeclaredIn(W : LongInt; N : String) : Boolean;
Var K, P : LongInt; S, U : String;
Begin
  DeclaredIn := False;
  If W < 0 Then Exit;
  U := UpStr(N);
  For K := 0 To Wins[W].NLines - 1 Do
  Begin
    S := UpStr(Trim(GetLine(W, K)));
    If Pos(U, S) = 1 Then
    Begin
      P := Length(U) + 1;
      While (P <= Length(S)) And (S[P] = ' ') Do Inc(P);
      { "Nom : Type" (pas "Nom := valeur") }
      If (P < Length(S)) And (S[P] = ':') And (S[P + 1] <> '=') Then
      Begin
        DeclaredIn := True;
        Exit;
      End;
    End;
  End;
End;

{ Var des champs d'un ecran (variables simples non declarees dans W) }
Procedure DGenVars(W : LongInt; Comment : Boolean);
Var I, N : LongInt;
Begin
  N := 0;
  For I := 1 To DN Do
    If (DEl[I].Kind = DE_FIELD) And IsIdent(DEl[I].Name) And Not DeclaredIn(W, DEl[I].Name) Then
    Begin
      If N = 0 Then
      Begin
        If Comment Then DO_('{ variables des champs de l''ecran ' + DName + ' }');
        DO_('Var');
      End;
      DO_('  ' + DEl[I].Name + ' : ' + DEl[I].Ty + ';');
      Inc(N);
    End;
  If N > 0 Then DO_('');
End;

Procedure DGenBlock;
Var I : LongInt; S : String;
Begin
  If DForm Then
  Begin
    DO_('Form ' + DName + ';');
    If DTitle <> '' Then DO_('  Title ' + PQuote(DTitle) + ';');
    For I := 1 To DN Do
      If DEl[I].Kind = DE_FIELD Then
      Begin
        S := '  Field ' + DEl[I].Name + ' : ' + DEl[I].Ty;
        If DEl[I].Req Then S := S + ' Required';
        If DEl[I].RO Then S := S + ' ReadOnly';
        If Trim(DEl[I].Extra) <> '' Then S := S + ' ' + Trim(DEl[I].Extra);
        If DEl[I].Txt <> '' Then S := S + ' Label ' + PQuote(DEl[I].Txt);
        DO_(S + ';');
      End;
    For I := 1 To DN Do
      If DEl[I].Kind = DE_BUTTON Then DO_('  Button ' + DEl[I].Name + ' Caption ' + PQuote(DEl[I].Txt) + ';');
    DO_('End;');
  End
  Else
  Begin
    DO_('Screen ' + DName + ';');
    If DTitle <> '' Then DO_('  Title ' + PQuote(DTitle) + ';');
    For I := 1 To DN Do
      Case DEl[I].Kind Of
        DE_TEXT : DO_('  Text ' + PQuote(DEl[I].Txt) + ' At ' + IStr(DEl[I].Row) + ', ' + IStr(DEl[I].Col) + ';');
        DE_BOX :
          DO_('  Box ' + PQuote(DEl[I].Txt) + ' At ' + IStr(DEl[I].Row) + ', ' + IStr(DEl[I].Col) + ' Size ' +
              IStr(MaxI(2, DEl[I].H)) + ', ' + IStr(MaxI(4, DEl[I].W)) + ';');
        DE_FIELD :
          Begin
            S := '  Field ' + DEl[I].Name + ' At ' + IStr(DEl[I].Row) + ', ' + IStr(DEl[I].Col);
            If DEl[I].W > 0 Then S := S + ' Width ' + IStr(DEl[I].W);
            If DEl[I].Txt <> '' Then S := S + ' Label ' + PQuote(DEl[I].Txt);
            If DEl[I].RO Then S := S + ' ReadOnly';
            DO_(S + ';');
          End;
        DE_BUTTON :
          DO_('  Button ' + DEl[I].Name + ' Caption ' + PQuote(DEl[I].Txt) + ' At ' + IStr(DEl[I].Row) + ', ' +
              IStr(DEl[I].Col) + ';');
      End;
    DO_('End;');
  End;
End;

{ les noms sont-ils valides ? }
Function DCheck : Boolean;
Var I, J : LongInt;
Begin
  DCheck := False;
  DesReadNames;
  If Not IsIdent(DName) Then
  Begin
    ShowMsg(Acc('Donnez un nom (identificateur) ^a l''^ecran ou au formulaire.'), 'Concepteur', MB_OK Or MB_WARNING);
    Exit;
  End;
  For I := 1 To DN Do
    If (DEl[I].Kind = DE_FIELD) Or (DEl[I].Kind = DE_BUTTON) Then
    Begin
      If DEl[I].Name = '' Then
      Begin
        DSel := I; DesRedraw;
        ShowMsg(Acc('Un champ ou un bouton n''a pas de nom.'), 'Concepteur', MB_OK Or MB_WARNING);
        Exit;
      End;
      If DForm And (DEl[I].Kind = DE_FIELD) And Not IsIdent(DEl[I].Name) Then
      Begin
        DSel := I; DesRedraw;
        ShowMsg(Acc('Un champ de formulaire est un identificateur simple : ') + DEl[I].Name, 'Concepteur',
                MB_OK Or MB_WARNING);
        Exit;
      End;
      For J := 1 To I - 1 Do
        If (DEl[J].Kind = DEl[I].Kind) And (UpStr(DEl[J].Name) = UpStr(DEl[I].Name)) Then
        Begin
          DSel := I; DesRedraw;
          ShowMsg(Acc('Nom en double : ') + DEl[I].Name, 'Concepteur', MB_OK Or MB_WARNING);
          Exit;
        End;
    End;
  DCheck := True;
End;

{ inserer DOut dans le document W avant la ligne L }
Procedure DInsertLines(W, L : LongInt);
Var K : LongInt;
Begin
  For K := 1 To DNOut Do
    If Not DocIns(W, L + K - 1, DOut[K]) Then Break;
  Wins[W].Modified := True;
  Wins[W].CY := L; Wins[W].CX := 0;
  Wins[W].SelOn := False;
  ShowCursor(W);
End;

{ l'EDI devant le concepteur : le resultat (source modifie, nouveau
  programme, code) se voit ; le concepteur reste ouvert derriere (Outils,
  Concepteur le ramene devant) }
Procedure DesShowIde;
Begin
  Dummy := WinSetWindowPos(Frame, HWND_TOP, 0, 0, 0, 0, SWP_ZORDER Or SWP_ACTIVATE);
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
End;

{ Appliquer : remplacer le bloc lu dans le source, sinon inserer au curseur }
Procedure DesApply;
Var W, L, K : LongInt; S : String;
Begin
  If Not DCheck Then Exit;
  W := SrcWin;
  If W < 0 Then
  Begin
    ShowMsg(Acc('Aucun source ouvert : utilisez Nouveau programme.'), 'Concepteur', MB_OK Or MB_INFORMATION);
    Exit;
  End;
  DNOut := 0;
  If Not DForm Then DGenVars(W, True);
  DGenBlock;
  { bloc lu : toujours a sa place ? (premiere ligne : SCREEN/FORM Nom) }
  If (DSrcW = W) And (DSrcL1 >= 0) And (DSrcL2 >= DSrcL1) And (DSrcL2 < Wins[W].NLines) Then
  Begin
    S := UpStr(Trim(GetLine(W, DSrcL1)));
    If (Pos('SCREEN ' + UpStr(DSrcName), S) = 1) Or (Pos('FORM ' + UpStr(DSrcName), S) = 1) Then
    Begin
      For K := DSrcL2 DownTo DSrcL1 Do DocDel(W, K);
      L := DSrcL1;
      DInsertLines(W, L);
      DSrcL2 := L + DNOut - 1;
      { les variables ajoutees avant le bloc : le bloc lui-meme commence apres }
      For K := 1 To DNOut Do
        If (Pos('SCREEN ', UpStr(DOut[K])) = 1) Or (Pos('FORM ', UpStr(DOut[K])) = 1) Then DSrcL1 := L + K - 1;
      DSrcName := DName;
      Activate(W);
      StatusMsg := Acc('Concepteur : ') + DName + Acc(' remplac^e dans ') + NameOf(WinTitle(W));
      Redraw;
      DesShowIde;
      Exit;
    End;
  End;
  L := Wins[W].CY;
  DO_('');
  DInsertLines(W, L);
  DSrcW := W; DSrcL1 := L; DSrcL2 := L + DNOut - 2; DSrcName := DName;
  For K := 1 To DNOut Do
    If (Pos('SCREEN ', UpStr(DOut[K])) = 1) Or (Pos('FORM ', UpStr(DOut[K])) = 1) Then DSrcL1 := L + K - 1;
  Activate(W);
  StatusMsg := Acc('Concepteur : ') + DName + Acc(' ins^er^e ^a la ligne ') + IStr(L + 1);
  Redraw;
  DesShowIde;
End;

{ Nouveau programme : un programme complet qui affiche l'ecran }
Procedure DesNewDoc;
Var W, I : LongInt;
Begin
  If Not DCheck Then Exit;
  DNOut := 0;
  DO_('{ ' + DName + Acc(' - programme cr^e^e par le concepteur d''^ecrans de Pascal/4 Developer }'));
  DO_('Program ' + DName + 'Prg;');
  DO_('');
  If Not DForm Then DGenVars(-1, False);
  DGenBlock;
  DO_('');
  DO_('Begin');
  DO_('  Call Screen ' + DName + ';');
  DO_('  WriteLn(''Commande : '', Sys.UCommand);');
  For I := 1 To DN Do
    If DEl[I].Kind = DE_FIELD Then
    Begin
      If DForm Then DO_('  WriteLn(' + PQuote(DEl[I].Name + ' : ') + ', ' + DName + '.' + DEl[I].Name + ');')
      Else DO_('  WriteLn(' + PQuote(DEl[I].Name + ' : ') + ', ' + DEl[I].Name + ');');
    End;
  DO_('End.');
  W := NewDoc;
  If W < 0 Then Exit;
  DocDel(W, 0);
  DInsertLines(W, 0);
  Wins[W].CY := 0;
  DSrcW := W; DSrcL1 := -1; DSrcL2 := -1;
  For I := 1 To DNOut Do
    If (Pos('SCREEN ', UpStr(DOut[I])) = 1) Or (Pos('FORM ', UpStr(DOut[I])) = 1) Then DSrcL1 := I - 1;
  For I := DNOut DownTo 1 Do
    If (DSrcL2 < 0) And (DSrcL1 >= 0) And (I - 1 > DSrcL1) And (UpStr(Trim(DOut[I])) = 'END;') Then DSrcL2 := I - 1;
  DSrcName := DName;
  Activate(W);
  StatusMsg := Acc('Nouveau programme : F9 compile, Ctrl+F9 ex^ecute l''^ecran ') + DName;
  Redraw;
  DesShowIde;
End;

{ --- lecture de l'ecran ou du formulaire sous le curseur du source --- }

{ lexeme suivant de S a partir de I (DTS..DTE-1 : son texte) ; chaine :
  le texte sans apostrophes, precede de #1 }
Function DTok(Var S : String; Var I : LongInt) : String;
Var R : String;
Begin
  While (I <= Length(S)) And (S[I] = ' ') Do Inc(I);
  DTS := I;
  R := '';
  If I > Length(S) Then
  Begin
    DTE := I;
    DTok := '';
    Exit;
  End;
  If S[I] = '''' Then
  Begin
    R := #1;
    Inc(I);
    While I <= Length(S) Do
    Begin
      If S[I] = '''' Then
      Begin
        If (I < Length(S)) And (S[I + 1] = '''') Then
        Begin
          R := R + '''';
          I := I + 2;
          Continue;
        End;
        Inc(I);
        Break;
      End;
      R := R + S[I];
      Inc(I);
    End;
  End
  Else If IsIdCh(S[I]) Or (S[I] = '.') Then
  Begin
    While (I <= Length(S)) And (IsIdCh(S[I]) Or (S[I] = '.')) Do
    Begin
      R := R + S[I];
      Inc(I);
    End;
  End
  Else
  Begin
    R := S[I];
    Inc(I);
  End;
  DTE := I;
  DTok := R;
End;

Function TokNum(T : String; Def : LongInt) : LongInt;
Var V, E : LongInt;
Begin
  Val(T, V, E);
  If E = 0 Then TokNum := V Else TokNum := Def;
End;

Function TokStr(T : String) : String;
Begin
  If (T <> '') And (T[1] = #1) Then TokStr := Copy(T, 2, 255) Else TokStr := T;
End;

{ une instruction du bloc (sans le ';' final) }
Procedure DReadStmt(S : String);
Var I, K, E0 : LongInt; T, U : String;
Begin
  I := 1;
  T := DTok(S, I); U := UpStr(T);
  If U = 'TITLE' Then
  Begin
    DTitle := TokStr(DTok(S, I));
    Exit;
  End;
  If (U <> 'TEXT') And (U <> 'FIELD') And (U <> 'BUTTON') And (U <> 'BOX') Then Exit;
  If DN >= DMAX Then Exit;
  Inc(DN);
  K := DN;
  FillChar(DEl[K], SizeOf(TDElem), 0);
  DEl[K].Row := 1; DEl[K].Col := 2;
  If U = 'TEXT' Then
  Begin
    DEl[K].Kind := DE_TEXT;
    DEl[K].Txt := TokStr(DTok(S, I));
  End
  Else If U = 'BOX' Then
  Begin
    DEl[K].Kind := DE_BOX; DEl[K].H := 3; DEl[K].W := 40;
    T := DTok(S, I);
    If UpStr(T) <> 'AT' Then DEl[K].Txt := TokStr(T) Else I := DTS;
  End
  Else If U = 'BUTTON' Then
  Begin
    DEl[K].Kind := DE_BUTTON;
    DEl[K].Name := TokStr(DTok(S, I));
    DEl[K].Txt := DEl[K].Name;
  End
  Else
  Begin
    DEl[K].Kind := DE_FIELD;
    DEl[K].Name := DTok(S, I);
    DEl[K].Txt := '';
    DEl[K].Ty := 'String[20]';
    { FORM : Field Nom : type clauses }
    T := DTok(S, I);
    If T = ':' Then
    Begin
      E0 := I;
      While I <= Length(S) Do
      Begin
        T := UpStr(DTok(S, I));
        If (T = 'REQUIRED') Or (T = 'OBLIGATORY') Or (T = 'READONLY') Or (T = 'LABEL') Or (T = 'RANGE') Or
           (T = 'PATTERN') Or (T = 'VALUES') Or (T = 'DEFAULT') Or (T = 'MINIMUM') Or (T = 'MAXIMUM') Or
           (T = 'UNIQUE') Or (T = 'MIN') Or (T = 'MAX') Or (T = 'VALIDATE') Or (T = 'REFERENCES') Or (T = '') Then
        Begin
          I := DTS;
          Break;
        End;
      End;
      DEl[K].Ty := Trim(Copy(S, E0, I - E0));
    End
    Else I := DTS;
  End;
  { clauses }
  While I <= Length(S) Do
  Begin
    T := DTok(S, I); U := UpStr(T);
    If U = '' Then Break;
    If U = 'AT' Then
    Begin
      DEl[K].Row := TokNum(DTok(S, I), 1);
      If DTok(S, I) <> ',' Then I := DTS;
      DEl[K].Col := TokNum(DTok(S, I), 2);
    End
    Else If U = 'SIZE' Then
    Begin
      DEl[K].H := TokNum(DTok(S, I), 3);
      If DTok(S, I) <> ',' Then I := DTS;
      DEl[K].W := TokNum(DTok(S, I), 40);
    End
    Else If U = 'WIDTH' Then DEl[K].W := TokNum(DTok(S, I), 0)
    Else If (U = 'LABEL') Or (U = 'CAPTION') Then DEl[K].Txt := TokStr(DTok(S, I))
    Else If U = 'READONLY' Then DEl[K].RO := True
    Else If (U = 'REQUIRED') Or (U = 'OBLIGATORY') Then DEl[K].Req := True
    Else If DEl[K].Kind = DE_FIELD Then
    Begin
      { autre clause de formulaire : gardee telle quelle }
      E0 := DTS;
      Repeat
        T := UpStr(DTok(S, I));
      Until (T = '') Or (T = 'LABEL') Or (T = 'READONLY') Or (T = 'REQUIRED') Or (T = 'OBLIGATORY');
      If T <> '' Then I := DTS;
      If DEl[K].Extra <> '' Then DEl[K].Extra := DEl[K].Extra + ' ';
      DEl[K].Extra := DEl[K].Extra + Trim(Copy(S, E0, I - E0));
    End;
  End;
  If DEl[K].Row < 1 Then DEl[K].Row := 1;
  If DEl[K].Row > DROWS Then DEl[K].Row := DROWS;
  If DEl[K].Col < 1 Then DEl[K].Col := 1;
  If DEl[K].Col > DCOLS Then DEl[K].Col := DCOLS;
End;

{ lit le SCREEN ou le FORM qui contient la ligne du curseur (ou le
  premier au-dessus) ; Faux : aucun }
Function DesReadSource(Quiet : Boolean) : Boolean;
Var W, L, K, E, J : LongInt; S, U, St : String; InQ : Boolean;
Begin
  DesReadSource := False;
  W := SrcWin;
  If W < 0 Then Exit;
  L := -1;
  For K := Wins[W].CY DownTo 0 Do
  Begin
    U := UpStr(Trim(GetLine(W, K)));
    If (Pos('SCREEN ', U) = 1) Or (Pos('FORM ', U) = 1) Then
    Begin
      L := K;
      Break;
    End;
  End;
  If L < 0 Then
  Begin
    If Not Quiet Then
      ShowMsg(Acc('Aucune d^eclaration SCREEN ou FORM au-dessus du curseur dans ') + NameOf(WinTitle(W)) + '.',
              'Concepteur', MB_OK Or MB_INFORMATION);
    Exit;
  End;
  DN := 0; DSel := 0; DTitle := '';
  U := UpStr(Trim(GetLine(W, L)));
  DForm := Pos('FORM ', U) = 1;
  S := Trim(GetLine(W, L));
  J := 1;
  St := DTok(S, J);
  DName := DTok(S, J);
  { instructions jusqu'a END ; }
  E := -1;
  St := '';
  K := L + 1;
  While K < Wins[W].NLines Do
  Begin
    S := Trim(GetLine(W, K));
    { commentaire de ligne entiere : ignore }
    If (S <> '') And (S[1] <> '{') Then
    Begin
      If (UpStr(S) = 'END;') Or (UpStr(S) = 'END') Then
      Begin
        E := K;
        Break;
      End;
      InQ := False;
      For J := 1 To Length(S) Do
      Begin
        If S[J] = '''' Then InQ := Not InQ;
        If (S[J] = ';') And Not InQ Then
        Begin
          DReadStmt(Trim(St + ' ' + Copy(S, 1, J - 1)));
          St := '';
          S[J] := #0;
        End;
      End;
      { reste de la ligne apres le dernier ';' }
      J := Length(S);
      While (J > 0) And (S[J] <> #0) Do Dec(J);
      St := Trim(St + ' ' + Copy(S, J + 1, 255));
      If UpStr(Trim(St)) = 'END' Then
      Begin
        E := K;
        Break;
      End;
    End;
    Inc(K);
  End;
  If E < 0 Then E := MinI(K, Wins[W].NLines - 1);
  DSrcW := W; DSrcL1 := L; DSrcL2 := E; DSrcName := DName;
  If DN > 0 Then DSel := 1;
  DesShowNames;
  DesRedraw;
  DesReadSource := True;
End;

{ --- fenetre du concepteur --- }

Procedure DesSetType(Form : Boolean);
Var M : LongInt;
Begin
  DForm := Form;
  M := WinWindowFromID(DesFr, $8005);
  If Form Then
  Begin
    Dummy := WinSendMsg(M, MM_SETITEMATTR, CM_DFORM Or $10000, MIA_CHECKED Or (MIA_CHECKED Shl 16));
    Dummy := WinSendMsg(M, MM_SETITEMATTR, CM_DSCREEN Or $10000, MIA_CHECKED);
  End
  Else
  Begin
    Dummy := WinSendMsg(M, MM_SETITEMATTR, CM_DSCREEN Or $10000, MIA_CHECKED Or (MIA_CHECKED Shl 16));
    Dummy := WinSendMsg(M, MM_SETITEMATTR, CM_DFORM Or $10000, MIA_CHECKED);
  End;
  DesRedraw;
End;

Procedure DesBuildMenu;
Var H0, H1 : LongInt;
Begin
  MenuLen := 0;
  H0 := MenuOpen;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 900, Acc('~^Ecran'));
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, CM_DCLEAR, '~Nouveau');
  MItem(MIS_TEXT, 0, CM_DREAD, Acc('~Lire le source au curseur'));
  MSep;
  MItem(MIS_TEXT, 0, CM_DAPPLY, '~Appliquer au source');
  MItem(MIS_TEXT, 0, CM_DNEWDOC, 'Nouveau ~programme');
  MItem(MIS_TEXT, 0, CM_DPREVIEW, '~Code Pascal/4...');
  MSep;
  MItem(MIS_TEXT, 0, CM_DCLOSE, '~Fermer' + Chr(9) + 'Echap');
  MenuClose(H1, 8);
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 910, Acc('^E~l^ement'));
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, CM_DTEXT, '~Texte');
  MItem(MIS_TEXT, 0, CM_DFIELD, '~Champ');
  MItem(MIS_TEXT, 0, CM_DBUTTON, '~Bouton');
  MItem(MIS_TEXT, 0, CM_DBOX, 'C~adre');
  MSep;
  MItem(MIS_TEXT, 0, CM_DPROPS, Acc('~Propri^et^es...') + Chr(9) + 'Entr' + Chr(130) + 'e');
  MItem(MIS_TEXT, 0, CM_DDEL, '~Supprimer' + Chr(9) + 'Suppr');
  MItem(MIS_TEXT, 0, CM_DUP, '~Monter' + Chr(9) + 'Ctrl+Haut');
  MItem(MIS_TEXT, 0, CM_DDOWN, '~Descendre' + Chr(9) + 'Ctrl+Bas');
  MenuClose(H1, 9);
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, 920, '~Type');
  H1 := MenuOpen;
  MItem(MIS_TEXT, MIA_CHECKED, CM_DSCREEN, Acc('^Ecran (~SCREEN, disposition libre)'));
  MItem(MIS_TEXT, 0, CM_DFORM, '~Formulaire (FORM, disposition automatique)');
  MenuClose(H1, 2);
  MenuClose(H0, 3);
  Dummy := WinCreateMenu(DesFr, LongInt(@MenuT));
End;

Procedure DesPreview;
Var K, W : LongInt;
Begin
  If Not DCheck Then Exit;
  DNOut := 0;
  If Not DForm Then DGenVars(-1, True);
  DGenBlock;
  { dans une fenetre de l'editeur (a copier ou a enregistrer) }
  W := NewFilledDoc(DNOut);
  If W < 0 Then Exit;
  For K := 1 To DNOut Do
    If Not DocIns(W, K - 1, DOut[K]) Then Break;
  Wins[W].Caption := 'Code Pascal/4 : ' + DName;
  Wins[W].Modified := False;
  Activate(W);
  Redraw;
  DesShowIde;
End;

Procedure DesClose;
Begin
  If PropFr <> 0 Then PropClose(False);
  If DesFr <> 0 Then
  Begin
    DesReadNames;
    Dummy := WinDestroyWindow(DesFr);
  End;
  DesFr := 0; DesCl := 0;
  Dummy := WinSetActiveWindow(HWND_DESKTOP, Frame);
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
End;

Procedure DesCommand(Id : LongInt);
Begin
  Case Id Of
    CM_DCLEAR :
      Begin
        DN := 0; DSel := 0; DSrcW := -1; DSrcL1 := -1;
        DName := 'Ecran1'; DTitle := '';
        DesShowNames;
        DesRedraw;
      End;
    CM_DREAD : If DesReadSource(False) Then ;
    CM_DAPPLY : DesApply;
    CM_DNEWDOC : DesNewDoc;
    CM_DPREVIEW : DesPreview;
    CM_DCLOSE : DesClose;
    CM_DTEXT : DesAdd(DE_TEXT);
    CM_DFIELD : DesAdd(DE_FIELD);
    CM_DBUTTON : DesAdd(DE_BUTTON);
    CM_DBOX : DesAdd(DE_BOX);
    CM_DPROPS : ShowProps;
    CM_DDEL : DesDelete;
    CM_DUP : DesMove(-1, 0);
    CM_DDOWN : DesMove(1, 0);
    CM_DSCREEN : DesSetType(False);
    CM_DFORM : DesSetType(True);
  End;
End;

{ cellule sous le point (X, Y) du client (Y depuis le haut) }
Procedure DesCell(X, Y : LongInt; Var R, C : LongInt);
Begin
  C := (X - DGX) Div CHW + 1;
  R := (Y - DGY) Div CHH + 1;
  If X < DGX Then C := 0;
  If Y < DGY Then R := 0;
End;

Function DesProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Rc : Array[0..3] Of LongInt; Hh, X, Y, R, C, R0, C0, Fl, Vk : LongInt;
Begin
  DesProc := 0;
  Case Msg Of
    WM_PAINT : DesPaint(H);
    WM_COMMAND :
      Case Lo16(Mp1) Of
        ID_BTEXT : DesAdd(DE_TEXT);
        ID_BFIELD : DesAdd(DE_FIELD);
        ID_BBUTTON : DesAdd(DE_BUTTON);
        ID_BBOX : DesAdd(DE_BOX);
        ID_BPROPS : ShowProps;
        ID_BDEL : DesDelete;
        ID_BAPPLY : DesApply;
        ID_BNEWDOC : DesNewDoc;
      Else
        DesCommand(Lo16(Mp1));
      End;
    WM_BUTTON1DOWN, WM_BUTTON1DBLCLK :
      Begin
        Dummy := WinSetFocus(HWND_DESKTOP, H);
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        Hh := Rc[3];
        X := S16(Mp1); Y := Hh - 1 - S16(Mp1 Shr 16);
        DesCell(X, Y, R, C);
        If (R >= 1) And (R <= DROWS) And (C >= 1) And (C <= DCOLS) Then
        Begin
          DSel := DHit(R, C);
          If (DSel > 0) And (Msg = WM_BUTTON1DBLCLK) Then
          Begin
            DesRedraw;
            ShowProps;
          End
          Else If (DSel > 0) And Not DForm Then
          Begin
            DPos(DSel, R0, C0);
            DDR := R - R0; DDC := C - C0;
            DDrag := True;
            Dummy := WinSetCapture(HWND_DESKTOP, H);
          End;
          DesRedraw;
        End;
        DesProc := 1;
      End;
    WM_MOUSEMOVE :
      Begin
        If DDrag And (DSel >= 1) And (DSel <= DN) Then
        Begin
          Dummy := WinQueryWindowRect(H, LongInt(@Rc));
          Hh := Rc[3];
          X := S16(Mp1); Y := Hh - 1 - S16(Mp1 Shr 16);
          DesCell(X, Y, R, C);
          R := MaxI(1, MinI(DROWS, R - DDR));
          C := MaxI(1, MinI(DCOLS, C - DDC));
          If (R <> DEl[DSel].Row) Or (C <> DEl[DSel].Col) Then
          Begin
            DEl[DSel].Row := R; DEl[DSel].Col := C;
            DesRedraw;
          End;
        End;
        DesProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
      End;
    WM_BUTTON1UP :
      Begin
        If DDrag Then Dummy := WinSetCapture(HWND_DESKTOP, 0);
        DDrag := False;
        DesProc := 1;
      End;
    WM_CHAR :
      Begin
        Fl := Lo16(Mp1); Vk := Hi16(Mp2);
        If ((Fl And KC_KEYUP) = 0) And ((Fl And KC_VIRTUALKEY) <> 0) Then
        Begin
          If (Fl And KC_CTRL) <> 0 Then
          Begin
            If Vk = VK_UP Then Begin DesMove(-1, 0); Exit; End;
            If Vk = VK_DOWN Then Begin DesMove(1, 0); Exit; End;
          End;
          Case Vk Of
            VK_ESC : Begin DesClose; Exit; End;
            VK_DELETE : Begin DesDelete; Exit; End;
            VK_ENTER, VK_NEWLINE : Begin ShowProps; Exit; End;
            VK_UP : If Not DForm Then Begin DesMove(-1, 0); Exit; End;
            VK_DOWN : If Not DForm Then Begin DesMove(1, 0); Exit; End;
            VK_LEFT : If Not DForm Then Begin DesMove(0, -1); Exit; End;
            VK_RIGHT : If Not DForm Then Begin DesMove(0, 1); Exit; End;
            VK_TAB :
              If DN > 0 Then
              Begin
                Inc(DSel);
                If DSel > DN Then DSel := 1;
                DesRedraw;
                Exit;
              End;
          End;
        End;
        DesProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
      End;
    WM_CLOSE : DesClose;
  Else
    DesProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

Procedure MkButton(H, Id, X, Y, Wd : LongInt; S : String);
Begin
  Dummy := WinCreateWindow(H, WC_BUTTON, Z(S), WS_VISIBLE Or BS_PUSHBUTTON, X, Y, Wd, 26, H, HWND_TOP, Id, 0, 0);
End;

{ Outils, Concepteur d'ecrans et de formulaires : la fenetre s'ouvre sur
  l'ecran ou le formulaire du curseur s'il y en a un, sinon sur un ecran
  vide (ou sur le dernier dessine) }
Procedure ShowDesigner;
Var Fl, Sw, Sh, Hh, Wd, Ht : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  If DesFr <> 0 Then
  Begin
    Dummy := WinSetWindowPos(DesFr, HWND_TOP, 0, 0, 0, 0, SWP_ZORDER Or SWP_ACTIVATE);
    Dummy := WinSetActiveWindow(HWND_DESKTOP, DesFr);
    Exit;
  End;
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_DLGBORDER Or FCF_TASKLIST;
  DesCl := 0;
  DesFr := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('P4DESIGN'),
                              Z2(Acc('Concepteur d''^ecrans et de formulaires')), 0, 0, 0, LongInt(@DesCl));
  If DesFr = 0 Then Exit;
  DesBuildMenu;
  { taille du cadre : celle du client voulu + bordures, titre et menu }
  Wd := DCLW + 8; Ht := DCLH + 50;
  Sw := WinQuerySysValue(HWND_DESKTOP, 20); Sh := WinQuerySysValue(HWND_DESKTOP, 21);
  Dummy := WinSetWindowPos(DesFr, HWND_TOP, 0, 0, Wd, Ht, SWP_SIZE);
  { corriger d'apres la zone client obtenue (bordures, titre, menu) }
  Dummy := WinQueryWindowRect(DesCl, LongInt(@Rc));
  If (Rc[2] > 0) And (Rc[3] > 0) Then
  Begin
    Wd := Wd + DCLW - Rc[2];
    Ht := Ht + DCLH - Rc[3];
  End;
  Dummy := WinSetWindowPos(DesFr, HWND_TOP, MaxI(0, (Sw - Wd) Div 2), MaxI(0, (Sh - Ht) Div 2), Wd, Ht,
                           SWP_SIZE Or SWP_MOVE Or SWP_SHOW Or SWP_ZORDER Or SWP_ACTIVATE);
  Dummy := WinQueryWindowRect(DesCl, LongInt(@Rc));
  Hh := Rc[3];
  DesNameEf := MkEntry(DesCl, ID_DNAME, 56, Hh - 26, 130, DName);
  DesTitleEf := MkEntry(DesCl, ID_DTITLE, 264, Hh - 26, 220, DTitle);
  MkButton(DesCl, ID_BTEXT, 8, 6, 62, 'Texte');
  MkButton(DesCl, ID_BFIELD, 74, 6, 62, 'Champ');
  MkButton(DesCl, ID_BBUTTON, 140, 6, 62, 'Bouton');
  MkButton(DesCl, ID_BBOX, 206, 6, 62, 'Cadre');
  MkButton(DesCl, ID_BPROPS, 276, 6, 92, Acc('Propri^et^es'));
  MkButton(DesCl, ID_BAPPLY, 372, 6, 94, 'Appliquer');
  MkButton(DesCl, ID_BNEWDOC, 470, 6, 114, 'Nouveau prog.');
  { l'ecran du curseur, s'il y en a un }
  If Not DesReadSource(True) Then
  Begin
    If DName = '' Then DName := 'Ecran1';
    DesShowNames;
  End;
  DesSetType(DForm);
  Dummy := WinSetActiveWindow(HWND_DESKTOP, DesFr);
  Dummy := WinSetFocus(HWND_DESKTOP, DesCl);
End;

Procedure Quit;
Begin
  If CloseAll Then Dummy := WinPostMsg(Client, WM_QUIT, 0, 0);
End;

Procedure Command(Id : LongInt);
Var W, K : LongInt;
Begin
  W := ActEdit;
  Case Id Of
    CM_NEW : If NewDoc >= 0 Then ;
    CM_OPEN : OpenFileDlg(DM_OPEN);
    CM_NEWTPL : TplDlg;
    CM_IMPORT : OpenFileDlg(DM_IMPORT);
    CM_SAVE : If SrcWin >= 0 Then If SaveDoc(SrcWin) Then ;
    CM_ENCUTF8 : SetEnc(SrcWin, EN_UTF8);
    CM_ENCBOM : SetEnc(SrcWin, EN_BOM);
    CM_ENC850 : SetEnc(SrcWin, EN_850);
    CM_REOPENU8 : ReloadDoc(SrcWin, EN_UTF8);
    CM_REOPEN850 : ReloadDoc(SrcWin, EN_850);
    CM_SAVEAS :
      If SrcWin >= 0 Then
      Begin
        If Wins[SrcWin].FileName <> '' Then OpenInput(DM_SAVEAS, 'Enregistrer sous', 'Nom du fichier :', Wins[SrcWin].FileName)
        Else OpenInput(DM_SAVEAS, 'Enregistrer sous', 'Nom du fichier :', WorkDir + 'NONAME' + IStr(Wins[SrcWin].Untitled) + '.P4');
      End;
    CM_SAVEALL :
      For K := 0 To MAXWIN - 1 Do
        If Wins[K].Used And (Wins[K].Kind = WK_EDIT) And Wins[K].Modified And (Wins[K].FileName <> '') Then
          If SaveFile(K, Wins[K].FileName) Then Redraw;
    CM_CLOSE : If TopWin >= 0 Then If CloseWin(TopWin) Then ;
    CM_EXIT : Quit;
    CM_CUT : If W >= 0 Then Begin CutSel(W); Redraw; End;
    CM_COPY : If W >= 0 Then CopySel(W);
    CM_PASTE : If W >= 0 Then Begin Paste(W); Redraw; End;
    CM_CLEAR : If W >= 0 Then Begin If DeleteSel(W) Then ; Redraw; End;
    CM_SELALL : If W >= 0 Then Begin SelectAll(W); Redraw; End;
    CM_FIND : If SrcWin >= 0 Then OpenInput(DM_FIND, 'Rechercher', Acc('Texte ^a rechercher :'), FindText);
    CM_FINDNEXT : If FindText = '' Then Command(CM_FIND) Else FindAgain(SrcWin);
    CM_GOTO :
      If SrcWin >= 0 Then
        OpenInput(DM_GOTO, Acc('Aller ^a la ligne'), Acc('Num^ero de ligne (1 ^a ') + IStr(Wins[SrcWin].NLines) + ') :',
                  IStr(Wins[SrcWin].CY + 1));
    CM_OPENCUR : OpenAtCursor;
    CM_RUN : RunProgram;
    CM_PARAMS : OpenInput(DM_PARAMS, Acc('Param^gtres'), Acc('Param^gtres du programme :'), RunParams);
    CM_COMPILE :
      Begin
        PendRun := False;
        If Compile Then ;
      End;
    CM_SYNTAX :
      Begin
        PendRun := False;
        If CompileMode(1) Then ;
      End;
    CM_TRANSLATE :
      Begin
        PendRun := False;
        If CompileMode(2) Then ;
      End;
    CM_OPENGEN :
      If (LastGen <> '') And FileExists(LastGen) Then
      Begin
        K := FindDoc(LastGen);
        If (K >= 0) And Not Wins[K].Modified Then CloseWinNow(K);
        If OpenDoc(LastGen, False) >= 0 Then ;
      End
      Else ShowMsg(Acc('Aucun programme Pascal traduit : utilisez Compiler - Traduire en Pascal ') +
                   Acc('(ou l''option /K du compilateur).'), 'Pascal/4 Developer', MB_OK Or MB_INFORMATION);
    CM_OPTIONS : ShowOptions;
    CM_DESIGNER : ShowDesigner;
    CM_LANGREF : ShowLangRef;
    CM_INFO : ShowInfo;
    CM_TGTPM : SetTarget(0);
    CM_TGTCON : SetTarget(1);
    CM_TILE : Tile;
    CM_CASCADE : Cascade;
    CM_NEXT : NextWin;
    CM_MESSAGES : ShowMessages;
    CM_WIN0 : WinListDlg;
    CM_CLOSEALL : If CloseAll Then ;
    CM_KEYS : ShowKeys;
    CM_ABOUT : ShowAbout;
  End;
  { apres un menu, le clavier revient a l'editeur (sauf dialogue ouvert) }
  If (DlgFr = 0) And (InfoFr = 0) And (AboutFr = 0) And (OptFr = 0) And
     (WinQueryActiveWindow(HWND_DESKTOP) = Frame) Then
    Dummy := WinSetFocus(HWND_DESKTOP, Client);
End;

{ ==================================================================== }
{ Souris                                                                }
{ ==================================================================== }

{ fenetre sous le point (X, Y), de la plus haute a la plus basse }
Function HitWin(X, Y : LongInt) : LongInt;
Var K, W, Wx, Wy, Wd, Ht : LongInt;
Begin
  HitWin := -1;
  For K := NZ - 1 DownTo 0 Do
  Begin
    W := ZOrd[K];
    Geo(W, Wx, Wy, Wd, Ht);
    If (X >= Wx) And (X < Wx + Wd) And (Y >= Wy) And (Y < Wy + Ht) Then
    Begin
      HitWin := W;
      Exit;
    End;
  End;
End;

{ position du texte (colonne, ligne) sous le point (X, Y) }
Procedure TextPos(W, X, Y : LongInt; Var C, L : LongInt);
Var X1, Y1, X2, Y2 : LongInt;
Begin
  TextArea(W, X1, Y1, X2, Y2);
  C := Wins[W].LeftC + (X - X1 - 4 + CHW Div 2) Div CHW;
  If X - X1 - 4 < 0 Then C := Wins[W].LeftC;
  If Y < Y1 Then L := Wins[W].TopL - 1
  Else L := Wins[W].TopL + (Y - Y1) Div CHH;
  If C < 0 Then C := 0;
  If C > MAXLEN Then C := MAXLEN;
  If L < 0 Then L := 0;
  If L >= ContentLines(W) Then L := ContentLines(W) - 1;
  If L < 0 Then L := 0;
End;

Procedure ThumbDrag(W, Pos : LongInt; Vert : Boolean);
Var X1, Y1, X2, Y2, L, TP, TS, Total, Vis, NewP : LongInt;
Begin
  TextArea(W, X1, Y1, X2, Y2);
  If Vert Then
  Begin
    L := Y2 - Y1 - 2 * SBW; Total := ContentLines(W); Vis := Rows(W);
    ThumbOf(L, Total, Vis, Wins[W].TopL, TP, TS);
    NewP := Pos - Y1 - SBW - DragDY;
  End
  Else
  Begin
    L := X2 - X1 - 2 * SBW; Total := MAXLEN + 1; Vis := Cols(W);
    ThumbOf(L, Total, Vis, Wins[W].LeftC, TP, TS);
    NewP := Pos - X1 - SBW - DragDX;
  End;
  If L - TS <= 0 Then Exit;
  NewP := (NewP * (Total - Vis) + (L - TS) Div 2) Div (L - TS);
  If NewP > Total - Vis Then NewP := Total - Vis;
  If NewP < 0 Then NewP := 0;
  If Vert Then Wins[W].TopL := NewP Else Wins[W].LeftC := NewP;
  Redraw;
End;

Procedure ButtonDown(X, Y, Kc : LongInt; Dbl : Boolean);
Var W, Wx, Wy, Wd, Ht, B, X1, Y1, X2, Y2, L, TP, TS, C, Ln0 : LongInt;
Begin
  W := HitWin(X, Y);
  If W < 0 Then Exit;
  If W <> TopWin Then Activate(W);
  Geo(W, Wx, Wy, Wd, Ht);
  TextArea(W, X1, Y1, X2, Y2);
  B := TTLH - 4;
  { barre de titre }
  If (Y >= Wy + BRD) And (Y < Wy + BRD + TTLH) Then
  Begin
    If (X >= Wx + BRD + 2) And (X < Wx + BRD + 2 + B) Then
    Begin
      If CloseWin(W) Then ;
      Exit;
    End;
    If (X >= Wx + Wd - BRD - 2 - B) And (X < Wx + Wd - BRD - 2) Then
    Begin
      ToggleMax(W);
      Exit;
    End;
    If Dbl Then
    Begin
      ToggleMax(W);
      Exit;
    End;
    If Not Wins[W].Max Then
    Begin
      Drag := DG_MOVE; DragWin := W; DragDX := X - Wx; DragDY := Y - Wy;
      Dummy := WinSetCapture(HWND_DESKTOP, Client);
    End;
    Exit;
  End;
  { coin ou bords droit et bas : taille }
  If ((X >= X2) And (Y >= Y2)) Or (X >= Wx + Wd - BRD) Or (Y >= Wy + Ht - BRD) Then
  Begin
    If Not Wins[W].Max And ((X >= X2) Or (X >= Wx + Wd - BRD)) And ((Y >= Y2) Or (Y >= Wy + Ht - BRD)) Then
    Begin
      Drag := DG_SIZE; DragWin := W; DragDX := Wx + Wd - X; DragDY := Wy + Ht - Y;
      Dummy := WinSetCapture(HWND_DESKTOP, Client);
      Exit;
    End;
  End;
  { barre de defilement verticale }
  If (X >= X2) And (X < X2 + SBW) And (Y >= Y1) And (Y < Y2) Then
  Begin
    If Y < Y1 + SBW Then ScrollBy(W, -1, 0)
    Else If Y >= Y2 - SBW Then ScrollBy(W, 1, 0)
    Else
    Begin
      L := Y2 - Y1 - 2 * SBW;
      ThumbOf(L, ContentLines(W), Rows(W), Wins[W].TopL, TP, TS);
      If Y < Y1 + SBW + TP Then ScrollBy(W, -Rows(W), 0)
      Else If Y >= Y1 + SBW + TP + TS Then ScrollBy(W, Rows(W), 0)
      Else
      Begin
        Drag := DG_VTHUMB; DragWin := W; DragDY := Y - (Y1 + SBW + TP);
        Dummy := WinSetCapture(HWND_DESKTOP, Client);
      End;
    End;
    Redraw;
    Exit;
  End;
  { barre horizontale }
  If (Y >= Y2) And (Y < Y2 + SBW) And (X >= X1) And (X < X2) Then
  Begin
    If X < X1 + SBW Then ScrollBy(W, 0, -1)
    Else If X >= X2 - SBW Then ScrollBy(W, 0, 1)
    Else
    Begin
      L := X2 - X1 - 2 * SBW;
      ThumbOf(L, MAXLEN + 1, Cols(W), Wins[W].LeftC, TP, TS);
      If X < X1 + SBW + TP Then ScrollBy(W, 0, -Cols(W))
      Else If X >= X1 + SBW + TP + TS Then ScrollBy(W, 0, Cols(W))
      Else
      Begin
        Drag := DG_HTHUMB; DragWin := W; DragDX := X - (X1 + SBW + TP);
        Dummy := WinSetCapture(HWND_DESKTOP, Client);
      End;
    End;
    Redraw;
    Exit;
  End;
  { texte }
  If (X >= X1) And (X < X2) And (Y >= Y1) And (Y < Y2) Then
  Begin
    TextPos(W, X, Y, C, Ln0);
    If Wins[W].Kind = WK_MSG Then
    Begin
      If Ln0 < MsgCount Then MsgSel := Ln0;
      If Dbl Then MsgGo(MsgSel) Else Redraw;
      Exit;
    End;
    If Dbl Then
    Begin
      Wins[W].CX := C; Wins[W].CY := Ln0;
      SelectWord(W);
      Redraw;
      Exit;
    End;
    CurTo(W, C, Ln0, (Kc And KC_SHIFT) <> 0);
    If Not Wins[W].SelOn Then
    Begin
      Wins[W].SelOn := True;
      Wins[W].SAX := C; Wins[W].SAY := Ln0;
    End;
    Drag := DG_SEL; DragWin := W;
    Dummy := WinSetCapture(HWND_DESKTOP, Client);
    Redraw;
  End;
End;

Procedure MouseMove(X, Y : LongInt);
Var W, NX, NY, C, L, X1, Y1, X2, Y2, P : LongInt;
Begin
  W := DragWin;
  If (Drag = DG_NONE) Or (W < 0) Or Not Wins[W].Used Then
  Begin
    { forme du pointeur }
    W := HitWin(X, Y);
    P := SPTR_ARROW;
    If W >= 0 Then
    Begin
      TextArea(W, X1, Y1, X2, Y2);
      If (X >= X1) And (X < X2) And (Y >= Y1) And (Y < Y2) And (Wins[W].Kind = WK_EDIT) Then P := SPTR_TEXT
      Else If (X >= X2) And (Y >= Y2) And Not Wins[W].Max Then P := SPTR_SIZENWSE;
    End;
    Dummy := WinSetPointer(HWND_DESKTOP, WinQuerySysPointer(HWND_DESKTOP, P, 0));
    Exit;
  End;
  Case Drag Of
    DG_MOVE :
      Begin
        NX := X - DragDX; NY := Y - DragDY;
        If NY < 0 Then NY := 0;
        If NY > WorkH - TTLH Then NY := WorkH - TTLH;
        If NX > CW - 40 Then NX := CW - 40;
        If NX < 40 - Wins[W].W Then NX := 40 - Wins[W].W;
        If (NX <> Wins[W].X) Or (NY <> Wins[W].Y) Then
        Begin
          Wins[W].X := NX; Wins[W].Y := NY;
          Redraw;
        End;
      End;
    DG_SIZE :
      Begin
        NX := MaxI(160, X + DragDX - Wins[W].X);
        NY := MaxI(TTLH + 2 * BRD + 3 * SBW + CHH, Y + DragDY - Wins[W].Y);
        If (NX <> Wins[W].W) Or (NY <> Wins[W].H) Then
        Begin
          Wins[W].W := NX; Wins[W].H := NY;
          Redraw;
        End;
      End;
    DG_VTHUMB : ThumbDrag(W, Y, True);
    DG_HTHUMB : ThumbDrag(W, X, False);
    DG_SEL :
      Begin
        TextArea(W, X1, Y1, X2, Y2);
        If Y >= Y2 Then ScrollBy(W, 1, 0);
        If (Y < Y1) And (Wins[W].TopL > 0) Then ScrollBy(W, -1, 0);
        TextPos(W, X, MinI(Y, Y2 - 1), C, L);
        If (C <> Wins[W].CX) Or (L <> Wins[W].CY) Then
        Begin
          Wins[W].CX := C; Wins[W].CY := L;
          ShowCursor(W);
          RedrawText(W);
        End;
      End;
  End;
End;

Procedure ButtonUp;
Begin
  If Drag <> DG_NONE Then Dummy := WinSetCapture(HWND_DESKTOP, 0);
  If (Drag = DG_SEL) And (DragWin >= 0) Then
    If Not HasSel(DragWin) Then Wins[DragWin].SelOn := False;
  Drag := DG_NONE;
  DragWin := -1;
End;

{ bouton 2 : menu contextuel (le curseur va au point s'il est hors de la selection) }
Procedure Button2(X, Y, PmX, PmY : LongInt);
Var W, C, L, X1, Y1, X2, Y2 : LongInt;
Begin
  W := HitWin(X, Y);
  If W < 0 Then Exit;
  If W <> TopWin Then Activate(W);
  If Wins[W].Kind <> WK_EDIT Then Exit;
  TextArea(W, X1, Y1, X2, Y2);
  If (X >= X1) And (X < X2) And (Y >= Y1) And (Y < Y2) Then
  Begin
    TextPos(W, X, Y, C, L);
    If Not InSel(W, L, C) Then CurTo(W, C, L, False);
    Redraw;
  End;
  ShowContext(PmX, PmY);
End;

{ ==================================================================== }
{ Clavier                                                               }
{ ==================================================================== }

Function KeyEdit(W, Fl, Vk, KCh : LongInt) : Boolean;
Var Sh, Ct : Boolean; L : LongInt; S : String;
Begin
  KeyEdit := True;
  Sh := (Fl And KC_SHIFT) <> 0;
  Ct := (Fl And KC_CTRL) <> 0;
  If (Fl And KC_VIRTUALKEY) <> 0 Then
    Case Vk Of
      VK_LEFT :
        Begin
          If Ct Then WordLeft(W, Sh)
          Else If Wins[W].CX > 0 Then CurTo(W, Wins[W].CX - 1, Wins[W].CY, Sh)
          Else If Wins[W].CY > 0 Then CurTo(W, LineLen(W, Wins[W].CY - 1), Wins[W].CY - 1, Sh)
          Else CurTo(W, 0, 0, Sh);
          RedrawText(W);
          Exit;
        End;
      VK_RIGHT :
        Begin
          If Ct Then WordRight(W, Sh) Else CurTo(W, Wins[W].CX + 1, Wins[W].CY, Sh);
          RedrawText(W);
          Exit;
        End;
      VK_UP :
        Begin
          If Ct Then
          Begin
            ScrollBy(W, -1, 0);
            If Wins[W].CY >= Wins[W].TopL + Rows(W) Then Wins[W].CY := Wins[W].TopL + Rows(W) - 1;
          End
          Else CurTo(W, Wins[W].CX, Wins[W].CY - 1, Sh);
          RedrawText(W);
          Exit;
        End;
      VK_DOWN :
        Begin
          If Ct Then
          Begin
            ScrollBy(W, 1, 0);
            If Wins[W].CY < Wins[W].TopL Then Wins[W].CY := Wins[W].TopL;
          End
          Else CurTo(W, Wins[W].CX, Wins[W].CY + 1, Sh);
          RedrawText(W);
          Exit;
        End;
      VK_HOME :
        Begin
          If Ct Then CurTo(W, 0, 0, Sh)
          Else
          Begin
            { premier caractere non blanc, puis colonne 1 }
            L := 0;
            S := GetLine(W, Wins[W].CY);
            While (L < Length(S)) And (S[L + 1] = ' ') Do Inc(L);
            If Wins[W].CX = L Then L := 0;
            CurTo(W, L, Wins[W].CY, Sh);
          End;
          RedrawText(W);
          Exit;
        End;
      VK_END :
        Begin
          If Ct Then CurTo(W, LineLen(W, Wins[W].NLines - 1), Wins[W].NLines - 1, Sh)
          Else CurTo(W, LineLen(W, Wins[W].CY), Wins[W].CY, Sh);
          RedrawText(W);
          Exit;
        End;
      VK_PAGEUP :
        Begin
          If Ct Then CurTo(W, 0, 0, Sh)
          Else
          Begin
            ScrollBy(W, -Rows(W) + 1, 0);
            CurTo(W, Wins[W].CX, Wins[W].CY - Rows(W) + 1, Sh);
          End;
          RedrawText(W);
          Exit;
        End;
      VK_PAGEDOWN :
        Begin
          If Ct Then CurTo(W, LineLen(W, Wins[W].NLines - 1), Wins[W].NLines - 1, Sh)
          Else
          Begin
            ScrollBy(W, Rows(W) - 1, 0);
            CurTo(W, Wins[W].CX, Wins[W].CY + Rows(W) - 1, Sh);
          End;
          RedrawText(W);
          Exit;
        End;
      VK_INSERT :
        Begin
          If Sh Then Paste(W)
          Else If Ct Then CopySel(W)
          Else InsMode := Not InsMode;
          Redraw;
          Exit;
        End;
      VK_DELETE :
        Begin
          If Sh Then CutSel(W)
          Else If Ct Then Begin If DeleteSel(W) Then ; End
          Else DeleteChar(W);
          RedrawText(W);
          Exit;
        End;
      VK_BACKSPACE :
        Begin
          BackSpace(W);
          RedrawText(W);
          Exit;
        End;
      VK_ENTER, VK_NEWLINE :
        Begin
          If Ct Then OpenAtCursor
          Else
          Begin
            NewLine(W);
            RedrawText(W);
          End;
          Exit;
        End;
      VK_TAB :
        Begin
          TabKey(W);
          RedrawText(W);
          Exit;
        End;
    End;
  { caracteres }
  If ((Fl And KC_CHAR) <> 0) And (KCh >= 32) And (KCh < 256) And ((Fl And (KC_CTRL Or KC_ALT)) = 0) Then
  Begin
    TypeChar(W, Chr(KCh));
    RedrawText(W);
    Exit;
  End;
  KeyEdit := False;
End;

Function KeyMsgWin(Fl, Vk : LongInt) : Boolean;
Begin
  KeyMsgWin := True;
  If (Fl And KC_VIRTUALKEY) <> 0 Then
    Case Vk Of
      VK_UP : If MsgSel > 0 Then Dec(MsgSel);
      VK_DOWN : If MsgSel < MsgCount - 1 Then Inc(MsgSel);
      VK_ENTER, VK_NEWLINE : MsgGo(MsgSel);
    Else
      Begin
        KeyMsgWin := False;
        Exit;
      End;
    End
  Else
  Begin
    KeyMsgWin := False;
    Exit;
  End;
  If (MsgWin >= 0) And (MsgSel >= 0) Then
  Begin
    If MsgSel < Wins[MsgWin].TopL Then Wins[MsgWin].TopL := MsgSel;
    If MsgSel >= Wins[MsgWin].TopL + Rows(MsgWin) Then Wins[MsgWin].TopL := MsgSel - Rows(MsgWin) + 1;
  End;
  Redraw;
End;

{ touches de l'EDI ; Faux : a traiter par l'editeur ou PM }
Function KeyGlobal(Fl, Vk, KCh : LongInt) : Boolean;
Var C : LongInt; Ct, Al, Sh : Boolean;
Begin
  KeyGlobal := True;
  Ct := (Fl And KC_CTRL) <> 0;
  Al := (Fl And KC_ALT) <> 0;
  Sh := (Fl And KC_SHIFT) <> 0;
  If (Fl And KC_VIRTUALKEY) <> 0 Then
  Begin
    If Vk = VK_F1 Then Begin Command(CM_KEYS); Exit; End;
    If (Vk = VK_F1 + 1) And Not Al Then Begin Command(CM_SAVE); Exit; End;
    If (Vk = VK_F1 + 2) And Al Then Begin Command(CM_CLOSE); Exit; End;
    If Vk = VK_F1 + 2 Then Begin Command(CM_OPEN); Exit; End;
    If Vk = VK_F1 + 5 Then Begin Command(CM_NEXT); Exit; End;
    If (Vk = VK_F1 + 8) And Ct Then Begin Command(CM_RUN); Exit; End;
    If (Vk = VK_F1 + 8) And Sh Then Begin Command(CM_SYNTAX); Exit; End;
    If Vk = VK_F1 + 8 Then Begin Command(CM_COMPILE); Exit; End;
    If (Vk = VK_F1 + 9) And Sh Then Begin ContextAtCursor; Exit; End;
  End;
  If ((Fl And KC_CHAR) <> 0) Or ((Fl And KC_VIRTUALKEY) = 0) Then
  Begin
    C := KCh;
    If (C >= 1) And (C <= 26) Then C := C + 64;
    C := C And $DF;
    If Al And Not Ct Then
    Begin
      If C = Ord('X') Then Begin Command(CM_EXIT); Exit; End;
      If KCh = Ord('0') Then Begin Command(CM_WIN0); Exit; End;
    End;
    If Ct And Not Al Then
    Begin
      Case Chr(C) Of
        'N' : Begin Command(CM_NEW); Exit; End;
        'O' : Begin Command(CM_OPEN); Exit; End;
        'S' : Begin Command(CM_SAVE); Exit; End;
        'F' : Begin Command(CM_FIND); Exit; End;
        'L' : Begin Command(CM_FINDNEXT); Exit; End;
        'G' : Begin Command(CM_GOTO); Exit; End;
        'A' : Begin Command(CM_SELALL); Exit; End;
        'C' : Begin Command(CM_COPY); Exit; End;
        'X' : Begin Command(CM_CUT); Exit; End;
        'V' : Begin Command(CM_PASTE); Exit; End;
        'Y' :
          If ActEdit >= 0 Then
          Begin
            DeleteLine(ActEdit);
            Redraw;
            Exit;
          End;
      End;
    End;
  End;
  KeyGlobal := False;
End;

{ ==================================================================== }
{ Fenetre principale                                                    }
{ ==================================================================== }

Function MainProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Rc : Array[0..3] Of LongInt; Fl, Vk, KCh, W, X, Y : LongInt;
Begin
  MainProc := 0;
  Case Msg Of
    WM_SIZE :
      Begin
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        CW := Rc[2]; CH := Rc[3];
      End;
    WM_PAINT : PaintAll(H);
    WM_INITMENU :
      Begin
        { coches a jour avant d'ouvrir un menu (Encodage : le source actif) }
        MenuStates;
        MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
      End;
    WM_TIMER :
      If (Mp1 And $FFFF) = 7 Then
      Begin
        { fin du compilateur ; Ctrl+F9 : execution ensuite }
        If CompilePoll And PendRun Then
        Begin
          PendRun := False;
          If LastOk Then RunProgram;
        End;
      End
      Else If (Mp1 And $FFFF) = 8 Then RunPoll
      Else MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
    WM_BUTTON1DOWN :
      Begin
        { clic dans l'EDI : le clavier lui revient (apres la fenetre d'un
          programme lance, la boite de compilation...) }
        Dummy := WinSetFocus(HWND_DESKTOP, H);
        ButtonDown(S16(Mp1), CH - 1 - S16(Mp1 Shr 16), Hi16(Mp2), False);
        MainProc := 1;
      End;
    WM_BUTTON1DBLCLK :
      Begin
        ButtonDown(S16(Mp1), CH - 1 - S16(Mp1 Shr 16), Hi16(Mp2), True);
        MainProc := 1;
      End;
    WM_BUTTON1UP :
      Begin
        ButtonUp;
        MainProc := 1;
      End;
    WM_BUTTON2DOWN :
      Begin
        Button2(S16(Mp1), CH - 1 - S16(Mp1 Shr 16), S16(Mp1), S16(Mp1 Shr 16));
        MainProc := 1;
      End;
    WM_MOUSEMOVE :
      Begin
        MouseMove(S16(Mp1), CH - 1 - S16(Mp1 Shr 16));
        MainProc := 1;
      End;
    WM_COMMAND : Command(Lo16(Mp1));
    WM_CHAR :
      Begin
        Fl := Lo16(Mp1); Vk := Hi16(Mp2); KCh := Lo16(Mp2);
        If (Fl And KC_KEYUP) <> 0 Then
        Begin
          MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
          Exit;
        End;
        If KeyGlobal(Fl, Vk, KCh) Then
        Begin
          MainProc := 1;
          Exit;
        End;
        W := TopWin;
        If (W >= 0) And (Wins[W].Kind = WK_MSG) Then
        Begin
          If KeyMsgWin(Fl, Vk) Then
          Begin
            MainProc := 1;
            Exit;
          End;
        End
        Else If W >= 0 Then
          If KeyEdit(W, Fl, Vk, KCh) Then
          Begin
            If StatusMsg <> '' Then
            Begin
              StatusMsg := '';
              InvRect(0, WorkH, CW, CH);
            End;
            MainProc := 1;
            Exit;
          End;
        MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
      End;
    WM_CLOSE : Quit;
  Else
    MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
  X := 0; Y := 0;
End;

{ ==================================================================== }
{ /TEST : essais internes sans fenetre (resultats sur COM1)             }
{ ==================================================================== }

{ journal du mode /TEST : sortie standard et port serie COM1 }
Procedure Log(S : String);
Var I, C : LongInt;
Begin
  WriteLn(S);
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

Var TNb, TBad : LongInt;

Procedure TCheck(Name : String; Ok : Boolean; Detail : String);
Begin
  Inc(TNb);
  If Ok Then Log('OK    ' + Name)
  Else
  Begin
    Inc(TBad);
    Log('ECHEC ' + Name + ' : ' + Detail);
  End;
End;

Procedure TErase(N : String);
Var F : File;
Begin
  Assign(F, N);
  {$I-} Erase(F); {$I+}
  If IOResult <> 0 Then ;
End;

{ --- essais des sources UTF-8 (methode de C++ Developer, demande 381) --- }
{ ecrire le fichier N, octets tels quels }
Procedure TWriteRaw(N, S : String);
Var F : File; Put : LongInt;
Begin
  Assign(F, N);
  {$I-} Rewrite(F, 1); {$I+}
  If IOResult <> 0 Then Exit;
  Put := 0;
  If Length(S) > 0 Then BlockWrite(F, S[1], Length(S), Put);
  Close(F);
  If IOResult <> 0 Then ;
End;

{ contenu d'un petit fichier (255 octets au plus ; '?NUL?' : illisible) }
Function TReadRaw(N : String) : String;
Var F : File; S : String; Got : LongInt;
Begin
  TReadRaw := '?NUL?';
  Assign(F, N);
  {$I-} Reset(F, 1); {$I+}
  If IOResult <> 0 Then Exit;
  S := '';
  Got := 0;
  If FileSize(F) <= 255 Then
  Begin
    BlockRead(F, S[1], FileSize(F), Got);
    S[0] := Chr(Got);
    TReadRaw := S;
  End;
  Close(F);
  If IOResult <> 0 Then ;
End;

{ les fichiers A et B sont-ils identiques, octet par octet ? }
Function TSameFile(A, B : String) : Boolean;
Var FA, FB : File; BA, BB : Array[0..4095] Of Byte; GA, GB, K : LongInt; Ok : Boolean;
Begin
  TSameFile := False;
  If (FileSizeOf(A) < 0) Or (FileSizeOf(A) <> FileSizeOf(B)) Then Exit;
  Assign(FA, A); Assign(FB, B);
  {$I-} Reset(FA, 1); {$I+}
  If IOResult <> 0 Then Exit;
  {$I-} Reset(FB, 1); {$I+}
  If IOResult <> 0 Then
  Begin
    Close(FA);
    Exit;
  End;
  Ok := True;
  Repeat
    GA := 0; GB := 0;
    BlockRead(FA, BA, SizeOf(BA), GA);
    BlockRead(FB, BB, SizeOf(BB), GB);
    If GA <> GB Then Ok := False
    Else
      For K := 0 To GA - 1 Do
        If BA[K] <> BB[K] Then Ok := False;
  Until Not Ok Or (GA <= 0);
  Close(FA); Close(FB);
  If IOResult <> 0 Then ;
  TSameFile := Ok;
End;

{ ouvrir N dans un document (sans fichiers recents ni fenetre active) }
Function TLoad(N : String) : LongInt;
Var W : LongInt;
Begin
  W := NewFilledDoc(512);
  TLoad := W;
  If W < 0 Then Exit;
  If Not LoadFile(W, N) Then
  Begin
    CloseWinNow(W);
    TLoad := -1;
    Exit;
  End;
  Wins[W].FileName := N;
End;


{ essais des sources UTF-8 dans l'editeur (repris de C++ Developer,
  demande 381) }
Function TSp(N : LongInt) : String;
Var S : String;
Begin
  S := '';
  While Length(S) < N Do S := S + ' ';
  TSp := S;
End;

Procedure RunU8Tests;
Var W, K, Ok : LongInt; S, T, D : String; Fd : Boolean; F : File;
Begin
  S := 'd'#$C3#$A9'p';
  TCheck('UTF-8 : detection', U8Valid(LongInt(@S[1]), Length(S), Fd) And Fd, '');
  S := 'd'#130'p'#138;
  TCheck('UTF-8 : page 850 refusee', Not U8Valid(LongInt(@S[1]), Length(S), Fd), '');
  S := 'int x;';
  TCheck('UTF-8 : ASCII seul (pas de suite)', U8Valid(LongInt(@S[1]), Length(S), Fd) And Not Fd, '');
  S := #$C0#$80'.'#$ED#$A0#$80'.'#$F4#$90#$80#$80;
  TCheck('UTF-8 : forme trop longue, substitut, au-dela de 10FFFFh',
         (U8Seq(LongInt(@S[1]), 2, K) = 0) And (U8Seq(LongInt(@S[4]), 3, K) = 0) And
         (U8Seq(LongInt(@S[8]), 4, K) = 0) And (U8Seq(LongInt(@S[1]) + 2, 1, K) = 0), '');
  Ok := 0;
  For K := 128 To 255 Do
    If Utf8To850(Cp850ToU8(Chr(K))) <> Chr(K) Then Inc(Ok);
  TCheck('page 850 -> UTF-8 -> page 850 (128 caracteres)', Ok = 0, IStr(Ok));
  S := '// '#$E2#$95#$94#$E2#$95#$90#$E2#$95#$97' 5 '#$E2#$82#$AC' '#$E2#$86#$92#9'x';
  K := RawUnits(LongInt(@S[1]), Length(S), True, T, Ok);
  TCheck('UTF-8 -> page 850 : cadre, euro, fleche, tabulation', (T = '// '#201#205#187' 5 E ?' + TSp(8 - 12 Mod 8) + 'x') And (Ok = 2) And
         (K = 14), T + ' ' + IStr(Ok) + ' ' + IStr(K));
  D := WorkDir + 'U8TEST.P4';
  S := '// d'#$C3#$A9'pendance '#$C3#$A8' '#$C3#$A0' '#$C3#$A7' '#$C3#$B4#10 +
       '// '#$E2#$95#$94#$E2#$95#$90#$E2#$95#$97' cadre'#10 +
       'int prix = 5; // 5 '#$E2#$82#$AC' '#$E2#$86#$92' total'#10 +
       #9'int x;  '#10 + '}'#10;
  TWriteRaw(D, S);
  W := TLoad(D);
  If W >= 0 Then
  Begin
    TCheck('ouverture : UTF-8 detecte', (Wins[W].Enc = EN_UTF8) And (Wins[W].NLines = 5) And (Wins[W].LosTot = 2) And
           (Wins[W].Eol = OE_LF) And Not Wins[W].NoFinalEol, EncName(Wins[W].Enc) + ' ' + IStr(Wins[W].NLines));
    TCheck('ouverture : accents en page 850', GetLine(W, 0) = '// d'#130'pendance '#138' '#133' '#135' '#147, GetLine(W, 0));
    TCheck('ouverture : cadre et caracteres hors 850', (GetLine(W, 1) = '// '#201#205#187' cadre') And
           (GetLine(W, 2) = 'int prix = 5; // 5 E ? total') And (GetLine(W, 3) = TSp(8) + 'int x;  '), GetLine(W, 2));
    T := WorkDir + 'U8TEST2.P4';
    TCheck('enregistrer sans modification : fichier identique', SaveFile(W, T) And (TReadRaw(T) = S) And
           (SaveLost = 0), IStr(SaveLost));
    { une autre ligne modifiee : euro et fleche survivent }
    SetLine(W, 4, '} // fin');
    S := Copy(S, 1, Length(S) - 2) + '} // fin'#10;
    TCheck('autre ligne modifiee : euro et fleche gardes', SaveFile(W, T) And (TReadRaw(T) = S) And (SaveLost = 0), '');
    { la ligne de l'euro modifiee ailleurs (debut) : gardes aussi }
    SetLine(W, 2, 'long prix = 5; // 5 E ? total');
    K := Pos('int prix', S);
    S := Copy(S, 1, K - 1) + 'long' + Copy(S, K + 3, 255);
    TCheck('meme ligne modifiee ailleurs : euro et fleche gardes', SaveFile(W, T) And (TReadRaw(T) = S) And
           (SaveLost = 0), TReadRaw(T));
    { ligne a tabulation modifiee : la tabulation et les espaces de fin restent }
    SetLine(W, 3, TSp(8) + 'int y;  ');
    K := Pos(#9'int x;', S);
    S := Copy(S, 1, K + 4) + 'y' + Copy(S, K + 6, 255);
    TCheck('tabulation gardee dans une ligne modifiee', SaveFile(W, T) And (TReadRaw(T) = S), TReadRaw(T));
    { ligne effacee puis remise (Annuler) : reprise du fichier d'origine }
    D := GetLine(W, 2);
    DocDel(W, 2);
    If DocIns(W, 2, D) Then ;
    TCheck('ligne effacee puis remise : euro et fleche gardes', SaveFile(W, T) And (TReadRaw(T) = S) And
           (SaveLost = 0), IStr(SaveLost));
    { ligne effacee : perte annoncee (2 caracteres) }
    DocDel(W, 2);
    TCheck('ligne effacee : perte annoncee', SaveFile(W, T) And (SaveLost = 2) And (Pos('prix', TReadRaw(T)) = 0),
           IStr(SaveLost));
    CloseWinNow(W);
  End;
  { forcer la page 850 : octets montres et reecrits tels quels }
  D := WorkDir + 'U8TEST.P4';
  S := TReadRaw(D);
  W := NewFilledDoc(512);
  If W >= 0 Then
  Begin
    ForceEnc := EN_850;
    Fd := LoadFile(W, D);
    ForceEnc := -1;
    T := WorkDir + 'U8TEST2.P4';
    TCheck('Rouvrir en page 850 : octets tels quels', Fd And (Wins[W].Enc = EN_850) And
           (GetLine(W, 0) = '// d'#$C3#$A9'pendance '#$C3#$A8' '#$C3#$A0' '#$C3#$A7' '#$C3#$B4) And SaveFile(W, T) And
           (TReadRaw(T) = S), GetLine(W, 0));
    CloseWinNow(W);
  End;
  { UTF-8 -> page 850 : pertes annoncees }
  W := TLoad(D);
  If W >= 0 Then
  Begin
    Wins[W].Enc := EN_850;
    TCheck('UTF-8 -> page 850 : accents convertis, pertes annoncees', SaveFile(W, T) And (SaveLost = 2) And
           (Copy(TReadRaw(T), 1, 17) = '// d'#130'pendance '#138' '#133), Copy(TReadRaw(T), 1, 17));
    CloseWinNow(W);
  End;
  { fichier en page 850 (CR LF, ^Z, sans fin de ligne finale) }
  S := 'd'#130'p'#13#10'x'#26'y';
  TWriteRaw(D, S);
  W := TLoad(D);
  If W >= 0 Then
  Begin
    TCheck('page 850 : pas pris pour de l''UTF-8', (Wins[W].Enc = EN_850) And (GetLine(W, 0) = 'd'#130'p') And
           (GetLine(W, 1) = 'xy') And Wins[W].NoFinalEol And (Wins[W].Eol = OE_CRLF), GetLine(W, 0));
    TCheck('page 850 : enregistre a l''identique', SaveFile(W, T) And (TReadRaw(T) = S), TReadRaw(T));
    { page 850 -> UTF-8 (le ^Z, qui ne s'affiche pas, est annonce perdu) }
    Wins[W].Enc := EN_UTF8;
    TCheck('page 850 -> UTF-8', SaveFile(W, T) And (TReadRaw(T) = 'd'#$C3#$A9'p'#13#10'xy') And (SaveLost = 1), TReadRaw(T));
    CloseWinNow(W);
  End;
  { marque d'ordre des octets (BOM) gardee }
  S := #$EF#$BB#$BF'a'#$C3#$A9#13#10;
  TWriteRaw(D, S);
  W := TLoad(D);
  If W >= 0 Then
  Begin
    TCheck('UTF-8 avec BOM', (Wins[W].Enc = EN_BOM) And (GetLine(W, 0) = 'a'#130) And SaveFile(W, T) And
           (TReadRaw(T) = S), GetLine(W, 0));
    CloseWinNow(W);
  End;
  { document vide : fichier vide }
  TWriteRaw(D, '');
  W := TLoad(D);
  If W >= 0 Then
  Begin
    TCheck('fichier vide', (Wins[W].NLines = 1) And SaveFile(W, T) And (FileSizeOf(T) = 0), IStr(FileSizeOf(T)));
    CloseWinNow(W);
  End;
  { fichier en CR seuls : fins de ligne gardees, ligne ajoutee en CR }
  S := 'a'#13'b'#$C3#$A9#13;
  TWriteRaw(D, S);
  W := TLoad(D);
  If W >= 0 Then
  Begin
    TCheck('fins de ligne CR : lues et gardees', (Wins[W].Enc = EN_UTF8) And (Wins[W].Eol = OE_CR) And
           (Wins[W].NLines = 2) And (GetLine(W, 1) = 'b'#130) And SaveFile(W, T) And (TReadRaw(T) = S), TReadRaw(T));
    If DocIns(W, 2, 'c'#133) Then ;
    TCheck('fins de ligne CR : ligne ajoutee en UTF-8 et CR', SaveFile(W, T) And
           (TReadRaw(T) = S + 'c'#$C3#$A0#13), TReadRaw(T));
    CloseWinNow(W);
  End;
  { fins de ligne melangees (LF et CR LF) : chaque ligne garde la sienne }
  S := 'x'#$C3#$A7#13#10'y'#10'z'#10'w';
  TWriteRaw(D, S);
  W := TLoad(D);
  If W >= 0 Then
  Begin
    TCheck('fins de ligne LF et CR LF melangees', (Wins[W].Eol = OE_LF) And Wins[W].NoFinalEol And SaveFile(W, T) And
           (TReadRaw(T) = S), TReadRaw(T));
    SetLine(W, 3, 'w'#130);
    TCheck('derniere ligne modifiee : toujours sans fin de ligne', SaveFile(W, T) And
           (TReadRaw(T) = 'x'#$C3#$A7#13#10'y'#10'z'#10'w'#$C3#$A9), TReadRaw(T));
    CloseWinNow(W);
  End;
  { gros fichier UTF-8 (2000 lignes, le bloc du document grandit) :
    ouvert puis enregistre a l'identique, puis une ligne inseree }
  Assign(F, D);
  {$I-} Rewrite(F, 1); {$I+}
  If IOResult = 0 Then
  Begin
    For K := 1 To 2000 Do
    Begin
      S := '  (* ligne ' + IStr(K) + ' : d'#$C3#$A9'pendance, 5 '#$E2#$82#$AC' *)';
      If K Mod 7 = 0 Then S := S + '  ';
      If K Mod 3 = 0 Then S := #9 + S;
      S := S + #13#10;
      BlockWrite(F, S[1], Length(S), Ok);
    End;
    Close(F);
  End;
  If IOResult <> 0 Then ;
  W := TLoad(D);
  If W >= 0 Then
  Begin
    TCheck('2000 lignes : UTF-8, 2000 caracteres hors 850', (Wins[W].Enc = EN_UTF8) And (Wins[W].NLines = 2000) And
           (Wins[W].LosTot = 2000) And (Pos('d'#130'pendance, 5 E', GetLine(W, 1999)) > 0),
           IStr(Wins[W].NLines) + ' ' + IStr(Wins[W].LosTot));
    TCheck('2000 lignes : enregistrees a l''identique', SaveFile(W, T) And TSameFile(D, T) And (SaveLost = 0),
           IStr(SaveLost));
    If DocIns(W, 0, '(* '#130't'#130' *)') Then ;
    TCheck('2000 lignes : une ligne inseree (13 octets en UTF-8)', SaveFile(W, T) And
           (FileSizeOf(T) = FileSizeOf(D) + 13) And (SaveLost = 0), IStr(FileSizeOf(T) - FileSizeOf(D)));
    CloseWinNow(W);
    W := TLoad(T);
    If W >= 0 Then
    Begin
      TCheck('2000 lignes : relu (2001 lignes, accents)', (Wins[W].NLines = 2001) And
             (GetLine(W, 0) = '(* '#130't'#130' *)') And (Pos('ligne 2000 ', GetLine(W, 2000)) > 0) And
             (Wins[W].Enc = EN_UTF8), IStr(Wins[W].NLines));
      CloseWinNow(W);
    End;
  End;
  TErase(D); TErase(T);
  { gros fichier reel (C:\U8\WIKI.MD du CD d'essai, s'il est la) : lu en
    entier, puis enregistre a l'identique }
  D := 'C:\U8\WIKI.MD';
  If FileExists(D) Then
  Begin
    W := TLoad(D);
    If W >= 0 Then
    Begin
      K := Wins[W].RawLen;
      TCheck('WIKI.MD (' + IStr(K) + ' octets, ' + IStr(Wins[W].NLines) + ' lignes) : lu en entier',
             (K = FileSizeOf(D)) And (Wins[W].Enc = EN_UTF8), IStr(FileSizeOf(D)));
      TCheck('WIKI.MD : enregistre a l''identique (' + IStr(Wins[W].LosTot) + ' caracteres hors 850)',
             SaveFile(W, T) And TSameFile(D, T) And (SaveLost = 0), IStr(FileSizeOf(T)) + ' ' + IStr(SaveLost));
      CloseWinNow(W);
    End;
    TErase(T);
  End
  Else Log('(C:\U8\WIKI.MD absent : essai du gros fichier saute)');
End;

Procedure RunTests;
Begin
  TNb := 0; TBad := 0;
  Log('P4DEV /TEST - Pascal/4 Developer');
  { sources UTF-8 dans l'editeur (comme C++ Developer, demande 381) }
  RunU8Tests;
  Log('');
  Log('P4DEV /TEST : ' + IStr(TNb) + ' essais, ' + IStr(TBad) + ' echec(s)');
  If TBad = 0 Then Log('P4DEV /TEST : TOUT VA BIEN') Else Log('P4DEV /TEST : ECHECS');
End;

{ le repertoire D (avec \ final) accepte-t-il un nouveau fichier ? }
Function CanWrite(D : String) : Boolean;
Var F : Text; R : LongInt;
Begin
  Assign(F, D + 'P4DEV.$$$');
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

Var
  Fl, Sw, Sh, K : LongInt;
  S, T : String;

BEGIN
  FileMode := 0;
  ForceEnc := -1;
  InsMode := True;
  Target := 0;
  MsgWin := -1;
  NZ := 0;
  Drag := DG_NONE; DragWin := -1;
  PendCmd := 0;
  { repertoires : celui du programme (PASCAL4.EXE et OS2PC.EXE a cote),
    repertoire de travail }
  ExeDir := DirOf(FullPath(ParamStr(0)));
  CompilerPath := ExeDir + 'PASCAL4.EXE';
  If Not FileExists(CompilerPath) Then CompilerPath := 'C:\PASCAL4.EXE';
  If Not FileExists(CompilerPath) Then CompilerPath := ExeDir + 'PASCAL4.EXE';
  OptKeep := False; OptUnk := False; OptVerb := False; OptDefs := ''; OptComp := '';
  CompMode := 0; LastMode := 0; LastGen := ''; LastAbap := ''; CompNote := ''; MsgK := 0;
  OptFr := 0; DesFr := 0; DesCl := 0; PropFr := 0; DN := 0; DSel := 0; DForm := False;
  DName := ''; DTitle := ''; DSrcW := -1; DSrcL1 := -1; DSrcL2 := -1;
  GetDir(0, WorkDir);
  If (WorkDir <> '') And (WorkDir[Length(WorkDir)] <> '\') Then WorkDir := WorkDir + '\';
  WorkDir := UpStr(WorkDir);
  { CD-ROM (lecture seule) : le disque virtuel D: pour les nouveaux fichiers }
  If Not CanWrite(WorkDir) Then
    If CanWrite('D:\') Then WorkDir := 'D:\';
  DlgDir := WorkDir;
  { P4DEV /TEST : essais sans fenetre (sortie standard et COM1) }
  TestMode := (ParamCount >= 1) And (UpStr(ParamStr(1)) = '/TEST');
  If TestMode Then
  Begin
    Frame := 0; Client := 0; MenuHw := 0;
    RunTests;
    If TBad = 0 Then Halt(0) Else Halt(1);
  End;
  Hab := WinInitialize(0);
  Hmq := WinCreateMsgQueue(Hab, 64);
  Dummy := WinRegisterClass(Hab, Z('P4DEV'), LongInt(@MainProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('P4OPTS'), LongInt(@OptProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('P4DESIGN'), LongInt(@DesProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('P4PROPS'), LongInt(@PropProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('P4INPUT'), LongInt(@InputProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('P4OPEN'), LongInt(@OpenProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('P4LIST'), LongInt(@WinListProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('P4INFO'), LongInt(@InfoProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('P4COMP'), LongInt(@CompProc), 0, 0);
  { memoire partagee de la progression d'OS2PC (-PRG) }
  PrgMem := 0;
  If DosAllocSharedMem(LongInt(@PrgMem), Z('\SHAREMEM\OS2PC.PRG'), 4096, $13) <> 0 Then
    If DosGetNamedSharedMem(LongInt(@PrgMem), Z('\SHAREMEM\OS2PC.PRG'), 3) <> 0 Then PrgMem := 0;
  CompFr := 0; CompCl := 0;
  Dummy := WinRegisterClass(Hab, Z('P4ABOUT'), LongInt(@AboutProc), 0, 0);
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_SIZEBORDER Or FCF_MINBUTTON Or FCF_MAXBUTTON Or FCF_TASKLIST;
  Client := 0;
  Frame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('P4DEV'), Z2('Pascal/4 Developer'), 0, 0, 0,
                              LongInt(@Client));
  BuildMenu;
  Sw := WinQuerySysValue(HWND_DESKTOP, 20); Sh := WinQuerySysValue(HWND_DESKTOP, 21);
  Dummy := WinSetWindowPos(Frame, HWND_TOP, 0, 0, Sw, Sh, SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE);
  Dummy := WinQueryWindowRect(Client, LongInt(@Qmsg));
  CW := Qmsg[2]; CH := Qmsg[3];
  { fichiers de la ligne de commande, sinon un document vide }
  For K := 1 To ParamCount Do
  Begin
    S := ParamStr(K);
    T := UpStr(S);
    If (Copy(T, Length(T) - 4, 5) = '.ABAP') Or (Copy(T, Length(T) - 3, 4) = '.ABP') Then ImportAbap(S)
    Else If OpenDoc(S, False) >= 0 Then ;
  End;
  If NZ = 0 Then If NewDoc >= 0 Then ;
  If Not FileExists(CompilerPath) Then
    StatusMsg := Acc('Attention : PASCAL4.EXE introuvable (compilation impossible)');
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
  While WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) <> 0 Do Dummy := WinDispatchMsg(Hab, LongInt(@Qmsg));
  Dummy := WinDestroyWindow(Frame);
END.
