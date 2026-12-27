{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: TD - Zero Turbo Debugger, debogueur en mode texte
                d'OS2-Zero dans l'esprit du debogueur de Borland (Turbo
                Debugger 3.x/4.x) : fenetre CPU, points d'arret, pas a
                pas, espions, sur de vrais programmes OS/2.
}

(* Compilation : OS2PC -Q TD.PAS TD.EXE   (programme OS/2 PE 32 bits)

  Syntaxe :

    TD [options] [programme [arguments]]

    -sd<rep>  repertoires des sources (separes par ;), pour la fenetre
              Module et la fenetre File
    -c<fich>  fichier de configuration (par defaut TD.CFG, dans le
              repertoire courant puis dans celui de TD.EXE)
    -p        souris desactivee
    -ds       echange d'ecran toujours (-dn : jamais, -dp : intelligent)
    -h, -?    aide sur la ligne de commande (aussi /?)
    /TEST     essais automatiques sur un vrai programme compile par OS2PC
              (resultat sur le port serie COM1, puis fin du programme)

  Zero Turbo Debugger est un debogueur en mode texte (80 x 25 cellules ;
  il suit le nombre de lignes de la session, 50 au plus, mais l'ecran
  texte d'OS2-Zero a aujourd'hui 25 lignes) : il tourne dans une
  session OS/2 plein ecran ou dans une fenetre OS/2 du bureau (bouclier
  VIO de PMVIOP.DLL). Il reprend l'organisation, les fenetres, les menus
  (traduits en francais, avec les memes mnemoniques et les memes
  touches) et les boites de dialogue du debogueur de Borland, sur les
  programmes 32 bits d'OS2-Zero (PE d'OS2PC ; un LX est charge par le
  noyau, mais sans les symboles de ses importations).

  Debogage reel : comme OS2-Zero Debugger (APPS/OS2DBG.PAS), dont il
  reprend le mecanisme (le code est copie ici, sans unite partagee), le
  programme est lance par DosExecPgm avec EXEC_TRACE (3) : le noyau le
  rattache au debogueur (KrnTaskCtl 60) et l'arrete a son point d'entree.
  Le noyau donne ensuite (KrnTaskCtl 61 a 72) l'etat du programme
  (s'execute, arrete sur un evenement, termine avec son code de sortie),
  ses registres (EAX..EIP, EFLAGS, CS DS ES FS ; ecriture des dix
  premiers), sa memoire (lecture, ecriture : 4 Ko au plus par appel),
  la reprise (normale ou en pas a pas : drapeau TF), l'arret (Ctrl+Break),
  la fin, les informations de l'image (point d'entree, base, taille),
  un point d'arret materiel (DR0, execution) et l'etat du coprocesseur
  x87 (71 et 72 : 108 octets au format de FNSAVE, fenetre Numeric
  processor). Les points d'arret sont des INT 3 (CCh) poses dans l'image
  du programme quand il repart et retires quand il s'arrete ; dans le
  code partage d'une DLL, on se sert du point d'arret materiel du noyau
  (un INT 3 y arreterait aussi les autres processus).

  Symboles : table des importations (PMWIN.WinGetMsg...), exportations
  des DLL appelees, carte .MAP d'OS2PC (OS2PC -GD PROG.PAS : procedures,
  fonctions, Main, routines du runtime) et point d'entree. Le tri des
  symboles garde les noms d'une meme adresse comme alias (Main et
  MODULE.Entry ont la meme adresse : les deux noms sont trouves, ce qui
  corrige le defaut de /ARRET:Main d'OS2-Zero Debugger). OS2PC n'ecrit
  ni numeros de ligne ni table des variables : la fenetre Module montre
  le source au niveau des procedures (la ligne de l'en-tete de la
  procedure ou se trouve EIP, trouvee en lisant le source), le pas a pas
  se fait par instruction, et les variables globales n'ont pas de nom
  (on les voit par leur adresse dans Dump, Watches ou Inspect).

  Desassembleur x86 32 bits (syntaxe Intel, celui d'OS2-Zero Debugger)
  et petit assembleur (Assemble, Ctrl+A dans le volet du code : mov,
  push, pop, inc, dec, add, or, adc, sbb, and, sub, xor, cmp, test,
  xchg, lea, jmp, call, jcc, int, ret, nop, int3, db...).

  Fenetres (menu View) : CPU (code, registres, drapeaux, memoire, pile),
  Module (source), Watches (espions), Breakpoints, Stack (pile des appels
  par la chaine des EBP), Log (journal), Variables (procedures et
  importations ; parametres et locales du cadre EBP courant), Dump,
  Registers, Numeric processor (pile x87, mots de controle et d'etat),
  Execution history (instructions executees en pas a pas, retour en
  arriere des registres), File (fichier texte ou hexadecimal), Clipboard
  et l'inspecteur (Data, Inspect). Chaque volet a son menu local
  (Alt+F10, Maj+F10 ou clic droit) et ses raccourcis Ctrl+lettre.

  Menus (memes elements que l'original, traduits) :

    =          A propos, Repeindre le bureau, Restaurer la disposition
    Fichier    Ouvrir, Changer de repertoire, Informations, Session OS/2,
               Charger des symboles, Reloger la table, Quitter (Alt+X)
    Edition    Copier (Maj+F3), Coller (Maj+F4), Copier dans le journal,
               Volet dans le journal
    Vue        Points d'arret, Pile, Journal, Espions, Variables, Module
               (F3), Fichier, CPU, Memoire, Registres, Coprocesseur,
               Historique, Hierarchie, Messages de PM, Presse-papiers,
               Autre (Module, Memoire, Fichier)
    Executer   Executer (F9), Aller au curseur (F4), Tracer (F7), Pas a pas
               (F8), Executer jusqu'a (Alt+F9), Jusqu'au retour (Alt+F8),
               Animer, Retour arriere (Alt+F4), Trace d'instruction
               (Alt+F7), Arguments, Reinitialiser le programme (Ctrl+F2)
    Arrets     Basculer (F2), A l'adresse (Alt+F2), Memoire changee,
               Expression vraie, Point d'arret materiel, Tout supprimer
    Donnees    Inspecter, Evaluer/modifier (Ctrl+F4), Ajouter un espion
               (Ctrl+F7), Valeur de retour
    Options    Langage, Macros (creer Alt+=, arreter Alt+-, supprimer,
               tout supprimer), Affichage, Chemin des sources,
               Enregistrer les options, Restaurer les options
    Fenetre    Zoom (F5), Suivante (F6), Volet suivant (Tab), Taille et
               position (Ctrl+F5), Icone, Fermer (Alt+F3), Annuler la
               fermeture (Alt+F6), Ecran utilisateur (Alt+F5), liste
    Aide       Index (Maj+F1), Rubrique precedente (Alt+F1), Utiliser
               l'aide

  Les lettres des menus de l'original restent valables : Alt+R ouvre
  Executer, Alt+B les points d'arret, Alt+W Fenetre, Alt+H Aide.

  Ecran et clavier : VIOCALLS et KBDCALLS ; dans une fenetre OS/2, les
  touches sont lues dans la console de PMVIOP (WinConsoleReadKeyEvent),
  qui garde Ctrl, Maj et Alt avec les touches de fonction. La souris :
  MOUCALLS en plein ecran, la console de PMVIOP dans une fenetre. Dans
  une fenetre OS/2, PM garde Alt+F4, Alt+F5, Alt+F9 et Alt+F10 ; F10
  arrive au debogueur depuis la demande 148 (PMVIOP) et ouvre la barre de
  menus, comme Ctrl+F10 ; Maj+F10 (ou le bouton droit) ouvre le menu
  local, et les commandes restent dans les menus.

  Echange d'ecran : pendant que le programme s'execute, son ecran
  (ecran utilisateur) remplace celui du debogueur (Intelligent : seulement
  pour Executer, les appels sautes et les retours ; Toujours ; Aucun).
  Ctrl+Break (ou Ctrl+C) arrete le programme qui s'execute.

  Organisation du source :
    Partie 1  - Constantes, types, variables, appels aux DLL
    Partie 2  - Utilitaires
    Partie 3  - Ecran
    Partie 4  - Clavier, souris, evenements, macros
    Partie 5  - Textes en memoire
    Partie 6  - Menus
    Partie 7  - Boites de dialogue
    Partie 8  - Desassembleur x86
    Partie 9  - Programme debogue : memoire, symboles
    Partie 10 - Expressions
    Partie 11 - Assembleur
    Partie 12 - Points d'arret, execution
    Partie 13 - Fenetres
    Partie 14 - Dessin des fenetres
    Partie 15 - Aide integree
    Partie 16 - Commandes
    Partie 17 - Options et configuration
    Partie 18 - Essais (/TEST)
    Programme principal *)

Program TD;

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
  MaxWin = 24;
  MaxBp = 64;
  MaxWatch = 32;
  MaxLog = 400;
  MaxHist = 400;
  MaxClip = 32;
  MaxMacro = 16;
  MaxMacKeys = 128;
  SymMax = 6000;
  AliMax = 400;
  MaxFiles = 6;

  { evenements }
  evNone = 0; evKey = 1; evDown = 2; evMove = 3; evUp = 4;

  { touches (code du BIOS : caractere, ou code de balayage * 256) }
  kbEsc = 27; kbEnter = 13; kbTab = 9; kbBack = 8; kbSpace = 32;
  kbF1 = $3B00; kbF2 = $3C00; kbF3 = $3D00; kbF4 = $3E00; kbF5 = $3F00;
  kbF6 = $4000; kbF7 = $4100; kbF8 = $4200; kbF9 = $4300; kbF10 = $4400;
  kbShF1 = $5400; kbShF2 = $5500; kbShF3 = $5600; kbShF4 = $5700; kbShF6 = $5900; kbShF10 = $5D00;
  kbCtF1 = $5E00; kbCtF2 = $5F00; kbCtF3 = $6000; kbCtF4 = $6100; kbCtF5 = $6200;
  kbCtF7 = $6400; kbCtF8 = $6500; kbCtF9 = $6600; kbCtF10 = $6700;
  kbAlF1 = $6800; kbAlF2 = $6900; kbAlF3 = $6A00; kbAlF4 = $6B00; kbAlF5 = $6C00; kbAlF6 = $6D00;
  kbAlF7 = $6E00; kbAlF8 = $6F00; kbAlF9 = $7000; kbAlF10 = $7100;
  kbUp = $4800; kbDown = $5000; kbLeft = $4B00; kbRight = $4D00;
  kbHome = $4700; kbEnd = $4F00; kbPgUp = $4900; kbPgDn = $5100;
  kbIns = $5200; kbDel = $5300;
  kbCtLeft = $7300; kbCtRight = $7400; kbCtPgDn = $7600; kbCtPgUp = $8400;
  kbShTab = $0F00;
  kbAl0 = $8100; kbAl1 = $7800; kbAl9 = $8000;
  kbAlX = $2D00; kbAlEq = $8300; kbAlMinus = $8200;

  { genres de fenetres }
  wkCPU = 1; wkModule = 2; wkWatch = 3; wkBreak = 4; wkStack = 5; wkLog = 6;
  wkVars = 7; wkDump = 8; wkRegs = 9; wkFPU = 10; wkHist = 11; wkFile = 12;
  wkClip = 13; wkHelp = 14; wkInspect = 15;

  { volets de la fenetre CPU }
  pnCode = 0; pnRegs = 1; pnFlags = 2; pnDump = 3; pnStack = 4;

  { controles des boites de dialogue }
  ckLabel = 1; ckInput = 2; ckButton = 3; ckCheck = 4; ckRadio = 5; ckList = 6; ckStatic = 7;

  { commandes }
  cmNone = 0; cmOK = 1; cmCancel = 2; cmYes = 3; cmNo = 4; cmListEnter = 6; cmListSel = 7;
  cmInputChg = 8; cmBtn1 = 9; cmBtn2 = 10; cmBtn3 = 11; cmBtn4 = 12;
  cmAbout = 100; cmRepaint = 101; cmRestoreLayout = 102;
  cmOpen = 110; cmChDir = 111; cmGetInfo = 112; cmShell = 113; cmSymLoad = 114; cmReloc = 115; cmQuit = 116;
  cmCopy = 120; cmPaste = 121; cmCopyLog = 122; cmDumpLog = 123;
  cmVBreak = 130; cmVStack = 131; cmVLog = 132; cmVWatch = 133; cmVVars = 134; cmVModule = 135;
  cmVFile = 136; cmVCPU = 137; cmVDump = 138; cmVRegs = 139; cmVFPU = 140; cmVHist = 141;
  cmVHier = 142; cmVMsgs = 143; cmVClip = 144; cmAnModule = 145; cmAnDump = 146; cmAnFile = 147;
  cmRun = 150; cmGoCursor = 151; cmTrace = 152; cmStep = 153; cmExecTo = 154; cmUntilRet = 155;
  cmAnimate = 156; cmBackTrace = 157; cmInstrTrace = 158; cmArgs = 159; cmReset = 160;
  cmBpToggle = 170; cmBpAt = 171; cmBpMem = 172; cmBpExpr = 173; cmBpHw = 174; cmBpDelAll = 175;
  cmInspect = 180; cmEvaluate = 181; cmAddWatch = 182; cmFuncRet = 183;
  cmLanguage = 190; cmMacCreate = 191; cmMacStop = 192; cmMacRemove = 193; cmMacDelAll = 194;
  cmDisplay = 195; cmPath = 196; cmSaveOpt = 197; cmRestoreOpt = 198;
  cmZoom = 200; cmNext = 201; cmNextPane = 202; cmSizeMove = 203; cmIconize = 204; cmClose = 205;
  cmUndoClose = 206; cmUserScreen = 207; cmWinList = 208; cmWin1 = 210; { 210..218 }
  cmHelpIndex = 220; cmHelpPrev = 221; cmHelpHelp = 222; cmHelpContents = 223;
  { menus locaux }
  cmGoto = 230; cmOrigin = 231; cmFollow = 232; cmCaller = 233; cmPrevious = 234; cmSearch = 235;
  cmNewEip = 236; cmAssemble = 237; cmViewSource = 238; cmSearchNext = 239;
  cmRegInc = 240; cmRegDec = 241; cmRegZero = 242; cmRegChange = 243; cmReg32 = 244; cmFlagToggle = 245;
  cmDumpChange = 250; cmFmtByte = 251; cmFmtWord = 252; cmFmtLong = 253; cmFmtComp = 254;
  cmFmtFloat = 255; cmFmtReal = 256; cmFmtDouble = 257; cmFmtExt = 258;
  cmBlkClear = 259; cmBlkMove = 260; cmBlkSet = 261; cmBlkRead = 262; cmBlkWrite = 263;
  cmFollowNear = 264; cmFollowData = 265;
  cmWEdit = 270; cmWRemove = 271; cmWDelAll = 272; cmWChange = 273;
  cmBpOptions = 275; cmBpAdd = 276; cmBpRemove = 277; cmBpEnable = 278;
  cmLogOpen = 280; cmLogClose = 281; cmLogToggle = 282; cmLogComment = 283; cmLogErase = 284;
  cmHistReverse = 285; cmHistFull = 286; cmHistClear = 287;
  cmFpuZero = 290; cmFpuEmpty = 291; cmFpuChange = 292; cmFpuCtl = 293;
  cmFileGoto = 295; cmFileHex = 296; cmFileOpen = 297; cmModPick = 298;
  cmClipRemove = 300; cmClipDelAll = 301; cmLocals = 302; cmMenuBar = 303; cmLocalMenu = 304;

  { couleurs }
  clDesk = $17; clMenu = $70; clMenuHot = $74; clMenuSel = $20; clMenuSelHot = $24; clMenuDis = $78;
  clMenuSelDis = $28; clDlg = $70; clDlgFrame = $7F; clLabel = $70; clLabelHot = $7E;
  clBtn = $20; clBtnDef = $2B; clBtnFocus = $2F; clBtnHot = $2E; clBtnShadow = $70;
  clInput = $1F; clInputSel = $2F; clCluster = $30; clClusterSel = $3F; clClusterHot = $3E;
  clList = $30; clListFocus = $1F; clListSel = $3F; clDisabled = $78;
  clWin = $30; clWinFrame = $3F; clWinFrameIn = $37; clWinIcon = $3A; clWinSel = $1F; clWinSelIn = $70;
  clWinHot = $3F; clWinBp = $4F; clWinBpSel = $4E; clWinChg = $3E; clScroll = $31;
  clHelpText = $30; clHelpHead = $3F; clHelpLink = $3E; clHelpLinkSel = $1E;
  clStatus = $70; clStatusHot = $74; clStatusErr = $4F; clReady = $2F;

Type
  PStr = ^String;
  PLong = ^LongInt;
  PByte = ^Byte;

  TText = Record
    A, N, Cap : LongInt;
  End;

  TEvent = Record
    What, Key, Shift, MX, MY, Btn : LongInt;
    Dbl : Boolean;
  End;

  TWin = Record
    Used : Boolean;
    Kind, Num : LongInt;
    X1, Y1, X2, Y2 : LongInt;
    SX1, SY1, SX2, SY2 : LongInt;
    Zoomed, Icon : Boolean;
    Pane : LongInt;
    CTop, CSel : LongInt;          { code : adresse du haut, adresse choisie }
    DAddr, DSel, DFmt : LongInt;   { memoire : adresse du haut, decalage choisi, format }
    STop, SSel : LongInt;          { pile : adresse du haut, adresse choisie }
    RSel, FSel : LongInt;          { registre et drapeau choisis }
    Top, Sel, Top2, Sel2 : LongInt; { listes (deux volets) }
    Expr : String[80];             { inspecteur : expression }
    FIdx : LongInt;                { fenetres Module et File : fichier }
    Hex : Boolean;                 { fenetre File en hexadecimal }
  End;

  TCtl = Record
    Kind : LongInt;
    X, Y, W, H : LongInt;
    Text : String;
    Link, Value, First, Count, Top, Cmd : LongInt;
    Def, Disabled, Notify, SelAll : Boolean;
    MaxLen, CurPos : LongInt;
  End;

Var
  { ecran }
  ScrW, ScrH : LongInt;
  Scr, Old, UserScr : Array[0..MaxRows * MaxCols - 1] Of Word;
  UserCurX, UserCurY : LongInt;
  UserValid : Boolean;
  CurOn, CurBig : Boolean;
  CurX, CurY, OldCurX, OldCurY, OldCurShape : LongInt;
  SaveStack : Array[0..5, 0..MaxRows * MaxCols - 1] Of Word;
  SaveSP : LongInt;

  { evenements }
  KI : Array[0..15] Of Byte;
  MouH, MySes, Hcon, HconT, ConMouAtt, ConKbd : LongInt;
  MouB1, MouB2, MouLastX, MouLastY : LongInt;
  LastClickT, LastClickX, LastClickY : LongInt;
  PendEv : Array[0..31] Of TEvent;
  NPend : LongInt;
  LastShift, ShiftShown, ShiftT : LongInt;
  NoMouse : Boolean;

  { macros (Alt+= : enregistrer, Alt+- : arreter) }
  MacKey : Array[0..MaxMacro - 1] Of LongInt;
  MacN : Array[0..MaxMacro - 1] Of LongInt;
  MacSeq : Array[0..MaxMacro - 1, 0..MaxMacKeys - 1] Of LongInt;
  NMac, RecMac : LongInt;
  PlayM, PlayI : LongInt;

  { fenetres }
  Wins : Array[0..MaxWin - 1] Of TWin;
  ZOrd : Array[0..MaxWin - 1] Of LongInt;
  NZ : LongInt;
  LastClosed : TWin;
  HaveClosed : Boolean;
  Quit : Boolean;
  StatusErr, StatusInfo, MenuHint : String;
  InMenu, Waiting : Boolean;

  { options }
  OptLang : LongInt;          { 0 source, 1 Pascal, 2 assembleur }
  OptSwap : LongInt;          { 0 aucun, 1 intelligent, 2 toujours }
  OptIntFmt : LongInt;        { 0 hexadecimal, 1 decimal, 2 les deux }
  OptTab : LongInt;
  OptSrcPath : String;
  OptAnimDelay : LongInt;     { dixiemes de seconde }
  OptFullHist : Boolean;
  CfgFile : String;

  { programme debogue }
  ExeDir, StartDir, TempDir : String;
  ExePath, ExeArgs, ModName : String;
  Pid : LongInt;              { PID du programme debogue (0 : aucun) }
  DState : LongInt;           { 0 aucun, 1 s'execute, 2 arrete, 3 termine }
  Regs, OldRegs : Array[0..15] Of LongInt;
  HaveOld : Boolean;
  ImgBase, ImgSize, ImgPhys, ImgEntry, ImgLx, DataVa, CodeLo, CodeHi : LongInt;
  ExitCode, LastEv : LongInt;
  Pausing : Boolean;
  BreakHit : Boolean;          { dernier arret : Ctrl+Break }
  StopMsg : String;
  StartSym : String;          { essai : arret sur ce symbole }
  VarEbp : LongInt;           { cadre de la fenetre Variables (Ctrl+L dans la pile) }

  { points d'arret : 0 code (INT 3), 1 materiel (DR0), 2 memoire changee
    (global), 3 expression vraie (global) ; BpMax : point d'arret
    temporaire (F4, F8, Alt+F8, Alt+F9) }
  BpA : Array[0..MaxBp] Of LongInt;
  BpOrig : Array[0..MaxBp] Of Byte;
  BpKind, BpPass, BpCount, BpAct, BpLen : Array[0..MaxBp - 1] Of LongInt;
  BpOn : Array[0..MaxBp - 1] Of Boolean;
  BpCond, BpExpr : Array[0..MaxBp - 1] Of String[60];
  BpSnap : Array[0..MaxBp - 1, 0..15] Of Byte;
  BpN, TmpBp : LongInt;
  BpIn : Boolean;

  { espions, journal, historique, presse-papiers }
  WExpr : Array[0..MaxWatch - 1] Of String[60];
  NWatch : LongInt;
  LogT : Array[0..MaxLog - 1] Of String[78];
  NLog : LongInt;
  LogOn : Boolean;
  LogFileOn : Boolean;
  LogFile : Text;
  LogFileName : String;
  HistA : Array[0..MaxHist - 1] Of LongInt;
  HistR : Array[0..MaxHist - 1, 0..9] Of LongInt;
  HistT : Array[0..MaxHist - 1] Of String[40];
  NHist : LongInt;
  ClipT : Array[0..MaxClip - 1] Of String[78];
  ClipK : Array[0..MaxClip - 1] Of String[12];
  NClip : LongInt;

  { fichiers montres (0 : source du programme, fenetre Module) }
  FTxt : Array[0..MaxFiles - 1] Of TText;
  FName : Array[0..MaxFiles - 1] Of String[80];
  FProcN : Array[0..MaxFiles - 1] Of LongInt;

  { coprocesseur (FNSAVE) }
  FpuB : Array[0..107] Of Byte;
  FpuOk : Boolean;

  TestMode : Boolean;
  TestOk, TestBad : LongInt;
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
Function DosBeep(Freq, Dur : LongInt) : LongInt; External 'DOSCALLS';
Function DosQuerySysInfo(First, Last, PBuf, Cb : LongInt) : LongInt; External 'DOSCALLS';
Function KSes(Op, P1, P2 : LongInt) : LongInt; External 'DOSCALLS' Name 'KrnSesCtl';
Function KKbdCtl(Op, V : LongInt) : LongInt; External 'DOSCALLS' Name 'KrnKbdCtl';
Function KTicks : LongInt; External 'DOSCALLS' Name 'GetTickCount';
{ debogage du noyau d'OS2-Zero (KrnTaskCtl 0 : ceder le processeur ;
  60 a 72 : programme debogue) }
Function KDbg(Op, P1, P2, P3 : LongInt) : LongInt; External 'DOSCALLS' Name 'KrnTaskCtl';

{ ==================================================================== }
{ Partie 2 - Utilitaires                                               }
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

{ N chiffres hexadecimaux (zeros devant) }
Function HexDig(V, N : LongInt) : String;
Const H : String[16] = '0123456789ABCDEF';
Var S : String; I : LongInt;
Begin
  S := '';
  For I := 1 To N Do
  Begin
    S := H[(V And 15) + 1] + S;
    V := V Shr 4;
  End;
  HexDig := S;
End;

Function Hex8(V : LongInt) : String;
Begin
  Hex8 := HexDig(V, 8);
End;

Function UpStr(S : String) : String;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do S[K] := UpCase(S[K]);
  UpStr := S;
End;

Function LoCase(C : Char) : Char;
Begin
  If C In ['A'..'Z'] Then LoCase := Chr(Ord(C) + 32) Else LoCase := C;
End;

Function LoStr(S : String) : String;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do
    If (S[K] >= 'A') And (S[K] <= 'Z') Then S[K] := Chr(Ord(S[K]) + 32);
  LoStr := S;
End;

Function Trim(S : String) : String;
Begin
  While (Length(S) > 0) And (S[1] = ' ') Do Delete(S, 1, 1);
  While (Length(S) > 0) And (S[Length(S)] = ' ') Do Delete(S, Length(S), 1);
  Trim := S;
End;

Function Spaces(N : LongInt) : String;
Var S : String;
Begin
  S := '';
  If N > 255 Then N := 255;
  While Length(S) < N Do S := S + ' ';
  Spaces := S;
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

{ Acc : accents des chaines affichees (page de code 850) : ^e e aigu,
  ^E E aigu, ^g e grave, ^a a grave, ^c c cedille, ^o o circonflexe,
  ^i i circonflexe, ^u u circonflexe, ^x e circonflexe, ^t i trema,
  ^w a circonflexe, ^v u grave }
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

{ texte sans accents (recherche dans l'index de l'aide) }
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
  IsIdCh := ((C >= 'A') And (C <= 'Z')) Or ((C >= 'a') And (C <= 'z')) Or ((C >= '0') And (C <= '9')) Or
            (C = '_') Or (C = '.');
End;

Function FileExists(N : String) : Boolean;
Var F : File; R : LongInt;
Begin
  FileExists := False;
  If N = '' Then Exit;
  Assign(F, N);
  FileMode := 0;
  {$I-} Reset(F, 1); {$I+}
  R := IOResult;
  FileMode := 2;
  If R = 0 Then
  Begin
    Close(F);
    FileExists := True;
  End;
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

Function NoExt(S : String) : String;
Var K : LongInt;
Begin
  K := Length(S);
  While (K > 0) And (S[K] <> '.') And (S[K] <> '\') And (S[K] <> ':') Do Dec(K);
  If (K > 0) And (S[K] = '.') Then NoExt := Copy(S, 1, K - 1) Else NoExt := S;
End;

Function AddSlash(S : String) : String;
Begin
  If (S <> '') And (S[Length(S)] <> '\') And (S[Length(S)] <> ':') Then S := S + '\';
  AddSlash := S;
End;

Function FullPath(S : String) : String;
Begin
  If S = '' Then FullPath := '' Else FullPath := UpStr(FExpand(S));
End;

Function CurDir : String;
Var S : String;
Begin
  GetDir(0, S);
  CurDir := UpStr(S);
End;

Function CanWrite(D : String) : Boolean;
Var F : Text; R : LongInt;
Begin
  Assign(F, AddSlash(D) + 'TD$$$.TMP');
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

Procedure EraseFile(N : String);
Var F : File; R : LongInt;
Begin
  If N = '' Then Exit;
  Assign(F, N);
  {$I-} Erase(F); {$I+}
  R := IOResult;
End;

{ correspondance d'un nom avec un masque (* et ?) }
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

Function ComSpec : String;
Var Cmd : String;
Begin
  Cmd := GetEnv('COMSPEC');
  If (Cmd = '') Or Not FileExists(Cmd) Then Cmd := ExeDir + 'CMD.EXE';
  If Not FileExists(Cmd) Then Cmd := 'C:\CMD.EXE';
  ComSpec := Cmd;
End;

{ reel en texte (sans notation scientifique entre 1E-4 et 1E15) }
Function RealStr(R : Real) : String;
Var S : String;
Begin
  If (R > 1.0E300) Or (R < -1.0E300) Then
  Begin
    RealStr := '(hors limites)';
    Exit;
  End;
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

{ ==================================================================== }
{ Partie 3 - Ecran                                                     }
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

{ texte limite a la colonne X2 }
Procedure PutSL(X, Y, X2 : LongInt; S : String; At : LongInt);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do
    If X + K - 1 <= X2 Then PutC(X + K - 1, Y, S[K], At);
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

Procedure Shadow(X1, Y1, X2, Y2 : LongInt);
Begin
  AttrR(X2 + 1, Y1 + 1, X2 + 2, Y2 + 1, $08);
  AttrR(X1 + 2, Y2 + 1, X2 + 2, Y2 + 1, $08);
End;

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
  If SaveSP > 5 Then Exit;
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
  If Shape <> OldCurShape Then
  Begin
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

{ ecran utilisateur (celui du programme debogue) : lecture et restitution }
Procedure SaveUserScreen;
Var Cb, R, C : LongInt;
Begin
  If TestMode Then Exit;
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
  If TestMode Then Exit;
  If Not UserValid Then
    For K := 0 To ScrH * ScrW - 1 Do UserScr[K] := $0720;
  Dummy := VioWrtCellStr(LongInt(@UserScr), ScrH * ScrW * 2, 0, 0, 0);
  Ci[0] := 13; Ci[1] := 14; Ci[2] := 1; Ci[3] := 0;
  Dummy := VioSetCurType(LongInt(@Ci), 0);
  Dummy := VioSetCurPos(UserCurY, UserCurX, 0);
  Invalidate;
End;

{ ==================================================================== }
{ Partie 4 - Clavier, souris, evenements, macros                       }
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
  If NPend < 32 Then
  Begin
    PendEv[NPend] := E;
    Inc(NPend);
  End;
End;

Procedure PushKey(K : LongInt);
Var E : TEvent;
Begin
  E.What := evKey; E.Key := K; E.Shift := 0; E.MX := 0; E.MY := 0; E.Btn := 0; E.Dbl := False;
  PushEv(E);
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
  Ctrl, Maj et Alt avec les touches de fonction et de deplacement }
Function PollKey(Var E : TEvent) : Boolean;
Var Ch, Sc, St : LongInt;
Begin
  PollKey := False;
  If TestMode Then Exit;
  FillChar(KI, SizeOf(KI), 0);
  If (Hcon <> 0) And (ConKbd = 0) Then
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
      des touches Maj, Ctrl et Alt a part ; on en fait le code du BIOS }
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
    Else If ((St And 8) <> 0) And (Sc >= $02) And (Sc <= $0B) Then Sc := Sc + $76
    Else If ((St And 8) <> 0) And (Sc = $0D) Then Sc := $83
    Else If ((St And 8) <> 0) And (Sc = $0C) Then Sc := $82;
    E.Key := Sc Shl 8;
  End
  Else If (Ch = 9) And ((St And 3) <> 0) Then E.Key := kbShTab
  { Ctrl+H, Ctrl+I, Ctrl+M : distincts de Retour arriere, Tab, Entree }
  Else If ((St And 4) <> 0) And (((Ch = 8) And (Sc = $23)) Or ((Ch = 9) And (Sc = $17)) Or
          ((Ch = 13) And (Sc = $32))) Then E.Key := $100 + Ch
  Else E.Key := Ch;
  If E.Key = 0 Then Exit;
  PollKey := True;
End;

Procedure MouseEvent(Kind, X, Y, Btn : LongInt);
Var E : TEvent; T : LongInt;
Begin
  E.What := Kind; E.Key := 0; E.Shift := LastShift;
  E.MX := X; E.MY := Y; E.Btn := Btn; E.Dbl := False;
  If Kind = evDown Then
  Begin
    T := KTicks;
    If (T - LastClickT < 500) And (X = LastClickX) And (Y = LastClickY) Then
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
  If TestMode Or NoMouse Then Exit;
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

Procedure DrawStatus; Forward;

{ evenement brut (sans les macros) }
Function RawEvent(Var E : TEvent) : Boolean;
Var S : LongInt;
Begin
  RawEvent := True;
  If PopEv(E) Then Exit;
  If PollKey(E) Then Exit;
  PollMouse;
  If PopEv(E) Then Exit;
  RawEvent := False;
  { Alt ou Ctrl tenus : la ligne d'etat rappelle leurs touches }
  If (Not TestMode) And (KTicks - ShiftT > 60) Then
  Begin
    ShiftT := KTicks;
    S := KKbdCtl(0, 0) And $0C;
    If S <> ShiftShown Then
    Begin
      ShiftShown := S;
      DrawStatus;
      Flush;
    End;
  End;
End;

Function MacroOf(K : LongInt) : LongInt;
Var I : LongInt;
Begin
  MacroOf := -1;
  For I := 0 To NMac - 1 Do If MacKey[I] = K Then MacroOf := I;
End;

{ evenement suivant : une macro qui se joue d'abord, puis le clavier et
  la souris ; une macro s'enregistre ici }
Procedure GetEvent(Var E : TEvent);
Var M : LongInt;
Begin
  E.What := evNone; E.Key := 0; E.Shift := 0; E.Dbl := False; E.Btn := 0; E.MX := 0; E.MY := 0;
  Repeat
    If PlayM >= 0 Then
    Begin
      If PlayI < MacN[PlayM] Then
      Begin
        E.What := evKey; E.Key := MacSeq[PlayM, PlayI];
        Inc(PlayI);
        Exit;
      End;
      PlayM := -1;
    End;
    If RawEvent(E) Then
    Begin
      If E.What = evKey Then
      Begin
        If (RecMac >= 0) And (E.Key <> kbAlMinus) And (E.Key <> kbAlEq) Then
        Begin
          If MacN[RecMac] < MaxMacKeys Then
          Begin
            MacSeq[RecMac, MacN[RecMac]] := E.Key;
            Inc(MacN[RecMac]);
          End;
        End
        Else If RecMac < 0 Then
        Begin
          M := MacroOf(E.Key);
          If M >= 0 Then
          Begin
            PlayM := M; PlayI := 0;
            Continue;
          End;
        End;
      End;
      Exit;
    End;
    Dummy := DosSleep(10);
  Until False;
End;

Function PeekEvent(Var E : TEvent) : Boolean;
Begin
  E.What := evNone;
  PeekEvent := RawEvent(E);
End;

{ Ctrl+lettre -> lettre ; #0 sinon }
Function CtrlLetter(K : LongInt) : Char;
Begin
  CtrlLetter := #0;
  If (K >= 1) And (K <= 26) And (K <> 8) And (K <> 9) And (K <> 13) Then CtrlLetter := Chr(64 + K)
  Else If (K = $108) Or (K = $109) Or (K = $10D) Then CtrlLetter := Chr(64 + (K And 255));
End;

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
{ Partie 5 - Textes en memoire                                         }
{ ==================================================================== }
{ Un texte (TText) est un tableau d'adresses de lignes (chaines Pascal
  dans le tas), agrandi par doublement. }

Procedure TxInit(Var T : TText);
Begin
  T.A := 0; T.N := 0; T.Cap := 0;
End;

Procedure TxNeed(Var T : TText; Need : LongInt);
Var P : Pointer; NC : LongInt;
Begin
  If Need <= T.Cap Then Exit;
  NC := MaxI(64, T.Cap * 2);
  While NC < Need Do NC := NC * 2;
  GetMem(P, NC * 4);
  If T.N > 0 Then Move(Pointer(T.A)^, P^, T.N * 4);
  If T.Cap > 0 Then FreeMem(Pointer(T.A), T.Cap * 4);
  T.A := LongInt(P);
  T.Cap := NC;
End;

Function TxGet(Var T : TText; I : LongInt) : String;
Var P : PStr;
Begin
  If (I < 0) Or (I >= T.N) Then
  Begin
    TxGet := '';
    Exit;
  End;
  P := Pointer(RdL(T.A + I * 4));
  TxGet := P^;
End;

Procedure TxAdd(Var T : TText; Const S : String);
Var P : PStr;
Begin
  TxNeed(T, T.N + 1);
  GetMem(P, Length(S) + 1);
  Move(S, P^, Length(S) + 1);
  WrL(T.A + T.N * 4, LongInt(P));
  Inc(T.N);
End;

Procedure TxClear(Var T : TText);
Var K : LongInt; P : PStr;
Begin
  For K := 0 To T.N - 1 Do
  Begin
    P := Pointer(RdL(T.A + K * 4));
    FreeMem(P, Length(P^) + 1);
  End;
  T.N := 0;
End;

{ lecture d'un fichier texte (lignes de 255 caracteres au plus, tabulations
  developpees) ; faux s'il est illisible }
Function LoadText(N : String; Var T : TText) : Boolean;
Var F : File; Buf : Array[0..8191] Of Byte; Got, K, R : LongInt; S : String; LastCR : Boolean;
Begin
  LoadText := False;
  Assign(F, N);
  FileMode := 0;
  {$I-} Reset(F, 1); {$I+}
  R := IOResult;
  FileMode := 2;
  If R <> 0 Then Exit;
  TxClear(T);
  S := ''; LastCR := False;
  Repeat
    Got := 0;
    {$I-} BlockRead(F, Buf, SizeOf(Buf), Got); {$I+}
    If IOResult <> 0 Then Got := 0;
    For K := 0 To Got - 1 Do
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
        9 :
          Begin
            LastCR := False;
            Repeat
              If Length(S) < 255 Then S := S + ' ';
            Until (Length(S) Mod OptTab = 0) Or (Length(S) >= 255);
          End;
        26 : LastCR := False;
      Else
        Begin
          LastCR := False;
          If Length(S) >= 255 Then
          Begin
            TxAdd(T, S);
            S := '';
          End;
          S := S + Chr(Buf[K]);
        End;
      End;
  Until Got < SizeOf(Buf);
  Close(F);
  If S <> '' Then TxAdd(T, S);
  LoadText := True;
End;

{ ==================================================================== }
{ Partie 6 - Menus                                                     }
{ ==================================================================== }
{ Barre de 10 menus (le premier est le menu du systeme, =), sous-menus
  et menus locaux des volets. La lettre en rouge choisit l'element ;
  les elements sont grises selon l'etat (CmdEnabled). }

Const
  MaxMI = 330;
  MaxMenu = 32;
  NBar = 10;
  mnAnother = 10; mnMacro = 11;
  mnLCode = 12; mnLRegs = 13; mnLFlags = 14; mnLDump = 15; mnLStack = 16; mnLWatch = 17;
  mnLBreak = 18; mnLLog = 19; mnLVars = 20; mnLModule = 21; mnLFile = 22; mnLHist = 23;
  mnLFpu = 24; mnLCall = 25; mnLClip = 26; mnLInspect = 27; mnDispAs = 28; mnBlock = 29;
  mnFollowAs = 30;

Var
  MTitle : Array[0..MaxMenu - 1] Of String[24];
  MFirst, MCount, MBarX : Array[0..MaxMenu - 1] Of LongInt;
  MIText : Array[0..MaxMI - 1] Of String[40];
  MIKey : Array[0..MaxMI - 1] Of String[12];
  MICmd, MISub : Array[0..MaxMI - 1] Of LongInt;
  MIHint : Array[0..MaxMI - 1] Of String[78];
  MIHelp : Array[0..MaxMI - 1] Of String[12];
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
  { menu Systeme : '=' (le signe triple de la page 437 n'existe pas en 850) }
  MBegin(0, '=');
  MAdd('~A~ propos...', '', cmAbout, 'Version et auteur de Zero Turbo Debugger', 'SYSTEME');
  MSep;
  MAdd('~R~epeindre le bureau', '', cmRepaint, 'Redessine tout l''^ecran', 'SYSTEME');
  MAdd('Restaurer la ~d~isposition', '', cmRestoreLayout, 'Remet les fen^xtres comme au d^emarrage', 'SYSTEME');

  MBegin(1, '~F~ichier');
  MAdd('~O~uvrir...', '', cmOpen, 'Charge un programme ^a d^eboguer', 'FICHIER');
  MAdd('~C~hanger de r^epertoire...', '', cmChDir, 'Change le r^epertoire courant', 'FICHIER');
  MSep;
  MAdd('~I~nformations...', '', cmGetInfo, 'Programme, ^etat, image, symboles, m^emoire', 'FICHIER');
  MAdd('~S~ession OS/2', '', cmShell, 'Invite de commandes (EXIT pour revenir)', 'FICHIER');
  MSep;
  MAdd('Charger des s~y~mboles...', '', cmSymLoad, 'Ajoute les symboles d''une carte .MAP d''OS2PC', 'FICHIER');
  MAdd('~R~eloger la table...', '', cmReloc, 'D^eplace les symboles de la carte ajout^ee', 'FICHIER');
  MSep;
  MAdd('~Q~uitter', 'Alt+X', cmQuit, 'Quitte Zero Turbo Debugger', 'FICHIER');

  MBegin(2, '~E~dition');
  MAdd('~C~opier', 'Maj+F3', cmCopy, 'Copie l''^el^ement choisi dans le presse-papiers', 'EDITION');
  MAdd('C~o~ller', 'Maj+F4', cmPaste, 'Colle le presse-papiers (dans une saisie)', 'EDITION');
  MAdd('Copier dans le ~j~ournal', '', cmCopyLog, 'Copie l''^el^ement choisi dans le journal', 'EDITION');
  MAdd('~V~olet dans le journal', '', cmDumpLog, 'Copie tout le volet dans le journal', 'EDITION');

  MBegin(3, '~V~ue');
  MAdd('~P~oints d''arr^xt', '', cmVBreak, 'Liste des points d''arr^xt', 'VUE');
  MAdd('Pi~l~e', '', cmVStack, 'Pile des appels (cha^ine des EBP)', 'VUE');
  MAdd('~J~ournal', '', cmVLog, 'Journal des ^ev^enements', 'VUE');
  MAdd('~E~spions', '', cmVWatch, 'Expressions surveill^ees', 'VUE');
  MAdd('~V~ariables', '', cmVVars, 'Symboles du programme, param^etres et locales', 'VUE');
  MSep;
  MAdd('~M~odule...', 'F3', cmVModule, 'Source du programme (niveau des proc^edures)', 'MODULE');
  MAdd('~F~ichier...', '', cmVFile, 'Montre un fichier (texte ou hexad^ecimal)', 'VUE');
  MSep;
  MAdd('~C~PU', '', cmVCPU, 'Code d^esassembl^e, registres, drapeaux, m^emoire, pile', 'CPU');
  MAdd('M^em~o~ire', '', cmVDump, 'M^emoire du programme', 'VUE');
  MAdd('~R~egistres', '', cmVRegs, 'Registres et drapeaux', 'VUE');
  MAdd('Coprocesse~u~r', '', cmVFPU, 'Pile du coprocesseur x87, mots de contr^ole et d''^etat', 'FPU');
  MAdd('~H~istorique', '', cmVHist, 'Instructions ex^ecut^ees en pas ^a pas', 'VUE');
  MAdd('H~i~^erarchie', '', cmVHier, 'Pas d''informations de type dans les programmes d''OS2PC', 'VUE');
  MAdd('Messa~g~es de PM', '', cmVMsgs, 'Non disponible : le noyau ne trace pas les messages de PM', 'VUE');
  MAdd('Pre~s~se-papiers', '', cmVClip, '^El^ements copi^es (Maj+F3)', 'EDITION');
  MSep;
  MSub('~A~utre', mnAnother, 'Une autre fen^xtre Module, M^emoire ou Fichier', 'VUE');

  MBegin(4, 'Ex^ecute~r~');
  MAdd('~E~x^ecuter', 'F9', cmRun, 'Ex^ecute le programme jusqu''^a un point d''arr^xt', 'EXECUTER');
  MAdd('~A~ller au curseur', 'F4', cmGoCursor, 'Ex^ecute jusqu''^a l''instruction choisie', 'EXECUTER');
  MAdd('~T~racer', 'F7', cmTrace, 'Une instruction (entre dans les appels)', 'EXECUTER');
  MAdd('~P~as ^a pas', 'F8', cmStep, 'Une instruction (saute les appels et les boucles)', 'EXECUTER');
  MAdd('Ex^ecuter ~j~usqu''^a...', 'Alt+F9', cmExecTo, 'Ex^ecute jusqu''^a une adresse ou un symbole', 'EXECUTER');
  MAdd('Jusqu''au ~r~etour', 'Alt+F8', cmUntilRet, 'Ex^ecute jusqu''au retour de la proc^edure', 'EXECUTER');
  MAdd('A~n~imer...', '', cmAnimate, 'Trace en continu (une touche l''arr^xte)', 'EXECUTER');
  MAdd('Reto~u~r arri^gre', 'Alt+F4', cmBackTrace, 'Annule le dernier pas (registres de l''historique)', 'HISTORIQUE');
  MAdd('Trace d''~i~nstruction', 'Alt+F7', cmInstrTrace, 'Une instruction machine', 'EXECUTER');
  MSep;
  MAdd('Ar~g~uments...', '', cmArgs, 'Arguments de la ligne de commande du programme', 'EXECUTER');
  MAdd('R^einitialiser le pr~o~gramme', 'Ctrl+F2', cmReset, 'Recharge le programme depuis le d^ebut', 'EXECUTER');

  MBegin(5, 'Arr^x~t~s');
  MAdd('~B~asculer', 'F2', cmBpToggle, 'Pose ou retire un point d''arr^xt sur l''instruction', 'ARRETS');
  MAdd('~A~ l''adresse...', 'Alt+F2', cmBpAt, 'Point d''arr^xt ^a une adresse ou un symbole', 'ARRETS');
  MAdd('~M~^emoire chang^ee...', '', cmBpMem, 'S''arr^xte quand une zone de m^emoire change (global)', 'ARRETS');
  MAdd('~E~xpression vraie...', '', cmBpExpr, 'S''arr^xte quand une expression devient vraie (global)', 'ARRETS');
  MAdd('~P~oint d''arr^xt mat^eriel...', '', cmBpHw, 'Point d''arr^xt du processeur (DR0) : aussi dans les DLL', 'ARRETS');
  MSep;
  MAdd('~T~out supprimer', '', cmBpDelAll, 'Retire tous les points d''arr^xt', 'ARRETS');

  MBegin(6, '~D~onn^ees');
  MAdd('~I~nspecter...', '', cmInspect, 'Ouvre un inspecteur sur une expression', 'DONNEES');
  MAdd('~E~valuer/modifier...', 'Ctrl+F4', cmEvaluate, '^Evalue une expression, change une valeur', 'EXPRESSIONS');
  MAdd('~A~jouter un espion...', 'Ctrl+F7', cmAddWatch, 'Ajoute une expression aux espions', 'DONNEES');
  MAdd('~V~aleur de retour', '', cmFuncRet, 'Valeur rendue par la fonction (EAX, ST(0))', 'DONNEES');

  MBegin(7, '~O~ptions');
  MAdd('~L~angage...', '', cmLanguage, 'Syntaxe des expressions et des nombres', 'OPTIONS');
  MSub('~M~acros', mnMacro, 'Suites de touches enregistr^ees', 'MACROS');
  MAdd('~A~ffichage...', '', cmDisplay, '^Echange d''^ecran, format des entiers, tabulations', 'OPTIONS');
  MAdd('~C~hemin des sources...', '', cmPath, 'R^epertoires o^v chercher les sources', 'OPTIONS');
  MSep;
  MAdd('~E~nregistrer les options...', '', cmSaveOpt, 'Enregistre les options, les macros et la disposition (TD.CFG)', 'OPTIONS');
  MAdd('~R~estaurer les options...', '', cmRestoreOpt, 'Relit un fichier de configuration', 'OPTIONS');

  MBegin(8, 'Fe~n~^xtre');
  MAdd('~Z~oom', 'F5', cmZoom, 'Agrandit la fen^xtre ou lui rend sa taille', 'FENETRE');
  MAdd('~S~uivante', 'F6', cmNext, 'Active la fen^xtre suivante', 'FENETRE');
  MAdd('~V~olet suivant', 'Tab', cmNextPane, 'Active le volet suivant de la fen^xtre', 'FENETRE');
  MAdd('~T~aille/position', 'Ctrl+F5', cmSizeMove, 'D^eplace (fl^eches) ou redimensionne (Maj+fl^eches)', 'FENETRE');
  MAdd('~I~c^one/restaurer', '', cmIconize, 'R^eduit la fen^xtre en ic^one', 'FENETRE');
  MAdd('~F~ermer', 'Alt+F3', cmClose, 'Ferme la fen^xtre', 'FENETRE');
  MAdd('~A~nnuler la fermeture', 'Alt+F6', cmUndoClose, 'Rouvre la derni^gre fen^xtre ferm^ee', 'FENETRE');
  MAdd('^Ecran ~u~tilisateur', 'Alt+F5', cmUserScreen, 'Montre l''^ecran du programme', 'FENETRE');
  MSep;
  For K := 0 To 8 Do MAdd('', 'Alt+' + Chr(49 + K), cmWin1 + K, 'Active cette fen^xtre', 'FENETRE');
  MAdd('~L~iste des fen^xtres...', 'Alt+0', cmWinList, 'Toutes les fen^xtres', 'FENETRE');

  MBegin(9, '~A~ide');
  MAdd('~S~ommaire', '', cmHelpContents, 'Sommaire de l''aide', 'AIDE');
  MAdd('~I~ndex', 'Maj+F1', cmHelpIndex, 'Index de l''aide', 'INDEX');
  MAdd('Rubrique ~p~r^ec^edente', 'Alt+F1', cmHelpPrev, 'Revient ^a la rubrique pr^ec^edente', 'AIDE');
  MAdd('~U~tiliser l''aide', '', cmHelpHelp, 'Comment se servir de l''aide', 'UTILISER');

  MBegin(mnAnother, 'Autre');
  MAdd('~M~odule...', '', cmAnModule, 'Une autre fen^xtre Module', 'VUE');
  MAdd('M^em~o~ire', '', cmAnDump, 'Une autre fen^xtre M^emoire', 'VUE');
  MAdd('~F~ichier...', '', cmAnFile, 'Une autre fen^xtre Fichier', 'VUE');

  MBegin(mnMacro, 'Macros');
  MAdd('~C~r^eer...', 'Alt+=', cmMacCreate, 'Enregistre les touches suivantes sous une touche', 'MACROS');
  MAdd('~A~rr^xter l''enregistrement', 'Alt+-', cmMacStop, 'Termine la macro', 'MACROS');
  MAdd('~S~upprimer...', '', cmMacRemove, 'Retire une macro', 'MACROS');
  MAdd('~T~out supprimer', '', cmMacDelAll, 'Retire toutes les macros', 'MACROS');

  MBegin(mnLCode, 'Code');
  MAdd('~A~ller ^a...', 'Ctrl+G', cmGoto, 'Montre une adresse', 'CPU');
  MAdd('~O~rigine', 'Ctrl+O', cmOrigin, 'Revient ^a EIP', 'CPU');
  MAdd('~S~uivre', 'Ctrl+F', cmFollow, 'Montre la destination du saut ou de l''appel', 'CPU');
  MAdd('Appe~l~ant', 'Ctrl+C', cmCaller, 'Montre l''appelant (adresse de retour)', 'CPU');
  MAdd('~P~r^ec^edent', 'Ctrl+P', cmPrevious, 'Revient ^a la position d''avant', 'CPU');
  MAdd('~C~hercher...', 'Ctrl+S', cmSearch, 'Cherche des octets ou une instruction', 'CPU');
  MAdd('~V~oir le source', 'Ctrl+V', cmViewSource, 'Montre la proc^edure dans la fen^xtre Module', 'CPU');
  MAdd('~N~ouvel EIP', 'Ctrl+N', cmNewEip, 'L''instruction choisie devient la suivante', 'CPU');
  MAdd('Ass~e~mbler...', 'Ctrl+A', cmAssemble, 'Assemble une instruction ^a l''adresse choisie', 'ASSEMBLEUR');

  MBegin(mnLRegs, 'Registres');
  MAdd('~I~ncr^ementer', 'Ctrl+I', cmRegInc, 'Ajoute 1 au registre', 'REGISTRES');
  MAdd('~D~^ecr^ementer', 'Ctrl+D', cmRegDec, 'Retire 1 au registre', 'REGISTRES');
  MAdd('~Z~^ero', 'Ctrl+Z', cmRegZero, 'Met le registre ^a z^ero', 'REGISTRES');
  MAdd('~C~hanger...', 'Ctrl+C', cmRegChange, 'Nouvelle valeur du registre', 'REGISTRES');
  MAdd('~R~egistres 32 bits', 'Ctrl+R', cmReg32, 'Montre les registres en 32 ou en 16 bits', 'REGISTRES');

  MBegin(mnLFlags, 'Drapeaux');
  MAdd('~B~asculer', 'Ctrl+T', cmFlagToggle, 'Inverse le drapeau (aussi Espace ou Entr^ee)', 'REGISTRES');

  MBegin(mnLDump, 'M^emoire');
  MAdd('~A~ller ^a...', 'Ctrl+G', cmGoto, 'Montre une adresse', 'MEMOIRE');
  MAdd('~C~hercher...', 'Ctrl+S', cmSearch, 'Cherche des octets ou une cha^ine', 'MEMOIRE');
  MAdd('Sui~v~ant', 'Ctrl+N', cmSearchNext, 'Cherche encore', 'MEMOIRE');
  MAdd('~M~odifier...', 'Ctrl+C', cmDumpChange, '^Ecrit des octets ou une cha^ine', 'MEMOIRE');
  MSub('~S~uivre', mnFollowAs, 'Suit le pointeur choisi', 'MEMOIRE');
  MAdd('~P~r^ec^edent', 'Ctrl+P', cmPrevious, 'Revient ^a l''adresse d''avant', 'MEMOIRE');
  MSub('A~f~ficher comme', mnDispAs, 'Octets, mots, doubles mots, r^eels', 'MEMOIRE');
  MSub('~B~loc', mnBlock, 'Effacer, d^eplacer, remplir, lire, ^ecrire un bloc', 'MEMOIRE');

  MBegin(mnFollowAs, 'Suivre');
  MAdd('Code ~p~roche', '', cmFollowNear, 'Le double mot est une adresse de code', 'MEMOIRE');
  MAdd('~D~onn^ees', '', cmFollowData, 'Le double mot est une adresse de donn^ees', 'MEMOIRE');

  MBegin(mnDispAs, 'Afficher comme');
  MAdd('~O~ctets', '', cmFmtByte, 'Octets hexad^ecimaux et ASCII', 'MEMOIRE');
  MAdd('~M~ots', '', cmFmtWord, 'Mots de 16 bits', 'MEMOIRE');
  MAdd('~D~oubles mots', '', cmFmtLong, 'Doubles mots de 32 bits', 'MEMOIRE');
  MAdd('~C~omp', '', cmFmtComp, 'Entiers de 64 bits', 'MEMOIRE');
  MAdd('~F~loat (Single)', '', cmFmtFloat, 'R^eels de 4 octets', 'MEMOIRE');
  MAdd('~R~eal (6 octets)', '', cmFmtReal, 'R^eels de Turbo Pascal (6 octets)', 'MEMOIRE');
  MAdd('Dou~b~le', '', cmFmtDouble, 'R^eels de 8 octets', 'MEMOIRE');
  MAdd('~E~xtended', '', cmFmtExt, 'R^eels de 10 octets', 'MEMOIRE');

  MBegin(mnBlock, 'Bloc');
  MAdd('~E~ffacer...', '', cmBlkClear, 'Met un bloc ^a z^ero', 'MEMOIRE');
  MAdd('~D~^eplacer...', '', cmBlkMove, 'Copie un bloc ^a une autre adresse', 'MEMOIRE');
  MAdd('~R~emplir...', '', cmBlkSet, 'Remplit un bloc d''un octet', 'MEMOIRE');
  MAdd('~L~ire...', '', cmBlkRead, 'Lit un fichier dans la m^emoire', 'MEMOIRE');
  MAdd('^E~c~rire...', '', cmBlkWrite, '^Ecrit un bloc dans un fichier', 'MEMOIRE');

  MBegin(mnLStack, 'Pile');
  MAdd('~A~ller ^a...', 'Ctrl+G', cmGoto, 'Montre une adresse de la pile', 'CPU');
  MAdd('~O~rigine', 'Ctrl+O', cmOrigin, 'Revient ^a ESP', 'CPU');
  MAdd('~S~uivre', 'Ctrl+F', cmFollow, 'Montre la valeur choisie (code ou m^emoire)', 'CPU');
  MAdd('~P~r^ec^edent', 'Ctrl+P', cmPrevious, 'Revient ^a l''adresse d''avant', 'CPU');
  MAdd('~C~hanger...', 'Ctrl+C', cmDumpChange, 'Nouvelle valeur du double mot', 'CPU');

  MBegin(mnLWatch, 'Espions');
  MAdd('~E~spion...', 'Ctrl+W', cmAddWatch, 'Ajoute une expression', 'DONNEES');
  MAdd('~M~odifier...', 'Ctrl+E', cmWEdit, 'Modifie l''expression choisie', 'DONNEES');
  MAdd('~R~etirer', 'Ctrl+R', cmWRemove, 'Retire l''expression choisie', 'DONNEES');
  MAdd('~T~out supprimer', 'Ctrl+D', cmWDelAll, 'Retire toutes les expressions', 'DONNEES');
  MAdd('~I~nspecter', 'Ctrl+I', cmInspect, 'Ouvre un inspecteur', 'DONNEES');
  MAdd('~C~hanger...', 'Ctrl+C', cmWChange, 'Change la valeur (registre ou m^emoire)', 'DONNEES');

  MBegin(mnLBreak, 'Points d''arr^xt');
  MAdd('~O~ptions...', 'Ctrl+S', cmBpOptions, 'Condition, passages, action', 'ARRETS');
  MAdd('~A~jouter...', 'Ctrl+A', cmBpAdd, 'Nouveau point d''arr^xt', 'ARRETS');
  MAdd('~R~etirer', 'Ctrl+R', cmBpRemove, 'Retire le point d''arr^xt choisi', 'ARRETS');
  MAdd('~T~out supprimer', 'Ctrl+D', cmBpDelAll, 'Retire tous les points d''arr^xt', 'ARRETS');
  MAdd('Activer/~d~^esactiver', 'Ctrl+E', cmBpEnable, 'Active ou d^esactive le point d''arr^xt', 'ARRETS');
  MAdd('~I~nspecter', 'Ctrl+I', cmInspect, 'Montre son code', 'ARRETS');

  MBegin(mnLLog, 'Journal');
  MAdd('~O~uvrir le fichier...', 'Ctrl+O', cmLogOpen, 'Copie aussi le journal dans un fichier', 'JOURNAL');
  MAdd('~F~ermer le fichier', 'Ctrl+C', cmLogClose, 'Ferme le fichier du journal', 'JOURNAL');
  MAdd('~J~ournal actif', 'Ctrl+L', cmLogToggle, 'Arr^xte ou reprend l''^ecriture du journal', 'JOURNAL');
  MAdd('~A~jouter un commentaire...', 'Ctrl+A', cmLogComment, 'Ajoute une ligne de texte', 'JOURNAL');
  MAdd('~E~ffacer le journal', 'Ctrl+E', cmLogErase, 'Vide le journal', 'JOURNAL');

  MBegin(mnLVars, 'Variables');
  MAdd('~I~nspecter', 'Ctrl+I', cmInspect, 'Ouvre un inspecteur sur le symbole', 'VARIABLES');
  MAdd('~E~spion', 'Ctrl+W', cmAddWatch, 'Ajoute le symbole aux espions', 'VARIABLES');
  MAdd('~C~hanger...', 'Ctrl+C', cmWChange, 'Change la valeur (param^etres et locales)', 'VARIABLES');

  MBegin(mnLModule, 'Module');
  MAdd('~I~nspecter', 'Ctrl+I', cmInspect, 'Inspecte le mot sous le curseur', 'MODULE');
  MAdd('~E~spion', 'Ctrl+W', cmAddWatch, 'Ajoute le mot sous le curseur aux espions', 'MODULE');
  MAdd('~M~odule...', 'Ctrl+M', cmModPick, 'Choisit le source ^a montrer', 'MODULE');
  MAdd('~F~ichier...', 'Ctrl+F', cmFileOpen, 'Montre un autre fichier', 'MODULE');
  MAdd('~L~igne...', 'Ctrl+L', cmFileGoto, 'Va ^a une ligne', 'MODULE');
  MAdd('~C~hercher...', 'Ctrl+S', cmSearch, 'Cherche un texte', 'MODULE');
  MAdd('Sui~v~ant', 'Ctrl+N', cmSearchNext, 'Cherche encore', 'MODULE');
  MAdd('~O~rigine', 'Ctrl+O', cmOrigin, 'Proc^edure o^v se trouve EIP', 'MODULE');
  MAdd('~A~ller au code', 'Ctrl+G', cmGoto, 'Montre le code de la proc^edure dans la fen^xtre CPU', 'MODULE');

  MBegin(mnLFile, 'Fichier');
  MAdd('~L~igne...', 'Ctrl+G', cmFileGoto, 'Va ^a une ligne ou ^a un d^ecalage', 'VUE');
  MAdd('~C~hercher...', 'Ctrl+S', cmSearch, 'Cherche un texte', 'VUE');
  MAdd('Sui~v~ant', 'Ctrl+N', cmSearchNext, 'Cherche encore', 'VUE');
  MAdd('~A~fficher en hexa/ASCII', 'Ctrl+D', cmFileHex, 'Texte ou octets', 'VUE');
  MAdd('~F~ichier...', 'Ctrl+F', cmFileOpen, 'Montre un autre fichier', 'VUE');

  MBegin(mnLHist, 'Historique');
  MAdd('~I~nspecter', 'Ctrl+I', cmInspect, 'Montre l''instruction dans la fen^xtre CPU', 'HISTORIQUE');
  MAdd('~R~etour en arri^gre', 'Ctrl+R', cmHistReverse, 'Revient ^a l''instruction choisie (registres)', 'HISTORIQUE');
  MAdd('Historique ~c~omplet', 'Ctrl+F', cmHistFull, 'Enregistre aussi pendant Ex^ecuter (pas ^a pas)', 'HISTORIQUE');
  MAdd('~E~ffacer', 'Ctrl+E', cmHistClear, 'Vide l''historique', 'HISTORIQUE');

  MBegin(mnLFpu, 'Coprocesseur');
  MAdd('~Z~^ero', 'Ctrl+Z', cmFpuZero, 'Met ST(i) ^a z^ero', 'FPU');
  MAdd('~V~ider', 'Ctrl+E', cmFpuEmpty, 'Marque ST(i) vide', 'FPU');
  MAdd('~C~hanger...', 'Ctrl+C', cmFpuChange, 'Nouvelle valeur de ST(i)', 'FPU');
  MAdd('~M~ot de contr^ole...', 'Ctrl+W', cmFpuCtl, 'Nouvelle valeur du mot de contr^ole', 'FPU');

  MBegin(mnLCall, 'Pile des appels');
  MAdd('~I~nspecter', 'Ctrl+I', cmInspect, 'Montre l''appel dans la fen^xtre CPU', 'PILE');
  MAdd('~L~ocales', 'Ctrl+L', cmLocals, 'Param^etres et locales du cadre (fen^xtre Variables)', 'PILE');

  MBegin(mnLClip, 'Presse-papiers');
  MAdd('~I~nspecter', 'Ctrl+I', cmInspect, 'Inspecte l''^el^ement', 'EDITION');
  MAdd('~R~etirer', 'Ctrl+R', cmClipRemove, 'Retire l''^el^ement', 'EDITION');
  MAdd('~T~out supprimer', 'Ctrl+D', cmClipDelAll, 'Vide le presse-papiers', 'EDITION');

  MBegin(mnLInspect, 'Inspecteur');
  MAdd('~C~hanger...', 'Ctrl+C', cmWChange, 'Change la valeur', 'DONNEES');
  MAdd('~E~spion', 'Ctrl+W', cmAddWatch, 'Ajoute l''expression aux espions', 'DONNEES');
  MAdd('~M~^emoire', 'Ctrl+D', cmFollowData, 'Montre l''adresse dans une fen^xtre M^emoire', 'DONNEES');

  { un blanc entre les titres : la barre (titres francais plus longs)
    laisse ainsi la place de l'indicateur d'etat a droite }
  X := 1;
  For K := 0 To NBar - 1 Do
  Begin
    MBarX[K] := X;
    X := X + CLen(MTitle[K]) + 1;
  End;
End;

Function CmdEnabled(Cmd : LongInt) : Boolean; Forward;
Function MenuItemText(I : LongInt) : String; Forward;

Function MIVisible(I : LongInt) : Boolean;
Begin
  MIVisible := MenuItemText(I) <> '';
End;

Function MISelectable(I : LongInt) : Boolean;
Begin
  MISelectable := MIVisible(I) And (MIText[I] <> '-') And ((MISub[I] >= 0) Or CmdEnabled(MICmd[I]));
End;

Procedure DrawIndicator; Forward;

Procedure DrawBar(Sel : LongInt);
Var K, X : LongInt;
Begin
  FillR(0, 0, ScrW - 1, 0, ' ', clMenu);
  For K := 0 To NBar - 1 Do
  Begin
    X := MBarX[K];
    If K = Sel Then
    Begin
      FillR(X - 1, 0, MinI(ScrW - 1, X + CLen(MTitle[K])), 0, ' ', clMenuSel);
      PutSH(X, 0, MTitle[K], clMenuSel, clMenuSelHot);
    End
    Else PutSH(X, 0, MTitle[K], clMenu, clMenuHot);
  End;
  DrawIndicator;
End;

Function MenuRows(M : LongInt) : LongInt;
Var K, N : LongInt;
Begin
  N := 0;
  For K := MFirst[M] To MFirst[M] + MCount[M] - 1 Do If MIVisible(K) Then Inc(N);
  MenuRows := N;
End;

Procedure MenuBox(M : LongInt; Var W, H : LongInt);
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
End;

Procedure MenuPos(M : LongInt; Var X, Y : LongInt; ParX, ParY : LongInt);
Var W, H : LongInt;
Begin
  MenuBox(M, W, H);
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

Procedure DrawDrop(M, X, Y, Sel : LongInt);
Var W, H, K, R, A, AH : LongInt; T : String;
Begin
  MenuBox(M, W, H);
  FillR(X, Y, X + W - 1, Y + H - 1, ' ', clMenu);
  Frame(X, Y, X + W - 1, Y + H - 1, clMenu, False);
  Shadow(X, Y, X + W - 1, Y + H - 1);
  R := Y + 1;
  For K := MFirst[M] To MFirst[M] + MCount[M] - 1 Do
  Begin
    If Not MIVisible(K) Then Continue;
    T := MenuItemText(K);
    If T = '-' Then
    Begin
      PutC(X, R, #195, clMenu);
      FillR(X + 1, R, X + W - 2, R, #196, clMenu);
      PutC(X + W - 1, R, #180, clMenu);
    End
    Else
    Begin
      If MISelectable(K) Then
      Begin
        If K = Sel Then Begin A := clMenuSel; AH := clMenuSelHot; End
        Else Begin A := clMenu; AH := clMenuHot; End;
      End
      Else
      Begin
        If K = Sel Then A := clMenuSelDis Else A := clMenuDis;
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

Procedure DrawAll; Forward;
Procedure ShowHelpTopic(Id : String); Forward;

{ menu de la barre : Alt+lettre (lettres de l'original comprises) }
Function BarOfLetter(C : Char) : LongInt;
Var K : LongInt;
Begin
  BarOfLetter := -1;
  For K := 1 To NBar - 1 Do
    If HotOf(MTitle[K]) = C Then BarOfLetter := K;
  Case C Of
    'R' : BarOfLetter := 4;
    'B' : BarOfLetter := 5;
    'W' : BarOfLetter := 8;
    'H' : BarOfLetter := 9;
  End;
End;

{ boucle des menus : Start = menu a ouvrir ; Dropped : deroule ; rend la
  commande choisie (0 : aucune) }
Function MenuLoop(Start : LongInt; Dropped : Boolean) : LongInt;
Var Cur, Sel, Sub, SubSel, X, Y, SX, SY, W, H, K, I, R : LongInt;
    E : TEvent; C : Char; Done, ViaBar : Boolean;
Begin
  MenuLoop := 0;
  ViaBar := Not Dropped;
  Cur := Start;
  If Cur < 0 Then Cur := 1;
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
        MenuBox(Cur, W, H);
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
        If C = 'X' Then
        Begin
          MenuLoop := cmQuit;
          Done := True;
        End
        Else If BarOfLetter(C) >= 0 Then
        Begin
          Cur := BarOfLetter(C); Sel := FirstSel(Cur); Sub := -1; Dropped := True;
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
          Else If (E.Key = 32) And ((E.Shift And 8) <> 0) Then
          Begin
            Cur := 0; Sel := FirstSel(0); Sub := -1; Dropped := True;
          End
          Else If (E.Key >= 256) Or (E.Key < 32) Then
          Begin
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
          MenuBox(Sub, W, H);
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
          MenuBox(Cur, W, H);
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

{ menu local (Alt+F10, Maj+F10, clic droit) : M en X, Y ; rend la commande }
Function PopupLoop(M, X, Y : LongInt) : LongInt;
Var Sel, Sub, SubSel, W, H, SX, SY, K, I : LongInt; E : TEvent; C : Char; Done : Boolean;
Begin
  PopupLoop := 0;
  MenuBox(M, W, H);
  If X + W + 1 > ScrW Then X := ScrW - W - 2;
  If X < 0 Then X := 0;
  If Y + H > ScrH - 1 Then Y := MaxI(1, ScrH - 1 - H);
  Sel := FirstSel(M); Sub := -1; SubSel := -1;
  InMenu := True;
  PushScreen;
  Done := False;
  Repeat
    PeekScreen;
    DrawDrop(M, X, Y, Sel);
    SX := 0; SY := 0;
    If Sub >= 0 Then
    Begin
      MenuPos(Sub, SX, SY, X + W - 4, DropRowOf(M, Y, Sel) + 1);
      DrawDrop(Sub, SX, SY, SubSel);
      MenuHint := MIHint[SubSel];
    End
    Else If Sel >= 0 Then MenuHint := MIHint[Sel];
    DrawStatus;
    CurOn := False;
    Flush;
    GetEvent(E);
    If E.What = evKey Then
      Case E.Key Of
        kbEsc : If Sub >= 0 Then Sub := -1 Else Done := True;
        kbUp : If Sub >= 0 Then SubSel := NextSel(Sub, SubSel, -1) Else Sel := NextSel(M, Sel, -1);
        kbDown : If Sub >= 0 Then SubSel := NextSel(Sub, SubSel, 1) Else Sel := NextSel(M, Sel, 1);
        kbLeft : Sub := -1;
        kbRight :
          If (Sub < 0) And (Sel >= 0) And (MISub[Sel] >= 0) Then
          Begin
            Sub := MISub[Sel]; SubSel := FirstSel(Sub);
          End;
        kbF1 :
          Begin
            If (Sub >= 0) And (SubSel >= 0) Then ShowHelpTopic(MIHelp[SubSel])
            Else If Sel >= 0 Then ShowHelpTopic(MIHelp[Sel]);
            Done := True;
          End;
        kbEnter :
          If Sub >= 0 Then
          Begin
            If MISelectable(SubSel) Then Begin PopupLoop := MICmd[SubSel]; Done := True; End;
          End
          Else If (Sel >= 0) And MISelectable(Sel) Then
          Begin
            If MISub[Sel] >= 0 Then Begin Sub := MISub[Sel]; SubSel := FirstSel(Sub); End
            Else Begin PopupLoop := MICmd[Sel]; Done := True; End;
          End;
      Else
        If (E.Key > 32) And (E.Key < 256) Then
        Begin
          C := UpCase(Chr(E.Key));
          If Sub >= 0 Then I := Sub Else I := M;
          For K := MFirst[I] To MFirst[I] + MCount[I] - 1 Do
            If MIVisible(K) And (HotOf(MenuItemText(K)) = C) And MISelectable(K) Then
            Begin
              If MISub[K] >= 0 Then Begin Sel := K; Sub := MISub[K]; SubSel := FirstSel(Sub); End
              Else Begin PopupLoop := MICmd[K]; Done := True; End;
              Break;
            End;
        End
        Else If CtrlLetter(E.Key) <> #0 Then
        Begin
          { Ctrl+lettre : raccourci du menu local }
          PushEv(E);
          Done := True;
        End;
      End
    Else If E.What = evDown Then
    Begin
      I := -1;
      If Sub >= 0 Then
      Begin
        MenuBox(Sub, K, H);
        If (E.MX > SX) And (E.MX < SX + K - 1) And (E.MY > SY) And (E.MY < SY + H - 1) Then
        Begin
          I := DropItemAt(Sub, SY, E.MY);
          If (I >= 0) And MISelectable(I) Then Begin PopupLoop := MICmd[I]; Done := True; End;
          I := -2;
        End;
      End;
      MenuBox(M, W, H);
      If (I = -1) And (E.MX > X) And (E.MX < X + W - 1) And (E.MY > Y) And (E.MY < Y + H - 1) Then
      Begin
        I := DropItemAt(M, Y, E.MY);
        If (I >= 0) And MISelectable(I) Then
        Begin
          Sel := I;
          If MISub[I] >= 0 Then Begin Sub := MISub[I]; SubSel := FirstSel(Sub); End
          Else Begin PopupLoop := MICmd[I]; Done := True; End;
        End;
        I := -2;
      End;
      If I = -1 Then Done := True;
    End;
  Until Done;
  PopScreen;
  InMenu := False;
  MenuHint := '';
End;

{ raccourci Ctrl+lettre d'un menu local : la commande, ou 0 }
Function LocalShortcut(M, Key : LongInt) : LongInt;
Var K : LongInt; S : String;
Begin
  LocalShortcut := 0;
  If (M < 0) Or (CtrlLetter(Key) = #0) Then Exit;
  S := 'Ctrl+' + CtrlLetter(Key);
  For K := MFirst[M] To MFirst[M] + MCount[M] - 1 Do
    If (MIKey[K] = S) And MISelectable(K) Then
    Begin
      LocalShortcut := MICmd[K];
      Exit;
    End;
End;

{ ==================================================================== }
{ Partie 7 - Boites de dialogue                                        }
{ ==================================================================== }
{ Boites grises a cadre double comme celles de l'original : etiquettes
  (lettre en jaune), lignes de saisie (blanc sur bleu ; Maj+F4 y colle
  le presse-papiers), boutons verts avec ombre, cases a cocher et
  boutons radio, listes. DlgExec rend la commande d'un bouton (ou
  cmCancel, cmListEnter, cmListSel) en gardant la boite. Trois niveaux
  de boites imbriquees (DlgPush, DlgPop). }

Const
  MaxCtl = 32;
  MaxDItem = 80;
  MaxLItem = 1500;
  mbOK = 1; mbOKCancel = 2; mbYesNo = 3;

Type
  TDlgState = Record
    X, Y, W, H, N, Focus, NI : LongInt;
    Title, Help : String;
    C : Array[0..MaxCtl - 1] Of TCtl;
    It : Array[0..MaxDItem - 1] Of String[50];
  End;

Var
  DX, DY, DW, DH, NCtl, DFocus, NDItem : LongInt;
  DTitle, DHelp, DlgHint : String;
  Ctl : Array[0..MaxCtl - 1] Of TCtl;
  DItems : Array[0..MaxDItem - 1] Of String[50];
  LItems : Array[0..MaxLItem - 1] Of String[78];
  NLItem : LongInt;
  DlgStk : Array[0..2] Of TDlgState;
  DlgSP : LongInt;
  InDlg : LongInt;            { boites de dialogue ouvertes (indicateur INVITE) }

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
  Ctl[NCtl].Disabled := False; Ctl[NCtl].Notify := False;
  Ctl[NCtl].CurPos := Length(T); Ctl[NCtl].SelAll := True;
  If (DFocus < 0) And (Kind In [ckInput, ckButton, ckCheck, ckRadio, ckList]) Then DFocus := NCtl;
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

{ groupe de cases (Value : bits) ou de boutons radio (Value : rang) ;
  elements par AddItemTo ; etiquette au-dessus }
Function AddCluster(Kind, X, Y, W : LongInt; Lbl : String; V : LongInt) : LongInt;
Var I : LongInt;
Begin
  If Lbl <> '' Then Dummy := AddLabel(X, Y, Lbl, NCtl + 1);
  I := AddCtl(Kind, X, Y + 1, W, 0, '');
  If I >= 0 Then
  Begin
    Ctl[I].Value := V;
    Ctl[I].First := NDItem;
  End;
  AddCluster := I;
End;

Procedure AddItemTo(I : LongInt; T : String);
Begin
  If (I < 0) Or (NDItem >= MaxDItem) Then Exit;
  DItems[NDItem] := Acc(T);
  Inc(NDItem);
  Inc(Ctl[I].Count);
  Ctl[I].H := Ctl[I].Count;
End;

Function AddList(X, Y, W, H : LongInt; Notify : Boolean) : LongInt;
Var I : LongInt;
Begin
  I := AddCtl(ckList, X, Y, W, H, '');
  If I >= 0 Then Ctl[I].Notify := Notify;
  AddList := I;
End;

Function CanFocus(I : LongInt) : Boolean;
Begin
  CanFocus := (I >= 0) And (I < NCtl) And (Ctl[I].Kind In [ckInput, ckButton, ckCheck, ckRadio, ckList]) And
              Not Ctl[I].Disabled;
End;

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

Procedure DrawCtl(I : LongInt);
Var X, Y, K, A, AH, N, R, Idx, Sc : LongInt; T, S : String; Foc : Boolean;
Begin
  X := DX + Ctl[I].X; Y := DY + Ctl[I].Y;
  Foc := I = DFocus;
  Case Ctl[I].Kind Of
    ckLabel :
      Begin
        A := clLabel;
        If (Ctl[I].Link >= 0) And (Ctl[I].Link = DFocus) Then A := $7F;
        If (Ctl[I].Link >= 0) And Ctl[Ctl[I].Link].Disabled Then A := clDisabled;
        PutSH(X, Y, Ctl[I].Text, A, clLabelHot);
      End;
    ckStatic : PutS(X, Y, Ctl[I].Text, clDlg);
    ckInput :
      Begin
        T := Ctl[I].Text;
        If Ctl[I].CurPos > Length(T) Then Ctl[I].CurPos := Length(T);
        Sc := 0;
        If Ctl[I].CurPos >= Ctl[I].W - 2 Then Sc := Ctl[I].CurPos - (Ctl[I].W - 3);
        A := clInput;
        If Ctl[I].Disabled Then A := clDisabled;
        FillR(X, Y, X + Ctl[I].W - 1, Y, ' ', A);
        S := Copy(T, Sc + 1, Ctl[I].W - 2);
        If Foc And Ctl[I].SelAll And (T <> '') Then PutS(X + 1, Y, S, clInputSel)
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
        If Ctl[I].Disabled Then Begin A := $28; AH := A; End
        Else If Foc Then Begin A := clBtnFocus; AH := clBtnHot; End
        Else If Ctl[I].Def Then Begin A := clBtnDef; AH := clBtnHot; End
        Else Begin A := clBtn; AH := clBtnHot; End;
        FillR(X, Y, X + Ctl[I].W - 2, Y, ' ', A);
        T := Ctl[I].Text;
        PutSH(X + (Ctl[I].W - 1 - CLen(T)) Div 2, Y, T, A, AH);
        If Foc Then
        Begin
          PutC(X, Y, #16, A);
          PutC(X + Ctl[I].W - 2, Y, #17, A);
        End;
        PutC(X + Ctl[I].W - 1, Y, #220, clBtnShadow);
        FillR(X + 1, Y + 1, X + Ctl[I].W - 1, Y + 1, #223, clBtnShadow);
      End;
    ckCheck, ckRadio :
      For K := 0 To Ctl[I].Count - 1 Do
      Begin
        If Ctl[I].Disabled Then A := (clCluster And $F0) Or $08
        Else If Foc And (K = Ctl[I].Top) Then A := clClusterSel
        Else A := clCluster;
        AH := clClusterHot;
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
    ckList :
      Begin
        N := NLItem;
        If Ctl[I].Value >= N Then Ctl[I].Value := MaxI(0, N - 1);
        If Ctl[I].Value < Ctl[I].Top Then Ctl[I].Top := Ctl[I].Value;
        If Ctl[I].Value >= Ctl[I].Top + Ctl[I].H Then Ctl[I].Top := Ctl[I].Value - Ctl[I].H + 1;
        FillR(X, Y, X + Ctl[I].W - 2, Y + Ctl[I].H - 1, ' ', clList);
        For R := 0 To Ctl[I].H - 1 Do
        Begin
          Idx := Ctl[I].Top + R;
          If Idx >= N Then Continue;
          A := clList;
          If Idx = Ctl[I].Value Then
          Begin
            If Foc Then A := clListFocus Else A := clListSel;
          End;
          FillR(X, Y + R, X + Ctl[I].W - 2, Y + R, ' ', A);
          PutS(X, Y + R, Copy(' ' + LItems[Idx], 1, Ctl[I].W - 1), A);
        End;
        VScroll(X + Ctl[I].W - 1, Y, Y + Ctl[I].H - 1, Ctl[I].Value, N, clScroll);
      End;
  End;
End;

Procedure DrawDlg;
Var K : LongInt;
Begin
  FillR(DX, DY, DX + DW - 1, DY + DH - 1, ' ', clDlg);
  Frame(DX, DY, DX + DW - 1, DY + DH - 1, clDlgFrame, True);
  FrameTitle(DX, DX + DW - 1, DY, DTitle, clDlgFrame);
  PutS(DX + 2, DY, '[', clDlgFrame); PutC(DX + 3, DY, #254, $7A); PutS(DX + 4, DY, ']', clDlgFrame);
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

Procedure ShowHelpInDlg; Forward;

Function DlgExec : LongInt;
Var E : TEvent; I, K, R, C, Old, N, Cmd, Idx : LongInt; Ch : Char; T : String; Done : Boolean;
Begin
  DlgExec := cmCancel;
  Done := False;
  Inc(InDlg);
  If Not CanFocus(DFocus) Then FocusNext(1);
  Repeat
    PeekScreen;
    If DlgHint <> '' Then MenuHint := DlgHint
    Else MenuHint := Acc('Tab Champ suivant   Entr^ee Accepter   ^Echap Annuler   Maj+F4 Coller');
    DrawStatus;
    DrawIndicator;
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
        kbEsc : Begin DlgExec := cmCancel; Done := True; End;
        kbTab : FocusNext(1);
        kbShTab : FocusNext(-1);
        kbF1 : ShowHelpInDlg;
        kbShF4 :
          If (I >= 0) And (Ctl[I].Kind = ckInput) And (NClip > 0) Then
          Begin
            { Maj+F4 : coller le dernier element du presse-papiers }
            T := Ctl[I].Text;
            If Ctl[I].SelAll Then Begin T := ''; Ctl[I].CurPos := 0; End;
            Insert(ClipK[NClip - 1], T, Ctl[I].CurPos + 1);
            Ctl[I].CurPos := Ctl[I].CurPos + Length(ClipK[NClip - 1]);
            Ctl[I].Text := Copy(T, 1, Ctl[I].MaxLen);
            Ctl[I].SelAll := False;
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
                      If Ctl[I].SelAll Then Begin T := ''; Ctl[I].CurPos := 0; End
                      Else If Ctl[I].CurPos > 0 Then
                      Begin
                        Delete(T, Ctl[I].CurPos, 1);
                        Dec(Ctl[I].CurPos);
                      End;
                      Ctl[I].SelAll := False;
                    End;
                  kbDel :
                    Begin
                      If Ctl[I].SelAll Then Begin T := ''; Ctl[I].CurPos := 0; End
                      Else Delete(T, Ctl[I].CurPos + 1, 1);
                      Ctl[I].SelAll := False;
                    End;
                  25 : Begin T := ''; Ctl[I].CurPos := 0; Ctl[I].SelAll := False; End;
                  kbDown : Begin DlgExec := cmInputChg; Done := True; End;
                Else
                  If (E.Key >= 32) And (E.Key < 256) Then
                  Begin
                    If Ctl[I].SelAll Then Begin T := ''; Ctl[I].CurPos := 0; End;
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
              If E.Key = 32 Then Begin DlgExec := Ctl[I].Cmd; Done := True; End
              Else If (E.Key > 32) And (E.Key < 256) Then
              Begin
                Cmd := HotKeyCtl(UpCase(Chr(E.Key)));
                If Cmd > 0 Then Begin DlgExec := Cmd; Done := True; End;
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
                  If Cmd > 0 Then Begin DlgExec := Cmd; Done := True; End;
                End;
              End;
            ckList :
              Begin
                Old := Ctl[I].Value;
                N := NLItem;
                Case E.Key Of
                  kbUp : Dec(Ctl[I].Value);
                  kbDown : Inc(Ctl[I].Value);
                  kbPgUp : Ctl[I].Value := Ctl[I].Value - Ctl[I].H;
                  kbPgDn : Ctl[I].Value := Ctl[I].Value + Ctl[I].H;
                  kbHome : Ctl[I].Value := 0;
                  kbEnd : Ctl[I].Value := N - 1;
                Else
                  If (E.Key > 32) And (E.Key < 256) And (N > 0) Then
                  Begin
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
                If (Ctl[I].Value <> Old) And Ctl[I].Notify Then Begin DlgExec := cmListSel; Done := True; End;
              End;
          End;
      End;
    End
    Else If E.What = evDown Then
    Begin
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
          ckLabel : If (R = 0) And CanFocus(Ctl[K].Link) Then SetFocus(Ctl[K].Link);
          ckInput :
            If R = 0 Then
            Begin
              DFocus := K;
              Ctl[K].SelAll := False;
              Ctl[K].CurPos := MinI(Length(Ctl[K].Text), MaxI(0, C - 1));
            End;
          ckButton : If R = 0 Then Begin DFocus := K; DlgExec := Ctl[K].Cmd; Done := True; End;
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
              If C = Ctl[K].W - 1 Then
              Begin
                If R = 0 Then Dec(Ctl[K].Value)
                Else If R = Ctl[K].H - 1 Then Inc(Ctl[K].Value)
                Else Ctl[K].Value := (R * NLItem) Div Ctl[K].H;
              End
              Else If Ctl[K].Top + R < NLItem Then Ctl[K].Value := Ctl[K].Top + R;
              If Ctl[K].Value >= NLItem Then Ctl[K].Value := NLItem - 1;
              If Ctl[K].Value < 0 Then Ctl[K].Value := 0;
              If E.Dbl And Ctl[K].Notify Then Begin DlgExec := cmListEnter; Done := True; End
              Else If (Ctl[K].Value <> Old) And Ctl[K].Notify Then Begin DlgExec := cmListSel; Done := True; End;
            End;
        End;
      End;
    End;
  Until Done;
  DlgHint := '';
  Dec(InDlg);
End;

{ lignes d'un texte coupe a W colonnes ('|' : nouvelle ligne) }
Var
  WrapL : Array[0..23] Of String[78];
  WrapN : LongInt;

Procedure WrapText(S : String; W : LongInt);
Var Cur, Wd : String; K : LongInt;
  Procedure Emit(T : String);
  Begin
    If WrapN < 24 Then
    Begin
      WrapL[WrapN] := T;
      Inc(WrapN);
    End;
  End;
Begin
  WrapN := 0;
  Cur := ''; Wd := '';
  S := S + ' ';
  For K := 1 To Length(S) Do
    If (S[K] = ' ') Or (S[K] = '|') Then
    Begin
      If Length(Cur) + Length(Wd) + 1 > W Then
      Begin
        Emit(Cur);
        Cur := Wd;
      End
      Else If Cur = '' Then Cur := Wd
      Else Cur := Cur + ' ' + Wd;
      Wd := '';
      If S[K] = '|' Then
      Begin
        Emit(Cur);
        Cur := '';
      End;
    End
    Else Wd := Wd + S[K];
  If Cur <> '' Then Emit(Cur);
End;

{ boite de message ; rend cmOK, cmYes, cmNo ou cmCancel }
Function MsgBox(Txt, Title : String; Btns : LongInt) : LongInt;
Var K, W, H, NB, BX, R : LongInt;
Begin
  If TestMode Then
  Begin
    Log('  [boite] ' + Title + ' : ' + Txt);
    If Btns = mbYesNo Then MsgBox := cmYes Else MsgBox := cmOK;
    Exit;
  End;
  WrapText(Txt, 56);
  W := 24;
  For K := 0 To WrapN - 1 Do W := MaxI(W, Length(WrapL[K]) + 6);
  W := MaxI(W, 30);
  H := WrapN + 6;
  DlgPush;
  DlgBegin(W, H, Title, 'AIDE');
  For K := 0 To WrapN - 1 Do Dummy := AddCtl(ckStatic, 3, 2 + K, Length(WrapL[K]), 1, WrapL[K]);
  If Btns = mbOK Then NB := 1 Else NB := 2;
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
  End;
  MsgBox := DlgExec;
  DlgEnd;
  DlgPop;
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
  DlgBegin(52, 9, Title, HelpId);
  I := AddInputL(3, 2, 46, Lbl, S, MaxLen);
  Dummy := AddButton(11, 5, 12, '  ~O~K  ', cmOK, True);
  Dummy := AddButton(27, 5, 12, '~A~nnuler', cmCancel, False);
  SetFocus(I);
  If DlgExec = cmOK Then
  Begin
    S := Ctl[I].Text;
    InputBox := True;
  End;
  DlgEnd;
  DlgPop;
End;

{ ---------------------------------------------- boite de fichiers }

Var
  LKind : Array[0..MaxLItem - 1] Of Byte;    { 0 fichier, 1 repertoire, 2 unite }
  DlgDir : String;

Procedure LSort(A, B : LongInt);
Var I, J : LongInt; T : String; K : Byte;
Begin
  For I := A + 1 To B Do
  Begin
    T := LItems[I]; K := LKind[I];
    J := I - 1;
    While (J >= A) And (LItems[J] > T) Do
    Begin
      LItems[J + 1] := LItems[J]; LKind[J + 1] := LKind[J];
      Dec(J);
    End;
    LItems[J + 1] := T; LKind[J + 1] := K;
  End;
End;

Procedure ReadDir(Dir, Mask : String);
Var SR : SearchRec; F0 : LongInt; C : Char;
Begin
  NLItem := 0;
  Dir := AddSlash(Dir);
  FindFirst(Dir + '*.*', AnyFile, SR);
  While (DosError = 0) And (NLItem < MaxLItem - 30) Do
  Begin
    If ((SR.Attr And (Directory Or VolumeID)) = 0) And WildMatch(Mask, SR.Name) Then
    Begin
      LItems[NLItem] := UpStr(SR.Name); LKind[NLItem] := 0;
      Inc(NLItem);
    End;
    FindNext(SR);
  End;
  LSort(0, NLItem - 1);
  F0 := NLItem;
  If Length(Dir) > 3 Then
  Begin
    LItems[NLItem] := '..\'; LKind[NLItem] := 1;
    Inc(NLItem);
  End;
  FindFirst(Dir + '*.*', Directory, SR);
  While (DosError = 0) And (NLItem < MaxLItem - 10) Do
  Begin
    If ((SR.Attr And Directory) <> 0) And (SR.Name <> '.') And (SR.Name <> '..') Then
    Begin
      LItems[NLItem] := UpStr(SR.Name) + '\'; LKind[NLItem] := 1;
      Inc(NLItem);
    End;
    FindNext(SR);
  End;
  LSort(F0 + 1, NLItem - 1);
  For C := 'A' To 'H' Do
  Begin
    FindFirst(C + ':\*.*', AnyFile, SR);
    If (DosError = 0) Or (DosError = 18) Then
    Begin
      LItems[NLItem] := C + ':\'; LKind[NLItem] := 2;
      Inc(NLItem);
    End;
  End;
End;

{ boite d'ouverture : Name recoit le chemin complet ; faux si annule }
Function FileDialog(Title, Mask : String; Var Name : String; HelpId : String) : Boolean;
Var IName, IList, Cmd, K : LongInt; S, Msk : String; Done : Boolean;
Begin
  FileDialog := False;
  If TestMode Then Exit;
  If DlgDir = '' Then DlgDir := AddSlash(CurDir);
  Msk := Mask;
  If Name <> '' Then
  Begin
    If DirOf(Name) <> '' Then DlgDir := AddSlash(DirOf(FullPath(Name)));
    S := NameOf(Name);
  End
  Else S := Msk;
  ReadDir(DlgDir, Msk);
  DlgPush;
  DlgBegin(56, 19, Title, HelpId);
  IName := AddInputL(3, 2, 36, '~N~om', S, 79);
  IList := AddList(3, 5, 36, 10, True);
  Dummy := AddLabel(3, 4, '~F~ichiers', IList);
  Dummy := AddButton(42, 3, 11, '  ~O~K  ', cmOK, True);
  Dummy := AddButton(42, 6, 11, '~A~nnuler', cmCancel, False);
  Dummy := AddStatic(3, 16, Copy(DlgDir, 1, 50));
  SetFocus(IName);
  Done := False;
  Repeat
    Ctl[NCtl - 1].Text := Copy(DlgDir, 1, 50);
    Ctl[NCtl - 1].W := Length(Ctl[NCtl - 1].Text);
    Cmd := DlgExec;
    Case Cmd Of
      cmCancel : Done := True;
      cmListSel :
        If (Ctl[IList].Value < NLItem) And (LKind[Ctl[IList].Value] = 0) Then
        Begin
          Ctl[IName].Text := LItems[Ctl[IList].Value];
          Ctl[IName].CurPos := Length(Ctl[IName].Text);
        End;
      cmListEnter, cmOK :
        Begin
          If (Cmd = cmListEnter) And (Ctl[IList].Value < NLItem) Then
          Begin
            K := Ctl[IList].Value;
            If LKind[K] = 2 Then S := LItems[K]
            Else If LItems[K] = '..\' Then
            Begin
              S := Copy(DlgDir, 1, Length(DlgDir) - 1);
              S := DirOf(S);
            End
            Else If LKind[K] = 1 Then S := DlgDir + LItems[K]
            Else S := DlgDir + LItems[K];
          End
          Else
          Begin
            S := Trim(Ctl[IName].Text);
            If (S <> '') And (Pos(':', S) = 0) And (S[1] <> '\') Then S := DlgDir + S;
          End;
          If S = '' Then Continue;
          If (Pos('*', S) > 0) Or (Pos('?', S) > 0) Then
          Begin
            Msk := NameOf(S);
            If DirOf(S) <> '' Then DlgDir := AddSlash(DirOf(S));
            ReadDir(DlgDir, Msk);
            Ctl[IList].Value := 0; Ctl[IList].Top := 0;
            Ctl[IName].Text := Msk;
          End
          Else If (S[Length(S)] = '\') Or (S[Length(S)] = ':') Then
          Begin
            DlgDir := AddSlash(S);
            ReadDir(DlgDir, Msk);
            Ctl[IList].Value := 0; Ctl[IList].Top := 0;
            Ctl[IName].Text := Msk;
          End
          Else
          Begin
            Name := FullPath(S);
            FileDialog := True;
            DlgDir := AddSlash(DirOf(Name));
            Done := True;
          End;
        End;
    End;
  Until Done;
  DlgEnd;
  DlgPop;
End;

{ ==================================================================== }
{ Partie 8 - Desassembleur x86                                         }
{ ==================================================================== }
{ Desassembleur x86 32 bits en syntaxe Intel, repris d'OS2-Zero Debugger
  (APPS/OS2DBG.PAS). Le texte produit porte des codes de genre (Chr(1)
  instruction, Chr(2) registre, Chr(3) nombre, Chr(4) symbole, Chr(5)
  ponctuation, Chr(6) mot-cle), retires par PlainText pour l'affichage
  en mode texte. }

{ Le texte produit est colore : chaque morceau commence par un code    }
{ de couleur (Chr(1) instruction, Chr(2) registre, Chr(3) nombre,      }
{ Chr(4) symbole, Chr(5) ponctuation, Chr(6) mot-cle : ptr, prefixe). }

Const
  KMnem = 1; KReg = 2; KNum = 3; KSym = 4; KPun = 5; KKey = 6;
  R32 : Array[0..7] Of String[3] = ('eax', 'ecx', 'edx', 'ebx', 'esp', 'ebp', 'esi', 'edi');
  R16 : Array[0..7] Of String[3] = ('ax', 'cx', 'dx', 'bx', 'sp', 'bp', 'si', 'di');
  R8 : Array[0..7] Of String[3] = ('al', 'cl', 'dl', 'bl', 'ah', 'ch', 'dh', 'bh');
  RSeg : Array[0..7] Of String[3] = ('es', 'cs', 'ss', 'ds', 'fs', 'gs', '?', '?');
  Grp1 : Array[0..7] Of String[4] = ('add', 'or', 'adc', 'sbb', 'and', 'sub', 'xor', 'cmp');
  Grp2 : Array[0..7] Of String[4] = ('rol', 'ror', 'rcl', 'rcr', 'shl', 'shr', 'sal', 'sar');
  Grp3 : Array[0..7] Of String[4] = ('test', 'test', 'not', 'neg', 'mul', 'imul', 'div', 'idiv');
  CC : Array[0..15] Of String[3] = ('o', 'no', 'b', 'nb', 'z', 'nz', 'be', 'a', 's', 'ns', 'p', 'np', 'l', 'nl', 'le', 'g');

Var
  DBuf : Array[0..31] Of Byte;      { octets de l'instruction }
  DPos : LongInt;                   { prochain octet de DBuf }
  DAddr : LongInt;                  { adresse de l'instruction }
  DText : String;                   { texte colore }
  DTarget : LongInt;                { destination d'un saut ou d'un appel (-1) }
  DIsCall, DOps16, DBad : Boolean;
  DSeg : LongInt;                   { prefixe de segment (-1) }
  DRep : LongInt;                   { F2h, F3h ou 0 }

{ nombre : decimal sous 10, sinon hexadecimal (0 devant une lettre) suivi de h }
Function NumStr(V : LongInt) : String;
Var S : String;
Begin
  If (V >= 0) And (V < 10) Then
  Begin
    NumStr := Chr(48 + V);
    Exit;
  End;
  S := HexDig(V, 8);
  While (Length(S) > 1) And (S[1] = '0') Do Delete(S, 1, 1);
  If S[1] >= 'A' Then S := '0' + S;
  NumStr := S + 'h';
End;

Procedure Em(K : LongInt; S : String);
Begin
  DText := DText + Chr(K) + S;
End;

Function Fb : LongInt;
Begin
  Fb := DBuf[DPos];
  Inc(DPos);
End;

Function Fw : LongInt;
Begin
  Fw := DBuf[DPos] Or (DBuf[DPos + 1] Shl 8);
  Inc(DPos, 2);
End;

Function Fd : LongInt;
Begin
  Fd := DBuf[DPos] Or (DBuf[DPos + 1] Shl 8) Or (DBuf[DPos + 2] Shl 16) Or (DBuf[DPos + 3] Shl 24);
  Inc(DPos, 4);
End;

Function Sx8(V : LongInt) : LongInt;
Begin
  If V >= $80 Then V := V - $100;
  Sx8 := V;
End;

Function Sx16(V : LongInt) : LongInt;
Begin
  If V >= $8000 Then V := V - $10000;
  Sx16 := V;
End;

{ symbole d'une adresse (defini plus loin par le debogueur) }
Function SymOf(A : LongInt) : String; Forward;

Procedure EmAddr(A : LongInt);
Var S : String;
Begin
  S := SymOf(A);
  If S <> '' Then Em(KSym, S) Else Em(KNum, HexDig(A, 8) + 'h');
End;

Procedure EmMnem(S : String);
Begin
  If DRep = $F3 Then Em(KKey, 'rep ')
  Else If DRep = $F2 Then Em(KKey, 'repne ');
  DRep := 0;
  Em(KMnem, S);
  Em(KPun, ' ');
End;

Procedure EmReg(Size, R : LongInt);
Begin
  Case Size Of
    1 : Em(KReg, R8[R And 7]);
    2 : Em(KReg, R16[R And 7]);
  Else
    Em(KReg, R32[R And 7]);
  End;
End;

Procedure EmImm(V : LongInt);
Var S : String;
Begin
  S := '';
  If (V >= $400000) Or (V < -$10000) Then S := SymOf(V);
  If S <> '' Then
  Begin
    Em(KKey, 'offset ');
    Em(KSym, S);
  End
  Else Em(KNum, NumStr(V));
End;

Procedure Comma;
Begin
  Em(KPun, ',');
End;

{ operande memoire ou registre du ModR/M (Size : 0 sans taille, 1, 2, 4,
  6 fword, 8 qword, 10 tbyte) }
Procedure EmRM(Md, Rm, Size : LongInt);
Var Sib, Base, Idx, Sc, Disp : LongInt; HasBase, HasIdx, First : Boolean; S : String;
Begin
  If Md = 3 Then
  Begin
    EmReg(Size, Rm);
    Exit;
  End;
  Case Size Of
    1 : Em(KKey, 'byte ptr ');
    2 : Em(KKey, 'word ptr ');
    4 : Em(KKey, 'dword ptr ');
    6 : Em(KKey, 'fword ptr ');
    8 : Em(KKey, 'qword ptr ');
    10 : Em(KKey, 'tbyte ptr ');
  End;
  If DSeg >= 0 Then
  Begin
    Em(KReg, RSeg[DSeg]);
    Em(KPun, ':');
  End;
  HasBase := True; HasIdx := False; Base := Rm; Idx := 0; Sc := 0; Disp := 0;
  If Rm = 4 Then
  Begin
    Sib := Fb;
    Sc := Sib Shr 6; Idx := (Sib Shr 3) And 7; Base := Sib And 7;
    HasIdx := Idx <> 4;
    If (Base = 5) And (Md = 0) Then
    Begin
      HasBase := False;
      Disp := Fd;
    End;
  End
  Else If (Rm = 5) And (Md = 0) Then
  Begin
    HasBase := False;
    Disp := Fd;
    Em(KPun, '[');
    S := SymOf(Disp);
    If S <> '' Then Em(KSym, S) Else Em(KNum, HexDig(Disp, 8) + 'h');
    Em(KPun, ']');
    Exit;
  End;
  If Md = 1 Then Disp := Sx8(Fb)
  Else If Md = 2 Then Disp := Fd;
  Em(KPun, '[');
  First := True;
  If HasBase Then
  Begin
    Em(KReg, R32[Base]);
    First := False;
  End;
  If HasIdx Then
  Begin
    If Not First Then Em(KPun, '+');
    Em(KReg, R32[Idx]);
    If Sc > 0 Then
    Begin
      Em(KPun, '*');
      Em(KNum, Chr(48 + (1 Shl Sc)));
    End;
    First := False;
  End;
  If First Then
  Begin
    S := SymOf(Disp);
    If S <> '' Then Em(KSym, S) Else Em(KNum, HexDig(Disp, 8) + 'h');
  End
  Else If Disp < 0 Then
  Begin
    Em(KPun, '-');
    Em(KNum, NumStr(-Disp));
  End
  Else If Disp > 0 Then
  Begin
    Em(KPun, '+');
    S := '';
    If Disp >= $400000 Then S := SymOf(Disp);
    If S <> '' Then Em(KSym, S) Else Em(KNum, NumStr(Disp));
  End;
  Em(KPun, ']');
End;

Procedure EmRel(Rel : LongInt);
Begin
  DTarget := DAddr + DPos + Rel;
  EmAddr(DTarget);
End;

{ instructions du coprocesseur (D8h a DFh) }
Procedure DisFpu(Op : LongInt);
Const
  MD8 : Array[0..7] Of String[5] = ('fadd', 'fmul', 'fcom', 'fcomp', 'fsub', 'fsubr', 'fdiv', 'fdivr');
  MDA : Array[0..7] Of String[6] = ('fiadd', 'fimul', 'ficom', 'ficomp', 'fisub', 'fisubr', 'fidiv', 'fidivr');
  D9R : Array[0..31] Of String[7] = ('fchs', 'fabs', '?', '?', 'ftst', 'fxam', '?', '?',
    'fld1', 'fldl2t', 'fldl2e', 'fldpi', 'fldlg2', 'fldln2', 'fldz', '?',
    'f2xm1', 'fyl2x', 'fptan', 'fpatan', 'fxtract', 'fprem1', 'fdecstp', 'fincstp',
    'fprem', 'fyl2xp1', 'fsqrt', 'fsincos', 'frndint', 'fscale', 'fsin', 'fcos');
Var M, Md, R, Rm : LongInt; S : String;
Begin
  M := Fb; Md := M Shr 6; R := (M Shr 3) And 7; Rm := M And 7;
  If Md <> 3 Then
  Begin
    Case Op Of
      $D8 : Begin EmMnem(MD8[R]); EmRM(Md, Rm, 4); End;
      $DC : Begin EmMnem(MD8[R]); EmRM(Md, Rm, 8); End;
      $DA : Begin EmMnem(MDA[R]); EmRM(Md, Rm, 4); End;
      $DE : Begin EmMnem(MDA[R]); EmRM(Md, Rm, 2); End;
      $D9 :
        Case R Of
          0 : Begin EmMnem('fld'); EmRM(Md, Rm, 4); End;
          2 : Begin EmMnem('fst'); EmRM(Md, Rm, 4); End;
          3 : Begin EmMnem('fstp'); EmRM(Md, Rm, 4); End;
          4 : Begin EmMnem('fldenv'); EmRM(Md, Rm, 0); End;
          5 : Begin EmMnem('fldcw'); EmRM(Md, Rm, 2); End;
          6 : Begin EmMnem('fnstenv'); EmRM(Md, Rm, 0); End;
          7 : Begin EmMnem('fnstcw'); EmRM(Md, Rm, 2); End;
        Else Begin EmMnem('(bad)'); EmRM(Md, Rm, 0); End;
        End;
      $DB :
        Case R Of
          0 : Begin EmMnem('fild'); EmRM(Md, Rm, 4); End;
          1 : Begin EmMnem('fisttp'); EmRM(Md, Rm, 4); End;
          2 : Begin EmMnem('fist'); EmRM(Md, Rm, 4); End;
          3 : Begin EmMnem('fistp'); EmRM(Md, Rm, 4); End;
          5 : Begin EmMnem('fld'); EmRM(Md, Rm, 10); End;
          7 : Begin EmMnem('fstp'); EmRM(Md, Rm, 10); End;
        Else Begin EmMnem('(bad)'); EmRM(Md, Rm, 0); End;
        End;
      $DD :
        Case R Of
          0 : Begin EmMnem('fld'); EmRM(Md, Rm, 8); End;
          1 : Begin EmMnem('fisttp'); EmRM(Md, Rm, 8); End;
          2 : Begin EmMnem('fst'); EmRM(Md, Rm, 8); End;
          3 : Begin EmMnem('fstp'); EmRM(Md, Rm, 8); End;
          4 : Begin EmMnem('frstor'); EmRM(Md, Rm, 0); End;
          6 : Begin EmMnem('fnsave'); EmRM(Md, Rm, 0); End;
          7 : Begin EmMnem('fnstsw'); EmRM(Md, Rm, 2); End;
        Else Begin EmMnem('(bad)'); EmRM(Md, Rm, 0); End;
        End;
      $DF :
        Case R Of
          0 : Begin EmMnem('fild'); EmRM(Md, Rm, 2); End;
          1 : Begin EmMnem('fisttp'); EmRM(Md, Rm, 2); End;
          2 : Begin EmMnem('fist'); EmRM(Md, Rm, 2); End;
          3 : Begin EmMnem('fistp'); EmRM(Md, Rm, 2); End;
          4 : Begin EmMnem('fbld'); EmRM(Md, Rm, 10); End;
          5 : Begin EmMnem('fild'); EmRM(Md, Rm, 8); End;
          6 : Begin EmMnem('fbstp'); EmRM(Md, Rm, 10); End;
          7 : Begin EmMnem('fistp'); EmRM(Md, Rm, 8); End;
        End;
    End;
    Exit;
  End;
  { formes registre : st, st(i) }
  S := 'st(' + Chr(48 + Rm) + ')';
  Case Op Of
    $D8 : Begin EmMnem(MD8[R]); Em(KReg, 'st'); Comma; Em(KReg, S); End;
    $DC :
      Begin
        Case R Of
          4 : EmMnem('fsubr');
          5 : EmMnem('fsub');
          6 : EmMnem('fdivr');
          7 : EmMnem('fdiv');
        Else EmMnem(MD8[R]);
        End;
        Em(KReg, S); Comma; Em(KReg, 'st');
      End;
    $DE :
      If M = $D9 Then EmMnem('fcompp')
      Else
      Begin
        Case R Of
          0 : EmMnem('faddp');
          1 : EmMnem('fmulp');
          4 : EmMnem('fsubrp');
          5 : EmMnem('fsubp');
          6 : EmMnem('fdivrp');
          7 : EmMnem('fdivp');
        Else EmMnem(MD8[R] + 'p');
        End;
        Em(KReg, S); Comma; Em(KReg, 'st');
      End;
    $D9 :
      If R = 0 Then Begin EmMnem('fld'); Em(KReg, S); End
      Else If R = 1 Then Begin EmMnem('fxch'); Em(KReg, S); End
      Else If M = $D0 Then EmMnem('fnop')
      Else If M >= $E0 Then EmMnem(D9R[M - $E0])
      Else EmMnem('(bad)');
    $DA :
      If M = $E9 Then EmMnem('fucompp')
      Else Begin EmMnem('fcmov'); Em(KReg, 'st'); Comma; Em(KReg, S); End;
    $DB :
      If M = $E2 Then EmMnem('fnclex')
      Else If M = $E3 Then EmMnem('fninit')
      Else If R = 5 Then Begin EmMnem('fucomi'); Em(KReg, 'st'); Comma; Em(KReg, S); End
      Else If R = 6 Then Begin EmMnem('fcomi'); Em(KReg, 'st'); Comma; Em(KReg, S); End
      Else Begin EmMnem('fcmovn'); Em(KReg, 'st'); Comma; Em(KReg, S); End;
    $DD :
      Case R Of
        0 : Begin EmMnem('ffree'); Em(KReg, S); End;
        2 : Begin EmMnem('fst'); Em(KReg, S); End;
        3 : Begin EmMnem('fstp'); Em(KReg, S); End;
        4 : Begin EmMnem('fucom'); Em(KReg, S); End;
        5 : Begin EmMnem('fucomp'); Em(KReg, S); End;
      Else EmMnem('(bad)');
      End;
    $DF :
      If M = $E0 Then Begin EmMnem('fnstsw'); Em(KReg, 'ax'); End
      Else If R = 5 Then Begin EmMnem('fucomip'); Em(KReg, 'st'); Comma; Em(KReg, S); End
      Else If R = 6 Then Begin EmMnem('fcomip'); Em(KReg, 'st'); Comma; Em(KReg, S); End
      Else EmMnem('(bad)');
  End;
End;

{ instructions a deux octets (0Fh xx) }
Procedure Dis0F;
Var Op, M, Md, R, Rm, Sz : LongInt;
  Procedure ModRM;
  Begin
    M := Fb; Md := M Shr 6; R := (M Shr 3) And 7; Rm := M And 7;
  End;
Begin
  Op := Fb;
  If DOps16 Then Sz := 2 Else Sz := 4;
  Case Op Of
    $80..$8F :
      Begin
        EmMnem('j' + CC[Op - $80]);
        EmRel(Fd);
      End;
    $90..$9F :
      Begin
        ModRM;
        EmMnem('set' + CC[Op - $90]);
        EmRM(Md, Rm, 1);
      End;
    $40..$4F :
      Begin
        ModRM;
        EmMnem('cmov' + CC[Op - $40]);
        EmReg(Sz, R); Comma; EmRM(Md, Rm, Sz);
      End;
    $B6, $B7, $BE, $BF :
      Begin
        ModRM;
        If Op < $BE Then EmMnem('movzx') Else EmMnem('movsx');
        EmReg(Sz, R); Comma;
        If (Op And 1) = 0 Then EmRM(Md, Rm, 1) Else EmRM(Md, Rm, 2);
      End;
    $AF : Begin ModRM; EmMnem('imul'); EmReg(Sz, R); Comma; EmRM(Md, Rm, Sz); End;
    $A3, $AB, $B3, $BB :
      Begin
        ModRM;
        Case Op Of
          $A3 : EmMnem('bt');
          $AB : EmMnem('bts');
          $B3 : EmMnem('btr');
        Else EmMnem('btc');
        End;
        EmRM(Md, Rm, Sz); Comma; EmReg(Sz, R);
      End;
    $BA :
      Begin
        ModRM;
        Case R Of
          4 : EmMnem('bt');
          5 : EmMnem('bts');
          6 : EmMnem('btr');
        Else EmMnem('btc');
        End;
        EmRM(Md, Rm, Sz); Comma; EmImm(Fb);
      End;
    $BC, $BD :
      Begin
        ModRM;
        If Op = $BC Then EmMnem('bsf') Else EmMnem('bsr');
        EmReg(Sz, R); Comma; EmRM(Md, Rm, Sz);
      End;
    $A4, $A5, $AC, $AD :
      Begin
        ModRM;
        If Op < $AC Then EmMnem('shld') Else EmMnem('shrd');
        EmRM(Md, Rm, Sz); Comma; EmReg(Sz, R); Comma;
        If (Op And 1) = 0 Then EmImm(Fb) Else Em(KReg, 'cl');
      End;
    $B0, $B1 : Begin ModRM; EmMnem('cmpxchg'); If Op = $B0 Then Sz := 1; EmRM(Md, Rm, Sz); Comma; EmReg(Sz, R); End;
    $C0, $C1 : Begin ModRM; EmMnem('xadd'); If Op = $C0 Then Sz := 1; EmRM(Md, Rm, Sz); Comma; EmReg(Sz, R); End;
    $C8..$CF : Begin EmMnem('bswap'); EmReg(4, Op - $C8); End;
    $A0 : Begin EmMnem('push'); Em(KReg, 'fs'); End;
    $A1 : Begin EmMnem('pop'); Em(KReg, 'fs'); End;
    $A8 : Begin EmMnem('push'); Em(KReg, 'gs'); End;
    $A9 : Begin EmMnem('pop'); Em(KReg, 'gs'); End;
    $A2 : EmMnem('cpuid');
    $31 : EmMnem('rdtsc');
    $06 : EmMnem('clts');
    $08 : EmMnem('invd');
    $09 : EmMnem('wbinvd');
    $0B : EmMnem('ud2');
    $20, $22 :
      Begin
        ModRM;
        EmMnem('mov');
        If Op = $20 Then Begin EmReg(4, Rm); Comma; Em(KReg, 'cr' + Chr(48 + R)); End
        Else Begin Em(KReg, 'cr' + Chr(48 + R)); Comma; EmReg(4, Rm); End;
      End;
    $00 :
      Begin
        ModRM;
        Case R Of
          0 : EmMnem('sldt');
          1 : EmMnem('str');
          2 : EmMnem('lldt');
          3 : EmMnem('ltr');
          4 : EmMnem('verr');
          5 : EmMnem('verw');
        Else EmMnem('(bad)');
        End;
        EmRM(Md, Rm, 2);
      End;
    $01 :
      Begin
        ModRM;
        Case R Of
          0 : EmMnem('sgdt');
          1 : EmMnem('sidt');
          2 : EmMnem('lgdt');
          3 : EmMnem('lidt');
          4 : EmMnem('smsw');
          6 : EmMnem('lmsw');
          7 : EmMnem('invlpg');
        Else EmMnem('(bad)');
        End;
        If (R = 4) Or (R = 6) Then EmRM(Md, Rm, 2) Else EmRM(Md, Rm, 0);
      End;
  Else
    Begin
      Em(KMnem, 'db');
      Em(KPun, ' ');
      Em(KNum, '0Fh');
      Comma;
      Em(KNum, HexDig(Op, 2) + 'h');
      DBad := True;
    End;
  End;
End;

{ desassembler l'instruction de DBuf (adresse A) ; rend sa longueur }
Function Disasm(A : LongInt) : LongInt;
Var Op, M, Md, R, Rm, Sz, V, N : LongInt; Done : Boolean;
  Procedure ModRM;
  Begin
    M := Fb; Md := M Shr 6; R := (M Shr 3) And 7; Rm := M And 7;
  End;
  Procedure ImmV;
  Begin
    If DOps16 Then EmImm(Fw) Else EmImm(Fd);
  End;
Begin
  DAddr := A; DPos := 0; DText := ''; DTarget := -1; DIsCall := False; DOps16 := False; DBad := False;
  DSeg := -1; DRep := 0;
  { prefixes }
  Done := False; N := 0;
  Repeat
    Op := DBuf[DPos];
    Case Op Of
      $66 : Begin DOps16 := True; Inc(DPos); End;
      $67 : Inc(DPos);
      $F2, $F3 : Begin DRep := Op; Inc(DPos); End;
      $F0 : Begin Em(KKey, 'lock '); Inc(DPos); End;
      $26 : Begin DSeg := 0; Inc(DPos); End;
      $2E : Begin DSeg := 1; Inc(DPos); End;
      $36 : Begin DSeg := 2; Inc(DPos); End;
      $3E : Begin DSeg := 3; Inc(DPos); End;
      $64 : Begin DSeg := 4; Inc(DPos); End;
      $65 : Begin DSeg := 5; Inc(DPos); End;
    Else Done := True;
    End;
    Inc(N);
  Until Done Or (N > 6);
  If DOps16 Then Sz := 2 Else Sz := 4;
  Op := Fb;
  Case Op Of
    $00..$3F :
      If (Op And 7) <= 5 Then
      Begin
        EmMnem(Grp1[Op Shr 3]);
        Case Op And 7 Of
          0 : Begin ModRM; EmRM(Md, Rm, 1); Comma; EmReg(1, R); End;
          1 : Begin ModRM; EmRM(Md, Rm, Sz); Comma; EmReg(Sz, R); End;
          2 : Begin ModRM; EmReg(1, R); Comma; EmRM(Md, Rm, 1); End;
          3 : Begin ModRM; EmReg(Sz, R); Comma; EmRM(Md, Rm, Sz); End;
          4 : Begin Em(KReg, 'al'); Comma; EmImm(Fb); End;
          5 : Begin EmReg(Sz, 0); Comma; ImmV; End;
        End;
      End
      Else
        Case Op Of
          $06, $0E, $16, $1E : Begin EmMnem('push'); Em(KReg, RSeg[Op Shr 3]); End;
          $07, $17, $1F : Begin EmMnem('pop'); Em(KReg, RSeg[Op Shr 3]); End;
          $27 : EmMnem('daa');
          $2F : EmMnem('das');
          $37 : EmMnem('aaa');
          $3F : EmMnem('aas');
          $0F : Dis0F;
        Else Begin EmMnem('(bad)'); DBad := True; End;
        End;
    $40..$47 : Begin EmMnem('inc'); EmReg(Sz, Op - $40); End;
    $48..$4F : Begin EmMnem('dec'); EmReg(Sz, Op - $48); End;
    $50..$57 : Begin EmMnem('push'); EmReg(Sz, Op - $50); End;
    $58..$5F : Begin EmMnem('pop'); EmReg(Sz, Op - $58); End;
    $60 : If DOps16 Then EmMnem('pusha') Else EmMnem('pushad');
    $61 : If DOps16 Then EmMnem('popa') Else EmMnem('popad');
    $62 : Begin ModRM; EmMnem('bound'); EmReg(Sz, R); Comma; EmRM(Md, Rm, Sz * 2); End;
    $63 : Begin ModRM; EmMnem('arpl'); EmRM(Md, Rm, 2); Comma; EmReg(2, R); End;
    $68 : Begin EmMnem('push'); If DOps16 Then EmImm(Fw) Else Begin V := Fd; If SymOf(V) <> '' Then EmAddr(V) Else EmImm(V); End; End;
    $6A : Begin EmMnem('push'); EmImm(Sx8(Fb) And $FFFFFFFF); End;
    $69 : Begin ModRM; EmMnem('imul'); EmReg(Sz, R); Comma; EmRM(Md, Rm, Sz); Comma; ImmV; End;
    $6B : Begin ModRM; EmMnem('imul'); EmReg(Sz, R); Comma; EmRM(Md, Rm, Sz); Comma; EmImm(Sx8(Fb)); End;
    $6C : EmMnem('insb');
    $6D : If DOps16 Then EmMnem('insw') Else EmMnem('insd');
    $6E : EmMnem('outsb');
    $6F : If DOps16 Then EmMnem('outsw') Else EmMnem('outsd');
    $70..$7F : Begin EmMnem('j' + CC[Op - $70]); EmRel(Sx8(Fb)); End;
    $80, $82 : Begin ModRM; EmMnem(Grp1[R]); EmRM(Md, Rm, 1); Comma; EmImm(Fb); End;
    $81 : Begin ModRM; EmMnem(Grp1[R]); EmRM(Md, Rm, Sz); Comma; ImmV; End;
    $83 :
      Begin
        ModRM; EmMnem(Grp1[R]); EmRM(Md, Rm, Sz); Comma;
        V := Sx8(Fb);
        If V < 0 Then Begin Em(KPun, '-'); EmImm(-V); End Else EmImm(V);
      End;
    $84 : Begin ModRM; EmMnem('test'); EmRM(Md, Rm, 1); Comma; EmReg(1, R); End;
    $85 : Begin ModRM; EmMnem('test'); EmRM(Md, Rm, Sz); Comma; EmReg(Sz, R); End;
    $86 : Begin ModRM; EmMnem('xchg'); EmRM(Md, Rm, 1); Comma; EmReg(1, R); End;
    $87 : Begin ModRM; EmMnem('xchg'); EmRM(Md, Rm, Sz); Comma; EmReg(Sz, R); End;
    $88 : Begin ModRM; EmMnem('mov'); EmRM(Md, Rm, 1); Comma; EmReg(1, R); End;
    $89 : Begin ModRM; EmMnem('mov'); EmRM(Md, Rm, Sz); Comma; EmReg(Sz, R); End;
    $8A : Begin ModRM; EmMnem('mov'); EmReg(1, R); Comma; EmRM(Md, Rm, 1); End;
    $8B : Begin ModRM; EmMnem('mov'); EmReg(Sz, R); Comma; EmRM(Md, Rm, Sz); End;
    $8C : Begin ModRM; EmMnem('mov'); EmRM(Md, Rm, 2); Comma; Em(KReg, RSeg[R]); End;
    $8D : Begin ModRM; EmMnem('lea'); EmReg(Sz, R); Comma; EmRM(Md, Rm, 0); End;
    $8E : Begin ModRM; EmMnem('mov'); Em(KReg, RSeg[R]); Comma; EmRM(Md, Rm, 2); End;
    $8F : Begin ModRM; EmMnem('pop'); EmRM(Md, Rm, Sz); End;
    $90 : If DRep = $F3 Then Begin DRep := 0; EmMnem('pause'); End Else EmMnem('nop');
    $91..$97 : Begin EmMnem('xchg'); EmReg(Sz, 0); Comma; EmReg(Sz, Op - $90); End;
    $98 : If DOps16 Then EmMnem('cbw') Else EmMnem('cwde');
    $99 : If DOps16 Then EmMnem('cwd') Else EmMnem('cdq');
    $9A : Begin EmMnem('call'); Em(KKey, 'far '); V := Fd; Em(KNum, HexDig(Fw, 4)); Em(KPun, ':'); Em(KNum, HexDig(V, 8)); DIsCall := True; End;
    $9B : EmMnem('wait');
    $9C : If DOps16 Then EmMnem('pushf') Else EmMnem('pushfd');
    $9D : If DOps16 Then EmMnem('popf') Else EmMnem('popfd');
    $9E : EmMnem('sahf');
    $9F : EmMnem('lahf');
    $A0..$A3 :
      Begin
        EmMnem('mov'); V := Fd;
        If Op = $A0 Then Begin Em(KReg, 'al'); Comma; End
        Else If Op = $A1 Then Begin EmReg(Sz, 0); Comma; End;
        If Odd(Op) Then Begin If DOps16 Then Em(KKey, 'word ptr ') Else Em(KKey, 'dword ptr '); End
        Else Em(KKey, 'byte ptr ');
        Em(KPun, '['); EmAddr(V); Em(KPun, ']');
        If Op = $A2 Then Begin Comma; Em(KReg, 'al'); End
        Else If Op = $A3 Then Begin Comma; EmReg(Sz, 0); End;
      End;
    $A4 : EmMnem('movsb');
    $A5 : If DOps16 Then EmMnem('movsw') Else EmMnem('movsd');
    $A6 : EmMnem('cmpsb');
    $A7 : If DOps16 Then EmMnem('cmpsw') Else EmMnem('cmpsd');
    $A8 : Begin EmMnem('test'); Em(KReg, 'al'); Comma; EmImm(Fb); End;
    $A9 : Begin EmMnem('test'); EmReg(Sz, 0); Comma; ImmV; End;
    $AA : EmMnem('stosb');
    $AB : If DOps16 Then EmMnem('stosw') Else EmMnem('stosd');
    $AC : EmMnem('lodsb');
    $AD : If DOps16 Then EmMnem('lodsw') Else EmMnem('lodsd');
    $AE : EmMnem('scasb');
    $AF : If DOps16 Then EmMnem('scasw') Else EmMnem('scasd');
    $B0..$B7 : Begin EmMnem('mov'); EmReg(1, Op - $B0); Comma; EmImm(Fb); End;
    $B8..$BF :
      Begin
        EmMnem('mov'); EmReg(Sz, Op - $B8); Comma;
        If DOps16 Then EmImm(Fw)
        Else
        Begin
          V := Fd;
          If (V >= $400000) And (SymOf(V) <> '') Then EmAddr(V) Else EmImm(V);
        End;
      End;
    $C0, $C1 :
      Begin
        ModRM; EmMnem(Grp2[R]);
        If Op = $C0 Then EmRM(Md, Rm, 1) Else EmRM(Md, Rm, Sz);
        Comma; EmImm(Fb);
      End;
    $C2 : Begin EmMnem('ret'); EmImm(Fw); End;
    $C3 : EmMnem('ret');
    $C4 : Begin ModRM; EmMnem('les'); EmReg(Sz, R); Comma; EmRM(Md, Rm, 6); End;
    $C5 : Begin ModRM; EmMnem('lds'); EmReg(Sz, R); Comma; EmRM(Md, Rm, 6); End;
    $C6 : Begin ModRM; EmMnem('mov'); EmRM(Md, Rm, 1); Comma; EmImm(Fb); End;
    $C7 :
      Begin
        ModRM; EmMnem('mov'); EmRM(Md, Rm, Sz); Comma;
        If DOps16 Then EmImm(Fw)
        Else
        Begin
          V := Fd;
          If (V >= $400000) And (SymOf(V) <> '') Then EmAddr(V) Else EmImm(V);
        End;
      End;
    $C8 : Begin EmMnem('enter'); EmImm(Fw); Comma; EmImm(Fb); End;
    $C9 : EmMnem('leave');
    $CA : Begin EmMnem('retf'); EmImm(Fw); End;
    $CB : EmMnem('retf');
    $CC : EmMnem('int3');
    $CD : Begin EmMnem('int'); EmImm(Fb); End;
    $CE : EmMnem('into');
    $CF : If DOps16 Then EmMnem('iret') Else EmMnem('iretd');
    $D0..$D3 :
      Begin
        ModRM; EmMnem(Grp2[R]);
        If Odd(Op) Then EmRM(Md, Rm, Sz) Else EmRM(Md, Rm, 1);
        Comma;
        If Op >= $D2 Then Em(KReg, 'cl') Else EmImm(1);
      End;
    $D4 : Begin EmMnem('aam'); EmImm(Fb); End;
    $D5 : Begin EmMnem('aad'); EmImm(Fb); End;
    $D6 : EmMnem('salc');
    $D7 : EmMnem('xlat');
    $D8..$DF : DisFpu(Op);
    $E0 : Begin EmMnem('loopne'); EmRel(Sx8(Fb)); End;
    $E1 : Begin EmMnem('loope'); EmRel(Sx8(Fb)); End;
    $E2 : Begin EmMnem('loop'); EmRel(Sx8(Fb)); End;
    $E3 : Begin EmMnem('jecxz'); EmRel(Sx8(Fb)); End;
    $E4 : Begin EmMnem('in'); Em(KReg, 'al'); Comma; EmImm(Fb); End;
    $E5 : Begin EmMnem('in'); EmReg(Sz, 0); Comma; EmImm(Fb); End;
    $E6 : Begin EmMnem('out'); EmImm(Fb); Comma; Em(KReg, 'al'); End;
    $E7 : Begin EmMnem('out'); EmImm(Fb); Comma; EmReg(Sz, 0); End;
    $E8 : Begin EmMnem('call'); EmRel(Fd); DIsCall := True; End;
    $E9 : Begin EmMnem('jmp'); EmRel(Fd); End;
    $EA : Begin EmMnem('jmp'); Em(KKey, 'far '); V := Fd; Em(KNum, HexDig(Fw, 4)); Em(KPun, ':'); Em(KNum, HexDig(V, 8)); End;
    $EB : Begin EmMnem('jmp'); Em(KKey, 'short '); EmRel(Sx8(Fb)); End;
    $EC : Begin EmMnem('in'); Em(KReg, 'al'); Comma; Em(KReg, 'dx'); End;
    $ED : Begin EmMnem('in'); EmReg(Sz, 0); Comma; Em(KReg, 'dx'); End;
    $EE : Begin EmMnem('out'); Em(KReg, 'dx'); Comma; Em(KReg, 'al'); End;
    $EF : Begin EmMnem('out'); Em(KReg, 'dx'); Comma; EmReg(Sz, 0); End;
    $F1 : EmMnem('int1');
    $F4 : EmMnem('hlt');
    $F5 : EmMnem('cmc');
    $F6, $F7 :
      Begin
        ModRM; EmMnem(Grp3[R]);
        If Op = $F6 Then EmRM(Md, Rm, 1) Else EmRM(Md, Rm, Sz);
        If R < 2 Then
        Begin
          Comma;
          If Op = $F6 Then EmImm(Fb) Else ImmV;
        End;
      End;
    $F8 : EmMnem('clc');
    $F9 : EmMnem('stc');
    $FA : EmMnem('cli');
    $FB : EmMnem('sti');
    $FC : EmMnem('cld');
    $FD : EmMnem('std');
    $FE :
      Begin
        ModRM;
        If R = 0 Then EmMnem('inc') Else If R = 1 Then EmMnem('dec') Else EmMnem('(bad)');
        EmRM(Md, Rm, 1);
      End;
    $FF :
      Begin
        ModRM;
        Case R Of
          0 : Begin EmMnem('inc'); EmRM(Md, Rm, Sz); End;
          1 : Begin EmMnem('dec'); EmRM(Md, Rm, Sz); End;
          2 : Begin EmMnem('call'); EmRM(Md, Rm, Sz); DIsCall := True; End;
          3 : Begin EmMnem('call'); Em(KKey, 'far '); EmRM(Md, Rm, 6); DIsCall := True; End;
          4 : Begin EmMnem('jmp'); EmRM(Md, Rm, Sz); End;
          5 : Begin EmMnem('jmp'); Em(KKey, 'far '); EmRM(Md, Rm, 6); End;
          6 : Begin EmMnem('push'); EmRM(Md, Rm, Sz); End;
        Else Begin EmMnem('(bad)'); DBad := True; End;
        End;
      End;
  Else
    Begin
      Em(KMnem, 'db');
      Em(KPun, ' ');
      Em(KNum, HexDig(Op, 2) + 'h');
      DBad := True;
    End;
  End;
  { espace final des instructions sans operande }
  While (Length(DText) > 0) And (DText[Length(DText)] = ' ') Do Delete(DText, Length(DText), 1);
  If (Length(DText) > 0) And (DText[Length(DText)] = Chr(KPun)) Then Delete(DText, Length(DText), 1);
  If DPos < 1 Then DPos := 1;
  If DPos > 15 Then DPos := 15;
  Disasm := DPos;
End;

{ texte sans les codes de couleur }
Function PlainText(S : String) : String;
Var I : LongInt; R : String;
Begin
  R := '';
  For I := 1 To Length(S) Do If Ord(S[I]) >= 32 Then R := R + S[I];
  PlainText := R;
End;



{ ==================================================================== }
{ Partie 9 - Programme debogue : memoire, symboles                     }
{ ==================================================================== }
{ Memoire du programme par le noyau (KrnTaskCtl 64 lire, 65 ecrire ;
  4 Ko au plus par appel), antememoires du code et des lectures, puis
  la table des symboles (reprise d'OS2-Zero Debugger) : importations,
  exportations des DLL, carte .MAP, point d'entree ; triee par adresse.
  Plusieurs noms d'une meme adresse : le premier selon la priorite
  (carte, exportation, importation, entree) est montre, les autres sont
  gardes comme alias (AliA, AliS) et SymLookup les trouve aussi (Main
  et MODULE.Entry ont la meme adresse). }

Var
  SymA : Array[0..SymMax - 1] Of LongInt;
  SymS : Array[0..SymMax - 1] Of String[39];
  SymC : Array[0..SymMax - 1] Of Boolean;
  SymP : Array[0..SymMax - 1] Of Byte;     { priorite : 3 carte, 2 exportation, 1 importation, 0 entree }
  SymN : LongInt;
  SymOk : Boolean;
  AliA : Array[0..AliMax - 1] Of LongInt;
  AliS : Array[0..AliMax - 1] Of String[39];
  AliN : LongInt;
  SymPrio : LongInt;
  ModBase : Array[0..31] Of LongInt;
  ModN : LongInt;
  ExtraMap : String;                       { carte ajoutee (Fichier, Charger des symboles) }
  ExtraDelta : LongInt;                    { deplacement de cette carte (Reloger la table) }
  MemReq : Array[0..2] Of LongInt;
  CBuf : Array[0..4127] Of Byte;
  CBase, CdLen : LongInt;
  RcBuf : Array[0..4127] Of Byte;
  RcBase, RcLen : LongInt;

Function ReadMem(A, N, Dst : LongInt) : LongInt;
Begin
  MemReq[0] := A; MemReq[1] := N; MemReq[2] := Dst;
  ReadMem := KDbg(64, Pid, LongInt(@MemReq), 0);
End;

{ ecriture refusee dans les 4 Ko sous ESP du fil arrete : les programmes
  s'executent en anneau 0, le noyau y a garde son contexte (cadre de
  l'interruption, registres, FNSAVE) ; l'ecraser ferait planter le
  programme quand il repart }
Function WriteMem(A, N, Src : LongInt) : LongInt;
Begin
  WriteMem := -1;
  If (DState = 2) And (A + N > Regs[7] - 4096) And (A < Regs[7]) Then Exit;
  MemReq[0] := A; MemReq[1] := N; MemReq[2] := Src;
  WriteMem := KDbg(65, Pid, LongInt(@MemReq), 0);
End;

{ lire jusqu'a N octets ; rend le nombre d'octets lisibles a partir de A }
Function ReadSafe(A, N, Dst : LongInt) : LongInt;
Var Done, C : LongInt;
Begin
  ReadSafe := 0;
  If (Pid = 0) Or (N <= 0) Then Exit;
  If ReadMem(A, N, Dst) = N Then
  Begin
    ReadSafe := N;
    Exit;
  End;
  Done := 0;
  While Done < N Do
  Begin
    C := 4096 - ((A + Done) And 4095);
    If C > N - Done Then C := N - Done;
    If ReadMem(A + Done, C, Dst + Done) <> C Then Break;
    Done := Done + C;
  End;
  ReadSafe := Done;
End;

{ octet, mot, double mot du programme (antememoire RcBuf) ; -1 illisible }
Function PrB(A : LongInt) : LongInt;
Begin
  If (A < RcBase) Or (A >= RcBase + RcLen) Then
  Begin
    RcBase := A;
    RcLen := ReadSafe(A, 4096, LongInt(@RcBuf));
  End;
  If (A >= RcBase) And (A < RcBase + RcLen) Then PrB := RcBuf[A - RcBase] Else PrB := -1;
End;

Function PrW(A : LongInt) : LongInt;
Begin
  PrW := (PrB(A) And 255) Or ((PrB(A + 1) And 255) Shl 8);
End;

Function PrL(A : LongInt) : LongInt;
Begin
  PrL := PrW(A) Or (PrW(A + 2) Shl 16);
End;

Function PrStr(A : LongInt) : String;
Var S : String; C : LongInt;
Begin
  S := '';
  C := PrB(A);
  While (C > 0) And (Length(S) < 60) Do
  Begin
    S := S + Chr(C);
    Inc(A);
    C := PrB(A);
  End;
  PrStr := S;
End;

{ DBuf <- les octets de l'instruction a A (antememoire du code) }
Function CodeAt(A : LongInt) : Boolean;
Var I, N : LongInt;
Begin
  If (A < CBase) Or (A + 16 > CBase + CdLen) Then
  Begin
    CBase := A;
    CdLen := ReadSafe(A, 4096, LongInt(@CBuf));
  End;
  N := CBase + CdLen - A;
  If N > 16 Then N := 16;
  If N < 0 Then N := 0;
  For I := 0 To 15 Do
    If I < N Then DBuf[I] := CBuf[A - CBase + I] Else DBuf[I] := 0;
  For I := 16 To 31 Do DBuf[I] := 0;
  CodeAt := N > 0;
End;

{ ---------------------------------------------------------- symboles }

{ ---------------------------------------------------------- symboles }

Procedure AddSym(A : LongInt; S : String; C : Boolean);
Begin
  If (SymN >= SymMax) Or (A = 0) Or (A = -1) Or (S = '') Then Exit;
  SymA[SymN] := A; SymS[SymN] := Copy(S, 1, 39); SymC[SymN] := C; SymP[SymN] := SymPrio;
  Inc(SymN);
End;

Procedure AddAlias(A : LongInt; S : String);
Begin
  If AliN >= AliMax Then Exit;
  AliA[AliN] := A; AliS[AliN] := S;
  Inc(AliN);
End;

{ tri de Shell par adresse, puis les doublons : le meilleur nom reste,
  les autres deviennent des alias }
Procedure SortSyms;
Var Gap, I, J, A, N : LongInt; S : String[39]; C : Boolean; P : Byte;
Begin
  Gap := SymN Div 2;
  While Gap > 0 Do
  Begin
    For I := Gap To SymN - 1 Do
    Begin
      A := SymA[I]; S := SymS[I]; C := SymC[I]; P := SymP[I];
      J := I;
      While (J >= Gap) And (SymA[J - Gap] > A) Do
      Begin
        SymA[J] := SymA[J - Gap]; SymS[J] := SymS[J - Gap]; SymC[J] := SymC[J - Gap]; SymP[J] := SymP[J - Gap];
        J := J - Gap;
      End;
      SymA[J] := A; SymS[J] := S; SymC[J] := C; SymP[J] := P;
    End;
    Gap := Gap Div 2;
  End;
  N := 0; AliN := 0;
  For I := 0 To SymN - 1 Do
    If (N = 0) Or (SymA[I] <> SymA[N - 1]) Then
    Begin
      SymA[N] := SymA[I]; SymS[N] := SymS[I]; SymC[N] := SymC[I]; SymP[N] := SymP[I];
      Inc(N);
    End
    Else
    Begin
      If SymC[I] Then SymC[N - 1] := True;
      If SymS[I] <> SymS[N - 1] Then
      Begin
        If SymP[I] > SymP[N - 1] Then
        Begin
          AddAlias(SymA[N - 1], SymS[N - 1]);
          SymS[N - 1] := SymS[I]; SymP[N - 1] := SymP[I];
        End
        Else AddAlias(SymA[I], SymS[I]);
      End;
    End;
  SymN := N;
End;

{ indice du symbole d'adresse A, ou -1 }
Function SymFind(A : LongInt) : LongInt;
Var Lo, Hi, M : LongInt;
Begin
  SymFind := -1;
  Lo := 0; Hi := SymN - 1;
  While Lo <= Hi Do
  Begin
    M := (Lo + Hi) Div 2;
    If SymA[M] = A Then
    Begin
      SymFind := M;
      Exit;
    End;
    If SymA[M] < A Then Lo := M + 1 Else Hi := M - 1;
  End;
End;

Function SymOf(A : LongInt) : String;
Var K : LongInt;
Begin
  K := SymFind(A);
  If K >= 0 Then SymOf := SymS[K] Else SymOf := '';
End;

{ dernier symbole de code avant A : NOM+dep (dans Lim octets) }
Function SymNear(A, Lim : LongInt) : String;
Var Lo, Hi, M, K : LongInt;
Begin
  SymNear := '';
  Lo := 0; Hi := SymN - 1; K := -1;
  While Lo <= Hi Do
  Begin
    M := (Lo + Hi) Div 2;
    If SymA[M] <= A Then Begin K := M; Lo := M + 1; End Else Hi := M - 1;
  End;
  While (K >= 0) And Not SymC[K] Do Dec(K);
  If K < 0 Then Exit;
  If (A - SymA[K] > Lim) Or (A - SymA[K] < 0) Then Exit;
  If SymA[K] = A Then SymNear := SymS[K]
  Else SymNear := SymS[K] + '+' + NumStr(A - SymA[K]);
End;

{ symbole de code qui contient A (indice) ; -1 }
Function SymProc(A : LongInt) : LongInt;
Var Lo, Hi, M, K : LongInt;
Begin
  Lo := 0; Hi := SymN - 1; K := -1;
  While Lo <= Hi Do
  Begin
    M := (Lo + Hi) Div 2;
    If SymA[M] <= A Then Begin K := M; Lo := M + 1; End Else Hi := M - 1;
  End;
  While (K >= 0) And Not SymC[K] Do Dec(K);
  SymProc := K;
End;

Function NameMatch(U, S : String) : Boolean;
Begin
  U := UpStr(U);
  NameMatch := (U = S) Or ((Pos('.', U) > 0) And (Copy(U, Pos('.', U) + 1, 255) = S));
End;

{ adresse du symbole S (nom, MODULE.nom ou alias) ; -1 }
Function SymAddr(S : String) : LongInt;
Var I : LongInt;
Begin
  SymAddr := -1;
  S := UpStr(S);
  If S = '' Then Exit;
  For I := 0 To SymN - 1 Do
    If NameMatch(SymS[I], S) Then
    Begin
      SymAddr := SymA[I];
      Exit;
    End;
  For I := 0 To AliN - 1 Do
    If NameMatch(AliS[I], S) Then
    Begin
      SymAddr := AliA[I];
      Exit;
    End;
End;

{ exportations du module charge a M }
Procedure LoadExports(M : LongInt);
Var Pe, E, NN, AF, AN, AO, I, O : LongInt; Mn : String;
Begin
  For I := 0 To ModN - 1 Do If ModBase[I] = M Then Exit;
  If ModN < 32 Then
  Begin
    ModBase[ModN] := M;
    Inc(ModN);
  End;
  Pe := M + PrL(M + $3C);
  If PrL(Pe) <> $4550 Then Exit;
  E := PrL(Pe + 24 + 96);
  If E = 0 Then Exit;
  E := M + E;
  NN := PrL(E + 24);
  AF := M + PrL(E + 28); AN := M + PrL(E + 32); AO := M + PrL(E + 36);
  Mn := UpStr(NoExt(PrStr(M + PrL(E + 12))));
  If NN > 3000 Then NN := 3000;
  SymPrio := 2;
  For I := 0 To NN - 1 Do
  Begin
    O := PrW(AO + I * 2);
    AddSym(M + PrL(AF + O * 4), Mn + '.' + PrStr(M + PrL(AN + I * 4)), True);
  End;
End;

{ module (en-tete MZ) qui contient l'adresse A }
Procedure ModuleOf(A : LongInt);
Var M, K : LongInt;
Begin
  M := A And $FFFFF000;
  For K := 0 To 1023 Do
  Begin
    If M < $1000 Then Exit;
    If PrW(M) = $5A4D Then
      If PrL(M + PrL(M + $3C)) = $4550 Then
      Begin
        LoadExports(M);
        Exit;
      End;
    M := M - 4096;
  End;
End;

{ carte .MAP d'OS2PC : "00401000 _TPF_NOM" ; rend le nombre de symboles }
Function LoadMapFile(Fn : String; Delta : LongInt) : LongInt;
Var Hf : File; N, I, K, A, D, Cnt, R : LongInt; S, Nm : String; Buf : Array[0..1023] Of Byte;
Begin
  LoadMapFile := -1;
  Assign(Hf, Fn);
  FileMode := 0;
  {$I-} Reset(Hf, 1); {$I+}
  R := IOResult;
  FileMode := 2;
  If R <> 0 Then Exit;
  S := ''; Cnt := 0;
  SymPrio := 3;
  Repeat
    N := 0;
    {$I-} BlockRead(Hf, Buf, 1024, N); {$I+}
    If IOResult <> 0 Then N := 0;
    For I := 0 To N - 1 Do
      If (Buf[I] = 10) Or (Buf[I] = 13) Then
      Begin
        If Length(S) > 10 Then
        Begin
          A := 0; K := 1;
          While K <= 8 Do
          Begin
            D := Pos(UpCase(S[K]), '0123456789ABCDEF') - 1;
            If D < 0 Then Break;
            A := (A Shl 4) Or D;
            Inc(K);
          End;
          If K = 9 Then
          Begin
            Nm := Copy(S, 10, 60);
            While (Nm <> '') And (Nm[1] = ' ') Do Delete(Nm, 1, 1);
            If Copy(Nm, 1, 6) = '_TPRT_' Then Delete(Nm, 1, 6)
            Else If (Copy(Nm, 1, 5) = '_TPF_') Or (Copy(Nm, 1, 5) = '_TPX_') Or (Copy(Nm, 1, 5) = '_TPE_') Then
              Delete(Nm, 1, 5);
            AddSym(A + Delta, Nm, True);
            Inc(Cnt);
          End;
        End;
        S := '';
      End
      Else If Length(S) < 250 Then S := S + Chr(Buf[I]);
  Until N < 1024;
  Close(Hf);
  LoadMapFile := Cnt;
End;

{ symboles : importations (cases et fonctions), exportations des DLL,
  carte .MAP, point d'entree ; sections du programme }
Procedure LoadSymbols;
Var Pe, Opt, Imp, D, Th, Iat, J, V, Ns, Sec, I, Fl, Va : LongInt; Dll, Nm : String;
Begin
  SymN := 0; ModN := 0; RcLen := 0; AliN := 0;
  CodeLo := ImgBase; CodeHi := ImgBase + ImgSize; DataVa := ImgBase;
  Pe := ImgBase + PrL(ImgBase + $3C);
  If PrL(Pe) = $4550 Then
  Begin
    Ns := PrW(Pe + 6);
    Opt := Pe + 24;
    Sec := Opt + PrW(Pe + 20);
    For I := 0 To Ns - 1 Do
    Begin
      Va := ImgBase + PrL(Sec + 12);
      Fl := PrL(Sec + 36);
      If (Fl And $20) <> 0 Then
      Begin
        If CodeLo = ImgBase Then CodeLo := Va;
        CodeHi := Va + PrL(Sec + 8);
      End
      Else If ((Fl And $40) <> 0) And (DataVa = ImgBase) Then DataVa := Va;
      Sec := Sec + 40;
    End;
    Imp := PrL(Opt + 104);
    If Imp <> 0 Then
    Begin
      D := ImgBase + Imp;
      While (PrL(D + 12) <> 0) And (SymN < SymMax - 10) Do
      Begin
        Dll := UpStr(NoExt(PrStr(ImgBase + PrL(D + 12))));
        Th := PrL(D); Iat := PrL(D + 16);
        If Th = 0 Then Th := Iat;
        J := 0;
        V := PrL(ImgBase + Th);
        While (V > 0) And (J < 4000) Do
        Begin
          Nm := Dll + '.' + PrStr(ImgBase + V + 2);
          SymPrio := 1;
          AddSym(ImgBase + Iat + J * 4, Nm, False);
          AddSym(PrL(ImgBase + Iat + J * 4), Nm, True);
          Inc(J);
          V := PrL(ImgBase + Th + J * 4);
        End;
        If J > 0 Then ModuleOf(PrL(ImgBase + Iat));
        D := D + 20;
      End;
    End;
  End;
  Dummy := LoadMapFile(NoExt(ExePath) + '.MAP', 0);
  If ExtraMap <> '' Then Dummy := LoadMapFile(ExtraMap, ExtraDelta);
  SymPrio := 0;
  AddSym(ImgEntry, ModName + '.Entry', True);
  SortSyms;
  SymOk := True;
  RcLen := 0;
End;

{ ==================================================================== }
{ Partie 10 - Expressions                                              }
{ ==================================================================== }
{ Evaluateur des boites Evaluer/modifier, Inspecter, Espions, Aller a,
  Executer jusqu'a, conditions des points d'arret. Nombres : decimaux,
  $hexa, 0xhexa, ou hexadecimaux suivis de h (1000h) ; 'c' caractere ;
  registres 32, 16 et 8 bits (eax, ax, al...), eip, efl, segments,
  drapeaux (cf zf sf of pf af if df : 0 ou 1) ; symboles (adresse de la
  procedure, de la case d'importation) ; @nom (adresse) ; memoire :
  [expr] (double mot), byte ptr [..], word ptr [..], dword ptr [..],
  Mem[..], MemW[..], MemL[..], expr^ (double mot pointe) ; st(i) (reel
  du coprocesseur) ; operateurs de Pascal et de C : + - * / div mod and
  or xor not shl shr & | ^ ~ << >> % = <> != == < > <= >=. Format apres
  une virgule : ,h hexadecimal ,d decimal ,c caractere ,s chaine (zero
  terminal) ,m memoire (16 octets) ,p pointeur (symbole). Une valeur qui
  vient d'un registre, d'un drapeau ou de la memoire peut etre changee
  (Evaluer/modifier, Changer). }

Const
  lkNone = 0; lkReg = 1; lkMem = 2; lkFlag = 3; lkFpu = 4;

Type
  TVal = Record
    V : LongInt;
    R : Real;
    IsReal : Boolean;
    LK, LReg, LAddr, LSize : LongInt;   { valeur modifiable : genre, registre, adresse, taille }
  End;

Var
  EvS : String;
  EvP : LongInt;
  EvErr : String;

Const
  Reg32N : Array[0..9] Of String[3] = ('EAX', 'EBX', 'ECX', 'EDX', 'ESI', 'EDI', 'EBP', 'ESP', 'EIP', 'EFL');
  Reg16N : Array[0..7] Of String[2] = ('AX', 'BX', 'CX', 'DX', 'SI', 'DI', 'BP', 'SP');
  Reg8N : Array[0..7] Of String[2] = ('AL', 'BL', 'CL', 'DL', 'AH', 'BH', 'CH', 'DH');
  SegN : Array[0..3] Of String[2] = ('CS', 'DS', 'ES', 'FS');
  FlagN : Array[0..7] Of String[2] = ('CF', 'ZF', 'SF', 'OF', 'PF', 'AF', 'IF', 'DF');
  FlagBit : Array[0..7] Of Byte = (0, 6, 7, 11, 2, 4, 9, 10);

Procedure ReadFpu; Forward;
Function FpuStReal(I : LongInt; Var R : Real) : Boolean; Forward;

Procedure EvFail(M : String);
Begin
  If EvErr = '' Then EvErr := M;
End;

Procedure EvSkip;
Begin
  While (EvP <= Length(EvS)) And (EvS[EvP] = ' ') Do Inc(EvP);
End;

Function EvPeek : Char;
Begin
  EvSkip;
  If EvP <= Length(EvS) Then EvPeek := EvS[EvP] Else EvPeek := #0;
End;

Function EvIdent : String;
Var S : String;
Begin
  EvSkip;
  S := '';
  While (EvP <= Length(EvS)) And (IsIdCh(EvS[EvP]) Or (EvS[EvP] = '#')) Do
  Begin
    S := S + EvS[EvP];
    Inc(EvP);
  End;
  EvIdent := S;
End;

{ mot suivant sans le consommer }
Function EvPeekWord : String;
Var P : LongInt; S : String;
Begin
  P := EvP;
  S := UpStr(EvIdent);
  EvP := P;
  EvPeekWord := S;
End;

Procedure SetInt(Var V : TVal; X : LongInt);
Begin
  V.V := X; V.IsReal := False; V.R := 0; V.LK := lkNone; V.LReg := 0; V.LAddr := 0; V.LSize := 0;
End;

Function AsReal(Var V : TVal) : Real;
Begin
  If V.IsReal Then AsReal := V.R Else AsReal := V.V;
End;

{ lecture de la memoire du programme (N octets, 1 2 4) ; faux si illisible }
Function MemRd(A, N : LongInt; Var V : LongInt) : Boolean;
Var B : LongInt;
Begin
  B := 0;
  MemRd := False;
  If Pid = 0 Then Exit;
  If ReadMem(A, N, LongInt(@B)) <> N Then Exit;
  If N = 1 Then B := B And $FF Else If N = 2 Then B := B And $FFFF;
  V := B;
  MemRd := True;
End;

Function MemWr(A, N, V : LongInt) : Boolean;
Begin
  MemWr := False;
  If Pid = 0 Then Exit;
  MemWr := WriteMem(A, N, LongInt(@V)) = N;
End;

{ nombre : decimal, $hexa, 0xhexa, hexa suivi de h }
Function ParseNum(S : String; Var V : LongInt) : Boolean;
Var I, D, Base : LongInt; U : String;
Begin
  ParseNum := False;
  U := UpStr(S);
  If U = '' Then Exit;
  Base := 10;
  If U[1] = '$' Then Begin Delete(U, 1, 1); Base := 16; End
  Else If Copy(U, 1, 2) = '0X' Then Begin Delete(U, 1, 2); Base := 16; End
  Else If (Length(U) > 1) And (U[Length(U)] = 'H') And (U[1] In ['0'..'9']) Then
  Begin
    Delete(U, Length(U), 1); Base := 16;
  End
  Else If OptLang = 2 Then
  Begin
    { assembleur : un nombre qui a des lettres hexadecimales est hexadecimal }
    For I := 1 To Length(U) Do If U[I] In ['A'..'F'] Then Base := 16;
  End;
  If (U = '') Or (Length(U) > 10) Then Exit;
  V := 0;
  For I := 1 To Length(U) Do
  Begin
    D := Pos(U[I], '0123456789ABCDEF') - 1;
    If (D < 0) Or (D >= Base) Then Exit;
    V := V * Base + D;
  End;
  ParseNum := True;
End;

Procedure EvExpr(Var V : TVal); Forward;

{ valeur pointee (taille N) : lvalue memoire }
Procedure Deref(Var V : TVal; A, N : LongInt);
Var X : LongInt;
Begin
  X := 0;
  If Not MemRd(A, N, X) Then EvFail('m^emoire illisible ^a ' + Hex8(A));
  SetInt(V, X);
  V.LK := lkMem; V.LAddr := A; V.LSize := N;
End;

Procedure EvFactor(Var V : TVal);
Var C : Char; W, U : String; K, N, X : LongInt; R : Real;
Begin
  SetInt(V, 0);
  If EvErr <> '' Then Exit;
  C := EvPeek;
  If C = '(' Then
  Begin
    Inc(EvP);
    EvExpr(V);
    If EvPeek = ')' Then Inc(EvP) Else EvFail(') attendue');
  End
  Else If C = '[' Then
  Begin
    Inc(EvP);
    EvExpr(V);
    If EvPeek = ']' Then Inc(EvP) Else EvFail('] attendu');
    Deref(V, V.V, 4);
  End
  Else If C = '-' Then
  Begin
    Inc(EvP);
    EvFactor(V);
    If V.IsReal Then V.R := -V.R Else V.V := -V.V;
    V.LK := lkNone;
  End
  Else If (C = '~') Then
  Begin
    Inc(EvP);
    EvFactor(V);
    V.V := Not V.V; V.LK := lkNone;
  End
  Else If C = '@' Then
  Begin
    Inc(EvP);
    W := EvIdent;
    K := SymAddr(W);
    If K = -1 Then EvFail('symbole inconnu : ' + W);
    SetInt(V, K);
  End
  Else If C = '''' Then
  Begin
    Inc(EvP);
    If EvP <= Length(EvS) Then
    Begin
      SetInt(V, Ord(EvS[EvP]));
      Inc(EvP);
    End;
    If (EvP <= Length(EvS)) And (EvS[EvP] = '''') Then Inc(EvP) Else EvFail(''' attendue');
  End
  Else If C = '#' Then
  Begin
    Inc(EvP);
    W := EvIdent;
    If Not ParseNum(W, K) Then EvFail('code de caract^gre incorrect');
    SetInt(V, K);
  End
  Else If (C = '$') Or (C In ['0'..'9']) Then
  Begin
    W := '';
    If C = '$' Then Begin W := '$'; Inc(EvP); End;
    While (EvP <= Length(EvS)) And (UpCase(EvS[EvP]) In ['0'..'9', 'A'..'F', 'H', 'X']) Do
    Begin
      W := W + EvS[EvP];
      Inc(EvP);
    End;
    If (EvP <= Length(EvS)) And (EvS[EvP] = '.') And (W[1] <> '$') Then
    Begin
      { reel }
      W := W + '.';
      Inc(EvP);
      While (EvP <= Length(EvS)) And (UpCase(EvS[EvP]) In ['0'..'9', 'E']) Do
      Begin
        W := W + EvS[EvP];
        Inc(EvP);
      End;
      Val(W, R, K);
      If K <> 0 Then EvFail('nombre incorrect : ' + W);
      SetInt(V, 0);
      V.R := R; V.IsReal := True;
    End
    Else
    Begin
      If Not ParseNum(W, K) Then EvFail('nombre incorrect : ' + W);
      SetInt(V, K);
    End;
  End
  Else If IsIdCh(C) Then
  Begin
    W := EvIdent;
    U := UpStr(W);
    If U = 'NOT' Then
    Begin
      EvFactor(V);
      V.V := Not V.V; V.LK := lkNone;
      Exit;
    End;
    If (U = 'BYTE') Or (U = 'WORD') Or (U = 'DWORD') Then
    Begin
      If EvPeekWord = 'PTR' Then W := EvIdent;
      If EvPeek = '[' Then Inc(EvP) Else EvFail('[ attendu');
      EvExpr(V);
      If EvPeek = ']' Then Inc(EvP) Else EvFail('] attendu');
      If U = 'BYTE' Then N := 1 Else If U = 'WORD' Then N := 2 Else N := 4;
      Deref(V, V.V, N);
    End
    Else If (U = 'MEM') Or (U = 'MEMW') Or (U = 'MEML') Then
    Begin
      If EvPeek = '[' Then Inc(EvP) Else EvFail('[ attendu');
      EvExpr(V);
      If EvPeek = ']' Then Inc(EvP) Else EvFail('] attendu');
      If U = 'MEM' Then N := 1 Else If U = 'MEMW' Then N := 2 Else N := 4;
      Deref(V, V.V, N);
    End
    Else If (U = 'ST') And (EvPeek = '(') Then
    Begin
      Inc(EvP);
      EvExpr(V);
      K := V.V;
      If EvPeek = ')' Then Inc(EvP) Else EvFail(') attendue');
      ReadFpu;
      If (K < 0) Or (K > 7) Or Not FpuStReal(K, R) Then EvFail('ST(' + IStr(K) + ') vide ou illisible')
      Else
      Begin
        SetInt(V, 0);
        V.R := R; V.IsReal := True; V.LK := lkFpu; V.LReg := K;
      End;
    End
    Else
    Begin
      K := -1;
      For N := 0 To 9 Do If (U = Reg32N[N]) Or ((N = 9) And (U = 'EFLAGS')) Then K := N;
      { registres : seulement d'un programme arrete (sinon valeurs perimees) }
      If (DState <> 2) And ((K >= 0) Or (U = 'AX') Or (U = 'BX') Or (U = 'CX') Or (U = 'DX') Or
         (U = 'SI') Or (U = 'DI') Or (U = 'BP') Or (U = 'SP') Or (U = 'AL') Or (U = 'AH') Or (U = 'BL') Or
         (U = 'BH') Or (U = 'CL') Or (U = 'CH') Or (U = 'DL') Or (U = 'DH')) Then
      Begin
        EvFail(Acc('registres indisponibles (aucun programme arr^xt^e)'));
        K := -2;
      End;
      If K = -2 Then
      Else If K >= 0 Then
      Begin
        SetInt(V, Regs[K]);
        V.LK := lkReg; V.LReg := K; V.LSize := 4;
      End
      Else
      Begin
        For N := 0 To 7 Do If U = Reg16N[N] Then K := N;
        If K >= 0 Then
        Begin
          SetInt(V, Regs[K] And $FFFF);
          V.LK := lkReg; V.LReg := K; V.LSize := 2;
        End
        Else
        Begin
          For N := 0 To 7 Do If U = Reg8N[N] Then K := N;
          If K >= 0 Then
          Begin
            If K < 4 Then SetInt(V, Regs[K] And $FF) Else SetInt(V, (Regs[K - 4] Shr 8) And $FF);
            V.LK := lkReg; V.LReg := K; V.LSize := 1;
          End
          Else
          Begin
            For N := 0 To 3 Do If U = SegN[N] Then K := N;
            If K >= 0 Then SetInt(V, Regs[10 + K] And $FFFF)
            Else
            Begin
              For N := 0 To 7 Do If U = FlagN[N] Then K := N;
              If K >= 0 Then
              Begin
                SetInt(V, (Regs[9] Shr FlagBit[K]) And 1);
                V.LK := lkFlag; V.LReg := FlagBit[K];
              End
              Else If ParseNum(W, X) Then SetInt(V, X)
              Else
              Begin
                X := SymAddr(W);
                If X = -1 Then EvFail('symbole inconnu : ' + W) Else SetInt(V, X);
              End;
            End;
          End;
        End;
      End;
    End;
  End
  Else EvFail('expression incorrecte');
  { pointeur suivi : expr^ }
  While (EvErr = '') And (EvPeek = '^') And (EvP < Length(EvS)) And (EvS[EvP + 1] In [' ', ')', ']', ',', '+', '-', '*', '/']) Or
        (EvErr = '') And (EvPeek = '^') And (EvP = Length(EvS)) Do
  Begin
    Inc(EvP);
    Deref(V, V.V, 4);
  End;
End;

Procedure EvTerm(Var V : TVal);
Var B : TVal; Op : String; C : Char; X : Real;
Begin
  EvFactor(V);
  Repeat
    If EvErr <> '' Then Exit;
    C := EvPeek;
    Op := '';
    If C = '*' Then Op := '*'
    Else If C = '/' Then Op := '/'
    Else If C = '%' Then Op := 'MOD'
    Else If C = '&' Then Op := 'AND'
    Else If (C = '<') And (EvP < Length(EvS)) And (EvS[EvP + 1] = '<') Then Op := 'SHL'
    Else If (C = '>') And (EvP < Length(EvS)) And (EvS[EvP + 1] = '>') Then Op := 'SHR'
    Else If IsIdCh(C) Then
    Begin
      Op := EvPeekWord;
      If (Op <> 'DIV') And (Op <> 'MOD') And (Op <> 'AND') And (Op <> 'SHL') And (Op <> 'SHR') Then Op := '';
    End;
    If Op = '' Then Exit;
    If (Op = 'SHL') And (C = '<') Then Inc(EvP, 2)
    Else If (Op = 'SHR') And (C = '>') Then Inc(EvP, 2)
    Else If IsIdCh(C) Then Op := UpStr(EvIdent)
    Else Inc(EvP);
    EvFactor(B);
    If EvErr <> '' Then Exit;
    If (Op = '*') And (V.IsReal Or B.IsReal) Then
    Begin
      X := AsReal(V) * AsReal(B);
      SetInt(V, 0); V.R := X; V.IsReal := True;
    End
    Else If (Op = '/') And (V.IsReal Or B.IsReal) Then
    Begin
      If AsReal(B) = 0 Then Begin EvFail('division par z^ero'); Exit; End;
      X := AsReal(V) / AsReal(B);
      SetInt(V, 0); V.R := X; V.IsReal := True;
    End
    Else If Op = '*' Then SetInt(V, V.V * B.V)
    Else If (Op = '/') Or (Op = 'DIV') Or (Op = 'MOD') Then
    Begin
      If B.V = 0 Then Begin EvFail('division par z^ero'); Exit; End;
      If Op = 'MOD' Then SetInt(V, V.V Mod B.V) Else SetInt(V, V.V Div B.V);
    End
    Else If Op = 'AND' Then SetInt(V, V.V And B.V)
    Else If Op = 'SHL' Then SetInt(V, V.V Shl (B.V And 31))
    Else If Op = 'SHR' Then SetInt(V, V.V Shr (B.V And 31));
  Until False;
End;

Procedure EvSimple(Var V : TVal);
Var B : TVal; Op : String; C : Char; X : Real;
Begin
  EvTerm(V);
  Repeat
    If EvErr <> '' Then Exit;
    C := EvPeek;
    Op := '';
    If (C = '+') Or (C = '-') Or (C = '|') Then Op := C
    Else If (C = '^') Then Op := 'XOR'
    Else If IsIdCh(C) Then
    Begin
      Op := EvPeekWord;
      If (Op <> 'OR') And (Op <> 'XOR') Then Op := '';
    End;
    If Op = '' Then Exit;
    If IsIdCh(C) Then Op := UpStr(EvIdent) Else Inc(EvP);
    EvTerm(B);
    If EvErr <> '' Then Exit;
    If ((Op = '+') Or (Op = '-')) And (V.IsReal Or B.IsReal) Then
    Begin
      If Op = '+' Then X := AsReal(V) + AsReal(B) Else X := AsReal(V) - AsReal(B);
      SetInt(V, 0); V.R := X; V.IsReal := True;
    End
    Else If Op = '+' Then SetInt(V, V.V + B.V)
    Else If Op = '-' Then SetInt(V, V.V - B.V)
    Else If (Op = '|') Or (Op = 'OR') Then SetInt(V, V.V Or B.V)
    Else SetInt(V, V.V Xor B.V);
  Until False;
End;

Procedure EvExpr(Var V : TVal);
Var B : TVal; Op : String; C, C2 : Char; Res : Boolean; X, Y : Real;
Begin
  EvSimple(V);
  If EvErr <> '' Then Exit;
  C := EvPeek;
  If EvP < Length(EvS) Then C2 := EvS[EvP + 1] Else C2 := #0;
  Op := '';
  If (C = '=') And (C2 = '=') Then Op := '='
  Else If (C = '!') And (C2 = '=') Then Op := '<>'
  Else If (C = '<') And (C2 = '>') Then Op := '<>'
  Else If (C = '<') And (C2 = '=') Then Op := '<='
  Else If (C = '>') And (C2 = '=') Then Op := '>='
  Else If C In ['=', '<', '>'] Then Op := C;
  If Op = '' Then Exit;
  If (Length(Op) = 2) Or ((C = '=') And (C2 = '=')) Or ((C = '!') And (C2 = '=')) Then Inc(EvP, 2) Else Inc(EvP);
  EvSimple(B);
  If EvErr <> '' Then Exit;
  X := AsReal(V); Y := AsReal(B);
  If Not (V.IsReal Or B.IsReal) Then
  Begin
    { entiers : comparaison sans passer par les reels }
    If Op = '=' Then Res := V.V = B.V
    Else If Op = '<>' Then Res := V.V <> B.V
    Else If Op = '<' Then Res := V.V < B.V
    Else If Op = '>' Then Res := V.V > B.V
    Else If Op = '<=' Then Res := V.V <= B.V
    Else Res := V.V >= B.V;
  End
  Else If Op = '=' Then Res := X = Y
  Else If Op = '<>' Then Res := X <> Y
  Else If Op = '<' Then Res := X < Y
  Else If Op = '>' Then Res := X > Y
  Else If Op = '<=' Then Res := X <= Y
  Else Res := X >= Y;
  SetInt(V, Ord(Res));
End;

{ evaluation ; Fmt recoit la lettre du format (,h ,d ,c ,s ,m ,p) }
Function EvalStr(S : String; Var V : TVal; Var Fmt : Char) : Boolean;
Var P, Depth, K : LongInt;
Begin
  Fmt := ' ';
  Depth := 0; P := 0;
  For K := 1 To Length(S) Do
    If S[K] In ['(', '['] Then Inc(Depth)
    Else If S[K] In [')', ']'] Then Dec(Depth)
    Else If (S[K] = ',') And (Depth = 0) Then P := K;
  If P > 0 Then
  Begin
    If P < Length(S) Then Fmt := UpCase(Trim(Copy(S, P + 1, 10))[1]);
    S := Copy(S, 1, P - 1);
  End;
  EvS := S; EvP := 1; EvErr := '';
  SetInt(V, 0);
  If Trim(S) = '' Then EvFail('expression vide')
  Else
  Begin
    EvExpr(V);
    If (EvErr = '') And (EvPeek <> #0) Then EvFail('caract^gre inattendu : ' + EvPeek);
  End;
  EvalStr := EvErr = '';
End;

{ valeur entiere d'une expression ; faux si erreur (EvErr) }
Function EvalNum(S : String; Var X : LongInt) : Boolean;
Var V : TVal; F : Char;
Begin
  EvalNum := False;
  If Not EvalStr(S, V, F) Then Exit;
  If V.IsReal Then
  Begin
    If (V.R > 2147483647.0) Or (V.R < -2147483648.0) Then
    Begin
      EvErr := Acc('r^eel hors des limites d''un entier');
      Exit;
    End;
    X := Trunc(V.R);
  End
  Else X := V.V;
  EvalNum := True;
End;

{ entier selon Options, Affichage (hexadecimal, decimal, les deux) }
Function IntText(V : LongInt) : String;
Var H : String;
Begin
  H := HexDig(V, 8);
  While (Length(H) > 1) And (H[1] = '0') Do Delete(H, 1, 1);
  If OptLang = 1 Then H := '$' + H Else H := H + 'h';
  Case OptIntFmt Of
    0 : IntText := H;
    1 : IntText := IStr(V);
  Else
    If (V >= 0) And (V < 10) Then IntText := IStr(V) Else IntText := IStr(V) + ' (' + H + ')';
  End;
End;

{ chaine zero terminale a l'adresse A (60 caracteres au plus) }
Function MemStr(A : LongInt) : String;
Var S : String; X, K : LongInt;
Begin
  S := '';
  For K := 0 To 59 Do
  Begin
    If Not MemRd(A + K, 1, X) Then Break;
    If X = 0 Then Break;
    If X < 32 Then S := S + '#' + IStr(X) Else S := S + Chr(X);
  End;
  MemStr := S;
End;

{ texte d'une valeur selon le format }
Function ValText(Var V : TVal; Fmt : Char) : String;
Var S, T : String; K, X : LongInt;
Begin
  If V.IsReal Then
  Begin
    ValText := RealStr(V.R);
    Exit;
  End;
  Case Fmt Of
    'H', 'X' : S := Hex8(V.V) + 'h';
    'D' : S := IStr(V.V);
    'C' : If (V.V >= 32) And (V.V < 256) Then S := '''' + Chr(V.V) + '''' Else S := '#' + IStr(V.V And 255);
    'S' : S := '''' + MemStr(V.V) + '''';
    'P' :
      Begin
        S := Hex8(V.V);
        If SymNear(V.V, $FFFF) <> '' Then S := S + ' ' + SymNear(V.V, $FFFF);
      End;
    'M' :
      Begin
        S := ''; T := '';
        For K := 0 To 15 Do
          If MemRd(V.V + K, 1, X) Then
          Begin
            S := S + HexDig(X, 2) + ' ';
            If (X >= 32) And (X < 127) Then T := T + Chr(X) Else T := T + '.';
          End;
        S := S + T;
      End;
  Else
    Begin
      S := IntText(V.V);
      If (V.LK = lkNone) And (SymOf(V.V) <> '') Then S := S + ' ' + SymOf(V.V);
    End;
  End;
  ValText := S;
End;

{ texte d'une expression evaluee : valeur ou message d'erreur }
Function EvalText(S : String) : String;
Var V : TVal; F : Char;
Begin
  If (Pid = 0) And (DState <> 3) And (Pos('[', S) > 0) Then
  Begin
    EvalText := Acc('<aucun programme>');
    Exit;
  End;
  If EvalStr(S, V, F) Then EvalText := ValText(V, F)
  Else EvalText := '<' + Acc(EvErr) + '>';
End;

Procedure WriteFpu; Forward;
Procedure FpuSetReal(I : LongInt; R : Real); Forward;

{ ecrire une nouvelle valeur dans ce qu'designe l'expression Target }
Function AssignExpr(Target, NewV : String; Var Msg : String) : Boolean;
Var T, N : TVal; F : Char; X, M : LongInt;
Begin
  AssignExpr := False;
  Msg := '';
  If Not EvalStr(Target, T, F) Then Begin Msg := Acc(EvErr); Exit; End;
  If T.LK = lkNone Then Begin Msg := Acc('cette expression ne d^esigne ni un registre ni la m^emoire'); Exit; End;
  If DState <> 2 Then Begin Msg := Acc('le programme n''est pas arr^xt^e'); Exit; End;
  If Not EvalStr(NewV, N, F) Then Begin Msg := Acc(EvErr); Exit; End;
  If T.LK = lkFpu Then
  Begin
    FpuSetReal(T.LReg, AsReal(N));
    WriteFpu;
    AssignExpr := True;
    Exit;
  End;
  If N.IsReal Then
  Begin
    If (N.R > 2147483647.0) Or (N.R < -2147483648.0) Then Begin Msg := Acc('valeur hors limites'); Exit; End;
    X := Trunc(N.R);
  End
  Else X := N.V;
  Case T.LK Of
    lkReg :
      Begin
        If T.LSize = 4 Then Regs[T.LReg] := X
        Else If T.LSize = 2 Then Regs[T.LReg] := (Regs[T.LReg] And $FFFF0000) Or (X And $FFFF)
        Else If T.LReg < 4 Then Regs[T.LReg] := (Regs[T.LReg] And $FFFFFF00) Or (X And $FF)
        Else Regs[T.LReg - 4] := (Regs[T.LReg - 4] And $FFFF00FF) Or ((X And $FF) Shl 8);
        Dummy := KDbg(63, Pid, LongInt(@Regs), 0);
        Dummy := KDbg(62, Pid, LongInt(@Regs), 0);
      End;
    lkFlag :
      Begin
        M := 1 Shl T.LReg;
        If X <> 0 Then Regs[9] := Regs[9] Or M Else Regs[9] := Regs[9] And Not M;
        Dummy := KDbg(63, Pid, LongInt(@Regs), 0);
        Dummy := KDbg(62, Pid, LongInt(@Regs), 0);
      End;
    lkMem :
      If Not MemWr(T.LAddr, T.LSize, X) Then
      Begin
        Msg := Acc('m^emoire non modifiable ^a ') + Hex8(T.LAddr);
        Exit;
      End;
  End;
  RcLen := 0; CdLen := 0;
  AssignExpr := True;
End;

{ ==================================================================== }
{ Partie 11 - Assembleur                                               }
{ ==================================================================== }
{ Petit assembleur de la fenetre CPU (Ctrl+A dans le volet du code) :
  une instruction en syntaxe Intel est assemblee a l'adresse choisie et
  ecrite dans la memoire du programme. Operandes : registres 32, 16 et 8
  bits, valeurs immediates (expressions), memoire [base+index*n+dep]
  (byte ptr, word ptr, dword ptr). Instructions : mov, push, pop, inc,
  dec, add, or, adc, sbb, and, sub, xor, cmp, test, xchg, lea, not, neg,
  mul, imul, div, idiv, shl, shr, sal, sar, rol, ror, rcl, rcr, jmp,
  call, jcc (toutes les conditions), loop, jecxz, int, int3, ret,
  leave, nop, pushad, popad, pushfd, popfd, cdq, clc, stc, cmc, cli,
  sti, cld, std, movsb/d, stosb/d, lodsb/d, prefixes rep et repne, db. }

Type
  TOpnd = Record
    K : LongInt;          { 0 aucun, 1 registre, 2 immediat, 3 memoire }
    Sz : LongInt;         { 0 inconnue, 1, 2, 4 }
    R : LongInt;          { registre }
    V : LongInt;          { immediat ou deplacement }
    Base, Idx, Scale : LongInt;
  End;

Var
  AsB : Array[0..31] Of Byte;
  AsN : LongInt;
  AsErr : String;

Procedure AsPut(B : LongInt);
Begin
  If AsN < 32 Then
  Begin
    AsB[AsN] := B And 255;
    Inc(AsN);
  End;
End;

Procedure AsPutD(V : LongInt);
Begin
  AsPut(V); AsPut(V Shr 8); AsPut(V Shr 16); AsPut(V Shr 24);
End;

Function RegNum(S : String; Var Sz : LongInt) : LongInt;
Var K : LongInt;
Begin
  RegNum := -1;
  S := LoStr(S);
  For K := 0 To 7 Do
  Begin
    If S = R32[K] Then Begin RegNum := K; Sz := 4; Exit; End;
    If S = R16[K] Then Begin RegNum := K; Sz := 2; Exit; End;
    If S = R8[K] Then Begin RegNum := K; Sz := 1; Exit; End;
  End;
End;

Function ParseOpnd(S : String; Var O : TOpnd) : Boolean;
Var U, T, Part : String; K, Sz, R, X, Sign, P : LongInt;
Begin
  ParseOpnd := False;
  O.K := 0; O.Sz := 0; O.R := -1; O.V := 0; O.Base := -1; O.Idx := -1; O.Scale := 1;
  S := Trim(S);
  If S = '' Then Begin ParseOpnd := True; Exit; End;
  U := LoStr(S);
  If Copy(U, 1, 4) = 'byte' Then Begin O.Sz := 1; Delete(S, 1, 4); End
  Else If Copy(U, 1, 5) = 'dword' Then Begin O.Sz := 4; Delete(S, 1, 5); End
  Else If Copy(U, 1, 4) = 'word' Then Begin O.Sz := 2; Delete(S, 1, 4); End;
  S := Trim(S);
  If LoStr(Copy(S, 1, 3)) = 'ptr' Then S := Trim(Copy(S, 4, 255));
  R := RegNum(S, Sz);
  If R >= 0 Then
  Begin
    O.K := 1; O.R := R; O.Sz := Sz;
    ParseOpnd := True;
    Exit;
  End;
  If (S <> '') And (S[1] = '[') Then
  Begin
    If S[Length(S)] <> ']' Then Begin AsErr := '] attendu'; Exit; End;
    T := Copy(S, 2, Length(S) - 2) + '+';
    O.K := 3;
    Part := ''; Sign := 1;
    For K := 1 To Length(T) Do
      If ((T[K] = '+') Or (T[K] = '-')) And (Part <> '') Then
      Begin
        Part := Trim(Part);
        P := Pos('*', Part);
        If P > 0 Then
        Begin
          R := RegNum(Copy(Part, 1, P - 1), Sz);
          If (R < 0) Or (Sz <> 4) Or Not EvalNum(Copy(Part, P + 1, 20), X) Or Not (X In [1, 2, 4, 8]) Then
          Begin
            AsErr := 'index incorrect : ' + Part;
            Exit;
          End;
          O.Idx := R; O.Scale := X;
        End
        Else
        Begin
          R := RegNum(Part, Sz);
          If (R >= 0) And (Sz = 4) And (Sign = 1) Then
          Begin
            If O.Base < 0 Then O.Base := R
            Else If O.Idx < 0 Then Begin O.Idx := R; O.Scale := 1; End
            Else Begin AsErr := 'trop de registres'; Exit; End;
          End
          Else If EvalNum(Part, X) Then O.V := O.V + Sign * X
          Else Begin AsErr := Acc(EvErr); Exit; End;
        End;
        Part := '';
        If T[K] = '-' Then Sign := -1 Else Sign := 1;
      End
      Else Part := Part + T[K];
    If O.Idx = 4 Then Begin AsErr := 'esp ne peut pas servir d''index'; Exit; End;
    ParseOpnd := True;
    Exit;
  End;
  If EvalNum(S, X) Then
  Begin
    O.K := 2; O.V := X;
    ParseOpnd := True;
  End
  Else AsErr := Acc(EvErr);
End;

{ octet ModRM (et SIB, deplacement) : Reg = champ reg ou extension }
Procedure AsModRM(Var O : TOpnd; Reg : LongInt);
Var Md : LongInt;
Begin
  If O.K = 1 Then
  Begin
    AsPut($C0 Or (Reg Shl 3) Or O.R);
    Exit;
  End;
  If (O.Base < 0) And (O.Idx < 0) Then
  Begin
    AsPut($05 Or (Reg Shl 3));
    AsPutD(O.V);
    Exit;
  End;
  If (O.V = 0) And (O.Base <> 5) Then Md := 0
  Else If (O.V >= -128) And (O.V <= 127) Then Md := 1
  Else Md := 2;
  If O.Base < 0 Then
  Begin
    { index sans base : SIB avec base 5 et deplacement de 32 bits }
    AsPut($04 Or (Reg Shl 3));
    Case O.Scale Of 1 : Md := 0; 2 : Md := 1; 4 : Md := 2; Else Md := 3; End;
    AsPut((Md Shl 6) Or (O.Idx Shl 3) Or 5);
    AsPutD(O.V);
    Exit;
  End;
  If (O.Idx >= 0) Or (O.Base = 4) Then
  Begin
    AsPut((Md Shl 6) Or (Reg Shl 3) Or 4);
    If O.Idx < 0 Then AsPut($24)
    Else
    Begin
      Case O.Scale Of 1 : AsPut((O.Idx Shl 3) Or O.Base); 2 : AsPut($40 Or (O.Idx Shl 3) Or O.Base);
                      4 : AsPut($80 Or (O.Idx Shl 3) Or O.Base); Else AsPut($C0 Or (O.Idx Shl 3) Or O.Base); End;
    End;
  End
  Else AsPut((Md Shl 6) Or (Reg Shl 3) Or O.Base);
  If Md = 1 Then AsPut(O.V) Else If Md = 2 Then AsPutD(O.V);
End;

Procedure AsSize(Sz : LongInt);
Begin
  If Sz = 2 Then AsPut($66);
End;

Function CcIndex(S : String) : LongInt;
Const Names : Array[0..29] Of String[4] = ('o', 'no', 'b', 'c', 'nae', 'nb', 'ae', 'nc', 'z', 'e', 'nz', 'ne', 'be', 'na',
        'a', 'nbe', 's', 'ns', 'p', 'pe', 'np', 'po', 'l', 'nge', 'ge', 'nl', 'le', 'ng', 'g', 'nle');
      Codes : Array[0..29] Of Byte = (0, 1, 2, 2, 2, 3, 3, 3, 4, 4, 5, 5, 6, 6, 7, 7, 8, 9, 10, 10, 11, 11, 12, 12,
        13, 13, 14, 14, 15, 15);
Var K : LongInt;
Begin
  CcIndex := -1;
  For K := 0 To 29 Do If S = Names[K] Then CcIndex := Codes[K];
End;

{ assemble S a l'adresse A dans AsB/AsN ; faux si erreur (AsErr) }
Function Assemble(S : String; A : LongInt) : Boolean;
Var M, Ops, T1, T2 : String; O1, O2 : TOpnd; K, P, Sz, X, Op, Rel, Depth : LongInt; Q : Boolean;
Begin
  Assemble := False;
  AsN := 0; AsErr := '';
  S := Trim(S);
  M := '';
  While (S <> '') And (S[1] <> ' ') Do Begin M := M + LoCase(S[1]); Delete(S, 1, 1); End;
  S := Trim(S);
  If (M = 'rep') Or (M = 'repe') Or (M = 'repz') Or (M = 'repne') Or (M = 'repnz') Then
  Begin
    AsN := 0;
    If M[4] = 'n' Then AsPut($F2) Else AsPut($F3);
    T1 := ''; M := '';
    While (S <> '') And (S[1] <> ' ') Do Begin M := M + LoCase(S[1]); Delete(S, 1, 1); End;
    S := Trim(S);
  End;
  If M = 'db' Then
  Begin
    S := S + ',';
    T1 := ''; Q := False;
    For K := 1 To Length(S) Do
      If S[K] = '''' Then Q := Not Q
      Else If (S[K] = ',') And Not Q Then
      Begin
        T1 := Trim(T1);
        If (Length(T1) >= 1) And (T1[1] = #0) Then
        Begin
          For P := 2 To Length(T1) Do AsPut(Ord(T1[P]));
        End
        Else If T1 <> '' Then
        Begin
          If Not EvalNum(T1, X) Then Begin AsErr := Acc(EvErr); Exit; End;
          AsPut(X);
        End;
        T1 := '';
      End
      Else If Q Then
      Begin
        If T1 = '' Then T1 := #0;
        T1 := T1 + S[K];
      End
      Else T1 := T1 + S[K];
    Assemble := AsN > 0;
    Exit;
  End;
  { deux operandes au plus, separes par une virgule hors des crochets }
  T1 := S; T2 := '';
  Depth := 0;
  For K := 1 To Length(S) Do
    If S[K] = '[' Then Inc(Depth)
    Else If S[K] = ']' Then Dec(Depth)
    Else If (S[K] = ',') And (Depth = 0) Then
    Begin
      T1 := Copy(S, 1, K - 1); T2 := Copy(S, K + 1, 255);
      Break;
    End;
  If Not ParseOpnd(T1, O1) Then Exit;
  If Not ParseOpnd(T2, O2) Then Exit;
  Sz := O1.Sz;
  If Sz = 0 Then Sz := O2.Sz;
  If (O1.K = 1) And (O2.K = 1) And (O1.Sz <> O2.Sz) Then Begin AsErr := 'tailles diff^erentes'; Exit; End;

  { sans operande }
  If O1.K = 0 Then
  Begin
    If M = 'nop' Then AsPut($90) Else If M = 'int3' Then AsPut($CC) Else If M = 'ret' Then AsPut($C3)
    Else If M = 'leave' Then AsPut($C9) Else If (M = 'pushad') Or (M = 'pusha') Then AsPut($60)
    Else If (M = 'popad') Or (M = 'popa') Then AsPut($61) Else If (M = 'pushfd') Or (M = 'pushf') Then AsPut($9C)
    Else If (M = 'popfd') Or (M = 'popf') Then AsPut($9D) Else If M = 'cdq' Then AsPut($99)
    Else If M = 'clc' Then AsPut($F8) Else If M = 'stc' Then AsPut($F9) Else If M = 'cmc' Then AsPut($F5)
    Else If M = 'cli' Then AsPut($FA) Else If M = 'sti' Then AsPut($FB) Else If M = 'cld' Then AsPut($FC)
    Else If M = 'std' Then AsPut($FD) Else If M = 'movsb' Then AsPut($A4) Else If M = 'movsd' Then AsPut($A5)
    Else If M = 'stosb' Then AsPut($AA) Else If M = 'stosd' Then AsPut($AB) Else If M = 'lodsb' Then AsPut($AC)
    Else If M = 'lodsd' Then AsPut($AD) Else If M = 'cmpsb' Then AsPut($A6) Else If M = 'scasb' Then AsPut($AE)
    Else If M = 'hlt' Then AsPut($F4)
    Else Begin AsErr := 'instruction inconnue ou op^erande manquant : ' + M; Exit; End;
    Assemble := True;
    Exit;
  End;

  { sauts et appels }
  If (M = 'jmp') Or (M = 'call') Or (M = 'loop') Or (M = 'jecxz') Or ((M[1] = 'j') And (CcIndex(Copy(M, 2, 5)) >= 0)) Then
  Begin
    If O1.K <> 2 Then
    Begin
      If (M = 'jmp') Or (M = 'call') Then
      Begin
        AsPut($FF);
        If M = 'jmp' Then AsModRM(O1, 4) Else AsModRM(O1, 2);
        Assemble := True;
      End
      Else AsErr := 'destination attendue';
      Exit;
    End;
    If M = 'call' Then
    Begin
      AsPut($E8); AsPutD(O1.V - (A + AsN + 4));
    End
    Else If (M = 'loop') Or (M = 'jecxz') Then
    Begin
      If M = 'loop' Then AsPut($E2) Else AsPut($E3);
      Rel := O1.V - (A + AsN + 1);
      If (Rel < -128) Or (Rel > 127) Then Begin AsErr := 'destination trop loin'; Exit; End;
      AsPut(Rel);
    End
    Else
    Begin
      Rel := O1.V - (A + AsN + 2);
      If M = 'jmp' Then
      Begin
        If (Rel >= -128) And (Rel <= 127) Then Begin AsPut($EB); AsPut(Rel); End
        Else Begin AsPut($E9); AsPutD(O1.V - (A + AsN + 4)); End;
      End
      Else
      Begin
        Op := CcIndex(Copy(M, 2, 5));
        If (Rel >= -128) And (Rel <= 127) Then Begin AsPut($70 + Op); AsPut(Rel); End
        Else Begin AsPut($0F); AsPut($80 + Op); AsPutD(O1.V - (A + AsN + 4)); End;
      End;
    End;
    Assemble := True;
    Exit;
  End;

  If (M = 'int') And (O1.K = 2) Then
  Begin
    If O1.V = 3 Then AsPut($CC) Else Begin AsPut($CD); AsPut(O1.V); End;
    Assemble := True;
    Exit;
  End;
  If (M = 'ret') And (O1.K = 2) Then
  Begin
    AsPut($C2); AsPut(O1.V); AsPut(O1.V Shr 8);
    Assemble := True;
    Exit;
  End;

  If (M = 'push') Or (M = 'pop') Then
  Begin
    If (O1.K = 1) And (O1.Sz = 4) Then
    Begin
      If M = 'push' Then AsPut($50 + O1.R) Else AsPut($58 + O1.R);
    End
    Else If (O1.K = 2) And (M = 'push') Then
    Begin
      If (O1.V >= -128) And (O1.V <= 127) Then Begin AsPut($6A); AsPut(O1.V); End
      Else Begin AsPut($68); AsPutD(O1.V); End;
    End
    Else If O1.K = 3 Then
    Begin
      If M = 'push' Then Begin AsPut($FF); AsModRM(O1, 6); End Else Begin AsPut($8F); AsModRM(O1, 0); End;
    End
    Else Begin AsErr := 'op^erande incorrect'; Exit; End;
    Assemble := True;
    Exit;
  End;

  If (M = 'inc') Or (M = 'dec') Or (M = 'not') Or (M = 'neg') Or (M = 'mul') Or (M = 'imul') Or
     (M = 'div') Or (M = 'idiv') Then
  Begin
    If (O1.K = 2) Or (O2.K <> 0) Then Begin AsErr := 'op^erande incorrect'; Exit; End;
    If Sz = 0 Then Begin AsErr := 'taille inconnue (byte ptr, dword ptr)'; Exit; End;
    AsSize(Sz);
    If ((M = 'inc') Or (M = 'dec')) And (O1.K = 1) And (Sz <> 1) Then
    Begin
      If M = 'inc' Then AsPut($40 + O1.R) Else AsPut($48 + O1.R);
    End
    Else If (M = 'inc') Or (M = 'dec') Then
    Begin
      If Sz = 1 Then AsPut($FE) Else AsPut($FF);
      If M = 'inc' Then AsModRM(O1, 0) Else AsModRM(O1, 1);
    End
    Else
    Begin
      If Sz = 1 Then AsPut($F6) Else AsPut($F7);
      If M = 'not' Then K := 2 Else If M = 'neg' Then K := 3 Else If M = 'mul' Then K := 4
      Else If M = 'imul' Then K := 5 Else If M = 'div' Then K := 6 Else K := 7;
      AsModRM(O1, K);
    End;
    Assemble := True;
    Exit;
  End;

  Op := -1;
  For K := 0 To 7 Do If M = Grp1[K] Then Op := K;
  If Op >= 0 Then
  Begin
    If Sz = 0 Then Begin AsErr := 'taille inconnue (byte ptr, dword ptr)'; Exit; End;
    AsSize(Sz);
    If O2.K = 2 Then
    Begin
      If O1.K = 2 Then Begin AsErr := 'op^erande incorrect'; Exit; End;
      If Sz = 1 Then Begin AsPut($80); AsModRM(O1, Op); AsPut(O2.V); End
      Else If (O2.V >= -128) And (O2.V <= 127) Then Begin AsPut($83); AsModRM(O1, Op); AsPut(O2.V); End
      Else
      Begin
        AsPut($81); AsModRM(O1, Op);
        If Sz = 2 Then Begin AsPut(O2.V); AsPut(O2.V Shr 8); End Else AsPutD(O2.V);
      End;
    End
    Else If O2.K = 1 Then
    Begin
      If Sz = 1 Then AsPut(Op * 8) Else AsPut(Op * 8 + 1);
      AsModRM(O1, O2.R);
    End
    Else If (O2.K = 3) And (O1.K = 1) Then
    Begin
      If Sz = 1 Then AsPut(Op * 8 + 2) Else AsPut(Op * 8 + 3);
      AsModRM(O2, O1.R);
    End
    Else Begin AsErr := 'op^erandes incorrects'; Exit; End;
    Assemble := True;
    Exit;
  End;

  If M = 'mov' Then
  Begin
    If Sz = 0 Then Begin AsErr := 'taille inconnue (byte ptr, dword ptr)'; Exit; End;
    AsSize(Sz);
    If (O1.K = 1) And (O2.K = 2) Then
    Begin
      If Sz = 1 Then Begin AsPut($B0 + O1.R); AsPut(O2.V); End
      Else If Sz = 2 Then Begin AsPut($B8 + O1.R); AsPut(O2.V); AsPut(O2.V Shr 8); End
      Else Begin AsPut($B8 + O1.R); AsPutD(O2.V); End;
    End
    Else If (O1.K = 3) And (O2.K = 2) Then
    Begin
      If Sz = 1 Then Begin AsPut($C6); AsModRM(O1, 0); AsPut(O2.V); End
      Else
      Begin
        AsPut($C7); AsModRM(O1, 0);
        If Sz = 2 Then Begin AsPut(O2.V); AsPut(O2.V Shr 8); End Else AsPutD(O2.V);
      End;
    End
    Else If O2.K = 1 Then
    Begin
      If Sz = 1 Then AsPut($88) Else AsPut($89);
      AsModRM(O1, O2.R);
    End
    Else If (O1.K = 1) And (O2.K = 3) Then
    Begin
      If Sz = 1 Then AsPut($8A) Else AsPut($8B);
      AsModRM(O2, O1.R);
    End
    Else Begin AsErr := 'op^erandes incorrects'; Exit; End;
    Assemble := True;
    Exit;
  End;

  If M = 'test' Then
  Begin
    If Sz = 0 Then Begin AsErr := 'taille inconnue'; Exit; End;
    AsSize(Sz);
    If O2.K = 2 Then
    Begin
      If Sz = 1 Then Begin AsPut($F6); AsModRM(O1, 0); AsPut(O2.V); End
      Else Begin AsPut($F7); AsModRM(O1, 0); If Sz = 2 Then Begin AsPut(O2.V); AsPut(O2.V Shr 8); End Else AsPutD(O2.V); End;
    End
    Else If O2.K = 1 Then Begin If Sz = 1 Then AsPut($84) Else AsPut($85); AsModRM(O1, O2.R); End
    Else If (O1.K = 1) And (O2.K = 3) Then Begin If Sz = 1 Then AsPut($84) Else AsPut($85); AsModRM(O2, O1.R); End
    Else Begin AsErr := 'op^erandes incorrects'; Exit; End;
    Assemble := True;
    Exit;
  End;

  If M = 'xchg' Then
  Begin
    AsSize(Sz);
    If O2.K = 1 Then Begin If Sz = 1 Then AsPut($86) Else AsPut($87); AsModRM(O1, O2.R); End
    Else If (O1.K = 1) And (O2.K = 3) Then Begin If Sz = 1 Then AsPut($86) Else AsPut($87); AsModRM(O2, O1.R); End
    Else Begin AsErr := 'op^erandes incorrects'; Exit; End;
    Assemble := True;
    Exit;
  End;

  If M = 'lea' Then
  Begin
    If (O1.K <> 1) Or (O2.K <> 3) Then Begin AsErr := 'lea registre, [m^emoire]'; Exit; End;
    AsPut($8D); AsModRM(O2, O1.R);
    Assemble := True;
    Exit;
  End;

  Op := -1;
  For K := 0 To 7 Do If (M = Grp2[K]) And (K <> 6) Then Op := K;
  If M = 'sal' Then Op := 4;
  If Op >= 0 Then
  Begin
    If Sz = 0 Then Begin AsErr := 'taille inconnue'; Exit; End;
    AsSize(Sz);
    If (O2.K = 1) And (O2.Sz = 1) And (O2.R = 1) Then
    Begin
      If Sz = 1 Then AsPut($D2) Else AsPut($D3);
      AsModRM(O1, Op);
    End
    Else If (O2.K = 0) Or ((O2.K = 2) And (O2.V = 1)) Then
    Begin
      If Sz = 1 Then AsPut($D0) Else AsPut($D1);
      AsModRM(O1, Op);
    End
    Else If O2.K = 2 Then
    Begin
      If Sz = 1 Then AsPut($C0) Else AsPut($C1);
      AsModRM(O1, Op);
      AsPut(O2.V);
    End
    Else Begin AsErr := 'op^erandes incorrects'; Exit; End;
    Assemble := True;
    Exit;
  End;
  AsErr := 'instruction inconnue : ' + M;
End;

{ ==================================================================== }
{ Partie 12 - Points d'arret, execution                                }
{ ==================================================================== }
{ Les points d'arret de code sont des INT 3 (CCh) poses dans l'image du
  programme au moment de repartir (InsertBps) et retires des qu'il
  s'arrete (RemoveBps) : la memoire montree est toujours celle du
  programme. Le point d'arret materiel (DR0, execution, KrnTaskCtl 70)
  sert au point d'arret temporaire hors de l'image (code partage d'une
  DLL) ou, sinon, au premier point d'arret materiel actif ; le noyau le
  retire quand il est atteint, on le repose a chaque reprise.
  Les points d'arret globaux (memoire changee, expression vraie) font
  executer le programme instruction par instruction (pas a pas du
  processeur) et verifient la condition apres chacune ; les appels de
  DLL et du noyau sont executes a pleine vitesse (point d'arret sur
  l'adresse de retour). C'est lent, comme dans l'original.
  Chaque point d'arret a une condition (expression : arret seulement si
  elle est vraie), un nombre de passages et une action : arreter,
  ecrire une expression dans le journal, ou executer une expression
  (affectation : cible := valeur) puis continuer. }

Const
  bkCode = 0; bkHw = 1; bkMem = 2; bkExpr = 3;
  baBreak = 0; baLog = 1; baExec = 2;

Var
  SwapActive : Boolean;      { l'ecran utilisateur est montre }
  StepCount : LongInt;
  RunMsg : String;

{ journal (fenetre Log) }
Procedure JLog(S : String);
Var K : LongInt;
Begin
  If TestMode Then Log('  ' + S);
  If Not LogOn Then Exit;
  If NLog >= MaxLog Then
  Begin
    For K := 1 To MaxLog - 1 Do LogT[K - 1] := LogT[K];
    NLog := MaxLog - 1;
  End;
  LogT[NLog] := Copy(S, 1, 78);
  Inc(NLog);
  If LogFileOn Then
  Begin
    {$I-} WriteLn(LogFile, S); {$I+}
    If IOResult <> 0 Then LogFileOn := False;
  End;
End;

Function InImage(A : LongInt) : Boolean;
Begin
  InImage := (A >= ImgBase) And (A < ImgBase + ImgSize);
End;

{ point d'arret de code ou materiel a l'adresse A ; -1 }
Function BpIndex(A : LongInt) : LongInt;
Var I : LongInt;
Begin
  BpIndex := -1;
  For I := 0 To BpN - 1 Do
    If (BpA[I] = A) And (BpKind[I] <= bkHw) Then
    Begin
      BpIndex := I;
      Exit;
    End;
End;

Function ActiveBpAt(A : LongInt) : Boolean;
Var I : LongInt;
Begin
  I := BpIndex(A);
  ActiveBpAt := (I >= 0) And BpOn[I];
End;

Function HaveGlobals : Boolean;
Var I : LongInt;
Begin
  HaveGlobals := False;
  For I := 0 To BpN - 1 Do
    If BpOn[I] And (BpKind[I] >= bkMem) Then HaveGlobals := True;
End;

{ adresse a mettre dans DR0 pour cette reprise (0 : aucune) }
Function HwArmAddr : LongInt;
Var I : LongInt;
Begin
  HwArmAddr := 0;
  If (TmpBp <> -1) And Not InImage(TmpBp) And Not ActiveBpAt(TmpBp) Then
  Begin
    HwArmAddr := TmpBp;
    Exit;
  End;
  For I := 0 To BpN - 1 Do
    If BpOn[I] And ((BpKind[I] = bkHw) Or ((BpKind[I] = bkCode) And Not InImage(BpA[I]))) Then
    Begin
      HwArmAddr := BpA[I];
      Exit;
    End;
End;

Procedure InsertBps;
Var I, H : LongInt; B : Byte;
Begin
  If BpIn Or (Pid = 0) Then Exit;
  B := $CC;
  For I := 0 To BpN - 1 Do
    If BpOn[I] And (BpKind[I] = bkCode) And InImage(BpA[I]) Then
    Begin
      If ReadMem(BpA[I], 1, LongInt(@BpOrig[I])) = 1 Then Dummy := WriteMem(BpA[I], 1, LongInt(@B))
      Else BpOn[I] := False;
    End;
  If (TmpBp <> -1) And InImage(TmpBp) And Not ActiveBpAt(TmpBp) Then
  Begin
    If ReadMem(TmpBp, 1, LongInt(@BpOrig[MaxBp])) = 1 Then Dummy := WriteMem(TmpBp, 1, LongInt(@B))
    Else TmpBp := -1;
  End;
  H := HwArmAddr;
  If H <> 0 Then Dummy := KDbg(70, Pid, H, 0);
  BpIn := True;
End;

Procedure RemoveBps;
Var I : LongInt;
Begin
  If Not BpIn Then Exit;
  BpIn := False;
  If Pid = 0 Then Exit;
  Dummy := KDbg(70, Pid, 0, 0);
  If (TmpBp <> -1) And InImage(TmpBp) And Not ActiveBpAt(TmpBp) Then
    Dummy := WriteMem(TmpBp, 1, LongInt(@BpOrig[MaxBp]));
  For I := BpN - 1 DownTo 0 Do
    If BpOn[I] And (BpKind[I] = bkCode) And InImage(BpA[I]) Then
      Dummy := WriteMem(BpA[I], 1, LongInt(@BpOrig[I]));
  RcLen := 0; CdLen := 0;
End;

Function EventName(E : LongInt) : String;
Begin
  Case E Of
    256 : EventName := Acc('Point d''entr^ee du programme');
    1 : EventName := 'Pas';
    3 : EventName := Acc('Point d''arr^xt');
    0 : EventName := Acc('Exception 00h : division par z^ero');
    4 : EventName := Acc('Exception 04h : d^ebordement (INTO)');
    5 : EventName := 'Exception 05h : limite (BOUND)';
    6 : EventName := 'Exception 06h : instruction invalide';
    7 : EventName := 'Exception 07h : coprocesseur absent';
    8 : EventName := 'Exception 08h : double faute';
    10 : EventName := 'Exception 0Ah : TSS invalide';
    11 : EventName := 'Exception 0Bh : segment absent';
    12 : EventName := 'Exception 0Ch : faute de pile';
    13 : EventName := Acc('Exception 0Dh : protection g^en^erale');
    14 : EventName := Acc('Exception 0Eh : d^efaut de page');
    16 : EventName := 'Exception 10h : erreur du coprocesseur';
    17 : EventName := 'Exception 11h : alignement';
  Else
    EventName := 'Exception ' + HexDig(E, 2) + 'h';
  End;
End;

Function CondTrue(Cc, Fl : LongInt) : Boolean;
Var C, Zf, Sf, Of_, Pf, R : Boolean;
Begin
  C := (Fl And 1) <> 0; Zf := (Fl And $40) <> 0; Sf := (Fl And $80) <> 0;
  Of_ := (Fl And $800) <> 0; Pf := (Fl And 4) <> 0;
  Case Cc Shr 1 Of
    0 : R := Of_;
    1 : R := C;
    2 : R := Zf;
    3 : R := C Or Zf;
    4 : R := Sf;
    5 : R := Pf;
    6 : R := Sf <> Of_;
  Else
    R := Zf Or (Sf <> Of_);
  End;
  If (Cc And 1) <> 0 Then R := Not R;
  CondTrue := R;
End;

Procedure ReadRegs;
Begin
  If Pid <> 0 Then Dummy := KDbg(62, Pid, LongInt(@Regs), 0);
End;

Procedure WriteRegs;
Begin
  If Pid <> 0 Then
  Begin
    Dummy := KDbg(63, Pid, LongInt(@Regs), 0);
    Dummy := KDbg(62, Pid, LongInt(@Regs), 0);
  End;
End;

{ etat du coprocesseur du programme arrete (KrnTaskCtl 71) }
Procedure ReadFpu;
Begin
  FpuOk := False;
  If (Pid = 0) Or (DState <> 2) Then Exit;
  FpuOk := KDbg(71, Pid, LongInt(@FpuB), 0) = 108;
End;

Procedure WriteFpu;
Begin
  If (Pid = 0) Or (DState <> 2) Or Not FpuOk Then Exit;
  Dummy := KDbg(72, Pid, LongInt(@FpuB), 0);
  ReadFpu;
End;

{ condition, passages et action d'un point d'arret atteint : vrai si le
  programme doit rester arrete }
Function BpTrigger(I : LongInt) : Boolean;
Var X : LongInt; Msg : String; P : LongInt;
Begin
  BpTrigger := False;
  If (I < 0) Or (I >= BpN) Then Exit;
  If BpCond[I] <> '' Then
  Begin
    If Not EvalNum(BpCond[I], X) Then
    Begin
      JLog(Acc('Condition incorrecte (') + BpCond[I] + ') : ' + Acc(EvErr));
      BpTrigger := True;
      Exit;
    End;
    If X = 0 Then Exit;
  End;
  Inc(BpCount[I]);
  If BpCount[I] < BpPass[I] Then Exit;
  Case BpAct[I] Of
    baLog : JLog(BpExpr[I] + ' = ' + EvalText(BpExpr[I]));
    baExec :
      Begin
        P := Pos(':=', BpExpr[I]);
        If P > 0 Then
        Begin
          If Not AssignExpr(Copy(BpExpr[I], 1, P - 1), Copy(BpExpr[I], P + 2, 60), Msg) Then
            JLog(Acc('Action : ') + Msg);
        End
        Else JLog(BpExpr[I] + ' = ' + EvalText(BpExpr[I]));
      End;
  Else
    BpTrigger := True;
  End;
End;

{ attendre un etat (Ms : limite en millisecondes, 0 : sans limite ; la
  touche Ctrl+Break arrete le programme) ; rend 1 arrete (Ev), 2 termine
  (Ev : code de sortie), 0 toujours en cours }
Function PollBreak : Boolean;
Var Kb : Array[0..15] Of Byte;
Begin
  PollBreak := False;
  If TestMode Then Exit;
  If KKbdCtl(11, 0) = 1 Then PollBreak := True;
  If (Hcon <> 0) And (ConKbd <> 0) Then
  Begin
    { fenetre OS/2 : file de la console (le programme lit, lui, KbdCharIn) }
    FillChar(Kb, SizeOf(Kb), 0);
    While WinConsoleReadKeyEvent(Hcon, LongInt(@Kb), 0) = 0 Do
    Begin
      If ((Kb[2] And $40) <> 0) And ((Kb[4] And 4) <> 0) And
         ((Kb[0] = 3) Or (Kb[1] = $46) Or (Kb[1] = $2E)) Then PollBreak := True;
      FillChar(Kb, SizeOf(Kb), 0);
    End;
  End;
End;

Function WaitRun(Ms : LongInt; Var Ev : LongInt) : LongInt;
Var S, T0, N : LongInt;
Begin
  T0 := KTicks; N := 0;
  Repeat
    Ev := 0;
    S := KDbg(61, Pid, LongInt(@Ev), 0);
    If S <> 0 Then Break;
    If (Ms > 0) And (KTicks - T0 >= Ms) Then Break;
    Inc(N);
    If N < 50 Then Dummy := KDbg(0, 0, 0, 0) Else Dummy := DosSleep(5);
    If (N Mod 8) = 0 Then
      If PollBreak And Not Pausing Then
      Begin
        Dummy := KDbg(67, Pid, 0, 0);
        Pausing := True;
      End;
  Until False;
  If S < 0 Then
  Begin
    S := 2; Ev := 0;
  End;
  WaitRun := S;
End;

Procedure Terminated(Code : LongInt);
Begin
  BpIn := False;
  ExitCode := Code;
  DState := 3;
  Pid := 0;
  StopMsg := Acc('Le programme s''est termin^e (code de sortie ') + IStr(Code) + ').';
  JLog(StopMsg);
End;

Procedure SyncAfterStop; Forward;

Procedure SnapRegs;
Begin
  Move(Regs, OldRegs, SizeOf(Regs));
  HaveOld := True;
End;

{ ligne de l'historique : l'instruction a EIP, avant de l'executer }
Procedure HistAdd;
Var K : LongInt;
Begin
  If (Pid = 0) Or (DState <> 2) Then Exit;
  If NHist >= MaxHist Then
  Begin
    For K := 1 To MaxHist - 1 Do
    Begin
      HistA[K - 1] := HistA[K];
      Move(HistR[K], HistR[K - 1], SizeOf(HistR[K]));
      HistT[K - 1] := HistT[K];
    End;
    NHist := MaxHist - 1;
  End;
  HistA[NHist] := Regs[8];
  For K := 0 To 9 Do HistR[NHist, K] := Regs[K];
  If CodeAt(Regs[8]) Then
  Begin
    Dummy := Disasm(Regs[8]);
    HistT[NHist] := Copy(PlainText(DText), 1, 40);
  End
  Else HistT[NHist] := '???';
  Inc(NHist);
End;

{ le programme vient de s'arreter (S, Ev de WaitRun) : vrai s'il reste
  arrete (faux : un point d'arret a demande de continuer) }
Function HandleStop(S, Ev : LongInt) : Boolean;
Var I : LongInt; Txt : String;
Begin
  HandleStop := True;
  If S = 2 Then
  Begin
    Terminated(Ev);
    Exit;
  End;
  If S <> 1 Then Exit;
  RemoveBps;
  ReadRegs;
  LastEv := Regs[14];
  If LastEv < 0 Then LastEv := Ev;
  DState := 2;
  { point d'arret temporaire (F4, F8, Alt+F8, Alt+F9) : un pas }
  If (LastEv = 3) And (TmpBp = Regs[8]) And Not ActiveBpAt(Regs[8]) Then LastEv := 1;
  TmpBp := -1;
  If Not SymOk Then LoadSymbols;
  RcLen := 0; CdLen := 0;
  If (LastEv = 3) Then
  Begin
    I := BpIndex(Regs[8]);
    If (I >= 0) And BpOn[I] Then
    Begin
      If Not BpTrigger(I) Then
      Begin
        HandleStop := False;
        Exit;
      End;
      StopMsg := Acc('Point d''arr^xt n'#248' ') + IStr(I + 1) + Acc(' ^a ') + Hex8(Regs[8]);
    End
    Else StopMsg := EventName(3) + Acc(' ^a ') + Hex8(Regs[8]);
  End
  Else If (LastEv = 1) And Pausing Then
  Begin
    StopMsg := Acc('Arr^xt demand^e (Ctrl+Break) ^a ') + Hex8(Regs[8]);
    BreakHit := True;
  End
  Else StopMsg := EventName(LastEv) + Acc(' ^a ') + Hex8(Regs[8]);
  Pausing := False;
  Txt := SymNear(Regs[8], $FFFF);
  If Txt <> '' Then StopMsg := StopMsg + ' (' + Txt + ')';
  If (LastEv <> 1) Or (RunMsg <> '') Then JLog(StopMsg);
  If (LastEv <> 1) And (LastEv <> 3) And (LastEv <> 256) Then
  Begin
    If LastEv = 14 Then StopMsg := StopMsg + ', CR2 = ' + Hex8(Regs[15]);
    StopMsg := StopMsg + '. ' + Acc('Le programme sera termin^e si son ex^ecution reprend.');
  End;
End;

{ un pas du processeur sans les points d'arret ; rend S (WaitRun) }
Function RawStep(Var Ev : LongInt) : LongInt;
Begin
  RawStep := 2;
  If (Pid = 0) Or (DState <> 2) Then Exit;
  DState := 1;
  Dummy := KDbg(66, Pid, 1, 0);
  RawStep := WaitRun(0, Ev);
End;

{ reprise a pleine vitesse (points d'arret poses) ; rend S }
Function RawRun(Var Ev : LongInt) : LongInt;
Var S : LongInt;
Begin
  RawRun := 2;
  If (Pid = 0) Or (DState <> 2) Then Exit;
  { sur un point d'arret (ou sur DR0) : un pas sans eux d'abord }
  If ActiveBpAt(Regs[8]) Or ((HwArmAddr <> 0) And (HwArmAddr = Regs[8])) Then
  Begin
    S := RawStep(Ev);
    If (S <> 1) Or (Ev <> 1) Then
    Begin
      RawRun := S;
      Exit;
    End;
    DState := 2;
    ReadRegs;
    If (TmpBp <> -1) And (Regs[8] = TmpBp) Then
    Begin
      RawRun := 1; Ev := 3;
      Exit;
    End;
  End;
  InsertBps;
  DState := 1;
  Dummy := KDbg(66, Pid, 0, 0);
  RawRun := WaitRun(0, Ev);
End;

Procedure SwapIn;
Begin
  If (OptSwap = 0) Or SwapActive Then Exit;
  ShowUserScreen;
  SwapActive := True;
End;

Procedure SwapOut;
Begin
  If SwapActive Then
  Begin
    SaveUserScreen;
    SwapActive := False;
  End;
  Invalidate;
End;

Procedure ShowRunning(S : String);
Begin
  RunMsg := S;
  If SwapActive Or TestMode Then Exit;
  StatusInfo := S;
  DrawStatus;
  DrawIndicator;
  Flush;
End;

Function SameMem(A, B, N : LongInt) : Boolean;
Var K : LongInt;
Begin
  SameMem := False;
  For K := 0 To N - 1 Do If RdB(A + K) <> RdB(B + K) Then Exit;
  SameMem := True;
End;

{ execution avec points d'arret globaux : pas a pas du processeur }
Function RunGlobal(Var Ev : LongInt) : LongInt;
Var S, I, K, Ret, X : LongInt; Hit : Boolean; Buf : Array[0..15] Of Byte;
Begin
  RunGlobal := 2;
  For I := 0 To BpN - 1 Do
    If BpOn[I] And (BpKind[I] = bkMem) Then
      Dummy := ReadSafe(BpA[I], BpLen[I], LongInt(@BpSnap[I]));
  StepCount := 0;
  Repeat
    If OptFullHist Then HistAdd;
    S := RawStep(Ev);
    If (S <> 1) Or (Ev <> 1) Then
    Begin
      RunGlobal := S;
      Exit;
    End;
    DState := 2;
    ReadRegs;
    Inc(StepCount);
    { dans une DLL ou le noyau : jusqu'au retour a pleine vitesse }
    If Not InImage(Regs[8]) Then
    Begin
      Ret := 0;
      If (ReadMem(Regs[7], 4, LongInt(@Ret)) = 4) And InImage(Ret) Then
      Begin
        TmpBp := Ret;
        S := RawRun(Ev);
        If S <> 1 Then
        Begin
          RunGlobal := S;
          Exit;
        End;
        DState := 2;
        ReadRegs;
        If Regs[8] <> TmpBp Then
        Begin
          { arrete ailleurs (point d'arret, exception) }
          RunGlobal := S;
          Exit;
        End;
        RemoveBps;
        TmpBp := -1;
      End;
    End;
    Hit := False;
    For I := 0 To BpN - 1 Do
    Begin
      If Not BpOn[I] Then Continue;
      Case BpKind[I] Of
        bkCode, bkHw : If BpA[I] = Regs[8] Then Hit := Hit Or BpTrigger(I);
        bkMem :
          Begin
            K := ReadSafe(BpA[I], BpLen[I], LongInt(@Buf));
            If (K = BpLen[I]) And Not SameMem(LongInt(@Buf), LongInt(@BpSnap[I]), K) Then
            Begin
              Move(Buf, BpSnap[I], K);
              If BpTrigger(I) Then
              Begin
                Hit := True;
                StopMsg := Acc('M^emoire chang^ee ^a ') + Hex8(BpA[I]) + Acc(' (point d''arr^xt n'#248' ') + IStr(I + 1) + ')';
              End;
            End;
          End;
        bkExpr :
          If EvalNum(BpExpr[I], X) And (X <> 0) Then
            If BpTrigger(I) Then
            Begin
              Hit := True;
              StopMsg := Acc('Expression vraie : ') + BpExpr[I] + Acc(' (point d''arr^xt n'#248' ') + IStr(I + 1) + ')';
            End;
      End;
    End;
    If Hit Then
    Begin
      RunGlobal := 4;      { arret par un point d'arret global }
      Exit;
    End;
    If (StepCount And 255) = 0 Then
    Begin
      If PollBreak Then
      Begin
        RunGlobal := 5;
        Exit;
      End;
      ShowRunning(Acc('Ex^ecution pas ^a pas (points d''arr^xt globaux) : ') + IStr(StepCount) + ' instructions');
    End;
  Until False;
End;

{ Ctrl+Break arrete le fil la ou il est : souvent dans le noyau (le
  noyau pose TF dans les drapeaux sauves par CtxSwitch : le fil s'arrete
  a la reprise, dans le noyau). On cherche alors sur la pile l'adresse ou
  le programme reprendra : cadre d'interruption (EIP, CS, EFLAGS) ou
  adresse de retour d'un CALL, dans le code du programme ; -1 }
Function UserResume : LongInt;
Var K, V, C, F, N, L : LongInt;
Begin
  UserResume := -1;
  For K := 0 To 1023 Do
  Begin
    V := 0; C := 0; F := 0;
    If Not MemRd(Regs[7] + K * 4, 4, V) Then Exit;
    If (V >= CodeLo) And (V < CodeHi) Then
    Begin
      If MemRd(Regs[7] + K * 4 + 4, 4, C) And MemRd(Regs[7] + K * 4 + 8, 4, F) Then
        If ((C And $FFFF) = (Regs[10] And $FFFF)) And ((F And 2) <> 0) And ((F And $FFC00000) = 0) Then
        Begin
          UserResume := V;
          Exit;
        End;
      For L := 2 To 7 Do
        If (V - L >= CodeLo) And CodeAt(V - L) Then
        Begin
          N := Disasm(V - L);
          If (N = L) And DIsCall Then
          Begin
            UserResume := V;
            Exit;
          End;
        End;
    End;
  End;
End;

{ executer : Mode 0 Run, 1 jusqu'a TmpBp (deja pose) ; Swap : ecran
  utilisateur ; termine par SyncAfterStop }
Procedure DoRun(Swap : Boolean);
Var S, Ev, A : LongInt; Again : Boolean;
Begin
  If (Pid = 0) Or (DState <> 2) Then Exit;
  SnapRegs;
  If Swap Or (OptSwap = 2) Then SwapIn;
  ShowRunning(Acc('Ex^ecution...  (Ctrl+Break : arr^xt)'));
  Pausing := False;
  Dummy := KKbdCtl(11, 1);
  Repeat
    Again := False;
    If HaveGlobals And (TmpBp = -1) Then
    Begin
      S := RunGlobal(Ev);
      If S = 4 Then
      Begin
        DState := 2;
        LastEv := 3;
        S := 0;
      End
      Else If S = 5 Then
      Begin
        DState := 2;
        LastEv := 1;
        StopMsg := Acc('Arr^xt demand^e (Ctrl+Break) ^a ') + Hex8(Regs[8]);
        S := 0;
      End;
    End
    Else S := RawRun(Ev);
    BreakHit := False;
    If S <> 0 Then Again := Not HandleStop(S, Ev);
    { Ctrl+Break dans le noyau : jusqu'au retour dans le programme }
    If (Not Again) And BreakHit And (DState = 2) And Not InImage(Regs[8]) Then
    Begin
      A := UserResume;
      If A <> -1 Then
      Begin
        JLog(StopMsg + Acc(' (noyau) : jusqu''au retour dans le programme, ') + Hex8(A));
        TmpBp := A;
        S := RawRun(Ev);
        If S <> 0 Then Again := Not HandleStop(S, Ev);
        If (DState = 2) And (Regs[8] = A) Then
          StopMsg := Acc('Arr^xt demand^e (Ctrl+Break) ^a ') + Hex8(A) + ' (' + SymNear(A, $FFFF) + ')';
      End;
    End;
  Until Not Again;
  RunMsg := '';
  SwapOut;
  SyncAfterStop;
End;

{ un pas (F7 : Into vrai) ou un pas qui saute les appels (F8) }
Procedure DoTrace(Into : Boolean);
Var S, Ev, N : LongInt; Over : Boolean;
Begin
  If (Pid = 0) Or (DState <> 2) Then Exit;
  SnapRegs;
  HistAdd;
  Over := False;
  If Not Into And CodeAt(Regs[8]) Then
  Begin
    N := Disasm(Regs[8]);
    If DIsCall Or (DBuf[0] = $F3) Or (DBuf[0] = $F2) Or ((DBuf[0] >= $E0) And (DBuf[0] <= $E2)) Or (DBuf[0] = $CD) Then
    Begin
      Over := True;
      TmpBp := Regs[8] + N;
    End;
  End;
  If Over Then
  Begin
    DoRun(OptSwap = 1);
    Exit;
  End;
  If OptSwap = 2 Then SwapIn;
  S := RawStep(Ev);
  If S = 1 Then Dummy := HandleStop(S, Ev) Else If S = 2 Then Terminated(Ev)
  Else
  Begin
    { l'instruction ne rend pas la main (attente dans le noyau) }
    DState := 1;
    DoRun(True);
    Exit;
  End;
  SwapOut;
  SyncAfterStop;
End;

{ jusqu'a l'adresse A (F4, Alt+F9) }
Procedure DoGoTo(A : LongInt);
Begin
  If (Pid = 0) Or (DState <> 2) Then Exit;
  If A = Regs[8] Then
  Begin
    DoTrace(True);
    Exit;
  End;
  TmpBp := A;
  DoRun(OptSwap >= 1);
End;

{ jusqu'au retour (Alt+F8) : adresse de retour du cadre EBP, ou [ESP] au
  debut de la procedure }
Function ReturnAddr : LongInt;
Var A, V : LongInt;
Begin
  ReturnAddr := 0;
  A := Regs[6] + 4;
  If CodeAt(Regs[8]) Then
  Begin
    If DBuf[0] = $55 Then A := Regs[7]                         { push ebp }
    Else If (DBuf[0] = $89) And (DBuf[1] = $E5) Then A := Regs[7] + 4   { mov ebp,esp }
    Else If (DBuf[0] = $8B) And (DBuf[1] = $EC) Then A := Regs[7] + 4;
  End;
  V := 0;
  If ReadMem(A, 4, LongInt(@V)) = 4 Then ReturnAddr := V;
End;

Procedure DoUntilReturn;
Var A : LongInt;
Begin
  If (Pid = 0) Or (DState <> 2) Then Exit;
  If CodeAt(Regs[8]) And ((DBuf[0] = $C3) Or (DBuf[0] = $C2)) Then
  Begin
    DoTrace(True);
    Exit;
  End;
  A := ReturnAddr;
  If A = 0 Then
  Begin
    StopMsg := Acc('Adresse de retour illisible (EBP = ') + Hex8(Regs[6]) + ')';
    Exit;
  End;
  TmpBp := A;
  DoRun(OptSwap >= 1);
End;

{ retour arriere : les registres de la derniere ligne de l'historique }
Function DoBackTrace(ToIdx : LongInt) : Boolean;
Var K : LongInt;
Begin
  DoBackTrace := False;
  If (Pid = 0) Or (DState <> 2) Or (NHist = 0) Then Exit;
  If (ToIdx < 0) Or (ToIdx >= NHist) Then ToIdx := NHist - 1;
  SnapRegs;
  For K := 0 To 9 Do Regs[K] := HistR[ToIdx, K];
  WriteRegs;
  NHist := ToIdx;
  StopMsg := Acc('Retour arri^gre ^a ') + Hex8(Regs[8]) + Acc(' (registres seulement : la m^emoire n''est pas restaur^ee)');
  JLog(StopMsg);
  DoBackTrace := True;
End;

Procedure KillDebuggee;
Begin
  If (Pid <> 0) And ((DState = 1) Or (DState = 2)) Then
  Begin
    RemoveBps;
    Dummy := KDbg(68, Pid, 0, 0);
    Dummy := DosSleep(30);
  End;
  Pid := 0;
  BpIn := False;
  If DState <> 0 Then DState := 3;
End;

{ lancer ExePath sous le debogueur ; il s'arrete a son point d'entree }
Function StartDebug : Boolean;
Var Obj : Array[0..63] Of Byte; Res, Info : Array[0..7] Of LongInt; Rc, S, Ev, K : LongInt; Nm : String;
Begin
  StartDebug := False;
  KillDebuggee;
  DState := 0;
  If ExePath = '' Then Exit;
  Nm := NameOf(ExePath);
  SetArgs(Nm, ExeArgs);
  Res[0] := 0; Res[1] := 0;
  If Not TestMode Then SwapIn;
  Rc := DosExecPgm(LongInt(@Obj), 64, 3, LongInt(@ArgBuf), 0, LongInt(@Res), Z(ExePath));
  If Rc <> 0 Then
  Begin
    SwapOut;
    StopMsg := Acc('Impossible de lancer ') + ExePath + ' (erreur ' + IStr(Rc) + ').';
    JLog(StopMsg);
    Exit;
  End;
  Pid := Res[0];
  ModName := UpStr(NoExt(Nm));
  FillChar(Info, SizeOf(Info), 0);
  Dummy := KDbg(69, Pid, LongInt(@Info), 0);
  ImgEntry := Info[0]; ImgBase := Info[1]; ImgSize := Info[2]; ImgPhys := Info[3]; ImgLx := Info[4];
  If ImgBase = 0 Then ImgBase := $400000;
  CodeLo := ImgBase; CodeHi := ImgBase + ImgSize; DataVa := ImgBase;
  SymN := 0; AliN := 0; SymOk := False; HaveOld := False; TmpBp := -1; BpIn := False; RcLen := 0; CdLen := 0;
  NHist := 0; LastEv := 0; ExitCode := 0;
  For K := 0 To BpN - 1 Do BpCount[K] := 0;
  FillChar(Regs, SizeOf(Regs), 0);
  DState := 1;
  S := WaitRun(5000, Ev);
  If S = 0 Then
  Begin
    { pas encore au point d'entree : on le met en pause }
    Dummy := KDbg(67, Pid, 0, 0);
    S := WaitRun(2000, Ev);
  End;
  If S <> 0 Then Dummy := HandleStop(S, Ev);
  SwapOut;
  If DState = 2 Then
  Begin
    If Not SymOk Then LoadSymbols;
    StopMsg := Acc('Programme charg^e : ') + ExePath + ' (' + IStr(SymN) + ' symboles)';
    JLog(StopMsg);
    StartDebug := True;
  End;
End;

{ ==================================================================== }
{ Partie 13 - Fenetres                                                 }
{ ==================================================================== }
{ Fenetres chevauchantes du bureau (rangees de 1 a ScrH-2) : ZOrd donne
  l'ordre d'affichage, la derniere est active (cadre double). Chaque
  fenetre a un numero (1 a 9 : Alt+chiffre), une case de fermeture
  (coin haut gauche) et une fleche de zoom (coin haut droit) ; on la
  deplace en tirant son titre et on la redimensionne par le coin bas
  droit (souris en plein ecran), ou par Fenetre, Taille/position. }

Var
  CRA : Array[0..MaxRows] Of LongInt;      { lignes du volet du code : adresse }
  CRL : Array[0..MaxRows] Of Boolean;      { ligne d'etiquette }
  CRN : LongInt;
  Reg16View : Boolean;
  PrevAddr : Array[0..15] Of LongInt;      { Precedent (Ctrl+P) }
  NPrev : LongInt;
  SearchText : String;
  DragW, DragMode, DragDX, DragDY : LongInt;

Function DeskTop : LongInt;
Begin
  DeskTop := 1;
End;

Function DeskBot : LongInt;
Begin
  DeskBot := ScrH - 2;
End;

Function TopWin : LongInt;
Begin
  If NZ > 0 Then TopWin := ZOrd[NZ - 1] Else TopWin := -1;
End;

Function WinTitle(W : LongInt) : String;
Var S : String;
Begin
  Case Wins[W].Kind Of
    wkCPU : S := 'CPU 80386';
    wkModule :
      If FName[Wins[W].FIdx] <> '' Then S := 'Module : ' + NameOf(FName[Wins[W].FIdx])
      Else S := 'Module';
    wkWatch : S := 'Espions';
    wkBreak : S := Acc('Points d''arr^xt');
    wkStack : S := 'Pile';
    wkLog : S := 'Journal';
    wkVars : S := 'Variables';
    wkDump : S := Acc('M^emoire');
    wkRegs : S := 'Registres';
    wkFPU : S := 'Coprocesseur';
    wkHist : S := 'Historique';
    wkFile : S := 'Fichier ' + NameOf(FName[Wins[W].FIdx]);
    wkClip : S := 'Presse-papiers';
    wkInspect : S := 'Inspecter ' + Wins[W].Expr;
  Else
    S := '';
  End;
  WinTitle := S;
End;

Function ZIndex(W : LongInt) : LongInt;
Var K : LongInt;
Begin
  ZIndex := -1;
  For K := 0 To NZ - 1 Do If ZOrd[K] = W Then ZIndex := K;
End;

Procedure ActivateWin(W : LongInt);
Var K, I : LongInt;
Begin
  I := ZIndex(W);
  If I < 0 Then Exit;
  For K := I To NZ - 2 Do ZOrd[K] := ZOrd[K + 1];
  ZOrd[NZ - 1] := W;
End;

Function FreeNum : LongInt;
Var N, K : LongInt; Used : Boolean;
Begin
  FreeNum := 0;
  For N := 1 To 9 Do
  Begin
    Used := False;
    For K := 0 To MaxWin - 1 Do If Wins[K].Used And (Wins[K].Num = N) Then Used := True;
    If Not Used Then
    Begin
      FreeNum := N;
      Exit;
    End;
  End;
End;

Function NewWin(Kind, X1, Y1, X2, Y2 : LongInt) : LongInt;
Var K, W : LongInt;
Begin
  NewWin := -1;
  W := -1;
  For K := 0 To MaxWin - 1 Do
    If Not Wins[K].Used Then
    Begin
      W := K;
      Break;
    End;
  If W < 0 Then
  Begin
    StatusErr := Acc('Trop de fen^xtres ouvertes');
    Exit;
  End;
  FillChar(Wins[W], SizeOf(TWin), 0);
  Wins[W].Used := True;
  Wins[W].Kind := Kind;
  Wins[W].Num := FreeNum;
  If Y2 > DeskBot Then Y2 := DeskBot;
  If X2 > ScrW - 1 Then X2 := ScrW - 1;
  If Y1 < DeskTop Then Y1 := DeskTop;
  If X1 < 0 Then X1 := 0;
  Wins[W].X1 := X1; Wins[W].Y1 := Y1; Wins[W].X2 := X2; Wins[W].Y2 := Y2;
  Wins[W].CTop := Regs[8]; Wins[W].CSel := Regs[8];
  Wins[W].DAddr := DataVa And Not 15; Wins[W].DSel := Wins[W].DAddr;
  Wins[W].STop := Regs[7] And Not 3; Wins[W].SSel := Wins[W].STop;
  ZOrd[NZ] := W;
  Inc(NZ);
  NewWin := W;
End;

Procedure CloseWin(W : LongInt);
Var K, I : LongInt;
Begin
  If (W < 0) Or Not Wins[W].Used Then Exit;
  LastClosed := Wins[W];
  HaveClosed := True;
  Wins[W].Used := False;
  I := ZIndex(W);
  If I >= 0 Then
  Begin
    For K := I To NZ - 2 Do ZOrd[K] := ZOrd[K + 1];
    Dec(NZ);
  End;
End;

Function FindWin(Kind : LongInt) : LongInt;
Var K : LongInt;
Begin
  FindWin := -1;
  For K := NZ - 1 DownTo 0 Do
    If Wins[ZOrd[K]].Kind = Kind Then
    Begin
      FindWin := ZOrd[K];
      Exit;
    End;
End;

{ ouvre (ou active) la fenetre unique de ce genre }
Function OpenWin(Kind, X1, Y1, X2, Y2 : LongInt) : LongInt;
Var W : LongInt;
Begin
  W := FindWin(Kind);
  If W >= 0 Then
  Begin
    If Wins[W].Icon Then Wins[W].Icon := False;
    ActivateWin(W);
    OpenWin := W;
    Exit;
  End;
  OpenWin := NewWin(Kind, X1, Y1, X2, Y2);
End;

Procedure ZoomWin(W : LongInt);
Begin
  If W < 0 Then Exit;
  If Wins[W].Icon Then Wins[W].Icon := False;
  If Wins[W].Zoomed Then
  Begin
    Wins[W].X1 := Wins[W].SX1; Wins[W].Y1 := Wins[W].SY1; Wins[W].X2 := Wins[W].SX2; Wins[W].Y2 := Wins[W].SY2;
    Wins[W].Zoomed := False;
  End
  Else
  Begin
    Wins[W].SX1 := Wins[W].X1; Wins[W].SY1 := Wins[W].Y1; Wins[W].SX2 := Wins[W].X2; Wins[W].SY2 := Wins[W].Y2;
    Wins[W].X1 := 0; Wins[W].Y1 := DeskTop; Wins[W].X2 := ScrW - 1; Wins[W].Y2 := DeskBot;
    Wins[W].Zoomed := True;
  End;
End;

Procedure IconWin(W : LongInt);
Var K, N, X : LongInt;
Begin
  If W < 0 Then Exit;
  If Wins[W].Icon Then
  Begin
    Wins[W].Icon := False;
    Wins[W].X1 := Wins[W].SX1; Wins[W].Y1 := Wins[W].SY1; Wins[W].X2 := Wins[W].SX2; Wins[W].Y2 := Wins[W].SY2;
    Exit;
  End;
  If Wins[W].Zoomed Then ZoomWin(W);
  Wins[W].SX1 := Wins[W].X1; Wins[W].SY1 := Wins[W].Y1; Wins[W].SX2 := Wins[W].X2; Wins[W].SY2 := Wins[W].Y2;
  N := 0;
  For K := 0 To MaxWin - 1 Do If Wins[K].Used And Wins[K].Icon Then Inc(N);
  X := (N * 12) Mod (ScrW - 12);
  Wins[W].X1 := X; Wins[W].X2 := X + 11;
  Wins[W].Y2 := DeskBot - (N * 12) Div (ScrW - 12) * 3; Wins[W].Y1 := Wins[W].Y2 - 2;
  Wins[W].Icon := True;
End;

{ fenetre sous la position X, Y (-1) }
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

{ ------------------------------------------------- volets du CPU }

Type
  TCpuLay = Record
    CX1, CX2, TY1, TY2, RX1, RX2, FX1, FX2, BY1, BY2, DX1, DX2, SX1, SX2 : LongInt;
    HasBot, HasRight : Boolean;
  End;

Procedure CpuLayout(W : LongInt; Var L : TCpuLay);
Var IX1, IX2, IY1, IY2, IH : LongInt;
Begin
  IX1 := Wins[W].X1 + 1; IX2 := Wins[W].X2 - 1; IY1 := Wins[W].Y1 + 1; IY2 := Wins[W].Y2 - 1;
  IH := IY2 - IY1 + 1;
  L.HasRight := IX2 - IX1 + 1 >= 50;
  If L.HasRight Then
  Begin
    L.CX1 := IX1; L.CX2 := IX2 - 21;
    L.RX1 := IX2 - 19; L.RX2 := IX2 - 7;
    L.FX1 := IX2 - 5; L.FX2 := IX2;
    L.SX1 := IX2 - 19; L.SX2 := IX2;
  End
  Else
  Begin
    L.CX1 := IX1; L.CX2 := IX2;
    L.RX1 := IX2 + 1; L.RX2 := IX2; L.FX1 := IX2 + 1; L.FX2 := IX2; L.SX1 := IX2 + 1; L.SX2 := IX2;
  End;
  L.DX1 := L.CX1; L.DX2 := L.CX2;
  L.TY1 := IY1;
  L.HasBot := IH >= 8;
  If L.HasBot Then
  Begin
    L.TY2 := IY1 + (IH * 2) Div 3 - 1;
    L.BY1 := L.TY2 + 2; L.BY2 := IY2;
  End
  Else
  Begin
    L.TY2 := IY2; L.BY1 := IY2 + 1; L.BY2 := IY2;
  End;
End;

{ lignes du volet du code a partir de Top (etiquettes des procedures) }
Procedure BuildCode(Top, N : LongInt);
Var A, L : LongInt; Lbl : Boolean;
Begin
  A := Top; CRN := 0; Lbl := False;
  While CRN < N Do
  Begin
    If (Not Lbl) And (SymOf(A) <> '') And (CRN < N) Then
    Begin
      CRA[CRN] := A; CRL[CRN] := True;
      Inc(CRN);
      Lbl := True;
      Continue;
    End;
    CRA[CRN] := A; CRL[CRN] := False;
    Inc(CRN);
    If CodeAt(A) Then L := Disasm(A) Else L := 1;
    If L < 1 Then L := 1;
    A := A + L;
    Lbl := False;
  End;
End;

Function NextInsn(A : LongInt) : LongInt;
Var L : LongInt;
Begin
  If CodeAt(A) Then L := Disasm(A) Else L := 1;
  If L < 1 Then L := 1;
  NextInsn := A + L;
End;

Function PrevInsn(A : LongInt) : LongInt;
Var K, S, N, Lo, Hi, M : LongInt;
Begin
  Lo := 0; Hi := SymN - 1; K := -1;
  While Lo <= Hi Do
  Begin
    M := (Lo + Hi) Div 2;
    If SymA[M] < A Then Begin K := M; Lo := M + 1; End Else Hi := M - 1;
  End;
  If (K >= 0) And (A - SymA[K] <= 256) Then
  Begin
    S := SymA[K];
    While S < A Do
    Begin
      If Not CodeAt(S) Then Break;
      N := Disasm(S);
      If N < 1 Then N := 1;
      If S + N = A Then
      Begin
        PrevInsn := S;
        Exit;
      End;
      S := S + N;
    End;
  End;
  For K := 24 DownTo 1 Do
  Begin
    S := A - K;
    While S < A Do
    Begin
      If Not CodeAt(S) Then Break;
      N := Disasm(S);
      If N < 1 Then N := 1;
      If S + N = A Then
      Begin
        PrevInsn := S;
        Exit;
      End;
      S := S + N;
    End;
  End;
  PrevInsn := A - 1;
End;

Function CodeRows(W : LongInt) : LongInt;
Var L : TCpuLay;
Begin
  CpuLayout(W, L);
  CodeRows := L.TY2 - L.TY1 + 1;
End;

{ A visible dans le volet du code (deux lignes au-dessus) }
Procedure CodeShow(W, A : LongInt);
Var K, N : LongInt;
Begin
  N := CodeRows(W);
  BuildCode(Wins[W].CTop, N);
  For K := 0 To CRN - 3 Do
    If (CRA[K] = A) And Not CRL[K] Then Exit;
  Wins[W].CTop := PrevInsn(PrevInsn(A));
  If (Wins[W].CTop > A) Or (A - Wins[W].CTop > 40) Then Wins[W].CTop := A;
End;

Procedure PushPrev(A : LongInt);
Var K : LongInt;
Begin
  If NPrev >= 16 Then
  Begin
    For K := 1 To 15 Do PrevAddr[K - 1] := PrevAddr[K];
    NPrev := 15;
  End;
  PrevAddr[NPrev] := A;
  Inc(NPrev);
End;

{ apres un arret : les fenetres CPU suivent EIP, la pile ESP }
Procedure SyncAfterStop;
Var K : LongInt;
Begin
  If DState = 2 Then
  Begin
    For K := 0 To MaxWin - 1 Do
      If Wins[K].Used And ((Wins[K].Kind = wkCPU)) Then
      Begin
        Wins[K].CSel := Regs[8];
        CodeShow(K, Regs[8]);
        Wins[K].STop := (Regs[7] And Not 3) - 8;
        Wins[K].SSel := Regs[7];
      End;
    FpuOk := False;
    VarEbp := 0;
  End;
  StatusInfo := StopMsg;
  Invalidate;
End;

{ ------------------------------------------- fichiers (Module, File) }

{ source du programme (fenetre Module) : PROG.PAS a cote de l'EXE ou
  dans les repertoires des sources }
Function FindSource(Nm : String) : String;
Var P, D : String; K : LongInt;
Begin
  FindSource := '';
  If FileExists(Nm) Then Begin FindSource := FullPath(Nm); Exit; End;
  If (ExePath <> '') And FileExists(AddSlash(DirOf(ExePath)) + NameOf(Nm)) Then
  Begin
    FindSource := AddSlash(DirOf(ExePath)) + NameOf(Nm);
    Exit;
  End;
  P := OptSrcPath + ';';
  D := '';
  For K := 1 To Length(P) Do
    If P[K] = ';' Then
    Begin
      D := Trim(D);
      If (D <> '') And FileExists(AddSlash(D) + NameOf(Nm)) Then
      Begin
        FindSource := AddSlash(D) + NameOf(Nm);
        Exit;
      End;
      D := '';
    End
    Else D := D + P[K];
End;

Function LoadFileSlot(Slot : LongInt; Nm : String) : Boolean;
Begin
  LoadFileSlot := False;
  TxClear(FTxt[Slot]);
  FName[Slot] := '';
  If Not LoadText(Nm, FTxt[Slot]) Then Exit;
  FName[Slot] := UpStr(Nm);
  LoadFileSlot := True;
End;

{ fichier libre pour la fenetre File (1..MaxFiles-1) }
Function FreeFileSlot : LongInt;
Var K, J : LongInt; Used : Boolean;
Begin
  FreeFileSlot := 1;
  For K := 1 To MaxFiles - 1 Do
  Begin
    Used := False;
    For J := 0 To MaxWin - 1 Do
      If Wins[J].Used And ((Wins[J].Kind = wkFile) Or (Wins[J].Kind = wkModule)) And (Wins[J].FIdx = K) Then Used := True;
    If Not Used Then
    Begin
      FreeFileSlot := K;
      Exit;
    End;
  End;
End;

{ ligne de l'en-tete de la procedure Nm dans le texte T (-1) }
Function ProcLine(Var T : TText; Nm : String) : LongInt;
Var K, P, Last : LongInt; S, U : String;
Begin
  ProcLine := -1;
  If Pos('.', Nm) > 0 Then Nm := Copy(Nm, Pos('.', Nm) + 1, 60);
  Nm := UpStr(Nm);
  If (Nm = 'MAIN') Or (Nm = 'ENTRY') Then
  Begin
    { bloc principal : le dernier Begin en debut de ligne }
    Last := -1;
    For K := 0 To T.N - 1 Do
    Begin
      U := UpStr(TxGet(T, K));
      If Copy(U, 1, 5) = 'BEGIN' Then Last := K;
    End;
    ProcLine := Last;
    Exit;
  End;
  For K := 0 To T.N - 1 Do
  Begin
    U := UpStr(Trim(TxGet(T, K)));
    S := '';
    If Copy(U, 1, 10) = 'PROCEDURE ' Then S := Trim(Copy(U, 11, 80))
    Else If Copy(U, 1, 9) = 'FUNCTION ' Then S := Trim(Copy(U, 10, 80))
    Else Continue;
    P := 1;
    While (P <= Length(S)) And (S[P] In ['A'..'Z', '0'..'9', '_', '.']) Do Inc(P);
    S := Copy(S, 1, P - 1);
    If Pos('.', S) > 0 Then S := Copy(S, Pos('.', S) + 1, 60);
    If (S = Nm) And (Pos('FORWARD', U) = 0) And (Pos('EXTERNAL', U) = 0) Then
    Begin
      ProcLine := K;
      Exit;
    End;
  End;
End;

{ nom de la procedure dont l'en-tete est a la ligne L ou au-dessus }
Function ProcAtLine(Var T : TText; L : LongInt) : String;
Var K, P : LongInt; S, U : String;
Begin
  ProcAtLine := '';
  For K := MinI(L, T.N - 1) DownTo 0 Do
  Begin
    U := UpStr(Trim(TxGet(T, K)));
    S := '';
    If Copy(U, 1, 10) = 'PROCEDURE ' Then S := Trim(Copy(U, 11, 80))
    Else If Copy(U, 1, 9) = 'FUNCTION ' Then S := Trim(Copy(U, 10, 80))
    Else If (Copy(UpStr(TxGet(T, K)), 1, 5) = 'BEGIN') And (ProcLine(T, 'MAIN') = K) Then
    Begin
      ProcAtLine := 'MAIN';
      Exit;
    End
    Else Continue;
    P := 1;
    While (P <= Length(S)) And (S[P] In ['A'..'Z', '0'..'9', '_', '.']) Do Inc(P);
    S := Copy(S, 1, P - 1);
    If Pos('.', S) > 0 Then S := Copy(S, Pos('.', S) + 1, 60);
    ProcAtLine := S;
    Exit;
  End;
End;

{ ligne de la procedure ou se trouve EIP dans le source du module (-1) }
Function EipLine : LongInt;
Var K : LongInt;
Begin
  EipLine := -1;
  If (DState <> 2) Or (FName[0] = '') Then Exit;
  K := SymProc(Regs[8]);
  If K < 0 Then Exit;
  If Not InImage(SymA[K]) Then Exit;
  EipLine := ProcLine(FTxt[0], SymS[K]);
End;

Procedure LoadModuleSource;
Var S : String;
Begin
  If ExePath = '' Then Exit;
  S := FindSource(NoExt(NameOf(ExePath)) + '.PAS');
  If S <> '' Then Dummy := LoadFileSlot(0, S)
  Else
  Begin
    TxClear(FTxt[0]);
    FName[0] := '';
  End;
End;

{ ==================================================================== }
{ Partie 14 - Dessin des fenetres                                      }
{ ==================================================================== }

Const
  FmtName : Array[0..7] Of String[8] = ('Octets', 'Mots', 'Longs', 'Comp', 'Float', 'Real', 'Double', 'Extended');
  FmtSize : Array[0..7] Of Byte = (1, 2, 4, 8, 4, 6, 8, 10);
  RegRowN : Array[0..13] Of String[3] = ('eax', 'ebx', 'ecx', 'edx', 'esi', 'edi', 'ebp', 'esp', 'eip', 'efl',
                                         'cs', 'ds', 'es', 'fs');
  RegRow16 : Array[0..13] Of String[3] = ('ax', 'bx', 'cx', 'dx', 'si', 'di', 'bp', 'sp', 'ip', 'fl',
                                          'cs', 'ds', 'es', 'fs');
  FlagLet : Array[0..7] Of Char = ('c', 'z', 's', 'o', 'p', 'a', 'i', 'd');

Var
  DumpB : Array[0..1023] Of Byte;
  DumpOk : Array[0..1023] Of Boolean;

{ ---------------------------------------------- coprocesseur x87 }

Function FpuW(Off : LongInt) : LongInt;
Begin
  FpuW := FpuB[Off] Or (FpuB[Off + 1] Shl 8);
End;

Function FpuTop : LongInt;
Begin
  FpuTop := (FpuW(4) Shr 11) And 7;
End;

{ etiquette de ST(i) : 0 valide, 1 zero, 2 speciale, 3 vide }
Function FpuTag(I : LongInt) : LongInt;
Var P : LongInt;
Begin
  P := (FpuTop + I) And 7;
  FpuTag := (FpuW(8) Shr (P * 2)) And 3;
End;

Procedure FpuSetTag(I, T : LongInt);
Var P, W : LongInt;
Begin
  P := (FpuTop + I) And 7;
  W := FpuW(8);
  W := (W And Not (3 Shl (P * 2))) Or (T Shl (P * 2));
  FpuB[8] := W And 255; FpuB[9] := (W Shr 8) And 255;
End;

{ ST(i) en reel : faux si vide, speciale (infini, NaN) ou hors limites }
Function FpuStReal(I : LongInt; Var R : Real) : Boolean;
Var O, E, K : LongInt; Hi, Lo, M : Real; Neg : Boolean;
Begin
  FpuStReal := False;
  R := 0;
  If Not FpuOk Or (I < 0) Or (I > 7) Then Exit;
  If FpuTag(I) = 3 Then Exit;
  O := 28 + I * 10;
  E := (FpuB[O + 8] Or (FpuB[O + 9] Shl 8)) And $7FFF;
  Neg := (FpuB[O + 9] And $80) <> 0;
  Lo := 0; Hi := 0;
  For K := 3 DownTo 0 Do Lo := Lo * 256.0 + FpuB[O + K];
  For K := 7 DownTo 4 Do Hi := Hi * 256.0 + FpuB[O + K];
  If (E = 0) And (Lo = 0) And (Hi = 0) Then
  Begin
    FpuStReal := True;
    Exit;
  End;
  If E = $7FFF Then Exit;
  E := E - 16383 - 63;
  If (E > 900) Or (E < -1100) Then Exit;
  M := Hi * 4294967296.0 + Lo;
  While E > 0 Do Begin M := M * 2.0; Dec(E); End;
  While E < 0 Do Begin M := M * 0.5; Inc(E); If M = 0 Then E := 0; End;
  If Neg Then M := -M;
  R := M;
  FpuStReal := True;
End;

Procedure FpuSetReal(I : LongInt; R : Real);
Var O, E, K, H, L : LongInt; M, HR, LR : Real; Neg : Boolean;
Begin
  If Not FpuOk Or (I < 0) Or (I > 7) Then Exit;
  O := 28 + I * 10;
  For K := 0 To 9 Do FpuB[O + K] := 0;
  If R = 0 Then
  Begin
    FpuSetTag(I, 1);
    Exit;
  End;
  Neg := R < 0;
  M := Abs(R);
  E := 0;
  While (M >= 2.0) And (E < 1100) Do Begin M := M * 0.5; Inc(E); End;
  While (M < 1.0) And (E > -1100) Do Begin M := M * 2.0; Dec(E); End;
  HR := Int(M * 2147483648.0);
  LR := Int((M * 2147483648.0 - HR) * 4294967296.0);
  If HR >= 2147483648.0 Then H := Trunc(HR - 4294967296.0) Else H := Trunc(HR);
  If LR >= 2147483648.0 Then L := Trunc(LR - 4294967296.0) Else L := Trunc(LR);
  For K := 0 To 3 Do FpuB[O + K] := (L Shr (K * 8)) And 255;
  For K := 0 To 3 Do FpuB[O + 4 + K] := (H Shr (K * 8)) And 255;
  E := E + 16383;
  FpuB[O + 8] := E And 255;
  FpuB[O + 9] := ((E Shr 8) And $7F) Or (Ord(Neg) Shl 7);
  FpuSetTag(I, 0);
End;

{ ---------------------------------------------- cadres, lignes }

Procedure WinFrame(W : LongInt; Act : Boolean);
Var X1, Y1, X2, Y2, A : LongInt; T : String;
Begin
  X1 := Wins[W].X1; Y1 := Wins[W].Y1; X2 := Wins[W].X2; Y2 := Wins[W].Y2;
  If Act Then A := clWinFrame Else A := clWinFrameIn;
  Frame(X1, Y1, X2, Y2, A, Act);
  T := WinTitle(W);
  If Wins[W].Icon Then
  Begin
    PutSL(X1 + 1, Y1 + 1, X2 - 1, Copy(T, 1, X2 - X1 - 1), A);
    If Wins[W].Num > 0 Then PutC(X2 - 1, Y1, Chr(48 + Wins[W].Num), A);
    Exit;
  End;
  FrameTitle(X1, X2, Y1, T, A);
  If Act Then
  Begin
    PutS(X1 + 2, Y1, '[', A); PutC(X1 + 3, Y1, #254, (A And $F0) Or $0A); PutS(X1 + 4, Y1, ']', A);
    PutS(X2 - 4, Y1, '[', A);
    If Wins[W].Zoomed Then PutC(X2 - 3, Y1, #18, (A And $F0) Or $0A) Else PutC(X2 - 3, Y1, #24, (A And $F0) Or $0A);
    PutS(X2 - 2, Y1, ']', A);
    PutC(X2, Y2, #217, A);
  End;
  If Wins[W].Num > 0 Then PutC(X2 - 6, Y1, Chr(48 + Wins[W].Num), A);
End;

Procedure WLine(W, Row : LongInt; S : String; At : LongInt);
Var X1, X2, Y : LongInt;
Begin
  X1 := Wins[W].X1 + 1; X2 := Wins[W].X2 - 1; Y := Wins[W].Y1 + 1 + Row;
  If Y >= Wins[W].Y2 Then Exit;
  FillR(X1, Y, X2, Y, ' ', At);
  PutSL(X1, Y, X2, S, At);
End;

Function WRows(W : LongInt) : LongInt;
Begin
  WRows := Wins[W].Y2 - Wins[W].Y1 - 1;
End;

Function WCols(W : LongInt) : LongInt;
Begin
  WCols := Wins[W].X2 - Wins[W].X1 - 1;
End;

{ liste : garde Sel visible dans Top }
Procedure FitList(Var Top, Sel : LongInt; N, Rows : LongInt);
Begin
  If Sel >= N Then Sel := N - 1;
  If Sel < 0 Then Sel := 0;
  If Sel < Top Then Top := Sel;
  If Sel >= Top + Rows Then Top := Sel - Rows + 1;
  If Top < 0 Then Top := 0;
End;

Function SelAttr(Act, IsSel : Boolean) : LongInt;
Begin
  If IsSel And Act Then SelAttr := clWinSel
  Else If IsSel Then SelAttr := clWinSelIn
  Else SelAttr := clWin;
End;

{ ------------------------------------------------- texte d'un volet }

Function LabelText(A : LongInt) : String;
Var S : String;
Begin
  S := SymOf(A);
  If Pos('.', S) > 0 Then LabelText := '#' + Copy(S, 1, Pos('.', S) - 1) + '#' + Copy(S, Pos('.', S) + 1, 40) + ':'
  Else LabelText := '#' + ModName + '#' + S + ':';
End;

Function CodeLine(A : LongInt; Var Bad : Boolean) : String;
Var S, B : String; N, K : LongInt;
Begin
  Bad := False;
  S := 'cs:' + Hex8(A);
  If (DState = 2) And (A = Regs[8]) Then S := S + #16 Else S := S + ' ';
  If Not CodeAt(A) Then
  Begin
    CodeLine := S + '??             ???';
    Bad := True;
    Exit;
  End;
  N := Disasm(A);
  B := '';
  For K := 0 To N - 1 Do If K < 7 Then B := B + HexDig(DBuf[K], 2);
  CodeLine := S + PadR(B, 15) + PlainText(DText);
End;

{ valeur d'un format de memoire a l'indice I de DumpB }
Function FmtValue(Fmt, I : LongInt) : String;
Var K, V : LongInt; R, M : Real; S : String; Single4 : Array[0..3] Of Byte;
  Ok : Boolean;
Begin
  Ok := True;
  For K := 0 To FmtSize[Fmt] - 1 Do If Not DumpOk[I + K] Then Ok := False;
  If Not Ok Then
  Begin
    FmtValue := '????????';
    Exit;
  End;
  Case Fmt Of
    3 :
      Begin
        { Comp : 64 bits signe, en reel }
        R := 0;
        For K := 7 DownTo 0 Do R := R * 256.0 + DumpB[I + K];
        If DumpB[I + 7] >= 128 Then R := R - 18446744073709551616.0;
        Str(R : 0 : 0, S);
        FmtValue := S;
      End;
    4 :
      Begin
        { Single : signe, exposant 8 bits, mantisse 23 bits }
        V := DumpB[I] Or (DumpB[I + 1] Shl 8) Or (DumpB[I + 2] Shl 16) Or (DumpB[I + 3] Shl 24);
        K := (V Shr 23) And 255;
        If K = 255 Then Begin FmtValue := 'NaN/Inf'; Exit; End;
        M := (V And $7FFFFF);
        If K = 0 Then M := M / 8388608.0 Else M := 1.0 + M / 8388608.0;
        If K = 0 Then K := 1;
        K := K - 127;
        While K > 0 Do Begin M := M * 2.0; Dec(K); End;
        While K < 0 Do Begin M := M * 0.5; Inc(K); End;
        If V < 0 Then M := -M;
        FmtValue := RealStr(M);
      End;
    5 :
      Begin
        { Real de Turbo Pascal : exposant (octet 0), mantisse 39 bits, signe }
        K := DumpB[I];
        If K = 0 Then Begin FmtValue := '0.0'; Exit; End;
        M := 0;
        For V := 1 To 4 Do M := (M + DumpB[I + V]) / 256.0;
        M := (M + (DumpB[I + 5] And $7F)) / 128.0;
        M := 1.0 + M;
        K := K - 129;
        While K > 0 Do Begin M := M * 2.0; Dec(K); End;
        While K < 0 Do Begin M := M * 0.5; Inc(K); End;
        If (DumpB[I + 5] And $80) <> 0 Then M := -M;
        FmtValue := RealStr(M);
      End;
    6 :
      Begin
        { Double : exposant 11 bits }
        K := ((DumpB[I + 7] And $7F) Shl 4) Or (DumpB[I + 6] Shr 4);
        If K = $7FF Then Begin FmtValue := 'NaN/Inf'; Exit; End;
        M := DumpB[I + 6] And 15;
        For V := 5 DownTo 0 Do M := M * 256.0 + DumpB[I + V];
        M := M / 4503599627370496.0;
        If K = 0 Then K := 1 Else M := M + 1.0;
        K := K - 1023;
        If (K > 1000) Or (K < -1000) Then Begin FmtValue := '(hors limites)'; Exit; End;
        While K > 0 Do Begin M := M * 2.0; Dec(K); End;
        While K < 0 Do Begin M := M * 0.5; Inc(K); End;
        If (DumpB[I + 7] And $80) <> 0 Then M := -M;
        FmtValue := RealStr(M);
      End;
    7 :
      Begin
        K := ((DumpB[I + 9] And $7F) Shl 8) Or DumpB[I + 8];
        If K = $7FFF Then Begin FmtValue := 'NaN/Inf'; Exit; End;
        M := 0;
        For V := 7 DownTo 0 Do M := M * 256.0 + DumpB[I + V];
        If (M = 0) Then Begin FmtValue := '0.0'; Exit; End;
        K := K - 16383 - 63;
        If (K > 900) Or (K < -1100) Then Begin FmtValue := '(hors limites)'; Exit; End;
        While K > 0 Do Begin M := M * 2.0; Dec(K); End;
        While K < 0 Do Begin M := M * 0.5; Inc(K); If M = 0 Then K := 0; End;
        If (DumpB[I + 9] And $80) <> 0 Then M := -M;
        FmtValue := RealStr(M);
      End;
  Else
    FmtValue := '';
  End;
End;

{ octets par ligne du volet memoire (largeur W) }
Function DumpBPR(Fmt, W : LongInt) : LongInt;
Begin
  Case Fmt Of
    0 : If W >= 52 Then DumpBPR := 8 Else DumpBPR := 4;
    1 : If W >= 32 Then DumpBPR := 8 Else DumpBPR := 4;
    2 : If W >= 48 Then DumpBPR := 16 Else If W >= 30 Then DumpBPR := 8 Else DumpBPR := 4;
  Else
    DumpBPR := FmtSize[Fmt];
  End;
End;

Procedure DrawDump(W, X1, Y1, X2, Y2 : LongInt; Act : Boolean);
Var R, Rows, BPR, K, A, I, Fmt, N, Base, Sel, At, Cx : LongInt; S, T : String;
Begin
  Fmt := Wins[W].DFmt;
  BPR := DumpBPR(Fmt, X2 - X1 + 1);
  Rows := Y2 - Y1 + 1;
  Base := Wins[W].DAddr;
  Sel := Wins[W].DSel;
  N := MinI(1024, Rows * BPR);
  FillChar(DumpOk, SizeOf(DumpOk), 0);
  If Pid <> 0 Then
  Begin
    K := ReadSafe(Base, N, LongInt(@DumpB));
    For I := 0 To K - 1 Do DumpOk[I] := True;
  End;
  FillR(X1, Y1, X2, Y2, ' ', clWin);
  For R := 0 To Rows - 1 Do
  Begin
    A := Base + R * BPR;
    If R * BPR + BPR > 1024 Then Break;
    S := 'ds:' + Hex8(A) + ' ';
    PutSL(X1, Y1 + R, X2, S, clWin);
    Cx := X1 + Length(S);
    I := R * BPR;
    Case Fmt Of
      0 :
        Begin
          T := '';
          For K := 0 To BPR - 1 Do
          Begin
            If DumpOk[I + K] Then S := HexDig(DumpB[I + K], 2) Else S := '??';
            If (A + K = Sel) And Act Then At := clWinSel Else At := clWin;
            PutSL(Cx + K * 3, Y1 + R, X2, S, At);
            If DumpOk[I + K] And (DumpB[I + K] >= 32) Then T := T + Chr(DumpB[I + K]) Else T := T + '.';
          End;
          PutSL(Cx + BPR * 3, Y1 + R, X2, T, clWin);
          For K := 0 To BPR - 1 Do
            If (A + K = Sel) And Act Then AttrR(Cx + BPR * 3 + K, Y1 + R, Cx + BPR * 3 + K, Y1 + R, clWinSel);
        End;
      1, 2 :
        For K := 0 To BPR Div FmtSize[Fmt] - 1 Do
        Begin
          If DumpOk[I + K * FmtSize[Fmt]] Then
          Begin
            If Fmt = 1 Then S := HexDig(DumpB[I + K * 2] Or (DumpB[I + K * 2 + 1] Shl 8), 4)
            Else S := Hex8(RdL(LongInt(@DumpB[I + K * 4])));
          End
          Else If Fmt = 1 Then S := '????' Else S := '????????';
          If (Sel >= A + K * FmtSize[Fmt]) And (Sel < A + (K + 1) * FmtSize[Fmt]) And Act Then At := clWinSel Else At := clWin;
          PutSL(Cx + K * (Length(S) + 1), Y1 + R, X2, S, At);
        End;
    Else
      Begin
        If (Sel >= A) And (Sel < A + BPR) And Act Then At := clWinSel Else At := clWin;
        PutSL(Cx, Y1 + R, X2, FmtValue(Fmt, I), At);
      End;
    End;
  End;
End;

Procedure DrawRegs(W, X1, Y1, X2, Y2 : LongInt; Act : Boolean);
Var R, Rows, K, Top, V, At : LongInt; S : String;
Begin
  Rows := Y2 - Y1 + 1;
  Top := 0;
  If Wins[W].RSel >= Rows Then Top := Wins[W].RSel - Rows + 1;
  FillR(X1, Y1, X2, Y2, ' ', clWin);
  For R := 0 To Rows - 1 Do
  Begin
    K := Top + R;
    If K > 13 Then Break;
    If K <= 9 Then V := Regs[K] Else V := Regs[K] And $FFFF;
    If Reg16View And (K <= 9) Then S := PadR(RegRow16[K], 3) + ' ' + HexDig(V And $FFFF, 4)
    Else If K <= 9 Then S := PadR(RegRowN[K], 3) + ' ' + Hex8(V)
    Else S := PadR(RegRowN[K], 3) + ' ' + HexDig(V, 4);
    If DState <> 2 Then S := PadR(RegRowN[K], 3);
    At := clWin;
    If HaveOld And (DState = 2) And (Regs[K] <> OldRegs[K]) Then At := clWinChg;
    If (K = Wins[W].RSel) And Act Then At := clWinSel;
    PutSL(X1, Y1 + R, X2, PadR(S, X2 - X1 + 1), At);
  End;
End;

Procedure DrawFlags(W, X1, Y1, X2, Y2 : LongInt; Act : Boolean);
Var R, Rows, At, B : LongInt;
Begin
  Rows := Y2 - Y1 + 1;
  FillR(X1, Y1, X2, Y2, ' ', clWin);
  For R := 0 To MinI(7, Rows - 1) Do
  Begin
    B := FlagBit[R];
    At := clWin;
    If HaveOld And (DState = 2) And (((Regs[9] Xor OldRegs[9]) Shr B) And 1 <> 0) Then At := clWinChg;
    If (R = Wins[W].FSel) And Act Then At := clWinSel;
    If DState = 2 Then PutSL(X1, Y1 + R, X2, PadR(FlagLet[R] + '=' + IStr((Regs[9] Shr B) And 1), X2 - X1 + 1), At)
    Else PutSL(X1, Y1 + R, X2, PadR(FlagLet[R] + '=', X2 - X1 + 1), At);
  End;
End;

Procedure DrawStackPane(W, X1, Y1, X2, Y2 : LongInt; Act : Boolean);
Var R, Rows, A, V, At, N, K : LongInt; S : String; Buf : Array[0..63] Of LongInt; Ok : LongInt;
Begin
  Rows := MinI(Y2 - Y1 + 1, 64);
  FillR(X1, Y1, X2, Y2, ' ', clWin);
  N := 0;
  If Pid <> 0 Then N := ReadSafe(Wins[W].STop, Rows * 4, LongInt(@Buf)) Div 4;
  For R := 0 To Rows - 1 Do
  Begin
    A := Wins[W].STop + R * 4;
    S := 'ss:' + Hex8(A);
    If (DState = 2) And (A = Regs[7]) Then S := S + #16 Else S := S + ' ';
    If R < N Then S := S + Hex8(Buf[R]) Else S := S + '????????';
    At := clWin;
    If (A = Wins[W].SSel) And Act Then At := clWinSel;
    PutSL(X1, Y1 + R, X2, PadR(S, X2 - X1 + 1), At);
  End;
End;

Procedure DrawCode(W, X1, Y1, X2, Y2 : LongInt; Act : Boolean);
Var R, Rows, At, A : LongInt; S : String; Bad : Boolean;
Begin
  Rows := Y2 - Y1 + 1;
  FillR(X1, Y1, X2, Y2, ' ', clWin);
  If Pid = 0 Then
  Begin
    If DState = 3 Then PutSL(X1 + 1, Y1, X2, Acc('Programme termin^e (code de sortie ') + IStr(ExitCode) + ')', clWin)
    Else PutSL(X1 + 1, Y1, X2, Acc('Aucun programme charg^e (Fichier, Ouvrir)'), clWin);
    Exit;
  End;
  BuildCode(Wins[W].CTop, Rows);
  For R := 0 To CRN - 1 Do
  Begin
    A := CRA[R];
    If CRL[R] Then
    Begin
      PutSL(X1, Y1 + R, X2, LabelText(A), clWinHot);
      Continue;
    End;
    S := CodeLine(A, Bad);
    At := clWin;
    If ActiveBpAt(A) Then At := clWinBp
    Else If (BpIndex(A) >= 0) Then At := $3C;
    If A = Wins[W].CSel Then
    Begin
      If Act Then
      Begin
        If ActiveBpAt(A) Then At := clWinBpSel Else At := clWinSel;
      End;
    End;
    FillR(X1, Y1 + R, X2, Y1 + R, ' ', At);
    PutSL(X1, Y1 + R, X2, S, At);
  End;
End;

Procedure DrawCPU(W : LongInt; Act : Boolean);
Var L : TCpuLay; P : LongInt;
Begin
  CpuLayout(W, L);
  P := Wins[W].Pane;
  DrawCode(W, L.CX1, L.TY1, L.CX2, L.TY2, Act And (P = pnCode));
  If L.HasRight Then
  Begin
    FillR(L.CX2 + 1, L.TY1, L.CX2 + 1, L.TY2, #179, clWinFrameIn);
    DrawRegs(W, L.RX1, L.TY1, L.RX2, L.TY2, Act And (P = pnRegs));
    FillR(L.RX2 + 1, L.TY1, L.RX2 + 1, L.TY2, #179, clWinFrameIn);
    DrawFlags(W, L.FX1, L.TY1, L.FX2, L.TY2, Act And (P = pnFlags));
  End;
  If L.HasBot Then
  Begin
    FillR(Wins[W].X1 + 1, L.TY2 + 1, Wins[W].X2 - 1, L.TY2 + 1, #196, clWinFrameIn);
    DrawDump(W, L.DX1, L.BY1, L.DX2, L.BY2, Act And (P = pnDump));
    If L.HasRight Then
    Begin
      PutC(L.CX2 + 1, L.TY2 + 1, #197, clWinFrameIn);
      PutC(L.RX2 + 1, L.TY2 + 1, #193, clWinFrameIn);
      FillR(L.CX2 + 1, L.BY1, L.CX2 + 1, L.BY2, #179, clWinFrameIn);
      DrawStackPane(W, L.SX1, L.BY1, L.SX2, L.BY2, Act And (P = pnStack));
    End;
  End;
End;

{ pile des appels : chaine des EBP ; F, R : cadres, adresses }
Var
  StkF, StkR : Array[0..63] Of LongInt;
  NStk : LongInt;

Procedure BuildCallStack;
Var F, R, K : LongInt;
Begin
  NStk := 0;
  If DState <> 2 Then Exit;
  StkF[0] := Regs[6]; StkR[0] := Regs[8];
  NStk := 1;
  { au debut d'une procedure, EBP est encore celui de l'appelant }
  If CodeAt(Regs[8]) And ((DBuf[0] = $55) Or ((DBuf[0] = $89) And (DBuf[1] = $E5))) Then
  Begin
    R := ReturnAddr;
    If R <> 0 Then
    Begin
      StkF[1] := Regs[6]; StkR[1] := R;
      NStk := 2;
    End;
  End;
  F := Regs[6];
  For K := 0 To 60 Do
  Begin
    If (F = 0) Or (NStk >= 64) Then Break;
    R := 0;
    If ReadMem(F + 4, 4, LongInt(@R)) <> 4 Then Break;
    If (R = 0) Or Not InImage(R) Then Break;
    StkF[NStk] := F; StkR[NStk] := R;
    Inc(NStk);
    If ReadMem(F, 4, LongInt(@F)) <> 4 Then Break;
  End;
End;

Function StackLine(K : LongInt) : String;
Var S, N : String;
Begin
  N := SymNear(StkR[K], $FFFF);
  If N = '' Then N := Hex8(StkR[K]);
  If K = 0 Then S := N + Acc('  (EIP)')
  Else S := N + Acc('  (retour ^a ') + Hex8(StkR[K]) + ', EBP ' + Hex8(StkF[K]) + ')';
  StackLine := S;
End;

Function BpLine(I : LongInt) : String;
Var S : String;
Begin
  S := IStrW(I + 1, 2) + ' ';
  If BpOn[I] Then S := S + #7 + ' ' Else S := S + 'o ';
  Case BpKind[I] Of
    bkCode : S := S + Hex8(BpA[I]) + ' ' + PadR(SymNear(BpA[I], $FFFF), 18) + ' Code    ';
    bkHw : S := S + Hex8(BpA[I]) + ' ' + PadR(SymNear(BpA[I], $FFFF), 18) + Acc(' Mat^eriel');
    bkMem : S := S + Hex8(BpA[I]) + ' ' + PadR(IStr(BpLen[I]) + ' octets', 18) + Acc(' M^emoire ');
    bkExpr : S := S + PadR(BpExpr[I], 27) + ' Expr.   ';
  End;
  If BpCond[I] <> '' Then S := S + ' si ' + BpCond[I];
  If BpPass[I] > 1 Then S := S + ' pass. ' + IStr(BpCount[I]) + '/' + IStr(BpPass[I]);
  If BpAct[I] = baLog Then S := S + ' journal ' + BpExpr[I]
  Else If BpAct[I] = baExec Then S := S + Acc(' ex^ec. ') + BpExpr[I];
  BpLine := S;
End;

{ elements de la fenetre Variables : symboles du programme }
Var
  VarIdx : Array[0..SymMax - 1] Of LongInt;
  NVar : LongInt;

Procedure BuildVars;
Var K : LongInt;
Begin
  NVar := 0;
  For K := 0 To SymN - 1 Do
    If InImage(SymA[K]) Then
    Begin
      VarIdx[NVar] := K;
      Inc(NVar);
    End;
End;

Function VarLine(K : LongInt) : String;
Var I, V : LongInt; S : String;
Begin
  I := VarIdx[K];
  If SymC[I] Then S := PadR(SymS[I], 26) + ' @' + Hex8(SymA[I])
  Else
  Begin
    V := 0;
    Dummy := ReadMem(SymA[I], 4, LongInt(@V));
    S := PadR(SymS[I], 26) + ' [' + Hex8(SymA[I]) + '] = ' + Hex8(V);
  End;
  VarLine := S;
End;

{ parametres et locales du cadre courant : [ebp+8]... et [ebp-4]... }
Function LocalOff(K : LongInt) : LongInt;
Begin
  If K < 6 Then LocalOff := 8 + K * 4 Else LocalOff := -4 * (K - 5);
End;

Function FrameEbp : LongInt;
Begin
  If VarEbp <> 0 Then FrameEbp := VarEbp Else FrameEbp := Regs[6];
End;

Function LocalLine(K : LongInt) : String;
Var O, V : LongInt; S : String;
Begin
  O := LocalOff(K);
  If O > 0 Then S := '[ebp+' + HexDig(O, 2) + 'h] param ' + IStr(K + 1) + ' '
  Else S := '[ebp-' + HexDig(-O, 2) + 'h] locale    ';
  V := 0;
  If (DState = 2) And (ReadMem(FrameEbp + O, 4, LongInt(@V)) = 4) Then S := S + '= ' + Hex8(V) + ' (' + IStr(V) + ')'
  Else S := S + '= ????????';
  LocalLine := S;
End;

Procedure DrawVars(W : LongInt; Act : Boolean);
Var Rows, R1, R2, K, Y0 : LongInt;
Begin
  Rows := WRows(W);
  R1 := (Rows - 1) Div 2;
  R2 := Rows - 1 - R1;
  BuildVars;
  FitList(Wins[W].Top, Wins[W].Sel, NVar, R1);
  For K := 0 To R1 - 1 Do
    If Wins[W].Top + K < NVar Then
      WLine(W, K, ' ' + VarLine(Wins[W].Top + K), SelAttr(Act And (Wins[W].Pane = 0), Wins[W].Top + K = Wins[W].Sel))
    Else If (K = 0) And (NVar = 0) Then WLine(W, K, Acc(' Aucun symbole (carte .MAP : OS2PC -GD)'), clWin)
    Else WLine(W, K, '', clWin);
  Y0 := Wins[W].Y1 + 1 + R1;
  FillR(Wins[W].X1 + 1, Y0, Wins[W].X2 - 1, Y0, #196, clWinFrameIn);
  If DState = 2 Then PutSL(Wins[W].X1 + 2, Y0, Wins[W].X2 - 1, ' ' + SymNear(Regs[8], $FFFF) + ' : EBP ' + Hex8(FrameEbp) + ' ', clWinFrameIn);
  FitList(Wins[W].Top2, Wins[W].Sel2, 10, R2);
  For K := 0 To R2 - 1 Do
    If Wins[W].Top2 + K < 10 Then
      WLine(W, R1 + 1 + K, ' ' + LocalLine(Wins[W].Top2 + K), SelAttr(Act And (Wins[W].Pane = 1), Wins[W].Top2 + K = Wins[W].Sel2))
    Else WLine(W, R1 + 1 + K, '', clWin);
End;

Procedure DrawTextWin(W : LongInt; Act : Boolean);
Var Rows, K, L, EL, At, Slot : LongInt; S : String; Hf : File; Buf : Array[0..15] Of Byte; N, J, Rr : LongInt;
  T, Hx : String;
Begin
  Rows := WRows(W);
  Slot := Wins[W].FIdx;
  If (Wins[W].Kind = wkFile) And Wins[W].Hex Then
  Begin
    { fichier en hexadecimal : lu a chaque dessin }
    Assign(Hf, FName[Slot]);
    FileMode := 0;
    {$I-} Reset(Hf, 1); {$I+}
    Rr := IOResult;
    FileMode := 2;
    For K := 0 To Rows - 1 Do
    Begin
      S := '';
      If Rr = 0 Then
      Begin
        L := (Wins[W].Top + K) * 16;
        If L < FileSize(Hf) Then
        Begin
          Seek(Hf, L);
          N := 0;
          {$I-} BlockRead(Hf, Buf, 16, N); {$I+}
          If IOResult <> 0 Then N := 0;
          Hx := ''; T := '';
          For J := 0 To 15 Do
            If J < N Then
            Begin
              Hx := Hx + HexDig(Buf[J], 2) + ' ';
              If Buf[J] >= 32 Then T := T + Chr(Buf[J]) Else T := T + '.';
            End
            Else Hx := Hx + '   ';
          S := HexDig(L, 6) + ': ' + Hx + T;
        End;
      End;
      WLine(W, K, S, SelAttr(Act, Wins[W].Top + K = Wins[W].Sel));
    End;
    If Rr = 0 Then Close(Hf);
    Exit;
  End;
  If (Wins[W].Kind = wkModule) Then EL := EipLine Else EL := -1;
  If FName[Slot] = '' Then
  Begin
    For K := 0 To Rows - 1 Do WLine(W, K, '', clWin);
    If Wins[W].Kind = wkModule Then
    Begin
      WLine(W, 0, Acc(' Source introuvable. Le programme doit ^xtre compil^e par OS2PC (PROG.PAS ^a c^ot^e'), clWin);
      WLine(W, 1, Acc(' de PROG.EXE, ou Options, Chemin des sources). Le d^ebogage se fait dans la'), clWin);
      WLine(W, 2, Acc(' fen^xtre CPU (Vue, CPU).'), clWin);
    End;
    Exit;
  End;
  FitList(Wins[W].Top, Wins[W].Sel, FTxt[Slot].N, Rows);
  For K := 0 To Rows - 1 Do
  Begin
    L := Wins[W].Top + K;
    If L >= FTxt[Slot].N Then
    Begin
      WLine(W, K, '', clWin);
      Continue;
    End;
    S := TxGet(FTxt[Slot], L);
    At := clWin;
    If (Wins[W].Kind = wkModule) And (ProcAtLine(FTxt[Slot], L) <> '') And (ProcLine(FTxt[Slot], ProcAtLine(FTxt[Slot], L)) = L) Then
      If ActiveBpAt(SymAddr(ProcAtLine(FTxt[Slot], L))) Then At := clWinBp;
    If L = Wins[W].Sel Then At := SelAttr(Act, True);
    If L = EL Then S := #16 + S Else S := ' ' + S;
    WLine(W, K, S, At);
  End;
End;

Procedure DrawFPU(W : LongInt; Act : Boolean);
Var K, Rows, Cw, Sw, Tg, X2 : LongInt; R : Real; S : String;
  Function Bit(V, B : LongInt) : String;
  Begin
    Bit := IStr((V Shr B) And 1);
  End;
Begin
  Rows := WRows(W);
  For K := 0 To Rows - 1 Do WLine(W, K, '', clWin);
  If DState <> 2 Then
  Begin
    WLine(W, 0, Acc(' Le programme n''est pas arr^xt^e.'), clWin);
    Exit;
  End;
  If Not FpuOk Then ReadFpu;
  If Not FpuOk Then
  Begin
    WLine(W, 0, Acc(' ^Etat du coprocesseur illisible (noyau sans KrnTaskCtl 71).'), clWin);
    Exit;
  End;
  Cw := FpuW(0); Sw := FpuW(4);
  For K := 0 To 7 Do
  Begin
    If K >= Rows Then Break;
    Tg := FpuTag(K);
    S := 'ST(' + IStr(K) + ') ';
    Case Tg Of
      0 : S := S + 'Valide  ';
      1 : S := S + Acc('Z^ero    ');
      2 : S := S + Acc('Sp^ecial ');
    Else
      S := S + 'Vide    ';
    End;
    If Tg <> 3 Then
    Begin
      If FpuStReal(K, R) Then S := S + RealStr(R) Else S := S + 'NaN / infini';
    End;
    WLine(W, K, ' ' + S, SelAttr(Act, K = Wins[W].Sel));
  End;
  X2 := Wins[W].X2 - 1;
  If Rows >= 9 Then
  Begin
    S := ' Contr^ole ' + HexDig(Cw, 4) + 'h : im=' + Bit(Cw, 0) + ' dm=' + Bit(Cw, 1) + ' zm=' + Bit(Cw, 2) +
         ' om=' + Bit(Cw, 3) + ' um=' + Bit(Cw, 4) + ' pm=' + Bit(Cw, 5) + ' pc=' + IStr((Cw Shr 8) And 3) +
         ' rc=' + IStr((Cw Shr 10) And 3);
    WLine(W, 8, Acc(S), clWin);
  End;
  If Rows >= 10 Then
  Begin
    S := Acc(' ^Etat    ') + HexDig(Sw, 4) + 'h : ie=' + Bit(Sw, 0) + ' de=' + Bit(Sw, 1) + ' ze=' + Bit(Sw, 2) +
         ' oe=' + Bit(Sw, 3) + ' ue=' + Bit(Sw, 4) + ' pe=' + Bit(Sw, 5) + ' sf=' + Bit(Sw, 6) + ' c0=' + Bit(Sw, 8) +
         ' c1=' + Bit(Sw, 9) + ' c2=' + Bit(Sw, 10) + ' c3=' + Bit(Sw, 14) + ' top=' + IStr(FpuTop);
    WLine(W, 9, S, clWin);
  End;
  If Rows >= 11 Then
    WLine(W, 10, ' Instruction ' + Hex8(RdL(LongInt(@FpuB[12]))) + Acc('  donn^ee ') + Hex8(RdL(LongInt(@FpuB[20]))), clWin);
End;

Procedure DrawInspect(W : LongInt; Act : Boolean);
Var V : TVal; F : Char; K, Rows, A, X : LongInt; S : String; Ok : Boolean;
Begin
  Rows := WRows(W);
  For K := 0 To Rows - 1 Do WLine(W, K, '', clWin);
  Ok := EvalStr(Wins[W].Expr, V, F);
  If Not Ok Then
  Begin
    WLine(W, 0, ' ' + Acc(EvErr), clWin);
    Exit;
  End;
  If V.IsReal Then
  Begin
    WLine(W, 0, Acc(' R^eel : ') + RealStr(V.R), SelAttr(Act, Wins[W].Sel = 0));
    Exit;
  End;
  S := ' ' + IStr(V.V) + '  ' + Hex8(V.V) + 'h';
  If (V.V >= 32) And (V.V < 256) Then S := S + '  ''' + Chr(V.V) + '''';
  WLine(W, 0, S, SelAttr(Act, Wins[W].Sel = 0));
  If V.LK = lkMem Then WLine(W, 1, ' @' + Hex8(V.LAddr) + ' ' + SymNear(V.LAddr, $FFFF), clWin)
  Else If V.LK = lkReg Then WLine(W, 1, ' registre', clWin)
  Else If SymNear(V.V, $FFFF) <> '' Then WLine(W, 1, ' ' + SymNear(V.V, $FFFF), clWin);
  { memoire pointee par la valeur }
  A := V.V;
  For K := 2 To Rows - 1 Do
  Begin
    X := 0;
    If MemRd(A + (K - 2) * 4, 4, X) Then
      WLine(W, K, ' [' + Hex8(A + (K - 2) * 4) + '] ' + Hex8(X) + '  ' + IStr(X), SelAttr(Act, Wins[W].Sel = K))
    Else
    Begin
      WLine(W, K, ' [' + Hex8(A + (K - 2) * 4) + '] ????????', SelAttr(Act, Wins[W].Sel = K));
      Break;
    End;
  End;
End;

{ lignes des fenetres en liste : nombre et texte }
Function ListCount(W : LongInt) : LongInt;
Begin
  Case Wins[W].Kind Of
    wkWatch : ListCount := NWatch;
    wkBreak : ListCount := BpN;
    wkStack : Begin BuildCallStack; ListCount := NStk; End;
    wkLog : ListCount := NLog;
    wkHist : ListCount := NHist;
    wkClip : ListCount := NClip;
  Else
    ListCount := 0;
  End;
End;

Function ListText(W, I : LongInt) : String;
Var S : String; K : LongInt;
Begin
  Case Wins[W].Kind Of
    wkWatch :
      Begin
        K := MaxI(12, WCols(W) Div 3);
        S := PadR(WExpr[I], K) + ' ' + EvalText(WExpr[I]);
      End;
    wkBreak : S := BpLine(I);
    wkStack : S := StackLine(I);
    wkLog : S := LogT[I];
    wkHist : S := Hex8(HistA[I]) + '  ' + HistT[I];
    wkClip : S := PadR(ClipK[I], 10) + ' ' + ClipT[I];
  Else
    S := '';
  End;
  ListText := S;
End;

Procedure DrawList(W : LongInt; Act : Boolean);
Var N, Rows, K : LongInt;
Begin
  N := ListCount(W);
  Rows := WRows(W);
  FitList(Wins[W].Top, Wins[W].Sel, N, Rows);
  For K := 0 To Rows - 1 Do
    If Wins[W].Top + K < N Then WLine(W, K, ' ' + ListText(W, Wins[W].Top + K), SelAttr(Act, Wins[W].Top + K = Wins[W].Sel))
    Else WLine(W, K, '', clWin);
  If (N = 0) And (Rows > 0) Then
    Case Wins[W].Kind Of
      wkWatch : WLine(W, 0, Acc(' (Ctrl+F7 ou Entr^ee : ajouter un espion)'), clWin);
      wkBreak : WLine(W, 0, Acc(' (F2 dans le code : poser un point d''arr^xt)'), clWin);
      wkStack : If DState <> 2 Then WLine(W, 0, Acc(' (programme non arr^xt^e)'), clWin);
      wkHist : WLine(W, 0, Acc(' (instructions ex^ecut^ees par F7 et F8)'), clWin);
    End;
End;

Procedure DrawWin(W : LongInt; Act : Boolean);
Var L : TCpuLay;
Begin
  FillR(Wins[W].X1, Wins[W].Y1, Wins[W].X2, Wins[W].Y2, ' ', clWin);
  WinFrame(W, Act);
  If Wins[W].Icon Then Exit;
  Case Wins[W].Kind Of
    wkCPU : DrawCPU(W, Act);
    wkDump : DrawDump(W, Wins[W].X1 + 1, Wins[W].Y1 + 1, Wins[W].X2 - 1, Wins[W].Y2 - 1, Act);
    wkRegs :
      Begin
        DrawRegs(W, Wins[W].X1 + 1, Wins[W].Y1 + 1, Wins[W].X2 - 8, Wins[W].Y2 - 1, Act And (Wins[W].Pane = 0));
        FillR(Wins[W].X2 - 7, Wins[W].Y1 + 1, Wins[W].X2 - 7, Wins[W].Y2 - 1, #179, clWinFrameIn);
        DrawFlags(W, Wins[W].X2 - 6, Wins[W].Y1 + 1, Wins[W].X2 - 1, Wins[W].Y2 - 1, Act And (Wins[W].Pane = 1));
      End;
    wkVars : DrawVars(W, Act);
    wkModule, wkFile : DrawTextWin(W, Act);
    wkFPU : DrawFPU(W, Act);
    wkInspect : DrawInspect(W, Act);
  Else
    DrawList(W, Act);
  End;
End;

{ indicateur a droite de la barre des menus }
Procedure DrawIndicator;
Var S : String; A : LongInt;
Begin
  A := clReady;
  If InMenu Then S := 'MENU'
  Else If InDlg > 0 Then S := 'INVITE'
  Else If DState = 1 Then Begin S := Acc('EX^EC'); A := $4F; End
  Else If RecMac >= 0 Then Begin S := 'MACRO'; A := $4F; End
  Else If Waiting Then S := 'ATTENTE'
  Else S := Acc('PR^ET');
  S := ' ' + S + ' ';
  PutS(ScrW - 1 - Length(S), 0, S, A);
End;

Procedure DrawStatus;
Var Y : LongInt; S : String;
  Procedure Item(Var X : LongInt; K, T : String);
  Begin
    PutS(X, Y, K, clStatusHot);
    X := X + Length(K);
    PutS(X, Y, Acc(T), clStatus);
    X := X + Length(Acc(T)) + 1;
  End;
Var X : LongInt;
Begin
  If TestMode Then Exit;
  Y := ScrH - 1;
  FillR(0, Y, ScrW - 1, Y, ' ', clStatus);
  X := 1;
  If MenuHint <> '' Then
  Begin
    PutSL(1, Y, ScrW - 2, MenuHint, clStatus);
    Exit;
  End;
  If StatusErr <> '' Then
  Begin
    FillR(0, Y, ScrW - 1, Y, ' ', clStatusErr);
    PutSL(1, Y, ScrW - 2, StatusErr, clStatusErr);
    Exit;
  End;
  If StatusInfo <> '' Then
  Begin
    PutSL(1, Y, ScrW - 2, StatusInfo, clStatus);
    Exit;
  End;
  If (ShiftShown And 8) <> 0 Then
  Begin
    S := 'Alt : ';
    PutS(X, Y, S, clStatus); X := X + Length(S);
    Item(X, 'F2', '-Arr^xt ^a'); Item(X, 'F3', '-Fermer'); Item(X, 'F4', '-Arri^gre'); Item(X, 'F5', '-^Ecran');
    Item(X, 'F6', '-Annuler'); Item(X, 'F7', '-Instr'); Item(X, 'F8', '-Retour'); Item(X, 'F9', '-Jusqu''^a');
    Item(X, 'X', '-Quitter');
  End
  Else If (ShiftShown And 4) <> 0 Then
  Begin
    S := 'Ctrl : ';
    PutS(X, Y, S, clStatus); X := X + Length(S);
    Item(X, 'F2', '-R^einit'); Item(X, 'F4', '-^Evaluer'); Item(X, 'F5', '-Taille'); Item(X, 'F7', '-Espion');
    Item(X, 'F10', '-Barre'); Item(X, 'lettre', '-menu local');
  End
  Else
  Begin
    X := 0;
    Item(X, 'F1', '-Aide'); Item(X, 'F2', '-Arr^xt'); Item(X, 'F3', '-Mod'); Item(X, 'F4', '-Ici');
    Item(X, 'F5', '-Zoom'); Item(X, 'F6', '-Suiv'); Item(X, 'F7', '-Trace'); Item(X, 'F8', '-Pas');
    Item(X, 'F9', '-Ex^ec'); Item(X, 'F10', '-Menu');
  End;
End;

Procedure DrawAll;
Var K, Y, X : LongInt;
Begin
  For Y := 1 To ScrH - 2 Do
    For X := 0 To ScrW - 1 Do PutC(X, Y, #176, clDesk);
  For K := 0 To NZ - 1 Do DrawWin(ZOrd[K], K = NZ - 1);
  DrawBar(-1);
  DrawStatus;
  CurOn := False;
End;

{ ==================================================================== }
{ Partie 15 - Aide integree                                            }
{ ==================================================================== }
{ Les rubriques sont construites au demarrage (HT : nouvelle rubrique,
  H : une ligne ; une ligne qui commence par = est un titre). Un lien
  s'ecrit ~texte|ID~ (ou ~MOT~ : la rubrique MOT). La fenetre d'aide est
  modale : Tab / Maj+Tab choisissent un lien, Entree (ou un clic) le
  suit, Alt+F1 revient a la rubrique precedente, Maj+F1 ouvre l'index,
  Echap ferme. }

Const
  MaxTopic = 80;
  MaxHLink = 120;

Var
  HelpT : TText;
  HTopId : Array[0..MaxTopic - 1] Of String[12];
  HTopTitle : Array[0..MaxTopic - 1] Of String[50];
  HTopFirst, HTopCount : Array[0..MaxTopic - 1] Of LongInt;
  NTopic : LongInt;
  HLinkL, HLinkC, HLinkW : Array[0..MaxHLink - 1] Of LongInt;
  HLinkId : Array[0..MaxHLink - 1] Of String[12];
  NHLink, HelpTopic, HelpTop, HelpLinkSel : LongInt;
  HelpHist : Array[0..31] Of LongInt;
  HelpHistN : LongInt;
  HelpX1, HelpY1, HelpX2, HelpY2 : LongInt;

Procedure HT(Id, Title : String);
Begin
  If NTopic >= MaxTopic Then Exit;
  HTopId[NTopic] := Id;
  HTopTitle[NTopic] := Acc(Title);
  HTopFirst[NTopic] := HelpT.N;
  HTopCount[NTopic] := 0;
  Inc(NTopic);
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
End;

Function HelpLineText(S : String; L : LongInt; Collect : Boolean) : String;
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
  CollectLinks;
End;

Procedure DrawHelp;
Var R, K, L, A, J : LongInt; S, T : String;
Begin
  If (HelpTopic < 0) Or (HelpTopic >= NTopic) Then T := 'Aide' Else T := 'Aide - ' + HTopTitle[HelpTopic];
  FillR(HelpX1, HelpY1, HelpX2, HelpY2, ' ', clHelpText);
  Frame(HelpX1, HelpY1, HelpX2, HelpY2, clHelpHead, True);
  FrameTitle(HelpX1, HelpX2, HelpY1, T, clHelpHead);
  PutS(HelpX1 + 2, HelpY1, '[', clHelpHead); PutC(HelpX1 + 3, HelpY1, #254, $3A); PutS(HelpX1 + 4, HelpY1, ']', clHelpHead);
  Shadow(HelpX1, HelpY1, HelpX2, HelpY2);
  If (HelpTopic < 0) Or (HelpTopic >= NTopic) Then Exit;
  R := HelpY2 - HelpY1 - 1;
  For K := 0 To R - 1 Do
  Begin
    L := HelpTop + K;
    If L >= HTopCount[HelpTopic] Then Break;
    S := TxGet(HelpT, HTopFirst[HelpTopic] + L);
    T := HelpLineText(S, L, False);
    A := clHelpText;
    If (T <> '') And (T[1] = '=') Then
    Begin
      Delete(T, 1, 1);
      A := clHelpHead;
    End;
    PutSL(HelpX1 + 2, HelpY1 + 1 + K, HelpX2 - 1, T, A);
  End;
  For J := 0 To NHLink - 1 Do
    If (HLinkL[J] >= HelpTop) And (HLinkL[J] < HelpTop + R) Then
    Begin
      If J = HelpLinkSel Then A := clHelpLinkSel Else A := clHelpLink;
      For K := 0 To HLinkW[J] - 1 Do
        If HelpX1 + 2 + HLinkC[J] + K < HelpX2 Then
          AttrR(HelpX1 + 2 + HLinkC[J] + K, HelpY1 + 1 + HLinkL[J] - HelpTop, HelpX1 + 2 + HLinkC[J] + K,
                HelpY1 + 1 + HLinkL[J] - HelpTop, A);
    End;
  VScroll(HelpX2, HelpY1 + 1, HelpY2 - 1, HelpTop, MaxI(1, HTopCount[HelpTopic] - R + 1), clScroll);
End;

Procedure HelpScrollToLink;
Var R : LongInt;
Begin
  If (HelpLinkSel < 0) Or (HelpLinkSel >= NHLink) Then Exit;
  R := HelpY2 - HelpY1 - 1;
  If HLinkL[HelpLinkSel] < HelpTop Then HelpTop := HLinkL[HelpLinkSel];
  If HLinkL[HelpLinkSel] >= HelpTop + R Then HelpTop := HLinkL[HelpLinkSel] - R + 1;
End;

Procedure HelpFollow;
Var T : LongInt;
Begin
  If (HelpLinkSel < 0) Or (HelpLinkSel >= NHLink) Then Exit;
  T := FindTopic(HLinkId[HelpLinkSel]);
  If T >= 0 Then GoTopic(T, True);
End;

{ fenetre d'aide modale sur la rubrique Id }
Procedure ShowHelpTopic(Id : String);
Var T, R, Mx, L, C, J : LongInt; E : TEvent; Done : Boolean;
Begin
  If TestMode Then Exit;
  T := FindTopic(Id);
  If T < 0 Then T := FindTopic('AIDE');
  HelpTopic := -1; HelpHistN := 0;
  GoTopic(T, False);
  HelpX1 := 3; HelpY1 := 2; HelpX2 := ScrW - 5; HelpY2 := ScrH - 4;
  PushScreen;
  Done := False;
  Repeat
    PeekScreen;
    MenuHint := Acc('Tab Lien suivant  Entr^ee Suivre  Alt+F1 Pr^ec^edente  Maj+F1 Index  ^Echap Fermer');
    DrawStatus;
    DrawHelp;
    CurOn := False;
    Flush;
    GetEvent(E);
    R := HelpY2 - HelpY1 - 1;
    Mx := MaxI(0, HTopCount[HelpTopic] - R);
    If E.What = evKey Then
      Case E.Key Of
        kbEsc : Done := True;
        kbTab : Begin If NHLink > 0 Then HelpLinkSel := (HelpLinkSel + 1) Mod NHLink; HelpScrollToLink; End;
        kbShTab : Begin If NHLink > 0 Then HelpLinkSel := (HelpLinkSel + NHLink - 1) Mod NHLink; HelpScrollToLink; End;
        kbEnter : HelpFollow;
        kbUp : HelpTop := MaxI(0, HelpTop - 1);
        kbDown : HelpTop := MinI(Mx, HelpTop + 1);
        kbPgUp : HelpTop := MaxI(0, HelpTop - R);
        kbPgDn : HelpTop := MinI(Mx, HelpTop + R);
        kbHome, kbCtPgUp : HelpTop := 0;
        kbEnd, kbCtPgDn : HelpTop := Mx;
        kbShF1 : GoTopic(FindTopic('INDEX'), True);
        kbF1 : GoTopic(FindTopic('UTILISER'), True);
        kbAlF1 :
          If HelpHistN > 0 Then
          Begin
            Dec(HelpHistN);
            HelpTopic := HelpHist[HelpHistN];
            HelpTop := 0; HelpLinkSel := 0;
            CollectLinks;
          End;
      End
    Else If E.What = evDown Then
    Begin
      If (E.MY = HelpY1) And (E.MX >= HelpX1 + 2) And (E.MX <= HelpX1 + 4) Then Done := True
      Else If (E.MX < HelpX1) Or (E.MX > HelpX2) Or (E.MY < HelpY1) Or (E.MY > HelpY2) Then Done := True
      Else If E.MX = HelpX2 Then
      Begin
        If E.MY <= HelpY1 + 1 Then HelpTop := MaxI(0, HelpTop - 1)
        Else If E.MY >= HelpY2 - 1 Then HelpTop := MinI(Mx, HelpTop + 1)
        Else HelpTop := ((E.MY - HelpY1 - 1) * Mx) Div MaxI(1, R);
      End
      Else
      Begin
        L := E.MY - HelpY1 - 1 + HelpTop;
        C := E.MX - HelpX1 - 2;
        For J := 0 To NHLink - 1 Do
          If (HLinkL[J] = L) And (C >= HLinkC[J]) And (C < HLinkC[J] + HLinkW[J]) Then
          Begin
            HelpLinkSel := J;
            HelpFollow;
            Break;
          End;
      End;
    End;
  Until Done;
  PopScreen;
  MenuHint := '';
End;

Procedure ShowHelpInDlg;
Begin
  If DHelp <> '' Then ShowHelpTopic(DHelp) Else ShowHelpTopic('AIDE');
End;

Procedure AboutBox;
Begin
  If TestMode Then Exit;
  DlgPush;
  DlgBegin(46, 15, 'A propos', 'AIDE');
  Dummy := AddCtl(ckStatic, 12, 2, 19, 1, 'Zero Turbo Debugger');
  Dummy := AddCtl(ckStatic, 17, 3, 12, 1, 'Version ' + Version);
  Dummy := AddCtl(ckStatic, 7, 5, 31, 1, Acc('d^ebogueur en mode texte d''OS2-Zero'));
  Dummy := AddCtl(ckStatic, 8, 6, 30, 1, Acc('programmes 32 bits (PE et LX)'));
  Dummy := AddCtl(ckStatic, 8, 8, 30, 1, #184' 2026 Sylvain Maltais');
  Dummy := AddCtl(ckStatic, 10, 9, 26, 1, 'www.gladir.com/os2-0');
  Dummy := AddButton(17, 12, 12, '  ~O~K  ', cmOK, True);
  Dummy := DlgExec;
  DlgEnd;
  DlgPop;
End;

{ ---- contenu de l'aide ---- }

Procedure BuildHelp1;
Begin
  HT('AIDE', 'Sommaire');
  H('=Zero Turbo Debugger - Sommaire de l''aide');
  H('');
  H('  ~Utiliser l''aide|UTILISER~          ~Index|INDEX~');
  H('');
  H('=Environnement');
  H('  ~Les menus|MENUS~                  ~Touches|TOUCHES~');
  H('  ~Fen^xtres|FENETRE~                   ~Souris|SOURIS~');
  H('  ~Fen^xtre OS/2 et plein ^ecran|SESSION~');
  H('  ~Ligne de commande|LIGNE~          ~Options et TD.CFG|OPTIONS~');
  H('');
  H('=D^eboguer');
  H('  ~Charger un programme|FICHIER~       ~Ex^ecuter, pas ^a pas|EXECUTER~');
  H('  ~Points d''arr^xt|ARRETS~            ~Expressions|EXPRESSIONS~');
  H('  ~Fen^xtre CPU|CPU~                 ~Fen^xtre Module|MODULE~');
  H('  ~Espions et inspecteurs|DONNEES~    ~Variables|VARIABLES~');
  H('  ~Registres|REGISTRES~                ~M^emoire|MEMOIRE~');
  H('  ~Pile des appels|PILE~          ~Journal|JOURNAL~');
  H('  ~Coprocesseur|FPU~             ~Historique|HISTORIQUE~');
  H('  ~Assembleur|ASSEMBLEUR~               ~Macros|MACROS~');
  H('');
  H('=A savoir');
  H('  ~Comment fonctionne le d^ebogage|NOYAU~');
  H('  ~Ce qui n''est pas possible|LIMITES~');

  HT('UTILISER', 'Utiliser l''aide');
  H('=Utiliser l''aide');
  H('');
  H('F1 donne l''aide sur ce qui est choisi : un menu, une commande, une');
  H('bo^ite de dialogue (touche F1 dans la bo^ite) ou la fen^xtre active.');
  H('');
  H('Dans la fen^xtre d''aide :');
  H('  Tab, Maj+Tab   choisir un lien (en jaune)');
  H('  Entr^ee         suivre le lien choisi (ou un clic de la souris)');
  H('  Alt+F1         rubrique pr^ec^edente');
  H('  Maj+F1         index de l''aide');
  H('  ^Echap          fermer l''aide');
  H('');
  H('Voir aussi : ~Sommaire|AIDE~, ~Index|INDEX~');

  HT('INDEX', 'Index');
  H('=Index de l''aide');
  H('');
  H('  ~Alt+F10, menus locaux|MENUS~       ~Arguments|EXECUTER~');
  H('  ~Assembleur|ASSEMBLEUR~               ~Coprocesseur|FPU~');
  H('  ~CPU|CPU~                      ~Ctrl+Break|EXECUTER~');
  H('  ~^Echange d''^ecran|OPTIONS~          ~^Edition|EDITION~');
  H('  ~Espions|DONNEES~                  ~Expressions|EXPRESSIONS~');
  H('  ~Fen^xtres|FENETRE~                  ~Fichier|FICHIER~');
  H('  ~Historique|HISTORIQUE~               ~Inspecteur|DONNEES~');
  H('  ~Journal|JOURNAL~                  ~Limites|LIMITES~');
  H('  ~Ligne de commande|LIGNE~        ~Macros|MACROS~');
  H('  ~M^emoire|MEMOIRE~                  ~Menu syst^eme|SYSTEME~');
  H('  ~Module|MODULE~                   ~Noyau (KrnTaskCtl)|NOYAU~');
  H('  ~Options|OPTIONS~                  ~Pile des appels|PILE~');
  H('  ~Points d''arr^xt|ARRETS~           ~Registres|REGISTRES~');
  H('  ~Session OS/2|SESSION~             ~Souris|SOURIS~');
  H('  ~Symboles, carte .MAP|FICHIER~     ~Touches|TOUCHES~');
  H('  ~Variables|VARIABLES~                ~Vue|VUE~');

  HT('MENUS', 'Les menus');
  H('=Les menus');
  H('');
  H('F10 (ou Ctrl+F10) ou Alt+lettre ouvre la barre');
  H('des menus : ~=|SYSTEME~ (Alt+Espace), ~Fichier|FICHIER~, ~^Edition|EDITION~, ~Vue|VUE~,');
  H('~Ex^ecuter|EXECUTER~ (Alt+R), ~Arr^xts|ARRETS~ (Alt+T ou Alt+B), ~Donn^ees|DONNEES~,');
  H('~Options|OPTIONS~, ~Fen^xtre|FENETRE~ (Alt+N ou Alt+W) et ~Aide|AIDE~ (Alt+A ou Alt+H).');
  H('Les lettres anglaises d''origine (R, B, W, H) restent valables.');
  H('');
  H('Chaque volet a son menu local : Alt+F10, Maj+F10 ou le bouton droit');
  H('de la souris. Ses commandes ont aussi un raccourci Ctrl+lettre, actif');
  H('directement dans le volet (Ctrl+G Aller ^a, Ctrl+O Origine...).');
  H('');
  H('Un ^el^ement gris^e n''est pas possible dans l''^etat pr^esent (par exemple');
  H('Tracer sans programme arr^xt^e) ; F1 sur l''^el^ement en dit la raison.');

  HT('SYSTEME', 'Menu syst^eme');
  H('=Menu = (Alt+Espace)');
  H('');
  H('A propos       version et auteur de Zero Turbo Debugger.');
  H('Repeindre      redessine tout l''^ecran (apr^gs un programme qui a ^ecrit');
  H('               par-dessus le d^ebogueur, par exemple sans ^echange d''^ecran).');
  H('Restaurer la disposition : la fen^xtre CPU en haut, les espions en bas.');

  HT('FICHIER', 'Menu Fichier');
  H('=Menu Fichier');
  H('');
  H('Ouvrir : choisit le programme ^a d^eboguer (.EXE d''OS/2 32 bits : PE');
  H('d''OS2PC ou LX) et ses arguments. Le programme est charg^e et arr^xt^e ^a');
  H('son point d''entr^ee ; la fen^xtre CPU montre la premi^gre instruction.');
  H('Changer de r^epertoire : r^epertoire courant (pour Ouvrir et Fichier).');
  H('Informations : programme, ^etat, base et taille de l''image, point');
  H('d''entr^ee, nombre de symboles, m^emoire du syst^eme.');
  H('Session OS/2 : une invite de commandes (EXIT pour revenir).');
  H('Charger des symboles : ajoute une carte .MAP (OS2PC -GD) ; la carte');
  H('PROG.MAP ^a c^ot^e de PROG.EXE est charg^ee toute seule.');
  H('Reloger la table : d^eplace les symboles de la carte ajout^ee (pour');
  H('une carte d''une DLL charg^ee ^a une autre adresse).');
  H('Quitter (Alt+X) : termine le programme d^ebogu^e et le d^ebogueur.');
  H('');
  H('Pour avoir les noms des proc^edures : OS2PC -GD PROG.PAS (carte .MAP).');
  H('Sans carte, on voit les importations (PMWIN.WinGetMsg...), les');
  H('exportations des DLL et le point d''entr^ee (MODULE.Entry).');

  HT('EDITION', 'Menu ^Edition');
  H('=Menu ^Edition');
  H('');
  H('Copier (Maj+F3) : copie l''^el^ement choisi (adresse, valeur, ligne)');
  H('dans le presse-papiers du d^ebogueur (Vue, Presse-papiers).');
  H('Coller (Maj+F4) : dans une ligne de saisie, colle le dernier ^el^ement.');
  H('Copier dans le journal : la ligne choisie va dans le journal.');
  H('Volet dans le journal : tout le volet actif va dans le journal.');

  HT('VUE', 'Menu Vue');
  H('=Menu Vue');
  H('');
  H('Ouvre les fen^xtres : ~Points d''arr^xt|ARRETS~, ~Pile|PILE~, ~Journal|JOURNAL~,');
  H('~Espions|DONNEES~, ~Variables|VARIABLES~, ~Module|MODULE~ (F3), Fichier (texte ou');
  H('hexad^ecimal), ~CPU|CPU~, ~M^emoire|MEMOIRE~, ~Registres|REGISTRES~, ~Coprocesseur|FPU~,');
  H('~Historique|HISTORIQUE~, Presse-papiers, et Autre (une deuxi^gme fen^xtre Module,');
  H('M^emoire ou Fichier).');
  H('');
  H('Hi^erarchie (des objets) est gris^ee : OS2PC n''^ecrit pas de');
  H('description des types dans le programme. Messages de PM est gris^e :');
  H('le noyau n''offre pas de crochet sur les files de messages ^a un autre');
  H('processus. Voir ~Limites|LIMITES~.');
End;

Procedure BuildHelp2;
Begin
  HT('EXECUTER', 'Menu Ex^ecuter');
  H('=Menu Ex^ecuter');
  H('');
  H('Ex^ecuter (F9) : le programme repart jusqu''^a un point d''arr^xt, une');
  H('exception ou sa fin. Ctrl+Break (ou Ctrl+C) l''arr^xte o^v il en est.');
  H('Aller au curseur (F4) : jusqu''^a l''instruction choisie (volet du code)');
  H('ou jusqu''^a la proc^edure de la ligne choisie (fen^xtre Module).');
  H('Tracer (F7) : une instruction ; entre dans les appels (aussi dans les');
  H('DLL). Pas ^a pas (F8) : une instruction, mais un CALL, un REP, un LOOP');
  H('ou un INT s''ex^ecutent en entier.');
  H('Ex^ecuter jusqu''^a (Alt+F9) : jusqu''^a une adresse ou un symbole');
  H('(CARRE, Main, PMWIN.WinGetMsg, 401000h...).');
  H('Jusqu''au retour (Alt+F8) : jusqu''^a l''adresse de retour de la');
  H('proc^edure (cadre EBP, ou [ESP] sur son PUSH EBP).');
  H('Animer : trace en continu, avec un d^elai ; une touche arr^xte.');
  H('Retour arri^gre (Alt+F4) : revient ^a l''instruction pr^ec^edente de');
  H('l''~historique|HISTORIQUE~ (registres seulement).');
  H('Trace d''instruction (Alt+F7) : une instruction machine.');
  H('Arguments : ligne de commande du programme (il est recharg^e).');
  H('R^einitialiser (Ctrl+F2) : termine et recharge le programme.');
  H('');
  H('Les programmes d''OS2PC n''ayant pas de num^eros de ligne, F7 et F8');
  H('avancent d''une instruction, m^eme dans la fen^xtre Module.');

  HT('ARRETS', 'Points d''arr^xt');
  H('=Menu Arr^xts');
  H('');
  H('Basculer (F2) : pose ou retire un point d''arr^xt sur l''instruction');
  H('choisie (ou sur la proc^edure de la ligne, fen^xtre Module).');
  H('A l''adresse (Alt+F2) : une adresse ou un symbole.');
  H('M^emoire chang^ee : s''arr^xte quand des octets changent (global).');
  H('Expression vraie : s''arr^xte quand l''expression devient vraie (global).');
  H('Point d''arr^xt mat^eriel : registre DR0 du processeur, pour une adresse');
  H('dans le code partag^e d''une DLL (un INT 3 y arr^xterait aussi les');
  H('autres programmes) ; un seul ^a la fois.');
  H('Tout supprimer : retire tous les points d''arr^xt.');
  H('');
  H('Fen^xtre Points d''arr^xt, menu local : Options (condition, nombre de');
  H('passages, action : arr^xter, ^ecrire une expression dans le journal ou');
  H('ex^ecuter une affectation comme  eax := 0  puis continuer), Ajouter,');
  H('Retirer, Activer/d^esactiver.');
  H('');
  H('Les points d''arr^xt globaux font ex^ecuter le programme instruction');
  H('par instruction (les appels de DLL et du noyau ^a pleine vitesse) :');
  H('c''est lent, comme dans l''original.');

  HT('DONNEES', 'Menu Donn^ees');
  H('=Menu Donn^ees');
  H('');
  H('Inspecter : ouvre un inspecteur sur une ~expression|EXPRESSIONS~ (valeur en');
  H('d^ecimal, hexad^ecimal, caract^gre, et la m^emoire point^ee).');
  H('^Evaluer/modifier (Ctrl+F4) : ^evalue une expression ; si elle d^esigne');
  H('un registre, un drapeau ou la m^emoire, une nouvelle valeur peut y');
  H('^xtre ^ecrite.');
  H('Ajouter un espion (Ctrl+F7) : l''expression est r^e^evalu^ee ^a chaque');
  H('arr^xt dans la fen^xtre Espions.');
  H('Valeur de retour : EAX (et ST(0)) apr^gs le retour d''une fonction.');

  HT('EXPRESSIONS', 'Expressions');
  H('=Expressions');
  H('');
  H('Nombres : 123 (d^ecimal), $7B ou 0x7B ou 7Bh (hexad^ecimal), ''A''.');
  H('Registres : eax ebx ecx edx esi edi ebp esp eip efl, ax.. al ah..,');
  H('cs ds es fs ; drapeaux cf zf sf of pf af if df (0 ou 1).');
  H('Symboles : CARRE, Main, TDDEMO.Entry, PMWIN.WinGetMsg ; @nom.');
  H('M^emoire : [expr] (double mot), byte ptr [..], word ptr [..],');
  H('dword ptr [..], Mem[..] MemW[..] MemL[..], expr^ ; st(0)..st(7).');
  H('Op^erateurs : + - * / div mod and or xor not shl shr, et ceux du C :');
  H('& | ^ ~ << >> %, comparaisons = <> != == < > <= >=.');
  H('Format apr^gs une virgule : ,h hexad^ecimal ,d d^ecimal ,c caract^gre');
  H(',s cha^ine (z^ero final) ,m 16 octets ,p pointeur.');
  H('Exemples :  [ebp+8]   byte ptr [esi],c   eax*4+1   [esp],p');

  HT('CPU', 'Fen^xtre CPU');
  H('=Fen^xtre CPU');
  H('');
  H('Cinq volets (Tab, Maj+Tab) : code d^esassembl^e, registres, drapeaux,');
  H('m^emoire (donn^ees) et pile. Le triangle marque EIP (code) et ESP');
  H('(pile) ; les points d''arr^xt sont en rouge, les registres chang^es');
  H('par le dernier pas en jaune.');
  H('');
  H('Code : fl^eches, Pg.Pr^ec, Pg.Suiv ; Ctrl+G aller ^a, Ctrl+O origine');
  H('(EIP), Ctrl+F suivre (saut, appel), Ctrl+C appelant, Ctrl+P pr^ec^edent,');
  H('Ctrl+S chercher, Ctrl+N nouvel EIP, Ctrl+A ~assembler|ASSEMBLEUR~ (ou taper).');
  H('Registres : Ctrl+I incr^ementer, Ctrl+D d^ecr^ementer, Ctrl+Z z^ero,');
  H('Ctrl+C changer (ou taper la valeur), Ctrl+R 16/32 bits.');
  H('Drapeaux : Espace, Entr^ee ou Ctrl+T inverse le drapeau.');
  H('M^emoire : voir ~M^emoire|MEMOIRE~. Pile : Ctrl+G, Ctrl+O (ESP), Ctrl+F suivre.');

  HT('MODULE', 'Fen^xtre Module');
  H('=Fen^xtre Module');
  H('');
  H('Montre le source du programme (PROG.PAS trouv^e ^a c^ot^e de PROG.EXE,');
  H('ou dans les r^epertoires de -sd et d''Options, Chemin des sources).');
  H('OS2PC n''^ecrit pas de num^eros de ligne : le triangle marque l''en-t^xte');
  H('de la proc^edure o^v se trouve EIP (trouv^ee par la carte .MAP et la');
  H('lecture du source), pas la ligne exacte. F2 sur une ligne pose un');
  H('point d''arr^xt au d^ebut de sa proc^edure, F4 y va. Pour suivre');
  H('instruction par instruction, voir la fen^xtre ~CPU|CPU~.');
  H('Menu local : Inspecter et Espion (mot du curseur), Module, Fichier,');
  H('Ligne, Chercher, Suivant, Origine, Aller au code.');
End;

Procedure BuildHelp3;
Begin
  HT('REGISTRES', 'Registres');
  H('=Registres');
  H('');
  H('Les registres du fil arr^xt^e : eax ebx ecx edx esi edi ebp esp eip');
  H('efl (EFLAGS), cs ds es fs (lecture seule). Une nouvelle valeur est');
  H('^ecrite par le noyau (KrnTaskCtl 63) ; EIP peut ^xtre chang^e (Ctrl+N');
  H('dans le code). Les drapeaux c z s o p a i d se changent un par un.');

  HT('MEMOIRE', 'M^emoire');
  H('=M^emoire (fen^xtre M^emoire, volet du CPU)');
  H('');
  H('Lue et ^ecrite par le noyau, 4 Ko au plus par appel : l''image du');
  H('programme et la m^emoire hors de la fen^xtre des processus (pile,');
  H('tas, DLL). Fl^eches et pages ; taper des octets les ^ecrit. Les 4 Ko');
  H('sous ESP ne s''^ecrivent pas : le programme s''ex^ecute en anneau 0 et le');
  H('noyau y garde le contexte du fil arr^xt^e.');
  H('Menu local : Aller ^a (Ctrl+G), Chercher (octets ou ''texte''), Suivant,');
  H('Modifier, Suivre (code ou donn^ees), Pr^ec^edent, Afficher comme (octets,');
  H('mots, doubles mots, Comp, Float, Real, Double, Extended), Bloc');
  H('(effacer, d^eplacer, remplir, lire un fichier, ^ecrire un fichier).');

  HT('VARIABLES', 'Variables');
  H('=Fen^xtre Variables');
  H('');
  H('En haut : les symboles du programme (proc^edures de la carte .MAP,');
  H('cases d''importation avec leur valeur). En bas : les param^etres');
  H('([ebp+8], [ebp+0Ch]...) et les locales ([ebp-4]...) du cadre courant,');
  H('en doubles mots. OS2PC n''^ecrit pas de table des variables : les');
  H('variables globales n''ont pas de nom (on les voit par leur adresse).');

  HT('PILE', 'Pile des appels');
  H('=Fen^xtre Pile');
  H('');
  H('La cha^ine des cadres EBP : la proc^edure o^v se trouve EIP, puis');
  H('les appelants (adresse de retour, EBP du cadre). Entr^ee ou Ctrl+I :');
  H('montre l''appel dans la fen^xtre CPU ; Ctrl+L : ses param^etres et');
  H('locales dans la fen^xtre Variables.');

  HT('JOURNAL', 'Journal');
  H('=Fen^xtre Journal');
  H('');
  H('Les ^ev^enements : chargement, points d''arr^xt, exceptions, fin du');
  H('programme, actions des points d''arr^xt, lignes copi^ees. Menu local :');
  H('Ouvrir le fichier (copie aussi le journal dans un fichier), Fermer,');
  H('Journal actif, Ajouter un commentaire, Effacer.');

  HT('FPU', 'Coprocesseur');
  H('=Fen^xtre Coprocesseur');
  H('');
  H('La pile ST(0)..ST(7) (valide, z^ero, sp^ecial, vide), le mot de');
  H('contr^ole (masques, pr^ecision, arrondi), le mot d''^etat (exceptions,');
  H('codes de condition, sommet) et les derni^gres adresses. L''^etat vient');
  H('du noyau (KrnTaskCtl 71 : 108 octets au format de FNSAVE) et y');
  H('retourne (72). Menu local : Z^ero, Vider, Changer ST(i), Mot de contr^ole.');

  HT('HISTORIQUE', 'Historique');
  H('=Fen^xtre Historique');
  H('');
  H('Les instructions ex^ecut^ees par F7 et F8 (et pendant Ex^ecuter avec');
  H('l''historique complet : pas ^a pas, lent). Retour arri^gre (Alt+F4 ou');
  H('Ctrl+R) remet les registres d''avant l''instruction : la m^emoire');
  H('chang^ee par les instructions n''est pas restaur^ee.');

  HT('ASSEMBLEUR', 'Assembleur');
  H('=Assembleur (Ctrl+A dans le code, ou taper une lettre)');
  H('');
  H('Une instruction en syntaxe Intel est assembl^ee ^a l''adresse choisie');
  H('et ^ecrite dans le programme : mov push pop inc dec add or adc sbb and');
  H('sub xor cmp test xchg lea not neg mul imul div idiv shl shr sar rol');
  H('ror rcl rcr jmp call jcc loop jecxz int ret leave nop pushad popad');
  H('pushfd popfd cdq clc stc cmc cli sti cld std movsb/d stosb/d lodsb/d,');
  H('rep et repne, db (octets et ''texte''). Exemples :');
  H('  mov eax,[ebp+8]   add dword ptr [esi],10h   jnz 401020h   db 90h,90h');

  HT('OPTIONS', 'Menu Options');
  H('=Menu Options');
  H('');
  H('Langage : nombres en d^ecimal (source, Pascal : $ pour l''hexad^ecimal)');
  H('ou assembleur (un nombre avec A..F est hexad^ecimal).');
  H('~Macros|MACROS~ : touches enregistr^ees.');
  H('Affichage : ^echange d''^ecran (aucun, intelligent : pour Ex^ecuter, les');
  H('appels saut^es et les retours, toujours), format des entiers, taille');
  H('des tabulations, d^elai d''Animer. Le nombre de lignes de l''^ecran est');
  H('celui de la session (VioGetMode, jusqu''^a 50) ; l''^ecran texte');
  H('d''OS2-Zero a aujourd''hui 25 lignes (MODE CO80,50 le refuse).');
  H('Chemin des sources : r^epertoires (s^epar^es par ;).');
  H('Enregistrer / Restaurer les options : fichier TD.CFG (texte NOM=VALEUR :');
  H('options, macros, disposition des fen^xtres, espions).');

  HT('MACROS', 'Macros');
  H('=Macros');
  H('');
  H('Alt+= (Options, Macros, Cr^eer) : demande une touche, puis enregistre');
  H('les touches suivantes jusqu''^a Alt+- (Arr^xter l''enregistrement). La');
  H('touche choisie rejoue ensuite la suite. Supprimer, Tout supprimer.');
  H('Les macros sont gard^ees par Enregistrer les options (TD.CFG).');

  HT('FENETRE', 'Menu Fen^xtre');
  H('=Menu Fen^xtre');
  H('');
  H('Zoom (F5), Suivante (F6), Volet suivant (Tab), Taille/position');
  H('(Ctrl+F5 : fl^eches pour d^eplacer, Maj+fl^eches pour la taille, Entr^ee),');
  H('Ic^one/restaurer, Fermer (Alt+F3), Annuler la fermeture (Alt+F6),');
  H('^Ecran utilisateur (Alt+F5 : l''^ecran du programme, une touche revient).');
  H('Alt+1 ^a Alt+9 activent une fen^xtre par son num^ero, Alt+0 la liste.');
  H('Souris (plein ^ecran) : tirer le titre d^eplace, tirer le coin bas droit');
  H('change la taille, la case [^] agrandit, [-] ferme.');
End;

Procedure BuildHelp4;
Begin
  HT('TOUCHES', 'Touches');
  H('=Touches');
  H('');
  H('F1 Aide   F2 Arr^xt   F3 Module   F4 Ici   F5 Zoom   F6 Suivante');
  H('F7 Tracer   F8 Pas ^a pas   F9 Ex^ecuter   F10 Menus');
  H('Alt+F1 Rubrique pr^ec^edente   Alt+F2 Arr^xt ^a   Alt+F3 Fermer');
  H('Alt+F4 Retour arri^gre   Alt+F5 ^Ecran utilisateur   Alt+F6 Annuler');
  H('Alt+F7 Instruction   Alt+F8 Jusqu''au retour   Alt+F9 Ex^ecuter jusqu''^a');
  H('Alt+F10 Menu local   Alt+X Quitter   Alt+1..9 Fen^xtre   Alt+0 Liste');
  H('Ctrl+F2 R^einitialiser   Ctrl+F4 ^Evaluer   Ctrl+F5 Taille');
  H('Ctrl+F7 Espion   Maj+F1 Index   Maj+F3 Copier   Maj+F4 Coller');
  H('Tab / Maj+Tab Volet   Ctrl+lettre raccourci du menu local');
  H('Ctrl+Break (ou Ctrl+C) arr^xte le programme qui s''ex^ecute.');

  HT('SOURIS', 'Souris');
  H('=Souris');
  H('');
  H('Clic : choisit une ligne, active une fen^xtre ou un volet ; double clic');
  H('(ou Entr^ee) : inspecter, changer. Bouton droit : menu local.');
  H('Barre des menus, bo^ites de dialogue, aide : comme au clavier.');
  H('Dans une fen^xtre OS/2, la souris vient de la console de PMVIOP');
  H('(clics seulement : pas de tirer pour d^eplacer une fen^xtre).');

  HT('SESSION', 'Fen^xtre OS/2 et plein ^ecran');
  H('=Fen^xtre OS/2 et plein ^ecran');
  H('');
  H('TD est un programme en mode texte (VIO) : il tourne en plein ^ecran');
  H('ou dans une fen^xtre OS/2 du bureau. Dans une fen^xtre, PM garde');
  H('Alt+F4, Alt+F5, Alt+F9 et Alt+F10 ; F10 ou Ctrl+F10 ouvre les menus,');
  H('Alt+Espace le menu de la fen^xtre, Maj+F10');
  H('(ou le bouton droit) le menu local ; les commandes de ces touches sont');
  H('dans les menus. Ctrl+Break n''arrive pas au d^ebogueur dans une');
  H('fen^xtre : Ctrl+C arr^xte le programme qui s''ex^ecute. Le programme');
  H('d^ebogu^e partage la session : son ^ecran est l''^ecran utilisateur');
  H('(Alt+F5).');

  HT('LIGNE', 'Ligne de commande');
  H('=Ligne de commande');
  H('');
  H('TD [options] [programme [arguments]]');
  H('  -sd<r^ep>  r^epertoires des sources (s^epar^es par ;)');
  H('  -c<fich>  fichier de configuration (TD.CFG par d^efaut)');
  H('  -p        sans souris');
  H('  -ds       ^echange d''^ecran toujours, -dn jamais, -dp intelligent');
  H('  -h, -?    aide sur la ligne de commande');
  H('  /TEST     essais sur un vrai programme (r^esultats sur COM1)');

  HT('NOYAU', 'Comment fonctionne le d^ebogage');
  H('=Comment fonctionne le d^ebogage');
  H('');
  H('Le programme est lanc^e par DosExecPgm avec EXEC_TRACE : le noyau');
  H('d''OS2-Zero le rattache ^a TD (KrnTaskCtl 60) et l''arr^xte ^a son point');
  H('d''entr^ee. Ensuite KrnTaskCtl 61 donne son ^etat, 62/63 ses registres,');
  H('64/65 sa m^emoire, 66 le fait repartir (normalement ou d''un pas : TF),');
  H('67 l''arr^xte (Ctrl+Break), 68 le termine, 69 donne son image, 70 pose');
  H('le point d''arr^xt mat^eriel (DR0), 71/72 lisent et ^ecrivent l''^etat du');
  H('coprocesseur. Les points d''arr^xt sont des INT 3 pos^es en repartant');
  H('et retir^es ^a l''arr^xt : la m^emoire montr^ee est celle du programme.');

  HT('LIMITES', 'Limites');
  H('=Ce qui n''est pas possible');
  H('');
  H('- Pas de pas ^a pas par ligne de source ni de variables nomm^ees :');
  H('  OS2PC n''^ecrit pas d''informations de d^ebogage (num^eros de ligne,');
  H('  types, variables). La fen^xtre Module travaille par proc^edure.');
  H('- Hi^erarchie (objets) et Messages de PM : gris^es (pas de types, pas');
  H('  de crochet sur les messages d''un autre processus).');
  H('- Retour arri^gre : registres seulement, pas la m^emoire.');
  H('- Un seul point d''arr^xt mat^eriel (DR0, ex^ecution).');
  H('- Pas de d^ebogage ^a distance ni de programme DOS ou 16 bits.');
  H('- Le nombre de lignes de l''^ecran est celui de la session.');
End;

Procedure BuildHelp;
Begin
  TxInit(HelpT);
  NTopic := 0;
  BuildHelp1;
  BuildHelp2;
  BuildHelp3;
  BuildHelp4;
End;

{ ==================================================================== }
{ Partie 16 - Commandes                                                }
{ ==================================================================== }

Var
  LastFind : String;
  LastFindKind : LongInt;

Function MenuItemText(I : LongInt) : String;
Var K, N : LongInt;
Begin
  If (MICmd[I] >= cmWin1) And (MICmd[I] <= cmWin1 + 8) Then
  Begin
    N := MICmd[I] - cmWin1 + 1;
    MenuItemText := '';
    For K := 0 To MaxWin - 1 Do
      If Wins[K].Used And (Wins[K].Num = N) Then
        MenuItemText := '~' + Chr(48 + N) + '~ ' + Copy(WinTitle(K), 1, 26);
    Exit;
  End;
  MenuItemText := MIText[I];
End;

Function Stopped : Boolean;
Begin
  Stopped := (Pid <> 0) And (DState = 2);
End;

Function CmdEnabled(Cmd : LongInt) : Boolean;
Var W : LongInt;
Begin
  W := TopWin;
  Case Cmd Of
    cmRun, cmGoCursor, cmTrace, cmStep, cmExecTo, cmUntilRet, cmAnimate, cmInstrTrace, cmNewEip, cmAssemble,
    cmRegInc, cmRegDec, cmRegZero, cmRegChange, cmFlagToggle, cmFuncRet, cmFpuZero, cmFpuEmpty, cmFpuChange,
    cmFpuCtl, cmDumpChange, cmBlkClear, cmBlkMove, cmBlkSet, cmBlkRead, cmLocals, cmWChange, cmCaller, cmOrigin :
      CmdEnabled := Stopped;
    cmBackTrace, cmHistReverse : CmdEnabled := Stopped And (NHist > 0);
    cmReset : CmdEnabled := ExePath <> '';
    cmVHier, cmVMsgs : CmdEnabled := False;
    cmUndoClose : CmdEnabled := HaveClosed;
    cmMacStop : CmdEnabled := RecMac >= 0;
    cmMacCreate : CmdEnabled := RecMac < 0;
    cmMacRemove, cmMacDelAll : CmdEnabled := NMac > 0;
    cmLogClose : CmdEnabled := LogFileOn;
    cmReloc : CmdEnabled := ExtraMap <> '';
    cmBpDelAll : CmdEnabled := BpN > 0;
    cmBpRemove, cmBpOptions, cmBpEnable : CmdEnabled := BpN > 0;
    cmWRemove, cmWEdit, cmWDelAll : CmdEnabled := NWatch > 0;
    cmClipRemove, cmClipDelAll : CmdEnabled := NClip > 0;
    cmZoom, cmNext, cmNextPane, cmSizeMove, cmIconize, cmClose, cmCopy, cmCopyLog, cmDumpLog : CmdEnabled := W >= 0;
    cmBpToggle, cmBpAt, cmBpMem, cmBpExpr, cmBpHw, cmGoto, cmFollow, cmPrevious, cmViewSource, cmSymLoad,
    cmBlkWrite, cmFollowNear, cmFollowData :
      CmdEnabled := Pid <> 0;
  Else
    CmdEnabled := True;
  End;
End;

{ ------------------------------------------------- disposition }

Procedure DefaultLayout;
Var K, W : LongInt;
Begin
  For K := 0 To MaxWin - 1 Do Wins[K].Used := False;
  NZ := 0;
  W := NewWin(wkWatch, 0, ScrH - 7, ScrW - 1, DeskBot);
  W := NewWin(wkCPU, 0, DeskTop, ScrW - 1, ScrH - 8);
  If W >= 0 Then
  Begin
    Wins[W].CTop := Regs[8]; Wins[W].CSel := Regs[8];
    Wins[W].DAddr := DataVa And Not 15; Wins[W].DSel := Wins[W].DAddr;
  End;
  Wins[FindWin(wkWatch)].Num := 2;
  Wins[W].Num := 1;
End;

{ fenetre de taille moyenne decalee selon le nombre de fenetres }
Function OpenAt(Kind, W, H : LongInt) : LongInt;
Var X, Y : LongInt;
Begin
  X := 2 + (NZ Mod 6) * 3;
  Y := DeskTop + 1 + (NZ Mod 6);
  If X + W > ScrW Then X := ScrW - W;
  If Y + H - 1 > DeskBot Then Y := MaxI(DeskTop, DeskBot - H + 1);
  OpenAt := OpenWin(Kind, X, Y, X + W - 1, Y + H - 1);
End;

Function OpenNewAt(Kind, W, H : LongInt) : LongInt;
Var X, Y : LongInt;
Begin
  X := 2 + (NZ Mod 6) * 3;
  Y := DeskTop + 1 + (NZ Mod 6);
  If X + W > ScrW Then X := ScrW - W;
  If Y + H - 1 > DeskBot Then Y := MaxI(DeskTop, DeskBot - H + 1);
  OpenNewAt := NewWin(Kind, X, Y, X + W - 1, Y + H - 1);
End;

Procedure OpenModule(NewOne : Boolean);
Var W : LongInt;
Begin
  If FName[0] = '' Then LoadModuleSource;
  If NewOne Then W := OpenNewAt(wkModule, 72, ScrH - 8) Else W := OpenAt(wkModule, 72, ScrH - 8);
  If W < 0 Then Exit;
  Wins[W].FIdx := 0;
  If EipLine >= 0 Then
  Begin
    Wins[W].Sel := EipLine;
    Wins[W].Top := MaxI(0, EipLine - 3);
  End;
End;

Procedure OpenFileWin(NewOne : Boolean);
Var Nm : String; Slot, W : LongInt;
Begin
  Nm := '';
  If Not FileDialog('Fichier', '*.*', Nm, 'VUE') Then Exit;
  Slot := FreeFileSlot;
  If Not LoadFileSlot(Slot, Nm) Then
  Begin
    ErrorBox(Acc('Impossible de lire ') + Nm);
    Exit;
  End;
  W := OpenNewAt(wkFile, 74, ScrH - 8);
  If W >= 0 Then Wins[W].FIdx := Slot;
End;

{ ------------------------------------------------- programme }

Procedure LoadProgram(Path, Args : String);
Var W : LongInt; Old : String;
Begin
  Old := UpStr(ExePath);
  ExePath := FullPath(Path);
  If (Pos('.', NameOf(ExePath)) = 0) And FileExists(ExePath + '.EXE') Then ExePath := ExePath + '.EXE';
  ExeArgs := Args;
  If Not FileExists(ExePath) Then
  Begin
    ErrorBox(Acc('Programme introuvable : ') + ExePath);
    ExePath := '';
    Exit;
  End;
  { un autre programme : ses adresses n'ont rien a voir avec celles des
    points d'arret d'avant (un INT 3 au milieu d'une instruction le ferait
    planter) ; ils sont retires, comme l'historique }
  If UpStr(ExePath) <> Old Then
  Begin
    KillDebuggee;
    If BpN > 0 Then JLog(Acc('Nouveau programme : ') + IStr(BpN) + Acc(' point(s) d''arr^xt retir^e(s)'));
    BpN := 0;
    NHist := 0;
  End;
  If Not StartDebug Then
  Begin
    ErrorBox(StopMsg);
    Exit;
  End;
  LoadModuleSource;
  VarEbp := 0;
  W := FindWin(wkCPU);
  If W < 0 Then DefaultLayout;
  For W := 0 To MaxWin - 1 Do
    If Wins[W].Used Then
    Begin
      Wins[W].CTop := Regs[8]; Wins[W].CSel := Regs[8];
      Wins[W].DAddr := DataVa And Not 15; Wins[W].DSel := Wins[W].DAddr;
      Wins[W].Top := 0; Wins[W].Sel := 0;
    End;
  SyncAfterStop;
End;

Procedure CmdOpen;
Var Nm, A : String; I, J, R : LongInt;
Begin
  Nm := ExePath;
  If Not FileDialog('Ouvrir un programme', '*.EXE', Nm, 'FICHIER') Then Exit;
  A := ExeArgs;
  DlgPush;
  DlgBegin(56, 9, 'Arguments du programme', 'EXECUTER');
  Dummy := AddStatic(3, 2, Copy(Nm, 1, 50));
  I := AddInputL(3, 3, 50, '~A~rguments', A, 200);
  Dummy := AddButton(13, 6, 12, '  ~O~K  ', cmOK, True);
  Dummy := AddButton(29, 6, 12, 'Annuler', cmCancel, False);
  SetFocus(I);
  R := DlgExec;
  A := Ctl[I].Text;
  DlgEnd;
  DlgPop;
  If R <> cmOK Then Exit;
  J := 0;
  If J = 0 Then LoadProgram(Nm, A);
End;

Procedure CmdGetInfo;
Var S : String; Mem : Array[0..3] Of LongInt;
Begin
  If ExePath = '' Then S := Acc('Aucun programme charg^e.|')
  Else
  Begin
    S := 'Programme : ' + ExePath + '|';
    If ExeArgs <> '' Then S := S + 'Arguments : ' + ExeArgs + '|';
    Case DState Of
      1 : S := S + Acc('^Etat : s''ex^ecute|');
      2 : S := S + Acc('^Etat : arr^xt^e (') + EventName(LastEv) + ')|';
      3 : S := S + Acc('^Etat : termin^e, code de sortie ') + IStr(ExitCode) + '|';
    Else
      S := S + Acc('^Etat : non charg^e|');
    End;
    If Pid <> 0 Then
    Begin
      S := S + 'PID ' + IStr(Pid) + ', image ' + Hex8(ImgBase) + ' (' + IStr(ImgSize) + ' octets)';
      If ImgLx <> 0 Then S := S + ', LX';
      S := S + Acc('|Point d''entr^ee ') + Hex8(ImgEntry) + ', ' + IStr(SymN) + ' symboles, ' + IStr(AliN) + ' alias|';
    End;
  End;
  FillChar(Mem, SizeOf(Mem), 0);
  If DosQuerySysInfo(17, 17, LongInt(@Mem), 4) = 0 Then
    S := S + Acc('M^emoire du syst^eme : ') + IStr(Mem[0] Div 1024) + ' Ko';
  Dummy := MsgBox(S, 'Informations', mbOK);
End;

Procedure CmdShell;
Var Rc, K : LongInt; Msg : String; Res : Array[0..1] Of LongInt;
Begin
  For K := 0 To ScrH * ScrW - 1 Do UserScr[K] := $0720;
  Msg := Acc('Tapez EXIT pour revenir ^a Zero Turbo Debugger...');
  For K := 1 To Length(Msg) Do UserScr[K - 1] := $0700 Or Ord(Msg[K]);
  UserCurX := 0; UserCurY := 1;
  UserValid := True;
  ReleaseMouse;
  ShowUserScreen;
  SetArgs(ComSpec, '');
  Res[0] := 0; Res[1] := 0;
  Rc := DosExecPgm(LongInt(@FailBuf), 64, 0, LongInt(@ArgBuf), 0, LongInt(@Res), Z(ComSpec));
  SaveUserScreen;
  Invalidate;
  If Rc <> 0 Then ErrorBox(Acc('Impossible de lancer ') + ComSpec + ' (erreur ' + IStr(Rc) + ').');
End;

{ ------------------------------------------------- presse-papiers }

Procedure ClipAdd(K, T : String);
Var I : LongInt;
Begin
  If NClip >= MaxClip Then
  Begin
    For I := 1 To MaxClip - 1 Do
    Begin
      ClipT[I - 1] := ClipT[I]; ClipK[I - 1] := ClipK[I];
    End;
    NClip := MaxClip - 1;
  End;
  ClipK[NClip] := Copy(K, 1, 12);
  ClipT[NClip] := Copy(T, 1, 78);
  Inc(NClip);
End;

{ element choisi du volet actif : genre (Adresse, Valeur, Texte), valeur
  courte (pour Coller), texte de la ligne }
Procedure CurItem(Var K, V, T : String);
Var W, A : LongInt; Bad : Boolean;
Begin
  K := ''; V := ''; T := '';
  W := TopWin;
  If W < 0 Then Exit;
  Case Wins[W].Kind Of
    wkCPU :
      Case Wins[W].Pane Of
        pnCode : Begin K := 'Adresse'; V := Hex8(Wins[W].CSel) + 'h'; T := CodeLine(Wins[W].CSel, Bad); End;
        pnRegs : If Wins[W].RSel <= 9 Then Begin K := 'Valeur'; V := Hex8(Regs[Wins[W].RSel]) + 'h'; T := RegRowN[Wins[W].RSel] + ' ' + V; End;
        pnFlags : Begin K := 'Valeur'; V := IStr((Regs[9] Shr FlagBit[Wins[W].FSel]) And 1); T := FlagLet[Wins[W].FSel] + '=' + V; End;
        pnDump : Begin K := 'Adresse'; V := Hex8(Wins[W].DSel) + 'h'; T := 'ds:' + V; End;
        pnStack :
          Begin
            A := 0;
            Dummy := ReadMem(Wins[W].SSel, 4, LongInt(@A));
            K := 'Valeur'; V := Hex8(A) + 'h'; T := 'ss:' + Hex8(Wins[W].SSel) + ' ' + Hex8(A);
          End;
      End;
    wkDump : Begin K := 'Adresse'; V := Hex8(Wins[W].DSel) + 'h'; T := 'ds:' + V; End;
    wkRegs : If Wins[W].RSel <= 9 Then Begin K := 'Valeur'; V := Hex8(Regs[Wins[W].RSel]) + 'h'; T := RegRowN[Wins[W].RSel] + ' ' + V; End;
    wkWatch : If Wins[W].Sel < NWatch Then Begin K := 'Expression'; V := WExpr[Wins[W].Sel]; T := ListText(W, Wins[W].Sel); End;
    wkVars :
      If (Wins[W].Pane = 0) And (Wins[W].Sel < NVar) Then
      Begin
        K := 'Symbole'; V := SymS[VarIdx[Wins[W].Sel]]; T := VarLine(Wins[W].Sel);
      End
      Else If Wins[W].Pane = 1 Then
      Begin
        K := 'Expression'; A := LocalOff(Wins[W].Sel2);
        If A > 0 Then V := '[ebp+' + IStr(A) + ']' Else V := '[ebp' + IStr(A) + ']';
        T := LocalLine(Wins[W].Sel2);
      End;
    wkModule, wkFile :
      If Wins[W].Sel < FTxt[Wins[W].FIdx].N Then
      Begin
        K := 'Texte'; T := TxGet(FTxt[Wins[W].FIdx], Wins[W].Sel); V := Trim(T);
      End;
    wkInspect : Begin K := 'Expression'; V := Wins[W].Expr; T := Wins[W].Expr + ' = ' + EvalText(Wins[W].Expr); End;
  Else
    If Wins[W].Sel < ListCount(W) Then
    Begin
      K := 'Texte'; T := ListText(W, Wins[W].Sel); V := Trim(T);
      If Wins[W].Kind = wkHist Then Begin K := 'Adresse'; V := Hex8(HistA[Wins[W].Sel]) + 'h'; End;
      If Wins[W].Kind = wkStack Then Begin K := 'Adresse'; V := Hex8(StkR[Wins[W].Sel]) + 'h'; End;
      If Wins[W].Kind = wkBreak Then Begin K := 'Adresse'; V := Hex8(BpA[Wins[W].Sel]) + 'h'; End;
    End;
  End;
End;

Procedure CmdCopy;
Var K, V, T : String;
Begin
  CurItem(K, V, T);
  If V = '' Then
  Begin
    StatusErr := Acc('Rien ^a copier ici');
    Exit;
  End;
  ClipAdd(K, V);
  StatusInfo := Acc('Copi^e : ') + V;
End;

Procedure CmdCopyLog;
Var K, V, T : String;
Begin
  CurItem(K, V, T);
  If T = '' Then T := V;
  If T <> '' Then JLog(T);
End;

Procedure CmdDumpLog;
Var W, Y, X : LongInt; S : String;
Begin
  W := TopWin;
  If W < 0 Then Exit;
  DrawAll;
  JLog('--- ' + WinTitle(W) + ' ---');
  For Y := Wins[W].Y1 + 1 To Wins[W].Y2 - 1 Do
  Begin
    S := '';
    For X := Wins[W].X1 + 1 To Wins[W].X2 - 1 Do S := S + Chr(Scr[Y * ScrW + X] And 255);
    While (S <> '') And (S[Length(S)] = ' ') Do Delete(S, Length(S), 1);
    JLog(S);
  End;
End;

{ ------------------------------------------------- saisies }

Function AskExpr(Title, Lbl : String; Var S : String; HelpId : String) : Boolean;
Begin
  AskExpr := InputBox(Title, Lbl, S, 79, HelpId) And (Trim(S) <> '');
End;

Function AskAddr(Title : String; Var A : LongInt; HelpId : String) : Boolean;
Var S : String;
Begin
  AskAddr := False;
  S := '';
  If Not AskExpr(Title, Acc('~A~dresse ou symbole'), S, HelpId) Then Exit;
  If Not EvalNum(S, A) Then
  Begin
    ErrorBox(Acc(EvErr));
    Exit;
  End;
  AskAddr := True;
End;

{ ------------------------------------------------- points d'arret }

Function AddBp(Kind, A : LongInt) : LongInt;
Begin
  AddBp := -1;
  If BpN >= MaxBp Then
  Begin
    ErrorBox(Acc('Trop de points d''arr^xt'));
    Exit;
  End;
  BpA[BpN] := A; BpKind[BpN] := Kind; BpOn[BpN] := True;
  BpPass[BpN] := 1; BpCount[BpN] := 0; BpAct[BpN] := baBreak; BpLen[BpN] := 4;
  BpCond[BpN] := ''; BpExpr[BpN] := '';
  AddBp := BpN;
  Inc(BpN);
End;

Procedure DelBp(I : LongInt);
Var K, J : LongInt;
Begin
  If (I < 0) Or (I >= BpN) Then Exit;
  For K := I To BpN - 2 Do
  Begin
    BpA[K] := BpA[K + 1]; BpKind[K] := BpKind[K + 1]; BpOn[K] := BpOn[K + 1]; BpPass[K] := BpPass[K + 1];
    BpCount[K] := BpCount[K + 1]; BpAct[K] := BpAct[K + 1]; BpLen[K] := BpLen[K + 1]; BpCond[K] := BpCond[K + 1];
    BpExpr[K] := BpExpr[K + 1]; BpOrig[K] := BpOrig[K + 1];
    For J := 0 To 15 Do BpSnap[K, J] := BpSnap[K + 1, J];
  End;
  Dec(BpN);
End;

Procedure ToggleBpAt(A : LongInt);
Var I : LongInt;
Begin
  I := BpIndex(A);
  If I >= 0 Then
  Begin
    DelBp(I);
    StatusInfo := Acc('Point d''arr^xt retir^e ^a ') + Hex8(A);
    Exit;
  End;
  If InImage(A) Then I := AddBp(bkCode, A)
  Else I := AddBp(bkHw, A);
  If I >= 0 Then
  Begin
    StatusInfo := Acc('Point d''arr^xt n'#248' ') + IStr(I + 1) + Acc(' ^a ') + Hex8(A) + ' ' + SymNear(A, $FFFF);
    If BpKind[I] = bkHw Then StatusInfo := StatusInfo + Acc(' (mat^eriel : hors de l''image)');
  End;
End;

{ adresse de la proc^edure de la ligne choisie (fenetre Module) ; -1 }
Function ModuleLineAddr(W : LongInt) : LongInt;
Var Nm : String; A : LongInt;
Begin
  ModuleLineAddr := -1;
  Nm := ProcAtLine(FTxt[Wins[W].FIdx], Wins[W].Sel);
  If Nm = '' Then Exit;
  A := SymAddr(Nm);
  ModuleLineAddr := A;
  If A = -1 Then StatusErr := Acc('Proc^edure ') + Nm + Acc(' absente des symboles (carte .MAP : OS2PC -GD)');
End;

{ adresse visee par F2 / F4 selon la fenetre active ; -1 }
Function CursorAddr : LongInt;
Var W : LongInt;
Begin
  CursorAddr := -1;
  W := TopWin;
  If W < 0 Then Exit;
  Case Wins[W].Kind Of
    wkCPU : If Wins[W].Pane = pnCode Then CursorAddr := Wins[W].CSel;
    wkModule : CursorAddr := ModuleLineAddr(W);
    wkHist : If Wins[W].Sel < NHist Then CursorAddr := HistA[Wins[W].Sel];
    wkStack : If Wins[W].Sel < NStk Then CursorAddr := StkR[Wins[W].Sel];
    wkBreak : If Wins[W].Sel < BpN Then CursorAddr := BpA[Wins[W].Sel];
  End;
End;

Procedure CmdBpToggle;
Var A : LongInt;
Begin
  A := CursorAddr;
  If A = -1 Then
  Begin
    If StatusErr = '' Then StatusErr := Acc('Choisissez une instruction (fen^xtre CPU) ou une proc^edure (Module)');
    Exit;
  End;
  ToggleBpAt(A);
End;

Procedure BpOptionsDlg(I : LongInt);
Var IC, IP, IA, IE, R, X : LongInt;
Begin
  If (I < 0) Or (I >= BpN) Then Exit;
  DlgPush;
  DlgBegin(60, 18, Acc('Options du point d''arr^xt n'#248' ') + IStr(I + 1), 'ARRETS');
  Dummy := AddStatic(3, 2, Copy(BpLine(I), 4, 54));
  IC := AddInputL(3, 3, 54, '~C~ondition (arr^xt seulement si vraie)', BpCond[I], 60);
  IP := AddInputL(3, 6, 12, '~N~ombre de passages', IStr(BpPass[I]), 6);
  IA := AddCluster(ckRadio, 24, 6, 33, '~A~ction', BpAct[I]);
  AddItemTo(IA, 'Arr^xter');
  AddItemTo(IA, 'Expression dans le journal');
  AddItemTo(IA, 'Ex^ecuter (cible := valeur)');
  IE := AddInputL(3, 11, 54, '~E~xpression (journal, ex^ecuter, expression vraie)', BpExpr[I], 60);
  Dummy := AddButton(10, 14, 12, '  ~O~K  ', cmOK, True);
  Dummy := AddButton(24, 14, 12, 'Annuler', cmCancel, False);
  Dummy := AddButton(38, 14, 12, 'Aide', cmBtn1, False);
  Repeat
    R := DlgExec;
    If R = cmBtn1 Then ShowHelpTopic('ARRETS');
  Until R <> cmBtn1;
  If R = cmOK Then
  Begin
    BpCond[I] := Trim(Ctl[IC].Text);
    If EvalNum(Ctl[IP].Text, X) And (X >= 1) Then BpPass[I] := X Else BpPass[I] := 1;
    BpAct[I] := Ctl[IA].Value;
    BpExpr[I] := Trim(Ctl[IE].Text);
    BpCount[I] := 0;
  End;
  DlgEnd;
  DlgPop;
End;

Procedure CmdBpAt;
Var A, I : LongInt;
Begin
  If Not AskAddr(Acc('Point d''arr^xt ^a'), A, 'ARRETS') Then Exit;
  I := BpIndex(A);
  If I < 0 Then
  Begin
    If InImage(A) Then I := AddBp(bkCode, A) Else I := AddBp(bkHw, A);
  End;
  If I >= 0 Then BpOptionsDlg(I);
End;

Procedure CmdBpMem;
Var S, L : String; A, N, I, IA, IL, R : LongInt;
Begin
  DlgPush;
  DlgBegin(52, 11, Acc('M^emoire chang^ee (global)'), 'ARRETS');
  IA := AddInputL(3, 2, 46, '~A~dresse (expression)', '', 79);
  IL := AddInputL(3, 5, 10, '~L~ongueur (1 ^a 16)', '4', 4);
  Dummy := AddButton(11, 8, 12, '  ~O~K  ', cmOK, True);
  Dummy := AddButton(27, 8, 12, 'Annuler', cmCancel, False);
  R := DlgExec;
  S := Ctl[IA].Text; L := Ctl[IL].Text;
  DlgEnd;
  DlgPop;
  If R <> cmOK Then Exit;
  If Not EvalNum(S, A) Then Begin ErrorBox(Acc(EvErr)); Exit; End;
  If Not EvalNum(L, N) Or (N < 1) Or (N > 16) Then N := 4;
  I := AddBp(bkMem, A);
  If I >= 0 Then
  Begin
    BpLen[I] := N;
    Dummy := ReadSafe(A, N, LongInt(@BpSnap[I]));
    StatusInfo := Acc('Point d''arr^xt global : ') + IStr(N) + Acc(' octets ^a ') + Hex8(A);
  End;
End;

Procedure CmdBpExpr;
Var S : String; I, X : LongInt;
Begin
  S := '';
  If Not AskExpr(Acc('Expression vraie (global)'), '~E~xpression', S, 'ARRETS') Then Exit;
  If Not EvalNum(S, X) Then Begin ErrorBox(Acc(EvErr)); Exit; End;
  I := AddBp(bkExpr, 0);
  If I >= 0 Then BpExpr[I] := S;
End;

Procedure CmdBpHw;
Var A, I : LongInt;
Begin
  If Not AskAddr(Acc('Point d''arr^xt mat^eriel (ex^ecution, DR0)'), A, 'ARRETS') Then Exit;
  I := AddBp(bkHw, A);
  If I >= 0 Then StatusInfo := Acc('Point d''arr^xt mat^eriel ^a ') + Hex8(A) + ' ' + SymNear(A, $FFFF);
End;

{ ------------------------------------------------- donnees }

Procedure OpenInspector(S : String);
Var W : LongInt;
Begin
  W := OpenNewAt(wkInspect, 44, 12);
  If W < 0 Then Exit;
  Wins[W].Expr := Copy(S, 1, 80);
End;

Function DefaultExpr : String;
Var K, V, T : String;
Begin
  CurItem(K, V, T);
  If K = 'Texte' Then V := '';
  DefaultExpr := V;
End;

Procedure CmdInspect;
Var S : String; W : LongInt;
Begin
  W := TopWin;
  If (W >= 0) And (Wins[W].Kind = wkStack) And (Wins[W].Sel < NStk) Then
  Begin
    W := OpenWin(wkCPU, 0, DeskTop, ScrW - 1, ScrH - 8);
    If W >= 0 Then
    Begin
      Wins[W].CSel := StkR[Wins[TopWin].Sel];
      CodeShow(W, Wins[W].CSel);
    End;
    Exit;
  End;
  If (W >= 0) And ((Wins[W].Kind = wkHist) Or (Wins[W].Kind = wkBreak)) And (CursorAddr <> -1) Then
  Begin
    S := Hex8(CursorAddr);
    W := OpenWin(wkCPU, 0, DeskTop, ScrW - 1, ScrH - 8);
    If W >= 0 Then
    Begin
      Dummy := EvalNum('$' + S, Wins[W].CSel);
      CodeShow(W, Wins[W].CSel);
      Wins[W].Pane := pnCode;
    End;
    Exit;
  End;
  S := DefaultExpr;
  If Not AskExpr('Inspecter', '~E~xpression', S, 'DONNEES') Then Exit;
  OpenInspector(S);
End;

Procedure CmdEvaluate(Init : String);
Var IE, IR, IN_, R : LongInt; S, Msg, NewV : String;
Begin
  If Init = '' Then Init := DefaultExpr;
  DlgPush;
  DlgBegin(62, 15, Acc('^Evaluer/modifier'), 'EXPRESSIONS');
  IE := AddInputL(3, 2, 56, '~E~xpression', Init, 79);
  Dummy := AddLabel(3, 5, Acc('~R~^esultat'), -1);
  IR := AddStatic(3, 6, '');
  IN_ := AddInputL(3, 8, 56, '~N~ouvelle valeur', '', 79);
  Dummy := AddButton(3, 11, 13, Acc('^E~v~aluer'), cmBtn1, True);
  Dummy := AddButton(18, 11, 13, '~M~odifier', cmBtn2, False);
  Dummy := AddButton(33, 11, 12, 'Annuler', cmCancel, False);
  Dummy := AddButton(47, 11, 12, 'Aide', cmBtn3, False);
  SetFocus(IE);
  Repeat
    If Trim(Ctl[IE].Text) <> '' Then S := EvalText(Ctl[IE].Text) Else S := '';
    Ctl[IR].Text := Copy(S, 1, 56); Ctl[IR].W := Length(Ctl[IR].Text);
    R := DlgExec;
    If R = cmBtn3 Then ShowHelpTopic('EXPRESSIONS')
    Else If R = cmBtn2 Then
    Begin
      NewV := Trim(Ctl[IN_].Text);
      If NewV = '' Then SetFocus(IN_)
      Else If AssignExpr(Ctl[IE].Text, NewV, Msg) Then
      Begin
        JLog(Ctl[IE].Text + ' := ' + NewV);
        Ctl[IN_].Text := '';
      End
      Else ErrorBox(Msg);
    End
    Else If R = cmBtn1 Then SetFocus(IE);
  Until (R = cmCancel) Or (R = cmOK);
  DlgEnd;
  DlgPop;
End;

Procedure AddWatchExpr(S : String);
Begin
  If (S = '') Or (NWatch >= MaxWatch) Then Exit;
  WExpr[NWatch] := Copy(S, 1, 60);
  Inc(NWatch);
End;

Procedure CmdAddWatch;
Var S : String; W : LongInt;
Begin
  S := DefaultExpr;
  If Not AskExpr('Ajouter un espion', '~E~xpression', S, 'DONNEES') Then Exit;
  AddWatchExpr(S);
  W := FindWin(wkWatch);
  If W < 0 Then W := OpenAt(wkWatch, ScrW, 6);
  If W >= 0 Then Wins[W].Sel := NWatch - 1;
End;

Procedure CmdFuncRet;
Var S : String; R : Real;
Begin
  S := 'EAX = ' + Hex8(Regs[0]) + 'h = ' + IStr(Regs[0]);
  If SymNear(Regs[0], $FFFF) <> '' Then S := S + ' (' + SymNear(Regs[0], $FFFF) + ')';
  ReadFpu;
  If FpuOk And (FpuTag(0) <> 3) And FpuStReal(0, R) Then S := S + '|ST(0) = ' + RealStr(R);
  Dummy := MsgBox(S, Acc('Valeur de retour'), mbOK);
End;

{ ------------------------------------------------- options }

Procedure CmdLanguage;
Var I, R : LongInt;
Begin
  DlgPush;
  DlgBegin(44, 11, 'Langage', 'OPTIONS');
  I := AddCluster(ckRadio, 3, 2, 38, 'Syntaxe des ~n~ombres', OptLang);
  AddItemTo(I, 'Source (d^ecimal, $ hexa)');
  AddItemTo(I, 'Pascal (d^ecimal, $ hexa)');
  AddItemTo(I, 'Assembleur (A..F : hexa)');
  Dummy := AddButton(8, 8, 12, '  ~O~K  ', cmOK, True);
  Dummy := AddButton(24, 8, 12, 'Annuler', cmCancel, False);
  R := DlgExec;
  If R = cmOK Then OptLang := Ctl[I].Value;
  DlgEnd;
  DlgPop;
End;

Procedure CmdDisplay;
Var IS_, IF_, IT, ID, IH, R, X : LongInt;
Begin
  DlgPush;
  DlgBegin(60, 17, 'Options d''affichage', 'OPTIONS');
  IS_ := AddCluster(ckRadio, 3, 2, 25, '~E~change d''^ecran', OptSwap);
  AddItemTo(IS_, 'Aucun');
  AddItemTo(IS_, 'Intelligent');
  AddItemTo(IS_, 'Toujours');
  IF_ := AddCluster(ckRadio, 31, 2, 26, 'Format des ~e~ntiers', OptIntFmt);
  AddItemTo(IF_, 'Hexad^ecimal');
  AddItemTo(IF_, 'D^ecimal');
  AddItemTo(IF_, 'Les deux');
  IT := AddInputL(3, 7, 10, '~T~abulations', IStr(OptTab), 2);
  ID := AddInputL(17, 7, 16, '~D~^elai d''Animer (1/10 s)', IStr(OptAnimDelay), 3);
  IH := AddCluster(ckCheck, 3, 10, 54, '', Ord(OptFullHist));
  AddItemTo(IH, '~H~istorique complet (Ex^ecuter pas ^a pas : lent)');
  Dummy := AddStatic(3, 12, 'Lignes : ' + IStr(ScrH) + Acc(' (celles de la session, 50 au plus)'));
  Dummy := AddButton(10, 14, 12, '  ~O~K  ', cmOK, True);
  Dummy := AddButton(24, 14, 12, 'Annuler', cmCancel, False);
  Dummy := AddButton(38, 14, 12, 'Aide', cmBtn1, False);
  Repeat
    R := DlgExec;
    If R = cmBtn1 Then ShowHelpTopic('OPTIONS');
  Until R <> cmBtn1;
  If R = cmOK Then
  Begin
    OptSwap := Ctl[IS_].Value;
    OptIntFmt := Ctl[IF_].Value;
    If EvalNum(Ctl[IT].Text, X) And (X >= 1) And (X <= 16) Then OptTab := X;
    If EvalNum(Ctl[ID].Text, X) And (X >= 0) And (X <= 100) Then OptAnimDelay := X;
    OptFullHist := (Ctl[IH].Value And 1) <> 0;
  End;
  DlgEnd;
  DlgPop;
End;

{ ------------------------------------------------- macros }

Procedure CmdMacCreate;
Var E : TEvent; K, M : LongInt;
Begin
  If TestMode Then Exit;
  DlgPush;
  DlgBegin(50, 7, Acc('Cr^eer une macro'), 'MACROS');
  Dummy := AddStatic(3, 2, Acc('Appuyez sur la touche de la macro'));
  Dummy := AddStatic(3, 3, Acc('(Alt+lettre, F11, Ctrl+F...) ; ^Echap : annuler'));
  DrawDlg;
  Flush;
  Repeat
    GetEvent(E);
  Until E.What = evKey;
  DlgEnd;
  DlgPop;
  If E.Key = kbEsc Then Exit;
  M := MacroOf(E.Key);
  If M < 0 Then
  Begin
    If NMac >= MaxMacro Then
    Begin
      ErrorBox('Trop de macros');
      Exit;
    End;
    M := NMac;
    Inc(NMac);
  End;
  MacKey[M] := E.Key;
  MacN[M] := 0;
  RecMac := M;
  K := 0;
  StatusInfo := Acc('Enregistrement de la macro... (Alt+- : arr^xter)');
End;

Procedure CmdMacStop;
Begin
  If RecMac < 0 Then Exit;
  StatusInfo := Acc('Macro enregistr^ee : ') + IStr(MacN[RecMac]) + ' touches';
  RecMac := -1;
End;

Function KeyName(K : LongInt) : String;
Var C : Char;
Begin
  C := AltLetter(K);
  If C <> #0 Then KeyName := 'Alt+' + C
  Else If (K >= $3B00) And (K <= $4400) Then KeyName := 'F' + IStr((K Shr 8) - $3A)
  Else If (K >= $5400) And (K <= $5D00) Then KeyName := 'Maj+F' + IStr((K Shr 8) - $53)
  Else If (K >= $5E00) And (K <= $6700) Then KeyName := 'Ctrl+F' + IStr((K Shr 8) - $5D)
  Else If (K >= $6800) And (K <= $7100) Then KeyName := 'Alt+F' + IStr((K Shr 8) - $67)
  Else If (K > 32) And (K < 127) Then KeyName := Chr(K)
  Else KeyName := 'touche ' + Hex8(K);
End;

Procedure CmdMacRemove;
Var I, R, K : LongInt;
Begin
  NLItem := 0;
  For K := 0 To NMac - 1 Do
  Begin
    LItems[NLItem] := KeyName(MacKey[K]) + '  (' + IStr(MacN[K]) + ' touches)';
    Inc(NLItem);
  End;
  DlgPush;
  DlgBegin(44, 14, 'Supprimer une macro', 'MACROS');
  I := AddList(3, 2, 38, 8, False);
  Dummy := AddButton(8, 11, 12, '~S~upprimer', cmOK, True);
  Dummy := AddButton(24, 11, 12, 'Annuler', cmCancel, False);
  R := DlgExec;
  K := Ctl[I].Value;
  DlgEnd;
  DlgPop;
  If (R <> cmOK) Or (K < 0) Or (K >= NMac) Then Exit;
  For R := K To NMac - 2 Do
  Begin
    MacKey[R] := MacKey[R + 1]; MacN[R] := MacN[R + 1];
    Move(MacSeq[R + 1], MacSeq[R], SizeOf(MacSeq[R]));
  End;
  Dec(NMac);
End;

{ ------------------------------------------------- fenetres }

Procedure CmdNext;
Begin
  If NZ > 1 Then ActivateWin(ZOrd[0]);
End;

Procedure CmdNextPane(Dir : LongInt);
Var W, N : LongInt;
Begin
  W := TopWin;
  If W < 0 Then Exit;
  Case Wins[W].Kind Of
    wkCPU : N := 5;
    wkRegs, wkVars : N := 2;
  Else
    N := 1;
  End;
  If N = 1 Then
  Begin
    If Dir > 0 Then CmdNext;
    Exit;
  End;
  Wins[W].Pane := (Wins[W].Pane + Dir + N) Mod N;
End;

Procedure CmdSizeMove;
Var W : LongInt; E : TEvent; Done : Boolean; Sh : Boolean;
Begin
  W := TopWin;
  If W < 0 Then Exit;
  If Wins[W].Zoomed Then ZoomWin(W);
  Done := False;
  Repeat
    DrawAll;
    MenuHint := Acc('Fl^eches : d^eplacer   Maj+fl^eches : taille   Entr^ee : fin');
    DrawStatus;
    Flush;
    GetEvent(E);
    If E.What <> evKey Then Continue;
    Sh := (E.Shift And 3) <> 0;
    Case E.Key Of
      kbEnter, kbEsc : Done := True;
      kbLeft :
        If Sh Then Begin If Wins[W].X2 - Wins[W].X1 > 12 Then Dec(Wins[W].X2); End
        Else If Wins[W].X1 > 0 Then Begin Dec(Wins[W].X1); Dec(Wins[W].X2); End;
      kbRight :
        If Sh Then Begin If Wins[W].X2 < ScrW - 1 Then Inc(Wins[W].X2); End
        Else If Wins[W].X2 < ScrW - 1 Then Begin Inc(Wins[W].X1); Inc(Wins[W].X2); End;
      kbUp :
        If Sh Then Begin If Wins[W].Y2 - Wins[W].Y1 > 2 Then Dec(Wins[W].Y2); End
        Else If Wins[W].Y1 > DeskTop Then Begin Dec(Wins[W].Y1); Dec(Wins[W].Y2); End;
      kbDown :
        If Sh Then Begin If Wins[W].Y2 < DeskBot Then Inc(Wins[W].Y2); End
        Else If Wins[W].Y2 < DeskBot Then Begin Inc(Wins[W].Y1); Inc(Wins[W].Y2); End;
    End;
  Until Done;
  MenuHint := '';
End;

Procedure CmdUserScreen;
Var E : TEvent;
Begin
  If TestMode Then Exit;
  ShowUserScreen;
  Repeat
    GetEvent(E);
  Until (E.What = evKey) Or (E.What = evDown);
  Invalidate;
End;

Procedure CmdUndoClose;
Var W : LongInt;
Begin
  If Not HaveClosed Then Exit;
  W := NewWin(LastClosed.Kind, LastClosed.X1, LastClosed.Y1, LastClosed.X2, LastClosed.Y2);
  If W >= 0 Then
  Begin
    Dummy := Wins[W].Num;
    Wins[W] := LastClosed;
    Wins[W].Used := True;
    Wins[W].Num := FreeNum;
    If Wins[W].Num = 0 Then Wins[W].Num := Dummy;
  End;
  HaveClosed := False;
End;

Procedure CmdWinList;
Var I, R, K, N : LongInt; Map : Array[0..MaxWin - 1] Of LongInt;
Begin
  NLItem := 0;
  For K := NZ - 1 DownTo 0 Do
  Begin
    Map[NLItem] := ZOrd[K];
    LItems[NLItem] := IStr(Wins[ZOrd[K]].Num) + '  ' + WinTitle(ZOrd[K]);
    Inc(NLItem);
  End;
  N := NLItem;
  If N = 0 Then Exit;
  DlgPush;
  DlgBegin(48, 16, Acc('Fen^xtres'), 'FENETRE');
  I := AddList(3, 2, 42, 10, True);
  Dummy := AddButton(8, 13, 12, '~A~ctiver', cmOK, True);
  Dummy := AddButton(26, 13, 12, 'Annuler', cmCancel, False);
  Repeat
    R := DlgExec;
  Until R <> cmListSel;
  K := Ctl[I].Value;
  DlgEnd;
  DlgPop;
  If ((R = cmOK) Or (R = cmListEnter)) And (K >= 0) And (K < N) Then
  Begin
    If Wins[Map[K]].Icon Then IconWin(Map[K]);
    ActivateWin(Map[K]);
  End;
End;

Procedure ActivateNum(N : LongInt);
Var K : LongInt;
Begin
  For K := 0 To MaxWin - 1 Do
    If Wins[K].Used And (Wins[K].Num = N) Then
    Begin
      If Wins[K].Icon Then IconWin(K);
      ActivateWin(K);
      Exit;
    End;
End;

{ ------------------------------------------------- volets : commandes locales }

{ fenetre CPU active (ou la premiere) }
Function CpuWin : LongInt;
Var W : LongInt;
Begin
  W := TopWin;
  If (W >= 0) And (Wins[W].Kind = wkCPU) Then CpuWin := W
  Else CpuWin := FindWin(wkCPU);
End;

Procedure ShowCode(A : LongInt);
Var W : LongInt;
Begin
  W := CpuWin;
  If W < 0 Then W := OpenWin(wkCPU, 0, DeskTop, ScrW - 1, ScrH - 8);
  If W < 0 Then Exit;
  ActivateWin(W);
  PushPrev(Wins[W].CSel);
  Wins[W].Pane := pnCode;
  Wins[W].CSel := A;
  CodeShow(W, A);
End;

Procedure ShowData(A : LongInt);
Var W : LongInt;
Begin
  W := TopWin;
  If (W >= 0) And (Wins[W].Kind = wkDump) Then
  Else
  Begin
    W := CpuWin;
    If W >= 0 Then
    Begin
      ActivateWin(W);
      Wins[W].Pane := pnDump;
    End
    Else W := OpenAt(wkDump, 60, 10);
  End;
  If W < 0 Then Exit;
  PushPrev(Wins[W].DAddr);
  Wins[W].DAddr := A And Not 7;
  Wins[W].DSel := A;
End;

Function CurPane(W : LongInt) : LongInt;
Begin
  If W < 0 Then CurPane := -1
  Else If Wins[W].Kind = wkCPU Then CurPane := Wins[W].Pane
  Else If Wins[W].Kind = wkDump Then CurPane := pnDump
  Else If (Wins[W].Kind = wkRegs) And (Wins[W].Pane = 0) Then CurPane := pnRegs
  Else If Wins[W].Kind = wkRegs Then CurPane := pnFlags
  Else CurPane := -1;
End;

Procedure CmdGoto;
Var W, A, P : LongInt;
Begin
  W := TopWin;
  If W < 0 Then Exit;
  If Wins[W].Kind = wkModule Then
  Begin
    A := ModuleLineAddr(W);
    If A <> -1 Then ShowCode(A);
    Exit;
  End;
  If Not AskAddr(Acc('Aller ^a'), A, 'CPU') Then Exit;
  P := CurPane(W);
  Case P Of
    pnDump :
      Begin
        PushPrev(Wins[W].DAddr);
        Wins[W].DAddr := A And Not 7; Wins[W].DSel := A;
      End;
    pnStack :
      Begin
        PushPrev(Wins[W].STop);
        Wins[W].STop := A And Not 3; Wins[W].SSel := A And Not 3;
      End;
  Else
    ShowCode(A);
  End;
End;

Procedure CmdOrigin;
Var W, L : LongInt;
Begin
  W := TopWin;
  If (W < 0) Or (DState <> 2) Then Exit;
  Case Wins[W].Kind Of
    wkModule :
      Begin
        L := EipLine;
        If L < 0 Then StatusErr := Acc('Proc^edure de EIP absente du source')
        Else
        Begin
          Wins[W].Sel := L;
          Wins[W].Top := MaxI(0, L - 3);
        End;
      End;
    wkCPU :
      If Wins[W].Pane = pnStack Then
      Begin
        Wins[W].STop := (Regs[7] And Not 3) - 8; Wins[W].SSel := Regs[7];
      End
      Else If Wins[W].Pane = pnDump Then
      Begin
        Wins[W].DAddr := DataVa And Not 15; Wins[W].DSel := Wins[W].DAddr;
      End
      Else
      Begin
        Wins[W].CSel := Regs[8];
        CodeShow(W, Regs[8]);
      End;
  Else
    ShowCode(Regs[8]);
  End;
End;

Procedure CmdFollow;
Var W, A, V : LongInt;
Begin
  W := TopWin;
  If W < 0 Then Exit;
  Case CurPane(W) Of
    pnCode :
      Begin
        A := Wins[W].CSel;
        If CodeAt(A) Then
        Begin
          Dummy := Disasm(A);
          If DTarget <> -1 Then ShowCode(DTarget)
          Else If (DBuf[0] = $FF) And ((DBuf[1] = $15) Or (DBuf[1] = $25)) And (ReadMem(RdL(LongInt(@DBuf[2])), 4, LongInt(@V)) = 4) Then
            ShowCode(V)
          Else StatusErr := Acc('Ni saut ni appel ^a suivre');
        End;
      End;
    pnStack :
      Begin
        V := 0;
        If ReadMem(Wins[W].SSel, 4, LongInt(@V)) = 4 Then
        Begin
          If InImage(V) And (V >= CodeLo) And (V < CodeHi) Then ShowCode(V) Else ShowData(V);
        End;
      End;
    pnDump, pnRegs :
      Begin
        If CurPane(W) = pnRegs Then V := Regs[Wins[W].RSel]
        Else Begin V := 0; Dummy := ReadMem(Wins[W].DSel, 4, LongInt(@V)); End;
        If (V >= CodeLo) And (V < CodeHi) Then ShowCode(V) Else ShowData(V);
      End;
  End;
End;

Procedure CmdCaller;
Var A : LongInt;
Begin
  A := ReturnAddr;
  If A = 0 Then StatusErr := Acc('Appelant introuvable') Else ShowCode(A);
End;

Procedure CmdPrevious;
Var W, A : LongInt;
Begin
  W := TopWin;
  If (W < 0) Or (NPrev = 0) Then Exit;
  Dec(NPrev);
  A := PrevAddr[NPrev];
  Case CurPane(W) Of
    pnDump : Begin Wins[W].DAddr := A; Wins[W].DSel := A; End;
    pnStack : Begin Wins[W].STop := A; Wins[W].SSel := A; End;
  Else
    If Wins[W].Kind = wkCPU Then
    Begin
      Wins[W].CSel := A;
      CodeShow(W, A);
    End;
  End;
End;

Type
  TB64 = Array[0..63] Of Byte;

{ octets d'une chaine de recherche : 12 34 'texte' ou expressions }
Function ParseBytes(S : String; Var B : TB64; Var N : LongInt) : Boolean;
Var K, X : LongInt; T : String; Q : Boolean;
Begin
  ParseBytes := False;
  N := 0;
  S := S + ' ';
  T := ''; Q := False;
  For K := 1 To Length(S) Do
  Begin
    If S[K] = '''' Then
    Begin
      Q := Not Q;
      Continue;
    End;
    If Q Then
    Begin
      If N <= 63 Then Begin B[N] := Ord(S[K]); Inc(N); End;
      Continue;
    End;
    If (S[K] = ' ') Or (S[K] = ',') Then
    Begin
      If T <> '' Then
      Begin
        If Not ParseNum(T, X) Then
          If Not ParseNum('$' + T, X) Then
          Begin
            EvErr := 'octet incorrect : ' + T;
            Exit;
          End;
        If N <= 63 Then Begin B[N] := X And 255; Inc(N); End;
        T := '';
      End;
    End
    Else T := T + S[K];
  End;
  ParseBytes := N > 0;
End;

{ cherche les octets dans la memoire a partir de A (1 Mo au plus) }
Function FindBytes(A : LongInt; Var B : TB64; N : LongInt) : LongInt;
Var Buf : Array[0..4095] Of Byte; Got, I, J, Pos0, Lim : LongInt; Ok : Boolean;
Begin
  FindBytes := -1;
  Pos0 := A; Lim := A + 1048576;
  While Pos0 < Lim Do
  Begin
    Got := ReadSafe(Pos0, 4096, LongInt(@Buf));
    If Got < N Then Exit;
    For I := 0 To Got - N Do
    Begin
      Ok := True;
      For J := 0 To N - 1 Do
        If Buf[I + J] <> B[J] Then
        Begin
          Ok := False;
          Break;
        End;
      If Ok Then
      Begin
        FindBytes := Pos0 + I;
        Exit;
      End;
    End;
    Pos0 := Pos0 + Got - N + 1;
  End;
End;

Procedure DoSearch(Next : Boolean);
Var W, K, A, N, L, Slot : LongInt; B : TB64; S, U : String;
Begin
  W := TopWin;
  If W < 0 Then Exit;
  If Not Next Or (LastFind = '') Then
  Begin
    S := LastFind;
    If Not AskExpr('Chercher', Acc('~T~exte, octets (12 34 ''abc'') ou instruction'), S, 'MEMOIRE') Then Exit;
    LastFind := S;
  End;
  If (Wins[W].Kind = wkModule) Or (Wins[W].Kind = wkFile) Then
  Begin
    Slot := Wins[W].FIdx;
    U := UpStr(LastFind);
    For K := Wins[W].Sel + 1 To FTxt[Slot].N - 1 Do
      If Pos(U, UpStr(TxGet(FTxt[Slot], K))) > 0 Then
      Begin
        Wins[W].Sel := K;
        Exit;
      End;
    StatusErr := Acc('Texte introuvable : ') + LastFind;
    Exit;
  End;
  If CurPane(W) = pnCode Then
  Begin
    { instruction (texte du desassembleur) puis octets }
    U := LoStr(LastFind);
    A := NextInsn(Wins[W].CSel);
    For K := 0 To 20000 Do
    Begin
      If Not CodeAt(A) Then Break;
      L := Disasm(A);
      If Pos(U, LoStr(PlainText(DText))) > 0 Then
      Begin
        ShowCode(A);
        Exit;
      End;
      A := A + MaxI(1, L);
    End;
    If ParseBytes(LastFind, B, N) Then
    Begin
      A := FindBytes(Wins[W].CSel + 1, B, N);
      If A <> -1 Then Begin ShowCode(A); Exit; End;
    End;
    StatusErr := Acc('Introuvable : ') + LastFind;
    Exit;
  End;
  If CurPane(W) = pnDump Then
  Begin
    If Not ParseBytes(LastFind, B, N) Then Begin ErrorBox(Acc(EvErr)); Exit; End;
    A := FindBytes(Wins[W].DSel + 1, B, N);
    If A = -1 Then StatusErr := Acc('Introuvable : ') + LastFind
    Else Begin Wins[W].DAddr := A And Not 7; Wins[W].DSel := A; End;
  End;
End;

Procedure CmdNewEip;
Var W : LongInt;
Begin
  W := TopWin;
  If (W < 0) Or (Wins[W].Kind <> wkCPU) Or Not Stopped Then Exit;
  SnapRegs;
  Regs[8] := Wins[W].CSel;
  WriteRegs;
  JLog(Acc('Nouvel EIP : ') + Hex8(Regs[8]));
End;

Procedure CmdAssemble(Init : String);
Var W, A, K : LongInt; S : String;
Begin
  W := TopWin;
  If (W < 0) Or (Wins[W].Kind <> wkCPU) Or Not Stopped Then Exit;
  A := Wins[W].CSel;
  S := Init;
  Repeat
    If Not InputBox(Acc('Assembler ^a ') + Hex8(A), '~I~nstruction', S, 79, 'ASSEMBLEUR') Then Exit;
    If Trim(S) = '' Then Exit;
    If Assemble(S, A) Then Break;
    ErrorBox(AsErr);
  Until False;
  If WriteMem(A, AsN, LongInt(@AsB)) <> AsN Then
  Begin
    ErrorBox(Acc('M^emoire non modifiable ^a ') + Hex8(A));
    Exit;
  End;
  CdLen := 0; RcLen := 0;
  S := '';
  For K := 0 To AsN - 1 Do S := S + HexDig(AsB[K], 2);
  JLog(Acc('Assembl^e ^a ') + Hex8(A) + ' : ' + S);
  Wins[W].CSel := A + AsN;
  CodeShow(W, Wins[W].CSel);
End;

Procedure CmdViewSource;
Var W, K, L : LongInt;
Begin
  W := TopWin;
  K := -1;
  If (W >= 0) And (Wins[W].Kind = wkCPU) Then K := SymProc(Wins[W].CSel);
  OpenModule(False);
  W := FindWin(wkModule);
  If (W >= 0) And (K >= 0) And (FName[0] <> '') Then
  Begin
    L := ProcLine(FTxt[0], SymS[K]);
    If L >= 0 Then
    Begin
      Wins[W].Sel := L;
      Wins[W].Top := MaxI(0, L - 3);
    End;
  End;
End;

{ registres }
Procedure RegSet(K, V : LongInt);
Begin
  If Not Stopped Or (K < 0) Or (K > 9) Then Exit;
  SnapRegs;
  Regs[K] := V;
  WriteRegs;
End;

Function SelReg : LongInt;
Var W : LongInt;
Begin
  W := TopWin;
  If W < 0 Then SelReg := -1 Else SelReg := Wins[W].RSel;
End;

Procedure CmdRegChange(Init : String);
Var K, X : LongInt; S : String;
Begin
  K := SelReg;
  If (K < 0) Or (K > 9) Then
  Begin
    StatusErr := Acc('Registre de segment : lecture seule');
    Exit;
  End;
  If Init = '' Then S := Hex8(Regs[K]) + 'h' Else S := Init;
  If Not InputBox('Changer ' + RegRowN[K], '~N~ouvelle valeur', S, 79, 'REGISTRES') Then Exit;
  If Not EvalNum(S, X) Then Begin ErrorBox(Acc(EvErr)); Exit; End;
  RegSet(K, X);
End;

Procedure CmdFlagToggle;
Var W, B : LongInt;
Begin
  W := TopWin;
  If (W < 0) Or Not Stopped Then Exit;
  B := FlagBit[Wins[W].FSel];
  SnapRegs;
  Regs[9] := Regs[9] Xor (1 Shl B);
  WriteRegs;
End;

{ memoire : ecrire des octets a l'adresse choisie }
Procedure CmdDumpChange(Init : String);
Var W, A, N, X : LongInt; S : String; B : TB64;
Begin
  W := TopWin;
  If (W < 0) Or Not Stopped Then Exit;
  If CurPane(W) = pnStack Then
  Begin
    A := Wins[W].SSel;
    X := 0;
    Dummy := ReadMem(A, 4, LongInt(@X));
    If Init = '' Then S := Hex8(X) + 'h' Else S := Init;
    If Not InputBox('Changer ss:' + Hex8(A), '~N~ouvelle valeur', S, 79, 'MEMOIRE') Then Exit;
    If Not EvalNum(S, X) Then Begin ErrorBox(Acc(EvErr)); Exit; End;
    If Not MemWr(A, 4, X) Then ErrorBox(Acc('M^emoire non modifiable'));
    Exit;
  End;
  A := Wins[W].DSel;
  S := Init;
  If Not InputBox('Modifier ds:' + Hex8(A), Acc('~O~ctets (12 34 ''texte'')'), S, 79, 'MEMOIRE') Then Exit;
  If Not ParseBytes(S, B, N) Then Begin ErrorBox(Acc(EvErr)); Exit; End;
  If WriteMem(A, N, LongInt(@B)) <> N Then ErrorBox(Acc('M^emoire non modifiable ^a ') + Hex8(A))
  Else
  Begin
    Wins[W].DSel := A + N;
    RcLen := 0; CdLen := 0;
  End;
End;

Procedure CmdFollowPtr(Code : Boolean);
Var W, V : LongInt;
Begin
  W := TopWin;
  If W < 0 Then Exit;
  V := 0;
  If Wins[W].Kind = wkInspect Then
  Begin
    If Not EvalNum(Wins[W].Expr, V) Then Exit;
  End
  Else If ReadMem(Wins[W].DSel, 4, LongInt(@V)) <> 4 Then Exit;
  If Code Then ShowCode(V) Else ShowData(V);
End;

Procedure CmdBlock(Op : LongInt);
Var S, F : String; A, N, D, V, K, R, Got : LongInt; Buf : Array[0..4095] Of Byte; Hf : File;
Begin
  S := Hex8(TopWin);
  If TopWin >= 0 Then S := Hex8(Wins[TopWin].DSel) + 'h' Else S := '';
  If Not AskExpr('Bloc : adresse', '~A~dresse', S, 'MEMOIRE') Or Not EvalNum(S, A) Then Exit;
  S := '16';
  If Not AskExpr('Bloc : longueur', '~L~ongueur (octets)', S, 'MEMOIRE') Or Not EvalNum(S, N) Then Exit;
  If (N <= 0) Or (N > 1048576) Then Exit;
  Case Op Of
    cmBlkClear, cmBlkSet :
      Begin
        V := 0;
        If Op = cmBlkSet Then
        Begin
          S := '0';
          If Not AskExpr('Bloc : remplir', '~O~ctet', S, 'MEMOIRE') Or Not EvalNum(S, V) Then Exit;
        End;
        FillChar(Buf, SizeOf(Buf), V And 255);
        K := 0;
        While K < N Do
        Begin
          D := MinI(4096, N - K);
          If WriteMem(A + K, D, LongInt(@Buf)) <> D Then Begin ErrorBox(Acc('M^emoire non modifiable')); Break; End;
          K := K + D;
        End;
      End;
    cmBlkMove :
      Begin
        S := '';
        If Not AskExpr(Acc('Bloc : d^eplacer vers'), '~D~estination', S, 'MEMOIRE') Or Not EvalNum(S, D) Then Exit;
        K := 0;
        While K < N Do
        Begin
          V := MinI(4096, N - K);
          If (ReadMem(A + K, V, LongInt(@Buf)) <> V) Or (WriteMem(D + K, V, LongInt(@Buf)) <> V) Then
          Begin
            ErrorBox(Acc('M^emoire illisible ou non modifiable'));
            Break;
          End;
          K := K + V;
        End;
      End;
    cmBlkRead, cmBlkWrite :
      Begin
        F := '';
        If Op = cmBlkRead Then
        Begin
          If Not FileDialog('Lire un fichier dans la m^emoire', '*.*', F, 'MEMOIRE') Then Exit;
        End
        Else If Not AskExpr(Acc('^Ecrire le bloc dans'), '~F~ichier', F, 'MEMOIRE') Then Exit;
        Assign(Hf, F);
        If Op = cmBlkRead Then
        Begin
          FileMode := 0;
          {$I-} Reset(Hf, 1); {$I+}
          FileMode := 2;
        End
        Else
        Begin
          {$I-} Rewrite(Hf, 1); {$I+}
        End;
        If IOResult <> 0 Then
        Begin
          ErrorBox(Acc('Impossible d''ouvrir ') + F);
          Exit;
        End;
        K := 0;
        While K < N Do
        Begin
          V := MinI(4096, N - K);
          If Op = cmBlkRead Then
          Begin
            Got := 0;
            {$I-} BlockRead(Hf, Buf, V, Got); {$I+}
            R := IOResult;
            If Got <= 0 Then Break;
            If WriteMem(A + K, Got, LongInt(@Buf)) <> Got Then Begin ErrorBox(Acc('M^emoire non modifiable')); Break; End;
            K := K + Got;
          End
          Else
          Begin
            Got := ReadSafe(A + K, V, LongInt(@Buf));
            If Got <= 0 Then Break;
            {$I-} BlockWrite(Hf, Buf, Got); {$I+}
            R := IOResult;
            K := K + Got;
          End;
        End;
        Close(Hf);
        StatusInfo := IStr(K) + ' octets';
      End;
  End;
  RcLen := 0; CdLen := 0;
End;

{ espions }
Procedure CmdWEdit;
Var W : LongInt; S : String;
Begin
  W := TopWin;
  If (W < 0) Or (Wins[W].Sel >= NWatch) Then Exit;
  S := WExpr[Wins[W].Sel];
  If AskExpr('Modifier l''espion', '~E~xpression', S, 'DONNEES') Then WExpr[Wins[W].Sel] := Copy(S, 1, 60);
End;

Procedure CmdWRemove;
Var W, K : LongInt;
Begin
  W := TopWin;
  If (W < 0) Or (Wins[W].Sel >= NWatch) Then Exit;
  For K := Wins[W].Sel To NWatch - 2 Do WExpr[K] := WExpr[K + 1];
  Dec(NWatch);
End;

{ changer la valeur de l'element choisi (espion, variable, inspecteur) }
Procedure CmdWChange(Init : String);
Var W : LongInt; T, S, Msg : String;
Begin
  W := TopWin;
  If W < 0 Then Exit;
  T := '';
  Case Wins[W].Kind Of
    wkWatch : If Wins[W].Sel < NWatch Then T := WExpr[Wins[W].Sel];
    wkInspect : T := Wins[W].Expr;
    wkVars :
      If Wins[W].Pane = 1 Then
      Begin
        If LocalOff(Wins[W].Sel2) > 0 Then T := '[ebp+' + IStr(LocalOff(Wins[W].Sel2)) + ']'
        Else T := '[ebp' + IStr(LocalOff(Wins[W].Sel2)) + ']';
      End
      Else If (Wins[W].Sel < NVar) And Not SymC[VarIdx[Wins[W].Sel]] Then
        T := '[' + Hex8(SymA[VarIdx[Wins[W].Sel]]) + 'h]';
  End;
  If T = '' Then
  Begin
    StatusErr := Acc('Rien ^a changer ici');
    Exit;
  End;
  S := Init;
  If Not InputBox('Changer ' + Copy(T, 1, 30), '~N~ouvelle valeur', S, 79, 'DONNEES') Then Exit;
  If Not AssignExpr(T, S, Msg) Then ErrorBox(Msg) Else JLog(T + ' := ' + S);
End;

{ journal }
Procedure CmdLogOpen;
Var S : String; R : LongInt;
Begin
  S := LogFileName;
  If S = '' Then S := 'TD.LOG';
  If Not AskExpr('Fichier du journal', '~N~om', S, 'JOURNAL') Then Exit;
  If LogFileOn Then Close(LogFile);
  LogFileOn := False;
  Assign(LogFile, S);
  {$I-} Rewrite(LogFile); {$I+}
  R := IOResult;
  If R <> 0 Then
  Begin
    ErrorBox(Acc('Impossible de cr^eer ') + S);
    Exit;
  End;
  LogFileOn := True;
  LogFileName := S;
  For R := 0 To NLog - 1 Do WriteLn(LogFile, LogT[R]);
End;

Procedure CmdLogClose;
Begin
  If LogFileOn Then Close(LogFile);
  LogFileOn := False;
End;

{ fichier (Module, File) : aller a une ligne }
Procedure CmdFileGoto;
Var W, X : LongInt; S : String;
Begin
  W := TopWin;
  If W < 0 Then Exit;
  If (Wins[W].Kind <> wkModule) And (Wins[W].Kind <> wkFile) Then Exit;
  S := IStr(Wins[W].Sel + 1);
  If Wins[W].Hex Then S := '$' + HexDig(Wins[W].Sel * 16, 6);
  If Not AskExpr(Acc('Aller ^a'), Acc('~L~igne (ou d^ecalage en hexad^ecimal)'), S, 'VUE') Then Exit;
  If Not EvalNum(S, X) Then Exit;
  If Wins[W].Hex Then Wins[W].Sel := X Div 16 Else Wins[W].Sel := MaxI(0, X - 1);
  Wins[W].Top := MaxI(0, Wins[W].Sel - 3);
End;

Procedure CmdModPick;
Var W : LongInt; S : String;
Begin
  W := TopWin;
  If (W < 0) Or (Wins[W].Kind <> wkModule) Then Exit;
  S := FName[0];
  If Not FileDialog('Module (source)', '*.PAS', S, 'MODULE') Then Exit;
  If Not LoadFileSlot(0, S) Then ErrorBox(Acc('Impossible de lire ') + S);
End;

Procedure CmdFileOpen;
Var W, Slot : LongInt; S : String;
Begin
  W := TopWin;
  If (W < 0) Or ((Wins[W].Kind <> wkFile) And (Wins[W].Kind <> wkModule)) Then
  Begin
    OpenFileWin(True);
    Exit;
  End;
  S := '';
  If Not FileDialog('Fichier', '*.*', S, 'VUE') Then Exit;
  Slot := Wins[W].FIdx;
  If Wins[W].Kind = wkModule Then Slot := FreeFileSlot;
  If Not LoadFileSlot(Slot, S) Then
  Begin
    ErrorBox(Acc('Impossible de lire ') + S);
    Exit;
  End;
  Wins[W].Kind := wkFile;
  Wins[W].FIdx := Slot;
  Wins[W].Top := 0; Wins[W].Sel := 0;
End;

{ coprocesseur }
Procedure CmdFpu(Op : LongInt);
Var W, I, X : LongInt; S : String; V : TVal; F : Char;
Begin
  W := TopWin;
  If (W < 0) Or Not Stopped Then Exit;
  ReadFpu;
  If Not FpuOk Then
  Begin
    ErrorBox(Acc('^Etat du coprocesseur illisible'));
    Exit;
  End;
  I := Wins[W].Sel;
  If (I < 0) Or (I > 7) Then I := 0;
  Case Op Of
    cmFpuZero : FpuSetReal(I, 0);
    cmFpuEmpty : FpuSetTag(I, 3);
    cmFpuChange :
      Begin
        S := '';
        If Not AskExpr('Changer ST(' + IStr(I) + ')', Acc('~N~ouvelle valeur (r^eel)'), S, 'FPU') Then Exit;
        If Not EvalStr(S, V, F) Then Begin ErrorBox(Acc(EvErr)); Exit; End;
        FpuSetReal(I, AsReal(V));
      End;
    cmFpuCtl :
      Begin
        S := HexDig(FpuW(0), 4) + 'h';
        If Not AskExpr(Acc('Mot de contr^ole'), '~V~aleur', S, 'FPU') Or Not EvalNum(S, X) Then Exit;
        FpuB[0] := X And 255; FpuB[1] := (X Shr 8) And 255;
      End;
  End;
  WriteFpu;
End;

{ pile des appels : cadre pour la fenetre Variables }
Procedure CmdLocals;
Var W, F, K : LongInt;
Begin
  W := TopWin;
  If (W < 0) Or (Wins[W].Kind <> wkStack) Then
  Begin
    Dummy := OpenAt(wkVars, 60, 16);
    Exit;
  End;
  K := Wins[W].Sel;
  F := Regs[6];
  If (K > 0) And (K < NStk) Then
  Begin
    F := 0;
    Dummy := ReadMem(StkF[K], 4, LongInt(@F));
  End;
  VarEbp := F;
  W := OpenAt(wkVars, 60, 16);
  If W >= 0 Then Wins[W].Pane := 1;
  StatusInfo := Acc('Locales du cadre EBP ') + Hex8(F);
End;

{ Animer : traces successives jusqu'a une touche }
Procedure CmdAnimate;
Var E : TEvent; T0 : LongInt;
Begin
  If Not Stopped Then Exit;
  Repeat
    DoTrace(True);
    DrawAll;
    StatusInfo := Acc('Animation... (une touche : arr^xt)');
    DrawStatus;
    Flush;
    T0 := KTicks;
    Repeat
      If PeekEvent(E) And ((E.What = evKey) Or (E.What = evDown)) Then
      Begin
        StatusInfo := '';
        Exit;
      End;
      Dummy := DosSleep(10);
    Until KTicks - T0 >= OptAnimDelay * 100;
  Until Not Stopped;
End;

{ ------------------------------------------------- aiguillage }

Procedure SaveOptions(Fn : String); Forward;
Function RestoreOptions(Fn : String) : Boolean; Forward;

Function NeedStop : Boolean;
Begin
  NeedStop := Stopped;
  If Not Stopped Then
  Begin
    If ExePath = '' Then StatusErr := Acc('Aucun programme : Fichier, Ouvrir')
    Else If DState = 3 Then StatusErr := Acc('Le programme est termin^e : Ctrl+F2 le recharge')
    Else StatusErr := Acc('Le programme n''est pas arr^xt^e');
  End;
End;

Procedure Command(Cmd : LongInt);
Var W, A, K : LongInt; S : String;
Begin
  W := TopWin;
  If (Cmd >= 100) And Not CmdEnabled(Cmd) Then
  Begin
    Case Cmd Of
      cmVHier : InfoBox(Acc('Hi^erarchie : OS2PC n''^ecrit pas de description des types (objets) dans le programme ; il n''y a rien ^a montrer.'));
      cmVMsgs : InfoBox(Acc('Messages de PM : le noyau d''OS2-Zero n''offre pas de crochet sur les files de messages d''un autre processus.'));
    Else
      If Not NeedStop Then Exit;
      Beep;
    End;
    Exit;
  End;
  Case Cmd Of
    cmAbout : AboutBox;
    cmRepaint : Invalidate;
    cmRestoreLayout : DefaultLayout;
    cmOpen : CmdOpen;
    cmChDir :
      Begin
        S := CurDir;
        If AskExpr(Acc('Changer de r^epertoire'), Acc('~R~^epertoire'), S, 'FICHIER') Then
        Begin
          {$I-} ChDir(S); {$I+}
          If IOResult <> 0 Then ErrorBox(Acc('R^epertoire introuvable : ') + S) Else DlgDir := AddSlash(CurDir);
        End;
      End;
    cmGetInfo : CmdGetInfo;
    cmShell : CmdShell;
    cmSymLoad :
      Begin
        S := ExtraMap;
        If FileDialog('Charger des symboles', '*.MAP', S, 'FICHIER') Then
        Begin
          ExtraMap := S;
          LoadSymbols;
          StatusInfo := IStr(SymN) + Acc(' symboles charg^es');
        End;
      End;
    cmReloc :
      Begin
        S := Hex8(ExtraDelta) + 'h';
        If AskExpr('Reloger la table', Acc('~D~^eplacement ajout^e aux adresses de ') + NameOf(ExtraMap), S, 'FICHIER') Then
          If EvalNum(S, A) Then
          Begin
            ExtraDelta := A;
            LoadSymbols;
          End;
      End;
    cmQuit : Quit := True;
    cmCopy : CmdCopy;
    cmPaste : InfoBox(Acc('Maj+F4 colle le presse-papiers dans une ligne de saisie (bo^ite de dialogue).'));
    cmCopyLog : CmdCopyLog;
    cmDumpLog : CmdDumpLog;
    cmVBreak : Dummy := OpenAt(wkBreak, 66, 10);
    cmVStack : Dummy := OpenAt(wkStack, 60, 10);
    cmVLog : Dummy := OpenAt(wkLog, 70, 12);
    cmVWatch : Dummy := OpenAt(wkWatch, ScrW, 7);
    cmVVars : Dummy := OpenAt(wkVars, 62, 16);
    cmVModule : OpenModule(False);
    cmVFile, cmAnFile : OpenFileWin(True);
    cmVCPU : Dummy := OpenWin(wkCPU, 0, DeskTop, ScrW - 1, ScrH - 8);
    cmVDump : Dummy := OpenAt(wkDump, 62, 10);
    cmAnDump : Dummy := OpenNewAt(wkDump, 62, 10);
    cmVRegs : Dummy := OpenAt(wkRegs, 24, 16);
    cmVFPU : Dummy := OpenAt(wkFPU, 76, 13);
    cmVHist : Dummy := OpenAt(wkHist, 60, 12);
    cmVClip : Dummy := OpenAt(wkClip, 60, 10);
    cmAnModule : OpenModule(True);
    cmRun : DoRun(OptSwap >= 1);
    cmGoCursor :
      Begin
        A := CursorAddr;
        If A = -1 Then
        Begin
          If StatusErr = '' Then StatusErr := Acc('Choisissez une instruction (fen^xtre CPU) ou une proc^edure (Module)');
        End
        Else If (TopWin >= 0) And (Wins[TopWin].Kind = wkModule) And (DState = 2) And
                (SymProc(Regs[8]) >= 0) And (SymA[SymProc(Regs[8])] = A) Then
          { la ligne est dans la procedure en cours : sans numeros de ligne,
            F4 irait jusqu'au prochain appel de la procedure }
          StatusErr := Acc('Ligne de la proc^edure en cours : pas de num^eros de ligne (F4 : fen^xtre CPU)')
        Else DoGoTo(A);
      End;
    cmTrace, cmInstrTrace : DoTrace(True);
    cmStep : DoTrace(False);
    cmExecTo : If AskAddr(Acc('Ex^ecuter jusqu''^a'), A, 'EXECUTER') Then DoGoTo(A);
    cmUntilRet : DoUntilReturn;
    cmAnimate :
      Begin
        S := IStr(OptAnimDelay);
        If AskExpr('Animer', Acc('~D~^elai entre deux pas (dixi^gmes de seconde)'), S, 'EXECUTER') Then
        Begin
          If EvalNum(S, A) And (A >= 0) And (A <= 100) Then OptAnimDelay := A;
          CmdAnimate;
        End;
      End;
    cmBackTrace : If DoBackTrace(-1) Then SyncAfterStop;
    cmArgs :
      Begin
        S := ExeArgs;
        If InputBox('Arguments', '~A~rguments du programme', S, 200, 'EXECUTER') Then
        Begin
          ExeArgs := S;
          If (ExePath <> '') And (MsgBox(Acc('Recharger le programme avec ces arguments ?'), 'Arguments', mbYesNo) = cmYes) Then
            LoadProgram(ExePath, ExeArgs);
        End;
      End;
    cmReset : LoadProgram(ExePath, ExeArgs);
    cmBpToggle : CmdBpToggle;
    cmBpAt : CmdBpAt;
    cmBpMem : CmdBpMem;
    cmBpExpr : CmdBpExpr;
    cmBpHw : CmdBpHw;
    cmBpDelAll : If MsgBox(Acc('Retirer tous les points d''arr^xt ?'), Acc('Points d''arr^xt'), mbYesNo) = cmYes Then BpN := 0;
    cmInspect : CmdInspect;
    cmEvaluate : CmdEvaluate('');
    cmAddWatch : CmdAddWatch;
    cmFuncRet : CmdFuncRet;
    cmLanguage : CmdLanguage;
    cmMacCreate : CmdMacCreate;
    cmMacStop : CmdMacStop;
    cmMacRemove : CmdMacRemove;
    cmMacDelAll : Begin NMac := 0; RecMac := -1; End;
    cmDisplay : CmdDisplay;
    cmPath :
      Begin
        S := OptSrcPath;
        If InputBox('Chemin des sources', Acc('~R~^epertoires (s^epar^es par ;)'), S, 200, 'OPTIONS') Then
        Begin
          OptSrcPath := S;
          LoadModuleSource;
        End;
      End;
    cmSaveOpt :
      Begin
        S := CfgFile;
        If AskExpr('Enregistrer les options', '~F~ichier', S, 'OPTIONS') Then
        Begin
          SaveOptions(S);
          CfgFile := S;
        End;
      End;
    cmRestoreOpt :
      Begin
        S := CfgFile;
        If FileDialog('Restaurer les options', '*.CFG', S, 'OPTIONS') Then
          If RestoreOptions(S) Then CfgFile := S Else ErrorBox(Acc('Impossible de lire ') + S);
      End;
    cmZoom : ZoomWin(W);
    cmNext : CmdNext;
    cmNextPane : CmdNextPane(1);
    cmSizeMove : CmdSizeMove;
    cmIconize : IconWin(W);
    cmClose : CloseWin(W);
    cmUndoClose : CmdUndoClose;
    cmUserScreen : CmdUserScreen;
    cmWinList : CmdWinList;
    cmHelpIndex : ShowHelpTopic('INDEX');
    cmHelpPrev : ShowHelpTopic('AIDE');
    cmHelpHelp : ShowHelpTopic('UTILISER');
    cmHelpContents : ShowHelpTopic('AIDE');
    cmGoto : CmdGoto;
    cmOrigin : CmdOrigin;
    cmFollow : CmdFollow;
    cmCaller : CmdCaller;
    cmPrevious : CmdPrevious;
    cmSearch : DoSearch(False);
    cmSearchNext : DoSearch(True);
    cmNewEip : CmdNewEip;
    cmAssemble : CmdAssemble('');
    cmViewSource : CmdViewSource;
    cmRegInc : If (SelReg >= 0) And (SelReg <= 9) Then RegSet(SelReg, Regs[SelReg] + 1);
    cmRegDec : If (SelReg >= 0) And (SelReg <= 9) Then RegSet(SelReg, Regs[SelReg] - 1);
    cmRegZero : If (SelReg >= 0) And (SelReg <= 9) Then RegSet(SelReg, 0);
    cmRegChange : CmdRegChange('');
    cmReg32 : Reg16View := Not Reg16View;
    cmFlagToggle : CmdFlagToggle;
    cmDumpChange : CmdDumpChange('');
    cmFmtByte..cmFmtExt :
      If W >= 0 Then
      Begin
        Wins[W].DFmt := Cmd - cmFmtByte;
        Wins[W].DAddr := Wins[W].DSel;
      End;
    cmBlkClear..cmBlkWrite : CmdBlock(Cmd);
    cmFollowNear : CmdFollowPtr(True);
    cmFollowData : CmdFollowPtr(False);
    cmWEdit : CmdWEdit;
    cmWRemove : CmdWRemove;
    cmWDelAll : NWatch := 0;
    cmWChange : CmdWChange('');
    cmBpOptions : If (W >= 0) And (Wins[W].Kind = wkBreak) Then BpOptionsDlg(Wins[W].Sel);
    cmBpAdd : CmdBpAt;
    cmBpRemove : If (W >= 0) And (Wins[W].Kind = wkBreak) Then DelBp(Wins[W].Sel);
    cmBpEnable : If (W >= 0) And (Wins[W].Kind = wkBreak) And (Wins[W].Sel < BpN) Then BpOn[Wins[W].Sel] := Not BpOn[Wins[W].Sel];
    cmLogOpen : CmdLogOpen;
    cmLogClose : CmdLogClose;
    cmLogToggle :
      Begin
        LogOn := Not LogOn;
        If LogOn Then StatusInfo := 'Journal actif' Else StatusInfo := Acc('Journal arr^xt^e');
      End;
    cmLogComment :
      Begin
        S := '';
        If AskExpr('Commentaire', '~T~exte', S, 'JOURNAL') Then JLog(S);
      End;
    cmLogErase : NLog := 0;
    cmHistReverse : If (W >= 0) And DoBackTrace(Wins[W].Sel) Then SyncAfterStop;
    cmHistFull :
      Begin
        OptFullHist := Not OptFullHist;
        If OptFullHist Then StatusInfo := Acc('Historique complet : Ex^ecuter avance pas ^a pas (lent)')
        Else StatusInfo := Acc('Historique : F7 et F8 seulement');
      End;
    cmHistClear : NHist := 0;
    cmFpuZero..cmFpuCtl : CmdFpu(Cmd);
    cmFileGoto : CmdFileGoto;
    cmFileHex : If (W >= 0) And (Wins[W].Kind = wkFile) Then Begin Wins[W].Hex := Not Wins[W].Hex; Wins[W].Top := 0; Wins[W].Sel := 0; End;
    cmFileOpen : CmdFileOpen;
    cmModPick : CmdModPick;
    cmClipRemove :
      If (W >= 0) And (Wins[W].Kind = wkClip) And (Wins[W].Sel < NClip) Then
      Begin
        For K := Wins[W].Sel To NClip - 2 Do
        Begin
          ClipT[K] := ClipT[K + 1]; ClipK[K] := ClipK[K + 1];
        End;
        Dec(NClip);
      End;
    cmClipDelAll : NClip := 0;
    cmLocals : CmdLocals;
  Else
    If (Cmd >= cmWin1) And (Cmd <= cmWin1 + 8) Then ActivateNum(Cmd - cmWin1 + 1);
  End;
End;

{ menu local de la fenetre (et du volet) active }
Function LocalMenuOf(W : LongInt) : LongInt;
Begin
  LocalMenuOf := -1;
  If W < 0 Then Exit;
  Case Wins[W].Kind Of
    wkCPU :
      Case Wins[W].Pane Of
        pnCode : LocalMenuOf := mnLCode;
        pnRegs : LocalMenuOf := mnLRegs;
        pnFlags : LocalMenuOf := mnLFlags;
        pnDump : LocalMenuOf := mnLDump;
        pnStack : LocalMenuOf := mnLStack;
      End;
    wkDump : LocalMenuOf := mnLDump;
    wkRegs : If Wins[W].Pane = 0 Then LocalMenuOf := mnLRegs Else LocalMenuOf := mnLFlags;
    wkWatch : LocalMenuOf := mnLWatch;
    wkBreak : LocalMenuOf := mnLBreak;
    wkLog : LocalMenuOf := mnLLog;
    wkVars : LocalMenuOf := mnLVars;
    wkModule : LocalMenuOf := mnLModule;
    wkFile : LocalMenuOf := mnLFile;
    wkHist : LocalMenuOf := mnLHist;
    wkFPU : LocalMenuOf := mnLFpu;
    wkStack : LocalMenuOf := mnLCall;
    wkClip : LocalMenuOf := mnLClip;
    wkInspect : LocalMenuOf := mnLInspect;
  End;
End;

Procedure LocalMenu(X, Y : LongInt);
Var W, M, C : LongInt;
Begin
  W := TopWin;
  M := LocalMenuOf(W);
  If M < 0 Then Exit;
  If X < 0 Then
  Begin
    X := Wins[W].X1 + 4; Y := Wins[W].Y1 + 2;
  End;
  C := PopupLoop(M, X, Y);
  If C <> 0 Then Command(C);
End;

{ ------------------------------------------------- touches des volets }

Procedure ListKey(W, N : LongInt; Var Top, Sel : LongInt; Key : LongInt);
Var R : LongInt;
Begin
  R := WRows(W);
  If Wins[W].Kind = wkVars Then R := MaxI(1, (R - 1) Div 2);
  Case Key Of
    kbUp : Dec(Sel);
    kbDown : Inc(Sel);
    kbPgUp : Sel := Sel - R;
    kbPgDn : Sel := Sel + R;
    kbHome, kbCtPgUp : Sel := 0;
    kbEnd, kbCtPgDn : Sel := N - 1;
  End;
  FitList(Top, Sel, N, R);
End;

Procedure CodeKey(W, Key : LongInt);
Var K, N : LongInt;
Begin
  N := CodeRows(W);
  Case Key Of
    kbUp :
      Begin
        Wins[W].CSel := PrevInsn(Wins[W].CSel);
        If Wins[W].CSel < Wins[W].CTop Then Wins[W].CTop := Wins[W].CSel;
      End;
    kbDown :
      Begin
        Wins[W].CSel := NextInsn(Wins[W].CSel);
        BuildCode(Wins[W].CTop, N);
        K := CRN - 1;
        While (K >= 0) And CRL[K] Do Dec(K);
        If (K >= 0) And (Wins[W].CSel > CRA[K]) Then Wins[W].CTop := NextInsn(Wins[W].CTop);
      End;
    kbPgDn :
      Begin
        BuildCode(Wins[W].CTop, N);
        Wins[W].CTop := CRA[CRN - 1];
        For K := 1 To N - 1 Do Wins[W].CSel := NextInsn(Wins[W].CSel);
      End;
    kbPgUp :
      For K := 1 To N - 1 Do
      Begin
        Wins[W].CTop := PrevInsn(Wins[W].CTop);
        Wins[W].CSel := PrevInsn(Wins[W].CSel);
      End;
    kbHome : If Stopped Then Begin Wins[W].CSel := Regs[8]; CodeShow(W, Regs[8]); End;
    kbEnter : CmdFollow;
  End;
End;

Procedure DumpKey(W, Key : LongInt);
Var Sz, BPR, Rows, Lx : LongInt; L : TCpuLay;
Begin
  Sz := FmtSize[Wins[W].DFmt];
  If Wins[W].Kind = wkCPU Then
  Begin
    CpuLayout(W, L);
    BPR := DumpBPR(Wins[W].DFmt, L.DX2 - L.DX1 + 1);
    Rows := L.BY2 - L.BY1 + 1;
  End
  Else
  Begin
    Lx := WCols(W);
    BPR := DumpBPR(Wins[W].DFmt, Lx);
    Rows := WRows(W);
  End;
  Case Key Of
    kbLeft : Wins[W].DSel := Wins[W].DSel - Sz;
    kbRight : Wins[W].DSel := Wins[W].DSel + Sz;
    kbUp : Wins[W].DSel := Wins[W].DSel - BPR;
    kbDown : Wins[W].DSel := Wins[W].DSel + BPR;
    kbPgUp : Begin Wins[W].DSel := Wins[W].DSel - BPR * Rows; Wins[W].DAddr := Wins[W].DAddr - BPR * Rows; End;
    kbPgDn : Begin Wins[W].DSel := Wins[W].DSel + BPR * Rows; Wins[W].DAddr := Wins[W].DAddr + BPR * Rows; End;
    kbEnter : CmdDumpChange('');
  Else
    If (Key < 256) And (UpCase(Chr(Key)) In ['0'..'9', 'A'..'F', '''']) Then CmdDumpChange(Chr(Key));
  End;
  If Wins[W].DSel < Wins[W].DAddr Then Wins[W].DAddr := Wins[W].DAddr - BPR;
  If Wins[W].DSel >= Wins[W].DAddr + BPR * Rows Then Wins[W].DAddr := Wins[W].DAddr + BPR;
End;

Procedure StackKey(W, Key : LongInt);
Var Rows : LongInt; L : TCpuLay;
Begin
  CpuLayout(W, L);
  Rows := L.BY2 - L.BY1 + 1;
  Case Key Of
    kbUp : Wins[W].SSel := Wins[W].SSel - 4;
    kbDown : Wins[W].SSel := Wins[W].SSel + 4;
    kbPgUp : Begin Wins[W].SSel := Wins[W].SSel - 4 * Rows; Wins[W].STop := Wins[W].STop - 4 * Rows; End;
    kbPgDn : Begin Wins[W].SSel := Wins[W].SSel + 4 * Rows; Wins[W].STop := Wins[W].STop + 4 * Rows; End;
    kbEnter : CmdDumpChange('');
  Else
    If (Key < 256) And (UpCase(Chr(Key)) In ['0'..'9', 'A'..'F', '$']) Then CmdDumpChange(Chr(Key));
  End;
  If Wins[W].SSel < Wins[W].STop Then Wins[W].STop := Wins[W].SSel;
  If Wins[W].SSel >= Wins[W].STop + 4 * Rows Then Wins[W].STop := Wins[W].SSel - 4 * (Rows - 1);
End;

{ touche non prise par les commandes globales, pour la fenetre W }
Procedure WinKey(W : LongInt; Var E : TEvent);
Var P, N, Key, C : LongInt; Ch : Char;
Begin
  Key := E.Key;
  { raccourci Ctrl+lettre du menu local }
  If CtrlLetter(Key) <> #0 Then
  Begin
    C := LocalShortcut(LocalMenuOf(W), Key);
    If C <> 0 Then Command(C)
    Else If (CtrlLetter(Key) = 'C') And (DState = 1) Then
    Else Beep;
    Exit;
  End;
  Case Wins[W].Kind Of
    wkCPU, wkDump, wkRegs :
      Begin
        P := CurPane(W);
        Case P Of
          pnCode :
            If (Key < 256) And (UpCase(Chr(Key)) In ['A'..'Z']) Then CmdAssemble(Chr(Key))
            Else CodeKey(W, Key);
          pnRegs :
            Case Key Of
              kbUp : If Wins[W].RSel > 0 Then Dec(Wins[W].RSel);
              kbDown : If Wins[W].RSel < 13 Then Inc(Wins[W].RSel);
              kbEnter : CmdRegChange('');
            Else
              If (Key < 256) And (UpCase(Chr(Key)) In ['0'..'9', 'A'..'F', '$']) Then CmdRegChange(Chr(Key));
            End;
          pnFlags :
            Case Key Of
              kbUp : If Wins[W].FSel > 0 Then Dec(Wins[W].FSel);
              kbDown : If Wins[W].FSel < 7 Then Inc(Wins[W].FSel);
              kbEnter, kbSpace : CmdFlagToggle;
            End;
          pnDump : DumpKey(W, Key);
          pnStack : StackKey(W, Key);
        End;
      End;
    wkVars :
      If Wins[W].Pane = 0 Then
      Begin
        If Key = kbEnter Then Command(cmInspect) Else ListKey(W, NVar, Wins[W].Top, Wins[W].Sel, Key);
      End
      Else If Key = kbEnter Then CmdWChange('')
      Else ListKey(W, 10, Wins[W].Top2, Wins[W].Sel2, Key);
    wkModule, wkFile :
      Begin
        If Wins[W].Kind = wkFile Then N := FTxt[Wins[W].FIdx].N Else N := FTxt[0].N;
        If Wins[W].Hex Then N := 1000000;
        If Key = kbEnter Then
        Begin
          If Wins[W].Kind = wkModule Then CmdGoto;
        End
        Else ListKey(W, N, Wins[W].Top, Wins[W].Sel, Key);
      End;
    wkFPU :
      Case Key Of
        kbUp : If Wins[W].Sel > 0 Then Dec(Wins[W].Sel);
        kbDown : If Wins[W].Sel < 7 Then Inc(Wins[W].Sel);
        kbEnter : CmdFpu(cmFpuChange);
      End;
    wkInspect :
      Case Key Of
        kbUp : If Wins[W].Sel > 0 Then Dec(Wins[W].Sel);
        kbDown : If Wins[W].Sel < WRows(W) - 1 Then Inc(Wins[W].Sel);
        kbEnter : CmdWChange('');
        kbEsc : CloseWin(W);
      End;
  Else
    Begin
      N := ListCount(W);
      Case Key Of
        kbEnter :
          Case Wins[W].Kind Of
            wkWatch : If NWatch = 0 Then CmdAddWatch Else CmdWEdit;
            wkBreak : BpOptionsDlg(Wins[W].Sel);
            wkStack, wkHist : CmdInspect;
            wkClip : If Wins[W].Sel < NClip Then OpenInspector(ClipT[Wins[W].Sel]);
          End;
        kbDel :
          Case Wins[W].Kind Of
            wkWatch : CmdWRemove;
            wkBreak : DelBp(Wins[W].Sel);
            wkClip : Command(cmClipRemove);
          End;
        kbIns :
          Case Wins[W].Kind Of
            wkWatch : CmdAddWatch;
            wkBreak : CmdBpAt;
          End;
        kbSpace : If Wins[W].Kind = wkBreak Then Command(cmBpEnable);
      Else
        If (Wins[W].Kind = wkWatch) And (Key > 32) And (Key < 256) Then
        Begin
          Ch := Chr(Key);
          AddWatchExpr(Ch);
          Wins[W].Sel := NWatch - 1;
          CmdWEdit;
          If (NWatch > 0) And (WExpr[NWatch - 1] = Ch) And (Ch In ['0'..'9']) Then ;
        End
        Else ListKey(W, N, Wins[W].Top, Wins[W].Sel, Key);
      End;
    End;
  End;
End;

{ ------------------------------------------------- souris }

Procedure WinClick(W : LongInt; Var E : TEvent);
Var L : TCpuLay; R, K, P : LongInt;
Begin
  R := E.MY - Wins[W].Y1 - 1;
  If Wins[W].Kind = wkCPU Then
  Begin
    CpuLayout(W, L);
    If (E.MY >= L.TY1) And (E.MY <= L.TY2) Then
    Begin
      If E.MX <= L.CX2 Then
      Begin
        Wins[W].Pane := pnCode;
        BuildCode(Wins[W].CTop, L.TY2 - L.TY1 + 1);
        K := E.MY - L.TY1;
        If (K < CRN) And Not CRL[K] Then Wins[W].CSel := CRA[K];
        If E.Dbl Then CmdFollow;
      End
      Else If (E.MX >= L.RX1) And (E.MX <= L.RX2) Then
      Begin
        Wins[W].Pane := pnRegs;
        K := E.MY - L.TY1;
        If K <= 13 Then Wins[W].RSel := K;
        If E.Dbl Then CmdRegChange('');
      End
      Else If E.MX >= L.FX1 Then
      Begin
        Wins[W].Pane := pnFlags;
        K := E.MY - L.TY1;
        If K <= 7 Then
        Begin
          Wins[W].FSel := K;
          If E.Dbl Then CmdFlagToggle;
        End;
      End;
    End
    Else If (E.MY >= L.BY1) And (E.MY <= L.BY2) And L.HasBot Then
    Begin
      If E.MX <= L.DX2 Then
      Begin
        Wins[W].Pane := pnDump;
        K := E.MX - L.DX1 - 12;
        P := DumpBPR(Wins[W].DFmt, L.DX2 - L.DX1 + 1);
        If (Wins[W].DFmt = 0) And (K >= 0) And (K < P * 3) Then
          Wins[W].DSel := Wins[W].DAddr + (E.MY - L.BY1) * P + K Div 3
        Else Wins[W].DSel := Wins[W].DAddr + (E.MY - L.BY1) * P;
        If E.Dbl Then CmdDumpChange('');
      End
      Else
      Begin
        Wins[W].Pane := pnStack;
        Wins[W].SSel := Wins[W].STop + (E.MY - L.BY1) * 4;
        If E.Dbl Then CmdDumpChange('');
      End;
    End;
    Exit;
  End;
  Case Wins[W].Kind Of
    wkRegs :
      If E.MX < Wins[W].X2 - 7 Then
      Begin
        Wins[W].Pane := 0;
        If R <= 13 Then Wins[W].RSel := R;
        If E.Dbl Then CmdRegChange('');
      End
      Else
      Begin
        Wins[W].Pane := 1;
        If R <= 7 Then Wins[W].FSel := R;
        If E.Dbl Then CmdFlagToggle;
      End;
    wkVars :
      Begin
        K := (WRows(W) - 1) Div 2;
        If R < K Then
        Begin
          Wins[W].Pane := 0; Wins[W].Sel := Wins[W].Top + R;
          If E.Dbl Then Command(cmInspect);
        End
        Else If R > K Then
        Begin
          Wins[W].Pane := 1; Wins[W].Sel2 := Wins[W].Top2 + R - K - 1;
          If E.Dbl Then CmdWChange('');
        End;
      End;
    wkFPU, wkInspect :
      Begin
        Wins[W].Sel := R;
        If E.Dbl Then
        Begin
          E.What := evKey; E.Key := kbEnter;
          WinKey(W, E);
        End;
      End;
    wkDump : ;
  Else
    Begin
      Wins[W].Sel := Wins[W].Top + R;
      If E.Dbl Then
      Begin
        E.What := evKey; E.Key := kbEnter;
        WinKey(W, E);
      End;
    End;
  End;
End;

Procedure MouseDown(Var E : TEvent);
Var W, K, C : LongInt;
Begin
  If E.MY = 0 Then
  Begin
    If E.MX >= ScrW - 9 Then Exit;
    For K := 0 To NBar - 1 Do
      If (E.MX >= MBarX[K] - 1) And (E.MX <= MBarX[K] + CLen(MTitle[K])) Then
      Begin
        C := MenuLoop(K, True);
        If C <> 0 Then Command(C);
        Exit;
      End;
    Exit;
  End;
  If E.MY = ScrH - 1 Then
  Begin
    { ligne d'etat : les touches de fonction }
    If (StatusInfo <> '') Or (StatusErr <> '') Then Exit;
    C := 0;
    If E.MX < 8 Then C := kbF1 Else If E.MX < 17 Then C := kbF2 Else If E.MX < 24 Then C := kbF3
    Else If E.MX < 31 Then C := kbF4 Else If E.MX < 39 Then C := kbF5 Else If E.MX < 47 Then C := kbF6
    Else If E.MX < 56 Then C := kbF7 Else If E.MX < 63 Then C := kbF8 Else If E.MX < 71 Then C := kbF9
    Else C := kbF10;
    PushKey(C);
    Exit;
  End;
  W := WinAt(E.MX, E.MY);
  If W < 0 Then Exit;
  If W <> TopWin Then ActivateWin(W);
  If E.Btn = 2 Then
  Begin
    If Not Wins[W].Icon And (E.MY > Wins[W].Y1) And (E.MY < Wins[W].Y2) Then WinClick(W, E);
    LocalMenu(E.MX, E.MY);
    Exit;
  End;
  If Wins[W].Icon Then
  Begin
    If E.Dbl Then IconWin(W);
    Exit;
  End;
  If E.MY = Wins[W].Y1 Then
  Begin
    If (E.MX >= Wins[W].X1 + 2) And (E.MX <= Wins[W].X1 + 4) Then CloseWin(W)
    Else If (E.MX >= Wins[W].X2 - 4) And (E.MX <= Wins[W].X2 - 2) Then ZoomWin(W)
    Else If E.Dbl Then ZoomWin(W)
    Else
    Begin
      DragW := W; DragMode := 1;
      DragDX := E.MX - Wins[W].X1; DragDY := E.MY - Wins[W].Y1;
    End;
    Exit;
  End;
  If (E.MY = Wins[W].Y2) And (E.MX = Wins[W].X2) Then
  Begin
    DragW := W; DragMode := 2;
    Exit;
  End;
  If (E.MX > Wins[W].X1) And (E.MX < Wins[W].X2) And (E.MY > Wins[W].Y1) And (E.MY < Wins[W].Y2) Then WinClick(W, E);
End;

Procedure MouseMove(Var E : TEvent);
Var W, Wd, Ht, X, Y : LongInt;
Begin
  W := DragW;
  If (W < 0) Or Not Wins[W].Used Then Exit;
  If DragMode = 1 Then
  Begin
    Wd := Wins[W].X2 - Wins[W].X1; Ht := Wins[W].Y2 - Wins[W].Y1;
    X := E.MX - DragDX; Y := E.MY - DragDY;
    If X < 0 Then X := 0;
    If X + Wd > ScrW - 1 Then X := ScrW - 1 - Wd;
    If Y < DeskTop Then Y := DeskTop;
    If Y + Ht > DeskBot Then Y := DeskBot - Ht;
    Wins[W].X1 := X; Wins[W].Y1 := Y; Wins[W].X2 := X + Wd; Wins[W].Y2 := Y + Ht;
    Wins[W].Zoomed := False;
  End
  Else If DragMode = 2 Then
  Begin
    If (E.MX - Wins[W].X1 >= 12) And (E.MX <= ScrW - 1) Then Wins[W].X2 := E.MX;
    If (E.MY - Wins[W].Y1 >= 2) And (E.MY <= DeskBot) Then Wins[W].Y2 := E.MY;
    Wins[W].Zoomed := False;
  End;
End;

{ ------------------------------------------------- touches globales }

Function GlobalCmd(Var E : TEvent) : LongInt;
Var C : Char; K : LongInt;
Begin
  GlobalCmd := 0;
  Case E.Key Of
    kbF1 : GlobalCmd := -1;
    kbShF1 : GlobalCmd := cmHelpIndex;
    kbAlF1 : GlobalCmd := cmHelpPrev;
    kbF2 : GlobalCmd := cmBpToggle;
    kbAlF2 : GlobalCmd := cmBpAt;
    kbCtF2 : GlobalCmd := cmReset;
    kbF3 : GlobalCmd := cmVModule;
    kbAlF3 : GlobalCmd := cmClose;
    kbShF3 : GlobalCmd := cmCopy;
    kbF4 : GlobalCmd := cmGoCursor;
    kbAlF4 : GlobalCmd := cmBackTrace;
    kbCtF4 : GlobalCmd := cmEvaluate;
    kbShF4 : GlobalCmd := cmPaste;
    kbF5 : GlobalCmd := cmZoom;
    kbAlF5 : GlobalCmd := cmUserScreen;
    kbCtF5 : GlobalCmd := cmSizeMove;
    kbF6 : GlobalCmd := cmNext;
    kbAlF6 : GlobalCmd := cmUndoClose;
    kbShF6 : GlobalCmd := cmNext;
    kbF7 : GlobalCmd := cmTrace;
    kbAlF7 : GlobalCmd := cmInstrTrace;
    kbCtF7 : GlobalCmd := cmAddWatch;
    kbF8 : GlobalCmd := cmStep;
    kbAlF8 : GlobalCmd := cmUntilRet;
    kbF9 : GlobalCmd := cmRun;
    kbAlF9 : GlobalCmd := cmExecTo;
    kbF10, kbCtF10 : GlobalCmd := cmMenuBar;
    kbAlF10, kbShF10 : GlobalCmd := cmLocalMenu;
    kbTab : GlobalCmd := cmNextPane;
    kbShTab : GlobalCmd := -2;
    kbAl0 : GlobalCmd := cmWinList;
    kbAlEq : GlobalCmd := cmMacCreate;
    kbAlMinus : GlobalCmd := cmMacStop;
  Else
    If (E.Key >= kbAl1) And (E.Key <= kbAl9) Then GlobalCmd := cmWin1 + ((E.Key Shr 8) - $78)
    Else If (E.Key = 32) And ((E.Shift And 8) <> 0) Then GlobalCmd := -3
    Else
    Begin
      C := AltLetter(E.Key);
      If C = 'X' Then GlobalCmd := cmQuit
      Else If C <> #0 Then
      Begin
        K := BarOfLetter(C);
        If K >= 0 Then GlobalCmd := -10 - K;
      End;
    End;
  End;
End;

{ rubrique d'aide de la fenetre active }
Function ContextHelp : String;
Var W : LongInt;
Begin
  W := TopWin;
  ContextHelp := 'AIDE';
  If W < 0 Then Exit;
  Case Wins[W].Kind Of
    wkCPU : ContextHelp := 'CPU';
    wkModule : ContextHelp := 'MODULE';
    wkWatch, wkInspect : ContextHelp := 'DONNEES';
    wkBreak : ContextHelp := 'ARRETS';
    wkStack : ContextHelp := 'PILE';
    wkLog : ContextHelp := 'JOURNAL';
    wkVars : ContextHelp := 'VARIABLES';
    wkDump : ContextHelp := 'MEMOIRE';
    wkRegs : ContextHelp := 'REGISTRES';
    wkFPU : ContextHelp := 'FPU';
    wkHist : ContextHelp := 'HISTORIQUE';
  End;
End;

Procedure HandleEvent(Var E : TEvent);
Var C, W : LongInt;
Begin
  If E.What = evKey Then
  Begin
    StatusErr := '';
    StatusInfo := '';
    C := GlobalCmd(E);
    If C = -1 Then ShowHelpTopic(ContextHelp)
    Else If C = -2 Then CmdNextPane(-1)
    Else If C = -3 Then
    Begin
      C := MenuLoop(0, True);
      If C <> 0 Then Command(C);
    End
    Else If C <= -10 Then
    Begin
      C := MenuLoop(-10 - C, True);
      If C <> 0 Then Command(C);
    End
    Else If C = cmMenuBar Then
    Begin
      C := MenuLoop(1, False);
      If C <> 0 Then Command(C);
    End
    Else If C = cmLocalMenu Then LocalMenu(-1, -1)
    Else If C <> 0 Then Command(C)
    Else
    Begin
      W := TopWin;
      If W >= 0 Then WinKey(W, E);
    End;
  End
  Else If E.What = evDown Then
  Begin
    StatusErr := '';
    DragW := -1;
    MouseDown(E);
  End
  Else If E.What = evMove Then MouseMove(E)
  Else If E.What = evUp Then DragW := -1;
End;

{ ==================================================================== }
{ Partie 17 - Options et configuration                                 }
{ ==================================================================== }
{ TD.CFG : texte NOM=VALEUR (LANGAGE, ECHANGE, ENTIERS, TAB, SOURCES,
  ANIMER, HISTCOMPLET, ESPION=expression, MACRO=touche,t1,t2...,
  FENETRE=genre,x1,y1,x2,y2,numero,volet). Lu au demarrage dans le
  repertoire courant puis dans celui de TD.EXE (ou -c<fichier>). }

Procedure InitDefaults;
Begin
  OptLang := 0; OptSwap := 1; OptIntFmt := 0; OptTab := 8; OptSrcPath := ''; OptAnimDelay := 3;
  OptFullHist := False;
  NMac := 0; RecMac := -1; PlayM := -1;
  NZ := 0; HaveClosed := False;
  Pid := 0; DState := 0; ExePath := ''; ExeArgs := ''; ModName := '';
  ImgBase := $400000; ImgSize := 0; DataVa := $400000; CodeLo := $400000; CodeHi := $400000;
  BpN := 0; TmpBp := -1; BpIn := False;
  NWatch := 0; NLog := 0; LogOn := True; LogFileOn := False; LogFileName := '';
  NHist := 0; NClip := 0;
  DragW := -1; NPrev := 0;
  SymN := 0; AliN := 0; SymOk := False; ExtraMap := ''; ExtraDelta := 0;
  StatusErr := ''; StatusInfo := ''; MenuHint := ''; StopMsg := ''; RunMsg := '';
  DlgSP := 0; InDlg := 0; SaveSP := 0; NPend := 0;
  HelpTopic := -1; HelpHistN := 0;
  LastFind := '';
  VarEbp := 0;
  FillChar(Regs, SizeOf(Regs), 0);
End;

Procedure SaveOptions(Fn : String);
Var F : Text; K, J, W : LongInt; S : String;
Begin
  Assign(F, Fn);
  {$I-} Rewrite(F); {$I+}
  If IOResult <> 0 Then
  Begin
    ErrorBox(Acc('Impossible d''^ecrire ') + Fn);
    Exit;
  End;
  WriteLn(F, '; Zero Turbo Debugger ' + Version + ' - configuration');
  WriteLn(F, 'LANGAGE=', OptLang);
  WriteLn(F, 'ECHANGE=', OptSwap);
  WriteLn(F, 'ENTIERS=', OptIntFmt);
  WriteLn(F, 'TAB=', OptTab);
  WriteLn(F, 'SOURCES=', OptSrcPath);
  WriteLn(F, 'ANIMER=', OptAnimDelay);
  WriteLn(F, 'HISTCOMPLET=', Ord(OptFullHist));
  For K := 0 To NWatch - 1 Do WriteLn(F, 'ESPION=', WExpr[K]);
  For K := 0 To NMac - 1 Do
  Begin
    S := 'MACRO=' + IStr(MacKey[K]);
    For J := 0 To MacN[K] - 1 Do S := S + ',' + IStr(MacSeq[K, J]);
    WriteLn(F, S);
  End;
  For K := 0 To NZ - 1 Do
  Begin
    W := ZOrd[K];
    If Wins[W].Kind In [wkCPU, wkWatch, wkBreak, wkStack, wkLog, wkVars, wkDump, wkRegs, wkFPU, wkHist, wkClip] Then
      WriteLn(F, 'FENETRE=', Wins[W].Kind, ',', Wins[W].X1, ',', Wins[W].Y1, ',', Wins[W].X2, ',', Wins[W].Y2, ',',
              Wins[W].Num, ',', Wins[W].Pane);
  End;
  Close(F);
  StatusInfo := Acc('Options enregistr^ees dans ') + Fn;
End;

{ nombres separes par des virgules }
Function NextNum(Var S : String; Var V : LongInt) : Boolean;
Var P, C : LongInt; T : String;
Begin
  NextNum := False;
  If S = '' Then Exit;
  P := Pos(',', S);
  If P = 0 Then P := Length(S) + 1;
  T := Trim(Copy(S, 1, P - 1));
  Delete(S, 1, P);
  Val(T, V, C);
  NextNum := C = 0;
End;

Function RestoreOptions(Fn : String) : Boolean;
Var F : Text; L, Nm, V : String; P, X, K, Kd, X1, Y1, X2, Y2, Nu, Pn, W : LongInt; FirstWin : Boolean;
Begin
  RestoreOptions := False;
  Assign(F, Fn);
  FileMode := 0;
  {$I-} Reset(F); {$I+}
  FileMode := 2;
  If IOResult <> 0 Then Exit;
  FirstWin := True;
  NWatch := 0;
  While Not Eof(F) Do
  Begin
    {$I-} ReadLn(F, L); {$I+}
    If IOResult <> 0 Then Break;
    L := Trim(L);
    If (L = '') Or (L[1] = ';') Then Continue;
    P := Pos('=', L);
    If P = 0 Then Continue;
    Nm := UpStr(Trim(Copy(L, 1, P - 1)));
    V := Copy(L, P + 1, 255);
    Val(Trim(V), X, K);
    If Nm = 'LANGAGE' Then Begin If (K = 0) And (X >= 0) And (X <= 2) Then OptLang := X; End
    Else If Nm = 'ECHANGE' Then Begin If (K = 0) And (X >= 0) And (X <= 2) Then OptSwap := X; End
    Else If Nm = 'ENTIERS' Then Begin If (K = 0) And (X >= 0) And (X <= 2) Then OptIntFmt := X; End
    Else If Nm = 'TAB' Then Begin If (K = 0) And (X >= 1) And (X <= 16) Then OptTab := X; End
    Else If Nm = 'SOURCES' Then OptSrcPath := V
    Else If Nm = 'ANIMER' Then Begin If (K = 0) And (X >= 0) And (X <= 100) Then OptAnimDelay := X; End
    Else If Nm = 'HISTCOMPLET' Then OptFullHist := X <> 0
    Else If Nm = 'ESPION' Then AddWatchExpr(V)
    Else If Nm = 'MACRO' Then
    Begin
      If (NMac < MaxMacro) And NextNum(V, X) Then
      Begin
        MacKey[NMac] := X; MacN[NMac] := 0;
        While NextNum(V, X) And (MacN[NMac] < MaxMacKeys) Do
        Begin
          MacSeq[NMac, MacN[NMac]] := X;
          Inc(MacN[NMac]);
        End;
        Inc(NMac);
      End;
    End
    Else If Nm = 'FENETRE' Then
    Begin
      If NextNum(V, Kd) And NextNum(V, X1) And NextNum(V, Y1) And NextNum(V, X2) And NextNum(V, Y2) And
         NextNum(V, Nu) Then
      Begin
        If Not NextNum(V, Pn) Then Pn := 0;
        If FirstWin Then
        Begin
          For W := 0 To MaxWin - 1 Do Wins[W].Used := False;
          NZ := 0;
          FirstWin := False;
        End;
        If (Kd >= wkCPU) And (Kd <= wkClip) And (Y2 <= DeskBot) And (X2 < ScrW) And (X1 < X2) And (Y1 < Y2) Then
        Begin
          W := NewWin(Kd, X1, Y1, X2, Y2);
          If W >= 0 Then
          Begin
            If (Nu >= 1) And (Nu <= 9) Then Wins[W].Num := Nu;
            Wins[W].Pane := Pn;
          End;
        End;
      End;
    End;
  End;
  Close(F);
  If NZ = 0 Then DefaultLayout;
  RestoreOptions := True;
End;

{ ==================================================================== }
{ Partie 18 - Essais (/TEST)                                           }
{ ==================================================================== }
{ TD /TEST : sans ecran, resultats sur COM1. Un petit programme
  (TDTEST.PAS, ecrit dans le repertoire temporaire) est compile par
  OS2PC (-GD : carte .MAP), puis debogue pour de vrai : chargement et
  arret au point d'entree, symboles (CARRE, Main et MODULE.Entry : meme
  adresse, alias), point d'arret, Executer, parametre [esp+4], Tracer,
  Jusqu'au retour (EAX = 49), coprocesseur (KrnTaskCtl 71), condition
  d'un point d'arret, point d'arret global (expression vraie), memoire
  (lecture, ecriture), Executer jusqu'a la fin (code de sortie 58).
  Aussi : expressions, assembleur, desassembleur. }

Procedure Check(Ok : Boolean; S : String);
Begin
  If Ok Then
  Begin
    Inc(TestOk);
    Log('OK   ' + S);
  End
  Else
  Begin
    Inc(TestBad);
    Log('ECHEC ' + S);
  End;
End;

Procedure RunTests;
Var F : Text; Src, Exe, Cmp, S : String; Rc, A, X, Carre, MainA, Ret, I, K : LongInt;
  Res : Array[0..1] Of LongInt;
Begin
  Log('=== Zero Turbo Debugger ' + Version + ' : essais (/TEST) ===');
  { expressions }
  Check(EvalNum('2+3*4', X) And (X = 14), 'expression 2+3*4 = 14');
  Check(EvalNum('$10 shl 2', X) And (X = 64), 'expression $10 shl 2 = 64');
  Check(EvalNum('7Bh', X) And (X = 123), 'expression 7Bh = 123');
  Check(EvalNum('(100 div 7) mod 4', X) And (X = 2), 'expression (100 div 7) mod 4 = 2');
  Check(EvalNum('''A''+1', X) And (X = 66), 'expression ''A''+1 = 66');
  { assembleur }
  Check(Assemble('mov eax,[ebp+8]', $401000) And (AsN = 3) And (AsB[0] = $8B) And (AsB[1] = $45) And (AsB[2] = 8),
        'assembleur mov eax,[ebp+8] = 8B 45 08');
  Check(Assemble('jnz 401020h', $401000) And (AsN = 2) And (AsB[0] = $75) And (AsB[1] = $1E), 'assembleur jnz 401020h = 75 1E');
  Check(Assemble('push 12345678h', 0) And (AsN = 5) And (AsB[0] = $68), 'assembleur push 12345678h = 68 ...');
  Check(Assemble('add dword ptr [esi+ecx*4],10h', 0) And (AsN = 4) And (AsB[0] = $83) And (AsB[1] = $04) And (AsB[2] = $8E),
        'assembleur add dword ptr [esi+ecx*4],10h = 83 04 8E 10');
  { programme d'essai }
  Src := TempDir + 'TDTEST.PAS';
  Exe := TempDir + 'TDTEST.EXE';
  Assign(F, Src);
  {$I-} Rewrite(F); {$I+}
  If IOResult <> 0 Then
  Begin
    Check(False, 'ecriture de ' + Src);
    Exit;
  End;
  WriteLn(F, 'Program TdTest;');
  WriteLn(F, 'Var G : LongInt; R : Real;');
  WriteLn(F, 'Function Carre(X : LongInt) : LongInt;');
  WriteLn(F, 'Begin');
  WriteLn(F, '  Carre := X * X;');
  WriteLn(F, 'End;');
  WriteLn(F, 'Begin');
  WriteLn(F, '  G := Carre(7);');
  WriteLn(F, '  G := G + Carre(3);');
  WriteLn(F, '  R := G / 2;');
  WriteLn(F, '  WriteLn(''Resultat='', G);');
  WriteLn(F, '  Halt(G);');
  WriteLn(F, 'End.');
  Close(F);
  Cmp := ExeDir + 'OS2PC.EXE';
  If Not FileExists(Cmp) Then Cmp := 'C:\OS2PC.EXE';
  EraseFile(Exe);
  SetArgs(Cmp, '-Q -GD ' + Src + ' ' + Exe);
  Res[0] := 0; Res[1] := 0;
  Rc := DosExecPgm(LongInt(@FailBuf), 64, 0, LongInt(@ArgBuf), 0, LongInt(@Res), Z(Cmp));
  Check((Rc = 0) And FileExists(Exe), 'compilation par OS2PC de ' + Src + ' (rc ' + IStr(Rc) + ', code ' + IStr(Res[1]) + ')');
  Check(FileExists(NoExt(Exe) + '.MAP'), 'carte .MAP (OS2PC -GD)');
  If Not FileExists(Exe) Then Exit;
  { chargement }
  ExePath := Exe; ExeArgs := '';
  Check(StartDebug, 'chargement : ' + StopMsg);
  Check((DState = 2) And (LastEv = 256) And (Regs[8] = ImgEntry), 'arret au point d''entree ' + Hex8(Regs[8]) +
        ' (evenement ' + IStr(LastEv) + ')');
  If DState <> 2 Then Exit;
  Carre := SymAddr('CARRE');
  MainA := SymAddr('Main');
  Check(Carre <> -1, 'symbole CARRE = ' + Hex8(Carre));
  Check(MainA <> -1, 'symbole Main = ' + Hex8(MainA) + ' (alias : ' + IStr(AliN) + ')');
  Check(SymAddr('TDTEST.Entry') = ImgEntry, 'symbole TDTEST.Entry = point d''entree');
  If CodeAt(ImgEntry) Then
  Begin
    Dummy := Disasm(ImgEntry);
    Log('     ' + Hex8(ImgEntry) + '  ' + PlainText(DText));
  End;
  If Carre = -1 Then Exit;
  If CodeAt(Carre) Then
  Begin
    Dummy := Disasm(Carre);
    Check(PlainText(DText) <> '', 'desassemblage de CARRE : ' + PlainText(DText));
  End;
  { coprocesseur au point d'entree }
  ReadFpu;
  Check(FpuOk, 'etat du coprocesseur lu (KrnTaskCtl 71), CW = ' + HexDig(FpuW(0), 4) + 'h');
  { point d'arret, Executer }
  ToggleBpAt(Carre);
  Check(BpN = 1, 'point d''arret pose sur CARRE');
  DoRun(False);
  Check((DState = 2) And (LastEv = 3) And (Regs[8] = Carre), 'Executer : arret sur CARRE (' + StopMsg + ')');
  Check(EvalNum('[esp+4]', X) And (X = 7), 'parametre [esp+4] = 7 (lu : ' + IStr(X) + ')');
  ReadFpu;
  Check(FpuOk And (FpuW(0) = $1332), 'mot de controle x87 du programme = 1332h (' + HexDig(FpuW(0), 4) + 'h)');
  { Tracer }
  A := NextInsn(Regs[8]);
  DoTrace(True);
  Check((DState = 2) And (LastEv = 1) And (Regs[8] = A), 'Tracer : EIP = ' + Hex8(Regs[8]) + ' (attendu ' + Hex8(A) + ')');
  Check(NHist = 1, 'historique : une instruction');
  { Jusqu'au retour }
  Ret := ReturnAddr;
  DoUntilReturn;
  Check((DState = 2) And (Regs[8] = Ret) And InImage(Ret), 'Jusqu''au retour : EIP = ' + Hex8(Regs[8]) + ' (' + SymNear(Regs[8], $FFFF) + ')');
  Check(Regs[0] = 49, 'valeur de retour EAX = 49 (' + IStr(Regs[0]) + ')');
  { memoire : ecriture puis lecture dans les donnees du programme (rendue
    ensuite) ; jamais sous ESP : le noyau y garde le contexte du fil arrete }
  K := 0; X := 0;
  Check(MemRd(DataVa, 4, K) And MemWr(DataVa, 4, $12345678) And MemRd(DataVa, 4, X) And (X = $12345678) And
        MemWr(DataVa, 4, K), 'memoire : ecriture et lecture en ' + Hex8(DataVa));
  { registre change puis rendu }
  K := Regs[2];
  Check(AssignExpr('ecx', '1234h', S) And (Regs[2] = $1234), 'Evaluer/modifier : ecx := 1234h');
  Dummy := AssignExpr('ecx', IStr(K), S);
  { condition sur le point d'arret : seulement Carre(3) }
  BpCond[0] := '[esp+4]=3';
  BpCount[0] := 0;
  DoRun(False);
  Check((DState = 2) And (Regs[8] = Carre) And EvalNum('[esp+4]', X) And (X = 3), 'condition [esp+4]=3 : arret sur Carre(3)');
  BpN := 0;
  { point d'arret global : expression vraie }
  I := AddBp(bkExpr, 0);
  BpExpr[I] := 'eax=9';
  DoRun(False);
  Check((DState = 2) And (Regs[0] = 9), 'point d''arret global eax=9 : arret a ' + Hex8(Regs[8]) + ' apres ' + IStr(StepCount) + ' pas');
  BpN := 0;
  { pas a pas qui saute les appels }
  DoTrace(False);
  Check(DState = 2, 'Pas a pas (F8) : EIP = ' + Hex8(Regs[8]));
  { jusqu'a la fin }
  DoRun(False);
  Check((DState = 3) And (ExitCode = 58), 'Executer jusqu''a la fin : code de sortie ' + IStr(ExitCode) + ' (attendu 58)');
  { recharger (Ctrl+F2) et Executer jusqu'a Main }
  Check(StartDebug, 'Reinitialiser : rechargement');
  If DState = 2 Then
  Begin
    A := SymAddr('Main');
    If A = Regs[8] Then Check(True, 'Main = point d''entree (alias de TDTEST.Entry)')
    Else
    Begin
      DoGoTo(A);
      Check((DState = 2) And (Regs[8] = A), 'Executer jusqu''a Main');
    End;
    KillDebuggee;
  End;
  Check(DState = 3, 'programme termine (KrnTaskCtl 68)');
  EraseFile(Exe);
  EraseFile(Src);
  EraseFile(NoExt(Exe) + '.MAP');
  Log('=== ' + IStr(TestOk) + ' essais reussis, ' + IStr(TestBad) + ' echecs ===');
End;

{ ==================================================================== }
{ Programme principal                                                  }
{ ==================================================================== }

Procedure Syntax;
Begin
  WriteLn('Zero Turbo Debugger ' + Version + Acc(' - d^ebogueur en mode texte d''OS2-Zero'));
  WriteLn;
  WriteLn('TD [options] [programme [arguments]]');
  WriteLn;
  WriteLn(Acc('  -sd<r^ep>  r^epertoires des sources (s^epar^es par ;)'));
  WriteLn(Acc('  -c<fich>  fichier de configuration (TD.CFG par d^efaut)'));
  WriteLn('  -p        sans souris');
  WriteLn(Acc('  -ds       ^echange d''^ecran toujours (-dn : jamais, -dp : intelligent)'));
  WriteLn(Acc('  -h, -?    cette aide'));
  WriteLn(Acc('  /TEST     essais automatiques (r^esultats sur COM1)'));
End;

Var
  Mi : Array[0..17] Of Word;
  Ev0 : TEvent;
  ArgI : LongInt;
  A0, U0, PrgArg, PrgArgs, CfgArg, SdArg : String;
  SwapArg : LongInt;

BEGIN
  FileMode := 2;
  TestMode := False;
  NoMouse := False;
  PrgArg := ''; PrgArgs := ''; CfgArg := ''; SdArg := ''; SwapArg := -1;
  For ArgI := 1 To ParamCount Do
  Begin
    A0 := ParamStr(ArgI);
    U0 := UpStr(A0);
    { options : '-' ou '/' (/? = -?, /P = -P...) }
    If (U0 <> '') And (U0[1] = '/') And (U0 <> '/TEST') Then U0[1] := '-';
    If PrgArg <> '' Then
    Begin
      If PrgArgs <> '' Then PrgArgs := PrgArgs + ' ';
      PrgArgs := PrgArgs + A0;
    End
    Else If U0 = '/TEST' Then TestMode := True
    Else If (U0 = '-H') Or (U0 = '-?') Then
    Begin
      Syntax;
      Halt(0);
    End
    Else If Copy(U0, 1, 3) = '-SD' Then SdArg := Copy(A0, 4, 255)
    Else If (Copy(U0, 1, 2) = '-C') And (Length(U0) > 2) Then CfgArg := Copy(A0, 3, 255)
    Else If U0 = '-P' Then NoMouse := True
    Else If U0 = '-DS' Then SwapArg := 2
    Else If U0 = '-DN' Then SwapArg := 0
    Else If U0 = '-DP' Then SwapArg := 1
    Else If (U0 <> '') And (U0[1] = '-') Then
    Begin
      Syntax;
      WriteLn;
      WriteLn(Acc('Option inconnue : ') + A0);
      Halt(1);
    End
    Else PrgArg := A0;
  End;
  InitDefaults;
  ExeDir := DirOf(FullPath(ParamStr(0)));
  StartDir := AddSlash(CurDir);
  TempDir := GetEnv('TMP');
  If TempDir = '' Then TempDir := GetEnv('TEMP');
  If (TempDir = '') Or Not CanWrite(TempDir) Then
  Begin
    If CanWrite(StartDir) Then TempDir := StartDir
    Else If CanWrite('D:\') Then TempDir := 'D:\'
    Else TempDir := 'C:\';
  End;
  TempDir := AddSlash(TempDir);
  DlgDir := StartDir;
  { ecran : VioGetMode (80 x 25 ; session SSH : taille du client, demande 258) }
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
  LastShift := 0; ShiftShown := 0; ShiftT := 0;
  BuildMenus;
  BuildHelp;
  If TestMode Then
  Begin
    RunTests;
    Halt(TestBad);
  End;
  DefaultLayout;
  CfgFile := '';
  If CfgArg <> '' Then
  Begin
    If RestoreOptions(CfgArg) Then CfgFile := CfgArg;
  End
  Else If RestoreOptions(StartDir + 'TD.CFG') Then CfgFile := StartDir + 'TD.CFG'
  Else If RestoreOptions(ExeDir + 'TD.CFG') Then CfgFile := ExeDir + 'TD.CFG';
  If CfgFile = '' Then CfgFile := StartDir + 'TD.CFG';
  If SdArg <> '' Then OptSrcPath := SdArg;
  If SwapArg >= 0 Then OptSwap := SwapArg;
  { ecran d'avant (ecran utilisateur) }
  SaveUserScreen;
  Invalidate;
  If PrgArg <> '' Then
  Begin
    DrawAll;
    Flush;
    LoadProgram(PrgArg, PrgArgs);
  End
  Else StatusInfo := Acc('Zero Turbo Debugger ' + Version + ' - Fichier, Ouvrir : programme ^a d^eboguer (F1 : aide)');
  Quit := False;
  Repeat
    DrawAll;
    Flush;
    GetEvent(Ev0);
    HandleEvent(Ev0);
  Until Quit;
  KillDebuggee;
  If LogFileOn Then Close(LogFile);
  ReleaseMouse;
  ShowUserScreen;
END.
