{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: SUPPORT - Support 24x7 : surveille des sites Web (http:// et
                https://) a chaque minute et envoie un courriel d'alerte
                quand un site ne repond plus correctement (404, 500, delai
                depasse...). Dossier Outils reseau.
}

Program Support;

{ SUPPORT.PAS - Support 24x7 (Presentation Manager).

  Compilation : OS2PC -Q APPS\SUPPORT.PAS SUPPORT.EXE

  Ce que fait le programme
  ------------------------
  Une liste de sites Web (32 au plus) : nom, adresse http:// ou https://,
  texte attendu facultatif, case "surveiller ce site". A chaque tour de
  surveillance (toutes les 60 secondes par defaut, reglable de 10 s a
  24 h), chaque site actif est verifie :
    - requete GET HTTP/1.1 (Connection: close) ; https:// par TLS32.DLL
      (TLS 1.3 ou 1.2 ; la chaine de certificats n'est pas verifiee) ;
    - code 2xx : bon ; 3xx avec Location : la redirection est suivie (5
      au plus, relative ou absolue, http -> https) ; 4xx, 5xx, redirection
      sans adresse, trop de redirections, reponse vide : panne ;
    - nom introuvable (DNS), connexion refusee, pas de reponse, erreur
      TLS, delai depasse (15 s par defaut) : panne ;
    - texte attendu : la page (corps decode s'il arrive en "chunked",
      256 premiers Ko) doit le contenir, sans tenir compte des majuscules
      (il est compare au texte UTF-8 de la page) ;
    - le temps de reponse est mesure (de la resolution du nom a la fin de
      la page, redirections comprises).

  Alertes par courriel
  --------------------
  Un site est declare EN PANNE apres N echecs consecutifs (2 par defaut,
  reglable) : un courriel part aussitot vers le ou les destinataires de la
  configuration. Quand il repond de nouveau correctement, un courriel de
  RETOUR (facultatif) donne la duree de la panne. Options -> Parametres
  regle le serveur SMTP : hote, port (25, 587, 465), securite (aucune,
  STARTTLS, TLS direct), authentification (aucune, AUTH LOGIN, AUTH
  PLAIN), utilisateur et mot de passe, expediteur, destinataires separes
  par des virgules. Bouton "Courriel d'essai". Le message est en texte
  UTF-8 (quoted-printable), sujet encode selon la RFC 2047.

  Le mot de passe SMTP n'est jamais affiche en clair (champ masque) ni
  ecrit dans le journal (on y lit "AUTH LOGIN : identifiants envoyes").
  Dans SUPPORT.CFG il est masque (octets melanges puis en hexadecimal) :
  il n'y est pas lisible d'un coup d'oeil, mais ce n'est pas un
  chiffrement ; protegez le fichier. Aucun compte, aucune adresse ni mot
  de passe n'est livre avec le programme.

  Fichiers
  --------
  C:\SUPPORT.CFG (configuration et liste des sites) et C:\SUPPORT.LOG
  (journal des evenements) ; D:\ (disque virtuel) quand OS2-Zero tourne
  depuis le CD-ROM. Le fichier de configuration est du texte :
    Intervalle=60, Delai=15, Echecs=2, Retour=1, Demarrage=1,
    SmtpServeur=, SmtpPort=587, SmtpSecurite=1 (0 aucune, 1 STARTTLS,
    2 TLS), SmtpAuth=1 (0 aucune, 1 LOGIN, 2 PLAIN), SmtpUtilisateur=,
    SmtpMotPasse= (masque), Expediteur=, Destinataires=,
    puis pour chaque site : Site=actif|nom, Adresse=url et, s'il y a
    lieu, Attendu=texte.

  Fils d'execution
  ----------------
  Presentation Manager n'est pas preemptif : tout le travail reseau
  (DNS, connexion, TLS, HTTP, SMTP) tourne dans un fil de travail
  (DosCreateThread) qui prend ses travaux dans une file (verifications,
  courriels) protegee par un semaphore d'exclusion, et rend ses resultats
  et ses lignes de journal dans deux autres files. La fenetre les lit a sa
  minuterie (4 fois par seconde) : mise a jour des chiffres, decisions
  d'alerte, mise en file des courriels. Les lectures du fil passent par
  select() avec un delai ; une poignee de main TLS bloquee est coupee par
  soabort() depuis la fenetre (chien de garde). Le fil ne touche jamais
  aux fenetres (seulement WinPostMsg pour reveiller la minuterie).

  Fenetre (apparence de Warp 3)
  -----------------------------
  Menus Fichier, Sites, Surveillance, Options, Aide ; boutons Ajouter,
  Modifier, Supprimer, Verifier, Demarrer/Arreter, Parametres,
  Historique ; ligne d'etat (surveillance, prochaine verification, sites
  en ligne et en panne) ; tableau des sites : voyant (vert en ligne, rouge
  en panne, jaune echec sous le seuil ou verification en cours, gris pas
  encore verifie ou desactive), nom, etat, dernier code HTTP, temps de
  reponse, heure de la derniere verification, disponibilite en %,
  historique des 20 dernieres verifications ; detail du site choisi ;
  journal des evenements. Sites -> Historique : graphique des 60
  dernieres verifications (temps de reponse, echecs en rouge) et
  chiffres. Touches : Ins ajouter, Entree modifier, Suppr supprimer,
  F5 verifier maintenant, F1 aide, fleches pour choisir.

  Ligne de commande (essais, scripts ; sortie texte, sur COM1 depuis la
  console serie) :
    SUPPORT /CHECK adresse [texte]   une verification, code de sortie 0
                                     (bon) ou 1 (panne)
    SUPPORT /ROUND                   un tour des sites de la configuration,
                                     courriel d'alerte pour ceux en panne
    SUPPORT /MAIL                    courriel d'essai
    SUPPORT /TEST                    essais internes (Base64, UTF-8,
                                     quoted-printable, adresses, recherche
                                     du texte, "chunked", configuration)
  Sans argument : la fenetre. }

{$R-,S-,I-}

Const
  WM_CREATE = $0001; WM_SIZE = $0007; WM_COMMAND = $0020; WM_PAINT = $0023; WM_TIMER = $0024;
  WM_CLOSE = $0029; WM_QUIT = $002A; WM_CONTROL = $0030; WM_INITMENU = $0033;
  WM_BUTTON1DOWN = $0071; WM_BUTTON1DBLCLK = $0073; WM_CHAR = $007A;
  WM_USER = $1000; WM_WAKE = WM_USER + 1;
  FCF_TITLEBAR = 1; FCF_SYSMENU = 2; FCF_SIZEBORDER = 8; FCF_MINBUTTON = $10; FCF_MAXBUTTON = $20;
  FCF_DLGBORDER = $100; FCF_TASKLIST = $800;
  HWND_DESKTOP = 1; HWND_TOP = 3;
  SWP_SIZE = 1; SWP_MOVE = 2; SWP_ZORDER = 4; SWP_SHOW = 8; SWP_ACTIVATE = $80;
  WS_VISIBLE = $80000000; WS_TABSTOP = $00020000; WS_GROUP = $00010000;
  WC_BUTTON = $FFFF0003; WC_STATIC = $FFFF0005; WC_ENTRYFIELD = $FFFF0006; WC_LISTBOX = $FFFF0007;
  BS_PUSHBUTTON = 0; BS_AUTOCHECKBOX = 2; BS_RADIOBUTTON = 3; BS_DEFAULT = $0400;
  SS_TEXT = 1; SS_GROUPBOX = 2; DT_VCENTER = $0400;
  ES_AUTOSCROLL = 4; ES_MARGIN = 8; ES_UNREADABLE = $80;
  EM_SETTEXTLIMIT = $0143;
  BM_QUERYCHECK = $0124; BM_SETCHECK = $0125;
  BN_CLICKED = 1;
  LM_QUERYITEMCOUNT = $0160; LM_INSERTITEM = $0161; LM_SETTOPINDEX = $0162; LM_DELETEITEM = $0163;
  LM_DELETEALL = $016E;
  LIT_END = -1;
  MM_SETITEMATTR = $0192;
  MIS_TEXT = 1; MIS_SEPARATOR = 4; MIS_SUBMENU = $10;
  MIA_CHECKED = $2000; MIA_DISABLED = $4000;
  MB_OK = 0; MB_YESNO = 4; MB_WARNING = $20; MB_INFORMATION = $30; MB_ERROR = $40; MB_MOVEABLE = $4000;
  MBID_YES = 6;
  KC_VIRTUALKEY = 2; KC_KEYUP = $40;
  VK_NEWLINE = $08; VK_ESC = $0F; VK_UP = $16; VK_DOWN = $18; VK_INSERT = $1A; VK_DELETE = $1B;
  VK_ENTER = $1E; VK_F1 = $20; VK_F5 = $24; VK_HOME = $14; VK_END = $13;
  CLR_WHITE = -2; CLR_BLACK = -1; CLR_BLUE = 1; CLR_RED = 2; CLR_GREEN = 4; CLR_CYAN = 5; CLR_YELLOW = 6;
  CLR_DARKGRAY = 8; CLR_DARKBLUE = 9; CLR_DARKRED = 10; CLR_DARKGREEN = 12; CLR_DARKCYAN = 13; CLR_BROWN = 14;
  CLR_PALEGRAY = 15;
  EXEC_ASYNCRESULT = 2;
  { commandes (menus et boutons) }
  idFile = 100; idSave = 101; idOpenLog = 102; idClearLog = 103; idExit = 104;
  idSites = 110; idAdd = 111; idEdit = 112; idDel = 113; idToggle = 114; idHist = 115; idReset = 116;
  idMon = 120; idStart = 121; idStop = 122; idNow = 123; idNowOne = 124; idStartStop = 125;
  idOpt = 130; idParams = 131; idTestMail = 132;
  idHelpM = 140; idHelp = 141; idAbout = 142;
  { boites de dialogue }
  ID_OK = 1; ID_CANCEL = 2; ID_TEST = 50;
  ID_E1 = 21; ID_RB = 41; ID_CK1 = 61; ID_CK2 = 62; ID_CK3 = 63;
  { dimensions }
  ChW = 8; ChH = 16; RowH = 18; BtnH = 26; LogH = 96;
  MaxSites = 32; HistN = 60; ShowHist = 20;
  MaxJobs = 48; MaxMail = 16; MaxRes = 32; MaxLogQ = 128; MailLines = 16;
  MaxBody = 262144;
  AppTitle = 'Support 24x7';
  AppVer = '1.0';
  { etats d'un site }
  stUnknown = 0; stUp = 1; stFail = 2; stDown = 3;
  { travaux du fil }
  jkCheck = 1; jkMail = 2;

Type
  PByte = ^Byte;
  PLong = ^LongInt;
  TSite = Record
    Id : LongInt;
    On_ : Boolean;
    Name : String[40];
    Url : String[200];
    Expect : String[60];
    State : LongInt;
    Busy : Boolean;              { en file ou en cours de verification }
    LastCode, LastMs, Fails, Checks, OkN, SumMs : LongInt;
    LastTime : String[8];
    LastMsg : String[100];
    DownSince : String[19];
    DownTick : LongInt;
    LastDown : String[60];       { derniere panne terminee : debut et duree }
    HMs : Array[0..HistN - 1] Of LongInt;
    HOk : Array[0..HistN - 1] Of Byte;
    HTm : Array[0..HistN - 1] Of String[5];
    HCnt, HPos : LongInt;
  End;
  TJob = Record
    Kind, SiteId : LongInt;
    Url : String[200];
    Expect : String[60];
    Subj : String[150];
    Body : Array[0..MailLines - 1] Of String[200];
    NBody : LongInt;
  End;
  TRes = Record
    Kind, SiteId, Code, Ms : LongInt;
    Ok : Boolean;
    Msg : String[100];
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
Function WinStopTimer(Hab, H, Id : LongInt) : LongInt; External 'PMWIN';
Function DosOpen(PName, PHf, PAct, Cb, Attr, Fl, Mode, PEa : LongInt) : LongInt; External 'DOSCALLS';
Function DosRead(H, B, Cb, PA : LongInt) : LongInt; External 'DOSCALLS';
Function DosWrite(H, B, Cb, PA : LongInt) : LongInt; External 'DOSCALLS';
Function DosClose(H : LongInt) : LongInt; External 'DOSCALLS';
Function DosDelete(PName : LongInt) : LongInt; External 'DOSCALLS';
Function DosSetFilePtr(H, Ib, Method, PActual : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryPathInfo(PName, Level, PInfo, Cb : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryFSAttach(PDev, Ordinal, Level, PBuf, PCb : LongInt) : LongInt; External 'DOSCALLS';
Function DosGetDateTime(P : LongInt) : LongInt; External 'DOSCALLS';
Function DosExecPgm(PObj, CbObj, Flags, PArg, PEnv, PRes, PName : LongInt) : LongInt; External 'DOSCALLS';
Function DosSleep(Ms : LongInt) : LongInt; External 'DOSCALLS';
Function DosCreateThread(PTid, PFn, Param, Flags, CbStack : LongInt) : LongInt; External 'DOSCALLS';
Function DosCreateMutexSem(PName, PH, Attr, State : LongInt) : LongInt; External 'DOSCALLS';
Function DosRequestMutexSem(H, Timeout : LongInt) : LongInt; External 'DOSCALLS';
Function DosReleaseMutexSem(H : LongInt) : LongInt; External 'DOSCALLS';
Function KTicks : LongInt; External 'DOSCALLS' Name 'GetTickCount';
Function GpiSetColor(Hps, C : LongInt) : LongInt; External 'PMGPI';
Function GpiMove(Hps, P : LongInt) : LongInt; External 'PMGPI';
Function GpiLine(Hps, P : LongInt) : LongInt; External 'PMGPI';
Function GpiBox(Hps, Fl, P, H, V : LongInt) : LongInt; External 'PMGPI';
Function GpiCharStringAt(Hps, PPt, N, P : LongInt) : LongInt; External 'PMGPI';
Function SockInit : LongInt; External 'TCPIP32' Name 'sock_init';
Function Socket(D, T, P : LongInt) : LongInt; External 'TCPIP32' Name 'socket';
Function Connect(S, A, L : LongInt) : LongInt; External 'TCPIP32' Name 'connect';
Function Send(S, B, L, F : LongInt) : LongInt; External 'TCPIP32' Name 'send';
Function Recv(S, B, L, F : LongInt) : LongInt; External 'TCPIP32' Name 'recv';
Function SoClose(S : LongInt) : LongInt; External 'TCPIP32' Name 'soclose';
Function SockErrno : LongInt; External 'TCPIP32' Name 'sock_errno';
Function GetHostByName(P : LongInt) : LongInt; External 'TCPIP32' Name 'gethostbyname';
Function InetAddr(P : LongInt) : LongInt; External 'TCPIP32' Name 'inet_addr';
Function Select(PS, NR, NW, NE, Tm : LongInt) : LongInt; External 'TCPIP32' Name 'select';
Function SoAbort(S : LongInt) : LongInt; External 'TCPIP32' Name 'soabort';
Function TlsOpen(S, PHost : LongInt) : LongInt; External 'TLS32' Name 'TLSOPEN';
Function TlsSend(H, B, L : LongInt) : LongInt; External 'TLS32' Name 'TLSSEND';
Function TlsRecv(H, B, L : LongInt) : LongInt; External 'TLS32' Name 'TLSRECV';
Function TlsClose(H : LongInt) : LongInt; External 'TLS32' Name 'TLSCLOSE';
Function TlsError(B, Cb : LongInt) : LongInt; External 'TLS32' Name 'TLSERROR';
Function TlsInfo(H : LongInt) : LongInt; External 'TLS32' Name 'TLSINFO';
Function TlsPending(H : LongInt) : LongInt; External 'TLS32' Name 'TLSPENDING';

Var
  Hab, Hmq, Frame, Client, MenuHw, LogHw, Dummy : LongInt;
  NameZ, NameZ2, TxtBuf : Array[0..511] Of Byte;
  MenuT : Array[0..2047] Of Byte;
  MenuLen : LongInt;
  Qmsg : Array[0..7] Of LongInt;
  CliW, CliH : LongInt;
  Btn : Array[0..6] Of LongInt;
  CliMode : Boolean;
  { sites }
  Sites : Array[0..MaxSites - 1] Of TSite;
  NSites, Sel, TopRow, NextId : LongInt;
  { reglages }
  CfgFile, LogFile : String;
  OptInterval, OptTimeout, OptFails : LongInt;
  OptBack, OptAuto : Boolean;
  SmHost, SmUser, SmPass, SmFrom, SmTo : String;
  SmPort, SmSec, SmAuth : LongInt;
  { surveillance }
  Running : Boolean;
  NextRound, RoundStart : LongInt;
  MailsSent, MailsFailed : LongInt;
  { fil de travail et files (protegees par Sem) }
  Sem : LongInt;
  Jobs : Array[0..MaxJobs - 1] Of TJob;
  JHead, JCount : LongInt;
  MJobs : Array[0..MaxMail - 1] Of TJob;   { courriels : passent avant les verifications }
  MHead, MCount : LongInt;
  Ress : Array[0..MaxRes - 1] Of TRes;
  RHead, RCount : LongInt;
  LogQ : Array[0..MaxLogQ - 1] Of String[200];
  LHead, LCount : LongInt;
  WkAlive, WkQuit, WkActive, WkAborted : Boolean;
  WkSock, WkStart, WkLimit, WkSite, WkKind : LongInt;
  NetOk : Boolean;
  { copie des reglages prise par le fil au debut d'un travail }
  WkTimeout : LongInt;
  WkSmHost, WkSmUser, WkSmPass, WkSmFrom, WkSmTo : String;
  WkSmPort, WkSmSec, WkSmAuth : LongInt;
  { tampons du fil de travail }
  WJob : TJob;
  RBuf : Array[0..4095] Of Byte;
  SBuf : Array[0..4095] Of Byte;
  TlsH : LongInt;
  { reception ligne par ligne (SMTP) }
  LnBuf : Array[0..4095] Of Byte;
  LnPos, LnLen : LongInt;
  LnDeadline : LongInt;
  { analyse HTTP }
  HStatus, HContLen, HBody : LongInt;
  HChunked, HInBody, HFirst, HDone, HFound : Boolean;
  HLine, HLoc, HReason : String;
  CkState, CkLeft : LongInt;
  CkLine : String;
  { recherche du texte attendu (KMP) }
  KPat : Array[0..255] Of Byte;
  KFail : Array[0..255] Of LongInt;
  KLen, KPos : LongInt;
  { boites de dialogue }
  DlgEnd, DlgFr, DlgCl, DlgPaint, DlgW, DlgH : LongInt;
  DlgC : Array[0..79] Of LongInt;
  HistSite : LongInt;
  NeedPaint : Boolean;
  { lignes du journal en attente (boite de dialogue ouverte) }
  UiQ : Array[0..199] Of String[200];
  UiN : LongInt;
  Tick : LongInt;
  FileBuf : Array[0..32767] Of Byte;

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

Procedure WrL(A, V : LongInt);
Var Q : PLong;
Begin
  Q := Pointer(A);
  Q^ := V;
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

Function GetZ(A, Max : LongInt) : String;
Var S : String; K : LongInt;
Begin
  S := '';
  K := 0;
  While (K < Max) And (K < 250) And (RdB(A + K) <> 0) Do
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

Function LowC(B : LongInt) : LongInt;
Begin
  If (B >= 65) And (B <= 90) Then LowC := B + 32 Else LowC := B;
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
  If C <> 0 Then V := -1;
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

{ heure "HH:MM:SS" }
Function NowTime : String;
Var B : Array[0..11] Of Byte;
Begin
  Dummy := DosGetDateTime(LongInt(@B));
  NowTime := Pad2(B[0]) + ':' + Pad2(B[1]) + ':' + Pad2(B[2]);
End;

{ date et heure "AAAA-MM-JJ HH:MM:SS" }
Function NowStamp : String;
Var B : Array[0..11] Of Byte;
Begin
  Dummy := DosGetDateTime(LongInt(@B));
  NowStamp := IStr(B[6] Or (B[7] Shl 8)) + '-' + Pad2(B[5]) + '-' + Pad2(B[4]) + ' ' +
              Pad2(B[0]) + ':' + Pad2(B[1]) + ':' + Pad2(B[2]);
End;

{ date de la RFC 5322 : "Sat, 02 Jan 2027 10:00:00 -0500" }
Const
  Dn : Array[0..6] Of String[3] = ('Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat');
  Mn : Array[1..12] Of String[3] = ('Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct',
                                    'Nov', 'Dec');

Function MailDate : String;
Var B : Array[0..11] Of Byte; Tz, M : LongInt; S : String;
Begin
  Dummy := DosGetDateTime(LongInt(@B));
  Tz := B[8] Or (B[9] Shl 8);
  If Tz >= 32768 Then Tz := Tz - 65536;
  If (Tz < -840) Or (Tz > 840) Then Tz := 0;
  M := B[5];
  If (M < 1) Or (M > 12) Then M := 1;
  S := Dn[B[10] Mod 7] + ', ' + Pad2(B[4]) + ' ' + Mn[M] + ' ' + IStr(B[6] Or (B[7] Shl 8)) + ' ' +
       Pad2(B[0]) + ':' + Pad2(B[1]) + ':' + Pad2(B[2]) + ' ';
  If Tz < 0 Then S := S + '-' Else S := S + '+';
  Tz := Abs(Tz);
  MailDate := S + Pad2(Tz Div 60) + Pad2(Tz Mod 60);
End;

{ duree lisible : "3 min 12 s", "2 h 05 min" }
Function Dur(Ms : LongInt) : String;
Var S : LongInt;
Begin
  S := Ms Div 1000;
  If S < 60 Then Dur := IStr(S) + ' s'
  Else If S < 3600 Then Dur := IStr(S Div 60) + ' min ' + Pad2(S Mod 60) + ' s'
  Else Dur := IStr(S Div 3600) + ' h ' + Pad2((S Mod 3600) Div 60) + ' min';
End;

{ temps de reponse en 7 caracteres au plus : "1234 ms", "15,2 s" }
Function MsStr(Ms : LongInt) : String;
Begin
  If Ms < 10000 Then MsStr := IStr(Ms) + ' ms'
  Else MsStr := IStr(Ms Div 1000) + ',' + IStr((Ms Mod 1000) Div 100) + ' s';
End;

{ pourcentage avec une decimale : "99,5 %" }
Function Pct(Ok, N : LongInt) : String;
Var P : LongInt;
Begin
  If N <= 0 Then
  Begin
    Pct := '-';
    Exit;
  End;
  P := (Ok * 1000 + N Div 2) Div N;
  Pct := IStr(P Div 10) + ',' + IStr(P Mod 10) + ' %';
End;

{ --------------------------------------------------------- fichiers }

Function FStat(Name : String; Var Size : LongInt) : Boolean;
Var B : Array[0..63] Of Byte;
Begin
  FStat := False;
  If DosQueryPathInfo(Z(Name), 1, LongInt(@B), 24) <> 0 Then Exit;
  Size := B[12] + B[13] * 256 + B[14] * 65536 + B[15] * 16777216;
  FStat := True;
End;

Function FExists(Name : String) : Boolean;
Var Sz : LongInt;
Begin
  FExists := FStat(Name, Sz);
End;

Function FCreate(Name : String; Var H : LongInt) : Boolean;
Var A : LongInt;
Begin
  H := 0; A := 0;
  FCreate := DosOpen(Z(Name), LongInt(@H), LongInt(@A), 0, 0, $12, $41, 0) = 0;
End;

Function FWriteStr(H : LongInt; S : String) : Boolean;
Var W : LongInt;
Begin
  S := S + #13#10;
  W := 0;
  FWriteStr := (DosWrite(H, LongInt(@S[1]), Length(S), LongInt(@W)) = 0) And (W = Length(S));
End;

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

{ un fichier peut-il etre cree a la racine de D (C:\ ...) ? }
Function CanWrite(D : String) : Boolean;
Var H : LongInt;
Begin
  CanWrite := False;
  If FCreate(D + 'SUPPORT.TMP', H) Then
  Begin
    Dummy := DosClose(H);
    Dummy := DosDelete(Z(D + 'SUPPORT.TMP'));
    CanWrite := True;
  End;
End;

{ SUPPORT.CFG : celui qui existe, sinon C:\ (D:\ depuis le CD-ROM) }
Procedure PickFiles;
Var D : String;
Begin
  If FExists('C:\SUPPORT.CFG') Then D := 'C:\'
  Else If FExists('D:\SUPPORT.CFG') Then D := 'D:\'
  Else If (DriveFs('C:') <> 'CDFS') And CanWrite('C:\') Then D := 'C:\'
  Else D := 'D:\';
  CfgFile := D + 'SUPPORT.CFG';
  LogFile := D + 'SUPPORT.LOG';
End;

{ ligne ajoutee au journal SUPPORT.LOG (recommence au-dela de 512 Ko) }
Procedure FileLog(S : String);
Var H, A, P, Sz : LongInt;
Begin
  If LogFile = '' Then Exit;
  If FStat(LogFile, Sz) And (Sz > 524288) Then Dummy := DosDelete(Z(LogFile));
  H := 0; A := 0;
  If DosOpen(Z(LogFile), LongInt(@H), LongInt(@A), 0, 0, $11, $41, 0) <> 0 Then Exit;
  P := 0;
  Dummy := DosSetFilePtr(H, 0, 2, LongInt(@P));
  Dummy := FWriteStr(H, S);
  Dummy := DosClose(H);
End;

{ ------------------------------------------------- page de codes 850 }

Const
  Cp850U : Array[0..127] Of LongInt = (
    $00C7, $00FC, $00E9, $00E2, $00E4, $00E0, $00E5, $00E7, $00EA, $00EB, $00E8, $00EF, $00EE, $00EC, $00C4, $00C5,
    $00C9, $00E6, $00C6, $00F4, $00F6, $00F2, $00FB, $00F9, $00FF, $00D6, $00DC, $00F8, $00A3, $00D8, $00D7, $0192,
    $00E1, $00ED, $00F3, $00FA, $00F1, $00D1, $00AA, $00BA, $00BF, $00AE, $00AC, $00BD, $00BC, $00A1, $00AB, $00BB,
    $2591, $2592, $2593, $2502, $2524, $00C1, $00C2, $00C0, $00A9, $2563, $2551, $2557, $255D, $00A2, $00A5, $2510,
    $2514, $2534, $252C, $251C, $2500, $253C, $00E3, $00C3, $255A, $2554, $2569, $2566, $2560, $2550, $256C, $00A4,
    $00F0, $00D0, $00CA, $00CB, $00C8, $0131, $00CD, $00CE, $00CF, $2518, $250C, $2588, $2584, $00A6, $00CC, $2580,
    $00D3, $00DF, $00D4, $00D2, $00F5, $00D5, $00B5, $00FE, $00DE, $00DA, $00DB, $00D9, $00FD, $00DD, $00AF, $00B4,
    $00AD, $00B1, $2017, $00BE, $00B6, $00A7, $00F7, $00B8, $00B0, $00A8, $00B7, $00B9, $00B3, $00B2, $25A0, $00A0);

{ texte en page 850 vers UTF-8, dans le tampon P ; rend le nombre d'octets }
Function ToUtf8(S : String; P : LongInt) : LongInt;
Var K, N, C, U : LongInt;
Begin
  N := 0;
  For K := 1 To Length(S) Do
  Begin
    C := Ord(S[K]);
    If C < 128 Then
    Begin
      WrB(P + N, C);
      Inc(N);
    End
    Else
    Begin
      U := Cp850U[C - 128];
      If U < $800 Then
      Begin
        WrB(P + N, $C0 Or (U Shr 6)); WrB(P + N + 1, $80 Or (U And 63));
        N := N + 2;
      End
      Else
      Begin
        WrB(P + N, $E0 Or (U Shr 12)); WrB(P + N + 1, $80 Or ((U Shr 6) And 63)); WrB(P + N + 2, $80 Or (U And 63));
        N := N + 3;
      End;
    End;
  End;
  ToUtf8 := N;
End;

Function IsAscii(S : String) : Boolean;
Var K : LongInt;
Begin
  IsAscii := True;
  For K := 1 To Length(S) Do If Ord(S[K]) >= 128 Then IsAscii := False;
End;

{ ---------------------------------------------------------- Base64 }

Const
  B64 : String[64] = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/';

{ N octets en P vers Base64 (au plus 189 octets : 252 caracteres) }
Function Base64Of(P, N : LongInt) : String;
Var S : String; K, B0, B1, B2 : LongInt;
Begin
  S := '';
  K := 0;
  While (K < N) And (Length(S) < 248) Do
  Begin
    B0 := RdB(P + K);
    If K + 1 < N Then B1 := RdB(P + K + 1) Else B1 := 0;
    If K + 2 < N Then B2 := RdB(P + K + 2) Else B2 := 0;
    S := S + B64[(B0 Shr 2) + 1] + B64[(((B0 And 3) Shl 4) Or (B1 Shr 4)) + 1];
    If K + 1 < N Then S := S + B64[(((B1 And 15) Shl 2) Or (B2 Shr 6)) + 1] Else S := S + '=';
    If K + 2 < N Then S := S + B64[(B2 And 63) + 1] Else S := S + '=';
    K := K + 3;
  End;
  Base64Of := S;
End;

Function Base64Str(S : String) : String;
Begin
  If Length(S) > 189 Then S := Copy(S, 1, 189);
  Base64Str := Base64Of(LongInt(@S[1]), Length(S));
End;

{ sujet d'un courriel : ASCII tel quel, sinon =?UTF-8?B?...?= (RFC 2047) }
Function MimeWord(S : String) : String;
Var B : Array[0..599] Of Byte; N : LongInt;
Begin
  If IsAscii(S) Then
  Begin
    MimeWord := S;
    Exit;
  End;
  If Length(S) > 60 Then S := Copy(S, 1, 60);
  N := ToUtf8(S, LongInt(@B));
  MimeWord := '=?UTF-8?B?' + Base64Of(LongInt(@B), N) + '?=';
End;

{ ------------------------------------------------ masque du mot de passe }

Const
  MaskKey : String[32] = 'OS2-Zero/Support-24x7/cfg';

Function HexB(V : LongInt) : String;
Const Hx : String[16] = '0123456789ABCDEF';
Begin
  HexB := Hx[((V Shr 4) And 15) + 1] + Hx[(V And 15) + 1];
End;

Function MaskPass(S : String) : String;
Var K, V : LongInt; R : String;
Begin
  R := '';
  For K := 1 To MinL(Length(S), 120) Do
  Begin
    V := (Ord(S[K]) Xor Ord(MaskKey[((K - 1) Mod Length(MaskKey)) + 1]) Xor ((K * 37) And 255)) And 255;
    R := R + HexB(V);
  End;
  MaskPass := R;
End;

Function HexV(C : Char) : LongInt;
Begin
  HexV := Pos(UpCase(C), '0123456789ABCDEF') - 1;
End;

Function UnmaskPass(S : String) : String;
Var K, V, I : LongInt; R : String;
Begin
  R := '';
  K := 1; I := 1;
  While K + 1 <= Length(S) Do
  Begin
    If (HexV(S[K]) < 0) Or (HexV(S[K + 1]) < 0) Then Break;
    V := HexV(S[K]) * 16 + HexV(S[K + 1]);
    V := (V Xor Ord(MaskKey[((I - 1) Mod Length(MaskKey)) + 1]) Xor ((I * 37) And 255)) And 255;
    R := R + Chr(V);
    K := K + 2; Inc(I);
  End;
  UnmaskPass := R;
End;

{ ------------------------------------------------ files et verrou }

Procedure Lock;
Begin
  If Sem <> 0 Then Dummy := DosRequestMutexSem(Sem, -1);
End;

Procedure Unlock;
Begin
  If Sem <> 0 Then Dummy := DosReleaseMutexSem(Sem);
End;

{ ligne de journal venant de n'importe quel fil }
Procedure WkLog(S : String);
Begin
  If CliMode Then
  Begin
    WriteLn(S);
    Exit;
  End;
  Lock;
  If LCount >= MaxLogQ Then
  Begin
    LHead := (LHead + 1) Mod MaxLogQ;
    Dec(LCount);
  End;
  LogQ[(LHead + LCount) Mod MaxLogQ] := NowTime + '  ' + Copy(S, 1, 188);
  Inc(LCount);
  Unlock;
End;

Procedure PushRes(Kind, SiteId, Code, Ms : LongInt; Ok : Boolean; Msg : String);
Begin
  Lock;
  If RCount < MaxRes Then
  Begin
    Begin
      Ress[(RHead + RCount) Mod MaxRes].Kind := Kind;
      Ress[(RHead + RCount) Mod MaxRes].SiteId := SiteId;
      Ress[(RHead + RCount) Mod MaxRes].Code := Code;
      Ress[(RHead + RCount) Mod MaxRes].Ms := Ms;
      Ress[(RHead + RCount) Mod MaxRes].Ok := Ok;
      Ress[(RHead + RCount) Mod MaxRes].Msg := Copy(Msg, 1, 100);
    End;
    Inc(RCount);
  End;
  Unlock;
End;

{ ==================================================================== }
{ Reseau (fil de travail ; aussi la ligne de commande)                  }
{ ==================================================================== }

Function NetStart : Boolean;
Begin
  If Not NetOk Then NetOk := SockInit = 0;
  NetStart := NetOk;
End;

{ adresse IPv4 (ordre du reseau) de H ; 0 : introuvable }
Function ResolveHost(H : String) : LongInt;
Var B : Array[0..259] Of Byte; Ip, R : LongInt;
Begin
  PutZ(LongInt(@B), H);
  Ip := InetAddr(LongInt(@B));
  If (Ip = -1) Or (Ip = 0) Then
  Begin
    R := GetHostByName(LongInt(@B));
    If R = 0 Then Ip := 0
    Else Ip := RdL(RdL(RdL(R + 16)));
  End;
  ResolveHost := Ip;
End;

{ connexion TCP ; -1 en cas d'echec (Err : la raison) }
Function TcpOpen(H : String; Port : LongInt; Var Err : String) : LongInt;
Var A : Array[0..15] Of Byte; Ip, S, K, E : LongInt;
Begin
  TcpOpen := -1;
  Ip := ResolveHost(H);
  If Ip = 0 Then
  Begin
    Err := 'Nom introuvable (DNS) : ' + H;
    Exit;
  End;
  S := Socket(2, 1, 0);
  If S < 0 Then
  Begin
    Err := 'Impossible de cr'#130'er une socket';
    Exit;
  End;
  Lock; WkSock := S; Unlock;
  For K := 0 To 15 Do A[K] := 0;
  A[0] := 16; A[1] := 2; A[2] := (Port Shr 8) And 255; A[3] := Port And 255;
  WrL(LongInt(@A[4]), Ip);
  If Connect(S, LongInt(@A), 16) <> 0 Then
  Begin
    E := SockErrno;
    If E = 10061 Then Err := 'Connexion refus'#130'e (port ' + IStr(Port) + ')'
    Else If E = 10060 Then Err := 'Pas de r'#130'ponse du serveur (port ' + IStr(Port) + ')'
    Else If E = 10065 Then Err := 'H'#147'te injoignable'
    Else Err := 'Connexion impossible (erreur ' + IStr(E) + ')';
    Lock; WkSock := -1; Unlock;
    Dummy := SoClose(S);
    Exit;
  End;
  TcpOpen := S;
End;

Procedure TcpClose(S : LongInt);
Begin
  If TlsH > 0 Then Dummy := TlsClose(TlsH);
  TlsH := 0;
  Lock; WkSock := -1; Unlock;
  If S >= 0 Then Dummy := SoClose(S);
End;

{ poignee de main TLS sur la socket S }
Function TlsStart(S : LongInt; H : String; Var Err : String) : Boolean;
Var B : Array[0..259] Of Byte;
Begin
  PutZ(LongInt(@B), H);
  TlsH := TlsOpen(S, LongInt(@B));
  If TlsH <= 0 Then
  Begin
    TlsH := 0;
    B[0] := 0;
    Dummy := TlsError(LongInt(@B), 200);
    If WkAborted Then Err := 'D'#130'lai d'#130'pass'#130' pendant la poign'#130'e de main TLS'
    Else Err := 'Erreur TLS : ' + GetZ(LongInt(@B), 200);
    TlsStart := False;
  End
  Else TlsStart := True;
End;

{ envoi de N octets (TLS si la poignee est ouverte) }
Function NetSend(S, P, N : LongInt) : Boolean;
Var K, R : LongInt;
Begin
  NetSend := False;
  K := 0;
  While K < N Do
  Begin
    If TlsH > 0 Then R := TlsSend(TlsH, P + K, N - K) Else R := Send(S, P + K, N - K, 0);
    If R <= 0 Then Exit;
    K := K + R;
  End;
  NetSend := True;
End;

Function NetSendStr(S : LongInt; T : String) : Boolean;
Begin
  NetSendStr := NetSend(S, LongInt(@T[1]), Length(T));
End;

{ recevoir ce qui arrive avant l'echeance Deadline (KTicks) : >0 octets,
  0 fermeture, -1 erreur, -2 delai depasse }
Function NetRecv(S, P, Max, Deadline : LongInt) : LongInt;
Var Fs : Array[0..0] Of LongInt; R : LongInt;
Begin
  Repeat
    If WkAborted Then
    Begin
      NetRecv := -2;
      Exit;
    End;
    If KTicks - Deadline >= 0 Then
    Begin
      NetRecv := -2;
      Exit;
    End;
    If (TlsH > 0) And (TlsPending(TlsH) > 0) Then R := 1
    Else
    Begin
      Fs[0] := S;
      R := Select(LongInt(@Fs[0]), 1, 0, 0, 200);
    End;
    If R < 0 Then
    Begin
      NetRecv := -1;
      Exit;
    End;
  Until R > 0;
  If TlsH > 0 Then R := TlsRecv(TlsH, P, Max) Else R := Recv(S, P, Max, 0);
  If (R < 0) And WkAborted Then R := -2;
  If R < 0 Then
    If R <> -2 Then R := -1;
  NetRecv := R;
End;

{ ------------------------------------------------------ adresses }

{ schema://hote[:port]/chemin ; faux si le schema n'est ni http ni https }
Function SplitUrl(U : String; Var Tls : Boolean; Var Host : String; Var Port : LongInt; Var Path : String) : Boolean;
Var K, C : LongInt; Sc : String;
Begin
  SplitUrl := False;
  U := Trim(U);
  K := Pos('://', U);
  If K = 0 Then Exit;
  Sc := UpStr(Copy(U, 1, K - 1));
  If Sc = 'HTTP' Then Tls := False
  Else If Sc = 'HTTPS' Then Tls := True
  Else Exit;
  U := Copy(U, K + 3, 255);
  K := Pos('/', U);
  C := Pos('?', U);
  If (C > 0) And ((K = 0) Or (C < K)) Then
  Begin
    Host := Copy(U, 1, C - 1); Path := '/' + Copy(U, C, 255);
  End
  Else If K > 0 Then
  Begin
    Host := Copy(U, 1, K - 1); Path := Copy(U, K, 255);
  End
  Else
  Begin
    Host := U; Path := '/';
  End;
  K := Pos('#', Path);
  If K > 0 Then Path := Copy(Path, 1, K - 1);
  If Path = '' Then Path := '/';
  K := Pos('@', Host);
  If K > 0 Then Host := Copy(Host, K + 1, 255);
  If Tls Then Port := 443 Else Port := 80;
  K := Pos(':', Host);
  If K > 0 Then
  Begin
    Port := SVal(Copy(Host, K + 1, 10));
    Host := Copy(Host, 1, K - 1);
  End;
  If (Host = '') Or (Port <= 0) Or (Port > 65535) Then Exit;
  For K := 1 To Length(Host) Do
    If Host[K] <= ' ' Then Exit;
  SplitUrl := True;
End;

Function UrlOk(U : String) : Boolean;
Var T : Boolean; H, P : String; N : LongInt;
Begin
  UrlOk := SplitUrl(U, T, H, N, P);
End;

{ adresse de la redirection : absolue, "//hote/...", "/chemin" ou relative }
Function JoinUrl(Base, Loc : String) : String;
Var T : Boolean; H, P, Sc : String; N, K : LongInt;
Begin
  Loc := Trim(Loc);
  If Pos('://', Loc) > 0 Then
  Begin
    JoinUrl := Loc;
    Exit;
  End;
  If Not SplitUrl(Base, T, H, N, P) Then
  Begin
    JoinUrl := Loc;
    Exit;
  End;
  If T Then Sc := 'https://' Else Sc := 'http://';
  If ((N <> 80) Or T) And ((N <> 443) Or Not T) Then H := H + ':' + IStr(N);
  If Copy(Loc, 1, 2) = '//' Then JoinUrl := Copy(Sc, 1, Length(Sc) - 2) + Loc
  Else If Copy(Loc, 1, 1) = '/' Then JoinUrl := Sc + H + Loc
  Else
  Begin
    K := Pos('?', P);
    If K > 0 Then P := Copy(P, 1, K - 1);
    K := Length(P);
    While (K > 0) And (P[K] <> '/') Do Dec(K);
    JoinUrl := Sc + H + Copy(P, 1, K) + Loc;
  End;
End;

{ ------------------------------------------- recherche du texte (KMP) }

Procedure KmpInit(Expect : String);
Var B : Array[0..599] Of Byte; N, K, J : LongInt;
Begin
  N := ToUtf8(Expect, LongInt(@B));
  If N > 255 Then N := 255;
  KLen := N;
  For K := 0 To N - 1 Do KPat[K] := LowC(B[K]);
  If N > 0 Then KFail[0] := 0;
  J := 0;
  For K := 1 To N - 1 Do
  Begin
    While (J > 0) And (KPat[K] <> KPat[J]) Do J := KFail[J - 1];
    If KPat[K] = KPat[J] Then Inc(J);
    KFail[K] := J;
  End;
  KPos := 0;
End;

Procedure KmpFeed(P, L : LongInt);
Var K, C : LongInt;
Begin
  If HFound Or (KLen = 0) Then Exit;
  For K := 0 To L - 1 Do
  Begin
    C := LowC(RdB(P + K));
    While (KPos > 0) And (C <> KPat[KPos]) Do KPos := KFail[KPos - 1];
    If C = KPat[KPos] Then Inc(KPos);
    If KPos >= KLen Then
    Begin
      HFound := True;
      Exit;
    End;
  End;
End;

{ ------------------------------------------------- reponse HTTP }

{ contenu decode : compte et recherche }
Procedure Content(P, L : LongInt);
Begin
  If L <= 0 Then Exit;
  HBody := HBody + L;
  KmpFeed(P, L);
  If (HContLen >= 0) And Not HChunked And (HBody >= HContLen) Then HDone := True;
  If HBody >= MaxBody Then HDone := True;
End;

{ contenu "chunked" : taille hexadecimale, CR LF, octets, CR LF... }
Procedure BodyBytes(P, L : LongInt);
Var J, Q, K : LongInt;
Begin
  If Not HChunked Then
  Begin
    Content(P, L);
    Exit;
  End;
  J := 0;
  While (J < L) And Not HDone Do
  Begin
    Case CkState Of
      0 : Begin
            If RdB(P + J) = 10 Then
            Begin
              K := Pos(';', CkLine);
              If K > 0 Then CkLine := Copy(CkLine, 1, K - 1);
              CkLeft := 0;
              For K := 1 To Length(Trim(CkLine)) Do
                If HexV(Trim(CkLine)[K]) >= 0 Then CkLeft := CkLeft * 16 + HexV(Trim(CkLine)[K]);
              CkLine := '';
              If CkLeft = 0 Then
              Begin
                CkState := 3;
                HDone := True;
              End
              Else CkState := 1;
            End
            Else If (RdB(P + J) <> 13) And (Length(CkLine) < 60) Then CkLine := CkLine + Chr(RdB(P + J));
            Inc(J);
          End;
      1 : Begin
            Q := L - J;
            If Q > CkLeft Then Q := CkLeft;
            Content(P + J, Q);
            J := J + Q; CkLeft := CkLeft - Q;
            If CkLeft = 0 Then CkState := 2;
          End;
      2 : Begin
            If RdB(P + J) = 10 Then CkState := 0;
            Inc(J);
          End;
    Else
      J := L;
    End;
  End;
End;

Procedure HttpReset;
Begin
  HStatus := 0; HContLen := -1; HBody := 0; HChunked := False; HInBody := False; HFirst := True;
  HDone := False; HLine := ''; HLoc := ''; HReason := '';
  CkState := 0; CkLeft := 0; CkLine := '';
  KPos := 0;
End;

{ octets recus : en-tetes ligne par ligne, puis le contenu }
Procedure HttpBytes(P, N : LongInt; HeadReq : Boolean);
Var K, B : LongInt; U : String;
Begin
  K := 0;
  While (K < N) And Not HInBody Do
  Begin
    B := RdB(P + K);
    Inc(K);
    If B = 10 Then
    Begin
      If HFirst Then
      Begin
        HFirst := False;
        If UpStr(Copy(HLine, 1, 5)) = 'HTTP/' Then
        Begin
          HStatus := SVal(Copy(HLine, 10, 3));
          If HStatus < 0 Then HStatus := 0;
          HReason := Trim(Copy(HLine, 13, 60));
        End;
      End
      Else If HLine = '' Then
      Begin
        { 1xx (100 Continue) : une autre ligne d'etat suit }
        If (HStatus >= 100) And (HStatus < 200) Then HFirst := True
        Else
        Begin
          HInBody := True;
          If HeadReq Or (HStatus = 204) Or (HStatus = 304) Or (HContLen = 0) Then HDone := True;
        End;
      End
      Else
      Begin
        U := UpStr(HLine);
        If Copy(U, 1, 9) = 'LOCATION:' Then HLoc := Trim(Copy(HLine, 10, 240))
        Else If Copy(U, 1, 15) = 'CONTENT-LENGTH:' Then HContLen := SVal(Copy(HLine, 16, 20))
        Else If (Copy(U, 1, 18) = 'TRANSFER-ENCODING:') And (Pos('CHUNKED', U) > 0) Then HChunked := True;
      End;
      HLine := '';
    End
    Else If (B <> 13) And (Length(HLine) < 250) Then HLine := HLine + Chr(B);
  End;
  If HInBody And Not HDone And (K < N) Then BodyBytes(P + K, N - K);
End;

{ une requete GET ; vrai si une reponse complete (ou tronquee au-dela de
  MaxBody) est arrivee ; Err sinon }
Function HttpGet(Url : String; Deadline : LongInt; Var Err : String) : Boolean;
Var Tls : Boolean; Host, Path, Req, Hh : String; Port, S, N : LongInt;
Begin
  HttpGet := False;
  HttpReset;
  If Not SplitUrl(Url, Tls, Host, Port, Path) Then
  Begin
    Err := 'Adresse invalide (http:// ou https:// attendu)';
    Exit;
  End;
  S := TcpOpen(Host, Port, Err);
  If S < 0 Then Exit;
  TlsH := 0;
  If Tls Then
    If Not TlsStart(S, Host, Err) Then
    Begin
      TcpClose(S);
      Exit;
    End;
  If ((Port = 80) And Not Tls) Or ((Port = 443) And Tls) Then Hh := Host Else Hh := Host + ':' + IStr(Port);
  Req := 'GET ' + Copy(Path, 1, 200) + ' HTTP/1.1' + #13#10 + 'Host: ' + Hh + #13#10;
  If Not NetSendStr(S, Req) Or
     Not NetSendStr(S, 'User-Agent: Support24x7/' + AppVer + ' (OS2-Zero)' + #13#10 + 'Accept: */*' + #13#10 +
                       'Cache-Control: no-cache' + #13#10 + 'Connection: close' + #13#10 + #13#10) Then
  Begin
    Err := 'Envoi de la requ'#136'te impossible (connexion rompue)';
    TcpClose(S);
    Exit;
  End;
  Repeat
    N := NetRecv(S, LongInt(@RBuf), SizeOf(RBuf), Deadline);
    If N > 0 Then
    Begin
      If HInBody Then BodyBytes(LongInt(@RBuf), N) Else HttpBytes(LongInt(@RBuf), N, False);
    End;
  Until (N <= 0) Or HDone;
  TcpClose(S);
  If N = -2 Then
  Begin
    Err := 'D'#130'lai d'#130'pass'#130' (' + IStr(WkTimeout) + ' s)';
    If HStatus > 0 Then Err := Err + ', HTTP ' + IStr(HStatus);
    Exit;
  End;
  If HStatus = 0 Then
  Begin
    If N < 0 Then Err := 'Connexion interrompue' Else Err := 'R'#130'ponse vide ou invalide';
    Exit;
  End;
  If Not HInBody Then
  Begin
    Err := 'R'#130'ponse incompl'#138'te (en-t'#136'tes)';
    Exit;
  End;
  If (N < 0) And Not HDone Then
  Begin
    { fermeture brutale apres le debut du contenu : le code compte quand meme }
    If (HContLen >= 0) And (HBody < HContLen) Then
    Begin
      Err := 'Page incompl'#138'te (' + IStr(HBody) + ' octets sur ' + IStr(HContLen) + ')';
      Exit;
    End;
  End;
  HttpGet := True;
End;

{ verification d'un site : Code (0 sans reponse HTTP), Ms, Msg }
Function CheckSite(Url, Expect : String; Var Code, Ms : LongInt; Var Msg : String) : Boolean;
Var T0, Deadline, Redir : LongInt; Err, U : String; Again : Boolean;
Begin
  CheckSite := False;
  Code := 0; Ms := 0; Msg := '';
  If Not NetStart Then
  Begin
    Msg := 'R'#130'seau absent (TCP/IP n''est pas configur'#130')';
    Exit;
  End;
  KmpInit(Expect);
  HFound := KLen = 0;
  T0 := KTicks;
  Deadline := T0 + WkTimeout * 1000;
  U := Url;
  Redir := 0;
  Repeat
    Again := False;
    HFound := KLen = 0;
    If Not HttpGet(U, Deadline, Err) Then
    Begin
      Ms := KTicks - T0;
      Code := HStatus;
      Msg := Err;
      Exit;
    End;
    Code := HStatus;
    If (HStatus >= 300) And (HStatus < 400) And (HStatus <> 304) Then
    Begin
      If HLoc = '' Then
      Begin
        Ms := KTicks - T0;
        Msg := 'HTTP ' + IStr(HStatus) + ' : redirection sans adresse';
        Exit;
      End;
      Inc(Redir);
      If Redir > 5 Then
      Begin
        Ms := KTicks - T0;
        Msg := 'Trop de redirections (plus de 5)';
        Exit;
      End;
      U := JoinUrl(U, HLoc);
      Again := True;
    End;
  Until Not Again;
  Ms := KTicks - T0;
  If (HStatus >= 200) And (HStatus < 300) Then
  Begin
    If Not HFound Then
    Begin
      Msg := 'HTTP ' + IStr(HStatus) + ', texte attendu absent';
      If HBody >= MaxBody Then Msg := Msg + ' (256 premiers Ko)';
      Exit;
    End;
    Msg := 'HTTP ' + IStr(HStatus) + ' ' + Copy(HReason, 1, 30) + ', ' + IStr(HBody) + ' octets';
    If Redir > 0 Then Msg := Msg + ' (' + IStr(Redir) + ' redirection';
    If Redir > 1 Then Msg := Msg + 's';
    If Redir > 0 Then Msg := Msg + ')';
    CheckSite := True;
  End
  Else Msg := 'HTTP ' + IStr(HStatus) + ' ' + Copy(HReason, 1, 60);
End;

{ -------------------------------------------------------- SMTP }

Function LineRecv(S : LongInt; Var L : String) : Boolean;
Var B, N : LongInt;
Begin
  LineRecv := False;
  L := '';
  Repeat
    If LnPos >= LnLen Then
    Begin
      N := NetRecv(S, LongInt(@LnBuf), SizeOf(LnBuf), LnDeadline);
      If N <= 0 Then Exit;
      LnPos := 0; LnLen := N;
    End;
    B := LnBuf[LnPos];
    Inc(LnPos);
    If B = 10 Then
    Begin
      LineRecv := True;
      Exit;
    End;
    If (B <> 13) And (Length(L) < 250) Then L := L + Chr(B);
  Until False;
End;

Var
  CapTls, CapLogin, CapPlain : Boolean;

{ reponse du serveur (lignes "250-..." jusqu'a "250 ...") ; -1 : rien }
Function SmtpReply(S : LongInt; Var Txt : String) : LongInt;
Var L, U : String; C : LongInt;
Begin
  SmtpReply := -1;
  Txt := '';
  Repeat
    If Not LineRecv(S, L) Then
    Begin
      Txt := 'pas de r'#130'ponse (connexion ferm'#130'e ou d'#130'lai d'#130'pass'#130')';
      Exit;
    End;
    U := UpStr(L);
    If Pos('STARTTLS', U) = 5 Then CapTls := True;
    If Copy(U, 5, 4) = 'AUTH' Then
    Begin
      If Pos('LOGIN', U) > 0 Then CapLogin := True;
      If Pos('PLAIN', U) > 0 Then CapPlain := True;
    End;
    Txt := L;
  Until (Length(L) < 4) Or (L[4] <> '-');
  C := SVal(Copy(L, 1, 3));
  SmtpReply := C;
End;

Function SmtpCmd(S : LongInt; Cmd, Shown : String; Var Txt : String) : LongInt;
Begin
  SmtpCmd := -1;
  If Not NetSendStr(S, Cmd + #13#10) Then
  Begin
    Txt := 'connexion rompue (' + Shown + ')';
    Exit;
  End;
  SmtpCmd := SmtpReply(S, Txt);
End;

{ ligne du message : UTF-8 en quoted-printable (RFC 2045), coupures
  douces a 73 caracteres ; le point en tete est double }
Function SendQpLine(S : LongInt; T : String) : Boolean;
Var U : Array[0..599] Of Byte; N, K, C, O, Col : LongInt; Hx : String;
Begin
  N := ToUtf8(T, LongInt(@U));
  O := 0; Col := 0;
  For K := 0 To N - 1 Do
  Begin
    C := U[K];
    If Col >= 73 Then
    Begin
      SBuf[O] := Ord('='); SBuf[O + 1] := 13; SBuf[O + 2] := 10;
      O := O + 3; Col := 0;
    End;
    If (C = Ord('=')) Or (C >= 127) Or ((C = 32) And (K = N - 1)) Or ((C = 46) And (Col = 0)) Then
    Begin
      Hx := HexB(C);
      SBuf[O] := Ord('='); SBuf[O + 1] := Ord(Hx[1]); SBuf[O + 2] := Ord(Hx[2]);
      O := O + 3; Col := Col + 3;
    End
    Else
    Begin
      SBuf[O] := C;
      Inc(O); Inc(Col);
    End;
  End;
  SBuf[O] := 13; SBuf[O + 1] := 10;
  O := O + 2;
  SendQpLine := NetSend(S, LongInt(@SBuf), O);
End;

{ adresse nue : "Nom <a@b.c>" -> a@b.c }
Function BareAddr(A : String) : String;
Var K : LongInt;
Begin
  A := Trim(A);
  K := Pos('<', A);
  If K > 0 Then
  Begin
    A := Copy(A, K + 1, 200);
    K := Pos('>', A);
    If K > 0 Then A := Copy(A, 1, K - 1);
  End;
  BareAddr := Trim(A);
End;

Function MailOk(A : String) : Boolean;
Var P : LongInt;
Begin
  A := BareAddr(A);
  P := Pos('@', A);
  MailOk := (P > 1) And (P < Length(A)) And (Pos(' ', A) = 0) And (Length(A) <= 120);
End;

{ destinataires separes par des virgules ou des points-virgules }
Function NextAddr(Var L : String; Var A : String) : Boolean;
Var K : LongInt;
Begin
  NextAddr := False;
  Repeat
    L := Trim(L);
    If L = '' Then Exit;
    K := 1;
    While (K <= Length(L)) And (L[K] <> ',') And (L[K] <> ';') Do Inc(K);
    A := BareAddr(Copy(L, 1, K - 1));
    L := Copy(L, K + 1, 255);
  Until A <> '';
  NextAddr := True;
End;

{ envoi du courriel du travail J avec les reglages copies WkSm* }
Function SmtpSend(Var J : TJob; Var Err : String) : Boolean;
Var S, C, K, N : LongInt; Txt, L, A, Who : String; Nr : LongInt; Ub : Array[0..599] Of Byte;
Begin
  SmtpSend := False;
  Err := '';
  If Not NetStart Then
  Begin
    Err := 'R'#130'seau absent (TCP/IP n''est pas configur'#130')';
    Exit;
  End;
  If WkSmHost = '' Then
  Begin
    Err := 'Serveur SMTP non configur'#130' (Options > Param'#138'tres)';
    Exit;
  End;
  If Not MailOk(WkSmFrom) Then
  Begin
    Err := 'Adresse de l''exp'#130'diteur invalide';
    Exit;
  End;
  L := WkSmTo;
  If Not NextAddr(L, A) Then
  Begin
    Err := 'Aucun destinataire';
    Exit;
  End;
  LnPos := 0; LnLen := 0;
  LnDeadline := KTicks + 60000;
  CapTls := False; CapLogin := False; CapPlain := False;
  WkLog('SMTP : connexion '#133' ' + WkSmHost + ':' + IStr(WkSmPort));
  S := TcpOpen(WkSmHost, WkSmPort, Err);
  If S < 0 Then
  Begin
    Err := 'SMTP : ' + Err;
    Exit;
  End;
  TlsH := 0;
  If WkSmSec = 2 Then
    If Not TlsStart(S, WkSmHost, Err) Then
    Begin
      Err := 'SMTP : ' + Err;
      TcpClose(S);
      Exit;
    End;
  C := SmtpReply(S, Txt);
  If C <> 220 Then
  Begin
    If C < 0 Then Err := 'SMTP : pas d''accueil du serveur' Else Err := 'SMTP : accueil refus'#130' : ' + Txt;
    TcpClose(S);
    Exit;
  End;
  Who := 'os2-zero';
  C := SmtpCmd(S, 'EHLO ' + Who, 'EHLO', Txt);
  If C <> 250 Then C := SmtpCmd(S, 'HELO ' + Who, 'HELO', Txt);
  If C <> 250 Then
  Begin
    Err := 'SMTP : EHLO refus'#130' : ' + Txt;
    TcpClose(S);
    Exit;
  End;
  If WkSmSec = 1 Then
  Begin
    If Not CapTls Then
    Begin
      Err := 'SMTP : le serveur n''offre pas STARTTLS';
      Dummy := SmtpCmd(S, 'QUIT', 'QUIT', Txt);
      TcpClose(S);
      Exit;
    End;
    C := SmtpCmd(S, 'STARTTLS', 'STARTTLS', Txt);
    If C <> 220 Then
    Begin
      Err := 'SMTP : STARTTLS refus'#130' : ' + Txt;
      TcpClose(S);
      Exit;
    End;
    LnPos := 0; LnLen := 0;
    If Not TlsStart(S, WkSmHost, Err) Then
    Begin
      Err := 'SMTP : ' + Err;
      TcpClose(S);
      Exit;
    End;
    If (TlsInfo(TlsH) Shr 16) = $0304 Then WkLog('SMTP : STARTTLS, TLS 1.3') Else WkLog('SMTP : STARTTLS, TLS 1.2');
    CapTls := False; CapLogin := False; CapPlain := False;
    C := SmtpCmd(S, 'EHLO ' + Who, 'EHLO', Txt);
    If C <> 250 Then
    Begin
      Err := 'SMTP : EHLO (TLS) refus'#130' : ' + Txt;
      TcpClose(S);
      Exit;
    End;
  End
  Else If WkSmSec = 2 Then
  Begin
    If (TlsInfo(TlsH) Shr 16) = $0304 Then WkLog('SMTP : TLS 1.3 direct') Else WkLog('SMTP : TLS 1.2 direct');
  End;
  { authentification : le mot de passe ne va jamais au journal }
  If WkSmAuth > 0 Then
  Begin
    If (WkSmSec = 0) Then WkLog('SMTP : attention, identifiants envoy'#130's sans chiffrement');
    If WkSmAuth = 1 Then
    Begin
      C := SmtpCmd(S, 'AUTH LOGIN', 'AUTH LOGIN', Txt);
      If C = 334 Then C := SmtpCmd(S, Base64Str(WkSmUser), 'utilisateur', Txt);
      If C = 334 Then C := SmtpCmd(S, Base64Str(WkSmPass), 'mot de passe', Txt);
    End
    Else
    Begin
      N := 0;
      Ub[N] := 0; Inc(N);
      For K := 1 To Length(WkSmUser) Do
      Begin
        Ub[N] := Ord(WkSmUser[K]); Inc(N);
      End;
      Ub[N] := 0; Inc(N);
      For K := 1 To Length(WkSmPass) Do
      Begin
        Ub[N] := Ord(WkSmPass[K]); Inc(N);
      End;
      If N > 189 Then N := 189;
      C := SmtpCmd(S, 'AUTH PLAIN ' + Base64Of(LongInt(@Ub), N), 'AUTH PLAIN', Txt);
      For K := 0 To N - 1 Do Ub[K] := 0;
    End;
    If C <> 235 Then
    Begin
      Err := 'SMTP : authentification refus'#130'e : ' + Txt;
      Dummy := SmtpCmd(S, 'QUIT', 'QUIT', Txt);
      TcpClose(S);
      Exit;
    End;
    If WkSmAuth = 1 Then WkLog('SMTP : AUTH LOGIN : identifiants envoy'#130's, accept'#130's')
    Else WkLog('SMTP : AUTH PLAIN : identifiants envoy'#130's, accept'#130's');
  End;
  C := SmtpCmd(S, 'MAIL FROM:<' + BareAddr(WkSmFrom) + '>', 'MAIL FROM', Txt);
  If C <> 250 Then
  Begin
    Err := 'SMTP : exp'#130'diteur refus'#130' : ' + Txt;
    Dummy := SmtpCmd(S, 'QUIT', 'QUIT', Txt);
    TcpClose(S);
    Exit;
  End;
  L := WkSmTo; Nr := 0;
  While NextAddr(L, A) Do
  Begin
    C := SmtpCmd(S, 'RCPT TO:<' + A + '>', 'RCPT TO', Txt);
    If (C = 250) Or (C = 251) Then Inc(Nr)
    Else WkLog('SMTP : destinataire ' + A + ' refus'#130' : ' + Copy(Txt, 1, 80));
  End;
  If Nr = 0 Then
  Begin
    Err := 'SMTP : aucun destinataire accept'#130;
    Dummy := SmtpCmd(S, 'QUIT', 'QUIT', Txt);
    TcpClose(S);
    Exit;
  End;
  C := SmtpCmd(S, 'DATA', 'DATA', Txt);
  If C <> 354 Then
  Begin
    Err := 'SMTP : DATA refus'#130' : ' + Txt;
    TcpClose(S);
    Exit;
  End;
  { en-tetes }
  Txt := 'From: Support 24x7 <' + BareAddr(WkSmFrom) + '>' + #13#10 + 'To: ' + Copy(WkSmTo, 1, 200) + #13#10;
  If Not NetSendStr(S, Txt) Then Err := 'SMTP : connexion rompue (en-t'#136'tes)';
  Txt := 'Subject: ' + MimeWord(J.Subj) + #13#10;
  If (Err = '') And Not NetSendStr(S, Txt) Then Err := 'SMTP : connexion rompue (en-t'#136'tes)';
  Txt := 'Date: ' + MailDate + #13#10 + 'Message-ID: <' + IStr(KTicks) + '.' + IStr(MailsSent + MailsFailed) +
         '@support24x7.os2-zero>' + #13#10 + 'MIME-Version: 1.0' + #13#10;
  If (Err = '') And Not NetSendStr(S, Txt) Then Err := 'SMTP : connexion rompue (en-t'#136'tes)';
  Txt := 'Content-Type: text/plain; charset=UTF-8' + #13#10 + 'Content-Transfer-Encoding: quoted-printable' + #13#10 +
         'X-Mailer: Support 24x7 ' + AppVer + ' (OS2-Zero)' + #13#10 + #13#10;
  If (Err = '') And Not NetSendStr(S, Txt) Then Err := 'SMTP : connexion rompue (en-t'#136'tes)';
  For K := 0 To J.NBody - 1 Do
    If (Err = '') And Not SendQpLine(S, J.Body[K]) Then Err := 'SMTP : connexion rompue (message)';
  If Err = '' Then
  Begin
    C := SmtpCmd(S, '.', 'fin du message', Txt);
    If C <> 250 Then Err := 'SMTP : message refus'#130' : ' + Txt;
  End;
  If Err <> '' Then
  Begin
    TcpClose(S);
    Exit;
  End;
  WkLog('SMTP : message accept'#130' : ' + Copy(Txt, 1, 100));
  Dummy := SmtpCmd(S, 'QUIT', 'QUIT', Txt);
  TcpClose(S);
  SmtpSend := True;
End;

{ ------------------------------------------------- fil de travail }

{ travail suivant : un courriel d'abord (une alerte n'attend pas la fin
  du tour), sinon une verification ; a appeler sous le verrou }
Function TakeJob(Var J : TJob) : Boolean;
Begin
  TakeJob := True;
  If MCount > 0 Then
  Begin
    J := MJobs[MHead];
    MHead := (MHead + 1) Mod MaxMail;
    Dec(MCount);
  End
  Else If JCount > 0 Then
  Begin
    J := Jobs[JHead];
    JHead := (JHead + 1) Mod MaxJobs;
    Dec(JCount);
  End
  Else TakeJob := False;
End;

Procedure WkTakeSettings;
Begin
  WkTimeout := OptTimeout;
  WkSmHost := SmHost; WkSmUser := SmUser; WkSmPass := SmPass; WkSmFrom := SmFrom; WkSmTo := SmTo;
  WkSmPort := SmPort; WkSmSec := SmSec; WkSmAuth := SmAuth;
End;

Procedure DoJob;
Var Code, Ms : LongInt; Msg, Err : String; Ok : Boolean;
Begin
  If WJob.Kind = jkCheck Then
  Begin
    Ok := CheckSite(WJob.Url, WJob.Expect, Code, Ms, Msg);
    PushRes(jkCheck, WJob.SiteId, Code, Ms, Ok, Msg);
  End
  Else
  Begin
    Ok := SmtpSend(WJob, Err);
    If Ok Then Msg := WJob.Subj Else Msg := Err;
    PushRes(jkMail, WJob.SiteId, 0, 0, Ok, Msg);
  End;
  WkSmPass := '';
End;

Function Worker(P : LongInt) : LongInt;
Var Have : Boolean;
Begin
  Worker := 0;
  While Not WkQuit Do
  Begin
    Lock;
    Have := TakeJob(WJob);
    If Have Then
    Begin
      WkTakeSettings;
      WkActive := True; WkAborted := False; WkStart := KTicks; WkKind := WJob.Kind; WkSite := WJob.SiteId;
      If WJob.Kind = jkCheck Then WkLimit := OptTimeout * 1000 + 3000 Else WkLimit := 70000;
    End;
    Unlock;
    If Not Have Then Dummy := DosSleep(150)
    Else
    Begin
      DoJob;
      Lock;
      WkActive := False;
      Unlock;
      If Client <> 0 Then Dummy := WinPostMsg(Client, WM_WAKE, 0, 0);
    End;
  End;
  WkAlive := False;
End;

{ ==================================================================== }
{ Configuration                                                         }
{ ==================================================================== }

Procedure SiteClear(Var T : TSite);
Var K : LongInt;
Begin
  T.State := stUnknown; T.Busy := False;
  T.LastCode := 0; T.LastMs := 0; T.Fails := 0; T.Checks := 0; T.OkN := 0; T.SumMs := 0;
  T.LastTime := ''; T.LastMsg := ''; T.DownSince := ''; T.DownTick := 0; T.LastDown := '';
  For K := 0 To HistN - 1 Do
  Begin
    T.HMs[K] := 0; T.HOk[K] := 0; T.HTm[K] := '';
  End;
  T.HCnt := 0; T.HPos := 0;
End;

Function AddSite(On_ : Boolean; Nm, U, Ex : String) : LongInt;
Begin
  AddSite := -1;
  If NSites >= MaxSites Then Exit;
  SiteClear(Sites[NSites]);
  Sites[NSites].Id := NextId; Inc(NextId);
  Sites[NSites].On_ := On_;
  Sites[NSites].Name := Copy(Nm, 1, 40);
  Sites[NSites].Url := Copy(U, 1, 200);
  Sites[NSites].Expect := Copy(Ex, 1, 60);
  AddSite := NSites;
  Inc(NSites);
End;

Procedure Defaults;
Begin
  OptInterval := 60; OptTimeout := 15; OptFails := 2; OptBack := True; OptAuto := True;
  SmHost := ''; SmPort := 587; SmSec := 1; SmAuth := 1; SmUser := ''; SmPass := '';
  SmFrom := 'support24x7@exemple.com'; SmTo := 'alerte@exemple.com';
End;

Procedure Clamp;
Begin
  If (OptInterval < 10) Or (OptInterval > 86400) Then OptInterval := 60;
  If (OptTimeout < 2) Or (OptTimeout > 120) Then OptTimeout := 15;
  If (OptFails < 1) Or (OptFails > 20) Then OptFails := 2;
  If (SmPort <= 0) Or (SmPort > 65535) Then SmPort := 587;
  If (SmSec < 0) Or (SmSec > 2) Then SmSec := 1;
  If (SmAuth < 0) Or (SmAuth > 2) Then SmAuth := 1;
End;

{ un champ de la ligne Site=actif|nom|adresse|texte }
Function Field(Var L : String) : String;
Var K : LongInt;
Begin
  K := Pos('|', L);
  If K = 0 Then
  Begin
    Field := L;
    L := '';
  End
  Else
  Begin
    Field := Copy(L, 1, K - 1);
    L := Copy(L, K + 1, 255);
  End;
End;

Procedure CfgLine(L : String);
Var K : LongInt; Key, V, A, B : String;
Begin
  K := Pos('=', L);
  If (K = 0) Or (Copy(L, 1, 1) = ';') Or (Copy(L, 1, 1) = '#') Then Exit;
  Key := UpStr(Trim(Copy(L, 1, K - 1)));
  V := Copy(L, K + 1, 255);
  If Key = 'INTERVALLE' Then OptInterval := SVal(V)
  Else If Key = 'DELAI' Then OptTimeout := SVal(V)
  Else If Key = 'ECHECS' Then OptFails := SVal(V)
  Else If Key = 'RETOUR' Then OptBack := Trim(V) <> '0'
  Else If Key = 'DEMARRAGE' Then OptAuto := Trim(V) <> '0'
  Else If Key = 'SMTPSERVEUR' Then SmHost := Trim(V)
  Else If Key = 'SMTPPORT' Then SmPort := SVal(V)
  Else If Key = 'SMTPSECURITE' Then SmSec := SVal(V)
  Else If Key = 'SMTPAUTH' Then SmAuth := SVal(V)
  Else If Key = 'SMTPUTILISATEUR' Then SmUser := Trim(V)
  Else If Key = 'SMTPMOTPASSE' Then SmPass := UnmaskPass(Trim(V))
  Else If Key = 'EXPEDITEUR' Then SmFrom := Trim(V)
  Else If Key = 'DESTINATAIRES' Then SmTo := Trim(V)
  Else If Key = 'SITE' Then
  Begin
    A := Field(V); B := V;
    Dummy := AddSite(Trim(A) <> '0', B, '', '');
  End
  Else If (Key = 'ADRESSE') And (NSites > 0) Then Sites[NSites - 1].Url := Copy(Trim(V), 1, 200)
  Else If (Key = 'ATTENDU') And (NSites > 0) Then Sites[NSites - 1].Expect := Copy(V, 1, 60);
End;

Procedure LoadCfg;
Var H, A, N, K : LongInt; L : String;
Begin
  Defaults;
  NSites := 0;
  H := 0; A := 0;
  If DosOpen(Z(CfgFile), LongInt(@H), LongInt(@A), 0, 0, 1, $40, 0) = 0 Then
  Begin
    N := 0;
    Dummy := DosRead(H, LongInt(@FileBuf), SizeOf(FileBuf), LongInt(@N));
    Dummy := DosClose(H);
    L := '';
    For K := 0 To N - 1 Do
    Begin
      If FileBuf[K] = 10 Then
      Begin
        CfgLine(L);
        L := '';
      End
      Else If (FileBuf[K] <> 13) And (Length(L) < 255) Then L := L + Chr(FileBuf[K]);
    End;
    If L <> '' Then CfgLine(L);
    { sites sans adresse valide : retires }
    K := 0;
    While K < NSites Do
      If UrlOk(Sites[K].Url) Then Inc(K)
      Else
      Begin
        For N := K To NSites - 2 Do Sites[N] := Sites[N + 1];
        Dec(NSites);
      End;
  End
  Else
  Begin
    { premiere fois : un exemple, le site d'OS2-Zero de l'auteur }
    Dummy := AddSite(True, 'Gladir.com (exemple)', 'https://www.gladir.com/', '');
  End;
  Clamp;
End;

Function B01(B : Boolean) : String;
Begin
  If B Then B01 := '1' Else B01 := '0';
End;

Function SaveCfg : Boolean;
Var H, K : LongInt; Ok : Boolean;
Begin
  SaveCfg := False;
  If Not FCreate(CfgFile, H) Then Exit;
  Ok := FWriteStr(H, '; Support 24x7 (OS2-Zero) : configuration');
  Ok := Ok And FWriteStr(H, 'Intervalle=' + IStr(OptInterval));
  Ok := Ok And FWriteStr(H, 'Delai=' + IStr(OptTimeout));
  Ok := Ok And FWriteStr(H, 'Echecs=' + IStr(OptFails));
  Ok := Ok And FWriteStr(H, 'Retour=' + B01(OptBack));
  Ok := Ok And FWriteStr(H, 'Demarrage=' + B01(OptAuto));
  Ok := Ok And FWriteStr(H, 'SmtpServeur=' + SmHost);
  Ok := Ok And FWriteStr(H, 'SmtpPort=' + IStr(SmPort));
  Ok := Ok And FWriteStr(H, 'SmtpSecurite=' + IStr(SmSec));
  Ok := Ok And FWriteStr(H, 'SmtpAuth=' + IStr(SmAuth));
  Ok := Ok And FWriteStr(H, 'SmtpUtilisateur=' + SmUser);
  Ok := Ok And FWriteStr(H, 'SmtpMotPasse=' + MaskPass(SmPass));
  Ok := Ok And FWriteStr(H, 'Expediteur=' + SmFrom);
  Ok := Ok And FWriteStr(H, 'Destinataires=' + SmTo);
  For K := 0 To NSites - 1 Do
  Begin
    Ok := Ok And FWriteStr(H, 'Site=' + B01(Sites[K].On_) + '|' + Sites[K].Name);
    Ok := Ok And FWriteStr(H, 'Adresse=' + Sites[K].Url);
    If Sites[K].Expect <> '' Then Ok := Ok And FWriteStr(H, 'Attendu=' + Sites[K].Expect);
  End;
  Dummy := DosClose(H);
  SaveCfg := Ok;
End;

{ ==================================================================== }
{ Surveillance (fil de la fenetre)                                      }
{ ==================================================================== }

Procedure Redraw;
Begin
  If CliMode Or (Client = 0) Then Exit;
  If DlgFr <> 0 Then NeedPaint := True
  Else Dummy := WinInvalidateRect(Client, 0, 0);
End;

{ lignes de journal : liste de la fenetre et SUPPORT.LOG }
{ un element de liste de PMWIN garde 63 caracteres : une longue ligne
  est coupee a un espace, la suite en retrait sous l'heure }
Procedure UiLine(S : String);
Var N, K : LongInt; First : Boolean;
Begin
  If LogHw = 0 Then Exit;
  First := True;
  Repeat
    If Not First Then S := '          ' + S;
    If Length(S) > 62 Then
    Begin
      K := 62;
      While (K > 30) And (S[K] <> ' ') Do Dec(K);
      If K <= 30 Then K := 62;
    End
    Else K := Length(S);
    N := WinSendMsg(LogHw, LM_QUERYITEMCOUNT, 0, 0);
    If N > 200 Then Dummy := WinSendMsg(LogHw, LM_DELETEITEM, 0, 0);
    Dummy := WinSendMsg(LogHw, LM_INSERTITEM, LIT_END, Z(Copy(S, 1, K)));
    S := Trim(Copy(S, K + 1, 255));
    First := False;
  Until S = '';
  N := WinSendMsg(LogHw, LM_QUERYITEMCOUNT, 0, 0);
  Dummy := WinSendMsg(LogHw, LM_SETTOPINDEX, MaxL(0, N - 5), 0);
End;

Procedure DrainLog;
Var S : String; Have : Boolean; K : LongInt;
Begin
  Repeat
    Lock;
    Have := LCount > 0;
    If Have Then
    Begin
      S := LogQ[LHead];
      LHead := (LHead + 1) Mod MaxLogQ;
      Dec(LCount);
    End;
    Unlock;
    If Have Then
    Begin
      FileLog(Copy(NowStamp, 1, 10) + ' ' + S);
      If DlgFr <> 0 Then
      Begin
        If UiN < 200 Then
        Begin
          UiQ[UiN] := S;
          Inc(UiN);
        End;
      End
      Else UiLine(S);
    End;
  Until Not Have;
  If (DlgFr = 0) And (UiN > 0) Then
  Begin
    For K := 0 To UiN - 1 Do UiLine(UiQ[K]);
    UiN := 0;
  End;
End;

Procedure Log(S : String);
Begin
  WkLog(S);
  If Not CliMode Then DrainLog;
End;

Function FindSite(Id : LongInt) : LongInt;
Var K : LongInt;
Begin
  FindSite := -1;
  For K := 0 To NSites - 1 Do
    If Sites[K].Id = Id Then FindSite := K;
End;

Function QueueJob(Var J : TJob) : Boolean;
Begin
  Lock;
  If J.Kind = jkMail Then
  Begin
    QueueJob := MCount < MaxMail;
    If MCount < MaxMail Then
    Begin
      MJobs[(MHead + MCount) Mod MaxMail] := J;
      Inc(MCount);
    End;
  End
  Else
  Begin
    QueueJob := JCount < MaxJobs;
    If JCount < MaxJobs Then
    Begin
      Jobs[(JHead + JCount) Mod MaxJobs] := J;
      Inc(JCount);
    End;
  End;
  Unlock;
End;

Procedure QueueCheck(I : LongInt);
Var J : TJob;
Begin
  If (I < 0) Or (I >= NSites) Or Sites[I].Busy Then Exit;
  J.Kind := jkCheck; J.SiteId := Sites[I].Id; J.Url := Sites[I].Url; J.Expect := Sites[I].Expect;
  J.Subj := ''; J.NBody := 0;
  If QueueJob(J) Then Sites[I].Busy := True;
End;

Procedure QueueRound;
Var K : LongInt;
Begin
  RoundStart := KTicks;
  For K := 0 To NSites - 1 Do
    If Sites[K].On_ Then QueueCheck(K);
  NextRound := KTicks + OptInterval * 1000;
  Redraw;
End;

Function MailReady : Boolean;
Begin
  MailReady := (SmHost <> '') And MailOk(SmFrom) And (Trim(SmTo) <> '');
End;

Procedure MailAdd(Var J : TJob; S : String);
Begin
  If J.NBody < MailLines Then
  Begin
    J.Body[J.NBody] := Copy(S, 1, 200);
    Inc(J.NBody);
  End;
End;

{ Kind : 1 panne, 2 retour, 3 essai }
Procedure QueueMail(Kind, I : LongInt);
Var J : TJob; Nm : String;
Begin
  If Not MailReady Then
  Begin
    If Kind <> 3 Then Log('Courriel non envoy'#130' : serveur SMTP, exp'#130'diteur ou destinataire non configur'#130's')
    Else Log('Courriel d''essai impossible : configurez le serveur SMTP (Options > Param'#138'tres)');
    Exit;
  End;
  J.Kind := jkMail; J.SiteId := -1; J.Url := ''; J.Expect := ''; J.NBody := 0;
  If (I >= 0) And (I < NSites) Then
  Begin
    J.SiteId := Sites[I].Id;
    Nm := Sites[I].Name;
    If Nm = '' Then Nm := Sites[I].Url;
  End;
  Case Kind Of
    1 : Begin
          J.Subj := '[Support 24x7] PANNE : ' + Copy(Nm, 1, 60);
          MailAdd(J, 'Support 24x7 (OS2-Zero) a d'#130'tect'#130' une panne.');
          MailAdd(J, '');
          MailAdd(J, 'Site          : ' + Nm);
          MailAdd(J, 'Adresse       : ' + Sites[I].Url);
          MailAdd(J, 'En panne depuis : ' + Sites[I].DownSince);
          MailAdd(J, 'Dernier r'#130'sultat : ' + Sites[I].LastMsg);
          If Sites[I].LastCode > 0 Then MailAdd(J, 'Code HTTP     : ' + IStr(Sites[I].LastCode));
          MailAdd(J, 'Temps         : ' + IStr(Sites[I].LastMs) + ' ms');
          MailAdd(J, #144'checs cons'#130'cutifs : ' + IStr(Sites[I].Fails));
          MailAdd(J, 'Disponibilit'#130' : ' + Pct(Sites[I].OkN, Sites[I].Checks) + ' (' + IStr(Sites[I].Checks) +
                  ' v'#130'rifications)');
          MailAdd(J, '');
          If OptBack Then MailAdd(J, 'V'#130'rification toutes les ' + IStr(OptInterval) + ' s ; un courriel suivra au retour du site.')
          Else MailAdd(J, 'V'#130'rification toutes les ' + IStr(OptInterval) + ' s.');
        End;
    2 : Begin
          J.Subj := '[Support 24x7] RETOUR : ' + Copy(Nm, 1, 60);
          MailAdd(J, 'Support 24x7 (OS2-Zero) : le site r'#130'pond de nouveau correctement.');
          MailAdd(J, '');
          MailAdd(J, 'Site          : ' + Nm);
          MailAdd(J, 'Adresse       : ' + Sites[I].Url);
          MailAdd(J, 'Panne         : ' + Sites[I].LastDown);
          MailAdd(J, 'R'#130'sultat      : ' + Sites[I].LastMsg + ' (' + IStr(Sites[I].LastMs) + ' ms)');
          MailAdd(J, 'Disponibilit'#130' : ' + Pct(Sites[I].OkN, Sites[I].Checks) + ' (' + IStr(Sites[I].Checks) +
                  ' v'#130'rifications)');
        End;
  Else
    Begin
      J.Subj := '[Support 24x7] Courriel d''essai';
      MailAdd(J, 'Ceci est un courriel d''essai de Support 24x7 (OS2-Zero).');
      MailAdd(J, '');
      MailAdd(J, 'Si vous le lisez, les alertes de panne vous parviendront.');
      MailAdd(J, 'Serveur SMTP  : ' + SmHost + ':' + IStr(SmPort));
      MailAdd(J, 'Sites surveill'#130's : ' + IStr(NSites) + ', toutes les ' + IStr(OptInterval) + ' s');
      MailAdd(J, 'Envoy'#130' le    : ' + NowStamp);
    End;
  End;
  MailAdd(J, '');
  MailAdd(J, '-- ');
  MailAdd(J, 'Support 24x7 ' + AppVer + ' - OS2-Zero');
  If QueueJob(J) Then Log('Courriel en file : ' + J.Subj)
  Else Log('File pleine : courriel abandonn'#130);
End;

{ resultat d'une verification : chiffres, etat, alertes }
Procedure ApplyCheck(Var R : TRes);
Var I : LongInt; Nm : String;
Begin
  I := FindSite(R.SiteId);
  If I < 0 Then Exit;
  Sites[I].Busy := False;
  Sites[I].LastCode := R.Code; Sites[I].LastMs := R.Ms; Sites[I].LastMsg := R.Msg;
  Sites[I].LastTime := NowTime;
  Inc(Sites[I].Checks);
  Sites[I].HMs[Sites[I].HPos] := R.Ms;
  If R.Ok Then Sites[I].HOk[Sites[I].HPos] := 1 Else Sites[I].HOk[Sites[I].HPos] := 2;
  Sites[I].HTm[Sites[I].HPos] := Copy(Sites[I].LastTime, 1, 5);
  Sites[I].HPos := (Sites[I].HPos + 1) Mod HistN;
  If Sites[I].HCnt < HistN Then Inc(Sites[I].HCnt);
  Nm := Sites[I].Name;
  If R.Ok Then
  Begin
    Inc(Sites[I].OkN);
    Sites[I].SumMs := Sites[I].SumMs + R.Ms;
    If Sites[I].State = stDown Then
    Begin
      Sites[I].LastDown := Sites[I].DownSince + ', ' + Dur(KTicks - Sites[I].DownTick);
      Log('RETOUR : ' + Nm + ' r'#130'pond (' + R.Msg + ', ' + IStr(R.Ms) + ' ms) apr'#138's ' +
          Dur(KTicks - Sites[I].DownTick) + ' de panne');
      Sites[I].State := stUp;
      Sites[I].Fails := 0;
      If OptBack Then QueueMail(2, I);
    End
    Else
    Begin
      If Sites[I].State <> stUp Then Log(Nm + ' : en ligne (' + R.Msg + ', ' + IStr(R.Ms) + ' ms)');
      Sites[I].State := stUp;
      Sites[I].Fails := 0;
    End;
  End
  Else
  Begin
    Inc(Sites[I].Fails);
    If Sites[I].State = stDown Then
    Begin
      { toujours en panne : rien de nouveau a dire, sauf si la raison change }
    End
    Else If Sites[I].Fails >= OptFails Then
    Begin
      Sites[I].State := stDown;
      Sites[I].DownSince := NowStamp;
      Sites[I].DownTick := KTicks;
      Log('PANNE : ' + Nm + ' - ' + R.Msg + ' (' + IStr(Sites[I].Fails) + ' '#130'chec(s) cons'#130'cutif(s))');
      QueueMail(1, I);
    End
    Else
    Begin
      Sites[I].State := stFail;
      Log(Nm + ' : '#130'chec ' + IStr(Sites[I].Fails) + '/' + IStr(OptFails) + ' - ' + R.Msg);
    End;
  End;
End;

Procedure DrainRes;
Var R : TRes; Have, Any : Boolean;
Begin
  Any := False;
  Repeat
    Lock;
    Have := RCount > 0;
    If Have Then
    Begin
      R := Ress[RHead];
      RHead := (RHead + 1) Mod MaxRes;
      Dec(RCount);
    End;
    Unlock;
    If Have Then
    Begin
      Any := True;
      If R.Kind = jkCheck Then ApplyCheck(R)
      Else If R.Ok Then
      Begin
        Inc(MailsSent);
        Log('Courriel envoy'#130' : ' + R.Msg);
      End
      Else
      Begin
        Inc(MailsFailed);
        Log('Courriel NON envoy'#130' : ' + R.Msg);
      End;
    End;
  Until Not Have;
  If Any Then Redraw;
End;

{ chien de garde : une attente bloquee (poignee de main TLS, reception)
  au-dela du delai est coupee par soabort }
Procedure Watchdog;
Var S : LongInt; Cut : Boolean;
Begin
  Cut := False; S := -1;
  Lock;
  If WkActive And Not WkAborted And (KTicks - WkStart > WkLimit) Then
  Begin
    WkAborted := True;
    S := WkSock;
    Cut := True;
  End;
  Unlock;
  If Cut And (S >= 0) Then Dummy := SoAbort(S);
End;

Procedure StartMon;
Begin
  If Running Then Exit;
  Running := True;
  Log('Surveillance d'#130'marr'#130'e : ' + IStr(NSites) + ' site(s), toutes les ' + IStr(OptInterval) + ' s');
  QueueRound;
  If Btn[4] <> 0 Then Dummy := WinSetWindowText(Btn[4], Z('Arr'#136'ter'));
End;

Procedure StopMon;
Begin
  If Not Running Then Exit;
  Running := False;
  Log('Surveillance arr'#136't'#130'e');
  If Btn[4] <> 0 Then Dummy := WinSetWindowText(Btn[4], Z('D'#130'marrer'));
  Redraw;
End;

{ ==================================================================== }
{ Boites de dialogue                                                    }
{ ==================================================================== }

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

Function DlgOpen(Title : String; W, H : LongInt) : Boolean;
Var Fl, X, Y, K : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  For K := 0 To 79 Do DlgC[K] := 0;
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_DLGBORDER;
  DlgCl := 0;
  DlgW := W; DlgH := H;
  DlgFr := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('SUPDLG'), Z2(Title), 0, 0, 0, LongInt(@DlgCl));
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
  DrainLog;
  If NeedPaint Then
  Begin
    NeedPaint := False;
    Redraw;
  End;
End;

Function Ctl(Cls, Txt : LongInt; Style, X, Y, W, H, Id : LongInt) : LongInt;
Var R : LongInt;
Begin
  R := WinCreateWindow(DlgCl, Cls, Txt, Style Or WS_VISIBLE, X, Y, W, H, DlgCl, HWND_TOP, Id, 0, 0);
  If (Id >= 0) And (Id < 80) Then DlgC[Id] := R;
  Ctl := R;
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

Procedure GroupBox(S : String; X, Y, W, H : LongInt);
Begin
  Gray(Ctl(WC_STATIC, Z(S), SS_GROUPBOX, X, Y, W, H, 11));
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

Function Check(S : String; X, Y, W : LongInt; On_ : Boolean; Id : LongInt) : LongInt;
Var H : LongInt;
Begin
  H := Ctl(WC_BUTTON, Z(S), WS_TABSTOP Or BS_AUTOCHECKBOX, X, Y, W, 20, Id);
  Gray(H);
  If On_ Then Dummy := WinSendMsg(H, BM_SETCHECK, 1, 0);
  Check := H;
End;

{ bouton radio : le groupe est gere a la main (WM_CONTROL) }
Procedure Radio(S : String; X, Y, W, Id : LongInt; On_ : Boolean);
Var H : LongInt;
Begin
  H := Ctl(WC_BUTTON, Z(S), WS_TABSTOP Or BS_RADIOBUTTON, X, Y, W, 20, Id);
  Gray(H);
  If On_ Then Dummy := WinSendMsg(H, BM_SETCHECK, 1, 0);
End;

Function Checked(Id : LongInt) : Boolean;
Begin
  Checked := (DlgC[Id] <> 0) And (WinSendMsg(DlgC[Id], BM_QUERYCHECK, 0, 0) <> 0);
End;

{ radios ID_RB..ID_RB+2 (securite) et ID_RB+3..ID_RB+5 (authentification) }
Procedure RadioClick(Id : LongInt);
Var K, G : LongInt;
Begin
  If (Id < ID_RB) Or (Id > ID_RB + 5) Then Exit;
  G := ID_RB + ((Id - ID_RB) Div 3) * 3;
  For K := G To G + 2 Do
    If DlgC[K] <> 0 Then Dummy := WinSendMsg(DlgC[K], BM_SETCHECK, Ord(K = Id), 0);
End;

Function RadioOf(G : LongInt) : LongInt;
Var K : LongInt;
Begin
  RadioOf := 0;
  For K := 0 To 2 Do
    If Checked(G + K) Then RadioOf := K;
End;

Function CtlText(H : LongInt) : String;
Var N : LongInt; B : Array[0..259] Of Byte; S : String;
Begin
  N := WinQueryWindowText(H, 250, LongInt(@B));
  S := '';
  While (Length(S) < N) And (B[Length(S)] <> 0) Do S := S + Chr(B[Length(S)]);
  CtlText := S;
End;

Function FieldText(Id : LongInt) : String;
Begin
  If DlgC[Id] = 0 Then FieldText := '' Else FieldText := CtlText(DlgC[Id]);
End;

Procedure OkCancel(W : LongInt);
Begin
  Dummy := Ctl(WC_BUTTON, Z('OK'), WS_TABSTOP Or BS_PUSHBUTTON Or BS_DEFAULT, W - 220, 8, 100, 26, ID_OK);
  Dummy := Ctl(WC_BUTTON, Z('Annuler'), WS_TABSTOP Or BS_PUSHBUTTON, W - 110, 8, 100, 26, ID_CANCEL);
End;

{ ------------------------------------------------ dessin (GPI) }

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

Procedure GFrame(Hps, X1, Y1, X2, Y2, C : LongInt);
Begin
  GLine(Hps, X1, Y1, X2 - 1, Y1, C); GLine(Hps, X2 - 1, Y1, X2 - 1, Y2 - 1, C);
  GLine(Hps, X2 - 1, Y2 - 1, X1, Y2 - 1, C); GLine(Hps, X1, Y2 - 1, X1, Y1, C);
End;

{ cadre creuse a la Warp : gris fonce en haut a gauche, blanc en bas a droite }
Procedure Sunken(Hps, X1, Y1, X2, Y2 : LongInt);
Begin
  GLine(Hps, X1, Y1, X1, Y2 - 1, CLR_DARKGRAY); GLine(Hps, X1, Y2 - 1, X2 - 1, Y2 - 1, CLR_DARKGRAY);
  GLine(Hps, X2 - 1, Y2 - 1, X2 - 1, Y1, CLR_WHITE); GLine(Hps, X2 - 1, Y1, X1, Y1, CLR_WHITE);
End;

Procedure GText(Hps, X, Y : LongInt; S : String; C : LongInt);
Var P : Array[0..1] Of LongInt;
Begin
  If S = '' Then Exit;
  PutZ(LongInt(@TxtBuf), S);
  Dummy := GpiSetColor(Hps, C);
  P[0] := X; P[1] := Y;
  Dummy := GpiCharStringAt(Hps, LongInt(@P), Length(S), LongInt(@TxtBuf));
End;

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

{ voyant carre borde de noir }
Procedure Lamp(Hps, X, Y, C : LongInt);
Begin
  GFill(Hps, X, Y, X + 12, Y + 12, C);
  GFrame(Hps, X, Y, X + 12, Y + 12, CLR_BLACK);
  GLine(Hps, X + 2, Y + 9, X + 4, Y + 9, CLR_WHITE);
End;

Function StateColor(I : LongInt) : LongInt;
Begin
  If Not Sites[I].On_ Then StateColor := CLR_PALEGRAY
  Else If Sites[I].Busy And (Sites[I].State = stUnknown) Then StateColor := CLR_YELLOW
  Else
    Case Sites[I].State Of
      stUp : StateColor := CLR_GREEN;
      stFail : StateColor := CLR_YELLOW;
      stDown : StateColor := CLR_RED;
    Else
      StateColor := CLR_DARKGRAY;
    End;
End;

Function StateText(I : LongInt) : String;
Begin
  If Not Sites[I].On_ Then StateText := 'D'#130'sactiv'#130
  Else If Sites[I].Busy And (Sites[I].State = stUnknown) Then StateText := 'V'#130'rification'
  Else
    Case Sites[I].State Of
      stUp : StateText := 'En ligne';
      stFail : StateText := #144'chec ' + IStr(Sites[I].Fails) + '/' + IStr(OptFails);
      stDown : StateText := 'EN PANNE';
    Else
      StateText := 'En attente';
    End;
End;

{ graphique de l'historique d'un site (boite Historique) }
Procedure HistArt(Hps, W, H : LongInt);
Var I, K, N, Mx, X, Y0, Y1, Bh, Idx, C, Ok, Sum, Mn, MaxMs : LongInt; S : String;
Begin
  I := FindSite(HistSite);
  If I < 0 Then Exit;
  GText(Hps, 12, H - 22, Sites[I].Name + ' - ' + Copy(Sites[I].Url, 1, 50), CLR_BLACK);
  { zone du graphique }
  Y0 := 150; Y1 := H - 36;
  GFill(Hps, 50, Y0, W - 12, Y1, CLR_WHITE);
  Sunken(Hps, 49, Y0 - 1, W - 11, Y1 + 1);
  N := Sites[I].HCnt;
  Mx := 100;
  For K := 0 To N - 1 Do
  Begin
    Idx := (Sites[I].HPos - N + K + HistN) Mod HistN;
    If Sites[I].HMs[Idx] > Mx Then Mx := Sites[I].HMs[Idx];
  End;
  { echelle arrondie }
  If Mx <= 500 Then Mx := 500
  Else If Mx <= 1000 Then Mx := 1000
  Else If Mx <= 2000 Then Mx := 2000
  Else If Mx <= 5000 Then Mx := 5000
  Else If Mx <= 10000 Then Mx := 10000
  Else Mx := ((Mx + 9999) Div 10000) * 10000;
  For K := 1 To 4 Do
    GLine(Hps, 51, Y0 + (Y1 - Y0) * K Div 4, W - 13, Y0 + (Y1 - Y0) * K Div 4, CLR_PALEGRAY);
  GText(Hps, 4, Y1 - 12, IStr(Mx), CLR_DARKGRAY);
  GText(Hps, 4, Y0 + (Y1 - Y0) Div 2 - 4, IStr(Mx Div 2), CLR_DARKGRAY);
  GText(Hps, 4, Y0 + 2, '0 ms', CLR_DARKGRAY);
  Ok := 0; Sum := 0; Mn := 0; MaxMs := 0;
  For K := 0 To N - 1 Do
  Begin
    Idx := (Sites[I].HPos - N + K + HistN) Mod HistN;
    X := 54 + K * ((W - 70) Div HistN);
    Bh := (Y1 - Y0 - 4) * MinL(Sites[I].HMs[Idx], Mx) Div Mx;
    If Bh < 3 Then Bh := 3;
    If Sites[I].HOk[Idx] = 1 Then
    Begin
      C := CLR_DARKGREEN;
      Inc(Ok);
      Sum := Sum + Sites[I].HMs[Idx];
      If (Mn = 0) Or (Sites[I].HMs[Idx] < Mn) Then Mn := Sites[I].HMs[Idx];
      If Sites[I].HMs[Idx] > MaxMs Then MaxMs := Sites[I].HMs[Idx];
    End
    Else
    Begin
      C := CLR_RED;
      Bh := Y1 - Y0 - 4;
    End;
    GFill(Hps, X, Y0 + 1, X + (W - 70) Div HistN - 2, Y0 + 1 + Bh, C);
  End;
  If N > 0 Then
  Begin
    Idx := (Sites[I].HPos - N + HistN) Mod HistN;
    GText(Hps, 54, Y0 - 16, Sites[I].HTm[Idx], CLR_DARKGRAY);
    Idx := (Sites[I].HPos - 1 + HistN) Mod HistN;
    GText(Hps, W - 56, Y0 - 16, Sites[I].HTm[Idx], CLR_DARKGRAY);
  End;
  GText(Hps, (W - 34 * ChW) Div 2, Y0 - 16, 'Temps de r'#130'ponse (rouge : '#130'chec)', CLR_DARKGRAY);
  { chiffres }
  S := 'V'#130'rifications : ' + IStr(Sites[I].Checks) + ', r'#130'ussies : ' + IStr(Sites[I].OkN) +
       ', disponibilit'#130' : ' + Pct(Sites[I].OkN, Sites[I].Checks);
  GText(Hps, 12, 112, S, CLR_BLACK);
  If Ok > 0 Then S := 'Temps (' + IStr(N) + ' derni'#138'res) : moyen ' + IStr(Sum Div Ok) + ' ms, min ' + IStr(Mn) +
                      ' ms, max ' + IStr(MaxMs) + ' ms'
  Else S := 'Temps : aucune v'#130'rification r'#130'ussie';
  GText(Hps, 12, 94, S, CLR_BLACK);
  If Sites[I].State = stDown Then GText(Hps, 12, 76, 'EN PANNE depuis ' + Sites[I].DownSince, CLR_RED)
  Else If Sites[I].LastDown <> '' Then GText(Hps, 12, 76, 'Derni'#138're panne : ' + Sites[I].LastDown, CLR_BLACK)
  Else GText(Hps, 12, 76, 'Aucune panne depuis le lancement', CLR_DARKGREEN);
  GText(Hps, 12, 58, 'Dernier r'#130'sultat : ' + Copy(Sites[I].LastMsg, 1, 60), CLR_BLACK);
End;

Procedure DlgArt(Hps, W, H : LongInt);
Begin
  If DlgPaint = 1 Then HistArt(Hps, W, H);
End;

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
      If (Lo16(Mp1) = ID_OK) Or (Lo16(Mp1) = ID_CANCEL) Or (Lo16(Mp1) = ID_TEST) Then DlgEnd := Lo16(Mp1);
    WM_CONTROL :
      If Hi16(Mp1) = BN_CLICKED Then RadioClick(Lo16(Mp1));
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

{ ajouter (I = -1) ou modifier un site }
Function SiteDialog(I : LongInt) : Boolean;
Var W, H, K : LongInt; Done : Boolean; Nm, U, Ex, T : String; On_ : Boolean;
Begin
  SiteDialog := False;
  If I < 0 Then
  Begin
    If NSites >= MaxSites Then
    Begin
      Dummy := MsgBox('La liste est pleine (' + IStr(MaxSites) + ' sites au plus).', MB_OK Or MB_WARNING);
      Exit;
    End;
    Nm := ''; U := 'https://'; Ex := ''; On_ := True; T := 'Ajouter un site';
  End
  Else
  Begin
    Nm := Sites[I].Name; U := Sites[I].Url; Ex := Sites[I].Expect; On_ := Sites[I].On_; T := 'Modifier le site';
  End;
  W := 470; H := 196;
  If Not DlgOpen(T, W, H) Then Exit;
  Lbl('Nom :', 10, H - 34, 120);
  Dummy := Edit(140, H - 34, 316, 40, Nm, False, ID_E1);
  Lbl('Adresse (URL) :', 10, H - 62, 120);
  Dummy := Edit(140, H - 62, 316, 200, U, False, ID_E1 + 1);
  Lbl('Texte attendu :', 10, H - 90, 120);
  Dummy := Edit(140, H - 90, 316, 60, Ex, False, ID_E1 + 2);
  Lbl('(facultatif) la page doit le contenir', 140, H - 112, 316);
  Dummy := Check('Surveiller ce site', 10, H - 142, 300, On_, ID_CK1);
  OkCancel(W);
  Done := False;
  Repeat
    If DlgRun(DlgC[ID_E1]) <> ID_OK Then Done := True
    Else
    Begin
      Nm := Trim(FieldText(ID_E1)); U := Trim(FieldText(ID_E1 + 1)); Ex := FieldText(ID_E1 + 2);
      On_ := Checked(ID_CK1);
      If Not UrlOk(U) Then
        Dummy := MsgBox('Adresse invalide : elle doit commencer par http:// ou https:// et nommer un serveur ' +
                        '(ex. https://www.exemple.com/).', MB_OK Or MB_WARNING)
      Else
      Begin
        If Nm = '' Then
        Begin
          Nm := U;
          K := Pos('://', Nm);
          If K > 0 Then Nm := Copy(Nm, K + 3, 40);
          K := Pos('/', Nm);
          If K > 0 Then Nm := Copy(Nm, 1, K - 1);
        End;
        If I < 0 Then
        Begin
          I := AddSite(On_, Nm, U, Ex);
          Sel := I;
          Log('Site ajout'#130' : ' + Nm + ' (' + U + ')');
        End
        Else
        Begin
          If (U <> Sites[I].Url) Or (Ex <> Sites[I].Expect) Then
          Begin
            { autre page : les chiffres repartent de zero }
            K := Sites[I].Id;
            If Not Sites[I].Busy Then SiteClear(Sites[I]);
            Sites[I].Id := K;
          End;
          Sites[I].Name := Nm; Sites[I].Url := U; Sites[I].Expect := Ex; Sites[I].On_ := On_;
          Log('Site modifi'#130' : ' + Nm);
        End;
        SiteDialog := True;
        Done := True;
      End;
    End;
  Until Done;
  DlgClose;
End;

Function ApplyParams(Var Err : String) : Boolean;
Var Iv, Tm, Fa, Pt : LongInt; Ho, Fr, Dt : String;
Begin
  ApplyParams := False;
  Iv := SVal(FieldText(ID_E1)); Tm := SVal(FieldText(ID_E1 + 1)); Fa := SVal(FieldText(ID_E1 + 2));
  Ho := Trim(FieldText(ID_E1 + 3)); Pt := SVal(FieldText(ID_E1 + 4));
  Fr := Trim(FieldText(ID_E1 + 7)); Dt := Trim(FieldText(ID_E1 + 8));
  If (Iv < 10) Or (Iv > 86400) Then Err := 'Intervalle : de 10 '#133' 86400 secondes.'
  Else If (Tm < 2) Or (Tm > 120) Then Err := 'D'#130'lai de r'#130'ponse : de 2 '#133' 120 secondes.'
  Else If (Fa < 1) Or (Fa > 20) Then Err := #144'checs avant l''alerte : de 1 '#133' 20.'
  Else If (Pt <= 0) Or (Pt > 65535) Then Err := 'Port SMTP : de 1 '#133' 65535.'
  Else If (Fr <> '') And Not MailOk(Fr) Then Err := 'Adresse de l''exp'#130'diteur invalide (nom@domaine.com).'
  Else Err := '';
  If Err <> '' Then Exit;
  Lock;
  OptInterval := Iv; OptTimeout := Tm; OptFails := Fa;
  OptBack := Checked(ID_CK1); OptAuto := Checked(ID_CK2);
  SmHost := Ho; SmPort := Pt; SmSec := RadioOf(ID_RB); SmAuth := RadioOf(ID_RB + 3);
  SmUser := Trim(FieldText(ID_E1 + 5)); SmPass := FieldText(ID_E1 + 6);
  SmFrom := Fr; SmTo := Dt;
  Unlock;
  If Running And (NextRound - KTicks > OptInterval * 1000) Then NextRound := KTicks + OptInterval * 1000;
  ApplyParams := True;
End;

Procedure ParamsDialog;
Var W, H, Y, R : LongInt; Done : Boolean; Err : String;
Begin
  W := 604; H := 352;
  If Not DlgOpen('Param'#138'tres de Support 24x7', W, H) Then Exit;
  { surveillance }
  GroupBox('Surveillance', 8, 122, 280, H - 130);
  Y := H - 46;
  Lbl('Intervalle (s) :', 18, Y, 170);
  Dummy := Edit(196, Y, 80, 5, IStr(OptInterval), False, ID_E1);
  Y := Y - 28;
  Lbl('D'#130'lai de r'#130'ponse (s) :', 18, Y, 170);
  Dummy := Edit(196, Y, 80, 3, IStr(OptTimeout), False, ID_E1 + 1);
  Y := Y - 28;
  Lbl(#144'checs avant l''alerte :', 18, Y, 170);
  Dummy := Edit(196, Y, 80, 2, IStr(OptFails), False, ID_E1 + 2);
  Y := Y - 32;
  Dummy := Check('Courriel au retour du site', 18, Y, 260, OptBack, ID_CK1);
  Y := Y - 26;
  Dummy := Check('Surveiller d'#138's le lancement', 18, Y, 260, OptAuto, ID_CK2);
  Lbl('Un site est en panne apr'#138's', 18, 156, 262);
  Lbl('N '#130'checs de suite : un courriel part.', 18, 136, 262);
  { serveur SMTP }
  GroupBox('Serveur de courriel (SMTP)', 296, 122, 300, H - 130);
  Y := H - 46;
  Lbl('Serveur :', 306, Y, 100);
  Dummy := Edit(410, Y, 176, 100, SmHost, False, ID_E1 + 3);
  Y := Y - 26;
  Lbl('Port :', 306, Y, 100);
  Dummy := Edit(410, Y, 60, 5, IStr(SmPort), False, ID_E1 + 4);
  Lbl('(25, 587, 465)', 476, Y, 112);
  Y := Y - 24;
  Lbl('S'#130'curit'#130' :', 306, Y, 280);
  Y := Y - 22;
  Radio('Aucune', 316, Y, 80, ID_RB, SmSec = 0);
  Radio('STARTTLS', 398, Y, 92, ID_RB + 1, SmSec = 1);
  Radio('TLS direct', 492, Y, 100, ID_RB + 2, SmSec = 2);
  Y := Y - 24;
  Lbl('Authentification :', 306, Y, 280);
  Y := Y - 22;
  Radio('Aucune', 316, Y, 80, ID_RB + 3, SmAuth = 0);
  Radio('LOGIN', 398, Y, 92, ID_RB + 4, SmAuth = 1);
  Radio('PLAIN', 492, Y, 100, ID_RB + 5, SmAuth = 2);
  Y := Y - 26;
  Lbl('Utilisateur :', 306, Y, 100);
  Dummy := Edit(410, Y, 176, 100, SmUser, False, ID_E1 + 5);
  Y := Y - 26;
  Lbl('Mot de passe :', 306, Y, 100);
  Dummy := Edit(410, Y, 176, 100, SmPass, True, ID_E1 + 6);
  { adresses }
  Lbl('Exp'#130'diteur :', 10, 90, 120);
  Dummy := Edit(136, 90, 458, 120, SmFrom, False, ID_E1 + 7);
  Lbl('Destinataires :', 10, 62, 120);
  Dummy := Edit(136, 62, 458, 250, SmTo, False, ID_E1 + 8);
  Lbl('(s'#130'par'#130's par des virgules)', 136, 40, 300);
  Dummy := Ctl(WC_BUTTON, Z('Courriel d''essai'), WS_TABSTOP Or BS_PUSHBUTTON, 10, 8, 150, 26, ID_TEST);
  OkCancel(W);
  Done := False;
  Repeat
    R := DlgRun(DlgC[ID_E1]);
    If R = ID_CANCEL Then Done := True
    Else If Not ApplyParams(Err) Then Dummy := MsgBox(Err, MB_OK Or MB_WARNING)
    Else
    Begin
      If Not SaveCfg Then Log('Impossible d''enregistrer ' + CfgFile);
      If R = ID_TEST Then
      Begin
        If Not MailReady Then
          Dummy := MsgBox('Donnez au moins le serveur SMTP, l''exp'#130'diteur et un destinataire.', MB_OK Or MB_WARNING)
        Else
        Begin
          QueueMail(3, -1);
          Dummy := MsgBox('Courriel d''essai mis en file : le r'#130'sultat s''affichera dans le journal de la fen'#136'tre.',
                          MB_OK Or MB_INFORMATION);
        End;
      End
      Else
      Begin
        Log('Param'#138'tres enregistr'#130's (' + CfgFile + ')');
        Done := True;
      End;
    End;
  Until Done;
  DlgClose;
End;

Procedure HistDialog(I : LongInt);
Var W, H : LongInt;
Begin
  If (I < 0) Or (I >= NSites) Then Exit;
  HistSite := Sites[I].Id;
  W := 560; H := 340;
  If Not DlgOpen('Historique du site', W, H) Then Exit;
  DlgPaint := 1;
  Dummy := Ctl(WC_BUTTON, Z('Fermer'), WS_TABSTOP Or BS_PUSHBUTTON Or BS_DEFAULT, W - 110, 8, 100, 26, ID_OK);
  Dummy := DlgRun(DlgC[ID_OK]);
  DlgClose;
End;

Const
  HelpN = 46;
  HelpLine : Array[0..HelpN - 1] Of String[64] = (
    'Support 24x7 surveille des sites Web et vous '#130'crit quand',
    'ils ne r'#130'pondent plus correctement.',
    '',
    'SITES',
    '  Sites > Ajouter (Ins) : nom, adresse http:// ou',
    '  https://, texte attendu facultatif (la page doit le',
    '  contenir), case Surveiller ce site.',
    '  Entr'#130'e ou double clic : modifier ; Suppr : supprimer.',
    '',
    'V'#144'RIFICATION (toutes les 60 s par d'#130'faut)',
    '  Requ'#136'te GET ; code 2xx : bon ; 3xx : la redirection est',
    '  suivie (5 au plus) ; 4xx, 5xx, nom introuvable,',
    '  connexion refus'#130'e, erreur TLS ou d'#130'lai d'#130'pass'#130' :',
    '  '#130'chec. Le temps de r'#130'ponse va de la r'#130'solution du',
    '  nom '#133' la fin de la page (redirections comprises).',
    '',
    'VOYANTS',
    '  vert : en ligne ; jaune : '#130'chec sous le seuil, ou',
    '  premi'#138're v'#130'rification en cours ; rouge : EN PANNE ;',
    '  gris : pas encore v'#130'rifi'#130' ; gris clair : d'#130'sactiv'#130'.',
    '  Historique : les 20 derni'#138'res v'#130'rifications.',
    '',
    'ALERTES',
    '  Apr'#138's N '#130'checs de suite (2 par d'#130'faut), le site passe',
    '  EN PANNE et un courriel part aussit'#147't ; au retour, un',
    '  second courriel donne la dur'#130'e de la panne (case',
    '  Courriel au retour du site).',
    '',
    'COURRIEL (Options > Param'#138'tres)',
    '  Serveur SMTP ; port 25, 587 (STARTTLS) ou 465 (TLS',
    '  direct) ; AUTH LOGIN ou PLAIN ; exp'#130'diteur ;',
    '  destinataires s'#130'par'#130's par des virgules.',
    '  Bouton Courriel d''essai.',
    '  Le mot de passe n''est jamais affich'#130' ni '#130'crit au',
    '  journal ; dans SUPPORT.CFG il est masqu'#130' (pas',
    '  chiffr'#130') : prot'#130'gez le fichier.',
    '',
    'FICHIERS',
    '  C:\SUPPORT.CFG (configuration), C:\SUPPORT.LOG',
    '  (journal) ; D:\ depuis le CD-ROM.',
    '',
    'LIGNE DE COMMANDE',
    '  SUPPORT /CHECK adresse [texte]  une v'#130'rification',
    '  SUPPORT /ROUND  un tour des sites, alertes',
    '  SUPPORT /MAIL   courriel d''essai',
    '  SUPPORT /TEST   essais internes');

Procedure HelpDialog;
Var W, H, L, K : LongInt;
Begin
  W := 540; H := 360;
  If Not DlgOpen('Aide de Support 24x7', W, H) Then Exit;
  L := Ctl(WC_LISTBOX, 0, WS_TABSTOP, 8, 42, W - 16, H - 50, 30);
  For K := 0 To HelpN - 1 Do Dummy := WinSendMsg(L, LM_INSERTITEM, LIT_END, Z(HelpLine[K]));
  Dummy := Ctl(WC_BUTTON, Z('Fermer'), WS_TABSTOP Or BS_PUSHBUTTON Or BS_DEFAULT, W - 110, 8, 100, 26, ID_OK);
  Dummy := DlgRun(L);
  DlgClose;
End;

Procedure About;
Begin
  Dummy := MsgBox('Support 24x7 ' + AppVer + '|OS2-Zero (Presentation Manager)||' +
                  'Surveillance de sites Web (HTTP et HTTPS) : code de r'#130'ponse, texte attendu, ' +
                  'temps de r'#130'ponse, disponibilit'#130', alertes par courriel (SMTP, STARTTLS, TLS).||' +
                  'Copyright (C) 2026 Gladir.com', MB_OK Or MB_INFORMATION);
End;

Procedure OpenLog;
Var Args : Array[0..599] Of Byte; Res : Array[0..1] Of LongInt; Fail : Array[0..259] Of Byte; E : String; P, K : LongInt;
Begin
  DrainLog;
  If Not FExists(LogFile) Then
  Begin
    Dummy := MsgBox('Aucun journal pour l''instant (' + LogFile + ').', MB_OK Or MB_INFORMATION);
    Exit;
  End;
  E := 'C:\NOTEPAD.EXE';
  If Not FExists(E) Then E := DirOf(ParamStr(0)) + 'NOTEPAD.EXE';
  If Not FExists(E) Then
  Begin
    Dummy := MsgBox('Bloc-notes introuvable (NOTEPAD.EXE). Journal : ' + LogFile, MB_OK Or MB_WARNING);
    Exit;
  End;
  P := 0;
  For K := 1 To Length(E) Do
  Begin
    Args[P] := Ord(E[K]); Inc(P);
  End;
  Args[P] := 0; Inc(P);
  For K := 1 To Length(LogFile) Do
  Begin
    Args[P] := Ord(LogFile[K]); Inc(P);
  End;
  Args[P] := 0; Args[P + 1] := 0;
  Res[0] := 0; Res[1] := 0;
  If DosExecPgm(LongInt(@Fail), 260, EXEC_ASYNCRESULT, LongInt(@Args), 0, LongInt(@Res), Z(E)) <> 0 Then
    Dummy := MsgBox('Impossible de lancer ' + E + '.', MB_OK Or MB_ERROR);
End;

{ ==================================================================== }
{ Menus                                                                 }
{ ==================================================================== }

Procedure MB_(V : LongInt);
Begin
  MenuT[MenuLen] := V And 255;
  Inc(MenuLen);
End;

Procedure MW(V : LongInt);
Begin
  MB_(V And 255); MB_((V Shr 8) And 255);
End;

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
    For K := 1 To Length(S) Do MB_(Ord(S[K]));
    MB_(0);
  End;
End;

Procedure BuildMenu;
Var H0, H1 : LongInt;
Begin
  MenuLen := 0; MDepth := -1;
  H0 := MenuOpen;
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, idFile, '~Fichier');
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, idSave, '~Enregistrer la configuration');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, idOpenLog, '~Ouvrir le journal (SUPPORT.LOG)');
  MItem(MIS_TEXT, 0, idClearLog, 'E~ffacer le journal de la fen'#136'tre');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, idExit, '~Quitter');
  MenuClose(H1);
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, idSites, '~Sites');
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, idAdd, '~Ajouter...' + Chr(9) + 'Ins');
  MItem(MIS_TEXT, 0, idEdit, '~Modifier...' + Chr(9) + 'Entr'#130'e');
  MItem(MIS_TEXT, 0, idDel, '~Supprimer' + Chr(9) + 'Suppr');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, idToggle, 'S~urveiller ce site');
  MItem(MIS_TEXT, 0, idHist, '~Historique...');
  MItem(MIS_TEXT, 0, idReset, '~Remettre les chiffres '#133' z'#130'ro');
  MenuClose(H1);
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, idMon, 'S~urveillance');
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, idStart, '~D'#130'marrer');
  MItem(MIS_TEXT, 0, idStop, '~Arr'#136'ter');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, idNow, '~V'#130'rifier maintenant' + Chr(9) + 'F5');
  MItem(MIS_TEXT, 0, idNowOne, 'V'#130'rifier le ~site choisi');
  MenuClose(H1);
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, idOpt, '~Options');
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, idParams, '~Param'#138'tres...');
  MItem(MIS_TEXT, 0, idTestMail, '~Envoyer un courriel d''essai');
  MenuClose(H1);
  MItem(MIS_TEXT Or MIS_SUBMENU, 0, idHelpM, '~Aide');
  H1 := MenuOpen;
  MItem(MIS_TEXT, 0, idHelp, '~Index de l''aide' + Chr(9) + 'F1');
  MItem(MIS_SEPARATOR, 0, 0, '');
  MItem(MIS_TEXT, 0, idAbout, '~A propos de Support 24x7...');
  MenuClose(H1);
  MenuClose(H0);
  MenuHw := WinCreateMenu(Frame, LongInt(@MenuT));
End;

Procedure MenuAttr(Id, Mask : LongInt; On_ : Boolean);
Var V : LongInt;
Begin
  If On_ Then V := Mask Else V := 0;
  Dummy := WinSendMsg(MenuHw, MM_SETITEMATTR, Id Or $10000, Mask Or (V Shl 16));
End;

{ ==================================================================== }
{ Commandes                                                             }
{ ==================================================================== }

Procedure DeleteSite(I : LongInt);
Var K : LongInt; Nm : String;
Begin
  If (I < 0) Or (I >= NSites) Then Exit;
  Nm := Sites[I].Name;
  For K := I To NSites - 2 Do Sites[K] := Sites[K + 1];
  Dec(NSites);
  If Sel >= NSites Then Sel := NSites - 1;
  Log('Site supprim'#130' : ' + Nm);
End;

Procedure Command(Id : LongInt);
Var K : LongInt;
Begin
  Case Id Of
    idSave :
      If SaveCfg Then Log('Configuration enregistr'#130'e : ' + CfgFile)
      Else Dummy := MsgBox('Impossible d''enregistrer ' + CfgFile + '.', MB_OK Or MB_ERROR);
    idOpenLog : OpenLog;
    idClearLog : If LogHw <> 0 Then Dummy := WinSendMsg(LogHw, LM_DELETEALL, 0, 0);
    idExit : Dummy := WinPostMsg(Client, WM_CLOSE, 0, 0);
    idAdd :
      If SiteDialog(-1) Then
      Begin
        Dummy := SaveCfg;
        If Running And Sites[Sel].On_ Then QueueCheck(Sel);
        Redraw;
      End;
    idEdit :
      If (Sel >= 0) And (Sel < NSites) Then
      Begin
        If SiteDialog(Sel) Then
        Begin
          Dummy := SaveCfg;
          If Running And Sites[Sel].On_ Then QueueCheck(Sel);
          Redraw;
        End;
      End
      Else Dummy := MsgBox('Choisissez d''abord un site dans la liste.', MB_OK Or MB_INFORMATION);
    idDel :
      If (Sel >= 0) And (Sel < NSites) Then
      Begin
        If MsgBox('Supprimer le site ' + Sites[Sel].Name + ' ?', MB_YESNO Or MB_WARNING) = MBID_YES Then
        Begin
          DeleteSite(Sel);
          Dummy := SaveCfg;
          Redraw;
        End;
      End;
    idToggle :
      If (Sel >= 0) And (Sel < NSites) Then
      Begin
        Sites[Sel].On_ := Not Sites[Sel].On_;
        If Sites[Sel].On_ Then
        Begin
          Log('Surveillance du site ' + Sites[Sel].Name + ' reprise');
          If Running Then QueueCheck(Sel);
        End
        Else Log('Surveillance du site ' + Sites[Sel].Name + ' suspendue');
        Dummy := SaveCfg;
        Redraw;
      End;
    idHist : If (Sel >= 0) And (Sel < NSites) Then HistDialog(Sel);
    idReset :
      If (Sel >= 0) And (Sel < NSites) Then
      Begin
        K := Sites[Sel].Id;
        If Not Sites[Sel].Busy Then
        Begin
          SiteClear(Sites[Sel]);
          Sites[Sel].Id := K;
          Log('Chiffres remis '#133' z'#130'ro : ' + Sites[Sel].Name);
        End;
        Redraw;
      End;
    idStart : StartMon;
    idStop : StopMon;
    idStartStop : If Running Then StopMon Else StartMon;
    idNow :
    Begin
      Log('V'#130'rification de tous les sites demand'#130'e');
      If Running Then QueueRound
      Else For K := 0 To NSites - 1 Do If Sites[K].On_ Then QueueCheck(K);
      Redraw;
    End;
    idNowOne :
      If (Sel >= 0) And (Sel < NSites) Then
      Begin
        QueueCheck(Sel);
        Redraw;
      End;
    idParams : ParamsDialog;
    idTestMail : QueueMail(3, -1);
    idHelp : HelpDialog;
    idAbout : About;
  End;
End;

{ ==================================================================== }
{ Zone client                                                           }
{ ==================================================================== }

Const
  ColName = 24; ColState = 172; ColCode = 272; ColTime = 310; ColLast = 374; ColPct = 444; ColHist = 508;

Function TableTop : LongInt;
Begin
  TableTop := CliH - BtnH - 14 - 24 - RowH;
End;

Function TableBottom : LongInt;
Begin
  TableBottom := LogH + 26 + 40;
End;

Function VisRows : LongInt;
Begin
  VisRows := MaxL(1, (TableTop - TableBottom) Div RowH);
End;

Function RowYOf(N : LongInt) : LongInt;
Begin
  RowYOf := TableTop - (N + 1) * RowH;
End;

Procedure KeepVisible;
Begin
  If Sel < TopRow Then TopRow := Sel;
  If Sel >= TopRow + VisRows Then TopRow := Sel - VisRows + 1;
  If TopRow > NSites - VisRows Then TopRow := NSites - VisRows;
  If TopRow < 0 Then TopRow := 0;
End;

Procedure PaintStatus(Hps : LongInt);
Var S : String; K, Up, Dn, Wait : LongInt;
Begin
  Up := 0; Dn := 0;
  For K := 0 To NSites - 1 Do
    If Sites[K].On_ Then
    Begin
      If Sites[K].State = stUp Then Inc(Up);
      If Sites[K].State = stDown Then Inc(Dn);
    End;
  If Running Then
  Begin
    Wait := (NextRound - KTicks + 999) Div 1000;
    If Wait < 0 Then Wait := 0;
    If WkActive Or (JCount > 0) Then S := 'V'#130'rification en cours'
    Else S := 'Prochaine v'#130'rification dans ' + IStr(Wait) + ' s';
  End
  Else S := 'Surveillance arr'#136't'#130'e';
  S := S + ' - ' + IStr(NSites) + ' site(s) : ' + IStr(Up) + ' en ligne, ' + IStr(Dn) + ' en panne';
  If Dn > 0 Then TextAt(Hps, 8, CliH - BtnH - 30, CliW - 16, S, CLR_DARKRED, CLR_PALEGRAY)
  Else If Running Then TextAt(Hps, 8, CliH - BtnH - 30, CliW - 16, S, CLR_DARKGREEN, CLR_PALEGRAY)
  Else TextAt(Hps, 8, CliH - BtnH - 30, CliW - 16, S, CLR_BLACK, CLR_PALEGRAY);
End;

Procedure PaintRow(Hps, N : LongInt);
Var I, Y, Fg, Bg, K, Idx, X, C, Rgt : LongInt; Rc : Array[0..3] Of LongInt; S : String;
Begin
  I := TopRow + N;
  Y := RowYOf(N);
  Rgt := CliW - 9;
  If (I < NSites) And (I = Sel) Then
  Begin
    Bg := CLR_DARKBLUE; Fg := CLR_WHITE;
  End
  Else
  Begin
    Bg := CLR_WHITE; Fg := CLR_BLACK;
  End;
  Rc[0] := 9; Rc[1] := Y; Rc[2] := Rgt; Rc[3] := Y + RowH;
  Dummy := WinFillRect(Hps, LongInt(@Rc), Bg);
  If I >= NSites Then Exit;
  Lamp(Hps, 12, Y + 3, StateColor(I));
  TextAt(Hps, ColName, Y + 1, ColState - ColName - 4, Sites[I].Name, Fg, Bg);
  If (I <> Sel) And Sites[I].On_ And (Sites[I].State = stDown) Then
    TextAt(Hps, ColState, Y + 1, ColCode - ColState - 4, StateText(I), CLR_RED, Bg)
  Else TextAt(Hps, ColState, Y + 1, ColCode - ColState - 4, StateText(I), Fg, Bg);
  If Sites[I].Checks > 0 Then
  Begin
    If Sites[I].LastCode > 0 Then S := IStr(Sites[I].LastCode) Else S := '-';
    TextAt(Hps, ColCode, Y + 1, ColTime - ColCode - 4, S, Fg, Bg);
    TextAt(Hps, ColTime, Y + 1, ColLast - ColTime - 4, MsStr(Sites[I].LastMs), Fg, Bg);
    TextAt(Hps, ColLast, Y + 1, ColPct - ColLast - 4, Sites[I].LastTime, Fg, Bg);
    TextAt(Hps, ColPct, Y + 1, ColHist - ColPct - 4, Pct(Sites[I].OkN, Sites[I].Checks), Fg, Bg);
  End;
  { historique : les ShowHist dernieres verifications, la plus recente a droite }
  X := ColHist;
  For K := 0 To ShowHist - 1 Do
  Begin
    If K >= ShowHist - Sites[I].HCnt Then
    Begin
      Idx := (Sites[I].HPos - (ShowHist - K) + HistN * 2) Mod HistN;
      If Sites[I].HOk[Idx] = 1 Then C := CLR_GREEN Else C := CLR_RED;
    End
    Else C := CLR_PALEGRAY;
    If X + 4 <= Rgt - 2 Then GFill(Hps, X, Y + 3, X + 4, Y + 15, C);
    X := X + 5;
  End;
End;

Procedure Paint(H : LongInt);
Var Hps, K, Y, Tt, Tb : LongInt; Rc : Array[0..3] Of LongInt; S : String;
Begin
  Hps := WinBeginPaint(H, 0, 0);
  Dummy := WinQueryWindowRect(H, LongInt(@Rc));
  CliW := Rc[2]; CliH := Rc[3];
  Dummy := WinFillRect(Hps, LongInt(@Rc), CLR_PALEGRAY);
  KeepVisible;
  PaintStatus(Hps);
  { tableau : en-tete gris, lignes blanches, cadre creuse }
  Tt := TableTop; Tb := Tt - VisRows * RowH;
  Y := Tt;
  TextAt(Hps, 10, Y + 1, CliW - 20, '', CLR_BLACK, CLR_PALEGRAY);
  TextAt(Hps, ColName, Y + 1, 140, 'Site', CLR_DARKBLUE, CLR_PALEGRAY);
  TextAt(Hps, ColState, Y + 1, 96, #144'tat', CLR_DARKBLUE, CLR_PALEGRAY);
  TextAt(Hps, ColCode, Y + 1, 36, 'Code', CLR_DARKBLUE, CLR_PALEGRAY);
  TextAt(Hps, ColTime, Y + 1, 60, 'Temps', CLR_DARKBLUE, CLR_PALEGRAY);
  TextAt(Hps, ColLast, Y + 1, 66, 'V'#130'rifi'#130, CLR_DARKBLUE, CLR_PALEGRAY);
  TextAt(Hps, ColPct, Y + 1, 60, 'Dispo', CLR_DARKBLUE, CLR_PALEGRAY);
  TextAt(Hps, ColHist, Y + 1, CliW - ColHist - 10, 'Historique', CLR_DARKBLUE, CLR_PALEGRAY);
  For K := 0 To VisRows - 1 Do PaintRow(Hps, K);
  Sunken(Hps, 8, Tb - 1, CliW - 8, Tt + 1);
  GLine(Hps, 9, Tt, CliW - 10, Tt, CLR_BLACK);
  If NSites = 0 Then
    TextAt(Hps, 30, Tt - 2 * RowH, CliW - 60, 'Aucun site : Sites > Ajouter (touche Ins).', CLR_DARKGRAY, CLR_WHITE)
  Else If NSites > VisRows Then
  Begin
    S := 'Sites ' + IStr(TopRow + 1) + ' '#133' ' + IStr(MinL(NSites, TopRow + VisRows)) + ' sur ' + IStr(NSites) +
         ' (fl'#138'ches)';
    TextAt(Hps, 96, LogH + 6, Length(S) * ChW, S, CLR_DARKGRAY, CLR_PALEGRAY);
  End;
  { detail du site choisi }
  If (Sel >= 0) And (Sel < NSites) Then
  Begin
    S := 'Adresse : ' + Sites[Sel].Url;
    If Sites[Sel].Expect <> '' Then S := S + '   texte : "' + Sites[Sel].Expect + '"';
    TextAt(Hps, 8, LogH + 44, CliW - 16, S, CLR_BLACK, CLR_PALEGRAY);
    If Sites[Sel].LastMsg <> '' Then S := 'Dernier r'#130'sultat : ' + Sites[Sel].LastMsg
    Else S := 'Dernier r'#130'sultat : pas encore v'#130'rifi'#130;
    If Sites[Sel].State = stDown Then
      TextAt(Hps, 8, LogH + 26, CliW - 16, S + ' (en panne depuis ' + Copy(Sites[Sel].DownSince, 12, 8) + ')', CLR_RED,
             CLR_PALEGRAY)
    Else TextAt(Hps, 8, LogH + 26, CliW - 16, S, CLR_BLACK, CLR_PALEGRAY);
  End;
  TextAt(Hps, 8, LogH + 6, 80, 'Journal', CLR_DARKGRAY, CLR_PALEGRAY);
  S := 'Courriels : ' + IStr(MailsSent) + ' envoy'#130'(s)';
  If MailsFailed > 0 Then S := S + ', ' + IStr(MailsFailed) + ' en '#130'chec';
  TextAt(Hps, CliW - 8 - Length(S) * ChW, LogH + 6, Length(S) * ChW, S, CLR_DARKGRAY, CLR_PALEGRAY);
  Dummy := WinEndPaint(Hps);
End;

{ redessin de la seule ligne d'etat (compte a rebours) }
Procedure RedrawStatus;
Var Rc : Array[0..3] Of LongInt;
Begin
  If (Client = 0) Or (DlgFr <> 0) Then Exit;
  Rc[0] := 0; Rc[1] := CliH - BtnH - 32; Rc[2] := CliW; Rc[3] := CliH - BtnH - 12;
  Dummy := WinInvalidateRect(Client, LongInt(@Rc), 0);
End;

Procedure Layout;
Var K, X, W : LongInt;
Begin
  W := MaxL(60, (CliW - 16 - 6 * 4) Div 7);
  X := 8;
  For K := 0 To 6 Do
  Begin
    If Btn[K] <> 0 Then Dummy := WinSetWindowPos(Btn[K], HWND_TOP, X, CliH - BtnH - 6, W, BtnH, SWP_SIZE Or SWP_MOVE Or SWP_SHOW);
    X := X + W + 4;
  End;
  If LogHw <> 0 Then Dummy := WinSetWindowPos(LogHw, HWND_TOP, 8, 4, CliW - 16, LogH, SWP_SIZE Or SWP_MOVE Or SWP_SHOW);
End;

Procedure MakeButtons(H : LongInt);
Var K, Id : LongInt; S : String;
Begin
  For K := 0 To 6 Do
  Begin
    Case K Of
      0 : Begin S := 'Ajouter'; Id := idAdd; End;
      1 : Begin S := 'Modifier'; Id := idEdit; End;
      2 : Begin S := 'Supprimer'; Id := idDel; End;
      3 : Begin S := 'V'#130'rifier'; Id := idNow; End;
      4 : Begin S := 'D'#130'marrer'; Id := idStartStop; End;
      5 : Begin S := 'Param'#138'tres'; Id := idParams; End;
    Else
      Begin S := 'Historique'; Id := idHist; End;
    End;
    Btn[K] := WinCreateWindow(H, WC_BUTTON, Z(S), WS_VISIBLE Or BS_PUSHBUTTON, 0, 0, 80, BtnH, H, HWND_TOP, Id, 0, 0);
  End;
  LogHw := WinCreateWindow(H, WC_LISTBOX, 0, WS_VISIBLE, 0, 0, 100, LogH, H, HWND_TOP, 200, 0, 0);
End;

Procedure PickRow(X, Y : LongInt);
Var N : LongInt;
Begin
  If (Y >= TableTop) Or (Y < TableTop - VisRows * RowH) Or (X < 8) Or (X > CliW - 8) Then Exit;
  N := (TableTop - 1 - Y) Div RowH;
  If TopRow + N < NSites Then
  Begin
    Sel := TopRow + N;
    Redraw;
  End;
End;

Procedure OnTimer;
Begin
  Inc(Tick);
  DrainRes;
  DrainLog;
  Watchdog;
  If Running And (KTicks - NextRound >= 0) Then
  Begin
    { le tour precedent n'est pas fini : on attend }
    If Not WkActive And (JCount = 0) Then QueueRound;
  End;
  If (Tick Mod 4) = 0 Then RedrawStatus;
End;

Function ClientProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Rc : Array[0..3] Of LongInt; Fl, Vk : LongInt;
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
    WM_TIMER : OnTimer;
    WM_WAKE :
    Begin
      DrainRes;
      DrainLog;
    End;
    WM_CHAR :
    Begin
      Fl := Lo16(Mp1); Vk := Hi16(Mp2);
      ClientProc := 1;
      If ((Fl And KC_KEYUP) = 0) And ((Fl And KC_VIRTUALKEY) <> 0) Then
      Begin
        Case Vk Of
          VK_UP : If Sel > 0 Then Begin Dec(Sel); Redraw; End;
          VK_DOWN : If Sel < NSites - 1 Then Begin Inc(Sel); Redraw; End;
          VK_HOME : If NSites > 0 Then Begin Sel := 0; Redraw; End;
          VK_END : If NSites > 0 Then Begin Sel := NSites - 1; Redraw; End;
          VK_INSERT : Command(idAdd);
          VK_DELETE : Command(idDel);
          VK_ENTER, VK_NEWLINE : Command(idEdit);
          VK_F5 : Command(idNow);
          VK_F1 : Command(idHelp);
        Else
          ClientProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
        End;
      End
      Else ClientProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
    End;
    WM_INITMENU :
      Case Lo16(Mp1) Of
        idSites :
        Begin
          MenuAttr(idEdit, MIA_DISABLED, (Sel < 0) Or (Sel >= NSites));
          MenuAttr(idDel, MIA_DISABLED, (Sel < 0) Or (Sel >= NSites));
          MenuAttr(idToggle, MIA_DISABLED, (Sel < 0) Or (Sel >= NSites));
          MenuAttr(idHist, MIA_DISABLED, (Sel < 0) Or (Sel >= NSites));
          MenuAttr(idReset, MIA_DISABLED, (Sel < 0) Or (Sel >= NSites));
          MenuAttr(idAdd, MIA_DISABLED, NSites >= MaxSites);
          If (Sel >= 0) And (Sel < NSites) Then MenuAttr(idToggle, MIA_CHECKED, Sites[Sel].On_)
          Else MenuAttr(idToggle, MIA_CHECKED, False);
        End;
        idMon :
        Begin
          MenuAttr(idStart, MIA_DISABLED, Running);
          MenuAttr(idStop, MIA_DISABLED, Not Running);
          MenuAttr(idNowOne, MIA_DISABLED, (Sel < 0) Or (Sel >= NSites));
        End;
      End;
    WM_COMMAND : Command(Lo16(Mp1));
    WM_BUTTON1DOWN :
    Begin
      PickRow(Lo16(Mp1), Hi16(Mp1));
      Dummy := WinSetFocus(HWND_DESKTOP, H);
      ClientProc := 1;
    End;
    WM_BUTTON1DBLCLK :
    Begin
      PickRow(Lo16(Mp1), Hi16(Mp1));
      If (Sel >= 0) And (Sel < NSites) Then Command(idEdit);
      ClientProc := 1;
    End;
    WM_CLOSE : Dummy := WinPostMsg(H, WM_QUIT, 0, 0);
  Else
    ClientProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

{ ==================================================================== }
{ Ligne de commande                                                     }
{ ==================================================================== }

Var
  TestOk, TestBad : LongInt;

Procedure Expect_(Name : String; Ok : Boolean);
Begin
  If Ok Then
  Begin
    Inc(TestOk);
    WriteLn('OK     ', Name);
  End
  Else
  Begin
    Inc(TestBad);
    WriteLn('ECHEC  ', Name);
  End;
End;

Procedure SelfTest;
Var B : Array[0..63] Of Byte; N, K : LongInt; T : Boolean; H, P, S, S2 : String; Po : LongInt;
    Save1, Save2 : String;
Begin
  TestOk := 0; TestBad := 0;
  WriteLn('SUPPORT /TEST : essais internes de Support 24x7');
  Expect_('Base64 "Man"', Base64Str('Man') = 'TWFu');
  Expect_('Base64 "Ma"', Base64Str('Ma') = 'TWE=');
  Expect_('Base64 "M"', Base64Str('M') = 'TQ==');
  Expect_('Base64 utilisateur', Base64Str('alerte@exemple.com') = 'YWxlcnRlQGV4ZW1wbGUuY29t');
  N := ToUtf8('caf'#130, LongInt(@B));
  Expect_('UTF-8 de "cafe" accentue', (N = 5) And (B[3] = $C3) And (B[4] = $A9));
  N := ToUtf8(#144't'#130, LongInt(@B));
  Expect_('UTF-8 de E majuscule accentue', (N = 5) And (B[0] = $C3) And (B[1] = $89));
  Expect_('RFC 2047 du sujet', MimeWord('R'#130'sum'#130) = '=?UTF-8?B?UsOpc3Vtw6k=?=');
  Expect_('Sujet ASCII tel quel', MimeWord('PANNE : site') = 'PANNE : site');
  Expect_('Adresse https', SplitUrl('https://www.exemple.com/a/b?x=1', T, H, Po, P) And T And (H = 'www.exemple.com') And
          (Po = 443) And (P = '/a/b?x=1'));
  Expect_('Adresse http avec port', SplitUrl('http://10.0.2.2:8080', T, H, Po, P) And Not T And (H = '10.0.2.2') And
          (Po = 8080) And (P = '/'));
  Expect_('Adresse ftp refusee', Not UrlOk('ftp://exemple.com/'));
  Expect_('Adresse sans schema refusee', Not UrlOk('www.exemple.com'));
  Expect_('Redirection absolue', JoinUrl('http://a.com/x/y', 'https://b.org/z') = 'https://b.org/z');
  Expect_('Redirection /chemin', JoinUrl('http://a.com:81/x/y', '/z') = 'http://a.com:81/z');
  Expect_('Redirection relative', JoinUrl('https://a.com/x/y?q', 'z') = 'https://a.com/x/z');
  Expect_('Redirection //hote', JoinUrl('https://a.com/x', '//c.net/w') = 'https://c.net/w');
  { texte attendu (KMP), sans tenir compte des majuscules, a cheval sur deux morceaux }
  KmpInit('Bienvenue');
  HFound := False;
  S := '<html><title>BIENV';
  KmpFeed(LongInt(@S[1]), Length(S));
  T := HFound;
  S := 'ENUE</title>';
  KmpFeed(LongInt(@S[1]), Length(S));
  Expect_('Texte attendu (deux morceaux)', (Not T) And HFound);
  KmpInit('abab');
  HFound := False;
  S := 'aabaabab';
  KmpFeed(LongInt(@S[1]), Length(S));
  Expect_('Texte attendu (repli KMP)', HFound);
  KmpInit(#130't'#130);
  HFound := False;
  S := 'un '#195#169't'#195#169' chaud';
  KmpFeed(LongInt(@S[1]), Length(S));
  Expect_('Texte attendu accentue (UTF-8)', HFound);
  { reponse HTTP "chunked" }
  KmpInit('fin');
  HFound := False;
  HttpReset;
  S := 'HTTP/1.1 200 OK'#13#10'Transfer-Encoding: chunked'#13#10#13#10'4'#13#10'Wiki'#13#10'5'#13#10'pedia'#13#10;
  HttpBytes(LongInt(@S[1]), Length(S), False);
  S := '4'#13#10' fin'#13#10'0'#13#10#13#10;
  BodyBytes(LongInt(@S[1]), Length(S));
  Expect_('HTTP chunked : code 200', HStatus = 200);
  Expect_('HTTP chunked : 13 octets decodes', HBody = 13);
  Expect_('HTTP chunked : fin vue et texte trouve', HDone And HFound);
  HttpReset;
  S := 'HTTP/1.1 404 Not Found'#13#10'Content-Length: 3'#13#10#13#10'abc';
  HttpBytes(LongInt(@S[1]), Length(S), False);
  Expect_('HTTP 404 : code et raison', (HStatus = 404) And (HReason = 'Not Found') And HDone);
  HttpReset;
  S := 'HTTP/1.1 302 Found'#13#10'Location: /ok'#13#10'Content-Length: 0'#13#10#13#10;
  HttpBytes(LongInt(@S[1]), Length(S), False);
  Expect_('HTTP 302 : adresse de redirection', (HStatus = 302) And (HLoc = '/ok') And HDone);
  { destinataires }
  S := ' a@b.com ; Nom <c@d.org>,,e@f.net ';
  N := 0;
  While NextAddr(S, S2) Do Inc(N);
  Expect_('Trois destinataires', N = 3);
  Expect_('Adresse courriel invalide', Not MailOk('pas une adresse'));
  { masque du mot de passe }
  S := 'MotDePasse!123';
  S2 := MaskPass(S);
  Expect_('Mot de passe masque (pas en clair)', (Pos('MotDePasse', S2) = 0) And (Length(S2) = 2 * Length(S)));
  Expect_('Mot de passe retrouve', UnmaskPass(S2) = S);
  Expect_('Pourcentage', Pct(199, 200) = '99,5 %');
  Expect_('Duree', Dur(125000) = '2 min 05 s');
  { configuration ecrite puis relue (fichier temporaire) }
  Save1 := CfgFile; Save2 := SmPass;
  CfgFile := DirOf(LogFile) + 'SUPTEST.CFG';
  Defaults;
  NSites := 0;
  SmHost := 'smtp.exemple.com'; SmPass := 'Secret-42'; OptInterval := 90;
  Dummy := AddSite(True, 'Essai', 'http://10.0.2.2:8080/ok', 'Bienvenue');
  Dummy := AddSite(False, 'Autre', 'https://www.exemple.com/', '');
  T := SaveCfg;
  N := 0;
  If T Then
  Begin
    K := 0; H := '';
    If DosOpen(Z(CfgFile), LongInt(@N), LongInt(@K), 0, 0, 1, $40, 0) = 0 Then
    Begin
      Po := 0;
      Dummy := DosRead(N, LongInt(@FileBuf), SizeOf(FileBuf), LongInt(@Po));
      Dummy := DosClose(N);
      For K := 0 To Po - 9 Do
        If (FileBuf[K] = Ord('S')) And (FileBuf[K + 1] = Ord('e')) And (FileBuf[K + 2] = Ord('c')) And
           (FileBuf[K + 3] = Ord('r')) And (FileBuf[K + 4] = Ord('e')) And (FileBuf[K + 5] = Ord('t')) Then H := 'clair';
    End;
    Expect_('Configuration sans mot de passe en clair', H = '');
  End;
  LoadCfg;
  Expect_('Configuration relue', T And (NSites = 2) And (Sites[0].Expect = 'Bienvenue') And Not Sites[1].On_ And
          (SmPass = 'Secret-42') And (OptInterval = 90) And (SmHost = 'smtp.exemple.com'));
  Dummy := DosDelete(Z(CfgFile));
  CfgFile := Save1;
  WriteLn('SUPPORT /TEST : ', TestOk + TestBad, ' essais, ', TestOk, ' OK, ', TestBad, ' ECHEC');
End;

Procedure CliJob(Var J : TJob);
Begin
  WJob := J;
  WkTakeSettings;
  WkAborted := False;
  DoJob;
End;

Procedure RunCli;
Var A, Msg : String; Code, Ms, K, Bad : LongInt; Ok : Boolean; J : TJob; R : TRes;
Begin
  CliMode := True;
  A := UpStr(ParamStr(1));
  If A = '/TEST' Then
  Begin
    SelfTest;
    If TestBad > 0 Then Halt(1);
    Halt(0);
  End;
  LoadCfg;
  WkTakeSettings;
  If A = '/CHECK' Then
  Begin
    If ParamCount < 2 Then
    Begin
      WriteLn('Syntaxe : SUPPORT /CHECK adresse [texte attendu]');
      Halt(2);
    End;
    Msg := '';
    For K := 3 To ParamCount Do
    Begin
      If Msg <> '' Then Msg := Msg + ' ';
      Msg := Msg + ParamStr(K);
    End;
    Ok := CheckSite(ParamStr(2), Msg, Code, Ms, Msg);
    If Ok Then WriteLn('BON    ', ParamStr(2), ' : ', Msg, ' (', Ms, ' ms)')
    Else WriteLn('PANNE  ', ParamStr(2), ' : ', Msg, ' (code ', Code, ', ', Ms, ' ms)');
    If Ok Then Halt(0) Else Halt(1);
  End
  Else If A = '/ROUND' Then
  Begin
    Bad := 0;
    For K := 0 To NSites - 1 Do
      If Sites[K].On_ Then
      Begin
        Ok := CheckSite(Sites[K].Url, Sites[K].Expect, Code, Ms, Msg);
        R.Kind := jkCheck; R.SiteId := Sites[K].Id; R.Code := Code; R.Ms := Ms; R.Ok := Ok; R.Msg := Msg;
        If Ok Then WriteLn('BON    ', Sites[K].Name, ' : ', Msg, ' (', Ms, ' ms)')
        Else
        Begin
          Inc(Bad);
          WriteLn('PANNE  ', Sites[K].Name, ' : ', Msg, ' (code ', Code, ', ', Ms, ' ms)');
          { en ligne de commande, un seul tour : l'alerte part tout de suite }
          OptFails := 1;
          ApplyCheck(R);
          Lock;
          If Not TakeJob(J) Then J.Kind := 0;
          Unlock;
          If J.Kind = jkMail Then
          Begin
            If SmtpSend(J, Msg) Then WriteLn('       courriel d''alerte envoye')
            Else WriteLn('       courriel NON envoye : ', Msg);
          End;
        End;
      End;
    WriteLn('SUPPORT /ROUND : ', NSites, ' site(s), ', Bad, ' en panne');
    Halt(Bad);
  End
  Else If A = '/MAIL' Then
  Begin
    QueueMail(3, -1);
    Lock;
    Ok := TakeJob(J);
    Unlock;
    If Not Ok Then Halt(1);
    If SmtpSend(J, Msg) Then
    Begin
      WriteLn('Courriel d''essai envoye.');
      Halt(0);
    End;
    WriteLn('Courriel NON envoye : ', Msg);
    Halt(1);
  End
  Else
  Begin
    WriteLn('Syntaxe : SUPPORT [/CHECK adresse [texte] | /ROUND | /MAIL | /TEST]');
    Halt(2);
  End;
End;

{ ==================================================================== }
{ Programme principal                                                   }
{ ==================================================================== }

Var
  Fl, Sw, Sh, W, H, Tid, T0 : LongInt;
  Rc0 : Array[0..3] Of LongInt;

BEGIN
  Hab := 0; Client := 0; Frame := 0; LogHw := 0; MenuHw := 0; DlgFr := 0; DlgPaint := 0;
  Sem := 0; JHead := 0; JCount := 0; MHead := 0; MCount := 0; RHead := 0; RCount := 0; LHead := 0; LCount := 0; UiN := 0;
  WkAlive := False; WkQuit := False; WkActive := False; WkAborted := False; WkSock := -1; TlsH := 0;
  NetOk := False; Running := False; NeedPaint := False; Tick := 0; MailsSent := 0; MailsFailed := 0;
  NSites := 0; Sel := 0; TopRow := 0; NextId := 1; HistSite := -1;
  For W := 0 To 6 Do Btn[W] := 0;
  CliMode := False;
  CliW := 632; CliH := 412;
  PickFiles;
  If (ParamCount > 0) And (Copy(ParamStr(1), 1, 1) = '/') Then
  Begin
    RunCli;
    Halt(0);
  End;
  LoadCfg;
  If NSites = 0 Then Sel := -1;
  Dummy := DosCreateMutexSem(0, LongInt(@Sem), 0, 0);
  Hab := WinInitialize(0);
  Hmq := WinCreateMsgQueue(Hab, 0);
  Dummy := WinRegisterClass(Hab, Z('SUPPORT24'), LongInt(@ClientProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('SUPDLG'), LongInt(@DlgProc), 0, 0);
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_SIZEBORDER Or FCF_MINBUTTON Or FCF_MAXBUTTON Or FCF_TASKLIST;
  Frame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('SUPPORT24'), Z2(AppTitle), 0, 0, 0, LongInt(@Client));
  BuildMenu;
  MakeButtons(Client);
  Sw := WinQuerySysValue(HWND_DESKTOP, 20); Sh := WinQuerySysValue(HWND_DESKTOP, 21);
  W := MinL(640, Sw); H := MinL(460, Sh);
  Dummy := WinSetWindowPos(Frame, HWND_TOP, (Sw - W) Div 2, MaxL(0, (Sh - H) Div 2), W, H,
                           SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE);
  Dummy := WinQueryWindowRect(Client, LongInt(@Rc0));
  CliW := Rc0[2]; CliH := Rc0[3];
  Layout;
  Log('Support 24x7 ' + AppVer + ' : ' + IStr(NSites) + ' site(s), configuration ' + CfgFile);
  If Not MailReady Then Log('Alertes : configurez le serveur SMTP (Options > Param'#138'tres)');
  { le fil de travail reseau }
  Tid := 0;
  WkAlive := True;
  If DosCreateThread(LongInt(@Tid), LongInt(@Worker), 0, 0, 262144) <> 0 Then
  Begin
    WkAlive := False;
    Log('Impossible de cr'#130'er le fil de travail : surveillance impossible');
  End
  Else If OptAuto And (NSites > 0) Then StartMon;
  Dummy := WinStartTimer(Hab, Client, 1, 250);
  Dummy := WinSetActiveWindow(HWND_DESKTOP, Frame);
  Dummy := WinSetFocus(HWND_DESKTOP, Client);
  While WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) <> 0 Do Dummy := WinDispatchMsg(Hab, LongInt(@Qmsg));
  { fin : arreter le fil (attente en cours coupee) }
  Dummy := WinStopTimer(Hab, Client, 1);
  WkQuit := True;
  Lock;
  JCount := 0; MCount := 0;
  If WkActive Then
  Begin
    WkAborted := True;
    If WkSock >= 0 Then Dummy := SoAbort(WkSock);
  End;
  Unlock;
  T0 := KTicks;
  While WkAlive And (KTicks - T0 < 3000) Do Dummy := DosSleep(50);
  DrainLog;
  FileLog(Copy(NowStamp, 1, 10) + ' ' + NowTime + '  Support 24x7 ferm'#130);
  Dummy := WinDestroyWindow(Frame);
END.
