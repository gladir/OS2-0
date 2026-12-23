{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: JURADMIN - JURON Administration : installe et gere JURON,
                la gestion de projets agile d'OS2-Zero (site Web en
                Pascal Server Pages, base Btrieve) sur le Serveur Web.
                Dossier Outils reseau.
}

Program JurAdmin;

{ JURADMIN.PAS - JURON Administration (Presentation Manager).

  Compilation : OS2PC -Q APPS\JURADMIN.PAS JURADMIN.EXE

  JURON est un outil de suivi de projets et de tickets qui fonctionne a
  la maniere des grands outils de gestion agile : projets a cle (DEMO-12),
  tickets (epopee, recit, tache, sous-tache, anomalie), priorites, flux
  de travail (A faire, En cours, En revue, Termine), backlog ordonne,
  sprints, tableau Scrum ou Kanban, points, commentaires, liens,
  historique, recherche et filtres, rapports (avancement du sprint,
  velocite), plusieurs utilisateurs et roles (administrateur, chef de
  projet, membre, lecteur). Il est ecrit en pages PSP (Pascal Server
  Pages) avec ses regles dans des unites Pascal, et une base Btrieve.
  C'est une realisation propre a OS2-Zero.

  Il est livre dans JURON.PAK (archive UPAK de MKPAK, comme CMS.PAK) et
  s'installe dans C:\SERVER\JURON (D:\SERVER\JURON, le disque virtuel,
  quand OS2-Zero tourne depuis le CD-ROM) :
    WEB\      pages PSP (INDEX.PSP, controleur frontal et page 404 ;
              BACKLOG, BOARD, ISSUE, SPRINT, SEARCH, REPORTS... ;
              WEB\ADMIN : utilisateurs, reglages, SETUP, STATS) ;
    UNIT\     unites Pascal : CORE, DB, SECURITY, USERS, PROJECTS,
              ISSUES, AGILE, SEARCH, REPORTS, BACKUP, UI ;
    DB\       base Btrieve (12 tables .DAT et dictionnaire .DDF) ;
    CONFIG\, LOG\, TEMP\, BACKUP\ (sauvegardes AAAAMMJJ-HHMM).

  C'est la charpente de CMS Administration (APPS\CMSADMIN.PAS), adaptee
  a JURON. Fenetre de PM dans l'apparence de Warp 3 : barre de menus
  (Fichier, Serveur, Base, Aide), boutons des commandes courantes, etat
  de l'installation (dossier, archive, base et ses chiffres, site Web,
  serveur, adresses du site et de l'administration, cliquables), barre
  de progression et journal des operations.

  - Installer / mettre a jour : extrait JURON.PAK ; la base (DB) et les
    sauvegardes ne sont jamais ecrasees.
  - Configurer le site : WEBSRV /SITE JURON ...\WEB port ...\UNIT
    /404:/INDEX.PSP (page d'erreur 404 en PSP : c'est elle qui decode les
    adresses /browse/DEMO-12 et /projects/DEMO).
  - Initialiser la base : boite Nom de l'instance, identifiant, adresse
    et mot de passe (masque, deux fois) de l'administrateur, projet de
    demonstration ou non, puis
    WEBSRV /PSPOUT LOG\SETUP.LOG WEB\ADMIN\SETUP.PSP "admin=...&pass=..."
    (tables, index, reglages, administrateur, projet DEMO). Aucun compte
    n'est livre ; le mot de passe n'est ecrit nulle part en clair (la
    base n'en garde qu'une empreinte salee) et n'apparait pas dans le
    journal.
  - Demarrer, arreter le Serveur Web, relire sa configuration ; ouvrir
    JURON ou son administration dans le Navigateur Web.
  - Statistiques : WEBSRV /PSPOUT LOG\STATS.TXT WEB\ADMIN\STATS.PSP
    (projets, tickets, sprints, commentaires, utilisateurs...).
  - Sauvegarder la base (BACKUP\AAAAMMJJ-HHMM) ; restaurer une
    sauvegarde (la base actuelle est d'abord sauvegardee) ; le serveur
    est arrete pendant la copie puis redemarre.
  - Journaux : installation (LOG\SETUP.LOG) et Serveur Web (WEBSRV.LOG).
  - Desinstaller : retire le site du Serveur Web et les fichiers de
    JURON, en gardant (au choix) la base et les sauvegardes.
  - Aide : index des sujets, architecture de JURON (dessin), a propos.

  Rien ne bloque le bureau : WEBSRV tourne a part (DosExecPgm
  asynchrone, DosWaitChild sans attente a chaque tic de la minuterie) et
  l'extraction ou la copie avancent par petits morceaux.

  Ligne de commande (essais, scripts) :
    JURADMIN /INSTALL [dossier]          extraire JURON.PAK
    JURADMIN /SITE [port]                configurer le site (8082)
    JURADMIN /SETUP admin motdepasse [courriel] [titre] [/DEMO]
    JURADMIN /BACKUP                     sauvegarder la base
    JURADMIN /STATS                      statistiques (LOG\STATS.TXT) }

{$R-,S-,I-}

Const
  WM_CREATE = $0001; WM_SIZE = $0007; WM_COMMAND = $0020; WM_PAINT = $0023; WM_TIMER = $0024;
  WM_BUTTON1DOWN = $0071;
  ChW = 8;
  WM_CLOSE = $0029; WM_QUIT = $002A; WM_CONTROL = $0030; WM_INITMENU = $0033; WM_CHAR = $007A;
  FCF_TITLEBAR = 1; FCF_SYSMENU = 2; FCF_SIZEBORDER = 8; FCF_MINBUTTON = $10; FCF_MAXBUTTON = $20;
  FCF_DLGBORDER = $200; FCF_TASKLIST = $800;
  HWND_DESKTOP = 1; HWND_TOP = 3;
  SWP_SIZE = 1; SWP_MOVE = 2; SWP_ZORDER = 4; SWP_SHOW = 8; SWP_ACTIVATE = $80;
  WS_VISIBLE = $80000000; WS_TABSTOP = $00020000;
  WC_BUTTON = $FFFF0003; WC_STATIC = $FFFF0005; WC_ENTRYFIELD = $FFFF0006; WC_LISTBOX = $FFFF0007;
  BS_PUSHBUTTON = 0; BS_AUTOCHECKBOX = 2; BS_DEFAULT = $0400;
  SS_TEXT = 1; DT_VCENTER = $0400;
  ES_AUTOSCROLL = 4; ES_MARGIN = 8; ES_UNREADABLE = $80;
  EM_SETTEXTLIMIT = $0143;
  BM_QUERYCHECK = $0124; BM_SETCHECK = $0125;
  LM_QUERYITEMCOUNT = $0160; LM_INSERTITEM = $0161; LM_SETTOPINDEX = $0162; LM_DELETEITEM = $0163;
  LM_SELECTITEM = $0164; LM_QUERYSELECTION = $0165; LM_DELETEALL = $016E;
  LIT_END = -1; LIT_NONE = -1;
  LN_SELECT = 1;
  MM_SETITEMATTR = $0192;
  MIS_TEXT = 1; MIS_SEPARATOR = 4; MIS_SUBMENU = $10;
  MIA_DISABLED = $4000;
  MB_OK = 0; MB_YESNO = 4; MB_YESNOCANCEL = 5; MB_ICONQUESTION = $10; MB_WARNING = $20; MB_INFORMATION = $30;
  MB_ERROR = $40; MB_MOVEABLE = $4000;
  MBID_CANCEL = 2; MBID_YES = 6; MBID_NO = 7;
  KC_VIRTUALKEY = 2; KC_KEYUP = $40;
  VK_NEWLINE = $08; VK_ESC = $0F; VK_ENTER = $1E;
  CLR_WHITE = -2; CLR_BLACK = -1; CLR_BLUE = 1; CLR_RED = 2; CLR_GREEN = 4; CLR_DARKGRAY = 8; CLR_DARKBLUE = 9;
  CLR_DARKGREEN = 12; CLR_DARKCYAN = 13; CLR_PALEGRAY = 15;
  EXEC_SYNC = 0; EXEC_ASYNCRESULT = 2;
  DCWA_PROCESS = 0; DCWW_NOWAIT = 1; ERROR_CHILD_NOT_COMPLETE = 129;
  { commandes (menus et boutons) }
  idFile = 100; idInstall = 101; idAll = 102; idExplore = 103; idExit = 104; idUninstall = 105;
  idServer = 110; idSite = 111; idStart = 112; idStop = 113; idReload = 114; idBrowse = 115; idConsole = 116;
  idBrowseAdmin = 117;
  idDb = 120; idSetup = 121; idBackup = 122; idOpenLog = 123; idRestore = 124; idSqlDev = 125; idStats = 126;
  idSrvLog = 127;
  idHelpM = 130; idAbout = 131; idHelp = 132; idArch = 133;
  idRefresh = 140;
  { boites de dialogue }
  ID_OK = 1; ID_CANCEL = 2; ID_E1 = 21; ID_E2 = 22; ID_E3 = 23; ID_E4 = 24; ID_E5 = 25; ID_LIST = 26; ID_DEMO = 27;
  { etapes des travaux de fond }
  stNone = 0; stChild = 1; stExtract = 2; stWaitDown = 3; stBackup = 4; stShowLog = 5; stMsg = 6; stRestore = 7;
  stDelete = 8; stStats = 9;
  MaxSteps = 12;
  ChH = 16; HdrH = 34; RowH = 18; BtnH = 26; LogH = 96;
  DefPort = 8082;
  SiteName = 'JURON';
  AppTitle = 'JURON Administration';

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
Function WinFillRect(Hps, P, C : LongInt) : LongInt; External 'PMWIN';
Function WinDrawText(Hps, Cch, P, PR, Fg, Bg, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinInvalidateRect(H, P, Inc : LongInt) : LongInt; External 'PMWIN';
Function WinQueryWindowRect(H, P : LongInt) : LongInt; External 'PMWIN';
Function WinSetWindowPos(H, HB, X, Y, Cx, Cy, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinSetWindowText(H, P : LongInt) : LongInt; External 'PMWIN';
Function WinQueryWindowText(H, Cch, P : LongInt) : LongInt; External 'PMWIN';
Function WinMessageBox(HPar, HOwn, PText, PCap, Id, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinSendMsg(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinPostMsg(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinCreateMenu(HPar, P : LongInt) : LongInt; External 'PMWIN';
Function WinQuerySysValue(HD, Ix : LongInt) : LongInt; External 'PMWIN';
Function WinSetFocus(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinSetActiveWindow(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinEnableWindow(H, En : LongInt) : LongInt; External 'PMWIN';
Function WinCalcFrameRect(H, P, FClient : LongInt) : LongInt; External 'PMWIN';
Function WinSetPresParam(H, Id, Cb, P : LongInt) : LongInt; External 'PMWIN';
Function WinStartTimer(Hab, H, Id, Dt : LongInt) : LongInt; External 'PMWIN';
Function DosOpen(PName, PHf, PAct, Cb, Attr, Fl, Mode, PEa : LongInt) : LongInt; External 'DOSCALLS';
Function DosRead(H, B, Cb, PA : LongInt) : LongInt; External 'DOSCALLS';
Function DosWrite(H, B, Cb, PA : LongInt) : LongInt; External 'DOSCALLS';
Function DosClose(H : LongInt) : LongInt; External 'DOSCALLS';
Function DosDelete(PName : LongInt) : LongInt; External 'DOSCALLS';
Function DosCreateDir(PName, PEa : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryPathInfo(PName, Level, PInfo, Cb : LongInt) : LongInt; External 'DOSCALLS';
Function DosFindFirst(PSpec, PHDir, Attr, PBuf, CbBuf, PCount, Level : LongInt) : LongInt; External 'DOSCALLS';
Function DosFindNext(HDir, PBuf, CbBuf, PCount : LongInt) : LongInt; External 'DOSCALLS';
Function DosFindClose(HDir : LongInt) : LongInt; External 'DOSCALLS';
Function DosGetDateTime(P : LongInt) : LongInt; External 'DOSCALLS';
Function DosExecPgm(PObj, CbObj, Flags, PArg, PEnv, PRes, PName : LongInt) : LongInt; External 'DOSCALLS';
Function DosWaitChild(Action, Option, PRes, PPid, Pid : LongInt) : LongInt; External 'DOSCALLS';
Function DosGetNamedSharedMem(PPb, PName, Fl : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryFSAttach(PDev, Ordinal, Level, PBuf, PCb : LongInt) : LongInt; External 'DOSCALLS';
Function KTaskCtl(Op, P1, P2, P3 : LongInt) : LongInt; External 'DOSCALLS' Name 'KrnTaskCtl';
Function GpiCreateLogColorTable(Hps, Opt, Fmt, St, N, P : LongInt) : LongInt; External 'PMGPI';
Function GpiSetColor(Hps, C : LongInt) : LongInt; External 'PMGPI';
Function GpiMove(Hps, P : LongInt) : LongInt; External 'PMGPI';
Function GpiLine(Hps, P : LongInt) : LongInt; External 'PMGPI';
Function GpiBox(Hps, Fl, P, H, V : LongInt) : LongInt; External 'PMGPI';
Function GpiCharStringAt(Hps, PPt, N, P : LongInt) : LongInt; External 'PMGPI';
Function DosDeleteDir(PName : LongInt) : LongInt; External 'DOSCALLS';

Var
  Hab, Hmq, Frame, Client, MenuHw, LogHw, Dummy : LongInt;
  NameZ, NameZ2, TxtBuf : Array[0..511] Of Byte;
  MenuT : Array[0..2047] Of Byte;
  MenuLen : LongInt;
  Qmsg : Array[0..7] Of LongInt;
  CliW, CliH : LongInt;
  Btn : Array[0..6] Of LongInt;
  CliMode : Boolean;
  { installation }
  Inst, PakPath, WebExe, CfgFile : String;
  Port : LongInt;
  Installed, DbReady, SiteOk, Alive : Boolean;
  SrvPid, SrvReq, SrvPsp : LongInt;
  LastSrvKey : LongInt;          { etat du serveur deja affiche (minuterie) }
  ShmP : LongInt;
  NDb : LongInt;
  { statistiques (LOG\STATS.TXT, ecrit par STATS.PSP) }
  StTitle, StLine1, StLine2, StLine3 : String;
  StOk : Boolean;
  StBuf : Array[0..4095] Of Byte;
  StLen : LongInt;
  { travaux de fond : une file d'etapes }
  StKind : Array[0..MaxSteps - 1] Of LongInt;
  StArg : Array[0..MaxSteps - 1] Of String;
  StLbl : Array[0..MaxSteps - 1] Of String;
  NSt, CurSt : LongInt;
  Busy : Boolean;
  ChildPid, ChildT0 : LongInt;
  ProgPos, ProgMax : LongInt;
  ProgLbl : String;
  Tick : LongInt;
  { extraction }
  PakH, PakSize, PakRead, BufLen, BufPos, OutH, OutLeft, NFiles, NKept : LongInt;
  PakOpen : Boolean;
  RdBuf : Array[0..32767] Of Byte;
  { copie de fichiers (sauvegarde : DB -> BACKUP\x ; restauration : BACKUP\x -> DB) }
  BkSrc, BkDir : String;
  BkN, BkI, BkInH, BkOutH : LongInt;
  BkName : Array[0..255] Of String[40];
  BkWasAlive : Boolean;
  RestoreName : String;
  FindBuf : Array[0..4095] Of Byte;
  { desinstallation : garder la base et les sauvegardes }
  KeepDb : Boolean;
  { boites de dialogue }
  DlgEnd, DlgFr, DlgCl, DlgE1, DlgE2, DlgE3, DlgE4, DlgE5, DlgLst : LongInt;
  SetupLogin, SetupPass, SetupEmail, SetupTitle : String;
  SetupDemo : Boolean;           { creer le projet de demonstration DEMO }
  DlgChk : LongInt;
  DlgPaint : LongInt;            { dessin de la boite : 2 architecture ; 3 aide }
  DlgW, DlgH : LongInt;
  HelpTopic : LongInt;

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

Function Lo16(V : LongInt) : LongInt;
Begin
  Lo16 := V And $FFFF;
End;

Function Hi16(V : LongInt) : LongInt;
Begin
  Hi16 := (V Shr 16) And $FFFF;
End;

Function MaxL(A, B : LongInt) : LongInt;
Begin
  If A > B Then MaxL := A Else MaxL := B;
End;

Function MinL(A, B : LongInt) : LongInt;
Begin
  If A < B Then MinL := A Else MinL := B;
End;

Function UpStr(S : String) : String;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do
    If (S[K] >= 'a') And (S[K] <= 'z') Then S[K] := Chr(Ord(S[K]) - 32);
  UpStr := S;
End;

Function Trim(S : String) : String;
Begin
  While (S <> '') And (S[1] <= ' ') Do Delete(S, 1, 1);
  While (S <> '') And (S[Length(S)] <= ' ') Do Delete(S, Length(S), 1);
  Trim := S;
End;

Function IStr(N : LongInt) : String;
Var S : String;
Begin
  Str(N, S);
  IStr := S;
End;

Function SVal(S : String) : LongInt;
Var V, C : LongInt;
Begin
  Val(Trim(S), V, C);
  If C <> 0 Then V := 0;
  SVal := V;
End;

Function Pad2(N : LongInt) : String;
Begin
  If N < 10 Then Pad2 := '0' + IStr(N) Else Pad2 := IStr(N);
End;

Function DirOf(S : String) : String;
Var K : LongInt;
Begin
  K := Length(S);
  While (K > 0) And (S[K] <> '\') Do Dec(K);
  DirOf := Copy(S, 1, K);
End;

{ heure et date : B[0] heures, B[1] minutes, B[4] jour, B[5] mois, B[6..7] annee }
Function Stamp(Long : Boolean) : String;
Var B : Array[0..11] Of Byte;
Begin
  Dummy := DosGetDateTime(LongInt(@B));
  If Long Then Stamp := IStr(B[6] Or (B[7] Shl 8)) + Pad2(B[5]) + Pad2(B[4]) + '-' + Pad2(B[0]) + Pad2(B[1])
  Else Stamp := Pad2(B[0]) + ':' + Pad2(B[1]) + ':' + Pad2(B[2]);
End;

{ --------------------------------------------------------- fichiers }

Function FStat(Name : String; Var Size : LongInt; Var IsDir : Boolean) : Boolean;
Var B : Array[0..63] Of Byte;
Begin
  FStat := False;
  While (Length(Name) > 3) And (Name[Length(Name)] = '\') Do Delete(Name, Length(Name), 1);
  If DosQueryPathInfo(Z(Name), 1, LongInt(@B), 24) <> 0 Then Exit;
  Size := B[12] + B[13] * 256 + B[14] * 65536 + B[15] * 16777216;
  IsDir := (B[20] And $10) <> 0;
  FStat := True;
End;

Function FExists(Name : String) : Boolean;
Var Sz : LongInt; Dr : Boolean;
Begin
  FExists := FStat(Name, Sz, Dr);
End;

Function FSize(Name : String) : LongInt;
Var Sz : LongInt; Dr : Boolean;
Begin
  If FStat(Name, Sz, Dr) Then FSize := Sz Else FSize := -1;
End;

Function FOpenRead(Name : String; Var H : LongInt) : Boolean;
Var A : LongInt;
Begin
  H := 0; A := 0;
  FOpenRead := DosOpen(Z(Name), LongInt(@H), LongInt(@A), 0, 0, 1, $40, 0) = 0;
End;

Function FCreate(Name : String; Var H : LongInt) : Boolean;
Var A : LongInt;
Begin
  H := 0; A := 0;
  FCreate := DosOpen(Z(Name), LongInt(@H), LongInt(@A), 0, 0, $12, $41, 0) = 0;
End;

Function FWrite(H, P, N : LongInt) : Boolean;
Var W : LongInt;
Begin
  W := 0;
  FWrite := (DosWrite(H, P, N, LongInt(@W)) = 0) And (W = N);
End;

Procedure MkDir_(Name : String);
Begin
  Dummy := DosCreateDir(Z(Name), 0);
End;

{ un fichier peut-il etre cree dans le dossier ? }
Function CanWrite(Dir : String) : Boolean;
Var H : LongInt;
Begin
  MkDir_(Dir);
  CanWrite := False;
  If FCreate(Dir + '\JURADMIN.TMP', H) Then
  Begin
    Dummy := DosClose(H);
    Dummy := DosDelete(Z(Dir + '\JURADMIN.TMP'));
    CanWrite := True;
  End;
End;

{ lire un petit fichier texte (journal, configuration) dans RdBuf, suivi
  d'un 0 ; rend sa longueur (-1 : absent) }
Function ReadText(Name : String; Max : LongInt) : LongInt;
Var H, N : LongInt;
Begin
  ReadText := -1;
  If Not FOpenRead(Name, H) Then Exit;
  N := 0;
  Dummy := DosRead(H, LongInt(@RdBuf), MinL(Max, SizeOf(RdBuf) - 1), LongInt(@N));
  Dummy := DosClose(H);
  If N < 0 Then N := 0;
  RdBuf[N] := 0;
  ReadText := N;
End;

Function FindExe(Nm : String) : String;
Var S : String;
Begin
  FindExe := '';
  If FExists('C:\' + Nm) Then FindExe := 'C:\' + Nm
  Else
  Begin
    S := DirOf(ParamStr(0));
    If (S <> '') And FExists(S + Nm) Then FindExe := S + Nm;
  End;
End;

{ ------------------------------------------------------ messages }

Procedure Log(S : String);
Var N : LongInt;
Begin
  If CliMode Then
  Begin
    WriteLn(S);
    Exit;
  End;
  If LogHw = 0 Then Exit;
  N := WinSendMsg(LogHw, LM_QUERYITEMCOUNT, 0, 0);
  If N > 200 Then Dummy := WinSendMsg(LogHw, LM_DELETEITEM, 0, 0);
  Dummy := WinSendMsg(LogHw, LM_INSERTITEM, LIT_END, Z(Stamp(False) + '  ' + S));
  N := WinSendMsg(LogHw, LM_QUERYITEMCOUNT, 0, 0);
  Dummy := WinSendMsg(LogHw, LM_SETTOPINDEX, MaxL(0, N - 6), 0);
End;

Function MsgBox(T : String; Fl : LongInt) : LongInt;
Var I : LongInt;
Begin
  If CliMode Then
  Begin
    WriteLn(T);
    MsgBox := MBID_YES;
    Exit;
  End;
  For I := 1 To Length(T) Do If T[I] = '|' Then T[I] := Chr(10);
  MsgBox := WinMessageBox(HWND_DESKTOP, Frame, Z(T), Z2(AppTitle), 0, Fl Or MB_MOVEABLE);
End;

Procedure Redraw;
Begin
  If Not CliMode Then Dummy := WinInvalidateRect(Client, 0, 0);
End;


{ caractere UTF-8 a deux octets (C3 xx) -> page de codes 850 }
Function Cp850(B : LongInt) : Char;
Begin
  Case B Of
    $A0 : Cp850 := #133; $A2 : Cp850 := #131; $A7 : Cp850 := #135; $A8 : Cp850 := #138; $A9 : Cp850 := #130;
    $AA : Cp850 := #136; $AB : Cp850 := #137; $AE : Cp850 := #140; $AF : Cp850 := #139; $B4 : Cp850 := #147;
    $B6 : Cp850 := #148; $B9 : Cp850 := #151; $BB : Cp850 := #150; $BC : Cp850 := #129; $89 : Cp850 := #144;
    $80 : Cp850 := #183; $87 : Cp850 := #128; $88 : Cp850 := #212; $94 : Cp850 := #226;
  Else
    Cp850 := '?';
  End;
End;

{ caractere UTF-8 a l'octet K (de N) du tampon P -> page de codes 850 ;
  Used : octets lus. Les pages PSP de JURON ecrivent en UTF-8 (guillemets
  francais, tirets, apostrophes typographiques...) }
Function U8(P, K, N : LongInt; Var Used : LongInt) : String;
Var B, C : LongInt;
Begin
  B := RdB(P + K); Used := 1; U8 := '';
  If B < 128 Then
  Begin
    If B >= 32 Then U8 := Chr(B) Else If B = 9 Then U8 := ' ';
    Exit;
  End;
  If (B = $C3) And (K + 1 < N) Then
  Begin
    U8 := Cp850(RdB(P + K + 1)); Used := 2;
    Exit;
  End;
  If (B = $C2) And (K + 1 < N) Then
  Begin
    C := RdB(P + K + 1); Used := 2;
    Case C Of
      $A0 : U8 := ' '; $AB : U8 := #174; $BB : U8 := #175; $B0 : U8 := #248; $A9 : U8 := #184; $B7 : U8 := #250;
    Else
      U8 := '?';
    End;
    Exit;
  End;
  If (B = $E2) And (K + 2 < N) Then
  Begin
    C := RdB(P + K + 2); Used := 3; U8 := '?';
    If RdB(P + K + 1) = $80 Then
      Case C Of
        $93, $94 : U8 := '-'; $98, $99 : U8 := ''''; $9C, $9D : U8 := '"'; $A6 : U8 := '...'; $AF : U8 := ' ';
      End;
    Exit;
  End;
  If B >= $F0 Then Used := 4 Else If B >= $E0 Then Used := 3 Else If B >= $C0 Then Used := 2;
  If K + Used > N Then Used := N - K;
  U8 := '?';
End;


{ -------------------------------------------------------- etat }

{ systeme de fichiers d'une unite ('C:') : HPFS, FAT, CDFS... }
Function DriveFs(D : String) : String;
Var B : Array[0..63] Of Byte; Cb, K : LongInt; S : String;
Begin
  DriveFs := '';
  Cb := SizeOf(B);
  If DosQueryFSAttach(Z(D), 0, 1, LongInt(@B), LongInt(@Cb)) <> 0 Then Exit;
  S := '';
  K := 11;
  While (K < 40) And (B[K] <> 0) Do
  Begin
    S := S + Chr(B[K]);
    Inc(K);
  End;
  DriveFs := S;
End;

{ dossier d'installation : celui qui existe deja, sinon C: ; depuis le
  CD-ROM d'OS2-Zero (C: en CDFS, avec une petite couche en memoire de 128
  fichiers), le disque virtuel D: }
Procedure PickInst;
Var LiveCd : Boolean;
Begin
  LiveCd := DriveFs('C:') = 'CDFS';
  If FExists('C:\SERVER\JURON\UNIT\DB\JRDB.PAS') Then Inst := 'C:\SERVER\JURON'
  Else If FExists('D:\SERVER\JURON\UNIT\DB\JRDB.PAS') Then Inst := 'D:\SERVER\JURON'
  Else If (Not LiveCd) And CanWrite('C:\SERVER') Then Inst := 'C:\SERVER\JURON'
  Else Inst := 'D:\SERVER\JURON';
  PakPath := DirOf(ParamStr(0)) + 'JURON.PAK';
  If (Pos(':', PakPath) = 0) Or Not FExists(PakPath) Then PakPath := 'C:\JURON.PAK';
  WebExe := FindExe('WEBSRV.EXE');
  { la configuration du Serveur Web (C:\WWW, ou D:\WWW depuis le CD-ROM) }
  { (celle qu'il a pu ecrire : C:\WWW d'abord, comme WEBSRV) }
  If FExists('D:\WWW\WEBSRV.CFG') And Not FExists('C:\WWW\WEBSRV.CFG') Then CfgFile := 'D:\WWW\WEBSRV.CFG'
  Else CfgFile := 'C:\WWW\WEBSRV.CFG';
End;

{ le site JURON dans WEBSRV.CFG : port de sa premiere liaison }
Function SitePort : LongInt;
Var L : String; K, P, Q, R, N : LongInt; InSite : Boolean; C : Char;
Begin
  SitePort := 0;
  N := ReadText(CfgFile, SizeOf(RdBuf));
  If N < 0 Then Exit;
  InSite := False; L := '';
  R := 0;
  For K := 0 To N Do
  Begin
    C := Chr(RdBuf[K]);
    If (C = #13) Or (C = #10) Or (K = N) Then
    Begin
      L := Trim(L);
      If (L <> '') And (L[1] = '[') Then InSite := False
      Else If UpStr(L) = UpStr('Nom=' + SiteName) Then InSite := True
      Else If InSite And (UpStr(Copy(L, 1, 8)) = 'LIAISON=') And (R = 0) Then
      Begin
        { Liaison=http,*,8080, }
        P := Pos(',', L);
        L := Copy(L, P + 1, 255);
        Q := Pos(',', L);
        L := Copy(L, Q + 1, 255);
        Q := Pos(',', L);
        If Q > 0 Then L := Copy(L, 1, Q - 1);
        R := SVal(L);
      End;
      L := '';
    End
    Else If Length(L) < 250 Then L := L + C;
  End;
  SitePort := R;
End;

{ le Serveur Web : memoire partagee \SHAREMEM\WEBSRV (Magic, Pid,
  Running, StartTime, Heart, Requests, ..., PspRuns) }
Procedure QueryServer;
Begin
  Alive := False;
  If ShmP = 0 Then
    If DosGetNamedSharedMem(LongInt(@ShmP), Z('\SHAREMEM\WEBSRV'), $13) <> 0 Then ShmP := 0;
  If ShmP = 0 Then Exit;
  If (RdL(ShmP) <> $53424557) Or (RdL(ShmP + 8) = 0) Then Exit;
  SrvPid := RdL(ShmP + 4);
  If KTaskCtl(3, SrvPid, 0, 0) <> 1 Then Exit;
  Alive := True;
  SrvReq := RdL(ShmP + 20);
  SrvPsp := RdL(ShmP + 44);
End;

{ fichiers Btrieve de DB (.DAT et dictionnaire .DDF) }
Procedure CountDb;
Var H, N, Rc, Off, K, L : LongInt; E : String;
Begin
  NDb := 0;
  H := -1; N := 1;
  Rc := DosFindFirst(Z(Inst + '\DB\*.*'), LongInt(@H), $07, LongInt(@FindBuf), SizeOf(FindBuf), LongInt(@N), 1);
  While (Rc = 0) And (N > 0) Do
  Begin
    Off := 0;
    While N > 0 Do
    Begin
      E := '';
      L := RdB(LongInt(@FindBuf) + Off + 28);
      If L > 4 Then
        For K := L - 4 To L - 1 Do E := E + UpCase(Chr(RdB(LongInt(@FindBuf) + Off + 29 + K)));
      If ((RdB(LongInt(@FindBuf) + Off + 24) And $10) = 0) And ((E = '.DAT') Or (E = '.DDF')) Then Inc(NDb);
      Dec(N);
      K := RdB(LongInt(@FindBuf) + Off) Or (RdB(LongInt(@FindBuf) + Off + 1) Shl 8);
      If K = 0 Then N := 0 Else Off := Off + K;
    End;
    N := 1;
    Rc := DosFindNext(H, LongInt(@FindBuf), SizeOf(FindBuf), LongInt(@N));
  End;
  If H <> -1 Then Dummy := DosFindClose(H);
End;

Procedure LoadPort;
Var L : String; K : LongInt;
Begin
  Port := SitePort;
  SiteOk := Port > 0;
  If Port > 0 Then Exit;
  Port := DefPort;
  If ReadText(Inst + '\CONFIG\JURADMIN.CFG', 200) > 0 Then
  Begin
    L := '';
    For K := 0 To 199 Do
    Begin
      If (RdBuf[K] = 0) Or (RdBuf[K] = 13) Or (RdBuf[K] = 10) Then Break;
      L := L + Chr(RdBuf[K]);
    End;
    If UpStr(Copy(L, 1, 5)) = 'PORT=' Then Port := SVal(Copy(L, 6, 10));
    If (Port <= 0) Or (Port > 65535) Then Port := DefPort;
  End;
End;

Procedure SavePort;
Var H : LongInt; S : String;
Begin
  MkDir_(Inst + '\CONFIG');
  If FCreate(Inst + '\CONFIG\JURADMIN.CFG', H) Then
  Begin
    S := 'Port=' + IStr(Port) + #13#10;
    Dummy := Ord(FWrite(H, LongInt(@S[1]), Length(S)));
    Dummy := DosClose(H);
  End;
End;

{ chiffres du site : LOG\STATS.TXT (cle=valeur, en UTF-8), ecrit par
  WEBSRV /PSPOUT ... WEB\ADMIN\STATS.PSP }
Function StatVal(Key : String) : String;
Var K, Used : LongInt; L, T : String;
Begin
  StatVal := '';
  L := ''; K := 0;
  While K <= StLen Do
    If (K = StLen) Or (StBuf[K] = 13) Or (StBuf[K] = 10) Then
    Begin
      If Copy(L, 1, Length(Key) + 1) = Key + '=' Then
      Begin
        StatVal := Copy(L, Length(Key) + 2, 200);
        Exit;
      End;
      L := '';
      Inc(K);
    End
    Else
    Begin
      T := U8(LongInt(@StBuf), K, StLen, Used);
      If Length(L) + Length(T) <= 200 Then L := L + T;
      K := K + Used;
    End;
End;

Procedure LoadStats;
Var A, P, C, Q, U : String; H : LongInt;
Begin
  { son propre tampon : RdBuf peut servir a une extraction en cours }
  StLen := 0;
  If DbReady And FOpenRead(Inst + '\LOG\STATS.TXT', H) Then
  Begin
    Dummy := DosRead(H, LongInt(@StBuf), SizeOf(StBuf), LongInt(@StLen));
    Dummy := DosClose(H);
    If StLen < 0 Then StLen := 0;
  End;
  StOk := StatVal('installe') = '1';
  StTitle := ''; StLine1 := ''; StLine2 := ''; StLine3 := '';
  If Not StOk Then Exit;
  StTitle := StatVal('titre');
  A := StatVal('projets'); P := StatVal('tickets'); C := StatVal('commentaires'); Q := StatVal('ouverts');
  U := StatVal('utilisateurs');
  StLine1 := A + ' projet(s), ' + P + ' tickets, ' + Q + ' ouverts, ' + StatVal('termines') + ' termin'#130's';
  StLine2 := StatVal('epopees') + ' '#130'pop'#130'e(s), ' + StatVal('soustaches') + ' sous-t'#131'ches, ' + C + ' commentaires';
  StLine3 := StatVal('sprintsactifs') + ' sprint(s) actif(s), ' + StatVal('sprintsprevus') + ' pr'#130'vu(s), ' + U +
             ' utilisateur(s)';
End;

Procedure Refresh;
Begin
  Installed := FExists(Inst + '\UNIT\DB\JRDB.PAS');
  DbReady := FExists(Inst + '\DB\OPTIONS.DAT');
  If DbReady Then CountDb Else NDb := 0;
  LoadStats;
  LoadPort;
  QueryServer;
  Redraw;
End;

Function SiteUrl : String;
Begin
  If Port = 80 Then SiteUrl := 'http://localhost/' Else SiteUrl := 'http://localhost:' + IStr(Port) + '/';
End;

Function AdminUrl : String;
Begin
  AdminUrl := SiteUrl + 'ADMIN/USERS.PSP';
End;


{ ------------------------------------------------- travaux de fond }

Procedure AddStep(Kind : LongInt; Arg, Lbl : String);
Begin
  If NSt >= MaxSteps Then Exit;
  StKind[NSt] := Kind; StArg[NSt] := Arg; StLbl[NSt] := Lbl;
  Inc(NSt);
End;

Procedure ButtonsOn(On_ : Boolean);
Var K : LongInt;
Begin
  If CliMode Then Exit;
  For K := 0 To 6 Do If Btn[K] <> 0 Then Dummy := WinEnableWindow(Btn[K], Ord(On_));
End;

Procedure JobEnd(Msg : String);
Begin
  If Msg <> '' Then Log(Msg);
  NSt := 0; CurSt := 0; Busy := False; ChildPid := 0;
  ProgLbl := ''; ProgMax := 0; ProgPos := 0;
  If PakOpen Then
  Begin
    Dummy := DosClose(PakH);
    PakOpen := False;
  End;
  If OutH <> 0 Then
  Begin
    Dummy := DosClose(OutH);
    OutH := 0;
  End;
  If BkInH <> 0 Then Dummy := DosClose(BkInH);
  If BkOutH <> 0 Then Dummy := DosClose(BkOutH);
  BkInH := 0; BkOutH := 0;
  ButtonsOn(True);
  Refresh;
End;

Procedure JobStart;
Begin
  If NSt = 0 Then Exit;
  Busy := True; CurSt := -1; ChildPid := 0;
  ButtonsOn(False);
End;

{ lancer un programme : asynchrone (fenetre) ou synchrone (ligne de commande) ;
  rend le PID (asynchrone), le code de sortie + 1 (synchrone) ou 0 }
Function Spawn(Exe, Arg : String; Var Code : LongInt) : LongInt;
Var Args : Array[0..599] Of Byte; Res : Array[0..1] Of LongInt; Fail : Array[0..259] Of Byte; P, K, Fl : LongInt;
Begin
  P := 0;
  For K := 1 To Length(Exe) Do
  Begin
    Args[P] := Ord(Exe[K]); Inc(P);
  End;
  Args[P] := 0; Inc(P);
  For K := 1 To Length(Arg) Do
  Begin
    Args[P] := Ord(Arg[K]); Inc(P);
  End;
  Args[P] := 0; Args[P + 1] := 0;
  If CliMode Then Fl := EXEC_SYNC Else Fl := EXEC_ASYNCRESULT;
  Res[0] := 0; Res[1] := 0; Code := 0;
  If DosExecPgm(LongInt(@Fail), 260, Fl, LongInt(@Args), 0, LongInt(@Res), Z(Exe)) <> 0 Then
  Begin
    Spawn := 0;
    Exit;
  End;
  If CliMode Then
  Begin
    Code := Res[1];
    Spawn := 1;
  End
  Else Spawn := Res[0];
End;

{ message selon le code de sortie de WEBSRV /SITE }
Function SiteErr(Code : LongInt) : String;
Begin
  Case Code Of
    0 : SiteErr := '';
    2 : SiteErr := 'Le port ' + IStr(Port) + ' est d'#130'j'#133' pris par un autre site du Serveur Web.';
    3 : SiteErr := 'WEBSRV.CFG n''a pas pu '#136'tre enregistr'#130'.';
    4 : SiteErr := 'Le Serveur Web a d'#130'j'#133' le nombre maximal de sites.';
  Else
    SiteErr := 'Configuration du site refus'#130'e (code ' + IStr(Code) + ').';
  End;
End;

{ fin d'un programme : verifier son resultat ; False arrete la file }
Function ChildDone(Code : LongInt) : Boolean;
Var A : String;
Begin
  ChildDone := True;
  A := UpStr(Copy(StArg[CurSt], 1, 6));
  If (A = '/SITE ') And (Code <> 0) Then
  Begin
    Dummy := MsgBox(SiteErr(Code), MB_OK Or MB_WARNING);
    ChildDone := False;
  End;
End;

{ --- extraction de JURON.PAK : 'UPAK' version, puis D/F/E --- }

Function PakFill : Boolean;
Begin
  BufPos := 0; BufLen := 0;
  Dummy := DosRead(PakH, LongInt(@RdBuf), SizeOf(RdBuf), LongInt(@BufLen));
  PakRead := PakRead + BufLen;
  PakFill := BufLen > 0;
End;

Function PakByte(Var B : LongInt) : Boolean;
Begin
  PakByte := True;
  If BufPos >= BufLen Then
    If Not PakFill Then
    Begin
      PakByte := False;
      Exit;
    End;
  B := RdBuf[BufPos];
  Inc(BufPos);
End;

Function PakOpenFile(Var Err : String) : Boolean;
Var B, K : LongInt; S : String;
Begin
  PakOpenFile := False;
  Err := '';
  PakSize := FSize(PakPath);
  If (PakSize <= 0) Or Not FOpenRead(PakPath, PakH) Then
  Begin
    Err := 'Archive introuvable : ' + PakPath;
    Exit;
  End;
  PakOpen := True; PakRead := 0; BufLen := 0; BufPos := 0; OutH := 0; OutLeft := 0; NFiles := 0;
  S := '';
  For K := 1 To 5 Do
    If PakByte(B) Then S := S + Chr(B);
  If Copy(S, 1, 4) <> 'UPAK' Then
  Begin
    Err := 'Archive invalide : ' + PakPath;
    Exit;
  End;
  { la racine : C:\SERVER puis C:\SERVER\JURON }
  MkDir_(DirOf(Inst));
  MkDir_(Inst);
  If Not CanWrite(Inst) Then
  Begin
    Err := 'Le dossier ' + Inst + ' n''est pas accessible en '#130'criture.';
    Exit;
  End;
  PakOpenFile := True;
End;

{ avancer l'extraction d'au plus Budget octets ; False a la fin (Err : erreur) }
Function PakStep(Budget : LongInt; Var Err : String) : Boolean;
Var Kind, L, B, K, N : LongInt; Nm : String;
Begin
  PakStep := True;
  Err := '';
  While Budget > 0 Do
  Begin
    If OutH <> 0 Then
    Begin
      { contenu d'un fichier : directement depuis le tampon }
      If BufPos >= BufLen Then
        If Not PakFill Then
        Begin
          Err := 'Archive tronqu'#130'e.';
          PakStep := False;
          Exit;
        End;
      N := MinL(OutLeft, BufLen - BufPos);
      If Not FWrite(OutH, LongInt(@RdBuf) + BufPos, N) Then
      Begin
        Err := 'Erreur d'''#130'criture (disque plein ?).';
        PakStep := False;
        Exit;
      End;
      BufPos := BufPos + N; OutLeft := OutLeft - N; Budget := Budget - N;
      If OutLeft = 0 Then
      Begin
        Dummy := DosClose(OutH);
        OutH := 0;
      End;
    End
    Else
    Begin
      If Not PakByte(Kind) Then
      Begin
        Err := 'Archive tronqu'#130'e.';
        PakStep := False;
        Exit;
      End;
      If Kind = Ord('E') Then
      Begin
        PakStep := False;
        Exit;
      End;
      Dummy := Ord(PakByte(L));
      Nm := '';
      For K := 1 To L Do
        If PakByte(B) Then Nm := Nm + Chr(B);
      If Kind = Ord('D') Then MkDir_(Inst + '\' + Nm)
      Else If Kind = Ord('F') Then
      Begin
        N := 0;
        For K := 0 To 3 Do
          If PakByte(B) Then N := N Or (B Shl (8 * K));
        If Not FCreate(Inst + '\' + Nm, OutH) Then
        Begin
          Err := 'Impossible de cr'#130'er ' + Inst + '\' + Nm;
          OutH := 0;
          PakStep := False;
          Exit;
        End;
        OutLeft := N;
        Inc(NFiles);
        If N = 0 Then
        Begin
          Dummy := DosClose(OutH);
          OutH := 0;
        End;
      End;
      Budget := Budget - 64;
    End;
  End;
  ProgPos := PakRead - (BufLen - BufPos);
End;

{ --- dossiers : lecture d'une entree de DosFindFirst (niveau 1) --- }

{ nom de l'entree a l'offset Off de FindBuf ; IsDir : c'est un dossier }
Function FindName(Off : LongInt; Var IsDir : Boolean) : String;
Var K : LongInt; S : String;
Begin
  S := '';
  For K := 0 To RdB(LongInt(@FindBuf) + Off + 28) - 1 Do S := S + Chr(RdB(LongInt(@FindBuf) + Off + 29 + K));
  IsDir := (RdB(LongInt(@FindBuf) + Off + 24) And $10) <> 0;
  FindName := S;
End;

{ fichiers (Dirs = False) ou sous-dossiers (Dirs = True) de Dir dans
  BkName[0..BkN-1], au plus 256 }
Procedure ScanDir(Dir : String; Dirs : Boolean);
Var H, N, Rc, Off, K : LongInt; S : String; IsDir : Boolean;
Begin
  BkN := 0;
  H := -1; N := 1;
  Rc := DosFindFirst(Z(Dir + '\*.*'), LongInt(@H), $17, LongInt(@FindBuf), SizeOf(FindBuf), LongInt(@N), 1);
  While (Rc = 0) And (N > 0) Do
  Begin
    Off := 0;
    While N > 0 Do
    Begin
      S := FindName(Off, IsDir);
      If (IsDir = Dirs) And (S <> '.') And (S <> '..') And (BkN < 256) Then
      Begin
        BkName[BkN] := S;
        Inc(BkN);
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

{ --- copie d'un dossier dans un autre, fichier par fichier (sauvegarde,
  restauration de la base) --- }

Function CopyOpen(Src, Dst : String; Var Err : String) : Boolean;
Begin
  CopyOpen := False;
  Err := '';
  BkI := 0; BkInH := 0; BkOutH := 0;
  BkSrc := Src; BkDir := Dst;
  ScanDir(Src, False);
  If BkN = 0 Then
  Begin
    Err := 'Aucun fichier dans ' + Src + '.';
    Exit;
  End;
  MkDir_(DirOf(Dst));
  MkDir_(Dst);
  If Not CanWrite(Dst) Then
  Begin
    Err := 'Impossible d'''#130'crire dans ' + Dst;
    Exit;
  End;
  ProgMax := BkN; ProgPos := 0;
  CopyOpen := True;
End;

{ copier au plus 32 Ko ; False a la fin }
Function CopyStep(Var Err : String) : Boolean;
Var N : LongInt;
Begin
  CopyStep := True;
  Err := '';
  If BkInH = 0 Then
  Begin
    If BkI >= BkN Then
    Begin
      CopyStep := False;
      Exit;
    End;
    If Not FOpenRead(BkSrc + '\' + BkName[BkI], BkInH) Then BkInH := 0;
    If (BkInH = 0) Or Not FCreate(BkDir + '\' + BkName[BkI], BkOutH) Then
    Begin
      If BkInH <> 0 Then Dummy := DosClose(BkInH);
      BkInH := 0;
      Err := 'Copie impossible : ' + BkName[BkI];
      CopyStep := False;
      Exit;
    End;
  End;
  N := 0;
  Dummy := DosRead(BkInH, LongInt(@RdBuf), SizeOf(RdBuf), LongInt(@N));
  If N > 0 Then
    If Not FWrite(BkOutH, LongInt(@RdBuf), N) Then
    Begin
      Err := 'Erreur d'''#130'criture dans ' + BkDir;
      CopyStep := False;
      Exit;
    End;
  If N < SizeOf(RdBuf) Then
  Begin
    Dummy := DosClose(BkInH); Dummy := DosClose(BkOutH);
    BkInH := 0; BkOutH := 0;
    Inc(BkI);
    ProgPos := BkI;
  End;
End;

{ ajoute une ligne a BACKUP\SAUVEG.TXT (liste lue par Outils > Sauvegarde
  dans l'administration du site) : dossier|date|fichiers|octets|auteur }
Procedure BackupNote(Folder : String);
Var N, H, K, Tot : LongInt; S : String; B : Array[0..11] Of Byte;
Begin
  Tot := 0;
  For K := 0 To BkN - 1 Do Tot := Tot + MaxL(0, FSize(BkDir + '\' + BkName[K]));
  Dummy := DosGetDateTime(LongInt(@B));
  S := Folder + '|' + IStr(B[6] Or (B[7] Shl 8)) + '-' + Pad2(B[5]) + '-' + Pad2(B[4]) + ' ' + Pad2(B[0]) + ':' + Pad2(B[1]) +
       ':' + Pad2(B[2]) + '|' + IStr(BkN) + '|' + IStr(Tot) + '|JURON Administration' + #13#10;
  N := ReadText(Inst + '\BACKUP\SAUVEG.TXT', SizeOf(RdBuf) - 300);
  If N < 0 Then N := 0;
  For K := 1 To Length(S) Do RdBuf[N + K - 1] := Ord(S[K]);
  If FCreate(Inst + '\BACKUP\SAUVEG.TXT', H) Then
  Begin
    Dummy := Ord(FWrite(H, LongInt(@RdBuf), N + Length(S)));
    Dummy := DosClose(H);
  End;
End;

{ --- desinstallation : supprimer un dossier et son contenu --- }

Procedure DelTree(Dir : String);
Var Names : Array[0..63] Of String[40]; Subs : Array[0..31] Of String[40]; NN, NS, K, Pass : LongInt;
Begin
  { fichiers puis sous-dossiers (au plus 64 fichiers par tour : on
    recommence tant qu'il en reste) }
  For Pass := 1 To 16 Do
  Begin
    ScanDir(Dir, False);
    If BkN = 0 Then Break;
    NN := MinL(BkN, 64);
    For K := 0 To NN - 1 Do Names[K] := BkName[K];
    For K := 0 To NN - 1 Do Dummy := DosDelete(Z(Dir + '\' + Names[K]));
  End;
  ScanDir(Dir, True);
  NS := MinL(BkN, 32);
  For K := 0 To NS - 1 Do Subs[K] := BkName[K];
  For K := 0 To NS - 1 Do DelTree(Dir + '\' + Subs[K]);
  Dummy := DosDeleteDir(Z(Dir));
End;

Procedure Uninstall;
Var Tops : Array[0..31] Of String[40]; N, K : LongInt; U : String;
Begin
  If KeepDb Then
  Begin
    { tout sauf DB et BACKUP ; WEB est vide plus bas (JURON n'y a pas de dossier UPLOADS) }
    ScanDir(Inst, True);
    N := MinL(BkN, 32);
    For K := 0 To N - 1 Do Tops[K] := BkName[K];
    For K := 0 To N - 1 Do
    Begin
      U := UpStr(Tops[K]);
      If (U <> 'DB') And (U <> 'BACKUP') And (U <> 'WEB') Then DelTree(Inst + '\' + Tops[K]);
    End;
    { WEB : tout sauf UPLOADS }
    ScanDir(Inst + '\WEB', True);
    N := MinL(BkN, 32);
    For K := 0 To N - 1 Do Tops[K] := BkName[K];
    For K := 0 To N - 1 Do
      If UpStr(Tops[K]) <> 'UPLOADS' Then DelTree(Inst + '\WEB\' + Tops[K]);
    ScanDir(Inst + '\WEB', False);
    N := MinL(BkN, 32);
    For K := 0 To N - 1 Do Tops[K] := BkName[K];
    For K := 0 To N - 1 Do Dummy := DosDelete(Z(Inst + '\WEB\' + Tops[K]));
    ScanDir(Inst, False);
    N := MinL(BkN, 32);
    For K := 0 To N - 1 Do Tops[K] := BkName[K];
    For K := 0 To N - 1 Do Dummy := DosDelete(Z(Inst + '\' + Tops[K]));
    Log('Fichiers de JURON retir'#130's ; base et sauvegardes gard'#130's dans ' + Inst + '.');
  End
  Else
  Begin
    DelTree(Inst);
    If FExists(Inst) Then Log('Le dossier ' + Inst + ' n''a pas pu '#136'tre enti'#138'rement supprim'#130'.')
    Else Log('Dossier ' + Inst + ' supprim'#130'.');
  End;
  Dummy := DosDelete(Z(Inst + '\LOG\STATS.TXT'));
End;

{ montrer les dernieres lignes d'un journal (SETUP.LOG, en UTF-8) }
Procedure ShowLog(Name : String);
Var L, T : String; K, N, Errs, Used : LongInt;
Begin
  N := ReadText(Name, SizeOf(RdBuf));
  If N < 0 Then
  Begin
    Log('Journal introuvable : ' + Name);
    Exit;
  End;
  L := ''; Errs := 0; K := 0;
  While K < N Do
    If (RdBuf[K] = 13) Or (RdBuf[K] = 10) Then
    Begin
      If Trim(L) <> '' Then
      Begin
        Log('  ' + L);
        If Pos('***', L) > 0 Then Inc(Errs);
      End;
      L := '';
      Inc(K);
    End
    Else
    Begin
      T := U8(LongInt(@RdBuf), K, N, Used);
      If Length(L) + Length(T) <= 200 Then L := L + T;
      K := K + Used;
    End;
  If Trim(L) <> '' Then Log('  ' + L);
  If Errs > 0 Then Dummy := MsgBox('L''op'#130'ration a signal'#130' une erreur : voyez le journal (' + Name + ').',
                                   MB_OK Or MB_WARNING);
End;


{ un tic de la minuterie : faire avancer l'etape en cours }
Procedure JobTick;
Var Res : Array[0..1] Of LongInt; Pid, R, Code, T0, K : LongInt; Err, Dst : String; More : Boolean;
Begin
  If Not Busy Then Exit;
  If CurSt >= 0 Then
  Begin
    Case StKind[CurSt] Of
      stChild :
        If ChildPid <> 0 Then
        Begin
          Res[0] := 0; Res[1] := 0; Pid := 0;
          R := DosWaitChild(DCWA_PROCESS, DCWW_NOWAIT, LongInt(@Res), LongInt(@Pid), ChildPid);
          If R = 0 Then
          Begin
            ChildPid := 0;
            If Not ChildDone(Res[1]) Then
            Begin
              JobEnd(StLbl[CurSt] + ' : '#130'chec.');
              Exit;
            End;
          End
          Else If R <> ERROR_CHILD_NOT_COMPLETE Then ChildPid := 0   { plus d'enfant : termine }
          Else
          Begin
            Inc(ProgPos);
            If ProgPos > ProgMax Then ProgPos := 0;
            Redraw;
            Exit;
          End;
        End;
      stExtract :
      Begin
        T0 := 0;
        More := True;
        While More And (T0 < 4) Do
        Begin
          More := PakStep(65536, Err);
          Inc(T0);
        End;
        If Err <> '' Then
        Begin
          Dummy := MsgBox('Installation interrompue : ' + Err, MB_OK Or MB_ERROR);
          JobEnd('Installation interrompue : ' + Err);
          Exit;
        End;
        Redraw;
        If More Then Exit;
        Dummy := DosClose(PakH);
        PakOpen := False;
        Log(IStr(NFiles) + ' fichiers install'#130's dans ' + Inst + '.');
        SavePort;
      End;
      stWaitDown :
      Begin
        QueryServer;
        If Alive And (ProgPos < 100) Then
        Begin
          Inc(ProgPos);
          Exit;
        End;
      End;
      stBackup, stRestore :
      Begin
        For T0 := 1 To 4 Do
        Begin
          More := CopyStep(Err);
          If Not More Then Break;
        End;
        If Err <> '' Then
        Begin
          Dummy := MsgBox('Copie interrompue : ' + Err, MB_OK Or MB_ERROR);
          JobEnd('Copie interrompue : ' + Err);
          Exit;
        End;
        Redraw;
        If More Then Exit;
        If StKind[CurSt] = stBackup Then
        Begin
          BackupNote(Copy(BkDir, Length(Inst) + 9, 40));
          Log('Base sauvegard'#130'e : ' + IStr(BkN) + ' fichiers dans ' + BkDir + '.');
        End
        Else Log('Base restaur'#130'e depuis ' + BkSrc + ' (' + IStr(BkN) + ' fichiers).');
      End;
    End;
  End;
  { etape suivante }
  Inc(CurSt);
  If CurSt >= NSt Then
  Begin
    JobEnd('Termin'#130'.');
    Exit;
  End;
  ProgLbl := StLbl[CurSt]; ProgPos := 0; ProgMax := 0;
  If StLbl[CurSt] <> '' Then Log(StLbl[CurSt] + '...');
  Case StKind[CurSt] Of
    stChild :
    Begin
      If WebExe = '' Then
      Begin
        Dummy := MsgBox('Serveur Web introuvable (WEBSRV.EXE).', MB_OK Or MB_ERROR);
        JobEnd('Serveur Web introuvable.');
        Exit;
      End;
      ProgMax := 40;
      ChildPid := Spawn(WebExe, StArg[CurSt], Code);
      If ChildPid = 0 Then
      Begin
        JobEnd('Impossible de lancer ' + WebExe);
        Exit;
      End;
      If CliMode Then
      Begin
        ChildPid := 0;
        If Not ChildDone(Code) Then JobEnd(StLbl[CurSt] + ' : '#130'chec.');
      End;
    End;
    stExtract :
      If Not PakOpenFile(Err) Then
      Begin
        Dummy := MsgBox(Err, MB_OK Or MB_ERROR);
        JobEnd(Err);
        Exit;
      End
      Else ProgMax := PakSize;
    stWaitDown : ProgMax := 100;
    stBackup :
    Begin
      { jamais par-dessus une sauvegarde existante (meme minute, ou celle
        que l'on va restaurer) }
      Dst := Inst + '\BACKUP\' + Stamp(True);
      K := 2;
      While FExists(Dst + '\OPTIONS.DAT') And (K < 10) Do
      Begin
        Dst := Inst + '\BACKUP\' + Stamp(True) + '-' + IStr(K);
        Inc(K);
      End;
      If Not CopyOpen(Inst + '\DB', Dst, Err) Then
      Begin
        Dummy := MsgBox(Err, MB_OK Or MB_WARNING);
        JobEnd(Err);
        Exit;
      End;
    End;
    stRestore :
      If Not CopyOpen(Inst + '\BACKUP\' + StArg[CurSt], Inst + '\DB', Err) Then
      Begin
        Dummy := MsgBox(Err, MB_OK Or MB_WARNING);
        JobEnd(Err);
        Exit;
      End;
    stDelete : Uninstall;
    stStats :
    Begin
      LoadStats;
      If StOk Then
      Begin
        Log('  ' + StLine1);
        Log('  ' + StLine2);
        Log('  ' + StLine3);
      End;
    End;
    stShowLog : ShowLog(StArg[CurSt]);
    stMsg : Log(StArg[CurSt]);
  End;
  Redraw;
End;

{ ------------------------------------------- boites de dialogue de PM }

Function DlgOpen(Title : String; W, H : LongInt) : Boolean;
Var Fl, X, Y : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_DLGBORDER;
  DlgCl := 0;
  DlgFr := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('JURDLG'), Z2(Title), 0, 0, 0, LongInt(@DlgCl));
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
  While DlgEnd = 0 Do
    If WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) = 0 Then DlgEnd := ID_CANCEL
    Else Dummy := WinDispatchMsg(Hab, LongInt(@Qmsg));
  DlgRun := DlgEnd;
End;

Procedure DlgClose;
Begin
  Dummy := WinEnableWindow(Frame, 1);
  Dummy := WinSetActiveWindow(HWND_DESKTOP, Frame);
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
  Dummy := WinDestroyWindow(DlgFr);
  DlgFr := 0;
  DlgPaint := 0;
End;

Function Ctl(Cls, Txt : LongInt; Style, X, Y, W, H, Id : LongInt) : LongInt;
Begin
  Ctl := WinCreateWindow(DlgCl, Cls, Txt, Style Or WS_VISIBLE, X, Y, W, H, DlgCl, HWND_TOP, Id, 0, 0);
End;

Procedure Gray(H : LongInt);
Var C : LongInt;
Begin
  C := CLR_PALEGRAY;
  Dummy := WinSetPresParam(H, 4, 4, LongInt(@C));
End;

Procedure Lbl(S : String; X, Y, W : LongInt);
Begin
  Gray(Ctl(WC_STATIC, Z(S), SS_TEXT Or DT_VCENTER, X, Y, W, 20, 10));
End;

Function Edit(X, Y, W, Lim : LongInt; S : String; Secret : Boolean; Id : LongInt) : LongInt;
Var E, St : LongInt;
Begin
  St := WS_TABSTOP Or ES_AUTOSCROLL Or ES_MARGIN;
  If Secret Then St := St Or ES_UNREADABLE;
  E := Ctl(WC_ENTRYFIELD, 0, St, X, Y, W, 20, Id);
  Dummy := WinSendMsg(E, EM_SETTEXTLIMIT, Lim, 0);
  Dummy := WinSetWindowText(E, Z(S));
  Edit := E;
End;

Function CtlText(H : LongInt) : String;
Var N : LongInt; B : Array[0..259] Of Byte; S : String;
Begin
  N := WinQueryWindowText(H, 250, LongInt(@B));
  S := '';
  While (Length(S) < N) And (B[Length(S)] <> 0) Do S := S + Chr(B[Length(S)]);
  CtlText := S;
End;

Procedure OkCancel(W : LongInt);
Begin
  Dummy := Ctl(WC_BUTTON, Z('OK'), WS_TABSTOP Or BS_PUSHBUTTON Or BS_DEFAULT, W - 220, 8, 100, 26, ID_OK);
  Dummy := Ctl(WC_BUTTON, Z('Annuler'), WS_TABSTOP Or BS_PUSHBUTTON, W - 110, 8, 100, 26, ID_CANCEL);
End;

Procedure DlgArt(Hps, W, H : LongInt); Forward;
Procedure DlgControl(Mp1 : LongInt); Forward;

Function DlgProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Hps, Fl, Vk : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  DlgProc := 0;
  Case Msg Of
    WM_PAINT :
    Begin
      Hps := WinBeginPaint(H, 0, 0);
      Dummy := WinQueryWindowRect(H, LongInt(@Rc));
      Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_PALEGRAY);
      If DlgPaint <> 0 Then DlgArt(Hps, Rc[2], Rc[3]);
      Dummy := WinEndPaint(Hps);
    End;
    WM_COMMAND :
      If (Lo16(Mp1) = ID_OK) Or (Lo16(Mp1) = ID_CANCEL) Then DlgEnd := Lo16(Mp1);
    WM_CONTROL :
      If DlgPaint = 3 Then DlgControl(Mp1);
    WM_CHAR :
    Begin
      Fl := Lo16(Mp1); Vk := Hi16(Mp2);
      DlgProc := 1;
      If ((Fl And KC_KEYUP) = 0) And ((Fl And KC_VIRTUALKEY) <> 0) And ((Vk = VK_ENTER) Or (Vk = VK_NEWLINE)) Then
        DlgEnd := ID_OK
      Else If ((Fl And KC_KEYUP) = 0) And ((Fl And KC_VIRTUALKEY) <> 0) And (Vk = VK_ESC) Then DlgEnd := ID_CANCEL
      Else DlgProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
    End;
    WM_CLOSE : DlgEnd := ID_CANCEL;
  Else
    DlgProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;
Const
  HelpN = 10;
  HelpTitle : Array[0..9] Of String[32] = (
    'Premiers pas',
    'Installation',
    'Le site et le port',
    'La base Btrieve',
    'Comptes et r'#147'les',
    'Sauvegarde',
    'Chiffres et journaux',
    'Backlog et sprints',
    'D'#130'sinstaller',
    'Ligne de commande');
  HelpFirst : Array[0..10] Of LongInt = (0, 13, 20, 30, 42, 52, 62, 72, 83, 90, 103);
  HelpLine : Array[0..102] Of String[52] = (
    'Premi'#138're installation : Fichier > Tout',
    'installer. JURON Administration extrait',
    'JURON.PAK, configure le site dans le Serveur Web,',
    'cr'#130'e la base Btrieve, votre compte',
    'd''administrateur et (au choix) le projet DEMO,',
    'puis d'#130'marre le serveur.',
    '',
    'Ensuite : cliquez l''adresse du site (ou Serveur >',
    'Ouvrir le site) et connectez-vous.',
    '',
    'Projets > Cr'#130'er un projet (Scrum ou Kanban),',
    'Param'#138'tres pour ajouter des membres, + Cr'#130'er',
    'pour les tickets, Backlog pour les sprints.',
    'Fichier > Installer ou mettre '#133' jour extrait',
    'JURON.PAK (CD-ROM ou dossier du programme) dans',
    'C:\SERVER\JURON (D:\SERVER\JURON depuis le CD).',
    '',
    'La mise '#133' jour remplace les pages (WEB) et les',
    'unit'#130's (UNIT) ; la base (DB) et les sauvegardes',
    '(BACKUP) sont gard'#130'es.',
    'Serveur > Configurer le site enregistre le site',
    'JURON dans le Serveur Web (WEBSRV.CFG) : racine',
    'WEB, unit'#130's UNIT, port (8082 par d'#130'faut).',
    '',
    'La page d''erreur 404 du site est INDEX.PSP :',
    'elle comprend /browse/DEMO-12 (un ticket) et',
    '/projects/DEMO (le backlog ou le tableau).',
    '',
    'D'#130'marrer, Arr'#136'ter, Relire la configuration',
    'agissent sur WEBSRV.EXE.',
    'Base > Initialiser la base cr'#130'e les tables',
    'Btrieve dans DB : OPTIONS, USERS, PROJECTS,',
    'MEMBERS, ISSUES, TEXTS, COMMENTS, SPRINTS,',
    'HISTORY, LINKS, FILTERS, ACTIVITY (.DAT) et le',
    'dictionnaire (.DDF).',
    '',
    'Le projet DEMO : une '#130'pop'#130'e, des r'#130'cits, des',
    't'#131'ches, une anomalie, deux sous-t'#131'ches et un',
    'sprint pr'#130'vu.',
    '',
    'Recommencer met le sch'#130'ma '#133' jour sans perdre les',
    'projets ni les tickets.',
    'Aucun compte n''est livr'#130' : l''administrateur est',
    'cr'#130#130' '#133' l''installation. Le mot de passe (8',
    'caract'#138'res, une lettre et un chiffre) n''est',
    'gard'#130' que sous forme d''empreinte sal'#130'e.',
    '',
    'R'#147'les : Administrateur (tout), Chef de projet',
    '(sprints, membres, ses projets), Membre (cr'#130'e et',
    'fait avancer les tickets), Lecteur (consulte).',
    'Chacun ne voit que les projets dont il est',
    'membre. Administration > Utilisateurs.',
    'Base > Sauvegarder copie DB dans',
    'BACKUP\AAAAMMJJ-HHMM (le Serveur Web est arr'#136't'#130,
    'pendant la copie puis red'#130'marr'#130').',
    '',
    'Base > Restaurer une sauvegarde : choisissez-la',
    'dans la liste ; la base actuelle est d''abord',
    'sauvegard'#130'e, puis remplac'#130'e.',
    '',
    'Administration > R'#130'glages et outils sait aussi',
    'sauvegarder.',
    'Base > Statistiques compte les projets, les',
    'tickets (ouverts, en cours, termin'#130's), les',
    #130'pop'#130'es, sous-t'#131'ches, commentaires, sprints et',
    'utilisateurs : WEBSRV /PSPOUT ex'#130'cute',
    'WEB\ADMIN\STATS.PSP.',
    '',
    'Base > Journal d''installation montre',
    'LOG\SETUP.LOG ; Journal du Serveur Web,',
    'WEBSRV.LOG. Le journal d''activit'#130' est dans',
    'Administration > R'#130'glages et outils.',
    'Backlog : ordonnez les tickets (fl'#138'ches), cochez-',
    'les et d'#130'placez-les vers un sprint. D'#130'marrer le',
    'sprint (dates, objectif) ouvre son tableau.',
    '',
    'Tableau : A faire, En cours, En revue, Termin'#130' ;',
    'les fl'#138'ches d''une carte suivent le flux. Un',
    'ticket ne se termine pas avant ses sous-t'#131'ches.',
    '',
    'Terminer le sprint reporte les tickets non finis',
    '(backlog, sprint pr'#130'vu ou nouveau sprint) ;',
    'Rapports : avancement, v'#130'locit'#130'.',
    'Fichier > D'#130'sinstaller arr'#136'te le Serveur Web,',
    'retire le site JURON de sa configuration et',
    'supprime les fichiers de JURON.',
    '',
    'R'#130'pondez Oui pour garder la base et les',
    'sauvegardes (une r'#130'installation les retrouve),',
    'Non pour tout supprimer.',
    'JURADMIN /INSTALL [dossier]',
    '',
    'JURADMIN /SITE [port]',
    '',
    'JURADMIN /SETUP admin motdepasse [courriel]',
    '[titre] [/DEMO]',
    '',
    'JURADMIN /BACKUP',
    '',
    'JURADMIN /STATS',
    '',
    'Les m'#136'mes '#130'tapes que les menus, sans fen'#136'tre',
    '(essais, scripts).');

{ port du site : True si accepte }
Function PortDialog : Boolean;
Var W, H, P : LongInt; Done : Boolean;
Begin
  PortDialog := False;
  W := 400; H := 130;
  If Not DlgOpen('Configurer le site JURON', W, H) Then Exit;
  Lbl('Site ' + SiteName + ' du Serveur Web (/browse/CLE-12)', 10, H - 30, W - 20);
  Lbl('Port HTTP :', 10, H - 62, 100);
  DlgE1 := Edit(120, H - 62, 80, 5, IStr(Port), False, ID_E1);
  OkCancel(W);
  Done := False;
  Repeat
    If DlgRun(DlgE1) <> ID_OK Then Done := True
    Else
    Begin
      P := SVal(CtlText(DlgE1));
      If (P <= 0) Or (P > 65535) Then Dummy := MsgBox('Le port doit '#136'tre un nombre de 1 '#133' 65535.', MB_OK Or MB_WARNING)
      Else
      Begin
        Port := P;
        PortDialog := True;
        Done := True;
      End;
    End;
  Until Done;
  DlgClose;
End;

{ regle de JrSec.PasswordRule : 8 caracteres, une lettre et un chiffre }
Function PassOk(P : String; Var Err : String) : Boolean;
Var K : LongInt; L, D : Boolean;
Begin
  L := False; D := False;
  For K := 1 To Length(P) Do
  Begin
    If UpCase(P[K]) In ['A'..'Z'] Then L := True;
    If P[K] In ['0'..'9'] Then D := True;
  End;
  Err := '';
  If Length(P) < 8 Then Err := 'Le mot de passe doit avoir au moins 8 caract'#138'res.'
  Else If Not (L And D) Then Err := 'Le mot de passe doit contenir au moins une lettre et un chiffre.';
  PassOk := Err = '';
End;

Function LoginOk(S : String) : Boolean;
Var K : LongInt;
Begin
  LoginOk := (Length(S) >= 2) And (Length(S) <= 30);
  For K := 1 To Length(S) Do
    If Not (S[K] In ['A'..'Z', 'a'..'z', '0'..'9', '.', '_', '-']) Then LoginOk := False;
End;

Function MailOk(S : String) : Boolean;
Var P : LongInt;
Begin
  P := Pos('@', S);
  MailOk := (P > 1) And (P < Length(S)) And (Pos('.', Copy(S, P, 80)) > 0) And (Pos(' ', S) = 0) And (Length(S) <= 60);
End;

{ titre du site et administrateur : True si accepte }
Function SetupDialog : Boolean;
Var W, H : LongInt; Done : Boolean; Err, A, P1, P2, M, T : String;
Begin
  SetupDialog := False;
  W := 440; H := 262;
  If Not DlgOpen('Initialiser la base de JURON', W, H) Then Exit;
  Lbl('Nom de l''instance :', 8, H - 32, 160);
  DlgE4 := Edit(170, H - 32, 250, 40, SetupTitle, False, ID_E4);
  Lbl('Administrateur de JURON (r'#147'le Administrateur) :', 10, H - 62, W - 20);
  Lbl('Identifiant :', 10, H - 88, 150);
  DlgE1 := Edit(170, H - 88, 170, 30, SetupLogin, False, ID_E1);
  Lbl('Courriel :', 10, H - 114, 150);
  DlgE5 := Edit(170, H - 114, 250, 60, SetupEmail, False, ID_E5);
  Lbl('Mot de passe :', 10, H - 140, 150);
  DlgE2 := Edit(170, H - 140, 170, 32, '', True, ID_E2);
  Lbl('Confirmation :', 10, H - 166, 150);
  DlgE3 := Edit(170, H - 166, 170, 32, '', True, ID_E3);
  Lbl('(8 caract'#138'res au moins : lettres et chiffres)', 10, H - 192, W - 20);
  DlgChk := Ctl(WC_BUTTON, Z('Cr'#130'er le projet de d'#130'monstration DEMO'), WS_TABSTOP Or BS_AUTOCHECKBOX,
                10, 44, W - 20, 20, ID_DEMO);
  Gray(DlgChk);
  If SetupDemo Then Dummy := WinSendMsg(DlgChk, BM_SETCHECK, 1, 0);
  OkCancel(W);
  Done := False;
  Repeat
    If DlgRun(DlgE4) <> ID_OK Then Done := True
    Else
    Begin
      T := Trim(CtlText(DlgE4)); A := Trim(CtlText(DlgE1)); M := Trim(CtlText(DlgE5));
      P1 := CtlText(DlgE2); P2 := CtlText(DlgE3);
      If T = '' Then Dummy := MsgBox('Donnez un nom '#133' l''instance (ex. JURON de l'''#130'quipe).', MB_OK Or MB_WARNING)
      Else If Not LoginOk(A) Then Dummy := MsgBox('Identifiant invalide : 2 '#133' 30 lettres, chiffres, point, tiret.', MB_OK Or MB_WARNING)
      Else If Not MailOk(M) Then Dummy := MsgBox('Adresse '#130'lectronique invalide (nom@domaine.org).', MB_OK Or MB_WARNING)
      Else If Not PassOk(P1, Err) Then Dummy := MsgBox(Err, MB_OK Or MB_WARNING)
      Else If P1 <> P2 Then Dummy := MsgBox('Les deux mots de passe diff'#138'rent.', MB_OK Or MB_WARNING)
      Else
      Begin
        SetupTitle := T; SetupLogin := A; SetupEmail := M; SetupPass := P1;
        SetupDemo := WinSendMsg(DlgChk, BM_QUERYCHECK, 0, 0) <> 0;
        SetupDialog := True;
        Done := True;
      End;
    End;
  Until Done;
  DlgClose;
End;

{ choisir une sauvegarde (BACKUP\AAAAMMJJ-HHMM) : True si acceptee }
Function RestoreDialog : Boolean;
Var W, H, K, N, Sel : LongInt; Names : Array[0..63] Of String[40]; T : String;
Begin
  RestoreDialog := False;
  ScanDir(Inst + '\BACKUP', True);
  N := MinL(BkN, 64);
  If N = 0 Then
  Begin
    Dummy := MsgBox('Aucune sauvegarde dans ' + Inst + '\BACKUP.', MB_OK Or MB_INFORMATION);
    Exit;
  End;
  { les plus recentes en tete : tri decroissant des noms AAAAMMJJ-HHMM }
  For K := 0 To N - 1 Do Names[K] := BkName[K];
  For K := 0 To N - 2 Do
    For W := K + 1 To N - 1 Do
      If Names[W] > Names[K] Then
      Begin
        T := Names[K]; Names[K] := Names[W]; Names[W] := T;
      End;
  W := 420; H := 250;
  If Not DlgOpen('Restaurer une sauvegarde de la base', W, H) Then Exit;
  Lbl('Sauvegardes (' + Inst + '\BACKUP) :', 10, H - 30, W - 20);
  DlgLst := Ctl(WC_LISTBOX, 0, WS_TABSTOP, 10, 96, W - 20, H - 132, ID_LIST);
  For K := 0 To N - 1 Do
  Begin
    T := Names[K];
    If (Length(T) = 13) And (T[9] = '-') Then
      T := T + '   (' + Copy(T, 7, 2) + '/' + Copy(T, 5, 2) + '/' + Copy(T, 1, 4) + ' ' + Copy(T, 10, 2) + ':' + Copy(T, 12, 2) + ')';
    Dummy := WinSendMsg(DlgLst, LM_INSERTITEM, LIT_END, Z(T));
  End;
  Dummy := WinSendMsg(DlgLst, LM_SELECTITEM, 0, 1);
  Lbl('La base actuelle sera d''abord sauvegard'#130'e.', 10, 66, W - 20);
  Lbl('Le Serveur Web est arr'#136't'#130' pendant la copie.', 10, 46, W - 20);
  OkCancel(W);
  If DlgRun(DlgLst) = ID_OK Then
  Begin
    Sel := WinSendMsg(DlgLst, LM_QUERYSELECTION, LIT_NONE, 0);
    If (Sel >= 0) And (Sel < N) Then
    Begin
      RestoreName := Names[Sel];
      RestoreDialog := True;
    End;
  End;
  DlgClose;
End;

{ ------------------------------------------- dessins (architecture) }

{ couleurs RVB (table logique RVB de la boite) }
Const
  RgbNavy = $1F3A68; RgbWhite = $FFFFFF; RgbBlack = $000000; RgbGray = $808080; RgbLight = $E8ECF2;
  RgbFace = $CCCCCC; RgbProd = $B02020; RgbDev = $2E8B3A; RgbTest = $D08000; RgbTrain = $7040A0;
  RgbSand = $008080; RgbOther = $2050A0; RgbUnit = $3C7D3C; RgbDb = $A06A10; RgbWeb = $28508C;
  RgbAdm = $6A3D8F; RgbClient = $3A78B8;

Procedure GFill(Hps, X1, Y1, X2, Y2, C : LongInt);
Var P : Array[0..1] Of LongInt;
Begin
  If (X2 <= X1) Or (Y2 <= Y1) Then Exit;
  Dummy := GpiSetColor(Hps, C);
  P[0] := X1; P[1] := Y1;
  Dummy := GpiMove(Hps, LongInt(@P));
  P[0] := X2 - 1; P[1] := Y2 - 1;
  Dummy := GpiBox(Hps, 3, LongInt(@P), 0, 0);
End;

Procedure GLine(Hps, X1, Y1, X2, Y2, C : LongInt);
Var P : Array[0..1] Of LongInt;
Begin
  Dummy := GpiSetColor(Hps, C);
  P[0] := X1; P[1] := Y1;
  Dummy := GpiMove(Hps, LongInt(@P));
  P[0] := X2; P[1] := Y2;
  Dummy := GpiLine(Hps, LongInt(@P));
End;

{ cadre : fond, bordure d'un pixel }
Procedure GBox(Hps, X1, Y1, X2, Y2, Fill, Border : LongInt);
Begin
  GFill(Hps, X1, Y1, X2, Y2, Fill);
  GLine(Hps, X1, Y1, X2 - 1, Y1, Border); GLine(Hps, X2 - 1, Y1, X2 - 1, Y2 - 1, Border);
  GLine(Hps, X2 - 1, Y2 - 1, X1, Y2 - 1, Border); GLine(Hps, X1, Y2 - 1, X1, Y1, Border);
End;

{ texte : Y est la ligne de base }
Procedure GText(Hps, X, Y : LongInt; S : String; C : LongInt);
Var P : Array[0..1] Of LongInt;
Begin
  If S = '' Then Exit;
  PutZ(LongInt(@TxtBuf), S);
  Dummy := GpiSetColor(Hps, C);
  P[0] := X; P[1] := Y;
  Dummy := GpiCharStringAt(Hps, LongInt(@P), Length(S), LongInt(@TxtBuf));
End;

{ texte centre entre X1 et X2 }
Procedure GCenter(Hps, X1, X2, Y : LongInt; S : String; C : LongInt);
Begin
  GText(Hps, (X1 + X2 - Length(S) * ChW) Div 2, Y, S, C);
End;

{ fleche (verticale ou horizontale) epaisse de 3 pixels, pointe en (X2, Y2) }
Procedure GArrow(Hps, X1, Y1, X2, Y2, C : LongInt);
Var K : LongInt;
Begin
  If X1 = X2 Then
  Begin
    For K := -1 To 1 Do GLine(Hps, X1 + K, Y1, X2 + K, Y2, C);
    If Y2 < Y1 Then
      For K := 0 To 6 Do GLine(Hps, X2 - K, Y2 + K, X2 + K, Y2 + K, C)
    Else
      For K := 0 To 6 Do GLine(Hps, X2 - K, Y2 - K, X2 + K, Y2 - K, C);
  End
  Else
  Begin
    For K := -1 To 1 Do GLine(Hps, X1, Y1 + K, X2, Y2 + K, C);
    If X2 > X1 Then
      For K := 0 To 7 Do GLine(Hps, X2 - K, Y2 - K, X2 - K, Y2 + K, C)
    Else
      For K := 0 To 7 Do GLine(Hps, X2 + K, Y2 - K, X2 + K, Y2 + K, C);
  End;
End;

{ boite titree : bande de couleur avec le titre, corps clair }
Procedure GPanel(Hps, X1, Y1, X2, Y2, C : LongInt; Title : String);
Begin
  GBox(Hps, X1, Y1, X2, Y2, RgbWhite, C);
  GFill(Hps, X1, Y2 - 20, X2, Y2, C);
  GCenter(Hps, X1, X2, Y2 - 15, Title, RgbWhite);
End;

{ base de donnees : cylindre stylise }
Procedure GCylinder(Hps, X1, Y1, X2, Y2, C : LongInt; Title, Sub : String);
Var K : LongInt;
Begin
  GBox(Hps, X1, Y1, X2, Y2, RgbLight, C);
  GFill(Hps, X1, Y2 - 8, X2, Y2, C);
  For K := 1 To 2 Do GLine(Hps, X1 + 1, Y2 - 8 - K * 9, X2 - 2, Y2 - 8 - K * 9, C);
  GCenter(Hps, X1, X2, Y1 + 18, Title, RgbBlack);
  GCenter(Hps, X1, X2, Y1 + 4, Sub, RgbGray);
End;

{ diagramme de l'architecture de JURON }
Procedure ArchArt(Hps, W, H : LongInt);
Var X, K, Bw : LongInt; S, T : String;
Begin
  GFill(Hps, 0, 44, W, H, RgbWhite);
  GFill(Hps, 0, H - 26, W, H, RgbNavy);
  GText(Hps, 12, H - 19, 'Architecture de JURON (gestion de projets agile)', RgbWhite);
  { 1. clients }
  GPanel(Hps, 20, H - 86, 230, H - 40, RgbClient, 'Navigateur Web');
  GCenter(Hps, 20, 230, H - 80, 'chefs, membres, lecteurs', RgbBlack);
  GPanel(Hps, W - 250, H - 86, W - 20, H - 40, RgbAdm, 'JURON Administration');
  GCenter(Hps, W - 250, W - 20, H - 80, 'JURADMIN.EXE (ce programme)', RgbBlack);
  GArrow(Hps, 120, H - 88, 120, H - 122, RgbClient);
  GText(Hps, 130, H - 110, 'HTTP (port ' + IStr(Port) + ')', RgbClient);
  GArrow(Hps, W - 135, H - 88, W - 135, H - 122, RgbAdm);
  GText(Hps, W - 125, H - 104, '/SITE /START', RgbAdm);
  GText(Hps, W - 125, H - 118, '/STOP /PSPOUT', RgbAdm);
  { 2. Serveur Web et moteur PSP }
  GPanel(Hps, 20, H - 206, W - 20, H - 124, RgbWeb, 'Serveur Web d''OS2-Zero (WEBSRV.EXE)');
  Bw := (W - 40 - 4 * 12) Div 3;
  X := 32;
  For K := 0 To 2 Do
  Begin
    GBox(Hps, X, H - 198, X + Bw, H - 154, RgbLight, RgbWeb);
    Case K Of
      0 : Begin T := 'INDEX.PSP (404)'; S := '/browse/DEMO-12'; End;
      1 : Begin T := 'Moteur PSP'; S := 'compil'#130', sessions'; End;
    Else
      Begin T := 'BACKLOG, BOARD'; S := 'ISSUE, SPRINT...'; End;
    End;
    GCenter(Hps, X, X + Bw, H - 170, T, RgbBlack);
    GCenter(Hps, X, X + Bw, H - 188, S, RgbGray);
    If K < 2 Then GArrow(Hps, X + Bw + 1, H - 176, X + Bw + 11, H - 176, RgbWeb);
    X := X + Bw + 12;
  End;
  GArrow(Hps, W Div 2, H - 208, W Div 2, H - 228, RgbUnit);
  GText(Hps, W Div 2 + 10, H - 222, 'Uses ...', RgbUnit);
  { 3. unites Pascal }
  GPanel(Hps, 20, H - 292, W - 20, H - 230, RgbUnit, 'Unit'#130's Pascal (UNIT\) : r'#138'gles de JURON');
  Bw := (W - 40 - 9 * 6) Div 8;
  X := 26;
  For K := 0 To 7 Do
  Begin
    Case K Of
      0 : S := 'CORE';
      1 : S := 'DB';
      2 : S := 'SECURITY';
      3 : S := 'USERS';
      4 : S := 'PROJECTS';
      5 : S := 'ISSUES';
      6 : S := 'AGILE';
    Else
      S := 'REPORTS';
    End;
    GBox(Hps, X, H - 284, X + Bw, H - 256, RgbLight, RgbUnit);
    GCenter(Hps, X, X + Bw, H - 275, S, RgbBlack);
    X := X + Bw + 6;
  End;
  GArrow(Hps, W Div 2, H - 294, W Div 2, H - 314, RgbDb);
  GText(Hps, W Div 2 + 10, H - 308, 'Database.Connect (Btrieve, SQL)', RgbDb);
  { 4. donnees }
  Bw := (W - 40 - 4 * 12) Div 5;
  X := 20;
  For K := 0 To 4 Do
  Begin
    Case K Of
      0 : GCylinder(Hps, X, H - 364, X + Bw, H - 318, RgbDb, 'DB\', '12 tables');
      1 : GCylinder(Hps, X, H - 364, X + Bw, H - 318, RgbWeb, 'ISSUES.DAT', 'tickets');
      2 : GCylinder(Hps, X, H - 364, X + Bw, H - 318, RgbAdm, 'SPRINTS.DAT', 'sprints');
      3 : GCylinder(Hps, X, H - 364, X + Bw, H - 318, RgbGray, 'BACKUP\', 'sauvegardes');
    Else
      GCylinder(Hps, X, H - 364, X + Bw, H - 318, RgbGray, 'LOG\', 'journaux');
    End;
    X := X + Bw + 12;
  End;
  GText(Hps, 12, H - 386, 'PROJECTS, MEMBERS, ISSUES, SPRINTS, COMMENTS, HISTORY, LINKS, USERS...', RgbDb);
  GText(Hps, 12, 18, 'Dossier : ' + Inst, RgbBlack);
End;

{ Aide > Index : le texte du sujet choisi, a droite de la liste }
Procedure HelpArt(Hps, W, H : LongInt);
Var K, Y : LongInt;
Begin
  GFill(Hps, 210, 50, W - 10, H - 10, RgbWhite);
  GLine(Hps, 210, H - 10, W - 10, H - 10, RgbGray);
  GLine(Hps, 210, 50, 210, H - 10, RgbGray);
  If (HelpTopic < 0) Or (HelpTopic >= HelpN) Then Exit;
  GFill(Hps, 211, H - 36, W - 11, H - 11, RgbNavy);
  GText(Hps, 220, H - 29, HelpTitle[HelpTopic], RgbWhite);
  Y := H - 60;
  For K := HelpFirst[HelpTopic] To HelpFirst[HelpTopic + 1] - 1 Do
  Begin
    If Y < 56 Then Exit;
    If HelpLine[K] <> '' Then GText(Hps, 218, Y, HelpLine[K], RgbBlack);
    Y := Y - 16;
  End;
End;

Procedure DlgArt(Hps, W, H : LongInt);
Begin
  Dummy := GpiCreateLogColorTable(Hps, 0, 3, 0, 0, 0);
  If DlgPaint = 2 Then ArchArt(Hps, W, H)
  Else If DlgPaint = 3 Then HelpArt(Hps, W, H);
End;

{ selection d'un sujet de l'aide : le texte suit }
Procedure DlgControl(Mp1 : LongInt);
Var Rc : Array[0..3] Of LongInt;
Begin
  If (Hi16(Mp1) <> LN_SELECT) Or (Lo16(Mp1) <> ID_LIST) Then Exit;
  HelpTopic := WinSendMsg(DlgLst, LM_QUERYSELECTION, LIT_NONE, 0);
  Rc[0] := 210; Rc[1] := 50; Rc[2] := DlgW; Rc[3] := DlgH;
  Dummy := WinInvalidateRect(DlgCl, LongInt(@Rc), 0);
End;

{ Aide > Architecture : le diagramme, dans une boite }
Procedure ArchDialog;
Var W, H : LongInt;
Begin
  W := 620; H := 440;
  DlgW := W; DlgH := H;
  If Not DlgOpen('Architecture de JURON', W, H) Then Exit;
  DlgPaint := 2;
  Dummy := Ctl(WC_BUTTON, Z('Fermer'), WS_TABSTOP Or BS_PUSHBUTTON Or BS_DEFAULT, W - 110, 10, 100, 26, ID_CANCEL);
  Dummy := DlgRun(0);
  DlgClose;
End;

{ Aide > Index : liste des sujets et texte }
Procedure HelpDialog(Topic : LongInt);
Var W, H, K : LongInt;
Begin
  W := 620; H := 330;
  DlgW := W; DlgH := H;
  If Not DlgOpen('Aide - JURON Administration', W, H) Then Exit;
  HelpTopic := Topic;
  DlgPaint := 3;
  Lbl('Sujets :', 10, H - 30, 190);
  DlgLst := Ctl(WC_LISTBOX, 0, WS_TABSTOP, 10, 50, 190, H - 84, ID_LIST);
  For K := 0 To HelpN - 1 Do Dummy := WinSendMsg(DlgLst, LM_INSERTITEM, LIT_END, Z(HelpTitle[K]));
  Dummy := WinSendMsg(DlgLst, LM_SELECTITEM, Topic, 1);
  Dummy := Ctl(WC_BUTTON, Z('Fermer'), WS_TABSTOP Or BS_PUSHBUTTON Or BS_DEFAULT, W - 110, 10, 100, 26, ID_CANCEL);
  Dummy := DlgRun(DlgLst);
  DlgClose;
End;

{ ------------------------------------------------------- commandes }

{ valeur d'une requete : %XX hors lettres et chiffres ; les lettres
  accentuees (page de codes 850) sont envoyees en UTF-8, comme le reste
  du site }
Function UrlE(S : String) : String;
Const
  Acc : String[16] = #130#138#136#133#135#147#139#137#131#140#150#151#129#144#128#148;
  Utf : String[16] = #$A9#$A8#$AA#$A0#$A7#$B4#$AF#$AB#$A2#$AE#$BB#$B9#$BC#$89#$87#$B6;
Var K, P : LongInt; R, Hx : String;
Begin
  R := ''; Hx := '0123456789ABCDEF';
  For K := 1 To Length(S) Do
  Begin
    P := Pos(S[K], Acc);
    If S[K] In ['A'..'Z', 'a'..'z', '0'..'9', '.', '_', '-'] Then R := R + S[K]
    Else If P > 0 Then R := R + '%C3%' + Copy(Hx, (Ord(Utf[P]) Shr 4) + 1, 1) + Copy(Hx, (Ord(Utf[P]) And 15) + 1, 1)
    Else R := R + '%' + Copy(Hx, (Ord(S[K]) Shr 4) + 1, 1) + Copy(Hx, (Ord(S[K]) And 15) + 1, 1);
  End;
  UrlE := R;
End;

Procedure StepsInstall;
Begin
  AddStep(stExtract, '', 'Installation de JURON dans ' + Inst);
End;

Procedure StepsSite;
Begin
  AddStep(stChild, '/SITE ' + SiteName + ' ' + Inst + '\WEB ' + IStr(Port) + ' ' + Inst + '\UNIT /404:/INDEX.PSP',
          'Configuration du site ' + SiteName + ' (port ' + IStr(Port) + ')');
End;

Procedure StepsStats;
Begin
  AddStep(stChild, '/PSPOUT ' + Inst + '\LOG\STATS.TXT ' + Inst + '\WEB\ADMIN\STATS.PSP', 'Statistiques du site');
  AddStep(stStats, '', '');
End;

Procedure StepsSetup;
Var Q : String;
Begin
  Q := 'admin=' + UrlE(SetupLogin) + '&pass=' + UrlE(SetupPass) + '&email=' + UrlE(SetupEmail) + '&title=' + UrlE(SetupTitle);
  If SetupDemo Then Q := Q + '&demo=1';
  AddStep(stChild, '/PSPOUT ' + Inst + '\LOG\SETUP.LOG ' + Inst + '\WEB\ADMIN\SETUP.PSP ' + Q,
          'Initialisation de la base (tables Btrieve, r'#130'glages, administrateur, projet DEMO)');
  AddStep(stShowLog, Inst + '\LOG\SETUP.LOG', '');
  StepsStats;
End;

Procedure StepsStart;
Begin
  AddStep(stChild, '/START', 'D'#130'marrage du Serveur Web');
End;

Procedure StepsStop;
Begin
  AddStep(stChild, '/STOP', 'Arr'#136't du Serveur Web');
  AddStep(stWaitDown, '', '');
End;

Function NeedInstalled : Boolean;
Begin
  NeedInstalled := Installed;
  If Not Installed Then Dummy := MsgBox('JURON n''est pas encore install'#130' : choisissez d''abord Installer.',
                                        MB_OK Or MB_INFORMATION);
End;

Function NeedDb : Boolean;
Begin
  NeedDb := False;
  If Not NeedInstalled Then Exit;
  NeedDb := DbReady;
  If Not DbReady Then Dummy := MsgBox('La base n''est pas initialis'#130'e : Base > Initialiser la base.', MB_OK Or MB_INFORMATION);
End;

Procedure Launch(Exe, Arg : String);
Var Code : LongInt; Save : Boolean;
Begin
  Save := CliMode;
  CliMode := False;
  If Spawn(Exe, Arg, Code) = 0 Then Dummy := MsgBox('Impossible de lancer ' + Exe + '.', MB_OK Or MB_ERROR);
  CliMode := Save;
End;

Procedure About;
Begin
  Dummy := MsgBox('JURON Administration|OS2-Zero (Presentation Manager)||' +
                  'Gestion de projets agile : projets, backlog, sprints, tableau Scrum ou Kanban, t'#131'ches, ' +
                  'sous-t'#131'ches, anomalies, commentaires, rapports, plusieurs utilisateurs et r'#147'les, en pages PSP ' +
                  'sur une base Btrieve.||Copyright (C) 2026 Gladir.com', MB_OK Or MB_INFORMATION);
End;

Procedure OpenUrl(U : String);
Var E : String;
Begin
  E := FindExe('BROWSER.EXE');
  If E = '' Then Dummy := MsgBox('Navigateur Web introuvable (BROWSER.EXE).', MB_OK Or MB_WARNING)
  Else
  Begin
    If Not Alive Then Log('Attention : le Serveur Web est arr'#136't'#130'.');
    Launch(E, U);
    Log('Ouverture de ' + U);
  End;
End;

Procedure OpenText(F : String);
Var E : String;
Begin
  E := FindExe('NOTEPAD.EXE');
  If Not FExists(F) Then Dummy := MsgBox('Aucun journal pour l''instant (' + F + ').', MB_OK Or MB_INFORMATION)
  Else If E <> '' Then Launch(E, F)
  Else ShowLog(F);
End;

{ journal du Serveur Web : WEBSRV.LOG a cote de WEBSRV.CFG (C:\WWW, ou
  D:\WWW depuis le CD-ROM) }
Function SrvLogFile : String;
Begin
  SrvLogFile := DirOf(CfgFile) + 'WEBSRV.LOG';
End;

{ Base > Ouvrir avec SQL Developer : SQLDEV /DIR <installation>\DB ; SQL
  Developer y lit le dictionnaire FILE.DDF / FIELD.DDF (tables de JURON) }
Procedure OpenSqlDev;
Var E : String;
Begin
  If Not NeedDb Then Exit;
  E := FindExe('SQLDEV.EXE');
  If E = '' Then
  Begin
    Dummy := MsgBox('SQL Developer introuvable (SQLDEV.EXE, composant Developer Kit).', MB_OK Or MB_WARNING);
    Exit;
  End;
  Launch(E, '/DIR ' + Inst + '\DB');
  Log('Ouverture de la base ' + Inst + '\DB dans SQL Developer');
End;

Procedure Command(Id : LongInt);
Var E : String; R : LongInt;
Begin
  If Busy And (Id <> idExit) And (Id <> idAbout) And (Id <> idHelp) And (Id <> idArch) And (Id <> idBrowse) And
     (Id <> idBrowseAdmin) And (Id <> idRefresh) And (Id <> idOpenLog) And (Id <> idSrvLog) And (Id <> idSqlDev) Then
  Begin
    Dummy := MsgBox('Une op'#130'ration est en cours : attendez sa fin.', MB_OK Or MB_INFORMATION);
    Exit;
  End;
  NSt := 0;
  Case Id Of
    idInstall :
    Begin
      If Installed Then
        If MsgBox('JURON est d'#130'j'#133' install'#130' dans ' + Inst + '.|Mettre '#133' jour les pages et les unit'#130's ? ' +
                  '(la base et les sauvegardes sont conserv'#130'es)',
                  MB_YESNO Or MB_ICONQUESTION) <> MBID_YES Then Exit;
      StepsInstall;
      JobStart;
    End;
    idAll :
    Begin
      If Not PortDialog Then Exit;
      If Not DbReady Then
        If Not SetupDialog Then Exit;
      StepsInstall;
      StepsSite;
      If Not DbReady Then StepsSetup;
      If Alive Then AddStep(stChild, '/RELOAD', 'Relecture de la configuration') Else StepsStart;
      If DbReady Then StepsStats;
      AddStep(stMsg, 'JURON est pr'#136't : ' + SiteUrl + ' (administration : ' + AdminUrl + ')', '');
      JobStart;
    End;
    idUninstall :
      If NeedInstalled Then
      Begin
        R := MsgBox('D'#130'sinstaller JURON de ' + Inst + ' ?||Oui : garder la base et les sauvegardes ' +
                    '(une r'#130'installation les retrouve).|Non : tout supprimer, base comprise.|Annuler : ne rien faire.',
                    MB_YESNOCANCEL Or MB_WARNING);
        If (R <> MBID_YES) And (R <> MBID_NO) Then Exit;
        KeepDb := R = MBID_YES;
        If Not KeepDb Then
          If MsgBox('Toute la base (projets, tickets, sprints, commentaires, utilisateurs) et les sauvegardes seront ' +
                    'effac'#130'es d'#130'finitivement. Continuer ?', MB_YESNO Or MB_WARNING) <> MBID_YES Then Exit;
        If Alive Then StepsStop;
        AddStep(stChild, '/DELSITE ' + SiteName, 'Retrait du site ' + SiteName + ' du Serveur Web');
        AddStep(stDelete, '', 'Suppression des fichiers de JURON');
        If Alive Then StepsStart;
        JobStart;
      End;
    idSite :
      If NeedInstalled Then
        If PortDialog Then
        Begin
          StepsSite;
          If Alive Then AddStep(stChild, '/RELOAD', 'Relecture de la configuration');
          JobStart;
        End;
    idSetup :
      If NeedInstalled Then
      Begin
        If DbReady Then
          If MsgBox('La base est d'#130'j'#133' initialis'#130'e : mettre son sch'#130'ma '#133' jour et cr'#130'er (ou ' +
                    'r'#130'initialiser) cet administrateur ? (les projets et les tickets sont conserv'#130's)', MB_YESNO Or MB_ICONQUESTION) <> MBID_YES Then Exit;
        If SetupDialog Then
        Begin
          StepsSetup;
          JobStart;
        End;
        SetupPass := '';
      End;
    idStart :
      If Alive Then Dummy := MsgBox('Le Serveur Web est d'#130'j'#133' en marche.', MB_OK Or MB_INFORMATION)
      Else
      Begin
        StepsStart;
        JobStart;
      End;
    idStop :
      If Not Alive Then Dummy := MsgBox('Le Serveur Web est arr'#136't'#130'.', MB_OK Or MB_INFORMATION)
      Else
      Begin
        StepsStop;
        JobStart;
      End;
    idReload :
    Begin
      AddStep(stChild, '/RELOAD', 'Relecture de la configuration du Serveur Web');
      JobStart;
    End;
    idBackup :
      If NeedDb Then
      Begin
        BkWasAlive := Alive;
        If Alive Then
        Begin
          If MsgBox('Pour une copie coh'#130'rente, le Serveur Web est arr'#136't'#130' pendant la sauvegarde puis red'#130'marr'#130'.|' +
                    'Continuer ?', MB_YESNO Or MB_ICONQUESTION) <> MBID_YES Then Exit;
          StepsStop;
        End;
        AddStep(stBackup, '', 'Sauvegarde de la base');
        If BkWasAlive Then StepsStart;
        JobStart;
      End;
    idRestore :
      If NeedInstalled Then
        If RestoreDialog Then
        Begin
          If MsgBox('Remplacer la base actuelle par la sauvegarde ' + RestoreName + ' ?|(la base actuelle est d''abord ' +
                    'sauvegard'#130'e)', MB_YESNO Or MB_WARNING) <> MBID_YES Then Exit;
          BkWasAlive := Alive;
          If Alive Then StepsStop;
          If DbReady Then AddStep(stBackup, '', 'Sauvegarde de la base actuelle');
          AddStep(stRestore, RestoreName, 'Restauration de la sauvegarde ' + RestoreName);
          If BkWasAlive Then StepsStart;
          StepsStats;
          JobStart;
        End;
    idStats :
      If NeedDb Then
      Begin
        StepsStats;
        JobStart;
      End;
    idSqlDev : OpenSqlDev;
    idBrowse : OpenUrl(SiteUrl);
    idBrowseAdmin : OpenUrl(AdminUrl);
    idConsole :
      If WebExe <> '' Then Launch(WebExe, '') Else Dummy := MsgBox('Serveur Web introuvable (WEBSRV.EXE).', MB_OK Or MB_WARNING);
    idExplore :
    Begin
      E := FindExe('EXPLORER.EXE');
      If E <> '' Then Launch(E, Inst) Else Dummy := MsgBox('Explorateur introuvable.', MB_OK Or MB_WARNING);
    End;
    idOpenLog : OpenText(Inst + '\LOG\SETUP.LOG');
    idSrvLog : OpenText(SrvLogFile);
    idRefresh :
    Begin
      Refresh;
      Log('Etat actualis'#130'.');
    End;
    idArch : ArchDialog;
    idAbout : About;
    idHelp : HelpDialog(0);
    idExit : Dummy := WinPostMsg(Client, WM_CLOSE, 0, 0);
  End;
End;

{ ------------------------------------------------------------ menus }

Procedure MB(V : LongInt);
Begin
  MenuT[MenuLen] := V And 255;
  Inc(MenuLen);
End;

Procedure MW(V : LongInt);
Begin
  MB(V And 255); MB((V Shr 8) And 255);
End;

{ nombre d'articles de chaque niveau du gabarit, compte par MItem (PMWIN
  lit exactement ce nombre) }
Var
  MDepth : LongInt;
  MCnt : Array[0..7] Of LongInt;

Function MenuOpen : LongInt;
Begin
  MenuOpen := MenuLen;
  MW(0); MW(0); MW(0);
  If MDepth < 7 Then Inc(MDepth);
  MCnt[MDepth] := 0;
End;

Procedure MenuClose(H : LongInt);
Begin
  WrW(LongInt(@MenuT) + H, MenuLen - H);
  WrW(LongInt(@MenuT) + H + 4, MCnt[MDepth]);
  If MDepth > 0 Then Dec(MDepth);
End;

Procedure MItem(Style, Attr, Id : LongInt; S : String);
Var K : LongInt;
Begin
  MW(Style); MW(Attr); MW(Id);
  Inc(MCnt[MDepth]);
  If (Style And MIS_SEPARATOR) = 0 Then
  Begin
    For K := 1 To Length(S) Do MB(Ord(S[K]));
    MB(0);
  End;
End;

Procedure BuildMenu;
Var H0, H1 : LongInt;
Begin
  MenuLen := 0; MDepth := -1;
  H0 := MenuOpen;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, idFile, '~Fichier');
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, idAll, '~Tout installer...');
  MItem(MIS_TEXT, 0, idInstall, '~Installer ou mettre '#133' jour');
  MItem(MIS_TEXT, 0, idUninstall, '~D'#130'sinstaller...');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, idExplore, '~Ouvrir le dossier de JURON');
  MItem(MIS_TEXT, 0, idRefresh, '~Actualiser' + Chr(9) + 'F5');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, idExit, '~Quitter');
  MenuClose(H1);
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, idServer, '~Serveur');
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, idSite, '~Configurer le site...');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, idStart, '~D'#130'marrer le Serveur Web');
  MItem(MIS_TEXT, 0, idStop, '~Arr'#136'ter le Serveur Web');
  MItem(MIS_TEXT, 0, idReload, '~Relire la configuration');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, idBrowse, 'Ouvrir JURON dans le ~navigateur');
  MItem(MIS_TEXT, 0, idBrowseAdmin, 'Ouvrir l''ad~ministration');
  MItem(MIS_TEXT, 0, idConsole, 'Co~nsole du Serveur Web');
  MItem(MIS_TEXT, 0, idSrvLog, '~Journal du Serveur Web');
  MenuClose(H1);
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, idDb, '~Base');
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, idSetup, '~Initialiser la base...');
  MItem(MIS_TEXT, 0, idStats, 'S~tatistiques');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, idBackup, '~Sauvegarder la base');
  MItem(MIS_TEXT, 0, idRestore, '~Restaurer une sauvegarde...');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, idSqlDev, '~Ouvrir avec SQL Developer');
  MItem(MIS_TEXT, 0, idOpenLog, '~Journal d''installation');
  MenuClose(H1);
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, idHelpM, '~Aide');
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, idHelp, '~Index de l''aide');
  MItem(MIS_TEXT, 0, idArch, 'A~rchitecture de JURON');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, idAbout, '~A propos de JURON Administration...');
  MenuClose(H1);
  MenuClose(H0);
  MenuHw := WinCreateMenu(Frame, LongInt(@MenuT));
End;

Procedure MenuGray(Id : LongInt; Off : Boolean);
Var V : LongInt;
Begin
  If Off Then V := MIA_DISABLED Else V := 0;
  Dummy := WinSendMsg(MenuHw, MM_SETITEMATTR, Id Or $10000, MIA_DISABLED Or (V Shl 16));
End;

{ ------------------------------------------------------ zone client }

Procedure TextAt(Hps, X, Y, W : LongInt; S : String; Fg, Bg : LongInt);
Var Rc : Array[0..3] Of LongInt;
Begin
  Rc[0] := X; Rc[1] := Y; Rc[2] := X + W; Rc[3] := Y + ChH;
  Dummy := WinFillRect(Hps, LongInt(@Rc), Bg);
  If S = '' Then Exit;
  If Length(S) > W Div ChW Then S := Copy(S, 1, MaxL(1, W Div ChW));
  PutZ(LongInt(@TxtBuf), S);
  Dummy := WinDrawText(Hps, Length(S), LongInt(@TxtBuf), LongInt(@Rc), Fg, Bg, 0);
End;

Function RowY(N : LongInt) : LongInt;
Begin
  RowY := CliH - HdrH - 10 - (N + 1) * RowH;
End;

Procedure Row(Hps, N : LongInt; Key, Val : String; Fg : LongInt);
Begin
  TextAt(Hps, 16, RowY(N), 140, Key, CLR_DARKGRAY, CLR_PALEGRAY);
  TextAt(Hps, 160, RowY(N), MaxL(10, CliW - 170), Val, Fg, CLR_PALEGRAY);
End;

Procedure LinkRow(Hps, N : LongInt; Key, Url : String);
Var Rc : Array[0..3] Of LongInt;
Begin
  Row(Hps, N, Key, Url, CLR_BLUE);
  { souligne, comme un lien }
  Rc[0] := 160; Rc[1] := RowY(N) + 1; Rc[2] := 160 + MinL(Length(Url) * ChW, CliW - 170); Rc[3] := RowY(N) + 2;
  Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_BLUE);
End;

{ lien sous le point (X, Y) de la zone client : son adresse, '' sinon }
Function LinkAt(X, Y : LongInt) : String;
Var N, Yr : LongInt; U : String;
Begin
  LinkAt := '';
  For N := 8 To 9 Do
  Begin
    If N = 8 Then U := SiteUrl Else U := AdminUrl;
    Yr := RowY(N);
    If (Y >= Yr) And (Y < Yr + RowH) And (X >= 156) And (X <= 164 + Length(U) * ChW) Then LinkAt := U;
  End;
End;

Procedure Paint(H : LongInt);
Var Hps, Y, W, X : LongInt; Rc : Array[0..3] Of LongInt; S : String;
Begin
  Hps := WinBeginPaint(H, 0, 0);
  Dummy := WinQueryWindowRect(H, LongInt(@Rc));
  CliW := Rc[2]; CliH := Rc[3];
  Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_PALEGRAY);
  { bandeau : le titre du site quand la base le donne }
  Rc[0] := 0; Rc[1] := CliH - HdrH; Rc[2] := CliW; Rc[3] := CliH;
  Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_DARKBLUE);
  If StOk And (StTitle <> '') And (StTitle <> 'JURON') Then S := 'JURON - ' + StTitle
  Else S := 'JURON - gestion de projets agile en Pascal Server Pages';
  TextAt(Hps, 12, CliH - HdrH + 9, CliW - 24, S, CLR_WHITE, CLR_DARKBLUE);
  { etat }
  If Installed Then Row(Hps, 0, 'Installation :', Inst, CLR_DARKGREEN)
  Else Row(Hps, 0, 'Installation :', 'non install'#130' (sera dans ' + Inst + ')', CLR_RED);
  If FExists(PakPath) Then Row(Hps, 1, 'Archive :', PakPath, CLR_BLACK)
  Else Row(Hps, 1, 'Archive :', 'JURON.PAK introuvable', CLR_RED);
  If DbReady Then Row(Hps, 2, 'Base Btrieve :', 'initialis'#130'e, ' + IStr(NDb) + ' fichiers (' + Inst + '\DB)', CLR_DARKGREEN)
  Else Row(Hps, 2, 'Base Btrieve :', 'non initialis'#130'e', CLR_RED);
  If SiteOk Then Row(Hps, 3, 'Site Web :', SiteName + ', port ' + IStr(Port) + ' (' + CfgFile + ')', CLR_DARKGREEN)
  Else Row(Hps, 3, 'Site Web :', 'non configur'#130, CLR_RED);
  If Alive Then Row(Hps, 4, 'Serveur Web :', 'en marche (PID ' + IStr(SrvPid) + ', ' + IStr(SrvReq) + ' requ'#136'tes, ' +
                    IStr(SrvPsp) + ' pages PSP)', CLR_DARKGREEN)
  Else Row(Hps, 4, 'Serveur Web :', 'arr'#136't'#130, CLR_RED);
  If StOk Then
  Begin
    Row(Hps, 5, 'Contenu :', StLine1, CLR_BLACK);
    Row(Hps, 6, '', StLine2, CLR_BLACK);
    Row(Hps, 7, '', StLine3, CLR_BLACK);
  End
  Else If DbReady Then Row(Hps, 5, 'Contenu :', 'Base > Statistiques pour compter', CLR_DARKGRAY)
  Else Row(Hps, 5, 'Contenu :', '-', CLR_DARKGRAY);
  { liens : un clic ouvre le Navigateur Web a cette adresse }
  LinkRow(Hps, 8, 'Site :', SiteUrl);
  LinkRow(Hps, 9, 'Administration :', AdminUrl);
  { progression }
  Y := LogH + 24 + BtnH + 8;
  If Busy Then
  Begin
    TextAt(Hps, 16, Y + 16, CliW - 32, ProgLbl, CLR_BLACK, CLR_PALEGRAY);
    W := CliW - 32;
    Rc[0] := 16; Rc[1] := Y; Rc[2] := 16 + W; Rc[3] := Y + 14;
    Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_DARKGRAY);
    Rc[0] := 17; Rc[1] := Y + 1; Rc[2] := 15 + W; Rc[3] := Y + 13;
    Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_WHITE);
    If ProgMax > 0 Then
    Begin
      X := (W - 2) * MinL(ProgPos, ProgMax) Div ProgMax;
      If ProgMax > 100000 Then X := (W - 2) * (MinL(ProgPos, ProgMax) Div 1024) Div (ProgMax Div 1024);
      Rc[0] := 17; Rc[1] := Y + 1; Rc[2] := 17 + X; Rc[3] := Y + 13;
      Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_DARKCYAN);
    End;
  End;
  TextAt(Hps, 8, LogH + 4, 80, 'Journal', CLR_DARKGRAY, CLR_PALEGRAY);
  Dummy := WinEndPaint(Hps);
End;

Procedure Layout;
Var K, X, W : LongInt;
Begin
  W := MaxL(60, (CliW - 16 - 6 * 6) Div 7);
  X := 8;
  For K := 0 To 6 Do
  Begin
    If Btn[K] <> 0 Then Dummy := WinSetWindowPos(Btn[K], HWND_TOP, X, LogH + 22, W, BtnH, SWP_SIZE Or SWP_MOVE Or SWP_SHOW);
    X := X + W + 6;
  End;
  If LogHw <> 0 Then Dummy := WinSetWindowPos(LogHw, HWND_TOP, 8, 4, CliW - 16, LogH, SWP_SIZE Or SWP_MOVE Or SWP_SHOW);
End;

Procedure MakeButtons(H : LongInt);
Var K, Id : LongInt; S : String;
Begin
  For K := 0 To 6 Do
  Begin
    Case K Of
      0 : Begin S := 'Installer'; Id := idInstall; End;
      1 : Begin S := 'Site Web'; Id := idSite; End;
      2 : Begin S := 'Base'; Id := idSetup; End;
      3 : Begin S := 'D'#130'marrer'; Id := idStart; End;
      4 : Begin S := 'Arr'#136'ter'; Id := idStop; End;
      5 : Begin S := 'Ouvrir'; Id := idBrowse; End;
    Else
      Begin S := 'Sauvegarde'; Id := idBackup; End;
    End;
    Btn[K] := WinCreateWindow(H, WC_BUTTON, Z(S), WS_VISIBLE Or WS_TABSTOP Or BS_PUSHBUTTON, 0, 0, 80, BtnH, H, HWND_TOP,
                              Id, 0, 0);
  End;
  LogHw := WinCreateWindow(H, WC_LISTBOX, 0, WS_VISIBLE, 0, 0, 100, LogH, H, HWND_TOP, 200, 0, 0);
End;

Function ClientProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Rc : Array[0..3] Of LongInt; S : String; K : LongInt;
Begin
  ClientProc := 0;
  Case Msg Of
    WM_PAINT : Paint(H);
    WM_SIZE :
    Begin
      Dummy := WinQueryWindowRect(H, LongInt(@Rc));
      CliW := Rc[2]; CliH := Rc[3];
      Layout;
      Redraw;
    End;
    WM_TIMER :
    Begin
      Inc(Tick);
      If Busy Then JobTick
      Else If (Tick Mod 10) = 0 Then
      Begin
        { etat du serveur une fois par seconde (memoire partagee) ; redessin
          seulement s'il a change }
        QueryServer;
        K := Ord(Alive) + SrvPid * 3 + SrvReq * 7 + SrvPsp * 11;
        If K <> LastSrvKey Then Redraw;
        LastSrvKey := K;
      End;
    End;
    WM_CHAR :
      If ((Lo16(Mp1) And KC_KEYUP) = 0) And ((Lo16(Mp1) And KC_VIRTUALKEY) <> 0) And (Hi16(Mp2) = $24) Then
      Begin
        Command(idRefresh);
        ClientProc := 1;
      End
      Else ClientProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
    WM_INITMENU :
      Case Lo16(Mp1) Of
        idServer :
        Begin
          MenuGray(idStart, Alive Or Busy);
          MenuGray(idStop, (Not Alive) Or Busy);
          MenuGray(idReload, (Not Alive) Or Busy);
          MenuGray(idSite, (Not Installed) Or Busy);
        End;
        idDb :
        Begin
          MenuGray(idSetup, (Not Installed) Or Busy);
          MenuGray(idStats, (Not DbReady) Or Busy);
          MenuGray(idBackup, (Not DbReady) Or Busy);
          MenuGray(idRestore, (Not Installed) Or Busy);
          MenuGray(idSqlDev, Not DbReady);
        End;
        idFile :
        Begin
          MenuGray(idInstall, Busy);
          MenuGray(idAll, Busy);
          MenuGray(idUninstall, (Not Installed) Or Busy);
        End;
      End;
    WM_COMMAND : Command(Lo16(Mp1));
    WM_BUTTON1DOWN :
    Begin
      { clic sur l'adresse du site ou de l'administration : Navigateur Web }
      S := LinkAt(Lo16(Mp1), Hi16(Mp1));
      Dummy := WinSetFocus(HWND_DESKTOP, H);
      If S <> '' Then OpenUrl(S);
      ClientProc := 1;
    End;
    WM_CLOSE :
      If Busy Then
      Begin
        If MsgBox('Une op'#130'ration est en cours. Quitter quand m'#136'me ?', MB_YESNO Or MB_WARNING) = MBID_YES Then
          Dummy := WinPostMsg(H, WM_QUIT, 0, 0);
      End
      Else Dummy := WinPostMsg(H, WM_QUIT, 0, 0);
  Else
    ClientProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

{ ------------------------------------------------ ligne de commande }

Procedure RunCli;
Var A : String; K : LongInt;
Begin
  CliMode := True;
  A := UpStr(ParamStr(1));
  NSt := 0;
  If A = '/INSTALL' Then
  Begin
    If ParamCount >= 2 Then Inst := ParamStr(2);
    StepsInstall;
  End
  Else If A = '/SITE' Then
  Begin
    If ParamCount >= 2 Then Port := SVal(ParamStr(2));
    If (Port <= 0) Or (Port > 65535) Then Port := DefPort;
    StepsSite;
  End
  Else If A = '/SETUP' Then
  Begin
    SetupLogin := ParamStr(2); SetupPass := ParamStr(3);
    If ParamCount >= 4 Then SetupEmail := ParamStr(4);
    If ParamCount >= 5 Then SetupTitle := ParamStr(5);
    SetupDemo := UpStr(ParamStr(ParamCount)) = '/DEMO';
    If SetupDemo And (ParamCount = 5) Then SetupTitle := 'JURON';
    If SetupDemo And (ParamCount = 4) Then SetupEmail := 'admin@localhost.org';
    If Not LoginOk(SetupLogin) Or Not PassOk(SetupPass, A) Or Not MailOk(SetupEmail) Then
    Begin
      WriteLn('Administrateur, courriel ou mot de passe invalide (8 caracteres, une lettre et un chiffre).');
      Halt(1);
    End;
    StepsSetup;
  End
  Else If A = '/BACKUP' Then AddStep(stBackup, '', 'Sauvegarde de la base')
  Else If A = '/STATS' Then StepsStats
  Else
  Begin
    WriteLn('Syntaxe : JURADMIN [/INSTALL [dossier] | /SITE [port] | /SETUP admin motdepasse [courriel] [titre] [/DEMO] |');
    WriteLn('                    /BACKUP | /STATS]');
    Halt(1);
  End;
  JobStart;
  K := 0;
  While Busy And (K < 1000000) Do
  Begin
    JobTick;
    Inc(K);
  End;
End;

Var
  Fl, Sw, Sh, W, H : LongInt;
  Rc0 : Array[0..3] Of LongInt;

BEGIN
  Hab := 0; LogHw := 0; MenuHw := 0; ShmP := 0; Tick := 0;
  NSt := 0; Busy := False; PakOpen := False; OutH := 0; DlgFr := 0;
  SetupLogin := 'admin'; SetupPass := ''; SetupEmail := 'admin@localhost.org'; SetupTitle := 'JURON';
  SetupDemo := True; DlgChk := 0;
  DlgPaint := 0; HelpTopic := 0; KeepDb := True; RestoreName := '';
  BkInH := 0; BkOutH := 0; StLen := 0; StOk := False; LastSrvKey := -1;
  For W := 0 To 6 Do Btn[W] := 0;
  CliMode := False;
  CliW := 620; CliH := 420;
  PickInst;
  Refresh;
  If (ParamCount > 0) And (Copy(ParamStr(1), 1, 1) = '/') Then
  Begin
    RunCli;
    Halt(0);
  End;
  Hab := WinInitialize(0);
  Hmq := WinCreateMsgQueue(Hab, 0);
  Dummy := WinRegisterClass(Hab, Z('JURADMIN'), LongInt(@ClientProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('JURDLG'), LongInt(@DlgProc), 0, 0);
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_SIZEBORDER Or FCF_MINBUTTON Or FCF_MAXBUTTON Or FCF_TASKLIST;
  Client := 0;
  Frame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('JURADMIN'), Z2(AppTitle), 0, 0, 0, LongInt(@Client));
  BuildMenu;
  MakeButtons(Client);
  Sw := WinQuerySysValue(HWND_DESKTOP, 20); Sh := WinQuerySysValue(HWND_DESKTOP, 21);
  W := MinL(640, Sw); H := MinL(460, Sh);
  Dummy := WinSetWindowPos(Frame, HWND_TOP, (Sw - W) Div 2, MaxL(0, (Sh - H) Div 2), W, H,
                           SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE);
  Dummy := WinQueryWindowRect(Client, LongInt(@Rc0));
  CliW := Rc0[2]; CliH := Rc0[3];
  Layout;
  Log('JURON Administration : ' + Inst);
  If Not Installed Then Log('Non install'#130' : Fichier > Tout installer.')
  Else If Not DbReady Then Log('La base n''est pas initialis'#130'e : Base > Initialiser la base.');
  Dummy := WinStartTimer(Hab, Client, 1, 100);
  Dummy := WinSetActiveWindow(HWND_DESKTOP, Frame);
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
  While WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) <> 0 Do Dummy := WinDispatchMsg(Hab, LongInt(@Qmsg));
  Dummy := WinDestroyWindow(Frame);
END.
