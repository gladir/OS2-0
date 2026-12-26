{ @author: Sylvain Maltais (support@gladir.com)
  @created: 2026
  @website(https://www.gladir.com/os2-0)
  @abstract(Target: OS2PC -COS2)
  @description: ALIMENT - Gestion de l'alimentation d'OS2-Zero (dossier
                Configuration du systeme) : situation actuelle relevee
                dans le noyau, economie d'energie, extinction de l'ecran,
                arret et redemarrage de l'ordinateur.
}

Program Aliment;

{$R-,S-,I-}

{ Compilation : OS2PC APPS\ALIMENT.PAS   (produit ALIMENT.EXE)

  L'objet "Gestion de l'alimentation" du dossier Configuration du systeme
  (demande 225). Il dit ce que fait vraiment OS2-Zero de l'alimentation de
  l'ordinateur et permet d'en changer les reglages ; rien n'est invente :
  tout ce qui est affiche vient du noyau (KrnDiskCtl 40, procedure PwrCtl
  d'OS2KRNL.PAS), et ce qui n'existe pas est marque "non disponible".

  La fenetre
  ----------
  Un carnet a la facon d'OS/2 Warp (reliure a spirale, pages empilees,
  onglets a droite, comme Configuration TCP/IP), 620 x 420 points, lisible
  en 16 couleurs. Trois pages :
  - Situation : source d'alimentation (secteur si les tables ACPI ne
    declarent aucune batterie ; une batterie declaree dans la DSDT,
    EISAID PNP0C0A, est signalee, sa charge n'est pas lue : il faudrait un
    interpreteur AML), economie d'energie active ou non, reglage (celui de
    la commande POWER), temps de repos du processeur mesure chaque seconde
    (tops de la minuterie a 100 Hz passes processeur arrete par HLT),
    ecran allume ou eteint, delai d'extinction applique, temps depuis la
    derniere touche ou le dernier mouvement de la souris, APM (absent : le
    noyau 32 bits n'appelle jamais le BIOS APM), ACPI (revision de la RSDP,
    constructeur, mode ACPI actif ou non, profil de la machine donne par la
    FADT), mise hors tension (objet \_S5_), bouton d'alimentation (declare
    par la FADT, non gere : le noyau n'a pas d'interruption SCI), mise en
    veille (non disponible). Mise a jour chaque seconde.
  - Economie d'energie : le reglage (meme etat que POWER ADV:...) :
    ADV:REG (defaut) et ADV:STD, processeur arrete au repos ; ADV:MIN, en
    plus l'ecran s'eteint apres 5 minutes si aucun delai n'est choisi ;
    ADV:MAX, aucune economie (processeur jamais arrete, ecran jamais
    eteint). "Eteindre l'ecran apres n minutes sans clavier ni souris"
    (1 a 240) ; bouton "Eteindre l'ecran maintenant" (la premiere touche
    ou le premier mouvement de la souris le rallume).
  - Arret : "Arreter l'ordinateur" et "Redemarrer", apres confirmation,
    par le meme chemin que la commande SHUTDOWN et l'objet Arret du bureau
    (DosShutdown, puis KrnDiskCtl 16 : tampons ecrits et mise hors tension
    ACPI ; KrnDiskCtl 9 : redemarrage) ; bouton d'alimentation et mise en
    veille : non disponibles.
  Boutons du bas : Appliquer, Annuler, Par defaut, Aide. Menus d'OS/2 :
  Fichier (Appliquer, Annuler les modifications, Valeurs par defaut,
  Quitter), Alimentation (Eteindre l'ecran maintenant, Arreter
  l'ordinateur, Redemarrer), Affichage (les pages, Actualiser), Aide.

  Les reglages sont ceux du noyau : la commande POWER et cette fenetre
  disent toujours la meme chose (POWER ADV:MAX coche ADV:MAX ici a la
  seconde suivante). Ils valent jusqu'au redemarrage.

  Parametres : /PAGE:n (page de depart, 1 a 3). }

Const
  WM_COMMAND = $0020; WM_PAINT = $0023; WM_TIMER = $0024;
  WM_CLOSE = $0029; WM_QUIT = $002A; WM_CONTROL = $0030; WM_BUTTON1DOWN = $0071; WM_CHAR = $007A;
  FCF_TITLEBAR = 1; FCF_SYSMENU = 2; FCF_MINBUTTON = $10; FCF_DLGBORDER = $100; FCF_TASKLIST = $800;
  HWND_DESKTOP = 1; HWND_TOP = 3;
  SWP_SIZE = 1; SWP_MOVE = 2; SWP_ZORDER = 4; SWP_SHOW = 8; SWP_ACTIVATE = $80;
  SV_CXSCREEN = 20; SV_CYSCREEN = 21;
  MIS_TEXT = 1; MIS_SEPARATOR = 4; MIS_SUBMENU = $10;
  MIA_CHECKED = $2000; MIA_DISABLED = $4000; MM_SETITEMATTR = $0192;
  MB_OK = 0; MB_YESNO = 4; MB_QUERY = $10; MB_WARNING = $20; MB_INFORMATION = $30; MB_ERROR = $40;
  MB_MOVEABLE = $4000; MBID_YES = 6;
  KC_VIRTUALKEY = 2; KC_CTRL = $10; KC_ALT = $20; KC_KEYUP = $40;
  VK_PAGEUP = $11; VK_PAGEDOWN = $12; VK_F1 = $20; VK_F3 = $22; VK_F5 = $24;
  CLR_WHITE = -2; CLR_BLACK = -1; CLR_BLUE = 1; CLR_RED = 2; CLR_GREEN = 4;
  CLR_DARKGRAY = 8; CLR_DARKBLUE = 9; CLR_DARKRED = 10; CLR_DARKGREEN = 12;
  CLR_PALEGRAY = 15;
  WC_BUTTON = $FFFF0003; WC_ENTRYFIELD = $FFFF0006;
  WS_VISIBLE = $80000000; WS_TABSTOP = $00020000; WS_GROUP = $00010000;
  BS_PUSHBUTTON = 0; BS_AUTOCHECKBOX = 2; BS_AUTORADIOBUTTON = 4; BS_DEFAULT = $0400;
  ES_AUTOSCROLL = 4; ES_MARGIN = 8; EM_SETTEXTLIMIT = $0143;
  BM_QUERYCHECK = $0124; BM_SETCHECK = $0125; BN_CLICKED = 1;

  { zone cliente (coordonnees de haut en bas) }
  CW = 620; CH = 420;
  PX1 = 30; PY1 = 6; PX2 = 470; PY2 = 384;      { page du carnet }
  TX1 = 478; TW = 128; TY0 = 12; THt = 30;     { onglets }
  BtnY = 346; StatY = 400;
  NPages = 3;
  ArX1 = 414; ArX2 = 438; ArY = 350; ArS = 20;  { fleches de page }

  { controles }
  ID_MODE0 = 100;                               { 100..103 : REG, STD, MIN, MAX }
  ID_BLANK = 110; ID_DELAY = 111; ID_BLANKNOW = 112;
  ID_HALT = 120; ID_REBOOT = 121;
  ID_APPLY = 160; ID_UNDO = 161; ID_DEFAULT = 162; ID_HELPB = 163;
  { commandes des menus }
  cmApply = 201; cmUndo = 202; cmDefault = 203; cmQuit = 205;
  cmBlankNow = 206; cmHalt = 207; cmReboot = 208;
  cmPage0 = 211;                                { 211..213 }
  cmNext = 221; cmPrev = 222; cmRefresh = 223;
  cmHelp = 231; cmPageHelp = 232; cmAbout = 233;

Type
  PBytes = ^TBytes;
  TBytes = Array[0..65535] Of Byte;
  TPwr = Array[0..31] Of LongInt;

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
Function WinSetWindowPos(H, HB, X, Y, Cx, Cy, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinCalcFrameRect(H, P, FClient : LongInt) : LongInt; External 'PMWIN';
Function WinQuerySysValue(HD, Ix : LongInt) : LongInt; External 'PMWIN';
Function WinMessageBox(HPar, HOwn, PText, PCap, Id, Fl : LongInt) : LongInt; External 'PMWIN';
Function WinPostMsg(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinSendMsg(H, Msg, Mp1, Mp2 : LongInt) : LongInt; External 'PMWIN';
Function WinCreateMenu(HPar, P : LongInt) : LongInt; External 'PMWIN';
Function WinStartTimer(Hab, H, Id, Dt : LongInt) : LongInt; External 'PMWIN';
Function WinStopTimer(Hab, H, Id : LongInt) : LongInt; External 'PMWIN';
Function WinSetFocus(HD, H : LongInt) : LongInt; External 'PMWIN';
Function WinEnableWindow(H, En : LongInt) : LongInt; External 'PMWIN';
Function WinShowWindow(H, Show : LongInt) : LongInt; External 'PMWIN';
Function WinSetWindowText(H, P : LongInt) : LongInt; External 'PMWIN';
Function WinQueryWindowText(H, Cch, P : LongInt) : LongInt; External 'PMWIN';
Function WinAlarm(HD, Typ : LongInt) : LongInt; External 'PMWIN';
Function WinSetPresParam(H, Id, Cb, P : LongInt) : LongInt; External 'PMWIN';

Function DosSleep(Ms : LongInt) : LongInt; External 'DOSCALLS';
Function DosShutdown(Reserved : LongInt) : LongInt; External 'DOSCALLS';
Function KDiskCtl(Op, P1, P2 : LongInt) : LongInt; External 'DOSCALLS' Name 'KrnDiskCtl';

Var
  Hab, Hmq, Frame, Client, MenuH, Dummy, Hps : LongInt;
  NameZ, NameZ2, TxtBuf : Array[0..511] Of Byte;
  MsgBuf : Array[0..4095] Of Byte;
  MsgLen : LongInt;
  MnTpl : Array[0..4095] Of Byte;
  MnLen, MnCnt, MnSubHdr, MnSubOuter : LongInt;
  Qmsg : Array[0..7] Of LongInt;
  Page : LongInt;
  InModal : Boolean;
  { controles }
  HMode : Array[0..3] Of LongInt;
  HBlank, HDelay, HBlankNow, HHalt, HReboot, HApply, HUndo, HDefault, HHelpB : LongInt;
  PgCtl : Array[0..NPages - 1, 0..15] Of LongInt;
  PgN : Array[0..NPages - 1] Of LongInt;
  { etat du noyau }
  Pw, PwPrev : TPwr;
  PwOk : Boolean;
  IdlePct : LongInt;
  { reglages de la fenetre (E*) et en vigueur dans le noyau (O*) }
  EMode, EDelay, OMode, ODelay : LongInt;
  StatusMsg : String;
  BlankMsg : LongInt;                           { 1 extinction demandee, 2 ecran eteint }

{ ==================================================================== }
{ Utilitaires                                                           }
{ ==================================================================== }

Procedure PutZ(A : LongInt; S : String);
Var K : LongInt; P : PBytes;
Begin
  P := Pointer(A);
  For K := 1 To Length(S) Do P^[K - 1] := Ord(S[K]);
  P^[Length(S)] := 0;
End;

Function GetZ(A : LongInt) : String;
Var S : String; P : PBytes;
Begin
  S := '';
  P := Pointer(A);
  If A <> 0 Then
    While (P^[Length(S)] <> 0) And (Length(S) < 255) Do S := S + Chr(P^[Length(S)]);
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

Procedure S16(P : PBytes; O, V : LongInt);
Begin
  P^[O] := V And 255;
  P^[O + 1] := (V Shr 8) And 255;
End;

Function IStr(V : LongInt) : String;
Var S : String;
Begin
  Str(V, S);
  IStr := S;
End;

Function UpStr(S : String) : String;
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do S[K] := UpCase(S[K]);
  UpStr := S;
End;

Function Trim(S : String) : String;
Begin
  While (S <> '') And (S[1] = ' ') Do Delete(S, 1, 1);
  While (S <> '') And (S[Length(S)] = ' ') Do Delete(S, Length(S), 1);
  Trim := S;
End;

{ ==================================================================== }
{ Etat du noyau (KrnDiskCtl 40, PwrCtl)                                 }
{ ==================================================================== }

Function ReadPwr(Var B : TPwr) : Boolean;
Var K : LongInt;
Begin
  For K := 0 To 31 Do B[K] := -1;
  ReadPwr := (KDiskCtl(40, 0, LongInt(@B)) = 0) And (B[0] >= 0) And (B[0] <= 3);
End;

{ releve chaque seconde : etat et temps de repos depuis le releve
  precedent }
Procedure Sample;
Var T : LongInt;
Begin
  PwPrev := Pw;
  PwOk := ReadPwr(Pw);
  If Not PwOk Then Exit;
  T := Pw[6] - PwPrev[6];
  If (PwPrev[6] > 0) And (T > 0) Then
  Begin
    IdlePct := ((Pw[7] - PwPrev[7]) * 100) Div T;
    If IdlePct < 0 Then IdlePct := 0;
    If IdlePct > 100 Then IdlePct := 100;
  End;
End;

Function ModeName(M : LongInt) : String;
Begin
  Case M Of
    1 : ModeName := 'ADV:MAX';
    2 : ModeName := 'ADV:MIN';
    3 : ModeName := 'ADV:STD';
  Else
    ModeName := 'ADV:REG';
  End;
End;

Function OemName : String;
Var C : Array[0..7] Of Char; S : String; K : LongInt;
Begin
  Move(Pw[12], C, 8);
  S := '';
  For K := 0 To 5 Do If C[K] >= ' ' Then S := S + C[K];
  OemName := Trim(S);
End;

Function ProfileName(P : LongInt) : String;
Begin
  Case P Of
    1 : ProfileName := 'ordinateur de bureau';
    2 : ProfileName := 'ordinateur portable';
    3 : ProfileName := 'station de travail';
    4 : ProfileName := 'serveur d''entreprise';
    5 : ProfileName := 'serveur SOHO';
    6 : ProfileName := 'appareil de salon';
    7 : ProfileName := 'serveur haute performance';
    8 : ProfileName := 'tablette';
  Else
    ProfileName := 'non pr'#130'cis'#130;
  End;
End;

Function DurText(S : LongInt) : String;
Begin
  If S < 60 Then DurText := IStr(S) + ' s'
  Else If S < 3600 Then DurText := IStr(S Div 60) + ' min ' + IStr(S Mod 60) + ' s'
  Else DurText := IStr(S Div 3600) + ' h ' + IStr((S Div 60) Mod 60) + ' min';
End;

{ ==================================================================== }
{ Boites de message                                                     }
{ ==================================================================== }

Procedure MClr;
Begin
  MsgLen := 0;
End;

Procedure MAddS(S : String);
Var K : LongInt;
Begin
  For K := 1 To Length(S) Do
    If MsgLen < 4000 Then
    Begin
      MsgBuf[MsgLen] := Ord(S[K]);
      Inc(MsgLen);
    End;
End;

{ boite modale : la minuterie est suspendue tant qu'elle est ouverte }
Function MShow(Cap : String; Fl : LongInt) : LongInt;
Begin
  MsgBuf[MsgLen] := 0;
  InModal := True;
  Dummy := WinStopTimer(Hab, Client, 1);
  MShow := WinMessageBox(HWND_DESKTOP, Frame, LongInt(@MsgBuf), Z2(Cap), 0, Fl Or MB_MOVEABLE);
  InModal := False;
  Dummy := WinStartTimer(Hab, Client, 1, 1000);
End;

Function Ask(S, Cap : String; Fl : LongInt) : LongInt;
Begin
  MClr;
  MAddS(S);
  Ask := MShow(Cap, Fl);
End;

{ ==================================================================== }
{ Dessin (coordonnees de haut en bas)                                   }
{ ==================================================================== }

Procedure FBar(X1, Y1, X2, Y2, C : LongInt);
Var Rc : Array[0..3] Of LongInt;
Begin
  If (X2 < X1) Or (Y2 < Y1) Then Exit;
  Rc[0] := X1; Rc[1] := CH - 1 - Y2; Rc[2] := X2 + 1; Rc[3] := CH - Y1;
  Dummy := WinFillRect(Hps, LongInt(@Rc), C);
End;

Procedure Edge(X1, Y1, X2, Y2, Lt, Dk : LongInt);
Begin
  FBar(X1, Y1, X2, Y1, Lt); FBar(X1, Y1, X1, Y2, Lt);
  FBar(X1, Y2, X2, Y2, Dk); FBar(X2, Y1, X2, Y2, Dk);
End;

Procedure OutTxt(X, Y : LongInt; S : String; Fg, Bg : LongInt);
Var Rc : Array[0..3] Of LongInt;
Begin
  If S = '' Then Exit;
  PutZ(LongInt(@TxtBuf), S);
  Rc[0] := X; Rc[1] := CH - Y - 16; Rc[2] := X + Length(S) * 8; Rc[3] := CH - Y;
  Dummy := WinDrawText(Hps, Length(S), LongInt(@TxtBuf), LongInt(@Rc), Fg, Bg, 0);
End;

Procedure OutCut(X, Y : LongInt; S : String; Max, Fg : LongInt);
Begin
  If Length(S) > Max Then S := Copy(S, 1, Max - 1) + '>';
  OutTxt(X, Y, S, Fg, CLR_PALEGRAY);
End;

Procedure GroupBox(X, Y, W, H : LongInt; T : String);
Begin
  Edge(X, Y + 8, X + W - 2, Y + H - 2, CLR_DARKGRAY, CLR_DARKGRAY);
  Edge(X + 1, Y + 9, X + W - 1, Y + H - 1, CLR_WHITE, CLR_WHITE);
  FBar(X + 8, Y, X + 16 + Length(T) * 8, Y + 15, CLR_PALEGRAY);
  OutTxt(X + 12, Y, T, CLR_DARKBLUE, CLR_PALEGRAY);
End;

Function PageName(P : LongInt) : String;
Begin
  Case P Of
    0 : PageName := 'Situation';
    1 : PageName := #144'conomie';
  Else
    PageName := 'Arr'#136't';
  End;
End;

Function PageTitle(P : LongInt) : String;
Begin
  Case P Of
    0 : PageTitle := 'Situation actuelle de l''alimentation';
    1 : PageTitle := #144'conomie d'''#130'nergie';
  Else
    PageTitle := 'Arr'#136't et red'#130'marrage';
  End;
End;

{ reliure a spirale, pages empilees, onglets (comme TCPCFG) }
Procedure DrawNotebook;
Var Y, I, X : LongInt;
Begin
  FBar(0, 0, CW - 1, StatY - 1, CLR_PALEGRAY);
  For I := 3 DownTo 1 Do
  Begin
    FBar(PX1 + I * 3, PY2 + I * 3, PX2 + I * 3, PY2 + I * 3, CLR_DARKGRAY);
    FBar(PX2 + I * 3, PY1 + I * 3, PX2 + I * 3, PY2 + I * 3, CLR_DARKGRAY);
    FBar(PX1 + I * 3, PY2 + I * 3 - 1, PX2 + I * 3 - 1, PY2 + I * 3 - 1, CLR_WHITE);
    FBar(PX2 + I * 3 - 1, PY1 + I * 3, PX2 + I * 3 - 1, PY2 + I * 3 - 1, CLR_WHITE);
  End;
  FBar(PX1, PY1, PX2, PY2, CLR_PALEGRAY);
  Edge(PX1, PY1, PX2, PY2, CLR_WHITE, CLR_BLACK);
  Edge(PX1 + 1, PY1 + 1, PX2 - 1, PY2 - 1, CLR_WHITE, CLR_DARKGRAY);
  Y := PY1 + 12;
  While Y < PY2 - 10 Do
  Begin
    FBar(6, Y, PX1 + 8, Y + 3, CLR_DARKGRAY);
    FBar(6, Y, PX1 + 7, Y, CLR_WHITE);
    FBar(6, Y + 3, PX1 + 8, Y + 3, CLR_BLACK);
    FBar(4, Y - 1, 6, Y + 4, CLR_BLACK);
    Y := Y + 13;
  End;
  For I := 0 To NPages - 1 Do
  Begin
    X := TX1 + I * 2;
    Y := TY0 + I * THt;
    If I = Page Then
    Begin
      FBar(PX2 - 1, Y + 1, X + TW, Y + THt - 3, CLR_PALEGRAY);
      FBar(PX2, Y, X + TW, Y, CLR_WHITE);
      FBar(X + TW, Y, X + TW, Y + THt - 2, CLR_BLACK);
      FBar(PX2, Y + THt - 2, X + TW, Y + THt - 2, CLR_BLACK);
      OutTxt(X + 10, Y + 6, PageName(I), CLR_BLACK, CLR_PALEGRAY);
      OutTxt(X + 11, Y + 6, PageName(I), CLR_BLACK, -255);
      FBar(X + 8, Y + 22, X + 10 + Length(PageName(I)) * 8, Y + 22, CLR_BLACK);
    End
    Else
    Begin
      FBar(X, Y + 2, X + TW - 2, Y + THt - 4, CLR_PALEGRAY);
      Edge(X, Y + 2, X + TW - 2, Y + THt - 4, CLR_WHITE, CLR_DARKGRAY);
      FBar(X + TW - 1, Y + 3, X + TW - 1, Y + THt - 3, CLR_BLACK);
      FBar(X + 1, Y + THt - 3, X + TW - 1, Y + THt - 3, CLR_BLACK);
      OutTxt(X + 10, Y + 6, PageName(I), CLR_BLACK, CLR_PALEGRAY);
    End;
  End;
  X := (PX1 + PX2) Div 2 - Length(PageTitle(Page)) * 4;
  OutTxt(X, PY1 + 10, PageTitle(Page), CLR_BLUE, CLR_PALEGRAY);
  For I := 0 To 1 Do
  Begin
    If I = 0 Then X := ArX1 Else X := ArX2;
    FBar(X, ArY, X + ArS - 1, ArY + ArS - 1, CLR_PALEGRAY);
    Edge(X, ArY, X + ArS - 1, ArY + ArS - 1, CLR_WHITE, CLR_BLACK);
    Edge(X + 1, ArY + 1, X + ArS - 2, ArY + ArS - 2, CLR_WHITE, CLR_DARKGRAY);
    For Y := 0 To 4 Do
      If I = 0 Then
      Begin
        If Page > 0 Then FBar(X + 6 + Y, ArY + 9 - Y, X + 6 + Y, ArY + 10 + Y, CLR_BLACK)
        Else FBar(X + 6 + Y, ArY + 9 - Y, X + 6 + Y, ArY + 10 + Y, CLR_DARKGRAY);
      End
      Else
      Begin
        If Page < NPages - 1 Then FBar(X + 13 - Y, ArY + 9 - Y, X + 13 - Y, ArY + 10 + Y, CLR_BLACK)
        Else FBar(X + 13 - Y, ArY + 9 - Y, X + 13 - Y, ArY + 10 + Y, CLR_DARKGRAY);
      End;
  End;
End;

{ une ligne : libelle et valeur }
Procedure Row(Y : LongInt; Lbl, V : String; Fg : LongInt);
Begin
  OutTxt(44, Y, Lbl, CLR_BLACK, CLR_PALEGRAY);
  OutCut(236, Y, V, 28, Fg);
End;

Procedure DrawPageState;
Var Y : LongInt; S : String;
Begin
  If Not PwOk Then
  Begin
    OutTxt(44, 40, 'Ce noyau ne g'#138're pas l''alimentation', CLR_DARKRED, CLR_PALEGRAY);
    OutTxt(44, 58, '(KrnDiskCtl 40 absent).', CLR_DARKRED, CLR_PALEGRAY);
    Exit;
  End;
  GroupBox(38, 32, 426, 152, 'Fonctionnement');
  Y := 50;
  If (Pw[8] And 16) <> 0 Then Row(Y, 'Alimentation :', 'batterie (charge non lue)', CLR_DARKRED)
  Else If (Pw[8] And 1) <> 0 Then Row(Y, 'Alimentation :', 'secteur (aucune batterie)', CLR_BLACK)
  Else Row(Y, 'Alimentation :', 'inconnue (pas d''ACPI)', CLR_DARKGRAY);
  Y := Y + 18;
  If Pw[5] <> 0 Then Row(Y, #144'conomie d'''#130'nergie :', 'active (processeur arr'#136't'#130')', CLR_DARKGREEN)
  Else Row(Y, #144'conomie d'''#130'nergie :', 'inactive (ADV:MAX)', CLR_DARKRED);
  Y := Y + 18;
  S := ModeName(Pw[0]);
  If Pw[0] = 0 Then S := S + ' (par d'#130'faut)';
  Row(Y, 'R'#130'glage (POWER) :', S, CLR_BLACK);
  Y := Y + 18;
  If IdlePct >= 0 Then Row(Y, 'Temps de repos :', IStr(IdlePct) + ' % (derni'#138're seconde)', CLR_BLACK)
  Else Row(Y, 'Temps de repos :', 'mesure en cours...', CLR_DARKGRAY);
  Y := Y + 18;
  If Pw[3] <> 0 Then Row(Y, #144'cran :', #130'teint', CLR_DARKRED)
  Else If Pw[2] = 0 Then Row(Y, #144'cran :', 'allum'#130', jamais '#130'teint', CLR_BLACK)
  Else Row(Y, #144'cran :', 'allum'#130', '#130'teint apr'#138's ' + IStr(Pw[2]) + ' min', CLR_BLACK);
  Y := Y + 18;
  Row(Y, 'Clavier et souris :', 'inactifs depuis ' + DurText(Pw[4]), CLR_BLACK);
  Y := Y + 18;
  Row(Y, 'Mise en veille :', 'non disponible', CLR_DARKGRAY);
  GroupBox(38, 190, 426, 150, 'Mat'#130'riel');
  Y := 208;
  Row(Y, 'APM :', 'absent (BIOS APM non appel'#130')', CLR_DARKGRAY);
  Y := Y + 18;
  If (Pw[8] And 1) = 0 Then Row(Y, 'ACPI :', 'absent', CLR_DARKGRAY)
  Else
  Begin
    S := 'r'#130'vision ' + IStr(Pw[10]);
    If OemName <> '' Then S := S + ', ' + OemName;
    Row(Y, 'ACPI :', S, CLR_BLACK);
    Y := Y + 18;
    If (Pw[8] And 8) <> 0 Then Row(Y, 'Mode ACPI :', 'actif (SCI_EN)', CLR_BLACK)
    Else Row(Y, 'Mode ACPI :', 'non activ'#130' (mode h'#130'rit'#130')', CLR_BLACK);
    Y := Y + 18;
    Row(Y, 'Machine (FADT) :', ProfileName(Pw[9]), CLR_BLACK);
  End;
  Y := Y + 18;
  If (Pw[8] And 4) <> 0 Then Row(Y, 'Mise hors tension :', 'ACPI, '#130'tat S5', CLR_BLACK)
  Else Row(Y, 'Mise hors tension :', 'ports QEMU/Bochs/VirtualBox', CLR_BLACK);
  Y := Y + 18;
  If (Pw[8] And 64) <> 0 Then Row(Y, 'Bouton d''alimentation :', 'pr'#130'sent, non g'#130'r'#130, CLR_DARKGRAY)
  Else Row(Y, 'Bouton d''alimentation :', 'non g'#130'r'#130, CLR_DARKGRAY);
End;

Procedure DrawPageEco;
Begin
  GroupBox(38, 32, 426, 168, 'R'#130'glage (commande POWER)');
  OutTxt(76, 66, 'processeur arr'#136't'#130' (HLT) au repos', CLR_DARKGRAY, CLR_PALEGRAY);
  OutTxt(76, 104, 'comme REG : pas de pilote APM', CLR_DARKGRAY, CLR_PALEGRAY);
  OutTxt(76, 142, 'REG + '#130'cran '#130'teint (5 min par d'#130'faut)', CLR_DARKGRAY, CLR_PALEGRAY);
  OutTxt(76, 180, 'processeur jamais arr'#136't'#130', '#130'cran allum'#130, CLR_DARKGRAY, CLR_PALEGRAY);
  GroupBox(38, 204, 426, 96, #144'cran');
  OutTxt(254, 226, 'minutes sans clavier', CLR_BLACK, CLR_PALEGRAY);
  OutTxt(254, 242, 'ni souris (1 '#133' 240)', CLR_BLACK, CLR_PALEGRAY);
  If PwOk And (Pw[3] <> 0) Then OutTxt(56, 306, #144'cran '#130'teint en ce moment.', CLR_DARKRED, CLR_PALEGRAY)
  Else If PwOk And (Pw[2] > 0) Then
    OutTxt(56, 306, 'Appliqu'#130' : extinction apr'#138's ' + IStr(Pw[2]) + ' min', CLR_DARKGREEN, CLR_PALEGRAY)
  Else OutTxt(56, 306, 'Appliqu'#130' : l'''#130'cran ne s'''#130'teint pas.', CLR_DARKGREEN, CLR_PALEGRAY);
  OutTxt(56, 324, 'R'#130'glages gard'#130's jusqu''au red'#130'marrage.', CLR_DARKGRAY, CLR_PALEGRAY);
End;

Procedure DrawPageHalt;
Begin
  GroupBox(38, 32, 426, 120, 'Fermer l''ordinateur');
  OutTxt(56, 54, 'Les fichiers sont '#130'crits sur les disques,', CLR_BLACK, CLR_PALEGRAY);
  OutTxt(56, 70, 'puis l''alimentation est coup'#130'e (ACPI, S5),', CLR_BLACK, CLR_PALEGRAY);
  OutTxt(56, 86, 'comme l''objet Arr'#136't et SHUTDOWN.', CLR_BLACK, CLR_PALEGRAY);
  GroupBox(38, 162, 426, 110, 'Non disponible');
  OutTxt(56, 184, 'Mise en veille et veille prolong'#130'e : OS2-Zero', CLR_DARKGRAY, CLR_PALEGRAY);
  OutTxt(56, 200, 'ne sait pas suspendre l''ordinateur.', CLR_DARKGRAY, CLR_PALEGRAY);
  OutTxt(56, 220, 'Bouton d''alimentation : le noyau ne re'#135'oit pas', CLR_DARKGRAY, CLR_PALEGRAY);
  OutTxt(56, 236, 'ses '#130'v'#130'nements (pas d''interruption SCI).', CLR_DARKGRAY, CLR_PALEGRAY);
End;

Function Changed : Boolean;
Begin
  Changed := (EMode <> OMode) Or (EDelay <> ODelay);
End;

Procedure DrawStatus;
Var S : String;
Begin
  FBar(0, StatY, CW - 1, CH - 1, CLR_PALEGRAY);
  Edge(4, StatY + 1, CW - 5, CH - 2, CLR_DARKGRAY, CLR_WHITE);
  S := StatusMsg;
  If S = '' Then
  Begin
    If Changed Then S := 'Modifications non appliqu'#130'es (Appliquer).'
    Else If PwOk And (Pw[5] <> 0) Then S := #144'conomie d'''#130'nergie active - ' + ModeName(Pw[0])
    Else If PwOk Then S := #144'conomie d'''#130'nergie inactive - ADV:MAX'
    Else S := 'Gestion de l''alimentation absente du noyau';
  End;
  OutCut(10, StatY + 2, S, 62, CLR_BLACK);
  OutTxt(CW - 100, StatY + 2, 'Page ' + IStr(Page + 1) + ' de ' + IStr(NPages), CLR_DARKGRAY, CLR_PALEGRAY);
End;

Procedure PaintAll(H : LongInt);
Begin
  Hps := WinBeginPaint(H, 0, 0);
  DrawNotebook;
  Case Page Of
    0 : DrawPageState;
    1 : DrawPageEco;
    2 : DrawPageHalt;
  End;
  DrawStatus;
  Dummy := WinEndPaint(Hps);
End;

Procedure Redraw;
Begin
  If Client <> 0 Then Dummy := WinInvalidateRect(Client, 0, 1);
End;

Procedure RedrawRect(X1, Y1, X2, Y2 : LongInt);
Var Rc : Array[0..3] Of LongInt;
Begin
  If Client = 0 Then Exit;
  Rc[0] := X1; Rc[1] := CH - Y2; Rc[2] := X2; Rc[3] := CH - Y1;
  Dummy := WinInvalidateRect(Client, LongInt(@Rc), 0);
End;

{ ==================================================================== }
{ Menus                                                                 }
{ ==================================================================== }

Procedure MAdd(Id : LongInt; S : String);
Begin
  If Id = 0 Then S16(@MnTpl, MnLen, MIS_SEPARATOR) Else S16(@MnTpl, MnLen, MIS_TEXT);
  S16(@MnTpl, MnLen + 2, 0);
  S16(@MnTpl, MnLen + 4, Id);
  MnLen := MnLen + 6;
  If Id <> 0 Then
  Begin
    PutZ(LongInt(@MnTpl) + MnLen, S);
    MnLen := MnLen + Length(S) + 1;
  End;
  Inc(MnCnt);
End;

Procedure MSubBegin(Id : LongInt; S : String);
Begin
  S16(@MnTpl, MnLen, MIS_TEXT Or MIS_SUBMENU);
  S16(@MnTpl, MnLen + 2, 0);
  S16(@MnTpl, MnLen + 4, Id);
  MnLen := MnLen + 6;
  PutZ(LongInt(@MnTpl) + MnLen, S);
  MnLen := MnLen + Length(S) + 1;
  MnSubOuter := MnCnt + 1;
  MnSubHdr := MnLen;
  MnLen := MnLen + 6;
  MnCnt := 0;
End;

Procedure MSubEnd;
Begin
  S16(@MnTpl, MnSubHdr, MnLen - MnSubHdr);
  S16(@MnTpl, MnSubHdr + 2, 0);
  S16(@MnTpl, MnSubHdr + 4, MnCnt);
  MnCnt := MnSubOuter;
End;

Procedure BuildMenu;
Var K : LongInt;
Begin
  MnLen := 6; MnCnt := 0;
  MSubBegin(300, '~Fichier');
  MAdd(cmApply, '~Appliquer');
  MAdd(cmUndo, 'A~nnuler les modifications');
  MAdd(cmDefault, 'Valeurs par ~d'#130'faut');
  MAdd(0, '');
  MAdd(cmQuit, '~Quitter'#9'F3');
  MSubEnd;
  MSubBegin(301, 'A~limentation');
  MAdd(cmBlankNow, #144'teindre l'''#130'~cran maintenant');
  MAdd(0, '');
  MAdd(cmHalt, 'A~rr'#136'ter l''ordinateur...');
  MAdd(cmReboot, '~Red'#130'marrer...');
  MSubEnd;
  MSubBegin(302, 'A~ffichage');
  For K := 0 To NPages - 1 Do MAdd(cmPage0 + K, PageName(K));
  MAdd(0, '');
  MAdd(cmNext, 'Page ~suivante'#9'Alt+Pg.suiv');
  MAdd(cmPrev, 'Page ~pr'#130'c'#130'dente'#9'Alt+Pg.pr'#130'c');
  MAdd(0, '');
  MAdd(cmRefresh, 'A~ctualiser'#9'F5');
  MSubEnd;
  MSubBegin(303, '~Aide');
  MAdd(cmHelp, '~Aide g'#130'n'#130'rale'#9'F1');
  MAdd(cmPageHelp, 'Aide sur la ~page');
  MAdd(0, '');
  MAdd(cmAbout, '~Informations sur le produit');
  MSubEnd;
  S16(@MnTpl, 0, MnLen); S16(@MnTpl, 2, 0); S16(@MnTpl, 4, MnCnt);
  MenuH := WinCreateMenu(Frame, LongInt(@MnTpl));
End;

Procedure MenuCheck(Id : LongInt; On : Boolean);
Begin
  If MenuH = 0 Then Exit;
  If On Then Dummy := WinSendMsg(MenuH, MM_SETITEMATTR, Id Or $10000, MIA_CHECKED Or (MIA_CHECKED Shl 16))
  Else Dummy := WinSendMsg(MenuH, MM_SETITEMATTR, Id Or $10000, MIA_CHECKED);
End;

{ ==================================================================== }
{ Controles                                                             }
{ ==================================================================== }

Function Ctl(Cls, Txt : LongInt; Style, X, Y, W, H, Id : LongInt) : LongInt;
Begin
  Ctl := WinCreateWindow(Client, Cls, Txt, Style, X, CH - Y - H, W, H, Client, HWND_TOP, Id, 0, 0);
End;

Procedure GrayBack(H : LongInt);
Var C : LongInt;
Begin
  C := CLR_PALEGRAY;
  Dummy := WinSetPresParam(H, 4, 4, LongInt(@C));
End;

Procedure AddPg(P, H : LongInt);
Begin
  PgCtl[P, PgN[P]] := H;
  Inc(PgN[P]);
End;

Function Check(P, X, Y, W : LongInt; S : String; Id, Style : LongInt) : LongInt;
Var H : LongInt;
Begin
  H := Ctl(WC_BUTTON, Z(S), WS_TABSTOP Or Style, X, Y, W, 18, Id);
  GrayBack(H);
  AddPg(P, H);
  Check := H;
End;

Function Button(P, X, Y, W : LongInt; S : String; Id : LongInt) : LongInt;
Var H : LongInt;
Begin
  H := Ctl(WC_BUTTON, Z(S), WS_TABSTOP Or BS_PUSHBUTTON, X, Y, W, 26, Id);
  AddPg(P, H);
  Button := H;
End;

Procedure CreateControls;
Var K : LongInt;
Begin
  For K := 0 To NPages - 1 Do PgN[K] := 0;
  { Economie d'energie : les quatre reglages de POWER }
  HMode[0] := Check(1, 52, 48, 400, 'ADV:~REG - selon les applications (d'#130'faut)', ID_MODE0,
                    BS_AUTORADIOBUTTON Or WS_GROUP);
  HMode[1] := Check(1, 52, 86, 400, 'ADV:~STD - gestion propre au mat'#130'riel', ID_MODE0 + 3, BS_AUTORADIOBUTTON);
  HMode[2] := Check(1, 52, 124, 400, 'ADV:M~IN - '#130'conomie maximale', ID_MODE0 + 2, BS_AUTORADIOBUTTON);
  HMode[3] := Check(1, 52, 162, 400, 'ADV:M~AX - aucune '#130'conomie (processeur actif)', ID_MODE0 + 1,
                    BS_AUTORADIOBUTTON);
  { Ecran }
  HBlank := Check(1, 52, 226, 140, #144'teindre ~apr'#232's', ID_BLANK, BS_AUTOCHECKBOX);
  HDelay := Ctl(WC_ENTRYFIELD, Z(''), WS_TABSTOP Or ES_AUTOSCROLL Or ES_MARGIN, 196, 226, 48, 20, ID_DELAY);
  Dummy := WinSendMsg(HDelay, EM_SETTEXTLIMIT, 3, 0);
  AddPg(1, HDelay);
  HBlankNow := Button(1, 52, 264, 230, #144'teindre l'''#130'cran ~maintenant', ID_BLANKNOW);
  { Arret }
  HHalt := Button(2, 56, 112, 200, 'A~rr'#136'ter l''ordinateur...', ID_HALT);
  HReboot := Button(2, 264, 112, 140, '~Red'#130'marrer...', ID_REBOOT);
  { boutons du bas (toutes les pages) }
  HApply := Ctl(WC_BUTTON, Z('A~ppliquer'), WS_VISIBLE Or WS_TABSTOP Or BS_PUSHBUTTON Or BS_DEFAULT, 40, BtnY, 88, 26,
                ID_APPLY);
  HUndo := Ctl(WC_BUTTON, Z('Annuler'), WS_VISIBLE Or WS_TABSTOP Or BS_PUSHBUTTON, 134, BtnY, 88, 26, ID_UNDO);
  HDefault := Ctl(WC_BUTTON, Z('Par d'#130'faut'), WS_VISIBLE Or WS_TABSTOP Or BS_PUSHBUTTON, 228, BtnY, 88, 26,
                  ID_DEFAULT);
  HHelpB := Ctl(WC_BUTTON, Z('Aide'), WS_VISIBLE Or WS_TABSTOP Or BS_PUSHBUTTON, 322, BtnY, 80, 26, ID_HELPB);
End;

Procedure SetText(H : LongInt; S : String);
Begin
  Dummy := WinSetWindowText(H, Z(S));
End;

Function GetText(H : LongInt) : String;
Begin
  TxtBuf[0] := 0;
  Dummy := WinQueryWindowText(H, 100, LongInt(@TxtBuf));
  GetText := Trim(GetZ(LongInt(@TxtBuf)));
End;

Procedure SetCheck(H : LongInt; On : Boolean);
Begin
  Dummy := WinSendMsg(H, BM_SETCHECK, Ord(On), 0);
End;

Function IsChecked(H : LongInt) : Boolean;
Begin
  IsChecked := WinSendMsg(H, BM_QUERYCHECK, 0, 0) <> 0;
End;

{ rang du bouton radio (0..3, de haut en bas) -> reglage du noyau }
Function RadioMode(K : LongInt) : LongInt;
Begin
  Case K Of
    1 : RadioMode := 3;
    2 : RadioMode := 2;
    3 : RadioMode := 1;
  Else
    RadioMode := 0;
  End;
End;

Function ModeRadio(M : LongInt) : LongInt;
Begin
  Case M Of
    3 : ModeRadio := 1;
    2 : ModeRadio := 2;
    1 : ModeRadio := 3;
  Else
    ModeRadio := 0;
  End;
End;

{ valeurs de la fenetre -> controles }
Procedure SyncControls;
Var K : LongInt;
Begin
  For K := 0 To 3 Do SetCheck(HMode[K], K = ModeRadio(EMode));
  SetCheck(HBlank, EDelay > 0);
  If EDelay > 0 Then SetText(HDelay, IStr(EDelay)) Else SetText(HDelay, '10');
  Dummy := WinEnableWindow(HDelay, Ord((EDelay > 0) And (EMode <> 1)));
  Dummy := WinEnableWindow(HBlank, Ord(EMode <> 1));
  For K := 0 To NPages - 1 Do MenuCheck(cmPage0 + K, K = Page);
End;

{ controles -> valeurs de la fenetre ; False si le delai est faux }
Function ReadControls : Boolean;
Var K, V, C : LongInt;
Begin
  ReadControls := True;
  For K := 0 To 3 Do
    If IsChecked(HMode[K]) Then EMode := RadioMode(K);
  If IsChecked(HBlank) Then
  Begin
    Val(GetText(HDelay), V, C);
    If (C <> 0) Or (V < 1) Or (V > 240) Then
    Begin
      ReadControls := False;
      Exit;
    End;
    EDelay := V;
  End
  Else EDelay := 0;
End;

{ reglages du noyau -> fenetre }
Procedure LoadFromKernel;
Begin
  Sample;
  If PwOk Then
  Begin
    OMode := Pw[0];
    ODelay := Pw[1];
  End
  Else
  Begin
    OMode := 0;
    ODelay := 0;
  End;
  EMode := OMode;
  EDelay := ODelay;
End;

Procedure ShowPage(P : LongInt);
Var K, I : LongInt;
Begin
  If (P < 0) Or (P >= NPages) Then Exit;
  Dummy := Ord(ReadControls);
  Page := P;
  For K := 0 To NPages - 1 Do
    For I := 0 To PgN[K] - 1 Do Dummy := WinShowWindow(PgCtl[K, I], Ord(K = Page));
  For K := 0 To NPages - 1 Do MenuCheck(cmPage0 + K, K = Page);
  Redraw;
End;

{ ==================================================================== }
{ Actions                                                               }
{ ==================================================================== }

Procedure ShowHelp;
Begin
  MClr;
  MAddS('Gestion de l''alimentation montre ce que fait vraiment OS2-Zero de l''alimentation de l''ordinateur, ');
  MAddS('d''apr'#138's le noyau, et en change les r'#130'glages.'#10#10);
  MAddS('Situation : source d''alimentation (d'#130'clar'#130'e par les tables ACPI), '#130'conomie d'''#130'nergie active ');
  MAddS('ou non, temps de repos du processeur, '#130'cran, APM, ACPI. Mise '#133' jour chaque seconde.'#10#10);
  MAddS(#144'conomie : les r'#130'glages de la commande POWER (ADV:REG, STD, MIN, MAX) et l''extinction de l'''#130'cran ');
  MAddS('apr'#138's quelques minutes sans clavier ni souris. Appliquer les met en service tout de suite, ');
  MAddS('jusqu''au red'#130'marrage.'#10#10);
  MAddS('Arr'#136't : arr'#136'ter ou red'#130'marrer l''ordinateur, comme la commande SHUTDOWN.'#10#10);
  MAddS('Ce qu''OS2-Zero ne sait pas faire (mise en veille, bouton d''alimentation) est marqu'#130' non disponible.');
  Dummy := MShow('Gestion de l''alimentation - Aide', MB_OK Or MB_INFORMATION);
End;

Procedure ShowPageHelp;
Begin
  MClr;
  Case Page Of
    0 :
      Begin
        MAddS('Situation actuelle, relev'#130'e dans le noyau (KrnDiskCtl 40) :'#10#10);
        MAddS('- '#144'conomie d'''#130'nergie active : le noyau arr'#136'te le processeur (instruction HLT) d'#138's que ');
        MAddS('toutes les t'#131'ches attendent ; le temps de repos est la part de la derni'#138're seconde ');
        MAddS('pass'#130'e processeur arr'#136't'#130'.'#10);
        MAddS('- Alimentation : secteur si les tables ACPI ne d'#130'clarent aucune batterie. La charge d''une ');
        MAddS('batterie n''est pas lue.'#10);
        MAddS('- APM : le noyau 32 bits n''appelle jamais le BIOS APM. ACPI : sert '#133' la mise hors tension.');
      End;
    1 :
      Begin
        MAddS('ADV:REG (d'#130'faut) et ADV:STD : processeur arr'#136't'#130' au repos.'#10);
        MAddS('ADV:MIN : de plus, l'''#130'cran s'''#130'teint apr'#138's 5 minutes si aucun d'#130'lai n''est choisi.'#10);
        MAddS('ADV:MAX : aucune '#130'conomie, le processeur n''est jamais arr'#136't'#130'.'#10#10);
        MAddS(#144'teindre apr'#138's n minutes : l'''#130'cran devient noir apr'#138's n minutes sans clavier ni ');
        MAddS('souris ; la premi'#138're touche ou le premier mouvement de la souris le rallume.'#10#10);
        MAddS('M'#136'mes r'#130'glages que la commande POWER ; ils valent jusqu''au red'#130'marrage.');
      End;
  Else
    MAddS('Arr'#136'ter l''ordinateur : les fichiers sont '#130'crits sur les disques, puis l''alimentation est ');
    MAddS('coup'#130'e par l''ACPI (S5). Si elle ne peut pas l'''#136'tre, un message l''indique.'#10#10);
    MAddS('Red'#130'marrer : les fichiers sont '#130'crits, puis l''ordinateur red'#130'marre.'#10#10);
    MAddS('Les programmes ouverts ne sont pas pr'#130'venus : enregistrez votre travail avant.');
  End;
  Dummy := MShow(PageName(Page) + ' - Aide', MB_OK Or MB_INFORMATION);
End;

Procedure ShowAbout;
Begin
  MClr;
  MAddS('Gestion de l''alimentation pour OS2-Zero'#10#10);
  MAddS('Situation de l''alimentation, '#130'conomie d'''#130'nergie (r'#130'glages de POWER), extinction de ');
  MAddS('l'''#130'cran, arr'#136't et red'#130'marrage.'#10#10);
  MAddS('Sylvain Maltais - www.gladir.com/os2-0');
  Dummy := MShow('Informations sur le produit', MB_OK Or MB_INFORMATION);
End;

Function ApplyAll : Boolean;
Begin
  ApplyAll := False;
  If Not ReadControls Then
  Begin
    Dummy := Ask('Le d'#130'lai d''extinction de l'''#130'cran doit '#136'tre un nombre de minutes de 1 '#133' 240.',
                 'Gestion de l''alimentation', MB_OK Or MB_WARNING);
    ShowPage(1);
    Dummy := WinSetFocus(HWND_DESKTOP, HDelay);
    Exit;
  End;
  If (KDiskCtl(40, 1, EMode) <> 0) Or (KDiskCtl(40, 2, EDelay) <> 0) Then
  Begin
    Dummy := Ask('Ce noyau ne g'#138're pas l''alimentation : les r'#130'glages ne sont pas appliqu'#130's.',
                 'Gestion de l''alimentation', MB_OK Or MB_ERROR);
    Exit;
  End;
  LoadFromKernel;
  SyncControls;
  StatusMsg := 'R'#130'glages appliqu'#130's : ' + ModeName(OMode);
  If ODelay > 0 Then StatusMsg := StatusMsg + ', '#130'cran '#130'teint apr'#138's ' + IStr(ODelay) + ' min.'
  Else StatusMsg := StatusMsg + '.';
  Redraw;
  ApplyAll := True;
End;

Procedure UndoAll;
Begin
  LoadFromKernel;
  SyncControls;
  StatusMsg := '';
  Redraw;
End;

Procedure Defaults;
Begin
  EMode := 0;
  EDelay := 0;
  SyncControls;
  StatusMsg := 'Par d'#130'faut : ADV:REG, '#130'cran jamais '#130'teint (Appliquer).';
  Redraw;
End;

Procedure BlankNow;
Begin
  If KDiskCtl(40, 3, 0) <> 0 Then
  Begin
    Dummy := Ask('Ce noyau ne g'#138're pas l''extinction de l'''#130'cran.', 'Gestion de l''alimentation',
                 MB_OK Or MB_ERROR);
    Exit;
  End;
  StatusMsg := #144'cran '#130'teint : une touche ou la souris le rallume.';
  BlankMsg := 1;
End;

{ meme chemin que SHUTDOWN et l'objet Arret : fichiers ecrits, puis le
  noyau (KrnDiskCtl 16 : vidage et ACPI S5 ; 9 : redemarrage) }
Procedure HaltOrReboot(Reboot : Boolean);
Var R : LongInt;
Begin
  If Reboot Then
    R := Ask('Voulez-vous red'#130'marrer l''ordinateur ? Les programmes ouverts ne sont pas pr'#130'venus.',
             'Red'#130'marrer', MB_YESNO Or MB_QUERY)
  Else
    R := Ask('Voulez-vous arr'#136'ter l''ordinateur ? Les programmes ouverts ne sont pas pr'#130'venus.',
             'Arr'#136'ter l''ordinateur', MB_YESNO Or MB_QUERY);
  If R <> MBID_YES Then Exit;
  Dummy := DosShutdown(0);
  Dummy := DosSleep(300);
  If Reboot Then
  Begin
    Dummy := KDiskCtl(9, 0, 0);
    Dummy := Ask('Le red'#130'marrage a '#130'chou'#130'.', 'Red'#130'marrer', MB_OK Or MB_ERROR);
  End
  Else
  Begin
    Dummy := KDiskCtl(16, 0, 0);
    Dummy := Ask('Les fichiers sont '#130'crits, mais l''alimentation n''a pas pu '#136'tre coup'#130'e : vous pouvez ' +
                 'mettre l''ordinateur hors tension.', 'Arr'#136'ter l''ordinateur', MB_OK Or MB_WARNING);
  End;
End;

Procedure TimerTick;
Var OldMode, OldDelay : LongInt;
Begin
  If InModal Then Exit;
  OldMode := OMode; OldDelay := ODelay;
  Sample;
  { l'ecran est rallume : le message de l'extinction n'a plus lieu d'etre }
  If (BlankMsg = 1) And PwOk And (Pw[3] <> 0) Then BlankMsg := 2
  Else If (BlankMsg = 2) And PwOk And (Pw[3] = 0) Then
  Begin
    BlankMsg := 0;
    StatusMsg := '';
  End;
  { reglage change ailleurs (commande POWER) : la fenetre suit si rien
    n'y est en cours de modification }
  If PwOk And ((Pw[0] <> OldMode) Or (Pw[1] <> OldDelay)) Then
  Begin
    Dummy := Ord(ReadControls);
    If (EMode = OldMode) And (EDelay = OldDelay) Then
    Begin
      OMode := Pw[0]; ODelay := Pw[1];
      EMode := OMode; EDelay := ODelay;
      SyncControls;
      StatusMsg := 'R'#130'glage chang'#130' par la commande POWER : ' + ModeName(OMode) + '.';
      Redraw;
      Exit;
    End;
    OMode := Pw[0]; ODelay := Pw[1];
  End;
  If Page = 0 Then RedrawRect(PX1 + 2, PY1 + 30, PX2 - 1, 340)
  Else If Page = 1 Then RedrawRect(PX1 + 2, 300, PX2 - 1, 342);
  RedrawRect(0, StatY, CW, CH);
End;

Procedure Command(Id : LongInt);
Begin
  Case Id Of
    ID_APPLY, cmApply : Dummy := Ord(ApplyAll);
    ID_UNDO, cmUndo : UndoAll;
    ID_DEFAULT, cmDefault : Defaults;
    ID_HELPB, cmPageHelp : ShowPageHelp;
    cmHelp : ShowHelp;
    cmAbout : ShowAbout;
    ID_BLANKNOW, cmBlankNow : BlankNow;
    ID_HALT, cmHalt : HaltOrReboot(False);
    ID_REBOOT, cmReboot : HaltOrReboot(True);
    cmQuit : Dummy := WinPostMsg(Client, WM_CLOSE, 0, 0);
    cmNext : ShowPage(Page + 1);
    cmPrev : ShowPage(Page - 1);
    cmRefresh : Begin Sample; Redraw; End;
  Else
    If (Id >= cmPage0) And (Id < cmPage0 + NPages) Then ShowPage(Id - cmPage0);
  End;
End;

Procedure Control(Id, Code : LongInt);
Var K : LongInt;
Begin
  If Code <> BN_CLICKED Then Exit;
  If (Id >= ID_MODE0) And (Id <= ID_MODE0 + 3) Then
  Begin
    For K := 0 To 3 Do
      If HMode[K] <> 0 Then
        If RadioMode(K) <> Id - ID_MODE0 Then SetCheck(HMode[K], False);
    EMode := Id - ID_MODE0;
    Dummy := WinEnableWindow(HBlank, Ord(EMode <> 1));
    Dummy := WinEnableWindow(HDelay, Ord(IsChecked(HBlank) And (EMode <> 1)));
    StatusMsg := '';
    RedrawRect(0, StatY, CW, CH);
  End
  Else If Id = ID_BLANK Then
  Begin
    Dummy := WinEnableWindow(HDelay, Ord(IsChecked(HBlank) And (EMode <> 1)));
    StatusMsg := '';
    RedrawRect(0, StatY, CW, CH);
  End;
End;

Procedure Click(X, Y : LongInt);
Var K, Tx : LongInt;
Begin
  Y := CH - 1 - Y;
  For K := 0 To NPages - 1 Do
  Begin
    Tx := TX1 + K * 2;
    If (X >= Tx) And (X <= Tx + TW) And (Y >= TY0 + K * THt) And (Y < TY0 + (K + 1) * THt) Then
    Begin
      ShowPage(K);
      Exit;
    End;
  End;
  If (Y >= ArY) And (Y < ArY + ArS) Then
  Begin
    If (X >= ArX1) And (X < ArX1 + ArS) Then ShowPage(Page - 1)
    Else If (X >= ArX2) And (X < ArX2 + ArS) Then ShowPage(Page + 1);
  End;
End;

Function KeyChar(Mp1, Mp2 : LongInt) : Boolean;
Var Fl, Vk : LongInt;
Begin
  KeyChar := True;
  Fl := Lo16(Mp1); Vk := Hi16(Mp2);
  If (Fl And KC_KEYUP) <> 0 Then
  Begin
    KeyChar := False;
    Exit;
  End;
  If (Fl And KC_VIRTUALKEY) <> 0 Then
  Begin
    If Vk = VK_F1 Then Begin ShowHelp; Exit; End;
    If Vk = VK_F3 Then Begin Dummy := WinPostMsg(Client, WM_CLOSE, 0, 0); Exit; End;
    If Vk = VK_F5 Then Begin Sample; Redraw; Exit; End;
    If (Vk = VK_PAGEDOWN) And ((Fl And (KC_ALT Or KC_CTRL)) <> 0) Then Begin ShowPage(Page + 1); Exit; End;
    If (Vk = VK_PAGEUP) And ((Fl And (KC_ALT Or KC_CTRL)) <> 0) Then Begin ShowPage(Page - 1); Exit; End;
  End;
  KeyChar := False;
End;

Function MainProc(H, Msg0, Mp1, Mp2 : LongInt) : LongInt;
Begin
  MainProc := 0;
  Case Msg0 Of
    WM_PAINT : PaintAll(H);
    WM_TIMER : If Lo16(Mp1) = 1 Then TimerTick;
    WM_COMMAND : Command(Lo16(Mp1));
    WM_CONTROL : Control(Lo16(Mp1), Hi16(Mp1));
    WM_BUTTON1DOWN :
      Begin
        Click(Lo16(Mp1), Hi16(Mp1));
        MainProc := WinDefWindowProc(H, Msg0, Mp1, Mp2);
      End;
    WM_CHAR :
      If Not KeyChar(Mp1, Mp2) Then MainProc := WinDefWindowProc(H, Msg0, Mp1, Mp2) Else MainProc := 1;
    WM_CLOSE :
      Begin
        If ReadControls And Changed Then
          If Ask('Des modifications ne sont pas appliqu'#130'es. Les appliquer avant de quitter ?',
                 'Gestion de l''alimentation', MB_YESNO Or MB_QUERY) = MBID_YES Then
            If Not ApplyAll Then Exit;
        Dummy := WinPostMsg(H, WM_QUIT, 0, 0);
      End;
  Else
    MainProc := WinDefWindowProc(H, Msg0, Mp1, Mp2);
  End;
End;

{ ==================================================================== }
{ Programme principal                                                   }
{ ==================================================================== }

Var
  Fl, K, Sw, Sh, Fw, Fh, StartPage : LongInt;
  Rc : Array[0..3] Of LongInt;
  S : String;

BEGIN
  StartPage := 0;
  For K := 1 To ParamCount Do
  Begin
    S := UpStr(ParamStr(K));
    If (Copy(S, 1, 6) = '/PAGE:') And (Length(S) = 7) And (S[7] >= '1') And (S[7] <= '3') Then
      StartPage := Ord(S[7]) - 49;
  End;
  Client := 0; MenuH := 0; Page := StartPage; InModal := False; StatusMsg := '';
  BlankMsg := 0;
  IdlePct := -1;
  For K := 0 To 31 Do Pw[K] := 0;
  LoadFromKernel;
  Hab := WinInitialize(0);
  Hmq := WinCreateMsgQueue(Hab, 64);
  Dummy := WinRegisterClass(Hab, Z('AlimentMain'), LongInt(@MainProc), 0, 0);
  Fl := FCF_TITLEBAR Or FCF_SYSMENU Or FCF_MINBUTTON Or FCF_DLGBORDER Or FCF_TASKLIST;
  Frame := WinCreateStdWindow(HWND_DESKTOP, 0, LongInt(@Fl), Z('AlimentMain'), Z2('Gestion de l''alimentation'),
                              0, 0, 0, LongInt(@Client));
  If Frame = 0 Then Halt(1);
  BuildMenu;
  Rc[0] := 0; Rc[1] := 0; Rc[2] := CW; Rc[3] := CH;
  Dummy := WinCalcFrameRect(Frame, LongInt(@Rc), 0);
  Fw := Rc[2] - Rc[0]; Fh := Rc[3] - Rc[1];
  Sw := WinQuerySysValue(HWND_DESKTOP, SV_CXSCREEN); Sh := WinQuerySysValue(HWND_DESKTOP, SV_CYSCREEN);
  Rc[0] := (Sw - Fw) Div 2; Rc[1] := (Sh - Fh) Div 2;
  If Rc[0] < 0 Then Rc[0] := 0;
  If Rc[1] < 0 Then Rc[1] := Sh - Fh;
  Dummy := WinSetWindowPos(Frame, HWND_TOP, Rc[0], Rc[1], Fw, Fh, SWP_SIZE Or SWP_MOVE Or SWP_ZORDER Or SWP_SHOW Or
                           SWP_ACTIVATE);
  CreateControls;
  SyncControls;
  ShowPage(StartPage);
  Dummy := WinStartTimer(Hab, Client, 1, 1000);
  Dummy := WinSetFocus(HWND_DESKTOP, HApply);
  While WinGetMsg(Hab, LongInt(@Qmsg), 0, 0, 0) <> 0 Do Dummy := WinDispatchMsg(Hab, LongInt(@Qmsg));
  Dummy := WinDestroyWindow(Frame);
END.
