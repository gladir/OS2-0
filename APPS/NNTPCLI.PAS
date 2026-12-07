{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: NNTPCLI - Client Usenet (NNTP) d'OS2-Zero, lecteur de
  forums de discussion (newsgroups), application de Presentation Manager
  du dossier Outils reseau.
}

Program NNTPCLI;

{$R-,S-,I-}

{ Compilation : OS2PC APPS\NNTPCLI.PAS NNTPCLI.EXE

  Bureau, dossier Outils reseau, Client Usenet.

  Protocole (NNTP : RFC 3977, RFC 4643, RFC 2980 ; articles : RFC 5536,
  RFC 5322, MIME RFC 2045 a 2047, RFC 3676) :
  - connexion TCP (port 119) ou chiffree par TLS (NNTPS, port 563,
    TLS32.DLL : TLS 1.3 ou TLS 1.2) ;
  - accueil 200 (envoi permis) ou 201 (lecture seule), CAPABILITIES,
    MODE READER quand le serveur l'annonce, authentification AUTHINFO
    USER / PASS au debut (si un compte est donne) ou a la demande du
    serveur (480 : la commande est reprise apres 281) ;
  - LIST ACTIVE : la liste de tous les groupes (nom, premier et dernier
    article, statut : y envoi permis, m modere, n lecture seule) ;
    LIST NEWSGROUPS : les descriptions des groupes trouves ;
  - GROUP : nombre d'articles, premier et dernier numero ; les groupes
    abonnes sont tous interroges a la connexion (nombre de non lus) ;
  - OVER (ou XOVER pour les vieux serveurs) : la vue d'ensemble des
    derniers articles du groupe (sujet, auteur, date, Message-ID,
    References, octets, lignes) recue et classee au fil de l'arrivee ;
  - ARTICLE (par numero ou par <Message-ID>), POST (340, puis l'article
    termine par un point seul, 240 accepte), DATE pour garder la
    connexion vivante, QUIT ;
  - les commandes partent une a une dans une file ; une connexion fermee
    par le serveur (inactivite) est rouverte d'elle-meme a la commande
    suivante, et le groupe courant est choisi de nouveau.

  Lecture :
  - vue a trois volets d'OS/2 : groupes abonnes (nombre de non lus),
    liste des articles (en fils de discussion d'apres References, avec
    retrait, ou a plat ; tri par date, numero, sujet ou auteur ; en-tetes
    de colonnes cliquables), article ;
  - decodage MIME : quoted-printable, base64, multipart (la premiere
    partie text/plain est affichee, les autres sont des pieces jointes),
    format=flowed, jeux de caracteres UTF-8, ISO-8859-1/15, windows-1252
    vers la page de codes 850 ; en-tetes encodes (=?UTF-8?B?...?=) ;
    pieces jointes uuencode des forums binaires ;
  - citations colorees selon leur profondeur (> >> >>>), signature (apres
    -- ) en gris, adresses http(s):// ouvertes par un double clic dans le
    Navigateur Web d'OS2-Zero, <Message-ID> ouvert par un double clic ;
  - marques lu / non lu tenues en plages (comme le fichier .newsrc des
    lecteurs Unix) dans C:\RESEAU\NEWS\<serveur>.RC ; article lu des
    qu'il est affiche ; groupe ou fil marque comme lu ; masquer les lus ;
  - touches : N ou Espace (suivant non lu, Espace fait d'abord defiler
    l'article), P (precedent), T (fil suivant), M (lu / non lu), K (fil
    lu), R (repondre), Ctrl+N (nouvel article), F5 (actualiser), Tab
    (volet suivant), fleches, Pg.Prec / Pg.Suiv.

  Ecriture :
  - fenetre de redaction avec Groupes, Sujet, et un editeur de texte
    (coupure des lignes a 72 colonnes, presse-papiers, citations
    colorees) ; reponse : Re:, References, Groupes ou Followup-To, texte
    cite precede de "X a ecrit :" ; signature ajoutee apres -- ;
  - article envoye en text/plain; charset=UTF-8 (8bit), en-tetes encodes
    selon la RFC 2047 si besoin, lignes commencant par un point doublees ;
  - annulation (Control: cancel) de ses propres articles.

  API d'OS/2 utilisees :
  - PMWIN : WinCreateStdWindow (fenetre principale, fenetre de
    redaction, boites de dialogue), WinRegisterClass (volets dessines,
    editeur, liste des groupes), WinCreateWindow (WC_ENTRYFIELD,
    WC_SCROLLBAR, WC_BUTTON, WC_STATIC, WC_COMBOBOX), WinCreateMenu,
    WinPopupMenu (menus contextuels de chaque volet), MM_SETITEMATTR,
    WinStartTimer, WinPostMsg (la tache reseau previent l'interface),
    WinMessageBox, presse-papiers (CF_TEXT) ;
  - PMGPI : GpiCreateLogColorTable (couleurs RVB), GpiBox, GpiLine,
    GpiCharStringAt (police 8 x 16) ;
  - DOSCALLS : DosCreateThread (une tache pour le reseau), semaphore
    d'exclusion (DosCreateMutexSem...) qui protege les files d'octets,
    DosAllocMem (articles, listes), DosOpen / DosRead / DosWrite (marques
    de lecture, articles et pieces jointes enregistres), DosCreateDir,
    DosQuerySysInfo, DosExecPgm (Navigateur Web) ;
  - TCPIP32 : sock_init, gethostbyname, inet_addr, socket, connect, send,
    recv, select, soclose ; TLS32 : TLSOPEN, TLSSEND, TLSRECV, TLSCLOSE,
    TLSERROR, TLSINFO, TLSPENDING ;
  - PMMERGE : PrfQueryProfileString / PrfWriteProfileString : reglages
    dans OS2.INI (application PM_NewsClient). Le mot de passe n'est
    jamais enregistre. }

Const
  { messages de PM }
  WM_CREATE = $0001; WM_DESTROY = $0002; WM_SIZE = $0007; WM_SETFOCUS = $000F;
  WM_COMMAND = $0020; WM_PAINT = $0023; WM_TIMER = $0024; WM_CLOSE = $0029;
  WM_QUIT = $002A; WM_CONTROL = $0030; WM_VSCROLL = $0031;
  WM_ERASEBACKGROUND = $004F;
  WM_MOUSEMOVE = $0070; WM_BUTTON1DOWN = $0071; WM_BUTTON1UP = $0072;
  WM_BUTTON1DBLCLK = $0073; WM_BUTTON2DOWN = $0074; WM_BUTTON2UP = $0075;
  WM_CHAR = $007A; WM_USER = $1000;
  WM_NNDATA = WM_USER + 1;             { donnees recues (tache reseau) }
  WM_NNNET = WM_USER + 2;              { etat de la connexion }
  WM_NNMORE = WM_USER + 3;             { suite du traitement des donnees }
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
  MM_QUERYITEM = $0182; MM_SETITEMATTR = $0192;
  SV_CXSCREEN = 20; SV_CYSCREEN = 21;
  { boites de message }
  MB_OK = 0; MB_OKCANCEL = 1; MB_YESNO = 4; MB_YESNOCANCEL = 3;
  MB_ICONQUESTION = $10; MB_ICONWARNING = $20; MB_ICONINFO = $30;
  MB_ICONERROR = $40; MB_MOVEABLE = $4000;
  MBID_OK = 1; MBID_CANCEL = 2; MBID_YES = 6; MBID_NO = 7;
  { clavier }
  KC_CHAR = 1; KC_VIRTUALKEY = 2; KC_SCANCODE = 4; KC_SHIFT = 8; KC_CTRL = $10;
  KC_ALT = $20; KC_KEYUP = $40;
  PVK_BACKSPACE = $05; PVK_TAB = $06; PVK_BACKTAB = $07; PVK_NEWLINE = $08;
  PVK_ESC = $0F; PVK_SPACE = $10; PVK_PAGEUP = $11; PVK_PAGEDOWN = $12; PVK_END = $13;
  PVK_HOME = $14; PVK_LEFT = $15; PVK_UP = $16; PVK_RIGHT = $17;
  PVK_DOWN = $18; PVK_INSERT = $1A; PVK_DELETE = $1B; PVK_ENTER = $1E;
  PVK_F1 = $20; PVK_F3 = $22; PVK_F5 = $24;
  { couleurs (RVB) }
  ClrFace = $CCCCCC; ClrShadow = $808080; ClrHi = $FFFFFF; ClrDark = 0;
  ClrNavy = $000080; ClrWhite = $FFFFFF; ClrMaroon = $800000; ClrRed = $FF0000;
  ClrBlue = $0000FF; ClrGreen = $008000; ClrTeal = $008080; ClrOlive = $808000;
  ClrPurple = $800080; ClrSel = $000080; ClrGray = $808080; ClrLight = $E8E8E8;
  { commandes des menus }
  CM_CONNECT = 100; CM_DISCONNECT = 101; CM_SAVEART = 102; CM_SAVEATT = 103;
  CM_FOLDER = 104; CM_EXIT = 105;
  CM_COPY = 120; CM_COPYART = 121; CM_SELALL = 122; CM_FIND = 123; CM_FINDNEXT = 124;
  CM_COPYURL = 125;
  CM_TOOLBAR = 140; CM_THREADS = 141; CM_HIDEREAD = 142; CM_SORTDATE = 143;
  CM_SORTNUM = 144; CM_SORTSUBJ = 145; CM_SORTFROM = 146; CM_SORTDESC = 147;
  CM_ALLHDR = 148; CM_SOURCE = 149; CM_QUOTECLR = 150;
  CM_SUBSCRIBE = 160; CM_REFRESH = 161; CM_REFRESHALL = 162; CM_GRPREAD = 163;
  CM_GRPUNREAD = 164; CM_UNSUB = 165; CM_OLDER = 166; CM_GRPINFO = 167;
  CM_NEWART = 180; CM_REPLY = 181; CM_NEXTUNREAD = 182; CM_PREVUNREAD = 183;
  CM_NEXTTHREAD = 184; CM_TOGGLEREAD = 185; CM_THREADREAD = 186; CM_BYMSGID = 187;
  CM_CANCELART = 188; CM_NEXTART = 189; CM_PREVART = 190; CM_REPLYQUOTE = 191;
  CM_PREFS = 210; CM_IDENTITY = 211;
  CM_HELPUSE = 300; CM_HELPKEYS = 301; CM_ABOUT = 302;
  { sous-menus de la barre }
  SM_FILE = 900; SM_EDIT = 901; SM_VIEW = 902; SM_GROUP = 903; SM_ART = 904;
  SM_OPT = 905; SM_HELP = 906;
  IniApp = 'PM_NewsClient';
  AppName = 'Client Usenet';
  AppVer = 'OS2-Zero Client Usenet 1.0';
  { tailles }
  MaxGroups = 300;                     { groupes abonnes }
  MaxRng = 96;                         { plages d'articles lus par groupe }
  MaxArt = 3000;                       { articles d'un groupe en memoire }
  MaxAct = 50000;                      { groupes de la liste du serveur }
  MaxLn = 12000;                       { lignes de l'article affiche }
  MaxRows = 30000;                     { rangees apres retour a la ligne }
  MaxAtt = 32;                         { pieces jointes d'un article }
  ArtSize = 2097152;                   { article recu (octets) }
  TextSize = 1048576;                  { texte de l'article decode (page 850) }
  InSize = 262144;                     { file des octets recus }
  OutSize = 300000;                    { file des octets a envoyer }
  PostSize = 262144;                   { article a envoyer }
  EdMax = 2000;                        { lignes de l'editeur }
  SbW = 16;
  ChW = 8; ChH = 16;                   { police 8 x 16 }

Type
  PByt = ^Byte;
  PLng = ^LongInt;
  TGroup = Record
    Name : String[79];
    Lo, Hi, Cnt, Unread : LongInt;     { reponse a GROUP }
    Known : Boolean;
    RN : LongInt;                      { plages lues [RA..RB] }
    RA, RB : Array[0..MaxRng - 1] Of LongInt;
  End;
  TGroups = Array[0..MaxGroups - 1] Of TGroup;
  PGroups = ^TGroups;
  TArt = Record
    Num : LongInt;
    Subj : String[99];
    From : String[47];                 { nom affiche }
    Addr : String[63];                 { adresse electronique }
    Dt : String[14];                   { jj/mm/aa hh:mm }
    Key : LongInt;                     { minutes depuis 1970 (UTC) }
    Mid : String[79];
    Ref : String[79];                  { dernier Message-ID de References }
    Lines, Bytes : LongInt;
    Parent, Child, Next, Depth, Thr : LongInt;
    Fl : LongInt;                      { 1 lu, 2 article d'un fil non lu }
  End;
  TArts = Array[0..MaxArt - 1] Of TArt;
  PArts = ^TArts;
  TAct = Record
    Name : String[79];
    Lo, Hi : LongInt;
    St : Char;                         { y, m, n... }
    Desc : String[59];
  End;
  TActs = Array[0..MaxAct - 1] Of TAct;
  PActs = ^TActs;
  TEdLine = String[255];
  TEdLines = Array[0..EdMax - 1] Of TEdLine;
  PEdLines = ^TEdLines;
  TLngs = Array[0..MaxRows - 1] Of LongInt;
  PLngs = ^TLngs;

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
  Frame, MainWnd, GrpSb, HdrSb, ArtSb : LongInt;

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


{ texte (octets A, longueur N) -> page 850 dans Dst ; rend la longueur.
  Cs : 0 automatique (UTF-8 s'il est valide, sinon windows-1252),
  1 UTF-8, 2 Latin-1 / windows-1252 }
Function DecodeCs(A, N, Dst, Max, Cs : LongInt) : LongInt;
Var I, B, U, Need, L, C : LongInt; Ok : Boolean;
Begin
  Ok := True;
  If Cs = 2 Then Ok := False
  Else If Cs = 0 Then
  Begin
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
  End;
  L := 0; I := 0;
  While (I < N) And (L < Max) Do
  Begin
    B := PByt(A + I)^;
    Inc(I);
    If B < $80 Then C := B
    Else If Not Ok Then
    Begin
      If B >= 160 Then C := L850[B]
      Else If (B = $91) Or (B = $92) Then C := 39
      Else If (B = $93) Or (B = $94) Then C := 34
      Else If (B = $96) Or (B = $97) Then C := 45
      Else If B = $85 Then C := 46
      Else If B = $80 Then C := 69
      Else If B = $9C Then C := 111
      Else If B = $8C Then C := 79
      Else C := 63;
    End
    Else If (B And $C0) = $80 Then C := 63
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
  DecodeCs := L;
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

{ ==================================================================== }
{ Chaines, recherche, motifs                                            }
{ ==================================================================== }

Function LowS(S : String) : String;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do
    If (S[K] >= 'A') And (S[K] <= 'Z') Then S[K] := Chr(Ord(S[K]) + 32);
  LowS := S;
End;

{ lettres accentuees de la page 850 -> lettre simple (tri, recherche) }
Function Fold(C : Char) : Char;
Var B : LongInt; R : Char;
Begin
  B := Ord(C);
  R := C;
  If (B >= 65) And (B <= 90) Then R := Chr(B + 32)
  Else If B >= 128 Then
    Case B Of
      130, 136, 137, 138, 144, 210, 211, 212 : R := 'e';
      131, 132, 133, 134, 160, 142, 143, 181, 182, 183, 198, 199 : R := 'a';
      135, 128 : R := 'c';
      139, 140, 141, 161, 214, 215, 216, 222 : R := 'i';
      147, 148, 149, 162, 153, 224, 226, 227, 228, 229 : R := 'o';
      150, 151, 163, 129, 154, 233, 234, 235 : R := 'u';
      164, 165 : R := 'n';
      152, 236, 237 : R := 'y';
    End;
  Fold := R;
End;

Function FoldS(S : String) : String;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do S[K] := Fold(S[K]);
  FoldS := S;
End;

{ position de Sub dans S sans distinction de casse ni d'accents }
Function PosCI(Sub, S : String) : LongInt;
Begin
  PosCI := Pos(FoldS(Sub), FoldS(S));
End;

Function StartsCI(S, Pre : String) : Boolean;
Begin
  StartsCI := LowS(Copy(S, 1, Length(Pre))) = LowS(Pre);
End;

{ masque avec * et ? (sans distinction de casse) }
Function WildMatch(M, S : String) : Boolean;
Var Mi, Si, Star, Mark : LongInt;
Begin
  M := LowS(M); S := LowS(S);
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

{ filtre de la liste des groupes : motif (* ?) ou morceau du nom }
Function FilterMatch(F, S : String) : Boolean;
Begin
  If F = '' Then FilterMatch := True
  Else If (Pos('*', F) > 0) Or (Pos('?', F) > 0) Then FilterMatch := WildMatch(F, S)
  Else FilterMatch := Pos(LowS(F), LowS(S)) > 0;
End;

{ sujet sans les Re: (et Re[2]:, AW:, Sv:) du debut, pour le tri }
Function BaseSubj(S : String) : String;
Var Again : Boolean; K : LongInt;
Begin
  Repeat
    Again := False;
    S := TrimS(S);
    If StartsCI(S, 're:') Or StartsCI(S, 'aw:') Or StartsCI(S, 'sv:') Or StartsCI(S, 'tr:') Then
    Begin
      Delete(S, 1, 3);
      Again := True;
    End
    Else If StartsCI(S, 're[') Then
    Begin
      K := Pos(']:', S);
      If (K > 0) And (K < 8) Then
      Begin
        Delete(S, 1, K + 1);
        Again := True;
      End;
    End;
  Until Not Again;
  BaseSubj := S;
End;

{ ==================================================================== }
{ Codages des articles : base64, quoted-printable, RFC 2047, uuencode  }
{ ==================================================================== }

Function B64Val(B : LongInt) : LongInt;
Begin
  If (B >= 65) And (B <= 90) Then B64Val := B - 65
  Else If (B >= 97) And (B <= 122) Then B64Val := B - 71
  Else If (B >= 48) And (B <= 57) Then B64Val := B + 4
  Else If B = 43 Then B64Val := 62
  Else If B = 47 Then B64Val := 63
  Else B64Val := -1;
End;

{ base64 (Src, N) -> octets a Dst ; rend le nombre d'octets }
Function B64Dec(Src, N, Dst : LongInt) : LongInt;
Var I, V, Acc, Bits, L : LongInt;
Begin
  L := 0; Acc := 0; Bits := 0;
  For I := 0 To N - 1 Do
  Begin
    V := B64Val(PByt(Src + I)^);
    If V >= 0 Then
    Begin
      Acc := ((Acc Shl 6) Or V) And $FFFFFF;
      Bits := Bits + 6;
      If Bits >= 8 Then
      Begin
        Bits := Bits - 8;
        PByt(Dst + L)^ := (Acc Shr Bits) And 255;
        Inc(L);
      End;
    End
    Else If PByt(Src + I)^ = 61 Then
    Begin
      { '=' : fin des donnees }
      Acc := 0; Bits := 0;
    End;
  End;
  B64Dec := L;
End;

Function HexV(B : LongInt) : LongInt;
Begin
  If (B >= 48) And (B <= 57) Then HexV := B - 48
  Else If (B >= 65) And (B <= 70) Then HexV := B - 55
  Else If (B >= 97) And (B <= 102) Then HexV := B - 87
  Else HexV := -1;
End;

{ quoted-printable -> octets ; Hdr : '_' vaut une espace (RFC 2047) }
Function QpDec(Src, N, Dst : LongInt; Hdr : Boolean) : LongInt;
Var I, L, B, H1, H2 : LongInt;
Begin
  L := 0; I := 0;
  While I < N Do
  Begin
    B := PByt(Src + I)^;
    If (B = 61) And (I + 2 < N + 1) Then
    Begin
      If I + 1 >= N Then
        I := N
      Else If (PByt(Src + I + 1)^ = 13) Or (PByt(Src + I + 1)^ = 10) Then
      Begin
        { coupure douce }
        Inc(I);
        If PByt(Src + I)^ = 13 Then Inc(I);
        If (I < N) And (PByt(Src + I)^ = 10) Then Inc(I);
      End
      Else
      Begin
        If I + 2 < N Then H2 := HexV(PByt(Src + I + 2)^) Else H2 := -1;
        H1 := HexV(PByt(Src + I + 1)^);
        If (H1 >= 0) And (H2 >= 0) Then
        Begin
          PByt(Dst + L)^ := H1 * 16 + H2;
          Inc(L);
          I := I + 3;
        End
        Else
        Begin
          PByt(Dst + L)^ := B;
          Inc(L); Inc(I);
        End;
      End;
    End
    Else
    Begin
      If Hdr And (B = 95) Then B := 32;
      PByt(Dst + L)^ := B;
      Inc(L); Inc(I);
    End;
  End;
  QpDec := L;
End;

{ nom d'un jeu de caracteres -> 0 auto, 1 UTF-8, 2 Latin-1 }
Function CsCode(S : String) : LongInt;
Begin
  S := LowS(TrimS(S));
  If (S = 'utf-8') Or (S = 'utf8') Then CsCode := 1
  Else If (Copy(S, 1, 8) = 'iso-8859') Or (S = 'windows-1252') Or (S = 'cp1252') Or (S = 'latin1')
       Or (S = 'iso8859-1') Or (S = 'latin-1') Or (S = 'iso_8859-1') Then CsCode := 2
  Else CsCode := 0;
End;

Var
  HdTmp : Array[0..2047] Of Byte;
  HdOut : Array[0..2047] Of Byte;

{ valeur d'en-tete (octets A, N) -> texte en page 850 : mots encodes de
  la RFC 2047 (=?jeu?B?...?= ou =?jeu?Q?...?=), octets 8 bits (UTF-8 ou
  Latin-1) ; les blancs entre deux mots encodes disparaissent }
Function DecHdrA(A, N : LongInt) : String;
Var I, J, K, L, Q1, Q2, E, LAfter, Cs, M, RunEnd : LongInt;
    Enc : Char; Ok, LastEnc, GapWs : Boolean; R : String;
Begin
  L := 0; I := 0; LastEnc := False; LAfter := 0; GapWs := True;
  While (I < N) And (L < 1800) Do
  Begin
    Ok := False;
    If (I + 1 < N) And (PByt(A + I)^ = 61) And (PByt(A + I + 1)^ = 63) Then
    Begin
      { =?jeu?X?texte?= }
      Q1 := I + 2;
      While (Q1 < N) And (PByt(A + Q1)^ <> 63) And (PByt(A + Q1)^ > 32) Do Inc(Q1);
      If (Q1 + 2 < N) And (PByt(A + Q1)^ = 63) And (PByt(A + Q1 + 2)^ = 63) Then
      Begin
        Enc := UpCase(Chr(PByt(A + Q1 + 1)^));
        Q2 := Q1 + 3;
        E := -1;
        While (Q2 + 1 < N) And (E < 0) Do
        Begin
          If (PByt(A + Q2)^ = 63) And (PByt(A + Q2 + 1)^ = 61) Then E := Q2
          Else If PByt(A + Q2)^ <= 32 Then Q2 := N
          Else Inc(Q2);
        End;
        If (E > 0) And ((Enc = 'B') Or (Enc = 'Q')) Then
        Begin
          R := '';
          For K := I + 2 To Q1 - 1 Do
            If Length(R) < 40 Then R := R + Chr(PByt(A + K)^);
          K := Pos('*', R);            { langue (RFC 2231) }
          If K > 0 Then R := Copy(R, 1, K - 1);
          Cs := CsCode(R);
          If Enc = 'B' Then M := B64Dec(A + Q1 + 3, E - Q1 - 3, LongInt(@HdTmp))
          Else M := QpDec(A + Q1 + 3, E - Q1 - 3, LongInt(@HdTmp), True);
          If LastEnc And GapWs Then L := LAfter;
          L := L + DecodeCs(LongInt(@HdTmp), M, LongInt(@HdOut) + L, 1900 - L, Cs);
          LAfter := L;
          LastEnc := True; GapWs := True;
          I := E + 2;
          Ok := True;
        End;
      End;
    End;
    If Not Ok Then
    Begin
      { suite de texte ordinaire jusqu'au prochain =? }
      RunEnd := I + 1;
      While (RunEnd < N) And Not ((PByt(A + RunEnd)^ = 61) And (RunEnd + 1 < N) And (PByt(A + RunEnd + 1)^ = 63)) Do
        Inc(RunEnd);
      GapWs := True;
      For J := I To RunEnd - 1 Do
        If PByt(A + J)^ > 32 Then GapWs := False;
      If Not GapWs Then LastEnc := False;
      L := L + DecodeCs(A + I, RunEnd - I, LongInt(@HdOut) + L, 1900 - L, 0);
      I := RunEnd;
    End;
  End;
  R := '';
  For K := 0 To L - 1 Do
    If Length(R) < 255 Then
    Begin
      If HdOut[K] < 32 Then R := R + ' ' Else R := R + Chr(HdOut[K]);
    End;
  DecHdrA := R;
End;

Function DecHdr(S : String) : String;
Var B : Array[0..259] Of Byte; K : LongInt;
Begin
  For K := 1 To Length(S) Do B[K - 1] := Ord(S[K]);
  DecHdr := DecHdrA(LongInt(@B), Length(S));
End;

{ "Nom <adresse>", "adresse (Nom)" ou "adresse" }
Procedure SplitFrom(S : String; Var Nm, Ad : String);
Var A, B : LongInt;
Begin
  S := TrimS(S);
  Nm := ''; Ad := '';
  A := Pos('<', S); B := Pos('>', S);
  If (A > 0) And (B > A) Then
  Begin
    Ad := Copy(S, A + 1, B - A - 1);
    Nm := TrimS(Copy(S, 1, A - 1));
  End
  Else
  Begin
    A := Pos('(', S); B := Pos(')', S);
    If (A > 0) And (B > A) Then
    Begin
      Nm := TrimS(Copy(S, A + 1, B - A - 1));
      Ad := TrimS(Copy(S, 1, A - 1));
    End
    Else Ad := S;
  End;
  If (Length(Nm) >= 2) And (Nm[1] = '"') And (Nm[Length(Nm)] = '"') Then Nm := Copy(Nm, 2, Length(Nm) - 2);
  Nm := TrimS(Nm);
  If Nm = '' Then
  Begin
    A := Pos('@', Ad);
    If A > 1 Then Nm := Copy(Ad, 1, A - 1) Else Nm := Ad;
  End;
End;

{ ---- dates (RFC 5322) ---- }

Function DaysCivil(Y, M, D : LongInt) : LongInt;
Var Era, Yoe, Doy, Doe : LongInt;
Begin
  If M <= 2 Then Dec(Y);
  Era := Y Div 400;
  Yoe := Y - Era * 400;
  If M > 2 Then Doy := (153 * (M - 3) + 2) Div 5 + D - 1
  Else Doy := (153 * (M + 9) + 2) Div 5 + D - 1;
  Doe := Yoe * 365 + Yoe Div 4 - Yoe Div 100 + Doy;
  DaysCivil := Era * 146097 + Doe - 719468;
End;

Const
  MonNames : String[36] = 'janfebmaraprmayjunjulaugsepoctnovdec';

{ "Wed, 02 Dec 2026 14:03:11 +0100" -> cle (minutes UTC depuis 1970),
  Disp : "02/12/26 14:03" }
Function ParseDate(S : String; Var Disp : String) : LongInt;
Var W : String; D, M, Y, Hh, Mi, Z, K, V, E : LongInt; HaveT : Boolean;
Begin
  D := 0; M := 0; Y := 0; Hh := 0; Mi := 0; Z := 0; HaveT := False;
  For K := 1 To Length(S) Do
    If S[K] = ',' Then S[K] := ' ';
  While S <> '' Do
  Begin
    W := Word1(S);
    If W = '' Then Break;
    If Pos(':', W) > 0 Then
    Begin
      Val(Copy(W, 1, Pos(':', W) - 1), Hh, E);
      Delete(W, 1, Pos(':', W));
      If Pos(':', W) > 0 Then W := Copy(W, 1, Pos(':', W) - 1);
      Val(W, Mi, E);
      HaveT := True;
    End
    Else If ((W[1] = '+') Or (W[1] = '-')) And (Length(W) = 5) Then
    Begin
      Val(Copy(W, 2, 4), V, E);
      If E = 0 Then
      Begin
        Z := (V Div 100) * 60 + V Mod 100;
        If W[1] = '-' Then Z := -Z;
      End;
    End
    Else If (W[1] >= '0') And (W[1] <= '9') Then
    Begin
      Val(W, V, E);
      If E = 0 Then
      Begin
        If (D = 0) And (V >= 1) And (V <= 31) And (M = 0) Then D := V
        Else If Y = 0 Then
        Begin
          Y := V;
          If Y < 50 Then Y := Y + 2000 Else If Y < 1000 Then Y := Y + 1900;
        End;
      End;
    End
    Else If Length(W) >= 3 Then
    Begin
      K := Pos(LowS(Copy(W, 1, 3)), MonNames);
      If (K > 0) And ((K - 1) Mod 3 = 0) Then M := (K - 1) Div 3 + 1
      Else If (LowS(W) = 'est') Then Z := -300
      Else If (LowS(W) = 'edt') Then Z := -240
      Else If (LowS(W) = 'pst') Then Z := -480
      Else If (LowS(W) = 'pdt') Then Z := -420
      Else If (LowS(W) = 'cet') Then Z := 60;
    End;
  End;
  If (D = 0) Or (M = 0) Or (Y = 0) Then
  Begin
    Disp := '';
    ParseDate := 0;
    Exit;
  End;
  Disp := Two(D) + '/' + Two(M) + '/' + Two(Y Mod 100);
  If HaveT Then Disp := Disp + ' ' + Two(Hh) + ':' + Two(Mi);
  ParseDate := DaysCivil(Y, M, D) * 1440 + Hh * 60 + Mi - Z;
End;

{ date actuelle pour l'en-tete Date: (heure locale, fuseau de OS2.INI) }
Const
  DayNames : String[21] = 'MonTueWedThuFriSatSun';
  MonCap : String[36] = 'JanFebMarAprMayJunJulAugSepOctNovDec';

Function NowRfc(Tz : LongInt) : String;
Var Y, M, D, Dw, A : LongInt; S : String;
Begin
  GetDt;
  D := DtBuf[4]; M := DtBuf[5]; Y := DtBuf[6] Or (DtBuf[7] Shl 8);
  If (M < 1) Or (M > 12) Then M := 1;
  Dw := (DaysCivil(Y, M, D) + 3) Mod 7;      { 1970-01-01 : jeudi }
  If Dw < 0 Then Dw := Dw + 7;
  S := Copy(DayNames, Dw * 3 + 1, 3) + ', ' + Two(D) + ' ' + Copy(MonCap, (M - 1) * 3 + 1, 3) + ' ' +
       IStr(Y) + ' ' + Two(DtBuf[0]) + ':' + Two(DtBuf[1]) + ':' + Two(DtBuf[2]) + ' ';
  A := Tz;
  If A < 0 Then
  Begin
    S := S + '-';
    A := -A;
  End
  Else S := S + '+';
  NowRfc := S + Two(A Div 60) + Two(A Mod 60);
End;

{ ==================================================================== }
{ Reglages (OS2.INI) et fichiers                                        }
{ ==================================================================== }

Var
  OptToolbar, OptThreads, OptHideRead, SortDesc, OptAllHdr, OptSource, OptQuoteClr : Boolean;
  OptAutoConn : Boolean;
  SortBy : LongInt;                    { 0 date, 1 numero, 2 sujet, 3 auteur }
  OptMaxFetch, OptWrap : LongInt;
  CfHost, CfUser, CfPass, CfName, CfMail, CfOrg, CfTzS : String;
  CfSig : Array[0..2] Of String;
  CfPort, CfTz : LongInt;
  CfTls : Boolean;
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

{ "+0100" / "-0500" -> minutes }
Function TzMin(S : String) : LongInt;
Var V, E : LongInt;
Begin
  TzMin := 0;
  S := TrimS(S);
  If Length(S) <> 5 Then Exit;
  Val(Copy(S, 2, 4), V, E);
  If E <> 0 Then Exit;
  V := (V Div 100) * 60 + V Mod 100;
  If S[1] = '-' Then V := -V;
  TzMin := V;
End;

Procedure LoadOptions;
Begin
  OptToolbar := IniBool('Toolbar', True);
  OptThreads := IniBool('Threads', True);
  OptHideRead := IniBool('HideRead', False);
  SortDesc := IniBool('SortDesc', False);
  OptAllHdr := IniBool('AllHeaders', False);
  OptQuoteClr := IniBool('QuoteColors', True);
  OptAutoConn := IniBool('AutoConnect', True);
  OptSource := False;
  EncLatin := False;
  SortBy := SInt(IniRead('SortBy', '0'), 0);
  If (SortBy < 0) Or (SortBy > 3) Then SortBy := 0;
  OptMaxFetch := SInt(IniRead('MaxFetch', '500'), 500);
  If OptMaxFetch < 20 Then OptMaxFetch := 20;
  If OptMaxFetch > MaxArt Then OptMaxFetch := MaxArt;
  OptWrap := SInt(IniRead('Wrap', '72'), 72);
  If (OptWrap < 40) Or (OptWrap > 200) Then OptWrap := 72;
  CfHost := IniRead('Server', 'news.eternal-september.org');
  CfPort := SInt(IniRead('Port', '563'), 563);
  CfTls := IniBool('Tls', True);
  CfUser := IniRead('User', '');
  CfPass := '';
  CfName := IniRead('Name', 'Utilisateur d''OS2-Zero');
  CfMail := IniRead('Mail', '');
  CfOrg := IniRead('Organization', '');
  CfTzS := IniRead('TimeZone', '-0500');
  CfTz := TzMin(CfTzS);
  CfSig[0] := IniRead('Sig1', '');
  CfSig[1] := IniRead('Sig2', '');
  CfSig[2] := IniRead('Sig3', '');
End;

Procedure SaveOptions;
Begin
  IniBoolW('Toolbar', OptToolbar); IniBoolW('Threads', OptThreads);
  IniBoolW('HideRead', OptHideRead); IniBoolW('SortDesc', SortDesc);
  IniBoolW('AllHeaders', OptAllHdr); IniBoolW('QuoteColors', OptQuoteClr);
  IniBoolW('AutoConnect', OptAutoConn);
  IniWrite('SortBy', IStr(SortBy));
  IniWrite('MaxFetch', IStr(OptMaxFetch)); IniWrite('Wrap', IStr(OptWrap));
End;

Procedure SaveServer;
Begin
  IniWrite('Server', CfHost); IniWrite('Port', IStr(CfPort)); IniBoolW('Tls', CfTls);
  IniWrite('User', CfUser);
End;

Procedure SaveIdentity;
Begin
  IniWrite('Name', CfName); IniWrite('Mail', CfMail); IniWrite('Organization', CfOrg);
  IniWrite('TimeZone', CfTzS);
  IniWrite('Sig1', CfSig[0]); IniWrite('Sig2', CfSig[1]); IniWrite('Sig3', CfSig[2]);
End;

{ un repertoire est-il inscriptible ? (cree au besoin) }
Function DirWritable(D : String) : Boolean;
Var H, A : LongInt; P : String;
Begin
  DirWritable := False;
  P := Copy(D, 1, Length(D) - 1);
  Dummy := DosCreateDir(Z(P), 0);
  H := 0; A := 0;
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

Function NewsDir : String;
Begin
  Dummy := DosCreateDir(Z(Copy(AppDir, 1, Length(AppDir) - 1)), 0);
  Dummy := DosCreateDir(Z(AppDir + 'NEWS'), 0);
  NewsDir := AppDir + 'NEWS\';
End;

{ nom de fichier sans caracteres interdits }
Function SafeName(S : String) : String;
Var K : LongInt; R : String;
Begin
  R := '';
  For K := 1 To Length(S) Do
    If S[K] In ['A'..'Z', 'a'..'z', '0'..'9', '-', '_', '.'] Then R := R + S[K]
    Else If S[K] = ' ' Then R := R + '_';
  While (R <> '') And (R[1] = '.') Do Delete(R, 1, 1);
  If R = '' Then R := 'SANSNOM';
  SafeName := Copy(R, 1, 60);
End;

Function FileExists(P : String) : Boolean;
Var H, A : LongInt;
Begin
  H := 0; A := 0;
  FileExists := DosOpen(Z(P), LongInt(@H), LongInt(@A), 0, 0, 1, $40, 0) = 0;
  If H <> 0 Then Dummy := DosClose(H);
End;

{ ecrit N octets dans un fichier neuf (remplace) }
Function WriteFile(Path : String; A, N : LongInt) : Boolean;
Var H, Ac, W : LongInt;
Begin
  WriteFile := False;
  H := 0; Ac := 0;
  If DosOpen(Z(Path), LongInt(@H), LongInt(@Ac), 0, 0, $12, $41, 0) <> 0 Then Exit;
  W := 0;
  If N > 0 Then Dummy := DosWrite(H, A, N, LongInt(@W)) Else W := 0;
  Dummy := DosClose(H);
  WriteFile := W = N;
End;

{ lit un fichier (au plus Max octets) ; rend la longueur ou -1 }
Function ReadFile(Path : String; A, Max : LongInt) : LongInt;
Var H, Ac, R : LongInt;
Begin
  ReadFile := -1;
  H := 0; Ac := 0;
  If DosOpen(Z(Path), LongInt(@H), LongInt(@Ac), 0, 0, 1, $40, 0) <> 0 Then Exit;
  R := 0;
  Dummy := DosRead(H, A, Max, LongInt(@R));
  Dummy := DosClose(H);
  ReadFile := R;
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
Var Gen, S, H, R, N, K, IP, T0 : LongInt;
    A : Array[0..15] Of Byte; Hb : Array[0..299] Of Byte; Eb : Array[0..299] Of Byte;
    Fs : Array[0..0] Of LongInt; Err : String; Closed : Boolean;
Begin
  NetThread := 0;
  Gen := P;
  Err := '';
  S := -1; H := -1;
  Closed := False;
  Dummy := WinPostMsg(MainWnd, WM_NNNET, 1, Gen);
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
    Dummy := WinPostMsg(MainWnd, WM_NNNET, 2, Gen);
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
    Dummy := WinPostMsg(MainWnd, WM_NNNET, 3, Gen);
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
    Dummy := WinPostMsg(MainWnd, WM_NNNET, 4, Gen);
    While True Do
    Begin
      { envoi de tout ce qui attend (morceaux de 16 Ko) }
      Repeat
        Lock;
        N := OutLen;
        If N > 16384 Then N := 16384;
        If N > 0 Then
        Begin
          MoveB(OutQ, NetSBuf, N);
          MoveB(OutQ + N, OutQ, OutLen - N);
          OutLen := OutLen - N;
        End;
        Unlock;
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
        End;
      Until N = 0;
      If NetStop Or Closed Then Break;
      If (H >= 0) And (TlsPending(H) > 0) Then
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
        While (InLen + N > InSize) And Not NetStop And (T0 < 6000) Do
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
        If K = 0 Then Dummy := WinPostMsg(MainWnd, WM_NNDATA, 0, Gen);
      End;
    End;
  End;
  If H >= 0 Then
  Begin
    If NetStop Then Dummy := TlsClose(H);
  End;
  If S <> -1 Then Dummy := soclose(S);
  NetErr := Err;
  NetAlive := False;
  Dummy := WinPostMsg(MainWnd, WM_NNNET, 5, Gen);
End;

{ octets a envoyer }
Procedure QueueBytes(A, N : LongInt);
Begin
  Lock;
  If OutLen + N <= OutSize Then
  Begin
    MoveB(A, OutQ + OutLen, N);
    OutLen := OutLen + N;
  End;
  Unlock;
End;

{ commande (ASCII) suivie de CR LF }
Procedure QueueLine(S : String);
Begin
  S := S + #13#10;
  QueueBytes(LongInt(@S[1]), Length(S));
End;

{ ==================================================================== }
{ Groupes abonnes et marques de lecture (plages, comme .newsrc)        }
{ ==================================================================== }

Var
  Grp : PGroups;
  GCount, GCur, GTop, GOpen : LongInt;
  RcDirty : Boolean;
  RcMem : LongInt;                     { tampon de lecture / ecriture du fichier }
  Acts : PActs;
  ActIdx : PLngs;                      { index trie par nom }
  ActN : LongInt;
  ActLoaded, ActSorted : Boolean;

Procedure InvalidateGroups; Forward;
Procedure InvalidateHeaders; Forward;
Procedure InvalidateStatus; Forward;

Function GroupFind(Name : String) : LongInt;
Var K : LongInt;
Begin
  GroupFind := -1;
  Name := LowS(Name);
  For K := 0 To GCount - 1 Do
    If LowS(Grp^[K].Name) = Name Then
    Begin
      GroupFind := K;
      Exit;
    End;
End;

Function GroupAdd(Name : String) : LongInt;
Var I : LongInt;
Begin
  I := GroupFind(Name);
  If (I < 0) And (GCount < MaxGroups) And (Name <> '') Then
  Begin
    I := GCount;
    ZeroB(LongInt(@Grp^[I]), SizeOf(TGroup));
    Grp^[I].Name := Name;
    Grp^[I].Unread := -1;
    Inc(GCount);
    RcDirty := True;
  End;
  GroupAdd := I;
End;

Procedure GroupDel(I : LongInt);
Var K : LongInt;
Begin
  If (I < 0) Or (I >= GCount) Then Exit;
  For K := I To GCount - 2 Do Grp^[K] := Grp^[K + 1];
  Dec(GCount);
  If GOpen = I Then GOpen := -1
  Else If GOpen > I Then Dec(GOpen);
  If GCur >= GCount Then GCur := GCount - 1;
  RcDirty := True;
End;

Function IsRead(G, N : LongInt) : Boolean;
Var K : LongInt;
Begin
  IsRead := False;
  If (G < 0) Or (G >= GCount) Then Exit;
  For K := 0 To Grp^[G].RN - 1 Do
  Begin
    If N < Grp^[G].RA[K] Then Exit;
    If N <= Grp^[G].RB[K] Then
    Begin
      IsRead := True;
      Exit;
    End;
  End;
End;

{ marque [A..B] comme lu : les plages restent triees et disjointes }
Procedure AddRange(G, A, B : LongInt);
Var K, N, Gap, Best : LongInt; Na, Nb : Array[0..MaxRng] Of LongInt; Ins : Boolean;
Begin
  If (G < 0) Or (G >= GCount) Or (B < A) Then Exit;
  N := 0; Ins := False;
  For K := 0 To Grp^[G].RN - 1 Do
  Begin
    If Grp^[G].RB[K] < A - 1 Then
    Begin
      Na[N] := Grp^[G].RA[K]; Nb[N] := Grp^[G].RB[K]; Inc(N);
    End
    Else If Grp^[G].RA[K] > B + 1 Then
    Begin
      If Not Ins Then
      Begin
        Na[N] := A; Nb[N] := B; Inc(N); Ins := True;
      End;
      If N <= MaxRng Then
      Begin
        Na[N] := Grp^[G].RA[K]; Nb[N] := Grp^[G].RB[K]; Inc(N);
      End;
    End
    Else
    Begin
      { chevauchement : fusion }
      If Grp^[G].RA[K] < A Then A := Grp^[G].RA[K];
      If Grp^[G].RB[K] > B Then B := Grp^[G].RB[K];
    End;
  End;
  If Not Ins Then
  Begin
    Na[N] := A; Nb[N] := B; Inc(N);
  End;
  { trop de plages : on comble le plus petit trou }
  While N > MaxRng Do
  Begin
    Best := 0; Gap := $7FFFFFFF;
    For K := 0 To N - 2 Do
      If Na[K + 1] - Nb[K] < Gap Then
      Begin
        Gap := Na[K + 1] - Nb[K];
        Best := K;
      End;
    Nb[Best] := Nb[Best + 1];
    For K := Best + 1 To N - 2 Do
    Begin
      Na[K] := Na[K + 1]; Nb[K] := Nb[K + 1];
    End;
    Dec(N);
  End;
  For K := 0 To N - 1 Do
  Begin
    Grp^[G].RA[K] := Na[K]; Grp^[G].RB[K] := Nb[K];
  End;
  Grp^[G].RN := N;
  RcDirty := True;
End;

{ remet l'article N comme non lu }
Procedure DelNum(G, N : LongInt);
Var K, J : LongInt;
Begin
  If (G < 0) Or (G >= GCount) Then Exit;
  For K := 0 To Grp^[G].RN - 1 Do
    If (N >= Grp^[G].RA[K]) And (N <= Grp^[G].RB[K]) Then
    Begin
      If Grp^[G].RA[K] = Grp^[G].RB[K] Then
      Begin
        For J := K To Grp^[G].RN - 2 Do
        Begin
          Grp^[G].RA[J] := Grp^[G].RA[J + 1]; Grp^[G].RB[J] := Grp^[G].RB[J + 1];
        End;
        Dec(Grp^[G].RN);
      End
      Else If N = Grp^[G].RA[K] Then Inc(Grp^[G].RA[K])
      Else If N = Grp^[G].RB[K] Then Dec(Grp^[G].RB[K])
      Else If Grp^[G].RN < MaxRng Then
      Begin
        For J := Grp^[G].RN - 1 DownTo K + 1 Do
        Begin
          Grp^[G].RA[J + 1] := Grp^[G].RA[J]; Grp^[G].RB[J + 1] := Grp^[G].RB[J];
        End;
        Grp^[G].RA[K + 1] := N + 1; Grp^[G].RB[K + 1] := Grp^[G].RB[K];
        Grp^[G].RB[K] := N - 1;
        Inc(Grp^[G].RN);
      End;
      RcDirty := True;
      Exit;
    End;
End;

{ articles lus entre A et B }
Function ReadIn(G, A, B : LongInt) : LongInt;
Var K, X, Y, N : LongInt;
Begin
  N := 0;
  For K := 0 To Grp^[G].RN - 1 Do
  Begin
    X := MaxI(A, Grp^[G].RA[K]); Y := MinI(B, Grp^[G].RB[K]);
    If Y >= X Then N := N + Y - X + 1;
  End;
  ReadIn := N;
End;

{ estimation des non lus d'apres la reponse a GROUP }
Procedure CalcUnread(G : LongInt);
Var U : LongInt;
Begin
  If (G < 0) Or (G >= GCount) Or Not Grp^[G].Known Then Exit;
  If (Grp^[G].Cnt <= 0) Or (Grp^[G].Hi < Grp^[G].Lo) Then U := 0
  Else U := MaxI(0, Grp^[G].Cnt - ReadIn(G, Grp^[G].Lo, Grp^[G].Hi));
  Grp^[G].Unread := U;
End;

{ ---- fichier des marques : <serveur>.RC ---- }

Function RcPath : String;
Begin
  RcPath := NewsDir + SafeName(LowS(CfHost)) + '.RC';
End;

Procedure RcLoad;
Var N, I, S, K, A, B, G, V : LongInt; Name : String; C : Byte; InNum, Dash : Boolean;
Begin
  GCount := 0; GCur := -1; GOpen := -1; GTop := 0;
  N := ReadFile(RcPath, RcMem, 1048000);
  If N <= 0 Then Exit;
  I := 0;
  While I < N Do
  Begin
    S := I;
    While (I < N) And (PByt(RcMem + I)^ <> 10) Do Inc(I);
    { ligne [S, I) }
    Name := '';
    K := S;
    While (K < I) And (PByt(RcMem + K)^ <> 58) And (PByt(RcMem + K)^ <> 33) And (PByt(RcMem + K)^ > 32) Do
    Begin
      If Length(Name) < 79 Then Name := Name + Chr(PByt(RcMem + K)^);
      Inc(K);
    End;
    If (Name <> '') And (K < I) And (PByt(RcMem + K)^ = 58) Then
    Begin
      G := GroupAdd(Name);
      Inc(K);
      A := -1; B := -1; V := 0; InNum := False; Dash := False;
      While (K <= I) And (G >= 0) Do
      Begin
        If K < I Then C := PByt(RcMem + K)^ Else C := 44;
        If (C >= 48) And (C <= 57) Then
        Begin
          V := V * 10 + C - 48;
          InNum := True;
        End
        Else If C = 45 Then
        Begin
          If InNum Then A := V;
          V := 0; InNum := False; Dash := True;
        End
        Else If (C = 44) Or (C = 13) Then
        Begin
          If InNum Then
          Begin
            If Dash And (A >= 0) Then AddRange(G, A, V) Else AddRange(G, V, V);
          End;
          V := 0; InNum := False; Dash := False; A := -1;
        End;
        Inc(K);
      End;
    End;
    Inc(I);
  End;
  RcDirty := False;
  If GCount > 0 Then GCur := 0;
End;

Procedure RcSave;
Var L, G, K : LongInt; S : String;
Begin
  L := 0;
  For G := 0 To GCount - 1 Do
  Begin
    S := Grp^[G].Name + ':';
    If L + Length(S) < 1040000 Then
    Begin
      MoveB(LongInt(@S[1]), RcMem + L, Length(S));
      L := L + Length(S);
    End;
    For K := 0 To Grp^[G].RN - 1 Do
    Begin
      If K = 0 Then S := ' ' Else S := ',';
      If Grp^[G].RA[K] = Grp^[G].RB[K] Then S := S + IStr(Grp^[G].RA[K])
      Else S := S + IStr(Grp^[G].RA[K]) + '-' + IStr(Grp^[G].RB[K]);
      If L + Length(S) < 1040000 Then
      Begin
        MoveB(LongInt(@S[1]), RcMem + L, Length(S));
        L := L + Length(S);
      End;
    End;
    PByt(RcMem + L)^ := 13; PByt(RcMem + L + 1)^ := 10;
    L := L + 2;
  End;
  If WriteFile(RcPath, RcMem, L) Then RcDirty := False;
End;

{ ---- liste de tous les groupes (LIST ACTIVE) ---- }

Function ActLess(A, B : LongInt) : Boolean;
Begin
  ActLess := Acts^[A].Name < Acts^[B].Name;
End;

Procedure ActSort;
Var Gap, I, J, T : LongInt;
Begin
  For I := 0 To ActN - 1 Do ActIdx^[I] := I;
  Gap := 1;
  While Gap < ActN Div 3 Do Gap := Gap * 3 + 1;
  While Gap >= 1 Do
  Begin
    For I := Gap To ActN - 1 Do
    Begin
      T := ActIdx^[I];
      J := I;
      While (J >= Gap) And ActLess(T, ActIdx^[J - Gap]) Do
      Begin
        ActIdx^[J] := ActIdx^[J - Gap];
        J := J - Gap;
      End;
      ActIdx^[J] := T;
    End;
    Gap := Gap Div 3;
  End;
  ActSorted := True;
End;

{ position (dans ActIdx) du groupe Name, ou -1 }
Function ActFind(Name : String) : LongInt;
Var A, B, M : LongInt;
Begin
  ActFind := -1;
  If Not ActSorted Then Exit;
  A := 0; B := ActN - 1;
  While A <= B Do
  Begin
    M := (A + B) Div 2;
    If Acts^[ActIdx^[M]].Name = Name Then
    Begin
      ActFind := ActIdx^[M];
      Exit;
    End
    Else If Acts^[ActIdx^[M]].Name < Name Then A := M + 1
    Else B := M - 1;
  End;
End;

{ ==================================================================== }
{ Articles du groupe ouvert : vue d'ensemble (OVER) et fils             }
{ ==================================================================== }

Var
  Arts : PArts;
  ACount : LongInt;
  Disp : Array[0..MaxArt - 1] Of LongInt;   { rangees affichees -> article }
  DCount, DCur, DTop : LongInt;
  SortIx, Tail, ThrUnread : Array[0..MaxArt - 1] Of LongInt;
  HashT : Array[0..8191] Of LongInt;
  OverFirst : LongInt;                 { premier numero demande }
  OverTotal : LongInt;                 { articles annonces }

Function MidHash(Const S : String) : LongInt;
Var K, H : LongInt;
Begin
  H := 0;
  For K := 1 To Length(S) Do H := ((H * 31) + Ord(S[K])) And $7FFFFFF;
  MidHash := H And 8191;
End;

Function MidFind(Const S : String) : LongInt;
Var H, N : LongInt;
Begin
  MidFind := -1;
  If S = '' Then Exit;
  H := MidHash(S);
  N := 0;
  While (HashT[H] <> 0) And (N < 8192) Do
  Begin
    If Arts^[HashT[H] - 1].Mid = S Then
    Begin
      MidFind := HashT[H] - 1;
      Exit;
    End;
    H := (H + 1) And 8191;
    Inc(N);
  End;
End;

Function ArtByNum(Num : LongInt) : LongInt;
Var A, B, M : LongInt;
Begin
  { les articles sont ranges par numero croissant }
  ArtByNum := -1;
  A := 0; B := ACount - 1;
  While A <= B Do
  Begin
    M := (A + B) Div 2;
    If Arts^[M].Num = Num Then
    Begin
      ArtByNum := M;
      Exit;
    End
    Else If Arts^[M].Num < Num Then A := M + 1
    Else B := M - 1;
  End;
End;

Var
  OvF : Array[0..9] Of LongInt;        { debut des champs }
  OvL : Array[0..9] Of LongInt;        { longueur des champs }

{ une ligne de la vue d'ensemble : numero, sujet, auteur, date,
  Message-ID, References, octets, lignes (separes par des tabulations) }
Procedure AddOver(A, N : LongInt);
Var F, K, S, I, E, P, Q : LongInt; T, Nm, Ad : String; Ar : TArt;
Begin
  If (ACount >= MaxArt) Or (N <= 0) Then Exit;
  F := 0; S := 0;
  For K := 0 To 9 Do
  Begin
    OvF[K] := 0; OvL[K] := 0;
  End;
  For K := 0 To N Do
    If (K = N) Or (PByt(A + K)^ = 9) Then
    Begin
      If F < 10 Then
      Begin
        OvF[F] := A + S; OvL[F] := K - S;
      End;
      Inc(F);
      S := K + 1;
    End;
  If F < 5 Then Exit;
  ZeroB(LongInt(@Ar), SizeOf(TArt));
  T := '';
  For K := 0 To MinI(OvL[0], 12) - 1 Do T := T + Chr(PByt(OvF[0] + K)^);
  Val(T, Ar.Num, E);
  If E <> 0 Then Exit;
  { les articles arrivent dans l'ordre ; un numero deja vu est ignore }
  If (ACount > 0) And (Ar.Num <= Arts^[ACount - 1].Num) Then Exit;
  Ar.Subj := Copy(DecHdrA(OvF[1], OvL[1]), 1, 99);
  If TrimS(Ar.Subj) = '' Then Ar.Subj := '(sans sujet)';
  SplitFrom(DecHdrA(OvF[2], OvL[2]), Nm, Ad);
  Ar.From := Copy(Nm, 1, 47);
  Ar.Addr := Copy(Ad, 1, 63);
  T := '';
  For K := 0 To MinI(OvL[3], 200) - 1 Do T := T + Chr(PByt(OvF[3] + K)^);
  Ar.Key := ParseDate(T, Ar.Dt);
  T := '';
  For K := 0 To MinI(OvL[4], 79) - 1 Do T := T + Chr(PByt(OvF[4] + K)^);
  Ar.Mid := TrimS(T);
  { dernier <...> de References }
  T := '';
  If F > 5 Then
  Begin
    P := -1; Q := -1;
    I := OvL[5] - 1;
    While (I >= 0) And (P < 0) Do
    Begin
      If (PByt(OvF[5] + I)^ = 62) And (Q < 0) Then Q := I;
      If (PByt(OvF[5] + I)^ = 60) And (Q >= 0) Then P := I;
      Dec(I);
    End;
    If (P >= 0) And (Q > P) Then
      For K := P To MinI(Q, P + 78) Do T := T + Chr(PByt(OvF[5] + K)^);
  End;
  Ar.Ref := T;
  If F > 6 Then
  Begin
    T := '';
    For K := 0 To MinI(OvL[6], 12) - 1 Do T := T + Chr(PByt(OvF[6] + K)^);
    Ar.Bytes := SInt(TrimS(T), 0);
  End;
  If F > 7 Then
  Begin
    T := '';
    For K := 0 To MinI(OvL[7], 12) - 1 Do T := T + Chr(PByt(OvF[7] + K)^);
    Ar.Lines := SInt(TrimS(T), 0);
  End;
  Ar.Parent := -1; Ar.Child := -1; Ar.Next := -1;
  If IsRead(GOpen, Ar.Num) Then Ar.Fl := 1;
  Arts^[ACount] := Ar;
  Inc(ACount);
End;

{ ---- tri ---- }

Function ArtLess(A, B : LongInt) : Boolean;
Var R : LongInt; Sa, Sb : String;
Begin
  R := 0;
  Case SortBy Of
    0 :
      If Arts^[A].Key < Arts^[B].Key Then R := -1
      Else If Arts^[A].Key > Arts^[B].Key Then R := 1;
    2 :
      Begin
        Sa := FoldS(BaseSubj(Arts^[A].Subj)); Sb := FoldS(BaseSubj(Arts^[B].Subj));
        If Sa < Sb Then R := -1 Else If Sa > Sb Then R := 1;
      End;
    3 :
      Begin
        Sa := FoldS(Arts^[A].From); Sb := FoldS(Arts^[B].From);
        If Sa < Sb Then R := -1 Else If Sa > Sb Then R := 1;
      End;
  End;
  If R = 0 Then
  Begin
    If Arts^[A].Num < Arts^[B].Num Then R := -1
    Else If Arts^[A].Num > Arts^[B].Num Then R := 1;
  End;
  If SortDesc Then R := -R;
  ArtLess := R < 0;
End;

{ tri de SortIx[0..N-1] (tri de Shell) }
Procedure SortIdx(N : LongInt);
Var Gap, I, J, T : LongInt;
Begin
  Gap := 1;
  While Gap < N Div 3 Do Gap := Gap * 3 + 1;
  While Gap >= 1 Do
  Begin
    For I := Gap To N - 1 Do
    Begin
      T := SortIx[I];
      J := I;
      While (J >= Gap) And ArtLess(T, SortIx[J - Gap]) Do
      Begin
        SortIx[J] := SortIx[J - Gap];
        J := J - Gap;
      End;
      SortIx[J] := T;
    End;
    Gap := Gap Div 3;
  End;
End;

{ fils de discussion : parent d'apres le dernier Message-ID de References }
Procedure BuildThreads;
Var I, H, P, N, K, Save : LongInt;
Begin
  For I := 0 To 8191 Do HashT[I] := 0;
  For I := 0 To ACount - 1 Do
    If Arts^[I].Mid <> '' Then
    Begin
      H := MidHash(Arts^[I].Mid);
      N := 0;
      While (HashT[H] <> 0) And (N < 8192) Do
      Begin
        H := (H + 1) And 8191;
        Inc(N);
      End;
      If N < 8192 Then HashT[H] := I + 1;
    End;
  For I := 0 To ACount - 1 Do
  Begin
    Arts^[I].Parent := MidFind(Arts^[I].Ref);
    If Arts^[I].Parent = I Then Arts^[I].Parent := -1;
    Arts^[I].Child := -1; Arts^[I].Next := -1; Tail[I] := -1;
  End;
  { pas de boucle dans les ancetres }
  For I := 0 To ACount - 1 Do
  Begin
    P := Arts^[I].Parent; N := 0;
    While (P >= 0) And (P <> I) And (N < 400) Do
    Begin
      P := Arts^[P].Parent;
      Inc(N);
    End;
    If (P = I) Or (N >= 400) Then Arts^[I].Parent := -1;
  End;
  { enfants par date croissante }
  Save := SortBy;
  SortBy := 0;
  For I := 0 To ACount - 1 Do SortIx[I] := I;
  K := Ord(SortDesc);
  SortDesc := False;
  SortIdx(ACount);
  SortBy := Save;
  SortDesc := K <> 0;
  For K := 0 To ACount - 1 Do
  Begin
    I := SortIx[K];
    P := Arts^[I].Parent;
    If P >= 0 Then
    Begin
      If Tail[P] < 0 Then Arts^[P].Child := I Else Arts^[Tail[P]].Next := I;
      Tail[P] := I;
    End;
  End;
End;

Var
  SelArt : LongInt;                    { article choisi (index) }

{ rangees affichees d'apres le mode (fils ou a plat), le tri et le filtre }
Procedure BuildView;
Var I, K, R, N, Root, Sp, D : LongInt; Stack, SDep : Array[0..399] Of LongInt; Show : Boolean;
Begin
  DCount := 0;
  If ACount = 0 Then
  Begin
    DCur := -1; DTop := 0;
    Exit;
  End;
  If OptThreads Then
  Begin
    BuildThreads;
    { fil de chaque article et non lus du fil }
    For I := 0 To ACount - 1 Do
    Begin
      R := I; N := 0;
      While (Arts^[R].Parent >= 0) And (N < 400) Do
      Begin
        R := Arts^[R].Parent;
        Inc(N);
      End;
      Arts^[I].Thr := R;
      Arts^[I].Depth := N;
      ThrUnread[I] := 0;
    End;
    For I := 0 To ACount - 1 Do
      If (Arts^[I].Fl And 1) = 0 Then Inc(ThrUnread[Arts^[I].Thr]);
    N := 0;
    For I := 0 To ACount - 1 Do
      If Arts^[I].Parent < 0 Then
      Begin
        SortIx[N] := I;
        Inc(N);
      End;
    SortIdx(N);
    For K := 0 To N - 1 Do
    Begin
      Root := SortIx[K];
      Show := Not OptHideRead Or (ThrUnread[Root] > 0) Or (Arts^[Root].Thr = SelArt) Or
              ((SelArt >= 0) And (SelArt < ACount) And (Arts^[SelArt].Thr = Root));
      If Show Then
      Begin
        { parcours en profondeur }
        Sp := 0;
        Stack[0] := Root; SDep[0] := 0; Sp := 1;
        While Sp > 0 Do
        Begin
          Dec(Sp);
          I := Stack[Sp]; D := SDep[Sp];
          If DCount < MaxArt Then
          Begin
            Disp[DCount] := I;
            Arts^[I].Depth := D;
            Inc(DCount);
          End;
          { enfants empiles a l'envers pour sortir dans l'ordre }
          R := Arts^[I].Child; N := 0;
          While (R >= 0) And (N < 200) Do
          Begin
            Tail[N] := R;
            R := Arts^[R].Next;
            Inc(N);
          End;
          While (N > 0) And (Sp < 399) Do
          Begin
            Dec(N);
            Stack[Sp] := Tail[N]; SDep[Sp] := D + 1;
            Inc(Sp);
          End;
        End;
      End;
    End;
  End
  Else
  Begin
    N := 0;
    For I := 0 To ACount - 1 Do
    Begin
      Arts^[I].Depth := 0;
      Arts^[I].Thr := I;
      If Not OptHideRead Or ((Arts^[I].Fl And 1) = 0) Or (I = SelArt) Then
      Begin
        SortIx[N] := I;
        Inc(N);
      End;
    End;
    SortIdx(N);
    For K := 0 To N - 1 Do Disp[K] := SortIx[K];
    DCount := N;
  End;
  DCur := -1;
  For K := 0 To DCount - 1 Do
    If Disp[K] = SelArt Then DCur := K;
  If DTop > MaxI(0, DCount - 1) Then DTop := MaxI(0, DCount - 1);
End;

{ non lus du groupe ouvert apres la vue d'ensemble }
Procedure CountOpenUnread;
Var I, U, First : LongInt;
Begin
  If (GOpen < 0) Or (GOpen >= GCount) Then Exit;
  U := 0;
  For I := 0 To ACount - 1 Do
    If (Arts^[I].Fl And 1) = 0 Then Inc(U);
  { articles plus anciens que ceux charges }
  If ACount > 0 Then First := Arts^[0].Num Else First := Grp^[GOpen].Hi + 1;
  If Grp^[GOpen].Known And (First > Grp^[GOpen].Lo) Then
    U := U + MaxI(0, MinI(First - Grp^[GOpen].Lo, MaxI(0, Grp^[GOpen].Cnt - ACount)) -
                  ReadIn(GOpen, Grp^[GOpen].Lo, First - 1));
  Grp^[GOpen].Unread := U;
End;

{ marque un article lu ou non lu }
Procedure SetRead(I : LongInt; On : Boolean);
Begin
  If (I < 0) Or (I >= ACount) Then Exit;
  If On = ((Arts^[I].Fl And 1) <> 0) Then Exit;
  If On Then
  Begin
    Arts^[I].Fl := Arts^[I].Fl Or 1;
    AddRange(GOpen, Arts^[I].Num, Arts^[I].Num);
  End
  Else
  Begin
    Arts^[I].Fl := Arts^[I].Fl And Not 1;
    DelNum(GOpen, Arts^[I].Num);
  End;
  CountOpenUnread;
  InvalidateGroups;
  InvalidateHeaders;
  InvalidateStatus;
End;

{ ==================================================================== }
{ Article affiche : en-tetes, MIME, texte en lignes et en rangees      }
{ ==================================================================== }

Const
  LK_TEXT = 0; LK_HDR = 1; LK_SIG = 2; LK_ATT = 3; LK_SEP = 4; LK_INFO = 5;
  LK_TITLE = 6; LK_SUBJ = 7;
  HdrW = 12;                           { largeur des noms d'en-tetes }

Var
  ArtMem, ArtLen, HdrEnd : LongInt;    { article brut (lignes en CR LF) }
  DecMem, TxtMem, TxtLen, LineMem : LongInt;
  LnS, LnL : PLngs;
  LnK, LnD : Array[0..MaxLn - 1] Of Byte;
  LnN : LongInt;
  RwL, RwO, RwN : PLngs;
  RwC : Array[0..MaxRows - 1] Of Byte; { 1 : rangee de suite (retrait) }
  RowCnt, ATop, ACols, ASelA, ASelB : LongInt;
  AttN : LongInt;
  AttName : Array[0..MaxAtt - 1] Of String[79];
  AttType : Array[0..MaxAtt - 1] Of String[47];
  AttOfs, AttLen, AttEnc : Array[0..MaxAtt - 1] Of LongInt;   { 0 brut, 1 base64, 2 QP, 3 uuencode }
  ArtNum : LongInt;                    { numero affiche (0 : aucun) }
  ArtKind : LongInt;                   { 0 rien, 1 article, 2 aide, 3 message }
  CurMid, CurSubj, CurFromNm, CurFromAd, CurFromRaw, CurGroups, CurFollow, CurDate : String;
  CurRefs : Array[0..1023] Of Byte;
  CurRefLen : LongInt;
  ShownText, InSig : Boolean;

Procedure AddLineA(K, D, A, N : LongInt);
Var I, C, Col, S : LongInt;
Begin
  If LnN >= MaxLn Then Exit;
  S := TxtLen;
  Col := 0;
  For I := 0 To N - 1 Do
  Begin
    If TxtLen >= TextSize - 16 Then Break;
    C := PByt(A + I)^;
    If C = 9 Then
    Begin
      Repeat
        PByt(TxtMem + TxtLen)^ := 32;
        Inc(TxtLen); Inc(Col);
      Until (Col Mod 8 = 0) Or (TxtLen >= TextSize - 16);
    End
    Else If C <> 13 Then
    Begin
      If C < 32 Then C := 32;
      PByt(TxtMem + TxtLen)^ := C;
      Inc(TxtLen); Inc(Col);
    End;
  End;
  LnS^[LnN] := S; LnL^[LnN] := TxtLen - S;
  LnK[LnN] := K; LnD[LnN] := D;
  Inc(LnN);
End;

Procedure AddStr(K, D : LongInt; S : String);
Begin
  If S = '' Then AddLineA(K, D, LongInt(@S), 0)
  Else AddLineA(K, D, LongInt(@S[1]), Length(S));
End;

Procedure AddHdrLine(Lbl, V : String);
Begin
  If TrimS(V) = '' Then Exit;
  AddStr(LK_HDR, 0, PadR(Lbl, HdrW) + V);
End;

Procedure ClearText;
Begin
  TxtLen := 0; LnN := 0; RowCnt := 0; ATop := 0; ASelA := -1; ASelB := -1;
  AttN := 0;
End;

{ ---- en-tetes ---- }

{ fin des en-tetes dans [A, A+N) : position du debut du corps (relative) }
Function HeadEnd(A, N : LongInt) : LongInt;
Var I : LongInt;
Begin
  HeadEnd := N;
  If (N >= 2) And (PByt(A)^ = 13) And (PByt(A + 1)^ = 10) Then
  Begin
    HeadEnd := 2;
    Exit;
  End;
  If (N >= 1) And (PByt(A)^ = 10) Then
  Begin
    HeadEnd := 1;
    Exit;
  End;
  I := 0;
  While I < N - 1 Do
  Begin
    If PByt(A + I)^ = 10 Then
    Begin
      If PByt(A + I + 1)^ = 10 Then
      Begin
        HeadEnd := I + 2;
        Exit;
      End;
      If (I + 2 < N) And (PByt(A + I + 1)^ = 13) And (PByt(A + I + 2)^ = 10) Then
      Begin
        HeadEnd := I + 3;
        Exit;
      End;
    End;
    Inc(I);
  End;
End;

{ valeur d'un en-tete (depliee) dans [A, A+N) -> octets a Dst }
Function HdrRawIn(A, N : LongInt; Name : String; Dst, Max : LongInt) : LongInt;
Var I, S, K, L, C : LongInt; Ok, Cont : Boolean;
Begin
  HdrRawIn := 0;
  Name := LowS(Name) + ':';
  I := 0;
  While I < N Do
  Begin
    { debut de ligne a I }
    Ok := I + Length(Name) <= N;
    K := 1;
    While Ok And (K <= Length(Name)) Do
    Begin
      C := PByt(A + I + K - 1)^;
      If (C >= 65) And (C <= 90) Then C := C + 32;
      If C <> Ord(Name[K]) Then Ok := False;
      Inc(K);
    End;
    If Ok Then
    Begin
      S := I + Length(Name);
      L := 0;
      Repeat
        While (S < N) And ((PByt(A + S)^ = 32) Or (PByt(A + S)^ = 9)) And (L = 0) Do Inc(S);
        While (S < N) And (PByt(A + S)^ <> 10) Do
        Begin
          C := PByt(A + S)^;
          If (C <> 13) And (L < Max) Then
          Begin
            If C = 9 Then C := 32;
            PByt(Dst + L)^ := C;
            Inc(L);
          End;
          Inc(S);
        End;
        Inc(S);
        { ligne de suite ? }
        Cont := (S < N) And ((PByt(A + S)^ = 32) Or (PByt(A + S)^ = 9));
        If Cont Then
        Begin
          While (S < N) And ((PByt(A + S)^ = 32) Or (PByt(A + S)^ = 9)) Do Inc(S);
          If (L > 0) And (L < Max) Then
          Begin
            PByt(Dst + L)^ := 32;
            Inc(L);
          End;
        End;
      Until Not Cont;
      HdrRawIn := L;
      Exit;
    End;
    While (I < N) And (PByt(A + I)^ <> 10) Do Inc(I);
    Inc(I);
  End;
End;

Var
  HBuf : Array[0..4095] Of Byte;

Function HdrStrIn(A, N : LongInt; Name : String) : String;
Var L, K : LongInt; S : String;
Begin
  L := HdrRawIn(A, N, Name, LongInt(@HBuf), 4000);
  S := '';
  For K := 0 To MinI(L, 255) - 1 Do S := S + Chr(HBuf[K]);
  HdrStrIn := S;
End;

Function HdrDecIn(A, N : LongInt; Name : String) : String;
Var L : LongInt;
Begin
  L := HdrRawIn(A, N, Name, LongInt(@HBuf), 4000);
  HdrDecIn := DecHdrA(LongInt(@HBuf), L);
End;

{ parametre d'un Content-Type / Content-Disposition (nom=valeur) }
Function CtParam(Ct, Name : String) : String;
Var K, E : LongInt; L, R : String;
Begin
  CtParam := '';
  L := LowS(Ct);
  Name := LowS(Name);
  K := 1;
  While K <= Length(L) Do
  Begin
    If (Copy(L, K, Length(Name)) = Name) And ((K = 1) Or (L[K - 1] In [';', ' ', #9])) Then
    Begin
      E := K + Length(Name);
      While (E <= Length(L)) And (L[E] = ' ') Do Inc(E);
      If (E <= Length(L)) And (L[E] = '*') Then
      Begin
        { nom*=utf-8''... (RFC 2231) : on garde la fin }
        Inc(E);
      End;
      If (E <= Length(L)) And (L[E] = '=') Then
      Begin
        Inc(E);
        While (E <= Length(L)) And (L[E] = ' ') Do Inc(E);
        R := '';
        If (E <= Length(Ct)) And (Ct[E] = '"') Then
        Begin
          Inc(E);
          While (E <= Length(Ct)) And (Ct[E] <> '"') Do
          Begin
            R := R + Ct[E];
            Inc(E);
          End;
        End
        Else
          While (E <= Length(Ct)) And Not (Ct[E] In [';', ' ', #9]) Do
          Begin
            R := R + Ct[E];
            Inc(E);
          End;
        If Pos('''''', R) > 0 Then R := Copy(R, Pos('''''', R) + 2, 255);
        CtParam := R;
        Exit;
      End;
    End;
    Inc(K);
  End;
End;

Function MediaOf(Ct : String) : String;
Var K : LongInt;
Begin
  K := Pos(';', Ct);
  If K > 0 Then Ct := Copy(Ct, 1, K - 1);
  MediaOf := LowS(TrimS(Ct));
End;

{ ---- corps ---- }

Function SizeStr(N : LongInt) : String;
Begin
  If N < 1024 Then SizeStr := IStr(N) + ' octets'
  Else If N < 1048576 Then SizeStr := IStr((N + 512) Div 1024) + ' Ko'
  Else SizeStr := IStr(N Div 1048576) + ',' + IStr(((N Mod 1048576) * 10) Div 1048576) + ' Mo';
End;

Procedure AddAtt(Nm, Ty : String; Ofs, Len, Enc : LongInt);
Var S : String; Sz : LongInt;
Begin
  If AttN >= MaxAtt Then Exit;
  If Nm = '' Then Nm := 'partie' + IStr(AttN + 1);
  AttName[AttN] := Copy(Nm, 1, 79); AttType[AttN] := Copy(Ty, 1, 47);
  AttOfs[AttN] := Ofs; AttLen[AttN] := Len; AttEnc[AttN] := Enc;
  Inc(AttN);
  Case Enc Of
    1 : Sz := (Len * 3) Div 4;
    3 : Sz := (Len * 3) Div 4;
  Else
    Sz := Len;
  End;
  S := '[Pi'#138'ce jointe ' + IStr(AttN) + ' : ' + Nm + ' (' + Ty + ', ' + SizeStr(Sz) + ')]';
  AddStr(LK_ATT, 0, S);
End;

{ profondeur de citation d'une ligne (> > >) }
Function QuoteDepth(A, N : LongInt) : LongInt;
Var I, D : LongInt;
Begin
  D := 0; I := 0;
  While I < N Do
  Begin
    If PByt(A + I)^ = 62 Then Inc(D)
    Else If PByt(A + I)^ <> 32 Then Break;
    Inc(I);
  End;
  If D > 9 Then D := 9;
  QuoteDepth := D;
End;

Var
  FlowLen, FlowDep : LongInt;
  LTmp : Array[0..2047] Of Byte;

{ une ligne du texte (octets dans le jeu Cs) }
Procedure BodyLine(A, N, Cs : LongInt);
Var L, D, K : LongInt;
Begin
  L := DecodeCs(A, N, LongInt(@LTmp), 2000, Cs);
  If (L = 3) And (LTmp[0] = 45) And (LTmp[1] = 45) And (LTmp[2] = 32) Then InSig := True;
  If InSig Then K := LK_SIG Else K := LK_TEXT;
  D := QuoteDepth(LongInt(@LTmp), L);
  AddLineA(K, D, LongInt(@LTmp), L);
End;

{ fin d'un paragraphe de format=flowed }
Procedure FlowFlush(Cs : LongInt);
Begin
  If FlowLen < 0 Then Exit;
  BodyLine(LineMem, FlowLen, Cs);
  FlowLen := -1;
End;

{ texte d'une partie : lignes, format=flowed, uuencode }
Procedure AddBody(A, N, Cs : LongInt; Flowed, DelSp : Boolean);
Var I, S, E, L, D, P, K, UuS : LongInt; Soft, Raw : Boolean; Nm : String;
Begin
  ShownText := True;
  FlowLen := -1; FlowDep := 0;
  Raw := (A >= ArtMem) And (A < ArtMem + ArtSize);
  I := 0;
  While I < N Do
  Begin
    S := I;
    While (I < N) And (PByt(A + I)^ <> 10) Do Inc(I);
    E := I;
    If (E > S) And (PByt(A + E - 1)^ = 13) Then Dec(E);
    Inc(I);
    L := E - S;
    { piece jointe uuencode : begin 644 nom }
    If Raw And (L > 10) And (PByt(A + S)^ = 98) And (PByt(A + S + 1)^ = 101) And (PByt(A + S + 2)^ = 103) And
       (PByt(A + S + 3)^ = 105) And (PByt(A + S + 4)^ = 110) And (PByt(A + S + 5)^ = 32) And
       (PByt(A + S + 6)^ >= 48) And (PByt(A + S + 6)^ <= 55) Then
    Begin
      FlowFlush(Cs);
      Nm := '';
      K := S + 6;
      While (K < E) And (PByt(A + K)^ <> 32) Do Inc(K);
      Inc(K);
      While (K < E) And (Length(Nm) < 79) Do
      Begin
        Nm := Nm + Chr(PByt(A + K)^);
        Inc(K);
      End;
      UuS := I;
      { jusqu'a la ligne end }
      While I < N Do
      Begin
        S := I;
        While (I < N) And (PByt(A + I)^ <> 10) Do Inc(I);
        E := I;
        If (E > S) And (PByt(A + E - 1)^ = 13) Then Dec(E);
        Inc(I);
        If (E - S = 3) And (PByt(A + S)^ = 101) And (PByt(A + S + 1)^ = 110) And (PByt(A + S + 2)^ = 100) Then Break;
      End;
      AddAtt(Nm, 'uuencode', A + UuS, S - UuS, 3);
    End
    Else If Flowed Then
    Begin
      D := QuoteDepth(A + S, L);
      { ligne molle : se termine par une espace (sauf la signature) }
      Soft := (L > 0) And (PByt(A + E - 1)^ = 32) And Not ((L = 3) And (PByt(A + S)^ = 45) And (PByt(A + S + 1)^ = 45));
      If (FlowLen >= 0) And (D <> FlowDep) Then FlowFlush(Cs);
      If FlowLen < 0 Then
      Begin
        FlowLen := 0; FlowDep := D;
        P := S;
      End
      Else
      Begin
        { suite : sans les > ni l'espace de bourrage }
        P := S;
        K := 0;
        While (P < E) And (K < D) Do
        Begin
          If PByt(A + P)^ = 62 Then Inc(K);
          Inc(P);
        End;
        If (P < E) And (PByt(A + P)^ = 32) And (D > 0) Then Inc(P);
      End;
      If (FlowLen = 0) And (D = 0) And (P < E) And (PByt(A + P)^ = 32) Then Inc(P);
      L := E - P;
      If Soft And DelSp And (L > 0) Then Dec(L);
      If FlowLen + L < 60000 Then
      Begin
        MoveB(A + P, LineMem + FlowLen, L);
        FlowLen := FlowLen + L;
      End;
      If Not Soft Then FlowFlush(Cs);
    End
    Else BodyLine(A + S, L, Cs);
  End;
  FlowFlush(Cs);
End;

{ HTML -> texte simple (balises retirees, entites principales) }
Var
  HtDst, HtL : LongInt;

Procedure PutB(B : LongInt);
Begin
  If HtL < 1000000 Then
  Begin
    PByt(HtDst + HtL)^ := B;
    Inc(HtL);
  End;
End;

Function HtmlToText(A, N, Dst, Cs : LongInt) : LongInt;
Var I, J, V, C : LongInt; T : String; Skip, Sp : Boolean;
Begin
  HtDst := Dst; HtL := 0; I := 0; Skip := False; Sp := False;
  While I < N Do
  Begin
    C := PByt(A + I)^;
    If C = 60 Then
    Begin
      T := '';
      J := I + 1;
      While (J < N) And (PByt(A + J)^ <> 62) Do
      Begin
        If Length(T) < 20 Then T := T + Chr(PByt(A + J)^);
        Inc(J);
      End;
      T := LowS(T);
      If (Copy(T, 1, 6) = 'script') Or (Copy(T, 1, 5) = 'style') Then Skip := True
      Else If (Copy(T, 1, 7) = '/script') Or (Copy(T, 1, 6) = '/style') Then Skip := False;
      If (Copy(T, 1, 2) = 'br') Or (Copy(T, 1, 2) = '/p') Or (Copy(T, 1, 4) = '/div') Or
         (Copy(T, 1, 3) = '/tr') Or (Copy(T, 1, 2) = 'li') Or (Copy(T, 1, 3) = '/h1') Or
         (Copy(T, 1, 3) = '/h2') Or (Copy(T, 1, 3) = '/h3') Then
      Begin
        PutB(10);
        Sp := True;
      End;
      I := J + 1;
    End
    Else If Skip Then Inc(I)
    Else If C = 38 Then
    Begin
      T := '';
      J := I + 1;
      While (J < N) And (J < I + 10) And (PByt(A + J)^ <> 59) Do
      Begin
        T := T + Chr(PByt(A + J)^);
        Inc(J);
      End;
      V := -1;
      If (J < N) And (PByt(A + J)^ = 59) Then
      Begin
        T := LowS(T);
        If T = 'amp' Then V := 38 Else If T = 'lt' Then V := 60 Else If T = 'gt' Then V := 62
        Else If T = 'quot' Then V := 34 Else If T = 'nbsp' Then V := 32 Else If T = 'apos' Then V := 39
        Else If (T <> '') And (T[1] = '#') Then V := SInt(Copy(T, 2, 8), -1);
      End;
      If V >= 0 Then
      Begin
        If V < 128 Then PutB(V)
        Else If Cs = 2 Then
        Begin
          If V < 256 Then PutB(V) Else PutB(63);
        End
        Else If V < $800 Then
        Begin
          PutB($C0 Or (V Shr 6)); PutB($80 Or (V And $3F));
        End
        Else
        Begin
          PutB($E0 Or ((V Shr 12) And 15)); PutB($80 Or ((V Shr 6) And $3F)); PutB($80 Or (V And $3F));
        End;
        I := J + 1;
        Sp := False;
      End
      Else
      Begin
        PutB(38);
        Inc(I);
      End;
    End
    Else If (C = 13) Or (C = 10) Or (C = 9) Or (C = 32) Then
    Begin
      If Not Sp Then PutB(32);
      Sp := True;
      Inc(I);
    End
    Else
    Begin
      PutB(C);
      Sp := False;
      Inc(I);
    End;
  End;
  HtmlToText := HtL;
End;

{ decodage d'une partie (base64, quoted-printable ou rien) vers Dst }
Function DecodePart(A, N : LongInt; Cte : String; Dst : LongInt) : LongInt;
Begin
  Cte := LowS(TrimS(Cte));
  If N > ArtSize - 64 Then N := ArtSize - 64;
  If Cte = 'base64' Then DecodePart := B64Dec(A, N, Dst)
  Else If Cte = 'quoted-printable' Then DecodePart := QpDec(A, N, Dst, False)
  Else
  Begin
    MoveB(A, Dst, N);
    DecodePart := N;
  End;
End;

{ une entite MIME (en-tetes [HA, HA+HL), corps [BA, BA+BL)) }
Procedure DoEntity(HA, HL, BA, BL, Depth : LongInt);
Var Ct, Med, Cte, Dsp, Nm, Bnd : String; Cs, L, I, S, E, PS, PH, K, Enc, Pick : LongInt;
    IsAtt, Alt, Last : Boolean; Bb : Array[0..79] Of Byte; Bn : LongInt;
    PartS, PartE : Array[0..63] Of LongInt; PN : LongInt;
Begin
  If Depth > 6 Then Exit;
  Ct := HdrStrIn(HA, HL, 'content-type');
  Med := MediaOf(Ct);
  If Med = '' Then Med := 'text/plain';
  Cte := HdrStrIn(HA, HL, 'content-transfer-encoding');
  Dsp := HdrStrIn(HA, HL, 'content-disposition');
  Nm := DecHdr(CtParam(Dsp, 'filename'));
  If Nm = '' Then Nm := DecHdr(CtParam(Ct, 'name'));
  IsAtt := (Pos('attachment', LowS(Dsp)) = 1) Or (Nm <> '');
  If Copy(Med, 1, 10) = 'multipart/' Then
  Begin
    Bnd := CtParam(Ct, 'boundary');
    If Bnd = '' Then Exit;
    Bnd := '--' + Bnd;
    Bn := Length(Bnd);
    For K := 1 To Bn Do Bb[K - 1] := Ord(Bnd[K]);
    Alt := Med = 'multipart/alternative';
    { decoupage en parties }
    PN := 0; PS := -1; I := 0; Last := False;
    While (I < BL) And Not Last Do
    Begin
      S := I;
      While (I < BL) And (PByt(BA + I)^ <> 10) Do Inc(I);
      E := I;
      If (E > S) And (PByt(BA + E - 1)^ = 13) Then Dec(E);
      Inc(I);
      If (E - S >= Bn) Then
      Begin
        K := 0;
        While (K < Bn) And (PByt(BA + S + K)^ = Bb[K]) Do Inc(K);
        If K = Bn Then
        Begin
          If (PS >= 0) And (PN < 64) Then
          Begin
            PartS[PN] := PS; PartE[PN] := S;
            Inc(PN);
          End;
          PS := I;
          If (E - S >= Bn + 2) And (PByt(BA + S + Bn)^ = 45) And (PByt(BA + S + Bn + 1)^ = 45) Then Last := True;
        End;
      End;
    End;
    If (PS >= 0) And Not Last And (PN < 64) Then
    Begin
      PartS[PN] := PS; PartE[PN] := BL;
      Inc(PN);
    End;
    Pick := -1;
    If Alt Then
    Begin
      { la partie text/plain, sinon la premiere }
      For K := PN - 1 DownTo 0 Do
      Begin
        PH := HeadEnd(BA + PartS[K], PartE[K] - PartS[K]);
        If MediaOf(HdrStrIn(BA + PartS[K], PH, 'content-type')) = 'text/plain' Then Pick := K;
        If (MediaOf(HdrStrIn(BA + PartS[K], PH, 'content-type')) = '') And (Pick < 0) Then Pick := K;
      End;
      If (Pick < 0) And (PN > 0) Then Pick := 0;
    End;
    For K := 0 To PN - 1 Do
      If (Pick < 0) Or (K = Pick) Then
      Begin
        PH := HeadEnd(BA + PartS[K], PartE[K] - PartS[K]);
        DoEntity(BA + PartS[K], PH, BA + PartS[K] + PH, PartE[K] - PartS[K] - PH, Depth + 1);
      End;
    Exit;
  End;
  Cs := CsCode(CtParam(Ct, 'charset'));
  If (Med = 'text/plain') And Not (IsAtt And ShownText) Then
  Begin
    If ShownText Then AddStr(LK_SEP, 0, '');
    If (LowS(TrimS(Cte)) = 'base64') Or (LowS(TrimS(Cte)) = 'quoted-printable') Then
    Begin
      L := DecodePart(BA, BL, Cte, DecMem);
      AddBody(DecMem, L, Cs, Pos('format=flowed', LowS(Ct)) > 0, Pos('delsp=yes', LowS(Ct)) > 0);
    End
    Else AddBody(BA, BL, Cs, Pos('format=flowed', LowS(Ct)) > 0, Pos('delsp=yes', LowS(Ct)) > 0);
    Exit;
  End;
  If (Med = 'text/html') And Not ShownText And Not IsAtt Then
  Begin
    L := DecodePart(BA, BL, Cte, DecMem);
    { le texte est ecrit apres les octets decodes }
    L := HtmlToText(DecMem, L, DecMem + ArtSize Div 2, Cs);
    AddStr(LK_INFO, 0, '[Texte HTML converti]');
    AddBody(DecMem + ArtSize Div 2, L, Cs, False, False);
    Exit;
  End;
  Enc := 0;
  If LowS(TrimS(Cte)) = 'base64' Then Enc := 1
  Else If LowS(TrimS(Cte)) = 'quoted-printable' Then Enc := 2;
  AddAtt(Nm, Med, BA, BL, Enc);
End;

{ source brute de l'article (Affichage, Source de l'article) }
Procedure ShowSource;
Var I, S, E : LongInt;
Begin
  I := 0;
  While I < ArtLen Do
  Begin
    S := I;
    While (I < ArtLen) And (PByt(ArtMem + I)^ <> 10) Do Inc(I);
    E := I;
    If (E > S) And (PByt(ArtMem + E - 1)^ = 13) Then Dec(E);
    Inc(I);
    BodyLine(ArtMem + S, E - S, 0);
  End;
End;

{ toutes les lignes d'en-tete, decodees }
Procedure ShowAllHeaders;
Var I, S, E, K, L : LongInt; Nm : String;
Begin
  I := 0;
  While I < HdrEnd Do
  Begin
    S := I;
    While (I < HdrEnd) And (PByt(ArtMem + I)^ <> 10) Do Inc(I);
    Inc(I);
    If (S < HdrEnd) And (PByt(ArtMem + S)^ <> 32) And (PByt(ArtMem + S)^ <> 9) And (PByt(ArtMem + S)^ <> 13) Then
    Begin
      Nm := '';
      K := S;
      While (K < HdrEnd) And (PByt(ArtMem + K)^ <> 58) And (PByt(ArtMem + K)^ > 32) And (Length(Nm) < 60) Do
      Begin
        Nm := Nm + Chr(PByt(ArtMem + K)^);
        Inc(K);
      End;
      L := HdrRawIn(ArtMem + S, HdrEnd - S, Nm, LongInt(@HBuf), 4000);
      AddHdrLine(Nm + ' :', DecHdrA(LongInt(@HBuf), L));
    End;
  End;
End;

{ analyse de l'article recu (ArtMem, ArtLen) }
Procedure ParseArticle;
Var Nm, Ad, S, Ua : String; K : LongInt;
Begin
  ClearText;
  ShownText := False; InSig := False;
  HdrEnd := HeadEnd(ArtMem, ArtLen);
  CurMid := TrimS(HdrStrIn(ArtMem, HdrEnd, 'message-id'));
  CurSubj := HdrDecIn(ArtMem, HdrEnd, 'subject');
  CurFromRaw := HdrDecIn(ArtMem, HdrEnd, 'from');
  SplitFrom(CurFromRaw, Nm, Ad);
  CurFromNm := Nm; CurFromAd := Ad;
  CurGroups := TrimS(HdrStrIn(ArtMem, HdrEnd, 'newsgroups'));
  CurFollow := TrimS(HdrStrIn(ArtMem, HdrEnd, 'followup-to'));
  CurDate := HdrStrIn(ArtMem, HdrEnd, 'date');
  CurRefLen := HdrRawIn(ArtMem, HdrEnd, 'references', LongInt(@CurRefs), 1000);
  For K := 0 To CurRefLen - 1 Do
    If CurRefs[K] = 9 Then CurRefs[K] := 32;
  If OptSource Then
  Begin
    ShowSource;
    Exit;
  End;
  If OptAllHdr Then ShowAllHeaders
  Else
  Begin
    AddStr(LK_SUBJ, 0, CurSubj);
    AddHdrLine('De :', CurFromRaw);
    ParseDate(CurDate, S);
    If S <> '' Then AddHdrLine('Date :', S + '  (' + TrimS(CurDate) + ')')
    Else AddHdrLine('Date :', CurDate);
    AddHdrLine('Groupes :', CurGroups);
    If CurFollow <> '' Then AddHdrLine('Suivi '#133' :', CurFollow);
    AddHdrLine('Organisation :', HdrDecIn(ArtMem, HdrEnd, 'organization'));
    Ua := HdrDecIn(ArtMem, HdrEnd, 'user-agent');
    If Ua = '' Then Ua := HdrDecIn(ArtMem, HdrEnd, 'x-newsreader');
    AddHdrLine('Logiciel :', Ua);
  End;
  AddStr(LK_SEP, 0, '');
  DoEntity(ArtMem, HdrEnd, ArtMem + HdrEnd, ArtLen - HdrEnd, 0);
  If Not ShownText And (AttN = 0) Then AddStr(LK_INFO, 0, '(article sans texte)');
End;

{ rangees apres retour a la ligne a Cols colonnes }
Procedure WrapArticle(Cols : LongInt);
Var I, P, Av, B, Ind, Len, S : LongInt; First : Boolean;
Begin
  RowCnt := 0;
  If Cols < 10 Then Cols := 10;
  ACols := Cols;
  For I := 0 To LnN - 1 Do
  Begin
    Len := LnL^[I]; S := LnS^[I];
    If LnK[I] = LK_HDR Then Ind := HdrW Else Ind := 0;
    If (Len = 0) Or (LnK[I] = LK_SEP) Then
    Begin
      If RowCnt < MaxRows Then
      Begin
        RwL^[RowCnt] := I; RwO^[RowCnt] := 0; RwN^[RowCnt] := 0; RwC[RowCnt] := 0;
        Inc(RowCnt);
      End;
    End
    Else
    Begin
      P := 0; First := True;
      While (P < Len) And (RowCnt < MaxRows) Do
      Begin
        If First Then Av := Cols Else Av := Cols - Ind;
        If Av < 8 Then Av := 8;
        If Len - P <= Av Then B := Len
        Else
        Begin
          B := P + Av;
          While (B > P + Av Div 3) And (PByt(TxtMem + S + B)^ <> 32) Do Dec(B);
          If B <= P + Av Div 3 Then B := P + Av;
        End;
        RwL^[RowCnt] := I; RwO^[RowCnt] := P; RwN^[RowCnt] := B - P;
        If First Then RwC[RowCnt] := 0 Else RwC[RowCnt] := 1;
        Inc(RowCnt);
        P := B;
        While (P < Len) And (PByt(TxtMem + S + P)^ = 32) And Not First Do Inc(P);
        If (P < Len) And (PByt(TxtMem + S + P)^ = 32) Then Inc(P);
        First := False;
      End;
    End;
  End;
End;

{ texte d'une rangee }
Function RowText(R : LongInt) : String;
Var S : String; K, A, N : LongInt;
Begin
  S := '';
  If (R >= 0) And (R < RowCnt) Then
  Begin
    A := TxtMem + LnS^[RwL^[R]] + RwO^[R];
    N := MinI(RwN^[R], 250);
    For K := 0 To N - 1 Do S := S + Chr(PByt(A + K)^);
  End;
  RowText := S;
End;

{ ligne logique entiere (pour copier) : au plus 255 caracteres par morceau }
Function LineText(I, From : LongInt) : String;
Var S : String; K, A, N : LongInt;
Begin
  S := '';
  If (I >= 0) And (I < LnN) Then
  Begin
    A := TxtMem + LnS^[I];
    N := MinI(LnL^[I] - From, 255);
    For K := 0 To N - 1 Do S := S + Chr(PByt(A + From + K)^);
  End;
  LineText := S;
End;

{ ---- pieces jointes : decodage et enregistrement ---- }

Function UuDecode(A, N, Dst : LongInt) : LongInt;
Var I, S, E, Cnt, L, K, C0, C1, C2, C3 : LongInt;
Begin
  L := 0; I := 0;
  While I < N Do
  Begin
    S := I;
    While (I < N) And (PByt(A + I)^ <> 10) Do Inc(I);
    E := I;
    If (E > S) And (PByt(A + E - 1)^ = 13) Then Dec(E);
    Inc(I);
    If E > S Then
    Begin
      Cnt := (PByt(A + S)^ - 32) And 63;
      K := S + 1;
      While (Cnt > 0) And (K + 3 < E + 4) Do
      Begin
        If K < E Then C0 := (PByt(A + K)^ - 32) And 63 Else C0 := 0;
        If K + 1 < E Then C1 := (PByt(A + K + 1)^ - 32) And 63 Else C1 := 0;
        If K + 2 < E Then C2 := (PByt(A + K + 2)^ - 32) And 63 Else C2 := 0;
        If K + 3 < E Then C3 := (PByt(A + K + 3)^ - 32) And 63 Else C3 := 0;
        PByt(Dst + L)^ := ((C0 Shl 2) Or (C1 Shr 4)) And 255; Inc(L); Dec(Cnt);
        If Cnt > 0 Then
        Begin
          PByt(Dst + L)^ := ((C1 Shl 4) Or (C2 Shr 2)) And 255; Inc(L); Dec(Cnt);
        End;
        If Cnt > 0 Then
        Begin
          PByt(Dst + L)^ := ((C2 Shl 6) Or C3) And 255; Inc(L); Dec(Cnt);
        End;
        K := K + 4;
      End;
    End;
  End;
  UuDecode := L;
End;

Function SaveAttachment(K : LongInt; Dir : String) : String;
Var L : LongInt; P : String;
Begin
  SaveAttachment := '';
  If (K < 0) Or (K >= AttN) Then Exit;
  Case AttEnc[K] Of
    1 : L := B64Dec(AttOfs[K], AttLen[K], DecMem);
    2 : L := QpDec(AttOfs[K], AttLen[K], DecMem, False);
    3 : L := UuDecode(AttOfs[K], AttLen[K], DecMem);
  Else
    Begin
      L := MinI(AttLen[K], ArtSize);
      MoveB(AttOfs[K], DecMem, L);
    End;
  End;
  P := Dir + SafeName(AttName[K]);
  If WriteFile(P, DecMem, L) Then SaveAttachment := P;
End;

{ ==================================================================== }
{ Dessin : primitives (coordonnees vers le bas depuis le haut)          }
{ ==================================================================== }

Const
  StH = 20; TitH = 20; SpW = 5;
  TbBtns = 16;
  { barre d'outils : commandes (0 : separateur) }
  TbCmd : Array[0..TbBtns - 1] Of LongInt = (
    CM_CONNECT, CM_DISCONNECT, 0, CM_SUBSCRIBE, CM_REFRESH, 0, CM_NEWART, CM_REPLY, 0,
    CM_PREVUNREAD, CM_NEXTUNREAD, CM_TOGGLEREAD, CM_GRPREAD, 0, CM_PREFS, CM_HELPUSE);

Var
  PaintH, CW, CH, TbH, PT, PB, GX2, RX, HB, AY : LongInt;
  GW, HPct : LongInt;                  { largeur des groupes, part de la liste }
  Pane : LongInt;                      { volet actif : 0 groupes, 1 articles, 2 article }
  TbDown, TbHot : LongInt;
  Hint, Activity : String;
  ColS, ColF, ColD, ColL : LongInt;    { colonnes de la liste des articles }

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

{ texte gras : deux fois, decale d'un point }
Procedure TxtB(Hps, X, Y : LongInt; S : String; C : LongInt);
Begin
  Txt(Hps, X, Y, S, C);
  Txt(Hps, X + 1, Y, S, C);
End;

{ texte coupe a W points (..) }
Function Fit(S : String; W : LongInt) : String;
Var N : LongInt;
Begin
  N := W Div ChW;
  If N < 1 Then N := 0;
  If Length(S) > N Then
  Begin
    If N > 3 Then S := Copy(S, 1, N - 2) + '..' Else S := Copy(S, 1, N);
  End;
  Fit := S;
End;

{ ==================================================================== }
{ Disposition des volets                                                }
{ ==================================================================== }

Procedure WrapNow; Forward;

Procedure Layout;
Var Rc : Array[0..3] Of LongInt; H : LongInt;
Begin
  Rc[2] := 0; Rc[3] := 0;
  Dummy := WinQueryWindowRect(MainWnd, LongInt(@Rc));
  CW := Rc[2]; CH := Rc[3];
  If OptToolbar Then TbH := 30 Else TbH := 0;
  PT := TbH + 2;
  PB := CH - StH - 2;
  If PB < PT + 60 Then PB := PT + 60;
  GX2 := GW;
  If GX2 > CW Div 2 Then GX2 := CW Div 2;
  If GX2 < 100 Then GX2 := MinI(100, CW Div 3);
  RX := GX2 + SpW;
  H := PB - PT;
  HB := PT + (H * HPct) Div 100;
  If HB < PT + TitH + ChH * 2 Then HB := PT + TitH + ChH * 2;
  If HB > PB - TitH - ChH * 2 - SpW Then HB := PB - TitH - ChH * 2 - SpW;
  AY := HB + SpW;
  { barres de defilement (coordonnees de PM : origine en bas) }
  Dummy := WinSetWindowPos(GrpSb, HWND_TOP, GX2 - SbW - 1, CH - PB + 1, SbW, PB - PT - TitH - 2,
                           SWP_MOVE Or SWP_SIZE Or SWP_SHOW);
  Dummy := WinSetWindowPos(HdrSb, HWND_TOP, CW - SbW - 1, CH - HB + 1, SbW, HB - PT - TitH - 2,
                           SWP_MOVE Or SWP_SIZE Or SWP_SHOW);
  Dummy := WinSetWindowPos(ArtSb, HWND_TOP, CW - SbW - 1, CH - PB + 1, SbW, PB - AY - TitH - 2,
                           SWP_MOVE Or SWP_SIZE Or SWP_SHOW);
  { colonnes : lignes, date, auteur, sujet }
  ColL := CW - SbW - 2 - 6 * ChW;
  ColD := ColL - 15 * ChW;
  ColF := ColD - MaxI(10 * ChW, (CW - RX) * 22 Div 100);
  ColS := RX + 14;
  If ColF < ColS + 12 * ChW Then
  Begin
    ColF := ColD;                      { trop etroit : pas d'auteur }
  End;
  WrapNow;
End;

Function GrpRows : LongInt;
Begin
  GrpRows := MaxI(1, (PB - PT - TitH - 2) Div ChH);
End;

Function HdrRows : LongInt;
Begin
  HdrRows := MaxI(1, (HB - PT - TitH - 2) Div ChH);
End;

Function ArtRows : LongInt;
Begin
  ArtRows := MaxI(1, (PB - AY - TitH - 2) Div ChH);
End;

Function ArtCols : LongInt;
Begin
  ArtCols := MaxI(10, (CW - SbW - 2 - RX - 10) Div ChW);
End;

Procedure WrapNow;
Begin
  If LnN > 0 Then WrapArticle(ArtCols) Else RowCnt := 0;
  If ATop > MaxI(0, RowCnt - ArtRows) Then ATop := MaxI(0, RowCnt - ArtRows);
  If ATop < 0 Then ATop := 0;
End;

Procedure InvRect(X1, Y1, X2, Y2 : LongInt);
Var Rc : Array[0..3] Of LongInt;
Begin
  If MainWnd = 0 Then Exit;
  { RECTL : gauche, bas, droite, haut (exclus) }
  Rc[0] := X1; Rc[1] := CH - Y2; Rc[2] := X2; Rc[3] := CH - Y1;
  Dummy := WinInvalidateRect(MainWnd, LongInt(@Rc), 0);
End;

Procedure InvalidateGroups;
Begin
  InvRect(0, PT, GX2 - SbW - 1, PB);
End;

Procedure InvalidateHeaders;
Begin
  InvRect(RX, PT, CW - SbW - 1, HB);
End;

Procedure InvalidateArticle;
Begin
  InvRect(RX, AY, CW - SbW - 1, PB);
End;

Procedure InvalidateStatus;
Begin
  InvRect(0, CH - StH, CW, CH);
End;

Procedure InvalidateTitles;
Begin
  InvRect(0, PT, CW, PT + TitH);
  InvRect(RX, AY, CW, AY + TitH);
End;

Procedure Invalidate;
Begin
  If MainWnd <> 0 Then Dummy := WinInvalidateRect(MainWnd, 0, 0);
End;

{ barres de defilement d'apres l'etat }
Procedure SyncScroll;
Var N, V : LongInt;
Begin
  If MainWnd = 0 Then Exit;
  N := GCount; V := GrpRows;
  If GTop > MaxI(0, N - V) Then GTop := MaxI(0, N - V);
  If GTop < 0 Then GTop := 0;
  Dummy := WinSendMsg(GrpSb, SBM_SETSCROLLBAR, GTop, Mk2(0, MaxI(0, N - V)));
  Dummy := WinSendMsg(GrpSb, SBM_SETTHUMBSIZE, Mk2(MinI(V, MaxI(1, N)), MaxI(1, N)), 0);
  N := DCount; V := HdrRows;
  If DTop > MaxI(0, N - V) Then DTop := MaxI(0, N - V);
  If DTop < 0 Then DTop := 0;
  Dummy := WinSendMsg(HdrSb, SBM_SETSCROLLBAR, DTop, Mk2(0, MaxI(0, N - V)));
  Dummy := WinSendMsg(HdrSb, SBM_SETTHUMBSIZE, Mk2(MinI(V, MaxI(1, N)), MaxI(1, N)), 0);
  N := RowCnt; V := ArtRows;
  If ATop > MaxI(0, N - V) Then ATop := MaxI(0, N - V);
  If ATop < 0 Then ATop := 0;
  Dummy := WinSendMsg(ArtSb, SBM_SETSCROLLBAR, ATop, Mk2(0, MaxI(0, N - V)));
  Dummy := WinSendMsg(ArtSb, SBM_SETTHUMBSIZE, Mk2(MinI(V, MaxI(1, N)), MaxI(1, N)), 0);
End;

{ la rangee choisie reste visible }
Procedure ShowGroupRow;
Begin
  If GCur < GTop Then GTop := GCur;
  If GCur >= GTop + GrpRows Then GTop := GCur - GrpRows + 1;
  If GTop < 0 Then GTop := 0;
End;

Procedure ShowHdrRow;
Begin
  If DCur < 0 Then Exit;
  If DCur < DTop Then DTop := DCur;
  If DCur >= DTop + HdrRows Then DTop := DCur - HdrRows + 1;
  If DTop < 0 Then DTop := 0;
End;

{ ==================================================================== }
{ Icones de la barre d'outils (20 x 20)                                 }
{ ==================================================================== }

Procedure Sheet(Hps, X, Y : LongInt);
Begin
  Bar(Hps, X + 3, Y + 1, X + 15, Y + 19, ClrShadow);
  Bar(Hps, X + 4, Y + 2, X + 14, Y + 18, ClrWhite);
End;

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
    CM_SUBSCRIBE :
      Begin
        { liste des groupes et coche }
        Sheet(Hps, X, Y);
        For K := 0 To 4 Do Line(Hps, X + 6, Y + 4 + K * 3, X + 12, Y + 4 + K * 3, C1);
        Line(Hps, X + 11, Y + 14, X + 13, Y + 17, C2);
        Line(Hps, X + 13, Y + 17, X + 18, Y + 10, C2);
        Line(Hps, X + 12, Y + 14, X + 14, Y + 17, C2);
        Line(Hps, X + 14, Y + 17, X + 19, Y + 10, C2);
      End;
    CM_REFRESH :
      Begin
        { fleches en rond }
        For K := 0 To 1 Do
        Begin
          Line(Hps, X + 6 + K, Y + 4, X + 14, Y + 4 + K, C2);
          Line(Hps, X + 15 + K, Y + 5, X + 16 + K, Y + 11, C2);
          Line(Hps, X + 14 - K, Y + 16, X + 6, Y + 16 - K, C2);
          Line(Hps, X + 4 + K, Y + 15, X + 3 + K, Y + 9, C2);
        End;
        For K := 0 To 3 Do Line(Hps, X + 13 + K, Y + 11 - K, X + 19 - K, Y + 11 - K, C2);
        For K := 0 To 3 Do Line(Hps, X + 1 + K, Y + 9 + K, X + 7 - K, Y + 9 + K, C2);
      End;
    CM_NEWART :
      Begin
        Sheet(Hps, X, Y);
        For K := 0 To 3 Do Line(Hps, X + 6, Y + 5 + K * 3, X + 12, Y + 5 + K * 3, ClrShadow);
        { crayon }
        For K := 0 To 2 Do Line(Hps, X + 9 + K, Y + 16, X + 18 + K, Y + 7, $C08000);
        Line(Hps, X + 8, Y + 18, X + 10, Y + 16, ClrDark);
      End;
    CM_REPLY :
      Begin
        Sheet(Hps, X, Y);
        For K := 0 To 3 Do Line(Hps, X + 6, Y + 5 + K * 3, X + 12, Y + 5 + K * 3, ClrShadow);
        { fleche de retour }
        Bar(Hps, X + 9, Y + 12, X + 18, Y + 14, C1);
        Bar(Hps, X + 16, Y + 8, X + 18, Y + 14, C1);
        For K := 0 To 3 Do Line(Hps, X + 9 - K, Y + 13 - K, X + 9 - K, Y + 13 + K, C1);
      End;
    CM_NEXTUNREAD, CM_PREVUNREAD :
      Begin
        { enveloppe et fleche }
        Bar(Hps, X + 1, Y + 6, X + 13, Y + 15, ClrDark);
        Bar(Hps, X + 2, Y + 7, X + 12, Y + 14, $FFFF80);
        Line(Hps, X + 2, Y + 7, X + 7, Y + 11, ClrDark);
        Line(Hps, X + 12, Y + 7, X + 7, Y + 11, ClrDark);
        Bar(Hps, X + 15, Y + 5, X + 17, Y + 15, C1);
        If Cmd = CM_NEXTUNREAD Then
          For K := 0 To 3 Do Line(Hps, X + 13 + K, Y + 14 + K, X + 19 - K, Y + 14 + K, C1)
        Else
          For K := 0 To 3 Do Line(Hps, X + 13 + K, Y + 6 - K, X + 19 - K, Y + 6 - K, C1);
      End;
    CM_TOGGLEREAD :
      Begin
        { enveloppe ouverte }
        Bar(Hps, X + 2, Y + 8, X + 17, Y + 18, ClrDark);
        Bar(Hps, X + 3, Y + 9, X + 16, Y + 17, ClrWhite);
        Line(Hps, X + 2, Y + 8, X + 9, Y + 2, ClrDark);
        Line(Hps, X + 17, Y + 8, X + 10, Y + 2, ClrDark);
        Line(Hps, X + 3, Y + 9, X + 9, Y + 14, ClrShadow);
        Line(Hps, X + 16, Y + 9, X + 10, Y + 14, ClrShadow);
      End;
    CM_GRPREAD :
      Begin
        { pile de feuilles cochee }
        Bar(Hps, X + 5, Y + 1, X + 17, Y + 15, ClrShadow);
        Bar(Hps, X + 6, Y + 2, X + 16, Y + 14, ClrWhite);
        Bar(Hps, X + 2, Y + 4, X + 14, Y + 18, ClrShadow);
        Bar(Hps, X + 3, Y + 5, X + 13, Y + 17, ClrWhite);
        For K := 0 To 1 Do
        Begin
          Line(Hps, X + 5, Y + 11 + K, X + 8, Y + 14 + K, C2);
          Line(Hps, X + 8, Y + 14 + K, X + 15, Y + 7 + K, C2);
        End;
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
    CM_HELPUSE :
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

{ ==================================================================== }
{ Volets                                                                }
{ ==================================================================== }

{ barre de titre d'un volet (active : bleu marine, comme les cadres d'OS/2) }
Procedure PaneTitle(Hps, X1, Y1, X2 : LongInt; S : String; Active : Boolean);
Begin
  If Active Then
  Begin
    Bar(Hps, X1, Y1, X2, Y1 + TitH, ClrNavy);
    TxtB(Hps, X1 + 6, Y1 + 2, Fit(S, X2 - X1 - 12), ClrWhite);
  End
  Else
  Begin
    Bar(Hps, X1, Y1, X2, Y1 + TitH, ClrShadow);
    TxtB(Hps, X1 + 6, Y1 + 2, Fit(S, X2 - X1 - 12), ClrFace);
  End;
End;

Var
  ConnLabel : String;                  { nom du serveur pour les titres }

Procedure PaintGroups(Hps : LongInt);
Var K, Y, R, X2, Fg, Bg, U : LongInt; S, N : String;
Begin
  X2 := GX2 - SbW - 1;
  If GCount > 0 Then S := 'Groupes (' + IStr(GCount) + ')' Else S := 'Groupes';
  PaneTitle(Hps, 0, PT, GX2, S, Pane = 0);
  Bar(Hps, 0, PT + TitH, X2, PB, ClrWhite);
  Bevel(Hps, 0, PT + TitH, X2 + 1, PB, False);
  If GCount = 0 Then
  Begin
    Txt(Hps, 6, PT + TitH + 6, Fit('Aucun abonnement.', X2 - 10), ClrShadow);
    Txt(Hps, 6, PT + TitH + 6 + ChH, Fit('Groupe, Abonnements...', X2 - 10), ClrShadow);
    Exit;
  End;
  For R := 0 To GrpRows - 1 Do
  Begin
    K := GTop + R;
    If K >= GCount Then Break;
    Y := PT + TitH + 2 + R * ChH;
    U := Grp^[K].Unread;
    If U > 0 Then N := IStr(U) Else If U = 0 Then N := '' Else N := '?';
    If K = GCur Then
    Begin
      If Pane = 0 Then Bg := ClrSel Else Bg := ClrFace;
      Bar(Hps, 2, Y, X2 - 1, Y + ChH, Bg);
      If Pane = 0 Then Fg := ClrWhite Else Fg := ClrDark;
    End
    Else
    Begin
      Bg := ClrWhite;
      If U > 0 Then Fg := ClrDark Else Fg := ClrShadow;
    End;
    S := Fit(Grp^[K].Name, X2 - 10 - (Length(N) + 1) * ChW);
    If (K = GOpen) Or (U > 0) Then TxtB(Hps, 5, Y, S, Fg) Else Txt(Hps, 5, Y, S, Fg);
    If N <> '' Then
    Begin
      If (K = GCur) And (Pane = 0) Then Txt(Hps, X2 - 4 - Length(N) * ChW, Y, N, ClrWhite)
      Else Txt(Hps, X2 - 4 - Length(N) * ChW, Y, N, ClrBlue);
    End;
  End;
End;

{ en-tete d'une colonne (cliquable pour trier) }
Procedure ColHead(Hps, X1, X2 : LongInt; S : String; Key : LongInt);
Var Y : LongInt;
Begin
  Y := PT;
  If X2 <= X1 + 4 Then Exit;
  Bar(Hps, X1, Y, X2, Y + TitH, ClrFace);
  Bevel(Hps, X1, Y, X2, Y + TitH, True);
  If (Key = SortBy) And Not ((Key = 0) And OptThreads And False) Then
  Begin
    If SortDesc Then S := S + ' v' Else S := S + ' ^';
  End;
  If (Pane = 1) Then TxtB(Hps, X1 + 4, Y + 2, Fit(S, X2 - X1 - 6), ClrNavy)
  Else Txt(Hps, X1 + 4, Y + 2, Fit(S, X2 - X1 - 6), ClrDark);
End;

Procedure PaintHeaders(Hps : LongInt);
Var R, K, I, Y, X, D, Fg, Bg, X2 : LongInt; S : String; Unr, Sel : Boolean;
Begin
  X2 := CW - SbW - 1;
  ColHead(Hps, RX, ColS + 2, '', 1);
  If OptThreads Then S := 'Sujet (fils)' Else S := 'Sujet';
  ColHead(Hps, ColS + 2, ColF, S, 2);
  If ColF < ColD Then ColHead(Hps, ColF, ColD, 'De', 3);
  ColHead(Hps, ColD, ColL, 'Date', 0);
  ColHead(Hps, ColL, X2, 'Lignes', 1);
  Bar(Hps, X2, PT, CW, PT + TitH, ClrFace);
  Bar(Hps, RX, PT + TitH, X2, HB, ClrWhite);
  Bevel(Hps, RX, PT + TitH, X2 + 1, HB, False);
  If ACount = 0 Then
  Begin
    If GOpen < 0 Then S := 'Choisissez un groupe '#133' gauche.'
    Else If Activity <> '' Then S := Activity
    Else S := 'Aucun article dans ce groupe.';
    Txt(Hps, RX + 8, PT + TitH + 6, Fit(S, X2 - RX - 16), ClrShadow);
    Exit;
  End;
  For R := 0 To HdrRows - 1 Do
  Begin
    K := DTop + R;
    If K >= DCount Then Break;
    I := Disp[K];
    Y := PT + TitH + 2 + R * ChH;
    Unr := (Arts^[I].Fl And 1) = 0;
    Sel := K = DCur;
    If Sel Then
    Begin
      If Pane = 1 Then Bg := ClrSel Else Bg := ClrFace;
      Bar(Hps, RX + 2, Y, X2 - 1, Y + ChH, Bg);
      If Pane = 1 Then Fg := ClrWhite Else Fg := ClrDark;
    End
    Else If Unr Then Fg := ClrDark
    Else Fg := ClrShadow;
    { marque des non lus }
    If Unr Then
    Begin
      If Sel And (Pane = 1) Then Bar(Hps, RX + 5, Y + 5, RX + 11, Y + 11, ClrWhite)
      Else Bar(Hps, RX + 5, Y + 5, RX + 11, Y + 11, ClrNavy);
    End;
    { sujet avec le retrait du fil }
    D := MinI(Arts^[I].Depth, 10);
    X := ColS + 4 + D * 12;
    If D > 0 Then
    Begin
      Line(Hps, X - 8, Y, X - 8, Y + 7, ClrShadow);
      Line(Hps, X - 8, Y + 7, X - 2, Y + 7, ClrShadow);
    End;
    If (D > 0) And OptThreads And (Arts^[I].Parent >= 0) And
       (BaseSubj(Arts^[I].Subj) = BaseSubj(Arts^[Arts^[I].Parent].Subj)) Then
      S := Fit(Arts^[I].Subj, ColF - X - 4)
    Else S := Fit(Arts^[I].Subj, ColF - X - 4);
    If Unr Then TxtB(Hps, X, Y, S, Fg) Else Txt(Hps, X, Y, S, Fg);
    If ColF < ColD Then Txt(Hps, ColF + 4, Y, Fit(Arts^[I].From, ColD - ColF - 8), Fg);
    Txt(Hps, ColD + 4, Y, Fit(Arts^[I].Dt, ColL - ColD - 6), Fg);
    S := IStr(Arts^[I].Lines);
    Txt(Hps, X2 - 6 - Length(S) * ChW, Y, S, Fg);
  End;
End;

{ couleur d'une ligne de l'article }
Function LineColor(I : LongInt) : LongInt;
Begin
  LineColor := ClrDark;
  Case LnK[I] Of
    LK_SIG, LK_INFO : LineColor := ClrShadow;
    LK_ATT : LineColor := ClrPurple;
    LK_TITLE, LK_SUBJ : LineColor := ClrNavy;
    LK_TEXT :
      If OptQuoteClr And (LnD[I] > 0) Then
        Case (LnD[I] - 1) Mod 4 Of
          0 : LineColor := $0000A0;
          1 : LineColor := ClrGreen;
          2 : LineColor := ClrMaroon;
          3 : LineColor := ClrTeal;
        End;
  End;
End;

{ debut d'une adresse dans S a partir de P (0 : aucune) ; Len : longueur }
Function UrlAt(Const S : String; P : LongInt; Var Len : LongInt) : LongInt;
Var K, E : LongInt; L : String;
Begin
  UrlAt := 0;
  L := LowS(S);
  K := P;
  While K <= Length(L) Do
  Begin
    If (Copy(L, K, 7) = 'http://') Or (Copy(L, K, 8) = 'https://') Or
       ((Copy(L, K, 4) = 'www.') And ((K = 1) Or (L[K - 1] = ' ') Or (L[K - 1] = '('))) Then
    Begin
      E := K;
      While (E <= Length(S)) And Not (S[E] In [' ', '>', '"', ')', '<', ']']) Do Inc(E);
      While (E > K) And (S[E - 1] In ['.', ',', ';', ':', '!', '?']) Do Dec(E);
      Len := E - K;
      UrlAt := K;
      Exit;
    End;
    Inc(K);
  End;
End;

Function ArtTitle : String; Forward;

Procedure PaintArticle(Hps : LongInt);
Var R, K, I, Y, X, X2, C, U, Ul, P : LongInt; S, T : String; Sel : Boolean;
Begin
  X2 := CW - SbW - 1;
  PaneTitle(Hps, RX, AY, CW, ArtTitle, Pane = 2);
  Bar(Hps, RX, AY + TitH, X2, PB, ClrWhite);
  Bevel(Hps, RX, AY + TitH, X2 + 1, PB, False);
  X := RX + 6;
  For R := 0 To ArtRows - 1 Do
  Begin
    K := ATop + R;
    If K >= RowCnt Then Break;
    I := RwL^[K];
    Y := AY + TitH + 2 + R * ChH;
    Sel := (ASelA >= 0) And (K >= MinI(ASelA, ASelB)) And (K <= MaxI(ASelA, ASelB));
    If LnK[I] = LK_HDR Then Bar(Hps, RX + 2, Y, X2 - 1, Y + ChH, ClrLight)
    Else If LnK[I] = LK_SUBJ Then Bar(Hps, RX + 2, Y, X2 - 1, Y + ChH, ClrLight);
    If Sel Then Bar(Hps, RX + 2, Y, X2 - 1, Y + ChH, ClrSel);
    If LnK[I] = LK_SEP Then
    Begin
      Line(Hps, RX + 4, Y + 7, X2 - 4, Y + 7, ClrShadow);
      Line(Hps, RX + 4, Y + 8, X2 - 4, Y + 8, ClrHi);
    End
    Else
    Begin
      S := RowText(K);
      If Sel Then C := ClrWhite Else C := LineColor(I);
      If LnK[I] = LK_HDR Then
      Begin
        If RwC[K] = 0 Then
        Begin
          If Sel Then TxtB(Hps, X, Y, Copy(S, 1, HdrW), ClrWhite)
          Else TxtB(Hps, X, Y, Copy(S, 1, HdrW), ClrNavy);
          Txt(Hps, X + HdrW * ChW, Y, Copy(S, HdrW + 1, 255), C);
        End
        Else Txt(Hps, X + HdrW * ChW, Y, S, C);
      End
      Else If (LnK[I] = LK_SUBJ) Or (LnK[I] = LK_TITLE) Then TxtB(Hps, X, Y, S, C)
      Else
      Begin
        Txt(Hps, X, Y, S, C);
        { adresses soulignees en bleu }
        P := 1;
        Repeat
          U := UrlAt(S, P, Ul);
          If U > 0 Then
          Begin
            T := Copy(S, U, Ul);
            If Not Sel Then
            Begin
              Bar(Hps, X + (U - 1) * ChW, Y, X + (U - 1 + Ul) * ChW, Y + ChH, ClrWhite);
              Txt(Hps, X + (U - 1) * ChW, Y, T, ClrBlue);
              Line(Hps, X + (U - 1) * ChW, Y + ChH - 2, X + (U - 1 + Ul) * ChW - 1, Y + ChH - 2, ClrBlue);
            End;
            P := U + MaxI(1, Ul);
          End;
        Until U = 0;
      End;
    End;
  End;
  If (RowCnt = 0) And (ArtKind = 0) Then
  Begin
    If DCount > 0 Then S := 'Choisissez un article dans la liste.'
    Else S := '';
    Txt(Hps, RX + 8, AY + TitH + 6, Fit(S, X2 - RX - 16), ClrShadow);
  End;
End;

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

Var
  NetPhase : LongInt;                  { 0 deconnecte, 1 resolution, 2 connexion, 3 TLS, 4 connecte }
  Ready, PostOk, AuthOk : Boolean;

Procedure PaintStatus(Hps : LongInt);
Var Y, X1, X2 : LongInt; S : String;
Begin
  Y := CH - StH;
  Bar(Hps, 0, Y, CW, CH, ClrFace);
  Line(Hps, 0, Y, CW - 1, Y, ClrHi);
  If Hint <> '' Then
  Begin
    Panel(Hps, 2, CW - 2, Hint, ClrDark);
    Exit;
  End;
  X1 := CW * 30 Div 100; X2 := CW * 62 Div 100;
  Case NetPhase Of
    0 : S := 'Non connect'#130;
    1 : S := 'R'#130'solution de ' + CfHost + '...';
    2 : S := 'Connexion '#133' ' + CfHost + '...';
    3 : S := 'N'#130'gociation TLS...';
    4 :
      Begin
        S := CfHost;
        If CfTls Then S := S + ' (' + TlsName + ')';
        If Not Ready Then S := S + ' - ouverture...'
        Else If Not PostOk Then S := S + ' - lecture seule';
      End;
  End;
  Panel(Hps, 2, X1, S, ClrDark);
  S := '';
  If (GOpen >= 0) And (GOpen < GCount) Then
  Begin
    S := IStr(ACount) + ' articles';
    If Grp^[GOpen].Unread >= 0 Then S := S + ', ' + IStr(Grp^[GOpen].Unread) + ' non lus';
  End;
  Panel(Hps, X1, X2, S, ClrDark);
  Panel(Hps, X2, CW - 2, Activity, ClrNavy);
End;

Procedure PaintAll(H : LongInt);
Var Hps, Top, Bot, L, R : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  Rc[0] := 0; Rc[1] := 0; Rc[2] := CW; Rc[3] := CH;
  Hps := WinBeginPaint(H, 0, LongInt(@Rc));
  If Hps = 0 Then Exit;
  PaintH := CH;
  Dummy := GpiCreateLogColorTable(Hps, 0, 3, 0, 0, 0);
  { zone a refaire, en coordonnees vers le bas }
  Top := CH - Rc[3]; Bot := CH - Rc[1]; L := Rc[0]; R := Rc[2];
  If (Top < TbH) And OptToolbar Then PaintToolbar(Hps);
  If (Bot > PT) And (Top < PB) Then
  Begin
    If L < GX2 Then PaintGroups(Hps);
    If R > GX2 Then
    Begin
      If (Top < HB) Then PaintHeaders(Hps);
      If (Bot > AY) Then PaintArticle(Hps);
      { separateurs }
      Bar(Hps, GX2, PT, RX, PB, ClrFace);
      Bar(Hps, RX, HB, CW, AY, ClrFace);
    End;
  End;
  If Top < PT Then Bar(Hps, 0, TbH, CW, PT, ClrFace);
  If Bot > PB Then
  Begin
    Bar(Hps, 0, PB, CW, CH - StH, ClrFace);
    PaintStatus(Hps);
  End;
  Dummy := WinEndPaint(Hps);
End;

{ ==================================================================== }
{ Protocole NNTP : file de commandes et reponses                        }
{ Une commande a la fois ; la reponse (et ses donnees en plusieurs      }
{ lignes terminees par un point seul) est traitee ligne par ligne au    }
{ fil de l'arrivee, puis la commande suivante part.                     }
{ ==================================================================== }

Const
  K_NONE = 0; K_GREET = 1; K_CAPS = 2; K_MODE = 3; K_USER = 4; K_PASS = 5; K_GROUP = 6;
  K_OVER = 7; K_ARTICLE = 8; K_LIST = 9; K_DESC = 10; K_POST = 11; K_POSTDATA = 12;
  K_DATE = 13; K_QUIT = 14; K_XOVER = 15; K_ARTMID = 16;
  { K_GROUP, B : 0 compte (non lus), 1 ouvrir, 2 reprise apres reconnexion, 3 actualiser }
  QMax = 700;

Var
  QK, QA, QB : Array[0..QMax - 1] Of LongInt;
  QN : LongInt;
  CurK, CurA, CurB : LongInt;          { commande en cours }
  InMulti : Boolean;                   { donnees en plusieurs lignes }
  MultiN : LongInt;                    { lignes recues }
  HasReader, NeedMode, HasOver, UseXover, AuthAsked, AuthWait, FirstReady : Boolean;
  Banner : String;
  ArtWant : LongInt;                   { numero d'article voulu }
  ArtWantMid : String;                 { ou son Message-ID }
  ListPat, DescPat : String;           { motifs de LIST ACTIVE / NEWSGROUPS }
  PostMem, PostLen : LongInt;          { article a envoyer (pret, avec le point final) }
  LastCmdAt, LastRecv : LongInt;
  WorkBuf : LongInt;
  Acc : Array[0..16383] Of Byte;
  AccLen : LongInt;
  UserQuit : Boolean;
  PendNextUnread, PendSubDlg, PendOpenFirst : Boolean;
  OverBase : LongInt;                  { numero de depart de la vue d'ensemble }
  ArtProgress : LongInt;
  FetchWin : LongInt;                  { articles demandes a l'ouverture }
  OverGroup, ArtGroup : LongInt;       { groupe au moment de la demande }

Procedure Push(K, A, B : LongInt);
Begin
  If QN >= QMax Then Exit;
  QK[QN] := K; QA[QN] := A; QB[QN] := B;
  Inc(QN);
End;

Procedure PushFront(K, A, B : LongInt);
Var I : LongInt;
Begin
  If QN >= QMax Then Dec(QN);
  For I := QN DownTo 1 Do
  Begin
    QK[I] := QK[I - 1]; QA[I] := QA[I - 1]; QB[I] := QB[I - 1];
  End;
  QK[0] := K; QA[0] := A; QB[0] := B;
  Inc(QN);
End;

{ une commande de ce genre attend-elle deja ? }
Function Queued(K : LongInt) : Boolean;
Var I : LongInt;
Begin
  Queued := CurK = K;
  For I := 0 To QN - 1 Do
    If QK[I] = K Then Queued := True;
End;

Procedure DropQueued(K : LongInt);
Var I, J : LongInt;
Begin
  J := 0;
  For I := 0 To QN - 1 Do
    If QK[I] <> K Then
    Begin
      QK[J] := QK[I]; QA[J] := QA[I]; QB[J] := QB[I];
      Inc(J);
    End;
  QN := J;
End;

Procedure StartConnect; Forward;
Procedure UpdateMenus; Forward;
Procedure UpdateTitle; Forward;
Procedure ShowMessage(Title : String; L1, L2 : String); Forward;
Procedure AfterArticle; Forward;
Procedure OverDone; Forward;
Procedure ListDone; Forward;
Procedure PostDone(Ok : Boolean; Msg : String); Forward;
Procedure AskLogin; Forward;

Procedure SetActivity(S : String);
Begin
  If S <> Activity Then
  Begin
    Activity := S;
    InvalidateStatus;
  End;
End;

{ envoie la commande suivante de la file }
Procedure SendNext;
Var K, A, B, G, F : LongInt; S : String;
Begin
  If (CurK <> K_NONE) Or AuthWait Then Exit;
  If QN = 0 Then Exit;
  If NetPhase = 0 Then
  Begin
    { connexion fermee (par le serveur, apres inactivite) : on la rouvre }
    If Not UserQuit And (CfHost <> '') Then StartConnect;
    Exit;
  End;
  If (NetPhase <> 4) Or Not Ready Then
  Begin
    { pendant l'ouverture, seules les commandes d'ouverture partent }
    If Not ((QK[0] = K_CAPS) Or (QK[0] = K_MODE) Or (QK[0] = K_USER) Or (QK[0] = K_PASS)) Then Exit;
  End;
  K := QK[0]; A := QA[0]; B := QB[0];
  For G := 1 To QN - 1 Do
  Begin
    QK[G - 1] := QK[G]; QA[G - 1] := QA[G]; QB[G - 1] := QB[G];
  End;
  Dec(QN);
  S := '';
  Case K Of
    K_CAPS : S := 'CAPABILITIES';
    K_MODE : S := 'MODE READER';
    K_USER : S := 'AUTHINFO USER ' + CfUser;
    K_PASS : S := 'AUTHINFO PASS ' + CfPass;
    K_GROUP :
      If (A >= 0) And (A < GCount) Then
      Begin
        S := 'GROUP ' + Grp^[A].Name;
        If B = 1 Then SetActivity('Ouverture de ' + Grp^[A].Name + '...');
      End;
    K_OVER, K_XOVER :
      Begin
        If K = K_OVER Then S := 'OVER ' Else S := 'XOVER ';
        S := S + IStr(A) + '-' + IStr(B);
        OverGroup := GOpen;
        OverBase := A;
        OverTotal := B - A + 1;
        SetActivity('R'#130'ception des en-t'#136'tes...');
      End;
    K_ARTICLE :
      Begin
        If (ArtWant > 0) And (ArtWant <> ArtNum) Then
        Begin
          S := 'ARTICLE ' + IStr(ArtWant);
          A := ArtWant;
          SetActivity('R'#130'ception de l''article ' + IStr(ArtWant) + '...');
        End;
      End;
    K_ARTMID :
      If ArtWantMid <> '' Then
      Begin
        S := 'ARTICLE ' + ArtWantMid;
        SetActivity('R'#130'ception de l''article ' + ArtWantMid + '...');
      End;
    K_LIST :
      Begin
        { la liste des groupes du serveur : memoire prise au premier besoin }
        If Acts = Nil Then
        Begin
          Acts := PActs(NewMem(SizeOf(TActs)));
          ActIdx := PLngs(NewMem(MaxAct * 4 + 16));
        End;
        If ListPat <> '' Then S := 'LIST ACTIVE ' + ListPat Else S := 'LIST ACTIVE';
        ActN := 0; ActLoaded := False; ActSorted := False;
        SetActivity('R'#130'ception de la liste des groupes...');
      End;
    K_DESC :
      If DescPat <> '' Then
      Begin
        S := 'LIST NEWSGROUPS ' + DescPat;
        SetActivity('Descriptions des groupes...');
      End;
    K_POST :
      Begin
        S := 'POST';
        SetActivity('Envoi de l''article...');
      End;
    K_DATE : S := 'DATE';
    K_QUIT : S := 'QUIT';
  End;
  If S = '' Then
  Begin
    { commande devenue sans objet : la suivante }
    SendNext;
    Exit;
  End;
  CurK := K; CurA := A; CurB := B;
  InMulti := False; MultiN := 0;
  { le delai de reponse (90 s) part de l'envoi de la commande }
  LastCmdAt := MsCount; LastRecv := MsCount;
  QueueLine(S);
End;

{ fin de la commande en cours }
Procedure Done;
Begin
  CurK := K_NONE;
  InMulti := False;
  If QN = 0 Then SetActivity('');
End;

{ ---- donnees en plusieurs lignes ---- }

Procedure MultiLine(A, N : LongInt);
Var K, P, Hi, Lo : LongInt; S, Nm : String; St : Char;
Begin
  Inc(MultiN);
  Case CurK Of
    K_CAPS :
      Begin
        S := '';
        For K := 0 To MinI(N, 60) - 1 Do S := S + UpCase(Chr(PByt(A + K)^));
        If S = 'READER' Then HasReader := True
        Else If S = 'MODE-READER' Then NeedMode := True
        Else If Copy(S, 1, 4) = 'OVER' Then HasOver := True;
      End;
    K_OVER, K_XOVER :
      Begin
        If OverGroup = GOpen Then AddOver(A, N);
        If (MultiN Mod 50) = 0 Then
          SetActivity('En-t'#136'tes : ' + IStr(MultiN) + ' / ' + IStr(OverTotal));
      End;
    K_ARTICLE, K_ARTMID :
      Begin
        If ArtLen + N + 2 < ArtSize Then
        Begin
          MoveB(A, ArtMem + ArtLen, N);
          ArtLen := ArtLen + N;
          PByt(ArtMem + ArtLen)^ := 13; PByt(ArtMem + ArtLen + 1)^ := 10;
          ArtLen := ArtLen + 2;
        End;
        If (MultiN Mod 400) = 0 Then SetActivity('Article : ' + SizeStr(ArtLen));
      End;
    K_LIST :
      If (ActN < MaxAct) And (Acts <> Nil) Then
      Begin
        { nom haut bas statut }
        Nm := '';
        K := 0;
        While (K < N) And (PByt(A + K)^ > 32) Do
        Begin
          If Length(Nm) < 79 Then Nm := Nm + Chr(PByt(A + K)^);
          Inc(K);
        End;
        S := '';
        While K < N Do
        Begin
          If Length(S) < 60 Then S := S + Chr(PByt(A + K)^);
          Inc(K);
        End;
        Hi := SInt(Word1(S), 0);
        Lo := SInt(Word1(S), 0);
        If S <> '' Then St := S[1] Else St := 'y';
        Acts^[ActN].Name := Nm;
        Acts^[ActN].Hi := Hi; Acts^[ActN].Lo := Lo; Acts^[ActN].St := St;
        Acts^[ActN].Desc := '';
        Inc(ActN);
        If (ActN Mod 500) = 0 Then SetActivity('Groupes : ' + IStr(ActN));
      End;
    K_DESC :
      Begin
        Nm := '';
        K := 0;
        While (K < N) And (PByt(A + K)^ > 32) Do
        Begin
          If Length(Nm) < 79 Then Nm := Nm + Chr(PByt(A + K)^);
          Inc(K);
        End;
        While (K < N) And (PByt(A + K)^ <= 32) Do Inc(K);
        P := ActFind(Nm);
        If P >= 0 Then Acts^[P].Desc := Copy(DecHdrA(A + K, N - K), 1, 59);
      End;
  End;
End;

Procedure BecomeReady; Forward;

{ apres CAPABILITIES : MODE READER, puis AUTHINFO, puis pret }
Procedure AfterCaps;
Begin
  If (CfUser <> '') And (CfPass <> '') And Not AuthOk Then PushFront(K_USER, 0, 0);
  If NeedMode And Not HasReader Then PushFront(K_MODE, 0, 0);
  If (QN = 0) Or Not ((QK[0] = K_MODE) Or (QK[0] = K_USER)) Then BecomeReady;
End;

Procedure MultiEnd;
Var K : LongInt;
Begin
  K := CurK;
  Done;
  Case K Of
    K_CAPS : AfterCaps;
    K_OVER, K_XOVER : If OverGroup = GOpen Then OverDone;
    K_ARTICLE, K_ARTMID : AfterArticle;
    K_LIST, K_DESC : ListDone;
  End;
End;

{ la connexion devient utilisable : commandes en attente, groupes }
Procedure BecomeReady;
Var G : LongInt;
Begin
  Ready := True;
  SetActivity('');
  If FirstReady Then
  Begin
    FirstReady := False;
    { nombre de non lus de chaque groupe abonne }
    For G := GCount - 1 DownTo 0 Do PushFront(K_GROUP, G, 0);
    If GCount = 0 Then
    Begin
      ListPat := '';
      If Not Queued(K_LIST) Then Push(K_LIST, 0, 0);
      PendSubDlg := True;
    End;
  End;
  { reprise du groupe ouvert apres une reconnexion }
  If (GOpen >= 0) And (GOpen < GCount) Then PushFront(K_GROUP, GOpen, 2);
  UpdateMenus;
  InvalidateStatus;
End;

{ ---- une ligne de reponse (code a 3 chiffres) ---- }

Procedure Response(A, N : LongInt);
Var Code, K, E, Lo, Hi, Cnt : LongInt; S, T, Nm : String;
Begin
  S := '';
  For K := 0 To MinI(N, 250) - 1 Do S := S + Chr(PByt(A + K)^);
  Val(Copy(S, 1, 3), Code, E);
  If E <> 0 Then Exit;
  T := TrimS(Copy(S, 5, 250));
  { authentification demandee par le serveur }
  If (Code = 480) And (CurK <> K_USER) And (CurK <> K_PASS) Then
  Begin
    K := CurK;
    If K = K_POSTDATA Then K := K_POST;
    PushFront(K, CurA, CurB);
    Done;
    If (CfUser <> '') And (CfPass <> '') And Not AuthAsked Then
    Begin
      AuthAsked := True;
      PushFront(K_USER, 0, 0);
    End
    Else
    Begin
      AuthWait := True;
      Dummy := WinPostMsg(MainWnd, WM_USER + 20, 0, 0);
    End;
    Exit;
  End;
  Case CurK Of
    K_GREET :
      Begin
        Done;
        If (Code = 200) Or (Code = 201) Then
        Begin
          PostOk := Code = 200;
          Banner := T;
          HasReader := False; NeedMode := False; HasOver := False;
          PushFront(K_CAPS, 0, 0);
        End
        Else
        Begin
          ShowMessage('Connexion refus'#130'e', 'Le serveur refuse la connexion :', S);
          UserQuit := True;
          NetStop := True;
        End;
      End;
    K_CAPS :
      If Code = 101 Then InMulti := True
      Else
      Begin
        { serveur ancien sans CAPABILITIES : MODE READER quand meme }
        Done;
        HasOver := False; HasReader := False; NeedMode := True;
        AfterCaps;
      End;
    K_MODE :
      Begin
        Done;
        If (Code = 200) Or (Code = 201) Then PostOk := Code = 200;
        If ((QN = 0) Or (QK[0] <> K_USER)) And Not Ready Then BecomeReady;
      End;
    K_USER :
      Begin
        Done;
        If Code = 281 Then
        Begin
          AuthOk := True;
          If Not Ready Then BecomeReady;
        End
        Else If Code = 381 Then PushFront(K_PASS, 0, 0)
        Else
        Begin
          ShowMessage('Authentification', 'Le serveur refuse le compte ' + CfUser + ' :', S);
          CfPass := '';
          If Not Ready Then BecomeReady;
        End;
      End;
    K_PASS :
      Begin
        Done;
        If Code = 281 Then
        Begin
          AuthOk := True;
          SetActivity('Authentifi'#130' (' + CfUser + ').');
        End
        Else
        Begin
          ShowMessage('Authentification', 'Compte ou mot de passe refus'#130' :', S);
          CfPass := '';
        End;
        If Not Ready Then BecomeReady;
      End;
    K_GROUP :
      Begin
        Done;
        If Code = 211 Then
        Begin
          Cnt := SInt(Word1(T), 0);
          Lo := SInt(Word1(T), 0);
          Hi := SInt(Word1(T), 0);
          If (CurA >= 0) And (CurA < GCount) Then
          Begin
            Grp^[CurA].Cnt := Cnt; Grp^[CurA].Lo := Lo; Grp^[CurA].Hi := Hi;
            Grp^[CurA].Known := True;
            { articles disparus du serveur : comptes comme lus }
            If Lo > 1 Then AddRange(CurA, 1, Lo - 1);
            CalcUnread(CurA);
            If (CurB = 1) Or (CurB = 3) Then
            Begin
              If CurB = 1 Then
              Begin
                GOpen := CurA;
                ACount := 0; DCount := 0; DCur := -1; DTop := 0; SelArt := -1;
                OverFirst := MaxI(Lo, Hi - FetchWin + 1);
              End
              Else
              Begin
                { actualiser : les nouveaux seulement }
                If ACount > 0 Then OverFirst := Arts^[ACount - 1].Num + 1
                Else OverFirst := MaxI(Lo, Hi - OptMaxFetch + 1);
              End;
              If (Hi >= OverFirst) And (Cnt > 0) Then
              Begin
                If UseXover Then PushFront(K_XOVER, OverFirst, Hi) Else PushFront(K_OVER, OverFirst, Hi);
              End
              Else OverDone;
            End;
            InvalidateGroups;
            InvalidateStatus;
          End;
        End
        Else If Code = 411 Then
        Begin
          If (CurA >= 0) And (CurA < GCount) Then
          Begin
            Grp^[CurA].Known := False; Grp^[CurA].Unread := 0;
            If CurB = 1 Then ShowMessage('Groupe introuvable', 'Le serveur n''a pas le groupe ' + Grp^[CurA].Name + '.', S);
          End;
        End;
      End;
    K_OVER, K_XOVER :
      If Code = 224 Then
      Begin
        InMulti := True;
        MultiN := 0;
      End
      Else
      Begin
        Lo := CurA; Hi := CurB; K := CurK;
        Done;
        If ((Code = 500) Or (Code = 501)) And (K = K_OVER) And Not UseXover Then
        Begin
          UseXover := True;
          PushFront(K_XOVER, Lo, Hi);
        End
        Else OverDone;
      End;
    K_ARTICLE, K_ARTMID :
      If Code = 220 Then
      Begin
        InMulti := True;
        MultiN := 0;
        ArtLen := 0;
        If CurK = K_ARTICLE Then ArtNum := CurA
        Else
        Begin
          ArtNum := SInt(Word1(T), 0);
          If ArtNum = 0 Then ArtNum := -1;
        End;
      End
      Else
      Begin
        K := CurA;
        Done;
        ArtLen := 0;
        ArtNum := K;
        ClearText;
        ArtKind := 3;
        AddStr(LK_TITLE, 0, 'Article introuvable');
        AddStr(LK_TEXT, 0, '');
        AddStr(LK_TEXT, 0, 'Le serveur n''a plus cet article (supprim'#130', annul'#130' ou expir'#130') :');
        AddStr(LK_INFO, 0, S);
        WrapNow;
        SyncScroll;
        InvalidateArticle;
      End;
    K_LIST, K_DESC :
      If Code = 215 Then InMulti := True
      Else
      Begin
        K := CurK;
        Done;
        If K = K_LIST Then ShowMessage('Liste des groupes', 'Le serveur refuse LIST ACTIVE :', S);
      End;
    K_POST :
      If Code = 340 Then
      Begin
        { l'article part (avec son point final) }
        QueueBytes(PostMem, PostLen);
        CurK := K_POSTDATA;
      End
      Else
      Begin
        Done;
        PostDone(False, S);
      End;
    K_POSTDATA :
      Begin
        Done;
        PostDone(Code = 240, S);
      End;
    K_DATE : Done;
    K_QUIT :
      Begin
        Done;
        NetStop := True;
      End;
  Else
    Done;
  End;
End;

{ une ligne recue (sans CR LF) }
Procedure HandleLine(A, N : LongInt);
Begin
  LastRecv := MsCount;
  If InMulti Then
  Begin
    If (N = 1) And (PByt(A)^ = 46) Then
    Begin
      MultiEnd;
      Exit;
    End;
    { point double au debut : un seul }
    If (N >= 2) And (PByt(A)^ = 46) Then
    Begin
      Inc(A); Dec(N);
    End;
    MultiLine(A, N);
    Exit;
  End;
  If CurK = K_NONE Then Exit;             { ligne inattendue }
  Response(A, N);
End;

{ lecture de la file des octets recus (par morceaux de 64 Ko) }
Procedure ProcessInput;
Var N, K, S, L : LongInt; More : Boolean;
Begin
  Lock;
  N := MinI(InLen, 65536);
  If N > 0 Then
  Begin
    MoveB(InQ, WorkBuf, N);
    MoveB(InQ + N, InQ, InLen - N);
    InLen := InLen - N;
  End;
  More := InLen > 0;
  If Not More Then DataPosted := False;
  Unlock;
  S := 0;
  For K := 0 To N - 1 Do
    If PByt(WorkBuf + K)^ = 10 Then
    Begin
      L := K - S;
      If AccLen + L > 16380 Then L := 16380 - AccLen;
      If L > 0 Then MoveB(WorkBuf + S, LongInt(@Acc) + AccLen, L);
      AccLen := AccLen + MaxI(0, L);
      If (AccLen > 0) And (Acc[AccLen - 1] = 13) Then Dec(AccLen);
      HandleLine(LongInt(@Acc), AccLen);
      AccLen := 0;
      S := K + 1;
    End;
  L := N - S;
  If AccLen + L > 16380 Then L := 16380 - AccLen;
  If L > 0 Then
  Begin
    MoveB(WorkBuf + S, LongInt(@Acc) + AccLen, L);
    AccLen := AccLen + L;
  End;
  If More Then Dummy := WinPostMsg(MainWnd, WM_NNMORE, 0, NetGen);
  SendNext;
End;

{ ---- connexion ---- }

Procedure ResetServerState;
Begin
  Ready := False; PostOk := True; AuthOk := False; AuthAsked := False; AuthWait := False;
  HasReader := False; NeedMode := False; HasOver := False;
  CurK := K_NONE; InMulti := False; AccLen := 0;
  Banner := '';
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
  If NetAlive Then Exit;
  ResetServerState;
  NetHost := CfHost; NetPort := CfPort; NetTls := CfTls;
  NetTlsVer := 0;
  Lock;
  InLen := 0; OutLen := 0; DataPosted := False;
  Unlock;
  NetStop := False;
  UserQuit := False;
  Inc(NetGen);
  NetAlive := True;
  NetPhase := 1;
  ConnLabel := CfHost;
  Tid := 0;
  If DosCreateThread(LongInt(@Tid), LongInt(@NetThread), NetGen, 0, 65536) <> 0 Then
  Begin
    NetAlive := False;
    NetPhase := 0;
    ShowMessage('Erreur', 'Impossible de cr'#130'er la t'#131'che r'#130'seau.', '');
  End;
  UpdateMenus;
  UpdateTitle;
  Invalidate;
End;

{ la tache reseau est connectee : on attend l'accueil du serveur }
Procedure NetOpened;
Begin
  NetPhase := 4;
  LastRecv := MsCount; LastCmdAt := MsCount;
  CurK := K_GREET;
  CurA := 0; CurB := 0;
  SetActivity('Accueil du serveur...');
  UpdateMenus;
  Invalidate;
End;

Procedure NetClosed;
Var S : String; WasReady : Boolean;
Begin
  WasReady := Ready;
  NetPhase := 0;
  S := NetErr;
  { une commande coupee repart a la reconnexion }
  If (CurK <> K_NONE) And (CurK <> K_GREET) And (CurK <> K_QUIT) And (CurK <> K_CAPS) And
     (CurK <> K_MODE) And (CurK <> K_USER) And (CurK <> K_PASS) Then
  Begin
    If CurK = K_POSTDATA Then
      PostDone(False, 'La connexion a '#130't'#130' coup'#130'e pendant l''envoi ; l''article n''est peut-'#136'tre pas parti.')
    Else PushFront(CurK, CurA, CurB);
  End;
  ResetServerState;
  If (S <> '') And Not UserQuit And Not WasReady Then
    ShowMessage('Connexion impossible', S, 'Fichier, Connexion... pour choisir un autre serveur.')
  Else If S <> '' Then SetActivity(S)
  Else SetActivity('D'#130'connect'#130'.');
  { reconnexion a la prochaine commande (SendNext) }
  If UserQuit Then QN := 0;
  UpdateMenus;
  UpdateTitle;
  Invalidate;
End;

Procedure Disconnect;
Begin
  UserQuit := True;
  QN := 0;
  If Not NetAlive Then Exit;
  If Ready And (CurK = K_NONE) Then
  Begin
    CurK := K_QUIT;
    QueueLine('QUIT');
  End
  Else NetStop := True;
End;

{ commande a envoyer (connexion ouverte au besoin) }
Procedure Request(K, A, B : LongInt);
Begin
  Push(K, A, B);
  If NetPhase = 0 Then
  Begin
    If Not NetAlive Then StartConnect;
    { les commandes d'ouverture passeront devant }
    FirstReady := False;
  End
  Else SendNext;
End;

{ ==================================================================== }
{ Actions : groupes, articles, navigation, marques                      }
{ ==================================================================== }

Var
  MsgTitle, MsgL1, MsgL2 : String;     { message differe (boite) }
  MsgPending : Boolean;

{ message dans une boite, affichee hors du traitement du reseau }
Procedure ShowMessage(Title : String; L1, L2 : String);
Begin
  MsgTitle := Title; MsgL1 := L1; MsgL2 := L2;
  If Not MsgPending Then
  Begin
    MsgPending := True;
    Dummy := WinPostMsg(MainWnd, WM_USER + 21, 0, 0);
  End;
End;

Function ArtTitle : String;
Var S : String;
Begin
  Case ArtKind Of
    1 :
      Begin
        If ArtNum > 0 Then S := 'Article ' + IStr(ArtNum) Else S := 'Article';
        If (GOpen >= 0) And (GOpen < GCount) Then S := S + ' - ' + Grp^[GOpen].Name;
        If OptSource Then S := S + ' (source)';
      End;
    2 : S := 'Aide du Client Usenet';
    3 : S := 'Message';
  Else
    S := 'Article';
  End;
  ArtTitle := S;
End;

Procedure UpdateTitle;
Var S : String;
Begin
  If Frame = 0 Then Exit;
  S := AppName;
  If (GOpen >= 0) And (GOpen < GCount) Then S := S + ' - ' + Grp^[GOpen].Name;
  If ConnLabel <> '' Then S := S + ' [' + ConnLabel + ']';
  Dummy := WinSetWindowText(Frame, Z(S));
End;

Procedure ShowArtPane;
Begin
  WrapNow;
  SyncScroll;
  InvalidateArticle;
End;

{ fin de la vue d'ensemble du groupe ouvert }
Procedure OverDone;
Var K : LongInt;
Begin
  SetActivity('');
  If (GOpen < 0) Or (GOpen >= GCount) Then Exit;
  CountOpenUnread;
  BuildView;
  If PendNextUnread Or PendOpenFirst Then
  Begin
    PendNextUnread := False; PendOpenFirst := False;
    For K := DCount - 1 DownTo 0 Do
      If (Arts^[Disp[K]].Fl And 1) = 0 Then DCur := K;
    If DCur >= 0 Then
    Begin
      SelArt := Disp[DCur];
      ArtWant := Arts^[SelArt].Num;
      ArtGroup := GOpen;
      Request(K_ARTICLE, 0, 0);
    End;
  End;
  If DCur >= 0 Then ShowHdrRow
  Else
  Begin
    { le premier non lu, sinon la fin de la liste }
    K := 0;
    While (K < DCount) And ((Arts^[Disp[K]].Fl And 1) <> 0) Do Inc(K);
    If K >= DCount Then K := MaxI(0, DCount - HdrRows)
    Else K := MaxI(0, K - 1);
    If SortDesc Then K := 0;
    DTop := K;
  End;
  SyncScroll;
  InvalidateHeaders;
  InvalidateGroups;
  InvalidateStatus;
  UpdateTitle;
  UpdateMenus;
End;

{ article recu : analyse, affichage, marque de lecture }
Procedure AfterArticle;
Var I : LongInt;
Begin
  SetActivity('');
  ParseArticle;
  ArtKind := 1;
  ATop := 0; ASelA := -1; ASelB := -1;
  ShowArtPane;
  If (ArtGroup = GOpen) And (ArtNum > 0) Then
  Begin
    I := ArtByNum(ArtNum);
    If I >= 0 Then SetRead(I, True);
  End;
  InvalidateTitles;
  UpdateMenus;
  { une autre selection a eu lieu pendant la reception }
  If (ArtWant > 0) And (ArtWant <> ArtNum) And Not Queued(K_ARTICLE) Then Request(K_ARTICLE, 0, 0);
End;

{ rangee K de la liste des articles choisie ; Fetch : l'afficher }
Procedure SelectRow(K : LongInt; Fetch : Boolean);
Begin
  If (K < 0) Or (K >= DCount) Then Exit;
  DCur := K;
  SelArt := Disp[K];
  ShowHdrRow;
  SyncScroll;
  InvalidateHeaders;
  If Fetch Then
  Begin
    ArtWant := Arts^[SelArt].Num;
    ArtGroup := GOpen;
    If (ArtWant <> ArtNum) Or (ArtKind <> 1) Then
    Begin
      If ArtWant = ArtNum Then ArtNum := 0;
      If Not Queued(K_ARTICLE) Then Request(K_ARTICLE, 0, 0);
    End;
  End;
  UpdateMenus;
End;

{ ouvre le groupe G (vue d'ensemble des derniers articles) }
Procedure OpenGroup(G : LongInt);
Begin
  If (G < 0) Or (G >= GCount) Then Exit;
  GCur := G;
  ShowGroupRow;
  DropQueued(K_OVER); DropQueued(K_XOVER); DropQueued(K_ARTICLE);
  GOpen := G;
  ACount := 0; DCount := 0; DCur := -1; DTop := 0; SelArt := -1;
  ArtWant := 0; ArtNum := 0;
  ClearText; ArtKind := 0;
  FetchWin := OptMaxFetch;
  Request(K_GROUP, G, 1);
  SyncScroll;
  UpdateTitle;
  Invalidate;
End;

Function Unread(K : LongInt) : Boolean;
Begin
  Unread := (Arts^[Disp[K]].Fl And 1) = 0;
End;

{ article non lu suivant (puis groupe suivant) }
Procedure GoNextUnread;
Var K, G, N : LongInt;
Begin
  For K := DCur + 1 To DCount - 1 Do
    If Unread(K) Then
    Begin
      SelectRow(K, True);
      Exit;
    End;
  For K := 0 To DCur - 1 Do
    If Unread(K) Then
    Begin
      SelectRow(K, True);
      Exit;
    End;
  { groupe suivant avec des non lus }
  For N := 1 To GCount Do
  Begin
    G := (MaxI(GOpen, GCur) + N) Mod MaxI(1, GCount);
    If (G <> GOpen) And (Grp^[G].Unread > 0) Then
    Begin
      PendNextUnread := True;
      OpenGroup(G);
      Exit;
    End;
  End;
  Hint := 'Aucun article non lu.';
  InvalidateStatus;
  Dummy := WinAlarm(HWND_DESKTOP, 0);
End;

Procedure GoPrevUnread;
Var K : LongInt;
Begin
  For K := DCur - 1 DownTo 0 Do
    If Unread(K) Then
    Begin
      SelectRow(K, True);
      Exit;
    End;
  Hint := 'Aucun article non lu plus haut.';
  InvalidateStatus;
  Dummy := WinAlarm(HWND_DESKTOP, 0);
End;

{ premier non lu du fil suivant }
Procedure GoNextThread;
Var K, T : LongInt;
Begin
  If DCount = 0 Then Exit;
  If DCur >= 0 Then T := Arts^[Disp[DCur]].Thr Else T := -1;
  K := DCur + 1;
  While (K < DCount) And (Arts^[Disp[K]].Thr = T) Do Inc(K);
  While K < DCount Do
  Begin
    If Unread(K) Then
    Begin
      SelectRow(K, True);
      Exit;
    End;
    Inc(K);
  End;
  GoNextUnread;
End;

Procedure ToggleRead;
Begin
  If (SelArt < 0) Or (SelArt >= ACount) Then Exit;
  SetRead(SelArt, (Arts^[SelArt].Fl And 1) = 0);
End;

Procedure ThreadRead;
Var I, T : LongInt;
Begin
  If (SelArt < 0) Or (SelArt >= ACount) Then Exit;
  T := Arts^[SelArt].Thr;
  For I := 0 To ACount - 1 Do
    If Arts^[I].Thr = T Then SetRead(I, True);
End;

{ tout le groupe G comme lu (On) ou non lu }
Procedure GroupRead(G : LongInt; On : Boolean);
Var I : LongInt;
Begin
  If (G < 0) Or (G >= GCount) Then Exit;
  If On Then
  Begin
    If Grp^[G].Known Then AddRange(G, 1, MaxI(1, Grp^[G].Hi));
    If G = GOpen Then
      For I := 0 To ACount - 1 Do Arts^[I].Fl := Arts^[I].Fl Or 1;
    Grp^[G].Unread := 0;
  End
  Else
  Begin
    Grp^[G].RN := 0;
    If Grp^[G].Lo > 1 Then AddRange(G, 1, Grp^[G].Lo - 1);
    If G = GOpen Then
      For I := 0 To ACount - 1 Do Arts^[I].Fl := Arts^[I].Fl And Not 1;
    CalcUnread(G);
  End;
  RcDirty := True;
  If G = GOpen Then
  Begin
    CountOpenUnread;
    BuildView;
    SyncScroll;
  End;
  Invalidate;
End;

Procedure RefreshGroup;
Begin
  If (GOpen >= 0) And (GOpen < GCount) Then Request(K_GROUP, GOpen, 3)
  Else If (GCur >= 0) And (GCur < GCount) Then OpenGroup(GCur);
End;

Procedure RefreshAll;
Var G : LongInt;
Begin
  For G := 0 To GCount - 1 Do
    If G <> GOpen Then Request(K_GROUP, G, 0);
  If GOpen >= 0 Then Request(K_GROUP, GOpen, 3);
End;

{ ---- aide (affichee dans le volet de l'article) ---- }

Procedure ShowHelpKeys;
Begin
  ClearText;
  ArtKind := 2;
  AddStr(LK_TITLE, 0, 'Touches du clavier');
  AddStr(LK_SEP, 0, '');
  AddHdrLine('N, Espace', 'article non lu suivant (Espace fait d''abord d'#130'filer l''article)');
  AddHdrLine('P', 'article non lu pr'#130'c'#130'dent');
  AddHdrLine('T', 'premier non lu du fil suivant');
  AddHdrLine('M', 'marquer l''article comme lu ou non lu');
  AddHdrLine('K', 'marquer tout le fil comme lu');
  AddHdrLine('C', 'marquer tout le groupe comme lu');
  AddHdrLine('R', 'r'#130'pondre dans le groupe (texte cit'#130')');
  AddHdrLine('Ctrl+N', 'nouvel article');
  AddHdrLine('F5', 'actualiser le groupe (nouveaux articles)');
  AddHdrLine('Tab', 'volet suivant (groupes, liste, article)');
  AddHdrLine('Fl'#138'ches', 'se d'#130'placer dans le volet actif');
  AddHdrLine('Entr'#130'e', 'ouvrir le groupe ou l''article choisi');
  AddHdrLine('Pg.Pr'#130'c/Suiv', 'faire d'#130'filer');
  AddHdrLine('Ctrl+C', 'copier les lignes choisies (ou l''article)');
  AddHdrLine('Ctrl+F', 'rechercher dans l''article ou la liste');
  AddHdrLine('F1', 'aide ; F3 : quitter');
  ATop := 0;
  ShowArtPane;
  InvalidateTitles;
End;

Procedure ShowHelp;
Begin
  ClearText;
  ArtKind := 2;
  AddStr(LK_TITLE, 0, 'Client Usenet d''OS2-Zero');
  AddStr(LK_SEP, 0, '');
  AddStr(LK_TEXT, 0, 'Usenet est un r'#130'seau mondial de forums de discussion, les groupes (newsgroups), '
    + 'r'#130'partis entre des serveurs de nouvelles qui s'''#130'changent les articles. Le Client Usenet '
    + 'parle le protocole NNTP avec un de ces serveurs.');
  AddStr(LK_TEXT, 0, '');
  AddStr(LK_SUBJ, 0, 'Pour commencer');
  AddStr(LK_TEXT, 0, '1. Fichier, Connexion... : le serveur (port 119, ou 563 en TLS), et le compte '
    + 'si le serveur en demande un. Le mot de passe n''est jamais enregistr'#130'.');
  AddStr(LK_TEXT, 0, '2. Groupe, Abonnements... : la liste de tous les groupes du serveur ; tapez une '
    + 'partie du nom (ou un motif comme comp.os.*), puis S''abonner.');
  AddStr(LK_TEXT, 0, '3. Choisissez un groupe '#133' gauche : la liste des articles se remplit, en fils '
    + 'de discussion. Un article choisi s''affiche en bas et devient lu.');
  AddStr(LK_TEXT, 0, '4. Article, R'#130'pondre (R) ou Nouvel article (Ctrl+N) : votre nom et votre '
    + 'adresse se r'#130'glent dans Options, Identit'#130'.');
  AddStr(LK_TEXT, 0, '');
  AddStr(LK_SUBJ, 0, 'Lecture');
  AddStr(LK_TEXT, 0, '- Les citations (> >> >>>) sont en couleur, la signature (apr'#138's -- ) en gris.');
  AddStr(LK_TEXT, 0, '- Double clic sur une adresse http:// : Navigateur Web ; sur un <Message-ID> : '
    + 'l''article cit'#130'.');
  AddStr(LK_TEXT, 0, '- Les pi'#138'ces jointes (MIME ou uuencode) s''enregistrent par Fichier, '
    + 'Enregistrer les pi'#138'ces jointes, dans ' + AppDir + 'NEWS\PJ\.');
  AddStr(LK_TEXT, 0, '- Les marques de lecture sont gard'#130'es par serveur dans ' + AppDir + 'NEWS\ '
    + '(fichier .RC, au format des fichiers .newsrc).');
  AddStr(LK_TEXT, 0, '- Affichage : fils de discussion, tri (cliquez sur l''en-t'#136'te d''une colonne), '
    + 'masquer les articles lus, tous les en-t'#136'tes, source de l''article.');
  AddStr(LK_TEXT, 0, '');
  AddStr(LK_SUBJ, 0, 'Bonnes mani'#138'res (n'#130'tiquette)');
  AddStr(LK_TEXT, 0, '- Citez seulement ce qui est utile et r'#130'pondez sous la citation.');
  AddStr(LK_TEXT, 0, '- Les essais se font dans les groupes pr'#130'vus pour cela (alt.test, fr.test).');
  AddStr(LK_TEXT, 0, '- Une signature de 4 lignes au plus.');
  AddStr(LK_TEXT, 0, '');
  AddStr(LK_INFO, 0, 'Aide, Touches du clavier : la liste des raccourcis.');
  ATop := 0;
  ShowArtPane;
  InvalidateTitles;
End;

{ ==================================================================== }
{ Menus                                                                 }
{ ==================================================================== }

Var
  MnTpl : Array[0..8191] Of Byte;
  MnLen, MnCnt, MnDepth : LongInt;
  MnHdr, MnOuter : Array[0..3] Of LongInt;
  MenuBar, PopH : LongInt;
  SubH : Array[0..7] Of LongInt;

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

Procedure BuildMenuBar;
Var K : LongInt; It : Array[0..3] Of LongInt;
Begin
  MStart;
  MSubBegin(SM_FILE, '~Fichier');
  MItem(CM_CONNECT, '~Connexion...');
  MItem(CM_DISCONNECT, '~D'#130'connexion');
  MSep;
  MItem(CM_SAVEART, '~Enregistrer l''article...');
  MItem(CM_SAVEATT, 'Enregistrer les ~pi'#138'ces jointes');
  MItem(CM_FOLDER, 'Ouvrir le dossier des ~nouvelles');
  MSep;
  MItem(CM_EXIT, '~Quitter'#9'F3');
  MSubEnd;
  MSubBegin(SM_EDIT, '~'#144'dition');
  MItem(CM_COPY, '~Copier'#9'Ctrl+C');
  MItem(CM_COPYART, 'Copier l''~article entier');
  MItem(CM_COPYURL, 'Copier l''~adresse de l''article (news:)');
  MItem(CM_SELALL, '~S'#130'lectionner tout');
  MSep;
  MItem(CM_FIND, '~Rechercher...'#9'Ctrl+F');
  MItem(CM_FINDNEXT, 'Rechercher le ~suivant'#9'Ctrl+G');
  MSubEnd;
  MSubBegin(SM_VIEW, '~Affichage');
  MItem(CM_TOOLBAR, '~Barre d''outils');
  MSep;
  MItem(CM_THREADS, '~Fils de discussion');
  MItem(CM_HIDEREAD, '~Masquer les articles lus');
  MSep;
  MItem(CM_SORTDATE, 'Trier par ~date');
  MItem(CM_SORTNUM, 'Trier par ~num'#130'ro');
  MItem(CM_SORTSUBJ, 'Trier par ~sujet');
  MItem(CM_SORTFROM, 'Trier par ~auteur');
  MItem(CM_SORTDESC, 'Ordre ~d'#130'croissant');
  MSep;
  MItem(CM_ALLHDR, '~Tous les en-t'#136'tes');
  MItem(CM_SOURCE, 'S~ource de l''article');
  MItem(CM_QUOTECLR, '~Citations en couleur');
  MSubEnd;
  MSubBegin(SM_GROUP, '~Groupe');
  MItem(CM_SUBSCRIBE, '~Abonnements...');
  MSep;
  MItem(CM_REFRESH, 'A~ctualiser'#9'F5');
  MItem(CM_REFRESHALL, 'Actualiser ~tous les groupes');
  MItem(CM_OLDER, 'Articles plus ~anciens');
  MSep;
  MItem(CM_GRPREAD, '~Marquer le groupe comme lu'#9'C');
  MItem(CM_GRPUNREAD, 'Marquer le groupe comme ~non lu');
  MSep;
  MItem(CM_GRPINFO, '~Propri'#130't'#130's du groupe');
  MItem(CM_UNSUB, '~Se d'#130'sabonner');
  MSubEnd;
  MSubBegin(SM_ART, 'A~rticle');
  MItem(CM_NEWART, '~Nouvel article...'#9'Ctrl+N');
  MItem(CM_REPLY, '~R'#130'pondre au groupe...'#9'R');
  MSep;
  MItem(CM_NEXTUNREAD, 'Non lu ~suivant'#9'N');
  MItem(CM_PREVUNREAD, 'Non lu ~pr'#130'c'#130'dent'#9'P');
  MItem(CM_NEXTTHREAD, '~Fil suivant'#9'T');
  MItem(CM_NEXTART, 'Article suiva~nt'#9'Bas');
  MItem(CM_PREVART, 'Article pr'#130'c'#130'den~t'#9'Haut');
  MSep;
  MItem(CM_TOGGLEREAD, '~Lu / non lu'#9'M');
  MItem(CM_THREADREAD, 'Fil ~entier comme lu'#9'K');
  MSep;
  MItem(CM_BYMSGID, 'Article par ~Message-ID...');
  MItem(CM_CANCELART, '~Annuler votre article...');
  MSubEnd;
  MSubBegin(SM_OPT, '~Options');
  MItem(CM_IDENTITY, '~Identit'#130'...');
  MItem(CM_PREFS, '~Pr'#130'f'#130'rences...');
  MSubEnd;
  MSubBegin(SM_HELP, 'Ai~de');
  MItem(CM_HELPUSE, '~Utilisation'#9'F1');
  MItem(CM_HELPKEYS, '~Touches du clavier');
  MSep;
  MItem(CM_ABOUT, '~A propos du Client Usenet');
  MSubEnd;
  MenuBar := MDone(Frame);
  For K := 0 To 6 Do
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
  Else If Id < 300 Then SubOf := SubH[5]
  Else SubOf := SubH[6];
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

Function TbEnabled(Cmd : LongInt) : Boolean;
Begin
  Case Cmd Of
    CM_DISCONNECT : TbEnabled := NetPhase <> 0;
    CM_REFRESH : TbEnabled := GCount > 0;
    CM_REPLY : TbEnabled := (ArtKind = 1) And (ArtLen > 0);
    CM_NEXTUNREAD, CM_PREVUNREAD, CM_TOGGLEREAD, CM_GRPREAD : TbEnabled := GOpen >= 0;
  Else
    TbEnabled := True;
  End;
End;

Procedure UpdateMenus;
Var Art, Grp0 : Boolean;
Begin
  If MenuBar = 0 Then Exit;
  Art := (ArtKind = 1) And (ArtLen > 0);
  Grp0 := (GCur >= 0) And (GCur < GCount);
  MEnable(CM_DISCONNECT, NetPhase <> 0);
  MEnable(CM_SAVEART, Art);
  MEnable(CM_SAVEATT, Art And (AttN > 0));
  MEnable(CM_COPYURL, Art And (CurMid <> ''));
  MEnable(CM_REPLY, Art);
  MEnable(CM_CANCELART, Art);
  MEnable(CM_REFRESH, Grp0);
  MEnable(CM_REFRESHALL, GCount > 0);
  MEnable(CM_OLDER, GOpen >= 0);
  MEnable(CM_GRPREAD, Grp0);
  MEnable(CM_GRPUNREAD, Grp0);
  MEnable(CM_GRPINFO, Grp0);
  MEnable(CM_UNSUB, Grp0);
  MEnable(CM_NEXTUNREAD, GOpen >= 0);
  MEnable(CM_PREVUNREAD, GOpen >= 0);
  MEnable(CM_NEXTTHREAD, GOpen >= 0);
  MEnable(CM_NEXTART, DCount > 0);
  MEnable(CM_PREVART, DCount > 0);
  MEnable(CM_TOGGLEREAD, SelArt >= 0);
  MEnable(CM_THREADREAD, SelArt >= 0);
  MCheck(CM_TOOLBAR, OptToolbar);
  MCheck(CM_THREADS, OptThreads);
  MCheck(CM_HIDEREAD, OptHideRead);
  MCheck(CM_SORTDATE, SortBy = 0);
  MCheck(CM_SORTNUM, SortBy = 1);
  MCheck(CM_SORTSUBJ, SortBy = 2);
  MCheck(CM_SORTFROM, SortBy = 3);
  MCheck(CM_SORTDESC, SortDesc);
  MCheck(CM_ALLHDR, OptAllHdr);
  MCheck(CM_SOURCE, OptSource);
  MCheck(CM_QUOTECLR, OptQuoteClr);
  If OptToolbar Then InvRect(0, 0, CW, TbH);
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
  DK_CONNECT = 1; DK_INPUT = 2; DK_PREFS = 3; DK_IDENT = 4; DK_SUBS = 5; DK_COMPOSE = 6;
  DK_LOGIN = 7;
  SrvCount = 5;
  SrvNames : Array[0..SrvCount - 1] Of String[40] = (
    'Eternal September (compte gratuit)', 'Gmane (listes de diffusion)', 'Solani (compte gratuit)',
    'Serveur local (localhost)', 'Personnalis'#130);
  SrvHosts : Array[0..SrvCount - 1] Of String[32] = (
    'news.eternal-september.org', 'news.gmane.io', 'news.solani.org', 'localhost', '');
  SrvPorts : Array[0..SrvCount - 1] Of LongInt = (563, 119, 563, 119, 119);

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
  PutZ(LongInt(@NameZ2), 'NnDlg');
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

Var
  ModalDepth : LongInt;

Procedure ModalLoop;
Var Q : Boolean;
Begin
  Inc(ModalDepth);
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
  Dummy := WinSetFocus(HWND_DESKTOP, MainWnd);
  Dec(ModalDepth);
  If Q Then Dummy := WinPostMsg(0, WM_QUIT, 0, 0);
End;

Procedure SrvPick(K : LongInt);
Begin
  If (K < 0) Or (K >= SrvCount) Then Exit;
  If SrvHosts[K] = '' Then Exit;
  SetText(DCtl[1], SrvHosts[K]);
  SetText(DCtl[2], IStr(SrvPorts[K]));
  Dummy := WinSendMsg(DCtl[3], BM_SETCHECK, Ord(SrvPorts[K] = 563), 0);
End;

Procedure SubsCommand(Id : LongInt); Forward;
Procedure SubsScroll(Cmd, Pos0 : LongInt); Forward;
Procedure CompCommand(Id : LongInt); Forward;
Procedure CompScroll(Cmd, Pos0 : LongInt); Forward;
Var
  EdWnd, SubList : LongInt;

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
      If DlgKind = DK_SUBS Then SubsCommand(Lo16(Mp1))
      Else If DlgKind = DK_COMPOSE Then CompCommand(Lo16(Mp1))
      Else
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
        SrvPick(WinSendMsg(DCtl[0], LM_QUERYSELECTION, -1, 0));
    WM_VSCROLL :
      If DlgKind = DK_SUBS Then SubsScroll(Hi16(Mp2), S16(Mp2))
      Else If DlgKind = DK_COMPOSE Then CompScroll(Hi16(Mp2), S16(Mp2));
    WM_CHAR :
      Begin
        Fl := Lo16(Mp1); Vk := Hi16(Mp2);
        DlgProc := 1;
        If ((Fl And KC_KEYUP) <> 0) Or ((Fl And KC_VIRTUALKEY) = 0) Then
          DlgProc := WinDefWindowProc(H, Msg, Mp1, Mp2)
        Else If (Vk = PVK_NEWLINE) Or (Vk = PVK_ENTER) Then
        Begin
          If DlgKind = DK_COMPOSE Then Dummy := WinSetFocus(HWND_DESKTOP, EdWnd)
          Else Dummy := WinPostMsg(H, WM_COMMAND, 1, 0);
        End
        Else If Vk = PVK_ESC Then Dummy := WinPostMsg(H, WM_COMMAND, 2, 0)
        Else DlgProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
      End;
    WM_CLOSE :
      If DlgKind = DK_COMPOSE Then CompCommand(2)
      Else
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
  If Not DlgCreate(DK_INPUT, Title, 440, 124) Then Exit;
  DLabel(Prompt, 12, 10, 416);
  DEdit(0, S, 12, 38, 416, Pw);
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
  If Not DlgCreate(DK_CONNECT, 'Connexion '#133' un serveur de nouvelles', 520, 270) Then Exit;
  Y := 10;
  DLabel('Serveurs connus :', 12, Y, 150);
  DCtl[0] := DMake(WC_COMBOBOX, '', CBS_DROPDOWNLIST Or WS_TABSTOP, 166, Y, 342, 22, 100);
  DIsCombo[0] := True;
  Sel := SrvCount - 1;
  For K := 0 To SrvCount - 1 Do
  Begin
    Dummy := WinSendMsg(DCtl[0], LM_INSERTITEM, -1, Z(SrvNames[K]));
    If (SrvHosts[K] = CfHost) And (Sel = SrvCount - 1) Then Sel := K;
  End;
  Dummy := WinSendMsg(DCtl[0], LM_SELECTITEM, Sel, 1);
  SetText(DCtl[0], SrvNames[Sel]);
  Y := Y + 30;
  DLabel('Serveur (NNTP) :', 12, Y, 150);
  DEdit(1, CfHost, 166, Y, 342, False);
  Y := Y + 30;
  DLabel('Port :', 12, Y, 150);
  DEdit(2, IStr(CfPort), 166, Y, 66, False);
  DCheck(3, 'Connexion s'#130'curis'#130'e (TLS)', 244, Y + 1, 264, CfTls);
  Y := Y + 30;
  DLabel('Compte :', 12, Y, 150);
  DEdit(4, CfUser, 166, Y, 342, False);
  Y := Y + 30;
  DLabel('Mot de passe :', 12, Y, 150);
  DEdit(5, CfPass, 166, Y, 342, True);
  Y := Y + 28;
  DLabel('Compte et mot de passe : seulement si le serveur en demande un.', 12, Y, 496);
  Y := Y + 20;
  DLabel('Le mot de passe n''est jamais enregistr'#130'.', 12, Y, 496);
  DButtons('Connexion');
  DFirst := 1;
  ModalLoop;
  If DlgRes <> 1 Then Exit;
  S := TrimS(DVal[1]);
  If S = '' Then
  Begin
    Dummy := Ask('Tapez le nom ou l''adresse du serveur de nouvelles.', AppName, MB_OK Or MB_ICONWARNING);
    Exit;
  End;
  { changement de serveur : les marques de l'ancien sont enregistrees }
  If LowS(S) <> LowS(CfHost) Then
  Begin
    If RcDirty Then RcSave;
    CfHost := S;
    RcLoad;
    ACount := 0; DCount := 0; DCur := -1; SelArt := -1; ClearText; ArtKind := 0;
    ActN := 0; ActLoaded := False; ActSorted := False;
  End;
  CfTls := DChk[3];
  If CfTls Then CfPort := SInt(TrimS(DVal[2]), 563) Else CfPort := SInt(TrimS(DVal[2]), 119);
  CfUser := TrimS(DVal[4]);
  CfPass := DVal[5];
  SaveServer;
  If NetPhase <> 0 Then
  Begin
    UserQuit := True;
    NetStop := True;
  End;
  QN := 0;
  FirstReady := True;
  StartConnect;
End;

{ compte demande par le serveur (480) }
Procedure AskLogin;
Begin
  AuthWait := False;
  If Not DlgCreate(DK_LOGIN, 'Authentification', 420, 168) Then Exit;
  DLabel('Le serveur ' + CfHost + ' demande un compte.', 12, 10, 396);
  DLabel('Compte :', 12, 40, 130);
  DEdit(0, CfUser, 146, 40, 262, False);
  DLabel('Mot de passe :', 12, 72, 130);
  DEdit(1, '', 146, 72, 262, True);
  DButtons('OK');
  If CfUser <> '' Then DFirst := 1;
  ModalLoop;
  If (DlgRes = 1) And (TrimS(DVal[0]) <> '') Then
  Begin
    CfUser := TrimS(DVal[0]);
    CfPass := DVal[1];
    SaveServer;
    AuthAsked := True;
    PushFront(K_USER, 0, 0);
  End
  Else
  Begin
    { abandon : les commandes en attente sont retirees }
    QN := 0;
    SetActivity('Authentification abandonn'#130'e.');
  End;
  SendNext;
End;

Procedure IdentityDialog;
Var Y : LongInt;
Begin
  If Not DlgCreate(DK_IDENT, 'Identit'#130' (articles envoy'#130's)', 470, 330) Then Exit;
  Y := 10;
  DLabel('Votre nom :', 12, Y, 150);
  DEdit(0, CfName, 166, Y, 292, False);
  Y := Y + 30;
  DLabel('Courriel :', 12, Y, 150);
  DEdit(1, CfMail, 166, Y, 292, False);
  Y := Y + 30;
  DLabel('Organisation :', 12, Y, 150);
  DEdit(2, CfOrg, 166, Y, 292, False);
  Y := Y + 30;
  DLabel('Fuseau horaire :', 12, Y, 150);
  DEdit(3, CfTzS, 166, Y, 70, False);
  DLabel('(ex. -0500, +0100)', 246, Y, 212);
  Y := Y + 34;
  DLabel('Signature (ajout'#130'e apr'#138's -- ) :', 12, Y, 446);
  Y := Y + 24;
  DEdit(4, CfSig[0], 12, Y, 446, False);
  Y := Y + 26;
  DEdit(5, CfSig[1], 12, Y, 446, False);
  Y := Y + 26;
  DEdit(6, CfSig[2], 12, Y, 446, False);
  DButtons('OK');
  ModalLoop;
  If DlgRes <> 1 Then Exit;
  If TrimS(DVal[0]) <> '' Then CfName := TrimS(DVal[0]);
  CfMail := TrimS(DVal[1]);
  CfOrg := TrimS(DVal[2]);
  If TzMin(DVal[3]) <> 0 Then CfTzS := TrimS(DVal[3])
  Else If TrimS(DVal[3]) = '+0000' Then CfTzS := '+0000';
  CfTz := TzMin(CfTzS);
  CfSig[0] := DVal[4]; CfSig[1] := DVal[5]; CfSig[2] := DVal[6];
  SaveIdentity;
End;

Procedure PrefsDialog;
Var Y : LongInt;
Begin
  If Not DlgCreate(DK_PREFS, 'Pr'#130'f'#130'rences du Client Usenet', 460, 286) Then Exit;
  Y := 10;
  DCheck(0, 'Articles en fils de discussion', 14, Y, 430, OptThreads); Y := Y + 24;
  DCheck(1, 'Masquer les articles lus', 14, Y, 430, OptHideRead); Y := Y + 24;
  DCheck(2, 'Citations en couleur selon leur profondeur', 14, Y, 430, OptQuoteClr); Y := Y + 24;
  DCheck(3, 'Connexion au d'#130'marrage', 14, Y, 430, OptAutoConn); Y := Y + 24;
  DCheck(4, 'Barre d''outils', 14, Y, 430, OptToolbar); Y := Y + 32;
  DLabel('Articles charg'#130's par groupe :', 14, Y, 250);
  DEdit(5, IStr(OptMaxFetch), 270, Y, 80, False);
  DLabel('(20 '#133' ' + IStr(MaxArt) + ')', 358, Y, 90); Y := Y + 30;
  DLabel('Largeur des lignes '#133' l'''#130'criture :', 14, Y, 250);
  DEdit(6, IStr(OptWrap), 270, Y, 80, False);
  DLabel('colonnes', 358, Y, 90);
  DButtons('OK');
  ModalLoop;
  If DlgRes <> 1 Then Exit;
  OptThreads := DChk[0]; OptHideRead := DChk[1]; OptQuoteClr := DChk[2]; OptAutoConn := DChk[3];
  OptToolbar := DChk[4];
  OptMaxFetch := SInt(TrimS(DVal[5]), OptMaxFetch);
  If OptMaxFetch < 20 Then OptMaxFetch := 20;
  If OptMaxFetch > MaxArt Then OptMaxFetch := MaxArt;
  OptWrap := SInt(TrimS(DVal[6]), OptWrap);
  If (OptWrap < 40) Or (OptWrap > 200) Then OptWrap := 72;
  SaveOptions;
  BuildView;
  Layout;
  SyncScroll;
  UpdateMenus;
  Invalidate;
End;

{ ==================================================================== }
{ Abonnements : liste de tous les groupes du serveur (liste dessinee,   }
{ car les serveurs ont souvent des dizaines de milliers de groupes)     }
{ ==================================================================== }

Var
  SubIdx : PLngs;                      { groupes trouves (index de Acts) }
  SubN, SubTop, SubSel, SubW, SubH0 : LongInt;
  SubSb, SubInfo : LongInt;
  SubFilter : String;
  SubChanged : Boolean;

Function SubRows : LongInt;
Begin
  SubRows := MaxI(1, (SubH0 - 4) Div ChH);
End;

Procedure SubsInfo;
Var S : String;
Begin
  If SubInfo = 0 Then Exit;
  If Not ActLoaded Then
  Begin
    If NetPhase = 0 Then S := 'Non connect'#130' : Fichier, Connexion... d''abord.'
    Else S := 'R'#130'ception de la liste des groupes... (' + IStr(ActN) + ')';
  End
  Else If SubFilter = '' Then S := IStr(SubN) + ' groupes sur le serveur ; ' + IStr(GCount) + ' abonnements.'
  Else S := IStr(SubN) + ' groupes trouv'#130's sur ' + IStr(ActN) + ' ; ' + IStr(GCount) + ' abonnements.';
  SetText(SubInfo, S);
End;

Procedure SubsSync;
Var V : LongInt;
Begin
  V := SubRows;
  If SubTop > MaxI(0, SubN - V) Then SubTop := MaxI(0, SubN - V);
  If SubTop < 0 Then SubTop := 0;
  If SubSb <> 0 Then
  Begin
    Dummy := WinSendMsg(SubSb, SBM_SETSCROLLBAR, SubTop, Mk2(0, MaxI(0, SubN - V)));
    Dummy := WinSendMsg(SubSb, SBM_SETTHUMBSIZE, Mk2(MinI(V, MaxI(1, SubN)), MaxI(1, SubN)), 0);
  End;
  If SubList <> 0 Then Dummy := WinInvalidateRect(SubList, 0, 0);
End;

{ groupes du serveur qui repondent au filtre }
Procedure SubsFilter;
Var K, I : LongInt;
Begin
  SubN := 0;
  If ActLoaded And ActSorted Then
    For K := 0 To ActN - 1 Do
    Begin
      I := ActIdx^[K];
      If FilterMatch(SubFilter, Acts^[I].Name) Then
      Begin
        SubIdx^[SubN] := I;
        Inc(SubN);
      End;
    End;
  If SubSel >= SubN Then SubSel := SubN - 1;
  If (SubSel < 0) And (SubN > 0) Then SubSel := 0;
  SubTop := 0;
  SubsSync;
  SubsInfo;
End;

{ la liste du serveur est arrivee (ou ses descriptions) }
Procedure ListDone;
Var K : LongInt;
Begin
  SetActivity('');
  If Not ActSorted Then ActSort;
  ActLoaded := True;
  If (DlgKind = DK_SUBS) And (DlgFrm <> 0) Then
  Begin
    K := SubSel;
    SubsFilter;
    If (K >= 0) And (K < SubN) Then SubSel := K;
    SubsSync;
  End
  Else If PendSubDlg Then Dummy := WinPostMsg(MainWnd, WM_COMMAND, CM_SUBSCRIBE, 0);
  PendSubDlg := False;
End;

Procedure SubsToggle(On : Integer);
Var I, G : LongInt; Nm : String;
Begin
  If (SubSel < 0) Or (SubSel >= SubN) Then
  Begin
    { nom tape sans liste : abonnement direct }
    Nm := TrimS(CtlText(DCtl[0]));
    If (On <> 0) And (Nm <> '') And (Pos('*', Nm) = 0) And (Pos('?', Nm) = 0) And (Pos(' ', Nm) = 0) Then
    Begin
      If GroupAdd(Nm) >= 0 Then SubChanged := True;
      SubsInfo;
    End;
    Exit;
  End;
  I := SubIdx^[SubSel];
  G := GroupFind(Acts^[I].Name);
  If (G < 0) And (On <> 0) Then
  Begin
    G := GroupAdd(Acts^[I].Name);
    SubChanged := True;
  End
  Else If (G >= 0) And (On <> 1) Then
  Begin
    GroupDel(G);
    SubChanged := True;
  End;
  SubsInfo;
  If SubList <> 0 Then Dummy := WinInvalidateRect(SubList, 0, 0);
End;

Procedure SubsCommand(Id : LongInt);
Begin
  Case Id Of
    1 :
      Begin
        { Chercher }
        SubFilter := TrimS(CtlText(DCtl[0]));
        SubSel := 0;
        SubsFilter;
        { descriptions des groupes trouves (si peu nombreux) }
        If ActLoaded And (SubFilter <> '') And (SubN > 0) And (SubN <= 400) And (NetPhase = 4) Then
        Begin
          If (Pos('*', SubFilter) > 0) Or (Pos('?', SubFilter) > 0) Then DescPat := SubFilter
          Else DescPat := '*' + SubFilter + '*';
          If Not Queued(K_DESC) Then Request(K_DESC, 0, 0);
        End;
        Dummy := WinSetFocus(HWND_DESKTOP, SubList);
      End;
    2 : DlgDone := True;
    3 : SubsToggle(1);
    4 : SubsToggle(0);
    5 :
      If NetPhase <> 0 Then
      Begin
        ListPat := '';
        ActLoaded := False;
        If Not Queued(K_LIST) Then Request(K_LIST, 0, 0);
        SubsInfo;
      End;
  End;
End;

Procedure SubsScroll(Cmd, Pos0 : LongInt);
Begin
  Case Cmd Of
    SB_LINEUP : Dec(SubTop, 3);
    SB_LINEDOWN : Inc(SubTop, 3);
    SB_PAGEUP : Dec(SubTop, SubRows);
    SB_PAGEDOWN : Inc(SubTop, SubRows);
    SB_SLIDERTRACK, SB_SLIDERPOSITION : SubTop := Pos0;
  End;
  SubsSync;
End;

Procedure SubsShowSel;
Begin
  If SubSel < SubTop Then SubTop := SubSel;
  If SubSel >= SubTop + SubRows Then SubTop := SubSel - SubRows + 1;
  SubsSync;
End;

{ fenetre de la liste des groupes }
Function SubProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Hps, R, K, I, Y, Fg, X2, G, Vk, Fl, Ch, SaveH : LongInt; Rc : Array[0..3] Of LongInt; S, T : String;
Begin
  SubProc := 0;
  Case Msg Of
    WM_PAINT :
      Begin
        Hps := WinBeginPaint(H, 0, 0);
        If Hps <> 0 Then
        Begin
          Rc[2] := 0; Rc[3] := 0;
          Dummy := WinQueryWindowRect(H, LongInt(@Rc));
          SaveH := PaintH;
          PaintH := Rc[3];
          X2 := Rc[2];
          Dummy := GpiCreateLogColorTable(Hps, 0, 3, 0, 0, 0);
          Bar(Hps, 0, 0, X2, Rc[3], ClrWhite);
          Bevel(Hps, 0, 0, X2, Rc[3], False);
          If SubN = 0 Then
          Begin
            If Not ActLoaded Then S := 'R'#130'ception de la liste...'
            Else S := 'Aucun groupe ne correspond.';
            Txt(Hps, 8, 6, S, ClrShadow);
          End;
          For R := 0 To SubRows - 1 Do
          Begin
            K := SubTop + R;
            If K >= SubN Then Break;
            I := SubIdx^[K];
            Y := 2 + R * ChH;
            G := GroupFind(Acts^[I].Name);
            If K = SubSel Then
            Begin
              Bar(Hps, 2, Y, X2 - 2, Y + ChH, ClrSel);
              Fg := ClrWhite;
            End
            Else Fg := ClrDark;
            { case cochee si abonne }
            Bar(Hps, 5, Y + 3, 15, Y + 13, ClrShadow);
            Bar(Hps, 6, Y + 4, 14, Y + 12, ClrWhite);
            If G >= 0 Then
            Begin
              Line(Hps, 7, Y + 8, 9, Y + 11, ClrDark);
              Line(Hps, 9, Y + 11, 13, Y + 5, ClrDark);
              Line(Hps, 7, Y + 7, 9, Y + 10, ClrDark);
              Line(Hps, 9, Y + 10, 13, Y + 4, ClrDark);
            End;
            S := Fit(Acts^[I].Name, 36 * ChW);
            If G >= 0 Then TxtB(Hps, 20, Y, S, Fg) Else Txt(Hps, 20, Y, S, Fg);
            T := '';
            If Acts^[I].Hi >= Acts^[I].Lo Then T := IStr(Acts^[I].Hi - Acts^[I].Lo + 1);
            If (Acts^[I].St = 'm') Or (Acts^[I].St = 'M') Then T := 'mod. ' + T
            Else If (Acts^[I].St = 'n') Then T := 'lect. ' + T;
            Txt(Hps, 20 + 37 * ChW + 64 - Length(T) * ChW, Y, T, Fg);
            If Acts^[I].Desc <> '' Then
            Begin
              If K = SubSel Then Txt(Hps, 20 + 46 * ChW, Y, Fit(Acts^[I].Desc, X2 - 24 - 46 * ChW), ClrWhite)
              Else Txt(Hps, 20 + 46 * ChW, Y, Fit(Acts^[I].Desc, X2 - 24 - 46 * ChW), ClrShadow);
            End;
          End;
          Dummy := WinEndPaint(Hps);
          PaintH := SaveH;
        End;
      End;
    WM_ERASEBACKGROUND : SubProc := 0;
    WM_BUTTON1DOWN, WM_BUTTON1DBLCLK :
      Begin
        Dummy := WinSetFocus(HWND_DESKTOP, H);
        Rc[2] := 0; Rc[3] := 0;
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        Y := Rc[3] - 1 - S16(Mp1 Shr 16);
        K := SubTop + (Y - 2) Div ChH;
        If (K >= 0) And (K < SubN) Then
        Begin
          SubSel := K;
          If (Msg = WM_BUTTON1DBLCLK) Or (S16(Mp1) < 18) Then SubsToggle(2);
          Dummy := WinInvalidateRect(H, 0, 0);
        End;
        SubProc := 1;
      End;
    WM_CHAR :
      Begin
        Fl := Lo16(Mp1); Ch := Lo16(Mp2); Vk := Hi16(Mp2);
        SubProc := 1;
        If (Fl And KC_KEYUP) <> 0 Then Exit;
        If (Fl And KC_VIRTUALKEY) <> 0 Then
        Begin
          Case Vk Of
            PVK_UP : If SubSel > 0 Then Dec(SubSel);
            PVK_DOWN : If SubSel < SubN - 1 Then Inc(SubSel);
            PVK_PAGEUP : SubSel := MaxI(0, SubSel - SubRows);
            PVK_PAGEDOWN : SubSel := MinI(SubN - 1, SubSel + SubRows);
            PVK_HOME : SubSel := 0;
            PVK_END : SubSel := SubN - 1;
            PVK_SPACE, PVK_ENTER, PVK_NEWLINE : SubsToggle(2);
          Else
            Begin
              SubProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
              Exit;
            End;
          End;
          SubsShowSel;
          Exit;
        End;
        If Ch = 32 Then
        Begin
          SubsToggle(2);
          Exit;
        End;
        SubProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
      End;
  Else
    SubProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

Procedure SubscribeDialog;
Var G, K : LongInt;
Begin
  If Not DlgCreate(DK_SUBS, 'Abonnements aux groupes - ' + CfHost, 600, 400) Then Exit;
  If SubIdx = Nil Then SubIdx := PLngs(NewMem(MaxAct * 4 + 16));
  SubChanged := False;
  DLabel('Rechercher :', 12, 10, 104);
  DEdit(0, SubFilter, 120, 10, 330, False);
  Dummy := DMake(WC_BUTTON, 'Chercher', BS_PUSHBUTTON Or BS_DEFAULT Or WS_TABSTOP, 460, 8, 128, 26, 1);
  SubW := 600 - 24 - SbW; SubH0 := 260;
  PutZ(LongInt(@NameZ2), 'NnList');
  SubList := WinCreateWindow(DlgWnd, LongInt(@NameZ2), 0, WS_VISIBLE Or WS_TABSTOP, 12, DlgH - 44 - SubH0,
                             SubW, SubH0, DlgWnd, HWND_TOP, 40, 0, 0);
  SubSb := WinCreateWindow(DlgWnd, WC_SCROLLBAR, 0, WS_VISIBLE Or SBS_VERT, 12 + SubW, DlgH - 44 - SubH0,
                           SbW, SubH0, DlgWnd, HWND_TOP, 41, 0, 0);
  SubInfo := DMake(WC_STATIC, '', SS_TEXT Or DT_VCENTER, 12, 310, 576, 22, 0);
  Gray(SubInfo);
  Dummy := DMake(WC_BUTTON, 'S''abonner', BS_PUSHBUTTON Or WS_TABSTOP, 12, DlgH - 36, 112, 28, 3);
  Dummy := DMake(WC_BUTTON, 'Se d'#130'sabonner', BS_PUSHBUTTON Or WS_TABSTOP, 130, DlgH - 36, 136, 28, 4);
  Dummy := DMake(WC_BUTTON, 'Actualiser la liste', BS_PUSHBUTTON Or WS_TABSTOP, 272, DlgH - 36, 168, 28, 5);
  Dummy := DMake(WC_BUTTON, 'Fermer', BS_PUSHBUTTON Or WS_TABSTOP, 496, DlgH - 36, 92, 28, 2);
  { la liste du serveur, une fois par connexion }
  If Not ActLoaded And (NetPhase <> 0) And Not Queued(K_LIST) Then
  Begin
    ListPat := '';
    Request(K_LIST, 0, 0);
  End;
  SubsFilter;
  ModalLoop;
  SubList := 0; SubSb := 0; SubInfo := 0;
  If SubChanged Then
  Begin
    RcSave;
    { nombre de non lus des nouveaux abonnements }
    For G := 0 To GCount - 1 Do
      If Not Grp^[G].Known Then Request(K_GROUP, G, 0);
    If (GCur < 0) And (GCount > 0) Then GCur := 0;
    K := GCur;
    ShowGroupRow;
    SyncScroll;
    Invalidate;
  End;
End;

{ ==================================================================== }
{ Redaction d'un article : boite avec les groupes, le sujet et un       }
{ editeur de texte maison (lignes de 255 caracteres au plus, retour a   }
{ la ligne automatique a OptWrap colonnes, citations en couleur)        }
{ ==================================================================== }

Var
  Ed : PEdLines;
  EdN, EdRow, EdCol, EdTop, EdLeft, EdVisR, EdVisC : LongInt;
  EdSb, EdW, EdH : LongInt;
  EdFocus, EdDirty : Boolean;
  CompRefs : String;                   { References de la reponse }
  CompRefs2 : String;
  CompOk : Boolean;
  PostWhat : LongInt;                  { 1 article, 2 annulation }
  RefreshAt, HintAt, PendLoginAt : LongInt;

Procedure EdClear;
Begin
  EdN := 1; Ed^[0] := ''; EdRow := 0; EdCol := 0; EdTop := 0; EdLeft := 0;
  EdDirty := False;
End;

Procedure EdAdd(S : String);
Begin
  If EdN >= EdMax Then Exit;
  Ed^[EdN] := S;
  Inc(EdN);
End;

{ insere une ligne a la position R }
Procedure EdInsLine(R : LongInt; S : String);
Var K : LongInt;
Begin
  If EdN >= EdMax Then Exit;
  For K := EdN DownTo R + 1 Do Ed^[K] := Ed^[K - 1];
  Ed^[R] := S;
  Inc(EdN);
End;

Procedure EdDelLine(R : LongInt);
Var K : LongInt;
Begin
  If EdN <= 1 Then
  Begin
    Ed^[0] := '';
    Exit;
  End;
  For K := R To EdN - 2 Do Ed^[K] := Ed^[K + 1];
  Dec(EdN);
End;

Procedure EdSync;
Begin
  If EdRow >= EdN Then EdRow := EdN - 1;
  If EdRow < 0 Then EdRow := 0;
  If EdCol > Length(Ed^[EdRow]) Then EdCol := Length(Ed^[EdRow]);
  If EdCol < 0 Then EdCol := 0;
  If EdRow < EdTop Then EdTop := EdRow;
  If EdRow >= EdTop + EdVisR Then EdTop := EdRow - EdVisR + 1;
  If EdTop > MaxI(0, EdN - EdVisR) Then EdTop := MaxI(0, EdN - EdVisR);
  If EdTop < 0 Then EdTop := 0;
  If EdCol < EdLeft Then EdLeft := MaxI(0, EdCol - 8);
  If EdCol >= EdLeft + EdVisC Then EdLeft := EdCol - EdVisC + 8;
  If EdSb <> 0 Then
  Begin
    Dummy := WinSendMsg(EdSb, SBM_SETSCROLLBAR, EdTop, Mk2(0, MaxI(0, EdN - EdVisR)));
    Dummy := WinSendMsg(EdSb, SBM_SETTHUMBSIZE, Mk2(MinI(EdVisR, MaxI(1, EdN)), MaxI(1, EdN)), 0);
  End;
  If EdWnd <> 0 Then Dummy := WinInvalidateRect(EdWnd, 0, 0);
End;

{ retour a la ligne automatique de la ligne R (le curseur suit) }
Procedure EdWrap(R : LongInt);
Var S, T : String; P, Q : LongInt;
Begin
  S := Ed^[R];
  If Length(S) <= OptWrap Then Exit;
  P := OptWrap + 1;
  While (P > 1) And (S[P] <> ' ') Do Dec(P);
  If P <= 1 Then Exit;                 { mot plus long que la ligne }
  T := Copy(S, P + 1, 255);
  Q := P;
  While (Q > 1) And (S[Q - 1] = ' ') Do Dec(Q);
  Ed^[R] := Copy(S, 1, Q - 1);
  { citation : le prefixe ">" suit sur la ligne suivante }
  If (S[1] = '>') And (T <> '') And (T[1] <> '>') Then T := '> ' + T;
  EdInsLine(R + 1, T);
  If (EdRow = R) And (EdCol > P) Then
  Begin
    EdRow := R + 1;
    EdCol := EdCol - P + (Length(T) - Length(Copy(S, P + 1, 255)));
  End;
  If Length(Ed^[R + 1]) > OptWrap Then EdWrap(R + 1);
End;

Procedure EdInsChar(C : Char);
Var S : String;
Begin
  S := Ed^[EdRow];
  If Length(S) >= 255 Then Exit;
  Insert(C, S, EdCol + 1);
  Ed^[EdRow] := S;
  Inc(EdCol);
  EdDirty := True;
  If (Length(S) > OptWrap) And (C <> ' ') Then EdWrap(EdRow);
End;

Procedure EdNewLine;
Var S : String;
Begin
  If EdN >= EdMax Then Exit;
  S := Ed^[EdRow];
  Ed^[EdRow] := Copy(S, 1, EdCol);
  EdInsLine(EdRow + 1, Copy(S, EdCol + 1, 255));
  Inc(EdRow);
  EdCol := 0;
  EdDirty := True;
End;

Procedure EdBack;
Var S : String; L : LongInt;
Begin
  EdDirty := True;
  If EdCol > 0 Then
  Begin
    S := Ed^[EdRow];
    Delete(S, EdCol, 1);
    Ed^[EdRow] := S;
    Dec(EdCol);
  End
  Else If EdRow > 0 Then
  Begin
    L := Length(Ed^[EdRow - 1]);
    If L + Length(Ed^[EdRow]) > 255 Then Exit;
    Ed^[EdRow - 1] := Ed^[EdRow - 1] + Ed^[EdRow];
    EdDelLine(EdRow);
    Dec(EdRow);
    EdCol := L;
  End;
End;

Procedure EdDel;
Var S : String;
Begin
  EdDirty := True;
  S := Ed^[EdRow];
  If EdCol < Length(S) Then
  Begin
    Delete(S, EdCol + 1, 1);
    Ed^[EdRow] := S;
  End
  Else If EdRow < EdN - 1 Then
  Begin
    If Length(S) + Length(Ed^[EdRow + 1]) > 255 Then Exit;
    Ed^[EdRow] := S + Ed^[EdRow + 1];
    EdDelLine(EdRow + 1);
  End;
End;

{ colle le texte du presse-papiers au curseur }
Procedure EdPaste;
Var P, N, K, C : LongInt; S, Rest : String;
Begin
  If WinOpenClipbrd(Hab) = 0 Then Exit;
  P := WinQueryClipbrdData(Hab, 1);
  If P <> 0 Then
  Begin
    S := Ed^[EdRow];
    Rest := Copy(S, EdCol + 1, 255);
    S := Copy(S, 1, EdCol);
    N := 0;
    While (N < 200000) And (PByt(P + N)^ <> 0) Do
    Begin
      C := PByt(P + N)^;
      If C = 10 Then
      Begin
        Ed^[EdRow] := S;
        If EdN >= EdMax Then Break;
        EdInsLine(EdRow + 1, '');
        Inc(EdRow);
        S := '';
      End
      Else If C = 9 Then
      Begin
        For K := 1 To 8 - (Length(S) Mod 8) Do If Length(S) < 255 Then S := S + ' ';
      End
      Else If (C >= 32) And (Length(S) < 255) Then S := S + Chr(C);
      Inc(N);
    End;
    EdCol := Length(S);
    If Length(S) + Length(Rest) <= 255 Then Ed^[EdRow] := S + Rest
    Else
    Begin
      Ed^[EdRow] := S;
      EdInsLine(EdRow + 1, Rest);
    End;
    EdDirty := True;
  End;
  Dummy := WinCloseClipbrd(Hab);
End;

Function EdLineColor(R : LongInt) : LongInt;
Var S : String; K, D : LongInt;
Begin
  S := Ed^[R];
  D := 0;
  K := 1;
  While (K <= Length(S)) And ((S[K] = '>') Or (S[K] = ' ')) Do
  Begin
    If S[K] = '>' Then Inc(D);
    Inc(K);
  End;
  EdLineColor := ClrDark;
  If D > 0 Then
    Case D Mod 3 Of
      1 : EdLineColor := ClrNavy;
      2 : EdLineColor := ClrGreen;
      0 : EdLineColor := ClrMaroon;
    End;
  { signature : apres "-- " }
  For K := 0 To R Do
    If Ed^[K] = '-- ' Then EdLineColor := ClrShadow;
End;

Function EdProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var Hps, R, K, Y, X, Fl, Ch, Vk, SaveH : LongInt; Rc : Array[0..3] Of LongInt; S : String; Ctrl : Boolean;
Begin
  EdProc := 0;
  Case Msg Of
    WM_PAINT :
      Begin
        Hps := WinBeginPaint(H, 0, 0);
        If Hps <> 0 Then
        Begin
          Rc[2] := 0; Rc[3] := 0;
          Dummy := WinQueryWindowRect(H, LongInt(@Rc));
          SaveH := PaintH;
          PaintH := Rc[3];
          Dummy := GpiCreateLogColorTable(Hps, 0, 3, 0, 0, 0);
          Bar(Hps, 0, 0, Rc[2], Rc[3], ClrWhite);
          { marge de la largeur des lignes }
          X := 4 + (OptWrap - EdLeft) * ChW;
          If (X > 4) And (X < Rc[2] - 2) Then Line(Hps, X, 2, X, Rc[3] - 3, ClrLight);
          For R := 0 To EdVisR - 1 Do
          Begin
            K := EdTop + R;
            If K >= EdN Then Break;
            Y := 2 + R * ChH;
            S := Copy(Ed^[K], EdLeft + 1, EdVisC + 1);
            If S <> '' Then Txt(Hps, 4, Y, S, EdLineColor(K));
          End;
          If EdFocus And (EdRow >= EdTop) And (EdRow < EdTop + EdVisR) Then
          Begin
            X := 4 + (EdCol - EdLeft) * ChW;
            Y := 2 + (EdRow - EdTop) * ChH;
            Bar(Hps, X, Y + 1, X + 2, Y + ChH - 1, ClrDark);
          End;
          Bevel(Hps, 0, 0, Rc[2], Rc[3], False);
          Dummy := WinEndPaint(Hps);
          PaintH := SaveH;
        End;
      End;
    WM_ERASEBACKGROUND : EdProc := 0;
    WM_SETFOCUS :
      Begin
        EdFocus := Mp2 <> 0;
        Dummy := WinInvalidateRect(H, 0, 0);
      End;
    WM_BUTTON1DOWN :
      Begin
        Dummy := WinSetFocus(HWND_DESKTOP, H);
        Rc[2] := 0; Rc[3] := 0;
        Dummy := WinQueryWindowRect(H, LongInt(@Rc));
        Y := Rc[3] - 1 - S16(Mp1 Shr 16);
        EdRow := EdTop + MaxI(0, (Y - 2) Div ChH);
        EdCol := EdLeft + MaxI(0, (S16(Mp1) - 4 + ChW Div 2) Div ChW);
        EdSync;
        EdProc := 1;
      End;
    WM_CHAR :
      Begin
        Fl := Lo16(Mp1); Ch := Lo16(Mp2); Vk := Hi16(Mp2);
        EdProc := 1;
        If (Fl And KC_KEYUP) <> 0 Then Exit;
        Ctrl := (Fl And KC_CTRL) <> 0;
        If (Fl And KC_VIRTUALKEY) <> 0 Then
        Begin
          Case Vk Of
            PVK_LEFT :
              If EdCol > 0 Then Dec(EdCol)
              Else If EdRow > 0 Then
              Begin
                Dec(EdRow);
                EdCol := Length(Ed^[EdRow]);
              End;
            PVK_RIGHT :
              If EdCol < Length(Ed^[EdRow]) Then Inc(EdCol)
              Else If EdRow < EdN - 1 Then
              Begin
                Inc(EdRow);
                EdCol := 0;
              End;
            PVK_UP : Dec(EdRow);
            PVK_DOWN : Inc(EdRow);
            PVK_PAGEUP : EdRow := EdRow - EdVisR + 1;
            PVK_PAGEDOWN : EdRow := EdRow + EdVisR - 1;
            PVK_HOME : If Ctrl Then EdRow := 0 Else EdCol := 0;
            PVK_END :
              If Ctrl Then EdRow := EdN - 1
              Else EdCol := Length(Ed^[EdRow]);
            PVK_NEWLINE, PVK_ENTER : EdNewLine;
            PVK_BACKSPACE : EdBack;
            PVK_DELETE : EdDel;
            PVK_TAB : Dummy := WinSetFocus(HWND_DESKTOP, DCtl[0]);
            PVK_BACKTAB : Dummy := WinSetFocus(HWND_DESKTOP, DCtl[1]);
            PVK_ESC : Dummy := WinPostMsg(DlgWnd, WM_COMMAND, 2, 0);
            PVK_INSERT : If (Fl And KC_SHIFT) <> 0 Then EdPaste;
            PVK_SPACE : EdInsChar(' ');
          Else
            Begin
              If (Fl And KC_CHAR) <> 0 Then
              Begin
                If Ch >= 32 Then EdInsChar(Chr(Ch And 255));
              End
              Else
              Begin
                EdProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
                Exit;
              End;
            End;
          End;
          If EdRow >= EdN Then EdRow := EdN - 1;
          If EdRow < 0 Then EdRow := 0;
          EdSync;
          Exit;
        End;
        If Ctrl Then
        Begin
          Case Chr(Ch Or $20) Of
            'v' : EdPaste;
            'y' :
              Begin
                EdDelLine(EdRow);
                EdCol := 0;
                EdDirty := True;
              End;
            'u' :
              Begin
                { Ctrl+U : enleve la citation de la ligne }
                S := Ed^[EdRow];
                While (S <> '') And (S[1] = '>') Do
                Begin
                  Delete(S, 1, 1);
                  If (S <> '') And (S[1] = ' ') Then Delete(S, 1, 1);
                End;
                Ed^[EdRow] := S;
                EdCol := 0;
                EdDirty := True;
              End;
          End;
          EdSync;
          Exit;
        End;
        If (Fl And KC_CHAR) <> 0 Then
        Begin
          If (Ch >= 32) And (Ch <= 255) Then EdInsChar(Chr(Ch));
          EdSync;
          Exit;
        End;
        EdProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
      End;
  Else
    EdProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
  End;
End;

Procedure CompScroll(Cmd, Pos0 : LongInt);
Var Old : LongInt;
Begin
  Old := EdTop;
  Case Cmd Of
    SB_LINEUP : Dec(EdTop, 3);
    SB_LINEDOWN : Inc(EdTop, 3);
    SB_PAGEUP : Dec(EdTop, EdVisR);
    SB_PAGEDOWN : Inc(EdTop, EdVisR);
    SB_SLIDERTRACK, SB_SLIDERPOSITION : EdTop := Pos0;
  End;
  If EdTop > MaxI(0, EdN - EdVisR) Then EdTop := MaxI(0, EdN - EdVisR);
  If EdTop < 0 Then EdTop := 0;
  { le curseur reste dans la partie visible }
  If EdRow < EdTop Then EdRow := EdTop;
  If EdRow >= EdTop + EdVisR Then EdRow := EdTop + EdVisR - 1;
  If Old <> EdTop Then EdSync;
End;

{ ---- construction de l'article a envoyer (dans PostMem) ---- }

Procedure PRaw(S : String);
Begin
  If PostLen + Length(S) + 4 > PostSize Then Exit;
  If S <> '' Then MoveB(LongInt(@S[1]), PostMem + PostLen, Length(S));
  PostLen := PostLen + Length(S);
End;

Procedure PCrLf;
Begin
  If PostLen + 2 > PostSize Then Exit;
  PByt(PostMem + PostLen)^ := 13; PByt(PostMem + PostLen + 1)^ := 10;
  PostLen := PostLen + 2;
End;

{ texte en page 850 -> UTF-8 (ou Latin-1) }
Procedure PText(S : String);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do
    If PostLen + 8 < PostSize Then PostLen := PostLen + EncodeCh(Ord(S[K]), PostMem + PostLen);
End;

Function NeedEnc(S : String) : Boolean;
Var K : LongInt;
Begin
  NeedEnc := False;
  For K := 1 To Length(S) Do
    If Ord(S[K]) >= 128 Then NeedEnc := True;
End;

Function CsName : String;
Begin
  If EncLatin Then CsName := 'ISO-8859-1' Else CsName := 'UTF-8';
End;

{ mots encodes de la RFC 2047 (Q), coupes en morceaux de 60 caracteres }
Procedure PEncWords(S : String);
Const Hx : String[16] = '0123456789ABCDEF';
Var K, N, J, Run : LongInt; B : Array[0..7] Of Byte; T : String;
Begin
  If Not NeedEnc(S) Then
  Begin
    PRaw(S);
    Exit;
  End;
  PRaw('=?' + CsName + '?Q?');
  Run := 0;
  For K := 1 To Length(S) Do
  Begin
    N := EncodeCh(Ord(S[K]), LongInt(@B));
    T := '';
    For J := 0 To N - 1 Do
      If B[J] = 32 Then T := T + '_'
      Else If (B[J] In [48..57, 65..90, 97..122]) Then T := T + Chr(B[J])
      Else T := T + '=' + Hx[(B[J] Shr 4) + 1] + Hx[(B[J] And 15) + 1];
    If Run + Length(T) > 60 Then
    Begin
      PRaw('?=');
      PCrLf;
      PRaw(' =?' + CsName + '?Q?');
      Run := 0;
    End;
    PRaw(T);
    Run := Run + Length(T);
  End;
  PRaw('?=');
End;

Procedure PFrom;
Var N : String; K : LongInt; Q : Boolean;
Begin
  PRaw('From: ');
  N := CfName;
  If N <> '' Then
  Begin
    If NeedEnc(N) Then PEncWords(N)
    Else
    Begin
      Q := False;
      For K := 1 To Length(N) Do
        If N[K] In [',', '.', ';', ':', '(', ')', '<', '>', '@', '"', '[', ']'] Then Q := True;
      If Q Then PRaw('"' + N + '"') Else PRaw(N);
    End;
    PRaw(' ');
  End;
  PRaw('<' + CfMail + '>');
  PCrLf;
End;

Procedure PCommonTail;
Begin
  PRaw('Date: ' + NowRfc(CfTz)); PCrLf;
  If CfOrg <> '' Then
  Begin
    PRaw('Organization: ');
    PEncWords(CfOrg);
    PCrLf;
  End;
  PRaw('User-Agent: ' + AppVer + ' (OS/2)'); PCrLf;
  PRaw('MIME-Version: 1.0'); PCrLf;
  PRaw('Content-Type: text/plain; charset=' + CsName); PCrLf;
  PRaw('Content-Transfer-Encoding: 8bit'); PCrLf;
End;

{ ligne du corps : points doubles au debut, blancs de fin retires }
Procedure PBody(S : String);
Begin
  If S <> '-- ' Then
    While (S <> '') And (S[Length(S)] = ' ') Do Delete(S, Length(S), 1);
  If (S <> '') And (S[1] = '.') Then PRaw('.');
  PText(S);
  PCrLf;
End;

{ References de la reponse : celles de l'article + son Message-ID }
Procedure PRefs;
Var K, L, N : LongInt; S : String;
Begin
  If CompRefs = '' Then Exit;
  PRaw('References:');
  { les plus anciennes peuvent etre omises (au plus 900 octets) }
  L := CurRefLen;
  K := 0;
  If L > 900 Then
  Begin
    K := L - 900;
    While (K < L) And (CurRefs[K] <> 32) Do Inc(K);
  End;
  N := 0;
  S := '';
  While K < L Do
  Begin
    If CurRefs[K] = 32 Then
    Begin
      If S <> '' Then
      Begin
        If N + Length(S) > 70 Then
        Begin
          PCrLf;
          N := 0;
        End;
        PRaw(' ' + S);
        N := N + Length(S) + 1;
      End;
      S := '';
    End
    Else If (CurRefs[K] > 32) And (Length(S) < 250) Then S := S + Chr(CurRefs[K]);
    Inc(K);
  End;
  If S <> '' Then
  Begin
    If N + Length(S) > 70 Then PCrLf;
    PRaw(' ' + S);
    N := N + Length(S) + 1;
  End;
  If N + Length(CompRefs) > 70 Then PCrLf;
  PRaw(' ' + CompRefs);
  PCrLf;
End;

{ boite Envoyer / Annuler de la redaction }
Procedure CompCommand(Id : LongInt);
Var Gs, Sj : String; K, Last : LongInt;
Begin
  Case Id Of
    1 :
      Begin
        Gs := TrimS(CtlText(DCtl[0]));
        Sj := TrimS(CtlText(DCtl[1]));
        { groupes separes par des virgules, sans blancs }
        K := 1;
        While K <= Length(Gs) Do
          If Gs[K] = ' ' Then Delete(Gs, K, 1) Else Inc(K);
        If Gs = '' Then
        Begin
          Dummy := Ask('Indiquez au moins un groupe (s'#130'par'#130's par des virgules).', 'Nouvel article',
                       MB_OK Or MB_ICONWARNING);
          Dummy := WinSetFocus(HWND_DESKTOP, DCtl[0]);
          Exit;
        End;
        If Sj = '' Then
        Begin
          Dummy := Ask('Indiquez le sujet de l''article.', 'Nouvel article', MB_OK Or MB_ICONWARNING);
          Dummy := WinSetFocus(HWND_DESKTOP, DCtl[1]);
          Exit;
        End;
        Last := EdN - 1;
        While (Last > 0) And (TrimS(Ed^[Last]) = '') Do Dec(Last);
        If (Last = 0) And (TrimS(Ed^[0]) = '') Then
        Begin
          Dummy := Ask('L''article est vide.', 'Nouvel article', MB_OK Or MB_ICONWARNING);
          Dummy := WinSetFocus(HWND_DESKTOP, EdWnd);
          Exit;
        End;
        If Ask('Envoyer l''article dans ' + Gs + ' ?', 'Nouvel article', MB_YESNO Or MB_ICONQUESTION) <> MBID_YES Then
          Exit;
        PostLen := 0;
        PFrom;
        PRaw('Newsgroups: ' + Gs); PCrLf;
        PRaw('Subject: '); PEncWords(Sj); PCrLf;
        PRefs;
        PCommonTail;
        PCrLf;
        For K := 0 To Last Do PBody(Ed^[K]);
        PRaw('.'); PCrLf;
        PostWhat := 1;
        CompOk := True;
        DlgRes := 1;
        DlgDone := True;
      End;
    2 :
      Begin
        If EdDirty Then
          If Ask('Abandonner cet article ?', 'Nouvel article', MB_YESNO Or MB_ICONQUESTION) <> MBID_YES Then Exit;
        DlgRes := 2;
        DlgDone := True;
      End;
  End;
End;

{ texte cite de l'article affiche (lignes de texte seulement) }
Procedure QuoteArticle;
Var I, K, Av, B : LongInt; S, Pre, T : String;
Begin
  For I := 0 To LnN - 1 Do
    If LnK[I] = LK_TEXT Then
    Begin
      S := LineText(I, 0);
      While (S <> '') And (S[Length(S)] = ' ') Do Delete(S, Length(S), 1);
      If (S <> '') And (S[1] = '>') Then Pre := '>' Else Pre := '> ';
      If S = '' Then EdAdd('>')
      Else
      Begin
        Av := MaxI(20, OptWrap - Length(Pre));
        While S <> '' Do
        Begin
          If Length(S) <= Av Then
          Begin
            EdAdd(Pre + S);
            S := '';
          End
          Else
          Begin
            B := Av + 1;
            While (B > 1) And (S[B] <> ' ') Do Dec(B);
            If B <= 1 Then B := Av + 1;
            T := Copy(S, 1, B - 1);
            EdAdd(Pre + T);
            S := Copy(S, B, 255);
            While (S <> '') And (S[1] = ' ') Do Delete(S, 1, 1);
            K := 1;
            { la suite d'une citation reste une citation }
            If Pre = '>' Then
            Begin
              While (K <= Length(T)) And (T[K] In ['>', ' ']) Do Inc(K);
              If K > 1 Then S := Copy(T, 1, K - 1) + S;
            End;
          End;
        End;
      End;
    End;
  { les lignes vides de la fin }
  While (EdN > 1) And ((Ed^[EdN - 1] = '>') Or (Ed^[EdN - 1] = '')) Do Dec(EdN);
End;

{ Mode : 0 nouvel article, 1 reponse }
Procedure ComposeDialog(Mode : LongInt);
Var Gs, Sj, S : String; K : LongInt;
Begin
  If ModalDepth > 0 Then Exit;
  If (CfMail = '') Or (Pos('@', CfMail) = 0) Then
  Begin
    Dummy := Ask('Indiquez d''abord votre nom et votre adresse (Options, Identit'#130').',
                 AppName, MB_OK Or MB_ICONINFO);
    IdentityDialog;
    If (CfMail = '') Or (Pos('@', CfMail) = 0) Then Exit;
  End;
  If Ed = Nil Then Ed := PEdLines(NewMem(SizeOf(TEdLines)));
  EdClear;
  EdN := 0;
  CompRefs := '';
  Gs := ''; Sj := '';
  If Mode = 1 Then
  Begin
    If LowS(CurFollow) = 'poster' Then
      Dummy := Ask('L''auteur demande une r'#130'ponse par courriel (Followup-To: poster) ; '
                   + 'la r'#130'ponse ira tout de m'#136'me dans le groupe.', 'R'#130'pondre', MB_OK Or MB_ICONINFO);
    If (CurFollow <> '') And (LowS(CurFollow) <> 'poster') Then Gs := CurFollow Else Gs := CurGroups;
    Sj := 'Re: ' + BaseSubj(CurSubj);
    CompRefs := CurMid;
    S := CurFromNm;
    If S = '' Then S := CurFromAd;
    Dummy := ParseDate(CurDate, Sj);
    If Sj <> '' Then EdAdd('Le ' + Copy(Sj, 1, 8) + ' ' + Copy(Sj, 10, 5) + ', ' + S + ' a '#130'crit :')
    Else EdAdd(S + ' a '#130'crit :');
    Sj := 'Re: ' + BaseSubj(CurSubj);
    QuoteArticle;
    EdAdd('');
  End
  Else If (GOpen >= 0) And (GOpen < GCount) Then Gs := Grp^[GOpen].Name
  Else If (GCur >= 0) And (GCur < GCount) Then Gs := Grp^[GCur].Name;
  EdRow := EdN;
  EdAdd('');
  If (CfSig[0] <> '') Or (CfSig[1] <> '') Or (CfSig[2] <> '') Then
  Begin
    EdAdd('');
    EdAdd('-- ');
    For K := 0 To 2 Do
      If CfSig[K] <> '' Then EdAdd(CfSig[K]);
  End;
  If EdN = 0 Then EdAdd('');
  EdCol := 0; EdTop := MaxI(0, EdRow - 4); EdLeft := 0; EdDirty := False;
  If Mode = 1 Then S := 'R'#130'pondre dans le groupe' Else S := 'Nouvel article';
  If Not DlgCreate(DK_COMPOSE, S + ' - ' + AppName, 616, 432) Then Exit;
  DLabel('Groupes :', 12, 10, 84);
  DEdit(0, Gs, 98, 10, 506, False);
  DLabel('Sujet :', 12, 38, 84);
  DEdit(1, Sj, 98, 38, 506, False);
  EdW := 616 - 24 - SbW; EdH := 432 - 74 - 50;
  EdVisR := (EdH - 4) Div ChH; EdVisC := (EdW - 8) Div ChW;
  PutZ(LongInt(@NameZ2), 'NnEdit');
  EdWnd := WinCreateWindow(DlgWnd, LongInt(@NameZ2), 0, WS_VISIBLE Or WS_TABSTOP, 12, DlgH - 70 - EdH,
                           EdW, EdH, DlgWnd, HWND_TOP, 50, 0, 0);
  EdSb := WinCreateWindow(DlgWnd, WC_SCROLLBAR, 0, WS_VISIBLE Or SBS_VERT, 12 + EdW, DlgH - 70 - EdH,
                          SbW, EdH, DlgWnd, HWND_TOP, 51, 0, 0);
  If PostOk Then S := 'Ctrl+V coller, Ctrl+Y effacer, Ctrl+U sans >'
  Else S := 'Serveur en lecture seule : envoi impossible.';
  DLabel(S, 12, DlgH - 38, 384);
  Dummy := DMake(WC_BUTTON, 'Envoyer', BS_PUSHBUTTON Or WS_TABSTOP, DlgW - 200, DlgH - 36, 100, 28, 1);
  Dummy := DMake(WC_BUTTON, 'Annuler', BS_PUSHBUTTON Or WS_TABSTOP, DlgW - 92, DlgH - 36, 82, 28, 2);
  EdSync;
  CompOk := False;
  If (Mode = 0) And (Gs = '') Then DFirst := 0 Else If Mode = 0 Then DFirst := 1 Else DFirst := 31;
  If DFirst = 31 Then
  Begin
    DCtl[31] := EdWnd;
  End;
  ModalLoop;
  EdWnd := 0; EdSb := 0;
  If CompOk Then
  Begin
    Request(K_POST, 0, 0);
    Hint := 'Envoi de l''article...';
    HintAt := MsCount;
    InvalidateStatus;
  End;
End;

{ annulation d'un article envoye par soi-meme (Control: cancel) }
Procedure CancelArticle;
Begin
  If (ArtKind <> 1) Or (CurMid = '') Then Exit;
  If (CfMail = '') Or (Pos(LowS(CfMail), LowS(CurFromAd)) = 0) Then
  Begin
    Dummy := Ask('Vous pouvez seulement annuler vos propres articles (l''adresse de l''auteur doit '
                 + #136'tre la v'#147'tre : Options, Identit'#130').', 'Annuler un article', MB_OK Or MB_ICONWARNING);
    Exit;
  End;
  If Ask('Demander aux serveurs de retirer l''article ' + CurMid + ' ?', 'Annuler un article',
         MB_YESNO Or MB_ICONQUESTION) <> MBID_YES Then Exit;
  PostLen := 0;
  PFrom;
  PRaw('Newsgroups: ' + CurGroups); PCrLf;
  PRaw('Subject: cmsg cancel ' + CurMid); PCrLf;
  PRaw('Control: cancel ' + CurMid); PCrLf;
  PCommonTail;
  PCrLf;
  PBody('Article annul'#130' par son auteur.');
  PRaw('.'); PCrLf;
  PostWhat := 2;
  Request(K_POST, 0, 0);
End;

{ fin de l'envoi }
Procedure PostDone(Ok : Boolean; Msg : String);
Var P : String;
Begin
  If Ok Then
  Begin
    If PostWhat = 2 Then Hint := 'Demande d''annulation envoy'#130'e.'
    Else Hint := 'Article envoy'#130' : ' + Msg;
    HintAt := MsCount;
    InvalidateStatus;
    { le serveur le montre apres quelques secondes }
    RefreshAt := MsCount + 4000;
  End
  Else
  Begin
    { l'article est garde comme brouillon }
    P := NewsDir + 'BROUILLON.TXT';
    If (PostLen > 3) And WriteFile(P, PostMem, PostLen - 3) Then
      ShowMessage('Envoi refus'#130, 'Le serveur refuse l''article : ' + Msg, 'Brouillon gard'#130' dans ' + P)
    Else ShowMessage('Envoi refus'#130, 'Le serveur refuse l''article :', Msg);
  End;
End;

{ ==================================================================== }
{ Presse-papiers, recherche, enregistrement                             }
{ ==================================================================== }

Var
  ClipMem, ClipPos : LongInt;
  FindStr : String;
  DragMode, DragOrg, DragVal : LongInt; { 1 separateur vertical, 2 horizontal, 3 choix de lignes, 4 bouton }
  LastMX, LastMY : LongInt;
  LastHint : String;
  RcSaveAt : LongInt;

Procedure ClipStart;
Begin
  If ClipMem = 0 Then ClipMem := NewMem(262144);
  ClipPos := 0;
End;

Procedure ClipPart(S : String);
Begin
  If (ClipMem = 0) Or (ClipPos + Length(S) + 3 > 262000) Then Exit;
  If S <> '' Then MoveB(LongInt(@S[1]), ClipMem + ClipPos, Length(S));
  ClipPos := ClipPos + Length(S);
End;

Procedure ClipEol;
Begin
  If (ClipMem = 0) Or (ClipPos + 3 > 262000) Then Exit;
  PByt(ClipMem + ClipPos)^ := 13; PByt(ClipMem + ClipPos + 1)^ := 10;
  ClipPos := ClipPos + 2;
End;

Procedure ClipAdd(S : String);
Begin
  ClipPart(S);
  ClipEol;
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

{ ligne logique I entiere (par morceaux de 255) }
Procedure ClipLine(I : LongInt);
Var F : LongInt;
Begin
  If LnK[I] = LK_SEP Then
  Begin
    ClipEol;
    Exit;
  End;
  F := 0;
  Repeat
    ClipPart(LineText(I, F));
    F := F + 255;
  Until F >= LnL^[I];
  ClipEol;
End;

Procedure CopyLines(A, B : LongInt);
Var I : LongInt;
Begin
  ClipStart;
  For I := A To B Do
    If (I >= 0) And (I < LnN) Then ClipLine(I);
  ClipDone;
End;

Procedure CopySelection;
Var A, B : LongInt;
Begin
  If (Pane = 1) And (SelArt >= 0) And ((ASelA < 0) Or (RowCnt = 0)) Then
  Begin
    { liste : sujet, auteur et date de l'article choisi }
    ClipStart;
    ClipAdd(Arts^[SelArt].Subj);
    ClipAdd(Arts^[SelArt].From + ' <' + Arts^[SelArt].Addr + '>, ' + Arts^[SelArt].Dt);
    ClipDone;
    Hint := 'Sujet copi'#130'.';
    InvalidateStatus;
    Exit;
  End;
  If RowCnt = 0 Then Exit;
  If ASelA < 0 Then
  Begin
    CopyLines(0, LnN - 1);
    Hint := 'Article copi'#130'.';
  End
  Else
  Begin
    A := RwL^[MinI(ASelA, ASelB)];
    B := RwL^[MaxI(ASelA, ASelB)];
    CopyLines(A, B);
    Hint := IStr(B - A + 1) + ' ligne(s) copi'#130'e(s).';
  End;
  InvalidateStatus;
End;

{ ---- recherche ---- }

Procedure FindNext;
Var R, K, N, I : LongInt; S : String;
Begin
  If FindStr = '' Then Exit;
  If (Pane = 2) Or ((RowCnt > 0) And (Pane <> 1)) Then
  Begin
    { dans l'article }
    If ASelA >= 0 Then R := MaxI(ASelA, ASelB) + 1 Else R := ATop;
    For K := 0 To RowCnt - 1 Do
    Begin
      N := (R + K) Mod MaxI(1, RowCnt);
      S := RowText(N);
      If PosCI(FindStr, S) > 0 Then
      Begin
        ASelA := N; ASelB := N;
        If (N < ATop) Or (N >= ATop + ArtRows) Then ATop := MaxI(0, N - ArtRows Div 3);
        SyncScroll;
        InvalidateArticle;
        Hint := '';
        InvalidateStatus;
        Exit;
      End;
    End;
  End
  Else
  Begin
    { dans la liste des articles : sujet et auteur }
    For K := 1 To DCount Do
    Begin
      N := (DCur + K) Mod MaxI(1, DCount);
      If N < 0 Then N := 0;
      I := Disp[N];
      If (PosCI(FindStr, Arts^[I].Subj) > 0) Or (PosCI(FindStr, Arts^[I].From) > 0) Then
      Begin
        SelectRow(N, False);
        Exit;
      End;
    End;
  End;
  Hint := '"' + FindStr + '" introuvable.';
  InvalidateStatus;
  Dummy := WinAlarm(HWND_DESKTOP, 0);
End;

Procedure FindDialog;
Var S : String; T : String;
Begin
  S := FindStr;
  If (Pane = 1) Or (RowCnt = 0) Then T := 'Chercher dans les sujets et les auteurs :'
  Else T := 'Chercher dans l''article :';
  If Not InputBox('Rechercher', T, S, False) Then Exit;
  FindStr := S;
  If FindStr <> '' Then
  Begin
    If Pane <> 1 Then ASelA := ASelA;
    FindNext;
  End;
End;

{ ---- enregistrement ---- }

Procedure SaveArticle;
Var S : String;
Begin
  If (ArtKind <> 1) Or (ArtLen = 0) Then Exit;
  If ArtNum > 0 Then S := NewsDir + 'ART' + IStr(ArtNum) + '.TXT'
  Else S := NewsDir + 'ARTICLE.TXT';
  If Not InputBox('Enregistrer l''article', 'Fichier (article complet, en-t'#136'tes compris) :', S, False) Then Exit;
  S := TrimS(S);
  If S = '' Then Exit;
  If FileExists(S) Then
    If Ask('Le fichier ' + S + ' existe. Le remplacer ?', 'Enregistrer', MB_YESNO Or MB_ICONQUESTION) <> MBID_YES Then Exit;
  If WriteFile(S, ArtMem, ArtLen) Then
  Begin
    Hint := 'Article enregistr'#130' dans ' + S;
    InvalidateStatus;
  End
  Else Dummy := Ask('Impossible d'''#130'crire ' + S, 'Enregistrer', MB_OK Or MB_ICONERROR);
End;

Procedure SaveAtts;
Var D, P, Last : String; K, N : LongInt;
Begin
  If AttN = 0 Then Exit;
  D := NewsDir + 'PJ';
  Dummy := DosCreateDir(Z(D), 0);
  D := D + '\';
  N := 0; Last := '';
  For K := 0 To AttN - 1 Do
  Begin
    P := SaveAttachment(K, D);
    If P <> '' Then
    Begin
      Inc(N);
      Last := P;
    End;
  End;
  If N = 0 Then Dummy := Ask('Aucune pi'#138'ce jointe n''a pu '#136'tre enregistr'#130'e.', AppName, MB_OK Or MB_ICONERROR)
  Else If N = 1 Then Dummy := Ask('Pi'#138'ce jointe enregistr'#130'e : ' + Last, AppName, MB_OK Or MB_ICONINFO)
  Else Dummy := Ask(IStr(N) + ' pi'#138'ces jointes enregistr'#130'es dans ' + D, AppName, MB_OK Or MB_ICONINFO);
End;

{ ---- groupe : proprietes, desabonnement ---- }

Procedure GroupInfo;
Var G, A : LongInt; S : String;
Begin
  G := GCur;
  If (G < 0) Or (G >= GCount) Then Exit;
  S := Grp^[G].Name + #10#10;
  If Grp^[G].Known Then
  Begin
    S := S + 'Articles sur le serveur : ' + IStr(Grp^[G].Cnt) + ' (num'#130'ros ' + IStr(Grp^[G].Lo) + ' '#133' '
         + IStr(Grp^[G].Hi) + ')' + #10;
    S := S + 'Non lus : ' + IStr(MaxI(0, Grp^[G].Unread)) + #10;
  End
  Else S := S + '(pas encore interrog'#130')' + #10;
  S := S + 'Plages lues enregistr'#130'es : ' + IStr(Grp^[G].RN);
  If ActLoaded Then
  Begin
    A := ActFind(Grp^[G].Name);
    If (A >= 0) And (Acts^[A].Desc <> '') Then S := S + #10#10 + Copy(Acts^[A].Desc, 1, 59);
    If (A >= 0) And ((Acts^[A].St = 'm') Or (Acts^[A].St = 'M')) Then S := S + #10 + 'Groupe mod'#130'r'#130'.';
  End;
  Dummy := Ask(S, 'Propri'#130't'#130's du groupe', MB_OK Or MB_ICONINFO);
End;

Procedure Unsubscribe;
Var G : LongInt; WasOpen : Boolean;
Begin
  G := GCur;
  If (G < 0) Or (G >= GCount) Then Exit;
  If Ask('Se d'#130'sabonner de ' + Grp^[G].Name + ' ?', AppName, MB_YESNO Or MB_ICONQUESTION) <> MBID_YES Then Exit;
  WasOpen := G = GOpen;
  If WasOpen Then
  Begin
    DropQueued(K_OVER); DropQueued(K_XOVER); DropQueued(K_ARTICLE);
  End;
  GroupDel(G);
  If WasOpen Then
  Begin
    ACount := 0; DCount := 0; DCur := -1; DTop := 0; SelArt := -1;
    ClearText; ArtKind := 0; ArtNum := 0; ArtWant := 0;
  End;
  RcSave;
  SyncScroll;
  UpdateTitle;
  UpdateMenus;
  Invalidate;
End;

Procedure ByMessageId;
Var S : String;
Begin
  S := '';
  If Not InputBox('Article par Message-ID', 'Message-ID (ex. <abc123@exemple.org>) :', S, False) Then Exit;
  S := TrimS(S);
  If Copy(S, 1, 5) = 'news:' Then Delete(S, 1, 5);
  If S = '' Then Exit;
  If S[1] <> '<' Then S := '<' + S;
  If S[Length(S)] <> '>' Then S := S + '>';
  ArtWantMid := S;
  ArtGroup := -1;
  Request(K_ARTMID, 0, 0);
End;

Procedure About;
Begin
  Dummy := Ask(AppVer + #10#10 + 'Lecteur de nouvelles Usenet (NNTP, RFC 3977) pour OS2-Zero : '
    + 'TLS, AUTHINFO, fils de discussion, MIME, pi'#138'ces jointes, marques .newsrc.' + #10#10
    + 'Sylvain Maltais - www.gladir.com/os2-0', 'A propos du ' + AppName, MB_OK Or MB_ICONINFO);
End;

{ nouvelle presentation de la liste (tri, fils, filtre) }
Procedure ReView;
Begin
  BuildView;
  If DCur >= 0 Then ShowHdrRow;
  SyncScroll;
  SaveOptions;
  UpdateMenus;
  Invalidate;
End;

Procedure SortOn(Key : LongInt);
Begin
  If SortBy = Key Then SortDesc := Not SortDesc
  Else
  Begin
    SortBy := Key;
    SortDesc := False;
  End;
  ReView;
End;

Procedure ArtOptChanged;
Begin
  If (ArtKind = 1) And (ArtLen > 0) Then
  Begin
    ParseArticle;
    ATop := 0; ASelA := -1; ASelB := -1;
    ShowArtPane;
  End;
  InvalidateTitles;
  UpdateMenus;
End;

{ ==================================================================== }
{ Commandes des menus                                                   }
{ ==================================================================== }

Procedure DoMenu(Cmd : LongInt);
Var S : String;
Begin
  If ModalDepth > 0 Then Exit;
  Case Cmd Of
    CM_CONNECT : ConnectDialog;
    CM_DISCONNECT :
      Begin
        Disconnect;
        SetActivity('D'#130'connexion...');
      End;
    CM_SAVEART : SaveArticle;
    CM_SAVEATT : SaveAtts;
    CM_FOLDER :
      If Not RunExe('EXPLORER.EXE', NewsDir) Then
        Dummy := Ask('Dossier des nouvelles : ' + NewsDir, AppName, MB_OK Or MB_ICONINFO);
    CM_EXIT : Dummy := WinPostMsg(MainWnd, WM_CLOSE, 0, 0);
    CM_COPY : CopySelection;
    CM_COPYART :
      If RowCnt > 0 Then
      Begin
        CopyLines(0, LnN - 1);
        Hint := 'Article copi'#130'.';
        InvalidateStatus;
      End;
    CM_COPYURL :
      If CurMid <> '' Then
      Begin
        S := CurMid;
        If (S <> '') And (S[1] = '<') Then Delete(S, 1, 1);
        If (S <> '') And (S[Length(S)] = '>') Then Delete(S, Length(S), 1);
        ClipStart;
        ClipPart('news:' + S);
        ClipDone;
        Hint := 'news:' + S;
        InvalidateStatus;
      End;
    CM_SELALL :
      If RowCnt > 0 Then
      Begin
        ASelA := 0; ASelB := RowCnt - 1;
        Pane := 2;
        Invalidate;
      End;
    CM_FIND : FindDialog;
    CM_FINDNEXT : If FindStr = '' Then FindDialog Else FindNext;
    CM_TOOLBAR :
      Begin
        OptToolbar := Not OptToolbar;
        SaveOptions;
        Layout;
        SyncScroll;
        UpdateMenus;
        Invalidate;
      End;
    CM_THREADS :
      Begin
        OptThreads := Not OptThreads;
        ReView;
      End;
    CM_HIDEREAD :
      Begin
        OptHideRead := Not OptHideRead;
        ReView;
      End;
    CM_SORTDATE : SortOn(0);
    CM_SORTNUM : SortOn(1);
    CM_SORTSUBJ : SortOn(2);
    CM_SORTFROM : SortOn(3);
    CM_SORTDESC :
      Begin
        SortDesc := Not SortDesc;
        ReView;
      End;
    CM_ALLHDR :
      Begin
        OptAllHdr := Not OptAllHdr;
        SaveOptions;
        ArtOptChanged;
      End;
    CM_SOURCE :
      Begin
        OptSource := Not OptSource;
        ArtOptChanged;
      End;
    CM_QUOTECLR :
      Begin
        OptQuoteClr := Not OptQuoteClr;
        SaveOptions;
        UpdateMenus;
        InvalidateArticle;
      End;
    CM_SUBSCRIBE : SubscribeDialog;
    CM_REFRESH : RefreshGroup;
    CM_REFRESHALL : RefreshAll;
    CM_OLDER :
      If (GOpen >= 0) And (GOpen < GCount) Then
      Begin
        If FetchWin >= MaxArt Then
        Begin
          Hint := 'Au plus ' + IStr(MaxArt) + ' articles par groupe.';
          InvalidateStatus;
        End
        Else
        Begin
          { la fenetre des articles charges s'agrandit }
          DropQueued(K_OVER); DropQueued(K_XOVER);
          FetchWin := MinI(MaxArt, FetchWin + OptMaxFetch);
          ACount := 0; DCount := 0; DCur := -1; DTop := 0; SelArt := -1;
          Request(K_GROUP, GOpen, 1);
          Invalidate;
        End;
      End;
    CM_GRPREAD : If (GCur >= 0) Then GroupRead(GCur, True);
    CM_GRPUNREAD : If (GCur >= 0) Then GroupRead(GCur, False);
    CM_UNSUB : Unsubscribe;
    CM_GRPINFO : GroupInfo;
    CM_NEWART : ComposeDialog(0);
    CM_REPLY, CM_REPLYQUOTE : If (ArtKind = 1) And (ArtLen > 0) Then ComposeDialog(1);
    CM_NEXTUNREAD : If GOpen >= 0 Then GoNextUnread Else If GCount > 0 Then OpenGroup(MaxI(0, GCur));
    CM_PREVUNREAD : GoPrevUnread;
    CM_NEXTTHREAD : GoNextThread;
    CM_NEXTART : If DCur < DCount - 1 Then SelectRow(DCur + 1, True);
    CM_PREVART : If DCur > 0 Then SelectRow(DCur - 1, True);
    CM_TOGGLEREAD : ToggleRead;
    CM_THREADREAD : ThreadRead;
    CM_BYMSGID : ByMessageId;
    CM_CANCELART : CancelArticle;
    CM_PREFS : PrefsDialog;
    CM_IDENTITY : IdentityDialog;
    CM_HELPUSE : ShowHelp;
    CM_HELPKEYS : ShowHelpKeys;
    CM_ABOUT : About;
  End;
  UpdateMenus;
End;

{ ==================================================================== }
{ Souris                                                                }
{ ==================================================================== }

Function TbAt(X, Y : LongInt) : LongInt;
Var K : LongInt;
Begin
  TbAt := -1;
  If Not OptToolbar Or (Y < 3) Or (Y > 27) Then Exit;
  For K := 0 To TbBtns - 1 Do
    If (TbCmd[K] <> 0) And (X >= TbX(K)) And (X <= TbX(K) + 25) Then TbAt := K;
End;

Function TbHint(Cmd : LongInt) : String;
Begin
  Case Cmd Of
    CM_CONNECT : TbHint := 'Connexion '#133' un serveur de nouvelles';
    CM_DISCONNECT : TbHint := 'D'#130'connexion';
    CM_SUBSCRIBE : TbHint := 'Abonnements aux groupes';
    CM_REFRESH : TbHint := 'Actualiser le groupe (F5)';
    CM_NEWART : TbHint := 'Nouvel article (Ctrl+N)';
    CM_REPLY : TbHint := 'R'#130'pondre dans le groupe (R)';
    CM_PREVUNREAD : TbHint := 'Article non lu pr'#130'c'#130'dent (P)';
    CM_NEXTUNREAD : TbHint := 'Article non lu suivant (N)';
    CM_TOGGLEREAD : TbHint := 'Marquer comme lu ou non lu (M)';
    CM_GRPREAD : TbHint := 'Marquer le groupe comme lu (C)';
    CM_PREFS : TbHint := 'Pr'#130'f'#130'rences';
    CM_HELPUSE : TbHint := 'Aide (F1)';
  Else
    TbHint := '';
  End;
End;

Function ArtRowAt(Y : LongInt) : LongInt;
Begin
  ArtRowAt := ATop + (Y - AY - TitH - 2) Div ChH;
End;

{ menu contextuel selon le volet }
Procedure ContextMenu(X, Y : LongInt);
Var K : LongInt;
Begin
  MStart;
  If (X < GX2) And (Y >= PT) And (Y < PB) Then
  Begin
    K := GTop + (Y - PT - TitH - 2) Div ChH;
    If (Y >= PT + TitH) And (K >= 0) And (K < GCount) Then
    Begin
      GCur := K;
      Pane := 0;
      InvalidateGroups;
      MItem(CM_REFRESH, '~Actualiser');
      MItem(CM_GRPREAD, '~Marquer le groupe comme lu');
      MItem(CM_GRPUNREAD, 'Marquer le groupe comme ~non lu');
      MSep;
      MItem(CM_GRPINFO, '~Propri'#130't'#130's');
      MItem(CM_UNSUB, '~Se d'#130'sabonner');
      MSep;
    End;
    MItem(CM_SUBSCRIBE, 'A~bonnements...');
    MItem(CM_REFRESHALL, 'Actualiser ~tous les groupes');
  End
  Else If (X >= RX) And (Y >= PT) And (Y < HB) Then
  Begin
    K := DTop + (Y - PT - TitH - 2) Div ChH;
    If (Y >= PT + TitH) And (K >= 0) And (K < DCount) Then SelectRow(K, True);
    Pane := 1;
    If SelArt >= 0 Then
    Begin
      MItem(CM_REPLY, '~R'#130'pondre au groupe...');
      MItem(CM_TOGGLEREAD, '~Lu / non lu');
      MItem(CM_THREADREAD, 'Fil ~entier comme lu');
      MItem(CM_COPY, '~Copier le sujet');
      MSep;
    End;
    MItem(CM_NEWART, '~Nouvel article...');
    MSep;
    MItem(CM_THREADS, '~Fils de discussion');
    MItem(CM_HIDEREAD, '~Masquer les articles lus');
    MItem(CM_OLDER, 'Articles plus ~anciens');
  End
  Else If (X >= RX) And (Y >= AY) And (Y < PB) Then
  Begin
    Pane := 2;
    K := ArtRowAt(Y);
    If (ASelA < 0) And (K >= 0) And (K < RowCnt) And (Y >= AY + TitH) Then
    Begin
      ASelA := K; ASelB := K;
    End;
    MItem(CM_COPY, '~Copier'#9'Ctrl+C');
    MItem(CM_COPYART, 'Copier l''~article entier');
    MItem(CM_SELALL, '~S'#130'lectionner tout');
    MItem(CM_FIND, 'Rec~hercher...'#9'Ctrl+F');
    If (ArtKind = 1) And (ArtLen > 0) Then
    Begin
      MSep;
      MItem(CM_REPLY, '~R'#130'pondre au groupe...');
      MItem(CM_SAVEART, '~Enregistrer l''article...');
      If AttN > 0 Then MItem(CM_SAVEATT, 'Enregistrer les ~pi'#138'ces jointes');
      MItem(CM_COPYURL, 'Copier l''a~dresse (news:)');
      MSep;
      MItem(CM_ALLHDR, '~Tous les en-t'#136'tes');
      MItem(CM_SOURCE, 'S~ource de l''article');
    End;
  End
  Else Exit;
  Invalidate;
  Popup(X, Y);
End;

Procedure MouseDown(X, Y, B : LongInt);
Var K : LongInt;
Begin
  Dummy := WinSetFocus(HWND_DESKTOP, MainWnd);
  If B = 2 Then
  Begin
    ContextMenu(X, Y);
    Exit;
  End;
  { barre d'outils }
  If OptToolbar And (Y < TbH) Then
  Begin
    K := TbAt(X, Y);
    If K >= 0 Then
    Begin
      TbDown := K; TbHot := K;
      DragMode := 4;
      Dummy := WinSetCapture(HWND_DESKTOP, MainWnd);
      InvRect(0, 0, CW, TbH);
    End;
    Exit;
  End;
  If (Y < PT) Or (Y >= PB) Then Exit;
  { separateurs }
  If (X >= GX2) And (X < RX) Then
  Begin
    DragMode := 1; DragOrg := X; DragVal := GW;
    Dummy := WinSetCapture(HWND_DESKTOP, MainWnd);
    Exit;
  End;
  If (X >= RX) And (Y >= HB) And (Y < AY) Then
  Begin
    DragMode := 2; DragOrg := Y; DragVal := HB;
    Dummy := WinSetCapture(HWND_DESKTOP, MainWnd);
    Exit;
  End;
  If X < GX2 Then
  Begin
    { groupes : un clic ouvre le groupe }
    Pane := 0;
    K := GTop + (Y - PT - TitH - 2) Div ChH;
    If (Y >= PT + TitH) And (K >= 0) And (K < GCount) Then
    Begin
      GCur := K;
      If K <> GOpen Then OpenGroup(K);
    End;
    Invalidate;
    UpdateMenus;
    Exit;
  End;
  If Y < HB Then
  Begin
    Pane := 1;
    If Y < PT + TitH Then
    Begin
      { en-tetes des colonnes : tri }
      If X < ColS + 2 Then SortOn(1)
      Else If X < ColF Then SortOn(2)
      Else If X < ColD Then SortOn(3)
      Else If X < ColL Then SortOn(0)
      Else SortOn(1);
      Exit;
    End;
    K := DTop + (Y - PT - TitH - 2) Div ChH;
    If (K >= 0) And (K < DCount) Then
    Begin
      { clic dans la marque : lu / non lu }
      If X < ColS Then
      Begin
        SelectRow(K, False);
        ToggleRead;
      End
      Else SelectRow(K, True);
    End;
    Invalidate;
    Exit;
  End;
  If Y >= AY + TitH Then
  Begin
    Pane := 2;
    K := ArtRowAt(Y);
    If (K >= 0) And (K < RowCnt) Then
    Begin
      ASelA := K; ASelB := K;
      DragMode := 3;
      Dummy := WinSetCapture(HWND_DESKTOP, MainWnd);
    End
    Else
    Begin
      ASelA := -1; ASelB := -1;
    End;
    Invalidate;
  End;
End;

Procedure MouseMove(X, Y : LongInt);
Var K, H : LongInt; S : String;
Begin
  LastMX := X; LastMY := Y;
  Case DragMode Of
    1 :
      Begin
        K := DragVal + X - DragOrg;
        If K < 100 Then K := 100;
        If K > CW Div 2 Then K := CW Div 2;
        If K <> GW Then
        Begin
          GW := K;
          Layout;
          SyncScroll;
          Invalidate;
        End;
      End;
    2 :
      Begin
        H := PB - PT;
        If H > 0 Then
        Begin
          K := ((DragVal + Y - DragOrg - PT) * 100) Div H;
          If K < 15 Then K := 15;
          If K > 85 Then K := 85;
          If K <> HPct Then
          Begin
            HPct := K;
            Layout;
            SyncScroll;
            Invalidate;
          End;
        End;
      End;
    3 :
      Begin
        K := ArtRowAt(Y);
        If Y < AY + TitH Then
        Begin
          If ATop > 0 Then Dec(ATop);
          K := ATop;
        End
        Else If Y >= PB Then
        Begin
          If ATop + ArtRows < RowCnt Then Inc(ATop);
          K := ATop + ArtRows - 1;
        End;
        If K >= RowCnt Then K := RowCnt - 1;
        If K < 0 Then K := 0;
        If K <> ASelB Then
        Begin
          ASelB := K;
          SyncScroll;
          InvalidateArticle;
        End;
      End;
    4 :
      Begin
        K := TbAt(X, Y);
        If K <> TbDown Then K := -1;
        If K <> TbHot Then
        Begin
          TbHot := K;
          InvRect(0, 0, CW, TbH);
        End;
      End;
  Else
    Begin
      { bulle de la barre d'outils dans la barre d'etat }
      S := '';
      If OptToolbar And (Y < TbH) Then
      Begin
        K := TbAt(X, Y);
        If K >= 0 Then S := TbHint(TbCmd[K]);
      End;
      If (S <> '') And (S <> Hint) Then
      Begin
        Hint := S;
        InvalidateStatus;
      End
      Else If (S = '') And (Hint <> '') And (Y < TbH) Then
      Begin
        Hint := '';
        InvalidateStatus;
      End;
    End;
  End;
End;

Procedure MouseUp(X, Y : LongInt);
Var K, M : LongInt;
Begin
  M := DragMode;
  DragMode := 0;
  If M <> 0 Then Dummy := WinSetCapture(HWND_DESKTOP, 0);
  Case M Of
    1, 2 :
      Begin
        IniWrite('GroupWidth', IStr(GW));
        IniWrite('ListPercent', IStr(HPct));
      End;
    3 :
      If ASelA = ASelB Then
      Begin
        { simple clic : pas de selection }
        ASelA := -1; ASelB := -1;
        InvalidateArticle;
      End;
    4 :
      Begin
        K := TbDown;
        TbDown := -1;
        InvRect(0, 0, CW, TbH);
        If (K >= 0) And (K = TbHot) And TbEnabled(TbCmd[K]) Then
          Dummy := WinPostMsg(MainWnd, WM_COMMAND, TbCmd[K], 0);
        TbHot := -1;
      End;
  End;
End;

Procedure MouseDbl(X, Y : LongInt);
Var K, C, U, L, P : LongInt; S, T : String;
Begin
  If (X < GX2) And (Y >= PT + TitH) And (Y < PB) Then
  Begin
    K := GTop + (Y - PT - TitH - 2) Div ChH;
    If (K >= 0) And (K < GCount) Then OpenGroup(K);
    Exit;
  End;
  If (X >= RX) And (Y >= AY + TitH) And (Y < PB) Then
  Begin
    K := ArtRowAt(Y);
    If (K < 0) Or (K >= RowCnt) Then Exit;
    S := RowText(K);
    C := (X - RX - 6) Div ChW + 1;
    If (LnK[RwL^[K]] = LK_HDR) And (RwC[K] <> 0) Then C := C - HdrW;
    { adresse Web }
    P := 1;
    Repeat
      U := UrlAt(S, P, L);
      If U > 0 Then
      Begin
        If (C >= U) And (C < U + L) Then
        Begin
          T := Copy(S, U, L);
          If Not RunExe('BROWSER.EXE', T) Then
            Dummy := Ask('Le Navigateur Web (BROWSER.EXE) est introuvable.', AppName, MB_OK Or MB_ICONWARNING);
          ASelA := -1; ASelB := -1;
          InvalidateArticle;
          Exit;
        End;
        P := U + MaxI(1, L);
      End;
    Until U = 0;
    { <Message-ID> sous le pointeur : l'article cite }
    If (C >= 1) And (C <= Length(S)) Then
    Begin
      U := C;
      While (U > 1) And (S[U] <> '<') And (S[U] <> ' ') Do Dec(U);
      L := C;
      While (L < Length(S)) And (S[L] <> '>') And (S[L] <> ' ') Do Inc(L);
      If (S[U] = '<') And (S[L] = '>') Then
      Begin
        T := Copy(S, U, L - U + 1);
        If (Pos('@', T) > 0) And (Pos(':', T) = 0) Then
        Begin
          ArtWantMid := T;
          ArtGroup := -1;
          ASelA := -1; ASelB := -1;
          Request(K_ARTMID, 0, 0);
          Exit;
        End;
      End;
    End;
  End;
End;

{ ==================================================================== }
{ Clavier                                                               }
{ ==================================================================== }

Procedure ScrollArt(D : LongInt);
Begin
  ATop := ATop + D;
  If ATop > MaxI(0, RowCnt - ArtRows) Then ATop := MaxI(0, RowCnt - ArtRows);
  If ATop < 0 Then ATop := 0;
  SyncScroll;
  InvalidateArticle;
End;

Procedure MoveGroup(D : LongInt);
Begin
  If GCount = 0 Then Exit;
  GCur := GCur + D;
  If GCur >= GCount Then GCur := GCount - 1;
  If GCur < 0 Then GCur := 0;
  ShowGroupRow;
  SyncScroll;
  InvalidateGroups;
  UpdateMenus;
End;

Procedure MoveRow(D : LongInt; Fetch : Boolean);
Var K : LongInt;
Begin
  If DCount = 0 Then Exit;
  K := DCur + D;
  If DCur < 0 Then K := 0;
  If K >= DCount Then K := DCount - 1;
  If K < 0 Then K := 0;
  SelectRow(K, Fetch);
End;

Function KeyDown(Fl, Ch, Vk : LongInt) : Boolean;
Var Ctrl, Shift : Boolean; C : Char;
Begin
  KeyDown := True;
  Ctrl := (Fl And KC_CTRL) <> 0;
  Shift := (Fl And KC_SHIFT) <> 0;
  If (Fl And KC_VIRTUALKEY) <> 0 Then
  Begin
    Case Vk Of
      PVK_F1 : DoMenu(CM_HELPUSE);
      PVK_F3 : DoMenu(CM_EXIT);
      PVK_F5 : DoMenu(CM_REFRESH);
      PVK_TAB, PVK_BACKTAB :
        Begin
          If Shift Or (Vk = PVK_BACKTAB) Then Pane := (Pane + 2) Mod 3 Else Pane := (Pane + 1) Mod 3;
          Invalidate;
        End;
      PVK_UP, PVK_DOWN, PVK_PAGEUP, PVK_PAGEDOWN, PVK_HOME, PVK_END :
        Case Pane Of
          0 :
            Case Vk Of
              PVK_UP : MoveGroup(-1);
              PVK_DOWN : MoveGroup(1);
              PVK_PAGEUP : MoveGroup(-GrpRows);
              PVK_PAGEDOWN : MoveGroup(GrpRows);
              PVK_HOME : MoveGroup(-GCount);
              PVK_END : MoveGroup(GCount);
            End;
          1 :
            Case Vk Of
              PVK_UP : MoveRow(-1, True);
              PVK_DOWN : MoveRow(1, True);
              PVK_PAGEUP : MoveRow(-HdrRows, False);
              PVK_PAGEDOWN : MoveRow(HdrRows, False);
              PVK_HOME : MoveRow(-DCount, False);
              PVK_END : MoveRow(DCount, False);
            End;
        Else
          Case Vk Of
            PVK_UP : ScrollArt(-1);
            PVK_DOWN : ScrollArt(1);
            PVK_PAGEUP : ScrollArt(-(ArtRows - 1));
            PVK_PAGEDOWN : ScrollArt(ArtRows - 1);
            PVK_HOME : ScrollArt(-RowCnt);
            PVK_END : ScrollArt(RowCnt);
          End;
        End;
      PVK_NEWLINE, PVK_ENTER :
        Case Pane Of
          0 : If (GCur >= 0) And (GCur < GCount) Then OpenGroup(GCur);
          1 :
            If DCur >= 0 Then
            Begin
              ArtNum := 0;
              SelectRow(DCur, True);
            End;
        Else
          ScrollArt(1);
        End;
      PVK_SPACE :
        If (RowCnt > 0) And (ATop + ArtRows < RowCnt) Then ScrollArt(ArtRows - 1)
        Else DoMenu(CM_NEXTUNREAD);
      PVK_INSERT : If Ctrl Then DoMenu(CM_COPY) Else KeyDown := False;
    Else
      KeyDown := False;
    End;
    If KeyDown Or ((Fl And KC_CHAR) = 0) Then Exit;
    KeyDown := True;
  End;
  If (Fl And KC_CHAR) = 0 Then
  Begin
    If Ctrl And (Ch > 0) Then
    Begin
      C := Chr(Ch Or $20);
      Case C Of
        'n' : DoMenu(CM_NEWART);
        'c' : DoMenu(CM_COPY);
        'f' : DoMenu(CM_FIND);
        'g' : DoMenu(CM_FINDNEXT);
        'a' : DoMenu(CM_SELALL);
        'r' : DoMenu(CM_REPLY);
      Else
        KeyDown := False;
      End;
    End
    Else KeyDown := False;
    Exit;
  End;
  If Ctrl Then
  Begin
    C := Chr(Ch Or $20);
    Case C Of
      'n' : DoMenu(CM_NEWART);
      'c' : DoMenu(CM_COPY);
      'f' : DoMenu(CM_FIND);
      'g' : DoMenu(CM_FINDNEXT);
      'a' : DoMenu(CM_SELALL);
      'r' : DoMenu(CM_REPLY);
    Else
      KeyDown := False;
    End;
    Exit;
  End;
  If (Fl And KC_ALT) <> 0 Then
  Begin
    KeyDown := False;
    Exit;
  End;
  Case Chr(Ch And 255) Of
    'n', 'N' : DoMenu(CM_NEXTUNREAD);
    'p', 'P' : DoMenu(CM_PREVUNREAD);
    't', 'T' : DoMenu(CM_NEXTTHREAD);
    'm', 'M' : DoMenu(CM_TOGGLEREAD);
    'k', 'K' : DoMenu(CM_THREADREAD);
    'c', 'C' : DoMenu(CM_GRPREAD);
    'r', 'R' : DoMenu(CM_REPLY);
    ' ' :
      If (RowCnt > 0) And (ATop + ArtRows < RowCnt) Then ScrollArt(ArtRows - 1)
      Else DoMenu(CM_NEXTUNREAD);
  Else
    KeyDown := False;
  End;
End;

{ ==================================================================== }
{ Minuterie (1 s)                                                       }
{ ==================================================================== }

Procedure OnTimer;
Var Now : LongInt;
Begin
  Now := MsCount;
  { message de la barre d'etat efface apres 6 s }
  If Hint <> LastHint Then
  Begin
    LastHint := Hint;
    HintAt := Now;
  End
  Else If (Hint <> '') And (Now - HintAt > 6000) And (DragMode = 0) Then
  Begin
    Hint := ''; LastHint := '';
    InvalidateStatus;
  End;
  If (RefreshAt <> 0) And (Now - RefreshAt >= 0) Then
  Begin
    RefreshAt := 0;
    If (GOpen >= 0) And (ModalDepth = 0) Then RefreshGroup;
  End;
  If (PendLoginAt <> 0) And (ModalDepth = 0) Then
  Begin
    PendLoginAt := 0;
    AskLogin;
  End;
  { marques de lecture enregistrees regulierement }
  If RcDirty And (Now - RcSaveAt > 15000) Then
  Begin
    RcSaveAt := Now;
    RcSave;
  End;
  If NetPhase = 4 Then
  Begin
    { serveur muet : la connexion est refaite }
    If (CurK <> K_NONE) And (Now - LastRecv > 90000) Then
    Begin
      NetErr := 'Le serveur ne r'#130'pond plus.';
      NetStop := True;
    End
    { connexion gardee ouverte (DATE apres 3 minutes) }
    Else If Ready And (CurK = K_NONE) And (QN = 0) And (Now - LastCmdAt > 180000) Then Request(K_DATE, 0, 0);
  End;
End;

{ ==================================================================== }
{ Fenetre principale                                                    }
{ ==================================================================== }

Function MainProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var X, Y, Id, Cmd, Pos0 : LongInt; S : String;
Begin
  MainProc := 0;
  Case Msg Of
    WM_PAINT : PaintAll(H);
    WM_ERASEBACKGROUND : MainProc := 0;
    WM_SIZE :
      If ArtSb <> 0 Then
      Begin
        Layout;
        SyncScroll;
        Invalidate;
      End;
    WM_COMMAND : DoMenu(Lo16(Mp1));
    WM_CONTROL : ;
    WM_TIMER : OnTimer;
    WM_NNDATA : If Mp2 = NetGen Then ProcessInput;
    WM_NNMORE : If Mp2 = NetGen Then ProcessInput;
    WM_NNNET :
      If Mp2 = NetGen Then
        Case Mp1 Of
          1, 2, 3 :
            Begin
              NetPhase := Mp1;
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
        { molette : le volet sous le pointeur }
        If Id = 0 Then
        Begin
          If LastMX < GX2 Then Id := 1
          Else If LastMY < HB Then Id := 2
          Else Id := 3;
        End;
        Case Id Of
          1 :
            Begin
              Case Cmd Of
                SB_LINEUP : Dec(GTop, 3);
                SB_LINEDOWN : Inc(GTop, 3);
                SB_PAGEUP : Dec(GTop, GrpRows);
                SB_PAGEDOWN : Inc(GTop, GrpRows);
                SB_SLIDERTRACK, SB_SLIDERPOSITION : GTop := Pos0;
              End;
              SyncScroll;
              InvalidateGroups;
            End;
          2 :
            Begin
              Case Cmd Of
                SB_LINEUP : Dec(DTop, 3);
                SB_LINEDOWN : Inc(DTop, 3);
                SB_PAGEUP : Dec(DTop, HdrRows);
                SB_PAGEDOWN : Inc(DTop, HdrRows);
                SB_SLIDERTRACK, SB_SLIDERPOSITION : DTop := Pos0;
              End;
              SyncScroll;
              InvalidateHeaders;
            End;
          3 :
            Begin
              Case Cmd Of
                SB_LINEUP : Dec(ATop, 3);
                SB_LINEDOWN : Inc(ATop, 3);
                SB_PAGEUP : Dec(ATop, ArtRows - 1);
                SB_PAGEDOWN : Inc(ATop, ArtRows - 1);
                SB_SLIDERTRACK, SB_SLIDERPOSITION : ATop := Pos0;
              End;
              SyncScroll;
              InvalidateArticle;
            End;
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
        MainProc := 1;
      End;
    WM_MOUSEMOVE :
      Begin
        X := S16(Mp1); Y := CH - 1 - S16(Mp1 Shr 16);
        MouseMove(X, Y);
        MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
      End;
    WM_CHAR :
      Begin
        If ((Lo16(Mp1) And KC_KEYUP) = 0) And (ModalDepth = 0) And KeyDown(Lo16(Mp1), Lo16(Mp2), Hi16(Mp2)) Then
          MainProc := 1
        Else MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
      End;
    WM_USER + 20 :
      If ModalDepth > 0 Then PendLoginAt := 1 Else AskLogin;
    WM_USER + 21 :
      Begin
        MsgPending := False;
        S := Copy(MsgL1, 1, 160);
        If MsgL2 <> '' Then S := S + #10#10 + Copy(MsgL2, 1, 90);
        Dummy := Ask(S, MsgTitle, MB_OK Or MB_ICONWARNING);
      End;
    WM_CLOSE :
      Begin
        If RcDirty Then RcSave;
        Disconnect;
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
  NetRBuf := NewMem(20000); NetSBuf := NewMem(16400);
  WorkBuf := NewMem(65600);
  Grp := PGroups(NewMem(SizeOf(TGroups)));
  Arts := PArts(NewMem(SizeOf(TArts)));
  Acts := Nil; ActIdx := Nil; SubIdx := Nil; Ed := Nil;
  RcMem := NewMem(1048600);
  ArtMem := NewMem(ArtSize + 16);
  DecMem := NewMem(ArtSize + 16);
  TxtMem := NewMem(TextSize + 16);
  LineMem := NewMem(60100);
  LnS := PLngs(NewMem(MaxLn * 4 + 16)); LnL := PLngs(NewMem(MaxLn * 4 + 16));
  RwL := PLngs(NewMem(MaxRows * 4 + 16)); RwO := PLngs(NewMem(MaxRows * 4 + 16));
  RwN := PLngs(NewMem(MaxRows * 4 + 16));
  PostMem := NewMem(PostSize + 16);
  If (Grp = Nil) Or (Arts = Nil) Or (ArtMem = 0) Or (TxtMem = 0) Or (RwN = Nil) Or (PostMem = 0) Then
  Begin
    Dummy := WinMessageBox(HWND_DESKTOP, HWND_DESKTOP, Z('M'#130'moire insuffisante pour le Client Usenet.'),
                           Z2(AppName), 0, MB_OK Or MB_ICONERROR);
    Dummy := DosExit(1, 1);
  End;
  Frame := 0; MainWnd := 0; MenuBar := 0; PopH := 0; GrpSb := 0; HdrSb := 0; ArtSb := 0;
  TbDown := -1; TbHot := -1; DragMode := 0; ModalDepth := 0;
  GCount := 0; GCur := -1; GTop := 0; GOpen := -1;
  ACount := 0; DCount := 0; DCur := -1; DTop := 0; SelArt := -1;
  LnN := 0; RowCnt := 0; ATop := 0; ASelA := -1; ASelB := -1; ArtKind := 0; ArtNum := 0;
  Pane := 0; Hint := ''; Activity := ''; ConnLabel := '';
  QN := 0; CurK := K_NONE; NetPhase := 0;
  FindAppDir;
  LoadOptions;
  GW := SInt(IniRead('GroupWidth', '176'), 176);
  HPct := SInt(IniRead('ListPercent', '42'), 42);
  If (HPct < 15) Or (HPct > 85) Then HPct := 42;
  ResetServerState;
  RcLoad;
  If GCount > 0 Then GCur := 0;
  FetchWin := OptMaxFetch;
  { CS_SIZEREDRAW (4) : tout redessiner quand la taille change }
  Dummy := WinRegisterClass(Hab, Z('NnMain'), LongInt(@MainProc), 4, 0);
  Dummy := WinRegisterClass(Hab, Z('NnDlg'), LongInt(@DlgProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('NnList'), LongInt(@SubProc), 0, 0);
  Dummy := WinRegisterClass(Hab, Z('NnEdit'), LongInt(@EdProc), 0, 0);
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_SIZEBORDER Or FCF_MINBUTTON Or FCF_MAXBUTTON Or FCF_TASKLIST;
  PutZ(LongInt(@NameZ2), 'NnMain');
  Frame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), LongInt(@NameZ2), Z(AppName), WS_CLIPCHILDREN,
                              0, 0, LongInt(@MainWnd));
  If Frame = 0 Then Dummy := DosExit(1, 1);
  GrpSb := WinCreateWindow(MainWnd, WC_SCROLLBAR, 0, WS_VISIBLE Or SBS_VERT, 0, 0, SbW, 100, MainWnd, HWND_TOP,
                           1, 0, 0);
  HdrSb := WinCreateWindow(MainWnd, WC_SCROLLBAR, 0, WS_VISIBLE Or SBS_VERT, 0, 0, SbW, 100, MainWnd, HWND_TOP,
                           2, 0, 0);
  ArtSb := WinCreateWindow(MainWnd, WC_SCROLLBAR, 0, WS_VISIBLE Or SBS_VERT, 0, 0, SbW, 100, MainWnd, HWND_TOP,
                           3, 0, 0);
  BuildMenuBar;
  Sw := WinQuerySysValue(HWND_DESKTOP, SV_CXSCREEN); Sh := WinQuerySysValue(HWND_DESKTOP, SV_CYSCREEN);
  Fw := MinI(Sw, 820); Fh := MinI(Sh, 600);
  If Sw > 640 Then Fh := MinI(Sh - 40, 600);
  Dummy := WinSetWindowPos(Frame, HWND_TOP, (Sw - Fw) Div 2, MaxI(0, (Sh - Fh) Div 2), Fw, Fh,
                           SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE);
  Layout;
  ShowHelp;
  SyncScroll;
  UpdateTitle;
  UpdateMenus;
  Dummy := WinStartTimer(Hab, MainWnd, 1, 1000);
  Dummy := WinSetFocus(HWND_DESKTOP, MainWnd);
  If OptAutoConn And (CfHost <> '') And (GCount > 0) Then
  Begin
    FirstReady := True;
    StartConnect;
  End
  Else Dummy := WinPostMsg(MainWnd, WM_COMMAND, CM_CONNECT, 0);
  While WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) <> 0 Do Dummy := WinDispatchMsg(Hab, LongInt(@Qmsg));
  If RcDirty Then RcSave;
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
