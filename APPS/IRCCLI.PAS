{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: IRCCLI - Client IRC (Internet Relay Chat) d'OS2-Zero,
  application de Presentation Manager du dossier Outils reseau.
}

Program IRCCLI;

{$R-,S-,I-}

{ Compilation : OS2PC APPS\IRCCLI.PAS IRCCLI.EXE

  Bureau, dossier Outils reseau, Client IRC.

  Protocole (RFC 1459, RFC 2812 et extensions IRCv3 courantes) :
  - connexion TCP (port 6667) ou chiffree par TLS (port 6697, TLS32.DLL :
    TLS 1.3 ou TLS 1.2) ; mot de passe du serveur (PASS) ;
  - negociation des capacites (CAP LS 302, CAP REQ) : multi-prefix,
    away-notify, et sasl pour l'authentification SASL PLAIN (compte et mot
    de passe, AUTHENTICATE en base64) ;
  - enregistrement NICK / USER, pseudo de rechange si le pseudo est pris
    (433), puis pseudo suivi de _ ; ISUPPORT (005) : PREFIX, CHANTYPES,
    NETWORK, CASEMAPPING ; canaux rejoints automatiquement apres 001 ;
  - PING / PONG, mesure de la latence (PING :LAG toutes les 30 s), delai
    de 240 s sans donnees -> connexion consideree comme perdue ;
  - reconnexion automatique (15 s, 10 essais au plus) avec retour dans les
    canaux ouverts ;
  - controle du debit des envois (5 lignes d'un coup, puis une ligne par
    1,5 s), comme les clients habituels, pour ne pas etre expulse du
    serveur pour inondation (flood) ;
  - CTCP : ACTION (/me), VERSION, PING, TIME, CLIENTINFO, USERINFO,
    SOURCE ; reponses par NOTICE ;
  - textes recus en UTF-8 (ou Latin-1 s'ils ne sont pas de l'UTF-8 valide)
    convertis vers la page de codes 850 de la police d'OS2-Zero ; textes
    envoyes en UTF-8 (ou Latin-1, au choix dans les Preferences) ;
  - codes de mise en forme de mIRC : gras (^B), couleurs (^K, 16 couleurs
    qui sont exactement celles de l'ecran VGA), inverse (^R), souligne
    (^U), retour a la normale (^O) ; affiches et tapes au clavier.

  Interface (apparence d'OS/2 Warp) :
  - barre de menus d'OS/2 (Fichier, Edition, Affichage, Canal,
    Utilisateur, Options, Fenetre, Aide) avec lettres soulignees,
    articles coches et grises selon l'etat de la connexion ;
  - barre d'outils a icones dessinees ; barre des fenetres (onglets : etat
    du serveur, canaux, conversations privees, liste des canaux, aide),
    colorees selon l'activite (evenement, message, mention de votre
    pseudo) ; ligne du sujet du canal et de ses modes ;
  - zone des messages dessinee par GPI : horodatage, couleur de chaque
    pseudo, retrait des lignes suivantes d'un message long, barre de
    defilement, molette, selection de lignes a la souris (copiees dans le
    presse-papiers), double clic sur une adresse http(s):// (Navigateur
    Web d'OS2-Zero) ou sur un #canal (rejoindre) ;
  - liste des utilisateurs du canal triee par rang (~ & @ % +), puis par
    nom ; double clic : conversation privee ; bouton 2 : menu Utilisateur
    (Whois, operateur, parole, expulser, bannir, ignorer, CTCP) ;
  - ligne de saisie : historique (fleches), completion des pseudos, des
    canaux et des commandes (Tab), Alt+1 a Alt+9 et Alt+fleches pour
    passer d'une fenetre a l'autre, Pg.Prec / Pg.Suiv pour faire defiler ;
  - barre d'etat : pseudo et modes, serveur et chiffrement, latence,
    nombre d'utilisateurs du canal ;
  - boites de dialogue grises d'OS/2 : Connexion (reseaux favoris :
    Libera.Chat, OFTC, EFnet, IRCnet, Undernet, DALnet, QuakeNet, Rizon...),
    Rejoindre un canal, Modes du canal, Preferences, saisies simples.

  Commandes : /join /part /cycle /msg /query /me /notice /nick /quit
  /topic /kick /ban /unban /kb /op /deop /voice /devoice /hop /dehop
  /mode /whois /whowas /who /away /back /list /names /invite /ctcp /ping
  /version /time /ignore /unignore /raw (/quote) /motd /lusers /info
  /clear /close /server /connect /disconnect /reconnect /say /amsg /help.

  API d'OS/2 utilisees :
  - PMWIN : WinCreateStdWindow (cadre a bordure de taille, liste des
    taches), WinCreateWindow (champ de saisie WC_ENTRYFIELD, barres de
    defilement WC_SCROLLBAR, controles des boites : WC_STATIC, WC_BUTTON,
    WC_COMBOBOX), WinCreateMenu (modeles de menus), WinPopupMenu (menus
    contextuels), MM_SETITEMATTR / MM_INSERTITEM / MM_DELETEITEM (menu
    Fenetre tenu a jour), WinStartTimer, WinPostMsg (la tache reseau
    previent l'interface), WinMessageBox, presse-papiers (CF_TEXT),
    WinAlarm (son lors d'une mention) ;
  - PMGPI : GpiCreateLogColorTable (couleurs RVB), GpiBox, GpiLine,
    GpiCharStringAt (police 8 x 16) ;
  - DOSCALLS : DosCreateThread (une tache pour le reseau : resolution du
    nom, connexion, poignee de main TLS, lecture et envoi), semaphore
    d'exclusion (DosCreateMutexSem, DosRequestMutexSem,
    DosReleaseMutexSem) qui protege les deux files d'octets partagees,
    DosAllocMem / DosFreeMem (tampons des fenetres), DosOpen / DosWrite /
    DosSetFilePtr (journaux), DosCreateDir, DosGetDateTime,
    DosQuerySysInfo (QSV_MS_COUNT), DosExecPgm (Navigateur Web) ;
  - TCPIP32 : sock_init, gethostbyname, inet_addr, socket, connect, send,
    recv, select, soclose ; TLS32 : TLSOPEN, TLSSEND, TLSRECV, TLSCLOSE,
    TLSERROR, TLSINFO, TLSPENDING (enregistrements deja recus, que select
    ne voit plus sur la socket) ;
  - PMMERGE : PrfQueryProfileString / PrfWriteProfileString : reglages
    dans OS2.INI (application PM_IRCClient). Les mots de passe (serveur,
    SASL) ne sont jamais enregistres.

  Journaux : C:\RESEAU\IRC\ (ou D:\RESEAU\IRC\ si C: n'est pas
  inscriptible), un fichier par reseau et par fenetre, texte sans codes
  de mise en forme, si l'option est cochee dans les Preferences. }

Const
  { messages de PM }
  WM_CREATE = $0001; WM_DESTROY = $0002; WM_SIZE = $0007; WM_SETFOCUS = $000F;
  WM_COMMAND = $0020; WM_PAINT = $0023; WM_TIMER = $0024; WM_CLOSE = $0029;
  WM_QUIT = $002A; WM_CONTROL = $0030; WM_VSCROLL = $0031;
  WM_ERASEBACKGROUND = $004F;
  WM_MOUSEMOVE = $0070; WM_BUTTON1DOWN = $0071; WM_BUTTON1UP = $0072;
  WM_BUTTON1DBLCLK = $0073; WM_BUTTON2DOWN = $0074; WM_BUTTON2UP = $0075;
  WM_CHAR = $007A; WM_USER = $1000;
  WM_IRCDATA = WM_USER + 1;            { donnees recues (tache reseau) }
  WM_IRCNET = WM_USER + 2;             { etat de la connexion }
  { fenetres }
  FCF_TITLEBAR = 1; FCF_SYSMENU = 2; FCF_SIZEBORDER = 8; FCF_MINBUTTON = $10;
  FCF_MAXBUTTON = $20; FCF_DLGBORDER = $100; FCF_TASKLIST = $800;
  HWND_DESKTOP = 1; HWND_TOP = 3;
  SWP_SIZE = 1; SWP_MOVE = 2; SWP_ZORDER = 4; SWP_SHOW = 8; SWP_HIDE = $10;
  SWP_ACTIVATE = $80;
  WS_VISIBLE = $80000000; WS_CLIPCHILDREN = $20000000; WS_GROUP = $00010000;
  WS_TABSTOP = $00020000;
  WC_COMBOBOX = $FFFF0002; WC_BUTTON = $FFFF0003; WC_STATIC = $FFFF0005;
  WC_ENTRYFIELD = $FFFF0006; WC_SCROLLBAR = $FFFF0008;
  BS_PUSHBUTTON = 0; BS_AUTOCHECKBOX = 2; BS_DEFAULT = $0400;
  SS_TEXT = 1; SS_GROUPBOX = 2; DT_VCENTER = $0400; DT_WORDBREAK = $4000;
  ES_AUTOSCROLL = 4; ES_MARGIN = 8; ES_UNREADABLE = $80;
  CBS_DROPDOWNLIST = 4; CBN_LBSELECT = 3;
  SBS_VERT = 1;
  EM_QUERYSEL = $0141; EM_SETSEL = $0142; EM_SETTEXTLIMIT = $0143;
  BM_QUERYCHECK = $0124; BM_SETCHECK = $0125;
  LM_INSERTITEM = $0161; LM_SELECTITEM = $0164; LM_QUERYSELECTION = $0165;
  SBM_SETSCROLLBAR = $01A0; SBM_SETPOS = $01A1; SBM_SETTHUMBSIZE = $01A6;
  SB_LINEUP = 1; SB_LINEDOWN = 2; SB_PAGEUP = 3; SB_PAGEDOWN = 4;
  SB_SLIDERTRACK = 5; SB_SLIDERPOSITION = 6;
  MIS_TEXT = 1; MIS_SEPARATOR = 4; MIS_SUBMENU = $10;
  MIA_CHECKED = $2000; MIA_DISABLED = $4000;
  MM_INSERTITEM = $0180; MM_DELETEITEM = $0181; MM_QUERYITEM = $0182;
  MM_SETITEMATTR = $0192;
  SV_CXSCREEN = 20; SV_CYSCREEN = 21;
  { boites de message }
  MB_OK = 0; MB_OKCANCEL = 1; MB_YESNO = 4;
  MB_ICONQUESTION = $10; MB_ICONWARNING = $20; MB_ICONINFO = $30;
  MB_ICONERROR = $40; MB_MOVEABLE = $4000;
  MBID_OK = 1; MBID_YES = 6;
  { clavier }
  KC_CHAR = 1; KC_VIRTUALKEY = 2; KC_SCANCODE = 4; KC_SHIFT = 8; KC_CTRL = $10;
  KC_ALT = $20; KC_KEYUP = $40;
  PVK_BACKSPACE = $05; PVK_TAB = $06; PVK_BACKTAB = $07; PVK_NEWLINE = $08;
  PVK_ESC = $0F; PVK_PAGEUP = $11; PVK_PAGEDOWN = $12; PVK_END = $13;
  PVK_HOME = $14; PVK_LEFT = $15; PVK_UP = $16; PVK_RIGHT = $17;
  PVK_DOWN = $18; PVK_ENTER = $1E; PVK_F1 = $20; PVK_F3 = $22;
  { couleurs (RVB) }
  ClrFace = $CCCCCC; ClrShadow = $808080; ClrHi = $FFFFFF; ClrDark = 0;
  ClrNavy = $000080; ClrWhite = $FFFFFF; ClrMaroon = $800000; ClrRed = $FF0000;
  ClrBlue = $0000FF; ClrGreen = $008000;
  { sortes de fenetres IRC }
  WK_STATUS = 0; WK_CHAN = 1; WK_QUERY = 2; WK_LIST = 3; WK_HELP = 4;
  { commandes des menus }
  CM_CONNECT = 100; CM_DISCONNECT = 101; CM_RECONNECT = 102; CM_SAVELOG = 103;
  CM_LOGDIR = 104; CM_EXIT = 105;
  CM_CUT = 120; CM_COPY = 121; CM_PASTE = 122; CM_COPYWIN = 123; CM_CLEAR = 124;
  CM_FIND = 125; CM_FINDNEXT = 126; CM_SELALL = 127;
  CM_NICKLIST = 140; CM_TOOLBAR = 141; CM_STAMPS = 142; CM_COLORS = 143;
  CM_JOINPART = 144;
  CM_JOIN = 160; CM_PART = 161; CM_LIST = 162; CM_TOPIC = 163; CM_MODES = 164;
  CM_INVITE = 165; CM_QUERY = 166; CM_CYCLE = 167; CM_BANLIST = 168;
  CM_U_QUERY = 180; CM_U_WHOIS = 181; CM_U_OP = 182; CM_U_DEOP = 183;
  CM_U_VOICE = 184; CM_U_DEVOICE = 185; CM_U_KICK = 186; CM_U_BAN = 187;
  CM_U_KB = 188; CM_U_IGNORE = 189; CM_U_VERSION = 190; CM_U_PING = 191;
  CM_U_TIME = 192; CM_U_CLIENTINFO = 193; CM_U_COPYNICK = 194; CM_U_HOP = 195;
  CM_U_DEHOP = 196;
  CM_PREFS = 210; CM_NICK = 211; CM_AWAY = 212; CM_RAW = 213; CM_IGNLIST = 214;
  CM_NEXTWIN = 230; CM_PREVWIN = 231; CM_CLOSEWIN = 232; CM_WIN0 = 250;
  CM_HELPCMD = 300; CM_HELPKEYS = 301; CM_ABOUT = 302;
  { sous-menus de la barre (identificateurs des articles) }
  SM_FILE = 900; SM_EDIT = 901; SM_VIEW = 902; SM_CHAN = 903; SM_USER = 904;
  SM_OPT = 905; SM_WIN = 906; SM_HELP = 907; SM_CTCP = 908;
  IniApp = 'PM_IRCClient';
  AppName = 'Client IRC';
  AppVer = 'OS2-Zero Client IRC 1.0 (OS/2 Warp, Presentation Manager)';
  { tailles }
  MaxWin = 40;                         { fenetres IRC }
  MaxLines = 600;                      { lignes gardees par fenetre }
  MaxNicks = 2000;                     { utilisateurs par canal }
  InSize = 131072;                     { file des octets recus }
  OutSize = 32768;                     { file des octets a envoyer }
  SbW = 16;
  ChW = 8; ChH = 16;                     { police 8 x 16 }

Type
  PByt = ^Byte;
  PLng = ^LongInt;
  TLine = String[255];
  TLines = Array[0..MaxLines - 1] Of TLine;
  PLines = ^TLines;
  TNickE = Record
    Pf : String[7];                    { prefixes (multi-prefix) }
    Nk : String[31];
    Hs : String[63];                   { utilisateur@hote s'il est connu }
    Aw : Boolean;                      { absent (away-notify) }
  End;
  TNicks = Array[0..MaxNicks - 1] Of TNickE;
  PNicks = ^TNicks;
  TWin = Record
    Used : Boolean;
    Kind : LongInt;
    Name : String[63];
    Topic : String[255];
    Modes : String[63];
    Lines : PLines;
    LHead, LCount : LongInt;           { anneau : plus ancienne, nombre }
    Scroll : LongInt;                  { lignes remontees depuis le bas }
    Nicks : PNicks;
    NCount, NTop, NSel : LongInt;
    NamesNew : Boolean;                { une reponse NAMES commence }
    Act : LongInt;                     { 0 rien, 1 evenement, 2 message, 3 mention }
    Joined : Boolean;
    Key : String[31];
    SelA, SelB : LongInt;              { lignes choisies a la souris }
  End;

{ ---- DOSCALLS ---- }
Function DosAllocMem(PPb, Cb, Flag : LongInt) : LongInt; External 'DOSCALLS';
Function DosFreeMem(P : LongInt) : LongInt; External 'DOSCALLS';
Function DosQuerySysInfo(A, B, P, N : LongInt) : LongInt; External 'DOSCALLS';
Function DosGetDateTime(P : LongInt) : LongInt; External 'DOSCALLS';
Function DosSleep(Ms : LongInt) : LongInt; External 'DOSCALLS';
Function DosCreateThread(PTid, PFn, Param, Flags, CbStack : LongInt) : LongInt; External 'DOSCALLS';
Function DosCreateMutexSem(PName, PH, Attr, State : LongInt) : LongInt; External 'DOSCALLS';
Function DosRequestMutexSem(H, Timeout : LongInt) : LongInt; External 'DOSCALLS';
Function DosReleaseMutexSem(H : LongInt) : LongInt; External 'DOSCALLS';
Function DosOpen(PName, PHf, PAct, Cb, Attr, Fl, Mode, PEa : LongInt) : LongInt; External 'DOSCALLS';
Function DosRead(H, B, Cb, PA : LongInt) : LongInt; External 'DOSCALLS';
Function DosWrite(H, B, Cb, PA : LongInt) : LongInt; External 'DOSCALLS';
Function DosClose(H : LongInt) : LongInt; External 'DOSCALLS';
Function DosDelete(PName : LongInt) : LongInt; External 'DOSCALLS';
Function DosSetFilePtr(H, Ofs, Meth, PNew : LongInt) : LongInt; External 'DOSCALLS';
Function DosCreateDir(PName, PEa : LongInt) : LongInt; External 'DOSCALLS';
Function DosExecPgm(PObj, CbObj, Flag, PArg, PEnv, PRes, PName : LongInt) : LongInt; External 'DOSCALLS';
Function DosExit(Act, Code : LongInt) : LongInt; External 'DOSCALLS';
{ ---- TCPIP32 ---- }
Function sock_init : LongInt; External 'TCPIP32' Name 'sock_init';
Function socket(D, T, P : LongInt) : LongInt; External 'TCPIP32' Name 'socket';
Function connect(S, A, L : LongInt) : LongInt; External 'TCPIP32' Name 'connect';
Function send(S, B, L, F : LongInt) : LongInt; External 'TCPIP32' Name 'send';
Function recv(S, B, L, F : LongInt) : LongInt; External 'TCPIP32' Name 'recv';
Function soclose(S : LongInt) : LongInt; External 'TCPIP32' Name 'soclose';
Function gethostbyname(P : LongInt) : LongInt; External 'TCPIP32' Name 'gethostbyname';
Function inet_addr(P : LongInt) : LongInt; External 'TCPIP32' Name 'inet_addr';
Function select(PS, NR, NW, NE, Tm : LongInt) : LongInt; External 'TCPIP32' Name 'select';
{ ---- TLS32 ---- }
Function TlsOpen(S, PHost : LongInt) : LongInt; External 'TLS32' Name 'TLSOPEN';
Function TlsSend(H, B, L : LongInt) : LongInt; External 'TLS32' Name 'TLSSEND';
Function TlsRecv(H, B, L : LongInt) : LongInt; External 'TLS32' Name 'TLSRECV';
Function TlsClose(H : LongInt) : LongInt; External 'TLS32' Name 'TLSCLOSE';
Function TlsError(B, Cb : LongInt) : LongInt; External 'TLS32' Name 'TLSERROR';
Function TlsInfo(H : LongInt) : LongInt; External 'TLS32' Name 'TLSINFO';
Function TlsPending(H : LongInt) : LongInt; External 'TLS32' Name 'TLSPENDING';
{ ---- PMWIN ---- }
Function WinInitialize(Fl : LongInt) : LongInt; External 'PMWIN';
Function WinTerminate(Hab : LongInt) : LongInt; External 'PMWIN';
Function WinCreateMsgQueue(Hab, N : LongInt) : LongInt; External 'PMWIN';
Function WinDestroyMsgQueue(Hmq : LongInt) : LongInt; External 'PMWIN';
Function WinGetMsg(Hab, P, HF, First, Last : LongInt) : LongInt; External 'PMWIN';
Function WinDispatchMsg(Hab, P : LongInt) : LongInt; External 'PMWIN';
Function WinRegisterClass(Hab, PName, Proc, Style, Cb : LongInt) : LongInt; External 'PMWIN';
Function WinCreateStdWindow(HPar, Style, PFl, PCls, PTitle, CStyle, Hmod, Id, PClient : LongInt) : LongInt; External 'PMWIN';
Function WinCreateWindow(HPar, PCls, PName, Style, X, Y, Cx, Cy, HOwn, HBehind, Id, PCtl, PPres : LongInt) : LongInt; External 'PMWIN';
Function WinDestroyWindow(H : LongInt) : LongInt; External 'PMWIN';
Function WinDefWindowProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinBeginPaint(H, Hps, P : LongInt) : LongInt; External 'PMWIN';
Function WinEndPaint(Hps : LongInt) : LongInt; External 'PMWIN';
Function WinInvalidateRect(H, P, Inc : LongInt) : LongInt; External 'PMWIN';
Function WinQueryWindowRect(H, P : LongInt) : LongInt; External 'PMWIN';
Function WinSetWindowPos(H, HB, X, Y, Cx, Cy, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinSetWindowText(H, P : LongInt) : LongInt; External 'PMWIN';
Function WinQueryWindowText(H, Cch, P : LongInt) : LongInt; External 'PMWIN';
Function WinMessageBox(HPar, HOwn, PText, PCap, Id, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinSendMsg(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinPostMsg(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinCreateMenu(HPar, P : LongInt) : LongInt; External 'PMWIN';
Function WinPopupMenu(HPar, HOwn, HMenu, X, Y, Id, Fs : LongInt) : LongInt; External 'PMWIN';
Function WinQuerySysValue(HD, Ix : LongInt) : LongInt; External 'PMWIN';
Function WinSetFocus(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinQueryFocus(HD : LongInt) : LongInt; External 'PMWIN';
Function WinSetActiveWindow(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinSetCapture(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinEnableWindow(H, En : LongInt) : LongInt; External 'PMWIN';
Function WinShowWindow(H, Sh : LongInt) : LongInt; External 'PMWIN';
Function WinCalcFrameRect(H, P, FClient : LongInt) : LongInt; External 'PMWIN';
Function WinSetPresParam(H, Id, Cb, P : LongInt) : LongInt; External 'PMWIN';
Function WinAlarm(HD, Typ : LongInt) : LongInt; External 'PMWIN';
Function WinStartTimer(Hab, H, Id, Dt : LongInt) : LongInt; External 'PMWIN';
Function WinMapWindowPoints(HFrom, HTo, P, N : LongInt) : LongInt; External 'PMWIN';
Function WinOpenClipbrd(Hab : LongInt) : LongInt; External 'PMWIN';
Function WinEmptyClipbrd(Hab : LongInt) : LongInt; External 'PMWIN';
Function WinSetClipbrdData(Hab, Data, Fmt, Info : LongInt) : LongInt; External 'PMWIN';
Function WinQueryClipbrdData(Hab, Fmt : LongInt) : LongInt; External 'PMWIN';
Function WinCloseClipbrd(Hab : LongInt) : LongInt; External 'PMWIN';
{ ---- PMGPI ---- }
Function GpiCreateLogColorTable(Hps, Opt, Fmt, St, N, P : LongInt) : LongInt; External 'PMGPI';
Function GpiSetColor(Hps, C : LongInt) : LongInt; External 'PMGPI';
Function GpiMove(Hps, P : LongInt) : LongInt; External 'PMGPI';
Function GpiLine(Hps, P : LongInt) : LongInt; External 'PMGPI';
Function GpiBox(Hps, Fl, P, H, V : LongInt) : LongInt; External 'PMGPI';
Function GpiCharStringAt(Hps, PPt, N, P : LongInt) : LongInt; External 'PMGPI';
{ ---- profils (OS2.INI) ---- }
Function PrfQueryProfileString(H, A, K, Df, B, M : LongInt) : LongInt; External 'PMMERGE';
Function PrfWriteProfileString(H, A, K, D : LongInt) : LongInt; External 'PMMERGE';

Var
  Hab, Hmq, Dummy : LongInt;
  NameZ, NameZ2, TxtBuf : Array[0..1023] Of Byte;
  Qmsg : Array[0..7] Of LongInt;
  Frame, MainWnd, Inp, MsgSb, NickSb : LongInt;

{ ==================================================================== }
{ Utilitaires                                                           }
{ ==================================================================== }

Procedure PutZ(A : LongInt; S : String);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do PByt(A + K - 1)^ := Ord(S[K]);
  PByt(A + Length(S))^ := 0;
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

Function GetZ(A : LongInt) : String;
Var S : String; P : PByt;
Begin
  S := '';
  P := PByt(A);
  While (P^ <> 0) And (Length(S) < 255) Do
  Begin
    S := S + Chr(P^);
    P := PByt(LongInt(P) + 1);
  End;
  GetZ := S;
End;

Function IStr(V : LongInt) : String;
Var S : String;
Begin
  Str(V, S);
  IStr := S;
End;

Function SInt(S : String; Df : LongInt) : LongInt;
Var V, E : LongInt;
Begin
  Val(S, V, E);
  If (E <> 0) Or (S = '') Then V := Df;
  SInt := V;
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

Function Mk2(A, B : LongInt) : LongInt;
Begin
  Mk2 := (A And $FFFF) Or ((B And $FFFF) Shl 16);
End;

Function UpS(S : String) : String;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do S[K] := UpCase(S[K]);
  UpS := S;
End;

Function TrimS(S : String) : String;
Begin
  While (S <> '') And (S[1] <= ' ') Do Delete(S, 1, 1);
  While (S <> '') And (S[Length(S)] <= ' ') Do Delete(S, Length(S), 1);
  TrimS := S;
End;

Function Two(V : LongInt) : String;
Begin
  Two := Chr(48 + (V Div 10) Mod 10) + Chr(48 + V Mod 10);
End;

Function PadR(S : String; N : LongInt) : String;
Begin
  While Length(S) < N Do S := S + ' ';
  PadR := S;
End;

Function PadL(S : String; N : LongInt) : String;
Begin
  While Length(S) < N Do S := ' ' + S;
  PadL := S;
End;

{ premier mot de S (retire de S) }
Function Word1(Var S : String) : String;
Var K : LongInt;
Begin
  S := TrimS(S);
  K := Pos(' ', S);
  If K = 0 Then
  Begin
    Word1 := S;
    S := '';
  End
  Else
  Begin
    Word1 := Copy(S, 1, K - 1);
    S := TrimS(Copy(S, K + 1, 255));
  End;
End;

Procedure MoveB(Src, Dst, N : LongInt);
Begin
  If N <= 0 Then Exit;
  asm
    push esi
    push edi
    mov esi,Src
    mov edi,Dst
    mov ecx,N
    cld
    rep movsb
    pop edi
    pop esi
  end;
End;

Procedure ZeroB(A, N : LongInt);
Begin
  If N <= 0 Then Exit;
  asm
    push edi
    mov edi,A
    mov ecx,N
    xor eax,eax
    cld
    rep stosb
    pop edi
  end;
End;

{ memoire neuve (pages a zero) : PAG_COMMIT Or PAG_READ Or PAG_WRITE }
Function NewMem(N : LongInt) : LongInt;
Var P : LongInt;
Begin
  P := 0;
  If DosAllocMem(LongInt(@P), N, $13) <> 0 Then P := 0;
  NewMem := P;
End;

Function MsCount : LongInt;
Var V : LongInt;
Begin
  V := 0;
  Dummy := DosQuerySysInfo(14, 14, LongInt(@V), 4);   { QSV_MS_COUNT }
  MsCount := V;
End;

{ heure locale : HH:MM, HH:MM:SS, date }
Var
  DtBuf : Array[0..15] Of Byte;

Procedure GetDt;
Begin
  ZeroB(LongInt(@DtBuf), 16);
  Dummy := DosGetDateTime(LongInt(@DtBuf));
End;

Function HourMin : String;
Begin
  GetDt;
  HourMin := Two(DtBuf[0]) + ':' + Two(DtBuf[1]);
End;

Function HourMinSec : String;
Begin
  GetDt;
  HourMinSec := Two(DtBuf[0]) + ':' + Two(DtBuf[1]) + ':' + Two(DtBuf[2]);
End;

Function DateStr : String;
Begin
  GetDt;
  DateStr := Two(DtBuf[4]) + '/' + Two(DtBuf[5]) + '/' + IStr(DtBuf[6] Or (DtBuf[7] Shl 8));
End;

{ ==================================================================== }
{ Codage des caracteres : UTF-8 / Latin-1 <-> page de codes 850         }
{ ==================================================================== }

Const
  { page 850 (80h a FFh) -> Unicode }
  U850 : Array[128..255] Of Word = (
    $00C7, $00FC, $00E9, $00E2, $00E4, $00E0, $00E5, $00E7, $00EA, $00EB, $00E8, $00EF, $00EE, $00EC,
    $00C4, $00C5, $00C9, $00E6, $00C6, $00F4, $00F6, $00F2, $00FB, $00F9, $00FF, $00D6, $00DC, $00F8,
    $00A3, $00D8, $00D7, $0192, $00E1, $00ED, $00F3, $00FA, $00F1, $00D1, $00AA, $00BA, $00BF, $00AE,
    $00AC, $00BD, $00BC, $00A1, $00AB, $00BB, $2591, $2592, $2593, $2502, $2524, $00C1, $00C2, $00C0,
    $00A9, $2563, $2551, $2557, $255D, $00A2, $00A5, $2510, $2514, $2534, $252C, $251C, $2500, $253C,
    $00E3, $00C3, $255A, $2554, $2569, $2566, $2560, $2550, $256C, $00A4, $00F0, $00D0, $00CA, $00CB,
    $00C8, $0131, $00CD, $00CE, $00CF, $2518, $250C, $2588, $2584, $00A6, $00CC, $2580, $00D3, $00DF,
    $00D4, $00D2, $00F5, $00D5, $00B5, $00FE, $00DE, $00DA, $00DB, $00D9, $00FD, $00DD, $00AF, $00B4,
    $00AD, $00B1, $2017, $00BE, $00B6, $00A7, $00F7, $00B8, $00B0, $00A8, $00B7, $00B9, $00B3, $00B2,
    $25A0, $00A0);
  { Latin-1 (A0h a FFh) -> page 850 }
  L850 : Array[160..255] Of Byte = (
    255, 173, 189, 156, 207, 190, 221, 245, 249, 184, 166, 174, 170, 240, 169, 238, 248, 241, 253,
    252, 239, 230, 244, 250, 247, 251, 167, 175, 172, 171, 243, 168, 183, 181, 182, 199, 142, 143,
    146, 128, 212, 144, 210, 211, 222, 214, 215, 216, 209, 165, 227, 224, 226, 229, 153, 158, 157,
    235, 233, 234, 154, 237, 232, 225, 133, 160, 131, 198, 132, 134, 145, 135, 138, 130, 136, 137,
    141, 161, 140, 139, 208, 164, 149, 162, 147, 228, 148, 246, 155, 151, 163, 150, 129, 236, 231,
    152);

Var
  EncLatin : Boolean;                  { envoyer en Latin-1 plutot qu'en UTF-8 }

{ point de code Unicode -> caractere de la page 850 ('?' s'il manque) }
Function UniTo850(U : LongInt) : LongInt;
Var K : LongInt;
Begin
  If U < 128 Then UniTo850 := U
  Else If (U >= 160) And (U <= 255) Then UniTo850 := L850[U]
  Else
  Begin
    UniTo850 := 63;
    Case U Of
      $2018, $2019, $201A, $2032 : UniTo850 := 39;
      $201C, $201D, $201E, $2033 : UniTo850 := 34;
      $2010, $2011, $2012, $2013, $2014, $2015, $2212 : UniTo850 := 45;
      $2022, $00B7 : UniTo850 := 250;
      $2026 : UniTo850 := 46;
      $20AC : UniTo850 := 69;
      $00A0, $2002, $2003, $2009, $200A, $202F : UniTo850 := 32;
      $200B, $200C, $200D, $FEFF, $FE0F : UniTo850 := -1;   { invisibles }
      $2122 : UniTo850 := 84;
      $0152 : UniTo850 := 79;
      $0153 : UniTo850 := 111;
      $0178 : UniTo850 := 89;
    Else
      For K := 176 To 223 Do
        If U850[K] = U Then UniTo850 := K;
    End;
  End;
End;

{ texte recu (octets A, longueur N) -> page 850 dans Dst ; rend la longueur }
Function DecodeIn(A, N, Dst, Max : LongInt) : LongInt;
Var I, B, U, Need, L, C : LongInt; Ok : Boolean;
Begin
  { UTF-8 valide ? }
  Ok := True;
  I := 0;
  While (I < N) And Ok Do
  Begin
    B := PByt(A + I)^;
    If B < $80 Then Need := 0
    Else If (B And $E0) = $C0 Then Need := 1
    Else If (B And $F0) = $E0 Then Need := 2
    Else If (B And $F8) = $F0 Then Need := 3
    Else Ok := False;
    Inc(I);
    While Ok And (Need > 0) Do
    Begin
      If (I >= N) Or ((PByt(A + I)^ And $C0) <> $80) Then Ok := False;
      Inc(I); Dec(Need);
    End;
  End;
  L := 0; I := 0;
  While (I < N) And (L < Max) Do
  Begin
    B := PByt(A + I)^;
    Inc(I);
    If B < $80 Then C := B
    Else If Not Ok Then
    Begin
      { Latin-1 / Windows-1252 }
      If B >= 160 Then C := L850[B]
      Else If (B = $91) Or (B = $92) Then C := 39
      Else If (B = $93) Or (B = $94) Then C := 34
      Else If (B = $96) Or (B = $97) Then C := 45
      Else If B = $80 Then C := 69
      Else C := 63;
    End
    Else
    Begin
      If (B And $E0) = $C0 Then
      Begin
        U := B And $1F; Need := 1;
      End
      Else If (B And $F0) = $E0 Then
      Begin
        U := B And $0F; Need := 2;
      End
      Else
      Begin
        U := B And $07; Need := 3;
      End;
      While (Need > 0) And (I < N) Do
      Begin
        U := (U Shl 6) Or (PByt(A + I)^ And $3F);
        Inc(I); Dec(Need);
      End;
      C := UniTo850(U);
    End;
    If C >= 0 Then
    Begin
      PByt(Dst + L)^ := C;
      Inc(L);
    End;
  End;
  DecodeIn := L;
End;

{ caractere de la page 850 -> octets envoyes (UTF-8 ou Latin-1) a A ;
  rend le nombre d'octets }
Function EncodeCh(C, A : LongInt) : LongInt;
Var U : LongInt;
Begin
  If C < 128 Then
  Begin
    PByt(A)^ := C;
    EncodeCh := 1;
    Exit;
  End;
  U := U850[C];
  If EncLatin Then
  Begin
    If U < 256 Then PByt(A)^ := U Else PByt(A)^ := 63;
    EncodeCh := 1;
  End
  Else If U < $800 Then
  Begin
    PByt(A)^ := $C0 Or (U Shr 6);
    PByt(A + 1)^ := $80 Or (U And $3F);
    EncodeCh := 2;
  End
  Else
  Begin
    PByt(A)^ := $E0 Or (U Shr 12);
    PByt(A + 1)^ := $80 Or ((U Shr 6) And $3F);
    PByt(A + 2)^ := $80 Or (U And $3F);
    EncodeCh := 3;
  End;
End;

{ longueur codee d'une chaine }
Function EncLen(S : String) : LongInt;
Var K, N : LongInt; B : Array[0..3] Of Byte;
Begin
  N := 0;
  For K := 1 To Length(S) Do N := N + EncodeCh(Ord(S[K]), LongInt(@B));
  EncLen := N;
End;

{ ==================================================================== }
{ Comparaison des noms (CASEMAPPING rfc1459 : [ ] \ ~ = accolades | ^)        }
{ ==================================================================== }

Var
  CaseAscii : Boolean;

Function IrcLow(S : String) : String;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do
    If (S[K] >= 'A') And (S[K] <= 'Z') Then S[K] := Chr(Ord(S[K]) + 32)
    Else If Not CaseAscii Then
      Case S[K] Of
        '[' : S[K] := '{';
        ']' : S[K] := '}';
        '\' : S[K] := '|';
        '~' : S[K] := '^';
      End;
  IrcLow := S;
End;

Function SameName(A, B : String) : Boolean;
Begin
  SameName := (Length(A) = Length(B)) And (IrcLow(A) = IrcLow(B));
End;

{ masque avec * et ? (sans distinction de casse) }
Function WildMatch(M, S : String) : Boolean;
Var Mi, Si, Star, Mark : LongInt;
Begin
  M := IrcLow(M); S := IrcLow(S);
  Mi := 1; Si := 1; Star := 0; Mark := 0;
  While Si <= Length(S) Do
  Begin
    If (Mi <= Length(M)) And ((M[Mi] = '?') Or (M[Mi] = S[Si])) Then
    Begin
      Inc(Mi); Inc(Si);
    End
    Else If (Mi <= Length(M)) And (M[Mi] = '*') Then
    Begin
      Star := Mi; Mark := Si;
      Inc(Mi);
    End
    Else If Star > 0 Then
    Begin
      Mi := Star + 1;
      Inc(Mark);
      Si := Mark;
    End
    Else
    Begin
      WildMatch := False;
      Exit;
    End;
  End;
  While (Mi <= Length(M)) And (M[Mi] = '*') Do Inc(Mi);
  WildMatch := Mi > Length(M);
End;

{ base64 (SASL PLAIN) }
Function B64(A, N : LongInt) : String;
Const T : String[64] = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/';
Var R : String; I, V : LongInt;
Begin
  R := '';
  I := 0;
  While I < N Do
  Begin
    V := PByt(A + I)^ Shl 16;
    If I + 1 < N Then V := V Or (PByt(A + I + 1)^ Shl 8);
    If I + 2 < N Then V := V Or PByt(A + I + 2)^;
    R := R + T[((V Shr 18) And 63) + 1] + T[((V Shr 12) And 63) + 1];
    If I + 1 < N Then R := R + T[((V Shr 6) And 63) + 1] Else R := R + '=';
    If I + 2 < N Then R := R + T[(V And 63) + 1] Else R := R + '=';
    I := I + 3;
  End;
  B64 := R;
End;

{ ==================================================================== }
{ Reglages (OS2.INI) et fichiers                                        }
{ ==================================================================== }

Var
  OptStamps, OptColors, OptJoinPart, OptBeep, OptLog, OptReconn : Boolean;
  OptCtcp, OptNickList, OptToolbar, OptQueryOpen : Boolean;
  OptQuitMsg, OptHilite : String;
  CfNet, CfHost, CfNick, CfAlt, CfUser, CfReal, CfJoin : String;
  CfPass, CfSaslUser, CfSaslPass : String;    { mots de passe : jamais enregistres }
  CfPort : LongInt;
  CfTls : Boolean;
  IgnN : LongInt;
  IgnMask : Array[0..31] Of String[79];
  AppDir : String;

Function IniRead(Key, Df : String) : String;
Var B : Array[0..299] Of Byte; S : String;
Begin
  B[0] := 0;
  PutZ(LongInt(@NameZ2), Key);
  Dummy := PrfQueryProfileString(-1, Z(IniApp), LongInt(@NameZ2), 0, LongInt(@B), 290);
  S := GetZ(LongInt(@B));
  If S = '' Then S := Df;
  IniRead := S;
End;

Procedure IniWrite(Key, V : String);
Var B : Array[0..299] Of Byte;
Begin
  PutZ(LongInt(@B), V);
  PutZ(LongInt(@NameZ2), Key);
  If V = '' Then Dummy := PrfWriteProfileString(-1, Z(IniApp), LongInt(@NameZ2), 0)
  Else Dummy := PrfWriteProfileString(-1, Z(IniApp), LongInt(@NameZ2), LongInt(@B));
End;

Function IniBool(Key : String; Df : Boolean) : Boolean;
Var S : String;
Begin
  If Df Then S := IniRead(Key, '1') Else S := IniRead(Key, '0');
  IniBool := S = '1';
End;

Procedure IniBoolW(Key : String; V : Boolean);
Begin
  If V Then IniWrite(Key, '1') Else IniWrite(Key, '0');
End;

Procedure LoadOptions;
Var S, W : String;
Begin
  OptStamps := IniBool('Stamps', True);
  OptColors := IniBool('Colors', True);
  OptJoinPart := IniBool('JoinPart', True);
  OptBeep := IniBool('Beep', True);
  OptLog := IniBool('Log', False);
  OptReconn := IniBool('Reconnect', True);
  OptCtcp := IniBool('Ctcp', True);
  OptNickList := IniBool('NickList', True);
  OptToolbar := IniBool('Toolbar', True);
  OptQueryOpen := IniBool('QueryOpen', True);
  EncLatin := IniBool('Latin1', False);
  OptQuitMsg := IniRead('QuitMsg', 'OS2-Zero : le retour d''OS/2 Warp');
  OptHilite := IniRead('Hilite', '');
  CfNet := IniRead('Network', 'Libera.Chat');
  CfHost := IniRead('Server', 'irc.libera.chat');
  CfPort := SInt(IniRead('Port', '6697'), 6697);
  CfTls := IniBool('Tls', True);
  CfNick := IniRead('Nick', 'OS2Zero' + IStr(MsCount Mod 1000));
  CfAlt := IniRead('AltNick', '');
  CfUser := IniRead('User', 'os2zero');
  CfReal := IniRead('RealName', 'Utilisateur d''OS2-Zero');
  CfJoin := IniRead('AutoJoin', '');
  CfSaslUser := IniRead('SaslUser', '');
  CfPass := ''; CfSaslPass := '';
  IgnN := 0;
  S := IniRead('Ignore', '');
  While (S <> '') And (IgnN < 32) Do
  Begin
    W := Word1(S);
    If W <> '' Then
    Begin
      IgnMask[IgnN] := W;
      Inc(IgnN);
    End;
  End;
End;

Procedure SaveOptions;
Var S : String; K : LongInt;
Begin
  IniBoolW('Stamps', OptStamps); IniBoolW('Colors', OptColors);
  IniBoolW('JoinPart', OptJoinPart); IniBoolW('Beep', OptBeep);
  IniBoolW('Log', OptLog); IniBoolW('Reconnect', OptReconn);
  IniBoolW('Ctcp', OptCtcp); IniBoolW('NickList', OptNickList);
  IniBoolW('Toolbar', OptToolbar); IniBoolW('QueryOpen', OptQueryOpen);
  IniBoolW('Latin1', EncLatin);
  IniWrite('QuitMsg', OptQuitMsg); IniWrite('Hilite', OptHilite);
  S := '';
  For K := 0 To IgnN - 1 Do
    If Length(S) + Length(IgnMask[K]) < 250 Then S := S + IgnMask[K] + ' ';
  IniWrite('Ignore', TrimS(S));
End;

Procedure SaveServer;
Begin
  IniWrite('Network', CfNet); IniWrite('Server', CfHost); IniWrite('Port', IStr(CfPort));
  IniBoolW('Tls', CfTls); IniWrite('Nick', CfNick); IniWrite('AltNick', CfAlt);
  IniWrite('User', CfUser); IniWrite('RealName', CfReal); IniWrite('AutoJoin', CfJoin);
  IniWrite('SaslUser', CfSaslUser);
End;

{ un repertoire est-il inscriptible ? (cree au besoin) }
Function DirWritable(D : String) : Boolean;
Var H, A : LongInt; P : String;
Begin
  DirWritable := False;
  P := Copy(D, 1, Length(D) - 1);
  Dummy := DosCreateDir(Z(P), 0);
  H := 0; A := 0;
  { OPEN_ACTION_REPLACE_IF_EXISTS Or CREATE_IF_NEW ; ecriture }
  If DosOpen(Z(D + 'ESSAI.$$$'), LongInt(@H), LongInt(@A), 0, 0, $12, $41, 0) = 0 Then
  Begin
    Dummy := DosClose(H);
    Dummy := DosDelete(Z(D + 'ESSAI.$$$'));
    DirWritable := True;
  End;
End;

Procedure FindAppDir;
Begin
  AppDir := 'C:\RESEAU\';
  If Not DirWritable(AppDir) Then
  Begin
    AppDir := 'D:\RESEAU\';
    If Not DirWritable(AppDir) Then AppDir := 'C:\RESEAU\';
  End;
End;

Function LogDir : String;
Begin
  Dummy := DosCreateDir(Z(Copy(AppDir, 1, Length(AppDir) - 1)), 0);
  Dummy := DosCreateDir(Z(AppDir + 'IRC'), 0);
  LogDir := AppDir + 'IRC\';
End;

{ nom de fichier sans caracteres interdits }
Function SafeName(S : String) : String;
Var K : LongInt; R : String;
Begin
  R := '';
  For K := 1 To Length(S) Do
    If S[K] In ['A'..'Z', 'a'..'z', '0'..'9', '-', '_'] Then R := R + S[K]
    Else If (S[K] = '#') Or (S[K] = '&') Then R := R + '_'
    Else If S[K] = '.' Then R := R + '-';
  If R = '' Then R := 'IRC';
  SafeName := Copy(R, 1, 40);
End;

{ ajoute une ligne (CR LF) a la fin d'un fichier }
Procedure AppendFile(Path, S : String);
Var H, A, N : LongInt;
Begin
  H := 0; A := 0;
  { OPEN_ACTION_OPEN_IF_EXISTS Or CREATE_IF_NEW ; ecriture, partage }
  If DosOpen(Z(Path), LongInt(@H), LongInt(@A), 0, 0, $11, $41, 0) <> 0 Then Exit;
  N := 0;
  Dummy := DosSetFilePtr(H, 0, 2, LongInt(@N));
  S := S + #13#10;
  Dummy := DosWrite(H, LongInt(@S[1]), Length(S), LongInt(@N));
  Dummy := DosClose(H);
End;

Function FileExists(P : String) : Boolean;
Var H, A : LongInt;
Begin
  H := 0; A := 0;
  FileExists := DosOpen(Z(P), LongInt(@H), LongInt(@A), 0, 0, 1, $40, 0) = 0;
  If H <> 0 Then Dummy := DosClose(H);
End;

{ programme d'OS2-Zero lance avec un argument (Navigateur Web) }
Function RunExe(Exe, Arg : String) : Boolean;
Var P : String; Res : Array[0..1] Of LongInt; Fail : Array[0..63] Of Byte;
    Ab : Array[0..599] Of Byte; L : LongInt;
Begin
  RunExe := False;
  P := 'C:\' + Exe;
  If Not FileExists(P) Then P := 'D:\' + Exe;
  If Not FileExists(P) Then Exit;
  PutZ(LongInt(@Ab), P);
  L := Length(P) + 1;
  PutZ(LongInt(@Ab) + L, Arg);
  Ab[L + Length(Arg) + 1] := 0;
  Res[0] := 0; Res[1] := 0;
  RunExe := DosExecPgm(LongInt(@Fail), 64, 4, LongInt(@Ab), 0, LongInt(@Res), Z2(P)) = 0;
End;

{ ==================================================================== }
{ Tache reseau                                                          }
{ Toute la connexion (TCP et TLS) vit dans une tache : resolution du    }
{ nom, connexion, poignee de main, puis boucle select / recv / send.    }
{ Elle echange des octets avec l'interface par deux files protegees     }
{ par un semaphore d'exclusion et la previent par WinPostMsg.           }
{ ==================================================================== }

Var
  NetSem : LongInt;
  InQ, OutQ : LongInt;                 { files (memoire) }
  InLen, OutLen : LongInt;
  NetGen : LongInt;                    { numero de la connexion }
  NetStop, NetAlive, NetReady, DataPosted : Boolean;
  NetHost : String;
  NetPort : LongInt;
  NetTls : Boolean;
  NetErr : String;
  NetTlsVer : LongInt;
  NetRBuf, NetSBuf : LongInt;
  NetSent, NetRecvd : LongInt;          { octets (statistiques) }

Procedure Lock;
Begin
  Dummy := DosRequestMutexSem(NetSem, -1);
End;

Procedure Unlock;
Begin
  Dummy := DosReleaseMutexSem(NetSem);
End;

Function NetThread(P : LongInt) : LongInt;
Var Gen, S, H, R, N, K, IP, T0, Pen, Now, Sent0 : LongInt;
    A : Array[0..15] Of Byte; Hb : Array[0..299] Of Byte; Eb : Array[0..299] Of Byte;
    Fs : Array[0..0] Of LongInt; Err : String; Closed : Boolean;
Begin
  NetThread := 0;
  Gen := P;
  Err := '';
  S := -1; H := -1;
  Closed := False;
  Dummy := WinPostMsg(MainWnd, WM_IRCNET, 1, Gen);
  If Not NetReady Then
  Begin
    If sock_init <> 0 Then Err := 'R'#130'seau absent (TCP/IP n''est pas configur'#130').'
    Else NetReady := True;
  End;
  IP := 0;
  If Err = '' Then
  Begin
    PutZ(LongInt(@Hb), NetHost);
    IP := inet_addr(LongInt(@Hb));
    If (IP = -1) Or (IP = 0) Then
    Begin
      R := gethostbyname(LongInt(@Hb));
      If R = 0 Then Err := 'Serveur introuvable : ' + NetHost
      Else IP := PLng(PLng(PLng(R + 16)^)^)^;
    End;
  End;
  If (Err = '') And Not NetStop Then
  Begin
    Dummy := WinPostMsg(MainWnd, WM_IRCNET, 2, Gen);
    S := socket(2, 1, 0);
    If S = -1 Then Err := 'Impossible de cr'#130'er la socket.'
    Else
    Begin
      ZeroB(LongInt(@A[0]), 16);
      A[0] := 16; A[1] := 2; A[2] := (NetPort Shr 8) And 255; A[3] := NetPort And 255;
      PLng(LongInt(@A[4]))^ := IP;
      If connect(S, LongInt(@A[0]), 16) <> 0 Then
        Err := 'Le serveur ' + NetHost + ' ne r'#130'pond pas sur le port ' + IStr(NetPort) + '.';
    End;
  End;
  If (Err = '') And NetTls And Not NetStop Then
  Begin
    Dummy := WinPostMsg(MainWnd, WM_IRCNET, 3, Gen);
    H := TlsOpen(S, LongInt(@Hb));
    If H < 0 Then
    Begin
      Eb[0] := 0;
      Dummy := TlsError(LongInt(@Eb), 200);
      Err := 'TLS : ' + GetZ(LongInt(@Eb));
      H := -1;
    End
    Else NetTlsVer := TlsInfo(H);
  End;
  If (Err = '') And Not NetStop Then
  Begin
    Dummy := WinPostMsg(MainWnd, WM_IRCNET, 4, Gen);
    Pen := MsCount;
    Sent0 := NetSent;
    While True Do
    Begin
      { envoi des lignes en attente : 5 d'un coup, puis une par 1,5 s
        (NetStop : tout ce qui reste part, la commande QUIT d'abord) }
      Repeat
        Now := MsCount;
        If Pen < Now Then Pen := Now;
        N := 0;
        If (Pen - Now < 7500) Or NetStop Then
        Begin
          Lock;
          K := 0;
          While (K < OutLen) And (PByt(OutQ + K)^ <> 10) Do Inc(K);
          If K < OutLen Then
          Begin
            N := K + 1;
            If N > 1020 Then N := 1020;
            MoveB(OutQ, NetSBuf, N);
            MoveB(OutQ + K + 1, OutQ, OutLen - K - 1);
            OutLen := OutLen - K - 1;
          End;
          Unlock;
        End;
        If N > 0 Then
        Begin
          If H >= 0 Then R := TlsSend(H, NetSBuf, N)
          Else
          Begin
            K := 0;
            R := 0;
            While (K < N) And (R >= 0) Do
            Begin
              R := send(S, NetSBuf + K, N - K, 0);
              If R > 0 Then K := K + R Else R := -1;
            End;
          End;
          If R < 0 Then
          Begin
            Err := 'Erreur d''envoi : la connexion est rompue.';
            N := 0;
            Closed := True;
          End
          Else NetSent := NetSent + N;
          Pen := Pen + 1500;
        End;
      Until N = 0;
      If NetStop Or Closed Then Break;
      If (H >= 0) And (NetSent = Sent0) Then
      Begin
        { TLS 1.3 : le serveur envoie ses tickets de session apres la
          poignee de main et TLSRECV attend des donnees d'application ;
          le client parle donc d'abord (CAP LS, NICK, USER), sinon les
          deux cotes s'attendraient }
        Dummy := DosSleep(50);
        R := 0;
      End
      Else If (H >= 0) And (TlsPending(H) > 0) Then
        R := 1                         { deja dans le tampon de TLS32 }
      Else
      Begin
        Fs[0] := S;
        R := select(LongInt(@Fs[0]), 1, 0, 0, 50);
      End;
      If R < 0 Then
      Begin
        Err := 'La connexion a '#130't'#130' interrompue.';
        Break;
      End;
      If R > 0 Then
      Begin
        If H >= 0 Then N := TlsRecv(H, NetRBuf, 18000) Else N := recv(S, NetRBuf, 18000, 0);
        If N <= 0 Then
        Begin
          If N < 0 Then Err := 'La connexion a '#130't'#130' interrompue.'
          Else Err := 'Le serveur a ferm'#130' la connexion.';
          Break;
        End;
        NetRecvd := NetRecvd + N;
        { la file pleine : on attend que l'interface la vide }
        T0 := 0;
        While (InLen + N > InSize) And Not NetStop And (T0 < 3000) Do
        Begin
          Dummy := DosSleep(20);
          Inc(T0);
        End;
        Lock;
        If InLen + N <= InSize Then
        Begin
          MoveB(NetRBuf, InQ + InLen, N);
          InLen := InLen + N;
        End;
        K := Ord(DataPosted);
        DataPosted := True;
        Unlock;
        If K = 0 Then Dummy := WinPostMsg(MainWnd, WM_IRCDATA, 0, Gen);
      End;
    End;
  End;
  If H >= 0 Then
  Begin
    If NetStop Then Dummy := TlsClose(H);
  End;
  If S <> -1 Then Dummy := soclose(S);
  If NetStop And (Err = '') Then Err := '';
  NetErr := Err;
  NetAlive := False;
  Dummy := WinPostMsg(MainWnd, WM_IRCNET, 5, Gen);
End;

{ ligne a envoyer (codee en UTF-8 ou en Latin-1) }
Procedure QueueLine(S : String);
Var K, N : LongInt; B : Array[0..1023] Of Byte;
Begin
  N := 0;
  For K := 1 To Length(S) Do
    If (S[K] <> #13) And (S[K] <> #10) Then N := N + EncodeCh(Ord(S[K]), LongInt(@B[N]));
  B[N] := 13; B[N + 1] := 10;
  N := N + 2;
  Lock;
  If OutLen + N <= OutSize Then
  Begin
    MoveB(LongInt(@B), OutQ + OutLen, N);
    OutLen := OutLen + N;
  End;
  Unlock;
End;

{ ligne prioritaire (PONG) : en tete de la file }
Procedure QueueFirst(S : String);
Var N, K : LongInt;
Begin
  S := S + #13#10;
  N := Length(S);
  Lock;
  If OutLen + N <= OutSize Then
  Begin
    { decalage vers la fin (de la derniere case a la premiere) }
    For K := OutLen - 1 DownTo 0 Do PByt(OutQ + K + N)^ := PByt(OutQ + K)^;
    MoveB(LongInt(@S[1]), OutQ, N);
    OutLen := OutLen + N;
  End;
  Unlock;
End;

{ ==================================================================== }
{ Fenetres IRC (etat du serveur, canaux, conversations privees...)      }
{ Chaque fenetre garde ses lignes dans un anneau ; une ligne commence   }
{ par un octet de drapeaux (1 : mention, 2 : suite d'un message long,   }
{ 4 : message envoye), puis l'heure (HH:MM), puis le texte avec les     }
{ codes de mise en forme de mIRC (^B gras, ^K couleur, ^O normal, ^R    }
{ inverse, ^U souligne) et ^A : marque du retrait des lignes suivantes. }
{ ==================================================================== }

Const
  LF_HILITE = 1; LF_CONT = 2; LF_OWN = 4;
  LF_NOTIME = 8;                       { pas d'heure (liste des canaux) }
  CB = #2; CK = #3; CO = #15; CR_ = #22; CU = #31; CI = #1;

Var
  Wins : Array[0..MaxWin - 1] Of TWin;
  WCount, Cur : LongInt;
  { etat de la connexion }
  NetPhase : LongInt;                  { 0 deconnecte, 1 resolution, 2 connexion, 3 TLS, 4 connecte }
  Registered, UserQuit, CapEnd, SaslOn : Boolean;
  MyNick, MyModes, ServerName, NetName, AwayMsg : String;
  PrefModes, PrefChars, ChanTypes : String;
  LagMs, PingSentAt, LastPing, LastRecv, ConnAt : LongInt;
  ReconnTries, ReconnAt, QuitAt, NickTry : LongInt;
  RejoinList : String;
  WinMenuDirty : Boolean;
  ListOpen : Boolean;                  { une reponse LIST arrive }

Function StripCodes(S : String) : String;
Var R : String; K, D : LongInt;
Begin
  R := '';
  K := 1;
  While K <= Length(S) Do
  Begin
    If S[K] = CK Then
    Begin
      Inc(K);
      D := 0;
      While (K <= Length(S)) And (D < 2) And (S[K] In ['0'..'9']) Do
      Begin
        Inc(K); Inc(D);
      End;
      If (D > 0) And (K < Length(S)) And (S[K] = ',') And (S[K + 1] In ['0'..'9']) Then
      Begin
        Inc(K);
        D := 0;
        While (K <= Length(S)) And (D < 2) And (S[K] In ['0'..'9']) Do
        Begin
          Inc(K); Inc(D);
        End;
      End;
    End
    Else If Ord(S[K]) < 32 Then Inc(K)
    Else
    Begin
      R := R + S[K];
      Inc(K);
    End;
  End;
  StripCodes := R;
End;

Function IsChan(S : String) : Boolean;
Begin
  IsChan := (S <> '') And (Pos(S[1], ChanTypes) > 0);
End;

Function WinFind(Name : String) : LongInt;
Var K : LongInt;
Begin
  WinFind := -1;
  For K := 0 To WCount - 1 Do
    If (Wins[K].Kind <> WK_STATUS) And SameName(Wins[K].Name, Name) Then
    Begin
      WinFind := K;
      Exit;
    End;
End;

Function WinKindFind(Kind : LongInt) : LongInt;
Var K : LongInt;
Begin
  WinKindFind := -1;
  For K := 0 To WCount - 1 Do
    If Wins[K].Kind = Kind Then
    Begin
      WinKindFind := K;
      Exit;
    End;
End;

Procedure Invalidate; Forward;
Procedure InvalidatePane; Forward;
Procedure SyncScroll; Forward;
Procedure UpdateTitle; Forward;

Function WinNew(Kind : LongInt; Name : String) : LongInt;
Var I : LongInt;
Begin
  WinNew := -1;
  If WCount >= MaxWin Then Exit;
  I := WCount;
  ZeroB(LongInt(@Wins[I]), SizeOf(TWin));
  Wins[I].Used := True;
  Wins[I].Kind := Kind;
  Wins[I].Name := Name;
  Wins[I].Lines := PLines(NewMem(SizeOf(TLines)));
  If Kind = WK_CHAN Then Wins[I].Nicks := PNicks(NewMem(SizeOf(TNicks)))
  Else Wins[I].Nicks := Nil;
  Wins[I].NSel := -1;
  Wins[I].SelA := -1; Wins[I].SelB := -1;
  Inc(WCount);
  WinMenuDirty := True;
  WinNew := I;
  Invalidate;
End;

Procedure WinClose(I : LongInt);
Var K : LongInt;
Begin
  If (I <= 0) Or (I >= WCount) Then Exit;
  If Wins[I].Lines <> Nil Then Dummy := DosFreeMem(LongInt(Wins[I].Lines));
  If Wins[I].Nicks <> Nil Then Dummy := DosFreeMem(LongInt(Wins[I].Nicks));
  For K := I To WCount - 2 Do Wins[K] := Wins[K + 1];
  Dec(WCount);
  If Cur >= I Then Dec(Cur);
  If Cur < 0 Then Cur := 0;
  If Cur >= WCount Then Cur := WCount - 1;
  WinMenuDirty := True;
  SyncScroll;
  UpdateTitle;
  Invalidate;
End;

{ n-ieme ligne (0 : la plus ancienne) }
Function LineAt(I, N : LongInt) : TLine;
Begin
  LineAt := Wins[I].Lines^[(Wins[I].LHead + N) Mod MaxLines];
End;

Procedure LogLine(I : LongInt; S : String);
Var Nm : String;
Begin
  If Not OptLog Then Exit;
  If (Wins[I].Kind = WK_LIST) Or (Wins[I].Kind = WK_HELP) Then Exit;
  Nm := NetName;
  If Nm = '' Then Nm := CfNet;
  If Wins[I].Kind = WK_STATUS Then AppendFile(LogDir + SafeName(Nm) + '.LOG', S)
  Else AppendFile(LogDir + SafeName(Nm) + '_' + SafeName(Wins[I].Name) + '.LOG', S);
End;

{ ligne brute (drapeaux, texte) ajoutee a la fenetre I }
Procedure PutLine(I, Fl : LongInt; T : String);
Var P : LongInt; S : TLine; Tm : String;
Begin
  If (I < 0) Or (I >= WCount) Or (Wins[I].Lines = Nil) Then Exit;
  Tm := HourMin;
  { octet de drapeaux + $40 : jamais de #0 dans une chaine (OS2PC rend
    les chaines courtes des fonctions en ASCIIZ : un #0 la couperait) }
  S := ' ' + Tm + Copy(T, 1, 249);
  S[1] := Chr(Fl Or $40);
  If Wins[I].LCount < MaxLines Then
  Begin
    P := (Wins[I].LHead + Wins[I].LCount) Mod MaxLines;
    Inc(Wins[I].LCount);
  End
  Else
  Begin
    P := Wins[I].LHead;
    Wins[I].LHead := (Wins[I].LHead + 1) Mod MaxLines;
    If Wins[I].SelA >= 0 Then
    Begin
      Dec(Wins[I].SelA); Dec(Wins[I].SelB);
      If Wins[I].SelB < 0 Then
      Begin
        Wins[I].SelA := -1; Wins[I].SelB := -1;
      End
      Else If Wins[I].SelA < 0 Then Wins[I].SelA := 0;
    End;
  End;
  Wins[I].Lines^[P] := S;
  { vue remontee : elle reste sur les memes lignes }
  If Wins[I].Scroll > 0 Then Wins[I].Scroll := MinI(Wins[I].Scroll + 1, Wins[I].LCount - 1);
  If (Fl And LF_CONT) = 0 Then LogLine(I, '[' + Tm + '] ' + StripCodes(T))
  Else LogLine(I, '        ' + StripCodes(T));
  If I = Cur Then
  Begin
    InvalidatePane;
    SyncScroll;
  End;
End;

{ activite d'une fenetre qui n'est pas affichee }
Procedure SetAct(I, A : LongInt);
Begin
  If (I < 0) Or (I >= WCount) Or (I = Cur) Then Exit;
  If A > Wins[I].Act Then
  Begin
    Wins[I].Act := A;
    Invalidate;
  End;
End;

{ message : en-tete (pseudo...) puis texte (B1 + B2 : un message d'IRC
  peut depasser 255 caracteres) ; les lignes trop longues continuent
  sur des lignes de suite }
Procedure AddMsg(I, Fl, Act : LongInt; Head, B1, B2 : String);
Var L : String; K, J, Part : LongInt; C : Char; Src : String;
Begin
  If (I < 0) Or (I >= WCount) Then I := 0;
  L := Head;
  For Part := 1 To 2 Do
  Begin
    If Part = 1 Then Src := B1 Else Src := B2;
    For K := 1 To Length(Src) Do
    Begin
      C := Src[K];
      If Length(L) >= 248 Then
      Begin
        { coupure au dernier espace s'il est proche }
        J := Length(L);
        While (J > 200) And (L[J] <> ' ') Do Dec(J);
        If J > 200 Then
        Begin
          PutLine(I, Fl, Copy(L, 1, J));
          L := Copy(L, J + 1, 255);
        End
        Else
        Begin
          PutLine(I, Fl, L);
          L := '';
        End;
        Fl := Fl Or LF_CONT;
      End;
      L := L + C;
    End;
  End;
  PutLine(I, Fl, L);
  SetAct(I, Act);
End;

{ texte d'information (couleur Clr de mIRC) }
Procedure Info(I, Clr : LongInt; S : String);
Begin
  If Clr >= 0 Then AddMsg(I, 0, 1, CK + Two(Clr), S, '')
  Else AddMsg(I, 0, 1, '', S, '');
End;

Procedure InfoAct(I, Clr, Act : LongInt; S : String);
Begin
  AddMsg(I, 0, Act, CK + Two(Clr), S, '');
End;

{ fenetre active ou etat du serveur }
Function ActiveWin : LongInt;
Begin
  ActiveWin := Cur;
  If (Cur < 0) Or (Cur >= WCount) Then ActiveWin := 0;
End;

{ couleur d'un pseudo (somme des lettres) }
Function NickClr(N : String) : LongInt;
Const Pal : Array[0..9] Of Byte = (2, 3, 5, 6, 10, 12, 13, 4, 7, 14);
Var K, H : LongInt;
Begin
  H := 0;
  N := IrcLow(N);
  For K := 1 To Length(N) Do H := (H * 31 + Ord(N[K])) And $FFFF;
  NickClr := Pal[H Mod 10];
End;

Function NickC(N : String) : String;
Begin
  NickC := CK + Two(NickClr(N)) + N + CK;
End;

{ ---- liste des utilisateurs d'un canal ---- }

Function PfRank(Pf : String) : LongInt;
Var K : LongInt;
Begin
  PfRank := Length(PrefChars) + 1;
  If Pf = '' Then Exit;
  K := Pos(Pf[1], PrefChars);
  If K > 0 Then PfRank := K;
End;

{ prefixes remis dans l'ordre de PREFIX }
Function PfNorm(Pf : String) : String;
Var K : LongInt; R : String;
Begin
  R := '';
  For K := 1 To Length(PrefChars) Do
    If Pos(PrefChars[K], Pf) > 0 Then R := R + PrefChars[K];
  PfNorm := R;
End;

Function NickLess(Var A, B : TNickE) : Boolean;
Var Ra, Rb : LongInt;
Begin
  Ra := PfRank(A.Pf); Rb := PfRank(B.Pf);
  If Ra <> Rb Then NickLess := Ra < Rb
  Else NickLess := IrcLow(A.Nk) < IrcLow(B.Nk);
End;

Function NickFind(I : LongInt; N : String) : LongInt;
Var K : LongInt;
Begin
  NickFind := -1;
  If (I < 0) Or (Wins[I].Nicks = Nil) Then Exit;
  For K := 0 To Wins[I].NCount - 1 Do
    If SameName(Wins[I].Nicks^[K].Nk, N) Then
    Begin
      NickFind := K;
      Exit;
    End;
End;

Procedure NickDel(I : LongInt; N : String);
Var K, J : LongInt;
Begin
  K := NickFind(I, N);
  If K < 0 Then Exit;
  For J := K To Wins[I].NCount - 2 Do Wins[I].Nicks^[J] := Wins[I].Nicks^[J + 1];
  Dec(Wins[I].NCount);
  If Wins[I].NSel = K Then Wins[I].NSel := -1
  Else If Wins[I].NSel > K Then Dec(Wins[I].NSel);
End;

Procedure NickPut(I : LongInt; Var E : TNickE);
Var K, J, Sel : LongInt; SelN : String;
Begin
  If (I < 0) Or (Wins[I].Nicks = Nil) Then Exit;
  SelN := '';
  If Wins[I].NSel >= 0 Then SelN := Wins[I].Nicks^[Wins[I].NSel].Nk;
  NickDel(I, E.Nk);
  If Wins[I].NCount >= MaxNicks Then Exit;
  K := 0;
  While (K < Wins[I].NCount) And Not NickLess(E, Wins[I].Nicks^[K]) Do Inc(K);
  For J := Wins[I].NCount DownTo K + 1 Do Wins[I].Nicks^[J] := Wins[I].Nicks^[J - 1];
  Wins[I].Nicks^[K] := E;
  Inc(Wins[I].NCount);
  Sel := -1;
  If SelN <> '' Then Sel := NickFind(I, SelN);
  Wins[I].NSel := Sel;
End;

Procedure NickAdd(I : LongInt; Pf, N, Hs : String);
Var E : TNickE; K : LongInt;
Begin
  K := NickFind(I, N);
  E.Aw := False;
  If (K >= 0) And (Hs = '') Then Hs := Wins[I].Nicks^[K].Hs;
  If K >= 0 Then E.Aw := Wins[I].Nicks^[K].Aw;
  E.Pf := PfNorm(Pf); E.Nk := N; E.Hs := Hs;
  NickPut(I, E);
End;

{ +o / -o ... sur un pseudo }
Procedure NickMode(I : LongInt; N : String; Add : Boolean; Ch : Char);
Var K, P : LongInt; E : TNickE;
Begin
  K := NickFind(I, N);
  If K < 0 Then Exit;
  E := Wins[I].Nicks^[K];
  P := Pos(Ch, E.Pf);
  If Add And (P = 0) Then E.Pf := PfNorm(E.Pf + Ch)
  Else If Not Add And (P > 0) Then Delete(E.Pf, P, 1);
  NickPut(I, E);
End;

Function NickPf(I : LongInt; N : String) : String;
Var K : LongInt;
Begin
  NickPf := '';
  K := NickFind(I, N);
  If K >= 0 Then NickPf := Copy(Wins[I].Nicks^[K].Pf, 1, 1);
End;

{ suis-je operateur du canal ? (@, & ou ~) }
Function IAmOp(I : LongInt) : Boolean;
Var P : String;
Begin
  P := NickPf(I, MyNick);
  IAmOp := (P = '@') Or (P = '&') Or (P = '~') Or (P = '%');
End;

Function Ignored(Nick, Host : String) : Boolean;
Var K : LongInt;
Begin
  Ignored := False;
  For K := 0 To IgnN - 1 Do
    If WildMatch(IgnMask[K], Nick) Or WildMatch(IgnMask[K], Nick + '!' + Host) Then
    Begin
      Ignored := True;
      Exit;
    End;
End;

{ ==================================================================== }
{ Dessin (GPI en couleurs RVB ; Y : haut de la zone, vers le bas)       }
{ ==================================================================== }

Const
  { les 16 couleurs de mIRC sont exactement celles de l'ecran VGA }
  IrcRgb : Array[0..15] Of LongInt = (
    $FFFFFF, $000000, $000080, $008000, $FF0000, $800000, $800080, $808000,
    $FFFF00, $00FF00, $008080, $00FFFF, $0000FF, $FF00FF, $808080, $C0C0C0);
  NickW = 136; StH = 20; InH = 26; SwH = 22; TpH = 20;
  TbBtns = 11;
  { barre d'outils : commandes (0 : separateur) }
  TbCmd : Array[0..TbBtns - 1] Of LongInt = (
    CM_CONNECT, CM_DISCONNECT, 0, CM_JOIN, CM_PART, CM_LIST, 0, CM_QUERY, CM_U_WHOIS, CM_PREFS, CM_HELPCMD);

Var
  PaintH, CW, CH, TbH, PT, PB, MX2, NX, TxX, TxW : LongInt;
  NickOn : Boolean;
  TbDown, TbHot : LongInt;
  { lignes visibles de la zone des messages (pour la souris) }
  VisN : LongInt;
  VisLine, VisStart, VisLen, VisY, VisX : Array[0..99] Of LongInt;
  { cellules d'une ligne : caractere + attributs (texte 0..4, fond 8..12,
    gras 16, souligne 17) }
  CCh : Array[0..599] Of Char;
  CAt : Array[0..599] Of LongInt;
  CNum, CInd : LongInt;
  RowS, RowL : Array[0..63] Of LongInt;
  RowN : LongInt;
  Hint : String;

Procedure Bar(Hps, X1, Y1, X2, Y2, C : LongInt);
Var P : Array[0..1] Of LongInt;
Begin
  If (X2 <= X1) Or (Y2 <= Y1) Then Exit;
  Dummy := GpiSetColor(Hps, C);
  P[0] := X1; P[1] := PaintH - Y2;
  Dummy := GpiMove(Hps, LongInt(@P[0]));
  P[0] := X2 - 1; P[1] := PaintH - Y1 - 1;
  Dummy := GpiBox(Hps, 3, LongInt(@P[0]), 0, 0);
End;

Procedure Line(Hps, X1, Y1, X2, Y2, C : LongInt);
Var P : Array[0..1] Of LongInt;
Begin
  Dummy := GpiSetColor(Hps, C);
  P[0] := X1; P[1] := PaintH - 1 - Y1;
  Dummy := GpiMove(Hps, LongInt(@P[0]));
  P[0] := X2; P[1] := PaintH - 1 - Y2;
  Dummy := GpiLine(Hps, LongInt(@P[0]));
End;

{ cadre en relief (Up) ou en creux }
Procedure Bevel(Hps, X1, Y1, X2, Y2 : LongInt; Up : Boolean);
Var A, B : LongInt;
Begin
  If Up Then
  Begin
    A := ClrHi; B := ClrShadow;
  End
  Else
  Begin
    A := ClrShadow; B := ClrHi;
  End;
  Line(Hps, X1, Y1, X2 - 1, Y1, A);
  Line(Hps, X1, Y1, X1, Y2 - 1, A);
  Line(Hps, X1, Y2 - 1, X2 - 1, Y2 - 1, B);
  Line(Hps, X2 - 1, Y1, X2 - 1, Y2 - 1, B);
End;

Procedure Txt(Hps, X, Y : LongInt; S : String; C : LongInt);
Var P : Array[0..1] Of LongInt;
Begin
  If S = '' Then Exit;
  PutZ(LongInt(@TxtBuf), S);
  Dummy := GpiSetColor(Hps, C);
  P[0] := X; P[1] := PaintH - Y - 12;
  Dummy := GpiCharStringAt(Hps, LongInt(@P[0]), Length(S), LongInt(@TxtBuf));
End;

{ texte coupe a W points (...) }
Function Fit(S : String; W : LongInt) : String;
Var N : LongInt;
Begin
  N := W Div ChW;
  If N < 1 Then N := 1;
  If Length(S) > N Then
  Begin
    If N > 3 Then S := Copy(S, 1, N - 2) + '..' Else S := Copy(S, 1, N);
  End;
  Fit := S;
End;

{ ---- cellules d'une ligne de texte ---- }

Procedure AddCell(C : Char; A : LongInt);
Begin
  If CNum < 600 Then
  Begin
    CCh[CNum] := C; CAt[CNum] := A;
    Inc(CNum);
  End;
End;

{ texte avec codes de mIRC -> cellules (couleur par defaut DefFg) }
Procedure CodesToCells(S : String; DefFg : LongInt);
Var K, D, Fg, Bg, V, T : LongInt; Bold, Und, Rev : Boolean;

  Function Attr : LongInt;
  Var A, F, B : LongInt;
  Begin
    F := Fg; B := Bg;
    If Rev Then
    Begin
      F := Bg; B := Fg;
      If F = 16 Then F := 0;
      If B = 16 Then B := 1;
    End;
    A := F Or (B Shl 8);
    If Bold Then A := A Or $10000;
    If Und Then A := A Or $20000;
    Attr := A;
  End;

Begin
  Fg := DefFg; Bg := 16; Bold := False; Und := False; Rev := False;
  K := 1;
  While K <= Length(S) Do
  Begin
    Case S[K] Of
      #1 : CInd := CNum;
      #2 : Bold := Not Bold;
      #15 :
        Begin
          Fg := DefFg; Bg := 16; Bold := False; Und := False; Rev := False;
        End;
      #22 : Rev := Not Rev;
      #31 : Und := Not Und;
      #3 :
        Begin
          V := -1; D := 0;
          While (K < Length(S)) And (D < 2) And (S[K + 1] In ['0'..'9']) Do
          Begin
            If V < 0 Then V := 0;
            V := V * 10 + Ord(S[K + 1]) - 48;
            Inc(K); Inc(D);
          End;
          If V < 0 Then
          Begin
            Fg := DefFg; Bg := 16;
          End
          Else
          Begin
            If OptColors And (V < 16) Then Fg := V;
            If (K + 1 < Length(S)) And (S[K + 1] = ',') And (S[K + 2] In ['0'..'9']) Then
            Begin
              Inc(K);
              T := 0; D := 0;
              While (K < Length(S)) And (D < 2) And (S[K + 1] In ['0'..'9']) Do
              Begin
                T := T * 10 + Ord(S[K + 1]) - 48;
                Inc(K); Inc(D);
              End;
              If OptColors And (T < 16) Then Bg := T;
            End;
          End;
        End;
    Else
      If Ord(S[K]) >= 32 Then AddCell(S[K], Attr)
      Else If S[K] = #9 Then AddCell(' ', Attr);
    End;
    Inc(K);
  End;
End;

{ ligne stockee -> cellules (horodatage, retrait) }
Procedure LineCells(Const L : TLine);
Var Fl, K, Fg : LongInt;
Begin
  CNum := 0; CInd := -1;
  If Length(L) < 6 Then Exit;
  Fl := Ord(L[1]);
  If OptStamps And ((Fl And LF_NOTIME) = 0) Then
  Begin
    If (Fl And LF_CONT) = 0 Then
    Begin
      AddCell('[', 14);
      For K := 2 To 6 Do AddCell(L[K], 14);
      AddCell(']', 14); AddCell(' ', 14);
    End
    Else
      For K := 1 To 8 Do AddCell(' ', 1);
  End;
  If (Fl And LF_CONT) <> 0 Then
  Begin
    AddCell(' ', 1); AddCell(' ', 1);
  End;
  Fg := 1;
  If (Fl And LF_HILITE) <> 0 Then Fg := 4;
  K := CNum;
  CodesToCells(Copy(L, 7, 255), Fg);
  If CInd < 0 Then CInd := K + 2;
End;

{ coupure des cellules en rangees de Cols colonnes }
Procedure WrapRows(Cols : LongInt);
Var P, Av, B, Ind : LongInt; First : Boolean;
Begin
  RowN := 0;
  If Cols < 4 Then Cols := 4;
  Ind := CInd;
  If Ind > Cols Div 2 Then Ind := Cols Div 2;
  If Ind < 0 Then Ind := 0;
  P := 0; First := True;
  If CNum = 0 Then
  Begin
    RowS[0] := 0; RowL[0] := 0; RowN := 1;
    Exit;
  End;
  While (P < CNum) And (RowN < 64) Do
  Begin
    If First Then Av := Cols Else Av := Cols - Ind;
    If CNum - P <= Av Then
    Begin
      RowS[RowN] := P; RowL[RowN] := CNum - P; Inc(RowN);
      P := CNum;
    End
    Else
    Begin
      B := P + Av;
      While (B > P + Av Div 3) And (CCh[B] <> ' ') Do Dec(B);
      If B > P + Av Div 3 Then
      Begin
        RowS[RowN] := P; RowL[RowN] := B - P; Inc(RowN);
        P := B + 1;
      End
      Else
      Begin
        RowS[RowN] := P; RowL[RowN] := Av; Inc(RowN);
        P := P + Av;
      End;
    End;
    First := False;
  End;
End;

{ une rangee de cellules en X, Y (Sel : ligne choisie a la souris) }
Procedure DrawCells(Hps, X, Y, S, N : LongInt; Sel : Boolean; DefBg : LongInt);
Var K, J, A, Fg, Bg : LongInt; T : String;
Begin
  K := S;
  While K < S + N Do
  Begin
    A := CAt[K];
    J := K;
    T := '';
    While (J < S + N) And (CAt[J] = A) And (Length(T) < 200) Do
    Begin
      T := T + CCh[J];
      Inc(J);
    End;
    Fg := A And 31; Bg := (A Shr 8) And 31;
    If Fg > 15 Then Fg := 1;
    If Sel Then
    Begin
      Bar(Hps, X, Y, X + Length(T) * ChW, Y + ChH, ClrNavy);
      Fg := 0;
    End
    Else If Bg <= 15 Then Bar(Hps, X, Y, X + Length(T) * ChW, Y + ChH, IrcRgb[Bg]);
    Txt(Hps, X, Y, T, IrcRgb[Fg]);
    If (A And $10000) <> 0 Then Txt(Hps, X + 1, Y, T, IrcRgb[Fg]);
    If (A And $20000) <> 0 Then Line(Hps, X, Y + 14, X + Length(T) * ChW - 1, Y + 14, IrcRgb[Fg]);
    X := X + Length(T) * ChW;
    K := J;
  End;
End;

{ ---- disposition ---- }

Procedure Layout;
Var Rc : Array[0..3] Of LongInt;
Begin
  Rc[2] := 0; Rc[3] := 0;
  Dummy := WinQueryWindowRect(MainWnd, LongInt(@Rc));
  CW := Rc[2]; CH := Rc[3];
  If OptToolbar Then TbH := 30 Else TbH := 0;
  PT := TbH + SwH + TpH + 4;
  PB := CH - StH - InH - 2;
  If PB < PT + ChH Then PB := PT + ChH;
  NickOn := OptNickList And (Cur >= 0) And (Cur < WCount) And (Wins[Cur].Kind = WK_CHAN) And (CW > 360);
  If NickOn Then
  Begin
    NX := CW - NickW;
    MX2 := NX - 3;
  End
  Else
  Begin
    NX := CW;
    MX2 := CW - 2;
  End;
  TxX := 6; TxW := MX2 - SbW - 2 - TxX - 2;
  { coordonnees de PM (origine en bas a gauche) }
  Dummy := WinSetWindowPos(MsgSb, HWND_TOP, MX2 - SbW - 1, CH - PB + 1, SbW, PB - PT - 2,
                           SWP_MOVE Or SWP_SIZE Or SWP_SHOW);
  If NickOn Then
    Dummy := WinSetWindowPos(NickSb, HWND_TOP, CW - SbW - 3, CH - PB + 1, SbW, PB - PT - 2 - ChH - 2,
                             SWP_MOVE Or SWP_SIZE Or SWP_SHOW)
  Else
    Dummy := WinSetWindowPos(NickSb, HWND_TOP, 0, 0, 0, 0, SWP_HIDE);
  Dummy := WinSetWindowPos(Inp, HWND_TOP, 4, StH + 2, CW - 8, InH - 4, SWP_MOVE Or SWP_SIZE Or SWP_SHOW);
End;

Function PaneRows : LongInt;
Begin
  PaneRows := MaxI(1, (PB - PT - 4) Div ChH);
End;

Function NickRows : LongInt;
Begin
  NickRows := MaxI(1, (PB - PT - 4 - ChH - 2) Div ChH);
End;

Procedure InvalidatePane;
Var Rc : Array[0..3] Of LongInt;
Begin
  If MainWnd = 0 Then Exit;
  { RECTL : gauche, bas, droite, haut (exclus) }
  Rc[0] := 0; Rc[1] := CH - PB; Rc[2] := MX2 - SbW - 1; Rc[3] := CH - PT;
  Dummy := WinInvalidateRect(MainWnd, LongInt(@Rc), 0);
End;

Procedure InvalidateNicks;
Var Rc : Array[0..3] Of LongInt;
Begin
  If (MainWnd = 0) Or Not NickOn Then Exit;
  Rc[0] := NX; Rc[1] := CH - PB; Rc[2] := CW; Rc[3] := CH - PT;
  Dummy := WinInvalidateRect(MainWnd, LongInt(@Rc), 0);
End;

Procedure InvalidateStatus;
Var Rc : Array[0..3] Of LongInt;
Begin
  If MainWnd = 0 Then Exit;
  Rc[0] := 0; Rc[1] := 0; Rc[2] := CW; Rc[3] := StH;
  Dummy := WinInvalidateRect(MainWnd, LongInt(@Rc), 0);
End;

Procedure Invalidate;
Begin
  If MainWnd <> 0 Then Dummy := WinInvalidateRect(MainWnd, 0, 0);
End;

{ remontee maximale : la plus ancienne ligne reste en haut de la zone (au
  dela, la zone se viderait par le haut) ; compte les rangees apres retour a
  la ligne des plus anciennes lignes jusqu'a remplir la zone }
Function MaxScroll : LongInt;
Var K, Rows, Avail, Cols : LongInt; L : TLine;
Begin
  MaxScroll := 0;
  If (Cur < 0) Or (Cur >= WCount) Then Exit;
  Cols := TxW Div ChW;
  If Cols < 8 Then Exit;
  Avail := (PB - PT - 3) Div ChH;
  Rows := 0; K := 0;
  While (K < Wins[Cur].LCount) And (Rows < Avail) Do
  Begin
    L := LineAt(Cur, K);
    LineCells(L);
    WrapRows(Cols);
    Inc(Rows, RowN);
    Inc(K);
  End;
  If Rows >= Avail Then MaxScroll := Wins[Cur].LCount - K;
End;

{ barres de defilement d'apres la fenetre courante }
Procedure SyncScroll;
Var N, V, M : LongInt;
Begin
  If (MainWnd = 0) Or (Cur < 0) Or (Cur >= WCount) Then Exit;
  N := Wins[Cur].LCount;
  V := PaneRows;
  M := MaxScroll;
  If Wins[Cur].Scroll > M Then Wins[Cur].Scroll := M;
  If Wins[Cur].Scroll > N - 1 Then Wins[Cur].Scroll := MaxI(0, N - 1);
  Dummy := WinSendMsg(MsgSb, SBM_SETSCROLLBAR, MaxI(0, N - 1 - Wins[Cur].Scroll), Mk2(MaxI(0, N - 1 - M), MaxI(0, N - 1)));
  Dummy := WinSendMsg(MsgSb, SBM_SETTHUMBSIZE, Mk2(MinI(V, MaxI(1, N)), MaxI(1, N)), 0);
  If NickOn Then
  Begin
    N := Wins[Cur].NCount;
    V := NickRows;
    If Wins[Cur].NTop > MaxI(0, N - V) Then Wins[Cur].NTop := MaxI(0, N - V);
    Dummy := WinSendMsg(NickSb, SBM_SETSCROLLBAR, Wins[Cur].NTop, Mk2(0, MaxI(0, N - V)));
    Dummy := WinSendMsg(NickSb, SBM_SETTHUMBSIZE, Mk2(MinI(V, MaxI(1, N)), MaxI(1, N)), 0);
  End;
End;

{ ---- icones de la barre d'outils (20 x 20) ---- }

Procedure Icon(Hps, Cmd, X, Y : LongInt; En : Boolean);
Var C1, C2, C3, K : LongInt;
Begin
  If En Then
  Begin
    C1 := ClrNavy; C2 := $008000; C3 := $C00000;
  End
  Else
  Begin
    C1 := ClrShadow; C2 := ClrShadow; C3 := ClrShadow;
  End;
  Case Cmd Of
    CM_CONNECT, CM_DISCONNECT :
      Begin
        { serveur (tour) }
        Bar(Hps, X + 2, Y + 2, X + 11, Y + 19, ClrShadow);
        Bar(Hps, X + 3, Y + 3, X + 10, Y + 18, ClrFace);
        Line(Hps, X + 4, Y + 6, X + 9, Y + 6, ClrShadow);
        Line(Hps, X + 4, Y + 9, X + 9, Y + 9, ClrShadow);
        Bar(Hps, X + 4, Y + 14, X + 6, Y + 16, C2);
        If Cmd = CM_CONNECT Then
        Begin
          { fleche verte }
          Bar(Hps, X + 11, Y + 9, X + 17, Y + 12, C2);
          For K := 0 To 4 Do Line(Hps, X + 15 + K, Y + 6 + K, X + 15 + K, Y + 14 - K, C2);
        End
        Else
          For K := 0 To 1 Do
          Begin
            Line(Hps, X + 11 + K, Y + 7, X + 18 + K, Y + 15, C3);
            Line(Hps, X + 11 + K, Y + 15, X + 18 + K, Y + 7, C3);
          End;
      End;
    CM_JOIN, CM_PART :
      Begin
        { # }
        Bar(Hps, X + 4, Y + 3, X + 6, Y + 17, C1);
        Bar(Hps, X + 9, Y + 3, X + 11, Y + 17, C1);
        Bar(Hps, X + 1, Y + 6, X + 14, Y + 8, C1);
        Bar(Hps, X + 1, Y + 12, X + 14, Y + 14, C1);
        If Cmd = CM_JOIN Then
        Begin
          Bar(Hps, X + 13, Y + 12, X + 20, Y + 15, C2);
          Bar(Hps, X + 15, Y + 10, X + 18, Y + 17, C2);
        End
        Else Bar(Hps, X + 13, Y + 12, X + 20, Y + 15, C3);
      End;
    CM_LIST :
      Begin
        Bar(Hps, X + 3, Y + 1, X + 17, Y + 19, ClrShadow);
        Bar(Hps, X + 4, Y + 2, X + 16, Y + 18, ClrWhite);
        For K := 0 To 4 Do
        Begin
          Bar(Hps, X + 6, Y + 4 + K * 3, X + 8, Y + 6 + K * 3, C1);
          Line(Hps, X + 9, Y + 5 + K * 3, X + 14, Y + 5 + K * 3, ClrDark);
        End;
      End;
    CM_QUERY :
      Begin
        Bar(Hps, X + 1, Y + 3, X + 15, Y + 13, ClrDark);
        Bar(Hps, X + 2, Y + 4, X + 14, Y + 12, $FFFF80);
        For K := 0 To 2 Do Line(Hps, X + 4 + K, Y + 13 + K, X + 6, Y + 13 + K, ClrDark);
        Bar(Hps, X + 8, Y + 8, X + 19, Y + 17, ClrDark);
        Bar(Hps, X + 9, Y + 9, X + 18, Y + 16, ClrWhite);
        Line(Hps, X + 4, Y + 7, X + 11, Y + 7, C1);
        Line(Hps, X + 11, Y + 12, X + 16, Y + 12, C1);
      End;
    CM_U_WHOIS :
      Begin
        { personne }
        Bar(Hps, X + 6, Y + 2, X + 13, Y + 9, $E0A060);
        Bar(Hps, X + 6, Y + 2, X + 13, Y + 4, $604020);
        Bar(Hps, X + 3, Y + 10, X + 16, Y + 19, C1);
        Bar(Hps, X + 14, Y + 12, X + 19, Y + 19, ClrWhite);
        Txt(Hps, X + 12, Y + 3, 'i', C3);
      End;
    CM_PREFS :
      Begin
        Bar(Hps, X + 2, Y + 2, X + 18, Y + 18, ClrShadow);
        Bar(Hps, X + 3, Y + 3, X + 17, Y + 17, ClrWhite);
        For K := 0 To 2 Do
        Begin
          Bar(Hps, X + 5, Y + 5 + K * 4, X + 8, Y + 8 + K * 4, ClrDark);
          Bar(Hps, X + 6, Y + 6 + K * 4, X + 7, Y + 7 + K * 4, ClrWhite);
          Line(Hps, X + 10, Y + 6 + K * 4, X + 15, Y + 6 + K * 4, C1);
        End;
        Line(Hps, X + 5, Y + 6, X + 6, Y + 8, C2);
        Line(Hps, X + 6, Y + 8, X + 9, Y + 3, C2);
      End;
    CM_HELPCMD :
      Begin
        Bar(Hps, X + 3, Y + 1, X + 17, Y + 19, C1);
        Txt(Hps, X + 6, Y + 3, '?', $FFFF00);
        Txt(Hps, X + 7, Y + 3, '?', $FFFF00);
      End;
  End;
End;

Function TbEnabled(Cmd : LongInt) : Boolean; Forward;

Function TbX(K : LongInt) : LongInt;
Var I, X : LongInt;
Begin
  X := 4;
  For I := 0 To K - 1 Do
    If TbCmd[I] = 0 Then X := X + 8 Else X := X + 26;
  TbX := X;
End;

Procedure PaintToolbar(Hps : LongInt);
Var K, X : LongInt; Dn : Boolean;
Begin
  Bar(Hps, 0, 0, CW, TbH, ClrFace);
  Line(Hps, 0, TbH - 1, CW - 1, TbH - 1, ClrShadow);
  For K := 0 To TbBtns - 1 Do
  Begin
    X := TbX(K);
    If TbCmd[K] = 0 Then
    Begin
      Line(Hps, X + 3, 4, X + 3, TbH - 5, ClrShadow);
      Line(Hps, X + 4, 4, X + 4, TbH - 5, ClrHi);
    End
    Else
    Begin
      Dn := (TbDown = K) And (TbHot = K);
      Bar(Hps, X, 3, X + 25, 27, ClrFace);
      Bevel(Hps, X, 3, X + 25, 27, Not Dn);
      If Dn Then Icon(Hps, TbCmd[K], X + 3, 6, TbEnabled(TbCmd[K]))
      Else Icon(Hps, TbCmd[K], X + 2, 5, TbEnabled(TbCmd[K]));
    End;
  End;
End;

{ ---- barre des fenetres (onglets) ---- }

Function WinLabel(I : LongInt) : String;
Begin
  Case Wins[I].Kind Of
    WK_STATUS :
      If NetName <> '' Then WinLabel := NetName
      Else If ServerName <> '' Then WinLabel := ServerName
      Else WinLabel := #130'tat';
    WK_LIST : WinLabel := 'Liste des canaux';
    WK_HELP : WinLabel := 'Aide';
  Else
    WinLabel := Wins[I].Name;
  End;
End;

Var
  TabX1, TabX2 : Array[0..MaxWin - 1] Of LongInt;

Procedure PaintSwitch(Hps : LongInt);
Var K, X, W, Tot, Y, C, Av : LongInt; S : String;
Begin
  Y := TbH;
  Bar(Hps, 0, Y, CW, Y + SwH, ClrFace);
  Tot := 0;
  For K := 0 To WCount - 1 Do Tot := Tot + MinI(Length(WinLabel(K)) * ChW + 18, 150);
  Av := CW - 8;
  X := 4;
  For K := 0 To WCount - 1 Do
  Begin
    W := MinI(Length(WinLabel(K)) * ChW + 18, 150);
    If (Tot > Av) And (WCount > 0) Then W := MaxI(28, MinI(W, Av Div WCount));
    TabX1[K] := X; TabX2[K] := X + W - 2;
    If K = Cur Then
    Begin
      Bar(Hps, X, Y + 2, X + W - 2, Y + SwH - 1, ClrWhite);
      Bevel(Hps, X, Y + 2, X + W - 2, Y + SwH - 1, False);
    End
    Else Bevel(Hps, X, Y + 2, X + W - 2, Y + SwH - 1, True);
    C := ClrDark;
    Case Wins[K].Act Of
      1 : C := ClrMaroon;
      2 : C := ClrRed;
      3 : C := ClrBlue;
    End;
    If (Wins[K].Kind = WK_CHAN) And Not Wins[K].Joined Then C := ClrShadow;
    S := Fit(WinLabel(K), W - 12);
    Txt(Hps, X + 6, Y + 4, S, C);
    If Wins[K].Act = 3 Then Txt(Hps, X + 7, Y + 4, S, C);
    X := X + W;
  End;
End;

{ ---- ligne du sujet ---- }

Procedure PaintTopic(Hps : LongInt);
Var Y, Cols, K, Fg : LongInt; S, M : String;
Begin
  Y := TbH + SwH;
  Bar(Hps, 0, Y, CW, Y + TpH + 4, ClrFace);
  Bar(Hps, 3, Y + 1, CW - 3, Y + TpH + 1, ClrWhite);
  Bevel(Hps, 2, Y, CW - 2, Y + TpH + 2, False);
  If (Cur < 0) Or (Cur >= WCount) Then Exit;
  S := ''; M := '';
  Case Wins[Cur].Kind Of
    WK_CHAN :
      Begin
        S := Wins[Cur].Topic;
        If S = '' Then S := CK + '14(pas de sujet)';
        M := Wins[Cur].Modes;
      End;
    WK_QUERY :
      Begin
        S := CB + 'Conversation priv'#130'e' + CB + ' avec ' + Wins[Cur].Name;
        If Wins[Cur].Topic <> '' Then S := S + ' (' + Wins[Cur].Topic + ')';
      End;
    WK_STATUS :
      If NetPhase = 4 Then S := CB + 'Serveur : ' + CB + ServerName + '   ' + CB + 'R'#130'seau : ' + CB + NetName
      Else S := CK + '14(non connect'#130')';
    WK_LIST : S := 'Double-cliquez sur un canal pour le rejoindre.';
    WK_HELP : S := 'Commandes du Client IRC et touches du clavier.';
  End;
  Cols := (CW - 16) Div ChW - Length(M) - 2;
  CNum := 0;
  Fg := 1;
  CodesToCells(S, Fg);
  If CNum > Cols Then CNum := MaxI(0, Cols);
  DrawCells(Hps, 8, Y + 3, 0, CNum, False, 16);
  If M <> '' Then Txt(Hps, CW - 8 - Length(M) * ChW, Y + 3, M, ClrNavy);
  K := 0;
End;

{ ---- zone des messages ---- }

Procedure PaintPane(Hps : LongInt);
Var Y, N, R, Cols : LongInt; Sel : Boolean; L : TLine; X : LongInt;
Begin
  Bar(Hps, 2, PT, MX2 - SbW - 1, PB, ClrWhite);
  Bevel(Hps, 1, PT - 1, MX2, PB + 1, False);
  VisN := 0;
  If (Cur < 0) Or (Cur >= WCount) Then Exit;
  Cols := TxW Div ChW;
  Y := PB - 2;
  N := Wins[Cur].LCount - 1 - Wins[Cur].Scroll;
  While (N >= 0) And (Y > PT) Do
  Begin
    L := LineAt(Cur, N);
    LineCells(L);
    WrapRows(Cols);
    Sel := (Wins[Cur].SelA >= 0) And (N >= Wins[Cur].SelA) And (N <= Wins[Cur].SelB);
    For R := RowN - 1 DownTo 0 Do
    Begin
      Y := Y - ChH;
      If Y < PT + 1 Then Break;
      If R = 0 Then X := TxX Else X := TxX + MinI(CInd, Cols Div 2) * ChW;
      If Sel Then Bar(Hps, 2, Y, MX2 - SbW - 1, Y + ChH, ClrNavy);
      DrawCells(Hps, X, Y, RowS[R], RowL[R], Sel, 16);
      If VisN < 100 Then
      Begin
        VisLine[VisN] := N; VisStart[VisN] := RowS[R]; VisLen[VisN] := RowL[R];
        VisY[VisN] := Y; VisX[VisN] := X;
        Inc(VisN);
      End;
    End;
    Dec(N);
  End;
  If Wins[Cur].Scroll > 0 Then
  Begin
    Bar(Hps, MX2 - SbW - 150, PB - 18, MX2 - SbW - 2, PB - 1, $FFFF80);
    Txt(Hps, MX2 - SbW - 146, PB - 18, 'Suite en bas ' + #25, ClrNavy);
  End;
End;

{ ---- liste des utilisateurs ---- }

Procedure PaintNicks(Hps : LongInt);
Var K, Y, Nr, C, X2, NOp : LongInt; E : TNickE; S : String;
Begin
  If Not NickOn Then Exit;
  X2 := CW - SbW - 4;
  Bar(Hps, NX, PT - 1, CW, PB + 1, ClrFace);
  Bar(Hps, NX + 1, PT, X2, PB, ClrWhite);
  Bevel(Hps, NX, PT - 1, CW - 2, PB + 1, False);
  NOp := 0;
  For K := 0 To Wins[Cur].NCount - 1 Do
    If PfRank(Wins[Cur].Nicks^[K].Pf) <= Pos('@', PrefChars) Then Inc(NOp);
  Bar(Hps, NX + 1, PT, CW - 3, PT + ChH + 2, ClrFace);
  Line(Hps, NX + 1, PT + ChH + 2, CW - 3, PT + ChH + 2, ClrShadow);
  S := IStr(Wins[Cur].NCount) + ' util.';
  If NOp > 0 Then S := S + ', ' + IStr(NOp) + ' op';
  Txt(Hps, NX + 4, PT + 1, Fit(S, CW - NX - 8), ClrDark);
  Nr := NickRows;
  Y := PT + ChH + 4;
  For K := Wins[Cur].NTop To MinI(Wins[Cur].NCount - 1, Wins[Cur].NTop + Nr - 1) Do
  Begin
    E := Wins[Cur].Nicks^[K];
    If K = Wins[Cur].NSel Then Bar(Hps, NX + 1, Y, X2, Y + ChH, ClrNavy);
    S := Copy(E.Pf, 1, 1);
    C := ClrDark;
    If S = '~' Then C := $800080
    Else If S = '&' Then C := ClrRed
    Else If S = '@' Then C := ClrGreen
    Else If S = '%' Then C := $808000
    Else If S = '+' Then C := ClrBlue;
    If K = Wins[Cur].NSel Then C := ClrWhite;
    If S <> '' Then Txt(Hps, NX + 4, Y, S, C);
    If K = Wins[Cur].NSel Then C := ClrWhite
    Else If E.Aw Then C := ClrShadow
    Else C := ClrDark;
    Txt(Hps, NX + 4 + ChW + 2, Y, Fit(E.Nk, X2 - NX - ChW - 8), C);
    Y := Y + ChH;
  End;
End;

{ ---- barre d'etat ---- }

Function TlsName : String;
Begin
  Case (NetTlsVer Shr 16) And $FFFF Of
    $0304 : TlsName := 'TLS 1.3';
    $0303 : TlsName := 'TLS 1.2';
  Else
    TlsName := 'TLS';
  End;
End;

Procedure Panel(Hps, X1, X2 : LongInt; S : String; C : LongInt);
Var Y : LongInt;
Begin
  If X2 <= X1 + 8 Then Exit;
  Y := CH - StH;
  Bevel(Hps, X1, Y + 2, X2, CH - 1, False);
  Txt(Hps, X1 + 4, Y + 3, Fit(S, X2 - X1 - 8), C);
End;

Procedure PaintStatus(Hps : LongInt);
Var Y, X1, X2, X3 : LongInt; S : String;
Begin
  Y := CH - StH;
  Bar(Hps, 0, Y - InH, CW, CH, ClrFace);
  Line(Hps, 0, Y, CW - 1, Y, ClrHi);
  If Hint <> '' Then
  Begin
    Panel(Hps, 2, CW - 2, Hint, ClrDark);
    Exit;
  End;
  X1 := CW * 30 Div 100; X2 := CW * 68 Div 100; X3 := CW * 82 Div 100;
  If MyNick <> '' Then
  Begin
    S := MyNick;
    If MyModes <> '' Then S := S + ' (+' + MyModes + ')';
    If AwayMsg <> '' Then S := S + ' [absent]';
  End
  Else S := CfNick;
  Panel(Hps, 2, X1, S, ClrDark);
  Case NetPhase Of
    0 :
      If ReconnAt <> 0 Then S := 'Reconnexion dans ' + IStr(MaxI(0, (ReconnAt - MsCount) Div 1000)) + ' s'
      Else S := 'Non connect'#130;
    1 : S := 'R'#130'solution de ' + CfHost + '...';
    2 : S := 'Connexion '#133' ' + CfHost + '...';
    3 : S := 'N'#130'gociation TLS...';
    4 :
      Begin
        If ServerName <> '' Then S := ServerName Else S := CfHost;
        S := S + ':' + IStr(CfPort);
        If CfTls Then S := S + ' (' + TlsName + ')';
        If Not Registered Then S := S + ' - enregistrement...';
      End;
  End;
  Panel(Hps, X1, X2, S, ClrDark);
  If (NetPhase = 4) And (LagMs >= 0) Then
    S := 'Latence ' + IStr(LagMs Div 1000) + ',' + Two((LagMs Mod 1000) Div 10) + ' s'
  Else S := 'Latence -';
  Panel(Hps, X2, X3, S, ClrDark);
  S := '';
  If (Cur >= 0) And (Cur < WCount) Then
    Case Wins[Cur].Kind Of
      WK_CHAN : S := IStr(Wins[Cur].NCount) + ' utilisateurs';
      WK_QUERY : S := 'Priv'#130;
      WK_LIST : S := IStr(Wins[Cur].LCount) + ' canaux';
    End;
  Panel(Hps, X3, CW - 2, S, ClrDark);
End;

Procedure PaintAll(H : LongInt);
Var Hps, Top, Bot : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  Rc[0] := 0; Rc[1] := 0; Rc[2] := CW; Rc[3] := CH;
  Hps := WinBeginPaint(H, 0, LongInt(@Rc));
  If Hps = 0 Then Exit;
  PaintH := CH;
  Dummy := GpiCreateLogColorTable(Hps, 0, 3, 0, 0, 0);
  { zone a refaire, en coordonnees vers le bas }
  Top := CH - Rc[3]; Bot := CH - Rc[1];
  If (Top < TbH) And OptToolbar Then PaintToolbar(Hps);
  If (Top < PT) And (Bot > TbH) Then
  Begin
    PaintSwitch(Hps);
    PaintTopic(Hps);
  End;
  If (Bot > PT - 1) And (Top < PB + 1) Then
  Begin
    If Rc[0] < MX2 + 1 Then PaintPane(Hps);
    If (Rc[2] > NX) And NickOn Then PaintNicks(Hps);
    If (Rc[2] > MX2) And (Rc[0] < NX + 1) Then Bar(Hps, MX2, PT - 1, NX, PB + 1, ClrFace);
  End;
  If Bot > PB Then
  Begin
    Bar(Hps, 0, PB + 1, CW, CH - StH - InH, ClrFace);
    PaintStatus(Hps);
  End;
  Dummy := WinEndPaint(Hps);
End;

{ ==================================================================== }
{ Protocole IRC                                                         }
{ ==================================================================== }

Var
  PTags, PSrc, PNick, PUser, PHost, PCmd, PX : String;
  PPar : Array[0..14] Of String;
  PN : LongInt;
  PTrail : Boolean;                    { le dernier parametre suivait ':' }
  CapLs, ChanModesA, ChanModesB, ChanModesC : String;
  NickDirty : Boolean;
  ListUsers : Array[0..MaxLines - 1] Of LongInt;
  ListWin : LongInt;
  Acc : Array[0..4095] Of Byte;
  AccLen : LongInt;
  WorkBuf, DecBuf : LongInt;

Procedure SetCur(I : LongInt); Forward;
Procedure RebuildWinMenu; Forward;
Procedure UpdateMenus; Forward;

{ ligne decodee (page 850, A, N) -> PTags, PSrc, PCmd, PPar }
Procedure ParseLine(A, N : LongInt);
Var I, K : LongInt; C : Char; S : String;

  Function Ch(J : LongInt) : Char;
  Begin
    Ch := Chr(PByt(A + J)^);
  End;

Begin
  PTags := ''; PSrc := ''; PNick := ''; PUser := ''; PHost := ''; PCmd := ''; PX := '';
  PN := 0; PTrail := False;
  I := 0;
  If (I < N) And (Ch(I) = '@') Then
  Begin
    While (I < N) And (Ch(I) <> ' ') Do
    Begin
      If Length(PTags) < 255 Then PTags := PTags + Ch(I);
      Inc(I);
    End;
  End;
  While (I < N) And (Ch(I) = ' ') Do Inc(I);
  If (I < N) And (Ch(I) = ':') Then
  Begin
    Inc(I);
    While (I < N) And (Ch(I) <> ' ') Do
    Begin
      If Length(PSrc) < 255 Then PSrc := PSrc + Ch(I);
      Inc(I);
    End;
  End;
  While (I < N) And (Ch(I) = ' ') Do Inc(I);
  While (I < N) And (Ch(I) <> ' ') Do
  Begin
    If Length(PCmd) < 32 Then PCmd := PCmd + UpCase(Ch(I));
    Inc(I);
  End;
  While (I < N) And (PN < 15) Do
  Begin
    While (I < N) And (Ch(I) = ' ') Do Inc(I);
    If I >= N Then Break;
    S := '';
    If (Ch(I) = ':') Or (PN = 14) Then
    Begin
      If Ch(I) = ':' Then Inc(I);
      PTrail := True;
      While (I < N) And (Length(S) < 255) Do
      Begin
        S := S + Ch(I);
        Inc(I);
      End;
      While (I < N) And (Length(PX) < 255) Do
      Begin
        PX := PX + Ch(I);
        Inc(I);
      End;
      PPar[PN] := S;
      Inc(PN);
      Break;
    End;
    While (I < N) And (Ch(I) <> ' ') Do
    Begin
      If Length(S) < 255 Then S := S + Ch(I);
      Inc(I);
    End;
    PPar[PN] := S;
    Inc(PN);
  End;
  For K := PN To 14 Do PPar[K] := '';
  { source : pseudo!utilisateur@hote }
  K := Pos('!', PSrc);
  If K > 0 Then
  Begin
    PNick := Copy(PSrc, 1, K - 1);
    S := Copy(PSrc, K + 1, 255);
    K := Pos('@', S);
    If K > 0 Then
    Begin
      PUser := Copy(S, 1, K - 1); PHost := Copy(S, K + 1, 255);
    End
    Else PUser := S;
  End
  Else
  Begin
    K := Pos('@', PSrc);
    If K > 0 Then
    Begin
      PNick := Copy(PSrc, 1, K - 1); PHost := Copy(PSrc, K + 1, 255);
    End
    Else PNick := PSrc;
  End;
  C := ' ';
End;

{ dernier parametre (et sa suite au-dela de 255 caracteres) }
Function PLast : String;
Begin
  If PN > 0 Then PLast := PPar[PN - 1] Else PLast := '';
End;

{ parametres From.. joints par des espaces }
Function PJoin(From : LongInt) : String;
Var K : LongInt; S : String;
Begin
  S := '';
  For K := From To PN - 1 Do
  Begin
    If S <> '' Then S := S + ' ';
    S := S + PPar[K];
  End;
  PJoin := S;
End;

Procedure Raw(S : String);
Begin
  If NetPhase = 4 Then QueueLine(S);
End;

{ fenetre d'un pseudo ou d'un canal (creee au besoin) }
Function QueryWin(Nick : String; Make : Boolean) : LongInt;
Var I : LongInt;
Begin
  I := WinFind(Nick);
  If (I < 0) And Make Then
  Begin
    I := WinNew(WK_QUERY, Nick);
    If I >= 0 Then RebuildWinMenu;
  End;
  QueryWin := I;
End;

{ le message mentionne-t-il mon pseudo ou un mot surveille ? }
Function IsHilite(S : String) : Boolean;
Var L, W, H : String; Hit : Boolean;

  Function WordAt(T, Wd : String) : Boolean;
  Var Q, E : LongInt; Ok : Boolean;
  Begin
    WordAt := False;
    If Wd = '' Then Exit;
    Q := Pos(Wd, T);
    While Q > 0 Do
    Begin
      Ok := True;
      If (Q > 1) And (T[Q - 1] In ['a'..'z', '0'..'9', '_', '-']) Then Ok := False;
      E := Q + Length(Wd);
      If (E <= Length(T)) And (T[E] In ['a'..'z', '0'..'9', '_']) Then Ok := False;
      If Ok Then
      Begin
        WordAt := True;
        Exit;
      End;
      T[Q] := '#';
      Q := Pos(Wd, T);
    End;
  End;

Begin
  L := IrcLow(StripCodes(S));
  W := IrcLow(MyNick);
  { (le nom de la fonction lu dans une expression serait un appel recursif) }
  Hit := WordAt(L, W);
  H := OptHilite;
  While (H <> '') And Not Hit Do
  Begin
    W := Word1(H);
    If W <> '' Then
    Begin
      W := IrcLow(W);
      Hit := WordAt(L, W);
    End;
  End;
  IsHilite := Hit;
End;

Procedure Alert;
Begin
  If OptBeep Then Dummy := WinAlarm(HWND_DESKTOP, 0);
End;

{ ---- CTCP ---- }

Procedure CtcpReply(Nick, S : String);
Begin
  Raw('NOTICE ' + Nick + ' :'#1 + S + #1);
End;

Procedure HandleCtcp(Target, Body : String);
Var Cmd, Arg : String; I : LongInt;
Begin
  Arg := Body;
  Cmd := UpS(Word1(Arg));
  If Cmd = 'ACTION' Then Exit;
  I := ActiveWin;
  InfoAct(I, 4, 1, '[' + PNick + ' CTCP ' + Cmd + ']' + ' ' + Arg);
  If Not OptCtcp Then Exit;
  If Cmd = 'VERSION' Then CtcpReply(PNick, 'VERSION ' + AppVer)
  Else If Cmd = 'PING' Then CtcpReply(PNick, 'PING ' + Arg)
  Else If Cmd = 'TIME' Then CtcpReply(PNick, 'TIME ' + DateStr + ' ' + HourMinSec)
  Else If Cmd = 'CLIENTINFO' Then CtcpReply(PNick, 'CLIENTINFO ACTION CLIENTINFO PING SOURCE TIME USERINFO VERSION')
  Else If Cmd = 'USERINFO' Then CtcpReply(PNick, 'USERINFO ' + CfReal)
  Else If Cmd = 'SOURCE' Then CtcpReply(PNick, 'SOURCE https://github.com/gladir/OS2-0')
  Else If Cmd = 'DCC' Then
    Info(I, 4, 'Les transferts DCC ne sont pas pris en charge par le Client IRC.');
End;

{ ---- PRIVMSG / NOTICE ---- }

Procedure OnPrivmsg(Notice : Boolean);
Var Tg, T1, T2, Pf, Head, Cmd : String; I, Fl, Act, K : LongInt; Hl, ToChan : Boolean;
Begin
  Tg := PPar[0];
  T1 := PPar[1]; T2 := PX;
  If PN < 2 Then Exit;
  { STATUSMSG : @#canal }
  While (Tg <> '') And (Pos(Tg[1], PrefChars) > 0) And (Length(Tg) > 1) And IsChan(Copy(Tg, 2, 255)) Do
    Delete(Tg, 1, 1);
  ToChan := IsChan(Tg);
  { serveur ou avant l'enregistrement }
  If Notice And ((Pos('!', PSrc) = 0) Or Not Registered) Then
  Begin
    If PNick = '' Then PNick := ServerName;
    AddMsg(0, 0, 1, CK + '05-' + PNick + '- ' + CI + CO, T1, T2);
    Exit;
  End;
  If Ignored(PNick, PUser + '@' + PHost) Then Exit;
  { CTCP }
  If (T1 <> '') And (T1[1] = #1) Then
  Begin
    T1 := Copy(T1, 2, 255);
    If (T2 = '') And (T1 <> '') And (T1[Length(T1)] = #1) Then Delete(T1, Length(T1), 1)
    Else If (T2 <> '') And (T2[Length(T2)] = #1) Then Delete(T2, Length(T2), 1);
    Cmd := T1;
    Cmd := UpS(Word1(Cmd));
    If Notice Then
    Begin
      If Cmd = 'PING' Then
      Begin
        K := SInt(TrimS(Copy(T1, 6, 20)), 0);
        InfoAct(ActiveWin, 4, 1, '[' + PNick + ' r'#130'ponse PING] ' +
                IStr((MsCount - K) Div 1000) + ',' + Two(((MsCount - K) Mod 1000) Div 10) + ' s');
      End
      Else InfoAct(ActiveWin, 4, 1, '[' + PNick + ' r'#130'ponse ' + Cmd + '] ' + Copy(T1, Length(Cmd) + 2, 255) + T2);
      Exit;
    End;
    If Cmd <> 'ACTION' Then
    Begin
      HandleCtcp(Tg, T1 + T2);
      Exit;
    End;
    { /me }
    T1 := Copy(T1, 8, 255);
    If ToChan Then I := WinFind(Tg)
    Else I := QueryWin(PNick, OptQueryOpen);
    If I < 0 Then I := ActiveWin;
    Hl := IsHilite(T1 + T2) Or Not ToChan;
    Fl := 0; Act := 2;
    If Hl Then
    Begin
      Fl := LF_HILITE; Act := 3;
      If I <> Cur Then Alert;
    End;
    AddMsg(I, Fl, Act, CK + '06* ' + PNick + ' ' + CI, T1, T2);
    Exit;
  End;
  If Notice Then
  Begin
    If ToChan Then
    Begin
      I := WinFind(Tg);
      If I < 0 Then I := ActiveWin;
      AddMsg(I, 0, 2, CK + '05-' + PNick + ':' + Tg + '- ' + CI + CO, T1, T2);
    End
    Else
    Begin
      I := WinFind(PNick);
      If I < 0 Then I := ActiveWin;
      AddMsg(I, 0, 2, CK + '05-' + PNick + '- ' + CI + CO, T1, T2);
    End;
    Exit;
  End;
  If ToChan Then
  Begin
    I := WinFind(Tg);
    If I < 0 Then I := WinNew(WK_CHAN, Tg);
    Hl := IsHilite(T1 + T2);
    Pf := NickPf(I, PNick);
  End
  Else
  Begin
    I := QueryWin(PNick, OptQueryOpen);
    If I >= 0 Then Wins[I].Topic := PUser + '@' + PHost;
    Hl := True;
    Pf := '';
    If I < 0 Then
    Begin
      I := ActiveWin;
      AddMsg(I, LF_HILITE, 3, CK + '13*' + PNick + '* ' + CI + CO, T1, T2);
      Alert;
      Exit;
    End;
  End;
  Fl := 0; Act := 2;
  If Hl Then
  Begin
    Fl := LF_HILITE; Act := 3;
    If I <> Cur Then Alert;
  End;
  Head := CK + '14<' + CK + Pf + NickC(PNick) + CK + '14>' + CK + ' ' + CI;
  AddMsg(I, Fl, Act, Head, T1, T2);
End;

{ ---- modes ---- }

{ le mode C prend-il un parametre ? }
Function ModeArg(C : Char; Add : Boolean) : Boolean;
Begin
  If Pos(C, PrefModes) > 0 Then ModeArg := True
  Else If Pos(C, ChanModesA) > 0 Then ModeArg := True
  Else If Pos(C, ChanModesB) > 0 Then ModeArg := True
  Else If Pos(C, ChanModesC) > 0 Then ModeArg := Add
  Else ModeArg := False;
End;

Procedure ApplyChanModes(I : LongInt; Ms : String; ArgFrom : LongInt);
Var K, A, P : LongInt; Add : Boolean; C : Char; M, Arg : String;
Begin
  Add := True;
  A := ArgFrom;
  M := Wins[I].Modes;
  If (M <> '') And (M[1] = '+') Then Delete(M, 1, 1);
  For K := 1 To Length(Ms) Do
  Begin
    C := Ms[K];
    If C = '+' Then Add := True
    Else If C = '-' Then Add := False
    Else
    Begin
      Arg := '';
      If ModeArg(C, Add) Then
      Begin
        If A < PN Then Arg := PPar[A];
        Inc(A);
      End;
      P := Pos(C, PrefModes);
      If P > 0 Then
      Begin
        NickMode(I, Arg, Add, PrefChars[P]);
        NickDirty := True;
      End
      Else If Pos(C, ChanModesA) = 0 Then
      Begin
        P := Pos(C, M);
        If Add And (P = 0) Then M := M + C
        Else If Not Add And (P > 0) Then Delete(M, P, 1);
        If C = 'k' Then
        Begin
          If Add Then Wins[I].Key := Arg Else Wins[I].Key := '';
        End;
      End;
    End;
  End;
  If M <> '' Then Wins[I].Modes := '+' + M Else Wins[I].Modes := '';
End;

{ ---- ISUPPORT (005) ---- }

Procedure OnIsupport;
Var K, P : LongInt; T, V : String;
Begin
  For K := 1 To PN - 2 Do
  Begin
    T := PPar[K];
    P := Pos('=', T);
    If P > 0 Then
    Begin
      V := Copy(T, P + 1, 255);
      T := UpS(Copy(T, 1, P - 1));
    End
    Else
    Begin
      V := '';
      T := UpS(T);
    End;
    If T = 'PREFIX' Then
    Begin
      P := Pos(')', V);
      If (P > 0) And (V[1] = '(') Then
      Begin
        PrefModes := Copy(V, 2, P - 2);
        PrefChars := Copy(V, P + 1, 255);
      End;
    End
    Else If T = 'CHANTYPES' Then ChanTypes := V
    Else If T = 'NETWORK' Then
    Begin
      NetName := V;
      Invalidate;
    End
    Else If T = 'CASEMAPPING' Then CaseAscii := V = 'ascii'
    Else If T = 'CHANMODES' Then
    Begin
      P := Pos(',', V);
      ChanModesA := Copy(V, 1, P - 1); V := Copy(V, P + 1, 255);
      P := Pos(',', V);
      ChanModesB := Copy(V, 1, P - 1); V := Copy(V, P + 1, 255);
      P := Pos(',', V);
      If P > 0 Then ChanModesC := Copy(V, 1, P - 1) Else ChanModesC := V;
    End;
  End;
  Info(0, 14, PJoin(1));
End;

{ ---- liste des canaux (321, 322, 323) ---- }

Procedure ListAdd(Ch : String; Users : LongInt; Topic : String);
Var I, K, M, P : LongInt; S : String;
Begin
  I := ListWin;
  If (I < 0) Or (I >= WCount) Or (Wins[I].Kind <> WK_LIST) Then Exit;
  S := ' ' + '00:00' + CK + '02' + PadR(Ch, 22) + CK + ' ' + PadL(IStr(Users), 5) + '  ' + CI + Topic;
  S[1] := Chr($40 Or LF_NOTIME);
  If Wins[I].LCount < MaxLines Then
  Begin
    P := Wins[I].LCount;
    Inc(Wins[I].LCount);
  End
  Else
  Begin
    { liste pleine : le canal le moins peuple est remplace }
    M := 0;
    For K := 1 To MaxLines - 1 Do If ListUsers[K] < ListUsers[M] Then M := K;
    If ListUsers[M] >= Users Then Exit;
    P := M;
  End;
  Wins[I].Lines^[P] := Copy(S, 1, 255);
  ListUsers[P] := Users;
End;

Procedure ListSort;
Var I, A, B, N, Gap, T : LongInt; L : TLine;
Begin
  I := ListWin;
  If (I < 0) Or (I >= WCount) Or (Wins[I].Kind <> WK_LIST) Then Exit;
  N := Wins[I].LCount;
  Wins[I].LHead := 0;
  { tri de Shell (plus peuples d'abord) }
  Gap := N Div 2;
  While Gap > 0 Do
  Begin
    For A := Gap To N - 1 Do
    Begin
      B := A;
      While (B >= Gap) And (ListUsers[B - Gap] < ListUsers[B]) Do
      Begin
        L := Wins[I].Lines^[B]; Wins[I].Lines^[B] := Wins[I].Lines^[B - Gap]; Wins[I].Lines^[B - Gap] := L;
        T := ListUsers[B]; ListUsers[B] := ListUsers[B - Gap]; ListUsers[B - Gap] := T;
        B := B - Gap;
      End;
    End;
    Gap := Gap Div 2;
  End;
  Wins[I].Scroll := MaxI(0, N - 1);
End;

{ ---- reponses numeriques ---- }

Procedure WhoisLine(S : String);
Begin
  Info(ActiveWin, 10, '[' + PPar[1] + '] ' + S);
End;

Procedure DoAutoJoin;
Var S, C, K : String; I : LongInt;
Begin
  S := CfJoin;
  For I := 1 To Length(S) Do If S[I] = ',' Then S[I] := ' ';
  S := S + ' ' + RejoinList;
  While S <> '' Do
  Begin
    C := Word1(S);
    If C <> '' Then
    Begin
      If Not IsChan(C) Then C := '#' + C;
      I := WinFind(C);
      K := '';
      If I >= 0 Then K := Wins[I].Key;
      If (I < 0) Or Not Wins[I].Joined Then
      Begin
        If K <> '' Then Raw('JOIN ' + C + ' ' + K) Else Raw('JOIN ' + C);
      End;
    End;
  End;
  RejoinList := '';
End;

Procedure OnNumeric(N : LongInt);
Var I, K, K0 : LongInt; S, T, Nk : String; Hs : String;
Begin
  Case N Of
    1 :
      Begin
        Registered := True;
        MyNick := PPar[0];
        ServerName := PSrc;
        ReconnTries := 0;
        Info(0, -1, PLast);
        UpdateMenus;
        Invalidate;
        DoAutoJoin;
      End;
    2, 3, 4, 250, 251, 252, 253, 254, 255, 265, 266 :
      Info(0, 2, PJoin(1));
    5 : OnIsupport;
    221 :
      Begin
        MyModes := PPar[1];
        If (MyModes <> '') And (MyModes[1] = '+') Then Delete(MyModes, 1, 1);
        InvalidateStatus;
      End;
    301 :
      Begin
        I := WinFind(PPar[1]);
        If I < 0 Then I := ActiveWin;
        Info(I, 14, PPar[1] + ' est absent : ' + PLast);
      End;
    305 :
      Begin
        AwayMsg := '';
        Info(ActiveWin, 14, 'Vous n'''#136'tes plus marqu'#130' comme absent.');
        UpdateMenus;
        InvalidateStatus;
      End;
    306 :
      Begin
        Info(ActiveWin, 14, 'Vous '#136'tes maintenant marqu'#130' comme absent.');
        UpdateMenus;
        InvalidateStatus;
      End;
    311 : WhoisLine('(' + PPar[2] + '@' + PPar[3] + ') : ' + PLast);
    314 : WhoisLine('(' + PPar[2] + '@' + PPar[3] + ') : ' + PLast + ' [ancien]');
    312 : WhoisLine('serveur : ' + PPar[2] + ' (' + PLast + ')');
    313 : WhoisLine('est un op'#130'rateur IRC');
    317 :
      Begin
        K := SInt(PPar[2], 0);
        WhoisLine('inactif depuis ' + IStr(K Div 3600) + ' h ' + IStr((K Div 60) Mod 60) + ' min ' +
                  IStr(K Mod 60) + ' s');
      End;
    318, 369 : WhoisLine('Fin du WHOIS');
    319 : WhoisLine('canaux : ' + PLast);
    330 : WhoisLine('identifi'#130' comme ' + PPar[2]);
    671 : WhoisLine('utilise une connexion s'#130'curis'#130'e (TLS)');
    307, 320, 276, 378, 379, 338 : WhoisLine(PJoin(2));
    321 :
      Begin
        I := WinKindFind(WK_LIST);
        If I < 0 Then I := WinNew(WK_LIST, 'Liste');
        If I >= 0 Then
        Begin
          Wins[I].LCount := 0; Wins[I].LHead := 0; Wins[I].Scroll := 0;
          Wins[I].SelA := -1; Wins[I].SelB := -1;
          ListWin := I;
          ListOpen := True;
          RebuildWinMenu;
          SetCur(I);
        End;
      End;
    322 :
      Begin
        If Not ListOpen Then
        Begin
          I := WinKindFind(WK_LIST);
          If I < 0 Then I := WinNew(WK_LIST, 'Liste');
          ListWin := I;
          ListOpen := True;
          RebuildWinMenu;
        End;
        ListAdd(PPar[1], SInt(PPar[2], 0), PLast);
      End;
    323 :
      Begin
        ListOpen := False;
        ListSort;
        If (ListWin >= 0) And (ListWin < WCount) Then
          Info(0, 3, 'Liste des canaux : ' + IStr(Wins[ListWin].LCount) + ' canaux (les plus peupl'#130's en t'#136'te).');
        If ListWin = Cur Then
        Begin
          SyncScroll;
          Invalidate;
        End;
      End;
    324 :
      Begin
        I := WinFind(PPar[1]);
        If I >= 0 Then
        Begin
          Wins[I].Modes := '';
          ApplyChanModes(I, PPar[2], 3);
          Info(I, 3, 'Modes du canal : ' + PJoin(2));
          Invalidate;
        End;
      End;
    329 : ;
    331 :
      Begin
        I := WinFind(PPar[1]);
        If I >= 0 Then
        Begin
          Wins[I].Topic := '';
          Info(I, 3, 'Ce canal n''a pas de sujet.');
        End;
      End;
    332 :
      Begin
        I := WinFind(PPar[1]);
        If I < 0 Then I := ActiveWin
        Else Wins[I].Topic := PLast;
        AddMsg(I, 0, 1, CK + '03Sujet : ' + CO + CI, PLast, PX);
        Invalidate;
      End;
    333 :
      Begin
        I := WinFind(PPar[1]);
        S := PPar[2];
        K := Pos('!', S);
        If K > 0 Then S := Copy(S, 1, K - 1);
        If I >= 0 Then Info(I, 3, 'Sujet d'#130'fini par ' + S);
      End;
    341 : Info(ActiveWin, 6, 'Invitation envoy'#130'e '#133' ' + PPar[1] + ' pour ' + PPar[2]);
    353 :
      Begin
        I := WinFind(PPar[2]);
        S := PLast + ' ' + PX;
        If (I >= 0) And (Wins[I].Kind = WK_CHAN) And Wins[I].Joined Then
        Begin
          If Wins[I].NamesNew Then
          Begin
            Wins[I].NCount := 0; Wins[I].NTop := 0; Wins[I].NSel := -1;
            Wins[I].NamesNew := False;
          End;
          While S <> '' Do
          Begin
            T := Word1(S);
            If T = '' Then Continue;
            K := 1;
            While (K <= Length(T)) And (Pos(T[K], PrefChars) > 0) Do Inc(K);
            K0 := K;
            Nk := Copy(T, K, 255);
            Hs := '';
            K := Pos('!', Nk);
            If K > 0 Then
            Begin
              Hs := Copy(Nk, K + 1, 255);
              Nk := Copy(Nk, 1, K - 1);
            End;
            NickAdd(I, Copy(T, 1, K0 - 1), Nk, Hs);
          End;
          NickDirty := True;
        End
        Else Info(ActiveWin, 3, 'Utilisateurs de ' + PPar[2] + ' : ' + Copy(S, 1, 200));
      End;
    366 :
      Begin
        I := WinFind(PPar[1]);
        If I >= 0 Then
        Begin
          Wins[I].NamesNew := True;
          NickDirty := True;
          If I = Cur Then
          Begin
            SyncScroll;
            Invalidate;
          End;
        End;
      End;
    367 :
      Begin
        I := WinFind(PPar[1]);
        If I < 0 Then I := ActiveWin;
        S := PPar[3];
        K := Pos('!', S);
        If K > 0 Then S := Copy(S, 1, K - 1);
        Info(I, 3, 'Bannissement : ' + PPar[2] + '  (par ' + S + ')');
      End;
    368 :
      Begin
        I := WinFind(PPar[1]);
        If I < 0 Then I := ActiveWin;
        Info(I, 3, 'Fin de la liste des bannissements.');
      End;
    372, 375, 376, 422 : Info(0, -1, PLast);
    352 : Info(ActiveWin, 14, PPar[1] + '  ' + PPar[5] + '  ' + PPar[6] + ' (' + PPar[2] + '@' + PPar[3] + ') ' + PLast);
    315 : Info(ActiveWin, 14, 'Fin du WHO');
    401, 406 :
      Begin
        I := WinFind(PPar[1]);
        If I < 0 Then I := ActiveWin;
        Info(I, 4, PPar[1] + ' : pseudo ou canal introuvable.');
      End;
    403 : Info(ActiveWin, 4, PPar[1] + ' : canal introuvable.');
    404 : Info(ActiveWin, 4, PPar[1] + ' : impossible d''envoyer le message (' + PLast + ').');
    421 : Info(ActiveWin, 4, PPar[1] + ' : commande inconnue du serveur.');
    432 : Info(ActiveWin, 4, PPar[1] + ' : pseudo non valable.');
    433 :
      If Not Registered Then
      Begin
        Inc(NickTry);
        If (NickTry = 1) And (CfAlt <> '') And Not SameName(CfAlt, PPar[1]) Then S := CfAlt
        Else S := Copy(CfNick, 1, 14) + Copy('______', 1, MinI(NickTry, 6));
        Info(0, 4, PPar[1] + ' est d'#130'j'#133' utilis'#130' : essai avec ' + S);
        Raw('NICK ' + S);
        MyNick := S;
      End
      Else Info(ActiveWin, 4, PPar[1] + ' est d'#130'j'#133' utilis'#130'.');
    441 : Info(ActiveWin, 4, PPar[1] + ' n''est pas sur ' + PPar[2] + '.');
    442 : Info(ActiveWin, 4, 'Vous n'''#136'tes pas sur ' + PPar[1] + '.');
    443 : Info(ActiveWin, 4, PPar[1] + ' est d'#130'j'#133' sur ' + PPar[2] + '.');
    461 : Info(ActiveWin, 4, PPar[1] + ' : param'#138'tres manquants.');
    464 : Info(0, 4, 'Mot de passe du serveur refus'#130'.');
    465 : Info(0, 4, 'Vous '#136'tes banni de ce serveur : ' + PLast);
    471 : Info(ActiveWin, 4, PPar[1] + ' : canal plein (+l).');
    473 : Info(ActiveWin, 4, PPar[1] + ' : canal sur invitation (+i).');
    474 : Info(ActiveWin, 4, PPar[1] + ' : vous '#136'tes banni de ce canal (+b).');
    475 : Info(ActiveWin, 4, PPar[1] + ' : cl'#130' du canal incorrecte (+k).');
    477 : Info(ActiveWin, 4, PPar[1] + ' : il faut un compte enregistr'#130' (' + PLast + ').');
    481 : Info(ActiveWin, 4, 'Permission refus'#130'e : vous n'''#136'tes pas op'#130'rateur IRC.');
    482 : Info(ActiveWin, 4, PPar[1] + ' : vous n'''#136'tes pas op'#130'rateur du canal.');
    900 : Info(0, 3, 'Identifi'#130' comme ' + PPar[2] + ' (SASL).');
    903 :
      Begin
        Info(0, 3, 'Authentification SASL r'#130'ussie.');
        Raw('CAP END');
        CapEnd := True;
      End;
    902, 904, 905, 906, 907, 908 :
      Begin
        Info(0, 4, 'SASL : ' + PLast);
        If Not CapEnd Then
        Begin
          Raw('CAP END');
          CapEnd := True;
        End;
      End;
  Else
    If N >= 400 Then Info(ActiveWin, 4, PJoin(1))
    Else Info(0, -1, PJoin(1));
  End;
End;

{ ---- negociation des capacites ---- }

Procedure OnCap;
Var Sub, Req, S, W : String; Sasl : Boolean;
Begin
  Sub := UpS(PPar[1]);
  If Sub = 'LS' Then
  Begin
    If Length(CapLs) < 200 Then CapLs := CapLs + ' ' + PLast;
    If PPar[2] = '*' Then Exit;
    Req := '';
    S := CapLs;
    While S <> '' Do
    Begin
      W := Word1(S);
      If Pos('=', W) > 0 Then W := Copy(W, 1, Pos('=', W) - 1);
      If (W = 'multi-prefix') Or (W = 'away-notify') Then Req := Req + ' ' + W
      Else If (W = 'sasl') And SaslOn Then Req := Req + ' ' + W;
    End;
    If Req <> '' Then Raw('CAP REQ :' + TrimS(Req))
    Else
    Begin
      Raw('CAP END');
      CapEnd := True;
    End;
  End
  Else If Sub = 'ACK' Then
  Begin
    S := ' ' + PLast + ' ';
    Sasl := Pos(' sasl ', S) > 0;
    Info(0, 14, 'Capacit'#130's accept'#130'es : ' + PLast);
    If Sasl And SaslOn Then Raw('AUTHENTICATE PLAIN')
    Else If Not CapEnd Then
    Begin
      Raw('CAP END');
      CapEnd := True;
    End;
  End
  Else If Sub = 'NAK' Then
  Begin
    If Not CapEnd Then
    Begin
      Raw('CAP END');
      CapEnd := True;
    End;
  End;
End;

Procedure OnAuthenticate;
Var B : Array[0..299] Of Byte; N, K : LongInt; U : String;
Begin
  If PPar[0] <> '+' Then Exit;
  U := CfSaslUser;
  N := 0;
  For K := 1 To Length(U) Do
  Begin
    B[N] := Ord(U[K]);
    Inc(N);
  End;
  B[N] := 0; Inc(N);
  For K := 1 To Length(U) Do
  Begin
    B[N] := Ord(U[K]);
    Inc(N);
  End;
  B[N] := 0; Inc(N);
  For K := 1 To Length(CfSaslPass) Do
    If N < 290 Then N := N + EncodeCh(Ord(CfSaslPass[K]), LongInt(@B[N]));
  Raw('AUTHENTICATE ' + B64(LongInt(@B), N));
  ZeroB(LongInt(@B), 300);
End;

{ ---- commandes du serveur ---- }

Procedure OnJoin;
Var C : String; I : LongInt;
Begin
  C := PPar[0];
  If SameName(PNick, MyNick) Then
  Begin
    I := WinFind(C);
    If I < 0 Then I := WinNew(WK_CHAN, C);
    If I < 0 Then Exit;
    Wins[I].Name := C;
    Wins[I].Joined := True;
    Wins[I].NCount := 0; Wins[I].NSel := -1; Wins[I].NTop := 0;
    Wins[I].NamesNew := False;
    Wins[I].Modes := '';
    Info(I, 3, 'Vous avez rejoint ' + C);
    Raw('MODE ' + C);
    RebuildWinMenu;
    SetCur(I);
  End
  Else
  Begin
    I := WinFind(C);
    If I < 0 Then Exit;
    If Ignored(PNick, PUser + '@' + PHost) Then
    Begin
      NickAdd(I, '', PNick, PUser + '@' + PHost);
      NickDirty := True;
      Exit;
    End;
    NickAdd(I, '', PNick, PUser + '@' + PHost);
    NickDirty := True;
    If OptJoinPart Then
      Info(I, 3, '--> ' + PNick + ' (' + PUser + '@' + PHost + ') a rejoint ' + C);
  End;
End;

Procedure OnPart;
Var C, R : String; I : LongInt;
Begin
  C := PPar[0];
  I := WinFind(C);
  If I < 0 Then Exit;
  R := '';
  If PN > 1 Then R := ' (' + PLast + ')';
  If SameName(PNick, MyNick) Then
  Begin
    Wins[I].Joined := False;
    Wins[I].NCount := 0; Wins[I].NSel := -1;
    Info(I, 3, 'Vous avez quitt'#130' ' + C + R);
    NickDirty := True;
    Invalidate;
  End
  Else
  Begin
    NickDel(I, PNick);
    NickDirty := True;
    If OptJoinPart And Not Ignored(PNick, PUser + '@' + PHost) Then
      Info(I, 3, '<-- ' + PNick + ' (' + PUser + '@' + PHost + ') a quitt'#130' ' + C + R);
  End;
End;

Procedure OnQuit;
Var I : LongInt; R : String;
Begin
  R := '';
  If PN > 0 Then R := ' (' + PLast + ')';
  For I := 0 To WCount - 1 Do
  Begin
    If (Wins[I].Kind = WK_CHAN) And (NickFind(I, PNick) >= 0) Then
    Begin
      NickDel(I, PNick);
      NickDirty := True;
      If OptJoinPart And Not Ignored(PNick, PUser + '@' + PHost) Then
        Info(I, 2, '<-- ' + PNick + ' a quitt'#130' IRC' + R);
    End
    Else If (Wins[I].Kind = WK_QUERY) And SameName(Wins[I].Name, PNick) Then
      Info(I, 2, '<-- ' + PNick + ' a quitt'#130' IRC' + R);
  End;
End;

Procedure OnNick;
Var I, K : LongInt; New : String; E : TNickE; Me : Boolean;
Begin
  New := PLast;
  Me := SameName(PNick, MyNick);
  If Me Then
  Begin
    MyNick := New;
    Info(0, 3, 'Vous vous appelez maintenant ' + New);
    InvalidateStatus;
  End;
  For I := 0 To WCount - 1 Do
  Begin
    If Wins[I].Kind = WK_CHAN Then
    Begin
      K := NickFind(I, PNick);
      If K >= 0 Then
      Begin
        E := Wins[I].Nicks^[K];
        NickDel(I, PNick);
        E.Nk := New;
        NickPut(I, E);
        NickDirty := True;
        If Me Then Info(I, 3, 'Vous vous appelez maintenant ' + New)
        Else If Not Ignored(PNick, PUser + '@' + PHost) Then
          Info(I, 3, '* ' + PNick + ' s''appelle maintenant ' + New);
      End;
    End
    Else If (Wins[I].Kind = WK_QUERY) And SameName(Wins[I].Name, PNick) Then
    Begin
      Wins[I].Name := New;
      Info(I, 3, '* ' + PNick + ' s''appelle maintenant ' + New);
      RebuildWinMenu;
      Invalidate;
    End;
  End;
End;

Procedure OnKick;
Var C, V, R : String; I : LongInt;
Begin
  C := PPar[0]; V := PPar[1];
  R := '';
  If PN > 2 Then R := ' (' + PLast + ')';
  I := WinFind(C);
  If I < 0 Then Exit;
  If SameName(V, MyNick) Then
  Begin
    Wins[I].Joined := False;
    Wins[I].NCount := 0; Wins[I].NSel := -1;
    InfoAct(I, 4, 3, 'Vous avez '#130't'#130' expuls'#130' de ' + C + ' par ' + PNick + R);
    Alert;
    Invalidate;
  End
  Else
  Begin
    NickDel(I, V);
    Info(I, 4, '* ' + V + ' a '#130't'#130' expuls'#130' par ' + PNick + R);
  End;
  NickDirty := True;
End;

Procedure OnMode;
Var Tg, Who : String; I : LongInt;
Begin
  Tg := PPar[0];
  Who := PNick;
  If Who = '' Then Who := PSrc;
  If IsChan(Tg) Then
  Begin
    I := WinFind(Tg);
    If I < 0 Then Exit;
    ApplyChanModes(I, PPar[1], 2);
    Info(I, 3, '* ' + Who + ' d'#130'finit le mode : ' + PJoin(1));
    Invalidate;
  End
  Else
  Begin
    { modes de l'utilisateur }
    Wins[0].Modes := '+' + MyModes;
    ApplyChanModes(0, PPar[1], 2);
    MyModes := Wins[0].Modes;
    If (MyModes <> '') And (MyModes[1] = '+') Then Delete(MyModes, 1, 1);
    Wins[0].Modes := '';
    Info(0, 3, 'Vos modes : ' + PJoin(1));
    InvalidateStatus;
  End;
End;

Procedure OnTopic;
Var I : LongInt;
Begin
  I := WinFind(PPar[0]);
  If I < 0 Then Exit;
  Wins[I].Topic := PLast;
  AddMsg(I, 0, 1, CK + '03* ' + PNick + ' change le sujet : ' + CO + CI, PLast, PX);
  Invalidate;
End;

Procedure OnAway;
Var I, K : LongInt;
Begin
  For I := 0 To WCount - 1 Do
    If Wins[I].Kind = WK_CHAN Then
    Begin
      K := NickFind(I, PNick);
      If K >= 0 Then Wins[I].Nicks^[K].Aw := PN > 0;
    End;
  NickDirty := True;
End;

{ une ligne du serveur }
Procedure HandleLine;
Var N : LongInt;
Begin
  If PCmd = '' Then Exit;
  If (Length(PCmd) = 3) And (PCmd[1] In ['0'..'9']) Then
  Begin
    N := SInt(PCmd, 0);
    OnNumeric(N);
  End
  Else If PCmd = 'PING' Then QueueFirst('PONG :' + PLast)
  Else If PCmd = 'PONG' Then
  Begin
    If Copy(PLast, 1, 3) = 'LAG' Then
    Begin
      LagMs := MsCount - SInt(Copy(PLast, 4, 20), MsCount);
      If LagMs < 0 Then LagMs := 0;
      PingSentAt := 0;
      InvalidateStatus;
    End;
  End
  Else If PCmd = 'PRIVMSG' Then OnPrivmsg(False)
  Else If PCmd = 'NOTICE' Then OnPrivmsg(True)
  Else If PCmd = 'JOIN' Then OnJoin
  Else If PCmd = 'PART' Then OnPart
  Else If PCmd = 'QUIT' Then OnQuit
  Else If PCmd = 'NICK' Then OnNick
  Else If PCmd = 'KICK' Then OnKick
  Else If PCmd = 'MODE' Then OnMode
  Else If PCmd = 'TOPIC' Then OnTopic
  Else If PCmd = 'INVITE' Then
    InfoAct(ActiveWin, 6, 3, PNick + ' vous invite '#133' rejoindre ' + PLast + ' (double-cliquez sur le nom du canal)')
  Else If PCmd = 'CAP' Then OnCap
  Else If PCmd = 'AUTHENTICATE' Then OnAuthenticate
  Else If PCmd = 'AWAY' Then OnAway
  Else If PCmd = 'ERROR' Then Info(0, 4, 'Erreur du serveur : ' + PLast)
  Else If PCmd = 'WALLOPS' Then Info(0, 6, '!' + PNick + '! ' + PLast)
  Else If (PCmd = 'ACCOUNT') Or (PCmd = 'CHGHOST') Or (PCmd = 'BATCH') Then
  Else Info(0, 14, PCmd + ' ' + PJoin(0));
End;

{ octets recus : lignes completes decodees puis traitees }
Procedure ProcessInput;
Var N, K, S, L, D : LongInt; Old : LongInt;
Begin
  Lock;
  N := InLen;
  If N > 65536 Then N := 65536;
  MoveB(InQ, WorkBuf, N);
  MoveB(InQ + N, InQ, InLen - N);
  InLen := InLen - N;
  DataPosted := InLen > 0;
  Unlock;
  If N = 0 Then Exit;
  LastRecv := MsCount;
  Old := Cur;
  NickDirty := False;
  K := 0;
  While K < N Do
  Begin
    S := K;
    While (K < N) And (PByt(WorkBuf + K)^ <> 10) Do Inc(K);
    { morceau S..K-1 ajoute a la ligne en cours }
    L := K - S;
    If AccLen + L > 4000 Then L := MaxI(0, 4000 - AccLen);
    MoveB(WorkBuf + S, LongInt(@Acc[AccLen]), L);
    AccLen := AccLen + L;
    If K < N Then
    Begin
      { fin de ligne }
      L := AccLen;
      If (L > 0) And (Acc[L - 1] = 13) Then Dec(L);
      If L > 0 Then
      Begin
        D := DecodeIn(LongInt(@Acc), L, DecBuf, 1100);
        ParseLine(DecBuf, D);
        HandleLine;
      End;
      AccLen := 0;
      Inc(K);
    End;
  End;
  If DataPosted Then Dummy := WinPostMsg(MainWnd, WM_IRCDATA, 0, NetGen);
  If ListOpen And (ListWin = Cur) Then
  Begin
    SyncScroll;
    InvalidatePane;
    InvalidateStatus;
  End;
  If NickDirty And (Cur >= 0) And (Cur < WCount) And (Wins[Cur].Kind = WK_CHAN) Then
  Begin
    SyncScroll;
    InvalidateNicks;
    InvalidateStatus;
  End;
  If Old <> Cur Then Invalidate;
End;

{ ==================================================================== }
{ Connexion                                                             }
{ ==================================================================== }

Procedure ResetServerState;
Begin
  Registered := False; CapEnd := False; CapLs := '';
  MyModes := ''; ServerName := ''; AwayMsg := '';
  PrefModes := 'ov'; PrefChars := '@+'; ChanTypes := '#&';
  ChanModesA := 'beI'; ChanModesB := 'k'; ChanModesC := 'l';
  CaseAscii := False;
  LagMs := -1; PingSentAt := 0; NickTry := 0;
  AccLen := 0; ListOpen := False;
End;

Procedure StartConnect;
Var Tid, T : LongInt;
Begin
  If NetAlive Then
  Begin
    NetStop := True;
    T := 0;
    While NetAlive And (T < 100) Do
    Begin
      Dummy := DosSleep(20);
      Inc(T);
    End;
  End;
  If NetAlive Then
  Begin
    Info(0, 4, 'La connexion pr'#130'c'#130'dente ne se termine pas ; r'#130'essayez dans un moment.');
    Exit;
  End;
  ResetServerState;
  NetName := '';
  MyNick := CfNick;
  NetHost := CfHost; NetPort := CfPort; NetTls := CfTls;
  NetTlsVer := 0;
  SaslOn := (CfSaslUser <> '') And (CfSaslPass <> '');
  Lock;
  InLen := 0; OutLen := 0; DataPosted := False;
  Unlock;
  NetStop := False;
  UserQuit := False;
  ReconnAt := 0; QuitAt := 0;
  Inc(NetGen);
  NetAlive := True;
  NetPhase := 1;
  If CfTls Then Info(0, 3, 'Connexion '#133' ' + CfHost + ' (port ' + IStr(CfPort) + ', TLS)...')
  Else Info(0, 3, 'Connexion '#133' ' + CfHost + ' (port ' + IStr(CfPort) + ')...');
  Tid := 0;
  If DosCreateThread(LongInt(@Tid), LongInt(@NetThread), NetGen, 0, 65536) <> 0 Then
  Begin
    NetAlive := False;
    NetPhase := 0;
    Info(0, 4, 'Impossible de cr'#130'er la t'#131'che r'#130'seau.');
  End;
  UpdateMenus;
  Invalidate;
End;

{ la tache reseau est connectee : enregistrement aupres du serveur }
Procedure NetOpened;
Begin
  NetPhase := 4;
  ConnAt := MsCount; LastRecv := MsCount; LastPing := MsCount - 25000;
  If CfTls Then Info(0, 3, 'Connect'#130' (' + TlsName + ', certificat non v'#130'rifi'#130').')
  Else Info(0, 3, 'Connect'#130'. Enregistrement...');
  Raw('CAP LS 302');
  If CfPass <> '' Then Raw('PASS ' + CfPass);
  Raw('NICK ' + CfNick);
  Raw('USER ' + CfUser + ' 0 * :' + CfReal);
  UpdateMenus;
  Invalidate;
End;

Procedure NetClosed;
Var I : LongInt; S : String;
Begin
  NetPhase := 0;
  S := NetErr;
  { canaux a rejoindre a la reconnexion }
  If Not UserQuit Then
  Begin
    RejoinList := '';
    For I := 0 To WCount - 1 Do
      If (Wins[I].Kind = WK_CHAN) And Wins[I].Joined And (Length(RejoinList) < 200) Then
        RejoinList := RejoinList + Wins[I].Name + ' ';
  End;
  For I := 0 To WCount - 1 Do
    If Wins[I].Kind = WK_CHAN Then
    Begin
      If Wins[I].Joined Then Info(I, 4, 'D'#130'connect'#130'.');
      Wins[I].Joined := False;
      Wins[I].NCount := 0; Wins[I].NSel := -1;
    End;
  If S <> '' Then Info(0, 4, S);
  Info(0, 4, 'D'#130'connect'#130' du serveur.');
  Registered := False;
  If Not UserQuit And OptReconn And (ReconnTries < 10) Then
  Begin
    Inc(ReconnTries);
    ReconnAt := MsCount + 15000;
    If ReconnAt = 0 Then ReconnAt := 1;
    Info(0, 3, 'Reconnexion automatique dans 15 secondes (essai ' + IStr(ReconnTries) + ' sur 10)...');
  End;
  UpdateMenus;
  Invalidate;
End;

{ deconnexion demandee (QUIT, puis fermeture au plus tard 3 s apres) }
Procedure Disconnect(Msg : String);
Begin
  UserQuit := True;
  ReconnAt := 0;
  If Not NetAlive Then Exit;
  If Registered Then
  Begin
    If Msg = '' Then Msg := OptQuitMsg;
    Raw('QUIT :' + Msg);
    QuitAt := MsCount + 3000;
    If QuitAt = 0 Then QuitAt := 1;
  End
  Else NetStop := True;
End;

{ ==================================================================== }
{ Commandes tapees                                                      }
{ ==================================================================== }

Var
  Hist : Array[0..49] Of String;
  HistN, HistPos : LongInt;
  CompKey, CompLast : String;
  CompIdx, CompStart : LongInt;

Function CurTarget : String;
Begin
  CurTarget := '';
  If (Cur >= 0) And (Cur < WCount) And ((Wins[Cur].Kind = WK_CHAN) Or (Wins[Cur].Kind = WK_QUERY)) Then
    CurTarget := Wins[Cur].Name;
End;

Function CurChan : String;
Begin
  CurChan := '';
  If (Cur >= 0) And (Cur < WCount) And (Wins[Cur].Kind = WK_CHAN) Then CurChan := Wins[Cur].Name;
End;

Function NeedConn : Boolean;
Begin
  NeedConn := NetPhase = 4;
  If NetPhase <> 4 Then Info(ActiveWin, 4, 'Vous n'''#136'tes pas connect'#130' (Fichier, Connexion).');
End;

{ texte envoye en morceaux de 380 octets au plus (limite de 512 octets
  d'une ligne d'IRC, prefixe compris) }
Procedure SendText(Tg, Text : String; Action : Boolean);
Var Part : String; K, B, N, Brk : LongInt; I, Fl : LongInt; Head, Pf : String;
Begin
  If Not NeedConn Then Exit;
  I := WinFind(Tg);
  While Text <> '' Do
  Begin
    N := 0; K := 0; Brk := 0;
    While (K < Length(Text)) And (N + EncLen(Text[K + 1]) <= 380) Do
    Begin
      Inc(K);
      N := N + EncLen(Text[K]);
      If Text[K] = ' ' Then Brk := K;
    End;
    If (K < Length(Text)) And (Brk > K Div 2) Then K := Brk;
    Part := Copy(Text, 1, K);
    Text := Copy(Text, K + 1, 255);
    If Action Then Raw('PRIVMSG ' + Tg + ' :'#1'ACTION ' + Part + #1)
    Else Raw('PRIVMSG ' + Tg + ' :' + Part);
    { echo local }
    Fl := LF_OWN;
    If I >= 0 Then
    Begin
      Pf := NickPf(I, MyNick);
      If Action Then Head := CK + '06* ' + MyNick + ' ' + CI
      Else Head := CK + '14<' + CK + Pf + CB + CK + '12' + MyNick + CK + CB + CK + '14>' + CK + ' ' + CI;
      AddMsg(I, Fl, 0, Head, Part, '');
    End
    Else AddMsg(ActiveWin, Fl, 0, CK + '14-> *' + Tg + '* ' + CK + CI, Part, '');
    B := 0;
  End;
End;

Procedure SayCur(Text : String);
Var Tg : String;
Begin
  Tg := CurTarget;
  If Tg = '' Then
  Begin
    Info(ActiveWin, 4, 'Cette fen'#136'tre n''est pas un canal : tapez /join #canal ou /msg pseudo texte.');
    Exit;
  End;
  If (Wins[Cur].Kind = WK_CHAN) And Not Wins[Cur].Joined Then
  Begin
    Info(Cur, 4, 'Vous n'''#136'tes pas sur ' + Tg + ' (tapez /join ' + Tg + ').');
    Exit;
  End;
  SendText(Tg, Text, False);
End;

{ masque de bannissement d'un pseudo (*!*@hote si l'hote est connu) }
Function BanMask(Nick : String) : String;
Var I, K, P : LongInt; H : String;
Begin
  BanMask := Nick + '!*@*';
  If (Pos('!', Nick) > 0) Or (Pos('@', Nick) > 0) Or (Pos('*', Nick) > 0) Then
  Begin
    BanMask := Nick;
    Exit;
  End;
  I := WinFind(CurChan);
  If I < 0 Then Exit;
  K := NickFind(I, Nick);
  If K < 0 Then Exit;
  H := Wins[I].Nicks^[K].Hs;
  P := Pos('@', H);
  If P > 0 Then BanMask := '*!*@' + Copy(H, P + 1, 255);
End;

{ +o / -v ... sur plusieurs pseudos (3 par ligne) }
Procedure MassMode(Sign, Ch : Char; Nicks : String);
Var C, L, M : String; N : LongInt;
Begin
  C := CurChan;
  If C = '' Then
  Begin
    Info(ActiveWin, 4, 'Cette commande s''utilise dans un canal.');
    Exit;
  End;
  L := ''; M := Sign; N := 0;
  While Nicks <> '' Do
  Begin
    L := L + ' ' + Word1(Nicks);
    M := M + Ch;
    Inc(N);
    If (N = 3) Or (Nicks = '') Then
    Begin
      Raw('MODE ' + C + ' ' + M + L);
      L := ''; M := Sign; N := 0;
    End;
  End;
End;

Procedure OpenHelp; Forward;
Procedure CloseWin(I : LongInt); Forward;
Procedure ConnectDialog; Forward;
Procedure JoinDialog; Forward;

Procedure CtcpSend(Nick, Cmd, Arg : String);
Begin
  If Not NeedConn Then Exit;
  Cmd := UpS(Cmd);
  If (Cmd = 'PING') And (Arg = '') Then Arg := IStr(MsCount);
  If Arg <> '' Then Raw('PRIVMSG ' + Nick + ' :'#1 + Cmd + ' ' + Arg + #1)
  Else Raw('PRIVMSG ' + Nick + ' :'#1 + Cmd + #1);
  Info(ActiveWin, 4, '-> [' + Nick + '] ' + Cmd + ' ' + Arg);
End;

Procedure DoCommand(L : String);
Var Cmd, A, B, C : String; I, K : LongInt;
Begin
  Cmd := UpS(Word1(L));
  If (Cmd = 'JOIN') Or (Cmd = 'J') Then
  Begin
    A := Word1(L);
    If A = '' Then
    Begin
      JoinDialog;
      Exit;
    End;
    If Not NeedConn Then Exit;
    If Not IsChan(A) Then A := '#' + A;
    B := Word1(L);
    I := WinFind(A);
    If I >= 0 Then
    Begin
      Wins[I].Key := B;
      If Wins[I].Joined Then
      Begin
        SetCur(I);
        Exit;
      End;
    End;
    If B <> '' Then Raw('JOIN ' + A + ' ' + B) Else Raw('JOIN ' + A);
  End
  Else If (Cmd = 'PART') Or (Cmd = 'LEAVE') Then
  Begin
    A := L;
    B := Word1(A);
    If IsChan(B) Then L := A Else B := CurChan;
    If B = '' Then
    Begin
      Info(ActiveWin, 4, 'Usage : /part [#canal] [raison]');
      Exit;
    End;
    If L = '' Then L := OptQuitMsg;
    Raw('PART ' + B + ' :' + L);
  End
  Else If Cmd = 'CYCLE' Then
  Begin
    B := CurChan;
    If B = '' Then Exit;
    I := WinFind(B);
    Raw('PART ' + B);
    If (I >= 0) And (Wins[I].Key <> '') Then Raw('JOIN ' + B + ' ' + Wins[I].Key) Else Raw('JOIN ' + B);
  End
  Else If (Cmd = 'MSG') Or (Cmd = 'PRIVMSG') Then
  Begin
    A := Word1(L);
    If (A = '') Or (L = '') Then Info(ActiveWin, 4, 'Usage : /msg pseudo texte')
    Else SendText(A, L, False);
  End
  Else If Cmd = 'QUERY' Then
  Begin
    A := Word1(L);
    If A = '' Then Exit;
    I := QueryWin(A, True);
    If I >= 0 Then SetCur(I);
    If L <> '' Then SendText(A, L, False);
  End
  Else If (Cmd = 'ME') Or (Cmd = 'ACTION') Then
  Begin
    A := CurTarget;
    If A = '' Then Info(ActiveWin, 4, 'Cette fen'#136'tre n''est pas un canal.')
    Else SendText(A, L, True);
  End
  Else If Cmd = 'NOTICE' Then
  Begin
    A := Word1(L);
    If (A <> '') And NeedConn Then
    Begin
      Raw('NOTICE ' + A + ' :' + L);
      Info(ActiveWin, 5, '-> -' + A + '- ' + L);
    End;
  End
  Else If Cmd = 'NICK' Then
  Begin
    A := Word1(L);
    If A = '' Then Exit;
    If NetPhase = 4 Then Raw('NICK ' + A)
    Else
    Begin
      CfNick := A;
      Info(0, 3, 'Pseudo : ' + A);
    End;
  End
  Else If (Cmd = 'QUIT') Or (Cmd = 'DISCONNECT') Then Disconnect(L)
  Else If (Cmd = 'SERVER') Or (Cmd = 'CONNECT') Then
  Begin
    A := Word1(L);
    If A = '' Then
    Begin
      ConnectDialog;
      Exit;
    End;
    CfTls := False;
    If (UpS(A) = '-SSL') Or (UpS(A) = '-TLS') Then
    Begin
      CfTls := True;
      A := Word1(L);
    End;
    K := Pos(':', A);
    If K > 0 Then
    Begin
      L := Copy(A, K + 1, 10) + ' ' + L;
      A := Copy(A, 1, K - 1);
    End;
    B := Word1(L);
    If (B <> '') And (B[1] = '+') Then
    Begin
      CfTls := True;
      Delete(B, 1, 1);
    End;
    If CfTls Then CfPort := SInt(B, 6697) Else CfPort := SInt(B, 6667);
    CfHost := A; CfNet := A;
    If NetPhase <> 0 Then Disconnect('');
    StartConnect;
  End
  Else If Cmd = 'RECONNECT' Then
  Begin
    If NetPhase <> 0 Then Disconnect('');
    StartConnect;
  End
  Else If Cmd = 'TOPIC' Then
  Begin
    A := L;
    B := Word1(A);
    If IsChan(B) Then L := A Else B := CurChan;
    If B = '' Then Exit;
    If L = '' Then Raw('TOPIC ' + B) Else Raw('TOPIC ' + B + ' :' + L);
  End
  Else If (Cmd = 'KICK') Or (Cmd = 'K') Or (Cmd = 'KB') Then
  Begin
    A := Word1(L);
    C := CurChan;
    If IsChan(A) Then
    Begin
      C := A;
      A := Word1(L);
    End;
    If (A = '') Or (C = '') Then
    Begin
      Info(ActiveWin, 4, 'Usage : /kick pseudo [raison]');
      Exit;
    End;
    If L = '' Then L := A;
    If Cmd = 'KB' Then Raw('MODE ' + C + ' +b ' + BanMask(A));
    Raw('KICK ' + C + ' ' + A + ' :' + L);
  End
  Else If Cmd = 'BAN' Then
  Begin
    A := Word1(L);
    If (A = '') Or (CurChan = '') Then Raw('MODE ' + CurChan + ' +b')
    Else Raw('MODE ' + CurChan + ' +b ' + BanMask(A));
  End
  Else If Cmd = 'UNBAN' Then
  Begin
    A := Word1(L);
    If A <> '' Then Raw('MODE ' + CurChan + ' -b ' + BanMask(A));
  End
  Else If Cmd = 'OP' Then MassMode('+', 'o', L)
  Else If Cmd = 'DEOP' Then MassMode('-', 'o', L)
  Else If Cmd = 'VOICE' Then MassMode('+', 'v', L)
  Else If Cmd = 'DEVOICE' Then MassMode('-', 'v', L)
  Else If Cmd = 'HOP' Then MassMode('+', 'h', L)
  Else If Cmd = 'DEHOP' Then MassMode('-', 'h', L)
  Else If Cmd = 'MODE' Then
  Begin
    A := L;
    B := Word1(A);
    If (B <> '') And ((B[1] = '+') Or (B[1] = '-')) Then L := CurChan + ' ' + L
    Else If B = '' Then L := CurChan;
    Raw('MODE ' + L);
  End
  Else If (Cmd = 'WHOIS') Or (Cmd = 'WI') Then
  Begin
    If L = '' Then L := CurTarget;
    If NeedConn Then Raw('WHOIS ' + L);
  End
  Else If (Cmd = 'WHOWAS') Or (Cmd = 'WHO') Or (Cmd = 'MOTD') Or (Cmd = 'LUSERS') Or (Cmd = 'INFO') Or
          (Cmd = 'ADMIN') Or (Cmd = 'LINKS') Or (Cmd = 'STATS') Or (Cmd = 'OPER') Or (Cmd = 'USERHOST') Or
          (Cmd = 'ISON') Then
  Begin
    If NeedConn Then Raw(Cmd + ' ' + L);
  End
  Else If Cmd = 'AWAY' Then
  Begin
    If Not NeedConn Then Exit;
    If L = '' Then
    Begin
      Raw('AWAY');
      AwayMsg := '';
    End
    Else
    Begin
      Raw('AWAY :' + L);
      AwayMsg := L;
    End;
  End
  Else If Cmd = 'BACK' Then
  Begin
    Raw('AWAY');
    AwayMsg := '';
  End
  Else If Cmd = 'LIST' Then
  Begin
    If NeedConn Then
    Begin
      Raw(TrimS('LIST ' + L));
      Info(0, 3, 'Demande de la liste des canaux...');
    End;
  End
  Else If Cmd = 'NAMES' Then
  Begin
    If L = '' Then L := CurChan;
    I := WinFind(L);
    If I >= 0 Then Wins[I].NamesNew := True;
    Raw('NAMES ' + L);
  End
  Else If Cmd = 'INVITE' Then
  Begin
    A := Word1(L);
    B := Word1(L);
    If B = '' Then B := CurChan;
    If A <> '' Then Raw('INVITE ' + A + ' ' + B);
  End
  Else If Cmd = 'CTCP' Then
  Begin
    A := Word1(L);
    B := Word1(L);
    If (A <> '') And (B <> '') Then CtcpSend(A, B, L);
  End
  Else If (Cmd = 'PING') Or (Cmd = 'VERSION') Or ((Cmd = 'TIME') And (L <> '')) Or (Cmd = 'CLIENTINFO') Then
  Begin
    A := Word1(L);
    If A = '' Then A := CurTarget;
    If A <> '' Then CtcpSend(A, Cmd, '');
  End
  Else If Cmd = 'TIME' Then Raw('TIME')
  Else If Cmd = 'IGNORE' Then
  Begin
    A := Word1(L);
    If A = '' Then
    Begin
      If IgnN = 0 Then Info(ActiveWin, 3, 'Personne n''est ignor'#130'.')
      Else
        For K := 0 To IgnN - 1 Do Info(ActiveWin, 3, 'Ignor'#130' : ' + IgnMask[K]);
    End
    Else If IgnN < 32 Then
    Begin
      IgnMask[IgnN] := A;
      Inc(IgnN);
      SaveOptions;
      Info(ActiveWin, 3, A + ' est maintenant ignor'#130'.');
    End;
  End
  Else If Cmd = 'UNIGNORE' Then
  Begin
    A := Word1(L);
    For K := IgnN - 1 DownTo 0 Do
      If SameName(IgnMask[K], A) Then
      Begin
        For I := K To IgnN - 2 Do IgnMask[I] := IgnMask[I + 1];
        Dec(IgnN);
        Info(ActiveWin, 3, A + ' n''est plus ignor'#130'.');
      End;
    SaveOptions;
  End
  Else If (Cmd = 'RAW') Or (Cmd = 'QUOTE') Then
  Begin
    If NeedConn Then
    Begin
      Raw(L);
      Info(0, 14, '-> ' + L);
    End;
  End
  Else If Cmd = 'CLEAR' Then
  Begin
    Wins[Cur].LCount := 0; Wins[Cur].LHead := 0; Wins[Cur].Scroll := 0;
    Wins[Cur].SelA := -1; Wins[Cur].SelB := -1;
    SyncScroll;
    Invalidate;
  End
  Else If (Cmd = 'CLOSE') Or (Cmd = 'WC') Then CloseWin(Cur)
  Else If Cmd = 'SAY' Then SayCur(L)
  Else If Cmd = 'AMSG' Then
  Begin
    For I := 0 To WCount - 1 Do
      If (Wins[I].Kind = WK_CHAN) And Wins[I].Joined Then SendText(Wins[I].Name, L, False);
  End
  Else If (Cmd = 'HELP') Or (Cmd = 'AIDE') Then OpenHelp
  Else
  Begin
    { commande inconnue du client : envoyee telle quelle au serveur }
    If NeedConn Then Raw(Cmd + ' ' + L);
  End;
End;

Procedure DoInput(S : String);
Begin
  If S = '' Then Exit;
  If (HistN = 0) Or (Hist[(HistN - 1) Mod 50] <> S) Then
  Begin
    Hist[HistN Mod 50] := S;
    Inc(HistN);
  End;
  HistPos := HistN;
  If (S[1] = '/') And ((Length(S) < 2) Or (S[2] <> '/')) Then DoCommand(Copy(S, 2, 255))
  Else
  Begin
    If Copy(S, 1, 2) = '//' Then Delete(S, 1, 1);
    SayCur(S);
  End;
End;

{ ---- completion (Tab) ---- }

Const
  CmdNames : Array[0..47] Of String[10] = (
    'join', 'part', 'cycle', 'msg', 'query', 'me', 'notice', 'nick', 'quit', 'topic', 'kick', 'ban',
    'unban', 'kb', 'op', 'deop', 'voice', 'devoice', 'hop', 'dehop', 'mode', 'whois', 'whowas', 'who',
    'away', 'back', 'list', 'names', 'invite', 'ctcp', 'ping', 'version', 'time', 'ignore', 'unignore',
    'raw', 'quote', 'motd', 'lusers', 'info', 'clear', 'close', 'server', 'connect', 'disconnect',
    'reconnect', 'amsg', 'help');

{ N-ieme candidat qui commence par Key (-1 s'il n'y en a plus) }
Function Candidate(Key : String; N : LongInt; Var R : String) : Boolean;
Var K, C : LongInt; Lk : String;
Begin
  Candidate := False;
  Lk := IrcLow(Key);
  C := 0;
  If (Key <> '') And (Key[1] = '/') Then
  Begin
    For K := 0 To 47 Do
      If Copy(CmdNames[K], 1, Length(Key) - 1) = Copy(Lk, 2, 255) Then
      Begin
        If C = N Then
        Begin
          R := '/' + CmdNames[K];
          Candidate := True;
          Exit;
        End;
        Inc(C);
      End;
    Exit;
  End;
  If IsChan(Key) Then
  Begin
    For K := 0 To WCount - 1 Do
      If (Wins[K].Kind = WK_CHAN) And (IrcLow(Copy(Wins[K].Name, 1, Length(Key))) = Lk) Then
      Begin
        If C = N Then
        Begin
          R := Wins[K].Name;
          Candidate := True;
          Exit;
        End;
        Inc(C);
      End;
    Exit;
  End;
  If (Cur >= 0) And (Wins[Cur].Kind = WK_CHAN) Then
    For K := 0 To Wins[Cur].NCount - 1 Do
      If IrcLow(Copy(Wins[Cur].Nicks^[K].Nk, 1, Length(Key))) = Lk Then
      Begin
        If C = N Then
        Begin
          R := Wins[Cur].Nicks^[K].Nk;
          Candidate := True;
          Exit;
        End;
        Inc(C);
      End;
  If (Cur >= 0) And (Wins[Cur].Kind = WK_QUERY) And (IrcLow(Copy(Wins[Cur].Name, 1, Length(Key))) = Lk) And (C = N) Then
  Begin
    R := Wins[Cur].Name;
    Candidate := True;
  End;
End;

Function InpText : String;
Begin
  ZeroB(LongInt(@TxtBuf), 260);
  Dummy := WinQueryWindowText(Inp, 255, LongInt(@TxtBuf));
  InpText := GetZ(LongInt(@TxtBuf));
End;

Procedure InpSet(S : String; Caret : LongInt);
Begin
  Dummy := WinSetWindowText(Inp, Z(S));
  Dummy := WinSendMsg(Inp, EM_SETSEL, Mk2(Caret, Caret), 0);
End;

Function InpCaret : LongInt;
Begin
  InpCaret := Hi16(WinSendMsg(Inp, EM_QUERYSEL, 0, 0));
End;

Procedure Complete;
Var S, W, R, Tail : String; P, St : LongInt;
Begin
  S := InpText;
  P := InpCaret;
  If P > Length(S) Then P := Length(S);
  If (S = CompLast) And (CompKey <> '') Then
  Begin
    { Tab de nouveau : candidat suivant }
    Inc(CompIdx);
    St := CompStart;
    W := CompKey;
    Tail := Copy(S, P + 1, 255);
  End
  Else
  Begin
    St := P;
    While (St > 0) And (S[St] <> ' ') Do Dec(St);
    W := Copy(S, St + 1, P - St);
    If W = '' Then Exit;
    CompKey := W; CompIdx := 0; CompStart := St;
    Tail := Copy(S, P + 1, 255);
  End;
  If Not Candidate(W, CompIdx, R) Then
  Begin
    CompIdx := 0;
    If Not Candidate(W, 0, R) Then
    Begin
      CompKey := '';
      Exit;
    End;
  End;
  If (St = 0) And (R[1] <> '/') And Not IsChan(R) Then R := R + ': ' Else R := R + ' ';
  S := Copy(S, 1, St) + R;
  P := Length(S);
  S := S + Tail;
  InpSet(S, P);
  CompLast := S;
End;

{ code de mise en forme insere dans la saisie }
Procedure InsertCode(C : Char);
Var S : String; P : LongInt;
Begin
  S := InpText;
  P := InpCaret;
  If P > Length(S) Then P := Length(S);
  If Length(S) >= 254 Then Exit;
  S := Copy(S, 1, P) + C + Copy(S, P + 1, 255);
  InpSet(S, P + 1);
End;

{ ==================================================================== }
{ Menus (modeles de PM : MENUTEMPLATE)                                  }
{ ==================================================================== }

Var
  MnTpl : Array[0..8191] Of Byte;
  MnLen, MnCnt, MnDepth : LongInt;
  MnHdr, MnOuter : Array[0..3] Of LongInt;
  MenuBar, PopH : LongInt;
  SubH : Array[0..7] Of LongInt;      { sous-menus de la barre }

Procedure PutW(A, V : LongInt);
Begin
  PByt(A)^ := V And 255; PByt(A + 1)^ := (V Shr 8) And 255;
End;

Procedure MStart;
Begin
  MnLen := 6; MnCnt := 0; MnDepth := 0;
End;

Procedure MItemA(Id : LongInt; S : String; Attr : LongInt);
Begin
  If MnLen > 8000 Then Exit;
  If Id = 0 Then PutW(LongInt(@MnTpl) + MnLen, MIS_SEPARATOR) Else PutW(LongInt(@MnTpl) + MnLen, MIS_TEXT);
  PutW(LongInt(@MnTpl) + MnLen + 2, Attr);
  PutW(LongInt(@MnTpl) + MnLen + 4, Id);
  MnLen := MnLen + 6;
  If Id <> 0 Then
  Begin
    PutZ(LongInt(@MnTpl) + MnLen, S);
    MnLen := MnLen + Length(S) + 1;
  End;
  Inc(MnCnt);
End;

Procedure MItem(Id : LongInt; S : String);
Begin
  MItemA(Id, S, 0);
End;

Procedure MSep;
Begin
  MItemA(0, '', 0);
End;

Procedure MSubBegin(Id : LongInt; S : String);
Begin
  PutW(LongInt(@MnTpl) + MnLen, MIS_TEXT Or MIS_SUBMENU);
  PutW(LongInt(@MnTpl) + MnLen + 2, 0);
  PutW(LongInt(@MnTpl) + MnLen + 4, Id);
  MnLen := MnLen + 6;
  PutZ(LongInt(@MnTpl) + MnLen, S);
  MnLen := MnLen + Length(S) + 1;
  MnOuter[MnDepth] := MnCnt + 1;
  MnHdr[MnDepth] := MnLen;
  Inc(MnDepth);
  MnLen := MnLen + 6;
  MnCnt := 0;
End;

Procedure MSubEnd;
Begin
  Dec(MnDepth);
  PutW(LongInt(@MnTpl) + MnHdr[MnDepth], MnLen - MnHdr[MnDepth]);
  PutW(LongInt(@MnTpl) + MnHdr[MnDepth] + 2, 0);
  PutW(LongInt(@MnTpl) + MnHdr[MnDepth] + 4, MnCnt);
  MnCnt := MnOuter[MnDepth];
End;

Function MDone(Owner : LongInt) : LongInt;
Begin
  PutW(LongInt(@MnTpl), MnLen); PutW(LongInt(@MnTpl) + 2, 0); PutW(LongInt(@MnTpl) + 4, MnCnt);
  MDone := WinCreateMenu(Owner, LongInt(@MnTpl));
End;

Procedure UserItems;
Begin
  MItem(CM_U_QUERY, '~Conversation priv'#130'e');
  MItem(CM_U_WHOIS, '~Qui est-ce ? (Whois)');
  MItem(CM_U_COPYNICK, 'Co~pier le pseudo');
  MSep;
  MItem(CM_U_OP, 'Donner l''~op'#130'rateur (+o)');
  MItem(CM_U_DEOP, '~Retirer l''op'#130'rateur (-o)');
  MItem(CM_U_HOP, 'Donner le demi-op'#130'rateur (+~h)');
  MItem(CM_U_DEHOP, 'Retirer le demi-op'#130'rateur (-h)');
  MItem(CM_U_VOICE, 'Donner la ~parole (+v)');
  MItem(CM_U_DEVOICE, 'Re~tirer la parole (-v)');
  MSep;
  MItem(CM_U_KICK, '~Expulser...');
  MItem(CM_U_BAN, '~Bannir');
  MItem(CM_U_KB, 'E~xpulser et bannir...');
  MSep;
  MItem(CM_U_IGNORE, '~Ignorer');
  MSubBegin(SM_CTCP, 'C~TCP');
  MItem(CM_U_VERSION, '~VERSION');
  MItem(CM_U_PING, '~PING');
  MItem(CM_U_TIME, '~TIME');
  MItem(CM_U_CLIENTINFO, '~CLIENTINFO');
  MSubEnd;
End;

Procedure BuildMenuBar;
Var K : LongInt; It : Array[0..3] Of LongInt;
Begin
  MStart;
  MSubBegin(SM_FILE, '~Fichier');
  MItem(CM_CONNECT, '~Connexion...');
  MItem(CM_DISCONNECT, '~D'#130'connexion');
  MItem(CM_RECONNECT, '~Reconnexion');
  MSep;
  MItem(CM_SAVELOG, '~Enregistrer la conversation...');
  MItem(CM_LOGDIR, 'Dossier des ~journaux');
  MSep;
  MItem(CM_EXIT, '~Quitter'#9'F3');
  MSubEnd;
  MSubBegin(SM_EDIT, '~'#144'dition');
  MItem(CM_CUT, 'Cou~per'#9'Ctrl+X');
  MItem(CM_COPY, '~Copier'#9'Ctrl+C');
  MItem(CM_PASTE, 'C~oller'#9'Ctrl+V');
  MSep;
  MItem(CM_COPYWIN, 'Copier toute la ~fen'#136'tre');
  MItem(CM_SELALL, '~S'#130'lectionner tout');
  MSep;
  MItem(CM_FIND, '~Rechercher...');
  MItem(CM_FINDNEXT, 'Rechercher le ~suivant');
  MSep;
  MItem(CM_CLEAR, '~Effacer la fen'#136'tre');
  MSubEnd;
  MSubBegin(SM_VIEW, '~Affichage');
  MItem(CM_TOOLBAR, '~Barre d''outils');
  MItem(CM_NICKLIST, '~Liste des utilisateurs');
  MItem(CM_STAMPS, '~Horodatage');
  MItem(CM_COLORS, '~Couleurs de mIRC');
  MItem(CM_JOINPART, '~Arriv'#130'es et d'#130'parts');
  MSubEnd;
  MSubBegin(SM_CHAN, '~Canal');
  MItem(CM_JOIN, '~Rejoindre un canal...');
  MItem(CM_PART, '~Quitter le canal');
  MItem(CM_CYCLE, 'Quitter et re~venir');
  MSep;
  MItem(CM_LIST, '~Liste des canaux...');
  MSep;
  MItem(CM_TOPIC, '~Sujet...');
  MItem(CM_MODES, '~Modes du canal...');
  MItem(CM_BANLIST, 'Liste des ~bannissements');
  MItem(CM_INVITE, '~Inviter un utilisateur...');
  MSep;
  MItem(CM_QUERY, '~Conversation priv'#130'e...');
  MSubEnd;
  MSubBegin(SM_USER, '~Utilisateur');
  UserItems;
  MSubEnd;
  MSubBegin(SM_OPT, '~Options');
  MItem(CM_PREFS, '~Pr'#130'f'#130'rences...');
  MSep;
  MItem(CM_NICK, 'Changer de ~pseudo...');
  MItem(CM_AWAY, '~Absent...');
  MItem(CM_IGNLIST, 'Liste des ~ignor'#130's');
  MSep;
  MItem(CM_RAW, 'Commande ~brute...');
  MSubEnd;
  MSubBegin(SM_WIN, 'Fe~n'#136'tre');
  MItem(CM_NEXTWIN, 'Fen'#136'tre ~suivante'#9'Ctrl+Pg.Suiv');
  MItem(CM_PREVWIN, 'Fen'#136'tre ~pr'#130'c'#130'dente'#9'Ctrl+Pg.Pr'#130'c');
  MItem(CM_CLOSEWIN, '~Fermer la fen'#136'tre');
  MSep;
  MSubEnd;
  MSubBegin(SM_HELP, 'Ai~de');
  MItem(CM_HELPCMD, '~Commandes IRC'#9'F1');
  MItem(CM_HELPKEYS, '~Touches du clavier');
  MSep;
  MItem(CM_ABOUT, '~A propos du Client IRC');
  MSubEnd;
  MenuBar := MDone(Frame);
  For K := 0 To 7 Do
  Begin
    It[0] := 0; It[1] := 0; It[2] := 0; It[3] := 0;
    SubH[K] := 0;
    If WinSendMsg(MenuBar, MM_QUERYITEM, Mk2(SM_FILE + K, 1), LongInt(@It[0])) <> 0 Then SubH[K] := It[2];
  End;
End;

Function SubOf(Id : LongInt) : LongInt;
Begin
  If Id < 120 Then SubOf := SubH[0]
  Else If Id < 140 Then SubOf := SubH[1]
  Else If Id < 160 Then SubOf := SubH[2]
  Else If Id < 180 Then SubOf := SubH[3]
  Else If Id < 210 Then SubOf := SubH[4]
  Else If Id < 230 Then SubOf := SubH[5]
  Else If Id < 300 Then SubOf := SubH[6]
  Else SubOf := SubH[7];
End;

Procedure MAttr(Id, Mask : LongInt; On : Boolean);
Var H, V : LongInt;
Begin
  H := SubOf(Id);
  If H = 0 Then Exit;
  If On Then V := Mask Else V := 0;
  Dummy := WinSendMsg(H, MM_SETITEMATTR, Id, Mask Or (V Shl 16));
End;

Procedure MEnable(Id : LongInt; On : Boolean);
Begin
  MAttr(Id, MIA_DISABLED, Not On);
End;

Procedure MCheck(Id : LongInt; On : Boolean);
Begin
  MAttr(Id, MIA_CHECKED, On);
End;

Function SelNick : String; Forward;

Function TbEnabled(Cmd : LongInt) : Boolean;
Begin
  Case Cmd Of
    CM_DISCONNECT : TbEnabled := NetPhase <> 0;
    CM_JOIN, CM_LIST, CM_QUERY : TbEnabled := Registered;
    CM_PART : TbEnabled := Registered And (CurChan <> '');
    CM_U_WHOIS : TbEnabled := Registered And (SelNick <> '');
  Else
    TbEnabled := True;
  End;
End;

Procedure UpdateMenus;
Var Con, Ch, Us, Op : Boolean; K : LongInt;
Begin
  If MenuBar = 0 Then Exit;
  Con := Registered;
  Ch := Con And (CurChan <> '') And Wins[Cur].Joined;
  Us := Con And (SelNick <> '');
  Op := Ch And IAmOp(Cur);
  MEnable(CM_DISCONNECT, NetPhase <> 0);
  MEnable(CM_RECONNECT, (NetPhase <> 0) Or (CfHost <> ''));
  For K := CM_JOIN To CM_BANLIST Do MEnable(K, Con);
  MEnable(CM_PART, Ch); MEnable(CM_CYCLE, Ch); MEnable(CM_TOPIC, Ch);
  MEnable(CM_MODES, Ch); MEnable(CM_BANLIST, Ch); MEnable(CM_INVITE, Ch);
  For K := CM_U_QUERY To CM_U_DEHOP Do MEnable(K, Us);
  MEnable(CM_U_COPYNICK, SelNick <> '');
  For K := CM_U_OP To CM_U_DEVOICE Do MEnable(K, Us And Op And (CurChan <> ''));
  MEnable(CM_U_HOP, Us And Op And (CurChan <> '')); MEnable(CM_U_DEHOP, Us And Op And (CurChan <> ''));
  MEnable(CM_U_KICK, Us And Op And (CurChan <> '')); MEnable(CM_U_BAN, Us And Op And (CurChan <> ''));
  MEnable(CM_U_KB, Us And Op And (CurChan <> ''));
  MEnable(CM_AWAY, Con); MEnable(CM_RAW, Con);
  MEnable(CM_CLOSEWIN, Cur > 0);
  MCheck(CM_TOOLBAR, OptToolbar); MCheck(CM_NICKLIST, OptNickList);
  MCheck(CM_STAMPS, OptStamps); MCheck(CM_COLORS, OptColors);
  MCheck(CM_JOINPART, OptJoinPart); MCheck(CM_AWAY, AwayMsg <> '');
  If OptToolbar Then Invalidate;
End;

{ menu Fenetre : une entree par fenetre ouverte }
Procedure RebuildWinMenu;
Var K, H : LongInt; It : Array[0..3] Of LongInt; S : String;
Begin
  WinMenuDirty := False;
  H := SubH[6];
  If H = 0 Then Exit;
  For K := 0 To MaxWin - 1 Do Dummy := WinSendMsg(H, MM_DELETEITEM, Mk2(CM_WIN0 + K, 0), 0);
  For K := 0 To WCount - 1 Do
  Begin
    It[0] := $FFFF Or (MIS_TEXT Shl 16);
    If K = Cur Then It[1] := MIA_CHECKED Or ((CM_WIN0 + K) Shl 16)
    Else It[1] := (CM_WIN0 + K) Shl 16;
    It[2] := 0; It[3] := 0;
    If K < 9 Then S := '~' + IStr(K + 1) + ' ' Else S := '   ';
    S := S + WinLabel(K);
    If K < 9 Then S := S + #9'Alt+' + IStr(K + 1);
    Dummy := WinSendMsg(H, MM_INSERTITEM, LongInt(@It[0]), Z(S));
  End;
End;

Procedure UpdateTitle;
Var S : String;
Begin
  If Frame = 0 Then Exit;
  S := AppName;
  If (Cur >= 0) And (Cur < WCount) Then S := S + ' - ' + WinLabel(Cur);
  If MyNick <> '' Then S := S + ' [' + MyNick + ']';
  Dummy := WinSetWindowText(Frame, Z(S));
End;

Procedure SetCur(I : LongInt);
Begin
  If (I < 0) Or (I >= WCount) Then Exit;
  Cur := I;
  Wins[I].Act := 0;
  CompKey := '';
  Layout;
  SyncScroll;
  UpdateTitle;
  RebuildWinMenu;
  UpdateMenus;
  Invalidate;
End;

Procedure Popup(X, Y : LongInt);
Var P : Array[0..1] Of LongInt;
Begin
  If PopH <> 0 Then Dummy := WinDestroyWindow(PopH);
  PopH := MDone(HWND_DESKTOP);
  P[0] := X; P[1] := CH - 1 - Y;
  Dummy := WinMapWindowPoints(MainWnd, HWND_DESKTOP, LongInt(@P[0]), 1);
  If PopH <> 0 Then Dummy := WinPopupMenu(HWND_DESKTOP, MainWnd, PopH, P[0], P[1], 0, 0);
End;

{ ==================================================================== }
{ Boites de dialogue (cadre de boite, controles de PM)                  }
{ ==================================================================== }

Const
  DK_CONNECT = 1; DK_INPUT = 2; DK_JOIN = 3; DK_PREFS = 4; DK_MODES = 5;
  NetCount = 10;
  NetNames : Array[0..NetCount - 1] Of String[24] = (
    'Libera.Chat', 'OFTC', 'EFnet', 'IRCnet', 'Undernet', 'DALnet', 'QuakeNet', 'Rizon', 'Snoonet',
    'Personnalis'#130);
  NetHosts : Array[0..NetCount - 1] Of String[24] = (
    'irc.libera.chat', 'irc.oftc.net', 'irc.efnet.org', 'open.ircnet.net', 'irc.undernet.org',
    'irc.dal.net', 'irc.quakenet.org', 'irc.rizon.net', 'irc.snoonet.org', '');
  NetPorts : Array[0..NetCount - 1] Of LongInt = (6697, 6697, 6667, 6667, 6667, 6697, 6667, 6697, 6697, 6667);

Var
  DlgFrm, DlgWnd, DlgKind, DlgRes, DlgW, DlgH : LongInt;
  DlgDone : Boolean;
  DCtl : Array[0..31] Of LongInt;
  DVal : Array[0..31] Of String;
  DChk : Array[0..31] Of Boolean;
  DSel : Array[0..31] Of LongInt;
  DIsEdit, DIsChk, DIsCombo : Array[0..31] Of Boolean;
  DFirst : LongInt;

Procedure Gray(H : LongInt);
Var C : LongInt;
Begin
  C := 15;
  Dummy := WinSetPresParam(H, 4, 4, LongInt(@C));
End;

Function CtlText(H : LongInt) : String;
Begin
  ZeroB(LongInt(@TxtBuf), 260);
  Dummy := WinQueryWindowText(H, 255, LongInt(@TxtBuf));
  CtlText := GetZ(LongInt(@TxtBuf));
End;

Procedure SetText(H : LongInt; S : String);
Begin
  Dummy := WinSetWindowText(H, Z(S));
End;

Function DlgCreate(Kind : LongInt; Title : String; W, H : LongInt) : Boolean;
Var Rc : Array[0..3] Of LongInt; Fl, Fw, Fh, K : LongInt;
Begin
  DlgKind := Kind; DlgDone := False; DlgRes := 2;
  DlgW := W; DlgH := H;
  DFirst := 0;
  For K := 0 To 31 Do
  Begin
    DCtl[K] := 0; DVal[K] := ''; DChk[K] := False; DSel[K] := -1;
    DIsEdit[K] := False; DIsChk[K] := False; DIsCombo[K] := False;
  End;
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_DLGBORDER;
  DlgWnd := 0;
  PutZ(LongInt(@NameZ2), 'IrcDlg');
  DlgFrm := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), LongInt(@NameZ2), Z(Title), 0, 0, 0,
                               LongInt(@DlgWnd));
  DlgCreate := DlgFrm <> 0;
  If DlgFrm = 0 Then Exit;
  Rc[0] := 0; Rc[1] := 0; Rc[2] := W; Rc[3] := H;
  Dummy := WinCalcFrameRect(DlgFrm, LongInt(@Rc), 0);
  Fw := Rc[2] - Rc[0]; Fh := Rc[3] - Rc[1];
  Dummy := WinSetWindowPos(DlgFrm, HWND_TOP,
                           MaxI(0, (WinQuerySysValue(HWND_DESKTOP, SV_CXSCREEN) - Fw) Div 2),
                           MaxI(0, (WinQuerySysValue(HWND_DESKTOP, SV_CYSCREEN) - Fh) Div 2),
                           Fw, Fh, SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE);
End;

{ controle a X, Y (Y vers le bas depuis le haut de la boite) }
Function DMake(Cls : LongInt; T : String; Style, X, Y, W, H, Id : LongInt) : LongInt;
Begin
  DMake := WinCreateWindow(DlgWnd, Cls, Z(T), WS_VISIBLE Or Style, X, DlgH - Y - H, W, H, DlgWnd, HWND_TOP,
                           Id, 0, 0);
End;

Procedure DLabel(T : String; X, Y, W : LongInt);
Begin
  Gray(DMake(WC_STATIC, T, SS_TEXT Or DT_VCENTER, X, Y, W, 22, 0));
End;

Procedure DEdit(Ix : LongInt; T : String; X, Y, W : LongInt; Pw : Boolean);
Var St : LongInt;
Begin
  St := ES_AUTOSCROLL Or ES_MARGIN Or WS_TABSTOP;
  If Pw Then St := St Or ES_UNREADABLE;
  DCtl[Ix] := DMake(WC_ENTRYFIELD, '', St, X, Y, W, 22, 100 + Ix);
  Dummy := WinSendMsg(DCtl[Ix], EM_SETTEXTLIMIT, 250, 0);
  SetText(DCtl[Ix], T);
  DIsEdit[Ix] := True;
End;

Procedure DCheck(Ix : LongInt; T : String; X, Y, W : LongInt; On : Boolean);
Begin
  DCtl[Ix] := DMake(WC_BUTTON, T, BS_AUTOCHECKBOX Or WS_TABSTOP, X, Y, W, 20, 100 + Ix);
  Gray(DCtl[Ix]);
  Dummy := WinSendMsg(DCtl[Ix], BM_SETCHECK, Ord(On), 0);
  DIsChk[Ix] := True;
End;

Procedure DButtons(OkText : String);
Begin
  Dummy := DMake(WC_BUTTON, OkText, BS_PUSHBUTTON Or BS_DEFAULT Or WS_TABSTOP, DlgW - 200, DlgH - 36, 100, 28, 1);
  Dummy := DMake(WC_BUTTON, 'Annuler', BS_PUSHBUTTON Or WS_TABSTOP, DlgW - 92, DlgH - 36, 82, 28, 2);
End;

{ valeurs des controles relevees avant la fermeture }
Procedure DlgCollect;
Var K : LongInt;
Begin
  For K := 0 To 31 Do
    If DCtl[K] <> 0 Then
    Begin
      If DIsEdit[K] Then DVal[K] := CtlText(DCtl[K])
      Else If DIsChk[K] Then DChk[K] := WinSendMsg(DCtl[K], BM_QUERYCHECK, 0, 0) <> 0
      Else If DIsCombo[K] Then DSel[K] := WinSendMsg(DCtl[K], LM_QUERYSELECTION, -1, 0);
    End;
End;

Procedure ModalLoop;
Var Q : Boolean;
Begin
  Dummy := WinEnableWindow(Frame, 0);
  Q := False;
  If DCtl[DFirst] <> 0 Then
  Begin
    Dummy := WinSetFocus(HWND_DESKTOP, DCtl[DFirst]);
    If DIsEdit[DFirst] Then Dummy := WinSendMsg(DCtl[DFirst], EM_SETSEL, Mk2(0, 255), 0);
  End;
  While Not DlgDone Do
  Begin
    If WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) = 0 Then
    Begin
      Q := True;
      Break;
    End;
    Dummy := WinDispatchMsg(Hab, LongInt(@Qmsg));
  End;
  Dummy := WinEnableWindow(Frame, 1);
  If DlgFrm <> 0 Then Dummy := WinDestroyWindow(DlgFrm);
  DlgFrm := 0; DlgWnd := 0;
  Dummy := WinSetActiveWindow(HWND_DESKTOP, Frame);
  Dummy := WinSetFocus(HWND_DESKTOP, Inp);
  If Q Then Dummy := WinPostMsg(0, WM_QUIT, 0, 0);
End;

Procedure NetPick(K : LongInt);
Begin
  If (K < 0) Or (K >= NetCount) Then Exit;
  If NetHosts[K] = '' Then Exit;
  SetText(DCtl[1], NetHosts[K]);
  SetText(DCtl[2], IStr(NetPorts[K]));
  Dummy := WinSendMsg(DCtl[3], BM_SETCHECK, Ord(NetPorts[K] = 6697), 0);
End;

Function DlgProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Hps, Fl, Vk : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  DlgProc := 0;
  Case Msg Of
    WM_PAINT :
      Begin
        Hps := WinBeginPaint(H, 0, 0);
        If Hps <> 0 Then
        Begin
          Rc[2] := 0; Rc[3] := 0;
          Dummy := WinQueryWindowRect(H, LongInt(@Rc));
          PaintH := Rc[3];
          Dummy := GpiCreateLogColorTable(Hps, 0, 3, 0, 0, 0);
          Bar(Hps, 0, 0, Rc[2], Rc[3], ClrFace);
          Line(Hps, 8, Rc[3] - 46, Rc[2] - 9, Rc[3] - 46, ClrShadow);
          Line(Hps, 8, Rc[3] - 45, Rc[2] - 9, Rc[3] - 45, ClrHi);
          Dummy := WinEndPaint(Hps);
          PaintH := CH;
        End;
      End;
    WM_ERASEBACKGROUND : DlgProc := 0;
    WM_COMMAND :
      Case Lo16(Mp1) Of
        1 :
          Begin
            DlgCollect;
            DlgRes := 1; DlgDone := True;
          End;
        2 :
          Begin
            DlgRes := 2; DlgDone := True;
          End;
      End;
    WM_CONTROL :
      If (DlgKind = DK_CONNECT) And (Lo16(Mp1) = 100) And (Hi16(Mp1) = CBN_LBSELECT) Then
        NetPick(WinSendMsg(DCtl[0], LM_QUERYSELECTION, -1, 0));
    WM_CHAR :
      Begin
        Fl := Lo16(Mp1); Vk := Hi16(Mp2);
        DlgProc := 1;
        If ((Fl And KC_KEYUP) <> 0) Or ((Fl And KC_VIRTUALKEY) = 0) Then
          DlgProc := WinDefWindowProc(H, Msg, Mp1, Mp2)
        Else If (Vk = PVK_NEWLINE) Or (Vk = PVK_ENTER) Then
          Dummy := WinPostMsg(H, WM_COMMAND, 1, 0)
        Else If Vk = PVK_ESC Then Dummy := WinPostMsg(H, WM_COMMAND, 2, 0)
        Else DlgProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
      End;
    WM_CLOSE :
      Begin
        DlgRes := 2; DlgDone := True;
      End;
  Else
    DlgProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

{ saisie d'une ligne : rend False si Annuler }
Function InputBox(Title, Prompt : String; Var S : String; Pw : Boolean) : Boolean;
Begin
  InputBox := False;
  If Not DlgCreate(DK_INPUT, Title, 420, 124) Then Exit;
  DLabel(Prompt, 12, 10, 396);
  DEdit(0, S, 12, 38, 396, Pw);
  DButtons('OK');
  ModalLoop;
  If DlgRes = 1 Then
  Begin
    S := DVal[0];
    InputBox := True;
  End;
End;

Function Ask(Text, Cap : String; Fl : LongInt) : LongInt;
Begin
  Ask := WinMessageBox(HWND_DESKTOP, Frame, Z(Text), Z2(Cap), 0, Fl Or MB_MOVEABLE);
End;

Procedure ConnectDialog;
Var Y, K, Sel : LongInt; S : String;
Begin
  If Not DlgCreate(DK_CONNECT, 'Connexion '#133' un serveur IRC', 452, 404) Then Exit;
  Y := 10;
  DLabel('R'#130'seau :', 12, Y, 170);
  DCtl[0] := DMake(WC_COMBOBOX, '', CBS_DROPDOWNLIST Or WS_TABSTOP, 186, Y, 254, 22, 100);
  DIsCombo[0] := True;
  Sel := NetCount - 1;
  For K := 0 To NetCount - 1 Do
  Begin
    Dummy := WinSendMsg(DCtl[0], LM_INSERTITEM, -1, Z(NetNames[K]));
    If (NetNames[K] = CfNet) Or ((NetHosts[K] = CfHost) And (Sel = NetCount - 1)) Then Sel := K;
  End;
  Dummy := WinSendMsg(DCtl[0], LM_SELECTITEM, Sel, 1);
  SetText(DCtl[0], NetNames[Sel]);
  Y := Y + 30;
  DLabel('Serveur :', 12, Y, 170);
  DEdit(1, CfHost, 186, Y, 254, False);
  Y := Y + 30;
  DLabel('Port :', 12, Y, 170);
  DEdit(2, IStr(CfPort), 186, Y, 66, False);
  DCheck(3, 'Connexion s'#130'curis'#130'e (TLS)', 262, Y + 1, 180, CfTls);
  Y := Y + 30;
  DLabel('Pseudo :', 12, Y, 170);
  DEdit(4, CfNick, 186, Y, 254, False);
  Y := Y + 30;
  DLabel('Pseudo de rechange :', 12, Y, 170);
  DEdit(5, CfAlt, 186, Y, 254, False);
  Y := Y + 30;
  DLabel('Nom d''utilisateur :', 12, Y, 170);
  DEdit(6, CfUser, 186, Y, 254, False);
  Y := Y + 30;
  DLabel('Nom r'#130'el :', 12, Y, 170);
  DEdit(7, CfReal, 186, Y, 254, False);
  Y := Y + 30;
  DLabel('Mot de passe (PASS) :', 12, Y, 170);
  DEdit(8, CfPass, 186, Y, 254, True);
  Y := Y + 30;
  DLabel('Compte SASL :', 12, Y, 170);
  DEdit(9, CfSaslUser, 186, Y, 254, False);
  Y := Y + 30;
  DLabel('Mot de passe SASL :', 12, Y, 170);
  DEdit(10, CfSaslPass, 186, Y, 254, True);
  Y := Y + 30;
  DLabel('Canaux automatiques :', 12, Y, 170);
  DEdit(11, CfJoin, 186, Y, 254, False);
  Y := Y + 28;
  DLabel('Les mots de passe ne sont jamais enregistr'#130's.', 12, Y, 428);
  DButtons('Connexion');
  DFirst := 4;
  ModalLoop;
  If DlgRes <> 1 Then Exit;
  If (DSel[0] >= 0) And (DSel[0] < NetCount) Then CfNet := NetNames[DSel[0]];
  CfHost := TrimS(DVal[1]);
  CfTls := DChk[3];
  If CfTls Then CfPort := SInt(TrimS(DVal[2]), 6697) Else CfPort := SInt(TrimS(DVal[2]), 6667);
  S := TrimS(DVal[4]);
  If S <> '' Then CfNick := S;
  CfAlt := TrimS(DVal[5]);
  S := TrimS(DVal[6]);
  If S <> '' Then CfUser := S;
  S := TrimS(DVal[7]);
  If S <> '' Then CfReal := S;
  CfPass := DVal[8];
  CfSaslUser := TrimS(DVal[9]);
  CfSaslPass := DVal[10];
  CfJoin := TrimS(DVal[11]);
  If (CfNet = NetNames[NetCount - 1]) Or (CfNet = '') Then CfNet := CfHost;
  For K := 0 To NetCount - 2 Do
    If (NetHosts[K] = CfHost) Then CfNet := NetNames[K];
  If CfHost = '' Then
  Begin
    Dummy := Ask('Tapez le nom ou l''adresse du serveur IRC.', AppName, MB_OK Or MB_ICONWARNING);
    Exit;
  End;
  SaveServer;
  If NetPhase <> 0 Then
  Begin
    UserQuit := True;
    NetStop := True;
  End;
  StartConnect;
End;

Procedure JoinDialog;
Var C, K : String;
Begin
  If Not DlgCreate(DK_JOIN, 'Rejoindre un canal', 380, 140) Then Exit;
  DLabel('Canal :', 12, 10, 130);
  DEdit(0, '#', 146, 10, 222, False);
  DLabel('Cl'#130' (facultative) :', 12, 42, 130);
  DEdit(1, '', 146, 42, 222, True);
  DButtons('Rejoindre');
  ModalLoop;
  If DlgRes <> 1 Then Exit;
  C := TrimS(DVal[0]); K := TrimS(DVal[1]);
  If (C = '') Or (C = '#') Then Exit;
  DoCommand('JOIN ' + C + ' ' + K);
End;

Procedure PrefsDialog;
Var Y : LongInt;
Begin
  If Not DlgCreate(DK_PREFS, 'Pr'#130'f'#130'rences du Client IRC', 460, 400) Then Exit;
  Y := 10;
  DCheck(0, 'Afficher l''heure de chaque message', 14, Y, 430, OptStamps); Y := Y + 24;
  DCheck(1, 'Couleurs et mise en forme de mIRC', 14, Y, 430, OptColors); Y := Y + 24;
  DCheck(2, 'Afficher les arriv'#130'es et les d'#130'parts', 14, Y, 430, OptJoinPart); Y := Y + 24;
  DCheck(3, 'Son lorsqu''un message vous mentionne', 14, Y, 430, OptBeep); Y := Y + 24;
  DCheck(4, 'Une fen'#136'tre pour chaque conversation priv'#130'e', 14, Y, 430, OptQueryOpen); Y := Y + 24;
  DCheck(5, 'R'#130'pondre aux demandes CTCP (VERSION, PING, TIME)', 14, Y, 430, OptCtcp); Y := Y + 24;
  DCheck(6, 'Reconnexion automatique', 14, Y, 430, OptReconn); Y := Y + 24;
  DCheck(7, 'Journaux dans ' + AppDir + 'IRC', 14, Y, 430, OptLog); Y := Y + 24;
  DCheck(8, 'Envoyer en Latin-1 (au lieu d''UTF-8)', 14, Y, 430, EncLatin); Y := Y + 30;
  DLabel('Message de d'#130'part :', 14, Y, 170);
  DEdit(9, OptQuitMsg, 190, Y, 256, False); Y := Y + 30;
  DLabel('Mots surveill'#130's :', 14, Y, 170);
  DEdit(10, OptHilite, 190, Y, 256, False); Y := Y + 26;
  DLabel('(s'#130'par'#130's par des espaces ; votre pseudo est toujours surveill'#130')', 14, Y, 432);
  DButtons('OK');
  ModalLoop;
  If DlgRes <> 1 Then Exit;
  OptStamps := DChk[0]; OptColors := DChk[1]; OptJoinPart := DChk[2]; OptBeep := DChk[3];
  OptQueryOpen := DChk[4]; OptCtcp := DChk[5]; OptReconn := DChk[6]; OptLog := DChk[7];
  EncLatin := DChk[8];
  OptQuitMsg := DVal[9]; OptHilite := TrimS(DVal[10]);
  SaveOptions;
  UpdateMenus;
  Invalidate;
End;

Procedure ModesDialog;
Const ML : String[6] = 'ntimsp';
Var C, M, Add, Del, Args : String; K, I : LongInt; Cl : String;
Begin
  C := CurChan;
  If C = '' Then Exit;
  I := Cur;
  M := Wins[I].Modes;
  If Not DlgCreate(DK_MODES, 'Modes de ' + C, 420, 300) Then Exit;
  DCheck(0, 'Pas de messages de l'''#130'ext'#130'rieur (n)', 14, 10, 396, Pos('n', M) > 0);
  DCheck(1, 'Seuls les op'#130'rateurs changent le sujet (t)', 14, 34, 396, Pos('t', M) > 0);
  DCheck(2, 'Sur invitation seulement (i)', 14, 58, 396, Pos('i', M) > 0);
  DCheck(3, 'Mod'#130'r'#130' : seuls +v et +o parlent (m)', 14, 82, 396, Pos('m', M) > 0);
  DCheck(4, 'Secret (s)', 14, 106, 396, Pos('s', M) > 0);
  DCheck(5, 'Priv'#130' (p)', 14, 130, 396, Pos('p', M) > 0);
  DLabel('Cl'#130' (k) :', 14, 162, 150);
  DEdit(6, Wins[I].Key, 170, 162, 236, False);
  DLabel('Limite d''utilisateurs (l) :', 14, 194, 150);
  DEdit(7, '', 170, 194, 80, False);
  DButtons('Appliquer');
  ModalLoop;
  If DlgRes <> 1 Then Exit;
  Add := ''; Del := ''; Args := '';
  For K := 0 To 5 Do
  Begin
    Cl := ML[K + 1];
    If DChk[K] And (Pos(Cl, M) = 0) Then Add := Add + Cl
    Else If Not DChk[K] And (Pos(Cl, M) > 0) Then Del := Del + Cl;
  End;
  If (TrimS(DVal[6]) <> '') And (TrimS(DVal[6]) <> Wins[I].Key) Then
  Begin
    Add := Add + 'k';
    Args := Args + ' ' + TrimS(DVal[6]);
  End
  Else If (TrimS(DVal[6]) = '') And (Pos('k', M) > 0) Then
  Begin
    Del := Del + 'k';
    Args := Args + ' ' + Wins[I].Key;
  End;
  If SInt(TrimS(DVal[7]), 0) > 0 Then
  Begin
    Add := Add + 'l';
    Args := Args + ' ' + TrimS(DVal[7]);
  End;
  M := '';
  If Add <> '' Then M := '+' + Add;
  If Del <> '' Then M := M + '-' + Del;
  If M <> '' Then Raw('MODE ' + C + ' ' + M + Args);
End;

{ ==================================================================== }
{ Aide, recherche, presse-papiers, fichiers                             }
{ ==================================================================== }

Procedure HelpLine(I : LongInt; Cmd, Txt : String);
Begin
  If Cmd = '' Then Info(I, -1, Txt)
  Else AddMsg(I, 0, 0, CB + CK + '02' + PadR(Cmd, 24) + CK + CB + CI, Txt, '');
End;

Procedure OpenHelp;
Var I : LongInt;
Begin
  I := WinKindFind(WK_HELP);
  If I >= 0 Then
  Begin
    SetCur(I);
    Exit;
  End;
  I := WinNew(WK_HELP, 'Aide');
  If I < 0 Then Exit;
  Info(I, 12, CB + 'Client IRC d''OS2-Zero : commandes' + CB);
  HelpLine(I, '', 'Un texte qui ne commence pas par / est envoy'#130' dans le canal ou la conversation affich'#130's.');
  HelpLine(I, '/join #canal [cl'#130']', 'rejoindre un canal (/j)');
  HelpLine(I, '/part [#canal] [raison]', 'quitter un canal');
  HelpLine(I, '/cycle', 'quitter le canal et y revenir');
  HelpLine(I, '/msg pseudo texte', 'message priv'#130);
  HelpLine(I, '/query pseudo [texte]', 'ouvrir une conversation priv'#130'e');
  HelpLine(I, '/me texte', 'action (* pseudo texte)');
  HelpLine(I, '/notice cible texte', 'avis (NOTICE)');
  HelpLine(I, '/nick nouveau', 'changer de pseudo');
  HelpLine(I, '/topic [texte]', 'voir ou changer le sujet du canal');
  HelpLine(I, '/kick pseudo [raison]', 'expulser (/kb : expulser et bannir)');
  HelpLine(I, '/ban pseudo|masque', 'bannir (/unban pour lever)');
  HelpLine(I, '/op /deop pseudos', 'donner ou retirer l''op'#130'rateur');
  HelpLine(I, '/voice /devoice pseudos', 'donner ou retirer la parole');
  HelpLine(I, '/mode [cible] modes', 'modes d''un canal ou de l''utilisateur');
  HelpLine(I, '/whois pseudo', 'renseignements sur un utilisateur');
  HelpLine(I, '/away [message]', 'absent (/back : de retour)');
  HelpLine(I, '/list [masque]', 'liste des canaux du serveur');
  HelpLine(I, '/names [#canal]', 'utilisateurs d''un canal');
  HelpLine(I, '/invite pseudo [#canal]', 'inviter dans un canal');
  HelpLine(I, '/ctcp pseudo commande', 'CTCP (/ping, /version, /time pseudo)');
  HelpLine(I, '/ignore [masque]', 'ignorer un pseudo (/unignore)');
  HelpLine(I, '/server [-tls] h'#147'te [port]', 'se connecter '#133' un serveur');
  HelpLine(I, '/reconnect, /quit [msg]', 'se reconnecter, se d'#130'connecter');
  HelpLine(I, '/raw ligne', 'envoyer une ligne telle quelle (/quote)');
  HelpLine(I, '/clear, /close', 'effacer, fermer la fen'#136'tre');
  HelpLine(I, '/amsg texte', 'message dans tous les canaux');
  HelpLine(I, '/motd /lusers /info /who', 'commandes du serveur');
  Info(I, -1, '');
  Info(I, 12, CB + 'Clavier' + CB);
  HelpLine(I, 'Entr'#130'e', 'envoyer');
  HelpLine(I, 'Tab', 'compl'#130'ter un pseudo, un canal ou une commande');
  HelpLine(I, 'Fl'#138'che haut / bas', 'lignes d'#130'j'#133' tap'#130'es');
  HelpLine(I, 'Pg.Pr'#130'c / Pg.Suiv', 'faire d'#130'filer les messages');
  HelpLine(I, 'Ctrl+Pg.Pr'#130'c / Suiv', 'fen'#136'tre pr'#130'c'#130'dente / suivante');
  HelpLine(I, 'Alt+1 '#133' Alt+9', 'aller '#133' la fen'#136'tre 1 '#133' 9');
  HelpLine(I, 'Ctrl+B / K / U / R / O', 'gras, couleur, soulign'#130', inverse, normal');
  HelpLine(I, 'F1 / F3', 'cette aide / quitter');
  HelpLine(I, 'Double clic', 'adresse Web : Navigateur ; #canal : rejoindre');
  RebuildWinMenu;
  SetCur(I);
  Wins[I].Scroll := MaxI(0, Wins[I].LCount - 1);
  SyncScroll;
End;

Function SelNick : String;
Begin
  SelNick := '';
  If (Cur < 0) Or (Cur >= WCount) Then Exit;
  If (Wins[Cur].Kind = WK_CHAN) And (Wins[Cur].NSel >= 0) And (Wins[Cur].NSel < Wins[Cur].NCount) Then
    SelNick := Wins[Cur].Nicks^[Wins[Cur].NSel].Nk
  Else If Wins[Cur].Kind = WK_QUERY Then SelNick := Wins[Cur].Name;
End;

{ texte (page 850) dans le presse-papiers de PM (CF_TEXT) }
Var
  ClipMem : LongInt;
  ClipPos : LongInt;

Procedure ClipStart;
Begin
  If ClipMem = 0 Then ClipMem := NewMem(131072);
  ClipPos := 0;
End;

Procedure ClipAdd(S : String);
Begin
  If (ClipMem = 0) Or (ClipPos + Length(S) + 3 > 131000) Then Exit;
  MoveB(LongInt(@S[1]), ClipMem + ClipPos, Length(S));
  ClipPos := ClipPos + Length(S);
  PByt(ClipMem + ClipPos)^ := 13; PByt(ClipMem + ClipPos + 1)^ := 10;
  ClipPos := ClipPos + 2;
End;

Procedure ClipDone;
Begin
  If ClipMem = 0 Then Exit;
  PByt(ClipMem + ClipPos)^ := 0;
  If WinOpenClipbrd(Hab) <> 0 Then
  Begin
    Dummy := WinEmptyClipbrd(Hab);
    Dummy := WinSetClipbrdData(Hab, ClipMem, 1, $400);
    Dummy := WinCloseClipbrd(Hab);
  End;
End;

{ ligne lisible (heure + texte sans codes) }
Function PlainLine(Const L : TLine) : String;
Begin
  If Length(L) < 6 Then PlainLine := ''
  Else If (Ord(L[1]) And LF_NOTIME) <> 0 Then PlainLine := StripCodes(Copy(L, 7, 255))
  Else If (Ord(L[1]) And LF_CONT) <> 0 Then PlainLine := '        ' + StripCodes(Copy(L, 7, 255))
  Else PlainLine := '[' + Copy(L, 2, 5) + '] ' + StripCodes(Copy(L, 7, 255));
End;

Procedure CopyLines(A, B : LongInt);
Var K : LongInt;
Begin
  ClipStart;
  For K := A To B Do
    If (K >= 0) And (K < Wins[Cur].LCount) Then ClipAdd(PlainLine(LineAt(Cur, K)));
  ClipDone;
End;

Procedure SaveConversation;
Var S : String; H, A, K, N : LongInt; T : String;
Begin
  S := LogDir + SafeName(WinLabel(Cur)) + '.TXT';
  If Not InputBox('Enregistrer la conversation', 'Nom du fichier :', S, False) Then Exit;
  H := 0; A := 0;
  If DosOpen(Z(S), LongInt(@H), LongInt(@A), 0, 0, $12, $41, 0) <> 0 Then
  Begin
    Dummy := Ask('Impossible de cr'#130'er le fichier ' + S + '.', AppName, MB_OK Or MB_ICONERROR);
    Exit;
  End;
  For K := 0 To Wins[Cur].LCount - 1 Do
  Begin
    T := PlainLine(LineAt(Cur, K)) + #13#10;
    Dummy := DosWrite(H, LongInt(@T[1]), Length(T), LongInt(@N));
  End;
  Dummy := DosClose(H);
  Info(Cur, 3, 'Conversation enregistr'#130'e dans ' + S);
End;

Var
  FindText : String;

Procedure FindNext;
Var K, From : LongInt; T : String;
Begin
  If FindText = '' Then Exit;
  T := IrcLow(FindText);
  From := Wins[Cur].LCount - 1 - Wins[Cur].Scroll;
  If Wins[Cur].SelA >= 0 Then From := Wins[Cur].SelA - 1;
  For K := From DownTo 0 Do
    If Pos(T, IrcLow(StripCodes(LineAt(Cur, K)))) > 0 Then
    Begin
      Wins[Cur].SelA := K; Wins[Cur].SelB := K;
      Wins[Cur].Scroll := MaxI(0, Wins[Cur].LCount - 1 - K - PaneRows Div 2);
      SyncScroll;
      InvalidatePane;
      Exit;
    End;
  Dummy := Ask('Texte introuvable : ' + FindText, 'Rechercher', MB_OK Or MB_ICONINFO);
  Wins[Cur].SelA := -1; Wins[Cur].SelB := -1;
  InvalidatePane;
End;

{ collage : plusieurs lignes -> envoyees l'une apres l'autre }
Procedure PasteClip;
Var P, N, K, Lines : LongInt; S : String;
Begin
  If WinOpenClipbrd(Hab) = 0 Then Exit;
  P := WinQueryClipbrdData(Hab, 1);
  N := 0; Lines := 0;
  If P <> 0 Then
    While (N < 60000) And (PByt(P + N)^ <> 0) Do
    Begin
      If PByt(P + N)^ = 10 Then Inc(Lines);
      Inc(N);
    End;
  If (P = 0) Or (Lines = 0) Then
  Begin
    Dummy := WinCloseClipbrd(Hab);
    Dummy := WinSendMsg(Inp, $0147, 0, 0);       { EM_PASTE }
    Exit;
  End;
  If WinMessageBox(HWND_DESKTOP, Frame, Z('Le presse-papiers contient ' + IStr(Lines + 1) +
                   ' lignes. Les envoyer dans ' + WinLabel(Cur) + ' ?'), Z2(AppName), 0,
                   MB_YESNO Or MB_ICONQUESTION Or MB_MOVEABLE) <> MBID_YES Then
  Begin
    Dummy := WinCloseClipbrd(Hab);
    Exit;
  End;
  S := '';
  For K := 0 To N Do
  Begin
    If (K = N) Or (PByt(P + K)^ = 10) Then
    Begin
      If (S <> '') And (S[Length(S)] = #13) Then Delete(S, Length(S), 1);
      If S <> '' Then SayCur(S);
      S := '';
    End
    Else If Length(S) < 255 Then S := S + Chr(PByt(P + K)^);
  End;
  Dummy := WinCloseClipbrd(Hab);
End;

Procedure CloseWin(I : LongInt);
Begin
  If (I <= 0) Or (I >= WCount) Then Exit;
  If (Wins[I].Kind = WK_CHAN) And Wins[I].Joined Then Raw('PART ' + Wins[I].Name + ' :' + OptQuitMsg);
  If I = ListWin Then ListWin := -1;
  WinClose(I);
  RebuildWinMenu;
  SetCur(Cur);
End;

{ ==================================================================== }
{ Commandes des menus                                                   }
{ ==================================================================== }

Procedure DoMenu(Id : LongInt);
Var S, N : String; I : LongInt;
Begin
  N := SelNick;
  Case Id Of
    CM_CONNECT : ConnectDialog;
    CM_DISCONNECT : Disconnect('');
    CM_RECONNECT :
      Begin
        If NetPhase <> 0 Then
        Begin
          UserQuit := True;
          NetStop := True;
        End;
        StartConnect;
      End;
    CM_SAVELOG : SaveConversation;
    CM_LOGDIR :
      If Not RunExe('EXPLORER.EXE', LogDir) Then
        Dummy := Ask('Les journaux sont dans ' + LogDir, AppName, MB_OK Or MB_ICONINFO);
    CM_EXIT : Dummy := WinPostMsg(MainWnd, WM_CLOSE, 0, 0);
    CM_CUT : Dummy := WinSendMsg(Inp, $0144, 0, 0);
    CM_COPY :
      If (Wins[Cur].SelA >= 0) Then CopyLines(Wins[Cur].SelA, Wins[Cur].SelB)
      Else Dummy := WinSendMsg(Inp, $0145, 0, 0);
    CM_PASTE : PasteClip;
    CM_COPYWIN : CopyLines(0, Wins[Cur].LCount - 1);
    CM_SELALL :
      Begin
        Wins[Cur].SelA := 0; Wins[Cur].SelB := Wins[Cur].LCount - 1;
        CopyLines(0, Wins[Cur].LCount - 1);
        InvalidatePane;
      End;
    CM_FIND :
      Begin
        S := FindText;
        If InputBox('Rechercher', 'Texte '#133' rechercher (vers le haut) :', S, False) Then
        Begin
          FindText := S;
          Wins[Cur].SelA := -1;
          FindNext;
        End;
      End;
    CM_FINDNEXT : FindNext;
    CM_CLEAR : DoCommand('CLEAR');
    CM_TOOLBAR :
      Begin
        OptToolbar := Not OptToolbar;
        SaveOptions; Layout; SyncScroll; UpdateMenus; Invalidate;
      End;
    CM_NICKLIST :
      Begin
        OptNickList := Not OptNickList;
        SaveOptions; Layout; SyncScroll; UpdateMenus; Invalidate;
      End;
    CM_STAMPS :
      Begin
        OptStamps := Not OptStamps;
        SaveOptions; UpdateMenus; Invalidate;
      End;
    CM_COLORS :
      Begin
        OptColors := Not OptColors;
        SaveOptions; UpdateMenus; Invalidate;
      End;
    CM_JOINPART :
      Begin
        OptJoinPart := Not OptJoinPart;
        SaveOptions; UpdateMenus;
      End;
    CM_JOIN : JoinDialog;
    CM_PART : If CurChan <> '' Then DoCommand('PART ' + CurChan);
    CM_CYCLE : DoCommand('CYCLE');
    CM_LIST :
      Begin
        S := '';
        If InputBox('Liste des canaux', 'Masque des canaux (facultatif, ex. *os2*) :', S, False) Then
          DoCommand('LIST ' + S);
      End;
    CM_TOPIC :
      Begin
        S := Wins[Cur].Topic;
        If InputBox('Sujet de ' + CurChan, 'Nouveau sujet :', S, False) Then Raw('TOPIC ' + CurChan + ' :' + S);
      End;
    CM_MODES : ModesDialog;
    CM_BANLIST : Raw('MODE ' + CurChan + ' +b');
    CM_INVITE :
      Begin
        S := '';
        If InputBox('Inviter dans ' + CurChan, 'Pseudo '#133' inviter :', S, False) And (TrimS(S) <> '') Then
          Raw('INVITE ' + TrimS(S) + ' ' + CurChan);
      End;
    CM_QUERY :
      Begin
        S := N;
        If InputBox('Conversation priv'#130'e', 'Pseudo :', S, False) And (TrimS(S) <> '') Then
          DoCommand('QUERY ' + TrimS(S));
      End;
    CM_U_QUERY : If N <> '' Then DoCommand('QUERY ' + N);
    CM_U_WHOIS : If N <> '' Then Raw('WHOIS ' + N);
    CM_U_COPYNICK :
      If N <> '' Then
      Begin
        ClipStart; ClipAdd(N); ClipPos := ClipPos - 2; ClipDone;
      End;
    CM_U_OP : MassMode('+', 'o', N);
    CM_U_DEOP : MassMode('-', 'o', N);
    CM_U_HOP : MassMode('+', 'h', N);
    CM_U_DEHOP : MassMode('-', 'h', N);
    CM_U_VOICE : MassMode('+', 'v', N);
    CM_U_DEVOICE : MassMode('-', 'v', N);
    CM_U_KICK, CM_U_KB :
      Begin
        S := '';
        If InputBox('Expulser ' + N, 'Raison (facultative) :', S, False) Then
        Begin
          If Id = CM_U_KB Then DoCommand('KB ' + N + ' ' + S) Else DoCommand('KICK ' + N + ' ' + S);
        End;
      End;
    CM_U_BAN : DoCommand('BAN ' + N);
    CM_U_IGNORE : If N <> '' Then DoCommand('IGNORE ' + N);
    CM_U_VERSION : If N <> '' Then CtcpSend(N, 'VERSION', '');
    CM_U_PING : If N <> '' Then CtcpSend(N, 'PING', '');
    CM_U_TIME : If N <> '' Then CtcpSend(N, 'TIME', '');
    CM_U_CLIENTINFO : If N <> '' Then CtcpSend(N, 'CLIENTINFO', '');
    CM_PREFS : PrefsDialog;
    CM_NICK :
      Begin
        If MyNick <> '' Then S := MyNick Else S := CfNick;
        If InputBox('Changer de pseudo', 'Nouveau pseudo :', S, False) And (TrimS(S) <> '') Then
          DoCommand('NICK ' + TrimS(S));
      End;
    CM_AWAY :
      If AwayMsg <> '' Then DoCommand('BACK')
      Else
      Begin
        S := 'Absent pour le moment';
        If InputBox('Absent', 'Message d''absence :', S, False) Then DoCommand('AWAY ' + S);
      End;
    CM_IGNLIST : DoCommand('IGNORE');
    CM_RAW :
      Begin
        S := '';
        If InputBox('Commande brute', 'Ligne envoy'#130'e telle quelle au serveur :', S, False) Then
          DoCommand('RAW ' + S);
      End;
    CM_NEXTWIN : SetCur((Cur + 1) Mod WCount);
    CM_PREVWIN : SetCur((Cur + WCount - 1) Mod WCount);
    CM_CLOSEWIN : CloseWin(Cur);
    CM_HELPCMD, CM_HELPKEYS : OpenHelp;
    CM_ABOUT :
      Dummy := Ask(AppName + ' d''OS2-Zero 1.0'#10#10 +
                   'Client IRC (RFC 1459 / 2812, IRCv3 : CAP, SASL PLAIN, multi-prefix, away-notify), ' +
                   'TLS 1.3 et 1.2, couleurs de mIRC, UTF-8, CTCP, journaux.'#10 +
                   'Presentation Manager, TCPIP32.DLL et TLS32.DLL.',
                   'A propos du Client IRC', MB_OK Or MB_ICONINFO);
  Else
    If (Id >= CM_WIN0) And (Id < CM_WIN0 + MaxWin) Then SetCur(Id - CM_WIN0);
  End;
  UpdateMenus;
End;

{ ==================================================================== }
{ Souris                                                                }
{ ==================================================================== }

Var
  SelDrag, SelMoved : Boolean;
  SelX0, SelY0, SelAnchor, LastMX : LongInt;

{ ligne logique sous le point (ou -1) }
Function RowAt(Y : LongInt) : LongInt;
Var K : LongInt;
Begin
  RowAt := -1;
  For K := 0 To VisN - 1 Do
    If (Y >= VisY[K]) And (Y < VisY[K] + ChH) Then
    Begin
      RowAt := K;
      Exit;
    End;
End;

{ mot sous le point de la zone des messages }
Function WordAt(X, Y : LongInt) : String;
Var R, C, A, B : LongInt; S : String;
Begin
  WordAt := '';
  R := RowAt(Y);
  If R < 0 Then Exit;
  LineCells(LineAt(Cur, VisLine[R]));
  C := VisStart[R] + (X - VisX[R]) Div ChW;
  If (C < VisStart[R]) Or (C >= VisStart[R] + VisLen[R]) Or (C >= CNum) Or (CCh[C] = ' ') Then Exit;
  A := C; B := C;
  While (A > 0) And (CCh[A - 1] <> ' ') Do Dec(A);
  While (B < CNum - 1) And (CCh[B + 1] <> ' ') Do Inc(B);
  S := '';
  For C := A To B Do If Length(S) < 250 Then S := S + CCh[C];
  While (S <> '') And (S[1] In ['(', '<', '[', '"', '''']) Do Delete(S, 1, 1);
  While (S <> '') And (S[Length(S)] In [')', '>', ']', '.', ',', ';', ':', '!', '?', '"', '''']) Do
    Delete(S, Length(S), 1);
  WordAt := S;
End;

Function NickRowAt(X, Y : LongInt) : LongInt;
Var K : LongInt;
Begin
  NickRowAt := -1;
  If Not NickOn Or (X < NX) Or (X >= CW - SbW - 4) Or (Y < PT + ChH + 4) Or (Y >= PB) Then Exit;
  K := Wins[Cur].NTop + (Y - PT - ChH - 4) Div ChH;
  If (K >= 0) And (K < Wins[Cur].NCount) Then NickRowAt := K;
End;

Function TbAt(X, Y : LongInt) : LongInt;
Var K, Bx : LongInt;
Begin
  TbAt := -1;
  If Not OptToolbar Or (Y < 3) Or (Y >= 27) Then Exit;
  For K := 0 To TbBtns - 1 Do
  Begin
    Bx := TbX(K);
    If (TbCmd[K] <> 0) And (X >= Bx) And (X < Bx + 25) Then TbAt := K;
  End;
End;

Function TabAt(X, Y : LongInt) : LongInt;
Var K : LongInt;
Begin
  TabAt := -1;
  If (Y < TbH) Or (Y >= TbH + SwH) Then Exit;
  For K := 0 To WCount - 1 Do
    If (X >= TabX1[K]) And (X < TabX2[K]) Then TabAt := K;
End;

Function TbHint(Cmd : LongInt) : String;
Begin
  Case Cmd Of
    CM_CONNECT : TbHint := 'Connexion '#133' un serveur IRC';
    CM_DISCONNECT : TbHint := 'D'#130'connexion du serveur';
    CM_JOIN : TbHint := 'Rejoindre un canal';
    CM_PART : TbHint := 'Quitter le canal';
    CM_LIST : TbHint := 'Liste des canaux du serveur';
    CM_QUERY : TbHint := 'Conversation priv'#130'e';
    CM_U_WHOIS : TbHint := 'Qui est-ce ? (Whois de l''utilisateur choisi)';
    CM_PREFS : TbHint := 'Pr'#130'f'#130'rences';
    CM_HELPCMD : TbHint := 'Aide : commandes et touches du clavier';
  Else
    TbHint := '';
  End;
End;

Procedure MouseDown(X, Y : LongInt; Btn : LongInt);
Var K, R : LongInt;
Begin
  K := TbAt(X, Y);
  If (K >= 0) And (Btn = 1) Then
  Begin
    TbDown := K; TbHot := K;
    Dummy := WinSetCapture(HWND_DESKTOP, MainWnd);
    Invalidate;
    Exit;
  End;
  K := TabAt(X, Y);
  If K >= 0 Then
  Begin
    SetCur(K);
    If Btn = 2 Then
    Begin
      MStart;
      If Wins[K].Kind = WK_CHAN Then
      Begin
        If Wins[K].Joined Then MItem(CM_PART, '~Quitter le canal') Else MItem(CM_CYCLE, '~Rejoindre le canal');
        MItem(CM_TOPIC, '~Sujet...');
        MItem(CM_MODES, '~Modes du canal...');
        MSep;
      End;
      MItem(CM_SAVELOG, '~Enregistrer la conversation...');
      MItem(CM_CLEAR, 'E~ffacer la fen'#136'tre');
      If K > 0 Then
      Begin
        MSep;
        MItem(CM_CLOSEWIN, 'Fe~rmer la fen'#136'tre');
      End;
      Popup(X, Y);
    End;
    Exit;
  End;
  If (Y >= TbH + SwH) And (Y < PT - 2) Then Exit;
  If NickOn And (X >= NX) And (Y >= PT) And (Y < PB) Then
  Begin
    R := NickRowAt(X, Y);
    If R >= 0 Then
    Begin
      Wins[Cur].NSel := R;
      InvalidateNicks;
      UpdateMenus;
      If Btn = 2 Then
      Begin
        MStart;
        UserItems;
        UpdateMenus;
        Popup(X, Y);
      End;
    End;
    Exit;
  End;
  If (X < MX2 - SbW) And (Y >= PT) And (Y < PB) Then
  Begin
    If Btn = 2 Then
    Begin
      MStart;
      If Wins[Cur].SelA >= 0 Then MItem(CM_COPY, '~Copier la s'#130'lection');
      MItem(CM_COPYWIN, 'Copier toute la ~fen'#136'tre');
      MItem(CM_FIND, '~Rechercher...');
      MSep;
      MItem(CM_SAVELOG, '~Enregistrer la conversation...');
      MItem(CM_CLEAR, 'E~ffacer la fen'#136'tre');
      If Cur > 0 Then MItem(CM_CLOSEWIN, 'Fe~rmer la fen'#136'tre');
      Popup(X, Y);
      Exit;
    End;
    R := RowAt(Y);
    SelDrag := True; SelMoved := False;
    SelX0 := X; SelY0 := Y;
    If R >= 0 Then SelAnchor := VisLine[R] Else SelAnchor := -1;
    Dummy := WinSetCapture(HWND_DESKTOP, MainWnd);
  End;
End;

Procedure MouseMove(X, Y : LongInt);
Var K, R, A, B : LongInt; H : String;
Begin
  If TbDown >= 0 Then
  Begin
    K := TbAt(X, Y);
    If (K = TbDown) <> (TbHot = TbDown) Then
    Begin
      If K = TbDown Then TbHot := K Else TbHot := -1;
      Invalidate;
    End;
    Exit;
  End;
  If SelDrag Then
  Begin
    If (Abs(X - SelX0) > 4) Or (Abs(Y - SelY0) > 4) Then SelMoved := True;
    If SelMoved And (SelAnchor >= 0) Then
    Begin
      { defilement si on sort de la zone }
      If (Y < PT) And (Wins[Cur].Scroll < Wins[Cur].LCount - 1) Then
      Begin
        Inc(Wins[Cur].Scroll);
        SyncScroll;
      End
      Else If (Y > PB) And (Wins[Cur].Scroll > 0) Then
      Begin
        Dec(Wins[Cur].Scroll);
        SyncScroll;
      End;
      R := RowAt(MaxI(PT + 2, MinI(Y, PB - 3)));
      If R >= 0 Then
      Begin
        A := MinI(SelAnchor, VisLine[R]); B := MaxI(SelAnchor, VisLine[R]);
        If (A <> Wins[Cur].SelA) Or (B <> Wins[Cur].SelB) Then
        Begin
          Wins[Cur].SelA := A; Wins[Cur].SelB := B;
          InvalidatePane;
        End;
      End;
    End;
    Exit;
  End;
  K := TbAt(X, Y);
  H := '';
  If K >= 0 Then H := TbHint(TbCmd[K]);
  If H <> Hint Then
  Begin
    Hint := H;
    InvalidateStatus;
  End;
End;

Procedure MouseUp(X, Y : LongInt);
Var K : LongInt;
Begin
  If TbDown >= 0 Then
  Begin
    K := TbAt(X, Y);
    Dummy := WinSetCapture(HWND_DESKTOP, 0);
    If (K = TbDown) And TbEnabled(TbCmd[K]) Then Dummy := WinPostMsg(MainWnd, WM_COMMAND, TbCmd[K], 0);
    TbDown := -1; TbHot := -1;
    Invalidate;
    Exit;
  End;
  If SelDrag Then
  Begin
    SelDrag := False;
    Dummy := WinSetCapture(HWND_DESKTOP, 0);
    If SelMoved And (Wins[Cur].SelA >= 0) Then
    Begin
      CopyLines(Wins[Cur].SelA, Wins[Cur].SelB);
      Hint := IStr(Wins[Cur].SelB - Wins[Cur].SelA + 1) + ' ligne(s) copi'#130'e(s) dans le presse-papiers.';
      InvalidateStatus;
    End
    Else If Wins[Cur].SelA >= 0 Then
    Begin
      Wins[Cur].SelA := -1; Wins[Cur].SelB := -1;
      InvalidatePane;
    End;
  End;
  Dummy := WinSetFocus(HWND_DESKTOP, Inp);
End;

Procedure MouseDbl(X, Y : LongInt);
Var K : LongInt; S : String;
Begin
  If (Y >= TbH + SwH) And (Y < PT - 2) Then
  Begin
    If CurChan <> '' Then DoMenu(CM_TOPIC);
    Exit;
  End;
  K := NickRowAt(X, Y);
  If K >= 0 Then
  Begin
    DoCommand('QUERY ' + Wins[Cur].Nicks^[K].Nk);
    Exit;
  End;
  If (X < MX2 - SbW) And (Y >= PT) And (Y < PB) Then
  Begin
    S := WordAt(X, Y);
    If S = '' Then Exit;
    If (Copy(IrcLow(S), 1, 7) = 'http://') Or (Copy(IrcLow(S), 1, 8) = 'https://') Or
       (Copy(IrcLow(S), 1, 4) = 'www.') Then
    Begin
      If Copy(IrcLow(S), 1, 4) = 'www.' Then S := 'http://' + S;
      If Not RunExe('BROWSER.EXE', S) Then
        Dummy := Ask('Le Navigateur Web (BROWSER.EXE) est introuvable.', AppName, MB_OK Or MB_ICONWARNING);
      Wins[Cur].SelA := -1; Wins[Cur].SelB := -1;
    End
    Else If IsChan(S) Then DoCommand('JOIN ' + S)
    Else If Wins[Cur].Kind = WK_LIST Then
    Begin
      K := RowAt(Y);
      If K >= 0 Then
      Begin
        S := StripCodes(Copy(LineAt(Cur, VisLine[K]), 7, 255));
        S := Word1(S);
        If IsChan(S) Then DoCommand('JOIN ' + S);
      End;
    End;
  End;
End;

{ ==================================================================== }
{ Clavier                                                               }
{ ==================================================================== }

Function KeyDown(Fl, Ch, Vk : LongInt) : Boolean;
Var S : String; C : LongInt;
Begin
  KeyDown := True;
  If ((Fl And KC_VIRTUALKEY) <> 0) Then
  Begin
    If (Vk = PVK_NEWLINE) Or (Vk = PVK_ENTER) Then
    Begin
      S := InpText;
      InpSet('', 0);
      CompKey := '';
      If Cur >= 0 Then Wins[Cur].Scroll := 0;
      SyncScroll;
      DoInput(S);
      InvalidatePane;
      Exit;
    End;
    If (Vk = PVK_TAB) And ((Fl And (KC_SHIFT Or KC_CTRL Or KC_ALT)) = 0) Then
    Begin
      Complete;
      Exit;
    End;
    If Vk = PVK_UP Then
    Begin
      If HistPos > MaxI(0, HistN - 50) Then
      Begin
        Dec(HistPos);
        S := Hist[HistPos Mod 50];
        InpSet(S, Length(S));
      End;
      Exit;
    End;
    If Vk = PVK_DOWN Then
    Begin
      If HistPos < HistN Then Inc(HistPos);
      If HistPos < HistN Then S := Hist[HistPos Mod 50] Else S := '';
      InpSet(S, Length(S));
      Exit;
    End;
    If (Vk = PVK_PAGEUP) Or (Vk = PVK_PAGEDOWN) Then
    Begin
      If (Fl And KC_CTRL) <> 0 Then
      Begin
        If Vk = PVK_PAGEUP Then DoMenu(CM_PREVWIN) Else DoMenu(CM_NEXTWIN);
        Exit;
      End;
      C := MaxI(1, PaneRows - 2);
      If Vk = PVK_PAGEUP Then Wins[Cur].Scroll := MinI(Wins[Cur].Scroll + C, MaxI(0, Wins[Cur].LCount - 1))
      Else Wins[Cur].Scroll := MaxI(0, Wins[Cur].Scroll - C);
      SyncScroll;
      InvalidatePane;
      Exit;
    End;
    If Vk = PVK_ESC Then
    Begin
      InpSet('', 0);
      Exit;
    End;
    If Vk = PVK_F1 Then
    Begin
      OpenHelp;
      Exit;
    End;
    If Vk = PVK_F3 Then
    Begin
      Dummy := WinPostMsg(MainWnd, WM_CLOSE, 0, 0);
      Exit;
    End;
  End;
  If ((Fl And KC_CHAR) <> 0) Or (Ch <> 0) Then
  Begin
    If ((Fl And KC_ALT) <> 0) And (Ch >= Ord('1')) And (Ch <= Ord('9')) Then
    Begin
      If Ch - Ord('1') < WCount Then SetCur(Ch - Ord('1'));
      Exit;
    End;
    If (Fl And KC_CTRL) <> 0 Then
    Begin
      C := Ch;
      If (C >= 1) And (C <= 26) Then C := C + 96;
      C := C Or $20;
      If C = Ord('b') Then
      Begin
        InsertCode(#2);
        Exit;
      End;
      If C = Ord('k') Then
      Begin
        InsertCode(#3);
        Exit;
      End;
      If C = Ord('u') Then
      Begin
        InsertCode(#31);
        Exit;
      End;
      If C = Ord('r') Then
      Begin
        InsertCode(#22);
        Exit;
      End;
      If C = Ord('o') Then
      Begin
        InsertCode(#15);
        Exit;
      End;
    End;
  End;
  KeyDown := False;
End;

{ ==================================================================== }
{ Minuterie : latence, delais, reconnexion                              }
{ ==================================================================== }

Procedure OnTimer;
Var Now : LongInt;
Begin
  Now := MsCount;
  If (QuitAt <> 0) And (Now - QuitAt > 0) Then
  Begin
    QuitAt := 0;
    NetStop := True;
  End;
  If (NetPhase = 4) And Registered Then
  Begin
    { mesure de la latence toutes les 30 s }
    If (PingSentAt = 0) And (Now - LastPing >= 30000) Then
    Begin
      PingSentAt := Now; LastPing := Now;
      Raw('PING :LAG' + IStr(Now));
    End
    Else If (PingSentAt <> 0) And (Now - PingSentAt > 90000) Then PingSentAt := 0;
    If Now - LastRecv > 240000 Then
    Begin
      Info(0, 4, 'Le serveur ne r'#130'pond plus depuis 4 minutes.');
      LastRecv := Now;
      NetStop := True;
      UserQuit := False;
    End;
  End;
  If (ReconnAt <> 0) And (NetPhase = 0) Then
  Begin
    If Now - ReconnAt >= 0 Then
    Begin
      ReconnAt := 0;
      StartConnect;
    End
    Else InvalidateStatus;
  End;
  If (Hint <> '') And (TbDown < 0) And (Pos('copi', Hint) > 0) Then
  Begin
    Hint := '';
    InvalidateStatus;
  End;
End;

{ ==================================================================== }
{ Fenetre principale                                                    }
{ ==================================================================== }

Function MainProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var X, Y, Id, Cmd, Pos0 : LongInt;
Begin
  MainProc := 0;
  Case Msg Of
    WM_PAINT : PaintAll(H);
    WM_ERASEBACKGROUND : MainProc := 0;
    WM_SIZE :
      If Inp <> 0 Then
      Begin
        Layout;
        SyncScroll;
        Invalidate;
      End;
    WM_COMMAND : DoMenu(Lo16(Mp1));
    WM_CONTROL : ;
    WM_TIMER : OnTimer;
    WM_IRCDATA : If Mp2 = NetGen Then ProcessInput;
    WM_IRCNET :
      If Mp2 = NetGen Then
        Case Mp1 Of
          1, 2, 3 :
            Begin
              NetPhase := Mp1;
              If Mp1 = 3 Then Info(0, 3, 'N'#130'gociation TLS...');
              InvalidateStatus;
            End;
          4 : NetOpened;
          5 :
            Begin
              { donnees restantes, puis fermeture }
              ProcessInput;
              NetClosed;
            End;
        End;
    WM_VSCROLL :
      Begin
        Id := Lo16(Mp1); Cmd := Hi16(Mp2); Pos0 := S16(Mp2);
        { molette : la liste des utilisateurs si le pointeur est dessus }
        If (Id = 0) And NickOn And (LastMX >= NX) Then Id := 11;
        If Id = 11 Then
        Begin
          Case Cmd Of
            SB_LINEUP : Dec(Wins[Cur].NTop, 3);
            SB_LINEDOWN : Inc(Wins[Cur].NTop, 3);
            SB_PAGEUP : Dec(Wins[Cur].NTop, NickRows);
            SB_PAGEDOWN : Inc(Wins[Cur].NTop, NickRows);
            SB_SLIDERTRACK, SB_SLIDERPOSITION : Wins[Cur].NTop := Pos0;
          End;
          If Wins[Cur].NTop < 0 Then Wins[Cur].NTop := 0;
          SyncScroll;
          InvalidateNicks;
        End
        Else
        Begin
          Case Cmd Of
            SB_LINEUP : Inc(Wins[Cur].Scroll, 3);
            SB_LINEDOWN : Dec(Wins[Cur].Scroll, 3);
            SB_PAGEUP : Inc(Wins[Cur].Scroll, PaneRows - 2);
            SB_PAGEDOWN : Dec(Wins[Cur].Scroll, PaneRows - 2);
            SB_SLIDERTRACK, SB_SLIDERPOSITION : Wins[Cur].Scroll := Wins[Cur].LCount - 1 - Pos0;
          End;
          If Wins[Cur].Scroll > Wins[Cur].LCount - 1 Then Wins[Cur].Scroll := Wins[Cur].LCount - 1;
          If Wins[Cur].Scroll < 0 Then Wins[Cur].Scroll := 0;
          SyncScroll;
          InvalidatePane;
        End;
      End;
    WM_BUTTON1DOWN, WM_BUTTON2DOWN :
      Begin
        X := S16(Mp1); Y := CH - 1 - S16(Mp1 Shr 16);
        If Msg = WM_BUTTON1DOWN Then MouseDown(X, Y, 1) Else MouseDown(X, Y, 2);
        MainProc := 1;
      End;
    WM_BUTTON1UP :
      Begin
        X := S16(Mp1); Y := CH - 1 - S16(Mp1 Shr 16);
        MouseUp(X, Y);
        MainProc := 1;
      End;
    WM_BUTTON1DBLCLK :
      Begin
        X := S16(Mp1); Y := CH - 1 - S16(Mp1 Shr 16);
        MouseDbl(X, Y);
        Dummy := WinSetFocus(HWND_DESKTOP, Inp);
        MainProc := 1;
      End;
    WM_MOUSEMOVE :
      Begin
        X := S16(Mp1); Y := CH - 1 - S16(Mp1 Shr 16);
        LastMX := X;
        MouseMove(X, Y);
        MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
      End;
    WM_CHAR :
      Begin
        If ((Lo16(Mp1) And KC_KEYUP) = 0) And KeyDown(Lo16(Mp1), Lo16(Mp2), Hi16(Mp2)) Then MainProc := 1
        Else MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
      End;
    WM_SETFOCUS :
      If (Mp2 <> 0) And (Inp <> 0) Then Dummy := WinPostMsg(H, WM_USER + 9, 0, 0);
    { focus rendu a la ligne de saisie, sauf pendant une boite (le focus
      reste a la boite ; elle ne doit pas passer derriere la fenetre) }
    WM_USER + 9 : If DlgFrm = 0 Then Dummy := WinSetFocus(HWND_DESKTOP, Inp);
    WM_CLOSE :
      Begin
        If Registered Then Disconnect('')
        Else NetStop := True;
        Dummy := WinPostMsg(H, WM_QUIT, 0, 0);
      End;
  Else
    MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

{ ==================================================================== }
{ Programme principal                                                   }
{ ==================================================================== }

Var
  Fl, Sw, Sh, Fw, Fh, T : LongInt;

BEGIN
  Hab := WinInitialize(0);
  Hmq := WinCreateMsgQueue(Hab, 0);
  NetSem := 0;
  Dummy := DosCreateMutexSem(0, LongInt(@NetSem), 0, 0);
  InQ := NewMem(InSize + 16); OutQ := NewMem(OutSize + 16);
  NetRBuf := NewMem(20000); NetSBuf := NewMem(1100);
  WorkBuf := NewMem(65600); DecBuf := NewMem(1200);
  Frame := 0; MainWnd := 0; Inp := 0; MenuBar := 0; PopH := 0;
  TbDown := -1; TbHot := -1; ListWin := -1; SelX0 := -1; LastMX := 0;
  LoadOptions;
  FindAppDir;
  ResetServerState;
  WCount := 0; Cur := 0;
  Dummy := WinNew(WK_STATUS, '');
  { CS_SIZEREDRAW (4) : tout redessiner quand la taille change }
  Dummy := WinRegisterClass(Hab, Z('IrcMain'), LongInt(@MainProc), 4, 0);
  Dummy := WinRegisterClass(Hab, Z('IrcDlg'), LongInt(@DlgProc), 0, 0);
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_SIZEBORDER Or FCF_MINBUTTON Or FCF_MAXBUTTON Or FCF_TASKLIST;
  PutZ(LongInt(@NameZ2), 'IrcMain');
  Frame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), LongInt(@NameZ2), Z(AppName), WS_CLIPCHILDREN,
                              0, 0, LongInt(@MainWnd));
  If Frame = 0 Then Dummy := DosExit(1, 1);
  Inp := WinCreateWindow(MainWnd, WC_ENTRYFIELD, Z(''), WS_VISIBLE Or ES_AUTOSCROLL Or ES_MARGIN Or WS_TABSTOP,
                         4, 22, 300, 22, MainWnd, HWND_TOP, 20, 0, 0);
  Dummy := WinSendMsg(Inp, EM_SETTEXTLIMIT, 255, 0);
  MsgSb := WinCreateWindow(MainWnd, WC_SCROLLBAR, 0, WS_VISIBLE Or SBS_VERT, 0, 0, SbW, 100, MainWnd, HWND_TOP,
                           10, 0, 0);
  NickSb := WinCreateWindow(MainWnd, WC_SCROLLBAR, 0, WS_VISIBLE Or SBS_VERT, 0, 0, SbW, 100, MainWnd, HWND_TOP,
                            11, 0, 0);
  BuildMenuBar;
  Sw := WinQuerySysValue(HWND_DESKTOP, SV_CXSCREEN); Sh := WinQuerySysValue(HWND_DESKTOP, SV_CYSCREEN);
  Fw := MinI(Sw, 820); Fh := MinI(Sh, 600);
  If Sw > 640 Then Fh := MinI(Sh - 40, 600);
  Dummy := WinSetWindowPos(Frame, HWND_TOP, (Sw - Fw) Div 2, MaxI(0, (Sh - Fh) Div 2), Fw, Fh,
                           SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE);
  Layout;
  Info(0, 12, CB + 'Client IRC d''OS2-Zero 1.0' + CB);
  Info(0, -1, 'Fichier, Connexion (ou la barre d''outils) pour vous connecter '#133' un r'#130'seau IRC ;');
  Info(0, -1, 'tapez /help pour la liste des commandes, /server h'#147'te [port] pour un autre serveur.');
  If OptLog Then Info(0, 14, 'Journaux : ' + LogDir);
  SyncScroll;
  UpdateTitle;
  RebuildWinMenu;
  UpdateMenus;
  Dummy := WinStartTimer(Hab, MainWnd, 1, 1000);
  Dummy := WinSetFocus(HWND_DESKTOP, Inp);
  Dummy := WinPostMsg(MainWnd, WM_COMMAND, CM_CONNECT, 0);
  While WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) <> 0 Do Dummy := WinDispatchMsg(Hab, LongInt(@Qmsg));
  { QUIT envoye : on laisse la tache le transmettre (2 s au plus) }
  T := 0;
  While NetAlive And (T < 100) Do
  Begin
    If T = 75 Then NetStop := True;
    Dummy := DosSleep(20);
    Inc(T);
  End;
  NetStop := True;
  Dummy := DosSleep(100);
  Dummy := WinDestroyWindow(Frame);
  Dummy := WinDestroyMsgQueue(Hmq);
  Dummy := WinTerminate(Hab);
  Dummy := DosExit(1, 0);
END.
