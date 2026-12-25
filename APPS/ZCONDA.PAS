{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: ZCONDA - ZeroConda, interface de gestion des environnements
  et des paquets Python dans l'esprit d'Anaconda Navigator, pour
  Presentation Manager.
}

{ ZeroConda est l'interface graphique de la commande CONDA d'OS2-Zero
  (CONDA.PAS, clone de conda). Comme Anaconda Navigator, elle ne gere
  rien elle-meme : chaque action lance C:\CONDA.EXE avec l'option --json
  (et -y), sa sortie standard redirigee dans un fichier de travail, puis
  lit la reponse JSON. Les donnees sont donc exactement celles de la
  commande CONDA (racine C:\CONDA sur un systeme installe, D:\CONDA sur
  le CD en direct, fichier .condarc, environnements, paquets du canal
  local C:\CONDAPKG...).

  Fenetre principale (640 x 480, 16 couleurs) :
  - a gauche, la barre de navigation : Accueil, Environnements, Canaux ;
  - Accueil : l'environnement choisi (clic : liste des environnements)
    et les tuiles des applications presentes sur le disque, chacune avec
    son bouton Lancer : Invite CMD.EXE et Python 3 (fenetre OS/2 dans
    laquelle l'environnement est active par CONDA activate ; sans le
    paquet python dans l'environnement, le Python 3 du systeme,
    C:\PYTHON3.EXE, demande 208), Vitrine Studio Code, Vitrine Studio,
    ZeroCode, Bloc-notes (programmes de PM lances dans la session de PM,
    sans session plein ecran : demande 209) ;
  - Environnements : la liste des environnements (base et envs\*), les
    boutons Creer, Cloner, Importer, Supprimer ; a droite les paquets de
    l'environnement choisi, avec le filtre (Installes, Non installes,
    Mises a jour, Tous), la zone de recherche et une case par paquet.
    Un clic sur la case marque le paquet : installation (fleche verte
    vers le bas), suppression (croix rouge) ou mise a jour (fleche bleue
    vers le haut) ; le bouton droit ouvre un menu des marques. Appliquer
    lance conda install, conda update et conda remove ; Effacer retire
    les marques ;
  - Canaux : les canaux du fichier .condarc (Ajouter, Retirer) et les
    adresses reellement consultees (conda info), et la mise a jour de
    l'index des paquets.

  Menus : Fichier (Actualiser F5, Invite de commandes, Quitter),
  Affichage (Accueil, Environnements, Canaux), Environnements (Creer,
  Cloner, Importer, Exporter, Supprimer, ouvrir une invite ou Python),
  Paquets (filtre, Appliquer, Effacer, mise a jour de l'index, canaux),
  Aide (Utilisation F1, A propos).

  Travail en arriere-plan : CONDA.EXE est lance par DosExecPgm sans
  attente (EXEC_ASYNCRESULT), ses sorties standard et d'erreur heritees
  du fichier de travail (SetStdHandle) ; la minuterie 1 (200 ms) demande
  DosWaitChild sans attente. Le bureau reste donc libre pendant une
  creation d'environnement ou une installation. Les commandes attendent
  dans une file (16 au plus) et passent une a une ; la barre d'etat
  montre la commande en cours, le temps ecoule, le bouton Annuler (aussi
  Echap et Paquets -> Annuler la commande en cours : DosKillProcess,
  puis relecture de l'environnement) et une barre de progression.
  Demande 210 : a chaque tic, seule la barre d'etat est redessinee (le
  dessin de toute la fenetre pouvait durer plus que la periode de la
  minuterie : le fil de PM ne s'arretait plus, CONDA.EXE n'avait plus le
  processeur, le systeme semblait gele) ; PMWIN.DLL cede en plus le
  processeur toutes les 100 ms a un programme de PM tres occupe.

  Fichier de travail : %TEMP%\ZCONDA.OUT si TEMP est defini, sinon
  D:\ZCONDA.OUT sur le CD en direct (C:\OS2BOOT existe) et C:\ZCONDA.OUT
  sur un systeme installe.

  Lecture du JSON : un parcours unique du texte (pile des objets et des
  tableaux, cle du conteneur), sans arbre en memoire ; chaque valeur
  simple est remise a la procedure de la commande lancee (info, list,
  search, config, action). Les chaines UTF-8 sont ramenees en page 850.

  API d'OS/2 utilisees :
  - PMWIN : WinCreateStdWindow, WinCreateWindow (WC_BUTTON, WC_STATIC,
    WC_ENTRYFIELD, WC_SCROLLBAR), WinCreateMenu (gabarit en memoire),
    WinPopupMenu, MM_SETITEMATTR, WinMessageBox, WinStartTimer ;
  - PMGPI : GpiCreateLogColorTable (couleurs RVB), GpiBox, GpiLine,
    GpiCharStringAt (police 8 x 16) ;
  - PMVIOP : WinInitShield, WinCreateConsole (fenetre OS/2 de CMD.EXE) ;
  - DOSCALLS : DosExecPgm, DosWaitChild, SetStdHandle, KrnSesCtl
    (sessions), DosQueryPathInfo, DosScanEnv, DosSetDefaultDisk,
    DosSetCurrentDir. }

Program ZCONDA;

{$R-,S-,I-}

Const
  { messages de PM }
  WM_CREATE = $0001; WM_DESTROY = $0002; WM_SIZE = $0007; WM_SETFOCUS = $000F;
  WM_COMMAND = $0020; WM_PAINT = $0023; WM_TIMER = $0024; WM_CLOSE = $0029;
  WM_QUIT = $002A; WM_CONTROL = $0030; WM_VSCROLL = $0031;
  WM_ERASEBACKGROUND = $004F;
  WM_BUTTON1DOWN = $0071; WM_BUTTON1DBLCLK = $0073; WM_BUTTON2DOWN = $0074;
  WM_CHAR = $007A;
  { fenetres }
  FCF_TITLEBAR = 1; FCF_SYSMENU = 2; FCF_SIZEBORDER = 8; FCF_MINBUTTON = $10;
  FCF_MAXBUTTON = $20; FCF_DLGBORDER = $100; FCF_TASKLIST = $800;
  HWND_DESKTOP = 1; HWND_TOP = 3;
  SWP_SIZE = 1; SWP_MOVE = 2; SWP_ZORDER = 4; SWP_SHOW = 8; SWP_HIDE = $10;
  SWP_ACTIVATE = $80;
  WS_VISIBLE = $80000000; WS_CLIPCHILDREN = $20000000; WS_GROUP = $00010000;
  WS_TABSTOP = $00020000;
  WC_BUTTON = $FFFF0003; WC_STATIC = $FFFF0005; WC_ENTRYFIELD = $FFFF0006;
  WC_SCROLLBAR = $FFFF0008;
  BS_PUSHBUTTON = 0; BS_AUTOCHECKBOX = 2; BS_DEFAULT = $0400;
  SS_TEXT = 1; DT_VCENTER = $0400;
  ES_AUTOSCROLL = 4; ES_MARGIN = 8;
  EN_CHANGE = 4;
  SBS_VERT = 1;
  EM_SETSEL = $0142; EM_SETTEXTLIMIT = $0143;
  BM_QUERYCHECK = $0124; BM_SETCHECK = $0125;
  SBM_SETSCROLLBAR = $01A0; SBM_SETTHUMBSIZE = $01A6;
  SB_LINEUP = 1; SB_LINEDOWN = 2; SB_PAGEUP = 3; SB_PAGEDOWN = 4;
  SB_SLIDERTRACK = 5; SB_SLIDERPOSITION = 6;
  MIS_TEXT = 1; MIS_SEPARATOR = 4; MIS_SUBMENU = $10;
  MIA_CHECKED = $2000; MIA_DISABLED = $4000;
  MM_QUERYITEM = $0182; MM_SETITEMATTR = $0192;
  SV_CXSCREEN = 20; SV_CYSCREEN = 21;
  { boites de message }
  MB_OK = 0; MB_YESNO = 4;
  MB_ICONQUESTION = $10; MB_ICONWARNING = $20; MB_ICONINFO = $30;
  MB_ICONERROR = $40; MB_MOVEABLE = $4000;
  MBID_YES = 6;
  MB_DEFBUTTON2 = $0100;
  { clavier }
  KC_CHAR = 1; KC_VIRTUALKEY = 2; KC_SHIFT = 8; KC_CTRL = $10; KC_KEYUP = $40;
  PVK_TAB = $06; PVK_BACKTAB = $07; PVK_NEWLINE = $08; PVK_ESC = $0F;
  PVK_SPACE = $10; PVK_PAGEUP = $11; PVK_PAGEDOWN = $12; PVK_END = $13;
  PVK_HOME = $14; PVK_LEFT = $15; PVK_UP = $16; PVK_RIGHT = $17;
  PVK_DOWN = $18; PVK_DELETE = $1B; PVK_ENTER = $1E; PVK_F1 = $20; PVK_F5 = $24;
  { couleurs (RVB, toutes dans la palette VGA de 16 couleurs) }
  ClrFace = $CCCCCC; ClrShadow = $808080; ClrHi = $FFFFFF; ClrBlack = 0;
  ClrNavy = $000080; ClrWhite = $FFFFFF; ClrGray = $808080; ClrGreen = $008000;
  ClrLime = $00FF00; ClrRed = $FF0000; ClrDRed = $800000; ClrBlue = $0000FF;
  ClrTeal = $008080; ClrYellow = $FFFF00; ClrCyan = $00FFFF; ClrOlive = $808000;
  ClrPurple = $800080;
  { commandes : Fichier 100, Affichage 120, Environnements 140,
    Paquets 160, Aide 300 }
  CM_REFRESH = 101; CM_PROMPT = 102; CM_QUIT = 103;
  CM_HOME = 121; CM_ENVS = 122; CM_CHANS = 123;
  CM_ENVNEW = 141; CM_ENVCLONE = 142; CM_ENVIMPORT = 143; CM_ENVEXPORT = 144;
  CM_ENVDEL = 145; CM_ENVCMD = 146; CM_ENVPY = 147;
  CM_FILT0 = 161;                       { 161 a 164 : filtres }
  CM_APPLY = 166; CM_CLEAR = 167; CM_INDEX = 168; CM_CHADD = 169; CM_CHDEL = 170;
  CM_CANCEL = 171;                      { arreter la commande conda en cours }
  CM_HELPUSE = 301; CM_ABOUT = 302;
  SM_FILE = 900; SM_VIEW = 901; SM_ENV = 902; SM_PKG = 903; SM_HELP = 904;
  { zones cliquables sans menu }
  ZB_ENVBOX = 401; ZB_FILTER = 402; ZB_TILE = 1000; PM_ENV = 2000;
  PM_MARK0 = 3001;                      { 3001 a 3004 : marques d'un paquet }
  ID_SEARCH = 10; ID_SB = 11;
  AppName = 'ZeroConda';
  AppVer = 'ZeroConda 1.0 pour OS2-Zero';
  CondaExe = 'C:\CONDA.EXE';
  { dessin }
  ChW = 8; SbW = 16; NavW = 104; TopH = 34; StH = 22; RowH = 18;
  EnvColW = 150;
  { travaux }
  JK_INFO = 1; JK_LIST = 2; JK_SEARCH = 3; JK_CHAN = 4; JK_ACT = 5;
  MaxJob = 16;
  MaxEnv = 64;
  MaxP = 2000;
  MaxChan = 32;
  NTiles = 6;

Type
  PByt = ^Byte;
  PLng = ^LongInt;
  TPkg = Record
    Name : String[40];
    IVer, AVer : String[24];
    Summ : String[90];
    Inst : Boolean;
    Mark : Byte;                        { 0, 1 installer, 2 retirer, 3 mettre a jour }
  End;
  TPkgs = Array[0..MaxP - 1] Of TPkg;
  PPkgs = ^TPkgs;
  TIdx = Array[0..MaxP - 1] Of LongInt;
  PIdx = ^TIdx;

{ ---- DOSCALLS ---- }
Function DosExit(Act, Code : LongInt) : LongInt; External 'DOSCALLS';
Function DosQueryPathInfo(PName, Level, PInfo, Cb : LongInt) : LongInt; External 'DOSCALLS';
Function DosScanEnv(PName, PVal : LongInt) : LongInt; External 'DOSCALLS';
Function DosExecPgm(PObj, CbObj, Flags, PArg, PEnv, PRes, PName : LongInt) : LongInt; External 'DOSCALLS';
Function DosWaitChild(Action, Option, PRes, PPid, Pid : LongInt) : LongInt; External 'DOSCALLS';
Function DosKillProcess(Action, Pid : LongInt) : LongInt; External 'DOSCALLS';
Function DosSetDefaultDisk(Disk : LongInt) : LongInt; External 'DOSCALLS';
Function DosSetCurrentDir(PName : LongInt) : LongInt; External 'DOSCALLS';
Function SetStdHandle(N, H : LongInt) : LongInt; External 'DOSCALLS';
Function KSes(Op, P1, P2 : LongInt) : LongInt; External 'DOSCALLS' Name 'KrnSesCtl';
Function KTick : LongInt; External 'DOSCALLS' Name 'GetTickCount';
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
Function WinEnableWindow(H, En : LongInt) : LongInt; External 'PMWIN';
Function WinCalcFrameRect(H, P, FClient : LongInt) : LongInt; External 'PMWIN';
Function WinSetPresParam(H, Id, Cb, P : LongInt) : LongInt; External 'PMWIN';
Function WinAlarm(HD, Typ : LongInt) : LongInt; External 'PMWIN';
Function WinMapWindowPoints(HFrom, HTo, P, N : LongInt) : LongInt; External 'PMWIN';
Function WinStartTimer(Hab, H, Id, Dt : LongInt) : LongInt; External 'PMWIN';
Function WinStopTimer(Hab, H, Id : LongInt) : LongInt; External 'PMWIN';
{ ---- PMVIOP (fenetre OS/2) ---- }
Function WinInitShield(Hab, Hmq : LongInt) : LongInt; External 'PMVIOP' Name 'WININITSHIELD';
Function WinCreateConsole(Own, PTitle, Fl, PH : LongInt) : LongInt; External 'PMVIOP' Name 'WINCREATECONSOLE';
{ ---- PMGPI ---- }
Function GpiCreateLogColorTable(Hps, Opt, Fmt, St, N, P : LongInt) : LongInt; External 'PMGPI';
Function GpiSetColor(Hps, C : LongInt) : LongInt; External 'PMGPI';
Function GpiMove(Hps, P : LongInt) : LongInt; External 'PMGPI';
Function GpiLine(Hps, P : LongInt) : LongInt; External 'PMGPI';
Function GpiBox(Hps, Fl, P, H, V : LongInt) : LongInt; External 'PMGPI';
Function GpiCharStringAt(Hps, PPt, N, P : LongInt) : LongInt; External 'PMGPI';

Var
  Hab, Hmq, Dummy : LongInt;
  NameZ, NameZ2, TxtBuf : Array[0..1023] Of Byte;
  ArgBuf : Array[0..1023] Of Byte;
  FailBuf : Array[0..63] Of Byte;
  LongBuf : Array[0..2047] Of Byte;
  Qmsg : Array[0..7] Of LongInt;
  Frame, MainWnd, VSb, SrchEf : LongInt;
  ShieldOk : Boolean;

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

Function LowS(S : String) : String;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do
    If (S[K] >= 'A') And (S[K] <= 'Z') Then S[K] := Chr(Ord(S[K]) + 32);
  LowS := S;
End;

Function TrimS(S : String) : String;
Begin
  While (S <> '') And (S[1] <= ' ') Do Delete(S, 1, 1);
  While (S <> '') And (S[Length(S)] <= ' ') Do Delete(S, Length(S), 1);
  TrimS := S;
End;

Function FileExists(N : String) : Boolean;
Var Buf : Array[0..63] Of Byte;
Begin
  FileExists := DosQueryPathInfo(Z(N), 1, LongInt(@Buf), 24) = 0;
End;

Function EnvVar(N : String) : String;
Var Pv : LongInt;
Begin
  EnvVar := '';
  Pv := 0;
  If DosScanEnv(Z(N), LongInt(@Pv)) = 0 Then
    If Pv <> 0 Then EnvVar := TrimS(GetZ(Pv));
End;

{ dernier element d'un chemin }
Function BaseOf(P : String) : String;
Var K : LongInt;
Begin
  K := Length(P);
  While (K > 0) And (P[K] <> '\') And (P[K] <> '/') Do Dec(K);
  BaseOf := Copy(P, K + 1, 255);
End;

{ nom d'environnement valable pour conda (lettres, chiffres, - _ .) }
Function ValidName(S : String) : Boolean;
Var K : LongInt; C : Char;
Begin
  ValidName := False;
  If (S = '') Or (Length(S) > 40) Then Exit;
  For K := 1 To Length(S) Do
  Begin
    C := S[K];
    If Not (((C >= 'a') And (C <= 'z')) Or ((C >= 'A') And (C <= 'Z')) Or ((C >= '0') And (C <= '9')) Or
            (C = '-') Or (C = '_') Or (C = '.')) Then Exit;
  End;
  ValidName := True;
End;

{ comparaison de versions : parties separees par . - _ + ; numerique
  quand les deux parties sont des nombres ; rend -1, 0 ou 1 }
Function VNext(Var S : String) : String;
Var K : LongInt;
Begin
  K := 1;
  While (K <= Length(S)) And Not (S[K] In ['.', '-', '_', '+']) Do Inc(K);
  VNext := Copy(S, 1, K - 1);
  Delete(S, 1, K);
End;

Function IsNum(S : String) : Boolean;
Var K : LongInt;
Begin
  IsNum := False;
  If (S = '') Or (Length(S) > 9) Then Exit;
  For K := 1 To Length(S) Do If Not (S[K] In ['0'..'9']) Then Exit;
  IsNum := True;
End;

Function VCmp(A, B : String) : LongInt;
Var X, Y : String; Vx, Vy, E : LongInt;
Begin
  VCmp := 0;
  While (A <> '') Or (B <> '') Do
  Begin
    X := VNext(A); Y := VNext(B);
    If IsNum(X) And IsNum(Y) Then
    Begin
      Val(X, Vx, E); Val(Y, Vy, E);
      If Vx < Vy Then Begin VCmp := -1; Exit; End;
      If Vx > Vy Then Begin VCmp := 1; Exit; End;
    End
    Else If X <> Y Then
    Begin
      { une partie absente est plus petite ; un nombre passe avant un mot }
      If X = '' Then VCmp := -1
      Else If Y = '' Then VCmp := 1
      Else If IsNum(X) Then VCmp := 1
      Else If IsNum(Y) Then VCmp := -1
      Else If X < Y Then VCmp := -1
      Else VCmp := 1;
      Exit;
    End;
  End;
End;

{ ==================================================================== }
{ Caracteres : UTF-8 -> page 850, police de PM                          }
{ ==================================================================== }

Const
  { Latin-1 (A0h a FFh) -> page 850 }
  L850 : Array[160..255] Of Byte = (
    255, 173, 189, 156, 207, 190, 221, 245, 249, 184, 166, 174, 170, 240, 169, 238, 248, 241, 253,
    252, 239, 230, 244, 250, 247, 251, 167, 175, 172, 171, 243, 168, 183, 181, 182, 199, 142, 143,
    146, 128, 212, 144, 210, 211, 222, 214, 215, 216, 209, 165, 227, 224, 226, 229, 153, 158, 157,
    235, 233, 234, 154, 237, 232, 225, 133, 160, 131, 198, 132, 134, 145, 135, 138, 130, 136, 137,
    141, 161, 140, 139, 208, 164, 149, 162, 147, 228, 148, 246, 155, 151, 163, 150, 129, 236, 231,
    152);

Function UniTo850(U : LongInt) : LongInt;
Begin
  If U < 128 Then UniTo850 := U
  Else If (U >= 160) And (U <= 255) Then UniTo850 := L850[U]
  Else If (U = $2018) Or (U = $2019) Then UniTo850 := 39
  Else If (U = $201C) Or (U = $201D) Then UniTo850 := 34
  Else If (U = $2013) Or (U = $2014) Then UniTo850 := 45
  Else UniTo850 := 63;
End;

{ lettres que la police de PM n'a pas : remplacees par la lettre sans accent }
Function PmChar(C : LongInt) : LongInt;
Begin
  Case C Of
    $B5, $B6, $B7, $C7 : PmChar := 65;
    $C6 : PmChar := 97;
    $D2, $D3, $D4 : PmChar := 69;
    $D5 : PmChar := 105;
    $D6, $D7, $D8, $DE : PmChar := 73;
    $E0, $E2, $E3, $E5, $9D : PmChar := 79;
    $E4, $9B : PmChar := 111;
    $E9, $EA, $EB : PmChar := 85;
    $EC : PmChar := 121;
    $ED : PmChar := 89;
    $9E : PmChar := 120;
    $B8, $BD : PmChar := 99;
    $CF : PmChar := 36;
  Else
    PmChar := C;
  End;
End;

{ ==================================================================== }
{ Donnees : environnements, paquets, canaux                             }
{ ==================================================================== }

Var
  EnvName, EnvPath : Array[0..MaxEnv - 1] Of String[160];
  NEnv, SelEnv, EnvTop : LongInt;
  Pkgs : PPkgs;
  NPkg : LongInt;
  View : PIdx;
  NView, PkgSel, PkgTop, Filter : LongInt;
  ChanCfg, ChanUrl : Array[0..MaxChan - 1] Of String[160];
  NChanCfg, NChanUrl, SelChan : LongInt;
  CondaVer, RootPfx, Platform, SearchTxt, StatusMsg, PendSel : String;
  Panel : LongInt;                      { 0 Accueil, 1 Environnements, 2 Canaux }
  Focus : LongInt;                      { 0 liste des environnements, 1 paquets }
  WorkFile : String;
  HaveConda, IndexDone : Boolean;

Function CurEnvName : String;
Begin
  If (SelEnv >= 0) And (SelEnv < NEnv) Then CurEnvName := EnvName[SelEnv] Else CurEnvName := 'base';
End;

Function CurEnvPath : String;
Begin
  If (SelEnv >= 0) And (SelEnv < NEnv) Then CurEnvPath := EnvPath[SelEnv] Else CurEnvPath := RootPfx;
End;

Function FindPkg(N : String) : LongInt;
Var K : LongInt;
Begin
  FindPkg := -1;
  For K := 0 To NPkg - 1 Do
    If Pkgs^[K].Name = N Then
    Begin
      FindPkg := K;
      Exit;
    End;
End;

Function AddPkg(N : String) : LongInt;
Var K : LongInt;
Begin
  K := FindPkg(N);
  If (K < 0) And (NPkg < MaxP) Then
  Begin
    K := NPkg;
    Inc(NPkg);
    Pkgs^[K].Name := N;
    Pkgs^[K].IVer := ''; Pkgs^[K].AVer := ''; Pkgs^[K].Summ := '';
    Pkgs^[K].Inst := False; Pkgs^[K].Mark := 0;
  End;
  AddPkg := K;
End;

Function PkgUpd(K : LongInt) : Boolean;
Begin
  PkgUpd := Pkgs^[K].Inst And (Pkgs^[K].AVer <> '') And (VCmp(Pkgs^[K].AVer, Pkgs^[K].IVer) > 0);
End;

{ un paquet est-il installe dans l'environnement choisi ? }
Function Installed(N : String) : Boolean;
Var K : LongInt;
Begin
  K := FindPkg(N);
  Installed := (K >= 0) And Pkgs^[K].Inst;
End;

Function NMarks : LongInt;
Var K, N : LongInt;
Begin
  N := 0;
  For K := 0 To NPkg - 1 Do If Pkgs^[K].Mark <> 0 Then Inc(N);
  NMarks := N;
End;

{ liste visible : filtre et recherche, triee par nom }
Procedure BuildView;
Var K, I, J, Gap, T : LongInt; Ok : Boolean; Q : String;
Begin
  NView := 0;
  Q := LowS(TrimS(SearchTxt));
  For K := 0 To NPkg - 1 Do
  Begin
    Case Filter Of
      0 : Ok := Pkgs^[K].Inst;
      1 : Ok := Not Pkgs^[K].Inst;
      2 : Ok := PkgUpd(K);
    Else
      Ok := True;
    End;
    If Ok And (Q <> '') Then Ok := Pos(Q, LowS(Pkgs^[K].Name)) > 0;
    If Ok Then
    Begin
      View^[NView] := K;
      Inc(NView);
    End;
  End;
  { tri de Shell sur le nom }
  Gap := NView Div 2;
  While Gap > 0 Do
  Begin
    For I := Gap To NView - 1 Do
    Begin
      T := View^[I];
      J := I;
      While (J >= Gap) And (Pkgs^[View^[J - Gap]].Name > Pkgs^[T].Name) Do
      Begin
        View^[J] := View^[J - Gap];
        J := J - Gap;
      End;
      View^[J] := T;
    End;
    Gap := Gap Div 2;
  End;
  If PkgSel >= NView Then PkgSel := NView - 1;
  If (PkgSel < 0) And (NView > 0) Then PkgSel := 0;
End;

{ ==================================================================== }
{ Lecture de la reponse JSON de CONDA                                   }
{ ==================================================================== }

Var
  JB, JLen, JPos, JKind, JDepth : LongInt;
  JStk : Array[0..31] Of String[40];   { cle sous laquelle chaque conteneur s'ouvre }
  JIsObj : Array[0..31] Of Boolean;
  JKey : String[40];
  { objet en cours (list, search) }
  TName, TVer, TSumm : String;
  { action }
  ActOk, ActJson : Boolean;
  ActMsg : String;

Function JCh(P : LongInt) : LongInt;
Begin
  If P < JLen Then JCh := PByt(JB + P)^ Else JCh := 0;
End;

Function HexV(C : LongInt) : LongInt;
Begin
  Case C Of
    48..57 : HexV := C - 48;
    65..70 : HexV := C - 55;
    97..102 : HexV := C - 87;
  Else
    HexV := 0;
  End;
End;

{ chaine JSON a partir de JPos (sur le guillemet) ; UTF-8 -> page 850 }
Function JStr : String;
Var S : String; C, U, K : LongInt;
Procedure Put(V : LongInt);
Begin
  If Length(S) < 255 Then S := S + Chr(V);
End;
Begin
  S := '';
  Inc(JPos);
  While JPos < JLen Do
  Begin
    C := JCh(JPos);
    Inc(JPos);
    If C = 34 Then Break;
    If C = 92 Then
    Begin
      C := JCh(JPos);
      Inc(JPos);
      Case C Of
        110 : Put(10);                 { \n }
        116, 114 : Put(32);            { \t \r }
        117 :
          Begin
            U := 0;
            For K := 0 To 3 Do U := U * 16 + HexV(JCh(JPos + K));
            JPos := JPos + 4;
            Put(UniTo850(U));
          End;
      Else
        Put(C);
      End;
    End
    Else If (C >= $C2) And (C <= $DF) And (JCh(JPos) >= $80) And (JCh(JPos) <= $BF) Then
    Begin
      U := ((C And $1F) Shl 6) Or (JCh(JPos) And $3F);
      Inc(JPos);
      Put(UniTo850(U));
    End
    Else If (C >= $E0) And (C <= $EF) And (JCh(JPos) >= $80) And (JCh(JPos) <= $BF) And
            (JCh(JPos + 1) >= $80) And (JCh(JPos + 1) <= $BF) Then
    Begin
      U := ((C And $0F) Shl 12) Or ((JCh(JPos) And $3F) Shl 6) Or (JCh(JPos + 1) And $3F);
      JPos := JPos + 2;
      Put(UniTo850(U));
    End
    Else Put(C);
  End;
  JStr := S;
End;

Procedure AddEnvPath(P : String);
Var N : String;
Begin
  If NEnv >= MaxEnv Then Exit;
  If (RootPfx <> '') And (UpS(P) = UpS(RootPfx)) Then N := 'base' Else N := BaseOf(P);
  If (NEnv = 0) And (N <> 'base') And (RootPfx = '') Then N := 'base';
  EnvName[NEnv] := N;
  EnvPath[NEnv] := P;
  Inc(NEnv);
End;

{ une valeur simple : D profondeur, CK cle du conteneur, K cle, V valeur }
Procedure JValue(D : LongInt; CK, K, V : String);
Begin
  Case JKind Of
    JK_INFO :
      If D = 1 Then
      Begin
        If K = 'conda_version' Then CondaVer := V
        Else If K = 'root_prefix' Then RootPfx := V
        Else If K = 'platform' Then Platform := V;
      End
      Else If D = 2 Then
      Begin
        If CK = 'envs' Then AddEnvPath(V)
        Else If (CK = 'channels') And (NChanUrl < MaxChan) Then
        Begin
          ChanUrl[NChanUrl] := V;
          Inc(NChanUrl);
        End;
      End;
    JK_LIST :
      If D = 2 Then
      Begin
        If K = 'name' Then TName := V
        Else If K = 'version' Then TVer := V;
      End;
    JK_SEARCH :
      If D = 3 Then
      Begin
        If K = 'name' Then TName := V
        Else If K = 'version' Then TVer := V
        Else If K = 'summary' Then TSumm := V;
      End;
    JK_CHAN :
      If (D = 2) And (CK = 'channels') And (NChanCfg < MaxChan) Then
      Begin
        ChanCfg[NChanCfg] := V;
        Inc(NChanCfg);
      End;
    JK_ACT :
      If D = 1 Then
      Begin
        ActJson := True;
        If K = 'success' Then ActOk := V = 'true'
        Else If K = 'message' Then ActMsg := V
        Else If (K = 'error') And (ActMsg = '') Then ActMsg := V;
      End;
  End;
End;

Procedure JObjStart(D : LongInt);
Begin
  TName := ''; TVer := ''; TSumm := '';
End;

Procedure JObjEnd(D : LongInt);
Var K : LongInt;
Begin
  If TName = '' Then Exit;
  If (JKind = JK_LIST) And (D = 2) Then
  Begin
    K := AddPkg(TName);
    If K >= 0 Then
    Begin
      Pkgs^[K].Inst := True;
      Pkgs^[K].IVer := TVer;
    End;
  End
  Else If (JKind = JK_SEARCH) And (D = 3) Then
  Begin
    K := AddPkg(TName);
    If K >= 0 Then
    Begin
      If (Pkgs^[K].AVer = '') Or (VCmp(TVer, Pkgs^[K].AVer) > 0) Then Pkgs^[K].AVer := TVer;
      If TSumm <> '' Then Pkgs^[K].Summ := TSumm;
    End;
  End;
End;

Procedure JWalk;
Var C : LongInt; S : String;
Begin
  JPos := 0; JDepth := 0; JKey := '';
  { le texte avant le JSON (messages du noyau) est ignore }
  While (JPos < JLen) And (JCh(JPos) <> 123) And (JCh(JPos) <> 91) Do Inc(JPos);
  While JPos < JLen Do
  Begin
    C := JCh(JPos);
    Case C Of
      123, 91 :
        Begin
          If JDepth < 31 Then
          Begin
            Inc(JDepth);
            JStk[JDepth] := JKey;
            JIsObj[JDepth] := C = 123;
          End;
          If C = 123 Then JObjStart(JDepth);
          JKey := '';
          Inc(JPos);
        End;
      125, 93 :
        Begin
          If C = 125 Then JObjEnd(JDepth);
          If JDepth > 0 Then Dec(JDepth);
          JKey := '';
          Inc(JPos);
          If JDepth = 0 Then Exit;
        End;
      34 :
        Begin
          S := JStr;
          While (JPos < JLen) And (JCh(JPos) <= 32) Do Inc(JPos);
          If JCh(JPos) = 58 Then
          Begin
            JKey := Copy(S, 1, 40);
            Inc(JPos);
          End
          Else JValue(JDepth, JStk[JDepth], JKey, S);
        End;
      44 :
        Begin
          If JIsObj[JDepth] Then JKey := '';
          Inc(JPos);
        End;
      45, 48..57, 97..122 :
        Begin
          S := '';
          While (JPos < JLen) And (JCh(JPos) > 32) And (JCh(JPos) <> 44) And (JCh(JPos) <> 125) And
                (JCh(JPos) <> 93) Do
          Begin
            If Length(S) < 60 Then S := S + Chr(JCh(JPos));
            Inc(JPos);
          End;
          JValue(JDepth, JStk[JDepth], JKey, S);
        End;
    Else
      Inc(JPos);
    End;
  End;
End;

{ derniere ligne non vide d'une sortie qui n'est pas du JSON }
Function LastLine : String;
Var K, E : LongInt; S : String;
Begin
  LastLine := '';
  E := JLen;
  While E > 0 Do
  Begin
    While (E > 0) And (JCh(E - 1) <= 32) Do Dec(E);
    K := E;
    While (K > 0) And (JCh(K - 1) <> 10) Do Dec(K);
    S := '';
    While (K < E) And (Length(S) < 200) Do
    Begin
      S := S + Chr(JCh(K));
      Inc(K);
    End;
    S := TrimS(S);
    If S <> '' Then
    Begin
      LastLine := S;
      Exit;
    End;
    E := K;
    If E > 0 Then Dec(E);
  End;
End;

{ ==================================================================== }
{ File des commandes CONDA (executees une a une, sans bloquer PM)       }
{ ==================================================================== }

Var
  JobArgs : Array[0..MaxJob - 1] Of String;
  JobKind : Array[0..MaxJob - 1] Of LongInt;
  NJob : LongInt;
  Busy : Boolean;
  BusyPid, BusyKind, BusyTick : LongInt;
  BusyArgs : String;
  OutF : File;
  ModalDepth : LongInt;
  { demande 210 : debut de la commande (ms), arret demande (Annuler),
    bouton Annuler de la barre d'etat (coordonnees vers le bas) }
  BusyT0 : LongInt;
  Cancelled : Boolean;
  CnX1, CnY1, CnX2, CnY2 : LongInt;
  StatOk : Boolean;                     { la fenetre a deja ete dessinee en entier }
  CW, CH : LongInt;                     { taille de la zone client (dernier dessin) }

Procedure Invalidate;
Begin
  If MainWnd <> 0 Then Dummy := WinInvalidateRect(MainWnd, 0, 0);
End;

{ demande 210 : seulement la barre d'etat (barre de progression, temps
  ecoule). Redessiner toute la fenetre a chaque tic de la minuterie
  (200 ms) occupait le fil de PM plus de 200 ms sur une machine lente :
  le message WM_TIMER suivant etait deja la quand le dessin finissait,
  le fil de PM ne s'arretait plus jamais (PMWIN ne cede le processeur
  qu'a une file vide), CONDA.EXE n'avait plus le processeur et ne
  finissait jamais : ecran fige, pointeur efface, bureau sans reponse. }
Procedure InvalStatus;
Var Rc : Array[0..3] Of LongInt;
Begin
  If MainWnd = 0 Then Exit;
  If Not StatOk Then
  Begin
    Invalidate;
    Exit;
  End;
  { rectangle de PM (origine en bas a gauche) }
  Rc[0] := 0; Rc[1] := 0; Rc[2] := CW; Rc[3] := StH;
  Dummy := WinInvalidateRect(MainWnd, LongInt(@Rc), 0);
End;

Procedure Enqueue(K : LongInt; A : String);
Begin
  If NJob >= MaxJob Then Exit;
  JobKind[NJob] := K;
  JobArgs[NJob] := A;
  Inc(NJob);
End;

Function Ask(Text, Cap : String; Fl : LongInt) : LongInt;
Begin
  Ask := WinMessageBox(HWND_DESKTOP, Frame, Z(Text), Z2(Cap), 0, Fl Or MB_MOVEABLE);
End;

Procedure ParseOutput(Code : LongInt);
Var Sz, Rd, An : LongInt; P : Pointer;
Begin
  JB := 0; JLen := 0; An := 0;
  Assign(OutF, WorkFile);
  Reset(OutF, 1);
  If IOResult = 0 Then
  Begin
    Sz := FileSize(OutF);
    If Sz > 0 Then
    Begin
      An := Sz + 1;
      GetMem(P, An);
      Rd := 0;
      BlockRead(OutF, P^, Sz, Rd);
      JB := LongInt(P); JLen := Rd;
    End;
    Close(OutF);
    If IOResult <> 0 Then ;
  End;
  JKind := BusyKind;
  ActOk := Code = 0; ActJson := False; ActMsg := '';
  If JKind = JK_INFO Then
  Begin
    NEnv := 0; NChanUrl := 0;
    CondaVer := ''; Platform := '';
  End
  Else If JKind = JK_LIST Then
  Begin
    { les paquets de l'environnement precedent ne sont plus installes }
    For Sz := 0 To NPkg - 1 Do
    Begin
      Pkgs^[Sz].Inst := False;
      Pkgs^[Sz].IVer := '';
      Pkgs^[Sz].Mark := 0;
    End;
  End
  Else If JKind = JK_CHAN Then NChanCfg := 0;
  If JLen > 0 Then JWalk;
  If JKind = JK_ACT Then
  Begin
    If ActJson Then
    Begin
      If (ActMsg <> '') And (Code <> 0) Then ActOk := False;
    End
    Else If (Code <> 0) And (JLen > 0) Then ActMsg := LastLine;
    If Not ActOk Then
    Begin
      If ActMsg = '' Then ActMsg := 'CONDA a rendu le code ' + IStr(Code) + '.';
      { les commandes suivantes dependaient de celle-ci }
      NJob := 0;
      Enqueue(JK_INFO, 'info --json');
      Enqueue(JK_LIST, 'list -n ' + CurEnvName + ' --json');
      StatusMsg := 'Echec : conda ' + BusyArgs;
      Dummy := Ask(Copy('conda ' + BusyArgs, 1, 120) + #10#10 + ActMsg, AppName, MB_OK Or MB_ICONERROR);
    End
    Else StatusMsg := 'Termin'#130' : conda ' + BusyArgs;
  End
  Else If JKind = JK_INFO Then
  Begin
    If NEnv = 0 Then AddEnvPath(RootPfx);
    If PendSel <> '' Then
      For Sz := 0 To NEnv - 1 Do
        If EnvName[Sz] = PendSel Then SelEnv := Sz;
    PendSel := '';
    If SelEnv >= NEnv Then SelEnv := 0;
  End
  Else If JKind = JK_SEARCH Then
  Begin
    IndexDone := True;
    Sz := 0;
    For Rd := 0 To NPkg - 1 Do If Pkgs^[Rd].AVer <> '' Then Inc(Sz);
    StatusMsg := 'Index des paquets : ' + IStr(Sz) + ' paquet(s) disponible(s).';
  End;
  If JB <> 0 Then FreeMem(Pointer(JB), An);
  JB := 0; JLen := 0;
End;

Procedure RunNext;
Var K, H, R : LongInt; Res : Array[0..1] Of LongInt; A : String; PL : PLng;
Begin
  If Busy Or (NJob = 0) Then Exit;
  BusyKind := JobKind[0];
  BusyArgs := JobArgs[0];
  For K := 1 To NJob - 1 Do
  Begin
    JobKind[K - 1] := JobKind[K];
    JobArgs[K - 1] := JobArgs[K];
  End;
  Dec(NJob);
  Assign(OutF, WorkFile);
  Rewrite(OutF, 1);
  If IOResult <> 0 Then
  Begin
    NJob := 0;
    StatusMsg := 'Impossible de cr'#130'er ' + WorkFile;
    Invalidate;
    Exit;
  End;
  PL := @OutF;
  H := PL^;
  { arguments : programme, nul, parametres, nul, nul }
  A := CondaExe;
  PutZ(LongInt(@ArgBuf), A);
  K := Length(A) + 1;
  PutZ(LongInt(@ArgBuf) + K, BusyArgs);
  PByt(LongInt(@ArgBuf) + K + Length(BusyArgs) + 1)^ := 0;
  Dummy := SetStdHandle(-11, H);
  Dummy := SetStdHandle(-12, H);
  Res[0] := 0; Res[1] := 0;
  R := DosExecPgm(LongInt(@FailBuf), 64, 2, LongInt(@ArgBuf), 0, LongInt(@Res), Z2(A));
  Dummy := SetStdHandle(-11, 0);
  Dummy := SetStdHandle(-12, 0);
  If R <> 0 Then
  Begin
    Close(OutF);
    If IOResult <> 0 Then ;
    NJob := 0;
    StatusMsg := 'Impossible de lancer ' + A + ' (erreur ' + IStr(R) + ').';
    Invalidate;
    Exit;
  End;
  BusyPid := Res[0];
  Busy := True;
  BusyTick := 0;
  BusyT0 := KTick;
  Cancelled := False;
  Dummy := WinStartTimer(Hab, MainWnd, 1, 200);
  Invalidate;
End;

Procedure SyncScroll; Forward;
Procedure UpdateMenus; Forward;

{ minuterie 1 : CONDA a-t-il fini ? }
Procedure PollJob;
Var Res : Array[0..1] Of LongInt; Pid, R, Code : LongInt;
Begin
  If Not Busy Then
  Begin
    Dummy := WinStopTimer(Hab, MainWnd, 1);
    Exit;
  End;
  Res[0] := 0; Res[1] := 0; Pid := 0;
  R := DosWaitChild(0, 1, LongInt(@Res), LongInt(@Pid), BusyPid);
  If R = 129 Then
  Begin
    Inc(BusyTick);
    { barre d'etat seule (demande 210) }
    If ModalDepth = 0 Then InvalStatus;
    Exit;
  End;
  Busy := False;
  Close(OutF);
  If IOResult <> 0 Then ;
  If Cancelled Then
  Begin
    { commande arretee par Annuler : sa sortie est incomplete ; les
      commandes suivantes en dependaient. Relire l'etat reel. }
    Cancelled := False;
    NJob := 0;
    StatusMsg := 'Annul'#130' : conda ' + BusyArgs;
    Enqueue(JK_INFO, 'info --json');
    Enqueue(JK_LIST, 'list -n ' + CurEnvName + ' --json');
    RunNext;
    UpdateMenus;
    Invalidate;
    Exit;
  End;
  If R <> 0 Then Code := -1
  Else If Res[0] <> 0 Then Code := -1
  Else Code := Res[1];
  ParseOutput(Code);
  If NJob > 0 Then RunNext
  Else
  Begin
    Dummy := WinStopTimer(Hab, MainWnd, 1);
    If StatusMsg = '' Then StatusMsg := 'Pr'#136't.';
  End;
  BuildView;
  SyncScroll;
  UpdateMenus;
  Invalidate;
End;

Procedure Start;
Begin
  RunNext;
  UpdateMenus;
  Invalidate;
End;

{ Annuler (demande 210) : bouton de la barre d'etat, Echap, menu
  Paquets. CONDA.EXE est arrete (DosKillProcess) ; la minuterie voit sa
  fin, puis ZeroConda relit les environnements et les paquets. Comme un
  Ctrl+C dans conda, une installation arretee en cours de route peut
  laisser des fichiers : Actualiser montre ce qui est installe, et
  conda install ou conda remove remet l'environnement en ordre. }
Procedure CancelJob;
Var A : String; P0 : LongInt;
Begin
  If Not Busy Then Exit;
  P0 := BusyPid;
  A := Copy('conda ' + BusyArgs, 1, 120);
  Inc(ModalDepth);
  { (une chaine fait 255 caracteres au plus ; Non par defaut : Echap ou
    Entree ne coupent pas la commande) }
  If Ask('Arr'#136'ter la commande en cours ?'#10#10 + A + #10#10 +
         'L''environnement peut rester incomplet : refaites ensuite l''installation.',
         AppName, MB_YESNO Or MB_ICONQUESTION Or MB_DEFBUTTON2) <> MBID_YES Then
  Begin
    Dec(ModalDepth);
    Exit;
  End;
  Dec(ModalDepth);
  { la commande a pu finir pendant la question (la suivante n'est pas
    arretee) }
  If Not Busy Or (BusyPid <> P0) Then Exit;
  Cancelled := True;
  Dummy := DosKillProcess(1, BusyPid);
  StatusMsg := 'Arr'#136't de conda ' + BusyArgs + '...';
  InvalStatus;
End;

{ ==================================================================== }
{ Lancement des applications (fenetre OS/2 ou programme de PM)          }
{ ==================================================================== }

Procedure GoDir(D : String);
Begin
  If D = '' Then Exit;
  If (Length(D) >= 2) And (D[2] = ':') Then Dummy := DosSetDefaultDisk(Ord(UpCase(D[1])) - 64);
  If (Length(D) > 3) And (D[Length(D)] = '\') Then D := Copy(D, 1, Length(D) - 1);
  Dummy := DosSetCurrentDir(Z(D));
End;

{ Win : fenetre OS/2 (bouclier VIO), sinon nouvelle session plein ecran.
  Les programmes de PM passent par LaunchPm (demande 209). }
Procedure Launch(Prog, Params, Title, Dir : String; Win : Boolean);
Var Res : Array[0..1] Of LongInt; Rc, K, S, Hc : LongInt;
Begin
  If Not FileExists(Prog) Then
  Begin
    Dummy := Ask(Prog + ' est introuvable.', AppName, MB_OK Or MB_ICONERROR);
    Exit;
  End;
  GoDir(Dir);
  PutZ(LongInt(@ArgBuf), Prog);
  K := Length(Prog) + 1;
  PutZ(LongInt(@ArgBuf) + K, Params);
  PByt(LongInt(@ArgBuf) + K + Length(Params) + 1)^ := 0;
  S := KSes(4, Z(Title), 0);
  If S < 0 Then
  Begin
    Dummy := Ask('Trop de sessions : fermez un programme.', AppName, MB_OK Or MB_ICONWARNING);
    Exit;
  End;
  Dummy := KSes(12, S, 0);
  Res[0] := 0; Res[1] := 0;
  Rc := DosExecPgm(LongInt(@FailBuf), 64, 4, LongInt(@ArgBuf), 0, LongInt(@Res), Z2(Prog));
  If Rc <> 0 Then
  Begin
    Dummy := KSes(12, -1, 0);
    Dummy := KSes(17, S, 0);
    Dummy := Ask('Impossible de lancer ' + Prog + ' (erreur ' + IStr(Rc) + ').', AppName, MB_OK Or MB_ICONERROR);
    Exit;
  End;
  If Win Then
  Begin
    If Not ShieldOk Then
    Begin
      Dummy := WinInitShield(Hab, Hmq);
      ShieldOk := True;
    End;
    Hc := 0;
    If WinCreateConsole(HWND_DESKTOP, Z(Title), 1 Or 2 Or (S Shl 8), LongInt(@Hc)) <> 0 Then
      Dummy := KSes(3, S, 0);
  End
  Else Dummy := KSes(3, S, 0);
  StatusMsg := 'Lanc'#130' : ' + Title;
  Invalidate;
End;

{ programme de Presentation Manager (Vitrine Studio Code, Vitrine Studio,
  ZeroCode, Bloc-notes) : lance en arriere-plan dans la session de PM,
  comme le bureau le fait (RunPm de PMSHELL). Demande 209 : il etait lance
  dans une nouvelle session plein ecran, puis ZeroConda basculait sur
  elle (KrnSesCtl 3) : l'ecran passait en mode texte (session vide)
  jusqu'a ce que le programme rejoigne Presentation Manager (KrnSesCtl 5
  de WinCreateMsgQueue), qui reprenait l'ecran : un eclair d'ecran a
  chaque Lancer. }
Procedure LaunchPm(Prog, Title : String);
Var Res : Array[0..1] Of LongInt; Rc : LongInt;
Begin
  If Not FileExists(Prog) Then
  Begin
    Dummy := Ask(Prog + ' est introuvable.', AppName, MB_OK Or MB_ICONERROR);
    Exit;
  End;
  { arguments : programme, nul, (pas de parametres) nul, nul }
  PutZ(LongInt(@ArgBuf), Prog);
  PByt(LongInt(@ArgBuf) + Length(Prog) + 1)^ := 0;
  PByt(LongInt(@ArgBuf) + Length(Prog) + 2)^ := 0;
  Res[0] := 0; Res[1] := 0;
  Rc := DosExecPgm(LongInt(@FailBuf), 64, 4, LongInt(@ArgBuf), 0, LongInt(@Res), Z2(Prog));
  If Rc <> 0 Then
  Begin
    Dummy := Ask('Impossible de lancer ' + Prog + ' (erreur ' + IStr(Rc) + ').', AppName, MB_OK Or MB_ICONERROR);
    Exit;
  End;
  StatusMsg := 'Lanc'#130' : ' + Title;
  Invalidate;
End;

Function CmdExe : String;
Var S : String;
Begin
  S := EnvVar('COMSPEC');
  If (S = '') Or Not FileExists(S) Then S := 'C:\CMD.EXE';
  CmdExe := S;
End;

Const
  SysPython = 'C:\PYTHON3.EXE';

{ Python de l'environnement : le paquet python (lanceur <env>\python.exe),
  sinon le Python 3 du systeme }
Function EnvHasPython : Boolean;
Begin
  EnvHasPython := Installed('python');
End;

{ invite de commandes dans l'environnement (CONDA activate), Py : puis python.
  Demande 208 : la tuile Python 3 est affichee des que C:\PYTHON3.EXE
  existe, mais Lancer refusait quand le paquet conda python n'etait pas
  dans l'environnement (cas de base sur un systeme neuf) : "Python n'est
  pas installe", alors que Python 3 se lance du bureau. Le paquet python
  d'OS2-Zero n'est qu'un lanceur de C:\PYTHON3.EXE ; conda activate place
  deja les paquets de l'environnement (Lib\site-packages) dans
  PYTHONPATH. Sans le paquet, ZeroConda lance donc le Python 3 du systeme
  dans l'invite ou l'environnement est active : les paquets installes
  dans l'environnement sont importables de la meme facon. Le titre de la
  fenetre, la tuile et la barre d'etat disent "Python 3 du systeme". }
Procedure OpenPrompt(Py : Boolean);
Var P, T : String; Sys : Boolean;
Begin
  If Not HaveConda Then Exit;
  Sys := Py And Not EnvHasPython;
  If Sys And Not FileExists(SysPython) Then
  Begin
    Dummy := Ask('Python n''est pas install'#130' dans l''environnement ' + CurEnvName + ', et ' + SysPython +
                 ' est absent.'#10#10 +
                 'Choisissez le paquet python dans la page Environnements (filtre Non install'#130's), puis Appliquer.',
                 AppName, MB_OK Or MB_ICONINFO);
    Exit;
  End;
  P := '/K ' + CondaExe + ' activate ' + CurEnvName;
  If Sys Then
  Begin
    P := P + ' & ' + SysPython;
    T := 'Python 3 du syst'#138'me (' + CurEnvName + ')';
  End
  Else If Py Then
  Begin
    P := P + ' & python';
    T := 'Python 3 (' + CurEnvName + ')';
  End
  Else T := 'Invite CMD.EXE (' + CurEnvName + ')';
  { le dossier de l'environnement est le dossier courant : PYTHONPATH est
    ecrit sans unite par CONDA }
  Launch(CmdExe, P, T, CurEnvPath, True);
  If Sys And (Copy(StatusMsg, 1, 5) = 'Lanc'#130) Then
    StatusMsg := 'Lanc'#130' : Python 3 du syst'#138'me (pas de paquet python dans ' + CurEnvName + ')';
End;

{ ==================================================================== }
{ Applications de l'Accueil                                             }
{ ==================================================================== }

Function TileName(K : LongInt) : String;
Begin
  Case K Of
    0 : TileName := 'Invite CMD.EXE';
    1 : TileName := 'Python 3';
    2 : TileName := 'Vitrine Studio Code';
    3 : TileName := 'Vitrine Studio';
    4 : TileName := 'ZeroCode';
  Else
    TileName := 'Bloc-notes';
  End;
End;

Function TileProg(K : LongInt) : String;
Begin
  Case K Of
    0 : TileProg := 'C:\CMD.EXE';
    1 : TileProg := 'C:\PYTHON3.EXE';
    2 : TileProg := 'C:\CODE.EXE';
    3 : TileProg := 'C:\DEVENV.EXE';
    4 : TileProg := 'C:\ZEROCODE.EXE';
  Else
    TileProg := 'C:\NOTEPAD.EXE';
  End;
End;

Function TileDesc(K, L : LongInt) : String;
Var S : String;
Begin
  Case K * 2 + L Of
    0 : S := 'Invite de commandes';
    1 : S := 'env. activ'#130;
    2 : If EnvHasPython Then S := 'Interpr'#130'teur Python' Else S := 'Python 3 du syst'#138'me';
    3 : If EnvHasPython Then S := 'de l''environnement' Else S := 'sans paquet python';
    4 : S := 'Editeur de code :';
    5 : S := 'Python, Pascal, C';
    6 : S := 'Environnement de';
    7 : S := 'd'#130'veloppement';
    8 : S := 'Agent de';
    9 : S := 'programmation';
    10 : S := 'Editeur de texte';
  Else
    S := 'simple';
  End;
  TileDesc := S;
End;

Function TileShown(K : LongInt) : Boolean;
Begin
  TileShown := FileExists(TileProg(K));
End;

Procedure LaunchTile(K : LongInt);
Begin
  Case K Of
    0 : OpenPrompt(False);
    1 : OpenPrompt(True);
  Else
    { programmes de PM : pas de session plein ecran (demande 209) }
    LaunchPm(TileProg(K), TileName(K));
  End;
End;

{ ==================================================================== }
{ Dessin : primitives (coordonnees vers le bas depuis le haut)          }
{ ==================================================================== }

Const
  MaxZ = 96;

Var
  PaintH, NRowsV, ListX, ListY, ListW : LongInt;
  NZ : LongInt;
  ZX1, ZY1, ZX2, ZY2, ZId : Array[0..MaxZ - 1] Of LongInt;

Procedure AddZone(X1, Y1, X2, Y2, Id : LongInt);
Begin
  If NZ >= MaxZ Then Exit;
  ZX1[NZ] := X1; ZY1[NZ] := Y1; ZX2[NZ] := X2; ZY2[NZ] := Y2; ZId[NZ] := Id;
  Inc(NZ);
End;

Function ZoneAt(X, Y : LongInt) : LongInt;
Var K : LongInt;
Begin
  ZoneAt := 0;
  For K := NZ - 1 DownTo 0 Do
    If (X >= ZX1[K]) And (X < ZX2[K]) And (Y >= ZY1[K]) And (Y < ZY2[K]) Then
    Begin
      ZoneAt := ZId[K];
      Exit;
    End;
End;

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

Procedure Frame1(Hps, X1, Y1, X2, Y2, C : LongInt);
Begin
  Line(Hps, X1, Y1, X2 - 1, Y1, C);
  Line(Hps, X1, Y2 - 1, X2 - 1, Y2 - 1, C);
  Line(Hps, X1, Y1, X1, Y2 - 1, C);
  Line(Hps, X2 - 1, Y1, X2 - 1, Y2 - 1, C);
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
Var P : Array[0..1] Of LongInt; K : LongInt;
Begin
  If S = '' Then Exit;
  For K := 1 To Length(S) Do
    If Ord(S[K]) >= 128 Then S[K] := Chr(PmChar(Ord(S[K])))
    Else If Ord(S[K]) < 32 Then S[K] := ' ';
  PutZ(LongInt(@TxtBuf), S);
  Dummy := GpiSetColor(Hps, C);
  P[0] := X; P[1] := PaintH - Y - 12;
  Dummy := GpiCharStringAt(Hps, LongInt(@P[0]), Length(S), LongInt(@TxtBuf));
End;

{ texte en gras (deux passes decalees d'un point) }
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

{ disque plein, une ligne par rangee }
Procedure Disc(Hps, X, Y, R, C : LongInt);
Var Dy, W : LongInt;
Begin
  For Dy := -R To R Do
  Begin
    W := 0;
    While (W + 1) * (W + 1) + Dy * Dy <= R * R + R Do Inc(W);
    Line(Hps, X - W, Y + Dy, X + W, Y + Dy, C);
  End;
End;

{ bouton dessine ; Id : commande au clic (0 : grise) }
Procedure Btn(Hps, X, Y, W, H : LongInt; S : String; Id : LongInt);
Var C : LongInt;
Begin
  Bar(Hps, X, Y, X + W, Y + H, ClrFace);
  Frame1(Hps, X - 1, Y - 1, X + W + 1, Y + H + 1, ClrBlack);
  Bevel(Hps, X, Y, X + W, Y + H, True);
  If Id <> 0 Then C := ClrBlack Else C := ClrGray;
  Txt(Hps, X + (W - Length(S) * ChW) Div 2, Y + (H - 16) Div 2, S, C);
  If Id <> 0 Then AddZone(X, Y, X + W, Y + H, Id);
End;

{ logo : anneau vert et point (un serpent enroule, style libre) }
Procedure Logo(Hps, X, Y, R : LongInt);
Begin
  Disc(Hps, X, Y, R, ClrGreen);
  Disc(Hps, X, Y, R - 3, ClrFace);
  Disc(Hps, X, Y, R - 6, ClrLime);
  Disc(Hps, X, Y, R - 8, ClrGreen);
  Bar(Hps, X + R - 4, Y - 2, X + R + 1, Y + 1, ClrFace);
  Disc(Hps, X + R - 3, Y - 4, 1, ClrBlack);
End;

{ icone d'une tuile (32 x 32, coin haut gauche X, Y) }
Procedure TileIcon(Hps, K, X, Y : LongInt);
Begin
  Case K Of
    0 :
      Begin
        Bar(Hps, X, Y, X + 32, Y + 28, ClrBlack);
        Frame1(Hps, X, Y, X + 32, Y + 28, ClrGray);
        Bar(Hps, X + 1, Y + 1, X + 31, Y + 5, ClrNavy);
        Txt(Hps, X + 2, Y + 9, 'C:\>', ClrWhite);
        Bar(Hps, X + 4, Y + 24, X + 10, Y + 26, ClrLime);
      End;
    1 :
      Begin
        { deux serpents stylises bleu et jaune }
        Bar(Hps, X + 6, Y + 2, X + 20, Y + 16, ClrBlue);
        Bar(Hps, X + 2, Y + 10, X + 16, Y + 18, ClrBlue);
        Bar(Hps, X + 12, Y + 14, X + 26, Y + 30, ClrYellow);
        Bar(Hps, X + 16, Y + 14, X + 30, Y + 22, ClrYellow);
        Bar(Hps, X + 9, Y + 5, X + 11, Y + 7, ClrWhite);
        Bar(Hps, X + 21, Y + 25, X + 23, Y + 27, ClrWhite);
      End;
    2 :
      Begin
        { ruban bleu de l'editeur de code }
        Bar(Hps, X + 20, Y + 1, X + 30, Y + 31, ClrBlue);
        Line(Hps, X + 2, Y + 10, X + 20, Y + 24, ClrNavy);
        Line(Hps, X + 2, Y + 11, X + 20, Y + 25, ClrNavy);
        Line(Hps, X + 2, Y + 22, X + 20, Y + 8, ClrNavy);
        Line(Hps, X + 2, Y + 21, X + 20, Y + 7, ClrNavy);
        Bar(Hps, X + 1, Y + 12, X + 5, Y + 20, ClrNavy);
      End;
    3 :
      Begin
        Bar(Hps, X + 1, Y + 1, X + 31, Y + 31, ClrPurple);
        Disc(Hps, X + 10, Y + 16, 6, ClrWhite);
        Disc(Hps, X + 22, Y + 16, 6, ClrWhite);
        Disc(Hps, X + 10, Y + 16, 3, ClrPurple);
        Disc(Hps, X + 22, Y + 16, 3, ClrPurple);
      End;
    4 :
      Begin
        Bar(Hps, X + 1, Y + 2, X + 26, Y + 25, ClrBlack);
        Bar(Hps, X + 2, Y + 3, X + 25, Y + 6, ClrNavy);
        Line(Hps, X + 4, Y + 9, X + 7, Y + 12, ClrLime);
        Line(Hps, X + 7, Y + 12, X + 4, Y + 15, ClrLime);
        Line(Hps, X + 9, Y + 15, X + 14, Y + 15, ClrWhite);
        Bar(Hps, X + 16, Y + 20, X + 31, Y + 31, ClrWhite);
        Frame1(Hps, X + 16, Y + 20, X + 31, Y + 31, ClrBlack);
      End;
  Else
    Begin
      Bar(Hps, X + 4, Y + 1, X + 28, Y + 31, ClrWhite);
      Frame1(Hps, X + 4, Y + 1, X + 28, Y + 31, ClrBlack);
      Bar(Hps, X + 4, Y + 1, X + 28, Y + 5, ClrTeal);
      Line(Hps, X + 8, Y + 10, X + 24, Y + 10, ClrGray);
      Line(Hps, X + 8, Y + 15, X + 24, Y + 15, ClrGray);
      Line(Hps, X + 8, Y + 20, X + 20, Y + 20, ClrGray);
    End;
  End;
End;

{ ==================================================================== }
{ Dessin des pages                                                      }
{ ==================================================================== }

Procedure Layout;
Var Rc : Array[0..3] Of LongInt; Y0 : LongInt;
Begin
  Rc[2] := 0; Rc[3] := 0;
  Dummy := WinQueryWindowRect(MainWnd, LongInt(@Rc));
  CW := Rc[2]; CH := Rc[3];
  ListX := NavW + EnvColW + 16;
  ListW := CW - ListX - SbW - 8;
  ListY := TopH + 62;
  NRowsV := MaxI(1, (CH - StH - ListY - 40) Div RowH);
  If Panel = 1 Then
  Begin
    { zone de recherche (coordonnees de PM : origine en bas) }
    Y0 := CH - (TopH + 10) - 22;
    Dummy := WinSetWindowPos(SrchEf, HWND_TOP, CW - 8 - 128, Y0, 128, 20, SWP_MOVE Or SWP_SIZE Or SWP_SHOW);
    Dummy := WinSetWindowPos(VSb, HWND_TOP, CW - 8 - SbW, CH - ListY - NRowsV * RowH, SbW, NRowsV * RowH,
                             SWP_MOVE Or SWP_SIZE Or SWP_SHOW);
  End
  Else
  Begin
    Dummy := WinSetWindowPos(SrchEf, HWND_TOP, 0, 0, 0, 0, SWP_HIDE);
    Dummy := WinSetWindowPos(VSb, HWND_TOP, 0, 0, 0, 0, SWP_HIDE);
  End;
End;

Procedure SyncScroll;
Var N : LongInt;
Begin
  If VSb = 0 Then Exit;
  N := MaxI(0, NView - NRowsV);
  If PkgTop > N Then PkgTop := N;
  If PkgTop < 0 Then PkgTop := 0;
  Dummy := WinSendMsg(VSb, SBM_SETSCROLLBAR, PkgTop, Mk2(0, N));
  Dummy := WinSendMsg(VSb, SBM_SETTHUMBSIZE, Mk2(MinI(NRowsV, MaxI(1, NView)), MaxI(1, NView)), 0);
End;

Function FilterName(F : LongInt) : String;
Begin
  Case F Of
    0 : FilterName := 'Install'#130's';
    1 : FilterName := 'Non install'#130's';
    2 : FilterName := 'Mises '#133' jour';
  Else
    FilterName := 'Tous';
  End;
End;

Procedure PaintNav(Hps : LongInt);
Var K, Y, C : LongInt; S : String;
Begin
  Bar(Hps, 0, TopH, NavW, CH - StH, ClrFace);
  Line(Hps, NavW, TopH, NavW, CH - StH - 1, ClrShadow);
  Line(Hps, NavW + 1, TopH, NavW + 1, CH - StH - 1, ClrHi);
  For K := 0 To 2 Do
  Begin
    Y := TopH + 10 + K * 40;
    Case K Of
      0 : S := 'Accueil';
      1 : S := 'Environnements';
    Else
      S := 'Canaux';
    End;
    If Panel = K Then
    Begin
      Bar(Hps, 6, Y, NavW - 6, Y + 32, ClrNavy);
      C := ClrWhite;
    End
    Else
    Begin
      Bevel(Hps, 6, Y, NavW - 6, Y + 32, True);
      C := ClrBlack;
    End;
    { petite icone }
    Case K Of
      0 :
        Begin
          Bar(Hps, 11, Y + 14, 23, Y + 26, ClrDRed);
          Line(Hps, 9, Y + 15, 17, Y + 7, ClrDRed);
          Line(Hps, 17, Y + 7, 25, Y + 15, ClrDRed);
        End;
      1 :
        Begin
          Bar(Hps, 10, Y + 8, 24, Y + 13, ClrGreen);
          Bar(Hps, 10, Y + 15, 24, Y + 20, ClrTeal);
          Bar(Hps, 10, Y + 22, 24, Y + 27, ClrOlive);
        End;
    Else
      Begin
        Disc(Hps, 17, Y + 16, 7, ClrBlue);
        Disc(Hps, 17, Y + 16, 4, ClrCyan);
      End;
    End;
    If Length(S) > 9 Then
    Begin
      Txt(Hps, 30, Y + 1, 'Environ-', C);
      Txt(Hps, 30, Y + 15, 'nements', C);
    End
    Else Txt(Hps, 30, Y + 8, S, C);
    AddZone(6, Y, NavW - 6, Y + 32, CM_HOME + K);
  End;
  { pied : version de conda }
  Txt(Hps, 8, CH - StH - 40, 'conda', ClrGray);
  If CondaVer <> '' Then Txt(Hps, 8, CH - StH - 22, CondaVer, ClrGray);
End;

Procedure PaintTop(Hps : LongInt);
Var S : String;
Begin
  Bar(Hps, 0, 0, CW, TopH, ClrFace);
  Logo(Hps, 18, 16, 11);
  TxtB(Hps, 36, 8, 'ZeroConda', ClrGreen);
  Txt(Hps, 120, 8, 'Navigator', ClrGray);
  S := 'Environnement : ' + CurEnvName;
  Txt(Hps, CW - 8 - Length(S) * ChW, 8, S, ClrNavy);
  Line(Hps, 0, TopH - 2, CW - 1, TopH - 2, ClrShadow);
  Line(Hps, 0, TopH - 1, CW - 1, TopH - 1, ClrHi);
End;

{ barre d'etat. Pendant une commande (demande 210) : la commande, le
  temps ecoule, le bouton Annuler et la barre de progression qui va et
  vient ; seule cette bande est redessinee a chaque tic de la minuterie }
Procedure PaintStatus(Hps : LongInt);
Var S, T : String; K, X : LongInt;
Begin
  Bar(Hps, 0, CH - StH, CW, CH, ClrFace);
  Bevel(Hps, 2, CH - StH + 2, CW - 2, CH - 2, False);
  CnX1 := 0; CnY1 := 0; CnX2 := 0; CnY2 := 0;
  If Busy Then
  Begin
    If Cancelled Then S := StatusMsg Else S := 'conda ' + BusyArgs;
    { barre de progression qui va et vient }
    K := (BusyTick Mod 20);
    If K >= 10 Then K := 20 - K;
    Bar(Hps, CW - 90, CH - StH + 6, CW - 10, CH - 6, ClrWhite);
    Bar(Hps, CW - 88 + K * 6, CH - StH + 7, CW - 88 + K * 6 + 16, CH - 7, ClrNavy);
    { bouton Annuler }
    CnX1 := CW - 172; CnY1 := CH - StH + 3; CnX2 := CW - 100; CnY2 := CH - 3;
    Bar(Hps, CnX1, CnY1, CnX2, CnY2, ClrFace);
    Bevel(Hps, CnX1, CnY1, CnX2, CnY2, True);
    If Cancelled Then K := ClrGray Else K := ClrBlack;
    Txt(Hps, CnX1 + (CnX2 - CnX1 - 7 * ChW) Div 2, CnY1 + 1, 'Annuler', K);
    { temps ecoule }
    T := IStr((KTick - BusyT0) Div 1000) + ' s';
    X := CnX1 - 6 - Length(T) * ChW;
    Txt(Hps, X, CH - StH + 4, T, ClrNavy);
    Txt(Hps, 8, CH - StH + 4, Fit(S, X - 16), ClrBlack);
  End
  Else Txt(Hps, 8, CH - StH + 4, Fit(StatusMsg, CW - 16), ClrBlack);
End;

Procedure PaintHome(Hps : LongInt);
Var X0, W, K, N, X, Y, TW, TH : LongInt; S : String;
Begin
  X0 := NavW + 12;
  W := CW - X0 - 10;
  Txt(Hps, X0, TopH + 12, 'Applications de', ClrBlack);
  S := CurEnvName;
  X := X0 + 17 * ChW;
  Bar(Hps, X, TopH + 8, X + 160, TopH + 30, ClrWhite);
  Bevel(Hps, X, TopH + 8, X + 160, TopH + 30, False);
  Txt(Hps, X + 6, TopH + 11, Fit(S, 128), ClrBlack);
  Bar(Hps, X + 140, TopH + 10, X + 158, TopH + 28, ClrFace);
  Bevel(Hps, X + 140, TopH + 10, X + 158, TopH + 28, True);
  Line(Hps, X + 144, TopH + 16, X + 153, TopH + 16, ClrBlack);
  Line(Hps, X + 145, TopH + 17, X + 152, TopH + 17, ClrBlack);
  Line(Hps, X + 146, TopH + 18, X + 151, TopH + 18, ClrBlack);
  Line(Hps, X + 147, TopH + 19, X + 150, TopH + 19, ClrBlack);
  Line(Hps, X + 148, TopH + 20, X + 149, TopH + 20, ClrBlack);
  AddZone(X, TopH + 8, X + 160, TopH + 30, ZB_ENVBOX);
  Btn(Hps, X + 172, TopH + 8, 100, 22, 'Actualiser', CM_REFRESH);
  { tuiles : trois par rangee }
  TW := (W - 20) Div 3;
  TH := 124;
  N := 0;
  For K := 0 To NTiles - 1 Do
    If TileShown(K) Then
    Begin
      X := X0 + (N Mod 3) * (TW + 10);
      Y := TopH + 42 + (N Div 3) * (TH + 10);
      If Y + TH < CH - StH Then
      Begin
        Bar(Hps, X, Y, X + TW, Y + TH, ClrWhite);
        Frame1(Hps, X, Y, X + TW, Y + TH, ClrShadow);
        TileIcon(Hps, K, X + (TW - 32) Div 2, Y + 6);
        S := TileName(K);
        TxtB(Hps, X + (TW - Length(S) * ChW) Div 2, Y + 42, Fit(S, TW - 4), ClrBlack);
        S := TileDesc(K, 0);
        Txt(Hps, X + (TW - Length(S) * ChW) Div 2, Y + 60, Fit(S, TW - 4), ClrGray);
        S := TileDesc(K, 1);
        Txt(Hps, X + (TW - Length(S) * ChW) Div 2, Y + 76, Fit(S, TW - 4), ClrGray);
        Btn(Hps, X + (TW - 76) Div 2, Y + TH - 28, 76, 22, 'Lancer', ZB_TILE + K);
      End;
      Inc(N);
    End;
  If Not HaveConda Then
    Txt(Hps, X0, CH - StH - 24, CondaExe + ' est introuvable.', ClrRed);
End;

{ case d'un paquet a X, Y (14 x 14) }
Procedure MarkBox(Hps, X, Y, K : LongInt);
Begin
  Bar(Hps, X, Y, X + 14, Y + 14, ClrWhite);
  Frame1(Hps, X, Y, X + 14, Y + 14, ClrShadow);
  Case Pkgs^[K].Mark Of
    1 :
      Begin
        { installer : fleche verte vers le bas }
        Bar(Hps, X + 5, Y + 2, X + 9, Y + 8, ClrGreen);
        Line(Hps, X + 2, Y + 7, X + 7, Y + 12, ClrGreen);
        Line(Hps, X + 3, Y + 7, X + 7, Y + 11, ClrGreen);
        Line(Hps, X + 12, Y + 7, X + 7, Y + 12, ClrGreen);
        Line(Hps, X + 11, Y + 7, X + 7, Y + 11, ClrGreen);
        Line(Hps, X + 4, Y + 8, X + 10, Y + 8, ClrGreen);
      End;
    2 :
      Begin
        { retirer : croix rouge }
        Line(Hps, X + 3, Y + 3, X + 11, Y + 11, ClrRed);
        Line(Hps, X + 4, Y + 3, X + 11, Y + 10, ClrRed);
        Line(Hps, X + 11, Y + 3, X + 3, Y + 11, ClrRed);
        Line(Hps, X + 10, Y + 3, X + 3, Y + 10, ClrRed);
      End;
    3 :
      Begin
        { mettre a jour : fleche bleue vers le haut }
        Bar(Hps, X + 5, Y + 6, X + 9, Y + 12, ClrBlue);
        Line(Hps, X + 2, Y + 7, X + 7, Y + 2, ClrBlue);
        Line(Hps, X + 3, Y + 7, X + 7, Y + 3, ClrBlue);
        Line(Hps, X + 12, Y + 7, X + 7, Y + 2, ClrBlue);
        Line(Hps, X + 11, Y + 7, X + 7, Y + 3, ClrBlue);
        Line(Hps, X + 4, Y + 6, X + 10, Y + 6, ClrBlue);
      End;
  Else
    If Pkgs^[K].Inst Then
    Begin
      { installe : coche }
      Line(Hps, X + 3, Y + 7, X + 6, Y + 10, ClrGreen);
      Line(Hps, X + 3, Y + 8, X + 6, Y + 11, ClrGreen);
      Line(Hps, X + 6, Y + 10, X + 11, Y + 3, ClrGreen);
      Line(Hps, X + 6, Y + 11, X + 11, Y + 4, ClrGreen);
    End;
  End;
End;

Procedure PaintEnvs(Hps : LongInt);
Var X0, K, Y, R, I, NC, C, XV, XS, Fg : LongInt; S : String;
Begin
  { colonne des environnements }
  X0 := NavW + 8;
  Txt(Hps, X0, TopH + 6, 'Environnements', ClrBlack);
  Bar(Hps, X0, TopH + 26, X0 + EnvColW, CH - StH - 72, ClrWhite);
  Bevel(Hps, X0 - 1, TopH + 25, X0 + EnvColW + 1, CH - StH - 71, False);
  For K := 0 To NEnv - 1 Do
  Begin
    Y := TopH + 28 + K * 20;
    If Y + 20 > CH - StH - 72 Then Break;
    If K = SelEnv Then
    Begin
      If Focus = 0 Then Bar(Hps, X0 + 1, Y, X0 + EnvColW - 1, Y + 20, ClrNavy)
      Else Bar(Hps, X0 + 1, Y, X0 + EnvColW - 1, Y + 20, ClrGray);
      Fg := ClrWhite;
    End
    Else Fg := ClrBlack;
    Disc(Hps, X0 + 9, Y + 10, 4, ClrGreen);
    If K = SelEnv Then Disc(Hps, X0 + 9, Y + 10, 2, ClrLime);
    Txt(Hps, X0 + 18, Y + 2, Fit(EnvName[K], EnvColW - 22), Fg);
    AddZone(X0, Y, X0 + EnvColW, Y + 20, PM_ENV + 500 + K);
  End;
  { boutons Creer, Cloner, Importer, Supprimer (2 x 2) }
  Y := CH - StH - 64;
  Btn(Hps, X0, Y, 72, 24, 'Cr'#130'er', CM_ENVNEW);
  Btn(Hps, X0 + 78, Y, 72, 24, 'Cloner', CM_ENVCLONE);
  Btn(Hps, X0, Y + 30, 72, 24, 'Importer', CM_ENVIMPORT);
  If CurEnvName = 'base' Then Btn(Hps, X0 + 78, Y + 30, 72, 24, 'Supprimer', 0)
  Else Btn(Hps, X0 + 78, Y + 30, 72, 24, 'Supprimer', CM_ENVDEL);
  { paquets : filtre, recherche (zone de saisie de PM) }
  Y := TopH + 10;
  S := FilterName(Filter);
  Bar(Hps, ListX, Y, ListX + 130, Y + 22, ClrWhite);
  Bevel(Hps, ListX, Y, ListX + 130, Y + 22, False);
  Txt(Hps, ListX + 6, Y + 3, S, ClrBlack);
  Bar(Hps, ListX + 110, Y + 2, ListX + 128, Y + 20, ClrFace);
  Bevel(Hps, ListX + 110, Y + 2, ListX + 128, Y + 20, True);
  For I := 0 To 4 Do Line(Hps, ListX + 114 + I, Y + 8 + I, ListX + 123 - I, Y + 8 + I, ClrBlack);
  AddZone(ListX, Y, ListX + 130, Y + 22, ZB_FILTER);
  { loupe devant la zone de recherche }
  Disc(Hps, CW - 152, Y + 9, 5, ClrBlack);
  Disc(Hps, CW - 152, Y + 9, 3, ClrWhite);
  Line(Hps, CW - 148, Y + 13, CW - 143, Y + 18, ClrBlack);
  Line(Hps, CW - 147, Y + 13, CW - 142, Y + 18, ClrBlack);
  { en-tete des colonnes }
  Y := ListY - 22;
  NC := (ListW - 22) Div ChW;
  XV := ListX + 22 + MinI(12, NC Div 3) * ChW;
  XS := XV + 9 * ChW;
  Bar(Hps, ListX, Y, ListX + ListW, Y + 20, ClrFace);
  Bevel(Hps, ListX, Y, ListX + ListW, Y + 20, True);
  Txt(Hps, ListX + 22, Y + 2, 'Nom', ClrBlack);
  Txt(Hps, XV, Y + 2, 'Version', ClrBlack);
  Txt(Hps, XS, Y + 2, 'Description', ClrBlack);
  { lignes }
  Bar(Hps, ListX, ListY, ListX + ListW, ListY + NRowsV * RowH, ClrWhite);
  For R := 0 To NRowsV - 1 Do
  Begin
    I := PkgTop + R;
    If I >= NView Then Break;
    K := View^[I];
    Y := ListY + R * RowH;
    If I = PkgSel Then
    Begin
      If Focus = 1 Then C := ClrNavy Else C := ClrGray;
      Bar(Hps, ListX + 18, Y, ListX + ListW, Y + RowH, C);
      Fg := ClrWhite;
    End
    Else Fg := ClrBlack;
    MarkBox(Hps, ListX + 2, Y + 2, K);
    AddZone(ListX, Y, ListX + 18, Y + RowH, PM_MARK0 + 100 + R);
    Txt(Hps, ListX + 22, Y + 1, Fit(Pkgs^[K].Name, XV - ListX - 24), Fg);
    If Pkgs^[K].Inst Then
    Begin
      S := Pkgs^[K].IVer;
      If PkgUpd(K) Then
      Begin
        If I <> PkgSel Then C := ClrBlue Else C := ClrYellow;
        Txt(Hps, XV, Y + 1, Fit(S, 8 * ChW), C);
      End
      Else Txt(Hps, XV, Y + 1, Fit(S, 8 * ChW), Fg);
    End
    Else
    Begin
      If I <> PkgSel Then C := ClrGray Else C := ClrWhite;
      Txt(Hps, XV, Y + 1, Fit(Pkgs^[K].AVer, 8 * ChW), C);
    End;
    Txt(Hps, XS, Y + 1, Fit(Pkgs^[K].Summ, ListX + ListW - XS - 2), Fg);
    AddZone(ListX + 18, Y, ListX + ListW, Y + RowH, PM_MARK0 + 400 + R);
  End;
  Bevel(Hps, ListX - 1, ListY - 1, ListX + ListW + 1, ListY + NRowsV * RowH + 1, False);
  If (NView = 0) And Not Busy Then
  Begin
    If NPkg = 0 Then S := 'Aucun paquet.' Else S := 'Aucun paquet dans ce filtre.';
    Txt(Hps, ListX + 22, ListY + 4, S, ClrGray);
  End;
  { pied : nombre de paquets, Appliquer, Effacer }
  Y := ListY + NRowsV * RowH + 8;
  K := NMarks;
  If K > 0 Then S := 'Marqu'#130's : ' + IStr(K) Else S := IStr(NView) + ' paquet(s)';
  Txt(Hps, ListX, Y + 4, S, ClrBlack);
  If (K > 0) And Not Busy Then
  Begin
    Btn(Hps, ListX + ListW - 186, Y, 90, 24, 'Appliquer', CM_APPLY);
    Btn(Hps, ListX + ListW - 90, Y, 90, 24, 'Effacer', CM_CLEAR);
  End
  Else
  Begin
    Btn(Hps, ListX + ListW - 186, Y, 90, 24, 'Appliquer', 0);
    Btn(Hps, ListX + ListW - 90, Y, 90, 24, 'Effacer', 0);
  End;
End;

Procedure PaintChans(Hps : LongInt);
Var X0, W, K, Y, Fg : LongInt; S : String;
Begin
  X0 := NavW + 12;
  W := CW - X0 - 10;
  TxtB(Hps, X0, TopH + 6, 'Canaux du fichier .condarc', ClrBlack);
  Bar(Hps, X0, TopH + 26, X0 + W - 160, TopH + 26 + 5 * 20 + 4, ClrWhite);
  Bevel(Hps, X0 - 1, TopH + 25, X0 + W - 159, TopH + 26 + 5 * 20 + 5, False);
  For K := 0 To NChanCfg - 1 Do
  Begin
    If K >= 5 Then Break;
    Y := TopH + 28 + K * 20;
    If K = SelChan Then
    Begin
      Bar(Hps, X0 + 1, Y, X0 + W - 161, Y + 20, ClrNavy);
      Fg := ClrWhite;
    End
    Else Fg := ClrBlack;
    Txt(Hps, X0 + 6, Y + 2, Fit(ChanCfg[K], W - 172), Fg);
    AddZone(X0, Y, X0 + W - 160, Y + 20, PM_ENV + 900 + K);
  End;
  Btn(Hps, X0 + W - 150, TopH + 26, 150, 24, 'Ajouter...', CM_CHADD);
  If (SelChan >= 0) And (SelChan < NChanCfg) Then Btn(Hps, X0 + W - 150, TopH + 56, 150, 24, 'Retirer', CM_CHDEL)
  Else Btn(Hps, X0 + W - 150, TopH + 56, 150, 24, 'Retirer', 0);
  Btn(Hps, X0 + W - 150, TopH + 86, 150, 24, 'Recharger l''index', CM_INDEX);
  Y := TopH + 142;
  TxtB(Hps, X0, Y, 'Adresses consult'#130'es (conda info)', ClrBlack);
  Bar(Hps, X0, Y + 20, X0 + W, Y + 20 + 4 * 18 + 4, ClrWhite);
  Bevel(Hps, X0 - 1, Y + 19, X0 + W + 1, Y + 20 + 4 * 18 + 5, False);
  For K := 0 To NChanUrl - 1 Do
  Begin
    If K >= 4 Then Break;
    Txt(Hps, X0 + 6, Y + 22 + K * 18, Fit(ChanUrl[K], W - 12), ClrNavy);
  End;
  Y := Y + 20 + 4 * 18 + 12;
  Txt(Hps, X0, Y, Fit('"defaults" d'#130'signe le canal local "zero"', W), ClrBlack);
  Txt(Hps, X0, Y + 16, Fit('(C:\CONDAPKG, paquets Python purs) ; un canal', W), ClrBlack);
  Txt(Hps, X0, Y + 32, Fit('distant (conda-forge, pkgs/main) passe par HTTPS.', W), ClrBlack);
  If (RootPfx <> '') And (Y + 70 < CH - StH) Then
    Txt(Hps, X0, Y + 52, Fit('Racine : ' + RootPfx + '   (' + Platform + ')', W), ClrGray);
End;

Procedure PaintAll(H : LongInt);
Var Hps : LongInt; Rc, Up : Array[0..3] Of LongInt;
Begin
  Up[0] := 0; Up[1] := 0; Up[2] := 0; Up[3] := 0;
  Hps := WinBeginPaint(H, 0, LongInt(@Up));
  If Hps = 0 Then Exit;
  Rc[2] := 0; Rc[3] := 0;
  Dummy := WinQueryWindowRect(H, LongInt(@Rc));
  Dummy := GpiCreateLogColorTable(Hps, 0, 3, 0, 0, 0);
  { demande 210 : seule la barre d'etat est a refaire (tic de la
    minuterie pendant une commande) : les zones cliquables du reste de la
    fenetre restent valables }
  If StatOk And (Rc[2] = CW) And (Rc[3] = CH) And (Up[3] <= StH) Then
  Begin
    PaintH := CH;
    PaintStatus(Hps);
    Dummy := WinEndPaint(Hps);
    Exit;
  End;
  CW := Rc[2]; CH := Rc[3]; PaintH := CH;
  StatOk := (CW > 0) And (CH > StH);
  NZ := 0;
  Bar(Hps, NavW + 2, TopH, CW, CH - StH, ClrFace);
  PaintTop(Hps);
  PaintNav(Hps);
  Case Panel Of
    0 : PaintHome(Hps);
    1 : PaintEnvs(Hps);
  Else
    PaintChans(Hps);
  End;
  PaintStatus(Hps);
  Dummy := WinEndPaint(Hps);
End;

{ ==================================================================== }
{ Menus (gabarit en memoire)                                            }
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
  MItem(CM_REFRESH, '~Actualiser'#9'F5');
  MItem(CM_PROMPT, '~Invite de commandes de l''environnement');
  MSep;
  MItem(CM_QUIT, '~Quitter'#9'F3');
  MSubEnd;
  MSubBegin(SM_VIEW, 'Affi~chage');
  MItem(CM_HOME, '~Accueil');
  MItem(CM_ENVS, '~Environnements');
  MItem(CM_CHANS, '~Canaux');
  MSubEnd;
  MSubBegin(SM_ENV, '~Environnements');
  MItem(CM_ENVNEW, '~Cr'#130'er...');
  MItem(CM_ENVCLONE, 'C~loner...');
  MItem(CM_ENVIMPORT, '~Importer un fichier .yml...');
  MItem(CM_ENVEXPORT, '~Exporter dans un fichier .yml...');
  MItem(CM_ENVDEL, '~Supprimer');
  MSep;
  MItem(CM_ENVCMD, 'Ouvrir une ~invite de commandes');
  MItem(CM_ENVPY, 'Ouvrir ~Python');
  MSubEnd;
  MSubBegin(SM_PKG, '~Paquets');
  MItem(CM_FILT0, '~Install'#130's');
  MItem(CM_FILT0 + 1, '~Non install'#130's');
  MItem(CM_FILT0 + 2, '~Mises '#133' jour');
  MItem(CM_FILT0 + 3, '~Tous');
  MSep;
  MItem(CM_APPLY, '~Appliquer les marques');
  MItem(CM_CLEAR, '~Effacer les marques');
  MSep;
  MItem(CM_INDEX, 'Mettre '#133' jour l''in~dex');
  MItem(CM_CHADD, 'Ajouter un ~canal...');
  MSep;
  MItem(CM_CANCEL, 'A~nnuler la commande en cours'#9'Echap');
  MSubEnd;
  MSubBegin(SM_HELP, 'Ai~de');
  MItem(CM_HELPUSE, '~Utilisation'#9'F1');
  MSep;
  MItem(CM_ABOUT, '~A propos de ZeroConda');
  MSubEnd;
  MenuBar := MDone(Frame);
  For K := 0 To 4 Do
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
  Else If Id < 300 Then SubOf := SubH[3]
  Else SubOf := SubH[4];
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

Procedure UpdateMenus;
Var K : LongInt; Free : Boolean;
Begin
  Free := HaveConda And Not Busy;
  For K := 0 To 3 Do MCheck(CM_FILT0 + K, Filter = K);
  For K := 0 To 2 Do MCheck(CM_HOME + K, Panel = K);
  MEnable(CM_REFRESH, Free);
  For K := CM_ENVNEW To CM_ENVEXPORT Do MEnable(K, Free);
  MEnable(CM_ENVDEL, Free And (CurEnvName <> 'base'));
  MEnable(CM_ENVCMD, HaveConda);
  MEnable(CM_ENVPY, HaveConda);
  MEnable(CM_PROMPT, HaveConda);
  MEnable(CM_APPLY, Free And (NMarks > 0));
  MEnable(CM_CLEAR, NMarks > 0);
  MEnable(CM_INDEX, Free);
  MEnable(CM_CHADD, Free);
  MEnable(CM_CANCEL, Busy);
End;

Procedure PopupAt(X, Y : LongInt);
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
  MaxD = 8;

Var
  DlgFrm, DlgWnd, DlgRes, DlgW, DlgH : LongInt;
  DlgDone : Boolean;
  DCtl : Array[0..MaxD - 1] Of LongInt;
  DVal : Array[0..MaxD - 1] Of String;
  DChk : Array[0..MaxD - 1] Of Boolean;
  DKind : Array[0..MaxD - 1] Of LongInt; { 1 saisie, 2 case a cocher }
  DFirst : LongInt;

Procedure Gray(H : LongInt);
Var C : LongInt;
Begin
  C := 15;
  Dummy := WinSetPresParam(H, 4, 4, LongInt(@C));
End;

Function CtlText(H : LongInt) : String;
Var K : LongInt;
Begin
  For K := 0 To 259 Do TxtBuf[K] := 0;
  Dummy := WinQueryWindowText(H, 255, LongInt(@TxtBuf));
  CtlText := GetZ(LongInt(@TxtBuf));
End;

Function DlgCreate(Title : String; W, H : LongInt) : Boolean;
Var Rc : Array[0..3] Of LongInt; Fl, Fw, Fh, K : LongInt;
Begin
  DlgDone := False; DlgRes := 2;
  DlgW := W; DlgH := H; DFirst := -1;
  For K := 0 To MaxD - 1 Do
  Begin
    DCtl[K] := 0; DVal[K] := ''; DChk[K] := False; DKind[K] := 0;
  End;
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_DLGBORDER;
  DlgWnd := 0;
  PutZ(LongInt(@NameZ2), 'ZcDlg');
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

Procedure DEdit(Ix : LongInt; T : String; X, Y, W, Lim : LongInt);
Begin
  DCtl[Ix] := DMake(WC_ENTRYFIELD, '', ES_AUTOSCROLL Or ES_MARGIN Or WS_TABSTOP, X, Y, W, 22, 100 + Ix);
  Dummy := WinSendMsg(DCtl[Ix], EM_SETTEXTLIMIT, Lim, 0);
  Dummy := WinSetWindowText(DCtl[Ix], Z(T));
  DKind[Ix] := 1;
  If DFirst < 0 Then DFirst := Ix;
End;

Procedure DCheck(Ix : LongInt; T : String; X, Y, W : LongInt; On : Boolean);
Begin
  DCtl[Ix] := DMake(WC_BUTTON, T, BS_AUTOCHECKBOX Or WS_TABSTOP, X, Y, W, 20, 100 + Ix);
  Gray(DCtl[Ix]);
  Dummy := WinSendMsg(DCtl[Ix], BM_SETCHECK, Ord(On), 0);
  DKind[Ix] := 2;
End;

{ boutons au bas de la boite, a gauche (comme dans OS/2) }
Procedure DButtons(OkText : String);
Var W : LongInt;
Begin
  W := MaxI(90, Length(OkText) * ChW + 24);
  Dummy := DMake(WC_BUTTON, OkText, BS_PUSHBUTTON Or BS_DEFAULT Or WS_TABSTOP, 10, DlgH - 38, W, 28, 1);
  Dummy := DMake(WC_BUTTON, 'Annuler', BS_PUSHBUTTON Or WS_TABSTOP, 18 + W, DlgH - 38, 90, 28, 2);
End;

Procedure DlgCollect;
Var K : LongInt;
Begin
  For K := 0 To MaxD - 1 Do
    If DCtl[K] <> 0 Then
    Begin
      If DKind[K] = 1 Then DVal[K] := TrimS(CtlText(DCtl[K]))
      Else If DKind[K] = 2 Then DChk[K] := WinSendMsg(DCtl[K], BM_QUERYCHECK, 0, 0) <> 0;
    End;
End;

Procedure ModalLoop;
Var Q : Boolean;
Begin
  Inc(ModalDepth);
  Dummy := WinEnableWindow(Frame, 0);
  Q := False;
  If (DFirst >= 0) And (DCtl[DFirst] <> 0) Then
  Begin
    Dummy := WinSetFocus(HWND_DESKTOP, DCtl[DFirst]);
    Dummy := WinSendMsg(DCtl[DFirst], EM_SETSEL, Mk2(0, 255), 0);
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
  Invalidate;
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
          Line(Hps, 8, Rc[3] - 48, Rc[2] - 9, Rc[3] - 48, ClrShadow);
          Line(Hps, 8, Rc[3] - 47, Rc[2] - 9, Rc[3] - 47, ClrHi);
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
  If Not DlgCreate(Title, 420, 124) Then Exit;
  DLabel(Prompt, 12, 10, 396);
  DEdit(0, S, 12, 38, 396, 120);
  DButtons('OK');
  ModalLoop;
  If DlgRes = 1 Then
  Begin
    S := DVal[0];
    InputBox := True;
  End;
End;

{ ==================================================================== }
{ Actions                                                               }
{ ==================================================================== }

Function CanWork : Boolean;
Begin
  CanWork := False;
  If Not HaveConda Then
  Begin
    Dummy := Ask(CondaExe + ' est introuvable : ZeroConda travaille par la commande CONDA.', AppName,
                 MB_OK Or MB_ICONERROR);
    Exit;
  End;
  If Busy Or (NJob > 0) Then
  Begin
    Dummy := WinAlarm(HWND_DESKTOP, 0);
    StatusMsg := 'Une commande conda est en cours : attendez qu''elle finisse.';
    Invalidate;
    Exit;
  End;
  CanWork := True;
End;

{ environnements, puis paquets de celui choisi }
Procedure RefreshEnv;
Begin
  Enqueue(JK_LIST, 'list -n ' + CurEnvName + ' --json');
End;

Procedure RefreshAll;
Begin
  If Not HaveConda Then Exit;
  Enqueue(JK_INFO, 'info --json');
  Enqueue(JK_CHAN, 'config --show channels --json');
  If Not IndexDone Then Enqueue(JK_SEARCH, 'search * --json');
  RefreshEnv;
  StatusMsg := '';
  Start;
End;

Procedure ChooseEnv(K : LongInt);
Begin
  If (K < 0) Or (K >= NEnv) Then Exit;
  If K = SelEnv Then Exit;
  If Busy Or (NJob > 0) Then
  Begin
    Dummy := WinAlarm(HWND_DESKTOP, 0);
    Exit;
  End;
  SelEnv := K;
  PkgTop := 0; PkgSel := 0;
  RefreshEnv;
  Start;
End;

Procedure NewEnv;
Var N, A : String;
Begin
  If Not CanWork Then Exit;
  If Not DlgCreate('Cr'#130'er un environnement', 420, 186) Then Exit;
  DLabel('Nom :', 12, 12, 80);
  DEdit(0, 'monenv', 96, 12, 310, 40);
  DCheck(1, 'Python 3.8 (paquet python du canal zero)', 12, 46, 396, True);
  DLabel('Emplacement : ' + Copy(RootPfx, 1, 30) + '\envs\(nom)', 12, 76, 396);
  DLabel('Lettres, chiffres, - _ et . seulement.', 12, 102, 396);
  DButtons('Cr'#130'er');
  ModalLoop;
  If DlgRes <> 1 Then Exit;
  N := DVal[0];
  If Not ValidName(N) Or (N = 'base') Then
  Begin
    Dummy := Ask('Nom d''environnement non valable : ' + N, AppName, MB_OK Or MB_ICONWARNING);
    Exit;
  End;
  A := 'create -n ' + N;
  If DChk[1] Then A := A + ' python=3.8';
  Enqueue(JK_ACT, A + ' -y --json');
  Enqueue(JK_INFO, 'info --json');
  { le nouvel environnement devient l'environnement choisi }
  PendSel := N;
  Enqueue(JK_LIST, 'list -n ' + N + ' --json');
  StatusMsg := '';
  Start;
End;

Procedure CloneEnv;
Var N : String;
Begin
  If Not CanWork Then Exit;
  N := CurEnvName + '-copie';
  If Not InputBox('Cloner l''environnement ' + CurEnvName, 'Nom du nouvel environnement :', N) Then Exit;
  If Not ValidName(N) Or (N = 'base') Then
  Begin
    Dummy := Ask('Nom d''environnement non valable : ' + N, AppName, MB_OK Or MB_ICONWARNING);
    Exit;
  End;
  Enqueue(JK_ACT, 'create -n ' + N + ' --clone ' + CurEnvName + ' -y --json');
  Enqueue(JK_INFO, 'info --json');
  Enqueue(JK_LIST, 'list -n ' + N + ' --json');
  PendSel := N;
  Start;
End;

Function DefDrive : String;
Begin
  If (Length(RootPfx) >= 2) And (RootPfx[2] = ':') Then DefDrive := Copy(RootPfx, 1, 2) + '\'
  Else DefDrive := 'C:\';
End;

Procedure ImportEnv;
Var F, N : String;
Begin
  If Not CanWork Then Exit;
  If Not DlgCreate('Importer un environnement', 420, 160) Then Exit;
  DLabel('Fichier .yml :', 12, 12, 120);
  DEdit(0, DefDrive + 'ENVIRON.YML', 136, 12, 272, 120);
  DLabel('Nom (vide : celui du fichier) :', 12, 46, 250);
  DEdit(1, '', 268, 46, 140, 40);
  DLabel('Fichier '#130'crit par conda env export.', 12, 76, 396);
  DButtons('Importer');
  ModalLoop;
  If DlgRes <> 1 Then Exit;
  F := DVal[0]; N := DVal[1];
  If Not FileExists(F) Then
  Begin
    Dummy := Ask('Fichier introuvable : ' + F, AppName, MB_OK Or MB_ICONWARNING);
    Exit;
  End;
  If (N <> '') And Not ValidName(N) Then
  Begin
    Dummy := Ask('Nom d''environnement non valable : ' + N, AppName, MB_OK Or MB_ICONWARNING);
    Exit;
  End;
  If N <> '' Then PendSel := N;
  If N <> '' Then Enqueue(JK_ACT, 'env create -f ' + F + ' -n ' + N + ' --json')
  Else Enqueue(JK_ACT, 'env create -f ' + F + ' --json');
  Enqueue(JK_INFO, 'info --json');
  RefreshEnv;
  Start;
End;

Procedure ExportEnv;
Var F : String;
Begin
  If Not CanWork Then Exit;
  F := DefDrive + UpS(Copy(CurEnvName, 1, 8)) + '.YML';
  If Not InputBox('Exporter l''environnement ' + CurEnvName, 'Fichier .yml :', F) Then Exit;
  If F = '' Then Exit;
  Enqueue(JK_ACT, 'env export -n ' + CurEnvName + ' -f ' + F);
  Start;
End;

Procedure DeleteEnv;
Begin
  If Not CanWork Then Exit;
  If CurEnvName = 'base' Then Exit;
  If Ask('Supprimer l''environnement ' + CurEnvName + ' et tous ses paquets ?'#10#10 + CurEnvPath,
         AppName, MB_YESNO Or MB_ICONQUESTION) <> MBID_YES Then Exit;
  Enqueue(JK_ACT, 'remove -n ' + CurEnvName + ' --all -y --json');
  Enqueue(JK_INFO, 'info --json');
  PendSel := 'base';
  Enqueue(JK_LIST, 'list -n base --json');
  Start;
End;

Procedure SetFilter(F : LongInt);
Begin
  Filter := F;
  PkgTop := 0; PkgSel := 0;
  BuildView;
  SyncScroll;
  UpdateMenus;
  Invalidate;
End;

{ marque suivante d'un paquet (clic sur sa case) }
Procedure CycleMark(K : LongInt);
Var M : LongInt;
Begin
  M := Pkgs^[K].Mark;
  If Not Pkgs^[K].Inst Then
  Begin
    If M = 0 Then M := 1 Else M := 0;
  End
  Else If M = 0 Then
  Begin
    If PkgUpd(K) Then M := 3 Else M := 2;
  End
  Else If M = 3 Then M := 2
  Else M := 0;
  Pkgs^[K].Mark := M;
  UpdateMenus;
  Invalidate;
End;

Procedure ClearMarks;
Var K : LongInt;
Begin
  For K := 0 To NPkg - 1 Do Pkgs^[K].Mark := 0;
  UpdateMenus;
  Invalidate;
End;

{ liste de paquets coupee a 60 caracteres pour la confirmation, avec ".."
  quand elle est coupee (le dernier paquet n'etait pas montre) }
Function Short60(S : String) : String;
Begin
  If Length(S) > 60 Then S := Copy(S, 1, 58) + '..';
  Short60 := S;
End;

Procedure ApplyMarks;
Var K, N : LongInt; I, U, R, T : String;
Begin
  If Not CanWork Then Exit;
  I := ''; U := ''; R := '';
  N := 0;
  For K := 0 To NPkg - 1 Do
    Case Pkgs^[K].Mark Of
      1 : If Length(I) < 180 Then Begin I := I + ' ' + Pkgs^[K].Name; Inc(N); End;
      2 : If Length(R) < 180 Then Begin R := R + ' ' + Pkgs^[K].Name; Inc(N); End;
      3 : If Length(U) < 180 Then Begin U := U + ' ' + Pkgs^[K].Name; Inc(N); End;
    End;
  If N = 0 Then Exit;
  T := 'Environnement ' + CurEnvName + ' :'#10;
  If I <> '' Then T := T + #10'Installer :' + Short60(I);
  If U <> '' Then T := T + #10'Mettre '#133' jour :' + Short60(U);
  If R <> '' Then T := T + #10'Retirer :' + Short60(R);
  T := T + #10#10'Les d'#130'pendances sont r'#130'solues par conda. Continuer ?';
  If Ask(T, 'Appliquer les marques', MB_YESNO Or MB_ICONQUESTION) <> MBID_YES Then Exit;
  If I <> '' Then Enqueue(JK_ACT, 'install -n ' + CurEnvName + I + ' -y --json');
  If U <> '' Then Enqueue(JK_ACT, 'update -n ' + CurEnvName + U + ' -y --json');
  If R <> '' Then Enqueue(JK_ACT, 'remove -n ' + CurEnvName + R + ' -y --json');
  RefreshEnv;
  StatusMsg := '';
  Start;
End;

Procedure UpdateIndex;
Var K, N : LongInt;
Begin
  If Not CanWork Then Exit;
  { les paquets qui ne sont pas installes viennent tous de l'index }
  N := 0;
  For K := 0 To NPkg - 1 Do
    If Pkgs^[K].Inst Then
    Begin
      Pkgs^[N] := Pkgs^[K];
      Pkgs^[N].AVer := '';
      Inc(N);
    End;
  NPkg := N;
  IndexDone := False;
  Enqueue(JK_INFO, 'info --json');
  Enqueue(JK_SEARCH, 'search * --json');
  Start;
End;

Procedure AddChannel;
Var S : String;
Begin
  If Not CanWork Then Exit;
  S := 'conda-forge';
  If Not InputBox('Ajouter un canal', 'Canal (nom ou adresse) :', S) Then Exit;
  S := TrimS(S);
  If (S = '') Or (Pos(' ', S) > 0) Then Exit;
  Enqueue(JK_ACT, 'config --add channels ' + S);
  Enqueue(JK_CHAN, 'config --show channels --json');
  Enqueue(JK_INFO, 'info --json');
  Start;
End;

Procedure DelChannel;
Begin
  If Not CanWork Then Exit;
  If (SelChan < 0) Or (SelChan >= NChanCfg) Then Exit;
  If Ask('Retirer le canal ' + ChanCfg[SelChan] + ' du fichier .condarc ?', AppName,
         MB_YESNO Or MB_ICONQUESTION) <> MBID_YES Then Exit;
  Enqueue(JK_ACT, 'config --remove channels ' + ChanCfg[SelChan]);
  Enqueue(JK_CHAN, 'config --show channels --json');
  Enqueue(JK_INFO, 'info --json');
  SelChan := -1;
  Start;
End;

{ texte long dans une boite de message (plusieurs chaines) }
Var LbLen : LongInt;

Procedure LbAdd(S : String);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do
    If LbLen < 2040 Then
    Begin
      LongBuf[LbLen] := Ord(S[K]);
      Inc(LbLen);
    End;
  LongBuf[LbLen] := 0;
End;

Procedure HelpUse;
Begin
  LbLen := 0;
  LbAdd('ZeroConda g'#138're les environnements et les paquets Python d''OS2-Zero par la commande CONDA.'#10#10);
  LbAdd('Accueil : choisissez l''environnement, puis Lancer une application. L''invite CMD.EXE et Python 3 ');
  LbAdd('s''ouvrent dans une fen'#136'tre OS/2 o'#151' l''environnement est activ'#130' (sans paquet python : ');
  LbAdd('le Python 3 du syst'#138'me).'#10#10);
  LbAdd('Environnements : Cr'#130'er, Cloner, Importer (.yml), Supprimer. A droite, cliquez sur la case ');
  LbAdd('d''un paquet pour le marquer (installer, mettre '#133' jour, retirer), puis Appliquer. ');
  LbAdd('Bouton droit : menu des marques. Le filtre choisit Install'#130's, Non install'#130's, Mises '#133' jour ou Tous.'#10#10);
  LbAdd('Canaux : canaux du fichier .condarc et mise '#133' jour de l''index.'#10#10);
  LbAdd('Commande en cours : bouton Annuler de la barre d'''#130'tat, ou Echap.'#10#10);
  LbAdd('Clavier : Tab change de liste, fl'#138'ches et Page pr'#130'c./suiv. d'#130'placent, Espace marque, F5 actualise.');
  Dummy := WinMessageBox(HWND_DESKTOP, Frame, LongInt(@LongBuf), Z2('Utilisation de ZeroConda'), 0,
                         MB_OK Or MB_ICONINFO Or MB_MOVEABLE);
End;

Procedure About;
Begin
  LbLen := 0;
  LbAdd(AppVer + #10#10);
  LbAdd('Interface de gestion des environnements et des paquets dans l''esprit d''Anaconda Navigator, ');
  LbAdd('pour Presentation Manager.'#10#10);
  If CondaVer <> '' Then LbAdd('conda ' + CondaVer + ' (' + Platform + ')'#10'Racine : ' + RootPfx + #10#10);
  LbAdd('Fichier de travail : ' + WorkFile);
  Dummy := WinMessageBox(HWND_DESKTOP, Frame, LongInt(@LongBuf), Z2('A propos de ZeroConda'), 0,
                         MB_OK Or MB_ICONINFO Or MB_MOVEABLE);
End;

Procedure ShowPanel(P : LongInt);
Begin
  Panel := P;
  Layout;
  SyncScroll;
  UpdateMenus;
  If Panel = 1 Then Focus := 1;
  Invalidate;
End;

{ menu des environnements sous la boite de l'Accueil }
Procedure EnvPopup(X, Y : LongInt);
Var K : LongInt;
Begin
  MStart;
  For K := 0 To NEnv - 1 Do
    If K = SelEnv Then MItemA(PM_ENV + K, EnvName[K], MIA_CHECKED) Else MItem(PM_ENV + K, EnvName[K]);
  If NEnv = 0 Then MItemA(PM_ENV + 400, '(aucun)', MIA_DISABLED);
  PopupAt(X, Y);
End;

Procedure FilterPopup(X, Y : LongInt);
Var K : LongInt;
Begin
  MStart;
  For K := 0 To 3 Do
    If K = Filter Then MItemA(CM_FILT0 + K, FilterName(K), MIA_CHECKED) Else MItem(CM_FILT0 + K, FilterName(K));
  PopupAt(X, Y);
End;

Procedure MarkPopup(X, Y, K : LongInt);
Begin
  MStart;
  If Pkgs^[K].Inst Then
  Begin
    If PkgUpd(K) Then MItem(PM_MARK0 + 2, 'Marquer pour la ~mise '#133' jour (' + Pkgs^[K].AVer + ')')
    Else MItemA(PM_MARK0 + 2, 'Marquer pour la ~mise '#133' jour', MIA_DISABLED);
    MItem(PM_MARK0 + 1, 'Marquer pour la ~suppression');
  End
  Else MItem(PM_MARK0, 'Marquer pour l''~installation');
  MSep;
  MItem(PM_MARK0 + 3, '~Retirer la marque');
  PopupAt(X, Y);
End;

Procedure DoMenu(Id : LongInt);
Var K : LongInt;
Begin
  Case Id Of
    CM_REFRESH : If CanWork Then RefreshAll;
    CM_PROMPT, CM_ENVCMD : OpenPrompt(False);
    CM_ENVPY : OpenPrompt(True);
    CM_QUIT : Dummy := WinPostMsg(MainWnd, WM_CLOSE, 0, 0);
    CM_HOME, CM_ENVS, CM_CHANS : ShowPanel(Id - CM_HOME);
    CM_ENVNEW : NewEnv;
    CM_ENVCLONE : CloneEnv;
    CM_ENVIMPORT : ImportEnv;
    CM_ENVEXPORT : ExportEnv;
    CM_ENVDEL : DeleteEnv;
    CM_FILT0..CM_FILT0 + 3 :
      Begin
        If Panel <> 1 Then ShowPanel(1);
        SetFilter(Id - CM_FILT0);
      End;
    CM_APPLY : ApplyMarks;
    CM_CLEAR : ClearMarks;
    CM_INDEX : UpdateIndex;
    CM_CHADD : AddChannel;
    CM_CHDEL : DelChannel;
    CM_CANCEL : CancelJob;
    CM_HELPUSE : HelpUse;
    CM_ABOUT : About;
    PM_MARK0..PM_MARK0 + 3 :
      If (PkgSel >= 0) And (PkgSel < NView) Then
      Begin
        K := View^[PkgSel];
        Case Id - PM_MARK0 Of
          0 : Pkgs^[K].Mark := 1;
          1 : Pkgs^[K].Mark := 2;
          2 : Pkgs^[K].Mark := 3;
        Else
          Pkgs^[K].Mark := 0;
        End;
        UpdateMenus;
        Invalidate;
      End;
  Else
    If (Id >= ZB_TILE) And (Id < ZB_TILE + NTiles) Then LaunchTile(Id - ZB_TILE)
    Else If (Id >= PM_ENV) And (Id < PM_ENV + MaxEnv) Then ChooseEnv(Id - PM_ENV);
  End;
End;

Procedure MouseDown(X, Y, B : LongInt);
Var Id, R : LongInt;
Begin
  { bouton Annuler de la barre d'etat (demande 210) }
  If Busy And (B = 1) And (CnX2 > CnX1) And (X >= CnX1) And (X < CnX2) And (Y >= CnY1) And (Y < CnY2) Then
  Begin
    CancelJob;
    Exit;
  End;
  Id := ZoneAt(X, Y);
  If Id = 0 Then Exit;
  If (Id >= PM_ENV + 500) And (Id < PM_ENV + 500 + MaxEnv) Then
  Begin
    Focus := 0;
    ChooseEnv(Id - PM_ENV - 500);
    Invalidate;
  End
  Else If (Id >= PM_ENV + 900) And (Id < PM_ENV + 900 + MaxChan) Then
  Begin
    SelChan := Id - PM_ENV - 900;
    Invalidate;
  End
  Else If (Id >= PM_MARK0 + 100) And (Id < PM_MARK0 + 700) Then
  Begin
    If Id >= PM_MARK0 + 400 Then R := Id - PM_MARK0 - 400 Else R := Id - PM_MARK0 - 100;
    If PkgTop + R < NView Then
    Begin
      Focus := 1;
      PkgSel := PkgTop + R;
      If B = 2 Then MarkPopup(X, Y, View^[PkgSel])
      Else If Id < PM_MARK0 + 400 Then CycleMark(View^[PkgSel])
      Else Invalidate;
    End;
  End
  Else If Id = ZB_ENVBOX Then EnvPopup(X, Y)
  Else If Id = ZB_FILTER Then FilterPopup(X, Y)
  Else If B = 1 Then DoMenu(Id);
End;

Procedure MoveSel(D : LongInt);
Begin
  If Focus = 0 Then
  Begin
    ChooseEnv(MaxI(0, MinI(NEnv - 1, SelEnv + D)));
    Exit;
  End;
  If NView = 0 Then Exit;
  PkgSel := MaxI(0, MinI(NView - 1, PkgSel + D));
  If PkgSel < PkgTop Then PkgTop := PkgSel;
  If PkgSel >= PkgTop + NRowsV Then PkgTop := PkgSel - NRowsV + 1;
  SyncScroll;
  Invalidate;
End;

Function KeyDown(Fl, Ch, Vk : LongInt) : Boolean;
Begin
  KeyDown := True;
  If (Fl And KC_VIRTUALKEY) <> 0 Then
    Case Vk Of
      PVK_F1 : Begin HelpUse; Exit; End;
      PVK_ESC : If Busy Then Begin CancelJob; Exit; End;
      PVK_F5 : Begin DoMenu(CM_REFRESH); Exit; End;
      PVK_TAB, PVK_BACKTAB :
        If Panel = 1 Then
        Begin
          Focus := 1 - Focus;
          Invalidate;
          Exit;
        End;
      PVK_UP : If Panel = 1 Then Begin MoveSel(-1); Exit; End;
      PVK_DOWN : If Panel = 1 Then Begin MoveSel(1); Exit; End;
      PVK_PAGEUP : If Panel = 1 Then Begin MoveSel(-(NRowsV - 1)); Exit; End;
      PVK_PAGEDOWN : If Panel = 1 Then Begin MoveSel(NRowsV - 1); Exit; End;
      PVK_HOME : If (Panel = 1) And (Focus = 1) Then Begin MoveSel(-MaxP); Exit; End;
      PVK_END : If (Panel = 1) And (Focus = 1) Then Begin MoveSel(MaxP); Exit; End;
      PVK_SPACE :
        If (Panel = 1) And (Focus = 1) And (PkgSel >= 0) And (PkgSel < NView) Then
        Begin
          CycleMark(View^[PkgSel]);
          Exit;
        End;
      PVK_ENTER, PVK_NEWLINE :
        If Panel = 0 Then
        Begin
          OpenPrompt(False);
          Exit;
        End;
    End;
  KeyDown := False;
End;

Function MainProc(H, Msg, Mp1, Mp2 : LongInt) : LongInt;
Var X, Y, Cmd, Fl : LongInt;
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
    WM_TIMER : If Lo16(Mp1) = 1 Then PollJob;
    WM_COMMAND : DoMenu(Lo16(Mp1));
    WM_CONTROL :
      If (Lo16(Mp1) = ID_SEARCH) And (Hi16(Mp1) = EN_CHANGE) Then
      Begin
        SearchTxt := CtlText(SrchEf);
        PkgTop := 0; PkgSel := 0;
        BuildView;
        SyncScroll;
        Invalidate;
      End;
    WM_VSCROLL :
      Begin
        Cmd := Hi16(Mp2);
        Case Cmd Of
          SB_LINEUP : Dec(PkgTop);
          SB_LINEDOWN : Inc(PkgTop);
          SB_PAGEUP : PkgTop := PkgTop - (NRowsV - 1);
          SB_PAGEDOWN : PkgTop := PkgTop + (NRowsV - 1);
          SB_SLIDERTRACK, SB_SLIDERPOSITION : PkgTop := S16(Mp2);
        End;
        SyncScroll;
        Invalidate;
      End;
    WM_BUTTON1DOWN, WM_BUTTON2DOWN, WM_BUTTON1DBLCLK :
      Begin
        X := S16(Mp1); Y := CH - 1 - S16(Mp1 Shr 16);
        Dummy := WinSetFocus(HWND_DESKTOP, MainWnd);
        If ModalDepth = 0 Then
        Begin
          If Msg = WM_BUTTON2DOWN Then MouseDown(X, Y, 2) Else MouseDown(X, Y, 1);
        End;
        MainProc := 1;
      End;
    WM_CHAR :
      Begin
        Fl := Lo16(Mp1);
        If ((Fl And KC_KEYUP) = 0) And (ModalDepth = 0) And KeyDown(Fl, Lo16(Mp2), Hi16(Mp2)) Then
          MainProc := 1
        Else MainProc := WinDefWindowProc(H, Msg, Mp1, Mp2);
      End;
    WM_CLOSE :
      Begin
        If Busy Then
          If Ask('Une commande conda est en cours. Quitter quand m'#136'me ?', AppName,
                 MB_YESNO Or MB_ICONQUESTION) <> MBID_YES Then Exit;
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
  S : String;

BEGIN
  Hab := WinInitialize(0);
  Hmq := WinCreateMsgQueue(Hab, 0);
  Frame := 0; MainWnd := 0; MenuBar := 0; PopH := 0; VSb := 0; SrchEf := 0;
  ShieldOk := False; ModalDepth := 0;
  NEnv := 0; SelEnv := 0; EnvTop := 0; NPkg := 0; NView := 0; PkgSel := 0; PkgTop := 0;
  Filter := 0; NChanCfg := 0; NChanUrl := 0; SelChan := -1;
  CondaVer := ''; RootPfx := ''; Platform := ''; SearchTxt := ''; StatusMsg := ''; PendSel := '';
  Panel := 0; Focus := 1; NJob := 0; Busy := False; IndexDone := False;
  Cancelled := False; BusyT0 := 0; StatOk := False; CnX1 := 0; CnX2 := 0; CnY1 := 0; CnY2 := 0;
  CW := 620; CH := 400; PaintH := CH; NRowsV := 10; NZ := 0;
  GetMem(Pkgs, SizeOf(TPkgs));
  GetMem(View, SizeOf(TIdx));
  HaveConda := FileExists(CondaExe);
  { fichier de travail : TEMP, sinon D:\ sur le CD en direct, C:\ sinon }
  S := EnvVar('TEMP');
  If S = '' Then S := EnvVar('TMP');
  If S = '' Then
  Begin
    If FileExists('C:\OS2BOOT') Then S := 'D:\' Else S := 'C:\';
  End;
  If S[Length(S)] <> '\' Then S := S + '\';
  WorkFile := S + 'ZCONDA.OUT';
  { CS_SIZEREDRAW (4) : tout redessiner quand la taille change }
  Dummy := WinRegisterClass(Hab, Z('ZcMain'), LongInt(@MainProc), 4, 0);
  Dummy := WinRegisterClass(Hab, Z('ZcDlg'), LongInt(@DlgProc), 0, 0);
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_SIZEBORDER Or FCF_MINBUTTON Or FCF_MAXBUTTON Or FCF_TASKLIST;
  PutZ(LongInt(@NameZ2), 'ZcMain');
  Frame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), LongInt(@NameZ2), Z(AppName), WS_CLIPCHILDREN,
                              0, 0, LongInt(@MainWnd));
  If Frame = 0 Then Dummy := DosExit(1, 1);
  VSb := WinCreateWindow(MainWnd, WC_SCROLLBAR, 0, SBS_VERT, 0, 0, SbW, 100, MainWnd, HWND_TOP,
                         ID_SB, 0, 0);
  SrchEf := WinCreateWindow(MainWnd, WC_ENTRYFIELD, 0, WS_TABSTOP Or ES_AUTOSCROLL Or ES_MARGIN,
                            0, 0, 100, 20, MainWnd, HWND_TOP, ID_SEARCH, 0, 0);
  Dummy := WinSendMsg(SrchEf, EM_SETTEXTLIMIT, 40, 0);
  BuildMenuBar;
  Sw := WinQuerySysValue(HWND_DESKTOP, SV_CXSCREEN); Sh := WinQuerySysValue(HWND_DESKTOP, SV_CYSCREEN);
  Fw := MinI(Sw, 630); Fh := MinI(Sh - 16, 450);
  Dummy := WinSetWindowPos(Frame, HWND_TOP, (Sw - Fw) Div 2, MaxI(0, (Sh - Fh) Div 2), Fw, Fh,
                           SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or SWP_ACTIVATE);
  Layout;
  UpdateMenus;
  If HaveConda Then
  Begin
    StatusMsg := 'Lecture des environnements...';
    RefreshAll;
  End
  Else StatusMsg := CondaExe + ' est introuvable.';
  Dummy := WinSetFocus(HWND_DESKTOP, MainWnd);
  While WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) <> 0 Do Dummy := WinDispatchMsg(Hab, LongInt(@Qmsg));
  If Busy Then Dummy := DosKillProcess(1, BusyPid);
  Dummy := WinDestroyWindow(Frame);
  Dummy := WinDestroyMsgQueue(Hmq);
  Dummy := WinTerminate(Hab);
  Dummy := DosExit(1, 0);
END.
