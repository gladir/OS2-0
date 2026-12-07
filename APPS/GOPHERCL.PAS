{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: GOPHERCL - Client Gopher d'OS2-Zero, navigateur de
  l'espace Gopher (menus, textes, recherches, telechargements),
  application de Presentation Manager du dossier Outils reseau.
}

Program GOPHERCL;

{$R-,S-,I-}

{ Compilation : OS2PC APPS\GOPHERCL.PAS GOPHERCL.EXE

  Bureau, dossier Outils reseau, Client Gopher.

  Protocole (Gopher : RFC 1436 ; adresses gopher:// : RFC 4266) :
  - une requete par connexion TCP (port 70 par defaut) : le client
    envoie le selecteur suivi de CR LF (pour une recherche, le
    selecteur, une tabulation et les mots cherches), le serveur repond
    puis ferme la connexion ;
  - un menu (type 1, et la reponse d'une recherche, type 7) est fait de
    lignes "Tnom<TAB>selecteur<TAB>hote<TAB>port" et se termine par un
    point seul ; T est le type de l'element : 0 texte, 1 menu,
    7 recherche, i information, 3 erreur, h page Web (URL:...),
    8 et T Telnet, 2 annuaire CSO, 9 et 5 binaires, g, I et p images,
    s son, d document, ; video, + miroir ;
  - un texte (type 0) se termine aussi par un point seul ; les lignes
    qui commencent par un point l'ont double (il est retire) ;
  - tout autre type est un fichier binaire recu jusqu'a la fermeture de
    la connexion et enregistre sur le disque.

  Fonctionnement :
  - toute la connexion vit dans une tache (DosCreateThread) : resolution
    du nom, connexion, envoi de la requete, puis recv jusqu'a la
    fermeture ; les octets passent a l'interface par une file protegee
    par un semaphore d'exclusion, et la tache previent la fenetre par
    WinPostMsg ; l'interface n'est donc jamais bloquee ;
  - le document s'affiche au fil de l'arrivee (analyse reprise a la
    minuterie), le texte UTF-8 ou Latin-1 est converti dans la page de
    codes 850 (detection automatique, ou choix dans Affichage) ;
  - le menu est dessine dans la fenetre : une icone par type d'element
    (dossier, feuille, loupe, globe, terminal, image, son, disquette),
    les liens en bleu marine, l'element choisi en barre de selection ;
    un clic ouvre le lien, Haut / Bas / Entree au clavier ; la barre
    d'etat montre l'adresse du lien sous le pointeur ;
  - barre d'adresse (gopher://hote:port/Tselecteur), Precedent,
    Suivant, Haut (menu parent), Accueil, Actualiser, Arreter ;
    historique de 64 pages (position de lecture gardee) ;
  - signets dans OS2.INI (menu Signets et page about:signets), page
    d'accueil reglable (gopher://gopher.floodgap.com/ au depart),
    recherche dans la page, copie de la page ou d'une adresse dans le
    presse-papiers, enregistrement de la page ou de la cible d'un lien ;
  - les liens h vers une adresse http(s) s'ouvrent dans le Navigateur
    Web d'OS2-Zero ; les fichiers telecharges vont par defaut dans
    C:\RESEAU\GOPHER\.

  API d'OS/2 utilisees :
  - PMWIN : WinCreateStdWindow, WinCreateWindow (WC_ENTRYFIELD,
    WC_BUTTON, WC_SCROLLBAR, WC_STATIC), WinCreateMenu, WinPopupMenu,
    MM_INSERTITEM / MM_DELETEITEM (menu Signets), MM_SETITEMATTR,
    WinStartTimer, WinPostMsg, WinMessageBox, presse-papiers (CF_TEXT) ;
  - PMGPI : GpiCreateLogColorTable (couleurs RVB), GpiBox, GpiLine,
    GpiCharStringAt (police 8 x 16) ;
  - DOSCALLS : DosCreateThread, DosCreateMutexSem..., DosAllocMem,
    DosOpen / DosWrite / DosClose (telechargements), DosCreateDir,
    DosQuerySysInfo, DosExecPgm (Navigateur Web) ;
  - TCPIP32 : sock_init, gethostbyname, inet_addr, socket, connect,
    send, recv, select, soclose ;
  - PMMERGE : PrfQueryProfileString / PrfWriteProfileString : reglages
    et signets dans OS2.INI (application PM_GopherClient). }

Const
  { messages de PM }
  WM_CREATE = $0001; WM_DESTROY = $0002; WM_SIZE = $0007; WM_SETFOCUS = $000F;
  WM_COMMAND = $0020; WM_PAINT = $0023; WM_TIMER = $0024; WM_CLOSE = $0029;
  WM_QUIT = $002A; WM_CONTROL = $0030; WM_VSCROLL = $0031;
  WM_ERASEBACKGROUND = $004F;
  WM_MOUSEMOVE = $0070; WM_BUTTON1DOWN = $0071; WM_BUTTON1UP = $0072;
  WM_BUTTON1DBLCLK = $0073; WM_BUTTON2DOWN = $0074; WM_BUTTON2UP = $0075;
  WM_CHAR = $007A; WM_USER = $1000;
  WM_GDATA = WM_USER + 1;              { donnees recues (tache reseau) }
  WM_GNET = WM_USER + 2;               { etat de la connexion }
  { fenetres }
  FCF_TITLEBAR = 1; FCF_SYSMENU = 2; FCF_SIZEBORDER = 8; FCF_MINBUTTON = $10;
  FCF_MAXBUTTON = $20; FCF_DLGBORDER = $100; FCF_TASKLIST = $800;
  HWND_DESKTOP = 1; HWND_TOP = 3;
  SWP_SIZE = 1; SWP_MOVE = 2; SWP_ZORDER = 4; SWP_SHOW = 8; SWP_HIDE = $10;
  SWP_ACTIVATE = $80;
  WS_VISIBLE = $80000000; WS_CLIPCHILDREN = $20000000; WS_GROUP = $00010000;
  WS_TABSTOP = $00020000;
  WC_BUTTON = $FFFF0003; WC_STATIC = $FFFF0005;
  WC_ENTRYFIELD = $FFFF0006; WC_SCROLLBAR = $FFFF0008;
  BS_PUSHBUTTON = 0; BS_AUTOCHECKBOX = 2; BS_DEFAULT = $0400;
  SS_TEXT = 1; DT_VCENTER = $0400;
  ES_AUTOSCROLL = 4; ES_MARGIN = 8;
  EN_SETFOCUS = 1;
  SBS_VERT = 1;
  EM_SETSEL = $0142; EM_SETTEXTLIMIT = $0143;
  BM_QUERYCHECK = $0124; BM_SETCHECK = $0125;
  SBM_SETSCROLLBAR = $01A0; SBM_SETPOS = $01A1; SBM_SETTHUMBSIZE = $01A6;
  SB_LINEUP = 1; SB_LINEDOWN = 2; SB_PAGEUP = 3; SB_PAGEDOWN = 4;
  SB_SLIDERTRACK = 5; SB_SLIDERPOSITION = 6;
  MIS_TEXT = 1; MIS_SEPARATOR = 4; MIS_SUBMENU = $10;
  MIA_CHECKED = $2000; MIA_DISABLED = $4000;
  MM_INSERTITEM = $0180; MM_DELETEITEM = $0181; MM_QUERYITEM = $0182; MM_SETITEMATTR = $0192;
  SV_CXSCREEN = 20; SV_CYSCREEN = 21;
  { boites de message }
  MB_OK = 0; MB_OKCANCEL = 1; MB_YESNO = 4;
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
  PVK_F1 = $20; PVK_F3 = $22; PVK_F5 = $24; PVK_F6 = $25;
  { couleurs (RVB) }
  ClrFace = $CCCCCC; ClrShadow = $808080; ClrHi = $FFFFFF; ClrDark = 0;
  ClrNavy = $000080; ClrWhite = $FFFFFF; ClrMaroon = $800000; ClrRed = $FF0000;
  ClrBlue = $0000FF; ClrGreen = $008000; ClrTeal = $008080; ClrOlive = $808000;
  ClrPurple = $800080; ClrGray = $808080; ClrYellow = $FFFF00; ClrFind = $FFFF80;
  { commandes des menus }
  CM_OPENURL = 100; CM_SAVEPAGE = 101; CM_SAVELINK = 102; CM_EXIT = 105;
  CM_COPYLINE = 120; CM_COPYALL = 121; CM_COPYURL = 122; CM_COPYLINK = 123;
  CM_FIND = 124; CM_FINDNEXT = 125;
  CM_TOOLBAR = 140; CM_SOURCE = 141; CM_CSAUTO = 143; CM_CSUTF8 = 144; CM_CSLATIN = 145;
  CM_RELOAD = 146; CM_STOP = 147;
  CM_BACK = 160; CM_FORWARD = 161; CM_UP = 162; CM_HOME = 163; CM_ROOT = 164;
  CM_HISTORY = 165;
  CM_BMADD = 180; CM_BMSHOW = 181; CM_BMDEL = 182;
  CM_BM0 = 190;                        { 190 a 209 : signets du menu }
  CM_PREFS = 210; CM_SETHOME = 211;
  CM_LOPEN = 230;                      { menu contextuel d'un lien }
  CM_HELPUSE = 300; CM_HELPKEYS = 301; CM_ABOUT = 302;
  { sous-menus de la barre }
  SM_FILE = 900; SM_EDIT = 901; SM_VIEW = 902; SM_GO = 903; SM_BM = 904;
  SM_OPT = 905; SM_HELP = 906;
  ID_URL = 10; ID_GO = 11; ID_SB = 12;
  IniApp = 'PM_GopherClient';
  AppName = 'Client Gopher';
  AppVer = 'OS2-Zero Client Gopher 1.0';
  DefHome = 'gopher://gopher.floodgap.com/';
  { tailles }
  DocMax = 4194304;                    { document recu (octets) }
  TxtMax = 4718592;                    { texte affiche (page 850) }
  MaxLn = 60000;                       { lignes du document }
  MaxRows = 120000;                    { rangees apres retour a la ligne }
  InSize = 262144;                     { file des octets recus }
  OutSize = 4096;                      { requete a envoyer }
  MaxHist = 64;                        { historique }
  MaxBm = 100;                         { signets }
  MenuBm = 20;                         { signets montres dans le menu }
  SbW = 16;
  ChW = 8; ChH = 16;                   { police 8 x 16 }

Type
  PByt = ^Byte;
  PLng = ^LongInt;
  TLngs = Array[0..MaxRows - 1] Of LongInt;
  PLngs = ^TLngs;
  TLoc = Record
    Host : String[79];                 { '' : page interne (about:) }
    Port : LongInt;
    Typ : Char;
    Sel : String[255];
    Qry : String[127];                 { mots cherches (type 7) }
    Title : String[79];
    Top, Cur : LongInt;                { position de lecture gardee }
  End;
  TBm = Record
    Title : String[79];
    Url : String[255];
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
  Frame, MainWnd, VSb, UrlEf, GoBtn : LongInt;

{ ==================================================================== }
{ Utilitaires (repris du Client Usenet)                                 }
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
{ Codage des caracteres : UTF-8 / Latin-1 -> page de codes 850          }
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


{ la police de PM suit la page 437 : les caracteres propres a la page 850
  (A grave, A circonflexe, E circonflexe majuscule, I, O, U accentues
  majuscules, etc.) y sont des traits de cadre ; on les remplace par la
  lettre sans accent pour que le texte reste lisible }
Function PmChar(C : LongInt) : LongInt;
Begin
  Case C Of
    $B5, $B6, $B7, $C7 : PmChar := 65;            { A }
    $C6 : PmChar := 97;                           { a tilde }
    $D2, $D3, $D4 : PmChar := 69;                 { E }
    $D5 : PmChar := 105;                          { i sans point }
    $D6, $D7, $D8, $DE : PmChar := 73;            { I }
    $E0, $E2, $E3, $E5, $9D : PmChar := 79;       { O }
    $E4, $9B : PmChar := 111;                     { o }
    $E9, $EA, $EB : PmChar := 85;                 { U }
    $EC : PmChar := 121;                          { y }
    $ED : PmChar := 89;                           { Y }
    $D0 : PmChar := 100;                          { eth }
    $D1 : PmChar := 68;                           { Eth }
    $E7, $E8 : PmChar := 112;                     { thorn }
    $9E : PmChar := 120;                          { multiplie }
    $A9 : PmChar := 82;                           { marque deposee }
    $B8 : PmChar := 99;                           { copyright }
    $BD : PmChar := 99;                           { cent }
    $BE : PmChar := 89;                           { yen }
    $CF : PmChar := 36;                           { symbole monetaire }
    $EE, $F0 : PmChar := 45;                      { macron, trait conditionnel }
    $EF : PmChar := 39;                           { accent aigu }
    $F2 : PmChar := 95;
    $F3 : PmChar := 51;
    $F4 : PmChar := 80;                           { pied de mouche }
    $F5 : PmChar := 83;                           { paragraphe }
    $F7 : PmChar := 44;                           { cedille }
    $F9 : PmChar := 34;                           { trema }
    $FB : PmChar := 49;
    $FC : PmChar := 51;
  Else
    PmChar := C;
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
    If C >= 128 Then C := PmChar(C);
    If C >= 0 Then
    Begin
      PByt(Dst + L)^ := C;
      Inc(L);
    End;
  End;
  DecodeCs := L;
End;


Function LowS(S : String) : String;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do
    If S[K] In ['A'..'Z'] Then S[K] := Chr(Ord(S[K]) + 32);
  LowS := S;
End;

{ texte de la page 850 -> UTF-8 (mots cherches envoyes au serveur) }
Function ToUtf8(S : String) : String;
Var K, U : LongInt; R : String;
Begin
  R := '';
  For K := 1 To Length(S) Do
  Begin
    If Ord(S[K]) < 128 Then R := R + S[K]
    Else
    Begin
      U := U850[Ord(S[K])];
      If U < $800 Then R := R + Chr($C0 Or (U Shr 6)) + Chr($80 Or (U And $3F))
      Else R := R + Chr($E0 Or (U Shr 12)) + Chr($80 Or ((U Shr 6) And $3F)) + Chr($80 Or (U And $3F));
    End;
  End;
  ToUtf8 := R;
End;

{ ==================================================================== }
{ Reglages (OS2.INI), signets et fichiers                               }
{ ==================================================================== }

Var
  OptToolbar, OptSource : Boolean;
  OptCs : LongInt;                     { 0 automatique, 1 UTF-8, 2 Latin-1 }
  CfHome, CfDlDir : String;
  CfTimeout : LongInt;                 { secondes sans donnees }
  AppDir : String;
  Bm : Array[0..MaxBm - 1] Of TBm;
  BmN : LongInt;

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

{ cree chaque niveau d'un chemin de repertoire (termine par \) }
Procedure MakeDirs(D : String);
Var K : LongInt;
Begin
  For K := 4 To Length(D) Do
    If D[K] = '\' Then Dummy := DosCreateDir(Z(Copy(D, 1, K - 1)), 0);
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

{ nom de fichier sans caracteres interdits }
Function SafeName(S : String) : String;
Var K : LongInt; R : String;
Begin
  R := '';
  For K := 1 To Length(S) Do
    If S[K] In ['A'..'Z', 'a'..'z', '0'..'9', '-', '_', '.'] Then R := R + S[K]
    Else If S[K] = ' ' Then R := R + '_';
  While (R <> '') And (R[1] = '.') Do Delete(R, 1, 1);
  If R = '' Then R := 'GOPHER.BIN';
  SafeName := Copy(R, 1, 60);
End;

Procedure LoadOptions;
Begin
  OptToolbar := IniBool('Toolbar', True);
  OptSource := False;
  OptCs := SInt(IniRead('Charset', '0'), 0);
  If (OptCs < 0) Or (OptCs > 2) Then OptCs := 0;
  CfHome := IniRead('Home', DefHome);
  CfTimeout := SInt(IniRead('Timeout', '30'), 30);
  If (CfTimeout < 5) Or (CfTimeout > 600) Then CfTimeout := 30;
  CfDlDir := IniRead('Downloads', AppDir + 'GOPHER\');
  If (CfDlDir <> '') And (CfDlDir[Length(CfDlDir)] <> '\') Then CfDlDir := CfDlDir + '\';
End;

Procedure SaveOptions;
Begin
  IniBoolW('Toolbar', OptToolbar);
  IniWrite('Charset', IStr(OptCs));
  IniWrite('Home', CfHome);
  IniWrite('Timeout', IStr(CfTimeout));
  IniWrite('Downloads', CfDlDir);
End;

Procedure BmSet(K : LongInt; T, U : String);
Begin
  Bm[K].Title := Copy(T, 1, 79);
  Bm[K].Url := U;
End;

Procedure LoadBookmarks;
Var K : LongInt;
Begin
  BmN := SInt(IniRead('BmCount', '-1'), -1);
  If BmN < 0 Then
  Begin
    { signets de depart : quelques serveurs Gopher connus }
    BmN := 5;
    BmSet(0, 'Floodgap (le grand carrefour de l''espace Gopher)', 'gopher://gopher.floodgap.com/');
    BmSet(1, 'Veronica-2 : recherche dans tout l''espace Gopher', 'gopher://gopher.floodgap.com/7/v2/vs');
    BmSet(2, 'Gopherpedia (l''encyclop'#130'die en Gopher)', 'gopher://gopherpedia.com/');
    BmSet(3, 'Quux.org', 'gopher://gopher.quux.org/');
    BmSet(4, 'SDF Public Access UNIX System', 'gopher://sdf.org/');
    Exit;
  End;
  If BmN > MaxBm Then BmN := MaxBm;
  For K := 0 To BmN - 1 Do
    BmSet(K, IniRead('BmT' + IStr(K), ''), IniRead('BmU' + IStr(K), ''));
End;

{ Old : nombre de signets enregistres avant (les cles en trop sont effacees) }
Procedure SaveBookmarks(Old : LongInt);
Var K : LongInt;
Begin
  IniWrite('BmCount', IStr(BmN));
  For K := 0 To BmN - 1 Do
  Begin
    IniWrite('BmT' + IStr(K), Bm[K].Title);
    IniWrite('BmU' + IStr(K), Bm[K].Url);
  End;
  For K := BmN To Old - 1 Do
  Begin
    IniWrite('BmT' + IStr(K), '');
    IniWrite('BmU' + IStr(K), '');
  End;
End;

{ ==================================================================== }
{ Tache reseau                                                          }
{ Une requete Gopher par connexion : resolution du nom, connexion,      }
{ envoi du selecteur, puis lecture jusqu'a ce que le serveur ferme.     }
{ Les octets passent a l'interface par une file protegee par un         }
{ semaphore d'exclusion ; la tache previent la fenetre par WinPostMsg.  }
{ ==================================================================== }

Var
  NetSem : LongInt;
  InQ, OutQ : LongInt;                 { files (memoire) }
  InLen, OutLen : LongInt;
  NetGen : LongInt;                    { numero de la requete }
  NetStop, NetAlive, NetReady, DataPosted : Boolean;
  NetHost : String;
  NetPort : LongInt;
  NetErr : String;
  NetRBuf, NetSBuf : LongInt;

Procedure Lock;
Begin
  Dummy := DosRequestMutexSem(NetSem, -1);
End;

Procedure Unlock;
Begin
  Dummy := DosReleaseMutexSem(NetSem);
End;

Function NetThread(P : LongInt) : LongInt;
Var Gen, S, R, N, K, IP, T0 : LongInt;
    A : Array[0..15] Of Byte; Hb : Array[0..299] Of Byte;
    Fs : Array[0..0] Of LongInt; Err : String;
Begin
  NetThread := 0;
  Gen := P;
  Err := '';
  S := -1;
  Dummy := WinPostMsg(MainWnd, WM_GNET, 1, Gen);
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
    Dummy := WinPostMsg(MainWnd, WM_GNET, 2, Gen);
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
  If (Err = '') And Not NetStop Then
  Begin
    { la requete : selecteur (et mots cherches) suivi de CR LF }
    Lock;
    N := OutLen;
    If N > 0 Then MoveB(OutQ, NetSBuf, N);
    OutLen := 0;
    Unlock;
    K := 0; R := 0;
    While (K < N) And (R >= 0) Do
    Begin
      R := send(S, NetSBuf + K, N - K, 0);
      If R > 0 Then K := K + R Else R := -1;
    End;
    If R < 0 Then Err := 'Erreur d''envoi : la connexion est rompue.';
  End;
  If (Err = '') And Not NetStop Then
  Begin
    Dummy := WinPostMsg(MainWnd, WM_GNET, 4, Gen);
    While Not NetStop Do
    Begin
      Fs[0] := S;
      R := select(LongInt(@Fs[0]), 1, 0, 0, 50);
      If R < 0 Then
      Begin
        Err := 'La connexion a '#130't'#130' interrompue.';
        Break;
      End;
      If R > 0 Then
      Begin
        N := recv(S, NetRBuf, 18000, 0);
        If N = 0 Then Break;           { fin normale : le serveur a ferme }
        If N < 0 Then
        Begin
          Err := 'La connexion a '#130't'#130' interrompue.';
          Break;
        End;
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
        If K = 0 Then Dummy := WinPostMsg(MainWnd, WM_GDATA, 0, Gen);
      End;
    End;
  End;
  If S <> -1 Then Dummy := soclose(S);
  NetErr := Err;
  NetAlive := False;
  Dummy := WinPostMsg(MainWnd, WM_GNET, 5, Gen);
End;

{ ==================================================================== }
{ Adresses gopher:// (RFC 4266)                                         }
{ gopher://hote[:port]/<type><selecteur>[%09<mots cherches>]            }
{ ==================================================================== }

Function HexV(C : Char) : LongInt;
Begin
  Case C Of
    '0'..'9' : HexV := Ord(C) - 48;
    'A'..'F' : HexV := Ord(C) - 55;
    'a'..'f' : HexV := Ord(C) - 87;
  Else
    HexV := -1;
  End;
End;

Function PctDec(S : String) : String;
Var K : LongInt; R : String;
Begin
  R := ''; K := 1;
  While K <= Length(S) Do
  Begin
    If (S[K] = '%') And (K + 2 <= Length(S)) And (HexV(S[K + 1]) >= 0) And (HexV(S[K + 2]) >= 0) Then
    Begin
      R := R + Chr(HexV(S[K + 1]) * 16 + HexV(S[K + 2]));
      K := K + 3;
    End
    Else
    Begin
      R := R + S[K];
      Inc(K);
    End;
  End;
  PctDec := R;
End;

Function PctEnc(S : String) : String;
Const Hx : String[16] = '0123456789ABCDEF';
Var K : LongInt; R : String;
Begin
  R := '';
  For K := 1 To Length(S) Do
    If (Ord(S[K]) <= 32) Or (Ord(S[K]) > 126) Or (S[K] In ['%', '#', '"', '<', '>']) Then
      R := R + '%' + Hx[1 + Ord(S[K]) Shr 4] + Hx[1 + Ord(S[K]) And 15]
    Else R := R + S[K];
  PctEnc := R;
End;

Procedure LocClear(Var L : TLoc);
Begin
  L.Host := ''; L.Port := 70; L.Typ := '1'; L.Sel := ''; L.Qry := ''; L.Title := '';
  L.Top := 0; L.Cur := -1;
End;

Function LocUrl(Var L : TLoc) : String;
Var S : String;
Begin
  If L.Host = '' Then
  Begin
    LocUrl := 'about:' + L.Sel;
    Exit;
  End;
  S := 'gopher://' + L.Host;
  If L.Port <> 70 Then S := S + ':' + IStr(L.Port);
  S := S + '/';
  If (L.Typ <> '1') Or (L.Sel <> '') Or (L.Qry <> '') Then S := S + L.Typ + PctEnc(L.Sel);
  If L.Qry <> '' Then S := S + '%09' + PctEnc(L.Qry);
  LocUrl := S;
End;

{ rend 0 adresse invalide, 1 adresse Gopher (ou about:), 2 adresse Web }
Function ParseUrl(S : String; Var L : TLoc) : LongInt;
Var K, E, P : LongInt; Lw, Hp, Path : String;
Begin
  ParseUrl := 0;
  LocClear(L);
  S := TrimS(S);
  If S = '' Then Exit;
  Lw := LowS(S);
  If Copy(Lw, 1, 6) = 'about:' Then
  Begin
    L.Sel := TrimS(Copy(Lw, 7, 255));
    ParseUrl := 1;
    Exit;
  End;
  If (Copy(Lw, 1, 7) = 'http://') Or (Copy(Lw, 1, 8) = 'https://') Then
  Begin
    ParseUrl := 2;
    Exit;
  End;
  If Copy(Lw, 1, 9) = 'gopher://' Then Delete(S, 1, 9)
  Else If Pos('://', S) > 0 Then Exit;
  K := Pos('/', S);
  If K = 0 Then
  Begin
    Hp := S; Path := '';
  End
  Else
  Begin
    Hp := Copy(S, 1, K - 1); Path := Copy(S, K + 1, 255);
  End;
  K := Pos(':', Hp);
  If K > 0 Then
  Begin
    Val(Copy(Hp, K + 1, 10), P, E);
    If (E <> 0) Or (P <= 0) Or (P > 65535) Then Exit;
    L.Port := P;
    Hp := Copy(Hp, 1, K - 1);
  End;
  If Hp = '' Then Exit;
  L.Host := LowS(Hp);
  If Path <> '' Then
  Begin
    L.Typ := Path[1];
    Path := Copy(Path, 2, 255);
    K := Pos('%09', Path);
    If K > 0 Then
    Begin
      L.Qry := PctDec(Copy(Path, K + 3, 255));
      Path := Copy(Path, 1, K - 1);
    End;
    L.Sel := PctDec(Path);
    K := Pos(#9, L.Sel);
    If K > 0 Then
    Begin
      L.Qry := Copy(L.Sel, K + 1, 127);
      L.Sel := Copy(L.Sel, 1, K - 1);
    End;
  End;
  ParseUrl := 1;
End;

{ ==================================================================== }
{ Document : lignes (menu ou texte) et rangees affichees                }
{ ==================================================================== }

Var
  DocMem, TxtMem, TmpMem : LongInt;
  DocLen, TxtLen : LongInt;
  DocMenu : Boolean;                   { menu (types 1 et 7, pages internes) }
  DocRaw : Boolean;                    { deja en page 850 (pages internes) }
  DocCs : LongInt;                     { 1 UTF-8, 2 Latin-1, 3 page 850 }
  DocCut : Boolean;                    { document tronque (trop gros) }
  LnTy, LnR, LnRL, LnD, LnDL : PLngs;
  LnN : LongInt;
  RwL, RwO, RwN : PLngs;
  RowN, VTop, SelR, HovR, FindR, WrapCols : LongInt;
  Loading : Boolean;
  Page : TLoc;                         { page affichee }

Function Utf8Valid(A, N : LongInt) : Boolean;
Var I, B, Need : LongInt; Ok, Hi : Boolean;
Begin
  Ok := True; Hi := False; I := 0;
  While (I < N) And Ok Do
  Begin
    B := PByt(A + I)^;
    If B < $80 Then Need := 0
    Else If (B And $E0) = $C0 Then Need := 1
    Else If (B And $F0) = $E0 Then Need := 2
    Else If (B And $F8) = $F0 Then Need := 3
    Else Ok := False;
    If B >= $80 Then Hi := True;
    Inc(I);
    While Ok And (Need > 0) Do
    Begin
      If I >= N Then Need := 0         { coupe en cours de reception }
      Else
      Begin
        If (PByt(A + I)^ And $C0) <> $80 Then Ok := False;
        Inc(I); Dec(Need);
      End;
    End;
  End;
  Utf8Valid := Ok Or Not Hi;
End;

{ une ligne (octets A, N) vers le texte affiche (page 850, tabulations
  developpees) ; rend la longueur ajoutee a TxtMem }
Function PutLine(A, N : LongInt) : LongInt;
Var M, K, C, Col : LongInt;
Begin
  If N > 4000 Then N := 4000;
  If N < 0 Then N := 0;
  If DocCs = 3 Then
  Begin
    MoveB(A, TmpMem, N);
    M := N;
  End
  Else M := DecodeCs(A, N, TmpMem, 4000, DocCs);
  Col := 0;
  For K := 0 To M - 1 Do
    If TxtLen + Col + 8 < TxtMax Then
    Begin
      C := PByt(TmpMem + K)^;
      If C = 9 Then
        Repeat
          PByt(TxtMem + TxtLen + Col)^ := 32;
          Inc(Col);
        Until (Col Mod 8) = 0
      Else
      Begin
        If C < 32 Then C := 32;
        PByt(TxtMem + TxtLen + Col)^ := C;
        Inc(Col);
      End;
    End;
  PutLine := Col;
End;

Function IsMenuView : Boolean;
Begin
  IsMenuView := DocMenu And Not OptSource;
End;

{ coupe les lignes du texte a la largeur de la fenetre (les menus ne
  sont pas coupes : une rangee par element) }
Procedure Wrap;
Var I, O, N, B, K, Cols, A : LongInt;
Begin
  RowN := 0;
  Cols := WrapCols;
  If Cols < 10 Then Cols := 10;
  For I := 0 To LnN - 1 Do
  Begin
    N := LnDL^[I];
    If IsMenuView Then
    Begin
      If RowN < MaxRows Then
      Begin
        RwL^[RowN] := I; RwO^[RowN] := 0; RwN^[RowN] := N;
        Inc(RowN);
      End;
    End
    Else
    Begin
      O := 0;
      A := TxtMem + LnD^[I];
      Repeat
        If RowN >= MaxRows Then Exit;
        If N - O <= Cols Then B := N - O
        Else
        Begin
          B := Cols;
          K := Cols;
          While (K > Cols Div 2) And (PByt(A + O + K)^ <> 32) Do Dec(K);
          If K > Cols Div 2 Then B := K + 1;
        End;
        RwL^[RowN] := I; RwO^[RowN] := O; RwN^[RowN] := B;
        Inc(RowN);
        O := O + B;
      Until O >= N;
    End;
  End;
End;

Procedure ParseDoc;
Var I, S, E, L, K, T, F, A, N : LongInt; Stop : Boolean;
Begin
  LnN := 0; TxtLen := 0;
  If DocRaw Then DocCs := 3
  Else If OptCs = 1 Then DocCs := 1
  Else If OptCs = 2 Then DocCs := 2
  Else If Utf8Valid(DocMem, DocLen) Then DocCs := 1
  Else DocCs := 2;
  I := 0; Stop := False;
  While (I < DocLen) And Not Stop Do
  Begin
    S := I;
    While (I < DocLen) And (PByt(DocMem + I)^ <> 10) Do Inc(I);
    If (I >= DocLen) And Loading Then Stop := True    { ligne pas encore complete }
    Else
    Begin
      E := I;
      If (E > S) And (PByt(DocMem + E - 1)^ = 13) Then Dec(E);
      Inc(I);
      L := E - S;
      If (L = 1) And (PByt(DocMem + S)^ = 46) And Not OptSource Then Stop := True
      Else If LnN >= MaxLn Then Stop := True
      Else
      Begin
        LnR^[LnN] := S; LnRL^[LnN] := L;
        If IsMenuView Then
        Begin
          F := -1;
          For K := S To E - 1 Do
            If (F < 0) And (PByt(DocMem + K)^ = 9) Then F := K;
          If F <= S Then
          Begin
            { ligne sans tabulation : simple information }
            T := Ord('i'); A := DocMem + S; N := L;
          End
          Else
          Begin
            T := PByt(DocMem + S)^; A := DocMem + S + 1; N := F - S - 1;
          End;
        End
        Else
        Begin
          T := 0;
          A := DocMem + S; N := L;
          If (Not OptSource) And (L >= 2) And (PByt(A)^ = 46) And (PByt(A + 1)^ = 46) Then
          Begin
            Inc(A); Dec(N);
          End;
        End;
        LnTy^[LnN] := T;
        LnD^[LnN] := TxtLen;
        K := PutLine(A, N);
        LnDL^[LnN] := K;
        TxtLen := TxtLen + K;
        Inc(LnN);
      End;
    End;
  End;
  Wrap;
End;

{ texte affiche d'une ligne (255 caracteres au plus) }
Function LineText(I : LongInt) : String;
Var S : String; K, A, N : LongInt;
Begin
  S := '';
  If (I >= 0) And (I < LnN) Then
  Begin
    A := TxtMem + LnD^[I];
    N := MinI(LnDL^[I], 255);
    For K := 0 To N - 1 Do S := S + Chr(PByt(A + K)^);
  End;
  LineText := S;
End;

Function RowText(R : LongInt) : String;
Var S : String; K, A, N : LongInt;
Begin
  S := '';
  If (R >= 0) And (R < RowN) Then
  Begin
    A := TxtMem + LnD^[RwL^[R]] + RwO^[R];
    N := MinI(RwN^[R], 255);
    For K := 0 To N - 1 Do S := S + Chr(PByt(A + K)^);
  End;
  RowText := S;
End;

{ champ Fld de la ligne de menu I (0 nom, 1 selecteur, 2 hote, 3 port) }
Function GetField(I, Fld : LongInt) : String;
Var K, E, F : LongInt; S : String;
Begin
  S := '';
  If (I >= 0) And (I < LnN) Then
  Begin
    F := 0;
    K := LnR^[I] + 1; E := LnR^[I] + LnRL^[I];
    While (K < E) And (F < Fld) Do
    Begin
      If PByt(DocMem + K)^ = 9 Then Inc(F);
      Inc(K);
    End;
    If F = Fld Then
      While (K < E) And (PByt(DocMem + K)^ <> 9) And (Length(S) < 255) Do
      Begin
        S := S + Chr(PByt(DocMem + K)^);
        Inc(K);
      End;
  End;
  GetField := S;
End;

Function LineType(I : LongInt) : Char;
Begin
  If (I >= 0) And (I < LnN) Then LineType := Chr(LnTy^[I]) Else LineType := #0;
End;

{ la ligne I d'un menu est-elle un lien ? }
Function IsLink(I : LongInt) : Boolean;
Var T : Char;
Begin
  T := LineType(I);
  IsLink := IsMenuView And (T <> #0) And (T <> 'i') And (T <> '3');
End;

Function RowLink(R : LongInt) : Boolean;
Begin
  RowLink := (R >= 0) And (R < RowN) And IsLink(RwL^[R]);
End;

Procedure LineLoc(I : LongInt; Var L : TLoc);
Begin
  LocClear(L);
  L.Typ := LineType(I);
  L.Sel := GetField(I, 1);
  L.Host := LowS(TrimS(GetField(I, 2)));
  L.Port := SInt(TrimS(GetField(I, 3)), 70);
  If (L.Port <= 0) Or (L.Port > 65535) Then L.Port := 70;
  L.Title := Copy(TrimS(LineText(I)), 1, 79);
End;

{ adresse d'un lien (URL:... des liens h vers le Web) }
Function LinkUrl(I : LongInt) : String;
Var L : TLoc;
Begin
  LineLoc(I, L);
  If (L.Typ = 'h') And (UpS(Copy(L.Sel, 1, 4)) = 'URL:') Then LinkUrl := Copy(L.Sel, 5, 255)
  Else LinkUrl := LocUrl(L);
End;


{ ==================================================================== }
{ Dessin : primitives (coordonnees vers le bas depuis le haut)          }
{ ==================================================================== }

Const
  StH = 20; AdH = 32;
  TbBtns = 15;
  { barre d'outils : commandes (0 : separateur) }
  TbCmd : Array[0..TbBtns - 1] Of LongInt = (
    CM_BACK, CM_FORWARD, CM_UP, 0, CM_STOP, CM_RELOAD, CM_HOME, 0, CM_BMADD, CM_BMSHOW, 0,
    CM_SAVEPAGE, CM_FIND, 0, CM_HELPUSE);

Var
  PaintH, CW, CH, TbH, PT, PB, CX1, CX2, VRows : LongInt;
  TbDown, TbHot : LongInt;
  Hint, Activity, FindStr : String;
  NetPhase : LongInt;                  { 0 libre, 1 resolution, 2 connexion, 4 reception }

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


{ disque plein (rayon R) centre en X, Y }
Procedure Disc(Hps, X, Y, R, C : LongInt);
Var D, W : LongInt;
Begin
  For D := -R To R Do
  Begin
    W := R;
    While (W > 0) And (W * W + D * D > R * R + R) Do Dec(W);
    Line(Hps, X - W, Y + D, X + W, Y + D, C);
  End;
End;

Function SizeStr(N : LongInt) : String;
Begin
  If N < 1024 Then SizeStr := IStr(N) + ' octets'
  Else If N < 1048576 Then SizeStr := IStr((N + 512) Div 1024) + ' Ko'
  Else SizeStr := IStr(N Div 1048576) + ',' + IStr(((N Mod 1048576) * 10) Div 1048576) + ' Mo';
End;

Function Secs(Ms : LongInt) : String;
Begin
  If Ms < 0 Then Ms := 0;
  Secs := IStr(Ms Div 1000) + ',' + IStr((Ms Mod 1000) Div 100) + ' s';
End;

{ ==================================================================== }
{ Icones des types d'elements (16 x 16)                                 }
{ ==================================================================== }

Procedure SheetS(Hps, X, Y : LongInt);
Begin
  Bar(Hps, X + 3, Y + 1, X + 14, Y + 16, ClrShadow);
  Bar(Hps, X + 4, Y + 2, X + 13, Y + 15, ClrWhite);
End;

Procedure TypeIcon(Hps : LongInt; T : Char; X, Y : LongInt);
Var K : LongInt;
Begin
  Case T Of
    '1', '+' :
      Begin
        { dossier }
        Bar(Hps, X + 1, Y + 3, X + 8, Y + 6, $806000);
        Bar(Hps, X + 1, Y + 5, X + 16, Y + 15, $806000);
        Bar(Hps, X + 2, Y + 4, X + 7, Y + 6, $F0C040);
        Bar(Hps, X + 2, Y + 6, X + 15, Y + 14, $F0C040);
        Line(Hps, X + 2, Y + 7, X + 14, Y + 7, $FFF0A0);
      End;
    '0', 'M', 'c', 'e' :
      Begin
        { feuille de texte }
        SheetS(Hps, X, Y);
        For K := 0 To 3 Do Line(Hps, X + 6, Y + 5 + K * 3, X + 11, Y + 5 + K * 3, ClrNavy);
      End;
    '7' :
      Begin
        { loupe }
        Disc(Hps, X + 6, Y + 6, 5, ClrDark);
        Disc(Hps, X + 6, Y + 6, 3, $C0E0FF);
        For K := 0 To 1 Do Line(Hps, X + 9 + K, Y + 10, X + 14 + K, Y + 15, $804000);
        Line(Hps, X + 9, Y + 11, X + 13, Y + 15, $804000);
      End;
    'h' :
      Begin
        { globe }
        Disc(Hps, X + 8, Y + 8, 7, ClrBlue);
        Bar(Hps, X + 4, Y + 4, X + 8, Y + 8, ClrGreen);
        Bar(Hps, X + 9, Y + 9, X + 13, Y + 13, ClrGreen);
        Bar(Hps, X + 5, Y + 11, X + 7, Y + 13, ClrGreen);
        Line(Hps, X + 1, Y + 8, X + 15, Y + 8, $80C0FF);
        Line(Hps, X + 8, Y + 1, X + 8, Y + 15, $80C0FF);
      End;
    '8', 'T' :
      Begin
        { terminal }
        Bar(Hps, X + 1, Y + 2, X + 16, Y + 13, ClrShadow);
        Bar(Hps, X + 2, Y + 3, X + 15, Y + 12, ClrDark);
        Line(Hps, X + 4, Y + 5, X + 6, Y + 7, $00FF00);
        Line(Hps, X + 6, Y + 7, X + 4, Y + 9, $00FF00);
        Line(Hps, X + 8, Y + 9, X + 11, Y + 9, $00FF00);
        Bar(Hps, X + 5, Y + 13, X + 12, Y + 15, ClrShadow);
      End;
    'g', 'I', 'p' :
      Begin
        { image : ciel, soleil et colline }
        Bar(Hps, X + 1, Y + 2, X + 16, Y + 15, ClrDark);
        Bar(Hps, X + 2, Y + 3, X + 15, Y + 14, $80C0FF);
        Disc(Hps, X + 11, Y + 6, 2, ClrYellow);
        For K := 0 To 4 Do Line(Hps, X + 2 + K, Y + 13 - K, X + 12 - K, Y + 13 - K, ClrGreen);
        Bar(Hps, X + 2, Y + 12, X + 15, Y + 14, ClrGreen);
      End;
    's', '<' :
      Begin
        { note de musique }
        Bar(Hps, X + 9, Y + 2, X + 11, Y + 12, ClrDark);
        Bar(Hps, X + 9, Y + 2, X + 15, Y + 4, ClrDark);
        Disc(Hps, X + 7, Y + 12, 3, ClrDark);
      End;
    ';' :
      Begin
        { pellicule (video) }
        Bar(Hps, X + 1, Y + 3, X + 16, Y + 14, ClrDark);
        For K := 0 To 3 Do
        Begin
          Bar(Hps, X + 2 + K * 4, Y + 4, X + 4 + K * 4, Y + 5, ClrWhite);
          Bar(Hps, X + 2 + K * 4, Y + 12, X + 4 + K * 4, Y + 13, ClrWhite);
        End;
        Bar(Hps, X + 3, Y + 6, X + 14, Y + 11, $C08040);
      End;
    '2' :
      Begin
        { annuaire (livre) }
        Bar(Hps, X + 2, Y + 1, X + 14, Y + 16, ClrTeal);
        Bar(Hps, X + 4, Y + 2, X + 13, Y + 15, $80E0E0);
        Line(Hps, X + 3, Y + 1, X + 3, Y + 15, ClrDark);
        For K := 0 To 2 Do Line(Hps, X + 6, Y + 5 + K * 3, X + 11, Y + 5 + K * 3, ClrDark);
      End;
    '3' :
      Begin
        { erreur }
        Disc(Hps, X + 8, Y + 8, 7, ClrRed);
        Bar(Hps, X + 4, Y + 7, X + 13, Y + 10, ClrWhite);
      End;
    '4', '5', '6', '9', 'd', 'P', 'r', 'X' :
      Begin
        { disquette (fichier binaire) }
        Bar(Hps, X + 1, Y + 1, X + 16, Y + 16, ClrNavy);
        Bar(Hps, X + 4, Y + 2, X + 13, Y + 8, ClrWhite);
        Line(Hps, X + 5, Y + 4, X + 11, Y + 4, ClrShadow);
        Line(Hps, X + 5, Y + 6, X + 11, Y + 6, ClrShadow);
        Bar(Hps, X + 5, Y + 11, X + 12, Y + 16, ClrFace);
        Bar(Hps, X + 9, Y + 12, X + 11, Y + 15, ClrNavy);
        If T = 'd' Then Bar(Hps, X + 13, Y + 2, X + 16, Y + 6, ClrRed);
      End;
  Else
    Begin
      { type inconnu : feuille et point d'interrogation }
      SheetS(Hps, X, Y);
      Txt(Hps, X + 5, Y, '?', ClrMaroon);
    End;
  End;
End;

{ ==================================================================== }
{ Icones de la barre d'outils (20 x 20)                                 }
{ ==================================================================== }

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
    CM_BACK, CM_FORWARD :
      Begin
        { grosse fleche verte }
        If Cmd = CM_BACK Then
        Begin
          Bar(Hps, X + 9, Y + 7, X + 18, Y + 13, C2);
          For K := 0 To 7 Do Line(Hps, X + 2 + K, Y + 10 - K, X + 2 + K, Y + 10 + K, C2);
        End
        Else
        Begin
          Bar(Hps, X + 2, Y + 7, X + 11, Y + 13, C2);
          For K := 0 To 7 Do Line(Hps, X + 18 - K, Y + 10 - K, X + 18 - K, Y + 10 + K, C2);
        End;
      End;
    CM_UP :
      Begin
        { dossier et fleche vers le haut }
        Bar(Hps, X + 1, Y + 8, X + 7, Y + 10, $806000);
        Bar(Hps, X + 1, Y + 10, X + 15, Y + 19, $806000);
        Bar(Hps, X + 2, Y + 11, X + 14, Y + 18, $F0C040);
        Bar(Hps, X + 15, Y + 6, X + 18, Y + 17, C1);
        For K := 0 To 4 Do Line(Hps, X + 16 - K, Y + 2 + K, X + 17 + K, Y + 2 + K, C1);
      End;
    CM_STOP :
      Begin
        Disc(Hps, X + 10, Y + 10, 8, C3);
        For K := 0 To 1 Do
        Begin
          Line(Hps, X + 6 + K, Y + 6, X + 13 + K, Y + 14, ClrWhite);
          Line(Hps, X + 6 + K, Y + 14, X + 13 + K, Y + 6, ClrWhite);
        End;
      End;
    CM_RELOAD :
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
    CM_HOME :
      Begin
        { maison }
        For K := 0 To 8 Do Line(Hps, X + 10 - K, Y + 2 + K, X + 10 + K, Y + 2 + K, C3);
        Bar(Hps, X + 4, Y + 10, X + 17, Y + 19, ClrDark);
        Bar(Hps, X + 5, Y + 11, X + 16, Y + 18, $FFF0C0);
        Bar(Hps, X + 9, Y + 13, X + 12, Y + 19, $806000);
      End;
    CM_BMADD, CM_BMSHOW :
      Begin
        { livre et ruban (signets) }
        Bar(Hps, X + 3, Y + 2, X + 16, Y + 19, C1);
        Bar(Hps, X + 5, Y + 3, X + 15, Y + 18, ClrWhite);
        Line(Hps, X + 4, Y + 2, X + 4, Y + 18, ClrDark);
        Bar(Hps, X + 10, Y + 1, X + 13, Y + 11, ClrRed);
        If Cmd = CM_BMADD Then
        Begin
          Bar(Hps, X + 13, Y + 13, X + 20, Y + 15, C2);
          Bar(Hps, X + 15, Y + 11, X + 18, Y + 18, C2);
        End
        Else
          For K := 0 To 2 Do Line(Hps, X + 6, Y + 13 + K * 2, X + 13, Y + 13 + K * 2, ClrShadow);
      End;
    CM_SAVEPAGE :
      Begin
        { disquette }
        Bar(Hps, X + 2, Y + 2, X + 18, Y + 18, C1);
        Bar(Hps, X + 5, Y + 3, X + 15, Y + 9, ClrWhite);
        Bar(Hps, X + 6, Y + 12, X + 14, Y + 18, ClrFace);
        Bar(Hps, X + 11, Y + 13, X + 13, Y + 17, C1);
      End;
    CM_FIND :
      Begin
        Disc(Hps, X + 8, Y + 8, 6, ClrDark);
        Disc(Hps, X + 8, Y + 8, 4, $C0E0FF);
        For K := 0 To 2 Do Line(Hps, X + 11 + K, Y + 13, X + 16 + K, Y + 18, $804000);
      End;
    CM_HELPUSE :
      Begin
        Bar(Hps, X + 3, Y + 1, X + 17, Y + 19, C1);
        Txt(Hps, X + 6, Y + 3, '?', ClrYellow);
        Txt(Hps, X + 7, Y + 3, '?', ClrYellow);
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

Function TbAt(X, Y : LongInt) : LongInt;
Var K, Bx : LongInt;
Begin
  TbAt := -1;
  If (TbH = 0) Or (Y < 3) Or (Y >= 27) Then Exit;
  For K := 0 To TbBtns - 1 Do
    If TbCmd[K] <> 0 Then
    Begin
      Bx := TbX(K);
      If (X >= Bx) And (X < Bx + 25) Then TbAt := K;
    End;
End;

Function TbTip(Cmd : LongInt) : String;
Begin
  Case Cmd Of
    CM_BACK : TbTip := 'Pr'#130'c'#130'dent (Alt+Gauche)';
    CM_FORWARD : TbTip := 'Suivant (Alt+Droite)';
    CM_UP : TbTip := 'Menu parent (Alt+Haut)';
    CM_STOP : TbTip := 'Arr'#136'ter le chargement (Echap)';
    CM_RELOAD : TbTip := 'Actualiser (F5)';
    CM_HOME : TbTip := 'Page d''accueil (Alt+D'#130'but)';
    CM_BMADD : TbTip := 'Ajouter la page aux signets (Ctrl+D)';
    CM_BMSHOW : TbTip := 'Afficher les signets (Ctrl+B)';
    CM_SAVEPAGE : TbTip := 'Enregistrer la page (Ctrl+S)';
    CM_FIND : TbTip := 'Rechercher dans la page (Ctrl+F)';
    CM_HELPUSE : TbTip := 'Aide (F1)';
  Else
    TbTip := '';
  End;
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
{ Disposition, defilement, dessin du document                           }
{ ==================================================================== }

Procedure Layout;
Var Rc : Array[0..3] Of LongInt;
Begin
  Rc[2] := 0; Rc[3] := 0;
  Dummy := WinQueryWindowRect(MainWnd, LongInt(@Rc));
  CW := Rc[2]; CH := Rc[3];
  If OptToolbar Then TbH := 30 Else TbH := 0;
  PT := TbH + AdH;
  PB := CH - StH;
  If PB < PT + 40 Then PB := PT + 40;
  CX1 := 2; CX2 := CW - SbW - 2;
  VRows := MaxI(1, (PB - PT - 4) Div ChH);
  WrapCols := MaxI(10, (CX2 - CX1 - 12) Div ChW);
  { controles (coordonnees de PM : origine en bas) }
  Dummy := WinSetWindowPos(UrlEf, HWND_TOP, 84, CH - TbH - 26, MaxI(60, CW - 84 - 86), 20,
                           SWP_MOVE Or SWP_SIZE Or SWP_SHOW);
  Dummy := WinSetWindowPos(GoBtn, HWND_TOP, CW - 80, CH - TbH - 28, 72, 24, SWP_MOVE Or SWP_SIZE Or SWP_SHOW);
  Dummy := WinSetWindowPos(VSb, HWND_TOP, CW - SbW - 2, CH - PB + 2, SbW, PB - PT - 4,
                           SWP_MOVE Or SWP_SIZE Or SWP_SHOW);
  If Not IsMenuView Then Wrap;
End;

Procedure InvRect(X1, Y1, X2, Y2 : LongInt);
Var Rc : Array[0..3] Of LongInt;
Begin
  If MainWnd = 0 Then Exit;
  { RECTL : gauche, bas, droite, haut (exclus) }
  Rc[0] := X1; Rc[1] := CH - Y2; Rc[2] := X2; Rc[3] := CH - Y1;
  Dummy := WinInvalidateRect(MainWnd, LongInt(@Rc), 0);
End;

Procedure InvalidateContent;
Begin
  InvRect(0, PT, CX2 + 1, PB);
End;

Procedure InvalidateStatus;
Begin
  InvRect(0, PB, CW, CH);
End;

Procedure InvalidateRow(R : LongInt);
Var Y : LongInt;
Begin
  If (R < VTop) Or (R >= VTop + VRows) Then Exit;
  Y := PT + 2 + (R - VTop) * ChH;
  InvRect(CX1, Y, CX2, Y + ChH);
End;

Procedure Invalidate;
Begin
  If MainWnd <> 0 Then Dummy := WinInvalidateRect(MainWnd, 0, 0);
End;

Procedure SyncScroll;
Var N : LongInt;
Begin
  If VSb = 0 Then Exit;
  N := MaxI(0, RowN - VRows);
  If VTop > N Then VTop := N;
  If VTop < 0 Then VTop := 0;
  Dummy := WinSendMsg(VSb, SBM_SETSCROLLBAR, VTop, Mk2(0, N));
  Dummy := WinSendMsg(VSb, SBM_SETTHUMBSIZE, Mk2(MinI(VRows, MaxI(1, RowN)), MaxI(1, RowN)), 0);
End;

Procedure ScrollTo(V : LongInt);
Begin
  If V > RowN - VRows Then V := RowN - VRows;
  If V < 0 Then V := 0;
  If V = VTop Then Exit;
  VTop := V;
  SyncScroll;
  InvalidateContent;
End;

Procedure EnsureVisible(R : LongInt);
Begin
  If R < 0 Then Exit;
  If R < VTop Then ScrollTo(R)
  Else If R >= VTop + VRows Then ScrollTo(R - VRows + 1);
End;

Function RowAt(Y : LongInt) : LongInt;
Var R : LongInt;
Begin
  RowAt := -1;
  If (Y < PT + 2) Or (Y >= PB - 2) Then Exit;
  R := VTop + (Y - PT - 2) Div ChH;
  If (R >= 0) And (R < RowN) And (R < VTop + VRows) Then RowAt := R;
End;

{ le point X est-il sur l'icone ou le texte du lien de la rangee R ? }
Function OnLink(R, X : LongInt) : Boolean;
Var N : LongInt;
Begin
  OnLink := False;
  If Not RowLink(R) Then Exit;
  N := MinI(RwN^[R], (CX2 - CX1 - 30) Div ChW);
  OnLink := (X >= CX1 + 2) And (X < CX1 + 26 + N * ChW + 4);
End;

Function LinkColor(T : Char) : LongInt;
Begin
  Case T Of
    'h' : LinkColor := ClrPurple;
    '8', 'T', '2' : LinkColor := ClrOlive;
    '7' : LinkColor := ClrTeal;
  Else
    LinkColor := ClrNavy;
  End;
End;

Procedure PaintRow(Hps, R, Y : LongInt);
Var I, X, W, C : LongInt; T : Char; S : String;
Begin
  If R = FindR Then Bar(Hps, CX1, Y, CX2, Y + ChH, ClrFind);
  S := RowText(R);
  If Not IsMenuView Then
  Begin
    Txt(Hps, CX1 + 6, Y, Fit(S, CX2 - CX1 - 8), ClrDark);
    Exit;
  End;
  I := RwL^[R];
  T := LineType(I);
  X := CX1 + 26;
  W := CX2 - X - 4;
  S := Fit(S, W);
  If T = 'i' Then Txt(Hps, X, Y, S, ClrDark)
  Else If T = '3' Then
  Begin
    TypeIcon(Hps, T, CX1 + 4, Y);
    Txt(Hps, X, Y, S, ClrMaroon);
  End
  Else
  Begin
    TypeIcon(Hps, T, CX1 + 4, Y);
    C := LinkColor(T);
    If R = SelR Then
    Begin
      Bar(Hps, X - 2, Y, X + Length(S) * ChW + 2, Y + ChH, ClrNavy);
      Txt(Hps, X, Y, S, ClrWhite);
      C := ClrWhite;
    End
    Else Txt(Hps, X, Y, S, C);
    If (R = HovR) And (S <> '') Then Line(Hps, X, Y + ChH - 2, X + Length(S) * ChW - 1, Y + ChH - 2, C);
  End;
End;

Procedure PaintContent(Hps : LongInt);
Var I, R, Y : LongInt;
Begin
  Bevel(Hps, 0, PT, CX2 + 2, PB, False);
  Bar(Hps, 1, PT + 1, CX2 + 1, PB - 1, ClrWhite);
  For I := 0 To VRows - 1 Do
  Begin
    R := VTop + I;
    If R < RowN Then
    Begin
      Y := PT + 2 + I * ChH;
      PaintRow(Hps, R, Y);
    End;
  End;
  If (RowN = 0) And Loading Then Txt(Hps, CX1 + 26, PT + 6, 'Chargement en cours...', ClrGray);
End;

Procedure PaintAddr(Hps : LongInt);
Begin
  Bar(Hps, 0, TbH, CW, PT, ClrFace);
  Txt(Hps, 8, TbH + 8, 'Adresse :', ClrDark);
  Line(Hps, 0, PT - 1, CW - 1, PT - 1, ClrShadow);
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
Var Y, X1, X2, N, K : LongInt; S : String;
Begin
  Y := CH - StH;
  Bar(Hps, 0, Y, CW, CH, ClrFace);
  Line(Hps, 0, Y, CW - 1, Y, ClrHi);
  X1 := CW * 54 Div 100; X2 := CW * 72 Div 100;
  S := Hint;
  If S = '' Then
    Case NetPhase Of
      1 : S := 'R'#130'solution de ' + NetHost + '...';
      2 : S := 'Connexion '#133' ' + NetHost + ' (port ' + IStr(NetPort) + ')...';
      4 : S := 'R'#130'ception de ' + NetHost + '...';
    Else
      If Page.Host <> '' Then S := Page.Host Else S := 'Page interne';
    End;
  Panel(Hps, 2, X1, S, ClrDark);
  S := '';
  If IsMenuView Then
  Begin
    N := 0;
    For K := 0 To LnN - 1 Do If IsLink(K) Then Inc(N);
    S := IStr(N) + ' liens';
  End
  Else If LnN > 0 Then S := IStr(LnN) + ' lignes';
  Panel(Hps, X1, X2, S, ClrDark);
  Panel(Hps, X2, CW - 2, Activity, ClrNavy);
End;

Procedure PaintAll(H : LongInt);
Var Hps, Top, Bot : LongInt; Rc : Array[0..3] Of LongInt;
Begin
  Rc[0] := 0; Rc[1] := 0; Rc[2] := CW; Rc[3] := CH;
  Hps := WinBeginPaint(H, 0, LongInt(@Rc));
  If Hps = 0 Then Exit;
  PaintH := CH;
  Dummy := GpiCreateLogColorTable(Hps, 0, 3, 0, 0, 0);
  Top := CH - Rc[3]; Bot := CH - Rc[1];
  If (Top < TbH) And OptToolbar Then PaintToolbar(Hps);
  If (Top < PT) And (Bot > TbH) Then PaintAddr(Hps);
  If (Bot > PT) And (Top < PB) Then PaintContent(Hps);
  If Bot > PB Then
  Begin
    Bar(Hps, CX2 + 2, PT, CW, PB, ClrFace);
    PaintStatus(Hps);
  End;
  Dummy := WinEndPaint(Hps);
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
  MItem(CM_OPENURL, '~Ouvrir une adresse...'#9'Ctrl+L');
  MSep;
  MItem(CM_SAVEPAGE, '~Enregistrer la page sous...'#9'Ctrl+S');
  MItem(CM_SAVELINK, 'Enregistrer la ~cible du lien...');
  MSep;
  MItem(CM_EXIT, '~Quitter'#9'F3');
  MSubEnd;
  MSubBegin(SM_EDIT, '~'#144'dition');
  MItem(CM_COPYLINE, '~Copier la ligne'#9'Ctrl+C');
  MItem(CM_COPYALL, 'Copier ~tout le texte');
  MItem(CM_COPYURL, 'Copier l''~adresse de la page');
  MItem(CM_COPYLINK, 'Copier l''adresse du ~lien');
  MSep;
  MItem(CM_FIND, '~Rechercher...'#9'Ctrl+F');
  MItem(CM_FINDNEXT, 'Rechercher le ~suivant'#9'Ctrl+G');
  MSubEnd;
  MSubBegin(SM_VIEW, '~Affichage');
  MItem(CM_TOOLBAR, '~Barre d''outils');
  MItem(CM_SOURCE, '~Source du menu');
  MSep;
  MItem(CM_CSAUTO, 'Codage ~automatique');
  MItem(CM_CSUTF8, 'Codage ~UTF-8');
  MItem(CM_CSLATIN, 'Codage ~Latin-1 (ISO-8859-1)');
  MSep;
  MItem(CM_RELOAD, 'A~ctualiser'#9'F5');
  MItem(CM_STOP, 'A~rr'#136'ter'#9'Echap');
  MSubEnd;
  MSubBegin(SM_GO, 'A~ller');
  MItem(CM_BACK, '~Pr'#130'c'#130'dent'#9'Alt+Gauche');
  MItem(CM_FORWARD, '~Suivant'#9'Alt+Droite');
  MItem(CM_UP, '~Menu parent'#9'Alt+Haut');
  MItem(CM_ROOT, '~Racine du serveur');
  MItem(CM_HOME, 'Page d''~accueil'#9'Alt+D'#130'but');
  MSep;
  MItem(CM_HISTORY, '~Historique'#9'Ctrl+H');
  MSubEnd;
  MSubBegin(SM_BM, '~Signets');
  MItem(CM_BMADD, '~Ajouter la page aux signets'#9'Ctrl+D');
  MItem(CM_BMSHOW, 'A~fficher les signets'#9'Ctrl+B');
  MSep;
  MSubEnd;
  MSubBegin(SM_OPT, '~Options');
  MItem(CM_PREFS, '~Pr'#130'f'#130'rences...');
  MItem(CM_SETHOME, '~Utiliser cette page comme accueil');
  MSubEnd;
  MSubBegin(SM_HELP, 'Ai~de');
  MItem(CM_HELPUSE, '~Utilisation'#9'F1');
  MItem(CM_HELPKEYS, '~Touches du clavier');
  MSep;
  MItem(CM_ABOUT, '~A propos du Client Gopher');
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

{ menu Signets : les premiers signets apres le separateur }
Procedure RebuildBmMenu;
Var K, H : LongInt; It : Array[0..3] Of LongInt; S : String;
Begin
  H := SubH[4];
  If H = 0 Then Exit;
  For K := 0 To MenuBm - 1 Do Dummy := WinSendMsg(H, MM_DELETEITEM, Mk2(CM_BM0 + K, 0), 0);
  For K := 0 To MinI(BmN, MenuBm) - 1 Do
  Begin
    It[0] := $FFFF Or (MIS_TEXT Shl 16);
    It[1] := (CM_BM0 + K) Shl 16;
    It[2] := 0; It[3] := 0;
    S := Bm[K].Title;
    If S = '' Then S := Bm[K].Url;
    If K < 9 Then S := '~' + IStr(K + 1) + ' ' + S Else S := '   ' + S;
    Dummy := WinSendMsg(H, MM_INSERTITEM, LongInt(@It[0]), Z(Copy(S, 1, 60)));
  End;
End;

Var
  HN, HI : LongInt;                    { historique : nombre, page courante }
  Hist : Array[0..MaxHist - 1] Of TLoc;

Function CanUp : Boolean;
Begin
  CanUp := (Page.Host <> '') And ((Page.Sel <> '') Or (Page.Typ <> '1') Or (Page.Qry <> ''));
End;

Function TbEnabled(Cmd : LongInt) : Boolean;
Begin
  Case Cmd Of
    CM_BACK : TbEnabled := HI > 0;
    CM_FORWARD : TbEnabled := HI < HN - 1;
    CM_UP : TbEnabled := CanUp;
    CM_STOP : TbEnabled := Loading;
    CM_SAVEPAGE : TbEnabled := DocLen > 0;
    CM_FIND : TbEnabled := RowN > 0;
  Else
    TbEnabled := True;
  End;
End;

Procedure UpdateMenus;
Begin
  If MenuBar = 0 Then Exit;
  MEnable(CM_SAVEPAGE, DocLen > 0);
  MEnable(CM_SAVELINK, RowLink(SelR));
  MEnable(CM_COPYLINE, RowN > 0);
  MEnable(CM_COPYALL, RowN > 0);
  MEnable(CM_COPYLINK, RowLink(SelR));
  MEnable(CM_FIND, RowN > 0);
  MEnable(CM_FINDNEXT, (RowN > 0) And (FindStr <> ''));
  MEnable(CM_SOURCE, DocMenu And Not DocRaw);
  MEnable(CM_STOP, Loading);
  MEnable(CM_BACK, HI > 0);
  MEnable(CM_FORWARD, HI < HN - 1);
  MEnable(CM_UP, CanUp);
  MEnable(CM_ROOT, Page.Host <> '');
  MEnable(CM_SETHOME, Page.Host <> '');
  MCheck(CM_TOOLBAR, OptToolbar);
  MCheck(CM_SOURCE, OptSource);
  MCheck(CM_CSAUTO, OptCs = 0);
  MCheck(CM_CSUTF8, OptCs = 1);
  MCheck(CM_CSLATIN, OptCs = 2);
  If OptToolbar Then InvRect(0, 0, CW, TbH);
End;

Procedure UpdateTitle;
Var S : String;
Begin
  If Frame = 0 Then Exit;
  S := Page.Title;
  If S = '' Then S := LocUrl(Page);
  Dummy := WinSetWindowText(Frame, Z(Copy(AppName + ' - ' + S, 1, 120)));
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
  DK_INPUT = 1; DK_PREFS = 2;

Var
  DlgFrm, DlgWnd, DlgKind, DlgRes, DlgW, DlgH : LongInt;
  DlgDone : Boolean;
  DCtl : Array[0..15] Of LongInt;
  DVal : Array[0..15] Of String;
  DChk : Array[0..15] Of Boolean;
  DIsEdit, DIsChk : Array[0..15] Of Boolean;
  ModalDepth : LongInt;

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
  For K := 0 To 15 Do
  Begin
    DCtl[K] := 0; DVal[K] := ''; DChk[K] := False;
    DIsEdit[K] := False; DIsChk[K] := False;
  End;
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_DLGBORDER;
  DlgWnd := 0;
  PutZ(LongInt(@NameZ2), 'GphDlg');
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

Procedure DEdit(Ix : LongInt; T : String; X, Y, W : LongInt);
Begin
  DCtl[Ix] := DMake(WC_ENTRYFIELD, '', ES_AUTOSCROLL Or ES_MARGIN Or WS_TABSTOP, X, Y, W, 22, 100 + Ix);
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

Procedure DlgCollect;
Var K : LongInt;
Begin
  For K := 0 To 15 Do
    If DCtl[K] <> 0 Then
    Begin
      If DIsEdit[K] Then DVal[K] := CtlText(DCtl[K])
      Else If DIsChk[K] Then DChk[K] := WinSendMsg(DCtl[K], BM_QUERYCHECK, 0, 0) <> 0;
    End;
End;

Procedure ModalLoop;
Var Q : Boolean;
Begin
  Inc(ModalDepth);
  Dummy := WinEnableWindow(Frame, 0);
  Q := False;
  If DCtl[0] <> 0 Then
  Begin
    Dummy := WinSetFocus(HWND_DESKTOP, DCtl[0]);
    If DIsEdit[0] Then Dummy := WinSendMsg(DCtl[0], EM_SETSEL, Mk2(0, 255), 0);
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
    WM_CHAR :
      Begin
        Fl := Lo16(Mp1); Vk := Hi16(Mp2);
        DlgProc := 1;
        If ((Fl And KC_KEYUP) <> 0) Or ((Fl And KC_VIRTUALKEY) = 0) Then
          DlgProc := WinDefWindowProc(H, Msg, Mp1, Mp2)
        Else If (Vk = PVK_NEWLINE) Or (Vk = PVK_ENTER) Then Dummy := WinPostMsg(H, WM_COMMAND, 1, 0)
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
Function InputBox(Title, Prompt : String; Var S : String) : Boolean;
Begin
  InputBox := False;
  If Not DlgCreate(DK_INPUT, Title, 460, 124) Then Exit;
  DLabel(Prompt, 12, 10, 436);
  DEdit(0, S, 12, 38, 436);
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

{ ==================================================================== }
{ Presse-papiers                                                        }
{ ==================================================================== }

Procedure ClipSet(A, N : LongInt);
Var M : LongInt;
Begin
  M := NewMem(N + 16);
  If M = 0 Then Exit;
  If N > 0 Then MoveB(A, M, N);
  PByt(M + N)^ := 0;
  If WinOpenClipbrd(Hab) <> 0 Then
  Begin
    Dummy := WinEmptyClipbrd(Hab);
    Dummy := WinSetClipbrdData(Hab, M, 1, $400);
    Dummy := WinCloseClipbrd(Hab);
  End;
End;

Procedure ClipStr(S : String);
Begin
  If S = '' Then ClipSet(LongInt(@S[1]), 0) Else ClipSet(LongInt(@S[1]), Length(S));
End;

{ tout le texte affiche (page 850), une ligne par ligne du document }
Procedure ClipAll;
Var M, P, I : LongInt;
Begin
  M := NewMem(TxtLen + LnN * 2 + 16);
  If M = 0 Then Exit;
  P := 0;
  For I := 0 To LnN - 1 Do
  Begin
    MoveB(TxtMem + LnD^[I], M + P, LnDL^[I]);
    P := P + LnDL^[I];
    PByt(M + P)^ := 13; PByt(M + P + 1)^ := 10;
    P := P + 2;
  End;
  ClipSet(M, P);
  Dummy := DosFreeMem(M);
End;

{ ==================================================================== }
{ Chargement : requetes, telechargements, pages internes                }
{ ==================================================================== }

Var
  LoadMode : LongInt;                  { 0 page, 1 telechargement }
  LoadT0, LastData, LastParse, LoadBytes : LongInt;
  DocDirty : Boolean;
  DlH : LongInt;
  DlPath : String;
  DlErr : Boolean;
  RestTop, RestSel : LongInt;

Procedure SetDocEmpty;
Begin
  DocLen := 0; TxtLen := 0; LnN := 0; RowN := 0;
  VTop := 0; SelR := -1; HovR := -1; FindR := -1;
  DocCut := False; DocDirty := False;
End;

{ attend la fin de la tache reseau (2 s au plus) }
Procedure WaitNet;
Var T : LongInt;
Begin
  NetStop := True;
  T := 0;
  While NetAlive And (T < 100) Do
  Begin
    Dummy := DosSleep(20);
    Inc(T);
  End;
End;

{ arrete sans bruit la requete en cours (nouvelle page) }
Procedure AbortLoad;
Begin
  If Not Loading Then Exit;
  WaitNet;
  Inc(NetGen);
  If (LoadMode = 1) And (DlH <> 0) Then
  Begin
    Dummy := DosClose(DlH);
    DlH := 0;
  End;
  Loading := False;
  NetPhase := 0;
End;

Function StartFetch(Var L : TLoc; Mode : LongInt) : Boolean;
Var Tid : LongInt; S : String;
Begin
  StartFetch := False;
  NetHost := L.Host; NetPort := L.Port;
  S := L.Sel;
  If L.Qry <> '' Then S := S + #9 + ToUtf8(L.Qry);
  S := Copy(S, 1, 253) + #13#10;
  Lock;
  InLen := 0;
  MoveB(LongInt(@S[1]), OutQ, Length(S));
  OutLen := Length(S);
  DataPosted := False;
  Unlock;
  NetStop := False;
  Inc(NetGen);
  NetAlive := True;
  NetPhase := 1;
  Loading := True; LoadMode := Mode;
  LoadT0 := MsCount; LastData := MsCount; LastParse := MsCount; LoadBytes := 0;
  NetErr := '';
  Tid := 0;
  If DosCreateThread(LongInt(@Tid), LongInt(@NetThread), NetGen, 0, 65536) <> 0 Then
  Begin
    NetAlive := False; Loading := False; NetPhase := 0;
    Exit;
  End;
  StartFetch := True;
End;

{ octets recus : vers le document ou vers le fichier telecharge }
Procedure ProcessInput;
Var N, M, W : LongInt;
Begin
  Lock;
  N := InLen;
  If N > 0 Then
  Begin
    If LoadMode = 1 Then
    Begin
      W := 0;
      If DlH <> 0 Then
      Begin
        Dummy := DosWrite(DlH, InQ, N, LongInt(@W));
        If W <> N Then DlErr := True;
      End;
    End
    Else
    Begin
      M := N;
      If DocLen + M > DocMax Then
      Begin
        M := DocMax - DocLen;
        DocCut := True;
        NetStop := True;
      End;
      If M > 0 Then MoveB(InQ, DocMem + DocLen, M);
      DocLen := DocLen + M;
      DocDirty := True;
    End;
    LoadBytes := LoadBytes + N;
    LastData := MsCount;
    InLen := 0;
  End;
  DataPosted := False;
  Unlock;
End;

{ ---- pages internes et page d'erreur (menus Gopher en page 850) ---- }

Procedure AddRaw(S : String);
Begin
  S := S + #13#10;
  If DocLen + Length(S) > DocMax Then Exit;
  MoveB(LongInt(@S[1]), DocMem + DocLen, Length(S));
  DocLen := DocLen + Length(S);
End;

Procedure AddInfo(S : String);
Begin
  AddRaw('i' + S + #9'-'#9'(null)'#9'0');
End;

Procedure AddLink(T : Char; Disp, Sel, Host : String; Port : LongInt);
Begin
  AddRaw(T + Disp + #9 + Sel + #9 + Host + #9 + IStr(Port));
End;

Procedure AddUrlLink(Disp, Url, Extra : String);
Var L : TLoc;
Begin
  If ParseUrl(Url, L) <> 1 Then Exit;
  If Extra <> '' Then AddRaw(L.Typ + Disp + #9 + L.Sel + #9 + L.Host + #9 + IStr(L.Port) + #9 + Extra)
  Else AddLink(L.Typ, Disp, L.Sel, L.Host, L.Port);
End;

Procedure DocDone;
Begin
  ParseDoc;
  If RestTop > 0 Then VTop := RestTop;
  If (RestSel >= 0) And (RestSel < RowN) Then SelR := RestSel;
  RestTop := 0; RestSel := -1;
  SyncScroll;
End;

Procedure ErrorPage(Err : String);
Begin
  SetDocEmpty;
  DocMenu := True; DocRaw := True;
  AddRaw('3' + Copy(Err, 1, 200) + #9'-'#9'(erreur)'#9'0');
  AddInfo('');
  AddInfo('Adresse : ' + Copy(LocUrl(Page), 1, 200));
  AddInfo('');
  AddInfo('V'#130'rifiez l''adresse et la connexion au r'#130'seau, puis choisissez');
  AddInfo('Actualiser (F5) pour r'#130'essayer.');
  AddInfo('');
  AddUrlLink('Page d''accueil', CfHome, '');
  AddLink('1', 'Signets', 'signets', '', 0);
  AddLink('1', 'Aide du Client Gopher', 'aide', '', 0);
  DocDone;
End;

Procedure BuildInternal(Name : String);
Var K : LongInt; S : String;
Begin
  SetDocEmpty;
  DocMenu := True; DocRaw := True;
  If Name = 'signets' Then
  Begin
    Page.Title := 'Signets';
    AddInfo('Signets du Client Gopher');
    AddInfo('========================');
    AddInfo('');
    AddInfo('Ctrl+D ajoute la page affich'#130'e ; le bouton 2 de la souris sur un');
    AddInfo('signet permet de le supprimer.');
    AddInfo('');
    For K := 0 To BmN - 1 Do
    Begin
      S := Bm[K].Title;
      If S = '' Then S := Bm[K].Url;
      AddUrlLink(S, Bm[K].Url, IStr(K));
    End;
    If BmN = 0 Then AddInfo('(aucun signet)');
  End
  Else If Name = 'historique' Then
  Begin
    Page.Title := 'Historique';
    AddInfo('Historique de la session (la plus r'#130'cente en haut)');
    AddInfo('');
    For K := HN - 1 DownTo 0 Do
      If Hist[K].Host <> '' Then
      Begin
        S := Hist[K].Title;
        If S = '' Then S := LocUrl(Hist[K]);
        AddLink(Hist[K].Typ, S, Hist[K].Sel, Hist[K].Host, Hist[K].Port);
      End;
  End
  Else If Name = 'touches' Then
  Begin
    Page.Title := 'Touches du clavier';
    AddInfo('Touches du clavier');
    AddInfo('==================');
    AddInfo('');
    AddInfo('  Haut / Bas          lien pr'#130'c'#130'dent / suivant (texte : d'#130'filer)');
    AddInfo('  Entr'#130'e              ouvrir le lien choisi');
    AddInfo('  Pg.Pr'#130'c / Pg.Suiv    page pr'#130'c'#130'dente / suivante');
    AddInfo('  D'#130'but / Fin         haut / bas du document');
    AddInfo('  Alt+Gauche          page pr'#130'c'#130'dente (aussi Retour arri'#138're)');
    AddInfo('  Alt+Droite          page suivante');
    AddInfo('  Alt+Haut            menu parent');
    AddInfo('  Alt+D'#130'but           page d''accueil');
    AddInfo('  Ctrl+L ou F6        aller '#133' la barre d''adresse');
    AddInfo('  F5 / Echap          actualiser / arr'#136'ter');
    AddInfo('  Ctrl+F / Ctrl+G     rechercher / suivant');
    AddInfo('  Ctrl+D / Ctrl+B     ajouter un signet / afficher les signets');
    AddInfo('  Ctrl+H              historique');
    AddInfo('  Ctrl+S              enregistrer la page');
    AddInfo('  Ctrl+C              copier la ligne choisie');
    AddInfo('  F1 / F3             aide / quitter');
    AddInfo('');
    AddLink('1', 'Retour '#133' l''aide', 'aide', '', 0);
  End
  Else If Name = 'aide' Then
  Begin
    Page.Title := 'Aide';
    AddInfo('Client Gopher d''OS2-Zero');
    AddInfo('========================');
    AddInfo('');
    AddInfo('Gopher (RFC 1436, 1991) est un protocole d''information plus ancien');
    AddInfo('que le Web : des menus de liens, des textes et des recherches, servis');
    AddInfo('en clair sur le port 70. Des centaines de serveurs vivent encore.');
    AddInfo('');
    AddInfo('Utilisation :');
    AddInfo(' - tapez une adresse (gopher://hote/ ou seulement hote) et Entr'#130'e ;');
    AddInfo(' - un clic ouvre un lien ; au clavier : Haut, Bas et Entr'#130'e ;');
    AddInfo(' - l''ic'#147'ne de chaque ligne en donne le type : dossier (menu),');
    AddInfo('   feuille (texte), loupe (recherche), globe (page Web), terminal');
    AddInfo('   (Telnet), image, note (son), disquette (fichier '#133' enregistrer) ;');
    AddInfo(' - les fichiers vont par d'#130'faut dans ' + CfDlDir + ' ;');
    AddInfo(' - le bouton 2 de la souris ouvre le menu d''un lien ;');
    AddInfo(' - les pages Web (liens h, URL:) s''ouvrent dans le Navigateur Web.');
    AddInfo('');
    AddLink('1', 'Touches du clavier', 'touches', '', 0);
    AddLink('1', 'Signets', 'signets', '', 0);
    AddLink('1', 'Historique', 'historique', '', 0);
    AddInfo('');
    AddInfo('Pour commencer :');
    AddLink('1', 'Floodgap (le grand carrefour de l''espace Gopher)', '', 'gopher.floodgap.com', 70);
    AddLink('7', 'Veronica-2 : recherche dans tout l''espace Gopher', '/v2/vs', 'gopher.floodgap.com', 70);
  End
  Else If Name = 'blank' Then Page.Title := ''
  Else
  Begin
    ErrorPage('Page interne inconnue : about:' + Name);
    Exit;
  End;
  DocDone;
  Activity := '';
End;

Procedure SetUrlText;
Begin
  SetText(UrlEf, Copy(LocUrl(Page), 1, 250));
End;

Procedure Refresh;
Begin
  SyncScroll;
  UpdateTitle;
  UpdateMenus;
  Invalidate;
End;

{ charge la page Hist[HI] }
Procedure LoadPage;
Begin
  AbortLoad;
  Page := Hist[HI];
  RestTop := Page.Top; RestSel := Page.Cur;
  SetDocEmpty;
  OptSource := False;
  Hint := '';
  If Page.Host = '' Then BuildInternal(Page.Sel)
  Else
  Begin
    DocMenu := Page.Typ In ['1', '7', '+'];
    DocRaw := False;
    Activity := 'Chargement...';
    If Not StartFetch(Page, 0) Then ErrorPage('Impossible de cr'#130'er la t'#131'che r'#130'seau.');
  End;
  SetUrlText;
  Refresh;
End;

Procedure SaveViewPos;
Begin
  If (HI >= 0) And (HI < HN) Then
  Begin
    Hist[HI].Top := VTop;
    Hist[HI].Cur := SelR;
  End;
End;

Function IsBinaryType(T : Char) : Boolean;
Begin
  IsBinaryType := T In ['4', '5', '6', '9', 'g', 'I', 'p', 's', 'd', ';', 'P', '<', 'r', 'X'];
End;

Procedure Download(L : TLoc); Forward;

Procedure Navigate(L : TLoc);
Var K : LongInt; Q : String;
Begin
  If (L.Host <> '') And IsBinaryType(L.Typ) Then
  Begin
    Download(L);
    Exit;
  End;
  If (L.Host <> '') And (L.Typ = '7') And (L.Qry = '') Then
  Begin
    Q := '';
    If Not InputBox('Recherche', Copy('Mots '#133' chercher : ' + L.Title, 1, 54), Q) Then Exit;
    Q := TrimS(Q);
    If Q = '' Then Exit;
    L.Qry := Copy(Q, 1, 127);
    If L.Title <> '' Then L.Title := Copy(L.Title + ' : ' + Q, 1, 79);
  End;
  SaveViewPos;
  If HI < HN - 1 Then HN := HI + 1;   { la suite de l'historique est oubliee }
  If HN >= MaxHist Then
  Begin
    For K := 1 To HN - 1 Do Hist[K - 1] := Hist[K];
    Dec(HN);
    Dec(HI);
  End;
  L.Top := 0; L.Cur := -1;
  Hist[HN] := L;
  HI := HN;
  Inc(HN);
  LoadPage;
End;

Procedure OpenWeb(U : String);
Begin
  If Not RunExe('BROWSER.EXE', U) Then
    Dummy := Ask('Le Navigateur Web d''OS2-Zero (BROWSER.EXE) est introuvable.'#10#10 + Copy(U, 1, 150),
                 AppName, MB_OK Or MB_ICONWARNING)
  Else Activity := 'Ouvert dans le Navigateur Web';
  InvalidateStatus;
End;

Procedure OpenUrl(S : String);
Var L : TLoc;
Begin
  Case ParseUrl(S, L) Of
    1 : Navigate(L);
    2 : OpenWeb(TrimS(S));
  Else
    Dummy := Ask('Adresse invalide : ' + Copy(S, 1, 120) + #10#10'Exemples : gopher://gopher.floodgap.com/'
                 + #10'ou gopher://sdf.org:70/1/users', AppName, MB_OK Or MB_ICONWARNING);
  End;
End;

Procedure OpenLine(I : LongInt);
Var L : TLoc; U : String;
Begin
  If Not IsLink(I) Then Exit;
  LineLoc(I, L);
  Case L.Typ Of
    'h' :
      If UpS(Copy(L.Sel, 1, 4)) = 'URL:' Then
      Begin
        U := Copy(L.Sel, 5, 255);
        If LowS(Copy(U, 1, 9)) = 'gopher://' Then OpenUrl(U) Else OpenWeb(U);
      End
      Else Navigate(L);
    '8', 'T' :
      Dummy := Ask('Ce lien ouvre une session Telnet sur ' + L.Host + ' (port ' + IStr(L.Port) + ').'#10#10 +
                   'Le Client Gopher ne fait pas Telnet ; utilisez une console '#133' distance.',
                   AppName, MB_OK Or MB_ICONINFO);
    '2' :
      Dummy := Ask('Les annuaires CSO (type 2) ne sont pas pris en charge.', AppName, MB_OK Or MB_ICONINFO);
  Else
    Navigate(L);
  End;
End;

Procedure Download(L : TLoc);
Var P, Nm : String; K, Ac : LongInt;
Begin
  Nm := L.Sel;
  K := Length(Nm);
  While (K > 0) And (Nm[K] <> '/') And (Nm[K] <> '\') And (Nm[K] <> ':') Do Dec(K);
  Nm := Copy(Nm, K + 1, 255);
  If Nm = '' Then Nm := L.Title;
  P := CfDlDir + SafeName(Nm);
  If Not InputBox('Enregistrer sous', 'Fichier o'#151' enregistrer la cible du lien :', P) Then Exit;
  P := TrimS(P);
  If P = '' Then Exit;
  If FileExists(P) Then
    If Ask('Le fichier ' + Copy(P, 1, 120) + ' existe d'#130'j'#133'.'#10'Le remplacer ?', AppName,
           MB_YESNO Or MB_ICONQUESTION) <> MBID_YES Then Exit;
  K := Length(P);
  While (K > 0) And (P[K] <> '\') Do Dec(K);
  If K > 3 Then MakeDirs(Copy(P, 1, K));
  AbortLoad;
  DlH := 0; Ac := 0;
  If DosOpen(Z(P), LongInt(@DlH), LongInt(@Ac), 0, 0, $12, $41, 0) <> 0 Then
  Begin
    DlH := 0;
    Dummy := Ask('Impossible de cr'#130'er le fichier :'#10 + Copy(P, 1, 150), AppName, MB_OK Or MB_ICONERROR);
    Exit;
  End;
  DlPath := P; DlErr := False;
  If Not StartFetch(L, 1) Then
  Begin
    Dummy := DosClose(DlH);
    DlH := 0;
    Exit;
  End;
  Activity := 'T'#130'l'#130'chargement...';
  UpdateMenus;
  InvalidateStatus;
End;

{ fin d'une requete (fermeture normale, erreur ou arret) }
Procedure FinishLoad(Err : String);
Var Dt : LongInt;
Begin
  Loading := False;
  NetPhase := 0;
  Dt := MsCount - LoadT0;
  If LoadMode = 1 Then
  Begin
    If DlH <> 0 Then Dummy := DosClose(DlH);
    DlH := 0;
    If DlErr Then Err := 'Erreur d'''#130'criture (disque plein ?).';
    If Err = '' Then
    Begin
      Activity := 'T'#130'l'#130'charg'#130' : ' + SizeStr(LoadBytes);
      Refresh;
      Dummy := Ask('Le fichier est enregistr'#130' :'#10 + Copy(DlPath, 1, 150) + #10#10 + SizeStr(LoadBytes) +
                   ' en ' + Secs(Dt) + '.', AppName, MB_OK Or MB_ICONINFO);
    End
    Else
    Begin
      Activity := 'T'#130'l'#130'chargement interrompu';
      Refresh;
      Dummy := Ask('Le t'#130'l'#130'chargement a '#130'chou'#130' :'#10 + Err + #10#10 + Copy(DlPath, 1, 150) + ' (' +
                   SizeStr(LoadBytes) + ' re'#135'us).', AppName, MB_OK Or MB_ICONWARNING);
    End;
    Exit;
  End;
  If (Err <> '') And (DocLen = 0) Then
  Begin
    ErrorPage(Err);
    Activity := 'Erreur';
  End
  Else
  Begin
    DocDone;
    If DocCut Then Activity := 'Document tronqu'#130' ('#133' 4 Mo)'
    Else If Err <> '' Then Activity := Err
    Else Activity := 'Termin'#130' : ' + SizeStr(DocLen) + ' en ' + Secs(Dt);
  End;
  Refresh;
End;

{ arret demande (Echap) ou delai depasse }
Procedure StopLoad(Err : String);
Begin
  If Not Loading Then Exit;
  WaitNet;
  ProcessInput;
  Inc(NetGen);
  FinishLoad(Err);
End;

Procedure OnTimer;
Begin
  If Not Loading Then Exit;
  If MsCount - LastData > CfTimeout * 1000 Then
  Begin
    StopLoad('Le serveur ne r'#130'pond plus (d'#130'lai de ' + IStr(CfTimeout) + ' s d'#130'pass'#130').');
    Exit;
  End;
  If (LoadMode = 0) And DocDirty And (MsCount - LastParse > 300) Then
  Begin
    { affichage au fil de l'arrivee }
    DocDirty := False;
    LastParse := MsCount;
    ParseDoc;
    SyncScroll;
    InvalidateContent;
  End;
  If LoadBytes > 0 Then
  Begin
    If LoadMode = 1 Then Activity := 'T'#130'l'#130'chargement : ' + SizeStr(LoadBytes)
    Else Activity := 'Re'#135'u : ' + SizeStr(LoadBytes);
    InvalidateStatus;
  End;
End;

{ ==================================================================== }
{ Commandes                                                             }
{ ==================================================================== }

Var
  PopR : LongInt;                      { rangee du lien du menu contextuel }

Procedure GoHist(D : LongInt);
Begin
  If (HI + D < 0) Or (HI + D >= HN) Then Exit;
  SaveViewPos;
  HI := HI + D;
  LoadPage;
End;

Procedure GoTyped;
Var S : String;
Begin
  S := TrimS(CtlText(UrlEf));
  If S = '' Then Exit;
  Dummy := WinSetFocus(HWND_DESKTOP, MainWnd);
  OpenUrl(S);
End;

Procedure FindNext(First : Boolean);
Var R, K, N : LongInt; U : String;
Begin
  If (FindStr = '') Or (RowN = 0) Then Exit;
  U := UpS(FindStr);
  If FindR >= 0 Then R := FindR + 1 Else R := VTop;
  If First And (FindR < 0) Then R := VTop;
  For N := 0 To RowN - 1 Do
  Begin
    K := (R + N) Mod RowN;
    If Pos(U, UpS(RowText(K))) > 0 Then
    Begin
      FindR := K;
      If RowLink(K) Then SelR := K;
      If (K < VTop) Or (K >= VTop + VRows) Then ScrollTo(K - VRows Div 3);
      Activity := 'Trouv'#130' : rang'#130'e ' + IStr(K + 1);
      UpdateMenus;
      Invalidate;
      Exit;
    End;
  End;
  Dummy := Ask('Texte introuvable : ' + FindStr, AppName, MB_OK Or MB_ICONINFO);
End;

Procedure SavePage;
Var P, Nm : String; K : LongInt;
Begin
  If DocLen = 0 Then Exit;
  Nm := Page.Sel;
  K := Length(Nm);
  While (K > 0) And (Nm[K] <> '/') Do Dec(K);
  Nm := Copy(Nm, K + 1, 255);
  If (Nm = '') Or (Pos('.', Nm) = 0) Then
  Begin
    If DocMenu Then Nm := 'menu.txt' Else Nm := SafeName(Nm) + '.txt';
  End;
  P := CfDlDir + SafeName(Nm);
  If Not InputBox('Enregistrer la page', 'Fichier (octets re'#135'us tels quels) :', P) Then Exit;
  P := TrimS(P);
  If P = '' Then Exit;
  K := Length(P);
  While (K > 0) And (P[K] <> '\') Do Dec(K);
  If K > 3 Then MakeDirs(Copy(P, 1, K));
  If WriteFile(P, DocMem, DocLen) Then Activity := 'Enregistr'#130' : ' + SizeStr(DocLen)
  Else Dummy := Ask('Impossible d'''#130'crire ' + Copy(P, 1, 150), AppName, MB_OK Or MB_ICONERROR);
  InvalidateStatus;
End;

Procedure BmAdd(T, U : String);
Begin
  If BmN >= MaxBm Then
  Begin
    Dummy := Ask('Il y a d'#130'j'#133' ' + IStr(MaxBm) + ' signets.', AppName, MB_OK Or MB_ICONWARNING);
    Exit;
  End;
  If Not InputBox('Ajouter aux signets', 'Nom du signet (' + Copy(U, 1, 40) + ') :', T) Then Exit;
  T := TrimS(T);
  If T = '' Then T := U;
  BmSet(BmN, T, U);
  Inc(BmN);
  SaveBookmarks(BmN - 1);
  RebuildBmMenu;
  Activity := 'Signet ajout'#130;
  InvalidateStatus;
End;

Procedure BmDelete(K : LongInt);
Var J : LongInt;
Begin
  If (K < 0) Or (K >= BmN) Then Exit;
  If Ask('Supprimer le signet ' + Copy(Bm[K].Title, 1, 80) + ' ?', AppName, MB_YESNO Or MB_ICONQUESTION) <> MBID_YES
  Then Exit;
  For J := K + 1 To BmN - 1 Do Bm[J - 1] := Bm[J];
  Dec(BmN);
  SaveBookmarks(BmN + 1);
  RebuildBmMenu;
  If (Page.Host = '') And (Page.Sel = 'signets') Then
  Begin
    SaveViewPos;
    LoadPage;
  End;
End;

Procedure PrefsDialog;
Var V : LongInt;
Begin
  If Not DlgCreate(DK_PREFS, 'Pr'#130'f'#130'rences du Client Gopher', 500, 228) Then Exit;
  DLabel('Page d''accueil :', 12, 8, 476);
  DEdit(0, CfHome, 12, 32, 476);
  DLabel('Dossier des t'#130'l'#130'chargements :', 12, 62, 476);
  DEdit(1, CfDlDir, 12, 86, 476);
  DLabel('D'#130'lai d''attente (secondes) :', 12, 118, 250);
  DEdit(2, IStr(CfTimeout), 270, 118, 80);
  DCheck(3, 'Afficher la barre d''outils', 12, 150, 320, OptToolbar);
  DButtons('OK');
  ModalLoop;
  If DlgRes <> 1 Then Exit;
  If TrimS(DVal[0]) <> '' Then CfHome := TrimS(DVal[0]);
  If TrimS(DVal[1]) <> '' Then
  Begin
    CfDlDir := TrimS(DVal[1]);
    If CfDlDir[Length(CfDlDir)] <> '\' Then CfDlDir := CfDlDir + '\';
  End;
  V := SInt(TrimS(DVal[2]), CfTimeout);
  If (V >= 5) And (V <= 600) Then CfTimeout := V;
  If DChk[3] <> OptToolbar Then
  Begin
    OptToolbar := DChk[3];
    Layout;
  End;
  SaveOptions;
  Refresh;
End;

Procedure DoMenu(Id : LongInt);
Var L : TLoc; S : String; K : LongInt;
Begin
  Case Id Of
    CM_OPENURL, ID_URL :
      Begin
        Dummy := WinSetFocus(HWND_DESKTOP, UrlEf);
        Dummy := WinSendMsg(UrlEf, EM_SETSEL, Mk2(0, 255), 0);
      End;
    CM_SAVEPAGE : SavePage;
    CM_SAVELINK :
      If RowLink(SelR) Then
      Begin
        LineLoc(RwL^[SelR], L);
        If L.Host <> '' Then Download(L);
      End;
    CM_EXIT : Dummy := WinPostMsg(MainWnd, WM_CLOSE, 0, 0);
    CM_COPYLINE :
      If (SelR >= 0) And (SelR < RowN) Then ClipStr(LineText(RwL^[SelR]))
      Else If (VTop < RowN) Then ClipStr(LineText(RwL^[VTop]));
    CM_COPYALL : ClipAll;
    CM_COPYURL : ClipStr(LocUrl(Page));
    CM_COPYLINK : If RowLink(SelR) Then ClipStr(LinkUrl(RwL^[SelR]));
    CM_FIND :
      Begin
        S := FindStr;
        If InputBox('Rechercher', 'Texte '#133' chercher dans la page :', S) And (TrimS(S) <> '') Then
        Begin
          FindStr := TrimS(S);
          FindR := -1;
          FindNext(True);
        End;
      End;
    CM_FINDNEXT : FindNext(False);
    CM_TOOLBAR :
      Begin
        OptToolbar := Not OptToolbar;
        IniBoolW('Toolbar', OptToolbar);
        Layout;
        Refresh;
      End;
    CM_SOURCE :
      If DocMenu And Not DocRaw Then
      Begin
        OptSource := Not OptSource;
        VTop := 0; SelR := -1; HovR := -1; FindR := -1;
        ParseDoc;
        Refresh;
      End;
    CM_CSAUTO, CM_CSUTF8, CM_CSLATIN :
      Begin
        OptCs := Id - CM_CSAUTO;
        IniWrite('Charset', IStr(OptCs));
        ParseDoc;
        Refresh;
      End;
    CM_RELOAD :
      If HI >= 0 Then
      Begin
        SaveViewPos;
        LoadPage;
      End;
    CM_STOP : StopLoad('Chargement arr'#136't'#130'.');
    CM_BACK : GoHist(-1);
    CM_FORWARD : GoHist(1);
    CM_UP :
      If CanUp Then
      Begin
        L := Page;
        S := L.Sel;
        If (L.Typ = '1') And (L.Qry = '') Then
        Begin
          While (S <> '') And (S[Length(S)] = '/') Do Delete(S, Length(S), 1);
          K := Length(S);
          While (K > 0) And (S[K] <> '/') Do Dec(K);
          If K > 0 Then S := Copy(S, 1, K - 1) Else S := '';
        End
        Else
        Begin
          { un texte ou une recherche : le menu qui le contient }
          K := Length(S);
          While (K > 0) And (S[K] <> '/') Do Dec(K);
          If K > 0 Then S := Copy(S, 1, K - 1) Else S := '';
        End;
        L.Typ := '1'; L.Sel := S; L.Qry := ''; L.Title := '';
        Navigate(L);
      End;
    CM_ROOT :
      If Page.Host <> '' Then
      Begin
        L := Page;
        L.Typ := '1'; L.Sel := ''; L.Qry := ''; L.Title := '';
        Navigate(L);
      End;
    CM_HOME : OpenUrl(CfHome);
    CM_HISTORY : OpenUrl('about:historique');
    CM_BMADD :
      Begin
        S := Page.Title;
        If S = '' Then S := LocUrl(Page);
        BmAdd(S, LocUrl(Page));
      End;
    CM_BMSHOW : OpenUrl('about:signets');
    CM_BMDEL :
      If RowLink(PopR) Then BmDelete(SInt(GetField(RwL^[PopR], 4), -1));
    CM_BM0..CM_BM0 + MenuBm - 1 :
      If Id - CM_BM0 < BmN Then OpenUrl(Bm[Id - CM_BM0].Url);
    CM_PREFS : PrefsDialog;
    CM_SETHOME :
      If Page.Host <> '' Then
      Begin
        CfHome := LocUrl(Page);
        SaveOptions;
        Activity := 'Nouvelle page d''accueil';
        InvalidateStatus;
      End;
    CM_LOPEN : If RowLink(PopR) Then OpenLine(RwL^[PopR]);
    CM_LOPEN + 1 :
      If RowLink(PopR) Then
      Begin
        LineLoc(RwL^[PopR], L);
        If L.Host <> '' Then Download(L);
      End;
    CM_LOPEN + 2 : If RowLink(PopR) Then ClipStr(LinkUrl(RwL^[PopR]));
    CM_LOPEN + 3 : If RowLink(PopR) Then BmAdd(LineText(RwL^[PopR]), LinkUrl(RwL^[PopR]));
    CM_HELPUSE : OpenUrl('about:aide');
    CM_HELPKEYS : OpenUrl('about:touches');
    CM_ABOUT :
      Dummy := Ask(AppVer + #10#10'Navigateur de l''espace Gopher (RFC 1436, adresses RFC 4266) :'#10 +
                   'menus, textes, recherches et t'#130'l'#130'chargements.'#10#10 +
                   'Sylvain Maltais - www.gladir.com/os2-0', 'A propos du Client Gopher', MB_OK Or MB_ICONINFO);
  End;
  UpdateMenus;
End;

{ ==================================================================== }
{ Souris et clavier                                                     }
{ ==================================================================== }

Var
  ClickR : LongInt;

Procedure SetSel(R : LongInt);
Var Old : LongInt;
Begin
  If R = SelR Then Exit;
  Old := SelR;
  SelR := R;
  InvalidateRow(Old);
  InvalidateRow(SelR);
  UpdateMenus;
End;

Procedure MouseDown(X, Y, Btn : LongInt);
Var K, R : LongInt;
Begin
  Dummy := WinSetFocus(HWND_DESKTOP, MainWnd);
  If (Y < TbH) And (Btn = 1) Then
  Begin
    K := TbAt(X, Y);
    If (K >= 0) And TbEnabled(TbCmd[K]) Then
    Begin
      TbDown := K; TbHot := K;
      Dummy := WinSetCapture(HWND_DESKTOP, MainWnd);
      InvRect(0, 0, CW, TbH);
    End;
    Exit;
  End;
  R := RowAt(Y);
  ClickR := -1;
  If Btn = 1 Then
  Begin
    If (R >= 0) And OnLink(R, X) Then
    Begin
      SetSel(R);
      ClickR := R;
    End;
  End
  Else If Btn = 2 Then
  Begin
    MStart;
    If (R >= 0) And OnLink(R, X) Then
    Begin
      PopR := R;
      SetSel(R);
      MItem(CM_LOPEN, '~Ouvrir le lien');
      MItem(CM_LOPEN + 1, '~Enregistrer la cible sous...');
      MItem(CM_LOPEN + 2, '~Copier l''adresse du lien');
      MItem(CM_LOPEN + 3, '~Ajouter le lien aux signets');
      If (Page.Host = '') And (Page.Sel = 'signets') And (GetField(RwL^[R], 4) <> '') Then
      Begin
        MSep;
        MItem(CM_BMDEL, '~Supprimer ce signet');
      End;
    End
    Else
    Begin
      PopR := -1;
      If HI > 0 Then MItem(CM_BACK, '~Pr'#130'c'#130'dent') Else MItemA(CM_BACK, '~Pr'#130'c'#130'dent', MIA_DISABLED);
      If HI < HN - 1 Then MItem(CM_FORWARD, '~Suivant') Else MItemA(CM_FORWARD, '~Suivant', MIA_DISABLED);
      MItem(CM_RELOAD, 'A~ctualiser');
      MSep;
      MItem(CM_COPYALL, 'Copier ~tout le texte');
      MItem(CM_COPYURL, 'Copier l''~adresse de la page');
      MItem(CM_BMADD, 'Ajouter la page aux si~gnets');
      If DocMenu And Not DocRaw Then
      Begin
        MSep;
        If OptSource Then MItemA(CM_SOURCE, 'S~ource du menu', MIA_CHECKED) Else MItem(CM_SOURCE, 'S~ource du menu');
      End;
    End;
    Popup(X, Y);
  End;
End;

Procedure MouseUp(X, Y : LongInt);
Var K, R : LongInt;
Begin
  If TbDown >= 0 Then
  Begin
    Dummy := WinSetCapture(HWND_DESKTOP, 0);
    K := TbAt(X, Y);
    R := TbDown;
    TbDown := -1; TbHot := -1;
    InvRect(0, 0, CW, TbH);
    If K = R Then DoMenu(TbCmd[K]);
    Exit;
  End;
  R := RowAt(Y);
  If (ClickR >= 0) And (R = ClickR) And OnLink(R, X) Then
  Begin
    ClickR := -1;
    OpenLine(RwL^[R]);
  End;
  ClickR := -1;
End;

Procedure MouseMove(X, Y : LongInt);
Var K, R, Old : LongInt; S : String;
Begin
  If TbDown >= 0 Then
  Begin
    K := TbAt(X, Y);
    If (K = TbDown) <> (TbHot = TbDown) Then
    Begin
      If K = TbDown Then TbHot := K Else TbHot := -1;
      InvRect(0, 0, CW, TbH);
    End;
    Exit;
  End;
  S := '';
  If Y < TbH Then
  Begin
    K := TbAt(X, Y);
    If K >= 0 Then S := TbTip(TbCmd[K]);
  End;
  R := RowAt(Y);
  If (R >= 0) And Not OnLink(R, X) Then R := -1;
  If R <> HovR Then
  Begin
    Old := HovR;
    HovR := R;
    InvalidateRow(Old);
    InvalidateRow(HovR);
  End;
  If HovR >= 0 Then S := LinkUrl(RwL^[HovR]);
  If S <> Hint Then
  Begin
    Hint := S;
    InvalidateStatus;
  End;
End;

{ lien suivant (D = 1) ou precedent (D = -1) ; dans un texte : defile }
Procedure MoveSel(D : LongInt);
Var R : LongInt;
Begin
  If Not IsMenuView Then
  Begin
    ScrollTo(VTop + D);
    Exit;
  End;
  R := SelR;
  If (R < VTop) Or (R >= VTop + VRows) Then
  Begin
    If D > 0 Then R := VTop - 1 Else R := VTop + VRows;
  End;
  Repeat
    R := R + D;
  Until (R < 0) Or (R >= RowN) Or RowLink(R);
  If (R >= 0) And (R < RowN) Then
  Begin
    SetSel(R);
    EnsureVisible(R);
  End
  Else ScrollTo(VTop + D);
End;

Function KeyDown(Fl, Ch, Vk : LongInt) : Boolean;
Var Ctrl, Alt : Boolean; C : Char;
Begin
  KeyDown := True;
  Ctrl := (Fl And KC_CTRL) <> 0;
  Alt := (Fl And KC_ALT) <> 0;
  If (Fl And KC_VIRTUALKEY) <> 0 Then
  Begin
    Case Vk Of
      PVK_F1 : DoMenu(CM_HELPUSE);
      PVK_F3 : DoMenu(CM_EXIT);
      PVK_F5 : DoMenu(CM_RELOAD);
      PVK_F6 : DoMenu(CM_OPENURL);
      PVK_ESC : DoMenu(CM_STOP);
      PVK_BACKSPACE : DoMenu(CM_BACK);
      PVK_LEFT : If Alt Then DoMenu(CM_BACK) Else KeyDown := False;
      PVK_RIGHT : If Alt Then DoMenu(CM_FORWARD) Else KeyDown := False;
      PVK_UP : If Alt Then DoMenu(CM_UP) Else MoveSel(-1);
      PVK_DOWN : MoveSel(1);
      PVK_PAGEUP : ScrollTo(VTop - (VRows - 1));
      PVK_PAGEDOWN, PVK_SPACE : ScrollTo(VTop + (VRows - 1));
      PVK_HOME : If Alt Then DoMenu(CM_HOME) Else ScrollTo(0);
      PVK_END : ScrollTo(RowN);
      PVK_NEWLINE, PVK_ENTER :
        If RowLink(SelR) Then OpenLine(RwL^[SelR]) Else KeyDown := False;
    Else
      KeyDown := False;
    End;
    If KeyDown Or ((Fl And KC_CHAR) = 0) Then Exit;
    KeyDown := True;
  End;
  If Ctrl And (Ch > 0) Then
  Begin
    C := Chr(Ch Or $20);
    Case C Of
      'l' : DoMenu(CM_OPENURL);
      's' : DoMenu(CM_SAVEPAGE);
      'c' : DoMenu(CM_COPYLINE);
      'f' : DoMenu(CM_FIND);
      'g' : DoMenu(CM_FINDNEXT);
      'd' : DoMenu(CM_BMADD);
      'b' : DoMenu(CM_BMSHOW);
      'h' : DoMenu(CM_HISTORY);
      'r' : DoMenu(CM_RELOAD);
    Else
      KeyDown := False;
    End;
  End
  Else KeyDown := False;
End;

Function MainProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var X, Y, Cmd, Fl, Vk : LongInt;
Begin
  MainProc := 0;
  Case Msg Of
    WM_PAINT : PaintAll(H);
    WM_ERASEBACKGROUND : MainProc := 0;
    WM_SIZE :
      If VSb <> 0 Then
      Begin
        Layout;
        SyncScroll;
        Invalidate;
      End;
    WM_COMMAND :
      If Lo16(Mp1) = ID_GO Then GoTyped Else DoMenu(Lo16(Mp1));
    WM_CONTROL :
      { champ Adresse : tout son texte est choisi quand il recoit le focus }
      If (Lo16(Mp1) = ID_URL) And (Hi16(Mp1) = EN_SETFOCUS) Then
        Dummy := WinPostMsg(UrlEf, EM_SETSEL, Mk2(0, 255), 0);
    WM_TIMER : OnTimer;
    WM_GDATA : If Mp2 = NetGen Then ProcessInput;
    WM_GNET :
      If Mp2 = NetGen Then
        Case Mp1 Of
          1, 2, 4 :
            Begin
              NetPhase := Mp1;
              InvalidateStatus;
            End;
          5 :
            Begin
              ProcessInput;
              FinishLoad(NetErr);
            End;
        End;
    WM_VSCROLL :
      Begin
        Cmd := Hi16(Mp2);
        Case Cmd Of
          SB_LINEUP : ScrollTo(VTop - 3);
          SB_LINEDOWN : ScrollTo(VTop + 3);
          SB_PAGEUP : ScrollTo(VTop - (VRows - 1));
          SB_PAGEDOWN : ScrollTo(VTop + (VRows - 1));
          SB_SLIDERTRACK, SB_SLIDERPOSITION : ScrollTo(S16(Mp2));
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
    WM_MOUSEMOVE :
      Begin
        X := S16(Mp1); Y := CH - 1 - S16(Mp1 Shr 16);
        MouseMove(X, Y);
        MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
      End;
    WM_CHAR :
      Begin
        Fl := Lo16(Mp1); Vk := Hi16(Mp2);
        If ((Fl And KC_KEYUP) = 0) And ((Fl And KC_VIRTUALKEY) <> 0) And
           ((Vk = PVK_NEWLINE) Or (Vk = PVK_ENTER)) And (WinQueryFocus(HWND_DESKTOP) = UrlEf) Then
        Begin
          GoTyped;
          MainProc := 1;
        End
        Else If ((Fl And KC_KEYUP) = 0) And (ModalDepth = 0) And (WinQueryFocus(HWND_DESKTOP) <> UrlEf) And
                KeyDown(Fl, Lo16(Mp2), Vk) Then
          MainProc := 1
        Else If ((Fl And KC_KEYUP) = 0) And (ModalDepth = 0) And (WinQueryFocus(HWND_DESKTOP) = UrlEf) And
                ((Fl And KC_VIRTUALKEY) <> 0) And ((Vk = PVK_ESC) Or (Vk = PVK_F5) Or (Vk = PVK_F1) Or (Vk = PVK_F3)) And
                KeyDown(Fl, Lo16(Mp2), Vk) Then
          MainProc := 1
        Else MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
      End;
    WM_CLOSE :
      Begin
        AbortLoad;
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
  Fl, Sw, Sh, Fw, Fh : LongInt;
  StartUrl : String;

BEGIN
  Hab := WinInitialize(0);
  Hmq := WinCreateMsgQueue(Hab, 0);
  NetSem := 0;
  Dummy := DosCreateMutexSem(0, LongInt(@NetSem), 0, 0);
  InQ := NewMem(InSize + 16); OutQ := NewMem(OutSize + 16);
  NetRBuf := NewMem(20000); NetSBuf := NewMem(OutSize + 16);
  DocMem := NewMem(DocMax + 16);
  TxtMem := NewMem(TxtMax + 16);
  TmpMem := NewMem(8192);
  LnTy := PLngs(NewMem(MaxLn * 4 + 16)); LnR := PLngs(NewMem(MaxLn * 4 + 16));
  LnRL := PLngs(NewMem(MaxLn * 4 + 16)); LnD := PLngs(NewMem(MaxLn * 4 + 16));
  LnDL := PLngs(NewMem(MaxLn * 4 + 16));
  RwL := PLngs(NewMem(MaxRows * 4 + 16)); RwO := PLngs(NewMem(MaxRows * 4 + 16));
  RwN := PLngs(NewMem(MaxRows * 4 + 16));
  If (InQ = 0) Or (DocMem = 0) Or (TxtMem = 0) Or (LnDL = Nil) Or (RwN = Nil) Then
  Begin
    Dummy := WinMessageBox(HWND_DESKTOP, HWND_DESKTOP, Z('M'#130'moire insuffisante pour le Client Gopher.'),
                           Z2(AppName), 0, MB_OK Or MB_ICONERROR);
    Dummy := DosExit(1, 1);
  End;
  Frame := 0; MainWnd := 0; MenuBar := 0; PopH := 0; VSb := 0; UrlEf := 0; GoBtn := 0;
  TbDown := -1; TbHot := -1; ModalDepth := 0; ClickR := -1; PopR := -1;
  HN := 0; HI := -1; NetPhase := 0; Loading := False; DlH := 0;
  Hint := ''; Activity := ''; FindStr := '';
  LocClear(Page);
  Page.Sel := 'blank';
  DocMenu := True; DocRaw := True;
  SetDocEmpty;
  RestTop := 0; RestSel := -1;
  FindAppDir;
  LoadOptions;
  LoadBookmarks;
  { CS_SIZEREDRAW (4) : tout redessiner quand la taille change }
  Dummy := WinRegisterClass(Hab, Z('GphMain'), LongInt(@MainProc), 4, 0);
  Dummy := WinRegisterClass(Hab, Z('GphDlg'), LongInt(@DlgProc), 0, 0);
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_SIZEBORDER Or FCF_MINBUTTON Or FCF_MAXBUTTON Or FCF_TASKLIST;
  PutZ(LongInt(@NameZ2), 'GphMain');
  Frame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), LongInt(@NameZ2), Z(AppName), WS_CLIPCHILDREN,
                              0, 0, LongInt(@MainWnd));
  If Frame = 0 Then Dummy := DosExit(1, 1);
  VSb := WinCreateWindow(MainWnd, WC_SCROLLBAR, 0, WS_VISIBLE Or SBS_VERT, 0, 0, SbW, 100, MainWnd, HWND_TOP,
                         ID_SB, 0, 0);
  UrlEf := WinCreateWindow(MainWnd, WC_ENTRYFIELD, 0, WS_VISIBLE Or WS_TABSTOP Or ES_AUTOSCROLL Or ES_MARGIN,
                           0, 0, 100, 20, MainWnd, HWND_TOP, ID_URL, 0, 0);
  Dummy := WinSendMsg(UrlEf, EM_SETTEXTLIMIT, 250, 0);
  GoBtn := WinCreateWindow(MainWnd, WC_BUTTON, Z('Aller'), WS_VISIBLE Or BS_PUSHBUTTON, 0, 0, 72, 24,
                           MainWnd, HWND_TOP, ID_GO, 0, 0);
  BuildMenuBar;
  RebuildBmMenu;
  Sw := WinQuerySysValue(HWND_DESKTOP, SV_CXSCREEN); Sh := WinQuerySysValue(HWND_DESKTOP, SV_CYSCREEN);
  Fw := MinI(Sw, 760); Fh := MinI(Sh, 560);
  If Sw > 640 Then Fh := MinI(Sh - 40, 560);
  Dummy := WinSetWindowPos(Frame, HWND_TOP, (Sw - Fw) Div 2, MaxI(0, (Sh - Fh) Div 2), Fw, Fh,
                           SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE);
  Layout;
  Dummy := WinStartTimer(Hab, MainWnd, 1, 250);
  Dummy := WinSetFocus(HWND_DESKTOP, MainWnd);
  If ParamCount > 0 Then StartUrl := ParamStr(1) Else StartUrl := CfHome;
  OpenUrl(StartUrl);
  If HN = 0 Then OpenUrl('about:aide');
  While WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) <> 0 Do Dummy := WinDispatchMsg(Hab, LongInt(@Qmsg));
  AbortLoad;
  NetStop := True;
  Dummy := DosSleep(100);
  Dummy := WinDestroyWindow(Frame);
  Dummy := WinDestroyMsgQueue(Hmq);
  Dummy := WinTerminate(Hab);
  Dummy := DosExit(1, 0);
END.
